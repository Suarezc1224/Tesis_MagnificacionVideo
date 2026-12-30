"""Mediciones desde los perfiles ya validados. Nunca abre las pilas de MATLAB."""
from cola import D, ROOT, IDS, completo
from pathlib import Path
from html import escape
from urllib.parse import quote
import json, math, sys, os, csv, io
import numpy as np

def leer(p):
    return json.loads(p.read_text(encoding='utf-8-sig'))

def publicar(nombre,txt):
    p=D/nombre
    t=D/f'.{nombre}.{os.getpid()}.tmp'
    t.write_text(txt,encoding='utf8')
    try:
        t.replace(p)
    except PermissionError:
        t.unlink(missing_ok=True)
        if '--final' in sys.argv: raise

def tabla(nombre,filas):
    if not filas: return
    s=io.StringIO()
    w=csv.DictWriter(s,fieldnames=filas[0].keys())
    w.writeheader()
    w.writerows(filas)
    publicar(nombre,'\ufeff'+s.getvalue())

def medir(f,key,ref,tipo):
    s=f[key]
    t=np.arange(f['n'])/f['fs']
    ii=(t>=.1*f['duracion']-1e-10)&(t<.9*f['duracion']-1e-10)
    x,err,luz=[np.asarray(s[k],dtype=float).reshape(f['n'])[ii] for k in ('x','error','pared')]
    assert all(np.isfinite(z).all() for z in (x,err,luz))
    u=t[ii]
    w=2*np.pi*u*f['f0']
    X=np.column_stack((np.ones_like(u),u-u.mean(),np.cos(w),np.sin(w)))
    c,_,r,_=np.linalg.lstsq(X,x,rcond=None)
    assert r==4 and len(u)>4
    amp=math.hypot(*c[2:])
    fase=math.degrees(math.atan2(-c[3],c[2]))
    rms=float(np.sqrt(np.mean((x-X@c)**2)))
    refamp=amp if ref is None else ref['amplitud_px']
    base=fase if ref is None else ref['fase_deg']
    flags=[]
    if len(u)<20: flags.append('ventana corta')
    if amp<=rms: flags.append('amplitud <= residuo RMS')
    if ref and refamp<=ref['residuo_px']: flags.append('entrada débil')
    if np.any(abs(x)>=18): flags.append('límite de búsqueda')
    return dict(id=f['id'],grupo=tipo,rama=f['rama'],fs_Hz=f['fs'],fps_archivo=f['fpsLeidos'],
        metodo=f['metodo'],alpha=f['alpha'],etapa=key,n=f['n'],n_ajuste=len(x),f0_Hz=f['f0'],
        desde_Hz=f['banda'][0],hasta_Hz=f['banda'][1],amplitud_px=amp,
        ganancia=amp/refamp if refamp>1e-9 else None,fase_deg=fase,
        desfase_deg=(fase-base+180)%360-180,residuo_px=rms,error_perfil_Y=float(err.mean()),
        sd_pared_Y=float(luz.std()),limites=int(sum(abs(x)>=18)),motor_s=f.get('segundos',''),
        avisos=' | '.join(flags))

def link(ruta,txt):
    return f'<a href="{quote(str(ruta))}">{escape(txt)}</a>'

def fmt(v):
    return '—' if v is None else f'{v:.3f}'

