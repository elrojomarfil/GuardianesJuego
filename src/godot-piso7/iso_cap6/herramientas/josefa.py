"""Josefa en 3D: morocha, colita alta de rulos con vincha mostaza, aros, remera borravino, cargo, la camisa de jean atada a la cintura y zapatillas blancas. Los huesos son los de la
pelea del juego, más dos de la colita, que se calcula como un resorte: por eso se mueve sola con cada paso.   python herramientas/josefa.py"""
import math
import numpy as np
import gente as G, vecinos as V
from vecinos import P, A, pasa, S, N
NIEVE = 'e6e0d4'; PELO, PELO2, VIN = '2c1a14', '4a2c20', 'd8a032'
F = dict(piel='8a5638', top='8a2c42', bot='6e6244', pie=NIEVE, pelo=PELO, med=P.medidas(.98, ancho_h=3.2, brazo=6., ante=6.1))
C = F['med']; COLA = np.array((-2.3, 0, C['cab'] + 6.4))
def cuerpo():
    m = V.cuerpo(F); H, c = C['hombro'], C['cadera']; q = np.array((.5, 0, C['cab'] + 3.)); B = lambda p, r, k, n=7, h='cabeza': m.huevo(q + np.array(p, float), r, h, k, 'cabeza', n)
    B((-.9, 0, 1.6), (3.5, 3.5, 3.4), PELO); B((-.5, 0, 3.6), (3., 2.9, 1.9), PELO); [B((2.5, y, 3.), (1.2, 1.1, 1.), PELO2 if y else PELO, 6) for y in (-1.5, 0, 1.5)]; [B((.2, s * 2.9, 1.2), (1.5, .8, 1.7), PELO2, 6) for s in (-1, 1)]
    m.tubo(q + (-.1, 0, 3.3), q + (.3, 0, 4.1), 3.6, 3.2, 'cabeza', VIN, 'cabeza', False, .97, m=16); [m.tubo(q + (.5, s * 3., -1.6), q + (.5, s * 3.25, -1.6), .85, .85, 'cabeza', 'e8b83c', 'cabeza', True, 1., m=7) for s in (-1, 1)]; B((3.3, 0, -1.9), (.6, .9, .4), '7a3434', 5)
    r = np.random.default_rng(3) # los rulos de la colita
    for h, n, l, g in (('cola1', 15, 4.6, 2.3), ('cola2', 13, 4.8, 2.1)):
        for i in range(n): t = (i + .5) / n; w = i * 2.4; R = g * (.75 + .35 * math.sin(math.pi * t)); m.huevo((-l * t, math.cos(w) * R * .6, math.sin(w) * R * .6), r.uniform(1.25, 1.9), h, (PELO, PELO2, PELO)[i % 3], 'cabeza', 6)
    m.tubo((.4, 0, 0), (-.6, 0, 0), 1.5, 1.6, 'cola1', VIN, 'cabeza')
    # la camisa atada, los bolsillos y la bandolera
    m.tubo((0, 0, c + 1.5), (0, 0, c + 3.2), 3.75, 3.6, 'pelvis', '4a6e96', 'torso', False, 1.1); m.caja((-3.3, 0, c - 2.2), (.6, 2.9, 3.6), 'pelvis', '4a6e96', 'torso'); [m.tubo((3.2, s * .6, c + 2.), (3.5, s * 1.9, c - 1.8), .8, .5, 'pelvis', '3c5c80', 'torso', m=6) for s in (-1, 1)]
    for l, s in (('c', -1), ('l', 1)): m.caja((0, s * (C['ancho_c'] + 1.9), c - 5.2), (1.7, .5, 1.6), 'muslo' + l, '5e5238', 'pierna' + l); m.caja((2.2, s * C['ancho_c'], 1.5), (1.1, 1.2, .5), 'pie' + l, 'c84a3e', 'pierna' + l)
    m.tubo((2.6, 2.6, H - .6), (3., -2.6, c + 4.), .5, .5, 'pecho', '5a3a22', 'torso', m=5); m.caja((-1.4, -4., c + .4), (2., .9, 1.8), 'pelvis', '6a4426', 'torso')
    return m
