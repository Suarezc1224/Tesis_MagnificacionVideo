# Pendientes y prioridades

Actualizado el 31 de diciembre de 2026. Esta lista conserva el trabajo abierto.

[Cámara propia · fps](../Data/ComparacionFPS/CamaraPropia/index.html) terminó con todas las salidas y montajes verificados. Queda inspeccionar la sincronización y contrastar ganancia, fase y residuo antes y después del MP4. Separar los ocho pares de capturas confirmadas de los recortes y celulares. [Operación y controles](../Reportes/PruebasVM/CamaraFPS/README.md).

La [extensión a α = 20](../Reportes/PruebasVM/Camara1080/README.md) se interrumpió el 28 de diciembre. Hay 11 salidas con lectura verificada y nueve en la [comparación por perfiles](../Data/resultados/Camara1080_a20/comparacion.csv). Cuando se retome, comprobar procesos, los fallos de PVM en C0078 y del inicio de C0093, el [registro de limpieza](../Data/resultados/Camara1080_a20/limpieza.jsonl) y las marcas de cada salida. Conservar las tres ternas completas y EVM/Riesz de C0078. Para cerrar faltan 40 de 51 salidas, la verificación de 20.754 cuadros y la comprobación final de temporales.

En pausa para liberar TEMP la [evaluación a 1920 × 1080](../Reportes/PruebasVM/Camara1080/README.md). Hay 36 de 51 videos verificados. Al retomar, continuar los 15 PVM pendientes desde C0078 y comprobar los 20.754 cuadros y las 136 filas finales. Conservar α = 4 en la comparación base salvo nueva indicación. La [terna C0075 con α = 20](../Data/resultados/Camara1080_a20/C0075/informe.html) está terminada y se contabiliza por separado.

## Prioridad documental propuesta

| ID | Actividad | Criterio de cierre y evidencia |
| --- | --- | --- |
| D1 | Sustituir el texto heredado de Conclusiones y recomendaciones, Resumen y Abstract | Vincular las conclusiones con los objetivos y las mediciones del capítulo 5. Distinguir las pruebas de funcionamiento, la caracterización de los MP4 y la ejecución única de rendimiento. Mantener equivalentes los dos resúmenes y revisar el PDF. |
| D3 | Revisar requisitos del README raíz | Toolboxes/compilación MEX documentados con evidencia de las funciones utilizadas; no reinstalar por una afirmación no comprobada |
| D4 | Resolver contenido heredado de apéndices si se van a incluir | Revisar tabla ESP32 e imágenes señaladas en `Reportes/Revision_Bibliografia.md`; no incorporarlas como contenido de esta tesis por defecto |
| D6 | Comprobar los videos de la presentación didáctica en el equipo de exposición | Abrir `presentaciones/resultados_tres_videos/salida/resultados_tres_videos.pptx` en PowerPoint y reproducir los videos de las diapositivas 11, 16 y 21. Los tres MP4 están incrustados y verificados contra sus originales; falta la prueba de reproducción en la aplicación |
| D7 | Completar cobertura y procedencia de videos | Localizar V01.mp4 (29.338.214 bytes), aclarar la autoría de las tomas sin identificar y revisar las 29 demostraciones del MIT en [el inventario actual](../Data/inventario_originales.csv). Mantener el historial de rutas de Data. El modelo Sony de los XML no identifica al autor. |
| D8 | Resolver los derechos de los MP4 en la encuesta web | Documentar permiso o sustitución del motor, confirmar el alojamiento público de UBFC y completar el crédito de CAMELOT. [Inventario y fuentes](../Data/resultados/EncuentaFinal/REVISION_LICENCIAS_WEB.md) |
| D9 | Concretar el depósito académico de las grabaciones propias | Antes de publicar, cotejar la asignación de materiales con la bitácora, confirmar derechos de difusión y licencia, y verificar los archivos contra el [inventario](../Data/resultados/CamaraPropia/inventario.csv). La [metodología](../TT_Overleaft/sections/Metodologia/borrador_metodologia.tex) describe un depósito previsto. Incluir el DOI en Resultados cuando se compruebe el acceso público. |

## Trabajo científico documentado como pendiente

