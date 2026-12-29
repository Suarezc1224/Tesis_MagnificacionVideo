"""Informe autónomo con valores calculados y trazas vectoriales. Sin videos."""
from analizar import R, np
from html import escape
import csv

def leer(nombre):
    with (R/(nombre+'.csv')).open(encoding='utf-8') as f:
        return list(csv.DictReader(f))

def fmt(x, n=2, signo=False):
    return format(float(x),('+' if signo else '')+f'.{n}f').replace('.',',').replace('-','−')

def curva(escena, metodo, relativa):
    series=[]
    for estado in ('base','jin'):
        x=np.genfromtxt(R/f'{escena}_{metodo}_{estado}.csv',delimiter=',',names=True)
        serie=x['obj_px']
        if relativa:
            serie=serie-x['control_px']
        series.append(serie)
    n=len(serie)
    lim=max(0.01,np.max(np.abs(series)))
    svg='<svg viewBox="0 0 910 168" role="img" aria-label="Desplazamiento firmado frente al tiempo de captura">'
    svg+='<path d="M62 13V144H894M62 78H894" stroke="#b5c4d0" fill="none"/>'
    for i,y in enumerate(series):
        pts=' '.join(f'{round(62+832*k/(n-1))},{round(78-64*v/lim)}' for k,v in enumerate(y))
        color=['#194278','#cc4a15'][i]
        trazo=['',' stroke-dasharray="6 3"'][i]
        svg+=f'<polyline points="{pts}" fill="none" stroke="{color}" stroke-width="1.8"{trazo}/>'
    for y,v in [(17,lim),(82,0),(145,-lim)]:
        svg+=f'<text x="55" y="{y}" text-anchor="end">{fmt(v)}</text>'
    for k in range(0,n,50):
        svg+=f'<text x="{62+832*k/(n-1):.1f}" y="161" text-anchor="middle">{40+k}</text>'
    return svg+'</svg>'

def seccion(escena,titulo,nota):
    m=[r for r in leer('mediciones') if r['escena']==escena]
    pares=[r for r in leer('pares') if r['escena']==escena]
    assert len(m)==8 and len(pares)==4
    z=m[0]
    texto=f'<section><h2>{titulo} · {escena}</h2><p>Frecuencia de ajuste de entrada <b>{fmt(z["f0_Hz"])} Hz</b> · {z["n"]} cuadros analizados · separación {fmt(pares[0]["resolucion_Hz"])} Hz</p>'
    texto+=f'<p>{escape(nota)}</p>'
    texto+='<div class="scroll"><table><thead><tr><th>Serie</th><th>Ruido Y</th><th>Δ ruido</th><th>Amplitud (px)</th><th>Δ amplitud</th><th>Pico (Hz)</th><th>Δ fase</th></tr></thead><tbody>'
    for r in pares:
        texto+=f'<tr><th>{r["metodo"]}</th>'
        for campo,cambio,n in [('ruido','ruido_pct',3),('amp','amp_pct',4),('pico','fase_deg',2)]:
            par=fmt(r[campo+'_base'],n)+' → '+fmt(r[campo+'_jin'],n)
            unidad='°' if cambio=='fase_deg' else ' %'
            texto+=f'<td>{par}</td><td><b>{fmt(r[cambio],2,True)}{unidad}</b></td>'
        texto+='</tr>'
    texto+='</tbody></table></div>'
    for k,r in enumerate(pares):
        metodo=r['metodo']
        texto+=f'<details><summary>{metodo} · revisar desplazamiento y estabilidad</summary>'
        texto+=f'<p>Cambio en la primera mitad {fmt(r["primera_pct"],2,True)} %, en la segunda {fmt(r["segunda_pct"],2,True)} %. Cambio del residuo del ajuste {fmt(r["residuo_pct"],2,True)} %.</p>'
        texto+='<p class="leyenda"><b>━ Sin Jin</b> &nbsp; <strong>┄ Con Jin</strong> · eje horizontal en ms desde el inicio de captura. Cada gráfico tiene su propia escala vertical.</p>'
        texto+='<h3>Objeto (px)</h3>'+curva(escena,metodo,False)
        texto+='<h3>Objeto menos control (px)</h3>'+curva(escena,metodo,True)
        texto+=f'<p>Amplitud relativa al control {fmt(r["rel_base"],4)} → {fmt(r["rel_jin"],4)} px. Relación armónico/residuo del objeto {fmt(m[2*k]["ajuste_dB"])} → {fmt(m[2*k+1]["ajuste_dB"])} dB.</p>'
        texto+=f'<p>En el fondo, la componente de brillo común a la frecuencia de ajuste mide {fmt(m[2*k]["brillo_ampY"],3)} → {fmt(m[2*k+1]["brillo_ampY"],3)} niveles Y. Se excluye de la métrica de ruido. Puede contener señal propagada por la magnificación.</p></details>'
    return texto+'</section>'

