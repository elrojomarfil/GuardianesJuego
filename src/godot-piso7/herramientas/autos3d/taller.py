"""El taller de los autos en 3D: arma en Blender la carrocería, los vidrios, las ruedas y las piezas, a medida real (en metros).
La carrocería sale de su contorno de costado, su ancho visto de arriba y la forma de su sección; después se le abren las ruedas y las ventanillas.
Ejes: x a lo largo (0 en la cola, la trompa adelante), y a lo ancho (0 en el medio), z hacia arriba (0 en el piso)."""
import math
import bpy
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from mathutils.geometry import delaunay_2d_cdt

MATS = {}


def material(nombre, color, metal=0., aspero=.4, vidrio=0., luz=0.):
    """Un material de Blender. El color va en sRGB de 0 a 255; el dibujo en pixel art (retrato.py) usa el mismo."""
    if nombre in MATS: return MATS[nombre]
    m = bpy.data.materials.new(nombre); m.use_nodes = True; b = m.node_tree.nodes['Principled BSDF']; lin = [((c / 255 + .055) / 1.055) ** 2.4 if c > 10 else c / 3294 for c in color]
    b.inputs['Base Color'].default_value = (*lin, 1); b.inputs['Metallic'].default_value = metal; b.inputs['Roughness'].default_value = aspero; m.diffuse_color = (*lin, 1 - vidrio * .7)
    if vidrio: b.inputs['Alpha'].default_value = 1 - vidrio * .75
    if luz: b.inputs['Emission Color'].default_value = (*lin, 1); b.inputs['Emission Strength'].default_value = luz
    m['srgb'] = [float(c) for c in color]; m['tipo'] = 'vidrio' if vidrio else 'llanta' if metal and aspero > .2 else 'cromo' if metal > .5 else 'luz' if luz else 'chapa' if aspero < .35 else 'mate'; MATS[nombre] = m; return m


def basicos(color):
    """Los materiales que comparten todos. color: el de la chapa."""
    MATS.clear(); material('chapa', color, 0, .25); material('vidrio', (92, 116, 128), 0, .05, vidrio=1); material('goma', (38, 38, 42), 0, .9); material('cubierta', (46, 45, 48), 0, .95); material('negro', (32, 33, 38), 0, .6); material('plastico', (52, 54, 60), 0, .7)
    material('cromo', (206, 212, 220), 1, .1); material('llanta', (178, 184, 192), 1, .3); material('chapa rueda', (150, 154, 160), 1, .5); material('oscuro', (20, 20, 25), 0, 1); material('faro', (232, 238, 240), 0, .1, luz=.3); material('giro', (240, 150, 50), 0, .2, luz=.2); material('stop', (190, 34, 36), 0, .2, luz=.2)
    material('blanco', (232, 230, 220), 0, .5); material('patente', (238, 238, 232), 0, .5); material('tapizado', (74, 72, 78), 0, .9); material('tablero', (48, 48, 54), 0, .8); material('hendija', tuple(c * .32 for c in color), 0, 1); material('barro', (124, 100, 72), 0, 1)


# ---------- curvas ----------
def redondea(P, n=7):
    """Una línea quebrada [(a, b, radio)] con las esquinas redondeadas."""
    P = [(*p, 0.) if len(p) == 2 else p for p in P]; out = [np.array(P[0][:2], float)]
    for (p, q, s) in zip(P, P[1:], P[2:]):
        a, b, c = (np.array(v[:2], float) for v in (p, q, s)); r = q[2]
        if r <= 0: out.append(b); continue
        la, lc = np.linalg.norm(a - b), np.linalg.norm(c - b); d0, d1 = min(r, la * .49), min(r, lc * .49); u, v = b + (a - b) / la * d0, b + (c - b) / lc * d1
        out += [u * (1 - t) ** 2 + b * 2 * t * (1 - t) + v * t * t for t in np.linspace(0, 1, n)]
    return np.array(out + [np.array(P[-1][:2], float)])


def redondea3(P, r=.05, n=6):
    """Lo mismo para un caño en el espacio: todas las esquinas con el mismo radio."""
    P = [np.array(p, float) for p in P]; out = [P[0]]
    for a, b, c in zip(P, P[1:], P[2:]): la, lc = np.linalg.norm(a - b), np.linalg.norm(c - b); u, v = b + (a - b) / la * min(r, la * .49), b + (c - b) / lc * min(r, lc * .49); out += [u * (1 - q) ** 2 + b * 2 * q * (1 - q) + v * q * q for q in np.linspace(0, 1, n)]
    return [tuple(p) for p in out + [P[-1]]]


