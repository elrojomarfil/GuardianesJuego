"""La plaza San Martín, en oblicuo a la basílica: de España a 9 de Julio y de Gutiérrez a Necochea. El contorno, los canteros, los senderos y el lugar del monumento son los del mapa
(© colaboradores de OpenStreetMap, por Overture Maps, ODbL), en los metros de avenida.py. De fotos: el piso de listones, el cordón de piedra, las palmeras, los postes de luz, el monumento, y la franja de adoquines con los bancos de hormigón y los taburetes.
Estimados: dónde está cada árbol y cuántos bancos hay. Los frentes de Necochea tienen el ancho de verdad de cada edificio, pero el dibujo es inventado."""
import ciudad as C
from ciudad import *
from cuadra import aparte, descarta
from shapely.ops import nearest_points
from monumento import monumento, RADIO
CX, CZ = 57.6, -60.3 # el monumento
PLAZA = Polygon([(7.2, -109.8), (6.4, -6.4), (109.1, -5.4), (110.3, -108.7)])
CANTEROS = [Polygon(p).buffer(0) for p in (
    [(60.1, -36.5), (67.5, -9.3), (96.6, -9.), (69., -39.3), (65.9, -37.6)], [(76.4, -45.6), (105.8, -18.), (106.4, -52.2), (80.8, -54.5), (77.9, -47.3)], [(53.6, -36.9), (50.5, -37.4), (43.6, -41.), (42.6, -42.), (15.4, -10.), (61., -9.4)],
    [(9.2, -19.2), (34., -44.3), (33.5, -46.8), (9.5, -52.9)], [(10., -99.6), (9.7, -69.7), (33.2, -73.8), (34., -76.3)], [(17.1, -107.5), (29.3, -95.8), (32.4, -98.6), (34., -100.9), (35.6, -103.6), (36.5, -106.9)],
    [(40., -106.8), (39.2, -103.2), (37.9, -99.4), (35., -95.4), (32.3, -92.9), (46.1, -79.7), (50.1, -81.7), (53.8, -82.6), (57.9, -83.1), (62.2, -82.6), (68.5, -80.4), (71.6, -78.3), (98.9, -105.9)], [(77.3, -72.3), (79.2, -69.6), (81., -63.1), (106.5, -61.7), (107.1, -99.7)])]
