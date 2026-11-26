from pathlib import Path
import re

root = Path(__file__).resolve().parents[3]
p = root / 'TT_Overleaft/sections/02_Capitulo2_MarcoTeorico.tex'
s = p.read_text(encoding='utf-8-sig')

def replace(old, new):
    global s
    if old not in s:
        raise ValueError('No se encontró: '+old[:100])
    s = s.replace(old, new)

replace('sin comprometer su funcionamiento normal debido a que la medición de vibraciones proporciona', 'mediante la medición de')
replace('información valiosa sobre parámetros como el desplazamiento', 'parámetros como el desplazamiento')
replace('visión artificial e inteligencia artificial', 'visión por computador y aprendizaje profundo')
replace('mediante visión artificial', 'mediante visión por computador')
replace('correlación digital de imágenes (*Digital Image Correlation*, DIC)', r'\gls{DIC}')
replace('información suficiente para estimar el movimiento de los objetos observados', 'información que permite estimar el movimiento bajo hipótesis de iluminación, textura y correspondencia temporal')
replace('debe utilizarse interpolación para calcular los valores de intensidad. Asimismo, cuando una región previamente oculta se vuelve visible, pueden aparecer espacios sin información que deben reconstruirse mediante técnicas de completado de imágenes.', r'debe utilizarse interpolación para calcular los valores de intensidad; asimismo, las regiones que quedan expuestas por la deformación pueden requerir completado de imágenes, puesto que la transformación no genera la información visual ausente \cite{liu2005motion}.')
replace('la banda de paso puede establecerse alrededor de una frecuencia de resonancia conocida.', r'la banda de paso puede establecerse alrededor de una frecuencia de resonancia conocida; de forma análoga, para movimientos respiratorios o variaciones asociadas al pulso pueden utilizarse intervalos esperados de frecuencia, siempre que sean compatibles con la población observada, el fenómeno registrado y la frecuencia de captura \cite{smieja2021motion,mattioli2023breathing,wu2012eulerian}.')
replace('Para describir matemáticamente este principio, considérese una señal espacial unidimensional $f(x)$', 'Para describir matemáticamente este principio, considérese primero una señal espacial unidimensional $f(x)$, donde $x$ es una coordenada escalar y no el vector bidimensional de la imagen,')
replace('finalmente se reconstruye el video.', r'finalmente se reconstruye el video amplificado \cite{wu2012eulerian}.')
replace(r'C\lambda_s,', r'\frac{\lambda_s}{8},')
replace('donde $C$ es una constante asociada con el límite de linealidad. Cuando esta condición no se cumple, los términos de orden superior dejan de ser despreciables y pueden aparecer halos, duplicación de bordes, saturación y desenfoque', 'donde desplazamiento y longitud de onda deben expresarse en la misma malla espacial; el criterio de $1/8$ procede del análisis sinusoidal de Wu et al. y constituye una guía de validez aproximada, no una garantía para cualquier textura. Cuando esta condición no se cumple pueden aparecer halos, duplicación de bordes y desenfoque')
anchor='La selección del filtro temporal depende de las características del fenómeno estudiado.'
gain=r'''Para seleccionar las ganancias, Wu et al. proponen una amplitud solicitada $\alpha_{\mathrm{req}}$ y una longitud de onda de corte $\lambda_c$; las bandas más finas se suprimen o reciben una ganancia atenuada. Una regla conservadora, deducida de la desigualdad anterior para una cota $d_{\max}>0$ del desplazamiento, es
\begin{equation}
 \alpha_s=\begin{cases}
 \min\!\left(\alpha_{\mathrm{req}},\eta\dfrac{\lambda_s}{8d_{\max}}-1\right),
 & d_{\max}<\eta\lambda_s/8,\\
 0, & \text{en otro caso},
 \end{cases}\qquad 0<\eta<1.
 \label{eq:ganancia_por_escala}
\end{equation}
Esta expresión es una elección derivada con margen de seguridad; cuando la segunda condición se aplica, la banda conserva su señal original sin añadir magnificación. El corte puede relacionarse con $\lambda_c=8(1+\alpha_{\mathrm{req}})d_{\max}/\eta$, mientras que el residuo pasa bajos se trata por separado, dado que no posee una longitud de onda central de detalle \cite{wu2012eulerian}.

'''
replace(anchor,gain+anchor)
replace('una banda más amplia.', r'una banda más amplia, considerando que también admitirá perturbaciones adicionales dentro de ese intervalo \cite{wu2012eulerian,smieja2021motion}.')
replace(r'B_s(\mathbf{x},\omega)',r'B_s(\mathbf{x},\Omega)')
replace(r'H(\omega)L_s(\mathbf{x},\omega)',r'H(\Omega)L_s(\mathbf{x},\Omega)')
replace('donde $H(\omega)$ es la respuesta en frecuencia del filtro.', r'donde $H(\Omega)$ es la respuesta en frecuencia temporal del filtro y $\Omega$ se mide en radianes por cuadro; si $f_s$ es la frecuencia de captura en cuadros por segundo, la frecuencia temporal en hercios satisface $\Omega=2\pi f/f_s$.')
replace(r'_{\omega,\theta}',r'_{s,\theta}')
replace(r'$\omega$ identifica la escala y $\theta$ la orientación.', r'$s$ identifica la escala y $\theta$ la orientación; cada banda posee una frecuencia espacial central $\omega_{c,s}$ en radianes por píxel de su nivel, mientras que la frecuencia temporal $f$ describe oscilaciones por segundo. La fase es una posición angular dentro del ciclo espacial y no debe confundirse con ninguna de estas frecuencias.')
replace('las traslaciones locales de las estructuras visuales.', r'las traslaciones locales de las estructuras visuales \cite{wadhwa2013phase}.')
replace('los objetos permanecen aproximadamente estables.', r'los objetos permanecen aproximadamente estables \cite{wu2012eulerian,wadhwa2013phase}.')
needle='El enfoque lagrangiano puede manejar desplazamientos mayores siempre que las correspondencias entre cuadros sean estimadas correctamente.'
splines=r'''La expansión de Taylor describe una aproximación espacial local del desplazamiento, por lo que debe distinguirse de otras bases utilizadas para el filtrado o la interpolación; por ejemplo, los núcleos spline también se emplean en el análisis tiempo--frecuencia de señales no estacionarias para seleccionar componentes del movimiento, sin constituir por ello una sustitución de la expansión espacial de Taylor. En consecuencia, utilizar una base spline o un filtro de Chebyshev no elimina automáticamente el límite geométrico de un método de magnificación; su función debe especificarse dentro de la cadena de procesamiento \cite{cai2022bayesian}.

'''
replace(needle,splines+needle)
replace('la robustez del algoritmo de seguimiento.', r'la robustez del algoritmo de seguimiento; entre las formulaciones clásicas se encuentran el registro local de Lucas--Kanade y el flujo regularizado de Horn--Schunck \cite{lucas1981registration,horn1981flow}.')
anchor='La sensibilidad al ruido también se manifiesta de manera diferente.'
replace(anchor,r'''Estas dificultades también aparecen en movimientos tridimensionales, dado que una rotación o una variación de profundidad puede modificar simultáneamente la proyección, la escala aparente y las superficies visibles; por ello, seguir un punto en la imagen describe inicialmente su trayectoria proyectada y requiere información geométrica adicional para recuperar un desplazamiento tridimensional \cite{hartley2004multiple}.

'''+anchor)
replace('Esta combinación incrementa', 'Esta combinación incrementa') if 'Esta combinación incrementa' in s else None
old='También se han desarrollado métodos híbridos que combinan ambas perspectivas.'
start=s.index(old); end=s.index('\n',start)
s=s[:start]+r'''También se han desarrollado métodos híbridos que combinan ambas perspectivas mediante alineación temporal y magnificación de las variaciones residuales; por ejemplo, una región puede registrarse para compensar su movimiento dominante y procesarse posteriormente con una representación euleriana. Esta estrategia exige tratar los límites de la región, las oclusiones y los errores de registro, dado que cualquier variación residual ajena al fenómeno de interés también puede amplificarse \cite{elgharib2015video}.'''+s[end:]
replace('con un núcleo Gaussiano:',r'con un núcleo gaussiano o \textit{kernel}, entendido como la función de ponderación aplicada a la vecindad de cada posición:')
anchor=r'\subsubsection{Continuidad temporal y síntesis}'
replace(anchor,r'''\subsubsection{Elección de núcleos para derivadas y cuadratura}

El filtro de tres coeficientes ofrece eficiencia, aunque no constituye una aproximación óptima de la derivada en todo el espectro; para estimar gradientes pueden utilizarse derivadas de gaussianas, diferencias de mayor soporte o filtros separables diseñados para reducir el error angular. Farid y Simoncelli formulan este último diseño imponiendo coherencia entre el suavizado y la diferenciación, de manera que la elección debe valorar precisión, ruido, isotropía y costo de cálculo \cite{farid2004differentiation}.

Por ejemplo, una diferencia central de cinco muestras para el operador de derivación puede escribirse, bajo la convención de convolución y con índices $-2,\ldots,2$, como
\begin{equation}
 d_5=\frac{1}{12}\begin{bmatrix}-1&8&0&-8&1\end{bmatrix}.
 \label{eq:derivada_cinco_muestras}
\end{equation}
Su mayor orden de aproximación a bajas frecuencias no la convierte en un sustituto directo de la transformada de Riesz: esta última incorpora normalización radial y busca cuadratura sobre una subbanda. Por consiguiente, el núcleo apropiado depende de si se estima una derivada o se aproxima una respuesta de fase \cite{farid2004differentiation,wadhwa2014riesz}.

'''+anchor)

