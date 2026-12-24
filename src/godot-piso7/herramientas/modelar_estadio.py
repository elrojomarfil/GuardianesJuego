"""El estadio Feliciano Gambarte y la Ciudad alrededor: adonde se llega en el vuelo al norte (Cap. 2). Sale de las fotos que mandó Cris: la platea
con TOMBA en las butacas y los palcos arriba, la popular con la banda GODOY CRUZ, el tanque de agua, las piletas y las canchas del club, y detrás
las casas bajas de techo blanco y las calles arboladas, hasta el pie de la cordillera. Adelante corre la Costanera, una mano a cada lado del canal
Cacique Guaymallén: se vuela a lo largo de ella, dobla antes del club y reaparece del otro lado, por atrás de la popular de la banda.
Escribe datos/gambarte.malla.bin, gambarte.grupos.json, arte/atlas-gambarte.png, arte/luz-gambarte.png y modelos/gambarte.blend.
   MUESTRAS=64 python herramientas/modelar_estadio.py          después: aligera.py y armar_malla.gd -- gambarte
   MUESTRAS=0 deja la luz como está: sirve si solo cambiaron los dibujos, no las formas.
x = 0 es donde empieza la cancha (Vuelo._estadio()); y hacia abajo, con el suelo en 200; z hacia el fondo. La avioneta vuela en z = 0:
entre z = -60 y z = 20 no va nada más alto que un auto; en la cancha, solo los arcos y los conos."""
import json, math, os
import bpy
import numpy as np
from comun import D
import horno
from PIL import Image, ImageDraw

MUESTRAS = int(os.environ.get('MUESTRAS', 64)); LADO, LW, LH = 2048, 2048, 1536
G = 200.; X0 = -1742.; ANCHO = 820. # dónde empieza la Ciudad (scripts/vuelo.gd: CIUDAD) y cuánto mide el estadio
LUNA = (46, 46, 34) # hacia dónde va la luz cuando se llega, ya de mañana (Vuelo._sol)
R = np.random.default_rng(1921)
AZ, AZ2, CEL, BL, HOR, CESP = (38, 72, 190), (24, 48, 138), (66, 116, 196), (240, 243, 248), (158, 156, 152), (64, 112, 50)
azar = lambda a, b: float(R.uniform(a, b)); elige = lambda l: l[int(R.integers(len(l)))]
osc = lambda k, f: tuple(int(max(0, min(255, v * f))) for v in k)

# ---------- las texturas ----------
AT = np.zeros((LADO, LADO, 4), 'u1'); _lugar = [1, 1, 0]
def tex(w, h, pinta, grano=.05):
    """Reserva un pedazo del atlas y lo pinta: pinta(r, d), con r(x, y, w, h, color) y el lápiz de Pillow."""
    w, h = max(1, round(w)), max(1, round(h)); im = Image.new('RGBA', (w, h)); d = ImageDraw.Draw(im)
    pinta(lambda x, y, a, b, k: d.rectangle((round(x), round(y), round(x) + max(1, round(a)) - 1, round(y) + max(1, round(b)) - 1), fill=tuple(k)), d)
    a = np.array(im).astype(float); a[..., :3] = np.clip(a[..., :3] * (1 + (R.random((h, w, 1)) - .5) * grano * 2 - (R.random((h, w, 1)) < .04) * grano * 1.5), 0, 255)
    x, y, alto = _lugar
    if x + w + 2 > LADO: x, y, alto = 1, y + alto + 2, 0
    assert y + h + 2 < LADO, 'atlas lleno'
    AT[y - 1:y + h + 1, x - 1:x + w + 1] = np.pad(a, ((1, 1), (1, 1), (0, 0)), 'edge').astype('u1'); _lugar[:] = [x + w + 2, y, max(alto, h)]; return (x, y, w, h)
_liso = {}
def liso(k): k = tuple(int(v) for v in k); _liso.setdefault(k, None); _liso[k] = _liso[k] or tex(16, 16, lambda r, d: r(0, 0, 16, 16, k), .06); return _liso[k]
LETRAS = {k: v.split() for k, v in {'A': '01110 10001 10001 11111 10001 10001 10001', 'B': '11110 10001 10001 11110 10001 10001 11110', 'C': '01111 10000 10000 10000 10000 10000 01111', 'D': '11110 10001 10001 10001 10001 10001 11110', 'E': '11111 10000 10000 11110 10000 10000 11111',
    'F': '11111 10000 10000 11110 10000 10000 10000', 'G': '01111 10000 10000 10011 10001 10001 01111', 'H': '10001 10001 10001 11111 10001 10001 10001', 'I': '111 010 010 010 010 010 111', 'K': '10001 10010 10100 11000 10100 10010 10001', 'L': '10000 10000 10000 10000 10000 10000 11111', 'M': '10001 11011 10101 10101 10001 10001 10001',
    'N': '10001 11001 10101 10011 10001 10001 10001', 'O': '01110 10001 10001 10001 10001 10001 01110', 'P': '11110 10001 10001 11110 10000 10000 10000', 'Q': '01110 10001 10001 10001 10101 10010 01101', 'R': '11110 10001 10001 11110 10100 10010 10001', 'S': '01111 10000 10000 01110 00001 00001 11110', 'T': '11111 00100 00100 00100 00100 00100 00100',
    'U': '10001 10001 10001 10001 10001 10001 01110', 'V': '10001 10001 10001 10001 10001 01010 00100', 'Y': '10001 10001 01010 00100 00100 00100 00100', 'Z': '11111 00001 00010 00100 01000 10000 11111', ' ': '000 000 000 000 000 000 000'}.items()}
def letrero(r, s, x, y, k, e=1, ey=None):
    ey = ey or e
    for c in s:
        for j, f in enumerate(LETRAS[c]):
            for i, b in enumerate(f):
                if b == '1': r(x + i * e, y + j * ey, e, ey, k)
        x += (len(LETRAS[c][0]) + 1) * e
largo = lambda s, e=1: sum(len(LETRAS[c][0]) + 1 for c in s) * e - e

# ---------- las formas: cuadriláteros de 6 vértices x 12 números, como los que exporta el juego ----------
GRUPOS = {}; _g = ['']
def grupo(n): _g[0] = n
def cara(A, B, C, Dd, n, T, m=(0, 0, 1, 1), sub=None):
    """A y B arriba (izquierda y derecha), C y Dd abajo. T: textura; sub: el recorte que se usa."""
    x, y, w, h = T; s = sub or (0, 0, w, h); q = lambda p, a, b: [*p, x + s[0] + s[2] * a, y + s[1] + s[3] * b, *n, *m]
    a, b, c, d = q(A, 0, 0), q(B, 1, 0), q(C, 0, 1), q(Dd, 1, 1); GRUPOS.setdefault(_g[0], []).append(np.array([a, b, c, b, d, c], 'f'))
def panel(p, u, v, n, T, m=(0, 0, 1, 1), sub=None):
    p, u, v = map(np.array, (p, u, v)); cara(p, p + u, p + v, p + u + v, n, T, m, sub)
def plano(p, u, v, n, k, m=(0, 0, 1, 1)): panel(p, u, v, n, liso(k), m, (0, 0, min(16, np.linalg.norm(u)), min(16, np.linalg.norm(v))))
def caja(x, y, w, h, z0, z1, k=(120, 120, 120), f=None, t=None, s=None, m=(0, 0, 1, .5), fs=None, ss=None, ts=None):
    """f, t, s: textura del frente, la tapa y los costados (si no, el color k); fs, ss, ts: qué recorte."""
    d = z1 - z0
    panel((x, y, z0), (w, 0, 0), (0, h, 0), (0, 0, -1), f, m, fs) if f else plano((x, y, z0), (w, 0, 0), (0, h, 0), (0, 0, -1), k, m)
    panel((x, y, z1), (w, 0, 0), (0, 0, -d), (0, -1, 0), t, m, ts) if t else plano((x, y, z1), (w, 0, 0), (0, 0, -d), (0, -1, 0), osc(k, 1.1), m)
    for p, u, n in (((x, y, z1), (0, 0, -d), (-1, 0, 0)), ((x + w, y, z0), (0, 0, d), (1, 0, 0))): panel(p, u, (0, h, 0), n, s, m, ss) if s else plano(p, u, (0, h, 0), n, osc(k, .94), m)