REDONDO = Point(CX, CZ).buffer(RADIO - .5)
# como en las fotos: del lado de los senderos y de la explanada cada cantero tiene una franja de adoquines, y ahí van los bancos; el pasto empieza más adentro
FRANJA = 2.3; ADENTRO = [] # (cantero, a, b): los bordes que dan a los senderos
for _p in CANTEROS:
    _L = list(_p.exterior.coords); ADENTRO += [(_p, a, b) for a, b in zip(_L[:-1], _L[1:]) if PLAZA.exterior.distance(Point((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)) > 6.5]
BORDES = unary_union([LineString([a, b]) for _, a, b in ADENTRO]).buffer(FRANJA)
VERDE = [p.difference(BORDES).buffer(-.7).buffer(.7) for p in CANTEROS]; PASTO = unary_union(VERDE + [REDONDO]); ADOQUIN = unary_union(CANTEROS).difference(PASTO)
C.ALTO.append((REDONDO, .62))
# por dónde se cruza la acequia: las esquinas, los senderos y las paradas
PUENTES = [box(104, -22, 132, 13), box(104, -135, 132, -100), box(3, -70, 9, -53.5), box(104, -62, 112, -52)] + [box(x - 2, z - 3, x + 2, z + 3) for x in (36, 64, 92) for z in (-5.6, 5.6, -115.2, -127.8)] + [box(x - 3, z - 1.6, x + 3, z + 1.6) for x in (111, 125) for z in (-40, -80)]

def poste(x, z, prendido=True, tipo='fija'):
    """El poste cuadrado, negro, con la luz en la punta."""
    en('fijo'); caja(x, 0, z, .2, 3.7, .2, 'negro'); caja(x, 3.7, z, .22, .36, .22, 'luzf' if prendido else 'telao'); caja(x, 4.06, z, .24, .06, .24, 'negro'); redondo(x, z, .16); prendido and luz(x, 3.7, z, 'dce8ff', 1.9, 9.5, tipo, 1.)
def reflector(x, z, g):
    with con(x, z, g): en('fijo'); tubo((0, 0, 0), (0, 6.4, 0), .08, .06, 'fierroc', 6); redondo(0, 0, .13); en('techos'); caja(0, 6.4, .2, .5, .34, .2, 'fierroc', frente='luzf', incl=-25); luz(0, 6.1, .9, 'e8ecff', 2.3, 13., 'fija', 1.1)
def alta(x, z, alto, cual=1):
    """Una palmera de las altas, con la pollera de hojas secas abajo de la copa."""
    palmera(x, z, alto, cual); en('techos'); r = .34 if cual else .52; tubo((x, alto - (1. if cual else 2.4), z), (x, alto - .1, z), r * .7, r * 1.25, 'pajao', 8); en('fijo')
def mata(x, z, r):
    """Un arbusto: hojas de las mismas que los árboles, al ras del suelo."""
    X, Z = W(x, z); ARBOLES.append([round(X, 2), -2.55, round(Z, 2), round(r + .35, 2), 0]); redondo(x, z, r * .7, .8)

PALMAS = ((41., -36.6, 9.2, 1), (73.4, -34.2, 8.8, 1), (31.4, -80.4, 9.4, 1), (77., -84.6, 9., 1), (84., -48.6, 7.4, 1), (27.6, -43.2, 8.6, 0), (56.4, -88.6, 10.4, 0), (90.4, -66.4, 9.6, 0), (62.6, -29.8, 8.4, 0), (20., -88., 8., 0), (46., -92.4, 8.6, 1), (98., -26., 7.6, 1))
ARBOLEDA = ((24., -14.8, 2.6), (36., -20., 2.5), (48., -15., 2.8), (52., -27.4, 2.3), (14., -30., 2.6), (18., -45., 2.4), (76., -14.6, 2.7), (88., -18.6, 2.4), (68.6, -20.6, 2.5), (99., -36., 2.7), (90., -40.6, 2.5), (102., -48., 2.2), (14.6, -76., 2.7), (15., -92., 2.4), (26.4, -76.6, 2.3), (24.6, -103.8, 2.4), (52., -100., 2.8), (66., -96., 2.7), (80., -100.6, 2.6), (42., -88.4, 2.4), (62., -88.6, 2.3), (101., -90., 2.7), (92., -78., 2.6), (101., -70., 2.4))
POSTES = ((44.6, -46.2), (71.6, -45.6), (73.6, -73.), (42.4, -74.8), (34.6, -61.), (22.4, -26.2), (24.6, -83.2), (92., -90.6), (92.8, -29.6), (64.2, -21.6), (20., -66.6), (94., -57.6), (56.4, -38.6))
def al_pasto(l):
    """Ni palmeras ni árboles en medio de un sendero: los que quedan afuera pasan al pasto de al lado."""
    v = unary_union([q.buffer(-.9) for q in VERDE]); r = []
    for x, z, *o in l: q = Point(x, z); q = q if v.contains(q) else nearest_points(v, q)[0]; r.append((round(q.x, 2), round(q.y, 2), *o))
    return r
PALMAS, ARBOLEDA = al_pasto(PALMAS), al_pasto(ARBOLEDA)
def asiento(x, z, g):
    """El banco largo de hormigón, de una pieza y sin respaldo."""
    with con(x, z, g): caja(0, .34, 0, 2.3, .13, .56, 'marmolo'); [caja(s * .72, 0, 0, .42, .34, .46, 'marmolo') for s in (-1, 1)]; choca(0, 0, 2.3, .6, alto=.5)
def taburete(x, z): tubo((x, 0, z), (x, .24, z), .25, .15, 'marmolo', 8); tubo((x, .24, z), (x, .48, z), .15, .26, 'marmolo', 8); redondo(x, z, .26, .5)
def asientos(estorba):
    """Los bancos, en la franja de adoquines: a lo largo del sendero, uno cada tanto, y los taburetes en las puntas que dan al monumento (menos en la del fogón: por ahí se pasa)."""
    libre = lambda x, z, r: all(math.hypot(x - a, z - b) > r for a, b in estorba); PUNTAS = []
    for x, z in ((34., -46.), (34., -75.4), (77.2, -46.2), (77.8, -71.), (65.9, -37.6), (44.6, -80.6)):
        p = min(CANTEROS, key=lambda q: q.distance(Point(x, z))); d = p.buffer(-1.15).exterior; q = d.interpolate(d.project(Point(x, z))); PUNTAS.append((q.x, q.y))
        for i in range(4): a = i * 1.571 + x; X, Z = q.x + math.cos(a) * .72, q.y + math.sin(a) * .72; p.contains(Point(X, Z)) and taburete(X, Z)
    n = 0
    for p, a, b in ADENTRO:
        l = math.dist(a, b); k = int(l // 9)
        if not k: continue
        ux, uz = (b[0] - a[0]) / l, (b[1] - a[1]) / l; s = 1 if p.contains(Point((a[0] + b[0]) / 2 - uz * .5, (a[1] + b[1]) / 2 + ux * .5)) else -1
        for i in range(k):
            for corre in (0, 1.8, -1.8, 3.4, -3.4): # si hay un árbol, se corre
                t = (i + .5) * l / k + corre; x, z = a[0] + ux * t - s * uz * 1.45, a[1] + uz * t + s * ux * 1.45
                if 1.6 < t < l - 1.6 and p.contains(Point(x, z)) and libre(x, z, 1.75) and all(math.dist((x, z), q) > 3.2 for q in PUNTAS): asiento(x, z, math.degrees(math.atan2(-uz, ux))); n += 1; break
    print('bancos', n)
def al_borde(x, z):
    """Los postes de luz van en fila, justo en el borde de la franja."""
    p = min(CANTEROS, key=lambda q: q.exterior.distance(Point(x, z))); d = p.buffer(-.3).exterior; q = d.interpolate(d.project(Point(x, z))); return q.x, q.y

def plaza():
    with alza():
        monumento(CX, CZ); LUGAR['monumento'] = [CX, CZ]; LUGAR['placas'] = [CX + .4, CZ + RADIO + .9]; LUGAR['fogon'] = [47.6, -45.4]
        en('fijo')
        for p, alto, ancho, k in [(p, .035, .2, 'negro') for p in CANTEROS] + [(p, .15, .16, 'marmolo') for p in VERDE]: # el borde de la franja, al ras y oscuro, y el cordón del pasto
            L = list(p.exterior.coords)
            for (a, b), (c, d) in zip(L[:-1], L[1:]): l = math.hypot(c - a, d - b); g = math.degrees(math.atan2(b - d, c - a)); caja((a + c) / 2, 0, (b + d) / 2, l + ancho * .9, alto, ancho, k, giro=g)
        # las palmeras altas alrededor del monumento, las de abanico y los árboles
        for x, z, a, q in PALMAS: alta(x, z, a, q)
        for x, z, r in ARBOLEDA: arbol(x, z, r)
        for x, z in ((30., -13.6), (42., -11.4), (22., -48.4), (84., -12.6), (71.4, -31.), (103., -24.), (12., -84.), (30.6, -98.8), (58., -104.), (72., -104.4), (104.6, -80.), (86., -64.6), (49., -84.4), (66., -83.6)): PASTO.contains(Point(x, z)) and mata(x, z, azar(.5, .9))
        asientos([(x, z) for x, z, *_ in PALMAS + ARBOLEDA] + [al_borde(*q) for q in POSTES] + [(38.4, -50.4), (77.6, -52.), (12.6, -12.4), (103.6, -11.4), (35., -84.4), (12.4, -10.8), (66.6, -77.4), (13., -60.8)])
        for i, (x, z) in enumerate(POSTES): poste(*al_borde(x, z), i not in (5, 9, 11), 'titila' if i in (3, 7) else 'fija')
        reflector(38.4, -50.4, 120); reflector(77.6, -52., 215)
        for x, z, n in ((12.6, -12.4, 5), (40.4, -56.4, 4), (103.6, -11.4, 5), (35., -84.4, 4)): bolsas(x, z, n)
        with con(12.4, -10.8, 40): caja(-1.8, 0, 0, .1, 1.8, .1, 'fierro'); caja(1.8, 0, 0, .1, 1.8, .1, 'fierro'); cartel('PLAZA SAN MARTÍN', 0, 1.15, 4.4, .55, '24503c', 'f0ecd8', 11, z=.08); choca(0, 0, 4.2, .3, alto=1.)
        # los que pasan la noche: frazadas, cajas y lo que trajeron
        for x, z, g, k in ((44.4, -43.6, 30, 'frazada'), (50.8, -43.4, -20, 'azul'), (45., -49.4, 80, 'cama')): caja(x, 0, z, 1.9, .07, .8, k, giro=g); caja(x, .07, z, .5, .1, .5, 'tela', giro=g)
        for x, z, k in ((43.2, -46.8, 'cuero'), (50.6, -47.6, 'marron'), (52., -45.2, 'azul')): caja(x, 0, z, .7, .5, .36, k, giro=azar(0, 90)); redondo(x, z, .36, .6)
    for x, z in ((47.6, -45.4), (66.6, -77.4), (13., -60.8)): tacho_fuego(x, z)
    calles()
def calles():
    """9 de Julio, que cierra el mapa por el este, y lo que quedó en las tres calles."""
    en('fijo')
    for x in (24, 36.5, 49, 61.5, 74, 86.5, 99): arbol(x, -8.2 + 1.2, azar(1.9, 2.3)); arbol(x + 3, C.CALLES['necochea'][0][0][1] + 6.9, azar(1.7, 2.1))
    for z in (-22, -36, -50, -66, -80, -94): arbol(110.9, z, azar(1.8, 2.2))
    for i, (x, z, g) in enumerate(((30, -6.6, 0), (58, -6.6, 0), (86, -6.6, 0), (30, -115.2, 180), (58, -115.2, 180), (86, -115.2, 180), (111.4, -30, 90), (111.4, -58, 90), (111.4, -86, 90))):
        with con(x, z, g): en('fijo'); tubo((0, 0, 0), (0, 6.6, 0), .11, .07, 'fierroc', 7); redondo(0, 0, .16); en('techos'); tubo((0, 6.5, 0), (0, 7.1, 1.7), .05, .05, 'fierroc', 5); caja(0, 7., 2.1, .34, .16, .8, 'fierroc'); caja(0, 6.96, 2.1, .26, .05, .7, 'luzc' if i not in (1, 5) else 'noche', lados='fdip'); i not in (1, 5) and luz(0, 6.7, 2.1, 'ffb466', 2.8, 12.5, 'titila' if i == 4 else 'fija', 1.2)
    N = C.CALLES['necochea'][0][0][1]
    for q in ((34, 2.6, 'corola', 182), (47, -2.8, 'toro', 2), (63, 2.4, 'fitito', 176), (78, .4, 'etio', 28), (95, -2.6, 'clasico', 0), (32, N + 3.2, 'etio', 180), (50, N - 3., 'doce', 4), (68, N + .6, 'furgon', 154), (88, N + 3.2, 'corola', 180), (115.4, -20, 'doce', 90), (115.6, -47, 'corola', 92), (117.4, -72, 'toro', 62), (115.4, -98, 'fitito', 268)): auto(q[2], q[0], q[1], q[3])
    # la valla: 9 de Julio queda del otro lado
    z = 10.
    while z > -131: abs(z + 20) > 2.6 and abs(z + 47) > 2.6 and abs(z + 72) > 3 and abs(z + 98) > 2.2 and valla(113.2 + azar(-.25, .25), z, 90 + azar(-9, 9)); z -= 2.35
    choca(113.4, -60, .5, 150, alto=1.2); [chapa_(*q) for q in ((108.6, -7.4, 'GUTIÉRREZ', 0), (109.6, -9., '9 DE JULIO', 90), (108.4, -113., 'NECOCHEA', 0), (9., -113.4, 'NECOCHEA', 0))]
def chapa_(x, z, t, g):
    with con(x, z, g): en('fijo'); tubo((0, 0, 0), (0, 2.9, 0), .05, .05, 'fierroc', 5); cartel(t, 0, 2.6, 2.3, .42, '2450a0', 'f0f0f0', 11, z=.06)

# ---------- lo que la rodea ----------
def arco(x, y, w, a, z=.06, k='noche', marco='marmolo'):
    """Una ventana alta con medio punto: y, el alféizar; a, hasta donde empieza la curva."""
    r, n = w / 2, 10; Q = [(x + math.cos(math.pi * i / n) * r, y + a + math.sin(math.pi * i / n) * r) for i in range(n + 1)]; cara([(x - r, y, z), (x + r, y, z), *[(u, v, z) for u, v in Q]], k)
    for i in range(n): (u, v), (p, q) = Q[i], Q[i + 1]; g = lambda u, v: (x + (u - x) * 1.24, y + a + (v - y - a) * 1.24); cara([(u, v, z + .1), (p, q, z + .1), (*g(p, q), z + .1), (*g(u, v), z + .1)][::-1], marco); cara([(*g(u, v), z + .1), (*g(u, v), 0), (*g(p, q), 0), (*g(p, q), z + .1)], marco)
    [caja(x + s * r * 1.12, y, z, r * .24, a, .2, marco) for s in (-1, 1)]; caja(x, y + a - .04, z + .03, w, .1, .08, 'fierroc', lados='ft'); [caja(x + s * w / 6, y, z + .03, .07, a, .07, 'fierroc', lados='fd') for s in (-1, 1)]
def banco_n(w):
    """El banco antiguo de Necochea y 9 de Julio, de la foto: ventanales de medio punto entre columnas, sobre un zócalo de piedra, y una cornisa gruesa."""
    cuerpo(w, 15.5, 'rev_crema', 22, zocalo='marmolo', borde='marmolo'); caja(w / 2, 0, .2, w, 1.5, .5, 'trave'); caja(w / 2, 11.6, .35, w, .7, .9, 'marmolo'); caja(w / 2, 12.3, .5, w, .22, 1.2, 'marmolt', tapa='cemento'); [caja(.3 + i * .62, 12.02, .86, .26, .28, .22, 'marmolt', lados='fd') for i in range(int((w - .4) / .62))]; n = 9
    for i in range(n + 1): x = .9 + i * (w - 1.8) / n; tubo((x, 1.5, .35), (x, 11.6, .35), .52, .44, 'marmolt', 10); caja(x, 1.5, .35, 1.3, .3, .9, 'marmolo'); caja(x, 11.2, .35, 1.3, .4, .9, 'marmolo')
    for i in range(n):
        x = .9 + (i + .5) * (w - 1.8) / n
        if i == n // 2: puerta(x, 2., 3.4, 'marron'); arco(x, 5.2, 2.1, 3.9)
        else: arco(x, 2.3, 2.1, 6.4)
        caja(x, 10.2, .1, .5, .8, .3, 'marmolt') # la clave del arco
        ventana(x, 12.9, 1.3, 1.5, False, 'marmolo')
    cartel('BANCO', w / 2, 11.66, 5., .6, '6c5c40', 'f4e8c8', 15, z=.86); luz(w / 2, 3.2, 1.8, 'ffd090', 1.7, 9., 'fija', .7)
def seguros(w): cuerpo(w, 15.8, 'rev_gris', 18, zocalo='granegro'); pisos(w, 4.4, 3, 5, vw=2.4, va=1.9, prendidas=.1); [caja(i * w / 5, 0, .1, .4, 15.6, .4, 'marmolo') for i in range(1, 5)]; vidriera(5., 7., 2.6); puerta(10.4, 1.8, 2.8, 'fierro'); persiana(15.4, 6., 2.9); cartel('SEGUROS', w / 2, 3.4, 8., .8, '24406a', 'f0f0e8', 17)
def cafe_p(w): cuerpo(w, 14.8, 'rev_ocre', 16); pisos(w, 4.4, 3, 4, balcones=True, prendidas=.25); vidriera(4.4, 6.4, 2.5, .4); vidriera(12.4, 5., 2.5, .4); puerta(8.8, 1.4, 2.5, 'marron'); toldo(4.4, 6.8, 3.1, 1.6, 'verde', 'crema'); cartel('CAFÉ', 12.4, 3.2, 4., .8, '2a1a16', 'f0c878', 17, True); luz(8.8, 2.6, 1.4, 'ffb868', 1.4, 7., 'titila', .7); mesita(3., 2.6, 1); mesita(6., 2.5, 0)
def departamentos(w): cuerpo(w, 25.6, 'rev_blanco', 17); pisos(w, 4., 7, 4, balcones=2, prendidas=.14); puerta(w / 2, 1.8, 2.7, 'fierro'); vidriera(2.8, 4.2, 2.5); vidriera(w - 2.8, 4.2, 2.5); marquesina(w / 2, w - .4, 3.2, 1.2)
def vidriado(w):
    """Al lado del banco, de la foto: dos pisos de ventanales entre vigas de metal oscuro, abajo con columnas de bronce, y el edificio claro más arriba, metido para adentro."""
    en('techos'); caja(w / 2, 0, -9.5, w, 25.6, 15., 'rev_blanco', tapa='membrana'); terraza(w, 25.6, 17); en('frente'); caja(w / 2, 0, -1.1, w, 8., 1.9, 'marmolt', tapa='membrana', lados='bdit'); choca(w / 2, -8.5, w, 17)
    with con(0, -2.): [(caja(x, 9.2 + p * 3., .03, 1.9, 1.5, .08, 'luzc' if (p, i) == (1, 2) else 'noche', lados='f'), caja(x, 9.1 + p * 3., .08, 2.1, .1, .2, 'cemento')) for p in range(5) for i, x in enumerate((1.9, 5.4, 8.9, 12.4))]
    caja(w / 2, 3.3, .1, w, .9, .5, 'fierro', tapa='oscuro'); caja(w / 2, 7.1, .1, w, 1.1, .5, 'fierro', tapa='oscuro'); n = 4; L = w / n
    for i in range(n):
        x = (i + .5) * L; caja(x, 4.2, -.1, L - .5, 2.9, .08, 'noche', lados='f'); caja(x, 4.2, -.04, .08, 2.9, .08, 'fierroc', lados='fd'); R.random() < .7 and caja(x + azar(-.8, .8), 4.2, -.07, 1.1, 2.9, .06, 'telao', lados='f')
        if i: vidriera(x, L - .7, 2.9, .2)
    [caja(i * L if 0 < i < n else .18 if i == 0 else w - .18, 4.2, .05, .36, 2.9, .4, 'fierro') for i in range(n + 1)]; [caja(i * L if 0 < i < n else .18 if i == 0 else w - .18, 0, .05, .4, 3.3, .36, 'marron') for i in range(n + 1)]
    caja(L / 2, 0, -.1, L - .5, 3.3, .08, 'oscuro', lados='f'); puerta(L / 2, 1.9, 2.8, 'fierro'); marquesina(L / 2, L, 3.3, 1.5, 'fierro'); aire(L * 1.9, 4.2, .3); aire(L * 2.9, 4.2, .3); cartel('FINANCIERA', L * 2.5, 3.44, 5., .62, '2c6a68', 'eef0ea', 15, z=.37); luz(L * 2.5, 2.6, 1.5, 'c0f0e8', .8, 6., 'titila', .5)
def playa_g(x0, z0, x1, z1):
    """Enfrente de la plaza, sobre Gutiérrez, de la foto: una playa de estacionamiento con techos de chapa sobre caños amarillos, y los carteles de publicidad a la calle. Se ve de atrás, así que va baja."""
    w = x1 - x0
    with con(x0, z0): en('sur'); franjas_(w)
    en('sur')
    for a in (x0 + 7., x0 + 20.):
        caja(a, 2.7, z0 + 13., 7.6, .12, 17., 'fierroc', tapa='chapa', incl=0); [(tubo((a + s * 3.5, 0, z0 + q), (a + s * 3.5, 2.7, z0 + q), .09, .09, 'amarillo', 6), redondo(a + s * 3.5, z0 + q, .14)) for s in (-1, 1) for q in (5.4, 13., 20.6)]
    for a, k in ((x0 + 4.5, 'azul'), (x0 + 10.5, 'pajao'), (x0 + 24., 'azul')): [tubo((a + s * 1.8, 0, z0 + .8), (a + s * 1.8, 2., z0 + .8), .07, .07, 'hierro', 5) for s in (-1, 1)]; caja(a, 1.5, z0 + .8, 5., 1.9, .12, k); caja(a, 1.5, z0 + .89, 5., 1.9, .04, 'fierroc', lados='f')
    for q, x, z, g in (('toro', x0 + 13.6, z0 + 8., 92), ('corola', x0 + 13.4, z0 + 17., 268), ('doce', x0 + 26., z0 + 11., 90), ('fitito', x0 + 1.9, z0 + 15., 88)): auto(q, x, z, g)
    esquina_sur((x0, z0 + 25, x1, z1), 3.4, 'rev_celeste', 'membranar')
def franjas_(w): from cuadra import franjas; con_ = con(w, 0, 180); con_.__enter__(); franjas(w - 7.); con_.__exit__(None, None, None); choca(3.5, 0, 7., .3, alto=1.2); tubo((.2, 1., 0), (7., 1., 0), .06, .06, 'amarillo', 5); caja(.3, 0, 0, .3, 1.1, .3, 'rojo')
def torre_i(w): cuerpo(w, 17.6, 'marmolt', 18, zocalo='granegro'); pisos(w, 4.6, 4, 3, vw=2.4, va=2.); vidriera(w * .62, w * .62, 2.9, .3, True); puerta(1.8, 1.6, 2.8, 'fierro'); cartel('CASA DE CAMBIO', w / 2, 3.6, w - 1.4, .8, '7a2a20', 'f4e8d0', 13); luz(w * .6, 2.4, 1.4, 'dff0ff', 1.2, 7., 'titila', .6)
def alrededor():
    """Necochea, de España a 9 de Julio, con cada frente a su ancho; y lo de las otras dos calles, bajo, para no tapar la plaza."""
    N = C.CALLES['necochea'][0][0][1]; z = N - 9.9
    with con(32.5, z): en('frente'); torre_i(11.2)
    with con(43.8, z): en('frente'); cafe_p(16.)
    with descarta(), con(59.9, z): en('frente'); departamentos(14.3) # inventado: en la foto es otro
    with aparte(1501), con(59.9, z): vidriado(14.3)
    en('frente')
    with con(74.4, z): en('frente'); banco_n(36.)
    with descarta(): esquina_sur((52, 10, 80, 60), 3.4, 'rev_celeste', 'membranar')
    with aparte(1502): playa_g(52, 10, 80, 60)
    for q in ((82.5, 10, 107, 64, 3.6, 'rev_blanco'), (128.6, 6, 146, 60, 3.4, 'rev_ocre'), (129.6, -59, 146, -11, 3.8, 'rev_crema'), (130.4, -110, 146, -65, 3.6, 'rev_gris'), (130.8, -184, 146, -132, 3.6, 'rev_verde')): esquina_sur(q[:4], q[4], q[5], 'membranar' if q[5] in ('rev_celeste', 'rev_crema') else 'membrana')
