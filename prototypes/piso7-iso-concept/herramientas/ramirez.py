# PROTOTYPE - NOT FOR PRODUCTION
"""Ramírez mutado: en cuatro patas, con los codos y las rodillas más altos que el lomo, el uniforme roto, la calavera larga con la mandíbula abierta y el bulto con ojos en la espalda.
Volúmenes con huesos, en píxeles (26 por metro), x adelante, z arriba.   python herramientas/ramirez.py"""
import math
import numpy as np
import vecinos as V
from vecinos import P, A, pasa, S
PI, PS, PO = '98a68e', '6f7865', '454c40'; UN, US, AM = '34456e', '222c48', 'd9b24c'; CA, CS, CL = 'b8605a', '7a3440', 'e09a8a'; OJ = '3cff70'
PATAS = ('manoc', 'manol', 'patac', 'patal'); L1, L2 = {'mano': 10.5, 'pata': 11.}, {'mano': 13.5, 'pata': 12.5}
HUESOS = ['tronco', 'cadera', 'cabeza', 'mandi', 'bulto'] + [p + k for p in PATAS for k in '12']
R = np.random.default_rng(12)
def cuerpo():
    m = V.M(); h = lambda c, r, k, b='tronco', n=8: m.huevo(c, r, b, k, 'torso', n)
    h((3.4, 0, .2), (5.4, 4.5, 3.9), UN); h((-1.6, 0, .2), (4.4, 3.5, 3.2), US); h((5.6, 0, -1.3), (3.6, 3.6, 2.6), PS); m.caja((4.6, 0, 3.5), (1.7, 3., .5), 'tronco', AM, 'torso'); h((7.6, 0, 1.6), (2.4, 3.3, 2.4), PI)
    for i in range(5): h((2.6 - i * 1.9, 0, 3.3 - i * .28), (.8, .7, 1.), PI, n=5) # el espinazo que asoma
    for s in (-1, 1): [m.tubo((4. - i * 1.7, s * 3.2, .6), (4.4 - i * 1.7, s * 2.6, -2.2), .55, .3, 'tronco', PI, 'torso', m=5) for i in range(4)]; m.tubo((-1.5, s * 2.8, -.6), (-2.6, s * 3.6, -4.6), 1.2, .15, 'tronco', US, 'torso', m=5)
    h((-1.4, 0, 0), (4., 3.8, 3.3), US, 'cadera'); h((-3.6, 0, -.4), (2.6, 3.2, 2.7), '2a3450', 'cadera')
    c = 'cabeza'; m.tubo((-3., 0, -.6), (.6, 0, 0), 1.8, 1.7, c, PS, 'cabeza', m=8); h((2.2, 0, 1.), (3.7, 2.5, 2.7), PI, c); h((-.4, 0, 1.6), (3., 2.4, 2.4), PI, c); h((5.2, 0, 0), (2.4, 1.6, 1.5), PS, c); h((3.4, 0, 2.7), (1.6, 1.8, .8), 'b4c0a6', c, 6)
    for s in (-1, 1): h((4.4, s * 1.55, 1.3), (1., .75, .8), '14160f', c, 6); h((4.9, s * 1.7, 1.35), (.62, .5, .52), OJ, c, 6)
    for i in range(5): [m.tubo((3.8 + i * .75, s * (1.35 - i * .16), -.7), (3.9 + i * .75, s * (1.4 - i * .16), -2.2), .3, .08, c, 'e0dcc0', 'cabeza', m=4) for s in (-1, 1)]
    for s in (-1, 1): # la mandíbula, partida en dos
        m.tubo((0, s * 1.2, 0), (5.2, s * 1.9, -.6), 1.2, .6, 'mandi', PS, 'cabeza', m=7); m.tubo((.4, s * .6, .2), (4.6, s * 1.2, -.1), .8, .5, 'mandi', '8a3438', 'cabeza', m=6)
        for i in range(4): m.tubo((1.6 + i * 1.1, s * 1.7, .2), (1.7 + i * 1.1, s * 1.75, 1.6), .28, .08, 'mandi', 'e0dcc0', 'cabeza', m=4)
    for i, (p, s) in enumerate(((p, s) for p in ('mano', 'pata') for s in 'cl')):
        a, b = L1[p], L2[p]; n = p + s; g = 1.9 if p == 'mano' else 2.3; k = UN if p == 'mano' else '2a3450'
        m.tubo((0, 0, .4), (0, 0, -a * .55), g + .5, g, n + '1', k, 'torso', m=7); m.tubo((0, 0, -a * .5), (0, 0, -a), g * .72, g * .62, n + '1', PI, 'torso', m=7); [m.tubo((0, 0, -a * .5), (math.cos(w) * 1.6, math.sin(w) * 1.6, -a * .75), .7, .1, n + '1', US, 'torso', m=4) for w in (0, 2.1, 4.2)]
        m.huevo((0, 0, 0), g * .72, n + '2', PI, 'torso', 6); m.tubo((0, 0, 0), (0, 0, -b * .55), g * .58, g * .8, n + '2', PI if p == 'mano' else PS, 'torso', m=7); m.tubo((0, 0, -b * .5), (0, 0, -b + 1.), g * .8, .75, n + '2', PS, 'torso', m=7)
        m.huevo((.8, 0, -b + 1.), (1.9, 1.7, .9), n + '2', PI, 'torso', 6)
        for w in (-.75, -.25, .25, .75): m.tubo((1.4, w * 1.4, -b + 1.1), (4.4, w * 3., -b + .9), .5, .3, n + '2', PI, 'torso', m=5); m.tubo((4.3, w * 3., -b + 1.), (5.7, w * 3.7, -b + .1), .34, .05, n + '2', '2a2a20', 'torso', m=4)
    return m
