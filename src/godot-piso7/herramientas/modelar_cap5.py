"""Los tres lugares del Cap. 5: el campamento médico en la cancha del Gambarte (y la carpa de los enfermos por dentro), la calle hasta el
Hospital Central (y la que sigue para el Centro) y el hospital por dentro. Escribe datos/NOMBRE.malla.bin y .grupos.json, arte/atlas-NOMBRE.png,
arte/luz-NOMBRE.png y modelos/NOMBRE.blend.
   MUESTRAS=48 python herramientas/modelar_cap5.py campamento | calle | hospital      después: aligera.py y armar_malla.gd -- NOMBRE
   MUESTRAS=0 deja la luz como está: sirve si solo cambiaron los dibujos, no las formas.
Una persona mide unos 46 y un auto unos 112. Todo lo que se juega va en z = 0; las x son las de scripts/campamento.gd, calle.gd y hospital.gd."""
import os, sys
from formas import *
from camioneta import camioneta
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
    r(296, 163, 96, 73, (30, 30, 34)); [r(302 + i * 22, 168, 18, 68, (60, 66, 74)) for i in range(4)]; [r(302 + i * 22, 168, 18, 2, ORO) for i in range(4)]; r(290, 157, 108, 6, osc(GR, .6)); letrero(r, 'GOMEZ', 330, 166, ORO) # la entrada de siempre, con las hojas trabadas
    r(134, 164, 44, 72, (26, 22, 22)); r(138, 168, 36, 68, (10, 10, 12)); d.polygon([(138, 168), (150, 172), (150, 232), (138, 236)], fill=(92, 96, 98)); r(140, 194, 6, 2, (150, 152, 150)); cartel(r, 'SERVICIO', 128, 150, 56, 11, (46, 52, 58), (210, 206, 190))
    [r(x, 166, 38, 26, (40, 46, 54)) for x in (30, 76, 214, 430, 474)]; [r(x + a, 166, 1, 26, (20, 20, 24)) for x in (30, 76, 214, 430, 474) for a in range(0, 38, 5)]
def auto(x, z, k, cruz_roja=False, roto=False, m=(0, .25, 1, .3), giro=0., rural=False, largo_=112):
    """Un sedán de los de acá, de costado: 112 de largo. giro: mirándolo desde arriba."""
    c, s = math.cos(giro), math.sin(giro); W, L = 21, largo_ / 2; q = lambda a, y, b: (x + a * c - b * s, G - y, z + a * s + b * c); N = lambda a, b: (a * c - b * s, 0, a * s + b * c)
    o, vi, goma, crom = osc(k, .62), VIDRIO, (28, 28, 32), (176, 178, 182); ga = L * .62
    def lado(r, d):
        w, h = int(L * 2), 42; al = lambda *p: [(w - 1 - a, y) for a, y in p] # la trompa va a la derecha
        d.polygon(al((2, 34), (0, 26), (4, 19), (32, 16), (47, 2), (84 if not rural else 104, 1), (98 if not rural else 109, 15), (w - 2, 18), (w - 1, 34)), fill=k); d.polygon(al((38, 15), (49, 4), (64, 4), (64, 15)), fill=vi); d.polygon(al((67, 15), (67, 4), (82, 4), (92 if not rural else 82, 15)), fill=vi)
        if rural: d.polygon(al((85, 15), (85, 4), (102, 4), (106, 15)), fill=vi)
        d.line(al((44, 13), (50, 5)), fill=osc(vi, 1.7)); d.line(al((69, 12), (72, 5)), fill=osc(vi, 1.5)); r(4, 19, w - 6, 1, osc(k, 1.25)); r(2, 28, w - 4, 1, crom); r(1, 33, w - 2, 3, o); [r(a, 16, 1, 17, o) for a in (w - 38, w - 66, w - 94)]; [r(a, 20, 5, 1, o) for a in (w - 64, w - 92)]
        r(w - 4, 20, 4, 4, (236, 226, 180)); r(0, 20, 3, 5, (176, 40, 36)); r(w - 5, 29, 5, 3, crom); r(0, 29, 5, 3, crom)
        for a in (L - ga, L + ga): d.pieslice((a - 11, 21, a + 11, 43), 180, 360, fill=(20, 20, 24))
        if cruz_roja: r(44, 18, 15, 14, (232, 232, 226)); cruz(r, 46, 20, 3.5)
        if roto: [d.line([(w - azar(2, 26), azar(18, 32)), (w - azar(2, 30), azar(18, 32))], fill=osc(k, azar(.4, .8)), width=2) for _ in range(9)]; r(w - 5, 19, 5, 7, (24, 22, 24)); d.line([(58, 4), (52, 13), (60, 14)], fill=(200, 210, 214))
    T = tex(L * 2, 42, lado, .03)
    for b, n in ((-W, -1), (W, 1)): cara(q(-L, 42, b), q(L, 42, b), q(-L, 0, b), q(L, 0, b), N(0, n), T, m)
    pf = [(-L + 1, 8), (-L + 1, 23), (-L + 32, 26), (-L + 47, 40), (-L + (84 if not rural else 104), 41), (-L + (98 if not rural else 109), 27), (L - 1, 24), (L - 1, 8)]; ks = [o, k, vi, k, vi, k, o]; pf = [(-a, y) for a, y in pf[::-1]]
    for (a, y0), (b, y1), kk in zip(pf, pf[1:], ks): # el techo, el capó, los vidrios de adelante y atrás
        u = np.array([b - a, y1 - y0], float); u /= np.linalg.norm(u); n = (-u[1] * c, -u[0], -u[1] * s); cara(q(a, y0, W), q(b, y1, W), q(a, y0, -W), q(b, y1, -W), n, liso(kk), m, (0, 0, 16, 16))
    rueda = tex(18, 18, lambda r, d: (d.ellipse((0, 0, 17, 17), fill=goma), d.ellipse((5, 5, 12, 12), fill=crom), d.ellipse((7, 7, 10, 10), fill=(70, 72, 78))), 0)
    for a in (-ga, ga):
        for b, n in ((-W - .6, -1), (W + .6, 1)): cara(q(a - 9, 18, b), q(a + 9, 18, b), q(a - 9, 0, b), q(a + 9, 0, b), N(0, n), rueda, (0, 0, 1, .2))
        cara(q(a - 7, 9, W), q(a + 7, 9, W), q(a - 7, 9, -W), q(a + 7, 9, -W), (0, -1, 0), liso(goma), (0, 0, 1, 0))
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
    def cerca_(d, q): franja(d, q, (3280, 124), (3330, 124), (3290, 440), (3230, 440)); franja(d, q, (3700, 124), (3760, 124), (3830, 440), (3770, 440))
    def fondo_(d, q):
        franja(d, q, (3230, 440), (3290, 440), (3270, 560), (3200, 560)); franja(d, q, (3770, 440), (3830, 440), (3960, 1150), (3900, 1150)); franja(d, q, (3640, 640), (4500, 620), (4500, 668), (3640, 690)); franja(d, q, (2500, 1110), (4500, 1110), (4500, 1240), (2500, 1240), k=(74, 76, 82))
        franja(d, q, (2760, 480), (3230, 480), (3230, 930), (2760, 930), k=HO_); a, b = q(2776, 914), q(3214, 496); d.rectangle((*a, *b), outline=(236, 236, 230), width=2); RO = (190, 60, 74)
        franja(d, q, (2860, 640), (3130, 640), (3130, 770), (2860, 770), k=RO); franja(d, q, (2945, 540), (3045, 540), (3045, 870), (2945, 870), k=RO)
        for x0, x1, z0, z1 in ((2966, 2978, 640, 770), (3012, 3024, 640, 770), (2966, 3024, 694, 716)): franja(d, q, (x0, z0), (x1, z0), (x1, z1), (x0, z1), k=(240, 238, 232))
        for r0, k in ((150, CE), (112, (206, 200, 188)), (100, (40, 62, 70)), (26, (150, 146, 138))): d.ellipse((*q(4160 - r0, 830 + r0), *q(4160 + r0, 830 - r0)), fill=k)
    panel((3060, G - 3, 440), (1080, 0, 0), (0, 0, -316), (0, -1, 0), suelo(675, 198, 1.6, 3060, 440, cerca_), (0, 0, 1, .2)); panel((2500, G - 2.6, 1240), (2000, 0, 0), (0, 0, -800), (0, -1, 0), suelo(690, 276, 2.9, 2500, 1240, fondo_), (0, 0, 1, .15))
    for x0, w in ((1500, 1000), (4500, 1100)): plano((x0, G + .5, 2000), (w, 0, 0), (0, 0, -1380), (0, -1, 0), osc(PA, .7))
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
    # el murete de la vereda, con su reja baja, y la entrada: dos pilares con farol y el cartel de la guardia
    for x0, x1 in ((3066, 3376), (3624, 4134)):
        caja(x0, G - 17, x1 - x0, 14, 122, 130, TR, m=mate); [plano((x0, G - 17 - h, 126), (x1 - x0, 0, 0), (0, 1.4, 0), (0, 0, -1), (44, 48, 56)) for h in (9, 19)]; [caja(x, G - 38, 2.4, 21, 125, 127, (44, 48, 56)) for x in np.arange(x0 + 2, x1, 44)]
    for x in (3378, 3608): caja(x, G - 38, 14, 35, 118, 132, TR, m=mate); caja(x - 1.5, G - 41, 17, 3, 116, 134, osc(TR, 1.12)); caja(x + 3, G - 50, 8, 9, 121, 129, LUZ, m=(1.1, 0, 0, 0))
    s = 'GUARDIA'; w = largo(s) + 10; caja(3630, G - 54, w * 1.35, 15, 116, 119, ROJO, f=tex(w, 11, lambda r, d: (r(0, 0, w, 11, ROJO), letrero(r, s, 5, 2, (244, 240, 230))), .01), m=(.7, 0, 1, 0)); [caja(x, G - 39, 2, 36, 117, 119, (70, 74, 80)) for x in (3636, 3630 + w * 1.35 - 8)]

