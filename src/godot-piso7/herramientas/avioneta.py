"""La avioneta del fumigador (Cap. 2), modelada en Blender a partir de la foto del PA-25 que mandó Cris: amarilla con guardas azules, ala baja
con montantes, cabina alta de vidrio, tren fijo y rueda de cola. En el juego es un modelo de verdad: gira, se inclina y agarra la luz de cada hora.
    python3 herramientas/avioneta.py          escribe datos/avioneta.malla.bin, avioneta.grupos.json, arte/atlas-avioneta.png y modelos/avioneta.blend
    python3 herramientas/avioneta.py mirar    además, unas fotos en modelos/avioneta/
Un metro son unos 22 píxeles. x hacia la trompa, y hacia su izquierda (en el juego, hacia el fondo), z para arriba. El origen es donde apoyan las
ruedas, con la avioneta nivelada."""
import bpy, json, math, os, sys
import numpy as np
from mathutils import Vector, Matrix
from PIL import Image, ImageDraw, ImageFont
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'); DENS = 1.7; LADO = 1024
bpy.ops.wm.read_factory_settings(use_empty=True); S = bpy.context.scene; R = np.random.default_rng(25)
AMA, AZU, NEG, GRI, GOM, CRO = (240, 172, 30), (34, 54, 142), (38, 38, 42), (126, 130, 138), (34, 33, 35), (188, 192, 200)
OBJ = [] # [objeto, grupo, quién lo pinta, brillo]
CERO = Vector((-124, 0, 0)) # la x del tren, en las medidas de abajo

def malla(n, vs, fs, pinta, grupo='cuerpo', brillo=.25, liso=True):
    me = bpy.data.meshes.new(n); me.from_pydata([tuple(Vector(v) + CERO) for v in vs], [], fs); me.update(); o = bpy.data.objects.new(n, me); S.collection.objects.link(o); [setattr(p, 'use_smooth', liso) for p in me.polygons]
    import bmesh; bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    for e in bm.edges: e.smooth = e.is_manifold and e.calc_face_angle(0) < .7
    bm.to_mesh(me); bm.free(); OBJ.append((o, grupo, pinta, brillo)); return o
def anillos(sec, cierra=(True, True)):
    n = len(sec[0]); vs = [v for s in sec for v in s]; fs = [((i - 1) * n + k, (i - 1) * n + (k + 1) % n, i * n + (k + 1) % n, i * n + k) for i in range(1, len(sec)) for k in range(n)]
    if cierra[0]: fs.append(tuple(range(n)))
    if cierra[1]: fs.append(tuple(range(len(vs) - n, len(vs)))[::-1])
    return vs, fs
def cano(n, a, b, r, pinta=GRI, r2=None, lados=7, chato=1., **k):
    a, b = Vector(a), Vector(b); d = (b - a).normalized(); u = Vector((0, 1, 0)) if abs(d.y) < .9 else Vector((1, 0, 0)); u = (u - d * u.dot(d)).normalized(); w = d.cross(u)
    return malla(n, *anillos([[c + (u * math.cos(t) * chato + w * math.sin(t)) * q for t in (2 * math.pi * i / lados for i in range(lados))] for c, q in ((a, r), (b, r if r2 is None else r2))]), pinta, **k)
def suave(xs, ys, x):
    """Curva que pasa por los puntos sin pasarse (Hermite monótona)."""
    xs, ys = np.array(xs, float), np.array(ys, float); h = np.diff(xs); d = np.diff(ys) / h; m = np.zeros(len(xs)); m[0], m[-1] = d[0], d[-1]
    for i in range(1, len(xs) - 1): m[i] = 0 if d[i - 1] * d[i] <= 0 else 2 * d[i - 1] * d[i] / (d[i - 1] + d[i])
    i = np.clip(np.searchsorted(xs, x) - 1, 0, len(h) - 1); t = (x - xs[i]) / h[i]; return (2 * t**3 - 3 * t**2 + 1) * ys[i] + (t**3 - 2 * t**2 + t) * h[i] * m[i] + (-2 * t**3 + 3 * t**2) * ys[i + 1] + (t**3 - t**2) * h[i] * m[i + 1]

