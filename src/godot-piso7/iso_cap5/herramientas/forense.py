"""El jefe de la morgue: el forense mutante. Cris, 01/01/2027: "no usaría las lámparas ni nada extra. Que sea algo así como un forense mutante", con las garras
y los dientes del pecho cortos. Era el médico: le quedan el guardapolvo, la cofia, el barbijo y un guante. Un brazo le creció hasta el piso y el corte de la autopsia se le abrió como una boca.
Se modela con el frente para -y, en metros; al guardar, el frente queda para +x, como los demás.
    python herramientas/forense.py          (numpy, scipy, scikit-image y bpy; un par de minutos) deja modelos/jefe.glb"""
import math, os, sys
sys.dont_write_bytecode = True
AQUI = os.path.dirname(os.path.abspath(__file__)); sys.path += [AQUI, os.path.join(AQUI, '..', '..', 'iso_valle', 'herramientas')]
import numpy as np
import titiritero as ti
from titiritero import V, R, lin, Campo, suave, tubo, bola, cuerno, une, rejilla
import pasa
ESC = 1.12 # cuánto más grande que una persona
BLANCO, MUGRE, SANGRE, VERDE, GUANTE, PANT = map(lin, ('c4b6a2', '5c4a34', '4c0e0c', '4f7464', '8ca89c', '2c3c36'))
# hueso: de quién cuelga, dónde gira, hasta dónde llega y qué tan gordo es lo que mueve
H = {'raiz': (None, (0, .25, 1.30), (0, .15, 1.62), .34), 'torso': ('raiz', (0, .22, 1.50), (-.15, .12, 2.50), .50), 'cabeza': ('torso', (.14, -.02, 2.58), (.22, -.38, 2.88), .20),
     'boca_i': ('torso', (-.36, -.12, 1.9), (-.36, -.12, 1.9), .01), 'boca_d': ('torso', (.36, -.12, 1.9), (.36, -.12, 1.9), .01), 'corazon': ('torso', (0, -.12, 2.0), (0, -.12, 2.0), .01),
     'brazo': ('torso', (-.84, .12, 2.50), (-1.52, .10, 1.98), .36), 'codo': ('brazo', (-1.52, .10, 1.98), (-1.60, -.50, 1.20), .26), 'mano': ('codo', (-1.60, -.50, 1.20), (-1.42, -.98, .78), .22), 'garra': ('mano', (-1.40, -1.02, .74), (-1.38, -1.30, .46), .16),
     'brazo2': ('torso', (.52, .12, 2.44), (.86, .06, 1.98), .14), 'codo2': ('brazo2', (.86, .06, 1.98), (.78, -.62, 1.36), .11), 'mano2': ('codo2', (.78, -.62, 1.36), (.72, -.92, .95), .10),
     'muslo_i': ('raiz', (-.15, .25, 1.22), (-.26, -.22, .82), .19), 'pierna_i': ('muslo_i', (-.26, -.22, .82), (-.28, -.14, .05), .14), 'muslo_d': ('raiz', (.15, .25, 1.22), (.30, .18, .82), .19), 'pierna_d': ('muslo_d', (.30, .18, .82), (.32, .26, .05), .14),
     'faldon_i': ('raiz', (-.45, .1, 1.55), (-.7, .1, .2), .01), 'faldon_d': ('raiz', (.45, .1, 1.55), (.7, .1, .2), .01), 'faldon_e': ('raiz', (0, .6, 1.55), (0, .9, .2), .01)}
CUERPO = [h for h in H if not h.startswith(('boca', 'faldon')) and h != 'corazon']
Y = [suave([V(-.36, -.26, 2.56), V(-.20, -.38, 2.36), V(-.02, -.42, 2.14)], 7), suave([V(.34, -.18, 2.52), V(.18, -.34, 2.34), V(-.02, -.42, 2.14)], 7), suave([V(-.02, -.42, 2.16), V(-.01, -.36, 1.80), V(.03, -.30, 1.38)], 11)]
AN = [np.linspace(.04, .15, 7), np.linspace(.04, .15, 7), np.interp(np.linspace(0, 1, 11), [0, .25, .6, 1], [.17, .21, .17, .04])]

