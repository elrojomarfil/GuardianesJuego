# PROTOTYPE - NOT FOR PRODUCTION
"""El piso 5, con la planta del 7: el 5 B de la pareja joven, el pasillo inundado por el caño roto y el 5 A, donde está escondida Espe."""
from edificio import *
from edificio import _base
from piso7 import CUARTOS_7, PAREDES_7
from piso6 import silla_tirada, papeles, libros_tirados
OTRO = {'pieza': 'pieza5', 'bano': 'bano5', 'hall': 'hall5', 'cocina': 'cocina5', 'living': 'living5', 'pasillo': 'pasillo5', 'living7a': 'living5a', 'cocina7a': 'cocina5a', 'cuarto7a': 'cuarto5a', 'bano7a': 'bano5a', '7b': '5b', '7a': '5a', 'escalera': 'escalera', '': ''}
VAR = {'pieza5': 1, 'bano5': 1, '5b': 0, '5a': 0, 'escalera': 4, 'cuarto5a': 1, 'bano5a': 1}
CUARTOS_5 = {OTRO[k]: v for k, v in CUARTOS_7.items()}
PAREDES_5 = [(e, l, a, b, OTRO[p], OTRO[q], [(t[0], t[1], t[2], OTRO[t[3]], VAR[OTRO[t[3]]], *t[5:]) if t[0] == 'p' else t for t in ab]) for e, l, a, b, p, q, ab in PAREDES_7]
PISO_5 = {'pieza5': 'parquet', 'bano5': 'azulejo', 'hall5': 'parquet', 'cocina5': 'cocina', 'living5': 'parquet', 'pasillo5': 'granito', 'living5a': 'parquet', 'cocina5a': 'cocina', 'cuarto5a': 'parquet', 'bano5a': 'azulejo'}
PARED_5 = {'pieza5': 'pared', 'bano5': 'azulejo', 'hall5': 'pared', 'cocina5': 'paredcocina', 'living5': 'pared', 'pasillo5': 'paredpasillo', 'living5a': 'pared5a', 'cocina5a': 'paredcocina', 'cuarto5a': 'papel5a', 'bano5a': 'azulejo', '': 'pared'}
def crayon(x, z, k, g): tubo((x, .012, z), (x + .09 * math.cos(g), .012, z + .09 * math.sin(g)), .012, .012, k, 5)

