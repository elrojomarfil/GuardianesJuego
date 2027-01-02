"""El perro: un criollo caramelo, mediano tirando a grande (pedido de Cris, con dos fotos): pelo corto color miel, el hocico oscuro, las orejas dobladas, la mancha blanca del pecho y los dedos claros.
Una sola piel sobre un esqueleto de verdad (columna, paletas, patas de cuatro tramos, cola, orejas, mandíbula). Las patas se calculan desde donde pisa cada una, así no patinan. En píxeles (26 por metro), x adelante, z arriba.
    python herramientas/perro.py"""
import math
import bpy
import numpy as np
from mathutils import Matrix
import pasa
S = lambda t, k=1, f=0: math.sin((t * k + f) * math.tau)
V3 = lambda *q: np.array(q, float)
ESC = 1.06 # de acá sale el tamaño: la cruz a unos 75 cm y la cabeza a la cintura de Tomero
# ---------- el esqueleto, parado ----------
LOMO, PECHO, CADERA, CUELLO, CABEZA = V3(-1, 0, 15.5), V3(2, 0, 15.8), V3(-4.5, 0, 16), V3(8, 0, 16.6), V3(11.4, 0, 21.4)
BOCA, COLA, TRAMO, N_COLA = V3(13, 0, 21.9), V3(-10.6, 0, 16.9), 2.75, 5
def pata_de(s, i): # los puntos de cada pata: paleta/cadera, hombro/rodilla...
    return [V3(4., s * 1.9, 17.2), V3(6.9, s * 2.5, 13.), V3(4.5, s * 2.6, 10.2), V3(5.1, s * 2.4, 3.9), V3(5.8, s * 2.4, 1.1)] if i < 2 else [V3(-7.6, s * 2., 15.), V3(-5.2, s * 2.7, 10.1), V3(-10.1, s * 2.5, 5.3), V3(-9.5, s * 2.5, 1.1)]
PATAS = [('manoc', -1), ('manol', 1), ('patac', -1), ('patal', 1)]
def marco(a, b, y=(0, 1, 0)):
    """El lugar de un hueso que va de a hasta b."""
    z = np.asarray(a, float) - b; z /= np.linalg.norm(z); y = np.asarray(y, float); y = y - z * (y @ z); y /= np.linalg.norm(y); M = np.eye(4); M[:3, 0] = np.cross(y, z); M[:3, 1] = y; M[:3, 2] = z; M[:3, 3] = a; return M
def T(pos, ry=0., rz=0., rx=0.):
    """ry: baja la nariz; rz: gira para un costado; rx: se ladea."""
    a, b, c = (math.radians(q) for q in (ry, rz, rx)); Y = np.array(((math.cos(a), 0, math.sin(a)), (0, 1, 0), (-math.sin(a), 0, math.cos(a)))); Z = np.array(((math.cos(b), -math.sin(b), 0), (math.sin(b), math.cos(b), 0), (0, 0, 1))); X = np.array(((1, 0, 0), (0, math.cos(c), -math.sin(c)), (0, math.sin(c), math.cos(c)))); M = np.eye(4); M[:3, :3] = Z @ Y @ X; M[:3, 3] = pos; return M
PADRE = {'lomo': None, 'pecho': 'lomo', 'cadera': 'lomo', 'cuello': 'pecho', 'cabeza': 'cuello', 'boca': 'cabeza', 'lengua': 'boca', 'orejac': 'cabeza', 'orejal': 'cabeza', **{f'cola{i}': f'cola{i - 1}' if i else 'cadera' for i in range(N_COLA)}}
for n, _ in PATAS:
    q = [n + k for k in (('p', '1', '2', '3', 'd') if n[0] == 'm' else ('1', '2', '3', 'd'))]; PADRE |= dict(zip(q, ['pecho' if n[0] == 'm' else 'cadera'] + q))
