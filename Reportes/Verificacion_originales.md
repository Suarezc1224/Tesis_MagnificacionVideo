# Cobertura de Data/Originales y duplicados de video

**Actualización tras centralizar los videos.** El [inventario vigente](../Data/inventario_originales.csv) reúne 190 entradas disponibles, 29 demostraciones por revisar y V01 pendiente. La [guía de selección](../Data/README.md) explica las rutas principales y los accesos anteriores. Se añadieron 166 enlaces físicos. En Data siguen existiendo 961 archivos físicos de video. Los recuentos de rutas y las referencias a la guía que siguen describen la revisión previa a la centralización.

## Estado anterior

**Hay 105 de las 106 entradas previstas.** Faltan `Originales/Sin_identificar/V01.mp4` y la ruta anterior `Sin_identificar/Grabaciones/V01.mp4`. El [inventario de originales](../Data/inventario_originales.csv) indica 29.338.214 bytes. No se encontró un video suelto con ese nombre o tamaño en el proyecto. Los cuatro resultados de V01 reducido en Tesis2 ya están procesados. La [guía de Data](../Data/README.md) y la ficha de V01 conservan una ubicación anterior que ya no está disponible en esta revisión.

## Cobertura de las ocho colecciones

Las 105 entradas presentes coinciden en tamaño con el inventario. Otras 24 rutas dentro de [Originales](../Data/Originales/) son comparaciones y resultados publicados de PVMHC. Los 129 videos son distintos entre sí.

| Colección | Presentes / previstas | Mismo archivo que en la ruta previa | Sin ruta previa disponible |
|---|---:|---:|---:|
| CAMELOT | 18 / 18 | 16 | 2 recortes |
| CASME | 10 / 10 | 10 | 0 |
| MIT | 27 / 27 | 27 | 0 |
| PVMHC | 4 / 4 | 0 | 4 descargados directamente |
| Paneles | 14 / 14 | 14 | 0 |
| Sin_identificar | 13 / 14 | 0 | 13 presentes |
| Sinteticos | 9 / 9 | 9 | 0 |
| UBFC-rPPG | 10 / 10 | 10 | 0 |
| **Total** | **105 / 106** | **86** | **19 presentes** |

Las 86 parejas de enlaces físicos NTFS comparten 14,02 GiB. Modificar el contenido mediante cualquiera de los dos nombres afecta al mismo archivo. Quitar una de las rutas no liberaría esos bytes y podría romper referencias. En las otras 19 entradas no se encontró otra ruta al mismo archivo dentro de Data. Esta comprobación no cubre enlaces fuera de Data.

## Entradas disponibles fuera de la selección

El inventario reúne videos de trabajo anteriores a la magnificación. En ocasiones usa fragmentos o conversiones. Para ampliar la selección conviene identificar cada variante por su origen y duración.

| Ubicación relativa a Data | Qué se encontró fuera de Originales |
|---|---|
| [Dragonetti_2025](../Data/Dragonetti_2025/) | Las tomas completas MVI_1977 y MVI_2009. CAMELOT conserva los dos recortes de 10 s. |
| [UBFC-rPPG](../Data/UBFC-rPPG/README.md) | Diez grabaciones completas y dos fragmentos de encuesta de 10 s. En Originales hay diez fragmentos de 15 s. |
| [CASME del sujeto 01](../Data/resultados/CASME/README.md) | Tres AVI de entrada a 200 fps de EP02_01f, EP03_02 y EP04_02. Son adicionales al lote de diez. Las versiones lentas a 25 fps se reservan para visualización. |
| [Paneles de Sulca](../Data/Paneles/Sulca/) | 32 rutas MP4 que corresponden a 23 archivos físicos. Las capturas fuente se conservan por separado. |
| [Frank y Sulca](../Data/resultados/Paneles_EVM/Frank_Sulca/Indice.csv) | 33 archivos Entrada.avi preparados para el ensayo. Son conversiones de trabajo y pueden representar las mismas tomas que otras versiones. |
| [EncuentaFinal](../Data/resultados/EncuentaFinal/) | 12 archivos físicos rotulados como originales en la encuesta, incluidos los [cuatro estímulos sintéticos](../Data/resultados/EncuentaFinal/Sinteticos_AB/Entrega_web.txt). |
| [MIT](../Data/MIT/) | El [inventario de evaluación](../Data/resultados/Evaluacion_global/inventario.csv) clasifica 29 rutas adicionales para procesar como MIT_demo. El nombre de una demostración por sí solo no acredita que sea una captura original. |

