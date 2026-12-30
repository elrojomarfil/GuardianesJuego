"""Las texturas del nivel, pintadas por código a 26 píxeles por metro (el tamaño de píxel de los personajes): suelos, paredes, techos, matas de pasto y hojas.
    python herramientas/arte.py"""
import os
import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import gaussian_filter, zoom

D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'arte'); R = np.random.default_rng(1229)
hexa = lambda h: np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], float)
rampa = lambda s: np.array([hexa(c) for c in s.split()])
def ruido(n, *capas):
    """Ruido que repite sin costura: capas de (tamaño en píxeles, fuerza)."""
    a = np.zeros((n, n))
    for t, f in capas: q = gaussian_filter(R.standard_normal((n, n)), t, mode='wrap'); a += q / q.std() * f
    return a
def tonos(v, r, lo=-2.2, hi=2.2): k = np.clip((v - lo) / (hi - lo), 0, .999); return r[(k * len(r)).astype(int)]
def guarda(n, a, alfa=None):
    a = np.clip(a, 0, 255).astype('u1'); a = a if alfa is None else np.dstack([a, np.clip(alfa, 0, 255).astype('u1')]); Image.fromarray(a).save(f'{D}/{n}.png', optimize=True)
def rayas(a, n, largo, ancho, r, dx=0, cruza=True):
    """Pinceladas cortas para abajo (hojitas), con vuelta por los bordes."""
    h, w = a.shape[:2]
    for _ in range(n):
        x, y, l = R.integers(w), R.integers(h), R.integers(*largo); k = r[R.integers(len(r))]; d = R.integers(-1, 2) if dx else 0
        for i in range(l): a[(y + i) % h, (x + (d if i < l // 2 else 0) + np.arange(ancho)) % w] = k * (1.12 if i == 0 else 1)

# ---------- suelos ----------
def pasto():
    n = 256; r = rampa('5a5a2c 666631 727038 7e7a3e 8a8446 989050'); a = tonos(ruido(n, (22, .9), (5, .5), (.7, .75)), r); rayas(a, 5200, (2, 5), 1, rampa('525228 60602e 7e7a3e 8f8848 a09a58'), 1); rayas(a, 260, (1, 2), 1, rampa('c8b868 b8a85a d8cc84')); guarda('pasto', a)
def tierra():
    n = 256; r = rampa('655238 715d40 7d6847 88724f 937c58 9f8863'); a = tonos(ruido(n, (26, .9), (6, .6), (.8, .5)), r); d = [(R.integers(n), R.integers(n)) for _ in range(420)]
    for x, y in d: # piedritas, con su sombra
        l = R.integers(1, 4); k = rampa('b89a78 a88868 c8ac88')[R.integers(3)]; a[(y + 1) % n, np.arange(x, x + l) % n] = hexa('5a4430'); a[y, np.arange(x, x + l) % n] = k
    guarda('tierra', a)
def barro(): guarda('barro', tonos(ruido(128, (9, .8), (2, .6), (.6, .4)), rampa('3e2c22 4a3528 57402f 644a36 70553e')))
def huella():
    n = 256; guarda('ruido', np.repeat(np.clip(128 + 42 * ruido(n, (9, .7), (3, .6), (1, .5)), 0, 255)[..., None], 3, 2))

# ---------- paredes, techos y maderas ----------
def adobe():
    n = 208; a = tonos(ruido(n, (14, .8), (2, .5), (.6, .5)), rampa('8a6244 966c4c a27754 ac805c b68a66')); bh, bw = 4, 11
    for j in range(n // bh):
        o = (j % 2) * 5; a[j * bh] = a[j * bh] * .8
        for x in range(o, n + 11, bw): a[j * bh:j * bh + bh, x % n] *= .82; a[j * bh:j * bh + bh, np.arange(x + 1, x + bw) % n] *= R.uniform(.93, 1.07)
    return a
def paredes():
    a = adobe(); guarda('adobe', a); n = a.shape[0]; cal = tonos(ruido(n, (18, .8), (3, .4), (.6, .4)), rampa('b0a084 bdad90 c8b99c d0c3a6 d8cbb0')); m = ruido(n, (12, .8), (4, .5), (1, .25)); y = np.arange(n)[:, None]; m = m - .9 + 1.6 * np.exp(-((n - y) % 78) / 12.) # abajo se cae más: se repite cada 3 metros
    rota = m > 1.05; b = np.where(rota[..., None], a * .95, cal); borde = rota & ~np.roll(rota, 1, 0); b[borde] = hexa('7c6248'); b[np.roll(borde, -1, 0) & ~rota] = hexa('f0e6cc'); guarda('cal', b)
def ladrillo():
    n = 208; a = tonos(ruido(n, (10, .6), (.7, .5)), rampa('8a4530 96503a a25a42 ae664c'))
    for j in range(n // 4):
        a[j * 4] = hexa('8c7a68')
        for x in range((j % 2) * 4, n + 8, 8): a[j * 4:j * 4 + 4, x % n] = hexa('8c7a68'); a[j * 4 + 1:j * 4 + 4, np.arange(x + 1, x + 8) % n] *= R.uniform(.84, 1.1)
    guarda('ladrillo', a)
def teja():
    n = 208; a = np.zeros((n, n, 3)); r = rampa('8a4632 9c5238 ac6042 b86c4c c47a58') # u a lo largo de la cumbrera, v para abajo
    for j in range(n // 8):
        for i in range(n // 6 + 1):
            x = i * 6 + (j % 2) * 3; k = r[np.clip(R.normal(2, 1.1), 0, 4.9).astype(int)]
            for q, f in enumerate((.62, .9, 1.08, 1.12, 1., .8)): a[j * 8:j * 8 + 8, (x + q) % n] = k * f
        a[j * 8] *= .58; a[j * 8 + 1] *= 1.1
    m = ruido(n, (7, .9), (1, .4)) > 1.7; a[m] = a[m] * .6 + hexa('6a6a38') * .4; guarda('teja', a)
def cania():
    n = 208; a = np.zeros((n, n, 3)); r = rampa('5c4c36 6c5a40 7a684a 887454')
    for i in range(0, n, 3): a[:, i:i + 3] = (r[R.integers(4)] * R.uniform(.9, 1.08, (n, 1)))[:, None]; a[:, i] *= .66
    for y in range(0, n, 26): a[y:y + 2] *= .7
    m = ruido(n, (9, 1.), (2, .5)); a[m > 1.3] = a[m > 1.3] * .72; guarda('cania', a)
def chapa():
    n = 208; x = np.arange(n); o = np.array((.7, .88, 1.05, 1.14, 1.05, .88))[x % 6 if n % 6 == 0 else (x % 208) * 6 // 6 % 6]; a = tonos(ruido(n, (16, .8), (1, .3)), rampa('7c8284 868c8e 90979a 9aa2a4')) * o[None, :, None]; m = ruido(n, (9, .8), (2, .6)); a[m > 1.05] = (hexa('8a5236') * o[None, :, None] * np.ones((n, n, 1)))[m > 1.05]; a[m > 1.8] *= .75
    for y in range(0, n, 52): a[y] *= .6; a[y + 1] *= 1.15
    guarda('chapa', a)
def madera():
    n = 208; a = np.zeros((n, n, 3)); r = rampa('6a4a32 765439 825f42 8e6a4b 9a7655')
    for j in range(n // 5 + 1):
        s = slice(j * 5, j * 5 + 5); h = len(range(*s.indices(n)))
        if not h: continue
        a[s] = r[R.integers(1, 5)] * R.uniform(.92, 1.06) * (1 + .09 * gaussian_filter(R.standard_normal((h, n, 1)), (0, 5, 0), mode='wrap') * 4); a[j * 5] *= .6
        for _ in range(3): a[s, R.integers(n)] *= .72
    guarda('madera', a)
def palo(): n = 64; g = gaussian_filter(R.standard_normal((n, n)), (7, .5), mode='wrap'); guarda('palo', tonos(g / g.std(), rampa('5a4632 68523c 766048 846e54 947e62')))
def piso():
    n = 208; a = np.zeros((n, n, 3))
    for j in range(26):
        for i in range(26): a[j * 8:j * 8 + 8, i * 8:i * 8 + 8] = hexa('9c6450' if (i + j) % 2 else '8a5745') * R.uniform(.88, 1.08); 
    a[::8] *= .72; a[:, ::8] *= .72; m = ruido(n, (8, 1.), (1, .4)); a[m > 1.3] *= .8; guarda('piso', a)
def lisos():
    """Un color por cuadradito de 8 x 8, para lo chico: vidrio, tela, fierro, etc."""
    L = COLORES; a = np.zeros((64, 64, 3))
    for i, k in enumerate(L.values()): y, x = i // 8 * 8, i % 8 * 8; a[y:y + 8, x:x + 8] = hexa(k) * (1 + .05 * R.standard_normal((8, 8, 1)))
    guarda('lisos', a)
COLORES = {'fierro': '4a4c54', 'fierroc': '7c8088', 'negro': '1c1a1e', 'oxido': '8a4e30', 'vidrio': '3a5260', 'vidriol': 'ffc870', 'blanco': 'e0d8c4', 'rojo': 'a03428', 'celeste': '7ca0b4', 'azul': '3e5a80', 'verde': '4e6a44', 'verdem': '6c8a5c', 'amarillo': 'd0a040', 'carbon': '2c2624', 'ceniza': '8c8478', 'hueso': 'd0c4a8', 'cuero': 'b0a48c', 'cueror': '6e4a34',
    'lona': '8a8258', 'piel': 'c8906c', 'crema': 'c8b890', 'rosa': 'b87c78', 'plastico': '88b0b8', 'verdebot': '3c7a54', 'cemento': '9a948a', 'cementoo': '7c766c', 'goma': '26242a', 'cama': '8a5a6a', 'frazada': '9c4a38', 'mesa': '7a5236', 'pan': 'c89858', 'paja': 'c8a858', 'pajao': 'a08040', 'ladrilloliso': '9a523a', 'virgen': '4a70a0', 'vela': 'f0e0b0', 'callisa': 'd8c9ac', 'puerta': '4a6a5c', 'puertao': '3a5448', 'marron': '5a3c28', 'camion': '5e7c7a', 'camiono': '48605e', 'cromo': 'b0b4b4', 'baba': '2c7a3c', 'babal': '62e87c', 'naranja': 'd8763c', 'bidon': '3f7038', 'uva': '5c3458', 'raiz': '3c4436'}

# ---------- matas y hojas: el color lo pone el lugar, acá va la luz ----------
def matas():
    """Ocho matas de 20 x 30: cuatro altas, dos bajas, una con flor y una seca con espiga."""
    A = np.zeros((30, 160)); L = np.zeros((30, 160))
    for m in range(8):
        alto = (28, 26, 23, 27, 11, 8, 17, 28)[m]; k = (15, 13, 14, 10, 11, 9, 9, 8)[m]
        for i in range(k):
            x = 10 + R.normal(0, 3.2); h = int(alto * R.uniform(.45, 1)); v = R.uniform(-.22, .22) + (x - 10) * .035; t = R.choice([.62, .78, .92, 1.08])
            for y in range(h):
                q = y / h; px = int(round(x + v * y * (.4 + q))); py = 29 - y
                if 0 <= px < 20: A[py, m * 20 + px] = 1; L[py, m * 20 + px] = t * (.55 + .62 * q)
                if m == 7 and q > .72 and 0 <= px + 1 < 20: A[py, m * 20 + px + (y % 2)] = 1; L[py, m * 20 + px + (y % 2)] = 1.5
            if m == 6 and i < 4 and 0 < px < 19: A[py - 1:py + 1, m * 20 + px - 1:m * 20 + px + 2] = 1; L[py - 1:py + 1, m * 20 + px - 1:m * 20 + px + 2] = 2. # 2: la flor
    im = np.repeat(np.clip(L * 127, 0, 255)[..., None], 3, 2); guarda('matas', im, A * 255)
def hojas():
    """Cuatro puñados de hojas de 32 x 32: dos de álamo, uno de parra y uno de algarrobo."""
    A = np.zeros((32, 128)); L = np.zeros((32, 128))
    for m in range(4):
        n, tam = ((150, 1), (120, 1), (46, 3), (170, 1))[m]
        for i in range(n):
            a, d = R.uniform(0, 6.283), np.sqrt(R.uniform(0, 1)) * (14, 12.5, 13, 14.5)[m]; x, y = int(16 + np.cos(a) * d * (.8 if m < 2 else 1)), int(16 + np.sin(a) * d * (1. if m != 3 else .72)); l = .95 + .3 * -(y - 16) / 16 + R.normal(0, .12); w, h = ((2, 2), (2, 2), (4, 3), (2, 1))[m]
            for j in range(h):
                for q in range(w):
                    if m == 2 and (q in (0, 3)) and j == 0: continue
                    if 0 <= y + j < 32 and 0 <= x + q < 32: A[y + j, m * 32 + x + q] = 1; L[y + j, m * 32 + x + q] = l * (1.12 if j == 0 else .86)
    guarda('hojas', np.repeat(np.clip(L * 127, 0, 255)[..., None], 3, 2), A * 255)

if __name__ == '__main__':
    for f in (pasto, tierra, barro, huella, paredes, ladrillo, teja, cania, chapa, madera, palo, piso, lisos, matas, hojas): f()
    im = Image.new('RGB', (208 * 6 + 256, 470), (90, 90, 60)); x = 0
    for n in ('pasto', 'tierra', 'cal', 'teja', 'chapa', 'madera'): q = Image.open(f'{D}/{n}.png').crop((0, 0, 208, 208)); im.paste(q, (x, 0)); x += 208
    x = 0
    for n in ('adobe', 'ladrillo', 'piso', 'barro', 'palo', 'lisos'): im.paste(Image.open(f'{D}/{n}.png').crop((0, 0, 208, 208)), (x, 210)); x += 208
    q = Image.open(f'{D}/matas.png'); im.paste(q, (0, 425), q); q = Image.open(f'{D}/hojas.png'); im.paste(q, (200, 425), q); im.save('/tmp/arte.png')