def pesa(v, huesos=CUERPO):
    """A qué hueso sigue cada punto: al más cercano, medido en grosores, y cerca de las coyunturas a los dos."""
    W = []
    for h in huesos: a, b = V(*H[h][1]), V(*H[h][2]); ab = b - a; t = np.clip(((v - a) @ ab) / (ab @ ab + 1e-9), 0, 1); W.append((np.linalg.norm(v - a - t[:, None] * ab, axis=1) / H[h][3] + .15) ** -6.)
    W = np.array(W).T; W /= W.sum(1, keepdims=True); W[W < .06] = 0; W /= W.sum(1, keepdims=True); return [{huesos[i]: float(w[i]) for i in np.nonzero(w)[0]} for w in W]
def solo(h, n): return [{h: 1.}] * n

def cuerpo():
    C = Campo(((-2.05, 1.15), (-1.75, 1.25), (.30, 3.55)), .034); r = R(61); partes = []
    C.cadena([(.05, .32, 1.30), (.02, .20, 1.75)], [.30, .34], .12); C.eli(V(0, .12, 2.15), V(.50, .40, .50), .15); C.eli(V(.44, .14, 2.44), V(.25, .24, .24), .12); C.eli(V(-.62, .16, 2.62), V(.52, .46, .46), .18); C.eli(V(-.30, .44, 2.72), V(.50, .40, .40), .2); C.eli(V(-.92, .10, 2.42), V(.38, .38, .42), .15)
    for i in range(12): a = V(r.uniform(-.15, .3), r.uniform(-.12, .25), r.uniform(2.45, 2.75)); b = V(r.uniform(-1.05, -.6), r.uniform(-.25, .2), r.uniform(2.25, 2.95)); C.cadena(suave([a, (a + b) / 2 + V(0, -.20, .12), b], 6), np.interp(np.linspace(0, 1, 6), [0, .5, 1], [.03, r.uniform(.06, .10), .04]), .04)
    for i in range(26): a, e = r.uniform(-2.6, .4), r.uniform(.1, 1.4); d = V(math.sin(a) * math.cos(e), -math.cos(a) * math.cos(e), math.sin(e)); g = r.uniform(.06, .15); C.eli(V(-.66, .14, 2.62) + d * V(.54, .47, .48), (g,) * 3, .04)
    es = suave([(.05, .66, 1.35), (.02, .72, 1.95), (-.10, .80, 2.5), (-.20, .66, 2.98), (-.14, .30, 3.14)], 13); C.cadena(es, np.linspace(.09, .06, 13), .04)
    for i in range(1, 12): t = es[i + 1] - es[i - 1]; x = np.cross(t, V(1, 0, 0)); x /= np.linalg.norm(x); x = -x if x[1] < 0 else x; C.cadena([es[i], es[i] + x * .26], [.055, .022], .02)
    # el brazo que le creció
    B = [V(-.84, .10, 2.50), V(-1.52, .10, 1.98), V(-1.60, -.50, 1.20), V(-1.42, -.92, .86)]; q = suave(B, 16); g = np.interp(np.linspace(0, 1, 16), [0, .33, .66, 1], [.34, .25, .28, .17]); C.cadena(q, g * .80, .05)
    for i in range(9): a = i / 9 * 6.283; t = np.linspace(0, 1, 16); n = V(-.45, .0, .9) * 0 + V(1, 0, 0); u = np.cross(np.gradient(q, axis=0), n); u /= np.linalg.norm(u, axis=1)[:, None]; w = np.cross(np.gradient(q, axis=0), u); w /= np.linalg.norm(w, axis=1)[:, None]; k = a + .9 * t + .25 * np.sin(t * 5 + i); C.cadena(q + (u * np.cos(k)[:, None] + w * np.sin(k)[:, None]) * (g * .74)[:, None], np.maximum(.03, g * .30), .03)
    C.eli(B[1], V(.29, .28, .28), .06); C.eli(B[3] + V(0, -.06, -.06), V(.25, .20, .21), .08); garras = []
    for x, y, L, t in ((-.20, .04, .25, -.42), (-.10, -.10, .30, -.16), (.03, -.15, .32, .04), (.15, -.10, .28, .24), (.20, .08, .20, .62)): # cinco dedos y las garras, cortas
        a = B[3] + V(x * .9, y - .06, -.10); b = a + V(t * .22, -.16, -.10); c = b + V(t * .10, -.05, -.20); C.cadena([a, b, c], [.10, .085, .072], .03); garras.append(cuerno(c + V(0, 0, .03), (t * .25 - .05, -.30, -1), L, .066, .10, V(0, 1, 0)))
    for i in range(3): partes.append((cuerno(B[1] + V(-.18 + .02 * i, .16, -.10 - .16 * i), (-.55, .9, -.1 - .3 * i), .32 - .05 * i, .055), 'codo' if i else 'brazo'))
    # la cabeza de siempre, corrida por lo que crece, y la carne que le trepa
    c = V(.20, -.36, 2.80); C.eli(c + V(0, 0, .03), V(.145, .155, .17), .03); C.cadena([c + V(0, -.02, -.08), (.10, .0, 2.50)], [.085, .10], .04); C.cadena([c + V(0, -.12, -.04), c + V(0, -.13, -.13)], [.07, .05], .03)
    for p, k in (((-.02, -.26, 2.92), .10), ((-.06, -.34, 2.80), .08), ((.02, -.18, 3.00), .08)): C.eli(p, (k,) * 3, .05)
    for s in (-1, 1): C.eli(c + V(s * .062, -.15, .045), (.045, .06, .035), .016, True)
    # el brazo de médico
    A = [V(.52, .12, 2.44), V(.86, .06, 1.98), V(.84, -.34, 1.60)]; C.cadena(suave(A, 7), np.linspace(.13, .085, 7), .05)
    # el corte en Y
    for q_, k in zip(Y, AN):
        l = np.cross(np.gradient(q_, axis=0), V(0, -1, 0)); l /= np.linalg.norm(l, axis=1)[:, None]
        for s in (-1, 1): C.cadena(q_ + l * s * (k * 1.15 + .03)[:, None] + V(0, -.03, 0), [.050] * len(q_), .03)
    for q_, k in zip(Y, AN):
        for p, w in zip(q_, k): C.eli(p + V(0, .02, 0), V(max(.035, w), .24, max(.06, w)), .03, True)
    v, f, co = C.saca(9000, 5, .55, 1.15); W = pesa(v)
    cerca = np.min([np.linalg.norm((v[:, None] - q_[None]) * V(1, .8, 1), axis=2).min(1) for q_ in Y], axis=0); k = np.clip((.36 - cerca) / .14, 0, 1) * (v[:, 1] < -.10) # los labios siguen a la boca
    for i in np.nonzero(k > .02)[0]: b = 'boca_i' if v[i, 0] < 0 else 'boca_d'; W[i] = {h: w * (1 - k[i]) for h, w in W[i].items()} | {b: float(k[i])}
    P = [((v, f, co), W)]
    for (m, h) in partes + [(m, 'garra') for m in garras]: P.append((m, solo(h, len(m[0]))))
    # las costillas que hacen de dientes, chicas
    for s, b in ((-1, 'boca_i'), (1, 'boca_d')):
        for i, p in enumerate(Y[2][:-1]): g = AN[2][i]; m = cuerno(p + V(s * (g + .02), 0, 0), (-s * (.60 if i % 2 else .25), -1, -.25 + .08 * i), (.10 + .07 * g / .21) * (1 if i % 2 else 1.2), .026); P.append((m, solo(b, len(m[0]))))
        for i, p in enumerate(Y[0 if s < 0 else 1][1:-1]): g = AN[0][i + 1]; m = cuerno(p + V(-s * .1 * g, 0, -g * .9), (s * .3, -1, .35), .11, .022); P.append((m, solo(b, len(m[0]))))
    for s in (-1, 1): m = bola(c + V(s * .062, -.150, .045), .026, lin('ffe9a0'), 5, 6); P.append((m, solo('cabeza', len(m[0]))))
    return P
