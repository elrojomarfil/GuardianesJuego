# PROTOTYPE - NOT FOR PRODUCTION
"""El piso 6, con la planta del 7: el 6 B de Hernán (revuelto, con la puerta forzada), el pasillo con el ascensor abierto y el 6 A de doña Nélida."""
from edificio import *
from edificio import _base
from piso7 import CUARTOS_7, PAREDES_7
OTRO = {'pieza': 'pieza6', 'bano': 'bano6', 'hall': 'hall6', 'cocina': 'cocina6', 'living': 'living6', 'pasillo': 'pasillo6', 'living7a': 'living6a', 'cocina7a': 'cocina6a', 'cuarto7a': 'cuarto6a', 'bano7a': 'bano6a', '7b': '6b', '7a': '6a', 'escalera': 'escalera', '': ''}
VAR = {'pieza6': 1, 'bano6': 1, '6b': 0, '6a': 0, 'escalera': 4, 'cuarto6a': 1, 'bano6a': 1}
CUARTOS_6 = {OTRO[k]: v for k, v in CUARTOS_7.items()}
PAREDES_6 = [(e, l, a, b, OTRO[p], OTRO[q], [(t[0], t[1], t[2], OTRO[t[3]], VAR[OTRO[t[3]]], *t[5:]) if t[0] == 'p' else t for t in ab]) for e, l, a, b, p, q, ab in PAREDES_7]
PISO_6 = {'pieza6': 'parquet', 'bano6': 'azulejo', 'hall6': 'parquet', 'cocina6': 'cocina', 'living6': 'parquet', 'pasillo6': 'granito', 'living6a': 'parquet6a', 'cocina6a': 'cocina', 'cuarto6a': 'parquet6a', 'bano6a': 'azulejo'}
PARED_6 = {'pieza6': 'pared6b', 'bano6': 'azulejo', 'hall6': 'pared6b', 'cocina6': 'paredcocina', 'living6': 'pared6b', 'pasillo6': 'paredpasillo', 'living6a': 'papel6a', 'cocina6a': 'paredcocina', 'cuarto6a': 'papel6a', 'bano6a': 'azulejo', '': 'pared'}

def papeles(x0, x1, z0, z1, n, sem=3): # hojas tiradas
    q = np.random.default_rng(sem); [caja(q.uniform(x0, x1), .003 * (i % 4), q.uniform(z0, z1), .21, .006, .29, ('e4e0d0', 'd4d0bc', 'f0ece0')[i % 3], q.uniform(0, 180)) for i in range(n)]
def libros_tirados(x0, x1, z0, z1, n, sem=4): q = np.random.default_rng(sem); [caja(q.uniform(x0, x1), 0, q.uniform(z0, z1), .16, .045, .23, ('46608c', '963232', 'ceb260', '4a7a52', '5a5a62')[i % 5], q.uniform(0, 180), tapa=('5a78a8', 'b04444', 'dcc478', '5e9266', '6e6e78')[i % 5]) for i in range(n)]
def silla_tirada(x, z, g, c='5a4632', t='7a6046'):
    with con(x, z, g):
        caja(0, 0, .1, .44, .42, .05, t); caja(0, 0, -.12, .42, .04, .48, t); [caja(sx * .19, .02 + .34 * k, .32, .04, .04, .44, c) for sx in (-1, 1) for k in (0, 1)]
        choca(0, .1, .5, .7, .4)

