# ¿De dónde salen las rayas y el exceso de brillo en la magnificación de video?

## Para continuar en ChatGPT

Estoy desarrollando una tesis en MATLAB sobre magnificación de movimientos y vibraciones sutiles. Comparo EVM lineal, PVM con pirámide orientable compleja y magnificación de fase con pirámide de Riesz. Quiero entender matemáticamente los artefactos que veo en los videos, especialmente las rayas y las zonas con demasiada luz. Mi hipótesis inicial es que se originan al construir las pirámides. Quiero contrastarla y poder defender la explicación en mi tesis.

**Empieza con un borde vertical que vibra horizontalmente una fracción de píxel.** Muéstrame un corte de intensidad perpendicular al borde. Explica paso a paso por qué aparecen valores positivos y negativos en una banda laplaciana, por qué se cancelan al reconstruir y qué cambia al filtrar y amplificar. Compara el resultado con un borde realmente desplazado. Después, explica qué cambia en PVM y Riesz y cómo distinguir este fenómeno de las franjas horizontales que atraviesan el cuadro.

Háblame en español, con intuición física, ecuaciones, unidades y ejemplos numéricos sencillos. Distingue siempre entre un ejemplo, una predicción teórica y una medición. Retomemos la discusión conceptual antes de proponer cambios de código. Si necesitas una observación del video, indícame qué detalle distinguiría las hipótesis.

## Punto al que llegamos

La revisión anterior fue una lectura del código MATLAB local de **AlgorritmoVM**, a 17 de diciembre de 2026. No se ejecutaron experimentos para diagnosticar estas rayas. Aún falta identificar el clip, el método, el modo, los parámetros y la forma exacta del defecto. El nuevo chat puede razonar con este documento sin acceso al repositorio. Las rutas que aparecen al final sirven para localizar los originales en mi equipo.

El objetivo de la tesis es comparar magnificación efectiva, artefactos y costo computacional en escenas controladas. Los ensayos históricos de Desarrollo/Tesis2 y la versión 2026.11-classical de Tesis3 pertenecen a etapas distintas. Para esta discusión se toma como referencia la implementación de AlgorritmoVM.

**Conclusión provisional.** Una banda con franjas claras y oscuras puede ser una representación correcta de un borde. La pregunta decisiva es en qué momento aparece una franja en la imagen reconstruida que no corresponde al movimiento esperado. Conviene separar la captura, la construcción de las bandas, su modificación, la reconstrucción y el recorte final.

## 1. Recorrido de la señal

Captura → conversión de color → descomposición espacial → filtrado temporal → ganancia por banda o cambio de fase → reconstrucción → conversión a RGB → limitación del rango y codificación.

| Ruta | Señal modificada | Detalle relevante del código |
|---|---|---|
| EVM de movimiento | Intensidad de las bandas laplacianas | En la variante Ideal se anula el incremento en las dos bandas extremas, se limita la ganancia por escala y se suma el incremento reconstruido al cuadro original. |
| PVM de movimiento, variante original | Diferencia de fase por escala y orientación | Se compara con un cuadro de referencia, se filtra en el tiempo y se rota el coeficiente complejo. Se reincorpora el residuo pasabajos. |
| Riesz de movimiento | Cambios de fase local con orientación dominante | Se acumulan diferencias entre cuadros consecutivos, se filtran, se suavizan según la amplitud y se reconstruye. Se conservan los niveles no seleccionados y el residuo pasabajos. |
| Modo Color | Luminancia Y o crominancia I/Q | En Y se busca cambiar el brillo. EVM utiliza el tercer nivel gaussiano. PVM y Riesz modifican amplitudes y residuo del canal elegido conservando la fase espacial. |

En movimiento, el filtro guiado 2D opcional actúa sobre el incremento reconstruido de luminancia. Su efecto en estas rayas está pendiente de comprobar. En PVM, GDGIF por escala es un procesamiento diferente.

## 2. Qué demuestra la pirámide laplaciana