def pistola(): m = V.M(); m.caja((.1, 0, 1.6), (.75, .55, 2.5), 'arma', '3c444e', 'arma'); m.caja((.9, 0, -.2), (1., .5, .8), 'arma', '2a2e36', 'arma', 20); m.tubo((-.1, 0, 4.), (-.1, 0, 4.6), .35, .35, 'arma', '1a1c20', 'arma', m=5); return m
def revolver(): m = V.M(); m.tubo((.35, 0, .8), (.35, 0, 5.2), .32, .3, 'arma', '4a4e58', 'arma', m=6); m.tubo((.1, 0, .6), (.1, 0, 2.2), .72, .72, 'arma', '5a606c', 'arma', m=7); m.caja((.9, 0, -.4), (1.1, .55, .9), 'arma', '6a3e24', 'arma', 20); return m
def barreta(): m = V.M(); m.tubo((0, 0, -3.), (0, 0, 13.), .5, .5, 'arma', '4a5462', 'arma', m=6); m.tubo((0, 0, 13.), (1.7, 0, 14.6), .5, .4, 'arma', '4a5462', 'arma', m=6); m.tubo((0, 0, -3.), (0, 0, -1.), .6, .6, 'arma', '9a3a2a', 'arma', m=6); return m
def linterna(): m = V.M(); m.tubo((-1.8, 0, 0), (2., 0, 0), .75, .8, 'linterna', 'c83a2e', 'arma'); m.tubo((1.8, 0, 0), (3.2, 0, 0), .9, 1.3, 'linterna', '3a3a40', 'arma'); m.huevo((3.2, 0, 0), (.4, 1.15, 1.15), 'linterna', 'fff8e0', 'arma', 6); return m
def huesos(p):
    p = {**p}; lb, lbl = p.pop('lb', -8.), p.pop('lbl', 0.); O = P.huesos(C, p)[0]; f = (O['manol'] @ np.array((0, C['ancho_h'], C['hombro'] - C['brazo'] - C['ante'] - .8, 1.)))[:3]; T = np.eye(4); T[:3, :3] = P.rot('z', -lbl) @ P.rot('y', -lb); T[:3, 3] = f + T[:3, 0] * 1.2; O['linterna'] = T; return O
def con_cola(L, fps, rep, vel=0.):
    """La colita: dos tramos que quieren quedar atrás y caídos, con inercia. vel: a cuántos píxeles por segundo va."""
    n = len(L); vuelta = 3 if rep else 1; p1 = p2 = None; v1 = v2 = np.zeros(3); sub = 6; dt = 1 / fps / sub; g = np.array((-.10 * vel - 14., 0, -52.))
    Hs = [O['cabeza'] for O in L]; at = lambda M: (M @ np.array((*COLA, 1.)))[:3]
    for w in range(vuelta):
        for i in range(n if w == vuelta - 1 or not rep else n - 1):
            a = at(Hs[i]); b = at(Hs[i - 1 if i else (n - 2 if rep else 0)]); R = Hs[i][:3, :3]; q1 = a + R @ (-4.0, 0, 1.6); 
            if p1 is None: p1 = q1; p2 = a + R @ (-7., 0, -2.)
            for k in range(sub):
                o = b + (a - b) * (k + 1) / sub; e = o + R @ (-4.2, 0, 1.0); v1 = v1 + ((e - p1) * 260 + g - v1 * 9) * dt; p1 = p1 + v1 * dt; d = p1 - o; p1 = o + d / np.linalg.norm(d) * 4.4
                e2 = p1 + (p1 - o) * .55 + np.array((-1., 0, -2.6)); v2 = v2 + ((e2 - p2) * 130 + g - v2 * 7) * dt; p2 = p2 + v2 * dt; d = p2 - p1; p2 = p1 + d / np.linalg.norm(d) * 4.6
            if w == vuelta - 1:
                for h, u, z in (('cola1', a, p1), ('cola2', p1, p2)): x = u - z; x = x / np.linalg.norm(x); y = np.cross((0, 0, 1.), x); y = y / max(np.linalg.norm(y), 1e-6); T = np.eye(4); T[:3, :3] = np.stack([x, y, np.cross(x, y)], 1); T[:3, 3] = u; L[i][h] = T
    return L
