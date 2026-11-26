from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parents[2]/'python-plot'))
from pypdf import PdfReader
import re

base=Path(__file__).resolve().parent
d=Path((base/'build-dir.txt').read_text().strip())
raw=(d/'revision-marco-anotaciones.bbl').read_bytes()
dec=raw.decode('utf-8',errors='replace')
print('BBL damaged lines:',[l for l in dec.splitlines() if '\ufffd' in l])
log=(d/'revision-marco-anotaciones.log').read_text(encoding='utf-8',errors='replace')
print('Warnings:',[l for l in log.splitlines() if 'Warning:' in l or 'Missing character:' in l])
r=PdfReader(d/'revision-marco-anotaciones.pdf')
terms=['Clasificación conceptual','Proyección de la cámara','Ejemplo de pirámides gaussiana',
       'Respuestas sobre la misma imagen','Núcleo binomial de suavizado',
       'Magnificación de una señal sinusoidal','Comparación conceptual de las representaciones',
       'Para seleccionar las ganancias']
targets=[]
links=[]
for i,p in enumerate(r.pages):
    text=p.extract_text() or ''
    for term in terms:
        if term in text:
            targets.append((i+1,term))
    for ref in p.get('/Annots',[]):
        a=ref.get_object()
        dest=str(a.get('/A',{}).get('/D',''))
        if a.get('/Subtype')=='/Link' and dest.startswith('cite.'):
            links.append((i+1,dest))
print('PAGES:',len(r.pages))
print('TARGETS:',targets)
print('Citation links:',len(links),'examples:',links[:5])
(base/'paginas_revision.txt').write_text(','.join(str(i) for i in sorted({i for i,_ in targets})))
