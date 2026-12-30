"""El valle de los Caps. 1 y 2, modelado en Blender: el callejón con su acequia y las cuatro compuertas, las tres casas, los parrales, la pista del fumigador y el galpón.
Escribe modelos/campo.glb, arte/suelo.png (tierra, pasto alto, humedad y los rincones oscuros que calcula Cycles) y datos/ (alturas y mapa).
    [MUESTRAS=48] python herramientas/campo.py
Medidas en metros y ejes de Godot: x a la derecha, y arriba, z hacia el sur. En el Cap. 1 la cámara mira desde el sudoeste (se ven las caras -x y +z), así se avanza bajando por la pantalla; en el Cap. 2, desde el sudeste (+x y +z). Las casas del Cap. 1 van espejadas (espejo) para que la pared cortada sea la que da a la cámara.
El lugar es el Aeroclub Tupungato (OpenStreetMap): la pista de 1.024 m y el canal que corre derecho 65 m al sur de ella. El mapa está girado unos 15,6 grados para que los dos queden sobre x; la cordillera está hacia -x."""
import json, math, os, sys
import bpy
import numpy as np
from scipy.ndimage import gaussian_filter
from PIL import Image
AQUI = os.path.dirname(os.path.abspath(__file__)); RAIZ = os.path.join(AQUI, '..'); sys.path.insert(0, AQUI)
from arte import COLORES

R = np.random.default_rng(1613); LX, LZ, NX, NZ, MX, MZ = 384., 160., 768, 320, 2304, 960 # metros, cuadros del terreno, píxeles del mapa de suelo
MUESTRAS = int(os.environ.get('MUESTRAS', 24)); azar = lambda a, b: float(R.uniform(a, b))
TAM = {'adobe': 208, 'cal': 208, 'ladrillo': 208, 'teja': 208, 'cania': 208, 'chapa': 208, 'madera': 208, 'palo': 64, 'piso': 208, 'barro': 128}
B = lambda p: (p[0], -p[2], p[1])

# ---------- el lugar ----------
TOMERO, VECINO, CERRADA = 146., 60., -8. # el centro de cada casa, sobre x
CZ0, CZ1, ANCHO, FONDO_GAL, ALTO, E = 18., 25., 10., 2.6, 2.75, .34
COMPUERTAS = [122., 85., 30., -24.]
CAMINO = [(196, 29), (150, 29), (100, 29.4), (60, 29), (20, 29.3), (-20, 29), (-66, 29), (-78, 27), (-84, 20), (-85, 8), (-84, -6), (-84, -20)]
ACEQUIA = [(200, 34), (150, 34.2), (110, 33.8), (60, 34.2), (10, 33.9), (-40, 34.1), (-90, 33.8), (-140, 34.2), (-200, 34)]
PISTA_Z, PISTA_A, AVION, GALPON = -31., 9., (-104., -50.), (-150., -59.)
SENDA = [(-84, -20), (-90, -42), (-104, -45), (-126, -47), (-150, -49)]
MOLINO = (38., 20.); FUEGO = (105., 25.2); CAJA = (-17., 27.2); ENTE = (-42., 29.)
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
cam, ace, sen = curva(CAMINO, 1.), curva(ACEQUIA, 1.), curva(SENDA, 1.)
sua = lambda x, a, b: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
def nube(f, c, s, semilla, l): a = gaussian_filter(np.random.default_rng(semilla).standard_normal((f, c)), s * c / LX * .5, mode='wrap'); return a / a.std()
caja_ = lambda X, Z, x0, z0, x1, z1: np.hypot(np.maximum(0, np.maximum(x0 - X, X - x1)), np.maximum(0, np.maximum(z0 - Z, Z - z1)))
def alturas():
    X, Z = np.meshgrid(np.linspace(-LX / 2, LX / 2, NX + 1), np.linspace(-LZ / 2, LZ / 2, NZ + 1)); h = .32 * nube(NZ + 1, NX + 1, 14, 5, 0) + .1 * nube(NZ + 1, NX + 1, 4, 6, 0)
    da = distancia(X, Z, ace); h *= sua(da, 3., 16) * sua(distancia(X, Z, cam), 3, 9) * sua(np.abs(Z - PISTA_Z), PISTA_A, PISTA_A + 9) * sua(distancia(X, Z, sen), 3, 10)
    for c in (TOMERO, VECINO, CERRADA): h *= sua(caja_(X, Z, c - 8, 16, c + 8, 29), 0, 5)
    h *= sua(caja_(X, Z, GALPON[0] - 9, GALPON[1] - 9, GALPON[0] + 9, GALPON[1] + 14), 0, 6); h *= sua(np.minimum(LX / 2 - np.abs(X), LZ / 2 - np.abs(Z)), 0, 12)
    h -= .06 * (1 - sua(distancia(X, Z, cam), 1.4, 2.4)); h += .22 * np.exp(-((da - 1.75) / .6) ** 2) - .9 * (1 - sua(da, .45, 1.3)); return X, Z, h
XX, ZZ, H = alturas()
def h(x, z):
    a, b = np.clip((x / LX + .5) * NX, 0, NX - .001), np.clip((z / LZ + .5) * NZ, 0, NZ - .001); i, j = int(a), int(b); a -= i; b -= j
    return float((H[j, i] * (1 - a) + H[j, i + 1] * a) * (1 - b) + (H[j + 1, i] * (1 - a) + H[j + 1, i + 1] * a) * b)

# ---------- las piezas ----------
PIEZAS = {}; CHOCA = []; _en = ['fijo']; _y = [0.]; _esp = [None]
def en(n): _en[0] = n
def cara(P, mat, uv=None, u=None):
    """Cuatro (o más) puntos en orden contrario al reloj vistos de afuera. mat: una textura, o un color de COLORES. u: hacia dónde corre la textura."""
    if _esp[0] is not None: P = [(2 * _esp[0] - p[0], p[1], p[2]) for p in P][::-1]; uv = uv and uv[::-1]; u = None if u is None else (u[0], -u[1], -u[2])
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
def choca(x, z, w, f, giro=0., alto=9., tipo=''):
    if _esp[0] is not None: x, giro = 2 * _esp[0] - x, -giro
    CHOCA.append([round(v, 3) for v in (x, z, w / 2, f / 2, math.radians(giro), alto)] + [tipo])
def redondo(x, z, r, alto=9., tipo=''):
    if _esp[0] is not None: x = 2 * _esp[0] - x
    CHOCA.append([round(v, 3) for v in (x, z, r, 0, 0, alto)] + [tipo])
def espejo(cx, *que):
    """Arma eso dado vuelta alrededor de cx, de este a oeste: las caras, los choques, los lugares y los faroles."""
    antes = {k: list(v) for k, v in LUGAR.items()}; f = len(MAPA['faroles']); _esp[0] = cx
    for q in que: q()
    _esp[0] = None
    for k, v in LUGAR.items():
        if antes.get(k) != v: v[0] = round(2 * cx - v[0], 2)
    for v in MAPA['faroles'][f:]: v[0] = round(2 * cx - v[0], 2)

# ---------- las casas: adobe, techo de caña, chimenea de ladrillo y galería ----------
def pared(n, a, b, fijo, eje, huecos=(), corta=False, mat='adobe', alto=ALTO, y=.12):
    """Una pared de a hasta b. Las que dan a la cámara van cortadas: lo de arriba se va con el techo cuando uno entra. huecos: (centro, ancho, desde, hasta, qué)."""
    C = .8; bajo, arr = f'muros_{n}', f'techo_{n}' if corta else f'muros_{n}'
    def pone(c, w, y0, y1, f=E, m=mat, sale=0., tapa=None):
        for q, d, u in ((bajo, y0, min(y1, C)), (arr, max(y0, C), y1)) if corta else ((bajo, y0, y1),):
            if w > .01 and u - d > .005: en(q); caja(*((c, y + d, fijo + sale, w, u - d, f) if eje == 'x' else (fijo + sale, y + d, c, f, u - d, w)), m, tapa=tapa or ('adobe' if m == mat else m))
    p = a
    for c, w, y0, y1, que in sorted(huecos):
        pone((p + c - w / 2) / 2, c - w / 2 - p, 0, alto); pone(c, w, 0, y0); pone(c, w, y1, alto); p = c + w / 2
        for s in (-1, 1): pone(c + s * (w / 2 - .04), .08, y0, y1, E + .08, 'madera')
        pone(c, w, y1 - .08, y1 + .04, E + .1, 'madera')
        if que in ('luz', 'noche'):
            pone(c, w - .1, y0, y1 - .05, .04, 'vidriol' if que == 'luz' else 'azul'); pone(c, .05, y0, y1, .1, 'madera'); pone(c, w, (y0 + y1) / 2, (y0 + y1) / 2 + .05, .1, 'madera'); pone(c, w + .16, y0 - .08, y0 + .02, E + .2, 'madera')
        if que == 'rota': [pone(c + d, .14, y0, y0 + q, .04, 'vidrio') for d, q in ((-.44, .5), (.42, .3), (-.2, .16), (.24, .12))]
        if que == 'cerrada': pone(c, w - .1, 0, y1 - .06, .08, 'puerta'); pone(c + .35, .07, .95, 1.07, .2, 'fierro')
    pone((p + b) / 2, b - p, 0, alto); q = a
    for c, w, y0, y1, que in sorted(huecos):
        if que != 'puerta': continue
        m, l = (q + c - w / 2) / 2, c - w / 2 - q; choca(*((m, fijo, l, E) if eje == 'x' else (fijo, m, E, l)), alto=9.); q = c + w / 2
    m, l = (q + b) / 2, b - q; choca(*((m, fijo, l, E) if eje == 'x' else (fijo, m, E, l)), alto=9.)
