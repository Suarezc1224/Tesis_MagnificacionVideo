# EVM y PVM en cuatro grabaciones reales con compresión igualada

[Gráficas interactivas](Comparacion.html) · [42 mediciones](mediciones.csv) · [Protocolo y regiones](PROTOCOLO.md) · [Pruebas del filtro](regresion.csv) · [Máscara en videos reales](cortes.csv)

**Resultado principal.** El filtro ideal de EVM incluye ahora ambos límites de la banda. En las dos tomas estructurales el error de desplazamiento de EVM ideal disminuyó alrededor de 0,5 % frente al código de los autores. En PVM, la ventaja nominal de los filtros recursivos se explica por la conversión de sus parámetros. Los dos participantes de la prueba de color dieron resultados diferentes.

## Qué se corrigió

[ideal_bandpassing.m](../../../../AlgorritmoVM/EVM/ideal_bandpassing.m) usa el índice entero común a cada pareja conjugada y transforma los cortes en límites inclusivos con una tolerancia de ocho espaciados de coma flotante. La corrección evita que una frecuencia exactamente sobre el corte quede fuera por redondeo. Se conserva la dimensión temporal al invertir la permutación, incluso si la pila contiene un único canal. No se modificó el filtro independiente de la modalidad Color.

- Los [siete casos de regresión](probar_cortes.m) con seno y coseno, longitudes pares e impares, tres posiciones del eje temporal y una pila de un canal dieron un error máximo menor que 3,1 × 10⁻¹³. En el caso de 1200 muestras a 24 Hz se incluyen los índices 90 y 150 y sus conjugados, equivalentes a 1,8 y 3 Hz. Se conservan las frecuencias inmediatamente externas fuera de la banda.
- En M1977 la máscara anterior de la tesis eliminaba 2,2 Hz y retenía solo una componente conjugada de 3,8 Hz. La corrección recuperó los índices 22, 212 y 228. La norma de la diferencia entre las pilas filtradas fue el 15,00 % de la norma corregida en los niveles intermedios de luminancia. En M2009 el cambio fue cero. [Prueba aislada](aislar_cortes.m).
- Ese 15 % mide el cambio de coeficientes antes de amplificar. No es una mejora porcentual de calidad del video. En la prueba aislada se detectó la incompatibilidad de dimensiones de un solo canal y se verificó que la solución conserva exactamente el resultado de la permutación anterior para las pilas de tres canales usadas al procesar el video.

## Igualdad de condiciones