def torre(x, z, y0, y1, r0, r1, k, n=8, tapa=True, T=None, m=(0, 0, 1, .5)):
    P = lambda i, r, y: (x + math.cos(i / n * math.tau) * r, y, z + math.sin(i / n * math.tau) * r); T = T or liso(k)
    for i in range(n):
        a = (i + .5) / n * math.tau; w = T[2] / n; cara(P(i, r0, y0), P(i + 1, r0, y0), P(i, r1, y1), P(i + 1, r1, y1), (math.cos(a), 0, math.sin(a)), T, m, (i * w, 0, w, T[3]))
        if tapa and i % 2 == 0: cara(P(i, r0, y0), P(i + 1, r0, y0), (x, y0, z), P(i + 2, r0, y0), (0, -1, 0), T, m, (0, 0, 4, 2))

# ---------- las tribunas ----------
def corridas(linea):
    """Por cada punto de la línea de abajo, para dónde sube la tribuna (la normal, abierta en las esquinas)."""
    P = np.array(linea, float); t = np.diff(P, axis=0); t /= np.linalg.norm(t, axis=1)[:, None]; n = np.stack([-t[:, 1], t[:, 0]], 1); v = [n[0]]
    for a, b in zip(n, n[1:]): s = a + b; v.append(s / (s @ a))
    v.append(n[-1]); s = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]); return P, np.array(v), n, s
def tribuna(linea, filas, desde, color, atras=None, corona=0, puntas=(1, 1), butacas=False):
    """filas: [(sube, entra)]; desde: alto del murito de abajo; color(s, fila) → color de la butaca. La fila None es un pasillo. Con butacas se marca cada una; sin, son escalones pintados."""
    P, N, nn, S = corridas(linea); L = int(S[-1]); F = len(filas); y = G - desde; e = 0.
    def pinta(r, d):
        for i in range(F):
            for x in range(L):
                c = color(x, i); esc = c == 'esc'
                if c is None: r(x, i * 8, 1, 8, HOR); continue
                if esc: r(x, i * 8, 1, 3, (206, 208, 210)); r(x, i * 8 + 3, 1, 3, (232, 234, 236)); r(x, i * 8 + 6, 1, 2, (176, 178, 184)); continue
                cl = sum(c) > 500; r(x, i * 8, 1, 5, osc(c, .84 if cl else .62) if butacas and x % 4 == 3 else c); r(x, i * 8, 1, 1, osc(c, 1.18)); r(x, i * 8 + 5, 1, 3, osc(c, .86 if cl else .66))
    T = tex(L, F * 8, pinta, .06); muro = tex(L, 8, lambda r, d: (r(0, 0, L, 8, BL), r(0, 6, L, 2, osc(BL, .74)), [r(a, 1, 26, 5, AZ) for a in range(8, L, 62)]))
    pt = lambda i, e, y: (P[i][0] + N[i][0] * e, y, P[i][1] + N[i][1] * e)
    for i in range(len(P) - 1):
        n = nn[i]; w = S[i + 1] - S[i]; cara(pt(i, 0, y), pt(i + 1, 0, y), pt(i, 0, G), pt(i + 1, 0, G), (-n[0], 0, -n[1]), muro, (0, 0, 1, .5), (S[i], 0, w, 8))
    for f, (sube, entra) in enumerate(filas):
        for i in range(len(P) - 1):
            n = nn[i]; w = S[i + 1] - S[i]
            cara(pt(i, e, y - sube), pt(i + 1, e, y - sube), pt(i, e, y), pt(i + 1, e, y), (-n[0], 0, -n[1]), T, (0, 0, 1, .4), (S[i], f * 8 + 5, w, 3))
            cara(pt(i, e + entra, y - sube), pt(i + 1, e + entra, y - sube), pt(i, e, y - sube), pt(i + 1, e, y - sube), (0, -1, 0), T, (0, 0, 1, .4), (S[i], f * 8, w, 5))
        for i, u in ((0, -1), (len(P) - 1, 1)): # la punta, pintada, con el dibujo de los escalones
            if puntas[i > 0]: t = np.diff(P, axis=0)[-1 if i else 0]; t = t / np.linalg.norm(t) * u; cara(pt(i, e, y - sube), pt(i, e + entra, y - sube), pt(i, e, G), pt(i, e + entra, G), (t[0], 0, t[1]), liso(AZ2), (0, 0, 1, .3), (0, 0, entra, 14))
        y -= sube; e += entra
    if corona: # el paredón azul de arriba, con sus pilares; y atrás, la estructura
        al = tex(L, corona, lambda r, d: (r(0, 0, L, corona, AZ2), [r(a, 0, 2, corona, AZ) for a in range(0, L, 17)], r(0, 0, L, 1, CEL)))
        for i in range(len(P) - 1): n = nn[i]; w = S[i + 1] - S[i]; cara(pt(i, e, y - corona), pt(i + 1, e, y - corona), pt(i, e, y), pt(i + 1, e, y), (-n[0], 0, -n[1]), al, (0, 0, 1, .4), (S[i], 0, w, corona))
    if atras: # visto desde afuera: columnas, losas y bajo las gradas, oscuro
        h = int(G - y + corona); al = tex(L, h, lambda r, d: (r(0, 0, L, h, (54, 56, 64)), r(0, 0, L, corona + 5, AZ2), r(0, corona + 4, L, 3, BL), r(0, h * .55, L, 4, osc(HOR, .8)), [(r(a, corona + 6, 5, h, HOR), r(a + 4, corona + 6, 1, h, osc(HOR, .7))) for a in range(0, L, 24)], [r(a + 8, h - 12, 9, 12, (92, 96, 106)) for a in range(24, L, 72)], r(0, h - 3, L, 3, osc(HOR, .7))))
        for i in range(len(P) - 1): n = nn[i]; w = S[i + 1] - S[i]; cara(pt(i, e, G - h), pt(i + 1, e, G - h), pt(i, e, G), pt(i + 1, e, G), (n[0], 0, n[1]), al, (0, 0, 1, .4), (S[i], 0, w, h))
    return y, e

