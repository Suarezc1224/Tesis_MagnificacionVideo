# Revisión de la carpeta de tesis · 14 de diciembre de 2026

Para `Data/`, consultar la [revisión posterior a la centralización](Revision_depuracion_Data.md). Las rutas y tamaños de Data que figuran a continuación son históricos.

**Recomiendo limitar la primera limpieza al grupo A.** Son 1.279 archivos que suman 37,06 MiB y 30 carpetas de trabajo vacías. Se conservan todos los directorios principales. El grupo B permite recuperar otros 37,93 MiB si se decide prescindir de revisiones y auxiliares. Ninguna eliminación está autorizada ni se ha ejecutado.

El inventario previo a este informe abarcó 72.284 archivos en 1.108 subdirectorios, incluidos los ocultos e ignorados, con 32,55 GiB de tamaño lógico. Se excluyeron los tres directorios internos `.git`. La enumeración terminó sin errores. Los tamaños son lógicos y el espacio liberado en disco o en OneDrive puede variar.

## A · Candidatos de bajo riesgo

Rutas relativas a la raíz. Las extensiones entre llaves enumeran las únicas variantes incluidas. Los grupos se refieren a los archivos existentes en la fecha del inventario. Cerrar los programas que los generan y revalidar la selección antes de cualquier limpieza.

| ID | Selección | Archivos | Motivo y condición |
|---|---|---:|---|
| A1 | Solo los `.pyc` dentro de los 129 directorios `__pycache__` de `tmp/python-plot/`, más `Herramientas/Audio/__pycache__/` y `Reportes/diseno_estructura_real/__pycache__/` | 1.258 | 29,59 MiB. Cada uno tiene su fuente `.py`. Las 131 carpetas solo contienen caché y se pueden retirar si quedan vacías. Conservar el entorno y sus bibliotecas. |
| A2 | En `TT_Overleaft/`, los archivos `CRE3114.tmp`, `CRE358D.tmp`, `CRE41FE.tmp` y `CRE5D4F.tmp` | 4 | Son idénticos por SHA-256 a `CRE204B.tmp`. Conservar este último porque contiene texto LaTeX distinto de `main.tex`. |
| A3 | `presentaciones/build/avance_magnificacion.pdf` y `presentaciones/resultados_tres_videos/.chart-data-FFOLwg/candidate.pptx` | 2 | 6,82 MiB. SHA-256 idéntico a los entregables [PDF](../presentaciones/avance_magnificacion.pdf) y [PPTX](../presentaciones/resultados_tres_videos/salida/resultados_tres_videos.pptx), respectivamente. Mantener los dos entregables y volver a comprobar la igualdad antes de retirar los duplicados. |
| A4 | `TT_Overleaft/sections/00_Portada.log`, `TT_Overleaft/sections/01_Capitulo1_Generalidades.log` y `TT_Overleaft/main.synctex(busy)` | 3 | Registros de compilación de capítulos y marcador vacío. Este último solo con el editor cerrado, sin compilación activa y si sigue vacío. |
| A5 | `Desarrollo/desarrollo_comparacion.{aux,log,out,toc}` | 4 | Auxiliares del informe LaTeX. Mantener el PDF, los archivos de MATLAB y todos los demás registros del ensayo. |
| A6 | `presentaciones/build/avance_magnificacion.{aux,bbl,blg,log,nav,out,snm,toc}` | 8 | [compilar.ps1](../presentaciones/compilar.ps1) genera los auxiliares con XeLaTeX y BibTeX. Se mantienen los fuentes, la bibliografía y el PDF final. |

