"""Genera el visor y la lectura técnica a partir de la corrida cerrada de la encuesta."""
from pathlib import Path
import argparse
import csv
import json
import math
import re

AQUI = Path(__file__).resolve().parent
DATA = AQUI.parents[2] / 'Data'
BASE = DATA / 'resultados' / 'SinteticosFPS'
CONTROL = DATA / 'ComparacionFPS' / 'SinteticosFPSControl'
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


def leer(nombre, base=BASE):
    with (base / (nombre + '.csv')).open(encoding='utf-8-sig', newline='') as f:
        return list(csv.DictReader(f))


def cargar(base=BASE):
    assert base in (BASE, CONTROL)
    originales = leer('metricas', base)
    pares = leer('comparacion', base)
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
                if base == BASE:
                    assert float(x['rms_residuo_1000']) < float(x['rms_residuo_30'])
                resultados.append(r)
                vistas[clave].append(r)
    if base == BASE:
        assert sum(x['D_dB'] > 0 for x in resultados) == 20
        assert sum(x['delta_G_pct'] > 0 for x in resultados) == 15
    else:
        efectos = {(x['escena'][:3],x['metodo'],int(x['alpha'])):x for x in leer('efecto_fps',base)}
        assert set(efectos) == set(p)
        for r in resultados:
            e = efectos[r['escena'],r['metodo'],r['alpha']]
            for fs in TASAS:
                y = m[r['escena'],r['metodo'],r['alpha'],fs]
                assert y['origen'] == f"Originales/Sinteticos/FPSControl/{e['escena']}_{fs}fps.mj2"
                assert y['video'] == f"resultados/SinteticosFPSControl/{e['escena']}/{fs}/{r['metodo']}_a{r['alpha']}.avi"
                assert r[f'G{fs}'] == float(e[f'G_AVI_{fs}'])
            assert math.isclose(r['delta_G_pct'],float(e['cambio_AVI_pct']),abs_tol=1e-9)
            r['cambio_RGB8_pct'] = float(e['cambio_RGB8_pct'])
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


def controles(vistas, m, base=BASE):
    out = base/'Comparativos'
    assert {f.stem for f in out.glob('*.mp4')} == set(vistas)
    assert {f.stem for f in out.glob('*.json')} == set(vistas)
    reportes = []
    for clave in vistas:
        escena, a = clave[:3], int(clave[-2:])
        c = json.loads((out/f'{clave}.json').read_text(encoding='utf-8'))
        assert c['escena'] == escena and c['alpha'] == a
        assert c['bytes'] == (out/f'{clave}.mp4').stat().st_size
        assert (c['ancho'], c['alto'], c['fps'], c['normal']) == (1920,1080,30,300)
        assert c['lento'] == (500 if escena in ('O01','O02') else 834)
        assert c['cuadros'] == c['normal'] + c['lento']
        assert abs(c['duracion_s']*30 - c['cuadros']) < .5
        if base == CONTROL:
            assert c.get('inicio_presentacion_s') == 0, 'Ejecutar Control/reloj_mp4.py antes de publicar'
            assert c['escala_temporal'] == 30*c['ticks_por_cuadro']
            assert c['coleccion'] == CONTROL.name
            assert c['coincidencias_originales'] == [100,math.ceil(c['lento']/100)]
        for i, fs in enumerate(TASAS):
            origen = m[escena,'EVM',a,fs]['origen']
            assert c['fuentes'][i] == [origen] + [m[escena,h,a,fs]['video'] for h in METODOS]
            assert len(c['rms_max_panel'][i]) == 4 and max(c['rms_max_panel'][i]) <= 8
            if base == CONTROL:
                for nombre, campo, original in [('amplitudes','salida',float(m[escena,'EVM',a,fs]['entrada'])),
                                                 ('ganancias','ganancia',1.)]:
                    esperado = [original] + [float(m[escena,h,a,fs][campo]) for h in METODOS]
                    assert all(math.isclose(x,y,abs_tol=1e-10) for x,y in zip(c[nombre][i],esperado,strict=True))
        reportes.append(c)
    return reportes


