"""La plazoleta Carlos Pellegrini (Alem, entre Primitivo de la Reta y San Juan), pedido de Cris del 2026-12-29: ahí termina el choque y ahí se arranca a pie. Se
mira al norte, con Alem y sus frentes (modelar_cuadras.py) al fondo, y se recorre entera: 60 metros a 27 px por metro, como en el mapa. Se camina por el eje
de la glorieta, que es z = 0 acá; plazoleta.gd la corre EJE para adelante de la calle. Las x son las de la calle: San Juan es CRUZAN[2], en modelar_cuadras.py.
Copiado de fotos: la fuente baja de mármol con forma de cruz y puntas redondas, sobre el césped; la glorieta tapada por la enredadera; las palmeras en canteros
blancos redondos; la balaustrada; las farolas verdes; la cadena de la entrada. El lugar exacto de cada cosa, a ojo. Inventado: lo que quedó de la feria.
MUESTRAS=48 python herramientas/modelar_plazoleta.py"""
from formas import *
from modelar_cap5 import copa, planta, MUESTRAS
import espana

O, E_ = -2420, -800  # de Primitivo de la Reta a San Juan: 60 metros
REJA, CORDON = 400, 460  # la baranda sobre Alem y el cordón, que en la calle es z -206
ROTA = (-2405, -2200)  # la baranda que se llevó puesta la camioneta. De ahí para adelante no puede haber nada: la cámara retrocede por el medio
GLORIETA, FUENTE = -1800, -1435
FRENTE = (0, 0, -1); MAR, BLA, VERDE, PASTO = (206, 202, 192), (212, 210, 202), (38, 84, 62), (74, 98, 54)
FAROLAS = ((-2090, 70, 1), (-1950, 300, 0), (-1625, 300, 1), (-1228, 60, 1), (-1040, 300, 0), (-866, 70, 1)) # x, z, si prende. Las prendidas están también en plazoleta.gd
PALMERAS = ((-2055, 330, 'w', .9), (-1610, 372, 'w', .94), (-1965, 180, 'f', .95), (-1185, 330, 'w', .9), (-930, 215, 'f', .95), (-2490, 330, 'w', .9))
F = []
corta = lambda x: grupo(f'plazoleta-{int(x + 2900) // 480}')


def redondo(x, z, rx, rz, y0, y1, k, T=None, n=20, tapa=None):
    """Un cantero o un plato ovalado: la pared y, si va, lo de arriba."""
    P = lambda i, y, f=1.: (x + math.cos(i / n * math.tau) * rx * f, y, z + math.sin(i / n * math.tau) * rz * f)
    for i in range(n):
        a = (i + .5) / n * math.tau; cara(P(i, y0), P(i + 1, y0), P(i, y1), P(i + 1, y1), (math.cos(a), 0, math.sin(a)), T or liso(k), (0, 0, 1, .4)); cara(P(i, y0), P(i + 1, y0), P(i, y0, .9), P(i + 1, y0, .9), (0, -1, 0), liso(osc(k, 1.12)))
        if tapa: cara(P(i, y0 + 1, .92), P(i + 1, y0 + 1, .92), (x, y0 + 1, z), (x, y0 + 1, z), (0, -1, 0), liso(tapa), (0, 0, 1, .3))


def losas(r, d):
    r(0, 0, 240, 160, (142, 138, 130)); [r(a + 1, b + 1, 9, 9, osc((156, 152, 144), azar(.88, 1.06))) for a in range(0, 240, 10) for b in range(0, 160, 10)]; [r(a, 0, 1, 160, (112, 108, 102)) for a in range(0, 240, 40)]; [r(0, b, 240, 1, (112, 108, 102)) for b in range(0, 160, 40)]
    [r(azar(0, 235), azar(0, 158), azar(2, 5), 1, elige([(150, 116, 62), (120, 92, 50), (96, 104, 60)])) for _ in range(46)]