estado=leer(D/'estado.json')
medidas=[]; pares=[]; filas=[]; vistos={}; montajes=0; salidas=0; cuadros=0; total=0
for id in IDS:
    base=D/id
    p=leer(ROOT/'Data/resultados/CamaraPropia'/id/'plan.json')
    tipo='celular' if id.startswith('M') else ('recorte' if id.endswith('T') else 'Sony')
    ramas=['celular'] if tipo=='celular' else ['Hz30','Hz1000']
    derivada=(p['n']-1)*30//1000+1
    total+=9*(p['n']+(derivada if tipo!='celular' else 0))
    original=link('../../Originales/CamaraPropia/'+p['archivo'],id)
    if (base/'Hz30.mj2').is_file(): original+=' · '+link(id+'/Hz30.mj2','MJ2')
    for rama in ramas:
        datos=base/rama/'Entrada_0/datos.json'
        if not datos.is_file(): continue
        ent=leer(datos)
        n=derivada if rama=='Hz30' else p['n']
        fs=30 if rama=='Hz30' else p['fs']
        banda=[p['banda'][0],min(14,p['banda'][1])]
        assert (ent['id'],ent['rama'],ent['metodo'],ent['n'],ent['fs'])==(id,rama,'Entrada',n,fs)
        assert np.allclose(ent['banda'],banda) and math.isclose(ent['f0'],p['f0'])
        ref=medir(ent,'leido',None,tipo)
        medidas.append(ref)
        for a in (5,10,20):
            for m in ('EVM','PVM','Riesz'):
                q=base/rama/f'{m}_{a}'
                if not (q/'datos.json').is_file(): continue
                f=leer(q/'datos.json')
                assert (f['id'],f['rama'],f['metodo'],f['alpha'],f['n'],f['fs'])==(id,rama,m,a,n,fs)
                assert np.allclose(f['banda'],banda) and math.isclose(f['f0'],p['f0']) and abs(f['fpsLeidos']-ent['fpsLeidos'])<.2
                assert (q/'video.mp4').stat().st_size>0
                pre=medir(f,'antes',ref,tipo)
                post=medir(f,'leido',ref,tipo)
                medidas.extend([pre,post])
                vistos[id,rama,m,a]=(post,pre,ref)
                salidas+=1; cuadros+=n
    for a in (5,10,20):
        comp=base/f'Comparativo_{a}'
        enlace='—'
        if (comp/'datos.json').is_file():
            z=leer(comp/'datos.json')
            assert (z['id'],z['alpha'],z['n'],z['doble'])==(id,a,p['n'],tipo!='celular')
            assert z['maxRMS']<18 and (comp/'video.mp4').stat().st_size>0
            enlace=link(f'{id}/Comparativo_{a}/video.mp4','Ver montaje')
            montajes+=1
        celdas=[]
        for m in ('EVM','PVM','Riesz'):
            items=[]
            for rama in ramas:
                if (id,rama,m,a) not in vistos:
                    items.append('—'); continue
                v=vistos[id,rama,m,a][0]
                items.append(link(f'{id}/{rama}/{m}_{a}/video.mp4',fmt(v['ganancia'])+'×'+(' *' if v['avisos'] else '')))
            celdas.append(' / '.join(items))
            if tipo!='celular' and all((id,r,m,a) in vistos for r in ramas):
                l,u,rl=vistos[id,'Hz30',m,a]
                h,v,rh=vistos[id,'Hz1000',m,a]
                pares.append(dict(id=id,grupo=tipo,alpha=a,metodo=m,n30=l['n'],n1000=h['n'],
                    entrada30_px=rl['amplitud_px'],entrada1000_px=rh['amplitud_px'],
                    ganancia30=l['ganancia'],ganancia1000=h['ganancia'],
                    antes30=u['ganancia'],antes1000=v['ganancia'],
                    residuo30_px=l['residuo_px'],residuo1000_px=h['residuo_px'],
                    fase30_deg=l['desfase_deg'],fase1000_deg=h['desfase_deg'],
                    error30_Y=l['error_perfil_Y'],error1000_Y=h['error_perfil_Y'],
                    tiempo30_s=l['motor_s'],tiempo1000_s=h['motor_s'],
                    avisos30=l['avisos'],avisos1000=h['avisos']))
        filas.append('<tr>'+''.join(f'<td>{s}</td>' for s in (original,tipo,a,*celdas,enlace))+'</tr>')

if '--final' in sys.argv:
    assert all(completo(id) for id in IDS)
    assert (salidas,montajes,cuadros,len(medidas),len(pares))==(243,51,total,513,90)
    assert all((D/id/'Hz30.mj2').stat().st_size for id in IDS if id.startswith('C'))
    cierres=[json.loads(s) for s in (D/'recursos.jsonl').read_text().splitlines()]
    for id in IDS:
        c=[r for r in cierres if r['id']==id][-1]
        assert c['liberado'] and not c['pilas'] and c['codigo']==0
tabla('mediciones.csv',medidas)
tabla('pares.csv',pares)
enlaces=[link('../00_Inicio.html','Índice general'),link('../../../Reportes/PruebasVM/CamaraFPS/PROTOCOLO.md','Protocolo')]
for archivo in ['mediciones.csv','pares.csv','recursos.jsonl']:
    if (D/archivo).is_file(): enlaces.append(link(archivo,archivo))
logs=sorted(D.glob('cola_*.log'))
avance=''
if logs:
    enlaces.append(link(logs[-1].name,'Registro'))
    with logs[-1].open('rb') as log:
        log.seek(max(0,logs[-1].stat().st_size-2048))
        lineas=log.read().decode('utf8','replace').splitlines()
        if lineas: avance=escape(lineas[-1][:180])
