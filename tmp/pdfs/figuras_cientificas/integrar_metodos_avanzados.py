from pathlib import Path
import json,re,shutil

ROOT=Path(__file__).resolve().parents[3]
OUT=ROOT/'TT_Overleaft/figures/articulos'
SRC=ROOT/'tmp/pdfs/figuras_cientificas/fuentes'

# Las ilustraciones propias se mantienen separadas de los recortes originales.
for folder,names in [
 ('movimientos_grandes',['dvmag_concepto_propio','aceleracion_concepto_propio']),
 ('takeda',['takeda2018_jerk_ilustracion_propia','takeda2019_fa_ilustracion_propia','takeda2022_bvmf_esquema_propio'])]:
 for name in names:
  for ext in ['pdf','png']:
   f=SRC/folder/(name+'.'+ext)
   assert f.stat().st_size>1000
   shutil.copy2(f,OUT/f.name)

for folder,dest in [('movimientos_grandes','generar_conceptos_movimiento.py'),('takeda','generar_conceptos_takeda.py')]:
 text=(SRC/folder/'generar_ilustraciones_propias.py').read_text(encoding='utf-8-sig')
 if folder=='takeda': text=text.replace('ROOT=BASE.parents[4]','ROOT=BASE.parents[2]')
 if folder=='movimientos_grandes':
  text=text.replace('import numpy as np\nroot =','root =')
  text=text.replace("sys.path.insert(0, str(root/'tmp/python-plot'))","sys.path.insert(0, str(root/'tmp/python-plot'))\nimport numpy as np")
 (OUT/dest).write_text(text,encoding='utf-8')
shutil.copy2(SRC/'takeda/metadatos_ilustraciones_propias.json',OUT/'parametros_conceptos_takeda.json')
shutil.copy2(SRC/'movimientos_grandes/ilustraciones_propias.json',OUT/'parametros_conceptos_movimiento.json')

bib=ROOT/'TT_Overleaft/Bibliografia.bib'
b=bib.read_text(encoding='utf-8-sig')
# Separación necesaria entre abstract y los URL recién incorporados.
b=re.sub(r'(\n\s+abstract\s*=\s*\{[^\n]+\})(\n\s+url\s*=)',r'\1,\2',b)
bib.write_text(b,encoding='utf-8-sig')

p=ROOT/'TT_Overleaft/sections/03_EstadoDelArte.tex'
s=p.read_text(encoding='utf-8-sig')
def insert(title,label,file,short,caption,explanation,height='0.65'):
 global s
 assert '\\label{'+label+'}' not in s
 start=s.index('\\subsection{'+title+'}')
 nxt=re.search(r'\n\\(?:subsection|section)\{',s[start+1:])
 end=start+1+nxt.start() if nxt else len(s)
 block='\n\n'+explanation+'\n\n'+r'''\begin{figure}[htbp]
\centering
\includegraphics[width=0.97\linewidth,height='''+height+r'''\textheight,keepaspectratio]{figures/articulos/'''+file+r'''.pdf}
\caption['''+short+']{'+caption+'}\n'+r'\label{'+label+'}\n'+r'\end{figure}'+'\n'
 s=s[:end].rstrip()+block+s[end:]

insert('Elgharib et al. (2015): escenas con movimientos de gran amplitud',
 'fig:arte_dvmag_concepto','dvmag_concepto_propio','Compensación conceptual del movimiento dominante',
 r'Flujo conceptual de magnificación con compensación del movimiento dominante: selección de una región, alineación, magnificación residual y composición en las coordenadas de la escena. La transformación estimada se conserva para restituir el movimiento principal. Esquema de elaboración propia basado en Elgharib et al.; no reproduce la figura ni los resultados del artículo \cite{elgharib2015video}.',
 r'La Figura~\ref{fig:arte_dvmag_concepto} relaciona el aporte del trabajo con sus tareas adicionales: la alineación prepara una región temporalmente estable y la composición permite devolverla a la escena; por ello, evaluar únicamente la fase de magnificación omitiría parte del esfuerzo requerido para tratar movimientos de gran amplitud \cite{elgharib2015video}.')