OREJA = lambda s: V3(11.9, s * 1.9, 25.2)
BASE = dict(x=0., z=0., inc=0., fp=0., fc=0., gp=0., gc=0., rol=0., cue=0., cueg=0., cab=4., cabg=0., cabr=0., boca=0., lengua=0., ore=0., cola=28., curva=-9., cg=(0.,) * N_COLA, pies=[(0, 0, 0)] * 4, abre=0.)
def codo(a, b, l1, l2, lado):
    """Dos tramos entre a y b: dónde se dobla, y hasta dónde llega de verdad."""
    d = b - a; r = np.linalg.norm(d); u = d / r; r = min(l1 + l2 - .04, max(abs(l1 - l2) + .3, r)); c = (l1 * l1 + r * r - l2 * l2) / (2 * l1 * r); n = np.cross(u, (0, 1, 0)); n /= np.linalg.norm(n); return a + u * l1 * c + n * lado * l1 * math.sqrt(max(0, 1 - c * c)), a + u * r
def huesos(p):
    p = {**BASE, **p}; O = {}; pt = lambda M, q: (M @ np.array((*q, 1.)))[:3]
    def cuelga(padre, yo, de, *g): O[yo] = O[padre] @ T(np.asarray(de) - NACE[padre], *g); return O[yo]
    O['lomo'] = T(LOMO + (p['x'], 0, p['z']), p['inc'], 0, p['rol']); cuelga('lomo', 'pecho', PECHO, p['fp'], p['gp']); cuelga('lomo', 'cadera', CADERA, p['fc'], p['gc'])
    cuelga('pecho', 'cuello', CUELLO, p['cue'], p['cueg']); lugar = pt(O['cuello'], CABEZA - CUELLO); k = p['cueg'] * .5 + p['gp']
    O['cabeza'] = T(lugar, p['cab'], k + p['cabg'], p['cabr']) # la cabeza se queda derecha aunque el cuerpo cabecee, como en los perros
    cuelga('cabeza', 'boca', BOCA, p['boca']); O['lengua'] = O['boca'] @ T((-2.6 * (1 - p['lengua']), 0, -.1), 14 * p['lengua'])
    for n, s in (('orejac', -1), ('orejal', 1)): cuelga('cabeza', n, OREJA(s), p['ore'] * .5, 0, -s * p['ore'])
    for i in range(N_COLA): cuelga('cadera' if not i else f'cola{i - 1}', f'cola{i}', COLA if not i else NACE['cola0'] + V3(-TRAMO * i, 0, 0), (-p['cola'] if not i else -p['curva']), p['cg'][i])
    for i, (n, s) in enumerate(PATAS):
        q = pata_de(s, i); fx, fz, inclina = p['pies'][i]; pie = V3(q[-1][0] + fx, q[-1][1] + s * p['abre'], q[-1][2] + fz); g = math.radians(inclina + 14 if i < 2 else inclina + 8); l = np.linalg.norm(q[-1] - q[-2]); tobillo = pie + l * V3(-math.sin(g), 0, math.cos(g))
        if i < 2:
            a = pt(O['pecho'], q[0] - PECHO); o = math.radians(np.clip((fx - p['x']) * -2.3, -20, 20)) + math.radians(p['inc'] + p['fp']) * .6; h = q[1] - q[0]; b = a + V3(h[0] * math.cos(o) + h[2] * math.sin(o), h[1], -h[0] * math.sin(o) + h[2] * math.cos(o)); O[n + 'p'] = marco(a, b); lado = -1
        else: b = pt(O['cadera'], q[0] - CADERA); lado = 1
        j = len(q) - 4; l1, l2 = np.linalg.norm(q[j + 1] - q[j]), np.linalg.norm(q[j + 2] - q[j + 1]); c, t2 = codo(b, tobillo, l1, l2, lado); pie2 = pie + (t2 - tobillo)
        O[n + '1'] = marco(b, c); O[n + '2'] = marco(c, t2); O[n + '3'] = marco(t2, pie2); O[n + 'd'] = T(pie2, max(0., -inclina) * (.55 if fz < .1 else .9))
    return O
# dónde nace cada hueso y su lugar parado
NACE = {'lomo': LOMO, 'pecho': PECHO, 'cadera': CADERA, 'cuello': CUELLO, 'cabeza': CABEZA, 'boca': BOCA, 'orejac': OREJA(-1), 'orejal': OREJA(1), **{f'cola{i}': COLA + (-TRAMO * i, 0, 0) for i in range(N_COLA)}}
def parado():
    """El esqueleto con las medidas de arriba, sin ninguna pose: para envolverlo con la piel."""
    O = {k: T(v) for k, v in NACE.items()}; O['lengua'] = T(BOCA)
    for i, (n, s) in enumerate(PATAS):
        q = pata_de(s, i); k = ('p', '1', '2', '3') if i < 2 else ('1', '2', '3')
        for a in range(len(k)): O[n + k[a]] = marco(q[a], q[a + 1])
        O[n + 'd'] = T(q[-1])
    return O
