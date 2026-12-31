"""La nave nodriza por dentro. Diez lugares en un solo plano, sin tocarse: se pasa de unos a otros por esclusas o con un corte.
Metros, ejes de Godot (x este, y arriba, z sur). Deja modelos/nave.glb, arte/capas.png, arte/planta.png y datos/nave.json.    python3 herramientas/nave.py"""
import json
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage
from piezas import *
from piezas import _base, _prende
import nave_arte as arte
TX, TZ, ALTO = 80, 80, 2.9
def octo(x0, z0, x1, z1, c): return [(x0 + c, z0), (x1 - c, z0), (x1, z0 + c), (x1, z1 - c), (x1 - c, z1), (x0 + c, z1), (x0, z1 - c), (x0, z0 + c)]
def rec(x0, z0, x1, z1): return [(x0, z0), (x1, z0), (x1, z1), (x0, z1)]
# nombre: contorno, piso, pared, cada cuánto va una costilla
CUARTOS = {
    'brecha': (octo(2, 3, 13, 13, 2.2), 'placas', 'costado', 1.7), 'costillas': (rec(13.4, 6.2, 23.6, 9.8), 'fierro', 'costado', 1.25), 'escudos': (octo(24, 1, 42, 15, 4), 'placas', 'costado', 1.9),
    'tubos': (octo(2, 19, 22, 35, 3), 'pisotubos', 'costadotubos', 1.8), 'membrana': (rec(22.4, 25.2, 29.6, 28.2), 'fierro', 'costadotubos', 1.2), 'ropa': (octo(30, 21.5, 38, 31, 1.2), 'pisotubos', 'costadotubos', 1.9),
    'inundado': (rec(46, 5.4, 60.6, 9), 'fierro', 'costado', 1.25), 'nidos': (octo(61, 1, 79, 16, 4), 'fierro', 'costado', 1.9),
    'conductos': (rec(42, 21, 77, 28.4), 'fierro', 'costado', 1.6), 'espejo': (octo(2, 40, 24, 58, 5.5), 'espejo', 'costado', 2.2),
    'nucleoj': (octo(27, 49, 42, 59, 1.5), 'fierro', 'costadotubos', 1.8), 'nucleot': (octo(43, 36, 56, 48.6, 1.5), 'placas', 'costado', 1.8),
    'escapet': (rec(58, 36, 79, 40.4), 'fierro', 'costado', 1.5), 'escapej': (rec(58, 48, 79, 52.4), 'pisotubos', 'costadotubos', 1.5), 'nieve': (rec(3, 62, 33, 78), 'nieve', None, 9)}
ESCLUSAS = [('costillas1', 13.2, 8, 'brecha', 'costillas'), ('escudos', 23.8, 8, 'costillas', 'escudos'), ('membrana1', 22.2, 26.7, 'tubos', 'membrana'), ('ropa', 29.8, 26.7, 'membrana', 'ropa'), ('nidos', 60.8, 7.2, 'inundado', 'nidos')]
ANCHO = 2.0 # todas las esclusas son iguales y dan al este
MUROS, PUERTAS, LUCES, DISCOS, TUBOS, LUG = [], [], [], [], [], {}
AMB, AZU, OX, HU = 'f0a044', '9ad8ec', '4a3a30', 'a09484'
q = np.random.default_rng(97)
def luz(x, y, z, r, k, c): LUCES.append([x, y, z, r, k, c])
def redondo(x, z, r, alto): X, Z = W(x, z); DISCOS.append((X, Z, r, alto))
def curva(P, r0, r1, mat, n=6):
    P = [np.array(p, float) for p in P]
    for i, (a, b) in enumerate(zip(P, P[1:])): m = len(P) - 1; tubo(a, b, r0 + (r1 - r0) * i / m, r0 + (r1 - r0) * (i + 1) / m, mat, n, tapas=i == m - 1)
def lampara(p, d, k='ambar', s=.13):
    """Una lámpara de las del casco: el aro de fierro y la luz."""
    p, d = np.array(p, float), np.array(d, float); tubo(p - d * .06, p + d * .06, s * 1.5, s * 1.35, OX, 8)
    with prende(.85): tubo(p + d * .05, p + d * .09, s, s * .85, AMB if k == 'ambar' else AZU, 8)