def seis_b():
    en('fijo'); _base[0] = 0.
    # la pieza de Hernán: el escritorio abajo de la ventana, la cama sin hacer
    cama(3.62, 1.12, 0, 'd4d8d8', '4a5a72', 'e4e4dc', '4a3a2c', True); caja(3.6, .59, .42, .21, .008, .29, 'f0ece0', 25)
    mesa(1.75, .5, 1.75, .66, .74, '7a5c3e', sombra='4a3624'); silla(1.8, 1.05, 180, '3a3a40', '50505a')
    caja(1.35, .74, .48, .38, .02, .27, '2c2e34'); caja(1.35, .76, .36, .38, .25, .02, '2c2e34', incl=-12)
    en('compu')
    with prende(.42): caja(1.35, .775, .372, .33, .2, .012, '2c2e34', frente='@compu', lados='f', incl=-12)
    en('fijo'); caja(1.85, .74, .55, .19, .025, .26, '2a4a3a', -8); caja(1.88, .766, .56, .16, .004, .22, 'e8e4d4', -8); [caja(2.24 + .02 * i, .74 + .012 * i, .5, .21, .012, .29, k, 7 * i - 8) for i, k in enumerate(('e4e0d0', 'f0ece0', 'e4e0d0', 'f4f0e4'))]; caja(2.27, .79, .42, .13, .003, .012, 'c03028', 20)
    tubo((2.5, .74, .62), (2.5, .84, .62), .045, .05, 'e8e8e4', 8, '2a1a12'); velador(1.0, .74, .34, 'a8b0b8')
    biblio(.26, 3.75, 90, 1.1, 1.85, '@libros2', '4a3826'); [caja(.62, .02 + .06 * i, 4.12, .2, .05, .26, k, 12 * i) for i, k in enumerate(('46608c', '963232', 'ceb260', '4a7a52'))]
    caja(2.5, .0, 2.75, .25, .03, .33, '9a7a3a', 24); papeles(1.7, 3.2, 2.2, 3.5, 11); bola((3.8, .1, 2.6), (.2, .12, .24), '6a7a8a', 4, 7)
    # el baño y el paso
    banera(5.0, .5, 0, 'dcdcd0', 'b0bcb4'); inodoro(6.25, 1.0, -90, 'dcdcd0'); lavatorio(6.25, 2.05, -90, 'dcdcd0'); caja(5.35, 0, 1.7, .7, .02, .42, '6a7a8a', 8)
    caja(4.5, 0, 3.0, .36, .84, .32, '5a4632', frente='6e5840'); choca(4.46, 2.9, .4, .4, .84); caja(4.95, 0, 3.35, .3, .12, .22, '6e5840', 40); papeles(4.9, 6.2, 2.9, 4.1, 5, 8)
    # la cocina: la alacena, contra la pared del paso, que no tape a Josefa
    mesada(6.72, 8.0, .4); horno(8.28, .4); [tubo((6.95 + .17 * i, .91, .4), (6.95 + .17 * i, .99, .4), .045, .05, 'e0dcd0', 7, '4a3424') for i in range(4)]
    with con(6.99, 1.55, 90): heladera(0, 0, 'c8ccc8')
    with con(6.84, 2.5, 90): caja(0, 0, 0, 1.1, 1.75, .4, '8a7454', frente='a08a66'); [caja(-.27 + .54 * i, .08, .205, .48, .74, .02, 'b49c74') for i in (0, 1)]; caja(-.27, .92, .205, .48, .76, .02, 'b49c74'); caja(.27, .92, .206, .46, .74, .01, '4a3c2a'); caja(.6, .92, .44, .02, .76, .46, 'b49c74'); choca(0, 0, 1.12, .42, 1.75)
    en('c_aguaHn'); tubo((6.96, .95, 2.33), (6.96, 1.22, 2.33), .09, .09, '8ab8d0', 8, '4a78a0'); [caja(6.97, .93 + .035 * i, 2.6, .13, .03, .2, k, 6 * i) for i, k in enumerate(('c84a3a', 'd8a03a', 'c84a3a'))]
    en('fijo'); mesa(8.5, 2.9, .8, .7, .74, '9a8a6a'); silla(8.45, 3.6, 180, '4a3a2c', '6a543c'); silla_tirada(8.5, 1.75, 35)
    # el living, todo dado vuelta
    biblio(.62, 4.65, 0, .95, 1.85, '@libros', '4a3826'); libros_tirados(.5, 1.7, 5.1, 6.0, 7)
    mesa(3.75, 4.86, 1.35, .6, .74, '7a5c3e', sombra='4a3624'); caja(3.3, 0, 4.86, .36, .6, .5, '6a4e34', frente='8a6a48'); caja(3.3, .4, 5.17, .32, .14, .2, '8a6a48', tapa='3a2a1c'); caja(4.0, .74, 4.85, .3, .05, .22, 'd8d0b8', 14); tubo((4.28, .74, 4.75), (4.28, .85, 4.75), .04, .045, '3a4a6a', 7); silla(3.9, 5.5, 200, '3a3a40', '50505a')
    # el telescopio: mira por la ventana, para el lado del valle
    [tubo((.95 + math.cos(w) * .34, 0, 7.1 + math.sin(w) * .34), (.95, .98, 7.1), .022, .025, '3a3228', 5) for w in (.4, 2.5, 4.6)]; tubo((1.32, 1.0, 6.95), (.52, 1.38, 7.3), .055, .085, 'e4e4dc', 9, '20242c'); tubo((1.45, .94, 6.89), (1.32, 1.0, 6.95), .035, .04, '20242c', 7); tubo((.6, 1.34, 7.265), (.5, 1.39, 7.31), .1, .1, '2a4a7a', 9, '20242c'); choca(.95, 7.1, .55, .55, 1.2)
    with con(3.2, 7.75, 0): sillon(0, 0, 180, 1.75, '4a5648', '667462')
    for x, z, g in ((2.35, 6.95, 30), (4.35, 8.9, -20)): caja(x, .02, z, .6, .14, .58, '667462', g, incl=8)
    mesa(3.1, 6.55, .95, .55, .4, '6e5840'); tubo((3.3, .4, 6.5), (3.3, .5, 6.5), .045, .04, 'e8e0d0', 7, '5a3018'); papeles(2.3, 5.4, 5.8, 9.2, 16, 12)
    mesa(6.2, 6.35, 1.2, .8, .75, '7a5c3e', 0, '4a3624'); silla_tirada(6.0, 7.35, -20); silla(6.9, 5.72, 10, '4a3a2c', '6a543c'); silla_tirada(7.25, 6.6, 80); libros_tirados(5.0, 7.5, 7.7, 9.4, 9, 21); caja(6.4, .75, 6.3, .3, .22, .24, 'b48c5c', 20, tapa='c89e6c')
    caja(5.2, 0, 9.4, .5, .4, .42, 'a87c4c', 12, tapa='7a5632'); choca(5.2, 9.4, .55, .5, .4); planta(.45, 9.5, 0, 1.2, ('5a7a4a', '4a6a40', '7a8a52'))
    # la puerta forzada: el marco astillado y las astillas en el piso
    for i, (x, z, w, g) in enumerate(((8.7, 7.75, .3, 20), (8.55, 8.0, .18, 70), (9.35, 7.9, .24, -30), (8.35, 7.6, .14, 100), (9.3, 8.4, .12, 10))): caja(x, .003, z, w, .02, .035, 'c89a64', g)
    [caja(9 + s * .1, .95 + .14 * i, 7.79, .02, .1, .05 + .02 * i, 'd8ac74', 12 * i, incl=10) for s in (-1, 1) for i in range(3)]
    en('c_barreta'); tubo((8.62, .0, 7.3), (8.86, 1.0, 7.22), .022, .022, '38404c', 6); tubo((8.86, 1.0, 7.22), (8.8, 1.08, 7.2), .022, .018, '38404c', 6); tubo((8.62, .0, 7.3), (8.55, .03, 7.34), .022, .014, '9a3a2a', 6)
    en('c_pilasHn'); [tubo((3.24 + .07 * i, .555, 5.13), (3.24 + .07 * i, .555, 5.22), .024, .024, 'd8a83a', 6, '2a2a2a') for i in (0, 1)]

