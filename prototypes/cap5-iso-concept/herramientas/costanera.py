# PROTOTYPE - NOT FOR PRODUCTION
"""La Costanera (Gobernador Ricardo Videla) mano al norte, de Brasil y Berutti a Bruno Morón y Adolfo Calle: 565 metros a escala, al lado del canal Cacique Guaymallén.
Los anchos (calzadas, canal, veredones, lateral), los puentes, las bocacalles y la plaza de La Paz salen del mapa (© colaboradores de OpenStreetMap, Microsoft y Google, por Overture Maps, ODbL).
El camino dobla apenas: acá va estirado derecho, x por el camino (al norte) y z para el costado (al este); el cero de z es el medio de la mano al norte y la x son los metros medidos en el mapa.
Los negocios de la lateral son inventados; los rubros (gomerías, baterías, polarizados, autos usados) son los que hay de verdad en esa vereda. Los faroles, los árboles y los altos son estimados.
Escribe modelos/costanera.glb, arte/agua.png, arte/*-costanera.png y datos/*-costanera.
    [MUESTRAS=16] python herramientas/costanera.py"""
import zlib
import ciudad as C
from ciudad import *
from piezas import _y

SUF = C.SUF = '-costanera'; X0, Z0, ANCHO, FONDO = C.X0, C.Z0, C.ANCHO, C.FONDO = 100., -48., 704., 80.; X1, Z1 = X0 + ANCHO, Z0 + FONDO
C.ALEM = [(X0 - 50, 0.), (X1 + 50, 0.)]; C.eje = LineString(C.ALEM); MARCO = C.MARCO = box(X0, Z0, X1, Z1); A = C.A
CRUCES = ((207, 'BRASIL', 'BERUTTI'), (448, 'BARRAQUERO', 'VARGAS'), (772, 'MORÓN', 'A. CALLE')); ESTE = (300, 370, 520, 649); PLAZA = (100, 160)
MANO, CANAL, SUR_, LATERAL = (-5.2, 5.2), (-29.1, -17.4), (-44.7, -34.9), (10.7, 16.9)
tira = lambda z, x0=X0 - 9, x1=X1 + 9: box(x0, z[0], x1, z[1])
calzada = unary_union([tira(MANO), tira(SUR_), tira(LATERAL)] + [box(s - 6.4, Z0 - 9, s + 6.4, Z1 + 9) for s, *_ in CRUCES] + [box(s - 3.7, 12, s + 3.7, Z1 + 9) for s in ESTE]).buffer(2.2).buffer(-2.2); C.calzada = calzada
C.CALLES = {}; C.ESQUINAS = ESQUINAS = [(s, 0) for s, *_ in CRUCES]
puentes = unary_union([box(s - 9.4, CANAL[0] - 1, s + 9.4, CANAL[1] + 1) for s, *_ in CRUCES]); canal = tira(CANAL, X0, X1).difference(puentes)

def texturas():
    from arte import tonos, ruido, rampa, hexa, guarda
    n = 256; a = tonos(ruido(n, (9, .7), (3, .7), (1, .25)), rampa('1c2c30 22363a 294246 32504f 41625c')); r = np.random.default_rng(8) # el agua turbia, con hilos de espuma a lo largo
    for _ in range(150): x, y, l = r.integers(n), r.integers(n), r.integers(4, 26); q = (x + np.arange(l)) % n; a[(y + np.round(np.sin(np.arange(l) * .2 + x)).astype(int)) % n, q] = hexa(('5e8078', '86a49a', '46645f')[r.integers(3)])
    guarda('agua', a); n = 208; a = tonos(ruido(n, (5, .7), (.8, .5)), rampa('4c4a48 5a5753 68645e 76726a')) # el canal, de piedra bola tomada con cemento
    P = r.uniform(0, n, (330, 2)); y, x = np.mgrid[:n, :n]; d = np.stack([np.hypot((x - p + n / 2) % n - n / 2, ((y - q + n / 2) % n - n / 2) * 1.25) for p, q in P]); o = np.argsort(d, 0)[:2]; d1, d2 = (np.take_along_axis(d, o[i:i + 1], 0)[0] for i in (0, 1)); t = r.uniform(.78, 1.22, 330)[o[0]]; a = a * t[..., None]; a[d2 - d1 < 1.7] *= .52; a[(d1 < 2.4)] *= 1.13; guarda('piedra', a)

