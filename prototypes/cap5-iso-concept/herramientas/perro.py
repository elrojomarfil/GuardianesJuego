# PROTOTYPE - NOT FOR PRODUCTION
"""El perro: color chocolate, callejero, de pelo largo; el lomo al muslo y la cabeza a la cadera, como lo pidió Cris. Volúmenes con huesos, en píxeles (26 por metro), x adelante, z arriba.
    python herramientas/perro.py"""
import math
import numpy as np
import vecinos as V
from vecinos import pasa
S = lambda t, k=1, f=0: math.sin((t * k + f) * math.tau)
CH, OS, CL, LO, NE = '74462a', '4a2b1a', '98623c', '573420', '140e0a'
HUESOS = ['tronco', 'cabeza', 'cola', 'lengua'] + [p + s for p in ('mano', 'pata') for s in ('c1', 'c2', 'l1', 'l2')]
HI = 13.2 # alto del lomo
R0 = np.random.default_rng(4)
def cuerpo():
    m = V.M(); h = lambda c, r, k, b='tronco', n=8: m.huevo(c, r, b, k, 'torso', n)
    h((5.6, 0, 0), (4.4, 3.5, 4.2), CH); h((0, 0, .3), (6., 3.2, 3.3), CH); h((-6., 0, .4), (4., 3.1, 3.5), CH); h((-.4, 0, 2.2), (8.6, 2.4, 1.7), LO); h((8.6, 0, 1.8), (2.6, 2.7, 3.2), LO); h((7.4, 0, -2.2), (2.6, 2.4, 2.4), CL)
    for i in range(26): # los mechones del lomo y de la panza
        x = -8 + 17 * i / 25; s = (-1, 1)[i % 2]; m.tubo((x, s * 2.6, .6), (x - 1.8, s * 3.5, -3. - (i % 3) * .5), .95, .22, 'tronco', (CH, LO, CL, OS)[i % 4], 'torso', True, 1., m=5)
        i % 2 == 0 and m.tubo((x + 1, s * .8, 3.2), (x - 1.5, s * 1.3, 4.3), .8, .15, 'tronco', LO, 'torso', True, 1., m=5)
    c = 'cabeza'; h((1.6, 0, 1.4), (3.1, 2.7, 2.7), CH, c); h((4.6, 0, .5), (2.7, 1.45, 1.35), CH, c); h((6.9, 0, 1.), (.65, .75, .6), NE, c, 6); h((.2, 0, 3.), (2.4, 2.2, 1.3), LO, c); h((-.6, 0, -.6), (2.5, 2.4, 2.6), LO, c); h((4.4, 0, -.7), (2., 1.1, .6), OS, c, 6)
    for s in (-1, 1): h((3.3, s * 1.5, 2.1), (.5, .45, .5), 'd89a3a', c, 6); h((3.6, s * 1.62, 2.1), (.26, .26, .3), NE, c, 5); m.tubo((.4, s * 2.1, 3.2), (-.2, s * 3.5, -.4), 1.3, .7, c, LO, 'cabeza', True, 1., m=6)
    h((6.2, 0, -.9), (1.3, .55, .22), 'b85a5e', 'lengua', 6)
    for i in range(7): t = i / 6; h((-2.2 * i * .62, 0, 0), (1.5, 1.2 + .5 * math.sin(math.pi * t), 1.2 + .7 * math.sin(math.pi * t)), LO if i % 2 else CH, 'cola', 6); i > 1 and m.tubo((-2.2 * i * .62, 0, -.6), (-2.2 * i * .62 - 1.2, 0, -2.8), .8, .15, 'cola', OS, 'torso', True, 1., m=5)
    for p, l1, l2, g in (('mano', 5.6, 6.2, 1.5), ('pata', 5.8, 6.4, 1.9)):
        for s in 'cl': k = CH if s == 'c' else CH; m.tubo((0, 0, 0), (0, 0, -l1), g + .5, g * .72, p + s + '1', k, 'torso', m=7); m.tubo((0, 0, 0), (0, 0, -l2 + .8), g * .74, .85, p + s + '2', k, 'torso', m=7); m.huevo((.7, 0, -l2 + .75), (1.5, 1.05, .8), p + s + '2', 'a8714a', 'torso', 6); m.tubo((-.6, 0, -.4), (-1.9, 0, -2.6), .7, .12, p + s + '2', OS, 'torso', m=5)
    return m
