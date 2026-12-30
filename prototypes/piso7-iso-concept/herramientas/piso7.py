# PROTOTYPE - NOT FOR PRODUCTION
"""El piso 7: el 7 B de Josefa, el pasillo y el 7 A de Ramírez. Metros, ejes de Godot (x este, y arriba, z sur). La planta (cuartos y paredes) es la de todos los pisos."""
from edificio import *
from edificio import _base

CUARTOS_7 = {'pieza': (0, 0, 4.2, 4.4), 'bano': (4.2, 0, 6.6, 2.6), 'hall': (4.2, 2.6, 6.6, 4.4), 'cocina': (6.6, 0, 9, 4.4), 'living': (0, 4.4, 9, 10), 'pasillo': (9, 1.8, 12, 10), 'living7a': (12, 3.6, 21, 10), 'cocina7a': (12, 0, 14.6, 3.6), 'cuarto7a': (14.6, 0, 18.6, 3.6), 'bano7a': (18.6, 0, 21, 3.6)}
PISO_7 = {'pieza': 'parquet', 'bano': 'azulejo', 'hall': 'parquet', 'cocina': 'cocina', 'living': 'parquet', 'pasillo': 'granito', 'living7a': 'parquet7a', 'cocina7a': 'cocina7a', 'cuarto7a': 'parquet7a', 'bano7a': 'azulejo7a'}
PARED_7 = {'pieza': 'papel', 'bano': 'azulejo', 'hall': 'pared', 'cocina': 'paredcocina', 'living': 'pared', 'pasillo': 'paredpasillo', 'living7a': 'pared7a', 'cocina7a': 'pared7a', 'cuarto7a': 'pared7a', 'bano7a': 'azulejo7a', '': 'pared'}
# eje, línea, desde, hasta, cuarto de un lado (norte u oeste), del otro, aberturas: (tipo, desde, hasta, nombre, variante de puerta, bisagra al final, para dónde abre)
PAREDES_7 = [
    ('h', 0, 0, 4.2, '', 'pieza', [('v', 1.2, 2.8)]), ('h', 0, 4.2, 6.6, '', 'bano', []), ('h', 0, 6.6, 9, '', 'cocina', [('v', 7.2, 8.0)]),
    ('v', 0, 0, 4.4, '', 'pieza', []), ('v', 0, 4.4, 10, '', 'living', [('v', 6.0, 8.2)]),
    ('v', 4.2, 0, 2.6, 'pieza', 'bano', []), ('v', 4.2, 2.6, 4.4, 'pieza', 'hall', [('p', 3.1, 3.95, 'pieza', 1, 0, -1)]),
    ('v', 6.6, 0, 2.6, 'bano', 'cocina', []), ('v', 6.6, 2.6, 4.4, 'hall', 'cocina', []),
    ('h', 2.6, 4.2, 6.6, 'bano', 'hall', [('p', 5.0, 5.8, 'bano', 1, 1, -1)]),
    ('h', 4.4, 0, 4.2, 'pieza', 'living', []), ('h', 4.4, 4.2, 6.6, 'hall', 'living', [('a', 4.6, 6.2)]), ('h', 4.4, 6.6, 9, 'cocina', 'living', [('a', 7.0, 8.7)]),
    ('v', 9, 0, 1.8, 'cocina', '', []), ('v', 9, 1.8, 4.4, 'cocina', 'pasillo', []), ('v', 9, 4.4, 10, 'living', 'pasillo', [('p', 7.8, 8.7, '7b', 0, 1, -1)]),
    ('h', 1.8, 9, 12, '', 'pasillo', [('p', 10.85, 11.75, 'escalera', 4, 1, -1)]), ('h', 10, 0, 9, 'living', '', []), ('h', 10, 9, 12, 'pasillo', '', []), ('h', 10, 12, 21, 'living7a', '', []),
    ('v', 12, 0, 1.8, '', 'cocina7a', []), ('v', 12, 1.8, 3.6, 'pasillo', 'cocina7a', []), ('v', 12, 3.6, 10, 'pasillo', 'living7a', [('p', 5.0, 5.9, '7a', 2, 0, 1)]),
    ('h', 0, 12, 14.6, '', 'cocina7a', [('v', 12.8, 13.9)]), ('h', 0, 14.6, 18.6, '', 'cuarto7a', [('v', 16.3, 17.7)]), ('h', 0, 18.6, 21, '', 'bano7a', []),
    ('h', 3.6, 12, 14.6, 'cocina7a', 'living7a', [('a', 12.5, 14.2)]), ('h', 3.6, 14.6, 18.6, 'cuarto7a', 'living7a', [('p', 17.2, 18.05, 'cuarto7a', 3, 0, -1)]), ('h', 3.6, 18.6, 21, 'bano7a', 'living7a', [('p', 19.2, 20.05, 'bano7a', 3, 0, -1)]),
    ('v', 14.6, 0, 3.6, 'cocina7a', 'cuarto7a', []), ('v', 18.6, 0, 3.6, 'cuarto7a', 'bano7a', []), ('v', 21, 0, 3.6, 'bano7a', '', []), ('v', 21, 3.6, 10, 'living7a', '', [])]
