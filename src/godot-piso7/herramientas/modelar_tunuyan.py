"""Los dos lugares de Tunuyán, la misión que aparece si se agarró el mapa de los vecinos: el camino a caballo (campo y pueblo, en seis tramos de 480 que
scripts/pueblo.gd pone uno atrás del otro, más la llegada a la casa y lo que hay que saltar) y la casa de adobe donde se pasa la noche, con su patio.
   MUESTRAS=48 python herramientas/modelar_tunuyan.py pueblo | casa      después: aligera.py y armar_malla.gd -- NOMBRE
No copia un lugar real. De frente se mira al oeste, así que atrás está la cordillera. La acequia está seca. Las x son las de scripts/pueblo.gd y scripts/casa.gd."""
import sys
from modelar_viaje import *
from modelar_cap6 import ladrillos

TI, PASTO_S, ADOBE, CAL, PALO, TEJA = (134, 108, 80), (122, 114, 66), (166, 128, 92), (214, 204, 180), (104, 78, 54), (156, 84, 58)
LETRAS['1'] = '00100 01100 00100 00100 00100 00100 01110'.split(); LETRAS['3'] = '11110 00001 00001 01110 00001 00001 11110'.split(); LETRAS['W'] = '10001 10001 10001 10101 10101 11011 10001'.split(); LETRAS['.'] = '0 0 0 0 0 0 1'.split()


# ---------- lo que se repite en los dos ----------
def suelo_de_tierra():
    def camino(r, d):
        r(0, 0, 480, 140, TI); [r(azar(0, 470), azar(0, 138), azar(4, 34), azar(1, 3), osc(TI, azar(.84, 1.12))) for _ in range(360)]
        for y in (30, 38, 84, 93): [r(x, y + math.sin(x * .02) * 2, 9, 4, osc(TI, azar(.76, .86))) for x in range(0, 480, 8)] # las huellas
        [r(azar(0, 474), azar(0, 138), azar(2, 5), 2, osc((150, 140, 126), azar(.7, 1.1))) for _ in range(46)] # piedras
        for _ in range(26): x, y = azar(0, 470), azar(104, 138); [r(x + q * 2, y - azar(1, 4), 1, 4, osc(PASTO_S, azar(.7, 1.2))) for q in range(4)]
    C = [tex(480, 140, camino) for _ in range(2)]
    def yuyo(r, d): r(0, 0, 480, 110, osc(PASTO_S, .84)); [r(azar(0, 474), azar(0, 110), azar(2, 12), 1, osc(elige([PASTO_S, TI, (96, 104, 58)]), azar(.7, 1.16))) for _ in range(900)]
    Y = tex(480, 110, yuyo)
    def seca(r, d): r(0, 0, 480, 24, (118, 98, 76)); [d.line([(x, 0), (x + azar(-9, 9), 12), (x + azar(-9, 9), 24)], fill=(74, 58, 46)) for x in np.arange(4, 480, 13)]; [d.line([(azar(0, 470), y), (azar(0, 470), y + 1)], fill=(80, 64, 50)) for y in (8, 16) for _ in range(5)] # el fondo de la acequia: barro partido
    return C, Y, tex(480, 24, seca)
def suelo(x, w, i, T, z1=76):
    C, Y, S = T
    for z, l, yy in ((-64, 140, 0), (-174, 110, 20)): panel((x, G, z + l), (w, 0, 0), (0, 0, -l), (0, -1, 0), C[(i + (z < -100)) % 2], (0, .05, 1, .4), (0, yy, w, l))
    panel((x, G + 9, 100), (w, 0, 0), (0, 0, -24), (0, -1, 0), S, (0, 0, 1, .4), (0, 0, w, 24)); plano((x, G, 100), (w, 0, 0), (0, 9, 0), (0, 0, -1), (92, 74, 56))
    panel((x, G, 210), (w, 0, 0), (0, 0, -110), (0, -1, 0), Y, (0, 0, 1, .3), (0, 0, w, 110)); panel((x, G, 430), (w, 0, 0), (0, 0, -220), (0, -1, 0), Y, (0, 0, 1, .2), (0, 0, w, 110)); plano((x, G, 1000), (w, 0, 0), (0, 0, -570), (0, -1, 0), osc(PASTO_S, .8), (0, 0, 1, 0))
def alamo():
    """Un álamo criollo: angosto, con las ramas pegadas al tronco y la luz de un costado."""
    def p(r, d):
        r(15, 150, 4, 40, (92, 78, 62)); K = ((62, 78, 40), (84, 98, 48), (112, 120, 56), (150, 144, 66))
        for _ in range(720):
            y = azar(3, 164); m = 13.5 * min(1, (y / 46) ** .7) * (1 if y < 128 else 1 - (y - 128) / 60); a = azar(-1, 1); x = 17 + a * m
            r(x, y, azar(1, 3), azar(3, 8), osc(K[0 if a > .45 else 1 if a > -.1 else 2 if azar(0, 1) < .8 else 3], azar(.84, 1.14))) # las ramas van para arriba
    return tex(34, 190, p, .05)
def alambrado(w, z, y=0): return tex(w, 36, lambda r, d: ([(r(a, 0, 4, 36, PALO), r(a, 0, 1, 36, osc(PALO, 1.3))) for a in range(4, w, 60)], [r(0, q, w, 1, (118, 116, 112)) for q in (4, 14, 24)]), 0)
def vinia(w):
    """Una hilera de viña: los palos, el alambre y las hojas, medio secas."""
    return tex(w, 44, lambda r, d: ([r(a, 4, 3, 40, osc(PALO, .9)) for a in range(6, w, 48)], [r(a + math.sin(b) * 2, 44 - b * 2, 3, 2, (70, 54, 42)) for a in range(24, w, 24) for b in range(12)], [d.ellipse((x - n, y - n * .7, x + n, y + n * .7), fill=osc(elige([(94, 108, 52), (126, 116, 54), (146, 116, 58)]), azar(.7, 1.15))) for x, y, n in ((azar(4, w - 4), azar(6, 25), azar(3, 7)) for _ in range(w))]), .04)
