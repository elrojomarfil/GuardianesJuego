# PROTOTYPE - NOT FOR PRODUCTION
"""El Conglomerado y los tres que se despegan, para verlos desde arriba: el mismo modelo y las mismas animaciones del juego publicado (src/godot-piso7/herramientas/conglomerado*.py,
que copian la lámina de Cris), con menos caras, el color en los vértices y los forúnculos sueltos por grupo, para apagarlos de a uno.
    python herramientas/conglomerado.py conglomerado.blend     jefe.glb
    python herramientas/conglomerado.py                        suelta_mujer.glb, suelta_medio.glb y suelta_parado.glb"""
import importlib.util, json, math, os, sys
sys.dont_write_bytecode = True
AQUI = os.path.dirname(os.path.abspath(__file__)); VIEJO = os.path.join(AQUI, '..', '..', '..', 'src', 'godot-piso7', 'herramientas')
sys.path[:] = [p for p in sys.path if os.path.abspath(p or '.') != AQUI]
sys.path.insert(0, VIEJO)
import conglomerado as c, conglomerado_anda as an, conglomerado_sueltos as su
sys.path.append(AQUI)
import pasa
import bpy
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from scipy.spatial import cKDTree
GRUPOS = {"pierna": [31, 32], "panza": [24, 25, 26, 27, 28, 29, 30, 33], "brazo": [19, 20, 21, 22, 23], "lomo": [13, 14, 15, 16, 17, 18, 34], "hombro": list(range(13))} # los del juego
CHICO = .78 # el del juego mide seis metros con los brazos: desde arriba taparía media morgue

def lee(ob):
    me = ob.data; n = len(me.vertices); V = np.empty(n * 3, 'f4'); me.vertices.foreach_get('co', V); C = np.empty(n * 4, 'f4'); me.attributes['color'].data.foreach_get('color', C); Q = np.empty(n * 4, 'f4'); me.attributes['datos'].data.foreach_get('color', Q); W = np.zeros(n, 'f4')
    if 'quien' in me.attributes: me.attributes['quien'].data.foreach_get('value', W)
    F = np.empty(len(me.polygons) * 3, 'i4'); me.polygons.foreach_get('vertices', F); nom = [g.name for g in ob.vertex_groups]
    return V.reshape(-1, 3), F.reshape(-1, 3), C.reshape(-1, 4)[:, :3], Q.reshape(-1, 4), np.round(W).astype(int), nom, me
def achica(V, F, cuantas):
    me = bpy.data.meshes.new('t'); me.from_pydata(V.tolist(), [], F.tolist()); o = bpy.data.objects.new('t', me); bpy.context.scene.collection.objects.link(o); m = o.modifiers.new('d', 'DECIMATE'); m.ratio = min(1., cuantas / len(F)); m.use_collapse_triangulate = True
    e = o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh(); v = np.array([q.co[:] for q in e.vertices]); f = [tuple(p.vertices) for p in e.polygons]; o.to_mesh_clear(); bpy.data.objects.remove(o); return v, f
def hueco(V, F, N, largo=16.):
    """Cuánto cielo ve cada punto: las arrugas y lo de abajo, más oscuro."""
    t = BVHTree.FromPolygons([Vector(v) for v in V], F); r = np.random.default_rng(2); D = r.normal(size=(26, 3)); D /= np.linalg.norm(D, axis=1, keepdims=True); s = np.zeros(len(V))
    for i, (v, n) in enumerate(zip(V, N)):
        k = 0; q = 0
        for d in D:
            d = d if d @ n > 0 else -d; q += 1; h = t.ray_cast(Vector(v + n * .35), Vector(d), largo); k += 1. if h[0] is None else (h[3] / largo) ** .7
        s[i] = k / q
    return s
def normales(V, F):
    N = np.zeros_like(V); f = np.array(F); n = np.cross(V[f[:, 1]] - V[f[:, 0]], V[f[:, 2]] - V[f[:, 0]]); [np.add.at(N, f[:, k], n) for k in range(3)]; return N / np.maximum(1e-6, np.linalg.norm(N, axis=1, keepdims=True))
