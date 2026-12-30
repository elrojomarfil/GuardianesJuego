# PROTOTYPE - NOT FOR PRODUCTION
"""La escalera de emergencia: el palier de arriba, un tramo hasta el descanso y otro que vuelve al palier de abajo. Se cruza sola (scripts/escalera.gd). La altura del palier de arriba es 0."""
from edificio import *
from edificio import _base
ANCHO, LARGO, N, BAJA = 2.7, 4.7, 8, .18 # 8 escalones de 18 cm por tramo
ABAJO = -BAJA * N * 2
def hace():
    empieza({'escalera': (0, 0, ANCHO, LARGO)}, {'escalera': 'hormigon'}, {'': 'paredescalera', 'escalera': 'paredescalera'}, [])
    g = .1; W = 'paredescalera'; y0, y1 = ABAJO - .3, 2.5
    # las dos paredes del fondo, con la ventana del descanso; las otras no se dibujan
    en('caja'); f = lambda a, b, c, d, m=W: cara([(a, c, 0), (b, c, 0), (b, d, 0), (a, d, 0)], m, desde=(0, 0, 0)); w = lambda a, b, c, d, m=W: cara([(0, c, b), (0, c, a), (0, d, a), (0, d, b)], m, desde=(0, 0, 0))
    f(0, ANCHO, 0, y1); f(0, ANCHO, ABAJO, 0); w(0, 2.2, .9, 2.15); w(3.4, LARGO, .9, 2.15); w(0, LARGO, 2.15, y1); w(0, LARGO, 0, .9); w(0, LARGO, ABAJO, 0)
    solido.extend([(-g, -g, ANCHO + g, 0), (-g, -g, 0, LARGO + g), (ANCHO, -g, ANCHO + g, LARGO + g), (-g, LARGO, ANCHO + g, LARGO + g)]); VENTANAS.append({'eje': 'v', 'l': 0, 'a': 2.2, 'b': 3.4, 'y0': .9, 'y1': 2.15, 'cuarto': 'escalera', 'muro': ''})
    with prende(.5): cara([(-.04, .9, 3.4), (-.04, .9, 2.2), (-.04, 2.15, 2.2), (-.04, 2.15, 3.4)], 'noche', desde=(0, -1.6, 0))
    for z in (2.23, 2.8, 3.37): caja(.02, .9, z, .07, 1.25, .06, '4a5450')
    for y in (.9, 1.5, 2.1): caja(.02, y, 2.8, .07, .05, 1.2, '4a5450')
    # paliers, descanso y escalones
    en('fijo'); losa = lambda a, b, c, d, y: caja((a + b) / 2, y - .12, (c + d) / 2, b - a, .12, d - c, 'hormigon', lados='tfbdip')
    losa(0, ANCHO, 0, 1.2, 0); losa(0, ANCHO, 3.4, LARGO, -BAJA * N); losa(0, ANCHO, 0, 1.2, ABAJO); p = 2.2 / N
    for i in range(N):
        for x, z, y in ((.62, 1.2 + p * (i + .5), -BAJA * (i + 1)), (2.07, 3.4 - p * (i + .5), -BAJA * (N + i + 1))): caja(x, y - .02, z, 1.24, BAJA + .02, p + .02, 'hormigon', tapa='hormigon'); caja(x, y + BAJA, z + (p / 2 - .03) * (1 if x < 1 else -1), 1.2, .006, .04, 'c8a83a')
    # las barandas
    hierro = '2c3a36'
    for x, z0, z1, a, b in ((1.27, 1.25, 3.4, 0, -BAJA * N), (1.43, 3.4, 1.25, -BAJA * N, ABAJO)):
        tubo((x, a + .9, z0), (x, b + .9, z1), .028, .028, '7a2a22', 6); [tubo((x, a + (b - a) * t - .1, z0 + (z1 - z0) * t), (x, a + (b - a) * t + .9, z0 + (z1 - z0) * t), .012, .012, hierro, 4) for t in np.linspace(0, 1, 9)]
    tubo((1.43, .9, 1.22), (ANCHO, .9, 1.22), .028, .028, '7a2a22', 6); [tubo((x, 0, 1.22), (x, .9, 1.22), .012, .012, hierro, 4) for x in np.linspace(1.43, ANCHO - .04, 6)]
    # las puertas, con el cartel de salida, y el número de cada piso
    for x, y in ((.65, 0), (2.05, ABAJO)):
        en('fijo'); caja(x, y, .02, .98, 2.16, .05, '2c3834'); uv = [((100 + a) / 128, 1 - b / 128) for a, b in ((0, 55), (23, 55), (23, 0), (0, 0))]; cara([(x - .43, y, .05), (x + .43, y, .05), (x + .43, y + 2.1, .05), (x - .43, y + 2.1, .05)], 'puerta', uv); caja(x + .32, y + 1.0, .08, .12, .04, .05, 'd8b45a')
        with prende(.75): caja(x, y + 2.2, .05, .7, .2, .06, '0e6a3a', frente='@salida')
        for n in '7654321': en(f'{"arriba" if y == 0 else "abajo"}_{n}'); cx = 1.6 if y == 0 else 1.1; cara([(cx - .27, y + 1.15, .02), (cx + .27, y + 1.15, .02), (cx + .27, y + 1.88, .02), (cx - .27, y + 1.88, .02)], '@n' + n)
    en('fijo'); [mancha(x, z, r, 'x'[0:0] or '5e5a52', y + .005, 9) for x, z, r, y in ((1.9, .7, .25, 0), (1.2, 4.1, .35, -BAJA * N), (.6, .7, .2, ABAJO))]; caja(2.4, -BAJA * N, 4.3, .34, .4, .3, 'a87c4c', 12, tapa='7a5632'); tubo((.25, -BAJA * N, 4.45), (.25, -BAJA * N + .28, 4.45), .04, .03, '365c3a', 7)
    guarda('escalera')
