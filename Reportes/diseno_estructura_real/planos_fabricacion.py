"""Planos geométricos de prototipo. No calcula cargas ni simula vibraciones."""
from pathlib import Path
import math
import shutil
import subprocess
import xml.etree.ElementTree as ET
from reportlab.pdfgen import canvas
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.lib.units import mm

OUT = Path(__file__).resolve().parent
PDF = OUT / 'output/pdf/planos_fabricacion.pdf'
COLS = [(50, 50), (250, 50), (50, 150), (250, 150)]
BASE = [(125, 125), (325, 125), (125, 225), (325, 225)]
SLOTS = [(x+dx, y) for x, y in COLS for dx in (-25, 25)]
INK, MUTED, TEAL, ORANGE = '#203148', '#53687e', '#00877a', '#d97550'
PAPER, LIGHT, WOOD = '#ffffff', '#edf2f6', '#eedcc3'
W, H = 420, 297


class Sheet:
    def __init__(self, c):
        self.c = c

    def text(self, x, y, text, size=3, bold=False, color=INK):
        font = 'SegoeB' if bold else 'Segoe'
        width = pdfmetrics.stringWidth(text, font, size*mm)/mm
        assert 0 <= x and x+width <= W-5, (text, x+width)
        assert 0 <= y and y+size <= H-4, text
        self.c.setFillColor(color)
        self.c.setFont(font, size*mm)
        self.c.drawString(x*mm, (H-y-size)*mm, text)
        return width

    def para(self, x, y, text, width, size=2.8, leading=4.2, color=INK, bold=False):
        line = ''
        for word in text.split():
            test = (line+' '+word).strip()
            font = 'SegoeB' if bold else 'Segoe'
            if pdfmetrics.stringWidth(test, font, size*mm)/mm > width and line:
                self.text(x, y, line, size, bold, color); y += leading; line = word
            else:
                line = test
        if line:
            self.text(x, y, line, size, bold, color); y += leading
        return y

    def line(self, points, color=MUTED, width=.25, dash=False):
        self.c.setStrokeColor(color); self.c.setLineWidth(width*mm)
        self.c.setDash([2*mm, 1*mm] if dash else [])
        p = self.c.beginPath(); p.moveTo(points[0][0]*mm, (H-points[0][1])*mm)
        for x, y in points[1:]: p.lineTo(x*mm, (H-y)*mm)
        self.c.drawPath(p); self.c.setDash([])

    def rect(self, x, y, w, h, fill=PAPER, edge=MUTED, radius=0):
        self.c.setFillColor(fill); self.c.setStrokeColor(edge); self.c.setLineWidth(.22*mm)
        if radius:
            self.c.roundRect(x*mm, (H-y-h)*mm, w*mm, h*mm, radius*mm, stroke=1, fill=1)
        else:
            self.c.rect(x*mm, (H-y-h)*mm, w*mm, h*mm, stroke=1, fill=1)

    def circle(self, x, y, r, fill=PAPER, edge=INK):
        self.c.setFillColor(fill); self.c.setStrokeColor(edge); self.c.setLineWidth(.25*mm)
        self.c.circle(x*mm, (H-y)*mm, r*mm, stroke=1, fill=1)

    def arrow(self, x1, y1, x2, y2, color=MUTED, both=False):
        self.line([(x1,y1),(x2,y2)],color)
        a = math.atan2(y2-y1,x2-x1)
        for x,y,t in [(x2,y2,a)]+([(x1,y1,a+math.pi)] if both else []):
            self.line([(x-1.7*math.cos(t-.4),y-1.7*math.sin(t-.4)),(x,y),
                       (x-1.7*math.cos(t+.4),y-1.7*math.sin(t+.4))],color)

    def dimh(self, x1, x2, y, label):
        self.arrow(x1,y,x2,y,both=True)
        for x in (x1,x2): self.line([(x,y-1.5),(x,y+1.5)])
        tw=pdfmetrics.stringWidth(label,'Segoe',2.8*mm)/mm
        self.rect((x1+x2-tw)/2-1,y-2.1,tw+2,4.3,PAPER,PAPER)
        self.text((x1+x2-tw)/2,y-1.8,label,2.8)

    def dimv(self, x, y1, y2, label):
        self.arrow(x,y1,x,y2,both=True)
        for y in (y1,y2): self.line([(x-1.5,y),(x+1.5,y)])
        tw=pdfmetrics.stringWidth(label,'Segoe',2.8*mm)/mm
        self.rect(x-tw/2-1,(y1+y2)/2-2.1,tw+2,4.3,PAPER,PAPER)
        self.text(x-tw/2,(y1+y2)/2-1.8,label,2.8)

    def panel(self,x,y,w,h,title):
        self.rect(x,y,w,h,PAPER,'#bdcad5',2)
        self.text(x+4,y+3,title,3.2,True)

    def table(self,x,y,widths,headers,rows,rh=7,size=2.7):
        self.rect(x,y,sum(widths),rh,LIGHT,LIGHT)
        for rowid,row in enumerate([headers]+rows):
            yy=y+rowid*rh; xx=x
            if rowid and rowid%2: self.rect(x,yy,sum(widths),rh,'#f7f9fb','#f7f9fb')
            for value,w in zip(row,widths):
                tw=pdfmetrics.stringWidth(str(value),'SegoeB' if rowid==0 else 'Segoe',size*mm)/mm
                assert tw <= w-2.6,(value,w,tw)
                self.text(xx+1.3,yy+1.5,str(value),size,rowid==0)
                xx+=w
            self.line([(x,yy+rh),(x+sum(widths),yy+rh)],'#d7e0e7',.15)
        return y+rh*(len(rows)+1)

    def header(self,num,title):
        self.text(12,8,f'{num}  |  {title}',6,True)
        self.text(12,20,'PROTOTIPO - Cotas nominales en mm. Vistas reducidas: usar cotas, no medir la imagen.',3.1,color=MUTED)

    def footer(self,num):
        self.line([(12,287),(408,287)],'#bdcad5')
        self.text(12,289,'2026-12-16 | Diseño propio para EVM / PVM / Riesz | Sin capacidad de carga ni respuesta dinámica verificadas.',2.5,color=MUTED)
        self.text(392,289,f'{num} / 2',2.5,color=MUTED)


