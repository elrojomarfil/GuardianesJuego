# PROTOTYPE - NOT FOR PRODUCTION
"""La basílica de San Francisco por dentro: la nave con sus columnas, el presbiterio con el retablo, la sacristía y el patio de la campana. Lo mismo que el publicado, puesto en planta y con la medida
del contorno de OpenStreetMap (la nave, 46 x 25 m; adentro del dibujo, x = calle + 90, z = calle + 166). Metros, ejes de Godot (x este, y arriba, z sur): la puerta principal está al este y el altar al oeste.
Deja modelos/iglesia.glb, arte/igl-capas.png, arte/igl-planta.png y datos/iglesia.json.    python herramientas/iglesia.py"""
import json
import numpy as np
from PIL import Image
from scipy import ndimage
from dentro import *
from dentro import _base, _prende
import dentro_arte as arte
from dentro_arte import FOTOS

G = .5; TX, TZ = 68, 32; PX = 26.
CUARTOS = {'nave': (17, 3, 63, 28), 'atrio': (63, 11, 67.6, 20), 'sacristia': (3, 17, 17, 28), 'patio': (3, 3, 17, 17)}
PISO = {'nave': 'baldosa', 'atrio': 'losa', 'sacristia': 'tablas', 'patio': 'losa'}
# cada lado de pared, de abajo para arriba: hasta qué alto, y de qué
PARED = {'nave': [(1.0, 'zocalo'), (5.0, 'oliva'), (99, 'crema')], 'sacristia': [(1.35, 'nogal'), (99, 'cal')], 'patio': [(99, 'ladrillo')], 'atrio': [(99, 'ladrillo')], '': [(99, 'ladrillo')]}
# eje, línea, desde, hasta, de un lado (norte u oeste), del otro, alto, aberturas: p puerta (desde, hasta, nombre, dibujo, bisagra al final, para dónde abre, alto)
PAREDES = [
    ('h', 3, 17, 63, '', 'nave', 6.4, []), ('v', 17, 3, 17, 'patio', 'nave', 9.6, []), ('v', 17, 17, 28, 'sacristia', 'nave', 9.6, [('p', 24.2, 25.2, 'sacristia', 'puertita', 0, -1, 2.38)]),
    ('h', 28, 17, 63, 'nave', '', 6.4, []), ('v', 63, 3, 11, 'nave', '', 6.4, []), ('v', 63, 11, 20, 'nave', 'atrio', 6.4, [('p', 13.7, 15.5, 'puerta1', 'hoja', 0, -1, 4.6), ('p', 15.5, 17.3, 'puerta2', 'hoja', 1, -1, 4.6)]), ('v', 63, 20, 28, 'nave', '', 6.4, []),
    ('h', 11, 63, 67.6, '', 'atrio', 4, []), ('h', 20, 63, 67.6, 'atrio', '', 4, []),
    ('v', 3, 17, 28, '', 'sacristia', 4, []), ('h', 17, 3, 17, 'patio', 'sacristia', 4, [('p', 5.0, 6.0, 'patio', 'puertita', 0, -1, 2.38)]), ('h', 28, 3, 17, 'sacristia', '', 4, [('p', 13.4, 14.4, 'calle', 'puertita', 0, -1, 2.38)]),
    ('h', 3, 3, 17, '', 'patio', 4.4, []), ('v', 3, 3, 17, '', 'patio', 4.4, [])]
