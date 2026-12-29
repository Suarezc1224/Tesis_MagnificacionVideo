# Gestión de memoria

## Video RGB desde el procesador general

El [planificador RGB](RGB/vmPlanRGB.m) estima la memoria de trabajo de las pilas según la geometría, el número de cuadros y el método. Con `MemoriaMB=0`, pasa a disco al superar el menor de 512 MiB y la cuarta parte de la RAM física disponible en Windows. En otros sistemas el umbral es 512 MiB. Son heurísticas de selección. El bloque automático de datos reales ocupa como objetivo entre 64 KiB y 16 MiB, con un mínimo de una serie completa o una fila completa para la fase de PVM. Los planos espaciales, las FFT, las copias del filtro y MATLAB requieren memoria adicional. Para comparar con la ejecución en memoria se puede especificar `Inf`.

La [pila temporal](RGB/vmPilaRGB.m) guarda matrices binarias en `tempdir` y conserva la precisión del motor. El destructor cierra y elimina solo su archivo al liberar el objeto, incluso al salir por excepción. Los temporales pueden ocupar varios GiB y añadir tiempo de lectura y escritura. En la estimación de espacio se cuentan 9 bytes por píxel y cuadro en EVM ideal, 20 en PVM de movimiento (28 con GDGIF) y 32 por píxel reducido en color. Se necesita espacio adicional para la salida. El espacio se comprueba con la JVM cuando está disponible. Una interrupción forzada de MATLAB puede dejar archivos con extensión `.vmrgb`.

Se procesan series espaciales de duración completa para conservar el índice temporal, las condiciones iniciales y el espaciado de la FFT. En EVM ideal se omiten del archivo los dos niveles con ganancia cero. En PVM de movimiento se conservan el primer cuadro de referencia, el orden de suma de las orientaciones y las filas completas de fase. En PVM de color las FFT espaciales usan grupos de dos o tres planos para conservar el redondeo multipágina. En Riesz de color se filtran amplitudes y residuo firmado. En Jerk-Aware de intensidad se calculan primero los extremos globales. El guiado se aplica tras la reconstrucción. Los filtros causales de EVM y Riesz en movimiento ya conservan su estado al avanzar cuadro a cuadro.

Ejemplos desde AlgorritmoVM con `video` y `destino` ya definidos. El argumento positivo fuerza bloques en MiB. La salida `bytes` es la cuota de series en bytes o `Inf` para RAM. El cuarto argumento opcional numérico de EVM posterior al callback conserva la compatibilidad con los lotes que especifican un número de filas.

```matlab
addpath('interfaz_y_evaluacion')
configurar_vm('EVM')
fs = 30;  % Sustituir por la frecuencia de captura en Hz.
op = struct('MemoriaMB',4);
[ruta,bytes] = amplify_spatial_lpyr_temporal_ideal(video,destino,5,16,1,3,fs,0,[],0,.01,@(~) [],op);
configurar_vm('PVM')
[nombre,bytes] = phaseAmplify(video,5,1,3,fs,destino,'MemoriaMB',4);
op.channels = 'IQ';
bytes = magnificarColorPiramide('Riesz',video,fullfile(destino,'color.avi'),4,1,3,fs,[],op);
```

## Procesamiento externo de intensidad Y de 16 bits

En MATLAB R2024a, abra la raíz de la tesis. Este módulo funciona por separado de la GUI. Requiere las funciones existentes de AlgorritmoVM, incluidas las de bandas Y16 de PVM y Riesz. El procesamiento está limitado a una pareja ideal ±k para luminiscencia monocroma. No procesa desplazamiento de fase, RGB o una banda arbitraria.

### Caso de Sulca

```matlab
addpath('AlgorritmoVM/GestionProcesamiento')
[fuente,c] = fuenteSulcaY16("S01");
[Z,X,info] = procesarBloquesY16(fuente,"EVM",c.k,1,30,Bloque=13);
imagesc(abs(Z)), axis image, colorbar
```

Este ejemplo calcula el mapa de amplitud a la frecuencia objetivo sin guardar el video. Para obtener todos los cuadros, agregue un destino que no exista al llamar a la función. El ejemplo siguiente requiere un nombre libre y unos 375 MiB para la salida de Sulca.

```matlab
[Z,X,info] = procesarBloquesY16(fuente,"Riesz",c.k,1,[5 10 30], ...
    Bloque=13,Indice=3,Salida=fullfile(tempdir,"Sulca_S01_Riesz_L1_a30.i16"));
disp(info)
```