def floor_sheet(s):
    s.header('01','Pisos, base y posición de pernos')
    s.panel(12,34,206,170,'PISO: PLANTA Y ORIGEN DE COORDENADAS')
    s.text(16,44,'Tres pisos; cada uno = cinco láminas de MDF de 3 pegadas.',2.7)
    ox,by,k=39,177,.55
    p=lambda x,y:(ox+x*k,by-y*k)
    s.rect(ox,by-200*k,300*k,200*k,WOOD,'#aa8258')
    for x in (50,250): s.line([p(x,0),p(x,200)],'#a4b3c1',dash=True)
    for y in (50,150): s.line([p(0,y),p(300,y)],'#a4b3c1',dash=True)
    for i,(x,y) in enumerate(COLS,1):
        X,Y=p(x,y)
        # Footprint of 70 x 70, separate from cut contours.
        for a,b in [((-35,-35),(35,-35)),((35,-35),(35,35)),((35,35),(-35,35)),((-35,35),(-35,-35))]:
            s.line([p(x+a[0],y+a[1]),p(x+b[0],y+b[1])],ORANGE,.25,True)
        s.circle(X,Y,13*k)
        s.text(X-3,Y-13,f'C{i}',2.8,True)
        for j,dx in enumerate((-25,25),1):
            xx,yy=p(x+dx,y)
            s.rect(xx-4*k,yy-3*k,8*k,6*k,TEAL,TEAL,3*k)
            s.text(xx-2.4,yy+4.5,f'S{2*i-2+j}',2.3,True,TEAL)
    s.dimh(ox,ox+300*k,58,'300')
    s.dimv(25,by-200*k,by,'200')
    s.dimv(211,by-200*k,by-150*k,'50')
    s.dimv(211,by-150*k,by-50*k,'100')
    s.dimv(211,by-50*k,by,'50')
    for a,b,label in [(0,50,'50'),(50,250,'200'),(250,300,'50')]:
        s.dimh(ox+a*k,ox+b*k,187,label)
    s.arrow(ox,by,ox+11,by,INK); s.arrow(ox,by,ox,by-11,INK)
    s.text(ox+12,by-4,'x',2.7); s.text(ox+2,by-13,'y',2.7)
    s.text(16,194,'(0,0): esquina frontal izquierda. Naranja: huella de mordaza; no cortar.',2.65)

    s.panel(12,210,206,73,'COORDENADAS DEL PISO - centros, no bordes')
    rows=[]
    for i,(x,y) in enumerate(COLS,1):
        rows.append((f'C{i}: Ø26',f'({x}, {y})',f'S{2*i-1}: ({x-25}, {y})',f'S{2*i}: ({x+25}, {y})'))
    s.table(16,222,[32,38,62,62],['Paso libre','Centro (x,y)','Ranura M5 izquierda','Ranura M5 derecha'],rows,7,2.6)
    s.para(16,260,'S1-S8: ranura oblonga de 8 × 6, R3, eje largo paralelo a x. Extremos circulares separados 2 entre centros. El M5 tiene juego para cerrar la mordaza.',196,2.7,4.1)
    s.text(16,271,'Columnas: 1050. Caras superiores de pisos: 330 / 660 / 990 sobre la base.',2.7)
    s.text(16,276,'Cortar 15 láminas idénticas. Pegado a toda la cara; medir el espesor final.',2.7)

    s.panel(230,34,178,110,'CORTE DEL PISO POR LOS DOS M5 (y=0 local)')
    xc,yt,sc=315,98,.9
    s.rect(xc-23.4/2*sc,59,23.4*sc,68,'#92a5b6',INK)
    for a,b in [(-35,-11.8),(11.8,35)]:
        s.rect(xc+a*sc,yt-30*sc,(b-a)*sc,30*sc,ORANGE,'#aa8258')
    for a,b in [(-73,-13),(13,73)]:
        s.rect(xc+a*sc,yt,(b-a)*sc,15*sc,WOOD,'#aa8258')
        for layer in range(1,5): s.line([(xc+a*sc,yt+3*layer*sc),(xc+b*sc,yt+3*layer*sc)],'#aa8258',.16)
    for x in (xc-25*sc,xc+25*sc):
        head_under=yt-31*sc
        s.rect(x-2.5*sc,head_under,5*sc,60*sc,TEAL,TEAL)
        s.rect(x-4.25*sc,head_under-5*sc,8.5*sc,5*sc,INK,INK)
        s.rect(x-5*sc,yt-31*sc,10*sc,sc,'#8498aa','#8498aa')
        s.rect(x-10*sc,yt+15*sc,20*sc,1.5*sc,'#8498aa','#8498aa')
        s.rect(x-4*sc,yt+16.5*sc,8*sc,5*sc,INK,INK)
    s.dimv(357,yt-30*sc,yt,'30')
    s.dimv(394,yt,yt+15*sc,'≈15')
    s.dimh(xc-25*sc,xc+25*sc,52,'50 entre ejes M5')
    s.para(235,128,'2 M5 × 60 por mordaza: cabeza y arandela arriba; arandela Ø20 y tuerca abajo. Paso del tubo Ø26. Los M6 están fuera de este corte.',168,2.7,4)

    s.panel(230,150,178,133,'BASE: 450 × 350 × 36 - carpintería')
    s.text(235,160,'Origen: esquina frontal izquierda de la base; misma orientación x,y.',2.6)
    rows=[(f'B{i}',f'({x}, {y})',f'({x-25}, {y}) / ({x+25}, {y})') for i,(x,y) in enumerate(BASE,1)]
    s.table(235,168,[17,43,108],['Columna','Centro','Centros de las dos ranuras M5'],rows,6.5,2.6)
    s.text(235,202,'8 ranuras 8 × 6 pasantes + 8 rebajes Ø22 × 15 desde abajo.',2.65,True)
    # Partial section through one M5; top of base is z=0.
    X,Y,a=334,235,.8
    s.rect(248,Y,146,36*a,WOOD,'#aa8258')
    s.rect(X-4*a,Y,8*a,21*a,PAPER,PAPER)
    s.rect(X-11*a,Y+21*a,22*a,15*a,PAPER,PAPER)
    s.rect(X-12,Y-30*a,20,30*a,ORANGE,'#aa8258')
    under=Y-31*a
    s.rect(X-2.5*a,under,5*a,65*a,TEAL,TEAL)
    s.rect(X-4.25*a,under-5*a,8.5*a,5*a,INK,INK)
    s.rect(X-5*a,Y-31*a,10*a,a,'#8498aa','#8498aa')
    s.rect(X-7.5*a,Y+21*a,15*a,1.2*a,'#8498aa','#8498aa')
    s.rect(X-4*a,Y+22.2*a,8*a,5*a,INK,INK)
    s.text(240,214,'M5 × 65',3,True,TEAL)
    s.line([(266,216),(X,under-2)],TEAL)
    s.text(240,224,'Corte parcial por un M5',2.6,color=MUTED)
    s.dimv(400,Y,Y+36*a,'36')
    s.dimv(378,Y+21*a,Y+36*a,'15')
    s.dimh(X-11*a,X+11*a,273,'Ø22')
    s.text(235,277,'Quedan 21 de material; sin Ø26 en la base. El perno no debe sobresalir abajo.',2.55)
    s.footer(1)


