"""Informe local sin red. Se genera después de evaluar.py y montajesCamara."""
from html import escape
from urllib.parse import quote
from evaluar import D, METODOS, evaluar, leer, serie, np, detrend, espectro, baja

COLORES=['#37485a','#b15000','#006b69','#7540a6']
def fmt(x,k=2):
    return f'{float(x):.{k}f}'.replace('.',',') if x!='' else '—'


def tabla(headers,rows):
    th=''.join(f'<th>{x}</th>' for x in headers.split('|'))
    tr=''.join('<tr>'+''.join(f'<td>{x}</td>' for x in row)+'</tr>' for row in rows)
    return f'<div class="scroll"><table><thead><tr>{th}</tr></thead><tbody>{tr}</tbody></table></div>'


def grafica(curvas,xmax,unidad,franja=None):
    h=225; w=900; l=78; r=w-16; t=15; b=h-42
    alto=max(max(abs(y)) for _,y in curvas)*1.06
    bajo=0 if franja else -alto
    def px(x): return l+(r-l)*x/xmax
    def py(y): return b-(b-t)*(y-bajo)/(alto-bajo)
    out=[f'<svg role="img" aria-label="{unidad}" viewBox="0 0 {w} {h}">']
    if franja:
        out.append(f'<rect x="{px(franja[0])}" width="{px(franja[1])-px(franja[0])}" y="{t}" height="{b-t}" fill="#e4efe5"/>')
    for y in np.linspace(bajo,alto,5):
        out.append(f'<path d="M{l} {py(y)} H{r}" stroke="#d9e0e3"/><text x="{l-9}" y="{py(y)+5}" text-anchor="end">{fmt(y,3)}</text>')
    for x in np.linspace(0,xmax,6):
        out.append(f'<text x="{px(x)}" y="{b+21}" text-anchor="middle">{fmt(x,2 if xmax<2 else 1)}</text>')
    for c,(x,y) in zip(COLORES,curvas):
        pts=' '.join(f'{px(a):.1f},{py(v):.1f}' for a,v in zip(x,y))
        out.append(f'<polyline points="{pts}" fill="none" stroke="{c}" stroke-width="1.55" stroke-linejoin="round"/>')
    return ''.join(out)+f'<text x="{(l+r)/2}" y="{h-1}" text-anchor="middle">{unidad}</text></svg>'