En `Desarrollo/datos/` hay además 30 directorios vacíos cuyos nombres empiezan por `temporal_video_`. [ejecutar_comparacion.m](../Desarrollo/ejecutar_comparacion.m#L41) los crea si hacen falta. Solo se proponen si continúan vacíos. De los otros diez directorios vacíos, se aconseja conservar las rutas de datos, resultados y preferencias. El temporal vacío `Data/resultados/CASME_evaluacion_10/sub02/EP01_11f/magnificacion/tp240dff0e_98ad_4781_88ce_e54cb5f11a5f/` queda fuera de A para mantener intacto el lote.

## B · Prescindibles si se acepta perder el historial de revisión indicado

Son 220 archivos adicionales. La revisión estática no detectó que los necesiten el programa actual ni el cuerpo de la tesis. Las capturas pueden documentar estados anteriores que ya no se podrían reconstruir exactamente.

| ID | Selección y límites | Archivos | MiB |
|---|---|---:|---:|
| B1 | `TT_Overleaft/main.{aux,blg,lof,log,lot,out,toc}`. Están modificados en Git. Retirarlos solo si se va a hacer una compilación completa con BibTeX y varias pasadas de XeLaTeX. Mantener `main.bbl`, que se lee en la compilación y cuyo procesamiento automático está desactivado en `main.tcp`. | 7 | 0,18 |
| B2 | Resto de `presentaciones/build/` tras A. Incluye `prueba_rutas.*`, `compilacion_*.txt` y `revision/`. El PDF de prueba es distinto del entregable. Junto con A3 y A6 se cubre todo ese directorio de compilación. | 49 | 9,22 |
| B3 | Solo los PNG directamente en `tmp/pdfs/anotaciones-marco/`, `tmp/pdfs/borradores-tesis/` y `tmp/pdfs/desarrollo/`. Mantener los scripts y los recursos científicos. El script `contactos.py` usa las capturas `final-*.png` para hacer hojas de contacto. | 81 | 19,26 |
| B4 | En `tmp/tesis3_latex/`, únicamente las extensiones `.png`, `.txt`, `.aux`, `.blg`, `.lof`, `.log`, `.lot`, `.out` y `.toc`. Conservar los dos PDF y sus dos BBL históricos. | 38 | 3,78 |
| B5 | `tmp/metodo_gf_20261210/` y `tmp/metodo_rendimiento_revision/`. Solo contienen capturas de revisión y salidas de compilación. | 8 | 1,16 |
| B6 | En `presentaciones/resultados_tres_videos/.build/`, solo los PNG, los dos PPTX intermedios y el archivo NDJSON. Conservar los JSON de verificación y el manifiesto. La revisión del render compara las imágenes intermedias. | 31 | 4,30 |
| B7 | Seis JSON en las cinco carpetas `.chart-data-*` de `presentaciones/resultados_tres_videos/`. Prescindir de ellos implica perder instantáneas y referencias de gráficos. | 6 | 0,02 |

**Total de A y B** — 1.499 archivos, 78.636.573 bytes (74,99 MiB, calculados antes de redondear cada fila). Git rastrea 1.227 archivos de A y 126 de B. Retirarlos produciría bajas visibles en el repositorio. Eliminar archivos locales tampoco reduce el historial de Git.

## C · Archivos grandes que conviene conservar

`Data/` ocupa 31,92 GiB, el 98,06 % del total. Se consultaron los índices de los ZIP sin extraer archivos. Tres paquetes suman **7,11 GiB** y tienen correspondencia por nombre relativo y tamaño con los archivos sueltos. Falta comprobar íntegramente el contenido y decidir si se puede prescindir de los paquetes de distribución originales. Por eso quedan excluidos del ahorro recomendado.

| Paquete | Correspondencia observada |
|---|---|
| `Data/CASME_II/CASME2_RAW.zip` | 65.128 de 65.128 archivos en `CASME2_RAW/CASME2-RAW/`. [prepararCASME.m](../Herramientas/ProcessCasme/prepararCASME.m#L19) usa el árbol extraído. |
| `Data/MIT/EVM_Wu_2012/vidmagSIGGRAPH2012.zip` | 28 de 28 archivos en el directorio del paquete. |
| `Data/MIT/PVM_Wadhwa_2013/PhaseBasedSIGGRAPH2013pres.zip` | 81 de 81 archivos en el directorio del paquete al descontar el prefijo interno `Presentation/`. |

Conservar `CASME2_RAW_selected.zip`. Sus 17.124 entradas coinciden por ruta de sujeto y secuencia, tamaño y CRC con un subconjunto del ZIP RAW. El paquete identifica la selección. Mantener también `Cropped.zip`, `CASME2_Compressed video.zip` y `RieszPyramidICCP2014pres.zip`, sin correspondencia completa en sus carpetas. Los cuatro `RieszPyrSupplemental.zip` de las versiones de MATLAB coinciden por SHA-256 y están documentados en cada distribución. Dos pertenecen a repositorios anidados.

## Qué conservar en la raíz

| Ruta | Dependencia o evidencia |
|---|---|
| [AlgorritmoVM](../AlgorritmoVM/README.md) | Versión integrada `AlgorritmoVM-1`. [iniciar_vm.m](../AlgorritmoVM/iniciar_vm.m) y [configurar_vm.m](../AlgorritmoVM/interfaz_y_evaluacion/configurar_vm.m) resuelven las 15 rutas locales. La GUI alterna las dos bibliotecas de pirámides. Las cuatro funciones de `utilidades_vidmag/Util/` coinciden con auxiliares locales, pero la guía las conserva como referencia y ocupan menos de 2 KiB. Los 280 archivos están sin seguimiento en Git. |
| `Tesis2/` y `Desarrollo/` | El [capítulo de desarrollo](../TT_Overleaft/sections/Desarrollo/borrador_desarrollo.tex#L6) identifica esas implementaciones. [rutas_funciones.txt](../Desarrollo/datos/rutas_funciones.txt) y los scripts históricos las vinculan a mediciones, tablas y presentaciones. |
| `Tesis3/` y `Algoritmos/` | Origen de métodos, validaciones, licencias y documentación. [El avance](../presentaciones/avance_magnificacion.tex#L50) cita Tesis3. [La clasificación de videos](../Evaluacion_Videos/README.md) remite a Algoritmos. `Tesis3/Evaluacion` y `Tesis3/Filtros` tienen cambios propios y 211 y 202 archivos sin seguimiento en sus respectivos directorios `codigo/`. |
| `TT_Overleaft/` | Desde [main.tex](../TT_Overleaft/main.tex) se resolvieron 23 fuentes TeX contando la principal, 18 PDF de figuras, cuatro PNG, la bibliografía y el estilo. Mantener también el PDF final, el proyecto del editor, el glosario y el material editable. `sections/Apendices.tex` está comentado y requiere revisión editorial. |
| `tmp/` | [Los generadores](../TT_Overleaft/figures/articulos/generar_conceptos_takeda.py#L11) usan `python-plot/`. [extraer_figuras.py](../TT_Overleaft/figures/articulos/extraer_figuras.py#L42) usa `pdfs/figuras_cientificas/fuentes/`. Preservar también código previo, registros de validación, preferencias MATLAB y resultados de prueba. Se observaron archivos `.p12` y `.pem` en preferencias, cuatro rastreados por Git. No se leyó su contenido. Revisarlos por separado antes de compartir el repositorio. |
| `Data/`, `Herramientas/`, `Evaluacion_Videos/` | Originales, anotaciones, generadores, resultados, encuesta y clasificación. La [encuesta](../Data/resultados/encuesta/README.md) conserva las variantes usadas para seleccionar los estímulos. Los 139 accesos directos son enlaces, no copias de los videos. |
| `Referencias/`, `Reportes/`, `presentaciones/`, `output/` | Literatura, diseños, informes y entregables. `output/` contiene un DOCX, un PDF y tres recursos de escenarios. Mantener las fuentes, los datos y las versiones finales de ambas presentaciones. |
| `.git/`, `.agents/`, `.codex/`, `Codex/`, `AGENTS.md`, `.gitignore`, `README.md` | Historial, configuración, instrucciones y documentación. Evitar la limpieza global de elementos sin seguimiento o ignorados. |

**Alcance de la verificación.** Se contrastaron metadatos, Git, rutas de código, inclusiones LaTeX, índices de comprimidos y hashes de duplicados concretos. No se ejecutaron MATLAB, experimentos ni compilaciones. No se hizo una comparación binaria masiva de datasets ni se probaron flujos externos al proyecto. Antes de retirar cualquier archivo se necesita autorización específica y una nueva comprobación de las rutas, cambios y procesos activos.