# ---------- la piel ----------
def huevo(c, r, gira=0.): bpy.ops.mesh.primitive_uv_sphere_add(segments=20, ring_count=12, location=c, rotation=(0, math.radians(gira), 0)); o = bpy.context.object; o.scale = r if np.ndim(r) else (r,) * 3; return o
def tubo(a, b, ra, rb, aplasta=1., y=(0, 1, 0)):
    """De a hasta b, con las puntas redondas. aplasta: cuánto más angosto es de costado."""
    a, b = np.asarray(a, float), np.asarray(b, float); M = marco(a, b, y); L = np.linalg.norm(b - a); V, F, m = [], [], 16; an = [(ra * math.cos(w), ra * math.sin(w)) for w in np.linspace(math.pi / 2, 0, 5)] + [(rb * math.cos(w), -L - rb * math.sin(w)) for w in np.linspace(0, math.pi / 2, 5)]
    for r, z in an: V += [(M @ (r * math.cos(k * math.tau / m), r * aplasta * math.sin(k * math.tau / m), z, 1))[:3].tolist() for k in range(m)]
    F = [(i * m + k, i * m + (k + 1) % m, (i + 1) * m + (k + 1) % m, (i + 1) * m + k) for i in range(len(an) - 1) for k in range(m)]; me = bpy.data.meshes.new('t'); me.from_pydata(V, [], [f[::-1] for f in F]); o = bpy.data.objects.new('t', me); bpy.context.scene.collection.objects.link(o); return o
def funde(obs, paso, caras, alisa=6):
    """Junta los volúmenes en una sola piel."""
    bpy.ops.object.select_all(action='DESELECT'); [o.select_set(True) for o in obs]; bpy.context.view_layer.objects.active = obs[0]; bpy.ops.object.join(); o = bpy.context.object; bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    m = o.modifiers.new('r', 'REMESH'); m.mode = 'VOXEL'; m.voxel_size = paso; m = o.modifiers.new('s', 'SMOOTH'); m.factor = .5; m.iterations = alisa; m = o.modifiers.new('d', 'DECIMATE'); m.ratio = 1.
    n = len(o.evaluated_get(bpy.context.evaluated_depsgraph_get()).data.loop_triangles) or 1; m.ratio = min(1., caras / max(1, sum(len(p.vertices) - 2 for p in o.evaluated_get(bpy.context.evaluated_depsgraph_get()).data.polygons)))
    me = bpy.data.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get())); V = np.array([v.co for v in me.vertices]); F = [tuple(p.vertices) for p in me.polygons]; bpy.data.objects.remove(o); return V, F
def volumenes():
    l = [huevo((5., 0, 14.1), (5.1, 3.35, 4.5), 8), huevo((-.6, 0, 15.), (7., 3.1, 3.4), -4), huevo((-7., 0, 15.5), (4., 2.9, 3.), 6), huevo((3.8, 0, 17.3), (3.6, 1.7, 1.5)), huevo((8.3, 0, 14.6), (2.3, 2.3, 2.9)),
        tubo((6.8, 0, 16.), (11.6, 0, 22.2), 3.7, 2.5, .84), huevo((12.4, 0, 23.5), (3.2, 2.85, 2.65)), huevo((13.2, 0, 22.5), (2.8, 2.5, 1.9)), tubo((14.2, 0, 22.75), (17.9, 0, 22.4), 1.85, 1.35, .98), huevo((14.6, 0, 23.9), (1.5, 1.7, 1.))]
    for s in (-1, 1): # la oreja sale para el costado y la punta cae para adelante
        l += [tubo((11.7, s * 1.8, 25.1), (11.2, s * 3.9, 26.5), 1.65, 1.45, .4, (0, 1, 1)), tubo((11.2, s * 3.9, 26.5), (12.9, s * 5.3, 23.7), 1.45, .55, .42, (0, 1, .3))]
    for i, (_, s) in enumerate(PATAS):
        q = pata_de(s, i); d = q[-1]
        l += [tubo(q[0], q[1], 1.9, 2.1, .6), tubo(q[1], q[2], 2.1, 1.5, .75), tubo(q[2], q[3], 1.45, .95, .9), tubo(q[3], q[4], 1., .9)] if i < 2 else [tubo(q[0] + (0, -s * .3, 0), q[1], 3.2, 1.9, .6), tubo(q[0] + (-1.8, 0, -.6), q[2] + (1.2, 0, 2.6), 2., 1., .6), tubo(q[1], q[2], 1.75, .92, .8), tubo(q[2], q[3], .98, .88)]
        l += [huevo(d + (1., 0, -.25), (1.75, 1.25, .88))]
    for i in range(N_COLA): l.append(tubo(NACE[f'cola{i}'] + (.4, 0, 0), NACE[f'cola{i}'] + (-TRAMO, 0, 0), 1.15 - .14 * i, 1.02 - .14 * i))
    return l
