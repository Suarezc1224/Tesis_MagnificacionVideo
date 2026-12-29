# Comparativos de la encuesta y análisis de 1000 fps

## Protocolo previo al montaje

Usar las entradas y los AVI existentes de O01, O02, O05 y O06 indicados en [metricas.csv](../../../Data/resultados/SinteticosFPS/metricas.csv). Una composición por escena y α, con α en 5, 10 y 20. No volver a magnificar las señales. Mantener las cuatro columnas Original, EVM, PVM y Riesz, con 30 fps arriba y 1000 fps abajo. Cada panel mide 400 × 400 px. Los textos de amplitud y ganancia proceden de las mediciones de los 10 s completos a la tasa de cada archivo.

Los [montajes](../../../Data/resultados/SinteticosFPS/Comparativos/) son MP4 de 1920 × 1080 a 30 fps de reproducción, sin audio. En los primeros 300 cuadros, el instante k/30 s corresponde al cuadro k de 30 fps y al más próximo de 1000 fps, con origen cero. El error máximo es 1/3 ms. Esta selección para visualización omite muestras rápidas y no se usa para estimar ganancias.

Después se vuelve a t = 5 s, inicio de ciclo común. Se presenta un ciclo de la señal nominal, con un instante por milisegundo y reproducción 33,33 veces más lenta. Para j desde cero, el índice inferior es 5000 + j y el superior es ⌊30(5000 + j)/1000⌋. Mantener el último cuadro disponible de 30 fps sin sintetizar valores intermedios. Se usan 500 muestras a 2 Hz o 834 muestras a 1,2 Hz con el extremo derecho excluido. En este segundo tramo el gráfico sobre el margen inferior de cada panel traza el centro o canal medido en ese cuadro, con igual escala para las dos tasas de cada columna. La retención de muestras afecta solo a esta presentación.

Verificar el orden de las fuentes, sus índices, las dimensiones, el reloj y la duración de las doce salidas. Decodificar los montajes y comprobar las ocho vistas contra sus fuentes antes y después del cambio de velocidad, admitiendo pérdidas de H.264. No estimar métricas científicas sobre la copia de presentación.

## Análisis técnico

Usar las 36 parejas de [comparacion.csv](../../../Data/resultados/SinteticosFPS/comparacion.csv), las medidas de entrada y salida y el [registro de la ejecución](../../../Data/resultados/SinteticosFPS/lote_20261229_003727.log). Separar centros (px) de canales (RGB8). Contrastar el cambio de ganancia, la relación armónico/residuo de salida y el cambio de esa relación frente a cada entrada. Examinar fase, extremos, tamaño de los archivos y tiempos disponibles por grupo de tres α. Distinguir la presentación lenta del muestreo de origen y el efecto de los códecs. Las pruebas existentes carecen de réplicas independientes y de control de codificación. No extrapolar a cámaras reales ni comparar tiempos por α a partir de tiempos compartidos.

El [contraste por par](../../../Data/resultados/SinteticosFPS/Comparativos/Contraste_por_par.csv) usa R = 20 log10[A / (√2 × RMS del residuo)]. Tanto en entrada como en salida, ΔR es R a 1000 fps menos R a 30 fps. La columna D_dB es ΔR de salida menos ΔR de entrada. D positivo significa que el cambio de R respecto al original es mayor a 1000 fps. Puede haber diferencias de cuantización, codificación, amplitud y ganancia observada. Este cálculo descriptivo conserva esas limitaciones. Las mediciones de G y R proceden de [medirFPS.m](medirFPS.m). El contraste empareja por escena, método y α, y las medianas se toman sobre los cambios por par.

## Uso y control

Abrir el [visor local](../../../Data/resultados/SinteticosFPS/Comparativos/index.html) o el [PDF](../../../Data/resultados/SinteticosFPS/Comparativos/Analisis_1000fps.pdf). Los controles −1 y +1 avanzan por cuadros del montaje. El trazo representa el valor instantáneo respecto al centro de la imagen (200,5 px) o al nivel de referencia del canal (171 en O05 y 170 en O06). El semirrango de 34 píxeles de pantalla equivale a 1,25 veces la mayor amplitud de la columna entre tasas más 0,06 px de movimiento o 3 niveles RGB8. La altura visual no es comparable entre columnas. Los números bajo cada panel son amplitudes del ajuste de los 10 s y ganancias respecto a la entrada correspondiente.

Desde la raíz de la tesis, [montajesFPS.m](montajesFPS.m) y [rotulosFPS.m](rotulosFPS.m) utilizan MATLAB R2024a con JVM y VideoWriter MPEG-4. Para completar archivos pendientes se usa `matlab -singleCompThread -batch "addpath('Reportes/PruebasVM/SinteticosFPS'); montajesFPS"`. Un MP4 validado lleva un JSON de control homónimo y se conserva al ejecutar el comando de nuevo. No se reanuda la cola del procesamiento original.

En la primera escritura se decodifica el montaje completo. Se compara cada panel con una malla de 20 × 20 puntos de su cuadro fuente, sin la franja inferior del trazo. Se exige un error RMS por panel y cuadro de hasta 8 niveles RGB8, como control del montaje con pérdidas. El JSON documenta las ocho rutas, la duración, los conteos y los errores. Este control no sustituye las métricas de la señal ni compara todos los píxeles.

[comparativos.py](comparativos.py) valida las doce marcas, cruza los archivos con las filas del lote y genera el CSV derivado, el visor a partir de [visor.html](visor.html) y el [informe de cinco páginas](informe_tecnico.py). Se ejecuta con `python -B Reportes/PruebasVM/SinteticosFPS/comparativos.py` en el entorno local de Python con ReportLab y las fuentes Segoe UI de Windows. La interpretación y sus controles corresponden exclusivamente a esta corrida.
