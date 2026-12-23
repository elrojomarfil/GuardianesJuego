"""Las piezas en primera persona (la de Josefa y la de Ramírez; la de Hernán y la de Espe están en pieza_hernan.py y pieza_espe.py), modeladas enteras en Blender: paredes, muebles, cosas que
se agarran y la Ciudad detrás de la ventana, en tres filas de edificios que se apagan de a una. Escribe datos/piezas.malla.bin,
piezas.grupos.json, piezas.json (dónde está cada cosa, para tocarla) y arte/atlas-piezas.png; deja modelos/piezas.blend.
   python herramientas/modelar_piezas.py   (con bpy instalado; MUESTRAS=64 para la luz final)
Mismas medidas que el piso, pero acá 1 metro son unos 65 píxeles y la cámara está adentro, en z = -400."""
import json, math, os
import bpy, bmesh
import numpy as np
from PIL import Image
from mathutils import Vector, noise, Matrix
from comun import *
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
class pieza: J, V, H, S = 'josefa', 'ramirez', 'hernan', 'espe'
EN = [pieza.J, 'fijo', None]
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

# ---------- la pieza de Josefa ----------
VJ = (-108., 14., 66., 132.); cascara('j', VJ)
with en(cosa='pzVentana'): ventana(*VJ)
plano('cielo', (-250, -130, 760), (510, 0, 0), (0, 290, 0), 'cielo-j', emite=.62)
for i, (z, x, w, y1, h) in enumerate(((640, -215, 440, 190, 190), (520, -200, 405, 184, 172), (410, -170, 340, 182, 150))):
    plano(f'ciudad{i}', (x, y1 - h, z), (w, 0, 0), (0, h, 0), f'ciudad{i}', emite=.6)
    with en(f'ciudad{i}'): plano(f'ciudad{i}-luz', (x, y1 - h, z - 1), (w, 0, 0), (0, h, 0), f'ciudad{i}-luz', emite=1.5)
cortina('cortina-izq', -142, 34, 2, 170, 1.); cortina('cortina-der', 70, 30, 2, 170, 5.)
obj('barral', tubo([B(x, 3, ZP - 13) for x in np.linspace(-150, 108, 12)], 1.3, 6), 'metal', relieve=0)
# la cama, en primer plano
def acolchado(x0, z1, y): return lambda x, yy, z: (PAR['acolchado'][0] + min(max((x - x0) * T, 0), 169), PAR['acolchado'][1] + min(max((z1 - z + max(0, yy - y)) * T, 0), 95))
with en(cosa='pzCama'):
    caja('cama', -140, 112, F - 18, F - 6, -150, -70, 'madera', 1.5); caja('cabecera', 112, 118, 144, F, -154, -66, 'madera2', 2.2, 5); caja('piecera', -146, -140, 146, F, -154, -66, 'madera2', 2, 5)
    obj('colchon', blanda(-139, 111, 160, F - 16, -149, -71, 4, 8, .6, .4, 2), 'blanco')
    colcha('acolchado', -139, 62, 157.5, -150, -70, 17, 'acolchado', 3., 1.5, acolchado(-157, -53, 157.5))
    obj('sabana', blanda(50, 76, 155.4, 160.5, -151.5, -68.5, 2.4, 2.6, .5, .9, 7), 'blanco')
    obj('almohada', blanda(74, 109, 147.5, 159, -136, -84, 5, 2.8, 3.2, .9, 4), 'blanco')
# la mesa de luz, el velador y el celular
with en(cosa='pzCajon'): cajonera('mesa-de-luz', 132, 184, 142, -12, 32, 2, 'madera2', 'madera')
with en(cosa='pzVelador'):
    obj('velador-pie', torno(160, 12, [(0, 142), (8, 142), (8.4, 140.6), (6, 139), (2.2, 138), (3.6, 133), (4.2, 129.5), (3, 126), (1.2, 124), (1.2, 118), (0, 118)], 16), 'barro')
    obj('velador-pantalla', torno(160, 12, [(13.5, 122), (8.6, 101)], 20), 'pantalla', relieve=.3)
    with en('velador'): obj('velador-prendido', torno(160, 12, [(13.7, 122.1), (8.8, 100.9)], 20), 'luz', emite=1.15); obj('velador-foco', torno(160, 12, [(0, 119), (4, 116), (4.4, 112), (0, 108)], 10), 'luz', emite=2.4)
