# Depuración de Data tras centralizar los originales

**Limpieza realizada con autorización del usuario.** Se enviaron a la Papelera de Windows los cuatro paquetes de A y B (913.356.019 bytes, 871,04 MiB) y 17 carpetas vacías. La carpeta de magnificación de sub02 quedó vacía tras retirar su temporal. La Papelera quedó sin vaciar. Se conservaron las ocho carpetas principales y el grupo C. El SHA-256 de `resultados/EncuentaFinal.rar` coincide antes y después.

Antes de retirar los paquetes se compararon sus 245 archivos internos byte por byte con los sueltos. Después se comprobaron los conteos y tamaños por colección, los 166 enlaces físicos nuevos y el inventario de entradas. No quedaron carpetas vacías en Data. Durante el proceso se observaron cambios independientes en `resultados/CamaraPropia/`, por lo que la huella global de metadatos cambió. El desglose siguiente recoge la revisión previa.

Las rutas de las tablas parten de [Data](../Data/). Las cantidades corresponden al contenido lógico de los archivos. El ahorro local efectivo depende de OneDrive y del sistema de archivos.

## A · Primera selección, 114,33 MiB

| Archivo que se podría retirar | MiB | Qué debe permanecer |
|---|---:|---|
| `Mediciones3.rar` | 111,92 | Los 112 archivos de [Mediciones3/](../Data/Mediciones3/). El comparador MATLAB busca allí su CSV. |
| `resultados/EncuentaFinal/Sinteticos_AB/Sinteticos_AB.rar` | 2,41 | Los 24 archivos de las subcarpetas de color y vibración de [Sinteticos_AB/](../Data/resultados/EncuentaFinal/Sinteticos_AB/). Conservar también los videos con códigos de la web. |

Los dos RAR se pueden omitir del trabajo local si ya no hace falta enviar o conservar esos paquetes exactos. Se verificaron 136 de 136 archivos.

## B · Paquetes originales del MIT, 756,72 MiB

| Archivo | MiB | Correspondencia |
|---|---:|---|
| `MIT/EVM_Wu_2012/vidmagSIGGRAPH2012.zip` | 147,84 | 28 de 28 archivos, incluida la presentación, en [EVM_Wu_2012/](../Data/MIT/EVM_Wu_2012/). |
| `MIT/PVM_Wadhwa_2013/PhaseBasedSIGGRAPH2013pres.zip` | 608,88 | 81 de 81 archivos en [PVM_Wadhwa_2013/](../Data/MIT/PVM_Wadhwa_2013/). Se descontó el prefijo interno `Presentation/`. |

Se puede conservar el material fuera de los ZIP sin perder ninguno de los archivos comparados. Mantener los ZIP si interesa documentar o distribuir el paquete descargado tal cual. El [script del traslado histórico](../Codex/organizar_videos.ps1) menciona ambos nombres. La migración ya se hizo.

## C · Decisión sobre la entrega anterior de la encuesta, 471,34 MiB

`resultados/EncuentaFinal.rar` contiene 591 archivos. De ellos, 590 coinciden byte por byte con sus rutas en [EncuentaFinal/](../Data/resultados/EncuentaFinal/). Las 46 líneas de la versión archivada de [LEEME_WEB.md](../Data/resultados/EncuentaFinal/LEEME_WEB.md) están en la versión actual, que añade ocho líneas después del título. Incluyen indicaciones de sustitución de estímulos, licencias y metodología. Conservar el RAR si documenta una entrega que deba reproducirse exactamente. Solo si se descarta esa necesidad, A + B + C sumarían **1,31 GiB**.

## Directorios sin archivos

Hay **16 directorios vacíos** y otro que contiene únicamente uno de ellos. Se pueden retirar de dentro hacia fuera si siguen vacíos. No aportan ahorro apreciable. Los scripts de generación crean las rutas de salida cuando hacen falta.

