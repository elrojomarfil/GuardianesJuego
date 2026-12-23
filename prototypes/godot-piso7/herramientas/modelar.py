"""Los muebles nuevos del piso 7, modelados con Blender, y la luz calculada con Cycles (rincones y rebotes).
Lee modelos/base.* (lo que salió del juego en JavaScript), saca los muebles hechos con cajas que se reemplazan, modela los nuevos,
calcula la luz y escribe datos/piso7.malla.bin, piso7.grupos.json, sueltos.bin/json, arte/atlas-piso7.png y arte/luz-piso7.png.
Deja además modelos/piso7.blend para abrirlo en Blender.   python herramientas/modelar.py   (con bpy instalado)
Medidas del juego: x a la derecha, y hacia abajo (el piso es 183), z hacia el fondo. En Blender: (x, z, 183 - y)."""
import json, math, os, sys
import bpy, bmesh
import numpy as np
from mathutils import Vector, noise, Matrix
D = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
F, ZF = 183., 84.
MUESTRAS = int(os.environ.get('MUESTRAS', 96)); DENS = .5; LW, LH = 1024, 1024
rng = np.random.default_rng(7)
bpy.ops.wm.read_factory_settings(use_empty=True)
E = bpy.context.scene
B = lambda x, y, z: Vector((x, z, F - y))

# ---------- la base, por cuadriláteros ----------
base = np.fromfile(f'{D}/modelos/base.malla.bin', '<f4').reshape(-1, 6, 12)
grupos = json.load(open(f'{D}/modelos/base.grupos.json'))['grupos']
SACA = [ # x0, x1, y0, y1, z0, z1
    (87, 149, 154, 183.1, 48, 82), (1079, 1141, 154, 183.1, 48, 82),   # sillones
    (100, 119, 93, 181, 70, 82), (174, 192, 93, 181, 70, 82),          # cortinas
    (342.5, 368, 131, 183.1, 57, 84), (1292.5, 1317.5, 131, 183.1, 57, 84), # heladeras
    (259, 281, 173, 183.1, -95, -73),                                  # puf
    (684, 713, 171, 183.1, -106, -80),                                 # bolsas
    (27.5, 54.5, 165, 183.1, -74.5, -51.5), (32.5, 53.5, 169, 183.1, -112.5, -93.5), (1221.5, 1246.5, 167, 183.1, -96.5, -75.5), # cajas
    (1325, 1361, 168, 183.1, 21, 37.5),                                # silla volcada
    (236, 280, 130, 171, 40, 80), (760, 850, 108, 161, 40, 83.5),      # hojas de las plantas
    (470, 518, 150, 173, -135, -100), (822, 870, 150, 173, -135, -100)]
def frente(x0, x1, y0, y1):
    """Dónde está en el atlas el dibujo del frente de una caja de la base: así la heladera nueva conserva sus imanes."""
    for q in base:
        p = q[:, :3]
        if np.ptp(p[:, 2]) < .1:
            if abs(p[:, 0].min() - x0) < .6 and abs(p[:, 0].max() - x1) < .6 and abs(p[:, 1].min() - y0) < .6 and abs(p[:, 1].max() - y1) < .6 and p[0, 2] < 62: return q[:, 3].min(), q[:, 4].min()
    raise SystemExit('no encontré el frente')