def paredes():
    for c, (P, piso, tex, cada) in CUARTOS.items():
        cx, cz = np.mean([p[0] for p in P]), np.mean([p[1] for p in P]); en('suelo_' + c); _base[0] = 0.; cara([(x, 0, z) for x, z in P[::-1]], piso)
        if not tex: continue
        for i in range(len(P)):
            a, b = np.array(P[i], float), np.array(P[(i + 1) % len(P)], float); L = np.linalg.norm(b - a); u = (b - a) / L; n = np.array((u[1], -u[0])); n = n if (a - (cx, cz)) @ n > 0 else -n
            alta = bool(n[0] + n[1] < -.15); id = f'{c}_{i}'; MUROS.append({'id': id, 'de': c, 'alta': alta}); en('m_' + id); _base[0] = 0.
            huecos = [(e, (np.array((e[1], e[2])) - a) @ u) for e in ESCLUSAS if c in e[3:] and abs((np.array((e[1], e[2])) - a) @ n) < .5 and abs(n[0]) > .9]
            s = 0.; tr = []
            for e, m in sorted(huecos, key=lambda h: h[1]): tr.append((s, m - ANCHO / 2)); s = m + ANCHO / 2
            tr.append((s, L)); f = lambda s, d, y: (a[0] + u[0] * s - n[0] * d, y, a[1] + u[1] * s - n[1] * d) # a lo largo, para adentro, alto
            gira = np.cross((u[0], 0, u[1]), (0, 1, 0)) @ (-n[0], 0, -n[1]) > 0
            def pan(s0, s1, d0, d1, y0, y1, mat, **k): C = [f(s0, d0, y0), f(s1, d0, y0), f(s1, d1, y1), f(s0, d1, y1)]; cara(C if gira else C[::-1], mat, **k)
            for s0, s1 in tr:
                if s1 - s0 < .05: continue
                rota = c == 'brecha' and i == 7 # por acá entraron: el casco abierto
                if rota: continue
                pan(s0, s1, 0, 0, 0, ALTO, tex, desde=(0, 0, 0)); C = [f(s0, 0, ALTO), f(s1, 0, ALTO), f(s1, -.2, ALTO), f(s0, -.2, ALTO)]; cara(C if np.cross(np.subtract(C[1], C[0]), np.subtract(C[2], C[0]))[1] > 0 else C[::-1], '1c1816')
                for y, r, m, o in ((.16, .13, 'tripa', .1), (2.25, .1, 'tripa', .12), (2.5, .05, OX, .08)) if L > 2.4 else ((.16, .13, 'tripa', .1),): _base[0] = max(0, y - r) if y > 1 else 0.; tubo(f(s0, o, y), f(s1, o, y), r, r, m, 6, tapas=False)
                _base[0] = 0.; m = max(1, round((s1 - s0) / cada))
                for k in range(m + 1):
                    s = s0 + (s1 - s0) * k / m
                    if k in (0, m) and tr[0][0] < s < L - .1: s += .16 if k == 0 else -.16
                    curva([f(s, .08, 0), f(s, .16, .9), f(s, .22, 1.9), f(s, .5, 2.6), f(s, .8, 2.88)] if alta else [f(s, .08, 0), f(s, .16, .9)], .17, .09, 'tripa', 6)
                    if alta: caja(*[f(s, .2, .55)[t] for t in (0, 1, 2)], .34, .8, .3, HU, math.degrees(math.atan2(-u[1], u[0]))) # la chapa hueso que tapa la costilla
                    if alta and k < m and (k + i) % 2 == 0 and s1 - s0 > 1.4:
                        sm = s + (s1 - s0) / m / 2; az = c in ('tubos', 'membrana', 'ropa', 'nucleoj', 'escapej'); _base[0] = 1.5; lampara(f(sm, .1, 1.72), (-n[0], 0, -n[1]), 'azul' if az else 'ambar'); _base[0] = 0.; X = f(sm, .7, 1.7); luz(*X, 4.2, 'azul' if az else 'ambar', c)
    for id, x, z, ca, cb in ESCLUSAS:
        en('suelo_' + ca); cara([(x - .3, 0, z + 1), (x + .3, 0, z + 1), (x + .3, 0, z - 1), (x - .3, 0, z - 1)], 'fierro'); en('p_' + id); _base[0] = 0.; PUERTAS.append({'id': id, 'x': x, 'z': z, 'de': [ca, cb]})
        caja(0, 0, 0, .1, 2.3, 2.0, 'tripa'); [caja(0, .3 + k * .5, 0, .16, .12, 1.96, HU) for k in range(4)]
        with prende(.7): caja(.02, 1.1, 0, .16, .1, .5, AMB)

