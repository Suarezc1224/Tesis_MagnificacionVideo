from docx import Document
from reportlab.platypus import SimpleDocTemplate, Paragraph
from reportlab.lib.styles import ParagraphStyle
from reportlab.lib.enums import TA_CENTER, TA_JUSTIFY
from reportlab.lib.pagesizes import A4
from reportlab.lib.units import cm
from xml.sax.saxutils import escape
from pathlib import Path
from pypdf import PdfReader
import pypdfium2 as pdfium
out=Path('output/pdf'); out.mkdir(parents=True,exist_ok=True)
pdf=out/'Chunchi_Suarez_DetalleAvance-03_S26F27.pdf'
styles={
 'title':ParagraphStyle('title',fontName='Times-Bold',fontSize=15,leading=18,alignment=TA_CENTER,spaceAfter=10),
 'meta':ParagraphStyle('meta',fontName='Times-Roman',fontSize=10.5,leading=12,spaceAfter=4),
 'heading':ParagraphStyle('heading',fontName='Times-Bold',fontSize=10.5,leading=12,spaceBefore=5,spaceAfter=4,keepWithNext=True),
 'body':ParagraphStyle('body',fontName='Times-Roman',fontSize=10.5,leading=12,alignment=TA_JUSTIFY,spaceAfter=5)}
flow=[]
for i,p in enumerate(Document('output/doc/Informe_Ejecutivo_3.docx').paragraphs):
 t=p.text.strip()
 if not t: continue
 kind='title' if i==0 else 'meta' if i<=3 else 'heading' if t[:3] in ['a. ','b. ','c. ','d. '] else 'body'
 if kind=='meta' and ':' in t:
  a,b=t.split(':',1); text='<b>'+escape(a+':')+'</b>'+escape(b)
 else: text=escape(t)
 flow.append(Paragraph(text,styles[kind]))
SimpleDocTemplate(str(pdf),pagesize=A4,rightMargin=2*cm,leftMargin=2*cm,topMargin=1.6*cm,bottomMargin=1.6*cm,title='Informe Ejecutivo 3',author='Sebastián Chunchi y Joel Suárez').build(flow)
r=PdfReader(str(pdf)); print('Paginas:',len(r.pages)); assert len(r.pages)==1
text=' '.join(r.pages[0].extract_text().split()); assert '65 %' in text and 'videos ya' in text
p=pdfium.PdfDocument(str(pdf)); p[0].render(scale=1.6).to_pil().save('tmp/informe3/revision_pdf.png')
print(pdf.resolve())

