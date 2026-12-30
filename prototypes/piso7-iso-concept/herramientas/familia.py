# PROTOTYPE - NOT FOR PRODUCTION
"""Los vecinos de la bajada, con los colores de sus dibujos (arte/vecinos.px.js): el padre con el celular y la madre con el bebé (4º), Claudio (3º) y la rubia (2º).   python herramientas/familia.py [quién ...]"""
import sys
import numpy as np
import gente as G, vecinos as V
from vecinos import P, pasa, S, N
FICHAS = {
    'padre': dict(piel='c98d68', top='5f6772', bot='3d5577', pie='e8e4dc', pelo='2c2220', barba='4a3830', med=P.medidas(1.0)),
    'madre': dict(piel='d9a07a', top='7a2a3a', bot='24222a', pie='9a9ca4', pelo='1c1820', melena='14121a', med=P.medidas(.95, ancho_h=3.3, brazo=5.9, ante=5.9)),
    'claudio': dict(piel='d29b78', top='d8d4c8', bot='4e5a44', pie='2c2a30', pelo='4a3a30', med=P.medidas(1.0, ancho_h=4.)),
    'rubia': dict(piel='e6b896', top='26242c', bot='8ab4d4', pie='eeeae2', pelo='e8c468', melena='d0a448', corto=True, med=P.medidas(.94, ancho_h=3.1, brazo=5.8, ante=5.8)),
}
def cuerpo(q, f):
    m = V.cuerpo(f); c = f['med']; H = c['hombro']; h = np.array((.5, 0, c['cab'] + 3.)); B = lambda p, r, col, n=7: m.huevo(h + np.array(p, float), np.array(r, float), 'cabeza', col, 'cabeza', n)
    if 'melena' in f: B((-2.2, 0, -.6), (2.2, 3.1, 4.), f['pelo']); B((-2.9, 0, -4.6), (1.6, 2.9, 3.6), f['melena']); B((-2.9, .3, -8.2), (1.3, 2.2, 2.9), f['pelo']); [B((.2, s * 2.8, -1.4), (1.4, .8, 3.4), f['melena'], 6) for s in (-1, 1)]; [m.huevo((2.2, s * 1.5, H - 3.4), (1.4, 1.4, 1.4), 'pecho', f['top'], 'torso') for s in (-1, 1)]
    if q == 'rubia': m.tubo((0, 0, c['cadera'] + 2.), (0, 0, c['cadera'] - 2.6), 3.5, 3.9, 'pelvis', f['top'], 'torso', False, 1.1) # la remera, que le queda grande
    if q == 'padre': m.huevo((-1.4, 0, H + .4), (2.2, 2.9, 1.7), 'pecho', '40464f', 'torso'); m.caja((-4.6, .6, H - 6.), (1.7, 3., 4.4), 'pecho', '3a5a4a', 'torso'); m.caja((-5.8, .6, H - 8.), (.8, 2.2, 1.8), 'pecho', '2c4438', 'torso') # la capucha y la mochila
    if q == 'madre': m.huevo((4.6, -.2, H - 5.4), (2.3, 4.3, 2.4), 'pecho', '9ad0dc', 'torso'); m.huevo((5., 3.4, H - 4.2), (1.9, 1.9, 1.9), 'pecho', 'ecbc98', 'torso'); m.huevo((4.5, 3.9, H - 3.8), (1.8, 1.8, 1.8), 'pecho', 'b8dce4', 'torso') # el bebé, envuelto
    if q in ('padre', 'rubia'): m.caja((1.1, -c['ancho_h'], H - c['brazo'] - c['ante'] - 1.8), (.45, 1.1, 1.9), 'manoc', 'e4f2ff', 'celu')
    return m
D = V.D
CELU = {**D, 'mcx': 9., 'mcz': -3., 'mcy': -.2, 'cc': 24, 'inc': 10, 'mlz': -7.4, 'mlx': 1.6}
BEBE = {**D, 'inc': 8, 'lomo': 6, 'mcx': 5.4, 'mcz': -5.4, 'mcy': -2.4, 'mlx': 5.4, 'mlz': -4.6, 'mly': -2.2, 'cc': 50, 'cl': 50}
MANOS = {**N, 'z': -9.8, 'inc': 22, 'lomo': 24, 'cab': 26, 'pcx': 2.4, 'plx': -3.4, 'pla': 46, 'mcx': 3., 'mcz': 2.6, 'mcy': .2, 'mlx': 3., 'mlz': 2.6, 'mly': .2, 'cc': 70, 'cl': 70}
FUERZA = lambda t: {**D, 'x': .5 * S(t, 2), 'z': -2.2 + .5 * S(t, 2, .2), 'inc': 13 + 6 * S(t), 'lomo': 8, 'tor': 14 * S(t, 1, .2), 'lad': 6 * S(t, 1, .4), 'cab': -14, 'cabg': 18 * S(t, 1, .1), 'mcx': 10.4 + .8 * S(t, 2), 'mcz': -1.4, 'mcy': 0., 'mlx': 9.4 - 2 * S(t), 'mlz': -.4 + 1.6 * S(t, 2), 'mly': .6, 'cc': 20, 'cl': 26, 'pcx': -5. + S(t), 'pca': 26, 'plx': 3.4}
ANIM = {
    'padre': {'corre': (.62, 24, 1, V.paso(CELU, 20., 5.4, .4, 1.3, .5))}, 'madre': {'corre': (.6, 24, 1, V.paso(BEBE, 18., 5., .42, 1.2, .3))}, 'claudio': {'corre': V.COMUN['corre'], 'muerto': (.2, 10, 0, lambda t: {**N, **G.A.BOCA})},
    'rubia': {'corre': V.COMUN['corre'], 'sale': (.62, 24, 1, V.paso(CELU, 20., 5.4, .4, 1.3, .5)), 'forcejea': (.6, 22, 1, FUERZA), 'arrastra': (.6, 20, 1, lambda t: {**FUERZA(t), 'z': -4.4, 'inc': 26 + 5 * S(t), 'pcx': 5.5 + S(t), 'plx': 7., 'pca': -20, 'pla': -20}),
        'cae': (.8, 22, 0, G.claves([(0, FUERZA(0)), (.2, {'x': 4., 'z': -3., 'inc': 26, 'cab': -4}), (.45, {'x': 3., 'z': -8., 'inc': 32, 'lomo': 20, 'pcx': -5., 'pca': 70, 'plx': -4., 'pla': 70, 'mcx': 6., 'mcz': -4., 'mlx': 6., 'mlz': -4.}), (.8, {**MANOS, 'x': 0})])),
        'tapa': (.5, 16, 1, lambda t: {**MANOS, 'x': .22 * S(t, 2), 'tor': 2 * S(t)}), 'levanta': (.45, 22, 0, G.claves([(0, MANOS), (.45, {**D, 'inc': 14})]))},
}
if __name__ == '__main__':
    for q in sys.argv[1:] or FICHAS:
        V.COL.clear(); pasa.limpia(); f = FICHAS[q]; c = f['med']; ar = pasa.esqueleto(q, list(P.huesos(c, N)[0])); m = cuerpo(q, f); pasa.cuerpo('cuerpo', ar, np.concatenate(m.V), m.F, m.H, [V.COL[i] for i in m.M])
        for n, (d, fps, rep, g) in ANIM[q].items(): k = round(d * fps); pasa.anima(ar, n, [P.huesos(c, g(i / k * (1 if rep else d)))[0] for i in range(k + 1)], k / d)
        pasa.guarda(q)
