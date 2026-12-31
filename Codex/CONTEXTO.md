# Contexto científico y alcance

## Objetivos confirmados en el documento de tesis

Fuente: [Generalidades](../TT_Overleaft/sections/01_Capitulo1_Generalidades.tex), sección Objetivos. Se busca diseñar e implementar en MATLAB un sistema para comparar magnificación euleriana, basada en fase y mediante pirámides de Riesz, e identificar ventajas y limitaciones al detectar movimientos y vibraciones sutiles en condiciones controladas.

Objetivos específicos, sintetizados de esa fuente:

1. Analizar fundamentos, parámetros y condiciones de aplicación de los tres enfoques.
2. Integrar adquisición, preprocesamiento, descomposición, amplificación y reconstrucción en una arquitectura MATLAB.
3. Establecer escenarios controlados con cámara de alta velocidad y un conjunto de datos potencialmente compartible con fines académicos.
4. Caracterizar calidad y costo computacional con secuencias sintéticas y reales, y evaluar la factibilidad offline, cuasi-tiempo real y tiempo real.

El problema es comparar magnificación efectiva, artefactos y costo bajo condiciones trazables. La justificación del documento vincula esa comparación con inspección sin contacto y reproducibilidad académica. Son objetivos de investigación, no afirmaciones de que todas las etapas estén terminadas.

## Alcance y metodología documentados

La comparación principal es **EVM/PVM/Riesz**, sin redes neuronales ni nuevos entrenamientos. GDGIF, BVMF, Jerk-Aware y Handheld existen como complementos en Tesis3; su presencia no amplía automáticamente el alcance de la tesis ni demuestra una reproducción exacta de los artículos.

La [metodología experimental](../TT_Overleaft/sections/Metodologia/borrador_metodologia.tex) separa la verificación sintética de la evaluación real. [Resultados](../TT_Overleaft/sections/Desarrollo/borrador_desarrollo.tex) utiliza cuatro estímulos locales de AlgorritmoVM preparados para comparación por pares. O01 y O02 miden la posición del centro en píxeles a 2 Hz. O05 y O06 miden los canales R y B en niveles RGB8 a 1,2 Hz. Las ganancias de los MP4 de 300 cuadros y las del control de dos ciclos se informan por separado.

La evaluación objetiva utiliza una ROI común, señal con signo o intensidad, frecuencia de captura, banda y ventana temporal declaradas. Distingue original, salida procesada y referencia ideal opcional; mide amplitud, frecuencia, fase, ganancia, residuos y calidad cuando existe referencia válida. La banda de etiqueta se excluye mediante el JSON asociado al AVI.

