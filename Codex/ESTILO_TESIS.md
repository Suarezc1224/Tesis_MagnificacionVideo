# Redacción de la tesis de magnificación de video

Esta guía orienta la escritura en Overleaf y la revisión del PDF de la tesis. Se aplica al fragmento solicitado, desde un pie de figura hasta un capítulo completo. La estructura y los objetivos vigentes se consultan en [main.tex](../TT_Overleaft/main.tex) y [Generalidades](../TT_Overleaft/sections/01_Capitulo1_Generalidades.tex).

## Voz y desarrollo del argumento

- Escribir en español académico, técnico y explicativo. Avanzar del problema observable a la decisión técnica y explicar por qué afecta a la comparación de EVM, PVM y Riesz.
- Preferir las construcciones con «se» para describir procedimientos. Cuando interesa distinguir métodos, nombrar al sujeto de la acción. «Se estimó la amplitud» describe la medición. «El filtro atenúa las componentes fuera de la banda» explica el mecanismo.
- Usar el presente para fundamentos y para lo que muestra una figura, el pasado para acciones comprobadas y el futuro o el condicional para lo pendiente. Distinguir entre preparar una encuesta, aplicarla y analizar sus respuestas.
- Desarrollar una idea central por párrafo. Presentar la pregunta o el criterio, aportar la explicación o evidencia y cerrar con su consecuencia. Conectar párrafos por su relación lógica. «Para ello» introduce el procedimiento, «por su parte» permite comparar y «en estas condiciones» delimita la interpretación. Evitar repetir fórmulas de apertura.
- Reservar las enumeraciones para objetivos, pasos y criterios que convenga consultar por separado. En la discusión, enlazar los hallazgos en prosa y evitar calificativos como «óptimo» o «significativo» sin el criterio o la prueba que los respalde.

## Función de cada parte

Al abrir un capítulo, situar su propósito y anticipar el recorrido cuando ayude al lector. En capítulos extensos, cerrar con una síntesis que explique qué se necesita en el siguiente. Adaptar estas pautas a las secciones activas sin imponer capítulos, numeración ni extensiones del ejemplo.

| Parte | Pregunta que debe responder el texto |
| --- | --- |
| Resumen y abstract | ¿Qué problema se abordó, cómo se evaluó y qué se encontró bajo las condiciones estudiadas? Mantener equivalentes cifras, alcance y grado de certeza en ambos idiomas. |
| Introducción | ¿Qué variación resulta difícil de observar, por qué interesa medirla y qué comparación permiten el alcance y los objetivos? |
| Marco teórico | ¿Qué principio explica cada método? Introducir cada ecuación por su finalidad, definir símbolos y unidades, y explicar el supuesto que limita su uso. |
| Estado del arte | Abrir con un párrafo breve que delimite la revisión. Presentar enseguida la tabla de trabajos en orden cronológico. A continuación, comparar los estudios por problema o enfoque, citar las fuentes y explicar qué queda por evaluar. |
| Metodología | ¿Cómo se implementó el sistema en MATLAB y cómo se evaluó? Relacionar el diagrama de arquitectura con las operaciones de cada método. Justificar las escenas, los controles y las métricas, e indicar las condiciones comunes. |
| Resultados | ¿Qué sistema se obtuvo y qué se observó al evaluarlo? Presentar la interfaz de MATLAB mediante las capturas de procesamiento, evaluación y comparación. Interpretar los mapas y las señales, las ganancias de los videos completos y los tiempos de procesamiento. Distinguir la comprobación de funcionamiento de la comparación entre métodos. |
| Conclusiones y recomendaciones | ¿Qué evidencia responde a cada objetivo específico y hasta dónde llega? Identificar el cumplimiento parcial y derivar recomendaciones de limitaciones concretas. |

## Cómo escribir una comparación

Presentar el propósito y las condiciones antes de remitir a la figura o tabla. El pie debe identificar la escena, las variantes, la magnitud y las unidades pertinentes. En el párrafo posterior, elegir los valores que explican la diferencia, interpretar su alcance y señalar la limitación decisiva. Si se contrasta con la literatura, aclarar si coinciden datos, referencia, métrica y protocolo.

Separar las secuencias sintéticas de las capturas reales, el desplazamiento en píxeles de los niveles de color y el incremento nominal de la ganancia observada. Distinguir lo que muestra el gráfico de una posible causa. Conservar la procedencia de cada cifra y no mezclar versiones o corridas. La preferencia visual, la fidelidad de la señal y el rendimiento computacional responden a preguntas distintas.

**Ejemplo de redacción metodológica**, basado en la [medición de los estímulos sintéticos](../TT_Overleaft/sections/Metodologia/borrador_metodologia.tex).

> Para determinar cuánto se amplificó la oscilación de la figura, se estimó la amplitud del movimiento en el video original y en cada una de las salidas. En todos los casos, el ajuste se realizó a la frecuencia programada para la escena. La ganancia observada se obtuvo al dividir la amplitud de cada salida por la del original. Esta comparación requiere que el movimiento de entrada sea medible.

## Procedencia del estilo

Por solicitud del usuario se tomó como modelo de escritura el trabajo de Felipe Sebastián Palaguachi Dután y Franklin Josué León Guanoquiza, *Evaluación de métodos de corrección radiométrica y geométrica de una cámara de campo de visión amplio* (Universidad de Cuenca, 2025). El original se consultó en `%USERPROFILE%/Downloads/Trabajo-de-Titulación.pdf`, ruta local opcional.

Son especialmente útiles la introducción y los objetivos (pp. 20–25), la explicación de métricas (pp. 56–59), la justificación del preprocesamiento (pp. 76–79), la lectura de las figuras 4.1 y 4.2 (pp. 111–113) y la relación entre resultados, objetivos y recomendaciones (pp. 153–159). Conservar esos recursos de escritura con texto original. No trasladar frases, resultados, citas, autoría ni plantilla de ese trabajo a la tesis. La elección de estilo por sí sola no requiere añadir una entrada bibliográfica.
