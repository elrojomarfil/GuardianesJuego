# PROTOTYPE - NOT FOR PRODUCTION
"""La gente de Tunuyán, en 3D: el vecino, la vecina, el nene y el puestero, con los colores de sus dibujos (arte/tunuyan.px.js) y los huesos de la pelea.
    python herramientas/vecinos.py [quién ...]"""
import math, sys
import numpy as np
import gente as G
P, A, pasa, S, N = G.P, G.A, G.pasa, G.S, G.N
FICHAS = {
    'vecino': dict(piel='c68558', top='8a9068', bot='4c4438', pie='2c2824', pelo='5a5048', gorra='3e4438', barba='5a5048', med=P.medidas(1.0)),
    'vecina': dict(piel='d49a74', top='4a6a82', bot='6a463c', pie='8a6a48', pelo='4a3022', largo=True, delantal='d8cfb8', med=P.medidas(.95, ancho_h=3.2, brazo=5.9, ante=5.9)),
    'nene': dict(piel='dca27c', top='c8443a', raya='e8e0cc', bot='46608a', pie='e0dccf', pelo='33221a', corto=True, med=P.medidas(.63, esc=.63, ancho_h=2.6, ancho_c=1.35, brazo=3.7, ante=3.7)),
    'puestero': dict(piel='b47450', top='c8bea4', bot='5a5248', pie='3a2a20', pelo='9a948a', ala='4a3e34', cinta='8a3a2c', barba='9a948a', paniuelo='a83a30', med=P.medidas(1.0)),
}
COL = []
def tono(h):
    c = np.minimum(1, np.array(P.hexa(h), float) / 255 * 1.25 + .05)
    for i, q in enumerate(COL):
        if np.allclose(q, c): return i
    COL.append(c); return len(COL) - 1
class M(P.Malla):
    """La misma malla, con el color de cada cara en vez del material."""
    def mete(s, V, F, hueso, mat, grupo): s.V.append(np.asarray(V, float)); s.F += [tuple(int(i) + s.n for i in f) for f in F]; s.n += len(V); s.H += [hueso if isinstance(hueso, dict) else {hueso: 1.}] * len(V) if not isinstance(hueso, list) else hueso; s.M += [tono(mat)] * len(F)