D = {**N, 'inc': 1, 'lomo': 2, 'mcx': 1., 'mcz': -11., 'mcy': 1.5, 'mlx': 1., 'mlz': -11., 'mly': 1.5, 'cc': 14, 'cl': 14, 'pcx': -.8, 'plx': 1., 'b': -80, 'bl': 0, 'lb': -70.}
L = {**D, 'mlx': 6.4, 'mlz': -5.6, 'mly': .2, 'cl': 22, 'lb': -10., 'lomo': 4, 'z': -.4, 'mcx': 1.6, 'mcz': -10.6, 'b': -66} # la linterna adelante, la otra mano baja
ALU = {**L, 'mlx': 8.6, 'mlz': -1.4, 'mly': -.8, 'giro': -10, 'tor': -8, 'cabg': 16, 'inc': 4, 'pcx': -3.4, 'plx': 3.4, 'z': -1.}
AP = {**N, 'z': -1.4, 'inc': 6, 'lomo': 5, 'tor': 6, 'giro': 14, 'cabg': -18, 'cabl': 4, 'pcx': -4.4, 'pca': 6, 'plx': 4.2, 'pcy': .8, 'ply': .5, 'mcx': 11.4, 'mcz': -.6, 'mcy': -1.6, 'cc': 26, 'mlx': 8.6, 'mlz': -3.6, 'mly': -2.6, 'cl': 30, 'b': 0, 'bl': 0, 'lb': -3.} # brazo derecho y la linterna cruzada por debajo
def paso(b, largo, alza, pisa, baja, bra, gira=5., inc=0., adelante=1, lado=False, luz=True):
    f = G.anda(b, largo, alza, pisa, baja, 0., inc, gira, adelante, lado)
    def g(t):
        p = f(t); s = S(t, 1, .25); p['mcx'] = b['mcx'] - bra * s; p['mcz'] = b['mcz'] + abs(s) * bra * .25; 
        if luz: p['mlz'] = b['mlz'] + .4 * S(t, 2); p['lb'] = b['lb'] + 2 * S(t, 2, .1)
        else: p['mlx'] = b['mlx'] + bra * s; p['mlz'] = b['mlz'] + abs(s) * bra * .25
        return p
    return g
