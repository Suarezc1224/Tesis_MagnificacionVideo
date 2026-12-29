"""Tablas estáticas imprimibles y explorador sin dependencias de las muestras a 10 Hz."""
import json
from pathlib import Path
from statistics import median


def fmt(x, n=2, signo=False):
    t = f'{x:.{n}f}'
    if float(t)==0: t=t.lstrip('-')
    elif signo and x>0: t='+'+t
    return t.replace('.',',').replace('-','−')


def d(x,n=2):
    return fmt(x,n,True)


def tabla(head,data,clase=''):
    cab=''.join(f'<th>{val}</th>' for val in head)
    filas=''.join('<tr>'+''.join(f'<td>{v}</td>' for v in fila)+'</tr>' for fila in data)
    return f'<div class="wrap"><table class="{clase}"><thead><tr>{cab}</tr></thead><tbody>{filas}</tbody></table></div>'


def publicar(out, plan, detalle, fuentes, grupos, nombres):
    rows=[v['fila'] for v in detalle]
    def absmed(k,rs=rows):
        return median(abs(r[k]) for r in rs)
    def cuenta(k,rs=rows):
        return sum(r[k]>0 for r in rs)
    def combo(r):
        return f"{r['escena'][:3]} con {r['metodo']} y α = {r['alpha']}"
    def pagina(i,tit):
        return f'<div class="page"><div class="rub"><b>MAGNIFICACIÓN DE VIDEO &nbsp; / &nbsp; CONTROL DE MUESTREO</b><span>{tit.upper()} &nbsp; · &nbsp; 0{i} / 04</span></div>'
    def referencia(i):
        return '<footer>Encuesta de sintéticos &nbsp; · &nbsp; AlgorritmoVM local &nbsp; · &nbsp; MATLAB R2024a <span>29 de diciembre de 2026</span></footer></div>'
    def tarjeta(valor,texto):
        return f'<div><strong>{valor}</strong><span>{texto}</span></div>'
    def origenes(s,fs):
        a=next(p for p in plan if p['nombre']==s and int(p['fs'])==fs)
        return f'<a href="../../{a["ruta"]}">{fs} fps</a>'
    maxr=max(rows,key=lambda r:abs(r['cambio_RGB8_pct']))
    ex=absmed('cambio_anterior_pct')
    actual=absmed('cambio_AVI_pct')
    bruto=absmed('cambio_RGB8_pct')
    comun=absmed('cambio_comun_pct')
    regular=median(r['cambio_RGB8_pct'] for r in rows)
    antiguas=sum(abs(r['cambio_AVI_pct'])<abs(r['cambio_anterior_pct']) for r in rows)
    pico=sum(abs(r[f'pico_RGB8_{fs}_Hz']-r['f0_Hz'])<1e-8 for r in rows for fs in (30,1000))
    html=pagina(1,'Resultados')
    html+='<h1>¿Cuánto cambia la ganancia a 1000 fps?</h1>'
    html+=f'''<p class="lead">Con originales sin pérdidas, la mediana del cambio absoluto de ganancia fue <b>{fmt(bruto,3)} %</b> antes de comprimir. El mayor cambio fue de {d(maxr['cambio_RGB8_pct'],3)} % en {combo(maxr)}.</p>'''
    html+='<div class="cards">'+tarjeta(f'{fmt(bruto,3)} %','Antes de codificar · RGB8')+tarjeta(f'{fmt(actual,3)} %','AVI del control')+tarjeta(f'{fmt(ex,3)} %','AVI con originales anteriores')+'</div>'
    html+=f'''<p class="note">Cada cifra resume |ΔG| de los mismos 36 pares. Para comparar con la corrida anterior se usan las dos columnas de AVI, ambas con Motion JPEG de calidad 95. En {antiguas} de 36 pares la diferencia absoluta fue menor en el control.</p>'''
    html+='<h2>Efecto por señal y algoritmo</h2>'
    tab=[]
    for g in grupos:
        if g['familia']=='Todas' or g['metodo']=='Todos':continue
        tab.append([g['familia'],g['metodo'],d(g['mediana_cambio_RGB8_pct'],3),
                   fmt(g['mediana_abs_cambio_RGB8_pct'],3),fmt(g['max_abs_RGB8_pct'],3),
                   d(g['mediana_delta_R_RGB8_dB']),d(g['mediana_D_RGB8_dB']),f"{g['positivos_RGB8']} / 6"])
    html+=tabla(['Señal','Método','ΔG (%)','|ΔG| (%)','Máx. |ΔG| (%)','ΔR (dB)','D (dB)','G sube'],tab)
    html+='<p class="note">Cada fila reúne dos escenas y tres valores de α. Se muestran medianas excepto el máximo y el conteo. ΔG conserva el signo y <span style="white-space:nowrap">|ΔG|</span> mide el tamaño de la diferencia. Se usa la señal RGB8 previa al AVI.</p>'
    html+='<h2>Mediana de |ΔG| por α antes de comprimir</h2>'
    alfas=[]
    for a in (5,10,20):
        sel=[r for r in rows if r['alpha']==a]
        alfas.append([a]+[fmt(absmed('cambio_RGB8_pct',[r for r in sel if r['metodo']==m]),3)+' %' for m in ('EVM','PVM','Riesz')]+[fmt(absmed('cambio_RGB8_pct',sel),3)+' %'])
    html+=tabla(['α','EVM','PVM','Riesz','12 pares'],alfas,'pares')
    html+=f'''
    <h2>Qué se observa a ambas tasas</h2>
    <p>La mediana con signo de ΔG fue {d(regular,3)} %. La ganancia aumentó en {cuenta('cambio_RGB8_pct')} de 36 pares. El pico coincidió con la frecuencia de la escena en {pico} de 72 salidas. La relación armónico/residuo R fue mayor a 1000 fps en {cuenta('delta_R_RGB8_dB')} pares. Al descontar el cambio de R de los originales, quedaron {cuenta('D_RGB8_dB')} con D positivo.</p>
    <p>En los AVI anteriores, R había aumentado en {cuenta('delta_R_anterior_dB')} de 36 pares, con una mediana de {d(median(r['delta_R_anterior_dB'] for r in rows))} dB. Con originales sin pérdidas aumentó en {cuenta('delta_R_AVI_dB')} pares y la mediana fue {d(median(r['delta_R_AVI_dB'] for r in rows))} dB.</p>
    <div class="callout"><b>Lectura práctica</b><p>__LECTURA__</p></div>'''+referencia(1)
    html+='<div class="interactive" id="explorar"><h2>Explorar un par sincronizado</h2><div id="selector"></div><div id="links"></div><div id="grafico"></div><p id="leyenda"></p><p class="note">Cada punto es una de las 100 muestras simultáneas del RGB8 previo al AVI, separadas por 0,1 s. Las líneas unen puntos para facilitar la lectura. El segundo gráfico muestra la diferencia 1000 − 30 fps. El ajuste principal usa todos los cuadros de cada tasa.</p></div>'
    for idx,(tit,inicio,descripcion) in enumerate([
        ('Movimiento a 2 Hz',0,'El centro se mide en píxeles. La señal nominal oscila ±0,2 px en X o en Y. El filtro cubre de 1 a 3 Hz. Cada ciclo se representa con 15 muestras a 30 fps y 500 a 1000 fps.'),
        ('Crominancia a 1,2 Hz',2,'Se miden niveles RGB8 del canal rojo o azul dentro de la figura. El filtro ideal actúa en I/Q de 0,9 a 2,3 Hz. La señal tiene 25 y 833,33 muestras por ciclo en promedio.')],2):
        html+=pagina(idx,'Movimiento' if idx==2 else 'Color')+f'<h1>{tit}</h1><p>{descripcion}</p>'
        for escena in list(nombres)[inicio:inicio+2]:
            parrs=[r for r in rows if r['escena']==escena]
            dec=4 if idx==2 else 3
            x=parrs[0]
            html+=f'''<h2>{escena[:3]} &nbsp; {nombres[escena]} <small>A de entrada &nbsp; {fmt(x['A_entrada_30'],dec)} / {fmt(x['A_entrada_1000'],dec)} {x['unidad']}</small></h2>'''
            tabla_s=[]
            for r in parrs:
                tabla_s.append([r['metodo'],r['alpha'],fmt(r['G_RGB8_30'],3),fmt(r['G_RGB8_1000'],3),
                    '<b>'+d(r['cambio_RGB8_pct'],3)+'</b>',d(r['cambio_comun_pct'],3),d(r['delta_fase_deg'],3),
                    d(r['delta_R_RGB8_dB']),d(r['cambio_AVI_pct'],3),d(r['cambio_anterior_pct'],3)])
            html+=tabla(['Método','α','G 30','G 1000','ΔG','Común','Δφ (°)','ΔR (dB)','AVI','Anterior'],tabla_s,'pares')
        html+='<p class="note">G es un factor. ΔG, Común, AVI y Anterior indican el cambio porcentual de ganancia de 30 a 1000 fps. ΔG usa los RGB8 nativos, Común usa solo los 100 instantes compartidos y las dos últimas columnas usan los AVI del control y de la corrida previa. Δφ es la variación del desfase respecto a la entrada.</p>'
        html+='<div class="callout"><b>Interpretación</b><p>'+('__MOV__' if idx==2 else '__COL__')+'</p></div>'+referencia(idx)
    html+=pagina(4,'Método y controles')+'<h1>Cómo se controló la comparación</h1>'
    html+='<p>Se sintetizaron ocho originales de 400 × 400 píxeles y 10 s en Motion JPEG 2000 reversible. Cada uno de los 41&nbsp;200 cuadros decodificados coincidió con el RGB8 generado. Cada escena comparte 100 instantes entre tasas. En estos 400 cotejos la diferencia máxima fue de cero niveles en todos los canales.</p>'
    entradas=[]
    for s in nombres:
        a,b=[fuentes[s,t] for t in (30,1000)]
        entradas.append([s[:3]+' · '+a['senal'],a['unidad'],fmt(a['amplitud'],5),fmt(b['amplitud'],5),fmt(a['arm_res_dB']),fmt(b['arm_res_dB']),origenes(s,30)+' · '+origenes(s,1000)])
    html+=tabla(['Escena','Unidad','A 30','A 1000','R 30 (dB)','R 1000 (dB)','Originales MJ2'],entradas)
    html+='<h2>Dos formas de comparar las muestras</h2>'
    html+=f'''<p>En cada tasa se ajusta una constante, un seno y un coseno a la frecuencia objetivo sobre los 10 s. El movimiento se obtiene de los cruces a mitad de contraste del perfil central y el color de una región central de 21 × 21 píxeles. La cuantización a RGB8 y las distintas fases observadas pueden producir amplitudes de entrada ligeramente diferentes aun con capturas simultáneas idénticas.</p>
    <div class="formula"><b>G</b> = A de salida / A de entrada &nbsp; · &nbsp; <b>ΔG (%)</b> = 100 × (G a 1000 fps / G a 30 fps − 1)<br>
    <b>R (dB)</b> = 20 log₁₀ [ A / (√2 × RMS del residuo) ] &nbsp; · &nbsp; <b>D</b> = ΔR de salida − ΔR de entrada</div>
    <p>Se repite el ajuste sobre k/10 s para k de 0 a 99, usando índices 3k y 100k. La mediana de |ΔG| fue {fmt(comun,3)} % en esa malla común. Esta comprobación utiliza menos fases del ciclo. R describe el ajuste a la sinusoide y puede variar por cuantización, armónicos o transitorios.</p>
    <h2>Filtros, almacenamiento y límites</h2>
    <p>En movimiento, EVM empleó la pirámide laplaciana y filtrado ideal, PVM usó octavas y FIR periódico con ventana Hamming, y Riesz conservó el estado del Butterworth causal en toda la serie. En color, EVM amplificó el plano gaussiano y los otros métodos modificaron amplitud y residuo conservando la fase.</p>
    <p>Las bandas se mantuvieron en Hz. Con las dos tasas, 10 s dan una separación espectral de 0,1 Hz. Pasar de 300 a 10&nbsp;000 cuadros por video lleva el intervalo entre muestras de 33,33 a 1 ms. Solo se reutilizaron periodos comprobados en las rutas de filtrado circular.</p>
    <div class="callout"><b>Influencia del AVI y costo de almacenamiento</b><p>La mediana de la diferencia absoluta entre el ΔG anterior y posterior al codificador de salida fue de {fmt(absmed('efecto_AVI_pp'),3)} puntos porcentuales. En {sum(r['cambio_RGB8_pct']*r['cambio_AVI_pct']<0 for r in rows)} pares se invirtió el signo. Los 36 AVI de 30 fps ocuparon 71,31 MB y los de 1000 fps, 2298,31 MB. El espacio se multiplicó por 32,23.</p></div>
    <p>El control mide el cambio de muestreo con estas implementaciones, incluido el diseño discreto de los filtros. Se fijó α y se midió la ganancia real. Se ensayó una fase inicial por escena, sin réplicas ni efectos de exposición o ruido de cámara. La comparación histórica también cambia la generación de las entradas.</p>
    <p class="note">Fuentes locales en Data/resultados/SinteticosFPSControl/ · plan.csv, metricas.csv, efecto_fps.csv, resumen_control.csv y JSON por video. Referencia histórica en SinteticosFPS/comparacion.csv. Protocolo en Reportes/PruebasVM/SinteticosFPS/Control/.</p>'''+referencia(4)
    lectura,mov,col=interpretar(rows)
    html=html.replace('__LECTURA__',lectura).replace('__MOV__',mov).replace('__COL__',col)
    plantilla=(Path(__file__).with_name('control.html')).read_text(encoding='utf-8')
    resultado=plantilla.replace('<!--RES-->',html).replace('/*DETALLE*/[]',json.dumps(detalle,ensure_ascii=False,separators=(',',':')))
    (out/'informe.html').write_text(resultado,encoding='utf-8')