def cinco_b():
    en('fijo'); _base[0] = 0.
    # el baño y el paso: el placard de las cajas
    banera(5.0, .5, 0); inodoro(6.25, 1.0, -90); lavatorio(6.25, 2.05, -90); caja(5.3, 0, 1.7, .7, .02, .42, '5a8a9a')
    with con(4.52, 3.0, 90): caja(0, 0, 0, .8, 1.95, .46, '7a5232', frente='8e6440'); [caja(s * .2, .08, .235, .37, 1.8, .015, 'a07850') for s in (-1, 1)]; [caja(s * .05, .95, .25, .02, .12, .02, 'd8b45a') for s in (-1, 1)]; caja(0, 1.95, 0, .6, .26, .4, 'a87c4c', tapa='b88a58'); choca(0, 0, .82, .48, 1.95)
    # la cocina
    mesada(6.72, 8.0, .4); horno(8.28, .4); [tubo((7.1 + .16 * i, .91, .3), (7.1 + .16 * i, 1.04 + .03 * i, .3), .045, .04, k, 7) for i, k in enumerate(('d85a4a', 'e8e0d0', '4a8a9a'))]; tubo((8.15, .9, .3), (8.15, 1.0, .3), .11, .12, '8c9490', 9, 'b87a3a')
    with con(6.99, 1.55, 90): heladera(0, 0, 'e0e4e0')
    mesa(8.5, 2.9, .8, .7, .74, 'd8c8a8'); silla(8.45, 3.6, 180, 'c8a870', 'd8bc8a'); tubo((8.5, .74, 2.85), (8.5, .96, 2.85), .05, .03, '3a5a2a', 7)
    # el living: jóvenes, con lo puesto en el piso
    caja(2.2, 0, 4.72, 1.5, .42, .42, 'd8d0c0', frente='c8bca8'); choca(2.2, 4.72, 1.5, .42, .5); caja(2.2, .46, 4.68, 1.1, .64, .05, '16181c'); caja(2.2, .42, 4.7, .3, .05, .16, '16181c'); biblio(.62, 4.65, 0, .9, 1.5, '@libros', 'c8a870'); planta(3.55, 4.8, 0, 1.3)
    with con(1.7, 8.75, 0): sillon(0, 0, 180, 1.75, '6a7a8a', '8a9aaa')
    caja(3.55, .0, 8.9, .5, .16, .5, 'd8a85a', 24, tapa='e0b468'); mesa(1.75, 7.35, .9, .5, .4, 'c8a870'); [tubo((1.55 + a, .4, 7.3 + b), (1.55 + a, .4 + h, 7.3 + b), .035, .03, k, 6) for a, b, h, k in ((0, 0, .1, 'e8e0d0'), (.35, .1, .24, '3a5a2a'))]
    mesa(6.0, 6.2, 1.2, .8, .75, 'c8a870', 0, '8a6a40'); silla(5.7, 5.5, 0, 'c8a870', 'd8bc8a'); silla_tirada(6.7, 7.15, 60, 'a88850', 'd8bc8a'); [tubo((5.8 + .4 * i, .75, 6.2), (5.8 + .4 * i, .77, 6.2), .12, .13, 'e8e4d8', 10) for i in (0, 1)]; tubo((6.0, .75, 6.45), (6.0, .94, 6.45), .03, .03, 'f0e8d0', 6)
    with con(8.74, 6.55, -90): caja(0, 0, 0, 1.25, .82, .36, 'c8a870', frente='d8bc8a'); [caja(-.31 + .62 * i, .5, .185, .5, .22, .02, 'b89458') for i in (0, 1)]; [caja(-.31 + .62 * i, .6, .2, .1, .03, .02, '6a6a6c') for i in (0, 1)]; choca(0, 0, 1.25, .36, .82)
    velador(8.74, .82, 6.95, 'e8e0d0'); planta(.4, 9.5, 0, 1.5); caja(7.0, 0, 9.55, .6, .5, .4, 'a87c4c', 8, tapa='b88a58'); choca(7.0, 9.55, .6, .45, .5)
    # lo que dejó ella: la sangre alrededor de él
    for i, (x, z, r, k) in enumerate(((3.95, 7.05, .5, '4a0e10'), (4.3, 6.85, .3, '5c1214'), (3.6, 7.35, .26, '5c1214'), (4.75, 7.2, .14, '4a0e10'), (5.1, 7.4, .08, '4a0e10'))): mancha(x, z, r, k, .022 + .002 * i, 13, 3 + i)
    en('celu')
    with prende(.95): caja(4.55, .02, 6.75, .09, .012, .17, '1a1c22', 30, tapa='@celu')

def pasillo():
    en_pared(16); _base[0] = 0.; caja(9.95, 0, 1.9, 1.16, 2.16, .05, '5e6669', frente='5e6669'); caja(9.95, .02, 1.91, 1.0, 2.05, .05, '101214', frente='@entreabierto'); _base[0] = 1.05; caja(10.66, 1.05, 1.9, .1, .18, .03, 'a8b0b0')
    _base[0] = 2.2
    with prende(.75): caja(11.3, 2.2, 1.93, .78, .22, .06, '0e6a3a', frente='@salida')
    en_pared(14); cuelga(2.6, 3.75, 1.15, 1.95, 9, '@cartelera', 'v')
    en_pared(15); _base[0] = .75; caja(9.16, 1.4, 5.8, .06, .1, .2, 'e8e0d0'); tubo((9.2, .8, 5.8), (9.2, 1.28, 5.8), .085, .085, 'c0281e', 8); tubo((9.2, 1.28, 5.8), (9.2, 1.4, 5.8), .04, .03, '2a2a2a', 6); tubo((9.22, 1.34, 5.82), (9.3, .95, 5.88), .015, .025, '1c1c1c', 5); _base[0] = 1.6; cuelga(8.86, 9.1, 1.6, 1.78, 9, '@5b', 'v')
    cuelga(4.6, 5.3, 1.78, 2.28, 9, '@ducto', 'v', .02)
    # el caño reventado, que baja pegado a la pared
    _base[0] = 0.; tubo((9.16, 0, 6.75), (9.16, 1.62, 6.75), .045, .045, '8a6a4a', 7); tubo((9.16, 1.86, 6.78), (9.16, 2.5, 6.75), .045, .045, '8a6a4a', 7); tubo((9.16, 1.62, 6.75), (9.2, 1.72, 6.78), .06, .075, 'a8764a', 7); tubo((9.17, 1.8, 6.77), (9.16, 1.88, 6.78), .07, .055, 'a8764a', 7); [caja(9.13, y, 6.75, .08, .05, .16, '5a5a5c') for y in (.6, 2.25)]
    en('rejilla'); _base[0] = 1.8; cuelga(4.58, 5.32, 1.76, 2.3, 9, '@rejilla', 'v', .035)
    en('rejillaFloja'); _base[0] = 0.; caja(9.75, .03, 5.25, .74, .02, .52, 'b4b6b2', 34, tapa='@rejilla')
    en('tentaculo'); L = [(-.02 + .1 * math.sin(i * .55), .07 + .015 * i * (i > 6) + .05 * math.sin(i * .5), -.1 + .075 * i) for i in range(13)]; [tubo(L[i], L[i + 1], .085 - .006 * i, .079 - .006 * i, '6a2a34' if i % 3 else '4a7a3a', 7) for i in range(12)]
    en('fijo'); _base[0] = 0.; planta(11.65, 9.5, 0, 1.4, ('4a7a5a', '3a6448', '6a9a6a')); caja(9.3, 0, 9.3, .3, .45, .9, '5a3a24', tapa='7c1e30'); choca(9.3, 9.3, .3, .9, .45); caja(10.9, .02, 4.6, .3, .03, .22, '8a8468', 24); caja(10.2, .02, 8.6, .22, .02, .3, '948c70', -30); tubo((11.3, .04, 6.6), (11.42, .04, 6.7), .04, .04, '3a5a3a', 7)