def cable(a, b, cae=.3, r=.05, mat='tripa', n=5): a, b = np.array(a, float), np.array(b, float); curva([a + (b - a) * t - (0, cae * 4 * t * (1 - t), 0) for t in np.linspace(0, 1, n + 1)], r, r, mat, 5)
def rastro(x, z, r, k, y=.012, s=1): mancha(x, z, r, k, y, sem=s)
def columna(x, z, r=.42):
    tubo((x, 0, z), (x, 2.88, z), r * .72, r * .6, '2a2320', 9); tubo((x, 0, z), (x, .22, z), r * 1.35, r * 1.15, 'placas', 10)
    for w in np.arange(6) * math.tau / 6: curva([(x + math.cos(w + y * .55) * r * (1.05 - .3 * math.sin(y * 1.09)), y, z + math.sin(w + y * .55) * r * (1.05 - .3 * math.sin(y * 1.09))) for y in np.linspace(0, 2.88, 6)], r * .24, r * .2, ('5c4c40', '4a3c34', '6e5a48')[int(w * 2) % 3], 5)
    [caja(x + math.cos(g) * r, .3, z + math.sin(g) * r, .3, 1.5, .3, HU, -math.degrees(g)) for g in (.6, 2.7, 4.8)]; redondo(x, z, r * 1.15, 2.6)
