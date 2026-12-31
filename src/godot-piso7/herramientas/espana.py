"""Av. España, a una cuadra de la Basílica de San Francisco, copiada de las 13 capturas que mandó Cris (26/12/2026). Se mira al oeste y se camina al norte, así
que los edificios van en el orden de verdad: 1234 (vidrio, con el local de los banderines), 1256 a 1282 (el ex Banco Hipotecario, de piedra marrón, con su patio),
Gutiérrez, 1312 (el hotel blanco de zócalo negro y palmeras), 1334 (la torre de ladrillo con un banco abajo), 1364 (el banco de piedra, con la entrada en la ochava)
y Necochea. El 1231 (hotel de ladrillo gris) está en la otra vereda: va en la calle del Cap. 5. Los nombres de los carteles son inventados.
Cada edificio es una función que recibe la x donde empieza; las usan modelar_cap5.py y modelar_cap6.py. Un píxel del dibujo es una unidad del juego."""
from formas import *
from autos import auto, micro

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
ARENA = (204, 170, 130)
def frente_en(p, q):
    """Un frente que va de p a q, dos lugares (x, z) del piso, de izquierda a derecha para el que lo mira: sirve para los que están en diagonal.
    Da pone(s, h, T): un dibujo pegado a s del borde y a h del piso; y bulto(s, h, w, alto, sale, k): algo que sobresale."""
    p, q = np.array(p, float), np.array(q, float); u = (q - p) / np.linalg.norm(q - p); n = np.array((u[1], -u[0])); L = lambda s, h, o: (p[0] + u[0] * s + n[0] * o, G - h, p[1] + u[1] * s + n[1] * o); N, N_ = (n[0], 0, n[1]), (u[0], 0, u[1])
    def pone(s, h, T, o=0., m=M, e=1.): panel(L(s, h + T[3] * e, o), (u[0] * T[2] * e, 0, u[1] * T[2] * e), (0, T[3] * e, 0), N, T, m)
    def bulto(s, h, w, alto, sale, k, T=None, m=M, desde=0.):
        a = (0, alto, 0); d = sale - desde; f = (u[0] * w, 0, u[1] * w); T = T or liso(k); sub = (0, 0, T[2], T[3]); panel(L(s, h + alto, sale), f, a, N, T, m, sub)
        panel(L(s, h + alto, desde), (n[0] * d, 0, n[1] * d), a, tuple(-v for v in N_), liso(osc(k, .92)), m); panel(L(s + w, h + alto, sale), (-n[0] * d, 0, -n[1] * d), a, N_, liso(osc(k, .92)), m)
        for y, v, c in ((h + alto, -1, 1.1), (h, 1, .7)): panel(L(s, y, desde), f, (n[0] * d, 0, n[1] * d), (0, v, 0), liso(osc(k, c)), m)
    return pone, bulto, L