def clamp_sheet(s):
    s.header('02','Mordaza PETG, taladros y tornillería')
    s.panel(12,34,132,134,'PLANTA - vista desde z positivo')
    ox,oy,k=79,108,1.08
    s.rect(ox-35*k,oy-35*k,34.5*k,70*k,ORANGE,'#aa8258')
    s.rect(ox+.5*k,oy-35*k,34.5*k,70*k,ORANGE,'#aa8258')
    s.circle(ox,oy,23.6/2*k)
    for x in (-25,25): s.circle(ox+x*k,oy,2.75*k,PAPER,TEAL)
    for y in (-25,25):
        s.line([(ox-35*k,oy-y*k),(ox+35*k,oy-y*k)],TEAL,.45,True)
    s.dimh(ox-35*k,ox+35*k,60,'70')
    s.dimv(29,oy-35*k,oy+35*k,'70')
    s.dimv(132,oy-35*k,oy,'35')
    s.dimv(132,oy,oy+35*k,'35')
    for a,b,label in [(-35,-25,'10'),(-25,25,'50'),(25,35,'10')]:
        s.dimh(ox+a*k,ox+b*k,153,label)
    s.text(16,46,'Origen local (0,0): centro del canal.',2.7)
    s.text(16,51,'x a la derecha; y al fondo (arriba en esta vista).',2.5)
    s.text(16,159,'Círculos M5: verticales. Trazos M6: ejes horizontales.',2.5)
    s.text(ox-2,oy+14,'(0,0)',2.4)

    s.panel(150,34,122,134,'CARA EXTERIOR DERECHA - plano y,z')
    X,Y,q=172,82,1.05
    s.rect(X,Y,70*q,30*q,ORANGE,'#aa8258')
    for y in (-25,25): s.circle(X+(y+35)*q,Y+15*q,3.25*q,PAPER,TEAL)
    # Hidden vertical M5 in this projection; not an extra drilled hole.
    for z in (-2.75,2.75): s.line([(X+(35+z)*q,Y),(X+(35+z)*q,Y+30*q)],'#657b8c',.2,True)
    s.dimh(X,X+70*q,70,'70')
    s.dimv(259,Y,Y+30*q,'30')
    for a,b,label in [(0,10,'10'),(10,60,'50'),(60,70,'10')]:
        s.dimh(X+a*q,X+b*q,124,label)
    s.para(155,137,'Dos agujeros Ø6.5, paralelos a x, a z=15 y a y=-25 / +25. M6 × 90: cabeza por x negativo y tuerca por x positivo.',112,2.8,4.4)
    s.text(155,158,'15 desde la cara inferior y 15 desde la superior.',2.7)

    s.panel(278,34,130,134,'COTAS DEL CUERPO Y DEL CANAL')
    items=[
        'Envolvente ensamblada: 70 × 70 × 30.',
        'Plano inferior: z=0; plano superior: z=30.',
        'Separación inicial entre mitades: g=1.',
        'Cada mitad: 34.5 × 70 × 30, antes de huecos.',
        'M5: Ø5.5 pasantes en z; centros (x,y)=(-25,0) y (+25,0).',
        'M6: Ø6.5 pasantes en x; ejes (y,z)=(-25,15) y (+25,15).',
        'Canal circular de referencia: Ø23.6; ajustar al tubo real.',
        'Palos de escoba: canal circular según diámetro medido.',
        'No sumar el milímetro de separación al diámetro del canal.',
        'Referencias: Pacífico PVC ¾ y Kubiec EMT ¾, ambos ≈23.4.',
        'Confirmar diámetro y pared de las muestras antes del juego.',
    ]
    yy=46
    for t in items:
        yy=s.para(283,yy,t,120,2.8,4.1)+2.1
    assert yy<165,yy

    s.panel(12,175,260,108,'LISTA POR UN MONTAJE - 16 mordazas = 32 mitades')
    rows=[
        ('Pernos de apriete de columna','M6 × 90',32),
        ('Pernos de los tres pisos','M5 × 60',24),
        ('Pernos de la base','M5 × 65',8),
        ('Arandelas M6, ambos extremos','Ø6.4 / Ø12 / espesor 1.6',64),
        ('Arandelas M5 encima del PETG','Ø5.3 / Ø10 / espesor 1',32),
        ('Arandelas M5 debajo de MDF','Ø5.5 / Ø20 / espesor 1.5',24),
        ('Arandelas M5 dentro de rebaje de base','Ø5.3 / Ø15 / espesor 1.2',8),
        ('Tuercas M5 autoblocantes','Altura hasta 6; nominal 5',32),
        ('Tuercas M6 autoblocantes','Altura hasta 6',32),
    ]
    s.table(16,188,[117,105,30],['Pieza','Medida nominal seleccionada','Cantidad'],rows,7.6,2.7)
    s.text(16,267,'Diámetros de arandela: interior / exterior. Longitud de perno medida bajo la cabeza.',2.7)
    s.text(16,275,'Pernos Allen de cabeza cilíndrica, rosca métrica normal M5×0.8 y M6×1.0. Sin roscas impresas.',2.7)

    s.panel(278,175,130,108,'AJUSTE ANTES DEL JUEGO COMPLETO')
    tips=[
        'Los agujeros indicados son medidas finales. Comprobar o terminar con broca después de imprimir.',
        'Para tubo: comenzar con canal = diámetro exterior medido + 0.2. Probar con un cupón del mismo PETG.',
        'PETG: boquilla 0.4; capa 0.2; 6-8 perímetros; relleno 60-80%. Ajustes iniciales, sin capacidad de carga certificada.',
        'Imprimir apoyando la cara z=0. Conservar margen entre mitades al apretar y verificar que el tubo no resbale.',
        'Las arandelas anchas de Ø20 son piezas de selección: confirmar su medida al comprar y revisar el apilamiento real.',
    ]
    yy=187
    for t in tips: yy=s.para(283,yy,t,120,2.75,4.2)+2.5
    assert yy<282,yy
    s.footer(2)


