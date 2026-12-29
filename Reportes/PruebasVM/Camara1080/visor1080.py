"""Visor local con enlaces relativos y datos de los MP4 ya medidos."""
from datetime import datetime
from html import escape
from statistics import median
from urllib.parse import quote
import json


def n(x,p=2): return f'{x:.{p}f}'.replace('.',',')


def tabla(campos,datos):
    th=''.join('<th>'+h+'</th>' for h in campos.split('|'))
    filas=''.join('<tr>'+''.join('<td>'+str(t)+'</td>' for t in r)+'</tr>' for r in datos)
    return '<div class="scroll"><table><thead><tr>'+th+'</tr></thead><tbody>'+filas+'</tbody></table></div>'


def muestreo(sub,datos):
    if not sub: return ''
    casos={(z['id'],z['paso']):z for z in sub}
    filas=[]
    for z in sub:
        if not datos[z['id'],'Entrada']['consistente']: continue
        filas.append([z['id'],n(z['fs_Hz']),n(z['muestras_ciclo'],1),n(z['pico_directo_Hz']),
                      n(z['pico_antialias_Hz']),n(z['pico_desfase_min_Hz'])+'–'+n(z['pico_desfase_max_Hz'])])
    html='<section><h2>¿Qué aportan los 1000 fps?</h2>'
    if ('C0075',10) in casos and ('C0070',10) in casos:
        a,b=casos['C0075',10],casos['C0070',10]
        html+=f'''<p>En C0075, el pico de movimiento de {n(datos['C0075','Entrada']['pico_Hz'])} Hz
se conserva a {n(a['pico_directo_Hz'])} Hz con una muestra de cada diez. Para ese movimiento, 100 fps
todavía aportan {n(a['muestras_ciclo'],1)} muestras por ciclo. A 1000 fps se obtienen {n(1000/a['f0_Hz'],1)}.</p>
<p>En C0070, el brillo de la pared presenta un pico de {n(b['pared_original_Hz'])} Hz.
Al tomar una muestra de cada diez sin filtrar, aparece a {n(b['pared_directo_Hz'])} Hz.
La captura rápida permite distinguir esa fluctuación de luz antes de reducir la cadencia.</p>'''
    if filas:
        html+='<p>Movimiento en las entradas Sony consistentes. El intervalo recoge los picos al variar el cuadro de inicio del submuestreo directo.</p>'
        html+=tabla('Caso|fps simulados|Muestras/ciclo|Directo Hz|Con antialias Hz|Intervalo Hz',filas)
    return html+'''<p>Se diezmaron series de posición y brillo de la misma toma. Esta prueba no reproduce la exposición de otra cámara.
El detalle temporal mejora con la cadencia. La separación espectral depende de la duración observada.</p>
<a href="submuestreo.csv">Todas las pruebas de submuestreo nativo</a></section>'''


