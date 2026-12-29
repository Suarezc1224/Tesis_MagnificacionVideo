"""Medidas descriptivas sobre series de los AVI. No procesa de nuevo los videos."""
import csv, json
from pathlib import Path
import numpy as np

ROOT=Path(__file__).resolve().parents[3]
D=ROOT/'Data/resultados/CamaraPropia'
METODOS=('Entrada','EVM','PVM','Riesz')


def leer(p):
    return json.loads(p.read_text(encoding='utf-8'))


def tabla(p,filas):
    with p.open('x',newline='',encoding='utf-8-sig') as f:
        w=csv.DictWriter(f,fieldnames=filas[0])
        w.writeheader()
        w.writerows(filas)


def detrend(x):
    t=np.linspace(-1,1,len(x))
    return x-x.mean()-t*(t@x)/(t@t)


def espectro(x,fs):
    n=len(x)
    w=np.hanning(n)
    return np.fft.rfftfreq(8*n,1/fs), 2*abs(np.fft.rfft(detrend(x)*w,n=8*n))/w.sum()


def pico(x,fs,lim):
    f,a=espectro(x,fs)
    ix=np.where((f>=lim[0]) & (f<=lim[1]))[0]
    return f[ix[np.argmax(a[ix])]]


def ajuste(x,fs,f0):
    t=np.arange(len(x))/fs
    ang=2*np.pi*f0*t
    m=np.column_stack((np.ones(len(x)),t-t.mean(),np.cos(ang),np.sin(ang)))
    c=np.linalg.lstsq(m,x,rcond=None)[0]
    res=np.sqrt(np.mean((x-m@c)**2))
    amp=np.hypot(*c[2:])
    return amp,np.degrees(np.arctan2(-c[3],c[2])),res,20*np.log10(amp/np.sqrt(2)/res)


def giro(a,b):
    return (a-b+180)%360-180


def serie(d,clave,f):
    y=np.genfromtxt(d/(clave+'.csv'),delimiter=',',names=True)
    assert len(y)==f['n'] and np.array_equal(y['cuadro'],np.arange(len(y))+1)
    for k in y.dtype.names:
        assert np.isfinite(y[k][int(k=='varPaso'):]).all()
    return y[f['inicio']-1:f['fin']]