RADIO = {'lomo': 3.1, 'pecho': 4., 'cadera': 3.2, 'cuello': 2.9, 'cabeza': 2.9, 'boca': 1., 'oreja': .8, 'cola': 1., 'p': 1.6, '1': 1.9, '2': 1.15, '3': .85, 'd': .9}
def tramos():
    """Cada hueso como un palito con su grosor, para saber cuánto manda en cada punto de la piel."""
    t = {'lomo': (V3(-3.6, 0, 15.3), V3(.6, 0, 15.), 3.1), 'pecho': (V3(3.4, 0, 15), V3(7.4, 0, 14.8), 4.), 'cadera': (V3(-6, 0, 15.6), V3(-9.6, 0, 15.8), 3.), 'cuello': (V3(9., 0, 18.2), V3(11., 0, 21.2), 2.7), 'cabeza': (V3(12.4, 0, 23.4), V3(18., 0, 22.4), 2.4)}
    for n, s in (('orejac', -1), ('orejal', 1)): t[n] = (V3(11.7, s * 3., 25.7), V3(12.6, s * 4.5, 24.2), .9)
    for i in range(N_COLA): t[f'cola{i}'] = (NACE[f'cola{i}'] + (-.5, 0, 0), NACE[f'cola{i}'] + (-TRAMO, 0, 0), .9)
    for i, (n, s) in enumerate(PATAS):
        q = pata_de(s, i); k = ('p', '1', '2', '3') if i < 2 else ('1', '2', '3')
        for a in range(len(k)): t[n + k[a]] = (q[a] * .8 + q[a + 1] * .2, q[a] * .15 + q[a + 1] * .85, RADIO[k[a]] * (1.25 if i > 1 and k[a] == '1' else 1.))
        t[n + 'd'] = (q[-1] + (.4, 0, -.3), q[-1] + (1.8, 0, -.3), .9)
    return t
def pesa(V, F):
    t = tramos(); N = list(t); D = np.zeros((len(V), len(N)))
    for j, n in enumerate(N):
        a, b, r = t[n]; u = b - a; k = np.clip((V - a) @ u / (u @ u), 0, 1); D[:, j] = np.linalg.norm(V - a - k[:, None] * u, axis=1) / r
        if n[:4] in ('mano', 'pata'): D[V[:, 1] * (-1 if n[4] == 'c' else 1) < .25, j] = 99. # la de un lado no tira de la del otro
        if n[:5] == 'oreja': D[(V[:, 1] * (-1 if n[5] == 'c' else 1) < 2.) | (V[:, 2] < 23.2), j] = 99.
    W = 1 / (D + .12) ** 5; W /= W.sum(1, keepdims=True); E = np.array([(f[i], f[(i + 1) % len(f)]) for f in F for i in range(len(f))]); c = np.bincount(E[:, 0], minlength=len(V))[:, None]
    for _ in range(4): Q = np.zeros_like(W); np.add.at(Q, E[:, 0], W[E[:, 1]]); W = .5 * W + .5 * Q / np.maximum(c, 1)
    W[W < np.sort(W, 1)[:, -4:-3]] = 0; W /= W.sum(1, keepdims=True); return [{N[j]: float(w[j]) for j in np.nonzero(w > .01)[0]} for w in W]
