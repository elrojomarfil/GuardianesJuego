# PROTOTYPE - NOT FOR PRODUCTION
"""El campo de la muestra, modelado en Blender: el terreno con su acequia, la casa, el galpón, el molino, la viña, los cercos y la camioneta.
Escribe modelos/campo.glb y chata.glb, arte/suelo.png (tierra, pasto alto, humedad y los rincones oscuros que calcula Cycles) y datos/ (alturas y mapa).
    [MUESTRAS=48] python herramientas/campo.py
Medidas en metros y ejes de Godot: x a la derecha, y arriba, z hacia el sur. La cámara mira desde el sudeste, así que se ven las caras +x y +z."""
import json, math, os, sys
import bpy
import numpy as np
from scipy.ndimage import gaussian_filter
from PIL import Image
AQUI = os.path.dirname(os.path.abspath(__file__)); RAIZ = os.path.join(AQUI, '..'); sys.path.insert(0, AQUI)
from arte import COLORES

R = np.random.default_rng(1613); LADO, N, M = 192., 384, 1536 # metros, cuadros del terreno, píxeles del mapa de suelo
MUESTRAS = int(os.environ.get('MUESTRAS', 24)); azar = lambda a, b: float(R.uniform(a, b))
TAM = {'adobe': 208, 'cal': 208, 'ladrillo': 208, 'teja': 208, 'chapa': 208, 'madera': 208, 'palo': 64, 'piso': 208, 'barro': 128}
B = lambda p: (p[0], -p[2], p[1])

# ---------- los caminos y el agua ----------
CAMINO = [(-17, 82), (-15.5, 72), (-13.6, 60), (-13, 50), (-9, 38), (-2, 27), (6, 17), (14, 8), (19, -2), (20, -12), (20, -20), (18, -27)]
DESVIO = [(16, 4), (26, 3), (40, 6), (58, 5), (72, 4), (98, 4)]
SENDA = [(-9, 38), (-15, 36.5), (-22, 37.4), (-38, 38), (-54, 34.5), (-67, 30.6), (-72, 30)]
PISTA = [(-90, 82), (62, 82)] # donde bajó la avioneta: derecha y sin nada parado encima
ACEQUIA = [(-98, 5), (-80, 8.5), (-62, 9.4), (-48, 10), (-30, 13), (-12, 15), (2, 20.5), (12, 26), (28, 30), (46, 31), (66, 36), (82, 38), (98, 37)]
PUENTE = (3.2, 21.0)
def curva(P, paso=.4):
    """Una línea suave por los puntos (Catmull-Rom)."""
    P = np.array(P, float); Q = np.vstack([2 * P[0] - P[1], P, 2 * P[-1] - P[-2]]); s = []
    for i in range(1, len(Q) - 2):
        a, b, c, d = Q[i - 1:i + 3]
        for t in np.arange(0, 1, paso / np.linalg.norm(c - b)): s.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return np.array(s + [P[-1]])
def distancia(X, Z, L):
    d = np.full(X.shape, 1e9)
    for a, b in zip(L[:-1], L[1:]): u = b - a; k = np.clip(((X - a[0]) * u[0] + (Z - a[1]) * u[1]) / max(u @ u, 1e-9), 0, 1); d = np.minimum(d, np.hypot(X - a[0] - u[0] * k, Z - a[1] - u[1] * k))
    return d
cam, des, sen, ace, pis = curva(CAMINO, 1.), curva(DESVIO, 1.), curva(SENDA, 1.), curva(ACEQUIA, .8), curva(PISTA, 4.)
sua = lambda x, a, b: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
def nube(n, s): a = gaussian_filter(np.random.default_rng(int(s * 10)).standard_normal((n, n)), s * n / LADO * .5, mode='wrap'); return a / a.std()
caja_ = lambda X, Z, x0, z0, x1, z1: np.hypot(np.maximum(0, np.maximum(x0 - X, X - x1)), np.maximum(0, np.maximum(z0 - Z, Z - z1)))

def alturas():
    e = np.linspace(-LADO / 2, LADO / 2, N + 1); X, Z = np.meshgrid(e, e); h = .6 * nube(N + 1, 17) + .16 * nube(N + 1, 5)
    da = distancia(X, Z, ace); h *= .25 + .75 * sua(da, 1., 14)
    for d, w in ((distancia(X, Z, cam), 2.2), (distancia(X, Z, des), 2.), (distancia(X, Z, sen), 1.5), (distancia(X, Z, pis), 5.)): h = h * (.45 + .55 * sua(d, w, w + 5)) - .07 * (1 - sua(d, w * .6, w))
    h *= sua(caja_(X, Z, 3, -44, 41, -18), 0, 6); h *= sua(np.hypot(X + 21, Z - 35), 4, 10); h *= sua(caja_(X, Z, 54, -18, 92, 31), 0, 6); h *= sua(caja_(X, Z, -80, 19, -66, 31), 0, 6); h *= .12 + .88 * sua(np.abs(Z - 82), 6, 16)
    h += .2 * np.exp(-((da - 1.75) / .6) ** 2) * sua(np.hypot(X - PUENTE[0], Z - PUENTE[1]), 1.6, 3.) - .85 * (1 - sua(da, .45, 1.3)); return X, Z, h
XX, ZZ, H = alturas()
def h(x, z):
    a, b = (np.clip((q + LADO / 2) / LADO * N, 0, N - .001) for q in (x, z)); i, j = int(a), int(b); a -= i; b -= j
    return float((H[j, i] * (1 - a) + H[j, i + 1] * a) * (1 - b) + (H[j + 1, i] * (1 - a) + H[j + 1, i + 1] * a) * b)

# ---------- las piezas ----------
PIEZAS = {}; CHOCA = []; _en = ['fijo']; _y = [0.]
def en(n): _en[0] = n
def cara(P, mat, uv=None, u=None):
    """Cuatro (o más) puntos en orden contrario al reloj vistos de afuera. mat: una textura, o un color de COLORES. u: hacia dónde corre la textura."""
    P = [np.array(p, float) for p in P]; n = np.cross(P[1] - P[0], P[2] - P[0]); n /= max(np.linalg.norm(n), 1e-9)
    if mat in COLORES: i = list(COLORES).index(mat); cx, cy = i % 8 * 8, i // 8 * 8; uv = [((cx + 2 + 4 * (k in (1, 2))) / 64, 1 - (cy + 2 + 4 * (k in (2, 3))) / 64) for k in range(len(P))]; mat = 'lisos'
    elif uv is None:
        if u is None: u = np.array((n[2], 0, -n[0])) if abs(n[1]) < .9 else np.array((1., 0, 0))
        u = np.array(u, float) / np.linalg.norm(u); v = np.cross(n, u); w = 26 / TAM[mat]; ref = np.array((0, _y[0], 0)); uv = [((p - ref) @ u * w, (p - ref) @ v * w) for p in P]
    PIEZAS.setdefault(_en[0], []).append((P, uv, mat))
def caja(x, y, z, w, a, f, mat, giro=0., tapa=None, incl=0., frente=None):
    """Centro del piso en (x, y, z); w de ancho en x, a de alto, f de fondo en z. giro alrededor de y, incl alrededor de x (grados)."""
    g, i = math.radians(giro), math.radians(incl); q = []
    for sx, sy, sz in ((-1, 0, -1), (1, 0, -1), (1, 0, 1), (-1, 0, 1), (-1, 1, -1), (1, 1, -1), (1, 1, 1), (-1, 1, 1)):
        px, py, pz = sx * w / 2, sy * a, sz * f / 2; py, pz = py * math.cos(i) - pz * math.sin(i), py * math.sin(i) + pz * math.cos(i); q.append((x + px * math.cos(g) + pz * math.sin(g), y + py, z - px * math.sin(g) + pz * math.cos(g)))
    t = tapa or mat; eje = (math.cos(g), 0, -math.sin(g))
    if t == 'palo' or t == 'madera': eje = eje if w >= f else (math.sin(g), 0, math.cos(g))
    cara([q[7], q[6], q[5], q[4]], t, u=eje); cara([q[3], q[2], q[6], q[7]], frente or mat); cara([q[1], q[0], q[4], q[5]], mat); cara([q[2], q[1], q[5], q[6]], mat); cara([q[0], q[3], q[7], q[4]], mat); cara([q[0], q[1], q[2], q[3]], t, u=eje)
def tubo(a, b, ra, rb, mat, n=6, tapa=None):
    a, b = np.array(a, float), np.array(b, float); e = b - a; L = np.linalg.norm(e); e /= L; u = np.cross(e, (0, 0, 1.) if abs(e[2]) < .9 else (1., 0, 0)); u /= np.linalg.norm(u); v = np.cross(e, u)
    P = lambda k, r, o: o + (math.cos(k / n * math.tau) * u + math.sin(k / n * math.tau) * v) * r; w = 26 / TAM.get(mat, 64)
    for k in range(n): A = [P(k, ra, a), P(k + 1, ra, a), P(k + 1, rb, b), P(k, rb, b)]; s = max(ra, rb) * math.tau / n; cara(A, mat, None if mat in COLORES else [(k * s * w, 0), ((k + 1) * s * w, 0), ((k + 1) * s * w, L * w), (k * s * w, L * w)])
    cara([P(k, rb, b) for k in range(n)], tapa or mat); cara([P(k, ra, a) for k in range(n)][::-1], tapa or mat)
