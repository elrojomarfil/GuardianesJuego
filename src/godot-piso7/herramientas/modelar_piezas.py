"""Las piezas en primera persona, modeladas enteras en Blender: paredes, muebles y cosas que se agarran. Cada una tiene su archivo
(pieza_*.py). Escribe datos/piezas.malla.bin, piezas.grupos.json, piezas.json (dónde está cada cosa, para tocarla) y
arte/atlas-piezas.png; deja modelos/piezas.blend. Con «casas» hace las del valle (la del Tomero, la de los vecinos, el galpón y la cabina de la avioneta): datos/casas.*.
   Con «farmacia», la del Hospital Central (Cap. 5): datos/farmacia.*.
   python herramientas/modelar_piezas.py [casas|farmacia]   (con bpy instalado; MUESTRAS=64 para la luz final)
Mismas medidas que el piso, pero acá 1 metro son unos 65 píxeles y la cámara está adentro, en z = -400."""
import importlib, json, math, os, sys
import bpy, bmesh
import numpy as np
from PIL import Image
from mathutils import Vector, noise, Matrix
from comun import *
LUZ = {'josefa': (.62, .62, 1.), 'ramirez': (.6, .66, 1.), 'hernan': (.58, .66, 1.), 'espe': (.62, .64, 1.), 'tomero': (.58, .68, 1.), 'vecino': (.58, .68, 1.), 'galpon': (.58, .68, 1.), 'cabina': (.58, .68, 1.), 'farmacia': (.6, .72, 1.)} # qué piezas hay, y el color de su luna
CASAS = ['tomero', 'vecino', 'galpon', 'cabina']; NOMBRE = next((n for n in ('casas', 'farmacia') if n in sys.argv), 'piezas'); CUALES = CASAS if NOMBRE == 'casas' else ['farmacia'] if NOMBRE == 'farmacia' else [p for p in LUZ if p not in (*CASAS, 'farmacia')]
MUESTRAS = int(os.environ.get('MUESTRAS', 24)); LADO = 2048; T = .65 # texeles por píxel del juego: en el fondo quedan del tamaño de la pantalla
ATLAS.update(im=np.zeros((LADO, LADO, 4), np.uint8), lado=LADO, y0=1500); A = ATLAS['im']; r = np.random.default_rng(3)
XP, ZP, ZA, TE = 192., 240., -190., -8. # media pieza de ancho, la pared del fondo, hasta dónde sigue hacia la cámara, y el techo

# ---------- texturas pintadas ----------
cur = [1, 1, 0]
def pinta(n, im):
    """Guarda un dibujo en el atlas, con un texel de borde repetido."""
    im = np.asarray(im); h, w = im.shape[:2]
    if im.shape[2] == 3: im = np.dstack([im, np.full((h, w), 255)])
    if cur[0] + w + 2 > LADO: cur[0] = 1; cur[1] += cur[2] + 2; cur[2] = 0
    x, y = cur[0] + 1, cur[1] + 1; A[y - 1:y + h + 1, x - 1:x + w + 1] = np.pad(np.clip(im, 0, 255), ((1, 1), (1, 1), (0, 0)), 'edge').astype(np.uint8); cur[0] += w + 3; cur[2] = max(cur[2], h + 1); PAR[n] = (x, y); TAM[n] = (w, h); assert cur[1] + h < 1496, n
TAM = {}
def liso(w, h, c, f=.06, veta=0.):
    n = 1 + (r.random((h, w)) < .07) * -f + (r.random((h, w)) > .95) * f + (np.repeat(r.random((h, 1)), w, 1) - .5) * veta; return np.array(c, float)[None, None] * n[..., None]
