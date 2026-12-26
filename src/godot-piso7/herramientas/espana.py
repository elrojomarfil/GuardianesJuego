"""Av. España, a una cuadra de la Basílica de San Francisco, copiada de las 13 capturas que mandó Cris (26/12/2026). Se mira al oeste y se camina al norte, así
que los edificios van en el orden de verdad: 1234 (vidrio, con el local de los banderines), 1256 a 1282 (el ex Banco Hipotecario, de piedra marrón, con su patio),
Gutiérrez, 1312 (el hotel blanco de zócalo negro y palmeras), 1334 (la torre de ladrillo con un banco abajo), 1364 (el banco de piedra, con la entrada en la ochava)
y Necochea. El 1231 (hotel de ladrillo gris) está en la otra vereda: va en la calle del Cap. 5. Los nombres de los carteles son inventados.
Cada edificio es una función que recibe la x donde empieza; las usan modelar_cap5.py y modelar_cap6.py. Un píxel del dibujo es una unidad del juego."""
from formas import *

PM, MARFIL, HORM, HIERRO_ = (146, 116, 92), (224, 210, 184), (164, 158, 150), (26, 28, 30)
LETRAS['Ñ'] = LETRAS['N'] # la virgulilla la pone esquina(), arriba
M = (0, .06, 1, .5)

def _arco(r, d, x, y, w, h, k, borde=None, g=3):
    if borde: d.pieslice((x - g, y - g, x + w + g - 1, y + w + g - 1), 180, 360, fill=borde); r(x - g, y + w / 2, w + g * 2, h - w / 2, borde)
    d.pieslice((x, y, x + w - 1, y + w - 1), 180, 360, fill=k); r(x, y + w / 2, w, h - w / 2, k)
