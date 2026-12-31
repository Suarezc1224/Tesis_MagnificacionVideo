# Decisiones que afectan a la continuidad

## Evaluación por pares y resultados · 31 de diciembre de 2026

El usuario confirmó la integración en la tesis de las tablas del adjunto como fuente de resultados subjetivos. Se conserva una única adaptación de CCR con cinco categorías y reproducción simultánea, inspirada en UIT-T P.910 (10/2023) y UIT-R BT.500-15. La pregunta de preferencia general es independiente de los otros cuatro criterios. Los recuentos de personas por signo permiten recalcular la prueba exacta y el ajuste de Holm, pero no los intervalos por remuestreo. La tipología del segundo bloque se denomina color, igual que en el cuestionario. El rendimiento se expresa en MiB según el código y el CSV de [Mediciones3](../Data/Mediciones3/AlgorritmoVM/Comparacion_VM.csv). Se conservaron las campañas de estructuras y encuesta separadas. Los gráficos se definen en LaTeX a partir de datos disponibles.

## Selección de grabaciones para Metodología · 31 de diciembre de 2026

Se distinguen el inventario de 17 archivos, las ocho capturas Sony del [resumen general](../Data/ComparacionFPS/CamaraPropia/Analisis/cambios_sony.csv) y los siete ensayos con ambas vistas indicados por el usuario. Para estos últimos se excluyen C0070 y los dos recortes. Los materiales se tomaron del texto aportado. El emparejamiento por número de ensayo no acredita sincronización. El control de muestreo compara cada Sony con su propia versión filtrada a 30 Hz. Las medianas se obtienen de los cambios por toma de los siete ensayos. Para los tiempos se conservan solo 78, 86, 90, 93 y 94 porque las 27 salidas por ensayo tuvieron el mismo límite de ocho hilos. El depósito de videos en Zenodo sigue en fase de planificación.

## Orden de la revisión bibliográfica · 30 de diciembre de 2026

El [Estado del arte](../TT_Overleaft/sections/03_EstadoDelArte.tex) comienza con un párrafo que delimita la revisión y presenta la tabla comparativa de los dieciséis trabajos. La tabla sigue el orden cronológico y repite los encabezados en cada página. El análisis posterior se organiza por problema y enfoque para explicar las diferencias entre los estudios y justificar la comparación de EVM, PVM y Riesz.

## Presentación de la interfaz de MATLAB · 30 de diciembre de 2026

El [diagrama de arquitectura](../TT_Overleaft/sections/Desarrollo/arquitectura_interfaz.tex) permanece en Metodología porque describe el procesamiento. Por indicación del usuario, el capítulo de Resultados se abre con la [interfaz de MATLAB](../TT_Overleaft/sections/Resultados/interfaz_matlab.tex) como producto del segundo objetivo específico. Las tres capturas muestran la configuración, la evaluación objetiva y la comparación sincronizada. La interpretación de los tiempos se mantiene en el apartado de rendimiento para distinguir el funcionamiento de la interfaz de las mediciones experimentales.

## Distribución de la implementación y las mediciones · 30 de diciembre de 2026

Por solicitud del usuario se integró el contenido del antiguo capítulo de Desarrollo en Metodología y Resultados. En el [capítulo 4](../TT_Overleaft/sections/03_Capitulo3_Metodologia.tex) se explica cómo se implementó el sistema, qué entradas se utilizaron y cómo se midieron las señales. En el [capítulo 5](../TT_Overleaft/sections/04_Capitulo4_Resultados.tex) se interpretan las observaciones y las mediciones. Se separó el uso del comparador de la interpretación de los tiempos de O01 para relacionar ese caso con las ocho escenas del mismo registro. Las etiquetas de las figuras, tablas y ecuaciones se conservan para mantener las referencias entre capítulos.

## Redacción para Overleaf y revisión del PDF · 30 de diciembre de 2026

Por solicitud del usuario, las dos tareas comparten la [guía de redacción](ESTILO_TESIS.md) basada en el trabajo de Palaguachi y León. Las [habilidades del proyecto](skills/README.md) distinguen la edición del texto de la inspección del PDF. Esta organización conserva los capítulos activos de la tesis y permite aplicar el estilo en otras sesiones sin depender del PDF de Descargas ni modificar el complemento global.

## Rendimiento del lote de cámara · 29 de diciembre de 2026

El usuario solicitó priorizar el lote y utilizar los recursos de la PC. Elevar la prioridad durante C0077, rama de 1000 Hz, Riesz α = 10. Habilitar multihilo a partir de la sesión siguiente y conservar un motor por vez. PVM de C0077 utilizó 36,62 GB de pilas y el equipo dispone de alrededor de 6 GB de RAM utilizable. Conservar los umbrales de seguridad. Estratificar los tiempos por configuración, incluido el coste de volver a preparar la entrada al cambiar de sesión. Véase la [guía de operación](../Reportes/PruebasVM/CamaraFPS/README.md).

## Control de cadencia de Cámara propia · 29 de diciembre de 2026

Aplicar el [protocolo](../Reportes/PruebasVM/CamaraFPS/PROTOCOLO.md) a las 17 entradas de Cámara propia. Derivar 30 Hz con filtrado previo únicamente en las ocho Sony y sus dos recortes. Limitar el corte superior común a 14 Hz en los pares para respetar Nyquist. Los siete celulares conservan su exportación. Usar MJ2 reversible en ambas entradas de cada par y liberar la representación temporal de alta tasa al cerrar cada toma. Mantener los originales en su ubicación. Conservar MP4 calidad 95 y perfiles RGB8 previos a la escritura para distinguir el efecto del codificador. La reserva de PVM se configura solo para esta cola. EVM, PVM y Riesz admiten observación opcional del RGB8 sin alterar los parámetros de otras ejecuciones.

## Montajes de los dos lotes de fps · 29 de diciembre de 2026

El [índice](../Data/ComparacionFPS/00_Inicio.html) agrupa los 12 MP4 de cada corrida. Mantener los nombres de escena y α dentro de la carpeta Comparativos de cada lote. En el control, el rótulo «Originales MJ2» identifica las entradas sin pérdidas. Mostrar amplitud y ganancia de los archivos decodificados que se ven en pantalla. Las medidas del RGB8 antes del AVI quedan diferenciadas en el visor y el informe. Conservar el [ajuste del reloj](../Reportes/PruebasVM/SinteticosFPS/MONTAJES.md) para que el avance manual del visor del control coincida con los índices de los cuadros, sin recodificar el video.

## Ubicación de los datos de comparación de fps · 29 de diciembre de 2026