# por dónde entra el sol: las ventanas del frente (no se dibujan: esa pared siempre está baja)
VENTANAS = [{'eje': 'v', 'a': 14.0, 'b': 17.0, 'y0': 5.4, 'y1': 8.6, 'cuarto': 'nave'}, {'eje': 'v', 'a': 5.2, 'b': 6.9, 'y0': 4.6, 'y1': 7.2, 'cuarto': 'nave'}, {'eje': 'v', 'a': 24.1, 'b': 25.8, 'y0': 4.6, 'y1': 7.2, 'cuarto': 'nave'}]
COLUMNAS = [(x, z) for z in (8.5, 22.5) for x in range(27, 58, 6)]
MUROS, PUERTAS, TAPA, LADRILLO, solido = [], [], '1e2226', '34363a', []
def tramo(eje, l, a, b, y0, y1, ta, tb):
    g = G / 2; P = (lambda u, w: (u, w)) if eje == 'h' else (lambda u, w: (w, u))
    def q(u0, w0, u1, w1, m, y0=y0, y1=y1): (x0, z0), (x1, z1) = P(u0, w0), P(u1, w1); cara([(x0, y0, z0), (x1, y0, z1), (x1, y1, z1), (x0, y1, z0)], m, desde=(0, 0, 0))
    def lado(f, T):
        y = 0.
        for h, m in T:
            c, d = max(y0, y), min(y1, h); y = h
            if d > c: b_ = _base[0]; _base[0] = max(b_, c); f(m, c, d); _base[0] = b_
    if eje == 'h': lado(lambda m, c, d: q(a, l + g, b, l + g, m, c, d), tb); lado(lambda m, c, d: q(b, l - g, a, l - g, m, c, d), ta); q(b, l + g, b, l - g, LADRILLO); q(a, l - g, a, l + g, LADRILLO)
    else: lado(lambda m, c, d: q(b, l + g, a, l + g, m, c, d), tb); lado(lambda m, c, d: q(a, l - g, b, l - g, m, c, d), ta); q(b, l - g, b, l + g, LADRILLO); q(a, l + g, a, l - g, LADRILLO)
    x0, z0 = P(a, l - g); x1, z1 = P(b, l + g); cara([(x0, y1, z1), (x1, y1, z1), (x1, y1, z0), (x0, y1, z0)], TAPA)
def paredes():
    for i, (eje, l, a, b, ca, cb, alto, ab) in enumerate(PAREDES):
        n = f'm{i}'; en(n); _base[0] = 0.; ta, tb = PARED[ca], PARED[cb]; e = G / 2 if eje == 'h' else 0; u = a - e; MUROS.append({'id': n, 'eje': eje, 'l': l, 'a': a, 'b': b, 'de': [ca, cb], 'alto': alto}); P = (lambda s, w: (s, w)) if eje == 'h' else (lambda s, w: (w, s))
        S = lambda s0, s1: s1 > s0 + .001 and solido.append((*P(s0, l - G / 2), *P(s1, l + G / 2)))
        for q in ab:
            _base[0] = 0.; h = q[7]
            if q[1] > u + .01: tramo(eje, l, u, q[1], 0, alto, ta, tb); S(u, q[1])
            u = q[2]; _base[0] = h; tramo(eje, l, q[1], q[2], h, alto, ta, tb); PUERTAS.append({'id': q[3], 'muro': n, 'eje': eje, 'l': l, 'a': q[1], 'b': q[2], 'fin': q[5], 'abre': q[6]}); hoja(q[3], q[2] - q[1], h, q[4]); en(n); _base[0] = 0.
            for s, otra in ((q[1], -1), (q[2], 1)):
                if q[4] == 'hoja' and (otra == 1) == (q[3] == 'puerta1'): continue
                x, z = P(s + otra * .08, l); w, f = (.16, G + .14) if eje == 'h' else (G + .14, .16); caja(x, 0, z, w, h + .12, f, 'd4c8b0' if cb == 'nave' or ca == 'nave' else '6a462e')
        _base[0] = 0.
        if b + e > u: tramo(eje, l, u, b + e, 0, alto, ta, tb); S(u, b + e)
        # las molduras de la nave
        if cb == 'nave':
            for y, h, f in ((.94, .12, .07), (4.92, .22, .16), (alto - .3, .3, .22)):
                for s0, s1 in ([(a, b)] if not ab or y > 2 else [(a, ab[0][1] - .16), (ab[-1][2] + .16, b)]): _base[0] = y; x, z = P((s0 + s1) / 2, l + G / 2 + f / 2); w, d = (s1 - s0, f) if eje == 'h' else (f, s1 - s0); caja(x, y, z, w, h, d, 'd8ccb2', tapa='e6dcc4')
        _base[0] = 0.
