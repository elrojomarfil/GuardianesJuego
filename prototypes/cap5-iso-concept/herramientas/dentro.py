# PROTOTYPE - NOT FOR PRODUCTION
"""Las piezas con las que hospital.py arma el lugar (las mismas del piso 7): caras, cajas, tubos, choques, y el paso a Blender. Metros, ejes de Godot (x este, y arriba, z sur).
Cada vértice lleva en su segundo juego de uv la capa de la textura (más cuánto prende, de 0 a 0,9) y la altura de abajo de su pieza, para poder bajar las paredes."""
import math, os, sys
import bpy
import numpy as np
AQUI = os.path.dirname(os.path.abspath(__file__)); RAIZ = os.path.join(AQUI, '..'); sys.path.insert(0, AQUI)
import dentro_arte as arte
from dentro_arte import CAPAS, COSAS, LISOS
PIEZAS = {}; CHOCA = []; _en = ['fijo']; _y = [0.]; _M = [(0., 0., 1., 0.)]; _base = [0.]; _prende = [0.]
def en(n): _en[0] = n
class prende:
    def __init__(s, k): s.k = k
    def __enter__(s): s.a = _prende[0]; _prende[0] = s.k
    def __exit__(s, *_): _prende[0] = s.a
class con:
    def __init__(s, x, z, giro=0.): g = math.radians(giro); s.m = (x, z, math.cos(g), math.sin(g))
    def __enter__(s):
        ox, oz, c, q = _M[-1]; x, z, c2, q2 = s.m; _M.append((ox + x * c + z * q, oz - x * q + z * c, c * c2 - q * q2, q * c2 + c * q2))
    def __exit__(s, *_): _M.pop()
