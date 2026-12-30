# PROTOTYPE - NOT FOR PRODUCTION
"""La planta baja: el hall sobre la San Martín, con la puerta de calle, los buzones, el mostrador del portero y la columna que se va a caer; y el ascensor, de donde sale lo que vive ahí.
El hueco del ascensor y la escalera están en el mismo lugar que en todos los pisos."""
import edificio
from edificio import *
from edificio import _base
from piso6 import papeles
CUARTOS_0 = {'hall0': (0, 1.8, 12, 10), 'cabina': (9.4, .35, 10.5, 1.8)}
PAREDES_0 = [
    ('h', 1.8, 0, 12, '', 'hall0', [('p', 6.0, 6.9, 'servicio', 3, 1, -1), ('b', 9.4, 10.5), ('p', 10.85, 11.75, 'escalera', 4, 1, -1)]),
    ('v', 0, 1.8, 10, '', 'hall0', [('v', 2.7, 4.3), ('c', 5.3, 6.9), ('v', 7.9, 9.4)]), ('v', 12, 1.8, 10, 'hall0', '', []), ('h', 10, 0, 12, 'hall0', '', []),
    ('h', .35, 9.4, 10.5, '', 'cabina', []), ('v', 9.4, .35, 1.72, '', 'cabina', []), ('v', 10.5, .35, 1.72, 'cabina', '', [])]
COLUMNA = (1.35, 3.75)
def fuste(h, roto=False): # placas de mármol con la base y el capitel
    caja(0, 0, 0, .62, .16, .62, '5a3230', tapa='6e4240'); caja(0, .16, 0, .5, h - .3, .5, '9a8872', tapa='b0a08a'); caja(0, h - .14, 0, .6, .14, .6, 'b8903c' if not roto else 'b0a08a', tapa='cabca0')
    for y in (.8, 1.45): caja(0, y, 0, .53, .045, .53, '5a4a3c', tapa='7a6a58') # las juntas
    for s in (-.15, 0, .15): caja(s, .2, 0, .045, h - .4, .516, '5e4e40'); caja(0, .2, s, .516, h - .4, .045, '5e4e40') # las estrías
def tira(x0, x1, z0, z1, largo): # la alfombra bordó del edificio
    w = 26 / 128; L = (x1 - x0) if largo == 'x' else (z1 - z0); P = [(x0, .012, z1), (x1, .012, z1), (x1, .012, z0), (x0, .012, z0)]; cara(P, 'alfombra', [(0, 0), (0, L * w), (1.5 * w, L * w), (1.5 * w, 0)] if largo == 'x' else [(0, 0), (1.5 * w, 0), (1.5 * w, L * w), (0, L * w)])
def raiz(p, q, r, sem): # una raíz de carne que sale de la cabina y se agarra de lo que encuentra
    g = np.random.default_rng(sem); a = np.array(p, float); b = np.array(q, float); L = [a + (b - a) * t + g.uniform(-.07, .07, 3) * (0 < t < 1) * (np.abs(b - a) < .02 + 9 * (np.abs(b - a) > .02)) for t in np.linspace(0, 1, 7)]
    for i in range(6): tubo(L[i], L[i + 1], r * (1 - i / 7), r * (1 - (i + 1) / 7) + .006, ('6a2438', '541c30', '7a3044')[i % 3], 6)
