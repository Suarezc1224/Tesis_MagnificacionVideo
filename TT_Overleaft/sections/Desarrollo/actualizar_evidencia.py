"""Transcribe evidencia existente a la tesis; no ejecuta magnificación.

La fuente canónica es Desarrollo/datos y Desarrollo/figuras, en la raíz
del repositorio. Ejecutar de nuevo sólo al adoptar un nuevo ensayo documentado.
"""
from pathlib import Path
import csv
import hashlib
import json
import math
import shutil

HERE = Path(__file__).resolve().parent
THESIS = HERE.parents[1]
SOURCE = THESIS.parent / 'Desarrollo'
FIGURES = THESIS / 'figures/desarrollo'
FIGURES.mkdir(parents=True, exist_ok=True)
DATA = HERE / 'datos'
DATA.mkdir(exist_ok=True)

def load_csv(name):
    with (SOURCE / 'datos' / name).open(encoding='utf-8-sig', newline='') as f:
        return list(csv.DictReader(f))

rows = load_csv('metricas.csv')
responses = load_csv('respuesta_filtros.csv')
cases = [('video_barra_horizontal', 'Barra', 'píxeles'),
         ('video_rectangulo_vertical', 'Rectángulo', 'píxeles'),
         ('video_circulo_brillo', 'Brillo', 'intensidad normalizada')]
methods = ['Entrada', 'EVM_Ideal', 'EVM_Butterworth', 'EVM_IIR',
           'PVM_FIRWindowBP', 'PVM_differenceOfButterworths',
           'PVM_differenceOfIIR', 'Riesz_Butterworth']
controls = ['EVM_control0', 'PVM_control0', 'Riesz_control0']
labels = {'Entrada': 'Entrada', 'EVM_Ideal': 'EVM ideal',
          'EVM_Butterworth': 'EVM BW', 'EVM_IIR': 'EVM IIR',
          'PVM_FIRWindowBP': 'PVM FIR', 'PVM_differenceOfButterworths': 'PVM BW',
          'PVM_differenceOfIIR': 'PVM IIR', 'Riesz_Butterworth': 'Riesz BW',
          'EVM_control0': 'EVM', 'PVM_control0': 'PVM FIR', 'Riesz_control0': 'Riesz'}
assert len(rows) == 33
for video, _, _ in cases:
    group = {r['metodo']: r for r in rows if r['video'] == video}
    assert set(group) == set(methods + controls)
    baseline = float(group['Entrada']['amplitud_2Hz'])
    assert baseline > 0
    for method, row in group.items():
        assert float(row['fps']) == 30
        gain = float(row['amplitud_2Hz']) / baseline
        assert math.isclose(gain, float(row['ganancia_entrada']), rel_tol=1e-8)
        n = 289 if method == 'EVM_Ideal' else (290 if method.startswith('EVM_') else 300)
        assert int(row['cuadros']) == n

tables = []
for video, title, unit in cases:
    group = {r['metodo']: r for r in rows if r['video'] == video}
    text = [r'\begin{table}[htbp]', r'\centering', r'\small',
            '\\caption[Mediciones de '+title.lower()+']{'+title+
            ': mediciones de las salidas con $\\alpha=15$ y de la entrada; $A$ se expresa en '+unit+
            ', $G$ es la ganancia respecto al AVI de entrada, $f$ se expresa en hercios y $E_p$ en intensidad. '
            'Elaboración propia a partir de \\texttt{metricas.csv}.}',
            r'\label{tab:des_mediciones_'+video+'}',
            r'\setlength{\tabcolsep}{4pt}',
            r'\begin{tabularx}{\linewidth}{@{}Xrrrrr@{}}', r'\toprule',
            r'Método & $A$ & $G$ & $f$ & $E_p$ & Cuadros \\', r'\midrule']
    for method in methods:
        r = group[method]
        text.append(f"{labels[method]} & {float(r['amplitud_2Hz']):.5f} & "
                    f"{float(r['ganancia_entrada']):.3f} & {float(r['frecuencia_Hz']):.4f} & "
                    f"{float(r['rmse_perfil_media']):.5f} & {r['cuadros']} \\\\")
    text += [r'\bottomrule', r'\end{tabularx}', r'\end{table}']
    tables.append('\n'.join(text))
