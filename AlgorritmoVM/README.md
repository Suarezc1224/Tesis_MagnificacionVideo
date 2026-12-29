# AlgorritmoVM · Magnificación de video en MATLAB

Abra esta carpeta como directorio actual de MATLAB. El mismo procesador permite elegir el algoritmo, configurar filtros y medir rendimiento. El evaluador también puede abrirse desde el botón de la interfaz.

```matlab
iniciar_vm                 % Procesar un video
iniciar_vm('evaluar')      % Comparar videos y generar gráficas
iniciar_vm('comparar')     % Original, EVM, PVM y Riesz con los costos de cada método
```

### Ver los videos a pantalla completa

En el procesador seleccione una entrada y pulse **Ampliar videos**. Se puede reproducir el original antes de ejecutar el algoritmo. Cuando ya hay un resultado, el selector permite ver **Ambos videos**, **Solo original** o **Solo procesado**. El original ocupa la primera posición y el procesado la segunda. Al cambiar la vista se conservan la posición y la reproducción sincronizada.

La barra bajo los videos muestra el tiempo de reproducción en minutos, segundos y milisegundos, seguido del cuadro actual y el total disponible. El cuadro 1 corresponde al tiempo cero. Se usan los FPS del archivo, incluso si la frecuencia de captura configurada es distinta. Al arrastrar el deslizador se pausa la reproducción. Al soltarlo se muestra el cuadro elegido. Los botones **−1** y **+1** permiten retroceder o avanzar exactamente un cuadro y mantienen la pausa.

El original y el resultado comparten un índice de cuadro, incluso si se oculta uno de los paneles. Cuando las longitudes difieren, el último cuadro seleccionable es el último común. La barra también funciona antes de procesar, con el original solo. Al ampliar y al regresar se conserva la posición.

En **Comparar tres métodos**, pulse **Ampliar** junto al contador de cuadros para ver el montaje completo sin las gráficas ni la tabla. El montaje dispone de la misma barra en ambos tamaños.

| Acción | Control |
| --- | --- |
| Reproducir o pausar | Botón de reproducción o tecla **P** |
| Dejar únicamente el video | **Solo video (H)** o tecla **H** |
| Recuperar la barra | Clic sobre el video o tecla **H** |
| Regresar al programa | **Volver** o **Esc** |

### Comparar tres métodos en una ventana

En la cabecera del procesador, pulse **Comparar tres métodos**. La [ventana](interfaz_y_evaluacion/gui_comparacion_vm.m) busca el consolidado en `Data/Mediciones3/AlgorritmoVM` y permite abrir las entregas anteriores. El selector inferior alterna los recursos de la ejecución completa y de cada etapa. Para registros antiguos sin medición por etapa, el selector permanece desactivado. **Abrir CSV** permite elegir el consolidado o un CSV individual. Mantenga las subcarpetas `Casos` y `Videos` junto al consolidado.

Cada escena genera tres registros individuales. Por ejemplo, `Casos/O01/` contiene `O01_EVM.csv`, `O01_PVM.csv` y `O01_Riesz.csv`. Cada CSV conserva una fila completa del consolidado. Al abrir uno, MATLAB reúne los tres archivos de la escena y busca el montaje desde la raíz de la entrega. El visor HTML también ofrece las tres descargas. Para obtener los archivos a partir de un consolidado previo sin procesar videos, use [vmmExportarCSVPorCaso](interfaz_y_evaluacion/vmmExportarCSVPorCaso.m) con la ruta de `Comparacion_VM.csv`. La función conserva los archivos coincidentes y se detiene si encuentra resultados distintos en esas rutas.

**Guardado completo de la encuesta.** [vmmProcesarEncuesta](interfaz_y_evaluacion/vmmProcesarEncuesta.m) recibe el manifiesto de los ocho estímulos y un destino nuevo. La fase `medir` conserva las mediciones y las vistas previas en un directorio de trabajo privado. La fase `guardar` recibe ese directorio y exporta sin volver a medir. El lote comparte el [guardado del AVI y JSON](interfaz_y_evaluacion/vmmGuardarVideo.m) y la [exportación Excel](interfaz_y_evaluacion/vmmExportarExcel.m) con la interfaz. Los AVI rotulados delimitan la imagen útil mediante `contentWidth` y `contentHeight` en su JSON.

