"""Esquema original del banco propuesto; no calcula ni simula su respuesta."""

from pathlib import Path
import math
from PIL import Image, ImageDraw, ImageFont

OUT = Path(__file__).resolve().parent
SCALE = 2
W, H = 1520, 1060
im = Image.new("RGB", (W * SCALE, H * SCALE), "#f3f6fa")
d = ImageDraw.Draw(im)
fonts = Path("C:/Windows/Fonts")


def font(size=20, bold=False):
    return ImageFont.truetype(str(fonts / ("segoeuib.ttf" if bold else "segoeui.ttf")), size * SCALE)


def txt(x, y, value, size=20, color="#203148", bold=False):
    box = d.textbbox((x * SCALE, y * SCALE), value, font=font(size, bold))
    if box[2] > W * SCALE or box[3] > H * SCALE:
        raise ValueError(f"Texto fuera del lienzo: {value}")
    d.text((x * SCALE, y * SCALE), value, font=font(size, bold), fill=color)


def line(points, fill="#53687e", width=2):
    d.line([(x * SCALE, y * SCALE) for x, y in points], fill=fill, width=width * SCALE)


def rect(box, fill, outline=None, width=1, radius=0):
    box = tuple(v * SCALE for v in box)
    if radius:
        d.rounded_rectangle(box, radius * SCALE, fill=fill, outline=outline, width=width * SCALE)
    else:
        d.rectangle(box, fill=fill, outline=outline, width=width * SCALE)


def arrow(x1, y1, x2, y2, color="#00877a", width=3, both=False):
    line([(x1, y1), (x2, y2)], color, width)
    a = math.atan2(y2 - y1, x2 - x1)
    for x, y, angle in [(x2, y2, a)] + ([(x1, y1, a + math.pi)] if both else []):
        pts = [(x, y)] + [(x - 10 * math.cos(angle + delta), y - 10 * math.sin(angle + delta)) for delta in (-0.4, 0.4)]
        d.polygon([(u * SCALE, v * SCALE) for u, v in pts], fill=color)


def hdim(x1, x2, y, label):
    arrow(x1, y, x2, y, "#6e8091", 1, True)
    for x in [x1, x2]:
        line([(x, y - 8), (x, y + 8)], "#6e8091", 1)
    tw = d.textlength(label, font=font(17)) / SCALE
    rect((0.5 * (x1 + x2) - tw / 2 - 6, y - 13, 0.5 * (x1 + x2) + tw / 2 + 6, y + 12), "white")
    txt(0.5 * (x1 + x2) - tw / 2, y - 13, label, 17)


txt(48, 25, "Estructura de tres niveles con columnas intercambiables", 32, bold=True)
txt(48, 72, "Comparación de EVM, PVM y Riesz mediante cámara · Sin sensores adicionales", 21, "#53687e")
rect((40, 120, 690, 982), "white", radius=18)
rect((718, 120, 1480, 500), "white", radius=18)
rect((718, 522, 1480, 982), "white", radius=18)
txt(65, 140, "VISTA FRONTAL", 20, bold=True)
txt(65, 170, "Dos pares de columnas se superponen en esta vista", 17, "#617488")

# Alzado a escala uniforme aproximada de 0.55 px/mm, sin detalle de tornillería.
cx, y0, sc = 320, 835, 0.55
colxs = [cx - 100 * sc, cx + 100 * sc]
for x in colxs:
    rect((x - 23.4 * sc / 2, y0 - 1050 * sc, x + 23.4 * sc / 2, y0), "#8297aa")
for z, name in [(330, "Piso 1"), (660, "Piso 2"), (990, "Piso 3")]:
    y = y0 - z * sc
    rect((cx - 150 * sc, y, cx + 150 * sc, y + 15 * sc), "#d1b28b", "#9d7b53", 1)
    for layer in range(1, 5):
        line([(cx - 150 * sc, y + layer * 3 * sc), (cx + 150 * sc, y + layer * 3 * sc)], "#9d7b53", 1)
    # Banda frontal común y dos marcas con borde vertical.
    rect((cx - 110 * sc, y - 9, cx + 110 * sc, y + 9), "#f3f4f5", "#a4b2be")
    for x in [cx - 40 * sc, cx + 40 * sc]:
        rect((x - 8, y - 8, x + 8, y + 8), "white", "#263b50")
        rect((x - 8, y - 8, x, y + 8), "#203148")
    for x in colxs:
        rect((x - 35 * sc, y - 30 * sc, x + 35 * sc, y), "#dd7854", radius=2)
    txt(465, y - 15, name, 19, bold=True)
    txt(465, y + 13, f"Cara superior: {z} mm", 16, "#617488")
    line([(cx + 150 * sc + 8, y), (450, y)], "#b5c2cd", 1)

