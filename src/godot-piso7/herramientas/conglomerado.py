"""El Conglomerado, el jefe de la morgue (Cap. 5): copia la lámina que mandó Cris ("Mutación de grupo", 2026-12-27). Acá está el cuerpo: se modela con volúmenes
que se funden entre sí, cada uno atado a un hueso, y se arma en Blender con su esqueleto. Cómo se mueve está en conglomerado_anda.py, que además saca los dibujos.
    python herramientas/conglomerado.py [grano]     arma modelos/conglomerado.blend (grano: tamaño del detalle en píxeles; .5, el definitivo)
Casi todo se ubica con R(x, y): el punto de la lámina, mirándola de 2000 de ancho. Una unidad es un píxel del juego; x a la derecha, z para arriba, -y hacia la cámara."""
import json, math, os, sys
import numpy as np
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'); BLEND = f'{D}/modelos/conglomerado.blend'
S = 6.04 # píxeles de la lámina por unidad: la persona de 1,80 mide 48
def R(x, y, hondo=0.): return np.array(((x - 1000) / S, hondo, (1045 - y) / S))
hexa = lambda h: np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], 'f4') / 255
CARNE, CARNE2, HONDO, GENTE, GRIS, HUESO, VERDE, NODO, PANO, PELO, UNA = map(hexa, ('6f5d69', '4d3b49', '22101a', '918880', '605a5e', 'd0c29c', '2a7a48', '4ce080', '3a4452', '2c211c', '9c8458'))

# ---------- los huesos: nombre: (padre, dónde nace, hacia dónde va) ----------
HUESOS = {}
def hueso(n, padre, a, b): HUESOS[n] = (padre, np.asarray(a, float), np.asarray(b, float)); return n
hueso('raiz', None, R(1010, 1040), R(1010, 940)); hueso('cadera', 'raiz', R(1010, 800), R(1010, 700)); hueso('torso', 'cadera', R(1010, 690), R(1010, 420)); hueso('panza', 'cadera', R(1000, 640, -8), R(1000, 760, -14))
hueso('brazoI', 'torso', R(790, 360), R(555, 500, -5)); hueso('anteI', 'brazoI', R(555, 500, -5), R(465, 660, -10)); hueso('manoI', 'anteI', R(465, 660, -10), R(440, 750, -12))
hueso('brazoD', 'torso', R(1270, 400), R(1430, 535, -5)); hueso('anteD', 'brazoD', R(1430, 535, -5), R(1555, 628, -10)); hueso('manoD', 'anteD', R(1555, 628, -10), R(1610, 690, -12))
hueso('musloI', 'cadera', R(880, 750), R(780, 850, -3)); hueso('piernaI', 'musloI', R(780, 850, -3), R(757, 985, -3)); hueso('pieI', 'piernaI', R(757, 985, -3), R(735, 1040, -10))
hueso('musloD', 'cadera', R(1180, 750), R(1250, 870, -3)); hueso('piernaD', 'musloD', R(1250, 870, -3), R(1262, 985, -4))
hueso('cara', 'torso', R(1110, 340, -22), R(1150, 420, -32)); hueso('quijada', 'cara', R(1108, 385, -26), R(1140, 465, -34))
hueso('sentado', 'pieI', R(690, 960, -2), R(690, 860, -2)); hueso('sentP', 'sentado', R(650, 950, -5), R(572, 878, -6)); hueso('sentQ', 'sentP', R(572, 878, -6), R(440, 1010, -8))
hueso('rastra', 'piernaD', R(1255, 975, -8), R(1330, 960, -16)); hueso('mujer', 'rastra', R(1350, 930, -4), R(1450, 930, -6)); hueso('atras', 'piernaD', R(1340, 920, 6), R(1385, 860, 8))

# ---------- los volúmenes ----------
class Molde:
    def __init__(s): s.p = []
    def cono(s, a, b, ra, rb, ha, hb=None, color=CARNE, k=1.2): s.p.append(('c', np.asarray(a, 'f4'), np.asarray(b, 'f4'), ra, rb, ha, hb or ha, color, k))
    def huevo(s, c, r, h, color=CARNE, k=4.): s.p.append(('h', np.asarray(c, 'f4'), np.asarray(r, 'f4'), 0, 0, h, h, color, k))
    def cadena(s, pts, rs, hs, color=CARNE, k=1.2):
        for i in range(len(pts) - 1): s.cono(pts[i], pts[i + 1], rs[i], rs[i + 1], hs[i], hs[i + 1], color, k)
def dist(q, P):
    """A qué distancia está cada punto de P del volumen q, y qué tan cerca de su segunda punta."""
    if q[0] == 'h': v = np.linalg.norm((P - q[1]) / q[2], axis=-1); return (v - 1) * q[2].min(), np.zeros(P.shape[:-1], 'f4')
    a, b = q[1], q[2]; d = b - a; t = np.clip(((P - a) @ d) / max(1e-6, d @ d), 0, 1); return np.linalg.norm(P - a - t[..., None] * d, axis=-1) - (q[3] + (q[4] - q[3]) * t), t
class Grilla:
    def __init__(s, lo, hi, g):
        s.lo, s.g = np.array(lo, 'f4'), g; s.n = np.ceil((np.array(hi) - lo) / g).astype(int) + 1; s.d = np.full(s.n, 30., 'f4'); s.ejes = [s.lo[i] + g * np.arange(s.n[i], dtype='f4') for i in range(3)]
    def caja(s, lo, hi): i = np.maximum(0, np.floor((lo - s.lo) / s.g).astype(int)); j = np.minimum(s.n, np.ceil((hi - s.lo) / s.g).astype(int) + 1); w = tuple(slice(a, max(a, b)) for a, b in zip(i, j)); return w, np.stack(np.meshgrid(*[e[v] for e, v in zip(s.ejes, w)], indexing='ij'), -1)
    def suma(s, q, saca=False):
        k = q[8]; m = k * 1.5 + 2; r = q[2] if q[0] == 'h' else max(q[3], q[4]); lo, hi = (q[1] - r, q[1] + r) if q[0] == 'h' else (np.minimum(q[1], q[2]) - r, np.maximum(q[1], q[2]) + r); w, P = s.caja(lo - m, hi + m)
        if 0 in P.shape: return
        d = dist(q, P)[0]; e = s.d[w]
        if saca: h = np.maximum(k - np.abs(-d - e), 0) / k; s.d[w] = np.maximum(e, -d) + h * h * k * .25
        else: h = np.maximum(k - np.abs(d - e), 0) / k; s.d[w] = np.minimum(e, d) - h * h * k * .25
    def malla(s):
        from skimage.measure import marching_cubes
        v, f, n, _ = marching_cubes(s.d, 0., gradient_direction='ascent'); i = np.clip(np.round(v[:50] ).astype(int), 1, s.n - 2)
        sale = sum(float(n[k] @ [s.d[tuple(a + e)] - s.d[tuple(a - e)] for e in np.eye(3, dtype=int)]) for k, a in enumerate(i)); return v.astype('f4') * s.g + s.lo, f[:, ::-1], n * (1 if sale > 0 else -1)
    def frente(s, x, z, desde=0):
        """La profundidad de la piel que se ve en (x, z)."""
        i, j = (int(round((a - l) / s.g)) for a, l in ((x, s.lo[0]), (z, s.lo[2]))); c = s.d[np.clip(i, 0, s.n[0] - 1), :, np.clip(j, 0, s.n[2] - 1)] < 0; return float(s.ejes[1][c.argmax()]) if c.any() else 0.

def azar(P, semilla=0):
    """Ruido suave, de -1 a 1."""
    i = np.floor(P).astype('i8'); f = P - i; f = f * f * (3 - 2 * f); out = 0
    for c in range(8):
        o = np.array([c >> 2 & 1, c >> 1 & 1, c & 1]); q = i + o; h = (q[..., 0] * 73856093 ^ q[..., 1] * 19349663 ^ q[..., 2] * 83492791 ^ semilla * 2654435761) & 0x7fffffff; h = (h * 1103515245 + 12345 >> 8) & 0xffff
        out = out + h / 32767.5 * np.prod(np.where(o, f, 1 - f), -1)
    return out - 1
