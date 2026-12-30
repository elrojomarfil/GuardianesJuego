# PROTOTYPE - NOT FOR PRODUCTION
"""El caballo de Tunuyán (Manso, el bayo) y el zaino, en 3D de verdad. Las medidas, los colores y los pasos son los de arte/caballo.px.js, que los
armaba con volúmenes para dibujarlos de costado; acá esos volúmenes son un cuerpo liso con sus huesos.
    python herramientas/caballo.py"""
import math, os, sys
import numpy as np
AQUI = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, AQUI)
import pasa

TAU = math.tau; S1 = lambda t, k=1, f=0: math.sin((t * k + f) * TAU); mez = lambda a, b, k: a + (b - a) * k; topa = lambda x, a, b: max(a, min(b, x)); suave = lambda k: k * k * (3 - 2 * k)
hexa = lambda h: np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)]) / 255
BAYO = {'cuero': 'd2a262', 'media': 'dccaa6', 'crin': 'a4683a', 'vaso': '54483c', 'morro': '7c5a44', 'mandil': '962f2a', 'hueso': 'e4d6b6', 'suela': 'a4643a', 'correa': '5e3c28', 'fierro': 'b0aaa0', 'ojo': '140e0a', 'lista': 'f2e6cc'}
ZAINO = {**BAYO, 'cuero': '6a442c', 'media': '2e201a', 'crin': '2a1e1a', 'morro': '3a2820', 'vaso': '241c18'}
MANO, PATA = (10.6, 9.6), (9.6, 11., 9.4)

def garron(d):
    a, b = 0., 1.5
    def m(f):
        p = [(.42 + f * .75, PATA[0]), (-.62 - f * .62, PATA[1]), (.06 + f * .5, PATA[2])]; return p, (sum(math.sin(q) * l for q, l in p), sum(-math.cos(q) * l for q, l in p))
    for _ in range(16):
        f = (a + b) / 2
        if math.hypot(*m(f)[1]) > d: a = f
        else: b = f
    return m((a + b) / 2)