def hoja(n, w, h, foto_):
    en(f'p_{n}'); _base[0] = 0.; f = .045; W_, H_, T = FOTOS[foto_]; sx, sy = w / W_, h / H_
    for x, y, tx, ty, tw, th, c in T:
        A, B_ = (x * sx, (x + tw) * sx), (h - (y + th) * sy, h - y * sy); uv = [(tx / 128, 1 - (ty + th) / 128), ((tx + tw) / 128, 1 - (ty + th) / 128), ((tx + tw) / 128, 1 - ty / 128), (tx / 128, 1 - ty / 128)]; _base[0] = B_[0]
        cara([(A[0], B_[0], f), (A[1], B_[0], f), (A[1], B_[1], f), (A[0], B_[1], f)], c, uv); cara([(A[1], B_[0], -f), (A[0], B_[0], -f), (A[0], B_[1], -f), (A[1], B_[1], -f)], c, [uv[1], uv[0], uv[3], uv[2]])
    k = '3a261a'; _base[0] = 0.; cara([(w, 0, f), (w, 0, -f), (w, h, -f), (w, h, f)], k); cara([(0, 0, -f), (0, 0, f), (0, h, f), (0, h, -f)], k); cara([(0, h, f), (w, h, f), (w, h, -f), (0, h, -f)], '5a3e2a')
def pisos():
    en('suelo'); _base[0] = 0.
    for n, (x0, z0, x1, z1) in CUARTOS.items(): cara([(x0, 0, z1), (x1, 0, z1), (x1, 0, z0), (x0, 0, z0)], PISO[n])

# ---------- los dibujos ----------
def pinta(n, o, u, v=(0, 1, 0), k=1., prendida=0.):
    """El dibujo n, con su punta de abajo a la izquierda en o; u: para dónde queda su derecha. Un píxel del dibujo, uno del juego (k lo agranda)."""
    W_, H_, T = FOTOS[n]; o, u, v = (np.array(q, float) for q in (o, u, v)); b_ = _base[0]
    with prende(prendida):
        for x, y, tx, ty, tw, th, c in T:
            a = o + u * x / PX * k + v * (H_ - y - th) / PX * k; w, h = u * tw / PX * k, v * th / PX * k; _base[0] = max(b_, a[1] - .02) if b_ > 0 or a[1] > 1 else b_
            cara([a, a + w, a + w + h, a + h], c, [(tx / 128, 1 - (ty + th) / 128), ((tx + tw) / 128, 1 - (ty + th) / 128), ((tx + tw) / 128, 1 - ty / 128), (tx / 128, 1 - ty / 128)])
    _base[0] = b_; return W_ / PX * k, H_ / PX * k
med = lambda n, k=1.: (FOTOS[n][0] / PX * k, FOTOS[n][1] / PX * k)
def muro_de(eje, l, s): return next(i for i, q in enumerate(PAREDES) if q[0] == eje and q[1] == l and q[2] <= s <= q[3])
class contra:
    """Lo que se apoya o cuelga en una pared: baja con ella."""
    def __init__(s, eje, l, x): s.n = f'm{muro_de(eje, l, x)}_cosas'
    def __enter__(s): en(s.n)
    def __exit__(s, *_): en('fijo'); _base[0] = 0.
def caja_foto(n, x, y, l, f, k=1., eje='h', lados='d2c6ac', tapa=None):
    """Una caja contra la pared, con el dibujo en el frente. x: el medio."""
    w, h = med(n, k); p = l + G / 2; _base[0] = y
    if eje == 'h': caja(x, y, p + f / 2, w, h, f, lados, tapa=tapa, lados='tdi'); pinta(n, (x - w / 2, y, p + f + .002), (1, 0, 0), k=k)
    else: caja(p + f / 2, y, x, f, h, w, lados, tapa=tapa, lados='tfb'); pinta(n, (p + f + .002, y, x + w / 2), (0, 0, -1), k=k)
    return w, h
# ---------- las cosas ----------
MAD, NOG, ORO, CR = 'madera', 'nogal', 'd6aa58', 'd8ccb2'
def banco(x, z, largo, giro=0, choque=True):
    """Un banco de la nave, mirando al altar: el respaldo queda al este."""
    with con(x, z, giro):
        caja(-.06, .40, 0, .46, .06, largo, MAD, tapa='8a4a32'); caja(.2, .46, 0, .07, .5, largo, MAD, tapa='965238', incl=0); caja(-.32, .16, 0, .2, .05, largo, '5a2e20')
        for s in (-1, 1): caja(-.04, 0, s * (largo / 2 - .03), .56, .5, .07, '6a3624', tapa='8a4a32'); caja(.2, .5, s * (largo / 2 - .03), .12, .54, .09, '6a3624', tapa='965238')
        if choque: choca(0, 0, .62, largo, .95)