(HERE/'tablas_mediciones.tex').write_text('\n\n'.join(tables)+'\n',encoding='utf-8-sig')

text = [r'\begin{table}[htbp]',r'\centering',r'\small',
        r'\caption[Controles con parámetro nulo]{Controles con $\alpha=0$: ganancia respecto a la entrada y error espacial medio en intensidad. Elaboración propia a partir de los AVI medidos; EVM no constituye un control puro de reconstrucción por la regla de la ecuación~\eqref{eq:des_ganancia_codigo}.}',
        r'\label{tab:des_controles}',r'\begin{tabularx}{\linewidth}{@{}XXrr@{}}',
        r'\toprule',r'Entrada & Control & $G$ & $E_p$ \\',r'\midrule']
for video, title, _ in cases:
    group={r['metodo']:r for r in rows if r['video']==video}
    for method in controls:
        r=group[method]
        text.append(f"{title} & {labels[method]} & {float(r['ganancia_entrada']):.3f} & "
                    f"{float(r['rmse_perfil_media']):.5f} \\\\")
text += [r'\bottomrule',r'\end{tabularx}',r'\end{table}']
(HERE/'tabla_controles.tex').write_text('\n'.join(text)+'\n',encoding='utf-8-sig')

text = [r'\begin{table}[htbp]',r'\centering',r'\small',
        r'\caption[Respuesta temporal aislada a 2 Hz]{Respuesta temporal aislada a $2$~Hz con $\alpha=15$: módulo y fase del filtro y de la suma implementada, denominada $G_t$. Los valores no incluyen efectos espaciales. Elaboración propia a partir de \texttt{respuesta\_filtros.csv}.}',
        r'\label{tab:des_respuesta_temporal}',r'\setlength{\tabcolsep}{4pt}',
        r'\begin{tabularx}{\linewidth}{@{}Xrrrr@{}}',r'\toprule',
        r'Variante & $|H|$ & $\arg H$ ($^\circ$) & $|G_t|$ & $\arg G_t$ ($^\circ$) \\',r'\midrule']
response_ids = ['EVM_Ideal_finito_N290_desfase1', 'EVM_Butterworth',
                'EVM_IIR_r1_04_r2_005', 'PVM_FIR_circular_N300',
                'PVM_differenceOfButterworths', 'PVM_differenceOfIIR',
                'Riesz_Butterworth_pasobanda']
response_by_id = {r['Metodo']:r for r in responses}
for response_id, method in zip(response_ids, methods[1:]):
    r=response_by_id[response_id]
    text.append(f"{labels[method]} & {float(r['ModuloH']):.4f} & {float(r['FaseH']):.3f} & "
                f"{float(r['ModuloG']):.4f} & {float(r['FaseG']):.3f} \\\\")
text += [r'\bottomrule',r'\end{tabularx}',r'\end{table}']
(HERE/'tabla_respuesta_temporal.tex').write_text('\n'.join(text)+'\n',encoding='utf-8-sig')

sources = []
for name in ['metricas.csv','respuesta_filtros.csv']:
    src=SOURCE/'datos'/name
    shutil.copy2(src,DATA/name)
    sources.append(src)
for name in ['respuesta_temporal','etapas_pvm_video1','series_etapas_pvm_video1',
             'comparacion_video1','comparacion_video2','comparacion_video3']:
    src=SOURCE/'figuras'/(name+'.pdf')
    assert src.is_file()
    shutil.copy2(src,FIGURES/src.name)
    sources.append(src)
manifest = {'tipo':'Transcripción de evidencia existente, sin volver a ejecutar algoritmos',
            'mediciones':len(rows),'variantes_alpha15':21,'controles_alpha0':9,
            'fuentes':[{'ruta':p.relative_to(THESIS.parent).as_posix(),
                        'sha256':hashlib.sha256(p.read_bytes()).hexdigest()} for p in sources]}
(DATA/'procedencia_evidencia.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print('Tablas generadas desde 33 mediciones; seis figuras y dos CSV copiados sin cambios.')