La [carpeta física común](../Data/ComparacionFPS/) separa SinteticosFPSControl, SinteticosFPS y Originales. Por compatibilidad se conservan como uniones NTFS las rutas Data/resultados/SinteticosFPSControl y Data/resultados/SinteticosFPS hacia sus homónimas, y Data/Originales/Sinteticos/FPSControl y Data/Originales/Sinteticos/1000fps hacia sus homónimas dentro de ComparacionFPS/Originales. Los enlaces son locales y los cambios por una ruta afectan al mismo contenido. Evitar sumar ambos recorridos como experimentos diferentes. Los MP4 compartidos, los algoritmos y los protocolos se referencian sin duplicarlos.

## Control de fps con entradas sin pérdidas · 29 de diciembre de 2026

Usar el [ensayo controlado](../Reportes/PruebasVM/SinteticosFPS/Control/PROTOCOLO.md) para estimar cómo influye el muestreo en O01, O02, O05 y O06. Generar las tasas directamente desde el mismo modelo y comprobar las muestras simultáneas. La variable principal es el cambio de ganancia del RGB8 reconstruido antes de la compresión final. Para el contraste histórico comparar AVI con AVI a calidad 95. El cambio de generación y codificación de entrada entre corridas no permite asignar toda la diferencia anterior exclusivamente al códec.

El control mantiene las bandas en Hz y los filtros discretos de cada implementación. El ajuste sobre toda la malla de cada tasa y el ajuste sobre los 100 instantes comunes responden a preguntas distintas. El segundo reduce las fases disponibles, y complementa el primero. Separar medianas con signo y de magnitud absoluta. La captura previa al AVI es opcional y se activa solo para la nueva corrida.

## Presentación sincronizada de los sintéticos · 29 de diciembre de 2026

Los [montajes](../Reportes/PruebasVM/SinteticosFPS/MONTAJES.md) se reproducen a 30 fps para que un reproductor habitual muestre ambas tasas. A velocidad normal la fila rápida selecciona el cuadro más próximo. Para mostrar muestras consecutivas de 1000 fps se repite un ciclo con 1 ms por cuadro y se mantiene la última muestra disponible en la fila de 30 fps. La escala de los trazos se comparte entre filas dentro de cada columna. Los MP4 de presentación no se usan como fuente de métricas.

Interpretar por separado ganancia, ajuste de salida y diferencia de ajuste respecto a cada entrada. Como el formato de los originales cambia junto con los fps, se incluye D = ΔR de salida − ΔR de entrada. Es una comparación descriptiva de los mismos 36 pares. Los tiempos corresponden a grupos de tres α y las optimizaciones por periodicidad de esta corrida impiden extrapolar esos costos directamente a cámara.

## Comparación de sintéticos a 30 y 1000 fps · 29 de diciembre de 2026

El usuario limitó la comparación a los cuatro sintéticos de la encuesta vigente. Los resultados y resúmenes se filtran por O01, O02, O05 y O06. El plan de 13 escenas documenta la interpretación inicial, sin trabajo adicional pendiente.

Usar las parejas exactas del [plan](../Data/resultados/SinteticosFPS/plan.csv) y normalizar por la amplitud decodificada de cada entrada. El reloj, el formato y la cuantización cambian entre las dos versiones. El [protocolo](../Reportes/PruebasVM/SinteticosFPS/PROTOCOLO.md) mantiene bandas en Hz, usa la longitud global al calcular el FIR y conserva todos los estados del Butterworth causal. Se permite aprovechar la periodicidad de los filtros circulares únicamente tras verificar todos los bloques de cuadros. El límite opcional PeriodoVerificado en color requiere una comprobación previa del llamador. La ejecución compartida para α = 5, 10 y 20 sirve para estudiar señales. No usar el tiempo de grupo como tiempo individual por α.

## Alcance del capítulo de Metodología · 28 de diciembre de 2026

Las [grabaciones propias](../TT_Overleaft/sections/Metodologia/borrador_metodologia.tex) se analizan por toma, resolución, escala de lectura y α. La encuesta y el rendimiento comparten ocho escenas O01–O08 con cuatro fragmentos externos. El [capítulo](../TT_Overleaft/sections/03_Capitulo3_Metodologia.tex) adopta la encuesta CCR5 de la revisión bf35ca39 en lugar del diseño preliminar de 90 respuestas. Cada sesión completa tiene 24 pares y 120 valoraciones. La identificación de versión del formulario permaneció igual al cambiar las figuras, por lo que se debe conservar también la revisión del código. Las 24 sesiones de personas siguen siendo una meta. Las 24 ejecuciones de Mediciones3 son mediciones de procesamiento independientes del cuestionario, una por entrada y método. Su factor R usa la reproducción del clip. Se conserva aparte la estimación condicional de captura en O04.

## C0075 con α = 20 · 28 de diciembre de 2026

Conservar la misma banda, la resolución y los parámetros espaciales de α = 4. Usar un destino separado y controles existentes para comparar el cambio de α. Para evaluar desplazamientos grandes se añadió la alineación horizontal del perfil de la columna junto al gradiente linealizado. En PVM, el recorrido ajustado del perfil fue de 16,07 px y la separación de los dos instantes de control fue de 16,90 px. El gradiente dio 5,68 px. Informar el estimador junto a cada cifra. El seguimiento se utiliza para la visibilidad en esta toma y las diferencias de forma se inspeccionan aparte. [Protocolo](../Reportes/PruebasVM/Camara1080/PROTOCOLO.md).

## Continuación de Cámara propia a 1080p · 28 de diciembre de 2026

Tras un fallo de escritura en PVM, completar EVM y Riesz antes de volver a PVM. El tamaño calculado de las pilas por sí solo no garantiza que el espacio real se mantenga durante todo el procesamiento. Se eleva la reserva inicial a 5 GB, se vuelve a consultar durante la escritura y se prevé una espera acotada por si se libera espacio. Se conservan la precisión, las máscaras y el FIR sobre series completas. En el [protocolo](../Reportes/PruebasVM/Camara1080/PROTOCOLO.md) figura también el control del submuestreo sobre las señales nativas.

## Cámara propia a 1080p · 27 de diciembre de 2026

Mantener el fotograma completo y la serie temporal, con idéntico plan de frecuencia y α que los 51 casos base anteriores. La ruta habitual por bloques de PVM estimaba 34,34 GB de temporales para C0077, por encima de los 20,89 GB libres. Se agrupan las bandas según el espacio disponible, se relee la fuente y se almacena el semiespectro de la proyección real entre grupos. EVM acumula la base temporal ideal por bloques antes de aplicar los operadores espaciales lineales. Riesz procesa cuadro a cuadro con estado continuo. Se eligió MPEG-4 calidad 95 por espacio. [Protocolo y controles](../Reportes/PruebasVM/Camara1080/PROTOCOLO.md). La medición nativa se acompaña de una lectura 8 × 8 para compararla con la corrida a 128 × 128. Persisten diferencias de campo, escala y compresión.

## Cámara propia · 27 de diciembre de 2026