# ---------- el canal ----------
def el_canal():
    Y0, Y1, TAL = VEREDA, -2.3, 2.1; en('fijo'); lim = [X0] + [v for s, *_ in CRUCES for v in (s - 9.4, s + 9.4)] + [X1]
    for a, b in zip(lim[::2], lim[1::2]):
        for x in np.arange(a, b, 16.):
            x2 = min(x + 16., b); z0, z1 = CANAL; en('fijo')
            cara([(x, Y1, z0 + TAL), (x2, Y1, z0 + TAL), (x2, Y0, z0), (x, Y0, z0)], 'piedra', u=(1, 0, 0)); cara([(x2, Y1, z1 - TAL), (x, Y1, z1 - TAL), (x, Y0, z1), (x2, Y0, z1)], 'piedra', u=(-1, 0, 0))
            for z in CANAL: caja((x + x2) / 2, Y0, z, x2 - x, .22, .5, 'cementoo')
            en('suelo'); cara([(x, Y1 + .55, z1 - TAL * .7), (x2, Y1 + .55, z1 - TAL * .7), (x2, Y1 + .55, z0 + TAL * .7), (x, Y1 + .55, z0 + TAL * .7)], 'suelo_agua', u=(1, 0, 0))
        en('fijo') # las compuertas y lo que arrastró el agua
        for x in np.arange(a + 20, b - 12, 62.): caja(x, Y1, z0 + 1.1, 2.2, 2.6, .3, 'cemento'); caja(x, Y1 + .4, z0 + 1.3, 1.3, 1.7, .14, 'oxido'); caja(x, Y1 + 2.6, z0 + 1.1, .12, 1., .12, 'fierro'); tubo((x, Y1 + 3.5, z0 + 1.1), (x, Y1 + 3.56, z0 + 1.1), .4, .4, 'rojo', 9)
    for s, *_ in CRUCES: # los puentes: el tablero, el borde y la baranda de caños
        for d in (-1, 1):
            x = s + d * 9.4; caja(x, Y1, sum(CANAL) / 2, .5, VEREDA - Y1, CANAL[1] - CANAL[0], 'cemento'); caja(x, VEREDA, sum(CANAL) / 2, .4, .3, CANAL[1] - CANAL[0] + 1, 'cementoo')
            for z in np.linspace(CANAL[0], CANAL[1], 7): caja(x, VEREDA + .3, z, .16, .85, .16, 'cemento')
            for y in (.62, 1.04): caja(x, VEREDA + y, sum(CANAL) / 2, .08, .08, CANAL[1] - CANAL[0], 'fierroc')
def guarda_rail(z, x0, x1, roto=.05):
    en('fijo')
    for x in np.arange(x0, x1 - .1, 4.):
        w = min(4., x1 - x); caja(x, VEREDA, z, .12, .74, .14, 'fierro')
        if R.random() > roto: caja(x + w / 2, VEREDA + .44, z + .1, w, .3, .06, 'fierroc'); caja(x + w / 2, VEREDA + .56, z + .14, w, .06, .04, 'telao')

# ---------- la lateral: de espaldas a la cámara, se ven los techos ----------
def totem(x, z, t, k1, k2, alto=4.6, w=3., tam=15, prende=True):
    """El cartel de un negocio, de costado a la calle, sobre un caño: así lo leen los que vienen, y la cámara."""
    with con(x, z, 90): en('fijo'); tubo((0, 0, 0), (0, alto, 0), .09, .09, 'fierroc', 6); en('techos'); cartel(t, 0, alto - 1., w, 1., k1, k2, tam, prende)
    if prende: luz(x + .8, alto - .6, z, k2, .9, 5.5, 'titila', .7)
def venta(x0, x1):
    """Una playa de autos usados: abierta, con banderines."""
    en('fijo'); w = x1 - x0; caja((x0 + x1) / 2, 0, 30.6, w, 2.6, .3, 'rev_crema')
    for x in np.arange(x0 + 2., x1 - 1, 3.1): auto(elige(['corola', 'clasico', 'etio', 'doce', 'fitito', 'toro']), x, 23.6 + azar(-.3, .3), 90 + azar(-4, 4), VEREDA)
    for z in (19.6, 27.4):
        for x in np.arange(x0, x1 + .1, w / 3): tubo((x, 0, z), (x, 4., z), .05, .05, 'fierroc', 5)
        en('techos'); [caja(x0 + (i + .5) * w / 30, 3.72 - .5 * math.sin((i % 10 + .5) / 10 * math.pi), z, .02 + w / 30, .02, .02, 'negro') or caja(x0 + (i + .5) * w / 30, 3.44 - .5 * math.sin((i % 10 + .5) / 10 * math.pi), z, .22, .28, .02, ('rojo', 'amarillo', 'celeste', 'blanco')[i % 4]) for i in range(30)]; en('fijo')