def hipotecario(x, abre=False):
    """El edificio más grande de la cuadra, copiado de las fotos de Cris. No hace esquina: la vereda sigue recta, pero el frente va en diagonal, metido
    hacia adentro, entre un ala que sigue a España y otra que da a Gutiérrez; en el medio queda la placita con los canteros y los faroles.
    Ocupa HIPO de ancho. Devuelve los lugares de sus luces. abre: para la vista isométrica, que mira desde el sudeste y en diagonal lo vería justo de canto:
    el frente gira un poco hacia España, la placita tiene el fondo del mapa y van los canteros de la entrada."""
    K, FR_, ALA, HF, HA, EM = ARENA, 300, 300, 360, 276, 14; W = HIPO - 512; xa, xb = x + W, x + HIPO; zc = 124; A, B_ = (xa, zc + ALA), (xa + 212, zc + ALA + 212)
    if abre: ALA = 200; A = (xa, zc + ALA); B_ = (xa + 282, A[1] + 103); xb = B_[0] + ALA
    LAB = lambda r, a, y, w, h, k=K: (r(a, y, w, h, osc(k, 1.12)), r(a, y, 1, h, osc(k, .7)), r(a + w - 1, y, 1, h, osc(k, .74)), [(r(a + w / 2 - 2 + (i % 2) * 2, y + 3 + i * 4, 2, 2, osc(k, .66)), r(a + w / 2 + (i % 2) - 1, y + 5 + i * 4, 1, 1, osc(k, 1.3))) for i in range(int(h // 4) - 1)]) # una pilastra labrada
    def tondo(r, d, a, y, rx, ry, k=K): d.ellipse((a - rx, y - ry, a + rx, y + ry), fill=osc(k, 1.16), outline=osc(k, .62)); d.ellipse((a - rx + 3, y - ry + 3, a + rx - 3, y + ry - 3), fill=osc(k, .76)); r(a - 1, y - ry / 2, 3, ry, osc(k, 1.2)); r(a - 3, y - 1, 7, 2, osc(k, 1.1))
    def ven(r, d, a, y, w, h, k=K, copete=True): # la ventana de reja, con su copete de hierro
        r(a - 3, y - 3, w + 6, h + 6, osc(k, 1.1)); r(a - 4, y + h + 3, w + 8, 3, osc(k, .62)); r(a, y, w, h, (24, 32, 36)); r(a, y, w, h * .35, (60, 58, 52)); _reja(r, a - 2, y - 1, w + 3, h + 3)
        if copete: d.line([(a - 2, y - 2), (a + w / 2, y - 9), (a + w + 1, y - 2)], fill=HIERRO_); d.arc((a + w / 2 - 4, y - 10, a + w / 2 + 4, y - 3), 0, 360, fill=HIERRO_)
    def banda(r, a, y, w, k=K): r(a, y, w, 2, osc(k, 1.22)); r(a, y + 2, w, 3, osc(k, .94)); [r(q, y + 5, 2, 3, osc(k, .66)) for q in np.arange(a + 1, a + w - 1, 5)]; r(a, y + 8, w, 1, osc(k, .58))
    def moldura(r, d, a, y, w, h, hueco, g, k=K): # un arco con sus anillos labrados
        for e, f in zip(range(g, 0, -3), (.8, 1.18, .72, 1.1, .8, 1.16)): _arco(r, d, a, y, w, h, hueco, osc(k, f), e)
        c, R_ = a + w / 2, w / 2 + g - 3; [r(c + math.cos(q) * R_ - 1, y + w / 2 - math.sin(q) * R_ - 1, 2, 2, osc(k, .62)) for q in np.linspace(0, math.pi, int(R_ * .8))]
    # --- el frente en diagonal ---
    def frente(r, d):
        H, c = HF, FR_ / 2; Y = lambda h: H - h; _piedra(r, FR_, H, K); _chorrea(r, FR_, 34, 70, K); _chorrea(r, FR_, 200, 60, K)
        r(0, 0, FR_, 4, osc(K, 1.24)); r(0, 4, FR_, 4, osc(K, .5)); [r(a, 8, 5, 5, osc(K, .66)) for a in range(1, FR_, 9)]; [d.arc((a, 15, a + 9, 23), 180, 360, fill=osc(K, .68)) for a in range(0, FR_, 10)]; banda(r, 0, 24, FR_)
        for i in range(5): a = c - 78 + i * 32; moldura(r, d, a, Y(330), 28, 44, (54, 40, 34), 4); r(a, Y(330) + 20, 28, 3, (86, 62, 48)); [r(a + 1 + j, Y(300), 2, 13, osc(K, 1.05)) for j in range(1, 26, 5)]; r(a, Y(301), 28, 2, osc(K, 1.24)); [(r(a + 8, Y(283) + j * 3, 14 - j * 4, 3, osc(K, .82 + j * .1))) for j in range(3)]
        r(c - 84, Y(287), 168, 3, osc(K, 1.2)); [tondo(r, d, c + s * 126, Y(308), 9, 9) for s in (-1, 1)]
        for s in (-1, 1): ven(r, d, c + s * 80 - 8, Y(222), 18, 26, copete=False); ven(r, d, c + s * 133 - 8, Y(136), 16, 20, copete=False); ven(r, d, c + s * 133 - 9, Y(58), 18, 38)
        r(c - 26, Y(232), 52, 46, osc(K, 1.05)); LAB(r, c - 25, Y(230), 9, 44); LAB(r, c + 16, Y(230), 9, 44); r(c - 12, Y(222), 24, 34, (28, 34, 40)); _reja(r, c - 12, Y(222), 24, 34); banda(r, c - 28, Y(236), 56); d.arc((c - 12, Y(248), c + 12, Y(228)), 180, 360, fill=osc(K, .6)); tondo(r, d, c, Y(242), 5, 6)
        for s in (-1, 1): # las volutas y los pináculos
            [d.arc((c + s * (34 + i * 9) - 6, Y(206 - i * 9), c + s * (34 + i * 9) + 6, Y(192 - i * 9)), 0, 360, fill=osc(K, f)) for i in range(3) for f in (.6,)]
            for o, h in ((57, 48), (107, 34)): a = c + s * o; r(a - 4, Y(174 + h * .4), 8, h * .4, osc(K, 1.12)); d.polygon([(a - 4, Y(174 + h * .4)), (a, Y(174 + h)), (a + 4, Y(174 + h * .4))], fill=osc(K, 1.06)); r(a + 2, Y(174 + h * .4), 2, h * .4, osc(K, .7)); d.ellipse((a - 3, Y(176 + h * .7), a + 3, Y(170 + h * .7)), fill=osc(K, 1.2))
        # la portada labrada: el portón, el reloj, los medallones y las dos puertas menores con su balconcito
        r(c - 116, Y(172), 232, 172, osc(K, 1.04)); r(c - 54, Y(130), 108, 130, osc(K, 1.0)); [r(c - 54 + i * 6 + (j % 2) * 3, Y(128) + j * 5, 3, 3, osc(K, .8)) for i in range(18) for j in range(13)]; banda(r, c - 118, Y(174), 236); banda(r, c - 118, Y(96), 64); banda(r, c + 54, Y(96), 64); r(c - 54, Y(133), 108, 3, osc(K, .66))
        r(c - 40, Y(164), 80, 26, osc(K, 1.22)); letrero(r, 'BANCO', c - largo('BANCO', 2) // 2, Y(158), (74, 40, 24), 2)
        for s in (-1, 1): e = c + s * 82; tondo(r, d, e, Y(152), 10, 10); _arco(r, d, e - 10, Y(138), 20, 42, (26, 32, 36), osc(K, 1.16), 3); r(e - 1, Y(130), 1, 34, (66, 72, 68)); [d.arc((e - 14 + i * 9, Y(76), e - 5 + i * 9, Y(64)), 0, 360, fill=osc(K, .62)) for i in range(3)]; d.polygon([(e - 8, Y(80)), (e, Y(64)), (e + 8, Y(80))], fill=osc(K, 1.2)); moldura(r, d, e - 13, Y(56), 26, 56, (30, 26, 26), 5); r(e, Y(44), 1, 44, (58, 46, 38)); tondo(r, d, c + s * 35, Y(117), 9, 13)
        for o in (108, 56): [LAB(r, c + s * o - 7, Y(h), 14, g) for s in (-1, 1) for h, g in ((165, 66), (86, 86))]
        moldura(r, d, c - 28, Y(76), 56, 76, (32, 40, 36), 16); [r(c - 27 + i * 9, Y(49) + j * 8, 7, 6, (52, 62, 54)) for i in range(6) for j in range(6)]; [r(c - 25 + i * 9, Y(49) + 2 + j * 8, 2, 2, (96, 104, 86)) for i in range(6) for j in range(6)]; r(c - 1, Y(74), 2, 74, (20, 24, 24)); r(c - 28, Y(50), 56, 1, (20, 24, 24)); [d.line([(c, Y(50)), (c + math.cos(q) * 26, Y(50) - math.sin(q) * 25)], fill=(66, 78, 66)) for q in np.linspace(.3, 2.84, 7)]
        d.ellipse((c - 13, Y(122), c + 13, Y(96)), fill=osc(K, 1.2), outline=osc(K, .6)); d.ellipse((c - 9, Y(118), c + 9, Y(100)), fill=(170, 196, 188)); d.line([(c, Y(109)), (c + 5, Y(112))], fill=(26, 26, 30)); d.line([(c, Y(109)), (c - 6, Y(108))], fill=(26, 26, 30)); [r(c + math.cos(q) * 7.5, Y(109) - math.sin(q) * 7.5, 1, 1, (40, 44, 48)) for q in np.arange(0, 6.2, .524)]
        [d.arc((c + s * 20 - 6, Y(108), c + s * 20 + 6, Y(96)), 0, 360, fill=osc(K, .6)) for s in (-1, 1)]; r(0, H - 6, FR_, 6, osc(K, .62))
    pone, bulto, L = frente_en(A, B_); c = FR_ / 2; pone(0, EM, tex(FR_, HF, frente, .03)); es = lambda h: h + EM
    luz_reloj = tex(18, 18, lambda r, d: (r(0, 0, 18, 18, (0, 0, 0, 0)), d.ellipse((0, 0, 17, 17), fill=(222, 214, 176)), d.line([(9, 9), (14, 6)], fill=(26, 26, 30)), d.line([(9, 9), (3, 10)], fill=(26, 26, 30)), [r(9 + math.cos(q) * 7, 9 - math.sin(q) * 7, 1, 1, (60, 56, 48)) for q in np.arange(0, 6.2, .524)]), 0); pone(c - 9, es(100), luz_reloj, .7, (.55, 0, 1, 0))
    bulto(-6, es(HF - 5), FR_ + 12, 6, 16, osc(K, 1.1)); bulto(-3, es(HF - 11), FR_ + 6, 6, 8, osc(K, .9))
    for a, g in ((-1, 1), (1, 1)):
        for o in (108, 56): bulto(c + a * o - 7, es(0), 14, 172, 6, osc(K, 1.08), tex(14, 172, lambda r, d: LAB(r, 0, 0, 14, 172), .02)); bulto(c + a * o - 9, es(88), 18, 6, 9, osc(K, 1.16)); bulto(c + a * o - 9, es(168), 18, 7, 9, osc(K, 1.16)); bulto(c + a * o - 9, 0, 18, 24, 9, osc(K, .9))
        bulto(c + a * 82 - 17, es(92), 34, 4, 13, osc(K, .92)); ba = tex(34, 16, lambda r, d: _reja(r, 0, 0, 33, 16, 3), 0); pone(c + a * 82 - 17, es(96), ba, 13, (0, 0, 1, .1))
    bulto(c - 116, es(172), 232, 5, 8, osc(K, 1.12)); bulto(c - 86, es(283), 172, 5, 8, osc(K, 1.1))
    def coro(r, d): # las esculturas que lo coronan
        for i in range(17): a = 8 + i * 9; h = 13 + 6 * math.exp(-((i - 8) / 2.4) ** 2) + azar(-1, 1); k = osc(K, azar(.92, 1.14)); r(a, 27 - h, 5, h, k); d.ellipse((a, 23 - h, a + 4, 27 - h), fill=osc(k, 1.1)); r(a + 4, 28 - h, 1, h - 1, osc(k, .62)); d.line([(a + 2, 26 - h * .6), (a + 9, 26 - h * .75)], fill=osc(k, .82), width=2)
        r(0, 25, 166, 3, osc(K, 1.1)); tondo(r, d, 83, 12, 8, 10)
    pone(c - 83, es(HF), tex(166, 28, coro, .02), 6, (0, 0, 1, .4))
    # el techo y la espalda, para que no se vea hueco
    n = np.array((1, -1)) / 2 ** .5; panel((A[0], G - es(HF), A[1]), (B_[0] - A[0], 0, B_[1] - A[1]), (-90, 0, 90), (0, -1, 0), liso((112, 62, 46)), M, (0, 0, 16, 16))
    # --- las dos alas que cierran la placita: tres arcos ciegos con ventanas de reja, la banda, el balcón, los medallones y el alero de tejas ---
    def tejas(r, w): r(0, 0, w, 9, (124, 70, 50)); [(r(a, 1, 1, 8, (84, 46, 36)), r(a + 2, 6, 3, 3, (158, 96, 68))) for a in range(0, w, 6)]; r(0, 9, w, 3, (58, 42, 36)); [r(a, 12, 3, 5, osc(K, .6)) for a in range(1, w, 8)]
    def ala(espejo):
        def p(r, d):
            Y = lambda h: HA - h; _piedra(r, ALA, HA, osc(K, .98)); _chorrea(r, ALA, 18, 60, K); _chorrea(r, ALA, 146, 40, K); tejas(r, ALA); banda(r, 0, 20, ALA); banda(r, 0, Y(106), ALA)
            for i in range(3):
                a = 50 + i * 100; moldura(r, d, a - 38, Y(98), 76, 98, osc(K, .86), 6); ven(r, d, a - 14, Y(66), 28, 46); r(a - 38, Y(12), 76, 12, osc(K, .7))
                if i < 2: LAB(r, a + 43, Y(60), 14, 60); r(a + 41, Y(66), 18, 6, osc(K, 1.18))
                ven(r, d, a - 13, Y(244), 26, 38)
                i != 1 and tondo(r, d, a, Y(150), 12, 14)
            r(120, Y(184), 60, 78, osc(K, 1.06)); LAB(r, 120, Y(180), 11, 74); LAB(r, 169, Y(180), 11, 74); banda(r, 116, Y(186), 68); _arco(r, d, 137, Y(170), 26, 64, (26, 32, 34), osc(K, 1.16), 3); r(149, Y(160), 1, 54, (60, 66, 60)); tondo(r, d, 150, Y(194), 8, 9); [d.arc((150 + s * 16 - 6, Y(196), 150 + s * 16 + 6, Y(186)), 180, 360, fill=osc(K, .6)) for s in (-1, 1)]; r(0, HA - 5, ALA, 5, osc(K, .56))
        return tex(ALA, HA, p, .03)
    AL = ala(0); lado = tex(124, HA, lambda r, d: (_piedra(r, 124, HA, osc(K, .94)), _chorrea(r, 124, 18, 90, K), tejas(r, 124), banda(r, 0, 20, 124), banda(r, 0, HA - 106, 124), [(ven(r, d, a, HA - 244, 24, 38), ven(r, d, a, HA - 160, 24, 38), moldura(r, d, a - 14, HA - 92, 52, 92, osc(K, .84), 5), ven(r, d, a, HA - 62, 24, 42)) for a in (20, 80)], r(0, HA - 5, 124, 5, osc(K, .56))), .03)
    for p, q in (((xa, zc), A), (B_, (xb, B_[1]))):
        pone, bulto, _ = frente_en(p, q); pone(0, 3, AL); bulto(-2, HA, ALA + 4, 5, 12, (112, 62, 46)); bulto(0, 103, ALA, 4, 6, osc(K, 1.12)); bulto(126, 106, 48, 4, 13, osc(K, .92)); pone(126, 110, tex(48, 17, lambda r, d: _reja(r, 0, 0, 47, 17, 3), 0), 13, (0, 0, 1, .1)); [bulto(a, 3, 12, 60, 5, osc(K, 1.06), tex(12, 60, lambda r, d: LAB(r, 0, 0, 12, 60), .02)) for a in (94, 194) if a + 12 <= ALA]
    [frente_en((xb, B_[1] + i * 124), (xb, B_[1] + i * 124 + 124))[0](0, 3, lado) for i in range(3)] # el costado que sigue por Gutiérrez
    plano((x, G - HA - 3, zc + ALA + 90), (W, 0, 0), (0, 0, -ALA - 90), (0, -1, 0), (112, 62, 46), M); plano((B_[0], G - HA - 3, B_[1] + 380), (ALA, 0, 0), (0, 0, -380), (0, -1, 0), (112, 62, 46), M)
    # --- el ala de España, como en la foto del costado: columnas labradas con su capitel, balcón y frontón; abajo, la librería ---
    def esp(r, d):
        Y = lambda h: HA - h; c = W / 2; _piedra(r, W, HA, K); _chorrea(r, W, 18, 80, K); _chorrea(r, W, 150, 40, K); tejas(r, W); banda(r, 0, 20, W); banda(r, 0, Y(108), W); banda(r, 0, Y(202), W)
        for i, a in enumerate((c - 72, c, c + 72)):
            moldura(r, d, a - 27, Y(98), 54, 98, osc(K, .84) if i != 1 else (18, 24, 24), 6)
            if i != 1: tondo(r, d, a, Y(80), 11, 11); ven(r, d, a - 11, Y(56), 22, 38); ven(r, d, a - 12, Y(170), 24, 40); r(a - 16, Y(118), 32, 7, osc(K, .8)); r(a - 13, Y(116), 26, 3, osc(K, 1.2)); ven(r, d, a - 9, Y(238), 20, 18, copete=False)
            else:
                [r(a - 26 + i * 4, Y(72), 1, 72, (56, 84, 72)) for i in range(14)]; [r(a - 27, Y(h), 54, 2, (66, 96, 84)) for h in (72, 38)]; r(a - 1, Y(72), 2, 72, (78, 110, 98)); [d.line([(a, Y(72)), (a + math.cos(q) * 25, Y(72) - math.sin(q) * 24)], fill=(56, 84, 72)) for q in np.linspace(.15, 2.99, 9)]; r(a - 24, Y(88), 48, 11, (150, 112, 60)); letrero(r, 'LIBRERIA', a - largo('LIBRERIA') // 2, Y(86), (244, 226, 176))
                r(a - 17, Y(180), 34, 74, osc(K, 1.1)); _arco(r, d, a - 13, Y(174), 26, 66, (30, 44, 42), osc(K, 1.2), 3); [r(a - 12, Y(160) + j, 24, 1, (48, 66, 60)) for j in range(0, 50, 3)]; r(a, Y(162), 1, 54, (18, 26, 26)); r(a - 20, Y(238), 40, 34, osc(K, 1.1)); ven(r, d, a - 13, Y(232), 26, 26, copete=False); d.polygon([(a - 24, Y(238)), (a, Y(250)), (a + 24, Y(238))], fill=osc(K, 1.18)); d.polygon([(a - 16, Y(239)), (a, Y(246)), (a + 16, Y(239))], fill=osc(K, .78))
        r(0, HA - 5, W, 5, osc(K, .56))
    pone, bulto, _ = frente_en((x, zc), (xa, zc)); pone(0, 3, tex(W, HA, esp, .03)); bulto(-2, HA, W + 6, 5, 12, (112, 62, 46)); bulto(0, 107, W, 5, 8, osc(K, 1.12)); bulto(0, 201, W, 5, 8, osc(K, 1.1)); pila = tex(13, 90, lambda r, d: LAB(r, 0, 0, 13, 90), .02)
    for a in (W / 2 - 108, W / 2 - 43, W / 2 + 30, W / 2 + 95): bulto(a, 112, 13, 88, 7, osc(K, 1.1), pila); bulto(a - 2, 194, 17, 8, 11, osc(K, 1.2)); bulto(a, 3, 13, 104, 7, osc(K, 1.04), pila); bulto(a - 2, 96, 17, 11, 11, osc(K, 1.2)); bulto(a - 2, 3, 17, 16, 10, osc(K, .86))
    bulto(W / 2 - 26, 112, 52, 4, 15, osc(K, .9)); pone(W / 2 - 26, 116, tex(52, 17, lambda r, d: _reja(r, 0, 0, 51, 17, 3), 0), 15, (0, 0, 1, .1)); frente_en((x, zc + 90), (x, zc))
    if abre: return _entrada(xa, xb, zc, A, B_, frente_en(A, B_), K)
    # --- la placita: el piso, la escalinata, los canteros con su cerco, los faroles de tres brazos ---
    pi = tex(256, 256, lambda r, d: [r(a, b, 15, 15, osc((156, 140, 122), azar(.86, 1.08))) for a in range(0, 256, 16) for b in range(0, 256, 16)] + [r(azar(0, 230), azar(0, 250), 5, 2, elige([(150, 108, 58), (128, 88, 48), (166, 128, 70)])) for _ in range(70)])
    [panel((xa + i * 256, G - 3, zc + j * 256 + 256), (256, 0, 0), (0, 0, -256), (0, -1, 0), pi, (0, .4, 1, .25)) for i in range(2) for j in range(2)]
    pone, bulto, L = frente_en(A, B_); es_ = osc((214, 200, 180), 1.); [bulto(c - 74 - i * 5, 3, 148 + i * 10, EM - 3 - i * 3.6, 14 + i * 9, osc(es_, 1 - .03 * i), m=(0, .3, 1, .2)) for i in range(4)]; [bulto(c + s * 96 - 9, 3, 18, 28, 40, osc(K, 1.06)) for s in (-1, 1)]
    ver = tex(120, 22, lambda r, d: (r(0, 0, 120, 22, (36, 54, 34)), [r(azar(0, 118), azar(0, 20), 2, 2, osc((66, 92, 48), azar(.6, 1.3))) for _ in range(460)], [r(azar(0, 118), azar(3, 18), 2, 2, elige([(190, 74, 88), (214, 190, 96), (150, 96, 168)])) for _ in range(16)])); arbu = tex(46, 40, lambda r, d: [d.ellipse((a - 5, b - 4, a + 5, b + 4), fill=osc((66, 90, 50), azar(.6, 1.2))) for a, b in ((azar(6, 40), azar(6, 36)) for _ in range(34))])
    cantero = lambda x0, z0, w, d_: (caja(x0, G - 6, w, 3, z0, z0 + d_, (150, 140, 126)), caja(x0 + 3, G - 22, w - 6, 17, z0 + 3, z0 + d_ - 3, (42, 62, 38), f=ver, s=ver, t=ver, fs=(0, 0, min(120, w - 6), 17), ss=(0, 0, min(120, d_), 17), ts=(0, 0, min(120, w - 6), 22)))
    for i in range(3): cantero(xa + 14, zc + 24 + i * 92, 38, 74); cantero(xb - 88 - i * 92, B_[1] - 54, 74, 38)
    for i, (a, b) in enumerate(((xa + 33, zc + 70), (xa + 34, zc + 180), (xb - 60, B_[1] - 34), (xb - 170, B_[1] - 34), (xa + 60, zc + 270), (xb - 256, B_[1] - 46))): planta(arbu, a, b, 1.1)
    luces = []
    for a, b in ((xa + 96, zc + 214), (xb - 214, B_[1] - 96), (xa + 74, zc + 40)):
        torre(a, b, G - 13, G - 3, 8, 9, (170, 158, 138), 8); torre(a, b, G - 72, G - 13, 1.4, 2.4, HIERRO_, 6, False); tubo((a - 11, G - 68, b), (a + 11, G - 68, b), 1., HIERRO_)
        for o, h in ((-11, 70), (0, 80), (11, 70)): caja(a + o - 3, G - h - 5, 6, 8, b - 3, b + 3, (255, 222, 160), m=(1.4, 0, 0, 0)); caja(a + o - 4, G - h - 7, 8, 2, b - 4, b + 4, HIERRO_)
        luces.append(((a, G - 92, b - 6), 42000))
    p = L(c, 60, 70); return luces + [((p[0], p[1], p[2]), 90000), ((L(c, 210, 90)[0], G - 210, L(c, 210, 90)[2]), 120000), ((xb - 150, G - 130, B_[1] - 110), 90000), ((xa + 100, G - 130, zc + 170), 60000)]
def _entrada(xa, xb, zc, A, B_, en_, K):
    """La entrada de la esquina, de las fotos de Cris: la escalinata de mármol, los pilares bajos, los canteros con su cerco contra las dos alas y sobre la vereda, y los faroles de tres brazos."""
    pone, bulto, L = en_; c = 150; es_ = (214, 200, 180); EM = 14
    [bulto(c - 96 - i * 6, 3, 192 + i * 12, EM - 1 - i * 2.4, 16 + i * 9, osc(es_, 1 - .035 * i), m=(0, .3, 1, .2)) for i in range(5)]
    for s in (-1, 1): bulto(c + s * 128 - 10, 3, 20, 26, 44, osc(K, 1.06)); bulto(c + s * 128 - 12, 29, 24, 4, 47, osc(K, 1.18))
    for i, (x0, d0, w, f) in enumerate(CANTEROS_H):
        x0 += xa; z0 = zc + d0; ver = tex(int(w), 24, lambda r, d: (r(0, 0, w, 24, (36, 54, 34)), [r(azar(0, w - 2), azar(0, 22), 2, 2, osc((66, 92, 48), azar(.6, 1.35))) for _ in range(int(w * 4))]), 0); lad = tex(int(f), 24, lambda r, d: (r(0, 0, f, 24, (32, 48, 30)), [r(azar(0, f - 2), azar(0, 22), 2, 2, osc((60, 84, 44), azar(.6, 1.3))) for _ in range(int(f * 4))]), 0)
        dentro = tex(int(w), int(f), lambda r, d: (r(0, 0, w, f, (58, 44, 34)), [r(azar(0, w - 2), azar(0, f - 2), 2, 2, osc((70, 96, 50), azar(.6, 1.35))) for _ in range(int(w * f / (5 if min(w, f) < 30 else 9)))], min(w, f) > 30 and [r(azar(4, w - 8), azar(4, f - 8), 3, 3, elige([(196, 78, 92), (220, 196, 104), (228, 224, 210), (158, 104, 176)])) for _ in range(int(w * f / 190))]), 0)
        caja(x0 - 3, G - 7, w + 6, 4, z0 - 3, z0 + f + 3, (170, 160, 142)); h = 17 if min(w, f) < 30 else 11 # el cerco va más alto que las flores
        caja(x0, G - 7 - h, w, h, z0, z0 + f, (42, 62, 38), f=ver, s=lad, t=dentro, fs=(0, 0, w, h), ss=(0, 0, f, h), ts=(0, 0, w, f))
    for s in (-1, 1):
        a, _, b = L(c + s * 150, 0, 66); torre(a, b, G - 13, G - 3, 8, 9, (170, 158, 138), 8); torre(a, b, G - 72, G - 13, 1.4, 2.4, HIERRO_, 6, False); tubo((a - 11, G - 68, b), (a + 11, G - 68, b), 1., HIERRO_)
        for o, h in ((-11, 70), (0, 80), (11, 70)): caja(a + o - 3, G - h - 5, 6, 8, b - 3, b + 3, (255, 222, 160), m=(1.4, 0, 0, 0)); caja(a + o - 4, G - h - 7, 8, 2, b - 4, b + 4, HIERRO_)
    return []
CANTEROS_H = ((12, 16, 44, 150), (320, 246, 150, 44), (70, 4, 104, 18), (292, 4, 176, 18), (452, 42, 18, 84), (452, 176, 18, 58)) # de la entrada: cuánto al norte del ala de España, cuánto adentro de la vereda, ancho y fondo
HIPO = 732 # el ancho de todo: 220 del ala de España y 512 de la placita

# ---------- los frentes comunes del centro ----------
PB_ = 74 # lo que mide la planta baja, con su local
def _local(r, d, w, y, k, nombre, tinta, abierto):
    """La planta baja: el zócalo de granito, el cartel, la persiana o la vidriera y la puerta de los departamentos."""
    GR_ = (72, 66, 66); r(0, y, w, PB_, osc(k, .82)); r(0, y, w, 2, osc(k, 1.2)); r(0, y + PB_ - 8, w, 8, GR_); c = elige([(96, 102, 108), (74, 88, 100), (102, 86, 72), (84, 96, 84)]); pu = 24 if w > 150 else 0
    q = w - 14 - pu; n = max(1, round(q / 78)); r(5, y + 24, q + 4, PB_ - 24, (38, 34, 36))
    for i in range(n):
        a, e = 7 + i * q / n, q / n - 4
        if abierto and i == 0: # la vidriera, con lo que quedó adentro
            r(a, y + 26, e, PB_ - 32, (30, 38, 48)); r(a, y + 26, e, 16, (44, 52, 62)); [(r(a + 5 + j * 13, y + 50, 9, azar(10, 18), elige([(150, 62, 54), (196, 164, 84), (78, 112, 140), (206, 198, 180)]))) for j in range(int((e - 8) // 13))]; r(a, y + 66, e, 2, (96, 74, 54)); [d.line([(a + j, y + 66), (a + j + 15, y + 27)], fill=(92, 108, 120)) for j in (8, e - 24)]; [d.line([(a + e * .6, y + 48), (a + e * .6 + math.cos(v) * 13, y + 48 + math.sin(v) * 13)], fill=(150, 164, 172)) for v in np.arange(0, 6.2, .9)]
        else:
            r(a, y + 26, e, PB_ - 27, c); [(r(a, y + 26 + j, e, 1, osc(c, .66)), r(a, y + 27 + j, e, 1, osc(c, 1.14))) for j in range(0, PB_ - 28, 5)]
            if azar(0, 1) < .55: [r(a + azar(4, e - 24), y + azar(40, 68), azar(6, 20), 2, elige([(172, 56, 50), (62, 106, 150), (206, 200, 186)])) for _ in range(6)]
            else: [(r(a + 4 + j * 15, y + 44 + j % 2 * 3, 13, 17, elige([(206, 196, 172), (190, 176, 140), (176, 190, 184)])), r(a + 6 + j * 15, y + 47 + j % 2 * 3, 9, 2, (120, 60, 50)), r(a + 6 + j * 15, y + 51 + j % 2 * 3, 8, 6, (110, 108, 104))) for j in range(int(azar(1, 4)))]
    if pu: a = w - pu - 4; r(a, y + 16, pu, PB_ - 16, osc(k, .56)); r(a + 3, y + 19, pu - 6, 9, (56, 66, 76)); r(a + 3, y + 30, pu - 6, PB_ - 31, (66, 46, 34)); [r(a + 5 + j * 8, y + 33, 6, 30, (34, 42, 50)) for j in (0, 1)]; [r(a + 5 + j * 3, y + 33, 1, 30, HIERRO_) for j in range(5)]; r(a + pu - 6, y + 52, 2, 4, (200, 168, 92))
    if nombre: r(4, y + 3, w - 8 - pu, 19, osc(tinta, .6)); r(5, y + 4, w - 10 - pu, 17, tinta); r(5, y + 4, w - 10 - pu, 1, osc(tinta, 1.5)); e = 2 if largo(nombre, 2) < w - 20 - pu else 1; letrero(r, nombre, (w - pu - largo(nombre, e)) // 2, y + (5 if e == 2 else 9), (240, 232, 212), e)
def _balaustres(r, w, h, k): r(0, 0, w, 2, osc(k, 1.16)); r(0, h - 2, w, 2, osc(k, .9)); [r(a, 2, 2, h - 4, osc(k, 1.02)) for a in range(1, int(w), 4)]
def edificio(x, w, estilo, k, nombre=None, tinta=(60, 60, 70), h=0, abierto=False, toldo=None, z=124, luz=True):
    """Un frente del centro de Mendoza. estilo: casona (de fines del 1800, balcones de hierro y balaustrada), sesenta (los balcones corridos, bien alto),
    ladrillo (departamentos con bandas de hormigón) o deco (aletas verticales y remate escalonado)."""
    H = h or {'casona': 214, 'sesenta': 300, 'ladrillo': 282, 'deco': 246}[estilo]; Y0 = H - PB_; VI = lambda: elige([(38, 48, 62), (32, 42, 56), (46, 56, 68), (104, 96, 82)]); PR = []
    if estilo == 'casona': n = max(2, round(w / 52)); paso = w / n
    elif estilo == 'deco': n = max(3, round(w / 44)); paso = w / n
    else: n = max(3, round(w / 40)); paso = (w - 12) / n
    def p(r, d):
        _piedra(r, w, H, k); _local(r, d, w, Y0, k, nombre, tinta, abierto)
        if estilo == 'casona':
            r(0, 0, w, 5, osc(k, 1.2)); [r(a, 5, 3, 12, osc(k, 1.05)) for a in range(1, w, 5)]; r(0, 5, w, 12, osc(k, .8)); [r(a, 5, 3, 12, osc(k, 1.12)) for a in range(1, w, 5)]; r(0, 17, w, 3, osc(k, 1.2)); r(0, 20, w, 3, osc(k, .56)); [r(a, 23, 4, 4, osc(k, .74)) for a in range(1, w, 8)]; _chorrea(r, w, 24, 40, k)
            pisos = max(1, (Y0 - 34) // 62)
            for f in range(pisos):
                y = Y0 - 8 - (f + 1) * 62 + 8
                for i in range(n):
                    a = (i + .5) * paso - 11; r(a - 4, y - 4, 30, 56, osc(k, 1.14)); r(a, y, 22, 50, osc((74, 60, 48), 1)); r(a + 2, y + 2, 8, 46, VI()); r(a + 12, y + 2, 8, 46, VI()); r(a, y + 13, 22, 1, (74, 60, 48))
                    if azar(0, 1) < .35: c = elige([(84, 104, 92), (112, 92, 72)]); r(a, y, 22, 50, c); [r(a + 1, y + 2 + j, 20, 1, osc(c, .68)) for j in range(0, 46, 3)]; r(a + 10, y, 1, 50, osc(c, .5)) # los postigos cerrados
                    if (i + f) % 2: d.polygon([(a - 6, y - 5), (a + 11, y - 13), (a + 27, y - 5)], fill=osc(k, 1.2)); d.polygon([(a - 1, y - 6), (a + 11, y - 11), (a + 22, y - 6)], fill=osc(k, .76))
                    else: d.pieslice((a - 5, y - 13, a + 26, y + 5), 180, 360, fill=osc(k, 1.18)); r(a + 9, y - 11, 4, 5, osc(k, .78))
                for i in range(n + 1): a = min(max(0, i * paso - 4), w - 8); r(a, y - 8, 8, 62, osc(k, 1.08)); r(a, y - 8, 1, 62, osc(k, .76)); r(a - 1, y - 8, 10, 4, osc(k, 1.22)); r(a + 3, y, 2, 48, osc(k, .9))
                r(0, y + 56, w, 2, osc(k, 1.2)); r(0, y + 58, w, 2, osc(k, .6)); PR.append(y)
        elif estilo == 'sesenta':
            f, y = 0, Y0 - 44
            while y > -44:
                r(0, y, w, 44, osc(k, .9))
                for i in range(n):
                    a = 6 + i * paso; c = VI(); r(a, y + 4, paso - 3, 27, (150, 150, 146)); r(a + 1, y + 5, paso - 5, 25, c); r(a + paso / 2 - 1, y + 5, 1, 25, (150, 150, 146)); d.line([(a + 3, y + 26), (a + 9, y + 8)], fill=osc(c, 1.4))
                    if azar(0, 1) < .3: r(a + 1, y + 5, paso - 5, azar(6, 25), osc((190, 180, 158), azar(.8, 1.05)))
                PR.append(y); y -= 44; f += 1
        elif estilo == 'ladrillo':
            r(0, 0, w, Y0, osc(k, .72)); [r(a + 1, y + 1, 9, 3, osc(k, azar(.86, 1.1))) for y in range(0, Y0, 5) for a in range(-(y // 5 % 2) * 5, w, 10)]; y = Y0 - 48
            while y > -30:
                r(0, y + 40, w, 6, HORM); r(0, y + 45, w, 1, osc(HORM, .6))
                for i in range(n):
                    a = 8 + i * paso; r(a, y + 6, paso - 10, 28, (208, 204, 196)); r(a + 2, y + 8, paso - 14, 24, VI()); r(a + paso / 2 - 6, y + 8, 1, 24, (208, 204, 196)); r(a - 1, y + 34, paso - 8, 2, osc(HORM, 1.1))
                    if azar(0, 1) < .3: r(a + 2, y + 8, paso - 14, azar(8, 24), (168, 154, 128))
                    if azar(0, 1) < .25: r(a + 3, y + 24, 13, 9, (206, 206, 200)); [r(a + 4, y + 26 + j, 9, 1, (140, 142, 142)) for j in (0, 2, 4)] # el aire acondicionado
                PR.append(y); y -= 48
        else:
            [r(0, y, w, 1, osc(k, .86)) for y in range(30, Y0, 8)]; _chorrea(r, w, 10, 60, k); [r(0, 8 + i * 5, w, 2, osc(k, (1.2, .74)[i % 2])) for i in range(4)]; y = Y0 - 52
            while y > 28:
                for i in range(n): a = i * paso + 9; r(a, y + 4, paso - 18, 40, osc(k, .6)); r(a + 1, y + 5, paso - 20, 38, VI()); r(a + 1, y + 17, paso - 20, 1, osc(k, .7)); r(a + 1, y + 30, paso - 20, 1, osc(k, .7)); r(a, y + 44, paso - 18, 3, osc(k, 1.18))
                PR.append(y); y -= 52
    T = tex(w, H, p, .035); lado = una(('medianera', k), lambda: tex(90, 300, lambda r, d: (_piedra(r, 90, 300, osc(k, .9)), _chorrea(r, 90, 0, 120, k), [(r(a, y, 12, 14, osc(k, .5)), r(a + 1, y + 1, 10, 12, (40, 48, 58))) for a in (20, 58) for y in range(26, 220, 48)])))
    m = {'casona': (0, .06, 1, .5), 'sesenta': (0, .16, 1, .3), 'ladrillo': (0, .1, 1, .4), 'deco': (0, .1, 1, .45)}[estilo]; bloque(x, w, H, T, lado, z=z, m=m); ye = lambda y: G - H - 3 + y; Z = z
    luces = [(int(azar(0, n)), q) for q in PR if q >= 0 and azar(0, 1) < .22] if luz else []
    if estilo == 'casona':
        caja(x - 1, ye(17), w + 2, 5, Z - 8, Z, osc(k, 1.16), m=m); caja(x, ye(Y0 - 3), w, 5, Z - 6, Z, osc(k, 1.16), m=m)
        for y in PR:
            if y == PR[0] or w < 150: a, b = (w * .5 - paso - 2, w * .5 + paso + 2) if n % 2 == 0 else (w * .5 - paso * .5 - 2, w * .5 + paso * .5 + 2); [balcon(x + q, ye(y + 51), e - q, osc(k, .94), z=Z, sale=12) for q, e in [(a, b)]]
            else: [balcon(x + (i + .5) * paso - 16, ye(y + 51), 32, osc(k, .94), z=Z, sale=8) for i in range(n)]
    elif estilo == 'sesenta':
        BA = tex(w, 15, lambda r, d: (r(0, 0, w, 15, tinta if nombre else osc(k, 1.05)), r(0, 0, w, 2, osc(HORM, 1.2)), [r(a, 2, 1, 13, osc(HORM, .7)) for a in range(0, w, max(20, round(paso)))]), .03)
        for i, y in enumerate(PR):
            if y < -20: continue
            caja(x, ye(y + 31), w, 15, Z - 13, Z, osc(k, .95), f=BA, m=m)
        [caja(x + a, ye(PR[-1]), 5, Y0 - PR[-1], Z - 13, Z, osc(HORM, 1.05), m=m) for a in (0, w - 5)]
    elif estilo == 'ladrillo': [caja(x, ye(y + 40), w, 6, Z - 5, Z, HORM, m=m) for y in PR if y > -40]
    else:
        [caja(x + i * paso - 4 + (4 if i == 0 else -4 if i == n else 0), ye(-6 if i in (0, n) else 0), 8, Y0 + (6 if i in (0, n) else 0), Z - 7, Z, osc(k, 1.1), m=m) for i in range(n + 1)]; caja(x + w * .3, ye(-14), w * .4, 16, Z - 9, Z, osc(k, 1.12), m=m); caja(x + w * .38, ye(-24), w * .24, 12, Z - 9, Z, osc(k, 1.06), m=m)
    for i, y in luces: # alguna ventana con luz
        a, e, y1, h1 = {'casona': ((i + .5) * paso - 9, 18, y + 2, 46), 'sesenta': (7 + i * paso, paso - 5, y + 5, 25), 'ladrillo': (10 + i * paso, paso - 14, y + 8, 24), 'deco': (i * paso + 10, paso - 20, y + 5, 38)}[estilo]; panel((x + a, ye(y1), Z - .5), (e, 0, 0), (0, h1, 0), (0, 0, -1), una('ventana-luz', lambda: tex(20, 46, lambda r, d: (r(0, 0, 20, 46, (226, 172, 98)), r(0, 0, 5, 46, (196, 134, 74)), r(15, 0, 5, 46, (196, 134, 74)), r(9, 0, 1, 46, (90, 64, 44)), r(0, 14, 20, 1, (90, 64, 44))))), (.5, 0, 1, 0))
    y = ye(Y0)
    if toldo: # la lona, a rayas
        to = tex(w - 8, 30, lambda r, d: [r(a, 0, 11, 30, (toldo, (214, 206, 190))[a // 11 % 2]) for a in range(0, w, 11)]); cara((x + 4, y + 22, Z - 1), (x + w - 4, y + 22, Z - 1), (x + 2, y + 36, Z - 34), (x + w - 2, y + 36, Z - 34), (0, -.92, -.38), to, (0, .05, 1, .2)); panel((x + 2, y + 36, Z - 34), (w - 4, 0, 0), (0, 7, 0), (0, 0, -1), to, (0, 0, 1, 0), (0, 0, w - 8, 7))
    elif estilo in ('sesenta', 'deco'): caja(x + 2, y - 1, w - 4, 4, Z - 26, Z, osc(HORM, .8), m=(0, .15, 1, .2))
    if nombre and w > 150 and estilo != 'casona': # el cartel que sale de la pared
        c = una(('bandera', nombre), lambda: tex(18, 44, lambda r, d: (r(0, 0, 18, 44, osc(tinta, .7)), r(1, 1, 16, 42, tinta), [letrero(r, q, 9 - largo(q) // 2, 4 + i * 10, (240, 232, 212)) for i, q in enumerate(nombre.replace(' ', '')[:4])]))); caja(x + w - 24, y - 48, 18, 44, Z - 20, Z - 17, osc(tinta, .7), f=c, m=(.12, .1, 1, .1)); caja(x + w - 18, y - 40, 3, 2, Z - 17, Z, (70, 72, 76))
def suelo_del_centro(corta, X0, X1, huecos, AS, cuneta, vereda, MOJA, m=(0, .5, 1, .35), mv=(0, .35, 1, .3)):
    """La calzada, la cuneta y la vereda de punta a punta; se cortan donde pasa una calle (huecos: los cordones de cada una)."""
    for i, x in enumerate(range(X0, X1, 480)):
        corta(x); w = min(480, X1 - x)
        for z, T, l, yy in ((-146, AS[i % 2], 150, 0), (4, AS[(i + 1) % 2], 46, 80), (-206, AS[(i + 1) % 2], 60, 0)): panel((x, G, z + l), (w, 0, 0), (0, 0, -l), (0, -1, 0), T, MOJA, (0, yy, w, l))
        cortes = [x] + [min(max(q, x), x + w) for h in huecos for q in h] + [x + w]
        for a, b in zip(cortes[::2], cortes[1::2]):
            if b - a < 1: continue
            cu = cuneta(a) if callable(cuneta) else cuneta
            panel((a, G - 1, 70), (b - a, 0, 0), (0, 0, -20), (0, -1, 0), cu, m, (a - x, 0, b - a, 20)); panel((a, G - 3, 70), (b - a, 0, 0), (0, 3, 0), (0, 0, -1), cu, (0, 0, 1, .3), (a - x, 0, b - a, 2)); panel((a, G - 3, 124), (b - a, 0, 0), (0, 0, -54), (0, -1, 0), vereda, mv, (a - x, 0, b - a, 54))

# ---------- las calles que cruzan ----------
def moto(k):
    """Una moto estacionada, de costado."""
    def p(r, d):
        for a in (8, 34): d.ellipse((a - 8, 11, a + 7, 26), fill=(22, 22, 26)); d.ellipse((a - 4, 15, a + 3, 22), fill=(112, 114, 120))
        d.polygon([(10, 16), (16, 8), (28, 8), (32, 17), (24, 21), (16, 21)], fill=k); r(14, 5, 14, 4, (30, 28, 30)); d.line([(30, 4), (35, 18)], fill=(150, 152, 156), width=2); d.line([(28, 2), (33, 4)], fill=(40, 40, 44), width=2); r(16, 16, 10, 5, (86, 88, 94)); r(32, 6, 4, 4, (226, 214, 170)); r(3, 9, 4, 3, (170, 40, 36)); d.line([(18, 21), (14, 27)], fill=(60, 60, 64))
    return tex(44, 28, p, .03)
# lo que quedó estacionado en las calles que cruzan (modelos de autos.py): se repite, con otro color y en otro orden de cada lado
ESTACIONADOS = [('corola', (150, 154, 158)), ('bora', (62, 80, 112)), ('argo', (138, 52, 46)), ('cronos', (206, 204, 196)), ('chata', (92, 96, 104)), ('doce', (92, 112, 98)), ('furgon', (196, 196, 190)), ('clasico', (172, 164, 148)), ('dos07', (74, 78, 88)), ('fitito', (206, 178, 104)), ('etio', (160, 70, 56))]
def auto_de_atras(x, z, cual, m=(0, .4, 1, .3)):
    """Un auto estacionado a lo largo de la calle que se va: lo que se ve es la cola."""
    n, k = ESTACIONADOS[cual % len(ESTACIONADOS)]; lejos = z > 480; repite(('auto', n, lejos), lambda: auto(0, 0, k, n, giro=math.pi / 2, m=m, lejos=lejos), x, z)
def semaforo(x, z=66, mira=0):
    """El palo a rayas negras y amarillas y el semáforo amarillo, titilando en precaución."""
    [torre(x, z, G - 3 - (i + 1) * 11, G - 3 - i * 11, 1.8, 1.8, ((222, 178, 44), (30, 30, 32))[i % 2], 6, False) for i in range(6)]; torre(x, z, G - 124, G - 69, 1.6, 1.8, (150, 150, 146), 6, False)
    caja(x - 5, G - 128, 10, 27, z - 6, z - 2, (214, 164, 40)); [caja(x - 2.5, G - 125 + i * 8, 5, 5, z - 7.5, z - 6, k, m=(m_, 0, 1, 0)) for i, (k, m_) in enumerate((((90, 26, 24), 0), ((255, 190, 70), 1.2), ((24, 70, 44), 0)))]
def casas(n=4):
    """Los frentes bajos que siguen por una calle que cruza, para mirarlos de costado."""
    def p(k, H):
        def q(r, d):
            _piedra(r, 150, H, k); r(0, 0, 150, 5, osc(k, 1.18)); r(0, 5, 150, 2, osc(k, .56)); _chorrea(r, 150, 7, 40, k); [(r(a - 2, y - 2, 24, 32, osc(k, 1.12)), r(a, y, 20, 28, elige([(30, 38, 48), (30, 38, 48), (204, 158, 92)])), r(a + 10, y, 1, 28, osc(k, .8)), r(a - 4, y + 30, 28, 3, osc(k, .66))) for y in range(18, H - 86, 46) for a in (12, 64, 116)]
            r(0, H - 72, 150, 3, osc(k, .7)); [(r(a, H - 62, 40, 62, osc(k, .5)), r(a + 2, H - 60, 36, 60, c), [r(a + 2, H - 60 + j, 36, 1, osc(c, .7)) for j in range(0, 60, 5)]) for a, c in ((8, (92, 98, 102)), (56, (104, 78, 56)), (104, (74, 90, 104)))]; r(0, H - 4, 150, 4, osc(k, .5))
        return tex(150, H, q, .04)
    return [p(k, H) for k, H in (((206, 200, 188), 128), ((186, 156, 124), 172), ((168, 170, 168), 148), ((196, 178, 146), 112))][:n]
def cruza(corta, AS, x0, a, b, x1, izq=(), der=(), HO_=(150, 146, 136), VE=(124, 118, 112), lleno=1., FIN=2500, casas_=None, copas=((), ()), moja=.5, losa=None, medio='rojo'):
    """Una calle de verdad que cruza España y se va derecho hacia la cordillera. x0, x1: las líneas de los edificios; a, b: los cordones.
    izq, der: desde qué z hay casas de cada lado (antes está el edificio de la esquina). copas: los árboles de cada vereda, [(dibujo, de a cuánto, tamaño, desde)]. medio: el micro (MICROS, en autos.py) que quedó parado en el medio; None: un auto."""
    corta((x0 + x1) / 2); w = b - a; MOJA, AN = (0, moja, 1, .2), 214
    def piso(r, d):
        r(0, 0, AN, 300, AS); [r(azar(0, AN - 6), azar(0, 296), azar(2, 9), azar(3, 22), osc(AS, azar(.86, 1.12))) for _ in range(260)]; [r(AN * .56, y, 3, 34, (188, 184, 168)) for y in range(20, 300, 75)]; r(44, 0, 2, 300, (196, 186, 120)); r(AN - 48, 0, 1, 300, osc(AS, 1.3))
        [d.ellipse((x, y, x + azar(16, 40), y + azar(18, 50)), fill=(36, 42, 52)) for x, y in ((azar(6, AN - 50), azar(4, 240)) for _ in range(6))]; [r(azar(0, AN - 5), azar(0, 298), 4, 3, elige([(150, 118, 62), (122, 86, 48), (92, 104, 58)])) for _ in range(60)]
    P = una('calzada', lambda: tex(AN, 300, piso)); w_ = min(w, AN)
    if losa: tile(losa, x0, x1, 124, FIN, G - 3.4, (0, moja, 1, .3)) # la Peatonal: sin calzada, ni cordón, ni autos
    for z in range(50, FIN, 300) if not losa else (): panel((a, G - .5, z + 300), (w, 0, 0), (0, 0, -300), (0, -1, 0), P, MOJA, (0, 0, w_, 300))
    senda = una('senda', lambda: tex(AN, 44, lambda r, d: [(r(q, 0, 13, 44, (206, 204, 194)), [r(q + azar(0, 11), azar(0, 40), 2, azar(2, 6), osc((206, 204, 194), .76)) for _ in range(5)]) for q in range(5, AN - 12, 25)], .06))
    if not losa: panel((a, G - 1, 122), (w, 0, 0), (0, 0, -44), (0, -1, 0), senda, (.05, .35, 1, .2), (0, 0, w_, 44)); plano((a + 46, G - 1, 142), (w - 46, 0, 0), (0, 0, -8), (0, -1, 0), (206, 204, 194), (.04, .3, 1, .2)) # la senda peatonal y la línea de frenado
    ve = una('baldosas', lambda: tex(60, 240, lambda r, d: [r(q, y, 11, 11, osc(VE, azar(.88, 1.1))) for q in range(0, 60, 12) for y in range(0, 240, 12)])); AM = (212, 172, 54)
    for p, q, c in ((x0, a, a), (b, x1, b)): # las veredas, con el cordón amarillo cerca de la esquina
        if q - p < 4 or losa: continue
        for z in range(124, FIN, 240): t = (q - p); panel((p, G - 3, z + 240), (t, 0, 0), (0, 0, -240), (0, -1, 0), ve, (0, .3, 1, .3), (0, 0, min(60, t), 240))
        for z0, z1, k in ((70, 330, AM), (330, FIN, HO_)): caja(c - (4 if c == a else 0), G - 4, 4, 4, z0, z1, k, m=(0, .3, 1, .2))
    C = casas_ or casas()
    for desde, x, s in ((izq, x0, 1), (der, x1, -1)): # las casas de cada lado, hasta donde se pierde
        if desde is None: continue
        i = 0
        for z in np.arange(desde, FIN, 150): T = C[(i * (3 if s > 0 else 1) + (1 if s > 0 else 2)) % len(C)]; i += 1; costado(T, x, G - T[3], z, z + 150, s, (0, 0, 1, .4))
    for (l, xx) in zip(copas, (a - 14, b + 14)): # las dos hileras de árboles
        for T, paso, e, desde in l: [planta(T[i % len(T)], xx + azar(-3, 3), z, e * azar(.92, 1.08), (0, 0, 1, .15)) for i, z in enumerate(np.arange(desde, FIN - 200, paso))]
    for i, z in enumerate(np.arange(560, 560 + 1100 * lleno, 138)) if not losa else (): auto_de_atras(b - 24, z, i * 3 + 1)
    for i, z in enumerate(np.arange(330, 330 + 1300 * lleno, 168)) if not losa else (): (i % 4 != 2) and auto_de_atras(a + 24, z, i * 4)
    if medio and not losa: micro(a + w * .46, 860, medio, giro=math.pi / 2, m=(0, .4, 1, .3), lejos=True)
    if not losa and not medio: auto_de_atras(a + w * .42, 470, 7) # el que quedó en el medio de la calle, con las puertas cerradas
    fondo = una('fondo', lambda: tex(300, 90, lambda r, d: ([r(x, 90 - h, 26, h, osc(k, azar(.8, 1.1))) for x, h, k in ((i * 24, azar(26, 58), elige([(84, 82, 88), (96, 88, 86), (78, 82, 92)])) for i in range(13))], [d.ellipse((x - q, y - q * .7, x + q, y + q * .7), fill=osc((52, 64, 54), azar(.8, 1.15))) for x, y, q in ((azar(0, 300), azar(46, 84), azar(5, 10)) for _ in range(110))])))
    panel((x0 - 60, G - 170, FIN), (x1 - x0 + 120, 0, 0), (0, 170, 0), (0, 0, -1), fondo, (0, 0, 1, .1))
def lamparon(x, z, brazo):
    """Un farol de la calle que cruza, con el brazo hacia el medio de la calzada."""
    k = (120, 122, 122); torre(x, z, G - 150, G, 1.3, 2.4, k, 6, False); tubo((x, G - 150, z), (x + brazo, G - 158, z), 1.3, k); caja(x + brazo - 6, G - 161, 12, 4, z - 5, z + 5, (92, 94, 96)); plano((x + brazo - 5, G - 156.6, z + 4), (10, 0, 0), (0, 0, -9), (0, 1, 0), (255, 214, 150), (1.6, 0, 0, 0)); plano((x + brazo - 5, G - 158, z - 5.5), (10, 0, 0), (0, 3, 0), (0, 0, -1), (255, 220, 160), (1.6, 0, 0, 0))
    return ((x + brazo, G - 146, z), 80000)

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
    return [((x + 33, G - 44, 98), 6000)] # la luz del palier

# ---------- la sucursal, entre la torre y el banco ----------
def sucursal(x, W=100, nombre='BANSUR'):
    """La sucursal chica pegada a la torre (Cris, 27/12/2026): sigue la marquesina azul, y arriba un piso amarillento. Devuelve su luz."""
    H, K, AZ, LUZ = 146, (198, 170, 116), (36, 56, 122), (206, 214, 206)
    def p(r, d):
        _piedra(r, W, H, K); r(0, 0, W, 4, osc(K, 1.2)); r(0, 4, W, 3, osc(K, .6)); _chorrea(r, W, 8, 40, K)
        for a in (12, 41, 70): r(a - 2, 20, 23, 38, osc(K, 1.14)); r(a, 22, 19, 34, (52, 64, 78)); r(a + 9, 22, 1, 34, (150, 146, 136)); r(a, 22, 19, int(azar(4, 16)), (170, 160, 138)); d.line([(a + 3, 52), (a + 8, 42)], fill=(98, 116, 132))
        r(0, 72, W, 74, (40, 48, 56)); r(4, 90, 58, 52, (112, 122, 122)); r(4, 90, 58, 7, LUZ) # adentro quedó prendida la luz de los cajeros
        for a in (9, 27, 45): r(a, 104, 13, 38, (60, 74, 116)); r(a + 2, 107, 9, 8, (128, 176, 190)); r(a + 3, 118, 7, 3, (30, 34, 44)); r(a + 2, 124, 9, 2, (190, 194, 196))
        r(66, 90, 30, 56, (58, 70, 78)); [r(a, 90, 1, 56, (150, 152, 154)) for a in (4, 24, 44, 62, 66, 81, 95)]; r(78, 116, 2, 12, (196, 198, 200)); d.line([(68, 138), (76, 100)], fill=(108, 124, 134)); r(0, 142, W, 4, osc(HORM, .6))
        [r(a, y, 11, 8, (222, 218, 204)) for a, y in ((30, 128), (83, 104))] # los avisos pegados en el vidrio
    bloque(x, W, H, tex(W, H, p, .035), tex(90, H, lambda r, d: (_piedra(r, 90, H, K), _chorrea(r, 90, 0, 90, K))), m=(0, .16, 1, .4))
    ma = tex(W, 14, lambda r, d: (r(0, 0, W, 14, AZ), r(0, 0, W, 1, osc(AZ, 1.6)), r(0, 13, W, 1, osc(AZ, .6)), letrero(r, nombre, (W - largo(nombre)) // 2, 3, (236, 238, 242)))); caja(x, G - 72, W, 14, 110, 124, AZ, f=ma, m=(.1, .1, 1, .2))
    panel((x + 4, G - 56, 123.5), (58, 0, 0), (0, 7, 0), (0, 0, -1), liso(LUZ), (.5, 0, 1, 0), (0, 0, 16, 7)); return [((x + 34, G - 44, 98), 6000)]

# ---------- 1364: el banco de piedra ----------
def banco_piedra(x, W=550, nombre='BANCO DEL OESTE'):
    """El dibujo que le gustó a Cris: siempre el mismo paño, y largo repitiéndolo (62 cada uno), sin agregarle nada distinto."""
    H, K, GRA, C = 224, (192, 174, 146), (120, 58, 46), 46; F = W - C; ARCOS = range(36, F - 20, 62) # C: la ochava
    def base(r, d, w):
        _piedra(r, w, H, K); r(0, 0, w, 5, osc(K, 1.2)); r(0, 5, w, 3, osc(K, .6)); [r(a, 8, 4, 4, osc(K, .72)) for a in range(1, w, 8)]; r(0, 12, w, 2, osc(K, 1.15)); [(d.arc((a, 15, a + 14, 26), 0, 180, fill=osc(K, .66)), r(a + 6, 18, 3, 4, osc(K, .7)), r(a, 17, 2, 3, osc(K, 1.2))) for a in range(2, w - 8, 16)]; r(0, 30, w, 2, osc(K, .62)); r(0, 32, w, 1, osc(K, 1.2)); _chorrea(r, w, 33, 40, K)
        [r(0, y, w, 1, osc(K, .8)) for y in range(106, 176, 10)]; r(0, 98, w, 3, osc(K, 1.16)); r(0, 101, w, 2, osc(K, .66)); r(0, 176, w, 48, GRA); [r(azar(0, w), azar(178, 222), azar(3, 9), 1, osc(GRA, azar(.8, 1.25))) for _ in range(w)]; r(0, 176, w, 1, osc(GRA, 1.6)); [r(a, 177, 1, 47, osc(GRA, .7)) for a in range(0, w, 32)]; r(0, 219, w, 5, osc(GRA, .6))
    def pano(r, d, c): # un paño: las tres ventanas finas de arriba y el arco de abajo
        [(r(c + a - 4, 46, 9, 46, osc(K, 1.12)), r(c + a - 3, 48, 7, 42, (44, 46, 50)), r(c + a - 3, 48, 7, 8, (150, 134, 108)), r(c + a - 3, 68, 7, 1, osc(K, .8))) for a in (-15, 0, 15)]; r(c - 22, 92, 45, 3, osc(K, 1.18))
        _arco(r, d, c - 15, 112, 30, 64, (70, 84, 84), osc(K, 1.1), 3); d.arc((c - 15, 112, c + 14, 141), 180, 360, fill=osc(K, .55)); r(c - 15, 140, 30, 7, (96, 88, 76)); r(c - 1, 113, 1, 63, (108, 112, 108)); d.line([(c - 11, 172), (c - 3, 150)], fill=(116, 134, 132)); r(c - 3, 105, 6, 8, osc(K, 1.2))
    def frente(r, d): base(r, d, F); [pano(r, d, c) for c in ARCOS]
    bloque(x, F, H, tex(F, H, frente, .035), tex(90, H, lambda r, d: base(r, d, 90)), prof=140)
    lat = tex(124, H, lambda r, d: (base(r, d, 124), pano(r, d, 31), pano(r, d, 93)), .035)
    for i in range(4): panel((x + W, G - H - 3, 124 + C + i * 124), (0, 0, 124), (0, H, 0), (1, 0, 0), lat, M) # el costado que se va por Necochea
    def ocha(r, d):
        base(r, d, 65); r(7, 34, 51, 60, osc(K, 1.06)); d.ellipse((20, 42, 44, 72), fill=osc(K, .72)); d.ellipse((24, 46, 40, 68), fill=osc(K, 1.2)); r(30, 50, 5, 12, osc(K, .7)); [d.line([(32 + s * 14, 48), (32 + s * 22, 66), (32 + s * 12, 80)], fill=osc(K, .66), width=2) for s in (-1, 1)]; d.polygon([(6, 92), (32, 80), (58, 92)], fill=osc(K, 1.15))
        r(13, 108, 39, 116, (24, 24, 26)); r(13, 108, 39, 2, osc(K, 1.2)); r(16, 112, 33, 24, (52, 62, 68)); r(16, 140, 33, 84, (44, 42, 44)); [r(a, 140, 1, 84, (128, 116, 100)) for a in (16, 32, 48)]; r(16, 152, 33, 10, (196, 62, 40)); r(18, 166, 12, 56, (66, 56, 50))
    A, B_ = np.array((x + F, 0, 124.)), np.array((x + W, 0, 124. + C)); To = tex(65, H, ocha, .035); panel((A[0], G - H - 3, A[2]), B_ - A, (0, H, 0), (.707, 0, -.707), To, (0, .1, 1, .5))
    corona = tex(65, 20, lambda r, d: (d.pieslice((0, 0, 64, 40), 180, 360, fill=osc(K, 1.1)), d.pieslice((5, 5, 59, 40), 180, 360, fill=osc(K, .8)), r(27, 8, 11, 11, osc(K, 1.16)))); panel((A[0], G - H - 22, A[2]), B_ - A, (0, 20, 0), (.707, 0, -.707), corona, M); panel((A[0] + 10, G - 88, A[2] - 1.5 + 10), (B_ - A) * .62, (0, 10, 0), (.707, 0, -.707), tex(40, 10, lambda r, d: (r(0, 0, 40, 10, (178, 58, 38)), letrero(r, 'BANCO', 20 - largo('BANCO') // 2, 2, (240, 232, 214))), 0), (.3, 0, 1, 0))
    plano((x + F, G - H - 3, 124 + C), (C, 0, 0), (0, 0, 60), (0, -1, 0), (110, 104, 96), M)
    for c in (5, *(a + 31 for a in ARCOS[:-1]), F - 6): caja(x + c - 5, G - 194, 10, 145, 118, 124, osc(K, 1.05), m=M); caja(x + c - 7, G - 197, 14, 9, 115, 124, osc(K, 1.16), m=M); caja(x + c - 8, G - 53, 16, 5, 115, 124, osc(K, 1.1), m=M) # las pilastras con su capitel
    caja(x - 2, G - H - 3, F + 2, 5, 112, 124, osc(K, 1.12), m=M); caja(x, G - 51, F, 51, 121, 124, GRA, f=tex(F, 51, lambda r, d: (r(0, 0, F, 51, GRA), [r(azar(0, F), azar(2, 46), azar(3, 9), 1, osc(GRA, azar(.8, 1.25))) for _ in range(F)], r(0, 0, F, 2, osc(GRA, 1.5)), [r(a, 2, 1, 49, osc(GRA, .7)) for a in range(0, F, 32)], r(4, 12, 26, 30, (34, 48, 104)), [d.line([(azar(6, 26), azar(15, 38)), (azar(6, 26), azar(15, 38))], fill=(208, 214, 226)) for _ in range(9)])), m=(0, .35, 1, .15))
    panel((x + (ARCOS[0] + ARCOS[-1]) / 2 - largo(nombre) / 2 - 3, G - 117, 117), (largo(nombre) + 6, 0, 0), (0, 11, 0), (0, 0, -1), tex(largo(nombre) + 6, 11, lambda r, d: (r(0, 0, largo(nombre) + 6, 11, (60, 44, 36)), letrero(r, nombre, 3, 2, (226, 208, 168)))), (.12, 0, 1, 0))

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

# ---------- el gremio, al lado del Súper Express ----------
def gremial(x, W=376):
    """El edificio del gremio, copiado de las fotos de Cris (con otro nombre): la planta baja toda de vidrio con marcos de bronce, el cartel blanco corrido de punta a punta,
    y arriba dos pisos de ventanales entre pilares blancos con una franja celeste. Devuelve la luz del hall, que quedó prendida."""
    H, PI_, BR, CE, HO_, LUZ = 262, (226, 228, 226), (92, 78, 62), (112, 172, 214), (146, 142, 136), (214, 206, 172); PAN = W // 4; HALL = PAN * 2
    VI = lambda: elige([(52, 66, 78), (44, 56, 68), (62, 78, 90), (74, 88, 96)])
    def pano(r, d, a, y, w, h, n, corte): # un ventanal: n hojas, con la banderola arriba
        r(a, y, w, h, osc(BR, .7)); q = w / n
        for i in range(n):
            e = a + round(i * q) + 1; g = round(q) - 2; k = VI(); r(e, y + 1, g, corte - 1, osc(k, 1.25)); r(e, y + corte + 1, g, h - corte - 2, k)
            if azar(0, 1) < .45: r(e, y + corte + 1, g, int(azar(6, h - corte - 8)), (158, 152, 136)) # la cortina a medio bajar
            if i % 2 == 0: d.line([(e + 3, y + h - 4), (e + min(g - 3, 14), y + corte + 5)], fill=osc(k, 1.5))
        r(a, y + corte, w, 1, osc(BR, 1.35)); r(a, y, w, 1, osc(BR, 1.35))
    def p(r, d):
        r(0, 0, W, H, HO_); [r(azar(0, W), azar(0, 72), azar(6, 26), 2, osc(HO_, azar(.9, 1.06))) for _ in range(60)]; r(0, 0, W, 4, osc(HO_, 1.25)); r(0, 40, W, 2, osc(HO_, .62)); r(0, 42, W, 1, osc(HO_, 1.2))
        [r(a, 12, 58, 20, osc(BR, .6)) or r(a + 1, 13, 56, 18, VI()) or [r(a + j, 13, 1, 18, osc(BR, 1.1)) for j in (19, 38)] for a in range(18, W - 60, PAN)]; _chorrea(r, W, 43, 24, HO_)
        for i in range(4):
            for y, h, c in ((66, 48, 13), (120, 54, 14)): pano(r, d, i * PAN + 7, y, PAN - 14, h, 4, c)
            r(i * PAN + 7, 115, PAN - 14, 4, osc(PI_, .82))
        for a in range(0, W + 1, PAN): r(a - 7, 58, 14, 118, PI_); r(a - 3, 58, 6, 118, CE); r(a + 6, 58, 1, 118, osc(PI_, .6)); r(a - 7, 58, 1, 118, osc(PI_, 1.1)) # los pilares, blancos y celestes
        r(0, 176, W, 28, osc(HO_, .5)); r(0, 204, W, 58, (40, 42, 44)) # atrás del cartel, y la planta baja
        for i in range(8):
            a, w = i * W // 8, W // 8; luz = HALL - 6 <= a < HALL + PAN - 6
            r(a + 2, 206, w - 4, 11, osc(LUZ, .8) if luz else (66, 78, 86)); r(a + 2, 219, w - 4, 39, osc(LUZ, .72) if luz else (50, 60, 68)); r(a, 204, 2, 58, osc(BR, 1.1)); r(a, 217, w, 2, osc(BR, 1.1))
            if luz: r(a + 6, 240, w - 12, 18, (122, 92, 64)); r(a + 6, 239, w - 12, 2, (166, 132, 94)); r(a + 10, 224, 12, 9, (236, 236, 228)); r(a + 26, 223, 9, 11, CE); r(a + w // 2, 219, 2, 39, osc(BR, 1.1)) # el mostrador y las carteleras
            else: d.line([(a + 8, 254), (a + 24, 222)], fill=(84, 98, 108)); i % 3 == 1 and [r(a + 9 + j * 13, 228 + j % 2 * 3, 10, 13, k) for j, k in enumerate(((222, 220, 208), (196, 214, 226)))]
        r(0, 258, W, 4, osc(HO_, .6))
    bloque(x, W, H, tex(W, H, p, .03), tex(90, H, lambda r, d: (_piedra(r, 90, H, HO_), _chorrea(r, 90, 0, 120, HO_))), m=(0, .2, 1, .4))
    for i in range(5): a = min(max(i * PAN - 6, 0), W - 12); caja(x + a, G - 204, 12, 118, 117, 124, PI_, m=(0, .08, 1, .3)); caja(x + a + 4, G - 204, 4, 118, 116.4, 117, CE, m=(0, .08, 1, .3))
    n = 'SECCIONAL MENDOZA' if W > 300 else 'SECCIONAL'; eg = 2 if W > 300 else 1
    def car(r, d):
        r(0, 0, W, 24, (232, 234, 232)); r(0, 0, W, 1, (250, 250, 250)); r(0, 22, W, 2, osc(CE, .8)); letrero(r, n, 6, 5 if eg == 2 else 8, (74, 78, 86), eg)
        e = W - largo('GREMIAL', 2) - 22; letrero(r, 'GREMIAL', e, 5, (40, 104, 168), 2); q = W - 18; d.ellipse((q, 3, q + 9, 12), fill=(92, 168, 84)); d.ellipse((q + 5, 7, q + 13, 15), fill=(118, 190, 98)); r(q + 6, 13, 2, 7, (92, 120, 70)) # el arbolito del logo
        [r(azar(0, W), azar(2, 20), 1, azar(2, 8), (206, 208, 204)) for _ in range(40)]
    caja(x, G - 86, W, 24, 104, 124, (232, 234, 232), f=tex(W, 24, car, .015), m=(.05, .15, 1, .15))
    panel((x + HALL + 2, G - 57, 123.5), (PAN - 4, 0, 0), (0, 11, 0), (0, 0, -1), liso(LUZ), (.55, 0, 1, 0), (0, 0, 16, 11)); return [((x + HALL + PAN / 2, G - 42, 98), 9000)]

# ---------- el Súper Express ----------
def _hilera(r, d, W, y, a):
    """Una hilera de paños de vidrio del 1234."""
    for i in range(W // 15 + 1):
        k = elige([(54, 62, 64), (62, 72, 74), (48, 54, 58), (74, 82, 80), (60, 60, 56)]); r(i * 15 + 1, y + 1, 13, a - 2, k)
        if azar(0, 1) < .3: r(i * 15 + 1, y + 1, 13, int(azar(3, a - 3)), elige([(150, 140, 120), (128, 60, 48), (112, 118, 112)]))
        else: d.line([(i * 15 + 3, y + a - 3), (i * 15 + 9, y + 2)], fill=osc(k, 1.35))
def super_express(x, W=200, puerta=150, abierto=True, marquesa=None, vidrio=False):
    """El supermercado chico de la cuadra del Gómez, copiado de la foto de Cris (sin la marca): el marquesón gris oscuro con la tira naranja prendida abajo, los
    banderines, la columna de acero y la vidriera entera, con la luz de adentro. puerta: a cuánto del borde está. abierto: False, con las cortinas bajas (Cap. 6); marquesa: si quedó prendida la tira de abajo del marquesón (si no se dice, como abierto).
    vidrio: arriba, el edificio de paños de vidrio del 1234, como está en la cuadra de verdad."""
    marquesa = abierto if marquesa is None else marquesa
    H, GR_, NA, LU = 376 if vidrio else 250, (66, 68, 74), (240, 92, 36), (236, 214, 170); Y = H - 84; px = puerta
    def p(r, d):
        r(0, 0, W, H, osc(GR_, .8)); [r(a, 0, 2, Y, osc(GR_, 1.08)) for a in range(0, W, 5)]; r(0, 0, W, 4, osc(GR_, 1.4))
        if vidrio:
            r(0, 0, W, Y, (120, 114, 106)); y = 6
            for f in range(16):
                a = (20, 13)[f % 2]
                if y + a > Y - 14: break
                _hilera(r, d, W, y, a); y += a
                if f % 2: r(0, y, W, 3, (84, 80, 76)); y += 3
            r(0, y, W, Y - y, (98, 94, 90)); [r(a, y, 1, Y - y, (74, 70, 68)) for a in range(0, W, 4)]
        else:
          for y in range(16, Y - 34, 44): # los departamentos de arriba
              r(0, y + 34, W, 4, osc(GR_, 1.3)); r(0, y + 38, W, 1, osc(GR_, .5))
              for i in range(4):
                  a = 10 + i * 48; r(a - 1, y - 1, 34, 30, osc(GR_, .5)); r(a, y, 32, 28, (38, 46, 58)); r(a + 15, y, 1, 28, (120, 122, 124)); r(a, y, 14, int(azar(4, 26)), (150, 142, 124))
                  if (i + y) % 3 == 0: r(a + 18, y + 20, 13, 8, (196, 196, 190)); [r(a + 19, y + 22 + j, 11, 1, (136, 138, 138)) for j in (0, 2, 4)]
        r(0, Y, W, 84, (40, 38, 40)); r(0, H - 6, W, 6, (120, 116, 108))
    bloque(x, W, H, tex(W, H, p, .035), una('medianera-super', lambda: tex(90, H, lambda r, d: [r(0, 0, 90, H, (118, 74, 60))] + [r(a, y, 9, 3, osc((118, 74, 60), azar(.82, 1.14))) for y in range(0, H, 4) for a in range(-(y // 4 % 2) * 5, 90, 10)])), m=(0, .16, 1, .3))
    # la vidriera: paños altos con su banderola, las góndolas de adelante, los canastos y los afiches
    COL = ((206, 58, 46), (234, 182, 60), (58, 108, 172), (228, 224, 208), (86, 146, 84), (188, 92, 152), (236, 128, 44))
    def vid(r, d):
        w = W - 8; r(0, 0, w, 54, (34, 32, 34))
        if not abierto:
            r(2, 2, w - 4, 52, (118, 122, 126)); [(r(2, 2 + j, w - 4, 1, (84, 88, 94)), r(2, 3 + j, w - 4, 1, (142, 146, 150))) for j in range(0, 52, 4)]; [d.line([(a, 40), (a + 6, 26), (a + 12, 40)], fill=(166, 50, 44), width=2) for a in (26, 40)]; r(px - 24, 30, 26, 16, (222, 216, 200)); [r(px - 21, 33 + j * 3, 20, 1, (90, 80, 76)) for j in range(4)]
            return
        r(2, 2, w - 4, 50, LU); r(2, 2, w - 4, 10, osc(LU, .82)); [r(a, 6, 14, 2, (255, 250, 232)) for a in range(12, w - 14, 34)]; r(2, 44, w - 4, 8, osc(LU, .72))
        for a in range(8, px - 26, 40): # las góndolas que se ven atrás del vidrio
            r(a, 20, 34, 27, (62, 58, 58))
            for j in range(3): r(a, 27 + j * 9, 34, 1, (150, 146, 140)); [r(a + 1 + i * 4, 27 + j * 9 - q, 3, q, elige(COL)) for i in range(8) for q in (int(azar(3, 7)),)]
        for a, k in ((16, (206, 52, 48)), (60, (232, 228, 214)), (84, (232, 228, 214))): r(a, 26, 15, 21, k); r(a + 2, 28, 11, 5, osc(k, 1.2)); r(a + 2, 35, 8, 2, (60, 90, 150)); r(a + 2, 39, 11, 3, elige(COL)) # los afiches
        letrero(r, '3X2', 18, 29, (250, 244, 226))
        for a in (0, 48, 100, w - 3): r(a, 0, 3, 54, (30, 30, 32))
        r(0, 12, px - 22, 2, (30, 30, 32)); [d.line([(a, 50), (a + 20, 14)], fill=osc(LU, 1.12)) for a in (30, 72)]
        [d.line([(112, 34), (112 + math.cos(v) * 12, 34 + math.sin(v) * 12)], fill=(250, 248, 240)) for v in np.arange(0, 6.2, .8)] # el vidrio roto
        r(px - 21, 0, 34, 54, (26, 26, 28)); r(px - 18, 2, 28, 52, osc(LU, .9)); r(px - 18, 40, 28, 14, osc(LU, .7)); r(px - 14, 24, 12, 20, (170, 60, 48)); r(px + 1, 20, 7, 24, (96, 92, 92)); [r(px + 2, 23 + j * 6, 5, 4, elige(COL)) for j in range(4)] # la puerta, abierta
    panel((x + 4, G - 60, 123.5), (W - 8, 0, 0), (0, 54, 0), (0, 0, -1), tex(W - 8, 54, vid, .02), (.62 if abierto else 0, .1, 1, .1))
    caja(x + 2, G - 6, W - 4, 4, 116, 124, (150, 146, 136), m=(0, .3, 1, .2))
    # el marquesón
    def marq(r, d): r(0, 0, W, 26, (58, 60, 68)); r(0, 0, W, 1, (108, 110, 118)); [r(a, 1, 1, 24, (50, 52, 60)) for a in range(39, W, 40)]; s = 'SUPER'; a = 64; letrero(r, s, a, 3, osc(NA, .5), 2); letrero(r, s, a - 1, 2, NA, 2); letrero(r, 'EXPRESS', a + largo(s, 2) + 6, 10, (250, 214, 190)); r(a - 1, 20, largo(s, 2) + 8 + largo('EXPRESS'), 1, NA)
    caja(x, G - 87, W, 26, 92, 124, (58, 60, 68), f=tex(W, 26, marq, .02), m=(.1 if marquesa else 0, .25, 1, .15)); caja(x, G - 61, W, 3, 91.5, 124, (255, 128, 44) if marquesa else (120, 62, 40), m=(1.35 if marquesa else 0, 0, .3, 0))
    CO = ((36, 104, 138), (190, 46, 58), (232, 224, 206), (224, 132, 92))
    ban = una('banderines', lambda: tex(196, 13, lambda r, d: [(r(a, 0, 11, 1, (70, 66, 62)), d.polygon([(a + 1, 1), (a + 9, 1), (a + 5, 12)], fill=CO[(a // 11) % 4])) for a in range(0, 190, 11)], 0)); panel((x + 2, G - 58, 94), (196, 0, 0), (0, 13, 0), (0, 0, -1), ban, (.08, 0, 1, 0))
    torre(x + 118, 100, G - 58, G - 3, 5, 5, (150, 152, 156), 10, False, m=(0, .9, 1, .1)) # la columna de acero
    red = una('redondo', lambda: tex(18, 18, lambda r, d: (d.ellipse((0, 0, 17, 17), fill=(40, 40, 46)), d.ellipse((1, 1, 16, 16), fill=(250, 246, 236)), letrero(r, 'S', 5, 2, NA, 2)), 0)); panel((x + 6, G - 58, 86), (18, 0, 0), (0, 18, 0), (0, 0, -1), red, (.75 if abierto else 0, 0, 1, 0)); caja(x + 14, G - 60, 2, 3, 86, 92, (70, 70, 74))
    return [((x + 60, G - 40, 100), 9000), ((x + px - 4, G - 40, 96), 9000)] if abierto else []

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
