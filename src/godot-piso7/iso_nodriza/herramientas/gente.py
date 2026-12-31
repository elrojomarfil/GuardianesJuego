"""Las dos Josefas de la nave (la del tubo, envuelta en una membrana pálida, y la del traje de viajera con el arma de plasma), con el color en los vértices.
Usa la Josefa del Cap. 6 (iso_cap6/herramientas/josefa.py).    python3 herramientas/gente.py"""
import os, sys, math
AQUI = os.path.dirname(os.path.abspath(__file__)); RAIZ = os.path.join(AQUI, '..'); sys.path[:0] = [os.path.join(RAIZ, '../iso_cap6/herramientas')]
import numpy as np
import josefa as J
import importlib.util as iu
_e = iu.spec_from_file_location('gente5_iso', os.path.join(RAIZ, '../iso_cap5/herramientas/gente5.py')); G5 = iu.module_from_spec(_e); _e.loader.exec_module(G5) # el agarre por la espalda es el de Tomero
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
TRAJE, TRAJE2, OSCURO, NARANJA, LUZ = 'd6dbe0', 'aab4bf', '262c3a', 'e0622e', '7ef4ff'
def con_traje():
    """El traje de viajera (pedido de Cris, 31/12/2026): claro y ajustado, con placas, el aro del cuello para el casco, la espalda con el aire y unas líneas de luz celeste. La colita queda afuera."""
    m = V.cuerpo({**J.F, 'top': TRAJE, 'bot': TRAJE, 'pie': OSCURO}); H, c, Y = J.C['hombro'], J.C['cadera'], J.C['ancho_h']; q = np.array((.5, 0, J.C['cab'] + 3.)); B = lambda p, r, k, n=7: m.huevo(q + np.array(p, float), r, 'cabeza', k, 'cabeza', n)
    B((-.9, 0, 1.6), (3.5, 3.5, 3.4), J.PELO); B((-.5, 0, 3.6), (3., 2.9, 1.9), J.PELO); [B((2.5, y, 3.), (1.2, 1.1, 1.), J.PELO2 if y else J.PELO, 6) for y in (-1.5, 0, 1.5)]; [B((.2, s * 2.9, 1.2), (1.5, .8, 1.7), J.PELO2, 6) for s in (-1, 1)]; B((3.3, 0, -1.9), (.6, .9, .4), '7a3434', 5)
    r = np.random.default_rng(3)
    for h, n, l, g in (('cola1', 15, 4.6, 2.3), ('cola2', 13, 4.8, 2.1)):
        for i in range(n): t = (i + .5) / n; w = i * 2.4; R = g * (.75 + .35 * math.sin(math.pi * t)); m.huevo((-l * t, math.cos(w) * R * .6, math.sin(w) * R * .6), r.uniform(1.25, 1.9), h, (J.PELO, J.PELO2, J.PELO)[i % 3], 'cabeza', 6)
    m.tubo((.4, 0, 0), (-.6, 0, 0), 1.5, 1.6, 'cola1', NARANJA, 'cabeza')
    # los auriculares con su luz
    m.tubo(q + (-.1, 0, 3.3), q + (.1, 0, 4.), 3.6, 3.3, 'cabeza', TRAJE2, 'cabeza', False, .97, m=16)
    for s in (-1, 1): m.tubo(q + (.2, s * 2.9, .2), q + (.2, s * 3.9, .2), 1.25, 1.1, 'cabeza', OSCURO, 'cabeza', m=8); B((.2, s * 4., .2), (.6, .3, .6), LUZ, 5)
    # el aro del casco, el pecho y la cintura
    m.tubo((.2, 0, H + .3), (.3, 0, H + 1.6), 3.7, 3.4, 'pecho', OSCURO, 'torso', False, 1.08, m=16); m.tubo((.3, 0, H + 1.5), (.3, 0, H + 2.1), 3.75, 3.6, 'pecho', TRAJE2, 'torso', False, 1.08, m=16)
    m.huevo((.5, 0, H - 3.4), (3.5, 3.9, 3.), 'pecho', TRAJE, 'torso', 11); m.caja((3.75, 0, H - 3.4), (.5, 1.7, 1.3), 'pecho', OSCURO, 'torso'); m.caja((4.2, 0, H - 3.4), (.2, .95, .55), 'pecho', LUZ, 'torso')
    [m.tubo((3.3, s * 1.9, H - 1.), (3.1, s * 2.5, c + 4.2), .42, .42, 'pecho', NARANJA, 'torso', m=5) for s in (-1, 1)]; [m.tubo((0, s * 3.1, H - 5.4), (0, s * 2.9, c + 2.8), 1., .9, 'lomo', OSCURO, 'torso', m=6) for s in (-1, 1)]
    m.tubo((0, 0, c + 1.6), (0, 0, c + 3.), 3.7, 3.6, 'pelvis', OSCURO, 'torso', False, 1.08); m.caja((3.7, 0, c + 2.3), (.3, 1.1, .6), 'pelvis', NARANJA, 'torso'); [m.caja((.2, s * 3.9, c + 1.2), (1.5, .7, 1.4), 'pelvis', TRAJE2, 'torso') for s in (-1, 1)]
    # la espalda: la caja del aire, dos tubos y la línea de luz
    m.caja((-4.1, 0, H - 4.), (1.2, 2.5, 3.4), 'pecho', TRAJE2, 'torso'); [m.tubo((-5.1, s * 1.5, H - 6.6), (-5.1, s * 1.5, H - 1.6), 1.05, 1.05, 'pecho', TRAJE, 'torso', m=8) for s in (-1, 1)]; [m.tubo((-5.1, s * 1.5, H - 2.6), (-5.1, s * 1.5, H - 1.9), 1.2, 1.2, 'pecho', NARANJA, 'torso', m=8) for s in (-1, 1)]; m.caja((-5.6, 0, H - 4.), (.3, .4, 2.4), 'pecho', LUZ, 'torso')
    for l, s in (('c', -1), ('l', 1)):
        a = np.array((0, s * Y, H)); b = a - (0, 0, J.C['brazo']); d = b - (0, 0, J.C['ante']); g = 'brazo' + l
        m.huevo(a + (0, s * .5, .1), (2.5, 2.1, 1.9), 'brazo' + l, TRAJE, g, 9); m.tubo(a - (0, 0, 1.7), a - (0, 0, 2.5), 2.1, 2.05, 'brazo' + l, NARANJA, g, False); m.huevo(b, (1.75, 1.75, 1.5), 'ante' + l, OSCURO, g, 7)
        m.tubo(b - (0, 0, .9), d + (0, 0, .6), 1.75, 1.6, 'ante' + l, TRAJE, g); m.tubo(d + (0, 0, 1.7), d + (0, 0, 1.1), 1.8, 1.8, 'ante' + l, LUZ, g, False); m.tubo(d + (0, 0, .9), d, 1.75, 1.7, 'ante' + l, OSCURO, g); m.huevo(d - (0, 0, .9), (1.7, 1.45, 1.8), 'mano' + l, OSCURO, g, 7)
        y = s * J.C['ancho_c']; k, t = J.C['rodilla'], J.C['tobillo']; g = 'pierna' + l; m.tubo((0, y + s * 2.1, c - 1.), (0, y + s * 1.85, k + 1.4), .42, .4, 'muslo' + l, OSCURO, g, m=5)
        m.huevo((1., y, k + .1), (1.7, 1.9, 1.7), 'pierna' + l, OSCURO, g, 8); m.caja((2.3, y, k + .1), (.4, 1., .8), 'pierna' + l, TRAJE2, g); m.tubo((0, y, t + 3.6), (0, y, t - .6), 2.2, 2.1, 'pierna' + l, TRAJE2, g); m.tubo((0, y, t + 3.6), (0, y, t + 2.9), 2.35, 2.35, 'pierna' + l, LUZ, g, False); m.caja((1.3, y, .55), (2.9, 1.75, .55), 'pie' + l, NARANJA, g)
    return m
