"""Los tres lugares del Cap. 5: el campamento médico en la cancha del Gambarte (y la carpa de los enfermos por dentro), la calle hasta el
Hospital Central (y la que sigue para el Centro) y el hospital por dentro. Escribe datos/NOMBRE.malla.bin y .grupos.json, arte/atlas-NOMBRE.png,
arte/luz-NOMBRE.png y modelos/NOMBRE.blend.
   MUESTRAS=48 python herramientas/modelar_cap5.py campamento | calle | hospital      después: aligera.py y armar_malla.gd -- NOMBRE
   MUESTRAS=0 deja la luz como está: sirve si solo cambiaron los dibujos, no las formas.
Una persona mide unos 46 y un auto unos 112. Todo lo que se juega va en z = 0; las x son las de scripts/campamento.gd, calle.gd y hospital.gd."""
import os, sys
from formas import *
from camioneta import camioneta
from autos import auto
import espana
MUESTRAS = int(os.environ.get('MUESTRAS', 48))
MADERA, HIERRO, LONA, ROJO, VIDRIO, ORO = (120, 86, 54), (92, 96, 102), (206, 202, 186), (178, 44, 40), (52, 66, 82), (198, 154, 70)

# ---------- lo que se repite ----------
def cruz(r, x, y, n, k=ROJO): r(x + n, y, n, n * 3, k); r(x, y + n, n * 3, n, k)
def cartel(r, s, x, y, w, h, fondo, tinta, e=1, borde=None):
    r(x, y, w, h, borde or osc(fondo, .7)); r(x + 1, y + 1, w - 2, h - 2, fondo); letrero(r, s, round(x + (w - largo(s, e)) / 2), round(y + (h - 7 * e) / 2), tinta, e)