def celdas(P, semilla=0):
    """Celdas: la distancia al borde entre dos (0 en el borde): de ahí salen las hebras."""
    i = np.floor(P).astype('i8'); d1 = np.full(P.shape[:-1], 9.); d2 = d1.copy()
    for c in range(27):
        q = i + np.array([c // 9 - 1, c // 3 % 3 - 1, c % 3 - 1]); h = [((q[..., 0] * 73856093 ^ q[..., 1] * 19349663 ^ q[..., 2] * 83492791 ^ (semilla + 7 * a) * 2654435761) & 0x7fffffff) * 1103515245 + 12345 >> 8 & 0xffff for a in (1, 2, 3)]
        d = np.linalg.norm(q + np.stack(h, -1) / 65535 - P, axis=-1); d2 = np.where(d < d1, d1, np.minimum(d2, d)); d1 = np.minimum(d1, d)
    return d2 - d1
suave = lambda x, a, b: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))

M = Molde(); MASA = Molde(); BOCAS = Molde()
def huevo(x, y, h, rx, ry, rz, b, k=7., c=CARNE): MASA.huevo(R(x, y, h), (rx / S, ry, rz / S), b, c, k)
def tira(pts, rs, hs, k=4., c=CARNE, m=None): (m or MASA).cadena([R(*p) for p in pts], [r / S for r in rs], hs, c, k)
def masa():
    huevo(1010, 390, 0, 265, 25, 190, 'torso'); huevo(1000, 262, 3, 205, 20, 105, 'torso'); huevo(800, 365, 0, 135, 19, 112, 'torso', 9); huevo(1265, 390, 0, 115, 19, 112, 'torso', 9)
    huevo(1010, 640, 2, 190, 21, 190, 'cadera', 8); huevo(1010, 785, 2, 185, 18, 75, 'cadera', 8); huevo(925, 480, -13, 175, 12, 72, 'torso', 4); huevo(1000, 705, -12, 100, 14, 92, 'panza', 3)
    for x, y, r in ((900, 215, 60), (1050, 200, 60), (830, 300, 62), (1090, 265, 52), (1240, 320, 55), (1180, 250, 55)): huevo(x, y, -8, r, 12, r * .8, 'torso', 3) # bultos: espaldas y hombros de los que quedaron adentro
    tira([(780, 360, 0), (690, 425, -3), (620, 465, -4), (555, 500, -5), (502, 590, -8), (466, 665, -10), (442, 732, -12)], [100, 86, 84, 86, 78, 56, 46], ['brazoI'] * 3 + ['brazoI', 'anteI', 'manoI', 'manoI']); tira([(730, 470, -8), (640, 500, -8)], [58, 50], ['brazoI'] * 2, 2.5)
    tira([(1270, 400, 0), (1350, 470, -3), (1430, 535, -5), (1490, 578, -7), (1555, 628, -10), (1592, 664, -12)], [104, 92, 80, 70, 50, 40], ['brazoD', 'brazoD', 'brazoD', 'anteD', 'manoD', 'manoD']); tira([(1330, 520, -9), (1390, 535, -9)], [52, 44], ['brazoD'] * 2, 2.5)
    tira([(885, 750, 0), (810, 800, -3), (780, 865, -3), (764, 940, -3), (752, 1000, -4)], [98, 96, 80, 60, 52], ['musloI', 'musloI', 'piernaI', 'piernaI', 'pieI']); huevo(735, 1012, -9, 72, 11, 30, 'pieI', 3)
    for i in range(5): x = 677 + i * 31; tira([(x + 8 - i * 3, 1010, -15), (x, 1026, -21 - (i in (2, 3, 4)) * 1.5)], [19 + i * 1.5, 16 + i * 2], ['pieI'] * 2, 1.2)
    tira([(1175, 760, 0), (1230, 815, -3), (1250, 885, -3), (1258, 965, -4)], [98, 96, 80, 66], ['musloD', 'musloD', 'piernaD', 'piernaD'])
UNAS = [] # las garras: (base, medio, punta, radio, hueso)
def dedo(mano, n, pts, r, una):
    a, b = f'{n}a', f'{n}b'; p = [R(*q) for q in pts]; hueso(a, mano, p[0], p[1]); hueso(b, a, p[1], p[2]); r = r / S
    MASA.cadena(p, [r * 1.02, r * .86, r * .62], [a, b, b], CARNE, 1.); MASA.huevo(p[1], (r * 1.08,) * 3, a, CARNE, .8); MASA.huevo(p[0], (r * 1.25,) * 3, mano, CARNE, 1.2); e = R(*una); UNAS.append((p[2], p[2] + (p[2] - p[1]) * .3 * .5 + (e - p[2]) * .45, p[2] + (e - p[2]) * 1.22, r * .62, b))
def manos():
    for i, (p, u) in enumerate((([(385, 715, -13), (327, 768, -15), (311, 826, -17)], (322, 868, -18)), ([(412, 745, -17), (366, 822, -21), (376, 862, -23)], (420, 890, -25)), ([(456, 750, -18), (452, 818, -22), (467, 850, -24)], (505, 873, -25)), ([(495, 700, -13), (563, 728, -15), (571, 785, -17)], (546, 836, -17)), ([(440, 735, -5), (412, 808, -2), (448, 832, -2)], (493, 800, -3)))): dedo('manoI', f'dI{i}', p, 25 if i < 4 else 20, u)
    for i, (p, u) in enumerate((([(1562, 676, -15), (1520, 706, -18), (1508, 735, -20)], (1527, 766, -21)), ([(1625, 672, -15), (1683, 698, -17), (1696, 742, -18)], (1692, 782, -18)), ([(1622, 695, -16), (1656, 752, -20), (1638, 786, -21)], (1596, 810, -21)), ([(1592, 690, -6), (1600, 745, -3), (1578, 768, -3)], (1545, 758, -3)))): dedo('manoD', f'dD{i}', p, 23 if i < 3 else 19, u)

# los brazos de la gente: (nombre, de qué hueso cuelga, hombro, codo, muñeca, punta de los dedos, grosor, cuánto abre los dedos, color)
BRAZOS = [('b0', 'torso', (838, 250, -6), (757, 203, -9), (690, 190, -12), (632, 192, -14), 1., 1., GENTE), ('b1', 'torso', (1150, 222, -2), (1172, 165, -3), (1215, 135, -5), (1252, 112, -6), .95, 1., GENTE),
    ('b2', 'torso', (1225, 345, -14), (1312, 292, -17), (1385, 280, -19), (1450, 278, -20), 1.05, 1., GENTE), ('b3', 'torso', (925, 335, -26), (915, 385, -33), (962, 432, -32), (983, 478, -31), 1.05, .9, GENTE),
    ('b4', 'torso', (1190, 318, -21), (1255, 372, -25), (1222, 455, -28), (1205, 512, -29), 1.05, .9, GENTE), ('b5', 'cadera', (815, 560, -6), (722, 598, -9), (676, 672, -12), (650, 735, -13), 1.1, .8, CARNE),
    ('b6', 'cadera', (1235, 580, -5), (1300, 632, -8), (1338, 690, -10), (1364, 752, -11), 1.05, .8, CARNE), ('b7', 'panza', (822, 648, -13), (868, 668, -21), (905, 672, -25), (945, 690, -27), .9, .9, GENTE),
    ('b8', 'torso', (1215, 560, -22), (1160, 595, -31), (1105, 538, -31), (1062, 505, -30), 1., 1., GENTE), ('b9', 'anteD', (1455, 545, -12), (1520, 512, -16), (1590, 492, -17), (1662, 478, -18), 1.05, 1., CARNE),
    ('b10', 'anteD', (1530, 600, 2), (1585, 597, 4), (1640, 585, 4), (1690, 578, 4), .75, 1., GRIS), ('b11', 'panza', (1215, 650, -14), (1200, 700, -20), (1150, 715, -23), (1100, 715, -24), .95, .7, GENTE),
    ('b12', 'sentado', (700, 870, -8), (703, 795, -13), (757, 752, -19), (805, 735, -21), .9, 1., GENTE), ('b13', 'piernaI', (842, 880, 0), (888, 935, -2), (890, 995, -4), (925, 1032, -7), .9, 1., GENTE),
    ('b14', 'rastra', (1215, 955, -14), (1130, 960, -18), (1172, 1022, -22), (1235, 1052, -26), 1.15, 1., GENTE), ('b15', 'rastra', (1385, 960, -14), (1438, 988, -18), (1415, 1025, -22), (1378, 1052, -25), 1.1, 1., GENTE),
    ('b16', 'mujer', (1505, 925, -5), (1562, 885, -6), (1600, 955, -9), (1652, 1002, -11), 1., 1., GENTE)]