def dentro():
    """Lo que late en el fondo de la boca: va aparte, para que brille."""
    C = Campo(((-.5, .5), (-.40, .35), (1.25, 2.65)), .030); r = R(8); C.eli(V(0, .02, 1.95), V(.36, .22, .62), .05); [C.cadena(suave([V(r.uniform(-.22, .22), -.17, r.uniform(1.45, 2.45)) for _ in range(4)], 10), [.036] * 10, .02) for _ in range(6)]; C.eli(V(-.01, -.26, 2.04), V(.16, .13, .19), .03); C.eli(V(.05, -.25, 1.88), V(.11, .10, .14), .04)
    v, f, c = C.saca(1100, 3, -2.); z = np.clip(1.25 - np.linalg.norm((v - V(0, -.2, 1.98)) * V(1, .6, .8), axis=1) * 1.3, .25, 1)[:, None]; c[:, :3] = (lin('7a1208') * (1 - z) + lin('f04a26') * z) * (.55 + 1.2 * np.clip(c[:, :1] * 6, 0, 1)); return [((v, f, c), solo('corazon', len(v)))]

def tela(G, nu, nv, base, sem, cerr=False, sangre=.9, mugre=(.1, 1.4)):
    """Una tela con revés: la grilla dos veces, apenas separada, y manchada."""
    G = np.asarray(G, 'f8'); i, j = np.meshgrid(np.arange(nu - 1), np.arange(nv if cerr else nv - 1), indexing='ij'); q = (i * nv + j).ravel(); w = (i * nv + (j + 1) % nv).ravel(); f = np.r_[np.c_[q, w, w + nv], np.c_[q, w + nv, q + nv]]
    n = np.zeros_like(G); k = np.cross(G[f[:, 1]] - G[f[:, 0]], G[f[:, 2]] - G[f[:, 0]]); [np.add.at(n, f[:, a], k) for a in range(3)]; n /= np.linalg.norm(n, axis=1)[:, None] + 1e-9; r = R(sem); N = lambda e: sum(np.sin(G @ (r.normal(size=3) * e) + r.uniform(0, 6.3)) for _ in range(5)) / 2.2
    a, b = N(3.), N(8.); t = np.clip(.5 + .35 * a + .25 * b + .5 * np.clip((mugre[1] - G[:, 2]) / (mugre[1] - mugre[0]), 0, 1) - .25, 0, 1)[:, None]; c = base * (1 - t) + base * MUGRE / BLANCO.max() * 1.1 * t; m = np.clip((N(4.) + .4 * b - sangre) * 4, 0, 1)[:, None]; c = c * (1 - m) + SANGRE * m; z = np.zeros((len(G), 1))
    return np.r_[G + n * .008, G - n * .008], np.r_[f, f[:, ::-1] + len(G)], np.r_[np.c_[c, z - 1], np.c_[c * .45, z - 1]] # el -1 dice que es tela
