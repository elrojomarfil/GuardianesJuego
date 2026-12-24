"""El estadio Feliciano Gambarte y la Ciudad alrededor: adonde se llega en el vuelo al norte (Cap. 2). Sale de las fotos que mandó Cris: la platea
con TOMBA en las butacas y los palcos arriba, la popular con la banda GODOY CRUZ, el tanque de agua, las piletas y las canchas del club, y detrás
las casas bajas de techo blanco, las calles arboladas, el shopping y los edificios del centro, hasta el pie de la cordillera.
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

MUESTRAS = int(os.environ.get('MUESTRAS', 64)); LADO, LW, LH = 2048, 2048, 1408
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
    'N': '10001 11001 10101 10011 10001 10001 10001', 'O': '01110 10001 10001 10001 10001 10001 01110', 'P': '11110 10001 10001 11110 10000 10000 10000', 'R': '11110 10001 10001 11110 10100 10010 10001', 'S': '01111 10000 10000 01110 00001 00001 11110', 'T': '11111 00100 00100 00100 00100 00100 00100',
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
        for i, u in ((0, -1), (len(P) - 1, 1)): # la punta, de hormigón, con el dibujo de los escalones
            if puntas[i > 0]: t = np.diff(P, axis=0)[-1 if i else 0]; t = t / np.linalg.norm(t) * u; cara(pt(i, e, y - sube), pt(i, e + entra, y - sube), pt(i, e, G), pt(i, e + entra, G), (t[0], 0, t[1]), liso(HOR), (0, 0, 1, .3), (0, 0, entra, 14))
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
    panel((-20, G - .55, 180), (860, 0, 0), (0, 0, -290), (0, -1, 0), tex(860, 290, pasto, .04), (0, 0, 1, .2))
    piso = tex(512, 128, lambda r, d: (r(0, 0, 512, 128, (150, 146, 138)), [r(x, 0, 1, 128, (132, 128, 122)) for x in range(0, 512, 32)], [r(0, y, 512, 1, (132, 128, 122)) for y in range(0, 128, 32)], [r(azar(0, 500), azar(0, 126), azar(3, 24), 2, (138, 132, 124)) for _ in range(90)]))
    P = lambda x0, x1, z0, z1, T=piso, y=G - .55: panel((x0, y, z1), (x1 - x0, 0, 0), (0, 0, z0 - z1), (0, -1, 0), T, (0, 0, 1, .2), (0, 0, min(T[2], x1 - x0), min(T[3], z1 - z0)))
    P(-60, -20, Z0, 180); P(840, 1060, Z0, 180); P(960, 1060, 180, 330); [P(x, x + 340, 180, 330) for x in (-60, 280, 620)]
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
    A = [(-24, 60), (-24, 128), (-19, 150), (-7, 170), (10, 183), (20, 188)]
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
    for a, b in (((-16, 60), (-16, 150)), ((808, 172), (966, 41))):
        n = 3; a, b = np.array(a, float), np.array(b, float)
        for i in range(n): p, q = a + (b - a) * i / n, a + (b - a) * (i + 1) / n; u = (q - p) / np.linalg.norm(q - p); cara((p[0], G - 13, p[1]), (q[0], G - 13, q[1]), (p[0], G - 3, p[1]), (q[0], G - 3, q[1]), (u[1], 0, -u[0]), al, (0, 0, 1, 0), (0, 0, min(64, np.linalg.norm(q - p)), 10))
    # las torres de luz, de hierro
    reja = tex(16, 128, lambda r, d: ([d.line((0, i, 15, i + 16), fill=(120, 124, 132), width=1) for i in range(0, 128, 16)], [d.line((15, i, 0, i + 16), fill=(98, 102, 110), width=1) for i in range(0, 128, 16)], [r(0, i, 16, 1, (140, 144, 152)) for i in range(0, 128, 16)], r(0, 0, 2, 128, (150, 154, 162)), r(14, 0, 2, 128, (150, 154, 162))), 0)
    foco = tex(34, 20, lambda r, d: (r(0, 0, 34, 20, (52, 56, 66)), [r(1 + a * 7, 1 + b * 6, 5, 4, (255, 250, 228)) for a in range(5) for b in range(3)]), 0)
    for x, z in ((-46, 322), (866, 322)):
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
    suelo(-390, -60, -110, 330, tex(330, 440, predio, .05))
    fr = lambda w, h: tex(w, h, lambda r, d: (r(0, 0, w, h, BL), r(0, 0, w, 3, AZ), [(r(a, 7, 9, 7, (70, 92, 116)), r(a, 7, 9, 2, (150, 178, 196))) for a in range(5, w - 9, 14)], [r(a, 18, 9, 8, (60, 80, 104)) for a in range(5, w - 9, 14) if h > 24], r(w // 2 - 14, 0, 28, h, AZ), r(w // 2 - 4, h - 10, 8, 10, (40, 46, 60))))
    caja(-370, G - 30, 150, 30, 262, 306, BL, f=fr(150, 30), t=liso((214, 216, 218))); caja(-206, G - 18, 86, 18, 268, 304, AZ, f=fr(86, 18), t=liso((196, 200, 206))); caja(-384, G - 12, 26, 12, 128, 150, CEL)
    x, z = -92, 214; ray = tex(48, 20, lambda r, d: [r(i, 0, 3, 20, AZ if i // 3 % 2 else BL) for i in range(0, 48, 3)], .03)
    for i in range(4): a = i * math.tau / 4 + .78; torre(x + math.cos(a) * 8, z + math.sin(a) * 8, G - 52, G, .8, 1, BL, 4, False)
    torre(x, z, G - 74, G - 54, 13, 13, BL, 12, False, ray); torre(x, z, G - 80, G - 74, 1, 14, AZ, 12); torre(x, z, G - 54, G - 50, 13, 5, osc(BL, .8), 12, False); torre(x, z, G - 50, G, 1.6, 1.6, BL, 6, False)
    for x in (-384, -276, -170, -66):
        for z in (104,): torre(x, z, G - 24, G, .4, .6, (170, 176, 186), 4, False); caja(x - 3, G - 26, 6, 3, z, z + 1, (236, 236, 226), m=(.5, 0, 1, 0))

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

PX, PZ, MZ = 212, 112, 92 # una cuadra con su calle, a lo ancho y a lo hondo, y lo hondo de la manzana sola
fin_x = lambda z: 800 + 236 * (1 + z / 400) + 80 # hasta dónde se llega a ver
libre = lambda x0, x1, z0, z1: not any(x0 < b and x1 > a and z0 < d and z1 > c for a, b, c, d in ((-396, 1060, -200, 338), (430, 1060, 930, 1262)))
def ciudad():
    arma(); ASF, VER = (84, 86, 92), (160, 154, 144); por = lambda x, z: grupo(f'ciudad{int((x - X0) // 530)}-{0 if z < 420 else 1 if z < 1000 else 2}')
    def manzana(r, d):
        r(0, 0, PX, MZ, (138, 126, 106)); r(0, 0, 188, 5, VER); r(0, MZ - 5, 188, 5, VER); r(0, 0, 4, MZ, VER); r(184, 0, 4, MZ, VER); [r(azar(6, 170), azar(8, 80), azar(5, 18), azar(3, 9), elige([(112, 118, 74), (150, 138, 118), (124, 114, 98), (96, 112, 66)])) for _ in range(46)]
        r(188, 0, 24, MZ, ASF); [r(199.5, y, 1, 6, (170, 168, 156)) for y in range(4, MZ, 13)]; [r(azar(188, 208), azar(0, MZ), 4, 2, osc(ASF, azar(.88, 1.12))) for _ in range(30)]; r(188, 0, 2, MZ, (62, 66, 60)); r(210, 0, 2, MZ, (62, 66, 60)) # las acequias
    MAN = [tex(PX, MZ, manzana) for _ in range(3)]
    def calle(r, d): r(0, 0, PX, 20, ASF); r(0, 0, 188, 2, (62, 66, 60)); r(0, 18, 188, 2, (62, 66, 60)); [r(a, 9.5, 7, 1, (170, 168, 156)) for a in range(4, 186, 14)]; [r(azar(0, 200), azar(2, 17), 6, 2, osc(ASF, azar(.88, 1.12))) for _ in range(30)]
    CAL = tex(PX, 20, calle)
    def avenida(r, d): # lo de adelante: vereda, dos manos con cantero y la acequia
        r(0, 0, PX, 140, ASF); r(0, 0, PX, 12, VER); r(0, 12, PX, 3, (54, 72, 74)); r(0, 66, PX, 12, (92, 116, 62)); r(0, 65, PX, 1, VER); r(0, 78, PX, 1, VER); r(0, 124, PX, 16, VER); r(0, 121, PX, 3, (54, 72, 74))
        [r(a, 39, 12, 1, (206, 204, 190)) for a in range(4, PX, 26)]; [r(a, 100, 12, 1, (206, 204, 190)) for a in range(4, PX, 26)]; [r(azar(0, 200), azar(16, 118), azar(4, 16), 2, osc(ASF, azar(.88, 1.12))) for _ in range(90)]; [r(azar(0, 206), azar(67, 77), 4, 1, osc((92, 116, 62), azar(.8, 1.2))) for _ in range(70)]
        [r(191 + i * 0, 18 + i * 6, 18, 3, (214, 214, 206)) for i in range(8)]; [r(191, 81 + i * 6, 18, 3, (214, 214, 206)) for i in range(7)]
    AVE = tex(PX, 140, avenida); Y = G - .55; piso = lambda x, x1, z, z1, T: panel((x, Y, z1), (x1 - x, 0, 0), (0, 0, z - z1), (0, -1, 0), T, (0, 0, 1, .15), (0, 0, T[2] * (x1 - x) / PX, T[3]))
    x = X0
    while x < 1500: # la avenida del frente
        if x + PX <= -390 or x >= 1060: por(x, 0); piso(x, x + PX, -110, 30, AVE)
        elif x < -390: por(x, 0); piso(x, -390, -110, 30, AVE)
        elif x < 1060 < x + PX: por(x, 0); piso(1060, x + PX, -110, 30, AVE)
        x += PX
    for f in range(20):
        z = 30 + f * PZ; x = X0; lejos = z > 900; muy = z > 1500
        while x < min(2500, fin_x(z)):
            por(x, z); den = z < 330 and x < 1060 and x + PX > -390
            if not den: piso(x, x + PX, z, z + MZ, MAN[int(R.integers(3))]); piso(x, x + PX, z + MZ, z + PZ, CAL)
            elif x < -390: piso(x, -390, z, z + MZ, MAN[0]); piso(x, -390, z + MZ, z + PZ, CAL)
            elif x + PX > 1060: piso(1060, x + PX, z, z + MZ, MAN[1]); piso(1060, x + PX, z + MZ, z + PZ, CAL)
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
                            if centro and R.random() < .3: edificio(a, zz, min(w, 34), min(d, 30), azar(56, 150))
                            elif not centro and z > 480 and not (400 < a < 1080 and z < 940) and R.random() < .02: edificio(a, zz, 32, 26, azar(44, 84))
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
    # la avenida: árboles bajos en el cantero, autos dejados de cualquier manera, faroles
    x = X0 + 12
    while x < 1420:
        por(x, 0)
        if x + 10 < -396 or x - 10 > 1060:
            if R.random() < .85: arbol(x, 25, azar(.8, 1.05), int(R.integers(0, 4)))
            if R.random() < .5: arbol(x + 8, -98, azar(.8, 1), int(R.integers(0, 4)))
            if R.random() < .34: auto(x + azar(-6, 6), elige((-70, -58, 0, 8)), azar(-.08, .08) + (azar(-1.2, 1.2) if R.random() < .25 else 0))
            if int(x / 26) % 5 == 0: torre(x, 29, G - 30, G, .5, .8, (120, 126, 134), 4, False); caja(x - 1, G - 31, 2, 1.4, 19, 30, (120, 126, 134)); caja(x - 1.5, G - 30, 3, 1.2, 17, 22, (250, 236, 200), m=(.6, 0, 1, 0))
        x += 26
    # el acceso, en alto, detrás de las primeras cuadras
    muro = tex(424, 15, lambda r, d: (r(0, 0, 424, 15, (170, 168, 164)), r(0, 0, 424, 3, (200, 200, 196)), [r(a, 3, 1, 12, (142, 140, 136)) for a in range(0, 424, 14)], r(188, 5, 26, 10, (30, 32, 38)), r(400, 5, 24, 10, (30, 32, 38)))); ruta = tex(424, 24, lambda r, d: (r(0, 0, 424, 24, (96, 98, 104)), r(0, 11, 424, 2, (190, 188, 180)), [(r(a, 5, 9, 1, BL), r(a, 18, 9, 1, BL)) for a in range(0, 424, 22)]))
    for i in range(9): x = X0 + i * 424; por(x, 700); caja(x, G - 16, 424, 16, 681, 701, f=muro, t=ruta, m=(0, 0, 1, .2)); [caja(x + azar(10, 400), G - 21, elige((9, 9, 22)), 5, zc, zc + 5, elige(AUTO), m=(0, 0, 1, 0)) for zc in (684, 692, 684)]
    # el shopping, con su playa
    grupo('ciudad4-2'); ch = tex(400, 60, lambda r, d: (r(0, 0, 400, 60, (196, 200, 202)), [r(a, 0, 2, 60, (166, 172, 178)) for a in range(0, 400, 10)], [r(a, b, 14, 6, (222, 226, 228)) for a in range(14, 390, 44) for b in (12, 36)]))
    fr = tex(400, 32, lambda r, d: (r(0, 0, 400, 32, (222, 208, 172)), r(0, 0, 400, 4, (164, 54, 44)), r(0, 22, 400, 10, (90, 104, 116)), [r(a, 22, 2, 10, (190, 178, 148)) for a in range(0, 400, 12)], r(150, 0, 100, 32, (164, 54, 44)), letrero(r, 'SHOPPING', 156, 9, BL, 2)))
    pl = tex(400, 60, lambda r, d: (r(0, 0, 400, 60, (104, 106, 112)), [r(a, b, 1, 9, (180, 180, 176)) for a in range(6, 396, 9) for b in (4, 24, 44)], [r(a + 2, b + 1, 6, 7, elige(AUTO)) for a in range(6, 390, 9) for b in (4, 24, 44) if R.random() < .5]))
    panel((440, G - .9, 1050), (610, 0, 0), (0, 0, -116), (0, -1, 0), pl, (0, 0, 1, 0)); caja(450, G - 46, 590, 46, 1060, 1250, (214, 200, 166), f=fr, t=ch, m=(0, 0, 1, .2))
    # la antena, colorada y blanca
    for x, z, h in ((250, 1130, 210), (-640, 1240, 170)): por(x, z); [torre(x, z, G - h * (i + 1) / 9, G - h * i / 9, 2.6 - i * .24, 2.9 - i * .24, ((206, 60, 48), BL)[i % 2], 4, False) for i in range(9)]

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