def vela(x, y, z, h=.22, k='f0e8d0'):
    tubo((x, y, z), (x, y + h, z), .035, .035, k, 5)
    with prende(.9): tubo((x, y + h, z), (x, y + h + .09, z), .022, .004, 'ffd078', 5, tapas=False)
def candelero(x, z, h=1.25): caja(x, 0, z, .34, .05, .34, 'a07a38'); tubo((x, .05, z), (x, h, z), .035, .03, ORO, 6); tubo((x, h, z), (x, h + .05, z), .1, .12, ORO, 7); vela(x, h + .05, z, .3)
def lampadario(x, z, giro=0): # el de las velitas de los fieles
    with con(x, z, giro):
        [caja(a, 0, 0, .05, .8, .3, '4a4038') for a in (-.5, .5)]
        for i in range(3):
            caja(0, .62 + i * .16, .16 - i * .16, 1.1, .04, .15, '5a4e42')
            for a in range(6): vela(-.42 + a * .17, .66 + i * .16, .16 - i * .16, .06 + (a * 7 + i * 3) % 5 * .03, 'e8dcc0' if (a + i) % 3 else 'c04a3a')
        choca(0, 0, 1.1, .5, .9)
def manta(x, z, giro, k, k2, almohada=True):
    with con(x, z, giro): caja(0, 0, 0, .82, .09, 1.85, k, tapa=k2 if k2 in CAPAS else k); caja(.05, .09, .25, .7, .06, 1.1, k if k2 in CAPAS else k2, 4); almohada and caja(0, .09, -.72, .5, .12, .3, 'c8c4b4')
def bolso(x, z, k='5a4634', g=0): caja(x, 0, z, .55, .32, .3, k, g); caja(x, .32, z, .2, .06, .04, '2a2420', g)
def papeles(x0, z0, x1, z1, n, s=1):
    q = np.random.default_rng(s); [caja(q.uniform(x0, x1), 0, q.uniform(z0, z1), .21, .012, .29, ('d0ccba', 'b8b4a4', 'c4c0ae')[i % 3], q.uniform(0, 180), lados='t') for i in range(n)]
def silla(x, z, giro):
    with con(x, z, giro): [caja(a, 0, b, .05, .45, .05, NOG) for a in (-.19, .19) for b in (-.19, .19)]; caja(0, .45, 0, .46, .05, .46, '7a5236'); caja(0, .5, -.21, .46, .6, .05, NOG); choca(0, 0, .46, .46, .5)