def pasa_todo(nombre, partes, huesos, anims, esc, posa):
    """partes: nombre: (V, F, pesos, color por vértice). anims: nombre: (cuántos cuadros, por segundo, si da la vuelta)."""
    pasa.limpia(); ar = pasa.esqueleto(nombre, list(huesos))
    for n, (V, F, H, C) in partes.items(): f = np.array(F); pasa.cuerpo(n, ar, V * esc, F, H, C[f].mean(1))
    for a, (n, fps, vuelve) in anims.items():
        L = []
        for i in list(range(n)) + ([0] if vuelve else []):
            s = posa(a, i); O = {}
            for h in huesos: M = np.eye(4); M[:3, :3] = s.G[h]; M[:3, 3] = (s.N[h] - s.G[h] @ huesos[h][1]) * esc; O[h] = M
            L.append(O)
        pasa.anima(ar, a, L, fps)
    pasa.guarda(nombre)
def junta(ob, caras):
    V, F, C, Q, W, nom, me = lee(ob); nodulo = Q[:, 2] > .5; P = {}; q = W[F[:, 0]]; limpio = ~nodulo[F].any(1)
    print(len(F), 'caras,', nodulo.sum(), 'puntos de forúnculos', np.bincount(W))
    for k in np.unique(q):
        f = F[(q == k) & limpio]; u, i = np.unique(f, return_inverse=True); v, g = achica(V[u], i.reshape(-1, 3), caras * len(f) / limpio.sum()); _, j = cKDTree(V[u]).query(v, k=4); H = []
        for a in j[:, 0]: w = {nom[x.group]: x.weight for x in me.vertices[int(u[a])].groups if x.weight > .02}; t = sum(w.values()) or 1; H.append({n: z / t for n, z in w.items()} or {'raiz': 1.})
        col = C[u][j].mean(1); luz = Q[u][j, 1].mean(1); s = hueco(v, g, normales(v, g)); col = np.clip(col * (.42 + .85 * s[:, None] ** 1.1) * 1.18, 0, 1); P['cuerpo' if k == 0 else f'pegado{k}'] = (v, g, H, col)
    return P
def jefe(blend):
    bpy.ops.wm.open_mainfile(filepath=blend); ob = bpy.data.objects['conglomerado']; b = bpy.data.objects['huesos'].data.bones; h = {x.name: (x.parent.name if x.parent else None, np.array(x.head_local), np.array(x.tail_local)) for x in b}; nodos = json.loads(ob['nodos']); P = junta(ob, 15000)
    for g, l in GRUPOS.items():
        V, F, H, C = [], [], [], []
        for i in l:
            p, hs, ws, r = nodos[i]; v, f = c.bolita(np.array(p) + (0, .5 * r, 0), np.array((r, r * .8, r)) * 1.12, 7); n = sum(map(len, V)); V.append(v); F += [tuple(int(q) + n for q in t) for t in f]; t = sum(ws); H += [{a: w / t for a, w in zip(hs, ws) if w > .02}] * len(v); d = (v - np.array(p)) / r; C.append(np.clip(np.array((.30, .88, .50)) * (.72 + .45 * np.clip(d[:, 2:3], -.4, 1)), 0, 1))
        P['nod_' + g] = (np.concatenate(V), F, H, np.concatenate(C))
    pasa_todo('jefe', P, h, {a: (n, an.FPS[a], a in an.CICLO) for a, (n, _) in an.POSES.items()}, CHICO, lambda a, i: an.posa(a, i, h)[0])
def sueltos():
    for q in su.QUIEN:
        bpy.ops.wm.read_factory_settings(use_empty=True); c.arma(su.modela(q)); b = bpy.data.objects['huesos'].data.bones; h = {x.name: (x.parent.name if x.parent else None, np.array(x.head_local), np.array(x.tail_local)) for x in b}; ob = next(o for o in bpy.data.objects if o.type == 'MESH'); P = junta(ob, 3600)
        V, F, C, Q, W, nom, me = lee(ob); nd = Q[:, 2] > .5; f = F[nd[F].all(1)]
        if len(f): u, i = np.unique(f, return_inverse=True); P['nod'] = (V[u], [tuple(map(int, t)) for t in i.reshape(-1, 3)], [{nom[x.group]: 1. for x in list(me.vertices[int(a)].groups)[:1]} for a in u], np.tile((.30, .88, .50), (len(u), 1)))
        pasa_todo('suelta_' + q, P, h, {a: (n, su.FPS[a], a == 'anda') for a, n in su.N_.items()}, 1., lambda a, i: su.posa(q, a, i, h)[0])
if __name__ == '__main__': jefe(sys.argv[1]) if len(sys.argv) > 1 else sueltos()