def la_lateral():
    hasta = [PLAZA[1] + 1.] + [v for s, w in sorted([(s, 7.6) for s, *_ in CRUCES] + [(s, 4.9) for s in ESTE]) for v in (s - w, s + w)] + [X1]; huecos = {4: (376, 397), 5: (456, 476)}
    for a, b in zip(hasta[::2], hasta[1::2]):
        for h0, h1 in huecos.values():
            if a - 2 < h0 < b: h0 - a > 5 and sur(a, h0, 19.2); venta(h0 + .6, h1 - .6); a = h1
        sur(a, b, 19.2)
    en('fijo')
    for x, t, k1, k2 in ((183, 'POLARIZADOS', '1c1a24', 'e05a70'), (243, 'GOMERÍA', 'd0a040', '1c1a1e'), (274, 'BATERÍAS', 'a03428', 'f8e060'), (318, 'REPUESTOS', '24406a', 'f0e8d0'), (381, 'USADOS', 'e0d8c4', 'a03428'), (412, 'LUBRICENTRO', '3c6e50', 'f0e8c0'), (458, 'AUTOS', 'e0d8c4', '24406a'), (500, 'CRISTALES', '7ca0b4', '1c2434'), (566, 'ALARMAS', '1c1a1e', 'ff8a30'), (612, 'GOMERÍA', 'a03428', 'f0e8d0'), (690, 'FARMACIA', 'e8ece4', '1e8a58'), (722, 'FRENOS', '2c2624', 'f8d860')): totem(x, 18.1, t, k1, k2, 4.4 + (x % 3) * .3, .3 + len(t) * .32, 14, x % 4 != 0)
def plaza_paz():
    """La plaza de La Paz: 60 metros entre la mano al norte y la lateral vieja."""
    en('fijo'); x0, x1 = PLAZA; P = lambda x, z: (x, z)
    for x, z in ((112, 20), (121, 27), (131, 19), (140, 26), (149, 20.4), (155, 27)): arbol(x, z, azar(2., 2.5))
    for x, z, g in ((117, 23, 0), (128, 24, 90), (136, 22, 0), (146, 24, 180)): banco(x, z, g)
    for x in (122., 145.): farolito(x, 21.6, True)
    tubo((134., 0, 24), (134., .4, 24), 2.2, 2.2, 'marmolo', 14, 'marmolt'); tubo((134., .4, 24), (134., 2.2, 24), .5, .4, 'cemento', 8); bola((134., 2.6, 24), .5, 'marmol', 6, 9); redondo(134, 24, 2.3, 1.)

# ---------- el suelo ----------
def suelos():
    cordon = calzada.buffer(.32).difference(calzada).difference(canal); tierra_ = MARCO.difference(calzada.buffer(.32)).difference(canal); sendas = unary_union([box(s - 13, -17.4, s + 13, 10.7) for s, *_ in CRUCES] + [box(s - 13, CANAL[0] - 5, s + 13, CANAL[0]) for s, *_ in CRUCES])
    pasto_ = unary_union([tira((-16.4, -5.6), X0, X1), tira((-34.4, -29.6), X0, X1), tira((5.6, 8.6), X0, X1), box(PLAZA[0], 18.4, PLAZA[1], Z1)]).difference(sendas).intersection(tierra_)
    pasto_ = pasto_.difference(unary_union([LineString([(100, 24), (128, 21.4), (160, 25)]).buffer(1.2), Point(134, 24).buffer(3.6)] + [LineString([(x, -5), (x + 3, -17)]).buffer(1.) for x in (260, 345, 560, 700)]))
    return C.tiende([('suelo_asfalto', calzada.intersection(MARCO), 0.), ('suelo_losa', cordon.intersection(MARCO), VEREDA + .02), ('suelo_pasto', pasto_, VEREDA + .03), ('suelo_vereda', tierra_.difference(pasto_), VEREDA)], box(-900, -900, -890, -890), pasto_, False)