def siete_b():
    en('fijo'); _base[0] = 0.
    # la pieza de Josefa
    cama(.68, 1.28, 0, 'e0d4c4', '8a3a4e', 'f0e6d4'); caja(1.55, 0, .42, .46, .5, .4, '8a5c38', frente='a8744a'); caja(1.55, .3, .63, .12, .03, .02, 'd8b45a'); choca(1.55, .42, .46, .4, .5); velador(1.48, .5, .36, luz='velador_luz')
    biblio(.26, 3.45, 90, 1.15, 1.75, '@libros'); caja(3.45, 0, .36, .95, .48, .44, '6a4428', frente='8a5c38'); choca(3.45, .36, .95, .44, .9); tvtubo(3.4, .48, .34, 0); planta(2.75, .36, 0, 1.); mesa(3.72, 1.75, .62, .95, .74, '9a6a40', 0); silla(3.12, 1.8, 90)
    for i, (dx, dz, k) in enumerate(((-.1, -.25, 'e8e0cc'), (.08, .1, 'c8d8e0'), (-.12, .28, 'e8c8a0'))): caja(3.72 + dx, .74, 1.75 + dz, .21, .02 + .02 * i, .29, k, 8 * i - 6)
    caja(3.9, .74, 1.55, .1, .1, .1, 'c86a3a'); caja(1.0, .52, 1.95, .09, .015, .16, '1c1c22', 20); caja(1.6, 0, 1.7, .28, .05, .12, 'e8e0d8', 20); caja(1.72, 0, 1.92, .28, .05, .12, 'e8e0d8', -30); bola((3.95, .16, 4.05), (.24, .2, .22), '4a6a8a', 4, 7)
    # el baño y el paso
    banera(5.0, .5, 0); inodoro(6.25, 1.0, -90); lavatorio(6.25, 2.05, -90); tubo((4.55, 0, 2.1), (4.55, .5, 2.1), .16, .18, 'c8a878', 8, 'e0d4c0')
    caja(4.5, 0, 3.0, .36, .84, .32, '7a5232', frente='946a44'); choca(4.46, 2.9, .4, .4, .84); bola((4.5, .92, 3.0), (.1, .1, .1), '4a7a72', 4, 7)
    # la cocina
    mesada(6.72, 8.0, .4); horno(8.28, .4)
    caja(7.05, .91, .36, .3, .02, .3, '8c9490'); tubo((8.2, .9, .3), (8.2, 1.06, .3), .1, .1, 'c84a3a', 9, '3a1a1a'); [tubo((7.45 + i * .1, .91, .3), (7.45 + i * .1, 1.05 + .03 * i, .3), .035, .03, k, 6) for i, k in enumerate(('d8c8a0', '5a7a4a', 'b0703a'))]
    with con(6.99, 1.55, 90): heladera(0, 0)
    mesa(7.9, 2.9, .9, .7, .74, 'c8b89a'); silla(7.9, 2.32, 0); silla(8.55, 2.95, -90); tubo((7.8, .74, 2.8), (7.8, .82, 2.8), .13, .17, 'd0c0a0', 9, 'c87a34')
    # el living
    caja(2.2, 0, 4.72, 1.5, .5, .42, '6a4428', frente='8a5c38'); choca(2.2, 4.72, 1.5, .42, .95); tvtubo(2.2, .5, 4.7, 0); biblio(.62, 4.65, 0, .9, 1.7, '@libros2', 'a8804e'); planta(3.6, 4.8, 0, 1.25)
    sillon(2.3, 8.0, 180, 1.75, '4a6a6a', '6a8e8a'); sillon(4.15, 6.7, -90, .92, '8a5a3a', 'b07a4e'); mesa(2.35, 6.65, .95, .55, .4, 'b07c4c'); caja(2.2, .4, 6.6, .26, .03, .2, 'c84a3a', 12); tubo((2.6, .4, 6.75), (2.6, .5, 6.75), .045, .04, 'e8e0d0', 7, '5a3018')
    mesa(5.7, 8.35, 1.35, .85, .75, '9a6a40'); [silla(*q) for q in ((5.35, 7.65, 0), (6.1, 7.65, 0), (5.4, 9.05, 180), (6.62, 8.5, -90))]; tubo((5.7, .75, 8.35), (5.7, .84, 8.35), .11, .18, 'e0d8c4', 9, 'd89a3a'); [bola((5.7 + a, .89, 8.35 + b), .06, k, 4, 6) for a, b, k in ((.04, .03, 'd8742e'), (-.06, 0, 'c8b03a'), (.02, -.06, 'a8322e'))]
    with con(8.74, 6.55, -90): caja(0, 0, 0, 1.25, .82, .36, '7a5232', frente='946a44'); [caja(-.31 + .62 * i, .5, .185, .5, .22, .02, 'a87a50') for i in (0, 1)]; [caja(-.31 + .62 * i, .6, .2, .1, .03, .02, 'd8b45a') for i in (0, 1)]; choca(0, 0, 1.25, .36, .82)
    velador(8.74, .82, 6.95, 'c8b890'); planta(.4, 9.5, 0, 1.4); caja(8.6, 0, 9.55, .3, .5, .3, '4a4a52'); [tubo((8.55 + .1 * i, .3, 9.55), (8.5 + .14 * i, .95, 9.5), .02, .03, k, 5) for i, k in enumerate(('2a3a6a', '7a2a34'))]; choca(8.6, 9.55, .3, .3, .5)
    en('c_llaves'); caja(8.74, .82, 6.3, .16, .02, .1, 'e8c860', 20); tubo((8.68, .84, 6.22), (8.74, .84, 6.2), .035, .035, 'f0d878', 6)
    en('c_linterna'); tubo((1.62, .52, .52), (1.62, .52, .74), .035, .05, 'c83a2e', 7, 'f0f0e0')

