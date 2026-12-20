# Paneles solares y celdas de silicio

[Índice de referencias](../README.md) · [Parámetros de las 14 entradas](../../Data/Originales/Paneles/Parametros_evaluacion.txt) · [Procedencia de las pilas TIFF](../../Data/Paneles/README.md)

Para citar la aplicación de EVM a una celda de silicio, use **Perez-Dawn et al. (2026)**. Para identificar las capturas de módulos, use el artículo de **Redondo-Plaza et al.** y el registro de Zenodo correspondiente. Las tres publicaciones se usan en los ensayos locales y todavía carecen de entrada en la [bibliografía de la tesis](../../TT_Overleaft/Bibliografia.bib).

## Celda de silicio con magnificación euleriana

**Perez-Dawn et al. (2026)**. [Defect detection in silicon solar cells using modulated electroluminescence imaging and Eulerian video magnification](2026_Perez-Dawn_EVM_Electroluminiscencia_en_celdas_de_silicio.pdf). *Solar Energy Materials and Solar Cells*, 300, 114280. [DOI 10.1016/j.solmat.2026.114280](https://doi.org/10.1016/j.solmat.2026.114280).

El [ensayo en luminancia Y](../../Data/resultados/EL_EVM/README.md) usó el cuadrante superior izquierdo del [montaje suplementario](https://www.researchgate.net/publication/401582386_WhatsApp_Video_2026-01-11_at_192033mp4). Es un recorte de video comprimido a 30 fps. La captura de cámara descrita en el artículo tiene otra cadencia. Para interpretar la ganancia, consulte el [protocolo del recorte](../../Data/resultados/EL_EVM/PROTOCOLO.md).

## Módulos fotovoltaicos en infrarrojo cercano

| Publicación en línea | Datos de Alberto Redondo-Plaza | Uso en la tesis |
|---|---|---|
| **Redondo-Plaza et al. (2024)**. [Passive Electroluminescence and Photoluminescence Imaging Acquisition of Photovoltaic Modules](https://doi.org/10.3390/s24051539). *Sensors*, 24(5), 1539. | [Zenodo 14975906](https://zenodo.org/records/14975906) | [Una secuencia de celdas](../../Data/resultados/Paneles_EVM/README.md). La frecuencia física de muestreo sigue sin confirmarse. Se expresa la frecuencia en ciclos por cuadro. |
| **Redondo-Plaza et al. (2025)**. [Electroluminescence Imaging Based on FFT Analysis for Outdoor Photovoltaic Module Inspection: A Self-Powered Signal Modulation Approach](https://doi.org/10.3390/app15094606). *Applied Sciences*, 15(9), 4606. | [Zenodo 15095552](https://zenodo.org/records/15095552) | Tres ondas de excitación a 4 Hz para el [módulo completo](../../Data/resultados/Paneles_EVM/15095552/Familias4Hz/README.md) y nueve primeros planos de las tres regiones de la [figura 9](../../Data/resultados/Paneles_EVM/15095552/Figura9/README.md). |

Los artículos de Redondo-Plaza documentan la adquisición. La comparación de EVM, PVM y Riesz sobre esas imágenes pertenece al proyecto. En el modo Color se amplifica la intensidad monocroma mediante el [canal Y](../../AlgorritmoVM/interfaz_y_evaluacion/magnificarColorPiramide.m). Los enlaces a `Data` requieren la colección local.
