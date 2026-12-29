# Protocolo previo · Videos reales y calidad de compresión igualada

## Preguntas

1. ¿Incluye el filtro ideal de EVM las dos frecuencias de corte y sus conjugadas? Repetir el caso de 1200 muestras a 24 Hz con límites 1,8 y 3 Hz. Verificar también longitudes impares, otras tasas, coseno y seno, bandas no alineadas, frecuencias inmediatamente externas, componente continua y Nyquist. Mantener sin cambios los CSV previos.
2. ¿Se acerca la señal medida a una amplificación selectiva de la banda, sin alterar el resto, al comparar los códigos de referencia y AlgorritmoVM con igual codificación? Ensayo pareado descriptivo en MATLAB R2024a. Se reutilizan los motores cotejados en [la prueba sintética](../README.md), sin complementos. No atribuir las cifras a los artículos.

## Selección y preanálisis

- Movimiento vertical en los dos fragmentos de 10 s de CAMELOT de [la guía de originales](../../../../Data/Originales/CAMELOT/Parametros_evaluacion.txt), MVI_1977 y MVI_2009. Fs = 25 Hz. Bandas locales previas 2,2–3,8 y 3,3–4,9 Hz. Picos previos de 3 y 4,1 Hz. Conservar la resolución espacial nativa en un recorte de 96 × 96. Seleccionar una ROI central de 64 × 64 antes de procesar las salidas mediante contraste vertical y concentración del movimiento en la banda prevista. Usar solo las entradas. La selección favorece movimiento detectable.
- Color en [UBFC-rPPG](../../../../Data/resultados/UBFC_15s/README.md), participantes 05 y 11. Fragmentos completos de 15 s y frecuencia de cuadros propia del AVI. Usar las mejillas ya definidas en la [ficha local](../../../../Data/Originales/UBFC-rPPG/Parametros_evaluacion.txt) y un margen hasta 96 × 96. Referencias espectrales del pulsioxímetro de 1,6 y 2 Hz con bandas 1,4–1,8 y 1,8–2,2 Hz. La selección previa favoreció señal detectable. Sin publicación de rostros ni copias de los videos.
- Recortes analíticos temporales sin escalado, compresión adicional ni cambio de orden. Verificar el contenido RGB decodificado. Eliminar los temporales al salir. Conservar solo datos numéricos. Comprobar los fps reales y la cantidad de cuadros de las entradas.

## Diseño

Movimiento con EVM ideal, diferencia de Butterworth y diferencia de IIR, y PVM FIR, diferencia de Butterworth y diferencia de IIR. α = 5, EVM λc = 16 y croma 0, r1 = 0,4 y r2 = 0,05 en EVM IIR. PVM octava y σ = 2, escala 1. Color únicamente EVM ideal, dos reducciones gaussianas, α = 4, croma 1 en los autores e I/Q en la tesis. Riesz y el color de PVM no tienen una ruta completa equiparable en estas distribuciones.

Usar Motion JPEG AVI con calidad 95 en la primera escritura de todas las salidas. Conservar los archivos de los autores sin cambios. En EVM de referencia modificar exclusivamente la configuración del escritor en memoria antes de abrirlo. En PVM usar la utilidad de escritura con calidad 95. Verificar las tablas de cuantización JPEG reales en los AVI. Incluir un control de recodificación sin magnificación. Medir los tiempos de una sola llamada con E/S, sin incluir preparación ni análisis. No inferir rendimiento general de estos tiempos.

Contrastar parámetros nominales y añadir controles con los cortes físicos equiparados para ambas diferencias de Butterworth y PVM IIR. Repetir EVM ideal con α = 0 como control de identidad. No mezclar esos controles con las comparaciones nominales.

## Métricas

Alinear por cuadro base, incluyendo el desplazamiento de un cuadro de EVM ideal laplaciano original. Comparar una ventana común que omite el primer segundo y los últimos 10 cuadros. Medir desplazamiento vertical relativo en px por registro de perfiles de luminancia y la diferencia media G − R en niveles de 8 bits en la mejilla. Verificar el rango útil del registro. Quitar tendencia lineal. Medir la ganancia RMS dentro de la banda, el cambio fuera de banda, la frecuencia dominante de la banda, el cambio de fase en la frecuencia previa y la proporción RGB en 0 o 255. Para color contrastar también el pico de 0,7 a 3 Hz con el PPG.

Usar como referencia operativa la entrada medida más α veces su proyección sobre la banda de la DFT en la ventana común. Informar RMSE temporal en la unidad de cada caso y error tras equiparar el RMS del incremento con un factor positivo, sin ajustar la fase. Informar por separado la conservación de cuadros. Esta referencia favorece al pasabanda rectangular, incluye ruido de la entrada y no representa un desplazamiento calibrado ni una amplitud fisiológica verdadera. El PPG solo aporta una referencia de frecuencia. No usar el video original como imagen ideal magnificada.

