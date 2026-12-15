# Diseño preliminar de estructura para comparar EVM PVM y Riesz

Actualizado: 2026-12-10, America/Guayaquil.

Se propone un montaje de tres pisos con base, plataformas y marcas visuales reutilizables. Cuatro columnas intercambiables permiten ensayar PVC de agua de ½ pulgada, tubería galvanizada de ½ pulgada y madera sin incorporar acelerómetros ni sensores de desplazamiento. El usuario aún no ha comprado materiales. La cámara será el único sistema de adquisición. Las medidas siguientes son un punto de partida de construcción; la cámara disponible y el comportamiento del primer montaje determinarán los ajustes.

![Esquema del montaje con columnas intercambiables](esquema.png)

El [detalle de pisos y mordazas](uniones_mordazas.md) incluye cotas, perforaciones, tornillería, adaptación a madera y secuencia de armado. La propuesta actual usa pisos de MDF laminado, nominalmente de 15 mm, y mordazas impresas en PETG de 70 × 70 × 30 mm. Son elecciones propuestas para el primer prototipo, pendientes de ajuste a muestras y comprobación física.

**Restricción de fabricación confirmada:** el taller sólo corta MDF de 3 mm con láser. Se propone pegar cinco láminas completas por piso: quince piezas cortadas para los tres pisos. Los esquemas se actualizan a esa construcción. Los 15 mm son nominales y una elección propia; no proceden del artículo de Dragonetti et al., que emplea pisos de aluminio de 5 mm y columnas planas de 20 × 3 mm. La base gruesa se prepara por carpintería, fuera del corte láser de los pisos.

## Archivos acotados para fabricación

[PDF A3, dos láminas](output/pdf/planos_fabricacion.pdf), [piso para láser en SVG 1:1](piso_laser_300x200.svg) y [mordaza paramétrica SCAD](mordaza_parametrica.scad). Las imágenes de detalle incluyen coordenadas, taladros, ranuras, dirección de pernos y lista de tornillería. La base utiliza ahora ocho ranuras 8 × 6 y rebajes inferiores Ø22 × 15, con M5 × 65; los pisos conservan M5 × 60. El canal de la mordaza aún debe ajustarse a muestras reales; no se ha exportado o verificado un STL. Véase el detalle para corte, impresión, montaje y límites de las comprobaciones.

## Qué se compara

La comparación principal enfrenta EVM, PVM y Riesz procesando exactamente la misma grabación de cada montaje. Los materiales aportan escenarios físicos diferentes. Cambiar sus secciones, masas o uniones impide atribuir las diferencias de respuesta exclusivamente al material; aun conservando dimensiones exteriores, también cambian la masa y la rigidez. Registrar cada configuración permite estudiar el comportamiento de los algoritmos en esos escenarios sin convertir el ensayo en una caracterización mecánica de materiales.

Se recomienda cambiar las columnas y conservar los tres pisos laminados, las marcas y la base. Si se decide construir toda la maqueta en cada material, documentar también las diferencias de pisos y uniones y tratar cada maqueta como un sistema distinto.

## Geometría y piezas comunes

| Elemento | Cantidad | Medida inicial | Función |
| --- | ---: | --- | --- |
| Base rígida de contrachapado | 1 | 450 × 350 × 36 mm | Fijación a una mesa mediante dos prensas; puede fabricarse uniendo dos tableros nuevos de 18 mm |
| Pisos de MDF laminado | 3 | 300 × 200 × aproximadamente 15 mm | Cinco láminas de 3 mm pegadas por piso; medir el espesor final |
| Columnas continuas por montaje | 4 | Aproximadamente 1050 mm de longitud | Una en cada esquina; sujetas en base y en los tres pisos |
| Centros de columnas en cada piso | 4 | (50, 50), (250, 50), (50, 150), (250, 150) mm | Coordenadas desde la esquina frontal izquierda; separación entre ejes de 200 × 100 mm |
| Pasos de columna en cada piso | 4 | Ø26 mm | Holgura alrededor del tubo; no son elementos de apriete |
| Estaciones de sujeción | 16 | Mordazas PETG nominales de 70 × 70 × 30 mm, impresas en dos mitades | Una por columna en base y pisos 1, 2 y 3; dos M6 de apriete y dos M5 de montaje por cuerpo |
| Longitud de agarre de mordaza | 16 | 30 mm en dirección vertical | Referencia inicial para mantener condiciones de unión semejantes |
| Luz libre entre mordazas | 3 tramos por columna | 300 mm | Longitud que puede flexionar; se mide entre extremos de agarre |
| Marcas visuales | 6 | Dos por piso, de unos 20 × 20 mm sobre plaquitas ligeras frontales | Fijarlas al piso sin conectar niveles; bordes verticales para seguir movimiento horizontal |
| Referencia óptica fija | 1 | Regla o patrón de longitud conocida | Conversión de píxeles a distancia, situado en el plano frontal de las marcas |

