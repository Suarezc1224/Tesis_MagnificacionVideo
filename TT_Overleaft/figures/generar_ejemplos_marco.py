"""Ejemplos didácticos reproducibles del marco teórico.

Requiere numpy, Pillow y matplotlib. Ejecutar desde cualquier directorio.
Los bancos espectrales ilustrativos no reproducen los filtros específicos de
Simoncelli (1995) ni los filtros compactos de Wadhwa (2014).
"""
from pathlib import Path
import json
import numpy as np
from PIL import Image
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt

OUT = Path(__file__).resolve().parent
ROOT = OUT.parent
plt.rcParams.update({'font.family': 'DejaVu Sans', 'font.size': 10,
                     'axes.titlesize': 11, 'axes.labelsize': 10,
                     'pdf.fonttype': 42, 'savefig.facecolor': 'white'})


def save(fig, name):
    fig.savefig(OUT / (name + '.pdf'), bbox_inches='tight', pad_inches=.06)
    fig.savefig(OUT / (name + '.png'), dpi=180, bbox_inches='tight', pad_inches=.06)
    plt.close(fig)


def conv_axis(a, kernel, axis):
    pad = len(kernel) // 2
    pads = [(0, 0)] * a.ndim
    pads[axis] = (pad, pad)
    b = np.pad(a, pads, mode='reflect')
    return np.apply_along_axis(lambda v: np.convolve(v, kernel, mode='valid'), axis, b)


def smooth(a, kernel):
    return conv_axis(conv_axis(a, kernel, 0), kernel, 1)


def expand(a, shape, kernel):
    z = np.zeros(shape)
    z[::2, ::2] = a
    return 4 * smooth(z, kernel)


def show(ax, a, title, signed=True):
    limit = max(float(np.max(np.abs(a))), 1e-12)
    ax.imshow(a, cmap='RdBu_r' if signed else 'gray',
              vmin=-limit if signed else 0, vmax=limit if signed else 1,
              interpolation='nearest')
    ax.set_title(title, pad=7)
    ax.set_xticks([])
    ax.set_yticks([])
    return limit


# Imagen local: emblema ya incluido en la plantilla de tesis, sin descargar activos.
im = Image.open(ROOT / 'logos/logo-univ.png').convert('RGBA')
white = Image.new('RGBA', im.size, 'white')
white.alpha_composite(im)
gray = white.convert('L').resize((240, 320), Image.Resampling.LANCZOS)
I = np.pad(np.asarray(gray, dtype=float) / 255, ((16, 16), (16, 16)), constant_values=1)
a = np.array([1, 4, 6, 4, 1], dtype=float) / 16
G = [I]
for _ in range(3):
    G.append(smooth(G[-1], a)[::2, ::2])
L = [G[s] - expand(G[s+1], G[s].shape, a) for s in range(3)]
rec = G[-1].copy()
for s in range(2, -1, -1):
    rec = L[s] + expand(rec, G[s].shape, a)
err = float(np.linalg.norm(I-rec)/np.linalg.norm(I))
assert err < 1e-12
fig, axs = plt.subplots(2, 3, figsize=(7.0, 6.7), layout='constrained')
for s in range(3):
    show(axs[0, s], G[s], f'Gaussiana $G_{s}$: {G[s].shape[1]} × {G[s].shape[0]}', False)
    lim = show(axs[1, s], L[s], f'Laplaciana $L_{s}$')
    axs[1, s].set_xlabel(f'Contraste: ±{lim:.3f}')
save(fig, 'ejemplo_gaussiana_laplaciana')

# Banco espectral multiescala sin decimación, con residuos y partición de energía.
# La imagen se extiende por reflexión antes de FFT y se recorta al presentar.
pad = 64
Ip = np.pad(I, pad, mode='reflect')
ny, nx = Ip.shape
wx, wy = np.meshgrid(2*np.pi*np.fft.fftfreq(nx), 2*np.pi*np.fft.fftfreq(ny))
r = np.hypot(wx, wy)
ang = np.arctan2(wy, wx)
low = [np.exp(-.5*(2**s)**2*r*r) for s in range(4)]
radial = [np.sqrt(np.maximum(low[s]**2-low[s+1]**2, 0)) for s in range(3)]
high = np.sqrt(np.maximum(1-low[0]**2, 0))
partition = high**2 + low[-1]**2 + sum(b*b for b in radial)
assert np.max(abs(partition-1)) < 1e-12
theta = np.arange(4)*np.pi/4
angles = np.array([np.cos(ang-t)**2 for t in theta])
angles /= np.sqrt(np.sum(angles**2, axis=0))
F = np.fft.fft2(Ip)
band = radial[1]
filters = [band*q for q in angles]


def response(h):
    return np.fft.ifft2(F*h).real[pad:-pad, pad:-pad]