Para un cuadro, sea $G_0$ la imagen de entrada. Al suavizar con el filtro $h$ y reducir por dos en cada eje se obtiene

$$
G_{k+1}=\downarrow_2(h*G_k).
$$

Si $U$ expande al tamaño anterior, el detalle del nivel $k$ es

$$
L_k=G_k-U(G_{k+1}).
$$

En un borde oscuro a la izquierda y claro a la derecha, la versión suavizada puede superar a la original del lado oscuro y quedar por debajo del lado claro. La resta produce una franja negativa y otra positiva. Si el borde está quieto y la iluminación es constante, un pasabanda temporal ideal que rechaza la continua elimina esa contribución estática.

Al conservar todos los detalles y el residuo, y usar el mismo operador de expansión con los mismos tamaños y bordes, se cumple

$$
L_k+U(G_{k+1})=G_k.
$$

La identidad se aplica desde el nivel más grueso hasta la imagen original. Si ahora se modifica el detalle en $\Delta L_k$, manteniendo fija la parte gruesa, queda $G_k+\Delta L_k$. Una variación exagerada del detalle ya puede verse en el cuadro final. La identidad anterior corresponde a esta construcción laplaciana. En PVM y Riesz hay que verificar las propiedades de sus propios filtros de análisis y síntesis.

**Submuestreo.** Antes de reducir por dos deben atenuarse las frecuencias que superan 0,25 ciclos por píxel de la rejilla de entrada de ese nivel, por eje. De lo contrario pueden confundirse con frecuencias menores. Puede haber aliasing en una banda y recuperarse aun así el cuadro original gracias al residuo laplaciano. Modificar las bandas por separado puede hacer visible esa contaminación. También conviene revisar el tratamiento de los márgenes y la alineación al expandir.

## 3. EVM y el límite del movimiento pequeño

Para una sección unidimensional de intensidad $f$, con desplazamiento $\delta(t)$ en píxeles y una convención de signo elegida, se tiene

$$
I(x,t)=f(x+\delta(t))
\approx f(x)+\delta(t)f'(x).
$$

Si el movimiento cae dentro de la banda temporal, el filtro tiene ganancia unitaria y la escala recibe una ganancia añadida $\alpha$, el modelo lineal predice

$$
\hat I(x,t)\approx f(x)+(1+\alpha)\delta(t)f'(x).
$$

El desplazamiento ideal sería $f(x+(1+\alpha)\delta(t))$. Su primer término omitido por esa aproximación es

$$
\frac{(1+\alpha)^2\delta(t)^2}{2}f''(x).
$$

Esto ayuda a explicar la sensibilidad a los detalles finos y a la curvatura del perfil. El término expresa una aproximación local del modelo ideal. El error exacto del video depende también de los filtros, las escalas y la señal de entrada.

Wu et al. proponen como guía para EVM lineal

$$
(1+\alpha)|\delta|\lesssim\frac{\lambda}{8},
\qquad
\alpha\lesssim\frac{\lambda}{8|\delta|}-1,
$$

donde $\lambda$ es la longitud de onda espacial en píxeles y $|\delta|$ es la amplitud del desplazamiento en la misma rejilla. En un ejemplo con $|\delta|=0,2$ píxeles, los límites orientativos son 4, 9, 19 y 39 para $\lambda$ de 8, 16, 32 y 64 píxeles. Una misma ganancia puede resultar excesiva para los detalles finos. El código estima una ganancia por escala a partir de una longitud de onda de corte. Esa estimación no mide el movimiento real de cada píxel.

## 4. Luz excesiva, saturación y bandas de captura

Una aproximación útil para variaciones aditivas de iluminación $\ell$ y ruido $n$ es

$$
I(x,t)=f(x+\delta(t))+\ell(x,t)+n(x,t).
$$

Si una fluctuación de luz o ruido sobrevive a la selección espacial y temporal, EVM puede amplificarla junto al movimiento. Eliminar el incremento del residuo grueso reduce la contribución de cambios uniformes. Las sombras y los reflejos locales pueden seguir presentes.