def colgado():
    en_pared(3); cuelga(2.05, 2.55, 1.35, 1.78, 0, '@foto', 'v'); cuelga(.45, 1.1, 1.3, 2.2, 0, '@afiche', 'v')
    # las lucecitas: en la pared de la ventana y en la de la cama. Con y sin luz.
    for nom, k in (('luces', .9), ('apagadas', 0)):
        for i, (L, f) in {0: (4.1, lambda t: (.1 + t, 0)), 3: (4.2, lambda t: (0, .1 + t))}.items():
            en(f'm{i}_{nom}')
            for j in range(22):
                t = L * j / 22; h = 2.36 - .16 * abs(math.sin(t * 2.3)); a, b = f(t); x, z = (a, .1) if i == 0 else (.1, b); _base[0] = h - .1
                with prende(k): bola((x, h - .05, z), .032 if k else .025, ('ffd070', 'ff9a5a', 'ffe8b0', 'f07a7a')[j % 4] if k else '8a7a60', 3, 5)
                _base[0] = h - .02; t2 = L * (j + 1) / 22; h2 = 2.36 - .16 * abs(math.sin(t2 * 2.3)); a2, b2 = f(t2); tubo((x, h, z), (a2 if i == 0 else .1, h2, .1 if i == 0 else b2), .008, .008, '2a3a2a', 3)
    en('tele_luz'); _base[0] = 0.
    with prende(.9): caja(3.4, .53, .5, .46, .33, .02, '1c1c1e', frente='@tele')
    en_pared(0) # las cortinas
    for x in (1.02, 2.98): _base[0] = .5; [caja(x + (q - 1) * .1, .5, .13, .1, 1.75, .06, ('a84a5a', '8e3c4c')[q % 2]) for q in range(3)]
    _base[0] = 2.24; caja(2.0, 2.24, .13, 2.3, .04, .04, '6a4a30')
    en_pared(4)
    for z in (5.8, 8.4): _base[0] = .1; [caja(.13, .1, z + (q - 1) * .11, .06, 2.15, .11, ('8a9a7a', '74866a')[q % 2]) for q in range(3)]
    _base[0] = 2.24; caja(.13, 2.24, 7.1, .04, .04, 2.9, '6a4a30')
    en_pared(10); cuelga(3.0, 3.45, 1.4, 1.8, 4.4, '@foto2')
    en_pared(1); cuelga(5.75, 6.3, 1.2, 1.8, 0, 'c8dce0')
    en_pared(2); _base[0] = 1.45; caja(8.4, 1.45, .2, 1.0, .6, .28, '4e7a72', frente='6a968c'); caja(8.4, 1.5, .345, .015, .5, .01, '35564f')
    # el pasillo
    en_pared(16); _base[0] = 0.; caja(9.95, 0, 1.9, 1.16, 2.16, .05, '5e6669', frente='5e6669'); caja(9.95, .02, 1.91, 1.0, 2.05, .05, '3a4042', frente='@ascensor'); _base[0] = 1.05; caja(10.66, 1.05, 1.9, .1, .18, .03, 'a8b0b0'); caja(10.66, 1.12, 1.92, .04, .04, .02, 'c83a2e')
    _base[0] = 2.2
    with prende(.75): caja(11.3, 2.2, 1.93, .78, .22, .06, '0e6a3a', frente='@salida')
    en_pared(14); cuelga(2.6, 3.75, 1.15, 1.95, 9, '@cartelera', 'v')
    en_pared(15); _base[0] = .75; caja(9.16, 1.4, 5.6, .06, .1, .2, 'e8e0d0'); tubo((9.2, .8, 5.6), (9.2, 1.28, 5.6), .085, .085, 'c0281e', 8); tubo((9.2, 1.28, 5.6), (9.2, 1.4, 5.6), .04, .03, '2a2a2a', 6); tubo((9.22, 1.34, 5.62), (9.3, .95, 5.68), .015, .025, '1c1c1c', 5); _base[0] = 1.6; cuelga(8.86, 9.1, 1.6, 1.78, 9, '@7b', 'v')
    en('fijo'); _base[0] = 0.; planta(11.65, 9.5, 0, 1.5); caja(9.3, 0, 9.3, .3, .45, .9, '5a3a24', tapa='7c1e30'); choca(9.3, 9.3, .3, .9, .45); tubo((9.32, 0, 2.3), (9.32, .55, 2.3), .13, .16, '8c9490', 9, '1c1c1c'); choca(9.32, 2.3, .3, .3, .55)