with en(cosa='pzCelu'): caja('celular', 137, 150, 140.4, 142, -6, 1, 'negro', .5, 9)
caja('libro', 170, 182, 139.4, 142, -6, 12, 'verde', .4, 9); caja('libro', 171, 181.5, 137.2, 139.4, -5, 10, 'mostaza', .4, 9)
# la tele de tubo, en su cómoda, girada para verla desde la cama
n0 = len(OBJ); cajonera('comoda', -188, -122, 136, 96, 134, 2)
with en(cosa='pzTele'):
    obj('tele', blanda(-181, -131, 96, 133, 98, 112, 3, 4, .3), 'negro'); obj('tele-atras', blanda(-174, -138, 99, 131, 110, 131, 5, 5), 'negro'); caja('tele-borde', -178.5, -143, 98.6, 130.4, 96.6, 99, 'gris', 1.4, 5); caja('tele-pie', -172, -140, 132.6, 136.2, 100, 124, 'gris', .8)
    for y in (104, 111): obj('perilla', torno(0, 0, [(0, F), (2.1, F), (1.8, F - 2), (0, F - 2)], 10), 'metal').data.transform(Matrix.Translation(B(-137, y, 98.4)) @ Matrix.Rotation(math.pi / 2, 4, 'X'))
    for i in range(4): caja('parlante', -140.4, -133.6, 117 + i * 2.6, 118.2 + i * 2.6, 97.3, 98.6, 'gris', .3)
    plano('pantalla-apagada', (-176, 101, 96.4), (30.6, 0, 0), (0, 27, 0), 'tele', emite=.05)
    with en('tele'): plano('pantalla-prendida', (-176, 101, 96.2), (30.6, 0, 0), (0, 27, 0), 'tele', emite=1.25)
    for a, b in ((-168, -186), (-150, -134)): obj('antena', tubo([B(-159, 97, 116), B(a, 84, 118), B(b, 68, 120)], .55), 'metal', relieve=0)
gira(n0, -155, 115, -.34)
# las paredes: la foto, el afiche, la biblioteca y las lucecitas
with en(cosa='pzFoto'): caja('marco-foto', -181, -149, 26, 64, ZP - 3, ZP, 'oscura', .6); plano('foto', (-178, 29, ZP - 3.4), (26, 0, 0), (0, 32, 0), 'foto', 30)
plano('afiche', (-XP + .8, 6, 128), (0, 0, 52), (0, 82, 0), 'afiche', 20)
with en(cosa='pzBiblio'):
    a, b, c, z = 112, 188, 12, ZP - 34
    for x in (a, b - 3): caja('biblioteca', x, x + 3, c, F, z, ZP, 'oscura', .6, 12)
    caja('biblioteca', a, b, c, F, ZP - 2, ZP, 'oscura', .5, 16)
    for i in range(6): y = c + (F - 6 - c) * i / 5; caja('estante', a + 2, b - 2, y, y + 3, z + .6, ZP - 1, 'madera', .5, 12)
    for i in range(5):
        y = c + (F - 6 - c) * (i + 1) / 5; x = a + 5 + r.uniform(0, 2)
        while x < b - 9:
            w, h = r.uniform(2.6, 6), r.uniform(17, 27); t = ['rojo', 'azul', 'mostaza', 'verde', 'crema', 'violeta'][int(r.integers(0, 6))]; g = r.uniform(.16, .3) if r.random() < .1 else 0; k = len(OBJ); caja('libro', x, x + w, y - h, y, z + 5 + r.uniform(0, 5), ZP - 7, t, .45, 12)
            if g: OBJ[k].data.transform(Matrix.Translation(B(x, y, 0)) @ Matrix.Rotation(-g, 4, 'Y') @ Matrix.Translation(-B(x, y, 0))); x += h * math.sin(g)
            x += w + .35 + (r.uniform(5, 12) if r.random() < .13 else 0)
