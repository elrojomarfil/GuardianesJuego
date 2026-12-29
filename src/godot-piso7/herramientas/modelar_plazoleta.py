"""La plazoleta Carlos Pellegrini y la esquina de Alem y San Juan, pedido de Cris del 2026-12-29: la de verdad. Se mira al NORTE, como en las cuadras: adelante la
plazoleta, al fondo Alem con los frentes de su vereda norte. Se camina hacia el este (a la derecha), se cruza San Juan y se sigue bajando por Alem hasta el hospital.
El orden y los anchos salen del mapa de OpenStreetMap (27 px por metro; el fondo está achicado). Copiado de fotos: la fuente baja de mármol con forma de cruz y puntas
redondas, sobre el césped; la glorieta tapada por la enredadera; las palmeras en canteros blancos redondos; la balaustrada; las farolas verdes; la cadena de la entrada.
Inventado: los frentes de Alem (faltan fotos), los autos y lo que quedó de la feria.
MUESTRAS=48 python herramientas/modelar_plazoleta.py          o mira /tmp/x.png [x ...] para verla como en el juego, sin escribir nada."""
import json, sys
from formas import *
from modelar_cap5 import copa, planta, MUESTRAS
from autos import auto
import espana, formas

ANCHO, REJA, CORDON, CORDON_N, FRENTES = 1620, 596, 650, 880, 940  # hasta dónde llega la plazoleta; la baranda sobre Alem, los dos cordones y los frentes, en z
ESTE, SJ = 2160, (1800, 2160)  # San Juan, de línea a línea
FRENTE = (0, 0, -1); MAR, BLA, VERDE, PASTO = (206, 202, 192), (212, 210, 202), (38, 84, 62), (74, 98, 54)
FAROLAS = ((150, 118, 1), (440, 300, 1), (850, 200, 1), (1190, 330, 1), (1330, 112, 1), (560, 560, 0), (1080, 560, 1)) # x, z, si prende
PALMERAS = ((330, 440, 'w', 1.), (60, 420, 'f', 1.), (800, 540, 'w', 1.08), (1290, 420, 'f', 1.05), (1190, 560, 'w', .95), (1640, 560, 'w', 1.05))
F = []
corta = lambda x: grupo(f'plazoleta{int(min(ANCHO, max(0, x)) // 480)}')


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
    if prende: F.append(((x, G - 104, z), 260000))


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
    """Un ruedo de columnas verdes con balaustrada, y encima la enredadera, que ya es un árbol: cae por los costados y está llena de flores."""
    redondo(x, z, 128, 84, G - 9, G, BLA, tapa=(150, 146, 138), n=24); A = [i / 10 * math.tau + .31 for i in range(10)]
    for a in A: torre(x + math.cos(a) * 112, z + math.sin(a) * 72, G - 104, G - 9, 2.4, 3.2, VERDE, 7, False, None, (0, .1, 1, .2))
    T = baranda()
    for a, b in zip(A, A[1:] + A[:1]):
        m = (a + b) / 2
        if math.cos(m) > .9: continue  # por acá se entra
        p, q = ((x + math.cos(c) * 116, G - 34, z + math.sin(c) * 75) for c in (a, b)); u = np.subtract(q, p); [panel(p, u, (0, 26, 0), (s * math.cos(m), 0, s * math.sin(m)), T, (0, 0, 1, .4)) for s in (1, -1)]
    def mata(flor):
        def p(r, d):
            for capa, f in ((0, .5), (1, .78), (2, 1.04)):
                for _ in range(150): a, q = azar(0, math.tau), azar(0, 1) ** .55; px, py = 70 + math.cos(a) * q * (62 - capa * 5), 48 + math.sin(a) * q * (40 - capa * 5) - capa * 4; n = azar(4, 9); d.ellipse((px - n, py - n * .6, px + n, py + n * .6), fill=osc(elige([(66, 98, 54), (84, 114, 60)]), f * azar(.86, 1.12)))
            [r(azar(12, 126), azar(8, 84), 2, 2, osc(flor, azar(.8, 1.05))) for _ in range(120)]
        return p
    MA = [una(('enredadera', i), lambda: tex(140, 96, mata(k), .04)) for i, k in enumerate(((232, 226, 214), (214, 128, 160), (226, 214, 200)))]
    for i in range(26):  # el techo, en capas de atrás para adelante
        t = i / 25; a = i * 2.4; px, pz = x + math.cos(a) * 104 * (1 - .2 * t), z + 74 - 150 * t; py = G - 128 - 34 * math.sin(math.pi * (.18 + .64 * t)) + azar(-8, 8); e = azar(.95, 1.25); panel((px - 70 * e, py - 48 * e, pz), (140 * e, 0, 0), (0, 96 * e, 0), (-.2, -.75, -.6), MA[i % 3], (0, 0, 1, .2))
    for s in (-1, 1):  # los costados, hasta el piso
        for i in range(13): e = azar(.42, .72) * (1 - .018 * i); panel((x + s * (118 + azar(-14, 12) - i * 1.5) - 70 * e, G - 136 + i * 9.5 - 40 * e, z - 40 - i * 3 + azar(-9, 9)), (140 * e, 0, 0), (0, 96 * e, 0), (s * .4, -.4, -.8), MA[i % 3], (0, 0, 1, .2))
        tubo((x + s * 104, G - 110, z - 60), (x + s * 96, G - 4, z - 68), 3, (92, 76, 58))