# ---------- la pintura: cada parte recibe sus medidas (x, y, z) texel por texel, el lado que mira y devuelve el color ----------
def grano(c, x, f=.05): return c * (1 + (R.random(x.shape)[..., None] - .5) * f * 2 + np.where(R.random(x.shape)[..., None] < .03, -f * 2, 0))
def de(c, x): return np.broadcast_to(np.array(c, float), (*x.shape, 3)).copy()
def cartel(im, x, z, s, x0, z0, alto, c, espejo):
    """Letras pintadas sobre el fuselaje. alto en píxeles del juego."""
    f = ImageFont.load_default(24); b = f.getbbox(s); t = Image.new('L', (b[2] - b[0], b[3] - b[1])); ImageDraw.Draw(t).text((-b[0], -b[1]), s, 255, f); t = np.asarray(t); k = t.shape[0] / alto
    u = ((x0 - x if espejo else x - x0) * k).astype(int); v = ((z0 - z) * k).astype(int); m = (u >= 0) & (v >= 0) & (u < t.shape[1]) & (v < t.shape[0]); q = np.zeros(x.shape, bool); q[m] = t[v[m], u[m]] > 110; im[q] = c
def fuselaje(x, y, z, lado):
    c = de(AMA, x); a1 = 33.5 - 10.5 * np.exp(-((x - 116) / 30) ** 2) - .02 * (x - 60); g1 = np.interp(x, [6, 40, 90, 140, 163], [2.6, 3.4, 3.2, 2.2, .6]); a2 = a1 - 6.4 + 2.6 * np.exp(-((x - 100) / 40) ** 2); g2 = np.interp(x, [6, 50, 100, 150], [1.2, 1.7, 1.5, .3])
    if lado in ('y', '-y'):
        c[np.abs(z - a1) < g1] = AZU; c[np.abs(z - a2) < g2] = AZU; c[(np.abs(z - a1 - g1 - 1.1) < .55) & (x < 150)] = (250, 232, 170)
        cartel(c, x, z, 'LV-PUC', 106 if lado == 'y' else 76, 41.4, 5.2, AZU, lado == 'y'); cartel(c, x, z, 'PUELCHE', 152 if lado == 'y' else 126, 38.6, 4, AZU, lado == 'y')
        for v in (118.5, 139, 156.5): c[np.abs(x - v) < .35] *= .62 # las uniones de la chapa
        c[(np.abs(z - 40.5) < .3) & (x > 118) & (x < 157)] *= .72; c[(np.abs(x % 5 - 2.5) < .32) & (np.abs(z - 38.9) < .32) & (x > 119)] *= .6
        c[(x > 157) & (x < 161) & (z > 24) & (z < 36) & ((z % 2.4) < 1.2)] = NEG
        s = np.clip(1 - np.abs(z - 20.5 - (150 - x) * .02) / 5, 0, 1) * np.clip((150 - x) / 50, 0, 1) * np.clip((x - 40) / 60, 0, 1); c *= (1 - .55 * s * (.5 + R.random(x.shape)))[..., None] # el hollín del escape
    if lado == 'z': c[(np.abs(y) < 7.5 - np.clip((x - 146) * .25, 0, 6)) & (x > 113) & (x < 163)] = NEG; c[(np.abs(x - 126) < 5) & (np.abs(y) < 4.6)] = (84, 86, 92); c[(np.abs(x - 126) < 4) & (np.abs(y) < 3.6)] = GRI # contra el reflejo, y la tapa de la tolva
    if lado == '-z': c = de(tuple(v * .82 for v in AMA), x); c *= (1 - .4 * R.random(x.shape) * (np.abs(y) < 5))[..., None]
    if lado == 'x': c = de(AMA, x); c[(np.abs(np.abs(y) - 5.2) < 2.6) & (np.abs(z - 31) < 2.6)] = NEG
    c *= np.where(z < 21, .86, 1)[..., None]; return grano(c, x)
