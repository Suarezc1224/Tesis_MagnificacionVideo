"""Control de una sola campaña local. Ejecutar con Python de 64 bits."""
import ctypes as ct
from datetime import datetime
import json, os, shutil, subprocess, sys, tempfile, time
from pathlib import Path

A=Path(__file__).resolve().parent
ROOT=A.parents[2]
D=ROOT/'Data/ComparacionFPS/CamaraPropia'
K=ct.WinDLL('kernel32',use_last_error=True)
IDS='C0070 C0075 C0077 C0078 C0093 C0094 C0086 C0090 C0075T C0078T M75 M77 M78 M86 M90 M93 M94'.split()
def log(*args):
    print(datetime.now().isoformat(timespec='seconds'),*args,flush=True)

def recursos():
    b=(ct.c_ulonglong*8)()
    b[0]=64
    if not K.GlobalMemoryStatusEx(ct.byref(b)): raise ct.WinError()
    return (min(shutil.disk_usage(d).free for d in (D,tempfile.gettempdir()))/1e9,b[2]/1e9,b[4]/1e9)

def completo(id):
    for a in (5,10,20):
        p=D/id/f'Comparativo_{a}'
        if not all((p/f).is_file() for f in ['datos.json','video.mp4']): return False
        for r in (['celular'] if id.startswith('M') else ['Hz30','Hz1000']):
            for m in ('EVM','PVM','Riesz'):
                q=D/id/r/f'{m}_{a}'
                if not all((q/f).is_file() for f in ['datos.json','video.mp4']): return False
    return True

def estado(txt):
    t=D/f'estado_{os.getpid()}.tmp'
    for intento in range(12):
        try:
            t.write_text(json.dumps(dict(fecha=datetime.now().isoformat(timespec='seconds'),estado=txt,
                pid=os.getpid(),GB=recursos()),ensure_ascii=False),encoding='utf8')
            t.replace(D/'estado.json')
            break
        except OSError as exc:
            if intento==11:
                log('No se pudo publicar el estado',txt,exc)
                return
            time.sleep(.1)
    if (A/'informe.py').is_file():
        try:
            rc=subprocess.run([sys.executable,'-B',str(A/'informe.py')],cwd=ROOT,timeout=20).returncode
            if rc: log('Revisar informe',rc)
        except (OSError,subprocess.TimeoutExpired) as exc:
            log('Error al actualizar el informe',exc)

def ejecutar(id):
    antes=recursos()
    with tempfile.TemporaryDirectory(prefix='VMfps_'+id+'_') as priv:
        path=Path(priv).resolve()
        assert path.parent==Path(tempfile.gettempdir()).resolve() and path.name.startswith('VMfps_'+id+'_')
        env=dict(os.environ,TEMP=priv,TMP=priv)
        # Los límites de NumPy del informe no deben restringir al motor.
        for nombre in ('OPENBLAS_NUM_THREADS','OMP_NUM_THREADS','MKL_NUM_THREADS'):
            env.pop(nombre,None)
        orden=f"addpath('Reportes/PruebasVM/CamaraFPS'); procesarFPSCam('{id}')"
        p=subprocess.Popen(['matlab','-wait','-nosplash','-batch',orden],
            cwd=ROOT,env=env,stdout=sys.stdout,stderr=sys.stderr,stdin=subprocess.DEVNULL,
            creationflags=subprocess.CREATE_NO_WINDOW | subprocess.HIGH_PRIORITY_CLASS)
        minima=antes
        log(id,'MATLAB',p.pid,priv,'GB disco / RAM / compromiso',antes)
        t=0
        try:
            while p.poll() is None:
                libre=recursos()
                minima=tuple(map(min,zip(minima,libre)))
                if libre[0]<7 or libre[2]<.75:
                    log('Protección por recursos',libre)
                    subprocess.run(['taskkill','/PID',str(p.pid),'/T','/F'],creationflags=subprocess.CREATE_NO_WINDOW)
                    p.wait(timeout=90)
                    break
                if time.monotonic()>=t:
                    estado('En ejecución · '+id)
                    t=time.monotonic()+60
                time.sleep(4)
        finally:
            if p.poll() is None: p.wait()
        pilas=len(list(path.glob('*.vmrgb')))
    cierre=dict(id=id,fecha=datetime.now().isoformat(),codigo=p.returncode,antes=antes,minima=minima,
        despues=recursos(),pilas=pilas,liberado=not path.exists())
    with (D/'recursos.jsonl').open('a',encoding='utf8') as h: print(json.dumps(cierre),file=h)
    log(cierre)
    return p.returncode==0 and completo(id)

def main():
    D.mkdir(parents=True,exist_ok=True)
    K.CreateMutexW.restype=ct.c_void_p
    mutex=K.CreateMutexW(None,False,'Local\\TesisCamaraFPS')
    if not mutex or ct.get_last_error()==183: raise SystemExit('Ya hay otra cola o falló el bloqueo.')
    os.environ.update(OPENBLAS_NUM_THREADS='1',OMP_NUM_THREADS='1',MKL_NUM_THREADS='1')
    log('Controlador',os.getpid(),'inhibir suspensión automática',K.SetThreadExecutionState(ct.c_uint(0x80000001)))
    fallos=[]
    try:
        for id in IDS:
            if completo(id): continue
            n=json.loads((ROOT/f'Data/resultados/CamaraPropia/{id}/plan.json').read_text())['n']
            for intento in range(2):
                # Reserva de PVM, semiespectro, una banda, MJ2 y margen del sistema.
                necesario=14+n*(.024 if id.startswith('C') else .017)
                limite=time.monotonic()+1800
                while True:
                    if (D/'PAUSA').exists(): return estado('Pausa solicitada')
                    disco,ram,commit=recursos()
                    if disco>=necesario and ram>=.65 and commit>=3: break
                    estado(f'Esperando recursos · {id} · mínimo {necesario:.1f} GB de disco')
                    if time.monotonic()>limite: return estado('Pausa por recursos · '+id)
                    time.sleep(60)
                if ejecutar(id): break
                if (D/'PAUSA').exists(): return estado('Pausa solicitada')
                if intento==0:
                    estado('Reintento pendiente · '+id)
                    time.sleep(90)
            else:
                fallos.append(id)
                if len(fallos)>=2: break
        if fallos: return estado('Revisar fallos · '+' '.join(fallos))
        estado('Procesamiento terminado')
        subprocess.run([sys.executable,'-B',str(A/'informe.py'),'--final'],cwd=ROOT,check=True)
        estado('Lote verificado')
    except Exception:
        estado('Interrupción · revisar registro')
        raise
    finally:
        K.SetThreadExecutionState(ct.c_uint(0x80000000))
        log('Fin del controlador')
if __name__=='__main__': main()