def huesos(p):
    """Cada hueso: (desde, hasta, su costado), con x adelante, y arriba, z a la derecha del caballo."""
    inc = p.get('inc', 0.); ci, si = math.cos(inc), math.sin(inc); by, bx = 29 + p.get('sube', 0.), p.get('x', 0.)
    W = lambda x, y, z=0.: np.array((bx + x * ci - y * si, by + x * si + y * ci, z)); L = np.array((0, 0, 1.)); H = {'tronco': (W(0, 0), W(10, 0), L)}
    for i, f in enumerate(p['pie']):
        n = ('manol', 'manoc', 'patal', 'patac')[i]; mano = i < 2; z = (1 if i % 2 else -1) * (3.6 if mano else 4.); w = lambda q: np.array((q[0], q[1], z)); r = p.get('aire'); cu = f[2] if len(f) > 2 else 0.
        J0 = W(9.5, -5.5) if mano else W(-13, 1.2); pie = [J0[0] + f[0] * ci - f[1] * si, J0[1] + f[0] * si + f[1] * ci] if r and r[i] else [f[0] + bx, f[1]]
        J = (J0[0] + topa((pie[0] - J0[0]) * .28, -3, 4), J0[1] + topa((pie[0] - J0[0]) * .04, 0, 1)) if mano else (J0[0], J0[1])
        nudo = [pie[0] + 4 * math.sin(cu) - 1.7 * math.cos(cu), pie[1] + 4.2 * math.cos(cu) + 1.7 * math.sin(cu)] if cu > 0 else [pie[0] - 1.7 * math.cos(cu) - 4 * math.sin(cu), pie[1] + 4.2 * math.cos(cu) - 1.7 * math.sin(cu)]
        dx, dy = nudo[0] - J[0], nudo[1] - J[1]; d = math.hypot(dx, dy); lim = MANO[0] + MANO[1] - .05 if mano else 28.6
        if d > lim: e = lim / d; ex, ey = dx * (e - 1), dy * (e - 1); nudo = [nudo[0] + ex, nudo[1] + ey]; pie = [pie[0] + ex, pie[1] + ey]; dx *= e; dy *= e; d = lim
        if mano:
            a = math.atan2(dy, dx); k = math.acos(topa((MANO[0] ** 2 + d * d - MANO[1] ** 2) / (2 * MANO[0] * d), -1, 1)); ro = (J[0] + math.cos(a + k) * MANO[0], J[1] + math.sin(a + k) * MANO[0]); H[n + '1'] = (w(J), w(ro), L); H[n + '2'] = (w(ro), w(nudo), L)
        else:
            seg, fin = garron(d); a = math.atan2(dy, dx) - math.atan2(fin[1], fin[0]); q = J
            for k, (an, l) in enumerate(seg): x, y = math.sin(an) * l, -math.cos(an) * l; q2 = (q[0] + x * math.cos(a) - y * math.sin(a), q[1] + x * math.sin(a) + y * math.cos(a)); H[n + str(k + 1)] = (w(q), w(q2), L); q = q2
        H[n + 'v'] = (w(nudo), w(pie), L)
    cl, la = p.get('cuello', .85) + inc, p.get('ladea', 0.); F = lambda d, al, lad: np.array((math.cos(al) * math.cos(lad) * d, math.sin(al) * d, math.sin(lad) * math.cos(al) * d)); lat = lambda a: np.array((-math.sin(a), 0, math.cos(a)))
    base = W(12.5, 3.4); m1 = base + F(9.6, cl - .12, la * .45); nuca = m1 + F(10.4, cl + .12, la); ca = p.get('cabeza', .85) - inc * .4; lc = la * 1.25
    H['cogote1'] = (base, m1, lat(la * .45)); H['cogote2'] = (m1, nuca, lat(la)); H['cabeza'] = (nuca, nuca + F(10, -ca, lc), lat(lc))
    co = p.get('cola', 0.); q = W(-21.6, 5.4); colap = p.get('colap'); colap = -co * .75 if colap is None else colap
    for i in range(4):
        a0 = q.copy()
        for j in range(6): k = (i * 6 + j) / 24; a = mez(-.75 - co * 1.25, colap, suave(min(1, k * 1.7))) + p.get('onda', 0.) * math.sin(p.get('t', 0.) * TAU - k * 3.2) * k; q = q + (math.sin(a) * .98, -math.cos(a) * .98, p.get('abre', 0.) * .04 * math.sin(p.get('t', 0.) * TAU))
        H[f'cola{i}'] = (a0, q.copy(), L)
    return H

def marco(A, B, l): x = (B - A) / np.linalg.norm(B - A); z = l - x * (l @ x); z /= np.linalg.norm(z); T = np.eye(4); T[:3, 0], T[:3, 1], T[:3, 2], T[:3, 3] = x, np.cross(z, x), z, A; return T
GIRA = np.array(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1.))) # de (adelante, arriba, derecha) a (adelante, izquierda, arriba)
PARADO = [(13, 0), (9.2, 0), (-10.5, 0), (-16, 0)]
REPOSO = {'pie': PARADO, 'cuello': .8, 'cabeza': .95}
R0 = huesos(REPOSO); INV = {n: np.linalg.inv(marco(*h)) for n, h in R0.items()}
def pose(p): return {n: GIRA @ marco(*h) @ INV[n] @ GIRA.T for n, h in huesos(p).items()}

# ---------- los pasos ----------
def marcha(t, fase, pisa, largo, alza, corre=(0, 0), cuelga=1.):
    s = []
    for i, f in enumerate(fase):
        u = (t - f + 4) % 1; m = i < 2; x0 = (11 if m else -13.5) + corre[0 if m else 1]; A = largo / 2
        if u < pisa: k = u / pisa; s.append((x0 + A - largo * k, 0, (k - .82) * 2.6 if k > .82 else 0)); continue
        q = (u - pisa) / (1 - pisa); e = suave(topa(q * 1.06, 0, 1)); s.append((x0 - A + largo * e, alza[0 if m else 1] * math.sin(math.pi * q ** .85), cuelga * (1.5 if m else 1.) * math.sin(math.pi * min(1, q * 1.08) ** .62) + .45 * (1 - q) ** 3))
    return s