def feria():
    """Lo que quedó de la feria de antigüedades del sábado: las mesas con el mantel blanco, una tumbada, y las cosas en el piso."""
    T = tex(84, 44, lambda r, d: (r(0, 18, 84, 26, (206, 202, 194)), [r(a, 18, 1, 26, (172, 168, 162)) for a in range(5, 84, 9)], r(0, 16, 84, 3, (224, 220, 212)), r(8, 6, 10, 10, (150, 96, 50)), r(24, 2, 6, 14, (86, 120, 110)), d.ellipse((38, 4, 50, 16), fill=(186, 150, 72)), r(56, 8, 16, 8, (110, 60, 52)), r(58, 6, 12, 2, (190, 170, 130))), .03)
    for x, z in ((330, 200), (1120, 420), (300, 330)): corta(x); panel((x, G - 44, z), (84, 0, 0), (0, 44, 0), FRENTE, T, (0, .05, 1, .3)); caja(x, G - 27, 84, 1, z, z + 24, (214, 210, 202))
    corta(400); panel((372, G - 26, 122), (50, 10, 0), (-6, 22, 0), FRENTE, T, (0, .05, 1, .3), (0, 16, 84, 28)); [caja(340 + i * 13, G - 4 - i % 3, 8, 4 + i % 3, 76 + i * 5 % 30, 82 + i * 5 % 30, elige([(150, 96, 50), (170, 60, 56), (80, 110, 130), (200, 180, 130)])) for i in range(9)]


def espeja(desde):
    """La plazoleta está armada de este a oeste: se da vuelta para que San Juan quede a la derecha."""
    for n, l in GRUPOS.items():
        for q in l[desde.get(n, 0):]: q[:, 0] = ANCHO - q[:, 0]; q[:, 5] *= -1


def plazoleta():
    nuevo(1229); F.clear(); LO, CE = tex(240, 160, losas, .03), tex(200, 120, cesped, .06); m = (0, .22, 1, .35)
    for x0 in range(-480, 1920, 480): corta(x0); tile(LO, x0, min(x0 + 480, 1740), -140, CORDON - 6, G, m)
    antes = {n: len(l) for n, l in GRUPOS.items()}; plaza(CE); espeja(antes); F[:] = [((ANCHO - p[0], *p[1:]), w) for p, w in F]
    corta(1600); entrada(); alem(); san_juan()