def poligono(P, r=.03, n=5):
    """Un polígono cerrado con las puntas redondeadas; cada punto puede traer su radio."""
    P = [(*p, r) if len(p) == 2 else tuple(p) for p in P]; m = tuple((np.array(P[0][:2]) + np.array(P[-1][:2])) / 2); return redondea([(*m, 0), *P, (*m, 0)], n)[:-1]


def parejo(P, n):
    """n puntos a igual distancia a lo largo de la línea."""
    P = np.asarray(P, float); d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]; t = np.linspace(0, d[-1], n); return np.stack([np.interp(t, d, P[:, i]) for i in range(P.shape[1])], 1)


def suave(P):
    """Una función que pasa por los puntos [(x, y)] sin serruchos."""
    from scipy.interpolate import PchipInterpolator
    x, y = zip(*P); f = PchipInterpolator(x, y); return lambda v: float(f(min(max(v, x[0]), x[-1])))


# ---------- mallas ----------
def objeto(nombre, V, F, mat, liso=True, parte=None):
    me = bpy.data.meshes.new(nombre); me.from_pydata([tuple(map(float, v)) for v in V], [], [tuple(map(int, f)) for f in F]); me.validate(); o = bpy.data.objects.new(nombre, me); bpy.context.scene.collection.objects.link(o); me.materials.append(MATS[mat] if isinstance(mat, str) else mat)
    if liso: me.shade_smooth()
    o['parte'] = parte or nombre; return o


def reja(P, cerrada=False):
    """Las caras de una grilla de puntos (n, m); cerrada: el último de cada fila se une con el primero."""
    n, m = P.shape[:2]; return [(i * m + j, i * m + (j + 1) % m, (i + 1) * m + (j + 1) % m, (i + 1) * m + j) for i in range(n - 1) for j in range(m if cerrada else m - 1)]


def caja(nombre, c, t, mat, bisel=.01, giro=None, parte=None):
    """Una caja con los cantos matados. c: el centro; t: los tres largos."""
    import bmesh
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.); bmesh.ops.scale(bm, vec=t, verts=bm.verts)
    if bisel: bmesh.ops.bevel(bm, geom=bm.edges[:], offset=min(bisel, min(t) * .45), segments=2, affect='EDGES', profile=.6)
    if giro: bmesh.ops.rotate(bm, cent=(0, 0, 0), matrix=giro, verts=bm.verts)
    bmesh.ops.translate(bm, vec=c, verts=bm.verts); me = bpy.data.meshes.new(nombre); bm.to_mesh(me); bm.free(); o = bpy.data.objects.new(nombre, me); bpy.context.scene.collection.objects.link(o); me.materials.append(MATS[mat]); o['parte'] = parte or nombre; return o


def tubo(nombre, P, r, mat, n=8, parte=None, cerrado=False):
    """Un caño que sigue los puntos P."""
    P = np.asarray(P, float); T = np.gradient(P, axis=0) if not cerrado else np.roll(P, -1, 0) - np.roll(P, 1, 0); T /= np.maximum(np.linalg.norm(T, axis=1, keepdims=True), 1e-9); up = np.array((0, 0, 1.)) if abs(T[:, 2]).max() < .95 else np.array((.3, 1., .1)); A = np.cross(T, up); A /= np.maximum(np.linalg.norm(A, axis=1, keepdims=True), 1e-9); B = np.cross(A, T)
    a = np.linspace(0, math.tau, n, False); Q = P[:, None] + r * (np.cos(a)[None, :, None] * A[:, None] + np.sin(a)[None, :, None] * B[:, None]); F = reja(Q, True); m = len(P)
    if cerrado: F += [((m - 1) * n + j, (m - 1) * n + (j + 1) % n, (j + 1) % n, j) for j in range(n)]
    else: F += [tuple(range(n)), tuple((m - 1) * n + j for j in range(n))]
    return objeto(nombre, Q.reshape(-1, 3), F, mat, True, parte)


