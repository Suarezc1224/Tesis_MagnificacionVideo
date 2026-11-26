"""Extrae figuras vectoriales de manuscritos de autor identificados.

Uso desde cualquier directorio:
  python extraer_figuras.py --fuentes RUTA_A_CARPETA_FUENTES

La carpeta fuentes contiene core/wu2012.pdf, core/wadhwa2013.pdf y
core/wadhwa2014.pdf. No se descargan ni se distribuyen artículos completos.
Las coordenadas PDF usan origen inferior izquierdo y unidades de puntos.
"""
from pathlib import Path
import argparse
import hashlib
import json
from pypdf import PdfReader, PdfWriter
from pypdf.generic import RectangleObject

OUT = Path(__file__).resolve().parent
ROOT = OUT.parents[2]
SPECS = [
    dict(id='evm_wu2012_fig2', bibkey='wu2012eulerian', filename='wu2012.pdf',
         title='Eulerian Video Magnification for Revealing Subtle Changes in the World',
         author='Wu et al.', year=2012, figure=2, page=2, bbox=[50,561,558,742],
         pdf_url='https://people.csail.mit.edu/mrub/papers/vidmag.pdf',
         repository='https://hdl.handle.net/1721.1/86955',
         md5_repository='fbe03212e17150d3fb11e456a51bf48f'),
    dict(id='pvm_wadhwa2013_fig2', bibkey='wadhwa2013phase', filename='wadhwa2013.pdf',
         title='Phase-Based Video Motion Processing', author='Wadhwa et al.',
         year=2013, figure=2, page=2, bbox=[50,502,559,742],
         pdf_url='https://people.csail.mit.edu/nwadhwa/phase-video/phase-video.pdf',
         repository='https://hdl.handle.net/1721.1/86135',
         md5_repository='188a0d9435c97e660dfe639d8d654e6b'),
    dict(id='riesz_wadhwa2014_fig2', bibkey='wadhwa2014riesz', filename='wadhwa2014.pdf',
         title='Riesz Pyramids for Fast Phase-Based Video Magnification',
         author='Wadhwa et al.', year=2014, figure=2, page=3, bbox=[48,548,564,724],
         pdf_url='https://people.csail.mit.edu/nwadhwa/riesz-pyramid/RieszPyr.pdf',
         repository='https://hdl.handle.net/1721.1/100016',
         md5_repository='7e1e4639df2ff712ce2472b1bb7012e7'),
]

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--fuentes',type=Path,default=ROOT/'tmp/pdfs/figuras_cientificas/fuentes')
    args=parser.parse_args()
    records=[]
    for spec in SPECS:
        source=args.fuentes/'core'/spec['filename']
        raw=source.read_bytes()
        page=PdfReader(source).pages[spec['page']-1]
        x0,y0,x1,y1=spec['bbox']
        assert 0<=x0<x1<=float(page.mediabox.width)
        assert 0<=y0<y1<=float(page.mediabox.height)
        page.cropbox=RectangleObject(spec['bbox'])
        writer=PdfWriter()
        cropped=writer.add_blank_page(width=x1-x0,height=y1-y0)
        cropped.merge_translated_page(page,-x0,-y0,expand=False)
        cropped.compress_content_streams()
        license_url='https://creativecommons.org/licenses/by-nc-sa/4.0/'
        writer.add_metadata({'/Title':spec['title']+' - Figure '+str(spec['figure']),
                             '/Author':spec['author'],
                             '/Subject':'Recorte de figura; atribución y licencia del registro DSpace@MIT: '+spec['repository'],
                             '/Rights':'CC BY-NC-SA 4.0; '+license_url})
        dest=OUT/(spec['id']+'.pdf')
        with dest.open('wb') as f: writer.write(f)
        md5=hashlib.md5(raw).hexdigest()
        record=dict(spec,tipo='figura reproducida; recorte de márgenes sin traducir etiquetas',
                    licencia_registro='CC BY-NC-SA 4.0',licencia_url=license_url,
                    md5_fuente=md5,coincide_binario_repositorio=md5==spec['md5_repository'],
                    sha256_fuente=hashlib.sha256(raw).hexdigest(),
                    sha256_recorte=hashlib.sha256(dest.read_bytes()).hexdigest())
        if spec['year']==2014:
            record['nota_version']='PDF descargado de la página del autor; el registro DSpace identifica el mismo trabajo y figura, pero su binario es distinto.'
        records.append(record)
        print(dest.name,'figura',spec['figure'],'página',spec['page'])
    (OUT/'procedencia_figuras_originales.json').write_text(json.dumps(records,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')

if __name__=='__main__':
    main()