La [metodología subjetiva](../TT_Overleaft/sections/03_Capitulo3_Metodologia.tex) utiliza un solo método CCR adaptado, con cinco categorías y reproducción simultánea en los bloques de movimiento y color, según el [cuestionario publicado](https://sebas03ch.github.io/Encuesta-magnificacion/Evaluacion_tesis/) de la revisión `bf35ca39`. Se compararon 24 versiones de ocho escenas. El usuario aportó [resultados agregados](../TT_Overleaft/sections/Resultados/evaluacion_subjetiva.tex) de 25 sesiones supervisadas, 3000 respuestas y 600 valoraciones de preferencia general. Se comprobaron los recuentos y las pruebas de signos con corrección de Holm. Para reproducir los intervalos se requieren datos por participante. La [campaña de rendimiento](../Data/Mediciones3/AlgorritmoVM/Verificacion_metodologia.md) corresponde a las mismas escenas, con una ejecución por método y video.

## Estructura visual de referencia indicada por el usuario — 2026-12-08

- **Confirmado por solicitud y captura:** conservar como referencia un montaje metálico con tres niveles horizontales visibles, elementos verticales delgados, uniones rojas/anaranjadas, pequeños bloques negros y cableado lateral. El usuario puede referirse a él posteriormente como «la estructura de referencia». Su composición, dimensiones, apoyos y modelos de sensores no se determinaron a partir de la imagen.
- Imagen original adjunta en la ruta temporal local `%LOCALAPPDATA%/Temp/codex-clipboard-6e52cc0f-73ae-4a75-9ad5-1c0952900176.png`. Se conserva esta descripción y se referencia el original sin copiarlo.
- **Uso autorizado:** referencia visual para futuras conversaciones sobre la estructura o montaje experimental de magnificación. No constituye una selección definitiva del banco de pruebas ni un protocolo aprobado para comparar EVM/PVM/Riesz.
- **Procedencia pendiente:** no se confirmó el paper ni el video exactos. Se revisaron la imagen del montaje de Yang et al. (2017) en la [página del autor](https://yongchao-yang.github.io/publications/) y la figura 9, página 7, del original local [Phase-Based Video Motion Processing](../Referencias/01_Algoritmos_base/2013_Wadhwa_PVM.pdf), Wadhwa et al. (2013), clave existente `wadhwa2013phase`. Son antecedentes relacionados; las imágenes consultadas no permiten atribuirles esta captura. La [página oficial de Wadhwa et al.](https://people.csail.mit.edu/nwadhwa/phase-video/) menciona un experimento controlado con estructura metálica, pero eso por sí solo no identifica el montaje adjunto.
- Para usar parámetros publicados o citar la procedencia de esta imagen, confirmar primero una coincidencia visual con la secuencia o figura original. No inferir frecuencia, amplitud, FPS ni factor de magnificación de los controles del reproductor de la captura.

## Propuesta de estructura para pruebas reales — 2026-12-08

- **Confirmado por el usuario:** comenzará desde cero y excluirá sensores adicionales. Sustituye los tubos de agua de ½ del boceto por conduit pesado PVC Pacífico ¾ × 3 m y conduit EMT metálico Kubiec ¾ × 3 m; dispone de palos de escoba para madera. Las mordazas aún no tienen agujeros. No consta medición de tubos/palos ni compra confirmada de los tubos.
- **Propuesto para el primer prototipo, pendiente de fabricación y ajuste a muestras:** [ficha de diseño](../Reportes/diseno_estructura_real/README.md), [esquema general](../Reportes/diseno_estructura_real/esquema.png) y [detalle de uniones](../Reportes/diseno_estructura_real/uniones_mordazas.md). Pisos MDF laminados 300 × 200 × aproximadamente 15, cinco capas de 3; mordazas PETG nominales 70 × 70 × 30, en dos mitades. Canal circular de referencia Ø23.6 para los conduit, pendiente de muestras; palos de escoba con canal circular propio según diámetro medido. Ejes a 50 de bordes, pasos Ø26, dos M6 × 90 de apriete y dos M5 de montaje por cuerpo: ×60 en pisos y ×65 en base. Base 450 × 350 × 36 de carpintería, columnas de 1050 y 300 de luz libre; caras superiores a 330, 660 y 990. Dibujos y SCAD actualizados el 2026-12-16; el canal rectangular del listón anterior queda sólo como alternativa histórica.
- Referencias de las líneas consultadas: ficha Pacífico PVC pesado ¾ indica 23.37 × 1.25 mm y anexo Fuji/Kubiec EMT ¾ da exterior 23.42 ±0.13 y masa mínima 0.647 kg/m. Confirmar correspondencia de las unidades de Kywi (SKU 830755 blanco y 302112 nacional) con esas líneas; el anuncio de metal de 3 m declara 0.51 kg y requiere aclaración/pesaje. No usar dimensiones redondeadas del empaque como cotas de mecanizado. Las referencias antiguas de agua de ½ no describen estos productos. Frecuencias y cámara continúan pendientes de caracterización.
- La comparación principal procesa cada mismo video con EVM/PVM/Riesz; los materiales generan tres escenarios, con secciones y respuestas diferentes. La propuesta conserva plataformas y marcas para reducir cambios simultáneos; no es una caracterización aislada de las propiedades de cada material.
- Cámara como único sistema de adquisición, con marcas de contraste, referencia óptica fija y control de reposo. Ganancia/frecuencia se estiman respecto al original; la exactitud física absoluta y la calidad frente a una salida ideal real no quedan verificadas sin referencia adicional. El seguimiento óptico comparte la cámara, aunque use una ruta distinta del magnificador.
- **Restricción de fabricación confirmada el 2026-12-09:** el taller sólo corta MDF de 3 mm con láser. Se propone en el detalle un piso laminado de cinco capas completas pegadas, aproximadamente 15 mm nominales, conservando patrón de pasos y ranuras; no es una decisión definitiva ni una equivalencia mecánica demostrada con MDF monolítico. Espesor, masa final y procedimiento de pegado/curado deben mantenerse constantes entre montajes de columnas. Una sola capa de 3 mm requiere revisar la flexibilidad del piso.
- **Referencia publicada verificada el 2026-12-09:** Dragonetti et al. (2025), DOI [10.3390/data10040045](https://doi.org/10.3390/data10040045), sección 3, p. 4 y figura 1 del [PDF original](../Referencias/05_Vibraciones_y_estructuras/2025_Dragonetti_CAMELOT_Analisis_modal.pdf#page=4): cuatro columnas de aluminio EN AW 6060 de sección 20 × 3 mm, tres pisos del mismo aluminio de 400 × 400 × 5 mm, separación de 300 mm, escuadras de acero con alas de 20 mm y espesor de 2 mm y base de acero de 500 × 500 × 5 mm. Los 3 mm son de las columnas; no justifican MDF de 3 mm ni exigen el laminado propio de 15 mm. Contraste registrado en el detalle de uniones. La procedencia de la captura inicial sigue pendiente.
- **Planos acotados del 2026-12-10:** PDF A3 de dos páginas, SVG de piso 300 × 200 en mm y SCAD paramétrico disponibles desde la ficha. Base corregida a ocho ranuras 8 × 6, rebajes inferiores Ø22 × 15 y M5 × 65; cuerpos de dos mitades de 34.5 × 70 × 30 con separación inicial de 1. Canales interiores aún sujetos a muestras y cupón. Se revisó geometría nominal; no se exportó/verificó STL ni se fabricaron o ensayaron piezas.
- Continuación: medir los dos conduit y los palos de escoba; comprobar una primera mordaza/cupón y el paso Ø26 para madera antes del juego completo. Confirmar masa/variante del EMT y concretar cámara/FPS. El protocolo de 24 grabaciones y ganancia observada objetivo 5 de la ficha sigue propuesto; no se inició adquisición, procesamiento ni simulación de la estructura.

## Dos conjuntos de evidencia que deben distinguirse

| Conjunto | Procedencia | Interpretación permitida |
| --- | --- | --- |
| Caracterización histórica | `Desarrollo`, funciones archivadas de `Tesis2` | Tres entradas sintéticas; alpha=15, fs=30 Hz, banda indicada 1–3 Hz; siete variantes y tres controles por entrada |
| Verificación Tesis3 | `Tesis3/documentacion/VALIDACION.md`, versión `2026.11-classical` | Consistencia numérica, interfaces, rutas de procesamiento y exportación; requiere calibración/ensayos para concluir eficacia |

En el histórico, los filtros no tienen respuestas equivalentes por compartir cortes nominales. EVM alpha=0 no es reconstrucción pura; no trasladar esa particularidad al EVM corregido de Tesis3. La ganancia nominal alpha tampoco equivale a ganancia observada.

La amplitud del círculo representa intensidad; las de barra/rectángulo representan desplazamiento equivalente estimado. No comparar sus unidades como si fueran iguales. Los FPS medios no certifican latencia ni tiempo real; sin calibración espacial válida se informa desplazamiento en píxeles. `NaN` es no disponible; `Inf` puede representar error exactamente nulo respecto a una referencia.

## Fuentes que permiten recuperar antecedentes

- [README general](../README.md): descripción global, parcialmente anterior a Tesis3.
- [Desarrollo/LEEME](../Desarrollo/LEEME.txt), [métricas](../Desarrollo/datos/metricas.csv) y [validación archivada](../Desarrollo/datos/validacion_final.json): protocolo y registros históricos.
- [Tesis3/README](../Tesis3/README.md), [evaluación y filtros](../Tesis3/documentacion/EVALUACION_Y_FILTROS.md), [validación](../Tesis3/documentacion/VALIDACION.md): implementación posterior y límites.
- [Revisión bibliográfica](../Reportes/Revision_Bibliografia.md), [estado del arte](../Reportes/Revision_EstadoDelArte.md) y [Bibliografia.bib](../TT_Overleaft/Bibliografia.bib): decisiones de integración de fuentes.
- [Presentación de avance](../presentaciones/README.md): corte declarado del 2026-12-02, con adquisición real y evaluación subjetiva todavía pendientes.

**Inferencia de trabajo:** Tesis3 es la línea de desarrollo más reciente; Desarrollo/Tesis2 conserva la evidencia histórica. Elegir la línea según la tarea, sin declarar una de ellas reemplazada por la otra. El encargo actual aborda el diseño preliminar de la estructura para pruebas reales, descrito arriba; su adquisición y evaluación siguen pendientes.