def torno(nombre, P, c, mat, n=48, lado=1, parte=None):
    """Una pieza torneada alrededor del eje y (una rueda). P: [(radio, hacia afuera)]; lado: 1 o -1."""
    P = np.asarray(P, float); a = np.linspace(0, math.tau, n, False); Q = np.stack([np.stack([c[0] + p[0] * np.cos(a), np.full(n, c[1] + lado * p[1]), c[2] + p[0] * np.sin(a)], 1) for p in P]); return objeto(nombre, Q.reshape(-1, 3), reja(Q, True), mat, True, parte)


def bola(nombre, c, r, mat, parte=None, n=18):
    r = np.broadcast_to(r, 3); u, v = np.linspace(0, math.pi, n), np.linspace(0, math.tau, n * 2, False); Q = np.stack([np.stack([c[0] + r[0] * np.sin(i) * np.cos(v), c[1] + r[1] * np.sin(i) * np.sin(v), np.full(len(v), c[2] + r[2] * np.cos(i))], 1) for i in u]); return objeto(nombre, Q.reshape(-1, 3), reja(Q, True), mat, True, parte)


def adentro(P, a, b):
    """Si el punto (a, b) cae adentro del polígono."""
    x, y = P[:, 0], P[:, 1]; u, v = np.roll(x, -1), np.roll(y, -1); q = (y > b) != (v > b); return bool((q & (a < (u - x) * (b - y) / np.where(v == y, 1e-12, v - y) + x)).sum() % 2)


def agujerea(o, P2, eje, desde, hasta):
    """Recorta en la chapa el polígono P2, visto por el eje 'x', 'y' o 'z', entre esas dos distancias."""
    import bmesh
    k = 'xyz'.index(eje); i, l = {0: (1, 2), 1: (0, 2), 2: (0, 1)}[k]; P = np.asarray(P2, float); P = P[np.linalg.norm(P - np.roll(P, 1, 0), axis=1) > 1e-4]; lo, hi = P.min(0) - .01, P.max(0) + .01; bm = bmesh.new(); bm.from_mesh(o.data)
    def cerca(f): c = [v.co for v in f.verts]; return max(v[i] for v in c) > lo[0] and min(v[i] for v in c) < hi[0] and max(v[l] for v in c) > lo[1] and min(v[l] for v in c) < hi[1] and desde < sum(v[k] for v in c) / len(c) < hasta
    F = [f for f in bm.faces if cerca(f)]
    for p, q in zip(P, np.roll(P, -1, 0)):
        t = q - p; n = [0., 0., 0.]; n[i], n[l] = -t[1], t[0]; c = [0., 0., 0.]; c[i], c[l] = p; F = [f for f in F if f.is_valid]; g = {e for f in F for e in f.edges} | {v for f in F for v in f.verts}; bmesh.ops.bisect_plane(bm, geom=[*F, *g], dist=1e-5, plane_co=c, plane_no=n); F = [f for f in bm.faces if cerca(f)]
    bmesh.ops.delete(bm, geom=[f for f in F if adentro(P, f.calc_center_median()[i], f.calc_center_median()[l])], context='FACES'); bm.to_mesh(o.data); bm.free()


