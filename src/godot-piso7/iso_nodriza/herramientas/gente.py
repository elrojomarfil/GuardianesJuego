"""Las dos Josefas de la nave (la del tubo, envuelta en una membrana pálida, y la de siempre con el arma de plasma) y el dron de adentro, con el color en los vértices.
Usa la Josefa del Cap. 6 (iso_cap6/herramientas/josefa.py) y el dron de Cris (herramientas/invasores.py).    python3 herramientas/gente.py"""
import os, sys, math
AQUI = os.path.dirname(os.path.abspath(__file__)); RAIZ = os.path.join(AQUI, '..'); sys.path[:0] = [os.path.join(RAIZ, '../iso_cap6/herramientas')]
import numpy as np
import josefa as J
V, A, pasa, D, L, S, cl = J.V, J.A, J.pasa, J.D, J.L, J.S, J.cl; pasa.RAIZ = RAIZ
AG = {**D, 'z': -4.6, 'inc': 26, 'lomo': 16, 'cab': -26, 'mcx': 5., 'mcz': -6.4, 'mlx': 5.4, 'mlz': -5.8, 'cc': 24, 'cl': 24, 'pcx': -3.4, 'plx': 3.8, 'b': -30}
FL = {**D, 'inc': -4, 'lomo': 4, 'cab': 12, 'mcx': 2.2, 'mcz': -9.6, 'mcy': 3.4, 'mlx': 2.6, 'mlz': -9.2, 'mly': 3.6, 'pcx': -1.6, 'pcz': .8, 'pca': 26, 'plx': 1.2, 'pla': 30}
NUEVAS = {'agachado': (2.2, 10, 1, 0, J.q(AG, .25)), 'agachado_camina': (1.0, 22, 1, 22, J.paso(AG, 11., 2., .62, .4, 1.4, 2., 26., luz=False)),
    'flota': (4., 8, 1, 0, lambda t: {**FL, 'z': .8 * S(t), 'cab': 12 + 3 * S(t, 1, .2), 'mcy': 3.4 + .5 * S(t, 1, .1), 'mly': 3.6 + .5 * S(t, 1, .3)}),
    'pelea': (.7, 24, 1, 0, lambda t: {**FL, 'z': .5 * S(t, 2), 'inc': 7 * S(t), 'tor': 16 * S(t, 1, .2), 'cab': -12, 'cabg': 18 * S(t, 1, .1), 'mcx': 7 + 2 * S(t, 2), 'mcz': 1., 'mlx': 7 - 2 * S(t, 2), 'mlz': .4, 'cc': 40, 'cl': 40, 'pcx': -3 + 3 * S(t), 'plx': 3 - 3 * S(t)}),
    'levanta': (2.2, 22, 0, 0, cl([(0, {**D, **A.BOCA}), (.5, {**D, **A.BOCA}), (1.1, {'z': -11., 'inc': 52, 'lomo': 18, 'cab': -10, 'pcx': -7., 'pca': 70, 'plx': -5., 'pla': 50, 'mcx': 7., 'mcz': -8., 'mlx': 7., 'mlz': -8.}), (1.7, {**AG, 'z': -7.}), (2.2, D)]))}
def plasma():
    """El arma no tiene gatillo: hueso, tripa y una luz azul en el lomo."""
    m = V.M(); m.huevo((.2, 0, 1.6), (1.3, .95, 3.), 'arma', 'c0c8c4', 'arma', 7); m.tubo((-.2, 0, 3.4), (-.3, 0, 6.6), .75, .4, 'arma', '4c5258', 'arma', m=7); m.huevo((1.4, 0, -.5), (1.4, .7, .9), 'arma', '6a5c50', 'arma', 6)
    [m.tubo((-.1, s * .8, .4), (-.25, s * .55, 5.4), .26, .18, 'arma', '6a5c50', 'arma', m=5) for s in (-1, 1)]; m.huevo((-.95, 0, 1.6), (.5, .5, 1.7), 'arma', '58f0ff', 'arma', 6); m.huevo((-.3, 0, 6.7), (.5, .5, .5), 'arma', '58f0ff', 'arma', 5); return m
def con_membrana(): # la membrana la cubre del cuello a los tobillos
    F = {**J.F, 'top': '8c9c9e', 'bot': '7e8e92', 'pie': J.F['piel']}; m = V.cuerpo(F); H, c = J.C['hombro'], J.C['cadera']; q = np.array((.5, 0, J.C['cab'] + 3.)); B = lambda p, r, k, n=7: m.huevo(q + np.array(p, float), r, 'cabeza', k, 'cabeza', n)
    B((-.9, 0, 1.6), (3.5, 3.5, 3.4), J.PELO); B((-.5, 0, 3.6), (3., 2.9, 1.9), J.PELO); [B((2.5, y, 3.), (1.2, 1.1, 1.), J.PELO2 if y else J.PELO, 6) for y in (-1.5, 0, 1.5)]; [B((.2, s * 2.9, 1.2), (1.5, .8, 1.7), J.PELO2, 6) for s in (-1, 1)]; B((3.3, 0, -1.9), (.6, .9, .4), '7a3434', 5)
    r = np.random.default_rng(3)
    for h, n, l, g in (('cola1', 15, 4.6, 2.3), ('cola2', 13, 4.8, 2.1)):
        for i in range(n): t = (i + .5) / n; w = i * 2.4; R = g * (.75 + .35 * math.sin(math.pi * t)); m.huevo((-l * t, math.cos(w) * R * .6, math.sin(w) * R * .6), r.uniform(1.25, 1.9), h, (J.PELO, J.PELO2, J.PELO)[i % 3], 'cabeza', 6)
    [m.tubo((.1, 0, z), (.1, 0, z + .8), 3.7, 3.7, 'pecho' if z > c + 6 else 'lomo', 'a8b6b6', 'torso', False, 1.12) for z in (c + 3., c + 6.6, H - 3.2)]
    for l, s in (('c', -1), ('l', 1)): m.tubo((-2.4, 0, H - 2.), (0, s * J.C['ancho_h'], H + .6), .8, .8, 'pecho', '9cacae', 'torso', m=6); m.tubo((0, s * J.C['ancho_c'], J.C['rodilla'] + 1.), (0, s * J.C['ancho_c'], J.C['rodilla'] + 2.), 2.35, 2.35, 'muslo' + l, 'a8b6b6', 'pierna' + l, False)
    return m
def hace(nombre, cuerpo, armas):
    V.COL.clear(); cuerpo = cuerpo(); armas = [(n, f()) for n, f in armas]; pasa.limpia(); O = J.huesos(D); ar = pasa.esqueleto('josefa', [*O, 'cola1', 'cola2'])
    for n, m in [('cuerpo', cuerpo)] + armas: pasa.cuerpo(n, ar, np.concatenate(m.V), m.F, m.H, [V.COL[i] for i in m.M])
    sirven = ('quieto0', 'camina0', 'corre0', 'apunta', 'apunta_adelante', 'apunta_atras', 'apunta_costado', 'tira', 'golpe', 'empuja', 'toma0', 'golpeada', 'susto', 'agarrada', 'muere')
    for n, (d, fps, rep, vel, f) in {**{k: J.ANIM[k] for k in sirven}, **NUEVAS}.items(): k = round(d * fps); pasa.anima(ar, n, J.con_cola([J.huesos(f(i / k * (1 if rep else d))) for i in range(k + 1)], k / d, rep, vel), k / d)
    pasa.guarda(nombre)
hace('josefa-tubo', con_membrana, []); hace('josefa', J.cuerpo, [('plasma', plasma)])
