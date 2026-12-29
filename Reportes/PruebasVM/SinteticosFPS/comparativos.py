"""Genera el visor y la lectura técnica a partir de la corrida cerrada de la encuesta."""
from pathlib import Path
import csv
import json
import re

AQUI = Path(__file__).resolve().parent
DATA = AQUI.parents[2] / 'Data'
BASE = DATA / 'resultados' / 'SinteticosFPS'
OUT = BASE / 'Comparativos'
LOG = 'lote_20261229_003727.log'
ESCENAS = {
    'O01': 'Círculo · Movimiento horizontal',
    'O02': 'Cuadrado · Movimiento vertical',
    'O05': 'Círculo · Canal rojo',
    'O06': 'Cuadrado · Canal azul',
}
METODOS = ('EVM', 'PVM', 'Riesz')
ALPHAS = (5, 10, 20)
TASAS = (30, 1000)


def leer(nombre):
    with (BASE / (nombre + '.csv')).open(encoding='utf-8-sig', newline='') as f:
        return list(csv.DictReader(f))


def cargar():
    originales = leer('metricas')
    pares = leer('comparacion')
    assert len(originales) == 72 and len(pares) == 36
    m = {(r['escena'][:3], r['metodo'], int(r['alpha']), int(r['fps'])): r for r in originales}
    p = {(r['escena'][:3], r['metodo'], int(r['alpha'])): r for r in pares}
    entradas, vistas, resultados = {}, {}, []
    for escena in ESCENAS:
        for a in ALPHAS:
            clave = f'{escena}_a{a:02}'
            vistas[clave] = []
            for metodo in METODOS:
                k = (escena, metodo, a)
                x = p[k]
                r = dict(escena=escena, metodo=metodo, alpha=a)
                for fs in TASAS:
                    y = m[(*k, fs)]
                    assert int(y['cuadros']) == fs*10 and int(y['sin_seguimiento']) == 0
                    assert float(y['pico_Hz']) == float(y['f0_Hz']) == float(y['pico_entrada_Hz'])
                    assert x[f'video_{fs}'] == y['video'] and (DATA / y['origen']).is_file()
                    assert float(x[f'G{fs}']) == float(y['ganancia'])
                    ent = (y['origen'], float(y['entrada']), float(y['arm_res_entrada_dB']))
                    assert entradas.setdefault((escena,fs), ent) == ent
                    r[f'G{fs}'] = float(y['ganancia'])
                    r[f'R_entrada_{fs}_dB'] = ent[2]
                    r[f'R_salida_{fs}_dB'] = float(y['arm_res_dB'])
                    r[f'cambio_R_{fs}_dB'] = float(y['arm_res_dB']) - ent[2]
                    r[f'bytes_{fs}'] = (DATA / y['video']).stat().st_size
                    r[f'fase_{fs}'] = float(y['cambio_fase_deg'])
                    r[f'extremos_{fs}'] = float(y['extremos_pct'])
                    r[f'amplitud_{fs}'] = float(y['salida'])
                r['delta_G_pct'] = float(x['cambio_pct'])
                r['delta_R_entrada_dB'] = r['R_entrada_1000_dB'] - r['R_entrada_30_dB']
                r['delta_R_salida_dB'] = float(x['delta_arm_res_dB'])
                r['D_dB'] = r['cambio_R_1000_dB'] - r['cambio_R_30_dB']
                assert abs(r['D_dB'] - (r['delta_R_salida_dB'] - r['delta_R_entrada_dB'])) < 1e-8
                assert abs(r['delta_G_pct'] - 100*(r['G1000']/r['G30']-1)) < 1e-8
                assert float(x['rms_residuo_1000']) < float(x['rms_residuo_30'])
                resultados.append(r)
                vistas[clave].append(r)
    assert sum(x['D_dB'] > 0 for x in resultados) == 20
    assert sum(x['delta_G_pct'] > 0 for x in resultados) == 15
    return entradas, vistas, resultados, m


def tiempos():
    texto = (BASE/LOG).read_text(errors='replace').splitlines()
    grupos = {}
    actual = None
    for linea in texto:
        if 'alfas pendientes' in linea:
            hallado = re.search(r'\| (O\d\d)_\S+ (EVM|PVM|Riesz) (30|1000) fps \| 3 alfas pendientes', linea)
            actual = hallado.groups() if hallado else None
        seg = re.search(r'Grupo calculado en ([\d.]+) s', linea)
        if seg and actual and actual[0] in ESCENAS:
            assert actual not in grupos
            grupos[actual] = float(seg[1])
            actual = None
    assert len(grupos) == 20
    return grupos


def controles(vistas, m):
    assert {f.stem for f in OUT.glob('*.mp4')} == set(vistas)
    reportes = []
    for clave in vistas:
        escena, a = clave[:3], int(clave[-2:])
        c = json.loads((OUT/f'{clave}.json').read_text(encoding='utf-8'))
        assert c['escena'] == escena and c['alpha'] == a
        assert c['bytes'] == (OUT/f'{clave}.mp4').stat().st_size
        assert (c['ancho'], c['alto'], c['fps'], c['normal']) == (1920,1080,30,300)
        assert c['lento'] == (500 if escena in ('O01','O02') else 834)
        assert c['cuadros'] == c['normal'] + c['lento']
        assert abs(c['duracion_s']*30 - c['cuadros']) < .5
        for i, fs in enumerate(TASAS):
            origen = m[escena,'EVM',a,fs]['origen']
            assert c['fuentes'][i] == [origen] + [m[escena,h,a,fs]['video'] for h in METODOS]
            assert len(c['rms_max_panel'][i]) == 4 and max(c['rms_max_panel'][i]) <= 8
        reportes.append(c)
    return reportes


def visor(vistas):
    columnas = ['G30','G1000','delta_G_pct','delta_R_salida_dB','D_dB']
    datos = {k: [[r['metodo']] + [r[x] for x in columnas] for r in filas]
             for k, filas in vistas.items()}
    html = (AQUI / 'visor.html').read_text(encoding='utf-8')
    html = html.replace('/*DATOS*/{}', json.dumps(datos, separators=(',',':')))
    html = html.replace('/*ESCENAS*/{}', json.dumps(ESCENAS, ensure_ascii=False))
    assert all((BASE/n).is_file() for n in ('informe.html','comparacion.csv','metricas.csv'))
    (OUT / 'index.html').write_text(html, encoding='utf-8')


def detalle(rows):
    campos = ['escena','metodo','alpha','delta_G_pct','R_entrada_30_dB','R_entrada_1000_dB',
              'R_salida_30_dB','R_salida_1000_dB','cambio_R_30_dB','cambio_R_1000_dB',
              'delta_R_entrada_dB','delta_R_salida_dB','D_dB','bytes_30','bytes_1000']
    with (OUT/'Contraste_por_par.csv').open('w', newline='', encoding='utf-8-sig') as f:
        writer = csv.DictWriter(f, fieldnames=campos, extrasaction='ignore')
        writer.writeheader()
        writer.writerows(rows)


def publicar():
    from informe_tecnico import informe
    entradas, vistas, rows, m = cargar()
    control = controles(vistas,m)
    informe(OUT, entradas, rows, tiempos(), ESCENAS)
    detalle(rows)
    visor(vistas)
    print(len(control), 'MP4,', sum(c['cuadros'] for c in control), 'cuadros,',
          sum(c['bytes'] for c in control), 'bytes, RMS máximo',
          max(max(f) for c in control for f in c['rms_max_panel']))


if __name__ == '__main__':
    publicar()
