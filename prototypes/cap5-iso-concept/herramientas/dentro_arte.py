# PROTOTYPE - NOT FOR PRODUCTION
"""Las texturas del hospital por dentro, con los colores del que ya está publicado (src/godot-piso7/herramientas/modelar_cap5.py): 128 x 128 píxeles, a 26 por metro, apiladas en arte/hosp-capas.png.
Van como son de día: la oscuridad la pone la luz del juego.    Lo usa herramientas/hospital.py"""
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFont
AQUI = os.path.dirname(os.path.abspath(__file__)); RAIZ = os.path.join(AQUI, '..')
N = 128; R = np.random.default_rng(247); PINTA = {}; LISOS = []; COSAS = {}
hx = lambda h: np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], float) if isinstance(h, str) else np.array(h, float)
def capa(f): PINTA[f.__name__] = f; return f
def lleno(h): return np.ones((N, N, 3)) * hx(h)
def ruido(a, k=.05, g=1): a *= 1 + k * (np.repeat(np.repeat(R.random((N // g, N // g, 1)), g, 0), g, 1) * 2 - 1); return a
def manchas(a, color, cuantas, r0, r1, fuerza=.5):
    y, x = np.mgrid[:N, :N]
    for _ in range(cuantas):
        cx, cy, r = R.random() * N, R.random() * N, R.uniform(r0, r1); dx = (x - cx + N / 2) % N - N / 2; dy = (y - cy + N / 2) % N - N / 2; w = np.arctan2(dy, dx); d = np.hypot(dx, dy) / (r * (1 + .22 * np.sin(3 * w + cx) + .15 * np.sin(5 * w + cy)))
        k = (np.floor(np.clip(1 - d, 0, 1) * 4) / 3).clip(0, 1)[..., None] * fuerza; a[:] = a * (1 - k) + hx(color) * k
    return a
def chorrea(a, n, k, hasta, desde=0):
    for _ in range(n): x, l, w = int(R.integers(N)), int(R.integers(hasta // 4, hasta)), int(R.integers(1, 4)); a[desde:desde + l, x:x + w] *= k
    return a
@capa
def lisos(): # cada color liso ocupa 8 x 8
    a = np.zeros((N, N, 3))
    for i, h in enumerate(LISOS): x, y = i % 16 * 8, i // 16 * 8; a[y:y + 8, x:x + 8] = hx(h)
    return a
def damero(a, b, lado=12.8, suc='787054', cuantas=9):
    m = np.zeros((N, N, 3)); y, x = np.mgrid[:N, :N]; i, j = (x // lado).astype(int), (y // lado).astype(int); t = R.uniform(.92, 1.04, (10, 10)); k = (i + j) % 2; m[k == 0] = hx(a); m[k == 1] = hx(b); m *= t[j % 10, i % 10][..., None]; m[((x % lado) < 1) | ((y % lado) < 1)] *= .8; return manchas(ruido(m, .04), suc, cuantas, 5, 18, .32)
@capa
def baldosa(): return damero((170, 168, 154), (138, 142, 134))
@capa
def baldosamorgue(): return damero((150, 160, 160), (128, 140, 142), suc='4a2a28', cuantas=5)
@capa
def cementopiso():
    a = manchas(ruido(lleno((112, 112, 106)), .07), '4e5250', 14, 8, 26, .5); a = manchas(a, '8a8a82', 6, 5, 14, .4); a[::64] *= .72; a[:, ::64] *= .72; return a
def zocalo(a, h=(70, 74, 74)): a[-5:] = hx(h); a[-6] *= .7; return a
def media(alta, azu, corte=36, lado=6):
    """El muro del hospital: crema arriba y azulejo celeste hasta la mitad."""
    a = ruido(lleno(alta), .035); a = manchas(a, '9a9478', 5, 8, 22, .4); y, x = np.mgrid[:N, :N]; h = N - 1 - y; m = h < corte; t = R.uniform(.88, 1.08, (N, N)); a[m] = hx(azu) * t[y // lado, x // lado][m][..., None]; a[m & (h % lado == 0)] *= .74; a[m & (x % lado == 0)] *= .74; a[m & (h % lado == lado - 1)] *= 1.14
    for _ in range(7): i, j = int(R.integers(N // lado)) * lado, int(R.integers(1, corte // lado)); a[N - 1 - j * lado - lado + 2:N - j * lado, i + 1:i + lado] = hx((150, 144, 128)) # los que se cayeron
    a[N - corte - 2:N - corte] = hx((90, 104, 104)); return zocalo(chorrea(a, 9, .86, 60, 58))
@capa
def muro(): return media((196, 194, 176), (112, 150, 150))
@capa
def murosub():
    a = manchas(ruido(lleno((122, 122, 114)), .06), '6a6c66', 9, 8, 26, .5); a[N - 27:N - 5] = hx((84, 96, 92)) * R.uniform(.92, 1.06, (22, N, 1)); a[N - 28] = hx((112, 126, 120))
    for _ in range(16): x, y = int(R.integers(N)), int(R.integers(N - 26, N - 7)); a[y:y + int(R.integers(1, 4)), x:x + int(R.integers(3, 12))] = hx((122, 122, 114))
    a[:, ::64] *= .7; return zocalo(chorrea(a, 14, .78, 70, 60), (56, 58, 56))
@capa
def muromorgue():
    a = np.zeros((N, N, 3)); y, x = np.mgrid[:N, :N]; t = R.uniform(.86, 1.06, (N, N)); a[:] = hx((150, 160, 158)); a *= t[y // 8, x // 8][..., None]; a[(x % 8 == 0) | (y % 8 == 0)] *= .72; a[(y % 8 == 1)] *= 1.1
    for _ in range(9): i, j = int(R.integers(16)) * 8, int(R.integers(16)) * 8; a[j + 1:j + 8, i + 1:i + 8] *= .5
    return zocalo(chorrea(a, 16, .74, 60, 60), (58, 62, 62))
@capa
def puerta(): # 0,9 x 2,1 m = 23 x 55; cinco variantes: común, farmacia, chapa del subsuelo, morgue, salida
    a = lleno((70, 78, 76))
    for i, k in enumerate(((126, 142, 136), (112, 136, 156), (124, 118, 104), (136, 146, 146), (120, 134, 112))):
        x0 = i * 25; q = np.array(k, float); a[:55, x0:x0 + 24] = q; a[0, x0:x0 + 24] *= 1.2; a[:55, x0] *= .7; a[:55, x0 + 23] *= .7; a[8:23, x0 + 7:x0 + 17] = hx('222a30'); a[9:20, x0 + 8:x0 + 11] = hx('48565c'); a[7, x0 + 6:x0 + 18] = q * .7; a[46:54, x0 + 2:x0 + 22] = hx((150, 152, 148)); a[28:33, x0 + 19:x0 + 21] = hx('d0d0c4'); a[55:60, x0:x0 + 24] = q * .6
        if i == 2: a[30:46:3, x0 + 4:x0 + 18] = q * .7
    return ruido(a, .05)
@capa
def noche():
    a = np.zeros((N, N, 3)); y = np.arange(N)[:, None, None] / N; a += hx('10162c') * (1 - y) + hx('2c3a5c') * y
    for _ in range(50): a[int(R.integers(0, 60)), int(R.integers(N))] = hx('8a9ac0')
    x = 0
    while x < N: w, h = int(R.integers(9, 18)), int(R.integers(20, 58)); a[N - h:, x:x + w] = hx('0c1020') if R.random() < .5 else hx('121830'); x += w
    return a
@capa
def sabana():
    a = ruido(lleno((196, 200, 192)), .03); [a.__setitem__((int(R.integers(N)), slice(x := int(R.integers(N - 12)), x + int(R.integers(4, 12)))), hx((160, 166, 160))) for _ in range(120)]; return a
@capa
def sabanasucia(): return manchas(sabana(), '701c18', 16, 3, 9, .85)
def ficha(f): f(); return f
_px = [0, 0, 0]
def lugar(im, d0, n, w, h, f):
    if _px[0] + w > N: _px[:] = [0, _px[1] + _px[2], 0]
    x, y = _px[0], _px[1]; _px[0] += w; _px[2] = max(_px[2], h); assert y + h <= N, n; q = Image.new('RGB', (w, h)); d = ImageDraw.Draw(q); d.fontmode = '1'; f(d, w, h); im.paste(q, (x, y)); COSAS[n] = (x, y, w, h, d0)
MED = [(214, 210, 196), (92, 140, 170), (190, 84, 70), (120, 160, 110), (214, 176, 90)]
def cosas1():
    en = ['carteles']; im = Image.new('RGB', (N, N), (60, 50, 44)); L = lambda n, w, h, f: lugar(im, en[0], n, w, h, f)
    def chapa(s, fondo=(40, 74, 116)):
        fu = ImageFont.load_default(9); w = int(fu.getlength(s)) + 5
        def f(d, w, h): d.rectangle((0, 0, w, h), fill=fondo); d.text((3, -1), s, fill=(226, 232, 234), font=fu)
        L('ch_' + s, w, 10, f)
    for s in ('SALIDA', 'INFORMES', 'CONSULTORIO', 'RAYOS X', 'FARMACIA', 'SUBSUELO', 'LAVADERO', 'CALDERAS', 'MORGUE', 'INTERNACIÓN', 'PLANTA BAJA', 'MEDICAMENTOS'): chapa(s)
    carteles = im; im = Image.new('RGB', (N, N), (60, 50, 44)); en[0] = 'cosas'; _px[:] = [0, 0, 0]
    def reloj(d, w, h): d.rectangle((0, 0, w, h), fill=(196, 194, 176)); d.ellipse((0, 0, 13, 13), fill=(44, 46, 48)); d.ellipse((1, 1, 12, 12), fill=(236, 234, 220)); d.line([(7, 7), (10, 7)], fill=(20, 20, 24)); d.line([(7, 7), (3, 5)], fill=(20, 20, 24))
    L('reloj', 14, 14, reloj)
    def armario(d, w, h): k = (176, 180, 176); d.rectangle((0, 0, w, h), fill=k); d.line((w // 2, 1, w // 2, h), fill=(110, 116, 114)); d.rectangle((w // 2 - 3, 20, w // 2 - 2, 25), fill=(80, 86, 86)); d.rectangle((w // 2 + 2, 20, w // 2 + 3, 25), fill=(80, 86, 86)); d.rectangle((9, 6, 11, 14), fill=(190, 50, 44)); d.rectangle((6, 9, 14, 11), fill=(190, 50, 44))
    L('armario', 26, 44, armario)
    def fichero(d, w, h): d.rectangle((0, 0, w, h), fill=(110, 116, 110)); [(d.rectangle((x, y, x + 9, y + 7), fill=tuple(int(v * R.uniform(.88, 1.08)) for v in (168, 174, 166))), d.rectangle((x + 2, y + 2, x + 6, y + 3), fill=(226, 222, 206))) for x in range(1, w - 9, 11) for y in range(1, h - 7, 9)]
    L('fichero', 45, 28, fichero)
    def estante(lleno_):
        def f(d, w, h):
            d.rectangle((0, 0, w, h), fill=(44, 48, 50))
            for y in range(9, h, 9):
                x = 1
                while x < w - 4:
                    if R.random() < lleno_: b, a = int(R.integers(3, 6)), int(R.integers(4, 8)); k = MED[int(R.integers(5))]; d.rectangle((x, y - a, x + b - 1, y - 1), fill=k); d.point((x + 1, y - a // 2), fill=(90, 90, 96)); x += b + int(R.random() < .3)
                    else: x += 4
                d.line((0, y, w, y), fill=(156, 160, 156))
        return f
    L('estante', 40, 46, estante(1.)); L('estantevacio', 40, 46, estante(.22))
    def heladera(d, w, h): d.rectangle((0, 0, w, h), fill=(206, 208, 200)); d.rectangle((2, 2, w - 3, 31), fill=(70, 100, 108)); [(d.line((3, y, w - 4, y), fill=(176, 186, 186)), [d.rectangle((a, y - int(R.integers(3, 7)), a + 1, y - 1), fill=[(200, 206, 196), (170, 110, 60), (110, 150, 170)][int(R.integers(3))]) for a in range(4, w - 4, 3)]) for y in (11, 21, 30)]; d.rectangle((2, 34, w - 3, h - 2), fill=(186, 188, 180))
    L('heladera', 22, 44, heladera)
    def afiche(k, l):
        def f(d, w, h): d.rectangle((0, 0, w, h), fill=k); d.rectangle((2, 2, w - 3, 10), fill=tuple(min(255, int(v * 1.3)) for v in k)); [d.line((3, y, 3 + int(R.integers(6, w - 6)), y), fill=l) for y in (13, 16, 19, 21)]
        return f
    L('afiche1', 18, 24, afiche((180, 178, 160), (80, 90, 110))); L('afiche2', 18, 24, afiche((96, 140, 150), (226, 228, 220))); L('afiche3', 18, 24, afiche((190, 150, 84), (90, 60, 40)))
    def nicho(d, w, h): d.rectangle((0, 0, w, h), fill=(150, 158, 160)); d.line((0, 0, w, 0), fill=(192, 198, 200)); d.line((0, h - 1, w, h - 1), fill=(88, 96, 100)); d.line((w - 1, 0, w - 1, h), fill=(100, 108, 112)); d.rectangle((w - 7, 6, w - 5, 10), fill=(66, 72, 76)); d.rectangle((4, 3, 10, 6), fill=(208, 206, 192))
    L('nicho', 24, 17, nicho)
    def hueco(d, w, h): d.rectangle((0, 0, w, h), fill=(78, 86, 90)); d.rectangle((2, 2, w - 3, h - 3), fill=(5, 6, 9)); d.line((2, h - 3, w - 3, h - 3), fill=(74, 82, 86)); [d.line((x, h - 3, x, h - 3 + int(R.integers(1, 3))), fill=(96, 28, 24)) for x in (6, 7, 14)]
    L('nichoabierto', 24, 17, hueco)
    def ropa(d, w, h): d.rectangle((0, 0, w, h), fill=(150, 146, 130)); [d.line((a, 0, a, h), fill=(110, 106, 96)) for a in range(0, w, 3)]; [d.line((0, a, w, a), fill=(110, 106, 96)) for a in range(0, h, 3)]
    L('ropa', 26, 18, ropa)
    return np.array(im).astype(float), np.array(carteles).astype(float)
def guarda():
    q = [np.clip(f(), 0, 255).astype('u1') for f in PINTA.values()]; Image.fromarray(np.concatenate(q)).save(f'{RAIZ}/arte/hosp-capas.png'); print(len(q), 'capas', len(LISOS), 'colores lisos')
_cosas, _carteles = cosas1(); PINTA['cosas'] = lambda: _cosas; PINTA['carteles'] = lambda: _carteles
CAPAS = list(PINTA)