with en(cosa='pzGuirnalda'):
    P = [B(-124 + 206 * t, 3 + 6 * abs(math.sin(t * math.pi * 4)), ZP - 20) for t in np.linspace(0, 1, 60)]; obj('cable', tubo(P, .5), 'negro', relieve=0)
    for i in range(1, 59, 3):
        p = P[i]; v = [(0, 0), (1.7, 1), (2, 2.6), (0, 4.6)]; obj('foquito', torno(p.x, p.y, [(a, F - p.z + b) for a, b in v], 8), 'crema')
        with en('guirnalda'): obj('foquito-luz', torno(p.x, p.y, [(a * 1.12, F - p.z + b * 1.04 - .1) for a, b in v], 8), 'foquito', emite=2.2)
def potus(n, x, y, z, largos, sem):
    q = np.random.default_rng(sem); ho = {t: bmesh.new() for t in ('hoja', 'hoja2')}
    for i, l in enumerate(largos):
        a = i * 2 * math.pi / len(largos) + .4; pts = [B(x + math.cos(a) * (3 + 5 * min(1, t * 4)) + math.sin(t * 7 + i) * 1.6, y - 2 + max(0, t - .06) * l, z + math.sin(a) * (3 + 5 * min(1, t * 4))) for t in np.linspace(0, 1, 16)]; obj(n, tubo(pts, .4), 'verdes', relieve=0)
        for j, p in enumerate(pts[1:]):
            bm = ho['hoja' if (i + j) % 3 else 'hoja2']; g = q.uniform(0, 6.3); s = q.uniform(3.2, 5.2) * (1.15 - .5 * j / 16); d = Vector((math.cos(g), math.sin(g), -.75)).normalized(); l2 = d.cross(Vector((0, 0, 1))).normalized(); u = l2.cross(d); f = [bm.verts.new(p + d * s * b + l2 * s * c + u * s * e) for b, c, e in ((0, 0, 0), (.35, .5, .12), (.75, .4, .06), (1.25, 0, -.18), (.75, -.4, .06), (.35, -.5, .12), (.55, 0, -.05))]
            for k in range(6): bm.faces.new((f[6], f[k], f[(k + 1) % 6]))
    for t, bm in ho.items(): obj(n, bm, t, suave='hoja', brillo=.15)
with en(cosa='pzPlanta'):
    obj('maceta', torno(98, 176, [(0, 38), (6, 38), (9.6, 24), (10.4, 24), (10.4, 21.6), (9, 21.6), (8.4, 25), (0, 25)], 16), 'barro')
    for i in range(3): g = i * 2.1; obj('macrame', tubo([B(98 + math.cos(g) * a, y, 176 + math.sin(g) * a) for a, y in ((0, TE), (1, 2), (10.6, 23), (7, 38), (0, 45))], .55), 'soga', relieve=0)
    potus('potus', 98, 24, 176, (74, 52, 88, 60, 46, 70, 38), 4)
obj('alfombra', blanda(-86, 72, F - 1.6, F, 10, 150, .7, 9, .2, .3, 3), 'alfombra', esc=.55)
for x, g in ((92, .5), (106, .15)): n0 = len(OBJ); obj('zapatilla', blanda(x - 5, x + 5, F - 2.4, F, -8, 16, 1, 3), 'blanco'); obj('zapatilla', blanda(x - 4.6, x + 4.6, F - 9, F - 2, -7, 6, 3, 2.4, .6), 'rojo'); obj('zapatilla', blanda(x - 4.6, x + 4.6, F - 6, F - 2, 4, 15, 2.4, 2.4, .8), 'rojo'); gira(n0, x, 4, g)

# ---------- la pieza de Ramírez ----------
EN[0] = pieza.V; VV = (90., -2., 170., 92.); cascara('v', VV)
with en(cosa='vgVentana'):
    ventana(*VV)
    for i in range(15): y = VV[1] + 2 + i * 4.1; o = caja('persiana', VV[0] + 1, VV[2] - 1, y, y + .5, ZP - 9, ZP - 5, 'persiana', .2, 40); o.data.transform(Matrix.Translation(B(130, y, ZP - 7)) @ Matrix.Rotation(-.5, 4, 'X') @ Matrix.Translation(-B(130, y, ZP - 7)))
    for x in (VV[0] + 14, VV[2] - 14): obj('persiana-hilo', tubo([B(x, VV[1], ZP - 8), B(x, VV[1] + 62, ZP - 8)], .35), 'crema', relieve=0)
