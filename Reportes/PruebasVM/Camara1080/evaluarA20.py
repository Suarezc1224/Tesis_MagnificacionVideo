"""Lee las series decodificadas de Cámara propia y valida el lote a α = 20."""
import csv
import io
import json
import os
import sys
from pathlib import Path
import numpy as np
from evaluar1080 import D as BASE, REF, ROOT, leer, serie, ajuste, pico, giro, espectro, csv_leer

D=BASE.parent/'Camara1080_a20'
M=('EVM','PVM','Riesz')


def publicar(nombre,texto):
    archivo=D/nombre
    temporal=archivo.with_suffix(archivo.suffix+'.nuevo')
    temporal.write_text(texto,encoding='utf-8',newline='')
    os.replace(temporal,archivo)


def guardar(nombre,filas):
    if not filas: return
    s=io.StringIO(newline='')
    w=csv.DictWriter(s,fieldnames=list(filas[0]))
    w.writeheader()
    w.writerows(filas)
    publicar(nombre,'\ufeff'+s.getvalue())


def comprobar(f,d,m,a,entrada):
    r=leer(d/(m+'_lectura.json'))
    assert (r['ancho'],r['alto'],r['cuadros'])==(1920,1080,f['n'])
    assert r['regiones1080']==entrada['regiones1080'] and abs(r['fps']-entrada['fps'])<.1
    if not a: return r,''
    met=leer(d/(m+'.json'))
    assert met['metodo']==m and met['id']==f['id'] and met['fuente']==f['archivo']
    assert met['alpha']==a and met['wiener']==0 and met['calidadMPEG4']==95
    assert met['fs']==f['fs'] and met['banda']==f['banda'] and met['f0']==f['f0']
    assert met['cuadrosPrevistos']==r['cuadros'] and met['fpsSalida']==r['fps']
    assert (d/(m+'.mp4')).stat().st_size>1024
    b=met['bloque']
    if m=='EVM':
        assert b['lambda']==16 and b['croma']==0 and b['cuadros']==4 and b['pixeles']==65536
    elif m=='PVM':
        assert b['sigma']==3 and b['orientaciones']==4 and b['piramide']=='octave'
        assert b['bytesBloque']==24*2**20 and np.sum(b['bandasPorGrupo'])==32
    else:
        assert 'estado continuo' in b and 'sigma 2' in b
    return r,met['segundos']


def toma(ficha,consistente):
    id=ficha['id']; grupo=ficha['grupo']
    f=leer(REF/id/'plan.json')
    base=BASE/id
    assert (ROOT/'Data/Originales/CamaraPropia'/f['archivo']).stat().st_size==int(ficha['bytes'])
    assert f['archivo']==ficha['archivo'] and f['n']==int(ficha['n_leidos'])
    p=np.genfromtxt(D/id/'perfiles.csv',names=True,delimiter=',')
    assert np.array_equal(p['cuadro'],np.arange(1,f['n']+1))
    w=slice(f['inicio']-1,f['fin'])
    fs=f['fs']; f0=f['f0']
    lim=(.6,14) if grupo=='celular' else (10,200)
    orig=leer(base/'Entrada_lectura.json')
    assert abs(orig['fps']-f['fps'])<.2
    controles=[(4,m) for m in M if (base/(m+'_lectura.json')).exists()]
    filas=[]
    for a,m in [(0,'Entrada')]+controles+[(20,m) for m in M]:
        d=D/id if a==20 else base
        r,tiempo=comprobar(f,d,m,a,orig)
        k=f'{m}_{a}' if a else 'Entrada'
        x=p['x_'+k][w]; err=p['error_'+k][w]
        y=serie(d,m,f); y8=serie(d,m+'_8x8',f)
        n=len(x)
        assert n==len(y)==len(y8) and np.isfinite(x+err).all()
        amp,ang,res,snr=ajuste(x,fs,f0)
        g,_,_,sg=ajuste(y['x'],fs,f0)
        g8=ajuste(y8['x'],fs,f0)[0]
        if not a: a0,ang0,g0,g80=amp,ang,g,g8
        hz,mag=espectro(x,fs)
        top=np.flatnonzero((mag[1:-1]>=mag[:-2]) & (mag[1:-1]>mag[2:]))+1
        p1,p2=[pico(z,fs,lim) for z in np.array_split(x,2)]
        principal=pico(x,fs,lim)
        filas.append(dict(id=id,grupo=grupo,metodo=m,alpha=a,cuadros=f['n'],fps_mp4=r['fps'],
            fs_Hz=fs,f0_Hz=f0,desde_Hz=f['banda'][0],hasta_Hz=f['banda'][1],
            entrada_consistente=consistente,ventana=n,df_Hz=fs/n,pico_perfil_Hz=principal,
            pico_amplio_Hz=hz[top[np.argmax(mag[top])]] if len(top) else 0,
            pico_primera_Hz=p1,pico_segunda_Hz=p2,recorrido_perfil_px=2*amp,ganancia_perfil=amp/a0,
            fase_perfil_grados=ang,desfase_perfil_grados=giro(ang,ang0),residuo_perfil_px=res,
            ajuste_perfil_dB=snr,error_forma_Y8=np.sqrt(np.mean(err**2)),p95_error_forma_Y8=np.percentile(err,95),
            limites_perfil=int(np.sum(abs(x)>=18)),recorrido_gradiente_px=2*g,ganancia_gradiente=g/g0,
            ajuste_gradiente_dB=sg,ganancia_lectura_8x8=g8/g80,extremos_ROI_pct=100*np.mean(y['extremos']),
            ruido_pared_Y8=np.sqrt(np.mean(y['varPaso'][1:])),segundos_motor=tiempo))
    if id=='C0075':
        anterior=csv_leer(D/id/'comparacion.csv')
        assert len(anterior)==len(filas)
        for ant,r in zip(anterior,filas):
            assert ant['metodo']==r['metodo'] and int(ant['alpha'])==r['alpha']
            for campo in ['ganancia_perfil','recorrido_perfil_px','error_forma_Y8','ajuste_perfil_dB']:
                assert abs(float(ant[campo])-r[campo])<1e-7
    return filas


