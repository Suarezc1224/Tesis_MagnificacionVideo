"""Tablas y visor local. Solo incorpora AVI cerrados con una marca de lectura válida."""
import csv
from datetime import datetime
import html
import json
from pathlib import Path
import statistics
import sys
from avi import OUT, DATA, filas

METODOS=('EVM','PVM','Riesz')
ALPHAS=(5,10,20)
ENCUESTA=('O01_Vibracion_Circulo','O02_Vibracion_Cuadrado','O05_Color_Circulo','O06_Color_Cuadrado')


def publicar(ruta,datos):
    tmp=ruta.with_suffix(ruta.suffix+'.tmp')
    tmp.write_bytes(datos.encode('utf-8'))
    tmp.replace(ruta)


def tabla(nombre,rows):
    if not rows:
        return
    import io
    s=io.StringIO(newline='')
    w=csv.DictWriter(s,fieldnames=list(rows[0]))
    w.writeheader()
    w.writerows(rows)
    publicar(OUT/nombre,'\ufeff'+s.getvalue())


def medicion(path,p):
    r=json.loads(path.read_text(encoding='utf-8'))
    assert r['fs']==int(p['fs']) and r['cuadros']==int(p['n'])
    assert r['ancho']==int(p['ancho']) and r['alto']==int(p['alto'])
    assert r['f0_Hz']==float(p['f0']) and r['modo']==p['modo']
    assert Path(r['archivo']).stat().st_size==r['bytes']
    return r


def diferencia(a,b):
    return a-b if a is not None and b is not None else None


def medir():
    plan=[p for p in filas(OUT/'plan.csv') if p['nombre'] in ENCUESTA]
    assert len(plan)==8 and {(p['nombre'],int(p['fs'])) for p in plan}=={(id,fps) for id in ENCUESTA for fps in (30,1000)}
    medidas=[]
    resultados={}
    for p in plan:
        id=p['nombre']
        fs=int(p['fs'])
        d=OUT/id/p['fs']
        if not (d/'Entrada.json').exists():
            continue
        entrada=medicion(d/'Entrada.json',p)
        assert Path(entrada['archivo'])==DATA/p['ruta'] and entrada['amplitud']>0
        tipo=('Centro' if entrada['unidad']=='px' else 'Perfil de gris') if p['modo']=='Movimiento' else ('Crominancia' if p['modo']=='IQ' else 'Brillo')
        for m in METODOS:
            for a in ALPHAS:
                marca=d/f'{m}_a{a}.json'
                if not marca.exists():
                    continue
                s=medicion(marca,p)
                assert Path(s['archivo'])==marca.with_suffix('.avi')
                assert s['senal']==entrada['senal'] and s['unidad']==entrada['unidad']
                g=s['amplitud']/entrada['amplitud'] if s['amplitud'] is not None else None
                fase=diferencia(s['fase_deg'],entrada['fase_deg'])
                if fase is not None:
                    fase=(fase+180)%360-180
                row=dict(escena=id,tipo=tipo,metodo=m,alpha=a,fps=fs,cuadros=s['cuadros'],
                         baja_Hz=p['baja'],alta_Hz=p['alta'],f0_Hz=s['f0_Hz'],senal=s['senal'],unidad=s['unidad'],
                         entrada=entrada['amplitud'],salida=s['amplitud'],ganancia=g,
                         cambio_fase_deg=fase,pico_Hz=s['pico_Hz'],pico_entrada_Hz=entrada['pico_Hz'],
                         arm_res_dB=s['arm_res_dB'],arm_res_entrada_dB=entrada['arm_res_dB'],
                         rms_residuo=s['rms_residuo'],extremos_pct=s['extremos_pct'],
                         extremos_entrada_pct=entrada['extremos_pct'],fondo_amp=s['fondo_amp'],
                         sin_seguimiento=s['sin_seguimiento'],origen=p['ruta'],
                         video=Path(s['archivo']).relative_to(DATA).as_posix())
                medidas.append(row)
                resultados.setdefault((id,m,a),{})[fs]=row
    pares=[]
    for (id,m,a),par in resultados.items():
        if len(par)!=2:
            continue
        x,y=par[30],par[1000]
        g30,g1000=x['ganancia'],y['ganancia']
        delta=diferencia(g1000,g30)
        pct=100*delta/g30 if delta is not None and g30 else None
        r=dict(escena=id,tipo=x['tipo'],metodo=m,alpha=a,senal=x['senal'],unidad=x['unidad'],f0_Hz=x['f0_Hz'],
               G30=g30,G1000=g1000,delta_G=delta,cambio_pct=pct,
               delta_arm_res_dB=diferencia(y['arm_res_dB'],x['arm_res_dB']))
        for k in ('entrada','salida','pico_Hz','cambio_fase_deg','arm_res_dB','rms_residuo','extremos_pct','video'):
            r[k+'_30']=x[k]
            r[k+'_1000']=y[k]
        pares.append(r)
    return medidas,pares