def ventana(r, x, y, w, h, k, balcon=False, luz=False):
    r(x - 3, y - 3, w + 6, h + 6, osc(k, 1.14)); r(x, y, w, h, (196, 150, 88) if luz else (28, 34, 46)); b = int(azar(0, h * .9)); r(x, y, w, b, (112, 104, 92)); [r(x, y + j, w, 1, (84, 78, 70)) for j in range(2, b, 3)]; r(x + w // 2, y, 1, h, osc(k, .7)); r(x - 5, y + h + 2, w + 10, 2, osc(k, .66))
    if balcon: r(x - 7, y + h - 16, w + 14, 1, (24, 24, 28)); [r(x - 7 + a, y + h - 16, 1, 18, (24, 24, 28)) for a in range(0, w + 14, 4)]; r(x - 9, y + h + 2, w + 18, 4, osc(k, .9))
def manchas(r, w, h, k): [[r(x + azar(-1, 1), 8 + i * 5, azar(1, 5), 5, osc(k, .8)) for i in range(int(azar(3, h / 9)))] for x in (azar(0, w) for _ in range(w // 18))]
GO, GR = (182, 172, 152), (84, 80, 82)
def gomez(r, d):
    """El edificio de los Caps. 3 y 4 visto desde la vereda, 520 x 236: el basamento de granito, las pilastras, las ventanas altas, la entrada y la puerta de servicio (a 156 del borde). Está en la calle del Cap. 5 y en el Centro del 6."""
    r(0, 0, 520, 236, GO); [r(a, 0, 14, 158, osc(GO, 1.1)) for a in range(0, 520, 84)]; [r(a + 14, 0, 2, 158, osc(GO, .7)) for a in range(0, 520, 84)]; manchas(r, 520, 150, GO)
    [ventana(r, a + 30, y, 18, 46, GO) or ventana(r, a + 56, y, 18, 46, GO) for a in range(0, 500, 84) for y in (22, 92)]; r(0, 150, 520, 4, osc(GO, 1.25)); r(0, 154, 520, 3, osc(GO, .6)); r(0, 157, 520, 79, GR); [r(a, b, 51, 19, osc(GR, azar(.9, 1.12))) for a in range(0, 520, 52) for b in range(158, 236, 20)]
    r(296, 163, 96, 73, (30, 30, 34)); [(r(302 + i * 22, 167, 18, 11, (52, 60, 72)), r(302 + i * 22, 182, 18, 54, (60, 66, 74)), r(302 + i * 22, 182, 18, 2, ORO), r(304 + i * 22, 187, 14, 32, (44, 52, 62))) for i in range(4)]; r(290, 157, 108, 6, osc(GR, .6)); letrero(r, 'GOMEZ', 330, 169, ORO) # la entrada de siempre, con las hojas trabadas
    r(137, 178, 38, 58, (26, 22, 22)); r(141, 182, 30, 54, (10, 10, 12)); d.polygon([(141, 182), (151, 185), (151, 233), (141, 236)], fill=(92, 96, 98)); r(143, 206, 5, 2, (150, 152, 150)); cartel(r, 'SERVICIO', 128, 163, 56, 11, (46, 52, 58), (210, 206, 190))
    [r(x, 166, 38, 26, (40, 46, 54)) for x in (30, 76, 214, 430, 474)]; [r(x + a, 166, 1, 26, (20, 20, 24)) for x in (30, 76, 214, 430, 474) for a in range(0, 38, 5)]
def copa(w, h, k, tronco=.45, semilla=0):
    """Un árbol de vereda visto de frente: el tronco, las ramas y la copa hecha de matas, con la luz de arriba a la izquierda."""
    def p(r, d):
        t = (74, 62, 52); cx = w / 2; [r(cx - 4 + math.sin(y * .05) * 2, y, 8 if y > h * .7 else 6, 1, osc(t, .8 + .4 * ((y // 5) % 2))) for y in range(int(h * .42), h)]
        for s in (-1, 1): d.line([(cx, h * .62), (cx + s * w * .22, h * .36)], fill=osc(t, .85), width=4); d.line([(cx, h * .54), (cx + s * w * .1, h * .25)], fill=osc(t, .75), width=3)
        for capa, f in ((0, .55), (1, .8), (2, 1.05)):
            for _ in range(int(w * h / 210)):
                a, q = azar(0, math.tau), azar(0, 1) ** .6; x, y = cx + math.cos(a) * q * w * (.45 - capa * .03), h * .3 + math.sin(a) * q * h * (.29 - capa * .03) - capa * 4
                n = azar(5, 11); d.ellipse((x - n, y - n * .6, x + n, y + n * .6), fill=osc(k, f * azar(.86, 1.12)))
        for _ in range(int(w * h / 60)): # se calan los bordes y se marcan hojas
            a, q = azar(0, math.tau), azar(.2, 1.02); x, y = cx + math.cos(a) * q * w * .46, h * .3 + math.sin(a) * q * h * .3; r(x, y, 2, 1, osc(k, azar(.6, 1.5)))
            if q > .86: d.rectangle((x, y, x + 2, y + 1), fill=(0, 0, 0, 0))
    return tex(w, h, p, .03)
def planta(T, x, z, e=1., m=(0, 0, 1, .15)): w, h = T[2] * e, T[3] * e; panel((x - w / 2, G - h, z), (w, 0, 0), (0, h, 0), (-.25, -.4, -.88), T, m)
def poste(x, z, alto, prende, brazo=26):
    """Un farol de la calle. prende: si le queda luz."""
    k = (104, 108, 112); torre(x, z, G - alto, G, 1.1, 2.2, k, 6, False); caja(x - 3, G - 8, 6, 8, z - 3, z + 3, (70, 74, 78)); tubo((x, G - alto, z), (x, G - alto - 5, z - brazo), 1.1, k)
    caja(x - 5, G - alto - 8, 10, 3.4, z - brazo - 9, z - brazo + 4, (84, 88, 92)); plano((x - 4, G - alto - 4.4, z - brazo + 3), (8, 0, 0), (0, 0, -11), (0, 1, 0), (255, 214, 150) if prende else (90, 92, 90), (1.6 if prende else 0, 0, 0 if prende else 1, 0))
def cable(a, b, cae=9, n=7):
    P = [(a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t + cae * 4 * t * (1 - t), a[2] + (b[2] - a[2]) * t) for t in np.linspace(0, 1, n)]
    for p, q in zip(P, P[1:]): cara(p, q, (p[0], p[1] + 1, p[2]), (q[0], q[1] + 1, q[2]), (0, 0, -1), liso((24, 24, 28)), (0, 0, 1, 0), (0, 0, 16, 2))

# ---------- el campamento ----------
def campamento():
    nuevo(505); AZ, AZ2, BL, CEL = (38, 72, 190), (24, 48, 138), (236, 238, 240), (66, 116, 196); X0, X1 = -420, 2560; corta = lambda x: grupo(f'afuera{int((x - X0) // 520)}')
    CESP = (66, 108, 50)
    def pasto(k, linea=None):
        def p(r, d):
            r(0, 0, 260, 120, k); [r(azar(0, 258), azar(0, 120), azar(1, 4), 1, osc(k, azar(.8, 1.26))) for _ in range(2600)]; [r(azar(0, 240), azar(0, 116), azar(8, 26), azar(1, 3), osc((104, 92, 60), azar(.8, 1.1))) for _ in range(16)]
            if linea: r(0, linea, 260, 4, (206, 212, 200)); [r(azar(0, 258), linea + azar(0, 4), 3, 1, k) for _ in range(60)]
        return tex(260, 120, p, .05)
    A, B1, C = pasto(CESP), pasto(osc(CESP, 1.14)), pasto(CESP, 40); D1 = pasto(osc(CESP, 1.14), 40)
    for i, x in enumerate(range(X0, X1, 260)):
        corta(x)
        for j, z in enumerate((-130, -10, 110)): panel((x, G, z + 120), (260, 0, 0), (0, 0, -120), (0, -1, 0), ((A, B1) if j else (C, D1))[i % 2], (0, 0, 1, .3)) # la línea de cal queda del lado de la cámara
    vereda = tex(260, 60, lambda r, d: (r(0, 0, 260, 60, (142, 138, 130)), [r(a, 0, 1, 60, (120, 116, 110)) for a in range(0, 260, 30)], r(0, 0, 260, 2, (170, 166, 158)), r(0, 30, 260, 1, (120, 116, 110))))
    for x in range(X0, X1, 260): corta(x); panel((x, G - .3, 290), (260, 0, 0), (0, 0, -60), (0, -1, 0), vereda, (0, 0, 1, .2))
    # la platea de TOMBA, al fondo: el murito, las filas de butacas (cada una se marca), las escaleras y los palcos
    pub = tex(520, 26, lambda r, d: [(r(i * 130, 0, 128, 26, (AZ, BL)[i % 2]), r(i * 130 + 14, 9, 100, 8, (BL, AZ)[i % 2]), r(i * 130, 24, 128, 2, osc((AZ, BL)[i % 2], .6))) for i in range(4)])
    F, SUBE, ENTRA, BUT = 13, 10, 19, 12; LETRA, ALTO_ = 5 * 3 * BUT, 7
    dib = {}; x = 330
    for c in 'TOMBA':
        for j, f in enumerate(LETRAS[c]):
            for i, b in enumerate(f):
                if b == '1':
                    for a in range(3): dib[(x // BUT + i * 3 + a, 9 - j)] = 1
        x += LETRA + 4 * BUT
    for x in range(X0, X1, 520):
        corta(x); w = 520; panel((x, G - 26, 292), (w, 0, 0), (0, 26, 0), (0, 0, -1), pub, (0, 0, 1, .3))
        def filas(r, d):
            for f in range(F):
                y = (F - 1 - f) * 16
                for i in range(0, 520, BUT):
                    n = (x + i) // BUT
                    if n % 22 in (0, 1): r(i, y, BUT, 16, (170, 170, 168)); r(i, y + 5, BUT, 1, (206, 206, 202)); r(i, y + 13, BUT, 3, (120, 120, 122)); continue
                    k = BL if dib.get((n, f)) else AZ; r(i, y, BUT, 16, (112, 112, 116)); r(i + 1, y + 1, BUT - 2, 8, k); r(i + 1, y + 1, BUT - 2, 2, osc(k, 1.2)); r(i + 1, y + 8, BUT - 2, 3, osc(k, .6)); r(i, y + 14, BUT, 2, (84, 84, 90))
        T = tex(520, F * 16, filas, .05); y = G - 26; z = 292
        for f in range(F):
            s = (F - 1 - f) * 16; panel((x, y - SUBE, z), (w, 0, 0), (0, SUBE, 0), (0, 0, -1), T, (0, 0, 1, .3), (0, s, w, 11)); panel((x, y - SUBE, z + ENTRA), (w, 0, 0), (0, 0, -ENTRA), (0, -1, 0), T, (0, 0, 1, .2), (0, s + 11, w, 5)); y -= SUBE; z += ENTRA
        pal = tex(520, 40, lambda r, d: (r(0, 0, 520, 40, AZ2), r(0, 0, 520, 3, CEL), [(r(a, 8, 44, 22, (60, 82, 104)), r(a, 8, 44, 5, (110, 140, 160)), r(a + 21, 8, 2, 22, AZ2), r(a + azar(2, 30), 16, 9, 14, (36, 46, 62))) for a in range(4, 510, 52)], r(0, 34, 520, 3, BL)))
        panel((x, y - 40, z), (w, 0, 0), (0, 40, 0), (0, 0, -1), pal, (0, 0, 1, .3))
    # el arco, a la izquierda, y las torres de luz con sus focos prendidos
    corta(60); red = tex(66, 66, lambda r, d: [(r(i, 0, 1, 66, (206, 210, 214)), r(0, i, 66, 1, (206, 210, 214))) for i in range(0, 66, 6)], 0)
    for z in (52, 228): caja(-176, G - 66, 4, 66, z, z + 4, BL)
    caja(-176, G - 68, 4, 4, 52, 232, BL); panel((-216, G - 60, 54), (0, 0, 174), (0, 60, 0), (1, 0, 0), red, (0, 0, 1, 0))
    reja = tex(24, 210, lambda r, d: ([d.line((0, i, 23, i + 24), fill=(120, 124, 132), width=2) for i in range(0, 210, 24)], [d.line((23, i, 0, i + 24), fill=(98, 102, 110), width=2) for i in range(0, 210, 24)], r(0, 0, 3, 210, (150, 154, 162)), r(21, 0, 3, 210, (150, 154, 162))), 0)
    foco = tex(76, 36, lambda r, d: (r(0, 0, 76, 36, (48, 52, 62)), [r(3 + a * 15, 3 + b * 11, 11, 8, (255, 248, 220)) for a in range(5) for b in range(3)]), 0)
    for x in (270, 1290, 2170): corta(x); panel((x - 12, G - 204, 274), (24, 0, 0), (0, 204, 0), (0, 0, -1), reja, (0, 0, 1, 0)); panel((x - 38, G - 236, 270), (76, 0, 0), (0, 36, 0), (0, 0, -1), foco, (1.7, 0, 0, 0))
    # las carpas
    def lona(w, h, k, puerta=None, cr=False, cortinas=None):
        def p(r, d):
            r(0, 0, w, h, k); [r(a, 0, 1, h, osc(k, .82)) for a in range(0, w, 46)]; [d.line([(a, 0), (a + azar(-12, 12), h)], fill=osc(k, azar(.86, 1.08)), width=2) for a in range(12, w, 23)]; r(0, 0, w, 3, osc(k, .7)); r(0, h - 7, w, 7, osc(k, .72)); [r(azar(0, w), h - azar(4, 18), azar(3, 20), 2, osc((112, 96, 70), azar(.8, 1.1))) for _ in range(w // 7)]
            if puerta: a, b = puerta; d.polygon([(a, h), (a, 16), (b, 16), (b, h)], fill=(58, 46, 34)); d.polygon([(a, 16), (a + 13, 16), (a + 3, h), (a, h)], fill=osc(k, 1.1)); d.polygon([(b - 13, 16), (b, 16), (b, h), (b - 3, h)], fill=osc(k, .78)); r(a, 14, b - a, 2, osc(k, .6))
            if cr: r(cr - 21, 14, 42, 42, (240, 238, 232)); cruz(r, cr - 16, 19, 11)
        return tex(w, h, p, .05)
    def carpa(x, w, z0, z1, h, cumbre, k, puerta=None, cr=None, tag=None):
        T = lona(w, h, k, puerta, cr); L = lona(int(z1 - z0), h, osc(k, .94)); te = lona(w, int(math.hypot((z1 - z0) / 2, cumbre)), osc(k, 1.06)); zm = (z0 + z1) / 2
        panel((x, G - h, z0), (w, 0, 0), (0, h, 0), (0, 0, -1), T, (0, 0, 1, .4)); cara((x - 5, G - h - cumbre, zm), (x + w + 5, G - h - cumbre, zm), (x - 5, G - h + 4, z0 - 7), (x + w + 5, G - h + 4, z0 - 7), (0, -.75, -.66), te, (0, 0, 1, .4))
        for a, s in ((x, -1), (x + w, 1)): costado(L, a, G - h, z0, z1, s, (0, 0, 1, .4)); cara((a, G - h - cumbre, zm), (a, G - h - cumbre, zm), (a, G - h, z0 if s < 0 else z1), (a, G - h, z1 if s < 0 else z0), (s, 0, 0), L, (0, 0, 1, .3))
        for a in (x - 26, x + w + 26): tubo((a + (22 if a < x else -22), G - h, z0 - 4), (a, G, z0 - 14), .7, (188, 176, 140)); caja(a - 1, G - 5, 3, 5, z0 - 15, z0 - 12, MADERA)
    BLC, VER, CRE = (212, 210, 200), (92, 104, 72), (196, 188, 164)
    corta(1000); carpa(960, 420, 66, 210, 92, 40, BLC, (176, 236), 90); corta(1500); carpa(1560, 190, 78, 190, 74, 30, VER, (70, 112)); corta(1900); carpa(1800, 170, 96, 200, 70, 28, CRE, (60, 104), 132); corta(100); carpa(72, 170, 118, 220, 70, 28, VER, (66, 104)); corta(720); carpa(724, 150, 124, 220, 68, 26, CRE, (52, 90))
    # la que falta: primero el armazón de caños; cuando llevan la lona, queda puesta
    grupo('armazon')
    for x in (400, 480, 560, 640): tubo((x, G - 82, 58), (x, G, 58), 1.2, (168, 172, 176)); tubo((x, G - 82, 170), (x, G, 170), 1.2, (140, 144, 148)); tubo((x, G - 82, 58), (x, G - 116, 114), 1.2, (168, 172, 176)); tubo((x, G - 82, 170), (x, G - 116, 114), 1.2, (140, 144, 148))
    for y, z in ((G - 82, 58), (G - 116, 114), (G - 82, 170)): tubo((400, y, z), (640, y, z), 1.2, (176, 180, 184))
    grupo('lona'); carpa(396, 248, 56, 172, 84, 34, BLC, (94, 144), 196)
    # lo que hay por todos lados: cajones, bidones, el grupo electrógeno, las mesas, las luces en hilera, la ambulancia
    caj = [tex(26, 20, lambda r, d, k=k: (r(0, 0, 26, 20, k), r(0, 0, 26, 1, osc(k, 1.3)), r(0, 9, 26, 1, osc(k, .7)), r(0, 19, 26, 1, osc(k, .6)), cruz(r, 9, 6, 3) if i == 0 else r(8, 5, 10, 6, osc(k, 1.3)))) for i, k in enumerate(((214, 210, 200), (150, 116, 74), (80, 98, 72)))]
    def cajon(x, z, i, y=0): corta(x); caja(x, G - 20 - y, 26, 20, z, z + 20, (150, 130, 100), f=caj[i], s=caj[i], ss=(0, 0, 20, 20))
    for x, z, i, y in ((356, 62, 1, 0), (346, 40, 0, 0), (374, 40, 0, 0), (360, 42, 1, 20), (900, 70, 2, 0), (926, 72, 0, 0), (912, 72, 0, 20), (1420, 60, 0, 0), (1448, 62, 1, 0), (1434, 60, 2, 20), (1776, 60, 2, 0), (2010, 66, 0, 0), (2036, 66, 0, 0), (2022, 68, 1, 20)): cajon(x, z, i, y)
    bid = tex(48, 26, lambda r, d: (r(0, 0, 48, 26, (70, 118, 168)), [r(0, a, 48, 1, (46, 84, 130)) for a in (5, 13, 21)], r(4, 0, 6, 26, (112, 158, 200)), r(18, 8, 14, 6, (220, 224, 224))))
    for x, z in ((296, 70), (314, 78), (668, 70), (686, 64), (1528, 74), (2062, 80)): corta(x); torre(x, z, G - 26, G, 8, 8, (70, 118, 168), 8, True, bid)
    corta(840); gen = tex(54, 30, lambda r, d: (r(0, 0, 54, 30, (176, 132, 38)), r(0, 0, 54, 4, (206, 160, 54)), [r(6 + i * 4, 9, 2, 14, (60, 50, 30)) for i in range(6)], r(34, 8, 14, 9, (46, 48, 52)), r(36, 10, 4, 3, (120, 220, 130)), r(0, 27, 54, 3, (52, 46, 40)))); caja(830, G - 32, 54, 30, 96, 122, (176, 132, 38), f=gen)
    for x, w in ((1240, 0), (1990, 0)):
        corta(x)
    mesa = lambda x, z, w: (corta(x), caja(x, G - 27, w, 2.5, z, z + 26, (168, 160, 144)), [caja(a, G - 25, 2, 25, b, b + 2, HIERRO) for a in (x + 2, x + w - 4) for b in (z + 1, z + 23)])
    mesa(1400, 100, 80); mesa(1240, 40, 64)
    for a, k in ((1246, (216, 214, 206)), (1262, (80, 130, 176)), (1278, (196, 70, 60)), (1290, (216, 214, 206))): caja(a, G - 36, 10, 9, 48, 56, k)
    for x in (30, 250, 690, 890, 1396, 1540, 1780, 1990, 2200): corta(x); tubo((x, G - 104, 44), (x, G, 44), 1.3, MADERA)
    P = (30, 250, 690, 890, 1396, 1540, 1780, 1990, 2200)
    for a, b in zip(P, P[1:]): corta(a); cable((a, G - 103, 44), (b, G - 103, 44), 14)
    for a, b in zip(P, P[1:]):
        for t in np.linspace(0, 1, max(3, int((b - a) / 48)))[1:-1]: x = a + (b - a) * t; y = G - 102 + 14 * 4 * t * (1 - t); corta(x); caja(x - 1.6, y, 3.2, 4, 42.6, 45.6, (255, 226, 160), m=(1.7, 0, 0, 0))
    corta(1660); amb = (226, 228, 226)
    def ambul(r, d):
        d.polygon([(0, 70), (0, 6), (4, 2), (104, 2), (124, 8), (134, 34), (150, 40), (152, 70)], fill=amb); d.polygon([(108, 10), (122, 12), (130, 33), (108, 33)], fill=VIDRIO); r(0, 40, 152, 6, ROJO); r(0, 68, 152, 4, (90, 92, 96)); r(70, 12, 1, 56, osc(amb, .7)); r(104, 8, 1, 60, osc(amb, .7)); r(20, 10, 40, 14, VIDRIO); cruz(r, 80, 14, 5); letrero(r, 'AMBULANCIA', 8, 52, ROJO); r(148, 46, 4, 6, (240, 230, 180)); r(0, 48, 2, 8, ROJO); [d.pieslice((a - 13, 58, a + 13, 84), 180, 360, fill=(20, 20, 24)) for a in (28, 120)]; r(20, 0, 12, 3, (60, 90, 200))
    T = tex(152, 72, ambul); panel((2230, G - 80, 70), (152, 0, 0), (0, 72, 0), (0, 0, -1), T, (0, .2, 1, .3)); costado(tex(56, 72, lambda r, d: (r(0, 0, 56, 72, amb), r(27, 4, 1, 64, osc(amb, .7)), r(0, 40, 56, 6, ROJO), r(6, 10, 18, 16, VIDRIO), r(32, 10, 18, 16, VIDRIO))), 2230, G - 80, 70, 126, -1); plano((2230, G - 80, 126), (124, 0, 0), (0, 0, -56), (0, -1, 0), osc(amb, 1.05))
    ru = tex(24, 24, lambda r, d: (d.ellipse((0, 0, 23, 23), fill=(28, 28, 32)), d.ellipse((7, 7, 16, 16), fill=(150, 152, 156))), 0)
    for a in (2258, 2350): panel((a - 12, G - 24, 69), (24, 0, 0), (0, 24, 0), (0, 0, -1), ru, (0, 0, 1, .2))
    AUTO = camioneta(2150, 40, 'auto')

    # ---------- la carpa por dentro ----------
    grupo('carpa'); X, W = 2700, 780; k = (196, 188, 164)
    fondo = tex(260, 150, lambda r, d: (r(0, 0, 260, 150, k), [r(a, 0, 2, 150, osc(k, .78)) for a in (0, 130)], [d.line([(a, 0), (a + azar(-16, 16), 150)], fill=osc(k, azar(.82, 1.08)), width=3) for a in range(10, 260, 22)], [r(azar(0, 250), 150 - azar(2, 26), azar(6, 30), 2, osc((120, 104, 78), azar(.8, 1.1))) for _ in range(50)], r(0, 142, 260, 8, osc(k, .62)), [(r(a, 52, 34, 30, osc(k, .7)), r(a + 2, 54, 30, 26, (104, 116, 128))) for a in (48, 178)]))
    pared(fondo, X, X + W, G - 150, 84); piso = tex(260, 200, lambda r, d: (r(0, 0, 260, 200, (108, 106, 74)), [r(azar(0, 256), azar(0, 200), azar(2, 7), 1, osc((96, 108, 62), azar(.7, 1.25))) for _ in range(2600)], [(r(0, y, 260, 21, osc((142, 116, 82), azar(.86, 1.04))), r(0, y + 20, 260, 2, (74, 58, 42)), [r(a + y, y, 1, 21, (84, 66, 48)) for a in range(0, 200, 74)]) for y in range(84, 176, 23)])); tile(piso, X, X + W, -116, 84)
    techo = tex(260, 110, lambda r, d: (r(0, 0, 260, 110, osc(k, .92)), [r(a, 0, 3, 110, osc(k, .7)) for a in (0, 130)], [d.line([(a, 0), (a + azar(-9, 9), 110)], fill=osc(k, azar(.8, 1.04)), width=2) for a in range(9, 260, 17)]))
    for x in range(X, X + W, 260): w = min(260, X + W - x); cara((x, 14, -20), (x + w, 14, -20), (x, 44, 84), (x + w, 44, 84), (0, 1, -.3), techo, (0, 0, 1, .4), (0, 0, w, 110)); cara((x, 14, -20), (x + w, 14, -20), (x, 40, -116), (x + w, 40, -116), (0, 1, .3), techo, (0, 0, 1, .4), (0, 0, w, 110))
    lat = tex(200, 170, lambda r, d: (r(0, 0, 200, 170, osc(k, .9)), [d.line([(a, 0), (a + azar(-9, 9), 170)], fill=osc(k, azar(.72, .98)), width=3) for a in range(9, 200, 19)], r(0, 160, 200, 10, osc(k, .55)))); costado(lat, X, G - 170, -116, 84, 1); costado(lat, X + W, G - 170, -116, 84, -1)
    for x in range(X + 130, X + W, 130): tubo((x, 38, 76), (x, G, 76), 1.6, (150, 154, 158)); tubo((x, 14, -20), (x, 40, 78), 1.4, (150, 154, 158))
    # la salida, el bebedero con su cartel, la mesa de los frascos, los sueros y el biombo
    panel((X + 22, G - 96, 83.4), (52, 0, 0), (0, 96, 0), (0, 0, -1), tex(52, 96, lambda r, d: (r(0, 0, 52, 96, (30, 38, 46)), [r(azar(4, 46), azar(6, 50), 1, 1, (160, 170, 190)) for _ in range(9)], d.polygon([(0, 0), (16, 0), (4, 96), (0, 96)], fill=osc(k, 1.08)), d.polygon([(36, 0), (52, 0), (52, 96), (48, 96)], fill=osc(k, .8)))), (0, 0, 1, .2))
    beb = tex(30, 46, lambda r, d: (r(0, 0, 30, 46, (150, 158, 162)), r(0, 0, 30, 3, (206, 212, 214)), r(3, 6, 24, 9, (96, 104, 110)), r(12, 4, 6, 2, (220, 224, 226)), r(24, 0, 6, 46, (112, 120, 126)), r(0, 43, 30, 3, (74, 80, 86)))); caja(2874, G - 46, 30, 46, 58, 82, (150, 158, 162), f=beb)
    def nota(r, d): r(0, 0, 40, 27, (232, 224, 196)); letrero(r, 'NO', 14, 3, (168, 34, 30)); letrero(r, 'TOMAR', 5, 15, (168, 34, 30)); r(17, 0, 6, 2, (180, 170, 120)); r(0, 26, 40, 1, (150, 142, 116))
    panel((2869, G - 82, 82.6), (40, 0, 0), (0, 27, 0), (0, 0, -1), tex(40, 27, nota, .02), (.12, 0, 1, 0))
    caja(2990, G - 30, 84, 3, 48, 78, (168, 160, 144)); [caja(a, G - 27, 2.5, 27, b, b + 2.5, HIERRO) for a in (2992, 3069) for b in (49, 74)]
    for i, (s, q) in enumerate((('CANILLA', (150, 196, 200)), ('ACEQUIA', (150, 188, 172)), ('SACHET', (158, 202, 208)))):
        x = 2996 + i * 27; torre(x + 7, 58, G - 47, G - 30, 5, 5, q, 8, False, None, (.1, .5, 1, .1)); torre(x + 7, 58, G - 50, G - 47, 5.4, 5.4, (196, 198, 200), 8)
    for i, s in enumerate(('CANILLA', 'ACEQUIA', 'SACHET')): w = largo(s) + 3; panel((2991 + i * 27, G - 29.6 + 1, 47.7), (min(w, 26) , 0, 0), (0, 6, 0), (0, 0, -1), tex(w, 9, lambda r, d: (r(0, 0, w, 9, (236, 232, 216)), letrero(r, s, 1, 1, (40, 44, 60))), .02), (.1, 0, 1, 0))
    for x in (2952, 3128, 3224): tubo((x, G - 68, 60), (x, G, 60), .9, (176, 182, 186)); caja(x - 4, G - 66, 8, 12, 59, 61, (206, 220, 214), m=(.1, 0, 1, .2)); tubo((x + 2, G - 54, 60), (x + 9, G - 26, 48), .4, (190, 200, 200))
    def biombo(r, d): r(0, 0, 66, 84, (176, 190, 184)); [r(a, 0, 3, 84, (140, 156, 152)) for a in (0, 21, 42, 63)]; [d.line([(a, 4), (a + 3, 80)], fill=(156, 172, 166), width=2) for a in range(6, 64, 7)]; r(0, 0, 66, 2, (110, 116, 118)); r(0, 82, 66, 2, (110, 116, 118))
    panel((3262, G - 88, 70), (66, 0, 0), (0, 84, 0), (0, 0, -1), tex(66, 84, biombo), (0, 0, 1, .3))
    caja(3098, G - 20, 26, 20, 56, 76, (150, 130, 100), f=caj[0], s=caj[0], ss=(0, 0, 20, 20)); caja(2836, G - 20, 26, 20, 60, 78, (150, 130, 100), f=caj[2], s=caj[2], ss=(0, 0, 18, 20))
    L = (2800, 2980, 3170, 3370)
    for x in L: tubo((x, 20, 10), (x, 52, 10), .5, (40, 40, 44)); torre(x, 10, 50, 57, 3, 9, (74, 84, 74), 8, False); torre(x, 10, 57, 61, 3.4, 2, (255, 228, 160), 6, False, None, (2, 0, 0, 0))
    lejos = [((x, G - 88, 38), 5200) for x in (60, 170, 330, 470, 600, 760, 960, 1110, 1250, 1460, 1620, 1720, 1880, 2090)] + [((x, G - 190, 200), 52000) for x in (270, 1290, 2170)]
    guarda('campamento', [('carpa', None, [((x, 68, 10), 26000) for x in L], (1., .74, .42), False), ('', (60, 50, -34), lejos, None, True)], 2048, 2048, lambda k, p: .3 if np.ptp(p, axis=0).max() > 500 else .42, MUESTRAS, tuple(AUTO), AUTO)

# ---------- el Hospital Central, como es de verdad ----------
def central(lejos):
    """El de la calle Alem, de frente: las dos alas con sus tiras de ventanas, las torres curvas, el cuerpo del medio con las cuatro aletas blancas,
    el alero con las letras, la rampa, el helipuerto y el jardín. Va al fondo del jardín, como está, para que entre entero en la pantalla.
    Las medidas de la fachada van en píxeles de pantalla (U = lo que mide uno a esa distancia); x desde el medio, y desde el suelo."""
    CX, ZF, U = 3500, 1300, 4.25; grupo('central')
    MU, TE, BL, TR, VI_, FR_ = (150, 156, 168), (88, 98, 118), (232, 234, 236), (186, 174, 152), (26, 32, 44), (120, 126, 138)
    LUZ = (255, 206, 128); mate = (0, 0, 1, .12); prendidas = []
    X = lambda a: CX + a * U
    Y = lambda b: G - 3 - b * U
    def pone(a, b, T, z, m=mate): panel((X(a), Y(b + T[3]), z), (T[2] * U, 0, 0), (0, T[3] * U, 0), (0, 0, -1), T, m)
    def bloque(a0, a1, b0, b1, z0, z1, k, techo=(150, 98, 82)):
        """Los costados y la terraza (de membrana rojiza) de un cuerpo; el frente va aparte."""
        for a, s in ((a0, -1), (a1, 1)): plano((X(a), Y(b1), z1 if s < 0 else z0), (0, 0, (z0 - z1) if s < 0 else (z1 - z0)), (0, (b1 - b0) * U, 0), (s, 0, 0), k, mate)
        plano((X(a0), Y(b1), z1), ((a1 - a0) * U, 0, 0), (0, 0, z0 - z1), (0, -1, 0), techo, mate)
    def ventana(r, x, y, w, h):
        """Una ventana con su persiana blanca, más o menos baja."""
        r(x, y, w, h, VI_); baja = elige([h, h, h, h - 1, h - 2, h // 2, 0]); baja and r(x, y, w, baja, elige([BL, osc(BL, .94), osc(BL, .88)]))
    def piedra(r, x, y, w, h):
        r(x, y, w, h, TR)
        for j in range(0, h, 3): r(x, y + j, w, 1, osc(TR, .84)); [r(x + i, y + j + 1, 1, 2, osc(TR, .9)) for i in range((j * 5) % 9, w, 11)]
    # las alas: seis tiras de ventanas entre líneas oscuras, sobre el zócalo de travertino
    ALTO, PISO_, W = 95, 13, 158
    def ala(r, d):
        r(0, 0, W, ALTO, MU); r(0, 0, W, 1, osc(MU, 1.16)); r(0, 1, W, 1, osc(MU, .82)); piedra(r, 0, ALTO - 12, W, 12)
        for i in range(6):
            y = ALTO - 12 - 9 - i * PISO_; r(3, y - 1, W - 6, 1, osc(MU, .5)); r(3, y, W - 6, 6, osc(BL, .74)); r(3, y + 6, W - 6, 1, osc(MU, .68))
            for x in range(4, W - 8, 7): ventana(r, x, y, 5, 6)
        for x in range(8, W - 8, 21): r(x, ALTO - 9, 6, 4, VI_); r(x, ALTO - 9, 6, 1, osc(TR, .6))
        for _ in range(9): r(4 + 7 * int(azar(0, 20)) + 3, ALTO - 14 - PISO_ * int(azar(0, 6)), 3, 2, (204, 206, 208)) # los aires
    for s in (-1, 1):
        a = -74 - W if s < 0 else 74; pone(a, 0, tex(W, ALTO, ala, .012), ZF); bloque(a, a + W, 0, ALTO, ZF, ZF + 250, osc(MU, .9))
        for q in range(4): prendidas.append((a + 4 + 7 * int(azar(2, 20)), 14 + PISO_ * int(azar(0, 6)), 5, 5, ZF))
        # el último piso, más atrás, con su terraza
        L = 112; at = tex(L, 10, lambda r, d: (r(0, 0, L, 10, osc(MU, 1.04)), r(0, 0, L, 1, osc(MU, 1.2)), [ventana(r, x, 3, 4, 4) for x in range(4, L - 5, 7)]), .012)
        a2 = -74 - L if s < 0 else 74; pone(a2, ALTO, at, ZF + 40); bloque(a2, a2 + L, ALTO, ALTO + 10, ZF + 40, ZF + 220, MU)
        # la esquina vidriada de punta a punta
        def vidriera(r, d): r(0, 0, 13, 101, MU); r(1, 3, 11, 92, (40, 52, 70)); [r(1, y, 11, 1, osc(BL, .8)) for y in range(3, 96, 5)]; [r(x, 3, 1, 92, osc(BL, .8)) for x in (1, 6, 11)]; [r(azar(2, 10), azar(4, 92), 3, 3, (74, 92, 118)) for _ in range(16)]; piedra(r, 0, 95, 13, 6)
        e = -74 - W - 13 if s < 0 else 74 + W; pone(e, 0, tex(13, 101, vidriera, .012), ZF + 14, (0, .35, 1, .1)); bloque(e, e + 13, 0, 101, ZF + 14, ZF + 250, osc(MU, .86))
        caja(X(e + 3), Y(107), 8 * U, 6 * U, ZF + 40, ZF + 90, osc(MU, 1.05))
        # la entrada de la punta, con su alero oscuro sobre ménsulas
        p = a + 5 if s < 0 else a + W - 23; caja(X(p), Y(12.5), 18 * U, 1.6 * U, ZF - 42, ZF, (66, 72, 84)); [caja(X(p + i), Y(10.9), .8 * U, 1.4 * U, ZF - 30, ZF, (190, 194, 200)) for i in (2, 6, 11, 15)]
        pone(p + 3, 0, tex(12, 10, lambda r, d: (r(0, 0, 12, 10, VI_), r(0, 0, 12, 1, FR_), [r(x, 0, 1, 10, FR_) for x in (0, 4, 7, 11)])), ZF - 1)
        # la torre curva: un frente derecho y la esquina redonda, con ventanas en todos los pisos
        H, RA = 106, 16; z = ZF - RA * U; paso = 13
        def torre_(w):
            def pinta(r, d):
                r(0, 0, w, H, osc(MU, 1.05)); r(0, 0, w, 1, osc(MU, 1.22)); r(0, 1, w, 1, osc(MU, .84)); piedra(r, 0, H - 12, w, 12)
                for i in range(7):
                    y = H - 12 - 9 - i * paso
                    for x in ((1, 8) if w < 20 else (3, 11, 19)): r(x - 1, y - 1, 6, 1, osc(MU, .66)); ventana(r, x, y, 4, 6)
            return tex(w, H, pinta, .012)
        fr, cu = torre_(14), torre_(24); pone(-60 if s < 0 else 46, 0, fr, z); n = 6
        prendidas.append((-52 if s < 0 else 47, 14 + paso * int(azar(1, 6)), 4, 5, z))
        for i in range(n):
            A, B_ = (i / n * math.pi / 2, (i + 1) / n * math.pi / 2); f = lambda q: (X(s * (60 + math.sin(q) * RA)), ZF - math.cos(q) * RA * U); (xa, za), (xb, zb) = f(A), f(B_); me = (A + B_) / 2; sub = (i * 4, 0, 4, H)
            if s < 0: (xa, za), (xb, zb) = (xb, zb), (xa, za); sub = ((n - 1 - i) * 4, 0, 4, H)
            cara((xa, Y(H), za), (xb, Y(H), zb), (xa, Y(0), za), (xb, Y(0), zb), (s * math.sin(me), 0, -math.cos(me)), cu, mate, sub)
            cara((X(s * 60), Y(H), ZF), (X(s * 60), Y(H), ZF), (xa, Y(H), za), (xb, Y(H), zb), (0, -1, 0), liso((150, 98, 82)), mate, (0, 0, 8, 8))
        plano((X(-60 if s < 0 else 46), Y(H), ZF), (14 * U, 0, 0), (0, 0, -RA * U), (0, -1, 0), (150, 98, 82), mate); plano((X(-76 if s < 0 else 46), Y(H), ZF + 60), (30 * U, 0, 0), (0, 0, -60), (0, -1, 0), (150, 98, 82), mate)
    # el cuerpo del medio: el marco azulado, los paños y las cuatro aletas que se abren sobre el alero
    zc = ZF - 22 * U; hondo = 2.2 * U; HC = 111
    def marco(r, d):
        r(0, 0, 92, HC, TE); r(0, 0, 92, 1, osc(TE, 1.3)); piedra(r, 0, HC - 25, 92, 25); d.rectangle((12, 5, 79, HC - 27), fill=(0, 0, 0, 0)); d.rectangle((17, HC - 23, 74, HC - 1), fill=(0, 0, 0, 0))
    pone(-46, 0, tex(92, HC, marco, .012), zc); bloque(-46, 46, 0, HC, zc, ZF + 60, osc(TE, .92))
    def panos(r, d):
        P_ = (164, 164, 174); r(0, 0, 68, 80, P_)
        for i, y in enumerate(range(0, 80, 6)):
            r(0, y, 68, 1, osc(P_, .6)); r(0, y + 1, 68, 1, osc(P_, 1.1))
            if i in (0, 2, 10): [ventana(r, x + q, y + 1, 5, 5) for x in (1, 14, 28, 42, 56) for q in (0, 6)]
        r(0, 0, 68, 2, osc(P_, .5)); r(0, 0, 1, 80, osc(P_, .5)); r(67, 0, 1, 80, osc(P_, .5))
    pone(-34, 26, tex(68, 80, panos, .012), zc + hondo); [prendidas.append((q, b, 5, 4, zc + hondo)) for q, b in ((-20, 100), (22, 40))]
    for a in (-21, -7, 7, 21):
        x, w, b0 = X(a) - 3.6, 7.2, 46; zf = zc - 14; caja(x, Y(114), w, (114 - b0) * U, zf, zc + hondo, BL, m=mate)
        C = [(b0, zf), (41, zf - 3), (37.5, zf - 10), (35.4, zf - 22), (34.2, zf - 40)]
        for (h0, z0), (h1, z1) in zip(C, C[1:]):
            q = math.hypot((h0 - h1) * U, z0 - z1); cara((x, Y(h0), z0), (x + w, Y(h0), z0), (x, Y(h1), z1), (x + w, Y(h1), z1), (0, -(z0 - z1) / q, -(h0 - h1) * U / q), liso(BL), mate, (0, 0, 7, 8))
            for s in (-1, 1): e = x if s < 0 else x + w; cara((e, Y(h0), z0), (e, Y(h0), zc + hondo), (e, Y(h1), z1), (e, Y(h1), zc + hondo), (s, 0, 0), liso(osc(BL, .86)), mate, (0, 0, 8, 8))
    # la sala de máquinas, con sus rejillas, el tanque, la antena y la bandera
    sala = tex(78, 14, lambda r, d: (r(0, 0, 78, 14, osc(MU, 1.1)), r(0, 0, 78, 1, osc(MU, 1.3)), [r(x, 4, 14, 1, osc(MU, .55)) for x in (8, 26, 44) for _ in (0,)], [r(x, y, 14, 1, osc(MU, .55)) for x in (8, 26, 44) for y in (6, 8)], r(64, 5, 7, 9, osc(MU, .5))), .012)
    pone(-43, HC - 2, sala, ZF + 60); bloque(-43, 35, HC - 2, HC + 12, ZF + 60, ZF + 200, MU); torre(X(-26), ZF + 90, Y(HC + 19), Y(HC + 12), 7, 7, (52, 54, 62), 8)
    for s in (-1, 1): tubo((X(-14 + s), Y(HC + 27), ZF + 100), (X(-14 + s * 2.4), Y(HC + 12), ZF + 100), 1.8, (170, 84, 74))
    for i in range(6): tubo((X(-16), Y(HC + 13 + i * 2.4), ZF + 100), (X(-12), Y(HC + 14.2 + i * 2.4), ZF + 100), 1.5, (190, 190, 194))
    # el alero, las letras paradas encima y la entrada, encorvada, con la luz adentro
    za = zc - 17 * U; caja(X(-41), Y(25.4), 82 * U, 2.2 * U, za, zc, (92, 88, 88), m=mate); plano((X(-41), Y(23.2) + .2, za), (82 * U, 0, 0), (0, 0, zc - za), (0, 1, 0), (214, 196, 160), (.12, 0, 1, 0))
    CH = {k: v.split() for k, v in {'H': '1001 1001 1111 1001 1001 1001', 'O': '0110 1001 1001 1001 1001 0110', 'S': '0111 1000 0110 0001 0001 1110', 'P': '1110 1001 1001 1110 1000 1000', 'I': '1 1 1 1 1 1', 'T': '111 010 010 010 010 010', 'A': '0110 1001 1001 1111 1001 1001', 'L': '100 100 100 100 100 111', 'C': '0111 1000 1000 1000 1000 0111', 'E': '111 100 110 100 100 111', 'N': '1001 1101 1101 1011 1011 1001', 'R': '1110 1001 1001 1110 1010 1001', ' ': '000 000 000 000 000 000'}.items()} # angostas, como las del alero
    s = 'HOSPITAL CENTRAL'; n = sum(len(CH[c][0]) + 1 for c in s) - 1
    def letras(r, d):
        x = 0
        for c in s: [r(x + i, j, 1, 1, (255, 252, 244)) for j, f in enumerate(CH[c]) for i, b in enumerate(f) if b == '1']; x += len(CH[c][0]) + 1
    e = (404 + za) / 400; panel((CX - n * e / 2, Y(25.6) - 7 * e, za + 4), (n * e, 0, 0), (0, 6 * e, 0), (0, 0, -1), tex(n, 6, letras, 0), (.8, 0, 1, 0)) # a un píxel de pantalla cada uno, para que se lean; plano((CX - n * e / 2, Y(25.6) - 1.1 * e, za + 6), (n * e, 0, 0), (0, 1.5, 0), (0, 0, -1), (110, 112, 118))
    def entrada(r, d):
        r(0, 0, 58, 16, (60, 56, 54)); r(17, 1, 24, 15, LUZ); r(17, 1, 24, 3, osc(LUZ, .8)); [r(x, 1, 1, 15, (70, 72, 78)) for x in (17, 23, 28, 29, 34, 40)]; r(17, 5, 24, 1, (70, 72, 78)); r(25, 9, 2, 7, (92, 74, 56)); r(36, 8, 2, 8, (92, 74, 56))
        for x in (8, 41): r(x, 1, 9, 15, (206, 200, 184)); [r(x + 1 + i * 2, 2 + j * 2, 1, 1, (74, 70, 66)) for i in range(4) for j in range(7)] # las celosías
        for x in (0, 50): r(x, 0, 8, 16, TR); r(x, 3, 8, 3, VI_); r(x, 8, 8, 3, VI_); r(x, 6, 8, 1, osc(TR, .8))
    pone(-29, 7, tex(58, 16, entrada, .01), zc + 22, (.42, 0, 1, 0)); plano((X(-29), Y(7), zc + 22), (58 * U, 0, 0), (0, 0, -22 - 17 * U), (0, -1, 0), (120, 106, 92), mate)
    for s in (-1, 1): plano((X(29 * s), Y(23), zc if s < 0 else zc + 22), (0, 0, 22 if s < 0 else -22), (0, 16 * U, 0), (-s, 0, 0), TR, mate); caja(X(33 * s) - 2, Y(17), 4, 8, zc - 5, zc, LUZ, m=(.9, 0, 0, 0))
    for a, b, w, h, z in prendidas: plano((X(a), Y(b + h), z - .8), (w * U, 0, 0), (0, h * U, 0), (0, 0, -1), elige([LUZ, (236, 196, 120), (190, 214, 206)]), (.5, 0, 1, 0))
    # la rampa ancha que sube derecho a la entrada, con sus muros de travertino
    ZR = [(134, 3), (300, 8), (520, 15), (800, 24), (za, 7 * U + 3)]; AN = 112; LAD = (138, 104, 88)
    for i, ((z0, h0), (z1, h1)) in enumerate(zip(ZR, ZR[1:])):
        e = (1.4, 2, 2.8, 3.6)[i]; w, l = int(AN * 2 / e), int((z1 - z0) / e)
        T = tex(w, l, lambda r, d: (r(0, 0, w, l, LAD), [r(0, y, w, 1, osc(LAD, .8)) for y in range(0, l, 4)], [r(x + (y // 4 % 2) * 4, y, 1, 4, osc(LAD, .86)) for y in range(0, l, 4) for x in range(0, w, 8)], [r(azar(0, w), azar(0, l), azar(3, 9), 3, osc(LAD, azar(.86, 1.12))) for _ in range(w * l // 160)]), .02)
        cara((CX - AN, G - h1, z1), (CX + AN, G - h1, z1), (CX - AN, G - h0, z0), (CX + AN, G - h0, z0), (0, -1, 0), T, (0, .06, 1, .1))
        for s in (-1, 1):
            for x, n in ((CX + s * AN, -s), (CX + s * (AN + 9), s)):
                b0, b1 = (h0, h1) if n == -s else (0, 0); cara((x, G - h0 - 17, z0), (x, G - h1 - 17, z1), (x, G - b0, z0), (x, G - b1, z1), (n, 0, 0), liso(TR), mate, (0, 0, 16, 12))
            x0 = CX + (AN if s > 0 else -AN - 9); cara((x0, G - h1 - 17, z1), (x0 + 9, G - h1 - 17, z1), (x0, G - h0 - 17, z0), (x0 + 9, G - h0 - 17, z0), (0, -1, 0), liso(osc(TR, 1.12)), mate, (0, 0, 9, 16))
    # el jardín visto de arriba: el pasto, los senderos, el helipuerto con su cruz y la fuente redonda
    PA, CE, HO_ = (70, 92, 50), (150, 146, 138), (196, 194, 186)
    def suelo(w, l, e, x0, z1, dibuja):
        def p(r, d):
            r(0, 0, w, l, PA); [r(azar(0, w), azar(0, l), azar(4, 26), azar(1, 4), osc(elige([PA, PA, (112, 98, 58)]), azar(.84, 1.12))) for _ in range(w * l // 130)]
            dibuja(d, lambda x, z: ((x - x0) / e, (z1 - z) / e))
        return tex(w, l, p, .03)
    franja = lambda d, q, *pts, k=CE: d.polygon([q(*p) for p in pts], fill=k)
    def cerca_(d, q): franja(d, q, (3390, 180), (3390, 230), (3290, 440), (3230, 440), (3330, 180)); franja(d, q, (3610, 180), (3610, 230), (3770, 440), (3830, 440), (3670, 180)); franja(d, q, (2436, 300), (3270, 300), (3250, 340), (2436, 340))
    def fondo_(d, q):
        franja(d, q, (3230, 440), (3290, 440), (3270, 560), (3200, 560)); franja(d, q, (3770, 440), (3830, 440), (3960, 1150), (3900, 1150)); franja(d, q, (3640, 640), (4500, 620), (4500, 668), (3640, 690)); franja(d, q, (2436, 1110), (4500, 1110), (4500, 1240), (2436, 1240), k=(74, 76, 82))
        franja(d, q, (2760, 480), (3230, 480), (3230, 930), (2760, 930), k=HO_); a, b = q(2776, 914), q(3214, 496); d.rectangle((*a, *b), outline=(236, 236, 230), width=2); RO = (190, 60, 74)
        franja(d, q, (2860, 640), (3130, 640), (3130, 770), (2860, 770), k=RO); franja(d, q, (2945, 540), (3045, 540), (3045, 870), (2945, 870), k=RO)
        for x0, x1, z0, z1 in ((2966, 2978, 640, 770), (3012, 3024, 640, 770), (2966, 3024, 694, 716)): franja(d, q, (x0, z0), (x1, z0), (x1, z1), (x0, z1), k=(240, 238, 232))
        for r0, k in ((150, CE), (112, (206, 200, 188)), (100, (40, 62, 70)), (26, (150, 146, 138))): d.ellipse((*q(4160 - r0, 830 + r0), *q(4160 + r0, 830 - r0)), fill=k)
    panel((2436, G - 3, 440), (1704, 0, 0), (0, 0, -316), (0, -1, 0), suelo(852, 158, 2, 2436, 440, cerca_), (0, 0, 1, .2)); panel((2436, G - 2.6, 1240), (2064, 0, 0), (0, 0, -800), (0, -1, 0), suelo(712, 276, 2.9, 2436, 1240, fondo_), (0, 0, 1, .15))
    for x0, w in ((4500, 1100),): plano((x0, G + .5, 2000), (w, 0, 0), (0, 0, -1380), (0, -1, 0), osc(PA, .7))
    plano((2500, G + .5, 2000), (2000, 0, 0), (0, 0, -760), (0, -1, 0), (74, 76, 82))
    for x0 in (1700, 2300, 4300, 4900): panel((x0, G - 300, 1960), (600, 0, 0), (0, 300, 0), (0, 0, -1), lejos, (0, 0, 1, .1))
    # el muro bajo que acompaña la bajada de autos, a los dos lados de la rampa
    for x0, x1 in ((2560, CX - AN - 9), (CX + AN + 9, 4440)): caja(x0, G - 26, x1 - x0, 23, 1090, 1104, TR, m=mate)
    # los árboles de verdad: los dos algarrobos oscuros a la izquierda de la rampa, el jacarandá y el eucalipto a la derecha, la palmera
    def mata(w, h, k, tr=2):
        def p(r, d):
            r(w / 2 - tr / 2, h * .5, tr, h * .5, (70, 58, 50)); d.line([(w / 2, h * .75), (w * .3, h * .5)], fill=(70, 58, 50)); d.line([(w / 2, h * .7), (w * .7, h * .45)], fill=(70, 58, 50))
            for capa, f in ((0, .6), (1, .85), (2, 1.12)):
                for _ in range(w * h // 26): a, q = azar(0, math.tau), azar(0, 1) ** .6; x, y = w / 2 + math.cos(a) * q * w * (.43 - capa * .04) - capa, h * .4 + math.sin(a) * q * h * (.36 - capa * .04) - capa * 2; n = azar(1.4, 3.4); d.ellipse((x - n, y - n * .6, x + n, y + n * .6), fill=osc(k, f * azar(.86, 1.12)))
        return tex(w, h, p, .03)
    for w, h, k, x, z, e in ((34, 30, (44, 66, 38), 3215, 1010, 4.2), (30, 27, (50, 72, 40), 3075, 1040, 4.2), (34, 32, (82, 106, 48), 3890, 980, 4.2), (40, 60, (58, 78, 46), 4300, 1040, 4.4), (28, 24, (66, 84, 44), 2700, 1010, 4.4), (38, 52, (52, 74, 44), 4470, 900, 4)): planta(mata(w, h, k), x, z, e)
    pal = tex(26, 46, lambda r, d: (r(12, 12, 2, 34, (96, 80, 64)), [d.line([(13, 12), (13 + math.cos(a) * 7, 11 + math.sin(a) * 5 - 3), (13 + math.cos(a) * 12, 14 + math.sin(a) * 9)], fill=osc((74, 98, 48), azar(.8, 1.2)), width=2) for a in np.arange(0, 6.2, .5)]), 0); planta(pal, 4390, 1070, 4.2)
    flores = tex(40, 16, lambda r, d: ([d.ellipse((x - 5, y - 3, x + 5, y + 4), fill=osc((62, 88, 44), azar(.8, 1.15))) for x in range(5, 36, 3) for y in (7, 11)], [r(azar(2, 38), azar(4, 13), 1, 1, elige([(206, 70, 50), (226, 170, 60)])) for _ in range(34)]), 0); [planta(flores, x, z, 1.5) for x, z in ((3730, 300), (3830, 250), (3205, 290), (3990, 330))]
    # el busto del jardín
    caja(3775, G - 38, 20, 35, 330, 350, (70, 78, 76)); planta(tex(12, 14, lambda r, d: (d.ellipse((3, 0, 9, 8), fill=(214, 212, 204)), r(4, 7, 4, 3, (190, 188, 182)), d.ellipse((1, 9, 11, 17), fill=(206, 204, 198))), 0), 3785, 332, 1.4); q = GRUPOS['central']; [v.__setitem__((slice(None), 1), v[:, 1] - 38) for v in q[-1:]]
    rejas(CX); porton(CX)
    for a, z, e in ((2540, 210, 1.2), (2716, 250, 1.3), (2900, 200, 1.15), (3120, 260, 1.25), (3900, 230, 1.2), (4060, 260, 1.3)): planta(una(('pelado', a % 3), arbol_pelado), a, z, e)
    ba = tex(56, 24, lambda r, d: (r(0, 0, 56, 4, (120, 112, 100)), r(0, 6, 56, 4, (106, 98, 88)), r(0, 13, 56, 3, (134, 126, 112)), [r(a, 0, 3, 24, (48, 52, 50)) for a in (5, 48)]), 0); [panel((a, G - 27, 296), (56, 0, 0), (0, 24, 0), (0, 0, -1), ba, mate) for a in (2620, 2840, 3060)]

def arbol_pelado():
    """Los de la vereda del hospital, sin hojas."""
    def p(r, d):
        def rama(x, y, a, l, g):
            x1, y1 = x + math.cos(a) * l, y + math.sin(a) * l; d.line([(x, y), (x1, y1)], fill=osc((96, 84, 74), azar(.8, 1.15)), width=max(1, round(g)))
            if l > 6: [rama(x1, y1, a + s * azar(.25, .6), l * azar(.62, .8), g * .62) for s in (-1, 1)]; azar(0, 1) < .4 and rama(x1, y1, a + azar(-.2, .2), l * .7, g * .5)
        rama(55, 130, -1.57 + azar(-.08, .08), 34, 5)
    return tex(110, 130, p, .04)

def rejas(CX):
    """La reja que da toda la vuelta a la manzana, como en la foto de Cris: un murete de cemento y los barrotes de hierro, con un pilar cada tanto."""
    CE, HI = (150, 148, 142), (40, 48, 50); P_ = 88 # de pilar a pilar
    def pano(r, d): r(0, 5, 88, 2, HI); r(0, 38, 88, 2, HI); [(r(a, 2, 1, 42, HI), r(a - 1, 1, 3, 2, HI), r(a, 0, 1, 1, osc(HI, 1.6)), r(a + 1, 6, 1, 32, osc(HI, .6))) for a in range(2, 88, 7)]
    T = tex(88, 44, pano, 0); mu = tex(88, 13, lambda r, d: (r(0, 0, 88, 13, CE), r(0, 0, 88, 2, osc(CE, 1.2)), [r(azar(0, 84), 2, 1, azar(3, 10), osc(CE, .8)) for _ in range(12)], r(0, 10, 88, 3, osc(CE, .7))))
    pi = tex(10, 60, lambda r, d: (r(0, 0, 10, 60, osc(CE, 1.05)), r(0, 0, 10, 3, osc(CE, 1.25)), r(0, 52, 10, 8, osc(CE, .7)), r(8, 3, 2, 49, osc(CE, .85))))
    for x0, x1 in ((2440, CX - 156), (CX + 156, 4134)):
        for x in np.arange(x0, x1 - 1, P_): w = min(P_, x1 - x); caja(x, G - 16, w, 13, 122, 130, CE, f=mu, fs=(0, 0, w, 13), m=(0, .05, 1, .4)); panel((x, G - 60, 126), (w, 0, 0), (0, 44, 0), (0, 0, -1), T, (0, .2, 1, .3), (0, 0, w, 44)); caja(x - 5, G - 63, 10, 60, 120, 132, CE, f=pi)
        caja(x1 - 5, G - 63, 10, 60, 120, 132, CE, f=pi)
    for x, s in ((2436, -1), (4134, 1)): # por las calles de los costados, hasta el fondo
        for z in range(130, 1010, P_): caja(x - 4, G - 16, 8, 13, z, z + P_, CE); costado(T, x, G - 60, z, z + P_, s, (0, .2, 1, .3)); caja(x - 5, G - 63, 10, 60, z + P_ - 5, z + P_ + 5, CE)

def porton(CX):
    """La entrada de la vereda: una losa de cemento de puntas redondas sobre columnas gordas, y las hojas de hierro abiertas."""
    CE = (172, 170, 162); A, RA, Z, B0, B1 = 128, 37, 157, 80, 94; n = 10 # medio largo del tramo recto, radio, el medio, y de dónde a dónde va la losa
    O = [(A + math.sin(t) * RA, Z - math.cos(t) * RA) for t in np.linspace(0, math.pi, n + 1)]; O += [(-x, z) for x, z in O[::-1]]; m = (0, .1, 1, .4)
    fr = tex(256, 14, lambda r, d: (r(0, 0, 256, 14, CE), r(0, 0, 256, 2, osc(CE, 1.2)), r(0, 12, 256, 2, osc(CE, .7)), [r(azar(0, 254), 2, azar(1, 3), azar(3, 11), osc(CE, .82)) for _ in range(34)]), .03)
    ar, ab = liso(osc(CE, 1.05)), tex(64, 16, lambda r, d: (r(0, 0, 64, 16, osc(CE, .8)), [r(a, 0, 1, 16, osc(CE, .7)) for a in range(0, 64, 8)]))
    for i in range(len(O)):
        (xa, za), (xb, zb) = O[i], O[(i + 1) % len(O)]; N = np.array((zb - za, 0, xa - xb), 'f'); N = N / (np.linalg.norm(N) or 1); N = N * (1 if N[0] * (xa + xb) + N[2] * (za + zb - 2 * Z) > 0 else -1)
        if abs(xa - xb) > 200: xa, xb = (min(xa, xb), max(xa, xb)) if N[2] < 0 else (max(xa, xb), min(xa, xb))
        cara((CX + xa, G - B1, za), (CX + xb, G - B1, zb), (CX + xa, G - B0, za), (CX + xb, G - B0, zb), N, fr if abs(xa - xb) > 200 and N[2] < 0 else liso(CE), m)
    for (xa, za), (xb, zb) in zip(O[:n], O[1:n + 1]): # la losa, a lo largo
        q = [((-xa, za), (xa, za), (-xb, zb), (xb, zb))][0]; cara(*[(CX + x, G - B1, z) for x, z in q], (0, -1, 0), ar, m); cara(*[(CX + x, G - B0, z) for x, z in q], (0, 1, 0), ab, (0, 0, 1, .2))
    co = tex(40, 78, lambda r, d: (r(0, 0, 40, 78, osc(CE, .95)), [r(a, 0, 1, 78, osc(CE, .84)) for a in range(0, 40, 5)], r(0, 68, 40, 10, osc(CE, .72)), [r(azar(0, 38), azar(0, 30), 1, azar(6, 26), osc(CE, .76)) for _ in range(9)]))
    for x in (-A, -58, 58, A): torre(CX + x, Z, G - B0, G - 3, 11, 11, CE, 12, False, co, (0, .1, 1, .3))
    # la garita del portero, con la luz prendida, y las lámparas de abajo de la losa
    ga = tex(44, 62, lambda r, d: (r(0, 0, 44, 62, CE), r(4, 12, 36, 24, (214, 176, 116)), r(4, 12, 36, 2, (90, 92, 92)), r(21, 12, 2, 24, (90, 92, 92)), r(8, 26, 9, 10, (110, 84, 60)), r(0, 50, 44, 12, osc(CE, .8)), letrero(r, 'GUARDIA', 3, 3, ROJO))); caja(CX + 76, G - 65, 44, 62, 150, 186, CE, f=ga, m=(.3, .1, 1, .3))
    for x in (-93, 0, 93): plano((CX + x - 12, G - B0 + .3, Z - 5), (24, 0, 0), (0, 0, 10), (0, 1, 0), (250, 244, 220), (1.5, 0, 0, 0))
    ho = tex(60, 52, lambda r, d: (r(0, 0, 60, 2, HIERRO), r(0, 48, 60, 3, HIERRO), r(0, 0, 2, 52, HIERRO), r(58, 0, 2, 52, HIERRO), [r(a, 0, 1, 50, HIERRO) for a in range(6, 58, 6)], r(0, 24, 60, 2, HIERRO)), 0)
    for s in (-1, 1): cara((CX + s * 58, G - 58, 168), (CX + s * 50, G - 58, 226), (CX + s * 58, G - 4, 168), (CX + s * 50, G - 4, 226), (-s, 0, -.2), ho, (0, .2, 1, .2)) # abiertas para adentro

def vereda_del_hospital():
    """Lo que hay en la vereda del frente, como en la foto: el quiosco redondo, el de techo en punta, las garitas del colectivo y el puesto de flores."""
    BL, m = (214, 214, 208), (0, .1, 1, .4)
    x, z = 3802, 98; ve = tex(120, 50, lambda r, d: (r(0, 0, 120, 50, BL), [r(a, 10, 16, 20, (52, 62, 70)) for a in range(4, 120, 24)], [r(a, 10, 16, 8, (120, 124, 122)) for a in range(28, 120, 48)], r(0, 40, 120, 3, (90, 130, 150)), r(0, 0, 120, 3, osc(BL, .8)))); torre(x, z, G - 53, G - 3, 21, 21, BL, 14, True, ve, m); torre(x, z, G - 59, G - 53, 27, 27, osc(BL, .92), 14, True, None, m); torre(x, z, G - 66, G - 59, 6, 18, BL, 14, True, None, m)
    x, z = 3236, 98; torre(x, z, G - 48, G - 3, 17, 17, (128, 86, 60), 8, False, tex(80, 45, lambda r, d: (r(0, 0, 80, 45, (128, 86, 60)), [r(a, 8, 7, 18, (44, 40, 40)) for a in range(2, 80, 10)], r(0, 28, 80, 2, (160, 112, 78)))), m); torre(x, z, G - 74, G - 46, .6, 25, (110, 58, 46), 8, True, None, m)
    for x in (2660, 3946): # las paradas
        [caja(x + a, G - 62, 3, 59, z, z + 3, HIERRO) for a in (0, 80) for z in (92, 116)]; caja(x - 5, G - 66, 94, 5, 82, 122, (88, 96, 100), m=m); caja(x + 10, G - 21, 60, 3, 104, 114, MADERA)
        av = tex(76, 40, lambda r, d: (r(0, 0, 76, 40, (74, 84, 92)), r(0, 0, 76, 1, (130, 138, 142)), [r(a, 5, 20, 26, elige([(206, 198, 176), (188, 180, 160)])) or [r(a + 3, 9 + j * 4, int(azar(6, 14)), 1, (90, 84, 78)) for j in range(5)] for a in (6, 30, 52)]), .02); panel((x + 4, G - 60, 118), (76, 0, 0), (0, 40, 0), (0, 0, -1), av, (0, .2, 1, .3)) # los papeles con los que buscan a alguien
    x = 3694; fl = tex(60, 34, lambda r, d: (r(0, 18, 60, 16, MADERA), [d.ellipse((a, b, a + 6, b + 6), fill=elige([(200, 70, 84), (226, 196, 90), (226, 222, 214), (150, 92, 160)])) for b in (10, 5, 1) for a in range(2, 56, 5)], [r(a, 14, 1, 6, (70, 100, 56)) for a in range(4, 58, 5)])); panel((x, G - 37, 92), (60, 0, 0), (0, 34, 0), (0, 0, -1), fl, m); caja(x - 3, G - 66, 66, 4, 80, 116, (70, 110, 80), m=m); [tubo((x + a, G - 63, 114), (x + a, G - 3, 114), 1., HIERRO) for a in (0, 60)]
    ve = tex(24, 10, lambda r, d: [(r(a, 3, 3, 7, (222, 216, 200)), r(a + 1, 0, 1, 3, (255, 210, 120))) for a in (1, 8, 14, 20)], 0); [planta(ve, a, 112, 1, (1.2, 0, 1, 0)) for a in (3130, 3156, 3318)] # las velas contra la reja

# ---------- la calle ----------
def calle():
    nuevo(1861); PUERTAS = (4340, 4506, 5866); X0, X1 = 2420, 6500; corta = lambda x: grupo(f'afuera{int((x - X0) // 480)}'); ASF, VER, HO = (74, 76, 82), (150, 142, 130), (150, 146, 138); PRENDE = (2880, 3330, 4100, 4760, 5480, 5580, 5930)
    def asfalto(r, d):
        r(0, 0, 480, 150, ASF); [r(azar(0, 470), azar(0, 148), azar(4, 26), azar(1, 3), osc(ASF, azar(.86, 1.12))) for _ in range(420)]; [r(a, 72, 46, 3, (196, 190, 168)) for a in range(20, 480, 96)]
        for _ in range(6): # grietas y parches
            x, y = azar(0, 460), azar(8, 140); [r(x + i * 3, y + math.sin(i * azar(.6, 1.4)) * 3, 4, 1, (48, 50, 56)) for i in range(int(azar(6, 18)))]
        for _ in range(3): x, y = azar(0, 420), azar(6, 120); r(x, y, azar(24, 52), azar(10, 20), osc(ASF, .82))
        [r(azar(0, 470), azar(0, 148), 5, 2, elige([(196, 188, 170), (122, 96, 62), (92, 104, 58)])) for _ in range(26)]
    AS = [tex(480, 150, asfalto) for _ in range(2)]
    cuneta = tex(480, 20, lambda r, d: (r(0, 0, 480, 20, HO), r(0, 0, 480, 2, osc(HO, 1.15)), r(0, 3, 480, 13, (40, 44, 44)), [r(azar(0, 470), azar(5, 14), azar(5, 20), 1, (84, 98, 100)) for _ in range(40)], [r(azar(0, 470), azar(4, 14), 4, 2, (112, 88, 54)) for _ in range(40)], r(0, 16, 480, 4, osc(HO, 1.1)), [r(a, 0, 40, 20, HO) for a in (90, 330)], [r(a, 0, 1, 20, osc(HO, .7)) for a in (90, 130, 330, 370)]))
    vereda = tex(480, 54, lambda r, d: (r(0, 0, 480, 54, VER), [r(a, 0, 1, 54, osc(VER, .8)) for a in range(0, 480, 18)], [r(0, a, 480, 1, osc(VER, .8)) for a in range(0, 54, 18)], [r(azar(0, 470), azar(0, 50), azar(4, 18), 2, osc(VER, azar(.78, 1.1))) for _ in range(90)], [r(a, 6, 22, 14, (78, 66, 50)) for a in range(30, 480, 96)]))
    # las calles que cruzan: entre qué edificios y dónde están los cordones. A los costados del hospital está su reja; la del oeste la hace modelar_cuadras.py
    CRUZAN = ((4140, 4162, 4268, 4300), (5000, 5030, 5168, 5200)) # después del Gómez ya no cruza ninguna hasta Gutiérrez
    espana.suelo_del_centro(corta, X0, X1, [c[1:3] for c in CRUZAN], AS, espana.piedra_bola(), vereda, (0, .12, 1, .3), (0, .25, 1, .3), (0, 0, 1, .3))
    MUROS = [(196, 176, 148), (170, 130, 100), (206, 198, 184), (158, 160, 156), (186, 154, 110), (142, 96, 78), (134, 148, 144), (178, 150, 142)]
    NEG = [('KIOSCO', (150, 46, 42)), ('PANADERIA', (170, 112, 40)), ('GOMERIA', (44, 60, 96)), ('FERRETERIA', (40, 96, 66)), ('VERDULERIA', (58, 104, 48)), ('LIBRERIA', (104, 52, 98)), ('CERRAJERIA', (148, 100, 36)), ('TALLER', (70, 74, 82)), ('DESPENSA', (36, 92, 104)), ('BICICLETAS', (160, 60, 44)), (None, None), (None, None)]
    CAT = [(184, 'casona', MUROS[0], 1), (196, 'sesenta', (176, 172, 160), 0), (170, 'casona', MUROS[2], 0), (188, 'ladrillo', (150, 90, 72), 0), (178, 'casona', MUROS[4], 0), (200, 'deco', (190, 178, 150), 1), (172, 'casona', MUROS[6], 0), (186, 'sesenta', (188, 160, 124), 0), (176, 'deco', (170, 172, 168), 0), (180, 'casona', MUROS[1], 1), (96, 'ladrillo', (136, 84, 70), 0), (184, 'ladrillo', (166, 104, 78), 0)]
    MED = tex(150, 230, lambda r, d: (r(0, 0, 150, 230, (142, 118, 98)), [(r(a, y, 13, 5, osc((142, 118, 98), azar(.84, 1.1)))) for y in range(0, 230, 6) for a in range(-(y // 6 % 2) * 7, 150, 14)]))
    losa = tex(200, 90, lambda r, d: (r(0, 0, 200, 90, (112, 108, 102)), [r(azar(0, 180), azar(0, 86), azar(8, 40), 3, osc((112, 108, 102), azar(.8, 1.15))) for _ in range(40)]))
    def fila(a, b, orden):
        """Una cuadra de frentes del centro (edificio(), en espana.py), pegados uno al otro."""
        x = a; i = 0
        while x < b - 60: n = orden[i % len(orden)]; w, estilo, k, ab = CAT[n]; i += 1; w = min(w, b - x); corta(x); espana.edificio(x, w, estilo, k, *NEG[n], abierto=bool(ab), toldo=NEG[n][1] if n in (1, 4, 8) else None); x += w
    # los negocios a los que se puede entrar (por dentro, modelar_negocios.py): la puerta abierta con luz adentro y la vidriera con lo que venden
    def local(x, w, h, k, nombre, tinta, px, vende, e=2):
        corta(x); y = h - 56; a = int(px - x - 17); LUZ = (232, 168, 92); PISOS = range(18, y - 68, 56)
        def p(r, d):
            r(0, 0, w, h, k); [r(azar(0, w), azar(0, h), azar(6, 30), azar(2, 7), osc(k, azar(.92, 1.05))) for _ in range(w * h // 420)]; r(0, 0, w, 4, osc(k, 1.25)); r(0, 4, w, 2, osc(k, .6)); r(0, h - 10, w, 10, osc(k, .5)); r(a - 3, y - 3, 40, 59, osc(k, .5))
            for i in range(w // 26): q = azar(0, w); [r(q + azar(-1, 1), 6 + j * 4, azar(1, 4), 4, osc(k, .82)) for j in range(int(azar(3, 10)))]
            for x0, x1 in ((8, a - 8), (a + 42, w - 8)):
                if x1 - x0 < 30: continue
                q = x1 - x0; r(x0 - 2, y - 2, q + 4, 47, osc(k, .5)); r(x0, y, q, 43, (58, 48, 40)); r(x0, y, q, 15, (74, 60, 46)); vende(r, d, x0, y, q, 43); [d.line([(x0 + c, y + 42), (x0 + c + 16, y)], fill=(112, 112, 108)) for c in range(8, q - 18, 46)]
            r(4, y - 25, w - 8, 20, osc(tinta, .6)); r(5, y - 24, w - 10, 18, tinta); r(5, y - 24, w - 10, 1, osc(tinta, 1.5)); letrero(r, nombre, (w - largo(nombre, e)) // 2, y - 24 + (18 - 7 * e) // 2 + 1, (240, 232, 210), e)
            for i in range((w - 10) // 58): # los pisos de arriba, con sus balcones
                q = 12 + i * 58; [(r(q - 3, yy, 36, 46, osc(k, 1.16)), r(q, yy + 3, 30, 43, (34, 42, 54)), r(q, yy + 3, 30, int(azar(4, 32)), (128, 118, 100)), r(q + 14, yy + 3, 2, 43, osc(k, .8)), d.polygon([(q - 5, yy - 1), (q + 15, yy - 8), (q + 35, yy - 1)], fill=osc(k, 1.22))) for yy in PISOS]
        panel((x, G - h - 3, 124), (w, 0, 0), (0, h, 0), (0, 0, -1), tex(w, h, p, .05), (0, .08, 1, .5)); panel((x, G - h - 3, 214), (w, 0, 0), (0, 0, -90), (0, -1, 0), losa, (0, 0, 1, .2), (0, 0, w, 90))
        for q, s in ((x, -1), (x + w, 1)): panel((q, G - h - 3, 124 + (90 if s < 0 else 0)), (0, 0, -90 if s < 0 else 90), (0, h, 0), (s, 0, 0), MED, (0, 0, 1, .3), (0, 0, 90, h))
        caja(x - 1, G - h - 3, w + 2, 6, 115, 124, osc(k, 1.16)); [espana.balcon(x + 6 + i * 58, G - h + 43 + yy, 42, osc(k, .92), sale=9) for i in range((w - 10) // 58) for yy in PISOS]
        def vano(r, d): [r(0, i * 5, 34, 5, osc(LUZ, .5 + .5 * math.sin(math.pi * min(1, (i + 2) / 11)))) for i in range(12)]; d.polygon([(0, 0), (6, 4), (6, 50), (0, 56)], fill=(92, 60, 40)); r(6, 39, 28, 2, osc(LUZ, .5)); r(21, 20, 10, 19, osc(LUZ, .45)); r(23, 22, 6, 5, osc(LUZ, .8)); r(13, 30, 6, 9, osc(LUZ, .55)); d.polygon([(0, 56), (6, 47), (34, 47), (34, 56)], fill=osc(LUZ, .7))
        panel((px - 17, G - 59, 123.4), (34, 0, 0), (0, 56, 0), (0, 0, -1), tex(34, 56, vano, .03), (.62, 0, 1, 0)); hoja = tex(14, 58, lambda r, d: (r(0, 0, 14, 58, osc(tinta, .7)), r(3, 4, 8, 30, (92, 104, 112)), r(3, 39, 8, 14, osc(tinta, .5))), .02); cara((px - 17, G - 61, 123), (px - 26, G - 61, 112), (px - 17, G - 3, 123), (px - 26, G - 3, 112), (0, 0, -1), hoja, (0, .1, 1, .2))
        plano((px - 25, G - 3.4, 123), (50, 0, 0), (0, 0, -30), (0, -1, 0), (190, 140, 84), (.16, 0, 1, .2))
    COLG = [(200, 60, 48), (232, 178, 62), (60, 108, 170), (226, 222, 206), (84, 140, 80), (190, 92, 150)]
    v_tele = lambda r, d, x, y, w, h: [(r(x + 4 + i * 24, y + 5 + j * 20, 20, 14, (92, 62, 40)), r(x + 5 + i * 24, y + 6 + j * 20, 14, 12, (40, 48, 56)), r(x + 21 + i * 24, y + 8 + j * 20, 2, 2, (176, 178, 182))) for i in range((w - 4) // 24) for j in range(2)]
    v_foto = lambda r, d, x, y, w, h: [(r(x + 5 + i * 20, y + 3 + j * 20, 15, 17, (214, 206, 190)), r(x + 6 + i * 20, y + 4 + j * 20, 13, 15, elige([(112, 134, 156), (150, 130, 104), (92, 112, 92)])), d.ellipse((x + 10 + i * 20, y + 7 + j * 20, x + 14 + i * 20, y + 11 + j * 20), fill=(214, 172, 140)), r(x + 9 + i * 20, y + 12 + j * 20, 6, 7, elige(COLG))) for i in range((w - 4) // 20) for j in range(2)]
    local(4300, 176, 214, (158, 160, 156), 'AUDIO TV', (34, 66, 142), PUERTAS[0], v_tele); local(4476, 178, 162, (178, 150, 142), 'FOTO', (150, 52, 70), PUERTAS[1], v_foto)
    # las manzanas, y entre una y otra la calle que se va para el fondo
    fila(6284, 6500, (5, 3))
    # el edificio Gómez, en su esquina: el de los Caps. 3 y 4, igual que en el Centro del Cap. 6
    GOM = 5200; corta(GOM + 520); luces_super = espana.super_express(GOM + 520); corta(GOM); panel((GOM, G - 239, 124), (520, 0, 0), (0, 236, 0), (0, 0, -1), tex(520, 236, gomez, .035), (0, .06, 1, .5), (0, 0, 520, 236)); panel((GOM, G - 239, 214), (520, 0, 0), (0, 0, -90), (0, -1, 0), losa, (0, 0, 1, .2), (0, 0, 200, 90))
    for q, s in ((GOM, -1), (GOM + 520, 1)): panel((q, G - 239, 124 + (90 if s < 0 else 0)), (0, 0, -90 if s < 0 else 90), (0, 236, 0), (s, 0, 0), MED, (0, 0, 1, .3), (0, 0, 90, 230))
    caja(GOM + 152, G - 92, 9, 5, 118, 124, (255, 214, 140), m=(1.5, 0, 0, 0))
    # Av. España, como en las fotos de Cris: antes del Gómez, el hotel de ladrillo gris; después, la misma esquina que en el Centro del Cap. 6
    corta(4654); espana.hotel_gris(4654); corta(6104); espana.vidrios(6104); corta(5920); luces_super = luces_super + espana.torre_ladrillo(5920, 184); PL = [espana.platano_alto() for _ in range(3)]
    lejos = tex(300, 190, lambda r, d: [(r(a, 190 - h, w, h, k), [r(a + 3 + i * 9, 190 - h + 5 + j * 11, 5, 6, elige([(40, 48, 62), (40, 48, 62), (70, 78, 90)])) for i in range(int((w - 4) // 9)) for j in range(int((h - 6) // 11))]) for a, w, h, k in ((0, 62, 96, (104, 98, 96)), (58, 40, 142, (118, 112, 108)), (96, 70, 78, (92, 84, 80)), (160, 52, 170, (110, 108, 112)), (208, 48, 90, (96, 90, 86)), (252, 48, 126, (120, 110, 100)))], .04)
    VERDE, CASAS, luces = [copa(150, 170, k) for k in ((62, 88, 44), (74, 100, 48))], espana.casas(), []
    for i, (c, izq, der) in enumerate(zip(CRUZAN, (None, 214), (214, 214))):
        copas = ([(VERDE, 230, .95, 320)], [(PL, 220, 1., 290)]) if i else ([(PL, 220, 1., 300)], [(VERDE, 230, .95, 350)])
        espana.cruza(corta, ASF, *c, izq=izq, der=der, casas_=CASAS, copas=copas, moja=.12, lleno=.7, medio=None); luces += [espana.lamparon(c[1] - 10, 340, 34), espana.lamparon(c[2] + 10, 760, -34)]
        if i: espana.semaforo(c[2] + 9)
    # la arboleda de las acequias, los postes y los cables
    for i, x in enumerate(np.arange(X0 + 40, X1, 150)):
        if any(a - 34 < x < b + 34 for a, b in ((2420, 4140), (4140, 4300), (5000, 5200), (5700, 6104))) or azar(0, 1) < .12 or any(abs(x - q) < 84 for q in (*PUERTAS, 5356, 5544)): continue
        x += azar(-14, 14); corta(x); planta(PL[i % 3], x, 62, azar(.94, 1.12))
    P = [{3480: 3330, 5880: 5930}.get(x, x) for x in range(2580, X1, 300)] # el del hospital, corrido para que no tape la entrada; el del Súper Express, tampoco
    for x in P: corta(x); poste(x, 78, 128, any(abs(x - q) < 1 for q in PRENDE))
    for a, b in zip(P, P[1:]):
        if 2800 < a < 3780: continue # frente al hospital van enterrados
        corta(a); cable((a, G - 124, 78), (b, G - 124, 78)); cable((a, G - 117, 80), (b, G - 117, 80), 11)
    # lo que quedó tirado: autos, un micro, contenedores, vallas, bolsas y papeles
    PI = math.pi # la trompa a la izquierda
    for x, z, n, k, g, ro, ca in ((3920, 30, 'chata', None, PI + .05, 1, 0), (4076, 28, 'toro', None, -.3, 1, 0), (4712, 28, 'corola', None, .04, 0, 0), (4880, 26, 'fitito', (150, 178, 160), -.6, 1, 0), (5640, 30, 'furgon', None, PI, 0, 0), (6170, 28, 'bora', None, .08, 1, 0), (6352, 30, 'ciento', None, PI, 0, 1)):
        corta(x); auto(x, z, k, n, roto=bool(ro), giro=g, m=(0, .25, 1, .3), carga=ca)
    vereda_del_hospital()
    con = tex(62, 36, lambda r, d: (r(0, 0, 62, 36, (52, 96, 66)), r(0, 0, 62, 5, (72, 122, 84)), [r(a, 7, 2, 27, (38, 72, 50)) for a in range(6, 62, 12)], r(21, 14, 20, 9, (206, 206, 190)), r(0, 33, 62, 3, (30, 36, 34))))
    for x in (4640,): corta(x); caja(x, G - 38, 62, 36, 18, 42, (52, 96, 66), f=con)
    bol = tex(30, 18, lambda r, d: (d.ellipse((0, 4, 18, 20), fill=(34, 34, 40)), d.ellipse((12, 2, 29, 20), fill=(44, 44, 52)), d.line([(6, 7), (4, 14)], fill=(84, 84, 96)), d.line([(20, 5), (18, 13)], fill=(96, 96, 108))), 0)
    for x, z in ((2440, 40), (3090, 40), (4620, 22), (4724, 16), (5560, 40)): corta(x); planta(bol, x, z, 1.1, (0, .1, 1, 0))
    central(lejos)
    corta(3240); amb = (222, 224, 222)
    def ambul(r, d):
        d.polygon([(0, 70), (0, 6), (4, 2), (104, 2), (124, 8), (134, 34), (150, 40), (152, 70)], fill=amb); d.polygon([(108, 10), (122, 12), (130, 33), (108, 33)], fill=VIDRIO); r(0, 40, 152, 6, ROJO); r(0, 68, 152, 4, (90, 92, 96)); r(70, 12, 1, 56, osc(amb, .7)); r(20, 10, 40, 14, (22, 26, 32)); cruz(r, 80, 14, 5); letrero(r, 'AMBULANCIA', 8, 52, ROJO); [d.pieslice((a - 13, 58, a + 13, 84), 180, 360, fill=(20, 20, 24)) for a in (28, 120)]; r(20, 0, 12, 3, (60, 90, 200)); [r(azar(0, 60), azar(26, 66), azar(3, 9), azar(1, 4), (112, 28, 24)) for _ in range(14)]
    T = tex(152, 72, ambul); panel((3180, G - 80, 34), (152, 0, 0), (0, 72, 0), (0, 0, -1), T, (0, .2, 1, .3)); plano((3180, G - 80, 48), (124, 0, 0), (0, 0, -14), (0, -1, 0), osc(amb, 1.05)); ra = tex(24, 24, lambda r, d: (d.ellipse((0, 0, 23, 23), fill=(28, 28, 32)), d.ellipse((7, 7, 16, 16), fill=(150, 152, 156))), 0); [panel((a - 12, G - 24, 33), (24, 0, 0), (0, 24, 0), (0, 0, -1), ra, (0, 0, 1, .2)) for a in (3208, 3300)]
    val = tex(64, 34, lambda r, d: (r(0, 0, 64, 5, (226, 220, 206)), [r(a, 0, 8, 5, ROJO) for a in range(0, 64, 16)], r(0, 14, 64, 5, (226, 220, 206)), [r(a + 8, 14, 8, 5, ROJO) for a in range(0, 64, 16)], r(4, 0, 3, 34, HIERRO), r(57, 0, 3, 34, HIERRO)), 0)
    for x, z in ((3110, 26), (3860, 26)): corta(x); planta(val, x, z, 1, (0, 0, 1, 0))
    F = [((x, G - 116, 50), 26000) for x in PRENDE if x in P] + [((3500, G - 92, 1150), 60000), *[((3500 + a, G - 60, 150), 13000) for a in (-93, 0, 93)], ((3598, G - 40, 138), 5000)] + [((q, G - 46, 96), 7000) for q in PUERTAS[:2]] + luces_super + [((5356, G - 86, 104), 6000)] + luces
    guarda('calle', [('', (46, 50, 40), F, None, True)], 2048, 2048, lambda k, p: .46 if p[:, 2].min() < 300 else .22, MUESTRAS)

# ---------- el hospital por dentro ----------
def hospital():
    """Por dentro, a la medida de los personajes (45 px): puertas 58, mostrador 27, techo 111. El piso, el techo y los costados siguen hacia la cámara."""
    nuevo(247); CR, AZU, SUC, FO, TE, AL, CE = (196, 194, 176), (112, 150, 150), (120, 104, 84), 84, 72, 111, -250
    def muro(r, d):
        r(0, 0, 240, AL, CR); [r(azar(0, 230), azar(0, 52), azar(8, 34), azar(2, 5), osc(CR, azar(.92, 1.05))) for _ in range(50)]; r(0, 58, 240, 53, AZU); [(r(a, y, 7, 7, osc(AZU, azar(.9, 1.08))), r(a, y, 7, 1, osc(AZU, 1.2))) for y in range(60, AL, 8) for a in range(0, 240, 8)]
        r(0, 57, 240, 2, (90, 104, 104)); r(0, AL - 5, 240, 5, (70, 74, 74)); [r(azar(0, 29) // 1 * 8, 60 + int(azar(0, 5)) * 8, 7, 7, (150, 144, 128)) for _ in range(3)]
        for _ in range(4): x = azar(0, 236); [r(x + azar(-1, 1), i * 4, azar(1, 3), 4, osc(CR, .84)) for i in range(int(azar(3, 12)))]
        r(0, 12, 240, 2, (150, 152, 144)); r(0, 14, 240, 1, (96, 98, 94)); [r(a, 10, 2, 6, (120, 122, 116)) for a in range(20, 240, 60)] # el caño
    MU = [tex(240, AL, muro) for _ in range(2)]
    def suelo(a, b):
        def p(r, d): [(r(x, y, 12, 12, osc(a if (x // 12 + y // 12) % 2 else b, azar(.93, 1.04))), r(x, y, 12, 1, osc(a, .8)), r(x, y, 1, 12, osc(a, .8))) for x in range(0, 240, 12) for y in range(0, 180, 12)]; [r(azar(0, 230), azar(0, 176), azar(3, 18), azar(1, 3), osc(SUC, azar(.8, 1.3))) for _ in range(40)]
        return tex(240, 180, p, .04)
    PI_, PM = suelo((170, 168, 154), (138, 142, 134)), suelo((150, 160, 160), (128, 140, 142)); cie = tex(240, 120, lambda r, d: (r(0, 0, 240, 120, (150, 150, 140)), [r(a, 0, 1, 120, (104, 104, 98)) for a in range(0, 240, 24)], [r(0, a, 240, 1, (104, 104, 98)) for a in range(0, 120, 24)], [r(a, b, 23, 23, (40, 40, 44)) for a, b in ((49, 25), (169, 73))], [r(azar(0, 200), azar(0, 110), 12, 5, (124, 116, 94)) for _ in range(8)]))
    L = tex(200, AL, lambda r, d: (r(0, 0, 200, 58, osc(CR, .9)), r(0, 58, 200, AL - 58, osc(AZU, .86)), [r(0, y, 200, 1, osc(AZU, .7)) for y in range(60, AL, 8)], [r(a, 58, 1, AL - 58, osc(AZU, .7)) for a in range(0, 200, 8)], r(0, 57, 200, 2, (90, 104, 104))))
    def cuarto(x0, x1, T, S, AL=AL, FO=FO, L=L, tubos=True):
        TE = G - AL
        for i, x in enumerate(range(x0, x1, 240)): w = min(240, x1 - x); panel((x, TE, FO), (w, 0, 0), (0, AL, 0), (0, 0, -1), T[i % len(T)], (0, .08, 1, .4), (0, 0, w, AL))
        tile(S, x0, x1, CE + 60, FO, m=(0, .3, 1, .25))
        for x in range(x0, x1, 240):
            w = min(240, x1 - x)
            for z in range(CE, FO, 120): h = min(120, FO - z); cara((x, TE, z), (x + w, TE, z), (x, TE, z + h), (x + w, TE, z + h), (0, 1, 0), cie, (0, 0, 1, .2), (0, 0, w, h))
            [(caja(x + a, TE + 2, 36, 3, z, z + 8, (206, 208, 202)), caja(x + a + 2, TE + 5, 32, 1, z + 2, z + 6, (110, 116, 116))) for a, z in ((60, 10), (180, -40)) if tubos and x + a + 36 < x1] # los tubos, apagados
        for x, h in ((x0, 1), (x1, -1)): costado(L, x, TE, CE, -60, h); costado(L, x, TE, -60, FO, h)
    def chapa(s, x, y, z=83.4, e=1, m=.14): a = largo(s, e) + 10; caja(x - a / 2, y, a, 7 * e + 5, z - 2, z, (40, 74, 116), f=tex(a, 7 * e + 5, lambda r, d: (r(0, 0, a, 7 * e + 5, (40, 74, 116)), letrero(r, s, 5, 3 if e == 1 else 2, (226, 232, 234), e)), .02), m=(m, 0, 1, 0))
    def puerta(x, s=None, doble=False, k=(126, 142, 136), z=83.6, abierta=False):
        w = 50 if doble else 28
        def p(r, d):
            r(0, 0, w, 60, osc(k, .55))
            if abierta: r(3, 3, w - 6, 57, (10, 11, 15)); return
            for a in ((3, w // 2 - 1), (w // 2 + 1, w - 3)) if doble else ((3, w - 3),): b = a[1] - a[0]; r(a[0], 3, b, 57, k); r(a[0], 3, b, 1, osc(k, 1.2)); c = (a[0] + a[1]) / 2; r(c - 4, 11, 8, 14, (34, 42, 48)); r(c - 3, 12, 2, 11, (72, 86, 92)); r(a[0], 50, b, 8, (150, 152, 148)); r(a[1] - 4 if not doble or a[0] < 9 else a[0] + 2, 31, 2, 5, (190, 190, 180))
        panel((x - w / 2, G - 60, z), (w, 0, 0), (0, 60, 0), (0, 0, -1), tex(w, 60, p, .03), (0, .06, 1, .3)); chapa(s, x, G - 95) if s else None
    def silla(x, z, k=(170, 104, 50)): caja(x, G - 13, 13, 2, z, z + 12, k); caja(x, G - 25, 13, 10, z + 11, z + 12.4, osc(k, 1.06)); [caja(a, G - 11, 1.2, 11, b, b + 1.2, HIERRO) for a in (x + .6, x + 11) for b in (z + 1, z + 10)]
    def camilla(x, z, mancha=False):
        sab = tex(50, 16, lambda r, d: (r(0, 0, 50, 16, (196, 200, 192)), [r(azar(0, 46), azar(0, 14), 6, 1, (160, 166, 160)) for _ in range(12)], r(2, 1, 11, 13, (214, 218, 212)), [r(azar(14, 36), azar(0, 11), azar(3, 8), azar(1, 4), (112, 28, 24)) for _ in range(9 if mancha else 0)]))
        caja(x, G - 23, 50, 4, z, z + 18, (196, 200, 192), f=sab, t=sab, fs=(0, 0, 50, 4)); caja(x, G - 19, 50, 1.4, z + 1, z + 17, HIERRO); [(tubo((a, G - 18, b), (a, G - 3, b), .7, HIERRO), caja(a - 1.6, G - 3.4, 3.4, 3.4, b - 1, b + 1, (34, 34, 38))) for a in (x + 4, x + 46) for b in (z + 2, z + 16)]; tubo((x, G - 32, z + 2), (x, G - 19, z + 2), .7, HIERRO); tubo((x, G - 32, z + 2), (x, G - 32, z + 16), .7, HIERRO)
    def suero(x, z): tubo((x, G - 48, z), (x, G - 2, z), .6, ACE); tubo((x - 4, G - 47, z), (x + 4, G - 47, z), .5, ACE); caja(x - 4, G - 2, 8, 1.4, z - 3, z + 3, HIERRO); caja(x + 1.5, G - 46, 4, 8, z - .6, z + .6, (190, 206, 206), m=(.04, .2, 1, 0)); tubo((x + 3.5, G - 38, z), (x + 9, G - 24, z), .3, (190, 200, 200))
    def biombo(x, z): [(caja(x + i * 17, G - 44, 16, 38, z + (i % 2) * 3, z + 1 + (i % 2) * 3, (150, 176, 170), f=una('biombo', lambda: tex(16, 38, lambda r, d: (r(0, 0, 16, 38, (164, 190, 182)), [r(a, 1, 1, 36, (132, 158, 152)) for a in range(2, 16, 3)], r(0, 0, 16, 1, HIERRO))))), tubo((x + i * 17, G - 45, z), (x + i * 17, G, z), .6, HIERRO)) for i in range(3)]
    def ruedas(x, z): RU = una('rueda', lambda: tex(15, 15, lambda r, d: (d.ellipse((0, 0, 14, 14), outline=(40, 42, 46)), d.ellipse((1, 1, 13, 13), outline=(130, 134, 138)), [d.line([(7, 7), (7 + 5 * math.cos(a), 7 + 5 * math.sin(a))], fill=(96, 100, 106)) for a in np.arange(0, 6.2, 1.05)]), 0)); [panel((x, G - 15, b), (15, 0, 0), (0, 15, 0), (0, 0, -1), RU, (0, .2, 1, 0)) for b in (z, z + 13)]; caja(x + 2, G - 16, 14, 2, z + 1, z + 12, (44, 60, 96)); caja(x + 1, G - 30, 2, 15, z + 1, z + 12, (44, 60, 96)); tubo((x - 3, G - 30, z + 1), (x + 2, G - 30, z + 1), .6, HIERRO); caja(x + 17, G - 4, 7, 1.4, z + 2, z + 11, (60, 62, 68))
    ACE = (168, 172, 176)
    def farol(x, y, z): torre(x, z, y - 2, y, 2.4, 3, (60, 62, 60), 6); torre(x, z, y - 8, y - 2, 2, 2, (255, 208, 120), 6, False, None, (1.9, 0, 0, 0)); torre(x, z, y - 10, y - 8, .8, 2.5, (60, 62, 60), 6)
    def reloj(x): panel((x - 7, G - 84, 83.2), (14, 0, 0), (0, 14, 0), (0, 0, -1), tex(14, 14, lambda r, d: (d.ellipse((0, 0, 13, 13), fill=(44, 46, 48)), d.ellipse((1, 1, 12, 12), fill=(226, 224, 210)), [r(6.5 + 4.6 * math.cos(a), 6.5 + 4.6 * math.sin(a), 1, 1, (120, 120, 116)) for a in np.arange(0, 6.28, .5236)], d.line([(7, 7), (9, 7)], fill=(20, 20, 24)), d.line([(7, 7), (3, 6)], fill=(20, 20, 24))), 0), (.1, .1, 1, 0)) # las 2:47
    def papeles(x0, x1, n): T = tex(6, 5, lambda r, d: (r(0, 0, 6, 5, (206, 204, 190)), [r(1, y, 4, 1, (150, 150, 146)) for y in (1, 3)])); [panel((x, G - .4, z + 5), (6, 0, 0), (0, 0, -5), (0, -1, 0), T, (0, 0, 1, 0)) for x, z in ((azar(x0, x1), azar(-60, 72)) for _ in range(n))]
    def arrastre(x0, x1, z0, z1): # lo que dejó algo arrastrado
        w = int(x1 - x0); T = tex(w, 20, lambda r, d: [r(a, 5 + c + 2 * math.sin(a * .021 + c) + azar(-1, 1), azar(3, 10), azar(1, 2), osc((104, 30, 24), azar(.6, 1.1))) for c in (0, 4, 8) for a in range(0, w, 4) if azar(0, 1) < .82], .1); cara((x0, G - .5, z0 + 20), (x1, G - .5, z1 + 20), (x0, G - .5, z0), (x1, G - .5, z1), (0, -1, 0), T, (0, .3, 1, .2))
    def armario(x, w=27, cr=True, k=(176, 180, 176)): caja(x, G - 50, w, 50, 64, 83, k, f=tex(w, 50, lambda r, d: (r(0, 0, w, 50, k), r(0, 0, w, 1, osc(k, 1.2)), r(w // 2, 1, 1, 48, (120, 126, 124)), r(w // 2 - 3, 23, 1, 5, (90, 96, 96)), r(w // 2 + 2, 23, 1, 5, (90, 96, 96)), cruz(r, w // 2 - 4, 7, 3) if cr else [r(3, 6 + i * 3, w // 2 - 6, 1, osc(k, .7)) for i in range(3)])))
    def afiche(x, k, l): panel((x, G - 76, 83.3), (20, 0, 0), (0, 27, 0), (0, 0, -1), tex(20, 27, lambda r, d: (r(0, 0, 20, 27, k), r(2, 2, 16, 10, osc(k, 1.3)), [r(3, 14 + i * 3, azar(8, 15), 1, l) for i in range(4)])), (0, 0, 1, .1))
    # la guardia y el pasillo largo
    grupo('piso'); cuarto(0, 1560, MU, PI_); puerta(70, 'SALIDA', True, (120, 134, 112)); puerta(560, 'CONSULTORIO'); puerta(790, 'RAYOS X'); puerta(1010, 'FARMACIA', False, (112, 136, 156)); puerta(1230, None, True); puerta(1450, 'SUBSUELO', False, (110, 108, 104), abierta=True); [puerta(x) for x in (130, 660, 900, 1130, 1340)]
    mos = tex(140, 27, lambda r, d: (r(0, 0, 140, 27, (150, 112, 74)), r(0, 0, 140, 2, (196, 156, 108)), [r(a, 3, 1, 22, (112, 80, 52)) for a in range(0, 140, 18)], r(0, 24, 140, 3, (80, 60, 44)))); caja(196, G - 27, 140, 27, 42, 60, (150, 112, 74), f=mos, t=liso((188, 184, 170))); caja(222, G - 40, 18, 13, 50, 54, (54, 58, 62)); caja(300, G - 30, 14, 3, 46, 56, (214, 210, 196)); caja(318, G - 32, 9, 5, 46, 54, (190, 186, 176)); farol(272, G - 27, 52); chapa('INFORMES', 265, G - 90, e=2)
    fich = tex(116, 34, lambda r, d: (r(0, 0, 116, 34, (140, 146, 140)), [(r(1 + i * 13, 1 + j * 11, 12, 10, osc((168, 174, 166), azar(.88, 1.08))), r(4 + i * 13, 3 + j * 11, 6, 2, (220, 216, 200)), r(5 + i * 13, 7 + j * 11, 4, 1, (90, 94, 92))) for i in range(9) for j in range(3)]), .02); caja(208, G - 34, 116, 34, 72, 83, (140, 146, 140), f=fich) # el fichero de atrás
    reloj(400); [silla(x, 62) for x in (424, 439, 454, 469, 484)]; [silla(x, 62, (60, 96, 130)) for x in (946, 961, 1156, 1171, 1186)]; camilla(610, 40, True); suero(668, 48); camilla(850, 44); camilla(1290, 38, True); suero(1284, 46); ruedas(520, 60); biombo(1140, 40)
    farol(640, G, 74); farol(1100, G, 66); farol(1380, G, 70); papeles(20, 1540, 60); armario(710); armario(742, 22, False, (120, 136, 140)); armario(1390, 24, False, (150, 146, 130)); [caja(x, G - h, w, h, z, z + 12, (176, 134, 88)) for x, w, h, z in ((1500, 17, 12, 56), (1514, 14, 10, 42), (1502, 13, 9, 26), (356, 14, 10, 62))]
    afiche(158, (180, 178, 160), (80, 90, 110)); afiche(500, (96, 140, 150), (226, 228, 220)); afiche(860, (190, 150, 84), (90, 60, 40)); afiche(1060, (180, 178, 160), (80, 90, 110)); afiche(1180, (96, 140, 150), (226, 228, 220)); caja(1490, G - 44, 12, 18, 80, 83, (150, 60, 50), f=tex(12, 18, lambda r, d: (r(0, 0, 12, 18, (150, 60, 50)), r(2, 2, 8, 14, (52, 60, 66)), r(4, 4, 4, 11, (190, 60, 50)))))
    grupo('silla'); ruedas(1070, 50); grupo('piso') # la que anda sola (scripts/hospital.gd)
    # el subsuelo: un pasillo de servicio, con los caños a la vista, agua en el piso y lo que se arrastró hacia la morgue
    HO = (122, 122, 114); grupo('subsuelo')
    def cemento(r, d):
        r(0, 0, 240, AL, HO); [r(azar(0, 230), azar(0, 100), azar(8, 40), azar(2, 8), osc(HO, azar(.9, 1.06))) for _ in range(50)]; [r(a, 0, 1, AL, osc(HO, .78)) for a in range(0, 240, 80)]; [r(a + q, y, 2, 2, osc(HO, .6)) for a in range(0, 240, 80) for q in (8, 70) for y in (20, 84)]
        for _ in range(9): x = azar(0, 236); [r(x + azar(-1, 1), i * 5, azar(1, 5), 5, osc(HO, .74)) for i in range(int(azar(4, 20)))]
        r(0, AL - 26, 240, 22, (84, 96, 92)); r(0, AL - 26, 240, 1, (112, 126, 120)); r(0, AL - 5, 240, 5, (56, 58, 56)); [r(azar(0, 230), AL - azar(6, 25), azar(4, 14), azar(1, 4), HO) for _ in range(16)] # la pintura, saltada
    LS = tex(200, AL, lambda r, d: (r(0, 0, 200, AL, osc(HO, .86)), r(0, AL - 26, 200, 22, (76, 88, 84)), [r(azar(0, 196), 0, 2, azar(10, 60), osc(HO, .7)) for _ in range(9)]))
    PS = tex(240, 180, lambda r, d: (r(0, 0, 240, 180, (112, 112, 106)), [r(azar(0, 230), azar(0, 176), azar(6, 40), azar(1, 5), osc((112, 112, 106), azar(.8, 1.12))) for _ in range(110)], [r(0, y, 240, 1, (84, 84, 80)) for y in (60, 120)]))
    cuarto(2400, 3240, [tex(240, AL, cemento) for _ in range(2)], PS, L=LS); puerta(2446, 'PLANTA BAJA', False, (110, 108, 104), abierta=True); puerta(2580, 'LAVADERO', False, (120, 116, 104)); puerta(2740, 'CALDERAS', False, (128, 92, 66)); puerta(2890, None, False, (120, 116, 104)); puerta(3186, 'MORGUE', True, (136, 146, 146))
    for y, z, g, k in ((TE + 9, 70, 3.4, (132, 84, 62)), (TE + 17, 76, 2.2, (110, 116, 112)), (TE + 7, 58, 1.6, (150, 146, 134))): tubo((2400, y, z), (3240, y, z), g, k); [torre(x, z, y - g - 1.4, y + g + 1.4, g + 1, g + 1, osc(k, .7), 6) for x in range(2500, 3240, 170)]
    tubo((2660, TE + 9, 70), (2660, G, 70), 2.6, (132, 84, 62)); torre(2660, 64, G - 40, G - 38, 6, 6, (150, 50, 42), 10); tubo((3040, TE + 17, 76), (3040, G, 76), 1.8, (110, 116, 112))
    [plano((x, G - .3, z + w * .3), (w, 0, 0), (0, 0, -w * .3), (0, -1, 0), (52, 62, 64), (0, .9, 1, .1)) for x, z, w in ((2630, 34, 70), (2800, -20, 110), (3010, 40, 80), (3096, -46, 60))] # los charcos
    camilla(2830, 48, True); camilla(2960, 40); ruedas(2700, 54); armario(2516, 26, False, (120, 124, 118)); caja(2772, G - 30, 44, 30, 56, 82, (150, 146, 130), f=tex(44, 30, lambda r, d: (r(0, 0, 44, 30, (150, 146, 130)), [r(a, 0, 1, 30, (110, 106, 96)) for a in range(0, 44, 4)], [r(0, a, 44, 1, (110, 106, 96)) for a in range(0, 30, 4)], r(4, 2, 34, 10, (190, 188, 178))))) # el carro de la ropa
    arrastre(2620, 3010, 8, 20); arrastre(2900, 3190, 24, 50); farol(2560, G, 70); farol(3112, G, 72); papeles(2420, 3180, 16)
    # la morgue: el doble de alta, los nichos vacíos hasta arriba y el piso despejado en el medio. Ahí adentro está el jefe (scripts/conglomerado.gd)
    grupo('morgue'); AM, FM = 178, 150; TM = G - AM; BLA = (150, 160, 158)
    def azulejos(r, d):
        r(0, 0, 240, AM, osc(BLA, .6)); [r(x, y, 11, 11, osc(BLA, azar(.88, 1.06))) or r(x, y, 11, 1, osc(BLA, 1.16)) for y in range(0, AM, 12) for x in range(0, 240, 12) if azar(0, 1) < .96]; r(0, AM - 6, 240, 6, (58, 62, 62))
        for _ in range(12): x = azar(0, 236); [r(x + azar(-1, 1), i * 5, azar(1, 6), 5, osc(BLA, .7)) for i in range(int(azar(5, 26)))]
        for _ in range(3): x, y = azar(0, 200), azar(60, 150); [r(x + azar(-14, 14), y + azar(-10, 14), azar(2, 9), azar(1, 5), osc((96, 30, 26), azar(.6, 1.1))) for _ in range(16)]
    LM = tex(200, AM, lambda r, d: (r(0, 0, 200, AM, osc(BLA, .55)), [r(x, y, 11, 11, osc(BLA, azar(.76, .92))) for y in range(0, AM, 12) for x in range(0, 200, 12)]))
    cuarto(3600, 4640, [tex(240, AM, azulejos) for _ in range(2)], PM, AL=AM, FO=FM, L=LM, tubos=False); COLS = 16; W_ = COLS * 27 + 4
    def cajonera(filas, abiertos):
        def p(r, d):
            r(0, 0, W_, filas * 21 + 4, (112, 122, 124))
            for i in range(COLS):
                for j in range(filas):
                    x, y = 3 + i * 27, 3 + j * 21
                    if (i, j) in abiertos: r(x, y, 25, 19, (54, 60, 64)); r(x + 2, y + 2, 21, 15, (6, 7, 11)); r(x + 2, y + 15, 21, 2, (84, 92, 96)); azar(0, 1) < .5 and [r(x + azar(3, 20), y + 15, 1, azar(4, 12), (96, 28, 24)) for _ in range(3)]
                    else: k = azar(.86, 1.04); r(x, y, 25, 19, osc((150, 158, 160), k)); r(x, y, 25, 1, (190, 196, 198)); r(x, y + 18, 25, 1, (92, 100, 104)); r(x + 19, y + 7, 3, 5, (70, 76, 80)); r(x + 4, y + 4, 8, 4, (206, 204, 190))
        return tex(W_, filas * 21 + 4, p, .03)
    cj = cajonera(6, {(i, j) for i in range(COLS) for j in range(6) if (i * 5 + j * 3) % 11 not in (2, 7)}); X_ = 4120 - W_ / 2; caja(X_, G - 130, W_, 130, 128, 149, (112, 122, 124), f=cj)
    for x, y in ((0, 0), (1, 3), (3, 1), (5, 4), (8, 0), (9, 2), (10, 4), (12, 1), (14, 3), (15, 0)): X = X_ + 3 + x * 27; Y = G - 127 + y * 21; caja(X + 2, Y + 14, 21, 2, 104, 128, (160, 168, 170)); caja(X, Y + 1, 25, 18, 102, 104, (150, 158, 160)) if (x + y) % 3 else None # las que quedaron afuera
    puerta(3660, 'SUBSUELO', True, (136, 146, 146), z=149.6); puerta(4580, 'FARMACIA', True, (112, 136, 156), z=149.6)
    for q in [q for q in GRUPOS['morgue'] if len(q) and q[:, 1].max() < G - 80 and q[:, 2].max() <= 83.5 and q[:, 2].min() > 81]: q[:, 2] += 66 # los carteles, contra esta pared
    def mesa(x, z, caida=False):
        if caida: panel((x, G - 30, z), (52, 24, 0), (6, 6, 0), (0, 0, -1), liso((150, 158, 160)), (0, .4, 1, .2)); [tubo((x + a, G - 26 + a * .4, z + b), (x + a + 14, G - 40 + a * .4, z + b), 1, (120, 128, 132)) for a in (8, 40) for b in (0, 16)]; return
        caja(x, G - 25, 58, 3, z, z + 22, (166, 174, 176), m=(0, .4, 1, .2)); [caja(a, G - 22, 2.4, 22, z + 10, z + 13, (120, 128, 132)) for a in (x + 10, x + 46)]
    mesa(3726, 98); mesa(4470, 100, True); camilla(3770, 116, True); camilla(4396, 118); armario(4500, 25)
    for x in (3860, 4120, 4380): tubo((x, TM, 60), (x, TM + 26, 60), .7, HIERRO); torre(x, 60, TM + 26, TM + 33, 3, 14, (120, 126, 126), 10) # las lámparas de la mesa de autopsias
    [tubo((3600, TM + y, z), (4640, TM + y, z), g, k) for y, z, g, k in ((8, 120, 4, (120, 80, 62)), (16, 132, 2.6, (108, 114, 112)))]; torre(4120, 30, G - .8, G - .2, 13, 13, (50, 54, 56), 12) # y el desagüe
    arrastre(3640, 4010, 6, 20); arrastre(3900, 4200, 40, 26); arrastre(4060, 4420, 10, 40); [plano((x, G - .3, z + w * .3), (w, 0, 0), (0, 0, -w * .3), (0, -1, 0), k, (0, .9, 1, .1)) for x, z, w, k in ((3920, 20, 90, (64, 20, 20)), (4180, -30, 130, (58, 20, 20)), (4300, 44, 70, (44, 54, 56)))]; papeles(3640, 4600, 12); farol(3702, G, 126)
    # la farmacia de abajo: está llena, porque nadie quiso bajar
    grupo('farmacia2'); cuarto(5000, 5360, MU, PI_); puerta(5046, 'MORGUE', True, (136, 146, 146)); MED = [(214, 210, 196), (92, 140, 170), (190, 84, 70), (120, 160, 110), (214, 176, 90)]
    def estante(r, d):
        r(0, 0, 50, 62, (128, 132, 128)); r(1, 1, 48, 60, (44, 48, 50))
        for y in range(12, 63, 12):
            r(1, y, 48, 2, (150, 154, 150)); x = 2
            while x < 45: w, h = azar(3, 7), azar(5, 10); w = min(w, 48 - x); k = elige(MED); r(x, y - h, w, h, k); r(x, y - h, w, 1, osc(k, 1.2)); r(x + 1, y - h / 2, w - 2, 1, osc(k, .7)); x += w + azar(0, 1.4)
    [caja(x, G - 62, 50, 62, 68, 83, (128, 132, 128), f=tex(50, 62, estante)) for x in (5084, 5135, 5186)]; chapa('MEDICAMENTOS', 5160, G - 78)
    he = tex(28, 58, lambda r, d: (r(0, 0, 28, 58, (206, 208, 200)), r(2, 3, 24, 38, (70, 96, 104)), [(r(3, y, 22, 1, (176, 186, 186)), [r(a, y - h, 2, h, elige([(200, 206, 196), (170, 110, 60), (110, 150, 170)])) for a in range(4, 24, 4) for h in (int(azar(3, 7)),)]) for y in (14, 26, 38)], r(2, 43, 24, 13, (186, 188, 180)), r(25, 20, 1, 8, (120, 124, 122)))); caja(5251, G - 58, 28, 58, 66, 82, (206, 208, 200), f=he, m=(.3, .1, 1, .3)); armario(5292, 27)
    caja(5300, G - 27, 50, 27, 40, 60, (150, 112, 74), f=tex(50, 27, lambda r, d: (r(0, 0, 50, 27, (150, 112, 74)), r(0, 0, 50, 2, (190, 150, 100)), [r(3, a, 44, 1, (110, 80, 52)) for a in (9, 18)]))); [caja(x, G - h, 15, h, z, z + 12, (176, 134, 88)) for x, z, h in ((5326, 14, 12), (5312, 24, 20), (5094, 46, 11), (5204, 50, 13), (5222, 44, 10))]; farol(5338, G - 27, 48); papeles(5010, 5350, 8)
    guarda('hospital', [('piso', None, [((272, G - 40, 36), 11000), ((640, G - 10, 60), 9000), ((1100, G - 10, 52), 9000), ((1380, G - 10, 56), 9000), ((70, 100, -40), 6000), ((430, 90, -60), 3500), ((900, 90, -60), 3500)], (1., .68, .34), False), ('silla', None, [], (1., .68, .34), False), ('subsuelo', None, [((2560, G - 10, 56), 8000), ((3112, G - 10, 58), 9000), ((2838, 80, 20), 7000)], (.8, .86, .62), False), ('morgue', None, [((3702, G - 10, 112), 9000), ((4120, 60, 60), 9000), ((3860, 70, 60), 3500), ((4380, 70, 60), 3500), ((4580, G - 70, 130), 4000)], (.52, .84, .8), False), ('farmacia2', None, [((5338, G - 38, 34), 11000), ((5265, G - 42, 50), 6000), ((5130, 90, -40), 3500)], (1., .74, .44), False)], 2048, 1024, lambda k, p: .6, MUESTRAS, ("silla",), {'silla': (1080, G, 56)})

if __name__ == '__main__': {'campamento': campamento, 'calle': calle, 'hospital': hospital}[sys.argv[1]]()