def bola(c, r, mat, n=6, m=9):
    r = np.broadcast_to(r, 3); P = lambda i, k: np.array(c) + r * (math.sin(math.pi * i / n) * math.cos(math.tau * k / m), math.cos(math.pi * i / n), math.sin(math.pi * i / n) * math.sin(math.tau * k / m))
    for i in range(n):
        for k in range(m): q = [P(i, k), P(i, k + 1), P(i + 1, k + 1), P(i + 1, k)]; cara([q[0], q[1], q[2]][::1] if i == n - 1 and 0 else (q if 0 < i < n - 1 else [q[0], q[2], q[3]] if i == 0 else [q[0], q[1], q[2]]), mat)
def choca(x, z, w, f, giro=0., alto=9., tipo=''): CHOCA.append([round(v, 3) for v in (x, z, w / 2, f / 2, math.radians(giro), alto)] + [tipo])
def redondo(x, z, r, alto=9., tipo=''): CHOCA.append([round(v, 3) for v in (x, z, r, 0, 0, alto)] + [tipo])

# ---------- la casa: adobe con cal, tejas y galería ----------
CX0, CX1, CZ0, CZ1, ALTO, E = 9., 22., -38., -30.5, 2.75, .36
def muro(a, b, fijo, eje, huecos=(), mat='cal', alto=ALTO, y=0.):
    """Una pared de a hasta b sobre x (eje 'x') o sobre z. huecos: (centro, ancho, desde, hasta, qué)."""
    pone = lambda c, w, y0, y1: w > .01 and y1 - y0 > .01 and caja(*((c, y + y0, fijo, w, y1 - y0, E) if eje == 'x' else (fijo, y + y0, c, E, y1 - y0, w)), mat, tapa='adobe'); p = a
    for c, w, y0, y1, que in sorted(huecos):
        pone((p + c - w / 2) / 2, c - w / 2 - p, 0, alto); pone(c, w, 0, y0); pone(c, w, y1, alto); p = c + w / 2
        L = (lambda dx, dy, ww, aa, ff, m, sale=0.: caja(*((c + dx, y + dy, fijo + sale, ww, aa, ff) if eje == 'x' else (fijo + sale, y + dy, c + dx, ff, aa, ww)), m))
        for s in (-1, 1): L(s * (w / 2 - .04), y0, .08, y1 - y0, E + .06, 'madera')
        L(0, y1 - .08, w, .1, E + .08, 'madera')
        if que in ('ventana', 'tapada'):
            L(0, y0, w - .1, y1 - y0 - .05, .04, 'vidriol' if que == 'ventana' else 'negro'); L(0, y0, .05, y1 - y0, .1, 'puerta'); L(0, (y0 + y1) / 2, w, .05, .1, 'puerta'); L(0, y0 - .08, w + .16, .1, E + .2, 'madera')
            if que == 'tapada':
                for k in range(3): L(azar(-.04, .04), y0 + .1 + k * .36, w + .4, .19, .06, 'madera', E / 2 + .05)
    pone((p + b) / 2, b - p, 0, alto)
    q = a # para chocar, solo los huecos que son puertas
    for c, w, y0, y1, que in sorted(huecos):
        if y0 > .1: continue
        m = (q + c - w / 2) / 2; l = c - w / 2 - q; choca(*((m, fijo, l, E) if eje == 'x' else (fijo, m, E, l)), alto=alto); q = c + w / 2
    m, l = (q + b) / 2, b - q; choca(*((m, fijo, l, E) if eje == 'x' else (fijo, m, E, l)), alto=alto)
def casa():
    en('fijo'); y = .12; caja((CX0 + CX1) / 2, -.5, (CZ0 + CZ1) / 2, CX1 - CX0 + .1, .5 + y, CZ1 - CZ0 + .1, 'piso'); caja((CX0 + CX1) / 2, -.5, CZ1 + 1.45, CX1 - CX0 + .4, .5 + y, 2.9, 'piso', frente='ladrillo')
    en('muros'); _y[0] = y
    muro(CX0, CX1, CZ1 - E / 2, 'x', [(12.6, 1.15, 0, 2.1, 'puerta'), (10.4, 1.1, .95, 2.05, 'hueco'), (17.2, 1.2, .95, 2.05, 'tapada'), (20.2, 1.2, .95, 2.05, 'hueco')], y=y); muro(CX0, CX1, CZ0 + E / 2, 'x', [(19., 1.1, .95, 2.05, 'tapada')], y=y)
    muro(CZ0 + E, CZ1 - E, CX0 + E / 2, 'z', [(-34, 1.1, .95, 2.05, 'tapada')], y=y); muro(CZ0 + E, CZ1 - E, CX1 - E / 2, 'z', [(-34.4, 1.2, .95, 2.05, 'tapada')], y=y); muro(CZ0 + E, CZ1 - E, 15.6, 'z', [(-32.4, 1., 0, 2.1, 'puerta')], y=y)
    en('puerta_abierta'); caja(13.32, y, CZ1 + .32, .07, 2.05, 1.05, 'puerta', giro=18)
    en('puerta_cerrada'); caja(12.6, y, CZ1 - .16, 1.1, 2.05, .07, 'puerta'); caja(12.98, y + .95, CZ1 - .1, .06, .12, .06, 'fierro')
    for i, cx in enumerate((20.2, 10.4)): # LA PIEZA y LA COCINA: el vidrio, y las tres tablas de cada una
        en(f'ventana{i}'); caja(cx, y + .95, CZ1 - E / 2, 1.05, 1.05, .04, 'vidriol'); caja(cx, y + .95, CZ1 - E / 2, .05, 1.05, .1, 'puerta'); caja(cx, y + 1.5, CZ1 - E / 2, 1.1, .05, .1, 'puerta')
        en(f'rota{i}'); [caja(cx + a, y + .95, CZ1 - E / 2, .16, b, .04, 'vidriol', giro=0, incl=c) for a, b, c in ((-.44, .4, 4), (.42, .28, -6), (-.2, .14, 0), (.24, .1, 0))]
        for k in range(3): en(f'tapa{i}{k}'); caja(cx + (-.05, .06, -.02)[k], y + 1.02 + k * .36, CZ1 + .06, 1.62, .2, .06, 'madera'); [caja(cx + a * .7, y + 1.1 + k * .36, CZ1 + .1, .05, .05, .03, 'fierro') for a in (-1, 1)]
    for k in range(3): en(f'tapa2{k}'); caja(12.6, y + .5 + k * .5, CZ1 - .42, 1.6, .2, .08, 'madera')
    en('mesada'); caja(12.6, y, CZ1 - .85, 1.7, .86, .6, 'madera', tapa='mesa'); en('puerta_rota'); caja(12.3, y + .02, CZ1 - .9, 1.05, .07, 1.9, 'puerta', giro=14)
    en('techo'); zc = (CZ0 + CZ1) / 2; cu, al, v = ALTO + y + 1.75, ALTO + y - .05, .45; x0, x1 = CX0 - v, CX1 + v
    pend = (cu - al) / (CZ1 + v - zc)
    for s, zb in ((1, CZ1 + v), (-1, CZ0 - v)):
        P = [(x0, al, zb), (x1, al, zb), (x1, cu, zc), (x0, cu, zc)]; cara(P if s > 0 else [P[1], P[0], P[3], P[2]], 'teja', u=(1, 0, 0)); Q = [(p[0], p[1] - .12, p[2]) for p in P]; cara([Q[1], Q[0], Q[3], Q[2]] if s > 0 else Q, 'madera')
        cara([Q[0], Q[1], P[1], P[0]] if s > 0 else [Q[1], Q[0], P[0], P[1]], 'madera')
    for x, s in ((x0, -1), (x1, 1)):
        for zb in (CZ1 + v, CZ0 - v): a, b = (x, al, zb), (x, cu, zc); q = [(a[0], a[1] - .14, a[2]), (b[0], b[1] - .14, b[2]), b, a]; cara(q if (s > 0) == (zb < zc) else q[::-1], 'madera')
    for x, s in ((CX1 - .02, 1), (CX0 + .02, -1)): t = [(x, ALTO + y - .05, CZ1 - .05), (x, ALTO + y - .05, CZ0 + .05), (x, cu - .16, zc)]; cara(t if s > 0 else t[::-1], 'cal', u=(0, 0, -s))
    for x in np.arange(x0, x1 - .1, .5): tubo((x, cu + .02, zc), (x + .54, cu + .04, zc), .14, .12, 'ladrillo', 6)
    caja(11., cu - 1.3, zc - 1.6, .6, 2., .6, 'ladrillo'); caja(11., cu + .7, zc - 1.6, .75, .12, .75, 'cemento'); LUGAR['chimenea'] = [11., cu + .9, zc - 1.6]
    # la galería, con chapa y horcones
    P = [(x0, ALTO - .35, CZ1 + 3.05), (x1, ALTO - .35, CZ1 + 3.05), (x1, ALTO + .12, CZ1 + .3), (x0, ALTO + .12, CZ1 + .3)]; cara(P, 'chapa', u=(1, 0, 0)); Q = [(p[0], p[1] - .06, p[2]) for p in P]; cara([Q[1], Q[0], Q[3], Q[2]], 'madera'); cara([Q[0], Q[1], P[1], P[0]], 'oxido')
    en('fijo')
    for x in np.linspace(CX0 + .1, CX1 - .1, 5): tubo((x, 0, CZ1 + 2.7), (x, ALTO - .36, CZ1 + 2.7), .1, .09, 'palo', 6); redondo(x, CZ1 + 2.7, .14)
    caja((CX0 + CX1) / 2, ALTO - .5, CZ1 + 2.7, CX1 - CX0 + .4, .14, .14, 'palo'); _y[0] = 0.
    caja(18.9, y, CZ1 + .5, 2., .42, .42, 'madera'); choca(18.9, CZ1 + .5, 2., .42, alto=.5) # el banco
    for x, r in ((9.6, .24), (21.6, .2), (21.1, .16)): tubo((x, y, CZ1 + 2.2), (x, y + r * 1.6, CZ1 + 2.2), r * .75, r, 'ladrillo', 8, 'carbon'); bola((x, y + r * 2.1, CZ1 + 2.2), (r * 1.3, r, r * 1.3), 'verde', 4, 7)
    # adentro: cocina con la mesa puesta, y la pieza
    caja(12.6, y, -34.4, 1.9, .06, 1.1, 'mesa', 0); PIEZAS['fijo'] = PIEZAS['fijo'][:-6]; caja(12.6, y + .72, -34.4, 1.9, .06, 1.1, 'madera'); choca(12.6, -34.4, 1.9, 1.1, alto=.9)
    for sx in (-1, 1):
        for sz in (-1, 1): caja(12.6 + sx * .85, y, -34.4 + sz * .45, .08, .72, .08, 'mesa')
    for x, z, k in ((12.1, -34.6, 'blanco'), (13.1, -34.2, 'blanco'), (12.9, -34.7, 'crema')): tubo((x, y + .78, z), (x, y + .81, z), .13, .14, k, 8)
    tubo((12.5, y + .78, -34.3), (12.5, y + 1.02, -34.3), .07, .06, 'vidriol', 6); caja(12.3, y + .78, -34.05, .3, .12, .16, 'pan')
    for x, z, g in ((12.1, -33.5, 0), (13.2, -33.55, 10), (12.3, -35.35, 180), (11.2, -34.4, 90)):
        caja(x, y + .42, z, .42, .05, .42, 'madera', g); [caja(x + a * .17, y, z + b * .17, .05, .42, .05, 'mesa') for a in (-1, 1) for b in (-1, 1)]; a = math.radians(g); caja(x + math.sin(a) * .19, y + .45, z + math.cos(a) * .19, .42, .5, .05, 'madera', g)
    caja(10.6, y, -37.1, 1.3, .85, .7, 'carbon', tapa='fierro'); caja(10.4, y + .25, -36.74, .4, .3, .04, 'vidriol'); tubo((10.9, y + .85, -37.2), (10.9, y + 2.7, -37.2), .09, .09, 'fierro', 6); choca(10.6, -37.1, 1.3, .7, alto=1.); tubo((10.3, y + .86, -37.), (10.3, y + 1.08, -37.), .15, .17, 'fierroc', 8)
    caja(13.6, y, -37.25, 1.5, 1.9, .5, 'madera'); choca(13.6, -37.25, 1.5, .5); caja(13.6, y + .5, -36.99, 1.3, .05, .03, 'mesa'); caja(13.6, y + 1.1, -36.99, 1.3, .05, .03, 'mesa'); [caja(13.1 + i * .22, y + 1.16, -37.02, .13, .22, .1, k) for i, k in enumerate(('rojo', 'amarillo', 'verde', 'blanco', 'azul'))]
    for x, z, k in ((20.7, -36.3, 'frazada'), (17.4, -36.3, 'cama')): caja(x, y, z, 1.45, .3, 2.1, 'madera'); caja(x, y + .3, z, 1.4, .2, 2.05, 'blanco'); caja(x, y + .42, z + .35, 1.46, .12, 1.4, k); caja(x, y + .5, z - .78, 1., .12, .36, 'blanco'); caja(x, y, z - 1.08, 1.5, .95, .07, 'mesa'); choca(x, z, 1.45, 2.1, alto=.7)
    caja(19., y, -37.2, .6, .6, .5, 'madera'); caja(19., y + .6, -37.2, .42, .26, .2, 'marron'); caja(19., y + .66, -37.08, .3, .14, .02, 'amarillo'); choca(19., -37.2, .6, .5, alto=.7) # la radio
    caja(18.8, y + .005, -33., 2.4, .02, 1.6, 'frazada'); caja(18.8, y + .012, -33., 2., .02, 1.2, 'crema')

