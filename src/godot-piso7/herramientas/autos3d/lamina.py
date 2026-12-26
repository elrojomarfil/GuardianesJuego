"""Junta los retratos de hace.py en una lámina y en un GIF que gira.   python lamina.py carpeta_de_retratos salida"""
import glob, re, sys
from PIL import Image, ImageChops, ImageDraw, ImageFont

FONDO, RAYA, CLARO = (38, 72, 110), (62, 100, 142), (232, 236, 240)
AUTOS = [('fitito', 'FITITO'), ('ciento', '147'), ('doce', 'DOCE'), ('toro', 'TORINO'), ('cronos', 'SEDAN BLANCO'), ('corola', 'SEDAN GRIS'), ('bora', 'BORA'), ('clasico', 'CLASSIC'), ('dos07', '207'), ('argo', 'HATCH ROJO'), ('furgon', 'KANGOO'), ('etio', 'HATCH BLANCO'), ('chata', 'CHATA 4X4')]
MICROS = [('rojo', 'MICRO TRONCAL'), ('electrico', 'MICRO ELECTRICO'), ('verde', 'MICRO VERDE'), ('amarillo', 'MICRO AMARILLO')]


def cuadros(d, n):
    """Los retratos de un vehículo, por ángulo, con su centro."""
    r = {}
    for f in glob.glob(f'{d}/{n}-*.png'): im = Image.open(f); r[int(re.search(r'-(-?\d+)\.png', f).group(1))] = (im.convert('RGB'), tuple(map(int, im.info['centro'].split())))
    return dict(sorted(r.items()))


def caja(R):
    """El lugar que ocupa en todos los ángulos: izquierda, arriba, derecha, abajo del centro."""
    return max(c[0] for _, c in R), max(c[1] for _, c in R), max(i.width - c[0] for i, c in R), max(i.height - c[1] for i, c in R)


def texto(im, x, y, t, k=2):
    f = ImageFont.load_default_imagefont(); m = Image.new('L', (len(t) * 6 + 2, 12)); ImageDraw.Draw(m).text((0, 0), t, 255, f); m = m.resize((m.width * k, m.height * k), 0); im.paste(CLARO, (x - m.width // 2, y), m)


def lamina(d, lista, angulos, col, sale, k=1):
    """Una fila por vehículo o varias por fila, con los ángulos pedidos uno al lado del otro."""
    todo = [(t, [cuadros(d, n)[a] for a in angulos]) for n, t in lista]; aw = [max(R[i][0].width for _, R in todo) + 10 for i in range(len(angulos))]; W = sum(aw) + 20; filas = [todo[i:i + col] for i in range(0, len(todo), col)]; al = [max(i.height for _, R in f for i, _ in R) + 44 for f in filas]; im = Image.new('RGB', (W * col, sum(al) + 10), FONDO); p = ImageDraw.Draw(im); y = 5
    for x in range(0, im.width, 80): p.line([(x, 0), (x, im.height)], (44, 80, 120))
    for q in range(0, im.height, 80): p.line([(0, q), (im.width, q)], (44, 80, 120))
    for f, h in zip(filas, al):
        for c, (t, R) in enumerate(f):
            x = c * W + 10
            for (i, _), a in zip(R, aw): p_ = ImageChops.difference(i, Image.new('RGB', i.size, FONDO)).convert('L'); s = p_.point(lambda v: 255 if v else 0); im.paste(i, (x + (a - i.width) // 2, y + h - 40 - i.height), s); x += a
            texto(im, c * W + W // 2, y + h - 30, t); p.rectangle([c * W + 3, y, (c + 1) * W - 3, y + h - 4], outline=RAYA)
        y += h
    (im if k == 1 else im.resize((im.width * k, im.height * k), 0)).save(sale)


def gira(d, lista, col, sale, ms=130):
    """Todos girando a la vez."""
    T = [cuadros(d, n) for n, _ in lista]; A = list(T[0]); B = [caja(list(t.values())) for t in T]; w = max(b[0] + b[2] for b in B) + 8; al = [max(b[1] + b[3] for b in B[i:i + col]) + 8 for i in range(0, len(B), col)]; F = []
    for a in A:
        im = Image.new('RGB', (w * col, sum(al)), FONDO)
        for i, (t, b) in enumerate(zip(T, B)): q, c = t[a]; f = i // col; im.paste(q, ((i % col) * w + (w - b[0] - b[2]) // 2 + b[0] - c[0], sum(al[:f]) + al[f] - b[3] - c[1]))
        F.append(im)
    pal = Image.new('RGB', (F[0].width, F[0].height * 3)); [pal.paste(F[i], (0, j * F[0].height)) for j, i in enumerate((2, 8, 16))]; pal = pal.quantize(255, dither=0); F = [f.quantize(palette=pal, dither=0) for f in F]; F[0].save(sale, save_all=True, append_images=F[1:], duration=ms, loop=0)


if __name__ == '__main__':
    d, s = sys.argv[1:3]; lamina(d, AUTOS, (38,), 4, f'{s}/autos-3d.png', 2); lamina(d, MICROS, (38,), 2, f'{s}/micros-3d.png', 1); lamina(d, AUTOS, (90, 0, 322, 270), 2, f'{s}/autos-3d-angulos.png', 1); lamina(d, MICROS, (90, 0, 322, 270), 1, f'{s}/micros-3d-angulos.png', 1); gira(d, AUTOS, 4, f'{s}/autos-girando.gif'); gira(d, MICROS, 2, f'{s}/micros-girando.gif')
