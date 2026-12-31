# Estado y punto de continuación

## Encuesta, rendimiento y resultados de las estructuras · 31 de diciembre de 2026

Se actualizó la [Metodología](../TT_Overleaft/sections/03_Capitulo3_Metodologia.tex), apartados 4.11 y 4.12, y se integraron en [Resultados](../TT_Overleaft/sections/04_Capitulo4_Resultados.tex) los apartados 5.6 a 5.8. La [encuesta publicada](https://sebas03ch.github.io/Encuesta-magnificacion/Evaluacion_tesis/) coincide con la revisión `bf35ca39`. Utiliza una sola adaptación de CCR para movimiento y color, con cinco categorías y presentación simultánea. Se verificaron las referencias de UIT-T P.910 de octubre de 2023 y UIT-R BT.500-15 de mayo de 2023 y se explicaron las diferencias con el procedimiento de P.910. Los tres artículos sobre redes del mensaje no sustentan esta metodología.

El usuario autorizó utilizar las tablas del adjunto `e3f2585e-a476-4bca-9db0-ecac98dad0f8` como fuente de los [resultados subjetivos](../TT_Overleaft/sections/Resultados/evaluacion_subjetiva.tex). Se comprobaron los totales de 25 sesiones, 3000 respuestas y 600 preferencias generales. Con los recuentos por persona se recalcularon las seis pruebas exactas de signos y la corrección de Holm. El menor valor ajustado fue 0,064. Los intervalos de confianza se conservaron como datos comunicados. El siguiente paso, E4, requiere las respuestas anonimizadas para reproducir el remuestreo y verificar la asignación de cada par.

Se contrastó el [rendimiento](../TT_Overleaft/sections/Resultados/rendimiento.tex) con las 24 ejecuciones de [Mediciones3](../Data/Mediciones3/AlgorritmoVM/Comparacion_VM.csv) y con el código de medición de CPU y memoria. Los [resultados de las estructuras](../TT_Overleaft/sections/Resultados/estructuras.tex) usan siete pares de grabaciones y cinco pares con el mismo límite de hilos para los tiempos. Se incorporaron cuatro figuras en TikZ con los datos disponibles. No se ejecutaron nuevos experimentos ni se modificaron la encuesta o los datos originales.

XeLaTeX y BibTeX generaron [el PDF](../TT_Overleaft/main.pdf) de 163 páginas con 54 claves citadas de 83 entradas, sin claves duplicadas, citas pendientes ni desbordamientos. Se revisaron las páginas 114–121, 145–156 y 162–163. El bloqueo temporal de escritura del PDF se resolvió al liberarse el archivo. La última compilación directa de XeLaTeX finalizó con código 0. La vista integrada agotó su tiempo de espera. XeLaTeX conserva un diagnóstico de espaciado al partir la tabla 3.1 del estado del arte, que se comprobó visualmente en las páginas 74 y 75.

## Metodología de la comparación por pares y depósito académico · 31 de diciembre de 2026

Se integraron en [Metodología](../TT_Overleaft/sections/Metodologia/borrador_metodologia.tex) los apartados 4.6.4 y 4.7, de acuerdo con los objetivos 3 y 4 de la [denuncia firmada](../Reportes/Chunchi-Suarez_DenunciaUIC/Chunchi_Suarez_DenunciaUIC_Firmada.pdf). Se comprobó el [inventario](../Data/resultados/CamaraPropia/inventario.csv) de 17 archivos y 6918 cuadros. Al cruzar [mediciones](../Data/ComparacionFPS/CamaraPropia/mediciones.csv), [diagnósticos](../Data/ComparacionFPS/CamaraPropia/Analisis/diagnostico.csv) y [cambios por toma](../Data/ComparacionFPS/CamaraPropia/Analisis/cambios_por_toma.csv) se verificaron 189 salidas de 243, dos comparaciones de 63 contrastes, las relaciones de amplitud y residuo y 15 tiempos por método y procedencia con el mismo límite de hilos. Solo se consultaron datos existentes. La selección de materiales procede del adjunto del usuario.

Se verificaron las fuentes de Wolbach, Creative Commons y Zenodo y se incorporaron tres entradas únicas a la [bibliografía](../TT_Overleaft/Bibliografia.bib). XeLaTeX y BibTeX generaron [el PDF](../TT_Overleaft/main.pdf) de 149 páginas sin referencias pendientes. Se revisaron visualmente las páginas 98 a 102, los índices y las referencias. Al retomar Resultados, separar las medianas de siete pares de las del informe general de ocho Sony. Para la publicación futura sigue pendiente D9. No se ejecutaron algoritmos, se crearon paquetes ni se difundieron videos.

La vista previa integrada informó que no localizaba Latin Modern Mono por nombre. En [main.tex](../TT_Overleaft/main.tex) se indicó la misma fuente mediante sus archivos OpenType con las escalas originales. La compilación local de XeLaTeX se verificó con ese ajuste. El último intento de la vista integrada agotó el tiempo de espera, por lo que sigue sin verificarse en ese motor.

## Contexto de Codex en Git · 31 de diciembre de 2026

Se ajustó [`.gitignore`](../.gitignore) para compartir el contexto del proyecto. La simulación con `git add --dry-run -- .gitignore AGENTS.md Codex .agents/skills .codex/agents` incluyó la regla de Git y 28 archivos de contexto. El cliente mostró las seis habilidades y los tres perfiles. Se comprobaron los destinos internos del contexto y las exclusiones de configuración local, datos, videos y temporales. Se sustituyeron cuatro rutas con el nombre de usuario de Windows por referencias independientes de la cuenta.

Tras la simulación, el usuario autorizó el commit y la publicación en GitHub de este contexto, `.gitignore` y los demás cambios de las carpetas permitidas. Antes del commit, `main` y la rama remota coincidían en `7a175c8`. La revisión de las cuatro carpetas detectó cambios únicamente en `TT_Overleaft/`, incluida la retirada previa de `04_Desarrollo.tex` y de su llamada en `main.tex`. Al retomar el proyecto desde Git, comprobar la revisión según la [guía de compatibilidad](config/COMPATIBILIDAD.md) y consultar los [pendientes](PENDIENTES.md).

## Cámara propia · lote de fps verificado el 31 de diciembre de 2026

El [registro final](../Data/ComparacionFPS/CamaraPropia/cola_20261231_003044.log) confirma el último montaje de M94 con α = 20 y la salida del controlador a las 02:27:48. El [índice](../Data/ComparacionFPS/CamaraPropia/index.html) indica «Lote verificado». Se cotejaron los MP4 y sus metadatos para las 17 tomas. Hay 243 salidas con 63 567 cuadros y 51 comparativos con 20 754 cuadros. Se comprobaron 513 filas en mediciones.csv y 90 en pares.csv. El último [registro de recursos](../Data/ComparacionFPS/CamaraPropia/recursos.jsonl) de cada toma confirma la liberación del temporal sin pilas pendientes. No quedan videos por generar en esta campaña. La siguiente tarea es la revisión técnica de las mediciones y los montajes.

## Cámara propia · reanudación en M93 el 31 de diciembre de 2026

El [registro de la cola](../Data/ComparacionFPS/CamaraPropia/cola_20261231_003044.log) confirma la reanudación a las 00:30:44 con 55,43 GB libres, prioridad alta y un máximo de ocho hilos de MATLAB. El controlador inicial de esta sesión tiene PID 12024. Se mantuvieron los controles de memoria y disco y se conservó la marca anterior como pausa_20261230_215543.txt.

Se verificaron los 314 cuadros del [comparativo de M93 con α = 10](../Data/ComparacionFPS/CamaraPropia/M93/Comparativo_10/video.mp4) a las 00:33:14 y comenzó EVM de α = 20. En ese punto se habían cerrado 231 de 243 salidas y 47 de 51 comparativos. Continúan M93 con α = 20 y M94. Consultar el [índice](../Data/ComparacionFPS/CamaraPropia/index.html), estado.json y el registro antes de intervenir. Queda por verificar el cierre global.

## Cámara propia · pausa tras PVM de M93 · 30 de diciembre de 2026

El [registro](../Data/ComparacionFPS/CamaraPropia/cola_20261230_044931.log) confirma los 314 cuadros de M93 con PVM y α = 10 a las 22:01:41. La cola se detuvo a petición del usuario a las 22:01:49. Se verificó el cierre de MATLAB y del controlador, la liberación de la carpeta temporal y la presencia del MP4 y sus mediciones. El [índice](../Data/ComparacionFPS/CamaraPropia/index.html) registra 231 salidas, 59 691 cuadros verificados y 46 montajes.

Mantener la marca PAUSA hasta que el usuario solicite continuar. El primer trabajo pendiente es el comparativo de M93 con α = 10. Luego siguen M93 con α = 20 y M94 completo.

## Tabla al inicio del Estado del arte · 30 de diciembre de 2026

El [capítulo 3](../TT_Overleaft/sections/03_EstadoDelArte.tex) abre con un párrafo breve. La tabla 3.1 reúne los dieciséis trabajos de 2012 a 2026 por orden cronológico en las páginas 73 y 74 del [PDF local de 144 páginas](../TT_Overleaft/main.pdf). En esa última página comienza la comparación entre los métodos que amplifican las variaciones de intensidad y los que modifican la fase local. El análisis de la brecha de investigación cierra el capítulo en la página 83.

Se mantuvieron las cinco figuras y se cotejaron las claves y la frecuencia de las citas con la versión anterior. Tras compilar con XeLaTeX y BibTeX se revisaron la presentación de la tabla, su única entrada en el índice y el inicio de la sección 3.1. La última pasada terminó sin advertencias ni referencias pendientes. Con la nueva paginación, la arquitectura se encuentra en la página 85 y las tres capturas de la interfaz en las páginas 116 a 118. Se actualizó la [guía de redacción](ESTILO_TESIS.md). El cambio fue documental y la continuación sigue en [D1](PENDIENTES.md).

## Interfaz gráfica en Resultados · 30 de diciembre de 2026

En el [PDF de 146 páginas](../TT_Overleaft/main.pdf), la [arquitectura del sistema](../TT_Overleaft/sections/Desarrollo/arquitectura_interfaz.tex) se mantiene en Metodología, sección 4.2, figura 4.1 de la página 87. El [capítulo de Resultados](../TT_Overleaft/sections/04_Capitulo4_Resultados.tex) comienza con el [sistema implementado en MATLAB](../TT_Overleaft/sections/Resultados/interfaz_matlab.tex). Las figuras 5.1, 5.2 y 5.3 muestran el procesamiento, la evaluación objetiva y la comparación sincronizada en las páginas 118, 119 y 120. La comprobación de dos ciclos comienza en 5.2 y los tiempos de las ocho escenas se interpretan en 5.6.

Se ajustaron los párrafos de apertura y el salto de página de la primera captura. Se cotejaron las etiquetas, las ecuaciones, las imágenes originales y los índices. La última compilación con XeLaTeX terminó sin advertencias. Se revisaron visualmente las cuatro páginas y se comprobaron los enlaces entre capítulos. Se actualizaron la guía de estilo y la habilidad local de Overleaf. No se ejecutaron ensayos ni se regeneraron capturas. La continuación documental sigue en [D1](PENDIENTES.md).

## Reorganización en Metodología y Resultados · 30 de diciembre de 2026

Se retiró el capítulo independiente de Desarrollo de [main.tex](../TT_Overleaft/main.tex). En el [PDF de 146 páginas](../TT_Overleaft/main.pdf), el capítulo 4 ocupa las páginas 86–120. Incluye el diagrama y las tres capturas en las páginas 87–90, la generación de las entradas, la [implementación en MATLAB](../TT_Overleaft/sections/Metodologia/implementacion_matlab.tex) y los procedimientos de medición. El [capítulo 5](../TT_Overleaft/sections/04_Capitulo4_Resultados.tex) ocupa las páginas 121–140 y sustituye el contenido heredado por las comprobaciones, las señales internas, las mediciones de los MP4 y los tiempos de procesamiento.

Se cotejaron las amplitudes con [el control de dos ciclos](../Data/resultados/EncuentaFinal/Sinteticos_AB/Etapas/control_breve.csv) y [los estímulos de 300 cuadros](../Data/resultados/EncuentaFinal/Sinteticos_AB/Control_MP4.csv). La tabla 5.3 resume las 24 ejecuciones de [Mediciones3](../Data/Mediciones3/AlgorritmoVM/Comparacion_VM.csv). Se mantuvieron separados los tres ensayos. Se verificaron las ecuaciones, las figuras, las claves y la numeración de los seis capítulos. Tras ajustar el cierre de Metodología, se compiló de nuevo con XeLaTeX, se revisaron los índices y las referencias y se inspeccionaron visualmente páginas de ambos capítulos. No se ejecutaron nuevos ensayos ni se intervino en la cola de cámara propia.

La continuación documental es [D1](PENDIENTES.md). Conclusiones y recomendaciones pasa a ser el capítulo 6. Este capítulo y los dos resúmenes conservan texto de otro proyecto. No se han incorporado respuestas de observadores ni atribuido alcance estadístico a la medición única de rendimiento.

## Cámara propia · reanudación del 30 de diciembre de 2026

La cola se reanudó a las 04:49:32, hora local, tras comprobar el cierre de la sesión anterior y conservar su marca como pausa_20261230_002931.txt. El [registro](../Data/ComparacionFPS/CamaraPropia/cola_20261230_044931.log) confirma prioridad alta y ocho hilos de cálculo en MATLAB. Al arrancar había 58,03 GB disponibles en disco. El controlador tiene PID 14240. Consultar el [índice](../Data/ComparacionFPS/CamaraPropia/index.html) y estado.json antes de intervenir.

Se retomó C0093 con las seis salidas de α = 5 ya verificadas y el comparativo pendiente tras preparar las entradas. En el momento de reanudar había 78 salidas y 12 montajes. La cola continuará con α = 10 y 20 y las tomas restantes. Las dos campañas anteriores de Camara1080 siguen en pausa.

## Redacción de los capítulos de magnificación · 30 de diciembre de 2026

Se aplicó la [guía de escritura](ESTILO_TESIS.md) a los capítulos 1 a 5 activos de [la tesis local](../TT_Overleaft/main.tex). Se revisaron los antecedentes y el alcance, la explicación de las ecuaciones, la organización temática de la revisión bibliográfica y la relación entre los procedimientos, las figuras y las mediciones. En Metodología y Desarrollo se distinguieron los estímulos completos, la comprobación de dos ciclos, el registro de rendimiento de una ejecución por combinación y la encuesta pendiente de aplicación.

Se cotejaron los objetivos, los 139 entornos de ecuación, las etiquetas y las claves citadas con las fuentes previas a la adaptación. La última pasada de XeLaTeX produjo un [PDF de 144 páginas](../TT_Overleaft/main.pdf) sin referencias pendientes. Se comprobaron los límites del texto de las páginas 16–137 y se inspeccionaron visualmente las aperturas de capítulo, tablas y figuras seleccionadas. Se corrigieron los saltos que separaban la explicación de los mapas de procesamiento. Las figuras 5.1 a 5.4 de arquitectura e interfaz se encuentran ahora en las páginas 111–114.

Se trabajó en las fuentes locales, sin publicar en Overleaf ni ejecutar nuevos ensayos. La continuación corresponde a [D1](PENDIENTES.md). Resultados, Conclusiones y recomendaciones, Resumen y Abstract aún contienen texto de la plantilla ajeno a la magnificación y quedaron fuera de esta revisión.

## Objetivo específico 2 · arquitectura e interfaz en Desarrollo · 30 de diciembre de 2026

En la organización anterior, el capítulo 5 incorporaba el [diagrama de arquitectura y las vistas de la interfaz](../TT_Overleaft/sections/Desarrollo/arquitectura_interfaz.tex). En el [PDF](../TT_Overleaft/main.pdf), la figura 5.1 distingue las rutas de movimiento y color. Las figuras 5.2 a 5.4 corresponden al procesador, al evaluador y al comparador. Se obtuvieron con `exportapp` de MATLAB R2024a desde [iniciar_vm](../AlgorritmoVM/iniciar_vm.m). Las dos primeras muestran controles iniciales. La última abre O01 del [consolidado de Mediciones3](../Data/Mediciones3/AlgorritmoVM/Comparacion_VM.csv).

Se cotejaron las funciones, las tres filas de O01 y las diferencias de tiempo total, descomposición y reconstrucción entre PVM y Riesz. Se compiló con XeLaTeX y se revisaron las páginas 120–123. Las capturas documentan la operación de la interfaz. No se procesaron videos ni se repitieron ensayos. La aplicación del cuestionario y la campaña de rendimiento siguen pendientes según E4 y E5. Para continuar la redacción de resultados, partir de [D1](PENDIENTES.md) y conservar la separación entre las pruebas breves, los estímulos y las ejecuciones de rendimiento.

## Estilo de la tesis en Overleaf y PDF · 30 de diciembre de 2026

Se incorporó el estilo solicitado a [tesis-overleaf](../.agents/skills/tesis-overleaf/SKILL.md) y [tesis-pdf](../.agents/skills/tesis-pdf/SKILL.md). La [guía común](ESTILO_TESIS.md) identifica el trabajo de Palaguachi y León y las páginas consultadas. AGENTS, el perfil de redacción y las habilidades de referencias y análisis remiten a esta pauta.

Se validaron las seis habilidades, las interfaces nuevas, los tres perfiles TOML y los enlaces pertinentes. Se cotejaron los siete capítulos activos, las macros y la ecuación de ganancia del ejemplo con las fuentes TeX. El encargo fue de configuración editorial. Se conservaron intactos la tesis, su PDF y los ensayos en pausa. En la próxima sesión comprobar el descubrimiento de las habilidades y, al recibir un encargo de escritura, localizar el apartado desde [main.tex](../TT_Overleaft/main.tex).

## Cámara propia · pausa solicitada y completada el 30 de diciembre de 2026

El [registro de MATLAB](../Data/ComparacionFPS/CamaraPropia/cola_20261229_181231.log) confirma el cierre de PVM de C0093 a 1000 Hz con α = 5 y 588 cuadros a las 00:48:03. El controlador terminó a las 00:48:16. Se verificó el cierre de los procesos y la liberación del TEMP privado, sin pilas pendientes y con 57,92 GB libres. El [índice](../Data/ComparacionFPS/CamaraPropia/index.html) conserva 78 de 243 salidas, 24 633 cuadros de salida y 12 de 51 montajes. C0070, C0075, C0077 y C0078 están completas. C0093 tiene los seis videos de α = 5 ya comprobados.

Se mantiene la [marca PAUSA](../Data/ComparacionFPS/CamaraPropia/PAUSA) hasta que se solicite continuar. El primer trabajo pendiente tras preparar la entrada de C0093 es el comparativo de α = 5. Después siguen α = 10 y 20 y las tomas restantes. Verificar procesos, renombrar la marca y usar [Iniciar.ps1](../Reportes/PruebasVM/CamaraFPS/Iniciar.ps1) según la [guía](../Reportes/PruebasVM/CamaraFPS/README.md).

## Cámara propia · prioridad y multihilo · 29 de diciembre de 2026

Durante Riesz α = 10 a 1000 Hz de C0077 se elevó la prioridad de MATLAB. El [registro original](../Data/ComparacionFPS/CamaraPropia/cola_20261229_084905.log) confirmó los 828 cuadros de esa salida a las 18:12:07. Windows denegó un reemplazo de estado.json mientras el monitor estaba abierto. El controlador antiguo esperó a MATLAB y salió con error, de modo que su registro de limpieza de C0077 no se llegó a escribir. Se verificaron el vídeo, ambas series de 828 muestras, el cierre de los procesos y la liberación de ese TEMP. El controlador actualizado reintenta la publicación y mantiene la vigilancia de recursos ante fallos del índice. El monitor usa lectura compartida con reemplazo.

Se reanudó a las 18:12:31 con 47 salidas y 7 montajes validados. El [nuevo registro](../Data/ComparacionFPS/CamaraPropia/cola_20261229_181231.log) confirma prioridad alta y límite de ocho hilos de cálculo en MATLAB. PID inicial de la nueva cola 7332. Se reconstruye el intermedio de alta tasa de C0077 y se comprueba el MJ2 de 30 Hz para continuar con PVM α = 10 de 1000 Hz. Consultar el [índice](../Data/ComparacionFPS/CamaraPropia/index.html) y estado.json antes de intervenir. Quedan por comprobar el rendimiento multihilo y el cierre de la campaña.

## Cámara propia · control de fps en curso · 29 de diciembre de 2026

Arrancó la [cola independiente](../Reportes/PruebasVM/CamaraFPS/README.md) desde el [protocolo](../Reportes/PruebasVM/CamaraFPS/PROTOCOLO.md). El [registro inicial](../Data/ComparacionFPS/CamaraPropia/cola_20261229_084905.log) confirma MATLAB R2024a con las rutas locales de AlgorritmoVM y Camara1080, 60,90 GB libres de disco y 1,19 GB de RAM disponible al iniciar. En C0070 se verificaron los píxeles de las dos entradas (11 y 360 cuadros) y se cerraron EVM, Riesz y PVM de 30 Hz con α = 5. Comenzó EVM a 1000 Hz. El [índice](../Data/ComparacionFPS/CamaraPropia/index.html) enlaza los resultados medidos. El cierre del lote y los montajes siguen pendientes de comprobación.

Consultar estado.json, la marca temporal del índice, procesos y último registro antes de intervenir. El controlador inicial tiene PID 6292. No lanzar otra cola si sigue activo. Continuar desde la primera unidad sin verificar si hubo una interrupción. Las pausas de Camara1080 y Camara1080_a20 se mantienen independientes.

## Doce comparativos del control con originales MJ2 · 29 de diciembre de 2026

El [visor de los montajes del control](../Data/ComparacionFPS/SinteticosFPSControl/Comparativos/index.html) reúne O01, O02, O05 y O06 para α = 5, 10 y 20. El [índice general](../Data/ComparacionFPS/00_Inicio.html) enlaza los 24 MP4 de las dos corridas por separado. Se usaron los ocho MJ2 y los 72 AVI ya medidos. No se repitió la magnificación. El [registro](../Data/ComparacionFPS/SinteticosFPSControl/Comparativos/montaje_20261229_131532.log) y los JSON documentan los 11 604 cuadros de 1920 × 1080, ocho paneles por cuadro y error RMS máximo en la malla de 5,626 niveles RGB8. Las muestras de los originales en instantes coincidentes resultaron idénticas. Los nuevos MP4 ocupan 63 666 091 bytes.

Se corrigió la lectura de las rutas anidadas de JSON en MATLAB y se verificó que la reanudación reconociera las doce marcas. El primer tiempo de presentación de los MP4 de MATLAB provocaba un desfase de un cuadro en Edge. El [ajuste del reloj](../Reportes/PruebasVM/SinteticosFPS/Control/reloj_mp4.py) mantuvo los datos codificados y se verificó la decodificación completa de los archivos finales a 30 fps. En Edge se comprobaron 120 posiciones de reproducción, las doce selecciones, el cambio a cámara lenta, la pantalla completa y los 53 enlaces del índice. Se cotejaron nombres, tamaños y fechas de los 453 archivos preexistentes de la carpeta común fuera del índice. No quedan montajes pendientes. Consultar el [protocolo](../Reportes/PruebasVM/SinteticosFPS/MONTAJES.md) si se necesita repetir la comprobación.

## Carpeta común de las comparaciones de fps · 29 de diciembre de 2026

El [índice de la encuesta](../Data/ComparacionFPS/00_Inicio.html) reúne los originales y las dos corridas de O01, O02, O05 y O06. Se trasladaron 443 archivos a [ComparacionFPS](../Data/ComparacionFPS/) y se cotejaron rutas internas, tamaños y fechas de modificación. Los cuatro MP4 compartidos de 30 fps y el código permanecen en su ubicación de proyecto, con accesos directos desde la carpeta común. Se dejaron uniones de directorio locales en las cuatro rutas anteriores de datos para mantener las referencias de los scripts, inventarios y resultados.

Se comprobaron 40 enlaces del índice, los 29 originales sintéticos disponibles del inventario, los vínculos al código y los 144 AVI de los dos informes. Los lectores de ambos lotes devolvieron 72 salidas y 36 pares cada uno. Se revisaron las marcas de los 12 montajes de la corrida inicial y la apertura del reproductor. La organización no requirió un nuevo procesamiento. Abrir el índice para continuar y mantener la pausa anterior.

## Control de la codificación a 30 y 1000 fps · 29 de diciembre de 2026

Se completó la nueva comparación de O01, O02, O05 y O06. [Ocho MJ2](../Data/Originales/Sinteticos/FPSControl/) de 400 × 400 píxeles, 10 s, fase inicial cero y RGB8 sin pérdidas. Los 41 200 cuadros coincidieron con sus ecuaciones y los 400 cotejos de cuadros simultáneos entre tasas dieron error máximo cero. Se añadieron ocho rutas al inventario sin cambiar las filas anteriores, con 219 entradas disponibles. Los originales y resultados del lote previo se conservan.

Se reprocesaron EVM, PVM y Riesz para α = 5, 10 y 20. El [registro](../Data/resultados/SinteticosFPSControl/proceso_20261229_051021.log) y el [control de resultados](../Reportes/PruebasVM/SinteticosFPS/Control/PROTOCOLO.md) documentan las 72 salidas, 370 800 cuadros y 36 pares. Verificación adicional de los 72 MAT previos al AVI por DFT y las 7200 muestras de salida a instantes comunes. Diferencia máxima de amplitud frente al ajuste de 7,105 × 10⁻¹⁴. Se revisaron las cuatro páginas del [PDF](../Data/resultados/SinteticosFPSControl/Informe_control_fps.pdf), las 36 selecciones y los enlaces de los AVI del [visor](../Data/resultados/SinteticosFPSControl/informe.html). Se corrigió la escala temporal del gráfico interactivo para expresar 0 a 9,9 s.

La mediana de |ΔG| entre tasas fue 0,457 % antes del AVI (32/36 pares por debajo del 1 %), 0,339 % en los AVI nuevos y 3,472 % en los AVI anteriores. R de salida aumentó en 17/36 AVI del control frente a 36/36 del lote anterior. Consultar el [detalle por par](../Data/resultados/SinteticosFPSControl/efecto_fps.csv) para interpretar las diferencias. Solo se ensayaron estas señales y la misma fase inicial, sin réplicas. No queda procesamiento pendiente de esta solicitud. Conservar la pausa del lote anterior y usar este control para preguntas de muestreo con codificación igualada.

## Montajes de los cuatro sintéticos y análisis técnico · 29 de diciembre de 2026

Se generaron [12 comparativos](../Data/resultados/SinteticosFPS/Comparativos/index.html) de O01, O02, O05 y O06 con α = 5, 10 y 20 a partir de los ocho originales correspondientes y de las 72 salidas existentes. No se volvió a ejecutar la magnificación. El [protocolo](../Reportes/PruebasVM/SinteticosFPS/MONTAJES.md) detalla las filas de 30 y 1000 fps, la reproducción normal y un ciclo a cámara lenta. El [registro](../Data/resultados/SinteticosFPS/Comparativos/montaje_20261229_042901.log) y los JSON de control documentan la decodificación de 11 604 cuadros de 1920 × 1080 y el cotejo de ocho paneles por cuadro en una malla RGB8. Se verificaron los doce MP4 (62 790 319 bytes en total, máximo RMS de la malla de 5,292 niveles), las rutas de las fuentes, las doce selecciones, los controles de reproducción y los 18 enlaces del visor en Edge.

El [análisis técnico de cinco páginas](../Data/resultados/SinteticosFPS/Comparativos/Analisis_1000fps.pdf) y el [contraste derivado](../Data/resultados/SinteticosFPS/Comparativos/Contraste_por_par.csv) cubren los 36 pares. R de salida fue mayor a 1000 fps en todos. Tras descontar el cambio de R de entrada, D fue positivo en 20 de 36. La ganancia aumentó en 15 de 36 y el cambio mediano fue −2,79 %. Se revisaron las páginas renderizadas, se recalcularon los contrastes y se cotejaron las amplitudes y tamaños con los 72 JSON de los AVI nativos. Los códecs de las entradas difieren y no se ejecutó otro experimento para aislar la tasa. Los tiempos de EVM de movimiento faltan en el registro de grupos.

No quedan montajes pendientes. Para consultar cada combinación abrir el visor. Mantener en pausa la cola ampliada. El trabajo de cámara no cambió.

## Originales sintéticos conservados · 29 de diciembre de 2026

Por solicitud del usuario se enviaron a la Papelera los nueve AVI originales de 1000 fps ajenos a la encuesta (1 452 156 830 bytes). En [1000fps](../Data/Originales/Sinteticos/1000fps/) quedan O01, O02, O05 y O06. El [inventario](../Data/inventario_originales.csv) marca las otras nueve filas como retiradas y mantiene 211 entradas disponibles. El control de 13 escenas y el plan de 26 entradas se conservan como registros históricos.

Se comprobaron las cabeceras de los cuatro AVI, el inventario y las rutas de los 36 pares. Se compararon rutas, tamaños y fechas de los 17 originales de 30 fps, los cuatro de 1000 fps y los 72 AVI procesados antes y después de la retirada. El [verificador](../Herramientas/VideosSinteticos/verificar_1000fps.m) contempla la selección de cuatro en la carpeta original. No se ejecutó una nueva decodificación en MATLAB durante la limpieza. Para consultar la comparación, abrir el [informe de la encuesta](../Data/resultados/SinteticosFPS/informe.html). No hay procesamientos pendientes para estas escenas.

## Comparación de los sintéticos de la encuesta a 30 y 1000 fps · 29 de diciembre de 2026 · terminada

El usuario precisó que la comparación corresponde solo a O01, O02, O05 y O06 de la [encuesta](../Data/resultados/EncuentaFinal/Sinteticos_AB/Entrega_web.txt). Ya se habían procesado las cuatro escenas a 30 y 1000 fps con EVM, PVM y Riesz para α = 5, 10 y 20. La verificación final del [informe](../Data/resultados/SinteticosFPS/informe.html) y sus [36 pares](../Data/resultados/SinteticosFPS/comparacion.csv) pasó con 72 salidas y 370 800 cuadros. En las dos figuras de movimiento la mediana de ganancia de PVM para α = 20 fue 18,501× a 30 fps y 18,230× a 1000 fps. Las entradas difieren también en codificación.

El [plan inicial](../Data/resultados/SinteticosFPS/plan.csv) contempló 13 escenas. La [cola](../Data/resultados/SinteticosFPS/lote_20261229_003727.log) se detuvo durante Riesz del rectángulo. Por indicación del usuario se enviaron a la Papelera las nueve carpetas de resultados adicionales, con 33 AVI terminados, tres incompletos y 51 JSON. Solo quedan las carpetas de O01, O02, O05 y O06. Se verificaron las rutas, tamaños y fechas de los originales, las salidas de encuesta y los archivos comunes. Se conservaron el plan histórico, los registros y la marca PAUSA. No reanudar el lote ampliado.

## Sintéticos a 1000 fps · 29 de diciembre de 2026

Se generaron [13 entradas a 1000 fps](../Data/Originales/Sinteticos/1000fps/) con MATLAB R2024a a partir de los modelos analíticos. Las cuatro figuras de la tesis y las ocho escenas del banco duran 10 s a 400 × 400. El control de traslación QA dura 5 s a 128 × 96. El [inventario](../Data/inventario_originales.csv) conserva las 237 filas anteriores y enlaza las 13 nuevas con la escena de 30 fps correspondiente. Hay 220 entradas disponibles.

El [control de lectura](../Data/Originales/Sinteticos/1000fps/Control_1000fps.csv) verificó 125 000 cuadros, 1000 fps, duración, tamaño y picos de 2 o 1,2 Hz en los AVI Motion JPEG. El generador y el verificador terminaron con código 0. Se comprobó el reloj de 1 ms en las 13 cabeceras. El [protocolo](../Herramientas/VideosSinteticos/PROTOCOLO_1000fps.md) explica las amplitudes medidas y el sesgo de interpolación de la barra y el rectángulo. La generación está cerrada. Para comparar en un encargo posterior, partir de los AVI existentes, usar 1000 Hz y medir la ganancia sobre la señal de entrada decodificada con el mismo estimador. No se ejecutaron magnificadores ni se reanudó la cola de cámara.

## Metodología de videos reales, encuesta y rendimiento · 28 de diciembre de 2026

Se actualizó el [PDF de la tesis](../TT_Overleaft/main.pdf) con XeLaTeX y BibTeX. El capítulo 4 ocupa las páginas 97–119. Se revisaron visualmente las tablas y las ecuaciones, el índice y la bibliografía incorporada. Las 19 claves del capítulo tienen una entrada única. La compilación final terminó sin citas ni referencias pendientes y pasó `git diff --check` en los archivos editados de LaTeX y bibliografía. Se añadieron las fuentes de [CAMELOT](https://doi.org/10.5281/zenodo.15119038) y [UBFC-rPPG](https://doi.org/10.1016/j.patrec.2017.10.017). Se mantuvieron fuera del encargo los capítulos de resultados y conclusiones.

La [sección de cámara](../TT_Overleaft/sections/Metodologia/borrador_metodologia.tex) documenta 17 archivos, 6918 cuadros, dos recortes derivados y 51 salidas base reducidas. Se cotejaron [inventario y señales](../Data/resultados/CamaraPropia/inventario.csv), los registros de lectura y las comparaciones de [α = 4](../Data/resultados/Camara1080/comparacion.csv) y [α = 20](../Data/resultados/Camara1080_a20/comparacion.csv). En 1080p hay 36 salidas de α = 4 y 11 con lectura de α = 20. Solo nueve de estas últimas integran las tres ternas con perfiles. EVM y Riesz de C0078 tienen lectura, sin PVM. El [registro](../Data/resultados/Camara1080_a20/lote_20261228_190958.log) y el [error](../Data/resultados/Camara1080_a20/lote_20261228_190958.err) muestran interrupciones en C0078 y C0093. No se encontró la cola activa ni se reinició el procesamiento.

La [sección 4.9](../TT_Overleaft/sections/03_Capitulo3_Metodologia.tex) describe la versión CCR5 con 24 pares y 120 valoraciones. El HTML publicado coincidió con la [revisión bf35ca39](https://github.com/Sebas03Ch/Encuesta-magnificacion/blob/bf35ca39e2493aa921472726c6864289e8fb2ef1/Evaluacion_tesis/index.html). Se comprobó la correspondencia entre las indicaciones y las cuatro figuras nuevas. Las cabeceras de los 24 MP4 respondieron HTTP 200 y sus longitudes coincidieron con las de los archivos locales. Esto no comprueba identidad binaria ni reproducción completa. No se enviaron respuestas ni se aplicó el piloto. El código conserva la etiqueta 2026-12-17-CCR5 y los nombres históricos de las figuras en dos listas, aunque las rutas efectivas y las consignas ya usan círculos y cuadrados.

En 4.10 se adoptó [Mediciones3](../Data/Mediciones3/AlgorritmoVM/Verificacion_metodologia.md) como medición descriptiva. Se contrastaron 24 identificadores, las bandas y parámetros de los ocho fragmentos, 6900 cuadros de salida y 240 filas de etapa con cierres de CPU, tiempo y máximo de RAM. La duración de referencia de O04 en el registro es de 10 s de reproducción. La duración física de 1,25 s es condicional. No se ejecutaron nuevos ensayos ni se modificaron los datos.

## Extensión de α = 20 al resto de Cámara propia · 28 de diciembre de 2026 · interrumpida

Encargo de las otras 16 tomas, con 48 videos adicionales a 1920 × 1080. Se inició una [cola](../Data/resultados/Camara1080_a20/lote_20261228_190958.log) con [registro de errores](../Data/resultados/Camara1080_a20/lote_20261228_190958.err), en orden EVM, Riesz y PVM por toma, comenzando en C0070. La cola asigna un directorio temporal privado al proceso de cada toma y comprueba su liberación. Se conservan las tres salidas terminadas de C0075. [Protocolo y reanudación](../Reportes/PruebasVM/Camara1080/README.md) y [visor de resultados medidos](../Data/resultados/Camara1080_a20/informe.html). Antes de retomar, comprobar procesos y el registro más reciente. El cierre requiere 51 MP4, 20.754 cuadros de salida y limpieza verificada. La cola de α = 4 se mantiene detenida.

## C0075 a 1920 × 1080 con α = 20 · 28 de diciembre de 2026 · completado

Se procesó solo C0075 con los tres métodos de AlgorritmoVM. [Protocolo y scripts](../Reportes/PruebasVM/Camara1080/README.md), [visor con lupa](../Data/resultados/Camara1080_a20/C0075/informe.html), [tabla](../Data/resultados/Camara1080_a20/C0075/comparacion.csv) y [perfiles](../Data/resultados/Camara1080_a20/C0075/perfiles.csv). Los tres MP4 decodificaron sus 588 cuadros a 25 fps, 1764 en total. Se mantuvo fs de 1000 Hz, la banda original y el eje horizontal de la columna. Las pilas de PVM quedaron liberadas. Los siete videos del visor abrieron y reprodujeron en Edge, con extremos en los cuadros 242 y 284, velocidad ajustable y guía. Se comprobaron anchos de 390 y 1280 px y los enlaces locales.

El recorrido pico a pico de la componente a 11,92 Hz por alineación de perfiles fue de 0,82 px en la entrada, 7,84 en EVM, 16,07 en PVM y 13,79 en Riesz. El RMS de forma en niveles Y8 dio 17,57, 11,86 y 13,01 respectivamente. En los dos cuadros de control se observaron franjas claras y oscuras en EVM, leve duplicación del contorno en PVM y suavizado en Riesz. Se prefiere PVM para visualizar esta toma. Los tres aumentaron el error de forma frente a α = 4. No se evaluaron niveles intermedios ni se igualaron las ganancias. La medida de gradiente a α = 20 discrepa de la alineación de perfil, particularmente en PVM y Riesz. Mantener separados los dos estimadores.

La cola general de α = 4 sigue en pausa. Los tres videos de este ensayo independiente no se cuentan en los 36 anteriores. El siguiente pendiente de ese lote es PVM en C0078.

## Reanudación de Cámara propia a 1080p · 28 de diciembre de 2026

Pausa a las 17:49 locales para liberar TEMP a petición del usuario. La cola se detuvo después de cerrar y medir PVM de C0075. El estado 0xffffffff del proceso por la detención deliberada se produjo después del registro de los 588 cuadros a 1920 × 1080. Quedaron 0 pilas .vmrgb, 0 MP4 temporales de MATLAB y 54,33 GB libres en C. Se retiró el MP4 temporal vacío del intento de M90 del 27 de diciembre. Se comprobaron 36 MP4, 15.252 cuadros, 106 filas de medición y 36 comparaciones en el [visor](../Data/resultados/Camara1080/informe.html). Se completaron EVM y Riesz para las 17 entradas y PVM para C0077 y C0075. Quedan 15 PVM desde C0078 y el control final. [Reanudación sin duplicación](../Reportes/PruebasVM/Camara1080/README.md).

En PVM se procesaron 32 bandas con bloques de 24 MiB. C0077 utilizó 36,62 GB de temporales y C0075 utilizó 26,00 GB. C0070 y C0075 pasaron el control de consistencia entre las 15 tomas independientes, además del recorte C0075T. Con α = 4 el recorrido horizontal pico a pico del armónico a 11,92 Hz en C0075, calculado como el doble de la amplitud ajustada, fue 0,85 px de entrada, 2,96 px EVM, 3,45 px PVM y 2,73 px Riesz. En reproducción a 25 fps cada ciclo dura unos 3,36 s. No se cambió el incremento ni se ejecutaron pruebas de mayor ganancia.

Se midieron los 12 Riesz y el EVM de C0077. PVM se detuvo al escribir el cuarto grupo de fase de C0077 por espacio insuficiente en temporales. No produjo un MP4 válido en ese intento. Se inició una única [cola posterior](../Data/resultados/Camara1080/cola_20261228_142915.log) con [registro de errores independiente](../Data/resultados/Camara1080/cola_20261228_142915.err), en orden EVM, Riesz y PVM. El disco volvió a mostrar 56 GB libres. Se elevó la reserva al planificar PVM y se añadió control de espacio durante la escritura. Verificar los procesos y el último registro antes de reanudar. En C0075 se midieron 3,484× para EVM y 3,214× para Riesz a resolución nativa. El [submuestreo de las señales nativas](../Data/resultados/Camara1080/submuestreo.csv) incluye las 32 comparaciones de las ocho originales Sony. Quedan pendientes los demás videos y la validación final.

El equipo se reinició y la cola anterior quedó detenida. Al retomar se encontraron 12 MP4 con metadatos de Riesz, incluido M86, y un inicio sin salida en M90. Solo C0075 tenía la evaluación guardada. Se inició una cola única con [registro nuevo](../Data/resultados/Camara1080/cola_20261228_132726.log) y [errores](../Data/resultados/Camara1080/cola_20261228_132726.err), sin repetir los videos cerrados. El primer caso recuperado fue C0077, con 828 cuadros de entrada y de Riesz a 1920 × 1080. Consultar el [visor](../Data/resultados/Camara1080/informe.html), las marcas de lectura y los procesos activos para revisar el avance. La indicación de cierre exige la validación final de los 51 MP4.

## Cámara propia a 1920 × 1080 · 27 de diciembre de 2026 · en curso

Se solicitó una segunda pasada en resolución original y por bloques. [Protocolo](../Reportes/PruebasVM/Camara1080/PROTOCOLO.md), [continuidad](../Reportes/PruebasVM/Camara1080/README.md) y [estado del informe](../Data/resultados/Camara1080/informe.html). Se puso en marcha Riesz y se inició un único controlador local que espera esa sesión, mide y continúa con EVM y PVM. Consultar [cola.log](../Data/resultados/Camara1080/cola.log), [cola.err](../Data/resultados/Camara1080/cola.err), los procesos y las marcas por método antes de cualquier reanudación. No iniciar una segunda cola mientras la primera siga activa.

Las [seis comprobaciones de bloques](../Data/resultados/Camara1080/equivalencia.csv) pasaron con RMS 0 para EVM y máximo 0,01664 niveles para PVM frente a los AVI de referencia. La primera salida de Riesz en C0075 se verificó por decodificación de 588 cuadros. La ganancia nativa fue 3,214 y la lectura posterior en celdas 8 × 8 dio 3,626 frente a 3,588 en el ensayo reducido. Queda pendiente el cierre con 51 salidas, 20.754 cuadros y 136 filas en la nueva evaluación. El destino anterior se mantiene intacto.

## Evaluación de Cámara propia · 27 de diciembre de 2026

Se incorporaron al [inventario](../Data/inventario_originales.csv) ocho originales Sony, dos recortes derivados y siete clips de celular. Hay 207 entradas disponibles y se conservaron las 220 filas anteriores. El XML y 4200 muestras RTMD confirman 1000 fps de captura en las ocho Sony frente a 25 fps de pantalla. Los recortes C0075 y C0078 se alinearon con el comienzo de sus respectivas tomas. En celular se usó el intervalo mediano de presentación. No se confirmaron ISO, exposición ni excitación.

[Protocolo y programas](../Reportes/PruebasVM/CamaraPropia/README.md) · [informe y visor](../Data/resultados/CamaraPropia/informe.html) · [métricas](../Data/resultados/CamaraPropia/metricas.csv). MATLAB R2024a terminó con código 0. AlgorritmoVM procesó 6918 cuadros en la región de estructura reducida a 128 × 128, con los tres motores base y α = 4. De los 15 archivos sin contar los recortes derivados, C0070 y C0075 pasaron la consistencia de entrada en la banda inicial. En C0075 se midieron ganancias 1,68, 4,27 y 3,59 en EVM, PVM y Riesz a 11,92 Hz. El [submuestreo](../Data/resultados/CamaraPropia/submuestreo.csv) preservó ese pico cerca de 12 Hz a 100 fps. El brillo de C0070 pasó de 119,79 a 20,26 Hz con paso 10. La banda inicial dejó fuera el pico de 4,24 Hz de C0093. Se caracterizó aparte en [banda baja](../Data/resultados/CamaraPropia/banda_baja.csv), con solo dos ciclos.

El [Wiener espacial previo](../Data/resultados/CamaraPropia/wiener.csv) redujo la fluctuación aparente en C0070, M86 y M90. Solo C0070 cumplió el criterio conjunto de señal y ruido. Se comprobaron 51 AVI de base y 12 adicionales, 25.497 cuadros de salida, amplitudes de la comparación principal y 21 trípticos de 8499 cuadros en conjunto. El verificador admite el relleno de un byte y el índice ix00 del AVI local. Los 21 montajes iniciaron reproducción en Edge y se verificó el visor a anchos de 390 y 1280 px.

Para retomar, abrir el informe en C0075 y revisar C0070 con y sin Wiener. E1a recoge los controles pendientes de una nueva adquisición. No se validaron 1080p completo, ganancias igualadas, modos mecánicos, latencia ni causalidad entre cámaras. La corrida está cerrada.

## Limpieza autorizada de Data

Se retiraron los cuatro comprimidos de los grupos A y B y las 17 carpetas vacías del [informe](../Reportes/Revision_depuracion_Data.md). La política del entorno bloqueó el borrado directo. Se usó la Papelera de Windows y quedó sin vaciar. Verificados de nuevo los 245 archivos sueltos frente a los paquetes antes de retirarlos y, al cierre, los conteos y tamaños agrupados, los 166 enlaces físicos y el SHA-256 de EncuentaFinal.rar. En paralelo cambiaron resultados de CamaraPropia. Se mantienen las 1.767 rutas de video y los 978 archivos físicos. Conservar EncuentaFinal.rar por indicación expresa. No hay más eliminaciones autorizadas ni se ejecutaron ensayos.

## Revisión de Data después de centralizar las entradas

El [informe de depuración de Data](../Reportes/Revision_depuracion_Data.md) identifica cuatro paquetes con 245 archivos internos idénticos a los sueltos (871,04 MiB de contenedores). EncuentaFinal.rar conserva una versión previa de LEEME_WEB.md. Se contrastaron enlaces, rutas de código y del visor, índices y contenido de los comprimidos seleccionados en memoria. No se modificó Data ni se ejecutaron ensayos. Aparecieron 17 videos únicos en Originales/CamaraPropia pendientes de inventario. La revisión también detectó referencias a comprimidos de Sulca y Frank ausentes. Ninguna eliminación está autorizada. Si se solicita, revalidar solo las rutas del grupo elegido.

## Centralización de videos en Data/Originales

Se crearon 166 enlaces físicos NTFS. El [inventario vigente](../Data/inventario_originales.csv) registra 190 entradas disponibles (38 grabaciones completas y 32 recortes, entre otras), 29 demostraciones del MIT por revisar y V01 faltante. Las 52 rutas anteriores dentro de Originales siguen accesibles para los scripts. Se verificaron los identificadores, tamaños y fechas de modificación de los 1.584 videos por ruta previos y la identidad de los enlaces nuevos. Continúan 961 archivos físicos y 925 contenidos en Data. Sin eliminación, recodificación, procesamiento ni ensayos. Para continuar, filtrar por estado disponible y usar la columna video. Queda localizar V01 y resolver la clasificación de las demostraciones en D7.

## Verificación de Data/Originales

La [revisión de cobertura y duplicados](../Reportes/Verificacion_originales.md) confirmó 105 de 106 entradas y 24 referencias PVMHC. Falta V01.mp4 también en su ruta previa, a diferencia del registro anterior. De las 105 entradas, 86 conservan el enlace físico al archivo de la ruta previa y dos tienen además copias independientes idénticas en Data. Se verificaron los identificadores de archivo y SHA-256 de los candidatos sin modificar Data ni ejecutar ensayos. Para completar la selección, localizar el V01 original de 29.338.214 bytes y distinguir las tomas completas de sus recortes. No hay autorización de eliminación.

## Piloto Jin con dos tomas reales · 25 de diciembre de 2026

El usuario eligió una toma del altavoz y una del motor de Data/Sin_identificar. [Protocolo](../Reportes/PruebasVM/JinReales/PROTOCOLO.md), [informe](../Reportes/PruebasVM/JinReales/informe.html) y [pares](../Reportes/PruebasVM/JinReales/registro/pares.csv). MATLAB R2024a terminó con código 0. Se hicieron 12 magnificaciones de recortes nativos y se midieron cuatro entradas, sin guardar videos. Se comprobaron 4896 muestras, las amplitudes, los mínimos locales de error de los picos, el RMS de fondo y la estructura de los 16 gráficos. El registro usa la ventana prescrita una sola vez. Se corrigió una segunda exclusión de bordes en el mensaje de consola, sin efecto sobre los CSV.

La fluctuación RMS de fondo bajó entre 7,92 y 8,68 % en C0036 y entre 14,40 y 15,52 % en C0042. El ajuste de movimiento residual cambió menos de 0,15 % en las seis parejas. En C0042 el cambio de amplitud respecto al soporte fue de +0,11 a +2,87 % sin cambio de pico del objeto entre condiciones. En C0036 dominó el movimiento común de cúpula y aro. La señal relativa de entrada dio −26,95 dB frente al residuo. ISO y exposición desconocidos. Los dos perfiles estimados alcanzaron el mínimo de 1 por canal. Para continuar con estas tomas basta consultar las tablas y las curvas, sin repetir los procesamientos. E3a queda parcial.

## Reducción de ruido en video a ISO alto · 25 de diciembre de 2026

En el procesador de AlgorritmoVM, **Reducir ruido ISO** sigue apagado por defecto. Al activarlo se ofrece primero **Video · Jin (2025)**. La [adaptación de la sección 3.2](../AlgorritmoVM/interfaz_y_evaluacion/vmmVideoISO.m) combina hasta cinco originales mediante flujo óptico, Wiener y una pirámide bilateral. Se documentaron [diferencias con RFCVD](../AlgorritmoVM/COMPLEMENTOS.md#preprocesamiento-de-ruido-iso) y [fuentes](../Referencias/README.md#preprocesamiento-de-ruido-de-cámara) con claves BibTeX. Se conservaron Rabie y Wiener, los tres motores y los resultados anteriores.

En MATLAB R2024a pasaron [testVideoISO](../Reportes/PruebasVM/Interfaz/testVideoISO.m), [testDenoiseISO(true)](../Reportes/PruebasVM/Interfaz/testDenoiseISO.m) y testFiltrosInterfaz. Se verificaron la fusión analítica, el corte, la cola de siete cuadros con ventanas de hasta cinco, el AVI, las seis vistas previas base y los controles. El primer patrón de control daba una desviación mediana nula. Se cambió su textura para ejercitar el estimador por encima del mínimo. No se exportó un resultado definitivo, se entrenaron redes ni se evaluó una cámara real. Para continuar, E3a queda pendiente de protocolo y autorización.

## Filtro de Rabie para ISO alto · 25 de diciembre de 2026

La opción inicial al marcar **Reducir ruido ISO** en AlgorritmoVM es **Rabie (2004)**. El [operador HM-ACWMF](../AlgorritmoVM/interfaz_y_evaluacion/vmmRabieISO.m) aplica por cuadro el perfil documentado en [COMPLEMENTOS](../AlgorritmoVM/COMPLEMENTOS.md#preprocesamiento-de-ruido-iso). Los niveles de Wiener siguen disponibles y la casilla sigue apagada al abrir. La [ficha bibliográfica](../Referencias/README.md#preprocesamiento-de-ruido-de-cámara) remite al texto del autor. Se comprobó una sola entrada `rabie2004adaptive` por clave y DOI en Bibliografia.bib. No se editaron capítulos ni se recompiló la tesis.

MATLAB R2024a terminó con código 0 para [testRabieISO](../Reportes/PruebasVM/Interfaz/testRabieISO.m), [testDenoiseISO(true)](../Reportes/PruebasVM/Interfaz/testDenoiseISO.m) y testFiltrosInterfaz. El patrón inicial coincidió con el cálculo escalar, pero faltaba ejercitar la mediana que cambia el centro y el crecimiento asimétrico. Se añadieron un punto de color y un escalón para cubrir ambos. Pasaron también el cruce de bloques, el contenido de los AVI, los parámetros y las seis vistas previas base de Movimiento y Color I/Q. No se exportó un resultado definitivo ni se midió eficacia en cámara. Para continuar, E3a requiere protocolo y autorización experimental con grabaciones reales.

## Preprocesamiento ISO en AlgorritmoVM · 25 de diciembre de 2026

El [procesador](../AlgorritmoVM/interfaz_y_evaluacion/gui_magnification.m) permite activar **Reducir ruido ISO** por pestaña en Movimiento y Color. Apagado por defecto, entrega directamente el original. Al activarlo, [Wiener RGB](../AlgorritmoVM/interfaz_y_evaluacion/vmmDenoiseISO.m) se aplica cuadro a cuadro en una [entrada temporal](../AlgorritmoVM/interfaz_y_evaluacion/vmmPreprocesarISO.m) antes de las rutas existentes. Se mantiene el original en la vista izquierda. Los núcleos EVM, PVM y Riesz quedan intactos.

MATLAB R2024a terminó con código 0 en [testDenoiseISO(true)](../Reportes/PruebasVM/Interfaz/testDenoiseISO.m) y testFiltrosInterfaz. Se comprobaron ventanas y bordes por canal, ruta inactiva, contenido y orden del AVI, resolución, FPS, limpieza incluso ante un fallo y seis vistas previas base (Movimiento y Color I/Q en las tres familias). Se corrigió la expectativa de redondeo de un borde y se usó 0,5–2,5 Hz en el control de 12 cuadros a 24 Hz para incluir 2 Hz. La banda inicial de Riesz no contenía frecuencias de esa FFT. Se revisó en código la propagación a la etiqueta, JSON y parámetros de rendimiento. No se exportaron resultados definitivos ni se evaluó eficacia en cámara.

Para retomar, abrir `iniciar_vm` y consultar la [guía de uso](../AlgorritmoVM/README.md#reducir-el-ruido-de-cámara-antes-de-magnificar). E3a queda pendiente de protocolo y autorización para evaluar grabaciones reales.

## CPU y RAM por etapa en AlgorritmoVM · 22 de diciembre de 2026

El procesador y el lote comparten [vmmCronometro](../AlgorritmoVM/interfaz_y_evaluacion/vmmCronometro.m). [Mediciones3](../Data/Mediciones3/AlgorritmoVM/LEEME.md) contiene las 24 ejecuciones nuevas de O01–O08 con EVM, PVM y Riesz sin complementos. Se conservan 24 juegos de AVI, JSON, CSV y Excel, los ocho montajes, el visor, el registro de 128 columnas, el comparativo de 164 y el [desglose de 240 filas](../Data/Mediciones3/AlgorritmoVM/Resultados_Evaluacion/Recursos_por_etapa.csv). Para continuar, abrir el [visor](../Data/Mediciones3/AlgorritmoVM/Ver_comparacion.html) y seleccionar la métrica en **Recursos por etapa**, o filtrar el desglose por escena y `Ejecutada=1`.

La [verificación](../Data/Mediciones3/AlgorritmoVM/Verificacion_metodologia.md) en MATLAB R2024a terminó con código 0. Se controlaron 6.900 cuadros, los 25 libros, los cierres de CPU, RAM y tiempo, las 192 etapas ejecutadas y las 48 ausencias, la compatibilidad con los registros antiguos y el selector del comparador. En Edge se verificaron 64 vistas de recursos, 48 contrastes y 107 enlaces locales. El registro de las transiciones ocupó entre 1,41 % y 20,91 % del tiempo de pared. El lote es descriptivo. No repetirlo para consultar los resultados. No se ejecutó la campaña E5 con repeticiones ni se estimó calidad sin referencia.

## Gráficas y explicación por escena de Mediciones2 · 22 de diciembre de 2026

El [informe de 14 páginas](../Data/Mediciones2/AlgorritmoVM/Comparativa_Mediciones2.pdf) y las [14 figuras](../Data/Mediciones2/AlgorritmoVM/Graficas/) comparan tiempos de pared, porcentaje y segundos de CPU, máximo e incremento de RAM y diferencias por etapa. El [generador](../Data/resultados/EncuentaFinal/Rendimiento_sin_complementos/graficas_mediciones2.py) cotejó el consolidado con el registro estándar y las 24 filas individuales. Se comprobaron las 240 duraciones, porcentajes, recursos, 24 diferencias netas y las figuras renderizadas. No se ejecutaron los algoritmos ni se modificaron los registros.

Para comparar una pareja, abrir la página 6 y elegir la escena. En movimiento, frente a Riesz el mayor aporte interno en EVM fue la reconstrucción en los cuatro casos. En PVM fue la descomposición salvo en O04, donde predominó la reconstrucción. En O06 el cálculo de EVM fue más breve que el de Riesz y las tareas externas invirtieron el orden. CPU y RAM solo se midieron por ejecución. Se conserva el alcance descriptivo de una pasada.

## Guardado individual de la nueva pasada de encuesta · 22 de diciembre de 2026

[Mediciones2](../Data/Mediciones2/AlgorritmoVM/LEEME.md) contiene una ejecución nueva de cada método base sobre los ocho originales, mediante [vmmProcesarEncuesta](../AlgorritmoVM/interfaz_y_evaluacion/vmmProcesarEncuesta.m). Cada ID vincula AVI etiquetado, JSON, CSV y Excel. El [visor](../Data/Mediciones2/AlgorritmoVM/Ver_comparacion.html) reproduce los ocho montajes y permite ver cada panel por separado. El procesador y el lote usan las mismas funciones de guardado de video y Excel. El comparador de MATLAB da preferencia a esta entrega y conserva el acceso a Mediciones1.

La [verificación](../Data/Mediciones2/AlgorritmoVM/Verificacion_metodologia.md) cubre las 57 columnas del registro estándar y el CSV ampliado de 93 columnas. MATLAB R2024a terminó con código 0 tras validar los 6 900 cuadros individuales, los metadatos, los 25 libros, las diferencias y la reproducción. El primer libro individual reveló un problema de orientación de índices para una fila. Se corrigió con índices de columna y se completó el guardado con las mismas mediciones. En Edge sin conexión se probaron los ocho MP4, sus paneles, 48 contrastes y 106 enlaces.

La ejecución RGB usó bloques para EVM y PVM de movimiento, cuadro a cuadro para Riesz de movimiento y RAM para el color. En O04, separar el reloj del MP4 y la estimación condicional de captura. Para E5 quedan las repeticiones de la campaña de Metodología. No combinar estas filas con R01 ni con Mediciones1.

## Navegación por cuadro en las dos vistas

El [reproductor sincronizado](../AlgorritmoVM/interfaz_y_evaluacion/vmmReproduccionPar.m) y el comparador usan una [barra compartida](../AlgorritmoVM/interfaz_y_evaluacion/vmmBarraReproduccion.m) también en pantalla completa. El deslizador y los botones −1 y +1 pausan la reproducción. Se leen los dos cuadros antes de actualizar las imágenes y se utiliza el intervalo común. El reloj usa los FPS de reproducción y su periodo se redondea a milisegundos.

MATLAB R2024a terminó con código 0. [testBarraSincronizada](../Reportes/PruebasVM/Interfaz/testBarraSincronizada.m) verificó el contenido de dos AVI temporales de 31 y 26 cuadros con identificadores visibles en sus canales, saltos, pasos, pausa, reanudación, límites y panel oculto. Pasaron testVistaVideos con el montaje de comparación, testFiltrosInterfaz y testReducirVideo en las tres pestañas. No se modificaron los algoritmos ni se ejecutó magnificación. Se mantiene E5 como punto de continuación para rendimiento.

## Vista de reproducción ampliada

El [visor compartido](../AlgorritmoVM/interfaz_y_evaluacion/vmmVistaVideos.m) permite ampliar el original, el procesado o ambos en el procesador y el mosaico en el comparador. Mueve los controles existentes en la misma ventana para conservar lectores, posición y pausa. H oculta o recupera los controles, P alterna la reproducción y Esc vuelve al diseño anterior.

En MATLAB R2024a pasaron [testVistaVideos](../Reportes/PruebasVM/Interfaz/testVistaVideos.m), testFiltrosInterfaz y [testReducirVideo](../Reportes/PruebasVM/Interfaz/testReducirVideo.m). Se verificaron el avance del original en las tres pestañas, el selector con dos paneles de prueba, la reproducción y búsqueda en el montaje existente y la vuelta al mismo cuadro. MATLAB informó la precisión de milisegundos del temporizador de previsualización. No se ejecutó una nueva magnificación. Se mantiene el punto de continuación de E5.

## Memoria por bloques RGB en AlgorritmoVM

El [procesador](../AlgorritmoVM/GestionProcesamiento/README.md) ofrece selección automática, bloques de 4 o 16 MiB y RAM en las rutas con pilas de referencia. EVM recursivo y Riesz de movimiento siguen cuadro a cuadro. El lote usa selección automática. Los complementos de movimiento PVM Bilateral, Jerk-Aware y Handheld conservan su tratamiento en RAM. El módulo Y16 sigue separado.

[Verificación en MATLAB R2024a](../Reportes/PruebasVM/GestionProcesamiento/ResultadosRGB.md). La primera ejecución detectó una diferencia en PVM Y al transformar planos aislados. Agrupar dos o tres planos restauró el redondeo multipágina. La serie final terminó con código 0, 30 casos y 1 950 cuadros idénticos a las referencias RGB, incluidos CAMELOT y UBFC. Se verificaron controles de interfaz, almacenamiento, lote y activación automática. No quedaron pilas temporales.

Para continuar con E5, separar los tiempos por EjecucionRGB. Sigue pendiente medir el consumo máximo y el costo de disco en clips largos y de alta resolución. La verificación de igualdad no cuantifica ahorro.

## E8 corregido y comparación sobre videos reales

El [PDF independiente de modificaciones de AlgorritmoVM](../Reportes/Modificaciones_AlgorritmoVM.pdf) reúne los cambios y la comparación con los autores a partir de los registros existentes. Se revisaron las siete páginas y los valores de las tablas y la gráfica. Se mantiene fuera de Overleaf.

El [informe](../Reportes/PruebasVM/ComparacionAutores/Reales/README.md) y las [gráficas](../Reportes/PruebasVM/ComparacionAutores/Reales/Comparacion.html) registran cuatro grabaciones reales, 14 pares nominales y 14 controles en MATLAB R2024a. Se verificaron las tablas JPEG de 11 564 cuadros con calidad 95. EVM ideal redujo el error temporal de la referencia operativa en 0,53 y 0,55 % en CAMELOT. En PVM los controles de cortes equivalentes reprodujeron las métricas de Butterworth e IIR. En los dos UBFC el cambio de RMSE fue de signo distinto.

Se corrigió la máscara por índices DFT conjugados en EVM y se verificaron siete casos de frontera. El diagnóstico de luminancia aislada reveló que shiftdim no restauraba la geometría de un canal. Se sustituyó por permute e ipermute. Se verificó la misma salida de tres canales que en la corrida y se repitió el diagnóstico de la máscara con éxito. En M1977 se recuperaron tres índices y en M2009 la máscara no cambió. Los registros previos se conservaron.

Para retomar la redacción, usar la sección de alcance del informe. Considerar la correlación mínima del registro de PVM FIR y la diferencia entre el pico PPG y la ganancia objetivo. No considerar estas tomas seleccionadas como validación general ni como la campaña de rendimiento E5.

## Comparación con las implementaciones de Wu y Wadhwa

[Informe y evidencia](../Reportes/PruebasVM/ComparacionAutores/README.md). MATLAB R2024a completó 31 casos, 60 mediciones de filtros y seis controles en directorios temporales. Los dos procesos terminaron con código 0. Se cotejaron las funciones principales con las distribuciones de EVM 1.1 y PhaseBasedRelease 20131023. En el escenario mixto EVM ideal redujo el RMSE de 0,4263 a 0,3798 px. En PVM con compresión fija, los cortes equivalentes reprodujeron las métricas de los filtros recursivos modificados. Sustituir solo el FIR en el video de 120 cuadros conservó el RMSE. No se cambiaron motores ni se compararon escenas reales.

E8 se detectó en esta prueba y quedó resuelto en la comparación real posterior. Se conserva esta medición como evidencia previa a la corrección. Distinguir los cambios de parametrización y compresión de la autoría de los algoritmos.

## Magnificación simultánea con pirámides de Riesz

Se incorporaron a [Referencias](../Referencias/README.md#traducciones-al-español) el PDF de baja resolución de Fontanari y Oliveira alojado por la UFRGS y su traducción al español. La prepublicación de diciembre de 2021 tiene 16 páginas. La sección 5 comienza en la séptima página del archivo, numerada 8. Se revisaron el diagrama, las ecuaciones de esa página y las tablas. Una nota de traducción señala la discrepancia entre el pie de la figura 14 y el cuerpo del artículo. Si se incorpora a la bibliografía de la tesis, verificar la versión editorial. No se modificaron los algoritmos ni se ejecutaron ensayos.

## EVM y PVM con sus filtros de referencia

Se retiró el perfil común de los tres motores, el procesador y la creación de lotes. Se conservan los auxiliares históricos sin llamadas desde los motores. La interfaz distingue la referencia de movimiento de la adaptación de color y separa los complementos. Las opciones y el cambio de la firma de `vmmCompararVideo` constan en la [guía](../AlgorritmoVM/README.md).

En R2024a pasaron `testFiltrosInterfaz` y `testFiltrosComunes`. El [protocolo y los resultados](../Reportes/PruebasVM/README.md) recogen las seis rutas de movimiento y dos lotes con sus etiquetas. Para retomar, ejecutar `configurar_pruebas_vm` desde `Reportes/PruebasVM` y seguir la sección de filtros originales. La tabla histórica de 36 combinaciones pertenece al perfil retirado.

También finalizaron con código 0 `testComparacionVM` y `testComplementosColor`. Se verificaron 24 CSV históricos, 48 contrastes, los controles de reproducción y el procesamiento de color en I/Q e Y con los complementos compatibles. No se midió eficacia en escenas reales.

## Histórico · Riesz de referencia en AlgorritmoVM

En la interfaz y el comparador el filtro común queda restringido a EVM y PVM. En Riesz se retiraron las rutas alternativas de movimiento y se fijó la adaptación previa de color. Los cortes de la pestaña son independientes. El comparador conserva la banda del lote y registra el filtro de cada método. [Fundamento y uso](../AlgorritmoVM/README.md#magnificar-el-video).

En MATLAB R2024a pasaron `runRieszTests`, `testComplementosColor` y `testFiltrosInterfaz`. La prueba de integración `RIESZ_REFERENCIA_OK` comprobó los coeficientes de Butterworth, el rechazo de opciones alternativas y dos lotes sintéticos con FIR en EVM y PVM. Para reproducir la verificación, abrir [PruebasVM](../Reportes/PruebasVM/README.md), ejecutar `configurar_pruebas_vm` y seguir el protocolo. La tabla siguiente de 36 combinaciones corresponde al perfil anterior. Queda fuera de esta comprobación la eficacia en videos reales.

También pasaron las 24 combinaciones actuales de EVM y PVM y `testComparacionVM` con 24 CSV históricos, 48 contrastes y reproducción del montaje. MATLAB finalizó con código 0. Se verificó la sintaxis de la plantilla HTML con `node --check`.

## Histórico · Filtros temporales de AlgorritmoVM y cuadro de complementos

[Prueba de 36 combinaciones y tabla de ganancias](../Reportes/PruebasVM/README.md#ganancia-de-amplitud-a-2-hz-con-los-filtros-comunes). La comprobación final con 1, 2 y 8 Hz terminó con código 0. El primer estímulo de 2 y 8 Hz mostraba coincidencia tras cuantizar Ideal y FIR en PVM I/Q. La componente de 1 Hz permitió distinguirlos. Se corrigió también el control de respuesta de los IIR contrastando sus coeficientes con `freqz`. Para retomar, ejecutar `configurar_pruebas_vm` y `testFiltrosComunes` desde `Reportes/PruebasVM`. La eficacia en escenas reales y la comparación de costos del perfil común requieren un protocolo independiente.

La interfaz abre en Referencia y permite pasar a Filtro común con Ideal FFT, Butterworth pasabanda, IIR diferencial en Hz y FIR Hamming. Comparte los cortes entre las tres pestañas y restaura los de referencia al regresar. BVMF, Jerk-Aware y Handheld indican su filtrado propio. El comparador admite estos perfiles sin complementos y permite elegir movimiento, I/Q o Y. [Guía de uso](../AlgorritmoVM/README.md#magnificar-el-video).

En MATLAB R2024a pasaron `probar_vm`, `testFiltrosInterfaz` y `testComparacionVM`, incluidos el cotejo de 24 CSV previos y 48 contrastes. Con diálogos simulados se comprobó la exportación de seis videos de 48 cuadros, sus JSON y sus filas de rendimiento tras volver a Referencia antes de guardar. En dos lotes temporales se verificó la apertura del montaje y los CSV de movimiento con FIR y de luminancia con IIR. Se retiraron los archivos de prueba. Los tiempos de estas comprobaciones funcionales no se utilizan como resultados de rendimiento de la tesis.

## Tres CSV por caso · 21 de diciembre de 2026

En [Casos](../Data/Mediciones1/AlgorritmoVM/Casos/) se generaron ocho carpetas O01 a O08, cada una con los CSV de EVM, PVM y Riesz. [El exportador](../AlgorritmoVM/interfaz_y_evaluacion/vmmExportarCSVPorCaso.m) se invoca al guardar nuevas comparaciones y también admite el consolidado existente. No se repitió la magnificación. Cada archivo contiene una ejecución y conserva los 80 campos originales, incluido el ID. Usar una sola representación al contar ejecuciones.

Se cotejaron las 1 920 celdas con el consolidado y se verificaron los 24 destinos de descarga del [visor](../Data/Mediciones1/AlgorritmoVM/Ver_comparacion.html). En MATLAB R2024a la segunda exportación reconoció los archivos existentes. [testComparacionVM](../Reportes/PruebasVM/Interfaz/testComparacionVM.m) pasó con el consolidado y con la apertura del CSV de PVM de O01, que recuperó la terna y el MP4. Para consultar una sola escena usar **Comparar tres métodos → Abrir CSV** y elegir cualquiera de los tres archivos de esa carpeta.

## Comparador y costos de la misma ejecución · 21 de diciembre de 2026

Desde [AlgorritmoVM](../AlgorritmoVM/README.md) se puede abrir **Comparar tres métodos** o ejecutar `iniciar_vm('comparar')`. La [entrega local](../Data/Mediciones1/AlgorritmoVM/) contiene el [CSV](../Data/Mediciones1/AlgorritmoVM/Comparacion_VM.csv) de 24 filas y 80 columnas, el [visor sin conexión](../Data/Mediciones1/AlgorritmoVM/Ver_comparacion.html) y ocho MP4 de cuatro paneles sincronizados. Se conservaron las 57 columnas del registro y se añadieron 23 para ubicación, contexto y comparación. La nueva pasada sigue el [protocolo](../Data/resultados/EncuentaFinal/Rendimiento_sin_complementos/PROTOCOLO_COMPARATIVOS.md). Los AVI temporales de R01 ya no existían. Se generó una salida por método y original y se midió su propio costo.

MATLAB R2024a comprobó 6 900 cuadros de salida de los algoritmos y 2 300 cuadros de los ocho montajes, con controles de imagen en el primer cuadro, el central y el final de cada panel. Pasaron `testTiemposEtapas` y [testComparacionVM](../Reportes/PruebasVM/Interfaz/testComparacionVM.m), incluidos los contrastes, el acceso por el iniciador, la carga de escenas y los controles de video. Se verificó el botón del procesador y se probaron las 48 combinaciones del visor HTML sin conexión a dos anchos de pantalla. La generación se realizó por lote con las mismas funciones de la aplicación. No se procesó un noveno video para ensayar el diálogo manual.

Riesz tuvo el menor tiempo total en las cuatro escenas de movimiento y en O06. PVM fue el más rápido en los dos rostros y EVM en O05. En CAMELOT, la descomposición aportó 37,05 s de los 87,27 s de diferencia entre PVM y Riesz. Consultar esta entrega para relacionar costos y videos. Conservar por separado el informe anterior de R01 y la campaña E5 pendiente.

## Gráficas y análisis de los ocho videos · 21 de diciembre de 2026

La [carpeta Mediciones1](../Data/Mediciones1/) reúne un [informe](../Data/Mediciones1/Comparacion_de_tiempos.pdf), un [comparador sin conexión](../Data/Mediciones1/Comparador.html), once PNG y tres tablas derivadas de los diez CSV de [Ocho_videos](../Data/resultados/EncuentaFinal/Rendimiento_sin_complementos/Ocho_videos/). El [generador](../Data/resultados/EncuentaFinal/Rendimiento_sin_complementos/graficas_encuesta.py) usa solo R01 sin complementos. No se volvieron a procesar los videos.

Se comprobaron 24 ejecuciones, 240 intervalos y la suma de las diferencias por etapa frente a las 24 diferencias totales. Se revisaron las 12 páginas del PDF y las 48 selecciones del comparador a dos anchos de pantalla. En los cuatro videos de movimiento, el mayor aporte individual frente a Riesz fue la descomposición en PVM y el filtrado temporal en EVM. En O07, el cálculo de EVM fue más breve que el de PVM, aunque el tiempo total fue mayor.

Para consultar un caso, abrir el comparador y elegir escena y pareja. Mantener separada la evaluación con repeticiones de E5. Una sola medición por configuración permite describir estas corridas y no estima variabilidad.

## Ocho videos de encuesta sin complementos · 21 de diciembre de 2026

Por indicación del usuario se detuvo el lote de repeticiones. La [entrega](../Data/resultados/EncuentaFinal/Rendimiento_sin_complementos/Ocho_videos/) incluye el resumen de ocho originales, ocho CSV por etapas y las 24 comparaciones de dos métodos. Se seleccionó una ejecución por familia y video de la primera ronda. Se mantuvieron fuera de la entrega las otras 57 filas del registro de trabajo. No reanudar las repeticiones para esta solicitud.

MATLAB R2024a verificó el recuento de cuadros, el formato, las etapas y las diferencias sobre las 24 ejecuciones seleccionadas. Se comprobaron los CSV escritos y la suma de tiempos y porcentajes. El [protocolo](../Data/resultados/EncuentaFinal/Rendimiento_sin_complementos/PROTOCOLO.md) identifica entradas, motor en tiempo de reproducción y rutas de color vigentes. EVM ideal admite agrupar coeficientes espaciales con la longitud temporal íntegra. El control de la FFT dio diferencia máxima cero. El registro es descriptivo y la comparación con repeticiones de E5 permanece independiente.

## Tiempo por etapa y comparación de algoritmos · 21 de diciembre de 2026

El [procesador de AlgorritmoVM](../AlgorritmoVM/README.md#qué-etapa-explica-una-diferencia-de-tiempo) reparte el total en diez intervalos acumulados para las rutas de movimiento, color y complementos. Al guardar, el CSV de 57 columnas conserva los registros anteriores en sus archivos, el JSON incluye los segundos y el resumen admite la [comparación de medias por etapa](../AlgorritmoVM/interfaz_y_evaluacion/comparar_etapas.m). El [módulo por bloques](../AlgorritmoVM/GestionProcesamiento/README.md#tiempo-por-etapa-de-una-llamada) devuelve una fila por llamada en `info.rendimiento`.

En [SulcaBloques](../Data/resultados/Paneles_EVM/SulcaBloques/Tiempos.md), los 171 tiempos originales sustentan doce grupos del [CSV derivado](../Data/resultados/Paneles_EVM/SulcaBloques/Comparacion_tiempos.csv). En trece tomas con salida exclusiva de mapas, la mediana de PVM menos Riesz por pareja fue de 93,39 s en L1, 22,22 s en L2 y 2,63 s en L3. Las operaciones se identificaron en el código. Los tiempos parciales de ese ensayo no están disponibles. Se conservaron las huellas históricas. Tres de los ocho archivos del manifiesto cambiaron por la instrumentación de color, de modo que el verificador de aquel ensayo requiere la versión anterior.

En MATLAB R2024a pasaron la [prueba del registro](../Reportes/PruebasVM/Interfaz/testTiemposEtapas.m) con metadatos de control y la auditoría de la selección, las pasadas, las medianas y las diferencias del CSV derivado. Se revisaron 31 archivos con `checkcode`, con avisos de mantenimiento en el código preexistente. [Metodología](../TT_Overleaft/sections/03_Capitulo3_Metodologia.tex), apartados 4.10.2 y 4.10.3, compilada con XeLaTeX en 151 páginas sin referencias pendientes. Se inspeccionaron las páginas 120 y 121. Para continuar E5, validar la integración con videos y el coste de las marcas antes de las cinco repeticiones. No se procesaron videos ni se repitió el ensayo de Sulca en esta tarea.

## Señales temporales de las operaciones internas · 21 de diciembre de 2026

Se incorporaron en [Desarrollo](../TT_Overleaft/sections/Desarrollo/borrador_desarrollo.tex) seis gráficas vectoriales después de sus mapas espaciales. Las figuras 5.2, 5.4 y 5.6 corresponden a movimiento y las figuras 5.8, 5.10 y 5.12 a color. Se registraron en MATLAB R2024a los dos ciclos de las doce combinaciones de escena y familia mediante condiciones del depurador. El [protocolo](../Data/resultados/EncuentaFinal/Sinteticos_AB/Etapas/Internas/Temporales/PROTOCOLO.md) describe las coordenadas, las magnitudes y los controles. Cada uno de los doce CSV tiene 30 o 50 filas. Las 480 muestras pasaron la prueba de finitud y la comprobación de la ganancia. El [cotejo de los cortes](../Data/resultados/EncuentaFinal/Sinteticos_AB/Etapas/Internas/Temporales/cotejo.csv) dio una diferencia máxima inferior a 2 × 10⁻⁹ frente a las matrices anteriores. Se preservaron los códigos del motor y los resultados anteriores.

En O05 el módulo de la banda observada de PVM y Riesz se limitó a cero en seis cuadros. No extrapolar este efecto a la saturación de los videos. La compilación integrada no inició el proceso de Windows (1920). XeLaTeX local generó 150 páginas sin referencias pendientes y se revisaron visualmente las seis gráficas. Las mediciones de rendimiento y el piloto de percepción siguen siendo tareas independientes.

## Matrices internas de EVM, PVM y Riesz · 21 de diciembre de 2026

Las secciones 5.2 y 5.3 de [Desarrollo](../TT_Overleaft/sections/Desarrollo/borrador_desarrollo.tex) incluyen seis figuras y las ecuaciones de análisis, filtrado, amplificación y síntesis. En MATLAB R2024a se usaron puntos de lectura condicionales en una sesión independiente sobre las doce rutas sin complementos de AlgorritmoVM. Se verificaron la respuesta de las bandas seleccionadas, la frecuencia y la amplitud de salida frente al control breve de cada escena. El máximo desvío en amplitud fue inferior a 5 × 10⁻¹⁴ en su unidad de medida. No se modificaron los algoritmos ni los estímulos de la encuesta.

Consultar el [protocolo de inspección](../Data/resultados/EncuentaFinal/Sinteticos_AB/Etapas/Internas/PROTOCOLO.md) y las [escalas de 96 mapas](../Data/resultados/EncuentaFinal/Sinteticos_AB/Etapas/Internas/escalas.csv). Las figuras corresponden a n = 19 y n = 31 de pruebas de dos ciclos. El mapa de la fase oculta las regiones de peso inferior al 5 % del máximo únicamente para la visualización. Conservar la distinción frente a los MP4 de 300 cuadros y evitar usar tiempos de depuración en E5. La vista integrada volvió a fallar al iniciar el proceso de Windows (1920). Se verificó la compilación local con XeLaTeX y se inspeccionaron las páginas de las seis figuras. El siguiente paso experimental de E4 mantiene su alcance anterior.

## Modelo y contraste de los cuatro estímulos sintéticos · 21 de diciembre de 2026

Se actualizaron [Desarrollo](../TT_Overleaft/sections/Desarrollo/borrador_desarrollo.tex) y [Metodología](../TT_Overleaft/sections/Metodologia/borrador_metodologia.tex) con las escenas O01, O02, O05 y O06 de círculo y cuadrado. Las cinco figuras muestran el modelo de generación, fotogramas, diferencias espaciales y series ajustadas. El ensayo histórico de 33 archivos sigue disponible fuera del capítulo y no aporta cifras a la comparación actual.

MATLAB R2024a verificó los 4800 cuadros en los 16 MP4 locales y la coincidencia de las amplitudes y los picos de las señales principales con [Control_MP4.csv](../Data/resultados/EncuentaFinal/Sinteticos_AB/Control_MP4.csv). Se ejecutaron las doce rutas de AlgorritmoVM sin complementos sobre dos ciclos de cada entrada. Todas las salidas aumentaron la amplitud y conservaron el pico de 2 o 1,2 Hz. [Protocolo y scripts](../Data/resultados/EncuentaFinal/Sinteticos_AB/Etapas/PROTOCOLO.md) y [control independiente](../Data/resultados/EncuentaFinal/Sinteticos_AB/Etapas/control_breve.csv). El control breve no acredita eficacia perceptual ni sustituye los videos completos. La vista integrada no inició el compilador por el error de Windows 1920. Se utilizó XeLaTeX local y BibTeX.

Para continuar E4, distinguir el banco de cuatro escenas sintéticas del diseño propuesto de tres sintéticas y tres reales y de la encuesta web CCR5. Falta alinear el protocolo de aplicación y comprobar los estímulos publicados. No se modificaron la web ni las respuestas.

## GDGIF, síntesis wavelet y traslado de pruebas · 21 de diciembre de 2026

En la rama de trabajo se corrigió [GDGIF](../AlgorritmoVM/PVM/metodos/common/vmmRowGdgif.m) con μ/Γ según Yang y Jiang, ec. (11), manteniendo extremos replicados y ventanas impares mediante índices y `conv2`. En [EVM](../AlgorritmoVM/EVM/matlabPyrTools/reconWpyr.m) y [PVM](../AlgorritmoVM/PVM/matlabPyrTools/reconWpyr.m) se recoge la suma devuelta por `upConv` al sintetizar los detalles en una y dos dimensiones.

En MATLAB R2024a el error máximo de GDGIF en doble precisión fue 1,14 × 10⁻¹⁵ frente al cálculo directo. Wavelets dio una diferencia máxima de 8,53 × 10⁻¹⁴ en 286 mapas por biblioteca frente a la síntesis original con MEX. La prueba de bordes trasladada volvió a pasar. [Protocolo, resultados y caso impar](../Reportes/PruebasVM/VERIFICACION.md). En `daub4` la información de tamaño de los coeficientes puede ser insuficiente para recuperar las dimensiones impares. En ese caso extender antes de analizar y recortar al final si se pretende recuperar la forma de la entrada.

Los 15 archivos de pruebas y ejemplos originales se trasladaron a [Reportes/PruebasVM](../Reportes/PruebasVM/README.md). Se comprobaron las rutas de los 18 archivos MATLAB resultantes, los selectores de la interfaz, la apertura del evaluador y los controles de filtro guiado y signo de aceleración. El generador del ensayo sintético es externo y se carga a petición. Los ejemplos incluidos al final de `imGradient` y `pgmWrite` permanecen solo en los archivos originales de referencia. Se validaron 118 enlaces locales de las cinco guías afectadas. No se ejecutaron las baterías que generan videos ni se modificaron mediciones históricas. Para continuar E3, definir el protocolo de eficacia de los complementos antes de cualquier nuevo ensayo autorizado.

## Corrección de pyrConv en EVM y PVM · 21 de diciembre de 2026

Se modificaron las dos copias de [pyrConv de EVM](../AlgorritmoVM/EVM/matlabPyrTools/pyrConv.m) y [PVM](../AlgorritmoVM/PVM/matlabPyrTools/pyrConv.m) en el árbol de trabajo de `549bcc1`. Se corrigieron la extensión previa al filtrado, los márgenes de expansión, las esquinas de `extend` y la convención de los MEX cuando el filtro toca ambos extremos. Las bibliotecas permanecen independientes y usan cálculo local.

Se ejecutó [probar_bordes_pyrconv](../Reportes/PruebasVM/probar_bordes_pyrconv.m) con MATLAB R2024a y los dos MEX originales de EVM aislados como referencia. Los 36 casos por modo, ocho modos y dos bibliotecas dieron diferencia máxima de 1,55 × 10⁻¹⁵. El barrido adicional en memoria alcanzó 2,66 × 10⁻¹⁵ en 1 422 casos por biblioteca. Se comprobó la restauración del directorio y la ruta, así como la ausencia de avisos de `checkcode` en los tres archivos. La ganancia uniforme de EVM Y16 volvió a 31 en los cuatro niveles y en ambas dimensiones de prueba. Las bandas laplacianas intermedias coincidieron con la referencia hasta 8,37 × 10⁻¹⁶. [Protocolo, resultados y alcance](../Reportes/PruebasVM/VERIFICACION.md#evaluación-de-los-bordes-de-pyrconv).

No se regeneraron videos ni resultados previos. Para retomar E3 quedan independientes el retorno de `upConv` descartado en `reconWpyr` y la fórmula de GDGIF. Requieren su propio alcance de cambios.

## Evaluación de bordes de pyrConv · 21 de diciembre de 2026

La [guía de complementos](../Reportes/PruebasVM/VERIFICACION.md#evaluación-de-los-bordes-de-pyrconv) registra el protocolo, los ocho modos, dos paridades y el alcance en EVM. En MATLAB R2024a, la reducción de ambas copias locales difirió de los MEX de referencia en cinco modos y falló en `extend` por dimensiones de los pesos. La expansión difirió en `reflect1`, `repeat` y `extend`. El contraste de los MEX requirió el arranque normal de MATLAB, pues con `-nojvm` no se pudo cargar `corrDn.mexw64`. Se verificaron con `which` las rutas activas por separado.

Sobre la componente uniforme de 1 DN de la prueba Y16 de 128 × 160, α añadido 30, la ganancia del nivel 3 fue 31 en el centro y 10,76 en la esquina superior izquierda. El nivel 1 dio 31 en toda la matriz. La síntesis laplaciana de las bandas 2 a 5 para una imagen de unos alcanzó 1,05753 frente a menos de 2 × 10⁻¹⁵ con la referencia. El cambio aislado de la reducción en memoria resultó insuficiente. Se verificaron 73 enlaces locales de la guía. No se editaron archivos MATLAB, se procesaron únicamente matrices de control y se conservaron los resultados históricos.

Para retomar E3, con autorización de cambios, contrastar primero la reducción y la expansión de `reflect1` en las dos copias con los controles registrados. Verificar por separado los demás modos y la síntesis wavelet. `buildWpyr` y `reconWpyr` están en ambas bibliotecas. No se localizó una opción de reducción de ruido wavelet en la GUI.

## Controles de GDGIF y wavelets y artículos de complementos · 21 de diciembre de 2026

Se aclaró el uso de primitivas al estilo de EVM y se registraron el protocolo y los resultados en la [guía de complementos](../AlgorritmoVM/COMPLEMENTOS.md). En MATLAB R2024a, con matrices en memoria, GDGIF coincidió con μΓ a 5,76 × 10⁻¹⁶ y difirió de μ/Γ hasta 0,008787. En ambas bibliotecas de AlgorritmoVM, la síntesis de `reconWpyr` perdió los detalles en cinco casos. Recoger las salidas de `upConv` fue insuficiente. El control de `corrDn` con una constante reveló que la reducción rápida pone a cero datos externos incluso con bordes circulares y reflejados. Con análisis periódico de referencia y suma explícita de detalles se obtuvo un error relativo inferior a 4 × 10⁻¹² en los dos tamaños pares de `daub4`. El ciclo laplaciano sin amplificar recuperó la entrada. Se conservaron todos los archivos MATLAB. No se procesaron videos ni se comprobó eficacia experimental.

Se añadieron [ocho PDF científicos](../Referencias/README.md#02--complementos) con sus fuentes, cuatro sobre magnificación y cuatro sobre métodos de imagen. Los artículos de Verma y Raman y de Yang y Jiang sobre vasos quedaron enlazados por falta de PDF accesible. Se precisó en [Bibliografia.bib](../TT_Overleaft/Bibliografia.bib) el orden de las operaciones del trabajo de Verma y Raman. El PDF de la revista de Shahadi (2023) confirmó la ficha existente. Se verificaron 135 enlaces locales, 13 claves de la guía y 43 citas del auxiliar sin duplicados de clave ni DOI. No se recompiló la tesis. PDFium renderizó las 96 páginas de los ocho archivos. El extractor de Poppler carecía del mapa Adobe-Japan1 de una figura de Aubry, cuya página 7 se inspeccionó con PDFium.

Para continuar E3, si se autorizan cambios, revisar primero la extensión en `pyrConv` de las dos bibliotecas y su efecto en EVM. Contrastar GDGIF con la ecuación publicada y resolver la acumulación y los tamaños de wavelets antes de integrar ese candidato. Mantener separadas la verificación de operadores y la comparación de videos.

## Referencias y dependencias de complementos · 21 de diciembre de 2026

La [guía de AlgorritmoVM](../AlgorritmoVM/COMPLEMENTOS.md) coteja los cinco complementos actuales, seis candidatos y la organización del EVM original. Se verificó el uso de Wiener tras la magnificación de fase, wavelets antes de la síntesis y laplaciano local rápido antes de magnificar. Se agregaron cuatro entradas a [Bibliografia.bib](../TT_Overleaft/Bibliografia.bib), sin citas nuevas en los capítulos, y se completó el DOI de Kooij y van Gemert. Los autores y páginas de Shahadi 2023 se tomaron del artículo ante diferencias con Crossref. Se validaron 45 enlaces locales de la guía, 13 claves y las 43 citas del auxiliar existente, sin duplicados de clave ni de DOI. No se recompiló la tesis.

La revisión estática identificó operaciones compuestas dentro de matlabPyrTools y dependencias de diseño de filtros y procesamiento de imágenes. Para retomar E3, si se elige wavelets, comprobar la acumulación de detalles de reconWpyr con upConv local antes de aplicar el umbral. Se mantiene la revisión de μ/Γ en GDGIF. El encargo fue documental, sin editar archivos MATLAB, ejecutar programas de magnificación ni generar datos.

## Dos muestras de Frank · 21 de diciembre de 2026

[Visor temporal y espectral](../Data/resultados/Paneles_EVM/FrankDos/Comparacion.html), [mediciones](../Data/resultados/Paneles_EVM/FrankDos/Mediciones.csv) y [protocolo](../Data/resultados/Paneles_EVM/FrankDos/PROTOCOLO.md). Solo F1 y F2, partes inferior y superior del monocristalino a 40 V y 5 A. Se leyeron 51 EL y 51 fondos por muestra en JPEG gris de 640 × 512. Se procesó la EL corregida con EVM, PVM y Riesz de AlgorritmoVM en MATLAB R2024a, niveles 1 a 3, α añadido 30 e índices 2 a 10 de 51. Los 25 cuadros/s son la tasa configurada. No hay excitación periódica documentada. La reducción de EVM requiere pasar double a corrDn, resuelto en el adaptador sin modificar los algoritmos.

Se verificaron por decodificación los seis MP4 de 40 s (240 cuadros a 6 fps) y se probó el visor en Edge, incluida la coincidencia del cuadro central y la ventana FFT. Las pilas se transfirieron por tubería sin videos intermedios. EVM a nivel 1 conservó la forma del mapa y amplificó la banda ×31. RMS de banda de entrada y fondo de F1 de 5,72 y 5,22 DN, respectivamente. En F2 fueron 5,03 y 0,99 DN, con un 91,38 % de valores cero en el fondo. Para continuar, abrir F2 en el nivel 1 con «Variación y FFT juntas» y contrastar con F1 y los otros niveles. La estructura de los mapas no acredita defectos ni se puede equiparar a la excitación conocida de Sulca.

## Comparación de tres tomas de Sulca · 21 de diciembre de 2026

[Visor y videos](../Data/resultados/Paneles_EVM/SulcaTres/Comparacion.html) y [protocolo](../Data/resultados/Paneles_EVM/SulcaTres/PROTOCOLO.md). Reprocesadas solamente S01, S02 y S12 a nivel 2 con α = 30 mediante el módulo externo de AlgorritmoVM. Se comprobaron los tres SHA-256. Las nueve salidas tuvieron 600 cuadros, sin saturación al cuantificar. Las magnitudes de los coeficientes antes del redondeo coincidieron con los mapas f32 de Sulca16. Tras releer las salidas int16 el error relativo máximo en norma de Frobenius fue 0,083 %. Los mapas móviles se obtuvieron de ventanas de 100 cuadros sobre las salidas del filtro temporal global.

Se verificaron por decodificación tres MP4 de 1328 × 1248, 1500 cuadros a 20 fps y 75 s por toma. Se comprobaron los cambios de las cuatro vistas y la posición de los picos en el tramo sin media. Se verificó la lógica de capítulos y cambio de toma en JavaScript. Con autorización expresa se eliminaron los nueve intermedios .i16 de esta ejecución y se recuperaron 3.538.944.000 bytes (3,30 GiB). Se verificó por SHA-256 que el visor, los tres MP4, los doce CSV y los doce mapas de Sulca16 usados en la comparación permanecieron intactos. Para continuar, abrir el visor en 00:30 para comparar el parpadeo y en 01:00 para contrastar la FFT móvil con la global. No inferir detección de defectos a partir de estas tres tomas.

## Limpieza de resultados autorizada · 21 de diciembre de 2026

La limpieza se limitó a Data/resultados. Se retiraron 1.219 salidas locales antiguas (5.500.256.148 bytes), incluidos 319 videos y vistas de navegador. Afecta a CASME, CASME_evaluacion_10, Comparativos_64, EL_EVM, Evaluacion_global, pruebas, las corridas antiguas de Paneles_EVM y sus vistas web. Se conservaron los originales, las mediciones que contienen referencias de autores o del sensor, la documentación, el código de procesamiento, las publicaciones, la encuesta, Data/Tesis y los tres ensayos recientes Frank_Sulca, Sulca16 y SulcaBloques. Los registros históricos inferiores y sus enlaces describen el estado de cada ensayo en su fecha. Algunos archivos de salida citados ya no están disponibles.

El [visor general](../Data/resultados/Resultados.html) se actualizó para omitir las corridas retiradas, mantener las vistas de pilotos de encuesta e incluir los 37 montajes recientes de paneles. Se verificaron 184 fichas y 451 enlaces de video. El WMV del MIT baby_linear_inset conserva su limitación previa de decodificación.

En la limpieza anterior se retiraron los doce RAW intermedios .i16 de S01 y S21. Los mapas, las mediciones, los montajes y el [comparador](../Data/resultados/Paneles_EVM/SulcaBloques/Comparacion.html) se conservaron. No ejecutar la verificación que requiere esos RAW sin prever su regeneración. Los [originales de Sulca](../Data/Paneles/Sulca/Originales/) y sus [MP4 de 16 bits](../Data/Paneles/Sulca/MP4/) permanecen fuera de resultados. Las repeticiones idénticas de distintas figuras comparten almacenamiento mediante enlaces físicos.

## Módulo externo de 16 bits y comparación con Sulca16 · 21 de diciembre de 2026

Se implementó [GestionProcesamiento](../AlgorritmoVM/GestionProcesamiento/README.md) sin modificar los tres algoritmos ni la GUI. [Informe](../Data/resultados/Paneles_EVM/SulcaBloques/Informe.md) · [comparador](../Data/resultados/Paneles_EVM/SulcaBloques/Comparacion.html) · [diferencias](../Data/resultados/Paneles_EVM/SulcaBloques/Diferencias.csv) · [verificación de videos](../Data/resultados/Paneles_EVM/SulcaBloques/Videos.csv). En MATLAB R2024a pasaron 54 pruebas pequeñas. Los 855 mapas de magnitud coincidieron exactamente con el ensayo 2 a 640 × 512 y las seis comparaciones de RAW L2 con α = 30 dieron cero muestras distintas, también en los cambios de bloque. Los seis RAW nuevos de S01 y S21 a L1 con α = 30 se releyeron sin saturación y con firmas correctas. Se cotejaron ocho huellas de los archivos de procesamiento preexistentes.

Para redactar, separar la equivalencia de la implementación de la fidelidad a la FFT original. El bloque de 13 cuadros ocupa 8,125 MiB frente a los 375 MiB de la pila. Se trata del volumen de entrada y no de una reducción medida de RAM total. El lote tardó 3 h 49 min 20 s. Para inspección espacial conservar L1. La prueba abarca el modo Y ideal de una pareja ±k, sin validar otras bandas ni desplazamiento. Los datos y el lote permanecen en Data fuera de Git.

## Sulca nativo de 16 bits · 20 de diciembre de 2026

Se terminó el segundo ensayo en MATLAB R2024a. [Informe](../Data/resultados/Paneles_EVM/Sulca16/Informe.md) · [visor](../Data/resultados/Paneles_EVM/Sulca16/Visor.html) · [mediciones](../Data/resultados/Paneles_EVM/Sulca16/Mediciones.csv) · [protocolo](../Data/resultados/Paneles_EVM/Sulca16/PROTOCOLO.md). La ruta [vmmMagnificarY16](../AlgorritmoVM/interfaz_y_evaluacion/vmmMagnificarY16.m) de AlgorritmoVM conserva las unidades del sensor. Se reanudó desde S01 PVM L2 tras la interrupción, sin repetir los dos bloques terminados. Se verificaron las 19 pilas originales de 640 × 512 y 600 cuadros, 27 pruebas de equivalencia en un tramo, 855 salidas espectrales más 19 referencias de entrada, seis RAW de salida sin recortes y dos MP4 de 600 cuadros decodificados. Se comprobó por script la selección de mapas del visor. Los datos y utilidades del ensayo siguen en Data fuera de Git.

En 15 vistas moduladas, α = 30 y L1, las medianas de detalle RMS de gradientes tras compensar la ganancia de A−R fueron 100,0 % con EVM, 53,9 % con PVM y 70,9 % con Riesz. La primera cifra se explica por la ganancia 1 + α en el índice seleccionado. Los controles de aliasing y de cadencia irregular se analizan por separado. Para redactar, retomar la comparación L1–L3 de S01 y S21 y el cambio de fondo en S22. Distinguir la reproducción local de FFT y las métricas anteriores de AVI. No se dispone de etiquetas independientes para atribuir mejoras de detección.

## Frank y Sulca en AlgorritmoVM · 20 de diciembre de 2026

Se completó la comparación solicitada en MATLAB R2024a con EVM, PVM y Riesz en Y, Ideal sin guiado. [Visor local](../Data/resultados/Paneles_EVM/Frank_Sulca/Visor.html) · [informe y referencias](../Data/resultados/Paneles_EVM/Frank_Sulca/Informe.md) · [protocolo](../Data/resultados/Paneles_EVM/Frank_Sulca/PROTOCOLO.md) · [mediciones](../Data/resultados/Paneles_EVM/Frank_Sulca/Mediciones.csv). PV-Dataset.zip aporta cinco series EL y cinco controles BG. Los 12 RAR de Mendeley v1 se verificaron por SHA-256. Sus 32 pilas dieron 23 contenidos de píxel distintos. Se decodificaron 33 entradas, 99 resultados y 33 montajes. Se verificaron por separado métricas de regiones y correlaciones. En Frank se reconstruyó fondo, CLAHE y promedio y también se amplificaron fluctuaciones en BG. En 15 vistas de Sulca las ganancias medianas de panel menos suelo fueron 31,29, 32,01 y 28,94. En S21–S23 disminuyó la correlación espacial con la referencia de Fourier local.

Retomar F2 y su fondo, S01, S02 y S21 al redactar la comparación. Distinguir réplicas locales de los resultados publicados. No se recibieron máscaras de Frank ni mapas finales de Sulca. Las métricas miden intensidad con reducción espacial y α común, sin igualar ganancia ni validar detección de defectos. La colección y los resultados siguen en Data, fuera de Git.

## Viabilidad de electroluminiscencia con la Sony RX100 VII

El usuario confirmó la Sony DSC-RX100M7 de fábrica para la consulta fotovoltaica y que todavía no se eligió la muestra. El [piloto propuesto](../Data/resultados/Paneles_EVM/Protocolo_RX100VII.md) contrasta el montaje de Perez-Dawn con los modos de video de Sony y la rama Ideal · Y de AlgorritmoVM. La sensibilidad del equipo a la emisión de silicio sigue sin verificar. Se propone probar primero la respuesta óptica, sin modificar la cámara, y elegir una celda con contactos y límites de polarización directa documentados antes de definir la excitación con el laboratorio. No se ejecutaron ensayos, no se fijaron corrientes ni se cambió el código.

## Reducir video antes de magnificar · 18 de diciembre de 2026

La cabecera de [AlgorritmoVM](../AlgorritmoVM/README.md#reducir-un-video-antes-de-magnificar) abre [Reducir video](../AlgorritmoVM/interfaz_y_evaluacion/gui_reducir_video.m) desde EVM, PVM o Riesz. Al abrir, cambiar de video o pulsar **Restablecer valores** propone 0–15 s de reproducción, hasta 480 px de ancho, calidad 95 y MP4/H.264. Se verificó la ventana vacía y el ajuste a los límites de dos videos temporales de 2 y 20 s en MATLAB R2024a. El [reductor](../AlgorritmoVM/interfaz_y_evaluacion/vmmReducirVideo.m) trabaja cuadro a cuadro, admite cancelación y evita sobrescrituras. La estimación previa corresponde al volumen RGB de los cuadros decodificados. El consumo máximo de la magnificación depende del método.

En MATLAB R2024a, [testReducirVideo](../Reportes/PruebasVM/Interfaz/testReducirVideo.m) verificó los cuadros 13 a 36 del tramo de 0,5 a 1,5 s a 24 fps, la salida hasta el final, MP4 y AVI, entradas inválidas, cancelación y carga en las tres pestañas con conservación de F_s. La prueba abre el diálogo fuera de pantalla porque uiprogressdlg requiere una ventana visible. Se comprobó también **Solo guardar** con 299 cuadros de 480 × 270 a 29,97 fps bajo un límite de 10 s. Se usaron archivos temporales. No se ejecutaron ensayos de magnificación ni se midió el pico de RAM de grabaciones reales.

Para continuar, abrir `iniciar_vm`, pulsar **Reducir video**, elegir el tramo y el ancho y pulsar **Guardar y usar**. Comprobar F_s antes de procesar. La reducción se guarda por separado en `resultados/Videos_reducidos/` o en el directorio elegido.

## Electroluminiscencia y artefactos en las tres familias · 18 de diciembre de 2026

La [comparación con los autores](../Data/resultados/Paneles_EVM/Comparacion_autores.md) distingue la EVM del suplemento de Perez-Dawn, la resta sincronizada de Redondo-Plaza (2024) y sus mapas FFT de 2025. Se cotejaron las figuras 8 y 9, los protocolos de AlgorritmoVM, el código y los CSV. En la grieta con onda cuadrada, Riesz mejoró la CNR y redujo la caída del 80,2 % del TIFF al 50,2 %. EVM conservó el 75,8 %. En el cuadro 329 del recorte de laboratorio, el contraste celda menos fondo llegó a −254,95 Y con EVM 200. La amplitud incluye la respuesta del fondo.

Se verificaron medianas, recuentos, caída por par, dispersión y enlaces locales. La huella de la función de color del protocolo inicial difiere de la versión inspeccionada en `59e88b6`. Se respetaron los registros de cada lote. No se procesaron videos ni se ejecutó MATLAB. Para una réplica de laboratorio quedan pendientes la captura previa al montaje, sus condiciones de corriente y la versión exacta del código. Para validar detección en módulos se necesitan anotaciones independientes y controles sanos.

## Resaltados de lectura en los diez artículos en español

Se añadieron 49 anotaciones editables con notas y una [clave de colores](../Referencias/README.md#traducciones-al-español). Se verificó el recuento al reabrir cada PDF y se comparó la huella SHA-256 del texto extraído antes y después. Se revisaron visualmente ejemplos de EVM, PVM, Riesz, filtro guiado y celdas solares. El bloqueo de escritura de EVM se resolvió antes del guardado. Los PDF originales quedaron intactos. Si se vuelve a generar una traducción, conservar sus anotaciones. Para citar cifras, cotejar el artículo original. No se realizaron ensayos.

## Procedencia de los cinco complementos de AlgorritmoVM · 18 de diciembre de 2026

Se contrastaron los [artículos originales](../Referencias/README.md#02--complementos), la [interfaz](../AlgorritmoVM/interfaz_y_evaluacion/gui_magnification.m) y el historial local. El commit `2e59ad6` conserva antecedentes de BVMF, Jerk-Aware y Handheld en `tmp/tesis3_pre_ampliacion/Evaluacion/methods`. El README de AlgorritmoVM documenta la integración del guiado desde Filtros. No se acreditó una descarga directa del núcleo de los cinco complementos ni su autoría individual.

El [repositorio de Jerk-Aware](https://github.com/moppppu/JerkAwareVideoAccelerationMagnification/tree/929894545b9a9fda91870452c45ad14f93ef929f) comparte cinco auxiliares idénticos por identificador Git con PVM en `59e88b6`, presentes también en vidmag-master en `f32e617`. Su `applyTAF.m` usa diferencia de gaussianas. La [función local](../AlgorritmoVM/PVM/metodos/common/vmmGaussianDerivativeKernel.m) muestrea la segunda derivada gaussiana y normaliza la respuesta con signo. El árbol de [PVMHC](https://github.com/singleThreadD/PVMHC/tree/6b673e6064105c9f4cc999fcbb44f4a2fc7578ff) contiene 28 MP4 exclusivamente. Handheld local usa un rectángulo y ajuste OMP dentro de él, sin la segmentación GrabCut del artículo.

Para E3, revisar la regularización de [GDGIF por filas](../AlgorritmoVM/PVM/metodos/common/vmmRowGdgif.m) en las líneas 19–20. En la página 4 del [original de Yang y Jiang](../Referencias/02_Complementos/2024_Yang_Jiang_GDGIF.pdf), las ecuaciones (8), (10) y (11) emplean μ/Γ. El código calcula el peso Γ de (10) y usa μΓ. Falta establecer si fue deliberado y cuantificar el efecto con una entrada no uniforme. La prueba de imagen constante sale antes de ese cálculo. Se hizo revisión estática y visual del original, sin cambiar MATLAB ni ejecutar ensayos.

## Montajes por figura para revisar los resultados de la encuesta

Las carpetas [Color](../Data/resultados/EncuentaFinal/Sinteticos_AB/Color/) y [Vibracion](../Data/resultados/EncuentaFinal/Sinteticos_AB/Vibracion/) contienen Circulo y Cuadrado. Cada escena reúne cuatro enlaces físicos a los MP4 individuales, un montaje 2 × 2 y Parametros.txt. Se comprobó la identidad de los 16 enlaces y la correspondencia de las fichas. MATLAB cotejó los 4.800 paneles del [montaje](../Data/resultados/EncuentaFinal/Sinteticos_AB/comparar_figuras.m) con los cuadros de origen. El máximo error medio absoluto por panel fue 1,544 niveles RGB8. Se verificó la apertura de los cuatro montajes en Edge y se inspeccionaron los rótulos. Para E4, usar en la web los códigos neutros de videos y reservar los montajes rotulados para revisión del equipo.

## Círculo y cuadrado para la encuesta A/B · 18 de diciembre de 2026

En [Sinteticos_AB](../Data/resultados/EncuentaFinal/Sinteticos_AB/Entrega_web.txt) se generaron con MATLAB R2024a y AlgorritmoVM cuatro originales y doce procesados de 10 s. El círculo vibra horizontalmente y el cuadrado verticalmente a 2 Hz. Las dos figuras de color tienen geometría fija y modulación a 1,2 Hz. El [control de los MP4](../Data/resultados/EncuentaFinal/Sinteticos_AB/Control_MP4.csv) verificó 4.800 cuadros. Se preservaron los picos y aumentaron las amplitudes en las doce salidas. La ganancia de movimiento depende del algoritmo. [Protocolo y mediciones](../Data/resultados/EncuentaFinal/Sinteticos_AB/Protocolo.txt)

La versión pública 00687acc de la encuesta CCR5 presenta 12 pares de movimiento y 12 de color con cinco criterios por par. En el modo evaluador de Edge se sustituyeron localmente los archivos sintéticos durante la prueba de los 12 pares y se reprodujo un par completo de cada escena. Pendiente la integración en GitHub Pages de los MP4, las cuatro indicaciones y la versión de los estímulos. Retomar E4 con esa entrega y el piloto.

## Revisión de los diez PDF en español · 18 de diciembre de 2026

Se corrigieron términos, pasajes en inglés, pies de figura, tablas y rótulos, incluido el artículo sobre celdas solares. Se tradujeron el apéndice de PVM y las biografías de He et al. (2013). La inspección visual de páginas seleccionadas permitió corregir superposiciones sobre retratos y restos de fracciones junto a ecuaciones. Tras liberarse el archivo de EVM se completó su escritura.

Se renderizaron las 117 páginas con PDFium, se compararon sus dimensiones y recuentos con los originales y se verificaron los diez enlaces del [índice](../Referencias/README.md#traducciones-al-español). Las 41 huellas de los archivos organizados coinciden con las registradas antes de la reorganización. La revisión manual es parcial. Quedan rótulos incrustados y fragmentos técnicos en inglés. Para usar pasajes en la tesis, cotejar la página original, en especial las fórmulas en línea. La tarea fue documental y no requirió ensayos.

## Traducciones al español de las carpetas 01 a 03 · 18 de diciembre de 2026

El [índice de traducciones](../Referencias/README.md#traducciones-al-español) enlaza diez PDF de consulta en las subcarpetas Espanol. El usuario autorizó el modelo local inglés-español de Argos y las dependencias temporales de traducción y maquetación en tmp. Se tradujeron los bloques de texto, se revisaron títulos y resúmenes y se ajustaron términos como jerk, las fórmulas de BVMF y la composición de párrafos junto a ecuaciones. Se verificaron las huellas Git de los originales, la paginación y las dimensiones de las 117 páginas. Se inspeccionaron portadas y páginas interiores seleccionadas.

La revisión lingüística fue parcial. Se mantienen bibliografías, rótulos y partes de tablas y fórmulas en el idioma de origen. Antes de incorporar un pasaje a la tesis, cotejar la misma página del original, en particular los símbolos dentro del texto y las expresiones matemáticas del filtro guiado. No se modificó el código experimental ni se ejecutaron ensayos.

## Referencias de magnificación y paneles solares · 18 de diciembre de 2026

El [índice de Referencias](../Referencias/README.md) conecta las tres familias y sus complementos con el código de AlgorritmoVM. Incluye las 43 claves activas de la tesis, cotejadas con main.tex, sus capítulos, main.aux y Bibliografia.bib. Los 16 trabajos del estado del arte están localizados. Se reorganizaron los 40 PDF y un DOCX en seis carpetas. Se verificó el identificador Git de cada archivo antes y después del traslado y se conservaron los ejemplares adicionales. Se comprobaron los enlaces locales del índice y la guía solar y se corrigieron cuatro rutas en CONTEXTO, el informe de uniones y el protocolo de PVMHC.

Para retomar la documentación fotovoltaica, consultar la [guía de las 14 entradas](../Referencias/03_Paneles_solares/README.md). Distinguir el suplemento de Perez-Dawn de las pilas de Redondo-Plaza de Zenodo 14975906 y 15095552. Las tres publicaciones se usan en los ensayos y aún no tienen clave en la tesis. Se mantuvieron los datos, el código y las fuentes LaTeX en sus rutas. La organización documental no requirió recompilar ni ejecutar ensayos.

## Error de latexmk en Windows · 18 de diciembre de 2026

Los avisos de las 03:44 y 03:52 coincidieron con comprobaciones integradas. Un informe anterior registró la excepción c0000005 en MiKTeX251200-app.dll. No se confirmó el proceso padre ni la causa exacta de la excepción. La compilación directa de la tesis con XeLaTeX a las 03:53:50 produjo 136 páginas.

Se instaló el paquete ausente `latexmk` en MiKTeX del usuario y se agregó el directorio de Perl de Git al final del PATH de la cuenta. Con un entorno nuevo de Windows, `latexmk -v` informó la versión 4.90. La compilación con `-xelatex` de un documento temporal y su segunda pasada terminaron con código 0, según `latexmk.log` a las 04:07. Se verificó una página con `pdfinfo`, sin nuevos eventos de error durante la prueba. Queda comprobar el flujo del editor tras volver a abrirlo. Se conservó el PDF de la tesis y se documentó el [entorno de compilación](ENTORNO.md#compilación-documental-cuando-se-solicite).

## Filtro temporal y tipo de magnificación · 18 de diciembre de 2026

El [registro de rendimiento](../AlgorritmoVM/interfaz_y_evaluacion/vmmGuardarRendimiento.m) añade Filtro_Temporal y Tipo_Magnificacion junto al complemento. Se distingue la diferencia de Butterworth de EVM y PVM del pasabanda de Riesz. Los modos de luminancia Y y crominancia I/Q se clasifican como Color. El resumen separa las configuraciones y el guardado conserva los esquemas históricos de 32, 33 y 34 columnas.

MATLAB verificó 25 casos de metadatos en directorios temporales, con lectura de las 36 columnas, nombres, modos, protección contra duplicados, agrupación de repeticiones y las hojas Ejecuciones y Resumen de Excel. No se procesaron videos. E5 sigue pendiente para las mediciones experimentales. Se actualizaron la guía de uso y la sección 4.10.2.

## Nombre del complemento en el CSV de rendimiento · 18 de diciembre de 2026

[vmmGuardarRendimiento](../AlgorritmoVM/interfaz_y_evaluacion/vmmGuardarRendimiento.m) registra Nombre_Complemento como quinta columna y deriva de ella el indicador Sí/No. Las configuraciones base guardan Ninguno. El resumen y la exportación opcional a Excel incluyen el nombre. [vmmRutaRendimiento](../AlgorritmoVM/interfaz_y_evaluacion/vmmRutaRendimiento.m) selecciona el mismo archivo para escritura y consulta. Se actualizaron la guía y la sección 4.10.2 de la tesis.

Se verificaron en MATLAB 15 casos de metadatos de prueba, los 34 campos, la correspondencia del nombre con el indicador, la lectura de las dos hojas de Excel, la agrupación de repeticiones, la protección de identificadores duplicados y la conservación de registros de 32 y 33 columnas. Para continuar con E5 quedan pendientes las ejecuciones experimentales. No se procesaron videos.

El PDF principal estaba ocupado al iniciar la compilación. Al liberarse se regeneraron los auxiliares y el PDF con XeLaTeX. Se verificó visualmente la página 118 y el registro final quedó sin referencias indefinidas.

## Indicador de complemento en el registro de rendimiento · 17 de diciembre de 2026

El guardado de la interfaz llama a [vmmGuardarRendimiento](../AlgorritmoVM/interfaz_y_evaluacion/vmmGuardarRendimiento.m). El CSV tiene 33 columnas, con Complemento junto a Algoritmo. [resumir_rendimiento](../AlgorritmoVM/interfaz_y_evaluacion/resumir_rendimiento.m) incorpora ese campo cuando está disponible. En MATLAB R2024a se verificaron 15 casos con metadatos de prueba en carpetas temporales, los dos valores del indicador, el resumen, los identificadores duplicados, la conservación del CSV histórico y el rechazo de columnas incompatibles. No se procesaron videos ni se ejecutaron las repeticiones de E5. Se actualizó la sección 4.10.2, se compiló con XeLaTeX local y se revisó la página 118. El compilador integrado sigue sin localizar Latin Modern Mono.

## Procedimiento y registro del rendimiento en Metodología · 17 de diciembre de 2026

Se desarrollaron los apartados 4.10.1 y 4.10.2 de [Metodología](../TT_Overleaft/sections/03_Capitulo3_Metodologia.tex). El protocolo comprende seis pasos y cinco ejecuciones por configuración y video. Se cotejó el recorrido desde [iniciar_vm](../AlgorritmoVM/iniciar_vm.m) hasta el guardado en [gui_magnification](../AlgorritmoVM/interfaz_y_evaluacion/gui_magnification.m) y la agrupación en [resumir_rendimiento](../AlgorritmoVM/interfaz_y_evaluacion/resumir_rendimiento.m). El procesador ya genera el CSV v2 al guardar el resultado y confirmar el tipo de secuencia. La vista previa no añade filas. Se preservó el código, sin ejecutar MATLAB ni generar datos. Las 180 ejecuciones son una previsión del protocolo. Para continuar con la evaluación sigue abierto E5.

Se actualizó [main.pdf](../TT_Overleaft/main.pdf) con XeLaTeX y BibTeX de MiKTeX. Se revisaron las páginas 116 a 118, el índice y la ausencia de referencias pendientes. El compilador integrado sigue sin encontrar Latin Modern Mono.

## PVMHC · Corrección de fase de Jerk-Aware y Handheld · 17 de diciembre de 2026

E6 resuelto para el signo. La [prueba de regresión](../Reportes/PruebasVM/PVM/testAccelerationSign.m) detectó ganancia −1 en las cuatro frecuencias. En [vmmGaussianDerivativeKernel](../AlgorritmoVM/PVM/metodos/common/vmmGaussianDerivativeKernel.m) se normalizó el orden dos por la respuesta real con signo y se obtuvo +1. Se mantuvieron la suma de fase, la ponderación de jerk, OMP y la rama de color. En MATLAB R2024a el control de 24 cuadros del lote frente a llamadas directas dio RMSE RGB 0,02233 y 0. La sesión se interrumpió durante el excitador y se completó con ejecutarPVMHC(4) sin repetir las otras tres escenas.

Se guardaron ocho AVI y cuatro montajes en [signo_corregido](../Data/resultados/pruebas/signo_corregido/README.md), sin sustituir los anteriores. [Medidas](../Data/resultados/pruebas/signo_corregido/comparacion.csv) y [visor](../Data/resultados/pruebas/signo_corregido/Comparacion.html). Se verificaron los 1269 cuadros por método, los relojes, las referencias por fila, las identidades de error, los enlaces del informe y las cuatro fichas de PVMHC del [visor general](../Data/resultados/Resultados.html), actualizado con las vistas locales. El RMSE de la región bajó en los ocho pares entre 6,73 % y 73,94 %. Solo en la pelota las dos salidas se acercaron más a la publicación que la entrada. La similitud armónica de la viga fue baja. Para continuar, separar la amplitud de la oscilación y la retención de fondo de Handheld antes de ajustar parámetros. No se modificó la ganancia nominal ni se realizaron nuevos barridos.

## Reproducción directa desde el HTML · 17 de diciembre de 2026

Se actualizó [Resultados.html](../Data/resultados/Resultados.html) para abrirse desde disco sin servidor. Las 144 fichas enlazan 200 MP4 previos y 392 vistas web autorizadas, incluidas las dos salidas de la esfera con signo corregido. La carpeta web_mp4 ocupa unos 1,75 GB y queda excluida de la búsqueda de resultados del visor. Las fuentes permanecen enlazadas para las mediciones. El registro de conversión contiene tamaño, número de cuadros, duración y presencia de audio. Se verificaron los conteos y el tiempo del último cuadro de las vistas generadas.

Edge abrió desde disco los metadatos de las 592 rutas reproducibles sin errores. Se probó la reproducción de ejemplos MIT, del piloto de color y de la vista A/B de PVMHC. No se reprodujo cada clip de principio a fin. De las 114 rutas MIT, baby_linear_inset.wmv sigue sin cuadros decodificables. Su ficha permite consultar otra versión de la escena identificada por su nombre.

Para continuar tras añadir entradas, ejecutar el [generador](../Data/resultados/visor_resultados.py) con `--preparar-mp4` y comprobar el catálogo según las [instrucciones](../Data/README.md). Si la sesión de navegador conserva el visor anterior, recargar la pestaña.

## Visor de resultados · 17 de diciembre de 2026

Se publicó [Resultados.html](../Data/resultados/Resultados.html) con búsqueda, fichas, comparación A/B y métricas existentes. [Abrir_visor.cmd](../Data/resultados/Abrir_visor.cmd) actualiza el índice y sirve vistas temporales de WMV y AVI en la propia máquina mediante [Python y PyAV](../Data/resultados/visor_resultados.py). La apertura directa permite reproducir MP4 compatibles. [Instrucciones](../Data/README.md).

Se verificaron 143 fichas de ocho colecciones, 58 con tablas, y la existencia de los enlaces. Se incluyeron las 114 rutas MIT, las cuatro comparaciones PVMHC y los 22 montajes de Comparativos_64 con control al cierre. Se revisó la cobertura por identidad física para agrupar repeticiones de la encuesta. Edge reprodujo muestras MP4, AVI y WMV y se probó A/B en pantalla de escritorio y la disposición móvil del visor. No se comprobó la reproducción completa de cada archivo. El WMV baby_linear_inset del MIT no entregó fotogramas con PyAV ni OpenCV y figura identificado en la ficha. No se ejecutaron experimentos ni se guardaron conversiones.

Para continuar tras nuevas salidas, abrir el lanzador y revisar el recuento de Comparativos. Las pruebas cuantitativas deben usar las fuentes y los tiempos de cada ensayo. La sincronización del navegador es aproximada.

## Jerk-Aware y Handheld en PVMHC · 17 de diciembre de 2026

Se completaron los ocho AVI y cuatro [comparaciones sincronizadas](../Data/resultados/pruebas/Comparacion.html) sobre los 1269 cuadros de los cuatro originales. [Protocolo](../Data/resultados/pruebas/PROTOCOLO.md), [tabla](../Data/resultados/pruebas/comparacion.csv) e [informe](../Data/resultados/pruebas/README.md). El lote MATLAB R2024a procesó a resolución completa por orientación y escala, compartiendo los operadores de AlgorritmoVM. Se extrajeron las cuatro funciones auxiliares de Handheld a vmmHandheldOperators sin cambiar sus cálculos. El control directo de 24 cuadros a 64 × 64 dio RMSE RGB 0 y 0,0221 para Jerk-Aware y Handheld respectivamente. Se decodificaron las fuentes y los montajes, se verificaron cadencia, recuentos, enlaces locales y consistencia de errores. Se conservaron los 338 cuadros distribuidos de beam y se usaron 50 Hz de cálculo y 30 fps de reproducción para exciter. Se documentaron los ajustes inferidos.

En los ocho pares el incremento de Y a la frecuencia objetivo presentó un desfase absoluto de 164,0° a 179,7° respecto a la publicación. La amplitud local superó a la publicada en todos. La comparación es de concordancia entre videos, sin calibración física. Para continuar, revisar el signo de la corrección de aceleración antes de atribuir la diferencia a RGOMP o modificar parámetros. No se alteró el signo ni se realizó una segunda corrida.

## Parámetros por video · 17 de diciembre de 2026

Se añadieron ocho guías `Parametros_evaluacion.txt` en las [colecciones de entrada](../Data/Originales/). Las 106 fichas separan bibliografía, antecedentes locales y propuestas. Se cotejaron las tablas de los artículos, las presentaciones del MIT, los registros de cámara y las métricas previas. Se revisaron fotogramas de muestra para identificar el uso de las tomas y los montajes. Se verificaron nombres únicos, tamaños frente al inventario, bandas por debajo de Nyquist y lectura UTF-8. Hay 105 entradas en Originales y [V01](../Data/Sin_identificar/Grabaciones/V01.mp4) solo en su ruta previa. No se modificaron videos ni AlgorritmoVM. No se ejecutó magnificación en esta tarea documental.

Para continuar, seleccionar la vista fuente y el reloj de la ficha antes de definir el protocolo de evaluación. En particular, confirmar la correspondencia temporal del excitador PVMHC y de los montajes MIT antes de interpretar frecuencias físicas. Los α propuestos requieren validación en la región de uso.

## PVMHC · 17 de diciembre de 2026

Se descargaron 28 MP4 (73 315 625 bytes) de [singleThreadD/PVMHC](https://github.com/singleThreadD/PVMHC/tree/6b673e6064105c9f4cc999fcbb44f4a2fc7578ff). Se verificaron los tamaños, la cabecera MP4 y el identificador Git de cada archivo en disco. Para trabajar en PVM, seleccionar los cuatro `*_origin.mp4` de [Originales/PVMHC](../Data/Originales/PVMHC/). Las 24 salidas de los autores están en Referencias_publicadas. Se añadieron solo las cuatro entradas al inventario. No se ejecutó MATLAB ni se decodificaron los videos. Al comprobar las 106 rutas del inventario se encontraron 105 disponibles. Faltaba el enlace previo de V01 en Originales/Sin_identificar y se confirmó que existe [el archivo de origen](../Data/Sin_identificar/Grabaciones/V01.mp4). Se dejó intacto.

## Originales de trabajo por procedencia · 17 de diciembre de 2026

Se organizaron [102 entradas en siete carpetas](../Data/Originales/) mediante enlaces físicos NTFS. Se comprobaron rutas e identidad de archivo, tamaños, cabeceras y ausencia de otros tipos de archivo. CASME reúne diez AVI de análisis (2044 cuadros a 200 fps) y UBFC diez fragmentos de 15 s (4456 cuadros). [Criterios](../Data/README.md) y [correspondencia](../Data/inventario_originales.csv). Se mantuvieron las rutas que utiliza el lote Comparativos_64 que ya estaba en curso. El inventario global omite Originales y se comprobó su sintaxis. No se ejecutó el barrido, se recodificaron videos ni se modificó AlgorritmoVM. Para continuar, abrir los videos de trabajo en Originales y conservar las salidas y programas de evaluación en Data/resultados.

## Evaluación global de Data · 17 de diciembre de 2026

Se completó el [barrido local de 379 entradas](../Data/resultados/Evaluacion_global/README.md) con [visor](../Data/resultados/Evaluacion_global/Visor.html), 5.056 pruebas por variante y 112 adicionales de sensibilidad al margen en Y. En 151 entradas hubo un ajuste admisible y en 64 lo hubo para las tres familias. MATLAB R2024a usó operadores de AlgorritmoVM y un lote adaptado a regiones. Se corrigieron la selección de regiones faciales, la expansión y reducción EVM en el lote y los relojes de ocho WMV. Verificados registros, rutas, filtros del visor y controles de códec en estímulos breves. [Método y prioridad de registros](../Data/resultados/Evaluacion_global/METODO.md). Sin cambios al motor ni exportación masiva de AVI. Para continuar, filtrar «Tres familias» y confirmar la ganancia de los ajustes elegidos a resolución completa en tomas independientes si se solicita. No confundir este cribado con validación perceptiva ni con los ensayos históricos.

## UBFC-rPPG · 17 de diciembre de 2026

Se prepararon [diez fragmentos de 15 s con pulso y bandas por participante](../Data/resultados/UBFC_15s/README.md). El selector de 15 s excluye discontinuidades y exige concordancia del pico PPG con la mediana del sensor y con el color de piel. Se parametrizó la duración del exportador de seleccionar.py conservando 10 s por defecto. Se verificó la igualdad de píxeles con el origen y se decodificaron los 4.456 cuadros con VideoReader en MATLAB R2024a. Los diez AVI duran 15 s. Para continuar con una prueba de color en AlgorritmoVM, usar los cortes de cada fila y la frecuencia del AVI. Queda por evaluar la magnificación si se solicita.

Se amplió la colección a diez sujetos con 8, 9, 10, 12 y 13 desde la misma revisión pública de thachha901/UBFC. Se comprobaron las huellas de los cinco pares nuevos. Los diez AVI suman 18.366 cuadros declarados y las tres filas de cada señal coinciden con su número de cuadros. [Índice y parámetros](../Data/UBFC-rPPG/README.md). La selección de ventanas de pulso sigue disponible para una evaluación posterior.

Se incorporaron los AVI y señales de DATASET_2 de los sujetos 1, 3 y 4. [Ubicación, procedencia y verificación](../Data/UBFC-rPPG/README.md). Los tres archivos suman 4.716 cuadros declarados y cada fila de referencia contiene una muestra por cuadro. La descarga se completó con la distribución pública de Hugging Face tras el límite de Drive. Se comprobaron huellas y cabeceras. Las ventanas de color y el análisis de estos tres participantes quedan pendientes.

## Programas de evaluación junto a sus resultados · 2026-12-17

Continuar con los programas externos o exclusivos de cada ensayo en `Data/resultados`. Reservar cambios dentro de `AlgorritmoVM` para algoritmos y complementos. Se trasladaron los tres programas del [módulo completo](../Data/resultados/Paneles_EVM/15095552/Familias4Hz/README.md) y los cinco de [primeros planos](../Data/resultados/Paneles_EVM/15095552/Figura9/README.md), con sus instrucciones. Se conservaron la interfaz y el evaluador integrado. MATLAB resolvió las ocho funciones en sus nuevas ubicaciones, encontró las dependencias compartidas y leyó los índices de las tres ondas y las 1000 posiciones del TIFF D1 cuadrada sin procesar videos. El análisis estático conserva el aviso previo de concatenación en videoPaneles4Hz. No se regeneraron resultados. La carpeta Data está excluida por Git.

## Figura 9 · Primeros planos PCB en AlgorritmoVM · 2026-12-17

Se verificaron los CRC32 y tamaños de los [18 miembros de Zenodo](../Data/Paneles/15095552/Figura9/manifest.csv). Con [compararFigura9](../Data/resultados/Paneles_EVM/15095552/Figura9/compararFigura9.m) y [resumirFigura9](../Data/resultados/Paneles_EVM/15095552/Figura9/resumirFigura9.m) se procesaron en MATLAB R2024a las tres ondas de tres primeros planos. [Informe](../Data/resultados/Paneles_EVM/15095552/Figura9/README.md) y [visor](../Data/resultados/Paneles_EVM/15095552/Figura9/Visor.html). Las 27 salidas pasaron los controles. Se verificaron por decodificación nueve MP4 de 800 cuadros y un resumen de 240. Se corrigió un desfase de 1 px en las etiquetas de los centros de bloque al convertirlos a coordenadas de MATLAB. El resumen verificó extremos de coordenadas y recalculó CNR, caída y señal/residuo desde los CSV. Dos intervalos nulos de metadatos correspondían a imágenes diferentes.

Riesz logró cinco máximos de CNR y PVM la mayor mediana (7,92). EVM mejoró frente a entrada en las nueve tomas y conservó mejor la caída frente al sensor entre los métodos magnificados (error mediano 2,60 pp). Las regiones de la figura son aproximadas y las ondas repiten celdas. Siguiente paso si se solicita validar detección, contrastar con anotaciones independientes y controles sanos. No hay procesos pendientes.

## AlgorritmoVM · Comparación de tres familias sobre Y · 2026-12-17

Usar AlgorritmoVM para la continuación solicitada. Se habilitaron Ideal · Y y Guided Filter · Y en modo Color de PVM y Riesz, manteniendo I/Q inicial y BVMF y Jerk-Aware de brillo en EVM. Se verificaron testFiltrosInterfaz y testComplementosColor en R2024a. El nuevo [lote de MATLAB](../Data/resultados/Paneles_EVM/15095552/Familias4Hz/compararPaneles4Hz.m) emplea magnificarColorPiramide y vmmSignalMetrics. [Informe, videos y CSV](../Data/resultados/Paneles_EVM/15095552/Familias4Hz/README.md). Se conservaron los controles EVM y se procesaron seis AVI de PVM y Riesz. Se comprobaron las series originales, los mapas de referencia y las métricas. Se decodificaron tres MP4 de 800 cuadros y el montaje de nueve salidas de 214 cuadros. El análisis estático solo señaló la concatenación de un asterisco de advertencia en el montaje. No se ejecutó el lote completo probar_vm, que incluye otros ensayos.

EVM se prefirió en cuadrada por conservación del mapa y Riesz en senoidal por señal/residuo. En semisenoidal EVM se prefirió frente a PVM. Riesz quedó fuera de la comparación por desviación de ganancia de +11,51 %. No se recalibró con la evaluación. Si se inicia otra campaña, priorizar una calibración independiente de la semisenoidal y los detalles con defectos anotados. No quedan procesos activos.

## Tres formas de onda PCB de 4 Hz · 2026-12-17

Se completó la ampliación de [Zenodo 15095552](../Data/Paneles/README.md) con las secuencias PCB semisenoidal a 1080 W/m² y senoidal a 1050 W/m². Cada TIFF tiene 1000 cuadros con metadatos y CRC32 verificado. Se reutilizó el control cuadrado a 1120 W/m². El [protocolo](../Data/resultados/Paneles_EVM/15095552/Ondas4Hz/PROTOCOLO.md) conserva el recorte, la calibración de α con 200 cuadros por captura y la evaluación sobre 800. Se parametrizaron los scripts de análisis de Filtros4Hz sin cambiar AlgorritmoVM.

El [informe](../Data/resultados/Paneles_EVM/15095552/Ondas4Hz/README.md) y el [visor](../Data/resultados/Paneles_EVM/15095552/Ondas4Hz/Visor.html) comparan las 12 salidas. El guiado obtuvo entre 0,17 y 0,88 dB más que el ideal. Dentro del empate de 1 dB, el ideal conservó mejor el mapa frente al guiado en las tres condiciones. Hubo una sola captura por onda con irradiancias distintas. MATLAB R2024a decodificó los ocho AVI nuevos de salida, las dos entradas y los cinco montajes MP4. NumPy verificó series, mapas y decisión. Sin procesos pendientes. Para retomar, consultar la comparativa existente. Si se amplía en otro encargo, estudiar las tres condiciones con fuente externa PS por separado. No se descargaron esas condiciones ni las vistas parciales.

## Comparación de cuatro filtros de EVM en Y a 4 Hz · 2026-12-17

Para Zenodo 15095552, PCB cuadrada a 1120 W/m², se separó la calibración en los cuadros 1–200 de la medición en 201–1000. Se conservaron la entrada y el control ideal de α = 100 y se ejecutaron las otras tres rutas de AlgorritmoVM en MATLAB R2024a. [Protocolo](../Data/resultados/Paneles_EVM/15095552/Filtros4Hz/PROTOCOLO.md) y [resultados](../Data/resultados/Paneles_EVM/15095552/Filtros4Hz/README.md). En señal/residuo del contraste de 4 Hz, guiado 16,75 dB e ideal 16,58 dB quedaron dentro del margen de 1 dB. Se prefirió ideal por correlación del mapa con el TIFF (0,837 frente a 0,794). BVMF obtuvo 6,45 dB y Jerk-Aware 5,42 dB. La señal cuadrada aporta armónicos al residuo.

Se corrigió una comilla en los nombres de columnas de medir4.m antes de calcular las tablas. Se verificaron por decodificación los cuatro AVI y los dos montajes (800 y 214 cuadros). NumPy confirmó las métricas y comprobó cuatro bloques del TIFF. No se modificaron los algoritmos. No se generaliza desde una sola grabación. Si se autoriza otro ensayo, conservar los parámetros y evaluar una forma de onda distinta de 15095552, aún sin descargar. No hay procesos pendientes.

## Dos secuencias fotovoltaicas de Zenodo · 2026-12-16

Se adquirieron y verificaron [dos pilas TIFF de Redondo-Plaza](../Data/Paneles/README.md), 800 imágenes del registro 14975906 y una condición PCB cuadrada de 1000 imágenes del 15095552 con marcas de tiempo. La captura corresponde a infrarrojo cercano. Se retiraron a la papelera los seis MP4 de SolarIQ y PV in Motion descargados en esta tarea, sin secuencia adecuada de la superficie del panel. Se mantuvieron intactos los archivos anteriores.

Tras el [protocolo](../Data/resultados/Paneles_EVM/PROTOCOLO.md) y la selección de las regiones con los primeros 200 cuadros, se procesó el resto con AlgorritmoVM en MATLAB R2024a, EVM Y ideal, α de 10, 25, 50, 100 y 200. Se verificaron diez salidas, dos entradas, los MP4 de 600 y 800 cuadros y las tablas contra los datos originales con NumPy. La verificación usa posiciones en bytes, incluidas las tiras TIFF de dirección impar. [Mediciones y videos](../Data/resultados/Paneles_EVM/README.md). Con α de 100 la ganancia del contraste A menos B fue 98,50× a 4 Hz en 15095552 y 93,92× a 0,1653 ciclos/cuadro en 14975906. La cadencia física de este último no está confirmada. Para ampliar la evaluación, usar otra condición de 15095552 reservada sin procesar. Sigue abierta la búsqueda de RGB fijo con datos eléctricos simultáneos. No hay ensayos en curso.

## EVM en luminancia sobre el recorte de electroluminiscencia · 2026-12-16

Con autorización del usuario se aplicó el [protocolo](../Data/resultados/EL_EVM/PROTOCOLO.md) al cuadrante superior izquierdo sin rótulo (234 × 156). MATLAB R2024a ejecutó la ruta de AlgorritmoVM para Y, ideal de 0,07 a 0,13 Hz, α de 10, 25, 50, 100 y 200. Se verificaron los 1865 cuadros a 30 fps del recorte, las cinco salidas y la [comparación sincronizada](../Data/resultados/EL_EVM/Comparacion_EL.mp4). La luminancia redondeada del recorte coincidió con el área fuente en todos los cuadros. El ajuste de amplitud se comprobó también en NumPy desde el CSV.

En este clip, EVM 50 alcanzó 126,96 niveles de contraste oscilante a 0,1 Hz frente a 124,35 en la vista 200 de los autores. La vista del suplemento mantuvo más detalle. En EVM 200, un 39,13 % de las muestras de la zona de la celda alcanzó Y ≥ 254. [Resultados, límites y archivos](../Data/resultados/EL_EVM/README.md). Se mantiene pendiente obtener los originales de 60 fps y sus condiciones eléctricas antes de una validación con la banda de la tabla 1 del artículo. No se enviaron correos.

## Video suplementario de electroluminiscencia · 2026-12-16

Se revisó el [MP4 de ResearchGate](https://www.researchgate.net/publication/401582386_WhatsApp_Video_2026-01-11_at_192033mp4) de [Perez-Dawn et al.](https://doi.org/10.1016/j.solmat.2026.114280), disponible en `%USERPROFILE%/Downloads/WhatsAppVideo2026-01-11at19.20.33.mp4` (SHA-256 `01FE63E0F6B50642957CA03369FF8AD805A05B5F46A88EA8999BA82114872995`). Es un montaje H.264 de 468 × 360, 1865 cuadros a 30 fps. Arriba a la izquierda figura «Original», junto a tres vistas con α de 50, 200 y 500. El artículo describe corriente inyectada en oscuridad y capturas monocromáticas de 3600 cuadros a 60 fps.

Lectura del clip completo con VideoReader de MATLAB R2024a. En cada cuadrante se restó a la media de G de la celda (filas 62–124, columnas 74–106) la del fondo (mismas filas, columnas 14–46), con índices locales desde 1. Tras quitar la tendencia lineal y aplicar una ventana Hann, el máximo de la FFT entre 0,08 y 2,1 Hz fue 0,0965 Hz en las cuatro vistas (paso de 0,0161 Hz). Es compatible con 0,1 Hz. El cuadrante superior izquierdo permite explorar intensidad, pero el montaje comprimido no acredita la ganancia sobre el original. No se aplicó magnificación. Se redactó una solicitud sin enviarla. Para una evaluación cuantitativa, obtener las capturas anteriores a EVM y confirmar la modulación y el tiempo de muestreo con los autores.

## Complementos de color verificados en AlgorritmoVM · 2026-12-16

Las tres familias permiten elegir Ideal o Guided Filter para I/Q. EVM añade Ideal, Guided Filter, BVMF y Jerk-Aware en Y. Se actualizó la selección de controles, el nombre de salida, los parámetros de la etiqueta, el JSON y el CSV. El [protocolo y las mediciones](../AlgorritmoVM/README.md#protocolo-de-comprobación-de-los-complementos-de-color) corresponden a esta carpeta.

En MATLAB R2024a, [testComplementosColor](../Reportes/PruebasVM/Interfaz/testComplementosColor.m) midió 14 salidas sintéticas, incluidos cuatro controles α = 0. La norma en torno al pulso se corrigió convirtiendo los nueve valores temporales en un vector. Se confirmó la atenuación del incremento y se cuantificó la pérdida de ganancia a 2 Hz. En otra prueba temporal con diálogos simulados se procesaron y guardaron las diez variantes de Color tras volver a Movimiento. Los AVI de 48 cuadros a 24 fps, los JSON y los diez registros de rendimiento coincidieron. Se retiraron los archivos temporales.

La ejecución completa de `probar_vm` terminó con `ALGORRITMOVM_ALL_TESTS_PASSED` y código de salida 0, incluidas las pruebas de movimiento, filtros, evaluación, gráficas y exportación. Para continuar con la evaluación de eficacia, definir escenas, señales de referencia y criterios por canal antes de comparar con videos reales. El piloto perceptual sigue pendiente. Los ensayos sintéticos no modifican las condiciones ni los resultados de la encuesta.

## Color y complementos en la interfaz de AlgorritmoVM · 2026-12-16

Desde `iniciar_vm`, PVM y Riesz permiten elegir Movimiento o Color. En color se reutiliza `magnificarColorPiramide` sobre I/Q. El filtro guiado de luminancia se muestra junto al filtro temporal en EVM y Riesz de movimiento. El evaluador permite medir R, G, B y G − R en una ROI común. La guía se encuentra en [AlgorritmoVM](../AlgorritmoVM/README.md).

En MATLAB R2024a se comprobaron la visibilidad de los controles, el cambio de modo y el procesamiento y guardado desde ambas pestañas con un clip temporal RGB de 48 cuadros a 24 fps. Se corrigió el campo de captura `Fs_Hz` del registro de color y se cotejaron AVI, JSON y CSV. Pasaron las cuatro mediciones de color, la generación de las diez gráficas en G − R y las pruebas de regresión del evaluador. La prueba funcional queda separada de los resultados de la encuesta. El piloto perceptual sigue pendiente.

## Informe para implementar la encuesta en lenguaje cotidiano · 2026-12-16

Se prepararon la [guía para enviar al equipo web](../Data/resultados/EncuentaFinal/Guia_para_implementar_la_encuesta.pdf) y su [versión editable](../Data/resultados/EncuentaFinal/Guia_para_implementar_la_encuesta.docx). Las 19 preguntas cubren las seis secciones de la web 474d6ef y conservan 72 presentaciones y 228 valoraciones. Se propone distinguir estabilidad del brillo de visibilidad del tono en las escenas cromáticas. Se cotejó el texto de ambas versiones y se revisaron visualmente las nueve páginas del PDF. La paginación en Microsoft Word queda sin verificar. Retomar E4 implementando el texto y los controles del informe, completando responsable/contacto y conservación de respuestas, y comprobando comprensión y duración con personas en el piloto. El sitio público no se modificó.

## Prueba de la encuesta pública contra la metodología · 2026-12-16

Se completaron en Edge las 72 presentaciones de la web elegida, con 228 puntuaciones técnicas y sin transmisión al recolector. Los 32 MP4 cargaron sus metadatos y se probó reproducción en modo normal en las seis secciones. La [revisión metodológica](../Data/resultados/EncuentaFinal/REVISION_METODOLOGICA_WEB.md) contrasta la versión pública 474d6ef con las 54 presentaciones del capítulo, las fichas de color y estudios externos. Un error 500 simulado terminó en «Evaluación enviada». Retomar E4 con el protocolo armonizado, el control de modo y orden, la pregunta de brillo, una confirmación real de guardado en destino de pruebas y el piloto con personas.

## Derechos de los videos en la encuesta pública · 2026-12-15

Se cotejaron el HTML de GitHub Pages, los 32 enlaces MP4 y las huellas de los 32 archivos contra la entrega local. La [revisión por escena](../Data/resultados/EncuentaFinal/REVISION_LICENCIAS_WEB.md) incluye créditos y fuentes. Retomar con el permiso de redistribución del motor o su sustitución, la confirmación del alojamiento de UBFC y el crédito completo de CAMELOT. La revisión fue documental y el despliegue público sigue en la versión revisada.

## Publicación de las cuatro carpetas en GitHub — 2026-12-15

Se prepararon en el índice raíz `.gitignore`, `AlgorritmoVM/` (283 archivos), `Referencias/` (41), `TT_Overleaft/` (79) y `Reportes/` (28). Se retiraron sólo del índice 5.139 entradas externas, incluidos los dos gitlinks de Tesis3, y 16 auxiliares de compilación. El estado interno de ambos repositorios anidados se mantuvo igual. Se comprobaron en el inventario y en disco los destinos de los 95 videos de rutas antiguas.

Por solicitud expresa del usuario se creó y publicó el [commit 47ee428](https://github.com/Suarezc1224/Tesis_MagnificacionVideo/commit/47ee428ed1b579d09e9f2d2310fece4d84eb70c8). Se verificó con `git ls-remote` que HEAD y main de GitHub coinciden con el commit local. Su árbol contiene únicamente las cuatro carpetas y `.gitignore`, con 432 archivos en total, sin videos ni gitlinks. El repositorio raíz quedó limpio y sincronizado. Se conservaron los archivos locales y el historial. No se ejecutó MATLAB porque el encargo se limitó a Git. Para continuar, partir de main y comprobar el estado actual sin repetir la retirada del índice.

## Un caso recomendado por pregunta en la entrega web

Las 28 fichas de EncuestaFinal empiezan con la escena recomendada, la subcarpeta, la ganancia, el motivo y la secuencia de presentación. El índice incorpora `caso_recomendado`. La [guía web](../Data/resultados/EncuentaFinal/LEEME_WEB.md) documenta cómo seleccionar 17 presentaciones y recoger 28 respuestas por persona, rotando métodos y pares entre participantes. El piloto debe comprobar la comprensión y la duración de esta modalidad.

## Estímulos calibrados por pregunta en EncuestaFinal

Se regeneraron en MATLAB los tres procesados y el montaje de la elipse con α = 6 y del motor con α = 20. Los controles sobre los MP4 registran menor modulación del fondo fijo en EVM de la elipse y mayor desplazamiento en los tres métodos del motor. La [entrega web](../Data/resultados/EncuentaFinal/LEEME_WEB.md) aplica estas variantes en 10 preguntas de color y cuatro de vibración. El índice v2 relaciona cada pregunta con la condición que le corresponde. El montaje del sitio debe leer sus grupos y guardar la condición por respuesta. El piloto presencial de perceptibilidad, naturalidad y duración sigue pendiente. [Protocolo y valores](../Data/resultados/EncuentaFinal/AJUSTES.md)

## Entrega de contenidos para la implementación web

Los videos de cada pregunta están organizados en cuatro subcarpetas de escena. Cada subcarpeta contiene los cinco MP4 del caso y `Pregunta.txt` queda en la carpeta de la pregunta. Se actualizaron las fichas, el índice JSON y la guía web, y se verificaron las 560 rutas de las 28 preguntas.

[EncuentaFinal/LEEME_WEB.md](../Data/resultados/EncuentaFinal/LEEME_WEB.md) explica cómo montar la encuesta a partir de [encuesta.json](../Data/resultados/EncuentaFinal/encuesta.json). Cada una de las 28 carpetas contiene su ficha y 20 MP4 identificados por escena y método. Se cotejaron los 560 enlaces físicos con los 40 MP4 de origen y se eliminaron los enlaces anteriores de la carpeta Medios por solicitud del usuario. Se comprobaron las rutas del índice y de cada pregunta después de retirar esa carpeta. La persona encargada de la web puede continuar con las 72 presentaciones y 336 respuestas previstas.

## Carpetas de la encuesta final por pregunta

En [EncuentaFinal](../Data/resultados/EncuentaFinal/) quedaron 14 carpetas de preguntas de color y 14 de vibración. Cada bloque reúne cinco preguntas ACR, cuatro DSIS y cinco PC. Cada `Pregunta.txt` contiene el enunciado y la escala de la encuesta vigente, el objetivo, la forma de presentación y los parámetros de las cuatro escenas. Se cotejaron los 28 textos con el cuestionario y las referencias a las fichas de origen. La carpeta final contiene únicamente textos. El siguiente paso, cuando se solicite, es incorporar por escena la referencia, las tres salidas individuales y el montaje en una ventana, usando la correspondencia de métodos indicada en cada ficha.

## Bloque de vibración con ACR, DSIS y comparación por pares

La [encuesta local](../Data/resultados/encuesta/Encuesta.html) presenta la barra, el rectángulo, la estructura CAMELOT y el motor en 12 ensayos ACR, 12 DSIS y 12 PC. Los estímulos proceden de los resultados de AlgorritmoVM ya seleccionados para la encuesta. MATLAB cotejó los 4400 cuadros de las 16 vistas individuales de vibración frente a sus AVI. En Edge se verificaron las 72 presentaciones de ambos bloques, las posiciones de los estímulos, las transiciones, la recuperación tras recargar y la exportación de 336 respuestas de prueba. Continuar E4 con el piloto presencial de claridad, naturalidad, comprensión de las escalas, tiempos y pausas. [Procedimiento y fichas](../Data/resultados/encuesta/README.md)

## Bloque de color con ACR, DSIS y comparación por pares

La [encuesta local](../Data/resultados/encuesta/Encuesta.html) contiene 12 ensayos ACR, 12 DSIS y 12 PC, además de los cuatro paneles de vibración. Se convirtieron las 16 vistas individuales a MP4 y se comprobaron sus 4800 cuadros frente a los AVI maestros. Una prueba en Edge recorrió las 40 presentaciones, comprobó qué archivo se reprodujo en cada posición, la transición de las dos vistas en DSIS/PC, los 12 pares, la recuperación tras recargar y la exportación de 172 respuestas por criterio. Continuar E4 con una prueba presencial del tiempo de administración, la comprensión de las escalas y las pausas. [Procedimiento y CSV](../Data/resultados/encuesta/README.md)

## Cuatro escenas de encuesta con modos cromáticos de PVM y Riesz

Se implementaron en AlgorritmoVM las rutas de amplitud y residuo sobre I/Q y se publicaron ocho salidas nuevas junto a las cuatro salidas EVM previas. Primero se verificaron disco y elipse a 1,2 Hz. Después se verificaron los dos UBFC con geometría estable y picos coincidentes con el PPG de 1,6 y 2,0 Hz en ambas mejillas. Los cuatro paneles se cotejaron cuadro a cuadro y se probó en Edge la reproducción y la exportación CSV de las ocho escenas activas. El [informe con los valores y las fuentes](../Data/resultados/encuesta/metodos_color.md) y la [encuesta](../Data/resultados/encuesta/Encuesta.html) son el punto de continuación de E4. Falta el piloto perceptual en el monitor presencial.

## Tono directamente sobre la piel de los dos rostros UBFC

La [encuesta](../Data/resultados/encuesta/Encuesta.html) presenta ahora dos retratos con geometría fija y variaciones medidas por separado en cada mejilla. Se revisaron Wu (2012) y Wadhwa (2013, 2014). Las dos escenas usan agrupación espacial gaussiana en EVM y bandas individuales de 1,4–1,8 y 1,8–2,2 Hz. Los dos paneles de 300 cuadros conservaron los picos del PPG a 1,6 y 2,0 Hz en ambas mejillas y en las cuatro vistas. La traslación aparente máxima estimada en bordes fue 0,042 px. Se probó la reproducción y exportación de las ocho respuestas en Edge. El [informe y los controles](../Data/resultados/encuesta/color_rostros.md) explican la escala común y el alcance perceptual. Retomar E4 con la visibilidad y naturalidad del tono en el monitor presencial.

## Corrección de las escenas reales de la encuesta

La [encuesta activa](../Data/resultados/encuesta/Encuesta.html) presenta la mejilla real de los dos sujetos UBFC y su muestra cromática a luminancia fija, con la misma escala de lectura de 8× para las cuatro vistas. Esto atiende la observación de que el movimiento facial dominaba el color. La correlación entre la señal verde menos rojo de la piel y la muestra del MP4 superó 0,94 en todas las vistas. El motor de automóvil de la colección MIT reemplazó al ensayo de martillo de CAMELOT. Se midió un pico de 2,7 Hz en reproducción en el borde inferior de la cubierta. El [informe de revisión](../Data/resultados/encuesta/revision_escenas.md) incluye fuentes, unidades y controles. Se comprobó la reproducción de los ocho paneles y la exportación del CSV en Edge. Retomar E4 con la perceptibilidad de la mejilla y el borde del motor en el monitor del piloto.

## Encuesta presencial de ocho escenas de color y vibración

La [encuesta local](../Data/resultados/encuesta/Encuesta.html) y el [índice con las ocho fichas](../Data/resultados/encuesta/README.md) reúnen el original y las salidas anónimas de EVM, PVM y Riesz en cada panel de 10 s. Con los motores de AlgorritmoVM se completaron 14 salidas EVM Ideal e IIR para siete escenas, se reutilizaron los ocho Butterworth y se conservó la barra ya procesada. El Ideal por bloques reprodujo exactamente los 300 cuadros de control de la barra. El criterio de amplitud en la región de interés y saturación seleccionó Ideal en las ocho escenas. La revisión de fotogramas registró realce de contornos en los rostros de UBFC.

Se verificaron las correspondencias de las letras y los 2300 cuadros de los ocho paneles contra sus fuentes. Edge reprodujo las ocho escenas y exportó un CSV de ocho respuestas de prueba. Continuar E4 con un piloto en el monitor previsto para valorar perceptibilidad, artefactos y carga de la sesión.

## Barra sintética con los tres filtros temporales de EVM

La [comparación de filtros de la barra](../Data/resultados/Encuesta_vibracion/Barra_EVM/README.md) incorpora Ideal (V13) e IIR (V14) y referencia el Butterworth existente (V08). Los tres archivos se decodificaron completos, 300 cuadros por variante, con Guided Filter desactivado. Las ganancias de desplazamiento a 2 Hz fueron 3,06, 2,02 y 2,06 respectivamente. Este ejemplo permite decidir si el instrumento evaluará filtros además de las familias del piloto.

## Doce estímulos de vibración para la encuesta

El [índice de vibración](../Data/resultados/Encuesta_vibracion/README.md) reúne los doce AVI verificados, las dos referencias reales de 10 s, los originales sintéticos, las regiones de observación y las ganancias por método. Se seleccionaron WO impulsivo 4–14 s a 3,0 Hz y B10B11 3Y con martillo 5–15 s a 4,1 Hz. El seguimiento local preliminar alcanzaba su límite en el ensayo impulsivo con PVM. La búsqueda horizontal por correlación normalizada sobre plantilla temporal del original se aplicó a todas las escenas reales y sus salidas, con cero cuadros al límite. Una lectura independiente decodificó los 3300 cuadros y contrastó las amplitudes reales. Los dos bloques suman 24 estímulos de magnificación para el piloto a parámetros fijados. Retomar E4 con el diseño de ocho escenas, el orden y la reproducción en el equipo presencial.

## Doce estímulos de color para la encuesta

MATLAB R2024a ejecutó los motores de AlgorritmoVM a resolución nativa en los dos sintéticos y los dos fragmentos UBFC-rPPG. El [índice del bloque de color](../Data/resultados/Encuesta_color/README.md) enlaza los originales, los doce AVI con identificadores neutros, el protocolo y las mediciones. Todos contienen 300 cuadros a 30 fps. Se hizo una segunda lectura de los 3600 cuadros. La ganancia en la región a la frecuencia objetivo quedó entre 4,15 y 5,18 con EVM, 0,86 y 1,15 con PVM y 0,49 y 1,09 con Riesz. Son salidas para el piloto a parámetros nominales fijos. Retomar E4 con la reproducción y perceptibilidad en el monitor de la encuesta, el bloque de vibración y el diseño de ocho escenas.

## Dos escenas reales de color de UBFC-rPPG

Se descargaron de la distribución oficial los sujetos 5 y 11 de DATASET_2 con sus señales. El [protocolo y las escenas](../Data/UBFC-rPPG/README.md) documentan la selección por estabilidad facial y coincidencia del pico cromático con la onda de referencia a 1,6 y 2,0 Hz. Cada AVI conserva 300 cuadros idénticos a los originales, a 30 fps de presentación. Para retomar E4, usar estos dos clips como entradas reales del bloque de color junto a los dos sintéticos, calibrar la magnificación y validar perceptibilidad en el piloto.

## Dos originales sintéticos para el bloque de color

MATLAB R2024a generó los dos [AVI de color](../Data/Tesis/Sinteticos/Color/) según el [protocolo del generador](../Herramientas/VideosSinteticos/README.md). La lectura completa dio 300 cuadros por archivo, 1,2 Hz y variaciones RGB pico a pico de [8, 4, 0] y [0, 2, 10] niveles en las regiones centrales. El máximo cambio absoluto de luma de código fue 0,310 y 0,245 niveles respectivamente. MATLAB terminó con un error al cerrar después de verificar y publicar los dos archivos. Una lectura independiente de los AVI finales comprobó los 600 cuadros RGB, la señal prevista en el centro y los puntos de control. La comparación entre algoritmos y la visibilidad en el monitor siguen pendientes. Para continuar E4, seleccionar las dos escenas reales de color y documentar la calibración de los tres métodos antes del piloto.

## Evaluación visual de CASME (diez secuencias)

Se revisaron los diez paneles existentes de AlgorritmoVM, las AU anotadas, siete fases temporales y la evolución de un corte vertical por secuencia. El [informe con diez tablas](../Data/resultados/CASME_evaluacion_10/Evaluacion_visual.md) recoge tres preferencias por PVM, tres por EVM y cuatro casos sin preferencia clara. Es una evaluación cualitativa por muestreo sin validación por observadores. La configuración de escala y la ganancia efectiva limitan la generalización. Los enlaces remiten a cada panel y su original para contrastar el juicio.

## Lote CASME de diez sujetos procesado con los tres métodos

Se exportaron desde los AVI existentes los 30 MP4 individuales de EVM, PVM y Riesz a 25 fps. MATLAB verificó 2.044 cuadros por método, resolución de origen y coincidencia temporal con el original lento y el panel. El índice reúne las cinco vistas por secuencia.

Cada panel dispone también del original separado en MP4 de 25 fps, generado directamente desde el AVI de entrada. MATLAB verificó resolución original, fps, duración y conteo por lectura completa de cada pareja (2.044 cuadros por conjunto). Los dos enlaces de cada secuencia están en el índice del lote.

MATLAB R2024a completó 30 salidas EVM, PVM y Riesz con AlgorritmoVM, banda 2–15 Hz, Fs 200 Hz y α 5. Se cotejaron fotogramas, dimensiones y fps al montar las cuatro vistas, y se decodificaron los diez paneles completos a 25 fps (2.044 cuadros). El primer AVI de PVM se reabrió después de acortar su ruta temporal; se conservó ese resultado y se completó el lote. [Índice de paneles, parámetros y tiempos de ápice](../Data/resultados/CASME_evaluacion_10/README.md). Continuar la evaluación visual o cuantitativa a partir de los archivos existentes.

## Diez entradas CASME para evaluación

MATLAB R2024a preparó y verificó diez secuencias completas de diez sujetos diferentes del sujeto 01, con 2044 cuadros en total. [README y enlaces a los AVI](../Data/resultados/CASME_evaluacion_10/README.md). La tabla recoge el intervalo anotado, el ápice y la configuración inicial por video (Fs 200 Hz, cortes 2 y 15 Hz). Se verificaron lectura y metadatos. La magnificación de este lote queda disponible como paso posterior de evaluación.

## Comparación CASME con EVM, PVM y Riesz

MATLAB R2024a procesó las tres entradas CASME previas con EVM Butterworth y Riesz de AlgorritmoVM (200 Hz, 2–15 Hz, α 5). Los seis AVI nuevos y los tres paneles sincronizados con el original y PVM previo están en [Data/resultados/CASME](../Data/resultados/CASME/README.md). Se decodificaron y verificaron 290, 231 y 219 cuadros en cada fuente y panel. Los MP4 reproducen a 25 fps y marcan el evento anotado. La inspección visual del primer ápice confirmó el diseño. Consultar allí los parámetros y tiempos para continuar la comparación cualitativa. No se ha medido ganancia efectiva entre métodos.

## Prueba funcional CASME con PVM

Se localizaron los RAW en Data/CASME_II. Por solicitud del usuario se prepararon sub01/EP02_01f, EP03_02 y EP04_02 y se ejecutó el motor phaseAmplify de AlgorritmoVM en R2024a. Entradas RGB 640 × 480 a 200 fps, PVM octave/FIRWindowBP 2–15 Hz, α=5, σ=3, escala 0,5. MATLAB contrastó los MAT y decodificó 290, 231 y 219 cuadros, respectivamente, en entradas, salidas a 200 fps y comparaciones a 25 fps. Parámetros, protocolo, enlaces y ápices en [Data/CASME_preparados](../Data/CASME_preparados/README.md). La verificación de ejecución cubre PVM. Para inspección, abrir los tres MP4 en los tiempos anotados.

## Revisión de preparación CASME — 2026-12-11

Se cotejó `Herramientas/ProcessCasme/prepararCASME.m` con la GUI vigente de `AlgorritmoVM` y sus entradas EVM Ideal/Butterworth/IIR, PVM y Riesz. AVI RGB uint8 a 200 fps es compatible por contrato de código; la GUI inicializa Fs con el FPS del archivo y no importa el MAT del preparador. Se conservaron la ruta migrada CASME_II y cambios previos; se añadieron mínimos de tres cuadros (PVM FIR), 10 x 10 (Riesz) y RGB. `verificarCASME.m` comprueba por lectura un AVI existente y su MAT opcional, sin escribir ni magnificar. Procedimiento y límites en `Herramientas/ProcessCasme/README.md`.

MATLAB R2024a ejecutó checkcode sobre ambos archivos: comprobación estática, sin procesamiento ni experimentos. El inicio en sandbox falló por acceso a graphicsState.bin; el analizador pudo ejecutarse fuera del sandbox. No hay secuencias ni AVI visibles dentro de Data/CASME_II ni output en ProcessCasme en esta sesión: queda pendiente verificar un archivo real con `verificarCASME(rutaAVI)` y después la configuración concreta de los tres motores. No se generaron ni copiaron recursos científicos y no se modificaron los repositorios anidados.

Última revisión: **2026-12-10**, America/Guayaquil. Los 543 videos sueltos se reunieron en Data por procedencia; inventario anterior/actual y 139 accesos actualizados. Sin MATLAB, simulaciones ni ensayos.

## Evidencia previa conservada

| Estado | Evidencia original | Qué permite afirmar |
| --- | --- | --- |
| Reportado | [Desarrollo/datos/validacion_final.json](../Desarrollo/datos/validacion_final.json) | 21 videos alpha15, 9 controles alpha0, 3 paneles, 33 AVI medidos incluyendo entradas, 14 figuras y un PDF de 28 páginas; verificación numérica registrada como correcta |
| Confirmado por lectura de las 33 filas | [metricas.csv](../Desarrollo/datos/metricas.csv) y [LEEME](../Desarrollo/LEEME.txt) | Tres entradas, siete variantes y tres controles por entrada; las 33 ganancias coinciden con amplitud de salida/amplitud de entrada con tolerancia absoluta de 1e-10. No se remidieron los AVI |
| Reportado | [Tesis3/documentacion/VALIDACION.md](../Tesis3/documentacion/VALIDACION.md), fecha 2026-11-29 | Pruebas con MATLAB R2024a, interfaces, filtros, registro y exportaciones; alcance limitado a lo descrito allí |
| Reportado | [Reportes/Revision_Bibliografia.md](../Reportes/Revision_Bibliografia.md), [Revision_EstadoDelArte.md](../Reportes/Revision_EstadoDelArte.md) | Integración y corrección de citas, dieciséis trabajos del estado del arte y compilación previa. Los conteos pertenecen a esas revisiones y no se recertificaron ahora |
| Reportado | [presentaciones/README.md](../presentaciones/README.md) | Avance de 35 diapositivas con corte del 2026-12-02; adquisición real y evaluación subjetiva pendientes |

La validación archivada incluye una huella del PDF y 163 fuentes/entradas sin cambios según aquella ejecución; esa huella no se recalculó en esta tarea. Tras la reorganización de videos del 2026-12-10, las rutas anteriores de videos se resuelven mediante `Data/inventario_videos.csv`; los registros históricos no se reescribieron.

## Interpretación de los tres videos — 2026-12-08

- Encargo: explicar barra horizontal, rectángulo vertical y círculo fijo de brillo variable, con ecuaciones sencillas, derivadas y distinción entre EVM, PVM y Riesz. Corresponden a Desarrollo/Tesis2; no atribuir sus ganancias ni particularidades a Tesis3.
- Evidencia consultada: CSV de métricas y respuesta de filtros, fórmulas del generador, desarrollo matemático local, código de fase/filtros de Tesis2 y las tres figuras originales `Desarrollo/figuras/comparacion_video*.png`, inspeccionadas visualmente. Se comprobó aritméticamente la ganancia de las 33 filas; no se regeneraron señales, figuras ni resultados.
- Resultado: PVM FIR mide ganancias de movimiento 15.127/14.998 y Riesz 12.367/12.069 en barra/rectángulo. EVM mide 2.623–4.284 en movimiento y 6.629–11.160 en brillo; PVM conserva ganancia central de brillo 1 y Riesz da 0.956. Las derivadas de intensidad explican la sensibilidad de EVM tanto al movimiento como al brillo; PVM y Riesz modifican fase con representaciones distintas. Ninguno mide fuerza física.
- Límites: filtros históricos no equivalentes, ganancias espaciales y reconstrucciones diferentes, cuantización/compresión, perfiles deformados y ausencia de comparación a igual ganancia observada. La saturación registrada no nula aparece sólo en círculo/EVM IIR (fracción media de cuadro 0.00132797). Una respuesta pequeña al brillo es informativa para los métodos de fase; no prueba fallo de magnificación de movimiento. Las diferencias de ganancia no aíslan por sí solas la contribución de cada etapa ni establecen superioridad general.
- Estado Git observado: además de los cambios documentales y repositorios anidados ya registrados, aparecen bajas preexistentes bajo `tmp/python-plot/`; no se restauraron, eliminaron ni modificaron esos recursos.

## Configuración permanente realizada

- Creado AGENTS.md y el índice/documentos temáticos de Codex, con rutas, restricciones, decisiones y pendientes.
- Definidas cuatro habilidades locales y tres agentes nativos; inventarios en `Codex/skills` y `Codex/agents`.
- Documentados compatibilidad, permisos y procedimiento de recuperación sin dependencia del historial.
- Sustituida en `Desarrollo/LEEME.txt` una instrucción de archivar salidas antes de repetir por la conservación de originales y el uso de un destino nuevo, sin copiar resultados.
- Verificación documental completada: 21 archivos nuevos no vacíos, 71 enlaces locales válidos y sin espacios finales; cuatro habilidades con frontmatter YAML simple/nombres/descripciones comprobados y tres agentes parseados con `tomllib` de Python. Sin claves de modelo, permisos o proveedor en los agentes.
- `git diff --check` pasó. Los dos repositorios anidados conservaron sus 259 entradas y la misma huella del estado Git que al inicio. El único archivo preexistente editado fue `Desarrollo/LEEME.txt`; el resto son documentos/definiciones nuevos.
- El validador estándar `quick_validate.py` no pudo ejecutarse porque falta PyYAML. Se aplicó una comprobación alternativa del subconjunto simple de YAML utilizado, estructura y nombres, sin instalar dependencias. No se verificó la carga de perfiles en otra sesión ni se ejecutaron agentes/experimentos.

## Simplificación de Metodología — 2026-12-08

- Encargo completado: explicar directamente los procedimientos y usar los nombres de los algoritmos en el texto, sin mencionar las carpetas internas Tesis2/Tesis3. Se conserva la distinción entre ensayo inicial y algoritmos ajustados para no mezclar sus evidencias.
- Archivos afectados: capítulo `03_Capitulo3_Metodologia.tex` y sus tres fragmentos de `sections/Metodologia`; se ajustaron únicamente dos referencias dependientes en `sections/Desarrollo/borrador_desarrollo.tex`.
- Resultado: de 27 ecuaciones mostradas se conservaron dos, tiempo de captura y ganancia medida, con variables y ejemplos explicados; filtros, métricas y evaluación subjetiva se describen mediante procedimientos y tablas. Se mantienen las condiciones del ensayo, controles, citas y carácter previsto de la evaluación real/subjetiva.
- Comprobaciones: claves bibliográficas existentes, referencias internas de Metodología resueltas, ausencia de caracteres de sustitución y de nombres internos en el texto visible, y `git diff --check`. XeLaTeX y BibTeX locales compilaron las mismas fuentes en un directorio temporal, sin errores ni citas o referencias indefinidas en el último pase; se inspeccionaron las páginas afectadas y las tablas.
- Limitación del entorno: el compilador integrado no encuentra la fuente Latin Modern Mono; la compilación local sí la encuentra. `TT_Overleaft/main.pdf` continúa bloqueado por otro proceso, por lo que no se sustituyó ni se cerró el editor. Los archivos auxiliares de la compilación principal fallida pueden requerir regenerarse al recompilar. No se cambiaron fuentes ni configuraciones globales.
- No se regeneraron datos ni resultados, no se copiaron recursos originales y no se ejecutaron pruebas de algoritmos.

## Exclusión de Codex de GitHub — 2026-12-08

- Encargo: mantener locales todos los archivos de contexto, habilidades y agentes de Codex.
- Añadidas a `.gitignore` las reglas `Codex/`, `.codex/`, `.agents/`, `AGENTS.md` y `AGENTS.override.md`, conservando las exclusiones existentes. Ninguna de esas rutas estaba rastreada; no se modificó el índice ni se borraron archivos.
- Verificación completada: `git check-ignore -v` confirmó las cinco reglas, `git ls-files` listó cero archivos de esas rutas y `git diff --check -- .gitignore` pasó. El estado acotado sólo muestra `.gitignore` modificado. No se hicieron commits ni pushes. Se conserva el punto de continuación de Metodología indicado al final de este documento.

## Diapositivas de los tres videos — 2026-12-08

- Encargo completado: presentación didáctica de 28 diapositivas con ejemplo numérico PVM/Riesz, derivadas sencillas y explicación individual de señal temporal, ganancia, perfil y control de cada escena. Archivo final: [resultados_tres_videos.pptx](../presentaciones/resultados_tres_videos/salida/resultados_tres_videos.pptx). Guía y constructores en [su carpeta](../presentaciones/resultados_tres_videos/README.md). No se modificó el Beamer de avance.
- Fuentes: `Desarrollo/datos/metricas.csv`, `series.mat`, diagnóstico temporal, fórmulas y los tres MP4 de comparación originales. Se leyeron las series HDF5 con la biblioteca existente de MATLAB, sin iniciar MATLAB ni guardar otra copia del dataset. El usuario solicitó incluir los videos: se incrustaron dentro del PPTX, sin copias independientes de medios en la carpeta de trabajo.
- Verificación: 13 gráficas editables con libros de datos y procedencia, seis tablas y 28 notas con fuentes. Se contrastaron 11678 valores contra los originales. El redondeo a doce cifras significativas para compatibilidad con Excel introduce un cambio absoluto máximo inferior a 4.4e-11. Los tres videos incrustados coinciden byte por byte con los originales y están en las diapositivas 11, 16 y 21.
- Validación del archivo final: integridad, geometría, tipografía, notas, datos de gráficos e importación de las 28 diapositivas correctas. Se inspeccionaron las 28 diapositivas renderizadas; una nueva importación y render del archivo final produjo imágenes idénticas. Los informes compactos están en `.build/validacion.json`, `verificacion_fuentes.json` y `revision_render_final.json` dentro de la carpeta de presentación.
- Límites de aplicación: no se pudo probar la reproducción en PowerPoint. El importador de Artifact Tool omite la temporización de video al crear vistas estáticas, conservando los fotogramas. Comprobar los tres videos en el equipo de exposición sigue como D6. No atribuir a una vista estática la reproducción verificada.
- Entorno y soluciones: Artifact Session falló con «requires MXC in its execution environment», por lo que se usó el flujo local de Artifact Tool. Se creó previamente una presentación vacía en Spaces (`page_6dcbcf682ab48191809cea38628ea786`), que no es el entregable. Se corrigieron los espacios de nombres/acciones de medios, la precisión decimal de gráficos y los mapas de procedencia según las rutas reales del PPTX. Las comprobaciones finales pasaron sin modificar dependencias ni configuraciones globales.

## Estructura de referencia del usuario — 2026-12-08

- Registrada en [CONTEXTO](CONTEXTO.md#estructura-visual-de-referencia-indicada-por-el-usuario--2026-12-08) la captura del montaje metálico de tres niveles, con uniones rojas/anaranjadas e instrumentación cableada, por solicitud de conservarla como referencia. Se referencia la imagen adjunta original sin copiar recursos.
- Se consultaron fuentes primarias web y se inspeccionaron la imagen del montaje en la página de Yang y la figura 9 del PDF local de Wadhwa et al. (2013). No quedó confirmada una coincidencia visual suficiente para identificar el paper exacto; conservar la atribución como pendiente. No se añadieron citas a la tesis ni entradas BibTeX.
- Alcance exclusivamente documental; no se ejecutó MATLAB ni se adquirieron o regeneraron datos. La selección y caracterización del montaje real continúa dentro de E1.

## Diseño preliminar de estructura real — 2026-12-08

- Encargo: diseñar un montaje semejante al de referencia para comparar EVM/PVM/Riesz. Aclaración del usuario: empezar desde cero, excluir sensores y considerar PVC, tubo metálico y madera.
- Entregables: [ficha con dimensiones, materiales, uniones y protocolo](../Reportes/diseno_estructura_real/README.md), esquema original `esquema.png` y constructor `dibujar_esquema.py` en la misma carpeta. Se propone base y tres pisos comunes, cuatro columnas intercambiables y medición óptica mediante marcas. Las secciones son orientativas; no son un diseño de igual rigidez ni garantizan las frecuencias deseadas.
- Protocolo propuesto: original común para los tres algoritmos, calibración separada, ganancia observada objetivo inicial 5 y 24 grabaciones repartidas entre tres materiales, con control de reposo. Sin referencia física independiente, no afirmar exactitud absoluta ni calidad frente a una salida real ideal; conservar incertidumbre óptica.
- Fuentes: documentos locales de metodología/protocolo, páginas primarias de EVM/PVM/Riesz y documentación de captura/cámara. No se modificó la tesis ni su BibTeX. No se ejecutaron ensayos, modelos estructurales ni código MATLAB. Se generó únicamente el esquema propio y se revisó su disposición visual.
- Continuación: concretar cámara y FPS de captura, secciones disponibles y mordazas; después cerrar la fabricación y el protocolo de adquisición como tareas posteriores.

## Detalle de uniones para tubos de media pulgada — 2026-12-09

- Aclaración del usuario: PVC para agua y tubería galvanizada de ½ pulgada; aún no compra materiales. Se mantiene el alcance sin sensores adicionales.
- Creado [detalle de pisos, mordazas y armado](../Reportes/diseno_estructura_real/uniones_mordazas.md), con dos esquemas originales (`detalle_piso.png`, `detalle_mordaza.png`) y su constructor `dibujar_uniones.py`. Actualizados la ficha y esquema general para evitar conservar cotas anteriores como diseño vigente.
- Geometría propuesta: pisos de 300 × 200 × 12, ejes a 50 de bordes, pasos Ø26 y mordazas nominales de 70 × 70 × 30. M6 × 90 de apriete, M5 × 55 en pisos y M5 × 60 en base con cajeados Ø18 × 15; ajuste final sujeto al apilamiento real de herrajes y las muestras. Se distinguen los canales circulares ajustados al diámetro exterior de los rectangulares para madera.
- Verificados en fuentes de fabricante los valores nominales de referencia de PVC ASTM D1785 y acero NPS ½: diámetro exterior próximo a 21.3 mm. La dimensión nominal no equivale a un exterior de 12.7 mm ni acredita el producto local todavía no comprado. El catálogo de acero indica 1.27 kg/m; cuatro columnas de 1.05 m sumarían unos 5.33 kg nominales. No se pesó ni construyó nada.
- Límites relevantes: el galvanizado de ½ cambia mucho la sección y masa respecto al aluminio delgado inicial; revisar dinámica y cámara antes de dar por válidas banda 2–15 Hz o captura 120/240 FPS. El detalle no certifica carga, rigidez rotacional ni par de apriete. Se inspeccionaron los esquemas y se comprobaron formato y enlaces locales; no se ejecutaron simulaciones, adquisición ni MATLAB.
- Consulta posterior sobre fabricación/mercado: añadido al detalle un apartado con fabricación en carpintería/mecanizado y ejemplos STAUFF DIN 3015 para Ø21.3 mm, verificados en páginas del fabricante. Su montaje requiere revisar orientación, retención axial y posible escuadra; no son sustitutos directos de la mordaza dibujada. Se conserva la recomendación de una primera unión de madera dura ajustada a muestras. Sin precio ni disponibilidad local confirmados; no se realizó compra ni se cambió la geometría.
- Consulta sobre impresión 3D: añadida al mismo detalle una alternativa FDM en dos mitades, con PETG como candidato de prototipo, tornillería pasante y parámetros iniciales de laminado sujetos a comprobación. Se distinguen el ajuste geométrico y la conservación del apriete de una validación mecánica. No se seleccionó definitivamente el material de mordaza ni se generó CAD/STL, impresión o ensayo.
- Consulta sobre MDF: documentada una variante inicial de pisos 300 × 200 × 15, con geometría de perforaciones común, M5 × 60 y reparto de presión mediante arandelas amplias o contraplacas. Se conserva como alternativa pendiente de selección y comprobación; los esquemas siguen representando contrachapado de 12 mm. Registrar masa y mantener pisos iguales entre los tres juegos de columnas. Sin fabricación, cálculo de carga ni ensayos.

## Corte láser y efecto del espesor — 2026-12-09

- El usuario confirmó corte láser únicamente de MDF de 3 mm y consultó el efecto del espesor en los experimentos. Se documentó en el detalle la propuesta de cinco capas completas pegadas por piso, aproximadamente 15 mm nominales; sigue pendiente de selección, fabricación y comprobación.
- Se explicó la influencia de masa, rigidez de flexión y pegado en la respuesta. La dependencia ideal de flexión con h³ se contrastó con la ecuación 4.60 de Structural Mechanics del MIT; no se extendió a la rigidez lateral global ni se presentó un cálculo de frecuencias. La comparación 5× de masa y 125× de rigidez sólo ilustra placas homogéneas ideales con iguales propiedades, sin adhesivo ni perforaciones.
- Se conservan los mismos pisos y procedimiento de pegado entre PVC, galvanizado y madera, y el mismo video para EVM/PVM/Riesz. Una unión no adherida entre capas no equivale a una placa monolítica. Se añadió armado propuesto, control de espesor/masa final y revisión de herrajes. Sin cortes, fabricación, simulación ni ensayos realizados; no se generó un archivo de corte definitivo.

## Verificación del montaje del artículo benchmark — 2026-12-09

- Encargo: comprobar en el PDF local *A Benchmark Dataset for the Validation of Phase-Based Motion Magnification-Based Experimental Modal Analysis* cómo se construye el marco usado como referencia. Fuente: Dragonetti, Civera, Miraglia y Ceravolo (2025), Data 10(4), 45, DOI [10.3390/data10040045](https://doi.org/10.3390/data10040045).
- Confirmado por lectura del PDF original, revisión visual de la página 4 y contraste con el editor: columnas planas de aluminio EN AW 6060 de 20 × 3 mm; tres pisos de aluminio de 400 × 400 × 5 mm; separación entre pisos de 300 mm; escuadras atornilladas de acero con alas iguales de 20 mm y espesor de 2 mm; base de acero de 500 × 500 × 5 mm sobre cuatro apoyos. La figura 1 muestra uniones al piso superior y a la base.
- Añadido el contraste al [detalle de uniones](../Reportes/diseno_estructura_real/uniones_mordazas.md). Los 3 mm del artículo corresponden a las columnas y no al piso; los 15 mm de MDF o cinco capas son una propuesta propia, no una exigencia publicada ni una equivalencia con el aluminio. No se identificó este artículo como origen de la captura inicial ni se modificaron dibujos o cotas del boceto propio.
- Alcance documental: sin adquisición, fabricación, simulación, ejecución de MATLAB ni descarga/copia del dataset. No se añadieron entradas BibTeX ni se modificó la tesis.

## Propuesta concretada de MDF y mordazas impresas — 2026-12-09

- Encargo: explicar cómo quedaría la estructura tras contrastar el artículo benchmark. Se propone para el primer prototipo MDF laminado de 300 × 200 × aproximadamente 15 mm, cinco láminas de 3 mm pegadas por piso, y cuerpos PETG de 70 × 70 × 30 mm impresos en dos mitades. No consta compra, impresión ni validación física; no presentar estas elecciones como adopción confirmada del usuario.
- Actualizados ficha, detalle, constructores y los tres esquemas originales existentes, sin duplicar recursos. Conservadas base de 450 × 350 × 36, columnas de 1050, ejes, pasos Ø26 y luces libres de 300. Se explicita la diferencia entre 330 mm de separación de pisos y 300 mm libres entre mordazas; cotas superiores 330, 660 y 990. M5 × 60 en los pisos; base preparada por carpintería, fuera del corte láser de MDF.
- Revisadas visualmente las tres figuras y sus rótulos. Comprobación documental y de sintaxis de constructores; se regeneraron sólo dibujos geométricos, sin calcular respuesta estructural. Referencias de PETG, adhesivos para MDF y corte láser consultadas en Prusa, European Panel Federation y Trotec. No se generaron archivos CAD/STL/DXF ni se ejecutó el protocolo experimental.
- Continuación: concretar cámara/FPS, obtener muestras de columnas, comprobar un piso laminado y una mordaza antes del juego completo y revisar especialmente el escenario galvanizado. La construcción sigue siendo propuesta propia, sin equivalencia con el aluminio del artículo ni frecuencias verificadas.

## Conduit Pacífico y Kubiec y mordazas sin perforar - 2026-12-16

- El usuario identifica conduit pesado PVC Pacífico ¾ × 3 m y EMT metálico Kubiec ¾ × 3 m, dispone de palos de escoba y aclara que aún no ha hecho agujeros en las mordazas. No se infiere que los tubos estén comprados o medidos ni que los cuerpos de mordaza estén impresos.
- Referencias consultadas: ficha Pacífico para PVC rígido pesado 23.37 × 1.25 y anexo Fuji/Kubiec para EMT de exterior 23.42 ±0.13. Confirmar correspondencia de las unidades comerciales: Pacífico blanco SKU 830755 frente a ficha gris/crema; Kubiec nacional SKU 302112 frente a línea Fuji. La masa de tienda de 0.51 kg/3 m no coincide con la referencia de línea de 0.647 kg/m y queda pendiente de aclaración/pesaje. Fuentes vinculadas en el detalle.
- Actualizados ficha, detalle, tres imágenes, PDF A3 y SCAD: canal circular de referencia Ø23.6, sujeto a muestras y cupón. Pisos conservan pasos Ø26 y tornillería/alturas. Se sustituye el listón rectangular por palos de escoba, con canal circular de diámetro pendiente; el SCAD impide generar esa variante mientras d_madera permanezca sin definir.
- Revisadas visualmente las tres figuras y ambas páginas renderizadas. Comprobadas sintaxis Python, cotas esenciales del PDF, geometría nominal y enlaces locales. No se compiló SCAD/STL, perforó, imprimió ni ejecutó MATLAB, ensayos o simulaciones de la estructura.
- Continuación del montaje: medir muestras, confirmar variante/masa del EMT, ajustar una mordaza antes del juego completo, revisar el paso del palo y concretar cámara/FPS. La revisión de cotas no demuestra aptitud estructural o eficacia de magnificación.

## Planos acotados para fabricar el prototipo - 2026-12-10

- Encargo: completar las otras dos imágenes con todas las dimensiones y ubicación de pernos. Se sustituyen `detalle_piso.png` y `detalle_mordaza.png` por láminas acotadas generadas desde un PDF vectorial A3 de dos páginas. Incluyen origen/coordenadas de cuatro pasos Ø26 y ocho ranuras por piso, ubicación de ranuras y rebajes de base, caras de mordaza, ejes M5/M6, apilamientos, cantidades y alturas de montaje.
- Archivos: [PDF A3](../Reportes/diseno_estructura_real/output/pdf/planos_fabricacion.pdf), [SVG 1:1 de una lámina de MDF](../Reportes/diseno_estructura_real/piso_laser_300x200.svg), [mordaza SCAD paramétrica](../Reportes/diseno_estructura_real/mordaza_parametrica.scad) y guía ampliada en `uniones_mordazas.md`. Constructor `planos_fabricacion.py`; `dibujar_uniones.py` se conserva como entrada compatible, sin duplicar figuras.
- Corrección geométrica de base: ocho ranuras 8 × 6 en lugar de fijar rígidamente las mitades a taladros, rebajes inferiores Ø22 × 15, arandela inferior Ø15 y M5 × 65. Sustituye Ø18 y M5 × 60 del boceto previo para alojar ajuste y arandelas. Sin cambiar base 450 × 350 × 36, pisos, columnas o alturas.
- Cuerpo impreso: envolvente ensamblada 70 × 70 × 30, separación inicial de 1 y dos mitades de 34.5 × 70 × 30 antes de huecos. M5 Ø5.5 verticales en (x,y)=(±25,0); M6 Ø6.5 paralelos a x en (y,z)=(±25,15). Canal Ø21.5 de ejemplo, o 4.2 × 15.2 para listón, ambos sujetos a muestra y cupón. Ninguna rosca impresa.
- Verificación: dos páginas renderizadas e inspeccionadas, texto legible; posiciones de corte y taladros, separación geométrica de canales y apilamientos nominales comprobados aritméticamente. Revisados sintaxis Python, estructura XML/coordenadas del SVG y coherencia documental. Los M5 × 65 y arandelas normales M5 fueron contrastados con fichas comerciales de Accu/Bossard; no se confirmó disponibilidad local.
- Límites: sin OpenSCAD disponible para compilar/exportar STL; el SCAD se entrega como fuente editable con dimensiones revisadas, sin validación de malla. No se imprimió, cortó, adquirió material ni calculó capacidad, rigidez o frecuencias. Estos planos son de prototipo y no cierran el protocolo experimental.

## Organización de todos los videos en Data — 2026-12-10

- Solicitud: mover todos los videos a Data con subcarpetas por autor, paper o dataset. Se inventariaron nombres y metadatos sin decodificar recursos. El primer conteo de 515 omitía extensiones en mayúsculas; la revisión sin distinción de mayúsculas encontró 543 videos, incluidos diez MP4 de cámara y dieciocho MOV de FOLDERS.
- Resultado confirmado: 543 videos, 10 021 958 316 bytes, agrupados en CASME_II (257), MIT (114), Dragonetti_2025 (18), Tesis (134) y Sin_identificar (20). Detalle en [Data/README](../Data/README.md), correspondencia completa en [inventario](../Data/inventario_videos.csv). Se movieron los originales y sus recursos asociados: árbol CASME, FOLDERS con señales y scripts, XML de cámara, marcadores .completo.mat y registros de pruebas. Se conservaron las cuatro parejas preexistentes del suplemento Riesz sin fusionarlas. Tres ZIP preexistentes de presentaciones acompañan sus colecciones MIT; no se extrajeron.
- Procedencia: sitios oficiales EVM/PVM y README original Riesz; paper de Dragonetti et al. y registro CAMELOT de Zenodo vinculan el conjunto FOLDERS con esa colección. No se contrastaron hashes con una descarga publicada ni la autoría de cada clip ambiguo. Las grabaciones V01/cámara/versiones ligeras quedan con autor pendiente (D7).
- Verificación del traslado: destinos únicos, tamaños y fechas UTC iguales a los originales, ausencia de los videos en rutas anteriores y ningún video suelto fuera de Data. Se actualizaron y comprobaron los 139 destinos de accesos Windows y el inventario de Evaluacion_Videos, conservando categorías y nombres. Ajustadas sólo rutas directas en ocho fuentes MATLAB, constructor/verificador de presentación y guías; no se alteraron cálculos ni resultados. Los datos históricos y los medios incrustados en documentos se conservaron.
- Comprobaciones: prevalidación de 35 movimientos sin colisiones, verificación de metadatos tras mover y sintaxis del constructor Node; `git diff --check` sin errores en las fuentes rastreadas afectadas. No se ejecutaron MATLAB, generadores, pruebas numéricas ni compilaciones. Los destinos futuros de guardado de las GUI se mantienen por versión; el encargo fue trasladar recursos existentes. Data sigue ignorada por Git. No hubo commits, copias, recodificación ni eliminación de archivos.
- Herramienta local de la migración: `Codex/organizar_videos.ps1`, específica del estado previo y con prevalidación; no volver a ejecutarla sobre el estado reorganizado. Para nuevas consultas, utilizar el inventario actual.

## Comparación MATLAB de Dragonetti y programa actual — 2026-12-10

- Solicitud: explicar diferencias respecto al código vigente. Se tomó `AlgorritmoVM` como implementación actual, conforme al punto de continuación; comparación estática, sin ejecución ni cambios funcionales.
- Confirmado en los once `.m` de `Data/Dragonetti_2025/FOLDERS/I_Matlab`: leen señales de Excel, eliminan media, filtran con `butter(5,[0.5 20]/(fs/2))` y `filtfilt`, calculan FFT y PSD de Welch; cuatro incluyen espectrogramas. No contienen motor de video/magnificación ni ERA/SSI. Ejemplo: `C_Impulsive_Y_DataProcessing.m`, líneas 18 y 25–43.
- Confirmado en `AlgorritmoVM/PVM/phaseAmplify.m` y `interfaz_y_evaluacion/analisis/vmmAnalyzeVideos.m`: el procesador magnifica videos y el evaluador extrae traslación con signo por ROI mediante registro fotométrico, o intensidad media; estima frecuencia, amplitud, ganancia y desfase, con métricas frente a referencia ideal opcional. No equivalen a identificación modal multicanal ni a validación contra acelerómetros.
- Fuente primaria contrastada: [Dragonetti et al., sección 4.2 y referencia 38](https://doi.org/10.3390/data10040045) declara Motion Microscope MIT versión 2017, sensores virtuales por piso y posterior ERA/comparación con acelerómetros. La ruta PVM local se documenta como derivada de Wadhwa 2013; no se verificó equivalencia de implementaciones con el motor 2017. Los scripts locales de señales usan 0.5–20 Hz, mientras el artículo declara 1–80 Hz para el filtrado de acelerómetros; no tratarlos como protocolo idéntico.
- Actualizada sólo la nota de alcance de los scripts en `Data/README.md`. Para profundizar en equivalencia del magnificador haría falta inspeccionar el código específico de Motion Microscope; no se descargó ni extrajo. No se ejecutó MATLAB, no se analizaron Excel/videos ni se calcularon nuevas métricas.

## Errores o discrepancias relevantes

1. **Texto ajeno en la tesis.** `TT_Overleaft/main.tex` incluye `sections/04_Capitulo4_Resultados.tex` y `sections/05_Capitulo5_Conclusiones.tex`, que aún contienen SCADA/Modbus/MACsec. Se confirmó leyendo las fuentes. No son resultados ni decisiones de magnificación; falta corregirlos en una tarea de redacción.
2. **README de Evaluacion desactualizado.** `Tesis3/Evaluacion/README.md` describe diferencias de luminancia. El protocolo posterior, `codigo/methods/README.md` y los campos del código separan rendimiento y calidad, con métricas no disponibles como NaN y evaluación dedicada por ROI. Revisar la ruta específica antes de usar la descripción antigua. Corrección de ese README pendiente.
3. **Requisitos generales por verificar.** El README raíz menciona System Identification Toolbox para MEX; no se comprobó esa necesidad. No instalar nada basándose sólo en esa afirmación.
4. **Memoria insuficiente, antecedente local.** `Herramientas/Audio/README.md` documenta reducir espacialmente un clip para diagnóstico. La reducción es con pérdida y no certifica calidad científica; no se creó ninguna copia aquí.
5. **Entorno de esta sesión.** El helper del manual de Codex falló por resolución DNS; se consultó documentación oficial con la herramienta web. El alias `py.exe` no fue ejecutable en el sandbox; se localizó el Python incluido con Codex sin reinstalar dependencias.

## Estado Git que no debe deshacerse

Al inicio, la raíz estaba en `049d1ff` (2026-12-04, Presentaciones) y mostraba ` m Tesis3/Evaluacion` y ` m Tesis3/Filtros`. Ambos son gitlinks (modo 160000) y cada repositorio anidado mostraba 259 entradas de estado, con bajas bajo la estructura antigua `Tesis2/` y nuevas carpetas `codigo/`/`documentacion/`. Es trabajo preexistente; no inferir pérdida de datos ni restaurar archivos automáticamente. No había AGENTS.md, Codex, .agents o .codex en la raíz inspeccionada.

## Punto exacto desde el que continuar

**Metodología al 28 de diciembre.** Conservar separados los tres conjuntos de evidencia del capítulo 4. Para E4 falta comprobar en modo normal la recepción completa de una sesión CCR5 y realizar el piloto. Para E5 falta estimar la variabilidad mediante repeticiones y medir latencia por cuadro. Antes de retomar los ensayos de cámara, consultar la [cobertura y los incidentes](PENDIENTES.md) y volver a comprobar los archivos. La encuesta anterior de 90 respuestas queda como antecedente.

**Revisión de depuración del 14 de diciembre de 2026.** El [informe por rutas](../Reportes/Revision_depuracion.md) clasifica 1.279 archivos de bajo riesgo (37,06 MiB) y 220 condicionales (37,93 MiB). Se cotejaron Git, dependencias de MATLAB, fuentes LaTeX, índices ZIP y hashes puntuales. No se borró ni movió nada. No se ejecutaron ensayos ni compilaciones porque la revisión fue estática. Si se solicita limpiar, confirmar el grupo autorizado y volver a comprobar las rutas y cambios antes de proceder. Conservar las dependencias de figuras en `tmp/`, la evidencia histórica y los 280 archivos sin seguimiento de `AlgorritmoVM/`.

Los videos están organizados en [Data](../Data/README.md). Para abrir uno citado por una ruta antigua, consultar [inventario_videos.csv](../Data/inventario_videos.csv) y usar el campo actual; para los paneles de la presentación, `Data/Tesis/Desarrollo/comparacion_*.mp4`. La tarea de traslado está terminada. El trabajo de procedencia pendiente es D7; no hace falta regenerar videos ni repetir la migración. Los puntos científicos y de fabricación siguientes siguen pendientes dentro de sus encargos respectivos.

La sección 4.7.4 de Metodología documenta el Guided Filter 2D de `AlgorritmoVM` en EVM, PVM y Riesz. Las ecuaciones (4.3)–(4.6) expresan para cada familia el incremento de luminancia, su filtrado espacial y la recomposición. Se cotejaron los tres puntos de aplicación y el tratamiento de la crominancia con MATLAB. Se recompiló el PDF con XeLaTeX y BibTeX, se verificaron las referencias al marco y a He, Sun y Tang, y se revisaron las páginas 101–103. La comparación con el complemento activado y desactivado es un protocolo pendiente de medición.

Se verificó también el guardado desde las pestañas EVM (Butterworth) y Riesz en una carpeta temporal. Tras procesar con radio 5 y ε = 0,025 se desmarcó la casilla y se pulsó Guardar. En ambos casos se comprobó la ausencia de resultados permanentes antes de guardar, la lectura de los 12 cuadros del AVI con banda de etiqueta, el identificador del filtro en el nombre y los parámetros de la ejecución en el JSON y el CSV.

En la carpeta de depuración `AlgorritmoVM`, EVM (Ideal, Butterworth e IIR) y Riesz admiten el Guided Filter 2D opcional sobre el incremento de luminancia. La casilla de cada pestaña inicia desactivada y permite ajustar radio y ε. En MATLAB R2024a, `testFiltrosInterfaz` comprobó los controles y `testGuidedEvmRiesz` comprobó las cuatro rutas con 12 cuadros de 64 × 64 a 24 fps. Las salidas decodificadas de la llamada base y con radio cero coincidieron píxel por píxel. La activación, el cambio de radio y el cambio de ε produjeron diferencias en cada ruta. La eficacia para medir vibraciones sigue pendiente de evaluación experimental.

La interfaz de `AlgorritmoVM` presenta el filtrado en cada pestaña. EVM ofrece tres filtros temporales y PVM permite elegir entre la ruta original y cinco complementos o variantes. Riesz expone el σ del suavizado espacial y usa ese valor al procesar, etiquetar y registrar el resultado. En MATLAB R2024a, `testFiltrosInterfaz` comprobó la selección, los controles específicos y la distribución a 760 y 1200 píxeles de ancho. Fue una prueba de interfaz sin procesamiento de videos.

En `AlgorritmoVM/`, `interfaz_y_evaluacion/` reúne las interfaces MATLAB, el análisis de videos y el registro de rendimiento. `utilidades_vidmag/Util/` conserva las cuatro utilidades originales de vidmag como referencia. Los lanzadores de la raíz ya usan los nombres nuevos.

Para depuración independiente, EVM y PVM tienen ahora cada una su copia de matlabPyrTools (88 funciones) y su directorio Util. Riesz utiliza sus funciones privadas. En MATLAB R2024a se procesó y leyó un video con cada familia aislada (EVM Butterworth, PVM con Guided Filter y Riesz) y se comprobó el cambio de ruta de la biblioteca al alternar familias en la configuración de la interfaz.

La raíz de depuración `AlgorritmoVM/` organiza ahora las familias en `EVM/`, `PVM/` y `Riesz/`. La biblioteca compartida de pirámides se trasladó a `EVM/matlabPyrTools/` (88 archivos .m); las utilidades de video están en `compartido/Util/`. Para continuar, abrir la familia correspondiente y ejecutar `iniciar_vm` desde la raíz. Se conservaron los 175 archivos MATLAB y se actualizaron la configuración de rutas, la guía y las entradas de pruebas. En R2024a se comprobaron las rutas de ocho funciones y las ocho variantes de la prueba breve de procesamiento. Esta comprobación cubrió la reorganización; la evaluación experimental continúa pendiente.

Para depurar el código vigente, abrir [AlgorritmoVM](../AlgorritmoVM/README.md) en MATLAB y ejecutar `iniciar_vm`. La GUI combina los filtros de Tesis3 con el evaluador y el rendimiento v2. Se incluyeron únicamente fuentes de trabajo y atribuciones. En R2024a se abrieron ambas interfaces desde el path de fábrica, se comprobó la resolución local de las funciones principales y se completó `probar_vm`, incluidos GF2D, GDGIF, las otras ocho rutas de procesamiento, la etiqueta, el JSON y la exportación de siete gráficas. Las salidas de prueba fueron temporales. El trabajo de depuración prosigue en esta raíz.

**Antecedente sustituido por CCR5.** La primera propuesta presencial consideraba 24 observadores y 90 respuestas por persona. Se verificaron en MATLAB R2024a el guardado desde Riesz, la consistencia CSV/JSON/Excel, los límites de clasificación, las estadísticas con valores ausentes y la gráfica de rendimiento. Fue una comprobación funcional en destino temporal. Se cerró D2.

2026-12-10. Se incorporó el Guided Filter a Metodología, sección 4.7.4, pp. 101–102 y ecuaciones (4.3)–(4.6), con las dos fuentes de He, Sun y Tang en BibTeX. Se cotejó con la notación del marco y con el filtrado del incremento en MATLAB. PDF principal y auxiliares actualizados tras compilar y revisar las páginas y referencias. D5 resuelto. El siguiente paso científico específico es E3, sujeto a protocolo. No se ejecutaron ensayos.

El 2026-12-10 se integró el Guided Filter escalar de He, Sun y Tang en Filtros → Phase-Based. Los dos PDF locales describen el mismo operador. La guía es la luminancia del cuadro y se filtra el incremento reconstruido. La ficha y las referencias están en [métodos](../Tesis3/Filtros/codigo/methods/README.md). MATLAB R2024a verificó el cálculo frente a regresiones locales explícitas (radios 0, 1, 2 y 10), la selección del método en la GUI y la generación y lectura de 12 cuadros de una entrada existente. La eficacia experimental sigue pendiente en E3. Para retomar este cambio, abrir la variante Filtros y seleccionar Phase-Based + Guided Filter.

El encargo de estructura actualizó [planos y SCAD](../Reportes/diseno_estructura_real/README.md) a conduit PVC Pacífico ¾ y EMT Kubiec ¾, con canal circular inicial Ø23.6 y pasos de piso Ø26. Los palos de escoba requieren canal circular según medida. Las mordazas aún no tienen agujeros según el usuario: medir muestras y comprobar un primer alojamiento antes del juego completo. Confirmar variante y masa del EMT; el peso 0.51 kg del anuncio queda sin validar. La base mantiene ocho ranuras 8 × 6, rebajes Ø22 × 15 y M5 × 65; los pisos M5 × 60. Exportación STL, cámara/FPS y respuesta estructural siguen pendientes. La captura inicial conserva procedencia pendiente; sigue D6. **No hay un experimento autorizado en curso ni un siguiente comando de simulación que deba ejecutarse**.

Si sólo se solicita «continuar», recuperar el cierre documental pendiente y las prioridades registradas, sin regenerar ensayos. La prioridad documental de contenido sigue siendo corregir los resultados/conclusiones ajenos usando únicamente evidencia existente; requiere que ése sea el alcance de la siguiente tarea. Para retomar mediciones, elegir antes la versión, entradas, protocolo, destino y controles.