hexa = lambda h: np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], float) / 255
MIEL, LOMITO, CLARO, BLANCO, OSCURO, NEGRO = (hexa(h) for h in ('dbb474', 'b88c50', 'eedcb4', 'f6f0e4', '4e3a30', '17110f'))
def pinta(V):
    """El pelo: más tostado en el lomo, claro en la panza y las patas de adentro, blanco en el pecho y los dedos, y el hocico oscuro."""
    suave = lambda a, b, x: (lambda k: k * k * (3 - 2 * k))(np.clip((x - a) / (b - a), 0, 1))[:, None]; x, y, z = V.T; c = np.tile(MIEL, (len(V), 1)); m = lambda c, q, k: c * (1 - k) + q * k
    tronco = (x < 9.5) & (z > 9); c = m(c, LOMITO, suave(16.4, 18.6, z) * (x < 10)[:, None] * .75); c = m(c, LOMITO, suave(-11.5, -22, x) * .6)
    c = m(c, CLARO, suave(13.2, 11., z) * (tronco & (x < 4) & (x > -5) & (abs(y) < 1.9))[:, None]); c = m(c, CLARO, suave(8., 3.5, z) * .55); c = m(c, BLANCO, suave(2.2, 1.1, z) * .8)
    c = m(c, BLANCO, suave(1.9, 1.1, np.hypot(y, (z - 14.2) * .55)) * (x > 8.2)[:, None] * (z < 18)[:, None]); c = m(c, CLARO, suave(22.6, 21.2, z) * (x > 11)[:, None] * .6)
    c = m(c, OSCURO, suave(14.9, 17., x - (z - 22.5) * .5) * (z > 20)[:, None] * .92); o = suave(2.9, 4.2, abs(y)) * (z > 22.5)[:, None] * (x > 9)[:, None]; c = m(c, LOMITO * .72, o); return c
def viste(ar):
    V, F = funde(volumenes(), .34, 5200); H = pesa(V, F); C = pinta(V); partes = [(V, F, H, C)]
    def suma(obs, hueso, color, paso=.2, caras=160, alisa=2): v, f = funde(obs, paso, caras, alisa); partes.append((v, f, [{hueso: 1.}] * len(v), np.tile(color, (len(v), 1))))
    suma([tubo((13., 0, 21.9), (17., 0, 21.6), 1.2, .9, .98)], 'boca', OSCURO * 1.1, caras=260); suma([huevo((16., 0, 22.35), (2.1, .62, .25))], 'lengua', hexa('d0707a'), .16); suma([huevo((18.9, 0, 23.), (.75, .9, .7))], 'cabeza', NEGRO)
    for s in (-1, 1): suma([huevo((14.55, s * 2.0, 24.15), (.55, .42, .55))], 'cabeza', NEGRO, .14, 120); suma([huevo((14.95, s * 2.28, 24.42), .17)], 'cabeza', hexa('fff6e0'), .07, 40, 1); suma([huevo((14.4, s * 1.9, 25.05), (.8, .5, .28))], 'cabeza', CLARO, .14, 90)
    Vt, Ft, Ht, Ct, n = [], [], [], [], 0
    for v, f, h, c in partes: Vt.append(v); Ft += [tuple(i + n for i in q) for q in f]; Ht += h; Ct.append(c); n += len(v)
    ob = pasa.cuerpo('cuerpo', ar, np.concatenate(Vt) * ESC, Ft, Ht, [(0, 0, 0)] * len(Ft)); me = ob.data; C = np.concatenate(Ct); c = np.ones((len(me.loops), 4), 'f4'); i = np.zeros(len(me.loops), int); me.loops.foreach_get('vertex_index', i); c[:, :3] = C[i]; me.color_attributes['Color'].data.foreach_set('color_srgb', c.ravel())
def escala(M): M = M.copy(); M[:3, 3] *= ESC; return M
def arma():
    """Los huesos, cada uno colgado del suyo."""
    ar = bpy.data.objects.new('perro', bpy.data.armatures.new('perro')); bpy.context.scene.collection.objects.link(ar); bpy.context.view_layer.objects.active = ar; bpy.ops.object.mode_set(mode='EDIT'); Q = {k: escala(v) for k, v in parado().items()}
    for n in PADRE: b = ar.data.edit_bones.new(n); b.head = Q[n][:3, 3] / pasa.PX; b.tail = (Q[n][:3, 3] + Q[n][:3, 2]) / pasa.PX; b.align_roll(Q[n][:3, 0])
    for n, p in PADRE.items():
        if p: ar.data.edit_bones[n].parent = ar.data.edit_bones[p]
    bpy.ops.object.mode_set(mode='OBJECT')
    for b in ar.pose.bones: b.rotation_mode = 'QUATERNION'
    return ar, {n: np.linalg.inv(Q[n]) for n in PADRE}