resumen=[]
for m in ('EVM','PVM','Riesz'):
    for a in (5,10,20):
        grupo=[p for p in pares if p['grupo']=='Sony' and p['metodo']==m and p['alpha']==a]
        if not grupo: continue
        def med(k):
            vals=[p[k] for p in grupo if p[k] is not None]
            return fmt(np.median(vals)) if vals else '—'
        celdas=[m,a,len(grupo),*(med(k+'30')+' / '+med(k+'1000') for k in ['antes','ganancia']),
            med('residuo30_px')+' / '+med('residuo1000_px'),med('tiempo30_s')+' / '+med('tiempo1000_s')]
        resumen.append('<tr>'+''.join(f'<td>{s}</td>' for s in celdas)+'</tr>')
analisis='<p>Las medianas aparecerán al cerrar el primer par Sony.</p>'
if resumen:
    analisis='<table><tr><th>Método</th><th>α</th><th>Pares</th><th>Ganancia RGB8</th><th>Ganancia MP4</th><th>Residuo MP4 (px)</th><th>Motor (s)</th></tr>'+''.join(resumen)+'</table>'
disco,ram,comp=estado['GB']
html=f"""<!doctype html><html lang="es"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Cámara propia · Serie de muestreo</title>
<style>
body{{margin:auto;max-width:1150px;padding:24px;background:#eff4f6;color:#163046;font:16px/1.5 'Segoe UI',sans-serif}}
header,section{{padding:20px 26px;border-radius:14px;margin:18px 0;background:white;overflow-x:auto}}
header{{background:#112f43;color:white}} h1,h2,p{{margin:8px 0}}header b{{color:#89eed7}}
nav{{display:flex;gap:22px;flex-wrap:wrap}}a{{color:#006762;font-weight:600}}table{{border-collapse:collapse;width:100%;white-space:nowrap;font-size:14px}}
td,th{{padding:10px;text-align:left;border-bottom:1px solid #dce8ed}}th{{background:#def1ee}}
tr:hover{{background:#f0f7f9}}small{{display:block;overflow-wrap:anywhere}}
</style><nav>{' '.join(enlaces)}</nav>
<header><h1>Cámara propia · 17 tomas</h1>
<b>{estado['estado']} · {salidas}/243 salidas · {montajes}/51 montajes</b>
<p>{cuadros:,} de {total:,} cuadros de salida verificados</p>
<small>Último registro local {estado['fecha'].replace('T',' ')} · {disco:.2f} GB de disco y {ram:.2f} GB de RAM disponibles · PID {estado['pid']}</small>
<small>{avance}</small><small>Recargar para ver cambios. Si la hora deja de avanzar, comprobar el proceso y el registro.</small></header>
<section><h2>Comparación por método</h2>
<p>Medianas de pares Sony confirmados, en orden 30 / 1000 Hz. La ganancia se calcula sobre la entrada de cada rama. RGB8 se mide antes de codificar y MP4 después.</p>
{analisis}
<p>A 1000 Hz se observan más posiciones por ciclo y se conserva la información que atenúa el filtro de reducción. También aumentan el tiempo de cómputo y el espacio para las pilas. Las dos ramas cubren la misma toma breve. La duración limita la resolución espectral.</p>
<p>La versión derivada tiene entre 8 y 25 cuadros. El filtrado previo, los bordes y el arranque causal de Riesz pueden influir en la ganancia. Revisar también residuo, fase, fondo y deformación del perfil en los CSV. Una ganancia mayor por sí sola no demuestra mayor fidelidad.</p></section>
<section><h2>Videos y ganancia medida en los MP4</h2>
<p>Los enlaces de cada método abren la salida a 30 / 1000 Hz. Los recortes usan el reloj inferido de la Sony. Los celulares tienen una sola salida por método y α con el reloj de la exportación. MJ2 enlaza la entrada derivada de 30 Hz.</p>
<p>El asterisco indica ventana de menos de 20 muestras, señal débil o contacto con el límite de búsqueda. El guion marca una salida pendiente o una ganancia indefinida.</p>
<table><tr><th>Entrada</th><th>Grupo</th><th>α</th><th>EVM</th><th>PVM</th><th>Riesz</th><th>Comparativo</th></tr>{''.join(filas)}</table></section></html>"""
publicar('index.html',html)
