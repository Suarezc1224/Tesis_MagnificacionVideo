"""Ilustraciones conceptuales originales de los principios de Takeda et al.

No reproduce fotografías, datos o disposiciones gráficas de los artículos;
no implementa los algoritmos originales ni afirma reproducir sus resultados.
"""
from pathlib import Path
import sys
import json
BASE=Path(__file__).resolve().parent
ROOT=BASE.parents[2]
sys.path.insert(0,str(ROOT/'tmp/python-plot'))
import numpy as np
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import Ellipse,FancyBboxPatch,FancyArrowPatch,Circle
plt.rcParams.update({'font.family':'DejaVu Sans','font.size':10,
                     'axes.labelsize':10,'axes.titlesize':11,'pdf.fonttype':42})

def save(fig,name):
    fig.savefig(BASE/(name+'.pdf'),bbox_inches='tight',pad_inches=.08)
    fig.savefig(BASE/(name+'.png'),bbox_inches='tight',pad_inches=.08,dpi=190)
    plt.close(fig)

t=np.linspace(0,3,1501)
a=.06; f=2.; transition=1.2; t0=1.5; width=.045
smooth=a*np.sin(2*np.pi*f*t)
step=transition*.5*(1+np.tanh((t-t0)/width))
sech2=1/np.cosh((t-t0)/width)**2
jerk_s=-a*(2*np.pi*f)**3*np.cos(2*np.pi*f*t)
jerk_step=transition/width**3*(2*sech2-3*sech2**2)
fig,axs=plt.subplots(2,1,figsize=(7,5.1),layout='constrained')
ax=axs[0]
ax.plot(t,smooth,color='#2166ac',label='Oscilación pequeña y suave')
ax.plot(t,smooth+step,color='#b35806',label='Oscilación + transición rápida')
ax.axvline(t0,color='.55',ls=':',lw=1)
ax.set(xlabel='Tiempo ilustrativo (s)',ylabel='Fase sintética (rad)',xlim=(0,3),
       title='(a) Dos comportamientos temporales')
ax.legend(loc='upper left',fontsize=9)
ax.grid(alpha=.15)
ax=axs[1]
ax.semilogy(t,np.maximum(abs(jerk_s),1e-2),color='#2166ac',label='Sólo oscilación suave')
ax.semilogy(t,np.maximum(abs(jerk_s+jerk_step),1e-2),color='#b35806',label='Con transición rápida')
ax.axvline(t0,color='.55',ls=':',lw=1)
ax.set(xlabel='Tiempo ilustrativo (s)',ylabel=r'$|\partial_t^3\phi|$ (rad/s$^3$)',
       xlim=(0,3),title='(b) Respuesta de la tercera derivada; eje vertical logarítmico')
ax.legend(loc='upper left',fontsize=9)
ax.grid(alpha=.15)
save(fig,'takeda2018_jerk_ilustracion_propia')

rng=np.random.default_rng(4519)
theta=np.deg2rad(32)
rotation=np.array([[np.cos(theta),-np.sin(theta)],[np.sin(theta),np.cos(theta)]])
clouds=[rng.normal(size=(360,2))@np.diag([.24,.035])@rotation.T,
        rng.normal(size=(360,2))*.17]
names=['(a) Dirección predominante\n(nube anisotrópica)',
       '(b) Sin dirección dominante\n(nube casi isotrópica)']