def baja_el_canal(): C.PISO[int((CANAL[0] - Z0) * PM):int((CANAL[1] - Z0) * PM)][:, :] = np.where(np.array([[canal.contains(Point(X0 + (i + .5) / PM, -23)) for i in range(int(ANCHO * PM))]]), 0, C.PISO[int((CANAL[0] - Z0) * PM):int((CANAL[1] - Z0) * PM)]); open(f'{RAIZ}/datos/piso{SUF}.bin', 'wb').write(zlib.compress(C.PISO.tobytes(), 9))
def rayas():
    en('suelo'); L = lambda x, z, w, f: caja(x, .012, z, w, .004, f, 'linea', lados='t'); lejos = lambda x, r: all(abs(x - s) > r for s, *_ in CRUCES)
    for x in np.arange(X0 + 2, X1, 5.2):
        if lejos(x, 13):
            for z in (-1.75, 1.75, -39.8, 13.8): R.random() > .1 and L(x, z, 2.6, .14)
            [R.random() > .07 and L(x, z, 5.2, .12) for z in (-4.86, 4.86)]
    for s, *_ in CRUCES:
        for d in (-1, 1): [R.random() > .1 and L(s + d * 9.2, -4.5 + i * 1.0, 3., .5) for i in range(10)]; L(s - 11.6, 0, .4, 9.8)
    for x, z in ((186., -1.75), (420., 1.75), (590., -1.75), (748., 1.75)): # las flechas
        for zz in (z - 1.75, z + 1.75): L(x, zz, 2.4, .2); cara([(x + 1.2, .016, zz + .55), (x + 2.6, .016, zz), (x + 1.2, .016, zz - .55)], 'linea')

# ---------- lo que hay ----------
def semaforo(x, z, g, anda=False):
    with con(x, z, g): en('fijo'); tubo((0, 0, 0), (0, 5.4, 0), .1, .08, 'amarillo', 6); redondo(0, 0, .14); en('techos'); tubo((0, 5.3, 0), (0, 5.6, 3.6), .06, .05, 'amarillo', 5); caja(0, 4.7, 3.4, .34, 1., .34, 'negro'); [caja(-.19, 4.78 + i * .3, 3.4, .04, .2, .2, k if anda and i == 1 else 'oscuro') for i, k in enumerate(('luzv', 'luzc', 'luzr'))]; caja(0, 2.4, 0, .3, .8, .3, 'negro'); anda and luz(0, 5., 3.4, 'ffb040', .9, 6., 'titila', .9)