def ala(x, y, z, lado):
    c = de(AMA, x); a = np.abs(y); c[a > 82 - (x - 112) * .3] = AZU; c[np.abs(a - (79.6 - (x - 112) * .3)) < .8] = (250, 232, 170)
    for v in range(16, 82, 8): c[(np.abs(a - v) < .32)] *= .86 # las costillas bajo la tela
    c[(np.abs(x - 103.5) < .4) & (a > 12) & (a < 92)] *= .5; c[(np.abs(a - 50) < .4) & (x < 103.5)] *= .5; c[(a > 11) & (a < 20) & (x > 108)] = (70, 70, 74) # alerones, flaps y la pisada para subir
    if lado == '-z': c *= .8; [cartel(c, x, y * -1, 'LV-PUC', 128, q, 13, AZU, True) for q in ()]
    return grano(c, x)
def deriva(x, y, z, lado):
    c = de(AZU, x); c[z < 36 + (20 - x) * .22] = AMA; q = np.hypot(x - 11.5, z - 50.5); c[q < 5] = AMA; c[(np.abs(x - 11) < 3) & (np.abs(z - 50) < 1.1)] = AZU; c[(np.abs(x - 6.8) < .4)] *= .5; return grano(c, x)
def cola(x, y, z, lado):
    c = de(AMA, x); a = np.abs(y); c[a > 27] = AZU; c[np.abs(a - 25.7) < .7] = (250, 232, 170); c[np.abs(x - 10) < .4] *= .5; return grano(c * (.82 if lado == '-z' else 1), x)
def liso(k, f=.06): return lambda x, y, z, lado: grano(de(k, x), x, f)
def rueda(x, y, z, lado):
    c = de(GOM, x); q = np.hypot(x - 124, z - RZ); c[(q < 4.2)] = CRO; c[q < 1.4] = NEG; c[(q > 5) & (q < 5.7)] = (58, 56, 56)
    if lado not in ('y', '-y'): c = de(GOM, x)
    return grano(c, x, .1)
def pala(x, y, z, lado): c = de(CRO if lado == 'x' else NEG, x); c[np.abs(z - 30) > 20.5] = (206, 52, 40); c[np.abs(np.abs(z - 30) - 18.6) < .8] = (240, 236, 226); return grano(c, x)
def piloto(x, y, z, lado): # el Tomero al volante: campera, cara y el sombrero de paja
    c = de((92, 62, 42), x); c[z > 46.5] = (196, 146, 108); c[z > 51.6] = (222, 190, 120); c[(z > 52.6) & (z < 53.8)] = (150, 44, 36); return grano(c, x, .08)

# ---------- el modelo ----------
xs = [2, 5, 12, 24, 40, 56, 72, 84, 96, 108, 120, 132, 144, 153, 159, 162.5, 164]; ANCHO = [.8, 1.4, 2.6, 4.4, 6.6, 8.6, 10, 10.6, 11, 11.2, 11, 10.8, 10.6, 10, 8.6, 6.6, 4]
ABAJO = [28.5, 27.6, 26.6, 25, 22.8, 20.6, 18.6, 17.4, 16.6, 16.2, 16.2, 16.6, 17.4, 18.4, 20.4, 23, 26]; ARRIBA = [32.4, 34, 35.4, 37.6, 40.4, 43, 45.4, 46.6, 47, 46.6, 45.8, 45, 43.8, 42.6, 40.6, 38, 35]
sec = []
for x in np.concatenate([np.linspace(2, 150, 34), [153, 156, 158.5, 160.5, 162, 163.2, 164]]):
    a, b, c = (float(suave(xs, q, x)) for q in (ANCHO, ABAJO, ARRIBA)); e = float(np.interp(x, [2, 40, 110, 150, 164], [.95, .72, .62, .74, .98])); sec.append([(x, math.copysign(abs(math.cos(t)) ** e, math.cos(t)) * a, (b + c) / 2 + math.copysign(abs(math.sin(t)) ** e, math.sin(t)) * (c - b) / 2) for t in (2 * math.pi * k / 28 for k in range(28))])
