"""El camino a la nave: el terreno nevado con la ruta, el alud y la subida a pie, y las cosas que hay (álamos pelados, pinos, postes de luz, rocas, el refugio).
Deja datos/alturas.bin y datos/mapa.json, datos/suelo.bin y modelos/*.glb.   python herramientas/cordillera.py [terreno] [cosas] [vista]
Medidas en metros y ejes de Godot: x de 0 a 160, y arriba, z de 900 (abajo, donde empieza) a 0 (el filo). La montaña queda a la izquierda (x chico) y la quebrada a la derecha."""
import json, math, os, sys, zlib
import numpy as np
from scipy.ndimage import gaussian_filter, map_coordinates
from PIL import Image
AQUI = os.path.dirname(os.path.abspath(__file__)); RAIZ = os.path.join(AQUI, '..')
QUE = sys.argv[1:] or ['terreno', 'cosas', 'vista']
ANCHO, LARGO, C = 160., 900., .5 # metros y tamaño del cuadro
NX, NZ = int(ANCHO / C) + 1, int(LARGO / C) + 1
R = np.random.default_rng(1997); azar = lambda a, b: float(R.uniform(a, b))
sua = lambda x, a, b: (lambda t: t * t * (3 - 2 * t))(np.clip((np.asarray(x, float) - a) / (b - a), 0, 1))

# por dónde va la ruta y, desde el alud (z 285), el sendero: x, z y medio ancho de lo que se puede andar
VA = [(78, 910, 5), (78, 880, 5), (74, 820, 5), (82, 765, 5), (96, 715, 5), (92, 660, 5), (74, 610, 5), (66, 560, 5), (78, 510, 5), (97, 465, 5), (94, 415, 5), (78, 370, 5), (72, 330, 5), (76, 300, 7), (79, 280, 9), (76, 255, 12), (68, 225, 15), (72, 195, 17), (84, 165, 17), (80, 130, 16), (70, 95, 14), (74, 62, 14), (80, 34, 15), (80, 12, 13), (80, -10, 13)]
ALUD = 283.; PERFIL = [(0, 78), (30, 77), (60, 68), (110, 58), (165, 49), (225, 39.5), (285, 31), (330, 28), (520, 18), (720, 8), (910, 0)] # z: altura
def curva(P, paso=1.):
    P = np.array(P, float); Q = np.vstack([2 * P[0] - P[1], P, 2 * P[-1] - P[-2]]); s = []
    for i in range(1, len(Q) - 2):
        a, b, c, d = Q[i - 1:i + 3]; s += [.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3) for t in np.arange(0, 1, paso / np.hypot(*(c - b)[:2]))]
    return np.array(s + [P[-1]])
EJE = curva(VA); _z = EJE[::-1, 1]
def eje(z): return np.interp(z, _z, EJE[::-1, 0])
def medio(z): return np.interp(z, _z, EJE[::-1, 2])
def tuerce(z): return (eje(np.asarray(z) + 1.) - eje(np.asarray(z) - 1.)) / 2. # dx/dz
def lado(x, z): return (x - eje(z)) / np.sqrt(1 + tuerce(z) ** 2) # cuánto se corre del medio
def perfil(z): return np.interp(z, np.linspace(0, 910, 911), gaussian_filter(np.interp(np.linspace(0, 910, 911), *zip(*PERFIL)), 12, mode='nearest'))
def nube(s, sem, sz=None): a = gaussian_filter(np.random.default_rng(sem).standard_normal((NZ, NX)), ((sz or s) / C, s / C), mode='wrap'); return a / a.std()