**Ejemplo ilustrativo.** Una componente normalizada de 0,85 y un cambio filtrado de 0,03 con ganancia añadida 10 dan $0,85+10(0,03)=1,15$. El recorte $C_{\rm salida}=\min(1,\max(0,C))$ la deja en 1. Varias intensidades diferentes se vuelven indistinguibles. En RGB, el recorte de un solo canal también puede modificar el tono. Un aumento del brillo medio puede ocurrir sin saturación.

**Rayas que cruzan el fondo.** Si una cámara expone las filas en instantes distintos y la luz fluctúa, la fila $y$ puede registrar una iluminación proporcional a $\ell(t+y\tau)$, donde $\tau$ es el retardo entre filas. Esta es una hipótesis para bandas horizontales que atraviesan varios objetos. Conviene revisar el original, el tiempo de exposición y la frecuencia de captura. Los fps de reproducción pueden ser distintos. Si las franjas ya están en la entrada, el procesamiento aún podría aumentar su contraste.

## 5. Por qué fallan los métodos de fase

**PVM.** Para un coeficiente $C=a+ib=Ae^{i\phi}$, la ruta base aplica una rotación de fase que, de forma simplificada, es $\hat C=C e^{i\alpha B\{\Delta\phi\}}$, con $B$ el pasabanda temporal. La sensibilidad de la fase a las perturbaciones viene dada por

$$
d\phi=\frac{a\,db-b\,da}{a^2+b^2}.
$$

Cuando $A$ es pequeño, el ruido puede producir grandes variaciones angulares. El suavizado ponderado por amplitud ayuda a reducirlas. El efecto visible final también depende de la amplitud del coeficiente y de cómo se suman las bandas.

La diferencia angular se lleva al intervalo $[-\pi,\pi)$. Por ejemplo, pasar de 179° a −179° corresponde al cambio corto de +2°. Si el movimiento real admite varias vueltas posibles, esa operación por sí sola no permite determinar cuál ocurrió. Una corrección excesiva puede desalinear las contribuciones de las escalas y producir dobles contornos u ondulaciones.

**Riesz.** Para una banda real $s$ y sus componentes de Riesz $R_x,R_y$,

$$
A=\sqrt{s^2+R_x^2+R_y^2},\qquad
\theta=\operatorname{atan2}(R_y,R_x),\qquad
\phi=\operatorname{atan2}(\sqrt{R_x^2+R_y^2},s).
$$

La orientación es sensible al ruido si $R_x$ y $R_y$ son muy pequeños. En cruces y esquinas, una sola orientación dominante puede describir mal la estructura. La implementación usa diferencias de fase en dos componentes, acumulación temporal y suavizado ponderado. El criterio $\lambda/8$ de EVM no debe trasladarse automáticamente a estos métodos.

## 6. Cómo distinguir las causas

| Observación | Primera comprobación propuesta |
|---|---|
| Franja clara y oscura que sigue al objeto | Comparar perfiles perpendiculares al borde en el original, la reconstrucción y la salida antes del recorte. |
| Rayas periódicas o cuadrícula | Examinar los niveles reducidos y expandidos y comprobar si el patrón cambia con la escala. |
| Bandas horizontales sobre toda la escena | Revisar el promedio de intensidad de cada fila a lo largo del tiempo en el original y la salida. |
| Blanco uniforme con pérdida de textura | Medir los valores RGB antes del recorte y comparar con las zonas ya saturadas de la entrada. |
| Fondo que parece vibrar | Contrastar la amplitud local, el ruido, la iluminación y la estabilidad de fase en una región fija. |
| Destellos al inicio o al final | Examinar transitorios, inicialización y tratamiento de extremos del filtro temporal. |
| Defecto visible solo en la copia reproducida | Comparar el cuadro previo a codificar con el decodificado a igual resolución. |

## 7. Protocolo propuesto, pendiente de ejecución

