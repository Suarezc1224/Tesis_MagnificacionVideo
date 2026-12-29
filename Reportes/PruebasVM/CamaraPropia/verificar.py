"""Validación de integridad de las entregas, sin una segunda magnificación."""
import struct
import csv
from html.parser import HTMLParser
from urllib.parse import unquote
from evaluar import D, ROOT, leer, np, METODOS, serie
from metadatos import registros


def avi(p,f):
    b=p.read_bytes()
    assert b[:4]==b'RIFF' and b[8:12]==b'AVI '
    i=b.index(b'avih')
    n,=struct.unpack_from('<I',b,i+8+16)
    assert n==f['n'] and struct.unpack_from('<II',b,i+8+32)==(128,128)
    i=b.index(b'movi')+4
    for j in range(n):
        assert b[i:i+4]==b'00dc'
        tam,=struct.unpack_from('<I',b,i+4)
        assert b[i+8:i+10]==b'\xff\xd8' and b'\xff\xd9' in b[i+8+tam-3:i+8+tam]
        i+=8+tam+tam%2
    assert b[i:i+4] in (b'ix00',b'idx1')
    return n


def montaje(p,f):
    b=p.read_bytes()
    b=b[b.index(b'moov'):]
    i=b.index(b'mdhd')
    escala=struct.unpack_from('>I',b,i+16)[0]
    n=struct.unpack_from('>I',b,b.index(b'stsz')+12)[0]
    assert n==f['n']
    t=registros(b,b'stts')
    assert sum(k for k,v in t)==n
    assert abs(n*escala/sum(k*v for k,v in t)-f['fps'])<.05
    return n


class Enlaces(HTMLParser):
    def __init__(self):
        super().__init__()
        self.ids=set(); self.internos=set(); self.medios=[]
    def handle_starttag(self,tag,attrs):
        a=dict(attrs)
        if 'id' in a:
            assert a['id'] not in self.ids
            self.ids.add(a['id'])
        for key in ['href','data-src']:
            if key in a:
                if a[key].startswith('#'):
                    self.internos.add(a[key][1:])
                else:
                    assert (D/unquote(a[key])).exists(),a[key]
                if key=='data-src': self.medios.append(a[key])
        if tag=='option': self.internos.add(a['value'])
        if 'data-id' in a: self.internos.add(a['data-id'])


def verificar():
    n=base=extra=montajes=cuadros=0
    with (D/'metricas.csv').open(encoding='utf-8-sig') as h:
        metricas={(r['id'],r['registro']):r for r in csv.DictReader(h)}
    for p in sorted(D.glob('*/plan.json')):
        d=p.parent
        f=leer(p)
        n+=f['n']
        for clave in ['Entrada',*sorted(q.stem for q in d.glob('*.avi'))]:
            if clave!='Entrada':
                cant=avi(d/(clave+'.avi'),f)
                if clave in METODOS: base+=cant
                else: extra+=cant
            if clave.startswith('B_'): continue
            # Verificación independiente de amplitud por proyección compleja
            # tras eliminar la recta también de las bases sinusoidales.
            r=metricas[d.name,clave]
            x=serie(d,clave,f)['x']
            t=np.arange(len(x))/f['fs']
            u=np.exp(2j*np.pi*t*f['f0'])
            q=np.linalg.qr(np.column_stack([np.ones_like(t),t]))[0]
            u-=q@(q.T@u)
            v=np.column_stack([u.real,u.imag])
            amp=np.linalg.norm(np.linalg.solve(v.T@v,v.T@x))
            assert abs(amp-float(r['amplitud_px']))<1e-9
        for mp in d.glob('*Comparacion.mp4'):
            montajes+=1; cuadros+=montaje(mp,f)
    assert n==6918 and base==n*3 and cuadros*3==base+extra
    assert montajes*3==len(list(D.glob('*/*.avi')))
    e=Enlaces()
    e.feed((D/'informe.html').read_text(encoding='utf-8'))
    assert len(set(e.medios))==montajes and e.internos<=e.ids
    with (ROOT/'Data/inventario_originales.csv').open(encoding='utf-8-sig') as h:
        originales=[r for r in csv.DictReader(h) if r['coleccion']=='CamaraPropia']
    assert len(originales)==17
    assert all((ROOT/'Data'/r['video']).stat().st_size==int(r['bytes']) for r in originales)
    print(f'Entradas {n} cuadros. Base {base}. Adicionales {extra}. Montajes {montajes} con {cuadros} cuadros. Enlaces y amplitudes verificados.')


if __name__=='__main__': verificar()