| ID | Actividad | Condición antes de ejecutarla |
| --- | --- | --- |
| E1a | Ampliar la caracterización de la estructura de [Cámara propia](../Data/resultados/CamaraPropia/informe.html) | Para una futura adquisición, registrar excitación, ISO, exposición, reloj original del celular, dimensiones y sincronía. Capturar más ciclos y repeticiones. Evaluar sensibilidad a la banda, la escala espacial y la deriva con calibración común antes de inferir frecuencias modales o diferencias causales entre cámaras. |
| E1 | Concretar y adquirir las escenas reales | Retomar PDF A3, SVG y SCAD desde `Reportes/diseno_estructura_real/README.md`, revisados para conduit PVC Pacífico y EMT Kubiec ¾: canal inicial Ø23.6, sujeto a muestras y cupón, pasos Ø26. Mordazas aún sin agujeros según el usuario. Medir palos de escoba para su canal circular y comprobar paso de piso; confirmar variante/masa de EMT (0.51 kg del anuncio sin validar). STL sin compilar. Se mantienen MDF laminado 300 × 200 × aproximadamente 15, cuerpos PETG 70 × 70 × 30 y base con ranuras 8 × 6, rebajes Ø22 × 15 y M5 × 65. Concretar cámara/FPS, ROI, iluminación, calibración y protocolo antes de ensayos, sin sensores adicionales. Procedencia de la captura inicial pendiente |
| E2 | Confirmar la comparación a resolución completa con ganancia igualada | El [barrido de AlgorritmoVM](../Data/resultados/Evaluacion_global/README.md) separó ventanas y encontró 64 entradas con ajustes de las tres familias. Falta validar sobre AVI decodificado, repeticiones independientes e incertidumbre. Mantener las corridas históricas separadas. |
| E3 | Evaluar los complementos de Tesis3 integrados en AlgorritmoVM, incluido Guided Filter 2D | Preparar el protocolo comparativo y evaluar eficacia en videos cuando se autorice. Distinguir las versiones anteriores de la implementación con μ/Γ y los bordes corregidos. La [verificación de operadores](../Reportes/PruebasVM/VERIFICACION.md) no mide eficacia. Si se incorpora el umbral wavelet, declarar el tratamiento de tamaños impares. |
| E3a | Completar la caracterización de Jin en grabaciones con ISO conocido | [Piloto de dos tomas](../Reportes/PruebasVM/JinReales/informe.html) realizado. Falta aislar el movimiento propio del altavoz y evaluar otras condiciones con ISO y exposición conocidos. Para una campaña posterior, documentar el control de cámara, la calibración y las repeticiones antes de ejecutarla con autorización. |
| E4 | Completar la trazabilidad del análisis subjetivo | Las tablas aportadas describen 25 sesiones completas de CCR5. Cuando se disponga de respuestas anonimizadas, verificar códigos, asignación A/B y los cinco niveles por pregunta, reproducir las medias individuales, las estimaciones de sensibilidad y los intervalos por remuestreo de participantes. Mantener D8. |
| E5 | Evaluar rendimiento y factibilidad temporal | [Mediciones3](../Data/Mediciones3/AlgorritmoVM/Verificacion_metodologia.md) añade CPU y RAM por etapa para ocho originales y tres métodos base con una pasada. Mantener separados R01, Mediciones1, Mediciones2 y la campaña de cinco repeticiones, pendiente de un encargo propio. Considerar el coste del muestreo por transición al diseñar la campaña. Distinguir RAM, bloques con E/S temporal y flujo cuadro a cuadro mediante EjecucionRGB. Medir memoria máxima y costo de E/S en clips largos antes de cuantificar ahorro. Los FPS promedio no sustituyen la latencia ni la validación de tiempo real. |
| E7 | Explicar las diferencias de amplitud y de fondo después de [corregir el signo en PVMHC](../Data/resultados/pruebas/signo_corregido/README.md) | Separar la ganancia de la componente objetivo y la retención regional en Handheld. Considerar la baja similitud armónica de la viga. Conservar las dos corridas y definir el protocolo antes de nuevos ensayos. |

## Continuidad técnica

- Antes de repetir los lotes de Sulca16 y Frank, revisar las rutas de los comprimidos ausentes y su correspondencia con las fuentes sueltas, según [la revisión de Data](../Reportes/Revision_depuracion_Data.md). Conservar los resultados actuales.

- Para trabajar en otra máquina, comprobar que la revisión incluye el [contexto de Codex](config/COMPATIBILIDAD.md) y verificar por separado la disponibilidad local de datos, versiones históricas y repositorios de Tesis3. La versión publicada en `main` en el commit `47ee428` excluye esos recursos y ambos gitlinks.
- El usuario solicitó diseñar la estructura real sin sensores adicionales y considerando tres materiales; la propuesta está documentada. La fabricación y ejecución del protocolo continúan pendientes.

Al completar un pendiente, retirarlo de la lista activa y registrar resultado/evidencia en PROGRESO. No conservar aquí otra copia del historial de tareas terminadas.