def cuerpo(f):
    c = f['med']; m = M(); H, Y, C, e = c['hombro'], c['ancho_h'], c['cadera'], c['esc']; g = e if e < 1 else 1.; mu = f.get('largo')
    m.huevo((0, 0, C + .6 * g), np.array((3., 3.3, 2.9)) * g, 'pelvis', f['bot'], 'torso'); m.huevo((.1, 0, C + 4.2 * g), np.array((2.9, 3.4, 3.4)) * g, 'lomo', f['top'], 'torso'); m.huevo((.2, 0, H - 3.6 * g), np.array((3.4, 4., 4.5)) * g, 'pecho', f['top'], 'torso')
    m.tubo((0, -Y + .4, H - .6 * g), (0, Y - .4, H - .6 * g), 2.1 * g, 2.1 * g, 'pecho', f['top'], 'torso'); m.tubo((0, 0, C + 1.2 * g), (0, 0, C + 3.6 * g), 3.45 * g, 3.3 * g, 'lomo', f['top'], 'torso', False, 1.1)
    if f.get('raya'): [m.tubo((.2, 0, H - q * g), (.2, 0, H - (q + 1.) * g), w * g, w * g, 'pecho' if q < 7 else 'lomo', f['raya'], 'torso', False, 1.17) for q, w in ((2.6, 3.62), (5., 3.66), (7.6, 3.4))]
    if mu:
        def pesa(t, q): l = 'c' if q[1] < 0 else 'l'; w = .62 * t; k = min(1., abs(q[1]) / 2.5); return {'pelvis': 1 - w, 'muslo' + l: w * (.5 + .5 * k), 'muslo' + ('l' if l == 'c' else 'c'): w * (.5 - .5 * k)}
        m.tubo((-.2, 0, C + 2.6), (-.6, 0, C - 8.6), 3., 5.2, 'pelvis', f['bot'], 'torso', False, 1.02, pesa); m.caja((3.1, 0, H - 5.6), (.7, 2.3, 3.), 'pecho', f['delantal'], 'torso'); m.tubo((.35, 0, C + 2.2), (.6, 0, C - 7.), 3.05, 4.7, 'pelvis', f['delantal'], 'torso', False, .74, pesa)
        [m.huevo((2.2, s * 1.6, H - 3.4), (1.4, 1.4, 1.4), 'pecho', f['top'], 'torso') for s in (-1, 1)]
    for l, s in (('c', -1), ('l', 1)):
        y = s * c['ancho_c']; r, t = c['rodilla'], c['tobillo']; gm = (.8 if mu else 1.) * g; abajo = f['piel'] if mu or f.get('corto') else f['bot']
        m.tubo((0, y, C), (0, y, r), 2.45 * gm, 2.05 * gm, 'muslo' + l, f['bot'], 'pierna' + l); m.tubo((0, y, r), (0, y, t), 1.9 * gm, 1.55 * gm, 'pierna' + l, abajo, 'pierna' + l); m.tubo((-.9 * g, y, 1.5 * g), (3.5 * g, y, 1.2 * g), 1.65 * g, 1.25 * g, 'pie' + l, f['pie'], 'pierna' + l); m.huevo((0, y, t), 1.65 * gm, 'pierna' + l, f['pie'], 'pierna' + l, 6)
        a = np.array((0, s * Y, H)); b = a - (0, 0, c['brazo']); d = b - (0, 0, c['ante']); gb = (.86 if mu else 1.) * g
        m.tubo(a, b, 1.95 * gb, 1.6 * gb, 'brazo' + l, f['top'], 'brazo' + l); m.tubo(b, d, 1.5 * gb, 1.2 * gb, 'ante' + l, f['piel'], 'brazo' + l); m.tubo(b + (0, 0, .2), b - (0, 0, 1.6 * g), 1.75 * gb, 1.75 * gb, 'ante' + l, f['top'], 'brazo' + l, False); m.huevo(d - (0, 0, .9 * g), np.array((1.7, 1.45, 1.8)) * g, 'mano' + l, f['piel'], 'brazo' + l, 7)
    k = .86 if e < 1 else 1.; q = np.array((.5 * k, 0, c['cab'] + 3. * k)); B = lambda p, r, mat, n=8: m.huevo(q + np.array(p, float) * k, np.array(r, float) * k, 'cabeza', mat, 'cabeza', n)
    m.tubo((0, 0, c['cuello'] - 1.4 * g), (.3, 0, c['cab'] + .8), 1.8 * g, 1.7 * g, 'cabeza', f['piel'], 'cabeza', False); B((.2, 0, .3), (3.4, 2.9, 3.7), f['piel']); B((.9, 0, -1.7), (2.7, 2.35, 1.9), f.get('barba', f['piel'])); B((3.7, 0, -.1), (.9, .6, .7), f['piel'])
    for s in (-1, 1): B((3.05, s * 1.6, .75), (.55, .7, .6), '1a1214', 6)
    if f.get('barba') and not f.get('ala'): B((3.3, 0, -1.3), (.8, 1.5, .55), f['barba'], 6)
    B((-1., 0, .7), (2.8, 3.15, 3.1), f['pelo']); B((-.2, 0, 2.5), (3.4, 3.05, 1.7), f['pelo'])
    if mu: B((-2.4, 0, -1.4), (1.9, 2.5, 3.4), f['pelo']); B((-3., 0, -4.6), (1.3, 1.5, 2.6), f['pelo'])
    if f.get('corto'): B((1.9, .4, 3.), (1.9, 2.3, .9), f['pelo'])
    if f.get('gorra'): m.tubo(q + (-.3, 0, 2.2), q + (-.2, 0, 3.9), 4.2, 4.6, 'cabeza', f['gorra'], 'cabeza', True, .95, m=22); m.tubo(q + (2.6, 0, 2.5), q + (4.7, 0, 2.1), 2.4, 1.9, 'cabeza', f['gorra'], 'cabeza', True, .3)
    if f.get('ala'): s = q + (.1, 0, 2.5); m.tubo(s, s + (0, 0, .9), 6.8, 6.6, 'cabeza', f['ala'], 'cabeza', False, .9, m=28); m.tubo(s + (0, 0, .8), s + (0, 0, 1.8), 4.3, 4.2, 'cabeza', f['cinta'], 'cabeza', False, .92, m=22); m.tubo(s + (0, 0, 1.7), s + (0, 0, 4.2), 4.2, 3.7, 'cabeza', f['ala'], 'cabeza', False, .92, m=22); m.huevo(s + (0, 0, 4.), (3.7, 3.4, .8), 'cabeza', f['ala'], 'cabeza')
    if f.get('paniuelo'): m.huevo((.2, 0, c['cuello'] + .2), (2.8, 2.8, 1.4), 'pecho', f['paniuelo'], 'torso'); m.huevo((2.4, 0, c['cuello'] - 1.6), (1.1, 1.3, 1.6), 'pecho', f['paniuelo'], 'torso', 6)
    return m