def cosas():
    en('fijo'); _base[0] = 0.
    # la brecha: el casco abierto para adentro y la nieve que entró
    for k in range(9): z = 5.1 + k * .72; curva([(1.9, 0, z), (2.1 + q.uniform(0, .5), q.uniform(.5, 1.1), z + q.uniform(-.2, .2)), (2.7 + q.uniform(0, .6), q.uniform(1., 1.9), z + q.uniform(-.4, .4))], .16, .03, HU if k % 2 else 'tripa', 5)
    [(rastro(x, z, r, k, y, s)) for x, z, r, k, y, s in ((3.4, 8, 2.6, 'a8b4ca', .012, 3), (4.4, 7.6, 1.9, 'b8c4d8', .02, 4), (6.6, 8.6, 1.0, 'a8b4ca', .014, 5), (3.0, 9.4, 1.4, 'c4cede', .03, 6))]; [bola((x, .02, z), (r, r * .5, r), 'b8c4d8', 4, 7) for x, z, r in ((2.6, 6.2, .8), (2.4, 9.9, .95), (3.1, 10.8, .5), (3.6, 5.1, .4))]
    for x, z, g in ((8.6, 5.1, 10), (9.8, 11.4, -20), (6.2, 11.6, 35)): caja(x, 0, z, 1.1, .7, .7, 'placas', g, tapa='placas'); choca(x, z, 1., .9, .7); cable((x, .7, z), (x + 1.4, 0, z + .4), -.2)
    luz(3.4, 2.4, 8, 9, 'nieve', 'brecha'); LUG['entra'] = [4.4, 8]
    for x in (15.2, 18.4, 21.4): cable((x, 2.7, 6.3), (x + 1.1, .06, 9.4), .1, .06); caja(x - .9, 0, 6.75, .7, .9, .4, 'tripa', tapa=HU); choca(x - .9, 6.75, .7, .4, .9)
    # los escudos: tres anclas alrededor del vacío del medio
    en('fijo'); LUG['anclas'] = [[28.2, 5.0], [37.6, 4.6], [35.4, 11.4]]
    tubo((32.4, .0, 8), (32.4, .22, 8), 1.7, 1.55, 'tripa', 16, HU); redondo(32.4, 8, 1.6, .25)
    with prende(.5): tubo((32.4, .22, 8), (32.4, .25, 8), .95, .95, AMB, 14)
    luz(32.4, .9, 8, 6, 'ambar', 'escudos')
    for x, z in LUG['anclas']: cable((x, .1, z), (32.4, .2, 8), -.02, .13)
    columna(29.4, 10.8); columna(33.6, 3.4); columna(39.2, 8.6)
    # los tubos
    H = [(5.4, 23.6), (8.6, 21.6), (12, 21.0), (15.4, 21.6), (18.6, 23.6), (4.2, 27.2), (19.8, 30.4), (8.4, 26.4), (12, 25.6), (15.6, 26.4), (6.6, 31.6), (10.2, 32.6), (14.4, 32.4)]
    QUIEN = ['vecina', 'senior', 'viejo', 'oficinista', 'medica', 'joven', 'senora', 'obrero', 'josefa', 'enfermera', 'vecino', 'muchacho', 'seniora']
    for (x, z), w in zip(H, QUIEN): TUBOS.append([x, z, w]); redondo(x, z, .72, 2.3); luz(x, 1.4, z, 3.4 if w != 'josefa' else 5, 'tubo', 'tubos')
    LUG['corazones'] = [[9.0, 29.2], [15.4, 29.4], [12.1, 22.9]]
    for (x, z), T in zip(LUG['corazones'], ((7, 10, 11), (9, 6, 12), (8, 2, 1, 3))): [cable((x, .15, z), (H[t][0], .12, H[t][1]), -.03, .1) for t in T]
    LUG['josefa'] = [12, 25.6]
    # la ropa: doblada y ordenada por talle
    for x, w in ((32.3, '@ropa'), (34.4, '@ropa'), (36.3, '@zapatos')): caja(x, 0, 21.95, 1.9 if 'r' in w and w != '@zapatos' else 1.5, 2.0, .5, '3a4248', frente=w); choca(x, 21.95, 1.9, .5, 2.)
    with con(30.42, 24.2, 90): caja(0, 0, 0, 1.9, 2.0, .5, '3a4248', frente='@ropa'); choca(0, 0, 1.9, .5, 2.)
    caja(33.8, 0, 25.4, 2.4, .8, .8, '4c565e', tapa='7c8890'); choca(33.8, 25.4, 2.4, .8, .8); en('c_ropa'); [caja(33.3 + .02 * k, .8 + k * .07, 25.4, .5, .07, .4, k_) for k, k_ in enumerate(('262c3a', 'd6dbe0', 'd6dbe0'))]; caja(33.3, 1.01, 25.4, .12, .02, .42, 'e0622e'); caja(33.95, .8, 25.4, .34, .22, .34, 'aab4bf'); caja(34.4, .8, 25.4, .3, .16, .3, '262c3a'); en('fijo')
    tubo((36.4, 0, 28.4), (36.4, .9, 28.4), .3, .16, 'tripa', 8); [curva([(36.4, .8, 28.4), (36.4 + math.cos(g) * .3, 1.0, 28.4 + math.sin(g) * .3), (36.4 + math.cos(g) * .14, 1.24, 28.4 + math.sin(g) * .14)], .05, .02, HU, 5) for g in (.4, 2.5, 4.6)]; redondo(36.4, 28.4, .32, .9); luz(36.4, 1.3, 28.4, 3.6, 'plasma', 'ropa'); LUG['ropa'] = [33.6, 25.4]; LUG['arma'] = [36.4, 28.4]
    en('c_arma'); caja(36.4, 1.08, 28.4, .34, .1, .09, 'c8d0d0', 30)
    with prende(.9): caja(36.4, 1.12, 28.4, .16, .07, .11, AZU, 30)
    en('fijo'); [caja(x, 0, z, .5, .4, .5, '4c565e', g, tapa='7c8890') or choca(x, z, .5, .5, .4) for x, z, g in ((31.4, 29.6, 10), (32.3, 30.0, 40))]
    # el pasillo inundado y los nidos
    for x in (48.4, 52.2, 56.0): cable((x, 2.7, 5.5), (x + 1.6, .3, 8.7), .2, .07); caja(x + 1, 0, 8.6,   .9, .7, .4, 'placas', 14, tapa='placas'); choca(x + 1, 8.6, .9, .5, .7)
    LUG['nidos'] = [[64.6, 4.0], [70.0, 2.6], [75.4, 4.0], [63.2, 11.2]]
    columna(67.4, 8.4); columna(73.4, 9.6); columna(69.6, 13.0); [caja(x, 0, z, 1.2, .8, .8, 'placas', g, tapa='placas') or choca(x, z, 1.1, 1.0, .8) for x, z, g in ((76.6, 9.8, 20), (65.4, 13.8, -30), (71.0, 6.2, 5))]
    # los conductos de la energía, contra la pared del fondo, y las rejas de donde salta la descarga
    LUG['conductos'] = [[47.0, 22.0], [54.0, 22.0], [61.0, 22.0], [68.0, 22.0], [75.0, 22.2]]; LUG['arcos'] = [50.5, 57.5, 64.5, 71.5]
    for x in LUG['arcos']:
        for z in (21.35, 28.1): curva([(x, 0, z), (x, .8, z), (x, 1.5, z)], .22, .1, 'tripa', 7); bola((x, 1.55, z), .16, 'd0c0a0', 4, 7)
        caja(x, 0, 24.7, .16, .03, 6.8, '1c1816', lados='tfbdi')
    for x in (44.6, 51.8, 59.4, 66.2, 73.2): caja(x, 0, 27.6, 1.0, .75, .6, 'placas', tapa='placas'); choca(x, 27.6, 1., .6, .75)
    for a, b in zip(LUG['conductos'], LUG['conductos'][1:]): cable((a[0], 2.0, 21.5), (b[0], 2.0, 21.5), .5, .12)
    # donde está el otro
    for x, z in ((8.6, 45.6), (17.4, 45.6), (8.6, 52.4), (17.4, 52.4)): columna(x, z, .5)
    luz(13, 2.6, 49, 9, 'espejo', 'espejo'); redondo(13, 49, 1.05, 2.4) # la losa de las copias
    # el núcleo, visto desde los dos lados: Josefa lo tiene al norte y Tomero al oeste
    LUG['nucleo'] = [37.5, 44.5]; LUG['ojoj'] = [34.5, 50.3]; LUG['ojot'] = [44.4, 42.2]
    for x, z in ((30.4, 54.6), (38.8, 54.4)): columna(x, z)
    for x, z in ((49.6, 39.4), (49.8, 45.8)): columna(x, z)
    # las salidas
    for z0, c in ((36, 'escapet'), (48, 'escapej')):
        for k in range(6): x = 61 + k * 2.9; z = z0 + (.95 if k % 2 else 3.4); caja(x, 0, z, 1.0, .7, .8, 'placas', 12 * (-1) ** k, tapa='placas'); choca(x, z, 1.0, .9, .7)
        luz(78.6, 1.6, z0 + 2.2, 9, 'nieve', c)
    [bola((x, 0, z), (r, r * .45, r), 'b4c0d6', 4, 9) for x, z, r in ((5, 64, 1.5), (30, 65, 2.), (27, 76, 1.6), (8, 76.5, 1.8), (17, 63.4, 1.1))]; [redondo(x, z, r * .8, .5) for x, z, r in ((5, 64, 1.5), (30, 65, 2.), (27, 76, 1.6), (8, 76.5, 1.8), (17, 63.4, 1.1))]
    for x, z, g, s in ((9.6, 65.6, 20, 1.), (22, 64.6, -35, 1.4), (28.4, 71, 60, .8)): caja(x, -.1, z, 2.2 * s, .5 * s, 1.2 * s, HU, g, tapa='placas', incl=16); curva([(x, 0, z), (x + .5, .9 * s, z + .2), (x + 1.3, 1.1 * s, z)], .12, .04, 'tripa', 6); choca(x, z, 2 * s, 1.4 * s, .7)
    # las huellas: alguien pasó antes, para el otro lado
    en('huellas'); P = [np.array(p, float) for p in ((25.4, 62.6), (23.6, 66.4), (20.6, 69.4), (19.2, 73.0), (20.4, 77.6))]; L = [a + (b - a) * t for a, b in zip(P, P[1:]) for t in np.arange(0, 1, .62 / np.linalg.norm(b - a))]
    for i, p in enumerate(L[:-1]): d = L[i + 1] - p; d /= np.linalg.norm(d); o = p + np.array((-d[1], d[0])) * .11 * (-1) ** i; bola((o[0], -.01, o[1]), (.075 + abs(d[0]) * .07, .02, .075 + abs(d[1]) * .07), '66749c', 3, 7)

