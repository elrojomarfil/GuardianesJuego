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
    for i, h in enumerate(LISOS): x, y = i % 16 * 8, i // 16 * 8; a[y:y + 8, x:x + 8] = hx(h)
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
        x, y = p[0], p[1]; p[0] += w; p[2] = max(p[2], h); assert y + h <= N, n; q = Image.new('RGB', (w, h)); f(ImageDraw.Draw(q), w, h); im.paste(q, (x, y)); COSAS[n] = (x, y, w, h)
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
def guarda():
    q = [np.clip(f(), 0, 255).astype('u1') for f in PINTA.values()]; Image.fromarray(np.concatenate(q)).save(f'{RAIZ}/arte/capas.png'); print(len(q), 'capas', len(LISOS), 'colores lisos')
_cosas = cosas(); PINTA['cosas'] = lambda: _cosas
CAPAS = list(PINTA)
if __name__ == '__main__': guarda()