def ropa():
    from scipy.interpolate import PchipInterpolator as PI
    P = []; fald = lambda z: float(np.clip((1.75 - z) / 1.1, 0, 1)); arr = lambda z: float(np.clip((z - 1.55) / .5, 0, 1)); nu, nv = 22, 16; u = np.linspace(0, 1, nu)
    for s, b in ((-1, 'faldon_i'), (1, 'faldon_d')):
        ad = np.array([(2.50, .30, -.26), (2.20, .36, -.40), (1.80, .36, -.42), (1.25, .40, -.42), (.60, .54, -.40), (.24, .64, -.32)]); at = np.array([(2.50, .58, .50), (2.10, .62, .62), (1.70, .62, .68), (1.20, .70, .78), (.60, .86, .88), (.20, 1.0, .98)]); t = np.linspace(0, 1, 6); A = [PI(t, ad[:, k])(u) for k in range(3)]; B = [PI(t, at[:, k])(u) for k in range(3)]; G = []; W = []; ro = R(20 + s).normal(size=nv)
        for i in range(nu):
            for j in range(nv): w = j / (nv - 1); x = A[1][i] + (B[1][i] - A[1][i]) * math.sin(w * 1.571); y = A[2][i] + (B[2][i] - A[2][i]) * (1 - math.cos(w * 1.571)); z = A[0][i] * (1 - w) + B[0][i] * w + .09 * ro[j] * u[i] ** 6; p = .07 * u[i] * math.sin(w * 15 + s + u[i] * 2); G.append((s * (x + p), y - p * .5, max(.05, z))); W.append({'torso': arr(z), 'raiz': (1 - arr(z)) * (1 - fald(z)), b: (1 - arr(z)) * fald(z) * (1 - .5 * w), 'faldon_e': (1 - arr(z)) * fald(z) * .5 * w})
        P.append((tela(G, nu, nv, BLANCO, 30 + s), W * 2))
    G = []; W = []; ro = R(77).normal(size=nv) # la espalda
    for i in range(nu):
        for j in range(nv): w = j / (nv - 1) * 2 - 1; z = 2.45 - 2.2 * u[i] + .10 * ro[j] * u[i] ** 6; a = w * 1.25; x = (.60 + .42 * u[i] ** 1.3) * math.sin(a); y = .42 + (.38 + .25 * u[i]) * math.cos(a) + .06 * u[i] * math.sin(w * 11); G.append((x, y, max(.05, z))); W.append({'torso': arr(z), 'raiz': (1 - arr(z)) * (1 - fald(z)), 'faldon_e': (1 - arr(z)) * fald(z)})
    P.append((tela(G, nu, nv, BLANCO, 33), W * 2))
    def caño(pts, g0, g1, base, h, sem, n=10, m=12, roto=.0, **k):
        q = suave(pts, n); t = np.gradient(q, axis=0); t /= np.linalg.norm(t, axis=1)[:, None]; u_ = np.cross(t, V(.2, .97, .1)); u_ /= np.linalg.norm(u_, axis=1)[:, None]; w_ = np.cross(t, u_); a = np.arange(m) / m * 6.283; g = np.linspace(g0, g1, n); ro = R(sem).normal(size=m); G = [q[i] + (u_[i] * math.cos(b) + w_[i] * math.sin(b)) * g[i] * (1 + .10 * math.sin(b * 3 + i)) + t[i] * roto * ro[j] * (i == n - 1) for i in range(n) for j, b in enumerate(a)]; T = tela(G, n, m, base, sem, True, **k); P.append((T, pesa(T[0], h)))
    caño([V(.42, .12, 2.50), V(.72, .10, 2.20), V(.88, .05, 1.94), V(.88, -.10, 1.80)], .19, .165, BLANCO, ['torso', 'brazo2', 'codo2'], 6, roto=.06)
    caño([V(.845, -.28, 1.66), V(.81, -.48, 1.48), V(.78, -.62, 1.36)], .105, .070, GUANTE, ['codo2', 'mano2'], 9, 7, 10, roto=.0, sangre=1.1, mugre=(-9, -8))
    C = Campo(((.35, 1.15), (-1.30, -.4), (.72, 1.50)), .020); d = V(-.06, -.5, -.8); d /= np.linalg.norm(d); l = V(1, .1, 0); m = V(.78, -.62, 1.36); C.cadena([m, m + d * .22], [.060, .075], .05) # la mano del guante, con los dedos demasiado largos
    for i in range(4): k = (i - 1.5) / 1.5; a = m + d * .22 + l * k * .085; b = a + d * .22 + l * k * .10; C.cadena([a, b, b + d * .16 + V(0, .03, -.06)], [.032, .026, .018], .014)
    C.cadena([m + d * .07, m + d * .14 + l * -.16, m + d * .28 + l * -.17], [.045, .032, .018], .02); v, f, c = C.saca(700, 9, 5.); k = np.clip(1.2 - (v[:, 2] - .8) * 3, 0, 1)[:, None]; c[:, :3] = GUANTE * (1 - .75 * k) + SANGRE * .75 * k; P.append(((v, f, c), solo('mano2', len(v))))
    C = Campo(((-.65, .70), (-.75, .75), (-.03, 1.60)), .034); C.cadena([(0, .28, 1.42), (0, .28, 1.20)], [.30, .28], .05) # el pantalón y los zapatos
    for s in ('i', 'd'): a, b, c_ = V(*H['muslo_' + s][1]), V(*H['pierna_' + s][1]), V(*H['pierna_' + s][2]); C.cadena(suave([a, b, c_ + V(0, 0, .12)], 7), np.linspace(.20, .125, 7), .05)
    v, f, c = C.saca(1500, 12, 5.); n = (np.sin(v @ V(9, 7, 11)) + np.sin(v @ V(-6, 12, 5)))[:, None]; m = np.clip(n * 2 - 1.2 + (v[:, 2:] - .9) * 1.5, 0, 1); c[:, :3] = PANT * (1 - m) + SANGRE * .7 * m; P.append(((v, f, c), pesa(v, ['raiz', 'muslo_i', 'muslo_d', 'pierna_i', 'pierna_d'])))
    for s in ('i', 'd'): b = V(*H['pierna_' + s][2]); m = bola(V(0, 0, 0), 1., BLANCO * .9, 7, 10); m = (m[0] * V(.105, .20, .085) + b + V(0, -.10, .03), m[1], m[2]); P.append((m, solo('pierna_' + s, len(m[0]))))
    c = V(.20, -.36, 2.83) # cofia y barbijo
    for z0, z1, a, e, col in ((.34, 1.57, 3.1416, 1.13, VERDE), (-.95, -.02, 1.5, 1.20, VERDE * .8)):
        G = [c + V(.145 * math.sin(k) * math.cos(h), -.155 * math.cos(k) * math.cos(h), .17 * math.sin(h)) * e + V(0, -.03 * (z0 < 0), 0) for h in np.linspace(z0, z1, 7) for k in np.linspace(-a, a, 18)]; T = tela(G, 7, 18, col, 41, sangre=.7 if z0 < 0 else 1.3, mugre=(-9, -8)); P.append((T, solo('cabeza', len(T[0]))))
    return P