PASO = dict(fase=(.75, .25, .5, 0), pisa=.62, largo=25, alza=(4.5, 3.5)); TROTE = dict(fase=(0, .5, .5, 0), pisa=.44, largo=25, alza=(9, 6.5)); GALOPE = dict(fase=(.36, .5, 0, .13), pisa=.23, largo=29, alza=(11, 9), corre=(2.5, 2))
def tabla(l): return lambda t: float(np.interp(t * len(l), range(len(l) + 1), [*l, l[0]])) # una lista de valores, uno por cuadro del dibujo de antes
def fila(l): return lambda t: float(np.interp(t * (len(l) - 1), range(len(l)), l))
SM = [[(2, -13, 1.2), (6, -13, 1.3)], [(5, -9, 1.7), (8, -8, 1.8)], [(5, -6, 2.1), (8, -5, 2.2)], [(5, -6, 2.2), (8, -5, 2.3)], [(6, -6, 2.1), (9, -5.5, 2.1)], [(8, -9, 1.5), (11, -8, 1.4)], [(10, -15, .7), (13, -13, .7)], [(7, -19, .2), (11, -18, .2)], [(3, -21, 0), (8, -21, 0)], [(-3, -21, .3), (4, -21, 0)]]
SA = [[(4, -26, 0), (1, -26, 0)], [(-6, -27, .3), (-9, -27, .4)], [(-14, -23, .9), (-17, -21, 1)], [(-14, -20, 1.2), (-17, -18, 1.3)], [(-10, -17, 1.4), (-13, -15, 1.5)], [(-6, -15, 1.4), (-9, -14, 1.5)], [(-5, -14, 1.3), (-9, -13, 1.4)], [(-8, -15, 1.3), (-12, -14, 1.4)], [(-7, -18, 1.1), (-11, -17, 1.2)], [(2, -22, .6), (-2, -22, .7)]]
def salta(t):
    pies = [[fila([q[i][j] for q in g])(t) for j in range(3)] for g in (SM, SA) for i in range(2)]; f = lambda *l: fila(l)(t)
    return {'t': t, 'pie': pies, 'aire': (1, 1, 1, 1), 'inc': f(.2, .46, .44, .3, .14, 0, -.14, -.28, -.32, -.16), 'sube': f(-1, 2, 2, 1, 0, 0, 0, 0, 0, -1), 'cuello': f(.72, .62, .5, .42, .4, .45, .55, .7, .8, .75), 'cabeza': f(.8, .78, .75, .75, .78, .8, .78, .72, .7, .75), 'cola': f(.5, .3, .25, .3, .5, .8, 1.1, 1.4, 1.5, 1.2), 'colap': f(-.3, -.1, 0, -.1, -.4, -.8, -1.3, -1.8, -1.9, -1.3), 'onda': .25}
def encabrita(t):
    k = fila([0, .25, .65, .95, 1, 1, .85, .5, .15, 0])(t); s = 1 + S1(t, 4); suelta = suave(topa(k * 1.6, 0, 1)); a = [(mez(13 - 9.5, 8 + s, suelta), mez(-23.5, -9 + s, suelta), 1.3 * suelta), (mez(9.2 - 9.5, 12 - s, suelta), mez(-23.5, -6 - s, suelta), 1.2 * suelta)]
    return {'t': t, 'x': -5 * k, 'pie': [*a, (-10.5 - .5 * k, 0), (-16 + 1. * k, 0)], 'aire': (1, 1, 0, 0), 'inc': .72 * k, 'sube': 3.5 * k, 'cuello': mez(.8, .72, k), 'cabeza': mez(.95, .75, k), 'cola': .35 * k, 'onda': .4}
