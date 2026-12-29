# Comparación de EVM y PVM con las distribuciones de los autores

Esta prueba sintética corresponde al estado anterior a E8. La [comparación posterior con videos reales y calidad 95](Reales/README.md) documenta la corrección del límite de 1,8 Hz y los controles. Los CSV históricos se mantienen sin cambios.

[Gráficas interactivas y tiempos](Comparacion.html) · [Protocolo](PROTOCOLO.md) · [Videos medidos](videos.csv) · [Filtros aislados](filtros.csv) · [Controles](controles.csv)

**Conclusión.** En estas señales, la versión de la tesis redujo el error de EVM ideal y acercó la ganancia de color al objetivo. En PVM, las diferencias de Butterworth e IIR se explican principalmente por la interpretación de los argumentos. El FIR dio casi 5× en ambas versiones. El resultado depende de la señal, la duración y la compresión.

## Qué se comparó

Ensayo local en MATLAB R2024a. Se procesaron 31 casos de video, se hicieron 60 mediciones temporales con señales aisladas y se añadieron seis controles de filtro y compresión. El análisis utiliza AVI decodificados sin etiquetas ni complementos. Se observó un 0 % de muestras RGB en los extremos de 8 bits en la ventana analizada de los 31 casos.

- [Wu et al. (2012)](https://people.csail.mit.edu/mrub/evm/) aportan el método EVM. Se ejecutó [EVM_Matlab](../../../Algoritmos/EVM_Matlab/) con sus MEX. Se cotejaron con la distribución 1.1 los cuatro motores, la máscara ideal, la construcción de las pilas, buildLpyr y reconLpyr. Los MEX corrDn y upConv coincidieron byte a byte. La [figura 9 del artículo](https://people.csail.mit.edu/mrub/papers/vidmag.pdf#page=5) describe DCT para el ideal. Esta comparación usa la FFT del código.
- [Wadhwa et al. (2013)](https://people.csail.mit.edu/nwadhwa/phase-video/) aportan PVM. El [repositorio local](../../../Algoritmos/vidmag-master/README.md) se declara adaptación no oficial a Octave. Se verificó la identidad textual, salvo retornos de carro, de phaseAmplify, los tres filtros temporales, AmplitudeWeightedBlur, writeVideo, maxSCFpyrHt, getFilters, getFilterIDX y reproduceResultsSiggraph13 con PhaseBasedRelease_20131023. El cotejo se hizo en memoria y solo respalda los archivos comprobados.
- Las cifras son mediciones propias con la implementación distribuida y con [AlgorritmoVM](../../../AlgorritmoVM/README.md). No son mediciones de los artículos. La señal de color PVM y la integración local completa de [Riesz](../../../Algoritmos/Riesz_Matlab/README.md) se excluyen por falta de un motor completo equivalente en las referencias de los autores disponibles. Para Riesz, el [sitio de 2014](https://people.csail.mit.edu/nwadhwa/riesz-pyramid/) ofrece pseudocódigo.

## Error de desplazamiento

La meta operativa es obtener cinco veces la amplitud a 2,4 Hz sin alterar las demás componentes. Es una medida de fidelidad al objetivo de la prueba. La ganancia por nivel de EVM y la respuesta de cada filtro pueden limitar el resultado de forma deliberada. No alcanzar 5× por sí solo no demuestra un fallo de programación.

El RMSE es la raíz de la media del error cuadrático temporal en píxeles, con el desplazamiento medio retirado. Δ expresa el cambio porcentual respecto al código distribuido. El signo negativo indica reducción. Las flechas van de la referencia a la tesis. La última columna equipara la amplitud del incremento medido para estudiar distorsión y fase. Un incremento inicialmente débil puede magnificar también los errores de cuantización al reescalarlo.

| Escena | Filtro | RMSE autores (px) | RMSE tesis (px) | Δ | Ganancia (×) | RMSE normalizado (px) |
|---|---|---:|---:|---:|---:|---:|
| Pura | EVM Ideal | 0,4131 | 0,3649 | -11,7 % | 1,250 → 1,681 | 0,2535 → 0,0172 |
| Pura | EVM Butterworth | 0,4208 | 0,4216 | 0,2 % | 1,174 → 1,166 | 0,2768 → 0,2763 |
| Pura | EVM IIR | 0,4073 | 0,4045 | -0,7 % | 1,303 → 1,341 | 0,2089 → 0,2473 |
| Mixta | EVM Ideal | 0,4263 | 0,3798 | -10,9 % | 1,287 → 1,682 | 0,2696 → 0,0197 |
| Mixta | EVM Butterworth | 0,4442 | 0,4387 | -1,2 % | 1,122 → 1,169 | 0,6060 → 0,3574 |
| Mixta | EVM IIR | 0,4251 | 0,4222 | -0,7 % | 1,310 → 1,346 | 0,4806 → 0,4568 |
| Pura | PVM FIR | 0,0086 | 0,0026 | -70,1 % | 5,044 → 4,991 | 0,0071 → 0,0024 |
| Pura | PVM Butterworth | 0,3707 | 0,3238 | -12,6 % | 1,745 → 2,055 | 0,2848 → 0,0243 |
| Pura | PVM IIR | 0,4163 | 0,3421 | -17,8 % | 1,245 → 1,901 | 0,3666 → 0,0891 |
| Mixta | PVM FIR | 0,0109 | 0,0073 | -33,6 % | 4,991 → 5,002 | 0,0109 → 0,0072 |
| Mixta | PVM Butterworth | 0,3994 | 0,3407 | -14,7 % | 1,669 → 2,077 | 0,4814 → 0,2384 |
| Mixta | PVM IIR | 0,4361 | 0,3599 | -17,5 % | 1,259 → 1,908 | 0,6542 → 0,2693 |

Las dos escenas son deterministas y comparten el mismo patrón. Los cambios pequeños no se pueden interpretar como diferencias estadísticamente significativas. En EVM IIR, por ejemplo, el error normalizado aumenta con movimiento puro aunque el RMSE nominal disminuya. En la escena mixta el cambio de la componente de 7,2 Hz en PVM IIR creció de 0,0044 a 0,0407 px.

## Qué puede atribuirse a cada cambio

**EVM ideal.** A 2,4 Hz el filtro aislado pasó de 0,5 a 1 en amplitud. En la escena mixta, el desfase de la señal reconstruida pasó de −6,53° a −0,04°. La tesis conserva 120 cuadros y corrige la desalineación entre el incremento y la imagen de base. El original guarda 109 cuadros en ideal laplaciano y 110 en las demás rutas EVM ensayadas. Las dos versiones PVM guardaron 120. La máscara, el alineamiento, la longitud, la ganancia espacial y la codificación cambian conjuntamente en EVM.

**EVM sin ganancia añadida.** Con α = 0 y λc = 32, el RMSE bajó de 0,09217 a 0,00394 px. La ganancia pasó de 0,656 a 1,014. El valor final coincide con la recodificación simple a calidad 95. El límite inferior cero en la ganancia por nivel evita restar movimiento en bandas que antes recibían una ganancia negativa.

**EVM color.** En la superficie uniforme, la ganancia de R − G pasó de 3,042 a 4,942. El RMSE bajó de 11,121 a 0,689 niveles de 8 bits. La tesis procesa I/Q y el código de referencia filtra YIQ con atenuación cromática unitaria. No se puede atribuir el cambio entero a la FFT, ni extrapolarlo a la precisión del pulso en rostros.

**PVM con la misma compresión.** En la escena mixta se fijaron el motor de 2013 y la calidad 90. La tercera columna se obtuvo cambiando solo los argumentos. La cuarta usa el filtro de la tesis en el motor original. La última usa el motor completo de la tesis y calidad 95.

| Filtro | Original (px) | Argumentos equivalentes (px) | Solo filtro (px) | Tesis completa (px) |
|---|---:|---:|---:|---:|
| FIR | 0,010920 | — | 0,010920 | 0,007254 |
| Butterworth | 0,399372 | 0,342529 | 0,342529 | 0,340726 |
| IIR | 0,436101 | 0,360057 | 0,360057 | 0,359926 |

Para Butterworth se enviaron 3,6 y 6 al código de referencia para obtener los cortes de 1,8 y 3 Hz de los pasabajos a 24 fps. Para PVM IIR se usaron 0,370451 y 0,526602 como coeficientes, con frecuencia de diseño unitaria. La entrada y la reproducción se mantuvieron en 24 fps. En EVM Butterworth, al equiparar los cortes, el RMSE original fue 0,43898 px y el de la tesis 0,43868 px. EVM IIR conserva la recurrencia y los coeficientes en las dos versiones.

**FIR y longitud.** Con 120 cuadros el cambio de FIR por sí solo no redujo el RMSE de la escena mixta. Con 121 muestras y una sinusoide aislada de 2,380165 Hz, el desfase pasó de −17,85° a prácticamente 0°. Es un resultado del filtro aislado, no del AVI de 120 cuadros.

**Compresión y tiempos.** Al codificar la entrada mixta sin magnificar, el RMSE fue 0,01941, 0,00765 y 0,00394 px para calidades MJPEG de 75, 90 y 95. Los escritores de referencia de EVM y PVM usan 75 y 90 respectivamente. La tesis usa 95. El tiempo incluye entrada y salida, sin repeticiones ni calentamiento controlado. Solo describe esta ejecución. Ver los tiempos por combinación en [la vista interactiva](Comparacion.html).

**Incidencia histórica corregida en E8.** En EVM laplaciano ideal, la máscara inclusiva actual dejó pasar 3 Hz pero descartó 1,8 Hz con 1200 muestras y 24 Hz. Las frecuencias calculadas en los índices de DFT 90 y 1110, contados desde cero, quedaron ligeramente por debajo de 1,8 por redondeo. Esta observación se limita a [ideal_bandpassing](../../../AlgorritmoVM/EVM/ideal_bandpassing.m), no a la máscara de color. La [prueba posterior](Reales/regresion.csv) verifica la inclusión de ambos límites.

## Redacción sugerida para la tesis

> Se utilizaron como referencia las implementaciones distribuidas por Wu et al. (2012) y Wadhwa et al. (2013). En el presente trabajo se ajustaron la selección espectral y la alineación temporal de EVM, la limitación de la ganancia espacial y la parametrización de los filtros. En PVM se modificaron además el centrado del FIR y la conversión de frecuencias a coeficientes IIR. En el ensayo sintético a 24 fps, al equiparar los cortes y la compresión, la parametrización de los filtros recursivos de PVM reprodujo el error obtenido con el código de referencia configurado con argumentos equivalentes. Las mediciones corresponden a este trabajo y su alcance se limita a las señales evaluadas.

## Reproducción y lectura de datos

En una sesión limpia de MATLAB, desde esta carpeta y usando una carpeta de salida nueva, ejecutar lo siguiente. Los AVI temporales se eliminan al salir de cada prueba. El HTML resume la corrida registrada.

```matlab
destino = tempname;
comparar_autores(destino);
comparar_filtros(destino);
comparar_autores(destino,true);
```

La columna Funcion identifica el archivo invocado. Arg1 y Arg2 son los valores de entrada de los filtros. En EVM IIR son r1 y r2. En PVM IIR con cortes equivalentes son los coeficientes directos. Offset es el índice inicial de entrada menos uno. Cambio_1p2 y Cambio_7p2 son módulos de la diferencia compleja de los ajustes de salida y entrada. La fase de una respuesta nula y el error normalizado sin ganancia añadida se registran como NaN.