El [protocolo](../Reportes/PruebasVM/CamaraPropia/PROTOCOLO.md) conserva los cuadros y diferencia captura, reproducción y rendimiento. Los originales Sony se filtran a 1000 Hz según el XML embebido y la pista RTMD, aunque se reproduzcan a 25 fps. En dos recortes se infiere la continuidad por correspondencia de tramos. En los siete recortes del celular se usa el intervalo mediano de presentación por falta de reloj de captura. El submuestreo de las series Sony permite estudiar el efecto del paso temporal manteniendo fija la escena.

Para limitar RAM, disco y tiempo, el análisis de movimiento se restringió a la estructura en 128 × 128. Se conserva una región de pared a escala nativa para detectar fluctuaciones antes de promediar bloques. La prueba de Wiener espacial mantiene los instantes y utiliza los motores sin cambios. Se retienen los controles sin Wiener, los AVI medidos y los trípticos de inspección. El filtro se decide por comparación pareada y la sensibilidad ISO permanece desconocida.

## Selección de videos desde Data/Originales

Para evitar contar varias veces un archivo con enlaces físicos, usar [inventario_originales.csv](../Data/inventario_originales.csv), filtrar por `estado = disponible` y leer `video` desde Data. Se preservan los accesos que utilizan scripts anteriores. Las tomas completas, los recortes y las entradas preparadas se distinguen por `tipo`. Mantener aparte las demostraciones por revisar y las referencias publicadas. Las salidas deben escribirse en un destino distinto de las entradas compartidas.

## Piloto de dos tomas · 25 de diciembre de 2026

Para limitar el espacio se utilizaron [recortes espaciales sin remuestreo temporal](../Reportes/PruebasVM/JinReales/PROTOCOLO.md), un solo α y un solo procesamiento por condición. Se compararon las parejas dentro de cada motor. Se distinguió ruido de luminancia del fondo, residuo del ajuste de posición y movimiento diferencial. Los tres indicadores responden a preguntas distintas, especialmente cuando el aro y la cúpula se mueven juntos. Conservar solamente los registros numéricos y el informe.

## Perfil de video a ISO alto · 25 de diciembre de 2026

