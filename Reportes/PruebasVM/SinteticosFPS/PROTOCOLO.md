# Comparación de sintéticos a 30 y 1000 fps

## Alcance final indicado por el usuario

Solo se incluyen los [cuatro sintéticos de la encuesta](../../../Data/resultados/EncuentaFinal/Sinteticos_AB/Entrega_web.txt). O01 y O02 miden movimiento y O05 y O06 color. El cierre comprende 72 AVI, 370 800 cuadros y 36 pares. El diseño inicial queda documentado a continuación para explicar las otras entradas del plan y el registro de la interrupción.

## Diseño previo al procesamiento · 29 de diciembre de 2026

Se cruzan las 13 escenas del [control a 1000 fps](../../../Data/Originales/Sinteticos/1000fps/Control_1000fps.csv) con su entrada de 30 fps en la columna entrada_relacionada del [inventario](../../../Data/inventario_originales.csv). Usar los dos archivos reales, sin interpolar, submuestrear o magnificar una salida previa. Cada archivo se procesa con EVM, PVM y Riesz para α = 5, 10 y 20. Se esperan 234 salidas y 117 pares. Se mantiene el encuadre, la resolución y la duración completa de cada fuente. Las doce escenas de 400 × 400 duran 10 s y QA de 128 × 96 dura 5 s. Salidas Motion JPEG AVI calidad 95 a la tasa de la fuente, sin audio, rótulos ni complementos.

Las cuatro escenas O01, O02, O05 y O06 usan MP4 de la encuesta a 30 fps. Las otras nueve usan AVI a 30 fps. Los originales a 1000 fps son Motion JPEG calidad 100. Son versiones de una misma escena con diferencias de muestreo, cuantización, ruido y codificación. El contraste describe estos archivos. No aísla causalmente la tasa de cuadros.

## Configuración

Se usa AlgorritmoVM local en MATLAB R2024a. Cada reloj de análisis es el del archivo en Hz. α designa el incremento solicitado. El valor 1 + α sirve de orientación lineal y no se impone en la medida.

- Movimiento a 2 Hz, banda 1–3 Hz. Círculo, cuadrado, barra, rectángulo, Lissajous, malla, control QA y disco con ruido. EVM ideal, pirámide laplaciana, λc = 16 px y croma 0. PVM de octava, cuatro orientaciones, FIR periódico Hamming de longitud impar derivada del total de cuadros, σ = 3. Riesz con Butterworth causal de orden 1, niveles automáticos y σ = 2. Mantener el estado temporal de Riesz desde el primer cuadro.
- Color a 1,2 Hz, banda 0,9–2,3 Hz en I/Q para O05, O06, discos y elipse. Brillo a 2 Hz, banda 1–3 Hz en Y para el círculo de brillo. Usar la reducción espacial de dos escalas del modo Color. En EVM se amplifica el cambio del plano gaussiano. PVM y Riesz modifican la amplitud y el residuo conservando la fase. Filtro temporal ideal en las tres rutas de color.
- Se permite compartir entre valores de α solo cálculos independientes de α. Las señales periódicas a 1000 fps permiten factorizar el cálculo circular de EVM y PVM y del modo Color cuando todos los cuadros codificados coinciden exactamente a cada periodo. Verificar esa igualdad antes de usarla. Mantener el FIR de la longitud total en PVM y conservar los 10 000 o 5000 instantes en el AVI final. No aplicar esta reducción al ruido ni al Butterworth causal. Comprobar las adaptaciones antes de su uso. Gestionar las pilas en bloques sin cortar las series. Solo se liberan intermedios privados creados por la ejecución.

## Control y comparación

Decodificar la entrada y las salidas. Verificar tamaño, fps, cantidad de cuadros y duración. En bloques codificados idénticos se puede reutilizar la medición después de comprobar la identidad de cada bloque. Medir siempre el mismo perfil y la misma señal dentro del par, con las regiones del [control de entradas](../../../Herramientas/VideosSinteticos/verificar_1000fps.m). Los centros X o Y se expresan en píxeles y se obtienen por cruces a mitad de contraste. En QA y la malla el indicador es el nivel de gris en un borde, y en el disco con ruido es la media en un anillo. Para color y brillo usar el canal principal en el interior. Las señales de intensidad no equivalen a desplazamientos. Registrar extremos de nivel y problemas de seguimiento sin rellenar mediciones ausentes.

Sobre toda la duración, ajustar media, seno y coseno a la frecuencia nominal conocida. Calcular amplitud, fase relativa a la entrada, máximo de la DFT sin continua, RMS del residuo y relación entre el RMS armónico y el del residuo en dB. Para cada tasa G = amplitud de salida / amplitud de su propia entrada. Para cada par registrar G1000 − G30, su cambio porcentual si G30 es distinto de cero y la diferencia en relación armónico/residuo. Resumir por método, α y tipo de señal mediante medianas de pares completos. Las ganancias no están igualadas. No inferir calidad perceptual, superioridad universal, tiempo real o significación estadística a partir de una sola ejecución.

Guardar en [SinteticosFPS](../../../Data/resultados/SinteticosFPS/), separado de Cámara y de los resultados de la encuesta. Publicar pares solo tras validar los dos archivos. Reanudar por unidad pendiente y mantener las mediciones, las entradas y los AVI terminados.
