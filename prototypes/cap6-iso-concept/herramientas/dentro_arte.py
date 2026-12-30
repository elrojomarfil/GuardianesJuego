# PROTOTYPE - NOT FOR PRODUCTION
"""Las texturas de la basílica por dentro: 128 x 128 píxeles, a 26 por metro, apiladas en arte/igl-capas.png. Los colores y los dibujos (retablo, mausoleo, confesionario, altar del costado,
hornacinas, cuadro de 1861, cajonera, ropero) son los del capítulo publicado: salen de src/godot-piso7/herramientas/modelar_cap6.py y están guardados en herramientas/dibujos/.
Van como son de día: la oscuridad la pone la luz del juego.    Lo usa herramientas/iglesia.py"""
import glob, os
import numpy as np
from PIL import Image
AQUI = os.path.dirname(os.path.abspath(__file__)); RAIZ = os.path.join(AQUI, '..')
N = 128; R = np.random.default_rng(1861); PINTA = {}; LISOS = []; COSAS = {}; FOTOS = {}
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
def rayas(a, n, k, l0, l1, alto=1):
    for _ in range(n): x, y, l = int(R.integers(N)), int(R.integers(N)), int(R.integers(l0, l1)); a[y:y + alto, x:x + l] *= k
    return a
@capa
def lisos(): # cada color liso ocupa 8 x 8
    a = np.zeros((N, N, 3)); assert len(LISOS) <= 256
    for i, h in enumerate(LISOS): x, y = i % 16 * 8, i // 16 * 8; a[y:y + 8, x:x + 8] = hx(h)
    return a
def losas(c, lx, ly, junta=.72, var=.08, traba=False):
    a = np.zeros((N, N, 3)); y, x = np.mgrid[:N, :N]; j = y // ly; q = (x + (j % 2) * (lx // 2 if traba else 0)) % N; t = R.uniform(1 - var, 1 + var * .6, (N, N)); a[:] = hx(c); a *= t[j, q // lx][..., None]; a[(q % lx == 0) | (y % ly == 0)] *= junta; return a
@capa
def baldosa(): return rayas(manchas(ruido(losas((198, 170, 130), 32, 32), .04), '8a7450', 5, 6, 16, .25), 40, .9, 3, 12)
@capa
def oliva(): a = manchas(ruido(lleno((164, 162, 118)), .04), '8c8a60', 5, 8, 24, .3); return a
@capa
def crema(): return manchas(ruido(lleno((212, 200, 176)), .035), 'b0a480', 5, 6, 20, .25)
@capa
def zocalo(): a = ruido(losas((176, 164, 140), 42, 64, .8, .05), .05); return manchas(a, '7a7060', 5, 5, 16, .3)
@capa
def fuste(): a = ruido(lleno((214, 202, 178)), .04); a[:, ::13] *= .86; a[:, 1::13] *= 1.05; return manchas(a, 'a89c7c', 4, 4, 12, .3)
@capa
def alfombra():
    a = ruido(lleno((126, 34, 36)), .08); rayas(a, 60, .82, 3, 14); a[4:7] = hx('c8a050'); a[-7:-4] = hx('c8a050'); a[9:10] = hx('8a5a34'); a[-10:-9] = hx('8a5a34'); return a # a lo largo de x, 128 px de ancho: se estira a lo que mida
