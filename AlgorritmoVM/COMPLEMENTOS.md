# Complementos de magnificación y dependencias numéricas

Guía de la versión de trabajo del 21 de diciembre de 2026. Las claves remiten a [Bibliografia.bib](../TT_Overleaft/Bibliografia.bib). El [índice de artículos](../Referencias/README.md#02--complementos) enlaza los PDF disponibles y sus fuentes. Las opciones de la [interfaz](interfaz_y_evaluacion/gui_magnification.m) se distinguen de las candidatas futuras.

**Elección según la señal.** Para suavizar el cambio amplificado sin mezclar zonas separadas por bordes, las tres familias disponen de Guided Filter 2D. Para atenuar cambios temporales grandes se puede estudiar BVMF. Jerk-Aware se centra en aceleraciones y Handheld en movimientos de cámara. GDGIF procesa el detalle de cada escala de PVM y usa el peso de borde de Yang y Jiang.

## Preprocesamiento de ruido ISO

La casilla **Reducir ruido ISO** se abre desactivada. Al marcarla, la primera opción es **Video · Jin (2025)**.

### Video con ruido de cámara

En [Jin et al., CVPR 2025, §3.2](https://openaccess.thecvf.com/content/CVPR2025/papers/Jin_Classic_Video_Denoising_in_a_Machine_Learning_World_Robust_Fast_CVPR_2025_paper.pdf#page=4) se describe el procesamiento de cinco cuadros del método RFCVD. La tabla 2 presenta resultados en video CRVD convertido a sRGB para ISO 1600, 3200, 6400, 12 800 y 25 600. Para distinguir las capturas en exteriores de las escenas controladas, [Dewil et al., WACV 2021, figura 7](https://openaccess.thecvf.com/content/WACV2021/papers/Dewil_Self-Supervised_Training_for_Blind_Multi-Frame_Video_Denoising_WACV_2021_paper.pdf#page=8) muestran una secuencia exterior real de CRVD a ISO 12 800. Las métricas de la tabla 3 de Dewil corresponden a ruido simulado. Las claves son `jin2025classic` y `dewil2021self`.

El [filtro MATLAB](interfaz_y_evaluacion/vmmVideoISO.m) adapta la etapa de procesamiento de Jin. La implementación local prescinde de las redes entrenadas de RFCVD. Las decisiones de implementación se detallan a continuación.

| Etapa | Procedimiento del artículo | Implementación de AlgorritmoVM |
| --- | --- | --- |
| Perfil de ruido | Una red analiza un cuadro de referencia y otra produce mapas espaciales | En el primer cuadro se calcula la desviación absoluta mediana del detalle diagonal 2 × 2 de norma unitaria por canal Y, Cb y Cr. Se divide por 0,67449 y se limita σ al intervalo [1, 25] en niveles de 8 bits. Se reutilizan tres valores globales durante el clip. |
| Alineación | SpyNet a un cuarto de resolución con dos vecinos a cada lado | Flujo óptico Farnebäck sobre Y a escala 1/4, con un mínimo de 16 píxeles por dimensión. Se remuestrea cada vecino con interpolación bilineal hacia el cuadro central. Fuera del campo se usa el centro. |
| Fusión temporal | Wiener en bloques de 8 × 8 separando luminosidad y crominancia | Por canal y frecuencia, para cada vecino se calcula D = FFT2(ventana × (vecino − centro)). Se suma al centro la transformada inversa de D × 64σ²/(abs(D)² + 64σ²), dividida por el número de cuadros admitidos, incluido el central. Se usa la ventana de coseno desplazado con salto de 4 píxeles de [Hasinoff et al., ecs. 6–7](https://people.csail.mit.edu/hasinoff/pubs/HasinoffEtAl16-hdrplus.pdf#page=6), citado por Jin. El factor 64 resulta de 8² × 2 × 8 / 16. |
| Filtrado espacial | Pirámide laplaciana bilateral de tres niveles con mapas aprendidos | Dos bandas de detalle y un residuo, con reducción y expansión bilineales. Se aplica un bilateral de 3 × 3 en cada nivel, con σ espacial de 1 píxel y σ de rango de 1,5σ/(√N × 2^l), donde N incluye el centro y l va de 0 a 2. |

El [lector](interfaz_y_evaluacion/vmmPreprocesarISO.m) mantiene hasta cinco originales en una ventana móvil. Los extremos usan solo cuadros disponibles. Se interrumpe la búsqueda en una dirección si el error absoluto medio de un canal alineado supera el mayor entre 24 niveles y 4σ. Esta regla local intenta evitar mezclar escenas y puede descartar cambios rápidos de iluminación. El método utiliza Image Processing Toolbox y Computer Vision Toolbox. El registro identifica la adaptación como `Jin2025-adapted` e incluye DOI, parámetros y estimaciones del primer cuadro.

Se debe verificar la conservación de las variaciones de interés antes de usar el perfil en una medición. La correlación del ruido en videos comprimidos, una primera imagen poco representativa y el suavizado temporal pueden afectar el resultado. Los indicadores publicados de RFCVD no se transfieren a esta adaptación.

### Perfil individual de fotografía

**Foto · Rabie (2004)** conserva el tratamiento por cuadro. El [artículo de Tamer Rabie](https://doi.org/10.1117/1.1668279), clave `rabie2004adaptive`, estudia fotografías con ruido de sensor. El [texto del autor](https://www.cs.toronto.edu/~tamer/papers/Rabie_JEI_13%282%29_264_277_April_04.pdf#page=5) desarrolla el filtro híbrido de media y mediana ponderada en el centro (HM-ACWMF) en las secciones 5.1 y 5.2. Las figuras 8 y 9 de la sección 5.3 muestran el caso de una Kodak DCS720x a ISO 6400, con una toma de referencia a ISO 400.

El [operador en MATLAB](interfaz_y_evaluacion/vmmRabieISO.m) usa el perfil de ese ejemplo. Los valores de la primera columna numérica son varianzas por canal en unidades de Lab al cuadrado. No representan niveles RGB8 ni valores ISO.

| Canal CIELAB | Varianza de ruido ν² | Ventana máxima | ζ |
| --- | ---: | ---: | ---: |
| L* | 21,4 | 5 × 5 | 1 |
| a* | 30,4 | 13 × 13 | 4 |
| b* | 71,3 | 13 × 13 | 4 |

1. Para cada píxel se mide la varianza local observada v en la ventana máxima. Si v − ν² supera ζν², la ventana vuelve a su tamaño mínimo y crece hacia la derecha, izquierda, arriba y abajo. Se acepta cada ampliación mientras su varianza sea inferior a la inicial.
2. Según las ecuaciones 5–7, se toma s² = max(0, v − ν²) en la ventana elegida y α = √(s²/(s² + ν²)). Aquí α es un peso local del preprocesamiento, independiente de la ganancia de magnificación.
3. Siguiendo las ecuaciones 9 y 10, si α ≤ 0,8 se usa la media local H. En caso contrario H es la mediana con peso central 1 + α(N − 1) para N píxeles. La salida es αx + (1 − α)H, donde x es el valor observado.

**Adaptación local.** El [preprocesador](interfaz_y_evaluacion/vmmPreprocesarISO.m) aplica el filtro a cada cuadro RGB8 antes de la magnificación. Se asume sRGB con blanco D65. Se usa una ventana mínima de 3 × 3, borde replicado, varianza poblacional y mediana con pesos reales. La implementación calcula los momentos por sumas acumuladas y procesa bloques espaciales con margen. Usa `rgb2lab` y `lab2rgb` de Image Processing Toolbox. El perfil conserva las varianzas del ejemplo para toda la secuencia. No se estima la sensibilidad de captura ni se aplica la corrección de píxeles atascados de larga exposición.

La [prueba por ventanas](../Reportes/PruebasVM/Interfaz/testRabieISO.m) contrasta las operaciones con un cálculo escalar independiente. La aplicación a video es una adaptación del proyecto. Falta evaluar en la cámara utilizada cuánto ruido se reduce y cuánto cambia la señal de interés.

## Dónde se aplicó cada filtro en la literatura

Entre los seis candidatos nuevos, tres cuentan con un antecedente directo para el operador considerado. La etapa de aplicación determina qué señal se modifica. Por ejemplo, filtrar un cuadro completo puede alterar también la textura original. Filtrar solo el incremento deja intacto el cuadro cuando ese incremento es cero y el operador conserva el cero.

| Candidato | Evidencia en magnificación | Qué tendría que calcular el programa |
| --- | --- | --- |
| Wiener 2D | [Valente et al., 2022](https://doi.org/10.1016/j.measurement.2021.110508), [§3.2, ecs. 8–10](https://par.nsf.gov/servlets/purl/10348110#page=4), `valente2022quantification`. Filtran imágenes **después de magnificar movimiento por fase** para reducir contornos fantasma antes de medir el desplazamiento. El §3.3 estudia por separado la reducción de ruido por variación total. | Calcular la media y la varianza por ventana, estimar el ruido con la media de las varianzas y ajustar la desviación del píxel respecto de su media local. |
| Reducción de ruido por wavelets | [Shahadi et al., 2020](https://doi.org/10.11591/ijece.v10i5.pp4701-4711), [§3, p. 4705 y fig. 5](https://ijece.iaescore.com/index.php/IJECE/article/viewFile/20617/14181#page=5), `shahadi2020denoising`. En EVM lineal y magnificación de fase combinan la señal amplificada y la original, atenúan el ruido y **después reconstruyen la pirámide**. [Shahadi et al., 2023](https://doi.org/10.12785/ijcds/130133), `shahadi2023performance`, añaden remuestreo Lanczos. | En el trabajo de 2020 se usa Daubechies de tipo 4, cinco niveles, umbral suave sobre detalles y transformada inversa. Para trasladarlo a otra pirámide deben especificarse las bandas, el dominio real o complejo, los bordes y el umbral. |
| Laplaciano local rápido | [Verma y Raman, 2018](https://doi.org/10.1007/978-981-10-7898-9_10), [resumen de los autores](https://www.researchgate.net/publication/318055014_Edge-Aware_Spatial_Filtering_Based_Motion_Magnification), `verma2018edge`. Aplican el filtro espacial **antes de la magnificación euleriana**. El resumen acredita la secuencia de operaciones. No se verificaron todos los parámetros del capítulo. | Remapear intensidades según el contraste local, construir pirámides para valores de referencia y combinar coeficientes por interpolación. [Aubry et al., 2014](https://doi.org/10.1145/2629645) describen el algoritmo rápido. La pirámide laplaciana ordinaria de EVM carece de este remapeo. |
| Bilateral espacial convencional | Hay variantes afines. [Kooij y van Gemert, 2016](https://doi.org/10.1007/978-3-319-46484-8_28), `kooij2016depth`, usan profundidad RGB+D. [Yang y Jiang, 2024](https://doi.org/10.1016/j.bspc.2024.106575), `yang2024vessels`, describen en su resumen un bilateral **temporal** tras magnificar pulsaciones por fase. Ninguna de estas fuentes acredita el bilateral 2D de intensidad aplicado al incremento de las tres familias. | Para una adaptación 2D se multiplicarían los pesos de distancia y semejanza de intensidad y se normalizaría su suma. Se debe identificar la guía que determina la semejanza. |
| Medias no locales | [Buades, Coll y Morel, 2011](https://doi.org/10.5201/ipol.2011.bcm_nlm) fundamentan el filtrado de imágenes. En esta revisión no se verificó una aplicación directa a EVM, PVM o Riesz. | Comparar parches, ponderar los valores centrales y normalizar la suma dentro del área de búsqueda. |
| Difusión anisotrópica | [Perona y Malik, 1990](https://doi.org/10.1109/34.56205) fundamentan el operador. No se verificó su empleo directo en estas tres familias. La [anisotropía fraccional de Takeda et al., 2019](https://openaccess.thecvf.com/content_CVPR_2019/papers/Takeda_Video_Magnification_in_the_Wild_Using_Fractional_Anisotropy_in_Temporal_CVPR_2019_paper.pdf), `takeda2019wild`, caracteriza la distribución temporal de la señal. | Calcular diferencias entre vecinos, conductancia dependiente del gradiente y actualización iterativa con un paso estable. |

La búsqueda se centró en publicaciones que describen el uso efectivo del operador en el procesamiento de video. Se excluyeron menciones en bibliografías, listados de posibles filtros y ejemplos genéricos de software. Una búsqueda sin coincidencias verificadas deja la cuestión abierta. Ninguna de estas fuentes establece una mejora general para las tres familias o para los paneles solares del proyecto.

### Dos detalles que cambian la interpretación

- **Wiener.** La ecuación (10) de Valente usa el factor `(s² − ν²)/s²`, con varianza local `s²` y ruido estimado `ν²`. Los [tres niveles de Wiener](interfaz_y_evaluacion/vmmDenoiseISO.m) conservan la adaptación anterior a la entrada del procesador. Calculan la media y la varianza poblacional con `conv2` en ventanas de 3 × 3 por canal RGB8 con borde replicado. Se fija ν en 3, 6 o 10 niveles según la selección y se devuelve la media si s² ≤ ν². En los demás casos se añade a la media la desviación del píxel ponderada por dicho factor. La etapa y la elección manual de ν difieren del protocolo publicado.
- **Wavelets.** El umbral suave transforma cada detalle real `d` en `sign(d) · max(|d| − λ, 0)`. El [PDF de la revista de 2023](../Referencias/02_Complementos/2023_Shahadi_Wavelets_Lanczos.pdf) confirma cuatro autores y páginas 399–414. Los metadatos de Crossref consultados enumeraban tres autores y páginas 1–15.

## Los cinco complementos presentes en la interfaz

En movimiento, la **fase** sigue el desplazamiento local de un patrón y el **incremento** es la diferencia que el algoritmo añade al cuadro. En color, Y representa luminancia e I/Q representan crominancia. Los controles de cada variante están en la [interfaz de procesamiento](interfaz_y_evaluacion/gui_magnification.m). Los [artículos originales](../Referencias/README.md#02--complementos) están indexados por método.

| Complemento | Fundamento y aplicación en la versión local | Dependencia o diferencia relevante |
| --- | --- | --- |
| Guided Filter 2D | [He, Sun y Tang, 2010 y 2013](https://people.csail.mit.edu/kaiming/eccv10/) describen un modelo lineal local. En [EVM](EVM/private/vmmGuidedFilter2D.m), [PVM](PVM/metodos/common/vmmGuidedFilter2D.m) y [Riesz](Riesz/private/vmmGuidedFilter2D.m), la guía es el canal original y la entrada es su incremento. En movimiento se guía Y. En [color](interfaz_y_evaluacion/magnificarColorPiramide.m) se guía cada canal elegido. | El ajuste usa medias por sumas acumuladas, covarianza y varianza regularizada. Se controlan radio y ε en unidades del canal al cuadrado. La elección de guiar el incremento es una adaptación local. He et al. publican el filtro de imagen. |
| GDGIF por filas | [Yang y Jiang, §2.2](https://doi.org/10.1016/j.ymssp.2024.111429). En [PVM](PVM/phaseAmplify.m) se suman orientaciones de una escala tras amplificar la fase. El detalle real de esa escala sirve de guía y de entrada para atenuar franjas y contornos dobles antes de la síntesis final. | [vmmRowGdgif](PVM/metodos/common/vmmRowGdgif.m) calcula las medias por fila con `conv2` e índices replicados en los extremos. Las [ecs. (8), (10) y (11), p. 4](../Referencias/02_Complementos/2024_Yang_Jiang_GDGIF.pdf#page=4) definen Γ y la penalización μ/Γ. En el autoguiado se usa la varianza en lugar de la covarianza entre señales distintas. El radio predeterminado 8 da 17 muestras. La ventana impar, la réplica del borde y la estabilización son adaptaciones locales. |
| BVMF | [Takeda et al., 2022, §4](https://openaccess.thecvf.com/content/CVPR2022/papers/Takeda_Bilateral_Video_Magnification_Filter_CVPR_2022_paper.pdf#page=4). El Laplaciano de Gaussiana temporal selecciona la frecuencia y un peso gaussiano atenúa las desviaciones grandes. En [PVM](PVM/metodos/bilateral_magnification/bilateralVideoMagnification.m) se convierte el umbral de píxeles a fase por subbanda. En [EVM de color](EVM/evmIncrementoColor.m) se expresa como cambio de Y normalizada. | El peso vale ½ en el umbral. Es un peso gradual. PVM calcula los pesos y la suma temporal localmente. La rama Y usa `imfilter` para la convolución temporal. |
| Jerk-Aware | [Takeda et al., 2018, §3](https://openaccess.thecvf.com/content_cvpr_2018/papers/Takeda_Jerk-Aware_Video_Acceleration_CVPR_2018_paper.pdf#page=3). La segunda derivada suavizada obtiene una respuesta de aceleración y la tercera estima cambios bruscos. El exponente β regula la atenuación. [PVM](PVM/metodos/jerk_aware_acceleration/jerkAwareVideoAccelerationMagnification.m) propaga pesos entre escalas de igual orientación. [EVM](EVM/evmIncrementoColor.m) trabaja en Y al tercer nivel gaussiano sin propagación. | PVM emplea [derivadas gaussianas](PVM/metodos/common/vmmGaussianDerivativeKernel.m) y [sumas temporales](PVM/metodos/common/vmmTemporalConvolution.m) locales. Usa `imresize` para los pesos. EVM utiliza `imfilter`. La normalización de la tercera derivada considera el bloque completo. |
| Handheld | [Zang et al., 2026, §§3.2–3.4](https://doi.org/10.1016/j.cviu.2026.104806). [PVM](PVM/metodos/handheld_phase_magnification/handheldPhaseMagnification.m) atenúa los cambios bruscos y aproxima la fase dentro de la región con pocas componentes sinusoidales. | El [ajuste local](PVM/metodos/handheld_phase_magnification/vmmHandheldOperators.m) usa una máscara rectangular, pares seno/coseno y OMP por posición. El artículo añade GrabCut y reconstrucción ponderada. Fuera del rectángulo se retiene una fracción η de la corrección. Se usan `imresize` y el operador de mínimos cuadrados `\`. |

En PVM, BVMF y Jerk-Aware usan como objetivo el centro del intervalo introducido. Por ejemplo, 3–5 Hz y 2–6 Hz producen el mismo objetivo de 4 Hz. Handheld utiliza también los extremos para formar su diccionario. El guiado 2D y GDGIF conservan el filtro temporal elegido. Una misma frecuencia central no garantiza la misma banda efectiva.

Las claves para citar el guiado 2D son `he2010guided` y `he2013guided`. Las variantes de magnificación corresponden a `yang2024phase` para GDGIF, `takeda2022bilateral` para BVMF, `takeda2018jerk` para Jerk-Aware y `zang2026phase` para Handheld. El artículo de GDGIF y el de pulsaciones vasculares tienen los mismos autores y año, pero describen procedimientos diferentes.

### Qué se pudo atribuir al código publicado

El [README del procesador](README.md) documenta la integración de las ramas de Tesis3. El historial local contiene antecedentes de BVMF, Jerk-Aware y Handheld en `2e59ad6`. El historial consultado no identifica de forma concluyente el autor individual ni la descarga directa del núcleo de cada complemento.

- He ofrece [código de referencia](https://people.csail.mit.edu/kaiming/eccv10/). El proyecto calcula su versión escalar con imágenes integrales. El origen exacto de cada línea queda sin acreditar.
- Los [archivos publicados de Jerk-Aware](https://github.com/moppppu/JerkAwareVideoAccelerationMagnification/tree/929894545b9a9fda91870452c45ad14f93ef929f) comparten cinco auxiliares con PVM que ya figuraban en `vidmag-master` en `f32e617`. El [filtro publicado](https://github.com/moppppu/JerkAwareVideoAccelerationMagnification/blob/929894545b9a9fda91870452c45ad14f93ef929f/myfunctions/Filters/applyTAF.m) usa diferencia de gaussianas. El núcleo local muestrea la segunda derivada y ajusta su respuesta con signo.
- El árbol verificado de [PVMHC](https://github.com/singleThreadD/PVMHC/tree/6b673e6064105c9f4cc999fcbb44f4a2fc7578ff) contiene exclusivamente 28 videos MP4. Acredita el origen de los ejemplos y las comparaciones. Los operadores de Handheld pertenecen a la integración local.
- Para GDGIF y BVMF se identificaron las formulaciones de los artículos y los ajustes de la versión local. No se verificó un paquete de los autores incorporado directamente al proyecto.

## Organización numérica tomando EVM como referencia

El [proyecto de Wu et al.](https://people.csail.mit.edu/mrub/evm/) distribuyó código MATLAB. El [README de la copia original](../Algoritmos/EVM_Matlab/README.txt) documenta la biblioteca [matlabPyrTools de Eero Simoncelli](https://github.com/LabForComputationalVision/matlabPyrTools) versión 1.4 y la dependencia de Image Processing Toolbox. Su [instalador](../Algoritmos/EVM_Matlab/install.m) agrega la biblioteca y la carpeta MEX. El proyecto actual mantiene las primitivas en archivos `.m` locales. Tener el archivo dentro de la carpeta no garantiza que toda su aritmética esté desarrollada en ella.

El siguiente recorrido corresponde al [EVM laplaciano con filtro ideal](EVM/amplify_spatial_lpyr_temporal_ideal.m). Permite localizar las operaciones que un complemento futuro tendría que reutilizar o implementar.

| Etapa | Funciones locales | Operación y dependencia |
| --- | --- | --- |
| Coordinación | [iniciar_vm](iniciar_vm.m) y [configurar_vm](interfaz_y_evaluacion/configurar_vm.m) | La interfaz selecciona la familia. EVM y PVM activan su propia carpeta de `matlabPyrTools`. Riesz tiene funciones privadas. |
| Análisis | [build_Lpyr_stack](EVM/build_Lpyr_stack.m) y [buildLpyr](EVM/matlabPyrTools/buildLpyr.m) | Separar canales, reducir, expandir y restar para obtener detalles. `pyr` reúne los coeficientes y `pind` registra dimensiones. El filtro por defecto es `binom5` con bordes `reflect1`. |
| Operaciones por nivel | [corrDn](EVM/matlabPyrTools/corrDn.m), [upConv](EVM/matlabPyrTools/upConv.m) y [pyrConv](EVM/matlabPyrTools/pyrConv.m) | Correlación con submuestreo y expansión con filtrado. La biblioteca calcula los índices de extensión y aplica `conv2`. [binomialFilter](EVM/matlabPyrTools/binomialFilter.m) utiliza `conv`. |
| Selección temporal | [ideal_bandpassing](EVM/ideal_bandpassing.m) | La máscara es local. Las transformadas usan `fft` e `ifft`. La [variante Butterworth](EVM/amplify_spatial_lpyr_temporal_butter.m) llama a `butter` para obtener coeficientes. |
| Síntesis | [reconLpyr](EVM/matlabPyrTools/reconLpyr.m) y controlador de EVM | Expandir y sumar detalles. El guiado opcional actúa sobre el incremento Y antes de la suma. Lectura, conversiones de color, cuantificación y escritura están separadas conceptualmente del filtro. |

### Criterio para las próximas implementaciones

Mantener el cálculo en `AlgorritmoVM`. Usar controladores por familia, funciones locales para los operadores numéricos y una separación clara entre análisis, modificación de coeficientes y síntesis. Conservar la autoría de las bibliotecas reutilizadas. Las funciones comunes deben tener una única ubicación cuando las rutas lo permitan. Los originales de `Algoritmos/` sirven para consulta y no deben añadirse al camino de ejecución.

Para todos los complementos se permite utilizar primitivas numéricas de MATLAB comparables a `butter`, `fft`, `ifft`, `conv` y `conv2`, siguiendo el ejemplo de EVM y de su biblioteca. El proyecto debe definir la señal, las bandas, los pesos, los parámetros, el manejo de bordes y la reconstrucción que distinguen a cada método. Evitar delegar el complemento entero en `wiener2`, `wdenoise2`, `locallapfilt`, `imnlmfilt`, `imdiffusefilt`, `imbilatfilt` o `imguidedfilter`. Documentar las dependencias y separar la interfaz y la entrada/salida del cálculo.

La revisión de llamadas es estática y acotada. Además de las dependencias de la tabla, PVM emplea [FFT 2D](PVM/metodos/common/vmmReadVideoFFT.m), [fase y desenvolvimiento](PVM/metodos/common/vmmGetPhaseLevel.m) y, según la ruta, [suavizado con fspecial e imfilter](PVM/Filters/AmplitudeWeightedBlur.m) o [diseño FIR](PVM/Filters/FIRWindowBP.m). Riesz utiliza [butter y fspecial](Riesz/rieszInitialize.m) e [imfilter](Riesz/private/rieszWeightedBlur.m).

Conviene distinguir tres niveles al revisar una implementación.

- **Cálculo local.** En el guiado, el código calcula los coeficientes y usa `cumsum` para acumular sumas. GDGIF usa una convolución horizontal de media uniforme y extiende los extremos mediante índices.
- **Primitivas numéricas.** Las transformadas, el desenvolvimiento de fase, el ajuste de mínimos cuadrados y las convoluciones con `conv` o [conv2](https://www.mathworks.com/help/matlab/ref/conv2.html) pueden formar parte del cálculo local. Explicitar qué operación realiza cada llamada.
- **Funciones de paquetes adicionales.** Se localizaron `imfilter`, `fspecial` e `imresize` de [Image Processing Toolbox](https://www.mathworks.com/help/images/referencelist.html), y `butter` y `fir1` de [Signal Processing Toolbox](https://www.mathworks.com/help/signal/ug/filtering-data-with-signal-processing-toolbox.html). Su uso depende de la ruta. No se ha certificado la independencia de ninguna cadena completa.

### Bibliotecas de wavelets

Las bibliotecas de [EVM](EVM/matlabPyrTools/reconWpyr.m) y [PVM](PVM/matlabPyrTools/reconWpyr.m) incluyen descomposición y síntesis wavelet. En ambas, `reconWpyr` acumula el resultado devuelto por `upConv` en cada banda. La versión original del MEX modifica el acumulador recibido. Las implementaciones locales devuelven la suma por valor. Esta distinción afecta a vectores y a las bandas horizontal, vertical y diagonal de una imagen.

La interfaz aún no ofrece una etapa de reducción de ruido por umbral wavelet. Al emplear `daub4` en otra ruta, si se requieren las dimensiones exactas con d niveles, se puede extender la imagen antes de `buildWpyr` hasta múltiplos de 2ᵈ y recortarla al final. Los índices del formato original no permiten distinguir por sí solos todos los tamaños pares e impares.