insert('Zhang et al. (2017): magnificación de aceleración',
 'fig:arte_aceleracion_concepto','aceleracion_concepto_propio','Selectividad temporal ante una tendencia lineal',
 r'Ejemplo analítico con una tendencia de $2$ píxeles por segundo y una oscilación de amplitud $0.05$ píxeles a $4$~Hz: la segunda derivada anula la componente exactamente lineal y conserva una respuesta oscilatoria. Las curvas son sintéticas y no corresponden a una ejecución del algoritmo. Elaboración propia para ilustrar la hipótesis de selección temporal de Zhang et al. \cite{zhang2017acceleration}.',
 r'La Figura~\ref{fig:arte_aceleracion_concepto} ilustra una condición favorable para la separación temporal: un desplazamiento dominante exactamente lineal y una oscilación pequeña superpuesta; este ejemplo permite entender la importancia de la dinámica del movimiento interferente, aunque no representa la magnificación completa ni los resultados experimentales del artículo \cite{zhang2017acceleration}.')

insert('Takeda et al. (2018): tratamiento de cambios rápidos',
 'fig:arte_jerk_concepto','takeda2018_jerk_ilustracion_propia','Cambios rápidos y tercera derivada temporal',
 r'Respuesta de la tercera derivada ante una oscilación de fase y una transición rápida añadida; el panel inferior utiliza escala logarítmica. Las señales son sintéticas y no corresponden a la ejecución del filtro original. Elaboración propia basada en el criterio de suavidad temporal considerado por Takeda et al. \cite{takeda2018jerk}.',
 r'En la Figura~\ref{fig:arte_jerk_concepto}, la transición rápida genera una respuesta de tercera derivada mucho mayor alrededor del cambio, mientras que la oscilación mantiene una respuesta periódica; la ilustración ayuda a interpretar el criterio de suavidad que motiva la propuesta, sin equiparar una derivada aislada con el algoritmo completo \cite{takeda2018jerk}.')

insert('Takeda et al. (2019): selección de variaciones significativas',
 'fig:arte_fa_concepto','takeda2019_fa_ilustracion_propia','Geometría ilustrativa de distribuciones anisotrópicas',
 r'Dos nubes sintéticas bidimensionales con distinta anisotropía; las flechas señalan direcciones principales de la covarianza y los valores de FA describen únicamente estas distribuciones ilustrativas. No son muestras ni resultados del algoritmo original. Elaboración propia basada en el principio de selección de Takeda et al. \cite{takeda2019wild}.',
 r'La Figura~\ref{fig:arte_fa_concepto} ofrece una lectura geométrica del criterio: una distribución alargada presenta una dirección predominante, mientras que otra aproximadamente circular distribuye sus variaciones de manera más uniforme; la representación bidimensional facilita la intuición, pero no sustituye la distribución temporal multiorientación utilizada en el método original \cite{takeda2019wild}.')

insert('Takeda et al. (2022): selectividad frente a interferencias',
 'fig:arte_bilateral_concepto','takeda2022_bvmf_esquema_propio','Criterios del filtrado bilateral temporal',
 r'Esquema conceptual que combina la selección por frecuencia objetivo con la ponderación por semejanza de la señal local. Los bloques representan criterios conjuntos de filtrado, sin definir una función numérica ni reproducir una implementación de BVMF. Elaboración propia basada en Takeda et al. \cite{takeda2022bilateral}.',
 r'La Figura~\ref{fig:arte_bilateral_concepto} resume la combinación de criterios temporales y de semejanza que distingue esta línea de trabajo de una selección exclusivamente frecuencial; su utilidad en la revisión consiste en mostrar qué información adicional interviene al excluir variaciones no deseadas, sin atribuir al esquema una validación experimental propia \cite{takeda2022bilateral}.')
p.write_text(s,encoding='utf-8-sig')
print('Cinco ilustraciones propias integradas con explicación, alcance y cita.')
