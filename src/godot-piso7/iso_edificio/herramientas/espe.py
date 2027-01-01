"""Espe en 3D: 7 u 8 años, vestido verde musgo, pelo castaño claro largo, vincha roja, medias blancas y zapatos bordó, como en el juego.   python herramientas/espe.py"""
import math
import numpy as np
import gente as G, vecinos as V
from vecinos import P, A, pasa, S, N
PELO, PELO2, VES, VES2 = 'a8784a', '8a5e38', '5a6e38', '46582c'
F = dict(piel='e0ac84', top=VES, bot=VES, pie='7a2028', pelo=PELO, corto=True, med=P.medidas(.68, esc=.66, ancho_h=2.4, ancho_c=1.3, brazo=3.9, ante=3.9))
C = F['med']
def cuerpo():
    m = V.cuerpo(F); H, c = C['hombro'], C['cadera']; k = .86; q = np.array((.5 * k, 0, C['cab'] + 3. * k)); B = lambda p, r, col, n=7: m.huevo(q + np.array(p, float) * k, np.array(r, float) * k, 'cabeza', col, 'cabeza', n)
    def pesa(t, p): l = 'c' if p[1] < 0 else 'l'; w = .55 * t; h = min(1., abs(p[1]) / 2.); return {'pelvis': 1 - w, 'muslo' + l: w * (.5 + .5 * h), 'muslo' + ('l' if l == 'c' else 'c'): w * (.5 - .5 * h)}
    m.tubo((0, 0, c + 2.4), (-.1, 0, c - 3.9), 2.3, 3.7, 'pelvis', VES, 'torso', False, 1.02, pesa); m.tubo((-.1, 0, c - 3.6), (-.1, 0, c - 4.3), 3.72, 3.8, 'pelvis', VES2, 'torso', False, 1.02, lambda t, p: pesa(1., p))
    [m.tubo((0, s * C['ancho_c'], C['tobillo'] + 1.7), (0, s * C['ancho_c'], C['tobillo'] - .2), 1.3, 1.25, 'pierna' + l, 'f0ece0', 'pierna' + l, False) for l, s in (('c', -1), ('l', 1))]
    # el pelo largo, el flequillo y la vincha
    B((-.7, 0, 1.4), (3.4, 3.45, 3.3), PELO); B((-.4, 0, 3.3), (3.1, 3., 1.9), PELO); [B((2.4, y, 2.7), (1.1, 1., 1.), PELO2 if y else PELO, 5) for y in (-1.6, 0, 1.6)]; [B((.2, s * 2.8, -1.), (1.3, .8, 3.), PELO2, 6) for s in (-1, 1)]
    B((-2.5, 0, -1.8), (1.9, 2.8, 3.8), PELO); B((-3., 0, -5.4), (1.5, 2.4, 3.), PELO2); B((-3., .4, -7.6), (1.1, 1.7, 1.9), PELO)
    m.tubo(q + np.array((.3, 0, 2.7)) * k, q + np.array((.1, 0, 3.5)) * k, 3.6 * k, 3.25 * k, 'cabeza', 'c8302a', 'cabeza', False, .98, m=16); return m
