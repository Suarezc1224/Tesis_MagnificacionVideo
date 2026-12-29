"""Control de muestreo en cuatro escenas. Solo lee las series procesadas y el lote de referencia."""
from pathlib import Path
import json
import math
from statistics import median
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
import informe
from avi import DATA, filas, revisar

PREV = DATA / 'resultados' / 'SinteticosFPS'
OUT = PREV.with_name('SinteticosFPSControl')
TASAS = (30, 1000)
NOMBRES = ('Círculo horizontal', 'Cuadrado vertical', 'Círculo rojo', 'Cuadrado azul')
CASOS = dict(zip(informe.ENCUESTA, NOMBRES))


def clave(r):
    return r['escena'], r['metodo'], int(r['alpha'])


def fase(d):
    return (d+180)%360-180


def relativa(a, b):
    return 100*(b-a)/a


def amplitud(x, f):
    """Magnitud del ajuste en la malla común, 10 Hz y un número entero de ciclos."""
    assert len(x)==100 and f in (1.2, 2)
    w = 2*math.pi*f/10
    m = math.fsum(x)/len(x)
    a = math.fsum((v-m)*math.sin(w*i) for i,v in enumerate(x))
    b = math.fsum((v-m)*math.cos(w*i) for i,v in enumerate(x))
    return 2*math.hypot(a,b)/len(x)


def validar(plan, completo):
    assert len(plan)==8 and sum(int(r['n']) for r in plan)==41200
    fuentes = {}
    for r in plan:
        nombre,fs = r['nombre'],int(r['fs'])
        ruta = OUT/nombre/str(fs)
        assert nombre in CASOS and fs in TASAS
        orig = json.loads((ruta/'origen.json').read_text(encoding='utf-8'))
        assert orig['perfil']=='Archival' and orig['archivo']==r['ruta']
        assert orig['bytes']==(DATA/r['ruta']).stat().st_size and orig['error_max']==0
        assert orig['cuadros']==10*fs and abs(orig['fps']-fs)<1e-5
        assert orig['comunes']==(100 if fs==1000 else 0)
        m = informe.medicion(ruta/'Entrada.json',r)
        assert m['sin_seguimiento']==0 and abs(m['pico_Hz']-m['f0_Hz'])<1e-8
        fuentes[nombre,fs]=m
        if completo:
            assert len(list(ruta.glob('*.avi')))==9
            assert len(list(ruta.glob('*_RGB8.mat')))==9
    for nombre in CASOS:
        assert fuentes[nombre,30]['comunes']==fuentes[nombre,1000]['comunes']
    return fuentes