def vivienda(n, cx, puerta, fondo=()):
    """La casa del valle. n: su nombre. Tiene la puerta y dos ventanas prendidas al frente, como en el juego publicado."""
    x0, x1, y = cx - ANCHO / 2, cx + ANCHO / 2, .12; zc = (CZ0 + CZ1) / 2; en('fijo'); caja(cx, -.4, zc, ANCHO + .1, .4 + y, CZ1 - CZ0 + .1, 'piso'); caja(cx, -.4, CZ1 + FONDO_GAL / 2, ANCHO + .5, .4 + y, FONDO_GAL, 'piso', frente='ladrillo'); _y[0] = y
    pared(n, x0, x1, CZ1 - E / 2, 'x', [(cx - .4, 1.2, 0, 2.1, puerta), (cx - 3.1, 1.4, .9, 2.05, 'luz'), (cx + 2.8, 1.4, .9, 2.05, 'luz')], corta=True); pared(n, CZ0 + E, CZ1 - E, x1 - E / 2, 'z', corta=True)
    pared(n, x0, x1, CZ0 + E / 2, 'x', fondo); pared(n, CZ0 + E, CZ1 - E, x0 + E / 2, 'z')
    if puerta == 'puerta': en('fijo'); caja(cx - 1.34, y, CZ1 + .34, 1.08, 2.02, .07, 'puerta', giro=20)
    en('techo_' + n); v = .45; al, cu = ALTO + y - .05, ALTO + y + 1.15; X0, X1 = x0 - v, x1 + v; zf = CZ1 + FONDO_GAL + .35; bf = ALTO - .32
    for P in ([(X0, bf, zf), (X1, bf, zf), (X1, cu, zc), (X0, cu, zc)], [(X1, al, CZ0 - v), (X0, al, CZ0 - v), (X0, cu, zc), (X1, cu, zc)]):
        cara(P, 'cania', u=(1, 0, 0)); Q = [(p[0], p[1] - .14, p[2]) for p in P]; cara([Q[1], Q[0], Q[3], Q[2]], 'madera'); cara([Q[0], Q[1], P[1], P[0]], 'madera'); cara([Q[1], Q[2], P[2], P[1]], 'madera'); cara([Q[3], Q[0], P[0], P[3]], 'madera')
    f = lambda z: bf + (cu - bf) * (zf - z) / (zf - zc) - .13
    for x, s in ((x1 - .02, 1), (x0 + .02, -1)): t = [(x, ALTO + y - .1, CZ1 - .02), (x, ALTO + y - .1, CZ0 + .05), (x, cu - .14, zc), (x, f(CZ1), CZ1 - .02)]; cara(t if s > 0 else t[::-1], 'adobe', u=(0, 0, -s))
    cara([(x0, ALTO + y - .1, CZ1), (x1, ALTO + y - .1, CZ1), (x1, f(CZ1), CZ1), (x0, f(CZ1), CZ1)], 'adobe')
    caja(cx + 3.2, cu - 1., zc - 1.2, .75, 1.9, .75, 'ladrillo'); caja(cx + 3.2, cu + .9, zc - 1.2, .92, .14, .92, 'ladrillo'); LUGAR['chimenea_' + n] = [cx + 3.2, cu + 1.1, zc - 1.2]
    for x in np.linspace(x0 + .1, x1 - .1, 4): en('techo_' + n); tubo((x, 1., CZ1 + FONDO_GAL - .15), (x, bf + .06, CZ1 + FONDO_GAL - .15), .1, .09, 'palo', 6); en('fijo'); tubo((x, 0, CZ1 + FONDO_GAL - .15), (x, 1., CZ1 + FONDO_GAL - .15), .1, .1, 'palo', 6); redondo(x, CZ1 + FONDO_GAL - .15, .14)
    en('techo_' + n); caja(cx, bf - .06, CZ1 + FONDO_GAL - .15, ANCHO + .5, .14, .14, 'palo')
    for x, k in ((cx - 1.9, 'blanco'), (cx + 1.2, 'rojo')): # la ristra de ajos y la de ajíes
        for i in range(6): bola((x + (i % 2) * .08, 1.95 - i * .13, CZ1 + .12), (.07, .07, .06), k, 3, 5)
    en('fijo')
    for x, r in ((x0 + .7, .22), (x1 - .5, .24), (x1 - 1.1, .17)): tubo((x, y, CZ1 + 2.1), (x, y + r * 1.6, CZ1 + 2.1), r * .75, r, 'ladrillo', 8, 'carbon'); bola((x, y + r * 2.3, CZ1 + 2.1), (r * 1.4, r * 1.2, r * 1.4), 'verde', 4, 7); redondo(x, CZ1 + 2.1, r, alto=.6)
    caja(cx + 3., y, CZ1 + .5, 1.7, .42, .4, 'madera'); choca(cx + 3., CZ1 + .5, 1.7, .4, alto=.5); _y[0] = 0.; LUGAR['casa_' + n] = [cx - .4, y, CZ1 + .7]; MAPA['pisos'].append([x0 - .2, x1 + .2, CZ0, CZ1 + FONDO_GAL, y]); farol(x1 + 1.8, 27.3)
def farol(x, z, alto=3.4):
    en('fijo'); y = h(x, z); tubo((x, y - .3, z), (x, y + alto, z), .09, .07, 'palo', 6); caja(x - .3, y + alto - .12, z, .9, .09, .09, 'palo'); tubo((x - .62, y + alto - .35, z), (x - .62, y + alto - .1, z), .02, .02, 'fierro', 3); caja(x - .62, y + alto - .72, z, .22, .34, .22, 'vidriol'); caja(x - .62, y + alto - .4, z, .3, .07, .3, 'fierro'); caja(x - .62, y + alto - .76, z, .28, .05, .28, 'fierro'); redondo(x, z, .14); MAPA['faroles'].append([round(x - .62, 2), round(y + alto - .8, 2), round(z, 2)])
def pon(que, x, z, y=.12): LUGAR[que] = [round(x, 2), round(y, 2), round(z, 2)]
def mesa(x, z, w, f, a=.76, mat='madera'): caja(x, .12 + a - .06, z, w, .06, f, mat); [caja(x + s * (w / 2 - .07), .12, z + t * (f / 2 - .07), .08, a - .06, .08, 'mesa') for s in (-1, 1) for t in (-1, 1)]; choca(x, z, w, f, alto=.9)
def silla(x, z, g):
    caja(x, .54, z, .42, .05, .42, 'madera', g); a = math.radians(g); [caja(x + p * math.cos(a) + q * math.sin(a), .12, z - p * math.sin(a) + q * math.cos(a), .05, .42, .05, 'mesa', g) for p in (-.17, .17) for q in (-.17, .17)]; caja(x - math.sin(a) * .19, .56, z - math.cos(a) * .19, .42, .55, .05, 'madera', g)
def cuadro(x, y, w, a, marco='mesa', tela='crema', dibujo=()): caja(x, y, CZ0 + E + .03, w, a, .06, marco); caja(x, y + .05, CZ0 + E + .05, w - .1, a - .1, .06, tela); [caja(x + dx, y + dy, CZ0 + E + .07, ww, aa, .06, k) for dx, dy, ww, aa, k in dibujo]
def charco(L, n=''):
    """Baba verde: manchas chatas en el piso."""
    for x, z, r, y in L:
        for q, k, u in ((r, 'baba', 0.), (r * .5, 'babal', .006)): cara([(x + math.cos(-a) * q * (1 + .16 * math.sin(3 * a + x)), y + .012 + u, z + math.sin(-a) * q * .8) for a in np.linspace(0, math.tau, 9)[:-1]], k)