class Carroceria:
    """La chapa de un auto. f: su ficha (ver autos.py). Guarda la superficie entera, sin agujeros, para apoyarle encima vidrios, faros y molduras."""
    def __init__(s, f):
        s.f = f; s.zb, s.ancho, s.cint = suave(f['piso']), suave(f['ancho']), suave(f['cint']); s.bow = suave(f['comba']); s.cor = suave(f['corona']); s.rad = suave(f['radio']); s.sec = suave(f['seccion']); s.lean = f.get('lean', .30); s.pasos = f.get('hombro', .02)
        P = redondea(f['perfil'], 9); s.perfil = P; n = f.get('n', 190); s.V = s.malla(parejo(P, n)); s.bvh, s.nv, s.F = s._indice(s.V); s.trazos = []
        s.o = objeto('carroceria', s.V.reshape(-1, 3), s.F, 'chapa', True, 'carroceria')
    def costado(s, x, z, techo):
        """A qué distancia del medio está la chapa a esa altura."""
        zb, zs, w = s.zb(x), s.cint(x), s.ancho(x); t = (z - zb) / max(zs - zb, .05); y = w - s.sec(min(max(t, 0), 1))
        for e, fl in zip(s.f['ejes'], s.f.get('guardabarro', (0, 0))):
            d = math.hypot(x - e, z - s.f['R']) / (s.f['R'] * 1.5); y += fl * math.exp(-max(0, d - .72) ** 2 * 26) * min(1, max(0, (zs + .1 - z) / .15))
        for z0, h, ho in s.f.get('pliegues', ()): c = z0(x) if callable(z0) else z0; q = min(1, abs(z - c) / h); y -= ho * (1 - q * q) ** 2 # los pliegues de la chapa
        if z > zs: q = z - zs; y -= min(s.pasos, q * 1.2) + s.lean * q + s.f.get('panza', .10) * q * q
        return y
    def malla(s, P, mete=0., piso=None):
        """Las secciones, una por punto del contorno."""
        filas = []; L = s.f['L']; N1, N2, N3, N4 = 40, 9, 20, 5
        for x, zt in P:
            zb = piso if piso is not None else s.zb(x); zt = max(zt - mete, zb + .012); w = s.ancho(x); r = min(s.rad(x), (zt - zb) * .45); cr = min(s.cor(x), (zt - zb) * .3); ze = zt - cr
            zs = np.linspace(zb, ze, 60); lado = np.array([(max(.03, s.costado(x, z, zt) - mete), z) for z in zs]); ye = lado[-1][0]; arr = np.array([(y, zt - cr * (y / ye) ** 2) for y in np.linspace(ye, 0, 30)])
            d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(lado, axis=0), axis=1))]; g = np.r_[0, np.cumsum(np.linalg.norm(np.diff(arr, axis=0), axis=1))]; q = max(d[-1] - r, d[-1] * .5); k = min(r, g[-1] * .4)
            en = lambda D, T, v: np.stack([np.interp(v, D, T[:, 0]), np.interp(v, D, T[:, 1])], 1); A = en(d, lado, np.linspace(0, q, N1)); C = en(g, arr, np.linspace(k, g[-1], N3)); b0, b2, b1 = A[-1], C[0], lado[-1]; t = np.linspace(0, 1, N2 + 2)[1:-1, None]; B = b0 * (1 - t) ** 2 + b1 * 2 * t * (1 - t) + b2 * t * t
            H = np.concatenate([np.stack([np.linspace(0, A[0][0], N4 + 1)[:-1], np.full(N4, zb)], 1), A, B, C]); bo = s.bow(x); medio = np.stack([x - bo * np.minimum(1, (H[:, 0] / max(w, .1)) ** 2), H[:, 0], H[:, 1]], 1); otro = medio[1:-1][::-1] * (1, -1, 1); filas.append(np.concatenate([medio, otro]))
        return np.stack(filas)
    def _indice(s, V):
        m = V.shape[1]; F = reja(V, True); F += [tuple(range(m)), tuple(range((V.shape[0] - 1) * m, V.shape[0] * m))[::-1]]; v = V.reshape(-1, 3); me = bpy.data.meshes.new('t'); me.from_pydata(v.tolist(), [], F)
        import bmesh
        bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(me); bm.free(); F = [tuple(p.vertices) for p in me.polygons]; nv = np.array([v.normal for v in me.vertices]); bpy.data.meshes.remove(me); return BVHTree.FromPolygons([tuple(p) for p in v], F), nv, F
    def abre(s, ventanas, parabrisas, luneta, cabina, espesor=.05):
        """Abre las ventanillas y las bocas de las ruedas, y pone el forro de la cabina por adentro."""
        x0, x1, z0 = cabina; L = s.f['L']; P = np.array([p for p in parejo(s.perfil, 190) if x0 < p[0] < x1 and p[1] > z0 + .25]); D = s.malla(P, espesor, z0); m = D.shape[1]; forro = objeto('forro', D.reshape(-1, 3), reja(D, True) + [tuple(range(m)), tuple(range((len(D) - 1) * m, len(D) * m))], 'tapizado')
        for o in (s.o, forro):
            for v in ventanas: agujerea(o, v, 'y', .25, 2); agujerea(o, v, 'y', -2, -.25)
            if parabrisas is not None: agujerea(o, parabrisas, 'x', x1 - s.f.get('hondo', 1.25), L)
            if luneta is not None: agujerea(o, luneta, 'x', 0, x0 + s.f.get('hondo_atras', .75))
        for e, k in zip(s.f['ejes'], s.f.get('boca', (1.13, 1.13))):
            c = s.f['R'] * k; w = s.ancho(e); a = np.linspace(0, math.tau, 49)[:-1]; zc = s.f['R'] + .015; agujerea(s.o, np.stack([e + c * np.cos(a), zc + c * np.sin(a)], 1), 'y', w - .34, 2); agujerea(s.o, np.stack([e + c * np.cos(a), zc + c * np.sin(a)], 1), 'y', -2, .34 - w)
            for g in (1, -1): # el guardabarros por adentro
                t = np.linspace(-.5, math.pi + .5, 30); Q = np.stack([np.stack([e + (c + .002) * np.cos(t), np.full(30, g * y), zc + (c + .002) * np.sin(t)], 1) for y in (w - .34, w - .08, s.costado(e, zc + c, 0) - .012)]); objeto('pasarruedas', Q.reshape(-1, 3), reja(Q), 'oscuro', True); objeto('fondo-rueda', Q[0], [tuple(range(30))], 'oscuro', False)
    # ----- lo que se apoya sobre la chapa -----
    def toca(s, p, d):
        h = s.bvh.ray_cast(Vector(p), Vector(d)); return h[0], h[1]
    def apoya(s, P2, vista, sale, grueso=0.):
        """Lleva puntos de una vista ('l' costado, 'f' frente, 'a' atrás, 't' arriba, o un ángulo desde la trompa) hasta la chapa."""
        out = []
        for p in P2:
            if vista == 'l': o, d = (p[0], 3., p[1]), (0, -1, 0)
            elif vista == 'f': o, d = (s.f['L'] + 2, p[0], p[1]), (-1, 0, 0)
            elif vista == 'a': o, d = (-2., p[0], p[1]), (1, 0, 0)
            elif vista == 't': o, d = (p[0], p[1], 5.), (0, 0, -1)
            else: # en diagonal: p = (corrimiento a lo ancho de la vista, altura), desde la punta del auto
                c, q = math.cos(vista), math.sin(vista); b = (s.f['L'] - .5, 0) if abs(vista) < math.pi / 2 else (.5, 0); g = 1 if c > 0 else -1; o, d = (b[0] + c * 4 - g * q * p[0], b[1] + q * 4 + g * c * p[0], p[1]), (-c, -q, 0)
            h, n = s.toca(o, d)
            if h is None: h, n, _, _ = s.bvh.find_nearest(Vector(o) + Vector(d) * 3)
            n = n if n.dot(Vector(d)) < 0 else -n; out.append(np.array(h + n * sale))
        return np.array(out)
    def parche(s, nombre, P2, vista, mat, sale=.004, paso=.035, espejo=True, parte=None):
        """Una pieza con la forma del polígono P2 (visto desde ese lado) pegada a la chapa."""
        P2 = np.asarray(P2, float); P2 = parejo(np.r_[P2, P2[:1]], max(12, int(np.linalg.norm(np.diff(np.r_[P2, P2[:1]], axis=0), axis=1).sum() / paso) + 1))[:-1]; lo, hi = P2.min(0), P2.max(0)
        G = [(a, b) for a in np.arange(lo[0] + paso / 2, hi[0], paso) for b in np.arange(lo[1] + paso / 2, hi[1], paso)]; n = len(P2); V, _, F, *_ = delaunay_2d_cdt([Vector(p) for p in P2.tolist() + G], [(i, (i + 1) % n) for i in range(n)], [list(range(n))], 1, 1e-6); Q = s.apoya([tuple(v) for v in V], vista, sale); r = [objeto(nombre, Q, F, mat, True, parte)]
        if espejo: r.append(objeto(nombre + '-d', Q * (1, -1, 1), [f[::-1] for f in F], mat, True, (parte or nombre) + '-d'))
        return r
    def linea(s, nombre, P2, vista, ancho=.009, mat='hendija', sale=.0025, espejo=True, paso=.03, parte=None):
        """Una hendija, una moldura fina o un burlete: una cinta que sigue la chapa."""
        P2 = np.asarray(P2, float); P2 = parejo(P2, max(3, int(np.linalg.norm(np.diff(P2, axis=0), axis=1).sum() / paso) + 2)); T = np.gradient(P2, axis=0); T /= np.maximum(np.linalg.norm(T, axis=1, keepdims=True), 1e-9); N = T[:, ::-1] * (-1, 1); A, B = s.apoya(P2 + N * ancho / 2, vista, sale), s.apoya(P2 - N * ancho / 2, vista, sale); Q = np.stack([A, B], 1); mat == 'hendija' and s.trazos.extend([(A + B) / 2 * (1, g, 1) for g in ((1, -1) if espejo else (1,))]); r = [objeto(nombre, Q.reshape(-1, 3), reja(Q), mat, True, parte)]
        if espejo: r.append(objeto(nombre + '-d', Q.reshape(-1, 3) * (1, -1, 1), reja(Q), mat, True, (parte or nombre) + '-d'))
        return r
    def faja(s, nombre, z, alto, grueso, mat, x0, atras=False, sale=0., canto=.35, n=60, parte=None):
        """Un paragolpes o una moldura que abraza la punta del auto a la altura z, desde x0 de un costado hasta x0 del otro."""
        L = s.f['L']; cx = L - .9 if not atras else .9; g = -1 if atras else 1; w = s.ancho(x0) + .1; lim = math.atan2(w, (x0 - cx) * g); C = []
        for t in np.linspace(-lim, lim, n):
            d = Vector((g * math.cos(t), math.sin(t), 0)); h, q = s.toca(Vector((cx, 0, z)) + d * 3, -d)
            if h is not None: C.append((h.x, h.y))
        C = parejo(C, n); T = np.gradient(C, axis=0); T /= np.linalg.norm(T, axis=1, keepdims=True); N = T[:, ::-1] * (1, -1); N *= np.sign((N * (C - np.array((cx, 0)))).sum(1, keepdims=True)); c = canto * min(alto, grueso)
        S = [(-.02, -alto / 2), (grueso - c, -alto / 2), (grueso, -alto / 2 + c), (grueso, alto / 2 - c), (grueso - c, alto / 2), (-.02, alto / 2)]; Q = np.stack([np.concatenate([C + N * (a + sale), np.full((n, 1), z + b)], 1) for a, b in S], 1); m = len(S); o = objeto(nombre, Q.reshape(-1, 3), reja(Q, True) + [tuple(range(m)), tuple((n - 1) * m + j for j in range(m))], mat, False, parte); return o