def siete_a():
    en('fijo'); _base[0] = 0.
    # el living: abandonado hace días
    sillon(16.2, 8.1, 180, 1.75, '5c5240', '74684e', True); mesa(16.2, 6.85, .95, .55, .4, '6a4a30'); [tubo((16.0 + a, .4, 6.8 + b), (16.0 + a, .4 + h, 6.8 + b), .035, .03, k, 6) for a, b, h, k in ((0, 0, .22, '3a5a2a'), (.12, .1, .22, '3a5a2a'), (.35, -.1, .1, 'd8d0b8'))]; caja(16.5, .4, 6.98, .2, .03, .2, 'c8b890', 15)
    caja(15.75, 0, 3.94, 1.3, .5, .42, '4a3220', frente='5c4028'); choca(15.75, 3.94, 1.3, .42, .95); tvtubo(15.65, .5, 3.92, 0, '1c2224')
    mesa(13.6, 8.5, 1.1, .8, .75, '7a5638'); silla(13.4, 7.85, 10, '5a3e26', '6e4c30'); caja(14.35, 0, 9.0, .44, .05, .44, '6e4c30', 30); caja(14.45, 0, 9.25, .42, .3, .04, '6e4c30', 30, incl=40); choca(14.4, 9.05, .5, .5, .3) # la silla tirada
    [tubo((13.4 + .22 * i, .75, 8.4 + .1 * (i % 2)), (13.4 + .22 * i, .78, 8.4 + .1 * (i % 2)), .1, .13, 'c8c0a8', 8, '5a6a3a') for i in range(3)]
    for x, z, w, h, f, g in ((20.4, 9.45, .6, .5, .5, 5), (19.8, 9.55, .5, .36, .4, -8), (20.4, 9.42, .44, .32, .4, -14)): caja(x, .5 if w == .44 else 0, z, w, h, f, 'a87c4c', g, tapa='b88a58')
    choca(20.1, 9.5, 1.2, .55, .7); sillon(18.75, 8.0, -90, .92, '5c5240', '74684e'); planta(20.5, 6.6, 0, 1.2, ('6a5a34', '5a4a2c', '7a6a3c')); biblio(12.35, 7.6, 90, 1.0, 1.5, '@libros2', '4a3220')
    for i, (x, z, g) in enumerate(((15.0, 5.6, 20), (17.3, 5.3, -35), (13.4, 6.4, 60), (19.4, 6.6, 10), (17.9, 9.2, 75), (14.9, 7.4, 100))): caja(x, 0, z, .21, .012, .29, ('d0c8b0', 'b8b098', 'c8bc98')[i % 3], g)
    # la cocina
    mesada(13.0, 14.45, .4, True); horno(12.42, .4, True); [tubo((13.3 + .16 * i, .91, .42), (13.3 + .16 * i, .95 + .04 * (i % 3), .42), .1, .12, ('c8c0a8', 'a8b0a8')[i % 2], 8, '4a5a34') for i in range(4)]
    with con(14.2, 1.45, -90): heladera(0, 0, 'a8ac9c')
    mancha(13.8, 1.7, .3, '4a5a34'); caja(12.4, 0, 1.6, .4, .45, .34, '2a2c30', 10); bola((12.42, .5, 1.62), (.22, .16, .2), '2a2c30', 4, 7); choca(12.4, 1.6, .42, .4, .5)
    # la pieza de Ramírez
    cama(15.35, 1.28, 0, 'b8b498', '5a6448', 'c0bca4', '4a3220', True); mancha(15.4, 1.5, .28, '4c8a3a', .57, 9); caja(16.22, 0, .42, .46, .5, .4, '4a3220', frente='5c4028'); caja(16.22, .3, .63, .12, .03, .02, 'a8945a'); choca(16.22, .42, .46, .4, .5)
    caja(16.1, .5, .4, .14, .11, .09, '7a2a24'); caja(16.1, .52, .455, .1, .07, .01, 'e0d8c0'); mesa(18.2, 1.3, .6, 1.2, .74, '6a4a30'); silla(17.6, 1.35, 90, '4a3220', '5c4028'); caja(18.2, .74, 1.65, .22, .015, .3, 'e0d8c0', 5); [caja(18.2, .756, 1.56 + .05 * i, .16, .004, .015, '8a8468', 5) for i in range(4)]
    caja(14.98, 0, 3.15, .55, .4, .6, '5c4a30', tapa='6e5a3c'); choca(14.95, 3.1, .6, .7, .4); caja(16.7, 0, 2.6, .5, .06, .36, '34456a', 30); caja(17.0, 0, 2.75, .3, .05, .4, '2a3654', -20)
    # el baño, donde se encerró
    banera(19.55, .5, 0, 'b8bca8', '3f7a3a'); mancha(19.55, .5, .3, '4c9a42', .215, 11); inodoro(20.7, 1.35, -90, 'b8bca8'); lavatorio(20.7, 2.4, -90, 'b8bca8'); caja(19.1, 0, 1.6, .3, .02, .4, 'c8d8d8', 40)
    en('c_pistola'); caja(16.3, .5, .5, .19, .03, .05, '3a4048', 24); caja(16.24, .5, .47, .06, .03, .11, '2a2e34', 24)
    en('c_cargador'); caja(18.15, .74, 1.02, .05, .035, .13, '4a525a', 15); caja(18.15, .775, .98, .04, .01, .03, 'd8b050', 15)
    en('c_handy'); caja(18.28, .74, 1.3, .08, .05, .2, '22262a', -12); tubo((18.26, .77, 1.2), (18.22, .77, 1.02), .01, .01, '22262a', 4); caja(18.28, .79, 1.33, .04, .006, .05, '6a8a5a', -12)
    en('c_pilas'); tubo((15.0, .42, 3.1), (15.2, .42, 3.2), .05, .035, '5a5a30', 7)
    en_pared(27); cuelga(14.75, 15.35, 1.35, 1.8, 3.6, '@diploma')
    # el uniforme, colgado al lado de la puerta de la pieza
    _base[0] = .75; caja(18.35, 1.78, 3.72, .3, .03, .04, '6a4a30'); caja(18.35, 1.18, 3.75, .4, .6, .1, '34456e'); caja(18.35, 1.42, 3.805, .26, .08, .01, 'd9b24c'); [caja(18.35 + s * .23, 1.15, 3.75, .1, .56, .09, '2a3860') for s in (-1, 1)]; caja(18.35, .75, 3.75, .3, .45, .07, '222c48')
    en_pared(24); cuelga(15.3, 15.75, 1.4, 1.75, 0, '@foto'); en_pared(30); cuelga(.9, 1.5, 1.2, 1.75, 18.6, 'a8bcb8', 'v') # el espejo del baño
    en_pared(28); _base[0] = .8; caja(20.45, 1.0, 3.69, .52, .46, .012, '98947a', frente='@mano', lados='f')
    en_pared(23); _base[0] = 1.45; caja(14.25, 1.45, .2, .55, .6, .28, '6a7462', frente='7c8a74')