malla('fuselaje', *anillos(sec), fuselaje, brillo=.5)
malla('lomo', *anillos([[(x, math.cos(t) * a, z0 + math.sin(t) * (z1 - z0)) for t in (math.pi * k / 14 for k in range(15))] for x, a, z0, z1 in ((36, 2.4, 36, 40.5), (50, 4.4, 38, 45.4), (64, 6.2, 40, 51), (76, 7.4, 42, 56.6), (84, 8, 43, 60))]), fuselaje, brillo=.5) # baja desde la cabina hasta la cola
# la cabina: techo, parantes y vidrios
CAB = [(84, 8.6, 45, 7.4, 60.4), (93, 9.4, 46, 7.6, 62.2), (102, 9.8, 46.4, 7.4, 62.0), (113, 9.6, 45.6, 6.4, 46.6)]
for s in (1, -1):
    for i in range(3): (x0, a0, z0, b0, t0), (x1, a1, z1, b1, t1) = CAB[i:i + 2]; malla(f'vidrio{s}{i}', [(x0, a0 * s, z0), (x1, a1 * s, z1), (x1, b1 * s, t1), (x0, b0 * s, t0)], [(0, 1, 2, 3)], liso((120, 160, 190), .02), 'vidrio', .9, False)
    for i, (x, a, z, b, t) in enumerate(CAB[:3]): cano(f'parante{s}{i}', (x, a * s, z), (x, b * s, t), .9, AMA, grupo='cuerpo')
    cano(f'marco{s}', (102, 7.4 * s, 62), (113, 9.2 * s, 46), .9, AMA); cano(f'marcoa{s}', (84, 8.6 * s, 45.4), (113, 9.7 * s, 45.8), .8, AMA); cano(f'marcot{s}', (84, 7.4 * s, 60.6), (102, 7.4 * s, 62), .9, AMA)