| Rutas en `resultados/` | Alcance |
|---|---|
| `CASME_evaluacion_10/sub02/EP01_11f/magnificacion/tp240dff0e_98ad_4781_88ce_e54cb5f11a5f/` | Único temporal vacío de esa secuencia. Al retirarlo también quedaría vacía la carpeta `magnificacion/` de sub02. |
| `CASME_evaluacion_10/<sujeto>/<secuencia>/magnificacion/` | Nueve carpetas vacías en sub03, sub05, sub06, sub09, sub10, sub16, sub17, sub18 y sub25. [Creación de la salida](../Data/resultados/CASME_evaluacion_10/procesar_lote.m#L15). Preservar los directorios de sujetos y secuencias. |
| `Comparativos_64/control/` | Vacía. [generar.py](../Data/resultados/Comparativos_64/generar.py#L72) prepara este destino. |
| `Evaluacion_global/` | Solo sus cinco subdirectorios vacíos `asf_local/`, `casme_facial/`, `evm_local/`, `mediciones/` y `sensibilidad/`. [evaluar.m](../Data/resultados/Evaluacion_global/evaluar.m#L12) crea las salidas. Mantener el inventario, los protocolos y los programas. |

## Qué queda fuera de la limpieza

| Conservar | Motivo comprobado |
|---|---|
| `Originales/` y los dos inventarios CSV | De las 219 filas con archivo, 190 están disponibles y 29 por revisar. Las 219 rutas coinciden con sus fuentes por identificador y tamaño. V01 sigue ausente. Hay además 52 accesos anteriores, 24 referencias de PVMHC y 17 videos de [CamaraPropia](../Data/Originales/CamaraPropia/) aún sin inventariar. Cada uno de esos 17 tiene un solo enlace y ninguno tiene copia idéntica en Data. |
| `Dragonetti_2025/`, `UBFC-rPPG/` y `MIT/` salvo B | Los enlaces de los originales comparten almacenamiento con 18, 12 y 56 rutas de estas colecciones, respectivamente. Conservar señales, hojas de cálculo, scripts, documentos y referencias de los autores. |
| `Mediciones2.rar` y `MIT/Riesz_Wadhwa_2014/RieszPyramidICCP2014pres.zip` | No hay una carpeta equivalente completa. Para 106 de 126 entradas del RAR y 57 de 63 del ZIP no hay siquiera coincidencia de nombre y tamaño entre los archivos sueltos de Data. |
| `Mediciones3/` y `resultados/EncuentaFinal/` salvo los paquetes evaluados | [gui_comparacion_vm.m](../AlgorritmoVM/interfaz_y_evaluacion/gui_comparacion_vm.m#L6) abre [Comparacion_VM.csv](../Data/Mediciones3/AlgorritmoVM/Comparacion_VM.csv). Sus 24 filas remiten a ocho entradas existentes de la encuesta. Preservar las series y scripts de `Etapas/Internas/Temporales/`. |
| `Paneles/` y `resultados/Paneles_EVM/` | Fuentes RAW, TIFF, metadatos, MP4, resultados y mapas. [fuenteSulcaY16.m](../AlgorritmoVM/GestionProcesamiento/fuenteSulcaY16.m#L10) usa el lector de Sulca16 y los JSON de Frank_Sulca. [SulcaTres](../Data/resultados/Paneles_EVM/SulcaTres/tresSulca.m#L20) y [SulcaBloques](../Data/resultados/Paneles_EVM/SulcaBloques/comparar.py#L39) contrastan resultados con los mapas `.f32`. |
| `Tesis/` | [Desarrollo](../Desarrollo/ejecutar_comparacion.m#L27) y la [presentación](../presentaciones/resultados_tres_videos/verificar_fuentes.py#L63) consultan las rutas históricas. El visor utiliza también los resultados de Audio, Tesis2, Riesz y QA. |
| `resultados/web_mp4/`, el visor y los demás resultados | [Resultados.html](../Data/resultados/Resultados.html) cita las 287 vistas MP4. En 28 casos falta la ruta fuente que figura en [control.jsonl](../Data/resultados/web_mp4/control.jsonl). Dos corresponden a recortes CAMELOT disponibles en Originales. Para los demás conviene verificar la procedencia antes de intentar regenerar el visor. |

**Problema previo de reproducibilidad.** [El lector de Sulca16](../Data/resultados/Paneles_EVM/Sulca16/fuente.py#L13) consulta archivos RAR según [Secuencias.csv](../Data/Paneles/Sulca/Secuencias.csv). Ninguno de los once RAR allí citados aparece en su ruta prevista. [El preparador de Frank](../Data/resultados/Paneles_EVM/Frank_Sulca/preparar.py#L47) espera `Paneles/PV-Dataset.zip`, también ausente. Sí existen archivos sueltos de ambas colecciones. No se ha probado la reconstrucción de estos lotes desde ellos.

## Alcance de la comprobación

Al cierre, Data tenía 5.236 rutas de archivo en 461 subdirectorios. La suma por ruta fue de 115,18 GiB y la suma por identificador físico de 61,00 GiB, repartidos en 4.438 archivos distintos. La diferencia procede de enlaces físicos. Quitar una ruta mientras quede otro enlace no recupera los bytes del contenido.

Se encontraron 1.767 rutas de video, 978 archivos físicos y 942 contenidos distintos. El contraste de candidatos por tamaño, muestras y SHA-256 completo confirmó los [30 grupos de copias físicas](Verificacion_originales.md) con 36 copias adicionales (110,78 MiB). Sus rutas intervienen en el visor o en el inventario. No se incluyen en el ahorro propuesto.

La revisión cubrió metadatos, código, documentos, inventarios, visor e índices de los siete comprimidos. Se compararon en memoria los archivos de los cinco paquetes con correspondencia local completa por ruta, sin extraerlos a disco. No se ejecutaron MATLAB, experimentos ni compilaciones. Antes de una futura eliminación habrá que confirmar el grupo y revalidar los archivos, dado que la carpeta cambió durante esta revisión.