def brazos():
    for n, padre, a, b, c, d, g, abre, col in BRAZOS:
        a, b, c, d = (R(*q) for q in (a, b, c, d)); hueso(n, padre, a, b); hueso(n + 'b', n, b, c); hueso(n + 'c', n + 'b', c, d); al = c + (d - c) * .3; col2 = col * .86 + CARNE2 * .14
        M.cadena([a, a + (b - a) * .45, b], [3.7 * g, 3.3 * g, 2.5 * g], [n] * 3, col, 2.); M.huevo(b, (2.7 * g,) * 3, n, col, .8); M.cadena([b, b + (c - b) * .3, c], [2.4 * g, 2.6 * g, 1.6 * g], [n, n + 'b', n + 'b'], col, .8); M.cadena([c, al], [1.6 * g, 2.1 * g], [n + 'c'] * 2, col2, .8)
        e = (d - c) / np.linalg.norm(d - c); l = np.cross(e, (0, 1, 0)); l /= max(.2, np.linalg.norm(l)); w = np.cross(l, e); L = np.linalg.norm(d - al) # e: hacia los dedos; l: a lo ancho
        for i in range(5):
            q = (i - 1.6) / 2.4; o = al + l * q * 2.1 * g - e * (.9 * (i == 4) + .5 * abs(q)); f = e + l * q * .95 * abre; f /= np.linalg.norm(f); t = L * (.68 if i < 4 else .5) * (1.12 - .2 * abs(q)); m = o + f * t + w * .5; z = m + (f * .75 - w * .55 * (1 if w[1] < 0 else -1) + e * .15) * t * .85
            M.cadena([o, m, z], [.84 * g, .74 * g, .42 * g], [n + 'c'] * 3, col2, .45)

# las cabezas: (nombre, hueso, centro, alto en la lámina, mira a la izquierda (+) o a la derecha, para abajo, ladeada, pelo, boca, color, cuello hacia)
CABEZAS = [('k0', 'torso', (890, 172, -9), 100, 28, -8, -8, 'corto', .9, GENTE, (905, 250, -6)), ('k1', 'torso', (724, 305, -17), 102, 22, 4, 6, 'medio', .6, GENTE, (765, 370, -12)), ('k2', 'torso', (915, 280, -24), 78, -12, 10, 32, '', .5, CARNE * .6 + GENTE * .4, (925, 310, -16)),
    ('k3', 'torso', (974, 252, -29), 118, 14, -4, -4, '', 1.15, GENTE, (985, 350, -22)), ('k4', 'torso', (1080, 190, -17), 78, -14, -30, -12, '', .8, CARNE * .7 + GENTE * .3, (1085, 225, -10)), ('k5', 'torso', (1203, 245, -20), 98, -20, 6, 8, '', .8, GENTE, (1200, 320, -14)),
    ('k6', 'brazoD', (1362, 385, -20), 104, -32, 4, 10, 'corto', .85, GENTE, (1330, 450, -14)), ('k7', 'torso', (1200, 522, -31), 100, -28, 8, -14, '', .6, GENTE, (1215, 590, -22)), ('k8', 'cadera', (775, 652, 9), 92, 40, 0, 4, '', .3, GRIS, (800, 710, 8)),
    ('k9', 'musloI', (738, 738, 10), 74, 40, 0, 0, '', .3, GRIS, (770, 780, 8)), ('k10', 'musloD', (1252, 708, 9), 78, -20, 0, -4, '', .3, GRIS, (1240, 760, 8)), ('k11', 'panza', (1114, 736, -30), 102, -10, 2, -6, '', .75, GENTE, (1130, 800, -18)),
    ('k12', 'musloI', (792, 826, -25), 96, -4, -2, 2, 'ralo', 1.05, GENTE * .75 + CARNE * .25, (790, 880, -14)), ('k13', 'sentado', (682, 824, -12), 90, -8, -2, -8, 'ralo', .9, GENTE, (695, 890, -7)), ('k14', 'rastra', (1312, 946, -30), 104, -22, 2, -10, 'corto', .8, GENTE, (1290, 985, -17)),
    ('k15', 'mujer', (1474, 934, -17), 96, -8, 20, -6, 'largo', .5, GENTE * .8, (1440, 940, -8)), ('k16', 'atras', (1390, 828, 3), 86, -18, -2, -6, 'ralo', .85, GENTE, (1375, 890, 5))]
def gente():
    T = lambda pts, rs, h, c=GENTE, k=2.: M.cadena([R(*p) for p in pts], [r / S for r in rs], h if isinstance(h, list) else [h] * len(pts), c, k)
    T([(985, 330, -20), (985, 390, -18)], [52, 60], 'torso', GENTE * .6 + CARNE * .4, 4.); T([(925, 335, -24), (1035, 340, -22)], [26, 26], 'torso', GENTE * .7 + CARNE * .3, 2.5)
    T([(690, 890, -4), (680, 950, -4)], [44, 46], 'sentado'); T([(655, 955, -6), (572, 880, -9)], [40, 34], ['sentado', 'sentP'], PANO, 1.); T([(572, 880, -9), (535, 930, -9), (450, 1010, -9)], [27, 27, 15], 'sentQ', GENTE, 1.); T([(450, 1012, -9), (418, 1022, -13)], [14, 11], 'sentQ', GENTE, 1.)
    T([(660, 980, -10), (575, 995, -14)], [40, 34], 'sentado', PANO, 1.); T([(575, 995, -14), (650, 1020, -16)], [30, 20], 'sentado', PANO, 1.)
    T([(1255, 975, -8), (1300, 985, -15), (1340, 975, -14)], [50, 52, 44], 'rastra', GENTE * .7 + CARNE * .3, 3.); T([(1215, 955, -14), (1385, 962, -14)], [30, 28], 'rastra', GENTE, 2.); T([(1340, 945, -2), (1410, 940, -4), (1480, 935, -5)], [42, 46, 32], 'mujer', GENTE * .85, 2.)
    T([(1330, 930, 5), (1365, 890, 6)], [44, 42], 'atras'); T([(1320, 900, 5), (1430, 890, 5)], [22, 20], 'atras')
    for n, h, c, alto, *_r, col, cu in CABEZAS: hueso(n, h, R(*c) - (0, 0, .25 * alto / S), R(*c) + (0, 0, .5 * alto / S)); hueso(n + 'm', n, R(*c), R(*c) - (0, 0, .4 * alto / S)); a, b = R(*c) + (0, 1.5, -.28 * alto / S), R(*cu); r = .22 * alto / S; T2 = (a + b) / 2; M.cadena([a, T2, b], [r, r * 1.05, r * 1.35], [n, n, h], col, 2.)