def cosas():
    for i, x in enumerate(np.arange(114, X1 - 4, 29.)): x = float(x + (9 if min(abs(x - s) for s, *_ in CRUCES) < 7 else 0)); farol(x, 6.7, i % 5 != 3, 'titila' if i in (4, 13) else 'fija')
    for i, x in enumerate(np.arange(128, X1 - 4, 58.)): farol(float(x), -34. - .0 if False else -9.4, i % 3 != 1, 'fija')
    en('fijo'); az = lambda x, r=11: min(abs(x - s) for s, *_ in CRUCES) > r
    for x in np.arange(106, X1, 9.4):
        az(x) and arbol(x + azar(-1.4, 1.4), azar(-9.6, -8.4), azar(1.8, 2.5)); az(x + 4) and R.random() < .8 and arbol(x + 4.6 + azar(-1, 1), azar(-14.8, -13.6), azar(2., 2.7)); az(x, 14) and R.random() < .7 and arbol(x + 2, -32., azar(1.8, 2.4))
    for x in np.arange(168, X1, 14.): az(x) and min(abs(x - s) for s in ESTE) > 6 and arbol(x, 17.9, azar(1.4, 1.8))
    for a, b in zip([X0] + [s + 9.4 for s, *_ in CRUCES], [s - 9.4 for s, *_ in CRUCES] + [X1]): guarda_rail(-16.7, a, b); guarda_rail(-29.8, a, b)
    for i, (s, n1, n2) in enumerate(CRUCES):
        semaforo(s - 8.6, -6.2, 0, i == 1); semaforo(s + 8.6, 6.4, 180, i == 1); semaforo(s + 8.2, -33.4, 180)
        with con(s + 11.2, -5.9): tubo((0, 0, 0), (0, 2.9, 0), .05, .05, 'fierroc', 5); cartel(n1, 0, 2.45, .5 + len(n1) * .2, .46, '24406a', 'f0ece0', 11, z=.06); luz(0, 2.6, 1., 'c8d8ff', .5, 3.5, 'fija', .3)
    for x, t, chico in ((156., 'CANAL CACIQUE GUAYMALLÉN', None), (392., 'COSTANERA', 'GOB. RICARDO VIDELA'), (632., 'CENTRO  2 KM', 'TERMINAL · ACCESO ESTE')): # los verdes, en el veredón, de frente a la cámara
        with con(x, -6.4): [tubo((s * 1.9, 0, -.1), (s * 1.9, 3.5, -.1), .07, .07, 'fierroc', 5) for s in (-1, 1)]; cartel(t, 0, 2., 5.6, 1.25, '2e6a50', 'f0f0e4', 14 if len(t) > 14 else 20, marco='f0f0e4', chico=chico); luz(0, 2.7, 1.8, 'e8f0e0', 1., 5.5, 'fija', .3)
    for x, z, q, g in ((131, -40, 'corola', 176), (165, -37.4, 'furgon', 200), (246, -41.6, 'doce', 184), (262, -38, 'clasico', 150), (330, -42, 'toro', 178), (408, -37.6, 'fitito', 190), (486, -41, 'corola', 170), (552, -38, 'etio', 214), (610, -42, 'clasico', 182), (668, -37, 'doce', 176), (736, -41, 'furgon', 188), (172, 12.4, 'fitito', 2), (229, 15.4, 'toro', 182), (262, 12.2, 'clasico', -3), (334, 15.4, 'doce', 178), (345, 12.2, 'etio', 4), (428, 15.2, 'corola', 184), (489, 12.3, 'furgon', 0), (548, 15.4, 'clasico', 181), (584, 12.2, 'toro', -2), (627, 15.3, 'etio', 179), (676, 12.2, 'corola', 3), (712, 15.4, 'fitito', 180), (748, 12.4, 'doce', 0), (207, 21, 'corola', 78), (448, -23, 'clasico', 96), (452, 22, 'etio', 100), (771, -21, 'toro', 84), (300, 24, 'doce', 92), (522, 25, 'fitito', 86)): auto(q, x, z, g)
    for x, z in ((141, -11), (222, 9.2), (287, -12.4), (356, 9.), (438, -8.), (474, -12), (571, 9.2), (644, -11.6), (704, 9.), (760, -8.2)): tacho_fuego(x, z)
    with alza():
        for x, z, n in ((178, 17.9, 5), (256, 18, 6), (339, 9.6, 4), (402, 18, 5), (497, 9.4, 5), (603, 18, 6), (732, 9.6, 4)): bolsas(x, z, n)
        contenedor(281., 18.2, 2); contenedor(556., 18.2, -3); banco(236., -10.6, 0); banco(330., -11, 0); banco(476., -10.4, 0); banco(616., -10.8, 0); banco(690., -11, 0)
        for x in (270., 535.): # la parada del micro
            with con(x, 7.4, 180): [caja(s * 1.7, 0, -.6, .1, 2.4, .1, 'fierroc') for s in (-1, 1)]; caja(0, 2.4, -.1, 3.9, .12, 1.7, 'azul'); caja(0, .5, -.6, 3.2, 1.7, .05, 'vidrio'); caja(0, .45, -.3, 2.8, .08, .45, 'madera')
    for _ in range(420): x, z = azar(X0, X1), azar(-15, 18); caja(x, C.piso(x, z) + .012, z, azar(.14, .3), .01, azar(.12, .24), elige(['blanco', 'tela', 'crema', 'telao', 'amarillo']), giro=azar(0, 90), lados='t')
    for x, z, r in ((190, 1, 1.), (244, -2.6, .8), (312, 2.4, 1.1), (377, -1, .7), (461, 1.6, 1.2), (508, -3, .9), (590, 2., 1.), (655, -1.4, .8), (716, 1., 1.1)): mancha(x, z, r)

if __name__ == '__main__':
    bpy.ops.wm.read_factory_settings(use_empty=True); texturas()
    with alza(): la_lateral(); plaza_paz()
    mascara, _, _ = suelos(); baja_el_canal(); el_canal()
    cosas(); rayas(); termina('costanera', mascara, {'tramo': [X0, X1]})