# ---- cómo se mueve: poses clave, giros de cada hueso en x, y, z (x positivo se agacha para adelante; z positivo gira el frente hacia +x) y 't', lo que se corre entero
def rot(a): x, y, z = a; cx, sx, cy, sy, cz, sz = math.cos(x), math.sin(x), math.cos(y), math.sin(y), math.cos(z), math.sin(z); return np.array([[cz, -sz, 0], [sz, cz, 0], [0, 0, 1]]) @ np.array([[cy, 0, sy], [0, 1, 0], [-sy, 0, cy]]) @ np.array([[1, 0, 0], [0, cx, -sx], [0, sx, cx]])
def boca(a): return {'boca_i': (0, 0, -a), 'boca_d': (0, 0, a)}
Q = {}
ALZA = {'torso': (-.10, .05, -.75), 'brazo': (-.25, 1.15, .1), 'codo': (-.5, .55, 0), 'mano': (-.3, 0, 0), 'garra': (-.5, 0, 0), 'brazo2': (.3, -.3, 0), 'cabeza': (0, 0, .5), 'faldon_i': (.1, .1, 0), **boca(.1)}
CRUZA = {'torso': (.30, 0, .95), 'brazo': (-1.0, .85, .2), 'codo': (-.55, .25, 0), 'mano': (-.2, 0, 0), 'garra': (-.3, 0, 0), 'brazo2': (.7, -.5, 0), 'cabeza': (-.1, 0, -.6), 'muslo_i': (-.25, 0, 0), 't': (.05, -.25, -.05), 'faldon_i': (.25, 0, 0), 'faldon_e': (-.2, 0, 0), **boca(.45)}
Q['mazazo'] = (1.375, [(0, {}), (.45, ALZA), (.62, ALZA), (.79, {**CRUZA, 'torso': (.22, 0, .1)}), (.95, CRUZA), (1.12, CRUZA), (1.375, {})])
BAJO = {'torso': (.62, 0, .55), 'brazo': (-1.05, .15, .35), 'codo': (-.10, .2, 0), 'mano': (.45, 0, 0), 'garra': (-.55, 0, 0), 'brazo2': (.5, -.4, 0), 'cabeza': (-.55, 0, -.3), 'muslo_i': (-.45, 0, 0), 'pierna_i': (.5, 0, 0), 't': (0, -.30, -.15), **boca(.5)}
Q['agarra'] = (.9583, [(0, {}), (.28, {'torso': (-.05, 0, -.45), 'brazo': (.35, .35, 0), 'garra': (-.5, 0, 0), **boca(.2)}), (.46, BAJO), (.54, {**BAJO, 'garra': (.75, 0, 0)}), (.75, {**BAJO, 'garra': (.75, 0, 0)}), (.9583, {})])
TIENE = {'torso': (.10, 0, .55), 'brazo': (-.85, -.05, .45), 'codo': (-.75, 0, .2), 'mano': (.2, 0, 0), 'garra': (.65, 0, 0), 'brazo2': (-.7, -.2, -.3), 'codo2': (-.4, 0, 0), 'cabeza': (.2, 0, -.3)}
Q['tiene'] = (1.0417, [(0, {**TIENE, **boca(.35)}), (.35, {**TIENE, 'torso': (.24, 0, .5), **boca(.95)}), (.6, {**TIENE, 'torso': (.28, .05, .5), **boca(.15)}), (1.0417, {**TIENE, **boca(.35)})])
RUGE = {'torso': (-.38, 0, .05), 'cabeza': (-.45, 0, .2), 'brazo': (.15, .65, 0), 'codo': (-.3, .3, 0), 'garra': (-.6, 0, 0), 'brazo2': (.1, -.75, 0), 'codo2': (-.5, 0, 0), 'faldon_e': (-.15, 0, 0), **boca(1.0)}
Q['grita'] = (1.3333, [(0, {}), (.30, {'torso': (.25, 0, 0), 'cabeza': (.3, 0, 0), **boca(0)}), (.55, RUGE), (.75, {**RUGE, 'torso': (-.34, .06, .05)}), (.95, {**RUGE, 'torso': (-.38, -.04, .05)}), (1.3333, {})])
Q['suelta'] = (1.3333, [(0, {}), (.35, {'torso': (.50, 0, 0), 'cabeza': (.4, 0, 0), 'brazo': (-.3, 0, 0), 't': (0, 0, -.12), 'muslo_i': (-.3, 0, 0), 'pierna_i': (.5, 0, 0), **boca(0)}), (.62, RUGE), (.8, {**RUGE, 'torso': (-.42, .08, .1)}), (1.0, {**RUGE, 'torso': (-.40, -.06, .0)}), (1.3333, {})])
Q['duele'] = (.5417, [(0, {}), (.12, {'torso': (-.30, .10, .30), 'cabeza': (-.3, .2, .2), 'brazo': (-.2, .35, 0), 'brazo2': (-.5, -.3, 0), 't': (0, .10, 0), **boca(.8)}), (.30, {'torso': (.30, 0, .1), 'cabeza': (.2, 0, 0), 'brazo2': (-.9, .2, 0), 'codo2': (-.6, 0, 0), **boca(.2)}), (.5417, {})])
ROD = {'muslo_i': (-.35, 0, 0), 'pierna_i': (1.75, 0, 0), 'muslo_d': (-.15, 0, 0), 'pierna_d': (1.55, 0, 0), 't': (0, -.10, -.62), 'faldon_i': (-.5, .1, 0), 'faldon_d': (-.5, -.1, 0), 'faldon_e': (.5, 0, 0)}
FIN = {'raiz': (1.20, 0, .12), 'torso': (.20, 0, 0), 'cabeza': (-.35, 0, .8), 'brazo': (.10, 1.15, 0), 'codo': (.75, .2, 0), 'mano': (.35, 0, 0), 'garra': (.5, 0, 0), 'brazo2': (.15, -1.0, 0), 'codo2': (.9, 0, 0), 'mano2': (.4, 0, 0), 'muslo_i': (.75, 0, 0), 'pierna_i': (.0, 0, 0), 'muslo_d': (.30, 0, 0), 'pierna_d': (.25, 0, 0), 't': (0, -.55, -.86), 'faldon_i': (.25, 0, 0), 'faldon_d': (.25, 0, 0), 'faldon_e': (.1, 0, 0), **boca(.9)}
Q['muere'] = (2.125, [(0, {}), (.18, {'torso': (-.35, .1, .3), 'cabeza': (-.5, 0, 0), 'brazo': (0, .5, 0), **boca(1.)}), (.65, {**ROD, 'torso': (.15, 0, 0), 'cabeza': (.3, 0, 0), **boca(.6)}), (.88, {**ROD, 'torso': (.05, .05, 0), 'cabeza': (-.2, 0, 0), **boca(.8)}), (1.15, FIN), (1.25, {**FIN, 't': (0, -.55, -.82)}), (1.36, FIN), (2.125, FIN)])
def clave(n, t):
    K = Q[n][1]; i = max(0, min(len(K) - 2, sum(k[0] <= t + 1e-6 for k in K) - 1)); (a, A), (b, B) = K[i], K[i + 1]; w = np.clip((t - a) / (b - a), 0, 1); w = w * w * (3 - 2 * w); return {h: tuple((1 - w) * np.array(A.get(h, (0, 0, 0))) + w * np.array(B.get(h, (0, 0, 0)))) for h in {*A, *B}}