def terreno():
    x, z = np.meshgrid(np.arange(NX) * C, np.arange(NZ) * C); d = lado(x, z); b = perfil(z); a_pie = 1 - sua(z, 272, 300); m = medio(z)
    grande, media, chica = nube(14, 1), nube(4.5, 2), nube(1.5, 3); duna = nube(1.1, 4, 5.) # las dunas, estiradas por el viento
    # la ruta: una terraza cortada en la ladera, con el cordón de nieve que dejó la máquina
    izq, der = np.maximum(0, -d - 4.6), np.maximum(0, d - 5.2)
    ruta = 1 - sua(np.abs(d), 3.3, 5.2); cordon = .62 * np.exp(-((np.abs(d) - 4.7) / .75) ** 2) * (1 + .35 * chica)
    h1 = izq * .16 + 11 * sua(izq, 4, 34) + 12 * sua(izq, 26, 74) - 1.0 * sua(der, 2, 12) - 13 * sua(der, 12, 52) - der * .03 + cordon + (1 - ruta) * (.5 * media * sua(np.abs(d), 5, 16) + .09 * chica + .07 * duna) + 2.2 * grande * sua(np.abs(d), 12, 32) + ruta * (.03 * chica + .035 * media)

    # a pie: una quebrada que sube entre paredes
    fuera = np.maximum(0, np.abs(d) - m); h2 = .62 * media + .16 * chica + .22 * duna + .7 * grande * sua(np.abs(d), 4, 16) + fuera * .55 + 9 * sua(fuera, 1, 16) + 9 * sua(fuera, 14, 50) + 2.5 * grande * sua(fuera, 3, 20) + .05 * np.minimum(np.abs(d), m) ** 1.35 * .6
    h = b + h1 * (1 - a_pie) + h2 * a_pie
    lengua = np.exp(-((z - ALUD + 1 - .10 * (x - 70)) / 11.) ** 2) * (1 - sua(d, 9, 30)); h += lengua * (3.3 + 1.0 * media + .55 * chica + .35 * nube(.8, 9)) # el alud, que bajó de la izquierda
    filo = sua(30 - z, 0, 14); h += filo * 1.2 - 30 * sua(16 - z, 0, 26) # el filo y lo que cae del otro lado
    gx, gz = np.gradient(h, C)[::-1]; pend = np.hypot(gx, gz); peña = sua(pend + .10 * chica + .07 * media, .78, 1.05) * sua(np.abs(d), 6, 9)
    h = gaussian_filter(h, 1.1); h += peña * (.35 * np.abs(nube(.7, 12)) + .25 * nube(2, 13)); return x, z, h, d, ruta * (1 - a_pie) * (1 - np.clip(lengua * 2, 0, 1)), peña
def escribe(H, d, ruta, peña):
    os.makedirs(f'{RAIZ}/datos', exist_ok=True); open(f'{RAIZ}/datos/alturas.bin', 'wb').write(zlib.compress((np.round(H * 256) / 256).astype('<f4').tobytes(), 9)); sombra = np.clip((gaussian_filter(H, 5) - H) * .9, -1, 1) # los huecos, más azules
    q = np.stack([ruta, np.clip(d / 12 * .5 + .5, 0, 1), peña, sombra * .5 + .5], -1); open(f'{RAIZ}/datos/suelo.bin', 'wb').write(zlib.compress((q * 255).clip(0, 255).astype('u1').tobytes(), 9))
_H = [None]
def alto(x, z): return float(map_coordinates(_H[0], [[z / C], [x / C]], order=1, mode='nearest')[0])