def agacha(t): k = fila([0, .15, .45, .75, .95, 1, 1, .94, 1, 1, .95, .75, .45, .2, .05, 0])(t); return {'t': t, 'pie': [(13, 0), (9.5, 0), PARADO[2], PARADO[3]], 'inc': -.05 * k, 'cuello': mez(.8, -.5, k), 'cabeza': mez(.95, 1.18, k), 'cola': .25 * S1(t, 2), 'onda': .3}
def cabecea(t): k = tabla([0, .7, 1, .2, -.5, .6, .9, 0, -.35, -.1])(t); return {'t': t, 'pie': PARADO, 'cuello': .82 + .16 * k, 'cabeza': .93 - .42 * k, 'cola': .35 * S1(t, 2), 'onda': .5}
def mira(t): k = tabla([0, .3, .7, 1, 1, 1, 1, 1, .9, .6, .25, 0])(t); return {'t': t, 'pie': PARADO, 'cuello': .82 + .05 * k, 'cabeza': .93 - .1 * k, 'ladea': .95 * k, 'cola': .3 * k, 'onda': .3}
# nombre: (cuadros, cuadros por segundo, pose)
ANDA = {
    'quieto': (24, 12, lambda t: {'t': t, 'pie': [PARADO[0], PARADO[1], (-17, 0), (-11.5, .8, .6)], 'sube': .7 + .25 * S1(t), 'cuello': .8 + .03 * S1(t), 'cabeza': .95 + .04 * S1(t, 1, .2), 'cola': tabla([0, 0, .1, .5, .75, .45, 0, -.18, -.1, 0, 0, 0])(t), 'onda': .35}),
    'agacha': (32, 12, agacha), 'cabecea': (20, 20, cabecea), 'mira': (24, 11, mira),
    'camina': (24, 22, lambda t: {'t': t, 'pie': marcha(t, **PASO), 'sube': -.7 + .35 * S1(t, 2, .1), 'cuello': .62 + .07 * S1(t, 2, .05), 'cabeza': .92 + .05 * S1(t, 2, .3), 'cola': .08 + .12 * S1(t), 'onda': .28}),
    'trota': (20, 28, lambda t: {'t': t, 'pie': marcha(t, **TROTE), 'sube': -.5 + 1.1 * S1(t, 2, .62), 'cuello': .85 + .02 * S1(t, 2), 'cabeza': .98, 'cola': .4 + .08 * S1(t, 2), 'onda': .3}),
    'galopa': (24, 36, lambda t: {'t': t, 'pie': marcha(t, **GALOPE), 'inc': .085 * S1(t, 1, -.42), 'sube': -1 + 1.6 * S1(t, 1, .42), 'cuello': .6 + .12 * S1(t, 1, -.4), 'cabeza': .62 + .06 * S1(t, 1, -.3), 'cola': 1.05 + .12 * S1(t, 1, .2), 'colap': -1.5, 'onda': .35}),
    'frena': (8, 16, lambda t: {'t': t, 'pie': [(17 + .5 * S1(t), 0), (20 - .5 * S1(t), 0), (-6 + .5 * S1(t), 0), (-2 - .5 * S1(t), 0)], 'inc': .2, 'sube': -4.2 + .3 * S1(t), 'cuello': .98 + .05 * S1(t, 2), 'cabeza': .62, 'cola': .55, 'colap': -.9, 'onda': .5}),
    'encabrita': (18, 20, encabrita), 'salta': (20, 24, salta),
    'gira': (16, 16, lambda t: {'t': t, 'pie': marcha(t, **{**PASO, 'largo': 9, 'alza': (7, 4), 'pisa': .55}), 'cuello': .88, 'cabeza': 1., 'cola': .25, 'onda': .45}), # en el lugar, para doblar parado
}