En la [entrega nueva](../Data/Mediciones3/AlgorritmoVM/), cada método tiene AVI, JSON, CSV y Excel bajo `Casos`. El [visor HTML](../Data/Mediciones3/AlgorritmoVM/Ver_comparacion.html) alterna entre el montaje y cada uno de sus paneles sin cambiar de cuadro. En **Recursos por etapa** se comparan los tres algoritmos por tiempo, CPU, memoria, muestras y visitas. El libro general en `Resultados_Evaluacion` recoge las hojas de la interfaz y las vistas de costos, etapas, comparación y diferencias entre parejas. El [protocolo](../Data/Mediciones3/AlgorritmoVM/Protocolo.md) documenta la base temporal y el alcance de la medición.

Seleccione la escena, reproduzca el montaje o desplace el cursor para inspeccionar un cuadro. Los cuatro paneles comparten un índice de cuadro. Elija dos algoritmos y alterne entre el total y el cálculo interno. La gráfica resta el más rápido del más lento en la vista elegida. La tabla inferior conserva los costos de los tres métodos completos. Las barras negativas compensan parte de la diferencia.

En **Procesar otro video** se aplica la misma banda en Hz a los filtros de referencia de cada familia. El modo **Movimiento** procesa el desplazamiento, **Color** procesa I/Q e **Intensidad** procesa Y. La comparación usa los fps del archivo y se guarda en la carpeta elegida para el lote. Use una carpeta nueva para cada comparación. En Windows también puede invocar [vmmCompararVideo](interfaz_y_evaluacion/vmmCompararVideo.m) después de añadir `interfaz_y_evaluacion` a la ruta de la sesión. En movimiento, el lote mantiene ideal en EVM, FIR Hamming en PVM y Butterworth pasabanda en Riesz. En color e intensidad se usa ideal.

```matlab
csv = vmmCompararVideo(video,'Movimiento',10,[1 3],destino,@disp,'Real');
gui_comparacion_vm('on',csv)
```

Se ejecutan una vez EVM, PVM y Riesz sin complementos. El [registro](interfaz_y_evaluacion/vmmMedirTrio.m) usa el mismo reloj y las mismas 128 columnas del guardado normal. El [CSV de comparación](interfaz_y_evaluacion/vmmTablaComparacion.m) añade la escena, el montaje y las diferencias respecto del método con menor tiempo total. La columna `Etapa_Interna_Dominante` indica la operación más larga de cada ejecución. `Mayor_aporte_interno` identifica la operación cuya diferencia positiva frente a la referencia es mayor. El [montaje](interfaz_y_evaluacion/vmmMontajeComparativo.m) y el visor HTML se generan una vez terminada la medición. Los MP4 son para inspección visual. El CSV conserva los valores sin redondeo de presentación.

El factor R de esta ruta utiliza la duración del clip preparado. En cámara lenta, registre aparte el muestreo físico antes de interpretar capacidad por segundo de captura. Una sola ejecución no estima variabilidad ni latencia por cuadro.

### Pilas monocromas de 16 bits en MATLAB

Para analizar una pila `int16` o `uint16` de tamaño alto × ancho × cuadros, utilice la entrada programática [vmmMagnificarY16](interfaz_y_evaluacion/vmmMagnificarY16.m). El selector habitual de videos conserva su funcionamiento. Ejemplo para S01 de Sulca con 600 cuadros y filtro ideal en los índices ±30, contados desde cero.

```matlab
addpath('interfaz_y_evaluacion')
addpath('../Data/resultados/Paneles_EVM/Sulca16')
[x,c] = leerSulca('S01');
[Z,X] = vmmMagnificarY16('PVM',x,c.k,2,[5 10 20 30 50]);
mapaEntrada = abs(X);
mapaAlfa30 = abs(Z(:,:,4));
```

Los métodos son `EVM`, `PVM` y `Riesz` en modo de intensidad Y. El nivel 1 trabaja a tamaño nativo. Cada nivel adicional divide por dos las dimensiones del incremento antes de interpolarlo a la geometría de entrada. La profundidad interna de PVM y Riesz se adapta al tamaño de trabajo. El resultado espectral corresponde a 2·DFT(k)/N en unidades del sensor antes del redondeo. Para recibir además los cuadros completos en coma flotante, agregue un consumidor `@(i,cuadro) ...` y el índice del alfa deseado como sexto y séptimo argumentos. [El barrido de Sulca](../Data/resultados/Paneles_EVM/Sulca16/barrido.m) incluye un ejemplo de escritura y validación de video RAW. Los datos y las utilidades del experimento son locales.

