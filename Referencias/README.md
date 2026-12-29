# Referencias de magnificación de video

[Algoritmos base](01_Algoritmos_base/) · [Complementos](02_Complementos/) · **[Paneles solares](03_Paneles_solares/README.md)** · [Estado del arte](04_Estado_del_arte/) · [Vibraciones](05_Vibraciones_y_estructuras/) · [Consulta](06_Consulta/)

Las claves corresponden a las 43 referencias citadas en los capítulos incluidos por [main.tex](../TT_Overleaft/main.tex) al 18 de diciembre de 2026. Para citar, use la clave de [Bibliografia.bib](../TT_Overleaft/Bibliografia.bib). Las fuentes de los ensayos que aún carecen de clave se indican por separado. Los enlaces a `Algoritmos` y `Data` requieren el proyecto local.

## Traducciones al español

Las diez traducciones iniciales incluyen 49 resaltados con notas de lectura. El **amarillo** identifica el método y sus parámetros, el **verde** señala resultados de los autores y el **naranja** marca limitaciones o riesgos de artefactos. Abra el panel de comentarios del lector de PDF para recorrer los pasajes. Los resultados corresponden a los artículos, no a ensayos de la tesis.

- **Riesz para movimiento y color** · Fontanari y Oliveira. [Traducción al español](02_Complementos/Espanol/2021_Fontanari_Oliveira_Riesz_ES.pdf) · [Prepublicación original](02_Complementos/2021_Fontanari_Oliveira_Riesz.pdf) · [Fuente UFRGS, página 7 del PDF](https://www.inf.ufrgs.br/~oliveira/pubs_files/MCM_Riesz/Fontanari_Oliveira_Simultaneous_Motion_and_Intensity_Magnification_low_res.pdf#page=7). El año del archivo corresponde a la prepublicación. La sección 5 empieza en la página impresa 8.

- **Algoritmos base** · [EVM](01_Algoritmos_base/Espanol/2012_Wu_EVM_ES.pdf) · [PVM](01_Algoritmos_base/Espanol/2013_Wadhwa_PVM_ES.pdf) · [Riesz](01_Algoritmos_base/Espanol/2014_Wadhwa_Riesz_ES.pdf)
- **Complementos** · [Guided Filter 2010](02_Complementos/Espanol/2010_He_Guided_Filter_ECCV_ES.pdf) · [Guided Filter 2013](02_Complementos/Espanol/2013_He_Guided_Filter_TPAMI_ES.pdf) · [Jerk-Aware](02_Complementos/Espanol/2018_Takeda_Jerk_Aware_ES.pdf) · [BVMF](02_Complementos/Espanol/2022_Takeda_BVMF_ES.pdf) · [GDGIF](02_Complementos/Espanol/2024_Yang_Jiang_GDGIF_ES.pdf) · [Handheld](02_Complementos/Espanol/2026_Zang_Handheld_RGOMP_ES.pdf)
- **Paneles solares** · [Electroluminiscencia y EVM](03_Paneles_solares/Espanol/2026_Perez-Dawn_EVM_Electroluminiscencia_en_celdas_de_silicio_ES.pdf)

Los PDF con sufijo `_ES` son traducciones automáticas de consulta con revisión parcial de terminología, texto y maquetación. Conservan la paginación y las dimensiones de los originales. Se tradujeron también pies de figura, encabezados de tablas y rótulos de gráficos. Las referencias conservan los títulos publicados. Algunos textos integrados en imágenes y fragmentos técnicos siguen en inglés. Para citar o interpretar símbolos, fórmulas y valores, consulte la misma página del original enlazado a continuación.

## 01 · Algoritmos base

| Familia | Artículo original en PDF | Clave BibTeX | Implementación de trabajo |
|---|---|---|---|
| **EVM** · Intensidad | [Wu et al. (2012). Eulerian Video Magnification for Revealing Subtle Changes in the World](01_Algoritmos_base/2012_Wu_EVM.pdf) | [`wu2012eulerian`](https://doi.org/10.1145/2185520.2185561) | [EVM](../AlgorritmoVM/EVM/) |
| **PVM** · Fase | [Wadhwa et al. (2013). Phase-Based Video Motion Processing](01_Algoritmos_base/2013_Wadhwa_PVM.pdf) | [`wadhwa2013phase`](https://doi.org/10.1145/2461912.2461966) | [phaseAmplify.m](../AlgorritmoVM/PVM/phaseAmplify.m) |
| **Riesz** · Fase con pirámide de Riesz | [Wadhwa et al. (2014). Riesz Pyramids for Fast Phase-Based Video Magnification](01_Algoritmos_base/2014_Wadhwa_Riesz.pdf) | [`wadhwa2014riesz`](https://doi.org/10.1109/ICCPHOT.2014.6831820) | [rieszMagnifyVideo.m](../AlgorritmoVM/Riesz/rieszMagnifyVideo.m) |

La [interfaz MATLAB](../AlgorritmoVM/README.md) reúne las tres familias. Para consultar el código de partida y los materiales de los autores, siga estos enlaces.

- **EVM** · [Proyecto MIT](https://people.csail.mit.edu/mrub/evm/) y [paquete MATLAB de referencia](../Algoritmos/EVM_Matlab/README.txt).
- **PVM** · [Proyecto MIT](https://people.csail.mit.edu/nwadhwa/phase-video/) y [adaptación no oficial para Octave](../Algoritmos/vidmag-master/README.md).
- **Riesz** · [Proyecto MIT](https://people.csail.mit.edu/nwadhwa/riesz-pyramid/), [pseudocódigo](../Algoritmos/Riesz_Matlab/docs/pseudocode.pdf), [representación con cuaterniones](../Algoritmos/Riesz_Matlab/docs/quaternionMM.pdf) y [alcance de la integración local](../Algoritmos/Riesz_Matlab/README.md).

## 02 · Complementos

| Método | Publicación en PDF | Clave BibTeX | Código MATLAB |
|---|---|---|---|
| Guided Filter 2D | He, Sun y Tang. [ECCV 2010](02_Complementos/2010_He_Guided_Filter_ECCV.pdf) y [TPAMI 2013](02_Complementos/2013_He_Guided_Filter_TPAMI.pdf) | [`he2010guided`](https://doi.org/10.1007/978-3-642-15549-9_1) y [`he2013guided`](https://doi.org/10.1109/TPAMI.2012.213) | [EVM](../AlgorritmoVM/EVM/private/vmmGuidedFilter2D.m), [PVM](../AlgorritmoVM/PVM/metodos/common/vmmGuidedFilter2D.m) y [Riesz](../AlgorritmoVM/Riesz/private/vmmGuidedFilter2D.m) |
| Jerk-Aware | [Takeda et al. (2018)](02_Complementos/2018_Takeda_Jerk_Aware.pdf) | [`takeda2018jerk`](https://openaccess.thecvf.com/content_cvpr_2018/papers/Takeda_Jerk-Aware_Video_Acceleration_CVPR_2018_paper.pdf) | [Aceleración](../AlgorritmoVM/PVM/metodos/jerk_aware_acceleration/jerkAwareVideoAccelerationMagnification.m) |
| Bilateral Video Magnification Filter (BVMF) | [Takeda et al. (2022)](02_Complementos/2022_Takeda_BVMF.pdf) | [`takeda2022bilateral`](https://openaccess.thecvf.com/content/CVPR2022/papers/Takeda_Bilateral_Video_Magnification_Filter_CVPR_2022_paper.pdf) | [Filtrado bilateral](../AlgorritmoVM/PVM/metodos/bilateral_magnification/bilateralVideoMagnification.m) |
| GDGIF por escala | [Yang y Jiang (2024)](02_Complementos/2024_Yang_Jiang_GDGIF.pdf) | [`yang2024phase`](https://doi.org/10.1016/j.ymssp.2024.111429) | [Filtrado por filas](../AlgorritmoVM/PVM/metodos/common/vmmRowGdgif.m) |
| Handheld (RGOMP) | [Zang et al. (2026)](02_Complementos/2026_Zang_Handheld_RGOMP.pdf) | [`zang2026phase`](https://doi.org/10.1016/j.cviu.2026.104806) | [Cámara en mano](../AlgorritmoVM/PVM/metodos/handheld_phase_magnification/handheldPhaseMagnification.m) |

Los dos trabajos de He, Sun y Tang describen el mismo filtro. En EVM, la [adaptación de Jerk-Aware y BVMF al canal Y](../AlgorritmoVM/EVM/evmIncrementoColor.m) actúa sobre intensidad. En PVM, las variantes de movimiento actúan sobre fase.

La [revisión de complementos y dependencias numéricas](../AlgorritmoVM/COMPLEMENTOS.md) distingue los cinco métodos disponibles de seis candidatos. Documenta las etapas publicadas para Wiener 2D, wavelets y laplaciano local rápido, las variantes bilaterales y las operaciones que dependen de MATLAB. Las nuevas fichas bibliográficas del 21 de diciembre de 2026 quedan disponibles para consulta, sin añadir citas a los capítulos.

### Preprocesamiento de ruido de cámara

| Artículo y clave | Relación con el [perfil de video](../AlgorritmoVM/COMPLEMENTOS.md#preprocesamiento-de-ruido-iso) |
| --- | --- |
| [Jin et al., CVPR 2025](https://doi.org/10.1109/CVPR52734.2025.00200), `jin2025classic` | [Sección 3.2 y tabla 2](https://openaccess.thecvf.com/content/CVPR2025/papers/Jin_Classic_Video_Denoising_in_a_Machine_Learning_World_Robust_Fast_CVPR_2025_paper.pdf#page=4). Alineación y fusión de cinco cuadros, seguidas de filtrado espacial. Evalúan CRVD convertido a sRGB entre ISO 1600 y 25 600. |
| [Dewil et al., WACV 2021](https://doi.org/10.1109/WACV48630.2021.00277), `dewil2021self` | [Figura 7](https://openaccess.thecvf.com/content/WACV2021/papers/Dewil_Self-Supervised_Training_for_Blind_Multi-Frame_Video_Denoising_WACV_2021_paper.pdf#page=8). Video real de exteriores de CRVD a ISO 12 800. La tabla 3 corresponde a datos simulados. MF2F queda como antecedente. |
| [Hasinoff et al., 2016](https://doi.org/10.1145/2980179.2980254), `hasinoff2016burst` | [Ecuaciones 6–7 y ventanas solapadas](https://people.csail.mit.edu/hasinoff/pubs/HasinoffEtAl16-hdrplus.pdf#page=6). Fuente de la fusión Wiener citada por Jin. El trabajo original estudia ráfagas fotográficas. |

#### Perfil fotográfico conservado

Tamer Rabie (2004), [Adaptive hybrid mean and median filtering of high-ISO long-exposure sensor noise for digital photography](https://doi.org/10.1117/1.1668279), *Journal of Electronic Imaging*, 13(2), 264–277. Clave `rabie2004adaptive`. El [texto del autor, sección 5](https://www.cs.toronto.edu/~tamer/papers/Rabie_JEI_13%282%29_264_277_April_04.pdf#page=5) describe HM-ACWMF y muestra una comparación fotográfica entre ISO 400 y 6400 en las figuras 8 y 9. La [adaptación a video](../AlgorritmoVM/COMPLEMENTOS.md#preprocesamiento-de-ruido-iso) conserva el tratamiento por canal y documenta el uso del perfil de esa escena. El enlace remite al original externo.

### Artículos sobre aplicaciones en magnificación

Se incorporaron los siguientes cuatro artículos originales el 21 de diciembre de 2026. La columna de procedencia enlaza la fuente del PDF guardado.

| Artículo local | Aplicación descrita | Clave y DOI | Procedencia |
|---|---|---|---|
| [Kooij y van Gemert (2016)](02_Complementos/2016_Kooij_Bilateral_profundidad.pdf) | El filtro bilateral usa profundidad RGB+D para separar movimientos a distintas distancias y tratar oclusiones. | [`kooij2016depth`](https://doi.org/10.1007/978-3-319-46484-8_28) | [Jan van Gemert](https://jvgemert.github.io/pub/depthAwareMotionMagnificationECCV16.pdf) |
| [Shahadi et al. (2020)](02_Complementos/2020_Shahadi_Wavelets.pdf#page=5) | Daubechies 4 y umbral suave entre la amplificación y la síntesis espacial. | [`shahadi2020denoising`](https://doi.org/10.11591/ijece.v10i5.pp4701-4711) | [IJECE](https://ijece.iaescore.com/index.php/IJECE/article/download/20617/14181) |
| [Valente et al. (2022)](02_Complementos/2022_Valente_Wiener_TVD.pdf#page=4) | Wiener 2D y variación total como alternativas para mejorar la imagen tras la magnificación por fase. | [`valente2022quantification`](https://doi.org/10.1016/j.measurement.2021.110508) | [NSF Public Access Repository](https://par.nsf.gov/servlets/purl/10348110) |
| [Shahadi et al. (2023)](02_Complementos/2023_Shahadi_Wavelets_Lanczos.pdf) | Combinación de remuestreo Lanczos y reducción de ruido por wavelets. El original confirma cuatro autores y páginas 399–414. | [`shahadi2023performance`](https://doi.org/10.12785/ijcds/130133) | [Universidad de Baréin](https://journal.uob.edu.bh/server/api/core/bitstreams/a8bdaea4-34dd-4298-9caf-d25a1c1cba0f/content) |

Dos referencias se mantienen en línea. [Verma y Raman (2018)](https://doi.org/10.1007/978-981-10-7898-9_10), `verma2018edge`, describen el laplaciano local rápido antes de EVM en el [resumen del capítulo](https://www.researchgate.net/publication/318055014_Edge-Aware_Spatial_Filtering_Based_Motion_Magnification). [Yang y Jiang (2024)](https://doi.org/10.1016/j.bspc.2024.106575), `yang2024vessels`, describen un bilateral temporal para pulsaciones vasculares en el [resumen publicado](https://www.sciencedirect.com/science/article/pii/S1746809424006335). Se verificaron los resúmenes. Los sitios consultados no entregaron un PDF descargable durante la revisión. El artículo sobre vasos sanguíneos es distinto del de GDGIF.

### Fundamentos de filtrado de imágenes

Estos cuatro artículos sustentan los operadores de imagen. Su aplicación a las señales de EVM, PVM o Riesz necesita una justificación específica.

| Artículo local | Fundamento | Procedencia del PDF |
|---|---|---|
| [Perona y Malik (1990)](02_Complementos/1990_Perona_Malik_Difusion_anisotropica.pdf) | [Difusión anisotrópica](https://doi.org/10.1109/34.56205) | [Caltech](https://authors.library.caltech.edu/records/1p8h5-5x870/files/PERieeetpami90.pdf?download=1) |
| [Tomasi y Manduchi (1998)](02_Complementos/1998_Tomasi_Manduchi_Bilateral_espacial.pdf) | [Bilateral espacial por distancia y semejanza de intensidad](https://doi.org/10.1109/ICCV.1998.710815) | [Carlo Tomasi, Duke](https://users.cs.duke.edu/~tomasi/papers/tomasi/tomasiIccv98.pdf) |
| [Buades, Coll y Morel (2011)](02_Complementos/2011_Buades_Medias_no_locales.pdf) | [Medias no locales](https://doi.org/10.5201/ipol.2011.bcm_nlm) | [IPOL, revisión de 2022](https://www.ipol.im/pub/art/2011/bcm_nlm/revisions/2022-01-01/article.pdf) |
| [Aubry et al. (2014)](02_Complementos/2014_Aubry_Laplaciano_local_rapido.pdf) | [Laplaciano local rápido](https://doi.org/10.1145/2629645) | [Manuscrito de los autores, MIT CSAIL](https://people.csail.mit.edu/sparis/publi/2014/tog/Aubry_14-Fast_Local_Laplacian_Filters.pdf) |

## 03 · Paneles solares

La [guía de paneles solares](03_Paneles_solares/README.md) relaciona las 14 entradas con tres publicaciones y sus ensayos. El [PDF de Perez-Dawn et al. (2026)](03_Paneles_solares/2026_Perez-Dawn_EVM_Electroluminiscencia_en_celdas_de_silicio.pdf) trata la electroluminiscencia con EVM en celdas de silicio. Las pilas TIFF de módulos corresponden a los trabajos de Redondo-Plaza et al. de [2024](https://doi.org/10.3390/s24051539) y [2025](https://doi.org/10.3390/app15094606).

## 04 · Estado del arte

De los 16 trabajos del [capítulo](../TT_Overleaft/sections/03_EstadoDelArte.tex), tres están en Algoritmos base y cuatro en Complementos. Los otros nueve se localizan aquí.

| Tema | Artículo | Clave BibTeX |
|---|---|---|
| Movimientos grandes | [Elgharib et al. (2015)](04_Estado_del_arte/2015_Elgharib_Movimientos_grandes.pdf) | [`elgharib2015video`](https://openaccess.thecvf.com/content_cvpr_2015/papers/Elgharib_Video_Magnification_in_2015_CVPR_paper.pdf) |
| Aceleración | [Zhang et al. (2017)](04_Estado_del_arte/2017_Zhang_Magnificacion_de_aceleracion.pdf) | [`zhang2017acceleration`](https://doi.org/10.1109/CVPR.2017.61) |
| Componentes principales | [Wu et al. (2018)](04_Estado_del_arte/2018_Wu_PCA.pdf) | [`wu2018pca`](https://doi.org/10.1007/s11760-018-1282-0) |
| Anisotropía temporal, *Video Magnification in the Wild* | [Takeda et al. (2019)](04_Estado_del_arte/2019_Takeda_Magnificacion_in_the_Wild.pdf) | [`takeda2019wild`](https://openaccess.thecvf.com/content_CVPR_2019/papers/Takeda_Video_Magnification_in_the_Wild_Using_Fractional_Anisotropy_in_Temporal_CVPR_2019_paper.pdf) |
| Comparación de métodos | [Yadav et al. (2020)](04_Estado_del_arte/2020_Yadav_Comparacion_de_metodos.pdf) | [`yadav2020performance`](https://doi.org/10.1109/ICSSIT48917.2020.9214167) |
| Revisión sobre vibraciones | Śmieja et al. (2021) · Solo en línea | [`smieja2021motion`](https://doi.org/10.3390/s21196572) |
| Revisión de métodos eulerianos | [Ahmed et al. (2023)](04_Estado_del_arte/2023_Ahmed_Revision_de_metodos_eulerianos.pdf) | [`ahmed2023overview`](https://doi.org/10.1016/j.cag.2023.10.015) |
| Monitorización respiratoria | [Mattioli et al. (2023)](04_Estado_del_arte/2023_Mattioli_Respiracion.pdf) | [`mattioli2023breathing`](https://doi.org/10.1016/j.bspc.2023.105148) |
| Pirámide laplaciana adaptativa | [Yang et al. (2023)](04_Estado_del_arte/2023_Yang_Piramide_laplaciana_adaptativa.pdf) | [`yang2023adaptive`](https://doi.org/10.1016/j.measurement.2023.113277) |

## 05 · Vibraciones y fuentes de los videos

| Uso | Publicación o colección | Relación con el proyecto |
|---|---|---|
| Medición de vibraciones sin contacto | [Cheng et al. (2025)](05_Vibraciones_y_estructuras/2025_Cheng_Revision_de_medicion_de_vibraciones.pdf) · [`cheng2025vision`](https://doi.org/10.1016/j.measurement.2024.116426) | Marco teórico |
| Análisis modal de estructuras | [Dragonetti et al. (2025)](05_Vibraciones_y_estructuras/2025_Dragonetti_CAMELOT_Analisis_modal.pdf) · [Artículo](https://doi.org/10.3390/data10040045) y [Zenodo](https://doi.org/10.5281/zenodo.10412857) | [CAMELOT](../Data/Originales/CAMELOT/Parametros_evaluacion.txt) y [montaje de referencia](../Reportes/diseno_estructura_real/uniones_mordazas.md). Sin clave en la tesis. |
| Microexpresiones faciales | Yan et al. (2014) · [`yan2014casme`](https://doi.org/10.1371/journal.pone.0086041) | [CASME II](../Data/Originales/CASME/Parametros_evaluacion.txt) |
| Pulso | [Bobbia et al.](https://doi.org/10.1016/j.patrec.2017.10.017) · [Colección de los autores](https://sites.google.com/view/ybenezeth/ubfcrppg) | [UBFC-rPPG](../Data/Originales/UBFC-rPPG/Parametros_evaluacion.txt). Sin clave en la tesis. |
| Cámara en mano | [Zang et al. (2026)](02_Complementos/2026_Zang_Handheld_RGOMP.pdf) · [Repositorio de los autores](https://github.com/singleThreadD/PVMHC/tree/6b673e6064105c9f4cc999fcbb44f4a2fc7578ff) | [PVMHC](../Data/Originales/PVMHC/Parametros_evaluacion.txt) |
| Ejemplos de EVM y PVM | [Colección del MIT](https://people.csail.mit.edu/mrub/vidmag/) | [Parámetros por video](../Data/Originales/MIT/Parametros_evaluacion.txt). La colección por sí sola no acredita la autoría de cada clip. |

## Otras fuentes citadas en la tesis

Estas claves remiten a las fuentes en línea del [marco teórico](../TT_Overleaft/sections/02_Capitulo2_MarcoTeorico.tex) y la [metodología](../TT_Overleaft/sections/03_Capitulo3_Metodologia.tex).

| Tema | Claves y enlaces |
|---|---|
| Magnificación lagrangiana, aprendizaje y análisis espectral | [`liu2005motion`](https://people.csail.mit.edu/celiu/motionmag/motionmag.html) · [`oh2018learning`](https://people.csail.mit.edu/changil/assets/motion-magnification-eccv-2018.pdf) · [`cai2022bayesian`](https://doi.org/10.3390/s22072794) |
| Pirámides, escalas y filtros orientables | [`burt1983laplacian`](https://doi.org/10.1109/TCOM.1983.1095851) · [`freeman1991steerable`](https://doi.org/10.1109/34.93808) · [`lindeberg1994scalespace`](https://doi.org/10.1080/757582976) · [`simoncelli1995steerable`](https://doi.org/10.1109/ICIP.1995.537667) |
| Derivación y señal monogénica | [`farid2004differentiation`](https://doi.org/10.1109/TIP.2004.823819) · [`unser2009monogenic`](https://doi.org/10.1109/TIP.2009.2027628) |
| Registro y flujo óptico | [`horn1981flow`](https://doi.org/10.1016/0004-3702%2881%2990024-2) · [`lucas1981registration`](https://publications.ri.cmu.edu/storage/publications/pub_files/pub3/lucas_bruce_d_1981_1/lucas_bruce_d_1981_1.pdf) · [`fleet2006flow`](https://www.cs.toronto.edu/~fleet/research/Papers/flowChapter05.pdf) · [`sun2018pwc`](https://openaccess.thecvf.com/content_cvpr_2018/papers/Sun_PWC-Net_CNNs_for_CVPR_2018_paper.pdf) |
| Visión, geometría y medición del movimiento | [`hartley2004multiple`](https://www.robots.ox.ac.uk/~vgg/hzbook/) · [`castellini2006laser`](https://doi.org/10.1016/j.ymssp.2005.11.015) · [`sutton2009correlation`](https://doi.org/10.1007/978-0-387-78747-3) · [`szeliski2022vision`](https://doi.org/10.1007/978-3-030-34372-9) |
| Filtros y similitud estructural en MATLAB | [`mathworksButter`](https://www.mathworks.com/help/signal/ref/butter.html) · [`mathworksFir1`](https://www.mathworks.com/help/signal/ref/fir1.html) · [`mathworksSSIM`](https://www.mathworks.com/help/images/ref/ssim.html) |
| Evaluación subjetiva, ediciones citadas | [`BT50013`](https://www.itu.int/rec/R-REC-BT.500-13-201201-S/es) · [`P9132021`](https://handle.itu.int/11.1002/1000/14704) · [`P9102026`](https://www.itu.int/rec/T-REC-P.910-202607-I/en) |

## 06 · Material de consulta

Las lecturas adicionales se agrupan en [métodos](06_Consulta/Metodos/), [estructuras](06_Consulta/Estructuras/) y [salud y biología](06_Consulta/Salud_y_biologia/). También se conserva el [documento de enlaces por revisar](06_Consulta/Enlaces_por_revisar.docx).

[Otros ejemplares](06_Consulta/Otros_ejemplares/) contiene tres archivos previos de obras ya registradas. Los dos PDF de BVMF son idénticos. Los de Ahmed y los de Cheng comparten el DOI de su respectivo artículo y difieren en contenido binario. Para citar cualquiera de los tres trabajos use la clave de su fila principal.