def estadio():
    grupo('estadio'); w = ANCHO; Z0, Z1 = -110, 188
    # la cancha: el corte del pasto en franjas, las líneas y los bordes
    def pasto(r, d):
        for i, x in enumerate(range(0, 860, 43)): r(x, 0, 43, 290, CESP if i % 2 else osc(CESP, 1.13))
        for _ in range(5200): r(azar(0, 860), azar(0, 290), 3, 1, osc(CESP, azar(.86, 1.24)))
        for _ in range(60): x, y = azar(0, 850), azar(10, 280); r(x, y, azar(5, 20), 1, (110, 122, 62))
        l = (222, 230, 218); q = lambda *a: d.rectangle(a, outline=l, width=2); q(38, 22, 822, 262); d.line((430, 22, 430, 262), fill=l, width=2); d.ellipse((382, 102, 478, 182), outline=l, width=2); r(428, 140, 5, 4, l)
        for s in (0, 1): a = lambda n: (822 - n, 822) if s else (38, 38 + n); (x, y) = a(104); q(x, 74, y, 210); (x, y) = a(40); q(x, 112, y, 172); r(744 if s else 114, 141, 4, 3, l)
    panel((-20, G - .55, 172), (836, 0, 0), (0, 0, -282), (0, -1, 0), tex(860, 290, pasto, .04), (0, 0, 1, .2), (0, 8, 836, 282)) # termina antes de las tribunas: ninguna pisa el pasto
    piso = tex(512, 128, lambda r, d: (r(0, 0, 512, 128, (150, 146, 138)), [r(x, 0, 1, 128, (132, 128, 122)) for x in range(0, 512, 32)], [r(0, y, 512, 1, (132, 128, 122)) for y in range(0, 128, 32)], [r(azar(0, 500), azar(0, 126), azar(3, 24), 2, (138, 132, 124)) for _ in range(90)]))
    P = lambda x0, x1, z0, z1, T=piso, y=G - .55: panel((x0, y, z1), (x1 - x0, 0, 0), (0, 0, z0 - z1), (0, -1, 0), T, (0, 0, 1, .2), (0, 0, min(T[2], x1 - x0), min(T[3], z1 - z0)))
    P(-130, -20, Z0, 366); [P(x, x + 340, 172, 366) for x in (-20, 320)]; P(660, 816, 172, 366)
    for z in np.arange(-110, 365, 476 / 24): z1 = z + 476 / 24; a, b = corredor(z)[0], corredor(z1)[0]; cara((816, G - .55, z1), (b, G - .55, z1), (816, G - .55, z), (a, G - .55, z), (0, -1, 0), piso, (0, 0, 1, .2), (0, round((z + 110) / (476 / 24)) % 6 * 20, min(512, a - 816), 20)) # hasta la Costanera
    # los arcos, con su red
    red = tex(18, 18, lambda r, d: [(r(i, 0, 1, 18, (214, 218, 224)), r(0, i, 18, 1, (214, 218, 224))) for i in range(0, 18, 3)], 0)
    for x, s in ((18, -1), (802, 1)):
        for z in (17, 51): caja(x - .8, G - 16, 1.6, 16, z, z + 1.6, BL)
        caja(x - .8, G - 17.4, 1.6, 1.6, 17, 52.6, BL); panel((x + s * 9, G - 13, 18), (0, 0, 34), (0, 13, 0), (-s, 0, 0), red, (0, 0, 1, 0)); cara((x, G - 16, 18), (x, G - 16, 52), (x + s * 9, G - 13, 18), (x + s * 9, G - 13, 52), (0, -1, 0), red, (0, 0, 1, 0))
        panel((min(x, x + s * 9), G - 15, 51), (9, 0, 0), (0, 15, 0), (0, 0, -1), red, (0, 0, 1, 0), (0, 0, 9, 15))
    for x in (18, 802): torre(x, 152, G - 9, G, .4, .4, BL, 4, False); plano((x, G - 9, 152), (5, 0, 0), (0, 3, 0), (0, 0, -1), (226, 170, 40))
    # la platea: dos bandejas, TOMBA en las butacas y, arriba, los palcos con sus vidrios
    BLO, ESC = 54, 6; L = 780; dibujo = np.zeros((10, L), bool)
    for i, c in enumerate('TOMBA'):
        x = 4 * (BLO + ESC) + i * (BLO + ESC) + ESC + 7
        for j, f in enumerate(LETRAS[c]):
            for k, b in enumerate(f):
                if b == '1': dibujo[8 - j, x + k * 8:x + k * 8 + 8] = 1
    def butaca(s, f):
        if f == 4: return None
        if s % (BLO + ESC) < ESC: return 'esc'
        b, k = s // (BLO + ESC), s // 4
        if f < 4: return BL if (k + f * 2) % 7 < 2 and f % 2 else AZ
        a = f - 5
        if 4 <= b <= 8: return BL if dibujo[a, s] else AZ
        return BL if (k + a) % 9 == 0 or (a in (2, 6) and k % 3 == 0) else AZ
    y, e = tribuna([(20, 188), (20 + L, 188)], [(2.6, 6)] * 4 + [(.4, 8)] + [(3.7, 6.6)] * 10, 6, butaca, puntas=(0, 1), butacas=True); zt = 188 + e
    for i in range(1, 13, 3): x = 20 + i * (BLO + ESC) - 5; caja(x, G - 27, 16, 11, 219, 234, BL, f=tex(16, 11, lambda r, d: (r(0, 0, 16, 11, BL), r(3, 3, 10, 8, (24, 26, 34)), r(3, 0, 10, 2, AZ)))) # las bocas de salida
    pal = tex(L, 14, lambda r, d: (r(0, 0, L, 14, AZ), r(0, 0, L, 2, CEL), [(r(a, 4, 13, 7, (92, 122, 146)), r(a, 4, 13, 2, (160, 190, 206)), r(a + 6, 4, 1, 7, AZ2), r(a + int(R.integers(0, 9)), 6, 3, 5, (52, 66, 84))) for a in range(4, L - 10, 16)], r(0, 12, L, 2, BL)))
    techo = tex(L, 20, lambda r, d: (r(0, 0, L, 20, (206, 210, 214)), [r(a, 0, 1, 20, (176, 182, 188)) for a in range(0, L, 13)], [r(azar(0, L), azar(2, 15), 6, 3, (150, 156, 164)) for _ in range(34)], r(0, 18, L, 2, AZ)))
    caja(20, y - 14, L, 14, zt, zt + 20, AZ, f=pal, t=techo); s = 'ESTADIO FELICIANO GAMBARTE'; W = largo(s, 2) + 24
    caja(410 - W / 2, y - 33, W, 19, zt + 3, zt + 6, AZ2, f=tex(W, 19, lambda r, d: (r(0, 0, W, 19, AZ2), r(0, 0, W, 1, BL), r(0, 18, W, 1, BL), letrero(r, s, 12, 3, BL, 2))))
    for x in (300, 480): caja(x, G - 9, 44, 1.5, 176, 186, (70, 78, 92)); plano((x, G - 8, 185), (44, 0, 0), (0, 8, 0), (0, 0, -1), (30, 34, 44)); caja(x + 2, G - 3, 40, 3, 180, 184, AZ) # los bancos de suplentes
    pub = tex(240, 7, lambda r, d: [(r(i * 40, 0, 39, 7, (AZ, BL)[i % 2]), r(i * 40 + 5, 2, 29, 3, (BL, AZ)[i % 2])) for i in range(6)])
    for x in range(30, 780, 250): caja(x, G - 7, 240, 7, 168, 169.5, AZ, f=pub)
    # la popular del oeste, que dobla en el codo hasta la platea
    A = [(-36, 84), (-36, 132), (-31, 154), (-17, 175), (4, 187), (14, 190)]
    tribuna(A, [(3.7, 6.6)] * 12, 6, lambda s, f: 'esc' if s % 17 < 3 else CEL if f % 6 == 5 else osc(AZ, 1.05), atras=1, corona=9, puntas=(1, 0))
    # la popular de la banda: azul con listas blancas, las dos salidas grises y GODOY CRUZ cruzándola
    B, FB = [(800, 190), (812, 184), (977, 47)], 16; Lb = int(corridas(B)[3][-1]); t = 'GODOY CRUZ'; ban = np.zeros((FB, Lb), 'u1')
    sube = lambda s_: 2 + (s_ - 20) * 5 // (Lb - 34) # la banda va subiendo; cada letra, derecha
    for s_ in range(20, Lb - 12): ban[sube(s_):sube(s_) + 9, s_] = 1
    x = 20 + (Lb - 32 - largo(t, 3)) // 2
    for c in t:
        b = sube(x + 5) + 1
        for j, f in enumerate(LETRAS[c]):
            for k, q in enumerate(f):
                if q == '1': a = x + k * 3 + (j - 3) * 2; ban[b + 6 - j, a:a + 3] = 2 # volcadas, para que desde la cancha se lean derechas
        x += (len(LETRAS[c][0]) + 1) * 3
    def popular(s, f):
        if ban[f, s]: return AZ2 if ban[f, s] == 2 else BL
        if s in range(8, 16) or s in range(Lb - 9, Lb - 3): return (196, 198, 200)
        return 'esc' if s % 13 < 3 else AZ
    tribuna(B, [(3.7, 6.4)] * FB, 6, popular, atras=1, corona=9, puntas=(0, 1))
    # el alambrado delante de las populares
    al = tex(64, 10, lambda r, d: ([r(i, 0, 1, 10, (170, 180, 194)) for i in range(0, 64, 8)], r(0, 0, 64, 1, (190, 198, 210)), r(0, 5, 64, 1, (150, 160, 176))), 0)
    for a, b in (((-28, 84), (-28, 150)), ((808, 172), (966, 41))):
        n = 3; a, b = np.array(a, float), np.array(b, float)
        for i in range(n): p, q = a + (b - a) * i / n, a + (b - a) * (i + 1) / n; u = (q - p) / np.linalg.norm(q - p); cara((p[0], G - 13, p[1]), (q[0], G - 13, q[1]), (p[0], G - 3, p[1]), (q[0], G - 3, q[1]), (u[1], 0, -u[0]), al, (0, 0, 1, 0), (0, 0, min(64, np.linalg.norm(q - p)), 10))
    # las torres de luz, de hierro
    reja = tex(16, 128, lambda r, d: ([d.line((0, i, 15, i + 16), fill=(120, 124, 132), width=1) for i in range(0, 128, 16)], [d.line((15, i, 0, i + 16), fill=(98, 102, 110), width=1) for i in range(0, 128, 16)], [r(0, i, 16, 1, (140, 144, 152)) for i in range(0, 128, 16)], r(0, 0, 2, 128, (150, 154, 162)), r(14, 0, 2, 128, (150, 154, 162))), 0)
    foco = tex(34, 20, lambda r, d: (r(0, 0, 34, 20, (52, 56, 66)), [r(1 + a * 7, 1 + b * 6, 5, 4, (255, 250, 228)) for a in range(5) for b in range(3)]), 0)
    for x, z in ((-66, 322), (866, 322)):
        a, b = 4., 10.; y0, y1 = G - 172, G; q = lambda i, r, y: (x + (-r, r, r, -r)[i % 4], y, z + (-r, -r, r, r)[i % 4])
        for i, n in enumerate(((0, 0, -1), (1, 0, 0), (0, 0, 1), (-1, 0, 0))): cara(q(i, a, y0), q(i + 1, a, y0), q(i, b, y1), q(i + 1, b, y1), n, reja, (0, 0, 1, 0))
        caja(x - 17, y0 - 18, 34, 20, z - 7, z - 4, (52, 56, 66), f=foco, m=(.7, 0, 1, 0)); caja(x - 14, y0 + 3, 28, 1.5, z - 8, z + 8, (130, 134, 142)); caja(x - 11, G - 74, 22, 12, z - 9.5, z + 9.5, BL, f=tex(22, 12, lambda r, d: (r(0, 0, 22, 12, BL), r(0, 0, 22, 2, AZ), r(0, 10, 22, 2, AZ), letrero(r, 'CDG', 3, 3, AZ))))
    # los conos que marcan dónde bajar
    for x in (200, 620):
        for z in (-20, 24): torre(x, z, G - 5, G, 1.4, 2.6, (240, 120, 44), 6, m=(.4, 0, 1, 0)); torre(x, z, G - 9, G - 5, .4, 1.4, (250, 240, 230), 6, m=(.3, 0, 1, 0))

