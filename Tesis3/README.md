# Tesis3 — Magnificación de video

## Abrir el proyecto

En MATLAB, seleccione esta carpeta como carpeta actual y ejecute:

```matlab
iniciar_tesis3
```

El menú permite elegir una versión. También puede abrirla directamente:

```matlab
iniciar_tesis3('Filtros')
iniciar_tesis3('Evaluacion')
evaluar_videos                % Medicion objetiva y graficas
```

Cierre la interfaz anterior antes de cambiar de versión. El iniciador agrega
la carpeta de código seleccionada al path de MATLAB; las dependencias se cargan
desde la propia interfaz.

## Versiones

| Carpeta | Contenido | Nombre anterior |
| --- | --- | --- |
| `Filtros/` | Interfaz de magnificación con EVM, Phase-Based, Riesz, Bilateral, Jerk-Aware y Handheld | `Tesis_filtros/` |
| `Evaluacion/` | Los mismos métodos, con mediciones de procesamiento y registro en CSV/Excel al guardar | `Tesis_staxx/` |

Cada versión conserva sus dependencias, artículos e historial Git.

## Organización

```text
Tesis3/
├── iniciar_tesis3.m
├── evaluar_videos.m
├── probar_tesis3.m
├── documentacion/           # Protocolo, metodologia y guia de graficas
├── README.md
├── Filtros/
│   ├── README.md
│   ├── codigo/
│   │   ├── gui_magnification.m
│   │   ├── writeLabeledVideo.m
│   │   ├── methods/
│   │   ├── Riesz_Matlab/
│   │   └── vidmag-master/
│   ├── referencias/        # Artículos de los tres métodos añadidos
│   ├── documentacion/      # README original conservado
│   └── resultados/         # Destino del guardado manual
└── Evaluacion/             # Misma estructura; añade CSV/Excel de evaluación
```

Los detalles de implementación están en `codigo/methods/README.md` y en los
README de `Riesz_Matlab` y `vidmag-master` de cada versión. Los README originales
de los repositorios se conservan en `documentacion/README_original.md` como
antecedente; describen una estructura anterior a esta organización.

## Guardado de resultados

Procesar un video prepara una vista previa temporal. El botón **Guardar video**
escribe el resultado en la versión elegida:

- `resultados/EVM_results/`
- `resultados/Phase_results/`
- `resultados/Riesz_results/`

La versión Evaluacion registra además el CSV acumulado en
`resultados/Resultados_Evaluacion/Evaluacion_Algoritmos_Magnificacion.csv`, con
una copia Excel opcional. Las subcarpetas se crean al guardar. Los resultados
están excluidos del Git de cada versión.

## Requisitos y verificación

MATLAB y los toolboxes de procesamiento de imágenes y señales. Consulte los
README de las implementaciones para sus requisitos específicos.

La interfaz incluye Phase-Based + GDGIF como complemento clásico. El guardado
crea un AVI etiquetado y un JSON que conserva parámetros y resolución útil.
La evaluación independiente mide señales con signo o intensidad, compara una
referencia ideal opcional y exporta siete familias de gráficas con sus datos.

Consulte [Evaluación y filtros](documentacion/EVALUACION_Y_FILTROS.md) para el
protocolo, las limitaciones, los cambios respecto de las implementaciones
históricas y las pruebas ejecutables. Desde esta carpeta, `probar_tesis3` ejecuta
la verificación numérica y de exportación en MATLAB.
