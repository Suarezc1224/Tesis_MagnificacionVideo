"""Actualiza únicamente las tablas y el visor de la corrida nativa."""
import csv
import io
import os
from pathlib import Path
import sys
from html import escape
from urllib.parse import quote
import numpy as np

A=Path(__file__).resolve().parent
sys.path.insert(0,str(A.parent/'CamaraPropia'))
from evaluar import D as REF, ROOT, METODOS, leer, serie, pico, ajuste, giro, espectro, reducir
D=REF.parent/'Camara1080'


def csv_leer(p):
    with p.open(encoding='utf-8-sig',newline='') as h:
        return list(csv.DictReader(h))


def actualizar(nombre,contenido):
    p=D/nombre
    tmp=p.with_suffix(p.suffix+'.nuevo')
    tmp.write_text(contenido,encoding='utf-8',newline='')
    os.replace(tmp,p)


def tabla(nombre,filas):
    if not filas: return
    s=io.StringIO(newline='')
    w=csv.DictWriter(s,fieldnames=filas[0])
    w.writeheader(); w.writerows(filas)
    actualizar(nombre,'\ufeff'+s.getvalue())


def analizar(f,met,suf,entrada,anterior,grupo):
    d=D/f['id']; k=met+suf
    y=serie(d,k,f)
    fs=f['fs']; f0=f['f0']; n=len(y); df=fs/n
    lim=(.6,14) if grupo=='celular' else (10,200)
    x=y['x']; p=pico(x,fs,lim); h1,h2=np.array_split(x,2)
    p1=pico(h1,fs,lim); p2=pico(h2,fs,lim)
    a,ang,res,snr=ajuste(x,fs,f0)
    # Segundo cálculo tras quitar nivel y pendiente a la base de ajuste.
    t=np.arange(n)/fs
    q=np.linalg.qr(np.column_stack([np.ones(n),t]))[0]
    u=np.exp(2j*np.pi*f0*t); u-=q@(q.T@u)
    mat=np.column_stack([u.real,u.imag])
    assert abs(np.linalg.norm(np.linalg.solve(mat.T@mat,mat.T@x))-a)<1e-8
    hz,amp=espectro(x,fs)
    top=np.flatnonzero((amp[1:-1]>=amp[:-2]) & (amp[1:-1]>amp[2:]))+1
    ancho=hz[top[np.argmax(amp[top])]] if len(top) else 0
    ref=ajuste(y['refX'],fs,f0)[0]
    rel=ajuste(x-y['refX'],fs,f0)[0]
    vs=leer(d/(met+'_lectura.json'))
    assert vs['cuadros']==f['n'] and [vs['ancho'],vs['alto']]==[1920,1080]
    assert abs(vs['fps']-f['fps'])<.2
    if met=='Entrada':
        if suf:
            orig=serie(REF/f['id'],'Entrada',f)
            assert max(abs(orig['x']-x))<1e-7
        tiempo=''; g=1.; fase=0.
    else:
        meta=leer(d/(met+'.json'))
        assert meta['banda']==f['banda'] and meta['fs']==fs and meta['alpha']==4 and not meta['wiener']
        assert meta['fuente']==f['archivo'] and meta['metodo']==met
        assert (d/(met+'.mp4')).stat().st_size>1024 and meta['cuadrosPrevistos']==vs['cuadros']
        tiempo=meta['segundos']
        g=a/entrada['amplitud_px']; fase=giro(ang,entrada['fase_grados'])
    return dict(id=f['id'],grupo=grupo,metodo=met,lectura='8x8' if suf else 'nativa',
                cuadros=f['n'],fps_mp4=vs['fps'],fs_Hz=fs,n_ventana=n,df_Hz=df,
                f0_Hz=f0,pico_Hz=p,pico_amplio_Hz=ancho,pico1_Hz=p1,pico2_Hz=p2,
                amplitud_px=a,ganancia=g,ganancia_128=float(anterior['ganancia']),
                fase_grados=ang,cambio_fase_grados=fase,arm_res_dB=snr,residuo_px=res,
                inferior_px=ref,diferencial_px=rel,ruido_paso_Y=np.sqrt(np.mean(y['varPaso'][1:])),
                rms_pared_Y=np.sqrt(np.mean(y['varFondo'])),extremos_pct=100*np.mean(y['extremos']),
                segundos_motor=tiempo,consistente=int(snr>=0 and
                   max(abs(p1-p2),abs(p1-f0),abs(p2-f0))<=2*df and min(f0-lim[0],lim[1]-f0)>df/8))


