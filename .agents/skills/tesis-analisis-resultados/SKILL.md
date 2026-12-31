---
name: tesis-analisis-resultados
description: Interpretar métricas, figuras y registros existentes de magnificación de esta tesis y comprobar procedencia, unidades, controles y comparabilidad sin regenerar ensayos ni atribuir eficacia a pruebas de funcionamiento.
---

# Análisis de resultados existentes

## Activación y herramientas

Usar para interpretar o validar conclusiones basadas en CSV/JSON, figuras e informes del proyecto. Herramientas: lectura acotada y cálculos pequeños con herramientas disponibles. Un nuevo procesamiento de video requiere un encargo que lo autorice.

Consultar [contexto](../../../Codex/CONTEXTO.md) y el protocolo correspondiente: `Desarrollo/LEEME.txt` o `Tesis3/documentacion/EVALUACION_Y_FILTROS.md`.

Cuando el análisis se destine al texto de la tesis o a sus figuras, aplicar la [guía de redacción](../../../Codex/ESTILO_TESIS.md). Presentar las condiciones de comparación, interpretar las diferencias decisivas y delimitar la conclusión según la evidencia comprobada.

## Procedimiento

1. Fijar la pregunta y localizar el registro original; tablas editoriales de tesis/presentación no son nuevas corridas. Leer columnas/metadatos y muestras antes de cargar archivos grandes.
2. Identificar versión, original, salida, referencia ideal, fs de captura, ROI/eje, unidades, ventana, alineación, parámetros y controles. Si falta información, marcarla pendiente en vez de suponerla.
3. Separar alpha nominal, ganancia del filtro y ganancia medida en AVI decodificado. No equiparar desplazamiento de barra/rectángulo con intensidad de círculo. Excluir etiquetas mediante contentHeight/contentWidth cuando corresponda.
4. Comprobar estimador/ROI comunes, frecuencia común de ajuste, intervalos comparables y ganancia observada calibrada al comparar calidad. No mezclar el histórico con `2026.11-classical` sin calibración específica.
5. Interpretar NaN como no disponible e Inf según definición de error. Una referencia comparada consigo misma es consistencia interna, no calidad de magnificación; el original no es automáticamente una salida ideal.
6. Distinguir SNR de ajuste y respecto a referencia, FFT de amplitud y PSD, separación fs/N e interpolación de pico. Revisar residuo, saturación, THD y límites del registro axial. No inferir milímetros sin calibración válida.
7. Separar descripción de una corrida de inferencia con repeticiones/incertidumbre. FPS promedio no certifica tiempo real; pruebas cortas o sintéticas no prueban superioridad general. Rastrear cada cifra a archivo, fila/columna y operación.

## Restricciones y resultado esperado

No editar evidencia original, inventar mediciones, copiar medios/resultados, instalar herramientas ni ejecutar ensayos. Si se solicita una tabla derivada, conservar referencia y transformación sin duplicar el registro completo. Entregar interpretación con procedencia, unidades, comparaciones válidas y vacíos de evidencia. Actualizar contexto sólo cuando la conclusión cambie el estado del proyecto.