def plaza(CE):
    for x0, x1, z0, z1 in ((470, 800, 140, 330), (400, 740, 420, 560), (1330, 1640, 200, 340)):  # los canteros de césped, con el borde blanco
        corta((x0 + x1) / 2); tile(CE, x0, x1, z0, z1, G - 2, (0, 0, 1, .4)); caja(x0 - 4, G - 5, x1 - x0 + 8, 5, z0 - 5, z0, BLA); caja(x0 - 4, G - 5, x1 - x0 + 8, 5, z1, z1 + 5, BLA); caja(x0 - 5, G - 5, 5, 5, z0, z1, BLA); caja(x1, G - 5, 5, 5, z0, z1, BLA)
    corta(640); fuente(635, 240); corta(1000); glorieta(1000, 250)
    for a, b in ((-60, 420), (560, 900), (1060, 1700)): corta((a + b) / 2); balaustrada(a, b, REJA)  # sobre Alem, con dos pasos
    for x, z, c, e in PALMERAS: corta(x); palmera(x, z, c, e)
    for x, z, p in FAROLAS: corta(x); farola(x, z, p)
    for x, z in ((210, 200), (700, 380), (1140, 116), (420, 390), (1240, 250)): corta(x); banco(x, z)
    feria()


def entrada():
    """La salida a San Juan: la balaustrada a los dos lados del paso y la cadena verde, que se ve de costado."""
    x = 1690; balaustrada(x, 0, 330, REJA)
    for z in (110, 180, 250, 320): torre(x + 14, z, G - 22, G, 3, 4, VERDE, 8)
    for a in (110, 180, 250):
        q = [(x + 14, G - 19 + 36 * t * (1 - t), a + 70 * t) for t in np.linspace(0, 1, 8)]; [tubo(u, v, 1.8, osc(VERDE, 1.3)) for u, v in zip(q, q[1:])]


def asfalto(r, d):
    A = (66, 68, 76); r(0, 0, 240, 120, A); [r(azar(0, 236), azar(0, 118), azar(2, 9), azar(1, 3), osc(A, azar(.82, 1.14))) for _ in range(420)]; [d.line([(a := azar(0, 220), b := azar(0, 110)), (a + azar(8, 22), b + azar(-5, 8))], fill=(44, 46, 54)) for _ in range(9)]