def sueltas():
    """Lo que el juego pone y mueve: cada una en el origen."""
    _base[0] = 0.
    en('t_base'); tubo((0, 0, 0), (0, .28, 0), .8, .68, 'tripa', 14, '5a6874'); [caja(math.cos(g) * .74, 0, math.sin(g) * .74, .22, .36, .22, 'b0b8b8', -math.degrees(g)) for g in np.arange(6) * math.tau / 6 + .3]
    with prende(.6): tubo((0, .28, 0), (0, .3, 0), .56, .56, AZU, 14)
    en('t_tapa'); tubo((0, 2.2, 0), (0, 2.5, 0), .62, .5, 'tripa', 14, '6a7884'); [curva([(math.cos(g) * .3, 2.5, math.sin(g) * .3), (math.cos(g) * .6, 2.75, math.sin(g) * .6), (math.cos(g) * .78, 2.4, math.sin(g) * .78), (math.cos(g) * .72, .3, math.sin(g) * .72)], .05, .05, 'tripa', 5) for g in (2.4, 3.9, 5.2)]
    en('t_cables'); [curva([(math.cos(g) * .1, 2.2, math.sin(g) * .1), (math.cos(g) * .22, 1.95, math.sin(g) * .22), (.16, 1.7, .03 * k), (.11, 1.6, .015 * k)], .025, .02, '2c3238', 5) for k, g in enumerate((.6, 2.7, 4.6))]
    en('v_vidrio'); tubo((0, .3, 0), (0, 2.2, 0), .6, .6, '9ad8ec', 18, tapas=False)
    en('v_roto'); [cara([(math.cos(a) * .6, .3, math.sin(a) * .6), (math.cos(a) * .6, .3 + h, math.sin(a) * .6), (math.cos(b) * .6, .3 + h * .3, math.sin(b) * .6), (math.cos(b) * .6, .3, math.sin(b) * .6)], '9ad8ec') for k in range(16) for a, b, h in ((k / 16 * math.tau, (k + 1) / 16 * math.tau, (.2, .55, .3, .8)[k * 7 % 4]),)]
    # el ancla de un escudo: garras de hueso alrededor de una luz
    en('t_ancla'); tubo((0, 0, 0), (0, .5, 0), .72, .5, 'tripa', 12, HU); [curva([(math.cos(g) * .6, .2, math.sin(g) * .6), (math.cos(g) * .72, 1.0, math.sin(g) * .72), (math.cos(g) * .5, 1.8, math.sin(g) * .5), (math.cos(g) * .14, 2.3, math.sin(g) * .14)], .15, .05, HU if k % 2 else 'tripa', 6) for k, g in enumerate(np.arange(5) * math.tau / 5)]
    with prende(.85): bola((0, 1.2, 0), (.3, .5, .3), 'ffc060', 6, 9)
    # la bomba de los tubos
    en('t_corazon'); bola((0, .75, 0), (.55, .7, .5), 'carne', 7, 11); [curva([(math.cos(g) * .4, .8, math.sin(g) * .4), (math.cos(g) * .8, .9, math.sin(g) * .8), (math.cos(g) * .9, 0, math.sin(g) * .9)], .12, .09, 'tripa', 6) for g in (.4, 1.9, 3.3, 4.9)]; curva([(0, 1.3, 0), (.1, 1.8, 0), (-.1, 2.2, .1)], .16, .06, 'tripa', 7)
    with prende(.8): [bola((math.cos(g) * .42, y, math.sin(g) * .4), .13, AZU, 4, 7) for g, y in ((.8, .9), (2.4, .6), (4.2, .95), (5.6, .5))]
    # el nido: la boca de donde salen
    en('t_nido'); bola((0, .5, 0), (1.15, .8, 1.05), 'carne', 7, 13); [curva([(math.cos(g) * .95, .3, math.sin(g) * .9), (math.cos(g) * 1.1, 1.0, math.sin(g) * 1.0), (math.cos(g) * .62, 1.75, math.sin(g) * .6)], .16, .04, HU, 6) for g in np.arange(7) * math.tau / 7]
    with prende(.8): bola((0, 1.05, 0), (.62, .35, .6), 'ff9a38', 5, 11)
    # el conducto: una columna de luz trenzada
    en('t_conducto'); [curva([(math.cos(w + y * 1.6) * .3, y, math.sin(w + y * 1.6) * .3) for y in np.linspace(0, 2.7, 9)], .13, .13, 'tripa', 6) for w in (0, 2.1, 4.2)]; tubo((0, 0, 0), (0, .35, 0), .62, .5, HU, 10)
    with prende(.85): tubo((0, .3, 0), (0, 2.7, 0), .2, .2, 'ffc060', 8)
    # el ojo del núcleo
    en('t_ojo'); [curva([(math.cos(g) * 1.5, .1, math.sin(g) * 1.5), (math.cos(g) * 1.75, 1.2, math.sin(g) * 1.75), (math.cos(g) * 1.2, 2.5, math.sin(g) * 1.2), (math.cos(g) * .3, 3.1, math.sin(g) * .3)], .26, .08, HU if k % 2 else 'tripa', 7) for k, g in enumerate(np.arange(9) * math.tau / 9)]; bola((0, 1.35, 0), (1.25, 1.25, 1.25), 'carne', 9, 15)
    with prende(.9): bola((.45, 1.35, .45), (.86, .86, .86), 'ffb24c', 8, 13)
    en('t_parpado'); bola((.52, 1.35, .52), (.95, .95, .95), 'carne', 8, 13)
    # la losa que copia, con sus garras, y los discos que la aflojan
    en('t_huso'); tubo((0, 0, 0), (0, .34, 0), 1.1, .92, 'tripa', 14, HU); [curva([(math.cos(g) * .95, .2, math.sin(g) * .95), (math.cos(g) * 1.12, 1.1, math.sin(g) * 1.12), (math.cos(g) * .7, 2.0, math.sin(g) * .7)], .14, .05, HU, 6) for g in (.2, 1.4, 2.9, 4.0, 5.4)]
    with prende(.8): tubo((0, .34, 0), (0, .40, 0), .74, .74, AZU, 14)
    en('t_losa'); caja(0, .4, 0, 1.25, 2.7, .30, '1c2430', 45); caja(0, .55, 0, .92, 2.35, .37, '40566e', 45)
    with prende(.6): caja(0, .7, 0, .07, 1.95, .41, AZU, 45)
    en('t_disco'); tubo((0, 0, 0), (0, .05, 0), 1.0, .96, OX, 18, HU)
    with prende(.85): tubo((0, .05, 0), (0, .065, 0), .74, .74, AZU, 18)
    # lo que se suelta cuando la nave se inclina
    en('t_bulto'); tubo((0, .34, -.45), (0, .34, .45), .34, .34, 'tripa', 10, HU); [tubo((0, .34, z - .04), (0, .34, z + .04), .38, .38, OX, 10) for z in (-.3, .3)]
    en('t_viga'); caja(0, 0, 0, .5, .35, 3.2, HU, tapa='placas'); [caja(0, .1, z, .6, .4, .12, OX) for z in (-1, 0, 1)]

