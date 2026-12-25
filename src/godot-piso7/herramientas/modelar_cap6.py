"""Los dos lugares del Cap. 6, "Mateo 27:52": el Centro con lluvia (la vereda del edificio Gómez, el toldo del café, la acequia crecida, la Basílica de San
Francisco de afuera y el paredón del convento) y la basílica por dentro (la nave, la sacristía y el patio de la campana).
   MUESTRAS=48 python herramientas/modelar_cap6.py centro | basilica      después: aligera.py y armar_malla.gd -- NOMBRE
La basílica está hecha con descripciones, no con fotos: dos torres truncadas, cuatro columnas anchas que enmarcan el atrio, techo a dos aguas, tres naves,
columnas corintias con arcos y el mausoleo de Merceditas. La campana en el patio y el cuadro de 1861 son inventados.
Las x son las de scripts/centro.gd y scripts/basilica.gd; todo lo que se juega va en z = 0."""
import sys
from modelar_cap5 import *
from formas import _g # en qué grupo se está

PIEDRA, LADR, MARMOL, ORO, NOGAL = (196, 178, 148), (146, 92, 72), (206, 204, 198), (198, 154, 70), (84, 56, 38)

def ladrillos(w, h, k, manchas=6):
    def p(r, d):
        r(0, 0, w, h, osc(k, .72)); [r(a + 1, y + 1, 11, 4, osc(k, azar(.86, 1.1))) for y in range(0, h, 6) for a in range(-(y // 6 % 2) * 6, w, 12)]
        for _ in range(manchas): x = azar(0, w); [r(x + azar(-1, 1), i * 4, azar(2, 5), 4, osc(k, .7)) for i in range(int(azar(3, max(4, h / 8))))]
    return tex(w, h, p, .04)
def arco(x0, x1, y0, yb, z, T, n=8, m=(0, 0, 1, .4), sentido=-1):
    """La pared que queda arriba de un arco de medio punto que nace en yb, hasta y0. T cubre todo el ancho."""
    c, R_ = (x0 + x1) / 2, (x1 - x0) / 2; e = T[2] / (x1 - x0)
    for i in range(n):
        a, b = math.pi * (1 - i / n), math.pi * (1 - (i + 1) / n); xa, xb, ya, yb_ = c + math.cos(a) * R_, c + math.cos(b) * R_, yb - math.sin(a) * R_, yb - math.sin(b) * R_
        X, Y, W, H = T; q = lambda px, py: [px, py, z, X + min(W, max(0, (px - x0) * e)), Y + min(H - 1, max(0, py - y0)), 0, 0, sentido, *m]
        A, B_, C_, D_ = q(xa, y0), q(xb, y0), q(xa, ya), q(xb, yb_); GRUPOS.setdefault(_g[0], []).append(np.array([A, B_, C_, B_, D_, C_], 'f'))
def intrados(x0, x1, yb, z0, z1, k, n=8):
    c, R_ = (x0 + x1) / 2, (x1 - x0) / 2
    for i in range(n):
        a, b = math.pi * (1 - i / n), math.pi * (1 - (i + 1) / n); me = (a + b) / 2; f = lambda q, z: (c + math.cos(q) * R_, yb - math.sin(q) * R_, z)
        cara(f(a, z0), f(b, z0), f(a, z1), f(b, z1), (-math.cos(me), math.sin(me), 0), liso(k), (0, 0, 1, .2), (0, 0, 16, 14))

ASF, VER, HO = (58, 61, 68), (124, 118, 112), (128, 126, 122)
def suelos():
    """El asfalto con charcos y hojas de plátano (dos), la cuneta y la vereda de baldosas."""
    def asfalto(r, d):
        r(0, 0, 480, 150, ASF); [r(azar(0, 470), azar(0, 148), azar(4, 26), azar(1, 3), osc(ASF, azar(.86, 1.12))) for _ in range(300)]; [r(a, 72, 46, 3, (168, 164, 150)) for a in range(20, 480, 96)]
        for _ in range(9): x, y, a = azar(10, 400), azar(6, 140), azar(20, 60); d.ellipse((x, y, x + a, y + a * .16), fill=(34, 40, 50)); r(x + a * .2, y + a * .05, a * .4, 1, (96, 110, 126)) # charcos
        [r(azar(0, 470), azar(0, 148), 5, 2, elige([(150, 118, 62), (122, 86, 48), (92, 104, 58)])) for _ in range(36)] # hojas de plátano
    AS = [tex(480, 150, asfalto) for _ in range(2)]
    cuneta = tex(480, 20, lambda r, d: (r(0, 0, 480, 20, HO), r(0, 0, 480, 2, osc(HO, 1.15)), r(0, 3, 480, 13, (44, 54, 58)), [r(azar(0, 470), azar(4, 14), azar(5, 30), 1, (110, 128, 134)) for _ in range(60)], [r(azar(0, 470), azar(4, 14), 4, 2, (112, 88, 54)) for _ in range(24)], r(0, 16, 480, 4, osc(HO, 1.1)), [r(a, 0, 40, 20, HO) for a in (90, 330)], [r(a, 0, 1, 20, osc(HO, .7)) for a in (90, 130, 330, 370)]))
    vereda = tex(480, 54, lambda r, d: (r(0, 0, 480, 54, VER), [r(a, b, 11, 11, osc(VER, azar(.9, 1.08))) for a in range(0, 480, 12) for b in range(0, 54, 12)], [r(azar(0, 440), azar(0, 50), azar(14, 40), 2, (70, 78, 88)) for _ in range(18)]))
    return AS, cuneta, vereda
def frentes(corta):
    """Lo que hace falta para una cuadra: una ventana, las manchas de humedad, un local, un bloque con su medianera y la textura de la medianera."""
    R_ = lambda: azar(0, 1)
    def ventana(r, x, y, w, h, k, balcon=False, luz=False):
        r(x - 3, y - 3, w + 6, h + 6, osc(k, 1.14)); r(x, y, w, h, (196, 150, 88) if luz else (28, 34, 46)); b = int(azar(0, h * .9)); r(x, y, w, b, (112, 104, 92)); [r(x, y + j, w, 1, (84, 78, 70)) for j in range(2, b, 3)]; r(x + w // 2, y, 1, h, osc(k, .7)); r(x - 5, y + h + 2, w + 10, 2, osc(k, .66))
        if balcon: r(x - 7, y + h - 16, w + 14, 1, (24, 24, 28)); [r(x - 7 + a, y + h - 16, 1, 18, (24, 24, 28)) for a in range(0, w + 14, 4)]; r(x - 9, y + h + 2, w + 18, 4, osc(k, .9))
    def manchas(r, w, h, k): [[r(x + azar(-1, 1), 8 + i * 5, azar(1, 5), 5, osc(k, .8)) for i in range(int(azar(3, h / 9)))] for x in (azar(0, w) for _ in range(w // 18))]
    def local(w, h, k, s=None, tinta=(60, 60, 70), abierto=False):
        """Un frente del Centro: el local con la persiana baja, la marquesina, dos o tres pisos con balcones y la cornisa."""
        def p(r, d):
            r(0, 0, w, h, k); [r(azar(0, w), azar(0, h), azar(6, 30), azar(2, 7), osc(k, azar(.93, 1.05))) for _ in range(w * h // 500)]; r(0, 0, w, 5, osc(k, 1.2)); r(0, 5, w, 3, osc(k, .55)); [r(a, 8, 4, 4, osc(k, .75)) for a in range(2, w, 9)]; manchas(r, w, h, k); y = h - 78
            n = max(1, w // 60)
            for f in range((y - 26) // 66 + (1 if (y - 26) % 66 > 50 else 0)):
                yy = y - 84 - f * 66
                if yy < 12: break
                r(0, yy + 56, w, 2, osc(k, .74)); [ventana(r, round((i + .5) * w / n - 13), yy, 26, 46, k, balcon=(i + f) % 2 == 0, luz=R_() < .07) for i in range(n)]
            m = max(1, w // 96); r(0, h - 9, w, 9, osc(k, .5)); PE = elige([(96, 102, 108), (72, 86, 100), (100, 84, 70)])
            for i in range(m):
                x = i * w / m + 6; q = w / m - 12; r(x - 2, y - 2, q + 4, 78, osc(k, .55)); r(x, y, q, 76, PE if not abierto else (180, 130, 76)); [(r(x, y + j, q, 1, osc(PE, .66)), r(x, y + j + 1, q, 1, osc(PE, 1.14))) for j in range(3, 76, 5) if not abierto]
                if abierto: r(x, y, q, 14, (120, 84, 52)); [(d.ellipse((x + a, y + 6, x + a + 7, y + 13), fill=(255, 224, 160)), r(x + a - 3, y + 44, 14, 2, (96, 62, 40)), r(x + a + 3, y + 46, 2, 26, (70, 46, 32)), r(x + a - 1, y + 38, 4, 6, (222, 214, 196))) for a in range(12, int(q) - 14, 30)]; [r(x + a, y, 2, 76, NOGAL) for a in (0, q / 2, q - 2)]; r(x, y + 56, q, 20, (92, 62, 42))
                elif R_() < .4: [r(x + azar(6, q - 26), y + azar(20, 62), azar(6, 20), 2, elige([(170, 52, 50), (62, 108, 150), (206, 200, 188)])) for _ in range(6)]
            if s: cartel(r, s, 5, y - 25, w - 10, 20, tinta, (236, 230, 214), 2 if largo(s, 2) < w - 20 else 1)
        return tex(w, h, p, .045)
    azotea = tex(200, 90, lambda r, d: (r(0, 0, 200, 90, (96, 94, 92)), [r(azar(0, 180), azar(0, 86), azar(8, 40), 3, osc((96, 94, 92), azar(.8, 1.15))) for _ in range(40)])); MED = ladrillos(150, 236, (128, 104, 88))
    def bloque(x, w, h, T, m=(0, .06, 1, .5)):
        corta(x); panel((x, G - h - 3, 124), (w, 0, 0), (0, h, 0), (0, 0, -1), T, m, (0, 0, w, h)); panel((x, G - h - 3, 214), (w, 0, 0), (0, 0, -90), (0, -1, 0), azotea, (0, 0, 1, .2), (0, 0, min(200, w), 90))
        for q, s in ((x, -1), (x + w, 1)): panel((q, G - h - 3, 124 + (90 if s < 0 else 0)), (0, 0, -90 if s < 0 else 90), (0, h, 0), (s, 0, 0), MED, (0, 0, 1, .3), (0, 0, 90, min(h, 236)))
    return ventana, manchas, local, bloque, MED

# ---------- el Centro ----------
def centro():
    nuevo(1860); X0, X1 = -300, 4960; corta = lambda x: grupo(f'afuera{int((x - X0) // 480)}')
    AC0, AC1 = 1604, 1676 # la acequia que cruza
    MOJA = (0, .55, 1, .2)
    AS, cuneta, vereda = suelos()
    for i, x in enumerate(range(X0, X1, 480)):
        corta(x); w = min(480, X1 - x)
        for a, b in ([(x, x + w)] if not x < AC1 < x + w + 480 and not x < AC0 < x + w else [(x, min(x + w, AC0)), (max(x, AC1), x + w)]):
            if b <= a: continue
            for z, T, l, yy in ((-146, AS[i % 2], 150, 0), (4, AS[(i + 1) % 2], 46, 80), (-206, AS[(i + 1) % 2], 60, 0)): panel((a, G, z + l), (b - a, 0, 0), (0, 0, -l), (0, -1, 0), T, MOJA, (a - x, yy, b - a, l))
            panel((a, G - 1, 70), (b - a, 0, 0), (0, 0, -20), (0, -1, 0), cuneta, (0, .5, 1, .3), (a - x, 0, b - a, 20)); panel((a, G - 3, 50), (b - a, 0, 0), (0, 3, 0), (0, 0, -1), cuneta, (0, 0, 1, .3), (a - x, 0, b - a, 2)); panel((a, G - 3, 124), (b - a, 0, 0), (0, 0, -54), (0, -1, 0), vereda, (0, .35, 1, .3), (a - x, 0, b - a, 54))
    # la acequia crecida: el agua marrón a ras de la calle (encima, en el juego, va la corriente), los bordes de piedra y el puentecito
    corta(AC0); agua = tex(AC1 - AC0, 200, lambda r, d: (r(0, 0, 72, 200, (64, 58, 46)), [r(azar(0, 66), azar(0, 198), 2, azar(6, 26), osc((86, 80, 64), azar(.7, 1.3))) for _ in range(120)]))
    for z in (400, 124, -76): panel((AC0, G + 4, z), (AC1 - AC0, 0, 0), (0, 0, -200 if z < 400 else -276), (0, -1, 0), agua, (0, .7, 1, .2))
    for x, s in ((AC0, 1), (AC1, -1)): costado(tex(200, 14, lambda r, d: (r(0, 0, 200, 14, (92, 84, 74)), [r(a, 0, 1, 14, (60, 54, 48)) for a in range(0, 200, 16)])), x, G, -206, 124, s); caja(x - (9 if s > 0 else 0), G - 5, 9, 5, 34, 124, (134, 126, 114)); caja(x - (9 if s > 0 else 0), G - 5, 9, 5, -206, -36, (134, 126, 114))
    tab = tex(96, 60, lambda r, d: (r(0, 0, 96, 60, (104, 80, 56)), [(r(a, 0, 11, 60, osc((116, 90, 62), azar(.8, 1.1))), r(a + 11, 0, 1, 60, (50, 38, 28)), r(a + 5, 4, 1, 1, (40, 36, 34)), r(a + 5, 54, 1, 1, (40, 36, 34))) for a in range(0, 96, 12)]))
    panel((AC0 - 12, G - 2, 30), (96, 0, 0), (0, 0, -60), (0, -1, 0), tab, (0, .4, 1, .4)); plano((AC0 - 12, G - 2, -30), (96, 0, 0), (0, 4, 0), (0, 0, -1), (70, 52, 38))
    for a in (AC0 - 10, AC0 + 34, AC1 + 7): caja(a, G - 30, 3, 28, 27, 30, (98, 74, 52))
    caja(AC0 - 12, G - 31, 98, 3, 27, 30, (120, 92, 64)); caja(AC0 - 12, G - 18, 98, 2, 27, 30, (104, 80, 56))
    # los edificios
    ventana, manchas, local, bloque, MED = frentes(corta)
    # el edificio Gómez, de donde salen: el basamento de granito, las pilastras, las ventanas altas y la puerta de servicio con su lamparita
    GO, GR = (182, 172, 152), (84, 80, 82)
    def gomez(r, d):
        r(0, 0, 520, 236, GO); [r(a, 0, 14, 158, osc(GO, 1.1)) for a in range(0, 520, 84)]; [r(a + 14, 0, 2, 158, osc(GO, .7)) for a in range(0, 520, 84)]; manchas(r, 520, 150, GO)
        [ventana(r, a + 30, y, 18, 46, GO) or ventana(r, a + 56, y, 18, 46, GO) for a in range(0, 500, 84) for y in (22, 92)]; r(0, 150, 520, 4, osc(GO, 1.25)); r(0, 154, 520, 3, osc(GO, .6)); r(0, 157, 520, 79, GR); [r(a, b, 51, 19, osc(GR, azar(.9, 1.12))) for a in range(0, 520, 52) for b in range(158, 236, 20)]
        r(296, 163, 96, 73, (30, 30, 34)); [r(302 + i * 22, 168, 18, 68, (60, 66, 74)) for i in range(4)]; [r(302 + i * 22, 168, 18, 2, ORO) for i in range(4)]; r(290, 157, 108, 6, osc(GR, .6)); letrero(r, 'GOMEZ', 330, 166, ORO) # la entrada de siempre, con las hojas trabadas
        r(134, 164, 44, 72, (26, 22, 22)); r(138, 168, 36, 68, (10, 10, 12)); d.polygon([(138, 168), (150, 172), (150, 232), (138, 236)], fill=(92, 96, 98)); r(140, 194, 6, 2, (150, 152, 150)); cartel(r, 'SERVICIO', 128, 150, 56, 11, (46, 52, 58), (210, 206, 190))
        [r(x, 166, 38, 26, (40, 46, 54)) for x in (30, 76, 214, 430, 474)]; [r(x + a, 166, 1, 26, (20, 20, 24)) for x in (30, 76, 214, 430, 474) for a in range(0, 38, 5)]
    bloque(0, 520, 236, tex(520, 236, gomez, .035)); caja(152, G - 92, 9, 5, 118, 124, (255, 214, 140), m=(1.5, 0, 0, 0))
    MU = [(168, 150, 128), (150, 120, 98), (178, 172, 160), (132, 136, 140), (164, 138, 104), (126, 92, 78), (142, 146, 138)]
    for x, w, h, k, s, t, a in ((-300, 300, 200, 3, 'BANCO', (36, 60, 92), 0), (704, 180, 216, 1, 'ZAPATERIA', (92, 40, 38), 0), (884, 212, 170, 0, 'CAFE', (52, 34, 28), 1), (1096, 190, 232, 6, 'JOYERIA', (34, 44, 60), 0), (1286, 200, 176, 4, 'TELAS', (120, 58, 74), 0), (1780, 188, 226, 2, 'FARMACIA', (36, 104, 76), 0), (1968, 210, 158, 5, 'LIBRERIA', (74, 44, 84), 0), (2178, 212, 212, 3, 'SASTRERIA', (50, 50, 60), 0),
            (3820, 190, 168, 0, 'HOTEL', (120, 42, 40), 0), (4010, 210, 224, 5, None, None, 0), (4220, 180, 160, 2, 'MERCERIA', (110, 70, 110), 0), (4580, 200, 214, 1, 'OPTICA', (40, 88, 106), 0), (4780, 180, 172, 4, None, None, 0)): bloque(x, w, h, local(w, h, MU[k], s, t, bool(a)), (0, .06, 1, .5) if not a else (.16, .06, 1, .5))
    # el toldo del café, donde se junta la gente
    corta(890); to = tex(200, 44, lambda r, d: [r(a, 0, 13, 44, ((150, 46, 44), (214, 206, 190))[a // 13 % 2]) for a in range(0, 200, 13)]); cara((888, G - 96, 122), (1088, G - 96, 122), (884, G - 80, 34), (1092, G - 80, 34), (0, -.96, -.2), to, (0, .1, 1, .2)); fl = tex(200, 9, lambda r, d: ([r(a, 0, 13, 9, ((150, 46, 44), (214, 206, 190))[a // 13 % 2]) for a in range(0, 200, 13)], [d.pieslice((a - 1, 2, a + 14, 16), 0, 180, fill=(0, 0, 0, 0)) for a in range(-7, 200, 13)])); panel((884, G - 80, 34), (208, 0, 0), (0, 9, 0), (0, 0, -1), fl, (0, 0, 1, 0))
    for x in (888, 1088): tubo((x, G - 80, 36), (x, G, 36), 1.1, (110, 112, 116))
    for x in (930, 1044): caja(x, G - 25, 26, 2, 82, 104, (150, 146, 138)); torre(x + 13, 93, G - 23, G - 3, 1.4, 5, (70, 70, 74), 6)
    # las bocacalles
    lejos = tex(300, 190, lambda r, d: [(r(a, 190 - h, w, h, k), [r(a + 3 + i * 9, 190 - h + 5 + j * 11, 5, 6, elige([(34, 40, 52), (34, 40, 52), (62, 68, 80)])) for i in range(int((w - 4) // 9)) for j in range(int((h - 6) // 11))]) for a, w, h, k in ((0, 62, 80, (84, 82, 84)), (58, 40, 104, (94, 92, 92)), (96, 70, 62, (78, 74, 72)), (160, 52, 116, (88, 86, 92)), (208, 48, 70, (80, 74, 70)), (252, 48, 92, (96, 90, 84)))], .04)
    for a, b, ac in ((520, 704, 0), (1486, 1780, 1), (2390, 2560, 0), (3240, 3400, 0), (4400, 4580, 0)):
        corta(a); w = b - a
        if ac: panel((a, G - .6, 620), (AC0 - a, 0, 0), (0, 0, -550), (0, -1, 0), AS[0], MOJA, (0, 0, AC0 - a, 150)); panel((AC1, G - .6, 620), (b - AC1, 0, 0), (0, 0, -550), (0, -1, 0), AS[0], MOJA, (0, 0, b - AC1, 150))
        else: panel((a, G - .6, 620), (w, 0, 0), (0, 0, -550), (0, -1, 0), AS[0], MOJA, (0, 0, w, 150)); panel((a, G - 1.2, 122), (w, 0, 0), (0, 0, -26), (0, -1, 0), tex(w, 26, lambda r, d: [r(q, 0, 11, 26, (150, 148, 140)) for q in range(6, w, 24)], .1), (0, .3, 1, .2))
        if a != 2390 and a != 3240: panel((a - 40, G - 150, 900), (260 + w - 160, 0, 0), (0, 150, 0), (0, 0, -1), lejos, (0, 0, 1, .2), (0, 40, 300, 150))
        for s, q in ((1, a), (-1, b)):
            if q in (2560, 3240): continue
            for i in range(3): h = (130, 160, 104)[i]; panel((q, G - h, 214 + i * 130 if s > 0 else 344 + i * 130), (0, 0, 130 * s), (0, h, 0), (s, 0, 0), MED, (0, 0, 1, .3), (0, 0, 130, h))
    fachada(corta)
    # el paredón del convento, con la puertita de la sacristía
    corta(3410); lad = ladrillos(210, 118, LADR, 12)
    for x in (3400, 3610): panel((x, G - 121, 124), (210, 0, 0), (0, 118, 0), (0, 0, -1), lad, (0, .05, 1, .6)); caja(x, G - 126, 210, 6, 118, 130, osc(PIEDRA, .8))
    pu = tex(46, 80, lambda r, d: (r(0, 0, 46, 80, osc(PIEDRA, .8)), r(5, 6, 36, 74, NOGAL), [r(a, 6, 1, 74, osc(NOGAL, .6)) for a in range(5, 41, 7)], r(5, 22, 36, 3, HIERRO), r(5, 60, 36, 3, HIERRO), r(34, 42, 3, 5, (150, 146, 130)))); panel((3497, G - 83, 123), (46, 0, 0), (0, 80, 0), (0, 0, -1), pu, (0, .05, 1, .3))
    caja(3480, G - 100, 8, 9, 116, 123, (255, 206, 128), m=(1.2, 0, 0, 0))
    for x in (3690, 3770): planta(copa(130, 150, (56, 78, 46)), x, 168, 1.2)
    # los plátanos, los faroles, los cables y lo que quedó
    AR = [copa(150, 170, k) for k in ((70, 84, 44), (92, 88, 42), (60, 76, 46))]
    for i, x in enumerate((-190, 604 - 40, 760, 1200, 1330, 1880, 2060, 2300, 3900, 4110, 4300, 4690, 4870)): corta(x); planta(AR[i % 3], x, 60, azar(.96, 1.14), (0, .1, 1, .15))
    P = (-120, 230, 640, 1150, 1420, 1740, 2240, 2520, 3330, 3790, 4060, 4480, 4800)
    for x in P: corta(x); poste(x, 76, 132, x in LUCES_C)
    for a, b in zip(P, P[1:]):
        if a == 2520: continue
        corta(a); cable((a, G - 128, 78), (b, G - 128, 78))
    for x, z, k, g, ru in ((-60, 30, (146, 150, 154), .05, 0), (420, 30, (62, 80, 112), 0, 0), (1390, 28, (138, 52, 46), -.2, 1), (2110, 30, (190, 186, 172), .05, 0), (3960, 28, (74, 96, 78), -.4, 1), (4700, 30, (120, 116, 124), 0, 0)): corta(x); auto(x, z, k, roto=bool(ru), giro=g, m=(0, .4, 1, .3))
    con = tex(74, 44, lambda r, d: (r(0, 0, 74, 44, (52, 96, 66)), r(0, 0, 74, 6, (72, 122, 84)), [r(a, 8, 2, 34, (38, 72, 50)) for a in range(8, 74, 14)], r(26, 18, 22, 10, (206, 206, 190)), r(0, 41, 74, 3, (30, 36, 34)))); bol = tex(30, 18, lambda r, d: (d.ellipse((0, 4, 18, 20), fill=(34, 34, 40)), d.ellipse((12, 2, 29, 20), fill=(44, 44, 52)), d.line([(6, 7), (4, 14)], fill=(84, 84, 96)), d.line([(20, 5), (18, 13)], fill=(96, 96, 108))), 0)
    for x in (1240, 4240): corta(x); caja(x, G - 46, 74, 44, 20, 46, (52, 96, 66), f=con, m=(0, .3, 1, .3)); planta(bol, x + 92, 24, 1.1); planta(bol, x - 14, 32, 1.1)
    F = [((x, G - 120, 50), 24000) for x in LUCES_C] + [((156, G - 88, 104), 5000), ((986, G - 60, 100), 20000), ((3484, G - 96, 104), 5000), ((2900, G - 90, 330), 42000)]
    guarda('centro', [('', (44, 60, 40), F, None, True)], 2048, 2048, lambda k, p: .34 if p[:, 2].min() < 300 else .2, MUESTRAS)
LUCES_C = (230, 1150, 1740, 2520, 3330, 4060)

def fachada(corta):
    """La Basílica de San Francisco, de frente, al fondo de su atrio. Las medidas del dibujo van en píxeles de pantalla (U: lo que mide uno a esa distancia)."""
    CX, ZF, U = 2900, 420, 2.05; REV, MOL, OSC_, VEN = (192, 170, 134), (218, 200, 166), (120, 100, 80), (30, 32, 46); mate = (0, .05, 1, .2); LUZ = (240, 176, 96)
    corta(2700); X = lambda a: CX + a * U; Y = lambda b: G - 14 - b * U
    def pone(a, b, T, z, m=mate): panel((X(a), Y(b + T[3]), z), (T[2] * U, 0, 0), (0, T[3] * U, 0), (0, 0, -1), T, m)
    def arcoven(r, d, x, y, w, h, k=VEN, borde=MOL): d.pieslice((x - 3, y - 3, x + w + 2, y + w + 2), 180, 360, fill=borde); r(x - 3, y + w / 2, w + 6, h - w / 2, borde); d.pieslice((x, y, x + w - 1, y + w - 1), 180, 360, fill=k); r(x, y + w / 2, w, h - w / 2, k)
    def desgaste(r, w, h):
        for _ in range(w // 9): x = azar(0, w); [r(x + azar(-1, 1), 8 + i * 4, azar(1, 3), 4, osc(REV, .82)) for i in range(int(azar(3, h / 12)))]
        for _ in range(3): x, y = azar(0, w - 14), azar(h * .4, h - 24); [r(x + azar(0, 6), y + j * 3, azar(6, 13), 3, osc(LADR, azar(.9, 1.1))) for j in range(4)] # donde se cayó el revoque se ve el ladrillo
    # las dos torres truncadas
    TW, TH = 58, 172
    def torre_(r, d):
        r(0, 0, TW, TH, REV); desgaste(r, TW, TH); r(0, 0, TW, 4, MOL); r(0, 4, TW, 2, OSC_); r(2, 6, TW - 4, 3, MOL); [r(a, 10, 3, 4, osc(REV, .74)) for a in range(3, TW - 4, 7)]
        for a in (0, TW - 9): r(a, 14, 9, TH - 14, osc(MOL, .96)); r(a + 8 if a == 0 else a, 14, 1, TH - 14, OSC_); [r(a, y, 9, 1, osc(MOL, .8)) for y in range(20, TH, 9)]
        for y in (58, 112): r(0, y, TW, 3, MOL); r(0, y + 3, TW, 2, OSC_)
        arcoven(r, d, 15, 22, 11, 32); arcoven(r, d, 32, 22, 11, 32); [r(x, y, 11, 1, (72, 66, 60)) for x in (15, 32) for y in range(30, 54, 4)] # las ventanas gemelas, con celosías
        d.ellipse((19, 70, 39, 90), fill=MOL); d.ellipse((22, 73, 36, 87), fill=VEN); d.line((29, 73, 29, 87), fill=MOL); d.line((22, 80, 36, 80), fill=MOL)
        arcoven(r, d, 20, 122, 18, 36, (74, 48, 34)); r(28, 124, 1, 34, (40, 26, 20)); r(0, TH - 9, TW, 9, osc(REV, .6))
    for s in (-1, 1):
        a = -76 - TW if s < 0 else 76; pone(a, 0, tex(TW, TH, torre_, .03), ZF - 26)
        for e, n in ((a, -1), (a + TW, 1)): plano((X(e), Y(TH), ZF + 110 if n < 0 else ZF - 26), (0, 0, -136 if n < 0 else 136), (0, TH * U, 0), (n, 0, 0), osc(REV, .82), mate)
        plano((X(a), Y(TH), ZF + 110), (TW * U, 0, 0), (0, 0, -136), (0, -1, 0), (120, 100, 88), mate)
    # el cuerpo del medio: el frontis con el rosetón, y abajo el atrio detrás de las cuatro columnas
    CW, CH = 152, 184; AL = 92
    def medio(r, d):
        d.polygon([(0, 34), (76, 2), (152, 34), (152, CH), (0, CH)], fill=REV); desgaste(r, CW, 80); d.line([(0, 34), (76, 2), (151, 34)], fill=MOL, width=4); d.line([(0, 39), (76, 7), (151, 39)], fill=OSC_, width=2)
        for i in range(9): x = 14 + i * 15.5; q = abs(x - 76) * .42; d.pieslice((x - 5, 26 + q * .7, x + 5, 36 + q * .7), 180, 360, fill=OSC_) # los arquitos ciegos bajo la cornisa
        d.ellipse((52, 34, 100, 82), fill=MOL); d.ellipse((56, 38, 96, 78), fill=OSC_); d.ellipse((58, 40, 94, 76), fill=VEN)
        for i in range(12): q = i / 12 * math.tau; d.line([(76, 58), (76 + math.cos(q) * 18, 58 + math.sin(q) * 18)], fill=MOL); d.ellipse((76 + math.cos(q + .26) * 13 - 2, 58 + math.sin(q + .26) * 13 - 2, 76 + math.cos(q + .26) * 13 + 2, 58 + math.sin(q + .26) * 13 + 2), fill=elige([(150, 66, 52), (74, 96, 150), (176, 138, 62)]))
        d.ellipse((71, 53, 81, 63), fill=(168, 122, 60)); [arcoven(r, d, x, 52, 10, 26) for x in (16, 32, 110, 126)]
    pone(-76, 0, tex(CW, CH, medio, .03), ZF); pone(-76, AL - 3, tex(CW, 10, lambda r, d: (r(0, 0, CW, 10, MOL), r(0, 7, CW, 3, OSC_), [r(a, 3, 3, 3, osc(MOL, .8)) for a in range(2, CW, 6)]), .02), ZF - 34)
    plano((X(-76), Y(AL + 7), ZF), (CW * U, 0, 0), (0, 0, -34), (0, -1, 0), osc(MOL, .9), mate)
    # adentro del atrio: la pared oscura y las tres puertas; la del medio, con luz
    def puertas(r, d):
        r(0, 0, 144, AL - 3, osc(REV, .55))
        for x, w, h in ((14, 26, 58), (54, 36, 74), (104, 26, 58)):
            y = AL - 3 - h; arcoven(r, d, x, y, w, h, NOGAL, osc(MOL, .7)); r(x + w / 2, y + 2, 1, h, osc(NOGAL, .5)); [r(x + a, y + b, w / 2 - 6, 11, osc(NOGAL, 1.25)) for a in (3, w / 2 + 3) for b in range(int(w / 2) + 4, h - 8, 16)]
        y = AL - 3 - 74; d.pieslice((58, y + 4, 85, y + 31), 180, 360, fill=LUZ); [d.line([(72, y + 18), (72 + math.cos(q) * 14, y + 18 - math.sin(q) * 14)], fill=NOGAL) for q in (.5, 1.05, 1.57, 2.1, 2.6)]; r(70, y + 20, 4, 54, LUZ); r(66, AL - 6, 12, 3, LUZ)
    pone(-72, 0, tex(144, AL - 3, puertas, .03), ZF - 1.5, (.22, 0, 1, .1))
    for a in (-71, -27, 27, 71): # las cuatro columnas anchas
        x = X(a); torre(x, ZF - 30, Y(AL - 14), Y(5), 10.5, 12, MOL, 10, False, tex(40, 74, lambda r, d: (r(0, 0, 40, 74, MOL), [r(i, 0, 1, 74, osc(MOL, .84)) for i in range(0, 40, 4)], [r(azar(0, 38), azar(30, 70), 2, azar(4, 14), osc(MOL, .8)) for _ in range(6)])), mate)
        caja(x - 15, Y(AL - 3), 30, 11 * U, ZF - 45, ZF - 15, osc(MOL, 1.04), m=mate); caja(x - 13, Y(AL - 10), 26, 3, ZF - 44, ZF - 16, OSC_, m=mate); caja(x - 15, Y(5), 30, 5 * U, ZF - 45, ZF - 15, osc(MOL, .88), m=mate)
    # el techo a dos aguas y la nave que se va para atrás, y una cruz donde estuvo el campanario
    for s in (-1, 1): cara((X(0), Y(CH - 3), ZF + 460), (X(0), Y(CH - 3), ZF), (X(76 * s), Y(CH - 34), ZF + 460), (X(76 * s), Y(CH - 34), ZF), (s * .39, -.92, 0), liso((116, 74, 62)), mate, (0, 0, 16, 16))
    tubo((X(0), Y(CH + 16), ZF + 4), (X(0), Y(CH - 2), ZF + 4), 1.6, (60, 56, 56)); tubo((X(-5), Y(CH + 10), ZF + 4), (X(5), Y(CH + 10), ZF + 4), 1.6, (60, 56, 56))
    # el atrio, sus escalones y la reja baja de la vereda
    la = tex(320, 150, lambda r, d: (r(0, 0, 320, 150, (140, 128, 112)), [r(a, b, 15, 15, osc((140, 128, 112), azar(.86, 1.1))) for a in range(0, 320, 16) for b in range(0, 150, 16)], [r(azar(0, 280), azar(0, 146), azar(14, 50), 2, (78, 84, 92)) for _ in range(16)])); panel((2560, G - 3, 350), (680, 0, 0), (0, 0, -226), (0, -1, 0), la, (0, .45, 1, .2))
    for i in range(4): caja(X(-90) + i * 3, G - 6 - i * 3.2, 180 * U - i * 6, 3.2, 340 + i * 12, ZF - 24, osc((166, 152, 132), 1 - i * .03), m=(0, .2, 1, .2))
    plano((X(-90), G - 15.6, ZF), (180 * U, 0, 0), (0, 0, -50), (0, -1, 0), (150, 138, 120), (0, .1, 1, .2)); plano((2400, G - 2, 900), (1000, 0, 0), (0, 0, -560), (0, -1, 0), (70, 70, 74), mate)
    for x0, x1 in ((2566, 2800), (3000, 3234)):
        caja(x0, G - 15, x1 - x0, 12, 116, 126, osc(PIEDRA, .86)); [caja(x, G - 46, 1.6, 31, 120, 121.6, (34, 36, 42)) for x in np.arange(x0 + 3, x1, 9)]; [caja(x0, G - y, x1 - x0, 1.6, 119, 122, (34, 36, 42)) for y in (40, 22)]
    for x in (2796, 2994): caja(x, G - 56, 13, 53, 114, 128, PIEDRA); caja(x - 2, G - 60, 17, 4, 112, 130, osc(PIEDRA, 1.1))
    c = tex(64, 30, lambda r, d: (r(0, 0, 64, 30, (70, 78, 74)), r(1, 1, 62, 28, (92, 102, 96)), letrero(r, 'BASILICA', 7, 5, (232, 226, 204)), letrero(r, 'S FRANCISCO'[:9], 6, 17, (206, 200, 180)))); panel((2700, G - 40, 115), (58, 0, 0), (0, 25, 0), (0, 0, -1), c, (.1, 0, 1, 0))
    for x in (2620, 3180): planta(copa(120, 190, (46, 66, 42)), x, 260, 1.5) # dos árboles del atrio

# ---------- la basílica por dentro ----------
NAVE, SACR, PATIO = (0, 1700), (1900, 2340), (2500, 3340)
COLS = [130 + i * 200 for i in range(7)]
def basilica():
    nuevo(1893); REV, REV2, OSC_ = (190, 172, 142), (160, 118, 88), (104, 86, 70); X0, X1 = NAVE; ZP, ZC = 230, 92; grupo('piso')
    # ----- el piso de mosaico, con el corredor del medio más gastado
    def mosaico(r, d): [(r(x, y, 20, 20, osc((150, 138, 120) if (x // 20 + y // 20) % 2 else (112, 84, 72), azar(.92, 1.05))), r(x, y, 20, 1, (92, 80, 70)), r(x, y, 1, 20, (92, 80, 70)), d.polygon([(x + 10, y + 5), (x + 15, y + 10), (x + 10, y + 15), (x + 5, y + 10)], fill=osc((176, 160, 134) if (x // 20 + y // 20) % 2 else (134, 104, 84), azar(.94, 1.05)))) for x in range(0, 240, 20) for y in range(0, 200, 20)]; [r(azar(0, 230), azar(0, 196), azar(3, 22), azar(1, 3), osc((112, 100, 84), azar(.8, 1.2))) for _ in range(30)]
    MO = tex(240, 200, mosaico, .04); tile(MO, X0, X1, -146, ZP, m=(0, .3, 1, .25))
    # ----- la pared de la nave de costado, con zócalo, humedad y grafitis
    def muro(r, d):
        r(0, 0, 200, 300, REV); r(0, 238, 200, 62, REV2); r(0, 236, 200, 3, osc(REV, 1.16)); r(0, 239, 200, 2, OSC_); r(0, 292, 200, 8, (70, 62, 58)); [r(a, 246, 1, 44, osc(REV2, .8)) for a in range(20, 200, 40)]
        for _ in range(5): x, y = azar(10, 180), azar(0, 60); [d.ellipse((q - 10, y + azar(0, 50), q + 10, y + azar(50, 70)), fill=osc(REV, azar(.84, .95))) for q in (x + azar(-16, 16) for _ in range(5))]
        for _ in range(7): x = azar(0, 196); [r(x + azar(-1, 1), i * 5, azar(1, 4), 5, osc(REV, .84)) for i in range(int(azar(5, 40)))]
    MU = [tex(200, 300, muro, .03) for _ in range(2)]
    for i, x in enumerate(range(X0, X1, 200)): w = min(200, X1 - x); panel((x, G - 300, ZP), (w, 0, 0), (0, 300, 0), (0, 0, -1), MU[i % 2], (0, .03, 1, .4), (0, 0, w, 300))
    plano((X0, G - 300, ZP), (X1 - X0, 0, 0), (0, 0, -(ZP - ZC)), (0, 1, 0), (120, 108, 92))
    lat = tex(200, 300, lambda r, d: (r(0, 0, 200, 300, osc(REV, .92)), r(0, 238, 200, 62, osc(REV2, .9)), r(0, 236, 200, 3, osc(REV, 1.1)))); costado(lat, X0, G - 300, -146, ZP, 1); costado(lat, X1, G - 300, -146, ZP, -1)
    # ----- la arcada: las columnas corintias y los arcos, una de cada lado; la de este lado no se dibuja
    fus = tex(48, 96, lambda r, d: (r(0, 0, 48, 96, (186, 168, 140)), [(r(a, 0, 1, 96, (150, 132, 108)), r(a + 1, 0, 1, 96, (212, 196, 168))) for a in range(0, 48, 6)], r(0, 0, 48, 3, (206, 190, 160)), [r(azar(0, 44), azar(40, 90), 3, azar(3, 12), (164, 146, 120)) for _ in range(8)]), .03)
    def capitel(r, d): r(0, 0, 40, 26, (196, 178, 146)); r(0, 0, 40, 4, (222, 206, 176)); r(0, 4, 40, 2, OSC_); [(d.pieslice((a - 5, y, a + 5, y + 14), 180, 360, fill=osc((206, 180, 128), f)), d.line([(a, y), (a, y + 10)], fill=OSC_)) for y, f, o in ((7, 1.08, 0), (14, .94, 5)) for a in range(4 + o, 44, 10)]; r(0, 23, 40, 3, (212, 194, 160)); [d.ellipse((a, 4, a + 6, 10), outline=OSC_, fill=(218, 196, 150)) for a in (0, 33)]
    CA = tex(40, 26, capitel, .02); YB = G - 142
    for x in COLS:
        torre(x, ZC, G - 120, G - 14, 9.5, 11, REV, 12, False, fus, (0, .08, 1, .3)); caja(x - 14, G - 14, 28, 14, ZC - 14, ZC + 14, (132, 116, 98)); caja(x - 12.5, G - 17, 25, 3, ZC - 12.5, ZC + 12.5, (186, 168, 140)); caja(x - 14, G - 142, 28, 23, ZC - 14, ZC + 14, REV, f=CA, s=CA, fs=(0, 0, 40, 26), ss=(0, 0, 40, 26))
    enj = tex(200, 150, lambda r, d: (r(0, 0, 200, 150, REV), r(0, 26, 200, 4, (214, 196, 164)), r(0, 30, 200, 2, OSC_), [r(a, 18, 5, 6, osc(REV, .78)) for a in range(3, 200, 12)], [d.arc((-1 - q, 57 - q, 200 + q, 258 + q), 180, 360, fill=((214, 196, 164), (176, 148, 112), (214, 196, 164))[q // 4], width=4) for q in (0, 4, 8)], [d.ellipse((a - 11, 40, a + 11, 62), fill=(150, 108, 74), outline=(214, 196, 164)) for a in (0, 199)]), .03)
    for a, b in zip([COLS[0] - 200] + COLS, COLS): # termina en la última columna: el altar queda despejado
        a0, b0 = max(a, X0), min(b, X1); A, B_ = a + 11, b - 11
        if a < X0: arco(A, B_, G - 292, YB, ZC, enj); continue
        arco(A, B_, G - 292, YB, ZC, enj); intrados(A, B_, YB, ZC, ZC + 14, osc(REV, .9)); plano((a - 11, G - 292, ZC), (22, 0, 0), (0, 150, 0), (0, 0, -1), REV)
    plano((COLS[-1] - 11, G - 292, ZC), (25, 0, 0), (0, 150, 0), (0, 0, -1), REV); plano((COLS[-1] + 14, G - 292, ZC), (0, 0, 14), (0, 150, 0), (1, 0, 0), osc(REV, .85))
    # ----- los vitrales: de día prendidos, de noche apagados; el del medio es el que cede
    TON = [(172, 48, 44), (38, 84, 160), (206, 160, 56), (54, 122, 80), (132, 64, 132), (196, 110, 50)]
    def vitral(noche, tema=0, roto=False):
        def p(r, d):
            f = .3 if noche else 1.25; PL = (24, 22, 26); r(0, 0, 64, 118, (0, 0, 0, 0)); d.pieslice((0, 0, 63, 63), 180, 360, fill=(206, 188, 154)); r(0, 32, 64, 86, (206, 188, 154)); d.pieslice((4, 4, 59, 59), 180, 360, fill=PL); r(4, 32, 56, 82, PL); est = np.random.default_rng(40 + tema)
            if roto:
                for q in ((5, 100, 14, 113), (46, 92, 59, 113), (6, 40, 12, 60), (50, 30, 58, 50)): d.polygon([(q[0], q[1]), (q[2], q[1] + 8), (q[0] + 3, q[3])], fill=osc(TON[tema % 6], f))
                return
            for y in range(6, 113, 9):
                for x in range(5, 59, 9):
                    if y < 32 and (x + 4 - 32) ** 2 + (y + 4 - 32) ** 2 > 25 ** 2: continue
                    r(x, y, 8, 8, osc(TON[int(est.integers(6))], f * est.uniform(.7, 1.1)))
            c = [(230, 222, 200), (120, 86, 60), (222, 190, 150)][tema % 3]; d.ellipse((21, 34, 42, 55), fill=osc((236, 196, 92), f)); d.ellipse((26, 39, 37, 51), fill=osc((222, 180, 144), f)); d.polygon([(32, 50), (46, 104), (18, 104)], fill=osc(c, f)); d.line([(32, 52), (32, 104)], fill=PL); d.line([(20, 72), (44, 72)], fill=PL); d.line([(4, 72), (18, 66)], fill=PL); d.line([(46, 66), (59, 72)], fill=PL)
        return tex(64, 118, p, .02)
    VENT = (230, 430, 630, 830, 1030, 1430)
    for i, x in enumerate(VENT):
        medio = x == 630; n = 'vidrio' if medio else 'ventana'; grupo(n + 'dia'); panel((x - 38, G - 206, ZP - 1), (76, 0, 0), (0, 142, 0), (0, 0, -1), vitral(False, i), (.95, 0, 1, 0)); grupo(n + 'noche'); panel((x - 38, G - 206, ZP - 1), (76, 0, 0), (0, 142, 0), (0, 0, -1), vitral(True, i), (.12, .2, 1, 0))
        if medio: grupo('vidrioroto'); panel((x - 38, G - 206, ZP - 1), (76, 0, 0), (0, 142, 0), (0, 0, -1), vitral(True, i, True), (.05, .1, 1, 0)); ast = tex(90, 12, lambda r, d: [r(azar(0, 86), azar(0, 11), azar(1, 4), 1, osc(elige(TON), azar(.7, 1.3))) for _ in range(70)], 0); panel((x - 60, G - .6, ZP - 4), (120, 0, 0), (0, 0, -40), (0, -1, 0), ast, (.05, .4, 1, 0))
        grupo('piso'); caja(x - 42, G - 65, 84, 5, ZP - 9, ZP, (206, 188, 154))
    # ----- la puerta principal, a la izquierda, y la del costado: cerradas y vencidas
    def hoja(r, d, x, y, w, h): r(x, y, w, h, NOGAL); [(r(x + 4, y + b, w - 8, 22, osc(NOGAL, 1.3)), r(x + 5, y + b + 1, w - 10, 20, osc(NOGAL, .86))) for b in range(6, h - 20, 28)]; r(x, y + h // 2 - 2, w, 3, HIERRO); [r(x + a, y + h // 2 - 1, 1, 1, (170, 166, 156)) for a in range(3, w, 7)]
    def portal(ab):
        def p(r, d):
            r(0, 0, 110, 132, (206, 188, 154)); r(5, 6, 100, 126, OSC_)
            if ab: r(9, 10, 92, 122, (12, 14, 22)); d.polygon([(9, 10), (24, 22), (20, 126), (9, 132)], fill=osc(NOGAL, .8)); d.polygon([(101, 40), (84, 52), (92, 132), (101, 132)], fill=osc(NOGAL, .7)); [r(azar(20, 90), azar(110, 130), azar(6, 22), 2, NOGAL) for _ in range(12)]
            else: hoja(r, d, 9, 10, 45, 122); hoja(r, d, 56, 10, 45, 122); r(54, 10, 2, 122, (30, 20, 16)); r(48, 74, 3, 8, ORO); r(59, 74, 3, 8, ORO)
        return tex(110, 132, p, .03)
    for ab, n in ((0, 'puerta'), (1, 'vencida')):
        T = portal(ab); grupo(n + '0'); panel((1, G - 132, -48), (0, 0, 118), (0, 132, 0), (1, 0, 0), T, (0, .05, 1, .3)); grupo(n + '2'); panel((1175, G - 118, ZP - 1.2), (98, 0, 0), (0, 118, 0), (0, 0, -1), T, (0, .05, 1, .3))
    grupo('piso'); s = 'NECOCHEA'; a = largo(s) + 8; panel((1224 - a / 2, G - 134, ZP - 2), (a, 0, 0), (0, 11, 0), (0, 0, -1), tex(a, 11, lambda r, d: (r(0, 0, a, 11, NOGAL), letrero(r, s, 4, 2, ORO))), (.05, 0, 1, 0))
    # ----- los bancos de la nave, de punta: se ve el costado tallado y el largo que se va para atrás
    cb = tex(28, 38, lambda r, d: (d.polygon([(0, 2), (4, 0), (8, 3), (9, 18), (27, 18), (27, 37), (22, 37), (20, 26), (8, 26), (7, 37), (0, 37)], fill=NOGAL), d.line([(4, 2), (6, 18)], fill=osc(NOGAL, 1.4)), r(9, 18, 18, 2, osc(NOGAL, 1.5)), r(2, 8, 4, 4, osc(NOGAL, .7)), r(1, 22, 5, 9, osc(NOGAL, .8))), .03)
    def banco(x, z0, z1, y=0, k=NOGAL):
        for z, n in ((z0, -1), (z1, 1)): panel((x, G - 38 - y, z), (28, 0, 0), (0, 38, 0), (0, 0, n), cb, (0, .1, 1, .3))
        caja(x + 8, G - 20 - y, 19, 2.6, z0 + 1, z1 - 1, osc(k, 1.2), m=(0, .12, 1, .3)); caja(x + 2, G - 36 - y, 3, 20, z0 + 1, z1 - 1, k); caja(x + 24, G - 7 - y, 6, 2, z0 + 1, z1 - 1, osc(k, .8))
    for x in BANCOS: banco(x, 30, 76)
    # ----- el altar mayor, los escalones, el retablo con la Virgen y el camarín
    alf = tex(150, 60, lambda r, d: (r(0, 0, 150, 60, (126, 34, 36)), r(0, 4, 150, 2, ORO), r(0, 54, 150, 2, ORO), [d.polygon([(a, 30), (a + 8, 22), (a + 16, 30), (a + 8, 38)], outline=ORO) for a in range(6, 150, 24)])); panel((1400, G - .5, 30), (240, 0, 0), (0, 0, -60), (0, -1, 0), alf, (0, 0, 1, .4))
    caja(1420, G - 5, 270, 5, 34, 210, (190, 184, 172), m=(0, .3, 1, .2)); caja(1450, G - 10, 240, 5, 44, 200, (200, 194, 182), m=(0, .3, 1, .2))
    def frontal(r, d): r(0, 0, 90, 34, MARMOL); [d.line([(azar(0, 90), 0), (azar(0, 90), 34)], fill=osc(MARMOL, .86)) for _ in range(9)]; r(0, 0, 90, 9, (238, 234, 222)); [r(a, 9, 1, 3, (238, 234, 222)) for a in range(0, 90, 2)]; r(0, 9, 90, 1, ORO); d.rectangle((8, 14, 81, 31), outline=ORO); r(43, 16, 3, 13, ORO); r(39, 20, 11, 3, ORO)
    FT = tex(90, 34, frontal, .02); caja(1500, G - 44, 90, 34, 56, 92, MARMOL, f=FT, m=(0, .2, 1, .2))
    caja(1534, G - 58, 22, 14, 70, 86, ORO, m=(.12, .5, 1, .2))
    def retablo(r, d):
        r(0, 0, 170, 210, (112, 74, 44)); [(r(a, 30, 12, 160, (170, 124, 58)), [r(a + 2 + j % 2 * 4, y, 5, 3, (214, 172, 88)) for j, y in enumerate(range(34, 186, 7))], r(a - 2, 24, 16, 7, ORO), r(a - 2, 188, 16, 7, ORO)) for a in (6, 44, 114, 152)]; r(0, 10, 170, 12, ORO); r(0, 20, 170, 3, (92, 60, 36)); r(0, 196, 170, 14, (92, 60, 36))
        d.pieslice((60, 40, 110, 90), 180, 360, fill=(52, 70, 110)); r(60, 65, 50, 90, (52, 70, 110)); d.arc((58, 38, 112, 92), 180, 360, fill=ORO, width=3); r(58, 154, 54, 4, ORO)
        d.polygon([(85, 74), (106, 152), (64, 152)], fill=(222, 210, 184)); d.polygon([(85, 80), (96, 152), (74, 152)], fill=(122, 82, 56)); d.ellipse((79, 64, 91, 78), fill=(206, 164, 130)); d.pieslice((74, 56, 96, 74), 180, 360, fill=ORO); [d.line([(85, 62), (85 + math.cos(q) * 22, 62 - math.sin(q) * 18)], fill=ORO) for q in np.arange(.2, 3.1, .3)]; r(92, 100, 6, 9, (232, 224, 200)); r(80, 0, 10, 10, ORO)
        for a in (24, 132): d.pieslice((a, 60, a + 16, 76), 180, 360, fill=(70, 46, 30)); r(a, 68, 16, 48, (70, 46, 30)); d.polygon([(a + 8, 80), (a + 14, 114), (a + 2, 114)], fill=(120, 90, 62)); d.ellipse((a + 5, 72, a + 11, 80), fill=(196, 150, 116))
    RT = tex(170, 210, retablo, .02); panel((1660, G - 220, 40), (0, 0, 170), (0, 210, 0), (-1, 0, 0), RT, (.07, .25, 1, .3)); plano((1660, G - 220, 40), (40, 0, 0), (0, 210, 0), (0, 0, -1), (92, 60, 36)); panel((1500, G - 226, ZP - 2), (170, 0, 0), (0, 210, 0), (0, 0, -1), RT, (.1, .25, 1, .3))
    # la baranda del comulgatorio y la puerta de la sacristía
    for x in (1392, 1398): pass
    panel((1326, G - 92, ZP - 1.4), (52, 0, 0), (0, 92, 0), (0, 0, -1), tex(52, 92, lambda r, d: (r(0, 0, 52, 92, (206, 188, 154)), hoja(r, d, 5, 6, 42, 86), r(38, 48, 3, 6, ORO))), (0, .04, 1, .3))
    # ----- el mausoleo de Merceditas, los confesionarios, el atril con la Biblia, la pila, los santos
    def mau(r, d): r(0, 0, 100, 128, MARMOL); [d.line([(azar(0, 100), 0), (azar(0, 100), 128)], fill=osc(MARMOL, .88)) for _ in range(12)]; d.polygon([(0, 24), (50, 0), (99, 24)], fill=osc(MARMOL, 1.08)); d.line([(0, 24), (50, 0), (99, 24)], fill=osc(MARMOL, .7)); r(0, 24, 100, 3, osc(MARMOL, .7)); [r(a, 27, 9, 84, osc(MARMOL, 1.08)) or r(a + 8, 27, 1, 84, osc(MARMOL, .7)) for a in (4, 87)]; r(22, 36, 56, 40, (62, 66, 66)); r(24, 38, 52, 36, (82, 88, 86)); letrero(r, 'MERCEDES', 28, 43, ORO); letrero(r, 'TOMASA', 33, 53, ORO); r(30, 66, 40, 1, ORO); r(16, 84, 68, 26, (126, 92, 52)); r(16, 84, 68, 3, (176, 134, 76)); [r(a, 90, 8, 14, (104, 74, 42)) for a in range(20, 80, 12)]; r(0, 112, 100, 16, osc(MARMOL, .9)); r(47, 8, 6, 11, (150, 116, 60))
    caja(280, G - 128, 100, 128, 196, ZP - 1, MARMOL, f=tex(100, 128, mau, .02), m=(0, .25, 1, .2)); caja(272, G - 6, 116, 6, 186, ZP - 1, osc(MARMOL, .92))
    conf = tex(84, 112, lambda r, d: (r(0, 0, 84, 112, NOGAL), r(0, 0, 84, 6, osc(NOGAL, 1.4)), d.polygon([(30, 0), (42, -8), (54, 0)], fill=osc(NOGAL, 1.4)), r(28, 14, 28, 92, (96, 28, 34)), [r(a, 14, 1, 92, (66, 18, 24)) for a in range(30, 56, 5)], [(r(a, 16, 18, 90, osc(NOGAL, .7)), [r(a + 3 + i * 3, 40 + j * 3, 1, 1, (190, 150, 90)) for i in range(5) for j in range(6)]) for a in (5, 61)])); [caja(x, G - 112, 84, 112, 190, ZP - 1, NOGAL, f=conf, m=(0, .06, 1, .3)) for x in (888, 1076)]
    caja(568, G - 31, 5, 31, 34, 39, NOGAL); caja(560, G - 3, 21, 3, 28, 46, NOGAL); bib = tex(28, 18, lambda r, d: (r(0, 0, 28, 18, (66, 30, 26)), r(1, 1, 12, 15, (232, 224, 200)), r(15, 1, 12, 15, (232, 224, 200)), [r(x, y, 10, 1, (120, 112, 100)) for x in (2, 16) for y in range(3, 15, 2)], r(16, 9, 10, 1, (176, 40, 36)))); cara((557, G - 44, 44), (585, G - 44, 44), (557, G - 32, 30), (585, G - 32, 30), (0, -.75, -.66), bib, (.06, 0, 1, .1)); plano((557, G - 32, 30), (28, 0, 0), (0, 3, 0), (0, 0, -1), osc(NOGAL, .8))
    torre(118, 40, G - 32, G - 28, 12, 9, MARMOL, 10); torre(118, 40, G - 28, G - 4, 3.6, 5, MARMOL, 8, False); torre(118, 40, G - 4, G, 9, 10, MARMOL, 8)
    # los candelabros de pie y las lámparas que cuelgan
    LAM = (330, 730, 1130)
    for x in LAM: tubo((x, -80, 40), (x, 22, 40), .8, (60, 50, 40)); torre(x, 40, 22, 26, 15, 17, ORO, 10, False, None, (0, .4, 1, .2)); [caja(x + math.cos(q) * 15 - 1, 14, 2, 8, 40 + math.sin(q) * 15 - 1, 40 + math.sin(q) * 15 + 1, (255, 226, 160), m=(1.5, 0, 0, 0)) for q in np.arange(0, 6.2, 1.05)]
    # ----- lo que se apila contra cada entrada: se ve de a uno
    def tirado(x, y, z0, z1, g): # un banco parado o cruzado contra algo
        q = GRUPOS.get(_g[0], []); n = len(q); banco(x, z0, z1); c, s = math.cos(g), math.sin(g)
        for v in GRUPOS[_g[0]][n:]:
            dx, dy = v[:, 0] - (x + 14), v[:, 1] - G; v[:, 0] = x + 14 + dx * c - dy * s; v[:, 1] = G - y + dx * s + dy * c; nx, ny = v[:, 5].copy(), v[:, 6].copy(); v[:, 5] = nx * c - ny * s; v[:, 6] = nx * s + ny * c
    for i, (x, y, z0, z1, g) in enumerate(((22, 0, 6, 64, 0), (18, 38, 4, 60, .12), (44, 6, 10, 62, -.5))): grupo(f'tapa0{i + 1}'); tirado(x, y, z0, z1, g)
    tabl = tex(130, 30, lambda r, d: (d.polygon([(0, 2), (130, 0), (130, 27), (0, 30)], fill=NOGAL), r(0, 2, 130, 2, osc(NOGAL, 1.5)), r(0, 14, 130, 1, osc(NOGAL, .6)), [r(a, 5, 1, 22, osc(NOGAL, .7)) for a in range(12, 130, 24)], [r(a, 8, 2, 2, (180, 176, 164)) for a in (4, 122)]))
    def cruza(x, w, y, z, e): cara((x, G - y - 26 - e, z), (x + w, G - y - 26 + e, z), (x, G - y - e, z), (x + w, G - y + e, z), (0, 0, -1), tabl, (0, .08, 1, .3))
    for i, (y, e) in enumerate(((80, 4), (118, -5), (150, 3))): grupo(f'tapa1{i + 1}'); cruza(568, 124, y, ZP - 12 - i * 3, e)
    for i, (y, e) in enumerate(((2, 0), (38, 4), (72, -5))): grupo(f'tapa2{i + 1}'); cruza(1160, 128, y, ZP - 12 - i * 3, e); (caja(1168, G - 34, 112, 34, 192, 212, NOGAL, f=tabl, fs=(0, 0, 130, 30)) if i == 0 else None)
    # el que Josefa lleva empujando
    grupo('empujado'); banco(0, -14, 26); banco(20, -14, 26)

    # ---------- la sacristía ----------
    grupo('sacristia'); A, B_ = SACR; CAL = (188, 180, 160)
    sm = tex(220, 150, lambda r, d: (r(0, 0, 220, 150, CAL), [r(azar(0, 210), azar(0, 90), azar(8, 40), azar(2, 6), osc(CAL, azar(.92, 1.05))) for _ in range(50)], r(0, 96, 220, 54, osc(NOGAL, 1.2)), [r(a, 98, 1, 52, osc(NOGAL, .7)) for a in range(0, 220, 22)], r(0, 94, 220, 3, osc(NOGAL, 1.6)), r(0, 144, 220, 6, osc(NOGAL, .7)), [[r(x + azar(-1, 1), i * 4, azar(1, 4), 4, osc(CAL, .84)) for i in range(int(azar(4, 18)))] for x in (azar(0, 216) for _ in range(5))]))
    pared(sm, A, B_, 33, 84); tab = tex(220, 200, lambda r, d: [(r(0, y, 220, 15, osc((104, 74, 50), azar(.84, 1.06))), r(0, y + 15, 220, 1, (52, 36, 26)), [r(q + y * 7 % 60, y, 1, 15, (52, 36, 26)) for q in range(0, 220, 74)]) for y in range(0, 200, 16)]); tile(tab, A, B_, -116, 84, m=(0, .15, 1, .3))
    vig = tex(220, 200, lambda r, d: (r(0, 0, 220, 200, osc(CAL, .7)), [r(a, 0, 12, 200, osc(NOGAL, .9)) for a in range(10, 220, 44)])); [cara((x, 38, -116), (x + 220, 38, -116), (x, 38, 84), (x + 220, 38, 84), (0, 1, 0), vig, (0, 0, 1, .2)) for x in (A, A + 220)]
    sl = tex(200, 150, lambda r, d: (r(0, 0, 200, 150, osc(CAL, .9)), r(0, 96, 200, 54, osc(NOGAL, 1.1)))); costado(sl, A, 33, -116, 84, 1); costado(sl, B_, 33, -116, 84, -1)
    for x, k in ((1948, NOGAL), (2024, osc(NOGAL, .8)), (2290, osc(NOGAL, 1.15))): panel((x - 23, G - 96, 83.4), (46, 0, 0), (0, 96, 0), (0, 0, -1), tex(46, 96, lambda r, d: (r(0, 0, 46, 96, osc(k, .5)), r(4, 4, 38, 92, k), [r(q, 4, 1, 92, osc(k, .7)) for q in range(4, 42, 8)], r(4, 20, 38, 3, HIERRO), r(4, 74, 38, 3, HIERRO), r(35, 50, 3, 6, ORO))), (0, .05, 1, .3))
    # el cuadro: la ciudad en ruinas después del terremoto, y arriba de la cordillera una luz verde
    def cuadro(r, d):
        r(0, 0, 100, 66, ORO); r(2, 2, 96, 62, (112, 78, 36)); r(4, 4, 92, 58, (58, 50, 62)); [r(4, 4 + i, 92, 1, (int(48 + i * 2.6), int(44 + i * 1.7), int(62 + i * .4))) for i in range(30)]
        d.polygon([(4, 34), (14, 24), (22, 28), (34, 16), (44, 25), (54, 14), (66, 26), (78, 19), (90, 28), (96, 25), (96, 40), (4, 40)], fill=(62, 66, 92)); [d.line([(x, y), (x + 4, y + 5)], fill=(170, 176, 190)) for x, y in ((33, 17), (53, 15), (77, 20), (13, 25))]
        d.ellipse((46, 5, 62, 17), fill=(52, 104, 70)); d.ellipse((49, 7, 59, 15), fill=(94, 190, 108)); d.ellipse((52, 9, 56, 13), fill=(206, 250, 200)); [r(48 + i, 16 + i % 3, 1, 5, (70, 130, 84)) for i in range(0, 13, 3)]
        r(4, 40, 92, 22, (104, 78, 56)); [r(azar(4, 90), azar(40, 60), azar(3, 10), azar(1, 3), osc((132, 100, 72), azar(.6, 1.2))) for _ in range(60)]
        d.polygon([(16, 56), (16, 34), (22, 38), (24, 32), (30, 42), (30, 56)], fill=(150, 116, 82)); r(20, 44, 5, 12, (52, 40, 40)); d.polygon([(60, 58), (60, 30), (66, 28), (68, 38), (76, 44), (84, 42), (86, 58)], fill=(162, 128, 92)); d.pieslice((66, 44, 76, 56), 180, 360, fill=(52, 40, 40)); r(66, 50, 10, 8, (52, 40, 40)); r(63, 34, 3, 5, (52, 40, 40)); [r(x, 57, 1, 3, (36, 28, 32)) for x in (40, 43, 48, 53, 34)]; r(30, 60, 26, 1, (80, 58, 44))
    panel((2110, G - 124, 82.6), (100, 0, 0), (0, 66, 0), (0, 0, -1), tex(100, 66, cuadro, .015), (.1, .1, 1, .2)); pla = tex(34, 9, lambda r, d: (r(0, 0, 34, 9, ORO), [r(13 + i * 3, 3, 2, 3, (70, 50, 26)) for i in range(4)])); panel((2143, G - 56, 82), (34, 0, 0), (0, 9, 0), (0, 0, -1), pla, (.05, .3, 1, 0))
    com = tex(96, 40, lambda r, d: (r(0, 0, 96, 40, osc(NOGAL, 1.05)), [(r(2 + a * 32, 4 + b * 12, 28, 10, osc(NOGAL, 1.35)), r(14 + a * 32, 8 + b * 12, 5, 2, ORO)) for a in range(3) for b in range(3)])); caja(2112, G - 40, 96, 40, 50, 80, NOGAL, f=com, m=(0, .1, 1, .3)); caja(2126, G - 47, 20, 7, 58, 74, (222, 214, 194)); torre(2190, 66, G - 54, G - 40, 3, 5, ORO, 8)
    rop = tex(50, 100, lambda r, d: (r(0, 0, 50, 100, osc(NOGAL, .9)), r(4, 6, 42, 90, (20, 16, 18)), [(d.polygon([(a, 14), (a + 10, 14), (a + 13, 82), (a - 3, 82)], fill=k), r(a + 4, 16, 2, 64, ORO)) for a, k in ((8, (206, 200, 184)), (20, (118, 34, 40)), (33, (62, 92, 62)))], r(4, 11, 42, 2, HIERRO))); caja(2222, G - 100, 38, 100, 56, 83, NOGAL, f=rop, fs=(0, 0, 50, 100))
    tubo((2080, 38, 20), (2080, 62, 20), .5, (40, 40, 44)); torre(2080, 20, 60, 67, 3, 9, (92, 72, 50), 8, False); torre(2080, 20, 67, 71, 3.4, 2, (255, 228, 160), 6, False, None, (1.8, 0, 0, 0))

    # ---------- el patio ----------
    A, B_ = PATIO; grupo('patio'); PD = (112, 108, 104)
    loz = tex(240, 200, lambda r, d: ([(r(x, y, 29, 24, osc(PD, azar(.84, 1.1)))) for y in range(0, 200, 25) for x in range(-(y // 25 % 2) * 15, 240, 30)], [r(azar(0, 200), azar(0, 196), azar(14, 50), 2, (62, 70, 80)) for _ in range(18)], [r(azar(0, 236), azar(0, 196), 3, 1, (84, 98, 58)) for _ in range(50)])); tile(loz, A, B_, -206, 124, m=(0, .5, 1, .3))
    lp = ladrillos(210, 210, osc(LADR, .9), 14); gal = tex(210, 180, lambda r, d: (r(0, 0, 210, 180, (92, 78, 66)), r(0, 130, 210, 50, (76, 58, 50))))
    for x in range(A, B_, 210): # la galería del claustro
        a, b = x + 14, x + 196; arco(a, b, G - 172, G - 78, 124, tex(182, 100, lambda r, d: (r(0, 0, 182, 100, REV), [d.arc((-1 - q, 3 - q, 182 + q, 186 + q), 180, 360, fill=osc(LADR, 1.05 + q * .02), width=4) for q in (0, 4)], r(0, 0, 182, 5, osc(PIEDRA, 1.1)), r(0, 5, 182, 2, OSC_))))
        for q in (x, x + 196): plano((q, G - 172, 124), (14, 0, 0), (0, 172, 0), (0, 0, -1), REV)
        caja(x - 3, G - 80, 20, 5, 120, 138, osc(PIEDRA, 1.05)); caja(x + 193, G - 80, 20, 5, 120, 138, osc(PIEDRA, 1.05)); intrados(a, b, G - 78, 124, 140, osc(REV, .8)); panel((x, G - 172, 206), (210, 0, 0), (0, 172, 0), (0, 0, -1), gal, (0, 0, 1, .3), (0, 0, 210, 172)); plano((x, G - .3, 206), (210, 0, 0), (0, 0, -82), (0, -1, 0), (96, 72, 62))
        te = tex(210, 40, lambda r, d: [(r(q, 0, 9, 40, osc((148, 84, 60), azar(.8, 1.1))), r(q + 8, 0, 2, 40, (84, 46, 36)), [r(q, y, 9, 1, (96, 54, 42)) for y in range(5, 40, 8)]) for q in range(0, 210, 10)]); cara((x, G - 214, 206), (x + 210, G - 214, 206), (x, G - 170, 112), (x + 210, G - 170, 112), (0, -.9, -.42), te, (0, .2, 1, .3))
    costado(lp, A, G - 210, -206, 124, 1); costado(lp, B_, G - 210, -206, 124, -1)
    panel((2536, G - 90, 205), (52, 0, 0), (0, 90, 0), (0, 0, -1), tex(52, 90, lambda r, d: (r(0, 0, 52, 90, osc(PIEDRA, .8)), r(5, 6, 42, 84, (220, 160, 86)), d.polygon([(5, 6), (18, 12), (18, 84), (5, 90)], fill=NOGAL))), (.3, 0, 1, 0))
    alj = ladrillos(96, 30, LADR, 2); torre(2726, 60, G - 30, G, 24, 25, LADR, 12, False, alj); torre(2726, 60, G - 34, G - 30, 27, 27, PIEDRA, 12); [tubo((x, G - 82, 60), (x, G - 32, 60), 1.3, (44, 46, 52)) for x in (2704, 2748)]; tubo((2704, G - 82, 60), (2748, G - 82, 60), 1.3, (44, 46, 52)); torre(2726, 60, G - 80, G - 74, 4, 4, NOGAL, 6) # el aljibe
    planta(copa(110, 120, (54, 84, 44)), 2866, 84, 1.15); caja(2838, G - 9, 56, 9, 70, 98, LADR)
    # la campana vieja, colgada de un armazón de madera, con su soga
    for x in (3000, 3120): caja(x - 4, G - 128, 8, 128, 30, 38, NOGAL, m=(0, .15, 1, .4)); tubo((x + (-22 if x < 3050 else 22), G, 34), (x, G - 60, 34), 3, osc(NOGAL, .9))
    caja(2988, G - 134, 144, 9, 28, 40, osc(NOGAL, 1.1), m=(0, .15, 1, .4)); caja(2990, G - 4, 140, 4, 20, 48, PIEDRA)
    grupo('campana'); BR = (118, 104, 62); bt = tex(64, 44, lambda r, d: (r(0, 0, 64, 44, BR), [r(a, 0, 2, 44, osc(BR, f)) for a, f in ((4, 1.3), (6, 1.5), (30, .8), (44, .7))], r(0, 7, 64, 1, osc(BR, .6)), r(0, 30, 64, 2, osc(BR, 1.4)), r(0, 33, 64, 1, osc(BR, .6)), [r(azar(0, 62), azar(4, 40), 2, azar(3, 12), (84, 122, 96)) for _ in range(14)]))
    P = [(3, 4), (11, 7), (15, 14), (17, 30), (21, 42), (25, 47)]
    for (r0, y0), (r1, y1) in zip(P, P[1:]):
        n = 14
        for i in range(n):
            f = lambda q, r, y: (math.cos(q / n * math.tau) * r, y, math.sin(q / n * math.tau) * r); a = (i + .5) / n * math.tau; cara(f(i, r0, y0), f(i + 1, r0, y0), f(i, r1, y1), f(i + 1, r1, y1), (math.cos(a) * .95, -.3, math.sin(a) * .95), bt, (0, .4, 1, .2), (i * 64 / n, y0 * .9, 64 / n, max(1, (y1 - y0) * .9)))
    caja(-3, -2, 6, 8, -4, 4, HIERRO); caja(-3, 46, 6, 8, -3, 3, (70, 66, 60)); tubo((0, 6, 0), (0, 50, 0), 1, (70, 66, 60)); caja(17, -1, 26, 3, -2, 2, NOGAL); caja(-17, -4, 36, 4, -3, 3, osc(NOGAL, 1.1))
    grupo('soga'); tubo((0, 0, 0), (0, 74, 0), 1, (196, 176, 130)); caja(-2, 72, 4, 8, -2, 2, (206, 186, 140))
    MOV = {'campana': (3060, G - 124, 34), 'soga': (3100, G - 125, 24), 'empujado': (0, 0, 0)}
    for q in ('campana', 'soga'): GRUPOS[q] = [np.concatenate([t[:, :3] + np.array(MOV[q], 'f'), t[:, 3:]], 1) for t in GRUPOS[q]] # se modelan en el origen; Godot les resta el pivote
    f = lambda x, y, z, e: ((x, y, z), e)
    guarda('basilica', [('sacristia', None, [f(2080, 78, 14, 17000), f(2250, G - 60, 30, 6000)], (1., .7, .4), False), ('patio', (40, 62, -30), [f(2562, G - 40, 170, 20000)], None, True), ('campana', None, [], None, True), ('soga', None, [], None, True),
        ('', None, [f(x, 34, 40, 34000) for x in LAM] + [f(840, G - 30, 40, 9000), f(1545, G - 66, 60, 26000), f(330, G - 40, 180, 9000), f(1224, G - 60, 180, 9000), f(1600, G - 90, 120, 16000)], (1., .7, .42), False)], 2048, 2048, lambda k, p: .3 if np.ptp(p, axis=0).max() > 500 else .4, MUESTRAS, tuple(MOV), MOV)
BANCOS = [180 + i * 62 for i in range(5)] + [672 + i * 62 for i in range(8)]

if __name__ == '__main__': {'centro': centro, 'basilica': basilica}[sys.argv[1]]()