plano('cielo', (-40, -130, 760), (480, 0, 0), (0, 300, 0), 'cielo-v', emite=.75); plano('barrio', (-20, 58, 520), (400, 0, 0), (0, 130, 0), 'barrio', emite=.7)
with en(cosa='vgFoto'): caja('marco-foto', -164, -130, 34, 72, ZP - 3, ZP, 'oscura', .6); plano('foto', (-161, 37, ZP - 3.4), (28, 0, 0), (0, 32, 0), 'foto-v', 30)
with en(cosa='vgPlanilla'):
    plano('planilla', (-112, 28, ZP - 1.4), (34, 0, 0), (1.5, 46, 0), 'planilla', 12); obj('chinche', torno(0, 0, [(0, F), (1.4, F), (1.1, F - 1.6), (0, F - 2)], 8), 'rojo').data.transform(Matrix.Translation(B(-95, 30.5, ZP - 1.6)) @ Matrix.Rotation(math.pi / 2, 4, 'X'))
with en(cosa='vgReloj'):
    obj('reloj', torno(0, 0, [(0, F), (15.4, F), (15.8, F - 1), (15.4, F - 3.2), (14.4, F - 3.4), (14.2, F - 2.2), (0, F - 2.2)], 26), 'oscura').data.transform(Matrix.Translation(B(-22, 34, ZP)) @ Matrix.Rotation(math.pi / 2, 4, 'X')); plano('esfera', (-36, 20, ZP - 2.5), (28, 0, 0), (0, 28, 0), 'reloj', 30)
# la mesa con lo que dejó
Y = 138.
for x in (-94, 74):
    for z in (52, 146): caja('mesa-pata', x, x + 6, Y + 3, F, z, z + 6, 'oscura', .9, 9)
caja('mesa', -100, 86, Y, Y + 4.4, 44, 158, 'madera', 1.2, 9); caja('mesa', -92, 78, Y + 4, Y + 11, 52, 54.6, 'madera', .5, 12); caja('mesa', -92, 78, Y + 4, Y + 11, 147, 150, 'madera', .5, 12)
def acostada(n0, x, y, z, g):
    """Lo modelado parado (en el origen, de costado) queda acostado sobre la mesa, girado g."""
    for o in OBJ[n0:]: o.data.transform(Matrix.Translation(B(x, y, z)) @ Matrix.Rotation(g, 4, 'Z') @ Matrix.Rotation(-math.pi / 2 + .12, 4, 'X') @ Matrix.Translation((0, 0, 0)))
bo = lambda n, x0, x1, y0, y1, z0, z1, t, rr=.6, **k: caja(n, x0, x1, F + y0, F + y1, z0, z1, t, rr, 4, **k)
with en('vgPistola', 'vgPistola'):
    n0 = len(OBJ); bo('corredera', -19, 13, -8, -1.4, -2.2, 2.2, 'acero', .8); bo('armazon', -17, 12, -1.6, 2.2, -1.9, 1.9, 'negro', .7); bo('cano', -20.4, -18.6, -6.2, -3.4, -1.2, 1.2, 'gris', .5); bo('mira', -17.6, -15.6, -9.2, -7.8, -.5, .5, 'negro', .2); bo('alza', 9.4, 12, -9.4, -7.8, -1.6, 1.6, 'negro', .3)
    for i in range(5): bo('estria', 5.6 + i * 1.4, 6.2 + i * 1.4, -7.2, -2.4, -2.5, 2.5, 'negro', .1)
    k = len(OBJ); bo('empunadura', 2, 12.4, 1, 19, -2.1, 2.1, 'negro', 1.2); bo('cachas', 3.2, 11.2, 4, 16, -2.6, 2.6, 'cuero', .8)
    for o in OBJ[k:]: o.data.transform(Matrix.Translation((7, 0, 0)) @ Matrix.Rotation(-.2, 4, 'Y') @ Matrix.Translation((-7, 0, 0)))
    obj('guardamonte', tubo([Vector((x, 0, z)) for x, z in ((-7, -1), (-7.4, -5), (-5, -8), (0, -8.4), (3, -6))], .8, 6), 'negro', relieve=0); obj('gatillo', tubo([Vector((x, 0, z)) for x, z in ((-1, -1), (-2, -4), (-1.2, -6.4))], .7, 5), 'gris', relieve=0); acostada(n0, -46, Y - 3.4, 84, .2)
