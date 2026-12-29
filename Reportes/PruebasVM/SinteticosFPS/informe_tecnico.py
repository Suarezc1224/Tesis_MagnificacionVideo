"""Informe de lectura técnica para la selección fija O01, O02, O05 y O06."""
from pathlib import Path
from statistics import median
from reportlab.lib.colors import HexColor
from reportlab.lib.pagesizes import A4
from reportlab.pdfbase import pdfmetrics as fonts
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.pdfgen.canvas import Canvas

W, H = A4
L, R = 40, W-40
AN = R-L
MAR = '#102637'
TEX = '#203849'
GRIS = '#485F70'
CLARO = '#EDF4F7'
BORDE = '#D2DFE6'
VERDE = '#006F66'
MENTA = '#E3F5EF'
OCRE = '#995117'
CREMA = '#FFF1DD'
BLANCO = '#FFFFFF'
METODOS = ('EVM','PVM','Riesz')


def fmt(v, dec=2, signo=False):
    return ('+' if signo and v > 0 else '') + f'{v:.{dec}f}'.replace('.',',').replace('-','−')


def cambio(v):
    return fmt(v, signo=True)


def ancho(t, fuente, tam):
    return fonts.stringWidth(t,fuente,tam)


class Pagina:
    def __init__(self, path):
        for nombre, arch in [('N','segoeui'),('B','segoeuib'),('M','seguisb')]:
            fonts.registerFont(TTFont(nombre,str(Path('C:/Windows/Fonts')/(arch+'.ttf'))))
        self.c = Canvas(str(path), pagesize=A4, pageCompression=1)
        self.c.setTitle('30 y 1000 fps | Comparación de cuatro sintéticos de la encuesta')
        self.c.setAuthor('Tesis de magnificación de video')
        self.c.setSubject('EVM, PVM y Riesz con α = 5, 10 y 20. Medición de movimiento y crominancia.')

    def texto(self, x, y, s, t=10.5, f='N', color=TEX, align='l', limite=None):
        s = str(s)
        w = ancho(s, f, t)
        if limite:
            assert w <= limite + .1, (s, w, limite)
        x -= {'l':0,'c':.5*w,'r':w}[align]
        assert x >= L-1 and x+w <= R+1, (s,x,w)
        self.c.setFillColor(HexColor(color))
        self.c.setFont(f,t)
        self.c.drawString(x,H-y,s)

    def caja(self, x, y, w, h, c=CLARO, r=0):
        self.c.setFillColor(HexColor(c))
        self.c.roundRect(x,H-y-h,w,h,r,stroke=0,fill=1)

    def linea(self, y, x=L, fin=R):
        self.c.setLineWidth(.6)
        self.c.setStrokeColor(HexColor(BORDE))
        self.c.line(x,H-y,fin,H-y)

    def bloque(self, y, s, n, x=L, w=AN, t=10.8, alto=15.3, color=TEX, fuente='N'):
        lineas = []
        l = ''
        for palabra in s.split():
            posible = (l+' '+palabra).strip()
            if ancho(posible,fuente,t) > w:
                lineas.append(l)
                l = palabra
            else:
                l = posible
        lineas.append(l)
        assert len(lineas) <= n, (n,lineas)
        for i, txt in enumerate(lineas):
            self.texto(x,y+i*alto,txt,t,fuente,color,limite=w)

    def abrir(self, num, leyenda, titulo, intro):
        self.c.bookmarkPage(str(num))
        self.c.addOutlineEntry(titulo, str(num))
        self.texto(L,36,'MAGNIFICACIÓN DE VIDEO    /    SINTÉTICOS DE LA ENCUESTA',9,'B',VERDE)
        self.texto(R,36,leyenda.upper(),9,'M',GRIS,'r')
        self.linea(48)
        self.texto(L,85,titulo,24,'B',MAR,limite=AN)
        self.bloque(110,intro,3,t=11.2,alto=15.7)
        self.linea(792)
        self.texto(L,811,'EVM   /   PVM   /   Riesz      •      MATLAB R2024a      •      29 de diciembre de 2026',8.6,'M',GRIS)
        self.texto(R,811,f'{num:02}   /   05',9,'B',VERDE,'r')

    def seccion(self, y, titulo, detalle=''):
        self.texto(L,y,titulo,14,'B',MAR)
        if detalle:
            self.texto(R,y,detalle,9.6,'M',GRIS,'r')

    def nota(self,y,alto,titulo,txt,n,tono=VERDE):
        self.caja(L,y,AN,alto,MENTA if tono==VERDE else CREMA,6)
        self.texto(L+13,y+21,titulo,11.5,'B',tono)
        self.bloque(y+40,txt,n,L+13,AN-26,10.5,14.4)

    def tabla(self, y, titulos, bordes, datos, paso=18, tam=9.7, cab=9, grupos=3, destacado=-1):
        bordes=[L+v for v in bordes] + [R]
        self.caja(L,y,AN,21,MAR,3)
        for i, val in enumerate(titulos):
            iz, de = bordes[i:i+2]
            self.texto(iz+7 if i==0 else de-7,y+14.2,val,cab,'M',BLANCO,'l' if i==0 else 'r',de-13-iz)
        for j,fila in enumerate(datos):
            top = y+21+j*paso
            if (j//grupos)%2 == 0:
                self.caja(L,top,AN,paso,CLARO)
            if j%grupos == 0 and j>0:
                self.linea(top)
            for i, val in enumerate(fila):
                iz, de = bordes[i:i+2]
                tinta = TEX
                if i == destacado:
                    tinta = OCRE if str(val).startswith('−') else VERDE
                self.texto(iz+7 if i==0 else de-7, top+paso*.5+tam*.35, val, tam,
                           'M' if i in (0,destacado) else 'N',tinta,'l' if i==0 else 'r',de-13-iz)
        self.linea(y+21+paso*len(datos))


def resumen(p, rows):
    p.abrir(1,'Resultados principales','¿Qué aportan los 1000 fps?',
        'En las cuatro escenas, 30 fps bastaron para identificar la frecuencia. A 1000 fps se pudo observar cada ciclo con pasos de 1 ms. Las 36 salidas de esa tasa tuvieron un residuo del ajuste sinusoidal menor que sus pares de 30 fps.')
    stat = [(sum(r['delta_R_salida_dB']>0 for r in rows),'mejor ajuste de salida'),
            (sum(r['D_dB']>0 for r in rows),'ΔR de salida > ΔR de entrada'),
            (sum(r['delta_G_pct']>0 for r in rows),'mayor ganancia')]
    for j,(n,tit) in enumerate(stat):
        x=L+j*(AN+7)/3
        w=(AN-14)/3
        p.caja(x,161,w,66,MENTA if j==0 else CLARO,6)
        p.texto(x+11,191,f'{n} / 36',20,'B',VERDE if j==0 else MAR)
        p.texto(x+11,213,tit,9.25,'M',TEX,limite=w-20)
    p.seccion(258,'Cambios de 30 a 1000 fps','Medianas de seis pares por fila')
    p.bloque(279,'G es la ganancia respecto al original de cada tasa. R compara la sinusoide ajustada con su residuo. Un ΔR de salida positivo indica un mejor ajuste relativo. D descuenta el ΔR que ya presentan las entradas.',3,t=10.6)
    p.caja(L,320,AN,22,MAR,3)
    for pos,s in [(7,'Señal'),(93,'Método'),(194,'ΔG (%)'),(266,'ΔR (dB)'),(366,'D (dB)'),(508,'D > 0')]:
        p.texto(L+pos,335,s,9.2,'M',BLANCO,'l' if pos<110 else ('c' if pos==366 else 'r'))
    for i in range(6):
        mov = i<3
        metodo = METODOS[i%3]
        grupo = [r for r in rows if (r['escena'] in ('O01','O02'))==mov and r['metodo']==metodo]
        dg,dr,d = [median(r[k] for r in grupo) for k in ('delta_G_pct','delta_R_salida_dB','D_dB')]
        top=342+26*i
        if mov:
            p.caja(L,top,AN,26,CLARO)
        if i==3:
            p.linea(top)
        for x,txt in [(7,'Movimiento' if mov else 'Color'),(93,metodo),(194,cambio(dg)),(266,cambio(dr)),
                      (508,str(sum(r['D_dB']>0 for r in grupo))+' / 6')]:
            p.texto(L+x,top+17,txt,10,'M' if x==93 else 'N',TEX,'l' if x<110 else 'r')
        centro=L+366
        col=VERDE if d>=0 else OCRE
        p.caja(centro-.45,top,.9,26,'#859AA5')
        p.caja(centro+min(0,d*5),top+8,abs(d)*5,10,col,1)
        p.texto(centro+d*5+(5 if d>=0 else -5),top+17,cambio(d),9.6,'M',col,'l' if d>=0 else 'r')
    p.linea(498)
    p.bloque(515,'Cada par mantiene escena, método y α. La línea vertical marca D = 0. La última columna cuenta pares positivos. Los seis pares por fila proceden de dos escenas y tres valores de α, sin réplicas independientes.',2,t=9.4,alto=13,color=GRIS)
    p.seccion(562,'Qué cambia al aumentar el muestreo')
    p.bloque(583,'La ganancia varió entre −8,17 % y +3,55 %, con una mediana de '+cambio(median(r['delta_G_pct'] for r in rows))+' %. La mediana de ΔR de salida fue mayor en movimiento (+11,33 dB) que en color (+3,12 dB). Al descontar el cambio de los originales, D fue positivo en 7 de 18 pares de movimiento y en 13 de 18 de color.',4)
    p.bloque(650,'Los 72 AVI conservaron el pico esperado de 2 o 1,2 Hz. En 10 s se obtienen 300 o 10 000 cuadros, con el mismo paso de 0,1 Hz en la transformada discreta. Los 36 AVI de 1000 fps ocuparon 31,58 veces el espacio de los de 30 fps.',3)
    p.nota(706,70,'Elección para la encuesta',
        'Se recomiendan 30 fps para comparar ganancia y frecuencia. Los 1000 fps son útiles para inspeccionar un ciclo a cámara lenta o estudiar la forma temporal de la señal, especialmente con PVM en movimiento.',2)
    p.c.showPage()


def por_senal(p, rows, mov):
    if mov:
        p.abrir(2,'Movimiento   /   2 Hz','PVM amplifica más el desplazamiento',
            'PVM tuvo la mayor ganancia en las dos figuras para cada tasa y valor de α. Con α = 20, su mediana pasó de 18,50× a 18,23×. A 1000 fps, R de salida quedó por debajo del propio original en cinco de seis casos con Riesz, en uno con EVM y en ninguno con PVM.')
        casos=[('O01','Círculo · Centro X','0,1712 px   /   0,1957 px'),('O02','Cuadrado · Centro Y','0,1728 px   /   0,1965 px')]
    else:
        p.abrir(3,'Crominancia   /   1,2 Hz','En el canal azul conviene limitar α',
            'Al pasar a 1000 fps, la ganancia disminuyó en los nueve pares del canal rojo y aumentó en los nueve del azul. La amplitud absoluta de salida bajó en los 18 pares. En azul, α = 10 dio el mayor R de salida en los tres métodos y a ambas tasas.')
        casos=[('O05','Círculo · Canal rojo','3,934   /   3,828 RGB8'),('O06','Cuadrado · Canal azul','5,184   /   4,998 RGB8')]
    for k,(esc,tit,ent) in enumerate(casos):
        top=167+228*k
        p.seccion(top,esc+'    '+tit,'Entrada 30 / 1000 fps     '+ent)
        datos = []
        for h in METODOS:
            for a in (5,10,20):
                r=next(x for x in rows if (x['escena'],x['metodo'],x['alpha'])==(esc,h,a))
                datos.append([h if a==5 else '',str(a),fmt(r['G30']),fmt(r['G1000']),cambio(r['delta_G_pct']),
                              fmt(r['R_salida_30_dB']),fmt(r['R_salida_1000_dB']),cambio(r['delta_R_salida_dB']),cambio(r['D_dB'])])
        p.tabla(top+10,['Método','α','G 30','G 1000','ΔG (%)','R 30','R 1000','ΔR','D'],
                [0,64,94,149,210,276,336,397,457],datos,paso=17.8,tam=9.7,destacado=8)
    p.bloque(604,'G se expresa en veces. R, ΔR y D se expresan en dB. Las columnas R corresponden a las salidas. Cada diferencia se calcula antes de redondear. La página 5 detalla las fórmulas y los controles.',2,t=9.4,alto=12.8,color=GRIS)
    if mov:
        p.seccion(645,'La fase depende del filtro')
        p.bloque(666,'En la banda de 1 a 3 Hz, EVM usó un filtro ideal y PVM un FIR periódico con ventana Hamming. A 1000 fps sus cambios de fase fueron cercanos a 0°. Riesz mantuvo un Butterworth causal de primer orden y mostró entre −12,85° y −10,35°, equivalentes a unos 14–18 ms de retraso a 2 Hz.',3,t=10.45,alto=14)
        p.nota(710,68,'A 1000 fps aumentó el desplazamiento de salida en los 18 pares',
               'En O02 con α = 20, EVM pasó de 1,923 a 2,008 px. La amplitud de entrada aumentó un 13,7 %, lo que explica que la ganancia cayera de 11,13× a 10,22× pese al mayor desplazamiento.',2)
    else:
        p.seccion(645,'Por qué el canal importa')
        p.bloque(666,'Los tres métodos filtraron I/Q de 0,9 a 2,3 Hz con filtro ideal. EVM amplificó la variación del plano gaussiano. PVM y Riesz modificaron la amplitud y el residuo conservando la fase. En O05 con α = 20, EVM y Riesz superaron 36 dB a 1000 fps y PVM alcanzó 30,78 dB.',3,t=10.45,alto=14)
        p.nota(710,68,'Vigilar los extremos al usar α = 20',
               'En O06, entre el 1,97 % y el 4,57 % de las muestras del canal azul quedaron en niveles ≤ 1 o ≥ 254, frente al 0 % con α = 5 y 10. Es un indicio de posible recorte incluso a 1000 fps.',2,OCRE)
    p.c.showPage()


def coste(p, rows, tiempos, escenas):
    p.abrir(4,'Muestreo y recursos','El costo depende del algoritmo',
        'Con 10 s por video, la tasa alta entrega 33,33 veces más cuadros. En los AVI de salida el espacio aumentó 31,58 veces. El tiempo de cálculo también depende de si el filtro puede reutilizar ciclos y de cuánto trabajo comparten los tres valores de α.')
    totales=[sum(r[f'bytes_{fs}'] for r in rows)/1e6 for fs in (30,1000)]
    p.tabla(160,['Recurso o intervalo','30 fps','1000 fps','Factor'],
            [0,220,322,430],
            [['Tiempo entre muestras','33,33 ms','1 ms','0,03×'],
             ['Muestras por ciclo de 2 Hz','15','500','33,33×'],
             ['Muestras por ciclo de 1,2 Hz','25','833,33','33,33×'],
             ['Espacio de 36 salidas AVI',fmt(totales[0])+' MB',fmt(totales[1])+' MB',fmt(totales[1]/totales[0])+'×']],
            paso=19.4,grupos=1,tam=10)
    p.bloque(277,'MB decimales. El límite de Nyquist pasa de 15 a 500 Hz. Las dos señales y sus bandas de interés ya estaban por debajo de 15 Hz. Aquí se aprovechó la separación de 1 ms para describir cada ciclo.',2,t=10.1,alto=14)
    p.seccion(321,'Tiempo de cálculo por grupo','Segundos para α = 5, 10 y 20 juntos')
    filas=[]
    for e in escenas:
        for metodo in METODOS:
            a,b=(tiempos.get((e,metodo,str(fs))) for fs in (30,1000))
            assert (a is None) == (b is None)
            cifras=[fmt(a),fmt(b),fmt(b/a)+'×'] if a else ['s/d']*3
            filas.append([e+'    '+('Movimiento' if e in ('O01','O02') else 'Color') if metodo=='EVM' else '',metodo,*cifras])
    p.tabla(333,['Escena','Método','30 fps (s)','1000 fps (s)','Factor'],[0,124,208,313,427],filas,paso=16.6,tam=9.8)
    p.bloque(571,'s/d indica que EVM de movimiento ya estaba calculado al comenzar el registro. Los tiempos excluyen el cierre de índices y la verificación. La carga del equipo puede influir. No se midió el tiempo individual por α.',2,t=9.4,alto=13,color=GRIS)
    p.seccion(611,'Qué explica las diferencias')
    p.bloque(632,'En movimiento, Riesz conservó los estados causales de los 10 000 cuadros. EVM y PVM pudieron reutilizar un periodo de 500 cuadros tras verificar la repetición exacta. PVM mantuvo la longitud global del FIR. El factor 0,96× de O01 es una sola observación con esta optimización.',3,t=10.5,alto=14)
    p.bloque(682,'En color se reutilizaron bloques de 2500 cuadros, equivalentes a tres ciclos. Los tiempos aumentaron entre 6,83 y 9,30 veces. Cada AVI final de 1000 fps conserva sus 10 000 cuadros.',2,t=10.5,alto=14)
    p.nota(712,66,'Implicación práctica',
        'Para presupuestar el proceso con video real, mediría la serie completa sin asumir repeticiones exactas. Los factores de esta tabla corresponden al lote sintético y a sus optimizaciones.',2,OCRE)
    p.c.showPage()


def metodo(p, entradas, escenas):
    p.abrir(5,'Método y límites','Cómo separar la entrada de la salida',
        'Se compararon cuatro escenas de 400 × 400 px y 10 s a dos tasas, con tres algoritmos y tres valores de α. Las mediciones proceden de las series nativas. Los MP4 del visor sirven para examinar visualmente la sincronía y la evolución de cada señal.')
    p.seccion(168,'1    Medir la variable de cada escena')
    p.bloque(189,'Para el movimiento se localizaron los dos cruces de medio contraste en un perfil de diez líneas y se promediaron sus posiciones. En color se promedió el canal rojo o azul en los 21 × 21 píxeles centrales. La fracción de extremos usa el canal completo de cada cuadro.',3)
    p.bloque(244,'En cada serie se ajustaron una constante, un seno y un coseno a la frecuencia nominal. A es la amplitud resultante. El residuo incluye todo lo que queda fuera de ese ajuste, como armónicos, transitorios y errores de cuantización. El pico se buscó sin la componente continua.',3)
    p.seccion(314,'2    Comparar cada resultado con su propio original')
    p.caja(L,326,AN,82,CLARO,5)
    for i,(term,formula) in enumerate([
            ('Ganancia','G = A de salida / A de entrada.  ΔG (%) = 100 × (G a 1000 fps / G a 30 fps − 1).'),
            ('Ajuste','R (dB) = 20 log10 [ A / (√2 × RMS del residuo) ].'),
            ('Cambio','ΔR = R a 1000 fps − R a 30 fps.  D = ΔR de salida − ΔR de entrada.')]):
        p.texto(L+13,347+i*23,term,10.3,'B',VERDE)
        p.texto(L+89,347+i*23,formula,10.3,'N',TEX,limite=AN-96)
    p.bloque(425,'α indica el incremento solicitado. La referencia lineal 1 + α es orientativa. Un D positivo indica que la mejora en R respecto a la propia entrada fue mayor a 1000 fps. D es un contraste descriptivo.',2,t=10.2,alto=14)
    datos=[]
    for e in escenas:
        a,b=(entradas[e,fs][2] for fs in (30,1000))
        datos.append([e+'    '+{'O01':'Centro X','O02':'Centro Y','O05':'Rojo','O06':'Azul'}[e],fmt(a),fmt(b),cambio(b-a)])
    p.tabla(451,['Original','R 30 (dB)','R 1000 (dB)','ΔR entrada (dB)'],[0,152,264,383],datos,paso=17.5,grupos=1,destacado=3)
    p.bloque(560,'En O01 con α = 20, PVM aumentó R de salida en 23,66 dB. El original ya aportaba 20,06 dB de diferencia, por lo que D fue +3,60 dB. Para Riesz, el mismo cálculo dio +4,66 − 20,06 = −15,40 dB.',2,t=10.4,alto=14.2)
    p.seccion(606,'3    Delimitar lo que permiten concluir los datos')
    p.bloque(626,'La entrada de 30 fps es el MP4 de la encuesta. La de 1000 fps se sintetizó directamente en Motion JPEG con calidad 100. Las salidas usan Motion JPEG con calidad 95. Cambian el muestreo, la codificación y las amplitudes de entrada. R tampoco mide la calidad visual percibida.',3,t=10.5,alto=14.3)
    p.bloque(677,'Se igualó α, pero las ganancias medidas difieren. Para aislar el efecto de los fps, convendría repetir con idéntica codificación sin pérdidas, las mismas ecuaciones y varias fases iniciales.',2,t=10.5,alto=14.3)
    p.linea(711)
    p.texto(L,728,'FUENTES LOCALES   /   CORRIDA DE LA ENCUESTA',9,'B',VERDE)
    p.bloque(744,'Data/resultados/SinteticosFPS/ · metricas.csv, comparacion.csv, lote_20261229_003727.log y Comparativos/Contraste_por_par.csv. Los scripts y el protocolo están en Reportes/PruebasVM/SinteticosFPS/ · PROTOCOLO.md, medirFPS.m, tareaFPS.m y MONTAJES.md. Implementación local de AlgorritmoVM.',3,t=9.2,alto=12.8,color=GRIS)
    p.c.showPage()


def informe(out, entradas, rows, tiempos, escenas):
    p=Pagina(out/'Analisis_1000fps.pdf')
    resumen(p,rows)
    por_senal(p,rows,True)
    por_senal(p,rows,False)
    coste(p,rows,tiempos,escenas)
    metodo(p,entradas,escenas)
    p.c.save()
