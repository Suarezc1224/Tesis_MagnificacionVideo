# Procesamiento y evaluación de videos en Tesis3

## Abrir las interfaces

Desde esta carpeta en MATLAB:

```matlab
iniciar_tesis3                 % Menú de procesamiento y análisis
iniciar_tesis3('Evaluacion')   % Procesar y registrar tiempo/recursos
iniciar_tesis3('Filtros')      % Procesar sin el registro CSV acumulativo
evaluar_videos                 % Evaluación independiente y gráficas
```

La interfaz de procesamiento también incluye **Evaluar videos y gráficas**.
Use MATLAB R2024a o una versión compatible y los toolboxes de imágenes y señales.
Las interfaces y los cálculos usan visión clásica y procesamiento de señales.

## Qué se añadió y corrigió

- Cabecera, pasos de trabajo, paneles con más espacio, mensajes de estado por
  pestaña y acceso al evaluador.
- Bloqueo de controles durante el procesamiento y el guardado, para conservar
  la correspondencia entre parámetros, video y metadatos.
- **Phase-Based + GDGIF**, con radio de fila y regularización configurables.
  Se filtra la imagen real de detalle después de sumar las orientaciones de
  cada escala; la ventana impar y los bordes por repetición son adaptaciones
  declaradas de Yang y Jiang (2024), DOI `10.1016/j.ymssp.2024.111429`.
- Máscara FFT ideal conjugada simétrica; cortes Butterworth normalizados a
  Nyquist; conversión de los cortes de la diferencia IIR de fase; FIR simétrico
  completo; conservación de cuadros en las rutinas EVM.
- Correspondencia exacta de cuadros en EVM ideal y límite inferior cero para
  las ganancias por escala, incluyendo el control `alpha=0`. Las rutinas expuestas
  usan Motion JPEG AVI con calidad 95; la etiqueta implica otra codificación.
- Propagación Jerk-Aware con la misma orientación entre escalas y separación
  correcta por octava. La ROI Handheld se expresa en píxeles de la fuente.
- Banda de parámetros añadida debajo del contenido, acompañada por JSON.
- Eliminación del estimador de movimiento basado en RMS de diferencias de
  luminancia del registro de calidad anterior. La calidad se calcula con ROI
  y una magnitud elegida explícitamente en el evaluador dedicado.

Las dos versiones comparten las mismas implementaciones de los filtros. Sus
interfaces mantienen la diferencia de registro de recursos. El código original
de `Tesis2` y los resultados históricos de la tesis conservan su configuración.
Las nuevas corridas se identifican como `2026.11-classical`; hay que calibrarlas
de nuevo antes de compararlas con corridas archivadas de otra versión.

## Guardar una corrida de magnificación

1. Seleccione un video en una de las tres familias base.
2. Verifique **fs de captura**. En cámara lenta puede diferir del FPS del AVI.
3. Configure el método y procese. La salida permanece en una carpeta temporal.
4. Revise la vista previa y pulse **Guardar resultado**.
5. Conserve juntos el AVI y el JSON del mismo nombre.

Los resultados se guardan en la carpeta `resultados` de la versión seleccionada.
El nombre identifica la configuración; si excede una longitud segura se acorta,
mientras que el JSON conserva la etiqueta y los parámetros completos. El JSON
incluye resolución útil, captura/reproducción, cuadros y tiempo de procesamiento.
La versión Evaluacion añade RAM/CPU observadas cuando la API del sistema permite
leerlas. El tiempo excluye la segunda codificación para la etiqueta y el análisis.
Incluye el procesamiento, la escritura temporal y los callbacks de progreso;
mantenga esas condiciones al comparar corridas y documente las repeticiones.

La banda de texto está fuera de la imagen útil: el evaluador usa `contentHeight`
y `contentWidth` del JSON para excluirla. Cambie el nombre de ambos archivos
conjuntamente si necesita renombrar un resultado.

## Protocolo de evaluación objetiva

1. Seleccione el **original** y agregue una o varias salidas del mismo ensayo.
2. Si tiene una salida **ideal de magnificación**, selecciónela como referencia.
   El original no se considera automáticamente una salida ideal.
3. Declare fs, ROI, eje X/Y o intensidad, banda de búsqueda y ventana temporal.
   Utilice la misma ROI, estimador y configuración para todas las salidas.
4. Ajuste el límite de desplazamiento a la escena. El registro requiere margen
   interior y contraste en el eje elegido; no es un rastreador de objetos con
   deformación arbitraria, rotación u oclusiones.
5. Declare `f0` si la conoce. El valor cero busca un pico de la entrada y utiliza
   esa frecuencia de ajuste para todas las salidas. La búsqueda de cada pico
   espectral se informa separadamente.
6. Si una salida comienza después del primer cuadro original, declare su desfase
   entero en la tabla. Se usa la intersección de cuadros y no se alinean las
   señales automáticamente por correlación.
7. Pulse **Analizar videos**, revise las advertencias y las gráficas, y después
   **Exportar datos y gráficas**.

La unidad de movimiento es píxel si el factor de calibración es uno. Para usar
unidades físicas necesita una calibración externa válida para la geometría del
ensayo. En modo intensidad se informa luminancia normalizada, sin conversión a
desplazamiento.

## Cómo se calculan las señales y las gráficas