malla('parabrisas', [(102, -7.4, 62), (102, 7.4, 62), (113, 9.2, 46), (113, -9.2, 46)], [(0, 1, 2, 3)], liso((120, 160, 190), .02), 'vidrio', .9, False); cano('medio', (102, 0, 62.2), (113, 0, 46.4), .6, AMA)
malla('techo', *anillos([[(x, math.cos(t) * a, z + math.sin(t) * 2.2 - (1.2 if math.sin(t) < 0 else 0)) for t in (2 * math.pi * k / 14 for k in range(14))] for x, a, z in ((82, 7.4, 59.6), (88, 7.8, 61.2), (96, 7.9, 62.2), (103, 7.5, 62))]), liso(AMA), brillo=.5)
malla('asiento', *anillos([[(x, y, z) for y, z in ((-5, z0), (5, z0), (5, z1), (-5, z1))] for x, z0, z1 in ((87, 40, 53), (89.5, 40, 54))]), liso((60, 44, 38)), 'cabina', .1); malla('piso-cabina', [(84, -8.5, 45), (113, -8.5, 45), (113, 8.5, 45), (84, 8.5, 45)], [(0, 1, 2, 3)], liso(NEG), 'cabina', .1); cano('tablero', (111, -8, 47.4), (111, 8, 47.4), 2.4, NEG, grupo='cabina')
bo = lambda n, c, r, g: malla(n, *anillos([[(c[0] + math.sin(p) * math.cos(t) * r[0], c[1] + math.sin(p) * math.sin(t) * r[1], c[2] + math.cos(p) * r[2]) for t in (2 * math.pi * k / 10 for k in range(10))] for p in (math.pi * (j + .5) / 7 for j in range(7))]), piloto, g, .1)
bo('torso', (94, 0, 43), (4, 5.6, 5.4), 'piloto'); bo('cabeza', (95.4, 0, 50), (2.7, 2.6, 3.2), 'piloto'); bo('copa', (95, 0, 53.6), (3, 3, 2.4), 'piloto'); malla('sombrero', *anillos([[(95 + math.cos(t) * r, math.sin(t) * r, z) for t in (2 * math.pi * k / 14 for k in range(14))] for r, z in ((5.6, 51.8), (5.8, 52.3), (3, 52.9))]), piloto, 'piloto', .1); cano('brazo', (95, -4, 45), (107, -3, 46.4), 1.3, (92, 62, 42), grupo='piloto')
# las alas, con su diedro
def perfil(g): return [(1 - .5 * (1 - math.cos(t)), g * (2.6 * math.sin(t) * (.45 + .55 * math.cos(t / 2) ** 2))) if t <= math.pi else (1 - .5 * (1 - math.cos(t)), g * .9 * math.sin(t)) for t in (2 * math.pi * k / 18 for k in range(18))]
for s in (1, -1):
    sec = []
    for y in (6, 14, 30, 46, 62, 76, 86, 92, 96, 98.4, 99.6):
        k = max(0., (y - 76) / 24); r = math.sqrt(max(.02, 1 - k ** 2.6)); at, ad = 96 + 3 * (1 - r) * 4.6, 132 - (1 - r) * 15; g = 1.05 * (.25 + .75 * r); sec.append([(ad - (1 - u) * (ad - at) if True else 0, y * s, 18.4 + (y - 6) * .105 + v * 1.0) for u, v in perfil(g)])
    malla(f'ala{s}', *anillos(sec), ala, brillo=.5)
    for x, y, a in ((122, 56, 124), (105, 58, 106)): cano(f'montante{s}{x}', (a, 9.6 * s, 43.6), (x, y * s, 25.4), 1.15, AMA, chato=.55)
    cano(f'jurado{s}', (114, 34 * s, 33.8), (113, 35 * s, 23), .5, AMA); cano(f'jurado2{s}', (122.6, 33 * s, 34.2), (106, 34 * s, 34), .5, AMA)
    cano(f'barral{s}', (93, 12 * s, 16.4), (94, 84 * s, 23.4), .7, GRI); [cano(f'pico{s}{y}', (93.4, y * s, 16.6 + (y - 12) * .098), (92.2, y * s, 14.4 + (y - 12) * .098), .5, NEG, lados=5) for y in range(16, 84, 8)]; [cano(f'agarra{s}{y}', (93.6, y * s, 16.6 + (y - 12) * .098), (99, y * s, 18.6 + (y - 6) * .105), .4, GRI, lados=5) for y in (20, 44, 68)]
    # el tren
    RZ = 7.6; cano(f'pata{s}', (121, 8 * s, 18), (124, 19.5 * s, RZ + .6), 1.5, AMA, 1.2); cano(f'pata2{s}', (130, 8 * s, 18), (124.6, 19.5 * s, RZ + .6), 1.0, AMA); cano(f'amort{s}', (124, 1 * s, 15.4), (124, 19 * s, RZ + 1), .8, GRI); cano(f'eje{s}', (124, 18 * s, RZ), (124, 24 * s, RZ), .9, GRI)
    malla(f'rueda{s}', *anillos([[(124 + math.cos(t) * r, (22.2 + w) * s, RZ + math.sin(t) * r) for t in (2 * math.pi * k / 18 for k in range(18))] for r, w in ((5, -2.6), (6.9, -2.3), (7.6, -1.1), (7.6, 1.1), (6.9, 2.3), (5, 2.6))]), rueda, brillo=.1)
    # la cola
    sec = [[(at + u * (ad - at), y * s, 32.4 + v * .5) for u, v in perfil(g)] for y, at, ad, g in ((0, 2, 25, .9), (10, 1.6, 24, .9), (20, 2, 21.4, .8), (28, 3.4, 18.6, .7), (32, 5.6, 16, .5), (34, 8.4, 13, .2))]; malla(f'cola{s}', *anillos(sec), cola, brillo=.5)
    cano(f'tensor{s}', (9, .6 * s, 54), (11, 26 * s, 33), .3, GRI, lados=4); cano(f'tensor2{s}', (12, 1 * s, 26.6), (12, 25 * s, 32), .4, GRI, lados=4)
    for k in (0, 1): cano(f'cilindro{s}{k}', (150 - k * 9, 8 * s, 21.6), (150 - k * 9, 12.4 * s, 21), 2.3, GRI, 1.9)
    cano(f'escape{s}', (146, 8.6 * s, 18), (128, 9.6 * s, 14.6), 1.4, (104, 74, 58))
