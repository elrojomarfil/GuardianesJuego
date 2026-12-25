"""Los negocios de la calle del Cap. 5 a los que se puede entrar (scripts/negocios.gd): la relojería, el de electrodomésticos, el kiosco, la ferretería y la
casa de fotos. Cada uno es un cuarto en su propio lugar de las x, como los del hospital.
   MUESTRAS=48 python herramientas/modelar_negocios.py      después: aligera.py y armar_malla.gd -- negocios"""
import os
from modelar_cap5 import *

MUESTRAS = int(os.environ.get('MUESTRAS', 48))
FONDO, TECHO = 78, 38
CUARTOS = {'reloj': (7000, 7400), 'tele': (7600, 8040), 'kiosco': (8200, 8520), 'ferre': (8800, 9220), 'foto': (9400, 9820)}
GRANDE = 7296 ## el reloj de pie que anda
PANTALLA = 7842 ## el televisor prendido


def cuarto(x0, x1, pared_, zocalo, piso_, guarda_=None, damero=True):
    k, z = pared_, zocalo; w = x1 - x0
    def muro(r, d):
        r(0, 0, w, 145, k); [r(azar(0, w), azar(0, 90), azar(10, 46), azar(2, 7), osc(k, azar(.92, 1.05))) for _ in range(w // 5)]; r(0, 96, w, 49, z); [r(a, 96, 1, 49, osc(z, .78)) for a in range(0, w, 14)]; r(0, 94, w, 3, osc(z, 1.3)); r(0, 138, w, 7, osc(z, .55))
        if guarda_: [r(a, 8, 6, 3, guarda_) for a in range(0, w, 12)]
        for _ in range(w // 60): a = azar(0, w); [r(a + azar(-1, 1), i * 4, azar(1, 4), 4, osc(k, .82)) for i in range(int(azar(4, 16)))]
    panel((x0, TECHO, FONDO), (w, 0, 0), (0, 145, 0), (0, 0, -1), tex(w, 145, muro, .03), (0, .06, 1, .4))
    def suelo(r, d):
        for y in range(0, 200, 20):
            for x in range(0, 240, 20):
                if damero: r(x, y, 20, 20, osc(piso_ if (x // 20 + y // 20) % 2 else osc(piso_, .72), azar(.93, 1.05))); r(x, y, 20, 1, osc(piso_, .62)); r(x, y, 1, 20, osc(piso_, .62))
                else: r(x, y, 20, 20, osc(piso_, azar(.9, 1.08))); r(x, y + 9, 20, 1, osc(piso_, .66)); r(x + (y // 10 % 2) * 10, y, 1, 10, osc(piso_, .66))
        [r(azar(0, 230), azar(0, 196), azar(3, 20), azar(1, 3), osc(piso_, azar(.6, .9))) for _ in range(50)]
    tile(tex(240, 200, suelo, .04), x0, x1, -116, FONDO, m=(0, .22, 1, .25)); cie = osc(k, .7); [plano((x, TECHO, FONDO), (min(120, x1 - x), 0, 0), (0, 0, -116 - FONDO), (0, 1, 0), cie, (0, 0, 1, .2)) for x in range(x0, x1, 120)]
    L_ = tex(200, 145, lambda r, d: (r(0, 0, 200, 145, osc(k, .88)), r(0, 96, 200, 49, osc(z, .85)), r(0, 94, 200, 3, osc(z, 1.1)))); costado(L_, x0, TECHO, -116, FONDO, 1); costado(L_, x1, TECHO, -116, FONDO, -1)
def salida(x, k=(86, 62, 44)):
    """La puerta de calle: de vidrio repartido, y afuera, la noche."""
    def p(r, d): r(0, 0, 48, 100, osc(k, .6)); r(3, 3, 42, 97, k); r(8, 9, 32, 52, (26, 36, 62)); d.polygon([(10, 60), (22, 9), (30, 9), (18, 60)], fill=(44, 60, 96)); r(23, 9, 2, 52, k); r(8, 33, 32, 2, k); r(8, 68, 32, 24, osc(k, .82)); r(39, 60, 3, 7, (206, 174, 96)); r(11, 14, 10, 6, (214, 206, 186)); r(12, 16, 8, 1, (150, 40, 36))
    panel((x - 24, G - 100, FONDO - .6), (48, 0, 0), (0, 100, 0), (0, 0, -1), tex(48, 100, p, .03), (.06, .12, 1, .3))
def mostrador(x, w, k, h=38, z0=34, z1=58, vidrio=None):
    def p(r, d):
        r(0, 0, w, h, k); r(0, 0, w, 3, osc(k, 1.35)); r(0, h - 4, w, 4, osc(k, .5))
        if vidrio: r(3, 5, w - 6, 17, (34, 44, 52)); vidrio(r, d, 4, 6, w - 8, 15); d.line([(12, 21), (22, 5)], fill=(120, 140, 150)); d.line([(w - 34, 21), (w - 24, 5)], fill=(120, 140, 150)); r(0, 22, w, 2, osc(k, 1.2))
        [r(a, 24 if vidrio else 4, 1, h, osc(k, .7)) for a in range(0, w, 26)]
    caja(x, G - h, w, h, z0, z1, k, f=tex(w, h, p, .03), m=(0, .12, 1, .4))
def luz_(x, y, z): torre(x, z, y - 3, y, 3.6, 4.4, (60, 62, 60), 6); torre(x, z, y - 13, y - 3, 3, 3, (255, 208, 120), 6, False, None, (1.9, 0, 0, 0)); torre(x, z, y - 17, y - 13, 1.4, 3.8, (60, 62, 60), 6)
def tirados(x0, x1, n, ks):
    for _ in range(n): x, z, a, b = azar(x0, x1), azar(-46, 60), azar(4, 10), azar(3, 8); plano((x, G - .4, z + b), (a, 0, 0), (0, 0, -b), (0, -1, 0), elige(ks), (0, 0, 1, 0))
def letra_(s, x, y, k, fondo, e=2, z=FONDO - 1.2, m=(.12, 0, 1, 0)): w = largo(s, e) + 14; caja(x, y, w, 7 * e + 8, z - 2, z, fondo, f=tex(w, 7 * e + 8, lambda r, d: (r(0, 0, w, 7 * e + 8, fondo), r(1, 1, w - 2, 1, osc(fondo, 1.4)), letrero(r, s, 7, 4, k, e)), .02), m=m)

# ---------- los cinco ----------
def esfera(d, r, x, y, n, marco, cara_=(230, 226, 208), aguja=(24, 22, 26)):
    """Un reloj de pared, con las 2:47."""
    d.ellipse((x - n, y - n, x + n, y + n), fill=marco); d.ellipse((x - n + 2, y - n + 2, x + n - 2, y + n - 2), fill=cara_)
    for a in np.arange(0, 6.28, math.tau / (12 if n > 9 else 4)): r(round(x + (n - 3.4) * math.cos(a)), round(y + (n - 3.4) * math.sin(a)), 1, 1, osc(cara_, .5))
    if aguja: h, mi = math.radians(83.5 - 90), math.radians(282 - 90); d.line([(x, y), (x + math.cos(h) * n * .42, y + math.sin(h) * n * .42)], fill=aguja, width=2 if n > 9 else 1); d.line([(x, y), (x + math.cos(mi) * n * .68, y + math.sin(mi) * n * .68)], fill=aguja)
def reloj():
    grupo('reloj'); x0, x1 = CUARTOS['reloj']; cuarto(x0, x1, (112, 96, 76), (92, 58, 36), (128, 96, 62), damero=False); salida(7046); MA = (108, 68, 40)
    def pared_(r, d): # la pared entera de relojes
        R2 = [(16, 14, 11, (150, 110, 60)), (44, 20, 14, (60, 62, 70)), (74, 12, 9, (170, 60, 48)), (98, 24, 13, (180, 150, 80)), (126, 12, 9, (52, 74, 92)), (150, 22, 14, (116, 74, 44)), (22, 46, 14, (70, 60, 52)), (56, 54, 10, (190, 170, 120)), (82, 50, 13, (92, 60, 38)), (112, 56, 10, (170, 172, 176)), (136, 52, 9, (150, 110, 60)), (10, 76, 8, (170, 60, 48)), (42, 80, 11, (150, 110, 60)), (70, 78, 9, (60, 62, 70)), (98, 82, 11, (116, 74, 44)), (154, 60, 8, (180, 150, 80))]
        for x, y, n, k in R2: esfera(d, r, x, y, n, k)
        d.polygon([(118, 74), (132, 64), (146, 74)], fill=(92, 58, 36)); r(120, 74, 24, 20, (120, 80, 48)); esfera(d, r, 132, 84, 7, (70, 44, 28)); r(131, 68, 3, 4, (30, 24, 22)); [r(a, 94, 1, 8, (120, 116, 110)) for a in (127, 137)]; r(126, 101, 3, 4, (92, 70, 44)); r(136, 99, 3, 4, (92, 70, 44)) # el cucú
    panel((7092, 48, FONDO - .8), (166, 0, 0), (0, 108, 0), (0, 0, -1), tex(166, 108, pared_, .01), (.03, .06, 1, 0))
    def pie(dibuja_cara): # los de pie
        def p(r, d): r(0, 0, 34, 116, osc(MA, .7)); d.polygon([(0, 12), (17, 0), (33, 12)], fill=osc(MA, 1.2)); r(2, 12, 30, 28, MA); esfera(d, r, 17, 26, 12, (196, 160, 84), aguja=dibuja_cara); r(5, 42, 24, 50, MA); r(8, 45, 18, 44, (22, 18, 18)); r(1, 94, 32, 22, MA); r(4, 97, 26, 15, osc(MA, .8)); [r(a, 12, 1, 104, osc(MA, 1.25)) for a in (2, 31)]
        return tex(34, 116, p, .02)
    for x, q in ((7322, (24, 22, 26)), (GRANDE - 17, None), (7361, (24, 22, 26))): caja(x, G - 116, 34, 116, 56, 77, MA, f=pie(q), m=(0, .12, 1, .3))
    [(plano((x - .6, G - 68, 55.6), (1.4, 0, 0), (0, 22, 0), (0, 0, -1), (180, 150, 80)), torre(x, 55.8, G - 47, G - 42, 3, 3, (196, 160, 84), 6)) for x in (7339, 7378)]
    mostrador(7110, 130, (104, 66, 40), vidrio=lambda r, d, x, y, w, h: [esfera(d, r, int(x + 6 + i * 11), int(y + 8 + (i % 2) * 2), 4, elige([(190, 160, 90), (170, 172, 178)])) for i in range(w // 11)])
    luz_(7222, G - 38, 46); caja(7136, G - 44, 20, 6, 42, 52, (62, 64, 70)); caja(7168, G - 50, 14, 12, 42, 50, (150, 110, 60), f=tex(14, 12, lambda r, d: (r(0, 0, 14, 12, (150, 110, 60)), esfera(d, r, 7, 6, 5, (90, 62, 34))), 0)); letra_('RELOJES', 7112, 41, (232, 206, 140), (52, 34, 28)); tirados(7090, 7390, 10, [(206, 200, 180), (180, 150, 80), (150, 152, 158)])
    # el que anda: las agujas y el péndulo se mueven solos
    y = G - 116 + 26; grupo('reloj-hora'); plano((GRANDE - .9, y - 5.5, 55.2), (2, 0, 0), (0, 6, 0), (0, 0, -1), (24, 22, 26), (0, 0, 1, 0)); grupo('reloj-min'); plano((GRANDE - .6, y - 9, 54.9), (1.4, 0, 0), (0, 10, 0), (0, 0, -1), (24, 22, 26), (0, 0, 1, 0))
    grupo('reloj-seg'); plano((GRANDE - .5, y - 9, 54.6), (1, 0, 0), (0, 11, 0), (0, 0, -1), (176, 44, 36), (.2, 0, 1, 0)); grupo('reloj-pendulo'); plano((GRANDE - .6, G - 70, 55.4), (1.4, 0, 0), (0, 25, 0), (0, 0, -1), (206, 172, 92), (.1, 0, 1, 0)); torre(GRANDE, 55.2, G - 48, G - 41, 3.6, 3.6, (226, 190, 104), 8, m=(.12, .2, 1, 0))
    return {'reloj-hora': (GRANDE, y, 55), 'reloj-min': (GRANDE, y, 55), 'reloj-seg': (GRANDE, y, 54), 'reloj-pendulo': (GRANDE, G - 70, 55)}
def tv(r, d, x, y, w, h, k=(70, 48, 34), vidrio=(30, 36, 42)):
    """Un televisor de los de caja de madera."""
    r(x, y, w, h, k); r(x, y, w, 1, osc(k, 1.5)); d.rounded_rectangle((x + 2, y + 2, x + w - 9, y + h - 3), 2, fill=vidrio); d.line([(x + 5, y + h - 6), (x + 10, y + 5)], fill=osc(vidrio, 1.8)); [r(x + w - 6, y + 3 + i * 4, 3, 2, (170, 172, 176)) for i in range(3)]; [r(x + w - 6, y + h - 5 + i, 4, 1, osc(k, .5)) for i in (0, 2)]
def tele():
    grupo('tele'); x0, x1 = CUARTOS['tele']; cuarto(x0, x1, (92, 108, 116), (64, 72, 84), (150, 152, 146)); salida(7646, (84, 92, 100)); letra_('AUDIO TV HOGAR', 7700, 41, (240, 240, 232), (32, 64, 140), 2)
    def estante(filas):
        def p(r, d):
            r(0, 0, 124, 104, (58, 62, 68)); r(0, 0, 124, 2, (96, 100, 108))
            for j in range(3):
                y = 4 + j * 34; r(0, y + 29, 124, 4, (120, 124, 130)); x = 4
                for w, k in filas[j]: tv(r, d, x, y + 29 - int(w * .72), w, int(w * .72), k); x += w + 4
        return tex(124, 104, p, .02)
    M1, M2, M3 = (92, 62, 40), (44, 46, 52), (150, 150, 146)
    for x, f in ((7696, (((36, M1), (30, M2), (34, M1)), ((30, M3), (36, M1), (34, M2)), ((38, M1), (34, M1), (28, M3)))), (7898, (((34, M2), (36, M1), (30, M3)), ((36, M1), (30, M1), (34, M2)), ((30, M2), (38, M1), (32, M1))))): caja(x, G - 104, 124, 104, 60, 77, (58, 62, 68), f=estante(f), m=(0, .15, 1, .3))
    # el del medio, sobre un mueble: 46 x 36 de pantalla, que dibuja shaders/tele.gdshader
    caja(PANTALLA - 31, G - 40, 62, 40, 50, 77, (92, 62, 40), f=tex(62, 40, lambda r, d: (r(0, 0, 62, 40, (92, 62, 40)), r(2, 2, 58, 1, (130, 92, 60)), r(30, 4, 1, 34, (58, 38, 26)), r(26, 18, 2, 5, (190, 160, 90)), r(33, 18, 2, 5, (190, 160, 90))), .03), m=(0, .1, 1, .3))
    caja(PANTALLA - 31, G - 84, 62, 44, 48, 74, (64, 44, 32), f=tex(62, 44, lambda r, d: (r(0, 0, 62, 44, (64, 44, 32)), r(0, 0, 62, 1, (110, 78, 54)), r(2, 2, 50, 40, (24, 24, 28)), [r(55, 5 + i * 6, 4, 3, (176, 178, 182)) for i in range(3)], [r(54, 26 + i * 3, 6, 1, (36, 26, 20)) for i in range(5)]), .02), m=(0, .1, 1, .2)); [tubo((PANTALLA, G - 84, 60), (PANTALLA + s * 12, G - 106, 60), .5, (176, 178, 184)) for s in (-1, 1)]
    def lava(r, d): r(0, 0, 38, 50, (214, 216, 212)); r(0, 0, 38, 9, (180, 184, 184)); r(4, 2, 9, 5, (90, 94, 98)); [r(20 + i * 5, 3, 3, 3, (90, 94, 98)) for i in range(3)]; d.ellipse((7, 14, 30, 37), fill=(150, 154, 156)); d.ellipse((10, 17, 27, 34), fill=(38, 46, 54)); r(0, 47, 38, 3, (120, 124, 124))
    LA = tex(38, 50, lava, .02); caja(7962, G - 50, 38, 50, 16, 44, (206, 208, 204), f=LA); he = tex(36, 88, lambda r, d: (r(0, 0, 36, 88, (206, 214, 210)), r(0, 26, 36, 2, (120, 126, 124)), r(29, 12, 2, 11, (110, 116, 116)), r(29, 32, 2, 16, (110, 116, 116)), r(4, 4, 9, 2, (170, 44, 40))), .02); caja(8002, G - 88, 34, 88, 46, 76, (200, 208, 204), f=he, fs=(0, 0, 34, 88)); caja(7776, G - 22, 30, 22, 26, 46, (176, 134, 88), f=tex(30, 22, lambda r, d: (r(0, 0, 30, 22, (176, 134, 88)), r(13, 0, 4, 22, (206, 176, 124)), r(3, 13, 7, 4, (90, 60, 40))), .03)); tirados(7690, 8030, 14, [(206, 204, 190), (176, 134, 88), (60, 62, 70)])
def kiosco():
    grupo('kiosco'); x0, x1 = CUARTOS['kiosco']; cuarto(x0, x1, (170, 150, 96), (140, 58, 44), (166, 160, 142), (190, 70, 48)); salida(8246, (150, 60, 46))
    COL = [(200, 60, 48), (232, 178, 62), (60, 108, 170), (96, 56, 40), (226, 222, 206), (84, 140, 80), (190, 92, 150)]
    def golos(w, h, n):
        def p(r, d):
            r(0, 0, w, h, (78, 54, 40)); paso = h // n
            for j in range(n):
                y = j * paso; r(0, y + paso - 3, w, 3, (120, 84, 58)); x = 3
                while x < w - 8: a, b = int(azar(6, 14)), int(azar(paso * .3, paso * .74)); k = elige(COL); (r(x, y + paso - 3 - b, a, b, k), r(x, y + paso - 3 - b, a, 1, osc(k, 1.3)), r(x + 1, y + paso - 2 - b * .6, a - 2, 2, elige(COL))) if azar(0, 1) < .7 else 0; x += a + int(azar(1, 5))
        return tex(w, h, p, .03)
    caja(8288, G - 112, 96, 74, 66, 77, (78, 54, 40), f=golos(96, 74, 4), m=(.02, .05, 1, .3)); mostrador(8286, 104, (150, 60, 46), 40, 32, 54, vidrio=lambda r, d, x, y, w, h: [r(x + i * 7, y + h - q, 6, q, elige(COL)) for i, q in enumerate(map(int, R.uniform(4, 13, w // 7)))])
    frasco = tex(10, 13, lambda r, d: (r(2, 0, 6, 2, (170, 60, 48)), r(0, 2, 10, 11, (150, 170, 176)), [r(azar(1, 8), azar(5, 11), 2, 2, elige(COL)) for _ in range(16)]), 0); [panel((x, G - 53, 38), (10, 0, 0), (0, 13, 0), (0, 0, -1), frasco, (0, .1, 1, 0)) for x in (8294, 8306, 8318)]
    dia = tex(22, 15, lambda r, d: (r(0, 0, 22, 15, (212, 206, 186)), r(1, 1, 20, 3, (40, 40, 44)), r(1, 6, 9, 7, (120, 118, 110)), [r(12, 6 + i * 2, 8, 1, (120, 118, 110)) for i in range(4)]), 0); cara((8346, G - 41, 50), (8368, G - 41, 50), (8344, G - 41, 34), (8366, G - 41, 34), (0, -1, 0), dia, (0, 0, 1, 0)); luz_(8382, G - 40, 44)
    def hela(r, d): # la heladera de bebidas, con la luz prendida
        r(0, 0, 46, 98, (196, 52, 44)); r(0, 0, 46, 16, (226, 222, 210)); letrero(r, 'FRIO', 11, 5, (40, 80, 160)); r(3, 18, 40, 72, (186, 206, 204))
        for y in (18, 36, 54, 72): r(3, y + 16, 40, 2, (120, 130, 130)); [(r(x, y + 4, 4, 12, k), r(x + 1, y + 2, 2, 2, osc(k, 1.2)), r(x, y + 8, 4, 3, (232, 228, 214))) for x in range(5, 40, 6) for k in (elige([(60, 110, 60), (150, 80, 36), (190, 50, 44), (120, 160, 190)]),) if azar(0, 1) < .6]
        r(41, 40, 2, 20, (120, 124, 126))
    caja(8420, G - 98, 46, 98, 52, 76, (180, 48, 42), f=tex(46, 98, hela, .02), m=(.45, .1, 1, 0)); rev = tex(40, 64, lambda r, d: (r(0, 0, 40, 64, (100, 104, 108)), [(r(2 + i * 12, 3 + j * 20, 11, 16, k), r(3 + i * 12, 5 + j * 20, 9, 3, (236, 232, 220)), r(4 + i * 12, 10 + j * 20, 6, 6, osc(k, .6))) for i in range(3) for j in range(3) for k in (elige(COL),)]), .02); cara((8476, G - 78, 70), (8514, G - 78, 60), (8476, G - 14, 70), (8514, G - 14, 60), (0, 0, -1), rev, (0, .05, 1, .3)); letra_('KIOSCO', 8296, 42, (250, 232, 180), (150, 44, 38)); tirados(8280, 8510, 26, COL)
def ferre():
    grupo('ferre'); x0, x1 = CUARTOS['ferre']; cuarto(x0, x1, (116, 122, 108), (54, 82, 66), (124, 108, 86), damero=False); salida(8846, (48, 84, 66)); FE, MD = (150, 156, 164), (138, 96, 56)
    def tablero(r, d): # las herramientas, colgadas en su silueta
        r(0, 0, 150, 78, (150, 116, 76)); [r(x, y, 1, 1, (96, 70, 46)) for x in range(3, 150, 5) for y in range(3, 78, 5)]; r(0, 0, 150, 2, (190, 152, 104)); r(0, 76, 150, 2, (96, 70, 46))
        def mart(x, y): r(x + 4, y + 3, 3, 24, MD); r(x, y, 11, 5, FE); r(x, y, 3, 5, osc(FE, .7))
        def serr(x, y): d.polygon([(x, y + 2), (x + 34, y + 8), (x + 34, y + 13), (x, y + 13)], fill=FE); [r(x + i, y + 13, 1, 1, osc(FE, .6)) for i in range(0, 34, 2)]; r(x - 9, y, 10, 14, MD); r(x - 6, y + 4, 4, 6, (150, 116, 76))
        def llav(x, y, n): r(x + 1, y + 4, 3, n, FE); d.ellipse((x - 1, y - 1, x + 6, y + 6), fill=FE); r(x + 1, y - 1, 3, 4, (150, 116, 76)); d.ellipse((x - 1, y + n, x + 5, y + n + 6), fill=FE); r(x + 1, y + n + 2, 2, 2, (150, 116, 76))
        def pinza(x, y): d.line([(x, y), (x + 6, y + 12), (x + 2, y + 26)], fill=(176, 50, 42), width=2); d.line([(x + 8, y), (x + 2, y + 12), (x + 8, y + 26)], fill=(176, 50, 42), width=2); r(x + 1, y, 6, 8, FE)
        mart(8, 8); mart(26, 8); serr(56, 10); [llav(100 + i * 9, 8, 24 - i * 4) for i in range(5)]; pinza(12, 44); pinza(30, 44); serr(62, 36); serr(62, 56); [(r(104 + i * 8, 46, 4, 8, elige([(190, 50, 42), (220, 170, 60), (50, 90, 150)])), r(105 + i * 8, 54, 2, 14, FE)) for i in range(5)]
    panel((8896, 54, FONDO - .8), (150, 0, 0), (0, 78, 0), (0, 0, -1), tex(150, 78, tablero, .02), (0, .1, 1, .3))
    def cajones(r, d): r(0, 0, 112, 98, (70, 92, 78)); [(r(2 + i * 16, 2 + j * 12, 14, 10, osc((96, 120, 100), azar(.85, 1.12))), r(6 + i * 16, 8 + j * 12, 6, 2, (196, 170, 96)), r(5 + i * 16, 4 + j * 12, 8, 3, (214, 208, 188))) for i in range(7) for j in range(8)]
    caja(9058, G - 98, 112, 98, 62, 77, (70, 92, 78), f=tex(112, 98, cajones, .02), m=(0, .05, 1, .4)); mostrador(8904, 128, (112, 80, 50), 38); luz_(9016, G - 38, 46)
    lat = lambda x, y, z, k: (torre(x, z, y - 13, y, 6, 6, k, 8), torre(x, z, y - 13.6, y - 13, 6.4, 6.4, (170, 172, 176), 8)); [lat(x, y, z, k) for x, y, z, k in ((8928, G - 38, 48, (190, 60, 48)), (8944, G - 38, 48, (60, 100, 160)), (9182, G, 30, (220, 176, 70)), (9196, G, 34, (190, 60, 48)), (9189, G - 13.6, 32, (84, 140, 80)))]
    for i, k in enumerate(((150, 156, 164), (112, 96, 70), (176, 60, 44))): tubo((9178 + i * 9, G - 96, 74), (9180 + i * 10, G, 62), 1.2, k)
    caja(9172, G - 24, 40, 4, 58, 74, (120, 124, 128)); letra_('FERRETERIA', 8904, 40, (236, 236, 224), (36, 84, 60), 1); caja(8958, G - 41, 34, 3, 40, 50, (64, 70, 84)); tirados(8890, 9210, 16, [FE, (96, 98, 104), (138, 96, 56)])
def foto():
    grupo('foto'); x0, x1 = CUARTOS['foto']; cuarto(x0, x1, (120, 104, 116), (76, 58, 72), (118, 92, 74), damero=False); salida(9446, (70, 52, 66))
    def retr(r, d, x, y, w, h, i):
        r(x, y, w, h, elige([(150, 112, 62), (60, 46, 42), (176, 172, 160)])); f = elige([(112, 134, 156), (150, 130, 104), (92, 112, 92), (164, 150, 136)]); r(x + 2, y + 2, w - 4, h - 4, f); n = 1 + i % 3
        for q in range(n): a = x + w / 2 + (q - (n - 1) / 2) * 7; k = elige([(178, 60, 52), (232, 228, 214), (56, 74, 110), (110, 84, 60)]); d.ellipse((a - 3, y + h * .34, a + 2, y + h * .34 + 6), fill=(214, 172, 140)); d.ellipse((a - 3, y + h * .3, a + 2, y + h * .3 + 3), fill=(56, 40, 32)); d.rectangle((a - 4, y + h * .34 + 6, a + 3, y + h - 3), fill=k)
    def pared_(r, d): [retr(r, d, x, y, w, h, i) for i, (x, y, w, h) in enumerate(((0, 0, 30, 36), (34, 4, 24, 30), (62, 0, 34, 40), (100, 6, 24, 28), (2, 42, 24, 30), (30, 40, 28, 34), (64, 46, 24, 28), (92, 40, 32, 38)))]
    panel((9492, 48, FONDO - .8), (124, 0, 0), (0, 78, 0), (0, 0, -1), tex(124, 78, pared_, .02), (0, .1, 1, .2)); mostrador(9488, 112, (96, 66, 74), 38, vidrio=lambda r, d, x, y, w, h: [(r(x + 3 + i * 20, y + 5, 13, 9, (40, 40, 46)), d.ellipse((x + 6 + i * 20, y + 5, x + 13 + i * 20, y + 12), fill=(110, 120, 136)), r(x + 5 + i * 20, y + 3, 5, 2, (70, 70, 78))) for i in range(5)]); luz_(9584, G - 38, 46); letra_('FOTO', 9500, 128 - 86, (246, 240, 226), (150, 52, 70), 1)
    [tubo((9634, G - 52, 40), (9634 + a, G, 40 + b), .7, (60, 60, 66)) for a, b in ((-10, -6), (10, -6), (0, 12))]; caja(9628, G - 62, 13, 10, 34, 46, (34, 34, 40)); torre(9643, 40, G - 60, G - 53, 2.4, 2.4, (90, 100, 120), 6)
    # el tabique, y atrás el cuarto oscuro: la luz roja, las cubetas y las fotos colgadas
    TA = (84, 68, 80); panel((9664, TECHO, 6), (0, 0, FONDO - 6), (0, 145, 0), (-1, 0, 0), tex(72, 145, lambda r, d: (r(0, 0, 72, 145, TA), [r(a, 0, 1, 145, osc(TA, .75)) for a in range(0, 72, 12)])), (0, 0, 1, .3)); plano((9664, TECHO, 5.6), (5, 0, 0), (0, 145, 0), (0, 0, -1), osc(TA, 1.2)); plano((9669, TECHO, FONDO), (0, 0, 6 - FONDO), (0, 145, 0), (1, 0, 0), osc(TA, .6)); cor = tex(30, 130, lambda r, d: [r(a, 0, 5, 130, osc((56, 30, 40), .7 + .6 * ((a // 5) % 2))) for a in range(0, 30, 5)]); panel((9669, 53, 5), (30, 0, 0), (0, 130, 0), (0, 0, -1), cor, (0, 0, 1, .3))
    mostrador(9700, 104, (62, 50, 54), 36, 40, 66); [caja(x, G - 41, 26, 5, 44, 62, k, t=liso((120, 60, 56))) for x, k in ((9706, (190, 186, 176)), (9738, (170, 60, 52)), (9770, (190, 186, 176)))]
    caja(9786, G - 78, 6, 42, 60, 66, (70, 72, 78)); caja(9774, G - 84, 24, 14, 52, 66, (50, 52, 58)); cable((9672, 78, 58), (9818, 78, 58), 5); foti = tex(15, 19, lambda r, d: (r(0, 0, 15, 19, (232, 224, 212)), r(2, 2, 11, 12, (104, 92, 96)), r(4, 6, 3, 8, (60, 50, 56)), r(8, 7, 3, 7, (150, 130, 126))), .02)
    for i, x in enumerate((9684, 9708, 9730, 9778, 9798)): y = 80 + 5 * 4 * (x - 9672) / 146 * (1 - (x - 9672) / 146); panel((x, y, 57.6), (15, 0, 0), (0, 19, 0), (0, 0, -1), foti, (.05, 0, 1, 0)); caja(x + 6, y - 2, 2, 4, 57, 57.6, (190, 160, 100))
    x = 9752; y = 84; panel((x, y, 57.2), (15, 0, 0), (0, 19, 0), (0, 0, -1), tex(15, 19, lambda r, d: (r(0, 0, 15, 19, (246, 240, 228)), r(2, 2, 11, 12, (120, 110, 126)), r(3, 9, 3, 5, (50, 60, 44)), r(7, 11, 4, 3, (74, 44, 30)), r(8, 3, 3, 7, (176, 150, 130)))), (.16, 0, 1, 0))
    torre(9742, 40, TECHO, TECHO + 12, .6, .6, (30, 30, 34), 4); torre(9742, 40, TECHO + 12, TECHO + 20, 2.4, 4, (255, 60, 44), 8, True, None, (1.8, 0, 0, 0)); tirados(9480, 9650, 12, [(232, 226, 210), (60, 56, 60)]); tirados(9690, 9810, 6, [(232, 226, 210)])


if __name__ == '__main__':
    nuevo(2470); MOV = reloj(); tele(); kiosco(); ferre(); foto()
    if os.environ.get('VER'):
        import pickle; pickle.dump((GRUPOS, AT.copy()), open('/tmp/v/negocios.pkl', 'wb')); sys.exit()
    guarda('negocios', [('reloj', None, [((7222, G - 52, 30), 14000), ((7300, 60, 20), 5000)], (1., .72, .38), False), ('tele', None, [((PANTALLA, G - 64, 20), 15000), ((7650, 90, -30), 4000)], (.56, .74, 1.), False), ('kiosco', None, [((8382, G - 54, 30), 11000), ((8442, G - 50, 26), 9000)], (1., .82, .56), False),
        ('ferre', None, [((9016, G - 52, 30), 15000), ((9170, 80, 10), 5000)], (1., .74, .42), False), ('foto', None, [((9584, G - 52, 30), 12000), ((9742, 66, 20), 13000)], (1., .42, .3), False)], 1024, 1024, lambda k, p: .3, MUESTRAS, tuple(MOV), MOV)
