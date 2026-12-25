"""El lugar del Cap. 7, "El encuentro": San Martín al amanecer, mirando al oeste. La esquina con la Peatonal (los plátanos, las mesas del café, el
kiosco de revistas), la bocacalle donde los drones levantan los cuerpos, la plazoleta donde baja el mecatrónico y la vidriera de la relojería.
   MUESTRAS=48 python herramientas/modelar_cap7.py      después: aligera.py y armar_malla.gd -- encuentro
No copia una cuadra real: los edificios son los del Centro del Cap. 6, más bajos, para que se vea la nave. Las x son las de scripts/encuentro.gd."""
from modelar_cap6 import *
from formas import _g

DIG = {'2': '1011101', '4': '0111010', '7': '1010010', '8': '1111111'} # arriba, izq. arriba, der. arriba, medio, izq. abajo, der. abajo, abajo
def digital(r, s, x, y, k, apagado):
    for c in s:
        if c == ':': r(x + 1, y + 5, 2, 2, k); r(x + 1, y + 12, 2, 2, k); x += 6; continue
        for on, (a, b, w, h) in zip(DIG[c], ((1, 0, 8, 2), (0, 1, 2, 8), (8, 1, 2, 8), (1, 8, 8, 2), (0, 9, 2, 8), (8, 9, 2, 8), (1, 16, 8, 2))): r(x + a, y + b, w, h, k if on == '1' else apagado)
        x += 13