def quieto(t): f = t / 1.75 * 6.283; s = math.sin; return {'torso': (-.10 + .035 * s(f), .02 * s(f + 1), .03 * s(f)), 'cabeza': (.03 * s(f + 2), .10 * s(f + .5), .08 * s(f)), 'brazo': (.05 * s(f + .8), .03 * s(f), 0), 'codo': (.05 * s(f + 1.5), 0, 0), 'garra': (.14 * s(f * 2), 0, 0), 'brazo2': (.08 * s(f + 2), 0, 0), 'mano2': (.12 * s(f * 2 + 1), 0, 0), **boca(.42 + .22 * s(f))}
def camina(t):
    f = t / 1.7917 * 6.283; s, c = math.sin, math.cos; L = lambda f: ((-.42 * s(f) - .05, 0, 0), (.10 + .55 * max(0., c(f)), 0, 0)); (a, b), (d, e) = L(f), L(f + 3.1416) # el brazo enorme lo apoya como un bastón
    return {'t': (.05 * s(f), 0, -.03 + .045 * c(2 * f)), 'raiz': (0, .05 * s(f), .10 * s(f)), 'torso': (.02 + .05 * c(2 * f), .07 * s(f + .6), -.16 * s(f)), 'cabeza': (-.10, -.06 * s(f), .12 * s(f)), 'muslo_i': a, 'pierna_i': b, 'muslo_d': d, 'pierna_d': e, 'brazo': (.34 * s(f) - .15, .05, 0), 'codo': (-.12 - .16 * c(f), 0, 0), 'garra': (.2 * c(f), 0, 0), 'brazo2': (-.40 * s(f), 0, 0), 'codo2': (-.15 + .15 * s(f), 0, 0), 'faldon_i': (.20 * s(f) - .1, 0, 0), 'faldon_d': (-.20 * s(f) - .1, 0, 0), 'faldon_e': (.12 + .08 * c(2 * f), 0, 0), **boca(.45 + .2 * c(2 * f))}