R0 = {**D, 'inc': 13, 'lomo': 7, 'cab': -10, 'mcx': 2., 'mcz': -6.8, 'mlx': 2., 'mlz': -6.8, 'cc': 24, 'cl': 24, 'b': -10}; R1 = {**R0, 'mlx': 7., 'mlz': -3.6, 'mly': .4, 'lb': -12.}
q = G.quieto; cl = lambda l: (lambda t: pasa.curva(l, t))
BANCO = {**D, 'z': -3., 'inc': 27, 'lomo': 9, 'cab': -20, 'mcx': 9.4, 'mcz': -3.2, 'mcy': .6, 'mlx': 9.4, 'mlz': -3.2, 'mly': .6, 'cc': 22, 'cl': 22, 'b': 60}
def SOGA(t): k = .5 - .5 * math.cos(t * math.tau); return {**D, 'z': -1. - 3.4 * k, 'inc': 2 + 9 * k, 'lomo': 2 + 9 * k, 'cab': -26 + 18 * k, 'mcx': 4.4, 'mcz': 11. - 13. * k, 'mcy': -1.6, 'mlx': 4.2, 'mlz': 8.6 - 13. * k, 'mly': -2., 'cc': 24, 'cl': 24, 'pcx': -3., 'plx': 3., 'b': 90}
ANIM = { # segundos, cuadros por segundo, se repite, a qué velocidad va, la pose
    'quieto0': (2.4, 10, 1, 0, q(D)), 'camina0': (.88, 24, 1, 42, paso(D, 16., 2.6, .6, .7, 3.6, luz=False)), 'corre0': (.58, 28, 1, 90, paso(R0, 21., 6., .38, 1.5, 5., 9., luz=False)),
    'quieto': (2.4, 10, 1, 0, q(L)), 'camina': (.88, 24, 1, 42, paso(L, 16., 2.6, .6, .7, 2.6)), 'corre': (.58, 28, 1, 90, paso(R1, 21., 6., .38, 1.5, 4., 9.)), 'alumbra': (2., 10, 1, 0, q(ALU, .25)), 'alumbra_anda': (.95, 22, 1, 25, paso(ALU, 12., 2., .62, .5, .8, 2.)),
    'apunta': (2., 10, 1, 0, q(AP, .25)), 'apunta_adelante': (.95, 22, 1, 25, paso(AP, 12., 2., .62, .5, .2, 1.5)), 'apunta_atras': (.95, 22, 1, -25, paso(AP, 12., 2., .62, .5, .2, 1.5, adelante=-1)), 'apunta_costado': (.95, 22, 1, 0, paso({**AP, 'giro': 6}, 12., 1.8, .62, .5, .2, 1., lado=True)),
    'tira': (.3, 30, 0, 0, cl([(0, {**AP, 'mcx': 10., 'mcz': .8, 'b': 17, 'x': -.7}), (.05, {'mcx': 9.6, 'mcz': 1.4, 'b': 24, 'inc': 2, 'x': -1.}), (.16, {'mcx': 11., 'mcz': -.4, 'b': 5, 'x': -.3}), (.3, {**AP, 'x': 0})])),
    'recarga': (1.35, 22, 0, 0, cl([(0, AP), (.2, {**L, 'mcx': 6., 'mcz': -4., 'b': 36, 'cab': 16, 'mlx': 6., 'mlz': -5., 'mly': -1.6, 'lb': 20.}), (.42, {'mcz': -3.6, 'b': 44}), (.6, {'mlx': 1., 'mlz': -11., 'mly': 1.6, 'lb': -40.}), (.88, {'mlx': 6., 'mlz': -5.6, 'mly': -2., 'lb': 40.}), (.98, {'mlz': -4.4, 'mcz': -3.2, 'b': 50}), (1.12, {'mlx': 6.4, 'mlz': -4., 'b': 30}), (1.35, AP)])),
    'golpe': (.55, 26, 0, 0, cl([(0, L), (.14, {'x': -1.6, 'z': -2., 'tor': 26, 'giro': 20, 'mcx': -2., 'mcz': 1.6, 'mcy': 2.6, 'b': 70, 'cabg': -30, 'plx': 4.}), (.25, {'x': 4., 'z': -3., 'inc': 15, 'tor': -28, 'giro': -8, 'mcx': 11.4, 'mcz': -1.6, 'mcy': -1.6, 'b': -8, 'cabg': 20, 'plx': 8., 'pca': 40, 'pcz': 2.}), (.34, {'x': 4.4, 'inc': 18, 'tor': -34}), (.55, {**L, 'x': 0})])),
    'barretazo': (.7, 26, 0, 0, cl([(0, L), (.2, {'x': -1.8, 'z': -1., 'inc': -6, 'tor': 32, 'giro': 24, 'mcx': -2.4, 'mcz': 6.4, 'mcy': 3., 'cc': 60, 'b': 150, 'cabg': -34, 'plx': 3.}), (.32, {'x': 3.6, 'z': -3., 'inc': 16, 'tor': -26, 'giro': -6, 'mcx': 10.6, 'mcz': -1., 'mcy': -1.4, 'b': 14, 'cabg': 20, 'plx': 8., 'pca': 40, 'pcz': 2.}), (.42, {'x': 4., 'inc': 22, 'tor': -38, 'mcx': 9., 'mcz': -6., 'b': -46}), (.7, {**L, 'x': 0})])),
    'empuja': (.55, 26, 0, 0, cl([(0, L), (.12, {'x': -2., 'z': -2.6, 'inc': 4, 'lomo': 12, 'mcx': 3., 'mcz': -3., 'mcy': .4, 'mlx': 3., 'mlz': -3., 'b': 60, 'lb': 60., 'plx': 4.}), (.21, {'x': 5., 'z': -3.4, 'inc': 24, 'lomo': 8, 'mcx': 11.8, 'mcz': -1., 'mlx': 11.8, 'mlz': -1., 'plx': 11., 'pcx': -7., 'pca': 44, 'pcz': 2.4, 'cab': -22}), (.32, {'x': 5.6, 'inc': 26}), (.55, {**L, 'x': 0})])),
    # el Cap. 6: empujar un banco, sostener la puerta, tirar de la soga
    'banco': (.9, 22, 1, 25, paso(BANCO, 13., 2.4, .6, .6, 0., 2., 27., luz=False)), 'sostiene': (.7, 20, 1, 0, lambda t: {**BANCO, 'inc': 25 + 3 * S(t, 2), 'x': .4 * S(t, 2), 'pcx': -8., 'pca': 22, 'plx': 1.}), 'soga': (1., 22, 1, 0, SOGA),
    'toma': (.7, 22, 0, 0, cl([(0, L), (.24, {'mcx': 9.6, 'mcz': -6., 'inc': 14, 'lomo': 12, 'cab': 10, 'b': -10}), (.42, {'mcx': 9.2, 'mcz': -5.6}), (.7, L)])), 'toma0': (.7, 22, 0, 0, cl([(0, D), (.24, {'mcx': 9.6, 'mcz': -6., 'inc': 14, 'lomo': 12, 'cab': 10}), (.42, {'mcx': 9.2, 'mcz': -5.6}), (.7, D)])),
    'golpeada': (.42, 26, 0, 0, cl([(0, L), (.06, {'x': -2.4, 'inc': -12, 'lomo': -6, 'cab': -20, 'tor': -22, 'mlx': 3., 'lb': 30.}), (.18, {'x': -4., 'z': -2.8, 'inc': 4, 'lomo': 20, 'cab': 8, 'pcx': -9.}), (.42, {**L, 'x': 0})])),
    'susto': (.5, 26, 0, 0, cl([(0, L), (.08, {'x': -1.6, 'z': -1.4, 'inc': -8, 'cab': -8, 'mlx': 4.6, 'mlz': -2., 'mcx': 4., 'mcz': -2.}), (.3, {'x': -2.4, 'pcx': -5.}), (.5, {**L, 'x': 0})])),
    'agarrada': (.62, 24, 1, 0, lambda t: {**L, 'z': -3.4 + .5 * S(t, 2), 'inc': -9 + 5 * S(t), 'lomo': 10, 'tor': 13 * S(t, 1, .2), 'lad': 5 * S(t, 1, .4), 'cab': -16, 'cabg': 18 * S(t, 1, .1), 'mcx': 8.4 + 1.4 * S(t, 2), 'mcz': -.4, 'mcy': -.6, 'mlx': 8.2 - 1.4 * S(t, 2), 'mlz': -.8, 'mly': -.6, 'b': 70, 'lb': 50 + 14 * S(t), 'pcx': -7., 'pca': 22, 'pcz': 1., 'plx': 5.}),
    # la mujer se le cuelga de la espalda: doblada, tironea para los dos lados
    'colgada': (.62, 24, 1, 0, lambda t: {**L, 'z': -4.2 + .6 * S(t, 2), 'inc': 20 + 5 * S(t, 2, .2), 'lomo': 20, 'tor': 20 * S(t, 1, .2), 'giro': 9 * S(t), 'lad': 8 * S(t, 1, .4), 'cab': -14, 'cabg': 24 * S(t, 1, .1), 'mcx': 3.4 + 1.6 * S(t, 2), 'mcz': 2.6, 'mcy': 1.2, 'cc': 70, 'mlx': 4.4 - 2 * S(t), 'mlz': -4.6, 'mly': 2.4, 'b': 60, 'lb': 20 + 30 * S(t), 'pcx': -5., 'pca': 14, 'plx': 5.}),
    # Nélida la tiene de la muñeca: tira para atrás con todo el cuerpo
    'muneca': (.8, 24, 1, 0, lambda t: {**L, 'x': -1. * S(t), 'z': -3.6 + .5 * S(t, 2), 'inc': -17 - 5 * S(t), 'lomo': 6, 'tor': -20, 'cab': 4, 'cabg': 14, 'mcx': 11.6, 'mcz': -1.6 + .8 * S(t, 2), 'mcy': -.4, 'cc': 8, 'mlx': 3.2, 'mlz': -6.6, 'mly': 2.8, 'b': -30, 'lb': 0 + 14 * S(t, 2), 'pcx': 5.5, 'pca': -10, 'plx': -6., 'pla': 14}),
    'muere': (1.2, 24, 0, 0, cl([(0, L), (.18, {'z': -5., 'inc': 8, 'lomo': 20, 'cab': 14}), (.42, {'z': -10.6, 'inc': 2, 'lomo': 20, 'cab': 26, 'pcx': -8., 'pca': 76, 'plx': -9., 'pla': 80, 'mcz': -9.}), (.72, {'z': -12., 'x': 4., 'inc': 50, 'lomo': 20, 'mcx': 6.}), (.86, {**A.BOCA, 'b': 0, 'bl': -60, 'mcx': 5., 'mcz': 2., 'lb': 0.}), (1.2, A.BOCA)])),
}
# el sigilo: agachada, las dos manos adelante, y el agarre por la espalda, que es el de Tomero. Las mismas que en iso_edificio/herramientas/josefa.py
AGA = {**L, 'z': -4.8, 'inc': 26, 'lomo': 16, 'cab': -26, 'mcx': 5.6, 'mcz': -6.4, 'mcy': .6, 'mlx': 5.4, 'mlz': -6.6, 'mly': -.4, 'cc': 26, 'cl': 24, 'pcx': -3.4, 'plx': 3.8, 'b': -20, 'lb': -46.}
ANIM |= {'agachado': (2.2, 10, 1, 0, q(AGA, .25)), 'agachado_camina': (1.0, 22, 1, 22, paso(AGA, 11., 2., .62, .4, .8, 2., 26.))}
def ahorca():
    import importlib.util as iu, os
    e = iu.spec_from_file_location('gente5_iso', os.path.join(G.AQUI, '../../iso_cap5/herramientas/gente5.py')); m = iu.module_from_spec(e); e.loader.exec_module(m); return m.SIGILO['ahorca']
if __name__ == '__main__':
    d_, fps_, _, f_ = ahorca(); ANIM['ahorca'] = (d_, fps_, 0, 0, lambda t: {'lb': -60., **f_(t)})
    V.COL.clear(); pasa.limpia(); O = huesos(D); ar = pasa.esqueleto('josefa', [*O, 'cola1', 'cola2'])
    for n, m in (('cuerpo', cuerpo()), ('pistola', pistola()), ('revolver', revolver()), ('barreta', barreta()), ('linterna', linterna())): pasa.cuerpo(n, ar, np.concatenate(m.V), m.F, m.H, [V.COL[i] for i in m.M])
    for n, (d, fps, rep, vel, f) in ANIM.items(): k = round(d * fps); pasa.anima(ar, n, con_cola([huesos(f(i / k * (1 if rep else d))) for i in range(k + 1)], k / d, rep, vel), k / d)
    pasa.guarda('josefa')