def calcular():
    ant={(r['id'],r['registro']):r for r in csv_leer(REF/'metricas.csv')}
    inv=csv_leer(REF/'inventario.csv')
    assert len(inv)==17
    resultados=[]; comparacion=[]; sub=[]
    for a in inv:
        id=a['id']; f=leer(REF/id/'plan.json')
        assert (ROOT/'Data/Originales/CamaraPropia'/f['archivo']).stat().st_size==int(a['bytes'])
        if not (D/id/'Entrada_lectura.json').exists(): continue
        if a['grupo']=='Sony':
            assert int(a['n_rtmd'])==f['n'] and float(a['fps_rtmd'])==int(a['captura_xml'])==f['fs']==1000
            sub.extend(reducir(D/id,f))
        for m in METODOS:
            if not (D/id/(m+'_lectura.json')).exists(): continue
            z=ant[id,m]
            r=analizar(f,m,'',None if m=='Entrada' else e,z,a['grupo'])
            s=analizar(f,m,'_8x8',None if m=='Entrada' else e8,z,a['grupo'])
            if m=='Entrada': e,e8=r,s
            resultados.extend([r,s])
            if m!='Entrada':
                comparacion.append(dict(id=id,grupo=a['grupo'],metodo=m,f0_Hz=f['f0'],
                    entrada_consistente=e['consistente'],ganancia_nativa=r['ganancia'],
                    ganancia_1080_leida_8x8=s['ganancia'],ganancia_128=float(z['ganancia']),
                    cambio_ganancia_igual_lectura_pct=100*(s['ganancia']/float(z['ganancia'])-1),
                    ajuste_nativo_dB=r['arm_res_dB'],ajuste_1080_leido_8x8_dB=s['arm_res_dB'],
                    ajuste_128_dB=float(z['arm_res_dB']),ruido_nativo_Y=r['ruido_paso_Y'],
                    cambio_ajuste_dB=r['arm_res_dB']-e['arm_res_dB'],
                    cambio_ruido_pct=100*(r['ruido_paso_Y']/e['ruido_paso_Y']-1),
                    ruido_1080_leido_8x8_Y=s['ruido_paso_Y'],ruido_128_Y=float(z['ruido_paso_Y'])))
    return inv,resultados,comparacion,sub


def generar():
    inv,r,c,sub=calcular()
    if len(c)==51 or '--final' in sys.argv:
        assert len(r)==136 and len(c)==51 and len(sub)==32
        assert sum(v['cuadros'] for v in r if v['lectura']=='nativa' and v['metodo']!='Entrada')==20754
        assert len(list(D.glob('*/*.mp4')))==51
        assert len({(v['id'],v['metodo'],v['lectura']) for v in r})==136
        assert len({(v['id'],v['paso']) for v in sub})==32
    tabla('metricas.csv',r); tabla('comparacion.csv',c)
    tabla('submuestreo.csv',sub)
    from visor1080 import pagina
    actualizar('informe.html',pagina(D,inv,r,c,leer,sub))
    print('Salidas decodificadas, medidas y contrastadas:',len(c),'/ 51',flush=True)
    if '--final' in sys.argv:
        print('Verificados 20754 cuadros de salida a 1920 x 1080.')


if __name__=='__main__': generar()