def T(pos, ry=0., rz=0.):
    """ry: baja la nariz si es positivo; rz: gira hacia un costado."""
    a, b = math.radians(ry), math.radians(rz); Y = np.array(((math.cos(a), 0, math.sin(a)), (0, 1, 0), (-math.sin(a), 0, math.cos(a)))); Z = np.array(((math.cos(b), -math.sin(b), 0), (math.sin(b), math.cos(b), 0), (0, 0, 1))); M = np.eye(4); M[:3, :3] = Z @ Y; M[:3, 3] = pos; return M
BASE = dict(z=0., x=0., inc=0., cab=0., cabg=0., cx=8.9, cz=5.4, cola=-20., colag=0., pies=[(0, 0), (0, 0), (0, 0), (0, 0)], lengua=0.)
def huesos(p):
    p = {**BASE, **p}; t = T((p['x'], 0, HI + p['z']), p['inc']); O = {'tronco': t}; w = lambda q: (t @ np.array((*q, 1.)))[:3]; O['cabeza'] = T(w((p['cx'], 0, p['cz'])), p['cab'], p['cabg']); O['lengua'] = O['cabeza'] if p['lengua'] else O['cabeza'] @ T((-3., 0, .6)); O['cola'] = T(w((-9., 0, 2.2)), p['cola'] + p['inc'], p['colag'])
    for i, (n, x, y, l1, l2, lado) in enumerate((('manoc', 6.2, -2., 5.6, 6.2, 1), ('manol', 6.2, 2., 5.6, 6.2, 1), ('patac', -6.4, -2., 5.8, 6.4, -1), ('patal', -6.4, 2., 5.8, 6.4, -1))):
        a = w((x, y, -1.4 if i < 2 else -.6)); fx, fz = p['pies'][i]; pie = np.array((x + (0 if i < 2 else -.8) + fx, y, fz)); d = pie - a; r = min(l1 + l2 - .05, math.hypot(d[0], d[2])); u = math.atan2(-d[0], -d[2]); q = math.acos(np.clip((l1 * l1 + r * r - l2 * l2) / (2 * l1 * r), -1, 1)) * lado; ang = u + q
        k = a + np.array((-math.sin(ang), 0, -math.cos(ang))) * l1; e = pie - k; O[n + '1'] = T(a, math.degrees(ang)); O[n + '2'] = T(k, math.degrees(math.atan2(-e[0], -e[2])))
    return O
def pata(u, d, A, sube): # de arte/cap5.px.js: la que pisa va para atrás pareja, la otra vuelve por el aire
    u %= 1.
    if u < d: return (A - 2 * A * u / d, 0.)
    v = (u - d) / (1 - d); e = v * v * (3 - 2 * v); return (-A + 2 * A * e, sube * math.sin(math.pi * min(1, v * 1.15)))
def anda(fases, d, A, sube, **k): return lambda t: {**k, 'pies': [pata(t + f, d, A, sube) for f in fases], 'z': k.get('z', 0) + .35 * S(t, 2), 'cab': k.get('cab', 0) + 2 * S(t, 2, .2), 'colag': 14 * S(t), 'inc': k.get('inc', 0) + 1.2 * S(t, 2, .1)}
def galope(t):
    e = S(t); return {'pies': [(7.5 * S(t, 1, .02) + 1, max(0, 5 * S(t, 1, .27))), (7.5 * S(t, 1, -.08) + 1, max(0, 5 * S(t, 1, .17))), (7.5 * S(t, 1, .52) + 1, max(0, 4.4 * S(t, 1, .77))), (7.5 * S(t, 1, .42) + 1, max(0, 4.4 * S(t, 1, .67)))], 'z': 1. + 1.6 * S(t, 1, .1), 'inc': 7 * S(t, 1, .32), 'cab': 4 - 6 * S(t, 1, .3), 'cx': 10., 'cz': 3.6, 'cola': 6 + 16 * S(t, 1, .2), 'lengua': 1}