colors=['#137843','#a85c28']
fas=[]
fig,axs=plt.subplots(1,2,figsize=(7,3.7),layout='constrained')
for ax,cloud,title,color in zip(axs,clouds,names,colors):
    cov=np.cov(cloud,rowvar=False)
    values,vectors=np.linalg.eigh(cov); order=np.argsort(values)[::-1]
    values=values[order]; vectors=vectors[:,order]
    fa=float(np.sqrt(2*np.sum((values-values.mean())**2)/np.sum(values**2)))
    fas.append(fa)
    angle=np.degrees(np.arctan2(vectors[1,0],vectors[0,0]))
    ax.scatter(cloud[:,0],cloud[:,1],s=8,alpha=.4,color=color,edgecolors='none')
    ax.add_patch(Ellipse((0,0),4*np.sqrt(values[0]),4*np.sqrt(values[1]),angle=angle,
                        facecolor='none',edgecolor=color,lw=1.7))
    for k in range(2):
        v=2*np.sqrt(values[k])*vectors[:,k]
        ax.annotate('',xy=v,xytext=(0,0),arrowprops={'arrowstyle':'->','lw':1.7,'color':'#252525'})
    ax.axhline(0,color='.65',lw=.5); ax.axvline(0,color='.65',lw=.5)
    ax.set(xlabel='Variación local 1 (u. a.)',ylabel='Variación local 2 (u. a.)',
           xlim=(-.65,.65),ylim=(-.65,.65),title=title)
    ax.set_aspect('equal'); ax.grid(alpha=.12)
    ax.text(.04,.03,f'FA ilustrativa en 2D = {fa:.3f}',transform=ax.transAxes,
            fontsize=9,bbox={'facecolor':'white','edgecolor':'none','alpha':.85})
save(fig,'takeda2019_fa_ilustracion_propia')

fig,ax=plt.subplots(figsize=(7,2.8),layout='constrained')
ax.set(xlim=(0,9.6),ylim=(0,3.3)); ax.axis('off')
def box(x,y,w,h,text,fill):
    ax.add_patch(FancyBboxPatch((x,y),w,h,boxstyle='round,pad=.08,rounding_size=.06',
                              facecolor=fill,edgecolor='#30435a',lw=1.2))
    ax.text(x+w/2,y+h/2,text,ha='center',va='center',fontsize=10)
def arrow(xy,xy2,rad=0):
    ax.add_patch(FancyArrowPatch(xy,xy2,arrowstyle='-|>',mutation_scale=12,
                                connectionstyle=f'arc3,rad={rad}',lw=1.2,color='#30435a'))
box(.18,1.12,1.55,.9,'Señal local\nen el tiempo','#eff3fa')
box(2.4,2.12,2.78,.83,'Selección temporal\nsegún frecuencia objetivo','#e6f0fa')
box(2.4,.28,2.78,.83,'Ponderación por semejanza\nentre valores de la señal','#edf4e8')
ax.add_patch(Circle((6.35,1.56),.27,facecolor='#faf5e8',edgecolor='#30435a',lw=1.2))
ax.text(6.35,1.56,'×',ha='center',va='center',fontsize=20)
ax.text(6.42,2.65,'Criterios\ncombinados',ha='center',va='center',fontsize=9)
box(7.15,1.12,2.1,.9,'Componente sutil\nfiltrada','#f4edf8')
arrow((1.81,1.65),(2.3,2.5)); arrow((1.81,1.45),(2.3,.7))
arrow((5.25,2.5),(6.15,1.8)); arrow((5.25,.7),(6.15,1.32))
arrow((6.65,1.56),(7.05,1.56))
ax.text(4.8,3.15,'Principio conceptual del filtrado bilateral temporal',ha='center',va='center',fontsize=12)
save(fig,'takeda2022_bvmf_esquema_propio')

metadata={
 'tipo':'Ilustraciones originales basadas en principios descritos en artículos, sin reproducir sus figuras',
 'jerk':{'source_key':'takeda2018jerk','amplitud_suave_rad':a,'frecuencia_Hz':f,
         'transicion_rad':transition,'centro_s':t0,'ancho_s':width,
         'nota':'Tercera derivada analítica de señales sintéticas; no implementa el filtro JAF.'},
 'fa':{'source_key':'takeda2019wild','semilla':4519,'muestras_por_nube':360,
       'dimension':2,'valores_fa':fas,
       'nota':'Covarianzas de nubes sintéticas; no reproduce la distribución multiorientación del algoritmo.'},
 'bvmf':{'source_key':'takeda2022bilateral',
         'nota':'Esquema de dos criterios conjuntos; no define una función numérica ni implementa BVMF.'}}
(BASE/'metadatos_ilustraciones_propias.json').write_text(json.dumps(metadata,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print(json.dumps(metadata,ensure_ascii=False,indent=2))