def comparar(filas):
    ind={(r['id'],r['metodo'],r['alpha']):r for r in filas}
    assert len(ind)==len(filas)
    for r in filas:
        if r['alpha']!=20: continue
        id,m=r['id'],r['metodo']
        e=ind[id,'Entrada',0]; a=ind.get((id,m,4))
        yield dict(id=id,grupo=r['grupo'],metodo=m,f0_Hz=r['f0_Hz'],entrada_consistente=r['entrada_consistente'],
            entrada_px=e['recorrido_perfil_px'],recorrido_a4_px=a['recorrido_perfil_px'] if a else '',
            recorrido_a20_px=r['recorrido_perfil_px'],ganancia_a20=r['ganancia_perfil'],
            cambio_ajuste_dB=r['ajuste_perfil_dB']-e['ajuste_perfil_dB'],
            error_a4_Y8=a['error_forma_Y8'] if a else '',error_a20_Y8=r['error_forma_Y8'],
            cambio_error_Y8=r['error_forma_Y8']-a['error_forma_Y8'] if a else '',
            cambio_pared_pct=100*(r['ruido_pared_Y8']/e['ruido_pared_Y8']-1),
            extremos_pct=r['extremos_ROI_pct'],contactos_limite=e['limites_perfil']+r['limites_perfil'],
            cambio_fase_grados=r['desfase_perfil_grados'],segundos=r['segundos_motor'])


def generar(final):
    inv=csv_leer(REF/'inventario.csv')
    assert len(inv)==17 and sum(int(i['n_leidos']) for i in inv)==6918
    criterio={r['id']:int(r['consistente']) for r in csv_leer(BASE/'metricas.csv')
              if r['metodo']=='Entrada' and r['lectura']=='nativa'}
    log=D/'limpieza.jsonl'
    cierres={z['id']:z for z in map(json.loads,log.read_text(encoding='utf-8').splitlines())} if log.exists() else {}
    filas=[]
    for i in inv:
        if (D/i['id']/'perfiles.csv').exists():
            filas.extend(toma(i,criterio[i['id']]))
    comp=list(comparar(filas))
    salida=[r for r in filas if r['alpha']==20]
    cuadros=sum(r['cuadros'] for r in salida)
    assert len(comp)==len(salida)
    if final or len(comp)==51:
        assert len(comp)==len(list(D.glob('*/*.mp4')))==51 and cuadros==20754
        assert len(filas)==104 and sum(r['recorrido_a4_px']!='' for r in comp)==36
        assert sum(r['cuadros'] for r in salida if r['id']!='C0075')==18990
        assert set(cierres)==set(criterio)-{'C0075'}
        for z in cierres.values():
            assert z['carpeta_liberada'] and z['matlab']==z['pilas_al_cierre']==z['mp4_temp_al_cierre']==0
    guardar('metricas.csv',filas)
    guardar('comparacion.csv',comp)
    from visorA20 import pagina
    publicar('informe.html',pagina(inv,filas,comp,criterio,cuadros,cierres))
    print('Verificados',len(comp),'de 51 videos a 1920 x 1080,',cuadros,'cuadros.',flush=True)


if __name__=='__main__': generar('--final' in sys.argv)
