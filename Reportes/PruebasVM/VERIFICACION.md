# Verificación de operadores de magnificación

## Protocolo de corrección de GDGIF y reconWpyr

Revisión del 21 de diciembre de 2026 sobre el árbol de trabajo de `549bcc1` con las correcciones de bordes. Usar MATLAB R2024a, matrices deterministas y cálculo en memoria. Verificar la ruta de cada función activa. Conservar las entradas y salidas históricas.

1. Contrastar GDGIF con las ecuaciones (8) a (11) de [Yang y Jiang, página 4](../../Referencias/02_Complementos/2024_Yang_Jiang_GDGIF.pdf#page=4). Mantener la misma ventana discreta, estabilización y extremos replicados al recalcular por ventanas explícitas. Incluir una constante, una matriz no uniforme con bordes y textura, radios y clases distintas. El control no uniforme debe distinguir μ/Γ de la variante anterior μΓ.
2. Ejecutar los [archivos originales de EVM](../../Algoritmos/EVM_Matlab/matlabPyrTools/) con `corrDn` y `upConv` resueltos en su carpeta MEX. Comparar índices, coeficientes y reconstrucciones completas, banda baja, detalles y orientaciones con las dos bibliotecas locales, comprobadas por separado. Incluir señales en fila y columna, imágenes pares e impares, varios niveles y los ocho modos de borde. Contrastar por separado la fidelidad al MEX y la recuperación de la entrada original. Para Daubechies 4 con borde circular comprobar la identidad sobre tamaños divisibles por 2 elevado al número de niveles. En tamaños impares comprobar también la extensión previa y el recorte final.
3. Usar 10⁻⁹ como tolerancia en doble precisión y 10⁻⁶ en simple. Repetir la comparación de bordes desde su ubicación externa. Verificar las rutas de las pruebas trasladadas y la restauración de la sesión. Excluir las corridas sobre videos, exportaciones y mediciones experimentales.

## Resultados después de la corrección

### GDGIF por filas

[El operador de PVM](../../AlgorritmoVM/PVM/metodos/common/vmmRowGdgif.m) calcula λ = μ/Γ según la ecuación (11). Emplea autoguiado, por lo que la covarianza de entrada y guía se reduce a la varianza s². Calcula `a = (s² + λγ)/(s² + λ)` y `b = (1 − a)m`, con m la media local. La convolución horizontal usa `conv2` e índices replicados. Se mantuvieron el radio predeterminado 8, el tamaño de 17 muestras y la estabilización discreta.

La [comparación independiente](probar_gdgif.m) calculó medias y varianzas directamente sobre ventanas, y Γ como promedio de cocientes. En siete casos la máxima diferencia frente a μ/Γ fue 1,14 × 10⁻¹⁵ en doble precisión y 7,41 × 10⁻⁹ en simple. Para la matriz de 11 × 43 del diagnóstico histórico, la salida actual difirió de μΓ en 0,008787005. Las entradas constantes se conservaron exactamente.

### Reconstrucción wavelet

Se usó el [reconWpyr de referencia](../../Algoritmos/EVM_Matlab/matlabPyrTools/reconWpyr.m) con los binarios originales `corrDn.mexw64` y `upConv.mexw64` en MATLAB R2024a. Después se activaron por separado las bibliotecas locales de [EVM](../../AlgorritmoVM/EVM/matlabPyrTools/reconWpyr.m) y [PVM](../../AlgorritmoVM/PVM/matlabPyrTools/reconWpyr.m). La [prueba](probar_recon_wpyr.m) comprueba las rutas y los tamaños, y compara también la síntesis usando los mismos coeficientes del original.

Las dos bibliotecas dieron los mismos máximos en 50 casos y 286 mapas por familia. Se probaron los ocho bordes, `daub4` y `qmf9`, señales en fila y columna, imágenes, escalas y bandas por separado. Todas las síntesis de detalles de estas entradas no uniformes devolvieron energía distinta de cero.

| Magnitud | Máxima diferencia absoluta |
| --- | ---: |
| Coeficientes de análisis frente al original | 7,11 × 10⁻¹⁴ |
| Reconstrucción local frente al original, incluidas selecciones parciales | 8,53 × 10⁻¹⁴ |
| Síntesis con coeficientes originales frente al original | 8,53 × 10⁻¹⁴ |
| Reconstrucción completa frente a banda baja más detalles | 5,68 × 10⁻¹⁴ |

Con `daub4` circular sin umbral, el error relativo de Frobenius respecto de la entrada de 48 × 64 a un nivel pasó de 0,671044 a 1,85 × 10⁻¹². En 128 × 160 a cinco niveles pasó de 0,999946 a 3,48 × 10⁻¹². La coincidencia con los MEX no garantiza reconstrucción perfecta para cualquier banco de filtros o convención de borde.

**Dimensiones impares.** En la entrada directa de 49 × 65, el original y las dos copias devuelven 48 × 64 con `daub4` a un nivel. La prueba independiente de dos niveles extendió la entrada por repetición hasta 52 × 68 antes del análisis y recortó la reconstrucción a 49 × 65. El error relativo fue 1,97 × 10⁻¹². La biblioteca conserva la convención del original. Este acondicionamiento es explícito y se hizo en la prueba.

### Alcance

Se repitió el control de bordes desde la nueva ubicación. Las 576 combinaciones dieron una diferencia máxima de 1,55 × 10⁻¹⁵. Las comprobaciones son numéricas y de rutas. No se reprocesaron videos, series de paneles ni mediciones históricas.

## Diagnóstico histórico de GDGIF y wavelets antes de las correcciones

Revisión funcional del 21 de diciembre de 2026. Ejecutar en MATLAB R2024a sobre matrices deterministas en memoria, sin modificar los archivos MATLAB ni procesar videos. Comprobar la ruta activa con `which` en ambas familias. No usar los resultados como medidas de eficacia de magnificación.

1. **GDGIF.** Usar una imagen con zonas suaves, bordes y textura, radio 8 y μ = 0,0001. Recalcular las medias y varianzas por ventanas explícitas, con los mismos extremos replicados y estabilización numérica que la versión local. Evaluar por separado la penalización publicada μ/Γ y la alternativa μΓ. Comparar el máximo error absoluto frente a la función y comprobar una constante. Criterio de coincidencia en doble precisión de 10⁻⁹.
2. **Wavelets.** Usar Daubechies 4, sin atenuación de coeficientes. Comparar la reconstrucción completa, la de la última banda baja y la de los detalles por separado. Medir el error relativo de Frobenius respecto de la entrada y comprobar tamaños y energía de los detalles. Usar un control ortonormal con bordes circulares en dimensiones divisibles por 2 elevado al número de niveles. Comparar con suma explícita de salidas de `upConv` fuera de la función para aislar el descarte de retornos. Criterio de reconstrucción en el control de 10⁻⁹. Examinar aparte dimensiones impares y bordes reflejados, sin presuponer reconstrucción exacta en ellos.

El primer control de síntesis con suma explícita excedió la tolerancia. Para aislar la causa, comparar la reducción con matrices de análisis de índices periódicos y de extensión por ceros, y la expansión con la traspuesta periódica. Repetir con la señal constante de valor 1 y `binom5` normalizado, y contrastar el recorrido laplaciano ordinario con reconstrucción directa sin magnificación. Estos controles adicionales se limitan a las primitivas de ambas bibliotecas.

### Resultado inicial de la penalización de GDGIF

Se activó PVM con [configurar_vm](../../AlgorritmoVM/interfaz_y_evaluacion/configurar_vm.m) en MATLAB R2024a (24.1.0.2537033). Se verificó la ruta de [vmmRowGdgif](../../AlgorritmoVM/PVM/metodos/common/vmmRowGdgif.m). Se usaron índices de columna `x` y fila `y` desde 1. La imagen de 11 × 43 fue

```matlab
[x,y] = meshgrid(1:43,1:11);
U = .005*sin(.7*x+.2*y)+.03*(x>14)+.12*(x>28)+.01*cos(.4*y+1.7*x).*(x>30);
V = vmmRowGdgif(U,8,1e-4);
```

En el cálculo de referencia se promediaron directamente ventanas de 3 y 17 muestras con extremos replicados. Se usaron varianzas poblacionales, χ igual a la raíz del producto de ambas varianzas y ε = max(10⁻¹², 10⁻⁶ max χ). Para cada posición i se calculó Γᵢ como el promedio de (χᵢ + ε)/(χⱼ + ε) sobre todos los píxeles j. Se mantuvo la misma sigmoide γ del archivo local. Con media m y varianza s² de la ventana grande se evaluaron `a = (s² + λγ)/(s² + λ)`, `b = (1 − a)m` y el promedio por fila de los modelos locales aplicados a cada píxel. Solo se cambió λ entre las dos referencias.

| Referencia comparada con V | Máxima diferencia absoluta | Raíz del error cuadrático medio |
| --- | ---: | ---: |
| μ/Γ según [Yang y Jiang, p. 4, ecs. (8), (10) y (11)](../../Referencias/02_Complementos/2024_Yang_Jiang_GDGIF.pdf#page=4) | 0,008787005 | 0,002959618 |
| μΓ según las líneas 19–20 del archivo local | 5,76 × 10⁻¹⁶ | 1,29 × 10⁻¹⁶ |

**La implementación anterior multiplicaba por Γ.** Γ varió de 0,02810 a 212,54. Cuando Γ supera 1, la multiplicación aumenta la penalización y la división la reduce. La imagen constante de 5 × 41 con valor 0,4 se conservó exactamente, pues la función retorna antes de formar Γ. Por eso un control como el de [probar_vm](probar_vm.m) con entrada constante no distingue las fórmulas.

El artículo menciona un tamaño de ventana de 16 en la página 4. El control empleó el autoguiado, las 17 muestras y los bordes replicados locales en ambas referencias para aislar la penalización. Las diferencias se expresan en unidades de la matriz de prueba. Queda sin medir el efecto sobre los videos.

### Resultado 2 · Reconstrucción en wavelets sin umbral antes de corregir los bordes

**Ubicación de wavelets.** EVM incluye [buildWpyr](../../AlgorritmoVM/EVM/matlabPyrTools/buildWpyr.m) para descomponer y [reconWpyr](../../AlgorritmoVM/EVM/matlabPyrTools/reconWpyr.m) para reconstruir. PVM tiene sus propias copias de [buildWpyr](../../AlgorritmoVM/PVM/matlabPyrTools/buildWpyr.m) y [reconWpyr](../../AlgorritmoVM/PVM/matlabPyrTools/reconWpyr.m). No se encontró en la interfaz la etapa de umbralización de [Shahadi et al. (2020), p. 4705](../../Referencias/02_Complementos/2020_Shahadi_Wavelets.pdf#page=5). La opción de pirámide laplaciana usa otras funciones.

Se activaron por separado EVM y PVM. Se identificaron con `which` las funciones de cada carpeta `matlabPyrTools`. Ambas dieron los mismos resultados. [namedFilter](../../AlgorritmoVM/EVM/matlabPyrTools/namedFilter.m) define `daub4` con ocho coeficientes. [buildWpyr](../../AlgorritmoVM/EVM/matlabPyrTools/buildWpyr.m) usa `qmf9` por defecto. Para m filas, n columnas, d niveles y los argumentos de la tabla se calculó

```matlab
[x,y] = meshgrid(1:n,1:m);
A = cos(.4*x+.26*y)+.6*(-1).^(x+y)+.3*(x>n/2);
[p,ind] = buildWpyr(A,d,name,edges);
B = reconWpyr(p,ind,name,edges);
L = reconWpyr(p,ind,name,edges,d+1);
D = reconWpyr(p,ind,name,edges,1:d);
```

El error relativo es la norma de Frobenius de la diferencia respecto de A, dividida por la de A. La última columna usa los mismos coeficientes y suma en memoria los retornos de `upConv` de la banda baja y de los tres detalles en cada nivel.

| Entrada | Filtro y borde | Niveles | Salida | Error de B | Error con suma explícita |
| --- | --- | ---: | --- | ---: | ---: |
| 48 × 64 | daub4, circular | 1 | 48 × 64 | 0,671044 | 0,300748 |
| 128 × 160 | daub4, circular | 5 | 128 × 160 | 0,999946 | 0,397996 |
| 48 × 64 | daub4, reflect1 | 1 | 48 × 64 | 0,672546 | 0,311484 |
| 49 × 65 | daub4, circular | 1 | 48 × 64 | Sin comparar | Sin comparar |
| 49 × 65 | qmf9, reflect1 | 1 | 49 × 65 | 0,636910 | 0,097559 |

**Se perdían los detalles en la síntesis original del proyecto.** En las cinco filas se obtuvo B = L y D = 0, aunque los detalles de entrada tenían norma distinta de cero. En las dos primeras fue 31,743 y 124,773. Las líneas 130–144 de [reconWpyr de EVM](../../AlgorritmoVM/EVM/matlabPyrTools/reconWpyr.m) y [de PVM](../../AlgorritmoVM/PVM/matlabPyrTools/reconWpyr.m) ignoraban el valor devuelto al añadir los detalles. La [implementación local de upConv](../../AlgorritmoVM/EVM/matlabPyrTools/upConv.m) devuelve la suma por valor. La búsqueda de llamadas directas en `AlgorritmoVM` no encontró uso de `reconWpyr` fuera de las bibliotecas. La síntesis corregida se documenta al comienzo de este informe.

**Diagnóstico previo a la corrección.** La suma explícita por sí sola excedió 10⁻⁹. En [pyrConv de EVM](../../AlgorritmoVM/EVM/matlabPyrTools/pyrConv.m) y [de PVM](../../AlgorritmoVM/PVM/matlabPyrTools/pyrConv.m), la antigua función `localReduceFast` calculaba los índices de extensión y a continuación ponía a cero todas las posiciones originalmente exteriores. Con `ones(48,64)`, filtro vertical `binom5` de suma uno, paso `[2 1]` e inicio `[1 1]`, `corrDn` produjo resultados idénticos para `circular`, `reflect1` y `zero`. La primera, novena y última filas valieron 0,6875, 1 y 0,9375. Una extensión periódica o reflejada correcta de una constante habría conservado 1 en las tres.

Para aislar el error se formaron matrices de análisis periódico de `daub4` y su paso alto `modulateFlip`. En cada eje de longitud m, el coeficiente k entre 1 y 8 se colocó en la columna `mod(2*j+k-6,m)+1` de cada fila j. El control con ceros omitió las contribuciones exteriores al intervalo 1…m. En 48 × 64 la reducción vertical local difirió de ese control en 5,47 × 10⁻¹⁵ y de la periódica en 9,4842 en norma de Frobenius. La expansión circular difirió de la traspuesta periódica en 4,14 × 10⁻¹⁵. Con análisis periódico en ambos ejes y suma explícita de todas las expansiones, los errores relativos fueron **1,85 × 10⁻¹² a un nivel y 3,48 × 10⁻¹² a cinco**. Estos controles se ejecutaron en memoria antes de la corrección de `pyrConv`. El descarte de los retornos en `reconWpyr` es un problema independiente.

**Alcance en EVM.** La reducción también interviene en [buildLpyr](../../AlgorritmoVM/EVM/matlabPyrTools/buildLpyr.m) con `reflect1`. El ciclo `buildLpyr(A,2)` y [reconLpyr](../../AlgorritmoVM/EVM/matlabPyrTools/reconLpyr.m) sin amplificar dio un error relativo de 2,21 × 10⁻¹⁷ en 48 × 64. El residuo laplaciano permite recuperar la imagen aun cuando cambien los coeficientes del borde. No se ha medido el efecto al amplificar bandas.

## Evaluación de los bordes de pyrConv

**Estado actual, 21 de diciembre de 2026.** Las implementaciones de [EVM](../../AlgorritmoVM/EVM/matlabPyrTools/pyrConv.m) y [PVM](../../AlgorritmoVM/PVM/matlabPyrTools/pyrConv.m) coinciden con los MEX originales en los controles descritos abajo. Los apartados de diagnóstico inicial conservan los resultados anteriores a la corrección. La corrección posterior de `reconWpyr` se verificó de forma independiente.

### Protocolo para la corrección local

Aplicar la corrección autorizada solo en las dos copias de `pyrConv` de `AlgorritmoVM`. Mantener sus firmas y la acumulación por valor. Usar los MEX de EVM únicamente en una prueba de referencia con rutas verificadas. Para los ocho modos comparar por separado la reducción y la expansión de entradas deterministas con dimensiones pares e impares, filtros de una y dos dimensiones, simétricos y asimétricos, longitudes pares e impares, inicios 1 y 2 y distintos pasos. Verificar la suma con un acumulador no nulo. Criterio en doble precisión de 10⁻⁹ de diferencia absoluta máxima. Repetir los controles gaussianos Y16 y laplacianos indicados a continuación sin ejecutar lotes ni regenerar archivos de video.

### Implementación y verificación de la corrección

La reducción construye los índices del borde antes de correlacionar con `conv2` y seleccionar las muestras. En la expansión se intercalan ceros, se intercambian los márgenes del núcleo respecto de la correlación y se suma el resultado al acumulador. La regla de extensión depende de cada modo.

- `reflect1` refleja alrededor del píxel extremo. `reflect2` lo repite al reflejar. `repeat` prolonga su valor y `circular` toma las muestras del lado opuesto.
- `qreflect2` mantiene el plegado de la convolución completa en expansión. `extend` emplea el doble del valor en el borde menos la muestra reflejada. En una esquina se usa el píxel común a los dos bordes.
- `zero` rellena con ceros. `dont-compute` descarta las posiciones donde el filtro sobresale.

En los tamaños mínimos se reprodujo la convención de [internal_expand](../../Algoritmos/EVM_Matlab/matlabPyrTools/MEX/convolve.c). Cuando el núcleo toca simultáneamente ambos extremos de un eje, el MEX procesa esa posición desde el primer extremo. Se omite la contribución reflejada del centro en el margen final en los modos afectados. Para `reflect1`, `repeat` y `extend` se valida el tamaño efectivo impar de [upConv.c](../../Algoritmos/EVM_Matlab/matlabPyrTools/MEX/upConv.c).

**Prueba reproducible.** En MATLAB, con `Reportes/PruebasVM` como carpeta actual, ejecutar `errores = probar_bordes_pyrconv()`. La [prueba](probar_bordes_pyrconv.m) requiere los binarios para la plataforma en [MEX](../../Algoritmos/EVM_Matlab/matlabPyrTools/MEX/), verifica las rutas activas y restaura la carpeta y el camino de búsqueda. La aplicación ejecuta únicamente los operadores locales.

En MATLAB R2024a se ejecutaron 36 casos por modo y por biblioteca, con doce configuraciones sobre 48 × 64, 49 × 65 y el tamaño mínimo del filtro. Se incluyeron `daub4` y `qmf9`. Las 576 combinaciones cumplieron la tolerancia. Los máximos absolutos fueron iguales en EVM y PVM.

| Operación | Diferencia máxima de la prueba reproducible |
| --- | ---: |
| Reducción frente a `corrDn` original | 1,55 × 10⁻¹⁵ |
| Expansión frente a `upConv` original | 5,00 × 10⁻¹⁶ |
| Acumulación local frente a la base más la expansión original | 8,88 × 10⁻¹⁶ |

Como control adicional en memoria se comprobaron 1 422 casos por biblioteca sobre vectores y matrices pequeñas, con nueve núcleos y pasos 1 y 2, omitiendo combinaciones incompatibles con el tamaño del filtro. La máxima diferencia fue 2,66 × 10⁻¹⁵ tanto en reducción como en expansión. La revisión estática con `checkcode` no emitió avisos para los dos operadores ni para la prueba.

**Controles de integración posteriores.** Se repitieron en memoria las pruebas gaussianas y laplacianas del diagnóstico inicial con las mismas entradas y parámetros.

| Control | Antes | Después |
| --- | ---: | ---: |
| EVM Y16 en 128 × 160, nivel 3, ganancia en la esquina superior izquierda | ×10,76 | ×31,00 |
| Píxeles fuera de tolerancia respecto de ×31 en ese mapa | 21,25 % | 0 % |
| Máxima respuesta absoluta de las bandas laplacianas 2 a 5 sobre unos en 128 × 160 | 1,05753 | 9,64 × 10⁻¹⁶ |
| Máxima diferencia del mapa de esas bandas frente al MEX para la señal variable de 128 × 160 | 0,51459 | 3,61 × 10⁻¹⁶ |

En Y16 todos los píxeles tuvieron ganancia 31 dentro de la tolerancia de 10⁻⁴ en los niveles 1 a 4 de 128 × 160 y 129 × 161. En los cuatro mapas laplacianos de bandas intermedias la máxima diferencia frente al MEX fue 8,37 × 10⁻¹⁶. Los videos y mediciones anteriores conservan la versión con que se obtuvieron.

### Diagnóstico anterior a la corrección

Comprobaciones del 21 de diciembre de 2026 en MATLAB R2024a sobre el árbol de trabajo de `549bcc1`. Usar entradas deterministas en memoria, sin modificar código ni leer o escribir videos o resultados históricos. Comprobar por separado las rutas con `configurar_vm` y `which`. Mantener la referencia de [EVM original](../../Algoritmos/EVM_Matlab/matlabPyrTools/MEX/edges.c) aislada de la aplicación y contrastar su convención de reflexión con el cálculo por índices.

1. Con matrices pares e impares, usar el núcleo binomial `[1 4 6 4 1]/16`, paso 2 e inicio 1. Contrastar las reducciones por modo de borde con ventanas de índices explícitos. Separar interior y perímetro. Para la expansión distinguir la traspuesta de la reducción y la interpolación por reflexión de la señal con ceros intercalados. Comparar con las primitivas originales cuando estén disponibles. Tolerancia absoluta de 10⁻⁹ en doble precisión.
2. En la ruta gaussiana de EVM para Y de 16 bits, comprobar los niveles 1 a 4 sobre una componente uniforme de 1 DN a la frecuencia seleccionada, con fondo de 1000 DN, 8 muestras, índice k = 2 y α añadido de 30. Se espera ganancia total 31 en todo el mapa. Medir el centro, las esquinas y el alcance desde los límites, con tolerancia de 10⁻⁴ en la salida de precisión simple.
3. Para la pirámide laplaciana de EVM usar una componente espacial unitaria y comparar reconstrucción completa y síntesis de las bandas intermedias por separado. Medir la respuesta máxima de la segunda, que debería ser nula para una constante con reflexión que conserve la amplitud. Repetir con una señal espacial variable. La selección de bandas a peso uno es un control de los operadores, independiente de la ganancia por escala y del filtro temporal.

### Comparación inicial con las primitivas originales de EVM

Se usaron matrices de 48 × 64 y 49 × 65. Para m filas, n columnas y posiciones x, y desde 1, la señal fue `A = 0.2*x/n + 0.5*y/m + 0.3*cos(0.31*x + 0.49*y)`. Se redujo A verticalmente y, de forma independiente, se expandió en vertical `A(1:2:end,1:2:end)` hasta m filas. Se utilizó el filtro binomial de suma uno en ambas operaciones. Se verificaron con `which` las rutas de los binarios de referencia [corrDn](../../Algoritmos/EVM_Matlab/matlabPyrTools/MEX/corrDn.c) y [upConv](../../Algoritmos/EVM_Matlab/matlabPyrTools/MEX/upConv.c) y las dos bibliotecas locales por separado. Los MEX originales se ejecutaron únicamente como control.

Cada celda recoge el máximo de las diferencias absolutas frente al MEX en las dos dimensiones probadas, en unidades de la señal. Las copias de EVM y PVM dieron los mismos valores. «Coincide» indica una diferencia inferior a 10⁻⁹ para este filtro, paso e inicio.

| Borde | Reducción con corrDn | Expansión con upConv |
| --- | ---: | ---: |
| `reflect1` por defecto | 0,29933 | 0,24882 |
| `circular` | 0,30977 | Coincide |
| `reflect2` | 0,30977 | Coincide |
| `qreflect2` | 0,30977 | Coincide |
| `repeat` | 0,31102 | 0,06221 |
| `extend` | Error de dimensiones | 0,37323 |
| `zero` | Coincide | Coincide |
| `dont-compute` | Coincide | Coincide |

- **Reducción antes de la corrección.** Para `reflect1` el comienzo extendido de la secuencia es `x₃, x₂, x₁, x₂, x₃`. [pyrConv](../../AlgorritmoVM/EVM/matlabPyrTools/pyrConv.m) formaba esos índices y luego sustituía por ceros las dos primeras muestras externas en las líneas 37–39. En una reducción, la discrepancia queda en el perímetro. El error interior respecto al cálculo por índices fue menor de 3 × 10⁻¹⁶ en los siete modos que devolvieron valores. En `extend`, la multiplicación de pesos de la antigua línea 135 de `localReduceSlow` fallaba con `MATLAB:innerdim` cuando hay varios términos.
- **Expansión antes de la corrección.** Con `reflect1` la biblioteca local plegaba hacia dentro contribuciones que salen de la imagen. Coincide con la traspuesta de la reducción por reflexión calculada por índices. Para este núcleo simétrico, la referencia original interpola reflejando la señal con ceros intercalados. Las dos operaciones difieren cerca de los extremos. Para una columna de unos, duplicando la salida para compensar el paso 2, el MEX da 1 en toda la columna. Al expandir de 24 a 48 filas, la versión local comienza con 0,875, 1,5 y 1,125 y termina en 0,5.

### Efecto inicial en la ganancia de EVM gaussiano

En [vmmMagnificarY16](../../AlgorritmoVM/interfaz_y_evaluacion/vmmMagnificarY16.m) se usó la señal espacialmente uniforme `1000 + [1 0 -1 0 1 0 -1 0]` en cada píxel, en `uint16`. El coeficiente de entrada X tuvo amplitud 1 DN. Se midió `abs(double(Z)./X)` por píxel antes de redondear, con Z el coeficiente de salida. El nivel 1 conserva la resolución original y el nivel L usa L − 1 reducciones con [blurDnClr](../../AlgorritmoVM/EVM/blurDnClr.m) y [blurDn](../../AlgorritmoVM/EVM/matlabPyrTools/blurDn.m). La interpolación de vuelta es bilineal.

| Nivel en 128 × 160 | Centro | Esquina superior izquierda | Esquina inferior derecha | Píxeles con diferencia superior a 10⁻⁴ respecto de ×31 | Ancho afectado arriba, abajo, izquierda, derecha |
| --- | ---: | ---: | ---: | ---: | --- |
| 1 | 31,00 | 31,00 | 31,00 | 0 % | 0, 0, 0, 0 px |
| 2 | 31,00 | 15,18 | 27,37 | 8,26 % | 3, 3, 3, 3 px |
| 3 | 31,00 | 10,76 | 26,50 | 21,25 % | 10, 6, 10, 6 px |
| 4 | 31,00 | 9,16 | 26,28 | 40,00 % | 20, 12, 20, 12 px |

Los anchos se midieron sobre la fila y la columna centrales. El muestreo comienza en 1 y avanza de dos en dos. En una dimensión par, la última muestra se toma un píxel antes del límite. En 129 × 161 las cuatro esquinas tuvieron la misma ganancia en cada nivel, igual a la esquina superior izquierda de la tabla. Los anchos por lado fueron 0, 3, 10 y 19 píxeles. Los porcentajes dependen del tamaño, la paridad, el nivel y la tolerancia.

La primera reducción vertical deja 11/16 de la amplitud en la primera fila, porque pierde los pesos 1/16 y 4/16 fuera de la imagen. Tras reducir ambos ejes queda (11/16)² en la esquina superior izquierda. La ganancia total del nivel 2 es entonces 1 + 30 × (11/16)² = 15,1796875. Se reprodujo la ganancia medida aplicando solo la reducción, el redimensionamiento y la suma a la unidad, con diferencia máxima inferior a 1,4 × 10⁻⁶ en los ocho casos. Este recorrido gaussiano no llama a `upConv`.

### Efecto inicial en las bandas de EVM laplaciano

Se usaron `buildLpyr(A,'auto')` y `reconLpyr` con el `binom5` de la biblioteca, de suma √2 por eje. Los dos tamaños dieron seis niveles. Se comparó la síntesis de los niveles 2 a 5 con la de los seis. El [EVM ideal](../../AlgorritmoVM/EVM/amplify_spatial_lpyr_temporal_ideal.m) también excluye los extremos de la pirámide del incremento, aunque ajusta la ganancia de cada banda. Esta prueba asigna peso uno a todas las bandas intermedias para separar el efecto espacial. La entrada variable empleó la misma fórmula A de la comparación por modo.

| Entrada | Error máximo al reconstruir todo | Máximo absoluto de bandas 2 a 5, local | Máximo absoluto de bandas 2 a 5, MEX original | Máxima diferencia entre mapas intermedios |
| --- | ---: | ---: | ---: | ---: |
| Unos, 128 × 160 | 1,11 × 10⁻¹⁶ | 1,05753 | 1,55 × 10⁻¹⁵ | 1,05753 |
| Unos, 129 × 161 | 0 | 0,46174 | 1,15 × 10⁻¹⁵ | 0,46174 |
| Variable, 128 × 160 | 2,22 × 10⁻¹⁶ | 0,85214 | 0,39723 | 0,51459 |
| Variable, 129 × 161 | 5,55 × 10⁻¹⁷ | 0,63922 | 0,33986 | 0,41689 |

El residuo de cada nivel compensa la predicción de la banda baja cuando se suman todas las bandas. Al excluir la primera y la última, una entrada uniforme produjo una respuesta espacial artificial. Su pico en 128 × 160 apareció en la fila 2 y columna 158. La diferencia de 0,02242 en la posición (64, 80) muestra que, tras varias reducciones y expansiones, la influencia puede llegar al centro. Los valores son amplitudes sobre las matrices del control.

**Corregir solo la reducción sería insuficiente.** Se reprodujeron las dos rutas con matrices de convolución por eje, con error máximo menor de 10⁻¹⁵. Para una constante de 128 × 160, al usar solo la reducción de referencia y mantener la expansión local, el máximo de las bandas intermedias subió de 1,05753 a 1,75085. Con solo la expansión de referencia fue 0,57669. Con ambas operaciones de referencia quedó por debajo de 2 × 10⁻¹⁵. Se probaron estas combinaciones únicamente en memoria.

### Alcance en la aplicación

- **EVM.** [Color en la interfaz](../../AlgorritmoVM/interfaz_y_evaluacion/magnificarColorPiramide.m) reduce dos veces con `blurDnClr` y vuelve por interpolación bilineal. La [ruta por bloques](../../AlgorritmoVM/GestionProcesamiento/procesarBloquesY16.m) y la de Y16 usan tantas reducciones como indique el nivel menos uno. En movimiento laplaciano intervienen tanto la reducción como la expansión. Los coeficientes y ganancias de las tablas se refieren a las entradas de control. No se analizaron grabaciones ni se recalcularon resultados anteriores.
- **PVM y Riesz.** Aunque [PVM incluye una copia de pyrConv](../../AlgorritmoVM/PVM/matlabPyrTools/pyrConv.m) idéntica a la de EVM, la [ruta de fase de la interfaz](../../AlgorritmoVM/PVM/phaseAmplify.m) calcula sus bandas mediante FFT. [Riesz](../../AlgorritmoVM/Riesz/private/buildNewPyr.m) tiene su propia pirámide. No se identificó una llamada a estas primitivas en esas dos rutas principales. Este diagnóstico tampoco implica que la interfaz utilice `reconWpyr`.

## Comprobaciones históricas de color e interfaz

**Pruebas.** Desde `Reportes/PruebasVM`, `probar_vm` comprueba funciones de pirámides y filtros, genera clips breves en directorios temporales y verifica procesamiento, etiquetas, metadatos y exportación. Son pruebas de funcionamiento. Los datos experimentales se seleccionan desde su ubicación original.

La comprobación aislada `testReducirVideo` verifica los valores predeterminados y su restablecimiento con dos AVI temporales de 2 y 20 s. En el de 48 cuadros identificables a 24 fps comprueba el tramo de 0,5 a 1,5 s, la reducción espacial, los fps, el final del video, los límites inválidos, la cancelación, la conservación de archivos y la carga desde la interfaz. No ejecuta magnificación ni emplea videos de la tesis.

La prueba acotada `testVibrationPlots` contrasta la PSD con `pwelch`, revisa potencia, ganancia, valores ausentes, diez gráficas y exportación usando señales analíticas en memoria. No genera ni decodifica videos. Está en `Interfaz/` y puede recibir un destino nuevo para conservar sus artefactos de prueba.

### Protocolo de comprobación de los complementos de color

La prueba funcional `testComplementosColor` emplea dos clips RGB sintéticos sin compresión en un directorio temporal. Cada uno tiene 96 cuadros de 96 × 80 a 24 fps, una zona central modulada a 2 Hz y fondo fijo. Un clip varía el brillo por igual en R, G y B. El otro varía rojo y verde en sentido opuesto con compensación de luminancia. Se comparan los AVI decodificados de EVM, PVM y Riesz con y sin filtro guiado tanto en I/Q como en Y. EVM también evalúa BVMF y Jerk-Aware sobre Y. Se fijan α = 4, banda ideal de 1,5 a 2,5 Hz, frecuencia objetivo de 2 Hz, radio 4 px, ε guiado = 0,01, umbral BVMF = 0,05 de Y y β = 0,1.

En los cuadros 13 a 84, la ROI central de 24 × 24 px con origen (37,29) se analiza con el evaluador. Se mide la amplitud de Y o G − R por ajuste a 2 Hz, su cociente frente a la entrada, el pico espectral y la amplitud de la otra señal. Se comprueban la duración, la resolución, la frecuencia de reproducción, el control α = 0, la salida en fondo fijo y el cambio de los píxeles al activar el guiado. Se ensaya también una perturbación temporal de gran amplitud para comprobar la ponderación de BVMF y Jerk-Aware.

### Comprobación en MATLAB R2024a del 16 de diciembre de 2026

La tabla muestra la ganancia de amplitud a 2 Hz tras decodificar los AVI. El control con α = 0 dio 1,00× en las cuatro filas. Una amplificación adicional de α = 4 corresponde a una ganancia total nominal de 5× para una señal ideal en fase, antes de la ponderación y la reconstrucción.

| Algoritmo y canal | Ideal | Ideal + Guided Filter | BVMF | Jerk-Aware |
|---|---:|---:|---:|---:|
| EVM I/Q | 5,070× | 5,067× | — | — |
| PVM I/Q | 5,064× | 5,066× | — | — |
| Riesz I/Q | 4,828× | 4,731× | — | — |
| EVM Y | 4,977× | 4,977× | 4,732× | 4,158× |

Las 14 salidas conservaron los 96 cuadros, dimensiones y fps. El pico estimado fue 2,0001 Hz. La amplitud de la otra señal en la ROI fue inferior a 0,0008 en unidades normalizadas. En Riesz, el guiado redujo la amplitud de G − R a 2 Hz en el fondo fijo de 0,00537 a 0,00414 y la ganancia central de 4,828× a 4,731×. La compresión MJPEG y la cuantización forman parte de estas mediciones.

Para aislar los pesos temporales se añadió un pulso de +0,4 a una sinusoide de amplitud 0,01 sobre Y = 0,4. Se midió la norma euclídea del incremento en los nueve cuadros centrados en el pulso, antes de codificar. En BVMF bajó de 0,552872 (ε = 10, referencia de ponderación mínima) a 0,083025 (ε = 0,05). En Jerk-Aware bajó de 0,738625 (β = 10⁻⁶) a 0,582061 (β = 0,1). Ambas variantes atenúan también parte de la oscilación buscada. Esta prueba sintética comprueba el funcionamiento y no establece una clasificación de calidad perceptual.

El 17 de diciembre de 2026 se verificaron las 20 salidas de la prueba ampliada y la selección de variantes en la interfaz. En Y, PVM midió 5,066× con ideal y 5,059× con guiado. Riesz midió 4,907× y 4,818×, respectivamente. Los dos controles con α = 0 midieron 1,00×.

Para repetir solo la prueba de color desde esta carpeta, ejecute

```matlab
configurar_pruebas_vm();
resultados = testComplementosColor();
```
