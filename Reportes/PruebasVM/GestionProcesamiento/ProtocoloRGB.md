# Protocolo previo de equivalencia por bloques RGB

Comparar en MATLAB R2024a el estado local de AlgorritmoVM previo al cambio de gestión de memoria con la nueva ejecución forzada por bloques. Las modificaciones numéricas ya presentes en la tesis se mantienen. No se compara con el MIT.

- Antes de editar los motores registrar SHA-256 del RGB decodificado en orden de cuadro, conteo, resolución y fps. Repetir con las mismas entradas, parámetros y codificación Motion JPEG AVI Q95. Conservar solo los registros. Trabajar en un directorio temporal por ejecución.
- Sintético RGB de 49 cuadros a 24 fps, 80 × 96, movimiento subpíxel y modulación cromática, 1,5–2,5 Hz. Ensayar los siete filtros de movimiento, ideal de I/Q e intensidad Y en las tres familias. Incluir guiado y GDGIF. Repetir movimiento en 100 cuadros del recorte nativo 96 × 96 de CAMELOT MVI_1977 y color en 90 cuadros de UBFC_05 del protocolo de comparación real. Recortes temporales sin pérdida, sin retener imágenes.
- Movimiento con α = 5, λc = 16, croma 0,1, r1 = 0,4 y r2 = 0,05, PVM octava con σ = 2, Riesz σ = 2. Color con α = 4. Procesar con la frecuencia del AVI. Los métodos que ya trabajan cuadro a cuadro conservan sus estados.
- Forzar bloques pequeños y finales parciales. Comparar también la ruta en memoria con la de bloques cuadro a cuadro, todos los canales y bordes incluidos. Exigir 0 diferencias de RGB decodificado, mismo tamaño, fps y número de cuadros. Comprobar operaciones del almacén con datos reales y complejos, continuidad de las series al filtrar, liberación tras errores y selección automática. Correr las pruebas de filtros de referencia y el lote de la interfaz.
- Es una prueba de equivalencia funcional, no de eficacia, pico de RAM ni velocidad. Informar cualquier diferencia o limitación observada. No modificar registros anteriores, videos originales ni Overleaf.

## Control automático y selección temporal

Generar un AVI RGB temporal de 320 × 240 y 60 cuadros a 24 fps. Verificar que EVM ideal pase a disco automáticamente con la estimación de 562,5 MiB frente al umbral de 512 MiB como máximo. Comparar con RAM, usando captura de 48 Hz y banda de 3 a 5 Hz. Verificar en PVM una selección de los cuadros 3 a 21, a escala 0,25 con atenuación de otras frecuencias y bloques forzados de 4 MiB. Exigir identidad del RGB decodificado por cuadro respecto a RAM en cada caso. Verificar que no queden temporales del almacén tras finalizar.

## Diagnóstico si hay diferencias

Aislar los operadores de color en memoria con volúmenes deterministas de precisión simple. Comparar las transformadas por cuadro y por varias páginas, amplitudes, proyección temporal, cocientes y reconstrucción. Corregir la causa y repetir el caso afectado. Para los complementos de intensidad de EVM comparar directamente con la función previa por volumen, respetando la normalización global.
