from pathlib import Path
from PIL import Image, ImageOps, ImageDraw
from pypdf import PdfReader
import sys
sys.stdout.reconfigure(encoding='utf-8')

base = Path(__file__).resolve().parent
files = sorted(base.glob('final-*.png'))
for start in range(0, len(files), 8):
    group = files[start:start+8]
    sheet = Image.new('RGB', (640, 4*470), '#cccccc')
    draw = ImageDraw.Draw(sheet)
    for index, path in enumerate(group):
        im = Image.open(path).convert('RGB')
        im.thumbnail((310, 440))
        x = (index % 2)*320+(320-im.width)//2
        y = (index // 2)*470+22
        sheet.paste(im, (x, y))
        draw.text(((index % 2)*320+8, (index // 2)*470+5), path.stem, fill='black')
    sheet.save(base / f'contacto_{start//8+1}.png')
pdf = base.parents[2] / 'Desarrollo' / 'desarrollo_comparacion.pdf'
for number, page in enumerate(PdfReader(pdf).pages, 1):
    text = page.extract_text() or ''
    print(number, text[:90].replace('\n', ' '))