def write_svg():
    # Only cut contours, in nominal mm. No text, marks or clamp outlines to cut.
    ns='http://www.w3.org/2000/svg'; ET.register_namespace('',ns)
    root=ET.Element('{%s}svg'%ns,{'width':'300mm','height':'200mm','viewBox':'0 0 300 200'})
    ET.SubElement(root,'{%s}title'%ns).text='Una lámina de piso MDF 3 mm - cortar 15 - cotas nominales'
    group=ET.SubElement(root,'{%s}g'%ns,{'fill':'none','stroke':'#000000','stroke-width':'0.1'})
    ET.SubElement(group,'{%s}rect'%ns,{'id':'contorno','x':'0','y':'0','width':'300','height':'200'})
    for i,(x,y) in enumerate(COLS,1):
        ET.SubElement(group,'{%s}circle'%ns,{'id':f'C{i}','cx':str(x),'cy':str(200-y),'r':'13'})
    for i,(x,y) in enumerate(SLOTS,1):
        ET.SubElement(group,'{%s}rect'%ns,{'id':f'S{i}','x':str(x-4),'y':str(200-y-3),'width':'8','height':'6','rx':'3','ry':'3'})
    ET.ElementTree(root).write(OUT/'piso_laser_300x200.svg',encoding='utf-8',xml_declaration=True)