def prende(ob):
    """Lo que es LUZ se marca con el alfa del color: el shader lo deja encendido."""
    col = ob.data.color_attributes['Color']; c = np.zeros(len(col.data) * 4, 'f4'); col.data.foreach_get('color_srgb', c); c = c.reshape(-1, 4); k = np.array([int(LUZ[i:i + 2], 16) / 255 for i in (0, 2, 4)]); c[np.abs(c[:, :3] - k).max(1) < .02, 3] = .5; col.data.foreach_set('color_srgb', c.ravel())
def hace(nombre, cuerpo, armas):
    V.COL.clear(); cuerpo = cuerpo(); armas = [(n, f()) for n, f in armas]; pasa.limpia(); O = J.huesos(D); ar = pasa.esqueleto('josefa', [*O, 'cola1', 'cola2'])
    for n, m in [('cuerpo', cuerpo)] + armas: prende(pasa.cuerpo(n, ar, np.concatenate(m.V), m.F, m.H, [V.COL[i] for i in m.M]))
    sirven = ('quieto0', 'camina0', 'corre0', 'apunta', 'apunta_adelante', 'apunta_atras', 'apunta_costado', 'tira', 'golpe', 'empuja', 'toma0', 'golpeada', 'susto', 'agarrada', 'muere')
    for n, (d, fps, rep, vel, f) in {**{k: J.ANIM[k] for k in sirven}, **NUEVAS}.items(): k = round(d * fps); pasa.anima(ar, n, J.con_cola([J.huesos(f(i / k * (1 if rep else d))) for i in range(k + 1)], k / d, rep, vel), k / d)
    d, fps, _, f = G5.SIGILO['ahorca']; k = round(d * fps); pasa.anima(ar, 'ahorca', J.con_cola([J.huesos(f(i / k * d)) for i in range(k + 1)], k / d, 0, 0.), k / d)
    pasa.guarda(nombre)
hace('josefa-tubo', con_membrana, []); hace('josefa', con_traje, [('plasma', plasma)])