@capa
def madera(): a = np.zeros((N, N, 3)); a[:] = hx((112, 58, 38)); a *= np.repeat(R.uniform(.84, 1.12, (N // 2, 1, 1)), 2, 0); return rayas(ruido(a, .05), 60, .8, 6, 30)
@capa
def nogal(): a = np.zeros((N, N, 3)); a[:] = hx((92, 60, 40)); a *= np.repeat(R.uniform(.88, 1.1, (1, N // 2, 1)), 2, 1); a[:, ::16] *= .6; a[:, 1::16] *= 1.2; return ruido(a, .05)
@capa
def tablas():
    a = np.zeros((N, N, 3)); a[:] = hx((104, 74, 50)); y, x = np.mgrid[:N, :N]; j = y // 8; a *= R.uniform(.84, 1.08, (16, 1))[j[:, 0]][:, None]
    for f in range(16): c = int(R.integers(N)); a[f * 8:f * 8 + 8, c] *= .55; a[f * 8:f * 8 + 8, (c + 64) % N] *= .55
    a[y % 8 == 0] *= .55; return rayas(ruido(a, .05), 70, .86, 5, 22)
@capa
def cal(): return manchas(ruido(lleno((186, 178, 158)), .04), '8c8470', 8, 6, 22, .35)
@capa
def losa(): a = ruido(losas((112, 108, 104), 32, 32, .6, .12, True), .06); a = manchas(a, '54603a', 10, 3, 9, .4); return rayas(a, 14, .8, 10, 40)
@capa
def ladrillo(): a = ruido(losas((142, 82, 62), 8, 4, .62, .16, True), .06); return manchas(a, '5a3a30', 7, 6, 18, .4)
@capa
def marmol(): a = ruido(lleno((206, 208, 206)), .025); [a.__setitem__((np.arange(N), (int(R.integers(N)) + np.arange(N) * int(R.integers(1, 3)) // 2 + np.round(np.cumsum(R.normal(0, .5, N))).astype(int)) % N), hx((170, 174, 176))) for _ in range(9)]; return a
@capa
def dorado(): a = np.zeros((N, N, 3)); a[:] = hx((150, 106, 50)); a[::16] *= 1.35; a[1::16] *= .7; a[:, ::20] *= .75; return ruido(a, .07)
@capa
def salomon(): # las columnas del retablo: la vuelta pintada
    y, x = np.mgrid[:N, :N]; k = ((y + x // 2) % 16)[..., None]; return np.where(k < 4, hx((250, 214, 130)), np.where(k < 11, hx((160, 112, 52)), hx((104, 70, 34)))) * 1.
@capa
def frazada(): # cuadrillé; el color lo ponen los lisos
    a = lleno((122, 60, 50)); a[:, ::12] *= .7; a[::12] *= .7; a[:, 6::12] = hx((186, 160, 110)); a[6::12] *= 1.25; return ruido(a, .06)
# ---------- los dibujos, en pedazos de hasta 128 ----------
def _suelta(f): return Image.open(f).convert('RGBA')
def _dibujos():
    F = lambda n: _suelta(glob.glob(f'{AQUI}/dibujos/{n}-*.png')[0]); hojas = []; est = [0, 0, 0]
    def mete(im):
        w, h = im.size; x, y, a = est
        if not hojas or x + w > N: x, y, a = 0, y + a, 0
        if not hojas or y + h > N: hojas.append(np.zeros((N, N, 3))); x = y = a = 0
        hojas[-1][y:y + h, x:x + w] = np.asarray(im, float); est[:] = [x + w, y, max(a, h)]; return x, y, w, h, f'hoja{len(hojas) - 1}'
    L = [('retablo', F('retablo0'), (217, 206, 182)), ('lateral', F('lateral0'), (164, 162, 118)), ('mausoleo', F('mau0'), (164, 162, 118)), ('confesionario', F('lambda17'), (84, 56, 38)), ('arco', F('p1'), (164, 162, 118)), ('santo', F('p2'), (164, 162, 118)), ('virgen', F('p3'), (164, 162, 118)), ('pintura', F('p0'), (164, 162, 118)), ('organo', F('lambda5'), (212, 200, 176)),
        ('cuadro', F('lambda29'), (90, 60, 30)), ('cajonera', F('lambda30'), (84, 56, 38)), ('ropero', F('lambda31'), (40, 28, 22)), ('hoja', F('p5').crop((6, 8, 53, 128)), (84, 56, 38)), ('puertita', F('lambda26'), (84, 56, 38)), ('mantel', F('mantel0'), (190, 170, 124)), ('cortina', F('lambda15').crop((0, 0, 60, 120)), (134, 24, 36)),
        ('capitel', F('capitel0'), (212, 200, 176)), ('cristo', F('lambda19'), (164, 162, 118)), ('biblia', F('lambda20'), (66, 30, 26)), ('galeria', F('lambda34'), (184, 166, 132)), ('bandera', F('lambda13'), (232, 232, 228)), ('bandera2', F('lambda14'), (226, 196, 80)), ('estandarte', F('lambda1'), (164, 162, 118))]
    P = []
    for n, im, fondo in L:
        b = Image.new('RGBA', im.size, (*fondo, 255)); b.alpha_composite(im); b = b.convert('RGB'); FOTOS[n] = (*b.size, [])
        for y in range(0, b.height, N):
            for x in range(0, b.width, N): c = b.crop((x, y, min(x + N, b.width), min(y + N, b.height))); P.append((c, n, x, y))
    for c, n, x, y in sorted(P, key=lambda q: (-q[0].height, -q[0].width)): FOTOS[n][2].append((x, y, *mete(c)))
    return hojas
def guarda():
    q = [np.clip(f(), 0, 255).astype('u1') for f in PINTA.values()]; Image.fromarray(np.concatenate(q)).save(f'{RAIZ}/arte/igl-capas.png'); print(len(q), 'capas', len(LISOS), 'colores lisos')
for i, h in enumerate(_dibujos()): PINTA[f'hoja{i}'] = (lambda h: lambda: h)(h)
CAPAS = list(PINTA)