# ---------- el cuerpo ----------
def volumenes(recado):
    """Cada uno: (desde, hasta, radio, radio, cuánto más angosto de costado, material, hueso)."""
    W = lambda x, y, z=0.: np.array((x, 29. + y, z)); v = []; T = lambda a, b, ra, rb, m='cuero', s=.8, h='tronco': v.append((np.asarray(a, float), np.asarray(b, float), ra, rb, s, m, h))
    T(W(-14.5, 2), W(-6, 1.2), 8.2, 7.9); T(W(-16.5, -.5), W(-13, 1), 6.4, 7.6); T(W(-6, 1.2), W(6.5, -.6), 7.9, 8.8); T(W(6.5, -.6), W(12.5, .4), 8.8, 7.6); T(W(6, 5), W(11.5, 4), 4.5, 5.2, s=.55); T(W(12, 1), W(15.8, 1.6), 7.2, 5.6)
    for i, n in enumerate(('manol', 'manoc', 'patal', 'patac')):
        g = [R0[n + k] for k in ('1', '2', 'v')] if i < 2 else [R0[n + k] for k in ('1', '2', '3', 'v')]; z = g[0][0][2]; media = 'media' if i in (1, 2) else 'cuero'
        if i < 2: T(W(11.5, -.5, z), g[0][0], 5, 3.6, s=.8, h='tronco'); T(*g[0][:2], 3.5, 2.1, s=.9, h=n + '1'); T(g[1][0], g[1][0], 2.35, 2.35, s=1, h=n + '2'); T(*g[1][:2], 1.75, 1.5, s=1, h=n + '2')
        else: T(*g[0][:2], 7, 4.6, s=.62, h=n + '1'); T(*g[1][:2], 4.4, 2.1, s=.8, h=n + '2'); T(g[2][0], g[2][0], 2.4, 2.4, s=1, h=n + '3'); T(*g[2][:2], 2, 1.65, s=1, h=n + '3')
        nu, pi = g[-1][:2]; T(nu, nu, 2., 2., media, 1, n + 'v'); T(nu, mez(nu, pi, .6), 1.6, 1.8, media, 1, n + 'v'); T(pi + (-.6, 1.4, 0), pi + (1.2, 1.2, 0), 2.1, 1.8, 'vaso', 1, n + 'v')
    a, b, _ = R0['cogote1']; c, d, _ = R0['cogote2']; T(a, b, 7.2, 5, s=.55, h='cogote1'); T(c, d, 5, 3.5, s=.6, h='cogote2'); M = marco(*R0['cabeza']); H = lambda u, v, z=0.: (M @ (u, v, z, 1))[:3]
    T(H(0, -.4), H(4.5, -.9), 3.3, 3.5, s=.62, h='cabeza'); T(H(4, -.2), H(12, 0), 2.9, 1.9, s=.72, h='cabeza'); T(H(12, .1), H(14.4, -.3), 2.1, 2, 'morro', .9, 'cabeza')
    for z in (-1.5, 1.5): T(H(-.4, 2.4, z), H(-1.4, 6.4, z * 1.4), 1.3, .55, s=1, h='cabeza'); T(H(4.6, 1.5, z * 1.5), H(4.7, 1.5, z * 1.5), .75, .75, 'ojo', 1, 'cabeza')
    for i in range(14): # la crin, a mechones
        k = i / 13; q = mez(a, b, k * 2) if k < .5 else mez(c, d, k * 2 - 1); n = np.array((-math.sin(.8), math.cos(.8), 0)); t = q + n * mez(6.2, 3.1, k); T(t, t + (-1.6, -(2.8 + (i * 5 % 3) * .9), 2.0), 1.5, .9, 'crin', 1, 'cogote1' if k < .5 else 'cogote2')
    T(H(-.5, 3), H(4.2, 2.8, .4), 1.3, .8, 'crin', 1, 'cabeza')
    for i in range(4): a, b, _ = R0[f'cola{i}']; f = lambda k: 1.2 + 1.7 * math.sin(min(1, k * 1.15) * 2.75); T(a, b, f(i / 4), max(.7, f((i + 1) / 4)), 'crin', 1, f'cola{i}')
    if recado:
        for z in (-3, 0, 3): T(W(-6, 8.6 - abs(z) * .25, z), W(4.5, 8.8 - abs(z) * .25, z), 1.6, 1.6, 'suela', 1)
        T(W(-6.6, 9.4, -2.5), W(-7.2, 11.2, 2.5), 1.6, 1.4, 'suela', 1); T(W(4.6, 9.4), W(5.8, 13), 1.6, 1.2, 'suela', 1)
        for z in (-7.6, 7.6): T(W(1, 5, z * .93), W(1.5, -7, z), .9, .8, 'correa', 1); T(W(.4, -9.4, z), W(2.8, -9.4, z), .8, .8, 'fierro', 1)
    return v