HB, HA = frente(343, 366, 132, 183), frente(1293, 1316, 132, 183)
queda, sacados = [], [0] * len(SACA)
for g in grupos:
    for k in range(g['i'] // 6, (g['i'] + g['n']) // 6):
        p = base[k, :, :3]; f = False
        if g['tipo'] == 'fijo':
            for i, s in enumerate(SACA):
                if p[:, 0].min() >= s[0] and p[:, 0].max() <= s[1] and p[:, 1].min() >= s[2] and p[:, 1].max() <= s[3] and p[:, 2].min() >= s[4] and p[:, 2].max() <= s[5] and (i < 12 or np.ptp(p[:, 1]) > 15): f = True; sacados[i] += 1; break
        if not f: queda.append((g, base[k]))
print('sacados', sacados)

# ---------- texturas nuevas: parches de 96 x 96 en la parte libre del atlas ----------
from PIL import Image
atlas = np.array(Image.open(f'{D}/modelos/base.atlas.png').convert('RGBA')); PAR = {}
def parche(nombre, c, tipo='tela', f=.1):
    i = len(PAR); x, y = 2 + i % 20 * 100, 1668 + i // 20 * 100; PAR[nombre] = (x, y); c = np.array(c, float); n = np.ones((98, 98))
    r = rng.random((98, 98)); Y, X = np.mgrid[0:98, 0:98]
    if tipo == 'tela': n += np.where((X + Y) % 2, f * .5, -f * .5) + (r < .06) * -f + (r > .95) * f
    elif tipo == 'pana': n += np.where(X % 3 == 0, -f * 1.6, f * .4) + (r < .04) * -f
    elif tipo == 'madera': n += np.repeat(rng.random((98, 1)), 98, 1) * f * 2 - f + (rng.random((98, 98)) < .03) * -f * 2
    elif tipo == 'hoja': n += np.where((X + Y * 2) % 7 == 0, f, 0) + (r < .2) * -f * .7
    elif tipo == 'manta': n += np.where(Y // 6 % 2, f, -f) + np.where((X + Y) % 2, .05, -.05); 
    elif tipo == 'bolsa': n += (r > .93) * f * 3
    else: n += (r < .08) * -f + (r > .94) * f
    q = np.clip(c[None, None] * n[..., None], 0, 255)
    if tipo == 'manta': q[(Y // 6 % 4) == 3] = [196, 160, 104]
    atlas[y - 1:y + 97, x - 1:x + 97] = np.dstack([q, np.full((98, 98), 255)]).astype(np.uint8)
for a in [('azul', (60, 92, 100)), ('azul2', (72, 108, 116)), ('mostaza', (186, 148, 62)), ('rosa', (156, 72, 82)), ('marron', (112, 80, 60), 'pana'), ('marron2', (126, 92, 70), 'pana'), ('manta', (146, 54, 48), 'manta', .12),
          ('cortina', (132, 64, 78), 'pana', .07), ('carton', (166, 126, 82), 'liso', .06), ('cinta', (204, 176, 128), 'liso', .04), ('puf', (150, 84, 92), 'pana'), ('bolsa', (40, 40, 48), 'bolsa'), ('hoja', (60, 112, 66), 'hoja'), ('hoja2', (78, 128, 70), 'hoja'), ('hoja3', (46, 88, 54), 'hoja'),
          ('madera', (122, 88, 58), 'madera'), ('blanco', (212, 212, 206), 'liso', .03), ('crema', (216, 212, 196), 'liso', .05), ('metal', (150, 150, 150), 'liso', .05), ('oscuro', (44, 40, 40), 'liso'), ('revoque', (190, 184, 160), 'liso', .1), ('papel', (214, 210, 194), 'liso', .05), ('tallo', (96, 74, 54), 'madera')]: parche(*a)
Image.fromarray(atlas).save(f'{D}/arte/atlas-piso7.png')

# ---------- modelado ----------
OBJ = []
def objeto(nombre, bm, tela, brillo=0., relieve=.35, uv=None, suave=True):
    """Pasa un bmesh a la escena. uv: función (x, y, z, n) → píxel del atlas; si no, proyecta el parche por el lado que mira cada cara."""
    me = bpy.data.meshes.new(nombre); bmesh.ops.recalc_face_normals(bm, faces=bm.faces) if suave != 'hoja' else None
    bm.to_mesh(me); bm.free(); o = bpy.data.objects.new(nombre, me); E.collection.objects.link(o); viste(o, tela, brillo, relieve, uv, suave); return o
def viste(o, tela, brillo=0., relieve=.35, uv=None, suave=True):
    me = o.data; me.transform(o.matrix_world); o.matrix_world = Matrix.Identity(4); px, py = PAR[tela]; v = np.array([w.co[:] for w in me.vertices]); mn = v.min(0)
    L = me.uv_layers.get('atlas') or me.uv_layers.new(name='atlas')
    for p in me.polygons:
        p.use_smooth = bool(suave); n = p.normal; e = max(range(3), key=lambda i: abs(n[i]))
        for li in p.loop_indices:
            c = me.vertices[me.loops[li].vertex_index].co; r = uv and uv(c.x, F - c.z, c.y, n)
            if not r: q = c - Vector(mn); a, b = {0: (q.y, q.z), 1: (q.x, q.z), 2: (q.x, q.y)}[e]; r = (px + min(a, 95.5), py + 95.5 - min(b, 95))
            L.data[li].uv = (r[0] / 2048, 1 - r[1] / 2048)
    o['brillo'], o['relieve'] = brillo, relieve; OBJ.append(o)
def blanda(x0, x1, y0, y1, z0, z1, r=2., paso=2.1, infla=0., arruga=0., sem=0, bm=None):
    """Caja de bordes redondeados, inflada como un almohadón y con arrugas."""
    bm = bm or bmesh.new(); c = Vector(((x0 + x1) / 2, (z0 + z1) / 2, F - (y0 + y1) / 2)); h = Vector(((x1 - x0) / 2, (z1 - z0) / 2, (y1 - y0) / 2)); r = min(r, *h); vis = {}
    def pt(p):
        k = tuple(round(a, 4) for a in p)
        if k in vis: return vis[k]
        d = Vector([max(-h[i] + r, min(h[i] - r, p[i])) for i in range(3)]); n = p - d; n = n.normalized() if n.length > 1e-6 else Vector((0, 0, 1)); q = d + n * r
        u = [math.cos(p[i] / h[i] * math.pi / 2) if h[i] else 1 for i in range(3)]; e = max(range(3), key=lambda i: abs(p[i]) / h[i]); o = [i for i in range(3) if i != e]
        q[e] += math.copysign(infla * (max(0, u[o[0]]) * max(0, u[o[1]])) ** .6, p[e])
        if arruga: q += n * arruga * (noise.noise((q + c) * .16 + Vector((sem, 0, 0))) + .5 * noise.noise((q + c) * .4))
        vis[k] = bm.verts.new(c + q); return vis[k]
    def lin(a): # más puntos cerca del borde redondeado
        n = max(1, round((2 * a - 2 * r) / paso)) if a > r else 1; m = 3 if r > .5 else 1
        return sorted({*(-a + r * i / m for i in range(m + 1)), *(-a + r + (2 * a - 2 * r) * i / n for i in range(n + 1)), *(a - r * i / m for i in range(m + 1))})
    for e in range(3):
        a, b = [i for i in range(3) if i != e]; A, C = [[v for i, v in enumerate(l) if i == 0 or v - l[i - 1] > 1e-5] for l in (lin(h[a]), lin(h[b]))]
        for s in (-1, 1):
            for i in range(len(A) - 1):
                for j in range(len(C) - 1):
                    f = []
                    for u, w in ((A[i], C[j]), (A[i + 1], C[j]), (A[i + 1], C[j + 1]), (A[i], C[j + 1])): p = Vector((0, 0, 0)); p[e] = s * h[e]; p[a] = u; p[b] = w; f.append(pt(p))
                    if len(set(f)) == 4: bm.faces.new(f)
    return bm
def torno(x, z, perfil, seg=12, bm=None):
    """Pieza torneada: perfil de (radio, y) de abajo hacia arriba."""
    bm = bm or bmesh.new(); A = []
    for r, y in perfil: A.append([bm.verts.new(B(x + r * math.cos(t * 2 * math.pi / seg), y, z + r * math.sin(t * 2 * math.pi / seg))) for t in range(seg)] if r > .05 else [bm.verts.new(B(x, y, z))])
    for a, b in zip(A, A[1:]):
        for t in range(seg):
            f = [a[t % len(a)], a[(t + 1) % seg % len(a)], b[(t + 1) % seg % len(b)], b[t % len(b)]]; f = list(dict.fromkeys(f))
            if len(f) > 2: bm.faces.new(f)
    return bm
def une(o, m): o.data.transform(m)

def sillon(n, x, w, t1, t2, alm):
    z0, z1 = 50, ZF - 3; bm = blanda(x + 4, x + w - 4, F - 9, F - 2.5, z0 + 2, z1, 1.5); objeto(n + '-base', bm, t1)
    for a in (x + 6, x + w - 8): objeto(n + '-pata', torno(a, z0 + 4, [(.9, F), (1.4, F - 3)], 6), 'oscuro')
    m = (w - 12) / 2
    for i in (0, 1):
        objeto(f'{n}-asiento{i}', blanda(x + 6 + i * m + .2, x + 6 + (i + 1) * m - .2, F - 15, F - 8, z0 - .5, z1 - 8, 2.6, 2.1, 1.5, .5, i), t2)
        objeto(f'{n}-respaldo{i}', blanda(x + 5 + i * m + .2, x + 6 + (i + 1) * m + (.6 if i else -.2), F - 29, F - 13, z1 - 12, z1 - 3, 3.2, 2.1, 1.8, .6, 4 + i), t2)
    for i, a in enumerate((x - .5, x + w - 7)): objeto(f'{n}-brazo{i}', blanda(a, a + 7.5, F - 21.5, F - 2.5, z0 - 1.5, z1, 3.4, 1.7, .5, .35, 8 + i), t1)
    objeto(n + '-atras', blanda(x + 2, x + w - 2, F - 27, F - 3, z1 - 4, z1, 1.5, 3), t1)
    for i, (a, t, g) in enumerate(alm):
        o = objeto(f'{n}-almohadon{i}', blanda(-6.5, 6.5, F - 6.5, F + 6.5, -2, 2, 1.8, 1.3, 2.2, .3, 12 + i), t); o.data.transform(Matrix.Translation(B(a, F - 21.2, 63)) @ Matrix.Rotation(g, 4, 'Y') @ Matrix.Rotation(-.35, 4, 'X'))
sillon('sillon-7b', 88, 60, 'azul', 'azul2', [(100, 'mostaza', .2), (134, 'rosa', -.5)]); sillon('sillon-7a', 1080, 60, 'marron', 'marron2', [])
def manta():
    """La manta de Ramírez, dejada caer sobre el sillón con la simulación de tela de Blender (a escala 1:50)."""
    K = 1 / 50.; ch = []
    for o in [o for o in OBJ if o.name.startswith('sillon-7a')]:
        c = o.copy(); c.data = o.data.copy(); c.data.transform(Matrix.Scale(K, 4)); E.collection.objects.link(c); c.modifiers.new('c', 'COLLISION'); c.collision.thickness_outer = .012; c.collision.cloth_friction = 25; ch.append(c)
    me = bpy.data.meshes.new('manta'); bm = bmesh.new(); bmesh.ops.create_grid(bm, x_segments=30, y_segments=34, size=.5); bm.to_mesh(me); bm.free(); o = bpy.data.objects.new('manta', me); E.collection.objects.link(o)
    o.data.transform(Matrix.Translation(B(1123, F - 36, 66) * K) @ Matrix.Rotation(.12, 4, 'Z') @ Matrix.Diagonal((32 * K, 46 * K, 1, 1)))
    m = o.modifiers.new('t', 'CLOTH'); s = m.settings; s.quality = 6; s.mass = .25; s.bending_stiffness = .25; s.tension_stiffness = s.compression_stiffness = 12; m.collision_settings.distance_min = .012; m.collision_settings.use_self_collision = True; m.point_cache.frame_end = 70
    for f in range(1, 71): E.frame_set(f)
    dg = bpy.context.evaluated_depsgraph_get(); me2 = bpy.data.meshes.new_from_object(o.evaluated_get(dg)); me2.transform(Matrix.Scale(50, 4)); bpy.data.objects.remove(o)
    for c in ch: bpy.data.objects.remove(c)
    E.frame_set(1); o = bpy.data.objects.new('manta', me2); E.collection.objects.link(o); viste(o, 'manta', 0, .5)
    print('manta', [round(v, 1) for v in (min(p.co.z for p in me2.vertices), max(p.co.z for p in me2.vertices))])
manta()
def cortina(n, x, w, sem):
    bm = bmesh.new(); N, M = 34, 26; V = []
    for j in range(M + 1):
        t = j / M; fila = []
        for i in range(N + 1):
            s = i / N; a = 1.3 + 1.5 * t; o = noise.noise(Vector((s * 3 + sem, t * 1.4, 2.))) * 2.2 * t
            fila.append(bm.verts.new(B(x + s * w + o * .6 + math.sin(t * 3) * .5, 92 + t * (F - 4 - 92) + noise.noise(Vector((s * 5, sem, 0))) * 1.2 * t, ZF - 7.5 - a * math.sin(s * math.pi * 9 + o) - t * 1.4)))
        V.append(fila)
    for j in range(M):
        for i in range(N): bm.faces.new((V[j][i], V[j][i + 1], V[j + 1][i + 1], V[j + 1][i]))
    objeto(n, bm, 'cortina', 0, .3)
cortina('cortina-izq', 100, 19, 1.); cortina('cortina-der', 174, 18, 5.)
def heladera(n, x, ori, t, corte):
    z0 = ZF - 24; uv = lambda a, y, z, nn: (ori[0] + min(max(a - x, .3), 22.7), ori[1] + min(max(y - 132, .3), 50.7)) if nn.y < -.6 else None
    objeto(n + '-cuerpo', blanda(x + .4, x + 22.6, 133, F - 1.5, z0 + 2.7, ZF - 1, 1), t, .12, 0); objeto(n + '-arriba', blanda(x, x + 23, 131.6, corte - .4, z0 - .6, z0 + 2.6, 1.55, 1.6, .3), t, .2, .15, uv); objeto(n + '-abajo', blanda(x, x + 23, corte + .4, F - 2.5, z0 - .6, z0 + 2.6, 1.55, 1.6, .3), t, .2, .15, uv)
    for a, b in ((corte - 12, corte - 3), (corte + 3, corte + 18)):
        objeto(n + '-manija', blanda(x + 18.7, x + 20.1, a, b, z0 - 3.4, z0 - 2.2, .55, 3), 'metal', .4, 0)
        for y in (a + 1, b - 1): objeto(n + '-soporte', blanda(x + 18.9, x + 19.9, y - .5, y + .5, z0 - 2.6, z0, .3, 3), 'metal', .4, 0)
heladera('heladera-7b', 343, HB, 'blanco', 149.5); heladera('heladera-7a', 1293, HA, 'crema', 151.5)
# el puf y las bolsas de basura
bm = torno(270, -84, [(0, F), (8.6, F), (10.6, F - 2), (11, F - 5), (10.2, F - 8), (7.6, F - 10.4), (3.5, F - 10.6), (0, F - 9.4)], 28)
for v in bm.verts: v.co += Vector((v.co.x - 270, v.co.y + 84, 0)) * .05 * math.sin(math.atan2(v.co.y + 84, v.co.x - 270) * 8) + Vector((0, 0, .6 * noise.noise(v.co * .2)))
objeto('puf', bm, 'puf')
def bolsa(n, x, z, r, sem):
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=3, radius=1)
    for v in bm.verts:
        p = v.co.copy(); a = math.atan2(p.y, p.x); q = max(0, p.z) ** 3; k = 1 + .22 * noise.noise(p * 1.7 + Vector((sem, 0, 0))) + .1 * abs(noise.noise(p * 5 + Vector((sem, 3, 0)))) + .07 * q * math.sin(a * 9)
        h = p.z * .72 if p.z < .86 else .62 + (p.z - .86) * 3.2; e = 1 if p.z < .86 else 1 + (p.z - .86) * 2
        v.co = B(x, F, z) + Vector((p.x * r * k * e, p.y * r * k * e, max(0, (h + .62) * r * k * .95)))
    objeto(n, bm, 'bolsa', .5, .6)
bolsa('bolsa-1', 690, -96, 10, 1.); bolsa('bolsa-2', 705, -88, 7.5, 7.)
def caja(n, x, z, w, h, d, giro, solapas):
    """Caja de mudanza con las solapas abiertas."""
    T = Matrix.Translation(B(x + w / 2, F, z + d / 2)) @ Matrix.Rotation(giro, 4, 'Z'); p = []
    def tabla(a, b, c, m=Matrix.Identity(4), t='carton'): bm = blanda(-a / 2, a / 2, F - b / 2, F + b / 2, -c / 2, c / 2, .25, 6); o = objeto(n, bm, t, 0, .4); o.data.transform(T @ m)
    tr = lambda a, b, c: Matrix.Translation((a, b, c))
    tabla(w, h, .7, tr(0, -d / 2, h / 2)); tabla(w, h, .7, tr(0, d / 2, h / 2)); tabla(.7, h, d, tr(-w / 2, 0, h / 2)); tabla(.7, h, d, tr(w / 2, 0, h / 2)); tabla(w, .6, d, tr(0, 0, .4)); tabla(3, h * .5, .2, tr(0, -d / 2 - .4, h * .75), 'cinta')
    for (a, b, eje, s), g in zip(((0, -d / 2, 'X', -1), (0, d / 2, 'X', 1), (-w / 2, 0, 'Y', -1), (w / 2, 0, 'Y', 1)), solapas):
        l = d * .45 if eje == 'X' else w * .35; m = tr(a, b, h) @ (Matrix.Rotation(-s * g, 4, 'X') if eje == 'X' else Matrix.Rotation(s * g, 4, 'Y')) @ tr(0, 0, l / 2); tabla(w - .8 if eje == 'X' else .6, l, .6 if eje == 'X' else d - .8, m)
caja('caja-1', 28, -74, 26, 17, 22, .06, (2.2, 1.0, 1.9, 1.2)); caja('caja-2', 33, -112, 20, 13, 18, -.12, (1.9, .6, 1.5, 2.1)); caja('caja-3', 1222, -96, 24, 15, 20, .1, (2.4, .9, 2.0, .7))
def silla(n, m):
    for a in (-6, 6):
        for b in (-5.5, 5.5): objeto(n, blanda(a - .9, a + .9, F - 14, F, b - .9, b + .9, .5, 5), 'madera').data.transform(m)
    objeto(n, blanda(-7.2, 7.2, F - 16, F - 14, -6.8, 6.8, .8, 3), 'madera').data.transform(m)
    for b in (-5.5, 5.5): objeto(n, blanda(-7, -5.2, F - 32, F - 15, b - .9, b + .9, .6, 5), 'madera').data.transform(m)
    for y in (30, 25.5, 21): objeto(n, blanda(-6.6, -5.6, F - y - 1.4, F - y + 1.4, -5.5, 5.5, .45, 5), 'madera').data.transform(m)
silla('silla-volcada', Matrix.Translation(B(1343, F - 7.2, 30)) @ Matrix.Rotation(.25, 4, 'Z') @ Matrix.Rotation(-math.pi / 2, 4, 'Y') @ Matrix.Translation((0, 0, -14)))
def planta(n, x, y, z, largo, cuantas, telas, alto, sem, ancho=2.4, tope=1e9):
    """Hojas de verdad: cada una con su nervadura, su doblez y su peso."""
    r = np.random.default_rng(sem); por = {t: bmesh.new() for t in telas}; tallos = bmesh.new()
    for i in range(cuantas):
        a = i * 2.39996 + r.uniform(-.3, .3); h = (i / cuantas) ** .8 * alto; e = r.uniform(.25, 1.0) * (1.25 - .6 * i / cuantas); l = largo * r.uniform(.7, 1.15); d = Vector((math.cos(a), math.sin(a), 0)); lado = Vector((-d.y, d.x, 0)); p = B(x, y - h * .8, z) + d * .5; s = math.pi / 2 - e; bm = por[telas[i % len(telas)]]; ant = None; N = 8
        for j in range(N + 1):
            t = j / N; w = ancho * math.sin(math.pi * min(1, max(0, (t - .22) / .78)) ** .75) + .18; dr = d * math.cos(s) + Vector((0, 0, math.sin(s))); up = lado.cross(dr); q = p.copy(); q.y = min(q.y, tope)
            f = [bm.verts.new(q + lado * w - up * w * .35), bm.verts.new(q), bm.verts.new(q - lado * w - up * w * .35)]
            if ant: bm.faces.new((ant[0], ant[1], f[1], f[0])); bm.faces.new((ant[1], ant[2], f[2], f[1]))
            ant = f; p += dr * l / N; s -= (1.9 / N) * (.35 + t) * r.uniform(.8, 1.2)
    tallos.free()
    for t, bm in por.items(): objeto(f'{n}-{t}', bm, t, .15, .4, None, 'hoja')
planta('planta-7b', 258, 168, 60, 18, 46, ('hoja', 'hoja2', 'hoja3'), 22, 3, 3.1, 82.5); planta('planta-pasillo', 806, 158, 66, 18, 72, ('hoja3', 'hoja', 'hoja2'), 42, 5, 3.1, 82.5)
for i, x in enumerate((494, 846)): planta(f'maceta-{i}', x, 172, -118, 17, 34, ('hoja3', 'hoja'), 8, 11 + i, 2.9)
# el revoque que se cayó con la humedad, papeles y un cable que cuelga del techo
def cascotes(n, x, z, cuantos, sem):
    r = np.random.default_rng(sem); bm = bmesh.new()
    for i in range(cuantos):
        s = r.uniform(.5, 2.4) * (1 - .5 * i / cuantos); a = r.uniform(0, 6.3); d = abs(r.normal(0, 9)); b2 = bmesh.new(); bmesh.ops.create_icosphere(b2, subdivisions=1, radius=1); m = Matrix.Translation(B(x + math.cos(a) * d, F - s * .3, min(80, z + math.sin(a) * d * .6))) @ Matrix.Rotation(r.uniform(0, 6), 4, 'Z') @ Matrix.Diagonal((s, s * r.uniform(.5, 1), s * r.uniform(.25, .5), 1)); me = bpy.data.meshes.new('t'); b2.to_mesh(me); b2.free(); me.transform(m); bm.from_mesh(me); bpy.data.meshes.remove(me)
    objeto(n, bm, 'revoque', 0, .3, None, False)
cascotes('cascotes-1', 1112, 34, 26, 1); cascotes('cascotes-2', 1296, 28, 18, 2); cascotes('cascotes-3', 1440, 62, 22, 3); cascotes('cascotes-4', 668, 74, 9, 4)
def bollo(n, x, z, r, sem):
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=2, radius=1)
    for v in bm.verts: v.co = B(x, F - r * .7, z) + v.co * r * (1 + .45 * noise.noise(v.co * 2.3 + Vector((sem, 0, 0))))
    objeto(n, bm, 'papel', 0, 0, None, False)
for i, (x, z, r) in enumerate(((1186, 30, 1.9), (1193, 41, 1.5), (718, 60, 1.8), (1390, 47, 1.7), (292, 52, 1.6))): bollo(f'bollo-{i}', x, z, r, i * 3.)
def cable(n, pts, g=.45):
    bm = bmesh.new(); ant = None
    for i, p in enumerate(pts):
        d = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized(); a = d.cross(Vector((0, 1, .1))).normalized(); b = d.cross(a); f = [bm.verts.new(p + (a * math.cos(t * 1.571) + b * math.sin(t * 1.571)) * g) for t in range(4)]
        if ant: [bm.faces.new((ant[t], ant[(t + 1) % 4], f[(t + 1) % 4], f[t])) for t in range(4)]
        ant = f
    objeto(n, bm, 'oscuro', .2, 0)
cable('cable-1', [B(1210 + 66 * t, 40 + 74 * t * (1 - t) + 2 * math.sin(t * 9), 40 + 22 * t) for t in np.linspace(0, 1, 28)]); cable('cable-2', [B(1468 + 3 * math.sin(t * 4), 39 + 34 * t, 30 + 5 * t) for t in np.linspace(0, 1, 16)])
bpy.context.view_layer.update()

# ---------- lo suelto: lo mueve la física de Godot, con el color en los vértices ----------
SU, datos_su = {}, []
def suelto(n, bm, color):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bmesh.ops.triangulate(bm, faces=bm.faces); i = sum(len(a) for a in datos_su)
    datos_su.append(np.array([[v.co.x, v.co.z, -v.co.y, *(lambda q: (q.x, q.z, -q.y))(f.normal if n != 'botella' else v.normal), *np.array(color(v.co, f.normal, f.calc_center_median())) / 255] for f in bm.faces for v in f.verts], '<f4')); SU[n] = [i, len(datos_su[-1])]; bm.free()
C0 = lambda h: h - F  # los perfiles se arman alrededor de y = 183, que es el cero
suelto('lata', torno(0, 0, [(0, F + 2.5), (1.2, F + 2.5), (1.5, F + 2.1), (1.5, F - 2.), (1.15, F - 2.5), (1.05, F - 2.3), (0, F - 2.3)], 12), lambda p, n, c: (178, 180, 186) if abs(c.z) > 1.9 else (236, 232, 222) if abs(c.z + .2) < .1 else (178, 52, 46))
suelto('botella', torno(0, 0, [(0, F + 4.6), (1.3, F + 5), (1.55, F + 4.6), (1.55, F), (1.5, F - 1), (.62, F - 2.6), (.55, F - 4.4), (.72, F - 4.5), (.72, F - 5), (0, F - 5)], 12), lambda p, n, c: (214, 204, 170) if -4.4 < c.z < -.2 and abs(n.z) < .3 else (62, 104, 66))
bm = blanda(-4.5, 4.5, F - 1, F - .72, -3.5, 3.5, .1, 9); blanda(-4.5, 4.5, F + .72, F + 1, -3.5, 3.5, .1, 9, bm=bm); blanda(-4.2, 4.1, F - .7, F + .7, -3.2, 3.2, .1, 9, bm=bm); blanda(-4.6, -4.2, F - 1, F + 1, -3.5, 3.5, .1, 9, bm=bm); suelto('libro', bm, lambda p, n, c: (222, 212, 186) if abs(c.z) < .7 and c.x > -4.2 else (255, 255, 255))
bm = blanda(-7, 7, F - 5.5, F + 5.5, -6, 6, .5, 3, -.25, .2, 2); suelto('caja', bm, lambda p, n, c: (204, 176, 128) if abs(c.x) < 1.3 and abs(n.x) < .5 else (150, 112, 72) if n.z < -.5 else (170, 130, 84))
np.concatenate(datos_su).tofile(f'{D}/datos/sueltos.bin'); json.dump(SU, open(f'{D}/datos/sueltos.json', 'w'))

# ---------- la luz ----------
im = bpy.data.images.load(f'{D}/arte/atlas-piso7.png'); mapa = bpy.data.images.new('luz', LW, LH, float_buffer=True)
mat = bpy.data.materials.new('atlas'); mat.use_nodes = True; nt = mat.node_tree; nt.nodes.clear(); N = lambda t: nt.nodes.new('ShaderNode' + t)
sal, dif, tr, mx, tx, um, lm, u2 = N('OutputMaterial'), N('BsdfDiffuse'), N('BsdfTransparent'), N('MixShader'), N('TexImage'), N('UVMap'), N('TexImage'), N('UVMap'); um.uv_map = 'atlas'; u2.uv_map = 'luz'; tx.image = im; tx.interpolation = 'Closest'; lm.image = mapa
for a, b in ((um.outputs[0], tx.inputs[0]), (u2.outputs[0], lm.inputs[0]), (tx.outputs[0], dif.inputs[0]), (tx.outputs[1], mx.inputs[0]), (tr.outputs[0], mx.inputs[1]), (dif.outputs[0], mx.inputs[2]), (mx.outputs[0], sal.inputs[0])): nt.links.new(a, b)
nt.nodes.active = lm
fijos = [q for g, q in queda if g['tipo'] == 'fijo']; movil = [(g, [q for h, q in queda if h is g]) for g in grupos if g['tipo'] != 'fijo']
# cada cuadrilátero de la base tiene su rectángulo en el mapa de luz
rec = []
for k, q in enumerate(fijos):
    p = q[:, :3].astype(float); e = p[1:] - p[0]; u = e[np.argmax((e ** 2).sum(1))]; lu = np.linalg.norm(u); u = u / max(lu, 1e-6)
    if lu < 1e-3: rec.append((k, 0, 0, p[:, :2] * 0)); continue
    # si los lados son rectos, conviene seguir un lado y no la diagonal
    L = sorted((np.linalg.norm(v), i) for i, v in enumerate(e) if np.linalg.norm(v) > 1e-3); u = e[L[0][1]] / L[0][0]; w = max((v - u * (v @ u) for v in e), key=np.linalg.norm); w = w / max(np.linalg.norm(w), 1e-6)
    c = np.stack([(p - p[0]) @ u, (p - p[0]) @ w], 1); c -= c.min(0); t = np.maximum(1, np.ceil(c.max(0) * DENS)); c = c / np.maximum(c.max(0), 1e-6) * t; rec.append((k, int(t[0]), int(t[1]), c))
uv2 = np.zeros((len(fijos), 6, 2)); x = y = h = 1
for k, a, b, c in sorted(rec, key=lambda r: -max(1, min(r[1], r[2]))):
    if a < b: a, b, c = b, a, c[:, ::-1]
    if x + a + 3 > LW: x = 1; y += h; h = 0
    uv2[k] = c + (x + .5, y + .5); x += a + 3; h = max(h, b + 3)
print('mapa de luz: filas usadas', y + h, 'de', LH); assert y + h < LH
me = bpy.data.meshes.new('piso'); P = np.stack([q[:, :3] for q in fijos]).reshape(-1, 3); NO = np.stack([q[:, 5:8] for q in fijos]).reshape(-1, 3); W = P[:, [0, 2, 1]] * (1, 1, -1); gn = np.cross(W[1::3] - W[::3], W[2::3] - W[::3]); al = (gn * (NO[::3][:, [0, 2, 1]] * (1, 1, -1))).sum(1) >= 0
me.from_pydata([B(*p) for p in P.tolist()], [], [(i, i + 1, i + 2) if al[i // 3] else (i, i + 2, i + 1) for i in range(0, len(P), 3)]) # que cada cara mire para donde dice su normal
for nom, dat in (('atlas', np.stack([q[:, 3:5] for q in fijos]).reshape(-1, 2) / 2048), ('luz', uv2.reshape(-1, 2) / (LW, LH))): l = me.uv_layers.new(name=nom); dat = np.stack([dat[:, 0], 1 - dat[:, 1]], 1)[[l2.vertex_index for l2 in me.loops]]; l.data.foreach_set('uv', dat.astype('f').ravel())
me.uv_layers['luz'].active = True; me.uv_layers['luz'].active_render = True; piso = bpy.data.objects.new('piso', me); E.collection.objects.link(piso); me.materials.append(mat)
for o in OBJ: o.data.materials.clear(); o.data.materials.append(mat)
def foco(n, p, e, c, tam=None):
    l = bpy.data.lights.new(n, 'AREA' if tam else 'POINT'); l.energy = e; l.color = c; o = bpy.data.objects.new(n, l); o.location = p; E.collection.objects.link(o)
    if tam: l.shape = 'RECTANGLE'; l.size, l.size_y = tam; o.rotation_euler = (math.pi, 0, 0)
    else: l.shadow_soft_size = 3
    return o
# la luna: el rectángulo que dibuja en el piso es el que alumbra la pieza de rebote (el rayo directo lo calcula el juego)
LUNAS = []
for i, (x, y, w, h, c) in enumerate(((118, 100, 56, 46, (.62, .62, 1.)), (1190, 115, 50, 29, (.72, .66, 1.)))):
    k = (F - y - h / 2) / 80; LUNAS.append(foco(f'luna-{i}', B(x + w / 2 - 34 * k, F - 1, ZF - 150 * k), .42 * math.pi * w * h, c, (w, h * 1.8)))
SALIDA = foco('salida', B(890, 103, ZF - 16), 4e4, (.2, 1., .5))
E.render.engine = 'CYCLES'; cy = E.cycles; cy.device = 'CPU'; cy.samples = MUESTRAS; cy.max_bounces = 4; cy.use_denoising = False; w = bpy.data.worlds.new('w'); E.world = w; w.light_settings.distance = 46; b = E.render.bake; b.margin = 2; b.use_clear = True; cy.sample_clamp_indirect = 4
bpy.ops.object.select_all(action='DESELECT')
partes = [(o, len(o.data.vertices)) for o in OBJ]
for o in OBJ: o.data.color_attributes.new('luz', 'FLOAT_COLOR', 'POINT')
def hornea(tipo, pasa=None):
    r = {}
    for ob, meta in ((piso, 'IMAGE_TEXTURES'), (junto, 'VERTEX_COLORS')):
        bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active = ob; b.target = meta
        if meta == 'IMAGE_TEXTURES': bpy.ops.object.bake(type=tipo, **({'pass_filter': pasa} if tipo == 'DIFFUSE' else {})); r['i'] = np.array(mapa.pixels[:], 'f').reshape(LH, LW, 4)[::-1, :, :3].copy()
        else:
            bpy.ops.object.bake(type=tipo, **({'pass_filter': pasa} if tipo == 'DIFFUSE' else {})); a = np.empty(len(ob.data.vertices) * 4, 'f'); ob.data.color_attributes['luz'].data.foreach_get('color', a); r['v'] = a.reshape(-1, 4)[:, :3].copy()
    return r
bpy.ops.wm.save_as_mainfile(filepath=f'{D}/modelos/piso7.blend', compress=True) # antes de juntar todo: cada mueble queda como un objeto aparte
info = {o.name: (o['brillo'], o['relieve']) for o in OBJ}
nv = 0; mf = []
for o in OBJ: mf += [info[o.name]] * len(o.data.vertices)
for o in OBJ: o.select_set(True)
bpy.context.view_layer.objects.active = OBJ[0]; junto = OBJ[0]; bpy.ops.object.join(); jm = junto.data; jm.color_attributes.active_color = jm.color_attributes['luz']; mf = np.array(mf, 'f')
ao = hornea('AO'); 
def luces(l, s):
    for o in l: o.hide_render = not s
luces([SALIDA], False); reb = hornea('DIFFUSE', {'DIRECT', 'INDIRECT'}); luces(LUNAS, False); luces([SALIDA], True); r2 = hornea('DIFFUSE', {'INDIRECT'}); reb = {k: reb[k] + r2[k] for k in reb}
print('rebote: máximo', reb['i'].max((0, 1)), 'percentil 99', np.percentile(reb['i'], 99, (0, 1)), 'ao medio', ao['i'].mean())
G = float(os.environ.get('GANA', 1)); cod = lambda c: np.sqrt(np.clip(c * G, 0, 1))
def alisa(a): # saca el grano que deja el cálculo con pocas muestras
    n = np.pad(a, ((1, 1), (1, 1), (0, 0)), 'edge'); return np.median(np.stack([n[1 + i:n.shape[0] - 1 + i, 1 + j:n.shape[1] - 1 + j] for i in (-1, 0, 1) for j in (-1, 0, 1)]), 0)
rgba = np.dstack([cod(alisa(reb['i'])), np.clip(ao['i'][..., :1], 0, 1)]); Image.fromarray((rgba * 255 + .5).astype(np.uint8), 'RGBA').save(f'{D}/arte/luz-piso7.png')

# ---------- salida: 18 números por vértice (los 12 de la base, el lugar en el mapa de luz y la luz del vértice) ----------
def arma(q12, u, l): return np.concatenate([q12.reshape(-1, 12), u.reshape(-1, 2), l.reshape(-1, 4)], 1).astype('<f4')
sale, gr, i = [], [], 0
def suma(a, g):
    global i
    sale.append(a); gr.append({'i': i, 'n': len(a), **g}); i += len(a)
fq = np.stack(fijos); suma(arma(fq, uv2, np.tile([0, 0, 0, -1.], (len(fq) * 6, 1))), {'hx': 0, 'hz': 0, 'vel': 5, 'tipo': 'fijo'})
jm.calc_loop_triangles(); uvl = jm.uv_layers['atlas'].data; filas, luces = [], []
vl = np.concatenate([cod(reb['v']), np.clip(ao['v'][:, :1], 0, 1)], 1); hj = mf[:, 0] == np.float32(.15); vl[hj, 3] = .45 + .55 * vl[hj, 3] # las hojas dejan pasar algo de luz
for t in jm.loop_triangles:
    for li in t.loops:
        vi = jm.loops[li].vertex_index; v = jm.vertices[vi]; n = v.normal if t.use_smooth else t.normal; u = uvl[li].uv; filas.append((v.co.x, F - v.co.z, v.co.y, u.x * 2048, (1 - u.y) * 2048, n.x, -n.z, n.y, 0, mf[vi, 0], 1, mf[vi, 1])); luces.append(vl[vi])
m = np.array(filas); suma(arma(m, np.zeros((len(m), 2)), np.array(luces)), {'hx': 0, 'hz': 0, 'vel': 5, 'tipo': 'muebles'})
for g, qs in movil: q = np.stack(qs); suma(arma(q, np.zeros((len(q) * 6, 2)), np.tile([0, 0, 0, 1.], (len(q) * 6, 1))), {k: g[k] for k in ('hx', 'hz', 'vel', 'tipo')})
np.concatenate(sale).tofile(f'{D}/datos/piso7.malla.bin'); json.dump({'ancho': 18, 'luz': [LW, LH], 'grupos': gr}, open(f'{D}/datos/piso7.grupos.json', 'w'))
print('caras dadas vuelta', int((~al).sum()), 'de', len(al)); print('triángulos', i // 3, 'de Blender', len(m) // 3)
