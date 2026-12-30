# PROTOTYPE - NOT FOR PRODUCTION
"""El 1º: el pasillo y el 1 B, el taller de don Rubén, con las llaves de servicio y el revólver. La planta es la del 7."""
from edificio import *
from edificio import _base
from piso6 import papeles
CUARTOS_1 = {'taller1': (0, 4.4, 9, 10), 'pasillo1': (9, 1.8, 12, 10)}
PAREDES_1 = [
    ('h', 1.8, 9, 12, '', 'pasillo1', [('p', 10.85, 11.75, 'escalera', 4, 1, -1)]), ('v', 9, 1.8, 4.4, '', 'pasillo1', []), ('v', 9, 4.4, 10, 'taller1', 'pasillo1', [('p', 7.8, 8.7, '1b', 0, 1, -1)]),
    ('v', 12, 1.8, 10, 'pasillo1', '', [('p', 5.0, 5.9, '1a', 2, 0, 1)]), ('h', 10, 9, 12, 'pasillo1', '', []), ('h', 10, 0, 9, 'taller1', '', []),
    ('h', 4.4, 0, 9, '', 'taller1', [('p', 1.3, 2.15, 'piezaruben', 0, 0, -1)]), ('v', 0, 4.4, 10, '', 'taller1', [('v', 6.4, 8.4)])]
