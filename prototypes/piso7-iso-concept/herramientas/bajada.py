# PROTOTYPE - NOT FOR PRODUCTION
"""La escalera de emergencia entera, del 5 a la planta baja, para la bajada (scripts/bajada.gd). El palier del 5 está a la altura 0 y cada piso baja 2,88 m.
Cada parte es una pieza aparte (p: el palier; a: el tramo al descanso; d: el descanso; b: el tramo al palier de abajo): las que quedan por encima de Josefa se bajan, para que no tapen."""
from edificio import *
from edificio import _base
from escalera import ANCHO, LARGO, N, BAJA
O, PISO_, CADA = 1.5, 2.88, 2.2 / N # corrida para que entre el pasillo que se ve por cada puerta
NOMBRES = ('5', '4', '3', '2', '1', 'pb')
def y_(k): return -PISO_ * k
def suelta(y): _base[0] = y
def losa(a, b, c, d, y): suelta(y - .12); caja((a + b) / 2, y - .12, (c + d) / 2, b - a, .12, d - c, 'hormigon', lados='tfbdip')
def tramo_(x, z0, dz, y): # ocho escalones desde z0, bajando
    for i in range(N):
        yy = y - BAJA * (i + 1); z = z0 + dz * CADA * (i + .5); suelta(yy - .02); caja(x, yy - .02, z, 1.24, BAJA + .02, CADA + .02, 'hormigon', tapa='hormigon', lados='tfbdip'); caja(x, yy + BAJA, z + dz * (CADA / 2 - .03), 1.2, .006, .04, 'c8a83a')
def baranda(x, z0, z1, a, b):
    for t in np.linspace(0, 1, 9): y = a + (b - a) * t; suelta(y); tubo((x, y - .1, z0 + (z1 - z0) * t), (x, y + .9, z0 + (z1 - z0) * t), .012, .012, '2c3a36', 4)
    for i in range(8): t, u = i / 8, (i + 1) / 8; suelta(a + (b - a) * u); tubo((x, a + (b - a) * t + .9, z0 + (z1 - z0) * t), (x, a + (b - a) * u + .9, z0 + (z1 - z0) * u), .028, .028, '7a2a22', 6)
def hace():
    empieza({'bajada': (O, O, O + ANCHO, O + LARGO), 'nicho': (O + .8, .5, O + 1.9, O)}, {}, {}, [])
    g = .1; W = 'paredescalera'
    for q in ((-g, -g, .86, 0), (1.84, -g, ANCHO + g, 0), (-g, -g, 0, LARGO + g), (ANCHO, -g, ANCHO + g, LARGO + g), (-g, LARGO, ANCHO + g, LARGO + g)): solido.append(tuple(v + O for v in q))
    VENTANAS.append({'eje': 'v', 'l': O, 'a': O + 2.2, 'b': O + 3.4, 'y0': .9, 'y1': 2.15, 'cuarto': 'bajada', 'muro': ''})
    with con(O, O):
        for k, nom in enumerate(NOMBRES):
            y = y_(k); alto = 2.5 if k == 0 else PISO_; en('muro'); suelta(y); r = (0, y, 0)
            f = lambda a, b, c, d: cara([(a, y + c, 0), (b, y + c, 0), (b, y + d, 0), (a, y + d, 0)], W, desde=r); w = lambda a, b, c, d: cara([(0, y + c, b), (0, y + c, a), (0, y + d, a), (0, y + d, b)], W, desde=r)
            f(0, .86, 0, alto); f(1.84, ANCHO, 0, alto); f(.86, 1.84, 2.12, alto)
            w(0, 2.2, .9, 2.15); w(3.4, LARGO, .9, 2.15); w(0, LARGO, 2.15, alto); w(0, LARGO, 0, .9)
            with prende(.5): cara([(-.04, y + .9, 3.4), (-.04, y + .9, 2.2), (-.04, y + 2.15, 2.2), (-.04, y + 2.15, 3.4)], 'noche', desde=(0, y - 1.6, 0))
            for z in (2.23, 2.8, 3.37): caja(.02, y + .9, z, .07, 1.25, .06, '4a5450')
            for h in (.9, 1.5, 2.1): caja(.02, y + h, 2.8, .07, .05, 1.2, '4a5450')
            # el marco, el pasillo oscuro que se ve al abrir, el cartel de salida y el número
            for x in (.88, 1.82): caja(x, y, 0, .06, 2.14, .1, '2c3834')
            caja(1.35, y + 2.1, 0, 1., .06, .1, '2c3834')
            cara([(.86, y, 0), (1.84, y, 0), (1.84, y, -.9), (.86, y, -.9)], '2a2226'); cara([(.86, y, -.9), (1.84, y, -.9), (1.84, y + 2.12, -.9), (.86, y + 2.12, -.9)], '0c0a10'); cara([(.86, y, 0), (.86, y, -.9), (.86, y + 2.12, -.9), (.86, y + 2.12, 0)], '1c181e'); cara([(1.84, y, -.9), (1.84, y, 0), (1.84, y + 2.12, 0), (1.84, y + 2.12, -.9)], '1c181e')
            with prende(.75): caja(1.35, y + 2.24, .05, .7, .2, .06, '0e6a3a', frente='@salida')
            cara([(2.08, y + 1.15, .02), (2.62, y + 1.15, .02), (2.62, y + 1.88, .02), (2.08, y + 1.88, .02)], '@n' + nom)
            if k in (1, 3): tubo((.3, y + .55, .12), (.3, y + 1.05, .12), .08, .08, 'a83028', 8); tubo((.3, y + 1.05, .12), (.3, y + 1.14, .12), .035, .03, '2a2a2c', 6)
            en('puerta' + nom); hoja_(nom)
            if k == 5: en('fijo'); losa(0, ANCHO, 0, LARGO, y); mancha(1.9, 2.6, .5, '4a463e', y + .005, 9); break
            en(f'p{k}'); losa(0, ANCHO, 0, 1.2, y); mancha(1.9, .7, .25, '5e5a52', y + .005, 9, k + 2)
            if k == 0: suelta(y); tubo((1.43, y + .9, 1.22), (ANCHO, y + .9, 1.22), .028, .028, '7a2a22', 6); [tubo((x, y, 1.22), (x, y + .9, 1.22), .012, .012, '2c3a36', 4) for x in np.linspace(1.43, ANCHO - .04, 6)]
            m = y - BAJA * N
            en(f'a{k}'); tramo_(.62, 1.2, 1, y); baranda(1.27, 1.25, 3.4, y, m)
            en(f'd{k}'); losa(0, ANCHO, 3.4, LARGO, m); suelta(m); mancha(1.2, 4.1, .35, '5e5a52', m + .005, 9, k + 9); cosas(k, m)
            en(f'b{k}'); tramo_(2.07, 3.4, -1, m); baranda(1.43, 3.4, 1.25, m, m - BAJA * N)
    guarda('bajada')