def W(x, z): ox, oz, c, q = _M[-1]; return ox + x * c + z * q, oz - x * q + z * c
def liso(h):
    if h not in LISOS: LISOS.append(h)
    i = LISOS.index(h); return [((i % 16 * 8 + 2 + 4 * (k in (1, 2))) / 128, 1 - (i // 16 * 8 + 2 + 4 * (k in (2, 3))) / 128) for k in range(4)]
def cara(P, mat, uv=None, u=None, desde=None):
    """Puntos en orden contrario al reloj vistos de afuera. mat: una capa, una cosa ('@foto') o un color en hexadecimal."""
    P = [np.array(p, float) for p in P]; n = np.cross(P[1] - P[0], P[2] - P[0]); n /= max(np.linalg.norm(n), 1e-9)
    if mat[0] == '@': x, y, w, h, c = COSAS[mat[1:]]; uv = [(x / 128, 1 - (y + h) / 128), ((x + w) / 128, 1 - (y + h) / 128), ((x + w) / 128, 1 - y / 128), (x / 128, 1 - y / 128)]
    elif mat not in CAPAS: q = liso(mat); uv = [q[k % 4] for k in range(len(P))]; c = 'lisos'
    else:
        c = mat
        if uv is None:
            if u is None: u = np.array((n[2], 0, -n[0])) if abs(n[1]) < .9 else np.array((1., 0, 0))
            u = np.array(u, float) / np.linalg.norm(u); v = np.cross(n, u); w = 26 / 128; ref = np.array(desde if desde else (0, _y[0], 0), float); uv = [((p - ref) @ u * w, (p - ref) @ v * w) for p in P]
    Q = []
    for p in P: x, z = W(p[0], p[2]); Q.append(np.array((x, p[1], z)))
    PIEZAS.setdefault(_en[0], []).append((Q, uv, CAPAS.index(c) + min(.9, _prende[0]), _base[0]))
def caja(x, y, z, w, a, f, mat, giro=0., tapa=None, incl=0., frente=None, lados='tfbdi', todas=None):
    g, i = math.radians(giro), math.radians(incl); q = []
    for sx, sy, sz in ((-1, 0, -1), (1, 0, -1), (1, 0, 1), (-1, 0, 1), (-1, 1, -1), (1, 1, -1), (1, 1, 1), (-1, 1, 1)):
        px, py, pz = sx * w / 2, sy * a, sz * f / 2; py, pz = py * math.cos(i) - pz * math.sin(i), py * math.sin(i) + pz * math.cos(i); q.append((x + px * math.cos(g) + pz * math.sin(g), y + py, z - px * math.sin(g) + pz * math.cos(g)))
    t = tapa or mat; eje = (math.cos(g), 0, -math.sin(g))
    if incl or y > .6: lados += 'p'
    if 't' in lados: cara([q[7], q[6], q[5], q[4]], t, u=eje)
    if 'f' in lados: cara([q[3], q[2], q[6], q[7]], frente or mat)
    if 'b' in lados: cara([q[1], q[0], q[4], q[5]], mat)
    if 'd' in lados: cara([q[2], q[1], q[5], q[6]], mat)
    if 'i' in lados: cara([q[0], q[3], q[7], q[4]], mat)
    if 'p' in lados: cara([q[0], q[1], q[2], q[3]], t, u=eje)
def tubo(a, b, ra, rb, mat, n=7, tapa=None, tapas=True):
    a, b = np.array(a, float), np.array(b, float); e = b - a; e /= np.linalg.norm(e); u = np.cross(e, (0, 0, 1.) if abs(e[2]) < .9 else (1., 0, 0)); u /= np.linalg.norm(u); v = np.cross(e, u); P = lambda k, r, o: o + (math.cos(k / n * math.tau) * u + math.sin(k / n * math.tau) * v) * r
    for k in range(n): cara([P(k, ra, a), P(k + 1, ra, a), P(k + 1, rb, b), P(k, rb, b)], mat)
    if tapas: cara([P(k, rb, b) for k in range(n)], tapa or mat)
def bola(c, r, mat, n=5, m=8):
    r = np.broadcast_to(r, 3); P = lambda i, k: np.array(c) + r * (math.sin(math.pi * i / n) * math.cos(math.tau * k / m), math.cos(math.pi * i / n), math.sin(math.pi * i / n) * math.sin(math.tau * k / m))
    for i in range(n):
        for k in range(m): q = [P(i, k), P(i, k + 1), P(i + 1, k + 1), P(i + 1, k)]; cara(q if 0 < i < n - 1 else [q[0], q[2], q[3]] if i == 0 else [q[0], q[1], q[2]], mat)
def mancha(x, z, r, mat, y=.012, n=11, sem=0): # un charco en el piso
    q = np.random.default_rng(sem or int(x * 100 + z * 7)); n = 34; a_, b_, c_ = q.uniform(0, 6.28, 3); R = [r * (.9 + .13 * math.sin(2 * u + a_) + .09 * math.sin(3 * u + b_) + .05 * math.sin(7 * u + c_)) for u in (k / n * math.tau for k in range(n))]; cara([(x + R[k] * math.cos(-k / n * math.tau), y, z + R[k] * math.sin(-k / n * math.tau)) for k in range(n)], mat)
def choca(x, z, w, f, alto): # w y f en el lugar de con(); solo giros de a 90
    X, Z = W(x, z); c = abs(_M[-1][2]) > .5; w, f = (w, f) if c else (f, w); CHOCA.append((X - w / 2, Z - f / 2, X + w / 2, Z + f / 2, alto))

# ---------- Blender ----------
B = lambda p: (p[0], -p[2], p[1])
def objeto(nombre, L):
    V, F, UV, U2 = [], [], [], []
    for P, uv, capa, base in L: n = len(V); V += [B(p) for p in P]; F.append(tuple(range(n, n + len(P)))); UV += uv; U2 += [(capa, 1 - base)] * len(P)
    me = bpy.data.meshes.new(nombre); me.from_pydata(V, [], F)
    for n, q in (('uv', UV), ('capa', U2)): me.uv_layers.new(name=n).data.foreach_set('uv', np.array(q, 'f4').ravel())
    me.materials.append(bpy.data.materials.get('piso') or bpy.data.materials.new('piso')); me.update(); ob = bpy.data.objects.new(nombre, me); bpy.context.scene.collection.objects.link(ob); return ob
def exporta(nombre):
    ruta = f'{RAIZ}/modelos/{nombre}.glb'; bpy.ops.export_scene.gltf(filepath=ruta, export_format='GLB', export_yup=True, export_animations=False, export_materials='EXPORT', export_image_format='NONE'); print(nombre, os.path.getsize(ruta) // 1024, 'KB', sum(len(o.data.polygons) for o in bpy.data.objects), 'caras')
