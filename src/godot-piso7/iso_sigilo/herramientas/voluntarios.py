"""Los tres voluntarios que iban sin arma de fuego, ahora con una: la voluntaria con un revólver .38, el chofer con una escopeta de un caño y el pibe con una carabina .22. Conservan la maza, la pala y el caño.
Los cuerpos y las poses de siempre son los de iso_cap5/herramientas/gente5.py. El soldado no hace falta: ya tiene el FAL.    python3 iso_sigilo/herramientas/voluntarios.py [quién ...]"""
import os, sys
import numpy as np
AQUI = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [os.path.join(AQUI, '../../iso_cap5/herramientas')]
import gente5 as G5
import gente as G, vecinos as V
from gente5 import P, S, N, pasa
pasa.RAIZ = os.path.join(AQUI, '..')
T = lambda m, a, b, r, q, k, n=7: m.tubo(a, b, r, q, 'arma', k, 'arma', m=n)
C = lambda m, c, t, k, *g: m.caja(c, t, 'arma', k, 'arma', *g)
def revolver():
    m = V.M(); T(m, (-.1, 0, 1.), (-.1, 0, 7.6), .55, .5, '7c8492'); T(m, (.1, 0, .5), (.1, 0, 2.6), 1., 1., '8c94a4'); C(m, (1.2, 0, -.5), (1.4, .6, 1.), '7a4a2c', 20); C(m, (-.7, 0, 7.2), (.3, .15, .3), '3a3e48'); return m
def escopeta():
    m = V.M(); T(m, (-.2, 0, 3.), (-.2, 0, 23.), .66, .6, '30333b'); T(m, (.75, 0, 4.), (.75, 0, 17.), .5, .5, '3a3e48'); T(m, (.7, 0, 9.), (.7, 0, 14.), 1.1, 1.1, '7a4a2a') # la chimaza
    C(m, (.2, 0, 1.4), (1.1, .8, 2.6), '3a3e48'); T(m, (.7, 0, -.4), (1.6, 0, -2.8), .85, .85, '7a4a2a'); T(m, (1.5, 0, -2.4), (2.5, 0, -8.8), 1., 1.6, '7a4a2a'); return m
def carabina():
    m = V.M(); T(m, (-.1, 0, 4.), (-.1, 0, 22.), .42, .38, '30333b'); T(m, (.45, 0, 2.), (.35, 0, 12.), .95, .75, 'a06c3c'); C(m, (0, 0, 1.6), (.8, .6, 2.2), '3a3e48'); T(m, (-.1, 1., 2.2), (.5, 1.9, 1.4), .3, .4, '9aa0aa', 5) # el cerrojo
    C(m, (2., 0, 2.4), (1., .45, .8), '30333b'); T(m, (.6, 0, 0), (1.6, 0, -2.8), .8, .8, 'a06c3c'); T(m, (1.5, 0, -2.4), (2.3, 0, -8.2), .95, 1.45, 'a06c3c'); return m
FUEGO = {'voluntaria': ('revolver', revolver), 'chofer': ('escopeta', escopeta), 'pibe': ('carabina', carabina)}