def bulto(roto=False):
    m = V.M(); h = lambda c, r, k, n=7: m.huevo(c, r, 'bulto', k, 'espalda', n)
    if roto:
        h((0, 0, .2), (4., 3.4, 1.3), CS); h((.3, 0, .8), (2.9, 2.4, 1.), '3a141c')
        for i in range(9): w = i / 9 * math.tau; m.tubo((math.cos(w) * 3., math.sin(w) * 2.6, .4), (math.cos(w) * 5.2, math.sin(w) * 4.6, 1.6 - 2.4 * R.random()), 1., .2, 'bulto', (CA, CS, CL)[i % 3], 'espalda', m=5)
        return m
    h((0, 0, 2.), (4.6, 4., 3.8), CA); h((-2.4, 1., 1.6), (3., 2.8, 2.8), CS); h((2.2, -1., 3.2), (2.8, 2.6, 2.6), CL); h((.2, 1.8, 4.4), (2.2, 2., 2.), CA); h((-1.6, -1.8, 3.8), (2.2, 2., 2.), CL)
    for x, y, z, r in ((2.6, -2.8, 4.6, .95), (.4, 3.2, 5.2, .8), (-2.2, -3.2, 4.8, .7), (3.9, .6, 4.4, .7), (-.4, 0, 6.2, .9)): h((x * .93, y * .93, z * .95), r + .45, '2a0e14', 6); h((x, y, z), r, OJ, 6)
    for x, y, z in ((-3.6, 2.8, 3.2), (1.8, 3.4, 2.6), (-.6, -4., 2.4), (3.6, -2.6, 2.), (-3.8, -1., 3.6)): h((x, y, z), .7, '9ae06a', 5)
    return m
def T(pos, ry=0., rz=0., rx=0.): M = np.eye(4); M[:3, :3] = P.rot('z', rz) @ P.rot('y', ry) @ P.rot('x', rx); M[:3, 3] = pos; return M
# x, z: el lomo; inc: baja la cabeza (positivo); cab, cabg: la cabeza; man: cuánto abre la boca; de cada pata (a b: las manos; c d: las patas): x, y (hacia afuera), z
BASE = dict(x=0., y=0., z=12.5, inc=4., lad=0., cad=0., cab=6., cabg=0., cx=9.4, cz=1.6, man=16., bul=0., ax=13., ay=8., az=0., bx=11., by=8., bz=0., cx_=-11., cy_=8.5, cz_=0., dx=-9., dy=8.5, dz=0., codo=1.)
def huesos(p):
    p = {**BASE, **p}; t = T((p['x'], p['y'], p['z']), p['inc'], 0, p['lad']); w = lambda M, q: (M @ np.array((*q, 1.)))[:3]; O = {'tronco': t}; O['cadera'] = T(w(t, (-5., 0, 0)), p['inc'] + p['cad'], 0, p['lad'] * .5)
    O['cabeza'] = T(w(t, (p['cx'], 0, p['cz'])), p['inc'] * .4 + p['cab'], p['cabg'], p['lad']); O['mandi'] = O['cabeza'] @ T((1.6, 0, -1.4), p['man']); O['bulto'] = t @ T((-.6, 0, 2.6 + p['bul']), 4 * p['bul'])
    for n, k, s in (('manoc', 'a', -1), ('manol', 'b', 1), ('patac', 'c', -1), ('patal', 'd', 1)):
        d = n[:4]; e = '_' if k == 'c' else ''; de = 'tronco' if d == 'mano' else 'cadera'; a = w(O[de], (5.4 if d == 'mano' else -2., s * 3.4, .6)); pie = np.array((p[k + 'x' + e], s * p[k + 'y' + e], p[k + 'z' + e])); arr = np.array((-.35 if d == 'mano' else .45, s * .75, 1.25 * p['codo']))
        r, pie = P.palanca(a, pie, L1[d], L2[d], arr); fr = np.array((1., s * .25, .15)); O[n + '1'] = T((0, 0, 0)); O[n + '1'][:3, :3] = P.apunta(r - a, fr); O[n + '1'][:3, 3] = a; O[n + '2'] = T((0, 0, 0)); O[n + '2'][:3, :3] = P.apunta(pie - r, fr); O[n + '2'][:3, 3] = r
    return O