Con mordazas de 30 mm y luces libres de 300 mm, los centros de agarre quedan aproximadamente a 15, 345, 675 y 1005 mm sobre la cara superior de la base. Las caras superiores de los pisos están a 330, 660 y 990 mm; las mordazas se apoyan encima. Hay 330 mm entre caras superiores de pisos y 300 mm de columna libre entre mordazas: son distancias diferentes. La altura total, incluyendo base de 36 mm y columnas de 1050 mm, será aproximadamente 1086 mm. El ajuste final del canal, el apriete y la capacidad de la unión requieren comprobar las muestras y el primer conjunto construido.

La base se fija a la mesa y la cámara se coloca en un trípode independiente. El movimiento de interés será lateral, dentro del plano de imagen. Las cuatro columnas y los pisos forman el marco; las diagonales entre pisos se omiten para conservar la flexibilidad lateral buscada.

## Columnas para los tres materiales

| Configuración | Sección inicial orientativa | Detalle que debe registrarse |
| --- | --- | --- |
| PVC de agua | Tubería nominal ½; referencia ASTM D1785 cédula 40: diámetro exterior aproximado 21.34 mm | Confirmar norma, diámetro y pared del producto local; en la mordaza manda la medida exterior, no la conversión ½=12.7 mm |
| Tubo metálico galvanizado | Tubería de acero nominal NPS ½; referencia cédula 40: diámetro exterior aproximado 21.3 mm | Confirmar norma, pared y acabado. Sustituye al aluminio delgado del primer boceto y requiere revisar masa, rigidez y cámara |
| Madera | Listón de aproximadamente 15 × 4 mm, recto y con fibra longitudinal | Especie, sección real, orientación y estado de la madera; colocar los 4 mm en la dirección del movimiento lateral |

Los materiales y secciones no son mecánicamente equivalentes ni garantizan una frecuencia determinada. Las dimensiones de catálogo y sus fuentes figuran en [el detalle de uniones](uniones_mordazas.md). Conviene comenzar por un conjunto de muestra antes de adquirir el juego completo; la madera permite ajustar fácilmente sección y longitud.

El galvanizado de ½ cambia considerablemente el montaje respecto al tubo de aluminio de 6–8 mm propuesto inicialmente. La banda deseada de 2–15 Hz del primer boceto no queda asegurada. Revisar longitud libre, sección, masa y frecuencia de captura antes de cerrar la adquisición de los tres juegos. Las frecuencias reales se estimarán en el piloto y no se asignarán por el nombre del material.

## Uniones y montaje

Cada estación utiliza una mordaza de PETG impresa en dos mitades, de exterior ensamblado nominal 70 × 70 × 30 mm. Dos M6 × 90 aprietan la columna y dos M5 × 60 fijan las mitades a las ranuras del piso, con arandelas amplias bajo el MDF y tuercas metálicas. El canal se ajusta al diámetro exterior medido del tubo, o a la sección rectangular del listón. Mantener la altura de agarre y la posición del eje. El [detalle de uniones](uniones_mordazas.md) especifica los taladros y la base con cajeados inferiores. Las longitudes de perno requieren comprobar el apilamiento real. La variante artesanal de madera dura permanece como alternativa.

Los alojamientos deben apoyar sin aplastar tubos ni marcar profundamente la madera. Registrar el apriete utilizado y comprobar marcas testigo entre columna y mordaza para detectar deslizamiento. La holgura o el deslizamiento introducirían una respuesta de la unión que debe distinguirse de la flexión de la columna.

El montaje seguirá este orden:

1. Cortar las quince láminas de MDF con un mismo patrón, pegar cinco por piso con adhesivo adecuado a toda la cara, alinear y prensar según su ficha. Medir espesor, masa y planitud tras el curado. Preparar la base por carpintería.
2. Fijar las cuatro columnas a la base y deslizar sucesivamente los pisos por los cuatro pasos Ø26. Sostenerlos temporalmente a sus cotas con separadores que se retirarán al finalizar.
3. Colocar las mordazas encima de los pisos, cerrar los M6 y después fijar los M5. Comprobar horizontalidad y luces libres; colocar marcas testigo de posición.
4. Sujetar la base a la mesa. Mantener cualquier masa añadida atornillada y registrar su posición y masa; introducirla sólo si el ajuste del montaje lo requiere.
5. Colocar dos marcas ópticas iguales en el frente de cada piso. Mantenerlas en los mismos lugares al cambiar columnas.