El registro axial ajusta `I_m(x + d*e,n) = g*T(x) + c`, con signo, interpolación
bilineal y ajuste fotométrico de ganancia/fondo. Se usa como plantilla la ROI del
primer cuadro original. El residuo indica cuánto se aparta el cuadro del modelo
de traslación; un desplazamiento que alcance el límite de búsqueda requiere
revisión. Una ROI plana o un problema de apertura numéricamente ambiguo se rechaza.

| Gráfica | Metodología | Para qué sirve |
| --- | --- | --- |
| Señales | Magnitud elegida frente al tiempo de captura | Examinar amplitud, forma y desfase |
| Espectros | Eliminar media/tendencia, aplicar Hann y normalizar amplitud unilateral | Comprobar frecuencia objetivo, componentes ajenas y armónicos |
| Ganancia y fase | Ajustar seno/coseno, constante y tendencia a un `f0` común | Comparar amplificación efectiva y desfase |
| Referencia ideal | RMSE/SNR de señal y SSIM de luminancia | Comparar contra el objetivo conocido |
| Diagnóstico | Residuo espacial, píxeles extremos y THD de 2f0/3f0 | Reconocer deformación, saturación y errores del estimador |
| Rendimiento | Tiempo/FPS y razón tiempo de procesamiento/duración de captura del JSON | Relacionar calidad con costo computacional |
| Espacio-tiempo | Perfil medio de ROI por cuadro, escala de intensidad común | Ver continuidad, trazas y bordes duplicados |

La FFT es de amplitud, no de densidad espectral de potencia. Su separación de
bins es `fs/N`; la interpolación de un pico no aumenta la resolución física.
El pico necesita contraste espectral de al menos tres respecto al fondo; es una
regla operativa, no una prueba estadística de detección. Se advierte cuando la
ventana contiene menos de tres ciclos.

`SNRFitDB` describe fundamental/residuo del ajuste sinusoidal y no es una SNR
física del sensor. `SNRReferenceDB` compara contra la señal ideal. `FrameRMSE`
se expresa en intensidad normalizada y `RMSEReference` en unidades de la señal.
Sin referencia, SSIM y métricas de referencia quedan como NaN. La THD parcial
solo usa armónicos 2 y 3 por debajo de Nyquist. Los extremos de intensidad pueden
ser zonas naturalmente negras o blancas, por lo que no son por sí solos un error.

El programa no certifica tiempo real a partir de FPS promedio: se necesitarían
causalidad y latencia máxima por cuadro. Los métodos FFT y los que usan todo el
bloque son offline. La RAM de los callbacks es un máximo observado del proceso,
no un pico garantizado del algoritmo.

Si la salida coincide exactamente con la referencia, el error nulo produce
`SNRReferenceDB = Inf`. Se distingue de una métrica no disponible (`NaN`).
Comparar una referencia consigo misma comprueba consistencia interna; la
exactitud física requiere además contrastar la trayectoria con una verdad conocida.

## Exportación y reproducibilidad

Cada exportación crea una carpeta nueva con:

- `resumen.csv`, `senales.csv` y `evaluacion.mat`.
- `configuracion.json` con opciones, procedencia, SHA256 y advertencias.
- Siete familias de gráficas, cada una en PNG y PDF.
- `METODOLOGIA.txt`, con el procedimiento y el significado de las gráficas.

Para comparaciones científicas se separa la calibración de la evaluación final,
se iguala la ganancia observada cuando se compara calidad y se conserva un control
original para cada complemento. Las barras de una corrida son descriptivas; las
repeticiones y la evaluación de incertidumbre se diseñan antes de atribuir una
superioridad general a un método.

## Pruebas incluidas

```matlab
probar_tesis3
```

Las pruebas verifican frecuencia/amplitud/fase, signo del registro, rechazo de
ROI plana, video sintético con ganancia conocida, referencia opcional, simetría
ideal/FIR, coeficiente IIR, conservación de constantes por GDGIF, pirámides,
etiqueta sin recorte, metadatos y exportación. Generan archivos temporales.
El lote corto verifica las ocho rutas expuestas sin GDGIF, la conservación de
cuadros y los controles EVM sin amplificación; GDGIF tiene una prueba completa
separada. Los marcadores de éxito y el alcance de las pruebas están registrados
en [VALIDACION.md](VALIDACION.md).
El botón **Generar ensayo sintético** permite guardar un ejemplo analítico para
revisarlo manualmente; no representa resultados medidos de los algoritmos.

## Correspondencia con la tesis

Las ecuaciones están incluidas desde `03_Capitulo3_Metodologia.tex` mediante:

- `Metodologia/filtros_complementarios_tesis3.tex`.
- `Metodologia/programa_evaluacion_graficas.tex`.

Se usan `I`, `L_s`, `S_(s,theta)`, `A_(s,theta)`, `phi_(s,theta)`, `alpha`, `fs`
y `Omega` con la definición del marco teórico. La comparación principal mantiene
EVM/PVM/Riesz; GDGIF, BVMF, Jerk-Aware y Handheld se identifican como complementos.
Las implementaciones adaptadas requieren validación experimental antes de
presentarlas como reproducciones o mejoras demostradas de los artículos.

Fuentes: Yang y Jiang (2024), DOI `10.1016/j.ymssp.2024.111429`;
[butter](https://www.mathworks.com/help/signal/ref/butter.html),
[fir1](https://www.mathworks.com/help/signal/ref/fir1.html) y
[ssim](https://www.mathworks.com/help/images/ref/ssim.html).