# Respaldar los pasajes señalados sin insertar referencias dentro de ecuaciones.
for ending, keys in [
 ('o ligeras variaciones de iluminación entre cuadros consecutivos.', 'wu2012eulerian,smieja2021motion'),
 ('sin necesidad de emplear instrumentación invasiva.', 'wu2012eulerian,mattioli2023breathing'),
 ('modos de vibración.', 'cheng2025vision'),
 ('los algoritmos de magnificación de movimiento.', 'sutton2009correlation,fleet2006flow'),
 ('continuidad espacial y temporal para determinar el campo de movimiento.', 'horn1981flow'),
 ('se producen deformaciones visibles, duplicación de contornos, discontinuidades o distorsiones en los objetos.', 'liu2005motion'),
 ('generar artefactos significativos.', 'elgharib2015video,wu2012eulerian'),
 ('especialmente cuando se incumplen las condiciones de linealidad.', 'wu2012eulerian'),
 ]:
    if ending in s:
        s=s.replace(ending,ending[:-1]+r' \cite{'+keys+'}.')

# Convención geométrica uniforme: una traslación positiva usa f(x-delta).
replace(r'I(x,t)=f(x+\delta(t))',r'I(x,t)=f(x-\delta(t))')
replace(r'I(x,t)\approx f(x)+\delta(t)',r'I(x,t)\approx f(x)-\delta(t)')
replace('B(x,t)\\approx\n\\delta(t)', 'B(x,t)\\approx\n-\\delta(t)')
replace('f(x)\n+\n(1+\\alpha)\n\\delta(t)', 'f(x)\n-\n(1+\\alpha)\n\\delta(t)')
replace(r'|\delta(t)| \ll 1,',r'\omega_s|\delta(t)| \ll 1,')
replace('lo cual permite aproximar la función mediante una expansión', r'donde $\omega_s$ es la frecuencia espacial de la estructura analizada y $\delta(t)$ se expresa en la misma malla; esta condición permite aproximar la función mediante una expansión')