def nave():
    en('suelo'); _base[0] = 0.
    # la alfombra: del portón al altar
    uv = lambda n: [(0, .02), (n, .02), (n, .98), (0, .98)]; cara([(21.5, .012, 16.7), (61.6, .012, 16.7), (61.6, .012, 14.3), (21.5, .012, 14.3)], 'alfombra', uv(8)); en('fijo')
    # las columnas: cuadradas, crema, con su capitel; se bajan de a una
    for i, (x, z) in enumerate(COLUMNAS):
        en(f'c{i}'); _base[0] = 0.; caja(x, 0, z, 1.24, .5, 1.24, 'zocalo', tapa=CR); caja(x, .5, z, 1.1, .12, 1.1, CR); _base[0] = .1; caja(x, .62, z, .9, 4.3, .9, 'fuste', tapa='8e846c'); w, h = med('capitel'); _base[0] = 4.9
        caja(x, 4.9, z, w - .02, h, w - .02, CR); pinta('capitel', (x - w / 2, 4.9, z + w / 2), (1, 0, 0)); pinta('capitel', (x + w / 2, 4.9, z + w / 2), (0, 0, -1)); _base[0] = 5.8; caja(x, 4.9 + h, z, 1.4, .2, 1.4, CR, tapa='e6dcc4'); en('fijo'); choca(x, z, 1.24, 1.24, 2.6)
        if i in (1, 4, 7, 10): # los apliques de bronce
            en(f'c{i}'); _base[0] = 2.2; caja(x, 2.2, z + .5, .1, .5, .06, ORO); caja(x + .5, 2.2, z, .06, .5, .1, ORO); [vela(x + a, 2.5, z + .62, .12) for a in (-.2, 0, .2)]; [vela(x + .62, 2.5, z + a, .12) for a in (-.2, 0, .2)]; caja(x, 2.46, z + .62, .5, .04, .1, ORO); caja(x + .62, 2.46, z, .1, .04, .5, ORO); en('fijo')
    # la pared del norte: pilastras y lo de cada tramo
    for x in (17.35, 27, 33, 39, 45, 51, 57, 62.65):
        with contra('h', 3, x): caja(x, 0, 3.35, .8, .95, .24, 'zocalo'); _base[0] = .1; caja(x, .95, 3.32, .62, 3.95, .16, 'fuste')
    for n, x, y, f in (('lateral', 22, .0, .55), ('santo', 30, .75, .06), ('mausoleo', 36, .22, 1.0), ('pintura', 42, .75, .06), ('confesionario', 48, 0, 1.1), ('virgen', 54, .75, .06), ('pintura', 60, .75, .06)):
        with contra('h', 3, x):
            w, h = caja_foto(n, x, y, 3, f, lados={'mausoleo': 'marmol', 'confesionario': NOG}.get(n, CR), tapa={'mausoleo': 'e4e6e4', 'confesionario': '6e4a32'}.get(n))
            if f > .3: choca(x, 3.25 + f / 2, w, f, 2.6)
            if n == 'mausoleo': _base[0] = 0.; caja(x, 0, 3.9, w + .5, .22, 1.5, 'marmol', tapa='c4c8c6'); choca(x, 3.95, w + .5, 1.4, .3); [caja(x + a, .22, 4.42, .16, .3, .16, '8a4a3a', tapa='5a7a44') for a in (-1.7, 1.7)]
            if n == 'lateral': _base[0] = 0.; caja(x, 0, 4.1, w + .3, 1.0, .75, 'd6ceb8', tapa='ece8de'); choca(x, 4.1, w + .3, .75, 1.0); [vela(x + a, 1.0, 4.2, .3) for a in (-1.6, -1.2, 1.2, 1.6)]
            if n == 'confesionario': _base[0] = h; caja(x, h, 3.8, w + .2, .16, 1.3, '6e4a32')
    lampadario(33, 4.35); lampadario(57, 4.35)
    # el presbiterio: dos escalones, el altar, y el retablo contra la pared del fondo
    en('suelo'); caja(19.6, 0, 15.5, 5.2, .012, 12.4, 'marmol', lados='t'); [caja(22.2, .012, 15.5, .1, .012, 12.4, 'b8a888', lados='t'), caja(22.0, 0, 15.5, .06, .02, 12.4, '8a7a60', lados='t')]; en('fijo')
    with contra('v', 17, 15.5):
        w, h = med('retablo'); p = 17.25; caja(p + .15, 0, 15.5, .3, 5.0, w - 1.1, 'dorado'); _base[0] = 0.; pinta('retablo', (p + .31, 0, 15.5 + w / 2), (0, 0, -1)); Z_ = lambda a: 15.5 + w / 2 - a / PX; Y_ = lambda b: h - b / PX
        for a in (28, 62, 77, 127, 142, 176): _base[0] = Y_(163); tubo((p + .5, Y_(163), Z_(a)), (p + .5, Y_(103), Z_(a)), .15, .13, 'salomon', 8); caja(p + .5, Y_(166), Z_(a), .4, .1, .42, ORO); _base[0] = Y_(103); caja(p + .5, Y_(103), Z_(a), .4, .12, .42, ORO)
        for a in (62, 72, 128, 138): _base[0] = Y_(80); tubo((p + .42, Y_(80), Z_(a)), (p + .42, Y_(47), Z_(a)), .09, .08, 'salomon', 7)
        for a, b in ((20, 36), (54, 85), (119, 150), (168, 184)): _base[0] = Y_(100); caja(p + .45, Y_(100), Z_((a + b) / 2), .55, .3, (b - a) / PX, 'c89a48', tapa=ORO)
        _base[0] = 0.; caja(p + .5, 0, 15.5, .7, 1.0, 3.2, 'dorado', tapa='ece8de')
    choca(17.75, 15.5, 1.0, 7.6, 2.6)
    with contra('v', 17, 7.0): caja_foto('lateral', 6.6, 0, 17, .5, eje='v', lados=CR); _base[0] = 0.; caja(18.1, 0, 6.6, .75, 1.0, 4.4, 'd6ceb8', tapa='ece8de'); choca(17.9, 6.6, 1.3, 4.4, 1.0); [vela(18.1, 1.0, 6.6 + a, .3) for a in (-1.6, -1.2, 1.2, 1.6)]
    with contra('v', 17, 22.0): caja_foto('cortina', 21.6, 0, 17, .12, .9, eje='v', lados='7a1a26')
    w = med('mantel')[0]; caja(20.3, .02, 15.5, .95, 1.0, w - .1, 'd8ccb2', tapa='ece8e0'); pinta('mantel', (20.79, -.29 + .02, 15.5 + w / 2 - .02), (0, 0, -1)); choca(20.3, 15.5, 1.0, 3.5, 1.0); [vela(20.3, 1.02, 15.5 + a, .34) for a in (-1.4, -1.15, 1.15, 1.4)]; caja(20.2, 1.02, 15.5, .1, .5, .1, ORO); caja(20.2, 1.36, 15.5, .1, .08, .34, ORO)
    for z in (11.4, 19.6): candelero(21.6, z, 1.4); choca(21.6, z, .34, .34, 1.4)
    for n, z in (('bandera', 10.2), ('bandera2', 9.6)): tubo((18.6, 0, z), (18.6, 3.0, z), .03, .03, ORO, 5); w, h = med(n); pinta(n, (18.63, 1.2, z + w / 2), (0, 0, -1)); pinta(n, (18.57, 1.2, z - w / 2), (0, 0, 1)); caja(18.6, 0, z, .3, .08, .3, '6a4a30')
    # el atril con la Biblia, la pila de agua bendita, el púlpito
    caja(25.2, 0, 18.2, .5, .06, .5, NOG); caja(25.2, .06, 18.2, .1, 1.0, .1, NOG); caja(25.2, 1.04, 18.2, .55, .06, .75, NOG, incl=0); w, h = med('biblia', .55); pinta('biblia', (25.2 + h / 2, 1.115, 18.2 + w / 2), (0, 0, -1), (-1, 0, 0), .55); choca(25.2, 18.2, .5, .5, 1.1)
    tubo((60.6, 0, 11.8), (60.6, .08, 11.8), .3, .3, 'b8bcba', 10); tubo((60.6, .08, 11.8), (60.6, .85, 11.8), .1, .14, 'd0d4d2', 8); tubo((60.6, .85, 11.8), (60.6, 1.05, 11.8), .2, .38, 'd0d4d2', 10, '5a7a8a'); choca(60.6, 11.8, .6, .6, 1.0)
    # los bancos de las dos hileras; los tres de adelante de la puerta van sueltos, porque se empujan
    for x in np.arange(30, 53.1, 1.55):
        for z in (12.0, 19.0): banco(round(float(x), 2), z, 3.7)
    for i in range(3): en(f'b{i + 1}'); banco(0, 0, 3.0, choque=False); en('fijo')
    # el lugar de la gente, en el costado sur: frazadas, bolsos, bidones, un brasero de velas
    for x, z, g, k, k2 in ((29.6, 25.6, 90, '6a7a86', '8894a0'), (32.2, 26.6, 80, '7a3c32', 'frazada'), (36.0, 25.4, 95, '5a6a4a', '7a8a62'), (38.6, 26.7, 90, '8a6a3c', 'a8864e'), (41.8, 25.5, 85, '4a5a7a', '6a7a9a'), (30.6, 24.3, 100, '7a4a5a', '96667a')): manta(x, z, g, k, k2)
    for x, z, k, g in ((34.2, 27.2, '5a4634', 10), (40.4, 27.3, '34465a', -20), (43.6, 26.6, '6a3a30', 40), (28.0, 27.0, '4a4a3a', 0)): bolso(x, z, k, g); choca(x, z, .5, .35, .35)
    for x, z in ((44.6, 27.4), (45.0, 27.0), (45.2, 27.5)): tubo((x, 0, z), (x, .5, z), .16, .16, '5a92b0', 8, '4a7a98'); tubo((x, .5, z), (x, .58, z), .05, .05, 'd0d8dc', 6)
    choca(44.9, 27.3, .9, .8, .5); caja(34.2, 0, 25.2, .5, .42, .5, '6a5a44', tapa='8a7656'); [vela(34.2 + a, .42, 25.2 + b, h) for a, b, h in ((-.12, 0, .2), (.1, .1, .12), (.08, -.12, .26))]; choca(34.2, 25.2, .5, .5, .5); papeles(28, 24, 46, 27.6, 9, 3)
    papeles(53, 8, 62, 24, 7, 5)