def cinco_a():
    en('fijo'); _base[0] = 0.
    # el living de la familia: la mesa puesta, los juguetes y la mesita del control remoto
    mesa(17.7, 7.3, 1.5, 1.0, .75, '9a6a3e'); [silla(x, z, g, '7a5030', '9a6a44') for x, z, g in ((17.3, 6.55, 0), (18.1, 6.55, 0), (17.3, 8.08, 180))]; silla(18.95, 8.35, 150, '7a5030', '9a6a44'); caja(17.7, .75, 7.3, 1.2, .008, .76, 'd8cdb0')
    for x, z in ((17.3, 7.08), (18.1, 7.08), (17.3, 7.55), (18.1, 7.55)): tubo((x, .758, z), (x, .775, z), .12, .135, 'f0ece0', 10); caja(x - .03, .776, z, .12, .02, .09, 'b8803c', 20); bola((x + .06, .785, z + .02), (.05, .02, .04), 'e8d070', 3, 6); tubo((x + .19, .758, z - .06), (x + .19, .85, z - .06), .028, .032, 'a8c8d0', 7)
    sillon(14.5, 9.3, 180, 1.8, '8a5a3a', 'b07a4e'); sillon(16.1, 8.6, -90, .92, '8a5a3a', 'b07a4e'); mesa(14.5, 8.15, .95, .5, .4, '7a5030'); caja(14.95, .4, 8.2, .3, .012, .21, 'e8e0d0', 12)
    caja(12.4, 0, 8.3, .46, .5, 1.3, '7a5030', frente='946a44'); choca(12.4, 8.3, .46, 1.3, .95); tvtubo(12.44, .5, 8.3, 90)
    planta(20.5, 9.5, 0, 1.4); biblio(20.72, 6.2, -90, 1.1, 1.3, '@libros2', '7a5030'); caja(20.6, 0, 4.0, .6, .5, .4, 'a87c4c', 8, tapa='b88a58'); choca(20.6, 4.0, .6, .45, .5)
    # los juguetes
    for i, (x, z, k) in enumerate(((15.6, 5.5, 'c84a3a'), (15.85, 5.72, '3a7ab0'), (15.5, 5.95, 'd8b03a'), (16.15, 5.45, '5a9a4a'), (15.75, 5.35, 'd8b03a'), (15.95, 6.05, 'c84a3a'))): caja(x, 0, z, .11, .11, .11, k, 20 * i)
    caja(15.75, .11, 5.4, .11, .11, .11, '3a7ab0', 12); bola((16.4, .07, 5.85), (.06, .06, .1), 'e8b8a0', 3, 6); bola((16.4, .07, 5.98), (.06, .055, .06), '6a4028', 3, 6); caja(16.4, .02, 5.7, .16, .07, .16, 'c86a8a', 8); [crayon(x, z, k, g) for x, z, k, g in ((15.2, 5.6, 'c84a3a', .4), (15.3, 6.2, '4a9a4a', 1.8), (16.6, 5.4, 'd8b03a', 2.6), (15.05, 5.9, '3a7ab0', .9))]; papeles(15.0, 15.4, 5.3, 6.3, 3, 9)
    # la cocina
    mesada(13.0, 14.45, .4); horno(12.42, .4); tubo((12.3, .9, .3), (12.3, 1.06, .3), .12, .12, 'b8c0c4', 9, 'e8d070'); caja(12.55, .9, .42, .3, .03, .22, '3a3a3c')
    with con(14.2, 1.5, -90): heladera(0, 0, 'e8e8e0'); [caja(a, y, .325, .2, .21, .01, 'ece8da', 0, frente=q, lados='f') for a, y, q in ((-.02, 1.32, '@dibujo1'), (.18, .84, '@dibujo2'), (.05, .56, '@dibujo3'))]; [caja(a, y, .335, .03, .03, .01, k) for a, y, k in ((-.02, 1.5, 'c83a2e'), (.18, 1.02, '3a7ab0'), (.05, .74, 'd8b03a'))]
    # la pieza de los chicos: la carpa de sábanas, las dos camitas y el placard
    with con(18.12, 1.15, 0): caja(0, 0, 0, .82, .3, 1.6, 'e8e0d0'); caja(0, .3, .02, .78, .14, 1.52, 'f0ece0'); caja(0, 0, -.82, .86, .8, .06, 'e8e0d0'); caja(0, .43, .25, .82, .05, 1.05, '7aa0b8'); caja(0, .44, -.56, .5, .09, .28, 'f4f0e4'); choca(0, 0, .84, 1.66, .46)
    for a, k in ((-.46, -1), (.46, 1)): cara([(16.7 + k * .62, .02, 2.95), (16.7 + k * .62, .02, 2.05), (16.7, .98, 2.05), (16.7, .98, 2.95)][::k], '@sabana'); cara([(16.7 + k * .62, .02, 2.95), (16.7 + k * .62, .02, 2.05), (16.7, .98, 2.05), (16.7, .98, 2.95)][::-k], '@sabana')
    tubo((16.7, .98, 1.98), (16.7, .98, 3.02), .015, .015, 'a87c4c', 5); [tubo((16.7 + s * .62, 0, z), (16.7, 1.0, z), .014, .014, 'a87c4c', 5) for s in (-1, 1) for z in (2.05, 2.95)]; choca(16.7, 2.5, 1.2, .9, .8)
    bola((16.55, .07, 2.95), (.2, .08, .16), 'c86a7a', 4, 7); bola((16.85, .07, 2.85), (.18, .08, .16), 'd8b050', 4, 7); bola((17.02, .1, 3.1), (.08, .1, .07), 'e8dcd0', 4, 7); [bola((17.02 + s * .03, .24, 3.08), (.02, .08, .025), 'e8dcd0', 3, 5) for s in (-1, 1)]; bola((17.02, .18, 3.1), (.055, .055, .055), 'e8dcd0', 4, 6)
    caja(18.2, 0, 2.75, .5, .34, .36, 'd8a85a', 90, tapa='8a5a30'); choca(18.2, 2.75, .36, .5, .34); papeles(15.8, 17.6, 1.2, 1.9, 4, 14)
    # el placard: el cajón de madera; las puertas, cerradas o abiertas, van aparte
    x, z, p, h = 14.96, .98, .58, 2.0; choca(x, z, p, 1.5, h)
    caja(x, 0, z, p, .08, 1.5, '6a4428'); caja(x, h - .06, z, p, .06, 1.5, '6a4428', tapa='8a5c38'); caja(x - p / 2 + .02, .08, z, .04, h - .14, 1.5, '3a2416'); [caja(x, .08, z + s * .73, p, h - .14, .04, '7a5030') for s in (-1, 1)]; caja(x, 1.62, z, .5, .03, 1.4, '5a3820'); [caja(x - .04, 1.0 + .06 * (i % 3), z - .5 + .17 * i, .3, .62 - .06 * (i % 3), .06, k) for i, k in enumerate(('c8c0b0', '5a4a3a', 'd88a94', '8a2438', '4a6a8a', 'd8b050', 'c8c0b0'))]
    en('placardCerrado'); [caja(x + p / 2 + .01, .06, z + s * .375, .03, h - .1, .74, '8e5c34') or caja(x + p / 2 + .03, .95, z + s * .06, .02, .14, .03, 'c8ccc8') for s in (-1, 1)]
    en('placardAbierto'); [caja(x + p / 2 + (.3 if s > 0 else .02), .06, z + s * .76, .62 if s > 0 else .05, h - .1, .03, '8e5c34', -14 * s if s > 0 else 0) for s in (-1, 1)]
    # el perchero de la entrada, con el pilotín y la mochila
    en_pared(22); _base[0] = 1.0; caja(12.12, 1.55, 4.42, .05, .08, .7, '7a5030'); caja(12.17, .98, 4.6, .1, .55, .32, 'e8c030'); caja(12.19, 1.46, 4.6, .12, .14, .2, 'f0d048'); [caja(12.17, 1.04, 4.6 + s * .19, .08, .4, .08, 'd8b028') for s in (-1, 1)]; caja(12.2, 1.02, 4.22, .16, .38, .3, 'b84a6a'); caja(12.29, 1.06, 4.22, .04, .18, .22, 'd86a8a')
    en('c_pilas5'); caja(14.3, .4, 8.12, .06, .03, .19, '1c1c20', 24); [caja(14.3, .43, 8.08 + .035 * i, .03, .004, .015, 'c8302a' if not i else '8a8a90', 24) for i in range(3)]
    en('c_jugo'); caja(13.45, .91, .4, .09, .17, .07, 'e88a3a', 10); caja(13.72, .91, .4, .24, .07, .1, '3a6ab0', -14); tubo((13.46, 1.08, .4), (13.48, 1.16, .4), .008, .008, 'f0f0f0', 4)
    en('charquitos'); [mancha(x, z, r, k, .018, 12, i) for i, (x, z, r, k) in enumerate(((12.35, 5.45, .3, '4a4438'), (12.9, 5.6, .16, '5a5040')))]