# dónde la carne está abierta en hebras: (centro, radio en x y en z)
REDES = [((1065, 400), (105, 130)), ((1235, 430), (70, 90)), ((505, 610), (110, 110)), ((440, 700), (80, 60)), ((560, 470), (60, 60)), ((1500, 590), (110, 80)), ((1010, 610), (185, 85)), ((770, 915), (75, 100)), ((1235, 890), (80, 75)), ((880, 770), (50, 70)), ((1160, 780), (60, 60)), ((640, 420), (60, 60))]
NODOS = [(792, 307, 21), (788, 350, 17), (842, 346, 20), (878, 264, 15), (660, 396, 12), (683, 426, 9), (523, 478, 27), (500, 512, 12), (543, 502, 15), (562, 518, 14), (548, 462, 10), (447, 616, 19), (478, 608, 7), (1050, 250, 22), (1092, 245, 24), (1145, 266, 13), (1022, 268, 11), (1062, 285, 12), (1135, 297, 7), (1301, 404, 14), (1381, 474, 11), (1455, 515, 12), (1470, 540, 14), (1556, 603, 11), (970, 646, 23), (924, 662, 17), (950, 698, 21), (985, 692, 19), (1019, 700, 22), (990, 738, 24), (1016, 668, 9), (1047, 782, 19), (1252, 765, 27), (845, 756, 9), (1080, 212, 9)]
VENAS = [((792, 307), (770, 335), (745, 350)), ((842, 346), (862, 375), (885, 410), (905, 455)), ((885, 410), (900, 432), (925, 450)), ((842, 346), (822, 375), (800, 392)), ((683, 426), (712, 455), (708, 490), (690, 512)), ((712, 455), (745, 440), (752, 420)), ((708, 490), (735, 492), (745, 470)), ((523, 478), (490, 560), (447, 616), (450, 680), (430, 720)), ((562, 518), (575, 560), (590, 600)), ((1050, 250), (1015, 240)), ((1050, 250), (1062, 285), (1040, 300)), ((1092, 245), (1130, 262), (1145, 266)),
    ((1301, 404), (1290, 430), (1270, 445)), ((1381, 474), (1352, 500), (1325, 520)), ((1352, 500), (1370, 525), (1400, 530)), ((1470, 540), (1500, 575), (1556, 603)), ((970, 646), (955, 600), (948, 570)), ((985, 692), (1040, 640), (1090, 575)), ((950, 698), (920, 720), (900, 700)), ((990, 738), (1040, 740), (1060, 700)), ((960, 505), (990, 490), (1015, 492), (1025, 482)), ((1252, 765), (1215, 790), (1190, 835), (1160, 820)), ((1190, 835), (1200, 870)), ((1252, 765), (1290, 800), (1300, 830)), ((845, 756), (870, 790), (875, 850)), ((845, 756), (820, 745))]
COSTILLAS = [((885, 530), (925, 572), (985, 585), (1050, 575)), ((890, 560), (930, 602), (985, 612), (1030, 605)), ((895, 595), (925, 628), (955, 630)), ((965, 580), (940, 640), (930, 700)), ((1050, 575), (1040, 610), (1000, 640)), ((1085, 560), (1045, 620), (1020, 660))]
TORAX = [((1095, 572 + 21 * i), (1080 + 4 * i, 592 + 21 * i), (1125, 612 + 19 * i), (1160, 598 + 17 * i)) for i in range(5)] + [((1205, 585 + 20 * i), (1200, 610 + 18 * i), (1180, 612 + 17 * i), (1160, 598 + 17 * i)) for i in range(4)] + [((1160, 580), (1163, 630), (1168, 690))]
# los tentáculos verdes, los conductos que cuelgan y lo que chorrea: (puntos, radio, color, hueso)
LARGOS = [([(1235, 250, -4), (1268, 235, -5), (1262, 200, -5), (1285, 188, -5), (1297, 208, -5)], 6, VERDE, 'torso'), ([(1240, 300, -10), (1262, 278, -12), (1268, 240, -12)], 5.5, VERDE, 'torso'), ([(1030, 175, -3), (1028, 150, -3), (1008, 135, -3)], 5, VERDE, 'torso'), ([(845, 230, -2), (832, 212, -2), (830, 192, -2)], 4, VERDE, 'torso'), ([(1290, 760, -14), (1322, 775, -12), (1325, 815, -8)], 8, VERDE, 'musloD'),
    ([(690, 370, 3), (620, 350, 4), (580, 370, 4), (575, 420, 4), (610, 440, 3)], 6, CARNE2, 'brazoI'), ([(560, 420, 2), (515, 415, 2), (500, 450, 1), (500, 500, 0)], 9, CARNE2, 'brazoI'), ([(490, 500, -2), (425, 512, -2), (420, 560, -4), (450, 610, -6)], 10, CARNE2, 'anteI'), ([(425, 570, -6), (398, 620, -8), (400, 690, -10)], 9, CARNE2, 'anteI'),
    ([(640, 540, 0), (670, 565, 1), (715, 555, 1), (725, 515, 1)], 6, GRIS, 'brazoI'), ([(575, 610, 0), (610, 645, 0), (650, 590, 0), (655, 530, 0)], 6, GRIS, 'brazoI'), ([(1390, 430, 2), (1430, 425, 2), (1450, 450, 2), (1445, 490, 0)], 7, CARNE2, 'brazoD'), ([(1460, 470, 2), (1520, 460, 3), (1560, 500, 3), (1560, 560, 2)], 8, CARNE2, 'anteD'), ([(1300, 520, 1), (1315, 590, 2), (1355, 600, 2), (1375, 560, 1)], 7, GRIS, 'brazoD'), ([(1370, 570, 0), (1385, 640, 1), (1440, 660, 0), (1470, 610, -1)], 7, GRIS, 'anteD'),
    ([(1465, 520, -17), (1440, 560, -19), (1455, 620, -20), (1500, 640, -18), (1520, 620, -16)], 10, CARNE2, 'anteD'), ([(1430, 640, 1), (1445, 700, 1), (1448, 770, 1)], 4.5, VERDE, 'anteD'), ([(595, 540, -10), (600, 610, -10), (602, 680, -10)], 4, VERDE, 'anteI'), ([(1240, 600, 2), (1235, 650, 2), (1225, 680, 2)], 5, VERDE, 'cadera')] + [([(x, 835, -5 - 3 * (x % 3)), (x + 2, 850 + l * .6, -5 - 3 * (x % 3)), (x - 2, 850 + l, -5 - 3 * (x % 3))], 4, CARNE2, 'cadera') for x, l in ((925, 30), (950, 62), (972, 40), (1000, 25), (1030, 55), (1062, 34), (1090, 48), (900, 22))]

def curva(P, n=8):
    P = np.array(P, float); P = np.vstack([2 * P[0] - P[1], P, 2 * P[-1] - P[-2]]); o = []
    for i in range(1, len(P) - 2):
        a, b, c, d = P[i - 1:i + 3]; o += [.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3) for t in np.arange(n) / n]
    return np.array(o + [P[-2]])
def tubo(P, r, lados=8):
    """Un tubo por esos puntos; r: el radio en cada uno."""
    P = np.asarray(P, float); n = len(P); t = np.gradient(P, axis=0); t /= np.linalg.norm(t, axis=1, keepdims=True) + 1e-9; u = np.cross(t[0], (.31, .9, .2)); V = []
    for i in range(n): u = u - t[i] * (u @ t[i]); u /= np.linalg.norm(u) + 1e-9; w = np.cross(t[i], u); a = 2 * np.pi * np.arange(lados) / lados; V.append(P[i] + r[i] * (np.cos(a)[:, None] * u + np.sin(a)[:, None] * w))
    F = [(i * lados + k, i * lados + (k + 1) % lados, (i + 1) * lados + (k + 1) % lados, (i + 1) * lados + k) for i in range(n - 1) for k in range(lados)]; V = np.vstack(V + [P[:1], P[-1:]]); c = n * lados
    q = [(a, b, d) for a, b, d, e in F] + [(a, d, e) for a, b, d, e in F] + [(c, (k + 1) % lados, k) for k in range(lados)] + [(c + 1, c - lados + k, c - lados + (k + 1) % lados) for k in range(lados)]; return V, np.array(q)
def bolita(c, r, n=14):
    r = np.broadcast_to(r, 3); V = [(0, 0, 1)] + [(math.sin(a) * math.cos(b), math.sin(a) * math.sin(b), math.cos(a)) for a in (math.pi * i / n for i in range(1, n)) for b in (2 * math.pi * k / (2 * n) for k in range(2 * n))] + [(0, 0, -1)]; m = 2 * n; F = [(0, 1 + k, 1 + (k + 1) % m) for k in range(m)]
    for i in range(n - 2): b = 1 + i * m; F += [(b + k, b + m + k, b + m + (k + 1) % m) for k in range(m)] + [(b + k, b + m + (k + 1) % m, b + (k + 1) % m) for k in range(m)]
    b = 1 + (n - 2) * m; F += [(b + k, len(V) - 1, b + (k + 1) % m) for k in range(m)]; return np.array(V) * r + c, np.array(F)

