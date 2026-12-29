"""Cola local secuencial para las 16 tomas restantes de Cámara propia."""
from datetime import datetime
from pathlib import Path
import json
import os
import shutil
import subprocess
import sys
import tempfile

A=Path(__file__).resolve().parent
ROOT=A.parents[2]
D=ROOT/'Data/resultados/Camara1080_a20'
IDS=('C0070','C0077','C0078','C0093','C0094','C0090','C0086','M75','M77','M78',
     'M86','M90','M93','M94','C0075T','C0078T')


def ejecutar(id):
    print(datetime.now(),id,'inicio',flush=True)
    estado=-1
    antes=shutil.disk_usage(tempfile.gettempdir()).free
    with tempfile.TemporaryDirectory(prefix='VM20_'+id+'_') as priv:
        env=dict(os.environ,TEMP=priv,TMP=priv)
        orden=f"addpath('Reportes/PruebasVM/Camara1080'); tomaA20('{id}')"
        estado=subprocess.run(['matlab','-wait','-nosplash','-batch',orden],env=env,cwd=ROOT).returncode
        pilas=len(list(Path(priv).glob('*.vmrgb')))
        videos=len(list(Path(priv).glob('tp*.mp4')))
    assert not Path(priv).exists()
    cierre=dict(id=id,fecha=datetime.now().isoformat(),inicio_libre=antes,
                fin_libre=shutil.disk_usage(tempfile.gettempdir()).free,pilas_al_cierre=pilas,
                mp4_temp_al_cierre=videos,carpeta_liberada=True,matlab=estado)
    with (D/'limpieza.jsonl').open('a',encoding='utf-8') as out:
        print(json.dumps(cierre),file=out)
    print(datetime.now(),id,'TEMP privado liberado, MATLAB',estado,flush=True)
    return estado==0 and (D/id/'perfiles.csv').is_file()


def informe(final=False):
    comando=[sys.executable,'-B',str(A/'evaluarA20.py')]
    if final: comando.append('--final')
    return subprocess.run(comando,cwd=ROOT).returncode


if __name__=='__main__':
    os.environ['OPENBLAS_NUM_THREADS']='1'
    fallos=[]
    for id in IDS:
        if (D/'PAUSA').exists():
            print('Pausa al cerrar la toma anterior.',flush=True)
            sys.exit(0)
        if (D/id/'perfiles.csv').exists() and all((D/id/(m+'_lectura.json')).exists() for m in ('EVM','PVM','Riesz')):
            continue
        if shutil.disk_usage(tempfile.gettempdir()).free<3_000_000_000:
            sys.exit('Espacio insuficiente para continuar.')
        if not ejecutar(id): fallos.append(id)
        if informe(): print('Pendiente revisar el informe.',id,flush=True)
        if len(fallos)>=2: break
    if fallos: sys.exit('Fallos en '+str(fallos))
    sys.exit(informe(True))
