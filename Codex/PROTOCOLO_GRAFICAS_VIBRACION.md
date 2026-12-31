# Verificación acotada de gráficas sin sensores — 2026-12-10

Encargo: completar las gráficas del evaluador vigente de AlgorritmoVM para comparar original y salidas EVM/PVM/Riesz sin sensores físicos. Se conservan señales temporales, FFT de amplitud y ganancia/fase; se añaden comparación de amplitud/frecuencia, PSD Welch y espectrogramas con escala común.

La referencia de las diferencias de frecuencia es el pico del video original. No se presenta como error frente a un sensor físico ni como identificación de modos. No se incorporan MAC, aceleración por derivación ni resultados de Dragonetti como mediciones propias. Intensidad conserva sus unidades y no se interpreta como desplazamiento.

Verificación funcional autorizada por el encargo de implementación: MATLAB R2024a, funciones locales de AlgorritmoVM. Señales deterministas en memoria, sin VideoReader/VideoWriter, adquisición, magnificación, simulación estructural ni nuevos archivos de datos científicos. Casos: sinusoides con ganancia conocida, cambio de frecuencia, señal nula/constante, longitud mínima y longitudes pares/impares. La densidad unilateral se contrasta con pwelch y su integral con la potencia ponderada de los segmentos; se revisan frecuencia, ganancia, unidades y valores no disponibles.

La ventana Welch será Hann periódica, con longitud potencia de dos no mayor que un cuarto de la señal (mínimo ocho muestras), 50 % de solapamiento y FFT de igual longitud, sin relleno con ceros. Se elimina media y tendencia global antes de segmentar, como en la FFT existente. La resolución de Welch fs/L se informa aparte de fs/N. El espectrograma usa exactamente los mismos segmentos y una escala común de PSD para todos los videos.

Se construirán informes de prueba en memoria con los campos que utiliza la GUI, se comprobará la generación de las diez familias y se exportarán únicamente vistas de prueba PNG/PDF y tablas pequeñas de esos informes a un destino temporal nuevo dentro del workspace. Los videos que puedan figurar como procedencia serán referencias de lectura; no se copian ni se decodifican. Los artefactos nuevos se conservan para inspección, sin borrar recursos existentes. Se revisará visualmente la legibilidad de las tres familias nuevas. No ejecutar probar_vm ni las pruebas que generan videos.

Criterio de cierre: cálculos contrastados, diez gráficas disponibles en el selector y exportación, tablas con trazabilidad, referencias ideales opcionales conservadas y límites claramente descritos. Una prueba funcional no demuestra eficacia experimental.