def caso(a,met,sub,pref=''):
    id=a['id']; d=D/id; es_baja=pref=='B_'
    f=leer(d/('planB.json' if es_baja else 'plan.json'))
    claves=[pref+m for m in METODOS]
    rs=[met[id,k] for k in claves]
    e=met[id,'B_Entrada' if es_baja else 'Entrada']
    curvas=[]; frecs=[]; rows=[]
    mov=a['grupo']=='celular'
    for c,k,m,z in zip(COLORES,claves,METODOS,rs):
        if k=='B_Entrada': k='Entrada'
        y=serie(d,k,f)
        ts=(y['cuadro']-1)/f['fs']
        curvas.append((ts,detrend(y['x'])))
        hz,sp=espectro(y['x'],f['fs'])
        limite=min(f['fs']/2,max(55,f['banda'][1]*1.35))
        frecs.append((hz[hz<=limite],sp[hz<=limite]))
        rows.append([f'<a style="color:{c}" href="{id}/{k}.csv">{m}</a>',fmt(z['pico_Hz']),fmt(z['amplitud_px'],4),
                     fmt(z['ganancia'])+'×',fmt(z['cambio_fase_grados'],1),fmt(z['arm_res_dB'],1),
                     fmt(z['ruido_paso_Y'],3),fmt(z['extremos_pct'],2),fmt(z['seg_motor'],1)])
    esc='reproducción' if mov else 'captura inferida' if a['grupo']=='recorte' else 'captura'
    titulo=escape(a['archivo'])+(' · Banda baja' if es_baja else ' · Wiener' if pref else '')
    nominal=f['f0']; ini,fin=f['banda']
    leyenda=''.join(f'<span style="color:{c}">━ {m}</span> ' for c,m in zip(COLORES,METODOS))
    rutas=''.join(f'<a href="{id}/{pref}{m}.avi">{m} · AVI</a>' for m in METODOS[1:])
    completo=f'../..'+'/Originales/CamaraPropia/'+quote(a['archivo'])
    opcion=f'<button data-id="{id if pref else id+"W"}">Ver '+('sin filtro' if pref else 'con Wiener')+'</button>' if a['sigma_W'] else ''
    ficha='planW.json' if pref and a['criterio']=='relativa' else 'plan.json'
    if id=='C0093':
        opcion='<button data-id="C0093">Ver banda inicial</button>' if es_baja else '<button data-id="C0093B">Ver banda baja</button>'
    if es_baja: ficha='planB.json'
    juicio='Ajuste de entrada consistente' if e['consistente'] else 'Entrada de interpretación limitada'
    advertencia=''
    if es_baja: advertencia+=' Exploración posterior entre 1 y 200 Hz, excluida de la comparación principal.'
    if min(nominal-(.6 if mov else 1 if es_baja else 10),(14 if mov else 200)-nominal)<=e['df_Hz']/8+1e-8:
        advertencia+=' El pico de búsqueda toca un límite.'
    if e['fc_en_banda']==0:
        advertencia+=' La banda deja fuera el máximo del espectro amplio.'
    if e['pico_amplio_Hz']/e['df_Hz']<2.001:
        advertencia+=' El máximo amplio abarca dos ciclos o menos. Puede incluir deriva.'
    if a['grupo']=='recorte':
        advertencia+=' Recorte derivado del inicio de '+id[:-1]+'. No es una repetición independiente.'
    if mov: advertencia+=' La captura del celular no está documentada. Todas las frecuencias usan el tiempo de reproducción.'
    if id=='C0070': advertencia+=' Se recomienda Wiener para este caso. La selección se añadió al observar la poca luz.'
    elif a['sigma_W']: advertencia+=' Wiener reduce la fluctuación de pared, pero la señal original es débil para verificar la conservación del movimiento.'
    sb=''
    if id in sub and not es_baja:
        filas=[[fmt(v['fs_Hz']),v['n'],fmt(v['muestras_ciclo']),fmt(v['pico_directo_Hz']),
                fmt(v['pico_antialias_Hz']),fmt(v['pico_desfase_min_Hz'])+' – '+fmt(v['pico_desfase_max_Hz']),
                fmt(v['energia_desde_nyquist_pct'],1)] for v in sub[id]]
        sb='<h3>¿Qué cambia al reducir los fps?</h3>'+tabla('fps|N|Muestras/ciclo|Directo · Hz|Con filtro · Hz|Rango por inicio · Hz|Energía ≥ Nyquist · %',filas)
        sb+='<p>Desplazamiento de entrada sin Wiener. El máximo se busca desde un intervalo espectral hasta el nuevo Nyquist. El rango recorre todos los cuadros iniciales posibles del paso. La energía por encima del corte incluye movimiento, deriva de bordes y ruido.</p>'
    return f"""
    <article id="{id}{pref[:1]}" hidden>
    <div class="bar"><h2>{titulo}</h2>{opcion}</div>
    <p>{a['n_leidos']} cuadros · {fmt(f['fs'],3)} fps de {esc} · {fmt(f['n']/f['fs'],3)} s · Banda {fmt(ini)} a {fmt(fin)} Hz</p>
    <div class="player"><div class="labels">{rutas}</div>
    <video controls muted loop playsinline preload="none" data-src="{id}/{pref}Comparacion.mp4"></video></div>
    <div class="bar"><small>Comparación visual · paneles de 128 × 128 px · {fmt(a['fps_serie'],3)} fps</small>
    <a href="{completo}">Original MP4</a><a href="{id}/{ficha}">Parámetros y regiones</a></div>
    <div class="callout"><b>{juicio}.</b> El ajuste a {fmt(nominal)} Hz da {fmt(e['arm_res_dB'],1)} dB. Los máximos de las dos mitades son {fmt(e['pico1_Hz'])} y {fmt(e['pico2_Hz'])} Hz. El máximo local más alto del espectro amplio está en {fmt(e['pico_amplio_Hz'])} Hz.{advertencia}</div>
    <h3>Desplazamiento horizontal superior · px</h3><div class="key">{leyenda}</div>
    {grafica(curvas,(f['n']-1)/f['fs'],'Tiempo de '+esc+' (s)')}
    <h3>Espectro de amplitud · px</h3>
    {grafica(frecs,limite,'Frecuencia (Hz)',(ini,fin))}
    <p>La franja indica la banda. Señales sin tendencia entre los cuadros {f['inicio']} y {f['fin']}. Ventana Hann para el espectro. Separación fs/N de {fmt(e['df_Hz'],3)} Hz. La interpolación no mejora esa resolución.</p>
    {tabla('Señal|Pico · Hz|A · px|Ganancia|Δ fase · °|Aj. · dB|Ruido · Y8|Extremos · %|Motor · s',rows)}
    <p>Los enlaces de señal abren los registros. Amplitud y fase a {fmt(nominal)} Hz por mínimos cuadrados. Ganancia y fase respecto a la entrada sin filtro. El ajuste compara la componente armónica con el residuo. Ruido aparente por diferencias en pared. Extremos de luminancia en la región superior.</p>
    <p>En la entrada base, la amplitud inferior es {fmt(e['inferior_px'],4)} px y la del desplazamiento superior menos inferior es {fmt(e['diferencial_px'],4)} px. El máximo de brillo de la pared se ubica en {fmt(e['pico_pared_Hz'])} Hz. La pared nativa tiene media {fmt(a['pared_Y'],1)} y fluctuación {fmt(a['ruido_nativo_Y'])} niveles.</p>
    {sb}</article>"""