malla('deriva', *anillos([[(at + u * (ad - at), v * .55, z) for u, v in perfil(1)] for z, at, ad in ((31, 0, 32), (36, -.4, 27), (42, -.6, 23), (48, -.4, 20.4), (54, .4, 18.4), (59, 2.2, 16.6), (62.4, 5, 14.4), (63.6, 7.6, 12))]), deriva, brillo=.5)
cano('patin', (10, 0, 27), (6, 0, 19), .9, GRI); malla('ruedita', *anillos([[(5.4 + math.cos(t) * 3.2, w, 17.4 + math.sin(t) * 3.2) for t in (2 * math.pi * k / 12 for k in range(12))] for w in (-1.1, 1.1)]), liso(GOM, .1), brillo=.1)
cano('farito', (9.8, 0, 63.4), (9.8, 0, 65.2), .9, (220, 50, 40))
# las aletas del capó, que se abren para que entre aire
for s in (1, -1): malla(f'aleta{s}', *anillos([[(x, y * s, z) for y, z in ((a, 25), (a, 35.6), (a + .9, 35.6), (a + .9, 25))] for x, a in ((149.4, 10.2), (141, 10.8), (133.4, 11))]), lambda x, y, z, lado: grano(np.where((np.abs(x - 141.4) < 7)[..., None], np.where((z < 27.4)[..., None], AZU, AMA), NEG).astype(float), x), 'aleta1' if s > 0 else 'aleta2', .5)
# la hélice, que gira sola
malla('cono', *anillos([[(x, math.cos(t) * r, 30 + math.sin(t) * r) for t in (2 * math.pi * k / 14 for k in range(14))] for x, r in ((163.6, 4.6), (166, 4.4), (168.6, 3.5), (170.8, 2), (171.8, .5))]), liso(CRO), 'helice', .9)
for s in (1, -1): malla(f'pala{s}', *anillos([[(166 + a * c * math.sin(g) + b * math.cos(g), s * (a * c * math.cos(g) - b * math.sin(g)), 30 + s * z) for a, b in ((-1, 0), (0, .6), (1, 0), (0, -.6))] for z, c, g in ((3, 1.2, .9), (8, 2.1, .7), (15, 2.4, .5), (21, 2, .35), (24, 1, .3))]), pala, 'helice', .5, False)

# ---------- el atlas: cada parte, según el lado que mira, tiene su rectángulo ----------
RECT = []; LADOS = {(0, 1): 'x', (0, -1): '-x', (1, 1): 'y', (1, -1): '-y', (2, 1): 'z', (2, -1): '-z'}; EJES = {0: (1, 2), 1: (0, 2), 2: (0, 1)}
for o, g, pinta, br in OBJ:
    por = {}
    for p in o.data.polygons: n = p.normal; e = max(range(3), key=lambda i: abs(n[i])); por.setdefault((e, 1 if n[e] >= 0 else -1), []).append(p.index)
    for (e, s), ps in por.items():
        a, b = EJES[e]; q = np.array([o.data.vertices[v].co[:] for i in ps for v in o.data.polygons[i].vertices]) - np.array(CERO[:]); k = DENS if len(o.data.vertices) > 40 or max(np.ptp(q, 0)) > 12 else 1.; lo = q.min(0); an, al = (max(1, math.ceil((q[:, i].max() - lo[i]) * k)) for i in (a, b)); RECT.append([o, ps, e, s, lo, k, an + 2, al + 2, pinta, q])