# ---------- las ruedas ----------
def rueda(x, y, R, tipo, lado, ancho=.18, barro=False):
    """Una rueda entera: la cubierta con su dibujo y la llanta. y: la cara de afuera."""
    r = R * (.66 if tipo in ('llanta', 'llanta5', 'taza', 'taza2') else .62 if tipo != 'micro' else .56); c = (x, lado * (y - ancho), R); h = ancho; k = f'rueda{x:.1f}{lado}'; cub = 'cubierta' if not barro else 'barro'
    torno('cubierta', [(r, .02), (r, 0), (R * .95, 0), (R, .02), (R, h * .27), (R * .985, h * .28), (R * .985, h * .33), (R, h * .34), (R, h * .64), (R * .985, h * .65), (R * .985, h * .7), (R, h * .71), (R, h - .025), (R * .97, h - .006), (R * .88, h + .006), (r * 1.06, h), (r, h - .015)], c, cub, 56, lado, k + 'g')
    if tipo in ('tacos', 'micro'):
        for i in range(26):
            t = i / 26 * math.tau; caja('taco', (c[0] + math.cos(t) * R, c[1] + lado * h * (.3 if i % 2 else .74), c[2] + math.sin(t) * R), (.022, h * .46, R * .13), cub, .004, __import__('mathutils').Matrix.Rotation(-t, 3, 'Y'), k + 'g')
    H = h - .012; T = lambda n, P, m, p='': torno(n, P, c, m, 40, lado, k + p); P3 = lambda a, rr, q: (c[0] + math.cos(a) * rr, c[1] + lado * q, c[2] + math.sin(a) * rr)
    T('freno', [(r * .98, H - .10), (0.01, H - .10)], 'oscuro', 'f'); fino = {'llanta': 'llanta', 'llanta5': 'llanta', 'rayos': 'cromo', 'chapa': 'chapa rueda', 'blanca': 'chapa', 'taza': 'llanta', 'taza2': 'llanta', 'tacos': 'llanta', 'copa': 'chapa rueda', 'micro': 'chapa rueda'}[tipo]
    T('aro', [(r * 1.02, H - .005), (r * 1.0, H + .012), (r * .93, H + .004), (r * .9, H - .06)], 'cromo' if tipo in ('rayos', 'copa') else fino, 'a')
    def rayo(a, a1, w0, w1, r0, r1, m, q0=0., q1=0.): # una pata, de adentro hacia afuera
        d0, d1 = np.array((math.cos(a), math.sin(a))), np.array((math.cos(a1), math.sin(a1))); n0, n1 = d0[::-1] * (-1, 1), d1[::-1] * (-1, 1); A, B = d0 * r0, d1 * r1; Q = [A - n0 * w0, A + n0 * w0, B + n1 * w1, B - n1 * w1]; V = [(c[0] + q[0], c[1] + lado * (H + e - f_), c[2] + q[1]) for f_ in (0, .035) for q, e in zip(Q, (q0, q0, q1, q1))]; objeto('pata', V, [(0, 1, 2, 3), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)], m, False, k + 'p')
    if tipo == 'llanta': # cinco pares de patas finas
        for i in range(5): a = math.pi / 2 + i * math.tau / 5; [rayo(a + g * .10, a + g * .24, r * .11, r * .10, r * .16, r * .95, 'llanta', -.012, .002) for g in (1, -1)]
    elif tipo == 'llanta5':
        for i in range(5): a = math.pi / 2 + i * math.tau / 5; rayo(a, a, r * .15, r * .2, r * .15, r * .95, 'llanta', -.01, .002)
    elif tipo == 'tacos':
        for i in range(6): a = math.pi / 2 + i * math.tau / 6; rayo(a, a, r * .11, r * .17, r * .15, r * .95, 'llanta', -.01, .0)
    elif tipo == 'rayos': # la de la coupé: cinco patas negras con filo de cromo
        T('fondo', [(r * .9, H - .05), (r * .3, H - .03), (.01, H - .03)], 'negro', 'n')
        for i in range(5): a = math.pi / 2 + i * math.tau / 5; rayo(a, a, r * .13, r * .19, r * .2, r * .9, 'cromo', -.012, -.012); rayo(a, a, r * .05, r * .09, r * .3, r * .82, 'negro', -.006, -.006)
        T('centro', [(r * .26, H - .02), (r * .24, H + .006), (.01, H + .012)], 'cromo', 'c')
    elif tipo in ('chapa', 'blanca', 'copa', 'micro'):
        q = -.05 if tipo == 'micro' else 0; T('disco', [(r * .92, H - .035 + q * .3), (r * .72, H - .012 + q), (r * .5, H - .02 + q), (r * .3, H - .008 + q), (.01, H - .006 + q)], fino, 'd')
        if tipo != 'blanca':
            for i in range(10 if tipo != 'micro' else 8): a = i / (10 if tipo != 'micro' else 8) * math.tau; bola('agujero', P3(a, r * .74, H - .012 + q), (r * .075, .012, r * .075), 'oscuro', k + 'h', 8)
        if tipo == 'blanca': T('banda', [(R * .9, h + .004), (r * 1.04, h + .004)], 'blanco', 'b'); T('filete', [(r * 1.0, H + .012), (r * .82, H - .01)], 'blanco', 'e')
        if tipo in ('blanca', 'copa'): T('taza', [(r * .58, H - .02), (r * .55, H + .012), (r * .3, H + .035), (.01, H + .042)], 'cromo', 'c')
        else: T('maza', [(r * .24, H - .02 + q), (r * .22, H + .015 + q), (.01, H + .02 + q)], 'cromo' if tipo == 'chapa' else 'chapa rueda', 'c'); [bola('tuerca', P3(i / (4 if tipo == 'chapa' else 8) * math.tau, r * (.36 if tipo == 'chapa' else .42), H - .004 + q), .012, 'cromo', k + 't', 6) for i in range(4 if tipo == 'chapa' else 8)]
    elif tipo in ('taza', 'taza2'): # la taza de plástico, con sus aberturas
        T('disco', [(r * .95, H), (r * .8, H + .01), (r * .5, H + .012), (r * .25, H + .006), (.01, H + .006)], 'llanta', 'd'); m = 8 if tipo == 'taza2' else 6
        for i in range(m): a = i / m * math.tau + .2; rayo(a, a, r * .05, r * .1, r * .42, r * .8, 'oscuro', .0155, .0135)
        T('centro', [(r * .2, H + .008), (r * .18, H + .016), (.01, H + .018)], 'llanta', 'c')
    if tipo in ('llanta', 'llanta5', 'tacos'): T('centro', [(r * .22, H - .03), (r * .2, H + .004), (.01, H + .008)], 'llanta', 'c'); [bola('tuerca', P3(i / 5 * math.tau + .6, r * .13, H + .006), .008, 'oscuro', k + 't', 6) for i in range(5)]
