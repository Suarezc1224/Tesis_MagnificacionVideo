"""Comprobar periodicidad en MJPEG de MATLAB y cerrar salidas periódicas sin recodificar."""
from pathlib import Path
import csv
import struct
import sys

ROOT = Path(__file__).resolve().parents[3]
DATA = ROOT / 'Data'
OUT = DATA / 'resultados/SinteticosFPS'
SOURCE = DATA / 'Originales/Sinteticos/1000fps'


def filas(path):
    with path.open(encoding='utf-8-sig', newline='') as f:
        return list(csv.DictReader(f))


def revisar(path, n, periodo):
    # Los AVI de MATLAB de este lote son RIFF de un solo segmento, sin audio.
    assert n % periodo == 0
    with path.open('rb') as f:
        h = f.read(65824)
        def u(pos):
            return struct.unpack_from('<I', h, pos)[0]
        assert h[:4] == b'RIFF' and h[188:192] == b'MJPG' and h[-4:] == b'movi'
        assert u(4)+8 == path.stat().st_size
        assert u(32) == 1000 and u(132) == 1000*u(128)
        assert u(48) == u(140) == u(256) == u(280) == n
        assert u(252) == 32+8*n and u(65816)+65820 == u(244)+u(252)
        offsets, tam = [], []
        for _ in range(periodo):
            offsets.append(f.tell()-65820)
            tipo, m = struct.unpack('<4sI', f.read(8))
            assert tipo == b'00dc' and m>0 and m%2 == 0 and f.read(2) == b'\xff\xd8'
            tam.append(m)
            f.seek(m-2,1)
        tramo = f.tell()-65824
        assert 65824+tramo*(n//periodo) == u(244)
        if periodo<n:
            f.seek(65824)
            primer = f.read(tramo)
            for j in range(1,n//periodo):
                assert f.read(tramo) == primer, (path, j)
        assert f.tell() == u(244)
        head = f.read(32)
        assert head == struct.pack('<4sIII4sQI', b'ix00', 24+8*n, 0x1000002, n, b'00dc', 65820, 0)
        ix = f.read(8*n)
        assert f.read(8) == struct.pack('<4sI',b'idx1',16*n)
        idx = f.read(16*n)
        for k in range(n):
            j, i = divmod(k, periodo)
            pos = offsets[i]+j*tramo
            assert struct.unpack_from('<II',ix,8*k)==(pos+8,tam[i])
            assert struct.unpack_from('<4sIII',idx,16*k)==(b'00dc',0,pos,tam[i])
        assert not f.read(1)
        return bytearray(h), tramo, offsets, tam


def completar(path, periodo, n, *, control=False):
    # Solo sobre la salida privada del escritor, nunca sobre originales.
    destino = OUT.with_name('SinteticosFPSControl') if control else OUT
    assert path.resolve().is_relative_to(destino.resolve()) and path.name.endswith('_trabajo.avi')
    h, tramo, offsets, tam = revisar(path, periodo, periodo)
    if periodo==n:
        return
    assert n%periodo==0 and periodo>0
    total = 65824+tramo*(n//periodo)
    assert total+40+24*n < 2**31
    with path.open('r+b') as f:
        f.seek(65824)
        datos = f.read(tramo)
        for _ in range(1,n//periodo):
            f.write(datos)
        assert f.tell()==total
        f.write(struct.pack('<4sIII4sQI',b'ix00',24+8*n,0x1000002,n,b'00dc',65820,0))
        idx=bytearray()
        for k in range(n):
            j, i = divmod(k,periodo)
            pos = offsets[i]+j*tramo
            f.write(struct.pack('<II',pos+8,tam[i]))
            idx.extend(struct.pack('<4sIII',b'00dc',0,pos,tam[i]))
        f.write(struct.pack('<4sI',b'idx1',len(idx)))
        f.write(idx)
        campos = {4:f.tell()-8, 48:n, 140:n, 244:total, 252:32+8*n, 256:n, 280:n,
                  65816:total+32+8*n-65820}
        for off,num in campos.items():
            struct.pack_into('<I',h,off,num)
        f.seek(0)
        f.write(h)
    revisar(path,n,periodo)


def preparar():
    OUT.mkdir(exist_ok=True)
    originales = {r['video']:r for r in filas(DATA/'inventario_originales.csv') if r['estado']=='disponible'}
    lista=[]
    for r in filas(SOURCE/'Control_1000fps.csv'):
        p = SOURCE / r['archivo']
        nombre = p.stem.removesuffix('_1000fps')
        n = int(r['cuadros'])
        f = float(r['objetivo_Hz'])
        familia = 'IQ' if f==1.2 else ('Y' if 'brillo' in nombre else 'Movimiento')
        periodo = n if 'ruido' in nombre else (2500 if f==1.2 else 500)
        assert p.stat().st_size == int(r['bytes'])
        revisar(p,n,periodo)
        ruta = p.relative_to(DATA).as_posix()
        otra = originales[ruta]['entrada_relacionada']
        assert (DATA/otra).stat().st_size == int(originales[otra]['bytes'])
        print(nombre,n,periodo,otra,flush=True)
        for fs,archivo in [(30,otra),(1000,ruta)]:
            num = n*fs//1000
            lista.append([nombre,archivo,fs,num,num if fs==30 else periodo,int(r['alto']),int(r['ancho']),
                          f,familia,0.9 if f==1.2 else 1,2.3 if f==1.2 else 3,
                          float(r['amplitud']) if fs==1000 else 'NaN'])
    assert len(lista)==26 and sum(r[3] for r in lista)==128750
    with (OUT/'plan.csv').open('x',encoding='utf-8',newline='') as f:
        w=csv.writer(f)
        w.writerow('nombre ruta fs n periodo alto ancho f0 modo baja alta referencia'.split())
        w.writerows(lista)


if __name__=='__main__':
    if sys.argv[1:]==['plan']:
        preparar()
    elif len(sys.argv)==5 and sys.argv[1]=='cerrar':
        completar(Path(sys.argv[2]),int(sys.argv[3]),int(sys.argv[4]))
    elif len(sys.argv)==5 and sys.argv[1]=='cerrar-control':
        completar(Path(sys.argv[2]),int(sys.argv[3]),int(sys.argv[4]),control=True)
    else:
        raise SystemExit('Usar plan o cerrar archivo periodo total')