def galpon():
    en('fijo'); x0, x1, z0, z1 = 27., 36., -41., -34.5; caja((x0 + x1) / 2, -.3, (z0 + z1) / 2, x1 - x0, .36, z1 - z0, 'barro')
    en('muros')
    for x, z, w, f in (((x0 + x1) / 2, z0, x1 - x0, .08), (x0, (z0 + z1) / 2, .08, z1 - z0), (x1, (z0 + z1) / 2, .08, z1 - z0)): caja(x, 0, z, w, 2.9, f, 'chapa'); choca(x, z, max(w, .3), max(f, .3))
    en('fijo')
    for x in (x0, (x0 + x1) / 2, x1): tubo((x, 0, z1), (x, 3.3, z1), .11, .1, 'palo'); redondo(x, z1, .15)
    en('techo2'); P = [(x0 - .4, 3.3, z1 + .5), (x1 + .4, 3.3, z1 + .5), (x1 + .4, 2.75, z0 - .3), (x0 - .4, 2.75, z0 - .3)]; cara(P, 'chapa', u=(1, 0, 0)); Q = [(p[0], p[1] - .08, p[2]) for p in P]; cara([Q[1], Q[0], Q[3], Q[2]], 'madera'); cara([Q[0], Q[1], P[1], P[0]], 'oxido'); cara([Q[1], Q[2], P[2], P[1]], 'oxido')
    for x, z in ((28.5, -39.5), (31., -39.), (34., -40.)): tubo((x, 3.12, z), (x + .8, 3.02, z + .3), .1, .1, 'piedra' if 'piedra' in COLORES else 'cemento', 5)
    en('fijo')
    for i, (x, z, a) in enumerate(((28.3, -39.8, 0), (28.3, -38.6, 0), (28.35, -39.3, .62), (29.7, -40.1, 0))): caja(x, .06 + a, z, 1.15, .6, .62 if i != 1 else .6, 'pajao', giro=azar(-6, 6), tapa='paja')
    choca(28.8, -39.4, 2.2, 1.7)
    for k in range(5): caja(33.4 + azar(-.1, .1), .06 + k * .07, -40.2, 2.9, .06, .24, 'madera', giro=azar(-4, 4))
    en('bidon'); caja(35.1, .06, -36.3, .36, .44, .22, 'rojo'); caja(35.1, .5, -36.3, .14, .08, .06, 'negro'); en('fijo'); choca(35.1, -36.3, .5, .4, alto=.6) # el bidón del fumigador
    caja(33.6, .06, -37.8, 1.7, .8, .7, 'madera'); choca(33.6, -37.8, 1.7, .7, alto=.9); caja(33.2, .86, -37.8, .3, .1, .12, 'fierro'); caja(34., .86, -37.7, .5, .05, .08, 'oxido', 20)

# ---------- cercos ----------
def cerco(L, tipo='palo', cada=2.4, roto=()):
    """tipo palo: dos varas; alambre: postes y tres hilos. roto: qué tramos faltan."""
    for a, b in zip(L[:-1], L[1:]):
        a, b = np.array(a, float), np.array(b, float); d = np.linalg.norm(b - a); n = max(1, round(d / cada)); g = -math.degrees(math.atan2(b[1] - a[1], b[0] - a[0])); P = [a + (b - a) * i / n for i in range(n + 1)]
        for i, p in enumerate(P): y = h(*p); t = 1.25 if tipo == 'palo' else 1.15; tubo((p[0], y - .3, p[1]), (p[0] + azar(-.05, .05), y + t, p[1] + azar(-.05, .05)), .085, .07, 'palo', 5)
        for i in range(n):
            p, q = P[i], P[i + 1]; m = (p + q) / 2
            if any(np.hypot(*(m - r)) < 1.3 for r in roto):
                if tipo == 'palo': tubo((p[0], h(*p) + .9, p[1]), (m[0], h(*m) + .06, m[1]), .055, .045, 'palo', 5)
                continue
            for y in ((.55, 1.02) if tipo == 'palo' else (.35, .68, 1.02)): tubo((p[0], h(*p) + y + azar(-.04, .04), p[1]), (q[0], h(*q) + y + azar(-.04, .04), q[1]), *((.055, .05, 'palo', 5) if tipo == 'palo' else (.018, .018, 'fierroc', 3)))
            choca(*m, np.hypot(*(q - p)) + .1, .2, g, alto=1.1, tipo='cerco')