SUELTOS = [('mujer', 'b16', 'b16b', 'b16c', 'k15', 'k15m'), ('sentado', 'sentP', 'sentQ', 'b12', 'b12b', 'b12c', 'k13', 'k13m'), ('atras', 'k16', 'k16m')] # los que se le desprenden en la pelea, con sus huesos
class Todo:
    """Junta las mallas con su color (rgb), sus datos (brillo, luz propia, si es nódulo) y el peso de cada hueso (cuatro por punto)."""
    def __init__(s): s.V, s.F, s.C, s.Q, s.H, s.W, s.n, s.nom = [], [], [], [], [], [], 0, None; s.nodos = [] # y dónde está cada nódulo, con sus huesos
    def mete(s, V, F, C, Q, H, W=None):
        n = len(V); s.V.append(np.asarray(V, 'f4')); s.F.append(np.asarray(F) + s.n); s.n += n; s.C.append(np.broadcast_to(C, (n, 3)).astype('f4')); s.Q.append(np.broadcast_to(Q, (n, 3)).astype('f4'))
        if isinstance(H, str): H = np.full((n, 4), s.nom.index(H)); W = np.tile((1., 0, 0, 0), (n, 1))
        s.H.append(H); s.W.append(W)
    def quien(s):
        """0: el cuerpo; 1, 2 y 3: los que se despegan (SUELTOS)."""
        W, H = np.concatenate(s.W), np.concatenate(s.H); d = np.zeros((len(W), len(SUELTOS) + 1)); de = np.array([next((i + 1 for i, g in enumerate(SUELTOS) if n in g), 0) for n in s.nom]); np.add.at(d, (np.arange(len(W))[:, None], de[H]), W); return d.argmax(1)

def pesos(V, prims, nom, ancho=1.3):
    """De quién es cada punto: cuanto más cerca de un volumen, más se mueve con su hueso y más toma su color."""
    A = np.zeros((len(V), len(nom)), 'f4'); C = np.zeros((len(V), 3), 'f4'); T = np.full(len(V), 1e-9, 'f4')
    for q in prims:
        r = (q[2] if q[0] == 'h' else max(q[3], q[4])) + 8; lo, hi = (q[1] - r, q[1] + r) if q[0] == 'h' else (np.minimum(q[1], q[2]) - r, np.maximum(q[1], q[2]) + r); i = np.where(((V > lo) & (V < hi)).all(1))[0]
        if not len(i): continue
        d, t = dist(q, V[i]); w = np.exp(-np.maximum(d, -1.) / ancho); A[i, nom.index(q[5])] += w * (1 - t); A[i, nom.index(q[6])] += w * t; C[i] += w[:, None] * q[7]; T[i] += w
    H = np.argsort(-A, 1)[:, :4]; W = np.take_along_axis(A, H, 1); W[W < .02 * W[:, :1]] = 0; return H, W / np.maximum(1e-9, W.sum(1, keepdims=True)), C / T[:, None]

def fibras(V):
    """Las fibras del músculo (-1 a 1) y los tendones que sobresalen (0 a 1), a lo largo de lo que tengan debajo."""
    A = np.zeros(len(V)); T = np.full(len(V), 1e-6); X = np.zeros(len(V)); c0 = R(1130, 380); w = np.exp(-np.maximum(np.min([dist(q, V)[0] for q in MASA.p if q[0] == 'h' and q[5] in ('torso', 'cadera', 'panza')], 0), -2) / 2.5); a = np.arctan2(V[:, 2] - c0[2], V[:, 0] - c0[0]) + azar(V * .05, 61) * .35; r = np.hypot(V[:, 2] - c0[2], V[:, 0] - c0[0]); on = lambda x, n, f: np.sin(x * n + azar(V * .07, f) * 2.2); pico = lambda x, n, f: suave(np.abs(np.cos(x * n / 2 + azar(V * .045, f) * 2.4)), .955, .995) * suave(azar(V * .035, f + 1), -.35, .15)
    A += w * on(a, 34, 62); X += w * pico(a, 15, 63) * suave(r, 14, 24); T += w
    for q in MASA.p:
        if q[0] != 'c' or q[5] in ('torso', 'pieI') or q[5][0] == 'd': continue
        e = (q[2] - q[1]) / np.linalg.norm(q[2] - q[1]); u = np.cross(e, (0, 1, 0)); u /= np.linalg.norm(u); v = np.cross(u, e); d, t = dist(q, V); P = V - q[1]; b = np.arctan2(P @ v, P @ u); w = np.exp(-np.maximum(d, -2) / 1.6); A += w * on(b, 15, 64); X += w * pico(b, 8, 66); T += w
    return A / T, X / T

def giro(yaw, pitch, rol):
    """yaw: hacia la izquierda de la pantalla. pitch: para abajo. rol: la ladea a la derecha."""
    a, b, c = np.radians((-yaw, pitch, rol)); Z = np.array(((math.cos(a), -math.sin(a), 0), (math.sin(a), math.cos(a), 0), (0, 0, 1))); X = np.array(((1, 0, 0), (0, math.cos(b), -math.sin(b)), (0, math.sin(b), math.cos(b)))); Y = np.array(((math.cos(c), 0, math.sin(c)), (0, 1, 0), (-math.sin(c), 0, math.cos(c)))); return Y @ Z @ X

# cómo es cada cara: ancho, largo, hundida (mejillas y sienes), nariz, mandíbula, ceño (+ enojado, - espantado), arrugas, el ojo que le falta y su color
RASGOS = {'k0': (.96, .3, .9, 1.1, .95, .9, 1.2, 0, 'a08e80'), 'k1': (1.04, -.5, .6, 1.25, 1.12, 1.2, .9, 0, '94867c'), 'k2': (.98, 0, .8, .7, .9, -.5, 1.6, 1, '8c6468'), 'k3': (.9, .9, 1.25, 1., .82, -1., 1.2, 0, 'a4988a'), 'k4': (1.06, -.6, .7, .6, 1.05, -.4, 1.8, 0, '8a666a'), 'k5': (.93, .5, 1.1, 1.3, .88, .3, 1.5, 0, '9a8a78'), 'k6': (1.03, .1, .9, 1., 1.1, 1.3, 1.1, 0, '988474'), 'k7': (.88, .4, 1.2, .8, .8, .8, 1.3, 0, 'a69a88'), 'k8': (1., .2, 1.2, .9, .9, 0, 1.4, -1, '605a5e'),
    'k9': (.95, 0, 1., 1., 1., 0, 1.2, 0, '605a5e'), 'k10': (1.05, -.3, .9, 1., 1., 0, 1.2, 0, '605a5e'), 'k11': (1.02, .2, 1., 1.15, 1.08, 1., 1.5, 0, '9c8a7c'), 'k12': (.94, .8, 1.2, .9, .85, -1., 1.3, 0, '92747a'), 'k13': (.98, .3, 1.1, 1.2, .95, -.6, 1.6, -1, '988c7c'), 'k14': (1.08, -.2, .8, 1.2, 1.15, 1.4, 1.2, 0, 'a08a7a'), 'k15': (.9, .5, 1.1, .85, .8, .5, 1., 0, '867a70'), 'k16': (1., .4, 1.3, 1., .9, -.8, 1.8, 0, '94887a'), 'cara': (1.02, .2, 1.15, 0, 1., 1., 1.5, 0, 'a08480')}