def anima(ar, QI, nombre, cuadros, fps):
    ar.animation_data_create(); ac = bpy.data.actions.new(nombre); ar.animation_data.action = ac; antes = {}
    for i, O in enumerate(cuadros):
        f = 1 + i * pasa.FPS / fps; P = {}
        for n, p in PADRE.items():
            A = escala(O[n]) @ QI[n]; A[:3, 3] /= pasa.PX; b = ar.pose.bones[n]; r = b.bone.matrix_local; P[n] = Matrix(A.tolist()) @ r; b.matrix_basis = (r.inverted() @ P[n]) if not p else (P[p] @ ar.pose.bones[p].bone.matrix_local.inverted() @ r).inverted() @ P[n]; q = b.rotation_quaternion.copy()
            if n in antes and antes[n].dot(q) < 0: q.negate(); b.rotation_quaternion = q
            antes[n] = q; b.keyframe_insert('location', frame=f); b.keyframe_insert('rotation_quaternion', frame=f)
    ar.animation_data.action = None; t = ar.animation_data.nla_tracks.new(); t.name = nombre; t.strips.new(nombre, 1, ac)
# ---------- cómo se mueve ----------
suave = lambda k: (lambda q: q * q * (3 - 2 * q))(min(1., max(0., k)))
def mezcla(a, b, k): return {n: [tuple(u + (v - u) * k for u, v in zip(p, q)) for p, q in zip(a[n], b[n])] if n == 'pies' else tuple(u + (v - u) * k for u, v in zip(a[n], b[n])) if n == 'cg' else a[n] + (b[n] - a[n]) * k for n in BASE}
def claves(l):
    """Entre poses: (cuándo, pose), con 0 a 1 para todo el movimiento."""
    l = [(a, {**BASE, **p}) for a, p in l]
    def f(t):
        for (a, p), (b, q) in zip(l, l[1:]):
            if t <= b: return mezcla(p, q, suave((t - a) / (b - a)))
        return l[-1][1]
    return f
def menea(t, cuanto, k=1, demora=.07): return tuple(cuanto * (.55 + .12 * i) * S(t, k, -demora * i * k) for i in range(N_COLA)) # la ola va de la raíz a la punta
def pisa(u, d, A, alto, mano, lejos=0.):
    """Un pie: apoya y va para atrás parejo, despega con los dedos, vuelve doblado por el aire y se estira para pisar."""
    u %= 1.
    if u < d: s = u / d; return (lejos + A - 2 * A * s, 0., 9 - 34 * s ** 2.4)
    v = (u - d) / (1 - d); e = suave(v); return (lejos - A + 2 * A * e, alto * math.sin(math.pi * v ** .85), -25 + 34 * e - (58 if mano else 30) * math.sin(math.pi * min(1, v * 1.1)) ** 1.3)