def medir(d,clave,f,ref):
    y=serie(d,clave,f)
    fs=f['fs']; f0=f['f0']; df=fs/len(y)
    x=y['x']; lim=(.6,14) if f['id'][0]=='M' else (10,200)
    if f.get('criterio')=='Banda baja exploratoria': lim=(1,200)
    p=pico(x,fs,lim)
    hz,mag=espectro(x,fs)
    cimas=np.flatnonzero((mag[1:-1]>=mag[:-2]) & (mag[1:-1]>mag[2:]))+1
    libre=hz[cimas[np.argmax(mag[cimas])]]
    fc=ref['pico_amplio_Hz'] if ref else libre
    ac=ajuste(x,fs,fc)[0]
    h1,h2=np.array_split(x,2)
    p1=pico(h1,fs,lim); p2=pico(h2,fs,lim)
    amp,fase,res,snr=ajuste(x,fs,f0)
    ab,fb,_,_=ajuste(y['refX'],fs,f0)
    dif=ajuste(x-y['refX'],fs,f0)[0]
    b=ajuste(y['brillo'],fs,f0)
    info={} if 'Entrada' in clave else leer(d/(clave+'.json'))
    if info:
        assert info['cuadros']==f['n'] and info['fs']==fs and info['fuente']==f['archivo']
        assert info['metodo']==clave.split('_')[-1] and abs(info['fpsSalida']-f['fps'])<.01
        assert info['banda']==f['banda'] and info['wiener']==(f['sigma'] if clave.startswith('W_') else 0)
        assert (d/(clave+'.avi')).stat().st_size>1024
    if not ref:
        assert abs(p-f0)<df/7,'Revisar el máximo de entrada'
    return dict(id=f['id'],registro=clave,fs_Hz=fs,n_ventana=len(y),df_Hz=df,f0_Hz=f0,
                ciclos_ventana=f0/df,pico_amplio_Hz=libre,amplitud_fc_px=ac,
                ganancia_fc=ac/ref['amplitud_fc_px'] if ref else 1,
                fc_en_banda=int(f['banda'][0]<=fc<=f['banda'][1]),
                pico_Hz=p,pico1_Hz=p1,pico2_Hz=p2,amplitud_px=amp,
                ganancia=amp/ref['amplitud_px'] if ref else 1,
                fase_grados=fase,cambio_fase_grados=giro(fase,ref['fase_grados']) if ref else 0,
                residuo_px=res,arm_res_dB=snr,inferior_px=ab,fase_inf_grados=fb,diferencial_px=dif,
                luz_pared_Y=y['brillo'].mean(),amplitud_pared_Y=b[0],pico_pared_Hz=pico(y['brillo'],fs,(df,fs/2)),
                ruido_paso_Y=np.sqrt(y['varPaso'][1:].mean()),rms_pared_Y=np.sqrt(y['varFondo'].mean()),
                extremos_pct=100*y['extremos'].mean(),seg_motor=info.get('segundos',''),
                fps_motor=f['n']/info['segundos'] if info else '',seg_pre=info.get('preSegundos',''),
                consistente=int(snr>=0 and max(abs(p1-p2),abs(p1-f0),abs(p2-f0))<=2*df
                                and min(f0-lim[0],lim[1]-f0)>df/8))


def comparar(r,w):
    dr=100*(w['ruido_paso_Y']/r['ruido_paso_Y']-1)
    da=100*(w['amplitud_px']/r['amplitud_px']-1)
    dp=giro(w['fase_grados'],r['fase_grados'])
    df=abs(w['pico_Hz']-r['pico_Hz'])/r['df_Hz']
    return dict(id=r['id'],registro=r['registro'],ruido_pct=dr,amplitud_pct=da,
                fase_grados=dp,pico_intervalos=df,
                cumple_par=int(dr<=-5 and abs(da)<=5 and abs(dp)<=10 and df<=.5+1e-8))


def reducir(d,f):
    y=serie(d,'Entrada',f); fs=f['fs']; f0=f['f0']
    x=detrend(y['x']); n=len(x)
    freq=np.fft.rfftfreq(n,1/fs); z=np.fft.rfft(x)
    pared=y['brillo']
    fl=pico(pared,fs,(fs/n,fs/2))
    for paso in (4,10,20,33):
        hz=fs/paso
        filtrada=np.fft.irfft(z*(freq<hz/2),n=n)
        alias=abs((f0+hz/2)%hz-hz/2)
        # El primer bin independiente y Nyquist delimitan la búsqueda en banda base.
        r=x[::paso]; u=filtrada[::paso]; limite=(hz/len(r),hz/2)
        bruto=pico(r,hz,limite); aa=pico(u,hz,limite)
        picos=[pico(x[j::paso],hz,(hz/len(x[j::paso]),hz/2)) for j in range(paso)]
        yield dict(id=f['id'],f0_Hz=f0,paso=paso,fs_Hz=hz,n=len(r),nyquist_Hz=hz/2,
                   pared_original_Hz=fl,pared_amplitud_Y=ajuste(pared,fs,fl)[0],
                   pared_alias_teorico_Hz=abs((fl+hz/2)%hz-hz/2),
                   pared_directo_Hz=pico(pared[::paso],hz,limite),
                   fuera=int(f0>=hz/2),plegado_teorico_Hz=alias,pico_directo_Hz=bruto,
                   pico_antialias_Hz=aa,distancia_directo_Hz=abs(bruto-alias),
                   muestras_ciclo=hz/f0,pico_desfase_min_Hz=min(picos),pico_desfase_max_Hz=max(picos),
                   error_rms_px=np.sqrt(np.mean((r-u)**2)),
                   energia_desde_nyquist_pct=100*((x-filtrada)@(x-filtrada))/(x@x))


