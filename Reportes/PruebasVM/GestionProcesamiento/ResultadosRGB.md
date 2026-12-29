# Equivalencia de la gestión de memoria RGB

En MATLAB R2024a se verificaron 30 casos y 1 950 cuadros de salida. En todos los casos el RGB decodificado coincidió con el registro previo a la modificación y con la ejecución de control. Se cotejaron 49 397 760 valores de canal. Se conservaron la resolución, el número de cuadros y los FPS. Los resultados corresponden a la implementación de AlgorritmoVM de la tesis.

[Verificación final](verificacionFinalRGB.csv) · [Referencia anterior](antesRGB.csv) · [Protocolo](ProtocoloRGB.md) · [Guía del módulo](../../../AlgorritmoVM/GestionProcesamiento/README.md)

| Entrada | Casos | Cuadros por caso | Cuadros cotejados | Valores RGB distintos | Máxima diferencia absoluta |
| --- | ---: | ---: | ---: | ---: | ---: |
| Sintética, 96 × 80 a 24 fps | 20 | 49 | 980 | 0 | 0 |
| CAMELOT MVI_1977, 96 × 96 a 25 fps | 7 | 100 | 700 | 0 | 0 |
| UBFC_05, 96 × 96 a 29,7333 fps | 3 | 90 | 270 | 0 | 0 |

Ambas ejecuciones finales de MATLAB terminaron con código 0. Quedaron cero archivos `.vmrgb` en el directorio temporal al finalizar.

El código [probarBloquesRGB](probarBloquesRGB.m) registra una huella del RGB decodificado en orden temporal. Para cada caso final comprueba esa huella contra el registro inicial y compara cada valor de cada canal con el control en RAM o en flujo continuo. Se decodifican ambos AVI Motion JPEG de calidad 95 antes de la comparación. Los campos `Diferencias` y `Maximo` comparan las dos ejecuciones actuales y `IgualPrevio` contrasta la huella anterior. Los archivos de video se generaron en carpetas temporales. La columna `Ejecucion` indica la modalidad efectiva.

## Cobertura

- En 23 casos se forzó el intercambio con el disco. Las cuotas de 16 KiB en la entrada sintética y 64 KiB en las reales se eligieron para ejercitar bloques pequeños. El último bloque admite menos series. Las filas de fase de PVM se mantienen completas, aunque excedan la cuota solicitada.
- Los 7 controles restantes usaron los motores que ya trabajaban cuadro a cuadro. Incluyen EVM Butterworth e IIR y Riesz Butterworth. Sus estados persisten hasta el fin del video.
- El movimiento incluyó EVM ideal, diferencia de Butterworth y diferencia de IIR, PVM FIR Hamming y las dos diferencias recursivas, y Riesz Butterworth pasabanda. La prueba sintética incluyó además intensidad Y, crominancia I/Q, guiado en movimiento y color y GDGIF de PVM. Las tres comparaciones UBFC usaron I/Q.
- El [control de activación automática](probarAutoRGB.m) verificó en EVM el paso a disco con 60 cuadros de 320 × 240 a 24 fps, usando 48 Hz de captura. En PVM se comprobó una selección de 19 cuadros con escala 0,25 y atenuación activada. En ambos casos el RGB coincidió con RAM. Estos 79 cuadros son adicionales a los 1 950 de la tabla.
- [Pruebas del almacén y de la interfaz](probarMemoriaRGB.m). Pasaron la lectura y escritura compleja en precisión simple y doble, la liberación ante una interrupción controlada, la detección de espacio insuficiente y la selección por pestaña. BVMF y Jerk-Aware de intensidad EVM coincidieron con el cálculo por volumen antes de codificar. También pasaron los selectores de referencia y el lote de los tres métodos en movimiento y color.

## Incidencia corregida durante la prueba

La [primera ejecución](equivalenciaRGB.csv) detectó 180 valores distintos, de hasta dos niveles de 8 bits, en PVM de intensidad sintética. El [diagnóstico](diagnosticoColorRGB.m) aisló el redondeo de las transformadas espaciales de una página frente a varias en MATLAB R2024a. Se mantuvo la FFT espacial multipágina, agrupando por parejas y dejando tres planos al final si el total es impar. Así se evitó un último plano aislado. La [repetición de los cuatro casos de PVM](colorPVMcorregido.csv) y la verificación final confirmaron la corrección. El incremento anterior a la codificación también coincidió exactamente en los tres volúmenes deterministas del diagnóstico con dos tamaños de bloque.

## Reproducción

Ejecutar desde la raíz del proyecto en MATLAB R2024a. Elegir una ruta libre para la medición. El programa rechaza un CSV de salida existente.

```matlab
addpath('Reportes/PruebasVM')
configurar_pruebas_vm
probarMemoriaRGB
testFiltrosInterfaz
testFiltrosComunes
probarAutoRGB
diagnosticoColorRGB
origen = 'Reportes/PruebasVM/GestionProcesamiento/antesRGB.csv';
tabla = probarBloquesRGB([tempname '.csv'],origen);
```

## Límites

El resultado acredita igualdad de los cuadros decodificados en las ventanas y parámetros comprobados. El muestreo temporal se conserva porque cada posición espacial usa todos los cuadros. Las FFT mantienen su eje temporal y los filtros recursivos conservan su inicialización. La cuantización de salida puede ocultar diferencias internas. El diagnóstico de coma flotante solo cubre los operadores y volúmenes indicados.

Los complementos de movimiento PVM Bilateral, Jerk-Aware y Handheld usan motores propios en RAM y quedan fuera de la comparación por bloques. La extensión RGB es independiente de Y16. No se midieron ahorros de RAM, velocidad, latencia ni costo de disco en grabaciones largas o de alta resolución. Para evaluar rendimiento hay que separar las ejecuciones en RAM, las que usan disco y el procesamiento cuadro a cuadro.