def cercos():
    en('fijo'); cerco([(16.6, -17.4), (3, -17.4), (3, -45), (41, -45), (41, -17.4), (23.4, -17.4)], roto=[(30., -17.4)])
    for x in (16.6, 23.4): tubo((x, -.3, -17.4), (x, 2.5, -17.4), .14, .12, 'palo', 7); redondo(x, -17.4, .2)
    tubo((16.4, 2.42, -17.4), (23.6, 2.5, -17.4), .1, .1, 'palo', 6)
    cerco([(-7.2, 24.6), (-14, 21.5), (-30, 18), (-50, 15.2), (-61, 14.4)], 'alambre', 3.4, roto=[(-22., 19.8)]); cerco([(23.5, 7), (40, 10.5), (61, 9)], 'alambre', 3.4, roto=[(34., 9.2)]); cerco([(-93, 93), (-93, -93), (93, -93), (93, 93), (-93, 93)], 'alambre', 4.)
    cerco([(-61, 14.4), (-88, 13.4)], 'alambre', 4., roto=[(-74., 13.9)]); cerco([(-52, 72), (-52, 44)], 'alambre', 4., roto=[(-52., 58.)]); cerco([(-20.6, 71), (-50, 72)], 'alambre', 4., roto=[(-36, 71.5)]); cerco([(-10.4, 71), (20, 72), (58, 71)], 'alambre', 4., roto=[(22., 72.)])
    cerco([(44, -44), (44, -86)], 'alambre', 4., roto=[(44, -62)]); cerco([(48, -40), (90, -40)], roto=[(66, -40)])
    en('porton'); [tubo((16.8, y, -17.4), (23.2, y, -17.4), .06, .06, 'palo', 5) for y in (.4, .8, 1.2)]; tubo((16.9, .3, -17.35), (23.1, 1.25, -17.35), .05, .05, 'palo', 5); [tubo((x, .3, -17.4), (x, 1.3, -17.4), .06, .06, 'palo', 5) for x in (17., 20., 23.)]; en('fijo')
    cerco([(-28, 29), (-15, 30.6)], roto=[(-18.6, 30.2)]); cerco([(-28, 29), (-29.5, 41)])

# ---------- lo suelto ----------
def molino():
    x, z = -25.5, 34.; y = h(x, z); A = 5.6
    for a in (-1, 1):
        for b in (-1, 1): tubo((x + a * .85, y - .2, z + b * .85), (x + a * .1, y + A, z + b * .1), .05, .045, 'fierroc', 4)
    for k in range(4):
        q0, q1 = (.85 - .75 * (k + i) / 4 for i in (0, 1)); y0, y1 = y + A * k / 4, y + A * (k + 1) / 4
        for a, b, c, d in ((-1, -1, 1, -1), (1, -1, 1, 1), (1, 1, -1, 1), (-1, 1, -1, -1)): tubo((x + a * q0, y0, z + b * q0), (x + c * q1, y1, z + d * q1), .028, .028, 'fierroc', 3); tubo((x + a * q1, y1, z + b * q1), (x + c * q1, y1, z + d * q1), .028, .028, 'fierroc', 3)
    redondo(x, z, .95); en('cola_molino'); caja(0, -.05, -.45, .08, .1, 1.2, 'fierro'); cara([(0, -.35, -1.), (0, -.45, -1.9), (0, .45, -1.9), (0, .35, -1.)], 'rojo'); cara([(0, .35, -1.), (0, .45, -1.9), (0, -.45, -1.9), (0, -.35, -1.)], 'rojo')
    en('rueda_molino'); tubo((0, 0, -.05), (0, 0, .12), .12, .1, 'fierro', 6)
    for k in range(14):
        a = k / 14 * math.tau; c, s = math.cos(a), math.sin(a); q = lambda r, t, zz: (c * r - s * t, s * r + c * t, zz); P = [q(.35, -.07, 0.), q(1.3, -.2, -.05), q(1.3, .2, .08), q(.35, .07, .03)]; cara(P, 'fierroc' if k % 5 else 'oxido'); cara(P[::-1], 'fierroc')
    en('fijo'); LUGAR['molino'] = [x, y + A, z]
    bx, bz = -20.5, 33.2; by = h(bx, bz); caja(bx, by, bz, 2.7, .55, .85, 'cemento', giro=8, tapa='cementoo'); caja(bx, by + .5, bz, 2.45, .06, .6, 'azul', giro=8); choca(bx, bz, 2.7, .85, 8, alto=.7); LUGAR['bebedero'] = [bx, by, bz]; tubo((x + .3, y + .5, z), (bx - 1.2, by + .75, bz), .035, .035, 'fierroc', 4)
def difunta():
    x, z = 2.4, 32.; y = h(x, z); LUGAR['difunta'] = [x, y, z]; g = 0; caja(x, y - .2, z, 1.7, .4, 1.5, 'cemento'); y += .2
    for a, b, w, f in ((0, -.42, 1.3, .16), (-.57, 0, .16, 1.), (.57, 0, .16, 1.)): caja(x + a, y, z + b, w, 1.05, f, 'ladrillo')
    for s in (-1, 1): P = [(x + s * .85, y + .95, z + .62), (x, y + 1.55, z + .62), (x, y + 1.55, z - .62), (x + s * .85, y + .95, z - .62)]; cara(P if s < 0 else P[::-1], 'rojo'); cara(P[::-1] if s < 0 else P, 'marron')
    cara([(x - .65, y + 1., z + .48), (x + .65, y + 1., z + .48), (x, y + 1.5, z + .48)], 'ladrillo'); caja(x, y + 1.5, z, .07, .62, .07, 'fierro'); caja(x, y + 1.85, z, .36, .07, .07, 'fierro')
    caja(x, y, z - .15, 1., .3, .4, 'callisa'); caja(x - .1, y + .3, z - .15, .5, .16, .2, 'rojo'); bola((x + .2, y + .42, z - .15), .1, 'piel', 4, 6); caja(x + .05, y + .4, z - .15, .16, .16, .14, 'virgen')
    for vx in (-.4, .42): tubo((x + vx, y + .3, z - .1), (x + vx, y + .44, z - .1), .03, .025, 'vela', 5)
    choca(x, z, 1.7, 1.5)
    for _ in range(64): # las botellas, todas vacías y con la tapa puesta
        a, d = azar(-.5, math.pi + .5), azar(.95, 2.3); bx, bz = x + math.cos(a) * d * 1.15, z + .2 + math.sin(a) * d * .8; by = h(bx, bz); k = R.choice(['plastico', 'verdebot', 'celeste', 'blanco', 'plastico']); tubo((bx, by, bz), (bx, by + .2, bz), .055, .055, k, 5); tubo((bx, by + .2, bz), (bx, by + .3, bz), .05, .02, k, 5, 'azul')
def vaca(x, z, giro, k='cuero'):
    y = h(x, z); g = math.radians(giro); W = lambda a, b, c: (x + a * math.cos(g) + c * math.sin(g), y + b, z - a * math.sin(g) + c * math.cos(g))
    for i in range(7): t = i / 6; a = -.75 + 1.3 * t; r = .34 + .1 * math.sin(math.pi * t); [tubo(W(a, .1 + r * math.sin(q0) * 1.2, r * math.cos(q0)), W(a, .1 + r * math.sin(q1) * 1.2, r * math.cos(q1)), .035, .035, 'hueso', 4) for q0, q1 in ((0, 1.), (1., 2.1), (2.1, 3.1))]
    bola(W(-.1, .16, -.06), (.72, .28, .72) if abs(math.sin(g)) > .7 else (.85, .28, .36), k, 5, 8); tubo(W(-.8, .42, 0), W(.8, .46, 0), .07, .06, 'hueso', 5); bola(W(-.8, .2, 0), .3, k, 5, 7); tubo(W(.7, .35, 0), W(1.15, .15, .1), .13, .1, k, 6)
    tubo(W(1.1, .16, .1), W(1.62, .08, .2), .16, .08, 'hueso', 6); [tubo(W(1.15, .24, .1 + s * .1), W(1.1, .42, .1 + s * .36), .035, .015, 'hueso', 4) for s in (-1, 1)]
    for a, s in ((-.8, 1), (-.55, 1), (.5, 1), (.7, 1)): tubo(W(a, .15, .2), W(a + azar(-.1, .2), .06, .85), .06, .04, k, 5); tubo(W(a + .05, .06, .85), W(a + azar(-.2, .3), .05, 1.2), .04, .05, k, 5)
    redondo(x, z, .75, alto=.6)