def club():
    """Al lado del estadio, como en la foto: las canchas azules, las piletas, la sede y el tanque de agua a rayas."""
    grupo('club'); suelo = lambda x0, x1, z0, z1, T, y=G - .55: panel((x0, y, z1), (x1 - x0, 0, 0), (0, 0, z0 - z1), (0, -1, 0), T, (0, 0, 1, .2))
    def predio(r, d):
        r(0, 0, 330, 440, (176, 170, 156)); [r(azar(0, 320), azar(0, 436), azar(4, 30), 2, (160, 154, 142)) for _ in range(200)]
        r(6, 10, 318, 92, (86, 118, 62)); [r(azar(6, 310), azar(10, 100), 6, 1, osc((86, 118, 62), azar(.8, 1.2))) for _ in range(300)]
        ag, ag2 = (66, 170, 214), (118, 204, 232) # la pileta grande y la olímpica
        d.polygon(((20, 214), (20, 120), (150, 120), (160, 150), (214, 156), (214, 214)), fill=(232, 236, 238)); d.polygon(((26, 208), (26, 126), (144, 126), (154, 156), (208, 162), (208, 208)), fill=ag); [r(azar(30, 138), azar(130, 204), azar(4, 14), 1, ag2) for _ in range(90)]
        r(230, 118, 88, 98, (232, 236, 238)); r(236, 124, 76, 86, ag); [r(236, 124 + i * 14, 76, 1, (36, 92, 160)) for i in range(1, 6)]; [r(azar(238, 300), azar(126, 206), 8, 1, ag2) for _ in range(40)]
        for i in range(3): # las canchas
            x = 8 + i * 106; r(x, 236, 100, 116, (44, 104, 168)); r(x + 8, 244, 84, 100, (56, 126, 190)); q = lambda *a: d.rectangle(a, outline=BL, width=1); q(x + 12, 250, x + 87, 338); d.line((x + 12, 294, x + 87, 294), fill=BL); d.ellipse((x + 38, 282, x + 62, 306), outline=BL); q(x + 34, 250, x + 65, 268); q(x + 34, 320, x + 65, 338)
        r(0, 366, 330, 74, (150, 146, 138)); [r(x, 372, 1, 24, BL) for x in range(6, 326, 13)]
    suelo(-470, -130, -110, 366, tex(330, 440, predio, .05))
    fr = lambda w, h: tex(w, h, lambda r, d: (r(0, 0, w, h, BL), r(0, 0, w, 3, AZ), [(r(a, 7, 9, 7, (70, 92, 116)), r(a, 7, 9, 2, (150, 178, 196))) for a in range(5, w - 9, 14)], [r(a, 18, 9, 8, (60, 80, 104)) for a in range(5, w - 9, 14) if h > 24], r(w // 2 - 14, 0, 28, h, AZ), r(w // 2 - 4, h - 10, 8, 10, (40, 46, 60))))
    caja(-450, G - 30, 150, 30, 262, 306, BL, f=fr(150, 30), t=liso((214, 216, 218))); caja(-286, G - 18, 86, 18, 268, 304, AZ, f=fr(86, 18), t=liso((196, 200, 206))); caja(-464, G - 12, 26, 12, 128, 150, CEL)
    x, z = -172, 214; ray = tex(48, 20, lambda r, d: [r(i, 0, 3, 20, AZ if i // 3 % 2 else BL) for i in range(0, 48, 3)], .03)
    for i in range(4): a = i * math.tau / 4 + .78; torre(x + math.cos(a) * 8, z + math.sin(a) * 8, G - 52, G, .8, 1, BL, 4, False)
    torre(x, z, G - 74, G - 54, 13, 13, BL, 12, False, ray); torre(x, z, G - 80, G - 74, 1, 14, AZ, 12); torre(x, z, G - 54, G - 50, 13, 5, osc(BL, .8), 12, False); torre(x, z, G - 50, G, 1.6, 1.6, BL, 6, False)
    for x in (-464, -356, -250, -146):
        for z in (104,): torre(x, z, G - 24, G, .4, .6, (170, 176, 186), 4, False); caja(x - 3, G - 26, 6, 3, z, z + 1, (236, 236, 226), m=(.5, 0, 1, 0))
    pared = tex(220, 8, lambda r, d: ([r(i * 11, 0, 11, 8, (AZ, BL)[i % 2]) for i in range(20)], r(0, 0, 220, 1, CEL)))
    for z in (-110, 110): panel((-469, G - 8, z + 220), (0, 0, -220), (0, 8, 0), (-1, 0, 0), pared, (0, 0, 1, .2))

# ---------- la Ciudad ----------
MUROS = [(214, 200, 176), (196, 158, 126), (226, 220, 208), (180, 178, 172), (206, 176, 128), (168, 116, 92), (150, 164, 160), (218, 190, 178), (232, 230, 224)]
def fachada(w, h, k, tipo):
    vi = (50, 58, 70); ma = elige([(92, 62, 44), (70, 74, 82), (60, 84, 70), (128, 132, 138)])
    def p(r, d):
        r(0, 0, w, h, k); r(0, 0, w, 1, osc(k, 1.14)); r(0, h - 2, w, 2, osc(k, .7)); r(0, 2, w, 1, osc(k, .82))
        for a in range(3, w - 6, 9): r(a, h - 9, 5, 4, vi); r(a, h - 9, 5, 1, osc(vi, 1.8)); r(a, h - 5, 5, 1, osc(k, 1.1))
        if h > 17: [(r(a, h - 18, 5, 5, vi), r(a, h - 18, 5, 1, osc(vi, 1.8))) for a in range(4, w - 6, 9)]; r(0, h - 11, w, 1, osc(k, .8))
        if tipo == 0: r(w - 13, h - 9, 10, 9, ma); [r(w - 13, h - 8 + i * 2, 10, 1, osc(ma, .8)) for i in range(4)] # portón
        elif tipo == 1: r(w // 2 - 2, h - 8, 4, 8, ma)
        elif tipo == 2: c = elige([(176, 48, 40), (44, 96, 60), (222, 168, 44), (40, 72, 140)]); r(0, h - 13, w, 3, c); r(2, h - 9, w - 4, 8, osc(vi, .8)); [r(a, h - 9, 1, 8, (150, 154, 160)) for a in range(2, w - 2, 3)] # negocio con la persiana baja
    return tex(w, h, p, .06)
def arma():
    global FACH, TECHO, EDIF, ARB
    FACH = [(w, h, fachada(w, h, k, i % 3)) for i, (w, h, k) in enumerate((elige((22, 26, 30, 36)), elige((11, 12, 13, 20)), MUROS[i % len(MUROS)]) for i in range(34))]
    def losa(k, tejas=0):
        def p(r, d):
            r(0, 0, 40, 40, k)
            if tejas: [r(0, i, 40, 1, osc(k, .8)) for i in range(0, 40, 3)]; [r(azar(0, 38), azar(0, 40), 3, 1, osc(k, 1.18)) for _ in range(60)]; return
            [r(azar(0, 34), azar(0, 38), azar(3, 12), azar(1, 4), osc(k, azar(.84, 1.08))) for _ in range(24)]; r(0, 0, 40, 1, osc(k, .7)); r(0, 38, 40, 2, osc(k, 1.12)); r(0, 0, 1, 40, osc(k, .8)); r(39, 0, 1, 40, osc(k, .8))
        return tex(40, 40, p)
    TECHO = [losa(k) for k in ((222, 224, 226), (232, 232, 230), (196, 198, 200), (170, 164, 156), (206, 200, 188), (150, 154, 160))] + [losa(k, 1) for k in ((164, 82, 58), (142, 70, 52))]
    def torres(k, j):
        def p(r, d):
            r(0, 0, 64, 150, k); [r(a, 0, 2, 150, osc(k, .86)) for a in range(0, 64, 16)]
            for y in range(3, 150, 8):
                for a in range(3, 62, 8): c = elige([(56, 70, 88), (70, 88, 108), (44, 54, 68), (110, 132, 150)]); r(a, y, 5, 4, c)
                if j % 3 == 0: r(0, y + 5, 64, 1, osc(k, 1.2)); r(0, y + 6, 64, 1, osc(k, .7))
                elif j % 3 == 1: [r(a, y + 3, 14, 2, osc(k, 1.18)) for a in range(1, 64, 32)]
        return tex(64, 150, p, .04)
    EDIF = [torres(k, j) for j, k in enumerate(((206, 200, 190), (178, 150, 126), (222, 220, 214), (160, 168, 178), (196, 176, 146), (150, 108, 88)))]
    def copa(k, forma, w=20, h=24):
        def p(r, d):
            r(w / 2 - 1, h * .6, 2, h, (74, 58, 46))
            for _ in range(330):
                t = azar(0, 1); m = {0: math.sin(min(1, t * 1.05) * math.pi) ** .6 * w * .46, 1: math.sin(min(1, t * 1.05) * 3.0) * w * .2 + .5, 2: (1 - abs(t - .4) * 1.4) * w * .48}[forma]; x, y = w / 2 + azar(-1, 1) * m, t * h * (.74 if forma != 1 else .92); r(x, y, 2, 1 if forma == 0 else 2, osc(k, (1.24 - t * .62 - (x - w / 2) / w * -.3) * azar(.84, 1.14)))
        return tex(w, h, p, .02)
    ARB = [copa(k, 0) for k in ((74, 108, 50), (62, 94, 46), (92, 118, 54), (134, 116, 52), (128, 84, 48))] + [copa((44, 70, 44), 1, 12, 34), copa((52, 78, 48), 1, 12, 34), copa((84, 110, 58), 2)]
def arbol(x, z, e=1., cual=None):
    i = int(R.choice(8, p=(.27, .24, .2, .08, .04, .06, .05, .06))) if cual is None else cual; T = ARB[i]; w, h = T[2] * e, T[3] * e; panel((x - w / 2, G - h, z), (w, 0, 0), (0, h, 0), (-.3, -.45, -.84), T, (0, 0, 1, 0))
def casa(x, z, w, d, lejos=False, alto=None):
    fw, h, T = elige(FACH); h = h * (alto or 1); k = MUROS[FACH.index((fw, T[3], T)) % len(MUROS)]; te = TECHO[int(R.choice(8, p=(.25, .22, .14, .1, .1, .06, .08, .05)))]; m = (0, 0, 1, 0 if lejos else .4)
    s = (0, 0, min(40, w), min(40, d)); panel((x, G - h, z), (w, 0, 0), (0, h, 0), (0, 0, -1), T, m); panel((x, G - h, z + d), (w, 0, 0), (0, 0, -d), (0, -1, 0), te, m)
    if not lejos or x < 300: plano((x + w, G - h, z), (0, 0, d), (0, h, 0), (1, 0, 0), osc(k, .92), m)
    if not lejos or x > -300: plano((x, G - h, z + d), (0, 0, -d), (0, h, 0), (-1, 0, 0), osc(k, .92), m)
    if not lejos and R.random() < .3: # el tanque de agua, que en Mendoza está en todos los techos
        a, b = x + azar(5, w - 5), z + azar(d * .4, d - 5); torre(a, b, G - h - 7, G - h, 2.4, 2.4, elige([(196, 202, 208), (70, 82, 104), (176, 172, 164)]), 6)
def edificio(x, z, w, d, h, i=None):
    T = EDIF[int(R.integers(6)) if i is None else i]; sx = lambda n: (0, 0, min(64, n), min(150, h)); m = (0, 0, 1, .2); caja(x, G - h, w, h, z, z + d, (180, 178, 172), f=T, s=T, t=TECHO[int(R.integers(5))], fs=sx(w), ss=sx(d), m=m); caja(x + w * .3, G - h - 7, w * .35, 7, z + d * .3, z + d * .6, (188, 184, 178), m=m)
AUTO = [(190, 194, 200), (60, 66, 78), (168, 44, 40), (222, 222, 218), (52, 84, 140), (140, 120, 90), (92, 98, 92)]
def auto(x, z, giro=0.):
    k = elige(AUTO); c, s = math.cos(giro), math.sin(giro); q = lambda a, y, b: (x + a * c - b * s, G - 1 - y, z + a * s + b * c); vi = (44, 54, 68)
    for a0, a1, b, y0, y1, k2, kt in ((-8, 8, 3.4, .8, 4.2, k, k), (-4.4, 4.6, 3, 4.2, 7, vi, k)):
        cara(q(a0, y1, -b), q(a1, y1, -b), q(a0, y0, -b), q(a1, y0, -b), (s, 0, -c), liso(k2), (0, .3, 1, .3)); cara(q(a0, y1, b), q(a1, y1, b), q(a0, y1, -b), q(a1, y1, -b), (0, -1, 0), liso(kt), (0, .3, 1, .3))
        for a, n in ((a0, -1), (a1, 1)): cara(q(a, y1, b), q(a, y1, -b), q(a, y0, b), q(a, y0, -b), (n * c, 0, n * s), liso(osc(k2, .9)), (0, 0, 1, 0))
    for a in (-5, 5): cara(q(a - 1.5, 2.6, -3.5), q(a + 1.5, 2.6, -3.5), q(a - 1.5, 0, -3.5), q(a + 1.5, 0, -3.5), (s, 0, -c), liso((26, 26, 30)), (0, 0, 1, 0))

def suave(P, n=4):
    P = np.array(P, float)
    for _ in range(n): P = np.concatenate([P[:1], np.stack([P[:-1] * .75 + P[1:] * .25, P[:-1] * .25 + P[1:] * .75], 1).reshape(-1, 2), P[-1:]])
    return P
MEDIA, EJE = 64., -34. # medio ancho de la Costanera con su canal, y por dónde va al lado de la avioneta
IDA = suave([(X0, EJE), (-1100, EJE), (-880, -40), (-740, -68), (-600, -122), (-470, -190), (-380, -250)]) # va con el vuelo y dobla antes del club
VUELTA = suave([(1240, -230), (1215, -110), (1180, 20), (1140, 180), (1090, 330), (1050, 500), (1045, 700), (1085, 930), (1160, 1200), (1260, 1500), (1400, 1900), (1520, 2300)])
def corredor(z, aire=0.):
    """Entre qué x pasa la Costanera a esa hondura, del lado de allá del estadio."""
    x = lambda q: float(np.interp(q, VUELTA[:, 1], VUELTA[:, 0])); m = MEDIA * math.hypot(1, (x(z + 8) - x(z - 8)) / 16) + aire; return x(z) - m, x(z) + m

PX, PZ, MZ = 212, 112, 92 # una cuadra con su calle, a lo ancho y a lo hondo, y lo hondo de la manzana sola
fin_x = lambda z: 800 + 290 * (1 + z / 400) + 80 # hasta dónde se llega a ver
libre = lambda x0, x1, z0, z1: not any(x0 < b and x1 > a and z0 < d and z1 > c for a, b, c, d in ((-474, 1010, -200, 338),)) and not (x0 < max(corredor(z0, 4)[1], corredor(z1, 4)[1]) and x1 > min(corredor(z0, 4)[0], corredor(z1, 4)[0]))
def piso_allende(piso, x, z, z1, T):
    n = max(1, round((z1 - z) / 13)); Y = G - .55
    for i in range(n):
        a, b = z + (z1 - z) * i / n, z + (z1 - z) * (i + 1) / n; p0, p1 = min(x + PX, max(x, corredor(a)[1])), min(x + PX, max(x, corredor(b)[1]))
        if max(x + PX - p0, x + PX - p1) > .5: q = min(p0, p1); cara((p1, Y, b), (x + PX, Y, b), (p0, Y, a), (x + PX, Y, a), (0, -1, 0), T, (0, 0, 1, .15), ((q - x), T[3] * (1 - (i + 1) / n), x + PX - q, T[3] / n))
def costanera(por, VER):
    """Avenida Costanera: vereda arbolada, una mano, la baranda, el canal Cacique Guaymallén en su cauce de hormigón, y del otro lado lo mismo."""
    ASF, HO, AG = (84, 86, 92), (164, 160, 150), (74, 112, 112)
    tira = lambda h, f, g=.05: tex(PX, h, f, g)
    ver = tira(8, lambda r, d: (r(0, 0, PX, 8, VER), [r(a, 0, 1, 8, osc(VER, .86)) for a in range(0, PX, 8)], [r(a, 2, 5, 4, (92, 82, 62)) for a in range(10, PX, 26)], r(0, 7, PX, 1, osc(VER, 1.2))))
    asf = tira(23, lambda r, d: (r(0, 0, PX, 23, ASF), r(0, 1, PX, 1, (206, 204, 190)), r(0, 21, PX, 1, (206, 170, 70)), [r(a, 11, 12, 1, (212, 210, 198)) for a in range(4, PX, 26)], [r(azar(0, 200), azar(2, 20), azar(4, 16), 1, osc(ASF, azar(.86, 1.14))) for _ in range(40)]))
    bor = tira(3, lambda r, d: (r(0, 0, PX, 3, osc(HO, 1.12)), r(0, 2, PX, 1, osc(HO, .8))))
    cau = tira(12, lambda r, d: (r(0, 0, PX, 12, HO), [r(a, 0, 1, 12, osc(HO, .8)) for a in range(0, PX, 21)], r(0, 8, PX, 4, osc(HO, .78)), [r(azar(0, 208), azar(0, 6), 2, azar(3, 8), osc(HO, .84)) for _ in range(26)]))
    agu = tira(28, lambda r, d: (r(0, 0, PX, 28, AG), r(0, 0, PX, 2, (112, 108, 92)), r(0, 26, PX, 2, (112, 108, 92)), [r(azar(0, 196), azar(3, 25), azar(6, 22), 1, elige([(112, 150, 148), (56, 92, 96), (146, 176, 172)])) for _ in range(90)]))
    pas = tira(30, lambda r, d: (r(0, 0, PX, 30, (98, 112, 62)), [r(azar(0, 206), azar(0, 29), azar(2, 8), 1, elige([(84, 100, 54), (122, 124, 74), (136, 124, 92)])) for _ in range(300)]))
    bar = tira(6, lambda r, d: (r(0, 0, PX, 3, (196, 200, 206)), r(0, 1, PX, 1, (150, 156, 166)), [r(a, 0, 2, 6, (142, 148, 158)) for a in range(0, PX, 12)]), .02)
    PERFIL = [(64, 0, 56, 0, ver, 0), (56, 0, 33, 0, asf, 0), (33, 0, 30, 0, bor, 0), (30, 0, 26, 5, cau, 0), (26, 5, -26, 5, agu, .7), (-26, 5, -30, 0, cau, 0), (-30, 0, -33, 0, bor, 0), (-33, 0, -56, 0, asf, 0), (-56, 0, -64, 0, ver, 0), (-64, 0, -94, 0, pas, 0), (31.5, -6, 31.5, 0, bar, 0), (-31.5, -2.5, -31.5, 0, bor, 0)] # del lado de la cámara, un cordón bajo: que se vea el agua
    for P in (IDA, VUELTA):
        S = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]); L = S[-1]; en = lambda s: np.array([np.interp(s, S, P[:, i]) for i in (0, 1)])
        def marco(s): t = en(min(L, s + 6)) - en(max(0, s - 6)); t /= np.linalg.norm(t); return en(s), t, np.array([-t[1], t[0]])
        s = 0.
        while s < L - .5: # tramos largos en lo derecho, cortos en las curvas
            recto = abs(marco(s)[1] @ marco(min(L, s + 106))[1]) > .99995; q = min(L, s + (106 if recto else 26.5)); (A, ta, na), (Z, tz, nz) = marco(s), marco(q); por((A[0] + Z[0]) / 2, max(0, (A[1] + Z[1]) / 2)); p = lambda c, n, o, y: np.array((c[0] + n[0] * o, G - .55 + y, c[1] + n[1] * o))
            for o0, y0, o1, y1, T, bri in PERFIL:
                if P is VUELTA and T is pas: continue
                a, b, c_, d_ = p(A, na, o0, y0), p(Z, nz, o0, y0), p(A, na, o1, y1), p(Z, nz, o1, y1); n = np.cross(b - a, c_ - a); n = n / np.linalg.norm(n)
                if abs(n[1]) > .05: n = n if n[1] < 0 else -n
                elif n[2] > 0: n = -n
                cara(a, b, c_, d_, n, T, (0, bri, 1, .2), (s % PX if s % PX + q - s <= PX else 0, 0, q - s, T[3]))
            if P is IDA: # donde dobla queda un parque, hasta las casas
                (x0, _, z0), (x1, _, z1) = p(A, na, 64, 0), p(Z, nz, 64, 0); f = 1. if x1 <= -469 else (-469 - x0) / max(1e-6, x1 - x0); z1 = z0 + (z1 - z0) * f; x1 = x0 + (x1 - x0) * f
                if x1 > x0:
                    for t in np.arange(30, min(z0, z1), -30):
                        u0, u1 = max(z0, t - 30), max(z1, t - 30)
                        if min(t - u0, t - u1) < -.01 and max(t - u0, t - u1) < .5: continue
                        cara((x0, G - .55, t), (x1, G - .55, t), (x0, G - .55, min(t, u0)), (x1, G - .55, min(t, u1)), (0, -1, 0), pas, (0, 0, 1, .2), (0, 0, x1 - x0, 30))
            s = q
        for i, s in enumerate(np.arange(10, L - 8, 26)): # árboles, faroles y autos dejados
            C, t, n = marco(s); x, z = C + n * 60; g = math.atan2(t[1], t[0]); por(x, max(0, z)); lej = z > 700
            if P is IDA and (z < -106 or x > -480): continue
            if i % 5 and R.random() < .9 and not (P is VUELTA and z < 60): arbol(x, z, azar(.8, 1.02), int(R.integers(0, 4)))
            elif i % 5 == 0 and not lej and not (P is IDA and (-1510 < x < -1390 or -1140 < x < -1010)): # sin tapar los carteles
                torre(x, z, G - 30, G, .5, .8, (120, 126, 134), 4, False); a, b = C + n * 48; caja(min(a, x) - 1, G - 31, abs(a - x) + 2, 1.4, min(b, z), max(b, z) + 1, (120, 126, 134))
            x, z = C - n * 62
            if P is VUELTA and z > 60 and R.random() < .8: arbol(x, z, azar(.8, 1.02), int(R.integers(0, 4)))
            if not lej and R.random() < .3: x, z = C + n * elige((50, 39, -39, -50)); auto(x, z, g + azar(-.08, .08) + (azar(-1.2, 1.2) if R.random() < .2 else 0))
    for x in range(-900, -480, 34): # los árboles del parque
        z1 = float(np.interp(x, IDA[:, 0], IDA[:, 1])) + 76
        for z in np.arange(18, z1 + 8, -38):
            if R.random() < .55: xx, zz = x + azar(-10, 10), z + azar(-8, 8); por(xx, 0); arbol(xx, zz, azar(.8, 1.1), int(R.integers(0, 4)))
    por(X0, 0); panel((X0 + .05, G - .55, EJE + 30), (0, 0, -60), (0, 5, 0), (1, 0, 0), tex(60, 5, lambda r, d: (r(0, 0, 60, 5, osc(HO, .8)), r(12, 1, 36, 4, (26, 28, 30)))), (0, 0, 1, 0)) # la boca por donde el canal sale de abajo del campo
    # los puentes, con su baranda
    ho = liso(osc(HO, 1.1)); cru = tex(24, 40, lambda r, d: (r(0, 0, 24, 40, ASF), r(0, 0, 2, 40, HO), r(22, 0, 2, 40, HO), [r(11.5, y, 1, 6, (212, 210, 198)) for y in range(3, 40, 12)]))
    for k in (1, 3): # sobre el tramo derecho, a lo hondo
        x = X0 + k * PX - 24; por(x, 0); panel((x, G - 1.4, EJE + 32), (24, 0, 0), (0, 0, -64), (0, -1, 0), cru)
        for z, n in ((EJE - 32, -1),): panel((x, G - 1.4, z), (24, 0, 0), (0, 3, 0), (0, 0, n), ho, sub=(0, 0, 16, 3))
        for a in (x, x + 24): panel((a, G - 7, EJE + 32), (0, 0, -64), (0, 9, 0), (-1 if a == x else 1, 0, 0), bar, (0, 0, 1, 0), (0, 0, 64, 6))
    z = 30 + 3 * PZ + MZ; x = (corredor(z + 10)[0] + corredor(z + 10)[1]) / 2; por(x, z); caja(x - 35, G - 1.6, 70, 4, z, z + 20, osc(HO, 1.05), t=liso(ASF))
    for b in (z, z + 20): panel((x - 35, G - 7, b), (70, 0, 0), (0, 6, 0), (0, 0, -1), bar, (0, 0, 1, 0), (0, 0, 70, 6))
    # los carteles verdes
    VE = (24, 104, 66)
    for x, l in ((-1500, ('AV COSTANERA',)), (-1130, ('CANAL CACIQUE', 'GUAYMALLEN'))):
        w = max(largo(t) for t in l) + 10; h = 4 + 10 * len(l); por(x, 0)
        def p(r, d): r(0, 0, w, h, BL); r(1, 1, w - 2, h - 2, VE); [letrero(r, t, (w - largo(t)) / 2, 4 + i * 10, BL) for i, t in enumerate(l)]; r((w + largo('GUAYMALLEN')) / 2 - 9, 11, 2, 1, BL) if len(l) > 1 else None
        caja(x, G - 22 - h, w, h, 30, 31, VE, f=tex(w, h, p, .01), m=(.12, 0, 1, 0)); [torre(a, 31, G - 22, G, .6, .7, (150, 156, 164), 4, False) for a in (x + 6, x + w - 6)]
def ciudad():
    arma(); ASF, VER = (84, 86, 92), (160, 154, 144); por = lambda x, z: grupo(f'ciudad{int(max(0, x - X0) // 530)}-{0 if z < 420 else 1 if z < 1000 else 2}')
    def manzana(r, d):
        r(0, 0, PX, MZ, (138, 126, 106)); r(0, 0, 188, 5, VER); r(0, MZ - 5, 188, 5, VER); r(0, 0, 4, MZ, VER); r(184, 0, 4, MZ, VER); [r(azar(6, 170), azar(8, 80), azar(5, 18), azar(3, 9), elige([(112, 118, 74), (150, 138, 118), (124, 114, 98), (96, 112, 66)])) for _ in range(46)]
        r(188, 0, 24, MZ, ASF); [r(199.5, y, 1, 6, (170, 168, 156)) for y in range(4, MZ, 13)]; [r(azar(188, 208), azar(0, MZ), 4, 2, osc(ASF, azar(.88, 1.12))) for _ in range(30)]; r(188, 0, 2, MZ, (62, 66, 60)); r(210, 0, 2, MZ, (62, 66, 60)) # las acequias
    MAN = [tex(PX, MZ, manzana) for _ in range(3)]
    def calle(r, d): r(0, 0, PX, 20, ASF); r(0, 0, 188, 2, (62, 66, 60)); r(0, 18, 188, 2, (62, 66, 60)); [r(a, 9.5, 7, 1, (170, 168, 156)) for a in range(4, 186, 14)]; [r(azar(0, 200), azar(2, 17), 6, 2, osc(ASF, azar(.88, 1.12))) for _ in range(30)]
    CAL = tex(PX, 20, calle)
    Y = G - .55
    def piso(x, x1, z, z1, T):
        """El suelo de una cuadra, recortado por donde pasa la Costanera."""
        n = 1 if x > max(corredor(q)[1] for q in (z, (z + z1) / 2, z1)) or x1 < min(corredor(q)[0] for q in (z, (z + z1) / 2, z1)) else max(1, round((z1 - z) / 13))
        for i in range(n):
            a, b = z + (z1 - z) * i / n, z + (z1 - z) * (i + 1) / n; (l0, r0), (l1, r1) = corredor(a), corredor(b); v0, dv = T[3] * (1 - (i + 1) / n), T[3] / n
            for p0, q0, p1, q1 in ([(x, x1, x, x1)] if n == 1 else [(x, min(x1, max(x, l0)), x, min(x1, max(x, l1))), (max(x, min(x1, r0)), x1, max(x, min(x1, r1)), x1)]):
                if max(q0 - p0, q1 - p1) > .5: u = lambda q: (q - x) / PX * T[2]; cara((p1, Y, b), (q1, Y, b), (p0, Y, a), (q0, Y, a), (0, -1, 0), T, (0, 0, 1, .15), (u(min(p0, p1)), v0, u(max(q0, q1)) - u(min(p0, p1)), dv))
    costanera(por, VER)
    for f in range(-2, 20):
        z = 30 + f * PZ; x = X0 if f >= 0 else X0 + 13 * PX; lejos = z > 900; muy = z > 1500
        while x < min(2900, max(1500, fin_x(z))):
            por(x, z)
            if z > 330 or x + PX <= -469: piso(x, x + PX, z, z + MZ, MAN[int(R.integers(3))]); piso(x, x + PX, z + MZ, z + PZ, CAL)
            elif x + PX > corredor(z)[1] or x + PX > corredor(z + PZ)[1]: # al lado del estadio, solo lo que queda del otro lado de la Costanera
                for q0, q1, T in ((z, z + MZ, MAN[1]), (z + MZ, z + PZ, CAL)): piso_allende(piso, x, q0, q1, T)
            if f < 0 and x < corredor(z)[1]: x += PX; continue
            centro = 200 < x < 1900 and z > 1240; borde = min(1., .35 + (x - X0) / 900) # las primeras cuadras, más ralas
            plaza = R.random() < .06 and not centro
            if plaza:
                for _ in range(22 if not muy else 9): a, b = x + azar(6, 180), z + azar(8, 84); libre(a - 9, a + 9, b, b + 4) and arbol(a, b, azar(.9, 1.3))
            else:
                for zz, dd in ((z + 6, 36), (z + 52, 34)): # dos tiras de casas, espalda con espalda
                    a = x + 5
                    while a < x + 176:
                        w = min(azar(20, 34) * (1.5 if lejos else 1) * (1.3 if muy else 1), x + 184 - a); d = azar(.74, 1) * dd
                        if w > 16 and libre(a, a + w, zz, zz + d) and R.random() < borde:
                            if centro and R.random() < .07: edificio(a, zz, min(w, 34), min(d, 30), azar(30, 62))
                            elif not centro and z > 480 and R.random() < .009: edificio(a, zz, 32, 26, azar(26, 46))
                            else: casa(a, zz, w - (0 if R.random() < .6 else 4), d, lejos)
                        elif R.random() < .7: arbol(a + w / 2, zz + 10, azar(.8, 1.2)) if libre(a, a + w, zz, zz + 20) else None
                        a += w
                    if not lejos and R.random() < .8: b = x + azar(20, 170); libre(b - 9, b + 9, z + 45, z + 50) and arbol(b, z + 48, azar(.7, 1.1))
            for a in np.arange(x + 10, x + 186, 21 if z < 500 else 34 if z < 1000 else 60): # la vereda arbolada
                for b in ((z + 2, z + MZ - 1) if z < 1000 else (z + 2,)):
                    if b > 34 and R.random() < .82 and libre(a - 9, a + 9, b - 2, b + 4): arbol(a + azar(-3, 3), b, azar(.72, 1.0) * (1.25 if lejos else 1))
            if z < 1000:
                for _ in range(3): a, b = x + azar(10, 180), z + MZ + elige((6, 14)); libre(a - 9, a + 9, b - 4, b + 4) and auto(a, b, azar(-.06, .06) + (azar(-.9, .9) if R.random() < .12 else 0))
            x += PX
    # la antena, colorada y blanca
    for x, z, h in ((-640, 1240, 150),): por(x, z); [torre(x, z, G - h * (i + 1) / 9, G - h * i / 9, 2.6 - i * .24, 2.9 - i * .24, ((206, 60, 48), BL)[i % 2], 4, False) for i in range(9)]

estadio(); club(); ciudad()
fijos = [q for g in GRUPOS.values() for q in g]; print('triángulos', len(fijos) * 2, 'atlas hasta la fila', _lugar[1] + _lugar[2], {k: len(v) for k, v in GRUPOS.items()}, flush=True)
alto = (_lugar[1] + _lugar[2] + 5) // 4 * 4; im = Image.fromarray(AT, 'RGBA'); im.crop((0, 0, LADO, alto)).save(f'{D}/arte/atlas-gambarte.png'); im.save('/tmp/atlas-gambarte.png')
def de(k, p):
    z = p[:, 2].min(); g = np.ptp(p, axis=0).max()
    if g > 700 and z > -120 and z < 200: return .8 # el estadio
    return .55 if z < 340 else .3 if z < 700 else .2 if z < 1200 else .12
uv = horno.reparte(fijos, de, LW, LH); img = bpy.data.images.load('/tmp/atlas-gambarte.png'); mapa = bpy.data.images.new('luz', LW, LH, float_buffer=True); ob = horno.malla('gambarte', fijos, uv, horno.material(img, mapa), LADO, LW, LH)
bpy.ops.wm.save_as_mainfile(filepath=f'{D}/modelos/gambarte.blend', compress=True)
if MUESTRAS: r = horno.hornea([(ob, LUNA, [])], mapa, LW, LH, MUESTRAS); r[1] = 0; horno.guarda(f'{D}/arte/luz-gambarte.png', *r)
q = np.stack(fijos).reshape(-1, 12); np.concatenate([q, uv.reshape(-1, 2), np.tile([0, 0, 0, -1.], (len(q), 1))], 1).astype('<f4').tofile(f'{D}/datos/gambarte.malla.bin'); gr, i = [], 0
for t, l in GRUPOS.items(): gr.append({'i': i, 'n': len(l) * 6, 'hx': 0, 'hz': 0, 'hy': 0, 'vel': 5, 'tipo': t}); i += len(l) * 6
json.dump({'ancho': 18, 'luz': [LW, LH], 'grupos': gr}, open(f'{D}/datos/gambarte.grupos.json', 'w'))