def tablas(w, h, c, alto=9):
    im = liso(w, h, c, .1); j = 0
    for y in range(0, h, alto):
        x = -int(r.integers(0, 30))
        while x < w: l = int(r.integers(34, 70)); im[y:y + alto, max(0, x):max(0, x + l)] *= r.uniform(.82, 1.12); im[y:y + alto, max(0, min(w - 1, x))] *= .55; x += l
        im[y:y + 1] *= .55
        for _ in range(w // 9): a = int(r.integers(0, w - 6)); im[min(h - 1, y + int(r.integers(2, alto))), a:a + int(r.integers(2, 7))] *= .86
    return im
def pared_pinta(n, w, h, c, zoc, manchas):
    im = liso(w, h, c, .045); Y = np.arange(h)[:, None, None]; im *= 1 - .16 * (Y / h) ** 3
    for _ in range(manchas): # humedad y cascaritas
        x, y, a = r.integers(0, w), r.integers(0, h), r.uniform(3, 14); yy, xx = np.mgrid[0:h, 0:w]; d = np.hypot((xx - x) / 1.6, yy - y) + r.random((h, w)) * 3; im[d < a] *= r.uniform(.9, .96)
    im[h - 8:] = liso(w, 8, zoc, .08); im[h - 8] *= 1.35; im[h - 9] *= .7; pinta(n, im)
WB, WL, HP = int(2 * XP * T), int((ZP - ZA) * T), int((F - TE) * T)
for k, pa, zo, pi, te, m in (('j', (136, 118, 160), (92, 70, 60), (140, 96, 64), (150, 140, 165), 3), ('v', (170, 154, 122), (90, 70, 50), (112, 86, 62), (150, 142, 124), 16)):
    pared_pinta(k + '-fondo', WB, HP, pa, zo, m); pared_pinta(k + '-lado', WL, HP, pa, zo, m); pinta(k + '-piso', tablas(WB, WL, pi)); pinta(k + '-techo', liso(WB, WL, te, .05))
def edificios(w, h, base, amb, luces, prob, sem, cx=1.):
    """Una fila de edificios: (apagados, solo las ventanas prendidas)."""
    q = np.random.default_rng(sem); ap = np.zeros((h, w, 4)); en = np.zeros((h, w, 4)); x = -3
    while x < w:
        b = int(q.integers(13, 27)); a = int(q.uniform(*base) * h * cx); c = np.array(amb) * q.uniform(.75, 1.3); y0 = h - a; X = slice(max(0, x), x + b); ap[y0:, X] = [*c, 255]; ap[y0:y0 + 1, X] = [*(c * 1.7), 255]; ap[y0:, max(0, x):max(0, x) + 1, :3] *= 1.5
        if q.random() < .5: t = x + b // 2; ap[max(0, y0 - int(q.integers(4, 9))):y0, max(0, t):max(0, t) + 1] = [*(c * 1.2), 255]
        if q.random() < .4: ap[max(0, y0 - 3):y0, max(0, x + 3):x + 8] = [*(c * .9), 255] # el tanque de agua
        for yy in range(y0 + 3, h - 1, 3):
            for xx in range(x + 2, x + b - 2, 3):
                if 0 <= xx < w - 1:
                    ap[yy, xx:xx + 2, :3] = c * .55
                    if q.random() < prob: en[yy, xx:xx + 2] = [*(np.array(luces[int(q.integers(0, len(luces)))]) * q.uniform(.55, 1)), 255]
        x += b + int(q.integers(-1, 3))
    return ap, en
VIVAS = [(255, 214, 130), (255, 190, 100), (250, 236, 190), (150, 190, 255), (255, 214, 130), (255, 130, 170)]
for i, (w, h, ba, am, p, s) in enumerate(((230, 100, (.45, .8), (34, 32, 66), .42, 5), (210, 96, (.35, .72), (26, 25, 52), .4, 9), (190, 84, (.18, .5), (19, 19, 40), .38, 14))): ap, en = edificios(w, h, ba, am, VIVAS, p, s); pinta(f'ciudad{i}', ap); pinta(f'ciudad{i}-luz', en)
ap, _ = edificios(150, 60, (.2, .6), (16, 16, 27), VIVAS, 0, 21); pinta('barrio', ap)
def cielo(w, h, a, b):
    Y = np.linspace(0, 1, h)[:, None, None]; im = np.array(a, float) * (1 - Y) + np.array(b, float) * Y; im = np.repeat(im, w, 1); im = np.floor(im / 5 + (np.indices((h, w)).sum(0) % 2 * .5)[..., None]) * 5
    for _ in range(w * h // 170): im[int(r.integers(0, h * .75)), int(r.integers(0, w))] = np.array((210, 220, 255)) * r.uniform(.35, 1)
    return im
c = cielo(230, 130, (14, 14, 44), (62, 44, 92)); yy, xx = np.mgrid[0:130, 0:230]; d = np.hypot(xx - 140, yy - 49); c = c + np.clip(1 - d / 26, 0, 1)[..., None] ** 2 * np.array((90, 90, 120)); c[d < 7] = (236, 236, 226); c[(np.hypot(xx - 142, yy - 47) < 1.6) | (np.hypot(xx - 138, yy - 51) < 2.2)] = (206, 206, 204); pinta('cielo-j', c)
c = cielo(160, 110, (9, 11, 28), (30, 34, 60)); al = [int(62 - abs(math.sin(i * .043)) * 26 - math.sin(i * .19) * 3 - math.sin(i * .61) * 1.6) for i in range(160)]
for i, a in enumerate(al): # la cordillera, negra, con la nieve que agarra la luna
    c[a:, i] = (18, 20, 34); n = max(0, int((56 - a) * .55)); c[a:a + n, i] = np.array((150, 164, 196)) * (.65 + .35 * ((i * 7 + a) % 3 > 0)); c[a + n:a + n + 3, i] = (60, 68, 92) if n else (18, 20, 34)
pinta('cielo-v', c)
def cuadro(n, w, h, f): im = np.zeros((h, w, 3)); f(im); pinta(n, im)
def rect(im, x, y, w, h, c): im[y:y + h, x:x + w] = c
def afiche(im): # la Vendimia
    im[:] = liso(im.shape[1], im.shape[0], (176, 52, 62), .05); yy, xx = np.mgrid[0:im.shape[0], 0:im.shape[1]]; im[np.hypot(xx - 21, yy - 20) < 10] = (232, 186, 84); im[np.hypot(xx - 21, yy - 20) < 7] = (244, 206, 112)
    for j, f in enumerate((5, 4, 3, 2, 1)):
        for i in range(f): im[np.hypot(xx - 21 - (i - (f - 1) / 2) * 5, yy - 33 - j * 4) < 2.6] = (96, 40, 92); im[np.hypot(xx - 20 - (i - (f - 1) / 2) * 5, yy - 32 - j * 4) < 1] = (150, 80, 140)
    rect(im, 5, 55, 32, 3, (240, 220, 190)); rect(im, 9, 60, 24, 2, (240, 220, 190)); im[:1] = im[-1:] = (240, 220, 190); im[:, :1] = im[:, -1:] = (240, 220, 190)
cuadro('afiche', 42, 66, afiche)
def foto(im, nieta=False):
    im[:] = (44, 34, 30); w, h = im.shape[1] - 6, im.shape[0] - 6; rect(im, 3, 3, w, h, (110, 130, 160)); rect(im, 3, 3 + h * 3 // 5, w, h - h * 3 // 5, (84, 116, 72) if nieta else (150, 120, 90))
    for x, a, c, p in ((w // 3, 16 if nieta else 14, (62, 48, 44), (196, 150, 118)), (w * 2 // 3, 10 if nieta else 12, (170, 74, 84) if nieta else (90, 60, 90), (204, 158, 126))): rect(im, 3 + x - 2, 1 + h - a + 3, 5, a - 1, c); rect(im, 3 + x - 1, h - a, 4, 4, p); rect(im, 3 + x - 1, h - a - 1, 4, 1, (60, 44, 36))
cuadro('foto', 28, 32, foto); cuadro('foto-v', 28, 34, lambda im: foto(im, True))
def planilla(im):
    im[:] = (226, 222, 208); rect(im, 3, 3, 16, 2, (60, 70, 110))
    for y in range(8, im.shape[0] - 2, 3): rect(im, 3, y, im.shape[1] - 6, 1, (150, 150, 150)); rect(im, 3, y - 1, int(r.integers(4, 9)), 1, (70, 70, 90))
    im[:, 10:11] = (170, 170, 170); rect(im, 12, 19, 9, 2, (190, 50, 40))
cuadro('planilla', 25, 34, planilla)
def reloj(im):
    im[:] = (0, 0, 0); yy, xx = np.mgrid[0:24, 0:24]; d = np.hypot(xx - 11.5, yy - 11.5); im[d < 12] = (70, 62, 54); im[d < 10.4] = (230, 226, 210)
    for a in range(12): im[int(11.5 - 8.4 * math.cos(a * math.pi / 6) + .5), int(11.5 + 8.4 * math.sin(a * math.pi / 6) + .5)] = (60, 56, 54)
    for t in np.linspace(0, 1, 20): im[int(11.5 - 5 * t * math.cos(2.78 * math.pi / 6) + .5), int(11.5 + 5 * t * math.sin(2.78 * math.pi / 6) + .5)] = (30, 30, 30); im[int(11.5 - 7.6 * t * math.cos(47 * math.pi / 30) + .5), int(11.5 + 7.6 * t * math.sin(47 * math.pi / 30) + .5)] = (30, 30, 30)
cuadro('reloj', 24, 24, reloj)
def est(im): # la pantalla de la tele: una película vieja con interferencia
    im[:] = (120, 170, 230); h, w = im.shape[:2]; im[h // 2:] = (84, 126, 196); rect(im, 8, h - 14, 9, 14, (48, 70, 120)); rect(im, 10, h - 18, 5, 5, (48, 70, 120)); im[::2] *= .86
    for _ in range(26): y, x = int(r.integers(0, h)), int(r.integers(0, w - 6)); im[y, x:x + int(r.integers(2, 7))] = (225, 240, 255)
cuadro('tele', 30, 23, est)
yy, xx = np.mgrid[0:96, 0:170]; q = liso(170, 96, (70, 60, 112), .05); ro = ((xx + yy) % 14 == 0) | ((xx - yy) % 14 == 0); q[ro] = (98, 86, 150); q[((xx + yy) % 14 == 0) & ((xx - yy) % 14 == 0)] = (150, 132, 196); q[(xx % 14 == 7) & (yy % 14 == 0)] = (206, 150, 110); pinta('acolchado', q)
for a in [('pared-marco', (150, 150, 158), 'liso', .04), ('cortina', (150, 78, 96), 'pana', .07), ('madera', (118, 86, 60), 'madera', .12), ('madera2', (146, 104, 70), 'madera', .1), ('oscura', (74, 54, 40), 'madera', .12), ('negro', (40, 40, 46), 'liso', .06), ('gris', (92, 92, 100), 'liso', .06), ('metal', (170, 160, 130), 'liso', .05), ('blanco', (222, 218, 226), 'tela', .05), ('hueso', (214, 206, 186), 'tela', .06),
          ('hoja', (66, 128, 72), 'hoja'), ('hoja2', (88, 146, 78), 'hoja'), ('barro', (168, 96, 66), 'liso', .06), ('soga', (178, 158, 126), 'tela', .12), ('rojo', (176, 60, 44), 'liso', .05), ('azul', (62, 92, 146), 'tela', .1), ('verde', (74, 128, 84), 'liso', .08), ('mostaza', (206, 170, 88), 'liso', .08), ('violeta', (116, 78, 132), 'liso', .08), ('crema', (206, 196, 176), 'liso', .06),
          ('alfombra', (150, 84, 92), 'tela', .14), ('cuero', (92, 62, 42), 'liso', .12), ('acero', (56, 56, 64), 'liso', .06), ('laton', (214, 176, 84), 'liso', .05), ('verdes', (58, 120, 62), 'hoja', .2), ('pantalla', (238, 214, 170), 'tela', .05), ('luz', (255, 232, 180), 'liso', .02), ('foquito', (255, 206, 130), 'liso', .02), ('brote', (90, 230, 134), 'liso', .1), ('sabana', (176, 172, 160), 'tela', .07), ('frazada', (112, 108, 146), 'manta', .1), ('persiana', (112, 114, 122), 'liso', .04)]: parche(*a)

# ---------- armado: cada cosa cae en una pieza y en un grupo ----------
GR, COSAS = {}, {}
EN = ['', 'fijo', None]
def pone(o, emite=0., brillo=None):
    o['emite'] = emite; o['pieza'], o['grupo'], o['cosa'] = EN[0], EN[1], EN[2] or ''
    if brillo is not None: o['brillo'] = brillo
    return o
def obj(n, bm, tela, **k): e = k.pop('emite', 0.); k.setdefault('esc', T); return pone(objeto(n, bm, tela, **k), e)
class en:
    """with en(grupo, cosa): todo lo que se modela adentro va a ese grupo (se prende o se saca) y a esa cosa (se toca)."""
    def __init__(s, grupo=None, cosa=None): s.n = [grupo, cosa]
    def __enter__(s): s.a = EN[1:]; EN[1] = s.n[0] or EN[1]; EN[2] = s.n[1] or EN[2]
    def __exit__(s, *a): EN[1:] = s.a
def plano(n, o, u, v, tex, paso=9., emite=0., uv=(0, 0, 1, 1), relieve=.5):
    """Un paño (esquina y dos lados, en medidas del juego) con su dibujo, partido en cuadraditos para que guarde la luz calculada."""
    o, u, v = (np.array(q, float) for q in (o, u, v)); N, M = [1 if emite else max(1, round(np.linalg.norm(q) / paso)) for q in (u, v)]; bm = bmesh.new(); V = [[bm.verts.new(B(*(o + u * i / N + v * j / M))) for i in range(N + 1)] for j in range(M + 1)]; w, h = TAM[tex]; x0, y0 = PAR[tex]; d = {}
    for j in range(M + 1):
        for i in range(N + 1): d[tuple(round(a, 2) for a in V[j][i].co)] = (x0 + (uv[0] + (uv[2] - uv[0]) * i / N) * w, y0 + (uv[1] + (uv[3] - uv[1]) * j / M) * h)
    for j in range(M):
        for i in range(N): bm.faces.new((V[j][i], V[j + 1][i], V[j + 1][i + 1], V[j][i + 1]))
    return obj(n, bm, tex, relieve=relieve, suave='hoja', emite=emite, uv=lambda x, y, z, nn: d[tuple(round(a, 2) for a in (x, z, F - y))])
def cascara(k, ven):
    """El cuarto con el hueco de la ventana."""
    x0, y0, x1, y1 = ven; H = F - TE; f = lambda x, y: ((x + XP) / (2 * XP), (y - TE) / H)
    for i, (a, b, c, d) in enumerate(((-XP, TE, x0, F), (x1, TE, XP, F), (x0, TE, x1, y0), (x0, y1, x1, F))): plano(f'{k}-fondo{i}', (a, b, ZP), (c - a, 0, 0), (0, d - b, 0), k + '-fondo', uv=(*f(a, b), *f(c, d)))
    L = ZP - ZA; plano(k + '-izq', (-XP, TE, ZA), (0, 0, L), (0, H, 0), k + '-lado', 12); plano(k + '-der', (XP, TE, ZP), (0, 0, -L), (0, H, 0), k + '-lado', 12); plano(k + '-piso', (-XP, F, ZP), (2 * XP, 0, 0), (0, 0, -L), k + '-piso', 10); plano(k + '-techo', (-XP, TE, ZA), (2 * XP, 0, 0), (0, 0, L), k + '-techo', 14)
    for a, b, c, d in ((x0, y0, x0, y1), (x1, y0, x1, y1), (x0, y0, x1, y0), (x0, y1, x1, y1)): obj('alfeizar', blanda(min(a, c) - (1 if a == c else 0), max(a, c) + (1 if a == c else 0), min(b, d) - (0 if a == c else 1), max(b, d) + (0 if a == c else 1), ZP, ZP + 14, .3, 9), 'blanco')
def caja(n, x0, x1, y0, y1, z0, z1, t, rr=.8, paso=7, **k): return obj(n, blanda(x0, x1, y0, y1, z0, z1, rr, paso), t, **k)
def ventana(x0, y0, x1, y1, m=4.5):
    z0, z1 = ZP - 3, ZP + 2
    caja('marco', x0 - m, x1 + m, y0 - m, y0, z0, z1, 'pared-marco'); caja('marco', x0 - m, x1 + m, y1, y1 + m, z0 - 3, z1, 'pared-marco'); caja('marco', x0 - m, x0, y0, y1, z0, z1, 'pared-marco'); caja('marco', x1, x1 + m, y0, y1, z0, z1, 'pared-marco'); c = (x0 + x1) / 2; caja('marco', c - 2.2, c + 2.2, y0, y1, z0 + 1, z1, 'pared-marco')
def cortina(n, x, w, y0, y1, sem, tela='cortina'):
    bm = bmesh.new(); N, M = 40, 30; V = []
    for j in range(M + 1):
        t = j / M; fila = []
        for i in range(N + 1): s = i / N; a = 2.6 + 2.6 * t; o = noise.noise(Vector((s * 3 + sem, t * 1.4, 2.))) * 2.4 * t; fila.append(bm.verts.new(B(x + s * w + o * 1.6 + math.sin(t * 3) * 2, y0 + t * (y1 - y0) + noise.noise(Vector((s * 5, sem, 0))) * 2 * t, ZP - 13 - a * math.sin(s * math.pi * 9 + o) - t * 2)))
        V.append(fila)
    for j in range(M):
        for i in range(N): bm.faces.new((V[j][i], V[j][i + 1], V[j + 1][i + 1], V[j + 1][i]))
    obj(n, bm, tela, relieve=.3)
def gira(n0, x, z, g):
    """Gira alrededor de (x, z) todo lo modelado desde la posición n0 de OBJ."""
    m = Matrix.Translation(B(x, F, z)) @ Matrix.Rotation(g, 4, 'Z') @ Matrix.Translation(-B(x, F, z))
    for o in OBJ[n0:]: o.data.transform(m)
def colcha(n, x0, x1, y, z0, z1, cae, tela, sem, arr=1.2, uv=None):
    """Un paño apoyado con los bordes que caen y se arrugan."""
    bm = bmesh.new(); N, M = 60, 34; V = []
    for j in range(M + 1):
        for_ = []
        for i in range(N + 1):
            a, b = -cae + (x1 - x0 + 2 * cae) * i / N, -cae + (z1 - z0 + 2 * cae) * j / M; dx, dz = max(0, -a, a - (x1 - x0)), max(0, -b, b - (z1 - z0)); d = max(dx, dz); px, pz = x0 + min(max(a, 0), x1 - x0), z0 + min(max(b, 0), z1 - z0); q = Vector((a * .05, b * .05, sem))
            s = math.copysign(1, a - 1); w = noise.noise(q * 2.4) * min(1, d / 8) * 4; px += (s if dx > 0 else 0) * (1.6 + w) * min(1, dx / 5 if dx else 0); pz += (math.copysign(1, b - 1) if dz > 0 else 0) * (1.6 + w) * min(1, dz / 5 if dz else 0)
            for_.append(bm.verts.new(B(px, y + d * .97 - (1 if not d else 0) * arr * (noise.noise(q) + .55 * noise.noise(q * 3.1)), pz)))
        V.append(for_)
    for j in range(M):
        for i in range(N): bm.faces.new((V[j][i], V[j][i + 1], V[j + 1][i + 1], V[j + 1][i]))
    t = (x1 - x0 + 2 * cae, z1 - z0 + 2 * cae); return obj(n, bm, tela, relieve=.5, uv=uv and (lambda x, yy, z, nn: uv(x, yy, z)))
def cajonera(n, x0, x1, y0, z0, z1, cajones, t='madera', t2='madera2'):
    caja(n, x0, x1, y0 + 2.4, F - 4, z0 + 1.5, z1, t); caja(n, x0 - 1.6, x1 + 1.6, y0, y0 + 2.8, z0 - 1.6, z1, t, 1.1); h = (F - 7 - y0 - 4) / cajones
    for i in range(cajones): a = y0 + 4.4 + i * h; caja(n, x0 + 2.4, x1 - 2.4, a, a + h - 1.8, z0 - .6, z0 + 2, t2, .9); caja(n, (x0 + x1) / 2 - 4.5, (x0 + x1) / 2 + 4.5, a + h * .36, a + h * .36 + 2, z0 - 2.6, z0 - .4, 'metal', .7)
    for x in (x0 + 3, x1 - 3):
        for z in (z0 + 4, z1 - 4): caja(n, x - 1.4, x + 1.4, F - 5, F, z - 1.4, z + 1.4, t, .5)

# ---------- las piezas, una por archivo ----------
PZ = {}
for p in CUALES: EN[:] = [p, 'fijo', None]; PZ[p] = importlib.import_module('pieza_' + p)

# ---------- la luz: rincones y rebote de la luna, guardados en cada vértice ----------
bpy.context.view_layer.update(); Image.fromarray(A).save(f'{D}/arte/atlas-{NOMBRE}.png'); im = bpy.data.images.load(f'{D}/arte/atlas-{NOMBRE}.png')
mat = bpy.data.materials.new('atlas'); mat.use_nodes = True; nt = mat.node_tree; nt.nodes.clear(); N = lambda t: nt.nodes.new('ShaderNode' + t)
sal, dif, tr, mx, tx, um = N('OutputMaterial'), N('BsdfDiffuse'), N('BsdfTransparent'), N('MixShader'), N('TexImage'), N('UVMap'); um.uv_map = 'atlas'; tx.image = im; tx.interpolation = 'Closest'
for a, b in ((um.outputs[0], tx.inputs[0]), (tx.outputs[0], dif.inputs[0]), (tx.outputs[1], mx.inputs[0]), (tr.outputs[0], mx.inputs[1]), (dif.outputs[0], mx.inputs[2]), (mx.outputs[0], sal.inputs[0])): nt.links.new(a, b)
for o in OBJ: o.data.materials.clear(); o.data.materials.append(mat); c = o.data.color_attributes.new('luz', 'FLOAT_COLOR', 'POINT'); o.data.color_attributes.active_color = c
bpy.ops.wm.save_as_mainfile(filepath=f'{D}/modelos/{NOMBRE}.blend', compress=True, copy=True)
E.render.engine = 'CYCLES'; cy = E.cycles; cy.device = 'CPU'; cy.samples = MUESTRAS; cy.max_bounces = 4; cy.use_denoising = False; w = bpy.data.worlds.new('w'); E.world = w; w.light_settings.distance = 60; cy.sample_clamp_indirect = 4; b = E.render.bake; b.target = 'VERTEX_COLORS'
LUNA = {p: (m.VENTANA, LUZ[p]) for p, m in PZ.items()}; cod = lambda c: np.sqrt(np.clip(c, 0, 1)); sale, gr, i, sitio = [], [], 0, {}
for pz in LUNA:
    mios = [o for o in OBJ if o['pieza'] == pz]; (x0, y0, x1, y1), col = LUNA[pz]; cx, cy2 = (x0 + x1) / 2, (y0 + y1) / 2; k = (F - cy2) / 80; l = bpy.data.lights.new('luna', 'AREA'); l.shape = 'RECTANGLE'; l.size, l.size_y = x1 - x0, (y1 - y0) * 1.8; l.energy = .3 * math.pi * (x1 - x0) * (y1 - y0); l.color = col; lo = bpy.data.objects.new('luna', l); lo.location = B(cx - 34 * k, F - 3, ZP - 150 * k); lo.rotation_euler = (math.pi, 0, 0); E.collection.objects.link(lo)
    bpy.context.view_layer.update()
    for o in OBJ: o.hide_render = o['pieza'] != pz or o['grupo'] != 'fijo'
    for o in mios:
        if o['cosa']: v = np.array([p.co[:] for p in o.data.vertices]); q = [v[:, 0].min(), F - v[:, 2].max(), v[:, 0].max(), F - v[:, 2].min(), v[:, 1].min(), v[:, 1].max()]; s = sitio.setdefault(o['cosa'], q); sitio[o['cosa']] = [min(s[0], q[0]), min(s[1], q[1]), max(s[2], q[2]), max(s[3], q[3]), min(s[4], q[4]), max(s[5], q[5])]
    def hornea(o, tipo, **k):
        bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active = o; bpy.ops.object.bake(type=tipo, **k); a = np.empty(len(o.data.vertices) * 4, 'f'); o.data.color_attributes['luz'].data.foreach_get('color', a); return a.reshape(-1, 4)[:, :3].copy()
    grupos = {}
    for o in mios: grupos.setdefault(o['grupo'], []).append(o)
    for g, lista in grupos.items():
        dat = [(o['emite'], o['brillo'], o['relieve'], len(o.data.vertices)) for o in lista]; M = np.repeat(np.array([d[:3] for d in dat], 'f'), [d[3] for d in dat], 0)
        bpy.ops.object.select_all(action='DESELECT')
        for o in lista: o.hide_render = False; o.select_set(True)
        bpy.context.view_layer.objects.active = lista[0]
        if len(lista) > 1: bpy.ops.object.join()
        o = lista[0]; me = o.data; me.color_attributes.active_color = me.color_attributes['luz']
        if M[:, 0].min() > 0: vl = np.tile(np.array([0, 0, 0, 1.], 'f'), (len(M), 1))
        else: ao = hornea(o, 'AO')[:, :1]; vl = np.concatenate([cod(hornea(o, 'DIFFUSE', pass_filter={'DIRECT', 'INDIRECT'})), np.clip(ao, 0, 1)], 1)
        hj = (M[:, 1] > .1) & (M[:, 1] < .2); vl[hj, 3] = .45 + .55 * vl[hj, 3]; o.hide_render = g != 'fijo'
        me.calc_loop_triangles(); uv = me.uv_layers['atlas'].data; f = []
        for t in me.loop_triangles:
            for li in t.loops: vi = me.loops[li].vertex_index; v = me.vertices[vi]; n = v.normal if t.use_smooth else t.normal; u = uv[li].uv; f.append((v.co.x, F - v.co.z, v.co.y, u.x * LADO, (1 - u.y) * LADO, n.x, -n.z, n.y, M[vi, 0], M[vi, 1] if M[vi, 0] == 0 else 0, 0 if M[vi, 0] else 1, M[vi, 2] if M[vi, 0] == 0 else 0, 0, 0, *vl[vi]))
        f = np.array(f, '<f4'); sale.append(f); gr.append({'i': i, 'n': len(f), 'hx': 0, 'hz': 0, 'vel': 5, 'tipo': g, 'pieza': pz}); i += len(f); print(pz, g, len(f) // 3, 'triángulos, rebote', vl[:, :3].max().round(2), 'abierto', vl[:, 3].mean().round(2))
    bpy.data.objects.remove(lo)
    for o in list(E.objects):
        if o.type == 'MESH' and o.name and o.get('pieza') == pz: bpy.data.objects.remove(o)
    OBJ[:] = [o for o in E.objects if o.type == 'MESH']
np.concatenate(sale).tofile(f'{D}/datos/{NOMBRE}.malla.bin'); json.dump({'ancho': 18, 'luz': [1, 1], 'grupos': gr}, open(f'{D}/datos/{NOMBRE}.grupos.json', 'w'))
json.dump({k: [round(float(a), 1) for a in v] for k, v in sitio.items()}, open(f'{D}/datos/{NOMBRE}.json', 'w'), indent=1); print('triángulos', i // 3)
