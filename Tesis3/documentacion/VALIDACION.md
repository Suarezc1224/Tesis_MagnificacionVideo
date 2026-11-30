# Verificación de Tesis3 — 29 de noviembre de 2026

## Entorno y resultados

Se ejecutaron pruebas con MATLAB R2024a y se compiló la tesis mediante XeLaTeX
y BibTeX. Los archivos de prueba se generaron con funciones analíticas; no se
utilizaron redes neuronales ni se sustituyeron las mediciones históricas.

| Comprobación | Resultado |
| --- | --- |
| Frecuencia, amplitud y fase de una señal de 2 Hz | Pasó |
| Registro con desplazamientos de +0.35 y −0.35 px | Conserva el signo; error menor que 0.05 px en la prueba |
| ROI plana y ajuste ambiguo | Rechazo explícito |
| Lote con control original y salida ideal | Dos filas y ganancias correspondientes |
| Referencia opcional y error nulo | NaN cuando falta referencia; SNR infinita cuando el error es exactamente cero |
| Máscara ideal, FIR simétrico y conversión IIR | Pasó |
| GDGIF sobre una imagen constante | Conservación exacta |
| Construcción de cuatro tipos de pirámide | Pasó |
| EVM Ideal, Butterworth e IIR | Conservan 30 cuadros de 64×64; control alpha=0 con ganancia de movimiento próxima a uno |
| Phase-Based, Riesz, BVMF, Jerk-Aware y Handheld | Conservan 30 cuadros de 64×64 en el clip corto |
| Phase-Based + GDGIF | Procesa 150 cuadros y conserva resolución |
| Banda de parámetros y metadatos JSON | Conservan toda la región de imagen y permiten excluir la etiqueta |
| Exportación CSV/MAT/JSON y siete figuras PNG/PDF | Pasó |
| Interfaces Filtros, Evaluacion y evaluador objetivo | Construcción y capturas revisadas |
| Ecuaciones, citas y referencias nuevas de metodología | Compilación y revisión visual |

Marcadores producidos por las pruebas:

```text
TESIS3_EVALUATION_TESTS_PASSED
PROCESSING_METHOD_1_PASSED ... PROCESSING_METHOD_8_PASSED
TESIS3_PROCESSING_SMOKE_PASSED
TESIS3_ALL_TESTS_PASSED
GUI_Filtros_PASSED
GUI_Evaluacion_PASSED
GUI_EVALUATOR_PASSED
FINAL_EXPORT_VERIFIED
```

## Ejemplo analítico del evaluador

Para la traslación de 0.4 px a 2 Hz y la salida ideal de 2 px, el programa midió
aproximadamente 1.9989 px en la salida y una ganancia de 4.979, con frecuencia
dominante de 2 Hz. La resolución espectral es 0.2 Hz. La diferencia respecto al
factor analítico cinco incluye la cuantización e interpolación del estimador.
Los errores nulos del CSV corresponden a comparar la salida ideal consigo misma.
No representan la calidad de un algoritmo de magnificación.

Las capturas y gráficas de ejemplo están en `previews/`. El CSV
`previews/verificacion_sintetica.csv` conserva los números sin inventar tiempos
de procesamiento ni recursos: para ese ejemplo son NaN.

## Alcance de la verificación

Estas pruebas verifican consistencia numérica, rutas de ejecución, interfaces y
exportación. La eficacia de GDGIF y de los demás complementos debe medirse con
secuencias reales, controles, ganancias calibradas y repeticiones. El registro
axial presupone traslación local y no resuelve movimiento arbitrario de objetos.
Las mediciones de FPS promedio no certifican latencia ni tiempo real.

Las modificaciones de filtros pertenecen a Tesis3 y se identifican con la versión
`2026.11-classical`. Las tablas archivadas de otra implementación requieren una
nueva calibración antes de mezclarse con corridas de esta versión.

Para repetir la verificación integrada desde MATLAB:

```matlab
probar_tesis3
```
