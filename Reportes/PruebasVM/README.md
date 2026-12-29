# Pruebas independientes de AlgorritmoVM

## Preprocesamiento de ruido ISO

Para consultar las grabaciones reales C0036 y C0042, abrir el [informe del piloto](JinReales/informe.html), los [cambios por pareja](JinReales/registro/pares.csv) y el [protocolo](JinReales/PROTOCOLO.md). El informe funciona sin conexión y permite desplegar las curvas. La carpeta no contiene videos. Los siguientes comandos corresponden a pruebas funcionales independientes.

Desde la raíz, [testVideoISO](Interfaz/testVideoISO.m) comprueba el aporte de los vecinos con una solución analítica para campos constantes, un corte y siete cuadros con un borde en movimiento. [testRabieISO](Interfaz/testRabieISO.m) contrasta el filtro fotográfico con ventanas explícitas y medianas ponderadas. [testDenoiseISO](Interfaz/testDenoiseISO.m) comprueba Wiener por canal, la ruta desactivada, los AVI, los perfiles y DOI, la limpieza tras éxito o fallo y los controles en las tres pestañas.

```matlab
addpath('Reportes/PruebasVM')
configurar_pruebas_vm()
testVideoISO()
testRabieISO()
testDenoiseISO()
testFiltrosInterfaz()
```

Para incluir la generación de vistas previas de movimiento y color con la adaptación de Jin y un control temporal de 12 cuadros, use `testDenoiseISO(true)` en lugar de `testDenoiseISO()`. Las pruebas funcionales dejan pendiente la evaluación de ruido y de conservación de señal en cámara.

## Recursos por etapa

Desde la raíz, con MATLAB R2024a y los archivos de la encuesta ya guardados, se pueden comprobar los registros sin magnificar los videos otra vez.

```matlab
addpath('Reportes/PruebasVM')
configurar_pruebas_vm()
destino = fullfile(pwd,'Data','Mediciones3','AlgorritmoVM');
testTiemposEtapas()
testGuardarEncuestaVM(destino)
testComparacionVM()
```

La primera prueba usa transiciones de control y comprueba que el archivo de 57 columnas queda intacto. La segunda llama a [testRecursosEtapas](Interfaz/testRecursosEtapas.m) para verificar los contadores de las 24 ejecuciones, las 240 filas por etapa, los identificadores y el tratamiento de etapas ausentes. También decodifica los AVI etiquetados y vuelve a leer los libros. La tercera comprueba el comparador de la entrega más reciente, incluidos los cambios de etapa y la apertura desde un CSV individual.

La [verificación por bloques RGB](GestionProcesamiento/ResultadosRGB.md) compara las rutas de movimiento, crominancia e intensidad con la salida anterior a la gestión de memoria. El módulo Y16 conserva sus propias pruebas.

La [comparación en CAMELOT y UBFC](ComparacionAutores/Reales/README.md) verifica la corrección de las frecuencias de corte de EVM y contrasta las dos implementaciones con Motion JPEG de calidad 95 en todos los casos.

La [comparación con los autores](ComparacionAutores/README.md) presenta el control de parámetros, compresión y señales conocidas. Las [gráficas interactivas](ComparacionAutores/Comparacion.html) permiten alternar entre la rejilla pura y la mixta.

## Filtros originales de EVM y PVM

Con MATLAB R2024a, ejecutar `configurar_pruebas_vm`, `testFiltrosInterfaz`, `testFiltrosComunes` y `testComparacionVM` desde esta carpeta. El nombre histórico de la segunda prueba de filtros se conserva para verificar la retirada del perfil común. Validar los controles, la independencia de bandas, el cuadro de complementos y el registro de los filtros por familia. Procesar en un directorio temporal el clip sintético de 48 cuadros a 24 fps descrito abajo con α = 6 y banda de 1,5 a 2,5 Hz o r1 = 0,4 y r2 = 0,05 para EVM IIR. Comprobar las tres variantes de movimiento de EVM y PVM, el lote de referencia en movimiento y color y el rechazo de perfiles retirados. No modificar videos ni resultados históricos.

### Comprobación funcional en MATLAB R2024a

La prueba `testFiltrosComunes` terminó con `LOTE_REFERENCIA_OK` y `FILTROS_REFERENCIA_OK`. Se mantuvieron 48 cuadros de 64 × 64 a 24 fps en las seis salidas de movimiento. Las variantes produjeron cuadros distintos dentro de cada familia. La ganancia a 2 Hz se midió como cociente de amplitudes de fase de la rejilla en los 24 cuadros finales, dentro de la región central de 40 × 40.