def sacristia():
    with contra('h', 17, 10.6): w, h = caja_foto('cuadro', 10.6, 1.35, 17, .08, lados='6a4a24'); _base[0] = 0.
    with contra('h', 17, 10.6): w, h = med('cajonera'); caja_foto('cajonera', 10.6, 0, 17, .7, lados=NOG, tapa='7a5236'); _base[0] = 0.; caja(9.9, h, 17.6, .55, .2, .2, 'ded6c2'); choca(10.6, 17.6, w, .7, 1.05)
    with contra('h', 17, 14.6): w, h = caja_foto('ropero', 14.6, 0, 17, .6, lados=NOG, tapa='5a3e2a'); choca(14.6, 17.55, w, .6, 2.6)
    with contra('v', 3, 22): _base[0] = 1.5; caja(3.3, 1.5, 22, .05, 1.1, .1, NOG); caja(3.3, 2.15, 22, .05, .1, .7, NOG)
    with contra('v', 3, 25): _base[0] = 0.; caja(3.5, 0, 25, .5, 1.9, 1.8, NOG); [caja(3.62, .3 + i * .5, 24.35 + j * .16, .3, .34 - (i * 3 + j) % 3 * .04, .12, ('7a2c2a', '2e4a3a', '8a6a30', '34405e', 'b8a884')[(i * 2 + j) % 5]) for i in range(3) for j in range(9)]; choca(3.5, 25, .5, 1.8, 1.9)
    en('fijo'); caja(8.2, .74, 23.6, 1.9, .07, .95, '7a5236', tapa='8a6040'); [caja(8.2 + a, 0, 23.6 + b, .09, .74, .09, NOG) for a in (-.82, .82) for b in (-.36, .36)]; choca(8.2, 23.6, 1.9, .95, .8); silla(8.0, 24.5, 180); silla(6.8, 23.4, 80)
    vela(8.4, .81, 23.5, .2); vela(8.55, .81, 23.62, .12); caja(7.7, .81, 23.6, .28, .03, .2, 'd8d2c0', 12); tubo((7.9, .81, 23.9), (7.9, .9, 23.9), .05, .05, 'b8bcc0', 7)
    manta(11.6, 25.4, 90, '6a7a86', '8894a0'); manta(11.6, 26.8, 90, '7a3c32', 'frazada'); bolso(9.9, 27.3, '6a4426', 15) # donde duermen ellas
    caja(4.2, 0, 19.6, .9, .5, .6, '6a4a30', tapa='7a5838'); choca(4.2, 19.6, .9, .6, .5)
