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
    L = COLORES; a = np.zeros((128, 64, 3))
    for i, k in enumerate(L.values()): y, x = i // 8 * 8, i % 8 * 8; a[y:y + 8, x:x + 8] = hexa(k) * (1 + .05 * R.standard_normal((8, 8, 1)))
    guarda('lisos', a)
COLORES = {'fierro': '4a4c54', 'fierroc': '7c8088', 'negro': '1c1a1e', 'oxido': '8a4e30', 'vidrio': '3a5260', 'vidriol': 'ffc870', 'blanco': 'e0d8c4', 'rojo': 'a03428', 'celeste': '7ca0b4', 'azul': '3e5a80', 'verde': '4e6a44', 'verdem': '6c8a5c', 'amarillo': 'd0a040', 'carbon': '2c2624', 'ceniza': '8c8478', 'hueso': 'd0c4a8', 'cuero': 'b0a48c', 'cueror': '6e4a34',
    'lona': '8a8258', 'piel': 'c8906c', 'crema': 'c8b890', 'rosa': 'b87c78', 'plastico': '88b0b8', 'verdebot': '3c7a54', 'cemento': '9a948a', 'cementoo': '7c766c', 'goma': '26242a', 'cama': '8a5a6a', 'frazada': '9c4a38', 'mesa': '7a5236', 'pan': 'c89858', 'paja': 'c8a858', 'pajao': 'a08040', 'ladrilloliso': '9a523a', 'virgen': '4a70a0', 'vela': 'f0e0b0', 'callisa': 'd8c9ac', 'puerta': '4a6a5c', 'puertao': '3a5448', 'marron': '5a3c28', 'camion': '5e7c7a', 'camiono': '48605e', 'cromo': 'b0b4b4', 'hierro': '2e5a48', 'hierroc': '4a7c66', 'marmol': 'd4d2cc', 'marmolo': 'aaa8a6', 'travertino': 'b8a888', 'asfaltoc': '5a5c64', 'linea': 'b4b0a4', 'cartelv': '2e6a50', 'morado': '5c3c5c', 'naranja': 'c87038', 'bolsa': '1e2024', 'bolsac': '34383e', 'bronco': '2a4272', 'broncoc': '4a68a0', 'franja1': 'f4aa3a', 'franja2': 'ec762c', 'franja3': 'ce4230',
    'plzverde': '3c6e50', 'luzc': 'ffd89a', 'luzf': 'dff0ff', 'luzv': '4cff9a', 'luzr': 'ff4a3c', 'luza': '6ab8ff', 'brasa': 'ff8a30', 'tela': 'c8c4bc', 'telao': '9a968e', 'sangre': '3a1614', 'tanque': '9aa0a4', 'tanqueo': '5a6268', 'oscuro': '12121a', 'noche': '1c2434',
    'bronce': '46483e', 'bronceo': '2e302c', 'broncec': '6a6e5c', 'granegro': '2a2c32', 'granegroc': '464a52'}
PRENDE = {'luzc', 'luzf', 'luzv', 'luzr', 'luza', 'brasa'}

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


# ---------- la ciudad ----------
def manchas(a, n, umbral, color, f=.5, t=9): m = ruido(n, (t, .9), (2, .4)); q = m > umbral; a[q] = a[q] * (1 - f) + hexa(color) * f
def grietas(a, cuantas, largo, color):
    n = a.shape[0]
    for _ in range(cuantas):
        x, y, d = R.uniform(0, n), R.uniform(0, n), R.uniform(0, 6.283)
        for _ in range(R.integers(*largo)): a[int(y) % n, int(x) % n] = hexa(color); d += R.normal(0, .5); x += np.cos(d); y += np.sin(d)
def asfalto():
    n = 256; a = tonos(ruido(n, (30, .9), (7, .4), (.6, .55)), rampa('3c3e46 43454d 4a4c54 51535a 585a60')); manchas(a, n, 1.5, '34353c', .7, 12); manchas(a, n, 1.9, '62625f', .5, 5); grietas(a, 16, (20, 70), '2c2d34'); q = R.random((n, n)); a[q > .994] = hexa('74756f'); a[q < .004] = hexa('2c2d33'); guarda('asfalto', a)