# ---------- la calle ----------
def calle():
    nuevo(1861); PUERTAS = (1892, 2092, 2744, 4340, 4506); X0, X1 = -500, 6300; corta = lambda x: grupo(f'afuera{int((x - X0) // 480)}'); ASF, VER, HO = (74, 76, 82), (150, 142, 130), (150, 146, 138); PRENDE = (180, 900, 1500, 2100, 3000, 3330, 4100, 4760, 5480, 5580)
    def asfalto(r, d):
        r(0, 0, 480, 150, ASF); [r(azar(0, 470), azar(0, 148), azar(4, 26), azar(1, 3), osc(ASF, azar(.86, 1.12))) for _ in range(420)]; [r(a, 72, 46, 3, (196, 190, 168)) for a in range(20, 480, 96)]
        for _ in range(6): # grietas y parches
            x, y = azar(0, 460), azar(8, 140); [r(x + i * 3, y + math.sin(i * azar(.6, 1.4)) * 3, 4, 1, (48, 50, 56)) for i in range(int(azar(6, 18)))]
        for _ in range(3): x, y = azar(0, 420), azar(6, 120); r(x, y, azar(24, 52), azar(10, 20), osc(ASF, .82))
        [r(azar(0, 470), azar(0, 148), 5, 2, elige([(196, 188, 170), (122, 96, 62), (92, 104, 58)])) for _ in range(26)]
    AS = [tex(480, 150, asfalto) for _ in range(2)]
    cuneta = tex(480, 20, lambda r, d: (r(0, 0, 480, 20, HO), r(0, 0, 480, 2, osc(HO, 1.15)), r(0, 3, 480, 13, (40, 44, 44)), [r(azar(0, 470), azar(5, 14), azar(5, 20), 1, (84, 98, 100)) for _ in range(40)], [r(azar(0, 470), azar(4, 14), 4, 2, (112, 88, 54)) for _ in range(40)], r(0, 16, 480, 4, osc(HO, 1.1)), [r(a, 0, 40, 20, HO) for a in (90, 330)], [r(a, 0, 1, 20, osc(HO, .7)) for a in (90, 130, 330, 370)]))
    vereda = tex(480, 54, lambda r, d: (r(0, 0, 480, 54, VER), [r(a, 0, 1, 54, osc(VER, .8)) for a in range(0, 480, 18)], [r(0, a, 480, 1, osc(VER, .8)) for a in range(0, 54, 18)], [r(azar(0, 470), azar(0, 50), azar(4, 18), 2, osc(VER, azar(.78, 1.1))) for _ in range(90)], [r(a, 6, 22, 14, (78, 66, 50)) for a in range(30, 480, 96)]))
    for i, x in enumerate(range(X0, X1, 480)):
        corta(x)
        w = min(480, X1 - x); s = (0, 0, w, 150)
        for z, T in ((-146, AS[i % 2]), (4, AS[(i + 1) % 2])): panel((x, G, z + (150 if z < 0 else 46)), (w, 0, 0), (0, 0, -(150 if z < 0 else 46)), (0, -1, 0), T, (0, .12, 1, .3), s if z < 0 else (0, 80, w, 46))
        panel((x, G, -146), (w, 0, 0), (0, 0, -60), (0, -1, 0), AS[(i + 1) % 2], (0, .12, 1, .3), (0, 0, w, 60)) # se ve donde baja la cámara
        panel((x, G - 1, 70), (w, 0, 0), (0, 0, -20), (0, -1, 0), cuneta, (0, .25, 1, .3), (0, 0, w, 20)); panel((x, G - 3, 50), (w, 0, 0), (0, 3, 0), (0, 0, -1), cuneta, (0, 0, 1, .3), (0, 0, w, 2)); panel((x, G - 3, 124), (w, 0, 0), (0, 0, -54), (0, -1, 0), vereda, (0, 0, 1, .3), (0, 0, w, 54))
    MUROS = [(196, 176, 148), (170, 130, 100), (206, 198, 184), (158, 160, 156), (186, 154, 110), (142, 96, 78), (134, 148, 144), (178, 150, 142)]
    def frente(w, h, k, cartelon, tinta, persiana=True, pisos=1):
        """El frente de una casa o un negocio: zócalo, persianas o vidriera, el cartel, las ventanas de arriba con su reja, la cornisa y las manchas."""
        def p(r, d):
            r(0, 0, w, h, k); [r(azar(0, w), azar(0, h), azar(6, 30), azar(2, 7), osc(k, azar(.92, 1.05))) for _ in range(w * h // 420)]; r(0, 0, w, 4, osc(k, 1.2)); r(0, 4, w, 2, osc(k, .6)); r(0, h - 12, w, 12, osc(k, .55)); y = h - 72; PE = elige([(104, 110, 116), (72, 92, 112), (112, 92, 72), (82, 100, 82)])
            n = max(1, w // 92); a0 = (w - n * 84) / 2
            for i in range(n):
                x = a0 + i * 84 + 4
                if i == n - 1 and n > 1: r(x + 20, y + 12, 34, 60, (78, 54, 38)); r(x + 23, y + 16, 12, 22, osc((78, 54, 38), .7)); r(x + 39, y + 16, 12, 22, osc((78, 54, 38), .7)); r(x + 49, y + 44, 2, 5, (200, 170, 90)); r(x + 18, y + 10, 38, 2, osc(k, .6)); continue
                r(x - 2, y - 2, 80, 74, osc(k, .6)); r(x, y, 76, 72, PE if persiana else (30, 38, 48)); [(r(x, y + j, 76, 1, osc(PE, .68)), r(x, y + j + 1, 76, 1, osc(PE, 1.16))) for j in range(3, 72, 5) if persiana]
                if not persiana: d.polygon([(x + 8, y), (x + 26, y), (x + 4, y + 72), (x, y + 72), (x, y + 30)], fill=(56, 70, 84)); [d.line([(x + 44, y + 34), (x + 44 + math.cos(q) * 22, y + 34 + math.sin(q) * 24)], fill=(130, 150, 160)) for q in np.arange(0, 6.2, .8)]
                if persiana and R_() < .5: [r(x + azar(6, 50), y + azar(20, 60), azar(6, 20), 2, elige([(180, 50, 50), (60, 110, 160), (214, 208, 196)])) for _ in range(7)]
            for _ in range(w // 26): x = azar(0, w); [r(x + azar(-1, 1), 6 + i * 4, azar(1, 4), 4, osc(k, .82)) for i in range(int(azar(3, 14)))]
            if cartelon: cartel(r, cartelon, 6, y - 24, w - 12, 19, tinta, (238, 232, 214), 2 if largo(cartelon, 2) < w - 20 else 1)
            for q in range(pisos):
                yy = y - 78 - q * 62
                if yy < 6: break
                for i in range(max(1, w // 58)): x = (w - max(1, w // 58) * 58) / 2 + i * 58 + 14; r(x - 3, yy - 3, 36, 46, osc(k, 1.16)); r(x, yy, 30, 40, (34, 42, 54)); r(x, yy, 30, int(azar(0, 34)), (128, 118, 100)); r(x + 14, yy, 2, 40, osc(k, .8)); r(x - 5, yy + 43, 40, 3, osc(k, .7)); [r(x + a, yy + 24, 1, 19, (30, 30, 34)) for a in range(0, 31, 5)]; r(x, yy + 24, 31, 1, (30, 30, 34))
        return tex(w, h, p, .05)
    R_ = lambda: azar(0, 1)
    NEG = [('KIOSCO', (150, 46, 42)), ('PANADERIA', (170, 112, 40)), ('GOMERIA', (44, 60, 96)), ('FERRETERIA', (40, 96, 66)), ('VERDULERIA', (58, 104, 48)), ('LIBRERIA', (104, 52, 98)), ('CERRAJERIA', (148, 100, 36)), ('TALLER', (70, 74, 82)), ('DESPENSA', (36, 92, 104)), ('BICICLETAS', (160, 60, 44)), (None, None), (None, None)]
    FR = [(w, h, frente(w, h, MUROS[i % 8], *NEG[i % 12], persiana=i % 4 != 2, pisos=2 if h > 180 else 1)) for i, (w, h) in enumerate(((184, 104), (196, 172), (170, 110), (188, 176), (178, 112), (200, 168), (172, 106), (186, 226), (176, 170), (180, 108), (96, 100), (184, 230)))]
    MED = tex(150, 230, lambda r, d: (r(0, 0, 150, 230, (142, 118, 98)), [(r(a, y, 13, 5, osc((142, 118, 98), azar(.84, 1.1)))) for y in range(0, 230, 6) for a in range(-(y // 6 % 2) * 7, 150, 14)]))
    losa = tex(200, 90, lambda r, d: (r(0, 0, 200, 90, (112, 108, 102)), [r(azar(0, 180), azar(0, 86), azar(8, 40), 3, osc((112, 108, 102), azar(.8, 1.15))) for _ in range(40)]))
    def fila(a, b, z=124, orden=None):
        x = a; i = 0
        while x < b - 60:
            w, h, T = FR[(orden[i % len(orden)] if orden else int(azar(0, 12)))]; i += 1; w = min(w, b - x); corta(x); panel((x, G - h - 3, z), (w, 0, 0), (0, h, 0), (0, 0, -1), T, (0, 0, 1, .5), (0, 0, w, h)); panel((x, G - h - 3, z + 90), (w, 0, 0), (0, 0, -90), (0, -1, 0), losa, (0, 0, 1, .2), (0, 0, w, 90))
            for q, s in ((x, -1), (x + w, 1)): panel((q, G - h - 3, z + (90 if s < 0 else 0)), (0, 0, -90 if s < 0 else 90), (0, h, 0), (s, 0, 0), MED, (0, 0, 1, .3), (0, 0, 90, h))
            x += w
    # los negocios a los que se puede entrar (por dentro, modelar_negocios.py): la puerta abierta con luz adentro y la vidriera con lo que venden
    def local(x, w, h, k, nombre, tinta, px, vende, e=2):
        corta(x); y = h - 74; a = int(px - x - 24); LUZ = (232, 168, 92)
        def p(r, d):
            r(0, 0, w, h, k); [r(azar(0, w), azar(0, h), azar(6, 30), azar(2, 7), osc(k, azar(.92, 1.05))) for _ in range(w * h // 420)]; r(0, 0, w, 4, osc(k, 1.25)); r(0, 4, w, 2, osc(k, .6)); r(0, h - 12, w, 12, osc(k, .5)); r(a - 4, y - 4, 56, 78, osc(k, .5))
            for i in range(w // 26): q = azar(0, w); [r(q + azar(-1, 1), 6 + j * 4, azar(1, 4), 4, osc(k, .82)) for j in range(int(azar(3, 10)))]
            for x0, x1 in ((8, a - 10), (a + 58, w - 8)):
                if x1 - x0 < 30: continue
                q = x1 - x0; r(x0 - 3, y - 3, q + 6, 62, osc(k, .5)); r(x0, y, q, 56, (58, 48, 40)); r(x0, y, q, 20, (74, 60, 46)); vende(r, d, x0, y, q, 56); [d.line([(x0 + c, y + 55), (x0 + c + 20, y)], fill=(112, 112, 108)) for c in range(8, q - 22, 46)]
            r(4, y - 30, w - 8, 23, osc(tinta, .6)); r(5, y - 29, w - 10, 21, tinta); r(5, y - 29, w - 10, 1, osc(tinta, 1.5)); letrero(r, nombre, (w - largo(nombre, e)) // 2, y - 29 + (21 - 7 * e) // 2 + 1, (240, 232, 210), e)
            for i in range((w - 10) // 58) if h > 130 else (): q = 12 + i * 58; r(q - 3, 12, 36, 34, osc(k, 1.16)); r(q, 15, 30, 28, (34, 42, 54)); r(q, 15, 30, int(azar(4, 22)), (128, 118, 100)); r(q + 14, 15, 2, 28, osc(k, .8))
        panel((x, G - h - 3, 124), (w, 0, 0), (0, h, 0), (0, 0, -1), tex(w, h, p, .05), (0, .08, 1, .5)); panel((x, G - h - 3, 214), (w, 0, 0), (0, 0, -90), (0, -1, 0), losa, (0, 0, 1, .2), (0, 0, w, 90))
        for q, s in ((x, -1), (x + w, 1)): panel((q, G - h - 3, 124 + (90 if s < 0 else 0)), (0, 0, -90 if s < 0 else 90), (0, h, 0), (s, 0, 0), MED, (0, 0, 1, .3), (0, 0, 90, h))
        def vano(r, d): [r(0, i * 7, 48, 7, osc(LUZ, .5 + .5 * math.sin(math.pi * min(1, (i + 2) / 11)))) for i in range(11)]; d.polygon([(0, 0), (9, 6), (9, 66), (0, 74)], fill=(92, 60, 40)); r(9, 52, 39, 2, osc(LUZ, .5)); r(30, 26, 14, 26, osc(LUZ, .45)); r(32, 29, 10, 6, osc(LUZ, .8)); r(20, 40, 8, 12, osc(LUZ, .55)); d.polygon([(0, 74), (9, 62), (48, 62), (48, 74)], fill=osc(LUZ, .7))
        panel((px - 24, G - 77, 123.4), (48, 0, 0), (0, 74, 0), (0, 0, -1), tex(48, 74, vano, .03), (.62, 0, 1, 0)); hoja = tex(18, 78, lambda r, d: (r(0, 0, 18, 78, osc(tinta, .7)), r(3, 5, 12, 40, (92, 104, 112)), r(3, 52, 12, 20, osc(tinta, .5))), .02); cara((px - 24, G - 81, 123), (px - 36, G - 81, 110), (px - 24, G - 3, 123), (px - 36, G - 3, 110), (0, 0, -1), hoja, (0, .1, 1, .2))
        plano((px - 34, G - 3.4, 123), (68, 0, 0), (0, 0, -34), (0, -1, 0), (190, 140, 84), (.16, 0, 1, .2))
    def aguja(r, d, x, y, n, k): d.ellipse((x - n, y - n, x + n, y + n), fill=k); d.ellipse((x - n + 1, y - n + 1, x + n - 1, y + n - 1), fill=(232, 226, 204)); d.line([(x, y), (x + n * .5, y + n * .06)], fill=(24, 22, 26)); d.line([(x, y), (x - n * .7, y + n * .15)], fill=(24, 22, 26)) # las 2:47
    COLG = [(200, 60, 48), (232, 178, 62), (60, 108, 170), (226, 222, 206), (84, 140, 80), (190, 92, 150)]
    v_reloj = lambda r, d, x, y, w, h: [aguja(r, d, x + 12 + i * 21, y + 14 + (i * 7) % 11 + j * 25, 7 + (i + j) % 3, elige([(196, 160, 84), (150, 60, 46), (120, 126, 134)])) for i in range((w - 8) // 21) for j in range(2)]
    v_ferre = lambda r, d, x, y, w, h: ([(r(x + 8 + i * 14, y + 6, 2, 20, (138, 96, 56)), r(x + 5 + i * 14, y + 6, 8, 4, (160, 166, 172))) for i in range((w - 10) // 14)], [(r(x + 5 + i * 17, y + 40, 12, 15, elige(COLG)), r(x + 5 + i * 17, y + 39, 12, 2, (176, 180, 184))) for i in range((w - 8) // 17)])
    v_kiosco = lambda r, d, x, y, w, h: [r(x + 4 + i * 9, y + 14 + j * 18 - q, 7, q, elige(COLG)) for i in range((w - 6) // 9) for j in range(3) for q in (int(azar(6, 13)),)]
    v_tele = lambda r, d, x, y, w, h: [(r(x + 5 + i * 32, y + 8 + j * 26, 27, 20, (92, 62, 40)), r(x + 7 + i * 32, y + 10 + j * 26, 18, 16, (40, 48, 56)), r(x + 27 + i * 32, y + 11 + j * 26, 3, 2, (176, 178, 182))) for i in range((w - 4) // 32) for j in range(2)]
    v_foto = lambda r, d, x, y, w, h: [(r(x + 5 + i * 22, y + 6 + j * 26, 17, 21, (214, 206, 190)), r(x + 7 + i * 22, y + 8 + j * 26, 13, 17, elige([(112, 134, 156), (150, 130, 104), (92, 112, 92)])), d.ellipse((x + 11 + i * 22, y + 12 + j * 26, x + 16 + i * 22, y + 17 + j * 26), fill=(214, 172, 140)), r(x + 10 + i * 22, y + 18 + j * 26, 7, 7, elige(COLG))) for i in range((w - 4) // 22) for j in range(2)]
    local(1860, 196, 172, (206, 198, 184), 'RELOJERIA', (60, 36, 30), PUERTAS[0], v_reloj); local(2056, 184, 104, (186, 154, 110), 'FERRETERIA', (40, 96, 66), PUERTAS[1], v_ferre); local(2620, 170, 112, (196, 176, 148), 'KIOSCO', (150, 46, 42), PUERTAS[2], v_kiosco)
    local(4300, 176, 172, (158, 160, 156), 'AUDIO TV', (34, 66, 142), PUERTAS[3], v_tele); local(4476, 178, 110, (178, 150, 142), 'FOTO', (150, 52, 70), PUERTAS[4], v_foto)
    # las manzanas, y entre una y otra la calle que se va para el fondo
    fila(X0, 560, orden=(2, 7, 0, 5, 9, 1)); fila(760, 1660, orden=(3, 6, 11, 4, 8)); fila(2240, 2620, orden=(9, 5)); fila(2790, 2860, orden=(2,)); fila(4654, 5000, orden=(3, 4)); fila(5720, 6300, orden=(5, 3, 11))
    # el edificio Gómez, en su esquina: el de los Caps. 3 y 4, igual que en el Centro del Cap. 6
    GOM, antes = 5200, R.bit_generator.state; corta(GOM); panel((GOM, G - 239, 124), (520, 0, 0), (0, 236, 0), (0, 0, -1), tex(520, 236, gomez, .035), (0, .06, 1, .5), (0, 0, 520, 236)); panel((GOM, G - 239, 214), (520, 0, 0), (0, 0, -90), (0, -1, 0), losa, (0, 0, 1, .2), (0, 0, 200, 90))
    for q, s in ((GOM, -1), (GOM + 520, 1)): panel((q, G - 239, 124 + (90 if s < 0 else 0)), (0, 0, -90 if s < 0 else 90), (0, 236, 0), (s, 0, 0), MED, (0, 0, 1, .3), (0, 0, 90, 230))
    caja(GOM + 152, G - 92, 9, 5, 118, 124, (255, 214, 140), m=(1.5, 0, 0, 0)); R.bit_generator.state = antes # lo demás de la calle sale igual que siempre
    lejos = tex(300, 190, lambda r, d: [(r(a, 190 - h, w, h, k), [r(a + 3 + i * 9, 190 - h + 5 + j * 11, 5, 6, elige([(40, 48, 62), (40, 48, 62), (70, 78, 90)])) for i in range(int((w - 4) // 9)) for j in range(int((h - 6) // 11))]) for a, w, h, k in ((0, 62, 96, (104, 98, 96)), (58, 40, 142, (118, 112, 108)), (96, 70, 78, (92, 84, 80)), (160, 52, 170, (110, 108, 112)), (208, 48, 90, (96, 90, 86)), (252, 48, 126, (120, 110, 100)))], .04)
    for x0, x1 in ((560, 760), (1660, 1860), (2860, 3060), (4140, 4300), (5000, 5200)): # la bocacalle
        corta(x0); w = x1 - x0; T = AS[0]; panel((x0, G - .6, 620), (w, 0, 0), (0, 0, -550), (0, -1, 0), T, (0, .1, 1, .2), (0, 0, w, 150))
        if x0 not in (2860, 4140): panel((x0 - 60, G - 190, 900), (300, 0, 0), (0, 190, 0), (0, 0, -1), lejos, (0, 0, 1, .2))
        [r_ for r_ in ()]; senda = tex(w, 26, lambda r, d: [r(a, 0, 11, 26, (190, 186, 172)) for a in range(6, w, 24)], .1); panel((x0, G - 1.2, 122), (w, 0, 0), (0, 0, -26), (0, -1, 0), senda, (0, 0, 1, .2))
        for s, a in ((1, x0), (-1, x1)):
            if a in (3060, 4140): continue # el jardín del hospital está abierto
            for i in range(3): h = (110, 150, 96)[i]; panel((a, G - h, 214 + i * 130 if s > 0 else 344 + i * 130), (0, 0, 130 * s), (0, h, 0), (s, 0, 0), MED, (0, 0, 1, .3), (0, 0, 130, h))
    # la arboleda de las acequias, los postes y los cables
    AR = [copa(150, 170, k) for k in ((62, 88, 44), (74, 92, 42), (54, 80, 48))] + [copa(120, 150, (112, 92, 46))]
    for i, x in enumerate(np.arange(X0 + 40, X1, 128)):
        if any(a - 34 < x < b + 34 for a, b in ((560, 760), (1660, 1860), (2860, 3060), (3000, 4140), (4140, 4300), (5000, 5200))) or azar(0, 1) < .12 or any(abs(x - q) < 84 for q in (*PUERTAS, 5356, 5544)): continue
        x += azar(-14, 14); corta(x); planta(AR[int(azar(0, 4))], x, 60, azar(.92, 1.14))
    P = [3330 if x == 3480 else x for x in range(-420, X1, 300)] # el del hospital, corrido para que no tape la entrada
    for x in P: corta(x); poste(x, 78, 128, any(abs(x - q) < 1 for q in PRENDE))
    for a, b in zip(P, P[1:]):
        if 3000 < a < 3780: continue # frente al hospital van enterrados
        corta(a); cable((a, G - 124, 78), (b, G - 124, 78)); cable((a, G - 117, 80), (b, G - 117, 80), 11)
    # lo que quedó tirado: autos, un colectivo cruzado, contenedores, vallas, bolsas y papeles
    for x, z, k, g in ((-260, 28, (168, 60, 52), .06), (420, 30, (70, 92, 132), 0), (980, 26, (196, 194, 184), -.09), (4060, 28, (116, 44, 42), -.3), (4700, 28, (186, 190, 194), .04), (4880, 26, (54, 88, 78), -.6), (5640, 30, (150, 150, 146), 0), (5760, 27, (84, 62, 104), .08)): corta(x); auto(x, z, k, roto=azar(0, 1) < .6, giro=g)
    corta(1240); COL = (196, 60, 46)
    def bondi(r, d): r(0, 0, 300, 82, COL); r(0, 0, 300, 5, osc(COL, 1.3)); r(0, 50, 300, 7, (232, 226, 210)); [(r(a, 12, 34, 28, VIDRIO), d.polygon([(a + 6, 12), (a + 16, 12), (a + 6, 40), (a, 40), (a, 28)], fill=osc(VIDRIO, 1.5))) for a in range(42, 260, 39)]; [(r(a, 10, 26, 66, (48, 56, 66)), r(a + 12, 10, 2, 66, osc(COL, .6))) for a in (8, 160, 268)]; cartel(r, 'CENTRO', 200, 1, 52, 9, (24, 24, 26), (240, 190, 70)); [d.pieslice((a - 17, 64, a + 17, 98), 180, 360, fill=(20, 20, 24)) for a in (62, 236)]; r(0, 78, 300, 4, osc(COL, .5)); [r(azar(0, 290), azar(54, 78), azar(4, 26), 1, osc(COL, .7)) for _ in range(30)]
    bo = tex(300, 82, bondi)
    for x, z in ((2172, 22),): corta(x); panel((x, G - 94, z), (300, 0, 0), (0, 82, 0), (0, 0, -1), bo, (0, .2, 1, .3)); panel((x, G - 94, z + 24), (300, 0, 0), (0, 0, -24), (0, -1, 0), losa, (0, 0, 1, .2), (0, 0, 200, 24)); costado(tex(24, 82, lambda r, d: (r(0, 0, 24, 82, osc(COL, .8)), r(2, 12, 20, 30, VIDRIO))), x, G - 94, z, z + 24, -1); costado(tex(24, 82, lambda r, d: (r(0, 0, 24, 82, osc(COL, .8)), r(2, 12, 20, 30, VIDRIO))), x + 300, G - 94, z, z + 24, 1)
    ru = tex(30, 30, lambda r, d: (d.ellipse((0, 0, 29, 29), fill=(26, 26, 30)), d.ellipse((9, 9, 20, 20), fill=(140, 142, 148))), 0)
    for a in (2234, 2408): panel((a - 15, G - 30, 21.4), (30, 0, 0), (0, 30, 0), (0, 0, -1), ru, (0, 0, 1, .2))
    con = tex(74, 44, lambda r, d: (r(0, 0, 74, 44, (52, 96, 66)), r(0, 0, 74, 6, (72, 122, 84)), [r(a, 8, 2, 34, (38, 72, 50)) for a in range(8, 74, 14)], r(26, 18, 22, 10, (206, 206, 190)), r(0, 41, 74, 3, (30, 36, 34))))
    for x in (820, 2540, 4640): corta(x); caja(x, G - 46, 74, 44, 18, 46, (52, 96, 66), f=con)
    bol = tex(30, 18, lambda r, d: (d.ellipse((0, 4, 18, 20), fill=(34, 34, 40)), d.ellipse((12, 2, 29, 20), fill=(44, 44, 52)), d.line([(6, 7), (4, 14)], fill=(84, 84, 96)), d.line([(20, 5), (18, 13)], fill=(96, 96, 108))), 0)
    for x, z in ((800, 14), (902, 24), (1420, 40), (2520, 16), (2626, 20), (3090, 40), (4620, 22), (4724, 16), (5560, 40)): corta(x); planta(bol, x, z, 1.1, (0, .1, 1, 0))
    # contra el que chocan, a la entrada de la segunda manzana: el árbol torcido
    corta(1330); planta(copa(150, 170, (62, 88, 44)), 1352, 12, 1.12)
    central(lejos)
    corta(3240); amb = (222, 224, 222)
    def ambul(r, d):
        d.polygon([(0, 70), (0, 6), (4, 2), (104, 2), (124, 8), (134, 34), (150, 40), (152, 70)], fill=amb); d.polygon([(108, 10), (122, 12), (130, 33), (108, 33)], fill=VIDRIO); r(0, 40, 152, 6, ROJO); r(0, 68, 152, 4, (90, 92, 96)); r(70, 12, 1, 56, osc(amb, .7)); r(20, 10, 40, 14, (22, 26, 32)); cruz(r, 80, 14, 5); letrero(r, 'AMBULANCIA', 8, 52, ROJO); [d.pieslice((a - 13, 58, a + 13, 84), 180, 360, fill=(20, 20, 24)) for a in (28, 120)]; r(20, 0, 12, 3, (60, 90, 200)); [r(azar(0, 60), azar(26, 66), azar(3, 9), azar(1, 4), (112, 28, 24)) for _ in range(14)]
    T = tex(152, 72, ambul); panel((3180, G - 80, 34), (152, 0, 0), (0, 72, 0), (0, 0, -1), T, (0, .2, 1, .3)); plano((3180, G - 80, 48), (124, 0, 0), (0, 0, -14), (0, -1, 0), osc(amb, 1.05)); ra = tex(24, 24, lambda r, d: (d.ellipse((0, 0, 23, 23), fill=(28, 28, 32)), d.ellipse((7, 7, 16, 16), fill=(150, 152, 156))), 0); [panel((a - 12, G - 24, 33), (24, 0, 0), (0, 24, 0), (0, 0, -1), ra, (0, 0, 1, .2)) for a in (3208, 3300)]
    val = tex(64, 34, lambda r, d: (r(0, 0, 64, 5, (226, 220, 206)), [r(a, 0, 8, 5, ROJO) for a in range(0, 64, 16)], r(0, 14, 64, 5, (226, 220, 206)), [r(a + 8, 14, 8, 5, ROJO) for a in range(0, 64, 16)], r(4, 0, 3, 34, HIERRO), r(57, 0, 3, 34, HIERRO)), 0)
    for x, z in ((3110, 26), (3386, 30), (3622, 28), (3700, 34), (3830, 26)): corta(x); planta(val, x, z, 1, (0, 0, 1, 0))
    # la torre de una iglesia, lejos, para donde queda el Centro
    corta(5700); igl = tex(90, 200, lambda r, d: (r(24, 50, 42, 150, (150, 134, 116)), d.polygon([(24, 50), (45, 6), (66, 50)], fill=(104, 88, 80)), r(44, 0, 2, 10, (190, 170, 120)), r(41, 3, 8, 2, (190, 170, 120)), r(36, 64, 18, 26, (30, 30, 38)), r(40, 70, 10, 12, (120, 96, 50)), [r(24, y, 42, 2, (120, 106, 92)) for y in (56, 96, 140)], r(0, 130, 90, 70, (128, 116, 102)))); panel((5960, G - 330, 700), (150, 0, 0), (0, 330, 0), (0, 0, -1), igl, (0, 0, 1, .2))
    MOV = {**camioneta(300, 6, 'auto'), **camioneta(1284, 10, 'chocado', rota=True, giro=-.05)}
    F = [((x, G - 116, 50), 26000) for x in PRENDE if x in P] + [((3500, G - 92, 1150), 60000), ((3385, G - 55, 112), 9000), ((3615, G - 55, 112), 9000)] + [((q, G - 46, 96), 7000) for q in PUERTAS] + [((5356, G - 86, 104), 6000)]
    guarda('calle', [('', (46, 50, 40), F, None, True)], 2048, 2048, lambda k, p: .34 if p[:, 2].min() < 300 else .16, MUESTRAS, tuple(MOV), MOV)

# ---------- el hospital por dentro ----------
def hospital():
    nuevo(247); CR, AZU, SUC = (196, 194, 176), (112, 150, 150), (120, 104, 84)
    def muro(r, d):
        r(0, 0, 240, 150, CR); [r(azar(0, 230), azar(0, 80), azar(8, 40), azar(2, 6), osc(CR, azar(.92, 1.05))) for _ in range(60)]; r(0, 66, 240, 84, AZU)
        for y in range(66, 150, 12):
            for a in range(0, 240, 12): r(a, y, 11, 11, osc(AZU, azar(.9, 1.08))); r(a, y, 11, 1, osc(AZU, 1.2))
        r(0, 64, 240, 3, (90, 104, 104)); r(0, 144, 240, 6, (70, 74, 74)); [r(azar(0, 236), azar(68, 140), 11, 11, (150, 144, 128)) for _ in range(2)]
        for _ in range(4): x = azar(0, 236); [r(x + azar(-1, 1), i * 4, azar(1, 4), 4, osc(CR, .84)) for i in range(int(azar(4, 15)))]
    MU = [tex(240, 150, muro) for _ in range(2)]
    def suelo(a, b):
        def p(r, d): [(r(x, y, 20, 20, osc(a if (x // 20 + y // 20) % 2 else b, azar(.93, 1.04))), r(x, y, 20, 1, osc(a, .8)), r(x, y, 1, 20, osc(a, .8))) for x in range(0, 240, 20) for y in range(0, 200, 20)]; [r(azar(0, 230), azar(0, 196), azar(3, 22), azar(1, 3), osc(SUC, azar(.8, 1.3))) for _ in range(40)]
        return tex(240, 200, p, .04)
    PI_, PM = suelo((170, 168, 154), (138, 142, 134)), suelo((150, 160, 160), (128, 140, 142))
    cie = tex(240, 200, lambda r, d: (r(0, 0, 240, 200, (150, 150, 140)), [r(a, 0, 1, 200, (104, 104, 98)) for a in range(0, 240, 40)], [r(0, a, 240, 1, (104, 104, 98)) for a in range(0, 200, 40)], [r(a, b, 39, 39, (40, 40, 44)) for a, b in ((81, 41), (161, 121))], [r(azar(0, 200), azar(0, 190), 14, 6, (124, 116, 94)) for _ in range(9)]))
    def cuarto(x0, x1, T, S):
        for i, x in enumerate(range(x0, x1, 240)): w = min(240, x1 - x); panel((x, 33, 84), (w, 0, 0), (0, 150, 0), (0, 0, -1), T[i % len(T)], (0, .08, 1, .4), (0, 0, w, 150))
        tile(S, x0, x1, -116, 84, m=(0, .3, 1, .25)); [cara((x, 38, -116), (min(x + 240, x1), 38, -116), (x, 38, 84), (min(x + 240, x1), 38, 84), (0, 1, 0), cie, (0, 0, 1, .2), (0, 0, min(240, x1 - x), 200)) for x in range(x0, x1, 240)]
        L = tex(200, 150, lambda r, d: (r(0, 0, 200, 66, osc(CR, .9)), r(0, 66, 200, 84, osc(AZU, .86)), [r(0, y, 200, 1, osc(AZU, .7)) for y in range(66, 150, 12)], [r(a, 66, 1, 84, osc(AZU, .7)) for a in range(0, 200, 12)], r(0, 64, 200, 3, (90, 104, 104)))); costado(L, x0, 33, -116, 84, 1); costado(L, x1, 33, -116, 84, -1)
    def puerta(x, s=None, doble=False, k=(126, 142, 136), z=83.6, abierta=False):
        w = 84 if doble else 48
        def p(r, d):
            r(0, 0, w, 104, osc(k, .55))
            if abierta: r(4, 4, w - 8, 100, (10, 11, 15)); return
            for a in ((4, w // 2 - 1), (w // 2 + 1, w - 4)) if doble else ((4, w - 4),): r(a[0], 4, a[1] - a[0], 100, k); r(a[0], 4, a[1] - a[0], 2, osc(k, 1.2)); c = (a[0] + a[1]) / 2; r(c - 7, 18, 14, 24, (34, 42, 48)); r(c - 6, 19, 4, 20, (72, 86, 92)); r(a[0], 88, a[1] - a[0], 14, (150, 152, 148)); r(a[1] - 6 if not doble or a[0] > 9 else a[1] - 5, 54, 3, 8, (190, 190, 180))
        panel((x - w / 2, G - 104, z), (w, 0, 0), (0, 104, 0), (0, 0, -1), tex(w, 104, p, .03), (0, .06, 1, .3))
        if s: a = largo(s) + 10; caja(x - a / 2, G - 121, a, 13, z - 2.4, z, (40, 74, 116), f=tex(a, 13, lambda r, d: (r(0, 0, a, 13, (40, 74, 116)), letrero(r, s, 5, 3, (226, 232, 234))), .02), m=(.14, 0, 1, 0))
    def silla(x, z): caja(x, G - 17, 20, 2.4, z, z + 18, (170, 104, 50)); caja(x, G - 38, 20, 17, z + 16, z + 18, (180, 112, 54)); [caja(a, G - 15, 1.6, 15, b, b + 1.6, HIERRO) for a in (x + 1, x + 17) for b in (z + 1, z + 15)]
    def camilla(x, z, mancha=False):
        sab = tex(74, 14, lambda r, d: (r(0, 0, 74, 14, (196, 200, 192)), [r(azar(0, 70), azar(0, 12), 9, 1, (160, 166, 160)) for _ in range(12)], [r(azar(18, 48), azar(1, 10), azar(4, 11), azar(2, 4), (112, 28, 24)) for _ in range(9 if mancha else 0)]))
        caja(x, G - 31, 74, 6, z, z + 28, (196, 200, 192), f=sab, t=sab, fs=(0, 0, 74, 6)); caja(x, G - 25, 74, 2, z + 1, z + 27, HIERRO); [(tubo((a, G - 23, b), (a, G - 4, b), 1, HIERRO), caja(a - 2.4, G - 5, 5, 5, b - 1, b + 1, (34, 34, 38))) for a in (x + 6, x + 68) for b in (z + 3, z + 25)]; tubo((x, G - 46, z + 2), (x, G - 25, z + 2), 1, HIERRO); tubo((x, G - 46, z + 2), (x, G - 46, z + 26), 1, HIERRO)
    def farol(x, y, z): torre(x, z, y - 3, y, 3.6, 4.4, (60, 62, 60), 6); torre(x, z, y - 13, y - 3, 3, 3, (255, 208, 120), 6, False, None, (1.9, 0, 0, 0)); torre(x, z, y - 17, y - 13, 1.4, 3.8, (60, 62, 60), 6)
    def reloj(x): panel((x - 11, 52, 83.2), (22, 0, 0), (0, 22, 0), (0, 0, -1), tex(22, 22, lambda r, d: (d.ellipse((0, 0, 21, 21), fill=(44, 46, 48)), d.ellipse((2, 2, 19, 19), fill=(226, 224, 210)), d.line([(11, 11), (15, 13)], fill=(20, 20, 24), width=2), d.line([(11, 11), (4, 13)], fill=(20, 20, 24)), [r(11 + 7.5 * math.cos(a), 11 + 7.5 * math.sin(a), 1, 1, (60, 60, 60)) for a in np.arange(0, 6.28, .5236)]), 0), (.1, .1, 1, 0)) # las 2:47
    def papeles(x0, x1, n): T = tex(9, 7, lambda r, d: (r(0, 0, 9, 7, (206, 204, 190)), [r(1, y, 6, 1, (150, 150, 146)) for y in (1, 3, 5)])); [panel((x, G - .4, z + 7), (9, 0, 0), (0, 0, -7), (0, -1, 0), T, (0, 0, 1, 0)) for x, z in ((azar(x0, x1), azar(-40, 70)) for _ in range(n))]
    def arrastre(x0, x1, z0, z1): # lo que dejó algo arrastrado
        w = int(x1 - x0); T = tex(w, 30, lambda r, d: [r(a, 8 + c + 3 * math.sin(a * .021 + c) + azar(-1, 1), azar(3, 12), azar(1, 3), osc((104, 30, 24), azar(.6, 1.1))) for c in (0, 5, 11) for a in range(0, w, 4) if azar(0, 1) < .82], .1); cara((x0, G - .5, z0 + 30), (x1, G - .5, z1 + 30), (x0, G - .5, z0), (x1, G - .5, z1), (0, -1, 0), T, (0, .3, 1, .2))
    # la guardia y el pasillo largo
    grupo('piso'); cuarto(0, 1560, MU, PI_); puerta(70, 'SALIDA', True, (120, 134, 112)); puerta(560, 'CONSULTORIO'); puerta(790, 'RAYOS X'); puerta(1010, 'FARMACIA', False, (112, 136, 156)); puerta(1230, None, True); puerta(1450, 'SUBSUELO', False, (110, 108, 104), abierta=True)
    mos = tex(150, 40, lambda r, d: (r(0, 0, 150, 40, (150, 112, 74)), r(0, 0, 150, 3, (196, 156, 108)), [r(a, 5, 1, 33, (112, 80, 52)) for a in range(0, 150, 25)], r(0, 36, 150, 4, (80, 60, 44)))); caja(190, G - 40, 150, 40, 46, 72, (150, 112, 74), f=mos, t=liso((188, 184, 170))); caja(214, G - 60, 30, 20, 60, 64, (54, 58, 62)); caja(300, G - 44, 22, 4, 52, 66, (214, 210, 196)); farol(272, G - 40, 56)
    s = 'INFORMES'; a = largo(s, 2) + 14; caja(265 - a / 2, 46, a, 19, 80, 83, (40, 74, 116), f=tex(a, 19, lambda r, d: (r(0, 0, a, 19, (40, 74, 116)), letrero(r, s, 7, 3, (226, 232, 234), 2)), .02), m=(.14, 0, 1, 0)); reloj(400)
    [silla(x, 58) for x in (400, 424, 448, 472)]; camilla(610, 40, True); camilla(860, 46); camilla(1290, 38, True); farol(640, G, 74); farol(1100, G, 66); farol(1380, G, 70); papeles(20, 1540, 46)
    caja(700, G - 74, 46, 74, 60, 83, (176, 180, 176), f=tex(46, 74, lambda r, d: (r(0, 0, 46, 74, (176, 180, 176)), r(22, 0, 2, 74, (120, 126, 124)), r(18, 34, 3, 7, (90, 96, 96)), r(25, 34, 3, 7, (90, 96, 96)), cruz(r, 17, 12, 4)))) # el armario
    def afiche(x, k, l): panel((x, 62, 83.3), (32, 0, 0), (0, 42, 0), (0, 0, -1), tex(32, 42, lambda r, d: (r(0, 0, 32, 42, k), r(3, 3, 26, 15, osc(k, 1.3)), [r(4, 22 + i * 5, azar(14, 24), 2, l) for i in range(4)])), (0, 0, 1, .1))
    afiche(130, (180, 178, 160), (80, 90, 110)); afiche(500, (96, 140, 150), (226, 228, 220)); afiche(900, (190, 150, 84), (90, 60, 40)); afiche(1140, (180, 178, 160), (80, 90, 110)); caja(1160, G - 12, 34, 12, 40, 60, (70, 98, 146)); caja(1500, G - 70, 26, 70, 62, 83, (150, 60, 50), f=tex(26, 70, lambda r, d: (r(0, 0, 26, 70, (150, 60, 50)), r(4, 6, 18, 34, (52, 60, 66)), r(8, 12, 10, 24, (176, 60, 50)))))
    # la farmacia: estanterías saqueadas
    grupo('farmacia'); cuarto(1800, 2160, MU, PI_); puerta(1846, 'SALIDA', False, (112, 136, 156))
    def estante(r, d):
        r(0, 0, 90, 96, (128, 132, 128)); r(3, 3, 84, 90, (44, 48, 50))
        for y in (24, 48, 72): r(3, y, 84, 3, (150, 154, 150)); x = 5
        for y in (3, 27, 51, 75):
            x = azar(5, 24)
            while x < 78: w, h = azar(5, 13), azar(7, 17); k = elige([(214, 210, 196), (92, 140, 170), (190, 84, 70), (120, 160, 110), (214, 176, 90)]); (r(x, y + 21 - h, w, h, k), r(x, y + 21 - h, w, 2, osc(k, 1.2)), r(x + 1, y + 21 - h / 2, w - 2, 2, osc(k, .7))) if azar(0, 1) < .55 else 0; x += w + azar(1, 9)
    ES = [tex(90, 96, estante) for _ in range(3)]
    for i, x in enumerate((1890, 1986)): caja(x, G - 96, 90, 96, 62, 83, (128, 132, 128), f=ES[i])
    caja(2090, G - 34, 60, 34, 46, 76, (150, 112, 74), f=tex(60, 34, lambda r, d: (r(0, 0, 60, 34, (150, 112, 74)), r(0, 0, 60, 2, (190, 150, 100)), [r(4, a, 52, 1, (110, 80, 52)) for a in (11, 22)]))); farol(2136, G - 34, 56); papeles(1810, 2150, 14)
    # el subsuelo: la morgue. Las cajoneras abiertas y vacías, la mesa de acero, la heladera, y lo que se arrastró hacia la escalera
    grupo('morgue'); cuarto(2400, 3240, MU[:1], PM); puerta(2446, 'PLANTA BAJA', False, (110, 108, 104), abierta=True)
    def cajonera(abiertos):
        def p(r, d):
            r(0, 0, 240, 108, (138, 146, 148))
            for i in range(5):
                for j in range(3):
                    x, y = 4 + i * 47, 4 + j * 34
                    if (i, j) in abiertos: r(x, y, 43, 31, (60, 66, 70)); r(x + 3, y + 3, 37, 25, (8, 9, 13)); r(x + 3, y + 25, 37, 3, (90, 98, 102))
                    else: r(x, y, 43, 31, (166, 174, 176)); r(x, y, 43, 2, (200, 206, 208)); r(x, y + 29, 43, 2, (104, 112, 116)); r(x + 32, y + 12, 6, 8, (80, 86, 90)); r(x + 6, y + 6, 14, 7, (214, 212, 198))
        return tex(240, 108, p, .03)
    caja(2520, G - 108, 240, 108, 70, 83, (138, 146, 148), f=cajonera({(i, j) for i in range(5) for j in range(3) if (i * 3 + j) % 7 not in (3,)}))
    for x, y in ((2524, 0), (2571, 34), (2665, 0), (2712, 68)): caja(x + 4, G - 104 + y + 24, 35, 3, 26, 70, (170, 178, 180)); caja(x + 2, G - 104 + y + 2, 39, 29, 24, 26, (166, 174, 176)) if y < 60 else None # las que quedaron afuera
    caja(2800, G - 32, 96, 4, 40, 72, (176, 184, 186), m=(0, .4, 1, .2)); [caja(a, G - 28, 4, 28, 54, 58, (130, 138, 142)) for a in (2822, 2870)]
    he = tex(50, 88, lambda r, d: (r(0, 0, 50, 88, (206, 208, 200)), r(3, 4, 44, 54, (70, 96, 104)), [(r(5, y, 40, 2, (176, 186, 186)), [r(a, y - 8, 4, 8, elige([(200, 206, 196), (170, 110, 60), (110, 150, 170)])) for a in range(8, 42, 7)]) for y in (20, 36, 52)], r(3, 62, 44, 22, (186, 188, 180)), r(42, 28, 3, 12, (120, 124, 122)))); caja(2930, G - 88, 50, 88, 58, 82, (206, 208, 200), f=he, m=(.18, .1, 1, .3))
    # la escalera de servicio: sube
    esc = tex(120, 150, lambda r, d: (r(0, 0, 120, 150, (10, 11, 16)), [(r(8 + i * 9, 138 - i * 12, 112 - i * 9, 12, osc((120, 124, 122), 1 - i * .085)), r(8 + i * 9, 138 - i * 12, 112 - i * 9, 2, osc((170, 172, 166), 1 - i * .085)), r(8 + i * 9 + 12, 139 - i * 12, 26, 11, osc((96, 30, 26), 1 - i * .08))) for i in range(11)], r(0, 0, 5, 150, (90, 104, 104))), .04)
    panel((3100, 33, 83.4), (120, 0, 0), (0, 150, 0), (0, 0, -1), esc, (0, .05, 1, .3)); s = 'TERRAZA'; a = largo(s) + 12; caja(3096 - a, 70, a, 13, 81, 83.4, (40, 74, 116), f=tex(a, 13, lambda r, d: (r(0, 0, a, 13, (40, 74, 116)), letrero(r, s, 6, 3, (226, 232, 234))), .02), m=(.2, 0, 1, 0))
    arrastre(2540, 2960, 6, 14); arrastre(2700, 3130, 24, 44); farol(2790, G, 60); farol(3010, G, 72); papeles(2420, 3080, 12)
    guarda('hospital', [('piso', None, [((272, G - 52, 40), 15000), ((640, G - 14, 56), 13000), ((1100, G - 14, 48), 13000), ((1380, G - 14, 52), 13000), ((70, 90, -40), 8000)], (1., .68, .34), False), ('farmacia', None, [((2136, G - 46, 40), 15000)], (1., .68, .34), False), ('morgue', None, [((2790, G - 14, 42), 13000), ((3010, G - 14, 52), 11000), ((2955, G - 60, 40), 9000)], (.62, .86, .74), False)], 2048, 1024, lambda k, p: .42, MUESTRAS)

if __name__ == '__main__': {'campamento': campamento, 'calle': calle, 'hospital': hospital}[sys.argv[1]]()