def interpretar(rows):
    diferencias=[abs(r['cambio_RGB8_pct']) for r in rows]
    lectura=(f"En {sum(x<1 for x in diferencias)} de 36 pares el cambio absoluto de ganancia fue inferior al 1 %. "
             "Para estas señales, 30 fps bastaron para estimar la frecuencia y obtener ganancias similares. El paso de 1 ms de los 1000 fps es útil para estudiar el detalle temporal.")
    mov=("PVM obtuvo la mayor ganancia de movimiento en las dos figuras para cada tasa y α. Con EVM y α = 10 en O02, las posiciones coinciden en los 100 instantes comunes. "
         "En Riesz, el desfase se hizo entre 0,39° y 0,74° más negativo a 1000 fps. La mayor diferencia RMS de posición en instantes comunes fue de 0,053 px, en O02 con Riesz y α = 20.")
    azules=[r[f'extremos_RGB8_{fs}_pct'] for r in rows if r['escena'].startswith('O06') and r['alpha']==20 for fs in (30,1000)]
    col=(f"Con α = 20 en O06, entre el {fmt(min(azules))} % y el {fmt(max(azules))} % de las muestras del canal azul quedaron en niveles ≤ 1 o ≥ 254. "
         "El mejor ajuste de ese canal se obtuvo con α = 10 en las dos tasas y los tres métodos. En O05, las tres salidas de EVM coincidieron en la señal medida en los 100 instantes comunes.")
    return lectura,mov,col