| Familia | Primer filtro | Diferencia de Butterworth | Diferencia de IIR |
|---|---|---|---|
| EVM, λ_c = 16 y croma = 0 | Ideal FFT, 2,108 | 1,304 | 1,646 |
| PVM, octava y σ = 2 | FIR Hamming, 7,015 | 2,573 | 2,423 |

Los coeficientes de EVM IIR se fijaron directamente. Estas ganancias corresponden al clip de prueba con componentes de 1, 2 y 8 Hz. No son una clasificación de calidad. Los dos lotes sin complementos registraron ideal, FIR Hamming y Butterworth pasabanda para EVM, PVM y Riesz en movimiento, e ideal para las tres familias en I/Q.

También pasaron `testFiltrosInterfaz`, `testComparacionVM` y `testComplementosColor`. Esta última utiliza clips RGB temporales de 96 cuadros a 24 fps para comprobar I/Q e Y a 2 Hz.

## Histórico · Verificación de la vuelta a Riesz de referencia

Verificar con `runRieszTests` en una carpeta temporal la reconstrucción, estabilidad, desplazamientos X/Y y conservación de cuadros. En la interfaz comprobar que el perfil y los cortes de EVM y PVM no alteran Riesz. Verificar en ambos modos que el comparador registre el filtro realmente aplicado por familia y que la API rechace variantes comunes de Riesz.

## Histórico · Protocolo de verificación de filtros comunes

## Protocolo de verificación de filtros comunes

Desde esta carpeta ejecute `configurar_pruebas_vm`, `testFiltrosInterfaz` y `testFiltrosComunes`. Se comprueban los selectores, la vuelta al perfil de referencia y la separación de complementos. Se contrastan señales constantes y sinusoidales conocidas con la respuesta prevista. Para las 24 combinaciones de EVM y PVM (dos familias, tres señales y cuatro filtros) se usa un clip RGB sintético temporal de 48 cuadros a 24 fps con una rejilla de período 10 píxeles y componentes temporales de 1, 2 y 8 Hz. Con α = 6 y banda 1,5–2,5 Hz, en los últimos 24 cuadros se mide la ganancia a 2 Hz de la fase de la rejilla, la media de R − G o la luminancia media. La región central de 40 × 40 píxeles contiene cuatro períodos. Se comprueban cuadros, dimensiones, frecuencia, diferencias entre filtros y amplificación de la señal. Es una verificación de software sin modificar la evidencia de la tesis.

La componente auxiliar de 1 Hz queda cerca de la transición del FIR y fuera de la máscara ideal. Se incorporó porque el primer clip con solo 2 y 8 Hz produjo fotogramas de PVM I/Q indistinguibles para FFT y FIR después de la cuantización. El control analítico usa senos de 2 y 8 Hz durante 10 s, compara los filtros recursivos con `freqz` y comprueba el rechazo de una constante. La respuesta del IIR diferencial se calcula con sus propios polos. La razón 2 Hz / 8 Hz no tiene por qué superar un umbral común a todos los diseños.

En MATLAB, abra `Reportes/PruebasVM` como carpeta actual. El [informe de verificación](VERIFICACION.md) separa los resultados actuales de los diagnósticos originales. Ningún controlador de pruebas se inicia al abrir la aplicación.

### Ganancia de amplitud a 2 Hz con los filtros comunes

**Registro histórico.** La tabla corresponde a la versión que permitía cambiar el filtro de las tres familias bajo un perfil común. Se conserva para trazabilidad. La prueba actual verifica los filtros propios de cada método.

En MATLAB R2024a, [testFiltrosComunes](Interfaz/testFiltrosComunes.m) terminó con `FILTROS_COMUNES_OK`. Las 36 salidas conservaron los 48 cuadros, las dimensiones de 64 × 64 y los 24 fps. Los valores representan amplitud de salida dividida para amplitud de entrada a 2 Hz, redondeada a tres decimales. En movimiento se usaron la pirámide laplaciana con λ_c = 16 y atenuación cromática 0 para EVM, octava y σ = 2 para PVM, y σ = 2 para Riesz. Las pruebas se ejecutaron sin complementos.

