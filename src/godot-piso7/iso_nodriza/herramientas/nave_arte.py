"""Las texturas de la nave por dentro, con los colores del diseño de Cris: chapa hueso gastada con óxido, tripas de fierro y luces ámbar; donde están los tubos, todo tira al azul pálido.
128 x 128 píxeles, a 26 por metro, apiladas en arte/capas.png. Van como son de día: la oscuridad la pone la luz del juego.    Lo usa herramientas/nave.py"""
import os
import numpy as np
from PIL import Image, ImageDraw
AQUI = os.path.dirname(os.path.abspath(__file__)); RAIZ = os.path.join(AQUI, '..')
N = 128; R = np.random.default_rng(1861); PINTA = {}; LISOS = []; COSAS = {}
hx = lambda h: np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], float) if isinstance(h, str) else np.array(h, float)
def capa(f): PINTA[f.__name__] = f; return f
def lleno(h): return np.ones((N, N, 3)) * hx(h)
def ruido(a, k=.05, g=1): a *= 1 + k * (np.repeat(np.repeat(R.random((N // g, N // g, 1)), g, 0), g, 1) * 2 - 1); return a
def manchas(a, color, cuantas, r0, r1, fuerza=.5):
    y, x = np.mgrid[:N, :N]
    for _ in range(cuantas):
        cx, cy, r = R.random() * N, R.random() * N, R.uniform(r0, r1); dx = (x - cx + N / 2) % N - N / 2; dy = (y - cy + N / 2) % N - N / 2; w = np.arctan2(dy, dx); d = np.hypot(dx, dy) / (r * (1 + .3 * np.sin(3 * w + cx) + .2 * np.sin(5 * w + cy)))
        k = (np.floor(np.clip(1 - d, 0, 1) * 4) / 3).clip(0, 1)[..., None] * fuerza; a[:] = a * (1 - k) + hx(color) * k
    return a
def planchas(claro, junta, oxido, filas, sem, remaches=True, tripa=0.):
    """Chapas desparejas encimadas, con la junta oscura y el borde de arriba con luz. tripa: qué parte queda abierta, con los caños a la vista."""
    q = np.random.default_rng(sem); a = lleno(claro); y = 0
    for h in filas:
        x = int(q.integers(0, 30)); x0 = x
        while x < x0 + N:
            w = int(q.integers(22, 46)); w = min(w, x0 + N - x); w = w if x0 + N - x - w > 12 or x + w == x0 + N else x0 + N - x; xs = np.arange(x, x + w) % N; ys = np.arange(y, y + h) % N; t = q.uniform(.84, 1.1); B = np.ix_(ys, xs)
            if q.random() < tripa: # hueco con caños
                a[B] = hx('241c18'); [a.__setitem__(np.ix_(ys[k:k + 3], xs), np.outer((1., .72, .45), hx(('6a5444', '54463c', '7a6450')[k % 9 // 3])).reshape(3, 1, 3)) for k in range(2, h - 4, 4)]; [a.__setitem__(np.ix_(ys, xs[k:k + 1]), a[np.ix_(ys, xs[k:k + 1])] * .6) for k in range(3, w, 5)]
            else:
                a[B] *= t; a[np.ix_(ys[1:2], xs[1:-1])] *= 1.16; a[np.ix_(ys[1:-1], xs[1:2])] *= 1.08; a[np.ix_(ys[-2:-1], xs[1:-1])] *= .8
                if q.random() < .3: c = int(q.integers(5, max(6, w - 14))); [a.__setitem__(np.ix_(ys[5:min(h - 4, 14)], xs[c + k:c + k + 1]), hx('2a221e')) for k in range(0, 9, 2)] # las rejillas
                if remaches: [a.__setitem__(np.ix_(ys[r:r + 1], xs[c:c + 1]), hx(junta) * 1.5) for r in (3, h - 4) for c in (3, w - 4)]
            a[np.ix_(ys[:1], xs)] = hx(junta); a[np.ix_(ys[-1:], xs)] = hx(junta) * .8; a[np.ix_(ys, xs[:1])] = hx(junta); x += w
        y += h
    a = manchas(a, oxido, 13, 4, 15, .34); return ruido(a, .05)
@capa
def lisos(): # cada color liso ocupa 8 x 8
    a = np.zeros((N, N, 3)); assert len(LISOS) <= 256
    for i, h in enumerate(LISOS): x, y = i % 16 * 8, i // 16 * 8; a[y:y + 8, x:x + 8] = hx(h)
    return a
@capa
def placas(): return planchas('8c8072', '3a302a', '7a4a30', (30, 22, 40, 36), 5)
@capa
def fierro(): return planchas('5c524a', '241e1c', '643c28', (16, 26, 20, 30, 36), 8, tripa=.16)
@capa
def costado(): return planchas('9c9080', '32281f', '80502f', (22, 14, 38, 16, 38), 11, tripa=.3)
@capa
def costadotubos(): return planchas('74808a', '222a32', '4c5a60', (22, 14, 38, 16, 38), 13, tripa=.34)
@capa
def pisotubos(): return planchas('5e6a74', '1e262e', '3c5a66', (30, 34, 28, 36), 17)
@capa
def tripa(): # los caños anillados: los anillos van cruzados a lo largo
    a = lleno('6e5c4e'); y = np.arange(N)
    for k, f in ((0, .5), (1, 1.16), (2, 1.), (3, .84), (4, .66)): a[y % 5 == k] *= f
    return ruido(manchas(a, '3c2e28', 8, 5, 16, .4), .06)
@capa
def espejo(): # el piso de la pelea: negro lustrado
    a = lleno('20222a'); y, x = np.mgrid[:N, :N]; a[(x % 64 == 0) | (y % 64 == 0)] = hx('0e1016'); a[(x % 64 == 1) | (y % 64 == 1)] = hx('363a46')
    for _ in range(26): i, j, l = int(R.integers(N)), int(R.integers(N)), int(R.integers(4, 18)); [a.__setitem__(((j - k) % N, (i + k) % N), hx('2c303a')) for k in range(l)]
    return ruido(a, .05)
@capa
def nieve():
    a = manchas(ruido(lleno('b6c0d4'), .03), '98a4c0', 16, 6, 22, .4); return manchas(a, 'd4dcea', 14, 4, 14, .5)
@capa
def carne(): # lo vivo de la nave: nidos, corazones y núcleo
    a = manchas(ruido(lleno('6a4038'), .07), '3c2226', 16, 5, 18, .6); a = manchas(a, '9c6a54', 12, 3, 9, .5)
    for _ in range(16): # venas
        x, y = R.random(2) * N; w = R.random() * 6.28
        for _ in range(46): w += R.uniform(-.4, .4); x += np.cos(w); y += np.sin(w); a[int(y) % N, int(x) % N] = hx('b88464')
    return a
_px = [0, 0, 0]
def lugar(im, d0, n, w, h, f):
    if _px[0] + w > N: _px[:] = [0, _px[1] + _px[2], 0]
    x, y = _px[0], _px[1]; _px[0] += w; _px[2] = max(_px[2], h); assert y + h <= N, n; q = Image.new('RGB', (w, h)); d = ImageDraw.Draw(q); d.fontmode = '1'; f(d, w, h); im.paste(q, (x, y)); COSAS[n] = (x, y, w, h, d0)
ROPA = [(138, 60, 58), (70, 104, 140), (196, 188, 166), (88, 98, 70), (62, 60, 74), (196, 150, 74), (120, 136, 140), (150, 96, 110)]
def cosas1():
    im = Image.new('RGB', (N, N), (60, 50, 44)); L = lambda n, w, h, f: lugar(im, 'cosas', n, w, h, f)
    def estante(d, w, h): # la ropa de la gente, doblada y ordenada por talle: las pilas van de menor a mayor
        d.rectangle((0, 0, w, h), fill=(30, 34, 40))
        for y in range(15, h + 1, 16):
            x, a = 2, 4
            while x + a < w - 1:
                for k in range(int(R.integers(3, 7))): c = ROPA[int(R.integers(8))]; d.rectangle((x, y - 3 - k * 2, x + a, y - 2 - k * 2), fill=c); d.line((x, y - 2 - k * 2, x + a, y - 2 - k * 2), fill=tuple(int(v * .66) for v in c))
                x += a + 2; a = min(9, a + 1)
            d.line((0, y, w, y), fill=(124, 130, 134))
    L('ropa', 52, 48, estante)
    def zapatos(d, w, h):
        d.rectangle((0, 0, w, h), fill=(30, 34, 40))
        for y in range(8, h + 1, 9):
            for x in range(1, w - 6, 7): c = [(60, 44, 36), (30, 30, 34), (200, 196, 186), (120, 50, 44), (70, 80, 100)][int(R.integers(5))]; d.rectangle((x, y - 3, x + 4, y - 2), fill=c); d.rectangle((x, y - 5, x + 1, y - 3), fill=c)
            d.line((0, y, w, y), fill=(124, 130, 134))
    L('zapatos', 36, 45, zapatos)
    def tablero(d, w, h):
        d.rectangle((0, 0, w, h), fill=(52, 44, 38)); d.rectangle((2, 2, w - 3, h - 3), fill=(26, 22, 20)); [d.line((4, y, 4 + int(R.integers(4, w - 9)), y), fill=(236, 164, 72)) for y in range(4, h - 4, 3)]
    L('tablero', 26, 20, tablero); return np.array(im).astype(float)
_cosas = cosas1(); PINTA['cosas'] = lambda: _cosas; CAPAS = list(PINTA)
def guarda():
    q = [np.clip(f(), 0, 255).astype('u1') for f in PINTA.values()]; Image.fromarray(np.concatenate(q)).save(f'{RAIZ}/arte/capas.png'); print(len(q), 'capas', len(LISOS), 'colores lisos')
def foto():
    """La foto del abuelo que Tomero lleva en el bolsillo: la misma de la casa del Cap. 1, con la pala en la acequia. Y el bolsillo vacío."""
    s = lambda v: tuple(int(c * v) for c in (214, 184, 140)); im = Image.new('RGB', (74, 58), (226, 214, 188)); d = ImageDraw.Draw(im); d.rectangle((4, 4, 69, 50), fill=s(.78)); d.rectangle((4, 4, 69, 22), fill=s(.95)); d.polygon([(4, 22), (16, 12), (26, 19), (40, 9), (54, 18), (69, 13), (69, 24), (4, 24)], fill=s(.7))
    [d.rectangle((x, 14, x + 2, 28), fill=s(.42)) for x in (9, 14, 58, 63)]; d.rectangle((4, 27, 69, 50), fill=s(.56)); d.polygon([(38, 27), (44, 27), (62, 50), (40, 50)], fill=s(.86)); [d.line((42 + k * 3, 32 + k * 5, 48 + k * 3, 32 + k * 5), fill=s(1.)) for k in range(4)]
    d.rectangle((25, 12, 35, 13), fill=s(.3)); d.rectangle((27, 9, 33, 12), fill=s(.36)); d.rectangle((28, 14, 32, 18), fill=s(.72)); d.rectangle((26, 19, 34, 31), fill=s(.9)); d.rectangle((26, 31, 29, 43), fill=s(.34)); d.rectangle((31, 31, 34, 43), fill=s(.34)); d.rectangle((24, 20, 25, 30), fill=s(.82)); d.line((37, 14, 37, 42), fill=s(.26), width=1); d.rectangle((35, 40, 39, 46), fill=s(.3)); d.rectangle((34, 24, 37, 25), fill=s(.72))
    a = np.array(im).astype(float); a *= 1 + .05 * (np.random.default_rng(2).random((58, 74, 1)) * 2 - 1); a[30:31, 4:70] *= .86; a[:3, -5:] *= .6; Image.fromarray(a.clip(0, 255).astype('u1')).save(f'{RAIZ}/arte/foto-abuelo.png')