RECT.sort(key=lambda r: -r[7]); im = np.zeros((LADO, LADO, 3)); x = y = h = 0
for o in (q[0] for q in OBJ): o.data.uv_layers.new(name='atlas')
for o, ps, e, s, lo, k, an, al, pinta, q in RECT:
    if x + an > LADO: x = 0; y += h; h = 0
    a, b = EJES[e]; X = lo[a] + (np.arange(an) - .5) / k; Y = lo[b] + (al - 1.5 - np.arange(al)) / k; m = np.zeros((al, an, 3)); m[..., a] = X[None]; m[..., b] = Y[:, None]; m[..., e] = q[:, e].mean()
    if not callable(pinta): pinta = liso(pinta)
    im[y:y + al, x:x + an] = pinta(m[..., 0], m[..., 1], m[..., 2], LADOS[e, s]); uv = o.data.uv_layers['atlas'].data
    for i in ps:
        for li in o.data.polygons[i].loop_indices: c = o.data.vertices[o.data.loops[li].vertex_index].co - CERO; uv[li].uv = ((x + 1 + (c[a] - lo[a]) * k) / LADO, 1 - (y + al - 1 - (c[b] - lo[b]) * k) / LADO)
    x += an; h = max(h, al)
alto = y + h; print('atlas: filas', alto, 'de', LADO, flush=True); assert alto <= LADO