# ---------- dónde va cada cosa ----------
def reparte():
    P = []; choca = []; en = lambda z, d: (float(eje(z) + d * math.sqrt(1 + float(tuerce(z)) ** 2)), float(z)) # a tantos metros del medio
    def pone(que, x, z, giro=0., e=1., r=0., alza=0., hunde=0.): P.append([que, round(x, 2), round(alto(x, z) + alza - hunde, 2), round(z, 2), round(giro, 3), round(e, 3)]); r and choca.append([round(x, 2), round(z, 2), round(r, 2), 0, 0, 3, que])
    for z in np.arange(884, 600, -7.5): # la alameda, a la derecha de la ruta, y una cortina a la izquierda
        if R.random() < .9: x, y = en(z + azar(-.6, .6), 9.6 + azar(-.4, .4)); pone(f'alamo{R.integers(3)}', x, y, azar(0, 6.3), azar(.85, 1.2), .3, hunde=.15)
        if z > 740 and R.random() < .8: x, y = en(z + 3, -13 + azar(-.5, .5)); pone(f'alamo{R.integers(3)}', x, y, azar(0, 6.3), azar(.8, 1.15), .3, hunde=.15)
    def bosque(z0, z1, a, b, n, que, e0, e1, r):
        puestos = []
        for _ in range(n * 6):
            z = azar(z0, z1); d = azar(a, b); x, y = en(z, d)
            if not 1 < x < ANCHO - 1 or not 2 < y < LARGO - 1 or any(math.hypot(x - u, y - v) < 2.3 for u, v in puestos): continue
            puestos.append((x, y)); e = azar(e0, e1); pone(f'{que}{R.integers(3)}', x, y, azar(0, 6.3), e, r * e, hunde=.1)
            if len(puestos) >= n: break
    bosque(420, 895, -46, -16, 150, 'pino', .7, 1.35, .35); bosque(400, 800, 13, 42, 80, 'pino', .6, 1.2, .35); bosque(330, 420, -40, -15, 14, 'pino', .5, .9, .35); bosque(255, 330, -30, -13, 9, 'pino', .5, .8, .35)
    bosque(300, 890, -60, -9, 70, 'roca', .5, 1.6, 1.); bosque(300, 890, 9, 45, 46, 'roca', .5, 1.5, 1.); bosque(20, 262, -34, -13, 60, 'roca', .8, 2.5, 1.); bosque(20, 262, 13, 34, 60, 'roca', .8, 2.5, 1.)
    for z, d, e, k in ((248, -4.5, 1.3, 0), (240, 6, 1.5, 1), (214, -8, 1.4, 2), (186, 3, 1.7, 0), (178, -7, 1.6, 1), (170, 9, 1.8, 2), (163, -1.5, 1.7, 1), (153, 6.5, 1.6, 0), (146, -7.5, 1.9, 2), (138, 1.5, 1.7, 1), (127, -5, 1.6, 0), (119, 6, 1.5, 2), (96, -7, 1.4, 1), (84, 7, 1.5, 0), (66, -8, 1.6, 2), (52, 8, 1.3, 1)): x, y = en(z, d); pone(f'roca{k}', x, y, azar(0, 6.3), e, .95 * e, hunde=.25 * e) # donde esconderse
    for _ in range(46): z = ALUD + azar(-13, 13); d = azar(-26, 9); x, y = en(z, d); e = azar(.18, .7); pone(f'bloque{R.integers(2)}', x, y, azar(0, 6.3), e, .8 * e if e > .45 else 0., hunde=.15 * e) # los bloques del alud
    for z, d in ((290, -6), (276, 3), (281, -11)): x, y = en(z, d); pone('caido', x, y, azar(0, 6.3), azar(.8, 1.1), 0., alza=.5)
    postes = [(en(z, -8.2)) for z in np.arange(890, 300, -36.)]
    for i, (x, z) in enumerate(postes): pone('poste', x, z, -math.atan(float(tuerce(z))), 1., .2)
    for z in np.arange(590, 60, -11.): # las estacas que marcan el camino bajo la nieve
        for s in (1, -1):
            if z > 300 or (s > 0 and int(z) % 2): x, y = en(z, s * (4.9 if z > 300 else 3.6)); pone('estaca', x, y, azar(0, 6), azar(.8, 1.1), 0.)
    x, z = en(206, -8.); pone('refugio', x, z, .62, 1., 0., hunde=.25); R0 = (x, z); choca += [[round(x, 2), round(z, 2), 2.9, 2.2, .62, 4, 'refugio']]
    x, z = en(618, -7.6); pone('ermita', x, z, .9, 1., .7); x, z = en(858, 6.8); pone('cartel', x, z, 0., 1., .2); x, z = en(452, -6.6); pone('cartel', x, z, 0., 1., .2)
    autos = [('clasico', 742, 2.4, 1.9), ('doce', 676, -2.3, 1.2), ('furgon', 548, 2.2, 1.75), ('fitito', 540, -1.0, .7), ('corola', 436, -2.2, 1.45)]; A = []
    for n, z, d, g in autos: x, y = en(z, d); A.append([n, round(x, 2), round(alto(x, y), 2), round(y, 2), g]); choca.append([round(x, 2), round(y, 2), 2.1, .85, g, 1.5, 'auto'])
    rieles = [(z0, z1) for z0, z1 in ((800, 700), (640, 540), (500, 390), (352, 312))]
    return P, choca, A, [[round(x, 2), round(alto(x, z), 2), round(z, 2)] for x, z in postes], rieles, R0

