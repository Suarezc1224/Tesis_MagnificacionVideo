# Arquitectura y mapa de rutas

Todas las rutas son relativas a la raíz del proyecto.

| Ruta | Función y advertencia |
| --- | --- |
| [Reportes/PruebasVM/](../Reportes/PruebasVM/README.md) | Pruebas de operadores, interfaz, Riesz, PVM y procesamiento Y16 y RGB. Los MEX originales se cargan solo en las comparaciones de referencia. |
| [AlgorritmoVM/GestionProcesamiento/](../AlgorritmoVM/GestionProcesamiento/README.md) | El procesador y el comparador cargan la subcarpeta RGB para planificar la memoria y trabajar con series temporales completas en disco. El módulo monocromático Y16 se mantiene independiente. |
| `Algoritmos/` | Implementaciones MATLAB EVM, Riesz y vidmag con herramientas de pirámides; antecedentes, no una versión intercambiable automáticamente con Tesis3 |
| `Tesis2/` | GUI y algoritmos usados por el desarrollo histórico; videos de resultados trasladados a `Data/Tesis/Tesis2/` |
| `Desarrollo/` | Fuentes del lote comparativo histórico, diagnóstico/medición, figuras, datos y documento independiente; videos y marcadores en `Data/Tesis/Desarrollo/` |
| `Tesis3/` | Iniciador, dos interfaces de procesamiento y evaluación objetiva |
| `AlgorritmoVM/` | Carpeta unificada de depuración. `iniciar_vm` abre el procesador con todos los filtros y registro de rendimiento. `iniciar_vm('evaluar')` abre el evaluador y `iniciar_vm('comparar')` abre la comparación sincronizada con costos en [Mediciones1](../Data/Mediciones1/AlgorritmoVM/). Los algoritmos están en `EVM/`, `PVM/` y `Riesz/`, copias independientes de matlabPyrTools en EVM y PVM y auxiliares locales por familia y la interfaz y el análisis en `interfaz_y_evaluacion/`, las utilidades de referencia en `utilidades_vidmag/Util/` y los resultados del procesador habitual se guardan en `resultados/`. |
| `Data/` | Los 543 videos sueltos existentes, agrupados en CASME_II, MIT, Dragonetti_2025, Tesis y Sin_identificar. Guía en `Data/README.md`; correspondencia anterior/actual en `Data/inventario_videos.csv`. El anterior `FOLDERS/` está completo en `Data/Dragonetti_2025/FOLDERS/` |
| `Evaluacion_Videos/inventario.json` | Clasificación previa con rutas al original; los accesos directos son Windows. Un archivo clasificado no está validado científicamente por ello |
| `Herramientas/VideosSinteticos/` | Generadores de entradas analíticas; ejecutarlos puede reemplazar videos existentes |
| `Herramientas/Audio/`, `Herramientas/ProcessCasme/` | Apoyo a excitación/adquisición y tratamiento de CASME; consultar el procedimiento específico antes de usar |
| `TT_Overleaft/main.tex` | Entrada de la tesis; `sections/` capítulos y fragmentos; `Bibliografia.bib` biblioteca central |
| `Referencias/`, `Reportes/` | Literatura, informes y revisiones documentales |
| `presentaciones/` | Beamer y datos/figuras ya preparados para el avance; no usar sus copias editoriales como nuevas mediciones |
| `output/`, `tmp/` | Salidas/recursos temporales preexistentes; no borrar ni analizar masivamente |
| `AGENTS.md`, `Codex/`, `.agents/skills/`, `.codex/agents/` | Instrucciones, conocimiento y procedimientos de Codex |

## Flujo de Tesis3

`iniciar_tesis3.m` selecciona Filtros, Evaluacion o Analisis. Añade al principio del path el `codigo/` elegido e invoca `gui_magnification.m`; el modo Analisis abre `evaluar_videos.m`. Cerrar la GUI previa y comprobar resolución de funciones al cambiar de versión, pues comparten nombres.

En cada versión: `codigo/gui_magnification.m` coordina parámetros y procesamiento; `vidmag-master/` aporta magnificación lineal/fase y pirámides; `Riesz_Matlab/` la representación Riesz; `methods/` los complementos. `writeLabeledVideo.m` y metadatos asociados conservan la región útil al añadir la banda de parámetros.

El procesamiento prepara una salida temporal. Guardar conserva AVI+JSON bajo `resultados/` de la versión elegida. Evaluacion añade el registro de rendimiento a `resultados/Resultados_Evaluacion/Evaluacion_Algoritmos_Magnificacion.csv` y Excel opcional. Las métricas de calidad requieren el evaluador independiente: original + salidas + referencia ideal opcional + ROI/configuración → señales, resumen, MAT/JSON y siete familias de figuras.

Localizar las funciones del evaluador dentro de `Tesis3/Evaluacion/codigo/` mediante `rg --files` si se trabaja allí; no asumir que está íntegramente en el pequeño lanzador superior. El registro de parámetros debe viajar con el resultado; no separar o renombrar sólo uno de AVI/JSON.

## Flujo histórico y documento científico

`Desarrollo/ejecutar_comparacion.m` usa fuentes de Tesis2 y entradas existentes de `Data/Tesis/Sinteticos/`. Los scripts de diagnóstico, inspección y medición conservan datos y figuras en Desarrollo; los videos y marcadores están en `Data/Tesis/Desarrollo/`. Las rutas históricas de tablas, logs y PDFs se resuelven mediante el inventario de Data. `desarrollo_comparacion.tex` es el informe independiente. Estos archivos corresponden al ensayo histórico.

El [documento principal](../TT_Overleaft/main.tex) incluye Introducción, Marco teórico, Estado del arte, Metodología, Resultados y Conclusiones y recomendaciones. En [Metodología](../TT_Overleaft/sections/03_Capitulo3_Metodologia.tex), `borrador_metodologia.tex` integra la [arquitectura](../TT_Overleaft/sections/Desarrollo/arquitectura_interfaz.tex) y la [implementación en MATLAB](../TT_Overleaft/sections/Metodologia/implementacion_matlab.tex). Se mantienen los apartados de filtros, evaluación objetiva y subjetiva, y rendimiento. [Resultados](../TT_Overleaft/sections/04_Capitulo4_Resultados.tex) presenta la [interfaz de MATLAB y sus tres capturas](../TT_Overleaft/sections/Resultados/interfaz_matlab.tex), las [mediciones de las cuatro escenas sintéticas](../TT_Overleaft/sections/Desarrollo/borrador_desarrollo.tex) y los tiempos de las ocho escenas de Mediciones3. La carpeta `sections/Desarrollo` contiene fragmentos activos y archivos históricos. Para identificar los incluidos, seguir las llamadas `\input`. Los apéndices siguen inactivos.

## Límites de Git

El [alcance de Git](DECISIONES.md#alcance-de-git--2026-12-31) permite compartir el contexto de Codex. Los enlaces a datos y resultados locales requieren acceso a los originales. El índice raíz ya no contiene los gitlinks de `Tesis3/Evaluacion` ni `Tesis3/Filtros`. Si están disponibles, conservar sus cambios y tratarlos como repositorios independientes.