DURA = {'quieto': 1.75, 'camina': 1.7917} | {n: q[0] for n, q in Q.items()}; GIRA = np.array([[0, -1, 0], [1, 0, 0], [0, 0, 1.]]) # de mirar a -y a mirar a +x

def matrices(n, t):
    P = quieto(t) if n == 'quieto' else camina(t) if n == 'camina' else clave(n, t); O = {}
    for h, (padre, p, _, _) in H.items():
        M = np.eye(4); p = V(*p); M[:3, :3] = rot(P.get(h, (0, 0, 0))); M[:3, 3] = p - M[:3, :3] @ p + (V(*P.get('t', (0, 0, 0))) if h == 'raiz' else 0); O[h] = O[padre] @ M if padre else M
    return O
def suma(P):
    v, f, c, W, n = [], [], [], [], 0
    for (a, b, d), w in P: assert len(a) == len(w), (len(a), len(w)); v.append(a); f.append(np.asarray(b) + n); c.append(d); W += w; n += len(a)
    return np.concatenate(v), np.concatenate(f), np.concatenate(c), W
def suelo(v, W):
    """Nada atraviesa el piso: dice hasta dónde baja cada animación."""
    for n in DURA:
        m = 9
        for t in np.linspace(0, DURA[n], 8): O = matrices(n, t); z = sum(np.array([w.get(h, 0) for w in W])[:, None] * (v @ O[h][:3, :3].T + O[h][:3, 3]) for h in H)[:, 2]; m = min(m, z.min())
        print(n, 'lo más bajo: %.2f' % m)