def cabeza(t, nombre, centro, alto, g, pelo, boca, col, grano, az, monstruo=False):
    """Una cara con sus huecos, dientes, orejas y pelo. Mide unas 11 de alto en lo suyo y mira a -y."""
    m = Molde(); q = 'x'; o = 2.4 * boca; an, lar, hund, nar, qj, cen, arru, tuerto, col = RASGOS[nombre]; col = hexa(col); e = 11. if not monstruo else 12.6; esc = alto / S / (e + o * .6); C = lambda a, b, ra, rb, k=.8: m.cono(a, b, ra, rb, q, q, col, k)
    m.huevo((0, .7, 2.1), (3.75, 4.5, 3.9), q, col, 1.); m.huevo((0, -1.4, .4), (3.1, 2.7, 3.3), q, col, 1.); [C((s * 2.5, -2.95, 1.5 + .25 * cen), (s * .5, -3.75, 1.5 - .3 * cen), .78, .82, .6) for s in (-1, 1)]
    for s in (-1, 1): m.huevo((s * 2.35, -2.7, -.75), (1.05, 1., .8), q, col, .8); C((s * 2.7, -.2, -1.2), (s * 1.75 * qj, -2.5, -4.2 - o), .9, .72, .8); C((s * 1.75 * qj, -2.5, -4.2 - o), (0, -3.2, -4.7 - o), .72, .95 * qj, .8); C((s * 2.5, -2.4, -.9), (s * 1.6, -3., -2.4), .75 - .2 * min(1, hund), .5, .6) # la mejilla hundida entre el pómulo y la mandíbula
    if not monstruo: [m.huevo((s * 3.75, .5, -.2), (.55, 1., 1.35), q, col, .4) for s in (-1, 1)]; C((0, -3.7, 1.), (0, -4.1 - .5 * nar, -.75), .36, .3 + .3 * nar, .4); C((-.5 * nar, -4.05, -.95), (.5 * nar, -4.05, -.95), .3 + .2 * nar, .3 + .2 * nar, .3)
    C((-1.5, -3.3, -1.95), (1.5, -3.3, -1.95), .7, .7, .7); lo, hi = (-6, -7, -8.5 - o), (6, 7, 7.5); G = Grilla(lo, hi, max(.2, min(.36, grano * .55 / esc))); [G.suma(p) for p in m.p]
    saca = [('h', np.array((s * 1.5, -4.35, .35), 'f4'), np.array((1.12, 1.35, .95), 'f4'), 0, 0, q, q, col, .5) for s in (-1, 1)] + [('h', np.array((0, -3.6, -3.05 - o * .5), 'f4'), np.array((1.55 + .25 * monstruo, 2.7, .75 + o * .62), 'f4'), 0, 0, q, q, col, .45)]
    saca += [('h', np.array((s * 3.15, -2.55, -2.35 - o * .25), 'f4'), np.array((.95, 1.3, 1.15 + .25 * o), 'f4') * hund, 0, 0, q, q, col, .7) for s in (-1, 1)] + [('h', np.array((s * 4., -1.7, 1.5), 'f4'), np.array((.75, 1.3, 1.3), 'f4') * hund, 0, 0, q, q, col, .8) for s in (-1, 1)] # las mejillas y las sienes, chupadas
    if monstruo: saca[0:2] = [('h', np.array((s * 1.62, -4.2, .3), 'f4'), np.array((1.4, 1.7, 1.25), 'f4'), 0, 0, q, q, col, .4) for s in (-1, 1)]; saca += [('c', np.array((s * .12, -4.2, .15), 'f4'), np.array((s * .62, -3.9, -1.25), 'f4'), .24, .46, q, q, col, .2) for s in (-1, 1)] # la nariz, un hueco
    for p in saca: G.suma(p, True)
    V, F, N = G.malla(); V = V + N * (azar(V * .9, 3)[:, None] * .16 + arru * azar(V * np.array((.45, .45, 2.3)) + an * 9, 5)[:, None] * .2 - (np.abs(azar(V * np.array((1.1, 1.1, .5)), 15)) < .12)[:, None] * .1); adentro = np.maximum(suave(-dist(saca[2], V)[0], -.32, -.02), 0); cu = np.max([suave(-dist(p, V)[0], -.8 if i < 2 else -.45, -.1) * (1 if i < 2 or i > 6 else .5) for i, p in enumerate(saca) if i != 2], 0)
    mancha = suave(azar(V * .55 + az.uniform(0, 50, 3), 9), .05, .6)[:, None]; K = col * (1 - .5 * mancha) + (CARNE2 * .75 + GRIS * .25) * .5 * mancha; K = K * (1 - .85 * cu[:, None]) + HONDO * .85 * cu[:, None]; K = K * (1 - adentro[:, None]) + hexa('4a1218') * adentro[:, None]
    if monstruo: nz = np.max([suave(-dist(p, V)[0], -.25, .0) for p in saca[7:]], 0)[:, None]; K = K * (1 - nz) + hexa('1c0a0e') * nz
    ven = (np.abs(azar(V * .75 + an * 20, 17)) < .05)[:, None] * .3 * (1 - adentro[:, None]); K = K * (1 - ven) + hexa('4c2c38') * ven; san = (suave(-dist(saca[2], V)[0], -1.1, -.2) * suave(azar(V * 1.1 + an * 5, 19), -.3, .4))[:, None] * .55 * (1 - adentro[:, None]); K = K * (1 - san) + hexa('5a1c20') * san # venas y sangre seca en la boca
    if monstruo: gr = suave(-dist(saca[2], V)[0], -.75, -.3)[:, None] * (1 - adentro[:, None]); K = K * (1 - .6 * gr) + hexa('8a3034') * .6 * gr
    c, j = R(*centro), HUESOS; mio = nombre if not monstruo else 'cara'; mand = nombre + 'm' if not monstruo else 'quijada'; forma = lambda P: np.asarray(P) * (an, 1, 1) + np.stack([0 * np.asarray(P)[..., 0], 0 * np.asarray(P)[..., 0], suave(-np.asarray(P)[..., 2], 1, 6) * -lar], -1); pone = lambda P: (forma(P) @ g.T) * esc + c; baja = lambda P: suave(-P[:, 2] - .9 * (P[:, 1] + 3) * -.15, 2.2 + .15 * o, 3.1 + .5 * o)
    if True: # el hueso de la mandíbula nace en la articulación
        p = HUESOS[mand][0]; HUESOS[mand] = (p, pone((0, -.2, -1.2)), pone((0, -3.2, -4.7 - o))); p, _, b = HUESOS[mio]; HUESOS[mio] = (p, pone((0, 1.6, -3.4)), pone((0, .5, 4)))
    def mete(P, F, col, dat):
        w = baja(np.asarray(P)); i, k = t.nom.index(mio), t.nom.index(mand); t.mete(pone(P), F, col, dat, np.tile((i, k, i, i), (len(P), 1)), np.stack([1 - w, w, w * 0, w * 0], 1))
    mete(V, F, K, (.22, 0, 0))
    for s in (-1, 1):
        if s == tuerto: continue
        r = .7 if not monstruo else .8; P = np.array((s * (1.5 if not monstruo else 1.62), -2.6, .3)); E, f = bolita(P, r, 10); q = E[:, 2] - P[2] + .16 * s * (E[:, 0] - P[0]); lid = np.maximum(suave(q + .22 * r * s * cen * (E[:, 0] - P[0]) / r, .1 * r, .3 * r), suave(-q, .45 * r, .65 * r))[:, None]; mete(E, f, hexa('8c8a78') * (1 - lid) + (col * .4 + HONDO * .5) * lid, np.hstack([.8 - .4 * lid, 0 * lid, 0 * lid])); not monstruo and mete(*bolita(P + (az.uniform(-.12, .12), -r * .88, az.uniform(-.1, .15)), (.2, .14, .2), 6), hexa('2e2a26'), (.9, 0, 0))
    n = 7 if not monstruo else 9; W = 1.25 + .3 * monstruo
    for lado in (1, -1): # las dos hileras de dientes
        for i in range(n):
            u = (i / (n - 1) - .5) * 2; l = (.75 * (0 if (i * 3 + len(nombre) + int(an * 100) + lado) % 6 == 0 else 1) + .02 if not monstruo else (.75 + .75 * ((i * 5 + lado) % 3 == 0)) * (0.15 if (i + 4 * lado) % 7 == 0 else 1)) * (.75 + .25 * boca); z = -2.45 if lado == 1 else -3.75 - o * 1.02; p = np.array((u * W, -3.75 + .75 * u * u, z + lado * .1)); a, _ = tubo([p, p - (0, .06, lado * l * .6), p - (0, 0, lado * l)], [.24, .2, .06 if monstruo else .13], 6); w = float(lado < 0)
            P = a; k = t.nom.index(mand if w else mio); t.mete(pone(P), _, HUESO * (.95 if (i * 7) % 3 else .72) * (.82 if monstruo else 1), (.7, 0, 0), np.tile((k, k, k, k), (len(P), 1)), np.tile((1., 0, 0, 0), (len(P), 1)))
    if monstruo or boca > .7: k = t.nom.index(mand); P, _ = tubo(curva([(0, -.9, -3.4 - o * .7), (0, -2.4, -3.1 - o * .72), (.15, -3.7, -3.5 - o * .85)], 5), np.linspace(.95, .5, 11), 8); t.mete(pone(P), _, hexa('8a3a40'), (.8, 0, 0), np.tile((k,) * 4, (len(P), 1)), np.tile((1., 0, 0, 0), (len(P), 1)))
    if monstruo: # la baba entre los dientes
        for x in (-.5, .45): P, _ = tubo([(x, -3.8, -3.), (x * 1.1, -3.7, -3.4 - o * .5), (x * .9, -3.6, -3.7 - o)], [.12, .06, .1], 5); mete(P, _, hexa('b09a90'), (.9, 0, 0))
    if pelo:
        cant = {'corto': 230, 'medio': 260, 'largo': 330, 'ralo': 70}[pelo]; largo = {'corto': 1.15, 'medio': 4., 'largo': 9.5, 'ralo': 1.7}[pelo]; cp = PELO if pelo != 'ralo' else hexa('6a6058')
        for i in range(cant):
            a, z = az.uniform(-math.pi, math.pi), az.uniform(.12 if pelo != 'ralo' else .3, 1); d = np.array((math.sin(a) * math.sqrt(1 - z * z), math.cos(a) * math.sqrt(1 - z * z), z))
            if d[1] < -.45 and z < .62: continue # la frente
            p = np.array((0, .7, 2.1)) + d * (3.7, 4.45, 3.85); cae = np.array((d[0] * .5 + az.uniform(-.25, .25), d[1] * .45 - .1, -1.)) if pelo != 'corto' else d * .8 + np.array((az.uniform(-.5, .5), -.35, .1)); l = largo * az.uniform(.7, 1.1) * (1 if d[1] > -.5 or pelo == 'corto' else .55); w = d * (.9 if pelo != 'corto' else .5)
            P, f = tubo(curva([p - d * .3, p + (w + cae * .4) * .3 * l ** .5, p + (w * .5 / l ** .5 + cae * .55) * l], 3), np.linspace(.42, .1, 7), 5); k = t.nom.index(mio); t.mete(pone(P), f, cp * az.uniform(.75, 1.35), (.3, 0, 0), np.tile((k,) * 4, (len(P), 1)), np.tile((1., 0, 0, 0), (len(P), 1)))
    return pone