def baba():
    en('baba'); _base[0] = 0.; k = np.random.default_rng(5); P = [(12.6, 5.5), (13.6, 5.7), (14.7, 5.3), (15.8, 5.0), (17.0, 4.9), (18.2, 4.6), (19.1, 4.5), (19.6, 4.0), (19.6, 3.4)]
    for i in range(len(P) - 1):
        for j in range(5): t = j / 5; x = P[i][0] + (P[i + 1][0] - P[i][0]) * t + k.uniform(-.09, .09); z = P[i][1] + (P[i + 1][1] - P[i][1]) * t + k.uniform(-.09, .09); mancha(x, z, k.uniform(.07, .19), ('3f8a3c', '4c9a42', '37783a')[j % 3], .024 + .001 * j, 9, 1 + i * 9 + j)
    for x, z, r in ((19.6, 3.95, .42), (19.5, 2.6, .5), (19.9, 1.7, .4), (17.6, 4.3, .2), (17.6, 3.0, .24), (16.4, 1.9, .3), (14.0, 5.9, .22)): mancha(x, z, r, '3f8a3c', .03, 13); mancha(x + .05, z - .04, r * .55, '58b04c', .034, 11)

def hace():
    empieza(CUARTOS_7, PISO_7, PARED_7, PAREDES_7); pisos(); alfombra_pasillo()
    alfo(2.2, 2.75, 1.7, 1.3, '5a6a8a', 'd8c8a0', 'b85868'); alfo(2.3, 6.7, 2.6, 1.9, '8a4a34', 'd0b078', '4a5a4a'); alfo(16.2, 6.9, 2.4, 1.7, '4a4a3c', '6e6a50', '3a3c34'); alfo(5.4, 2.1, .7, .45, '8ab0b0', 'c8dcd8', '8ab0b0'); alfo(8.55, 8.25, .45, .75, '6a5a3a', '4a3e28', '6a5a3a'); alfo(12.5, 5.45, .5, .75, '3e3a30', '2c2a24', '3e3a30')
    paredes(); siete_b(); colgado(); siete_a(); baba(); guarda('piso7')