def pagina(d,inv,r,c,leer,sub):
    metodos=['EVM','PVM','Riesz']
    datos={(a['id'],a['metodo']):a for a in r if a['lectura']=='nativa'}
    comparaciones={(a['id'],a['metodo']):a for a in c}
    progreso=[]; detalles=[]; urls={}; lista=[]; sumario=[]
    for a in inv:
        id=a['id']
        urls[id]={'Original':'../../Originales/CamaraPropia/'+quote(a['archivo'])}
        disponibles=[]
        fila=[f'<button data-id="{id}">{id}</button>',a['grupo'],a['n_leidos'],n(float(a['f0_Hz']))]
        for m in metodos:
            if (id,m) in datos:
                z=datos[id,m]
                fila.append(n(z['ganancia'])+'×')
                urls[id][m]=id+'/'+m+'.mp4'
                disponibles.append(m)
            elif (d/id/(m+'.mp4')).exists():
                fila.append('Por medir')
                urls[id][m]=id+'/'+m+'.mp4'
            else: fila.append('—')
        entrada=datos.get((id,'Entrada'))
        fila.append(('Sí' if entrada['consistente'] else 'No') if entrada else '—')
        progreso.append(fila)
        lista.append(f'<option value="{id}">{escape(a["archivo"])}</option>')
        f=leer(d.parent/'CamaraPropia'/id/'plan.json')
        reloj={'Sony':'captura','recorte':'captura inferida','celular':'reproducción'}[a['grupo']]
        texto=f'<p>{a["n_leidos"]} cuadros · {n(f["fs"],3)} fps de {reloj} · Lector MP4 a {n(float(a["fps_lector"]),3)} fps · Banda {n(f["banda"][0])}–{n(f["banda"][1])} Hz · Ajuste a {n(f["f0"])} Hz</p>'
        if entrada:
            texto+=f'<p>La región superior tiene un ajuste de {n(entrada["arm_res_dB"])} dB y un pico amplio de {n(entrada["pico_amplio_Hz"])} Hz. La separación espectral de la ventana es {n(entrada["df_Hz"])} Hz.</p>'
            if not entrada['consistente']:
                texto+='<div class="warn">La entrada no supera el control de consistencia en la banda elegida. Interprete las ganancias con cautela.</div>'
            rows=[]
            for m in ['Entrada']+disponibles:
                z=datos[id,m]; comp=comparaciones.get((id,m))
                rows.append([f'<a href="{id}/{m}.csv">{m}</a>',n(z['pico_Hz']),n(z['amplitud_px'],4),n(z['ganancia'])+'×',
                            n(z['cambio_fase_grados'],1),n(z['arm_res_dB']),n(z['ruido_paso_Y'],3),n(z['extremos_pct'],2),
                            n(comp['ganancia_1080_leida_8x8'])+'×' if comp else '—',n(z['ganancia_128'])+'×' if comp else '—',
                            n(z['segundos_motor']/60,1) if comp else '—'])
            texto+=tabla('Señal|Pico Hz|A px|G nativa|Δ fase °|Ajuste dB|Ruido Y8|Extremos %|G 8×8|G anterior|Motor min',rows)
        else: texto+='<p>Medición pendiente. Los enlaces se incorporan al cerrar y verificar cada archivo.</p>'
        detalles.append(f'<article hidden id="{id}">{texto}</article>')
    for grupo in ['Sony','celular','recorte']:
        for m in metodos:
            v=[z for z in c if z['grupo']==grupo and z['metodo']==m]
            if not v: continue
            sumario.append([grupo,m,len(v)]+[n(median(z[k] for z in v)) for k in
                ['ganancia_nativa','ganancia_1080_leida_8x8','ganancia_128','ajuste_nativo_dB','ruido_nativo_Y']])
    total=len(c)
    cerrados=len(list(d.glob('*/*.mp4')))
    estado='Evaluación completa' if total==51 else 'Resultados parciales'
    sello=datetime.now().strftime('%d/%m/%Y %H:%M')
    cab=f'<div class="k">{estado} · {sello}</div><h1>Magnificación a 1920 × 1080</h1><p>{cerrados} de 51 videos generados · {total} salidas verificadas y medidas · 17 entradas</p>'
    if total<51:
        cab+='<p>Vuelve a abrir el informe para consultar las actualizaciones. Un guion indica que aún no hay medición.</p>'
    links='<a href="../CamaraPropia/informe.html">Ensayo a 128 × 128</a> · <a href="../../../Reportes/PruebasVM/Camara1080/PROTOCOLO.md">Protocolo</a>'
    if total:
        links+=' · <a href="metricas.csv">Mediciones</a> · <a href="comparacion.csv">Comparación</a>'
    links+=' · <a href="../CamaraPropia/inventario.csv">Relojes y metadatos</a>'
    entradas=[a for (id,m),a in datos.items() if m=='Entrada' and a['grupo']!='recorte']
    validas=[a['id'] for a in entradas if a['consistente']]
    resumen=f'<p>Señal consistente en {len(validas)} de {len(entradas)} entradas evaluadas sin contar los dos recortes derivados.'
    if validas: resumen+=' Cumplen el criterio '+', '.join(validas)+'.'
    resumen+='</p>'
    if validas:
        filas=[]
        for id in validas:
            for m in metodos:
                if (id,m) not in datos: continue
                a=datos[id,m]; b=comparaciones[id,m]
                filas.append([id,m,n(a['ganancia'])+'×',n(a['arm_res_dB']),n(b['cambio_ajuste_dB']),
                              n(a['cambio_fase_grados'],1),n(b['cambio_ruido_pct'],1)])
        if filas:
            resumen+=tabla('Caso|Método|G nativa|Ajuste dB|Δ ajuste dB|Δ fase °|Δ ruido %',filas)
            resumen+='<p>Los cambios se miden frente a cada entrada. El ajuste compara el armónico con el residuo. La compresión también puede reducir la fluctuación de la pared.</p>'
    tabla1=tabla('Caso|Grupo|Cuadros|Objetivo Hz|EVM|PVM|Riesz|Entrada consistente',progreso)
    tabla2=tabla('Grupo|Método|Casos|G nativa|G 8×8|G anterior|Ajuste dB|Ruido Y8',sumario) if sumario else ''
    return '''<!doctype html><html lang="es"><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1"><title>Cámara propia · Full HD</title>
<style>
*{box-sizing:border-box}body{margin:0;background:#f0f4f6;color:#183545;font:16px/1.45 system-ui}
main,header>div{width:min(1120px,94%);margin:auto} header{background:#102e3b;color:#fff;padding:26px 0;border-bottom:4px solid #22bfa4}
.k{color:#86e5cc;letter-spacing:.08em;font-size:14px;text-transform:uppercase}
h1,h2{letter-spacing:-.03em;margin:6px 0}h1{font-size:clamp(28px,4vw,42px)} p{margin:10px 0}
section{background:white;margin:18px auto;padding:clamp(14px,3vw,28px);border-radius:12px;border:1px solid #d5e1e3}
button,select{padding:7px 12px;border:1px solid #96b4bb;border-radius:7px;color:#124559;background:white;font:inherit;cursor:pointer;max-width:100%}
button:hover,button.activo{background:#0c635e;color:white}select{font-weight:600}
nav,.bar{display:flex;align-items:center;flex-wrap:wrap;gap:9px}video{width:100%;aspect-ratio:16/9;background:#0e2632;display:block;margin:12px auto}
.scroll{overflow:auto}table{border-collapse:collapse;white-space:nowrap;width:100%;font-size:14px;font-variant-numeric:tabular-nums}
th,td{text-align:right;padding:8px;border-bottom:1px solid #deeaeb}th{background:#e7f0f1}th:first-child,td:first-child{text-align:left}
a{color:#086257}small{color:#49606d}.warn{padding:10px 14px;background:#fff0dd;border-left:4px solid #b8640a;margin:12px 0}
</style><header><div>'''+cab+'''</div></header><main><section id="visor">
<nav><select id="elegir" aria-label="Video">'''+''.join(lista)+'''</select><div class="bar" id="motores"></div>
<a id="directo">Abrir MP4</a></nav><video controls playsinline muted loop preload="metadata"></video>
'''+''.join(detalles)+'''<small>Cambia de método manteniendo el tiempo de reproducción aproximado. Las señales se comparan por índice de cuadro, independientemente de la interfaz de reproducción.</small></section>
<section><h2>Entradas con señal consistente</h2>'''+resumen+'''</section>
<section><h2>Ganancia de desplazamiento</h2>'''+tabla1+'''
<p>Movimiento horizontal de la columna derecha a una frecuencia común por toma. La ganancia es el cociente de amplitud de salida y entrada. La consistencia exige al menos 0 dB de componente armónica frente al residuo, acuerdo entre mitades y un pico alejado de los límites. La frecuencia física del celular no está confirmada.</p>
<h2>Medianas por grupo</h2>'''+tabla2+'''
<p>G nativa usa píxeles originales. G 8×8 evalúa los MP4 de 1080p promediando celdas de 8 × 8 únicamente al medir. G anterior procede del procesamiento de la región reducida a 128 × 128. El encuadre, la escala de los filtros y la codificación también cambiaron. Los recortes de cámara no son réplicas independientes.</p>
<p>EVM ideal, PVM FIR Hamming y Riesz Butterworth con incremento nominal 4 y sin prefiltrado. No hay referencia ideal ni igualación de ganancia. El ruido aparente se calcula por diferencias entre cuadros de la pared con brillo medio compensado.</p>
<p>'''+links+'''</p></section>'''+muestreo(sub,datos)+'''
<section><h2>Ruido y exposición</h2><p>El ISO no está documentado. El cribado de la pared señaló fluctuación alta en M86 y M90 y alta en relación con su brillo en C0070.
Los tres métodos usan la misma imagen de entrada sin Wiener. En el ensayo reducido solo C0070 cumplió todos los criterios del filtro espacial.
Ese resultado se limita a la escala ensayada.</p><a href="../CamaraPropia/wiener.csv">Control Wiener a 128 × 128</a></section></main><script>
const rutas='''+json.dumps(urls)+''';
const sel=document.querySelector('#elegir'), video=document.querySelector('video'), botones=document.querySelector('#motores');
let actual='',metodo='PVM';
function ver(id,m){
const t=actual===id ? video.currentTime : 0;
actual=id;sel.value=id;metodo=rutas[id][m]?m:Object.keys(rutas[id]).at(-1);
document.querySelectorAll('article').forEach(x=>x.hidden=x.id!==id);
botones.replaceChildren();for(let k of Object.keys(rutas[id])){const b=document.createElement('button');b.textContent=k;b.className=k===metodo?'activo':'';b.onclick=()=>ver(id,k);botones.append(b)}
video.src=rutas[id][metodo];video.currentTime=t;document.querySelector('#directo').href=video.src;
}
sel.onchange=()=>ver(sel.value,metodo);
document.querySelectorAll('[data-id]').forEach(b=>b.onclick=()=>{ver(b.dataset.id,metodo);document.querySelector('#visor').scrollIntoView()});
ver('C0075',metodo)
</script></html>'''