def generar(notas,conclusion):
    pagina='''<!doctype html><html lang="es"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Jin y microvibraciones · AlgorritmoVM</title>
<style>
body{margin:0 auto;max-width:1100px;padding:3vw;color:#152e43;background:#f4f7f9;font:16px/1.5 system-ui}
section{background:white;padding:2.2%;border:1px solid #dae4e9;border-radius:12px;margin:24px 0}
h1,h2,h3{line-height:1.2;margin:10px 0}h3{font-size:15px}small{color:#08635d;font-weight:700;letter-spacing:1px}
p{max-width:94ch}.scroll{overflow:auto;margin:18px 0}table{border-collapse:collapse;width:100%;white-space:nowrap;font-size:14px;font-variant-numeric:tabular-nums}
th,td{padding:10px 7px;border-bottom:1px solid #d8e2ea;text-align:right}th:first-child{text-align:left}
thead{background:#18374e;color:white}tbody tr:first-child{background:#eef5f5}td:nth-child(3){color:#08635d}
details{border-top:1px solid #d8e2ea;padding:10px 0}summary{cursor:pointer;font-weight:600;color:#20547b}
svg{width:100%;font-size:12px;fill:#395266}.leyenda b{color:#194278}.leyenda strong{color:#b93f0f}
a{color:#20547b} @media print{details:not([open]){display:none}section{break-inside:avoid}table{font-size:10px}}
</style><main><small>ALGORRITMOVM · PILOTO E3a · 25 DIC 2026</small>
<h1>¿Qué cambia al activar Jin?</h1>'''
    pagina+=f'<p>{escape(conclusion)}</p>'
    pagina+='<p><b>Sin Jin → con Jin.</b> Cada fila compara la misma toma y el mismo algoritmo. Entrada permite aislar el efecto del preprocesamiento. El ruido es la fluctuación temporal RMS en un fondo local, en niveles de luminancia de 8 bits, tras descontar el brillo común. La amplitud se ajusta a la frecuencia del original. El pico se estima por separado.</p>'
    pagina+=seccion('C0036','Altavoz',notas[0])+seccion('C0042','Motor',notas[1])
    pagina+='''<section><h2>Cómo interpretar el piloto</h2>
<p>Los criterios exploratorios fueron reducir el ruido al menos 5 %, conservar la amplitud aparente dentro de ±5 % y mantener el pico dentro de medio intervalo de frecuencia. Se cumplieron las seis comparaciones de borde. El residuo del ajuste de movimiento cambió menos del 0,15 % en cada pareja. La mejora observada en el fondo no garantiza una medición de desplazamiento más precisa.</p>
<p>Dos recortes nativos Sony DSC-RX100M7 a 1000 cuadros/s de captura, 25 de reproducción. ISO y exposición desconocidos. Una pasada con α = 2 por condición, sin referencia física independiente. Los cambios se calculan con los datos sin redondear. El paso de búsqueda de 0,01 Hz no representa la precisión física.</p>
<p>El perfil Jin adaptado estimó el mínimo de 1 nivel por canal en ambas tomas. La medición incluye compresión de salida y la posible influencia de la iluminación. Las ganancias de salida difieren entre familias. Cada comparación válida es con y sin preprocesamiento dentro de una misma familia.</p></section>
<a href="PROTOCOLO.md">Protocolo</a> · <a href="registro/pares.csv">Pares CSV</a> · <a href="registro/mediciones.csv">Mediciones CSV</a></main></html>'''
    with (R.parent/'informe.html').open('x',encoding='utf-8') as f:
        f.write(pagina)

if __name__ == '__main__':
    generar([
        'La cúpula y el aro oscilan casi en fase. Al restar el aro, la señal original de 0,5212 px se reduce a 0,0182 px, con −26,95 dB de armónico frente al residuo. Cerca del 6,75 % de las muestras de la región original están en los extremos de luminancia. La vibración propia del cono no queda verificada. Las variaciones relativas de PVM (+9,47 %) y Riesz (−7,05 %) parten de señales muy débiles.',
        'La componente original respecto al soporte mide 0,5712 px y supera al residuo en 9,75 dB. Al activar Jin, su amplitud después de magnificar cambia +0,11 % en EVM, +2,87 % en PVM y +0,47 % en Riesz. La frecuencia del borde se mantiene dentro de la resolución disponible.'
    ], 'Jin redujo la fluctuación del fondo en las seis parejas. El motor muestra una vibración medible que se conserva en este ensayo. En el altavoz domina el movimiento común con el aro. Abra cada fila bajo la tabla para comparar las trazas.')
