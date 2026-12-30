# Comparación de los cuatro sintéticos de la encuesta

El [índice común](../../../Data/ComparacionFPS/00_Inicio.html) permite abrir los 24 montajes por escena y α. Los [12 montajes del control](../../../Data/ComparacionFPS/SinteticosFPSControl/Comparativos/index.html) se identifican por el rótulo «Originales MJ2». Consultar [MONTAJES.md](MONTAJES.md) para elegir la corrida y verificar las fuentes.

Para estudiar el efecto de los fps con originales codificados de la misma forma, consultar el [control sin pérdidas](../../../Data/resultados/SinteticosFPSControl/informe.html) y su [protocolo](Control/PROTOCOLO.md). La comparación que sigue conserva las entradas históricas MP4 de 30 fps y AVI de 1000 fps.

Los [doce montajes sincronizados](../../../Data/resultados/SinteticosFPS/Comparativos/index.html) reúnen las dos tasas y las cuatro vistas para cada escena y α. El [análisis técnico](../../../Data/resultados/SinteticosFPS/Comparativos/Analisis_1000fps.pdf) separa la ganancia, el ajuste, el cambio respecto al original y el costo. El [protocolo de montaje](MONTAJES.md) documenta los índices de reproducción, el control de los paneles y la generación del visor.

El alcance final incluye solo O01, O02, O05 y O06. Los CSV derivados y el informe se limitan a esas escenas. El plan inicial conserva la procedencia de las 26 entradas examinadas antes de la aclaración.

Abrir el [informe local](../../../Data/resultados/SinteticosFPS/informe.html) para filtrar por método, tipo de señal y α. Recargar después de que se cierre una familia. Las ganancias enlazan los AVI correspondientes. La reproducción a 1000 fps puede omitir cuadros en pantalla. El análisis utiliza el reloj del archivo.

El [protocolo](PROTOCOLO.md) fija las bandas y los controles. El [plan](../../../Data/resultados/SinteticosFPS/plan.csv) identifica los 26 originales con rutas relativas a Data. Las cifras del [detalle por video](../../../Data/resultados/SinteticosFPS/metricas.csv), los [pares](../../../Data/resultados/SinteticosFPS/comparacion.csv) y el [resumen](../../../Data/resultados/SinteticosFPS/resumen.csv) se actualizan tras la lectura. Una pareja requiere dos salidas del mismo método, escena y α. La columna cambio_pct usa 100 × (G1000 − G30) / G30. Las medianas de diferencias se calculan sobre pares, por lo que pueden diferir de la resta de medianas.

Los centros se miden en px. Los indicadores de gris de malla, disco con ruido y QA miden niveles digitales en un borde o un anillo. Una saturación, un borde deformado o un desplazamiento grande pueden alterar la relación de esos niveles con el movimiento. La fracción extremos_pct usa el canal de medida completo en niveles ≤1 o ≥254. El fondo de 10 × 10 se usa como control fotométrico local, sin asumir que carezca de movimiento. Los campos de ajuste sin seguimiento quedan vacíos. Un cambio del residuo puede incluir armónicos, otras componentes y transitorios.

## Cómo se ejecuta

La carpeta de una escena separa 30 y 1000. En cada tasa, Entrada.json corresponde a la señal original. Cada AVI se identifica por método e incremento. El JSON homónimo marca la lectura correcta. La ruta en el JSON identifica el equipo de ejecución. El CSV enlaza rutas relativas a Data.

- [avi.py](avi.py) preparó el plan a partir del inventario y confirmó todas las coincidencias temporales de los MJPEG sin ruido. Comprueba longitud, índices y contenido codificado de cada periodo. El cierre de las salidas periódicas escribe los mismos datos MJPEG en los instantes equivalentes y reconstruye los índices de MATLAB. Se comprueban de nuevo las cabeceras, los bytes y el último cuadro decodificado. El número de cuadros decodificados para la serie antes de aprovechar la periodicidad figura en lecturas.
- [EVM](evmFPS.m) proyecta Y sobre las frecuencias del filtro ideal y aplica la pirámide lineal a los coeficientes, siguiendo [evm1080](../Camara1080/evm1080.m). [PVM](pvmFPS.m) usa los filtros de octava de la aplicación y organiza la fase en grupos de 25 cuadros solo para E/S. Aplica el FIR sobre series completas. Para un periodo de P cuadros que se repite N/P veces, la DFT de la secuencia larga tiene soporte en múltiplos de N/P. Se aplica la respuesta del FIR de longitud global en esos índices. El control de la respuesta se hace contra FIRWindowBP.
- [Riesz](rieszFPS.m) conserva todos los estados del Butterworth causal. [rieszProcessAlphas](../../../AlgorritmoVM/Riesz/rieszProcessAlphas.m) comparte la descomposición y los estados, y reconstruye cada α individualmente. Compara el resultado con rieszProcessFrame en los cuadros 2 y ⌊N/3⌋. [Color](colorFPS.m) invoca magnificarColorPiramide con los canales y la banda del plan. PeriodoVerificado es un límite opcional de lectura para el filtro ideal de esta corrida.
- [medirFPS](medirFPS.m) mide la DFT y el ajuste sinusoidal. [informe.py](informe.py) solo incluye mediciones cerradas. Los tiempos de grupo incluyen trabajo compartido. No permiten comparar el tiempo independiente de las tres ganancias.

## Continuidad

El controlador [cola.py](cola.py) se usa con Python local y una sesión de MATLAB R2024a, desde la raíz del proyecto. No iniciar otra cola durante una ejecución. Revisar los procesos, los últimos archivos lote_*.log y lote_*.err y el espacio de TEMP. El archivo PAUSA en la carpeta de resultados solicita parar entre grupos. No hay inicio automático tras un reinicio.

La comparación solicitada está cerrada. No reanudar la cola ampliada. Se mantuvo la marca PAUSA y se retiraron las nueve carpetas de resultados ajenas a la encuesta, incluidos los tres AVI incompletos del rectángulo. Para verificar los JSON y actualizar los CSV y el informe sin ejecutar MATLAB, usar `python -B Reportes/PruebasVM/SinteticosFPS/informe.py --final`. El cierre requiere 72 salidas, 370 800 cuadros y 36 pares.