# ---------- los rincones, con Cycles ----------
S.render.engine = 'CYCLES'; cy = S.cycles; cy.samples = int(os.environ.get('MUESTRAS', 48)); cy.use_denoising = False; w = bpy.data.worlds.new('w'); S.world = w; w.light_settings.distance = 26; mapa = bpy.data.images.new('ao', LADO, LADO, float_buffer=True)
mat = bpy.data.materials.new('m'); mat.use_nodes = True; nt = mat.node_tree; tex = nt.nodes.new('ShaderNodeTexImage'); tex.image = mapa; nt.nodes.active = tex
for o, g, _, _ in OBJ: o.data.materials.append(mat); o.select_set(g != 'vidrio'); o.hide_render = g in ('vidrio', 'helice')
for o, g, _, _ in OBJ: o.hide_render = g == 'vidrio'
bpy.context.view_layer.objects.active = OBJ[0][0]; S.render.bake.margin = 2; S.render.bake.use_clear = True; bpy.ops.object.bake(type='AO')
ao = np.empty(LADO * LADO * 4, 'f'); mapa.pixels.foreach_get(ao); ao = ao.reshape(LADO, LADO, 4)[::-1, :, 0]; ao = np.where(ao <= 0, 1, ao); A = np.dstack([im.clip(0, 255), (np.clip(ao, .05, 1) * 255)]).astype('u1')[:-(-alto // 4) * 4]
Image.fromarray(A, 'RGBA').save(f'{D}/arte/atlas-avioneta.png'); ALTO = A.shape[0]
bpy.ops.wm.save_as_mainfile(filepath=f'{D}/modelos/avioneta.blend', compress=True)

# ---------- salida: el mismo formato que los pisos (18 números por vértice) ----------
PIV = {'helice': (166 + CERO.x, 30., 0), 'aleta1': (149.4 + CERO.x, 30., 10.6), 'aleta2': (149.4 + CERO.x, 30., -10.6)}; sale, gr, n = [], [], 0
for g in ('cuerpo', 'cabina', 'piloto', 'helice', 'aleta1', 'aleta2', 'vidrio'):
    f = []
    for o, q, _, br in OBJ:
        if q != g: continue
        me = o.data; me.calc_loop_triangles(); uv = me.uv_layers['atlas'].data; cn = me.corner_normals
        for t in me.loop_triangles:
            for li in t.loops: v = me.vertices[me.loops[li].vertex_index].co; m = cn[li].vector; u = uv[li].uv; f.append((v.x, -v.z, v.y, u.x * LADO, (1 - u.y) * LADO, m.x, -m.z, m.y, 0, br, 1, 0, 0, 0, 0, 0, 0, 1))
    hx, hy, hz = PIV.get(g, (0, 0, 0)); sale += f; gr.append({'i': n, 'n': len(f), 'hx': hx, 'hz': hz, 'hy': -hy, 'vel': 5, 'tipo': g}); n += len(f)
np.array(sale, '<f4').tofile(f'{D}/datos/avioneta.malla.bin'); json.dump({'ancho': 18, 'luz': [1, 1], 'grupos': gr}, open(f'{D}/datos/avioneta.grupos.json', 'w')); print('triángulos', n // 3)
from PIL import ImageFilter # la sombra que deja en el piso, vista de arriba: 1 px por medida, el origen en (152, 128)
q = np.array(sale, 'f')[:, [0, 2]].reshape(-1, 3, 2); q = np.stack([q[..., 0] + 152, 128 - q[..., 1]], -1) * 2; so = Image.new('L', (512, 512)); d = ImageDraw.Draw(so); [d.polygon([tuple(p) for p in t], 255) for t in q.tolist()]; so = so.filter(ImageFilter.GaussianBlur(3)).resize((256, 256), Image.LANCZOS); so.save(f'{D}/arte/sombra-avioneta.png')

if 'mirar' in sys.argv:
    os.makedirs(f'{D}/modelos/avioneta', exist_ok=True); col = bpy.data.images.load(f'{D}/arte/atlas-avioneta.png'); col.alpha_mode = 'NONE'; tex.image = col; tex.interpolation = 'Closest'; b = next(q for q in nt.nodes if q.type == 'BSDF_PRINCIPLED'); nt.links.new(tex.outputs[0], b.inputs['Base Color']); b.inputs['Roughness'].default_value = .5
    cor = nt.nodes.new('ShaderNodeUVMap'); cor.uv_map = 'atlas'; mp = nt.nodes.new('ShaderNodeMapping'); mp.vector_type = 'POINT'; mp.inputs['Scale'].default_value = (1, LADO / ALTO, 1); mp.inputs['Location'].default_value = (0, 1 - LADO / ALTO, 0); nt.links.new(cor.outputs[0], mp.inputs[0]); nt.links.new(mp.outputs[0], tex.inputs[0])
    for o, g, _, _ in OBJ: o.hide_render = g == 'vidrio'
    w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (.5, .6, .8, 1); so = bpy.data.lights.new('s', 'SUN'); so.energy = 3; q = bpy.data.objects.new('s', so); q.rotation_euler = (.7, .3, .4); S.collection.objects.link(q); c = bpy.data.objects.new('c', bpy.data.cameras.new('c')); S.collection.objects.link(c); S.camera = c; c.data.lens = 70; c.data.clip_end = 2000; S.render.resolution_x, S.render.resolution_y = 640, 360; cy.samples = 12; S.view_settings.view_transform = 'Standard'
    for nom, p in (('costado', (-40, -420, 40)), ('frente', (260, -260, 90)), ('atras', (-330, -170, 110)), ('foto', (150, -300, -40))): c.location = p; c.rotation_euler = (Vector((-34, 0, 32)) - c.location).to_track_quat('-Z', 'Y').to_euler(); S.render.filepath = f'{D}/modelos/avioneta/{nom}.png'; bpy.ops.render.render(write_still=True)