def calcular(pares, fuentes, completo):
    prev = {clave(r):r for r in filas(PREV/'comparacion.csv')}
    assert len(prev)==36
    efectos, detalle = [], []
    for r in pares:
        escena,metodo,alpha=clave(r)
        origen = prev[clave(r)]
        assert r['unidad']==origen['unidad'] and r['senal']==origen['senal']
        fila = dict(escena=escena, metodo=metodo, alpha=alpha, senal=r['senal'], unidad=r['unidad'],
                    f0_Hz=r['f0_Hz'], cambio_anterior_pct=float(origen['cambio_pct']),
                    delta_R_anterior_dB=float(origen['delta_arm_res_dB']),delta_R_AVI_dB=r['delta_arm_res_dB'])
        pre, video, datos = [], [], []
        for fs in TASAS:
            entrada = fuentes[escena,fs]
            ruta = DATA/r['video_'+str(fs)]
            assert ruta.is_relative_to(OUT) and ruta.stem==f'{metodo}_a{alpha}'
            s = json.loads(ruta.with_suffix('.json').read_text(encoding='utf-8'))
            assert ruta.with_name(ruta.stem+'_RGB8.mat').stat().st_size>0
            assert s['lecturas']==(300 if fs==30 else (2500 if r['f0_Hz']==1.2 else (10000 if metodo=='Riesz' else 500)))
            if fs==1000 and completo:
                revisar(ruta,10000,s['lecturas'])
            z = s['antes_avi']
            for m in (z,s):
                assert m['sin_seguimiento']==0 and len(m['comunes'])==100
                assert m['amplitud']>0 and all(math.isfinite(m[k]) for k in ('fase_deg','arm_res_dB','rms_residuo','pico_Hz'))
            pre.append(z['comunes'])
            video.append(s['comunes'])
            g = z['amplitud']/entrada['amplitud']
            fila[f'A_entrada_{fs}'] = entrada['amplitud']
            fila[f'A_RGB8_{fs}'] = z['amplitud']
            fila[f'G_RGB8_{fs}'] = g
            fila[f'G_AVI_{fs}'] = r[f'G{fs}']
            fila[f'fase_RGB8_{fs}_deg'] = fase(z['fase_deg']-entrada['fase_deg'])
            fila[f'pico_RGB8_{fs}_Hz'] = z['pico_Hz']
            fila[f'R_entrada_{fs}_dB'] = entrada['arm_res_dB']
            fila[f'R_RGB8_{fs}_dB'] = z['arm_res_dB']
            fila[f'residuo_RGB8_{fs}'] = z['rms_residuo']
            fila[f'extremos_RGB8_{fs}_pct'] = z['extremos_pct']
            fila[f'G_comun_{fs}'] = amplitud(z['comunes'],r['f0_Hz'])/amplitud(entrada['comunes'],r['f0_Hz'])
            datos.append([round(x,7) for x in z['comunes']])
        fila['cambio_RGB8_pct'] = relativa(fila['G_RGB8_30'],fila['G_RGB8_1000'])
        fila['cambio_AVI_pct'] = r['cambio_pct']
        fila['efecto_AVI_pp'] = r['cambio_pct']-fila['cambio_RGB8_pct']
        fila['cambio_comun_pct'] = relativa(fila['G_comun_30'],fila['G_comun_1000'])
        fila['delta_fase_deg'] = fase(fila['fase_RGB8_1000_deg']-fila['fase_RGB8_30_deg'])
        fila['delta_R_entrada_dB'] = fila['R_entrada_1000_dB']-fila['R_entrada_30_dB']
        fila['delta_R_RGB8_dB'] = fila['R_RGB8_1000_dB']-fila['R_RGB8_30_dB']
        fila['D_RGB8_dB'] = fila['delta_R_RGB8_dB']-fila['delta_R_entrada_dB']
        for etiqueta,mallas in [('RGB8',pre),('AVI',video)]:
            d = [a-b for a,b in zip(*mallas)]
            fila['rms_comun_'+etiqueta] = math.sqrt(math.fsum(x*x for x in d)/len(d))
            fila['max_comun_'+etiqueta] = max(map(abs,d))
        efectos.append(fila)
        detalle.append(dict(fila=fila, muestras=datos, archivos=[r['video_30'],r['video_1000']]))
    return efectos,detalle


def resumen(efectos):
    salida = []
    for grupo in ('Movimiento','Color','Todas'):
        for m in (*informe.METODOS,'Todos'):
            sub=[r for r in efectos if (m=='Todos' or r['metodo']==m) and
                 (grupo=='Todas' or (r['unidad']=='px')==(grupo=='Movimiento'))]
            if not sub:
                continue
            s = dict(familia=grupo,metodo=m,pares=len(sub))
            for k in ('cambio_RGB8_pct','cambio_AVI_pct','cambio_anterior_pct','cambio_comun_pct','delta_fase_deg','delta_R_RGB8_dB','D_RGB8_dB'):
                s['mediana_'+k] = median(r[k] for r in sub)
                s['mediana_abs_'+k] = median(abs(r[k]) for r in sub)
            s['max_abs_RGB8_pct']=max(abs(r['cambio_RGB8_pct']) for r in sub)
            s['positivos_RGB8']=sum(r['cambio_RGB8_pct']>0 for r in sub)
            s['positivos_D']=sum(r['D_RGB8_dB']>0 for r in sub)
            salida.append(s)
    return salida


def ejecutar(completo):
    plan=filas(OUT/'plan.csv')
    fuentes=validar(plan,completo)
    # La ruta solo se redirige dentro de este proceso de lectura. La corrida anterior es de solo lectura.
    informe.OUT=OUT
    medidas,pares=informe.medir()
    efectos,detalle=calcular(pares,fuentes,completo)
    assert len(efectos)==len({clave(r) for r in efectos})
    if completo:
        assert len(medidas)==72 and len(efectos)==36 and sum(r['cuadros'] for r in medidas)==370800
        assert len({m['video'] for m in medidas})==72
        assert {clave(r) for r in efectos}=={(s,m,a) for s in CASOS for m in informe.METODOS for a in informe.ALPHAS}
    for archivo,filas_csv in [('metricas',medidas),('comparacion',pares),('resumen',informe.resumen(pares)),
                              ('efecto_fps',efectos),('resumen_control',resumen(efectos))]:
        informe.tabla(archivo+'.csv',filas_csv)
    print(len(medidas),'videos,',len(efectos),'pares,',sum(r['cuadros'] for r in medidas),'cuadros')
    if completo:
        from visor_control import publicar
        publicar(OUT,plan,detalle,fuentes,resumen(efectos),CASOS)


if __name__=='__main__':
    ejecutar('--final' in sys.argv)