# ---------- las cosas ----------
class M:
    def __init__(s): s.V, s.F, s.K = [], [], []
    def suma(s, V, F, c): q = len(s.V); s.V += [tuple(map(float, v)) for v in V]; s.F += [[q + i for i in f] for f in F]; s.K += [c] * len(F)
    def tubo(s, a, b, ra, rb, c, n=6, tapa=True):
        a, b = np.array(a, float), np.array(b, float); e = b - a; e /= max(1e-6, np.linalg.norm(e)); u = np.cross(e, (0, 0, 1.) if abs(e[2]) < .9 else (1., 0, 0)); u /= np.linalg.norm(u); v = np.cross(e, u)
        V = [o + (math.cos(k * math.tau / n) * u + math.sin(k * math.tau / n) * v) * r for o, r in ((a, ra), (b, rb)) for k in range(n)]; s.suma(V, [(k, (k + 1) % n, n + (k + 1) % n, n + k) for k in range(n)] + ([tuple(range(n, 2 * n))] if tapa else []), c)
    def caja(s, x, y, z, w, a, f, c, g=0.): # el centro del piso, en ejes de Godot
        V = []
        for sx, sy, sz in ((-1, 0, -1), (1, 0, -1), (1, 0, 1), (-1, 0, 1), (-1, 1, -1), (1, 1, -1), (1, 1, 1), (-1, 1, 1)): px, pz = sx * w / 2, sz * f / 2; V.append((x + px * math.cos(g) + pz * math.sin(g), y + sy * a, z - px * math.sin(g) + pz * math.cos(g)))
        s.suma(V, [(7, 6, 5, 4), (3, 2, 6, 7), (1, 0, 4, 5), (2, 1, 5, 6), (0, 3, 7, 4), (0, 1, 2, 3)], c)
    def piedra(s, c, r, k, sem, corta=.0, n=2): # una esfera de triángulos, machucada
        import bpy, bmesh
        b = bmesh.new(); bmesh.ops.create_icosphere(b, subdivisions=n, radius=1.); g = np.random.default_rng(sem); D = g.standard_normal((9, 3)); D /= np.linalg.norm(D, axis=1)[:, None]; L = g.uniform(.62, .95, 9); V = []
        for v in b.verts:
            p = np.array(v.co)
            for d, l in zip(D, L): p -= d * max(0, p @ d - l) # caras planas, como partida
            p += g.normal(0, .025, 3); V.append((c[0] + p[0] * r[0], c[1] + max(p[1], -.4) * r[1], c[2] + p[2] * r[2]))
        s.suma(V, [[v.index for v in f.verts] for f in b.faces], k); b.free()
def h2(s): return tuple((int(s[i:i + 2], 16) / 255) ** 2.2 for i in (0, 2, 4)) + (1.,)
LUZ = (1., .55, .2, .5) # alfa .5: tiene luz propia
def alamo(k):
    m = M(); g = np.random.default_rng(40 + k); T = h2('8c7a66'); O = h2('6e5c4c'); H = 9.5 + k
    m.tubo((0, -.3, 0), (0, H * .45, 0), .17, .12, T, 7, False); m.tubo((0, H * .45, 0), (.1, H, 0), .12, .03, T, 5)
    for i in range(44):
        y = H * (.14 + .80 * i / 44); a = i * 2.4 + g.uniform(-.4, .4); l = (1.5 + 1.9 * math.sin(math.pi * min(1, i / 40 + .12))) * g.uniform(.7, 1.1); q = np.array((math.cos(a), 0, math.sin(a))); p0 = np.array((0, y, 0)); p1 = p0 + q * l * .30 + (0, l * .55, 0); p2 = p1 + q * l * .12 + (0, l * .75, 0); m.tubo(p0, p1, .045, .03, O, 4, False); m.tubo(p1, p2, .03, .01, O, 3, False)
        for s in (-1, 1): t = np.array((-q[2], 0, q[0])) * s; m.tubo(p1, p1 + q * .12 + t * l * .16 + (0, l * .5, 0), .02, .008, O, 3, False)
    return m
def pino(k):
    m = M(); g = np.random.default_rng(60 + k); H = 6.2 + k * .9; m.tubo((0, -.3, 0), (0, H * .8, 0), .17, .05, h2('4a3a2e'), 6, False); n = 9
    for i in range(n):
        t = i / (n - 1); y = H * (.13 + .80 * t); r = (1 - t) ** .85 * (1.75 + .1 * k) + .18; q = 13; V = [(0, y + r * .62 + .25, 0)]; col = h2(['22362c', '28402f', '1e3028'][i % 3])
        for j in range(q): a = (j + g.uniform(-.25, .25)) * math.tau / q; e = r * (1. if j % 2 else .68) * g.uniform(.88, 1.1); V.append((math.cos(a) * e, y - (.16 if j % 2 else -.02) * r * 1.4, math.sin(a) * e))
        V.append((0, y + .1, 0)); m.suma(V, [(0, 1 + (j + 1) % q, 1 + j) for j in range(q)] + [(q + 1, 1 + j, 1 + (j + 1) % q) for j in range(q)], col)
    return m