def pala(): m = M(); m.tubo((0, 0, -9.), (0, 0, 20.), .62, .62, 'arma', '8a6840', 'arma'); m.caja((0, 0, 23.), (.5, 2.4, 3.6), 'arma', '8c96a0', 'arma'); return m
def martillo(): m = M(); m.tubo((0, 0, -1.), (0, 0, 6.5), .5, .5, 'arma', '8a6840', 'arma'); m.caja((.6, 0, 6.8), (2., .8, .85), 'arma', '7c8088', 'arma'); return m

# ---------- las poses ----------
D = {**N, 'inc': 1, 'lomo': 2, 'mcx': 1., 'mcz': -11.2, 'mcy': 1.6, 'mlx': 1., 'mlz': -11.2, 'mly': 1.6, 'cc': 12, 'cl': 12, 'pcx': -.6, 'plx': .8}
def respira(b, z=.3): return lambda t: {**b, 'z': b['z'] - z * (.5 - .5 * math.cos(t * math.tau)), 'cab': b['cab'] + 1.5 * S(t), 'mcz': b['mcz'] - .25 * S(t, 1, -.1), 'mlz': b['mlz'] - .25 * S(t, 1, -.1)}
def paso(b, largo, alza, pisa, baja, brazo, gira=5.):
    f = G.anda(b, largo, alza, pisa, baja, 0., b['inc'], gira)
    def q(t): p = f(t); p['inc'] = b['inc']; s = S(t, 1, .25); p['mcx'] = b['mcx'] - brazo * s; p['mlx'] = b['mlx'] + brazo * s; p['mcz'] = b['mcz'] + abs(s) * brazo * .22; p['mlz'] = b['mlz'] + abs(s) * brazo * .22; return p
    return q
SENTADO = {**N, 'z': -4.4, 'inc': 5, 'lomo': 6, 'pcx': 8.2, 'plx': 8.2, 'pcy': .5, 'ply': .5, 'mcx': 7.6, 'mcz': -6.8, 'mcy': .6, 'mlx': 7.4, 'mlz': -7., 'mly': .8, 'cc': 30, 'cl': 30}
def come(fase): # la cuchara, del plato a la boca
    def f(t): k = max(0., math.sin((t + fase) * math.tau)) ** 1.5; return {**SENTADO, 'mcx': 7.6 - 2.8 * k, 'mcz': -6.8 + 8. * k, 'cab': 14 - 10 * k, 'lomo': 9 - 2 * k}
    return f
CUCLI = {**N, 'z': -9.6, 'inc': 26, 'lomo': 26, 'cab': 20, 'pcx': 2.6, 'plx': -2.8, 'pla': 40, 'mcx': 1.2, 'mcz': 3.4, 'mcy': .6, 'mlx': 1.2, 'mlz': 3.4, 'mly': .6, 'cc': 70, 'cl': 70}
LARGA = {**D, 'lomo': 6, 'pcx': -3, 'plx': 3, 'mcx': 4.4, 'mcz': -7., 'mcy': .5, 'b': 62, 'bl': 24, 'cc': 34, 'cl': 24, 'dos': 1, 'inc': 5, 'z': -1.}
COMUN = {'quieto': (2.4, 8, 1, respira(D)), 'camina': (.96, 20, 1, paso(D, 15., 2.4, .6, .7, 3.4)), 'corre': (.62, 24, 1, paso({**D, 'inc': 12, 'mcz': -7.4, 'mlz': -7.4, 'mcx': 1.6, 'mlx': 1.6}, 20., 5.4, .4, 1.3, 5.)),
    'habla': (1.6, 12, 1, lambda t: {**D, 'mcx': 4.6 + 1. * S(t), 'mcz': -6. + 1.6 * S(t, 2, .1), 'mcy': 1. + .8 * S(t, 1, .3), 'cc': 30, 'cab': 3 * S(t, 2), 'tor': 3 * S(t)}), 'come': (2.6, 12, 1, come(0.)), 'sentado': (2.6, 8, 1, respira({**SENTADO, 'cab': 4})), 'tapa': (.5, 16, 1, lambda t: {**CUCLI, 'x': .25 * S(t, 2), 'tor': 2 * S(t)})}
