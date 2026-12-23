"""Lo que se ve volando en el Cap. 2: la nave nodriza, recortada de la hoja de personajes. Las medusas que suelta la nave y las torcazas (de cerca y, con "_l", de lejos) se dibujan acá.
   python3 herramientas/volantes.py    escribe arte/volantes.png, arte/volantes-n.png y datos/volantes.json"""
import json, os
from PIL import Image, ImageDraw
from math import cos, sin, pi
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'); R = os.path.join(D, '..', '..')
fr = {k: v['frame'] for k, v in json.load(open(f'{R}/arte/personajes.json'))['frames'].items() if k.startswith('nodriza_')}
A, N = (Image.open(f'{R}/arte/25/personajes{s}.png').convert('RGBA') for s in ('', '-n')); x = y = h = 0; W = 512; sale = {}
for k in sorted(fr, key=lambda k: -fr[k]['h']):
    f = fr[k]
    if x + f['w'] + 1 > W: x = 0; y += h + 1; h = 0
    sale[k] = [x, y, f['w'], f['h']]; x += f['w'] + 1; h = max(h, f['h'])
for i in range(4): sale[f'medusa_{i}'] = [342 + i * 12, 180, 11, 12]
def torcaza(i, k, N=6): # silueta de costado, volando a la derecha: i, el momento del aleteo (None: planea); k, el tamaño. Se pinta seis veces más grande y se achica
    im = Image.new('L', (22 * N, 22 * N)); d = ImageDraw.Draw(im); P = lambda *l: d.polygon([((11 + a * k) * N, (11 + b * k) * N) for a, b in l], 255)
    al = .28 if i is None else cos(i / 8 * 2 * pi); at = 0 if i is None else sin(i / 8 * 2 * pi); dy = al * .9
    P((5.6, -1.2 + dy), (7.6, -.3 + dy), (5.8, .4 + dy), (3.4, 1.5 + dy), (-1, 1.7 + dy), (-4.6, .7 + dy), (-9, 1.6 + dy), (-9.4, .2 + dy), (-4.6, -.6 + dy), (0, -1.5 + dy), (3.6, -1.3 + dy), (4.4, -1.9 + dy))
    for lado, x0, corre in ((1, .2, -5.5), (.85, 1.6, 2.6)): # el ala de este lado y la del otro: suben juntas, y la punta llega después
        m, pt = -al * 5 * lado, -(al * .75 + at * .55) * 9.5 * lado
        P((x0 + 2.4, -.4 + dy), (x0 + 1.9 + corre * .3, m - .3 + dy), (x0 + corre, pt + dy), (x0 + corre * .8 - 1, pt * .8 + dy), (x0 - .9 + corre * .3, m * .7 + .3 + dy), (x0 - 1.2, .4 + dy))
    return im.resize((22, 22), Image.BOX).point(lambda v: 255 if v > 95 else 0)
AVES = {f'torcaza{s}_{n}': (torcaza(None if n == 'planea' else n, k)) for s, k in (('', .95), ('_l', .56)) for n in (*range(8), 'planea')}
for n, k in enumerate(AVES): sale[k] = [(n % 18) * 23, 240 + 0 * n, 22, 22]
ALTO = max(b + q for _, b, _, q in sale.values())
for im, s in ((A, ''), (N, '-n')):
    o = Image.new('RGBA', (W, ALTO))
    for k, (a, b, w, hh) in ((k, sale[k]) for k in fr): f = fr[k]; o.paste(im.crop((f['x'], f['y'], f['x'] + w, f['y'] + hh)), (a, b))
    for i in range(4): # la campana late y los hilos la siguen
        a, b = sale[f'medusa_{i}'][:2]; w = (3, 4, 5, 4)[i]; p = lambda x, y, c: o.putpixel((a + x, b + y), c) if s == '' else o.putpixel((a + x, b + y), (128 + int((x - 5) * 16), 90, 0, 255))
        for y in range(4):
            r = (w - 2, w - 1, w, w)[y]
            for x in range(-r, r + 1): p(5 + x, y, (232, 224, 250, 255) if y == 0 or x == -r + 1 else (176, 156, 214, 255) if y < 3 else (120, 230, 170, 255))
        for k in (-3, -1, 1, 3):
            for y in range(4, 8 + (k * k + i * 2) % 5): p(5 + round(k * w / 5 + (.6 if (y + i) % 4 < 2 else -.6)), y, (140, 120, 186, 255))
    for k, im2 in AVES.items(): o.paste((14, 15, 20, 255) if s == '' else (128, 128, 255, 255), tuple(sale[k][:2]), im2)
    o.save(f'{D}/arte/volantes{s}.png')
json.dump({'cuadros': sale}, open(f'{D}/datos/volantes.json', 'w')); print(W, ALTO, len(sale))