La lista común comprende la base, los tres pisos, 16 mordazas con alojamientos intercambiables, su tornillería, dos prensas de mesa, seis marcas de contraste y una referencia óptica fija. Se necesitan cuatro columnas por material, doce en total si se adquieren los tres juegos. No se incluyen sensores ni un excitador motorizado.

## Captura mediante cámara

La cámara observará frontalmente la cara de las marcas, con fondo mate, luz estable y espacio suficiente para ver los tres pisos y un punto estático independiente de la maqueta. Las marcas tendrán bordes verticales porque se medirá movimiento horizontal. Dos marcas por piso ayudan a detectar movimientos que no sean una traslación uniforme. El seguimiento óptico de marcas y la calibración espacial son procedimientos habituales de medición mediante video; su incertidumbre depende también de iluminación, óptica, seguimiento y movimiento de cámara. [Zona, 2021](https://www.mdpi.com/2412-3811/6/1/4).

La cámara debe ofrecer resolución suficiente para que cada marca ocupe varios píxeles y sus bordes estén definidos. La propuesta inicial de 120 o 240 FPS queda por revisar con el montaje galvanizado de ½, cuyo rango dinámico aún se desconoce. La elección final depende de las frecuencias presentes, incluso de componentes superiores que puedan aliasarse. Para una frecuencia máxima de interés de 15 Hz, 120 FPS aportan 8 imágenes por ciclo y 240 FPS aportan 16; esta cuenta no predice las frecuencias del galvanizado ni garantiza exactitud. La condición de Nyquist por sí sola no asegura una medición adecuada.

Bloquear enfoque, exposición, balance de blancos y zoom durante cada conjunto de grabaciones. Verificar el FPS de adquisición, cuadros perdidos o duplicados y cualquier cambio de escala temporal del modo de cámara lenta; los FPS de reproducción no sustituyen los de captura. Ajustar exposición con luz suficiente para que el movimiento no ensanche apreciablemente los bordes. Un obturador global facilita registrar movimientos rápidos; con rolling shutter hay diferencias temporales entre filas que pueden distorsionar la geometría o la fase aparente entre pisos. [Documentación de Basler](https://docs.baslerweb.com/electronic-shutter-types).

Una regla o patrón fijo en el plano de las marcas permitirá calcular una escala local. Por ejemplo, si 100 mm ocupan 200 píxeles, la escala es 0.5 mm/píxel y una amplitud de 0.2 píxeles equivale a 0.1 mm bajo esa calibración. Es un ejemplo aritmético, no la resolución ni la exactitud garantizada del sistema. Cuando la calibración no sea válida, informar píxeles.

## Excitación y grabaciones propuestas

Para el primer modo predominante, desplazar suavemente el centro del piso superior y liberarlo por completo. Un hilo y una guía de posición pueden ayudar a preparar el desplazamiento; durante el análisis el hilo debe quedar libre, sin ejercer fuerza ni cruzar las marcas. Este método no mide ni garantiza la fuerza aplicada. La comparación entre algoritmos seguirá siendo pareada porque los tres procesarán el mismo video.

El piloto comenzará con movimiento claramente observable para comprobar montaje, encuadre y seguimiento. Después se reducirá el desplazamiento hasta obtener amplitudes pequeñas pero medibles en el original. Un objetivo exploratorio de 0.1–0.5 píxeles permite buscar movimiento sutil; sólo se utilizará si supera el ruido de seguimiento medido en reposo. Si el original no permite medir la señal, no se presentará una ganancia cuantitativa como validada.

Por cada material se propone reservar:

- Una grabación de reposo con las mismas condiciones de cámara e iluminación.
- Dos grabaciones de calibración para elegir banda, amplitud utilizable y parámetros.
- Cinco grabaciones independientes de evaluación, cuyos parámetros quedarán fijados tras la calibración.

Son 24 grabaciones para tres materiales. Una duración inicial de 10–20 segundos por grabación puede incluir reposo y decaimiento; la ventana de análisis se fijará donde la oscilación sea medible y será idéntica para los tres algoritmos en cada video. Si el decaimiento deja muy pocos ciclos, será necesario revisar excitación, amplitud o método de estimación antes de cerrar el protocolo. Cinco repeticiones son una propuesta práctica inicial, no un cálculo de potencia estadística.

Una excitación sobre el primer piso puede explorarse después para obtener una mezcla diferente de respuestas. Las pruebas con variación de iluminación o textura son extensiones que deben registrarse como condiciones separadas, con sus controles de reposo. Estos registros de caracterización no cambian automáticamente el número de estímulos de la evaluación subjetiva ya documentada en la tesis.

## Comparación de EVM PVM y Riesz

Se propone utilizar la línea `2026.11-classical` de Tesis3, dejando los resultados históricos de Desarrollo/Tesis2 como antecedentes. Registrar versión efectiva, variante, escala espacial, tipo y orden de filtro, banda, FPS de captura y parámetros de reconstrucción. Los tres métodos compartirán entrada, resolución, región, intervalo válido y tratamiento previo; las respuestas temporales deben ser comparables, no sólo sus cortes nominales.

La banda se escogerá en el original o en los videos de calibración de cada montaje. Los materiales pueden requerir bandas distintas porque sus frecuencias serán diferentes; dentro de cada grabación la banda será común a los tres métodos. Se estudiará la consistencia de los resultados por montaje antes de agruparlos.

Como primer objetivo de calibración se propone una ganancia observada de 5. Ajustar el parámetro de cada método hasta aproximarse a esa ganancia y congelarlo antes de evaluar las grabaciones reservadas. Una alpha igual no asegura la misma amplificación. Si un método no alcanza la ganancia objetivo de manera utilizable, registrar esa limitación y la ganancia obtenida.

La ganancia se estima como amplitud de salida dividida por amplitud del original, usando la misma banda y un seguimiento de bordes o correlación de las marcas. Conviene que este seguimiento sea una ruta distinta de la fase interna del magnificador; aun así, comparte la cámara y no constituye una referencia física independiente. El control de reposo establece un umbral de detectabilidad antes de calcular cocientes.

| Medida | Qué puede informar este montaje sin sensores adicionales |
| --- | --- |
| Ganancia observada | Cambio de amplitud respecto al original, con incertidumbre del seguimiento y denominador medible |
| Frecuencia dominante | Estimación óptica y cambios entre original y salida; no error respecto a una frecuencia física certificada |
| Señal de cada piso | Desplazamiento con signo y relación entre marcas; no una identificación modal completa garantizada |
| Artefactos | Bordes dobles, halos, deformación, saturación y movimiento aparente en regiones estáticas |
| Ruido en reposo | Dispersión del seguimiento o energía aparente en el control estático, en la misma banda |
| Costo computacional | Tiempo y memoria bajo el mismo equipo, tamaño de entrada y criterio de medición |

No se dispone de una salida real ideal magnificada con la cual calcular error absoluto de reconstrucción. PSNR o SSIM frente al original describirían también el movimiento que se buscó amplificar; no deben emplearse por sí solos como prueba de calidad. Las conclusiones cuantitativas deberán conservar la dependencia de la referencia óptica y del nivel de ruido.

## Ajustes antes de fabricar el juego completo

Cerrar primero la cámara o teléfono que se utilizará y su modo de captura. Después confirmar disponibilidad y medidas reales de columnas, resolver las mordazas y comprobar con un primer montaje que haya movimiento lateral medible sin holgura dominante. Estos datos permitirán mantener o ajustar las luces libres antes de fabricar los tres juegos.

No se han calculado frecuencias mediante un modelo estructural ni se han ejecutado simulaciones o pruebas físicas en esta tarea. La procedencia exacta de la captura de referencia sigue pendiente; este diseño es una propuesta propia inspirada en su disposición de tres niveles.

## Fundamentos y procedencia

Las dimensiones y la lista de piezas anteriores pertenecen a esta propuesta. Los fundamentos algorítmicos se consultan en las fuentes ya presentes en la biblioteca de la tesis:

- Wu et al., 2012, clave `wu2012eulerian`: [Eulerian Video Magnification](https://people.csail.mit.edu/mrub/evm/).
- Wadhwa et al., 2013, clave `wadhwa2013phase`: [Phase Based Video Motion Processing](https://people.csail.mit.edu/nwadhwa/phase-video/).
- Wadhwa et al., 2014, clave `wadhwa2014riesz`: [Riesz Pyramids for Fast Phase Based Video Magnification](https://people.csail.mit.edu/nwadhwa/riesz-pyramid/).

Para recuperar los criterios locales de comparación: [metodología de videos reales](../../TT_Overleaft/sections/Metodologia/borrador_metodologia.tex) y [protocolo de evaluación](../../Tesis3/documentacion/EVALUACION_Y_FILTROS.md). Las fuentes de captura citadas arriba se mantienen como consulta en esta ficha; no se añadieron nuevas entradas a BibTeX ni se modificó el texto de la tesis.