def camina(t, **k): return {**k, 'pies': [pisa(t + f, .62, 7., 2.8, i < 2) for i, f in enumerate((.25, .75, 0, .5))], 'z': k.get('z', 0) - .3 + .3 * S(t, 2, .1), 'gp': 3.5 * S(t, 1, .25), 'gc': -4. * S(t, 1, .0), 'rol': 1.8 * S(t, 1, .1), 'cue': k.get('cue', 6) + 2.5 * S(t, 2, .3), 'cab': k.get('cab', 5) + 1.5 * S(t, 2, .4), 'cg': menea(t, 13)}
def trota(t): return {'pies': [pisa(t + f, .46, 7.6, 4.2, i < 2) for i, f in enumerate((0, .5, .5, 0))], 'z': .2 + .75 * S(t, 2, -.02), 'inc': .8 * S(t, 2, .2), 'gp': 1.6 * S(t, 1, .2), 'gc': -2.4 * S(t), 'cue': 2 + 2 * S(t, 2, .2), 'cab': 3, 'boca': 12 + 3 * S(t, 2), 'lengua': .8, 'cola': 6, 'curva': -14, 'cg': menea(t, 7), 'ore': 9 * S(t, 2, .25)}
def galope(t): # las de atrás pegan casi juntas, se estira en el aire, caen las manos y se junta
    f = math.cos((t - .95) * math.tau); return {'pies': [pisa(t - .45, .27, 7.6, 5., True, 1.6), pisa(t - .56, .27, 7.6, 5., True, 1.6), pisa(t, .28, 7.8, 4.4, False, 2.), pisa(t - .1, .28, 7.8, 4.4, False, 2.)], 'z': -.9 + .9 * math.cos(2 * (t - .36) * math.tau), 'inc': 6 * S(t, 1, -.4), 'fp': 9 * f, 'fc': -15 * f, 'cue': 22 - 8 * f, 'cab': 5, 'boca': 15, 'lengua': 1, 'cola': -4 + 14 * S(t, 1, .1), 'curva': -5 + 9 * S(t, 1, -.1), 'ore': 26 * S(t, 1, .05) - 14}