rx = np.divide(-1j*wx, r, out=np.zeros_like(r, dtype=complex), where=r>0)
ry = np.divide(-1j*wy, r, out=np.zeros_like(r, dtype=complex), where=r>0)
# En las líneas de Nyquist la respuesta impar se anula.
rx[:, nx//2] = 0
ry[ny//2, :] = 0
quad0 = -1j*np.sign(wx)*filters[0]
quad0[:, nx//2] = 0
realband = response(band)
R1, R2 = response(rx*band), response(ry*band)
fig, axs = plt.subplots(2, 3, figsize=(7.0, 6.7), layout='constrained')
for ax, data, title in zip(axs.flat,
                         [realband, response(filters[0]), response(quad0),
                          response(filters[2]), R1, R2],
                         ['Banda real $D_1$', 'Orientable $C_{1,1}$ (0°)', 'Cuadratura $Q_{1,1}$ (0°)',
                          'Orientable $C_{1,3}$ (90°)', 'Riesz ideal: $R_{1,1}$', 'Riesz ideal: $R_{2,1}$']):
    limit=show(ax, data, title)
    ax.set_xlabel(f'Contraste: ±{limit:.3f}')
save(fig, 'ejemplo_orientable_riesz')

# Respuestas impulsivas del mismo banco. Riesz se visualiza después del pasa banda.
cy, cx = ny//2, nx//2
def impulse(h):
    return np.fft.fftshift(np.fft.ifft2(h).real)[cy-12:cy+13, cx-12:cx+13]

kernels = [np.outer(a, a), impulse(band), impulse(filters[0]),
           impulse(quad0), impulse(rx*band), impulse(ry*band)]
titles = ['Suavizado binomial\n(5 × 5)', 'Pasa banda radial\n(ventana de 25 × 25)',
          'Orientable real\nnormal a 0°', 'Orientable en cuadratura\nnormal a 0°',
          'Pasa banda + Riesz\nhorizontal', 'Pasa banda + Riesz\nvertical']
fig, axs = plt.subplots(2, 3, figsize=(7, 5.2), layout='constrained')
for ax, data, title in zip(axs.flat, kernels, titles):
    data = data / np.max(abs(data))
    ax.imshow(data, cmap='RdBu_r', vmin=-1, vmax=1, interpolation='nearest')
    ax.set_title(title, fontsize=10, pad=8)
    ax.set_xticks([]); ax.set_yticks([])
save(fig, 'ejemplo_nucleos_piramides')

# Ejemplo analítico: magnificar el desplazamiento, manteniendo el contraste.
x=np.linspace(0, 32, 1000)
omega=2*np.pi/16
delta=.2
alpha=4
ref=np.cos(omega*x)
input_signal=np.cos(omega*(x-delta))
target=np.cos(omega*(x-(1+alpha)*delta))
linear=ref+(1+alpha)*delta*omega*np.sin(omega*x)
t=np.linspace(0, 2, 400)
d=.2*np.sin(2*np.pi*t)
fig, axs=plt.subplots(2, 1, figsize=(7, 5.8), layout='constrained')
ax=axs[0]
ax.plot(x, ref, color='.6', lw=1, label='Referencia sin movimiento')
ax.plot(x, input_signal, color='#1665a3', lw=1.5, label='Entrada: desplazamiento 0.2 px')
ax.plot(x, target, color='#b3261e', lw=1.5, label='Objetivo: desplazamiento 1.0 px')
ax.plot(x, linear, '--', color='#167a49', lw=1.2, label='Aproximación euleriana lineal')
ax.set(xlabel='Posición x (píxeles)', ylabel='Intensidad relativa', xlim=(0, 32), ylim=(-1.2, 1.2))
ax.legend(loc='lower center', bbox_to_anchor=(.5, 1.02), fontsize=8, ncols=2)
ax.grid(alpha=.15)
ax=axs[1]
ax.plot(t,d,color='#1665a3',label='Desplazamiento original')
ax.plot(t,(1+alpha)*d,color='#b3261e',label='Desplazamiento objetivo (×5)')
ax.set(xlabel='Tiempo (s)',ylabel='Desplazamiento (píxeles)',xlim=(0,2),ylim=(-1.15,1.15))
ax.legend(loc='lower center',bbox_to_anchor=(.5,1.02),fontsize=8,ncols=2)
ax.grid(alpha=.15)
save(fig,'ejemplo_magnificacion_1d')

metrics={'error_relativo_reconstruccion_laplaciana':err,
         'error_particion_banco_espectral':float(np.max(abs(partition-1))),
         'longitud_onda_px':16, 'amplitud_original_px':.2, 'alpha_adicional':4,
         'amplitud_objetivo_px':1,
         'error_max_lineal_frente_objetivo':float(np.max(abs(linear-target)))}
(OUT/'verificacion_ejemplos.json').write_text(json.dumps(metrics,indent=2),encoding='utf-8')
print(json.dumps(metrics,indent=2))