def adentro_tomero():
    en('fijo'); c, y, zf = TOMERO, .12, CZ0 + E
    caja(c - 2.6, y + .004, 21.6, 3.1, .015, 2., 'rojo'); [caja(c - 3.95 + i * .3, y + .012, 21.6, .13, .012, 2., ('amarillo', 'azul', 'blanco', 'naranja')[i % 4]) for i in range(10)]
    mesa(c - 2.7, 20.9, 1.9, 1.); T = y + .76; caja(c - 3.3, T, 20.8, .62, .4, .3, 'marron'); caja(c - 3.42, T + .08, 20.96, .26, .24, .02, 'mesa'); caja(c - 3.14, T + .16, 20.96, .22, .14, .02, 'vidriol'); tubo((c - 3.05, T + .4, 20.75), (c - 2.85, T + .95, 20.7), .012, .008, 'cromo', 3); pon('radio', c - 3.3, 21.)
    tubo((c - 2.5, T, 20.85), (c - 2.5, T + .16, 20.85), .11, .06, 'amarillo', 7); bola((c - 2.5, T + .3, 20.85), (.09, .16, .09), 'vidriol', 5, 7); tubo((c - 2.5, T + .44, 20.85), (c - 2.5, T + .52, 20.85), .05, .03, 'fierro', 6); pon('quinque', c - 2.5, 21.25); LUGAR['luz_tomero'] = [c - 2.5, T + .55, 20.9]
    bola((c - 2.12, T + .07, 21.1), .07, 'marron', 4, 7); tubo((c - 2.12, T + .1, 21.1), (c - 2.04, T + .24, 21.1), .01, .01, 'cromo', 3); bola((c - 1.95, T + .11, 20.8), (.13, .12, .12), 'cromo', 5, 8); tubo((c - 1.86, T + .1, 20.8), (c - 1.72, T + .2, 20.8), .03, .02, 'cromo', 4); pon('mate', c - 2., 21.)
    silla(c - 2.3, 22., 180); bola((c - 3.4, y + .24, 21.9), (.28, .26, .28), 'paja', 6, 9); tubo((c - 3.4, y + .46, 21.9), (c - 3.4, y + .62, 21.9), .06, .05, 'verdebot', 6); pon('damajuana', c - 3.4, 21.9); redondo(c - 3.4, 21.9, .28, alto=.5)
    cuadro(c - .9, 1.35, .72, .85, 'negro', 'pajao', [(0, .1, .2, .5, 'negro'), (0, .56, .28, .05, 'negro'), (.2, .1, .03, .55, 'negro')]); pon('foto', c - .9, 18.6); caja(c + .1, 1.45, zf + .02, .46, .6, .03, 'blanco'); caja(c + .1, 1.92, zf + .03, .46, .14, .03, 'rojo'); [caja(c + .1, 1.55 + i * .09, zf + .035, .36, .02, .02, 'cementoo') for i in range(4)]; pon('calendario', c + .1, 18.6)
    caja(c - 2.2, 1.0, zf + .16, 1.7, .06, .3, 'madera'); [tubo((c - 2.75 + i * .33, 1.06, zf + .16), (c - 2.75 + i * .33, 1.24, zf + .16), .07, .07, k, 6, 'crema') for i, k in enumerate(('rojo', 'naranja', 'amarillo', 'rojo'))]; pon('dulces', c - 2.5, 18.7); [caja(c - 3. + i * .1, 1.2, zf + .06, .09, 1.35, .08 + .03 * (i % 2), 'cama') for i in range(4)]; tubo((c - 3.2, 2.56, zf + .08), (c - 1.2, 2.56, zf + .08), .025, .025, 'fierro', 4); pon('ventana', c - 1.8, 18.8)
    caja(c + 2.3, y, 18.75, 1.7, .62, .7, 'marron'); caja(c + 2.3, y + .62, 18.75, 1.74, .1, .74, 'mesa'); [caja(c + 2.3 + s * .55, y, 18.76, .1, .74, .76, 'fierro') for s in (-1, 1)]; caja(c + 2.3, y + .4, 19.11, .18, .2, .04, 'amarillo'); choca(c + 2.3, 18.75, 1.7, .7, alto=.8); caja(c + 1.9, y + .72, 18.7, .3, .12, .18, 'rojo'); tubo((c + 2.9, y + .72, 18.75), (c + 2.9, y + .96, 18.75), .035, .03, 'vela', 5); bola((c + 2.9, y + 1.02, 18.75), (.025, .06, .025), 'vidriol', 3, 5); LUGAR['vela_tomero'] = [c + 2.9, 1.35, 18.95]
    en('escopeta'); tubo((c + 1.6, 1.62, zf + .07), (c + 2.1, 1.7, zf + .07), .07, .04, 'marron', 6); tubo((c + 2.1, 1.71, zf + .07), (c + 3.2, 1.73, zf + .07), .03, .025, 'fierroc', 6); en('fijo'); pon('escopeta', c + 2.3, 18.9); tubo((c + 1.6, 2.2, zf + .06), (c + 1.6, 2.24, zf + .1), .3, .3, 'paja', 10); bola((c + 1.4, 2.2, zf + .1), (.32, .3, .05), 'paja', 5, 10); bola((c + 1.4, 2.22, zf + .14), (.16, .16, .1), 'pajao', 5, 8); pon('sombrero', c + 1.3, 18.6)
    silla(c + 4., 19.2, 0); en('mochila'); caja(c + 4., .6, 19.2, .4, .46, .26, 'lona'); caja(c + 4., .66, 19.36, .26, .2, .1, 'pajao'); tubo((c + 3.74, 1.12, 19.2), (c + 4.26, 1.12, 19.2), .1, .1, 'verde', 7); en('fijo'); pon('mochila', c + 4., 19.2); redondo(c + 4., 19.2, .25, alto=.6)
    en('pala'); tubo((c - 4.5, y + .3, 19.3), (c - 4.6, y + 1.5, 19.05), .025, .025, 'palo', 5); caja(c - 4.48, y, 19.34, .24, .34, .05, 'fierroc', 30); en('fijo'); pon('pala', c - 4.5, 19.3)
    caja(c - 3.9, y, 23.6, 1.3, .3, 2., 'madera'); caja(c - 3.9, y + .3, 23.6, 1.24, .18, 1.95, 'blanco'); caja(c - 3.9, y + .4, 23.9, 1.3, .12, 1.3, 'frazada'); caja(c - 3.9, y + .48, 22.9, .8, .12, .34, 'crema'); choca(c - 3.9, 23.6, 1.3, 2., alto=.6); MAPA['adentro'].append([c - 5, c + 5, CZ0, CZ1 + .1, 'tomero'])