def roca(k): m = M(); c = h2(['8a786c', '7a706c', '94806c'][k]); m.piedra((0, .35, 0), (1.05, .95 + .2 * k, .85), c, 70 + k); m.piedra((.75, .1, .45), (.5, .45, .45), c, 80 + k); return m
def bloque(k): m = M(); m.piedra((0, .4, 0), (1.1, .9, .95), h2('c4d2e0' if k else 'd6dfe8'), 90 + k, n=1); return m
def caido(): # un pino que trajo el alud
    m = pino(0); V = np.array(m.V); m.V = [(y - 2.5, -x * .8 + .1, z) for x, y, z in V]; m.F = [f[::1] for f in m.F]; return m
def poste():
    m = M(); w = h2('6a5444'); m.tubo((0, -.4, 0), (0, 7.6, 0), .13, .09, w, 7); m.caja(0, 7.0, 0, 1.9, .11, .1, w); m.tubo((-.55, 6.6, 0), (-.02, 6.2, 0), .03, .03, w, 4)
    for x in (-.85, 0, .85): m.tubo((x, 7.1, 0), (x, 7.28, 0), .05, .035, h2('b8c4c0'), 6)
    return m
def estaca():
    m = M()
    for i in range(6): m.tubo((0, i * .3 - .2, 0), (0, i * .3 + .1, 0), .035, .035, h2('d8621c' if i % 2 else '20201e'), 5, i == 5)
    return m
def refugio():
    m = M(); g = np.random.default_rng(5); W, F, A = 5.4, 4., 2.3; P = ['94857a', '867a70', 'a08c78', '7a7068']
    for (x0, z0, x1, z1) in ((-W / 2, F / 2, W / 2, F / 2), (-W / 2, -F / 2, W / 2, -F / 2), (W / 2, -F / 2, W / 2, F / 2), (-W / 2, -F / 2, -W / 2, F / 2)): # pirca: piedras a mano, fila por fila
        L = math.hypot(x1 - x0, z1 - z0); frente = z0 > 0 and z1 > 0; y = -.4
        while y < A:
            a = g.uniform(.24, .34); u = 0.
            while u < L - .05:
                w = min(L - u, g.uniform(.35, .7)); s = u + w / 2; px, pz = x0 + (x1 - x0) * s / L, z0 + (z1 - z0) * s / L; hueco = frente and (abs(px - .9) < .5 and y < 1.85 or abs(px + 1.3) < .42 and .8 < y < 1.5)
                if not hueco: m.caja(px + (0 if abs(x1 - x0) > .1 else g.uniform(-.04, .04)), y, pz + (g.uniform(-.04, .04) if abs(x1 - x0) > .1 else 0), (w - .03) if abs(x1 - x0) > .1 else .42, a - .02, .42 if abs(x1 - x0) > .1 else (w - .03), h2(P[g.integers(4)]))
                u += w
            y += a
    m.caja(0, -.4, 0, W - .3, .2, F - .3, h2('2a2420')); m.caja(-1.3, .8, F / 2 - .05, .84, .72, .06, LUZ); m.caja(-1.3, .8, F / 2 + .02, .06, .72, .06, h2('4a3424')); m.caja(.9, -.3, F / 2 - .12, .96, 2.1, .08, h2('4e3a2a')); m.caja(.9, 1.86, F / 2 + .05, 1.3, .16, .3, h2('5a4430')); m.caja(-1.3, 1.5, F / 2 + .05, 1.1, .14, .3, h2('5a4430'))
    ch = h2('7c4a38')
    for s in (1, -1): # el techo de chapa, a dos aguas
        n = 22
        for i in range(n): x0, x1 = -3.05 + 6.1 * i / n, -3.05 + 6.1 * (i + 1) / n; q = .035 * (i % 2); V = [(x0, A + 1.0 + q, 0), (x1, A + 1.0 + q, 0), (x1, A - .12 + q, s * 2.5), (x0, A - .12 + q, s * 2.5)]; V += [(x, y - .07, z) for x, y, z in V]; m.suma(V, [(0, 3, 2, 1), (4, 5, 6, 7), (2, 3, 7, 6), (0, 1, 5, 4), (1, 2, 6, 5), (3, 0, 4, 7)] if s > 0 else [(0, 1, 2, 3), (7, 6, 5, 4), (6, 7, 3, 2), (4, 5, 1, 0), (5, 6, 2, 1), (7, 4, 0, 3)], ch)
    for x in (-W / 2, W / 2): m.suma([(x, A - .1, -F / 2), (x, A - .1, F / 2), (x, A + .85, 0), (x + .1, A - .1, -F / 2), (x + .1, A - .1, F / 2), (x + .1, A + .85, 0)], [(0, 1, 2), (5, 4, 3), (0, 2, 5, 3), (1, 4, 5, 2)], h2('5a4632'))
    m.tubo((1.6, 2.4, -.8), (1.6, 4.1, -.8), .11, .11, h2('3a3634'), 8); m.tubo((1.6, 4.1, -.8), (1.6, 4.3, -.8), .19, .02, h2('3a3634'), 8); m.caja(2.2, -.3, 2.5, .9, .75, .5, h2('6a4c32')); [m.tubo((1.8 + .18 * i, -.05 + .18 * j, 2.2), (1.8 + .18 * i, -.05 + .18 * j, 2.8), .085, .085, h2('8a6844'), 6) for i in range(5) for j in range(4)]; return m
