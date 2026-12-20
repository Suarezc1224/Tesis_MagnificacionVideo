# AlgorritmoVM · Magnificación de video en MATLAB

Abra esta carpeta como directorio actual de MATLAB. El mismo procesador permite elegir el algoritmo, configurar filtros y medir rendimiento. El evaluador también puede abrirse desde el botón de la interfaz.

```matlab
iniciar_vm                 % Procesar un video
iniciar_vm('evaluar')      % Comparar videos y generar gráficas
```

### Reducir un video antes de magnificar

Al abrir la ventana o elegir un video, se proponen **los primeros 15 s**, un **ancho máximo de 480 px**, **calidad 95** y **MP4/H.264**. Si el video es más corto o estrecho, se respetan sus límites. **Restablecer valores** recupera estos ajustes sin cambiar el archivo elegido ni la carpeta de destino.

1. Abra la pestaña EVM, PVM o Riesz y pulse **Reducir video** en la cabecera. Puede usar la entrada actual o elegir otro archivo dentro de la ventana.
2. Indique **Inicio (s)** y **Fin (s)** en el reloj de reproducción. Para conservar los primeros 5 segundos, escriba 0 y 5. Para extraer del segundo 12 al 17, escriba 12 y 17. **Hasta el final** incluye el resto del video.
3. Ajuste **Ancho máx. (px)**. Se conserva la proporción con redondeo a dimensiones pares. Use **Ancho original** para hacer solo el recorte temporal.
4. Pulse **Guardar y usar** para cargar el clip en la pestaña activa o **Solo guardar** para conservar la entrada actual. La carpeta inicial es `resultados/Videos_reducidos/`. Puede cambiarla. Los nombres terminan en `_reducido` y se numeran si ya existen.

Para ahorrar RAM, acorte el tramo o reduzca el ancho. La estimación compara los cuadros RGB de 8 bits por canal sin comprimir. Cada algoritmo necesita memoria adicional. La calidad (95 inicialmente) afecta al archivo en disco. MP4/H.264 y AVI/MJPEG aplican compresión con pérdida y omiten el audio. Conserve el original para validar los resultados.

El [reductor](interfaz_y_evaluacion/vmmReducirVideo.m) lee y escribe un cuadro a la vez. Avanza secuencialmente hasta el inicio y conserva cuadros completos consecutivos a los fps nominales del archivo. En videos con tasa variable, los tiempos son aproximados. Compruebe **F_s** antes de magnificar, especialmente en cámara lenta. Si reduce la entrada actual, se mantiene su frecuencia de captura configurada. Al cambiar de entrada, vuelva a seleccionar la ROI de Handheld.

### Magnificar el video

En cualquiera de las tres pestañas, elija **Modo → Color** junto al archivo de entrada. Seleccione una variante, ajuste la frecuencia de captura y la ganancia y pulse **Procesar color**. Revise la vista previa y pulse **Guardar resultado** para conservarla.

| Señal que desea amplificar | Algoritmo | Opciones de Color | Medida sugerida en el evaluador |
|---|---|---|---|
| Crominancia I/Q | EVM, PVM y Riesz | Ideal o Guided Filter, ambos con banda en Hz | G − R para una variación entre verde y rojo |
| Luminancia Y | EVM, PVM y Riesz | Ideal o Guided Filter con banda en Hz | Intensidad |
| Luminancia Y | EVM | BVMF o Jerk-Aware con frecuencia objetivo | Intensidad |

En **Guided Filter**, cada canal original guía el filtrado espacial de su propio incremento después del pasabanda ideal y de reconstruirlo al tamaño del cuadro. Ajuste el radio en píxeles y ε en unidades del canal normalizado al cuadrado. El filtro conserva la señal original y modifica el incremento que se suma a ella.

En EVM se trabaja en el tercer nivel gaussiano (original = 1, dos reducciones por dos). **BVMF** reduce a la mitad el peso cuando la diferencia respecto a la media temporal local alcanza el umbral ε de Y en escala de 0 a 1. **Jerk-Aware** estima la magnitud de la tercera derivada temporal y reduce la amplificación en cambios bruscos. Al aumentar β se refuerza esa atenuación.