### Memoria para videos RGB

En `iniciar_vm`, el selector **Memoria** junto a **Modo** se aplica a la pestaña activa. Deje **Automática** para que las pilas grandes se procesen por bloques. **Bloques · 4 MiB** y **Bloques · 16 MiB** fuerzan la ruta con archivos temporales. **En RAM** conserva las pilas completas. La barra de estado indica la decisión efectiva al terminar. El registro de rendimiento y los parámetros del video conservan esa decisión. El comparador de tres métodos utiliza el modo automático.

| Modo | EVM | PVM | Riesz |
| --- | --- | --- | --- |
| Movimiento | Ideal por bloques. Butterworth e IIR cuadro a cuadro | FIR Hamming, Butterworth e IIR por bloques | Butterworth pasabanda cuadro a cuadro |
| Color I/Q e intensidad Y | Ideal por bloques, también BVMF y Jerk-Aware en Y | Ideal por bloques | Ideal por bloques |

Guided Filter y GDGIF conservan la estrategia del motor base donde están disponibles. En movimiento, BVMF, Jerk-Aware y Handheld de PVM usan su propio procesamiento en RAM. La interfaz lo indica en lugar del selector. Los modos cuadro a cuadro mantienen el estado entre imágenes.

El tamaño de bloque es una cuota para series temporales de coeficientes. El proceso también necesita memoria para los cuadros, las pirámides, los filtros y el espacio de trabajo de MATLAB. La gestión de memoria conserva el muestreo, la duración y la resolución elegidos. El botón **Reducir video** permite editar explícitamente el clip. [Detalles y llamadas de MATLAB](GestionProcesamiento/README.md) · [Pruebas RGB](../Reportes/PruebasVM/GestionProcesamiento/ProtocoloRGB.md).

### Reducir un video antes de magnificar

Al abrir la ventana o elegir un video, se proponen **los primeros 15 s**, un **ancho máximo de 480 px**, **calidad 95** y **MP4/H.264**. Si el video es más corto o estrecho, se respetan sus límites. **Restablecer valores** recupera estos ajustes sin cambiar el archivo elegido ni la carpeta de destino.

1. Abra la pestaña EVM, PVM o Riesz y pulse **Reducir video** en la cabecera. Puede usar la entrada actual o elegir otro archivo dentro de la ventana.
2. Indique **Inicio (s)** y **Fin (s)** en el reloj de reproducción. Para conservar los primeros 5 segundos, escriba 0 y 5. Para extraer del segundo 12 al 17, escriba 12 y 17. **Hasta el final** incluye el resto del video.
3. Ajuste **Ancho máx. (px)**. Se conserva la proporción con redondeo a dimensiones pares. Use **Ancho original** para hacer solo el recorte temporal.
4. Pulse **Guardar y usar** para cargar el clip en la pestaña activa o **Solo guardar** para conservar la entrada actual. La carpeta inicial es `resultados/Videos_reducidos/`. Puede cambiarla. Los nombres terminan en `_reducido` y se numeran si ya existen.

Para ahorrar RAM, acorte el tramo o reduzca el ancho. La estimación compara los cuadros RGB de 8 bits por canal sin comprimir. Cada algoritmo necesita memoria adicional. La calidad (95 inicialmente) afecta al archivo en disco. MP4/H.264 y AVI/MJPEG aplican compresión con pérdida y omiten el audio. Conserve el original para validar los resultados.

El [reductor](interfaz_y_evaluacion/vmmReducirVideo.m) lee y escribe un cuadro a la vez. Avanza secuencialmente hasta el inicio y conserva cuadros completos consecutivos a los fps nominales del archivo. En videos con tasa variable, los tiempos son aproximados. Compruebe **F_s** antes de magnificar, especialmente en cámara lenta. Si reduce la entrada actual, se mantiene su frecuencia de captura configurada. Al cambiar de entrada, vuelva a seleccionar la ROI de Handheld.

### Reducir el ruido de cámara antes de magnificar

