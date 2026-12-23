"""Lo que comparten modelar.py (el piso) y modelar_piezas.py (las piezas en primera persona): texturas y formas para Blender.
Medidas del juego: x a la derecha, y hacia abajo (el piso es 183), z hacia el fondo. En Blender: (x, z, 183 - y)."""
import math, os
import bpy, bmesh
import numpy as np
from mathutils import Vector, noise, Matrix
D = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
F = 183.
rng = np.random.default_rng(7)
bpy.ops.wm.read_factory_settings(use_empty=True)
E = bpy.context.scene
B = lambda x, y, z: Vector((x, z, F - y))
ATLAS = {'im': None, 'lado': 2048, 'y0': 1668, 'n': 0}; PAR = {} # la imagen, su lado, desde qué fila van los parches de 96 x 96 y cuántos hay
def parche(nombre, c, tipo='tela', f=.1):
    i = ATLAS['n']; ATLAS['n'] += 1; c0 = ATLAS['lado'] // 100; x, y = 2 + i % c0 * 100, ATLAS['y0'] + i // c0 * 100; PAR[nombre] = (x, y); c = np.array(c, float); n = np.ones((98, 98))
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
    ATLAS['im'][y - 1:y + 97, x - 1:x + 97] = np.dstack([q, np.full((98, 98), 255)]).astype(np.uint8)

# ---------- modelado ----------
OBJ = []
def objeto(nombre, bm, tela, brillo=0., relieve=.35, uv=None, suave=True, esc=1.):
    """Pasa un bmesh a la escena. uv: función (x, y, z, n) → píxel del atlas; si no, proyecta el parche por el lado que mira cada cara."""
    me = bpy.data.meshes.new(nombre); bmesh.ops.recalc_face_normals(bm, faces=bm.faces) if suave != 'hoja' else None
    bm.to_mesh(me); bm.free(); o = bpy.data.objects.new(nombre, me); E.collection.objects.link(o); viste(o, tela, brillo, relieve, uv, suave, esc); return o
def viste(o, tela, brillo=0., relieve=.35, uv=None, suave=True, esc=1.):
    me = o.data; me.transform(o.matrix_world); o.matrix_world = Matrix.Identity(4); px, py = PAR[tela]; v = np.array([w.co[:] for w in me.vertices]); mn = v.min(0)
    L = me.uv_layers.get('atlas') or me.uv_layers.new(name='atlas')
    for p in me.polygons:
        p.use_smooth = bool(suave); n = p.normal; e = max(range(3), key=lambda i: abs(n[i]))
        for li in p.loop_indices:
            c = me.vertices[me.loops[li].vertex_index].co; r = uv and uv(c.x, F - c.z, c.y, n)
            if not r: q = (c - Vector(mn)) * esc; a, b = {0: (q.y, q.z), 1: (q.x, q.z), 2: (q.x, q.y)}[e]; r = (px + min(a, 95.5), py + 95.5 - min(b, 95))
            L.data[li].uv = (r[0] / ATLAS['lado'], 1 - r[1] / ATLAS['lado'])
    o['brillo'], o['relieve'], o['emite'] = brillo, relieve, 0.; OBJ.append(o)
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

def tubo(pts, g=.45, lados=4):
    """Un cable, un tallo o una soga que sigue una lista de puntos. g: grosor, o una función del avance (0 a 1)."""
    bm = bmesh.new(); ant = None; n = lados
    for i, p in enumerate(pts):
        d = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized(); a = d.cross(Vector((0, 1, .1))).normalized(); b = d.cross(a); r = g(i / (len(pts) - 1)) if callable(g) else g; f = [bm.verts.new(p + (a * math.cos(t * 2 * math.pi / n) + b * math.sin(t * 2 * math.pi / n)) * r) for t in range(n)]
        if ant: [bm.faces.new((ant[t], ant[(t + 1) % n], f[(t + 1) % n], f[t])) for t in range(n)]
        ant = f
    return bm
def cable(n, pts, g=.45): objeto(n, tubo(pts, g), 'oscuro', .2, 0)
