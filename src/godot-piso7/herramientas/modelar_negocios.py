"""Los negocios de la calle del Cap. 5 a los que se puede entrar (scripts/negocios.gd): el almacén de suelas, el de electrodomésticos, el kiosco, la ferretería, la
casa de fotos y el Súper Express. Cada uno es un cuarto en su propio lugar de las x, como los del hospital.
Las medidas son las de los personajes (45 px de alto, 27 px por metro): puerta 58, mostrador 27, heladera 58, góndola 46, techo 111.
   MUESTRAS=48 python herramientas/modelar_negocios.py      después: aligera.py y armar_malla.gd -- negocios"""
import os
from modelar_cap5 import *

MUESTRAS = int(os.environ.get('MUESTRAS', 48))
FONDO, TECHO, ALTO = 78, 72, 111
CERCA = -250 ## hasta dónde vienen el piso, el techo y los costados, para que llenen la pantalla
CUARTOS = {'suelas': (7000, 7400), 'tele': (7600, 8040), 'kiosco': (8200, 8640), 'ferre': (8800, 9220), 'foto': (9400, 9820), 'super': (10000, 10660)}
GRANDE = 7296 ## el reloj de pie que anda
PANTALLA = 7838 ## el televisor prendido
HONDO = 300 ## el fondo del Súper Express
COL = [(200, 60, 48), (232, 178, 62), (60, 108, 170), (96, 56, 40), (226, 222, 206), (84, 140, 80), (190, 92, 150), (236, 128, 44)]
NEGRO, ACERO = (34, 34, 40), (150, 152, 156)