def nota_inicial(clave):
    if clave.startswith('O01'):
        return 'PVM logra la mayor ganancia de movimiento. La entrada de 1000 fps ya tiene una relación armónico/residuo 20,06 dB mayor. Observa cuánto queda en D.'
    if clave.startswith('O02'):
        return 'Los tres métodos desplazan más píxeles a 1000 fps. La ganancia baja porque la amplitud del original también aumenta, de 0,173 a 0,196 px.'
    if clave.startswith('O05'):
        if clave.endswith('20'):
            return 'A 1000 fps, EVM y Riesz superan 36 dB en el canal rojo. PVM alcanza 30,78 dB. La ganancia de los tres baja al cambiar de tasa.'
        return 'Los tres métodos reducen la ganancia a 1000 fps. El original ya mejora 3,92 dB en la relación armónico/residuo.'
    if clave.endswith('20'):
        return 'En el canal azul, los tres métodos acercan más píxeles a los extremos de nivel. El ajuste empeora frente a α = 10 a ambas tasas.'
    return 'El canal azul presenta mayor ganancia a 1000 fps en los tres métodos. Con α = 10 se obtiene el mejor ajuste de los tres valores evaluados a ambas tasas.'


def visor(vistas, base=BASE):
    columnas = ['G30','G1000','delta_G_pct','delta_R_salida_dB','D_dB']
    datos = {k: [[r['metodo']] + [r[x] for x in columnas] for r in filas]
             for k, filas in vistas.items()}
    html = (AQUI / 'visor.html').read_text(encoding='utf-8')
    html = html.replace('/*DATOS*/{}', json.dumps(datos, separators=(',',':')))
    html = html.replace('/*ESCENAS*/{}', json.dumps(ESCENAS, ensure_ascii=False))
    assert all((base/n).is_file() for n in ('informe.html','comparacion.csv','metricas.csv'))
    if base == CONTROL:
        assert (base/'Informe_control_fps.pdf').is_file() and (base/'efecto_fps.csv').is_file()
        html = html.replace('Analisis_1000fps.pdf','../Informe_control_fps.pdf')
        html = html.replace('Contraste_por_par.csv','../efecto_fps.csv')
        html = html.replace('Magnificación de video · Encuesta','Control · Originales MJ2 sin pérdidas')
        html = html.replace('<title>Sintéticos de la encuesta','<title>Control con originales MJ2')
        html = html.replace('Ganancia medida','Ganancia medida en los AVI')
        html = html.replace('Resultados nativos','Análisis del control')
        html = html.replace('<!--INICIO-->','<a href="../../00_Inicio.html">Índice general</a>')
        notas = {}
        for clave, filas in vistas.items():
            r = max(filas, key=lambda x: abs(x['delta_G_pct']))
            notas[clave] = (f"En {r['metodo']}, el cambio de ganancia entre tasas fue de "
                            f"{porcentaje(r['delta_G_pct'])} en los AVI y de "
                            f"{porcentaje(r['cambio_RGB8_pct'])} antes de comprimir la salida.")
    else:
        notas = {clave: nota_inicial(clave) for clave in vistas}
    html = html.replace('/*NOTAS*/{}',json.dumps(notas,ensure_ascii=False))
    (base/'Comparativos'/'index.html').write_text(html, encoding='utf-8')


def porcentaje(x):
    return f'{x:+.3f} %'.replace('.',',').replace('-','−')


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
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--control',action='store_true',help='Validar y publicar solo los montajes de originales MJ2')
    if parser.parse_args().control:
        _, vistas, _, m = cargar(CONTROL)
        informes = controles(vistas, m, CONTROL)
        visor(vistas, CONTROL)
        print(len(informes), 'MP4 del control,', sum(c['cuadros'] for c in informes), 'cuadros')
    else:
        publicar()
