"""Los que se suman en el Cap. 8: Hernán, el del CONICET (en el juego hasta ahora solo se lo oía); la dueña de la casa y el abuelo del truco. Con los huesos y las poses de los otros (iso_cap6/herramientas).
    python herramientas/gente.py [quién ...]        deja modelos/<quién>.glb"""
import os, sys
YO = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(YO, '..', '..', 'iso_cap6', 'herramientas'))
import numpy as np
import pasa; pasa.RAIZ = os.path.join(YO, '..')
import gente as G, vecinos as V, gente6 as G6
P, S = G.P, G.S
FICHAS = {
    'hernan': dict(piel='d2a07c', top='5a6c50', bot='3a3e4a', pie='4a3626', pelo='3a2a20', barba='3a2a20', med=P.medidas(1.01), lentes=True, campera='6a5238'),
    'duena': dict(piel='cf9d78', top='6a7e94', bot='4a4048', pie='2e2628', pelo='a8a29c', med=P.medidas(.92, **G6.MUJ), delantal='d8ccb4', rodete=True),
    'abuelo': dict(piel='c89470', top='8a7a5c', bot='4a4a50', pie='32281f', pelo='d0ccc4', barba='c8c4bc', med=P.medidas(.96), boina='3a3c44', campera='5a3c34'),
}
def cuerpo(q, f):
    m = V.cuerpo(f); c = f['med']; H, C = c['hombro'], c['cadera']; h = np.array((.5, 0, c['cab'] + 3.)); B = lambda p, r, col, n=7: m.huevo(h + np.array(p, float), np.array(r, float), 'cabeza', col, 'cabeza', n)
    if f.get('campera'): # abierta adelante: dos paños y la espalda
        for s in (-1, 1): m.tubo((-.35, s * .95, C + 1.2), (-.2, s * .95, H - 1.), 3.2, 3.35, 'pecho', f['campera'], 'torso', False, 1.02)
        m.huevo((-.8, 0, H - .2), (2.8, 3.7, 1.4), 'pecho', f['campera'], 'torso')
        for l, s in (('c', -1), ('l', 1)): a = np.array((0, s * c['ancho_h'], H)); m.tubo(a, a - (0, 0, c['brazo']), 2.15, 1.85, 'brazo' + l, f['campera'], 'brazo' + l); b = a - (0, 0, c['brazo']); m.tubo(b, b - (0, 0, c['ante'] - 1.4), 1.75, 1.5, 'ante' + l, f['campera'], 'brazo' + l)
    if f.get('lentes'): [m.caja(h + np.array((3.5, s * 1.55, .75)), (.18, .95, .8), 'cabeza', 'c8d4dc', 'cabeza') for s in (-1, 1)]; m.caja(h + np.array((3.55, 0, .95)), (.15, .5, .16), 'cabeza', '1c1a1e', 'cabeza'); [m.caja(h + np.array((3.45, s * 1.55, 1.6)), (.2, 1.1, .16), 'cabeza', '1c1a1e', 'cabeza') for s in (-1, 1)]
    if q == 'hernan': [B((x, y, 3.2), (1.4, 1.3, 1.5), f['pelo'], 6) for x, y in ((-1.6, -1.6), (-.4, 1.4), (1.2, -.4), (-2.4, .8))]
    if f.get('delantal'): m.caja((3.35, 0, H - 6.4), (.4, 2.4, 3.4), 'lomo', f['delantal'], 'torso'); m.caja((3.1, 0, C - 1.6), (.5, 2.8, 3.4), 'pelvis', f['delantal'], 'torso')
    if f.get('rodete'): B((-3.4, 0, 1.9), (1.6, 1.6, 1.6), f['pelo'], 6); B((-1.6, 0, -.8), (2.3, 2.9, 3.2), f['pelo'])
    if f.get('boina'): B((-.2, .3, 3.1), (4.3, 4.1, 1.3), f['boina'], 8); B((2.6, .2, 2.7), (1.7, 2.4, .5), f['boina'], 6)
    return m
def hace(q):
    V.COL.clear(); f = FICHAS[q]; c = f['med']; pasa.limpia(); ar = pasa.esqueleto(q, [*P.huesos(c, G.N)[0]]); m = cuerpo(q, f); pasa.cuerpo('cuerpo', ar, np.concatenate(m.V), m.F, m.H, [V.COL[i] for i in m.M]); A = {**V.COMUN, 'senala': V.UNO['vecino']['senala'], 'da': V.UNO['vecina']['da']}
    if q == 'abuelo': b = {**V.D, 'inc': 8, 'lomo': 12, 'cab': -4}; A |= {'quieto': (2.8, 8, 1, V.respira(b)), 'camina': (1.1, 18, 1, V.paso(b, 11., 1.6, .64, .5, 2.))}
    for n, (d, fps, rep, g) in A.items(): k = round(d * fps); pasa.anima(ar, n, [P.huesos(c, g(i / k * (1 if rep else d)))[0] for i in range(k + 1)], k / d)
    pasa.guarda(q)
if __name__ == '__main__':
    for q in sys.argv[1:] or FICHAS: hace(q)