def patio():
    x, z = 6.4, -24.; tubo((x, -.1, z), (x, .75, z), .85, .85, 'ladrillo', 12, 'negro'); tubo((x, .7, z), (x, .76, z), .92, .92, 'cemento', 12, 'negro'); redondo(x, z, .95, alto=.9)
    for s in (-1, 1): tubo((x + s * .85, 0, z), (x + s * .85, 2.1, z), .06, .06, 'palo', 5)
    tubo((x - 1., 2.1, z), (x + 1., 2.1, z), .06, .06, 'palo', 5); tubo((x, 2.1, z), (x, 1.1, z), .015, .015, 'paja', 3); tubo((x, .85, z), (x, 1.1, z), .13, .16, 'madera', 7); LUGAR['pozo'] = [x, 0, z]
    for p in ((26., -28.6), (32.5, -29.4)): tubo((p[0], 0, p[1]), (p[0], 1.9, p[1]), .05, .05, 'palo', 5); redondo(*p, .1)
    tubo((26., 1.85, -28.6), (32.5, 1.85, -29.4), .015, .015, 'cemento', 3)
    for t, w, a, k in ((.15, .8, .95, 'blanco'), (.36, .5, .7, 'azul'), (.52, .42, .5, 'rojo'), (.7, 1.1, 1.1, 'crema')): px, pz = 26 + 6.5 * t, -28.6 - .8 * t; caja(px, 1.85 - a, pz, w, a, .04, k, giro=7)
    for k in range(26): tubo((4.6 + (k % 7) * .24 + (k // 7 % 2) * .12, .13 + (k // 7) * .21, -31.4), (4.6 + (k % 7) * .24 + (k // 7 % 2) * .12, .13 + (k // 7) * .21, -30.3), .12, .11, 'marron', 6, 'paja')
    choca(5.4, -30.85, 1.9, 1.2, alto=1.); tubo((7.6, 0, -30.2), (7.6, .45, -30.2), .3, .3, 'palo', 8, 'paja'); redondo(7.6, -30.2, .3, alto=.5); tubo((7.6, .42, -30.2), (7.95, .95, -30.), .025, .025, 'madera', 4); caja(7.6, .42, -30.2, .2, .1, .05, 'fierroc', 30)
    for x, z, g in ((12.2, -24.6, 12), (13.5, -23.4, 60)): caja(x, 0, z, .5, .45, .5, 'madera', g); choca(x, z, .5, .5, g, alto=.5)
    tubo((38.2, 0, -21.5), (38.2, 6.2, -21.5), .13, .1, 'palo', 6); caja(38.2, 5.5, -21.5, 1.6, .1, .1, 'palo', 20); redondo(38.2, -21.5, .18)
def puente():
    x, z = PUENTE; g = -math.degrees(math.atan2(-10, 9)); a = math.radians(g); y = max(h(x + 1.9 * math.cos(a), z - 1.9 * math.sin(a)), h(x - 1.9 * math.cos(a), z + 1.9 * math.sin(a)))
    for k in range(-1, 2, 2): caja(x + math.sin(a) * k * 1.3, y - .22, z + math.cos(a) * k * 1.3, 4., .2, .2, 'palo', g)
    for i in range(15): t = (i - 7) * .27; caja(x + math.cos(a) * t, y - .03, z - math.sin(a) * t, .24, .07, 3.4 + azar(-.15, .15), 'madera', g + azar(-2, 2))
    MAPA['puente'] = [x, z, 2.1, 1.75, a, y + .04]
def compuerta():
    i = int(np.argmin(np.hypot(ace[:, 0] + 14, ace[:, 1] - 14.8))); p, q = ace[i], ace[i + 1]; g = -math.degrees(math.atan2(q[1] - p[1], q[0] - p[0])); a = math.radians(g); y = h(*p) + .85; x, z = p
    for s in (-1, 1): caja(x + math.sin(a) * s * 1.05, y - 1., z + math.cos(a) * s * 1.05, .3, 1.7, .3, 'cemento', g); redondo(x + math.sin(a) * s * 1.05, z + math.cos(a) * s * 1.05, .25)
    caja(x, y + .6, z, .2, .14, 2.3, 'cemento', g); caja(x, y - .75, z, .08, .95, 1.8, 'oxido', g); tubo((x, y + .2, z), (x, y + 1.25, z), .035, .035, 'fierro', 5)
    for k in range(10): b, c = k / 10 * math.tau, (k + 1) / 10 * math.tau; tubo((x + .3 * math.cos(b), y + 1.2, z + .3 * math.sin(b)), (x + .3 * math.cos(c), y + 1.2, z + .3 * math.sin(c)), .03, .03, 'rojo', 4)
def vinia():
    en('fijo')
    for z in np.arange(-34, -5, 3.1):
        for x in np.arange(-55, -17, 4.75): y = h(x, z); tubo((x, y - .2, z), (x, y + 1.55, z), .06, .055, 'palo', 5)
        for a in (.75, 1.45): [tubo((x, h(x, z) + a, z), (x + 4.75, h(x + 4.75, z) + a, z), .016, .016, 'fierroc', 3) for x in np.arange(-55, -18, 4.75) if x + 4.75 < -16]
        for x in np.arange(-54.2, -18.5, 1.35): y = h(x, z); tubo((x, y - .1, z), (x + azar(-.12, .12), y + .8, z + azar(-.05, .05)), .055, .04, 'marron', 5); MAPA['parra'].append([round(v, 2) for v in (x, y, z)])
        choca(-36.6, z, 37.4, .5, alto=1.5, tipo='parra')
def arboles():
    ang = lambda i: ace[min(i + 1, len(ace) - 1)] - ace[max(i - 1, 0)]; i, k = 3, 0
    while i < len(ace) - 3: # la hilera de álamos, al norte del agua
        d = ang(i); d /= np.linalg.norm(d); p = ace[i] + np.array((d[1], -d[0])) * 2.7; k += 1; i += 4
        if min(np.hypot(*(cam - p).T)) < 4.6 or azar(0, 1) < .07: continue
        MAPA['alamos'].append([*p, azar(6.6, 9.2)])
    for x in np.arange(-57, 58, 3.3): MAPA['alamos'].append([x + azar(-.4, .4), -57.5 + azar(-.3, .3), azar(7.5, 10)])
    for z in np.arange(-53, 5, 3.3): MAPA['alamos'].append([-58.5 + azar(-.3, .3), z, azar(7, 9.5)])
    for z in np.arange(-15, -3, 3.): MAPA['alamos'].append([44.5, z, azar(6.5, 8.5)])
    for x, z, r in ((5.6, -39.5, 3.3), (38, -30, 2.6), (-33, 40, 2.9), (33, 20, 3.), (47, -34, 3.2), (-6, -14, 2.7), (-44, 34, 2.8), (20, 44, 3.1), (42, 48, 2.8), (-3, -42, 2.6)): MAPA['algarrobos'].append([x, z, r])
    for x in np.arange(-90, 92, 3.6): MAPA['alamos'].append([x + azar(-.4, .4), -90. + azar(-.3, .3), azar(7.5, 10)])
    for z in np.arange(-86, 0, 3.6): MAPA['alamos'].append([-90. + azar(-.3, .3), z, azar(7, 9.5)])
    for z in np.arange(-36, -10, 3.4): MAPA['alamos'].append([54. + azar(-.3, .3), z, azar(6.5, 9)])
    for z in np.arange(16, 34, 3.3): MAPA['alamos'].append([-83.5 + azar(-.3, .3), z, azar(6.5, 8.5)])
    for x, z, r in ((-66, 21, 2.9), (-60, 48, 3.1), (-34, 58, 3.), (-4, 62, 3.), (14, 63, 2.7), (40, 64, 3.2), (72, 58, 3.), (84, 66, 2.6), (60, 47, 2.8), (-74, 62, 2.9), (-84, 46, 2.6), (62, -56, 3.3), (78, -74, 3.1), (56, -78, 2.7), (86, -52, 2.8), (72.5, 14.5, 2.5), (87.5, 14.5, 2.6), (72.5, 26.5, 2.5), (87.5, 26.5, 2.4), (-78, -20, 3.), (-72, -44, 2.7), (4, -66, 3.), (22, -76, 2.8), (-8, -80, 3.2)): MAPA['algarrobos'].append([x, z, r])
    for x in np.arange(-56, -18, 6.2): # el olivar
        for z in np.arange(-84, -62, 5.6): MAPA['algarrobos'].append([x + azar(-.3, .3), z + azar(-.3, .3), azar(1.5, 1.9)])
    en('fijo')
    for a in MAPA['alamos']: x, z, t = a; y = h(x, z); a[:] = [round(v, 2) for v in (x, y, z, t)]; tubo((x, y - .2, z), (x, y + t * .7, z), .15, .06, 'palo', 5); redondo(x, z, .24)
    for a in MAPA['algarrobos']:
        x, z, r = a; y = h(x, z); a[:] = [round(v, 2) for v in (x, y, z, r)]; tubo((x, y - .3, z), (x + .15, y + r * .55, z - .1), .32, .24, 'marron', 7); redondo(x, z, .42)
        for k in range(5): b = k / 5 * math.tau + azar(0, 1); tubo((x + .15, y + r * .5, z - .1), (x + math.cos(b) * r * .6, y + r * (.95 + azar(0, .2)), z + math.sin(b) * r * .6), .16, .06, 'marron', 5)
    for _ in range(80): # piedras
        x, z = azar(-90, 90), azar(-90, 90)
        if min(np.hypot(*(cam - (x, z)).T)) < 3 or 0 < x < 43 and -47 < z < -15 or abs(z - 82) < 7 or 52 < x < 93 and -20 < z < 32: continue
        s = azar(.15, .42); bola((x, h(x, z) + s * .2, z), (s * 1.3, s * .8, s), 'cemento' if azar(0, 1) < .6 else 'cementoo', 4, 6)

def casita(x0, x1, z0, z1, alto, mat, techo='chapa', puertas=(), ventanas=(), lado=()):
    """Una casa cerrada: no se entra. puertas y ventanas, sobre el frente (+z); lado: ventanas sobre la pared del este."""
    cx, cz, w, f = (x0 + x1) / 2, (z0 + z1) / 2, x1 - x0, z1 - z0; en('muros'); caja(cx, -.3, cz, w, alto + .3, f, mat); choca(cx, cz, w, f); en('fijo'); caja(cx, -.3, cz, w + .16, .55, f + .16, 'ladrillo')
    for x in puertas: caja(x, 0, z1 + .02, 1.14, 2.2, .1, 'madera'); caja(x, .04, z1 + .05, .98, 2.08, .1, 'puerta')
    for x in ventanas: caja(x, .95, z1 + .02, 1.2, 1.2, .1, 'madera'); caja(x - .28, 1., z1 + .06, .54, 1.08, .08, 'puerta'); caja(x + .28, 1., z1 + .06, .54, 1.08, .08, 'puerta')
    for z in lado: caja(x1 + .02, .95, z, .1, 1.2, 1.2, 'madera'); caja(x1 + .06, 1., z, .08, 1.08, 1.1, 'puerta')
    en('techos')
    if techo == 'plano': caja(cx, alto, cz, w + .3, .16, f + .3, 'madera', tapa='barro')
    elif techo == 'chapa': P = [(x0 - .3, alto + .05, z1 + .4), (x1 + .3, alto + .05, z1 + .4), (x1 + .3, alto + .75, z0 - .2), (x0 - .3, alto + .75, z0 - .2)]; cara(P, 'chapa', u=(1, 0, 0)); Q = [(p[0], p[1] - .08, p[2]) for p in P]; cara([Q[0], Q[1], P[1], P[0]], 'oxido'); cara([Q[1], Q[2], P[2], P[1]], 'oxido'); cara([(x1, alto - .02, z1), (x1, alto - .02, z0), (x1, alto + .7, z0)], mat, u=(0, 0, -1))
    else:
        cu = alto + f * .32
        for s in (1, -1): zb = cz + s * (f / 2 + .35); P = [(x0 - .3, alto - .02, zb), (x1 + .3, alto - .02, zb), (x1 + .3, cu, cz), (x0 - .3, cu, cz)]; cara(P if s > 0 else [P[1], P[0], P[3], P[2]], 'teja', u=(1, 0, 0)); Q = [(p[0], p[1] - .1, p[2]) for p in P]; cara([Q[0], Q[1], P[1], P[0]] if s > 0 else [Q[1], Q[0], P[0], P[1]], 'madera')
        cara([(x1, alto - .02, z1), (x1, alto - .02, z0), (x1, cu - .12, cz)], mat, u=(0, 0, -1))
    en('fijo')
def pueblito():
    """El almacén, tres casas cerradas, la capilla y la plaza, con el carro y los cajones."""
    casita(64., 73., -9.5, -3.2, 3.3, 'cal', 'plano', puertas=(68.5,), ventanas=(65.8, 71.2), lado=(-6.4,)); LUGAR['almacen'] = [68.5, 0, -2.6]
    en('techos'); caja(68.5, 3.3, -3.25, 9.2, .8, .22, 'cal', tapa='adobe'); en('fijo'); cara([(65.9, 3.36, -3.1), (71.1, 3.36, -3.1), (71.1, 3.97, -3.1), (65.9, 3.97, -3.1)], 'letrero', uv=[(0, 0), (1, 0), (1, 1), (0, 1)])
    for x in np.linspace(64.3, 72.7, 4): tubo((x, 0, -.9), (x, 2.6, -.9), .08, .08, 'palo', 6); redondo(x, -.9, .14)
    en('techos'); P = [(63.8, 2.62, -.6), (73.2, 2.62, -.6), (73.2, 3.05, -3.1), (63.8, 3.05, -3.1)]; cara(P, 'chapa', u=(1, 0, 0)); cara([(p[0], p[1] - .07, p[2]) for p in (P[0], P[1])] + [P[1], P[0]], 'oxido'); en('fijo')
    caja(68.5, -.3, -2., 9.2, .4, 2.4, 'ladrillo', tapa='piso'); caja(65.6, .1, -2.7, 1.9, .42, .42, 'madera'); choca(65.6, -2.7, 1.9, .42, alto=.6)
    for x, z, a in ((71.6, -2.6, .5), (72.2, -2.5, .5), (71.9, -2.6, .95)): caja(x, .1 if a < .6 else .55, z, .55, .45, .45, 'madera', azar(-9, 9))
    choca(71.9, -2.6, 1.2, .5, alto=.9); tubo((63.2, 0, -1.4), (63.2, 1., -1.4), .3, .3, 'oxido', 9, 'negro'); redondo(63.2, -1.4, .34)
    casita(56.5, 61.5, -8.4, -3.4, 2.7, 'adobe', puertas=(58.,), ventanas=(60.2,)); casita(86.6, 92., -9., -3.6, 2.8, 'cal', 'teja', puertas=(88.,), ventanas=(90.4,)); casita(56.6, 62., 11., 16., 2.7, 'cal', 'teja', ventanas=(58., 60.4), lado=(13.4,))
    casita(77., 82.5, -12.4, -3.4, 3.8, 'cal', 'teja', puertas=(79.75,), lado=(-6., -9.)) # la capilla
    en('muros'); caja(79.75, 3.6, -3.9, 1.7, 2.6, .5, 'cal', tapa='adobe'); en('fijo'); caja(79.75, 6.2, -3.9, .09, .95, .09, 'fierro'); caja(79.75, 6.72, -3.9, .5, .09, .09, 'fierro'); caja(79.75, 4.9, -3.63, .7, .85, .04, 'negro'); tubo((79.75, 5.05, -3.55), (79.75, 5.4, -3.55), .22, .1, 'amarillo', 8)
    x, z = 80., 20.5 # la plaza: el mástil en el medio
    caja(x, -.2, z, 3.2, .5, 3.2, 'cemento', tapa='piso'); caja(x, .3, z, 1.5, .4, 1.5, 'ladrillo', tapa='cemento'); choca(x, z, 3.2, 3.2, alto=.6); choca(x, z, 1.5, 1.5, alto=1.); tubo((x, .7, z), (x, 7.4, z), .07, .05, 'blanco', 6)
    for i, k in enumerate(('celeste', 'blanco', 'celeste')):
        for f in ((0, 1), (1, 0)): P = [(x + .06, 6.9 - i * .32, z), (x + 1.5, 6.75 - i * .32, z + .2), (x + 1.5, 6.43 - i * .32, z + .2), (x + .06, 6.58 - i * .32, z)]; cara(P if f[0] else P[::-1], k)
    for bx, bz, g in ((76., 17., 0), (84., 17., 0), (76., 24.2, 0), (84., 24.2, 0)): caja(bx, .4, bz, 1.8, .07, .5, 'madera'); caja(bx, .45, bz - .24, 1.8, .5, .06, 'madera'); [caja(bx + s * .7, 0, bz, .08, .42, .45, 'fierro') for s in (-1, 1)]; choca(bx, bz, 1.8, .5, alto=.6)
    for px, pz in ((73.4, 13.6), (86.6, 13.6), (73.4, 27.4), (86.6, 27.4)): tubo((px, 0, pz), (px, 3.2, pz), .06, .05, 'fierro', 6); bola((px, 3.35, pz), .2, 'crema', 5, 7); redondo(px, pz, .12)
    for cx, cz, a, g in ((64.6, 10.4, 0, 8), (65.5, 10.7, 0, -14), (65., 10.5, .5, 22), (66.3, 10.1, 0, 5)): caja(cx, a, cz, .8, .5, .6, 'madera', g); caja(cx, a + .12, cz, .84, .06, .64, 'fierroc', g)
    choca(65.4, 10.5, 2.4, 1.2, alto=1.); LUGAR['cajones'] = [65.4, 0, 10.5]
    x, z = 83.6, 8.8; caja(x, .62, z, 2.6, .1, 1.5, 'madera', 12); [caja(x + .1 * s, .72, z + s * .72, 2.6, .5, .07, 'madera', 12) for s in (-1, 1)]; LUGAR['carro'] = [x, 0, z]; choca(x, z, 2.8, 1.6, 12, alto=1.1) # el carro
    for s in (-1, 1):
        c = (x + .2 * s, .62, z + s * .92); tubo((c[0], .62, c[2] - .05), (c[0], .62, c[2] + .05), .12, .12, 'fierro', 7)
        for k in range(12): a, b = k / 12 * math.tau, (k + 1) / 12 * math.tau; tubo((c[0] + .6 * math.cos(a), .62 + .6 * math.sin(a), c[2]), (c[0] + .6 * math.cos(b), .62 + .6 * math.sin(b), c[2]), .05, .05, 'marron', 4); (k % 2 == 0) and tubo((c[0], .62, c[2]), (c[0] + .6 * math.cos(a), .62 + .6 * math.sin(a), c[2]), .025, .025, 'madera', 4)
    for s in (-1, 1): tubo((x + 1.2, .66, z + s * .5 - .25), (x + 3.3, .1, z + s * .45 - .7), .05, .05, 'palo', 5)
def puesto():
    """El rancho del puestero, de techo de barro: él está arriba."""
    casita(-77., -71., 20., 25., 2.5, 'adobe', 'plano', puertas=(-72.6,), ventanas=(-75.2,), lado=(22.4,)); LUGAR['puesto'] = [-73.4, 2.66, 23.6]
    en('fijo'); caja(-75.4, 2.66, 21.6, 1.7, .1, .8, 'frazada', 12); tubo((-72.2, 2.66, 21.), (-72.2, 2.96, 21.), .16, .14, 'fierroc', 7); [tubo((-70.6 + s * .22, -.1, 24.4), (-71.1 + s * .22, 1.1, 24.4), .035, .035, 'palo', 4) for s in (-1, 1)] # la escalera, tirada abajo
    for k in range(6): tubo((-69.6, .08, 25.8 + k * .42), (-69., .08, 25.8 + k * .42), .035, .035, 'palo', 4)
    for q in (-69.6, -69.): tubo((q, .08, 25.5), (q, .08, 28.2), .045, .045, 'palo', 5)
    cerco([(-80, 28), (-80, 35), (-72, 36)], roto=[(-80, 31)]); tubo((-66.8, 0, 22.), (-66.8, 1.1, 22.), .1, .1, 'palo', 6); tubo((-66.8, 0, 24.4), (-66.8, 1.1, 24.4), .1, .1, 'palo', 6); tubo((-66.8, 1., 21.8), (-66.8, 1., 24.6), .07, .07, 'palo', 6); choca(-66.8, 23.2, .2, 2.6, alto=1.1)
    for x, z in ((-78.4, 23.), (-78.7, 23.7)): tubo((x, 0, z), (x, .8, z), .28, .28, 'oxido', 9, 'azul'); redondo(x, z, .3, alto=.9)
def oveja(x, z, giro):
    y = h(x, z); g = math.radians(giro); W = lambda a, b, c: (x + a * math.cos(g) + c * math.sin(g), y + b, z - a * math.sin(g) + c * math.cos(g)); bola(W(0, .2, 0), (.48, .24, .4), 'crema', 5, 8); bola(W(.1, .3, .05), (.3, .18, .26), 'hueso', 4, 7); tubo(W(.42, .2, 0), W(.72, .1, .08), .1, .07, 'hueso', 5)
    for a in (-.3, -.12, .2, .34): tubo(W(a, .12, .2), W(a + azar(-.1, .1), .04, .66), .035, .025, 'marron', 4)
    redondo(x, z, .45, alto=.4)
def gallina(x, z): y = h(x, z); bola((x, y + .08, z), (.17, .09, .13), 'marron', 4, 6); tubo((x + .12, y + .08, z), (x + .26, y + .05, z + .05), .04, .03, 'hueso', 4); caja(x + .3, y + .03, z + .05, .05, .05, .03, 'rojo')
def cosas():
    """Lo que se lleva en brazos: centrado, de costado (x hacia adelante). El juego las saca de acá."""
    for n in ('tablas', 'lena', 'agua', 'comida', 'nafta', 'caballito', 'cajon', 'martillo'): en('cosa_' + n); globals()['_c_' + n]()
    en('fijo')
def _c_tablas(): [caja((-.05, .1, .02)[k], -.05 + k * .055, 0, .22, .05, 1.5, 'madera', (2, -3, 1)[k]) for k in range(3)]
def _c_lena(): [tubo((a, b, -.32), (a, b, .32), .075, .07, 'marron', 6, 'paja') for a, b in ((-.12, 0), (.04, -.01), (.18, .01), (-.04, .13), (.12, .13), (.04, .25))]
def _c_agua(): caja(0, -.02, 0, .36, .05, .5, 'plastico'); [tubo((a, 0, b), (a, .3, b), .07, .07, 'celeste', 6) or tubo((a, .3, b), (a, .38, b), .035, .035, 'azul', 5) for a in (-.09, .09) for b in (-.16, 0, .16)]
def _c_comida(): caja(0, -.05, 0, .38, .24, .5, 'madera'); [tubo((a, .15, b), (a, .3, b), .06, .06, k, 7, 'fierroc') for a, b, k in ((-.09, -.14, 'rojo'), (.09, -.12, 'verde'), (-.08, .05, 'amarillo'), (.09, .06, 'rojo'), (0, .18, 'crema'))]
def _c_nafta(): caja(0, -.1, 0, .2, .44, .36, 'rojo'); caja(0, .34, .08, .06, .08, .1, 'negro'); caja(0, .36, -.08, .05, .05, .16, 'rojo')
def _c_caballito(): caja(0, 0, 0, .16, .08, .06, 'marron'); caja(.08, .06, 0, .06, .1, .05, 'marron'); [caja(a, -.07, 0, .03, .08, .05, 'mesa') for a in (-.06, .06)]
def _c_cajon(): caja(0, 0, 0, .7, .42, .5, 'madera'); caja(0, .16, 0, .74, .06, .54, 'fierroc'); [tubo((a, .4, b), (a, .52, b), .07, .07, k, 6) for a, b, k in ((-.2, .05, 'rojo'), (0, -.08, 'crema'), (.18, .08, 'verde'))]
def _c_martillo(): tubo((0, 0, 0), (0, .3, 0), .02, .02, 'palo', 4); caja(.02, .28, 0, .14, .06, .05, 'fierro')
def bomba(): x, z = 9.2, -22.6; tubo((x, -.1, z), (x, .95, z), .1, .08, 'fierro', 8); tubo((x, .8, z), (x + .1, .74, z + .36), .05, .045, 'fierro', 6); tubo((x, .95, z), (x - .1, 1.16, z - .5), .025, .02, 'fierroc', 5); bola((x, .98, z), .11, 'fierro', 4, 7); caja(x + .1, 0, z + .5, .6, .26, .5, 'cemento', tapa='azul'); redondo(x, z, .2); choca(x + .1, z + .5, .6, .5, alto=.4); LUGAR['bomba'] = [x, 0, z]

def agua():
    en('agua'); L = ace; s = 0.; W = 1.02
    for i in range(len(L) - 1):
        d0, d1 = L[i] - L[max(i - 1, 0)] if i else L[1] - L[0], L[i + 1] - L[i]; n0, n1 = (np.array((-d[1], d[0])) / np.linalg.norm(d) * W for d in (d0, d1)); a, b = L[i], L[i + 1]; l = np.linalg.norm(b - a); y0, y1 = h(*a) + .47, h(*b) + .47
        q = [(a + n0, y0, 0, s), (b + n1, y1, 0, s + l), (b - n1, y1, 1, s + l), (a - n0, y0, 1, s)]; PIEZAS.setdefault('agua', []).append(([np.array((p[0], y, p[1])) for p, y, _, _ in q], [(u, v) for _, _, u, v in q], 'agua')); s += l
    AG = [y for *_, y in ()]

# ---------- Blender ----------
def objeto(nombre, L):
    V, F, UV, MI, mats = [], [], [], [], []
    for P, uv, m in L:
        if m not in mats: mats.append(m)
        n = len(V); V += [B(p) for p in P]; F.append(tuple(range(n, n + len(P)))); UV += uv; MI.append(mats.index(m))
    me = bpy.data.meshes.new(nombre); me.from_pydata(V, [], F); u = me.uv_layers.new(name='uv'); u.data.foreach_set('uv', np.array(UV, 'f4').ravel()); me.polygons.foreach_set('material_index', MI)
    for m in mats: me.materials.append(bpy.data.materials.get(m) or bpy.data.materials.new(m))
    me.update(); ob = bpy.data.objects.new(nombre, me); bpy.context.scene.collection.objects.link(ob); return ob
def exporta(nombre, obs, **k):
    bpy.ops.object.select_all(action='DESELECT'); [o.select_set(True) for o in obs]; ruta = f'{RAIZ}/modelos/{nombre}.glb'; bpy.ops.export_scene.gltf(filepath=ruta, export_format='GLB', use_selection=True, export_yup=True, export_animations=False, export_materials='EXPORT', export_image_format='NONE', **k); print(nombre, os.path.getsize(ruta) // 1024, 'KB', sum(len(o.data.polygons) for o in obs), 'caras')
def rincones(obs):
    """Cycles calcula cuánto cielo ve cada punto del suelo: los rincones y el pie de las cosas quedan más oscuros."""
    if not MUESTRAS: a = Image.open(f'{RAIZ}/arte/suelo.png'); return np.array(a)[..., 3] / 255.
    me = bpy.data.meshes.new('suelo'); n = N + 1; me.from_pydata([(XX.flat[i], -ZZ.flat[i], H.flat[i]) for i in range(n * n)], [], [(j * n + i, (j + 1) * n + i, (j + 1) * n + i + 1, j * n + i + 1) for j in range(N) for i in range(N)]); me.polygons.foreach_set('use_smooth', [True] * len(me.polygons)); u = me.uv_layers.new(name='uv'); li = np.array([l.vertex_index for l in me.loops]); u.data.foreach_set('uv', np.stack([(li % n) / N, 1 - (li // n) / N], 1).astype('f4').ravel())
    g = bpy.data.objects.new('suelo', me); s = bpy.context.scene; s.collection.objects.link(g); m = bpy.data.materials.new('suelo'); m.use_nodes = True; im = bpy.data.images.new('ao', M, M, float_buffer=True); t = m.node_tree.nodes.new('ShaderNodeTexImage'); t.image = im; m.node_tree.nodes.active = t; me.materials.append(m)
    V, F = [], []
    def copa(c, r):
        q = len(V); V.extend([(c[0] + r[0] * a, -c[2] + r[2] * b, c[1] + r[1] * d) for a, b, d in ((1, 0, 0), (0, 1, 0), (-1, 0, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1))]); F.extend([(q + i, q + (i + 1) % 4, q + 4) for i in range(4)] + [(q + (i + 1) % 4, q + i, q + 5) for i in range(4)])
    for x, y, z, t in MAPA['alamos']: copa((x, y + t * .55, z), (.8, t * .45, .8))
    for x, y, z, r in MAPA['algarrobos']: copa((x, y + r * 1.15, z), (r, r * .55, r))
    for x, y, z in MAPA['parra']: copa((x, y + 1.15, z), (.75, .5, .4))
    c = bpy.data.meshes.new('copas'); c.from_pydata(V, [], F); co = bpy.data.objects.new('copas', c); s.collection.objects.link(co)
    s.render.engine = 'CYCLES'; s.cycles.samples = MUESTRAS; s.world = s.world or bpy.data.worlds.new('w'); s.world.light_settings.distance = 3.; bpy.ops.object.select_all(action='DESELECT'); g.select_set(True); bpy.context.view_layer.objects.active = g; bpy.ops.object.bake(type='AO', margin=2); a = np.empty(M * M * 4, 'f4'); im.pixels.foreach_get(a); a = a.reshape(M, M, 4)[::-1, :, 0]; bpy.data.objects.remove(co); bpy.data.objects.remove(g); return gaussian_filter(np.clip(a, 0, 1), .7)
def suelo(ao):
    e = (np.arange(M) + .5) / M * LADO - LADO / 2; X, Z = np.meshgrid(e, e); n = nube(M, 1.6); n2 = nube(M, 7.); dc, dd, ds, da = (distancia(X, Z, L) for L in (cam, des, sen, ace)); dp = distancia(X, Z, pis)
    t = np.maximum.reduce([1 - sua(dc + n * .25, 1.7, 3.), 1 - sua(dd + n * .25, 1.4, 2.6), 1 - sua(ds + n * .3, .6, 2.)]); t = np.maximum(t, (1 - sua(caja_(X, Z, 9, -29, 24, -20) + n * .9, 0, 5)) * .85); t = np.maximum(t, (1 - sua(np.hypot(X + 21, Z - 35.5) + n * .7, 2., 6.)) * .9); t = np.maximum(t, 1 - sua(np.hypot(X - 2.4, Z - 33) + n * .3, 1., 3.2)); t = np.maximum(t, sua(n2 + n * .3, 1.35, 2.1) * .75)
    t = np.maximum(t, (1 - sua(dp + n * .5, 3.4, 5.6)) * .92); t = np.maximum(t, (1 - sua(caja_(X, Z, 73, 14, 87, 27) + n * .6, 0, 3.)) * (.55 + .45 * (np.minimum(np.abs(X - 80), np.abs(Z - 20.5)) < 1.6))); t = np.maximum(t, 1 - sua(caja_(X, Z, 58, -3, 90, 3) + n * .7, 0, 2.5)); t = np.maximum(t, (1 - sua(caja_(X, Z, -78, 24, -68, 30) + n * .8, 0, 4)) * .9)
    v = (X > -57) & (X < -16) & (Z > -36) & (Z < -4); s = np.abs((Z + 34 + 1.55) % 3.1 - 1.55); t = np.where(v, np.maximum(t, 1 - sua(s + n * .12, .35, .9)), t)
    huella = np.exp(-((np.minimum(np.abs(dc), np.abs(dp)) - .85) / .28) ** 2) # las dos huellas de las ruedas
    alto = sua(n2 * .5 + nube(M, 3.) * .5, -.5, .9) * .75; past = (1 - sua(caja_(X, Z, 23, 11, 58, 28), 0, 4)); past2 = 1 - sua(caja_(X, Z, 24, -14, 41, 1), 0, 4); past3 = 1 - sua(caja_(X, Z, -20, -12, 8, 10), 0, 5); past4 = np.maximum.reduce([1 - sua(caja_(X, Z, *q), 0, 6) for q in ((50, -84, 88, -44), (-48, 46, -24, 68), (4, 46, 54, 68), (-88, 52, -56, 72), (-86, -56, -64, -4), (-10, -86, 38, -54))]); alto = np.maximum(alto, np.maximum.reduce([past, past2 * .95, past3 * .8, past4 * .92]) * (.75 + .25 * sua(n, -1, 1))); alto *= 1 - sua(t, .15, .6); alto *= sua(caja_(X, Z, 3, -45, 41, -17.4), -.1, 1.) * .9 + .1; alto = np.where(v, alto * .25, alto); alto = np.maximum(alto, .75 * np.exp(-((da - 2.) / .5) ** 2) * (1 - t)); alto *= sua(da, 1., 1.5)
    hum = np.maximum(1 - sua(da, .7, 2.2), .8 * (1 - sua(np.hypot(X + 20.5, Z - 33.2), 1., 2.6))); hum = np.maximum(hum, .45 * huella * t)
    Image.fromarray((np.clip(np.stack([t, alto, hum, ao], -1), 0, 1) * 255 + .5).astype('u1'), 'RGBA').save(f'{RAIZ}/arte/suelo.png', optimize=True)

def chata():
    """La camioneta de la casa: es la chata del juego (autos3d), con menos caras y el color en los vértices."""
    sys.path[:0] = [os.path.join(RAIZ, '../../src/godot-piso7/herramientas/autos3d')]; import hace; hace.arma('chata'); bpy.context.view_layer.update(); V, F, C = [], [], []; dg = bpy.context.evaluated_depsgraph_get()
    for o in list(bpy.data.objects):
        if o.type not in ('MESH', 'CURVE') or o.hide_render: continue
        e = o.evaluated_get(dg); me = e.to_mesh(); q = len(V); Mx = np.array(o.matrix_world); v = np.array([tuple(x.co) for x in me.vertices]).reshape(-1, 3); V.extend((v @ Mx[:3, :3].T + Mx[:3, 3]).tolist())
        for p in me.polygons: m = me.materials[p.material_index] if len(me.materials) else None; F.append([q + i for i in p.vertices]); C.append(tuple(m.diffuse_color)[:3] if m else (.5, .5, .5))
    V = np.array(V); bpy.ops.wm.read_factory_settings(use_empty=True); print('chata entera', len(F), V.min(0), V.max(0)); me = bpy.data.meshes.new('chata'); V[:, 0] -= (V[:, 0].min() + V[:, 0].max()) / 2; me.from_pydata(V.tolist(), [], F); me.update(); col = me.color_attributes.new('Color', 'FLOAT_COLOR', 'CORNER'); c = np.ones((len(me.loops), 4), 'f4')
    for p in me.polygons: c[p.loop_start:p.loop_start + p.loop_total, :3] = C[p.index]
    col.data.foreach_set('color', c.ravel()); o = bpy.data.objects.new('chata', me); bpy.context.scene.collection.objects.link(o); bpy.context.view_layer.objects.active = o; o.select_set(True); d = o.modifiers.new('d', 'DECIMATE'); d.ratio = min(1, 9000 / max(1, len(me.polygons) * 2)); bpy.ops.object.modifier_apply(modifier='d')
    m = bpy.data.materials.new('chata'); o.data.materials.append(m); exporta('chata', [o], export_vertex_color='ACTIVE')

LUGAR = {}; MAPA = {'parra': [], 'alamos': [], 'algarrobos': [], 'lugares': LUGAR, 'choca': CHOCA}
def letrero():
    """arte/letrero.png: el cartel del almacén, pintado a mano y gastado."""
    from PIL import ImageDraw, ImageFont
    im = Image.new('RGB', (136, 16), (92, 40, 32)); d = ImageDraw.Draw(im); f = ImageFont.load_default(13); d.text((68, 7), 'ALMACÉN', (226, 206, 160), f, anchor='mm'); a = np.array(im).astype(float) * (.86 + .28 * np.random.default_rng(2).random((16, 136, 1))); Image.fromarray(a.clip(0, 255).astype('u1')).save(f'{RAIZ}/arte/letrero.png')
if __name__ == '__main__':
    os.makedirs(f'{RAIZ}/datos', exist_ok=True); letrero()
    if 'chata' in sys.argv: chata(); sys.exit()
    bpy.ops.wm.read_factory_settings(use_empty=True); casa(); galpon(); cercos(); molino(); difunta(); vaca(-27.5, 22.5, 25); vaca(9.5, 12.4, -60, 'cueror'); vaca(33, 15, 110); vaca(-24, 67, 200, 'cueror'); vaca(-58, 40, 70); vaca(50, 12, 15); vaca(70, -62, 130, 'cueror'); [oveja(*q) for q in ((-8., 60., 30), (-9.6, 61.4, 170), (-40, 44, 80), (48, -20, 200), (34, 58, 60))]; [gallina(*q) for q in ((-68.4, 26.4), (-69.9, 23.8), (61.6, 1.2), (14.2, -26.6))]; pueblito(); puesto(); cosas(); bomba(); patio(); puente(); compuerta(); vinia(); arboles(); agua(); choca(33.2, -23.6, 4.9, 1.9, 24, alto=1.7)
    MAPA['agua'] = [[round(float(v), 2) for v in p] for p in ace]; trozos = {}
    for n, l in PIEZAS.items():
        for q in l:
            k = n
            if n in ('fijo', 'muros', 'techos'): c = np.mean(q[0], 0); k = f'{n}_{int((c[0] + LADO / 2) // 32)}_{int((c[2] + LADO / 2) // 32)}'; k = 'muros' if n == 'muros' and 8 < c[0] < 23 and -39 < c[2] < -30 else k
            trozos.setdefault(k, []).append(q)
    obs = [objeto(n, l) for n, l in trozos.items()]
    for o in obs: o.hide_render = o.name in ('agua', 'rueda_molino', 'cola_molino', 'mesada', 'puerta_rota') or o.name.startswith(('cosa_', 'tapa', 'rota', 'puerta_', 'porton'))
    exporta('campo', obs); suelo(rincones(obs)); bpy.ops.wm.save_as_mainfile(filepath='/tmp/campo.blend', compress=True)
    H.astype('<f4').tofile(f'{RAIZ}/datos/alturas.bin'); json.dump(MAPA, open(f'{RAIZ}/datos/mapa.json', 'w'), separators=(',', ':')); print({k: len(v) for k, v in MAPA.items()})
