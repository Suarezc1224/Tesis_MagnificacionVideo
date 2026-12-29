"""Comparación C0075 a igual resolución. Ejecutar después de perfilC0075."""
import csv
from pathlib import Path
import sys
import numpy as np

A=Path(__file__).resolve().parent
sys.path.insert(0,str(A.parent/'CamaraPropia'))
from evaluar import ROOT, D as REF, leer, serie, ajuste, giro, pico

BASE=REF.parent/'Camara1080/C0075'
D=REF.parent/'Camara1080_a20/C0075'
PLAN=leer(REF/'C0075/plan.json')
FS=PLAN['fs']
F0=PLAN['f0']
VENTANA=slice(PLAN['inicio']-1,PLAN['fin'])
METODOS=('EVM','PVM','Riesz')


def calcular():
    assert FS==1000 and PLAN['n']==588 and PLAN['fps']==25
    perf=np.genfromtxt(D/'perfiles.csv',names=True,delimiter=',')
    assert np.array_equal(perf['cuadro'],np.arange(1,589))
    medidas=[]
    for a,m in [(0,'Entrada')]+[(a,m) for a in (4,20) for m in METODOS]:
        d=D if a==20 else BASE
        k=f'{m}_{a}' if a else 'Entrada'
        ruta=d/(m+'.mp4') if a else ROOT/'Data/Originales/CamaraPropia'/PLAN['archivo']
        assert ruta.is_file() and ruta.stat().st_size>1024
        info=leer(d/(m+'_lectura.json'))
        assert (info['ancho'],info['alto'],info['fps'],info['cuadros'])==(1920,1080,25,588)
        assert info['regiones1080']==leer(BASE/'Entrada_lectura.json')['regiones1080']
        if a:
            meta=leer(d/(m+'.json'))
            assert meta['metodo']==m and meta['alpha']==a and meta['fuente']==PLAN['archivo']
            assert meta['fs']==FS and meta['f0']==F0 and meta['banda']==PLAN['banda']
            assert meta['calidadMPEG4']==95 and meta['wiener']==0
            assert meta['bloque']==leer(BASE/(m+'.json'))['bloque']
        y=serie(d,m,PLAN)
        x=perf['x_'+k][VENTANA]
        error=perf['error_'+k][VENTANA]
        assert len(x)==len(y)==472 and np.isfinite(x+error).all()
        amp,ang,res,snr=ajuste(x,FS,F0)
        g,_,_,gsnr=ajuste(y['x'],FS,F0)
        if not a: a0,ang0,g0=amp,ang,g
        medidas.append(dict(metodo=m,alpha=a,cuadros=588,fs_Hz=FS,fps_mp4=25,f0_Hz=F0,
            pico_perfil_Hz=pico(x,FS,(10,200)),recorrido_perfil_px=2*amp,ganancia_perfil=amp/a0,
            fase_perfil_grados=ang,desfase_perfil_grados=giro(ang,ang0),residuo_perfil_px=res,
            ajuste_perfil_dB=snr,error_forma_Y8=np.sqrt(np.mean(error**2)),p95_error_forma_Y8=np.percentile(error,95),
            limites_perfil=int(np.sum(abs(x)>=18)),recorrido_gradiente_px=2*g,ganancia_gradiente=g/g0,
            ajuste_gradiente_dB=gsnr,extremos_ROI_pct=100*np.mean(y['extremos']),
            ruido_pared_Y8=np.sqrt(np.mean(y['varPaso'][1:])),segundos_motor=meta['segundos'] if a else ''))
    # Dos extremos consecutivos de la componente de entrada cerca del centro.
    periodo=FS/F0
    centro=(len(x)-1)/2
    t0=-ang0/360*periodo
    t0+=round((centro-periodo/4-t0)/periodo)*periodo
    cuadros=[PLAN['inicio']+round(t0+j*periodo/2) for j in (0,1)]
    assert all(PLAN['inicio']<=t<=PLAN['fin'] for t in cuadros)
    return medidas,cuadros


if __name__=='__main__':
    filas,extremos=calcular()
    for r in filas:
        print(r['metodo'],r['alpha'],*[round(r[k],3) for k in (
            'recorrido_perfil_px','recorrido_gradiente_px','ajuste_perfil_dB','desfase_perfil_grados',
            'error_forma_Y8','extremos_ROI_pct','ruido_pared_Y8','limites_perfil')])
    print('Cuadros de inspección',extremos)
    with (D/'comparacion.csv').open('w',encoding='utf-8-sig',newline='') as h:
        w=csv.DictWriter(h,fieldnames=list(filas[0]))
        w.writeheader()
        w.writerows(filas)
    from visorC0075 import pagina
    (D/'informe.html').write_text(pagina(filas,extremos),encoding='utf-8')