CARA = ((1150, 352, -33), 216, giro(-24, -3, 8), 2.15)
def modela(grano=.5):
    from scipy.spatial import cKDTree
    az = np.random.default_rng(7); masa(); manos(); brazos(); gente(); t = Todo(); t.nom = list(HUESOS)
    G = Grilla((-122, -42, -2), (120, 32, 156), grano); [G.suma(q) for q in MASA.p]; [G.suma(q) for q in M.p]
    # el cuello del monstruo grande y las hebras gruesas que lo tironean
    c = R(*CARA[0]); X = Molde(); X.cadena([c + (-2, 9, -1), c + (-4, 16, -3)], [9., 13.], ['cara', 'torso'], CARNE, 3.); X.huevo(c + (-1, 9.5, 2), (9.5, 7.5, 13), 'cara', CARNE, 3.); [G.suma(q) for q in X.p]
    for a in ((1088, 560, -23, 9, 8, 8), (1150, 640, -21, 11, 6.5, 11)): G.suma(('h', R(*a[:3]).astype('f4'), np.array(a[3:], 'f4'), 0, 0, 'cadera', 'cadera', HONDO, 1.5), True) # el pecho abierto del que se abraza
    V, F, N = G.malla(); prims = MASA.p + M.p + X.p; H, W, C = pesos(V, prims, t.nom)
    es = np.zeros(len(V), 'f4'); br = [q for q in M.p]; dm = np.full(len(V), 9., 'f4')
    for q in br: r = (q[2] if q[0] == 'h' else max(q[3], q[4])) + 3; lo, hi = (q[1] - r, q[1] + r) if q[0] == 'h' else (np.minimum(q[1], q[2]) - r, np.maximum(q[1], q[2]) + r); i = np.where(((V > lo) & (V < hi)).all(1))[0]; dm[i] = np.minimum(dm[i], dist(q, V[i])[0])
    libre = suave(dm, .3, 2.2) # donde no hay gente encima: ahí se abre en hebras
    red = np.zeros(len(V), 'f4')
    for (x, y), (rx, ry) in REDES: p = R(x, y); red = np.maximum(red, 1 - suave(np.hypot((V[:, 0] - p[0]) / (rx / S), (V[:, 2] - p[2]) / (ry / S)), .62, 1.05))
    red *= libre * suave(-N[:, 1], -.35, .15); ang = np.stack([V[:, 0] * .95 + V[:, 2] * .35, V[:, 1] * .7, V[:, 2] * .62 - V[:, 0] * .3], 1); u = ang / 6.2 + .28 * np.stack([azar(V * .16, 21), azar(V * .16, 22), azar(V * .16, 23)], 1); ce = celdas(u, 4)
    pozo = suave(ce, .16, .42) * red; grueso = azar(V * .085, 1) * 1.3 + azar(V * .2, 2) * .55; fib, ten = fibras(V)
    arr = -np.abs(azar(V * .34, 12)) * .7; V2 = V + N * ((grueso * .75 + fib * .3 + ten * 1.15 + arr) * libre + azar(V * .5, 8) * .18 - 3.4 * pozo + .55 * red * (1 - suave(ce, .05, .2)))[:, None]
    v = suave(azar(V * .07, 31), -.1, .5)[:, None] * libre[:, None]; C = C * (1 - .35 * v) + CARNE2 * .35 * v; r = suave(np.abs(azar(V * .15, 33)), .1, .0)[:, None] * .7; C = C * (1 - r) + hexa('45263e') * r; pal = suave(azar(V * .1, 35), .15, .6)[:, None] * .35 * libre[:, None]; C = C * (1 - pal) + hexa('8d7f88') * pal; C = C * (1 - pozo[:, None]) + HONDO * pozo[:, None]; f = (suave(fib, .3, -.9) * .24 * libre)[:, None]; C = C * (1 - f); f = (ten * .5 * libre * (1 - pozo))[:, None]; C = C * (1 - f) + hexa('8b7b84') * f; f = (suave(azar(V * .11, 51), .05, .5) * .6 * libre)[:, None]; C = C * (1 - f) + hexa('3b3440') * f; f = (suave(azar(V * .6, 53), .45, .75) * .45)[:, None]; C = C * (1 - f) + hexa('3a2026') * f # tendones claros, mugre y costras
    pv = suave(azar(V * .2, 40), .0, .6)[:, None] * (1 - libre[:, None]) * .45; C = C * (1 - pv) + hexa('5a4654') * pv; mug = suave(V[:, 2], 14, 0)[:, None] * .35; C = C * (1 - mug) + hexa('4a3434') * mug
    # lo que va pegado a la piel sigue al punto más cercano
    prof = {}; gx = np.round(V2[:, 0]).astype(int); gz = np.round(V2[:, 2]).astype(int)
    for a, b, y in zip(gx, gz, V2[:, 1]):
        if y < prof.get((a, b), 99): prof[a, b] = y
    def piel(x, y, sube=0.): p = R(x, y); q = prof.get((int(round(p[0])), int(round(p[2]))), -10.); return np.array((p[0], q - sube, p[2]))
    # los nódulos están adentro: la piel se hincha alrededor, se abre arriba, y la luz le sale de abajo
    luz = np.zeros(len(V), 'f4'); sitios = [piel(x, y) for x, y, _ in NODOS]
    for p, (_, _, r) in zip(sitios, NODOS):
        r = r / S; d = np.hypot(V2[:, 0] - p[0], V2[:, 2] - p[2]) / r; i = np.where((d < 3.2) & (np.abs(V2[:, 1] - p[1]) < 2.2 * r + 1.5))[0]; d = d[i] * (1 + .14 * azar(V2[i] * 1.1, 61)); V2[i, 1] += r * (.42 * (1 - suave(d, .62, .98)) - .4 * np.exp(-((d - 1.2) / .42) ** 2)); g = (.8 * (1 - suave(d, .95, 2.3)) * (.75 + .5 * azar(V2[i] * .9, 62)).clip(0, 1))[:, None]; C[i] = C[i] * (1 - g) + (VERDE * .8 + NODO * .1) * g; luz[i] = np.maximum(luz[i], .34 * (1 - suave(d, .9, 1.9)))
    t.mete(V2, F, C, np.stack([.18 + .14 * pozo, luz, V[:, 0] * 0], 1), H, W); arbol = cKDTree(V2)
    def pega(P, f, col, dat): _, i = arbol.query(P); t.mete(P, f, col, dat, H[i], W[i])
    def hebra(pts, r0, r1, col, dat, sube=.2, lados=7): P = curva([piel(*p, sube) for p in pts], 7); n = len(P); pega(*tubo(P, np.linspace(r0, r1, n) * (1 + .18 * np.sin(np.arange(n) * 1.9)), lados), col, dat)
    for p, (x, y, r) in zip(sitios, NODOS):
        r = r / S; _, i = arbol.query(p); t.nodos.append([[float(v) for v in p], [t.nom[k] for k in H[i]], [float(v) for v in W[i]], float(r)]); P, f = bolita(p + (0, .62 * r, 0), (r * az.uniform(.95, 1.1), r * .72, r * az.uniform(.92, 1.1)), 12); q = suave(np.hypot(P[:, 0] - p[0] + .12 * r, P[:, 2] - p[2] - .12 * r) / r, .95, .2)[:, None]; q = q * (.86 + .14 * np.sign(azar(P * 2.2 / r, 63)))[:, None]; pega(P, f, VERDE * .8 * (1 - q) + NODO * q, (1., .8, 1))
        for k in range(int(r > 3.4)): a = az.uniform(0, 3.14); b = az.uniform(-.3, .3); q = np.linspace(-1.15, 1.15, 9); P = np.stack([p[0] + r * (math.cos(a) * q - math.sin(a) * b), p[1] + r * (.02 - .2 * (1 - q * q)), p[2] + r * (math.sin(a) * q + math.cos(a) * b)], 1); pega(*tubo(P, .07 * r + .1 + .1 * r * q * q, 6), CARNE * .8 + VERDE * .1, (.6, 0, 0)) # una tira de piel que lo cruza
        for k in range(5 if r > 2 else 3): b = az.uniform(0, 6.28); l = az.uniform(1.7, 2.6) * r; hebra([(x + math.cos(b) * r * S, y + math.sin(b) * r * S), (x + math.cos(b + .2) * l * S, y + math.sin(b + .2) * l * S)], .42, .1, VERDE * .55 + CARNE * .45, (.6, .15, 1), -.15, 6)
    for v in VENAS: hebra(v, .75, .3, VERDE, (.4, .1, 1), .0)
    for v in COSTILLAS: hebra(v, 1.5, 1., HUESO * .55 + CARNE * .45, (.6, 0, 0), .9, 9)
    for i, v in enumerate(TORAX): P = curva([R(a, b, -26.5 + (abs(a - 1150) / 26) ** 1.6 * .8) for a, b in v], 7); n = len(P); t.mete(*tubo(P, np.full(n, 1.35 if i < 9 else 1.7), 9), HUESO * .9, (.6, 0, 0), 'cadera')
    for i in range(90): # tironean del cuello y de la cara hacia el pecho
        a = az.uniform(1.6, 5.4) if i < 66 else az.uniform(-1.2, 1.2); p = np.array((1140 + math.cos(a) * 62, 375 - math.sin(a + math.pi) * -100)); l = az.uniform(70, 125); q = p + np.array((math.cos(a), math.sin(a) * .8)) * l; p0 = R(p[0], p[1], -28 + az.uniform(0, 4)); q0 = piel(*q, .2); m = (p0 + q0) / 2 + (0, az.uniform(-1.5, 2), az.uniform(-2, 1)); P = curva([p0, m, q0], 7); s = np.linspace(0, 1, len(P)); T, f = tubo(P, (.75 * (np.abs(s - .5) * 2) ** 2.2 + .42) * az.uniform(.6, 1.25), 7); s = np.append(np.repeat(s, 7), (0, 1)); i0, i1 = t.nom.index('cara'), t.nom.index('torso'); t.mete(T, f, hexa('8e5c62') * az.uniform(.8, 1.1), (.6, 0, 0), np.tile((i0, i1, i0, i0), (len(T), 1)), np.stack([1 - s, s, s * 0, s * 0], 1))
    for pts, r, col, h in LARGOS: P = curva([R(*p) for p in pts], 8); n = len(P); s = np.linspace(0, 1, n); T, f = tubo(P, r / S * (1 - .55 * s if col is VERDE or h == 'cadera' else 1 + 0 * s) * (1 + .1 * np.sin(np.arange(n) * 2.4)), 9); t.mete(T, f, col, (.35, .1 * (col is VERDE), float(col is VERDE)), h)
    for a, b, c, r, h in UNAS: P = curva([a, b, c], 7); n = len(P); T, f = tubo(P, r * 1.1 * (1 - np.linspace(0, 1, n)) ** .7 + .1, 10); s = np.append(np.repeat(np.linspace(0, 1, n), 10), (0, 1))[:, None]; t.mete(T, f, UNA * (1 - s) + hexa('5a4630') * s, (.8, 0, 0), h)
    for i in range(5): x = 677 + i * 31; t.mete(*bolita(R(x, 1022, -23.5 - (i in (2, 3, 4)) * 1.5), (1.5 + i * .12, .9, 1.1), 7), UNA * .8, (.7, 0, 0), 'pieI') # las uñas del pie
    for n, h, c, alto, yw, pi, ro, pelo, boca, col, cu in CABEZAS: cabeza(t, n, c, alto, giro(yw, pi, ro), pelo, boca, col, grano, az)
    c, alto, g, boca = CARA; cabeza(t, 'cara', c, alto, g, '', boca, CARNE * .45 + hexa('98888e') * .55, grano, az, True)
    return t