for x in colxs:
    rect((x - 35 * sc, y0 - 30 * sc, x + 35 * sc, y0), "#dd7854", radius=2)
rect((cx - 225 * sc, y0, cx + 225 * sc, y0 + 36 * sc), "#566c82", radius=3)
line([(125, y0 + 36 * sc + 3), (510, y0 + 36 * sc + 3)], "#203148", 4)
for x in [205, 435]:
    line([(x, y0 + 12), (x, y0 + 53), (x + 25, y0 + 53)], "#203148", 6)
txt(67, 901, "Base de 450 × 350 × 36 mm, fijada a la mesa", 19)
txt(67, 935, "Altura total aproximada: 1.09 m", 19, bold=True)
hdim(cx - 150 * sc, cx + 150 * sc, 235, "300 mm")

# Luz libre entre la mordaza de base y la de piso 1.
x = 165
ytop, ybottom = y0 - 330 * sc, y0 - 30 * sc
arrow(x, ytop, x, ybottom, "#6e8091", 1, True)
txt(65, (ytop + ybottom) / 2 - 24, "300 mm", 17)
txt(65, (ytop + ybottom) / 2 + 2, "libres", 17)
arrow(255, 211, 385, 211, both=True)
txt(405, 195, "Movimiento lateral", 18, "#00877a", True)

txt(744, 140, "VISTA SUPERIOR DE CADA PISO", 20, bold=True)
px, py, ps = 790, 230, 0.85
rect((px, py, px + 300 * ps, py + 200 * ps), "#f3e5d5", "#ab8b66", 2)
for xx, yy in [(50, 50), (250, 50), (50, 150), (250, 150)]:
    xc, yc = px + xx * ps, py + yy * ps
    r = 23.4 * ps / 2
    d.ellipse(((xc - r) * SCALE, (yc - r) * SCALE, (xc + r) * SCALE, (yc + r) * SCALE), fill="#dd7854")
hdim(px, px + 300 * ps, 204, "300 mm")
txt(px + 90, py + 70, "200 mm", 17)
txt(787, 470, "4 columnas en ejes de 200 × 100 mm", 17)
arrow(px + 150 * ps, 465, px + 150 * ps, py + 200 * ps + 8, "#00877a")
txt(1097, 439, "Cámara frontal", 19, "#00877a", True)
line([(1083, 454), (949, 454)], "#00877a", 2)
txt(1120, 234, "Pisos comunes", 19, bold=True)
txt(1120, 267, "MDF laminado", 19)
txt(1120, 298, "5 capas × 3 mm ≈ 15 mm", 19)
txt(1120, 347, "Capas pegadas a toda la cara", 18)
txt(1120, 375, "Dos marcas frontales por piso", 18)

txt(744, 543, "TRES JUEGOS DE COLUMNAS", 20, bold=True)
cards = [
    (590, "PVC Pacífico", "Conduit ¾″ · Ø referencia ≈ 23.4 mm", "Medir diámetro y pared de la muestra", "#168a9c"),
    (694, "EMT Kubiec", "Conduit ¾″ · Ø referencia ≈ 23.4 mm", "Medir diámetro y pared de la muestra", "#6b7f95"),
    (798, "Madera", "Palos de escoba · Sección circular", "Diámetro pendiente de medir", "#ad7543"),
]
for y, title, a, b, color in cards:
    rect((746, y, 1452, y + 90), "#f2f5f8", radius=10)
    rect((746, y, 755, y + 90), color, radius=3)
    txt(773, y + 9, title, 20, color, True)
    txt(1003, y + 10, a, 19)
    txt(1003, y + 43, b, 18, "#53687e")
txt(747, 914, "16 mordazas PETG de 70 × 70 × 30 mm por montaje", 19, bold=True)
txt(747, 946, "33 cm entre pisos · 30 cm libres entre mordazas", 18, "#53687e")
txt(48, 1001, "Medidas preliminares · Las secciones no son equivalentes en rigidez · Frecuencias por determinar en el piloto", 19, "#53687e")

im.save(OUT / "esquema.png", optimize=True)
print(f"Esquema creado: {OUT / 'esquema.png'} ({im.width} × {im.height} px)")