SENT = dict(inc=-36, x=-1.2, z=-4.4, fp=8, fc=-14, cue=-6, cab=2, cola=-24, curva=-4, pies=[(-1.4, 0, 0), (-1.4, 0, 0), (4.2, 0, 62), (4.2, 0, 62)], abre=.3)
BRAVO = dict(z=-1.7, inc=5, fp=2, x=-.6, cue=40, cab=3, boca=7, ore=-38, cola=2, curva=-6, pies=[(2.6, 0, 6), (1.4, 0, 2), (-1.4, 0, -6), (-2.6, 0, -12)], abre=.5)
def torea(t): k = max(0., S(t, 2)) ** .7 * (1. if t < .5 else .8); return {**BRAVO, 'x': -.6 + 1.5 * k, 'z': -1.7 + .9 * k, 'inc': 5 - 6 * k, 'cue': 30 - 16 * k, 'cab': 4 - 16 * k, 'boca': 5 + 25 * k, 'lengua': .35 * k, 'cg': menea(t, 5, 2)}
MUERDE = claves([(0, {**BRAVO, 'x': -2., 'z': -3., 'boca': 8}), (.3, {**BRAVO, 'x': 5.2, 'z': 1.2, 'inc': -15, 'cue': 30, 'cab': -4, 'boca': 32, 'pies': [(7, 4, -30), (6, 3.4, -40), (-2.4, 0, -28), (-3, 0, -30)]}), (.46, {**BRAVO, 'x': 6., 'z': -.4, 'inc': -2, 'cue': 38, 'cab': 8, 'boca': 2, 'pies': [(7.4, 0, 6), (6.4, 0, 4), (-1, 0, -28), (-2, 0, -30)]}), (.72, {**BRAVO, 'x': 4., 'z': -1.6, 'cue': 42, 'cab': 12, 'boca': 2, 'pies': [(6.4, 0, 8), (5.4, 0, 8), (0, 0, -8), (-1.4, 0, -12)]}), (1, BRAVO)])
def muerde(t): p = MUERDE(t); k = max(0., 1 - abs(t - .6) / .2); return {**p, 'cabg': 26 * k * S(t, 5), 'cueg': 10 * k * S(t, 5, -.05), 'cabr': 16 * k * S(t, 5, .1)}
def tironea(t): a = S(t); return {**BRAVO, 'x': -3.2 - 1.3 * S(t, 2), 'z': -3.4, 'inc': 8, 'fc': -10, 'cue': 34 + 5 * S(t, 2), 'cab': -8 + 6 * S(t, 2, .1), 'boca': 5, 'cabg': 20 * a, 'cueg': 14 * S(t, 1, -.06), 'cabr': 18 * S(t, 1, .08), 'gp': 6 * S(t, 1, -.1), 'gc': -4 * S(t, 1, -.16), 'cola': -6, 'cg': menea(t, 12), 'pies': [(3.6, 0, 16), (2.8, 0, 16), (.6, 0, 18), (-.6, 0, 14)]}
CAIDO = dict(z=-6.4, x=-3.4, inc=-9, fc=-14, rol=-15, gc=14, cue=34, cab=26, cabr=-18, boca=12, cola=34, ore=-34, pies=[(2.6, 0, 22), (.6, 0, 18), (3.6, 0, 62), (2., 0, 58)], abre=1.4)
CAE = claves([(0, BRAVO), (.2, {**BRAVO, 'x': -3.4, 'z': -2.4, 'inc': -12, 'rol': -12, 'boca': 24}), (.48, CAIDO), (.66, {**CAIDO, 'cab': 12}), (1, {**BRAVO, 'x': -1.})])
def escarba(t): a, b = S(t), S(t, 1, .5); q = lambda s, c: (3.6 + 3.8 * s, 1.5 + 1.9 * c, -24 + 30 * s); return {'z': -3.4 + .3 * S(t, 2), 'inc': 15, 'fp': 6, 'fc': -4, 'cue': 46, 'cab': 46 + 4 * S(t, 2), 'gp': 4 * a, 'rol': 3 * a, 'cola': -22, 'curva': -10, 'cg': menea(t, 16), 'ore': 10 * S(t, 2), 'pies': [q(a, S(t, 1, .25)), q(b, S(t, 1, .75)), (-1.4, 0, 4), (-2.2, 0, 4)], 'abre': .5}
ANIM = {'quieto': (2.4, 16, lambda t: {'z': -.25 + .22 * S(t, 2), 'fp': .8 * S(t, 2), 'cue': -3 + 2 * S(t), 'cab': 2 + 2.5 * S(t, 1, .2), 'cabg': 13 * S(t, 1, .3), 'cabr': 3 * S(t), 'gc': 1.5 * S(t, 4), 'cg': menea(t, 20, 4), 'boca': 11 + 4 * S(t, 8), 'lengua': .85, 'cola': 4, 'curva': -13, 'pies': [(.6, 0, 0), (-.4, 0, 0), (-.8, 0, 0), (.8, 0, 0)]}),
    'camina': (.76, 30, camina), 'trota': (.5, 32, trota), 'corre': (.42, 36, galope),
    'sentado': (3.2, 14, lambda t: {**SENT, 'z': -4.4 + .15 * S(t, 2), 'cab': 2 + 3 * S(t), 'cabg': 16 * S(t, 1, .2), 'cabr': 7 * S(t, 1, .1), 'cg': menea(t, 18, 4), 'boca': 10 + 4 * S(t, 10), 'lengua': .8}),
    'torea': (.96, 28, torea), 'grune': (1., 22, lambda t: {**BRAVO, 'cabg': 1.6 * S(t, 9), 'cue': 44 + 1.2 * S(t, 2), 'boca': 9 + 1.5 * S(t, 9), 'x': -1. + .3 * S(t), 'z': -2. + .2 * S(t, 2)}), 'muerde': (.6, 36, muerde), 'tironea': (.6, 30, tironea),
    'mimo': (1.6, 20, lambda t: {**SENT, 'cue': -12 + 4 * S(t, 2), 'cab': -14 + 5 * S(t, 2), 'cabg': 8 * S(t, 1, .2), 'cabr': 12 * S(t), 'ore': -26 + 8 * S(t, 2), 'cg': menea(t, 24, 3), 'x': -1.2 + .3 * S(t, 2), 'boca': 9, 'lengua': .7}),
    'huele': (.9, 26, lambda t: {**camina(t, z=-1.2, inc=7, fp=6, cue=62), 'cab': 48 + 4 * S(t, 4), 'cabg': 16 * S(t), 'cueg': 9 * S(t, 1, .05), 'cola': 2, 'curva': -12}), 'cae': (.78, 30, lambda t: CAE(t)), 'escarba': (.42, 32, escarba)}
if __name__ == '__main__':
    pasa.limpia(); ar, QI = arma(); viste(ar)
    for n, (d, fps, f) in ANIM.items(): k = max(2, round(d * fps)); anima(ar, QI, n, [huesos(f(i / k)) for i in range(k + 1)], k / d)
    pasa.guarda('perro'); M = ESC / pasa.PX
    print('m/s a los que pisa sin patinar:', {n: round(2 * A * M / (d * ANIM[n][0]), 2) for n, A, d in (('camina', 7., .62), ('trota', 7.6, .46), ('corre', 7.7, .275), ('huele', 7. * .76 / .76, .62))})