def ermita(): # una ermita de ruta, con velas y botellas
    m = M(); r = h2('a8332c'); m.caja(0, -.2, 0, 1.1, .5, .8, h2('b0a898')); m.caja(-.42, .3, 0, .1, .8, .7, r); m.caja(.42, .3, 0, .1, .8, .7, r); m.caja(0, .3, -.32, .84, .8, .08, r); m.suma([(-.6, 1.05, -.45), (.6, 1.05, -.45), (.6, 1.05, .45), (-.6, 1.05, .45), (0, 1.6, -.45), (0, 1.6, .45)], [(3, 5, 4, 0), (2, 1, 4, 5), (2, 5, 3), (0, 4, 1), (0, 1, 2, 3)], r)
    for x, z, a in ((-.2, .1, .16), (0, .15, .2), (.18, .05, .13)): m.tubo((x, .3, z), (x, .3 + a, z), .035, .03, h2('e8e0cc'), 6); m.tubo((x, .3 + a, z), (x, .36 + a, z), .02, .004, LUZ, 5)
    for i in range(7): x = -.75 + .22 * i; m.tubo((x, -.1, .62 + .08 * (i % 2)), (x, .2, .62 + .08 * (i % 2)), .05, .045, h2('9cc4bc'), 6)
    return m
def cartel(): m = M(); [m.tubo((x, -.3, 0), (x, 2.6, 0), .05, .05, h2('8a8c8e'), 5) for x in (-.9, .9)]; m.caja(0, 1.5, .05, 2.6, 1.1, .05, h2('1e6a44')); m.caja(0, 1.54, .062, 2.5, 1.02, .05, h2('e8ece8')); m.caja(0, 1.58, .07, 2.42, .94, .05, h2('1e6a44')); return m
def tendido(postes, rieles): # los cables y las barandas, por tramos de 60 m
    T = {}
    for (x0, y0, z0), (x1, y1, z1) in zip(postes, postes[1:]):
        for o in (-.85, 0, .85):
            g0, g1 = (-math.atan(float(tuerce(z))) for z in (z0, z1)); a = np.array((x0 + o * math.cos(g0), y0 + 7.28, z0 - o * math.sin(g0))); b = np.array((x1 + o * math.cos(g1), y1 + 7.28, z1 - o * math.sin(g1))); p = [a + (b - a) * t - (0, 4 * .75 * t * (1 - t), 0) for t in np.linspace(0, 1, 11)]
            for u, v in zip(p, p[1:]): T.setdefault(int((u[2] + v[2]) / 2 // 60), M()).tubo(u, v, .03, .03, h2('26242a'), 3, False)
    for z0, z1 in rieles:
        zz = np.arange(z0, z1 - 1, -3.); q = [np.array((float(eje(z) + 5.6 * math.sqrt(1 + float(tuerce(z)) ** 2)), 0, z)) for z in zz]
        for p in q: p[1] = alto(p[0], p[2]) + .15
        for u, v in zip(q, q[1:]):
            m = T.setdefault(int((u[2] + v[2]) / 2 // 60), M()); c = h2('9aa0a4'); m.tubo(u - (0, .6, 0), u + (0, .62, 0), .06, .06, h2('6a6c70'), 5)
            for y, s in ((.62, .05), (.5, 0), (.38, .05)): m.tubo(u + (-s, y, 0), v + (-s, y, 0), .07, .07, c, 4, False)
    return T
def exporta(ruta, L, liso=None):
    import bpy
    bpy.ops.wm.read_factory_settings(use_empty=True); mat = bpy.data.materials.new('m')
    for n, m in L.items():
        me = bpy.data.meshes.new(n); me.from_pydata([(x, -z, y) for x, y, z in m.V], [], m.F); me.update(); col = me.color_attributes.new('Color', 'FLOAT_COLOR', 'CORNER'); c = np.ones((len(me.loops), 4), 'f4')
        for p in me.polygons: c[p.loop_start:p.loop_start + p.loop_total] = m.K[p.index]; p.use_smooth = bool(liso and n.startswith(liso))
        col.data.foreach_set('color', c.ravel()); me.materials.append(mat); o = bpy.data.objects.new(n, me); bpy.context.scene.collection.objects.link(o)
    bpy.ops.object.select_all(action='SELECT'); bpy.ops.export_scene.gltf(filepath=ruta, export_format='GLB', use_selection=True, export_yup=True, export_animations=False, export_vertex_color='ACTIVE', export_image_format='NONE'); print(os.path.basename(ruta), os.path.getsize(ruta) // 1024, 'KB', {n: len(m.F) for n, m in L.items()})

def vista():
    """Lo que se ve desde el filo: el Tupungato de verdad (modelos/relieve/andes.png), en una malla. Un punto cada 160 m, en unidades de 100 m."""
    A = np.asarray(Image.open(f'{RAIZ}/../modelos/relieve/andes.png')).astype('f4') * 5; i, j = TUPUNGATO; r = 110; Q = A[i - r:i + r + 1, j - r:j + r + 1][::2, ::2]; n = Q.shape[0]; m = M(); m.V = [((b - n // 2) * 1.6, float(Q[a, b]) / 100, (a - n // 2) * 1.6) for a in range(n) for b in range(n)]; m.F = [(a * n + b, (a + 1) * n + b, (a + 1) * n + b + 1, a * n + b + 1) for a in range(n - 1) for b in range(n - 1)]; m.K = [(1, 1, 1, 1)] * len(m.F); exporta(f'{RAIZ}/modelos/tupungato.glb', {'tupungato': m}, 'tup')
TUPUNGATO = (1536, 631)
if __name__ == '__main__':
    x, z, H, d, ruta, peña = terreno(); _H[0] = H; print('terreno', H.shape, H.min().round(1), H.max().round(1)); P, choca, A, postes, rieles, refu = reparte(); escribe(H, d, ruta, peña)
    if 'cosas' in QUE:
        exporta(f'{RAIZ}/modelos/cosas.glb', {**{f'alamo{k}': alamo(k) for k in range(3)}, **{f'pino{k}': pino(k) for k in range(3)}, **{f'roca{k}': roca(k) for k in range(3)}, **{f'bloque{k}': bloque(k) for k in range(2)}, 'caido': caido(), 'poste': poste(), 'estaca': estaca(), 'refugio': refugio(), 'ermita': ermita(), 'cartel': cartel()})
        exporta(f'{RAIZ}/modelos/tendido.glb', {f'tramo{k}': m for k, m in tendido(postes, rieles).items()})
    if 'vista' in QUE and TUPUNGATO[0]: vista()
    zz = np.arange(0, 901, 2); json.dump({'ancho': ANCHO, 'largo': LARGO, 'cuadro': C, 'nx': NX, 'nz': NZ, 'cosas': P, 'choca': choca, 'autos': A, 'refugio': refu, 'eje': [[round(float(eje(q)), 2), round(float(medio(q)), 2)] for q in zz]}, open(f'{RAIZ}/datos/mapa.json', 'w')); print(len(P), 'cosas,', len(choca), 'choques')
