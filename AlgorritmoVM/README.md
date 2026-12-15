# AlgorritmoVM · Magnificación de video en MATLAB

Abra esta carpeta como directorio actual de MATLAB. El mismo procesador permite elegir el algoritmo, configurar filtros y medir rendimiento. El evaluador también puede abrirse desde el botón de la interfaz.

```matlab
iniciar_vm                 % Procesar un video
iniciar_vm('evaluar')      % Comparar videos y generar gráficas
```

Los modos cromáticos de PVM y Riesz están disponibles desde MATLAB para procesar un clip RGB completo. La función recibe el método, el AVI de entrada, la ruta de salida, la ganancia añadida, los dos cortes en Hz y la frecuencia de muestreo. Por ejemplo, para una señal de 1,2 Hz a 30 fps:

```matlab
addpath('interfaz_y_evaluacion')
magnificarColorPiramide('PVM', entrada, salidaPVM, 10, 0.9, 2.3, 30)
magnificarColorPiramide('Riesz', entrada, salidaRiesz, 10, 0.9, 2.3, 30)
```

Ambas variantes modifican las amplitudes cromáticas y el residuo pasabajos y conservan las fases del cuadro. El [protocolo de las cuatro escenas](../Data/resultados/encuesta/metodos_color.md) detalla las adaptaciones y sus controles.

Entorno de referencia: MATLAB R2024a, Image Processing Toolbox y Signal Processing Toolbox. El iniciador configura las rutas locales para la sesión. Las primitivas de matlabPyrTools de esta versión están implementadas en MATLAB. Para depurar, sitúe un punto de interrupción en la función de interés antes de pulsar **Ejecutar**. Por ejemplo, tras abrir la interfaz:

```matlab
which phaseAmplify -all
dbstop in vmmGuidedFilter2D
```

En la pestaña **PVM · Fase**, seleccione **Guided Filter 2D** en **Filtro o variante** para pasar por ese punto. La primera ruta que muestre `which` debe pertenecer a esta carpeta.

| Pestaña | Selección de filtrado |
|---|---|
| **EVM · Intensidad** | Elija Ideal o Butterworth y ajuste la banda en Hz. Para IIR, ajuste los coeficientes r1 y r2. |
| **PVM · Fase** | Elija PVM original, Guided Filter 2D, GDGIF por escala, Bilateral (BVMF), Jerk-Aware o Handheld (RGOMP). La interfaz muestra los parámetros de la opción activa. PVM original, Guided Filter y GDGIF también permiten elegir el filtro temporal. |
| **Riesz · Pirámide** | Ajuste la banda del Butterworth y la desviación estándar σ del suavizado espacial en píxeles de cada nivel. El valor inicial de σ es 2. |

En **EVM** y **Riesz**, la casilla **Guided Filter 2D** está desactivada al abrir el procesador. Al activarla aparecen el **radio** (entero positivo, inicialmente 4 píxeles) y **ε** (positivo, inicialmente 0,01 para luminancia normalizada). El filtro se aplica por cuadro al incremento de luminancia antes de recombinar el color. En Riesz, el radio se mide en el cuadro reconstruido, independientemente del σ de cada escala. Al guardar, el nombre y la etiqueta identifican el complemento como `GF2D`, junto con el radio y ε. Cada familia incluye su operador local para depurarla por separado.

| Para depurar | Dónde empezar |
|---|---|
| Selección de video, parámetros, previsualización y guardado | `interfaz_y_evaluacion/gui_magnification.m` |
| EVM (magnificación euleriana lineal) | [EVM/](EVM/): amplificación con filtros ideal, Butterworth e IIR y construcción de pirámides. |
| PVM (magnificación basada en fase) | [PVM/phaseAmplify.m](PVM/phaseAmplify.m); filtros temporales en `PVM/Filters/` y pirámide orientable en `PVM/pyrToolsExt/`. |
| Riesz | [Riesz/rieszMagnifyVideo.m](Riesz/rieszMagnifyVideo.m); inicialización y procesamiento por cuadro en la misma carpeta y auxiliares en `Riesz/private/`. |
| Guided Filter 2D, GDGIF, BVMF, Jerk-Aware y Handheld | [PVM/metodos/](PVM/metodos/); los filtros guiados están en `common/`. |
| Bibliotecas por algoritmo | [EVM/matlabPyrTools/](EVM/matlabPyrTools/) y [PVM/matlabPyrTools/](PVM/matlabPyrTools/) contienen copias independientes. Cada familia tiene sus auxiliares en `Util/` o, en Riesz, en `private/`. |
| Utilidades originales de vidmag | [utilidades_vidmag/Util/](utilidades_vidmag/Util/): máscara de imagen, indicador de progreso, conversión RGB a luminancia y escritura de video. La interfaz carga las funciones de las carpetas de cada algoritmo. |
| Registro por ejecución y estadísticas | `interfaz_y_evaluacion/vmmBatchClass.m`, `interfaz_y_evaluacion/resumir_rendimiento.m` y el callback de guardado |
| Evaluación de videos y diez familias de gráficas | `interfaz_y_evaluacion/gui_evaluacion_videos.m` y `interfaz_y_evaluacion/analisis/` |

**Depuración por separado.** En una sesión nueva, abra la carpeta de la familia elegida como directorio actual y ejecute `addpath(genpath(pwd))`. Puede llamar directamente a sus funciones. En la interfaz unificada, al pulsar Ejecutar se activa la copia de matlabPyrTools de la familia seleccionada. Las ediciones que haga en una copia afectan sólo a esa familia.

**Procesamiento.** Abra un video propio, confirme la frecuencia de captura, seleccione algoritmo y parámetros y ejecute la vista previa. **Guardar resultado** conserva el AVI etiquetado, los parámetros en JSON y el registro de rendimiento en `resultados/`, dentro de esta carpeta. El Excel es opcional. Tras guardar, `resumir_rendimiento()` agrupa las ejecuciones del CSV v2 de este proyecto.

**Evaluación.** Seleccione el original, una o más salidas y la misma región de interés. Para medir desplazamiento elija el eje X o Y. Para estudiar brillo elija intensidad. Una referencia ideal permite calcular métricas de error. Use **Exportar** para conservar tablas, gráficas y configuración en el destino elegido.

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

La prueba acotada `testVibrationPlots` contrasta la PSD con `pwelch`, revisa potencia, ganancia, valores ausentes, diez gráficas y exportación usando señales analíticas en memoria. No genera ni decodifica videos. Está en `interfaz_y_evaluacion/analisis/tests/` y puede recibir un destino nuevo para conservar sus artefactos de prueba.

**Procedencia.** El procesador integra el registro y el evaluador de la rama Evaluación de Tesis3 con el Guided Filter escalar de la rama Filtros. Los JSON identifican el código como `AlgorritmoVM-1` y conservan el esquema de lectura de Tesis3. La base lineal procede de Wu et al. (2012), la de fase de Wadhwa et al. (2013) y la pirámide de Riesz de Wadhwa et al. (2014, DOI 10.1109/ICCPHOT.2014.6831820). El filtro guiado escalar sigue a He, Sun y Tang. Se conservan los créditos en las funciones originales, el README de matlabPyrTools de Eero Simoncelli y la licencia del código lineal en `EVM/LICENSE_Linear.pdf`.
