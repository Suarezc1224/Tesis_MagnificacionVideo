"""Ilustraciones conceptuales originales para el estado del arte.

No copia figuras ni datos de los artículos. El flujo resume ideas del método
DVMAG; las curvas son funciones analíticas elegidas para esta ilustración.
Dependencias: numpy y matplotlib. Tamaño máximo: 6.7 pulgadas de anchura.
"""
from pathlib import Path
import sys
import json
import numpy as np
root = next(p for p in Path(__file__).resolve().parents if (p/'TT_Overleaft/main.tex').exists())
sys.path.insert(0, str(root/'tmp/python-plot'))
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch, FancyArrowPatch

OUT=Path(__file__).resolve().parent
plt.rcParams.update({'font.family':'DejaVu Sans', 'font.size':11,
                     'axes.labelsize':11, 'axes.titlesize':11.5,
                     'xtick.labelsize':10, 'ytick.labelsize':10,
                     'legend.fontsize':10, 'pdf.fonttype':42})

def save(fig,name):
    fig.savefig(OUT/(name+'.pdf'),bbox_inches='tight',pad_inches=.08)
    fig.savefig(OUT/(name+'.png'),dpi=200,bbox_inches='tight',pad_inches=.08)
    plt.close(fig)

# Flujo propio de alto nivel, organizado verticalmente.
fig,ax=plt.subplots(figsize=(6.7,5.5))
fig.subplots_adjust(left=.015,right=.985,top=.985,bottom=.015)
ax.set(xlim=(0,1),ylim=(0,1)); ax.axis('off')
centers=[.87,.69,.51,.33,.15]
height=.105
texts=[
 '1. Región de interés\ny separación de capas',
 '2. Alineación temporal\ncompensación del movimiento dominante',
 '3. Magnificación de las variaciones sutiles\nsobre la región alineada',
 '4. Composición con el fondo\ntratamiento de zonas expuestas',
 '5. Restitución del movimiento dominante\ntransformación inversa de coordenadas']
ax.text(.46,.98,'Entrada: movimiento dominante y variación sutil',ha='center',va='center',fontsize=11.5)
for y,text in zip(centers,texts):
    box=FancyBboxPatch((.09,y-height/2),.74,height,
                      boxstyle='round,pad=0.01,rounding_size=0.015',
                      edgecolor='#1a526c',facecolor='#eef6fa',linewidth=1.15)
    ax.add_patch(box)
    ax.text(.46,y,text,ha='center',va='center',fontsize=11.5,linespacing=1.3)
for a,b in zip(centers[:-1],centers[1:]):
    ax.add_patch(FancyArrowPatch((.46,a-height/2-.012),(.46,b+height/2+.012),
                 arrowstyle='-|>',mutation_scale=14,color='#1a526c',linewidth=1.2))
ax.add_patch(FancyArrowPatch((.46,.957),(.46,.933),arrowstyle='-|>',mutation_scale=12,color='#1a526c'))
ax.add_patch(FancyArrowPatch((.46,.085),(.46,.057),arrowstyle='-|>',mutation_scale=12,color='#1a526c'))
ax.text(.46,.025,'Salida: escena recompuesta con variación amplificada',
        ha='center',va='center',fontsize=10.5)
ax.plot([.84,.915,.915,.84],[.69,.69,.15,.15],color='#8a5d10',linewidth=1.1,linestyle='--')
ax.add_patch(FancyArrowPatch((.89,.15),(.84,.15),arrowstyle='-|>',mutation_scale=12,color='#8a5d10'))
ax.text(.955,.42,'Transformación de alineación',ha='center',va='center',rotation=90,
        fontsize=10.5,color='#73500d')
save(fig,'dvmag_concepto_propio')