def cesped(r, d): r(0, 0, 200, 120, PASTO); [r(azar(0, 198), azar(0, 119), azar(1, 5), 1, osc(PASTO, azar(.72, 1.28))) for _ in range(1500)]; [r(azar(0, 196), azar(0, 118), 3, 1, elige([(150, 116, 62), (168, 134, 74)])) for _ in range(60)]
def adoquin(r, d): r(0, 0, 160, 100, (70, 70, 74)); [r(a + (b // 6 % 2) * 4, b, 7, 5, osc((108, 106, 106), azar(.8, 1.12))) for a in range(-4, 160, 8) for b in range(0, 100, 6)]


def baranda():
    def p(r, d): r(0, 0, 60, 24, (0, 0, 0, 0)); r(0, 0, 60, 4, BLA); r(0, 4, 60, 1, osc(BLA, .7)); r(0, 20, 60, 4, osc(BLA, .92)); [(r(a + 1, 5, 3, 3, osc(BLA, .84)), r(a, 8, 5, 7, osc(BLA, .98)), r(a, 8, 1, 7, osc(BLA, 1.1)), r(a + 4, 8, 1, 7, osc(BLA, .7)), r(a + 1, 15, 3, 5, osc(BLA, .84))) for a in range(3, 60, 9)]
    return una('balaustre', lambda: tex(60, 24, p, .04))
def balaustrada(x0, x1, z, z1=None):
    """De pilar a pilar; si va z1, sale para el fondo desde x0."""
    T = baranda()
    if z1 is None:
        pared(T, x0, x1, G - 27, z); caja(x0, G - 29, x1 - x0, 3, z - 3, z + 5, osc(BLA, 1.05)); [pilar(a, z) for a in np.linspace(x0, x1, max(2, round((x1 - x0) / 120) + 1))]
    else: [costado(T, x0, G - 27, a, min(a + 60, z1), h) for a in np.arange(z, z1, 60) for h in (-1, 1)]; caja(x0 - 3, G - 29, 6, 3, z, z1, osc(BLA, 1.05)); pilar(x0, z1)
def pilar(x, z): caja(x - 7, G - 31, 14, 31, z - 6, z + 8, BLA); caja(x - 9, G - 34, 18, 4, z - 8, z + 10, osc(BLA, 1.08)); caja(x - 9, G - 4, 18, 4, z - 8, z + 10, osc(BLA, .86))


def palmera(x, z, cual, e):
    """w: la washingtonia, fina y altísima, con la pollera de hojas secas; f: la fénix, de tronco gordo y copa ancha."""
    gorda = cual == 'f'; H = (176 if gorda else 262) * e; g = (13 if gorda else 6.5) * e
    def corteza(r, d): r(0, 0, 60, 200, (82, 68, 54)); [(r(a + (b // 6 % 2) * 5, b, 8, 4, osc((104, 86, 66), azar(.7, 1.15))), r(a + (b // 6 % 2) * 5, b + 4, 8, 1, (52, 42, 36))) for a in range(-5, 60, 10) for b in range(0, 200, 6)]
    T = una('corteza', lambda: tex(60, 200, corteza, .05)); [torre(x, z, G - H * (i + 1) / 4, G - H * i / 4, g * (1 - .06 * i), g * (1.25 if i == 0 else 1.06 - .06 * i), (90, 74, 58), 9, False, T, (0, 0, 1, .7)) for i in range(4)]
    def hojas(r, d):
        W, HH = 250, 210; cx, cy = 125, 84
        if not gorda: [d.polygon([(cx + a, cy + azar(-8, 14)), (cx + a * 1.25, cy + azar(66, 120)), (cx + a + 7, cy + 6)], fill=osc((124, 98, 64), azar(.6, 1.05))) for a in range(-26, 24, 4)]
        n = 34 if gorda else 28
        for i in range(n):
            a = -math.pi * (.5 + (i * .618 % 1 - .5) * 1.5); L = azar(92, 118) if gorda else azar(56, 78); cae = azar(.35, .85) if gorda else azar(.2, .5); k = osc(elige([(62, 90, 54), (78, 108, 58), (48, 72, 48)]), .62 + .5 * i / n); q = []
            for j in range(13): t = j / 12; q.append((cx + math.cos(a) * L * t, cy + math.sin(a) * L * t * .86 + cae * L * t * t))
            d.line(q, fill=osc(k, 1.15), width=2)
            for j in range(2, 13):
                (px, py), t = q[j], j / 12; l = (17 if gorda else 20) * math.sin(math.pi * min(1, .25 + t * .72))
                for s in (-1, 1): b = a + s * (1.1 if gorda else .75) + cae * t; d.line([(px, py), (px + math.cos(b) * l, py + math.sin(b) * l + l * .5)], fill=osc(k, azar(.85, 1.2)), width=2)
    C = una(('hojas', cual), lambda: tex(250, 210, hojas, .05)); w, h = 250 * e * 1.15, 210 * e * 1.15; y = G - H - 84 * e * 1.15
    panel((x - w / 2, y, z - 2), (w, 0, 0), (0, h, 0), (-.25, -.5, -.8), C, (0, 0, 1, .15)); panel((x, y + 4, z - w * .42), (0, 0, w * .84), (0, h, 0), (-.8, -.5, -.25), C, (0, 0, 1, .15))
    redondo(x, z, 54 * e, 40 * e, G - 17, G, BLA, tapa=(78, 84, 50)); M = una('mata', lambda: tex(40, 22, lambda r, d: [d.ellipse((a := azar(-2, 32), b := azar(4, 18), a + azar(5, 10), b + azar(4, 8)), fill=osc(elige([(60, 86, 48), (86, 108, 58)]), azar(.7, 1.15))) for _ in range(60)]))
    [panel((x + a * e, G - 30, z + b * e), (36, 0, 0), (0, 18, 0), (0, -.5, -.85), M, (0, 0, 1, .2)) for a, b in ((-46, -14), (12, -18), (-24, -26), (-6, 20))]


def farola(x, z, prende):
    """La columna verde de hierro con el plato de led arriba."""
    m = (0, .15, 1, .2); torre(x, z, G - 6, G, 6, 7, VERDE, 8, True, None, m); torre(x, z, G - 22, G - 6, 3.4, 4.6, osc(VERDE, 1.15), 8, True, None, m); torre(x, z, G - 104, G - 22, 1.9, 2.6, VERDE, 8, False, None, m); torre(x, z, G - 109, G - 104, 3.6, 2.2, osc(VERDE, 1.15), 8, True, None, m)
    torre(x, z, G - 115, G - 112, 7, 12, (150, 152, 148), 10); [cara((x + math.cos(a) * 11, G - 111.6, z + math.sin(a) * 11), (x + math.cos(b) * 11, G - 111.6, z + math.sin(b) * 11), (x, G - 111.6, z), (x, G - 111.6, z), (0, 1, 0), liso((255, 236, 200) if prende else (96, 98, 96)), (1.8 if prende else 0, 0, 0 if prende else 1, 0)) for a, b in ((i / 10 * math.tau, (i + 1) / 10 * math.tau) for i in range(10))]
    if prende: F.append(((x, G - 104, z), 30000))


def banco(x, z):
    T = una('banco', lambda: tex(52, 26, lambda r, d: ([r(0, a, 52, 3, osc((206, 204, 192), f)) for a, f in ((0, 1.), (5, .92), (10, .86))], r(0, 15, 52, 3, (190, 188, 176)), [(r(a, 0, 2, 26, VERDE), r(a - 2, 18, 6, 2, VERDE), r(a - 2, 24, 6, 2, VERDE)) for a in (4, 46)]), .03))
    panel((x, G - 26, z), (52, 0, 0), (0, 26, 0), FRENTE, T, (0, .1, 1, .3)); caja(x, G - 13, 52, 2, z - 13, z, (196, 194, 182))


def fuente(x, z):
    """Baja y ancha: una cruz de brazos cortos con las puntas redondas, dos escalones de mármol y el agua vieja, sin chorro."""
    T = una('marmol', lambda: tex(120, 14, lambda r, d: (r(0, 0, 120, 14, MAR), r(0, 0, 120, 3, osc(MAR, 1.12)), r(0, 3, 120, 1, osc(MAR, .7)), [r(a, 4, 1, 10, osc(MAR, .84)) for a in range(0, 120, 8)], [r(azar(0, 116), azar(4, 12), azar(2, 9), 1, osc(MAR, azar(.74, .94))) for _ in range(30)]), .04))
    n = 72; R_ = lambda a: 1 + .34 * abs(math.cos(2 * a)) ** 1.6 - .12 * (abs(math.sin(2 * a)) > .93); P = lambda i, y, f: (lambda a: (x + math.cos(a) * 92 * R_(a) * f, y, z + math.sin(a) * 58 * R_(a) * f))(i / n * math.tau)
    for f0, y0, y1 in ((1.16, G - 5, G), (1., G - 17, G - 5)):
        for i in range(n): a = (i + .5) / n * math.tau; cara(P(i, y0, f0), P(i + 1, y0, f0), P(i, y1, f0), P(i + 1, y1, f0), (math.cos(a), 0, math.sin(a)), T, (0, .15, 1, .4), (i * 8 % 112, 0, 8, 14)); cara(P(i, y0, f0), P(i + 1, y0, f0), P(i, y0, f0 * .86), P(i + 1, y0, f0 * .86), (0, -1, 0), liso(osc(MAR, 1.1)), (0, .15, 1, .2))
    for i in range(n): a = (i + .5) / n * math.tau; cara(P(i, G - 17, .87), P(i + 1, G - 17, .87), P(i, G - 8, .87), P(i + 1, G - 8, .87), (-math.cos(a), 0, -math.sin(a)), liso(osc(MAR, .72))); cara(P(i, G - 10, .87), P(i + 1, G - 10, .87), (x, G - 10, z), (x, G - 10, z), (0, -1, 0), liso((44, 66, 62)), (0, .85, 1, 0))
    torre(x, z, G - 24, G - 9, 3, 7, osc(MAR, .9), 8); [torre(x + a, z, G - 14, G - 9, 2, 3, (70, 96, 84), 6) for a in (-66, 66)]


def glorieta(x, z):
    """Un ruedo de columnas verdes con balaustrada, y encima la enredadera, que ya es un árbol y está llena de flores. Se pasa por adentro, de punta a punta: el piso
    está al ras, y adelante van solo las columnas, para que se vea al que pasa."""
    n = 28; P = lambda i, f: (x + math.cos(i / n * math.tau) * 132 * f, G - .6, z + math.sin(i / n * math.tau) * 84 * f)
    for i in range(n): cara(P(i, 1), P(i + 1, 1), P(i, .93), P(i + 1, .93), (0, -1, 0), liso(BLA), (0, .1, 1, .3)); cara(P(i, .93), P(i + 1, .93), P(i, .05), P(i + 1, .05), (0, -1, 0), liso((150, 146, 138)), (0, .2, 1, .3))
    A = [i / 10 * math.tau + .31 for i in range(10)]
    for a in A: torre(x + math.cos(a) * 112, z + math.sin(a) * 72, G - 88, G, 2.4, 3.2, VERDE, 7, False, None, (0, .1, 1, .2))
    T = baranda()
    for a, b in zip(A, A[1:] + A[:1]):
        m = (a + b) / 2
        if abs(math.cos(m)) > .9 or math.sin(m) < 0: continue  # por las puntas se entra
        p, q = ((x + math.cos(c) * 116, G - 27, z + math.sin(c) * 75) for c in (a, b)); u = np.subtract(q, p); [panel(p, u, (0, 27, 0), (s * math.cos(m), 0, s * math.sin(m)), T, (0, 0, 1, .4)) for s in (1, -1)]
    def mata(flor):
        def p(r, d):
            for capa, f in ((0, .5), (1, .78), (2, 1.04)):
                for _ in range(150): a, q = azar(0, math.tau), azar(0, 1) ** .55; px, py = 70 + math.cos(a) * q * (62 - capa * 5), 48 + math.sin(a) * q * (40 - capa * 5) - capa * 4; n = azar(4, 9); d.ellipse((px - n, py - n * .6, px + n, py + n * .6), fill=osc(elige([(66, 98, 54), (84, 114, 60)]), f * azar(.86, 1.12)))
            [r(azar(12, 126), azar(8, 84), 2, 2, osc(flor, azar(.8, 1.05))) for _ in range(260)]
        return p
    MA = [una(('enredadera', i), lambda: tex(140, 96, mata(k), .04)) for i, k in enumerate(((232, 226, 214), (214, 128, 160), (226, 214, 200)))]
    for i in range(34):  # el techo, en capas de atrás para adelante
        t = i / 33; a = i * 2.4; px, pz = x + math.cos(a) * 104 * (1 - .2 * t), z + 74 - 150 * t; py = G - 104 - 26 * math.sin(math.pi * (.18 + .64 * t)) + azar(-6, 6); e = azar(.72, .95); panel((px - 70 * e, py - 48 * e, pz), (140 * e, 0, 0), (0, 96 * e, 0), (-.2, -.75, -.6), MA[i % 3], (0, 0, 1, .2))
    for s in (-1, 1):  # los costados, hasta el piso, del lado de Alem
        for i in range(13): e = azar(.42, .72) * (1 - .018 * i); panel((x + s * (112 + azar(-14, 12) - i * 1.5) - 70 * e, G - 108 + i * 8 - 40 * e, z + 74 - i * 1.5 + azar(-6, 6)), (140 * e, 0, 0), (0, 96 * e, 0), (s * .4, -.4, -.8), MA[i % 3], (0, 0, 1, .2))
        tubo((x + s * 104, G - 90, z + 60), (x + s * 96, G, z + 64), 3, (92, 76, 58))


def feria():
    """Lo que quedó de la feria de antigüedades del sábado: las mesas con el mantel blanco, una tumbada, y las cosas en el piso."""
    T = tex(84, 44, lambda r, d: (r(0, 18, 84, 26, (206, 202, 194)), [r(a, 18, 1, 26, (172, 168, 162)) for a in range(5, 84, 9)], r(0, 16, 84, 3, (224, 220, 212)), r(8, 6, 10, 10, (150, 96, 50)), r(24, 2, 6, 14, (86, 120, 110)), d.ellipse((38, 4, 50, 16), fill=(186, 150, 72)), r(56, 8, 16, 8, (110, 60, 52)), r(58, 6, 12, 2, (190, 170, 130))), .03)
    for x, z in ((-1205, 170), (-1140, 236), (-1120, 100)): corta(x); panel((x, G - 44, z), (84, 0, 0), (0, 44, 0), FRENTE, T, (0, .05, 1, .3)); caja(x, G - 27, 84, 1, z, z + 24, (214, 210, 202))
    corta(-1010); panel((-1030, G - 26, 44), (50, 10, 0), (-6, 22, 0), FRENTE, T, (0, .05, 1, .3), (0, 16, 84, 28)); [caja(-1070 + i * 13, G - 4 - i % 3, 8, 4 + i % 3, 12 + i * 5 % 20, 18 + i * 5 % 20, elige([(150, 96, 50), (170, 60, 56), (80, 110, 130), (200, 180, 130)])) for i in range(9)]


def plazoleta():
    nuevo(1229); F.clear(); LO, CE = tex(240, 160, losas, .03), tex(200, 120, cesped, .06); m = (0, .22, 1, .35)
    for x0 in range(-2900, -800, 480): corta(x0); tile(LO, x0, min(x0 + 480, -755), -150, CORDON - 6, G, m); caja(x0, G - 3, min(x0 + 480, -755) - x0, 3, CORDON - 6, CORDON, (170, 168, 160))
    for x0, x1, z0, z1 in ((FUENTE - 172, FUENTE + 172, 44, 262), (-1560, -1270, 306, 380), (-1085, -835, 118, 330), (-2130, -1968, 250, 380)):  # los canteros de césped, con el borde blanco
        corta((x0 + x1) / 2); tile(CE, x0, x1, z0, z1, G - 2, (0, 0, 1, .4)); caja(x0 - 4, G - 5, x1 - x0 + 8, 5, z0 - 5, z0, BLA); caja(x0 - 4, G - 5, x1 - x0 + 8, 5, z1, z1 + 5, BLA); caja(x0 - 5, G - 5, 5, 5, z0, z1, BLA); caja(x1, G - 5, 5, 5, z0, z1, BLA)
    corta(FUENTE); fuente(FUENTE, 150); corta(GLORIETA); glorieta(GLORIETA, 0)
    for a, b in ((-2900, ROTA[0]), (ROTA[1], -1860), (-1740, -1270), (-1180, E_)): corta((a + b) / 2); balaustrada(a, b, REJA)
    corta(-2300); [caja(x, G - 6 - i % 3 * 3, 9 + i % 4 * 4, 6 + i % 3 * 3, z, z + 9 + i % 3 * 4, osc(BLA, .8 + i % 3 * .1)) for i, (x, z) in enumerate(((-2392, 396), (-2370, 410), (-2262, 392), (-2246, 372), (-2224, 398), (-2212, 380), (-2238, 414), (-2350, 424), (-2275, 418)))]  # los pedazos
    for x, z, c, e in PALMERAS: corta(x); palmera(x, z, c, e)
    for x, z, p in FAROLAS: corta(x); farola(x, z, p)
    for x, z in ((-2060, 90), (-1500, 284), (-1660, 200), (-1000, 84), (-880, 350)): corta(x); banco(x, z)
    AR = una('arbusto', lambda: tex(64, 40, lambda r, d: [d.ellipse((a := azar(0, 52), b := azar(6, 32), a + azar(7, 13), b + azar(5, 9)), fill=osc(elige([(58, 88, 48), (78, 108, 56), (96, 122, 62)]), .6 + b / 80 + azar(0, .2))) for _ in range(120)]))
    for i, (x, z) in enumerate(((-2110, 360), (-1990, 366), (-1900, 380), (-1700, 382), (-1540, 366), (-1300, 368), (-1070, 312), (-870, 306), (-1945, 96), (-1655, 104), (-2560, 372))): corta(x); planta(AR, x, z, 1. + i % 3 * .16)
    feria(); entrada(); san_juan()
    C = [copa(170, 190, k) for k in ((58, 84, 46), (74, 96, 50), (92, 98, 52))]
    for i, x in enumerate((-2640, -2120, -1420, -980)): corta(x); planta(C[i % 3], x, REJA + 30, (1.05, .92, 1.)[i % 3])


def entrada():
    """La salida a San Juan: la balaustrada y, donde se pasa, la cadena verde, que quedó suelta de un lado."""
    corta(E_); balaustrada(E_, 0, 62, REJA)
    for z in (-120, -52, 40): torre(E_ + 14, z, G - 22, G, 3, 4, VERDE, 8)
    q = [(E_ + 14, G - 19 + 36 * t * (1 - t), -120 + 68 * t) for t in np.linspace(0, 1, 8)]; [tubo(u, v, 1.8, osc(VERDE, 1.3)) for u, v in zip(q, q[1:])]
    q = [(E_ + 14 + 26 * t, G - 19 * (1 - t) ** 3 - 1.5, 40 - 34 * t) for t in np.linspace(0, 1, 7)]; [tubo(u, v, 1.8, osc(VERDE, 1.3)) for u, v in zip(q, q[1:])]


def san_juan():
    """La calzada de San Juan de este lado de Alem, con la senda que se cruza, y la vereda de la otra esquina."""
    def asf(r, d):
        A = (70, 72, 80); r(0, 0, 200, 150, A); [r(azar(0, 196), azar(0, 148), azar(4, 26), azar(1, 3), osc(A, azar(.86, 1.12))) for _ in range(200)]; [r(azar(0, 190), azar(0, 148), 5, 2, elige([(196, 188, 170), (122, 96, 62), (92, 104, 58)])) for _ in range(10)]
    a, b = -750, -620; T, VE = tex(200, 150, asf, .04), tex(200, 120, lambda r, d: (r(0, 0, 200, 120, (144, 140, 134)), [r(x, y, 11, 8, osc((144, 140, 134), azar(.88, 1.08))) for x in range(0, 200, 12) for y in range(0, 120, 9)]), .04)
    corta(-700); tile(T, a, b, -150, CORDON, G, (0, .16, 1, .3)); [caja(x, G - 3, 5, 3, -150, CORDON, (170, 168, 160)) for x in (-755, b)]
    [plano((x, G - .4, -34), (11, 0, 0), (0, 0, 96), (0, -1, 0), (200, 198, 186), (0, .1, 1, .2)) for x in range(a + 8, b - 8, 21)]
    corta(-400); tile(VE, b + 5, -140, -150, CORDON - 6, G, (0, .16, 1, .3)); caja(b, G - 3, 480, 3, CORDON - 6, CORDON, (170, 168, 160)); corta(-770); espana.semaforo(-772, CORDON - 30)


if __name__ == '__main__':
    plazoleta(); guarda('plazoleta', [('', (46, 50, 40), F, None, True)], 1024, 1024, lambda k, p: .4 if p[:, 2].min() < 200 else .26, MUESTRAS)