caja('cartuchera', -70, -24, Y - 1.4, Y, 70, 108, 'cuero', .6, 6)
with en('vgCargador', 'vgCargador'):
    for x, z, g in ((-6, 78, 1.3), (5, 88, 1.55)):
        n0 = len(OBJ); bo('cargador', -3.2, 3.2, -10, 9, -1.8, 1.8, 'acero', .6); bo('cargador-base', -4, 4, 8.4, 10.6, -2.2, 2.2, 'negro', .5); bo('bala', -1.8, 1.8, -12.6, -9.6, -1.1, 1.1, 'laton', .9); acostada(n0, x, Y - 2.4, z, g)
with en(cosa='vgHandy'):
    caja('handy', 22, 34, Y - 25, Y, 92, 100, 'negro', 1.6, 4); caja('handy-pantalla', 24.4, 31.6, Y - 21, Y - 16, 91.2, 93, 'verde', .4)
    for i in range(3): caja('handy-parlante', 24.6, 31.4, Y - 12.4 + i * 2.6, Y - 11.2 + i * 2.6, 91.2, 92.4, 'gris', .3)
    obj('handy-antena', torno(31, 96, [(1.3, Y - 24), (1.1, Y - 40), (0, Y - 41)], 8), 'negro'); obj('handy-perilla', torno(25, 96, [(1.6, Y - 24), (1.6, Y - 28), (0, Y - 28)], 8), 'gris')
obj('mate', torno(54, 96, [(0, Y), (3, Y), (5.6, Y - 3.4), (6, Y - 7.6), (4.6, Y - 11.6), (4.9, Y - 12.4), (4, Y - 12.4), (3.6, Y - 10.6), (0, Y - 10.4)], 16), 'cuero'); obj('yerba', torno(54, 96, [(3.8, Y - 11), (0, Y - 11.8)], 12), 'verdes'); obj('bombilla', tubo([B(55, Y - 9, 96), B(57.4, Y - 18, 95), B(61.4, Y - 21, 93.6)], .6, 6), 'metal', relieve=0)
obj('termo', torno(72, 104, [(0, Y), (6, Y), (6.2, Y - 1), (6.2, Y - 25), (5.4, Y - 28.6), (4.2, Y - 30), (4.4, Y - 37), (3.8, Y - 38), (0, Y - 38)], 18), 'acero'); obj('termo-aro', torno(72, 104, [(6.5, Y - 4), (6.5, Y - 6)], 18), 'gris'); obj('termo-manija', tubo([B(78, Y - 24, 104), B(83.4, Y - 22, 104), B(83.4, Y - 9, 104), B(78, Y - 7, 104)], 1, 6), 'negro', relieve=0)
# la mesita, con la linterna que quedó prendida
cajonera('mesita', 128, 186, 143, 24, 72, 2, 'oscura', 'madera')
with en('vgPilas', 'vgPilas'):
    k = len(OBJ); obj('linterna', torno(0, 0, [(0, F + 17), (3.4, F + 17), (3.6, F - 6), (5.6, F - 11), (5.8, F - 16), (5, F - 16)], 14), 'negro'); obj('linterna-luz', torno(0, 0, [(5, F - 15.6), (0, F - 15.2)], 14), 'luz', emite=.5)
    for o in OBJ[k:]: o.data.transform(Matrix.Translation(B(156, 143 - 5.6, 44)) @ Matrix.Rotation(.32, 4, 'Z') @ Matrix.Rotation(-math.pi / 2, 4, 'Y'))