def alem():
    """La calle del fondo: el cordón, los autos parados, la vereda norte con sus árboles y los frentes. De San Juan para allá sigue."""
    AS, VE = tex(240, 120, asfalto, .04), tex(240, 60, lambda r, d: (r(0, 0, 240, 60, (128, 124, 116)), [r(a, 0, 1, 60, (98, 96, 92)) for a in range(0, 240, 20)], [r(0, b, 240, 1, (98, 96, 92)) for b in (20, 40)]), .05); RA = liso((196, 194, 180))
    for x0 in range(-720, 3360, 480):
        corta(x0); tile(AS, x0, x0 + 480, CORDON, CORDON_N, G + 3, (0, .4, 1, .4)); plano((x0 + 60, G + 2.6, 762), (110, 0, 0), (0, 0, 5), (0, -1, 0), (196, 194, 180)); plano((x0 + 300, G + 2.6, 762), (110, 0, 0), (0, 0, 5), (0, -1, 0), (196, 194, 180))
        for a, b in ((x0, x0 + 480),) if x0 + 480 <= SJ[0] or x0 >= SJ[1] else ((x0, SJ[0]), (SJ[1], x0 + 480)):
            if b > a: tile(VE, a, b, CORDON_N, FRENTES, G, m=(0, .2, 1, .3)); caja(a, G - 1, b - a, 5, CORDON_N - 5, CORDON_N, (170, 168, 160))
    corta(600); caja(-480, G - 1, 2220, 5, CORDON - 6, CORDON, (170, 168, 160))
    L = [(-560, 230, 'casona', (176, 160, 136), None, 0, 152), (-330, 200, 'deco', (168, 170, 164), None, 0, 190), (-130, 250, 'casona', (190, 150, 112), 'MUSICA', (90, 40, 44), 160), (120, 210, 'ladrillo', (150, 92, 72), None, 0, 236), (330, 260, 'casona', (196, 184, 156), 'RELOJERIA', (40, 66, 60), 152),
        (590, 200, 'sesenta', (170, 164, 152), None, 0, 250), (790, 270, 'casona', (170, 140, 116), None, 0, 158), (1060, 230, 'deco', (188, 178, 158), None, 0, 176), (1290, 310, 'casona', (206, 192, 160), 'CASA DEL MAESTRO', (52, 60, 96), 168), (1600, 200, 'ladrillo', (156, 100, 80), None, 0, 236),
        (2160, 280, 'casona', (196, 172, 136), 'CAFE', (110, 56, 40), 160), (2440, 330, 'deco', (182, 172, 150), 'ESCUELA', (52, 70, 110), 190), (2770, 240, 'casona', (172, 150, 126), None, 0, 152)]
    for x, w, e, k, n, t, h in L: corta(x + w / 2); espana.edificio(x, w, e, k, n, t or (60, 60, 70), h=h, z=FRENTES)
    C = [copa(170, 190, k) for k in ((58, 84, 46), (74, 96, 50), (92, 98, 52))]
    for i, x in enumerate((-420, -160, 110, 385, 640, 905, 1190, 1490, 1730, 2240, 2520, 2790)): corta(x); planta(C[i % 3], x, CORDON_N + 14, (1.05, .92, 1.12, .98)[i % 4])
    for x, z, k, mo, g, ro in ((-240, 850, (120, 40, 38), 'cronos', 0, 0), (470, 852, (150, 152, 156), 'doce', 0, 0), (820, 720, (44, 70, 110), 'cronos', .5, 1), (1400, 852, (190, 188, 180), 'cronos', 0, 0), (2450, 852, (70, 90, 74), 'doce', 0, 0)): corta(x); auto(x, z, k, mo, roto=bool(ro), giro=g, m=(0, .25, 1, .3))
    for x, p in ((60, 1), (700, 0), (1330, 1), (2350, 1)):
        corta(x); torre(x, CORDON_N + 6, G - 150, G, 1.4, 2.6, (104, 108, 112), 6, False); tubo((x, G - 150, CORDON_N + 6), (x, G - 156, CORDON_N - 40), 1.2, (104, 108, 112)); caja(x - 5, G - 159, 10, 4, CORDON_N - 54, CORDON_N - 38, (255, 214, 150) if p else (90, 92, 90), m=(1.4 if p else 0, 0, 0 if p else 1, 0))
        if p: F.append(((x, G - 146, CORDON_N - 46), 110000))


def san_juan():
    """La calle que se cruza: viene de atrás de la cámara, corta Alem y se va al norte. Con la senda para pasar, el semáforo y el cartel de la esquina."""
    a, b = SJ[0] - 60 + 50, SJ[1] - 50; AS = tex(240, 120, asfalto, .04); VE = tex(60, 240, lambda r, d: (r(0, 0, 60, 240, (128, 124, 116)), [r(0, y, 60, 1, (98, 96, 92)) for y in range(0, 240, 20)]), .05); corta(1920)
    tile(AS, a, b, -140, CORDON, G + 3, (0, .4, 1, .4)); tile(AS, a, b, CORDON_N, 3000, G + 3, (0, .4, 1, .4)); tile(VE, 1740, a, -140, CORDON, G, (0, .2, 1, .3)); tile(VE, b, 2700, -140, CORDON, G, (0, .2, 1, .3)); tile(VE, SJ[0] - 10, a, FRENTES, 3000, G); tile(VE, b, SJ[1], FRENTES, 3000, G)
    [plano((x, G + 2.5, z), (20, 0, 0), (0, 0, 80), (0, -1, 0), (204, 202, 190)) for z in (520, 900) for x in range(int(a) + 12, int(b) - 20, 38)]
    T = espana.casas(4)
    for i in range(13): z = FRENTES + 60 + i * 150; costado(T[i % 4], SJ[0], G - T[i % 4][3], z, z + 150, 1); costado(T[(i + 2) % 4], SJ[1], G - T[(i + 2) % 4][3], z, z + 150, -1)
    corta(2300)
    for i in range(3): t = T[(i * 2 + 1) % 4]; costado(t, 2230, G - t[3], 130 + i * 150, 280 + i * 150, -1)
    C = [copa(150, 170, k) for k in ((58, 84, 46), (92, 98, 52))]; [planta(C[i % 2], x, z, 1.) for i, (x, z) in enumerate(((SJ[0] + 16, 1150), (SJ[1] - 16, 1300), (SJ[0] + 16, 1600), (SJ[1] - 16, 1800), (2180, 330)))]
    corta(1760); espana.semaforo(1775, 636); espana.esquina(1722, 'ALEM', 'SAN JUAN'); corta(1960); auto(2010, 1080, (150, 60, 52), 'cronos', giro=math.pi / 2, m=(0, .25, 1, .3))