def adentro_vecino():
    en('fijo'); c, y, zf = VECINO, .12, CZ0 + E; mesa(c - 1.6, 20.9, 1.9, 1.); T = y + .76
    caja(c - 2.2, T, 20.8, .34, .012, .26, 'blanco', 14); pon('nota', c - 2.2, 21.); en('mapa'); caja(c - 1.5, T, 21., .62, .014, .44, 'crema', -8); caja(c - 1.5, T + .01, 21., .04, .012, .36, 'rojo', 22); en('fijo'); pon('mapa', c - 1.5, 21.1); tubo((c - .95, T, 20.7), (c - .95, T + .18, 20.7), .04, .035, 'vela', 5); bola((c - .95, T + .24, 20.7), (.025, .06, .025), 'vidriol', 3, 5); LUGAR['luz_vecino'] = [c - .95, T + .6, 20.8]
    caja(c - .2, y + .2, 22., .42, .05, .42, 'madera', 30, incl=84); caja(c - .2, y, 22.2, .42, .5, .05, 'madera', 30, incl=80); [caja(c - .2 + p, y + .1 * q, 21.8, .05, .05, .42, 'mesa', 30) for p in (-.15, .15) for q in (0, 3)]; choca(c - .2, 22., .6, .6, 30, alto=.4)
    caja(c + 1.6, y, 18.75, 1.5, 2.1, .6, 'madera'); caja(c + 1.6, y + .1, 18.84, 1.36, 1.9, .5, 'negro'); [caja(c + 1.6, y + .55 + i * .5, 18.8, 1.4, .05, .56, 'mesa') for i in range(3)]; [caja(c + 1.6 + s * 1.02, y + .05, 19.3, .06, 1.95, .66, 'madera', s * 18) for s in (-1, 1)]; [tubo((c + 1.1 + i * .3, y + .6 + (i % 2) * .5, 18.95), (c + 1.1 + i * .3, y + .74 + (i % 2) * .5, 18.95), .07, .08, k, 6) for i, k in enumerate(('blanco', 'celeste', 'crema'))]; choca(c + 1.6, 18.75, 1.5, .6); pon('alacena', c + 1.6, 19.2)
    for _ in range(14): caja(c + 1.6 + azar(-.8, .8), y, 19.6 + azar(-.3, .5), azar(.05, .14), .02, azar(.05, .1), 'blanco', azar(0, 90))
    en('botiquin'); caja(c + 3.6, .7, 19., .42, .3, .2, 'blanco'); caja(c + 3.6, .8, 19.1, .05, .15, .03, 'rojo'); caja(c + 3.6, .85, 19.1, .15, .05, .03, 'rojo'); en('fijo'); caja(c + 3.6, y, 19., .7, .58, .5, 'madera'); choca(c + 3.6, 19., .7, .5, alto=.7); pon('botiquin', c + 3.6, 19.)
    cuadro(c - .1, 1.4, .7, .55, 'mesa', 'celeste', [(-.12, .08, .1, .24, 'rojo'), (.04, .08, .1, .28, 'amarillo'), (.18, .08, .08, .16, 'blanco')]); pon('fotoVecino', c - .1, 18.7); pon('ventanaRota', c - 2.6, 18.8); [caja(c - 2.6 + azar(-.6, .6), y, 18.7 + azar(0, .6), .1, .015, .07, 'vidrio', azar(0, 90)) for _ in range(9)]
    [caja(x0, 1. + i * .3, z0, .03, .09, 1.1, 'negro', incl=0) for i in range(3) for x0, z0 in ((c - 5 + E + .01, 21.4 + i * .1),)]; pon('arañazos', c - 4.4, 21.4)
    en('juguete'); jx, jz = c - 3.4, 23.2; caja(jx, y + .1, jz, .3, .14, .1, 'marron', 20); caja(jx + .16, y + .2, jz - .05, .1, .18, .08, 'marron', 20); [caja(jx + p, y, jz, .04, .12, .08, 'mesa', 20) for p in (-.1, .1)]; en('fijo'); pon('juguete', jx, jz)
    charco([(c + 2.2, 21.3, .42, y), (c + 1.4, 22.2, .5, y), (c + .6, 23., .38, y), (c - .1, 23.9, .46, y), (c - .5, 25.4, .4, y), (c - 1.2, 26.7, .5, y)]); pon('mancha', c + 1.4, 22.2); caja(c + 3.9, y, 23.3, 1.3, .3, 2., 'madera'); caja(c + 3.9, y + .3, 23.3, 1.24, .18, 1.95, 'blanco'); caja(c + 3.7, y + .4, 23.7, 1.3, .14, 1., 'azul', 18); choca(c + 3.9, 23.3, 1.3, 2., alto=.6); MAPA['adentro'].append([c - 5, c + 5, CZ0, CZ1 + .1, 'vecino'])