En el procesador, elija **EVM**, **PVM** o **Riesz**. En **Complementos**, marque **Reducir ruido ISO**, seleccione el perfil y pulse **Ejecutar**. Puede usarlo en **Movimiento** y en **Color** (I/Q o Y). Para volver a la entrada original, desmarque la casilla y vuelva a ejecutar. Cada pestaña empieza con la opción desactivada y conserva su propia selección.

- **Video · Jin (2025)** es el perfil inicial al activar la casilla. El [filtro de video](interfaz_y_evaluacion/vmmVideoISO.m) estima el ruido en el primer cuadro. Para cada instante alinea hasta dos cuadros anteriores y dos posteriores, los combina mediante Wiener y aplica un filtrado bilateral a tres escalas. La [adaptación de Jin et al.](COMPLEMENTOS.md#preprocesamiento-de-ruido-iso) usa Farnebäck y parámetros estadísticos locales. Requiere Image Processing Toolbox y Computer Vision Toolbox. No lee el ISO de la cámara.
- **Foto · Rabie (2004)** conserva el [filtro híbrido HM-ACWMF](interfaz_y_evaluacion/vmmRabieISO.m) por cuadro con el perfil fotográfico a ISO 6400 de [Rabie, figuras 8 y 9](https://www.cs.toronto.edu/~tamer/papers/Rabie_JEI_13%282%29_264_277_April_04.pdf#page=9).
- **Wiener · Suave**, **Medio** y **Fuerte** conservan el [filtro anterior](interfaz_y_evaluacion/vmmDenoiseISO.m) con ventanas de 3 × 3 por canal RGB y desviaciones de ruido de 3, 6 y 10 niveles sobre 255. Son ajustes manuales.

La fusión temporal puede atenuar micromovimientos o cambios de color que se quieren magnificar. Antes de interpretar una medición, compare la amplitud y la frecuencia en la misma región del clip con la casilla activada y desactivada. Mantenga el mismo perfil para comparar los tres algoritmos.

Con la casilla activa, el [preprocesador](interfaz_y_evaluacion/vmmPreprocesarISO.m) entrega al motor un AVI temporal sin compresión. Mantiene los cuadros en orden, la resolución y los FPS nominales. La vista izquierda y el registro de origen conservan el archivo seleccionado. Reserve unos 3 bytes por píxel y cuadro de espacio temporal adicional (unos 1,87 GB para 300 cuadros de 1920 × 1080). Este paso se contabiliza en **Otros**. La etiqueta identifica el perfil con `Jin2025Adapt`, `Rabie2004` o `DenoiseISO` y su σ para Wiener. La ficha JSON y los parámetros del registro incluyen `denoise` solo cuando se aplicó. El comparador por lotes y las pilas Y16 mantienen su tratamiento habitual.

### Magnificar el video

El [protocolo de verificación](../Reportes/PruebasVM/README.md) distingue las pruebas actuales de la comparativa histórica de 36 combinaciones.

1. Elija una pestaña y seleccione el video. Verifique la frecuencia de captura **F_s**. En **Modo** seleccione **Movimiento** o **Color**. En Color también se elige **Canal**.
2. **Base** identifica la referencia en movimiento. En **Filtro temporal**, EVM abre con diferencia de Butterworth y PVM con FIR Hamming. Riesz tiene un Butterworth pasabanda fijo. En **Color** se muestra la adaptación del proyecto al canal seleccionado.
3. Ajuste los cortes de cada pestaña de forma independiente. Las frecuencias deben cumplir 0 < f inferior < f superior < F_s/2. Para la diferencia de IIR de EVM se introducen r1 y r2 en lugar de Hz.
4. Use el cuadro **Complementos** para activar una variante compatible y ajustar sus parámetros. Guided Filter y GDGIF conservan el filtro base. BVMF, Jerk-Aware y Handheld emplean filtrado propio. Mientras estén activos el selector temporal indica esa excepción. Al quitar el complemento se recupera el filtro elegido.
5. Procese y revise la vista previa. En las pestañas individuales, **Guardar resultado** conserva el AVI, la etiqueta, los parámetros JSON y el registro CSV correspondientes a la ejecución aunque después cambie la selección.

| Movimiento | Filtros del código de los autores | Señal filtrada |
|---|---|---|
| EVM | Ideal, diferencia de Butterworth o diferencia de IIR | Intensidad por nivel laplaciano |
| PVM | FIR con ventana Hamming, diferencia de Butterworth o diferencia de IIR | Variación de fase por escala y orientación |
| Riesz | Butterworth pasabanda | Fase acumulada en X e Y |

**EVM.** La figura 9 de [Wu et al. (2012)](https://people.csail.mit.edu/mrub/evm/) describe filtros ideales por DCT. El [código MATLAB de referencia](../Algoritmos/vidmag-master/Linear/ideal_bandpassing.m) usa FFT. Se conserva la máscara simétrica de la tesis. El [script de reproducción de 2012](../Algoritmos/vidmag-master/reproduceResultsSiggraph12.m) incluye la diferencia de pasabajos Butterworth y la de IIR con coeficientes directos, además del ideal en pirámide laplaciana y en color con reducción gaussiana.

**PVM.** [Wadhwa et al. (2013)](https://people.csail.mit.edu/nwadhwa/phase-video/) filtran temporalmente la fase para aislar movimiento. El [script de reproducción de 2013](../Algoritmos/vidmag-master/reproduceResultsSiggraph13.m) usa `FIRWindowBP`, `differenceOfButterworths` y `differenceOfIIR`. Se mantienen las correcciones numéricas de la tesis para centrar el FIR, normalizar los cortes de Butterworth respecto a Nyquist y convertir los cortes en Hz a coeficientes IIR. En el ejemplo *baby* del script original se suministran coeficientes directamente. Los resultados locales pueden diferir de los de ese script. La magnificación de amplitud para color es una extensión del proyecto.

**Riesz en movimiento** sigue el [pseudocódigo de Wadhwa et al. (2014)](https://people.csail.mit.edu/nwadhwa/riesz-pyramid/pseudocode.pdf#page=1). Se aplica `butter(1,[fl fh]/(Fs/2),'bandpass')` a las dos componentes de la fase acumulada, con dos registros por componente. El suavizado gaussiano se pondera por amplitud. El procesamiento avanza cuadro a cuadro en una sola lectura del video.

**Riesz en color** es una adaptación. [Fontanari y Oliveira (2021, sección 4)](https://www.inf.ufrgs.br/~oliveira/pubs_files/MCM_Riesz/Fontanari_Oliveira_Simultaneous_Motion_and_Intensity_Magnification_low_res.pdf#page=7) describen el filtrado temporal de las amplitudes y del residuo. El proyecto emplea un pasabanda ideal fijo por FFT sobre I/Q o Y. La elección de la FFT es local.

| Señal que desea amplificar | Algoritmo | Opciones de Color | Medida sugerida en el evaluador |
|---|---|---|---|
| Crominancia I/Q | EVM, PVM y Riesz | Ideal por FFT. Guided Filter opcional | G − R para una variación entre verde y rojo |
| Luminancia Y | EVM, PVM y Riesz | Ideal por FFT. Guided Filter opcional | Intensidad |
| Luminancia Y | EVM | BVMF o Jerk-Aware con frecuencia objetivo | Intensidad |

En **Guided Filter**, cada canal original guía el filtrado espacial de su propio incremento después del filtrado temporal y de reconstruirlo al tamaño del cuadro. Ajuste el radio en píxeles y ε en unidades del canal normalizado al cuadrado. El filtro conserva la señal original y modifica el incremento que se suma a ella.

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

En modo Color, PVM y Riesz modifican las amplitudes de las bandas y el residuo pasabajos del canal elegido, conservando las fases espaciales del cuadro. I/Q sigue siendo el valor inicial. La [revisión metodológica de la encuesta](../Data/resultados/EncuentaFinal/REVISION_METODOLOGICA_WEB.md) describe las cuatro escenas de cada bloque. Para imágenes monocromas elija **Ideal · Y** o **Guided Filter · Y**. En ambos casos se modifica el brillo. Las rutas de Movimiento procesan una magnitud distinta.

Entorno de referencia: MATLAB R2024a, Image Processing Toolbox y Signal Processing Toolbox. El iniciador configura las rutas locales para la sesión. Las primitivas de matlabPyrTools de esta versión están implementadas en MATLAB. Para depurar, sitúe un punto de interrupción en la función de interés antes de pulsar **Ejecutar**. Por ejemplo, tras abrir la interfaz:

```matlab
which phaseAmplify -all
dbstop in vmmGuidedFilter2D
```

En la pestaña **PVM · Fase**, seleccione **Guided Filter 2D** en **Complementos** para pasar por ese punto. La primera ruta que muestre `which` debe pertenecer a esta carpeta.

| Pestaña | Perfil de referencia en Movimiento |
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

Cada nueva ejecución instrumentada conserva las 57 columnas anteriores y añade 71 para un total de 128. Junto a **Algoritmo**, los campos **Complemento** y **Nombre_Complemento** registran **No** y **Ninguno** para la configuración base, incluso si se elige un filtro temporal convencional. Con un complemento se registra **Sí** y el nombre correspondiente (Guided Filter 2D, GDGIF, BVMF, Jerk-Aware o Handheld). Los campos proceden de los parámetros de la ejecución, aunque se cambien los controles después de procesar.

**Filtro_Temporal** identifica el filtro aplicado. El registro distingue la diferencia de dos Butterworth pasabajos de EVM y PVM del Butterworth pasabanda de Riesz. Guided Filter 2D y GDGIF conservan el filtro temporal seleccionado. Handheld usa Jerk-Aware antes de la reconstrucción RGOMP. El prefijo «Común» solo corresponde a registros históricos.

**Tipo_Magnificacion** indica **Movimiento** o **Color**. El modo Color incluye luminancia Y y crominancia I/Q. El campo **Tipo_Video** sigue identificando si la entrada es sintética o real.

El registro inicial es `resultados/Resultados_Evaluacion/Rendimiento_por_ejecucion_v2.csv`. Si el archivo activo tiene 32, 33, 34, 36 o 57 columnas, el programa lo conserva e inicia la siguiente versión. Para consultar un registro anterior, indique su ruta en `resumir_rendimiento(ruta)`.

### CPU y RAM por etapa

El [cronómetro](interfaz_y_evaluacion/vmmCronometro.m) del procesador y del lote comparte las lecturas de frontera entre dos visitas consecutivas. Cada llamada sin argumentos devuelve el cambio de etapa, el cierre, el muestreo de progreso y el reloj. La llamada con un reloj externo conserva el modo de solo tiempos. Los CSV antiguos se leen con su esquema original. El [registro vertical](../Data/Mediciones3/AlgorritmoVM/Resultados_Evaluacion/Recursos_por_etapa.csv) y la hoja **Etapas** facilitan el análisis por método y etapa. Las columnas del registro horizontal se forman sustituyendo `X` por el nombre de la etapa.

| Columna | Lectura e interpretación |
|---|---|
| `Tiempo_CPU_X_s` | Suma de los incrementos de CPU del proceso MATLAB en cada visita, obtenidos mediante `getProcessCpuTime` de la JVM. |
| `CPU_Promedio_X_pct` | 100 × CPU acumulada de la etapa / (tiempo de pared de la etapa × procesadores lógicos). La resolución del contador puede producir ceros o valores superiores al 100 % en intervalos breves. |
| `RAM_PrimeraEntrada_X_MiB` | Memoria residente del proceso al entrar por primera vez, medida con `System.Environment.WorkingSet` en Windows. |
| `RAM_Maxima_X_MiB` | Máximo observado en límites de etapa y avisos de progreso separados al menos 0,25 s de la última muestra. Incluye memoria retenida. Los máximos no se suman. |
| `RAM_AumentoMaximoVisita_X_MiB` | Mayor aumento observado respecto de la entrada de la propia visita. Puede omitir picos entre lecturas. |
| `Muestras_RAM_X` y `Visitas_X` | Muestras y número de intervalos. Una frontera cuenta para ambas etapas y una vez en el total. Cero visitas deja los recursos ausentes, con NaN en MATLAB y null en JSON. |
| `Tiempo_Muestreo_s` | Tiempo observado dentro del reloj en el registro de transiciones y las lecturas de progreso. Está incluido en el total. |

Los campos de `stageResources` en JSON corresponden a las [columnas del CSV](interfaz_y_evaluacion/vmmCamposRecursos.m). La suma de segundos de CPU de las etapas ejecutadas reproduce la CPU total. El máximo de los picos reproduce la RAM máxima de la ejecución. El porcentaje de CPU se pondera por la duración de cada etapa.

### Qué etapa explica una diferencia de tiempo

El [cronómetro](interfaz_y_evaluacion/vmmCronometro.m) reparte `Tiempo_Procesamiento_s` entre diez etapas. Cada cambio de etapa termina la anterior. Se suman todas las visitas, incluso al volver a analizar la misma banda. El CSV añade `Tiempo_<etapa>_s`, `Porcentaje_<etapa>` sobre el total y `Etapa_Interna_Dominante`. El JSON conserva los segundos en `stageSeconds`. Un cero indica que la ruta instrumentada no dedicó un intervalo separado a esa operación. Si falta el desglose, los tiempos se consideran ausentes. No se pueden recuperar del porcentaje de avance de la interfaz.

| Etapa | EVM | PVM | Riesz |
| --- | --- | --- | --- |
| Descomposicion | Pirámide laplaciana YIQ | FFT espacial, filtros orientados y cada extracción de banda | Pirámide real y dos componentes por nivel |
| FaseAmplitud | Se usa la intensidad directamente | Fase respecto al primer cuadro | Diferencias respecto al cuadro anterior y acumulación en dos ejes |
| FiltradoTemporal | Ideal sobre la pila o diferencia de pasabajos por cuadro | Filtro por subbanda | Butterworth pasabanda en fase X/Y para movimiento e ideal FFT para color |
| Suavizado | Sin etapa separada | Ponderación por amplitud con σ positivo | Ponderación por amplitud de ambas componentes |
| Amplificacion | Ganancia por escala | Corrección de fase compleja | Desplazamiento de la banda real |
| Complemento | Guiado o pesos adicionales | Guiado, GDGIF, pesos, propagación o recuperación RGOMP | Guiado |
| Reconstruccion | Síntesis laplaciana y suma | Acumulación espectral e inversa | Síntesis de la pirámide modificada |

En **Color**, la reducción espacial cuenta en descomposición. EVM filtra intensidades y las otras familias filtran amplitudes y residuo. Las convoluciones temporales de BVMF y Jerk-Aware cuentan en filtrado. La columna de complemento recoge operaciones específicas adicionales. Su valor por sí solo no mide la diferencia entre activar y desactivar una variante.

Las tres categorías externas son **Lectura** (apertura, decodificación, relecturas y preparación de canales), **Escritura** (video temporal incluido su cierre y traslado) y **Otros** (preparación general y progreso). El reloj incluye el coste de las marcas y del muestreo en los intervalos donde se realizan. La etiqueta, el guardado definitivo y el recuento posterior quedan fuera. Las llamadas directas a los algoritmos admiten omitir las marcas.

En MATLAB, tras guardar ejecuciones comparables, consulte los índices y elija dos filas del mismo video completo, modo, canal y equipo. Para comparar el costo a calidad equivalente, compruebe también los parámetros y la ganancia observada. Los índices 1 y 2 son ilustrativos.

```matlab
S = resumir_rendimiento();
disp(S(:,{'Algoritmo','Video','Parametros','Ejecuciones','Tiempo_Procesamiento_s_Media'}))
[D,diferenciaTotal] = comparar_etapas(S,1,2);
disp(D)
```

[comparar_etapas](interfaz_y_evaluacion/comparar_etapas.m) ordena las diferencias de medias en segundos de mayor a menor. Si A tarda más, el mayor valor positivo con `Interna=true` identifica la principal contribución interna. Revise también las tres categorías externas y los valores negativos que compensan el exceso. La suma coincide con la media total de A menos la de B. El [resumen](interfaz_y_evaluacion/resumir_rendimiento.m) incluye el número de medidas válidas, la media y la desviación estándar muestral por etapa. El protocolo de rendimiento prevé cinco repeticiones por configuración.

### Evaluación de videos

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

**Procedencia.** El procesador integra el registro y el evaluador de la rama Evaluación de Tesis3 con el Guided Filter escalar de la rama Filtros. Los JSON identifican el código como `AlgorritmoVM-1` y conservan el esquema de lectura de Tesis3. La base lineal procede de Wu et al. (2012), la de fase de Wadhwa et al. (2013) y la pirámide de Riesz de Wadhwa et al. (2014, DOI 10.1109/ICCPHOT.2014.6831820). El filtro guiado escalar sigue a He, Sun y Tang. Se conservan los créditos en las funciones originales, el README de matlabPyrTools de Eero Simoncelli y la licencia del código lineal en `EVM/LICENSE_Linear.pdf`.