Son adaptaciones de [Takeda et al., 2022](https://openaccess.thecvf.com/content/CVPR2022/papers/Takeda_Bilateral_Video_Magnification_Filter_CVPR_2022_paper.pdf#page=6) y [Takeda et al., 2018](https://openaccess.thecvf.com/content_cvpr_2018/papers/Takeda_Jerk-Aware_Video_Acceleration_CVPR_2018_paper.pdf#page=5). Aquí se usa únicamente Y para ambos métodos, se centra la señal temporal, se replica el borde y se ajusta la segunda derivada gaussiana para dar ganancia unitaria en la frecuencia objetivo antes de ponderar. Jerk-Aware normaliza la tercera derivada en valor absoluto sobre todo el volumen y usa el exponente 4β sin propagación entre niveles. En PVM de movimiento los métodos actúan sobre fase y emplean parámetros propios.

También se puede procesar un clip RGB completo desde MATLAB. La función recibe el método, el AVI de entrada, la ruta de salida, la ganancia añadida, los dos cortes en Hz y la frecuencia de muestreo. Para una señal de 1,2 Hz a 30 fps se puede usar el siguiente ejemplo.

```matlab
addpath('interfaz_y_evaluacion')
magnificarColorPiramide('PVM', entrada, salidaPVM, 10, 0.9, 2.3, 30)
magnificarColorPiramide('Riesz', entrada, salidaRiesz, 10, 0.9, 2.3, 30)
gf = struct('guidedRadius',4,'guidedEpsilon',0.01);
magnificarColorPiramide('EVM', entrada, salidaIQ, 10, 0.9, 2.3, 30, [], gf)
bilateral = struct('channels','Y','filter','BVMF','targetHz',1.2,'epsilonY',0.05);
magnificarColorPiramide('EVM', entrada, salidaY, 10, [], [], 30, [], bilateral)
jerk = struct('channels','Y','filter','JerkAware','targetHz',1.2,'beta',0.1);
magnificarColorPiramide('EVM', entrada, salidaJerk, 10, [], [], 30, [], jerk)
```

En modo Color, PVM y Riesz modifican las amplitudes de las bandas y el residuo pasabajos del canal elegido, conservando las fases espaciales del cuadro. I/Q sigue siendo el valor inicial del [protocolo de las cuatro escenas](../Data/resultados/encuesta/metodos_color.md). Para imágenes monocromas elija **Ideal · Y** o **Guided Filter · Y**. En ambos casos se modifica el brillo. Las rutas de Movimiento procesan una magnitud distinta.

Entorno de referencia: MATLAB R2024a, Image Processing Toolbox y Signal Processing Toolbox. El iniciador configura las rutas locales para la sesión. Las primitivas de matlabPyrTools de esta versión están implementadas en MATLAB. Para depurar, sitúe un punto de interrupción en la función de interés antes de pulsar **Ejecutar**. Por ejemplo, tras abrir la interfaz:

```matlab
which phaseAmplify -all
dbstop in vmmGuidedFilter2D
```

En la pestaña **PVM · Fase**, seleccione **Guided Filter 2D** en **Filtro o variante** para pasar por ese punto. La primera ruta que muestre `which` debe pertenecer a esta carpeta.

| Pestaña | Selección de filtrado en Movimiento |
|---|---|
| **EVM · Intensidad** | Elija Ideal o Butterworth y ajuste la banda en Hz. Para IIR, ajuste los coeficientes r1 y r2. |
| **PVM · Fase** | Elija PVM original, Guided Filter 2D, GDGIF por escala, Bilateral (BVMF), Jerk-Aware o Handheld (RGOMP). La interfaz muestra los parámetros de la opción activa. PVM original, Guided Filter y GDGIF también permiten elegir el filtro temporal. |
| **Riesz · Pirámide** | Ajuste la banda del Butterworth y la desviación estándar σ del suavizado espacial en píxeles de cada nivel. El valor inicial de σ es 2. |

En **Movimiento** de **EVM** y **Riesz**, la casilla **Guided Filter 2D** está desactivada al abrir el procesador. Al activarla aparecen el **radio** (entero positivo, inicialmente 4 píxeles) y **ε** (positivo, inicialmente 0,01 para luminancia normalizada). El filtro se aplica por cuadro al incremento de luminancia antes de recombinar el color. En Riesz, el radio se mide en el cuadro reconstruido, independientemente del σ de cada escala. Al guardar, el nombre y la etiqueta identifican el complemento como `GF2D`, junto con el radio y ε. Cada familia incluye su operador local para depurarla por separado.

| Para depurar | Dónde empezar |
|---|---|
| Selección de video, parámetros, previsualización y guardado | `interfaz_y_evaluacion/gui_magnification.m` |
| EVM (magnificación euleriana lineal) | [EVM/](EVM/): amplificación con filtros ideal, Butterworth e IIR y construcción de pirámides. |
| PVM (magnificación basada en fase) | [PVM/phaseAmplify.m](PVM/phaseAmplify.m); filtros temporales en `PVM/Filters/` y pirámide orientable en `PVM/pyrToolsExt/`. |
| Riesz | [Riesz/rieszMagnifyVideo.m](Riesz/rieszMagnifyVideo.m); inicialización y procesamiento por cuadro en la misma carpeta y auxiliares en `Riesz/private/`. |
| Complementos de movimiento en PVM | [PVM/metodos/](PVM/metodos/) incluye Guided Filter 2D, GDGIF, BVMF, Jerk-Aware y Handheld. |
| Color | [Selección de canales y guiado](interfaz_y_evaluacion/magnificarColorPiramide.m) y [BVMF y Jerk-Aware de intensidad](EVM/evmIncrementoColor.m). |
| Bibliotecas por algoritmo | [EVM/matlabPyrTools/](EVM/matlabPyrTools/) y [PVM/matlabPyrTools/](PVM/matlabPyrTools/) contienen copias independientes. Cada familia tiene sus auxiliares en `Util/` o, en Riesz, en `private/`. |
| Utilidades originales de vidmag | [utilidades_vidmag/Util/](utilidades_vidmag/Util/): máscara de imagen, indicador de progreso, conversión RGB a luminancia y escritura de video. La interfaz carga las funciones de las carpetas de cada algoritmo. |
| Registro por ejecución y estadísticas | `interfaz_y_evaluacion/vmmBatchClass.m`, `interfaz_y_evaluacion/resumir_rendimiento.m` y el callback de guardado |
| Evaluación de videos y diez familias de gráficas | `interfaz_y_evaluacion/gui_evaluacion_videos.m` y `interfaz_y_evaluacion/analisis/` |

**Depuración por separado.** En una sesión nueva, abra la carpeta de la familia elegida como directorio actual y ejecute `addpath(genpath(pwd))`. Puede llamar directamente a sus funciones. En la interfaz unificada, al pulsar Ejecutar se activa la copia de matlabPyrTools de la familia seleccionada. Las ediciones que haga en una copia afectan sólo a esa familia.

**Procesamiento.** Abra un video propio, confirme la frecuencia de captura, seleccione algoritmo y parámetros y ejecute la vista previa. **Guardar resultado** conserva el AVI etiquetado, los parámetros en JSON y el registro de rendimiento en `resultados/`, dentro de esta carpeta. El Excel es opcional.

El CSV tiene 36 columnas. Junto a **Algoritmo**, los campos **Complemento** y **Nombre_Complemento** registran **No** y **Ninguno** para la configuración base, incluso si se elige un filtro temporal convencional. Con un complemento se registra **Sí** y el nombre correspondiente (Guided Filter 2D, GDGIF, BVMF, Jerk-Aware o Handheld). Los campos proceden de los parámetros de la ejecución, aunque se cambien los controles después de procesar.

**Filtro_Temporal** identifica el filtro aplicado. El registro distingue la diferencia de dos Butterworth pasabajos de EVM y PVM del Butterworth pasabanda de Riesz. Guided Filter 2D y GDGIF conservan el filtro temporal seleccionado. Handheld usa Jerk-Aware antes de la reconstrucción RGOMP.

**Tipo_Magnificacion** indica **Movimiento** o **Color**. El modo Color incluye luminancia Y y crominancia I/Q. El campo **Tipo_Video** sigue identificando si la entrada es sintética o real.

El registro inicial es `resultados/Resultados_Evaluacion/Rendimiento_por_ejecucion_v2.csv`. Si el archivo activo tiene 32, 33 o 34 columnas, el programa lo conserva e inicia la siguiente versión para las nuevas ejecuciones. La función `resumir_rendimiento()` utiliza el archivo activo y agrupa por complemento, filtro temporal y tipo de magnificación cuando están disponibles. Para consultar un registro anterior, indique su ruta como argumento.

**Evaluación.** Seleccione el original, una o más salidas y la misma región de interés. Para medir desplazamiento elija el eje X o Y. Para estudiar brillo elija intensidad. Una referencia ideal permite calcular métricas de error. Use **Exportar** para conservar tablas, gráficas y configuración en el destino elegido.

En **Magnitud medida**, los modos de color calculan la media de rojo, verde, azul o verde menos rojo en la ROI por cuadro. Los canales se normalizan a [0, 1] y G − R conserva el signo en [−1, 1]. Por ejemplo, para la elipse con modulación azul elija **Color · Azul** y para las mejillas del protocolo, **Color · G − R**. La ganancia compara las amplitudes de la señal elegida a una frecuencia común. Las métricas de imagen completa (FrameRMSE, SSIM y porcentaje de extremos) se calculan sobre luminancia. Mantenga cada AVI etiquetado junto a su JSON para excluir la franja de parámetros.

En **Gráficas**, el selector ofrece señales temporales, espectros FFT, ganancia/fase, referencia ideal, diagnóstico, rendimiento, espacio-tiempo y estas tres comparaciones para trabajar sin sensores:

| Gráfica | Lectura y unidades |
|---|---|
| **Frecuencia y amplitud** | Amplitud ajustada a una frecuencia común, frecuencia dominante de cada video y variación porcentual respecto al original: `100 × abs(f_salida − f_original) / f_original`. El desplazamiento se expresa en px o unidades calibradas; el modo intensidad conserva intensidad normalizada. |
| **PSD Welch** | Densidad espectral de potencia unilateral, en unidades de la señal al cuadrado/Hz. La potencia no se normaliza por la ganancia de cada video. La figura declara longitud de ventana, número de segmentos y resolución `fs/L`. |
| **Espectrogramas** | Evolución de la PSD por segmento, con la misma escala de color para original y salidas: dB respecto a una unidad de PSD y rango visual de 80 dB. Se conserva la escala física de las señales. |

La frecuencia original es una **referencia óptica**: su diferencia respecto a las salidas no equivale a un error frente a acelerómetros ni identifica por sí sola modos estructurales. Si el pico original no es fiable, la variación relativa queda como `NaN`. Las métricas frente a referencia ideal siguen necesitando esa entrada opcional.

Welch y los espectrogramas utilizan las señales ya medidas en la misma ventana temporal. Se elimina media/tendencia global y se aplica Hann periódica al 50 % de solapamiento, sin relleno con ceros. La longitud `L` es una potencia de dos no mayor que `N/4`, con un mínimo de ocho muestras. Para registros de menos de 32 muestras, ese mínimo puede superar `N/4`. La separación `fs/L` de estos segmentos es distinta de `fs/N` en la FFT completa; los espectrogramas muestran los centros temporales de los segmentos.

Al exportar se guardan diez figuras PNG/PDF, `resumen.csv`, `senales.csv`, **`espectros_amplitud.csv`**, **`psd_welch.csv`**, el informe `evaluacion.mat`, `configuracion.json` y la metodología. La matriz de PSD por segmento está en `report.spectra.power` del MAT, junto con sus ejes. Los nuevos campos del resumen son `OriginalFrequencyHz`, `FrequencyShiftHz` y `FrequencyVariationPercent`. El esquema del evaluador de esta carpeta es `AlgorritmoVM-evaluation-1.1`; las carpetas Tesis3 conservan su implementación propia.

**Pruebas.** Desde esta carpeta, `probar_vm` comprueba funciones de pirámides y filtros, genera clips breves en directorios temporales y verifica procesamiento, etiquetas, metadatos y exportación. Son pruebas de funcionamiento. Los datos experimentales se seleccionan desde su ubicación original.

La comprobación aislada `testReducirVideo` verifica los valores predeterminados y su restablecimiento con dos AVI temporales de 2 y 20 s. En el de 48 cuadros identificables a 24 fps comprueba el tramo de 0,5 a 1,5 s, la reducción espacial, los fps, el final del video, los límites inválidos, la cancelación, la conservación de archivos y la carga desde la interfaz. No ejecuta magnificación ni emplea videos de la tesis.

La prueba acotada `testVibrationPlots` contrasta la PSD con `pwelch`, revisa potencia, ganancia, valores ausentes, diez gráficas y exportación usando señales analíticas en memoria. No genera ni decodifica videos. Está en `interfaz_y_evaluacion/analisis/tests/` y puede recibir un destino nuevo para conservar sus artefactos de prueba.

**Procedencia.** El procesador integra el registro y el evaluador de la rama Evaluación de Tesis3 con el Guided Filter escalar de la rama Filtros. Los JSON identifican el código como `AlgorritmoVM-1` y conservan el esquema de lectura de Tesis3. La base lineal procede de Wu et al. (2012), la de fase de Wadhwa et al. (2013) y la pirámide de Riesz de Wadhwa et al. (2014, DOI 10.1109/ICCPHOT.2014.6831820). El filtro guiado escalar sigue a He, Sun y Tang. Se conservan los créditos en las funciones originales, el README de matlabPyrTools de Eero Simoncelli y la licencia del código lineal en `EVM/LICENSE_Linear.pdf`.

### Protocolo de comprobación de los complementos de color

La prueba funcional `testComplementosColor` emplea dos clips RGB sintéticos sin compresión en un directorio temporal. Cada uno tiene 96 cuadros de 96 × 80 a 24 fps, una zona central modulada a 2 Hz y fondo fijo. Un clip varía el brillo por igual en R, G y B. El otro varía rojo y verde en sentido opuesto con compensación de luminancia. Se comparan los AVI decodificados de EVM, PVM y Riesz con y sin filtro guiado tanto en I/Q como en Y. EVM también evalúa BVMF y Jerk-Aware sobre Y. Se fijan α = 4, banda ideal de 1,5 a 2,5 Hz, frecuencia objetivo de 2 Hz, radio 4 px, ε guiado = 0,01, umbral BVMF = 0,05 de Y y β = 0,1.

En los cuadros 13 a 84, la ROI central de 24 × 24 px con origen (37,29) se analiza con el evaluador. Se mide la amplitud de Y o G − R por ajuste a 2 Hz, su cociente frente a la entrada, el pico espectral y la amplitud de la otra señal. Se comprueban la duración, la resolución, la frecuencia de reproducción, el control α = 0, la salida en fondo fijo y el cambio de los píxeles al activar el guiado. Se ensaya también una perturbación temporal de gran amplitud para comprobar la ponderación de BVMF y Jerk-Aware.

### Comprobación en MATLAB R2024a del 16 de diciembre de 2026

La tabla muestra la ganancia de amplitud a 2 Hz tras decodificar los AVI. El control con α = 0 dio 1,00× en las cuatro filas. Una amplificación adicional de α = 4 corresponde a una ganancia total nominal de 5× para una señal ideal en fase, antes de la ponderación y la reconstrucción.

| Algoritmo y canal | Ideal | Ideal + Guided Filter | BVMF | Jerk-Aware |
|---|---:|---:|---:|---:|
| EVM I/Q | 5,070× | 5,067× | — | — |
| PVM I/Q | 5,064× | 5,066× | — | — |
| Riesz I/Q | 4,828× | 4,731× | — | — |
| EVM Y | 4,977× | 4,977× | 4,732× | 4,158× |

Las 14 salidas conservaron los 96 cuadros, dimensiones y fps. El pico estimado fue 2,0001 Hz. La amplitud de la otra señal en la ROI fue inferior a 0,0008 en unidades normalizadas. En Riesz, el guiado redujo la amplitud de G − R a 2 Hz en el fondo fijo de 0,00537 a 0,00414 y la ganancia central de 4,828× a 4,731×. La compresión MJPEG y la cuantización forman parte de estas mediciones.

Para aislar los pesos temporales se añadió un pulso de +0,4 a una sinusoide de amplitud 0,01 sobre Y = 0,4. Se midió la norma euclídea del incremento en los nueve cuadros centrados en el pulso, antes de codificar. En BVMF bajó de 0,552872 (ε = 10, referencia de ponderación mínima) a 0,083025 (ε = 0,05). En Jerk-Aware bajó de 0,738625 (β = 10⁻⁶) a 0,582061 (β = 0,1). Ambas variantes atenúan también parte de la oscilación buscada. Esta prueba sintética comprueba el funcionamiento y no establece una clasificación de calidad perceptual.

El 17 de diciembre de 2026 se verificaron las 20 salidas de la prueba ampliada y la selección de variantes en la interfaz. En Y, PVM midió 5,066× con ideal y 5,059× con guiado. Riesz midió 4,907× y 4,818×, respectivamente. Los dos controles con α = 0 midieron 1,00×.

Para repetir solo la prueba de color desde esta carpeta, ejecute

```matlab
addpath('interfaz_y_evaluacion',fullfile('interfaz_y_evaluacion','analisis','tests'))
resultados = testComplementosColor();
```