# Funciones independientes de los datos publicados y del ensayo de la tesis.
t=np.linspace(0,2,1200)
v=2.0
A=.05
f=4.0
g=v*t
s=A*np.sin(2*np.pi*f*t)
d=g+s
acc=-(2*np.pi*f)**2*A*np.sin(2*np.pi*f*t)
fig,axs=plt.subplots(3,1,figsize=(6.6,6.3),layout='constrained')
axs[0].plot(t,d,color='#0067a6',linewidth=1.6,label='$d(t)=g(t)+s(t)$')
axs[0].plot(t,g,'--',color='#555555',linewidth=1.3,label='$g(t)=vt$')
axs[0].set_title('(a) Movimiento dominante y oscilación superpuesta',loc='left')
axs[0].set_ylabel('Posición (px)')
axs[0].legend(loc='upper left',ncols=2)
axs[1].plot(t,s,color='#c45b00',linewidth=1.5)
axs[1].axhline(0,color='.6',linewidth=.7)
axs[1].set_title(r'(b) Componente sutil $s(t)=A\,\mathrm{sen}(2\pi ft)$',loc='left')
axs[1].set_ylabel('Variación (px)')
axs[2].plot(t,acc,color='#7c3f8c',linewidth=1.5,label="$d''(t)$")
axs[2].plot(t,np.zeros_like(t),'--',color='#555555',linewidth=1.2,label="$g''(t)=0$")
axs[2].set_title('(c) Segunda derivada temporal analítica',loc='left',pad=35)
axs[2].set_ylabel('Aceleración (px/s²)')
axs[2].legend(loc='lower center',bbox_to_anchor=(.5,1.01),ncols=2)
for ax in axs:
    ax.set(xlim=(0,2),xlabel='Tiempo (s)')
    ax.grid(alpha=.17)
save(fig,'aceleracion_concepto_propio')

descriptions={
 'dvmag':{
  'file_pdf':str((OUT/'dvmag_concepto_propio.pdf').resolve()),
  'file_png':str((OUT/'dvmag_concepto_propio.png').resolve()),
  'caption':r'Flujo conceptual de un método de magnificación con compensación del movimiento dominante: selección de la región, alineación, magnificación de variaciones sutiles, composición y restitución de coordenadas. La transformación estimada se conserva para recomponer la trayectoria global. Elaboración propia basada en los principios de DVMAG \cite{elgharib2015video}.',
  'description':r'La alineación prepara una región temporalmente estable para procesar sus variaciones sutiles; después, la composición trata los límites de la región y las zonas expuestas, mientras que la transformación inversa restituye el movimiento dominante. El diagrama resume las etapas y no reproduce la disposición de la figura original.',
  'source':'https://openaccess.thecvf.com/content_cvpr_2015/papers/Elgharib_Video_Magnification_in_2015_CVPR_paper.pdf'},
 'acceleration':{
  'file_pdf':str((OUT/'aceleracion_concepto_propio.pdf').resolve()),
  'file_png':str((OUT/'aceleracion_concepto_propio.png').resolve()),
  'caption':r'Ejemplo analítico de un movimiento dominante lineal y una oscilación pequeña, con $v=2$ px/s, $A=0.05$ px y $f=4$ Hz. La segunda derivada de $g(t)=vt$ es nula, mientras que la componente sinusoidal produce una respuesta oscilatoria. Elaboración propia para ilustrar el principio de selección temporal de Zhang et al. \cite{zhang2017acceleration}.',
  'description':r'La ilustración emplea funciones sintéticas definidas expresamente para mostrar que una tendencia exactamente lineal desaparece al aplicar la segunda derivada, mientras que una oscilación conserva una respuesta proporcional a su amplitud y al cuadrado de su frecuencia. Representa un caso ideal de selectividad temporal, sin simular la magnificación completa ni datos de una cámara.',
  'parameters':{'v_px_s':v,'A_px':A,'f_Hz':f,'time_s':[0,2]},
  'source':'https://openaccess.thecvf.com/content_cvpr_2017/papers/Zhang_Video_Acceleration_Magnification_CVPR_2017_paper.pdf'}
}
for item in descriptions.values():
    item['caption']=item['caption'].replace(r'\\cite',r'\cite')
(OUT/'ilustraciones_propias.json').write_text(json.dumps(descriptions,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print(json.dumps({k:v['file_pdf'] for k,v in descriptions.items()},ensure_ascii=False,indent=2))
