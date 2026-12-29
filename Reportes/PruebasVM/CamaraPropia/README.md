# Cámara propia · estructura de tres niveles

- [Informe y visor](../../../Data/resultados/CamaraPropia/informe.html) con los AVI individuales, trípticos MP4 y mediciones por caso.
- [Protocolo](PROTOCOLO.md) con las decisiones anteriores a la corrida y las comprobaciones incorporadas después.
- [Inventario de la campaña](../../../Data/resultados/CamaraPropia/inventario.csv), [resultados](../../../Data/resultados/CamaraPropia/metricas.csv), [contraste con Wiener](../../../Data/resultados/CamaraPropia/wiener.csv), [banda baja](../../../Data/resultados/CamaraPropia/banda_baja.csv) y [submuestreo](../../../Data/resultados/CamaraPropia/submuestreo.csv).

## Cómo leer los resultados

Los nombres C seguidos de cuatro cifras corresponden a originales Sony. El sufijo T identifica sus recortes. M y dos cifras corresponden a los recortes de celular. Coincidir en número no demuestra que las dos cámaras empezaran al mismo tiempo ni que observaran exactamente el mismo estímulo. El celular usa los tiempos de presentación como aproximación uniforme. Un cambio de velocidad realizado al editar alteraría la escala física de sus frecuencias.

Cada carpeta de resultados conserva el plan del caso y los AVI decodificados durante la medición. Los archivos sin prefijo corresponden al control base. W_ identifica Wiener antes de magnificar y B_ la exploración a baja frecuencia de C0093. El filtro de cada método se mantiene activo en ambas condiciones. Los controles de entrada se guardan como señales, sin duplicar el video. Los trípticos muestran EVM, PVM y Riesz de izquierda a derecha. Las tablas de amplitud y ganancia proceden de los AVI individuales.

### Campos principales

| Campo | Interpretación |
|---|---|
| fps_serie, fps_lector, fps_media_stts | Inverso del intervalo mediano de presentación, lectura de VideoReader y promedio obtenido por suma de duraciones de las muestras. Pueden diferir por el primer intervalo abreviado y por temporización del contenedor. |
| fs_analisis, fs_Hz | Reloj empleado en el filtro y en las señales. En recortes C se infiere la captura por alineación, en celular es el reloj de presentación. |
| iguales_malla | Pares consecutivos iguales en una malla de 192 × 108 muestras de verde. No acredita identidad de todos los píxeles. |
| x, refX, y, refY | Posiciones relativas en píxeles del plano reducido de 128 × 128, en las regiones superior e inferior. X crece a la derecha, Y hacia abajo. |
| varFondo, varPaso | Cuadrados medios del residuo fotométrico de pared y de su primera diferencia dividida por √2. El primer paso es desconocido. |
| f0_Hz, pico_Hz, pico_amplio_Hz | Frecuencia de ajuste común, máximo restringido de cada señal y máximo local de mayor amplitud entre 0 y Nyquist. La selección se realizó en entrada. |
| amplitud_px, ganancia, cambio_fase_grados | Amplitud pico, cociente respecto a entrada base y diferencia de fase envuelta en [−180°,180°) a f0. Se ajustan constante, pendiente, seno y coseno. |
| diferencial_px | Amplitud de la diferencia de posiciones superior menos inferior. No se restan los módulos de las amplitudes. |
| amplitud_fc_px, ganancia_fc, fc_en_banda | Medidas de control a la frecuencia del pico amplio de entrada. Menos de dos ciclos impiden separar con seguridad una oscilación de la deriva. |
| arm_res_dB | 20 log10 de la amplitud dividida por √2 y por el RMS del residuo. Es una medida del ajuste monofrecuencial y puede penalizar movimiento real a otras frecuencias. |
| seg_motor, seg_pre, fps_motor | Segundos de motor con E/S, segundos de preprocesamiento compartido y cuadros procesados por segundo. Contar seg_pre una vez por toma filtrada. |
| energia_desde_nyquist_pct | Energía de la serie detrendida de entrada eliminada por la máscara antialias periódica. Puede contener ruido, fugas espectrales, cambios de iluminación y movimiento. |

## Trazabilidad del cálculo

La inspección y los motores se ejecutan desde la raíz en MATLAB R2024a. Se utilizó un hilo de cálculo para los motores. La preparación de tablas usa Python y NumPy locales. Los programas de generación esperan un destino libre o retoman únicamente un caso incompleto. Para futuras campañas se debe asignar un destino nuevo y revisar los parámetros según las entradas. La verificación final es de lectura.

1. [inspeccionarCamara](inspeccionarCamara.m) cuenta cuadros y busca el desfase que minimiza el error cuadrático de firmas verdes en bloques de 32 × 18. Compara cada recorte con todos los tramos contiguos de igual longitud del original correspondiente. [metadatos.py](metadatos.py) comprueba las tablas de las pistas y los campos disponibles en el XML y las muestras RTMD.
2. [prepararCamara](prepararCamara.m) define recorte, regiones, frecuencia y preprocesamiento a partir de la entrada. [procesarCamara](procesarCamara.m) ejecuta el lote principal sin argumentos. Con argumento 1 añade la comprobación de ruido relativo y con 2 la banda baja de C0093. [senalCamara](senalCamara.m) utiliza la plantilla de la entrada sin filtro al medir cada variante.
3. [montajesCamara](montajesCamara.m) construye los trípticos. [evaluar.py](evaluar.py) calcula las tablas. [informe.py](informe.py) aplica la plantilla local [visor.html](visor.html). [verificar.py](verificar.py) comprueba recuentos de AVI y MP4, dimensiones del AVI, amplitudes base por proyección independiente, rutas de los originales y enlaces del informe.

Los resultados corresponden a AlgorritmoVM en el estado local de esta campaña. Se mantienen separados de Tesis2, Tesis3 y los pilotos anteriores. La selección de parámetros sobre cada entrada es exploratoria. Sin referencia ideal, réplicas, sincronización ni calibración física, estas mediciones no acreditan exactitud mecánica, superioridad general ni viabilidad en tiempo real.