def pasillo():
    en_pared(16); _base[0] = 0.; caja(9.95, 0, 1.9, 1.16, 2.16, .05, '5e6669', frente='5e6669'); caja(9.95, .02, 1.91, 1.0, 2.05, .05, '101214', frente='@hueco'); _base[0] = 1.05; caja(10.66, 1.05, 1.9, .1, .18, .03, 'a8b0b0')
    _base[0] = 2.2
    with prende(.75): caja(11.3, 2.2, 1.93, .78, .22, .06, '0e6a3a', frente='@salida')
    en_pared(15); cuelga(8.86, 9.1, 1.6, 1.78, 9, '@6b', 'v'); _base[0] = .9; caja(9.1, .95, 6.6, .012, .5, .56, '94845f', 0); 
    with con(9.108, 6.6, 90): caja(0, .95, 0, .56, .5, .012, '94845f', frente='@manop', lados='f')
    en('fijo'); _base[0] = 0.
    # el carrito del súper, con la mercadería
    with con(9.5, 4.35, 8):
        [tubo((x, .05, z - .02), (x, .05, z + .02), .05, .05, '2a2a2c', 7) for x in (-.18, .18) for z in (-.3, .3)]; [caja(x, .08, 0, .025, .025, .8, '9aa4a8') for x in (-.2, .2)]
        [caja(x, .42, 0, .02, .4, .84, 'a8b2b6', lados='tfbdi') for x in (-.25, .25)]; [caja(0, .42, z, .5, .4, .02, 'a8b2b6') for z in (-.42, .42)]; caja(0, .42, 0, .48, .02, .82, '7c868a'); [caja(x, .08, -.3, .025, .4, .025, '9aa4a8') for x in (-.2, .2)]; caja(0, .92, .5, .5, .04, .04, 'c83a2e'); [caja(x, .8, .46, .025, .14, .025, '9aa4a8') for x in (-.23, .23)]
        [caja(a, .44, b, w, h, f, k, g) for a, b, w, h, f, k, g in ((-.1, -.25, .2, .46, .14, 'd8b04a', 5), (.1, -.22, .16, .5, .1, 'c84a3a', -10), (-.08, .02, .24, .36, .18, 'e4e0d0', 12), (.12, .06, .12, .42, .12, '4a7ab0', 0), (-.05, .28, .3, .34, .18, '7aa04a', -6))]; tubo((.12, .44, .25), (.12, .98, .25), .05, .04, '7ab0a0', 7, 'e8e8e8'); choca(0, 0, .55, .95, .9)
    for i, (x, z) in enumerate(((10.1, 4.9), (9.8, 5.4), (10.6, 4.3), (10.45, 5.6), (11.1, 5.1))): k = ('b8b8be', '487ab8', 'c43e34', 'dcb446', '6aa04a')[i]; g = i * 1.3; tubo((x, .045, z), (x + .11 * math.cos(g), .045, z + .11 * math.sin(g)), .04, .04, k, 7, 'd0d0d4')
    planta(11.65, 9.5, 0, 1.3, ('7a7a42', '6a6a38', '8a8a4e')); caja(9.3, 0, 9.3, .3, .45, .9, '5a3a24', tapa='7c1e30'); choca(9.3, 9.3, .3, .9, .45); tubo((11.62, 0, 7.5), (11.62, .24, 7.42), .035, .03, '365c3a', 7)
    for x, z, r in ((10.7, 8.8, .22), (10.3, 7.7, .13), (9.7, 6.6, .2), (9.5, 6.75, .12)): mancha(x, z, r, '3f7a3a', .03, 11)