def mira(sale, xs):
    """Una foto con la cámara del juego (400 px de foco, el horizonte en 96), de noche, a 384 x 216 y agrandada sin suavizar."""
    im = Image.fromarray(AT, 'RGBA'); im.save('/tmp/atlas-mira.png'); q = [c for l in GRUPOS.values() for c in l]; print(len(q) * 2, 'triángulos; atlas hasta la fila', int(formas._alto.max()))
    img = bpy.data.images.load('/tmp/atlas-mira.png'); mat = horno.material(img, bpy.data.images.new('luz', 8, 8)); horno.malla('p', q, np.zeros((len(q), 6, 2)), mat, LADO, 8, 8); nt = mat.node_tree; n = nt.nodes.new
    # lo que brilla solo, por cada cara
    s = horno.E; me = bpy.data.objects['p'].data; at = me.attributes.new('brilla', 'FLOAT', 'FACE'); at.data.foreach_set('value', np.repeat([float(c[0, 8]) for c in q], 2).astype('f')); a, e, su, sal = n('ShaderNodeAttribute'), n('ShaderNodeEmission'), n('ShaderNodeAddShader'), next(x for x in nt.nodes if x.type == 'OUTPUT_MATERIAL')
    a.attribute_name = 'brilla'; tx = next(x for x in nt.nodes if x.type == 'TEX_IMAGE' and x.image == img); mx = next(x for x in nt.nodes if x.type == 'MIX_SHADER'); dif = next(x for x in nt.nodes if x.type == 'BSDF_DIFFUSE'); L = nt.links.new; L(tx.outputs[0], e.inputs[0]); L(a.outputs['Fac'], e.inputs[1]); L(dif.outputs[0], su.inputs[0]); L(e.outputs[0], su.inputs[1]); L(su.outputs[0], mx.inputs[2])
    for p, w in F: l = horno.foco(B(*p), w, 3); l.data.color = (1, .74, .42)
    so = bpy.data.lights.new('luna', 'SUN'); so.energy = 1.25; so.color = (.45, .6, 1); so.angle = .03; o = bpy.data.objects.new('luna', so); s.collection.objects.link(o); from mathutils import Vector; o.rotation_mode = 'QUATERNION'; o.rotation_quaternion = Vector((46, 50, -50)).to_track_quat('-Z', 'Y')
    w = bpy.data.worlds.new('w'); s.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (.018, .032, .085, 1); w.node_tree.nodes['Background'].inputs[1].default_value = 1.35
    s.render.engine = 'CYCLES'; s.cycles.samples = int(os.environ.get('MUESTRAS', 48)); s.cycles.transparent_max_bounces = 40; s.cycles.max_bounces = 3; s.cycles.sample_clamp_direct = 3; s.cycles.sample_clamp_indirect = 1.5; s.cycles.use_denoising = True; s.view_settings.view_transform = 'Standard'; s.view_settings.exposure = .5; s.render.resolution_x, s.render.resolution_y = 384, 216; s.cycles.pixel_filter_type = 'BOX'
    tr = s.render; tr.film_transparent = True  # el cielo se pone después, a franjas, como el del juego
    def cielo(f):
        a = np.asarray(Image.open(f).convert('RGBA')).astype(float); H, W = a.shape[:2]; t = np.linspace(0, 1, 13)[(np.arange(H) * 13 // H)][:, None, None]; c_ = np.array([14, 20, 40]) * (1 - t) + np.array([66, 78, 110]) * t; c_ = np.repeat(c_, W, 1); q = np.random.default_rng(5); c_[q.integers(0, H // 2, 40), q.integers(0, W, 40)] = (150, 160, 190)
        suelo = 100 if H == 216 else 146
        A_, B_ = (np.asarray(Image.open(f'../arte/ciudad-{q_}.png')).astype(float)[:104, 300:300 + W] / 255 for q_ in 'ab'); PA = np.array([(.5, .47, .44), (.48, .4, .31), (.35, .2, .16), (.33, .33, .35), (.2, .2, .22), (.085, .14, .08), (.14, .17, .075), (.14, .2, .27)])
        r_ = PA[(B_[..., 0] * 255 / 32).astype(int).clip(0, 7)] * (A_[..., :1] ** 2 * (.5, .62, .9) + A_[..., 2:3] ** 2 * (.12, .15, .24)); r_ = np.sqrt(r_) * 255 * .62; r_[B_[..., 2] > .01] *= .6; r_[B_[..., 2] > .955] = (232, 184, 104); r_ += (np.array([50, 60, 92]) - r_) * (.2 + .45 * B_[..., 1:2]); ok = A_[..., 3] > .5; y0 = max(0, suelo - 104); trozo = c_[y0:suelo]; n_ = suelo - y0; trozo[ok[-n_:]] = r_[-n_:][ok[-n_:]]
        al = a[..., 3:] / 255; return Image.fromarray((a[..., :3] * al + c_ * (1 - al)).clip(0, 255).astype('uint8'))
    # Tomero, para ver la escala: el dibujo del juego, sin agrandar
    fr = json.load(open('../../../arte/personajes.json'))['frames']['tomero_quieto_0']['frame']; tom = Image.open('../../../arte/personajes.png').convert('RGBA').crop((fr['x'], fr['y'], fr['x'] + fr['w'], fr['y'] + fr['h'])); b_ = tom.getbbox(); tom = tom.crop(b_); ta = np.asarray(tom).astype(float); ta[..., :3] *= (.62, .7, .92); tom = Image.fromarray(ta.astype('uint8'), 'RGBA')
    k = bpy.data.cameras.new('c'); k.sensor_width = 36; k.lens = 36 * 400 / 384; k.clip_end = 5000; k.shift_y = -(108 - 96) / 384; c = bpy.data.objects.new('c', k); s.collection.objects.link(c); c.rotation_euler = (math.pi / 2, 0, 0); s.camera = c; fs = []
    for x in xs: c.location = B(x, 96, -400); s.render.filepath = f'/tmp/mira{x}.png'; bpy.ops.render.render(write_still=True); f = cielo(s.render.filepath); f.paste(tom, (150, 183 - tom.height), tom); fs.append(f.resize((1152, 648), 0))
    c.location = B(1010, -190, -760); c.rotation_euler = (math.radians(80.5), 0, 0); k.shift_y = 0; k.lens = 26; s.render.resolution_x, s.render.resolution_y = 576, 324; s.render.filepath = '/tmp/mira-alto.png'; bpy.ops.render.render(write_still=True); cielo(s.render.filepath).resize((1152, 648), 0).save(sale.replace('.png', '-alto.png'))
    t = Image.new('RGB', (1152, 656 * len(fs) - 8)); [t.paste(f, (0, i * 656)) for i, f in enumerate(fs)]; t.save(sale)


if __name__ == '__main__':
    plazoleta()
    if sys.argv[1:2] == ['mira']: mira(sys.argv[2], [int(v) for v in sys.argv[3:]] or [180, 620, 1000, 1500, 1960])
    else: guarda('plazoleta', [('', (46, 50, 40), F, None, True)], 2048, 2048, lambda k, p: .44 if p[:, 2].min() < 300 else .24, MUESTRAS)