Se usaron dos tomas de [CAMELOT](https://zenodo.org/records/15119038) y dos fragmentos de [UBFC-rPPG](https://sites.google.com/view/ybenezeth/ubfcrppg). En cada caso se trabajó sobre el mismo recorte de 96 × 96 a resolución nativa, sin cambios de velocidad ni complementos. La selección se hizo a partir de las entradas, antes de revisar las salidas. La comparación se limita a estas regiones y ventanas.

Se ejecutaron las implementaciones de referencia de [Wu et al. (2012)](https://people.csail.mit.edu/mrub/evm/) y [Wadhwa et al. (2013)](https://people.csail.mit.edu/nwadhwa/phase-video/) cotejadas en [la comparación anterior](../README.md). Para igualar la escritura se ajustó únicamente la calidad del escritor EVM de los autores en memoria y se usó el escritor PVM que difiere solo en la calidad predeterminada. Los archivos de referencia quedaron intactos.

**42 registros, 11 564 cuadros de salida.** Hay 28 salidas nominales, seis controles de parámetros equivalentes, cuatro de identidad y cuatro de recodificación. Se verificó la igualdad del RGB de los recortes sin compresión y de las tablas de cuantización de cada cuadro frente al control de la escena. Todas las salidas usaron Motion JPEG AVI con calidad 95 desde la primera escritura. Solo se conservan las mediciones, sin exportar imágenes de participantes ni duplicar los medios.

## Movimiento

La referencia operativa conserva la entrada medida y añade cinco veces su componente en banda. Se compara la señal temporal en una ventana de 215 cuadros comunes. El valor esperado de ganancia en banda es 6×. El RMSE está en píxeles, Δ es el cambio respecto al código de referencia y las flechas van de los autores a la tesis. La última columna es el RMS de la modificación introducida fuera de banda.

| Toma | Filtro | RMSE autores | RMSE tesis | Δ RMSE | Ganancia (×) | Fuera de banda (px) |
|---|---|---:|---:|---:|---:|---:|
| M1977 | EVM Ideal | 0,44336 | 0,44101 | -0,53 % | 1,033 → 1,059 | 0,0040 → 0,0041 |
| M1977 | EVM Butterworth | 0,44381 | 0,44370 | -0,02 % | 1,028 → 1,029 | 0,0042 → 0,0041 |
| M1977 | EVM IIR | 0,44242 | 0,44227 | -0,03 % | 1,043 → 1,045 | 0,0058 → 0,0057 |
| M1977 | PVM FIR | 0,40657 | 0,40663 | 0,01 % | 3,016 → 3,015 | 0,1540 → 0,1539 |
| M1977 | PVM Butterworth | 0,37775 | 0,32010 | -15,26 % | 1,975 → 2,461 | 0,0473 → 0,0508 |
| M1977 | PVM IIR | 0,42222 | 0,34472 | -18,36 % | 1,351 → 2,193 | 0,0267 → 0,0435 |
| M2009 | EVM Ideal | 0,28463 | 0,28305 | -0,55 % | 0,995 → 1,023 | 0,0032 → 0,0033 |
| M2009 | EVM Butterworth | 0,28482 | 0,28500 | 0,06 % | 0,992 → 0,989 | 0,0032 → 0,0034 |
| M2009 | EVM IIR | 0,28441 | 0,28443 | 0,01 % | 0,999 → 0,999 | 0,0034 → 0,0034 |
| M2009 | PVM FIR | 0,17875 | 0,17898 | 0,13 % | 8,344 → 8,348 | 0,1083 → 0,1084 |
| M2009 | PVM Butterworth | 0,23981 | 0,19881 | -17,10 % | 1,918 → 2,534 | 0,0238 → 0,0255 |
| M2009 | PVM IIR | 0,25911 | 0,22566 | -12,91 % | 1,504 → 2,066 | 0,0286 → 0,0195 |

**EVM.** La ganancia medida se mantuvo cerca de 1×. La mejora de RMSE es pequeña y el efecto observado depende de la textura, la escala y la regla de amplificación. Con α = 0 el error del ideal bajó de 0,00925 a 0,00510 px en M1977 y de 0,00814 a 0,00352 px en M2009. Esos valores finales coinciden con la sola recodificación. El ideal de referencia escribió 239 cuadros y los dos recursivos 240 de 250. La tesis conservó los 250. La diferencia entre motores incluye los cambios de alineación y longitud, incluso cuando la máscara nueva y la anterior de la tesis coinciden.

**PVM.** Al ajustar los argumentos de la referencia para aplicar los mismos cortes efectivos, los cuatro contrastes recursivos reprodujeron el RMSE, la ganancia, el desfase y el cambio fuera de banda de la tesis a la precisión del registro. Por ejemplo, en M1977 el RMSE de Butterworth fue 0,37775 px con la entrada nominal y 0,32010 px tanto con los argumentos equivalentes como con AlgorritmoVM. El aporte es la parametrización en Hz. Las diferencias de FIR fueron de menos del 0,13 % en RMSE. Todos los PVM conservaron los 250 cuadros.

Los máximos de la ventana común fueron 3,023 y 4,186 Hz en todos los casos de movimiento. La resolución de la DFT es de 0,1163 Hz. No se alcanzaron los límites de búsqueda del desplazamiento. En PVM FIR, la correlación mínima de la plantilla fue aproximadamente 0,54. La ganancia de 8,35× de M2009 debe interpretarse con cautela por la deformación de los perfiles y la limitada precisión del registro. No se dispone de una trayectoria física ideal calibrada. La referencia matemática favorece al filtro rectangular.

## Color

La señal medida fue G − R en una mejilla, en niveles de 8 bits. El objetivo de amplitud es 5× en banda. El pulsioxímetro ofrece una frecuencia de referencia para el fragmento completo. Las columnas con flecha comparan autores y tesis.

| Caso | PPG Hz | Entrada Hz | Pico de salida Hz | Ganancia (×) | RMSE en niveles | Fuera de banda |
|---|---:|---:|---:|---:|---:|---:|
| U05 | 1,60 | 1,680 | 1,607 → 1,680 | 2,553 → 3,844 | 0,4516 → 0,3288 | 0,2456 → 0,2623 |
| U11 | 2,00 | 1,976 | 1,976 → 1,976 | 3,300 → 2,905 | 0,3453 → 0,3757 | 0,2502 → 0,2506 |

En U05 disminuyó el error de amplitud y forma de la señal frente al objetivo en un 27,19 %. El pico del código original quedó más cerca del PPG, con una diferencia entre salidas de un intervalo espectral. En U11 el RMSE aumentó un 8,81 % y ambas versiones dieron el mismo pico. Las dos ventanas habían sido seleccionadas por detectabilidad. El código de referencia procesa YIQ y la tesis selecciona I/Q. No corresponde atribuir esos cambios a la corrección de la máscara laplaciana ni inferir precisión clínica.

## Alcance para la tesis

> En cuatro grabaciones reales, bajo igual cuantización MJPEG, se compararon las implementaciones distribuidas por los autores con las adaptaciones del proyecto. La corrección de los cortes de la máscara ideal aseguró la inclusión de las frecuencias límite. En las dos escenas estructurales la reducción del RMSE del motor EVM ideal fue inferior al 0,6 %. En PVM, las diferencias observadas para Butterworth e IIR desaparecieron en las métricas evaluadas al equiparar los argumentos efectivos de las implementaciones. En color, la variación del error dependió de la grabación. Estos resultados describen los fragmentos analizados y no establecen superioridad general.

Todas las cifras son mediciones de este proyecto. Los tiempos son de una ejecución por ruta con E/S, sin calentamiento ni repeticiones controladas. La comparación no cubre Riesz ni color sobre PVM porque no se dispone de un motor de referencia completo equivalente en las distribuciones utilizadas.

## Reproducción

En MATLAB R2024a, con esta carpeta como directorio actual y las fuentes en su ubicación original, los siguientes comandos guardan un ensayo nuevo en una carpeta temporal distinta.

```matlab
destino = tempname;
mkdir(destino);
writetable(probar_cortes(),fullfile(destino,'regresion.csv'));
writetable(seleccionar_regiones(),fullfile(destino,'seleccion.csv'));
comparar_reales(destino);
aislar_cortes(destino);
```

El [programa de comparación](comparar_reales.m) tiene las regiones fijadas para mantener la comparabilidad. La selección independiente las permite auditar. Si se interrumpe una corrida, se puede retomar con el mismo destino y el mismo protocolo. El HTML resume los resultados de esta ejecución.