# Con las dos manos en el revólver
BAJO = {**N, 'z': -.6, 'inc': 3, 'lomo': 5, 'cab': -2, 'pcx': -2.2, 'plx': 2., 'pcy': .6, 'ply': .6, 'mcx': 6., 'mcz': -7.6, 'mcy': -1.6, 'cc': 24, 'cl': 24, 'b': -52, 'bl': -8}
MIRA = {**N, 'z': -1.6, 'inc': 7, 'lomo': 4, 'giro': 4, 'tor': 2, 'cabg': -6, 'cab': 2, 'pcx': -4.6, 'pca': 6, 'plx': 4.4, 'pcy': 1., 'ply': .8, 'mcx': 11., 'mcz': -.2, 'mcy': -2.6, 'cc': 24, 'cl': 24, 'b': 0, 'bl': 0}
CORRE = {**BAJO, 'inc': 15, 'lomo': 9, 'cab': -10, 'mcz': -5.4, 'b': -30}
def dos_manos(c, p): return G.con_escopeta(c, p, .2)
CORTA = {
    'quietof': (2.4, 8, 1, G.quieto(BAJO)), 'caminaf': (.84, 20, 1, G.anda(BAJO, 17., 2.6, .6, .8, inc=3.)), 'corref': (.6, 24, 1, G.anda(CORRE, 21., 6., .38, 1.5, 3., gira=9.)),
    'agachadof': (2.4, 8, 1, G.quieto({**BAJO, **G.AG, 'mcz': -5.4})), 'agachado_caminaf': (1.05, 20, 1, G.anda({**BAJO, **G.AG, 'mcz': -5.4}, 14., 2.4, .62, .5)),
    'apunta': (2., 8, 1, G.quieto(MIRA, .25)), 'apunta_adelante': (.92, 20, 1, G.anda(MIRA, 13., 2., .62, .5, .4, gira=1.5)), 'apunta_atras': (.92, 20, 1, G.anda(MIRA, 12., 2., .62, .5, .4, gira=1.5, adelante=-1)),
    'apunta_costado': (.92, 20, 1, G.anda(MIRA, 13., 1.8, .62, .5, .4, gira=1., lado=True)),
    'tira': (.36, 30, 0, G.claves([(0, {**MIRA, 'mcx': 10., 'mcz': .8, 'b': 20, 'x': -.7}), (.05, {'mcx': 9.4, 'mcz': 1.6, 'b': 30, 'inc': 3, 'x': -1.}), (.18, {'mcx': 10.8, 'mcz': 0, 'b': 5, 'x': -.3}), (.36, {**MIRA, 'x': 0})])),
    # saca el tambor, vuelca las vainas y mete las nuevas
    'recarga': (1.9, 20, 0, G.claves([(0, MIRA), (.2, {**BAJO, 'mcx': 6.4, 'mcz': -3.4, 'b': 74, 'cab': 20, 'lomo': 10}), (.5, {'b': 84, 'mcz': -2.8}), (.7, {'b': -46, 'mcz': -4.6}), (1., {'b': -50, 'mcz': -4.2}), (1.2, {'b': -46, 'mcz': -4.8}), (1.45, {'b': -50, 'mcz': -4.2}), (1.6, {'b': 20, 'mcz': -3.4, 'bl': -20}), (1.9, MIRA)])),
}
LARGA = {n + ('f' if n in ('quieto', 'camina', 'corre', 'agachado', 'agachado_camina') else ''): (d, fps, rep, g) for n, (d, fps, rep, _, g) in G.TOMERO.items() if n in ('quieto', 'camina', 'corre', 'agachado', 'agachado_camina', 'apunta', 'apunta_adelante', 'apunta_atras', 'apunta_costado', 'tira', 'recarga')}
PLEA = G5.PELEA
# A los dos: tirar de alguien que tienen agarrado, y forcejear con el que lo agarró
COMUN = {
    'saca': (.8, 24, 0, G.claves([(0, PLEA), (.2, {**PLEA, 'x': 3., 'inc': 18, 'mcx': 10., 'mlx': 10., 'mcz': -.6, 'mlz': -.6, 'plx': 8., 'pcx': -4., 'b': 80}), (.36, {'x': 3.4, 'inc': 16}), (.56, {'x': -3.4, 'inc': -12, 'tor': 30, 'mcx': 5., 'mlx': 5., 'plx': 4., 'pcx': -7.}), (.8, {**PLEA, 'x': 0})])),
    'agarrado': (.7, 20, 1, lambda t: {**PLEA, 'dos': 0, 'z': -3.4 + .5 * S(t, 2), 'inc': -7 + 5 * S(t), 'lomo': 12, 'tor': 12 * S(t, 1, .2), 'lad': 5 * S(t, 1, .4), 'cab': -14, 'cabg': 16 * S(t, 1, .1), 'mcx': 7. + 1.6 * S(t, 2), 'mcz': -1.6, 'mcy': 1., 'mlx': 7. + 1.4 * S(t, 2, .3), 'mlz': -.8, 'mly': .6, 'b': 70 + 8 * S(t), 'pcx': -7., 'pca': 22, 'pcz': 1., 'plx': 5.}),
}
_guarda = pasa.guarda
def con_fuego(q):
    """Lo que falta, justo antes de guardar: el arma y sus poses, sobre el esqueleto que ya armó gente5."""
    import bpy
    c = G5.FICHAS[q]['med']; ar = next(o for o in bpy.data.objects if o.type == 'ARMATURE'); s = 'soldado' == q
    def pistas(A, f):
        for n, (d, fps, rep, g) in A.items(): k = round(d * fps); pasa.anima(ar, n, [f(c, g(i / k * (1 if rep else d))) for i in range(k + 1)], k / d)
    if not s:
        n, m = FUEGO[q][0], FUEGO[q][1](); pasa.cuerpo('fuego_' + n, ar, np.concatenate(m.V), m.F, m.H, [V.COL[i] for i in m.M]); pistas(*((CORTA, dos_manos) if q == 'voluntaria' else (LARGA, G.con_escopeta)))
    else: pistas({k: LARGA[k] for k in ('apunta_costado', 'recarga')}, G.con_escopeta)
    pistas(COMUN, lambda c, p: P.huesos(c, p)[0]); _guarda(q)
if __name__ == '__main__':
    pasa.guarda = con_fuego
    for q in sys.argv[1:] or [*FUEGO, 'soldado']: G5.hace(q)
