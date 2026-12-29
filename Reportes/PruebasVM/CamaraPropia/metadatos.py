"""Leer las tablas MP4 y contrastar con las muestras RTMD Sony. Solo para este lote."""
from pathlib import Path
import csv, json, re, struct
import numpy as np

ROOT = Path(__file__).resolve().parents[3]
D = ROOT/'Data/resultados/CamaraPropia'
SRC = ROOT/'Data/Originales/CamaraPropia'


def registros(b, key, fmt='II'):
    i = b.index(key)
    n, = struct.unpack_from('>I', b, i+8)
    s = struct.Struct('>'+fmt)
    return [s.unpack_from(b, i+12+j*s.size) for j in range(n)]


def sony(f,b,n):
    # Una sola regla stsc, tamaño fijo y offsets de 32 bits en el tramo rtmd.
    b=b[b.index(b'rtmd'):]
    (ini,por_grupo,ref),=registros(b,b'stsc','III')
    tam,total=struct.unpack_from('>II',b,b.index(b'stsz')+8)
    assert ini==1 and total==n and tam
    fps=[]; iso=[]; expos=[]
    for off, in registros(b,b'stco','I'):
        f.seek(off)
        for _ in range(por_grupo):
            dato=f.read(tam)
            i=int.from_bytes(dato[:2],'big')
            while dato[i:i+4]==bytes.fromhex('060e2b34'):
                assert dato[i+16]==131
                end=i+20+int.from_bytes(dato[i+17:i+20],'big')
                i+=20
                while i<end:
                    key,size=struct.unpack_from('>HH',dato,i)
                    i+=4
                    v=dato[i:i+size]
                    if key==0x8106:
                        a,c=struct.unpack('>II',v)
                        fps.append(a/c)
                    if key==0x810B:
                        iso.append(int.from_bytes(v,'big'))
                    if key==0x8109:
                        expos.append(v.hex())
                    i+=size
                assert i==end
    assert len(fps)==n and len(set(fps))==1
    return dict(fps_rtmd=fps[0],n_rtmd=len(fps),iso='|'.join(map(str,sorted(set(iso)))),
                exposicion_hex='|'.join(sorted(set(expos))))


def leer(p):
    with p.open('rb') as f:
        f.seek(-32768,2)
        b=f.read()
        b=b[b.index(b'moov'):]
        start=b.index(b'trak')
        v=b[start:start+int.from_bytes(b[start-4:start],'big')-4]
        assert b'vide' in v
        w,h=struct.unpack_from('>HH',v,v.index(b'avc1')+28)
        scale,dur=struct.unpack_from('>II',v,v.index(b'mdhd')+16)
        n,=struct.unpack_from('>I',v,v.index(b'stsz')+12)
        dt=np.array([t for k,t in registros(v,b'stts') for _ in range(k)])
        pts=np.cumsum(dt)-dt
        if b'ctts' in v:
            pts+=np.array([t for k,t in registros(v,b'ctts','Ii') for _ in range(k)])
        intervalos=np.diff(np.sort(pts))
        assert len(dt)==n and min(intervalos)>0
        modelo=xml=modo=formato=''
        datos=dict(fps_rtmd='',n_rtmd='',iso='',exposicion_hex='')
        if b'rtmd' in b:
            def campo(key):
                return re.search(key+b'="([^"]+)"',b)[1].decode()
            xml=int(campo(b'captureFps').rstrip('p'))
            formato=int(campo(b'formatFps').rstrip('p'))
            modelo=campo(b'modelName')
            modo=re.search(b'<RecordingMode type="([^"]+)"',b)[1].decode()
            assert n==int(re.search(b'<Duration value="(\\d+)"',b)[1])
            datos=sony(f,b,n)
            assert datos['fps_rtmd']==xml and scale/np.median(intervalos)==formato
        return dict(archivo=p.name,bytes=p.stat().st_size,ancho=w,alto=h,n_mp4=n,
                    fps_serie=round(scale/np.median(intervalos),6),fps_media_stts=round(n*scale/sum(dt),6),
                    dt_min_ms=round(min(intervalos)*1000/scale,5),dt_max_ms=round(max(intervalos)*1000/scale,5),
                    duracion_mdhd_s=dur/scale,modelo=modelo,modo=modo,captura_xml=xml,formato_xml=formato,**datos)


if __name__=='__main__':
    filas=[leer(p) for p in sorted(SRC.glob('*.mp4'))]
    for r in filas:
        print(r['archivo'],r['n_mp4'],r['fps_serie'],r['dt_min_ms'],r['dt_max_ms'],r['n_rtmd'],r['iso'])
    with (D/'mp4.csv').open('x',newline='',encoding='utf-8') as f:
        w=csv.DictWriter(f,fieldnames=filas[0])
        w.writeheader()
        w.writerows(filas)
