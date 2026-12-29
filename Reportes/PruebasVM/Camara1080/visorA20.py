"""Visor autónomo del lote. Los enlaces abren los MP4 en sus ubicaciones."""
from datetime import datetime
from html import escape
import json
from statistics import median
from urllib.parse import quote
from evaluar1080 import D as BASE, leer


def num(x,d=2):
    return f'{x:.{d}f}'.replace('.',',')


def tabla(cab,filas):
    cabeza=''.join(f'<th>{x}</th>' for x in cab.split('|'))
    contenido=''.join('<tr>'+''.join(f'<td>{x}</td>' for x in f)+'</tr>' for f in filas)
    return f'<div class="scroll"><table><thead><tr>{cabeza}</tr></thead><tbody>{contenido}</tbody></table></div>'


def pagina(inv,filas,comp,criterio,cuadros,cierres):
    metodos=('EVM','PVM','Riesz')
    casos={}; opciones=[]; resumen=[]; fichas=[]; principales=[]; grupos=[]
    for item in inv:
        id=item['id']; grupo=item['grupo']
        datos=[r for r in filas if r['id']==id]
        nativos={r['metodo']:r for r in datos if r['alpha']==20}
        if not datos:
            resumen.append([id,grupo,item['n_leidos'],'Pendiente','—','—','—','—'])
            continue
        e=datos[0]; fs=e['fs_Hz']; fps=e['fps_mp4']; f0=e['f0_Hz']
        roi=leer(BASE/id/'Entrada_lectura.json')['regiones1080'][0]
        periodo=fs/f0; centro=(e['ventana']-1)/2
        t=-e['fase_perfil_grados']/360*periodo
        t+=round((centro-periodo/4-t)/periodo)*periodo
        desde=int(leer(BASE.parent/'CamaraPropia'/id/'plan.json')['inicio'])
        frames=[desde+round(t+j*periodo/2) for j in (0,1)]
        assert min(frames)>0 and max(frames)<=e['cuadros']
        rutas={}; valores=[]
        for r in datos:
            m=r['metodo']; a=r['alpha']
            label=f'{m} · α {a}' if a else 'Original'
            if a==0: url='../../Originales/CamaraPropia/'+quote(item['archivo'])
            else: url=('../Camara1080/' if a==4 else '')+id+'/'+m+'.mp4'
            rutas[label]=dict(url=url,x=num(r['recorrido_perfil_px']),err=num(r['error_forma_Y8']),
                              limite=r['limites_perfil'])
            valores.append([f'<a href="{url}">{label}</a>',num(r['recorrido_perfil_px']),
                num(r['ganancia_perfil'])+'×',num(r['pico_perfil_Hz']),num(r['desfase_perfil_grados'],1),
                num(r['ajuste_perfil_dB']),num(r['error_forma_Y8']),num(r['ruido_pared_Y8']),
                num(r['extremos_ROI_pct'],3),num(r['recorrido_gradiente_px']),r['limites_perfil']])
        casos[id]=dict(rutas=rutas,roi=roi,frames=frames,fps=fps,movil=grupo=='celular')
        opciones.append(f'<option value="{id}">{escape(item["archivo"])}</option>')
        estado='Sí' if criterio[id] else 'No'
        resumen.append([f'<button data-id="{id}">{id}</button>',grupo,e['cuadros'],estado,num(e['recorrido_perfil_px'])]+
            [num(nativos[m]['recorrido_perfil_px'])+(' *' if nativos[m]['limites_perfil'] else '') for m in metodos])
        reloj={'Sony':'captura','recorte':'captura inferida','celular':'presentación aproximada'}[grupo]
        ficha=f'''<article id="{id}" hidden><p><b>{id}</b> · {e['cuadros']} cuadros · {num(fs,3)} Hz de {reloj} ·
 {num(fps,3)} fps en el MP4 de entrada · Banda {num(e['desde_Hz'])}–{num(e['hasta_Hz'])} Hz · Ajuste a {num(f0)} Hz</p>'''
        if not criterio[id]:
            ficha+='<p class="aviso">La señal original no supera el control de consistencia en la banda elegida. Una ganancia alta puede amplificar deriva, iluminación o ruido.</p>'
        if grupo=='recorte': ficha+='<p>Recorte derivado de una toma ya incluida. No cuenta como repetición independiente.</p>'
        if any(r['limites_perfil'] for r in datos):
            ficha+='<p class="aviso">El seguimiento alcanzó ±18 px. Consulte los contactos con el límite antes de interpretar la ganancia.</p>'
        ficha+=tabla('Video|Recorrido px|Ganancia|Pico Hz|Δ fase °|Ajuste dB|Error Y8|Pared Y8|Extremos %|Gradiente px|Contactos',valores)
        fichas.append(ficha+'</article>')
        if criterio[id] and grupo!='recorte':
            for m in metodos:
                c=next(z for z in comp if z['id']==id and z['metodo']==m)
                principales.append([id,m,num(f0),num(c['entrada_px']),num(c['recorrido_a4_px']) if c['recorrido_a4_px']!='' else '—',
                    num(c['recorrido_a20_px']),num(c['ganancia_a20'])+'×',num(c['error_a20_Y8']),
                    num(c['cambio_fase_grados'],1),num(c['extremos_pct'],3)])
    for g in ('Sony','celular','recorte'):
        for m in metodos:
            datos=[r for r in filas if r['alpha']==20 and r['grupo']==g and r['metodo']==m]
            if datos:
                grupos.append([g,m,len(datos)]+[num(median(r[k] for r in datos)) for k in (
                    'recorrido_perfil_px','error_forma_Y8','ajuste_perfil_dB','ruido_pared_Y8')]+
                    [sum(r['limites_perfil']>0 for r in datos)])
    pares=sum(z['recorrido_a4_px']!='' for z in comp)
    nval=sum(criterio[k] and not k.endswith('T') for k in casos)
    nind=sum(not k.endswith('T') for k in casos)
    titulo='Evaluación completa' if len(comp)==51 else 'Evaluación parcial'
    cab=f'''<header><b>{titulo} · {datetime.now():%d/%m/%Y %H:%M}</b>
<h1>Cámara propia · Magnificación con α = 20</h1>
<div>{len(casos)} de 17 tomas evaluadas · {len(comp)} de 51 videos · {cuadros:,} cuadros de salida · 1920 × 1080</div></header>'''.replace(',','.')
    info=f'''<section><h2>Entradas con señal consistente</h2>
<p>De las {nind} tomas independientes evaluadas, {nval} cumplen el control de entrada en la banda elegida. Las dos versiones recortadas se informan por separado. Se mantienen la frecuencia y los criterios fijados en la evaluación anterior.</p>'''
    info+=tabla('Caso|Método|Ajuste Hz|Entrada px|α = 4 px|α = 20 px|Ganancia α 20|Error Y8|Δ fase °|Extremos %',principales)
    info+=f'''<p>Hay {pares} pares con control α = 4. Un guion indica que no hay control disponible para ese método y esa toma. La ganancia se refiere al original.</p></section>
<section><h2>Recorrido horizontal de extremo a extremo en píxeles</h2>'''
    info+=tabla('Caso|Grupo|Cuadros|Consistente|Entrada|EVM 20|PVM 20|Riesz 20',resumen)
    info+='<p>Selecciona una toma para abrirla en el visor. Un asterisco indica que el perfil alcanzó el límite de búsqueda en la ventana analizada.</p><h2>Medianas por grupo a α = 20</h2>'
    info+=tabla('Grupo|Método|Casos|Recorrido px|Error Y8|Ajuste dB|Pared Y8|Casos al límite',grupos)
    info+='''<p>Las medianas incluyen señales débiles. Las frecuencias de los clips de celular se basan en la reproducción. Los ocho originales Sony se analizaron a 1000 Hz y se reproducen a 25 fps.</p></section>'''
    return '''<!doctype html><html lang="es"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Cámara propia · α = 20</title><style>
*{box-sizing:border-box}body{margin:0;color:#173744;background:#edf3f4;font:16px/1.45 system-ui}
main{width:min(1240px,96%);margin:auto;padding:16px 0}header,section{padding:clamp(14px,2vw,25px);background:white;border-radius:13px;margin-bottom:16px}
header{background:#102f40;color:white;border-bottom:4px solid #3ac4ac}header b{color:#99e7d7;font-size:14px}
h1,h2,p{margin:6px 0 12px}h1{font-size:clamp(23px,3vw,33px);line-height:1.1}h2{font-size:21px}
a{color:#066556}button,select{font:600 14px system-ui;cursor:pointer;background:white;border:1px solid #aac5c7;border-radius:7px;padding:8px;color:#16475a;max-width:100%}
button:hover,button[aria-pressed="true"]{background:#07685f;color:white}nav,.bar{display:flex;align-items:center;flex-wrap:wrap;gap:8px}
.vista{display:grid;grid-template-columns:1.6fr 1fr;gap:12px;margin:14px 0}
figure{min-width:0;margin:0}figcaption{font-size:14px;font-weight:600;padding-bottom:5px}
video,canvas{display:block;width:100%;background:#122837;border-radius:8px}video{aspect-ratio:16/9}canvas{aspect-ratio:10/9;cursor:crosshair}
.scroll{overflow:auto}table{width:100%;border-collapse:collapse;white-space:nowrap;font:14px/1.45 system-ui;font-variant-numeric:tabular-nums}
th,td{text-align:right;border-bottom:1px solid #d9e6e8;padding:8px 10px}th:first-child,td:first-child{text-align:left}
thead{background:#e6f0f2}article tbody tr:nth-last-child(-n+3){background:#f0faf6}small{color:#44616e}
#valor,.aviso{padding:10px 14px;border-radius:7px;margin:12px 0;background:#e1f3ee;font-weight:600}
.aviso{background:#fff0d9;border-left:4px solid #ad5804;font-weight:400}label{font-size:14px}
@media(max-width:780px){.vista{grid-template-columns:1fr}canvas{max-width:420px;margin:auto}button,select{font-size:13px}}
</style><main>'''+cab+'''<section id="visor"><nav><select id="toma" aria-label="Toma">'''+''.join(opciones)+'''</select><div id="metodos" class="bar"></div></nav>
<div class="vista"><figure><figcaption id="nombre">Video completo</figcaption><video controls muted playsinline loop preload="auto"></video></figure>
<figure><figcaption>Columna superior derecha · detalle sincronizado</figcaption><canvas width="720" height="648"></canvas></figure></div>
<div class="bar"><button id="play">Reproducir</button><label>Velocidad <select id="vel"><option value="1">1×</option><option value="2">2×</option><option value="4">4×</option></select></label>
<button id="f0">A</button><button id="f1">B</button><label><input type="checkbox" checked id="guia"> Guía fija</label><a id="directo">Abrir MP4</a></div>
<p id="valor"></p><small>Haz clic en la lupa para colocar la guía. A y B alternan dos fases opuestas del ajuste de entrada. El instante de reproducción se conserva al cambiar de método. En los móviles la posición por tiempo es aproximada. La lupa y la velocidad solo afectan al visor.</small>
'''+''.join(fichas)+'''</section>'''+info+'''<section><h2>Cómo interpretar las medidas</h2>
<p>Se alineó el perfil horizontal de la columna superior derecha con el perfil medio de la entrada. El recorrido es el doble de la amplitud ajustada a la frecuencia elegida. La lectura de gradiente se incluye porque ambas estimaciones pueden diferir cuando hay movimientos grandes o bordes deformados.</p>
<p>El ajuste en dB compara el armónico con el residuo. El error de forma en niveles de luminancia Y8 mide la diferencia del perfil alineado después de compensar el brillo medio. Puede incluir compresión y cambios de contraste. Pared Y8 mide fluctuación entre cuadros. Extremos indica el porcentaje cerca del blanco o negro en la región superior.</p>
<p>Las tomas se procesaron completas, sin Wiener. No se conocen el ISO ni la excitación. Las ganancias no están igualadas y no hay una referencia de movimiento ideal.</p>
<div class="bar"><a href="metricas.csv">Mediciones</a><a href="comparacion.csv">Comparación</a><a href="C0075/informe.html">Detalle de C0075</a><a href="../Camara1080/submuestreo.csv">Submuestreo a partir de 1000 Hz</a>
<a href="../CamaraPropia/inventario.csv">Relojes y ruido</a><a href="../../../Reportes/PruebasVM/Camara1080/PROTOCOLO.md">Protocolo</a></div>
<p>'''+str(sum(z['carpeta_liberada'] for z in cierres.values()))+''' carpetas temporales liberadas en la extensión del lote. C0075 se verificó en su sesión previa.</p></section></main>
<script>
const casos='''+json.dumps(casos,ensure_ascii=False)+''';
const q=s=>document.querySelector(s),sel=q('#toma'),vel=q('#vel'),v=q('video'),c=q('canvas'),g=c.getContext('2d');
let actual='',metodo='PVM · α 20',espera=0,seguir=false,guia=.35,raf;
function dibujar(){
 if(v.readyState<2||!actual)return;
 const r=casos[actual].roi;
 g.drawImage(v,r[0]-47,r[1]-25,240,216,0,0,c.width,c.height);
 if(q('#guia').checked){
  const x=guia*c.width;g.beginPath();g.moveTo(x,0);g.lineTo(x,c.height);
  g.strokeStyle='#12365499';g.lineWidth=4;g.stroke();g.strokeStyle='#48ffe0';g.lineWidth=2;g.stroke();
 }
}
function ciclo(){dibujar();if(!v.paused)raf=requestAnimationFrame(ciclo)}
function elegir(id,k){
 const a=casos[id];if(!a.rutas[k])k='PVM · α 20';
 if(id===actual && k===metodo)return;
 espera=id===actual?v.currentTime:0;seguir=!v.paused;
 if(id!==actual){vel.value=a.movil?'1':'4';guia=.35}
 actual=id;metodo=k;sel.value=id;v.pause();const z=a.rutas[k];
 q('#metodos').replaceChildren();
 for(const nm of Object.keys(a.rutas)){
  const b=document.createElement('button');b.textContent=nm;b.setAttribute('aria-pressed',String(nm===k));
  b.onclick=()=>elegir(id,nm);q('#metodos').append(b);
 }
 q('#nombre').textContent=id+' · '+k;q('#directo').href=z.url;
 q('#valor').textContent=z.x+' px de recorrido  ·  '+z.err+' niveles Y8 de error de forma'+(z.limite?'  ·  Seguimiento al límite':'');
 document.querySelectorAll('article').forEach(el=>el.hidden=el.id!==id);
 a.frames.forEach((t,i)=>{const b=q('#f'+i);b.textContent=(i?'B':'A')+' · cuadro '+t;b.onclick=()=>{v.pause();v.currentTime=(t-.5)/a.fps}});
 v.defaultPlaybackRate=+vel.value;v.src=z.url;
}
v.onloadedmetadata=()=>{v.playbackRate=+vel.value;v.currentTime=espera;if(seguir)v.play().catch(()=>{})};
v.onloadeddata=v.onseeked=v.onpause=()=>{dibujar();q('#play').textContent=v.paused?'Reproducir':'Pausar'};
v.onplay=()=>{q('#play').textContent='Pausar';cancelAnimationFrame(raf);ciclo()};
sel.onchange=()=>elegir(sel.value,metodo);vel.onchange=()=>v.playbackRate=+vel.value;
q('#play').onclick=()=>v.paused?v.play():v.pause();q('#guia').onchange=dibujar;
c.onclick=e=>{guia=e.offsetX/c.clientWidth;q('#guia').checked=true;dibujar()};
document.querySelectorAll('[data-id]').forEach(b=>b.onclick=()=>{elegir(b.dataset.id,metodo);q('#visor').scrollIntoView()});
elegir('C0075',metodo);
</script></html>'''