## Coincidencias exactas

Se revisaron 1.584 rutas de videos sueltos AVI, MOV, MP4 y WMV en Data, incluidos resultados. Se agruparon por volumen e identificador de archivo. Quedaron 961 archivos físicos y 925 contenidos distintos. Para archivos físicos distintos se descartaron tamaños diferentes y diferencias en cinco segmentos. Se confirmó cada coincidencia restante con SHA-256 completo. La tabla muestra el prefijo de cada hash. No se extrajeron comprimidos ni se compararon píxeles entre recodificaciones. Los RAW, TIFF y secuencias de imágenes quedan fuera del conteo.

**Solo los dos primeros grupos afectan a Originales** y suman 6,39 MiB de contenido repetido. En toda Data hay 30 grupos con 36 copias físicas adicionales y 110,78 MiB de redundancia lógica, incluidos esos dos grupos. Las rutas externas pueden ser necesarias para el visor, los experimentos y la documentación. Esta tabla registra coincidencias y no autoriza eliminaciones.

Cada número en la última columna corresponde a un archivo físico distinto. El signo igual une enlaces al mismo archivo. Las rutas son relativas a Data.

| Grupo | Archivos físicos | Bytes por archivo | SHA-256 inicial | Rutas |
|---:|---:|---:|---|---|
| 1 | 2 | 5.600.264 | `0dbc6fbe4623` | **1** `Originales/Sinteticos/Tesis3_QA_original.avi` = `Tesis/Tesis3_QA/ensayo_sintetico_7da5c8/original.avi`<br>**2** `Tesis/Tesis3_QA/ensayo_sintetico_83db82/original.avi` |
| 2 | 2 | 1.098.481 | `015513fd306f` | **1** `MIT/EVM_Wu_2012/OriginalSwingSet.wmv` = `Originales/MIT/Wu2012_OriginalSwingSet.wmv`<br>**2** `MIT/PVM_Wadhwa_2013/OriginalSwingSet.wmv` |
| 3 | 3 | 7.196.860 | `db64ad6c008f` | **1** `Tesis/Tesis2/video_2d_malla_EVM_Ideal.avi`<br>**2** `Tesis/Tesis2/EVM_results/video_2d_malla_EVM_20261116_173829_419.avi`<br>**3** `Tesis/Tesis2/EVM_results/video_2d_malla_EVM_20261116_174400_995.avi` |
| 4 | 2 | 10.992.192 | `9d3f98377015` | **1** `Tesis/Tesis2/Riesz_results/C0040_reducido_Riesz_alpha-15_flow-320_fhigh-370_fs-1000_20261117_001458_894.avi`<br>**2** `Tesis/Tesis2/Riesz_results/C0040_reducido_Riesz_alpha15_flow320_fhigh370_fs1000.avi` |
| 5 | 4 | 2.722.121 | `960eaef975b6` | **1** `MIT/Riesz_Wadhwa_2014/Algoritmos/Figure10Supplement.mp4`<br>**2** `MIT/Riesz_Wadhwa_2014/Tesis2/Figure10Supplement.mp4`<br>**3** `MIT/Riesz_Wadhwa_2014/Tesis3_Evaluacion/Figure10Supplement.mp4`<br>**4** `MIT/Riesz_Wadhwa_2014/Tesis3_Filtros/Figure10Supplement.mp4` |
| 6 | 2 | 7.841.322 | `c5362377f5f4` | **1** `Tesis/Tesis2/Phase_results/tp18c00b0f_6813_4dad_8c73_39c5b21d0e77_C0042_ligero_Phase_20261103_185559_305.avi`<br>**2** `Tesis/Tesis2/Phase_results/tp18c00b0f_6813_4dad_8c73_39c5b21d0e77_C0042_ligero_Phase_20261109_081232_997.avi` |
| 7 | 2 | 7.807.290 | `9de4de5c527e` | **1** `Tesis/Tesis2/Phase_results/tp18c00b0f_6813_4dad_8c73_39c5b21d0e77_C0042_ligero_Phase_20261103_183552_179.avi`<br>**2** `Tesis/Tesis2/Phase_results/tp18c00b0f_6813_4dad_8c73_39c5b21d0e77_C0042_ligero_Phase_20261109_081610_438.avi` |
| 8 | 2 | 6.723.182 | `9a873ad4ed00` | **1** `Tesis/Audio/Riesz_results/C0020_reducido_Riesz_alpha20_flow1_fhigh50_fs1000.avi`<br>**2** `Tesis/Audio/Riesz_results/C0020_reducido_Riesz_alpha20_flow1_fhigh50_fs1000_1.avi` |
| 9 | 2 | 5.814.938 | `8d1654085659` | **1** `Tesis/Tesis2/Phase_results/tp90061797_f77b_47aa_a685_a838f751e0a5_C0041_ligero_Phase_20261103_190440_294.avi`<br>**2** `Tesis/Tesis2/Phase_results/tp90061797_f77b_47aa_a685_a838f751e0a5_C0041_ligero_Phase_20261103_190440_638.avi` |
| 10 | 2 | 5.764.956 | `ca4003f283fa` | **1** `Tesis/Tesis2/Phase_results/tp90061797_f77b_47aa_a685_a838f751e0a5_C0041_ligero_Phase_20261103_185826_083.avi`<br>**2** `Tesis/Tesis2/Phase_results/tp90061797_f77b_47aa_a685_a838f751e0a5_C0041_ligero_Phase_20261103_191200_184.avi` |
| 11 | 2 | 5.600.264 | `6e2b7e5c1bf2` | **1** `Tesis/Tesis3_QA/ensayo_sintetico_7da5c8/ideal_ganancia5.avi`<br>**2** `Tesis/Tesis3_QA/ensayo_sintetico_83db82/ideal_ganancia5.avi` |
| 12 | 3 | 2.264.415 | `d97dbd9dd565` | **1** `resultados/web_mp4/6f13ab476d6d7dd2be1a.mp4`<br>**2** `resultados/web_mp4/79cfb9a97d99f8d7cab5.mp4`<br>**3** `resultados/web_mp4/ca50015f6264e107f413.mp4` |
| 13 | 4 | 1.465.477 | `8463887ecdf9` | **1** `MIT/Riesz_Wadhwa_2014/Algoritmos/RieszErrors.mp4`<br>**2** `MIT/Riesz_Wadhwa_2014/Tesis2/RieszErrors.mp4`<br>**3** `MIT/Riesz_Wadhwa_2014/Tesis3_Evaluacion/RieszErrors.mp4`<br>**4** `MIT/Riesz_Wadhwa_2014/Tesis3_Filtros/RieszErrors.mp4` |
| 14 | 2 | 3.930.345 | `a87fc92cd2f9` | **1** `resultados/web_mp4/54f29674330e633d683d.mp4`<br>**2** `resultados/web_mp4/64fcf6b228e3cdc3c906.mp4` |
| 15 | 2 | 3.495.010 | `149ac2b84c8f` | **1** `resultados/web_mp4/38826050de42378fcc7d.mp4`<br>**2** `resultados/web_mp4/fee0256f534dd1efbd45.mp4` |
| 16 | 2 | 3.424.464 | `7157b73bbcd0` | **1** `resultados/web_mp4/235c80dd2ff5e8a4025e.mp4`<br>**2** `resultados/web_mp4/b5fdfa2c8778c508a676.mp4` |
| 17 | 2 | 3.026.886 | `397eb79f161a` | **1** `resultados/web_mp4/3d78a52b88aa5d6a93b1.mp4`<br>**2** `resultados/web_mp4/a4d2d0fd30adf789f8fe.mp4` |
| 18 | 2 | 2.638.761 | `67085b265174` | **1** `resultados/web_mp4/5d6daf251b8add2d7de8.mp4`<br>**2** `resultados/web_mp4/ae48356046eac2d3f6a8.mp4` |
| 19 | 2 | 2.578.199 | `28302fb99111` | **1** `resultados/web_mp4/4766b5f7a469801c5411.mp4`<br>**2** `resultados/web_mp4/8eade49dd9bc880787b7.mp4` |
| 20 | 2 | 2.280.461 | `777cc79ad793` | **1** `resultados/web_mp4/814239bbc3db60c35b81.mp4`<br>**2** `resultados/web_mp4/816f49371e433a56a5d6.mp4` |
| 21 | 2 | 1.216.744 | `c7ce695709f5` | **1** `Tesis/Tesis2/Phase_results/video_2d_lissajous_Phase_20261116_155122_552.avi`<br>**2** `Tesis/Tesis2/Phase_results/video_2d_lissajous_Phase_20261116_160139_344.avi` |
| 22 | 2 | 1.104.350 | `16e349e9fbcb` | **1** `Tesis/Tesis2/EVM_results/video_2d_lissajous_EVM_20261116_163912_577.avi`<br>**2** `Tesis/Tesis2/EVM_results/video_2d_lissajous_EVM_20261116_164018_236.avi` |
| 23 | 2 | 1.022.887 | `f91a3b376241` | **1** `MIT/EVM_Wu_2012/MagSwingSet.wmv`<br>**2** `MIT/PVM_Wadhwa_2013/MagSwingSet.wmv` |
| 24 | 2 | 973.137 | `4ec3d879e7b7` | **1** `resultados/web_mp4/1442b9c085979789bcc6.mp4`<br>**2** `resultados/web_mp4/d7a140676cd101442f36.mp4` |
| 25 | 2 | 891.653 | `a7c8745b3419` | **1** `resultados/web_mp4/59828a9c64d4a4536601.mp4`<br>**2** `resultados/web_mp4/85511b36332f65ae39ff.mp4` |
| 26 | 2 | 432.930 | `40518c1f7cf7` | **1** `MIT/EVM_Wu_2012/applet_sine.mp4`<br>**2** `MIT/PVM_Wadhwa_2013/applet_sine.mp4` |
| 27 | 2 | 154.597 | `6e0d1e7b0dec` | **1** `resultados/web_mp4/afd0533fa30c5268b5ea.mp4`<br>**2** `resultados/web_mp4/f8d50f8d45370cef7ffb.mp4` |
| 28 | 2 | 154.242 | `1800e3fb0d4e` | **1** `resultados/web_mp4/4317d84ac13b854cafbf.mp4`<br>**2** `resultados/web_mp4/6a8492268b0b2d586e41.mp4` |
| 29 | 2 | 55.489 | `d53732ba1e44` | **1** `resultados/web_mp4/c764fb7bc343fcf6b69d.mp4`<br>**2** `resultados/web_mp4/ef45039c051951d3c55d.mp4` |
| 30 | 2 | 50.982 | `00d7f6d70fcb` | **1** `resultados/web_mp4/cf883bdb5ac90a25fe03.mp4`<br>**2** `resultados/web_mp4/fe2b13e90de840d77c86.mp4` |