## Regiones elegidas en las entradas

Como diagnóstico adicional de E8, aplicar también la expresión de la máscara anterior y la función corregida a los mismos coeficientes laplacianos de luminancia de las dos entradas CAMELOT. Usar los 250 cuadros de los mismos recortes, comparar los índices DFT de los extremos y la norma relativa del cambio en los coeficientes de los niveles intermedios antes de amplificar. Es una prueba de la máscara en memoria, sin escritura de AVI. No mezclar este porcentaje con los errores del motor completo.

Los índices son de MATLAB, inclusivos. Los recortes de trabajo conservan 96 × 96 píxeles sin interpolación. Las regiones de medición están centradas en ellos.

| ID | Archivo de Data/Originales | Filas | Columnas | Cuadros de entrada | Ventana de medida |
|---|---|---|---|---:|---|
| M1977 | CAMELOT/MVI_1977_10s.avi | 113–176 | 273–336 | 250 | 26–240 |
| M2009 | CAMELOT/MVI_2009_10s.avi | 145–208 | 49–112 | 250 | 26–240 |
| U05 | UBFC-rPPG/UBFC_05_15s.avi | 221–236 | 388–405 | 446 | 30–436 |
| U11 | UBFC-rPPG/UBFC_11_15s.avi | 301–316 | 406–423 | 450 | 31–440 |

Para CAMELOT se recorrieron regiones cada 32 píxeles, descartando contraste vertical inferior a 4 niveles, correlación mínima inferior a 0,65 o máximos en el límite de búsqueda. La puntuación combina la amplitud de pico en la banda, la raíz de la fracción de potencia de la banda, la correlación mínima y el contraste limitado a 12 niveles. Se guardaron los cuatro primeros [candidatos](seleccion.csv) por entrada. El seguimiento correlaciona el gradiente vertical de cada cuadro con una plantilla promedio de su propia serie en desplazamientos entre −6 y 6 px. Se interpola el máximo con una parábola de tres puntos. Los desplazamientos son relativos al patrón visible en cada serie. Revisar CorrMin y Limites antes de interpretar una ganancia grande.

### Cálculo

Sean x e y las señales de entrada y salida alineadas, sin su tendencia lineal. P es la proyección real sobre los pares de índices conjugados en la banda. R es la raíz de la media cuadrática y d = y − x. En las cuatro escenas se calculan

| Campo | Definición |
|---|---|
| GananciaBanda | R(Py) / R(Px) |
| RMSE | R(d − αPx) |
| CambioFuera | R(d − Pd) |
| RMSE_normalizado | R(cd − αPx), con c = α R(Px) / R(Pd). Se omite si α = 0 o si no hay incremento en banda. |
| GananciaF0 y FaseF0_deg | Módulo y argumento del cociente de las proyecciones complejas de salida y entrada a la frecuencia previa. |
| PicoSalida_Hz | Máximo de la DFT en la banda para movimiento o en 0,7–3 Hz para color. No se interpola el pico. |
| Extremos_pct | Porcentaje de valores RGB en 0 o 255 dentro de la región medida. Puede haber extremos en la entrada. |

La resolución de la DFT de análisis se calcula con Fs dividido por el tamaño de la ventana, que difiere del empleado por los algoritmos y por la preparación del PPG. El RMSE normalizado es un diagnóstico posterior a la escritura. Puede amplificar ruido de medición cuando R(Pd) es pequeño.

### Compresión y ejecución

El [adaptador de EVM](evm_autores_q95.m) verifica la huella de la fuente local cotejada con la distribución 1.1 y evalúa su cuerpo en memoria añadiendo únicamente la propiedad Quality antes de abrir el escritor. En PVM se comprueba la igualdad de los archivos writeVideo salvo el valor predeterminado de calidad, 90 o 95. Se usa el de 95 en ambos motores. El [control de tablas JPEG](comprobar_mjpeg.m) compara los segmentos DQT de cada imagen del AVI con los del control de calidad 95 de su escena. Igualar los parámetros de compresión no implica tamaños de archivo ni errores de cuantización idénticos.

El control de cortes equivalentes duplica los argumentos de la referencia Butterworth, que usa f/Fs donde la tesis usa 2f/Fs. Para la referencia IIR de PVM, los coeficientes se calculan como √(d²+2d) − d con d = 1 − cos(2πf/Fs), y se pasan con Fs de diseño igual a uno. Se conservan los fps del video. EVM IIR recibe los dos coeficientes directos en ambas versiones. La frecuencia y banda seleccionadas constituyen el objetivo de evaluación, incluso si el filtro no acepta frecuencias en Hz.