def malla(recado, colores, paso=.95):
    from skimage.measure import marching_cubes
    v = volumenes(recado); P = np.concatenate([np.stack([a, b]) for a, b, *_ in v]); lo, hi = P.min(0) - 10, P.max(0) + 10; n = np.ceil((hi - lo) / paso).astype(int); g = np.stack(np.meshgrid(*[lo[i] + np.arange(n[i]) * paso for i in range(3)], indexing='ij'), -1).astype('f4')
    def lejos(q, a, b, ra, rb, s):
        e = np.array((1, 1, 1 / s)); c = (a + b) / 2; q = (q - c) * e; a, b = (a - c) * e, (b - c) * e; u = b - a; L = u @ u; k = np.clip(((q - a) @ u) / L, 0, 1) if L > 1e-6 else np.zeros(q.shape[:-1]); return np.linalg.norm(q - a - k[..., None] * u, axis=-1) - (ra + (rb - ra) * k)
    D = None
    for a, b, ra, rb, s, m, h in v: # se funden un poco entre sí
        d = lejos(g, a, b, ra, rb, s); w = 1.1 if m == 'cuero' else .25; D = d if D is None else np.where(np.abs(D - d) < w * 2, np.minimum(D, d) - (np.maximum(w * 2 - np.abs(D - d), 0) ** 2) / (w * 8), np.minimum(D, d))
    V, F, _, _ = marching_cubes(D, 0.); V = V * paso + lo; ds = np.stack([lejos(V, *q[:5]) for q in v], 1); C = V[F].mean(1); dc = np.stack([lejos(C, *q[:5]) - (.35 if q[5] not in ('cuero',) else 0) for q in v], 1); mat = [v[i][5] for i in dc.argmin(1)]
    nom = [q[6] for q in v]; pesos = [] # cada punto sigue a los huesos que tiene cerca
    for d in ds:
        w = np.exp(-np.maximum(0, d - d.min()) / 1.1); s = {}
        for i in np.where(w > .06)[0]: s[nom[i]] = max(s.get(nom[i], 0), w[i])
        l = sorted(s.items(), key=lambda q: -q[1])[:4]; t = sum(q[1] for q in l); pesos.append({k: q / t for k, q in l})
    col = []
    Mi = np.linalg.inv(marco(*R0['cabeza']))
    for m, (x, y, z), cu in zip(mat, C, dc.argmin(1)):
        ly = y - 29; h = v[cu][6]
        if recado and m == 'cuero' and h == 'tronco':
            if -9.5 < x < 6.6 and ly > -3.4: m = 'hueso' if ly < -2.2 or x < -8.4 or x > 5.6 else 'mandil'
            elif 4.2 < x < 6.4: m = 'correa'
        if m == 'cuero' and h == 'cabeza':
            u, w, q = (Mi @ (x, y, z, 1))[:3]
            if 4.4 < u < 12 and w > 1.2 and abs(q) < .9: m = 'lista'
            elif recado and (8.4 < u < 9.6 or .4 < u < 1.5): m = 'correa'
        k = hexa(colores[m]); col.append(np.clip(k * (.9 if m == 'cuero' and ly < -4 and h == 'tronco' else 1), 0, 1))
    V = np.stack([V[:, 0], -V[:, 2], V[:, 1]], 1); return V, [tuple(int(i) for i in f[::-1]) for f in F], pesos, col

if __name__ == '__main__':
    for nombre, recado, colores in (('manso', True, BAYO), ('zaino', False, ZAINO)):
        pasa.limpia(); ar = pasa.esqueleto(nombre, list(R0)); V, F, W, C = malla(recado, colores); pasa.cuerpo('cuerpo', ar, V, F, W, C)
        for n, (k, fps, f) in ANDA.items(): pasa.anima(ar, n, [pose(f(i / k)) for i in range(k + 1)], fps)
        pasa.guarda(nombre)
