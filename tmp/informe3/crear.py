from docx import Document
from docx.shared import Cm, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from pathlib import Path
D=Document(); s=D.sections[0]
s.page_width=Cm(21); s.page_height=Cm(29.7)
s.top_margin=s.bottom_margin=Cm(1.7); s.left_margin=s.right_margin=Cm(2)
n=D.styles['Normal']; n.font.name='Times New Roman'; n.font.size=Pt(11)
n.paragraph_format.space_after=Pt(5); n.paragraph_format.line_spacing=1.0
p=D.add_paragraph('Informe Ejecutivo 3','Title'); p.alignment=WD_ALIGN_PARAGRAPH.CENTER
p.paragraph_format.space_after=Pt(8)
for r in p.runs: r.font.name='Times New Roman'; r.font.size=Pt(15); r.font.bold=True; r.font.color.rgb=RGBColor(0,0,0)
for label, text in [('Título del TIC: ','Diseño e implementación de un sistema de magnificación de movimientos y vibraciones sutiles en video para el análisis comparativo de algoritmos en entornos controlados.'),('Integrantes: ','Sebastián Chunchi y Joel Suárez'),('Fecha: ','19 de noviembre de 2026')]:
 p=D.add_paragraph(); p.add_run(label).bold=True; p.add_run(text)
sections=[
('a. ¿Qué se ha logrado hasta el momento en términos de objetivos y metas?', 'En continuidad con los avances anteriores, se completaron el marco teórico y el estado del arte, incluyendo la revisión bibliográfica de los métodos Euleriano, basado en fase y mediante pirámides de Riesz; además, se definió la arquitectura funcional del sistema y se implementaron los tres algoritmos en una plataforma común de procesamiento en Matlab, lo que permitió realizar pruebas preliminares con secuencias sintéticas y videos reales y establecer los criterios de evaluación cuantitativa y cualitativa. Asimismo, ya se cuenta con una plataforma web para realizar las encuestas de evaluación, en la que únicamente resta subir los videos, pues la metodología cualitativa ya se encuentra establecida; en cuanto al documento escrito, se dispone de borradores de los apartados de generalidades y metodología, junto con avances en la descripción de la implementación, aunque parte de estos resultados todavía está pendiente de revisión por el tutor.'),
('b. ¿En qué se está trabajando actualmente?', 'Actualmente, se trabaja en completar y documentar las pruebas de adquisición y preprocesamiento, consolidar los escenarios sintéticos y ampliar la captura experimental controlada, mientras se organiza el conjunto definitivo de videos y se preparan las mediciones para comparar la calidad de la magnificación, la presencia de artefactos, la estimación de frecuencias y el rendimiento computacional de los algoritmos; asimismo, se continúa con la redacción de los capítulos de resultados y discusión y con la revisión de los capítulos desarrollados.'),
('c. ¿Se ha presentado algún problema que esté demorando el desarrollo del trabajo?', 'Las principales dificultades se concentran en consolidar las condiciones experimentales y completar las mediciones sistemáticas que sustentarán la comparación de los algoritmos, pues, aunque las implementaciones y las pruebas preliminares están realizadas, todavía es necesario organizar y analizar los resultados para incorporarlos al documento final. Respecto al hito del 10 de noviembre, el tutor plantea un avance del 55 %, lo que representa una diferencia de 20 puntos porcentuales frente al 75 % requerido; sin embargo, existen avances adicionales que aún no han sido revisados, por lo que permanece pendiente su validación y la actualización formal del porcentaje de cumplimiento, de manera que consideramos haber alcanzado aproximadamente un 65 %, sujeto a la revisión del tutor.'),
('d. ¿Qué se espera realizar en las próximas dos semanas?', 'Durante las próximas dos semanas se prevé completar la organización de los escenarios y videos de prueba, avanzar en la adquisición experimental y ejecutar las mediciones comparativas de los tres métodos, incluyendo los tiempos de procesamiento; a partir de estos resultados, se elaborarán tablas y figuras, se subirán los videos a la plataforma web para aplicar las encuestas y se avanzará en la discusión, las conclusiones y las recomendaciones, mientras se presentan al tutor los avances pendientes de revisión. Así pues, estas actividades se orientan a completar el trabajo práctico y el documento hasta el 10 de diciembre y preparar su envío a los lectores hasta el 14 de diciembre.')]
for title, body in sections:
 p=D.add_paragraph(); p.paragraph_format.keep_with_next=True; p.paragraph_format.space_before=Pt(4); p.add_run(title).bold=True
 p=D.add_paragraph(body); p.alignment=WD_ALIGN_PARAGRAPH.JUSTIFY
D.save('output/doc/Informe_Ejecutivo_3.docx')
print('Documento creado')