def colgado():
    en_pared(10); cuelga(3.0, 3.5, 1.35, 1.85, 4.4, '@casamiento'); cuelga(1.65, 2.75, 1.35, 1.95, 4.4, '@afiche'); en_pared(1); cuelga(5.75, 6.3, 1.25, 1.85, 0, 'c8dce0'); en_pared(2); _base[0] = 1.45; caja(8.4, 1.45, .2, 1.0, .6, .28, '4e7a72', frente='6a968c')
    en_pared(4); [(_base.__setitem__(0, .1), [caja(.13, .1, z + (q - 1) * .11, .06, 2.15, .11, ('c8b89a', 'b4a486')[q % 2]) for q in range(3)]) for z in (5.8, 8.4)]; _base[0] = 2.24; caja(.13, 2.24, 7.1, .04, .04, 2.9, '5a5a5c')
    en_pared(27); cuelga(14.95, 15.55, 1.35, 1.8, 3.6, '@foto2'); cuelga(16.1, 16.6, 1.3, 1.75, 3.6, '@foto')
    en_pared(23); cuelga(13.45, 13.75, 1.3, 1.7, -.06, '@dibujo2'); _base[0] = 1.45; caja(14.28, 1.45, .2, .5, .6, .28, '4e7a72', frente='6a968c')
    # la pieza de Espe: los dibujos y las estrellitas que brillan
    en_pared(24); cuelga(15.36, 15.66, 1.3, 1.7, 0, '@dibujo1'); cuelga(15.74, 16.04, 1.42, 1.82, 0, '@dibujo2'); cuelga(18.1, 18.4, 1.28, 1.68, 0, '@dibujo3')
    en('m29_estrellas'); _base[0] = 1.55
    with prende(.42):
        for z, y, r in ((2.05, 2.2, 1), (2.3, 1.78, 0), (2.55, 2.08, 1), (2.78, 1.62, 0), (2.9, 2.24, 0), (3.08, 1.9, 1), (3.32, 2.12, 0), (3.36, 1.6, 1), (2.2, 1.5, 0)): [caja(14.6 + G / 2 + .008, y + b * .04 - .02, z + a * .04, .012, .04, .04, 'c8f088' if a or b else 'f0ffd0') for a, b in (((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)) if r else ((0, 0),))]
    for m, a, b, z, y in ((24, 16.2, 17.8, .13, .5),):
        en_pared(m); _base[0] = y; [caja(x + (q - 1) * .1, y, z, .1, 2.22 - y, .05, ('d8a0a8', 'c88c96')[q % 2]) for x in (a, b) for q in range(3)]; _base[0] = 2.22; caja((a + b) / 2, 2.22, z, b - a + .4, .04, .04, '8a5c38')
    en_pared(22); _base[0] = 0.; cuelga(6.08, 6.32, 1.6, 1.78, 12, '@5a', 'v')
def hace():
    empieza(CUARTOS_5, PISO_5, PARED_5, PAREDES_5); pisos(); alfombra_pasillo()
    alfo(3.9, 7.0, 2.4, 1.8, '7a8a7a', 'c8c0a8', '5a6a5a'); alfo(8.55, 8.25, .45, .75, '4a4a44', '3a3a36', '4a4a44'); alfo(14.4, 8.0, 2.4, 1.6, '8a4a3a', 'd0b078', '5a5a4a'); alfo(12.5, 5.45, .5, .75, '5a4a34', '43382a', '5a4a34'); alfo(16.5, 1.5, 1.5, .8, 'd8b050', 'e8c878', '7aa0b8')
    paredes(); cinco_b(); pasillo(); cinco_a(); colgado(); guarda('piso5')