def pisa(u, d, A_, sube):
    u %= 1.
    if u < d: return A_ - 2 * A_ * u / d, 0.
    v = (u - d) / (1 - d); e = v * v * (3 - 2 * v); return -A_ + 2 * A_ * e, sube * math.sin(math.pi * v)
def anda(d, A_, sube, vaiven, **k):
    def f(t):
        q = {**BASE, **k}; r = {**q}
        for i, (n, fa) in enumerate((('a', 0.), ('b', .5), ('c', .55), ('d', .05))): e = '_' if n == 'c' else ''; x, z = pisa(t + fa, d, A_, sube); r[n + 'x' + e] = q[n + 'x' + e] + x; r[n + 'z' + e] = z
        r['z'] += vaiven * S(t, 2, .1); r['inc'] += vaiven * 1.6 * S(t, 2, .3); r['lad'] = 5 * S(t); r['cabg'] = 7 * S(t, 1, .2); r['bul'] = .5 * S(t, 2); return r
    return f
cl = lambda l: (lambda t: pasa.curva([(0, {**BASE, **l[0][1]})] + l[1:], t)); PARADO = dict(z=20., inc=-52., cab=44., cx=10., cz=2., man=34., cad=30., cx_=-6., dx=-3., cy_=6., dy=6., codo=.3)
AGA = {**BASE, **PARADO, 'x': 1., 'ax': 13., 'bx': 13., 'az': 27., 'bz': 27., 'ay': 3.4, 'by': 3.4}; ENC = {**BASE, 'z': 25., 'x': 2., 'inc': -30., 'cab': 40., 'man': 40., 'ax': 11., 'bx': 11., 'ay': 4., 'by': 4., 'az': 26., 'bz': 26., 'cx_': 4., 'dx': 4., 'cy_': 4.4, 'dy': 4.4, 'cz_': 12., 'dz': 12., 'codo': .5}
HUN = dict(z=9.2, inc=12., cab=14., man=6.)
ANIM = {
    'quieto': (1.8, 12, 1, lambda t: {**BASE, 'z': 12.2 + .5 * S(t), 'cabg': 12 * S(t, 1, .2), 'man': 18 + 7 * S(t, 2), 'bul': .6 * S(t, 2), 'cab': 6 + 3 * S(t, 2, .1)}), 'camina': (.8, 22, 1, anda(.62, 6., 4.6, .5)), 'corre': (.46, 28, 1, anda(.45, 9., 6.5, 1.1, inc=7., cab=0., man=26., z=11.5)),
    'acecha': (.7, 20, 1, lambda t: {**BASE, 'z': 8.8 + .3 * S(t, 3), 'inc': 10, 'cab': -4, 'man': 30 + 5 * S(t, 3), 'x': -2.5, 'bul': .5 * S(t, 3)}),
    'ataca': (1., 24, 0, cl([(0, {}), (.3, {'z': 13., 'x': -4., 'inc': -26., 'cab': 26., 'man': 40., 'ax': 2., 'az': 24., 'ay': 12.}), (.4, {'x': -4.5, 'az': 26., 'inc': -30.}), (.5, {'x': 6., 'z': 13., 'inc': 6., 'cab': 0., 'ax': 23., 'az': 11., 'ay': 0., 'man': 26.}), (.6, {'x': 6., 'ax': 19., 'az': 2., 'ay': -4., 'inc': 12.}), (1., {**BASE})])),
    'salta': (.42, 26, 0, cl([(0, {'z': 9., 'inc': 6.}), (.16, {'z': 18., 'inc': -34., 'cab': 34., 'man': 42., 'ax': 13., 'bx': 13., 'az': 22., 'bz': 22., 'cx_': -13., 'dx': -13.}), (.42, {**AGA})])),
    'agarra': (.56, 24, 1, lambda t: {**AGA, 'z': 20 + .6 * S(t, 2), 'cab': 44 + 12 * S(t), 'man': 30 + 22 * max(0, S(t)), 'lad': 7 * S(t, 1, .3), 'x': 1 + 1. * S(t, 1, .1), 'cabg': 8 * S(t, 1, .4)}), 'encima': (.56, 24, 1, lambda t: {**ENC, 'cab': 40 + 14 * S(t), 'man': 30 + 24 * max(0, S(t)), 'lad': 9 * S(t, 1, .3), 'z': 25 + .7 * S(t, 2)}),
    'cae': (.5, 26, 0, cl([(0, {'z': 15., 'inc': 4., 'man': 40., 'ax': 15., 'bx': 15., 'az': 5., 'bz': 5., 'cz_': 5., 'dz': 5., 'ay': 11., 'by': 11.}), (.1, {'z': 6.5, 'az': 0., 'bz': 0., 'cz_': 0., 'dz': 0., 'inc': 6.}), (.5, {**BASE})])),
    'golpeado': (.36, 26, 0, cl([(0, {}), (.07, {'x': -4., 'z': 9.6, 'inc': -8., 'cab': -14., 'cabg': 34., 'lad': 14., 'man': 44.}), (.36, {**BASE})])),
    'empujado': (.6, 26, 0, cl([(0, {}), (.1, {'x': -3., 'z': 11., 'inc': -24., 'cab': -20., 'man': 46., 'ax': 6., 'bx': 5., 'az': 9., 'bz': 7.}), (.3, {'x': -5., 'z': 8., 'inc': -8., 'cab': 6., 'az': 0., 'bz': 0., 'ax': 9., 'bx': 8.}), (.6, {**BASE})])),
    'descoloca': (1., 18, 1, lambda t: {**BASE, 'z': 7.4 + .5 * S(t, 2), 'lad': 11 + 5 * S(t), 'inc': 14, 'cab': 18, 'cabg': 26 * S(t, 2), 'man': 34, 'ax': 15, 'ay': 11, 'dx': -14, 'dy': 11}), 'rendido': (1.4, 16, 1, lambda t: {**BASE, 'z': 5.6 + .5 * S(t), 'inc': 10, 'cab': 24 + 4 * S(t), 'man': 26 + 8 * S(t), 'lad': 7, 'ax': 16, 'bx': 13, 'ay': 11, 'by': 10, 'cx_': -14, 'dx': -13, 'bul': 1.1 * S(t, 3)}),
    'muere': (1.1, 24, 0, cl([(0, {'z': 6.}), (.14, {'z': 13., 'inc': -34., 'cab': -30., 'man': 56., 'ax': 12., 'bx': 11., 'az': 12., 'bz': 14.}), (.45, {'z': 8., 'inc': -4., 'lad': 20., 'az': 2., 'bz': 3.}), (.72, {'z': 4.4, 'inc': 2., 'lad': 34., 'cab': 22., 'cabg': 24., 'man': 40., 'ax': 17., 'ay': 11., 'az': 0., 'bx': 15., 'by': 9., 'bz': 0., 'cx_': -16., 'dx': -15.}), (1.1, {'z': 4.2, 'lad': 36.})])),
}
if __name__ == '__main__':
    V.COL.clear(); pasa.limpia(); ar = pasa.esqueleto('ramirez', HUESOS)
    for n, m in (('cuerpo', cuerpo()), ('bulto', bulto()), ('roto', bulto(True))): pasa.cuerpo(n, ar, np.concatenate(m.V), m.F, m.H, [V.COL[i] for i in m.M])
    for n, (d, fps, rep, f) in ANIM.items(): k = round(d * fps); pasa.anima(ar, n, [huesos(f(i / k * (1 if rep else d))) for i in range(k + 1)], k / d)
    pasa.guarda('ramirez')
