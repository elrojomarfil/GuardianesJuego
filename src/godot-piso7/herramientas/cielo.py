"""Junta en arte/cielo.png lo que se ve detrás del valle: la cordillera y la precordillera de la portada (tools/arte/cordillera.py) y los dos bancos
de nubes (herramientas/exportar_valle.js). Las filas de cada una están en shaders/cielo.gdshader."""
import os
from PIL import Image
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'); A = os.path.join(D, '../../arte/25')
o = Image.new('RGBA', (1280, 280))
for im, y in ((f'{A}/sierra-lejos.png', 0), (f'{A}/sierra-cerca.png', 104), (f'{D}/modelos/cielo/nubes0.png', 150), (f'{D}/modelos/cielo/nubes1.png', 200)):
    i = Image.open(im).convert('RGBA'); o.paste(i.crop((0, 0, i.width, min(i.height, 280 - y, 80 if y >= 200 else 50 if y >= 150 else 999))), (0, y))
o.save(f'{D}/arte/cielo.png')