UNO = {
    'vecino': {'martilla': (.62, 20, 1, lambda t: (lambda k: {**D, 'plx': 3., 'pcx': -3., 'inc': 5, 'lomo': 4, 'mlx': 8.4, 'mlz': -1.4, 'mly': .2, 'mcx': 4.2 + 3.4 * (1 - k), 'mcz': -1. + 5.4 * k, 'mcy': .6, 'b': 20 + 95 * k, 'cc': 40, 'tor': 10 * k})(max(0., math.sin(t * math.tau)) if t < .5 else 0.)),
        'aguanta': (.7, 20, 1, lambda t: {**D, 'inc': 24 + 3 * S(t, 2), 'lomo': 6, 'cab': -12, 'z': -2., 'x': .4 * S(t, 2), 'pcx': -7., 'pca': 20, 'plx': 1., 'mcx': 8., 'mlx': 8., 'mcz': -1.6, 'mlz': -1.2, 'mcy': 1.4, 'mly': 1.4}),
        'senala': (1.6, 10, 1, lambda t: {**D, 'mcx': 11., 'mcz': -.4 + .5 * S(t, 2), 'mcy': .4, 'tor': -14, 'cabg': 10, 'cab': 3 * S(t)}), 'guardia': (1.4, 12, 1, respira(LARGA)),
        'pega': (.8, 24, 0, G.claves([(0, LARGA), (.18, {**LARGA, 'mcx': -.6, 'mcz': 1., 'b': 128, 'bl': 6, 'tor': 34, 'inc': -4}), (.4, {**LARGA, 'mcx': 9., 'mcz': -5., 'b': -14, 'bl': 0, 'tor': -26, 'inc': 20, 'x': 3., 'plx': 7.}), (.55, {**LARGA, 'mcx': 8., 'mcz': -7., 'b': -30, 'bl': -6, 'tor': -26, 'inc': 18, 'x': 3., 'plx': 7.}), (.8, LARGA)]))},
    'vecina': {'da': (1.2, 14, 0, G.claves([(0, D), (.35, {**D, 'mcx': 8.6, 'mcz': -4.6, 'mlx': 8.6, 'mlz': -4.6, 'mcy': .2, 'mly': .2, 'inc': 7}), (.95, {**D, 'mcx': 8.8, 'mcz': -4.4, 'mlx': 8.8, 'mlz': -4.4, 'mcy': .2, 'mly': .2, 'inc': 8}), (1.2, D)]))},
    'nene': {'caballito': (2., 12, 1, lambda t: {**CUCLI, 'cab': 16, 'mcx': 6.4 + 1.6 * S(t), 'mcz': -5.6 + 1.1 * abs(S(t, 2)), 'mlx': 3.2, 'mlz': -5., 'cc': 26, 'cl': 40, 'lomo': 18, 'inc': 16}), 'duerme': (3.4, 8, 1, lambda t: {**SENTADO, 'inc': 26, 'lomo': 30 + 2 * S(t), 'cab': 12, 'cabg': 30, 'mcx': 7., 'mcz': -1.8, 'mlx': 7., 'mlz': -1.8, 'cc': 80, 'cl': 80}), 'saluda': (.9, 14, 1, lambda t: {**D, 'mcx': 1.6, 'mcz': 7.4, 'mcy': 3. + 2. * S(t), 'cc': 50})},
    'puestero': {'agita': (.9, 14, 1, lambda t: {**D, 'mcx': 1., 'mcz': 9., 'mcy': 3. + 2.6 * S(t), 'mlx': 1., 'mlz': 9., 'mly': 3. - 2.6 * S(t), 'cc': 60, 'cl': 60, 'z': .4 * S(t, 2)}), 'mirando': (2.4, 8, 1, respira({**D, 'mcx': 3.4, 'mcz': 5., 'mcy': -.4, 'cc': 70, 'inc': 4}))},
}
def hace(q):
    COL.clear(); f = FICHAS[q]; c = f['med']; pasa.limpia(); ar = pasa.esqueleto(q, list(P.huesos(c, N)[0])); L = [('cuerpo', cuerpo(f))] + ([('pala', pala()), ('martillo', martillo())] if q == 'vecino' else [])
    for n, m in L: pasa.cuerpo(n, ar, np.concatenate(m.V), m.F, m.H, [COL[i] for i in m.M])
    for n, (d, fps, rep, g) in {**COMUN, **UNO[q]}.items(): k = round(d * fps); pasa.anima(ar, n, [P.huesos(c, g(i / k * (1 if rep else d)))[0] for i in range(k + 1)], k / d)
    pasa.guarda(q)
if __name__ == '__main__':
    for q in sys.argv[1:] or FICHAS: hace(q)