def baldosas(nombre, r, junta, lado, varia=.07, dibujo=None, rotas=.03):
    n = 208; m = n // lado; a = np.zeros((n, n, 3)); c = rampa(r)
    for j in range(m):
        for i in range(m):
            k = c[min(len(c) - 1, max(0, int(R.normal(len(c) / 2, .8))))] * R.uniform(1 - varia, 1 + varia); s = np.s_[j * lado:(j + 1) * lado, i * lado:(i + 1) * lado]; a[s] = k
            if dibujo == 'panes': a[j * lado + lado // 2, i * lado:(i + 1) * lado] *= .9; a[j * lado:(j + 1) * lado, i * lado + lado // 2] *= .9
            if R.random() < rotas: a[s] = hexa('5c5248') * R.uniform(.8, 1.1)
            a[j * lado, i * lado:(i + 1) * lado] = hexa(junta) * R.uniform(.9, 1.1); a[j * lado:(j + 1) * lado, i * lado] = hexa(junta); a[j * lado + 1, i * lado + 1:(i + 1) * lado] *= 1.07
    a *= 1 + .05 * ruido(n, (14, .8), (1, .3))[..., None]; manchas(a, n, 1.7, '4c463e', .35); return nombre, a
def veredas():
    for q in (baldosas('vereda', 'a09480 aa9e88 b2a68e', '7c7264', 8, dibujo='panes'), baldosas('losa', '8c8a84 949288 9c988e', '66645e', 26, .05, rotas=0), baldosas('plaza', '868890 90929a 9a9ca2', '62646c', 13, .06, 'panes'), baldosas('interior', 'a8987c b0a084 9a8a70', '6c604e', 10, .05)): guarda(*q)
def revoques():
    """Paredes pintadas: chorreado abajo de las cornisas, humedad al pie y pintura saltada. Se repiten cada 8 metros."""
    n = 208
    for k, r in {'crema': 'b8a888 c4b594 cebf9e d6c8a8', 'celeste': '7c9aa8 88a6b4 94b0bc a0bac4', 'rosa': 'b08478 bc9084 c69c8e cea698', 'ocre': 'b08a4c bc9656 c6a060 cea86a', 'gris': '84868c 8e9096 989a9e a2a4a6', 'verde': '7c9478 889e82 92a88c 9cb096', 'rojo': '8c4038 984840 a25048 aa5a50', 'blanco': 'c0beb8 cac8c0 d2d0c8 dad8d0'}.items():
        a = tonos(ruido(n, (20, .9), (3, .4), (.6, .3)), rampa(r)); y = np.arange(n)[:, None]; ch = gaussian_filter(R.standard_normal((n, n)), (16, .8), mode='wrap'); ch /= ch.std(); a[(ch > 1.35)] *= .88
        m = ruido(n, (9, .8), (2, .5), (.8, .2)) - 1.35 + 1.9 * np.exp(-(n - 1 - y) / 13.); a[m > .55] = a[m > .55] * .62 + hexa('5a5650') * .3; q = m > 1.15; a[q] = (hexa('8a7a66') * (1 + .1 * R.standard_normal((n, n, 1))))[q]; grietas(a, 5, (15, 50), '6c6258'); guarda('rev_' + k, a)
def persiana():
    n = 208; a = np.zeros((n, n, 3)); a[:] = hexa('70767c'); x = np.arange(n)
    for y in range(n): a[y] *= (1.16, 1., .86, .66)[y % 4]
    a *= 1 + .05 * ruido(n, (12, 1.))[..., None]; manchas(a, n, 1.4, '7a4c34', .55); guarda('persiana', a)
def techos():
    n = 208
    for k, r, j in (('membrana', '7c8288 868c92 90969a 9aa0a2', '5c6268'), ('membranar', '7c4a40 885448 925c50 9a6458', '5c3830')):
        a = tonos(ruido(n, (18, .8), (3, .5), (.7, .3)), rampa(r))
        for y in range(0, n, 26): a[y] = hexa(j); a[y + 1] *= 1.12
        a[:, ::104] *= .75; manchas(a, n, 1.5, '4a4844', .4, 14); guarda(k, a)
def vidriera():
    """El vidrio de un negocio a oscuras: lo que se adivina adentro y el reflejo de la luna, en diagonal."""
    n = 104; a = np.zeros((n, n, 3)); a[:] = hexa('1a2230'); y, x = np.mgrid[:n, :n]
    for h in (30, 56, 82): # estantes
        a[h:h + 2] = hexa('3a3c40'); i = 2
        while i < n - 6: w, al = R.integers(3, 8), R.integers(5, 16); a[h - al:h, i:i + w] = rampa('3c3440 34424a 4a3c34 2e3a44 443c2c')[R.integers(5)]; i += w + R.integers(1, 6)
    d = (x + y) % 104; b = ((d > 20) & (d < 34)) | ((d > 38) & (d < 42)); a[b] = a[b] * .72 + hexa('7088a8') * .28; guarda('vidriera', a)
def marmol():
    n = 104; a = tonos(ruido(n, (10, .8), (1, .2)), rampa('bab8b4 c6c4c0 d0cecb d8d6d2')); grietas(a, 9, (20, 50), 'a09ea0'); guarda('marmolt', a)
def hospital():
    """El Hospital Central, de las fotos que pasó Cris. Tiras de ventanas de las alas (hosala) y ventanas sueltas de las torres curvas (hostor), tres pisos de 3,5 metros por dibujo;
    los paños del medio (hospano, 17 x 21 metros), las esquinas vidriadas (hosvid), el revoque (hosliso, hosmar), el travertino (trave), los adoquines de la rampa (adoq) y el helipuerto (helip)."""
    global R; antes, R = R, np.random.default_rng(1937); MU = rampa('8c929e 969ca8 a0a6b0'); BL = hexa('dcdedc'); T = 273; P = 91
    def hueco(a, y, x, w, h):
        a[y:y + h, x:x + w] = hexa('1c2434'); b = int(R.choice([h, h, h, h - 6, h - 12, h // 2, 0]))
        if b: a[y:y + b, x:x + w] = BL * R.uniform(.88, 1.); a[y:y + b:4, x:x + w] *= .88; b < h and a.__setitem__((slice(y + b, y + b + 1), slice(x, x + w)), hexa('10141e'))
        a[y:y + h, x + w // 2] = hexa('8c929a')
    a = tonos(ruido(T, (24, .8), (1, .2)), MU)
    for p in range(3):
        y = p * P; a[y + 19:y + 22] = hexa('4c5464'); a[y + 22:y + 63] = BL * .84; a[y + 63:y + 66] = hexa('6c7482'); a[y + 66] *= 1.1
        for i in range(7): hueco(a, y + 23, i * 39 + 1, 30, 39)
    for _ in range(9): y, x = int(R.integers(3)) * P + 68, int(R.integers(6)) * 39 + 6; a[y:y + 11, x:x + 17] = hexa('b4b8ba'); a[y + 2:y + 9, x + 3:x + 10] = hexa('7c828a'); a[y + 11:y + 13, x:x + 17] = hexa('5c6472') # los aires
    guarda('hosala', a); a = tonos(ruido(T, (24, .8), (1, .2)), MU * 1.04)
    for p in range(3):
        for i in range(4): x = i * 68 + 16; a[p * P + 20:p * P + 23, x - 3:x + 41] = hexa('5c6472'); hueco(a, p * P + 23, x, 38, 39); a[p * P + 62:p * P + 64, x - 2:x + 40] = hexa('78808c')
    guarda('hostor', a)
    w, h = 442, 546; PA = rampa('9c9ca6 a4a4ae acacb4'); a = tonos(ruido(w + h, (24, .8), (1, .2)), PA)[:h, :w]
    for i, y in enumerate(range(0, h, 42)):
        a[y:y + 2] = hexa('5e6270'); a[y + 2:y + 4] *= 1.12
        if i in (0, 2, 11): [hueco(a, y + 6, x + q, 34, 32) for x in (4, 94, 182, 270, 360) for q in (0, 39)]
    guarda('hospano', a); a = np.zeros((104, 104, 3)); a[:] = hexa('26324a'); y, x = np.mgrid[:104, :104]; a[((x + y) % 104 > 60) & ((x + y) % 104 < 78)] = hexa('3e506c')
    for _ in range(6): i, q = R.integers(4), R.integers(4); a[i * 26:i * 26 + 26, q * 26:q * 26 + 26] = hexa(['4a5e7c', '1c2434', '56687e'][R.integers(3)])
    for i in range(0, 104, 26): a[i:i + 2] = hexa('c0c4c8'); a[:, i:i + 2] = hexa('c0c4c8')
    guarda('hosvid', a); guarda('hosliso', tonos(ruido(104, (14, .8), (1, .2)), MU)); guarda('hosmar', tonos(ruido(104, (14, .8), (1, .2)), rampa('4e586e 566078 5e6880')))
    a = tonos(ruido(104, (12, .7), (1.4, .5)), rampa('a89878 b4a484 beae90 c8b89a'))
    for i, y in enumerate(range(0, 104, 13)): a[y] = hexa('8a7c62'); a[y + 1] *= 1.07; [a.__setitem__((slice(y, y + 13), (x + i % 2 * 13) % 104), hexa('94866a')) for x in range(0, 104, 26)]
    guarda('trave', a); a = np.zeros((208, 208, 3)); a[:] = hexa('4c3a34'); r = rampa('7a584c 846054 8c685a 947264 80645a'); n = ruido(208, (30, 1.))
    for j in range(26):
        for i in range(14): x = i * 16 + j % 2 * 8; a[np.ix_(np.arange(j * 8 + 1, j * 8 + 8), np.arange(x + 1, x + 16) % 208)] = r[R.integers(5)] * R.uniform(.94, 1.06)
    guarda('adoq', a * (1 + .07 * n[..., None])); w, h = 546, 442; a = tonos(ruido(w, (30, .9), (2, .4)), rampa('a8a49a b4b0a6 bebab0 c6c2b8'))[:h]; ro = rampa('b04c60 bc586c a84458'); q = tonos(ruido(w, (9, .8), (1, .4)), ro)[:h]
    y, x = np.mgrid[:h, :w]; g = ruido(w, (3, .8), (1, .5))[:h] < 1.25; cx, cy = w // 2, h // 2; borde = (np.minimum(x, w - 1 - x) > 14) & (np.minimum(y, h - 1 - y) > 14); borde &= ~((np.minimum(x, w - 1 - x) > 20) & (np.minimum(y, h - 1 - y) > 20)); a[borde & g] = hexa('e4e2da')
    cruz = ((abs(x - cx) < 150) & (abs(y - cy) < 48)) | ((abs(x - cx) < 48) & (abs(y - cy) < 150)); a[cruz & g] = q[cruz & g]; hh = (abs(y - cy) < 40) & (((abs(x - cx) > 20) & (abs(x - cx) < 34)) | ((abs(x - cx) < 34) & (abs(y - cy) < 7))); a[hh & g] = hexa('e8e4dc')
    for i in range(0, w, 78): a[:, i] *= .82
    for i in range(0, h, 78): a[i] *= .82
    grietas(a[:, :h], 7, (30, 90), '8a867c'); guarda('helip', a); R = antes
def cesped():
    n = 256; a = tonos(ruido(n, (20, .8), (4, .5), (.7, .6)), rampa('3c4a30 445436 4e5e3c 586842')); rayas(a, 4200, (2, 4), 1, rampa('3a482e 4e5e3a 627048 6c7850'), 1); guarda('pasto', a)
def plaza_san_martin():
    """La plaza San Martín: el granito del monumento, el piso de listones grises y los colores del bronce, que se agregan a lisos.png sin tocar los demás."""
    global R; antes, R = R, np.random.default_rng(1904); n = 208; a = tonos(ruido(n, (22, .9), (5, .5), (1, .45)), rampa('8c6c54 a07e60 b0906e bc9c78 c8aa86')); manchas(a, n, 1.5, '7a5a4a', .5, 7); manchas(a, n, 1.6, 'd8bc98', .5, 4); grietas(a, 14, (30, 90), '5e4838'); guarda('roca', a)
    a = np.zeros((n, n, 3)); c = rampa('8c867c 968f84 a0998c aaa396')
    for i in range(8): # paños de un metro; en cada uno, listones finos, y uno cada tanto liso
        for j in range(4):
            y, x = i * 26, j * 52 + (i % 2) * 26; k = c[R.integers(4)]; X = np.arange(x, x + 52) % n; a[np.ix_(range(y, y + 26), X)] = k * R.uniform(.96, 1.04)
            if R.random() < .72: [a.__setitem__(np.ix_([y + q], X), a[np.ix_([y + q], X)] * .84) for q in range(0, 26, 4)]
            a[y, X] = hexa('6a645a'); a[y:y + 26, X[0]] = hexa('6a645a')
    manchas(a, n, 1.8, '5e5850', .3); guarda('sanmartin', a)
    a = np.array(Image.open(f'{D}/adoq.png').convert('L')).astype(float)[..., None] / 100. * hexa('8e8676'); guarda('franja', np.clip(a, 0, 255)) # los adoquines grises del borde de los canteros
    L = np.array(Image.open(f'{D}/lisos.png').convert('RGB')).astype(float)
    for i, (k, v) in enumerate(COLORES.items()):
        if k in ('bronce', 'bronceo', 'broncec', 'granegro', 'granegroc'): y, x = i // 8 * 8, i % 8 * 8; assert y < 128; L[y:y + 8, x:x + 8] = hexa(v) * (1 + .05 * R.standard_normal((8, 8, 1)))
    guarda('lisos', L); R = antes
def esquina():
    """La esquina de España y Espejo: el hormigón con las marcas del encofrado y la corteza de los plátanos, clara y a manchones."""
    global R; antes, R = R, np.random.default_rng(1190); n = 208; a = tonos(ruido(n, (30, .7), (6, .5), (1, .4)), rampa('7c766c 868076 90897e 9a9388')); a[::13] *= .86
    for y in range(0, n, 13): a[y:y + 13, int(R.integers(n))] *= .85
    manchas(a, n, 1.7, '5c5850', .4, 9); guarda('hormigon', a); n = 64; m = ruido(n, (7, 1.), (2, .5)); a = tonos(ruido(n, (3, .5), (1, .5)), rampa('9a9680 a8a48c b4b098')); a[m > .5] = hexa('76786a'); a[m < -.9] = hexa('ccc8b0'); guarda('corteza', a); R = antes
def cuadra():
    """La cuadra de España 1200: la laja gris del hotel las baldosas de la entrada del ex Banco Hipotecario y las tejuelas de sus techos."""
    global R; antes, R = R, np.random.default_rng(1224); n = 208; a = np.zeros((n, n, 3)); a[:] = hexa('766f6d'); k = hexa('857d7a')
    for y in range(0, n, 4):
        x = -int(R.integers(24))
        while x < n: w = int(R.integers(12, 30)); a[np.ix_(range(y, y + 3), np.arange(x, x + w - 1) % n)] = k * R.uniform(.93, 1.07); x += w
    guarda('laja', a * (1 + .05 * ruido(n, (24, 1.))[..., None])); guarda(*baldosas('placita', 'a09484 a89c8a b0a492', '7a7064', 13, .05, rotas=.01))
    n = 104; y, x = np.mgrid[:n, :n]; a = tonos(ruido(n, (8, .6), (.8, .4)), rampa('544c44 5e554c 685f55 72685d')); a[((x + y) % 8 == 0) | ((x - y) % 8 == 0)] *= .6; m = ruido(n, (5, 1.), (1, .3)) > 1.; a[m] = a[m] * .45 + hexa('567a68') * .55; guarda('tejuela', a); R = antes # las tejuelas en rombo, con verdín
CIUDAD = (asfalto, veredas, revoques, persiana, techos, vidriera, marmol, hospital, cesped)

if __name__ == '__main__':
    import sys
    if sys.argv[1:]: [globals()[f]() for f in sys.argv[1:]]; sys.exit() # solo esas: python herramientas/arte.py hospital
    for f in (tierra, barro, huella, ladrillo, chapa, madera, palo, piso, lisos, matas, hojas) + CIUDAD: f()
    L = ['asfalto', 'vereda', 'losa', 'plaza', 'rev_crema', 'rev_celeste', 'rev_rojo', 'persiana', 'membrana', 'membranar', 'vidriera', 'marmolt', 'hosp', 'hospo', 'ladrillo', 'pasto', 'interior', 'lisos']; im = Image.new('RGB', (210 * 6, 630))
    for i, q in enumerate(L): im.paste(Image.open(f'{D}/{q}.png').crop((0, 0, 208, 208)), (i % 6 * 210, i // 6 * 210))
    im.save('/tmp/arte.png')