`fuenteSulcaY16` reutiliza el lector de los RAR, los metadatos locales y los controles de identidad del [ensayo 2](../../Data/resultados/Paneles_EVM/Sulca16/PROTOCOLO.md). Recibe opcionalmente la ruta de Python como segundo argumento. Esta adaptación depende de Windows, NumPy y UnRAR. No emplea como entrada los mapas del ensayo 2. La comparación con ellos se realiza aparte.

### Tiempo por etapa de una llamada

El campo `info.rendimiento` contiene una fila para todo el vector de alfas. Incluye los segundos y porcentajes del [registro por etapas](../README.md#qué-etapa-explica-una-diferencia-de-tiempo), el nivel, el índice espectral, las pasadas y las opciones de emisión. Para guardarla después de la llamada anterior en un archivo nuevo se puede usar

```matlab
fila = info.rendimiento;
fila.ID = string(c.id);
archivo = 'tiempos_S01_EVM_L1.csv';
assert(~isfile(archivo),'Elija un nombre libre.');
writetable(fila,archivo);
```

El reloj comienza después de validar los argumentos y termina antes de formar la tabla. La lectura incluye las aperturas y los controles del lector. La descomposición incluye el ajuste de tamaño y el análisis de bandas completo con el cálculo de amplitudes. Por eso `FaseAmplitud` carece de intervalo propio aquí. La proyección en ±k y su acumulación cuentan en filtrado temporal, la aplicación del límite en amplificación y la síntesis en reconstrucción. El consumidor externo de cuadros cuenta en Otros y la salida RAW en Escritura. Compare llamadas con las mismas opciones. El [análisis de Sulca](../../Data/resultados/Paneles_EVM/SulcaBloques/Tiempos.md) distingue los tiempos históricos de estos campos nuevos.

### Otra pila RAW

```matlab
fuente = fuenteRawY16("entrada.raw",512,640,"uint16");
k = round(fuente.n*f0/fs);
[Z,X,info] = procesarBloquesY16(fuente,"PVM",k,1,10, ...
    Bloque=4,Salida="salida.raw");
```

Defina previamente `f0` en Hz y `fs` en cuadros/s a partir de la adquisición uniforme. Se debe cumplir 0 < k < N/2 y conviene verificar la frecuencia efectiva k·fs/N y el límite de Nyquist. Un RAW genérico no recibe ninguna sustitución de fila. El adaptador genérico acepta filas contiguas, sin cabecera ni relleno, en orden little-endian, con signo `int16` o sin signo `uint16`.

### Contrato y límites

- `X` es el coeficiente complejo de entrada 2·DFT(k)/N en DN. `Z(:,:,j)` es el de la salida para el alfa añadido j, antes de redondear. Use `abs` para la amplitud.
- L1 conserva la malla espacial completa. L2 y L3 calculan el incremento a mitad y cuarto de tamaño por eje y lo amplían a la geometría de entrada. PVM y Riesz mantienen sus pirámides internas. Para conservar el detalle de la entrada seleccione L1.
- `Bloque` limita el número de cuadros consecutivos leídos por vez. El estado de Fourier abarca todos los cuadros y se mantiene al cambiar de bloque. El último bloque puede ser parcial. La primera pasada calcula la referencia y las amplitudes necesarias. La segunda aplica el incremento y sintetiza los cuadros solicitados. EVM necesita una sola pasada si solo se piden los mapas.
- `Indice` elige un alfa para emisión de video. Sin especificarlo se usa el primero. `Emitir=@(i,cuadro)...` recibe el índice global desde 1 y el cuadro en DN de tipo single antes del redondeo. Para conservar fracciones utilice ese consumidor. Una salida RAW de 16 bits redondea y limita al rango del tipo de entrada. Consulte `info.saturados`. El archivo se publica tras completar la lectura y verificar el tamaño. Una interrupción de la escritura puede dejar un archivo .part sin validar.
- La memoria del bloque de entrada es 2·alto·ancho·min(B,N) bytes. Además se requieren la memoria de los filtros, los acumuladores por alfa, los vectores de fase y las matrices de trabajo. Reducir el número de alfas simultáneos reduce la memoria de acumulación. La ejecución en dos pasadas requiere una fuente que pueda reabrirse.
- Para otra fuente, entregue una estructura con `alto`, `ancho`, `n`, `tipo` y una función `abrir`. Cada llamada a `[leer,terminar,cierre]=fuente.abrir()` debe comenzar en el primer cuadro. `leer(m)` produce alto × ancho × m, `terminar()` comprueba el fin de secuencia y `cierre` es un onCleanup que libera los recursos.

Para reproducir o consultar la validación pareada, véase el [informe del ensayo por bloques](../../Data/resultados/Paneles_EVM/SulcaBloques/Informe.md).