# Se mantienen los asteriscos matemáticos de convolución y adjuntos.
assert '**' not in s and '*Digital' not in s
p.write_text(s,encoding='utf-8-sig')

bib=root/'TT_Overleaft/Bibliografia.bib'
b=bib.read_text(encoding='utf-8-sig')
entries=r'''

@book{hartley2004multiple,
 author = {Hartley, Richard and Zisserman, Andrew},
 title = {Multiple View Geometry in Computer Vision},
 edition = {2},
 publisher = {Cambridge University Press},
 year = {2004},
 isbn = {9780521540513},
 url = {https://www.robots.ox.ac.uk/~vgg/hzbook/}
}

@article{farid2004differentiation,
 author = {Farid, Hany and Simoncelli, Eero P.},
 title = {Differentiation of Discrete Multidimensional Signals},
 journal = {IEEE Transactions on Image Processing},
 volume = {13},
 number = {4},
 pages = {496--508},
 year = {2004},
 doi = {10.1109/TIP.2004.823819},
 url = {https://www.cns.nyu.edu/pub/lcv/farid03-reprint.pdf}
}
'''
for key in ['hartley2004multiple','farid2004differentiation']:
    assert '{'+key+',' not in b
b=b.replace('author    = {Cai, E. and Li, D. and Lin, J. and Li, H.}', 'author    = {Cai, Enjian and Li, Dongsheng and Lin, Jianyuan and Li, Hongnan}')
bib.write_text(b+entries,encoding='utf-8-sig')
print('Correcciones de texto y dos referencias nuevas guardadas.')
