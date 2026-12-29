# Piloto pareado de ruido y microvibración

25 de diciembre de 2026. Diseño previo a la medición. Se autorizó una toma del altavoz y una del motor. Una sola ejecución por combinación de toma, motor de magnificación y estado de Jin. Sin barridos ni réplicas. Objetivo descriptivo dentro de cada pareja.

## Entradas y selección

Se leen C0036.MP4 y C0042.MP4 de [la carpeta de cámara](../../../Data/Sin_identificar/Grabaciones/Originales_camara/). Los XML M01 declaran Sony DSC-RX100M7, AVC 1920 × 1080, 1000 cuadros/s de captura y 25 de reproducción. ISO y exposición sin confirmar. Conservar todos los cuadros consecutivos (324 y 408 según XML) sin cambiar la escala espacial. Las bandas se fijan a partir de las [fichas locales](../../../Data/Originales/Sin_identificar/Parametros_evaluacion.txt), 43,125–56,875 Hz y 93,125–106,875 Hz. Las componentes cercanas a 50 y 100 Hz pueden incluir iluminación.

Antes de magnificar, revisar solo las entradas para fijar un recorte por toma. Comprobar en el altavoz el borde inferior de la cúpula frente al aro y en el motor los bordes de la carcasa frente a su entorno. Seleccionar un borde con contraste y señal en banda en la entrada. Fijar una región de control de baja textura fuera del objeto móvil y comprobar si el brillo fluctúa en la misma banda. Dejar las coordenadas en este protocolo antes de procesar las variantes. Usar idénticos píxeles y eje para los ocho registros por escena. Esta selección exploratoria sobre la entrada no da una validación independiente.

## Procesamiento

Selección cerrada tras [revisar los originales](revisarOriginales.m) y antes de generar salidas. Coordenadas nativas MATLAB [x y ancho alto], origen 1. En C0036 se eligió el borde de la cúpula, evitando el centro saturado. El aro mostró una componente parecida a la de la cúpula. La relación armónico/residuo preliminar de la cúpula fue negativa. Se informará también el desplazamiento diferencial objeto menos control como diagnóstico de movimiento común. En C0042 se eligió el borde derecho con mayor relación armónico/residuo. El control corresponde al soporte inferior derecho. Es una referencia de imagen, sin garantía de inmovilidad física.

| Toma | Recorte | Objeto | Control | Fondo para ruido | Eje |
| --- | --- | --- | --- | --- | --- |
| C0036 | 777 577 192 256 | 813 605 112 51 | 808 728 131 64 | 851 797 60 16 | vertical |
| C0042 | 1545 537 224 384 | 1568 557 107 91 | 1688 827 59 69 | 1672 779 41 36 | horizontal |

El recorte es anterior al estimador de ruido. El pico libre se busca en ±14 Hz alrededor de 50 o 100 Hz, con paso 0,01 Hz y ajuste simultáneo de constante y pendiente. El paso numérico no aumenta la resolución experimental. Se emplea una plantilla temporal media de cada registro, proyectando el gradiente fuera del subespacio de brillo y contraste. Se registra la fracción de Y en los extremos (≤1 o ≥254). EVM y PVM usan bloques de 8 MiB de series temporales.

AlgorritmoVM local, MATLAB R2024a. Movimiento con incremento nominal α = 2. EVM ideal, λc = 16 px y croma 0. PVM FIRWindowBP, octava, σ = 3, escala 1. Riesz Butterworth, σ = 2 y niveles predeterminados. Sin otros complementos. Mantener el filtro de cada familia en ambas condiciones. Para cada recorte conservar como controles la entrada y la entrada con Jin adaptado. Usar vmmPreprocesarISO con Jin2025 una vez por toma y compartir su salida. Procesar con los motores reales y medir los AVI decodificados antes de rotular, con idéntica codificación en cada par. El efecto observado incluye la codificación. Guardar únicamente registros numéricos pequeños, código e informe. Trabajar en un directorio temporal privado por escena, con recortes AVI sin compresión y limpieza de los temporales propios al terminar.

## Evaluación

Separar los primeros 40 y últimos 20 cuadros del ajuste principal para limitar transitorios. Retirar tendencia lineal. Obtener desplazamiento firmado en píxeles por proyección sobre el gradiente del perfil medio del borde, compensando nivel y contraste. Estimar el pico de cada serie por ajuste armónico en una ventana más ancha que la banda nominal. Fijar la frecuencia de la entrada original en banda para medir amplitudes de pico, fase y residuo por mínimos cuadrados en todas las variantes. Registrar resolución 1000/N, ganancia respecto a la entrada sin Jin y cociente entre salidas pareadas. Calcular también el cambio de amplitud por mitad como control de estabilidad. El ruido aparente se mide como RMS temporal de luminancia Y en la región de control, restando la media de cada píxel y el brillo común por cuadro. Verificar además el residuo de desplazamiento. No convertir píxeles en milímetros ni equiparar ruido aparente a ruido puro de sensor.

Como criterios exploratorios locales se propone una caída de ruido de al menos 5 %, amplitud dentro de ±5 % y diferencia entre picos menor o igual a medio intervalo 1000/N. Comprobar además cada pico contra la entrada, el ajuste de la entrada y la consistencia por mitades. Si el pico está fuera de banda, en el límite de búsqueda o hay menos potencia armónica que residual en la entrada, señalarlo y evitar concluir conservación mecánica. No se trata de límites normativos ni de una prueba de equivalencia estadística. Comparar con y sin Jin dentro de cada familia, sin clasificar familias por ganancia nominal.
