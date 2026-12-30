# PROTOTYPE - NOT FOR PRODUCTION
"""La gente del Cap. 6: fray Agustín y los que se refugiaron en la basílica, con los colores de sus dibujos (arte/cap6.px.js) y los huesos de la pelea.    python herramientas/gente6.py [quién ...]"""
import sys
import numpy as np
import gente as G, vecinos as V, gente5 as C5
P, S, N, pasa = G.P, G.S, G.N, G.pasa
HAB, MUJ = '6a4c34', dict(ancho_h=3.2, brazo=5.8, ante=5.8)
FICHAS = {
    'fraile': dict(piel='c89470', top=HAB, bot=HAB, pie='5a4230', pelo='a8a29a', barba='b0aaa2', med=P.medidas(1.02)),
    'senora': dict(piel='d4a484', top='5c4a5e', bot='34303c', pie='2a2628', pelo='c8c4be', med=P.medidas(.9, **MUJ)),
    'muchacho': dict(piel='c98d68', top='2f5a52', bot='40454f', pie='d8d4c8', pelo='33241c', barba='33241c', med=P.medidas(.98)),
    'padre': dict(piel='c98d68', top='5f6772', bot='3d5577', pie='e8e4dc', pelo='2c2220', barba='4a3830', med=P.medidas(1.0)),
    'madre': dict(piel='d9a07a', top='7a2a3a', bot='24222a', pie='9a9ca4', pelo='1c1820', melena='14121a', med=P.medidas(.95, ancho_h=3.3, brazo=5.9, ante=5.9)),
    'rubia': dict(piel='e6b896', top='26242c', bot='8ab4d4', pie='eeeae2', pelo='e8c468', melena='d0a448', corto=True, med=P.medidas(.94, **MUJ)),
    'obrero': dict(piel='a8734e', top='3d5a80', bot='4a463e', pie='4a3626', pelo='2a201a', gorra='8a3a32', med=P.medidas(1.0)),
    'oficinista': dict(piel='d8a882', top='d6d8d4', bot='2e3240', pie='1c1a1a', pelo='5a4030', med=P.medidas(1.02)),
    'joven': dict(piel='b87f5c', top='a4583a', bot='33506e', pie='c8ccd0', pelo='241a1a', melena='2c2020', med=P.medidas(.95, **MUJ)),
    'viejo': dict(piel='cf9c7a', top='76705a', bot='4c4c54', pie='3a2c22', pelo='c0bcb4', med=P.medidas(.97)),
}
def cuerpo(q, f):
    m = V.cuerpo(f); c = f['med']; H, C = c['hombro'], c['cadera']; h = np.array((.5, 0, c['cab'] + 3.)); B = lambda p, r, col, n=7: m.huevo(h + np.array(p, float), np.array(r, float), 'cabeza', col, 'cabeza', n)
    if 'melena' in f: B((-2.2, 0, -.6), (2.2, 3.1, 4.), f['pelo']); B((-2.9, 0, -4.6), (1.6, 2.9, 3.6), f['melena']); [B((.2, s * 2.8, -1.4), (1.4, .8, 3.4), f['melena'], 6) for s in (-1, 1)]; [m.huevo((2.2, s * 1.5, H - 3.4), (1.4, 1.4, 1.4), 'pecho', f['top'], 'torso') for s in (-1, 1)]
    if q in ('fraile', 'senora'): # el hábito y la pollera: un faldón que sigue a las piernas
        largo = C - (2.2 if q == 'fraile' else 5.)
        def pesa(t, v): l = 'c' if v[1] < 0 else 'l'; w = .62 * t; k = min(1., abs(v[1]) / 2.5); return {'pelvis': 1 - w, 'muslo' + l: w * (.5 + .5 * k), 'muslo' + ('l' if l == 'c' else 'c'): w * (.5 - .5 * k)}
        m.tubo((0, 0, C + 2.4), (-.2, 0, C - largo), 3.5, 5., 'pelvis', f['bot'], 'torso', False, 1.02, pesa)
    if q == 'fraile': # la capucha caída, el cordón blanco y las sandalias
        m.huevo((-1.6, 0, H + .6), (2.4, 3.2, 1.9), 'pecho', '5a3e2a', 'torso'); m.tubo((0, 0, C + 2.), (0, 0, C + 3.), 3.75, 3.7, 'pelvis', 'e0d8c4', 'torso', False, 1.08); m.tubo((3.2, 1.2, C + 2.2), (3.8, 1.5, C - 6.), .45, .4, 'pelvis', 'e0d8c4', 'torso', m=5); B((-.6, 0, 3.3), (2.2, 2., .8), f['piel']); m.tubo((3.3, 0, H - 2.4), (3.5, 0, H - 5.6), .4, .4, 'pecho', '3a261a', 'torso', m=5); m.caja((3.6, 0, H - 4.), (.3, 1.1, .35), 'pecho', '3a261a', 'torso')
        for l, s in (('c', -1), ('l', 1)): m.tubo((0, s * c['ancho_h'], H - 2.), (0, s * c['ancho_h'], H - c['brazo'] - 1.), 2.3, 2.5, 'brazo' + l, HAB, 'brazo' + l); a = H - c['brazo']; m.tubo((0, s * c['ancho_h'], a), (0, s * c['ancho_h'], a - c['ante'] + 1.6), 2.1, 2.7, 'ante' + l, HAB, 'brazo' + l, False)
    if q == 'senora': B((-.7, 0, 1.2), (3.6, 3.5, 3.7), '8a8f9c'); B((.6, 0, -3.6), (2.4, 2.4, 1.2), '7a7f8c'); m.huevo((.1, 0, H - 2.6), (3.7, 4.5, 3.), 'pecho', '6c5a6e', 'torso')
    if q == 'padre': m.huevo((-1.4, 0, H + .4), (2.2, 2.9, 1.7), 'pecho', '40464f', 'torso'); m.caja((-4.6, .6, H - 6.), (1.7, 3., 4.4), 'pecho', '3a5a4a', 'torso')
    if q == 'muchacho': m.huevo((-1.4, 0, H + .4), (2.2, 2.9, 1.7), 'pecho', '1e3c38', 'torso'); [m.caja(h + (3.5, s * 1.5, .7), (.3, 1.05, .8), 'cabeza', '1c1c22', 'cabeza') for s in (-1, 1)]
    if q == 'madre': m.huevo((4.6, -.2, H - 5.4), (2.3, 4.3, 2.4), 'pecho', '9ad0dc', 'torso'); m.huevo((5., 3.4, H - 4.2), (1.9, 1.9, 1.9), 'pecho', 'ecbc98', 'torso'); m.huevo((4.5, 3.9, H - 3.8), (1.8, 1.8, 1.8), 'pecho', 'b8dce4', 'torso')
    if q == 'oficinista': m.tubo((3.2, 0, H - .8), (3.7, 0, H - 7.), .55, .8, 'pecho', '7a2a30', 'torso', m=5)
    if q == 'rubia': m.tubo((0, 0, C + 2.), (0, 0, C - 2.6), 3.5, 3.9, 'pelvis', f['top'], 'torso', False, 1.1)
    return m