def cosas(k, y): # lo que se les fue cayendo a los que bajaron antes
    if k == 0: caja(2.42, y, 4.36, .34, .4, .3, 'a87c4c', 12, tapa='7a5632'); tubo((.25, y, 4.45), (.25, y + .28, 4.45), .04, .03, '365c3a', 7)
    if k == 1: caja(.4, y, 4.35, .66, .2, .42, '7a3a30', 18, tapa='8c463a'); caja(.4, y + .2, 4.35, .14, .05, .05, '2a2024', 18); caja(.85, y, 4.2, .3, .05, .24, '5a7a9a', 40); caja(2.4, y, 4.3, .1, .06, .24, 'd8d4c8', 30)
    if k == 2: mancha(.6, 4.15, .3, '5a1418', y + .008, 10, 5); mancha(1.0, 3.8, .12, '5a1418', y + .008, 8, 6); caja(2.4, y, 4.35, .24, .16, .3, '3a5a4a', 25)
    if k == 3: mancha(.5, 4.2, .24, '3f7a3a', y + .008, 10, 7); mancha(.8, 3.9, .1, '5fae4a', y + .009, 8, 8)
    if k == 4: caja(2.35, y, 4.3, .3, .02, .22, 'ece4cc', 15); caja(2.2, y + .004, 4.42, .28, .02, .2, 'd8cfb0', -20); mancha(.7, 4.1, .4, '5a1418', y + .008, 10, 9)
def hoja_(nom): # la hoja de chapa, desde la bisagra hacia +x: el juego la pone en su lugar y la gira
    suelta(0.); w, h, f = .92, 2.08, .025; uv = [(100 / 128, 1 - 55 / 128), (123 / 128, 1 - 55 / 128), (123 / 128, 1), (100 / 128, 1)]; c = '2c3834'
    with con(-O, -O):
        cara([(0, 0, f), (w, 0, f), (w, h, f), (0, h, f)], 'puerta', uv); cara([(w, 0, -f), (0, 0, -f), (0, h, -f), (w, h, -f)], 'puerta', [uv[1], uv[0], uv[3], uv[2]]); cara([(w, 0, f), (w, 0, -f), (w, h, -f), (w, h, f)], c); cara([(0, 0, -f), (0, 0, f), (0, h, f), (0, h, -f)], c); cara([(0, h, f), (w, h, f), (w, h, -f), (0, h, -f)], c); caja(w - .12, 1., .05, .12, .04, .05, 'd8b45a')