def resumen(pares):
    rows=[]
    for tipo in ('Centro','Crominancia','Brillo','Perfil de gris'):
        for a in ALPHAS:
            for m in METODOS:
                grupo=[r for r in pares if r['tipo']==tipo and r['metodo']==m and r['alpha']==a]
                if not grupo:
                    continue
                validos=[r for r in grupo if r['delta_G'] is not None]
                fila=dict(tipo=tipo,alpha=a,metodo=m,pares=len(grupo),validos=len(validos))
                for k in ('G30','G1000','delta_G','cambio_pct','delta_arm_res_dB'):
                    v=[r[k] for r in validos if r[k] is not None]
                    fila['mediana_'+k]=statistics.median(v) if v else None
                rows.append(fila)
    return rows


def fmt(x):
    return '—' if x is None else f'{x:.3f}'.replace('.',',')


def visor(medidas,pares,res):
    def opciones(valores):
        return ''.join(f'<option>{html.escape(str(t))}</option>' for t in valores)
    def pintar(r):
        def video(fs):
            return '<a href="../../'+r['video_'+fs]+'">'+fmt(r['G'+fs])+'×</a>' if r['G'+fs] is not None else '—'
        pico=r['f0_Hz']
        marca=' ⚠' if any(r['pico_Hz_'+s] is None or abs(r['pico_Hz_'+s]-pico)>0.001 for s in ('30','1000')) else ''
        columnas=[r['escena']+marca,r['metodo'],str(r['alpha']),r['senal']+' · '+r['unidad'],
                  fmt(r['entrada_30']),fmt(r['entrada_1000']),video('30'),video('1000'),fmt(r['cambio_pct']),
                  fmt(r['pico_Hz_30']),fmt(r['pico_Hz_1000']),fmt(r['delta_arm_res_dB'])]
        return '<tr data-filtro="'+str(r['alpha'])+'|'+r['metodo']+'|'+r['tipo']+'">'+''.join('<td>'+t+'</td>' for t in columnas)+'</tr>'
    n=len(medidas)
    actual=datetime.now().strftime('%d/%m/%Y · %H:%M')
    terminada=n==72 and len(pares)==36
    texto='Verificación completa' if terminada else 'Resultados parciales'
    s=f"""<!doctype html><html lang="es"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Sintéticos de la encuesta · 30 y 1000 fps</title>
<style>
*{{box-sizing:border-box}}body{{margin:0;background:#f5f6f4;color:#182b38;font:16px/1.55 Segoe UI,Arial,sans-serif}}
main{{max-width:1440px;margin:auto;padding:4vw}}h1,h2{{line-height:1.18;letter-spacing:-.025em}}h1{{font-size:clamp(30px,4vw,52px);margin:12px 0}}
p{{max-width:90ch}}header{{border-top:5px solid #087960;padding-top:18px}}a{{color:#006a60;font-weight:600}}
nav,section{{display:flex;gap:18px;flex-wrap:wrap;margin:18px 0}}select{{font:inherit;padding:6px;border:1px solid #aebbb7;border-radius:5px}}
article{{overflow:auto;background:white;border:1px solid #d7dedb;border-radius:8px;max-height:64vh}}
table{{border-collapse:collapse;width:100%;white-space:nowrap;font-size:14px;font-variant-numeric:tabular-nums}}
th,td{{padding:9px 12px;text-align:right;border-bottom:1px solid #e2e8e6}}th{{position:sticky;top:0;background:#18384b;color:white}}
td:first-child,th:first-child{{text-align:left}}tr:hover{{background:#e8f3ef}}small{{color:#4b656d}}h2{{margin-top:32px}}
progress{{accent-color:#087960;width:min(560px,100%);height:14px;display:block;margin:8px 0}}
</style><main><header><small>{texto} · {actual} · Hora local</small><h1>Sintéticos de la encuesta a 30 y 1000 fps</h1>
<b>{n} de 72 videos verificados · {len(pares)} de 36 pares</b><progress value="{n}" max="72"></progress>
<p>O01 y O02 miden el desplazamiento del círculo y del cuadrado a 2 Hz. O05 y O06 miden el cambio de rojo y azul en las mismas figuras a 1,2 Hz.</p>
<p>La ganancia G es la amplitud a la frecuencia objetivo dividida por la de su propia entrada. El cambio porcentual usa G a 30 fps como base. α es el incremento del motor. Las entradas también difieren en codificación y cuantización.</p></header>
<nav>"""
    for archivo,label,disp in [('metricas.csv','Medidas por video',n),('comparacion.csv','Comparación por pares',pares),
                                ('resumen.csv','Resumen por método',res)]:
        if disp:
            s+=f'<a href="{archivo}">{label}</a>'
    s+='</nav><h2>Medianas por tipo de señal</h2><p>La diferencia se calcula dentro de cada par antes de tomar la mediana. La relación armónico/residuo compara el ajuste sinusoidal con el resto de la señal. Los valores positivos de Δ dB indican un aumento a 1000 fps.</p>'
    s+='<article><table><thead><tr><th>Señal</th><th>α</th><th>Método</th><th>Válidos / pares</th><th>G 30</th><th>G 1000</th><th>Δ G</th><th>Cambio %</th><th>Δ dB</th></tr></thead><tbody>'
    for r in res:
        s+='<tr>'+''.join('<td>'+v+'</td>' for v in [r['tipo'],str(r['alpha']),r['metodo'],f"{r['validos']} / {r['pares']}"]+[fmt(v) for k,v in r.items() if k.startswith('mediana_')])+'</tr>'
    s+='</tbody></table></article><h2>Comparación de cada escena</h2><p>Los enlaces de ganancia abren los AVI. El símbolo ⚠ indica un pico distinto del objetivo o sin medida. Las amplitudes de entrada A se expresan en la unidad indicada en cada fila.</p>'
    s+='<section><select aria-label="Alfa"><option value="">Todos los α</option>'+opciones(ALPHAS)+'</select><select aria-label="Método"><option value="">Todos los métodos</option>'+opciones(METODOS)+'</select><select aria-label="Tipo de señal"><option value="">Todas las señales</option>'+opciones(sorted({r['tipo'] for r in pares}))+'</select><b id="cuenta"></b></section>'
    s+='<article><table><thead><tr>'+''.join('<th>'+c+'</th>' for c in ['Escena','Método','α','Señal','A 30','A 1000','G 30','G 1000','Cambio %','Hz 30','Hz 1000','Δ dB'])+'</tr></thead><tbody>'
    s+=''.join(map(pintar,pares))
    s+='''</tbody></table></article><p>Las amplitudes de movimiento están en píxeles y las de color en niveles RGB8. Las ganancias no se igualaron y no hay repeticiones independientes. La comparación no determina superioridad perceptual.</p>
<script>const filtros=[...document.querySelectorAll('select')];function filtrar(){let n=0;for(const fila of document.querySelectorAll('tr[data-filtro]')){const v=fila.dataset.filtro.split('|');fila.hidden=filtros.some((f,i)=>f.value&&f.value!==v[i]);if(!fila.hidden)n++;}document.querySelector('#cuenta').textContent=n+' pares';}filtros.forEach(f=>f.onchange=filtrar);filtrar();</script></main></html>'''
    publicar(OUT/'informe.html',s)


def informe(final=False):
    medidas,pares=medir()
    res=resumen(pares)
    if final:
        assert len(medidas)==72 and len(pares)==36 and len(res)==18
        assert sum(r['cuadros'] for r in medidas)==370800
        assert all(r['sin_seguimiento']==0 and r['ganancia'] is not None for r in medidas)
        assert sum(len(list((OUT/id).glob('*/*.avi'))) for id in ENCUESTA)==72
    tabla('metricas.csv',medidas)
    tabla('comparacion.csv',pares)
    tabla('resumen.csv',res)
    visor(medidas,pares,res)
    print(datetime.now().isoformat(timespec='seconds'),len(medidas),'videos',len(pares),'pares',flush=True)


if __name__=='__main__':
    informe('--final' in sys.argv)
