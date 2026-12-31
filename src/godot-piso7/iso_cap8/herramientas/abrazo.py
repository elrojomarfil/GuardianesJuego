"""Clara y Espe para el Cap. 8: las mismas de antes, más el abrazo. Clara, ya con ropa prestada en lugar de la bata del hospital (el buzo es del celeste de la bata, para reconocerla).
    python herramientas/abrazo.py clara_ropa ; python herramientas/abrazo.py espe        deja modelos/<quién>.glb. De a una: usan carpetas distintas."""
import math, os, sys
YO = os.path.dirname(os.path.abspath(__file__)); q = sys.argv[1]; sys.path.insert(0, os.path.join(YO, '..', '..', 'iso_edificio' if q == 'espe' else 'iso_cap5', 'herramientas'))
import numpy as np
import pasa; pasa.RAIZ = os.path.join(YO, '..')
import vecinos as V
P, S, N = V.P, V.S, V.N
V.COL.clear(); pasa.limpia()
if q == 'espe':
    import espe as E
    c = E.C; m = E.cuerpo(); A = {**E.ANIM, 'abraza': (2.6, 10, 1, lambda t: {**E.D, 'x': 1.2, 'z': -.3, 'inc': 13, 'lomo': 6, 'cab': 6 + 2 * S(t), 'cabg': 26, 'mcx': 5.4, 'mcz': .8 + .2 * S(t), 'mcy': -1.2, 'mlx': 5.4, 'mlz': 1.4 + .2 * S(t), 'mly': -1.2, 'cc': 26, 'cl': 26})}
else:
    import gente_hospital as H
    f = {**H.FICHAS['clara'], 'top': '7fa4ae', 'bot': '4a5470', 'pie': '6a4a3a', 'corto': False, 'bata': None, 'venda': False}; c = f['med']; m = H.cuerpo(f); D = {**V.D, 'lomo': 4}
    HINCADA = {**N, 'z': -9.4, 'inc': 9, 'lomo': 13, 'cab': 16, 'pcx': -7.6, 'pca': 76, 'plx': 5.4, 'pla': 0, 'mcx': 6.6, 'mcz': -3., 'mcy': -1.8, 'mlx': 6.4, 'mlz': -1.2, 'mly': -1.8, 'cc': 40, 'cl': 40}
    BAJO = {**D, **H.G.AG, 'cab': -26} # agachada detrás de Tomero
    A = {'agachado': (2.4, 8, 1, V.respira(BAJO)), 'agachado_camina': (1.05, 20, 1, V.paso(BAJO, 14., 1.2, .5, .5, 2.)), 'quieto': (2.4, 8, 1, V.respira(D)), 'camina': (.98, 20, 1, V.paso(D, 14.5, 2.2, .6, .7, 3.)), 'corre': (.64, 24, 1, V.paso({**D, 'inc': 12, 'mcz': -7.4, 'mlz': -7.4, 'mcx': 1.6, 'mlx': 1.6}, 19., 5., .4, 1.2, 4.6)), 'habla': V.COMUN['habla'], 'sentado': V.COMUN['sentado'], 'asustada': H.UNO['clara']['asustada'],
        'sufre': (.5, 24, 0, H.G.claves([(0, D), (.08, {**D, 'x': -3., 'inc': -8, 'cab': -14, 'tor': -20}), (.24, {**D, 'x': -4., 'z': -4., 'inc': 12, 'lomo': 22, 'pcx': -7.}), (.5, D)])), 'abraza': (2.6, 10, 1, lambda t: {**HINCADA, 'lomo': 13 + S(t), 'cab': 16 + 2 * S(t), 'mlz': -1.2 + .5 * S(t, 2)})}
ar = pasa.esqueleto(q, list(P.huesos(c, N)[0])); pasa.cuerpo('cuerpo', ar, np.concatenate(m.V), m.F, m.H, [V.COL[i] for i in m.M])
for n, (d, fps, rep, g) in A.items(): k = round(d * fps); pasa.anima(ar, n, [P.huesos(c, g(i / k * (1 if rep else d)))[0] for i in range(k + 1)], k / d)
pasa.guarda(q)