def encuentro():
    nuevo(247); X0, X1 = -300, 3540; corta = lambda x: grupo(f'afuera{int((x - X0) // 480)}'); MOJA = (0, .55, 1, .2)
    AS, cuneta, vereda = suelos(); ventana, manchas, local, bloque, MED = frentes(corta)
    for i, x in enumerate(range(X0, X1, 480)):
        corta(x); w = min(480, X1 - x)
        for z, T, l, yy in ((-146, AS[i % 2], 150, 0), (4, AS[(i + 1) % 2], 46, 80), (-206, AS[(i + 1) % 2], 60, 0)): panel((x, G, z + l), (w, 0, 0), (0, 0, -l), (0, -1, 0), T, MOJA, (0, yy, w, l))
        panel((x, G - 1, 70), (w, 0, 0), (0, 0, -20), (0, -1, 0), cuneta, (0, .5, 1, .3), (0, 0, w, 20)); panel((x, G - 3, 50), (w, 0, 0), (0, 3, 0), (0, 0, -1), cuneta, (0, 0, 1, .3), (0, 0, w, 2)); panel((x, G - 3, 124), (w, 0, 0), (0, 0, -54), (0, -1, 0), vereda, (0, .35, 1, .3), (0, 0, w, 54))
    MU = [(168, 150, 128), (150, 120, 98), (178, 172, 160), (132, 136, 140), (164, 138, 104), (126, 92, 78), (142, 146, 138)]
    for x, w, h, k, s, t in ((-300, 190, 172, 3, 'BANCO', (36, 60, 92)), (-110, 210, 150, 0, 'DISCOS', (84, 40, 84)), (100, 200, 176, 2, 'GALERIA', (42, 62, 70)), (300, 230, 146, 4, 'HELADOS', (170, 84, 96)),
            (900, 190, 176, 1, 'LOTERIA', (40, 92, 62)), (1090, 220, 142, 6, 'CASA DE TE', (104, 66, 42)), (1310, 190, 168, 5, 'LANAS', (128, 54, 60)), (1770, 260, 152, 0, 'CINE', (120, 34, 40)),
            (2580, 190, 150, 3, 'OPTICA', (40, 88, 106)), (2980, 200, 170, 1, 'LIBROS', (58, 72, 40)), (3180, 180, 148, 4, None, None), (3360, 180, 172, 2, None, None)): bloque(x, w, h, local(w, h, MU[k], s, t))
    # el cine: la marquesina que sale sobre la vereda y los afiches
    corta(1780); mq = tex(220, 24, lambda r, d: (r(0, 0, 220, 24, (120, 34, 40)), r(4, 4, 212, 16, (226, 220, 198)), [r(a, 1, 2, 2, (250, 224, 150)) for a in range(3, 218, 8)], letrero(r, 'HOY NO HAY FUNCION', 34, 8, (40, 34, 40)))); caja(1790, G - 100, 220, 24, 74, 124, (110, 30, 36), f=mq, m=(.05, .1, 1, .3))
    # ----- la relojería: el local entero, con la vidriera prendida
    corta(2780); RW, RH = 210, 164; RE = (150, 146, 134)
    def relojeria(r, d):
        r(0, 0, RW, RH, RE); r(0, 0, RW, 5, osc(RE, 1.2)); r(0, 5, RW, 3, osc(RE, .55)); manchas(r, RW, RH, RE); [ventana(r, x, 16, 26, 44, RE, balcon=True) for x in (24, 92, 160)]; r(0, RH - 9, RW, 9, osc(RE, .5))
        cartel(r, 'RELOJERIA', 6, RH - 96, RW - 12, 20, (30, 40, 58), (230, 206, 150), 2); r(8, RH - 74, 130, 68, (52, 38, 30)); r(12, RH - 70, 122, 60, (214, 168, 100)); r(12, RH - 28, 122, 18, (120, 60, 52)); r(12, RH - 50, 122, 2, (110, 76, 50)) # la vidriera: el estante y el paño
        for i, (x, y, q) in enumerate(((22, RH - 62, 8), (44, RH - 60, 6), (112, RH - 61, 8), (24, RH - 38, 7), (118, RH - 38, 6), (128, RH - 58, 4))):
            d.ellipse((x - q, y - q, x + q, y + q), fill=(70, 46, 30)); d.ellipse((x - q + 2, y - q + 2, x + q - 2, y + q - 2), fill=(240, 234, 216)); d.line((x, y, x + (q - 4), y), fill=(30, 26, 26)); d.line((x, y, x - (q - 3), y - 1), fill=(30, 26, 26)) # todos en menos cuarto
        for x in range(18, 130, 9): r(x, RH - 22 + x % 3, 5, 3, (220, 190, 110)); r(x + 1, RH - 21 + x % 3, 2, 1, (60, 50, 40))
        r(148, RH - 76, 50, 70, (40, 30, 26)); r(152, RH - 72, 42, 66, (24, 28, 36)); r(172, RH - 72, 2, 66, (60, 44, 34)); r(166, RH - 40, 4, 8, ORO)
    T = tex(RW, RH, relojeria, .035); bloque(2770, RW, RH, T); grupo('vidrieras'); panel((2782, G - 73, 123), (122, 0, 0), (0, 60, 0), (0, 0, -1), T, (.42, .2, 1, .1), (12, RH - 70, 122, 60))
    for n, s in (('reloj47', '2:47'), ('reloj48', '2:48')): grupo(n); caja(2816, G - 57, 56, 29, 116, 122, (26, 24, 28), f=tex(56, 29, lambda r, d: (r(0, 0, 56, 29, (26, 24, 28)), r(2, 2, 52, 25, (14, 8, 10)), digital(r, s, 5, 6, (255, 74, 52), (44, 14, 14))), 0), m=(1.1, .1, 1, 0))
    # ----- las bocacalles: la Peatonal y la otra
    lejos = tex(300, 120, lambda r, d: [(r(a, 120 - h, w, h, k), [r(a + 3 + i * 9, 120 - h + 5 + j * 11, 5, 6, (34, 40, 52)) for i in range(int((w - 4) // 9)) for j in range(int((h - 6) // 11))]) for a, w, h, k in ((0, 62, 60, (84, 82, 84)), (58, 40, 78, (94, 92, 92)), (96, 70, 46, (78, 74, 72)), (160, 52, 84, (88, 86, 92)), (208, 48, 54, (80, 74, 70)), (252, 48, 70, (96, 90, 84)))], .04)
    PE = (150, 132, 116); lp = tex(240, 200, lambda r, d: (r(0, 0, 240, 200, PE), [r(a, b, 23, 11, osc(PE, azar(.86, 1.08))) for b in range(0, 200, 12) for a in range(-(b // 12 % 2) * 12, 240, 24)], [r(0, b, 240, 5, (108, 62, 52)) for b in (0, 66, 132)], [r(azar(0, 200), azar(0, 196), azar(10, 40), 2, (74, 80, 90)) for _ in range(14)], [r(azar(0, 236), azar(0, 198), 4, 2, elige([(150, 118, 62), (122, 86, 48)])) for _ in range(40)]))
    for a, b, pea in ((530, 900, 1), (1500, 1770, 0)):
        corta(a); w = b - a
        if pea: tile(lp, a, b, 124, 905, G - 3.4, (0, .5, 1, .3))
        else: panel((a, G - .6, 905), (w, 0, 0), (0, 0, -835), (0, -1, 0), AS[0], MOJA, (0, 0, w, 150)); panel((a, G - 1.2, 122), (w, 0, 0), (0, 0, -26), (0, -1, 0), tex(w, 26, lambda r, d: [r(q, 0, 11, 26, (150, 148, 140)) for q in range(6, w, 24)], .1), (0, .3, 1, .2))
        [panel((q, G - 104, 900), (300, 0, 0), (0, 104, 0), (0, 0, -1), lejos, (0, 0, 1, .2), (0, 16, 300, 104)) for q in range(a - 420, b + 420, 300)]
        for s, q in ((1, a), (-1, b)):
            for i in range(3): h = (112, 92, 78)[i]; panel((q, G - h, 214 + i * 130 if s > 0 else 344 + i * 130), (0, 0, 130 * s), (0, h, 0), (s, 0, 0), MED, (0, 0, 1, .3), (0, 0, 130, h))
    corta(560) # la Peatonal: los plátanos en dos filas, los globos, el kiosco y las mesas
    AR = [copa(150, 170, k) for k in ((70, 84, 44), (92, 88, 42), (60, 76, 46))]
    for i, (x, z, e) in enumerate(((575, 300, .9), (862, 330, .92), (590, 460, .86), (850, 500, .9), (610, 640, .8), (836, 660, .82))): planta(AR[i % 3], x, z, e, (0, .1, 1, .15))
    for x, z in ((618, 190), (812, 250), (640, 400), (800, 470)): tubo((x, G - 62, z), (x, G - 3, z), 1.3, (44, 48, 54)); torre(x, z, G - 72, G - 62, 5, 5, (236, 226, 196), 8, m=(.25, .1, 1, 0))
    ki = tex(70, 66, lambda r, d: (r(0, 0, 70, 66, (52, 92, 70)), r(0, 0, 70, 9, (36, 64, 50)), letrero(r, 'DIARIOS', 12, 1, (232, 222, 190)), r(4, 14, 62, 34, (30, 34, 38)), [r(6 + i * 10, 16 + j * 11, 8, 9, elige([(206, 200, 186), (170, 60, 52), (70, 110, 150), (200, 160, 70)])) for i in range(6) for j in range(3)], r(0, 48, 70, 3, (36, 64, 50)))); caja(538, G - 69, 70, 66, 140, 182, (52, 92, 70), f=ki, m=(0, .15, 1, .3)); caja(532, G - 73, 82, 4, 130, 188, (36, 64, 50))
    for x, z, k in ((742, 210, (150, 46, 44)), (806, 172, (206, 196, 170)), (700, 300, (150, 46, 44))):
        torre(x, z, G - 24, G - 22, 13, 13, (190, 186, 176), 10); tubo((x, G - 66, z), (x, G - 3, z), 1, (150, 150, 150)); torre(x, z, G - 78, G - 62, 1, 27, k, 8, False, None, (0, .1, 1, .2))
        for s in (-1, 1): caja(x + s * 21 - 6, G - 16, 12, 2, z - 6, z + 6, (110, 78, 52)); caja(x + s * 26 - 1, G - 32, 2, 17, z - 6, z + 6, (110, 78, 52)); [tubo((x + s * 21 + q, G - 15, z), (x + s * 21 + q, G - 3, z), .8, (60, 60, 64)) for q in (-5, 5)]
    for x in range(600, 860, 42): torre(x, 118, G - 15, G - 3, 2.6, 3, (72, 74, 80), 6)
    # ----- la plazoleta: el murito, la fuente seca, los bancos, y árboles bajos al fondo para que se vea el cielo
    corta(2030); pl = tex(240, 200, lambda r, d: (r(0, 0, 240, 200, (132, 128, 120)), [r(a, b, 19, 19, osc((132, 128, 120), azar(.86, 1.1))) for a in range(0, 240, 20) for b in range(0, 200, 20)], [r(azar(0, 200), azar(0, 196), azar(10, 40), 2, (70, 78, 90)) for _ in range(18)])); tile(pl, 2030, 2580, 124, 765, G - 3.4, (0, .45, 1, .3))
    [panel((q, G - 96, 760), (300, 0, 0), (0, 96, 0), (0, 0, -1), lejos, (0, 0, 1, .2), (0, 24, 300, 96)) for q in range(1690, 2890, 300)]; panel((2030, G - 120, 214), (0, 0, 300), (0, 120, 0), (1, 0, 0), MED, (0, 0, 1, .3), (0, 0, 150, 120)); panel((2580, G - 120, 514), (0, 0, -300), (0, 120, 0), (-1, 0, 0), MED, (0, 0, 1, .3), (0, 0, 150, 120))
    mur = tex(150, 20, lambda r, d: (r(0, 0, 150, 20, (118, 108, 96)), r(0, 0, 150, 4, (152, 144, 130)), [r(a + (b % 2) * 9, 5 + b * 5, 17, 4, osc((118, 108, 96), azar(.84, 1.12))) for b in range(3) for a in range(-9, 150, 18)]), .05)
    for x in (2040, 2430): caja(x, G - 23, 140, 20, 130, 142, (118, 108, 96), f=mur, fs=(0, 0, 140, 20), m=(0, .1, 1, .4))
    torre(2305, 230, G - 18, G - 3, 62, 64, (150, 142, 128), 16, True); torre(2305, 230, G - 18.6, G - 18, 54, 54, (62, 70, 74), 16); torre(2305, 230, G - 52, G - 18, 6, 9, (158, 150, 136), 8); torre(2305, 230, G - 58, G - 52, 24, 9, (158, 150, 136), 12)
    for x, z in ((2090, 180), (2470, 190), (2170, 260)): caja(x, G - 16, 54, 3, z, z + 14, NOGAL); caja(x, G - 31, 54, 9, z + 14, z + 16, NOGAL); [caja(x + q, G - 14, 3, 11, z, z + 14, (60, 62, 66)) for q in (4, 47)]
    MA = copa(110, 104, (64, 82, 48), .4); [planta(MA, x, z, e, (0, .1, 1, .15)) for x, z, e in ((2060, 330, 1), (2180, 420, 1.1), (2420, 410, 1.05), (2550, 330, 1))]
    # ----- la vereda: árboles, faroles, cables y autos cruzados
    for i, x in enumerate((-190, 60, 330, 980, 1240, 1440, 1960, 2700, 3090, 3300)): corta(x); planta(AR[i % 3], x, 60, azar(.8, .92), (0, .1, 1, .15))
    P = (-120, 200, 470, 950, 1360, 1790, 2060, 2560, 3040, 3420)
    for x in P: corta(x); poste(x, 76, 124, x in LUCES_E)
    for a, b in zip(P, P[1:]):
        if a not in (470, 2060): corta(a); cable((a, G - 120, 78), (b, G - 120, 78))
    for x, z, k, g, ru in ((130, 30, (146, 150, 154), .3, 1), (420, 28, (138, 52, 46), 0, 0), (1130, 30, (62, 80, 112), -.25, 1), (1880, 32, (190, 186, 172), .05, 0), (2680, 30, (74, 96, 78), .4, 1), (3230, 30, (120, 116, 124), 0, 0)): corta(x); auto(x, z, k, roto=bool(ru), giro=g, m=(0, .4, 1, .3))
    # la mochila del soldado, donde quedan balas
    corta(2100); caja(2092, G - 21, 20, 18, 34, 46, (76, 86, 54), m=(0, .05, 1, .5)); caja(2094, G - 12, 16, 9, 31, 34, (64, 72, 46)); caja(2092, G - 24, 20, 4, 33, 47, (92, 102, 68)); caja(2114, G - 5, 22, 5, 30, 40, (62, 70, 44))
    F = [((x, G - 112, 50), 20000) for x in LUCES_E] + [((2843, G - 44, 100), 16000)]
    guarda('encuentro', [('', (44, 60, 40), F, None, True)], 2048, 2048, lambda k, p: .34 if p[:, 2].min() < 300 else .2, MUESTRAS)
LUCES_E = (200, 950, 1790, 2560, 3040)
if __name__ == '__main__': encuentro()