def cirial(): m = V.M(); m.tubo((0, 0, -8.), (0, 0, 17.), .55, .55, 'arma', 'a87a38', 'arma'); m.tubo((0, 0, 17.), (0, 0, 19.), .9, 1.7, 'arma', 'c89a48', 'arma'); m.huevo((0, 0, 3.), (1.1, 1.1, 1.1), 'arma', 'c89a48', 'arma', 6); return m
def candelabro(): m = V.M(); m.tubo((0, 0, -3.), (0, 0, 11.), .6, .6, 'arma', 'b08a40', 'arma'); m.caja((0, 0, 11.4), (.6, 3.4, .6), 'arma', 'b08a40', 'arma'); [m.tubo((0, y, 11.4), (0, y, 13.6), .5, .8, 'arma', 'c89a48', 'arma', m=6) for y in (-3., 0, 3.)]; return m
def barreta(): m = V.M(); m.tubo((0, 0, -3.), (0, 0, 14.), .55, .55, 'arma', '5c636c', 'arma', m=6); m.tubo((0, 0, 14.), (1.8, 0, 15.6), .55, .4, 'arma', '7d8692', 'arma', m=6); return m
def pistola(): m = V.M(); m.caja((.1, 0, 1.6), (.75, .55, 2.5), 'pistola', '3c444e', 'arma'); m.caja((.9, 0, -.2), (1., .5, .8), 'pistola', '2a2e36', 'arma', 20); return m
ARMAS = {'fraile': ('cirial', cirial), 'muchacho': ('candelabro', candelabro), 'padre': ('barreta', barreta)}
D = V.D; R = V.respira
HINCADO = {**N, 'z': -10.6, 'inc': 5, 'lomo': 9, 'cab': 17, 'pcx': -7.6, 'pca': 76, 'plx': -8., 'pla': 78, 'mcx': 5.6, 'mcz': -2.4, 'mcy': -1.9, 'mlx': 5.6, 'mlz': -2.4, 'mly': -1.9, 'cc': 60, 'cl': 60}
AGUANTA = lambda t: {**D, 'inc': 24 + 3 * S(t, 2), 'lomo': 6, 'cab': -12, 'z': -2., 'x': .4 * S(t, 2), 'pcx': -7., 'pca': 20, 'plx': 1., 'mcx': 8., 'mlx': 8., 'mcz': -1.6, 'mlz': -1.2, 'mcy': 1.4, 'mly': 1.4, 'b': 80}
APUNTA = {**N, 'z': -1., 'inc': 4, 'lomo': 4, 'tor': 4, 'giro': 10, 'cabg': -12, 'pcx': -3.6, 'plx': 3.6, 'mcx': 11.4, 'mcz': -.6, 'mcy': -1.6, 'cc': 20, 'mlx': 10.4, 'mlz': -1.4, 'mly': -2.6, 'cl': 24, 'b': 0, 'bl': 0}
TIRA = (.45, 24, 0, G.claves([(0, {**APUNTA, 'mcz': .8, 'b': 17, 'x': -.6}), (.07, {**APUNTA, 'mcx': 9.6, 'mcz': 1.6, 'b': 26, 'x': -1.}), (.45, APUNTA)]))
ESCUCHA = {'reza': (3., 8, 1, lambda t: {**HINCADO, 'cab': 17 + 2 * S(t), 'lomo': 9 + S(t)}), 'duerme': (3.4, 8, 1, lambda t: {**V.SENTADO, 'inc': -6, 'lomo': 10 + S(t), 'cab': 24 + 2 * S(t), 'mcx': 5., 'mlx': 5., 'mcz': -7.4, 'mlz': -7.4}), 'aguanta': (.7, 20, 1, AGUANTA), 'da': V.UNO['vecina']['da']}
MADRE = {**D, 'inc': 3, 'lomo': 5, 'mcx': 5.4, 'mcz': -5.4, 'mcy': -2.4, 'mlx': 5.4, 'mlz': -4.6, 'mly': -2.2, 'cc': 50, 'cl': 50}
def anims(q):
    if q in ARMAS: r = {**C5.MELE, **ESCUCHA, 'tapa': V.COMUN['tapa'], 'sentado': V.COMUN['sentado']}
    elif q == 'madre': r = {'quieto': (2.4, 8, 1, R(MADRE)), 'camina': (.96, 20, 1, V.paso(MADRE, 15., 2.4, .6, .7, .2)), 'corre': (.6, 24, 1, V.paso({**MADRE, 'inc': 9}, 18., 5., .42, 1.2, .3)), 'habla': (1.6, 12, 1, lambda t: {**MADRE, 'cab': 4 * S(t, 2), 'tor': 4 * S(t)}), 'sentado': (2.6, 8, 1, R({**V.SENTADO, **{k: MADRE[k] for k in ('mcx', 'mcz', 'mcy', 'mlx', 'mlz', 'mly', 'cc', 'cl')}})), 'tapa': (.5, 16, 1, lambda t: {**V.CUCLI, 'mcx': 5., 'mcz': -4., 'mlx': 5., 'mlz': -4., 'x': .2 * S(t, 2)})}; r['reza'] = r['sentado']
    else: r = {**V.COMUN, **ESCUCHA}
    if q == 'fraile': r |= {'apunta': (2., 10, 1, R(APUNTA, .2)), 'tira': TIRA}
    if q in ('senora', 'viejo'): # caminan despacio, encorvados
        b = {**D, 'inc': 9, 'lomo': 13, 'cab': -4}; r |= {'quieto': (2.8, 8, 1, R(b)), 'camina': (1.1, 18, 1, V.paso(b, 10., 1.6, .64, .5, 2.)), 'corre': (.8, 20, 1, V.paso({**b, 'inc': 13}, 14., 3., .5, .8, 3.))}
    return r
def hace(q):
    V.COL.clear(); f = FICHAS[q]; c = f['med']; pasa.limpia(); O = P.huesos(c, N)[0]; ar = pasa.esqueleto(q, [*O] + (['pistola'] if q == 'fraile' else [])); L = [('cuerpo', cuerpo(q, f))] + ([(ARMAS[q][0], ARMAS[q][1]())] if q in ARMAS else []) + ([('pistola', pistola())] if q == 'fraile' else [])
    def huesos(p): O = P.huesos(c, p)[0]; O.update({'pistola': O['arma']} if q == 'fraile' else {}); return O
    for n, m in L: pasa.cuerpo(n, ar, np.concatenate(m.V), m.F, m.H, [V.COL[i] for i in m.M])
    for n, (d, fps, rep, g) in anims(q).items(): k = round(d * fps); pasa.anima(ar, n, [huesos(g(i / k * (1 if rep else d))) for i in range(k + 1)], k / d)
    pasa.guarda(q)
if __name__ == '__main__':
    for q in sys.argv[1:] or FICHAS: hace(q)