def planta():
    K = 32; im = Image.new('L', (TX * K, TZ * K), 255); d = ImageDraw.Draw(im); [d.polygon([(x * K, z * K) for x, z in P], fill=0) for P, *_ in CUARTOS.values()]; [d.rectangle(((x - .35) * K, (z - 1) * K, (x + .35) * K, (z + 1) * K), fill=0) for _, x, z, *_ in ESCLUSAS]
    m = np.array(im) > 0; al = np.zeros(m.shape); c = lambda v: int(round(v * K)); y, x = np.mgrid[:TZ * K, :TX * K] / K
    for x0, z0, x1, z1, h in CHOCA: s = al[max(0, c(z0)):c(z1), max(0, c(x0)):c(x1)]; np.maximum(s, h, out=s)
    for cx, cz, r, h in DISCOS + [(*p, r, 1.) for n, r in (('anclas', .7), ('corazones', .7), ('nidos', 1.1), ('conductos', .6)) for p in LUG[n]] + [(*LUG[n], 1.6, 1.) for n in ('ojoj', 'ojot')]: al[np.hypot(x - cx, y - cz) < r] = np.maximum(al[np.hypot(x - cx, y - cz) < r], h)
    e = lambda q: ndimage.distance_transform_edt(~q) / K; ve, pisa = e(m), e(m | (al > .1)); r = np.stack([np.clip(ve / 2, 0, 1), np.clip(al / 2.6, 0, 1), np.clip(pisa, 0, 1)], -1)[1::2, 1::2]; Image.fromarray((r * 255).round().astype('u1')).save(f'{RAIZ}/arte/planta.png')

bpy.ops.wm.read_factory_settings(use_empty=True); paredes(); cosas(); sueltas(); planta(); arte.guarda()
for n, L in PIEZAS.items(): objeto(n, L)
exporta('nave'); json.dump({'cuartos': {k: v[0] for k, v in CUARTOS.items()}, 'muros': MUROS, 'puertas': PUERTAS, 'luces': LUCES, 'tubos': TUBOS, 'lugares': LUG}, open(f'{RAIZ}/datos/nave.json', 'w')); print(len(LUCES), 'luces')