def seis_a():
    en('fijo'); _base[0] = 0.
    # la mesa de los santos, la tele con el carpetín, el sillón, las fotos y la Singer
    caja(15.35, 0, 3.92, .8, .74, .4, '5a3820', frente='6e4828'); caja(15.35, .74, 3.92, .86, .015, .46, 'e8e4d4'); choca(15.35, 3.92, .8, .42, .76); [tubo((15.35 + a, .755, 4.03), (15.35 + a, .755 + h, 4.03), .025, .022, 'f0ead8', 7, '2a2420') for a, h in ((-.28, .16), (-.14, .1), (.16, .13), (.3, .18))]; bola((15.35, .82, 3.98), (.07, .08, .06), 'c86a7a', 3, 6)
    caja(16.42, 0, 3.92, 1.05, .84, .42, '5a3820', frente='6e4828'); caja(16.42, .84, 3.92, .7, .012, .34, 'e8e4d4'); choca(16.42, 3.92, 1.05, .44, .86); tubo((16.1, .85, 3.92), (16.1, 1.06, 3.92), .05, .07, '6a8ab0', 8); [bola((16.1 + a, 1.12 + b, 3.92), .05, k, 3, 5) for a, b, k in ((-.05, 0, 'c86a7a'), (.05, .03, 'd8b050'), (0, .07, 'c86a7a'))]
    caja(12.36, 0, 7.6, .46, .55, .95, '5a3820', frente='6e4828'); choca(12.36, 7.6, .46, .95, 1.0); tvtubo(12.42, .55, 7.6, 90); caja(12.36, .99, 7.6, .4, .012, .5, 'f0ece0'); caja(12.36, 1.0, 7.6, .1, .14, .08, 'e8d8c0'); 
    sillon(15.1, 7.65, -90, .95, '7a3a3a', '9a5450'); caja(15.32, .8, 7.65, .04, .26, .5, 'f0ece0'); sillon(14.35, 9.35, 180, 1.7, '7a3a3a', '9a5450'); caja(14.35, .5, 9.3, .4, .02, .4, 'e0c8a0', 20); mesa(13.85, 7.75, .55, .85, .42, '5a3820'); caja(13.85, .42, 7.75, .34, .01, .5, 'f0ece0'); tubo((13.8, .43, 7.6), (13.8, .52, 7.6), .04, .05, 'e8e0e8', 7, '7a4a2a')
    mesa(17.7, 7.3, 1.3, .95, .75, '6a4428'); caja(17.7, .75, 7.3, 1.0, .012, .7, 'f0ece0'); tubo((17.7, .76, 7.3), (17.7, .84, 7.3), .1, .17, 'c8d8d8', 9, 'd89a3a'); [silla(x, z, g, '5a3820', '8a5a38') for x, z, g in ((17.35, 6.6, 0), (18.05, 6.6, 0), (17.35, 8.02, 180), (18.6, 7.35, -90))]
    with con(20.55, 7.6, -90): # la Singer
        [caja(s * .36, 0, 0, .05, .7, .36, '1c1c20', lados='fdbi') for s in (-1, 1)]; caja(0, .12, .02, .4, .03, .26, '1c1c20'); caja(0, .7, 0, 1.0, .05, .46, '6a4428'); caja(-.05, .75, 0, .42, .05, .18, '16161a'); caja(.12, .8, 0, .1, .22, .12, '16161a'); caja(-.06, .96, 0, .36, .08, .1, '16161a'); caja(-.2, .8, 0, .05, .16, .07, '16161a'); tubo((.18, .92, 0), (.22, .92, 0), .1, .1, 'd8b050', 9); caja(-.36, .75, .05, .2, .02, .3, 'b86a8a', 10); choca(0, 0, 1.0, .46, .95)
    planta(20.55, 9.5, 0, 1.3); planta(12.4, 9.55, 0, 1.0, ('5a8a5a', '4a7a4a', 'c86a7a')); caja(18.9, 0, 9.6, 1.1, 1.75, .44, '4a2c1a'); caja(18.9, 1.75, 9.6, 1.16, .05, .5, '6a4428'); choca(18.9, 9.6, 1.1, .44, 1.75)
    # la cocina, impecable
    mesada(13.0, 14.45, .4); horno(12.42, .4); tubo((12.3, .9, .3), (12.3, 1.08, .3), .1, .09, 'b8c0c4', 9, '2a2a2c'); [tubo((13.25 + .15 * i, .91, .24), (13.25 + .15 * i, 1.12 - .03 * i, .24), .055, .055, 'c84a3a', 8, 'e8e0d0') for i in range(4)]
    with con(14.2, 1.5, -90): heladera(0, 0, 'e4dcc4')
    mesa(12.75, 2.2, .75, .7, .74, 'c8b89a'); silla(13.4, 2.25, -90, '7a5230', '9a6a40')
    # la pieza
    cama(15.45, 1.28, 0, 'f0ece0', 'b87a86', 'f4f0e4', '4a2c1a'); [caja(15.45 + (i % 2 - .5) * .5, .512, .1 + .42 * (i // 2) + 0, .3, .006, .3, ('e8d8b0', '8aa8a0')[(i // 2 + i) % 2], 45) for i in range(6)]
    caja(16.22, 0, .42, .46, .55, .4, '4a2c1a', frente='6a4428'); choca(16.22, .42, .46, .4, .55); velador(16.22, .55, .4, 'e0c0a0'); caja(18.28, 0, 1.4, .5, 1.95, 1.5, '4a2c1a', frente='5e3a22'); [caja(18.02, .1, 1.4 + s * .37, .02, 1.7, .68, '6a4428') for s in (-1, 1)]; choca(18.28, 1.4, .52, 1.5, 1.95)
    with con(16.9, 2.75, 200): caja(0, .38, 0, .5, .06, .48, '7a4e2c'); caja(0, .42, -.24, .5, .62, .05, '7a4e2c', incl=-8); [tubo((s * .24, .06, -.42), (s * .24, .02, .4), .025, .025, '4a2c1a', 5) for s in (-1, 1)]; [caja(s * .22, .04, b, .04, .36, .04, '4a2c1a') for s in (-1, 1) for b in (-.18, .18)]; caja(0, .44, .02, .42, .05, .4, '8a9a7a'); choca(0, 0, .5, .6, .6)
    # el baño, con el botiquín
    banera(19.75, .5, 0, 'e8dcd8', 'c8bcb4'); inodoro(20.7, 1.5, -90, 'e8dcd8'); lavatorio(20.7, 2.5, -90, 'e8dcd8'); caja(19.6, 0, 1.5, .7, .02, .45, 'c88a96', 0); tubo((18.95, 0, 2.95), (18.95, .5, 2.95), .16, .18, 'c8a878', 8, 'e0d4c0'); choca(18.95, 2.95, .34, .34, .5)
    en('c_baston'); tubo((14.62, 0, 4.0), (14.52, .84, 3.8), .018, .018, '5a3820', 6); tubo((14.52, .84, 3.8), (14.6, .92, 3.82), .02, .02, '5a3820', 6); tubo((14.6, .92, 3.82), (14.69, .87, 3.84), .02, .02, '5a3820', 6)
    en('baba'); [mancha(x, z, r, '3f8a3c', .024, 11) for x, z, r in ((20.2, 4.5, .3), (19.9, 4.9, .14), (19.3, 5.3, .1), (18.4, 5.6, .13))]
def colgado():
    en_pared(3); _base[0] = 1.; cuelga(.6, 3.2, 1.0, 2.14, 0, '@pizarra', 'v'); en_pared(10); cuelga(1.7, 3.0, 1.15, 2.12, 4.4, '@mapa'); cuelga(3.35, 4.15, 1.1, 1.7, 4.4, '@corcho')
    en_pared(1); cuelga(5.75, 6.3, 1.2, 1.8, 0, 'b8c8c8'); en_pared(2); _base[0] = 1.45; caja(8.45, 1.45, .2, .9, .6, .28, '4e7a72', frente='6a968c')
    en_pared(4) # la cortina, arrancada de un lado
    _base[0] = .1; [caja(.13, .1, 5.8 + (q - 1) * .11, .06, 2.15, .11, ('6a7486', '5a6476')[q % 2]) for q in range(3)]; _base[0] = 2.24; caja(.13, 2.24, 7.1, .04, .04, 2.9, '4a4a50')
    en_pared(27); cuelga(14.95, 15.75, 1.15, 1.8, 3.6, '@estampas'); cuelga(16.0, 16.4, 1.3, 1.78, 3.6, '@casamiento'); cuelga(16.5, 16.85, 1.5, 1.8, 3.6, '@nietos'); cuelga(16.5, 16.8, 1.08, 1.42, 3.6, '@marido')
    en_pared(28); cuelga(20.2, 20.7, 1.4, 1.75, 3.6, '@foto2')
    en_pared(30); cuelga(1.3, 2.2, 1.05, 1.8, 18.6, '@cruz', 'v', .16); en_pared(24); _base[0] = 1.5; caja(15.45, 1.5, .11, .05, .36, .03, '4a2c1a'); caja(15.45, 1.73, .11, .22, .05, .03, '4a2c1a')
    for m, a, b, z, y in ((24, 16.15, 17.85, .13, .4), (23, 12.7, 14.0, .13, .95)):
        en_pared(m); _base[0] = y; [caja(x + (q - 1) * .1, y, z, .1, 2.22 - y, .05, ('e0d4c0', 'ccbca4')[q % 2]) for x in (a, b) for q in range(3)]; _base[0] = 2.22; caja((a + b) / 2, 2.22, z, b - a + .4, .04, .04, '5a3820')
    en_pared(22); _base[0] = 0.; cuelga(6.08, 6.32, 1.6, 1.78, 12, '@6a', 'v')
def hace():
    empieza(CUARTOS_6, PISO_6, PARED_6, PAREDES_6); pisos(); alfombra_pasillo()
    alfo(2.4, 2.9, 1.5, 1.1, '4a5464', '8a94a0', '5a6474'); alfo(3.1, 6.75, 2.3, 1.7, '5a5a4a', '8a8668', '4a4a3e'); alfo(8.55, 8.25, .45, .75, '4a4a44', '3a3a36', '4a4a44'); alfo(14.1, 7.7, 2.3, 1.7, '7a3038', 'd8b878', '4a5a6a'); alfo(17.7, 7.3, 2.6, 2.1, '6a4a5a', 'd0b890', '8a5a50'); alfo(12.5, 5.45, .5, .75, '7a5a3a', '5a4228', '7a5a3a'); alfo(16.2, 1.7, .6, 1.1, 'c89aa0', 'e8dcc8', 'c89aa0')
    paredes(); seis_b(); pasillo(); seis_a(); colgado(); guarda('piso6')