def patio():
    for i, x in enumerate((6.55, 13.5)):
        with contra('h', 3, x): w, h = med('galeria'); _base[0] = .4; caja(x, .4, 3.3, 6.9, h, .12, 'b8a684', lados='td'); pinta('galeria', (x - w / 2, .4, 3.365), (1, 0, 0))
    en('fijo'); tubo((5.6, 0, 12.6), (5.6, .85, 12.6), .85, .85, 'ladrillo', 12); tubo((5.6, .85, 12.6), (5.6, .98, 12.6), .95, .95, '8a867e', 12, '16181c'); [tubo((5.6, .98, 12.6 + a), (5.6, 2.4, 12.6 + a), .05, .05, '34363c', 6) for a in (-.8, .8)]; tubo((5.6, 2.35, 11.8), (5.6, 2.35, 13.4), .05, .05, '34363c', 6); choca(5.6, 12.6, 1.8, 1.8, 1.0)
    caja(13.8, 0, 12.6, 1.4, .4, 1.4, 'ladrillo', tapa='4a3a2a'); tubo((13.8, .4, 12.6), (13.8, 1.8, 12.6), .12, .09, '5a4430', 6); choca(13.8, 12.6, 1.4, 1.4, 1.0); q = np.random.default_rng(5)
    for i in range(16): a, r = i * 2.4, q.uniform(.1, .8); en('fijo'); bola((13.8 + math.cos(a) * r, 2.1 + q.uniform(-.3, .7), 12.6 + math.sin(a) * r), q.uniform(.3, .5), ('3e5e30', '4c7038', '34502c')[i % 3], 4, 6)
    [bola((13.8 + a, 2.1 + b, 13.3 + c), .07, 'd88a30', 3, 5) for a, b, c in ((.1, .1, 0), (-.4, .4, -.1), (.5, -.1, -.2), (.3, .5, -.1))]
    # la campana vieja, en su armazón de madera
    for x in (8.6, 12.2): caja(x, 0, 7.6, .3, 4.0, .3, NOG); caja(x, 0, 7.6, .5, .16, 1.6, '5a5650'); [caja(x, .1, 7.6 + s * .42, .16, 1.5, .16, NOG, incl=s * -24) for s in (-1, 1)]; choca(x, 7.6, .5, 1.5, 2.6)
    caja(10.4, 3.95, 7.6, 4.2, .34, .4, NOG, tapa='7a5236')
    en('campana'); BR, BR2 = '7a6c40', '8c7c4c'; Q = [(.10, 0.), (.38, -.12), (.52, -.40), (.58, -.95), (.72, -1.35), (.86, -1.52)]
    for (r0, y0), (r1, y1) in zip(Q, Q[1:]): tubo((0, y1, 0), (0, y0, 0), r1, r0, BR if y0 > -.9 else BR2, 14, tapas=y0 == 0)
    tubo((0, -1.0, 0), (0, -1.66, 0), .05, .11, '3a3834', 7); caja(0, 0, 0, .7, .14, .16, NOG)
    en('soga'); tubo((0, -2.5, 0), (0, 0, 0), .03, .03, 'c4b082', 6); caja(0, -2.62, 0, .1, .2, .1, 'd4c090'); en('fijo')