SENT = dict(inc=-34, z=-3.6, x=-1.2, cab=2, cx=8.4, cz=6., cola=34, pies=[(-1.6, 0), (-1.6, 0), (3.4, 0), (3.4, 0)])
BRAVO = dict(z=-1.2, inc=5, cab=6, cx=10., cz=2., cola=-34, pies=[(2., 0), (1.2, 0), (-1.6, 0), (-2.4, 0)])
ANIM = {'quieto': (1.2, 16, lambda t: {'z': -.25 * S(t), 'cab': 3 * S(t), 'cabg': 8 * S(t, 1, .3), 'colag': 22 * S(t, 2), 'lengua': 1}), 'camina': (.72, 24, anda((0, .5, .75, .25), .62, 4.4, 2.6)), 'trota': (.44, 24, anda((0, .5, .5, 0), .5, 5.4, 3.6, cab=2, lengua=1)), 'corre': (.36, 30, galope),
    'sentado': (1.6, 14, lambda t: {**SENT, 'cab': 2 + 3 * S(t), 'cabg': 12 * S(t, 1, .2), 'colag': 26 * S(t, 2), 'lengua': 1}), 'torea': (.5, 24, lambda t: (lambda k: {**BRAVO, 'cab': 6 - 26 * k, 'x': 1.6 * k, 'z': -1.2 + .7 * k, 'lengua': k > .4, 'colag': 8 * S(t, 2)})(max(0., S(t)))), 'grune': (.8, 16, lambda t: {**BRAVO, 'cabg': 3 * S(t, 6), 'x': -.6}),
    'muerde': (.6, 24, lambda t: (lambda k: {**BRAVO, 'x': 5. * k, 'z': -1. + 3.4 * math.sin(math.pi * min(1, t * 2)), 'inc': 5 - 26 * math.sin(math.pi * min(1, t * 2)), 'cab': -14 * k, 'cabg': 24 * S(t, 4) * (t > .4), 'pies': [(5 * k, 4 * k), (4 * k, 3.4 * k), (-2.4, 0), (-3., 0)]})(math.sin(math.pi * min(1, t * 1.05)))), 'mimo': (1.3, 16, lambda t: {**SENT, 'cab': -16 + 5 * S(t, 2), 'cabg': 7 * S(t, 2, .2), 'colag': 34 * S(t, 4), 'x': -1.2 + .5 * S(t, 2), 'lengua': 1}), 'huele': (.8, 20, lambda t: {**anda((0, .5, .75, .25), .62, 4.4, 2.6)(t), 'z': -.8, 'inc': 9, 'cab': 34 + 5 * S(t, 3), 'cabg': 10 * S(t), 'cx': 9.6, 'cz': 1., 'colag': 18 * S(t, 2)}), 'cae': (.75, 24, lambda t: (lambda k: {'z': -3.6 * k, 'x': -4. * k, 'inc': -10 * k, 'cab': 16 * k, 'cola': -40, 'pies': [(3. * k, 0), (2. * k, 0), (3. * k, 0), (2. * k, 0)]})(math.sin(math.pi * min(1, t * 1.05)))),
    'escarba': (.4, 24, lambda t: {'z': -2., 'inc': 14, 'cab': 40, 'cx': 9.4, 'cz': .6, 'cola': -30, 'colag': 20 * S(t), 'pies': [(3 + 2.6 * S(t), 1.6 + 1.6 * S(t, 1, .25)), (3 - 2.6 * S(t), 1.6 - 1.6 * S(t, 1, .25)), (-1, 0), (-1, 0)]})}
if __name__ == '__main__':
    V.COL.clear(); pasa.limpia(); ar = pasa.esqueleto('perro', HUESOS); m = cuerpo(); pasa.cuerpo('cuerpo', ar, np.concatenate(m.V), m.F, m.H, [V.COL[i] for i in m.M])
    for n, (d, fps, f) in ANIM.items(): k = max(2, round(d * fps)); pasa.anima(ar, n, [huesos(f(i / k)) for i in range(k + 1)], k / d)
    pasa.guarda('perro')