def tejas(w, h=30): return tex(w, h, lambda r, d: (r(0, 0, w, h, TEJA), [r(0, y, w, 1, osc(TEJA, .62)) for y in range(5, h, 6)], [r(a + (y // 6 % 2) * 3, y, 1, 5, osc(TEJA, .74)) for y in range(0, h, 6) for a in range(0, w, 6)], [r(azar(0, w), azar(0, h), 5, 4, osc(TEJA, azar(.8, 1.24))) for _ in range(w // 4)]), .05)
def adobe(w, h, cal=.75, zocalo=True):
    """Una pared de adobe encalada, con los ladrillos a la vista donde se cayó el revoque."""
    def p(r, d):
        r(0, 0, w, h, CAL); [r(azar(0, w), azar(0, h), azar(8, 40), azar(3, 9), osc(CAL, azar(.92, 1.05))) for _ in range(w * h // 420)]
        for _ in range(max(1, int(w / 60 * (1 - cal) * 6))):
            x, y = azar(-6, w - 16), azar(h * .2, h - 12); n, m = int(azar(2, 5)), int(azar(1, 5)); [r(x + a * 13 + (b % 2) * 6 + azar(-1, 1), y + b * 7, 12, 6, osc(ADOBE, azar(.82, 1.1))) for b in range(m) for a in range(n)]
        for _ in range(w // 22): q = azar(0, w); [r(q + azar(-1, 1), i * 4, azar(1, 3), 4, osc(CAL, .85)) for i in range(int(azar(3, 13)))]
        if zocalo: r(0, h - 16, w, 16, (104, 116, 128)); r(0, h - 17, w, 1, osc(CAL, .7)); [r(azar(0, w), h - azar(2, 15), azar(6, 22), 2, osc((104, 116, 128), azar(.76, 1.1))) for _ in range(w // 10)]
    return tex(w, h, p, .04)
def frente(x, z=110):
    """La casa de los vecinos en Tunuyán, de afuera: 250 de largo, con la galería de palos y la puerta en x + 60. Devuelve dónde está la puerta."""
    w, h = 250, 80; T = adobe(w, h, .7); panel((x, G - h, z), (w, 0, 0), (0, h, 0), (0, 0, -1), T, (0, 0, 1, .5)); plano((x, G - h, z + 90), (0, 0, -90), (0, h, 0), (-1, 0, 0), osc(CAL, .84)); plano((x + w, G - h, z), (0, 0, 90), (0, h, 0), (1, 0, 0), osc(CAL, .8))
    pu = tex(32, 60, lambda r, d: (r(0, 0, 32, 60, osc(PALO, .55)), r(2, 2, 28, 58, (92, 62, 40)), [r(q, 2, 1, 58, (62, 42, 28)) for q in range(2, 30, 6)], r(2, 14, 28, 2, (66, 46, 32)), r(2, 44, 28, 2, (66, 46, 32)), r(24, 32, 3, 3, (190, 168, 110)))); panel((x + 44, G - 60, z - .7), (32, 0, 0), (0, 60, 0), (0, 0, -1), pu, (0, .05, 1, .3))
    ve = tex(34, 32, lambda r, d: (r(0, 0, 34, 32, (84, 96, 84)), r(2, 2, 30, 28, (40, 46, 54)), r(2, 2, 10, 28, (102, 118, 102)), r(22, 2, 10, 28, (102, 118, 102)), [r(a, y, 10, 1, (72, 84, 74)) for a in (2, 22) for y in range(4, 30, 4)], r(16, 2, 1, 28, (84, 96, 84)))); [panel((x + q, G - 60, z - .7), (34, 0, 0), (0, 32, 0), (0, 0, -1), ve, (0, .1, 1, .2)) for q in (115, 189)]
    te = tejas(w + 20, 34); cara((x - 10, G - h - 40, z + 50), (x + w + 10, G - h - 40, z + 50), (x - 10, G - h + 4, z - 44), (x + w + 10, G - h + 4, z - 44), (0, -.86, -.5), te, (0, 0, 1, .5)); plano((x - 10, G - h + 4, z - 44), (w + 20, 0, 0), (0, 4, 0), (0, 0, -1), osc(PALO, .7))
    [torre(q, z - 40, G - h + 4, G, 2.4, 3, PALO, 6, False) for q in (x + 4, x + 96, x + 172, x + w - 4)]; torre(x + 214, z + 40, G - h - 62, G - h - 26, 7, 8, osc(CAL, .8), 4); plano((x, G - .4, z), (w, 0, 0), (0, 0, -44), (0, -1, 0), (148, 122, 98), (0, .1, 1, .3))
    caja(x + 122, G - 15, 44, 3, z - 18, z - 6, PALO); [caja(x + q, G - 12, 3, 12, z - 17, z - 7, osc(PALO, .8)) for q in (125, 160)]
    for q, k in ((100, (176, 88, 62)), (180, (150, 74, 54)), (236, (176, 88, 62))): torre(x + q, z - 14, G - 11, G, 6, 4.4, k, 8); planta(tex(20, 18, lambda r, d: [r(azar(2, 18), azar(2, 17), 1, azar(3, 9), osc((112, 104, 56), azar(.7, 1.2))) for _ in range(24)], .04), x + q, z - 14.5, 1, (0, 0, 1, .1))
    return x + 60


# ---------- el camino ----------
LARGO_T = 7 * 480
def pueblo():
    nuevo(1412); T = suelo_de_tierra(); AL = [alamo() for _ in range(2)]; AR = [copa(130, 150, k) for k in ((92, 96, 48), (110, 100, 50), (84, 92, 46))]; VI = vinia(480); AB = alambrado(480, 0); PIV = {}
    for i in range(7): grupo(f'tramo{i}'); suelo(i * 480, 480, i, T)
    N0 = [len(GRUPOS[f'tramo{i}']) for i in range(7)]; X = lambda i: i * 480
    # 0: las viñas, con la cortina de álamos atrás
    grupo('tramo0'); panel((0, G - 38, 104), (480, 0, 0), (0, 36, 0), (0, 0, -1), AB, (0, 0, 1, .2)); [panel((0, G - 44, z), (480, 0, 0), (0, 44, 0), (0, -.3, -.95), VI, (0, 0, 1, .2)) for z in (150, 196, 250, 320)]; [planta(AL[i % 2], x, 470, azar(.85, 1.1)) for i, x in enumerate(range(14, 480, 34))]
    # 1: los frutales y un molino parado
    grupo('tramo1'); panel((480, G - 38, 104), (480, 0, 0), (0, 36, 0), (0, 0, -1), AB, (0, 0, 1, .2)); fr = [copa(70, 66, k, .5) for k in ((96, 108, 52), (128, 112, 54))]; [planta(fr[(a + b) % 2], 480 + 40 + a * 80 + b * 26, z, 1.05 - b * .06) for b, z in enumerate((170, 240, 330)) for a in range(6)]
    mx, mz = 480 + 330, 210; [tubo((mx + a, G, mz + b), (mx, G - 128, mz), 1.2, (128, 126, 120)) for a in (-15, 15) for b in (-9, 9)]; [tubo((mx - 15 + q * 3.4, G - q * 28, mz - 9), (mx + 15 - q * 3.4, G - q * 28, mz - 9), .8, (128, 126, 120)) for q in range(1, 4)]
    ru = tex(60, 60, lambda r, d: ([d.polygon([(30, 30), (30 + math.cos(a) * 29, 30 + math.sin(a) * 29), (30 + math.cos(a + .26) * 29, 30 + math.sin(a + .26) * 29)], fill=osc((176, 176, 170), azar(.7, 1.1))) for a in np.arange(0, 6.2, .52) if a < 4 or a > 4.9], d.ellipse((26, 26, 34, 34), fill=(90, 88, 84))), .03); panel((mx - 28, G - 156, mz - 12), (56, 0, 0), (0, 56, 0), (0, 0, -1), ru, (0, .1, 1, .2)); panel((mx + 2, G - 134, mz + 8), (44, 0, 0), (0, 14, 0), (0, 0, -1), tex(44, 14, lambda r, d: (r(0, 6, 20, 2, (128, 126, 120)), d.polygon([(18, 7), (43, 0), (43, 13)], fill=(150, 62, 50)))), (0, .1, 1, .2))
    torre(480 + 420, 220, G - 34, G, 26, 26, (150, 146, 136), 14); torre(480 + 420, 220, G - 34.5, G - 34, 23, 23, (72, 62, 50), 14) # el tanque australiano, vacío
    # 2: las primeras casas
    def casita(x, w, h, z, cal, s=None, verja=False, prende=False):
        A = adobe(w, h, cal); panel((x, G - h, z), (w, 0, 0), (0, h, 0), (0, 0, -1), A, (0, 0, 1, .5)); plano((x + w, G - h, z), (0, 0, 100), (0, h, 0), (1, 0, 0), osc(CAL, .8)); plano((x, G - h, z + 100), (0, 0, -100), (0, h, 0), (-1, 0, 0), osc(CAL, .82))
        n = max(2, w // 44); pu = int(azar(0, n))
        for i in range(n):
            a = x + (i + .5) * w / n; ab = azar(0, 1) < .45
            if i == pu: panel((a - 13, G - 56, z - .6), (26, 0, 0), (0, 56, 0), (0, 0, -1), tex(26, 56, lambda r, d: (r(0, 0, 26, 56, osc(PALO, .6)), r(2, 2, 22, 54, (22, 20, 22) if ab else (86, 104, 112)), r(2, 2, 7, 54, (86, 104, 112)), r(17, 30, 2, 3, (200, 180, 120)))), (0, .05, 1, .3))
            else: panel((a - 12, G - 54, z - .6), (24, 0, 0), (0, 28, 0), (0, 0, -1), tex(24, 28, lambda r, d: (r(0, 0, 24, 28, (92, 84, 72)), r(2, 2, 20, 24, (36, 42, 50)), [r(q, 2, 1, 24, (24, 24, 28)) for q in range(5, 22, 4)], r(2, 2, 20, int(azar(0, 20)), (132, 120, 98)))), (0, .1, 1, .2))
        t = tejas(w + 12); cara((x - 6, G - h - 26, z + 46), (x + w + 6, G - h - 26, z + 46), (x - 6, G - h + 3, z - 9), (x + w + 6, G - h + 3, z - 9), (0, -.88, -.46), t, (0, 0, 1, .5))
        if s: q = largo(s, 2) + 16; panel((x + (w - q) / 2, G - h + 6, z - 1.6), (q, 0, 0), (0, 18, 0), (0, 0, -1), tex(q, 18, lambda r, d: (r(0, 0, q, 18, (188, 178, 150)), r(1, 1, q - 2, 16, (66, 88, 72)), letrero(r, s, 8, 2, (232, 222, 190), 2), [r(azar(0, q), azar(0, 17), azar(2, 9), 1, (140, 128, 104)) for _ in range(12)])), (0, .1, 1, .3))
    grupo('tramo2'); casita(X(2) + 16, 130, 66, 122, .8); casita(X(2) + 176, 108, 58, 140, .4); casita(X(2) + 316, 146, 70, 118, .65); planta(AR[0], X(2) + 158, 116, .9); planta(AL[0], X(2) + 300, 230, 1.); planta(AR[2], X(2) + 90, 330, 1.1)
    # 3: el almacén y la verdulería, con los cajones tirados
    grupo('tramo3'); casita(X(3) + 20, 200, 82, 120, .75, 'ALMACEN'); casita(X(3) + 262, 180, 72, 126, .6, 'VERDULERIA'); planta(AR[1], X(3) + 244, 104, .84)
    caj = tex(30, 16, lambda r, d: (r(0, 0, 30, 16, (110, 84, 56)), [r(0, y, 30, 4, (166, 130, 88)) for y in (0, 6, 12)], [r(a, 0, 3, 16, (130, 100, 66)) for a in (0, 27)]))
    for q, z, y in ((292, 100, 0), (326, 102, 0), (304, 101, 16), (372, 96, 0), (410, 88, 0)): caja(X(3) + q, G - 16 - y, 30, 16, z, z + 18, (150, 116, 78), f=caj)
    [torre(X(3) + azar(290, 440), azar(66, 88), G - 4, G, 2.4, 2, elige([(158, 60, 40), (178, 122, 50), (96, 104, 54)]), 5) for _ in range(16)]; tubo((X(3) + 40, G - 62, 70), (X(3) + 40, G, 70), 1.6, (190, 188, 180)); caja(X(3) + 28, G - 82, 24, 22, 68, 72, (54, 90, 150), f=tex(24, 22, lambda r, d: (r(0, 0, 24, 22, (54, 90, 150)), r(2, 9, 20, 3, (232, 232, 224)), d.ellipse((7, 5, 16, 16), fill=(234, 200, 90)))))
    # 4: la plaza, con la capilla
    grupo('tramo4'); q = X(4) + 176; cp = tex(120, 130, lambda r, d: (d.polygon([(0, 60), (60, 14), (119, 60), (119, 129), (0, 129)], fill=CAL), r(42, 0, 36, 60, osc(CAL, 1.04)), d.pieslice((50, 8, 69, 27), 180, 360, fill=(48, 44, 48)), r(50, 17, 20, 22, (48, 44, 48)), d.polygon([(55, 24), (64, 24), (68, 36), (51, 36)], fill=(146, 118, 62)), d.line([(0, 60), (42, 28)], fill=TEJA, width=4), d.line([(119, 60), (78, 28)], fill=TEJA, width=4), d.pieslice((44, 76, 75, 108), 180, 360, fill=osc(PALO, .6)), r(44, 92, 32, 38, (96, 66, 44)), r(59, 78, 2, 52, (60, 42, 30)), [r(azar(0, 116), azar(62, 126), azar(3, 14), 3, osc(CAL, azar(.86, .96))) for _ in range(34)], r(0, 118, 120, 12, osc(CAL, .74)))); panel((q, G - 130, 260), (120, 0, 0), (0, 130, 0), (0, 0, -1), cp, (0, 0, 1, .5)); tubo((q + 60, G - 148, 260), (q + 60, G - 130, 260), .9, (60, 58, 56)); tubo((q + 54, G - 142, 260), (q + 66, G - 142, 260), .9, (60, 58, 56)); plano((q + 120, G - 74, 260), (0, 0, 130), (0, 74, 0), (1, 0, 0), osc(CAL, .8))
    [planta(AR[i % 3], X(4) + x, z, e) for i, (x, z, e) in enumerate(((40, 150, 1), (120, 230, .9), (360, 230, .95), (440, 150, 1.05), (330, 340, .9)))]; [(caja(X(4) + x, G - 15, 54, 3, 134, 146, PALO), caja(X(4) + x, G - 30, 54, 10, 146, 148, PALO), [caja(X(4) + x + a, G - 12, 3, 12, 134, 147, (70, 70, 72)) for a in (4, 47)]) for x in (90, 338)]
    torre(X(4) + 236, 170, G - 12, G, 34, 36, (168, 158, 138), 14); torre(X(4) + 236, 170, G - 12.5, G - 12, 29, 29, (120, 100, 78), 14); torre(X(4) + 236, 170, G - 44, G - 12, 4, 6, (178, 168, 148), 8); torre(X(4) + 236, 170, G - 49, G - 44, 15, 5, (178, 168, 148), 10) # la fuente, seca
    # 5: la salida: el corralón, un baldío y otra vez el campo
    grupo('tramo5'); casita(X(5) + 14, 116, 60, 128, .3); la = ladrillos(150, 54, (150, 88, 66), 8); panel((X(5) + 150, G - 54, 116), (150, 0, 0), (0, 54, 0), (0, 0, -1), la, (0, 0, 1, .5)); panel((X(5) + 300, G - 38, 108), (180, 0, 0), (0, 36, 0), (0, 0, -1), AB, (0, 0, 1, .2), (0, 0, 180, 36)); [panel((X(5) + 300, G - 44, z), (180, 0, 0), (0, 44, 0), (0, -.3, -.95), VI, (0, 0, 1, .2), (0, 0, 180, 44)) for z in (160, 214, 280)]; planta(AR[1], X(5) + 224, 200, 1.1); [planta(AL[i % 2], X(5) + x, 440, azar(.9, 1.1)) for i, x in enumerate(range(310, 480, 34))]
    # 6: la casa
    grupo('tramo6'); frente(X(6) + 150); panel((X(6), G - 38, 104), (130, 0, 0), (0, 36, 0), (0, 0, -1), AB, (0, 0, 1, .2), (0, 0, 130, 36)); [planta(AL[i % 2], X(6) + x, 420, azar(.9, 1.1)) for i, x in enumerate(range(20, 480, 36))]; planta(AR[0], X(6) + 440, 150, 1.05); [panel((X(6), G - 44, z), (140, 0, 0), (0, 44, 0), (0, -.3, -.95), VI, (0, 0, 1, .2), (0, 0, 140, 44)) for z in (160, 230)]
    for i, l in enumerate(((), (), (60, 420), (250,), (30, 470), (290,), ())): # los postes de la luz
        for a in l: torre(X(i) + a, 104, G - 134, G, 1.6, 2.4, PALO, 6, False); caja(X(i) + a - 14, G - 128, 28, 3, 103, 106, PALO); [torre(X(i) + a + q, 104.5, G - 133, G - 128, 1.2, 1.2, (206, 206, 200), 5) for q in (-11, 11)]
    # ----- lo que quedó tirado en el camino, cada cosa con el medio en x = 4000, 4400...
    quien = lambda n, x: (grupo(n), PIV.update({n: (x, 0, 0)}))
    quien('tronco', 4000); TR = liso((108, 88, 66))
    for i in range(6): a, b = i / 6 * math.tau, (i + 1) / 6 * math.tau; Q = lambda q, z, r_: (4000 + math.cos(q) * r_, G - 9 + math.sin(q) * r_, z); cara(Q(a, 40, 8), Q(a, -40, 9), Q(b, 40, 8), Q(b, -40, 9), (math.cos((a + b) / 2), math.sin((a + b) / 2), 0), TR, (0, 0, 1, .5), (0, 0, 16, 16))
    torre(4000, -40, G - 18, G, 9, 9, (166, 130, 92), 6); panel((3991, G - 18, -40.5), (18, 0, 0), (0, 18, 0), (0, 0, -1), tex(18, 18, lambda r, d: [d.ellipse((q, q, 17 - q, 17 - q), fill=osc((182, 146, 104), 1 - (q % 4) * .12)) for q in range(0, 8, 2)], 0), (0, 0, 1, .4)); planta(tex(60, 44, lambda r, d: ([d.line([(6, 40), (azar(20, 56), azar(2, 34))], fill=(92, 74, 56), width=2) for _ in range(8)], [r(azar(18, 58), azar(2, 36), 4, 3, osc((126, 116, 60), azar(.7, 1.2))) for _ in range(40)]), .03), 4016, 44, 1.)
    quien('fardos', 4400); fa = tex(38, 24, lambda r, d: (r(0, 0, 38, 24, (190, 158, 88)), [r(azar(0, 36), azar(0, 24), azar(2, 8), 1, osc((190, 158, 88), azar(.7, 1.2))) for _ in range(90)], r(10, 0, 1, 24, (110, 84, 50)), r(27, 0, 1, 24, (110, 84, 50)))); [caja(4381, G - 24, 38, 24, z, z + 26, (190, 158, 88), f=fa, s=fa, t=fa, ss=(0, 0, 26, 24), ts=(0, 0, 38, 24)) for z in (-42, -14, 14)]
    quien('cerco', 4800); [caja(4797, G - 34, 6, 34, z, z + 6, PALO) for z in (-46, 40)]; [caja(4798.5, G - y, 3, 5, -46, 46, osc(PALO, 1.24)) for y in (31, 21, 11)]
    quien('carro', 5200); caja(5178, G - 26, 44, 12, -26, 26, (128, 92, 60), f=tex(44, 12, lambda r, d: (r(0, 0, 44, 12, (128, 92, 60)), r(0, 5, 44, 1, (84, 60, 40)), r(0, 0, 44, 1, (166, 124, 84))))); rd = tex(28, 28, lambda r, d: (d.ellipse((0, 0, 27, 27), outline=(84, 62, 44), width=3), [d.line([(14, 14), (14 + math.cos(a) * 12, 14 + math.sin(a) * 12)], fill=(110, 82, 56), width=2) for a in np.arange(0, 6.2, .785)], d.ellipse((10, 10, 17, 17), fill=(70, 66, 64))), 0); [panel((5186, G - 28, z), (28, 0, 0), (0, 28, 0), (0, 0, -1), rd, (0, 0, 1, .3)) for z in (-28, 27)]; tubo((5222, G - 20, -10), (5250, G - 2, -10), 1.6, PALO); tubo((5222, G - 20, 10), (5250, G - 2, 10), 1.6, PALO)
    # ----- los lugares: la ermita, el bebedero y el puesto con su corral
    LA = (152, 84, 62); GRIS = (156, 152, 144)
    quien('ermita', 5600); fe = tex(44, 46, lambda r, d: (d.polygon([(0, 14), (22, 0), (43, 14), (43, 45), (0, 45)], fill=LA), [r(x + (y // 5 % 2) * 4, y, 7, 4, osc(LA, azar(.8, 1.16))) for y in range(16, 45, 5) for x in range(-4, 44, 8)], d.pieslice((8, 12, 35, 39), 180, 360, fill=(34, 26, 28)), r(8, 26, 28, 19, (34, 26, 28)), d.line([(0, 14), (22, 0), (43, 14)], fill=(206, 196, 172), width=2)), 0)
    panel((5578, G - 46, 58), (44, 0, 0), (0, 46, 0), (0, 0, -1), fe, (0, 0, 1, .4)); plano((5578, G - 32, 88), (0, 0, -30), (0, 32, 0), (-1, 0, 0), osc(LA, .8)); plano((5622, G - 32, 58), (0, 0, 30), (0, 32, 0), (1, 0, 0), osc(LA, .8)); [cara((5600 + (0 if l > 0 else -24), G - (47 if l > 0 else 31), 88), (5600 + (24 if l > 0 else 0), G - (31 if l > 0 else 47), 88), (5600 + (0 if l > 0 else -24), G - (47 if l > 0 else 31), 55), (5600 + (24 if l > 0 else 0), G - (31 if l > 0 else 47), 55), (l * .55, -.83, 0), tejas(24, 34), (0, 0, 1, .4)) for l in (-1, 1)]
    vi_ = tex(22, 26, lambda r, d: (r(6, 10, 14, 14, (72, 96, 140)), d.ellipse((2, 4, 10, 12), fill=(206, 160, 124)), r(2, 3, 6, 4, (48, 32, 26)), r(4, 14, 10, 8, (196, 60, 54)), d.ellipse((9, 12, 14, 17), fill=(214, 170, 134))), 0); panel((5589, G - 28, 57.4), (22, 0, 0), (0, 26, 0), (0, 0, -1), vi_, (.03, .1, 1, .2)) # la Difunta, acostada, con el hijo
    [caja(5600 + a, G - 58, 2, 12, 60, 62, (206, 196, 172)) for a in (-1,)]; caja(5595, G - 55, 10, 2, 60, 62, (206, 196, 172)); [caja(5574 + i * 9, G - 22 - i % 2 * 5, 2, 9, 56.5, 57, (186, 44, 44)) for i in range(6) if i not in (2, 3)] # las cintas coloradas
    def botella(x, z, y=0, k=(168, 196, 204)): torre(x, z, G - 9 - y, G - y, 2.6, 2.8, osc(k, azar(.86, 1.1)), 6, True, None, (0, .06, 1, .5)); torre(x, z, G - 12 - y, G - 9 - y, 1, 2.2, osc(k, 1.1), 6); torre(x, z, G - 13.4 - y, G - 12 - y, 1.3, 1.3, elige([(60, 96, 170), (190, 60, 52), (232, 230, 222)]), 6)
    for i in range(44): a = azar(-50, 50); botella(5600 + a, azar(40, 55) if abs(a) < 26 else azar(38, 74), 0, elige([(168, 196, 204), (184, 206, 206), (126, 168, 136)]))
    quien('bebedero', 6000); hor = tex(84, 18, lambda r, d: (r(0, 0, 84, 18, GRIS), r(0, 0, 84, 2, osc(GRIS, 1.18)), [r(azar(0, 80), azar(3, 17), azar(3, 12), 2, osc(GRIS, azar(.76, 1.06))) for _ in range(26)], [r(x, 6, 1, azar(5, 12), (96, 104, 74)) for x in (11, 30, 31, 58, 72)])); caja(5958, G - 18, 84, 18, 48, 70, GRIS, f=hor)
    panel((5961, G - 18.4, 67), (78, 0, 0), (0, 0, -16), (0, -1, 0), tex(78, 16, lambda r, d: (r(0, 0, 78, 16, (46, 66, 70)), [r(azar(0, 70), azar(0, 15), azar(4, 16), 1, (92, 122, 122)) for _ in range(9)], [r(azar(0, 74), azar(0, 15), 3, 2, (74, 92, 54)) for _ in range(7)])), (0, .1, 1, 0)) # tiene agua
    torre(6052, 60, G - 34, G, 2.6, 3.2, (70, 98, 84), 8); torre(6052, 60, G - 38, G - 34, 4, 4, (82, 112, 96), 8); tubo((6052, G - 28, 60), (6040, G - 27, 60), 1.4, (70, 98, 84)); tubo((6052, G - 38, 60), (6070, G - 24, 60), 1.1, (150, 146, 140)) # la bomba de mano
    quien('puesto', 6400); cz = tex(150, 62, lambda r, d: (r(0, 0, 150, 62, (150, 152, 148)), [(r(a, 0, 2, 62, (112, 116, 118)), r(a + 2, 0, 1, 62, (180, 184, 182))) for a in range(0, 150, 6)], [r(azar(0, 140), azar(0, 56), azar(3, 12), azar(4, 22), osc((150, 92, 62), azar(.8, 1.1))) for _ in range(13)], r(54, 12, 40, 50, (74, 52, 38)), [r(a, 14, 1, 48, (52, 36, 28)) for a in range(58, 94, 6)], r(54, 30, 40, 4, (96, 70, 50)), r(110, 18, 22, 18, (92, 72, 52)), r(112, 20, 18, 14, (28, 30, 36))))
    panel((6325, G - 62, 88), (150, 0, 0), (0, 62, 0), (0, 0, -1), cz, (0, 0, 1, .5)); plano((6325, G - 62, 150), (0, 0, -62), (0, 62, 0), (-1, 0, 0), (126, 128, 126)); plano((6475, G - 62, 88), (0, 0, 62), (0, 62, 0), (1, 0, 0), (122, 124, 122)); te_ = tex(162, 70, lambda r, d: (r(0, 0, 162, 70, (166, 168, 164)), [r(a, 0, 2, 70, (128, 132, 132)) for a in range(0, 162, 6)], [r(azar(0, 150), azar(0, 60), azar(6, 20), azar(3, 12), osc((156, 98, 66), azar(.8, 1.1))) for _ in range(16)]))
    cara((6319, G - 66, 154), (6481, G - 66, 154), (6319, G - 62, 82), (6481, G - 62, 82), (0, -1, -.05), te_, (0, 0, 1, .4)); caja(6319, G - 63, 162, 3, 80, 83, PALO); [torre(6330 + q, 96, G - 70, G - 65, 7, 7, (40, 40, 44), 10) for q in (8, 128)] # las gomas viejas que sostienen las chapas
    plano((6325, G - .5, 100), (150, 0, 0), (0, 0, -26), (0, -1, 0), (128, 104, 80), (0, .05, 1, .3)) # la acequia, tapada
    [tubo((6446 + q, G, 70), (6446 + q, G - 68, 82), 1.3, PALO) for q in (0, 13)]; [tubo((6446, G - 8 - i * 9, 71.4 + i * 1.6), (6459, G - 8 - i * 9, 71.4 + i * 1.6), 1, osc(PALO, 1.2)) for i in range(7)] # la escalera
    [torre(6345 + q, 78, G - 26, G, 8.4, 8.4, k, 10) for q, k in ((0, (70, 96, 120)), (19, (140, 72, 50)))]; ab_ = tex(170, 34, lambda r, d: ([(r(a, 0, 5, 34, PALO), r(a, 0, 1, 34, osc(PALO, 1.3))) for a in (0, 55, 110, 165)], [(r(0, y, 170, 4, osc(PALO, 1.14)), r(0, y + 3, 170, 1, osc(PALO, .7))) for y in (3, 14, 25)]), .03); panel((6482, G - 34, 86), (170, 0, 0), (0, 34, 0), (0, 0, -1), ab_, (0, 0, 1, .4))
    grupo('sombra'); PIV['sombra'] = (0, 0, 0); panel((-36, G - .3, 11), (72, 0, 0), (0, 0, -22), (0, -1, 0), tex(72, 22, lambda r, d: (d.ellipse((0, 1, 71, 20), fill=(72, 56, 42)), d.ellipse((8, 5, 63, 16), fill=(56, 44, 34))), 0), (0, 0, 1, 0))
    MOV = tuple(PIV); guarda('pueblo', [('', (-46, 62, 54), [], None, True)], 2048, 2048, lambda k, p: .34 if p[:, 2].min() < 260 else .2, MUESTRAS, MOV, {**{f'tramo{i}': (X(i), 0, 0) for i in range(7)}, **PIV})


# ---------- la casa ----------
VENT = (92, 560) ## la pieza y la cocina
def casa_():
    nuevo(1413); W, ZF = 760, 108; TC = 72; H = int(G) - TC # a la medida de los personajes, como los negocios del Cap. 5: puerta 60, mesada 27, mesa 21, techo 111
    # ----- adentro: una sola pieza grande, el piso de ladrillo y el techo de caña
    grupo('piso'); la = tex(240, 200, lambda r, d: (r(0, 0, 240, 200, (92, 58, 44)), [r(a + 1, b + 1, 22, 10, osc((148, 92, 68), azar(.82, 1.12))) for b in range(0, 200, 12) for a in range(-(b // 12 % 2) * 12, 240, 24)], [r(azar(0, 220), azar(0, 196), azar(8, 30), 2, (112, 78, 60)) for _ in range(26)])); tile(la, 0, W, -120, ZF, m=(0, .12, 1, .4))
    for i in range(4): w = min(200, W - i * 200); panel((i * 200, TC, ZF), (w, 0, 0), (0, H, 0), (0, 0, -1), adobe(200, H, .84), (0, 0, 1, .5), (0, 0, w, H))
    ca = tex(240, 200, lambda r, d: ([r(a, 0, 4, 200, osc((150, 122, 78), azar(.7, 1.1))) for a in range(0, 240, 4)], [(r(0, y, 240, 14, osc(PALO, .7)), r(0, y, 240, 2, osc(PALO, 1.1))) for y in range(20, 200, 60)])); [cara((x, TC, -120), (min(W, x + 240), TC, -120), (x, TC, ZF), (min(W, x + 240), TC, ZF), (0, 1, 0), ca, (0, 0, 1, .3), (0, 0, min(240, W - x), 200)) for x in range(0, W, 240)]; [cara((x, TC, -260), (min(W, x + 240), TC, -260), (x, TC, -120), (min(W, x + 240), TC, -120), (0, 1, 0), ca, (0, 0, 1, .3), (0, 60, min(240, W - x), 140)) for x in range(0, W, 240)] # sigue para adelante: con el techo bajo, se ve
    lat = adobe(200, H, .9); [(costado(lat, 0, TC, a, b, 1), costado(lat, W, TC, a, b, -1)) for a, b in ((-120, ZF), (-260, -120))]
    # el dormitorio: la cama grande, la cucheta del nene y el ropero
    man = tex(100, 40, lambda r, d: (r(0, 0, 100, 40, (122, 52, 48)), [r(0, y, 100, 3, k) for y, k in ((6, (206, 178, 116)), (14, (62, 84, 92)), (22, (206, 178, 116)))], [r(a, 0, 1, 40, (98, 42, 40)) for a in range(6, 100, 12)])); caja(8, G - 14, 52, 14, 46, 102, (130, 94, 62), t=man, f=man, fs=(0, 0, 52, 14), ts=(0, 0, 52, 40)); caja(6, G - 27, 3, 27, 46, 102, (92, 62, 42)); caja(11, G - 18, 11, 4, 54, 92, (226, 218, 200))
    ro = tex(38, 64, lambda r, d: (r(0, 0, 38, 64, (92, 62, 42)), [(r(a, 4, 16, 56, (118, 82, 54)), r(a + 2, 6, 12, 24, (104, 70, 46)), r(a + 2, 33, 12, 24, (104, 70, 46))) for a in (2, 20)], r(16, 30, 2, 4, (206, 180, 110)), r(20, 30, 2, 4, (206, 180, 110)))); caja(156, G - 64, 38, 64, 80, 107, (92, 62, 42), f=ro, m=(0, .08, 1, .3)); caja(160, G - 74, 28, 10, 84, 102, (140, 108, 70))
    # el hogar de piedra: la boca va de 246 a 286
    pi = tex(72, H, lambda r, d: (r(0, 0, 72, H, (92, 88, 84)), [r(a + azar(0, 2), b, 11 - azar(0, 3), 7, osc((142, 134, 124), azar(.7, 1.1))) for b in range(0, H, 8) for a in range(-(b // 8 % 2) * 6, 72, 13)])); BO = G - 44; caja(230, TC, 72, BO - TC, 84, ZF, (142, 134, 124), f=pi, fs=(0, 0, 72, BO - TC), s=pi, ss=(0, 0, 24, BO - TC)); [caja(x, BO, 15, G - BO, 74, ZF, (142, 134, 124), f=pi, fs=(x - 230, BO - TC, 15, G - BO)) for x in (230, 287)]; caja(224, BO - 3, 84, 4, 70, ZF, osc(PALO, .9)); plano((244, BO, ZF - 1), (44, 0, 0), (0, G - BO, 0), (0, 0, -1), (34, 26, 24)); caja(243, G - 3, 46, 3, 62, ZF, (104, 98, 92)); [tubo((251, G - 5 - i * 3, 90 + i * 3), (281, G - 4 - i * 3, 88), 2.2, (74, 54, 40)) for i in range(2)]
    for x, h, k in ((230, 10, (150, 110, 62)), (246, 7, (196, 190, 176)), (292, 12, (84, 104, 118))): torre(x + 4, 78, BO - 3 - h, BO - 3, 3, 3.6, k, 8)
    # la mesa, las sillas y los platos
    caja(338, G - 21, 84, 2, 20, 54, (138, 100, 66), m=(0, .08, 1, .4)); [caja(x, G - 19, 3, 19, z, z + 3, (110, 78, 52)) for x in (342, 415) for z in (22, 49)]; hu = tex(84, 34, lambda r, d: (r(0, 0, 84, 34, (206, 196, 172)), [r(a, 0, 4, 34, (168, 74, 62)) for a in range(4, 84, 10)], [r(0, a, 84, 3, (168, 74, 62)) for a in range(4, 34, 10)])); panel((338, G - 21.4, 54), (84, 0, 0), (0, 0, -34), (0, -1, 0), hu, (0, .05, 1, .2)); [torre(x, z, G - 23, G - 21.6, 4.4, 3, (226, 222, 210), 8) for x, z in ((352, 31), (380, 29), (408, 31), (380, 46))]; torre(394, 42, G - 30, G - 21.6, 1.9, 2.6, (96, 124, 92), 7)
    for x in (327, 433): caja(x - 5, G - 12, 11, 2, 31, 43, (120, 86, 56)); caja(x + (-5 if x < 400 else 4), G - 28, 2, 17, 31, 43, (120, 86, 56)); [caja(x + a, G - 10, 2, 10, z, z + 2, (100, 70, 46)) for a in (-5, 4) for z in (32, 40)]
    # la cocina: la mesada con la radio, la cocina económica, el aparador
    ap = tex(76, 27, lambda r, d: (r(0, 0, 76, 27, (98, 110, 98)), [(r(3 + i * 18, 3, 16, 21, (116, 130, 114)), r(15 + i * 18, 11, 2, 3, (206, 180, 110))) for i in range(4)])); caja(446, G - 27, 76, 27, 76, ZF, (98, 110, 98), f=ap, t=liso((178, 168, 150)), ts=(0, 0, 16, 16), m=(0, .1, 1, .3))
    ra = tex(20, 12, lambda r, d: (r(0, 0, 20, 12, (110, 70, 44)), r(1, 1, 18, 10, (140, 92, 58)), r(2, 2, 9, 8, (62, 48, 40)), [r(2, y, 9, 1, (166, 130, 84)) for y in (3, 5, 7)], r(13, 2, 5, 5, (236, 206, 130)), r(13, 8, 5, 2, (60, 44, 36)))); caja(462, G - 39, 20, 12, 82, 92, (120, 78, 50), f=ra, m=(.12, .1, 1, .2)); tubo((480, G - 39, 90), (490, G - 58, 92), .5, (176, 176, 176))
    co = tex(44, 28, lambda r, d: (r(0, 0, 44, 28, (52, 52, 56)), r(3, 6, 18, 11, (74, 74, 78)), r(24, 6, 17, 18, (74, 74, 78)), r(26, 10, 13, 1, (150, 146, 136)), r(6, 8, 12, 6, (210, 96, 40)), r(0, 0, 44, 2, (96, 96, 100)))); caja(604, G - 28, 44, 28, 74, ZF - 2, (52, 52, 56), f=co, m=(.06, .15, 1, .2)); torre(639, 96, TC, G - 28, 3, 3, (60, 60, 64), 8, False); torre(616, 90, G - 36, G - 28, 5.4, 4.8, (92, 116, 132), 10)
    # el almanaque: hasta la tarde dice viernes 12; a la mañana, sábado 13
    for n, dia, s, k in (('almanaque12', '12', 'VIERNES', (40, 40, 48)), ('almanaque13', '13', 'SABADO', (40, 40, 48))):
        grupo(n); panel((426, G - 84, ZF - 1), (32, 0, 0), (0, 42, 0), (0, 0, -1), tex(32, 42, lambda r, d: (r(0, 0, 32, 42, (150, 104, 62)), r(2, 2, 28, 15, (92, 128, 156)), d.polygon([(2, 13), (8, 7), (14, 10), (21, 4), (29, 11), (29, 16), (2, 16)], fill=(206, 214, 224)), r(3, 18, 26, 22, (238, 232, 214)), r(3, 18, 26, 3, (176, 60, 50)), letrero(r, dia, 5, 23, k, 2), [r(5 + i * 3, 37, 2, 1, (120, 112, 104)) for i in range(len(s) - 1)])), (.03, 0, 1, .1))
    # las dos ventanas y la puerta, con lo que se les clava
    def vidrio(k): return tex(38, 40, lambda r, d: (r(0, 0, 38, 40, (112, 82, 56)), [r(a, b, 15, 16, osc(k, 1 - b * .006)) for a in (3, 20) for b in (3, 21)]))
    for i, x in enumerate(VENT):
        for n, k, br in (('dia', (190, 206, 214), .8), ('noche', (28, 38, 58), .08)): grupo(f'v{i}{n}'); panel((x - 19, G - 82, ZF - 1), (38, 0, 0), (0, 40, 0), (0, 0, -1), vidrio(k), (br, .1, 1, 0))
        grupo(f'v{i}rota'); panel((x - 19, G - 82, ZF - 1), (38, 0, 0), (0, 40, 0), (0, 0, -1), tex(38, 40, lambda r, d: (r(0, 0, 38, 40, (112, 82, 56)), r(3, 3, 32, 34, (18, 22, 34)), [d.polygon([(a, b), (a + 6, b), (a + 1, b + 8)], fill=(120, 142, 158)) for a, b in ((3, 3), (21, 3), (28, 28), (5, 29))])), (.04, .1, 1, 0)); grupo('piso'); caja(x - 22, G - 42, 44, 3, ZF - 7, ZF, (118, 88, 60))
    PX = 690
    def hoja(r, d): r(0, 0, 34, 60, (92, 62, 40)); [r(q, 0, 1, 60, (62, 42, 28)) for q in range(5, 34, 6)]; r(0, 10, 34, 3, (66, 46, 32)); r(0, 46, 34, 3, (66, 46, 32)); r(28, 31, 3, 4, (190, 168, 110)); r(0, 28, 10, 2, HIERRO)
    P_ = tex(34, 60, hoja); grupo('piso'); plano((PX - 20, G - 63, ZF - .6), (40, 0, 0), (0, 63, 0), (0, 0, -1), osc(PALO, .7)); grupo('puerta2'); panel((PX - 17, G - 60, ZF - 1.4), (34, 0, 0), (0, 60, 0), (0, 0, -1), P_, (0, .08, 1, .3)); grupo('vencida2'); plano((PX - 17, G - 60, ZF - 1), (34, 0, 0), (0, 60, 0), (0, 0, -1), (14, 18, 28)); cara((PX - 17, G - 55, ZF - 3), (PX - 4, G - 60, ZF - 16), (PX - 17, G, ZF - 3), (PX - 4, G - 3, ZF - 16), (.5, 0, -.8), P_, (0, .08, 1, .3))
    tab = lambda: tex(52, 9, lambda r, d: (r(0, 0, 52, 9, elige([(160, 124, 80), (138, 104, 66), (174, 138, 92)])), [r(azar(0, 42), azar(1, 8), azar(6, 18), 1, (108, 80, 52)) for _ in range(5)], [r(a, b, 1, 1, (40, 38, 40)) for a in (3, 48) for b in (2, 6)]), .05)
    for i, x in enumerate((*VENT, PX)):
        for n in range(3):
            y = G - (76 if i < 2 else 53) + n * (13 if i < 2 else 16); g = (-2, 3, -1.5)[n]; t = tab(); z = ZF - 3.4 - n * .8; grupo(f'tapa{i}{n + 1}')
            cara((x - 26, y + g, z), (x + 26, y - g, z), (x - 26, y + 9 + g, z), (x + 26, y + 9 - g, z), (0, 0, -1), t, (0, .02, 1, .4))
    # las tres cosas que aparecen cuando se las trae
    grupo('trajolena'); [torre(208 + a, 66 - b * .4, G - 7 - b, G - b, 3.6, 3.6, (112, 82, 56), 6) for a, b in ((0, 0), (8, 0), (4, 6))]
    grupo('trajoagua'); [(torre(522 + a, 60, G - 17, G - 3, 5, 5, (92, 156, 196), 8, True, None, (0, .5, 1, 0)), torre(522 + a, 60, G - 20, G - 17, 2, 2, (226, 230, 232), 6)) for a in (0, 12)]
    grupo('trajocomida'); [torre(494 + a * 6, 86, G - 34, G - 27, 2.4, 2.4, k, 7) for a, k in enumerate(((184, 58, 48), (216, 176, 72), (74, 122, 72), (184, 58, 48)))]
    # ----- el patio de atrás, con la cordillera al fondo
    A, B_ = 940, 2240; T = suelo_de_tierra(); AR = [copa(130, 150, k) for k in ((92, 96, 48), (110, 100, 50))]; AL = alamo()
    grupo('patio')
    for i, x in enumerate(range(A - 260, B_ + 260, 480)): w = min(480, B_ + 260 - x); C, Y, S = T; [panel((x, G, z + l), (w, 0, 0), (0, 0, -l), (0, -1, 0), C[(i + j) % 2], (0, .04, 1, .4), (0, 0, w, l)) for j, (z, l) in enumerate(((-200, 140), (-60, 140), (80, 140)))]; panel((x, G, 420), (w, 0, 0), (0, 0, -200), (0, -1, 0), Y, (0, 0, 1, .2), (0, 0, w, 110)); plano((x, G, 1000), (w, 0, 0), (0, 0, -580), (0, -1, 0), osc(PASTO_S, .8), (0, 0, 1, 0))
    frente(1000, 90) # la puerta queda en 1060
    # la leña, el tocón y el hacha
    len_ = tex(70, 44, lambda r, d: (r(0, 0, 70, 44, (52, 40, 32)), [(d.ellipse((a, b, a + 9, b + 9), fill=osc((178, 142, 98), azar(.75, 1.1))), d.ellipse((a + 3, b + 3, a + 6, b + 6), fill=(132, 98, 66))) for b in range(0, 40, 9) for a in range((b // 9 % 2) * 5, 64, 10)])); caja(1268, G - 40, 66, 40, 60, 92, (92, 70, 50), f=len_, fs=(0, 0, 66, 40)); torre(1350, 66, G - 16, G, 12, 13, (150, 118, 82), 9); tubo((1350, G - 16, 64), (1366, G - 34, 60), 1.4, (138, 104, 64)); caja(1345, G - 19, 9, 6, 62, 66, (150, 156, 162))
    # la bomba y el tanque
    torre(1400, 150, G - 104, G - 60, 20, 20, (152, 156, 158), 12); [tubo((1400 + a, G - 60, 150 + b), (1400 + a * 1.2, G, 150 + b), 1.6, (96, 98, 100)) for a in (-15, 15) for b in (-12, 12)]; tubo((1382, G - 22, 100), (1382, G, 100), 1.6, (96, 98, 100)); tubo((1382, G - 22, 100), (1382, G - 22, 90), 1.4, (96, 98, 100))
    # la rural de los vecinos, cargada
    auto(1500, 26, (84, 116, 110), rural=True, giro=.05); caja(1464, G - 46, 60, 5, 12, 40, (120, 96, 66)); [caja(1470 + a * 18, G - 58, 16, 12, 16, 34, k) for a, k in enumerate(((140, 92, 62), (92, 104, 122), (150, 130, 92)))]
    # el galpón de chapa, abierto, con las tablas y el bidón del fumigador
    z = 104; ch = tex(200, 84, lambda r, d: (r(0, 0, 200, 84, (142, 146, 146)), [(r(a, 0, 2, 84, (108, 112, 114)), r(a + 2, 0, 1, 84, (172, 176, 176))) for a in range(0, 200, 6)], [r(azar(0, 190), azar(0, 80), azar(3, 12), azar(4, 26), osc((146, 92, 62), azar(.8, 1.1))) for _ in range(16)])); X = 1610
    panel((X, G - 84, z + 60), (200, 0, 0), (0, 84, 0), (0, 0, -1), tex(200, 84, lambda r, d: (r(0, 0, 200, 84, (62, 60, 58)), [r(a, 0, 1, 84, (46, 46, 46)) for a in range(0, 200, 8)], [r(20 + i * 22, 20, 3, azar(16, 34), osc(HIERRO, azar(.8, 1.2))) for i in range(7)], r(14, 18, 150, 2, PALO))), (0, 0, 1, .4)); cara((X - 8, G - 100, z + 62), (X + 208, G - 100, z + 62), (X - 8, G - 80, z - 12), (X + 208, G - 80, z - 12), (0, -.95, -.2), ch, (0, .1, 1, .3)); [panel((x, G - 84, z), (0, 0, 60), (0, 84, 0), (s, 0, 0), ch, (0, 0, 1, .3), (0, 0, 60, 84)) for x, s in ((X, 1), (X + 200, -1))]; [caja(x, G - 82, 6, 82, z - 4, z + 2, PALO) for x in (X - 2, X + 98, X + 196)]
    ta = tex(80, 24, lambda r, d: [(r(0, y, 80, 4, osc((166, 130, 86), azar(.8, 1.1))), r(0, y + 4, 80, 1, (92, 70, 48))) for y in range(0, 24, 5)]); caja(X + 10, G - 24, 80, 24, z - 2, z + 26, (166, 130, 86), f=ta, t=ta); caja(X + 112, G - 34, 50, 34, z + 20, z + 50, (112, 82, 56)); torre(X + 184, z + 18, G - 34, G, 10, 10, (62, 92, 122), 10)
    grupo('bidon'); caja(X + 126, G - 20, 15, 20, z - 2, z + 6, (178, 58, 44), f=tex(15, 20, lambda r, d: (r(0, 0, 15, 20, (178, 58, 44)), d.line([(3, 4), (11, 17)], fill=(122, 32, 24)), d.line([(11, 4), (3, 17)], fill=(122, 32, 24)), r(0, 0, 15, 1, (216, 96, 74))))); caja(X + 129, G - 24, 6, 4, z, z + 4, (46, 38, 34)); grupo('patio')
    # el corral, y el portón
    ab = tex(200, 34, lambda r, d: ([(r(a, 0, 6, 34, PALO), r(a, 0, 1, 34, osc(PALO, 1.3))) for a in (0, 64, 128, 194)], [(r(0, y, 200, 5, osc(PALO, 1.12)), r(0, y + 4, 200, 1, osc(PALO, .7))) for y in (3, 15, 27)]), .03); panel((1850, G - 34, 120), (200, 0, 0), (0, 34, 0), (0, 0, -1), ab, (0, 0, 1, .4)); caja(1880, G - 13, 60, 13, 90, 106, (110, 82, 56)); [planta(tex(20, 16, lambda r, d: [r(azar(1, 19), azar(2, 15), 1, azar(3, 9), osc((190, 158, 88), azar(.7, 1.2))) for _ in range(26)], .03), 1890 + i * 14, 89, 1, (0, 0, 1, .1)) for i in range(4)]
    [caja(x, G - 60, 8, 60, 34, 42, PALO) for x in (2080, 2170)]; caja(2076, G - 68, 106, 8, 34, 42, osc(PALO, 1.1))
    for x, zz, e in ((1290, 190, 1), (1580, 210, .95), (1840, 230, 1.05), (2130, 180, 1), (960, 220, 1)): planta(AR[int(x) % 2], x, zz, e)
    VI = vinia(480); [panel((x, G - 44, zz), (480, 0, 0), (0, 44, 0), (0, -.3, -.95), VI, (0, 0, 1, .2)) for zz in (260, 310, 370) for x in range(A - 200, B_ + 200, 480)]; [planta(AL, x, 540, azar(.9, 1.15)) for x in range(A - 220, B_ + 260, 40)]
    f = lambda x, y, z, e: ((x, y, z), e); MOV = tuple(k for k in GRUPOS if k not in ('piso', 'patio'))
    guarda('casa', [('patio', (54, 52, -30), [f(1060, G - 80, 60, 12000)], None, True), ('bidon', None, [], None, True), ('', None, [f(266, G - 16, 76, 34000), f(380, 102, 20, 11000), f(560, 106, 60, 7000), f(100, 106, 40, 6500)], (1., .66, .36), False)], 2048, 2048, lambda k, p: .3 if np.ptp(p, axis=0).max() > 500 or p[:, 2].min() > 250 else .4, MUESTRAS, MOV)


if __name__ == '__main__': {'pueblo': pueblo, 'casa': casa_}[sys.argv[1]]()