def _piedra(r, w, h, k, n=300):
    r(0, 0, w, h, k); [r(azar(0, w), azar(0, h), azar(4, 26), azar(1, 5), osc(k, azar(.92, 1.06))) for _ in range(w * h // n)]
def _chorrea(r, w, y, h, k):
    """La mugre que baja de una cornisa."""
    for _ in range(w // 9): x = azar(0, w); [r(x + azar(-1, 1), y + i * 4, azar(1, 3), 4, osc(k, .82)) for i in range(int(azar(2, h / 4)))]
def _reja(r, x, y, w, h, paso=4, k=HIERRO_): [r(x + a, y, 1, h, k) for a in np.arange(0, w + .1, paso)]; r(x, y, w + 1, 1, k); r(x, y + h // 2, w + 1, 1, k); r(x, y + h - 1, w + 1, 1, k)
def bloque(x, w, h, T, lado, z=124, prof=90, m=M):
    """Un edificio: el frente, los dos costados y la azotea."""
    panel((x, G - h - 3, z), (w, 0, 0), (0, h, 0), (0, 0, -1), T, m, (0, 0, w, h)); plano((x, G - h - 3, z + prof), (w, 0, 0), (0, 0, -prof), (0, -1, 0), (98, 94, 90), (0, 0, 1, .2))
    for q, s in ((x, -1), (x + w, 1)): panel((q, G - h - 3, z + (prof if s < 0 else 0)), (0, 0, -prof if s < 0 else prof), (0, h, 0), (s, 0, 0), lado, (0, 0, 1, .4), (0, 0, min(prof, lado[2]), min(h, lado[3])))
def balcon(x, y, w, k, z=124, sale=11, baranda=None):
    """La losa sale del frente y la baranda se ve calada. y: donde se pisa."""
    caja(x, y, w, 4, z - sale, z, k); T = baranda or tex(w, 17, lambda r, d: _reja(r, 0, 0, w - 1, 17, 3), 0)
    panel((x, y - 17, z - sale), (w, 0, 0), (0, 17, 0), (0, 0, -1), T, (0, 0, 1, .1), (0, 0, w, 17))
    for q, s in ((x, -1), (x + w, 1)): panel((q, y - 17, z if s < 0 else z - sale), (0, 0, -sale if s < 0 else sale), (0, 17, 0), (s, 0, 0), T, (0, 0, 1, .1), (0, 0, sale, 17))

# ---------- 1234: el edificio de vidrio ----------
def vidrios(x, nombre='CASA TITO'):
    W, H = 180, 236
    def p(r, d):
        _piedra(r, W, H, (120, 114, 106)); y = 0
        for f in range(8): # hilera de paños altos y de paños bajos, como en la foto
            a = (20, 13)[f % 2]
            for i in range(12):
                k = elige([(54, 62, 64), (62, 72, 74), (48, 54, 58), (74, 82, 80), (60, 60, 56)]); r(i * 15 + 1, y + 1, 13, a - 2, k)
                if azar(0, 1) < .3: r(i * 15 + 1, y + 1, 13, int(azar(3, a - 3)), elige([(150, 140, 120), (128, 60, 48), (112, 118, 112)]))
                else: d.line([(i * 15 + 3, y + a - 3), (i * 15 + 9, y + 2)], fill=osc(k, 1.35))
            y += a
            if f % 2: r(0, y, W, 3, (84, 80, 76)); y += 3
        r(0, y, W, 12, (150, 104, 62)); [r(a, y, 1, 12, (108, 72, 44)) for a in range(0, W, 15)]; y += 12; r(0, y, W, H - y, (98, 94, 90)); [r(a, y, 1, 13, (74, 70, 68)) for a in range(0, W, 4)]; y = 172
        r(4, y, 112, 15, (88, 38, 30)); r(4, y, 112, 1, (140, 72, 56)); letrero(r, nombre, 4 + (112 - largo(nombre)) // 2, y + 4, (232, 178, 92)); r(4, y + 15, 112, H - y - 15, (30, 28, 28)); [r(a, y + 15, 2, 50, (70, 60, 54)) for a in (4, 40, 78, 114)]
        [r(azar(8, 32), azar(y + 20, y + 44), azar(6, 10), azar(8, 13), elige([(222, 190, 62), (214, 206, 186), (196, 70, 48)])) for _ in range(7)]; [r(azar(82, 104), azar(y + 20, y + 44), azar(6, 9), azar(8, 12), elige([(222, 190, 62), (214, 206, 186), (84, 120, 60)])) for _ in range(7)]
        r(42, y + 15, 36, 49, (96, 90, 86)); [r(42, y + 17 + j, 36, 1, (66, 62, 60)) for j in range(0, 46, 4)] # la persiana del medio
        r(120, y, 60, 64, HORM); [r(120, y + j, 60, 1, osc(HORM, .74)) for j in (16, 32, 48)]; r(140, y, 1, 64, osc(HORM, .74)); r(122, y + 4, 17, 60, (24, 24, 26)); r(146, y + 7, 30, 11, (222, 222, 214)); letrero(r, 'VENDE', 147, y + 9, (170, 40, 36)); r(146, y + 18, 30, 5, (164, 190, 66)); r(0, H - 5, W, 5, (62, 58, 56))
    bloque(x, W, H, tex(W, H, p, .04), tex(90, H, lambda r, d: (_piedra(r, 90, H, (124, 116, 108)), _chorrea(r, 90, 0, 90, (124, 116, 108)))), m=(0, .2, 1, .4))
    COL = ((214, 84, 40), (232, 178, 52), (54, 98, 170), (206, 48, 44), (236, 226, 204))
    b = tex(116, 14, lambda r, d: [(d.line([(a, 1 + abs((a % 58) - 29) // -9 + 3), (a + 11, 1 + abs(((a + 11) % 58) - 29) // -9 + 3)], fill=(60, 50, 44)), d.polygon([(a + 1, 4), (a + 10, 4), (a + 5, 13)], fill=COL[(a // 11) % 5])) for a in range(0, 110, 11)], 0)
    caja(x + 2, G - 53, 116, 3, 104, 124, (78, 34, 28)); panel((x + 2, G - 50, 104), (116, 0, 0), (0, 14, 0), (0, 0, -1), b, (.06, 0, 1, 0))

# ---------- 1256 a 1282: el ex Banco Hipotecario ----------
def hipotecario(x, w=390):
    """El ala de piedra marrón (la librería) y, más adentro, la portada clara con su escalinata y el cerco verde."""
    W, H, A = 200, 236, 32; P0 = w - A - W # A: el ala finita que cierra el patio, en la esquina; P0: el ancho del patio
    def orna(r, x0, x1, y, k): r(x0, y, x1 - x0, 7, k); r(x0, y, x1 - x0, 1, osc(k, 1.25)); r(x0, y + 6, x1 - x0, 1, osc(k, .55)); [r(a, y + 2, 3, 3, osc(k, .74)) for a in range(int(x0) + 1, int(x1) - 2, 6)]
    def tejas(r, w_): r(0, 0, w_, 9, (124, 70, 50)); [(r(a, 1, 1, 8, (84, 46, 36)), r(a + 2, 6, 3, 3, (158, 96, 68))) for a in range(0, w_, 6)]; r(0, 9, w_, 3, (58, 42, 36)); [r(a, 12, 3, 5, osc(PM, .6)) for a in range(1, w_, 8)]
    def ven(r, a, y, w_, h_): r(a - 3, y - 3, w_ + 6, h_ + 6, osc(PM, 1.14)); r(a - 5, y + h_ + 3, w_ + 10, 3, osc(PM, .66)); r(a, y, w_, h_, (26, 32, 40)); r(a, y, w_, h_ * .3, (72, 62, 54)); _reja(r, a - 2, y - 1, w_ + 3, h_ + 3)
    def ala(r, d):
        _piedra(r, W, H, PM); _chorrea(r, W, 18, 60, PM); _chorrea(r, W, 92, 40, PM); tejas(r, W); orna(r, 0, W, 84, PM); orna(r, 0, W, 148, osc(PM, 1.05))
        for a in (12, 170): ven(r, a, 34, 18, 26); ven(r, a - 1, 100, 20, 32)
        for y, h_ in ((26, 58), (96, 52)): r(80, y, 40, h_, osc(PM, 1.12)); r(86, y + 4, 28, h_ - 4, (28, 32, 34)); r(86, y + 4, 8, h_ - 4, (44, 56, 50)); r(106, y + 4, 8, h_ - 4, (44, 56, 50)); [r(q, y + 4 + j, 6, 1, (30, 40, 36)) for q in (87, 107) for j in range(3, h_ - 6, 4)]; d.polygon([(76, y), (100, y - 9), (123, y)], fill=osc(PM, 1.2)); r(97, y - 6, 6, 4, osc(PM, .7))
        for i, c in enumerate((33, 100, 167)): # los arcos de abajo, con la moldura labrada
            _arco(r, d, c - 25, 160, 50, 76, osc(PM, .84) if i != 1 else (16, 20, 22), osc(PM, 1.18), 5); [r(c + math.cos(q) * 28 - 1, 185 - math.sin(q) * 28 - 1, 2, 2, osc(PM, .7)) for q in np.linspace(0, math.pi, 17)]; d.arc((c - 25, 160, c + 24, 209), 180, 360, fill=osc(PM, .5))
            if i != 1: ven(r, c - 9, 184, 18, 32); d.polygon([(c - 12, 181), (c, 172), (c + 11, 181)], fill=osc(PM, 1.16)); r(c + azar(-24, 0), 224, azar(9, 18), 1, (48, 44, 60)); [d.line([(q, 226), (q + 3, 220), (q + 5, 227)], fill=(58, 52, 70)) for q in (c - 20, c - 12, c + 8)]
            else: # el portón de hierro verde oscuro, y adentro el cartel de la librería
                r(c - 25, 200, 50, 36, (22, 40, 36)); [d.line([(c, 200), (c + math.cos(q) * 24, 200 - math.sin(q) * 24)], fill=(44, 68, 60)) for q in np.linspace(.12, math.pi - .12, 11)]; d.arc((c - 13, 187, c + 13, 213), 180, 360, fill=(44, 68, 60)); [r(c - 25 + a, 200, 1, 36, (52, 78, 68)) for a in range(0, 50, 4)]; r(c - 25, 200, 50, 2, (60, 88, 78)); r(c - 25, 219, 50, 2, (60, 88, 78)); r(c - 1, 200, 2, 36, (74, 104, 92)); r(c - 22, 178, 45, 11, (150, 112, 60)); letrero(r, 'LIBRERIA', c - largo('LIBRERIA') // 2, 180, (244, 226, 176))
        r(0, 230, W, 6, osc(PM, .56))
    lado = tex(110, H, lambda r, d: (_piedra(r, 110, H, osc(PM, .95)), _chorrea(r, 110, 18, 80, PM), tejas(r, 110), orna(r, 0, 110, 84, PM), orna(r, 0, 110, 148, PM), ven(r, 44, 34, 18, 26), ven(r, 44, 100, 18, 30), ven(r, 44, 180, 18, 34), r(0, 230, 110, 6, osc(PM, .56))))
    bloque(x, W, H, tex(W, H, ala, .04), lado, prof=110); caja(x - 3, G - H - 6, W + 6, 5, 114, 236, (112, 62, 46)); caja(x, G - 91, W, 4, 118, 124, osc(PM, 1.12)); caja(x, G - 155, W, 3, 120, 124, osc(PM, 1.08))
    for q in (62, 131): caja(x + q, G - 87, 7, 87, 118, 124, osc(PM, 1.1)); caja(x + q - 2, G - 90, 11, 6, 116, 124, osc(PM, 1.22)); caja(x + q - 2, G - 14, 11, 14, 116, 124, osc(PM, .9)) # las columnas de los costados del portón
    balcon(x + 78, G - 92, 44, osc(PM, .9)); balcon(x + 78, G - 155, 44, osc(PM, .9))
    farol = lambda a, y: (tubo((a, y, 124), (a, y, 112), .8, HIERRO_), caja(a - 3, y, 6, 9, 109, 115, (120, 112, 88), m=(.1, 0, 0, 0)), caja(a - 4, y - 2, 8, 2, 108, 116, HIERRO_)); farol(x + 190, G - 74)
    # el patio
    x0, z = x + W, 206; panel((x0, G - 3.2, z), (P0, 0, 0), (0, 0, 124 - z), (0, -1, 0), tex(P0, z - 124, lambda r, d: [r(a, b, 11, 11, osc((134, 120, 108), azar(.88, 1.08))) for a in range(0, P0, 12) for b in range(0, z - 124, 12)]), (0, .3, 1, .2))
    def portada(r, d):
        k = MARFIL; _piedra(r, P0, H, k); _chorrea(r, P0, 20, 60, k); r(0, 0, P0, 4, (124, 70, 50)); orna(r, 0, P0, 5, k); c = P0 / 2
        for i in range(5): _arco(r, d, c - 72 + i * 30, 20, 20, 36, (58, 46, 44), osc(k, 1.1), 3); [r(c - 72 + i * 30 + a, 46, 2, 10, osc(k, .9)) for a in range(1, 20, 5)]; r(c - 72 + i * 30, 45, 20, 1, osc(k, 1.1)) # la galería de arriba
        orna(r, 0, P0, 60, k); r(c - 44, 70, 88, 166, osc(k, 1.06)); r(c - 45, 70, 2, 166, osc(k, .7)); r(c + 44, 70, 2, 166, osc(k, .7)) # el cuerpo del medio, labrado
        r(c - 10, 76, 20, 30, osc(k, .8)); r(c - 7, 79, 14, 25, (30, 34, 40)); _reja(r, c - 8, 78, 16, 27); [(d.ellipse((c + s * 27 - 8, 82, c + s * 27 + 8, 98), fill=osc(k, .74)), d.ellipse((c + s * 27 - 5, 85, c + s * 27 + 5, 95), fill=osc(k, 1.15)), r(c + s * 27 - 1, 87, 3, 6, osc(k, .7))) for s in (-1, 1)]
        orna(r, c - 44, c + 45, 112, k); [r(c - 38 + i * 8, 122, 4, 5, osc(k, .7)) for i in range(10)]
        for g, f in ((14, .82), (10, 1.14), (6, .72), (3, 1.1)): _arco(r, d, c - 19, 148, 38, 88, (28, 26, 28), osc(k, f), g)
        [r(c + math.cos(q) * 31 - 1, 167 - math.sin(q) * 31 - 1, 3, 3, osc(k, .66)) for q in np.linspace(0, math.pi, 15)]; [r(c - 18 + a, 170, 1, 66, (54, 52, 50)) for a in range(0, 37, 5)]; r(c - 19, 186, 38, 2, (62, 58, 54)); [d.line([(c, 168), (c + math.cos(q) * 17, 168 - math.sin(q) * 17)], fill=(62, 58, 54)) for q in np.linspace(.3, 2.84, 6)]
        for s in (-1, 1): e = c + s * 61; _arco(r, d, e - 8, 186, 16, 50, (34, 30, 32), osc(k, 1.1), 3); r(e - 7, 124, 14, 30, (30, 34, 40)); r(e - 9, 121, 18, 3, osc(k, 1.12)); _reja(r, e - 7, 139, 14, 15, 3)
    panel((x0, G - H - 3, z), (P0, 0, 0), (0, H, 0), (0, 0, -1), tex(P0, H, portada, .035), (0, .06, 1, .5)); plano((x0, G - H - 3, z + 30), (P0, 0, 0), (0, 0, -30), (0, -1, 0), (112, 62, 46), M)
    c = x0 + P0 / 2; [caja(c - 40 - i * 5, G - 16 + i * 4, 80 + i * 10, 4, z - 22 - i * 6, z, osc((172, 118, 100), azar(.95, 1.05)), m=(0, .3, 1, .2)) for i in range(4)]; [caja(c + s * 62 - 9, G - 24, 18, 24, z - 30, z - 20, MARFIL) for s in (-1, 1)]
    ver = tex(64, 24, lambda r, d: (r(0, 0, 64, 24, (36, 56, 34)), [r(azar(0, 62), azar(0, 22), 2, 2, osc((62, 88, 46), azar(.6, 1.3))) for _ in range(260)]))
    for a, b in ((x0 + 2, c - 22), (c + 22, x0 + P0 - 2)): caja(a, G - 25, b - a, 22, 128, 140, (42, 62, 38), f=ver, t=ver, fs=(0, 0, min(64, b - a), 22), ts=(0, 0, min(64, b - a), 12))
    mata = tex(44, 40, lambda r, d: [d.line([(22, 39), (22 + math.cos(q) * azar(12, 21), 30 - math.sin(q) * azar(14, 28))], fill=osc((66, 92, 50), azar(.6, 1.3)), width=2) for q in np.linspace(.2, 2.9, 22)]); [planta(mata, a, 160, 1.) for a in (x0 + 16, x0 + P0 - 18)]
    # el ala de la esquina con Gutiérrez
    def fin(r, d): _piedra(r, A, H, PM); tejas(r, A); orna(r, 0, A, 84, PM); orna(r, 0, A, 148, PM); ven(r, 8, 34, 15, 26); ven(r, 8, 100, 15, 30); ven(r, 8, 180, 15, 34); r(0, 230, A, 6, osc(PM, .56))
    bloque(x0 + P0, A, H, tex(A, H, fin, .04), lado, prof=110); caja(x0 + P0 - 2, G - H - 6, A + 5, 5, 114, 236, (112, 62, 46))

# ---------- 1312: el hotel blanco ----------
def hotel_blanco(x, W=190):
    H, BL, MAR = 236, (204, 206, 208), (22, 22, 26)
    def p(r, d):
        _piedra(r, W, H, BL, 700); r(0, 0, W, 6, (52, 54, 58)); [r(a, 0, 1, 6, (90, 92, 96)) for a in range(0, W, 7)]; _chorrea(r, W, 6, 24, BL)
        for i in range(3):
            a = 24 + i * 56
            for f in range(3):
                y = 12 + f * 46; r(a, y, 40, 46, (142, 142, 140)); [r(a + azar(0, 38), y + azar(28, 45), 2, 1, osc((142, 142, 140), azar(.8, 1.15))) for _ in range(40)]; r(a, y, 40, 27, (24, 28, 36)); [r(a + 2 + q * 19, y + 2, 17, 23, elige([(38, 56, 92), (34, 48, 80), (46, 66, 104)])) for q in (0, 1)]
                [d.line([(a + 4 + q * 19, y + 22), (a + 14 + q * 19, y + 4)], fill=(74, 96, 136)) for q in (0, 1)]; f == 1 and i == 2 and r(a + 21, y + 2, 17, 23, (214, 168, 98))
            [r(q, 12, 1, 138, osc(BL, .72)) for q in (a - 1, a + 40)]
        [r(0, y, 23, 1, osc(BL, .84)) for y in (58, 104)]; r(0, 150, W, 86, MAR); [r(a, 150, 1, 86, (40, 40, 46)) for a in range(0, W, 38)]; r(0, 192, W, 1, (40, 40, 46))
        for _ in range(16): a = azar(0, W - 60); r(a, azar(164, 226), azar(8, 26), 1, (64, 60, 62)) # lo que se refleja en el mármol
        r(148, 170, 38, 66, (150, 152, 154)); r(151, 173, 32, 60, (214, 166, 98)); r(151, 173, 32, 14, (232, 198, 134)); r(166, 173, 2, 60, (150, 152, 154)); r(155, 196, 9, 10, (228, 224, 210)); r(151, 220, 32, 13, (150, 104, 66))
    bloque(x, W, H, tex(W, H, p, .03), tex(90, H, lambda r, d: (_piedra(r, 90, H, osc(BL, .94), 900), r(0, 150, 90, 86, MAR), _chorrea(r, 90, 0, 60, BL))), m=(0, .28, 1, .25))
    panel((x + 151, G - 66, 123.6), (32, 0, 0), (0, 60, 0), (0, 0, -1), tex(32, 60, lambda r, d: (r(0, 0, 32, 60, (0, 0, 0, 0)), r(0, 0, 32, 12, (232, 198, 134))), 0), (.7, 0, 1, 0))
    n = 'HOTEL ANDINO'; T = tex(W + 8, 17, lambda r, d: (r(0, 0, W + 8, 17, (20, 20, 24)), r(0, 0, W + 8, 1, (70, 70, 76)))); caja(x - 6, G - 90, W + 8, 17, 88, 124, (20, 20, 24), f=T, m=(0, .3, 1, .1)) # la marquesina negra, que sale sobre la vereda
    panel((x + 95 - largo(n, 2) / 2, G - 89, 87.4), (largo(n, 2) + 2, 0, 0), (0, 16, 0), (0, 0, -1), tex(largo(n, 2) + 2, 16, lambda r, d: letrero(r, n, 1, 1, (232, 236, 240), 2), 0), (.6, 0, 0, 0))
    v = tex(15, 92, lambda r, d: (r(0, 0, 15, 92, (150, 154, 160)), r(0, 0, 1, 92, (206, 208, 212)), [letrero(r, c, 5, 10 + i * 15, (244, 246, 250)) for i, c in enumerate('HOTEL')]), .02)
    caja(x + 3, G - 196, 15, 92, 98, 103, (150, 154, 160), f=v, m=(.1, .2, 1, .2)); [caja(x + 8, y, 4, 2, 103, 124, (110, 112, 116)) for y in (G - 186, G - 116)]
    def palmera(r, d): # la palmera enana, de hojas en abanico
        for _ in range(17):
            q, L = azar(.05, 3.1), azar(16, 30); cx, cy = 34 + math.cos(q) * L, 50 - math.sin(q) * L * 1.15; k = osc((74, 98, 58), azar(.6, 1.25)); d.line([(34, 60), (cx, cy)], fill=osc(k, .7))
            for w in np.linspace(q - 1.25, q + 1.25, 9): d.line([(cx, cy), (cx + math.cos(w) * 12, cy - math.sin(w) * 11 + 2)], fill=osc(k, azar(.85, 1.15)))
        r(31, 50, 6, 20, (92, 74, 56)); [d.line([(34, 69), (34 + math.cos(q) * azar(12, 24), 66 - math.sin(q) * 20)], fill=osc((58, 82, 50), azar(.7, 1.2))) for q in np.linspace(.1, 3.05, 20)]
    PA = [tex(68, 70, palmera) for _ in range(2)]; caja(x + 10, G - 8, 130, 5, 104, 120, (58, 56, 56)); [planta(PA[i % 2], x + a, 111 - i % 2 * 3, e, (0, .1, 1, .1)) for i, (a, e) in enumerate(((30, 1.), (74, 1.1), (118, .95)))]
    [torre(x + W - 48 + i * 13, 80, G - 15, G - 3, 1, 3.6, (214, 84, 40), 8) for i in range(2)] # los conos

# ---------- 1334: la torre de ladrillo ----------
def torre_ladrillo(x, W=180, nombre='BANSUR'):
    H, LA, AZ = 330, (160, 88, 70), (36, 56, 122)
    def p(r, d):
        r(0, 0, W, H, osc(LA, .74)); [r(a + 1, y + 1, 9, 3, osc(LA, azar(.86, 1.1))) for y in range(0, 146, 5) for a in range(-(y // 5 % 2) * 5, W, 10)]
        for y in range(8, 140, 28): [(r(a, y, 46, 13, (34, 32, 36)), r(a, y, 46, 2, osc(LA, .5)), r(a + 2, y + 5, 20, 8, elige([(66, 80, 96), (52, 62, 76), (140, 126, 104)])), r(a + 24, y + 5, 20, 8, elige([(66, 80, 96), (52, 62, 76)])), r(a - 1, y + 13, 48, 3, HORM)) for a in (9, 67, 125)]
        r(0, 146, W, 184, HORM); [r(azar(0, W), azar(146, 330), azar(4, 14), 2, osc(HORM, azar(.9, 1.06))) for _ in range(90)]
        for i in range(3):
            a = 10 + i * 57; r(a, 152, 46, 38, (62, 86, 116)); [r(a, 152 + j, 46, 1, (168, 172, 176)) for j in (0, 18, 37)]; [r(a + j, 152, 1, 38, (168, 172, 176)) for j in (0, 23, 45)]; d.line([(a + 6, 186), (a + 18, 156)], fill=(112, 140, 168)); r(a, 172, 46, 7, (198, 200, 200)) # la banda vidriada
            r(a, 194, 46, 62, (30, 30, 34)); [r(a, 195 + j, 46, 2, (74, 72, 74)) for j in range(0, 61, 5)]; r(a + 22, 194, 2, 62, (52, 50, 54)) # las celosías
            r(a, 258, 46, 72, (40, 48, 56)); [r(a + j, 274, 1, 56, (118, 120, 122)) for j in (0, 15, 30, 45)]; d.line([(a + 3, 318), (a + 12, 284)], fill=(96, 112, 124)); r(a + 2, 306, 42, 24, (30, 34, 40))
        r(66, 258, 114, 14, AZ); r(66, 258, 114, 1, osc(AZ, 1.6)); [letrero(r, nombre, c - largo(nombre) // 2, 261, (236, 238, 242)) for c in (91, 148)]; r(0, 326, W, 4, osc(HORM, .6))
    bloque(x, W, H, tex(W, H, p, .035), tex(90, H, lambda r, d: (r(0, 0, 90, H, osc(LA, .74)), [r(a + 1, y + 1, 9, 3, osc(LA, azar(.82, 1.04))) for y in range(0, H, 5) for a in range(-(y // 5 % 2) * 5, 90, 10)])), m=(0, .16, 1, .4))
    for i in range(4): caja(x + i * 57, G - 187, 9, 187, 116, 124, HORM, m=(0, .05, 1, .3)) # las columnas de hormigón
    n = 'EDIFICIO SOL'; c = tex(92, 12, lambda r, d: (r(0, 0, 92, 12, (30, 28, 28)), r(0, 0, 92, 1, (92, 88, 84)), letrero(r, n, (92 - largo(n)) // 2, 3, (206, 200, 186)))); caja(x + 6, G - 62, 92, 12, 84, 116, (30, 28, 28), f=c, m=(0, .1, 1, .1)); [tubo((x + a, G - 62, 90), (x + a, G - 92, 116), .8, (56, 54, 54)) for a in (14, 90)]
    caja(x + 4, G - 8, 150, 5, 92, 124, (176, 172, 166), m=(0, .3, 1, .1)); [tubo((x + a, G - 8, 93), (x + a, G - 28, 93), .8, (150, 152, 156)) for a in (104, 122, 140, 154)]; tubo((x + 104, G - 28, 93), (x + 154, G - 28, 93), .8, (170, 172, 176))
    ba = tex(12, 34, lambda r, d: (d.polygon([(0, 0), (9, 3), (11, 33), (4, 30), (1, 33)], fill=(112, 160, 204)), d.polygon([(3, 1), (6, 2), (8, 31), (5, 30)], fill=(222, 224, 224)))); panel((x + 10, G - 84, 104), (12, 0, 0), (0, 34, 0), (0, 0, -1), ba, (0, 0, 1, 0)); tubo((x + 9, G - 86, 116), (x + 11, G - 84, 103), .7, (170, 150, 110)) # la bandera, caída

# ---------- 1364: el banco de piedra ----------
def banco_piedra(x, W=240, nombre='BANCO DEL OESTE'):
    H, K, GRA, C = 224, (192, 174, 146), (120, 58, 46), 46; F = W - C # C: la ochava
    def base(r, d, w):
        _piedra(r, w, H, K); r(0, 0, w, 5, osc(K, 1.2)); r(0, 5, w, 3, osc(K, .6)); [r(a, 8, 4, 4, osc(K, .72)) for a in range(1, w, 8)]; r(0, 12, w, 2, osc(K, 1.15)); [(d.arc((a, 15, a + 14, 26), 0, 180, fill=osc(K, .66)), r(a + 6, 18, 3, 4, osc(K, .7)), r(a, 17, 2, 3, osc(K, 1.2))) for a in range(2, w - 8, 16)]; r(0, 30, w, 2, osc(K, .62)); r(0, 32, w, 1, osc(K, 1.2)); _chorrea(r, w, 33, 40, K)
        [r(0, y, w, 1, osc(K, .8)) for y in range(106, 176, 10)]; r(0, 98, w, 3, osc(K, 1.16)); r(0, 101, w, 2, osc(K, .66)); r(0, 176, w, 48, GRA); [r(azar(0, w), azar(178, 222), azar(3, 9), 1, osc(GRA, azar(.8, 1.25))) for _ in range(w)]; r(0, 176, w, 1, osc(GRA, 1.6)); [r(a, 177, 1, 47, osc(GRA, .7)) for a in range(0, w, 32)]; r(0, 219, w, 5, osc(GRA, .6))
    def pano(r, d, c): # un paño: las tres ventanas finas de arriba y el arco de abajo
        [(r(c + a - 4, 46, 9, 46, osc(K, 1.12)), r(c + a - 3, 48, 7, 42, (44, 46, 50)), r(c + a - 3, 48, 7, 8, (150, 134, 108)), r(c + a - 3, 68, 7, 1, osc(K, .8))) for a in (-15, 0, 15)]; r(c - 22, 92, 45, 3, osc(K, 1.18))
        _arco(r, d, c - 15, 112, 30, 64, (70, 84, 84), osc(K, 1.1), 3); d.arc((c - 15, 112, c + 14, 141), 180, 360, fill=osc(K, .55)); r(c - 15, 140, 30, 7, (96, 88, 76)); r(c - 1, 113, 1, 63, (108, 112, 108)); d.line([(c - 11, 172), (c - 3, 150)], fill=(116, 134, 132)); r(c - 3, 105, 6, 8, osc(K, 1.2))
    def frente(r, d): base(r, d, F); [pano(r, d, c) for c in (36, 98, 160)]
    bloque(x, F, H, tex(F, H, frente, .035), tex(90, H, lambda r, d: base(r, d, 90)), prof=140)
    lat = tex(124, H, lambda r, d: (base(r, d, 124), pano(r, d, 31), pano(r, d, 93)), .035)
    for i in range(4): panel((x + W, G - H - 3, 124 + C + i * 124), (0, 0, 124), (0, H, 0), (1, 0, 0), lat, M) # el costado que se va por Necochea
    def ocha(r, d):
        base(r, d, 65); r(7, 34, 51, 60, osc(K, 1.06)); d.ellipse((20, 42, 44, 72), fill=osc(K, .72)); d.ellipse((24, 46, 40, 68), fill=osc(K, 1.2)); r(30, 50, 5, 12, osc(K, .7)); [d.line([(32 + s * 14, 48), (32 + s * 22, 66), (32 + s * 12, 80)], fill=osc(K, .66), width=2) for s in (-1, 1)]; d.polygon([(6, 92), (32, 80), (58, 92)], fill=osc(K, 1.15))
        r(13, 108, 39, 116, (24, 24, 26)); r(13, 108, 39, 2, osc(K, 1.2)); r(16, 112, 33, 24, (52, 62, 68)); r(16, 140, 33, 84, (44, 42, 44)); [r(a, 140, 1, 84, (128, 116, 100)) for a in (16, 32, 48)]; r(16, 152, 33, 10, (196, 62, 40)); r(18, 166, 12, 56, (66, 56, 50))
    A, B_ = np.array((x + F, 0, 124.)), np.array((x + W, 0, 124. + C)); To = tex(65, H, ocha, .035); panel((A[0], G - H - 3, A[2]), B_ - A, (0, H, 0), (.707, 0, -.707), To, (0, .1, 1, .5))
    corona = tex(65, 20, lambda r, d: (d.pieslice((0, 0, 64, 40), 180, 360, fill=osc(K, 1.1)), d.pieslice((5, 5, 59, 40), 180, 360, fill=osc(K, .8)), r(27, 8, 11, 11, osc(K, 1.16)))); panel((A[0], G - H - 22, A[2]), B_ - A, (0, 20, 0), (.707, 0, -.707), corona, M); panel((A[0] + 10, G - 88, A[2] - 1.5 + 10), (B_ - A) * .62, (0, 10, 0), (.707, 0, -.707), tex(40, 10, lambda r, d: (r(0, 0, 40, 10, (178, 58, 38)), letrero(r, 'BANCO', 20 - largo('BANCO') // 2, 2, (240, 232, 214))), 0), (.3, 0, 1, 0))
    plano((x + F, G - H - 3, 124 + C), (C, 0, 0), (0, 0, 60), (0, -1, 0), (110, 104, 96), M)
    for c in (5, 67, 129, F - 6): caja(x + c - 5, G - 194, 10, 145, 118, 124, osc(K, 1.05), m=M); caja(x + c - 7, G - 197, 14, 9, 115, 124, osc(K, 1.16), m=M); caja(x + c - 8, G - 53, 16, 5, 115, 124, osc(K, 1.1), m=M) # las pilastras con su capitel
    caja(x - 2, G - H - 3, F + 2, 5, 112, 124, osc(K, 1.12), m=M); caja(x, G - 51, F, 51, 121, 124, GRA, f=tex(F, 51, lambda r, d: (r(0, 0, F, 51, GRA), [r(azar(0, F), azar(2, 46), azar(3, 9), 1, osc(GRA, azar(.8, 1.25))) for _ in range(F)], r(0, 0, F, 2, osc(GRA, 1.5)), [r(a, 2, 1, 49, osc(GRA, .7)) for a in range(0, F, 32)], r(4, 12, 26, 30, (34, 48, 104)), [d.line([(azar(6, 26), azar(15, 38)), (azar(6, 26), azar(15, 38))], fill=(208, 214, 226)) for _ in range(9)])), m=(0, .35, 1, .15))
    panel((x + 98 - largo(nombre) / 2 - 3, G - 117, 117), (largo(nombre) + 6, 0, 0), (0, 11, 0), (0, 0, -1), tex(largo(nombre) + 6, 11, lambda r, d: (r(0, 0, largo(nombre) + 6, 11, (60, 44, 36)), letrero(r, nombre, 3, 2, (226, 208, 168)))), (.12, 0, 1, 0))

# ---------- 1231: el hotel de ladrillo gris, y el edificio blanco de los balcones ----------
def hotel_gris(x, W=346, nombre='HOTEL CUYO'):
    H, L, K, BL = 236, W - 88, (92, 84, 82), (196, 194, 190)
    def p(r, d):
        r(0, 0, W, H, osc(K, .72)); [r(a, y, azar(12, 26), 3, osc(K, azar(.84, 1.14))) for y in range(0, 166, 4) for a in range(-(y // 4 % 3) * 9, L, 24)]
        for f in range(4):
            for i in range(6): a, y = 14 + i * 42, 10 + f * 40; r(a - 2, y - 2, 22, 26, (206, 204, 200)); r(a, y, 18, 22, (34, 42, 54)); r(a, y, 18, int(azar(0, 18)), (156, 146, 126)); r(a + 9, y, 1, 22, (190, 188, 184)); (i * 7 + f * 3) % 11 == 4 and r(a, y, 18, 22, (208, 160, 92))
        r(0, 166, L, 70, (38, 34, 34)); r(0, 166, L, 20, (58, 48, 42)); r(0, 185, L, 1, (120, 98, 70)); [(r(a, 188, 37, 44, (30, 38, 46)), d.line([(a + 6, 228), (a + 18, 192)], fill=(74, 88, 100))) for a in range(5, L - 38, 42)]; r(110, 188, 38, 48, (212, 164, 96)); r(110, 188, 38, 10, (230, 194, 130)); r(128, 188, 2, 48, (70, 56, 44)); r(114, 214, 10, 14, (120, 78, 52)); letrero(r, nombre, 64 - largo(nombre, 2) // 2, 169, (222, 188, 116), 2)
        r(L, 0, 88, H, BL); [r(L + azar(0, 80), azar(0, 170), azar(4, 14), 2, osc(BL, azar(.9, 1.04))) for _ in range(40)]
        for f in range(4): y = 6 + f * 42; r(L + 10, y, 32, 34, (44, 50, 58)); r(L + 26, y, 1, 34, BL); r(L + 10, y, 14, 34, (176, 166, 146)); r(L + 52, y, 26, 34, (50, 56, 62)); r(L + 60, y + 4, 9, 7, (214, 214, 210))
        r(L, 172, 88, 64, (74, 88, 78)); r(L, 172, 88, 13, (54, 128, 74)); letrero(r, 'FARMACIA', L + 44 - largo('FARMACIA') // 2, 175, (236, 238, 230)); [r(L + 4, 188 + j, 80, 1, (52, 62, 56)) for j in range(0, 46, 4)]; r(0, 232, W, 4, (30, 28, 28))
    bloque(x, W, H, tex(W, H, p, .04), tex(90, H, lambda r, d: (_piedra(r, 90, H, BL), _chorrea(r, 90, 0, 120, BL))), m=(0, .14, 1, .4)); panel((x + 110, G - 51, 123.6), (38, 0, 0), (0, 10, 0), (0, 0, -1), liso((230, 194, 130)), (.7, 0, 1, 0), (0, 0, 16, 10))
    caja(x + 92, G - 58, 74, 5, 84, 124, (46, 38, 34), m=(0, .2, 1, .1)); [balcon(x + L + 6, G - 199 + f * 42, 78, osc(BL, .9), sale=14) for f in range(4) if f]

# ---------- la vereda: los plátanos, los bolardos, las rejillas ----------
def planta(T, x, z, e=1., m=(0, 0, 1, .15)): w, h = T[2] * e, T[3] * e; panel((x - w / 2, G - h, z), (w, 0, 0), (0, h, 0), (-.25, -.4, -.88), T, m)
def platano_alto(hojas=((150, 112, 62), (128, 112, 60), (104, 112, 62))):
    """Los plátanos de España: el tronco alto, claro y descascarado, que se abre bien arriba, y las hojas ralas que dejan ver el frente."""
    W, H = 210, 270; T = (176, 168, 146)
    def p(r, d):
        def rama(x, y, q, L, g, n):
            """De (x, y) sale para el ángulo q; en la punta se abre en dos, o lleva hojas."""
            for i in range(int(L)):
                f = g * (1 - .35 * i / L); k = osc(T, 1.05 if i % 23 < 13 else .92); d.line([(x - f / 2, y), (x + f / 2, y)] if abs(math.sin(q)) > .6 else [(x, y - f / 2), (x, y + f / 2)], fill=k); r(x + f / 2 - 1, y, 1, 1, osc(T, .6)); x += math.cos(q); y -= math.sin(q); q += azar(-.035, .035)
            if n == 0 or n == 1: puntas.append((x, y, n))
            if n: [rama(x, y, min(2.7, max(.42, q + s * azar(.28, .55))), L * azar(.6, .8), g * .66, n - 1) for s in (-1, 1)]
        puntas = []; cx = W / 2; x = cx
        # las hojas de atrás van antes que las ramas: por eso se dibujan dos veces
        estado = R_estado(); rama(cx, 160, 1.7, 40, 9, 3); rama(cx, 172, 1.15, 34, 7, 2)
        for (a, b, n) in puntas[:]:
            for _ in range(7 if n else 13): q = azar(2, 5); u, v = a + azar(-17, 17), b + azar(-13, 13); d.ellipse((u - q, v - q * .6, u + q, v + q * .6), fill=osc(elige(hojas), azar(.5, .74)))
        R_estado(estado); puntas.clear(); rama(cx, 160, 1.7, 40, 9, 3); rama(cx, 172, 1.15, 34, 7, 2)
        for y in range(158, H): # el tronco, que se ensancha abajo
            g = 9 + 7 * max(0, (y - 235) / 35) ** 2 + (y - 158) * .02; r(cx - g / 2, y, g, 1, T); r(cx - g / 2, y, 1, 1, osc(T, 1.18)); r(cx + g / 2 - 2, y, 2, 1, osc(T, .66))
        [r(cx - 4 + azar(0, 5), azar(160, H - 8), azar(1, 4), azar(3, 10), osc(elige([(126, 122, 100), (146, 130, 104), (204, 198, 176)]), azar(.9, 1.05))) for _ in range(44)]
        for (a, b, n) in puntas:
            for _ in range(5 if n else 12): q = azar(1.5, 4); u, v = a + azar(-16, 16), b + azar(-12, 12); d.ellipse((u - q, v - q * .6, u + q, v + q * .6), fill=osc(elige(hojas), azar(.85, 1.2)))
    return tex(W, H, p)
def R_estado(e=None):
    """Para dibujar dos veces lo mismo: da el estado del azar, o lo vuelve a poner."""
    import formas
    if e is None: return formas.R.bit_generator.state
    formas.R.bit_generator.state = e
def bolardos(x0, x1, paso=46):
    for x in np.arange(x0, x1, paso): torre(x, 78, G - 9, G - 3, 3.6, 4, (34, 34, 38), 8); torre(x, 78, G - 13, G - 9, 1.6, 3.6, (52, 52, 56), 8)
def rejilla(x):
    T = tex(34, 12, lambda r, d: (r(0, 0, 34, 12, (24, 24, 26)), [r(a, 1, 1, 10, (74, 72, 70)) for a in range(1, 34, 3)], r(0, 0, 34, 1, (92, 90, 88))), 0); panel((x, G - 3.4, 98), (34, 0, 0), (0, 0, -12), (0, -1, 0), T, (0, .2, 1, .1))
def esquina(x, *calles):
    """El palo de la esquina con los carteles azules de las calles."""
    torre(x, 72, G - 104, G - 3, 1.2, 1.6, (150, 150, 148), 6)
    for i, s in enumerate(calles): w = largo(s) + 10; panel((x - w / 2, G - 102 + i * 15, 70), (w, 0, 0), (0, 13, 0), (0, 0, -1), tex(w, 13, lambda r, d, s=s, w=w: (r(0, 0, w, 13, (34, 76, 130)), d.rectangle((0, 0, w - 1, 12), outline=(206, 212, 220)), letrero(r, s, 5, 4, (232, 234, 236)), 'Ñ' in s and (r(5 + largo(s[:s.index('Ñ')]) + 1, 2, 4, 1, (232, 234, 236)), r(5 + largo(s[:s.index('Ñ')]) + 4, 1, 2, 1, (232, 234, 236))))), (.12, 0, 1, 0))
def piedra_bola(w=480, h=20):
    """La acequia de piedra bola, con agua en el medio."""
    def p(r, d):
        r(0, 0, w, h, (60, 56, 52))
        for y in range(0, h, 4):
            for x in range(-(y // 4 % 2) * 3, w, 6): k = osc(elige([(138, 130, 120), (120, 114, 108), (152, 138, 122)]), azar(.8, 1.1)); d.ellipse((x, y, x + 5, y + 3), fill=k if not 7 <= y <= 13 else osc(k, .5))
        [r(azar(0, w), azar(8, 13), azar(4, 18), 1, (112, 128, 134)) for _ in range(50)]; [r(azar(0, w), azar(2, h - 2), 4, 2, elige([(150, 108, 58), (128, 88, 48)])) for _ in range(30)]; r(0, 0, w, 1, (150, 144, 134)); r(0, h - 1, w, 1, (150, 144, 134))
    return tex(w, h, p)