def hace():
    empieza(CUARTOS_0, {'hall0': 'marmol', 'cabina': '3a3438'}, {'hall0': 'paredhall', 'cabina': '4a4448', '': 'pared'}, PAREDES_0); edificio.AFUERA[:] = ['calle', 'calle']; pisos(); en('suelo'); tira(.55, 9.3, 5.35, 6.85, 'x'); tira(9.3, 10.8, 2.3, 6.85, 'z'); paredes(); edificio.AFUERA[:] = ['noche', 'ciudad']
    en('fijo'); _base[0] = 0.
    # el mostrador del portero, con la silla atrás, el cuaderno de visitas y el timbre
    caja(4.1, 0, 3.55, 2.3, 1.02, .55, '6a4428', frente='7a5232', tapa='8a5c38'); caja(4.1, 1.02, 3.55, 2.42, .05, .68, '3a2a22', tapa='4a3630'); [caja(4.1 + a, .12, 3.835, .66, .78, .02, '8a6038') for a in (-.75, 0, .75)]; choca(4.1, 3.55, 2.42, .66, 1.05)
    caja(3.8, 1.07, 3.6, .44, .02, .3, 'ece4cc', 8, tapa='@cuaderno'); tubo((4.75, 1.07, 3.5), (4.75, 1.13, 3.5), .05, .03, 'd8b45a', 8); velador(3.2, 1.07, 3.5, '3a6a4a'); caja(4.95, 1.07, 3.6, .12, .16, .1, '2a2a2e')
    with con(4.6, 2.75, 200): pata4(.4, .4, .45, '4a3020', .04); caja(0, .43, 0, .44, .06, .44, '6a2a2a'); caja(0, .49, -.2, .42, .5, .04, '6a2a2a')
    # el juego de sillones, la mesita con los diarios, las plantas y el paragüero
    sillon(8.0, 2.35, 0, 1.75, '4e2a26', '68382e'); sillon(11.35, 7.6, -90, 1.7, '4e2a26', '68382e'); mesa(10.15, 8.1, .5, .95, .4, '5a3a24'); caja(10.15, .4, 8.0, .3, .02, .4, 'd8d0bc', 14); caja(10.2, .42, 8.3, .26, .015, .34, 'c8c0ac', -20)
    planta(.55, 7.35, 0, 1.7); planta(11.5, 9.45, 0, 1.6); planta(5.55, 2.2, 0, 1.4); planta(9.1, 2.1, 0, .9, ('5a6a3a', '4a5230', '6a6a3a'))
    tubo((.42, 0, 4.85), (.42, .5, 4.85), .13, .15, '8a6a2a', 9, '1a1412'); tubo((.42, .1, 4.85), (.5, .8, 4.9), .02, .014, '22222a', 5); tubo((7.4, .04, 7.6), (8.1, .05, 7.95), .055, .015, '22222a', 6); choca(.42, 4.85, .3, .3, .5)
    papeles(1.6, 3.2, 7.2, 9.4, 5, 31); papeles(8.2, 9.8, 7.4, 9.4, 4, 32)
    # la otra columna
    with con(1.35, 8.75): fuste(2.5)
    choca(1.35, 8.75, .55, .55, 2.5); choca(*COLUMNA, .55, .55, 2.5)
    # lo que perdió Claudio, y la sangre
    [mancha(x, z, r, k, .02 + .002 * i, 12, 40 + i) for i, (x, z, r, k) in enumerate(((3.05, 6.2, .5, '4a0e10'), (3.4, 6.4, .3, '5c1214'), (3.9, 6.15, .16, '4a0e10'), (4.5, 6.3, .1, '4a0e10'), (5.2, 6.1, .12, '4a0e10')))]; caja(3.75, .015, 5.75, .26, .06, .1, '3a2a20', 30)
    en_pared(0); cuelga(.75, 2.4, 1.05, 2.05, 1.8, '@buzones'); cuelga(3.1, 4.2, 1.35, 2.1, 1.8, '@cartelera'); _base[0] = 2.24; caja(6.45, 2.24, 1.92, 1.0, .24, .04, '2a2e36', frente='@servicio')
    for x in (5.1, 9.05): _base[0] = 0.; caja(x, 0, 1.93, .4, 2.5, .1, '9a8872', tapa='b0a08a'); caja(x, 2.3, 1.94, .46, .1, .14, 'b8903c')
    # el marco del ascensor, forzado de adentro para afuera, con las hojas dobladas
    _base[0] = 0.
    for x, g in ((9.33, 0), (10.57, 0)): caja(x, 0, 1.9, .14, 2.2, .1, '7c868a', g)
    caja(9.95, 2.06, 1.9, 1.3, .16, .1, '7c868a'); caja(9.32, .02, 2.1, .06, 1.9, .5, '8e989c', 16); caja(10.56, .02, 2.08, .06, 1.7, .42, '8e989c', -24, incl=6); _base[0] = 2.24; caja(9.95, 2.24, 1.92, .4, .16, .05, '1a1214', frente='2a1a1c')
    with prende(.75): caja(11.3, 2.2, 1.93, .78, .22, .06, '0e6a3a', frente='@salida')
    _base[0] = 0.
    # la carne que se agarró del mármol y del piso
    for i, (p, q, r) in enumerate((((9.45, 1.9, 1.93), (8.75, 2.35, 1.93), .07), ((9.42, 1.2, 1.93), (8.6, 1.35, 1.93), .09), ((9.45, .4, 1.93), (8.75, .1, 1.95), .08), ((10.45, 1.7, 1.93), (10.82, 2.2, 1.93), .07), ((10.5, .9, 1.93), (10.84, .75, 1.93), .08), ((9.8, 2.1, 1.96), (9.6, 2.48, 1.94), .06), ((10.2, 2.1, 1.96), (10.35, 2.46, 1.94), .055))): raiz(p, q, r, 60 + i)
    en('baba'); [raiz(p, q, r, 80 + i) for i, (p, q, r) in enumerate((((9.7, .05, 1.8), (8.7, .03, 3.0), .1), ((10.0, .05, 1.8), (9.9, .03, 3.3), .11), ((10.25, .05, 1.8), (10.9, .03, 2.7), .08)))]
    [mancha(x, z, r, k, .016 + .001 * i, 12, 50 + i) for i, (x, z, r, k) in enumerate(((9.95, 2.3, .55, '2e4a2a'), (9.6, 2.7, .3, '3c6a34'), (10.4, 2.75, .22, '3c6a34'), (9.1, 3.3, .14, '3c6a34')))]
    # lo que se mueve o aparece: la columna (desde su base) y lo que queda cuando se cae
    en('columna'); fuste(2.5)
    en('escombros'); q = np.random.default_rng(12); x, z = COLUMNA
    caja(x, 0, z, .62, .2, .62, '5a3230', 6, tapa='8a7a68'); caja(x + .02, .2, z - .02, .46, .22, .44, '9a8872', 14, tapa='b0a08a')
    for i in range(46): a, b, r = q.normal(0, .42), q.uniform(-.2, 3.1), q.uniform(.05, .2); caja(x - .35 + a, 0, z + b, r * 1.6, r, r * 1.3, ('9a8872', 'b0a08a', '7a6a5a', 'c4b69c')[i % 4], q.uniform(0, 90))
    [mancha(x - .3 + a, z + b, r, 'a89c88', .02 + .001 * i, 12, 90 + i) for i, (a, b, r) in enumerate(((0, .6, .8), (.1, 1.7, .9), (-.1, 2.7, .8)))]
    for a, b in ((-.7, 1.9), (.4, 2.6)): caja(x + a, .02, z + b, .5, .05, .12, 'c8ccc4', q.uniform(0, 90))
    guarda('piso0')
