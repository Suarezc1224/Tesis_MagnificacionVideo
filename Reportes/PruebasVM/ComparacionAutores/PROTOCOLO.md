# Comparación con los códigos de referencia

## Pregunta y alcance

¿Se acerca más AlgorritmoVM a la señal deseada con los mismos parámetros nominales? Comparación descriptiva pareada en MATLAB R2024a, sin complementos. Se contrastan las implementaciones, no cifras de las publicaciones. No cambiar los motores ni usar sus resultados anteriores como datos del ensayo.

- EVM de [Wu et al.](https://people.csail.mit.edu/mrub/evm/) en `Algoritmos/EVM_Matlab` con sus MEX de Windows. PVM de [Wadhwa et al.](https://people.csail.mit.edu/nwadhwa/phase-video/) en `Algoritmos/vidmag-master`. Los motores y filtros utilizados se cotejaron con EVM 1.1 y PhaseBasedRelease 20131023, respectivamente. Las firmas de PVM usan parámetros posicionales en la distribución y pares nombre-valor en la tesis.
- Tratamiento en `AlgorritmoVM` a través de sus funciones de procesamiento sin interfaz. Activar cada versión por separado y verificar las rutas. Controlar colores y movimiento por separado. Riesz carece de un controlador temporal completo publicado equivalente, y el color de PVM es una adaptación. Se excluyen ambos de comparaciones directas con los autores.
- Generar una sola vez las entradas en un directorio temporal, sin duplicar recursos locales. Decodificar AVI completos y guardar únicamente métricas, rutas y parámetros en esta carpeta. No volver a ejecutar lotes de la tesis.

## Entradas conocidas

1. Vídeos RGB sin compresión de 96 × 96, 120 cuadros a 24 fps. Rejilla vertical de período 16 px, valor medio 128 y contraste 60. Desplazamiento horizontal objetivo de 0,16 px de amplitud a 2,4 Hz. Probar una señal pura y otra con desplazamientos adicionales de 0,10 px a 1,2 Hz y 0,06 px a 7,2 Hz. La salida deseada amplifica solo la componente de 2,4 Hz y conserva el resto.
2. Color uniforme con modulación de crominancia y luminancia aproximadamente constante. La señal de prueba es la media R − G en niveles de 8 bits, con las mismas frecuencias y amplitudes nominales 8, 5 y 3. Control de amplitud por ajuste sobre la entrada decodificada para incorporar su cuantización.
3. α añadido = 4, objetivo de ganancia total 5, banda 1,8–3 Hz, EVM laplaciano λc = 16 y croma 0, IIR directo r1 = 0,4 y r2 = 0,05. EVM color con dos reducciones gaussianas y croma 1 frente a I/Q en el proyecto. PVM octava, σ = 2, escala 1, sin atenuación adicional. Los 2,4 Hz coinciden con bins de 120 y 110 muestras.
4. Controles adicionales sobre la señal mixta. EVM con α = 0 y λc = 32 para detectar inversión. En Butterworth de los autores duplicar ambos cortes numéricos y en PVM IIR pasar los coeficientes equivalentes como en el ejemplo con Fs de diseño = 1, conservando los fps del archivo. Contrastar estos controles con la ruta de la tesis. Mantenerlos separados del contraste nominal.
5. Aislar los filtros sin video con series senoidales y los mismos cortes a 24 Hz. Medir amplitud y fase a 1,2, 2,4 y 7,2 Hz tras el transitorio, y la inclusión de los extremos del ideal. Comprobar FIR de longitud par e impar. Usar las recurrencias de EVM para Butterworth, que no se expone como función independiente.

## Control adicional de codificación

Durante la inspección se identificaron distintas calidades de escritura. En la escena mixta, repetir únicamente las tres rutas PVM con el motor y el escritor originales, sustituyendo solo el filtro por la función de la tesis mediante el argumento temporal de los autores. Estos controles se registran aparte. Así se puede comparar el efecto del filtro a igual calidad MJPEG y contrastarlo con el cambio del motor completo. En EVM los filtros están integrados en el motor. Medir adicionalmente el error de recodificar la entrada sin magnificar con las calidades originales y de la tesis para estimar la escala del error de compresión, sin restarlo del RMSE. No atribuir a cada corrección aislada el cambio global de EVM.

## Evaluación

- Comprobar tamaño, fps, duración y cuadros escritos. Alinear por el cuadro de entrada que se usa como base. En EVM ideal laplaciano de los autores el cuadro de salida 1 corresponde al 2 de entrada. Conservar el desfase interno del incremento. Usar cuadros de entrada 41 a 100 en todas las rutas. No estimar retardos para mejorar el resultado.
- ROI central de 64 × 64. Recuperar desplazamiento en píxeles mediante la fase del primer armónico espacial de la rejilla. Ajuste conjunto de constante, senos y cosenos a las tres frecuencias. Calcular amplitud de salida dividida por la de entrada a 2,4 Hz, fase relativa, modificación de interferencias y proporción de valores en los extremos 0 y 255.
- Criterio principal por caso, RMSE temporal centrado de la señal recuperada frente al objetivo, en px o niveles según corresponda. Informar también RMSE tras normalizar la amplitud del incremento medido a la deseada con un escalar positivo, sin corregir fase ni cambiar el video. Es un diagnóstico de distorsión a amplitud de incremento equiparada, sin recalibrar α dentro de los motores. Si α = 0 comparar con la entrada y omitir la normalización. El objetivo de ganancia total 5 es externo, no una garantía de los artículos.
- Medir segundos de la llamada y cuadros escritos por segundo, incluyendo E/S, excluyendo generación de entrada, análisis y cambios de ruta. Una ejecución por configuración, sin inferir superioridad de rendimiento. Las diferencias de códec, dependencias y cuadros recortados afectan la comparación. No generalizar de un patrón determinista a escenas reales ni interpretar diferencias pequeñas como significativas.