E_ = .68
D = {**V.D, 'mcx': .8, 'mcz': -7.6, 'mcy': 1.2, 'mlx': .8, 'mlz': -7.6, 'mly': 1.2, 'pcx': -.4, 'plx': .6}
MIEDO = {**D, 'z': -1.4, 'inc': 9, 'lomo': 12, 'cab': -8, 'mcx': 3.2, 'mcz': -1.8, 'mcy': -.8, 'mlx': 3.2, 'mlz': -1.8, 'mly': -.8, 'cc': 60, 'cl': 60, 'pcx': -1., 'plx': 1.} # las manos contra el pecho
ESC = {**N, 'z': -6.9, 'inc': 30, 'lomo': 26, 'cab': 14, 'pcx': 2., 'plx': 1.6, 'pcy': .4, 'ply': .4, 'mcx': 1.6, 'mcz': 2.4, 'mcy': .4, 'mlx': 1.6, 'mlz': 2.4, 'mly': .4, 'cc': 70, 'cl': 70}
SENT = {**N, 'z': -8.6, 'inc': 12, 'lomo': 18, 'cab': 6, 'pcx': 4.4, 'plx': 4.4, 'pcy': .4, 'ply': .4, 'mcx': 5., 'mcz': -1.6, 'mcy': -1.4, 'mlx': 5., 'mlz': -1.2, 'mly': -1.4, 'cc': 50, 'cl': 50} # en el placard, abrazada a las rodillas
AGA = {**D, 'z': -4.6, 'inc': 20, 'lomo': 16, 'cab': -16, 'mcx': 2.6, 'mcz': -5.4, 'mlx': 2.6, 'mlz': -5.4}
ANIM = {'quieto': (2.4, 8, 1, V.respira(D, .2)), 'camina': (.74, 20, 1, V.paso(D, 10., 1.8, .6, .5, 2.4)), 'corre': (.5, 24, 1, V.paso({**D, 'inc': 13, 'mcz': -5., 'mlz': -5., 'mcx': 1.2, 'mlx': 1.2, 'cc': 60, 'cl': 60}, 13.5, 3.8, .4, 1., 3.6)),
    'asustada': (.6, 16, 1, lambda t: {**MIEDO, 'x': .18 * S(t, 2), 'cabg': 10 * S(t)}), 'esconde': (.7, 14, 1, lambda t: {**ESC, 'x': .16 * S(t, 2), 'tor': 2 * S(t)}), 'agacha': (2.4, 8, 1, V.respira(AGA, .2)), 'sentada': (2.6, 8, 1, V.respira(SENT, .15)),
    'agacha_camina': (.84, 20, 1, V.paso(AGA, 9.5, 1.6, .6, .4, .6)), # la usa el Cap. 6
    'forcejea': (.56, 22, 1, lambda t: {**D, 'z': -1.6 + .4 * S(t, 2), 'inc': -12 + 6 * S(t), 'lomo': 6, 'tor': 16 * S(t, 1, .2), 'lad': 7 * S(t, 1, .4), 'cab': -10, 'cabg': 20 * S(t, 1, .1), 'mcx': 5.6 + S(t, 2), 'mcz': -.8, 'mcy': 1., 'mlx': 3. - 2 * S(t), 'mlz': .4 + 1.6 * S(t, 2), 'mly': 2.4, 'cc': 30, 'cl': 40, 'pcx': -3.6, 'pca': 14, 'plx': 3.4}),
    'dolor': (.42, 24, 0, G.claves([(0, D), (.07, {'x': -1.6, 'inc': -12, 'cab': -18, 'tor': -18}), (.2, {'x': -2.2, 'inc': 8, 'lomo': 16, 'z': -2.}), (.42, {**D, 'x': 0})])),
    'cae': (.9, 22, 0, G.claves([(0, D), (.25, {'z': -4., 'inc': 14, 'lomo': 18}), (.5, {'z': -7.6, 'inc': 26, 'lomo': 26, 'cab': 20, 'pcx': -3., 'pca': 60, 'plx': -3., 'pla': 60}), (.9, ESC)]))}
if __name__ == '__main__':
    V.COL.clear(); pasa.limpia(); ar = pasa.esqueleto('espe', list(P.huesos(C, N)[0])); m = cuerpo(); pasa.cuerpo('cuerpo', ar, np.concatenate(m.V), m.F, m.H, [V.COL[i] for i in m.M])
    for n, (d, fps, rep, f) in ANIM.items(): k = round(d * fps); pasa.anima(ar, n, [P.huesos(C, f(i / k * (1 if rep else d)))[0] for i in range(k + 1)], k / d)
    pasa.guarda('espe')
