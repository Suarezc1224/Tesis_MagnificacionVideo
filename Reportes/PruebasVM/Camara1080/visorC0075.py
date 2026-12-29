"""Visor local a partir de los MP4 existentes. La lupa usa el mismo cuadro."""
import json


def num(x,d=2):
    return f'{x:.{d}f}'.replace('.',',')


def pagina(filas,extremos):
    rutas={}
    tabla=[]
    for r in filas:
        m=r['metodo']; a=r['alpha']
        nombre=f'{m} · α {a}' if a else 'Original'
        mp4=('../../Camara1080/C0075/' if a==4 else '')+m+'.mp4' if a else '../../../Originales/CamaraPropia/C0075.MP4'
        rutas[nombre]=dict(url=mp4,distancia=num(r['recorrido_perfil_px']),error=num(r['error_forma_Y8']))
        cel=[num(r[k]) for k in ('recorrido_perfil_px','ganancia_perfil','pico_perfil_Hz',
            'ajuste_perfil_dB','desfase_perfil_grados','error_forma_Y8','ruido_pared_Y8')]
        cel+=[num(r['extremos_ROI_pct'],3),num(r['recorrido_gradiente_px'])]
        tabla.append(f'<tr><th><a href="{mp4}">{nombre}</a></th>'+''.join(f'<td>{z}</td>' for z in cel)+'</tr>')
    return '''<!doctype html><html lang="es"><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>C0075 · Vibración de la estructura</title>
<style>
*{box-sizing:border-box}body{margin:0;color:#182f38;font:16px/1.48 system-ui;background:#eef2f3}
main{width:min(1260px,96%);margin:auto;padding:18px 0}header,section{margin-bottom:16px;border-radius:14px;background:white;padding:clamp(12px,2vw,26px)}
header{background:#123242;color:#fcfcfc}header b{font-size:14px;letter-spacing:.09em;color:#89e1ca}
h1,h2,p{margin:5px 0 10px}h1{font-size:clamp(23px,3vw,34px);line-height:1.14}h2{font-size:21px}
a{color:#056453}nav,.barra{display:flex;gap:8px;align-items:center;flex-wrap:wrap}button,select{border:1px solid #abc4c8;background:white;color:#174d55;padding:8px 10px;border-radius:7px;font:inherit;font-size:14px;font-weight:600;cursor:pointer}
button:hover,button[aria-pressed="true"]{color:white;background:#08665e;border-color:#08665e}
.pantallas{display:grid;grid-template-columns:1.6fr 1fr;gap:12px;align-items:stretch;margin:15px 0 10px}
figure{margin:0;min-width:0;display:flex;flex-direction:column;justify-content:space-between}
figcaption{font-size:14px;font-weight:600;padding:0 0 6px}
video,canvas{display:block;width:100%;background:#10242b;border-radius:8px}
video{aspect-ratio:16/9}canvas{aspect-ratio:10/9;cursor:crosshair;touch-action:manipulation}
#resumen{background:#e3f4ef;font-weight:600;border-radius:7px;padding:10px 14px;margin:14px 0 7px;font-variant-numeric:tabular-nums}
small{color:#48616d}label{font-size:14px}table{width:100%;border-collapse:collapse;font:14px/1.45 system-ui;font-variant-numeric:tabular-nums;white-space:nowrap}
th,td{padding:9px 10px;text-align:right;border-bottom:1px solid #dce6e8}thead{background:#e5eff0}th:first-child{text-align:left}
tbody tr:nth-child(n+5){background:#edf8f4}.scroll{overflow:auto;margin:12px 0 16px}
@media(max-width:780px){.pantallas{grid-template-columns:1fr}canvas{max-width:430px;margin:auto}.barra{gap:6px}button,select{font-size:13px}main{padding-top:8px}}
</style><main>
<header><b>C0075 &nbsp; / &nbsp; 1920 × 1080</b>
<h1>Vibración de la estructura con α = 20</h1>
588 cuadros · 1000 fps de captura · 25 fps de reproducción · Banda de 8,52 a 15,32 Hz</header>
<section><nav id="opciones" aria-label="Elegir resultado"></nav>
<div class="pantallas"><figure><figcaption id="archivo">Toma completa</figcaption>
<video playsinline muted loop controls preload="auto"></video></figure>
<figure><figcaption>Columna superior derecha · detalle sincronizado</figcaption>
<canvas width="720" height="648" aria-label="Ampliación de la columna derecha con guía vertical"></canvas></figure></div>
<div class="barra"><button id="play">Reproducir</button>
<label>Velocidad <select id="vel"><option value="1">1×</option><option value="2">2×</option><option value="4" selected>4×</option></select></label>
<button id="e0">Extremo A</button><button id="e1">Extremo B</button>
<label><input type="checkbox" id="guia" checked> Guía fija</label>
<a id="abrir">Abrir MP4</a></div>
<div id="resumen" aria-live="polite"></div>
<small>Reproduce a 4× para ver un ciclo en unos 0,84 s. A 1× tarda unos 3,36 s. Haz clic en el detalle para colocar la guía.
Los botones de extremo muestran los mismos instantes en los siete videos, estimados a partir de la entrada. La lupa y la velocidad solo cambian la visualización.</small></section>
<section><h2>Qué se aprecia en C0075</h2>
<p><b>PVM con α = 20</b> ofrece el mayor recorrido de los tres y el menor error de forma a ese nivel. El perfil de la columna pasa de 0,82 px en el original a 3,89 px con α = 4 y 16,07 px con α = 20. La frecuencia dominante sigue en 11,92 Hz.</p>
<p>Al alternar los cuadros 242 y 284 se observa un contorno secundario tenue en PVM. En Riesz el borde se suaviza. En EVM aparecen franjas claras y oscuras muy marcadas. Los tres presentan más distorsión que con α = 4.</p>
<p>Para estos desplazamientos conviene seguir el perfil completo. En PVM con α = 20, la posición ajustada del perfil cambia 16,90 px entre los dos cuadros de inspección. La aproximación por gradiente da un recorrido armónico de solo 5,68 px. El recorrido de la tabla corresponde al ajuste sobre la ventana completa.</p>
<h2>Desplazamiento y conservación del contorno</h2>
<p>La primera columna numérica indica el recorrido horizontal de extremo a extremo a 11,92 Hz, medido sobre la columna derecha. La ganancia compara ese recorrido con el original.</p>
<div class="scroll"><table><thead><tr><th>Video</th><th>Recorrido px</th><th>Ganancia ×</th><th>Pico Hz</th><th>Ajuste dB</th><th>Δ fase °</th><th>Error Y8</th><th>Pared Y8</th><th>Extremos %</th><th>Gradiente px</th></tr></thead>
<tbody>'''+''.join(tabla)+'''</tbody></table></div>
<p><b>Error Y8</b> mide cuánto cambia el perfil de luminancia respecto a la entrada media, después de alinear la columna y compensar el brillo. Un valor alto puede revelar halos, desenfoque o cambios de contraste. También influyen la compresión y la deformación de la estructura.</p>
<p><b>Ajuste</b> compara la oscilación con el residuo. <b>Pared</b> cuantifica la fluctuación entre cuadros. <b>Extremos</b> indica qué porcentaje de la región superior queda cerca del negro o el blanco. <b>Gradiente</b> da el recorrido estimado con la lectura anterior, sensible a desplazamientos grandes.</p>
<p>Se analizan los cuadros 59 a 530. Se mantienen los parámetros de cada método salvo α. No se dispone de referencia ideal ni calibración en milímetros.</p>
<a href="comparacion.csv">Mediciones</a> · <a href="perfiles.csv">Seguimiento por cuadro</a> · <a href="../../../../Reportes/PruebasVM/Camara1080/PROTOCOLO.md">Protocolo</a>
</section></main>
<script>
const fuentes='''+json.dumps(rutas,ensure_ascii=False)+''', extremos='''+json.dumps(extremos)+''';
const q=s=>document.querySelector(s), v=q('video'), c=q('canvas'), g=c.getContext('2d'), vel=q('#vel');
let guia=.35,seleccion='',pendiente=0,seguir=false;
function dibujar(){
 if(v.readyState<2)return;
 g.drawImage(v,1016,8,240,216,0,0,c.width,c.height);
 if(q('#guia').checked){
  const x=guia*c.width;g.beginPath();g.moveTo(x,0);g.lineTo(x,c.height);
  g.lineWidth=4;g.strokeStyle='#114356a0';g.stroke();g.lineWidth=2;g.strokeStyle='#46ffe4';g.stroke();
 }
}
function ciclo(){dibujar();if(!v.paused)requestAnimationFrame(ciclo)}
function elegir(k){
 if(k===seleccion)return;
 pendiente=v.currentTime||0;seguir=!v.paused;seleccion=k;
 const z=fuentes[k];v.pause();v.src=z.url;v.defaultPlaybackRate=+vel.value;
 q('#archivo').textContent=k+' · toma completa';q('#abrir').href=z.url;
 q('#resumen').textContent=k+'   ·   '+z.distancia+' px de recorrido   ·   '+z.error+' niveles Y8 de error de forma';
 document.querySelectorAll('nav button').forEach(b=>b.setAttribute('aria-pressed',String(b.textContent===k)));
}
v.onloadedmetadata=()=>{v.playbackRate=+vel.value;v.currentTime=pendiente;if(seguir)v.play().catch(()=>{})};
v.onloadeddata=v.onseeked=v.onpause=()=>{dibujar();q('#play').textContent=v.paused?'Reproducir':'Pausar'};
v.onplay=()=>{q('#play').textContent='Pausar';ciclo()};
q('#play').onclick=()=>v.paused?v.play():v.pause();
vel.onchange=()=>{v.playbackRate=+vel.value};
q('#guia').onchange=dibujar;
c.onclick=e=>{guia=e.offsetX/c.clientWidth;q('#guia').checked=true;dibujar()};
extremos.forEach((t,i)=>{const b=q('#e'+i);b.textContent+=' · '+t;b.onclick=()=>{v.pause();v.currentTime=(t-.5)/25}});
for(const k of Object.keys(fuentes)){const b=document.createElement('button');b.textContent=k;b.onclick=()=>elegir(k);q('#opciones').append(b)}
elegir('PVM · α 20')
</script></html>'''
