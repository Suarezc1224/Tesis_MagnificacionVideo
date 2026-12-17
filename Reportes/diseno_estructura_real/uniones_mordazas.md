# Pisos y mordazas para conduit PVC, EMT metálico y madera

Detalle de prototipo actualizado el 2026-12-16. El usuario identificó conduit pesado PVC Pacífico ¾ × 3 m y EMT metálico Kubiec ¾ × 3 m; dispone de palos de escoba para madera y señala que las mordazas aún no tienen agujeros. Las cotas se actualizan como referencias de prototipo, pendientes de medir las unidades; no consta compra confirmada de los tubos.

**Propuesta actual para concretar el primer prototipo:** tres pisos de MDF de 300 × 200 × aproximadamente 15 mm, cada uno con cinco láminas de 3 mm pegadas; mordazas impresas en PETG de 70 × 70 × 30 mm. Se conservan ejes, pasos, luces libres, columnas de 1050 mm y base de contrachapado de 450 × 350 × 36 mm. Las figuras se actualizan a esta propuesta, todavía sin validación mecánica. Se añaden planos acotados, un SVG nominal del piso y un modelo SCAD paramétrico; el canal requiere ajuste a muestras y no se ha exportado STL.

## Medida de los tubos antes de mecanizar

La [ficha de Tubos Pacífico para conduit rígido tipo II pesado](https://www.portaldisensa.com/imagens_cr/disensa/91011651_REVIEW.pdf) indica ¾ = 23.37 × 1.25 mm, longitud 3 m más campana de 18 mm y superficies lisas. La ficha describe color gris/crema; el usuario indica el [producto blanco de Kywi, SKU 830755](https://www.kywitiendaenlinea.com/tubo-conduit-pesada-3-4-x3m-blanco-pacifico/p). Contrastar identificación y medidas de la muestra antes de trasladar las cotas de línea a la unidad comercial.

El [anexo de línea Fuji de Kubiec](https://storage.googleapis.com/media-service-documents/soco/CP25_AA00192%20-%20EMT%20vto%2014.07.2030.pdf) da para EMT de ¾ exterior 23.42 ±0.13 mm y masa mínima 0.647 kg/m. La [unidad de Kywi SKU 302112](https://www.kywitiendaenlinea.com/tubo-conduit-emt-metal-3-4-x3m-nacional/p) se anuncia de 3 m y 0.51 kg; confirmar variante y pesar la unidad, ya que esa masa no coincide con la referencia de línea. Las dimensiones del empaque están redondeadas y no sirven para mecanizar. No se atribuye al lote una conformidad o capacidad estructural por consultar el anexo.

Para ambos conduit, usar **Ø23.6 como canal inicial de referencia**, sujeto a muestras y cupón. Medir el exterior en varias posiciones y dos direcciones; inicio orientativo: exterior medido + aproximadamente 0.2. Verificar margen de cierre y contacto sin aplastar el PVC. Los pasos Ø26 dejan holgura para exteriores próximos a 23.4. El diámetro de los palos de escoba debe medirse antes de confirmar su compatibilidad con esos pasos. Dos barras de 3 m por material permiten cortar cuatro columnas de 1050, dos por barra, tomando zonas lisas fuera de campanas o extremos deformados. Los datos anteriores NPS ½ y canal Ø21.5 corresponden al boceto previo.

## Cómo queda cada piso

![Planta y sección de un piso con mordazas](detalle_piso.png)

Usar tres pisos de MDF laminado de **300 × 200 × aproximadamente 15 mm**, con el procedimiento de pegado descrito abajo. Esta propuesta sustituye el contrachapado de 12 mm del boceto anterior. Los 15 mm son una elección inicial para concretar el prototipo, no un espesor calculado ni una comprobación de deformación y sujeción.

Tomar como origen la esquina frontal izquierda, con x hacia la derecha e y hacia el fondo. Marcar los ejes de las cuatro columnas:

| Columna | x en mm | y en mm |
| --- | ---: | ---: |
| Frontal izquierda | 50 | 50 |
| Frontal derecha | 250 | 50 |
| Posterior izquierda | 50 | 150 |
| Posterior derecha | 250 | 150 |

En cada eje hacer un **orificio de paso Ø26 mm**. Así queda holgura alrededor de los conduit de exterior de referencia próximo a 23.4. Este agujero permite atravesar el tablero y **no sujeta la columna**; la mordaza transmite el movimiento y sostiene el piso por fricción. La compatibilidad con los palos de escoba queda pendiente de medirlos; si requieren un paso mayor, revisar el patrón común antes de cortar los pisos.

Cada mordaza ocupa un cuadrado nominal de 70 × 70 mm, centrado en el orificio. Con los ejes a 50 mm del borde quedan 15 mm entre el bloque y los bordes exteriores del tablero; entre los bloques frontal y posterior quedan 30 mm.

Por cada columna, añadir **dos ranuras de montaje de 8 × 6 mm**, orientadas en x, centradas en (x−25, y) y (x+25, y). Reciben pernos M5 y permiten el pequeño desplazamiento de las mitades al cerrar la mordaza. Cada piso tendrá cuatro agujeros Ø26 y ocho ranuras, con cuatro mordazas y ocho pernos de fijación. Para hacer una ranura, pueden perforarse dos agujeros de Ø6 separados 2 mm entre centros y terminar el contorno; 8 mm es su longitud total.

## MDF y reparto de presión en los apoyos

El usuario consultó si los pisos pueden hacerse de MDF junto con las mordazas impresas. Se concretan como propuesta del primer prototipo, todavía sin comprobar físicamente. ARAUCO describe el MDF estándar como tablero homogéneo apto para mecanizado y acabado. [Referencia del fabricante](https://na.arauco.com/en/p/trupan-standard-mdf-trupand-standard).

Se propone comenzar con MDF laminado de **300 × 200 × aproximadamente 15 mm**, conservando los cuatro pasos Ø26, ejes a 50 mm de los bordes y ocho ranuras 8 × 6. Revisar que el primer piso permanezca plano y no presente flexión o aplastamiento apreciable en los apoyos.

Mantener pernos pasantes y tuercas: cabeza M5 con arandela, mordaza de 30 mm, piso MDF de aproximadamente 15 mm, apoyo metálico inferior y tuerca. Se proponen arandelas inferiores de aproximadamente Ø18–20 mm. Como alternativa puede usarse una contraplaca por mordaza, nominalmente de **70 × 70 × 2 mm**, con paso Ø26 y las dos ranuras M5; añadirla cambia masa y apilamiento y debe mantenerse igual en todos los montajes. No se ha calculado su capacidad. Proponer **M5 × 60 mm** y comprobar el apilamiento real, rosca útil y salida de la tuerca.

El tablero puede cortarse y perforarse en carpintería/CNC o con herramientas de madera, sujeto y con un respaldo al taladrar. Si se solicita corte láser, confirmar con el taller que su equipo y el tablero admiten el espesor elegido. Sellar cantos y perforaciones y mantener condiciones interiores secas; si se prevé humedad, seleccionar un grado adecuado según su ficha. Los grados MDF resistentes a humedad se especifican también para usos interiores. [ARAUCO MR](https://na.arauco.com/en/p/trupan-moisture-resistant-mdf-mr-trupan-moistureresistant).

Conservar el mismo tablero, espesor, acabado y herrajes en los tres montajes de columnas. Registrar la masa real de los pisos y sus accesorios. El esquema general y el detalle de piso representan ahora el laminado propuesto.

## Corte láser limitado a MDF de 3 mm

El usuario confirmó que el taller sólo corta MDF de 3 mm y preguntó por el efecto del espesor en los experimentos. Se propone, pendiente de comprobación y selección, fabricar cada piso con **cinco láminas completas de 300 × 200 × 3 mm pegadas cara a cara**, para unos 15 mm nominales más la contribución real del adhesivo. Para tres pisos se cortarían quince láminas, utilizando un mismo patrón repetido. La disponibilidad de corte a 3 mm no implica que el piso deba quedar de una sola capa.

Conservar los cuatro pasos Ø26 y las ocho ranuras 8 × 6 en cada lámina. Confirmar el espesor real, la calidad del canto y la compensación de corte del taller mediante una pieza de muestra antes de fijar el archivo de fabricación. MDF es un material apto para corte láser; la calidad depende también del espesor, la composición y el equipo. [Trotec](https://www.troteclaser.com/en-ae/helpcenter/materials/material-usage-hints/wood-material-handling).

### Influencia del espesor en la comparación

Los pisos son parte de la estructura que vibra. Su espesor modifica la masa, la rigidez local y las condiciones de apoyo de las columnas; cambiarlo puede alterar frecuencias y formas de deformación. Una lámina de 3 mm puede flexionar localmente y añadir movimientos del piso a la respuesta que se pretendía observar en las columnas. Esto no invalida por sí mismo una comparación de magnificadores sobre el mismo video, pero cambia la interpretación mecánica del escenario.

Para una placa ideal homogénea de igual material y dimensiones en planta, la masa crece proporcionalmente al espesor y la rigidez de flexión crece con su cubo. La relación de placa es D = E h³ / [12(1−ν²)], con E módulo elástico, h espesor y ν coeficiente de Poisson. [MIT, Structural Mechanics, ecuación 4.60](https://ocw.mit.edu/courses/2-080j-structural-mechanics-fall-2013/32670f14cec210d98c5c7fe9dbf73eb6_MIT2_080JF13_Lecture4.pdf#page=13). Es una relación de flexión del piso; no implica que la rigidez lateral de toda la maqueta siga esa misma potencia.

Como ilustración de ese modelo ideal, una placa monolítica de 15 mm tendría cinco veces la masa y 125 veces la rigidez de flexión de una de 3 mm, si se mantienen E y ν y se ignoran perforaciones y adhesivo. No se atribuyen esas razones a los pisos reales ni se deduce de ellas un cambio específico de frecuencia: en el conjunto también participan columnas, mordazas, masas y uniones. El material de 3 mm y el de 15 mm tampoco tienen garantizadas las mismas propiedades.

Cinco láminas apiladas sin unión continua no equivalen a una placa de 15 mm. El pegado debe transferir esfuerzos entre capas para que colaboren al flexionar. La calidad del vínculo, la cantidad de adhesivo y su curado introducen variación de rigidez, masa y amortiguamiento. Por ello un laminado artesanal no se declara equivalente a un MDF monolítico sólo por sumar espesores.

### Armado propuesto y variables que se conservan

1. Cortar cinco láminas por piso, tomadas preferentemente del mismo tablero o lote, y comprobar su planitud y dimensiones.
2. Aplicar adhesivo adecuado para madera/MDF, como PVAc según su ficha, de manera uniforme en toda la cara; evitar uniones sólo por puntos. Los adhesivos habituales para madera y PVAc se utilizan con MDF, respetando las condiciones de aplicación del producto. [European Panel Federation](https://mdf-info.eu/using-mdf/fixing/adhesives).
3. Alinear las perforaciones mediante guías temporales protegidas del adhesivo y prensar el conjunto entre superficies planas. Respetar presión y tiempo de curado indicados por el fabricante.
4. Medir el espesor final, comprobar planitud, despejar pasos y ranuras, y registrar la masa del piso terminado con sus herrajes. Confirmar la longitud útil de los M5 × 60 en el apilamiento real.
5. Mantener cinco capas, el mismo adhesivo, preparación, curado, acabado y herrajes para los pisos utilizados con PVC, galvanizado y madera. Si se comparan también espesores, tratarlos como condiciones experimentales adicionales.

Para los algoritmos, cada grabación debe seguir siendo exactamente la misma entrada de EVM/PVM/Riesz y la comparación de calidad debe conservar la calibración de ganancia observada. Se propone revisar primero un piso laminado y una unión, antes de encargar los tres pisos completos. No se han construido, modelado numéricamente ni ensayado estos laminados; no hay una frecuencia o capacidad de carga verificada.

## Contraste con el montaje de Dragonetti et al. (2025)

Verificado el 2026-12-09 en la sección 3, página 4 y figura 1 del [PDF original](<../../Referencias/Para revisar/A Benchmark Dataset for the Validation of Phase-Based Motion Magnification-Based Experimental Modal Analysis.pdf#page=4>), y contrastado con la [publicación del editor, DOI 10.3390/data10040045](https://doi.org/10.3390/data10040045). Autores: Pierpaolo Dragonetti, Marco Civera, Gaetano Miraglia y Rosario Ceravolo. El artículo es *A Benchmark Dataset for the Validation of Phase-Based Motion Magnification-Based Experimental Modal Analysis*, Data 2025, 10(4), 45.

| Elemento del artículo | Material y dimensiones publicados |
| --- | --- |
| Cuatro columnas | Pletinas de aluminio EN AW 6060, sección rectangular de 20 × 3 mm |
| Tres pisos | Placas cuadradas de aluminio EN AW 6060, 400 × 400 × 5 mm |
| Separación entre pisos | 300 mm |
| Uniones | Escuadras de acero de alas iguales de 20 mm y espesor de 2 mm, atornilladas |
| Base | Placa de acero de 500 × 500 × 5 mm, sobre cuatro apoyos |

La figura 1(b) muestra la unión columna–piso superior y la 1(c), la unión a la base. El diámetro y la longitud de los pernos no se especifican en ese párrafo; no atribuirle la tornillería M5/M6 ni las mordazas partidas de nuestra propuesta. El artículo estudia seis configuraciones de arriostramiento sobre el marco de tres niveles; sus medidas son una referencia publicada, no resultados de nuestro montaje.

Los **3 mm corresponden a las columnas de aluminio, no al espesor de los pisos ni a MDF**. Esta referencia no establece la adecuación de una sola lámina de MDF de 3 mm para nuestra geometría. Tampoco determina que debamos usar 15 mm: las cinco capas pegadas descritas arriba son una propuesta propia pendiente de selección y comprobación, no una exigencia de la magnificación ni una reproducción del artículo. Cambiar pletinas por tubería galvanizada de ½, o aluminio por MDF, modifica sección, masa, rigidez y uniones; no trasladar automáticamente sus frecuencias o validación al diseño adaptado. No se ha confirmado que este artículo sea la procedencia de la captura inicial del usuario.

## Mordaza partida para los dos tubos

![Cotas de mordaza circular para conduit y palos de escoba](detalle_mordaza.png)

| Elemento | Dimensión o disposición propuesta |
| --- | --- |
| Cuerpo ensamblado | Dos mitades impresas en PETG, envolvente nominal de 70 × 70 × 30 mm; alternativa artesanal en madera dura |
| Canal vertical | Referencia provisional Ø23.6 para ambos conduit; ajustar a muestras, con inicio orientativo de exterior medido + aproximadamente 0.2 |
| Plano de separación | Plano vertical x=0 que pasa por el eje del canal; las mitades se acercan en x |
| Taladros horizontales de apriete | Dos Ø6.5, paralelos a x, en y=−25 y y=+25, a z=15 mm desde el fondo del bloque |
| Pernos de apriete | Dos M6 × 90 mm, con arandelas y tuercas; atraviesan sólo el bloque |
| Taladros verticales de montaje | Dos Ø5.5, en (x,y)=(−25,0) y (+25,0), uno por mitad |
| Pernos cuerpo a piso | Dos M5 × 60 mm, con arandelas y tuercas autoblocantes; atraviesan cuerpo y MDF laminado |
| Ranura entre mitades | Prever 1 mm en posición inicial de montaje; debe quedar margen abierto al lograr la sujeción |

Las coordenadas de esta tabla son locales, respecto al centro del bloque. Los taladros M6 están desplazados en y y los M5 en x; sus trayectorias no se cruzan.

Fabricar primero una mordaza para ajustar el alojamiento a los dos tubos. Ø23.6 es una referencia inicial para el modelo, pendiente de comprobar físicamente. Para taladrado, medir muestras y acordar con el taller la herramienta y el margen de cierre; para impresión, usar un cupón del mismo proceso. Debe quedar separación entre caras al sujetar, sin deformar el PVC. No usar la medida del empaque ni la conversión directa de ¾ para elegir la broca.

### Alternativa artesanal: fabricación a partir de madera dura

1. Marcar los ejes del canal y los cuatro taladros de tornillería sobre el bloque entero.
2. Perforar el canal vertical y los dos taladros de montaje Ø5.5.
3. Perforar los dos pasos horizontales Ø6.5 con el bloque aún entero y guiado.
4. Aserrar por el plano x=0 atravesando el eje del canal. El ancho de corte crea la reserva para apretar. Con una hoja de 1.5 mm quedan dos mitades de unos **34.25 × 70 × 30 mm**, en lugar de dos piezas finales exactas de 35 mm.
5. Quitar rebabas y ajustar las superficies de apoyo sin redondear los bordes del canal. Presentar las mitades sobre el tubo y colocar los M6.

El ejemplo de corte permite recuperar aproximadamente la anchura original de 70 mm cuando la separación entre caras vuelve a ser 1.5 mm. Al cerrar sobre un tubo ligeramente menor que el canal, la anchura total disminuye algo; las ranuras del piso lo permiten.

En PVC, el contacto debe repartirse sobre los 30 mm de altura sin deformar apreciablemente el tubo. En galvanizado, sujetar una zona lisa, fuera de roscas y manguitos. Apretar alternadamente los dos M6 y comprobar que las mitades permanezcan paralelas. No se especifica un par universal: depende del material del cuerpo, la pared del tubo y el acabado de contacto, aún sin muestras.

El diseño utiliza contacto directo del alojamiento ajustado. Añadir goma, espuma o cinta cambiaría la deformación y el amortiguamiento de la unión y tendría que definirse como otra condición experimental. Las marcas testigo entre columna, mordaza y piso permiten detectar deslizamiento.

## Fabricación o compra de las mordazas

Los ejemplos comerciales Ø21.3 del apartado siguiente sólo ilustran la familia de abrazadera del boceto previo. No corresponden a los conduit actuales de aproximadamente Ø23.4; seleccionar según muestra y plano del fabricante.

La mordaza de 70 × 70 × 30 es un diseño propio para este montaje. La propuesta actual es imprimirla en PETG. Como alternativa puede fabricarse en carpintería o mecanizarse en aluminio, conservando las dos mitades y ajustando el alojamiento a muestras reales. Cambiar el material del cuerpo modifica la unión y debe registrarse.

Existen abrazaderas industriales partidas para tubo, como la serie DIN 3015 de STAUFF. El fabricante ofrece el modelo [321.3-PA-IS-M-W3](https://stauff.com/en/products/1110002082), de poliamida para Ø21.3 mm, con superficie perfilada, pretensión y uso declarado de fijación, no deslizamiento. Ese kit se anuncia sin accesorios de instalación. También existe [SPV-321.3-PP-IS-M-W4](https://stauff.com/en/products/1110021393), de polipropileno para Ø21.3 mm, con placa de montaje. Estos ejemplos verifican la existencia del producto; no se confirmó disponibilidad ni precio en Ecuador.

Una abrazadera comercial de esa familia no sustituye directamente el bloque dibujado. Revisar el plano, la orientación del tubo respecto a la placa, la longitud de agarre y la retención axial: puede requerir una escuadra rígida para montar una columna vertical sobre un piso horizontal y otro patrón de taladros. No reutilizar sin comprobar las cotas M5/M6 del diseño artesanal ni elegir un diámetro de 22 mm como equivalente automático a 21.3 mm.

Las abrazaderas isofónicas son otra familia comercial; por ejemplo, [Emmeti](https://emmeti.com/es/productos/calefaccion/gerpex-alpert-sistema-multicapa-de-distribuci-n-para-agua/tubo-gerpex/abrazadera-isofonica-en-acero-galvanizado) publica una de ½ para rango Ø21–23 mm. Su aislamiento modifica la unión; no adoptarlas como reemplazo equivalente de contacto rígido. Para la disposición propuesta, fabricar y ajustar primero una mordaza antes de encargar el juego completo.

## Impresión 3D propuesta

Se propone impresión FDM en PETG de dos mitades separadas, con envolvente ensamblada nominal de 70 × 70 × 30 mm y tornillería metálica M6/M5. Es la propuesta del primer prototipo, todavía sin verificación física ni compra confirmada. Prusa describe PETG para piezas mecánicas, soportes y abrazaderas. [Guía de PETG](https://help.prusa3d.com/article/petg_2059). La variante en madera dura descrita arriba permanece disponible si se opta por fabricación artesanal.

Como punto de partida de laminado con boquilla de 0.4 mm, proponer capa de 0.2 mm, 6–8 perímetros, relleno del 60–80 % y zonas macizas alrededor de los pernos. Son parámetros iniciales sujetos a la impresora y a comprobación, no una capacidad de carga calculada. La orientación inicial apoyaría cada mitad sobre la cara que tocará el piso, manteniendo el canal del tubo vertical; revisar los pasos horizontales M6 y terminarlos al diámetro necesario. La orientación, los perímetros y la geometría afectan la resistencia de una pieza FDM. [Guía de diseño](https://help.prusa3d.com/article/modeling-with-3d-printing-in-mind_164135), [perímetros](https://help.prusa3d.com/article/layers-and-perimeters_1748).

El modelo debe incorporar una separación entre caras de cierre, por ejemplo 1 mm en la posición inicial del conjunto, sin añadir ese milímetro al diámetro del canal. Ajustar el alojamiento usando un pequeño cupón impreso con el mismo material y configuración; el diámetro CAD puede requerir compensación para obtener la medida física deseada. Emplear pernos pasantes, tuercas y arandelas metálicas que repartan la presión, en lugar de confiar el apriete a roscas impresas.

Comprobar una primera mordaza con su muestra antes de multiplicar piezas, en particular conservación del apriete, deformación y deslizamiento con el tiempo. Las paredes y el relleno altos no eliminan la fluencia del polímero ni hacen equivalente la unión a un empotramiento rígido. Para comparar los tres materiales de columna, mantener constantes filamento, laminado, orientación, geometría exterior y procedimiento de apriete, variando el alojamiento según cada sección. Se ha generado un modelo SCAD paramétrico en esta tarea, sin exportación STL ni verificación con OpenSCAD. No se han impreso o ensayado piezas.

## Alojamiento para los palos de escoba

Se conserva el exterior 70 × 70 × 30 y la misma tornillería. Los palos de escoba indicados por el usuario tienen sección circular: medir cada palo, verificar la rectitud y definir su canal circular, con longitud de agarre de 30. No se supone que su diámetro coincida con el de los conduit. Comprobar además la holgura en los pasos Ø26; si los palos requieren otro diámetro, revisar el patrón común antes de cortar los pisos.

En el SCAD, `columna="madera"` exige definir `d_madera` según la muestra y cupón. Este parámetro parte de cero y detiene esa variante mientras no se introduzca una medida. El canal de listón de 4.2 × 15.2 del boceto previo queda sólo como alternativa histórica `madera_rectangular`.

Los dos conduit pueden compartir un juego circular si las muestras y el cierre son compatibles. Los palos de escoba pueden requerir otro juego, también circular. Si se usan canales distintos, conservar el exterior y las posiciones de montaje y registrar qué juego corresponde a cada material.

## Colocación de pisos y base

La mordaza se apoya **encima** del piso. El tubo continuo pasa por el canal y por el agujero Ø26 del tablero; el palo sigue esa trayectoria si cabe con holgura. Los dos M5 se introducen desde arriba del bloque y se cierran con arandela y tuerca bajo el tablero. El apriete M6 fija la columna al bloque; el M5 fija cada mitad al piso.

Para la geometría de 300 mm de luz libre y 30 mm de agarre, medir todas las alturas desde la cara superior de la base:

| Estación | Cara superior del tablero en mm | Zona de agarre en mm |
| --- | ---: | --- |
| Base | 0 | 0–30 |
| Piso 1 | 330 | 330–360 |
| Piso 2 | 660 | 660–690 |
| Piso 3 | 990 | 990–1020 |

Cada piso laminado de aproximadamente 15 mm queda inmediatamente por debajo de su cota superior. Hay 330 mm entre caras superiores de pisos y 300 mm entre extremos de mordazas. Las columnas de 1050 mm sobresalen 30 mm del último agarre. Con la base de 36 mm, la altura total es aproximadamente 1086 mm, sin accesorios.

En la base de 450 × 350 mm, centrar la proyección del piso dejando 75 mm por cada lado. Los ejes de columnas quedan en (125,125), (325,125), (125,225) y (325,225) mm. Hacer ocho ranuras pasantes de 8 × 6, orientadas en x, en los centros indicados en la tabla de fabricación siguiente. Permiten el cierre de las mitades como en los pisos. Las columnas terminan apoyadas sobre la base, sin atravesarla; los pasos Ø26 sólo se hacen en los tres pisos.

Para que la base apoye plana, hacer ocho rebajes cilíndricos inferiores **Ø22 mm de 15 mm de profundidad**, concéntricos con los centros nominales de las ranuras. Quedan 21 mm de material sobre el rebaje. Se actualizan los pernos de base a **M5 × 65 mm** y se elige arandela inferior Ø15 × 1.2 para que haya espacio de ajuste lateral y acceso a la tuerca. Con arandela superior de 1, mordaza de 30 y base de 36, el extremo de un perno de 65 queda nominalmente 2 mm por encima de la cara inferior; con tuerca de 5 y arandela inferior de 1.2, queda rosca suficiente. Verificar las medidas reales y que el perno no sobresalga por debajo. Esta corrección sustituye M5 × 60 y rebajes Ø18 del boceto previo; no constituye una comprobación de carga.

## Secuencia de armado del conjunto

1. Preparar un piso y una mordaza de muestra. Comprobar paso libre de columna, ajuste de canal y acceso a todos los pernos.
2. Montar las cuatro mordazas de base, alinear columnas y apretar M6 antes del bloqueo final de sus M5.
3. Deslizar el piso 1 por las cuatro columnas. Sostenerlo temporalmente a la cota 330 mm con separadores rígidos; los separadores se retiran al terminar el ajuste.
4. Colocar las cuatro mordazas encima, con M5 todavía flojos. Alinear el piso, cerrar alternadamente los M6 y después fijar los M5. Confirmar que el tablero no esté arqueado por el montaje.
5. Repetir a 660 y 990 mm. Retirar todos los separadores de montaje.
6. Revisar que no haya desplazamiento entre las marcas testigo al manipular suavemente el conjunto. La ausencia de deslizamiento visible no certifica un empotramiento perfecto ni la rigidez rotacional de las uniones.
7. Fijar la base a la mesa y colocar las marcas ópticas comunes. La cámara permanece en un trípode independiente.

## Planos acotados y archivos para el taller - 2026-12-10

Las dos láminas anteriores se amplían con todas las coordenadas y direcciones de taladro. [PDF A3 de dos páginas](output/pdf/planos_fabricacion.pdf), [SVG de una lámina de piso a escala 1:1](piso_laser_300x200.svg) y [modelo editable de mordaza](mordaza_parametrica.scad). El constructor es `planos_fabricacion.py`; `dibujar_uniones.py` conserva una entrada compatible. El SVG contiene únicamente el contorno, cuatro círculos y ocho ranuras: no incluye huellas ni textos para cortar. Importar en milímetros y comprobar 300 × 200 sin reescalado; el taller debe aplicar su compensación de corte tras una muestra. Cortar quince unidades para formar tres pisos de cinco capas.

Todas las coordenadas siguientes están en mm y señalan **centros**, no bordes. Origen del piso y de la base: esquina frontal izquierda; x a la derecha, y hacia el fondo.

| Estación del piso | Paso Ø26 (x,y) | Ranura M5 izquierda (x,y) | Ranura M5 derecha (x,y) |
| --- | --- | --- | --- |
| C1 | (50,50) | (25,50) | (75,50) |
| C2 | (250,50) | (225,50) | (275,50) |
| C3 | (50,150) | (25,150) | (75,150) |
| C4 | (250,150) | (225,150) | (275,150) |

| Estación de base | Eje de columna (x,y) | Ranura M5 izquierda (x,y) | Ranura M5 derecha (x,y) |
| --- | --- | --- | --- |
| B1 | (125,125) | (100,125) | (150,125) |
| B2 | (325,125) | (300,125) | (350,125) |
| B3 | (125,225) | (100,225) | (150,225) |
| B4 | (325,225) | (300,225) | (350,225) |

Todas las ranuras son oblongas de **8 × 6, R3**, con su eje largo en x: centros de los semicírculos separados 2 mm. Los ocho rebajes inferiores de la base son Ø22 × 15 y comparten centro nominal con esas ranuras. No son agujeros Ø22 pasantes.

Para la mordaza, el origen local está en el centro del canal sobre la cara inferior. El cuerpo ensamblado ocupa x=-35 a +35, y=-35 a +35 y z=0 a 30. En posición inicial hay 1 mm entre caras, x=-0.5 y +0.5; cada mitad tiene envolvente **34.5 × 70 × 30**. Los taladros M5 son Ø5.5, verticales, con centros (x,y)=(-25,0) y (+25,0). Los taladros M6 son Ø6.5, paralelos a x, en (y,z)=(-25,15) y (+25,15): entran por x=-35 y salen por x=+35. Quedan a 10 mm de los bordes laterales y 15 de las caras inferior/superior. Los M5 están a 10 de su borde exterior y 35 de los bordes delantero/trasero.

El canal circular del modelo usa **Ø23.6 como referencia provisional para los conduit indicados**. Antes del juego completo, medir ambos tubos y ajustar `d_canal` con un cupón del mismo material y proceso; inicio orientativo: exterior medido +0.2. Para palos de escoba, `columna="madera"` requiere introducir `d_madera`; el hueco es circular. Cambiar `pieza` a `izquierda` o `derecha` para exportar cada mitad en OpenSCAD; `pareja` las separa en la cama manteniendo z=0 abajo. No hay roscas ni tuercas impresas. Los diámetros de taladro del plano son medidas terminadas; comprobarlos o terminarlos con broca tras la impresión.

| Tornillería por montaje | Cantidad | Medida nominal seleccionada |
| --- | ---: | --- |
| Pernos M6 de apriete | 32 | M6 × 90, paso 1.0 |
| Pernos M5 de pisos | 24 | M5 × 60, paso 0.8 |
| Pernos M5 de base | 8 | M5 × 65, paso 0.8 |
| Arandelas M6, bajo cabeza y tuerca | 64 | Interior Ø6.4, exterior Ø12, espesor 1.6 |
| Arandelas M5 superiores | 32 | Interior Ø5.3, exterior Ø10, espesor 1 |
| Arandelas M5 inferiores de piso | 24 | Interior Ø5.5, exterior Ø20, espesor 1.5; confirmar pieza comercial |
| Arandelas M5 inferiores de base | 8 | Interior Ø5.3, exterior Ø15, espesor 1.2 |
| Tuercas M5 autoblocantes | 32 | Altura hasta 6; nominal 5 |
| Tuercas M6 autoblocantes | 32 | Altura hasta 6 |

Usar cabezas cilíndricas Allen y medir la longitud desde debajo de la cabeza. Las dimensiones de arandelas y alturas de tuerca seleccionan el apilamiento de este prototipo; comprobar los productos reales. La arandela M5 normal Ø5.3 × Ø10 × 1 se documenta en [Bossard](https://nederland.bossard.com/en-us/standard-fastening-elements/washers/washers-flat-without-chamfer/708900280050000), y existe [M5 × 65 de cabeza cilíndrica](https://www.accu.co.uk/metric-cap-head-screws/2856-SSC-M5-65-A2). Esto verifica la existencia de medidas, no disponibilidad local ni capacidad de la unión. No se fija un par universal de apriete.

Se comprobaron aritméticamente las posiciones y separación de taladros, los márgenes nominales de arandelas en rebajes y el apilamiento de pernos. Se revisaron ambas páginas renderizadas del PDF. Estas comprobaciones son geométricas: no son simulación estructural, ensayo de carga, validación FDM ni medición de frecuencias.

## Cantidades para un montaje reutilizable

| Pieza | Cantidad |
| --- | ---: |
| Pisos laminados 300 × 200 × aproximadamente 15 mm | 3, a partir de 15 láminas de 3 mm |
| Base 450 × 350 × 36 mm | 1 |
| Mordazas por configuración | 16, formadas por 32 mitades |
| M6 × 90 de apriete | 32, más arandelas y tuercas |
| M5 × 60 de los tres pisos | 24, más arandelas amplias y tuercas |
| M5 × 65 de la base con cajeados Ø22 × 15 | 8, más arandelas y tuercas |
| Columnas de 1050 mm | 4 por material |

La tornillería puede reutilizarse al cambiar de material. Se necesitan 16 mordazas por montaje; la posibilidad de reutilizar el mismo juego circular entre PVC y EMT depende de las muestras y el cierre. Los palos de escoba también requieren canal circular, con diámetro aún pendiente.

## Revisión de la configuración metálica actual

El producto considerado ahora es EMT Kubiec de ¾, en lugar de la tubería galvanizada de agua de ½ del boceto anterior. El cálculo antiguo de 5.33 kg para cuatro columnas correspondía a otra sección y no se aplica al producto actual. La tienda declara 0.51 kg por unidad de 3 m, mientras la referencia de línea Fuji aporta 0.647 kg/m como mínimo, equivalente a 1.941 kg en 3 m. Confirmar la variante comercial y pesar la unidad; ninguno de esos valores es una medición propia del producto del usuario.

Las cotas definen la disposición del prototipo, sin asegurar banda de vibración, capacidad de carga ni FPS suficientes. Concretar la cámara y caracterizar la respuesta antes del protocolo experimental. La flexibilidad debe proceder de una respuesta mecánica definida, sin deslizamiento dominante de las uniones. No se han ejecutado simulaciones, pruebas físicas ni mediciones en esta tarea.