def evaluar(completo=True):
    met=[]; pares=[]; sub=[]; inv=[]
    registros={a['archivo']:a for a in leer(D/'lectura.json')}
    with (D/'mp4.csv').open(encoding='utf-8') as h:
        mp4={a['archivo']:a for a in csv.DictReader(h)}
    for plan in sorted(D.glob('*/plan.json')):
        d=plan.parent; f=leer(plan); id=f['id']; archivo=f['archivo']
        grupo='celular' if id.startswith('M') else 'recorte' if id.endswith('T') else 'Sony'
        if not completo and not (d/'Entrada.csv').exists(): continue
        a=registros[archivo]; b=mp4[archivo]
        assert f['n']==a['n']==int(b['n_mp4']) and d.name==id
        if grupo=='Sony':
            assert int(b['n_rtmd'])==f['n'] and float(b['fps_rtmd'])==int(b['captura_xml'])==1000
            sub.extend(reducir(d,f))
        seleccion='absoluta' if f['sigma'] else 'ninguna'
        if not f['sigma'] and 10<=f['luzNativa']<=80 and f['ruidoNativo']/f['luzNativa']>=.05:
            if completo or (d/'planW.json').exists():
                extra=leer(d/'planW.json')
                assert all(extra[k]==f[k] for k in ['id','regiones','banda','recorte','n','fs','f0'])
                f=extra
                seleccion='relativa'
        filas={}
        for pref in (['','W_'] if f['sigma'] else ['']):
            for m in METODOS:
                k=pref+m
                if not completo and (not (d/(k+'.csv')).exists() or
                        (m!='Entrada' and not (d/(k+'.json')).exists())): continue
                filas[k]=medir(d,k,f,filas.get('Entrada'))
                met.append(filas[k])
        e=filas['Entrada']
        if f['sigma'] and len(filas)==8:
            par=[comparar(filas[m],filas['W_'+m]) for m in METODOS]
            pasa=int(e['consistente'] and all(r['cumple_par'] for r in par))
            pares.extend([dict(r,recomendar_toma=pasa) for r in par])
        inv.append(dict(id=id,grupo=grupo,**b,fps_lector=a['fpsMatlab'],n_leidos=a['n'],
                        iguales_malla=a['igualesMalla'],fs_analisis=f['fs'],
                        tiempo_serie_s=f['n']/f['fs'],f0_Hz=f['f0'],desde_Hz=f['banda'][0],hasta_Hz=f['banda'][1],
                        pared_Y=f['luzNativa'],ruido_nativo_Y=f['ruidoNativo'],ruido_reducido_Y=f['ruido'],
                        criterio=seleccion,sigma_W=f['sigma'],grad_x=f['gradienteX'][0],consistente=e['consistente']))
    if completo:
        assert len(inv)==len(mp4)==len(registros)==17 and sum(r['n_leidos'] for r in inv)==6918
        assert len(sub)==32 and len(met)==68+len(pares)
    return inv,met,pares,sub


def baja():
    d=D/'C0093'
    f=leer(d/'planB.json')
    entrada=medir(d,'Entrada',f,None)
    assert abs(entrada['pico_amplio_Hz']-f['f0'])<1e-6
    entrada['registro']='B_Entrada'
    return [entrada]+[medir(d,'B_'+m,f,entrada) for m in METODOS[1:]]


if __name__=='__main__':
    for nombre,filas in zip(('inventario','metricas','wiener','submuestreo','banda_baja'),(*evaluar(),baja())):
        print(nombre,len(filas))
        if filas: tabla(D/(nombre+'.csv'),filas)