def balance(inv,met):
    filas=[]
    for a in inv:
        id=a['id']; e=met[id,'Entrada']
        g=[fmt(met[id,m]['ganancia'])+'×' for m in METODOS[1:]]
        filas.append([f'<button data-id="{id}">{id}</button>',a['grupo'],fmt(a['fps_lector'],3),
                      a['n_leidos'],fmt(a['f0_Hz']),fmt(e['pico_amplio_Hz']),fmt(e['arm_res_dB'],1),
                      *g,'Sí' if a['consistente'] else 'No'])
    resumen=[]
    for m in METODOS[1:]:
        r=[met[a['id'],m] for a in inv]
        valores=[]
        for grupo in ('Sony','celular'):
            z=[met[a['id'],m] for a in inv if a['grupo']==grupo]
            valores.extend([fmt(np.median([x['ganancia'] for x in z]))+'×',
                            fmt(np.median([x['ruido_paso_Y'] for x in z]),3)])
        resumen.append([m,*valores,fmt(sum(x['seg_motor'] for x in r),1),
                        fmt(6918/sum(x['seg_motor'] for x in r),1)])
    base=[a for a in inv if a['grupo']!='recorte']
    buenos=[a['id'] for a in base if a['consistente']]
    b=met['C0093','B_Entrada']
    gb=', '.join(m+' '+fmt(met['C0093','B_'+m]['ganancia'])+'×' for m in METODOS[1:])
    return f"""
    <p>De las 15 entradas sin contar los dos recortes C, {len(buenos)} cumplen el criterio de consistencia en la banda inicial ({', '.join(buenos)}). Se exige un ajuste de entrada de al menos 0 dB, concordancia por mitades y un pico alejado de los límites de búsqueda. Una toma que falla puede contener movimiento fuera de la banda o en un intervalo más corto.</p>
    {tabla('Caso|Grupo|fps lector|N|Objetivo Hz|Amplio Hz|Aj. dB|EVM|PVM|Riesz|Consistente',filas)}
    <p>El objetivo es el pico de búsqueda en la entrada. El máximo amplio es el mayor máximo local después de quitar tendencia. Los Hz de celular se refieren a la reproducción. En cada caso, las tres ganancias se miden a la misma frecuencia objetivo y en los mismos píxeles.</p>
    <p>En <button data-id="C0093B">C0093 · banda baja</button> el segundo ensayo se centró en {fmt(b['f0_Hz'])} Hz. Su ajuste de entrada fue {fmt(b['arm_res_dB'],1)} dB. Las ganancias fueron {gb}. Solo hay dos ciclos en la ventana. Estos resultados se excluyen del resumen.</p>
    <h3>Ganancia y coste de las 51 salidas base</h3>
    {tabla('Método|G Sony|Ruido Sony|G celular|Ruido celular|Total s|Cuadros/s',resumen)}
    <p>Medianas descriptivas de ganancia y fluctuación de pared en Y8 para 8 Sony originales y 7 celulares, incluidas señales débiles. El tiempo de motor incluye lectura y escritura de los 17 casos, sin preparación ni evaluación. Una pasada en MATLAB con un hilo de cálculo. La velocidad media no acredita tiempo real. Las ganancias no se igualaron, por lo que estas cifras no establecen un ganador de calidad.</p>"""