def check_geometry():
    assert len(COLS)==4 and len(SLOTS)==8
    for x,y in COLS:
        assert 35<x<300-35 and 35<y<200-35
        for dx in (-25,25):
            assert abs(dx)-2.75>23.6/2
            assert abs(dx)-4>13
    # Perpendicular M5/M6 channels have 19 mm web between their nearest surfaces.
    assert 25-2.75-3.25==19
    # Largest lower washer stays within the base recess over all slot motion.
    assert 15/2+math.hypot(1.5,.5)<22/2
    # With 1 mm upper washer: tip of M5x65 stays 2 mm above underside.
    assert 36-(65-(30+1))==2
    # Nominal M5 floor stack with lower washer and 5 mm nut.
    assert 60-(1+30+15+1.5+5)>2*.8


def main():
    check_geometry()
    for name,path in [('Segoe','segoeui.ttf'),('SegoeB','segoeuib.ttf')]:
        pdfmetrics.registerFont(TTFont(name,str(Path('C:/Windows/Fonts')/path)))
    PDF.parent.mkdir(parents=True,exist_ok=True)
    c=canvas.Canvas(str(PDF),pagesize=(W*mm,H*mm),pageCompression=1)
    c.setTitle('Planos de prototipo: pisos, base y mordazas para magnificación de video')
    c.setAuthor('Diseño propuesto para Tesis_MagnificacionVideo')
    floor_sheet(Sheet(c)); c.showPage(); clamp_sheet(Sheet(c)); c.save()
    write_svg()
    renderer=shutil.which('pdftoppm')
    if not renderer:
        raise RuntimeError('Se requiere pdftoppm existente para renderizar y revisar las dos láminas.')
    for page,name in [(1,'detalle_piso'),(2,'detalle_mordaza')]:
        subprocess.run([renderer,'-f',str(page),'-l',str(page),'-singlefile','-scale-to','2800',
                        '-png',str(PDF),str(OUT/name)],check=True,capture_output=True)
    print(PDF)
    print(OUT/'piso_laser_300x200.svg')
    print('Comprobaciones geométricas de posiciones, interferencias y apilamientos nominales: OK')


if __name__=='__main__':
    main()