def arma(t):
    """Lo pasa a Blender: la malla con sus colores, el material, el esqueleto y los pesos."""
    import bpy
    bpy.ops.wm.read_factory_settings(use_empty=True); V, F, C, Q, H, W = (np.concatenate(a) for a in (t.V, t.F, t.C, t.Q, t.H, t.W)); me = bpy.data.meshes.new('conglomerado'); me.vertices.add(len(V)); me.vertices.foreach_set('co', V.ravel()); me.loops.add(len(F) * 3); me.loops.foreach_set('vertex_index', F.ravel().astype('i4')); me.polygons.add(len(F)); me.polygons.foreach_set('loop_start', np.arange(0, len(F) * 3, 3, dtype='i4')); me.update(calc_edges=True); me.validate()
    me.polygons.foreach_set('use_smooth', np.ones(len(me.polygons), bool))
    for n, a in (('color', C), ('datos', Q)): me.attributes.new(n, 'FLOAT_COLOR', 'POINT').data.foreach_set('color', np.hstack([a, np.ones((len(a), 1), 'f4')]).ravel())
    q = t.quien(); me.attributes.new('quien', 'FLOAT', 'POINT').data.foreach_set('value', q.astype('f4')); o = bpy.data.objects.new('conglomerado', me); o['nodos'] = json.dumps(t.nodos); sc = bpy.context.scene; sc.collection.objects.link(o); ar = bpy.data.armatures.new('huesos'); ob = bpy.data.objects.new('huesos', ar); sc.collection.objects.link(ob); bpy.context.view_layer.objects.active = ob; bpy.ops.object.mode_set(mode='EDIT')
    for n, (p, a, b) in HUESOS.items(): e = ar.edit_bones.new(n); e.head = a; e.tail = b if np.linalg.norm(b - a) > .5 else a + (0, 0, 1); e.parent = ar.edit_bones[p] if p else None
    bpy.ops.object.mode_set(mode='OBJECT')
    for k, n in enumerate(t.nom):
        g = o.vertex_groups.new(name=n)
        for j in range(4):
            i = np.where((H[:, j] == k) & (W[:, j] > 0))[0]
            if len(i):
                w = np.round(W[i, j], 2)
                for x in np.unique(w):
                    if x > 0: g.add(i[w == x].tolist(), float(x), 'ADD')
    m = o.modifiers.new('huesos', 'ARMATURE'); m.object = ob; o.parent = ob; return o, ob

if __name__ == '__main__':
    import bpy, time
    a = time.time(); t = modela(float(sys.argv[1]) if len(sys.argv) > 1 else .5); print('modelado', round(time.time() - a, 1), 's', t.n, 'puntos', len(HUESOS), 'huesos', flush=True); arma(t); bpy.ops.wm.save_as_mainfile(filepath=os.environ.get('BLEND', BLEND), compress=True); print('listo', round(time.time() - a, 1), 's')
