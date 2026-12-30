# PROTOTYPE - NOT FOR PRODUCTION
"""Las texturas del piso 7, pintadas con cuentas: 128 x 128 píxeles cada una, a 26 por metro. Quedan apiladas en arte/capas.png y el juego las carga como capas.
Los colores van como son de día: la oscuridad la pone la luz del juego.
    python herramientas/arte.py"""
import math, os
import numpy as np
from PIL import Image, ImageDraw, ImageFont
AQUI = os.path.dirname(os.path.abspath(__file__)); RAIZ = os.path.join(AQUI, '..')
N = 128; R = np.random.default_rng(707); PINTA = {}; LISOS = []; COSAS = {}
hx = lambda h: np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], float)
def capa(f): PINTA[f.__name__] = f; return f
def lleno(h): return np.ones((N, N, 3)) * hx(h)
def ruido(a, k=.05, g=1): a *= 1 + k * (np.repeat(np.repeat(R.random((N // g, N // g, 1)), g, 0), g, 1) * 2 - 1); return a
def manchas(a, color, cuantas, r0, r1, fuerza=.5):
    y, x = np.mgrid[:N, :N]
    for _ in range(cuantas):
        cx, cy, r = R.random() * N, R.random() * N, R.uniform(r0, r1); dx = (x - cx + N / 2) % N - N / 2; dy = (y - cy + N / 2) % N - N / 2; w = np.arctan2(dy, dx); d = np.hypot(dx, dy) / (r * (1 + .22 * np.sin(3 * w + cx) + .15 * np.sin(5 * w + cy)))
        k = (np.floor(np.clip(1 - d, 0, 1) * 4) / 3).clip(0, 1)[..., None] * fuerza; a[:] = a * (1 - k) + hx(color) * k
    return a
def tablas(claro, ancho, largo, junta, var=.10, sucio=0):
    a = lleno(claro)
    for i in range(0, N, ancho):
        c = int(R.integers(N))
        for j in range(0, N, largo):
            t = 1 + R.uniform(-var, var); f = (np.arange(largo) + j + c) % N; a[np.ix_(range(i, min(N, i + ancho)), f)] *= t; a[i:i + ancho, (j + c) % N] = hx(junta)
            for _ in range(3): y = i + 1 + int(R.integers(max(1, ancho - 2))); a[y % N, f[int(R.integers(largo // 2)):][:int(R.integers(5, 16))]] *= .92 # la veta
        a[i] = hx(junta)
    return ruido(a, .03)
@capa
def lisos(): # cada color liso ocupa 8 x 8
    a = np.zeros((N, N, 3))
    for i, h in enumerate(LISOS[:256]): x, y = i % 16 * 8, i // 16 * 8; a[y:y + 8, x:x + 8] = hx(h)
    return a
@capa
def parquet(): return tablas('a8743f', 6, 32, '6e4722')
@capa
def parquet7a(): return manchas(tablas('8c6a44', 6, 32, '553a22', .14), '4a4a34', 7, 8, 20, .45)
@capa
def cocina(): # damero calcáreo, como los de los edificios viejos
    a = lleno('d8ccb0'); y, x = np.mgrid[:N, :N]; a[((x // 8 + y // 8) % 2) == 1] = hx('8c4a3a'); a[(x % 8 == 0) | (y % 8 == 0)] *= .84; return ruido(a, .05)
@capa
def cocina7a():
    a = lleno('b4ae98'); y, x = np.mgrid[:N, :N]; a[((x // 8 + y // 8) % 2) == 1] = hx('4e5a54'); a[(x % 8 == 0) | (y % 8 == 0)] *= .8; return manchas(ruido(a, .07), '3e4030', 8, 5, 14, .5)
@capa
def azulejo():
    a = lleno('b8ccc8'); y, x = np.mgrid[:N, :N]; a[(x % 8 == 0) | (y % 8 == 0)] = hx('86a09e'); a[(x % 8 == 1) & (y % 8 == 1)] = hx('e4f0ec'); return ruido(a, .03, 8)
@capa
def azulejo7a(): return manchas(azulejo() * np.array((.86, .9, .8)), '4c6a3a', 10, 5, 16, .6)
@capa
def granito(): # el piso del pasillo, a los lados de la alfombra
    a = lleno('8a8478'); k = R.random((N, N)); a[k > .82] = hx('b0a898'); a[k < .16] = hx('5e584e'); y, x = np.mgrid[:N, :N]; a[(x % 32 == 0) | (y % 32 == 0)] = hx('5a544a'); return a
@capa
def alfombra(): # 1,5 m de ancho = 39 px, corre a lo largo de v
    a = ruido(lleno('7c1e30'), .09); y, x = np.mgrid[:N, :N]; u = x % 39
    a[(u < 2) | (u > 36)] = hx('4e101e'); a[(u == 3) | (u == 35)] = hx('c49a4a'); a[(u == 5) | (u == 33)] = hx('a07838')
    v = y % 16; r = np.abs(u - 19) + np.abs(v - 8); a[(r == 7)] = hx('a8485a'); a[(r <= 2)] = hx('c49a4a'); a[(r == 4)] = hx('5a1422'); return a
@capa
def papel(): # la pieza de Josefa: un papel claro con florcitas
    a = ruido(lleno('b09a9c'), .02); y, x = np.mgrid[:N, :N]; a[x % 16 < 1] = hx('a08a90')
    for i in range(0, N, 16):
        for j in range(0, N, 16): k = (i // 16) % 2 * 8; [a.__setitem__(((j + dy + k) % N, (i + 8 + dx) % N), hx(c)) for dx, dy, c in ((0, 0, 'd8b060'), (1, 0, 'b85868'), (-1, 0, 'b85868'), (0, 1, 'b85868'), (0, -1, 'b85868'), (0, 3, '6a7a58'), (1, 4, '6a7a58'))]
    return zocalo(a, 'e0d4c0', '9c8c7c')
def zocalo(a, h, l): a[-4:] = hx(h); a[-5] = hx(l); return a
@capa
def pared(): return zocalo(manchas(ruido(lleno('b8a888'), .025), 'a89878', 5, 10, 24, .4), 'd8ccb4', '8a7a60')
@capa
def paredcocina():
    a = lleno('c8b890'); y, x = np.mgrid[:N, :N]; m = (y > N - 40); a[m] = hx('d8dcd0'); a[m & ((x % 6 == 0) | (y % 6 == 0))] = hx('9aa89c'); a[N - 41] = hx('4e7a72'); a[N - 40] = hx('4e7a72'); return ruido(a, .025)
@capa
def paredpasillo(): # abajo madera hasta el metro, arriba pintura crema
    a = manchas(ruido(lleno('bca986'), .03), '94845f', 6, 8, 22, .4); y, x = np.mgrid[:N, :N]; h = N - y; m = h <= 26; a[m] = hx('6e4428'); a[m & (x % 16 < 1)] = hx('432614'); a[m & (x % 16 == 1)] = hx('8a5a38'); a[(h == 26) | (h == 25)] = hx('8e5e38'); a[h == 24] = hx('3c2212'); a[h <= 3] = hx('4a2c18'); return ruido(a, .04)
@capa
def pared7a(): # humedad y baba
    a = manchas(ruido(lleno('98947a'), .04), '6a6a4c', 12, 8, 26, .55); a = manchas(a, 'b4b094', 5, 4, 10, .5)
    for _ in range(9):
        x, l = int(R.integers(N)), int(R.integers(20, 60)); a[:l, x] = a[:l, x] * .72 + hx('4e6a34') * .2
    return zocalo(a, '7c7460', '544c3c')
@capa
def puerta(): # 0,9 x 2,1 m = 23 x 55; cinco variantes una al lado de la otra
    a = lleno('5a3820')
    for i, (c, o, l) in enumerate((('8a5a34', '5a3820', 'b07c4c'), ('c4b498', '8e8068', 'e4d8c0'), ('6a4630', '3c2618', '8c6242'), ('98a49a', '66726a', 'b8c4b8'), ('4a5a54', '2c3834', '6a7c74'))):
        x0 = i * 25; a[:55, x0:x0 + 24] = hx(c)
        for y0, y1 in ((4, 24), (28, 51)): a[y0:y1, x0 + 4:x0 + 20] = hx(o); a[y0 + 1:y1 - 1, x0 + 5:x0 + 19] = hx(c) * .92; a[y1 - 1, x0 + 4:x0 + 20] = hx(l); a[y0:y1, x0 + 19] = hx(l)
        a[26:29, x0 + 20:x0 + 23] = hx('d8b45a'); a[55:60, x0:x0 + 24] = hx(o)
    return ruido(a, .05)
@capa
def noche(): # lo que se ve por las ventanas: la Ciudad apagada y el verde al sur
    a = np.zeros((N, N, 3)); y = np.arange(N)[:, None, None] / N; a += hx('10162c') * (1 - y) + hx('2c3a5c') * y
    for _ in range(60): a[int(R.integers(0, 70)), int(R.integers(N))] = hx('8a9ac0')
    x = 0
    while x < N: w, h = int(R.integers(7, 16)), int(R.integers(24, 66)); a[N - h:, x:x + w] = hx('0c1020') if R.random() < .5 else hx('121830'); x += w
    return a
@capa
def ciudad(): # la misma, con las luces prendidas: antes del apagón
    s = R.bit_generator.state; a = noche(); R.bit_generator.state = s
    for i in range(300):
        x, y = int(R.integers(N)), int(R.integers(64, N)); q = a[y, x]
        if q.sum() < 90: a[y, x] = hx(('ffd890', 'ffc060', 'c8e0ff')[i % 3])
    return a
@capa
def cosas():
    im = Image.new('RGB', (N, N), (60, 50, 44)); d = ImageDraw.Draw(im); p = [0, 0, 0]
    def lugar(n, w, h, f):
        if p[0] + w > N: p[:] = [0, p[1] + p[2], 0]
        x, y = p[0], p[1]; p[0] += w; p[2] = max(p[2], h); assert y + h <= N, n; q = Image.new('RGB', (w, h)); f(ImageDraw.Draw(q), w, h); im.paste(q, (x, y)); COSAS[n] = (x, y, w, h, 'cosas')
    c = lambda h: '#' + h
    def libros(tonos):
        def f(d, w, h):
            d.rectangle((0, 0, w, h), fill=c('2a1a10'))
            for e in range(0, h, 10):
                x = 1
                while x < w - 2:
                    b, a = int(R.integers(1, 4)), int(R.integers(6, 9)); d.rectangle((x, e + 9 - a, x + b - 1, e + 8), fill=c(tonos[int(R.integers(len(tonos)))])); x += b + (R.random() < .12) * 3
                d.line((0, e + 9, w, e + 9), fill=c('7a5232'))
        return f
    T = ('a83a34', '3a5a8a', 'c8a04a', '4a7a52', 'd8ccb0', '7a4a7a', '5a5a62', 'c86a3a')
    lugar('libros', 31, 50, libros(T)); lugar('libros2', 28, 50, libros(T))
    def foto(d, w, h): d.rectangle((0, 0, w - 1, h - 1), fill=c('8a6034')); d.rectangle((1, 1, w - 2, h - 2), fill=c('8ab0c8')); d.rectangle((1, h // 2, w - 2, h - 2), fill=c('a08a5a')); d.rectangle((w // 2 - 3, h // 2 - 2, w // 2 - 2, h - 2), fill=c('8a3a3a')); d.rectangle((w // 2 + 1, h // 2 - 3, w // 2 + 2, h - 2), fill=c('3a4a7a')); d.point([(w // 2 - 3, h // 2 - 3), (w // 2 + 1, h // 2 - 4)], fill=c('6a4028'))
    lugar('foto', 13, 11, foto); lugar('foto2', 11, 13, foto)
    def afiche(d, w, h): d.rectangle((0, 0, w, h), fill=c('d8a03a')); d.ellipse((3, 4, w - 4, w - 3), fill=c('b8402e')); d.polygon([(0, h - 6), (6, h - 14), (11, h - 8), (w, h - 13), (w, h), (0, h)], fill=c('3a2a4a')); d.line((3, h - 3, w - 4, h - 3), fill=c('f0e0b8'))
    lugar('afiche', 17, 24, afiche)
    def diploma(d, w, h): d.rectangle((0, 0, w - 1, h - 1), fill=c('4a3018')); d.rectangle((1, 1, w - 2, h - 2), fill=c('e8e0c4')); [d.line((4, y, w - 5, y), fill=c('8a8468')) for y in (4, 6, 8)]; d.rectangle((w - 6, h - 5, w - 4, h - 3), fill=c('b83a2e'))
    lugar('diploma', 19, 14, diploma)
    def cartelera(d, w, h):
        d.rectangle((0, 0, w - 1, h - 1), fill=c('5a3a20')); d.rectangle((1, 1, w - 2, h - 2), fill=c('a8804e')); 
        for x, y, a, b, k in ((3, 3, 8, 11, 'ece4cc'), (13, 4, 7, 7, 'e8d070'), (22, 3, 7, 10, 'ece4cc'), (12, 13, 9, 6, 'c8dce8')): d.rectangle((x, y, x + a, y + b), fill=c(k)); [d.line((x + 1, y + i, x + a - 1, y + i), fill=c('8a8478')) for i in range(2, b, 2)]; d.point((x + a // 2, y), fill=c('c8302a'))
    lugar('cartelera', 32, 22, cartelera)
    def salida(d, w, h): d.rectangle((0, 0, w, h), fill=c('0e6a3a')); d.fontmode = '1'; d.text((2, -2), 'SALIDA', fill=c('d8ffe0'), font=ImageFont.load_default(9))
    lugar('salida', 34, 9, salida)
    def ascensor(d, w, h): d.rectangle((0, 0, w, h), fill=c('7c8488')); [d.line((x, 0, x, h), fill=c('8e969a')) for x in range(2, w, 4)]; d.line((w // 2, 0, w // 2, h), fill=c('23282a')); d.line((w // 2 - 1, 0, w // 2 - 1, h), fill=c('a4acb0')); d.rectangle((0, 0, w - 1, 1), fill=c('4a5054')); d.rectangle((0, h - 9, w, h - 8), fill=c('5e6669'))
    lugar('ascensor', 28, 55, ascensor)
    def numero(t):
        def f(d, w, h): d.rectangle((0, 0, w, h), fill=c('c8a04a')); d.fontmode = '1'; d.text((1, -2), t, fill=c('2a1a10'), font=ImageFont.load_default(9))
        return f
    lugar('7a', 14, 9, numero('7A')); lugar('7b', 14, 9, numero('7B'))
    def tele(d, w, h):
        d.rectangle((0, 0, w, h), fill=c('6a8ac0')); [d.line((0, y, w, y), fill=c('8aaad8')) for y in range(0, h, 2)]; d.rectangle((4, 4, 9, h), fill=c('d0b090')); d.rectangle((13, 5, 18, h), fill=c('c86a5a'))
    lugar('tele', 21, 15, tele)
    def reja(d, w, h): d.rectangle((0, 0, w, h), fill=c('d8dcd8')); [d.line((2, y, w - 3, y), fill=c('9aa29e')) for y in range(3, h, 3)]
    lugar('reja', 18, 14, reja)
    def sangre(d, w, h): d.rectangle((0, 0, w, h), fill=c('98947a')); d.polygon([(2, h), (6, 5), (9, 2), (11, 9), (15, 3), (17, 12), (19, h)], fill=c('4c8a3a'))
    lugar('mano', 20, 18, sangre)
    return np.array(im).astype(float)
def lisos2():
    a = np.zeros((N, N, 3))
    for i, h in enumerate(LISOS[256:]): x, y = i % 16 * 8, i // 16 * 8; a[y:y + 8, x:x + 8] = hx(h)
    return a
# ---------- lo del piso 6 y la escalera ----------
def pared6b(): return zocalo(manchas(ruido(lleno('9ca89c'), .025), '8a968a', 5, 10, 24, .4), 'ccc8b4', '6e7a70')
def papel6a(): # el de doña Nélida: rayas crema y rosa viejo con ramitos
    a = ruido(lleno('b8a684'), .025); y, x = np.mgrid[:N, :N]; a[(x // 8) % 2 == 0] *= np.array((.93, .87, .88)); a[x % 16 == 0] = hx('96765e')
    for i in range(0, N, 16):
        for j in range(0, N, 32): k = (i // 16) % 2 * 16; [a.__setitem__(((j + dy + k) % N, (i + 12 + dx) % N), hx(c)) for dx, dy, c in ((0, 0, 'a04a50'), (1, 0, 'a04a50'), (0, 1, '8a3a44'), (-1, 1, 'b8686a'), (2, 2, '5e6e48'), (-1, 3, '5e6e48'), (0, 4, '5e6e48'))]
    return zocalo(manchas(a, '8e7a58', 5, 8, 20, .35), '6e4a30', '4a2e1c')
def parquet6a(): return tablas('7e4e2c', 6, 24, '4c2c18', .09)
def hormigon(): return manchas(ruido(lleno('7e7c76'), .05), '605e58', 9, 6, 22, .45) # la escalera
def paredescalera(): # abajo esmalte verde, arriba cal
    a = manchas(ruido(lleno('a8a496'), .03), '86826f', 8, 8, 22, .45); y, x = np.mgrid[:N, :N]; h = N - y; a[h <= 34] = a[h <= 34] * .25 + hx('4e6a5c') * .75; a[(h == 35)] = hx('3a4e44'); return a
def cosas6():
    im = Image.new('RGB', (N, N), (60, 50, 44)); p = [0, 0, 0]; c = lambda h: '#' + h
    def lugar(n, w, h, f):
        if p[0] + w > N: p[:] = [0, p[1] + p[2], 0]
        x, y = p[0], p[1]; p[0] += w; p[2] = max(p[2], h); assert y + h <= N and x + w <= N, n; q = Image.new('RGB', (w, h)); d = ImageDraw.Draw(q); d.fontmode = '1'; f(d, w, h); im.paste(q, (x, y)); COSAS[n] = (x, y, w, h, 'cosas6')
    def pizarra(d, w, h):
        d.rectangle((0, 0, w - 1, h - 1), fill=c('5a5e66')); d.rectangle((1, 1, w - 2, h - 2), fill=c('dcdcd0')); t = c('26305e'); r = c('b83434')
        for x, y, a in ((24, 3, 16), (12, 7, 9), (46, 6, 18), (27, 11, 17), (31, 22, 20), (25, 26, 22), (47, 24, 12), (4, 28, 24)): d.line((x, y, x + a, y), fill=t); [d.point((x + i, y + 1), fill=t) for i in range(0, a, 3)]
        [d.line((x, y + 1, x + a, y), fill=r) for x, y, a in ((23, 3, 18), (27, 11, 18), (25, 26, 20), (46, 25, 13))]
        for x in (7, 66): d.polygon([(x - 4, 16), (x, 11), (x + 4, 16), (x, 21)], outline=t); d.line((x - 2, 16, x + 2, 16), fill=t)
        d.line([(13, 20), (17, 13), (21, 20)], fill=t); d.rectangle((58, 12, 61, 20), outline=t); d.ellipse((25, 13, 54, 20), outline=r); [d.line((x, 15, x + 7, 15), fill=t) or d.line((x, 18, x + 7, 18), fill=t) or d.line((x + 7, 15, x, 18), fill=t) for x in (28, 43)]; d.line((38, 16, 40, 16), fill=t); d.line((38, 18, 40, 18), fill=t)
    lugar('pizarra', 73, 32, pizarra)
    def mapa(d, w, h):
        d.rectangle((0, 0, w, h), fill=c('d8cca4')); d.polygon([(0, 0), (11, 0), (8, 9), (12, 18), (7, h), (0, h)], fill=c('b09468')); d.line([(17, 0), (19, 8), (17, 17), (21, h)], fill=c('5a86a8')); d.line([(12, 6), (w, 5)], fill=c('a08a6a')); d.line([(18, 0), (20, 14), (24, h)], fill=c('a08a6a'))
        [d.point((x, y), fill=c(k)) for x, y, k in ((20, 5, 'c8302a'), (23, 7, '2a58b0'), (15, 12, 'c8302a'), (26, 11, 'c8a02a'), (18, 20, 'c8302a'), (29, 19, '2a58b0'), (13, 22, 'c8302a'), (24, 3, 'c8302a'))]; d.ellipse((9, 12, 22, 24), outline=c('c8241e')); d.ellipse((10, 13, 21, 23), outline=c('c8241e'))
    lugar('mapa', 36, 27, mapa)
    def hueco(d, w, h): # las puertas abiertas a la fuerza, y el hueco
        d.rectangle((0, 0, w, h), fill=c('07080a')); [d.rectangle((x, 0, x + 5, h), fill=c('7c8488')) for x in (0, w - 6)]; d.line((5, 0, 7, 26), fill=c('a4acb0')); d.line((w - 7, 14, w - 9, 40), fill=c('a4acb0')); d.line((12, 0, 12, h), fill=c('2a2e32')); d.line((16, 0, 16, h), fill=c('2a2e32')); d.rectangle((0, h - 2, w, h), fill=c('4a5054'))
    lugar('hueco', 26, 54, hueco)
    def corcho(d, w, h):
        d.rectangle((0, 0, w - 1, h - 1), fill=c('5a3a20')); d.rectangle((1, 1, w - 2, h - 2), fill=c('a8804e'))
        for x, y, a, b, k in ((2, 2, 8, 6, '14142c'), (12, 2, 6, 7, '1c1430'), (2, 10, 7, 8, '101830')): d.rectangle((x, y, x + a, y + b), fill=c(k)); d.ellipse((x + 2, y + 2, x + a - 2, y + b - 2), outline=c('b898d8')); d.point((x + a // 2, y + b // 2), fill=c('fff0c0'))
        d.rectangle((20, 2, 28, 14), fill=c('3a7a9a')); d.polygon([(20, 14), (23, 7), (25, 10), (27, 6), (28, 14)], fill=c('e8ecec')); d.rectangle((12, 12, 17, 17), fill=c('f0dc5a')); d.line((13, 14, 16, 14), fill=c('6a5a2a')); d.rectangle((20, 16, 27, 20), fill=c('ece4cc'))
    lugar('corcho', 31, 23, corcho)
    def compu(d, w, h): d.rectangle((0, 0, w, h), fill=c('12203a')); d.rectangle((3, 3, w - 4, 7), fill=c('6a9ad8')); d.line((4, 9, w - 5, 9), fill=c('3a5a8a'))
    lugar('compu', 14, 12, compu)
    def estampas(d, w, h): # la Virgen en el medio y los santos alrededor
        d.rectangle((0, 0, w, h), fill=c('4a2c1a')); [d.rectangle((x, y, x + 5, y + 7), fill=c(k)) or d.line((x + 2, y + 3, x + 2, y + 6), fill=c(m)) or d.point((x + 2, y + 2), fill=c('e8c8a0')) for x, y, k, m in ((1, 9, 'd8c890', '5a3a20'), (1, 1, 'c8d8c0', '6a2a2a'), (17, 1, 'e0c8a8', '3a5a3a'), (17, 9, 'c8c8d8', '6a4a2a'))]; d.rectangle((8, 1, 15, 17), fill=c('e8d8a0')); d.polygon([(9, 16), (12, 4), (14, 16)], fill=c('4a78b8')); d.point((12, 4), fill=c('f0d0b0')); d.rectangle((11, 7, 12, 14), fill=c('f0f0e8'))
    lugar('estampas', 24, 19, estampas)
    def retrato(a, b): return lambda d, w, h: (d.rectangle((0, 0, w - 1, h - 1), fill=c('6a4424')), d.rectangle((1, 1, w - 2, h - 2), fill=c('b8a888')), d.rectangle((w // 2 - 3, h // 2, w // 2 - 1, h - 2), fill=c(a)), d.rectangle((w // 2 + 1, h // 2, w // 2 + 3, h - 2), fill=c(b)), d.point([(w // 2 - 2, h // 2 - 1), (w // 2 + 2, h // 2 - 1)], fill=c('d8b090')))
    lugar('casamiento', 15, 18, retrato('24242a', 'f0ece0')); lugar('nietos', 13, 11, retrato('b84a4a', '4a6ab8')); lugar('marido', 11, 13, retrato('4a4a42', '4a4a42'))
    def cruz(d, w, h): d.rectangle((0, 0, w - 1, h - 1), fill=c('9aa8a4')); d.rectangle((1, 1, w - 2, h - 2), fill=c('e8ece8')); d.line((w // 2, 1, w // 2, h - 2), fill=c('9aa8a4')); d.rectangle((w // 2 - 1, 5, w // 2 + 1, 13), fill=c('c02a24')); d.rectangle((w // 2 - 4, 8, w // 2 + 4, 10), fill=c('c02a24'))
    lugar('cruz', 23, 19, cruz)
    def manop(d, w, h): d.rectangle((0, 0, w, h), fill=c('bca986')); [d.line((x, 3 + abs(x - 6) // 2, x + 1, 9), fill=c('4c9a42'), width=1) for x in (2, 4, 6, 8, 10)]; d.rectangle((3, 8, 9, 11), fill=c('4c9a42')); [d.line((x, 10, x - 1 + x // 3, h - (x * 7) % 5), fill=c('4c8a3a')) for x in (3, 4, 6, 7, 9)]
    lugar('manop', 14, 13, manop)
    F = lambda t: ImageFont.load_default(t)
    for t in ('6A', '6B', '5A', '5B'): lugar(t.lower(), 14, 9, lambda d, w, h: (d.rectangle((0, 0, w, h), fill=c('c8a04a')), d.text((1, -2), t, fill=c('2a1a10'), font=F(9))))
    for t in '7654321': lugar('n' + t, 11, 15, lambda d, w, h: (d.rectangle((0, 0, w, h), fill=c('a8a496')), d.text((2, -2), t, fill=c('7a1e1a'), font=F(15))))
    lugar('npb', 18, 15, lambda d, w, h: (d.rectangle((0, 0, w, h), fill=c('a8a496')), d.text((1, 0), 'PB', fill=c('7a1e1a'), font=F(11))))
    return np.array(im).astype(float)
# el piso 5
@capa
def pared5a(): return zocalo(manchas(ruido(lleno('b4a07c'), .025), 'a08c68', 5, 10, 24, .4), 'd8ccb4', '7e6a4a')
@capa
def papel5a(): # la pieza de Espe: celeste, con lunas y globitos
    a = ruido(lleno('8ea6b0'), .02)
    for x, y, k in ((10, 14, 'd8cc90'), (42, 30, 'c88a80'), (74, 12, 'a8bc88'), (106, 34, 'd8cc90'), (26, 52, 'a8bc88'), (58, 62, 'd8cc90'), (90, 54, 'c88a80'), (12, 88, 'c88a80'), (44, 98, 'd8cc90'), (76, 86, 'a8bc88'), (108, 100, 'c88a80')): a[y:y + 3, x:x + 4] = hx(k); a[y - 1:y + 4, x + 1:x + 3] = hx(k)
    return zocalo(a, 'dcd8cc', '66787e')
@capa
def cosas5():
    im = Image.new('RGB', (N, N), (60, 50, 44)); p = [0, 0, 0]; c = lambda h: '#' + h
    def lugar(n, w, h, f):
        if p[0] + w > N: p[:] = [0, p[1] + p[2], 0]
        x, y = p[0], p[1]; p[0] += w; p[2] = max(p[2], h); assert y + h <= N and x + w <= N, n; q = Image.new('RGB', (w, h)); d = ImageDraw.Draw(q); d.fontmode = '1'; f(d, w, h); im.paste(q, (x, y)); COSAS[n] = (x, y, w, h, 'cosas5')
    def dibujo(sol, k): # una hoja con lo que dibujó Espe
        def f(d, w, h):
            d.rectangle((0, 0, w, h), fill=c('ece8da')); d.line((0, h - 3, w, h - 3), fill=c('5a9a4a')); d.ellipse((w - 7, 1, w - 3, 5), fill=c(sol)); [d.line((w - 5 + a, 7, w - 5 + a, 8), fill=c(sol)) for a in (-2, 0, 2)]
            if k == 'casa': d.rectangle((2, h - 10, 9, h - 3), fill=c('c85a4a')); d.polygon([(1, h - 10), (6, h - 15), (10, h - 10)], fill=c('7a4a2a')); d.rectangle((5, h - 7, 6, h - 3), fill=c('4a6ab0'))
            else: [(d.line((x, h - a, x, h - 4), fill=c(t)), d.point((x, h - a - 1), fill=c('c89070')), d.point((x + 1, h - a + 2), fill=c(t))) for x, a, t in ((3, 10, '3a5a9a'), (6, 9, 'b04a6a'), (9, 7, '5a7a3a'), (12, 6, 'c88a2a'))]
        return f
    lugar('dibujo1', 17, 18, dibujo('4aa83a', 'gente')); lugar('dibujo2', 17, 18, dibujo('e0b83a', 'casa')); lugar('dibujo3', 17, 18, dibujo('4aa83a', 'casa'))
    def rejilla(d, w, h): d.rectangle((0, 0, w, h), fill=c('d4d4ce')); d.rectangle((2, 2, w - 3, h - 3), fill=c('16181a')); [d.line((2, y, w - 3, y), fill=c('b4b6b2')) for y in range(3, h - 2, 2)]
    lugar('rejilla', 21, 15, rejilla)
    def ducto(d, w, h): d.rectangle((0, 0, w, h), fill=c('8c8c84')); d.rectangle((2, 2, w - 3, h - 3), fill=c('050607')); d.line((2, 2, w - 3, 2), fill=c('2a2c2c'))
    lugar('ducto', 21, 15, ducto)
    def entreabierto(d, w, h): d.rectangle((0, 0, w, h), fill=c('6e7a7c')); d.rectangle((9, 0, 16, h), fill=c('050706')); [d.line((x, 0, x, h), fill=c('a4b0b2')) for x in (8, 17)]; d.line((3, 0, 3, h), fill=c('5a6466')); d.line((22, 0, 22, h), fill=c('5a6466')); [d.point((x, y), fill=c('3f8a3c')) for x, y in ((8, 40), (9, 42), (8, 46), (10, 50), (17, 48), (16, 51), (8, 52), (15, 53))]
    lugar('entreabierto', 26, 54, entreabierto)
    def estrellas(d, w, h):
        d.rectangle((0, 0, w, h), fill=c('8ea6b0')); [(d.point((x, y), fill=c('e8ffb8')), d.line((x - 1, y, x + 1, y), fill=c('c8f088')), d.line((x, y - 1, x, y + 1), fill=c('c8f088'))) for x, y in ((4, 4), (13, 8), (22, 3), (31, 9), (9, 14), (19, 16), (28, 18), (37, 5))]
    lugar('estrellas', 42, 22, estrellas)
    def flores(d, w, h): d.rectangle((0, 0, w, h), fill=c('d8a0a8')); [d.rectangle((x, y, x + 2, y + 2), fill=c('f0e4d8')) for x in range(1, w, 6) for y in range(1 + x % 4, h, 6)]
    lugar('sabana', 26, 26, flores)
    def celu(d, w, h): d.rectangle((0, 0, w, h), fill=c('d8e4f0')); d.rectangle((1, 2, w - 2, 5), fill=c('7aa0c8'))
    lugar('celu', 7, 12, celu)
    return np.array(im).astype(float)
# ---------- la planta baja y el 1º ----------
def marmol(): # damas de 60 cm, crema y bordó, con vetas
    y, x = np.mgrid[:N, :N]; a = np.where((((x // 16) + (y // 16)) % 2)[..., None] == 0, hx('c4b69c'), hx('6a3a3a')).astype(float); w = np.abs(np.sin((x * 1.0 + 5 * np.sin(y * math.tau / 64) * 1.4) * math.tau / 64 + y * math.tau / 32)); a[w < .07] *= 1.12; a[(x % 16 == 0) | (y % 16 == 0)] *= .8; return manchas(ruido(a, .03), '4a3e38', 6, 6, 18, .3)
def paredhall(): # placas de mármol hasta el metro treinta, una guarda dorada y arriba crema
    a = manchas(ruido(lleno('c8b890'), .025), 'a8946c', 6, 10, 24, .4); y, x = np.mgrid[:N, :N]; h = N - y; w = np.abs(np.sin(x * math.tau / 128 * 3 + 1.6 * np.sin(y * math.tau / 40) + y * math.tau / 24)); b = np.where((w < .1)[..., None], hx('a89880'), hx('8e7c68')) * (1 + .05 * ((x // 32 % 2) * 2 - 1))[..., None]
    a[h <= 34] = b[h <= 34]; a[(h <= 34) & (x % 32 == 0)] = hx('5e5044'); a[(h == 35) | (h == 36)] = hx('b8903c'); a[h == 34] = hx('5e5044'); a[h <= 4] = hx('4a2a2a'); return a
def paredtaller(): # pintura de taller, la mitad de abajo gris azulada
    a = manchas(ruido(lleno('9ea29c'), .03), '848a84', 9, 6, 20, .45); y, x = np.mgrid[:N, :N]; h = N - y; a[h <= 31] = a[h <= 31] * .3 + hx('66707a') * .7; a[h == 32] = hx('505a62'); return a
def pisotaller(): return manchas(manchas(ruido(lleno('74726c'), .05), '3a3430', 9, 5, 16, .55), '8a867c', 6, 8, 20, .3)
def calle(): # la San Martín de noche, vista desde adentro: la vereda, los árboles y enfrente todo cerrado
    a = lleno('0e1626'); a[60:] = hx('121620'); a[88:92] = hx('2a2c34'); a[92:] = hx('1a1c24')
    for i in range(0, N, 32): a[20:86, i + 2:i + 29] = hx('1a2030'); a[24:44, i + 5:i + 12] = hx('0a0e18'); a[24:44, i + 18:i + 25] = hx('0a0e18'); a[56:86, i + 5:i + 26:2] = hx('262a34'); a[54:56, i + 3:i + 28] = hx('303644')
    for i in (14, 78): a[30:96, i:i + 4] = hx('0a0a0e'); a[8:34, i - 10:i + 14] = np.where(R.random((26, 24, 1)) < .7, hx('0c1410'), a[8:34, i - 10:i + 14])
    a[78:88, 40:66] = hx('0c0c12'); a[72:78, 45:60] = hx('10141e'); a[0:14] = a[0:14] * .6 + hx('1c4a34') * .4; return a
LETRITA = {'A': '010101111101101', 'E': '111100110100111', 'G': '011100101101011', 'I': '111010010010111', 'L': '100100100100111', 'M': '101111111101101', 'N': '110101101101101', 'R': '110101110101101', 'S': '011100010001110', 'T': '111010010010010', 'V': '101101101101010', 'C': '011100100100011', 'O': '010101101101010', 'P': '110101110100100', 'B': '110101110101110', 'U': '101101101101011', 'Z': '111001010100111'}
def escribe(d, x, y, s, k):
    for ch in s: [d.point((x + i % 3, y + i // 3), fill=k) for i, b in enumerate(LETRITA.get(ch, '0' * 15)) if b == '1']; x += 4
MALVINAS = ['.............#..###.....##..........', '.......#...##...#..#....######......', '.......##....###...##..############.', '.........##..########.#######.#####.', '.........###########..###########.##', '..........#######.....#############.', '...........#####.......#############', '.......###.####......##############.', '...#.....#######....############....', '#.###....#######...############.....', '..###...#######....######...#.......', '...###########....#########.........', '...########......#####.####.#.......', '....#######.....######..............', '.....#####......#######.............', '.......#........####..#.............', '..................##................', '...............#....................']
def cosas0():
    im = Image.new('RGB', (N, N), (60, 50, 44)); p = [0, 0, 0]; c = lambda h: '#' + h
    def lugar(n, w, h, f):
        if p[0] + w > N: p[:] = [0, p[1] + p[2], 0]
        x, y = p[0], p[1]; p[0] += w; p[2] = max(p[2], h); assert y + h <= N and x + w <= N, n; q = Image.new('RGB', (w, h)); d = ImageDraw.Draw(q); d.fontmode = '1'; f(d, w, h); im.paste(q, (x, y)); COSAS[n] = (x, y, w, h, 'cosas0')
    def malvinas(d, w, h): # el mapa dibujado a mano sobre la bandera
        d.rectangle((0, 0, w, h), fill=c('e4dccc')); d.rectangle((1, 1, w - 2, h - 2), fill=c('f2f2ec')); d.rectangle((1, 1, w - 2, 8), fill=c('74acdc')); d.rectangle((1, h - 9, w - 2, h - 2), fill=c('74acdc')); escribe(d, (w - 31) // 2, 2, 'MALVINAS', c('fafafa')); escribe(d, (w - 39) // 2, h - 8, 'ARGENTINAS', c('fafafa'))
        [d.point((4 + x, 10 + y), fill=c('221e24')) for y, f in enumerate(MALVINAS) for x, q in enumerate(f) if q == '#']; d.rectangle((20, 17, 23, 20), fill=c('f0b838')); d.rectangle((21, 18, 22, 19), fill=c('fcd860')); [d.rectangle((x, y, x + 1, y + 1), fill=c('d8d09c')) for x in (0, w - 2) for y in (0, h - 2)]
    lugar('malvinas', 44, 38, malvinas)
    def buzones(d, w, h): d.rectangle((0, 0, w, h), fill=c('6a5226')); [(d.rectangle((x, y, x + 6, y + 6), fill=c('b08c42')), d.line((x, y, x + 6, y), fill=c('d0ac5c')), d.line((x + 2, y + 2, x + 4, y + 2), fill=c('2a1e10')), d.point((x + 5, y + 5), fill=c('3a2c14'))) for x in range(2, w - 6, 8) for y in range(2, h - 6, 8)]; [d.rectangle((x, y, x + 3, y + 1), fill=c('ece4cc')) for x, y in ((11, 11), (27, 3), (35, 19))]
    lugar('buzones', 43, 26, buzones)
    def tablero(d, w, h): # las herramientas colgadas; de la llave inglesa queda la silueta
        d.rectangle((0, 0, w, h), fill=c('a8824e')); [d.point((x, y), fill=c('7a5a34')) for x in range(2, w, 4) for y in range(2, h, 4)]; d.line((4, 4, 4, 14), fill=c('6a4428')); d.rectangle((2, 3, 7, 5), fill=c('5a626a')); [(d.line((x, 4, x, 9), fill=c(k)), d.line((x, 10, x, 14), fill=c('9aa2a8'))) for x, k in ((11, 'c8402e'), (14, 'd8a83a'), (17, '3a6ab0'))]
        d.line((25, 6, 25, 20), fill=c('ece4cc')); d.line((28, 6, 28, 20), fill=c('ece4cc')); d.rectangle((23, 2, 30, 6), outline=c('ece4cc')); d.line((25, 20, 28, 20), fill=c('ece4cc')); d.line((36, 4, 43, 4), fill=c('9aa2a8')); d.polygon([(36, 5), (47, 5), (47, 9)], fill=c('8a9298')); d.rectangle((33, 3, 36, 8), fill=c('6a4428')); d.arc((35, 12, 46, 22), 0, 360, fill=c('2a2a2c')); d.arc((37, 14, 44, 20), 0, 360, fill=c('2a2a2c'))
    lugar('tablero', 50, 24, tablero)
    def llavero(d, w, h): d.rectangle((0, 0, w, h), fill=c('6a4428')); d.rectangle((1, 1, w - 2, h - 2), fill=c('c8a868')); [(d.point((x, y), fill=c('3a2a1a')), d.line((x, y + 1, x, y + 3), fill=c(('d8b040', 'a8a8a8')[(x + y) % 2]))) for x in range(3, w - 2, 3) for y in range(2, h - 4, 5)]
    lugar('llavero', 18, 20, llavero)
    def almanaque(d, w, h): d.rectangle((0, 0, w, h), fill=c('ece8dc')); d.rectangle((0, 0, w, 8), fill=c('b83a2e')); [d.point((x, y), fill=c('5a5650')) for x in range(2, w - 1, 2) for y in range(11, h - 1, 2)]
    lugar('almanaque', 13, 19, almanaque)
    def radio(d, w, h): d.rectangle((0, 0, w, h), fill=c('2c2c30')); d.rectangle((1, 1, 5, h - 2), fill=c('4a4a4e')); [d.line((1, y, 5, y), fill=c('1c1c20')) for y in (2, 4, 6)]; d.rectangle((7, 2, w - 2, 4), fill=c('ff9a3a')); d.point((w - 3, 6), fill=c('ff3a2a'))
    lugar('radio', 14, 8, radio)
    def cartel(s, fondo, tinta):
        def f(d, w, h): d.rectangle((0, 0, w, h), fill=c(fondo)); escribe(d, 2, 2, s, c(tinta))
        return f
    lugar('servicio', 34, 9, cartel('SERVICIO', '2a2e36', 'd8d4c4')); lugar('prohibido', 18, 9, cartel('NO', 'e8e0d0', 'b8302a'))
    def numero(t):
        def f(d, w, h): d.rectangle((0, 0, w, h), fill=c('c8a04a')); d.text((1, -2), t, fill=c('2a1a10'), font=ImageFont.load_default(9))
        return f
    lugar('1a', 14, 9, numero('1A')); lugar('1b', 14, 9, numero('1B'))
    def cuaderno(d, w, h): d.rectangle((0, 0, w, h), fill=c('ece4cc')); d.line((w // 2, 0, w // 2, h), fill=c('a89878')); [d.line((x, y, x + 3, y), fill=c('5a6a9a')) for x in (1, 7) for y in range(2, h - 1, 2)]
    lugar('cuaderno', 12, 8, cuaderno)
    def cajonera(d, w, h): d.rectangle((0, 0, w, h), fill=c('3a5a48')); [(d.rectangle((1, y, w - 2, y + 5), fill=c('4e7a62')), d.line((w // 2 - 2, y + 2, w // 2 + 2, y + 2), fill=c('d0d0c0'))) for y in range(1, h - 5, 7)]
    lugar('cajonera', 14, 22, cajonera)
    def latas(d, w, h):
        d.rectangle((0, 0, w, h), fill=c('2e3236')); [d.rectangle((0, y, w, y + 1), fill=c('7a828a')) for y in (0, 14, 28, 42)]
        for y, L in ((13, ('b84a3a', 'd8d0c0', '3a6ab0', 'a8743f')), (27, ('8a8a90', 'd8a83a', '5a5a62', 'b84a3a')), (41, ('a87c4c', 'a87c4c', '4a7a52'))): [(d.rectangle((2 + i * 7, y - 7 + i % 2, 6 + i * 7, y), fill=c(k)), d.line((2 + i * 7, y - 7 + i % 2, 6 + i * 7, y - 7 + i % 2), fill=c('d0d0d0'))) for i, k in enumerate(L)]
    lugar('latas', 30, 44, latas)
    def carne(d, w, h): d.rectangle((0, 0, w, h), fill=c('4a1c2c')); [d.ellipse((x - r, y - r, x + r, y + r), fill=c(k)) for x, y, r, k in ((6, 8, 4, '6a2a3a'), (18, 5, 3, '742f42'), (15, 17, 5, '6a2a3a'), (4, 20, 3, '742f42'))]; [d.point((x, y), fill=c('8a4454')) for x, y in ((6, 6), (18, 4), (15, 14), (4, 19), (11, 11))]
    lugar('carne', 24, 24, carne)
    return np.array(im).astype(float)
def guarda():
    q = [np.clip(f(), 0, 255).astype('u1') for f in PINTA.values()]; Image.fromarray(np.concatenate(q)).save(f'{RAIZ}/arte/capas.png'); print(len(q), 'capas', len(LISOS), 'colores lisos')
_cosas = cosas(); PINTA['cosas'] = lambda: _cosas
_cosas6 = cosas6(); PINTA['cosas6'] = lambda: _cosas6
_cosas5 = cosas5(); PINTA['cosas5'] = lambda: _cosas5
for f in (lisos2, pared6b, papel6a, parquet6a, hormigon, paredescalera): PINTA[f.__name__] = f
_cosas0 = cosas0(); PINTA['cosas0'] = lambda: _cosas0
for f in (marmol, paredhall, paredtaller, pisotaller, calle): PINTA[f.__name__] = f
CAPAS = list(PINTA)
if __name__ == '__main__': guarda()