def tasas(sub,met):
    e=met['C0075','Entrada']; fs=1000
    filas=[[1000,e['n_ventana'],fmt(fs/e['f0_Hz']),fmt(e['pico_Hz']),'—',fmt(met['C0070','Entrada']['pico_pared_Hz'])]]
    for s,p in zip(sub['C0075'],sub['C0070']):
        filas.append([fmt(s['fs_Hz']),s['n'],fmt(s['muestras_ciclo']),fmt(s['pico_directo_Hz']),
                      fmt(s['pico_desfase_min_Hz'])+' – '+fmt(s['pico_desfase_max_Hz']),fmt(p['pared_directo_Hz'])])
    return f"""<p>La Sony DSC-RX100M7 declara 1000 fps en el XML y en los 4200 registros temporales de sus ocho originales. La pista de video avanza a 25 fps. Cada cuadro corresponde a 1 ms de captura y 40 ms de pantalla. Las tomas originales duran de 0,300 a 0,828 s físicos. La tasa permite distinguir componentes menores de 500 Hz, pero la resolución espectral sigue limitada por el tiempo observado.</p>
    {tabla('fps|N · C0075|Muestras/ciclo|Pico Hz|Rango por inicio Hz|Pared C0070 Hz',filas)}
    <p>Al reducir la misma serie de C0075, su máximo de unos 12 Hz aún se distingue a 100 fps. Cerca de 30 fps quedan 2,54 muestras por ciclo. En C0070, la componente de brillo de 119,8 Hz se observa alrededor de 20 Hz al tomar uno de cada diez cuadros. Es compatible con alias temporal. La medición de pared no identifica una frecuencia mecánica.</p>
    <p>Para la componente principal de C0075, 1000 fps proporcionan más muestras y margen para observar armónicos. Estos datos no demuestran que se necesiten 1000 fps para estimar ese pico. Para frecuencias bajas convienen registros más largos. Las cámaras no se compararon con iluminación, exposición, encuadre y disparo sincronizados.</p>
    <p>El submuestreo se aplica al desplazamiento o brillo de entrada. No se vuelve a ejecutar la magnificación a cada tasa. Los dos recortes de cámara se alinean mejor con los cuadros 1–252 y 1–250 de C0075 y C0078. Se infiere que mantienen el paso. En celular los tiempos son variables, con un primer intervalo atípico y 13 transiciones idénticas en la malla de lectura. Se conserva la serie y se aproxima el paso por su mediana.</p>"""


def ruido(inv,pares):
    filas=[]
    for p in pares:
        filas.append([p['id'],p['registro'],fmt(p['ruido_pct']),fmt(p['amplitud_pct']),fmt(p['fase_grados']),
                      fmt(p['pico_intervalos']),'Sí' if p['cumple_par'] else 'No'])
    aceptadas=', '.join(x['id'] for x in pares if x['recomendar_toma'] and x['registro']=='Entrada') or 'ninguna'
    seleccion=', '.join(a['id']+' (σ '+fmt(a['sigma_W'],1)+', selección '+a['criterio']+')' for a in inv if a['sigma_W'])
    return f"""<p>La sensibilidad ISO y la exposición no se confirmaron. La fluctuación medida incluye compresión, luz y posibles movimientos de la escena. Se comparó un Wiener espacial 3 × 3 antes de magnificar en {seleccion}. Cada terna comparte una única entrada prefiltrada. La reducción espacial previa también suaviza la imagen.</p>
    {tabla('Caso|Pareja|Δ ruido %|Δ amplitud %|Δ fase °|Δ pico / Δf|Cumple',filas)}
    <p>Las diferencias se calculan frente al mismo método sin Wiener. Un valor negativo de ruido indica reducción. Para recomendar el filtro se exige un ajuste de entrada consistente y que las cuatro parejas reduzcan al menos 5 % el ruido, con cambio de amplitud de hasta 5 %, fase de hasta 10° y pico de hasta medio intervalo. El criterio conjunto se cumple en <b>{aceptadas}</b>. La evaluación no certifica ausencia de alteración ni permite atribuir la fluctuación al ISO.</p>"""


def generar():
    inv,reg,pares,reducciones=evaluar()
    met={(x['id'],x['registro']):x for x in reg+baja()}
    sub={r['id']:[s for s in reducciones if s['id']==r['id']] for r in reducciones}
    opciones=[]; articulos=[]
    for a in inv:
        for p,titulo in [('', ''),('W_', ' · Wiener'),('B_', ' · Banda baja')]:
            if (a['id'],p+'EVM') not in met: continue
            assert (D/a['id']/(p+'Comparacion.mp4')).is_file()
            opciones.append(f"""<option value="{a['id']}{p[:1]}">{escape(a['archivo'])}{titulo}</option>""")
            articulos.append(caso(a,met,sub,p))
    from pathlib import Path
    pagina=Path(__file__).with_name('visor.html').read_text(encoding='utf-8')
    for key,valor in dict(OPCIONES=''.join(opciones),CASOS=''.join(articulos),BALANCE=balance(inv,met),
                          FPS=tasas(sub,met),RUIDO=ruido(inv,pares)).items():
        pagina=pagina.replace('__'+key+'__',valor)
    with (D/'informe.html').open('x',encoding='utf-8') as out:
        out.write(pagina)


if __name__=='__main__': generar()