# la cama deshecha
with en(cosa='vgCama'):
    caja('cama', -188, -104, F - 16, F - 5, -170, -14, 'oscura', 1.4, 10); caja('cabecera', -188, -102, 116, F, -12, -6, 'oscura', 2, 8); obj('colchon', blanda(-187, -105, 160, F - 14, -168, -15, 4, 7, .8, .6, 3), 'sabana'); obj('almohada', blanda(-178, -122, 148, 161, -44, -17, 5, 2.8, 3, 1.2, 9), 'hueso')
    colcha('frazada', -170, -106, 157.4, -166, -58, 14, 'frazada', 8., 4.2)
# lo que sale de abajo de la cama y sube por la pared
q = np.random.default_rng(12); bro = []
for i in range(11):
    x, z, a = 104 + q.uniform(-8, 78), -58 + q.uniform(-8, 74), q.uniform(2.2, 4.4); pts = []
    for j in range(22): pts.append(B(x, F - .7 - 1.6 * abs(math.sin(j * .5 + i)) * (j / 22), z)); x += math.cos(a) * 3.4; z += math.sin(a) * 3; a += q.uniform(-.5, .5) + .05
    obj('zarcillo', tubo(pts, lambda t, k=q.uniform(1.1, 2): k * (1 - t * .8), 6), 'verdes', brillo=.4); bro += pts[4::6] + [pts[-1]]
for p in bro: obj('brote', torno(p.x, p.y, [(0, F - p.z + .6), (1.5, F - p.z - .5), (0, F - p.z - 2.6)], 6), 'brote', emite=1.1)

EN[0] = pieza.H; import pieza_hernan # las otras piezas, una por archivo
EN[0] = pieza.S; import pieza_espe

# ---------- la luz: rincones y rebote de la luna, guardados en cada vértice ----------
bpy.context.view_layer.update(); Image.fromarray(A).save(f'{D}/arte/atlas-piezas.png'); im = bpy.data.images.load(f'{D}/arte/atlas-piezas.png')
mat = bpy.data.materials.new('atlas'); mat.use_nodes = True; nt = mat.node_tree; nt.nodes.clear(); N = lambda t: nt.nodes.new('ShaderNode' + t)
sal, dif, tr, mx, tx, um = N('OutputMaterial'), N('BsdfDiffuse'), N('BsdfTransparent'), N('MixShader'), N('TexImage'), N('UVMap'); um.uv_map = 'atlas'; tx.image = im; tx.interpolation = 'Closest'
for a, b in ((um.outputs[0], tx.inputs[0]), (tx.outputs[0], dif.inputs[0]), (tx.outputs[1], mx.inputs[0]), (tr.outputs[0], mx.inputs[1]), (dif.outputs[0], mx.inputs[2]), (mx.outputs[0], sal.inputs[0])): nt.links.new(a, b)
for o in OBJ: o.data.materials.clear(); o.data.materials.append(mat); c = o.data.color_attributes.new('luz', 'FLOAT_COLOR', 'POINT'); o.data.color_attributes.active_color = c
bpy.ops.wm.save_as_mainfile(filepath=f'{D}/modelos/piezas.blend', compress=True, copy=True)
E.render.engine = 'CYCLES'; cy = E.cycles; cy.device = 'CPU'; cy.samples = MUESTRAS; cy.max_bounces = 4; cy.use_denoising = False; w = bpy.data.worlds.new('w'); E.world = w; w.light_settings.distance = 60; cy.sample_clamp_indirect = 4; b = E.render.bake; b.target = 'VERTEX_COLORS'
LUNA = {pieza.J: (VJ, (.62, .62, 1.)), pieza.V: (VV, (.6, .66, 1.)), pieza.H: (pieza_hernan.VENTANA, (.58, .66, 1.)), pieza.S: (pieza_espe.VENTANA, (.62, .64, 1.))}; cod = lambda c: np.sqrt(np.clip(c, 0, 1)); sale, gr, i, sitio = [], [], 0, {}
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
np.concatenate(sale).tofile(f'{D}/datos/piezas.malla.bin'); json.dump({'ancho': 18, 'luz': [1, 1], 'grupos': gr}, open(f'{D}/datos/piezas.grupos.json', 'w'))
json.dump({k: [round(float(a), 1) for a in v] for k, v in sitio.items()}, open(f'{D}/datos/piezas.json', 'w'), indent=1); print('triángulos', i // 3)