def calca(nombre, v, que):
    """Dónde estaba cada punto con el cuerpo quieto, para que la textura que calcula el shader no resbale; y qué es: 1 piel, 2 tela, 0 lo demás."""
    import bpy
    me = bpy.data.objects[nombre].data; i = np.empty(len(me.loops), 'i4'); me.loops.foreach_get('vertex_index', i)
    for n, a in (('UVMap', np.c_[v[:, 0], 1 - v[:, 2]]), ('que', np.c_[v[:, 1], 1 - que])): me.uv_layers.new(name=n).data.foreach_set('uv', a[i].astype('f4').ravel())
if __name__ == '__main__':
    import bpy
    bpy.ops.wm.read_factory_settings(use_empty=True); partes = {'cuerpo': suma(cuerpo() + ropa()), 'nod_pecho': suma(dentro())}; suelo(partes['cuerpo'][0], partes['cuerpo'][3])
    pasa.limpia(); ar = pasa.esqueleto('jefe', list(H)); E = ESC * pasa.PX
    for n, (v, f, c, W) in partes.items(): print(n, len(v), len(f)); W = [{h: w for h, w in q.items() if w > .001} for q in W]; W = [{h: w / sum(q.values()) for h, w in q.items()} for q in W]; pasa.cuerpo(n, ar, v @ GIRA.T * E, f.tolist(), W, np.clip(c[:, :3], 0, 1)[f].mean(1) ** (1 / 2.2)); calca(n, v, np.where(c[:, 3] < 0, 2, np.where(c[:, 3] < .02, 1, 0)) if n == 'cuerpo' else np.zeros(len(v)))
    for n, d in DURA.items():
        L = []
        for i in range(round(d * 24) + 1):
            O = {}
            for h, M in matrices(n, i / 24).items(): q = np.eye(4); q[:3, :3] = GIRA @ M[:3, :3] @ GIRA.T; q[:3, 3] = GIRA @ M[:3, 3] * E; O[h] = q
            L.append(O)
        pasa.anima(ar, n, L, 24)
    pasa.guarda('jefe')