| Familia y señal | Ideal FFT | Butterworth | IIR diferencial | FIR Hamming |
|---|---:|---:|---:|---:|
| EVM movimiento | 2,108 | 2,087 | 1,275 | 2,108 |
| PVM movimiento | 7,014 | 6,915 | 2,423 | 7,015 |
| Riesz movimiento | 6,529 | 6,472 | 2,178 | 6,534 |
| EVM I/Q | 7,009 | 6,886 | 2,390 | 7,039 |
| PVM I/Q | 7,010 | 6,886 | 2,390 | 7,047 |
| Riesz I/Q | 7,010 | 6,887 | 2,390 | 7,033 |
| EVM Y | 7,152 | 7,060 | 2,589 | 7,157 |
| PVM Y | 6,717 | 6,626 | 2,514 | 6,722 |
| Riesz Y | 7,102 | 7,001 | 2,557 | 7,100 |

El control de 10 s sobre la sinusoide aislada, antes de magnificar y codificar, dio ganancias a 2 Hz de 1,00000, 0,99362, 0,23719 y 1,00000 respectivamente. A 8 Hz fueron 0,00000, 0,08273, 0,12945 y 0,00004. Para esta banda el IIR diferencial atenúa parte de la señal deseada. La tabla también incorpora el efecto de la descomposición espacial, la reconstrucción y el códec. Estos datos se limitan al estímulo sintético descrito.

## Controles numéricos sin videos

```matlab
erroresGDGIF = probar_gdgif();
wavelets = probar_recon_wpyr();
bordes = probar_bordes_pyrconv();
```

- [GDGIF](probar_gdgif.m) usa ventanas y promedios explícitos para contrastar la ecuación (11).
- [Wavelets](probar_recon_wpyr.m) compara las dos bibliotecas con la implementación MATLAB original y sus dos MEX.
- [Bordes](probar_bordes_pyrconv.m) compara los ocho modos, la acumulación y los tamaños mínimos.

Los dos últimos controles requieren la [biblioteca de referencia de EVM](../../Algoritmos/EVM_Matlab/matlabPyrTools/) y los MEX de la plataforma en la subcarpeta `MEX`. En Windows se verificaron con MATLAB R2024a de 64 bits. No se distribuyen copias de esos binarios con las pruebas. Los controles restauran las rutas al terminar.

## Otras comprobaciones

Con la entrega de ocho escenas instalada, ejecute `configurar_pruebas_vm()` y [testComparacionVM()](Interfaz/testComparacionVM.m). Comprueba los costos y el cierre de los contrastes en ambas vistas, abre los ocho montajes en la interfaz oculta, cambia de cuadro y prueba la reproducción. Lee las salidas ya preparadas sin repetir la magnificación.

Para verificar el registro por etapas, use `configurar_pruebas_vm()` y `testTiemposEtapas()`. El protocolo comprueba con marcas de reloj y metadatos de prueba el cierre de tiempos y porcentajes, la identificación del máximo interno, las diferencias entre grupos, los datos ausentes, los identificadores repetidos y la conservación de las cabeceras anteriores. Solo utiliza CSV temporales propios. No procesa videos ni mide la eficacia de los algoritmos.

Para ejecutar una función de una subcarpeta desde esta ubicación, use primero `configurar_pruebas_vm()`. La función [configurar_pruebas_vm](configurar_pruebas_vm.m) añade solo a la sesión las rutas locales y admite los argumentos `'EVM'`, `'PVM'` y `'Riesz'`.

| Lugar | Contenido |
| --- | --- |
| [probar_vm](probar_vm.m) | Ejecución funcional general con clips en carpetas temporales. Configura las rutas automáticamente. |
| [Interfaz](Interfaz/) | Controles de interfaz, reducción de video, color, evaluación, gráficas y exportación. |
| [PVM](PVM/) | Signo de aceleración y filtro guiado. |
| [Riesz](Riesz/) | `runRieszTests` usa por defecto la carpeta externa `Riesz/output`. |
| [Gestión de procesamiento](GestionProcesamiento/probarGestionY16.m) | `probarGestionY16` contrasta la ruta por bloques con Y16 en una carpeta temporal. |
| [Ejemplos](Ejemplos/) | Demostración de Riesz y generador del ensayo sintético opcional del evaluador. |

Las pruebas que escriben videos o exportan informes se ejecutan por separado de los tres controles numéricos. El generador sintético se carga solo al solicitarlo desde el evaluador.

Los ejemplos históricos del gradiente de una rampa y de escritura y lectura de PGM se conservan al final de los originales de [imGradient](../../Algoritmos/EVM_Matlab/matlabPyrTools/imGradient.m) y [pgmWrite](../../Algoritmos/EVM_Matlab/matlabPyrTools/pgmWrite.m). Se retiraron los bloques de ejemplo de las dos bibliotecas activas.
