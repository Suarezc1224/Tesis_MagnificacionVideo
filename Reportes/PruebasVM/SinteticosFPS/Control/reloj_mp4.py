"""Alinea la primera imagen del MP4 de MATLAB a t=0, sin recodificar las vistas."""
import argparse
import json
from pathlib import Path
import struct

OUT = Path(__file__).resolve().parents[4]/'Data'/'ComparacionFPS'/'SinteticosFPSControl'/'Comparativos'
CLAVES = [f'{s}_a{a:02d}' for s in ('O01','O02','O05','O06') for a in (5,10,20)]


def cajas(data, inicio, fin):
    # Solo el MP4 de una pista generado con VideoWriter en esta corrida.
    indices = {}
    while inicio < fin:
        largo,tipo = struct.unpack_from('>I4s',data,inicio)
        assert 8 <= largo <= fin-inicio and tipo not in indices
        indices[tipo] = (inicio,inicio+largo)
        inicio += largo
    return indices


def hijos(data, caja):
    return cajas(data,caja[0]+8,caja[1])


def valores(data, caja):
    i,fin = caja
    version,n = struct.unpack_from('>II',data,i+8)
    assert version==0 and i+16+8*n==fin
    return list(struct.iter_unpack('>II',data[i+16:fin]))


def alinear(data, n):
    raiz = cajas(data,0,len(data))
    moov = raiz[b'moov']
    assert raiz[b'mdat'][1]==moov[0] and moov[1]==len(data)
    m = hijos(data,moov)
    t = hijos(data,m[b'trak'])
    md = hijos(data,t[b'mdia'])
    assert data[md[b'hdlr'][0]+16:md[b'hdlr'][0]+20]==b'vide'
    tabla = hijos(data,hijos(data,md[b'minf'])[b'stbl'])
    tiempos = valores(data,tabla[b'stts'])
    offsets = valores(data,tabla[b'ctts'])
    assert tiempos in ([(n,1000)],[(1001,1000),(1,999),(132,1000)],[(1001,1000),(1,1000),(132,1000)])
    assert sum(c for c,d in tiempos)==sum(c for c,d in offsets)==n
    pts = sorted(k*1000+o for k,o in enumerate(o for c,o in offsets for _ in range(c)))
    assert pts==list(range(1000,1000*(n+1),1000))
    for k in [m[b'mvhd'][0],md[b'mdhd'][0]]:
        assert struct.unpack_from('>I',data,k+20)[0]==30000
    duraciones = (m[b'mvhd'][0]+24,t[b'tkhd'][0]+28,md[b'mdhd'][0]+24)
    # Una edición a velocidad 1 inicia la pista en el PTS de su primera imagen.
    edicion = struct.pack('>I4sI4sIIIII',36,b'edts',28,b'elst',0,1,n*1000,1000,65536)
    if b'edts' in t:
        i,j=t[b'edts']
        assert bytes(data[i:j])==edicion and all(d==1000 for c,d in tiempos)
        assert all(struct.unpack_from('>I',data,k)[0]==n*1000 for k in duraciones)
        return None
    for k in duraciones:
        assert struct.unpack_from('>I',data,k)[0] in range(n*1000-2,n*1000+1)
        struct.pack_into('>I',data,k,n*1000)
    for i in range(len(tiempos)):
        struct.pack_into('>I',data,tabla[b'stts'][0]+20+8*i,1000)
    for i,j in [moov,m[b'trak']]:
        struct.pack_into('>I',data,i,j-i+len(edicion))
    pos = t[b'mdia'][0]
    data[pos:pos]=edicion
    assert alinear(data,n) is None
    return moov[0]


def ajustar(clave):
    assert clave in CLAVES
    mp4,marca = (OUT/(clave+ext) for ext in ('.mp4','.json'))
    r = json.loads(marca.read_text(encoding='utf-8'))
    assert r['coleccion']=='SinteticosFPSControl' and f"{r['escena']}_a{r['alpha']:02d}"==clave
    assert r['fps']==30 and r['cuadros'] in (800,1134)
    assert r['bytes']==mp4.stat().st_size and mp4.resolve().parent==OUT.resolve()
    with mp4.open('r+b') as archivo:
        datos=bytearray(archivo.read())
        pos=alinear(datos,r['cuadros'])
        if pos is None:
            assert r['inicio_presentacion_s']==0
            return
        # La pista codificada está antes de moov. Solo se escribe la tabla final.
        archivo.seek(pos)
        assert archivo.write(memoryview(datos)[pos:])==len(datos)-pos
        archivo.seek(0)
        assert archivo.read()==datos
    r['bytes']=len(datos)
    r['duracion_s']=r['cuadros']/30
    r['inicio_presentacion_s']=0
    r['escala_temporal']=30000
    r['ticks_por_cuadro']=1000
    marca.write_text(json.dumps(r,ensure_ascii=False,separators=(',',':'))+'\n',encoding='utf-8')
    print(clave, r['cuadros'], 'cuadros de 1000 ticks a 30 fps')


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--montaje',choices=CLAVES)
    args=parser.parse_args()
    for k in ([args.montaje] if args.montaje else CLAVES):
        ajustar(k)