def hace():
    empieza(CUARTOS_1, {'taller1': 'pisotaller', 'pasillo1': 'granito'}, {'taller1': 'paredtaller', 'pasillo1': 'paredpasillo', '': 'pared'}, PAREDES_1); pisos(); alfombra_pasillo(); paredes()
    # el pasillo
    en_pared(0); _base[0] = 0.; caja(9.95, 0, 1.9, 1.16, 2.16, .05, '5e6669', frente='5e6669'); caja(9.95, .02, 1.91, 1.0, 2.05, .05, '7c8488', frente='@ascensor'); _base[0] = 1.05; caja(10.66, 1.05, 1.9, .1, .18, .03, 'a8b0b0')
    _base[0] = 2.2
    with prende(.75): caja(11.3, 2.2, 1.93, .78, .22, .06, '0e6a3a', frente='@salida')
    en_pared(1); cuelga(2.6, 3.75, 1.15, 1.95, 9, '@cartelera', 'v')
    en_pared(2); _base[0] = .75; caja(9.16, 1.4, 5.8, .06, .1, .2, 'e8e0d0'); tubo((9.2, .8, 5.8), (9.2, 1.28, 5.8), .085, .085, 'c0281e', 8); tubo((9.2, 1.28, 5.8), (9.2, 1.4, 5.8), .04, .03, '2a2a2a', 6); cuelga(7.2, 7.72, 1.5, 1.83, 9, '@1b', 'v')
    en('fijo'); _base[0] = 0.; planta(11.65, 9.5, 0, 1.4); silla(11.6, 3.6, -90); caja(9.4, 0, 9.4, .5, .36, .4, 'a87c4c', 9, tapa='b88a58'); choca(9.4, 9.4, .5, .4, .4); caja(9.42, .36, 9.42, .36, .24, .3, 'b88a58', -14, tapa='a87c4c')
    # el banco de trabajo
    mesa(3.9, 4.86, 2.0, .7, .88, '9a6a3e', 0, '6a4428'); caja(3.9, .3, 4.86, 1.8, .04, .6, '7a5030'); caja(3.3, .34, 4.86, .5, .26, .4, '3a5a48', 6); caja(4.4, .34, 4.9, .44, .22, .36, 'a8743f', -8)
    caja(3.15, .88, 4.95, .22, .14, .3, '3a6ab0'); caja(3.15, 1.02, 4.95, .1, .06, .36, '8a929a'); caja(3.7, .88, 5.0, .5, .02, .34, '964e32', 14); [tubo((4.2 + .12 * i, .88, 4.75), (4.2 + .12 * i, .98, 4.75), .035, .035, k, 6) for i, k in enumerate(('c8a04a', '8a8a90', 'b84a3a'))]; caja(4.62, .88, 4.95, .3, .16, .22, 'c8402e', 5, tapa='a83426'); tubo((4.05, .9, 5.05), (4.4, .9, 5.12), .015, .012, '9aa2a8', 5)
    # la cajonera verde, el estante de las latas y lo que está a medio arreglar
    caja(7.35, 0, 4.72, .56, .86, .46, '3a5a48', frente='@cajonera'); choca(7.35, 4.72, .56, .46, .86)
    with con(8.55, 5.55, -90): caja(0, 0, 0, 1.15, 1.7, .4, '5a626a', frente='@latas'); choca(0, 0, 1.15, .4, 1.7)
    for y in (0, .17, .34): caja(.55, y, 5.35, .7, .16, .46, 'b0aa9c', 90 + 5 * y * 6, tapa='bcb6a8')
    choca(.55, 5.35, .46, .7, .5); [tubo((.35 + .33 * math.cos(a), .02 + 0 * a, 9.2 + .33 * math.sin(a)), (.35 + .33 * math.cos(a + .55), .02, 9.2 + .33 * math.sin(a + .55)), .09, .09, '222226', 6) for a in np.arange(0, 6.28, .524)]; choca(.4, 9.2, .8, .8, .2)
    caja(2.6, 0, 9.4, .95, .7, .7, '5c6854', 4, tapa='66745c'); bola((2.6, .72, 9.4), (.45, .1, .34), '66745c', 4, 8); choca(2.6, 9.4, 1.0, .75, .75) # algo grande, bajo una lona
    with con(5.6, 9.1, 160): heladera(0, 0, 'c8ccc4')
    [tubo((5.0, .03 + .001 * i, 8.4 + .03 * i), (5.3, .03, 8.5 + .1 * i), .03, .03, '8a929a', 6) for i in range(3)]; silla(3.7, 5.75, 170, '5a5a5e', '8a4a3a'); caja(7.0, 0, 9.45, .6, .45, .45, 'a87c4c', 6, tapa='b88a58'); caja(7.65, 0, 9.4, .5, .34, .4, '9a6e42', -9, tapa='a87c4c'); choca(7.3, 9.42, 1.3, .5, .5)
    [mancha(x, z, r, '2e2a28', .014 + .001 * i, 12, 70 + i) for i, (x, z, r) in enumerate(((4.6, 7.4, .5), (5.2, 7.7, .2), (2.2, 7.0, .3)))]; papeles(5.8, 7.2, 5.6, 7.2, 3, 33); caja(6.6, 0, 6.9, .04, .02, .3, 'c8402e', 40)
    en_pared(6); cuelga(2.95, 4.87, 1.3, 2.22, 4.4, '@tablero'); cuelga(5.35, 6.04, 1.2, 1.97, 4.4, '@llavero'); cuelga(5.4, 5.4, 1, 1, 4.4, '@llavero') if 0 else None; cuelga(7.05, 7.65, 0, 0, 4.4, '@radio') if 0 else None
    _base[0] = 1.2; caja(6.55, 1.2, 4.6, .7, .04, .26, '7a5030'); caja(6.5, 1.24, 4.6, .52, .3, .16, '2c2c30', frente='2c2c30'); tubo((6.72, 1.5, 4.56), (6.95, 1.95, 4.54), .008, .006, 'c8ccd0', 4)
    cuelga(7.25, 8.85, 1.02, 2.38, 4.4, '@malvinas'); cuelga(.35, .85, 1.3, 2.0, 4.4, '@almanaque'); _base[0] = 1.95; cuelga(1.4, 2.05, 2.24, 2.44, 4.4, 'c8bca0')
    en_pared(7); _base[0] = 1.5; caja(.12, 1.62, 5.95, .06, .06, .5, '5a4030'); tubo((.16, 1.6, 5.8), (.24, 1.56, 5.8), .012, .012, '8a929a', 5); tubo((.16, 1.6, 6.1), (.24, 1.56, 6.1), .012, .012, '8a929a', 5); bola((.24, 1.62, 5.8), (.15, .12, .18), 'e8b830', 5, 9); caja(.24, 1.56, 5.8, .32, .02, .4, 'd8a428')
    en('radio_luz'); _base[0] = 1.2
    with prende(.7): caja(6.5, 1.24, 4.685, .5, .29, .012, '2c2c30', frente='@radio', lados='f')
    en('c_llaves0'); _base[0] = 0.; tubo((5.7, 1.32, 4.53), (5.7, 1.42, 4.53), .05, .05, 'd8b040', 8); [caja(5.66 + .04 * i, 1.12, 4.54, .02, .2, .01, ('d8b040', 'c0c4c8', 'c8a040')[i], 0, lados='tfbdip') for i in range(3)]
    en('cajonAbierto'); caja(7.35, .6, 5.05, .46, .16, .3, '4e7a62', tapa='1c2420')
    en('c_cinta'); caja(8.3, .98, 5.75, .14, .08, .14, 'd8d4c4', 20)
    en_pared(5); en('fijo'); guarda('piso1')