def planta_png():
    K = 40; A, B_ = TX * K, TZ * K; m = np.zeros((B_, A), bool); al = np.zeros((B_, A)); c = lambda v: int(round(v * K))
    for x0, z0, x1, z1 in solido: x0, x1, z0, z1 = min(x0, x1), max(x0, x1), min(z0, z1), max(z0, z1); m[max(0, c(z0)):max(0, c(z1)), max(0, c(x0)):max(0, c(x1))] = True
    fuera = np.ones_like(m); [fuera.__setitem__((slice(c(z0), c(z1)), slice(c(x0), c(x1))), False) for x0, z0, x1, z1 in CUARTOS.values()]; m |= fuera
    for x0, z0, x1, z1, h in CHOCA: s = al[max(0, c(z0)):c(z1), max(0, c(x0)):c(x1)]; np.maximum(s, h, out=s)
    d = lambda q: ndimage.distance_transform_edt(~q) / K; ve, pisa = d(m), d(m | (al > .1)); r = np.stack([np.clip(ve / 2, 0, 1), np.clip(al / 2.6, 0, 1), np.clip(pisa, 0, 1)], -1)[1::2, 1::2]; Image.fromarray((r * 255).round().astype('u1')).save(f'{RAIZ}/arte/igl-planta.png')

bpy.ops.wm.read_factory_settings(use_empty=True); pisos(); paredes(); nave(); sacristia(); patio(); planta_png(); arte.guarda()
for n, L in PIEZAS.items(): objeto(n, L)
exporta('iglesia'); json.dump({'cuartos': CUARTOS, 'muros': MUROS, 'puertas': PUERTAS, 'ventanas': VENTANAS, 'columnas': COLUMNAS}, open(f'{RAIZ}/datos/iglesia.json', 'w'))