1. Fijar el original, un fotograma y una región de interés común. Documentar resolución, frecuencia de captura, fps de reproducción, banda en Hz, filtro temporal, modo, ganancia, niveles, orientaciones y complementos.
2. Reconstruir todas las bandas y residuos sin modificar. Medir el error en coma flotante antes de convertir el color o codificar.
3. Comparar con la reconstrucción habitual de cada ruta sin añadir movimiento. En EVM, poner $\alpha=0$ puede limitarse a sumar un incremento nulo al original. En PVM, la ruta examinada recorre los niveles interiores y reincorpora el pasabajos. Por eso este control y el anterior responden preguntas distintas.
4. Inspeccionar el incremento filtrado antes de multiplicarlo. Aislar una escala u orientación a la vez y observar cuándo aparece el defecto. Probar ganancias crecientes manteniendo lo demás fijo.
5. Comparar el cuadro previo al recorte, el limitado a rango y el decodificado. Evaluar por separado el filtro guiado activado y desactivado.
6. Para comparar familias, igualar en lo posible la ganancia observada del movimiento objetivo. Usar una señal con signo en una región común y una referencia ideal cuando exista. El mismo $\alpha$ nominal puede dar desplazamientos diferentes.

Para $N$ muestras comparables, el error de reconstrucción y el porcentaje fuera de rango pueden resumirse con

$$
\mathrm{RMSE}_{\rm pyr}=\sqrt{\frac{1}{N}\sum_i(I_i-\hat I_i)^2},
\qquad
P_{\rm fuera}=\frac{100}{N}\sum_i\mathbf 1[C_i<0\ \lor\ C_i>1].
$$

Declarar si se cuentan muestras de Y o componentes RGB y medir $C_i$ antes de limitar. Estas métricas deben acompañarse de los perfiles de borde. Una raya localizada puede tener poco efecto en el promedio del cuadro.

## 8. Referencias para retomar la discusión

- [Wu et al., 2012. Eulerian Video Magnification for Revealing Subtle Changes in the World](https://people.csail.mit.edu/mrub/papers/vidmag.pdf#page=4). Ecuación 14 y figuras 4 y 5 sobre el límite de EVM.
- [Wadhwa et al., 2013. Phase-Based Video Motion Processing](https://people.csail.mit.edu/nwadhwa/phase-video/). Fase local, ruido, ganancia y comparación visual con EVM lineal.
- [Wadhwa et al., 2014. Riesz Pyramids for Fast Phase-Based Video Magnification](https://people.csail.mit.edu/nwadhwa/riesz-pyramid/). Representación y orientación dominante.
- [Sony. Parpadeo y bandas horizontales en cámara](https://www.sony.com/electronics/support/camcorders-and-video-cameras-tape-camcorders/dcr-ip1e/articles/00122281). Iluminación variable durante la exposición.

### Mapa de la implementación local

Rutas relativas a AlgorritmoVM. Las líneas corresponden a la revisión estática y pueden cambiar.

| Archivo | Qué buscar |
|---|---|
| EVM/matlabPyrTools/buildLpyr.m y reconLpyr.m | Reducción, expansión, resta del detalle y suma recursiva. |
| EVM/amplify_spatial_lpyr_temporal_ideal.m | Líneas 57–102, filtro y ganancia por escala. Líneas 118–133, incremento, suma y recorte RGB. |
| PVM/phaseAmplify.m | Líneas 126–177, fase de referencia, diferencia angular, filtro y rotación. Líneas 201–228, residuo y salida. |
| Riesz/rieszProcessFrame.m y rieszMagnifyVideo.m | Diferencias de fase, acumulación, filtrado, reconstrucción y recorte. |
| interfaz_y_evaluacion/magnificarColorPiramide.m | Selección de Y o I/Q en modo Color. |

**Pregunta pendiente para la tesis.** ¿Qué observación permitiría atribuir las rayas a la construcción de la pirámide, a la modificación de una banda o al recorte de salida, y qué resultado descartaría cada explicación?