# ---------- lo que comparten ----------
def muro(x0, x1, z, k, zocalo, m=(0, .06, 1, .4)):
    w = x1 - x0; b = 72
    def p(r, d):
        r(0, 0, w, ALTO, k); [r(azar(0, w), azar(0, b), azar(10, 40), azar(2, 6), osc(k, azar(.92, 1.05))) for _ in range(w // 6)]; r(0, b, w, ALTO - b, zocalo); [r(a, b, 1, ALTO - b, osc(zocalo, .78)) for a in range(0, w, 10)]; r(0, b - 2, w, 2, osc(zocalo, 1.3)); r(0, ALTO - 5, w, 5, osc(zocalo, .55)); r(0, 0, w, 3, osc(k, .7)); r(0, 3, w, 1, osc(k, 1.18))
        for _ in range(w // 60): a = azar(0, w); [r(a + azar(-1, 1), 4 + i * 4, azar(1, 3), 4, osc(k, .82)) for i in range(int(azar(3, 13)))]
    panel((x0, TECHO, z), (w, 0, 0), (0, ALTO, 0), (0, 0, -1), tex(w, ALTO, p, .03), m)
def suelo(x0, x1, z1, k, tipo='damero', lado=12, m=(0, .22, 1, .25)):
    def p(r, d):
        for y in range(0, 180, lado):
            for x in range(0, 240, lado):
                q = osc(k, azar(.93, 1.05) * (.72 if tipo == 'damero' and (x // lado + y // lado) % 2 else 1))
                if tipo == 'madera': r(x, y, lado, lado, osc(k, azar(.9, 1.08))); r(x, y + lado - 1, lado, 1, osc(k, .66)); r(x + (y // lado % 2) * 6, y, 1, lado, osc(k, .66))
                else: r(x, y, lado, lado, q); r(x, y, lado, 1, osc(k, .66 if tipo == 'damero' else .78)); r(x, y, 1, lado, osc(k, .66 if tipo == 'damero' else .78))
        [r(azar(0, 230), azar(0, 176), azar(3, 16), azar(1, 3), osc(k, azar(.6, .9))) for _ in range(46)]
    tile(tex(240, 180, p, .04), x0, x1, CERCA + 60, z1, m=m)
def techo(x0, x1, z1, k, viga=None):
    """El cielorraso de tablas, con las vigas a la vista."""
    T = tex(120, 120, lambda r, d: (r(0, 0, 120, 120, k), [r(a, 0, 1, 120, osc(k, .74)) for a in range(0, 120, 8)], [r(azar(0, 110), azar(0, 110), azar(4, 14), azar(3, 9), osc(k, azar(.78, .94))) for _ in range(9)]), .03)
    for x in range(x0, x1, 120):
        for z in range(CERCA, int(z1), 120): w, h = min(120, x1 - x), min(120, z1 - z); cara((x, TECHO, z), (x + w, TECHO, z), (x, TECHO, z + h), (x + w, TECHO, z + h), (0, 1, 0), T, (0, 0, 1, .3), (0, 0, w, h))
    if viga: [caja(x0, TECHO, x1 - x0, 5, z, z + 6, viga, m=(0, .05, 1, .4)) for z in range(int(z1) - 40, -130, -58)]
def lados(x0, x1, z1, k, z):
    T = tex(200, ALTO, lambda r, d: (r(0, 0, 200, ALTO, osc(k, .88)), r(0, 72, 200, ALTO - 72, osc(z, .85)), r(0, 70, 200, 2, osc(z, 1.1)), [r(a, 72, 1, ALTO - 72, osc(z, .66)) for a in range(0, 200, 10)]))
    for x, h in ((x0, 1), (x1, -1)): costado(T, x, TECHO, CERCA, -60, h); costado(T, x, TECHO, -60, z1, h)
def cuarto(x0, x1, pared_, zocalo, piso_, tipo='damero', viga=True, lado=12):
    muro(x0, x1, FONDO, pared_, zocalo); suelo(x0, x1, FONDO, piso_, tipo, lado); techo(x0, x1, FONDO, osc(pared_, .9), osc(zocalo, .7) if viga else None); lados(x0, x1, FONDO, pared_, zocalo)
def salida(x, k=(86, 62, 44), z=FONDO):
    """La puerta de calle: de vidrio repartido, con su banderola, y afuera, la noche."""
    def p(r, d): r(0, 0, 32, 70, osc(k, .6)); r(2, 2, 28, 9, (24, 34, 58)); r(15, 2, 2, 9, k); r(2, 13, 28, 57, k); r(5, 17, 22, 28, (26, 36, 62)); d.polygon([(7, 44), (15, 17), (20, 17), (12, 44)], fill=(44, 60, 96)); r(15, 17, 1, 28, k); r(5, 30, 22, 1, k); r(5, 50, 22, 15, osc(k, .82)); r(27, 43, 2, 5, (206, 174, 96)); r(8, 20, 7, 4, (214, 206, 186)); r(9, 21, 5, 1, (150, 40, 36))
    panel((x - 16, G - 70, z - .6), (32, 0, 0), (0, 70, 0), (0, 0, -1), tex(32, 70, p, .03), (.06, .12, 1, .3))
def mostrador(x, w, k, h=27, z0=30, z1=48, vidrio=None):
    def p(r, d):
        r(0, 0, w, h, k); r(0, 0, w, 2, osc(k, 1.35)); r(0, h - 3, w, 3, osc(k, .5)); b = 16 if vidrio else 4
        if vidrio: r(2, 3, w - 4, 12, (34, 44, 52)); vidrio(r, d, 3, 4, w - 6, 11); [d.line([(a, 14), (a + 7, 3)], fill=(110, 130, 142)) for a in range(8, w - 10, 40)]; r(0, 15, w, 1, osc(k, 1.2))
        [r(a, b, 1, h, osc(k, .7)) for a in range(0, w, 18)]
    caja(x, G - h, w, h, z0, z1, k, f=tex(w, h, p, .03), m=(0, .12, 1, .4))
def luz_(x, y, z): torre(x, z, y - 2, y, 2.4, 3, (60, 62, 60), 6); torre(x, z, y - 8, y - 2, 2, 2, (255, 208, 120), 6, False, None, (1.9, 0, 0, 0)); torre(x, z, y - 10, y - 8, .8, 2.5, (60, 62, 60), 6)
def tubo_(x, z, w=34, prende=True, y=TECHO + 5): caja(x, y, w, 2, z, z + 5, (190, 192, 188)); caja(x + 1, y + 2, w - 2, 1.6, z + 1.4, z + 3.6, (236, 244, 236) if prende else (96, 100, 100), m=(1.7 if prende else 0, 0, .2, 0))
def tirados(x0, x1, n, ks, z1=60):
    for _ in range(n): x, z, a, b = azar(x0, x1), azar(-60, z1), azar(3, 7), azar(2, 6); plano((x, G - .4, z + b), (a, 0, 0), (0, 0, -b), (0, -1, 0), elige(ks), (0, 0, 1, 0))
def letra_(s, x, y, k, fondo, e=1, z=FONDO - 1.2, m=(.12, 0, 1, 0)): w = largo(s, e) + 10; caja(x, y, w, 7 * e + 6, z - 2, z, fondo, f=tex(w, 7 * e + 6, lambda r, d: (r(0, 0, w, 7 * e + 6, fondo), r(1, 1, w - 2, 1, osc(fondo, 1.4)), letrero(r, s, 5, 3, k, e)), .02), m=m)
def carton(x, z, w=18, h=13): caja(x, G - h, w, h, z, z + 13, (176, 134, 88), f=una(('carton', w, h), lambda: tex(w, h, lambda r, d: (r(0, 0, w, h, (176, 134, 88)), r(w / 2 - 1, 0, 3, h, (206, 176, 124)), r(2, h - 5, 4, 2, (90, 60, 40))), .03)))
def llena(r, x, y, w, alto=(4, 8), hay=.75, precio=True, ks=None):
    """Una fila de productos parada en y, con las etiquetas de precio abajo: van de a grupos iguales, como en un estante de verdad."""
    a = x; fin = x + w
    while a < fin - 2:
        n, b, h = int(azar(2, 6)), int(azar(2, 5)), int(azar(*alto)); k, q = elige(ks or COL), elige(COL)
        if azar(0, 1) < hay:
            for _ in range(n):
                if a + b > fin: break
                if azar(0, 1) < .9: r(a, y - h, b, h, k); r(a, y - h, b, 1, osc(k, 1.3)); r(a, y - h * .55, b, max(1, h // 4), q)
                a += b + (1 if b < 4 else 0)
        else: a += n * b * .7
        a += azar(0, 2)
    if precio: [r(q + azar(0, 4), y + 1, 4, 1, (246, 232, 150)) for q in range(int(x), int(fin) - 6, 11)]
def estante(w, h, n, k=(120, 124, 130), fondo=(44, 46, 52), hay=.75, ks=None, alto=None):
    def p(r, d):
        r(0, 0, w, h, fondo); paso = h / n; r(0, 0, 1, h, k); r(w - 1, 0, 1, h, k)
        for j in range(n): y = round((j + 1) * paso) - 3; llena(r, 1, y, w - 2, alto or (paso * .35, paso * .72), hay, False, ks); r(0, y, w, 3, k); r(0, y, w, 1, osc(k, 1.3)); [r(q + azar(0, 4), y + 1, 4, 1, (250, 238, 170)) for q in range(2, w - 6, 9)]
    return tex(w, h, p, .02)
def gondola(x, w, z0, z1, k, n=4, h=44, hay=.75, fondo=(44, 46, 52), m=(.02, .06, 1, .3)): caja(x, G - h, w, h, z0, z1, k, f=estante(w, h, n, k, fondo, hay), s=estante(int(z1 - z0), h, n, k, fondo, hay), m=m)
def heladera(x, w, h=58, z=FONDO - 1.4, k=(196, 48, 42), hay=.6, ks=None, dice=None, prende=.5, hondo=17):
    """La de puerta de vidrio, con la luz de adentro."""
    def p(r, d):
        r(0, 0, w, h, k); r(0, 0, w, 1, osc(k, 1.3)); r(2, 9, w - 4, h - 14, (188, 208, 206) if prende else (56, 66, 72)); r(2, h - 4, w - 4, 3, osc(k, .5))
        if dice: letrero(r, dice, (w - largo(dice)) // 2, 1, (244, 240, 226))
        for y in range(20, h - 6, 11): llena(r, 3, y, w - 7, (6, 9), hay, False, ks or [(60, 110, 60), (150, 80, 36), (190, 50, 44), (236, 128, 44), (50, 40, 44)]); r(2, y, w - 4, 1, (120, 130, 130))
        d.line([(4, h - 8), (10, 11)], fill=(222, 234, 232) if prende else (84, 96, 102)); r(w - 4, 26, 1, 12, (230, 232, 230))
    caja(x, G - h, w, h, z - hondo, z, osc(k, .9), f=tex(w, h, p, .02), m=(prende, .12, 1, 0))
def ventilador(x, y, z=FONDO - 8):
    panel((x - 9, y - 9, z), (18, 0, 0), (0, 18, 0), (0, 0, -1), una('ventilador', lambda: tex(18, 18, lambda r, d: (d.ellipse((0, 0, 17, 17), outline=(196, 198, 196)), d.ellipse((3, 3, 14, 14), outline=(120, 124, 126)), [d.pieslice((2, 2, 15, 15), a, a + 50, fill=(74, 84, 96)) for a in (10, 130, 250)], d.ellipse((7, 7, 10, 10), fill=(206, 206, 200))), 0)), (0, .2, 1, 0)); caja(x - 1.5, y, 3, 3, z, FONDO, (110, 114, 118))
def pantalla(x, y, w, h, pinta, z=FONDO - 2, prende=.9): caja(x, y, w, h, z - 2, z, NEGRO, f=tex(w, h, lambda r, d: (r(0, 0, w, h, (20, 20, 24)), pinta(r, d)), 0), m=(prende, .1, 1, 0))

# ---------- los seis ----------
def esfera(d, r, x, y, n, marco, cara_=(230, 226, 208), aguja=(24, 22, 26)):
    """Un reloj de pared, con las 2:47."""
    d.ellipse((x - n, y - n, x + n, y + n), fill=marco); e = 2 if n > 6 else 1; d.ellipse((x - n + e, y - n + e, x + n - e, y + n - e), fill=cara_)
    if n > 6: [r(round(x + (n - 2.6) * math.cos(a)), round(y + (n - 2.6) * math.sin(a)), 1, 1, osc(cara_, .5)) for a in np.arange(0, 6.28, math.tau / 12)]
    if aguja: h, mi = math.radians(83.5 - 90), math.radians(282 - 90); d.line([(x, y), (x + math.cos(h) * n * .45, y + math.sin(h) * n * .45)], fill=aguja); d.line([(x, y), (x + math.cos(mi) * n * .7, y + math.sin(mi) * n * .7)], fill=aguja)
def suelas():
    """El almacén de suelas: los rollos y los cueros, las suelas de a pares en la pared, las hormas, y el reloj de pie que anda para atrás."""
    grupo('suelas'); x0, x1 = CUARTOS['suelas']; cuarto(x0, x1, (124, 104, 78), (84, 54, 36), (116, 88, 60), 'madera'); salida(7046); MA = (108, 68, 40); CU = [(156, 98, 56), (122, 70, 42), (184, 130, 80), (94, 56, 38), (70, 44, 34), (166, 84, 48)]
    def suela(r, d, a, b, k): d.ellipse((a, b, a + 5, b + 8), fill=k); r(a + 1, b + 6, 4, 4, k); d.ellipse((a + 1, b + 8, a + 5, b + 13), fill=osc(k, .82)); r(a + 2, b + 2, 1, 3, osc(k, 1.25))
    def rollos(r, d): # los rollos de cuero, de punta, en la estantería
        r(0, 0, 92, 62, (44, 32, 26))
        for f in range(4):
            y = 14 + f * 15; a = 3
            while a < 84: k = elige(CU); n = int(azar(9, 13)); d.ellipse((a, y - n, a + n - 1, y - 1), fill=k); d.ellipse((a + 2, y - n + 2, a + n - 3, y - 3), outline=osc(k, .6)); r(a + n // 2, y - n // 2 - 1, 1, 1, (24, 18, 16)); a += n + int(azar(0, 2))
            r(0, y, 92, 2, MA); r(0, y, 92, 1, osc(MA, 1.35))
        for a in (0, 45, 90): r(a, 0, 2, 62, MA)
    caja(7084, G - 62, 92, 62, 62, 77, MA, f=tex(92, 62, rollos, .02), m=(0, .1, 1, .3))
    def pares(r, d): # el tablero con las suelas de a pares, por número
        r(0, 0, 78, 56, (74, 52, 38)); r(0, 0, 78, 1, osc(MA, 1.3)); r(0, 55, 78, 1, osc(MA, .5))
        for f in range(3):
            for c in range(5):
                if azar(0, 1) < .86: k = elige(CU); [suela(r, d, 3 + c * 15 + q * 6, 2 + f * 18, osc(k, 1.15)) for q in (0, 1)]; r(6 + c * 15, 16 + f * 18, 6, 2, (226, 214, 180))
    panel((7184, G - 98, FONDO - .8), (78, 0, 0), (0, 56, 0), (0, 0, -1), tex(78, 56, pares, .02), (.02, .06, 1, 0)); d_ = tex(16, 16, lambda r, d: esfera(d, r, 8, 8, 7, (116, 74, 44)), 0); panel((7268, G - 82, FONDO - 1), (16, 0, 0), (0, 16, 0), (0, 0, -1), d_, (.03, .06, 1, 0)) # y el de pared, parado a las 2:47
    for i, (x, w, h) in enumerate(((7314, 24, 46), (7340, 20, 40), (7362, 26, 50))): # los cueros colgados de un caño
        def cuero(r, d, w=w, h=h, k=CU[i * 2 % 6]): d.polygon([(2, 0), (w - 3, 0), (w - 1, 8), (w - 5, 16), (w - 2, h - 9), (w - 8, h - 1), (w // 2, h - 6), (6, h - 1), (1, h - 10), (4, 16), (0, 8)], fill=k); [d.line([(a, 2), (a + 1, h - 12)], fill=osc(k, .82)) for a in range(6, w - 4, 6)]; r(2, 0, w - 5, 1, osc(k, 1.4))
        panel((x, G - 86, 66), (w, 0, 0), (0, h, 0), (0, 0, -1), tex(w, h, cuero, .02), (0, .12, 1, 0))
    tubo((7308, G - 87, 66), (7394, G - 87, 66), .9, (92, 94, 98))
    def pie(r, d): r(0, 0, 18, 62, osc(MA, .7)); d.polygon([(0, 7), (9, 0), (17, 7)], fill=osc(MA, 1.2)); r(1, 7, 16, 15, MA); esfera(d, r, 9, 14, 6, (196, 160, 84), aguja=None); r(3, 23, 12, 26, MA); r(5, 25, 8, 22, (22, 18, 18)); r(1, 50, 16, 12, MA); r(3, 52, 12, 7, osc(MA, .8)); r(1, 7, 1, 55, osc(MA, 1.25))
    caja(GRANDE - 9, G - 62, 18, 62, 60, 77, MA, f=tex(18, 62, pie, .02), m=(0, .12, 1, .3))
    HO = lambda r, d, x, y, w, h: [(r(x + 1 + i * 13, y + 5, 10, 4, k := elige([(206, 164, 108), (180, 134, 84)])), r(x + 6 + i * 13, y + 2, 5, 4, k), r(x + 1 + i * 13, y + 8, 10, 1, osc(k, .6))) for i in range(w // 13)] # las hormas de madera
    mostrador(7112, 118, (104, 66, 40), vidrio=HO); luz_(7200, G - 27, 40); caja(7124, G - 33, 14, 6, 36, 44, (62, 64, 70)) # la caja
    caja(7146, G - 29, 34, 2, 34, 46, (156, 98, 56)); caja(7150, G - 30, 14, 1, 36, 42, (184, 130, 80)); tubo((7168, G - 29.6, 38), (7178, G - 29.6, 43), .6, (170, 172, 178)) # el cuero a medio cortar, con la trincheta
    for i, h in enumerate((30, 24, 34, 20)): torre(7244 + i * 8, 58 + i % 2 * 8, G - h, G, 3.6, 3.8, CU[i], 8) # rollos parados
    caja(7374, G - 24, 16, 24, 40, 56, (52, 60, 58)); caja(7371, G - 34, 20, 10, 42, 54, (52, 60, 58)); torre(7381, 41, G - 32, G - 24, 5, 5, (150, 152, 156), 10) # la pulidora
    carton(7340, 36, 20, 14); carton(7344, 38, 14, 10); letra_('SUELAS Y CUEROS', 7086, G - 78, (232, 206, 140), (62, 34, 26), 1); tirados(7090, 7390, 22, CU); tubo((7222, TECHO, 20), (7222, TECHO + 12, 20), .4, NEGRO); torre(7222, 20, TECHO + 12, TECHO + 18, 1.5, 8, (92, 104, 84), 8)
    # el que anda: las agujas y el péndulo se mueven solos
    y = G - 62 + 14; e = 58.8; grupo('suelas-hora'); plano((GRANDE - .6, y - 3, e), (1.2, 0, 0), (0, 3, 0), (0, 0, -1), (24, 22, 26), (0, 0, 1, 0)); grupo('suelas-min'); plano((GRANDE - .5, y - 4.6, e - .3), (1, 0, 0), (0, 5, 0), (0, 0, -1), (24, 22, 26), (0, 0, 1, 0))
    grupo('suelas-seg'); plano((GRANDE - .4, y - 4.6, e - .6), (.8, 0, 0), (0, 6, 0), (0, 0, -1), (176, 44, 36), (.2, 0, 1, 0)); grupo('suelas-pendulo'); plano((GRANDE - .5, G - 37, 59.4), (1, 0, 0), (0, 13, 0), (0, 0, -1), (206, 172, 92), (.1, 0, 1, 0)); torre(GRANDE, 59.2, G - 26, G - 22, 2.2, 2.2, (226, 190, 104), 8, m=(.12, .2, 1, 0))
    return {'suelas-hora': (GRANDE, y, 58), 'suelas-min': (GRANDE, y, 58), 'suelas-seg': (GRANDE, y, 58), 'suelas-pendulo': (GRANDE, G - 37, 59)}
def tv(r, d, x, y, w, h, k=(70, 48, 34), vidrio=(30, 36, 42)):
    """Un televisor de los de caja de madera."""
    r(x, y, w, h, k); r(x, y, w, 1, osc(k, 1.5)); r(x + 1, y + 2, w - 6, h - 4, vidrio); d.line([(x + 3, y + h - 4), (x + 6, y + 3)], fill=osc(vidrio, 1.8)); [r(x + w - 4, y + 2 + i * 3, 2, 1, (170, 172, 176)) for i in range(3)]
def tele():
    grupo('tele'); x0, x1 = CUARTOS['tele']; cuarto(x0, x1, (92, 108, 116), (64, 72, 84), (150, 152, 146), viga=False); salida(7646, (84, 92, 100)); letra_('AUDIO TV HOGAR', 7692, G - 102, (240, 240, 232), (32, 64, 140), 2); M1, M2, M3 = (92, 62, 40), (44, 46, 52), (150, 150, 146)
    def filas(w):
        def p(r, d):
            r(0, 0, w, 62, (58, 62, 68)); r(0, 0, w, 1, (96, 100, 108))
            for j in range(3):
                y = 2 + j * 20; r(0, y + 17, w, 3, (120, 124, 130)); x = 3
                while x < w - 18: q = int(azar(15, 22)); tv(r, d, x, y + 17 - int(q * .7), min(q, w - 3 - x), int(q * .7), elige((M1, M2, M3))); r(x + 4, y + 18, 5, 1, (250, 238, 170)); x += q + int(azar(2, 5))
        return tex(w, 62, p, .02)
    for x, w in ((7688, 110), (7886, 74)): caja(x, G - 62, w, 62, 62, 77, (58, 62, 68), f=filas(w), m=(0, .15, 1, .3))
    def radio(r, x, y, w): r(x, y, w, 7, elige([(60, 62, 68), (150, 60, 50), (190, 186, 176)])); r(x + 1, y + 2, 4, 4, (30, 30, 34)); r(x + w - 5, y + 2, 4, 4, (30, 30, 34)); r(x + 6, y + 2, max(1, w - 12), 1, (220, 214, 190))
    caja(7700, G - 24, 70, 24, 26, 44, (92, 62, 40), f=tex(70, 24, lambda r, d: (r(0, 0, 70, 24, (92, 62, 40)), r(1, 1, 68, 10, (40, 34, 32)), [radio(r, 3 + i * 17, 3, 14) for i in range(4)], r(0, 11, 70, 2, (130, 92, 60)), r(1, 14, 68, 9, (40, 34, 32)), [radio(r, 5 + i * 17, 15, 13) for i in range(4)])), m=(0, .1, 1, .3)); [caja(x, G - 33, 15, 9, 30, 40, k, f=una(('radio', k), lambda: tex(15, 9, lambda r, d: (r(0, 0, 15, 9, k), r(1, 3, 5, 5, (24, 24, 28)), r(9, 3, 5, 5, (24, 24, 28)), r(2, 1, 11, 1, (224, 220, 200))), 0))) for x, k in ((7706, (150, 60, 50)), (7728, (70, 74, 84)), (7748, (196, 190, 176)))]
    # el del medio, de los de pie: 36 x 28 de pantalla, que dibuja shaders/tele.gdshader
    x = PANTALLA - 22; caja(x, G - 54, 44, 54, 52, 74, (64, 44, 32), f=tex(44, 54, lambda r, d: (r(0, 0, 44, 54, (64, 44, 32)), r(0, 0, 44, 1, (110, 78, 54)), r(2, 2, 40, 32, (24, 24, 28)), r(2, 36, 40, 15, (40, 30, 26)), [r(4, 38 + i * 2, 36, 1, (74, 56, 44)) for i in range(6)], r(36, 38, 3, 2, (176, 178, 182)), r(0, 52, 44, 2, (30, 22, 18))), .02), m=(0, .1, 1, .2)); [tubo((PANTALLA, G - 54, 64), (PANTALLA + s * 9, G - 70, 64), .4, (176, 178, 184)) for s in (-1, 1)]
    lava = tex(22, 30, lambda r, d: (r(0, 0, 22, 30, (214, 216, 212)), r(0, 0, 22, 5, (180, 184, 184)), r(2, 1, 6, 3, (90, 94, 98)), [r(12 + i * 3, 2, 2, 2, (90, 94, 98)) for i in range(3)], d.ellipse((4, 9, 17, 22), fill=(150, 154, 156)), d.ellipse((6, 11, 15, 20), fill=(38, 46, 54)), r(0, 28, 22, 2, (120, 124, 124))), .02)
    he = tex(24, 60, lambda r, d: (r(0, 0, 24, 60, (206, 214, 210)), r(0, 18, 24, 1, (120, 126, 124)), r(20, 8, 1, 8, (110, 116, 116)), r(20, 21, 1, 11, (110, 116, 116)), r(3, 3, 6, 1, (170, 44, 40))), .02); coc = tex(22, 30, lambda r, d: (r(0, 0, 22, 30, (226, 224, 214)), r(0, 0, 22, 5, (70, 72, 78)), [r(2 + i * 5, 1, 3, 3, (206, 206, 200)) for i in range(4)], r(3, 9, 16, 12, (40, 44, 50)), r(3, 7, 16, 1, (140, 142, 144)), r(0, 24, 22, 1, (150, 150, 144))), .02)
    [caja(7968 + i * 25, G - 60, 24, 60, 56, 77, (200, 208, 204), f=he) for i in range(2)]; [caja(q, G - 30, 22, 30, z, z + 20, (206, 208, 204), f=T) for q, z, T in ((7944, 30, lava), (7970, 24, lava), (7996, 28, coc))]; carton(7776, 26); carton(7780, 27, 13, 9); carton(8019, 40, 16, 16)
    tubo_(7700, 0, 40, False); tubo_(7860, 10, 40, False); ventilador(7990, G - 84); tirados(7690, 8030, 16, [(206, 204, 190), (176, 134, 88), (60, 62, 70)])
def kiosco():
    """Copiado de las fotos de Cris: el mostrador curvo de madera con las golosinas adelante, la pared ranurada con las pantallas arriba, la pared roja con las
    heladeras de vidrio, los estantes blancos, las góndolas naranjas, la oscura de puntas redondas con las torres de packs y la claraboya. Sin marcas."""
    grupo('kiosco'); x0, x1 = CUARTOS['kiosco']; RO, OS, NA = (168, 44, 40), (70, 42, 32), (230, 112, 36); cuarto(x0, x1, RO, osc(RO, .78), (206, 204, 194), 'liso', False, 24); salida(8246, (60, 56, 58))
    # la pared ranurada, con lo que cuelga, y las pantallas
    def ran(r, d):
        r(0, 0, 112, 52, (196, 168, 128)); [r(0, y, 112, 1, (128, 100, 72)) for y in range(4, 52, 5)]
        for y in (4, 19, 34):
            a = 3
            while a < 106: b, h = int(azar(5, 9)), int(azar(8, 13)); k = elige(COL); (r(a + b / 2, y, 1, 2, (90, 90, 94)), r(a, y + 2, b, h, k), r(a, y + 2, b, 2, osc(k, 1.3)), r(a + 1, y + 6, b - 2, 3, elige(COL))) if azar(0, 1) < .8 else None; a += b + 1
    panel((8272, G - 72, FONDO - 1.4), (112, 0, 0), (0, 52, 0), (0, 0, -1), tex(112, 52, ran, .02), (.02, .06, 1, .3))
    COM = lambda k: lambda r, d: (r(1, 1, 24, 14, k), d.ellipse((3, 4, 12, 12), fill=(196, 130, 60)), r(4, 7, 8, 2, (90, 150, 70)), r(15, 3, 9, 2, (250, 240, 200)), r(15, 7, 7, 1, (250, 240, 200)), r(15, 10, 8, 3, (240, 200, 60)))
    for i, k in enumerate(((60, 30, 26), (30, 44, 70), (70, 26, 40))): pantalla(8280 + i * 32, G - 92, 26, 16, COM(k), prende=.95 if i != 1 else 0)
    # el mostrador: el frente escalonado de golosinas, con las puntas redondas
    def gol(w):
        def p(r, d):
            r(0, 0, w, 28, OS); r(0, 0, w, 2, osc(OS, 1.7))
            for y in (10, 18, 26): r(0, y, w, 1, osc(OS, 1.5)); a = 1; [(r(1 + q * 6, y - 5 + (q % 2), 5, 5 - (q % 2), k), r(1 + q * 6, y - 5 + (q % 2), 5, 1, osc(k, 1.35)), r(2 + q * 6, y - 3, 3, 1, elige(COL))) for q in range(w // 6) for k in (elige(COL),) if azar(0, 1) < .85]
        return tex(w, 28, p, .02)
    caja(8292, G - 28, 80, 28, 26, 46, OS, f=gol(80), m=(.03, .2, 1, .2)); [torre(x, 46, G - 28, G, 20, 20, OS, 14, True, gol(126), (.03, .2, 1, .2)) for x in (8292, 8372)]; caja(8280, G - 29.4, 104, 1.6, 27, 60, osc(OS, 1.5), m=(0, .4, 1, .1))
    caja(8316, G - 41, 15, 12, 34, 42, (60, 62, 68), f=tex(15, 12, lambda r, d: (r(0, 0, 15, 12, (60, 62, 68)), r(1, 1, 9, 5, (90, 150, 120)), [r(1 + i * 3, 8 + j * 2, 2, 1, (190, 190, 184)) for i in range(4) for j in range(2)]), 0), m=(.1, 0, 1, 0)); fr = una('frasco', lambda: tex(7, 9, lambda r, d: (r(1, 0, 5, 2, (170, 60, 48)), r(0, 2, 7, 7, (150, 170, 176)), [r(azar(1, 5), azar(4, 8), 1, 1, elige(COL)) for _ in range(12)]), 0)); [panel((x, G - 38.4, 36), (7, 0, 0), (0, 9, 0), (0, 0, -1), fr, (0, .1, 1, 0)) for x in (8294, 8302, 8310)]; luz_(8340, G - 29, 38)
    dia = tex(14, 10, lambda r, d: (r(0, 0, 14, 10, (212, 206, 186)), r(1, 1, 12, 2, (40, 40, 44)), r(1, 4, 6, 5, (120, 118, 110)), [r(8, 4 + i * 2, 5, 1, (120, 118, 110)) for i in range(3)]), 0); caja(8350, G - 32, 14, 2.4, 30, 40, (190, 184, 166), t=dia); panel((8350, G - 39, 40.6), (14, 0, 0), (0, 10, 0), (0, 0, -1), dia, (0, 0, 1, 0))
    # las heladeras rojas y, al lado, los estantes blancos
    [heladera(8420 + i * 27, 26, dice=s, hay=q) for i, (s, q) in enumerate(((None, .75), ('FRIO', .5), (None, .85)))]; caja(8506, G - 62, 60, 62, 66, 77, (226, 224, 216), f=estante(60, 62, 5, (232, 230, 222), (206, 200, 190), .8), m=(.02, .1, 1, .3)); caja(8420, G - 70, 80, 9, 62, 77, (232, 190, 56), f=tex(80, 9, lambda r, d: (r(0, 0, 80, 9, (232, 190, 56)), letrero(r, 'BEBIDAS', 20, 1, (120, 26, 24))), 0), m=(.3, 0, 1, 0))
    # las góndolas: la naranja escalonada y la oscura de puntas redondas
    for i, (h, z) in enumerate(((13, 14), (24, 22), (35, 30))): caja(8514, G - h, 52, h, z, z + 9, NA, f=tex(52, h, lambda r, d: (r(0, 0, 52, h, NA), llena(r, 1, 10, 50, (5, 8), .9, False), r(0, 10, 52, 2, osc(NA, 1.25)), [r(2 + q * 9, 10, 6, 2, (250, 248, 236)) for q in range(6)])), m=(.03, .1, 1, .2))
    q = 8596; torre(q, 34, G - 40, G, 15, 15, (44, 42, 46), 12, True, tex(96, 40, lambda r, d: (r(0, 0, 96, 40, (44, 42, 46)), [(llena(r, 0, y, 96, (5, 9), .85, False), r(0, y, 96, 2, (90, 88, 92))) for y in (12, 24, 36)]), .02), (.02, .15, 1, .2))
    pack = [una(('pack', i), lambda: tex(14, 9, lambda r, d: (r(0, 0, 14, 9, k), [r(a, 1, 2, 7, osc(k, 1.3)) for a in (1, 5, 9)], r(3, 3, 8, 3, (240, 228, 190))), 0)) for i, k in enumerate(((190, 146, 48), (60, 96, 150)))]
    [caja(a, G - 9 * (j + 1), 14, 8.6, z, z + 9, (150, 110, 50), f=pack[i], m=(0, .15, 1, .1)) for a, z, n, i in ((8618, 20, 5, 0), (8604, 12, 2, 1), (8396, 24, 4, 1), (8411, 26, 2, 0)) for j in range(n)]
    ventilador(8404, G - 86); letra_('KIOSCO', 8578, G - 92, (120, 26, 24), (240, 200, 60), 1, m=(.35, 0, 1, 0)); caja(8582, G - 62, 44, 24, 70, 77, (226, 224, 216), f=tex(44, 24, lambda r, d: (r(0, 0, 44, 24, (206, 200, 190)), [(llena(r, 1, y, 42, (5, 9), .8, False), r(0, y, 44, 2, (232, 230, 222))) for y in (11, 22)])), m=(.02, .1, 1, .3))
    # la claraboya, con la noche, y los tubos: uno solo prendido
    cara((8440, TECHO + .4, -30), (8510, TECHO + .4, -30), (8440, TECHO + .4, 30), (8510, TECHO + .4, 30), (0, 1, 0), tex(70, 60, lambda r, d: (r(0, 0, 70, 60, (96, 40, 36)), [r(3 + i * 22, 3 + j * 28, 20, 26, (54, 74, 116)) for i in range(3) for j in range(2)])), (.7, 0, 1, 0)); tubo_(8320, 0, 40); tubo_(8560, 6, 40, False); tirados(8280, 8630, 34, COL)
def ferre():
    grupo('ferre'); x0, x1 = CUARTOS['ferre']; cuarto(x0, x1, (116, 122, 108), (54, 82, 66), (124, 108, 86), 'madera'); salida(8846, (48, 84, 66)); FE, MD = (150, 156, 164), (138, 96, 56)
    def tablero(r, d): # las herramientas, colgadas
        r(0, 0, 128, 48, (150, 116, 76)); [r(x, y, 1, 1, (96, 70, 46)) for x in range(2, 128, 4) for y in range(2, 48, 4)]; r(0, 0, 128, 1, (190, 152, 104)); r(0, 47, 128, 1, (96, 70, 46))
        def mart(x, y): r(x + 2, y + 2, 2, 13, MD); r(x, y, 7, 3, FE); r(x, y, 2, 3, osc(FE, .7))
        def serr(x, y): d.polygon([(x, y + 1), (x + 18, y + 4), (x + 18, y + 7), (x, y + 7)], fill=FE); r(x - 5, y, 6, 8, MD); r(x - 3, y + 2, 2, 4, (150, 116, 76))
        def llav(x, y, n): r(x + 1, y + 2, 2, n, FE); r(x, y, 4, 3, FE); r(x + 1, y, 2, 1, (150, 116, 76)); r(x, y + n + 1, 4, 3, FE)
        def pinza(x, y): d.line([(x, y), (x + 3, y + 7), (x + 1, y + 14)], fill=(176, 50, 42)); d.line([(x + 5, y), (x + 1, y + 7), (x + 5, y + 14)], fill=(176, 50, 42)); r(x + 1, y, 3, 4, FE)
        [mart(6 + i * 11, 5) for i in range(3)]; serr(46, 6); serr(72, 6); [llav(96 + i * 6, 4, 15 - i * 2) for i in range(5)]; [pinza(6 + i * 10, 28) for i in range(4)]; serr(54, 27); serr(54, 37); [(r(80 + i * 5, 27, 3, 5, elige([(190, 50, 42), (220, 170, 60), (50, 90, 150)])), r(81 + i * 5, 32, 1, 9, FE)) for i in range(8)]
    panel((8900, G - 84, FONDO - .8), (128, 0, 0), (0, 48, 0), (0, 0, -1), tex(128, 48, tablero, .02), (0, .1, 1, .3))
    def cajones(r, d): r(0, 0, 100, 60, (70, 92, 78)); [(r(1 + i * 9, 1 + j * 7, 8, 6, osc((96, 120, 100), azar(.85, 1.12))), r(4 + i * 9, 5 + j * 7, 2, 1, (196, 170, 96)), r(3 + i * 9, 2 + j * 7, 4, 2, (214, 208, 188))) for i in range(11) for j in range(8)]
    caja(9060, G - 60, 100, 60, 64, 77, (70, 92, 78), f=tex(100, 60, cajones, .02), m=(0, .05, 1, .4)); mostrador(8906, 116, (112, 80, 50)); luz_(9006, G - 27, 40); caja(9060, G - 84, 100, 3, 64, 77, (112, 80, 50))
    lat = lambda x, y, z, k: (torre(x, z, y - 8, y, 3.6, 3.6, k, 8), torre(x, z, y - 8.4, y - 8, 3.9, 3.9, (170, 172, 176), 8)); PIN = ((190, 60, 48), (60, 100, 160), (220, 176, 70), (84, 140, 80), (226, 222, 206)); [lat(x, y, z, PIN[i % 5]) for i, (x, y, z) in enumerate([(8920, G - 27, 40), (8930, G - 27, 42), (9176, G, 26), (9185, G, 28), (9194, G, 25), (9180, G - 8.4, 27), (9190, G - 8.4, 27)] + [(9066 + i * 9, G - 84, 70) for i in range(10)])]
    for i, k in enumerate(((150, 156, 164), (112, 96, 70), (176, 60, 44), (112, 96, 70), (60, 100, 160))): tubo((9172 + i * 8, G - 56, 75), (9172 + i * 8, G, 68), .8, k); caja(9169 + i * 8, G - 9, 7, 9, 66, 69, FE if i % 2 else (96, 98, 104))
    # el banco con la morsa y la sierra, donde se recorta la escopeta (negocios.gd, MORSA)
    caja(9034, G - 17, 46, 3, 24, 44, (150, 108, 66), (0, .1, 1, .2)); [caja(a, G - 14, 3, 14, b, b + 3, (112, 78, 46)) for a in (9036, 9075) for b in (26, 39)]; caja(9037, G - 5, 40, 2, 27, 41, (112, 78, 46))
    caja(9049, G - 19, 10, 2, 26, 36, (44, 78, 104)); caja(9049, G - 24, 4, 5, 26, 34, (60, 100, 132)); caja(9055, G - 24, 4, 5, 26, 34, (60, 100, 132)); caja(9049, G - 24.6, 10, .8, 26, 30, FE); tubo((9059, G - 20, 28), (9066, G - 20, 28), .9, FE); tubo((9065, G - 23, 28), (9065, G - 17, 28), .6, FE)
    torre(9072, 36, G - 23, G - 17, 3.4, 3.4, (150, 60, 48), 8); [torre(9043 + i * 13, 34, G - 5 - 5, G - 5, 5, 5, k, 10) for i, k in enumerate(((176, 134, 60), (60, 84, 60)))] # los rollos de cable
    caja(9114, G - 14, 36, 14, 26, 44, (112, 92, 70), f=tex(36, 14, lambda r, d: (r(0, 0, 36, 14, (112, 92, 70)), [r(a, 0, 1, 14, (76, 60, 44)) for a in range(0, 36, 6)]))); [tubo((9118 + i * 6, G - 13, 30), (9120 + i * 7, G - 34, 34), .7, elige([MD, FE])) for i in range(5)]
    letra_('FERRETERIA', 8902, G - 101, (236, 236, 224), (36, 84, 60), 2); caja(8958, G - 30, 22, 3, 34, 42, (64, 70, 84)); tubo_(8980, 0, 40, False); tirados(8890, 9210, 18, [FE, (96, 98, 104), (138, 96, 56)])
def foto():
    grupo('foto'); x0, x1 = CUARTOS['foto']; cuarto(x0, x1, (120, 104, 116), (76, 58, 72), (118, 92, 74), 'madera'); salida(9446, (70, 52, 66))
    def retr(r, d, x, y, w, h, i):
        r(x, y, w, h, elige([(150, 112, 62), (60, 46, 42), (176, 172, 160)])); f = elige([(112, 134, 156), (150, 130, 104), (92, 112, 92), (164, 150, 136)]); r(x + 1, y + 1, w - 2, h - 2, f); n = 1 + i % 3 if w > 14 else 1
        for q in range(n): a = int(x + w / 2 + (q - (n - 1) / 2) * 5) - 1; k = elige([(178, 60, 52), (232, 228, 214), (56, 74, 110), (110, 84, 60)]); b = y + int(h * .3); r(a, b, 3, 3, (214, 172, 140)); r(a, b - 1, 3, 1, (56, 40, 32)); r(a - 1, b + 3, 5, y + h - 1 - b - 3, k)
    def pared_(r, d):
        i = 0
        for y in (0, 20, 40):
            x = 0
            while x < 132: w, h = int(azar(12, 22)), int(azar(13, 18)); (retr(r, d, x, y + 18 - h, w, h, i)) if x + w < 140 else None; x += w + 3; i += 1
    panel((9490, G - 92, FONDO - .8), (140, 0, 0), (0, 58, 0), (0, 0, -1), tex(140, 58, pared_, .02), (0, .1, 1, .2)); mostrador(9492, 104, (96, 66, 74), vidrio=lambda r, d, x, y, w, h: [(r(x + 3 + i * 13, y + 4, 8, 6, (40, 40, 46)), r(x + 5 + i * 13, y + 5, 4, 4, (110, 120, 136)), r(x + 4 + i * 13, y + 3, 3, 1, (90, 90, 98))) for i in range(7)]); luz_(9582, G - 27, 40); letra_('FOTO', 9466, G - 88, (246, 240, 226), (150, 52, 70)); caja(9516, G - 32, 12, 5, 36, 42, (60, 62, 68))
    [tubo((9630, G - 38, 36), (9630 + a, G, 36 + b), .5, (60, 60, 66)) for a, b in ((-7, -4), (7, -4), (0, 8))]; caja(9626, G - 44, 8, 6, 32, 40, NEGRO); torre(9636, 36, G - 43, G - 39, 1.5, 1.5, (90, 100, 120), 6); caja(9606, G - 18, 9, 2, 50, 60, (150, 60, 50)); [caja(a, G - 16, 1.2, 16, b, b + 1.2, (70, 48, 34)) for a in (9607, 9613) for b in (51, 58)]; plano((9604, G - 70, 74), (46, 0, 0), (0, 70, 0), (0, 0, -1), (92, 106, 122)) # la silla y el telón de los retratos
    # el tabique, y atrás el cuarto oscuro: la luz roja, las cubetas y las fotos colgadas
    TA = (84, 68, 80); panel((9664, TECHO, 6), (0, 0, FONDO - 6), (0, ALTO, 0), (-1, 0, 0), tex(72, ALTO, lambda r, d: (r(0, 0, 72, ALTO, TA), [r(a, 0, 1, ALTO, osc(TA, .75)) for a in range(0, 72, 10)])), (0, 0, 1, .3)); plano((9664, TECHO, 5.6), (4, 0, 0), (0, ALTO, 0), (0, 0, -1), osc(TA, 1.2)); plano((9668, TECHO, FONDO), (0, 0, 6 - FONDO), (0, ALTO, 0), (1, 0, 0), osc(TA, .6)); cor = tex(16, 66, lambda r, d: [r(a, 0, 4, 66, osc((56, 30, 40), .7 + .6 * ((a // 4) % 2))) for a in range(0, 16, 4)]); panel((9668, G - 66, 5), (16, 0, 0), (0, 66, 0), (0, 0, -1), cor, (0, 0, 1, .3)); caja(9668, G - 69, 34, 2, 4, 6, (110, 100, 96))
    mostrador(9702, 92, (62, 50, 54), 26, 36, 56); [caja(x, G - 29, 17, 3, 40, 52, k, t=liso((120, 60, 56))) for x, k in ((9706, (190, 186, 176)), (9728, (170, 60, 52)), (9750, (190, 186, 176)))]
    caja(9780, G - 52, 3, 26, 48, 52, (70, 72, 78)); caja(9774, G - 56, 14, 8, 44, 52, (50, 52, 58)); cable((9668, G - 72, 58), (9818, G - 72, 58), 4); foti = tex(9, 12, lambda r, d: (r(0, 0, 9, 12, (232, 224, 212)), r(1, 1, 7, 8, (104, 92, 96)), r(2, 4, 2, 5, (60, 50, 56)), r(5, 5, 2, 4, (150, 130, 126))), .02); yc = lambda x: G - 71 + 4 * 4 * (x - 9668) / 150 * (1 - (x - 9668) / 150)
    for x in (9690, 9704, 9718, 9732, 9766, 9780, 9794): panel((x, yc(x), 57.6), (9, 0, 0), (0, 12, 0), (0, 0, -1), foti, (.05, 0, 1, 0)); caja(x + 4, yc(x) - 1, 1, 3, 57, 57.6, (190, 160, 100))
    panel((9748, yc(9748), 57.2), (9, 0, 0), (0, 12, 0), (0, 0, -1), tex(9, 12, lambda r, d: (r(0, 0, 9, 12, (246, 240, 228)), r(1, 1, 7, 8, (120, 110, 126)), r(2, 6, 2, 3, (50, 60, 44)), r(4, 7, 3, 2, (74, 44, 30)), r(5, 2, 2, 5, (176, 150, 130)))), (.16, 0, 1, 0)); caja(9702, G - 58, 40, 2, 70, 77, (62, 50, 54)); [torre(9706 + i * 8, 73, G - 66, G - 58, 2.4, 2.4, elige([(120, 70, 40), (60, 62, 70), (190, 186, 176)]), 6) for i in range(5)]
    torre(9742, 40, TECHO, TECHO + 9, .4, .4, (30, 30, 34), 4); torre(9742, 40, TECHO + 9, TECHO + 14, 1.5, 3, (255, 60, 44), 8, True, None, (1.8, 0, 0, 0)); tirados(9480, 9650, 12, [(232, 226, 210), (60, 56, 60)]); tirados(9690, 9810, 8, [(232, 226, 210)])
def super_():
    """El Súper Express por dentro (inventado; Cris: "con pasillos y góndolas y un área de heladeras y tres cajas de cobro"). Es más hondo que los demás: los
    pasillos se van para el fondo. A la izquierda la puerta y las cajas, en el medio las góndolas, a la derecha las heladeras y la puerta del depósito."""
    grupo('super'); x0, x1 = CUARTOS['super']; xm = 10452; NA, CR, GR_ = (240, 92, 36), (206, 200, 186), (70, 72, 80)
    muro(x0, xm, HONDO, CR, NA); muro(xm, x1, FONDO, CR, NA); suelo(x0, xm, HONDO, (196, 194, 184), 'liso', 20, (0, .34, 1, .2)); suelo(xm, x1, FONDO, (196, 194, 184), 'liso', 20, (0, .34, 1, .2)); techo(x0, x1, HONDO, (92, 94, 98)); L = tex(200, ALTO, lambda r, d: (r(0, 0, 200, ALTO, osc(CR, .9)), r(0, 72, 200, ALTO - 72, osc(NA, .8)), r(0, 70, 200, 2, NA)))
    for x, h, a, b in ((x0, 1, CERCA, -60), (x0, 1, -60, 120), (x0, 1, 120, HONDO), (xm, -1, FONDO, HONDO), (x1, -1, CERCA, -60), (x1, -1, -60, FONDO)): costado(L, x, TECHO, a, b, h)
    for z in range(30, HONDO, 90): caja(x0, TECHO, (xm if z > FONDO else x1) - x0, 4, z, z + 5, (60, 62, 68)) # las vigas de chapa
    [tubo_(x, z, 40, p, TECHO + 8) for x, z, p in ((10040, -20, 0), (10120, -20, 1), (10250, -20, 0), (10350, -20, 1), (10480, -20, 0), (10590, -20, 1), (10060, 130, 1), (10190, 130, 0), (10300, 130, 1), (10390, 130, 0), (10120, 230, 0), (10250, 230, 1), (10360, 230, 0))]
    # la puerta, en un cancel de vidrio, y los canastos
    caja(10026, G - 74, 40, 74, 66, 72, GR_, f=tex(40, 74, lambda r, d: (r(0, 0, 40, 74, GR_), r(2, 2, 36, 10, (24, 34, 58)), r(3, 14, 16, 58, (26, 36, 62)), r(21, 14, 16, 58, (30, 42, 70)), d.line([(5, 60), (15, 18)], fill=(50, 68, 106)), d.line([(24, 64), (34, 22)], fill=(50, 68, 106)), r(18, 40, 1, 10, ACERO), r(21, 40, 1, 10, ACERO), r(3, 32, 16, 2, NA), r(21, 32, 16, 2, NA))), m=(.08, .3, 1, .1)); letra_('SALIDA', 10023, G - 88, (240, 246, 236), (36, 120, 70), 1, 70, (.8, 0, 1, 0))
    can = una('canasto', lambda: tex(16, 5, lambda r, d: (r(0, 0, 16, 5, (190, 44, 40)), [r(a, 1, 1, 3, (110, 24, 24)) for a in range(1, 16, 2)]), 0)); [caja(10076, G - 4 - i * 3.4, 16, 5, 46, 56, (170, 40, 36), f=can) for i in range(7)]; caja(10012, G - 5, 16, 5, 18, 28, (170, 40, 36), f=can)
    # las tres cajas
    def caja_(x, n, prende):
        k = (222, 218, 206); caja(x, G - 22, 48, 22, 26, 40, k, f=tex(48, 22, lambda r, d: (r(0, 0, 48, 22, k), r(0, 0, 48, 2, (60, 62, 68)), r(0, 7, 48, 3, NA), r(0, 19, 48, 3, (70, 70, 76)), r(30, 12, 14, 5, osc(k, .85)))), t=tex(48, 14, lambda r, d: (r(0, 0, 48, 14, (170, 170, 166)), r(2, 2, 26, 10, (34, 34, 38)))), m=(0, .2, 1, .2))
        caja(x + 30, G - 32, 11, 10, 31, 38, (56, 58, 64), f=tex(11, 10, lambda r, d: (r(0, 0, 11, 10, (56, 58, 64)), r(1, 1, 7, 4, (110, 190, 150) if prende else (40, 48, 48)), [r(1 + i * 2, 7, 1, 1, (200, 200, 196)) for i in range(4)]), 0), m=(.5 if prende else 0, 0, 1, 0)); tubo((x + 45, G - 22, 38), (x + 45, G - 52, 38), .6, ACERO)
        s = 'CAJA ' + n; w = largo(s) + 6; caja(x + 45 - w / 2, G - 64, w, 13, 36, 39, NA, f=tex(w, 13, lambda r, d: (r(0, 0, w, 13, NA if prende else osc(NA, .5)), letrero(r, s, 3, 3, (255, 250, 236) if prende else (170, 150, 140))), 0), m=(.9 if prende else 0, 0, 1, 0))
        caja(x + 2, G - 34, 12, 34, 44, 52, GR_, f=una('golosinero', lambda: estante(12, 34, 4, GR_, (40, 40, 44), .95)), m=(.02, .05, 1, .2)) # el golosinero de la fila
    [caja_(x, n, p) for x, n, p in ((10102, '1', False), (10168, '2', False), (10234, '3', True))]
    tik = tex(5, 16, lambda r, d: (r(0, 0, 5, 16, (244, 242, 234)), [r(1, y, 3, 1, (120, 120, 124)) for y in range(1, 16, 2)]), 0); panel((10268, G - 24, 30.4), (5, 0, 0), (0, 16, 0), (0, 0, -1), tik, (.15, 0, 1, 0)); plano((10266, G - .5, 26), (5, 0, 0), (0, 0, -34), (0, -1, 0), (244, 242, 234), (.08, 0, 1, 0)) # el ticket, que sigue por el piso
    # las góndolas: puntera hacia la cámara, y los pasillos que se van para el fondo
    for i, (x, s) in enumerate(((10082, 'PAN'), (10158, 'YERBA'), (10234, 'FIDEOS'), (10310, 'LATAS'), (10386, 'LIMPIEZA'))): # atrás de las cajas y en el medio
        z = 92 if x < 10300 else 40; hay = (.8, .7, .85, .6, .75)[i]; gondola(x, 30, z, z + 84, GR_, 4, 46, hay); gondola(x, 30, z + 104, HONDO - 34, GR_, 4, 46, hay); caja(x - .6, G - 49, 31.2, 3, z - .6, z + 84, NA, m=(.1, .1, 1, 0)); caja(x - .6, G - 49, 31.2, 3, z + 104, HONDO - 34, NA, m=(.1, .1, 1, 0))
        w = largo(s) + 8; caja(x + (53 if x < 10300 else 15) - w / 2, G - 82, w, 12, z + 50, z + 52, NA, f=tex(w, 12, lambda r, d: (r(0, 0, w, 12, (250, 246, 236)), r(0, 0, w, 2, NA), letrero(r, s, 4, 4, (180, 50, 24))), 0), m=(.18, 0, 1, 0)); [tubo((x + (53 if x < 10300 else 15) + q, TECHO, z + 51), (x + (53 if x < 10300 else 15) + q, G - 82, z + 51), .3, (120, 122, 126)) for q in (-10, 10)]
    for x, k in ((10312, (232, 190, 56)), (10388, (206, 52, 44))): caja(x, G - 60, 26, 11, 38, 40, k, f=tex(26, 11, lambda r, d: (r(0, 0, 26, 11, k), letrero(r, '2X4', 4, 2, (255, 250, 236) if k[1] < 100 else (150, 30, 26))), 0), m=(.12, 0, 1, 0))
    # al fondo, la heladera mural de lácteos y fiambres
    for x in range(10010, xm - 60, 110): caja(x, G - 52, 106, 52, HONDO - 20, HONDO - 2, (220, 220, 214), f=estante(106, 52, 4, (226, 226, 220), (150, 168, 170), .55, [(236, 232, 220), (120, 160, 200), (226, 200, 130), (196, 90, 80)]), m=(.42, .1, 1, .1))
    letra_('LACTEOS Y FIAMBRES', 10110, G - 109, (255, 250, 236), NA, 2, HONDO - 1, (.3, 0, 1, 0))
    # las heladeras rojas, la de los helados y el depósito
    letra_('BEBIDAS', 10490, G - 84, (255, 250, 236), NA, 2, m=(.3, 0, 1, 0)); [heladera(10462 + i * 27, 26, hay=q, prende=l) for i, (q, l) in enumerate(((.8, .5), (.7, .5), (.06, .5), (.04, .5), (.75, 0)))]
    letra_('AGUA', 10520, G - 67, (240, 248, 250), (40, 96, 160), 1, FONDO - 18.6, (.35, 0, 1, 0))
    caja(10474, G - 22, 52, 22, 22, 42, (226, 226, 222), f=tex(52, 22, lambda r, d: (r(0, 0, 52, 22, (226, 226, 222)), r(0, 3, 52, 4, (60, 120, 180)), letrero(r, 'HELADOS', 6, 10, (30, 70, 130)), r(0, 20, 52, 2, (90, 92, 96)))), t=tex(52, 20, lambda r, d: (r(0, 0, 52, 20, (190, 196, 196)), r(2, 2, 23, 16, (70, 96, 110)), r(27, 2, 23, 16, (70, 96, 110)), d.line([(5, 16), (12, 3)], fill=(150, 176, 186)))), m=(.05, .2, 1, .1))
    caja(10614, G - 62, 34, 62, 74, FONDO, GR_, f=tex(34, 62, lambda r, d: (r(0, 0, 34, 62, osc(GR_, .6)), [(r(a, 2, 14, 60, (150, 152, 150)), r(a, 2, 14, 1, (190, 192, 190)), r(a + 4, 9, 6, 9, (30, 36, 42)), r(a, 48, 14, 9, (110, 112, 112))) for a in (2, 18)]))); letra_('DEPOSITO', 10604, G - 78, (240, 236, 220), GR_)
    pack = una('pack-super', lambda: tex(16, 8, lambda r, d: (r(0, 0, 16, 8, (196, 60, 48)), [r(a, 1, 2, 6, (226, 96, 70)) for a in (1, 5, 9, 13)], r(4, 3, 8, 2, (240, 228, 190))), 0)); [caja(a, G - 8 * (j + 1), 16, 7.6, z, z + 10, (160, 50, 40), f=pack, m=(0, .15, 1, .1)) for a, z, n in ((10544, 20, 5), (10561, 22, 3), (10358, 30, 2)) for j in range(n)]
    [caja(10586 + a, G - 3 - q, 22, 3 if not q else 12, 28, 46, (150, 112, 70) if not q else (176, 134, 88)) for a, q in ((0, 0), (0, 12))]; carton(10592, 30, 13, 10); carton(10630, 44, 20, 15)
    # los changuitos
    ch = una('chango', lambda: tex(24, 22, lambda r, d: ([d.line([(1 + i * 3, 2), (4 + i * 2.5, 13)], fill=(176, 180, 186)) for i in range(8)], [d.line([(1 + i, 2 + i * 4), (23 - i, 2 + i * 4)], fill=(176, 180, 186)) for i in range(3)], r(20, 1, 4, 1, NA), r(4, 13, 17, 1, (150, 152, 158)), d.line([(20, 13), (22, 19)], fill=(150, 152, 158)), r(4, 18, 18, 1, (150, 152, 158)), r(5, 19, 3, 3, (30, 30, 34)), r(18, 19, 3, 3, (30, 30, 34))), 0)); [panel((x, G - 22, z), (24, 0, 0), (0, 22, 0), (0, 0, -1), ch, (0, .4, 1, 0)) for x, z in ((10346, 14), (10346, 24), (10298, 70))]
    tirados(10080, 10640, 46, COL + [(244, 242, 234)], 74); tirados(10060, 10440, 30, COL, 260)


if __name__ == '__main__':
    nuevo(2470); MOV = suelas(); tele(); kiosco(); ferre(); foto(); super_(); L = lambda x, h, z, e: ((x, G - h, z), e)
    if os.environ.get('VER'):
        import pickle; pickle.dump((GRUPOS, AT.copy()), open('/tmp/v/negocios.pkl', 'wb')); sys.exit()
    guarda('negocios', [('suelas', None, [L(7200, 40, 26, 11000), L(7300, 60, 10, 5000), L(7120, 60, -110, 5000), L(7310, 60, -110, 4000)], (1., .72, .38), False), ('tele', None, [L(PANTALLA, 40, 20, 13000), L(7680, 80, -30, 5000), L(7800, 50, -110, 5000)], (.56, .74, 1.), False), ('kiosco', None, [L(8340, 90, 4, 9000), L(8346, 42, 24, 5000), L(8460, 40, 30, 8000), L(8590, 70, 0, 7000), L(8400, 50, -120, 5000)], (1., .84, .66), False),
        ('ferre', None, [L(9006, 40, 26, 12000), L(9150, 60, 0, 6000), L(8960, 60, -110, 5000), L(9140, 60, -110, 4000)], (1., .74, .42), False), ('foto', None, [L(9582, 40, 26, 10000), L(9742, 92, 24, 9000), L(9560, 60, -110, 4000), L(9740, 60, -110, 3000)], (1., .42, .3), False),
        ('super', None, [L(10140, 92, -16, 9000), L(10370, 92, -16, 9000), L(10610, 92, -16, 8000), L(10080, 92, 134, 9000), L(10320, 92, 134, 9000), L(10270, 92, 234, 9000), L(10520, 40, 40, 5000)], (.92, 1., .9), False)], 1536, 1024, lambda k, p: .3, MUESTRAS, tuple(MOV), MOV)