Por el requisito de usar un trabajo específico de video, al activar la casilla se ofrece primero la [adaptación de Jin et al., CVPR 2025](../AlgorritmoVM/COMPLEMENTOS.md#preprocesamiento-de-ruido-iso). La figura 7 de Dewil et al. documenta el caso exterior a ISO 12 800. La fusión con vecinos alineados se implementó localmente con Farnebäck y estimación estadística, sin el entrenamiento de RFCVD. Rabie y Wiener siguen disponibles por cuadro. Importa separar las métricas de la adaptación y las del artículo, y comprobar cualquier pérdida de señal al filtrar en el tiempo.

## Perfil de referencia para ISO alto · 25 de diciembre de 2026

Se eligió [Rabie (2004), §5 y figuras 8–9](https://doi.org/10.1117/1.1668279) porque aplica el filtro a una toma a ISO 6400 con referencia a ISO 400. El [perfil inicial](../AlgorritmoVM/COMPLEMENTOS.md#preprocesamiento-de-ruido-iso) adapta HM-ACWMF por cuadro. La fuente previa de Wiener en magnificación trata el posprocesamiento. Se mantienen los tres ajustes anteriores como opciones explícitas y la casilla apagada. Se identifican el método, DOI y parámetros para evitar atribuir a una grabación las condiciones del artículo.

## Reducción opcional de ruido ISO · 25 de diciembre de 2026

El [procesador RGB](../AlgorritmoVM/README.md#reducir-el-ruido-de-cámara-antes-de-magnificar) ofrece un Wiener espacial por cuadro, inicialmente apagado. La ventana espacial evita promediar instantes de la señal y los tres niveles manuales permiten graduar el suavizado. Los motores leen rutas de archivo y algunos vuelven a abrir la entrada. Un AVI temporal sin compresión permite compartir el preprocesamiento sin cambiar lectores ni núcleos, a costa de espacio y E/S. Se contabiliza en Otros y se conserva la configuración en los parámetros al activarlo. Para comparar familias con la misma entrada se debe mantener el mismo ajuste de ruido. La calibración en cámara queda abierta.

## Medición por etapa · 22 de diciembre de 2026

La [instrumentación](../AlgorritmoVM/interfaz_y_evaluacion/vmmCronometro.m) lee CPU acumulada del proceso mediante la JVM de MATLAB y memoria residente en Windows mediante `System.Environment.WorkingSet`. Se descartó refrescar `Process.WorkingSet64` en cada marca tras observar 5,6–7 s por mil lecturas en el control inicial. El cambio de etapa comparte una frontera y el progreso permite muestras adicionales. Se acumula CPU por diferencias y se conserva el máximo de RAM con las visitas y su mayor aumento local. Se evita repartir recursos según el tiempo y se distingue ausencia de cero observado. La [pasada de Mediciones3](../Data/Mediciones3/AlgorritmoVM/Protocolo.md) conserva el tiempo de instrumentación dentro del total y lo informa por separado. Los registros anteriores mantienen su esquema y carecen de estas lecturas.

## Encuesta y guardado de la interfaz · 22 de diciembre de 2026

Se conservan los ocho originales y tres métodos sin complementos. Para que el lote produzca las salidas de **Guardar resultado**, se comparten [vmmGuardarVideo](../AlgorritmoVM/interfaz_y_evaluacion/vmmGuardarVideo.m) y [vmmExportarExcel](../AlgorritmoVM/interfaz_y_evaluacion/vmmExportarExcel.m). Los AVI definitivos llevan una franja exterior. El montaje usa las vistas previas sin rótulos. El [registro ampliado](../Data/Mediciones2/AlgorritmoVM/Comparacion_VM.csv) mantiene el factor R de reproducción del estándar junto con el factor de captura nominal o estimado. El motor O04 usa 25 fps en el filtro y el cálculo condicional de captura supone 400 Hz y paso 2 según su ficha.

## Inclusión de extremos EVM y comparación real

Usar índices de la DFT conjugados y tolerancia de redondeo en los dos extremos, sin redondear cortes arbitrarios al bin más cercano. Mantener explícitamente la permutación de dimensiones. [Pruebas E8](../Reportes/PruebasVM/ComparacionAutores/Reales/regresion.csv).

Para la [comparación real](../Reportes/PruebasVM/ComparacionAutores/Reales/PROTOCOLO.md), igualar la calidad a 95 desde la primera escritura, verificar las tablas JPEG y mantener las fuentes originales intactas. Separar el control sobre la máscara del error entre motores y de la frecuencia de referencia del PPG. Conservar la prueba sintética previa con sus calidades originales.

## Atribución de la comparación con los autores

El [ensayo de referencia](../Reportes/PruebasVM/ComparacionAutores/PROTOCOLO.md) contrasta implementaciones distribuidas y locales en señales conocidas. Separar ganancia absoluta, error tras equiparar el incremento, filtros aislados y parámetros equivalentes. La distinta calidad MJPEG impide atribuir las diferencias de los AVI a un único cambio de código. El valor 5× es un objetivo operativo del ensayo. Las cifras son mediciones del proyecto. No extrapolar al controlador de Riesz ni al color de PVM.

## Filtros propios de cada familia en AlgorritmoVM

Se retiró la selección común de la interfaz, el comparador y los motores. Para identificar los filtros se cotejaron el artículo de Wu de 2012 y el de Wadhwa de 2013 con los scripts [Siggraph12](../Algoritmos/vidmag-master/reproduceResultsSiggraph12.m) y [Siggraph13](../Algoritmos/vidmag-master/reproduceResultsSiggraph13.m). En EVM se conserva el ideal por FFT del código y las diferencias de Butterworth e IIR. En PVM se conserva FIR Hamming y ambas diferencias. Se mantienen las correcciones numéricas previas de la tesis y el canal de color como adaptación. [Detalles y diferencias con los ejemplos originales](../AlgorritmoVM/README.md#magnificar-el-video).

La banda del lote es la misma en Hz. En movimiento se conserva el lote de referencia con EVM ideal, PVM FIR y Riesz Butterworth pasabanda. El procesador individual sigue abriendo EVM en diferencia de Butterworth. La lectura de registros históricos mantiene las etiquetas previas. Los complementos se eligen por separado.

## Antecedente · Riesz conserva su filtro de referencia

El perfil común solo se ofrece en EVM y PVM. Riesz de movimiento sigue el [pseudocódigo de Wadhwa et al.](https://people.csail.mit.edu/nwadhwa/riesz-pyramid/pseudocode.pdf#page=1) con Butterworth pasabanda causal en X e Y. Se retiraron las variantes que permitían sustituirlo, incluidas las que almacenaban la secuencia completa de fases. El modo Color conserva el pasabanda ideal de la implementación previa. [Fontanari y Oliveira, sección 4](https://www.inf.ufrgs.br/~oliveira/pubs_files/MCM_Riesz/Fontanari_Oliveira_Simultaneous_Motion_and_Intensity_Magnification_low_res.pdf#page=7) describen el filtrado de amplitudes y residuo. La elección del filtro ideal por FFT es una adaptación del proyecto. Guided Filter permanece como complemento opcional desactivado de inicio.

## Antecedente sustituido · Perfil temporal común en las tres familias

El perfil inicial conserva los motores y controles de referencia del proyecto. El perfil común comparte entre EVM, PVM y Riesz el diseño temporal y los cortes en Hz. F_s depende de la adquisición del video. Se conservan representaciones y ganancias espaciales propias, de modo que el mismo filtro puede dar ganancias finales diferentes. La selección de la banda depende del fenómeno que se desea observar.

El Butterworth común es un pasabanda directo. El IIR diferencial usa cortes en Hz para calcular los dos polos. El modo IIR de referencia de EVM sigue admitiendo r1 y r2. Para Riesz en movimiento se mantienen dos registros por serie en las rutas recursivas. El ideal y el FIR centrado requieren la secuencia completa de fases y otra lectura del video. Se debe distinguir este cambio de memoria y latencia en las comparaciones. [Implementación y uso](../AlgorritmoVM/README.md#magnificar-el-video)

## Un montaje por original y costos por ejecución · 21 de diciembre de 2026

La comparación integrada usa los AVI de la misma pasada que generó sus tiempos. Los montajes de la encuesta previa pudieron tener otra preparación y R01 conservó solo registros. El [exportador](../AlgorritmoVM/interfaz_y_evaluacion/vmmExportarComparacion.m) produce un MP4 por escena y un CSV independiente que amplía las 57 columnas del guardado normal. El factor R en esta selección utiliza los diez segundos de reproducción de cada estímulo. En particular O04 no permite concluir factibilidad sobre el reloj físico de captura a partir del MP4 preparado. Se separan la medición del método, la verificación por decodificación y la creación del montaje.

## Alcance de los CSV de encuesta · 21 de diciembre de 2026

El usuario precisó que el total es de ocho videos de encuesta. Se cerró la [selección](../Data/resultados/EncuentaFinal/Rendimiento_sin_complementos/PROTOCOLO.md) con un registro R01 por método y por original, sin complementos. Se elige la primera ronda completa para evitar seleccionar por velocidad o mezclar números de repeticiones distintos. El ejecutor local de encuesta tiene una sola ronda predeterminada.

## Atribución de las diferencias temporales · 21 de diciembre de 2026

Para explicar el tiempo de procesamiento solicitado por el usuario se usan marcas excluyentes del [mismo reloj de pared](../AlgorritmoVM/interfaz_y_evaluacion/vmmCronometro.m) y se conservan los límites del total anterior. En la interfaz se agregan diez tiempos, diez porcentajes y el máximo interno a las 36 columnas. La [comparación](../AlgorritmoVM/interfaz_y_evaluacion/comparar_etapas.m) resta las medias por etapa entre grupos completos y comparables. La etapa de mayor duración dentro de una corrida puede aportar muy poco a la diferencia entre algoritmos. Evitar inferir tiempos parciales de la barra de progreso o de registros históricos.

En Y16 por bloques la unidad es una llamada conjunta para todo el vector de ganancias. Se conserva el análisis de amplitud dentro del coste de descomposición de los núcleos Y16 y se identifica el trabajo de emisión. En el [análisis de Sulca](../Data/resultados/Paneles_EVM/SulcaBloques/Tiempos.md) se separan las trece tomas con tarea constante de las dos con emisión adicional y los cuatro controles. No mezclar esa muestra con la evaluación de movimiento de la interfaz.

## Separación de pruebas y compatibilidad de operadores · 21 de diciembre de 2026

El usuario pidió mantener fuera de `AlgorritmoVM` los elementos de prueba. Se eligió [Reportes/PruebasVM](../Reportes/PruebasVM/README.md) porque es independiente de la aplicación y queda dentro de las cuatro carpetas versionables. El evaluador conserva el botón para el ensayo sintético si está instalado el generador externo. Solo se añade la ruta de ejemplos durante su uso.

Para GDGIF se adoptó la ecuación (11) en el autoguiado por filas. Para `reconWpyr` se mantuvo el formato y la selección de niveles del original. La síntesis local recoge el retorno de cada expansión de detalle. No se infieren dimensiones impares a partir de índices ambiguos ni se altera el formato de `buildWpyr`.

## Bordes de las pirámides · 21 de diciembre de 2026

El usuario autorizó la corrección de reducción y expansión en `pyrConv` para ambas bibliotecas de AlgorritmoVM. Se preservó su independencia. Las implementaciones locales usan índices, `conv2` y, para el plegado de `qreflect2`, `accumarray`. Se conservó la convención de [EVM original](../Algoritmos/EVM_Matlab/matlabPyrTools/MEX/edges.c) porque corregir solo la reducción o usar siempre la traspuesta de la correlación no reproduce la síntesis de `reflect1`. Los MEX se usan exclusivamente como referencia en la [prueba específica](../Reportes/PruebasVM/probar_bordes_pyrconv.m). El cambio no se aplica retroactivamente a resultados históricos.

## Implementación numérica de complementos · 21 de diciembre de 2026

El usuario precisó que los complementos de las tres familias pueden usar primitivas numéricas como `butter`, `fft`, `ifft`, `conv` y `conv2`, siguiendo la organización de EVM y su biblioteca local `matlabPyrTools`. Mantener en `AlgorritmoVM` los controladores, el análisis, el cálculo de los pesos, los bordes y la síntesis. Evitar llamadas que sustituyan el método completo y declarar las dependencias de cada ruta. Conservar la etapa publicada o identificar la adaptación. La [guía de complementos](../AlgorritmoVM/COMPLEMENTOS.md) registra el criterio y los controles en memoria. En esta revisión se autorizó comprobar y documentar, conservar únicamente artículos científicos de las descargas y dejar intactos los archivos MATLAB.

## Gestión de memoria de video RGB

La [gestión RGB](../AlgorritmoVM/GestionProcesamiento/README.md) se integra en el procesador y el lote de tres métodos. Los filtros causales de EVM y Riesz en movimiento conservan el estado cuadro a cuadro. Para los demás filtros de referencia se agrupan series espaciales completas en temporales privados, sin reiniciar la FFT o los recursivos por tramos. La alternativa de segmentar el tiempo cambiaba la resolución espectral y las condiciones iniciales. En PVM de color se mantienen al menos dos planos por transformada espacial para reproducir el redondeo multipágina de MATLAB R2024a. La selección automática es una estimación. El registro distingue el modo efectivo para interpretar los tiempos con E/S. Reducir video sigue disponible como edición voluntaria.

## Gestión externa por bloques Y16 · 21 de diciembre de 2026

Por petición del usuario se mantiene el módulo de [Gestión de Procesamiento](../AlgorritmoVM/GestionProcesamiento/README.md) fuera de las tres ramas de AlgorritmoVM y de la GUI. Se reutilizan los núcleos espaciales existentes. El tamaño de bloque controla la memoria de entrada y la proyección conserva el índice temporal global. Para el filtro ideal ±k del [protocolo](../Data/resultados/Paneles_EVM/SulcaBloques/PROTOCOLO.md) se descartó reiniciar la FFT por segmento o interpolar los empalmes. La relectura de los RAR permite evitar mantener la pila completa en RAM. La validación no se extiende automáticamente a otros filtros ni a movimiento por fase.

## Sulca en 16 bits · 20 de diciembre de 2026

Para la comparación espectral nativa se añadió [vmmMagnificarY16](../AlgorritmoVM/interfaz_y_evaluacion/vmmMagnificarY16.m) como entrada de MATLAB para pilas monocromas. Se mantiene la ruta de la interfaz y se evita el AVI de 8 bits para las medidas. El [protocolo](../Data/resultados/Paneles_EVM/Sulca16/PROTOCOLO.md) fija una sola pareja ±k y tres escalas de trabajo. La proyección sobre k se hace después del límite de amplitud y antes de la síntesis lineal. Esto permite comparar cinco alfas sin almacenar cada video completo. Para validar la escritura se conservaron seis secuencias RAW de salida. El visor utiliza vistas derivadas.

La FFT de entrada reproduce localmente la referencia con los originales disponibles. EVM sin reducción es un control de ganancia algebraica. Su coincidencia con esa referencia no demuestra mejora en la detección. Las métricas de detalle tras compensar la ganancia complementan la correlación global. Las tomas de 300 Hz y la serie irregular del TIFF quedan fuera de las medianas principales.

## Preparación de entradas en AlgorritmoVM · 18 de diciembre de 2026

Por solicitud del usuario, [Reducir video](../AlgorritmoVM/interfaz_y_evaluacion/gui_reducir_video.m) forma parte del procesador general. Los preparadores específicos de ensayos siguen junto a sus resultados. Se tomó como referencia [preparar_video_ligero](../Herramientas/Audio/preparar_video_ligero.m), cuya ruta de salida es específica de Audio y permite reemplazar un archivo previo. El reductor integrado ofrece carpeta configurable y nombres libres, sin depender de Herramientas.

Para disminuir el volumen de entrada se ajustan el ancho y el tramo de reproducción. Se conservan los cuadros consecutivos y los fps nominales para evitar modificar el muestreo aligerando la secuencia. Se mantiene la frecuencia de captura configurada al reducir la misma entrada. La estimación RGB de la ventana excluye las matrices adicionales de los algoritmos. Las salidas tienen compresión con pérdida y requieren validación frente al original si se usan para mediciones.

Al abrir la ventana, cambiar de archivo o restablecer valores, se usan 0–15 s, hasta 480 px de ancho, calidad 95 y MP4/H.264. Los nueve archivos de [VideoLigero](../Data/Sin_identificar/Grabaciones/Audio/VideoLigero/) miden 480 × 270 y la mediana de sus duraciones de reproducción es 15 s. El valor ejecutable de `duracionSegundos` en preparar_video_ligero es 15, aunque su comentario y su guía indican 10. Se adopta el valor del código como punto de partida editable. Cada protocolo conserva sus propios tiempos y dimensiones.

## Reproducción local del visor

El usuario autorizó expresamente generar vistas MP4 ligeras de los formatos incompatibles para que [Resultados.html](../Data/resultados/Resultados.html) funcione sin lanzar programas adicionales. Reutilizar los MP4 compatibles y reservar [web_mp4](../Data/resultados/web_mp4/) para las vistas de los AVI y WMV. Conservar las fuentes y calcular métricas sobre los archivos del ensayo correspondiente. La codificación H.264 de las vistas web puede alterar los niveles y la resolución.

## Signo de la corrección de fase en PVM

En movimiento, Jerk-Aware y Handheld suman la corrección de fase. El [núcleo de orden dos](../AlgorritmoVM/PVM/metodos/common/vmmGaussianDerivativeKernel.m) usa la respuesta real con su signo para obtener +1 a la frecuencia objetivo antes de ponderar. Dividir por el módulo dejaba la respuesta en −1. La función devuelve una corrección normalizada que se suma una sola vez. Mantener el peso de la tercera derivada y el ajuste de Handheld sin inversiones adicionales. [Prueba de regresión](../Reportes/PruebasVM/PVM/testAccelerationSign.m). Los resultados previos del barrido de movimiento y la primera comparación PVMHC corresponden al signo anterior. Esta decisión no altera la rama de color de EVM.

## Videos de entrada por colección

En [Data/Originales](../Data/Originales/) se reúnen videos de entrada por procedencia. Se usan los recortes listos para magnificar, como los diez AVI de análisis de CASME. Los enlaces físicos NTFS mantienen operativas las rutas anteriores y comparten el contenido. Por solicitud del usuario, cada colección incluye también un `Parametros_evaluacion.txt` con una ficha por entrada. Distinguir las condiciones publicadas, los ajustes de pruebas locales y las recomendaciones. En PVMHC, excluir las comparaciones de Referencias_publicadas de las entradas. Guardar el resto de la documentación y los metadatos fuera de Originales y evitar contar dos veces las rutas del [inventario](../Data/inventario_originales.csv).

## Ubicación de los programas de resultados

Por indicación del usuario, guardar en `Data/resultados`, junto al ensayo correspondiente, los programas de evaluación externa, calibración, preparación, comparación, montajes e informes específicos de resultados. Mantener allí también sus instrucciones. Los programas llaman a los algoritmos y complementos compartidos de `AlgorritmoVM` sin copiarlos. Dentro de `AlgorritmoVM` limitar las modificaciones a los algoritmos y sus complementos. Conservar el evaluador general ya integrado en la aplicación.

## Señal tratada por los complementos de Color en AlgorritmoVM

En los [primeros planos de la figura 9](../Data/resultados/Paneles_EVM/15095552/Figura9/PROTOCOLO.md) el criterio principal es la separación de las regiones por CNR espacial, complementada con caída de señal respecto a la referencia y error frente al TIFF. La relación temporal de 4 Hz del módulo completo por sí sola no mide la separación de un defecto local. Mantener separadas estas dos preguntas y las ondas del mismo grupo de celdas.

Desde el 17 de diciembre de 2026, por indicación del usuario, continuar el trabajo de magnificación y comparación en [AlgorritmoVM](../AlgorritmoVM/README.md). Las tres familias admiten Ideal y Guided Filter tanto en I/Q como en Y. En capturas monocromas se usa Y porque los tres canales RGB son iguales y la crominancia carece de la variación buscada. PVM y Riesz en modo Color modifican amplitudes y residuo conservando la fase. No trasladar las conclusiones de este ensayo a los algoritmos de movimiento. Para paneles se mantiene el [protocolo de calibración y comparación](../Data/resultados/Paneles_EVM/15095552/Familias4Hz/PROTOCOLO.md) y se distinguen los resultados fuera del margen de ganancia.

Se mantiene I/Q como opción inicial para comparar las tres familias con la misma señal cromática. El filtro guiado opera por separado en los incrementos de I y Q, con el canal de entrada correspondiente como guía. En EVM se ofrece además una rama de luminancia Y en el tercer nivel gaussiano para probar las adaptaciones de BVMF y Jerk-Aware sobre intensidad. Así se distingue el umbral de luminancia de BVMF del umbral de desplazamiento de su variante de fase. Las comparaciones con los controles ideal y guiado deben usar el mismo canal y la misma ROI. Las condiciones de la encuesta existente se conservan. [Fuentes, implementación y pruebas](../AlgorritmoVM/README.md)

## Condiciones por criterio en la entrega web

Las cuatro escenas siguen apareciendo en cada sección. Para la elipse y el motor se permite una segunda ganancia nominal según el criterio de la pregunta. EVM, PVM y Riesz usan la misma ganancia dentro de cada condición. El índice v2 reúne en una presentación únicamente las preguntas asociadas a esa versión del video. Se deben interpretar los resultados por escena, método, pregunta y condición. [Mediciones y asignación](../Data/resultados/EncuentaFinal/AJUSTES.md)

## Secciones de evaluación de la vibración

La encuesta permite que un participante prefiera un método para distinguir el movimiento y otro para verlo con mayor naturalidad. ACR y PC preguntan por claridad, trayectoria, naturalidad, forma del borde y valoración general. En DSIS se valora la molestia de las alteraciones introducidas con respecto al original. La oscilación amplificada en la zona indicada forma parte del efecto buscado. Se aplicó el mismo diseño de presentación que en color, con los tres pares por escena y las dos posiciones equilibradas dentro del bloque. [Encuesta y escalas](../Data/resultados/encuesta/README.md)

## Secciones de evaluación del color

El cuestionario presenta tres bloques de 12 ensayos para las cuatro escenas de color. ACR usa un único procesado y cinco escalas específicas. DSIS presenta primero la referencia y después el procesado y usa cuatro escalas de molestia. PC presenta A y B en secuencia para los tres pares de métodos por escena y registra cinco elecciones. La posición A/B se contrabalancea por par entre las cuatro escenas. El CSV exporta la correspondencia exacta entre posición y método de cada ensayo. [Uso e interpretación del CSV](../Data/resultados/encuesta/README.md)

## Comparación de familias en el bloque de color

La encuesta compara EVM Ideal, pirámide orientable de amplitud y pirámide de Riesz de amplitud. Una banda temporal común y la ganancia nominal α = 10 permiten medir la ganancia efectiva obtenida en cada escena. Los identificadores del bloque terminan en `_color` para distinguir las respuestas del material previo. [Implementación, bibliografía y mediciones](../Data/resultados/encuesta/metodos_color.md)

## Tono localizado en el rostro para el bloque UBFC

Se sustituyó la muestra cromática lateral por una presentación anatómica común de geometría fija. Cada mejilla expresa la señal medida en esa región. Las bandas proceden del pico de PPG individual y la comparación conserva la misma escala de lectura en la referencia y las tres opciones. Los identificadores de escena empiezan por `color/rostro_tono_`. [Fundamento y verificación](../Data/resultados/encuesta/color_rostros.md)

## Cambio de presentación en los casos reales de color

La observación de movimiento facial en los paneles completos motivó localizar la pregunta en el tono de la mejilla. Por ello, el piloto muestra la piel real junto a una muestra cromática a luminancia fija, con la misma escala de lectura en el original y las tres alternativas. La comparación evalúa percepción del color local bajo esa presentación. Los CSV identifican las escenas revisadas con códigos nuevos. [Protocolo y controles](../Data/resultados/encuesta/revision_escenas.md)

## Presentación presencial de las ocho escenas de encuesta

Cada participante ve el original junto con una salida de cada familia, identificadas por letras cuya correspondencia cambia entre escenas. Para escoger la variante de EVM se fijó un criterio común de amplitud a la frecuencia de interés, saturación y validez del seguimiento. Las tres variantes permanecen disponibles para auditar esa elección. La pregunta mide preferencia visual con esta selección de filtros y ganancias. El [protocolo de la encuesta](../Data/resultados/encuesta/README.md) documenta la selección y las condiciones de presentación.

## Adoptadas en esta configuración — 2026-12-07

| Decisión | Motivo y alternativa descartada |
| --- | --- |
| AGENTS en raíz y contexto temático en Codex | Arranque breve y lectura selectiva; se descarta depender del historial o cargar toda la documentación siempre |
| Skills únicas en `.agents/skills` y agentes únicos en `.codex/agents` | Formatos nativos de proyecto; Codex mantiene sólo inventarios. Se descartan duplicados, instalaciones globales y rutas dependientes de una cuenta |
| Sin modelo, proveedor, secretos ni permisos fijados en las definiciones | Favorece otros modelos/cuentas; no elude políticas del entorno |
| Cuatro habilidades y tres agentes con funciones concretas | Contexto, código, evidencia y referencias cubren el trabajo visible. El principal coordina; no se crean agentes separados de simulación o mantenimiento con funciones redundantes |
| Definiciones listas sin ejecutarlas como prueba | La tarea prohíbe múltiples agentes sólo para documentación y nuevos experimentos; validar estructura no exige consumir agentes |
| Distinguir versión histórica y Tesis3 | Hubo cambios de filtros y controles; juntar tablas sin calibración invalidaría la comparación |

## Alcance de Git — 2026-12-31

El usuario amplió el alcance del 15 de diciembre para que otras sesiones puedan recuperar el contexto desde Git. Además de `AlgorritmoVM/`, `Referencias/`, `TT_Overleaft/`, `Reportes/` y [`.gitignore`](../.gitignore), se admiten [AGENTS.md](../AGENTS.md), los Markdown de `Codex/`, las habilidades y sus recursos en `.agents/skills/` y los perfiles `.codex/agents/*.toml`.

Esta decisión sustituye la exclusión general de Codex del 8 de diciembre. Las excepciones explícitas a `/*` mantienen fuera de Git la configuración personal, `AGENTS.override.md` y la herramienta local de migración de videos. Se conservan las exclusiones de datos, videos, salidas por método, cachés y temporales de LaTeX.

## Videos reunidos por procedencia — 2026-12-10

Por solicitud del usuario, todos los videos sueltos existentes se movieron a Data. Se agrupan por dataset/institución/paper (CASME_II, MIT, Dragonetti_2025), material generado por el proyecto (Tesis) y autor pendiente (Sin_identificar). Se conservan árboles de dataset, señales, XML y marcadores asociados, versiones y corridas; no se fusionan ni eliminan duplicados preexistentes. El inventario de rutas anterior/actual es la referencia para logs y documentos históricos. No se asigna autor por el modelo de cámara ni se presenta la pertenencia a una colección MIT como autoría individual de cada clip. La migración cubre archivos existentes; no cambia las rutas de guardado de todas las GUI.

## Decisiones científicas documentadas antes de esta sesión

- **Comparación principal:** EVM, PVM y Riesz; métodos complementarios declarados como adaptaciones de Tesis3. Fuente: [protocolo](../Tesis3/documentacion/EVALUACION_Y_FILTROS.md).
- **Calibración separada:** comparar calidad con ganancia observada comparable y separar calibración de evaluación final. Una alpha igual no asegura una amplificación igual. Fuente: [metodología](../TT_Overleaft/sections/Metodologia/borrador_metodologia.tex).
- **Estimador con signo y ROI:** el RMS de diferencias de luminancia se retiró del registro anterior porque puede duplicar frecuencia; la calidad se obtiene en el evaluador independiente, con original y referencia ideal diferenciados. Fuente: protocolo Tesis3 y `codigo/methods/README.md`.
- **Filtros corregidos en Tesis3:** simetría de máscara ideal/FIR, normalización Butterworth, conversión IIR, conservación de cuadros, control EVM alpha=0, orientación Jerk-Aware y coordenadas Handheld. No se atribuyen estas correcciones a las corridas históricas. Fuente: [VALIDACION](../Tesis3/documentacion/VALIDACION.md).
- **Handheld con ROI manual:** no se implementó GrabCut; se evita otra dependencia y se declara la selección espacial explícita. RGOMP y umbrales son adaptaciones; no atribuir equivalencia exacta al artículo. Fuente: [métodos](../Tesis3/Evaluacion/codigo/methods/README.md).
- **Bibliografía central:** una entrada por obra; separar Jerk-Aware 2018 de Wild 2019 y no inventar Nandana2020. La integración previa utilizó una referencia verificable de Yadav sin declararlas sinónimas. Fuente: [revisión bibliográfica](../Reportes/Revision_Bibliografia.md).

## Presentación de Metodología — 2026-12-08

Por solicitud del usuario, el capítulo utiliza explicaciones operativas y tablas, con sólo dos ecuaciones básicas para el tiempo de captura y la ganancia medida; las deducciones se consultan en el marco teórico. Se descarta repetir formulaciones matemáticas extensas en la descripción del procedimiento.

El texto visible identifica EVM, PVM, Riesz y los algoritmos complementarios por su nombre, mientras distingue el ensayo inicial de los algoritmos ajustados. Los nombres de carpetas, rutas de inclusión y registros internos se conservan para mantener la trazabilidad, sin presentarlos como nombres de algoritmos. Afecta a `sections/Metodologia`, al capítulo principal y a dos referencias dependientes de Desarrollo.

## Diseño real sin sensores adicionales — 2026-12-08

El usuario indicó comenzar desde cero, excluir sensores y considerar PVC, tubo metálico y madera. Se toma esta restricción para la [propuesta de estructura](../Reportes/diseno_estructura_real/README.md). La cámara y las marcas ópticas permiten comparar salidas respecto al original, con incertidumbre compartida; no proporcionan por sí solas una validación física independiente.

Como alternativa a construir tres maquetas completamente diferentes, se propone reutilizar base, pisos y marcas, cambiando las cuatro columnas y sus alojamientos. Así se reduce la variación simultánea de geometría y apariencia. Esta solución, sus dimensiones y el protocolo siguen propuestos; la aclaración de materiales nominales del apartado siguiente todavía requiere muestras, cámara y fabricación.

## Aclaración de tuberías y disposición de las mordazas — 2026-12-09

El usuario especificó PVC de agua y tubería galvanizada nominales de ½ pulgada, todavía sin comprar. Se sustituyen las secciones pequeñas de PVC y aluminio del primer boceto. El [detalle de uniones](../Reportes/diseno_estructura_real/uniones_mordazas.md) propone el tubo continuo a través de pasos holgados Ø26, con mordazas de fricción sobre los pisos. Se descarta usar la perforación holgada como elemento de sujeción o perforar los tubos para anclarlos.

Se proponen pisos de 12 mm y ejes a 50 mm de sus bordes para alojar los bloques de 70 × 70 × 30. Los M6 cierran las mitades y los M5 las fijan al tablero; las ranuras de montaje permiten su pequeño desplazamiento de cierre. Los diámetros de canal se adaptan a muestras medidas, en vez de convertir automáticamente ½ a 12.7 mm. La sección de madera permanece propuesta.

La elección de galvanizado de ½ exige revisar masa, rigidez y cámara; se descarta trasladar automáticamente el rango deseado 2–15 Hz y la propuesta de 120/240 FPS del boceto anterior. No se ha cerrado la respuesta dinámica, una capacidad de carga ni un par de apriete.

## Corte láser limitado a MDF de 3 mm — 2026-12-09

El usuario confirmó que su taller sólo corta MDF de 3 mm. Se toma esa disponibilidad como restricción de fabricación. Se propone estudiar pisos con cinco láminas completas pegadas, conservando exterior y perforaciones, como alternativa a cortar una placa única gruesa. El número de capas y adhesivo todavía no están seleccionados definitivamente. Se descarta tratar cinco láminas sueltas como una placa rígida de 15 mm.

Espesor, masa, unión entre capas y curado influyen en el escenario físico; mantener su construcción constante entre los tres juegos de columnas. La restricción de corte no autoriza pruebas ni acredita frecuencias, rigidez o capacidad del laminado. Al concretar la propuesta del primer prototipo se actualizaron ficha y dibujos a cinco capas de MDF y mordazas PETG; el contrachapado de 12 mm corresponde al boceto previo.

## Concreción propuesta del primer prototipo — 2026-12-09

Se propone MDF laminado de cinco capas completas de 3 mm por piso y mordazas PETG en dos mitades para dar una única geometría de partida compatible con el corte láser disponible y la consulta sobre impresión 3D. Se mantienen ejes, base, columnas y luces; M5 × 60 sustituyen a los M5 × 55 de los pisos del boceto de 12 mm. La base gruesa se prepara por carpintería. Estas elecciones son una recomendación para el prototipo, sin adopción, compra ni validación física confirmadas; la alternativa artesanal de mordazas se conserva. No se atribuyen al artículo benchmark, que usa aluminio. Archivos afectados: ficha, detalle y tres esquemas en `Reportes/diseno_estructura_real`.

## Detalle geométrico de fabricación y corrección de base - 2026-12-10

Se dimensionan las dos mitades impresas con separación inicial de 1 mm dentro de la envolvente 70 × 70: cada mitad mide nominalmente 34.5 × 70 × 30 antes de huecos. El canal se fija con muestra, no por el diámetro nominal de media pulgada. Se entregan planos A3, SVG y SCAD paramétrico; ninguna de estas salidas acredita carga o dinámica.

Para permitir el cierre de las mitades también en la base se especifican ocho ranuras 8 × 6. Se amplía el rebaje inferior de Ø18 a Ø22, manteniendo profundidad 15 y material residual 21, con arandela inferior Ø15. Se cambia sólo el perno de base de M5 × 60 a M5 × 65: con arandela superior de 1 y cuerpo de 30, la punta queda nominalmente 2 mm por encima de la cara inferior y permite tuerca/arandela. Es una comprobación de apilamiento, no de resistencia. Se mantienen M5 × 60 en pisos y M6 × 90 de apriete. Verificar herrajes reales antes de multiplicar piezas.

## Productos de conduit y ajuste de canal - 2026-12-16

Para los productos ahora indicados por el usuario, PVC pesado Pacífico y EMT Kubiec de ¾, se cambia la referencia del canal de Ø21.5 a Ø23.6, manteniendo pasos Ø26 y posiciones de pernos. Se apoya en referencias de línea de aproximadamente 23.4, sin dar por verificadas las unidades de tienda. Medir ambas muestras y probar un primer alojamiento antes de cerrar el diámetro. El anuncio de 0.51 kg para el EMT no concuerda con la masa de referencia Fuji; confirmar variante/pesaje en vez de usarlo para predecir frecuencias.

Los palos de escoba sustituyen al listón rectangular como opción de madera; requieren canal circular propio y comprobación del paso de piso. Se deja el parámetro de madera sin medida y se conserva la variante rectangular sólo como antecedente. El usuario confirma que las mordazas siguen sin agujeros. Esta adaptación no autoriza ensayos ni demuestra capacidad de la unión.

## Todavía sin decidir o demostrar

No consta selección definitiva de escenas reales, protocolo final aprobado, piloto/encuesta completados, comparación experimental de complementos, adquisición completa ni cumplimiento de tiempo real. No rellenar esos vacíos por inferencia.

Para nuevas decisiones añadir fecha, elección, evidencia, motivo, alternativa descartada y archivos afectados. No acumular aquí un historial de todos los cambios editoriales.

## Filtro guiado de He, Sun y Tang — 2026-12-10

Los dos PDF locales comparten el mismo operador; se ofrece una entrada en la GUI Filtros. Se usa la formulación escalar, adecuada al canal de luminancia reconstruido por PVM. Guiar únicamente el incremento con la luminancia original permite conservar la textura del cuadro cuando el incremento es cero. El filtrado se realiza en la resolución de salida. GDGIF conserva su punto de aplicación por escala. La integración y los parámetros están descritos en [métodos](../Tesis3/Filtros/codigo/methods/README.md).

## Antecedente del protocolo presencial y del rendimiento por ejecución

Actualización del 18 de diciembre de 2026. Nombre_Complemento se obtiene de los parámetros utilizados y determina el indicador Complemento. La configuración base se identifica con Ninguno. Filtro_Temporal distingue el filtrado temporal de los complementos espaciales. Tipo_Magnificacion separa Movimiento de Color, que incluye Y e I/Q. El esquema de 36 columnas se inicia en v2 si no existe un histórico. Ante registros de 32, 33 o 34 columnas se conserva la evidencia y se pasa a la siguiente versión, hasta v5. El resumen y el guardado comparten la selección de archivo. Se admite una ruta explícita para consultar una serie anterior.

Se adopta la meta de 24 sesiones válidas del diseño presencial y del cálculo 90 × 24 del texto entregado. La mención aislada de 35 participantes correspondía al diseño remoto previo. Para concretar los seis métodos de rendimiento, se proponen EVM, PVM, Riesz, BVMF, Jerk-Aware y Handheld; el bloque subjetivo compara los tres primeros. El factor R usa duración de captura y sólo clasifica corridas completas. El CSV v2 conserva por separado la procedencia de las mediciones con el nuevo esquema y el resumen cuenta cuántos valores sustentan cada estadístico.
## Carpeta de depuración AlgorritmoVM

El procesador unificado usa el flujo de guardado y medición de Evaluación con la reconstrucción de Filtros para GF2D. Ambas variantes compartían el resto de los algoritmos principales. Se conservan las funciones públicas de matlabPyrTools para clip, pyrBand y pyrBandIndices y la implementación privada de Riesz en su ámbito original. El iniciador configura únicamente rutas internas. Los ajustes futuros de integración se depuran en esta carpeta. Tesis2 y Tesis3 conservan su procedencia histórica.

Por solicitud del usuario, EVM y PVM mantienen copias independientes de matlabPyrTools para depurarlas por separado. La GUI selecciona la biblioteca al ejecutar cada familia. Riesz conserva su propia pirámide privada.