# ---------- el galpón del fumigador: chapa curva ----------
def galpon():
    c, zc = GALPON; W, z0, z1 = 7., zc - 7, zc + 7; yh = lambda d: 1.3 + 4. * math.sqrt(max(0., 1 - (d / W) ** 2)); en('fijo'); caja(c, -.3, zc, 2 * W, .42, z1 - z0, 'cemento'); en('techo_galpon'); n = 14; A = [math.pi * k / n for k in range(n + 1)]
    q = lambda a, z, r=0.: (c + (W + r) * math.cos(a), .12 + 1.3 + (4. + r) * math.sin(a), z)
    for a, b in zip(A[:-1], A[1:]): cara([q(a, z1 + .3), q(a, z0), q(b, z0), q(b, z1 + .3)], 'chapa', u=(0, 0, 1)); cara([q(a, z0, -.05), q(a, z1 + .3, -.05), q(b, z1 + .3, -.05), q(b, z0, -.05)], 'chapa', u=(0, 0, 1)); cara([q(a, z1 + .3, -.12), q(a, z1 + .3, .03), q(b, z1 + .3, .03), q(b, z1 + .3, -.12)], 'fierroc')
    for s in (-1, 1): en('muros_galpon'); caja(c + s * W, .12, zc, .1, 1.3, z1 - z0, 'chapa'); choca(c + s * W, zc, .3, 14.2)
    en('muros_galpon'); caja(c - W + .75, .12, zc, .06, 2.4, z1 - z0 - .1, 'chapa'); caja(c, .12, z0 + .06, 2 * W - 1.6, 2.4, .08, 'chapa'); caja(c, .12, z0 + .12, 2 * W - 1.6, .7, .04, 'cementoo'); choca(c, z0, 14., .3)
    X = np.concatenate([np.linspace(-W, -1.7, 9), np.linspace(1.7, W, 9)])
    for a, b in zip(X[:-1], X[1:]):
        for s, z in ((1, z1), (-1, z0 - .02)):
            pa = [(a, .0, yh(a)), (b, .0, yh(b))] if not (a < 0 < b and s > 0) else [(a, 2.9, yh(a)), (b, 2.9, yh(b))]
            if a < 0 < b:
                m = np.linspace(a, b, 6)
                for u, v in zip(m[:-1], m[1:]): en('techo_galpon'); P = [(c + u, .12 + pa[0][1], z), (c + v, .12 + pa[0][1], z), (c + v, .12 + yh(v), z), (c + u, .12 + yh(u), z)]; cara(P, 'chapa', u=(1, 0, 0)); cara(P[::-1], 'chapa', u=(1, 0, 0))
                continue
            for g, d0, d1 in (('muros_galpon', 0, .8), ('techo_galpon', .8, None)): en(g); P = [(c + a, .12 + d0, z), (c + b, .12 + d0, z), (c + b, .12 + (d1 or yh(b)), z), (c + a, .12 + (d1 or yh(a)), z)]; cara(P, 'chapa', u=(1, 0, 0)); cara(P[::-1], 'chapa', u=(1, 0, 0))
    for s in (-1, 1): choca(c + s * 4.35, z1, 5.3, .3)
    en('techo_galpon'); caja(c - 2.55, .12, z1 + .12, 1.8, 2.8, .08, 'verdem'); caja(c - 2.55, 1.5, z1 + .17, 1.8, .1, .05, 'verde'); caja(c, 2.95, z1 + .15, 5.6, .14, .14, 'fierro'); [caja(c + s * 4.6, 1.5, z1 + .05, 1.1, .7, .06, 'negro') for s in (-1, 1)]
    caja(c, 3.3, z1 + .08, 6.2, .8, .08, 'madera'); y0, y1 = 3.36, 4.04; cara([(c - 3., y0, z1 + .18), (c + 3., y0, z1 + .18), (c + 3., y1, z1 + .18), (c - 3., y1, z1 + .18)], 'letrero', uv=[(1, .5), (0, .5), (0, 1), (1, 1)]); caja(c, 4.3, z1 + .4, .5, .16, .5, 'fierro'); caja(c, 4.24, z1 + .4, .3, .08, .3, 'vidriol'); MAPA['faroles'].append([c, 4., z1 + .9]); LUGAR['casa_galpon'] = [c, .12, z1 + .8]; MAPA['pisos'].append([c - W, c + W, z0, z1 + .1, .12]); MAPA['adentro'].append([c - W, c + W, z0, z1 + .1, 'galpon'])
    en('fijo'); F = z0 + .14; caja(c - 4., 1.2, F, 1.7, 1.15, .06, 'madera'); caja(c - 4., 1.25, F + .03, 1.6, 1.05, .05, 'puertao'); [caja(c - 4.6 + i % 5 * .27, 1.98 - i // 5 * .17, F + .05, .17, .05, .04, 'blanco') for i in range(18)]; caja(c - 3.9, 1.3, F + .05, .9, .05, .04, 'rojo'); pon('pizarron', c - 4., F + .4)
    en('campera'); caja(c - 2., 1.15, F + .03, .62, .85, .14, 'marron'); [caja(c - 2. + s * .4, 1.15, F + .03, .18, .72, .13, 'marron', incl=0) for s in (-1, 1)]; caja(c - 2., 1.9, F + .05, .36, .14, .16, 'pan'); caja(c - 2., 1.2, F + .1, .05, .7, .04, 'pan'); en('fijo'); pon('campera', c - 2., F + .4)
    caja(c - .8, 1.4, F, .7, .6, .05, 'mesa'); caja(c - .8, 1.45, F + .02, .6, .5, .05, 'celeste'); caja(c - .82, 1.55, F + .04, .4, .12, .05, 'amarillo'); pon('fotoPiloto', c - .8, F + .4); caja(c + 1.7, 1.2, F, 2.2, 1.05, .05, 'madera'); [caja(c + .9 + i * .32, 1.5, F + .04, .07, .5 - (i % 3) * .1, .05, ('fierroc', 'fierro', 'naranja')[i % 3]) for i in range(5)]
    caja(c + 1.7, .84, z0 + .6, 2.4, .08, .8, 'madera'); [caja(c + 1.7 + s * 1.1, .12, z0 + .6, .1, .72, .7, 'mesa') for s in (-1, 1)]; [caja(c + 1.1 + i * .6, .3, z0 + .6, .46, .3, .5, 'pan') for i in range(3)]; choca(c + 1.7, z0 + .6, 2.4, .8, alto=.95); pon('banco', c + .9, z0 + 1.); en('cartuchos'); caja(c + 2.2, .92, z0 + .6, .34, .16, .22, 'rojo'); caja(c + 2.2, .98, z0 + .72, .2, .06, .02, 'amarillo'); en('carta'); caja(c + 1.5, .92, z0 + .65, .6, .012, .4, 'crema', 10); caja(c + 1.5, .93, z0 + .65, .4, .012, .03, 'rojo', 30); en('fijo'); pon('cartuchos', c + 2.4, z0 + 1.); pon('carta', c + 1.6, z0 + 1.)
    x, z = c - 5.3, z0 + 1.1; tubo((x, .12, z), (x, 1.05, z), .34, .34, 'azul', 10, 'celeste'); tubo((x, .5, z), (x, .72, z), .35, .35, 'crema', 10); redondo(x, z, .36, alto=1.1); pon('tambor', x, z)
    for i, bx in enumerate((c - 4.4, c - 3.5)): en(f'bidon{i}'); bz = z0 + 2.2; _bidon(bx, .12, bz); en('fijo'); pon(f'bidon{i}', bx, bz)
    x, z = c + 4.2, z0 + 3.4; caja(x, .75, z, 1., .75, 2.5, 'rojo'); caja(x, .75, z + 1.45, .9, .7, .4, 'fierro'); caja(x, .9, z - 1.4, 1.2, .5, 1., 'rojo'); caja(x, 1.4, z - 1.5, .5, .5, .5, 'negro'); tubo((x + .3, 1.5, z + .6), (x + .3, 2.3, z + .6), .05, .04, 'oxido', 6); [bola((x + s * .32, 1.5, z + 1.6), .13, 'crema', 5, 7) for s in (-1, 1)]; tubo((x, 1.4, z - .8), (x, 1.75, z - 1.), .2, .2, 'negro', 8)
    for s in (-1, 1): tubo((x + s * .62, .87, z - 1.3), (x + s * .95, .87, z - 1.3), .75, .75, 'goma', 14); tubo((x + s * .6, .87, z - 1.3), (x + s * .97, .87, z - 1.3), .3, .3, 'amarillo', 10); tubo((x + s * .5, .5, z + 1.3), (x + s * .75, .5, z + 1.3), .38, .38, 'goma', 12); tubo((x + s * .5, .5, z + 1.3), (x + s * .77, .5, z + 1.3), .15, .15, 'crema', 8)
    choca(x, z, 1.9, 3.8, alto=1.6); pon('tractor', x - .6, z + .4); charco([(c + .4, z0 + 3.4, .4, .12), (c - .4, z0 + 5.2, .6, .12), (c + .2, z0 + 7.4, .5, .12), (c - .2, z0 + 9.6, .7, .12), (c + .3, z0 + 12., .55, .12), (c, z1 + 1.6, .6, .06)]); pon('baba', c - .2, z0 + 9.6); LUGAR['luz_galpon'] = [c, 2.9, zc - 2.]
    for dx, k in ((-7.6, 'rojo'), (-8.3, 'rojo'), (7.8, 'azul'), (8.5, 'azul')): tubo((c + dx, 0, z1 + .6), (c + dx, .95, z1 + .6), .32, .32, k, 9, 'negro'); redondo(c + dx, z1 + .6, .35, alto=1.)
    for dx, a in ((9.3, 0), (9.4, .45)): caja(c + dx, a, z1 + 1., .7, .45, .5, 'madera', 12 * a)
    choca(c + 9.3, z1 + 1., .8, .6, alto=1.)
def _bidon(x, y, z):
    caja(x, y, z, .38, .52, .22, 'bidon'); [caja(x, y + .06 + k * .2, z + .115, .4, .035, .02, 'verde', 0) for k in (0, 1, 2)]; tubo((x + .11, y + .52, z), (x + .11, y + .6, z), .04, .04, 'pan', 6); caja(x - .05, y + .58, z, .2, .035, .04, 'verde'); [caja(x - .05 + s * .09, y + .52, z, .03, .08, .04, 'verde') for s in (-1, 1)]
def cosas():
    """Piezas sueltas, centradas en el origen: el juego las copia y las pone donde hacen falta."""
    en('cosa_nafta'); _bidon(0, -.26, 0)
    en('cosa_volante')
    for k in range(12): b, c = k / 12 * math.tau, (k + 1) / 12 * math.tau; tubo((.36 * math.cos(b), 0, .36 * math.sin(b)), (.36 * math.cos(c), 0, .36 * math.sin(c)), .035, .035, 'rojo', 5)
    for k in range(4): b = k / 4 * math.tau; tubo((0, 0, 0), (.36 * math.cos(b), 0, .36 * math.sin(b)), .025, .025, 'oxido', 4)
    tubo((0, -.5, 0), (0, .06, 0), .04, .05, 'fierro', 6); en('cosa_hoja'); caja(0, 0, 0, .08, 1.05, 1.9, 'oxido'); [caja(0, .1 + k * .4, 0, .12, .07, 1.9, 'fierro') for k in range(3)]; en('fijo')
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
def molino():
    x, z = MOLINO; y = h(x, z); A = 5.6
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
    bx, bz = MOLINO[0] - 4.6, MOLINO[1] + .6; by = h(bx, bz); caja(bx, by, bz, 2.7, .55, .85, 'cemento', giro=8, tapa='cementoo'); caja(bx, by + .5, bz, 2.45, .06, .6, 'azul', giro=8); choca(bx, bz, 2.7, .85, 8, alto=.7); LUGAR['bebedero'] = [bx, by, bz]; tubo((x - .3, y + .5, z), (bx + 1.2, by + .75, bz), .035, .035, 'fierroc', 4)
def vaca(x, z, giro, k='cuero'):
    y = h(x, z); g = math.radians(giro); W = lambda a, b, c: (x + a * math.cos(g) + c * math.sin(g), y + b, z - a * math.sin(g) + c * math.cos(g))
    for i in range(7): t = i / 6; a = -.75 + 1.3 * t; r = .34 + .1 * math.sin(math.pi * t); [tubo(W(a, .1 + r * math.sin(q0) * 1.2, r * math.cos(q0)), W(a, .1 + r * math.sin(q1) * 1.2, r * math.cos(q1)), .035, .035, 'hueso', 4) for q0, q1 in ((0, 1.), (1., 2.1), (2.1, 3.1))]
    bola(W(-.1, .16, -.06), (.72, .28, .72) if abs(math.sin(g)) > .7 else (.85, .28, .36), k, 5, 8); tubo(W(-.8, .42, 0), W(.8, .46, 0), .07, .06, 'hueso', 5); bola(W(-.8, .2, 0), .3, k, 5, 7); tubo(W(.7, .35, 0), W(1.15, .15, .1), .13, .1, k, 6)
    tubo(W(1.1, .16, .1), W(1.62, .08, .2), .16, .08, 'hueso', 6); [tubo(W(1.15, .24, .1 + s * .1), W(1.1, .42, .1 + s * .36), .035, .015, 'hueso', 4) for s in (-1, 1)]
    for a, s in ((-.8, 1), (-.55, 1), (.5, 1), (.7, 1)): tubo(W(a, .15, .2), W(a + azar(-.1, .2), .06, .85), .06, .04, k, 5); tubo(W(a + .05, .06, .85), W(a + azar(-.2, .3), .05, 1.2), .04, .05, k, 5)
    redondo(x, z, .75, alto=.6)

# ---------- la acequia y las compuertas ----------
def compuertas():
    for k, cx in enumerate(COMPUERTAS):
        en('fijo'); i = int(np.argmin(np.abs(ace[:, 0] - cx))); x, z = ace[i]; y = .1
        for s in (-1, 1): caja(x, y - 1., z + s * 1.12, .42, 1.95, .34, 'cemento'); redondo(x, z + s * 1.12, .3)
        caja(x, y + .95, z, .3, .16, 2.6, 'cemento'); caja(x, y - .1, z - 1.9, .9, .14, 1.4, 'cemento', tapa='cementoo'); caja(x, y, z - 1.6, .26, .72, .26, 'cemento'); redondo(x, z - 1.6, .22, alto=.8); LUGAR[f'compuerta{k}'] = [round(float(x), 2), y, round(float(z), 2)]
def agua():
    en('agua'); L = ace; s = 0.; W = 1.02
    for a, b in zip(L[:-1], L[1:]):
        l = float(np.linalg.norm(b - a)); P = [((a[0], -.3, a[1] - W), (0, s)), ((b[0], -.3, b[1] - W), (0, s + l)), ((b[0], -.3, b[1] + W), (1, s + l)), ((a[0], -.3, a[1] + W), (1, s))]; PIEZAS.setdefault('agua', []).append(([np.array(p) for p, _ in P], [u for _, u in P], 'agua')); s += l
    en('fijo')

# ---------- los parrales, los árboles y lo suelto ----------
FILAS = [(z, -72., 190.) for z in np.arange(-13., 14., 2.9)] + [(z, a, b) for z in (16.4, 19.3, 22.2) for a, b in ((157., 190.), (112., 134.), (70., 80.), (4., 20.), (-70., -52.))] + [(z, -190., 190.) for z in np.arange(45., 78., 2.9)]
def parrales():
    for z, a, b in FILAS:
        en('fijo')
        for x in np.arange(a, b + .1, 6.): y = h(x, z); caja(x, y - .2, z, .11, 1.8, .11, 'palo')
        for x in np.arange(a, b - 5.9, 6.): caja(x + 3, (h(x, z) + h(x + 6, z)) / 2 + 1.42, z, 6., .02, .02, 'fierroc')
        for x in np.arange(a + .8, b, 1.6): y = h(x, z); MAPA['parra'].append([round(float(v), 2) for v in (x, y, z)])
        for x in np.arange(a, b - .1, 24.): w = min(24., b - x); choca(x + w / 2, z, w, .5, alto=1.5, tipo='parra')
def arboles():
    al = MAPA['alamos']
    for x in np.arange(-190, 191, 3.8): 
        if not -64 < x < -14: al.append([x + azar(-.4, .4), 41. + azar(-.3, .3), azar(6.4, 8.8)])
    for x in np.arange(-190, 191, 3.6): al.append([x + azar(-.4, .4), -72. + azar(-.3, .3), azar(7.5, 10)])
    for x in np.arange(-70, 190, 3.8): azar(0, 1) > .1 and al.append([x + azar(-.4, .4), -17.6 + azar(-.3, .3), azar(5.5, 7.5)])
    for z in np.arange(-12, 26, 3.6): al.append([-75.5, z, azar(6.5, 8.5)])
    for z in np.arange(-70, 80, 3.6): (abs(z - PISTA_Z) > 15 and abs(z - 34) > 3) and al.append([-188.5 + azar(-.3, .3), z, azar(7.5, 10)])
    for x, z, r in ((133., 15.5, 2.8), (72., 15.2, 2.6), (-20., 14.8, 2.8), (-96., 14., 3.1), (-120., 4., 3.2), (-150., 16., 3.), (-112., 24., 2.7), (-172., -4., 3.), (-134., -10., 2.8), (-168., -56., 3.), (-128., -64., 3.1), (-96., -62., 2.8), (-70., -56., 3.), (-30., -60., 3.2), (20., -58., 3.), (80., -62., 3.1), (140., -57., 3.)): MAPA['algarrobos'].append([x, z, r])
    en('fijo')
    for a in al: x, z, t = a; y = h(x, z); a[:] = [round(float(v), 2) for v in (x, y, z, t)]; tubo((x, y - .2, z), (x, y + t * .7, z), .15, .06, 'palo', 4); redondo(x, z, .24)
    for a in MAPA['algarrobos']:
        x, z, r = a; y = h(x, z); a[:] = [round(float(v), 2) for v in (x, y, z, r)]; tubo((x, y - .3, z), (x + .15, y + r * .55, z - .1), .32, .24, 'marron', 7); redondo(x, z, .42)
        for k in range(5): b = k / 5 * math.tau + azar(0, 1); tubo((x + .15, y + r * .5, z - .1), (x + math.cos(b) * r * .6, y + r * (.95 + azar(0, .2)), z + math.sin(b) * r * .6), .16, .06, 'marron', 5)
    for _ in range(110):
        x, z = azar(-188, 188), azar(-70, 42)
        if min(np.hypot(*(cam - (x, z)).T)) < 3 or abs(z - PISTA_Z) < PISTA_A + 4 or -14 < z < 14 and x > -73 or z > 31 or caja_(x, z, GALPON[0] - 9, -68, GALPON[0] + 9, -44) < 1 or any(abs(x - c) < 6 and 17 < z for c in (TOMERO, VECINO, CERRADA)): continue
        s = azar(.12, .34); bola((x, h(x, z) + s * .2, z), (s * 1.3, s * .8, s), 'cemento' if azar(0, 1) < .6 else 'cementoo', 4, 6)
def rollo(x, z, g):
    y = h(x, z); a = math.radians(g); d = np.array((math.cos(a), 0, -math.sin(a))) * .6; c = np.array((x, y + .68, z)); tubo(c - d, c + d, .7, .7, 'pajao', 12, 'paja'); [tubo(c - d - d * .02 * i, c + d + d * .02 * i, .5 / i, .5 / i, 'pajao' if i % 2 else 'paja', 9) for i in (1, 2)]; redondo(x, z, .75, alto=1.2)
def difunta(x, z):
    y = h(x, z); caja(x, y - .2, z, 1.3, .4, 1.1, 'cemento'); y += .2; caja(x, y, z - .1, 1., .95, .75, 'rojo'); caja(x, y + .15, z + .24, .62, .62, .12, 'negro'); caja(x, y + .15, z + .27, .5, .1, .14, 'callisa'); caja(x, y + .25, z + .27, .13, .3, .1, 'virgen')
    for s in (-1, 1): P = [(x + s * .68, y + .9, z + .4), (x, y + 1.3, z + .4), (x, y + 1.3, z - .55), (x + s * .68, y + .9, z - .55)]; cara(P if s < 0 else P[::-1], 'rojo'); cara(P[::-1] if s < 0 else P, 'marron')
    cara([(x - .6, y + .93, z + .29), (x + .6, y + .93, z + .29), (x, y + 1.3, z + .29)], 'rojo'); caja(x, y + 1.28, z, .07, .5, .07, 'fierro'); caja(x, y + 1.55, z, .3, .06, .06, 'fierro'); choca(x, z, 1.3, 1.1)
    for vx in (-.35, .38): tubo((x + vx, y, z + .45), (x + vx, y + .16, z + .45), .03, .025, 'vela', 5); bola((x + vx, y + .21, z + .45), (.02, .05, .02), 'vidriol', 3, 4)
    for _ in range(26): a, d = azar(.1, math.pi - .1), azar(.8, 1.5); bx, bz = x + math.cos(a) * d, z + .3 + math.sin(a) * d * .7; by = h(bx, bz); k = R.choice(['plastico', 'verdebot', 'celeste', 'blanco']); tubo((bx, by, bz), (bx, by + .2, bz), .05, .05, k, 5); tubo((bx, by + .2, bz), (bx, by + .29, bz), .045, .02, k, 5, 'azul')
def tendal(x, z, L):
    for s in (0, 1): tubo((x + s * L, -.1, z), (x + s * L, 1.95, z), .05, .05, 'palo', 5); redondo(x + s * L, z, .1)
    tubo((x, 1.9, z), (x + L, 1.9, z), .015, .015, 'cemento', 3)
    for t, w, a, k in ((.14, .7, .8, 'rojo'), (.34, .62, .9, 'blanco'), (.55, .7, .75, 'naranja'), (.78, .8, .95, 'amarillo')): caja(x + L * t, 1.9 - a, z, w, a, .04, k, azar(-5, 5))
def horno(x, z): bola((x, .35, z), (.95, .9, .85), 'pan', 6, 11); caja(x, -.1, z, 2.1, .5, 1.8, 'ladrillo'); caja(x + .1, .5, z + .66, .55, .42, .3, 'negro'); caja(x + .1, .4, z + .75, .75, .1, .3, 'ladrillo'); redondo(x, z, 1.05, alto=1.3)
def cartel_uva(x, z): tubo((x, -.1, z), (x, 1.5, z), .06, .06, 'palo', 5); caja(x, 1.3, z + .05, 1.4, .72, .06, 'madera'); cara([(x - .64, 1.36, z + .1), (x + .64, 1.36, z + .1), (x + .64, 1.96, z + .1), (x - .64, 1.96, z + .1)], 'letrero', uv=[(.27, 0), (0, 0), (0, .5), (.27, .5)]); redondo(x, z, .1) # las letras van al revés como las del galpón, porque se ve espejado (ESPEJO, en ajustes.gd)
def cajones(x, z):
    for i, (dx, a, dz) in enumerate(((0, 0, 0), (.85, 0, .1), (.4, .38, 0), (1.7, 0, -.1))): caja(x + dx, a, z + dz, .78, .36, .5, 'madera', azar(-8, 8)); [bola((x + dx + azar(-.28, .28), a + .37, z + dz + azar(-.15, .15)), .08, 'uva', 3, 5) for _ in range(7)]
    choca(x + .85, z, 2.6, .7, alto=.8)
def acoplado(x, z):
    caja(x, .75, z, 3.6, .12, 1.7, 'madera'); [caja(x, .87, z + s * .82, 3.6, .5, .07, 'cama') for s in (-1, 1)]; [caja(x + s * 1.77, .87, z, .07, .5, 1.7, 'cama') for s in (-1, 1)]; [bola((x + azar(-1.5, 1.5), 1.05, z + azar(-.6, .6)), (.3, .22, .3), 'uva', 4, 6) for _ in range(22)]
    for s in (-1, 1): tubo((x - .3, .45, z + s * .72), (x - .3, .45, z + s * .95), .45, .45, 'goma', 11); tubo((x - .3, .45, z + s * .72), (x - .3, .45, z + s * .97), .18, .18, 'crema', 7)
    choca(x, z, 3.7, 1.9, alto=1.4); X = x - 3.8; caja(X, .7, z, 2.2, .6, .8, 'rojo'); caja(X + .9, 1.2, z, .5, .5, .5, 'negro'); tubo((X - .6, 1.2, z + .2), (X - .6, 1.9, z + .2), .05, .04, 'fierro', 5) # y el tractorcito que lo tira
    for s in (-1, 1): tubo((X + .8, .7, z + s * .45), (X + .8, .7, z + s * .75), .7, .7, 'goma', 13); tubo((X + .8, .7, z + s * .45), (X + .8, .7, z + s * .77), .28, .28, 'amarillo', 8); tubo((X - .8, .38, z + s * .42), (X - .8, .38, z + s * .62), .38, .38, 'goma', 11)
    choca(X, z, 2.6, 1.6, alto=1.5)
def tablas(x, z): # las chapas apoyadas donde alguien quiso cubrirse
    for d in (-.9, .1): cara([(x + d, .0, z + 1.), (x + d + .85, .0, z + 1.), (x + d + .85, 1.7, z), (x + d, 1.7, z)], 'madera'); cara([(x + d + .85, .0, z + .97), (x + d, .0, z + .97), (x + d, 1.7, z - .03), (x + d + .85, 1.7, z - .03)], 'madera')
    choca(x, z + .5, 1.9, 1.1, alto=1.4)
def raiz(x, z):
    """Lo que salió de abajo de la tierra, al lado de la casa cerrada: el Ente anda cerca."""
    y = h(x, z)
    for k in range(9):
        a = k / 9 * math.tau + .2; L = azar(1.5, 2.8); P = [np.array((x + math.cos(a) * L * t, y + .1 + math.sin(t * 2.7) * (1.15 - .1 * (k % 3)), z + math.sin(a) * L * t * .8)) for t in np.linspace(0, 1, 7)]
        for i in range(6): tubo(P[i], P[i + 1], .2 * (1 - i / 7), .2 * (1 - (i + 1) / 7), 'raiz', 5)
        if k % 3 == 0: bola(P[6], .1, 'babal', 3, 5)
    bola((x, y + .15, z), (.7, .45, .6), 'raiz', 5, 8); redondo(x, z, 1.1, alto=.9)
def suelto():
    en('fijo'); difunta(TOMERO + 10.6, 23.); tendal(TOMERO + 7.3, 21.5, 4.4); horno(TOMERO - 9., 21.6); cajones(TOMERO - 12.6, 25.4); cartel_uva(112., 26.4); acoplado(96., 24.); tablas(109., 24.4); vaca(116., 20., 30)
    x, z = FUEGO # el fuego que quedó prendido en el callejón
    for k in range(7): a = k / 7 * math.tau; bola((x + math.cos(a) * .55, .06, z + math.sin(a) * .5), (.16, .12, .15), 'cemento', 3, 5)
    for a in (0, 60, 120): caja(x, .08, z, .9, .12, .12, 'carbon', a)
    redondo(x, z, .5, alto=.3); caja(x + 1.7, 0, z + .3, 1.5, .35, .35, 'palo', 15); LUGAR['fuego'] = [x, .2, z]
    difunta(VECINO + 9.6, 23.4); tendal(VECINO - 11.6, 21.4, 4.6); cajones(VECINO + 13., 25.2); cartel_uva(VECINO - 14., 26.2); molino(); en('fijo'); vaca(22., 25.2, 200, 'cueror'); cartel_uva(2., 26.3); raiz(-20.5, 22.4)
    farol(116., 26.8); farol(33., 26.8); farol(-27.5, 26.6); farol(-88., -16.); farol(AVION[0] + 8.5, AVION[1] + 5.); cx, cz = CAJA; caja(cx, 0, cz, .8, .42, .55, 'madera'); choca(cx, cz, .8, .55, alto=.6); en('caja'); caja(cx, .42, cz, .42, .2, .3, 'rojo'); caja(cx, .5, cz + .16, .26, .07, .02, 'amarillo'); en('fijo'); pon('caja', cx, cz, 0)
    for x, z, g in ((-92., 2., 20), (-99., 9., 70), (-108., -3., 0), (-118., 18., 40), (-131., 8., 100), (-146., 0., 15), (-160., 12., 60), (-122., -62., 30), (-134., -55.5, 80), (-138., -60., 10), (-70., -48., 0), (-60., -52., 50)): rollo(x, z, g)
    for x in np.arange(-180, 190, 12.): # las balizas, a los costados: la pista va sin nada parado encima
        for s in (-1, 1): z = PISTA_Z + s * (PISTA_A + 1.1); tubo((x, 0, z), (x, .34, z), .16, .1, 'rojo', 7, 'blanco'); tubo((x, .12, z), (x, .22, z), .155, .13, 'blanco', 7)
    x, z = AVION; [tubo((x + dx, 0, z + 5.6), (x + dx, .95, z + 5.6), .32, .32, 'rojo', 9, 'negro') or redondo(x + dx, z + 5.6, .35, alto=1.) for dx in (6.2, 6.9)]; tubo((-112., -.1, -44.5), (-112., 5., -44.5), .06, .04, 'blanco', 6); redondo(-112., -44.5, .1); LUGAR['manga'] = [-112., 4.8, -44.5]
def cercos():
    en('fijo'); T = [(190, 157), (138.5, 113.5), (110.5, 107.5), (102, 73), (52, 3), (-15, -34), (-52, -74)] # entre las casas, la vara de siempre
    for a, b in T: cerco([(a, 26.4), (b, 26.4)], cada=3., roto=[(120., 26.4), (45., 26.4)])
    cerco([(-74, 26.4), (-79.5, 20), (-80.5, 8), (-80, -14.5)], cada=3.); cerco([(-80, -14.8), (190, -14.8)], 'alambre', 6.); cerco([(-88.5, -15), (-186, -15)], 'alambre', 6., roto=[(-140., -15.)]); cerco([(-186, -69.5), (190, -69.5)], 'alambre', 8.); cerco([(-186, -69.5), (-186, -45)], 'alambre', 6.); cerco([(-186, -16), (-186, 31)], 'alambre', 6.)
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
    me = bpy.data.meshes.new('suelo'); n = NX + 1; me.from_pydata([(XX.flat[i], -ZZ.flat[i], H.flat[i]) for i in range(XX.size)], [], [(j * n + i, (j + 1) * n + i, (j + 1) * n + i + 1, j * n + i + 1) for j in range(NZ) for i in range(NX)]); me.polygons.foreach_set('use_smooth', [True] * len(me.polygons)); u = me.uv_layers.new(name='uv'); li = np.array([l.vertex_index for l in me.loops]); u.data.foreach_set('uv', np.stack([(li % n) / NX, 1 - (li // n) / NZ], 1).astype('f4').ravel())
    g = bpy.data.objects.new('suelo', me); s = bpy.context.scene; s.collection.objects.link(g); m = bpy.data.materials.new('suelo'); m.use_nodes = True; im = bpy.data.images.new('ao', MX, MZ, float_buffer=True); t = m.node_tree.nodes.new('ShaderNodeTexImage'); t.image = im; m.node_tree.nodes.active = t; me.materials.append(m)
    V, F = [], []
    def copa(c, r):
        q = len(V); V.extend([(c[0] + r[0] * a, -c[2] + r[2] * b, c[1] + r[1] * d) for a, b, d in ((1, 0, 0), (0, 1, 0), (-1, 0, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1))]); F.extend([(q + i, q + (i + 1) % 4, q + 4) for i in range(4)] + [(q + (i + 1) % 4, q + i, q + 5) for i in range(4)])
    for x, y, z, t in MAPA['alamos']: copa((x, y + t * .55, z), (.8, t * .45, .8))
    for x, y, z, r in MAPA['algarrobos']: copa((x, y + r * 1.15, z), (r, r * .55, r))
    for x, y, z in MAPA['parra']: copa((x, y + 1.15, z), (.75, .5, .4))
    c = bpy.data.meshes.new('copas'); c.from_pydata(V, [], F); co = bpy.data.objects.new('copas', c); s.collection.objects.link(co)
    s.render.engine = 'CYCLES'; s.cycles.samples = MUESTRAS; s.world = s.world or bpy.data.worlds.new('w'); s.world.light_settings.distance = 3.; bpy.ops.object.select_all(action='DESELECT'); g.select_set(True); bpy.context.view_layer.objects.active = g; bpy.ops.object.bake(type='AO', margin=2); a = np.empty(MX * MZ * 4, 'f4'); im.pixels.foreach_get(a); a = a.reshape(MZ, MX, 4)[::-1, :, 0]; bpy.data.objects.remove(co); bpy.data.objects.remove(g); return gaussian_filter(np.clip(a, 0, 1), .7)
def suelo(ao):
    X, Z = np.meshgrid((np.arange(MX) + .5) / MX * LX - LX / 2, (np.arange(MZ) + .5) / MZ * LZ - LZ / 2); n = nube(MZ, MX, 1.6, 16, 0); n2 = nube(MZ, MX, 7., 70, 0); dc, da, ds = (distancia(X, Z, L) for L in (cam, ace, sen)); dp = np.abs(Z - PISTA_Z)
    t = np.maximum(1 - sua(dc + n * .25, 2.1, 3.4), 1 - sua(ds + n * .3, 1.2, 2.8)); t = np.maximum(t, (1 - sua(dp + n * .5, PISTA_A - 1.6, PISTA_A)) * .95)
    for c in (TOMERO, VECINO, CERRADA): t = np.maximum(t, (1 - sua(caja_(X, Z, c - 6, 25, c + 8, 30) + n * .8, 0, 2.5)) * .92); t = np.maximum(t, (1 - sua(caja_(X, Z, c - 11, 20, c + 12, 25) + n, 0, 3)) * .62)
    for q, r in (((AVION[0] - 8, AVION[1] - 6, AVION[0] + 8, -39.), 3.), ((GALPON[0] - 8, -52., GALPON[0] + 9, -47.), 3.), ((FUEGO[0] - 2, FUEGO[1] - 1, FUEGO[0] + 2, 29.), 2.), ((ENTE[0] - 5, 24., ENTE[0] + 7, 31.), 3.)): t = np.maximum(t, (1 - sua(caja_(X, Z, *q) + n * .8, 0, r)) * .9)
    v = np.zeros_like(X, bool); s = np.full_like(X, 9.)
    for z, a, b in FILAS: m = (X > a - 1) & (X < b + 1) & (np.abs(Z - z) < 1.5); v |= m; s = np.where(m, np.minimum(s, np.abs(Z - z)), s)
    t = np.where(v, np.maximum(t, sua(s + n * .12, .5, 1.) * .8), t); t = np.maximum(t, sua(n2 + n * .3, 1.5, 2.2) * .7 * (Z < 30))
    huella = np.maximum(np.exp(-((dc - .85) / .28) ** 2), .8 * np.exp(-((dp - 1.5) / .4) ** 2) * (X < 60)); alto = sua(n2 * .5 + nube(MZ, MX, 3., 31, 0) * .5, -.5, .9) * .7
    pasto = np.maximum.reduce([1 - sua(caja_(X, Z, *q), 0, 5) for q in ((-184, -12, -92, 26), (-68, -66, 188, -46), (-120, -67, -86, -58), (-186, 37, 190, 43), (-184, -67, -160, -44))]) * .92; alto = np.maximum(alto, pasto * (.75 + .25 * sua(n, -1, 1)))
    alto *= 1 - sua(t, .15, .6); alto = np.where(v, alto * .25, alto); alto = np.maximum(alto, .75 * np.exp(-((da - 2.1) / .5) ** 2) * (1 - t)); alto *= sua(da, 1., 1.5) * sua(dp, PISTA_A, PISTA_A + 3)
    hum = np.maximum(1 - sua(da, .7, 1.9), .42 * huella * t); hum = np.maximum(hum, .7 * (1 - sua(np.hypot(X - ENTE[0], Z - ENTE[1]) + n * .6, 2, 5))); [np.maximum(hum, .9 * (1 - sua(np.hypot(X - MOLINO[0] + 4.6, Z - MOLINO[1] - .6), 1., 2.4)), out=hum)]
    Image.fromarray((np.clip(np.stack([t, alto, hum, ao], -1), 0, 1) * 255 + .5).astype('u1'), 'RGBA').save(f'{RAIZ}/arte/suelo.png', optimize=True)
def letrero():
    """arte/letrero.png: el cartel del galpón y el de la uva, gastados."""
    from PIL import ImageDraw, ImageFont
    im = Image.new('RGB', (156, 34), (206, 186, 140)); d = ImageDraw.Draw(im); d.text((78, 9), 'AEROFUMIGACIONES', (150, 54, 34), ImageFont.load_default(15), anchor='mm'); d.text((20, 26), 'UVA', (70, 52, 44), ImageFont.load_default(15), anchor='mm'); a = np.array(im).astype(float) * (.86 + .24 * np.random.default_rng(2).random((34, 156, 1))); Image.fromarray(a.clip(0, 255).astype('u1')).save(f'{RAIZ}/arte/letrero.png')

LUGAR = {'avion': [AVION[0], 0, AVION[1]], 'galpon': [GALPON[0], .12, GALPON[1]], 'ente': [ENTE[0], 0, ENTE[1]]}; MAPA = {'parra': [], 'alamos': [], 'algarrobos': [], 'faroles': [], 'pisos': [], 'adentro': [], 'lugares': LUGAR, 'choca': CHOCA}
if __name__ == '__main__':
    os.makedirs(f'{RAIZ}/datos', exist_ok=True); letrero(); bpy.ops.wm.read_factory_settings(use_empty=True)
    espejo(TOMERO, lambda: vivienda('tomero', TOMERO, 'puerta', [(TOMERO - 2.2, 1.1, 1.15, 2.4, 'noche')])); espejo(VECINO, lambda: vivienda('vecino', VECINO, 'puerta', [(VECINO - 2.6, 1.2, 1., 2.2, 'rota')])); espejo(CERRADA, lambda: vivienda('cerrada', CERRADA, 'cerrada'))
    espejo(TOMERO, adentro_tomero); espejo(VECINO, adentro_vecino); galpon(); cosas(); compuertas(); suelto(); cercos(); parrales(); arboles(); agua()
    trozos = {}
    for n, l in PIEZAS.items():
        for q in l: c = np.mean(q[0], 0); trozos.setdefault(f'fijo_{int((c[0] + LX / 2) // 32)}_{int((c[2] + LZ / 2) // 32)}' if n == 'fijo' else n, []).append(q)
    obs = [objeto(n, l) for n, l in trozos.items()]
    for o in obs: o.hide_render = o.name in ('agua', 'rueda_molino', 'cola_molino') or o.name.startswith('cosa_')
    MAPA['agua'] = [[round(float(v), 2) for v in p] for p in ace]; exporta('campo', obs); suelo(rincones(obs)); H.astype('<f4').tofile(f'{RAIZ}/datos/alturas.bin'); json.dump(MAPA, open(f'{RAIZ}/datos/mapa.json', 'w'), separators=(',', ':')); print({k: len(v) for k, v in MAPA.items()})
