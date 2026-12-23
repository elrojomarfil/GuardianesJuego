"""El valle de los Caps. 1 y 2: lo que se modela con Blender (la acequia de tierra, las cepas, el nido del Ente) y la luz de la noche con Cycles.
Lee modelos/basevalle.* (herramientas/exportar_valle.js) y escribe datos/valle.malla.bin, valle.grupos.json, arte/atlas-valle.png y arte/luz-valle.png.
En el mapa de luz: rojo = la luna que llega de verdad (con las sombras de casas, árboles y viñas), verde = faroles, ventanas y fogón, azul = lo que
rebota de la luna, alfa = rincones.   MUESTRAS=64 python herramientas/modelar_valle.py
Medidas del juego: x a la derecha, y hacia abajo (el piso es 183), z hacia el fondo. En Blender: (x, z, 183 - y)."""
import json, math, os
import bpy, bmesh
import numpy as np
from mathutils import Vector, noise, Matrix
from comun import *
from PIL import Image
MUESTRAS = int(os.environ.get('MUESTRAS', 64)); LW, LH = 2048, 1024; R = np.random.default_rng(23)
LUNA = Vector((34, -62, -58)).normalized() # hacia dónde va la luz de la luna, en ejes de Blender
VAL = json.load(open(f'{D}/datos/valle.json')); INFO = json.load(open(f'{D}/modelos/basevalle.grupos.json')); X0, X1, FIN_VINA = -420, 4380, 2480
CLAROS = [(-400, 60, 60), (96, 520, 190), (540, 578, 90), (700, 812, 120), (826, 948, 90), (1040, 1128, 150), (1150, 1370, 180), (1540, 1610, 120), (1690, 1960, 190), (2010, 2160, 120)] # los mismos de dos5d/valle.js
base = np.fromfile(f'{D}/modelos/basevalle.malla.bin', '<f4').reshape(-1, 6, 12)
atlas = ATLAS['im'] = np.array(Image.open(f'{D}/modelos/basevalle.atlas.png').convert('RGBA')); ATLAS['lado'] = atlas.shape[0]; ATLAS['y0'] = int(np.nonzero(atlas[..., 3].any(1))[0].max()) + 5
MARCA = {} # dónde quedó cada textura de tierra en el atlas
queda = []
for g in INFO['grupos']:
    for q in base[g['i'] // 6:(g['i'] + g['n']) // 6]:
        if q[:, 0].min() < -8000: MARCA[int(q[:, 1].min() // 200)] = (q[:, 3].min(), q[:, 4].min(), np.ptp(q[:, 3]), np.ptp(q[:, 4]))
        else: queda.append((g, q))
TIERRA, BARRO, RAIZ, CORTEZA, _ = (MARCA[i] for i in range(5))
for a in [('pasto', (78, 94, 50), 'hoja', .16), ('pasto2', (108, 110, 62), 'hoja', .14), ('paja', (164, 146, 92), 'liso', .1), ('hoja', (62, 100, 48), 'hoja', .16), ('baba', (70, 200, 110), 'liso', .2), ('seco', (96, 84, 74), 'madera', .12)]: parche(*a)
def textura(t, fu, fv): return lambda x, y, z, n: (t[0] + .5 + fu(x, y, z) % 1 * (t[2] - 1), t[1] + .5 + fv(x, y, z) % 1 * (t[3] - 1))
ruido = lambda x, s=0., e=.02: noise.noise(Vector((x * e, s, 0)))

# ---------- la acequia: una zanja de tierra, con el borde levantado por la pala y la orilla comida por el agua ----------
PERFIL = [(-44, .2), (-47.5, -1.2), (-51, -1.0), (-54, .8), (-57.5, 4.2), (-62, 7.6), (-69, 9.2), (-77, 9.6), (-84, 9.), (-89, 6.6), (-93, 3.6), (-97, 1.6), (-101, 1.9), (-106, 4.4), (-113, 7.1)]
bm = bmesh.new(); uvl = bm.loops.layers.uv.new('atlas'); xs = list(range(X0, X1 + 1, 8)); filas = []
for x in xs:
    f = []
    for i, (z, y) in enumerate(PERFIL):
        k = min(1, i / 2, (len(PERFIL) - 1 - i) / 2); lado = 1 if i < 7 else -1
        f.append(bm.verts.new(B(x, F + y + k * (1.1 * ruido(x, i * .6, .05) + .5 * ruido(x, i * .9 + 40, .16)), z + k * lado * (3.4 * ruido(x, 7 + lado, .022) + 1.4 * ruido(x, 17 + lado, .09)))))
    filas.append(f)
for i in range(len(xs) - 1):
    for j in range(len(PERFIL) - 1):
        c = bm.faces.new((filas[i][j], filas[i + 1][j], filas[i + 1][j + 1], filas[i][j + 1])); u = TIERRA[0] + i % 64 * 8; a, b = (TIERRA[1] + 1 + 86 * q / (len(PERFIL) - 1) for q in (j, j + 1))
        for l, (p, q) in zip(c.loops, ((u + .3, a), (u + 7.7, a), (u + 7.7, b), (u + .3, b))): l[uvl].uv = (p / ATLAS['lado'], 1 - q / ATLAS['lado'])
def pone(nombre, bm, tela, brillo=0., relieve=.5, uv=None, emite=0., suave=True): objeto(nombre, bm, tela, brillo, relieve, uv, suave); OBJ[-1]['emite'] = emite
bmesh.ops.recalc_face_normals(bm, faces=bm.faces); me = bpy.data.meshes.new('acequia'); bm.to_mesh(me); bm.free(); o = bpy.data.objects.new('acequia', me); E.collection.objects.link(o); me.polygons.foreach_set('use_smooth', [True] * len(me.polygons)); o['brillo'], o['relieve'], o['emite'] = .12, .8, 0.; OBJ.append(o)
# terrones y yuyos de las orillas
def yuyo(bm, x, y, z, h, n):
    for _ in range(n):
        a = R.random() * 6.283; r = R.random() * 2.2; d = Vector((math.cos(a), math.sin(a) * .7, 0)); p = B(x, y, z) + d * r; k = h * (.55 + R.random() * .6); w = Vector((-d.y, d.x, 0)) * (.45 + R.random() * .35); w.x += .25; q = p + Vector((0, 0, k * .6)) + d * k * .14; f = p + Vector((0, 0, k)) + d * k * .42
        v = [bm.verts.new(c) for c in (p - w, p + w, q + w * .8, q - w * .8, f)]; bm.faces.new(v[:4]); bm.faces.new((v[3], v[2], v[4]))
cerca = lambda x, w=0: any(g - 4 - w < x < g + 20 + w for g in VAL['gates'])
for nom, z, cada, alto in (('pasto', -46, 21, 6.), ('pasto2', -48, 34, 8.), ('pasto', -100, 26, 6.5), ('paja', -102, 47, 9.), ('pasto2', -108, 30, 6.)):
    bm = bmesh.new(); x = X0 + R.random() * 20
    while x < X1:
        if not cerca(x) and ruido(x, z * .3, .013) > -.22: yuyo(bm, x, F + (4.5 if z < -104 else 1.6 if z < -90 else -.6), z + R.random() * 3 - 1.5, alto, int(4 + R.random() * 5))
        x += cada * (.4 + R.random() * 1.2)
    pone(f'yuyos{int(-z)}-{nom}', bm, nom, 0, .15, suave=False)
bm = bmesh.new()
for x in np.arange(X0, X1, 17.):
    x += R.random() * 14
    if cerca(x): continue
    z = -47 - R.random() * 4 if R.random() < .55 else -97 - R.random() * 5; s = .8 + R.random() * 1.7; m = Matrix.Translation(B(x, F + (.2 if z > -60 else 2.), z)) @ Matrix.Rotation(R.random() * 6, 4, 'Z') @ Matrix.Diagonal((s * 1.4, s, s * .8, 1)); bmesh.ops.create_icosphere(bm, subdivisions=1, radius=1, matrix=m)
pone('terrones', bm, 'seco', 0, .3, textura(CORTEZA, lambda x, y, z: (x + z) * .05, lambda x, y, z: (y + z) * .05))

# ---------- las cepas: un tronco viejo y retorcido en la punta de cada hilera ----------
hil = []; x, n = X0 + 10, 0
while x < FIN_VINA:
    c = next((q for q in CLAROS if q[0] - 8 < x < q[1] + 8), None); hil.append((x, c[2] if c else 42)); x += 27; n += 1
cort = textura(CORTEZA, lambda x, y, z: (x * 1.7 + z) * .045, lambda x, y, z: y * .02)
for k in range(0, len(hil), 6):
    bm = bmesh.new()
    for x, z in hil[k:k + 6]:
        for dz in ((3, 25) if z < 100 else (3,)):
            s = R.random() * 90; pts = [B(x + 3.4 * noise.noise(Vector((s, t * 2.4, 0))) * (1 - t * .3), F + .8 - 21 * t, z + dz + 4 * noise.noise(Vector((s + 9, t * 2.4, 3)))) for t in np.linspace(0, 1, 7)]
            t = tubo(pts, lambda a: 2.3 - 1. * a + .5 * math.sin(a * 9 + s) * (1 - a), 5); t.to_mesh(q := bpy.data.meshes.new('t')); t.free(); bm.from_mesh(q); bpy.data.meshes.remove(q)
            for l in (-1, 1): t = tubo([pts[-1] + Vector((0, l * a * 11, 1.6 * math.sin(a * 3) + noise.noise(Vector((s, a * 3, l))))) for a in (0, .35, .7, 1)], lambda a: 1.2 - .7 * a, 4); t.to_mesh(q := bpy.data.meshes.new('t')); t.free(); bm.from_mesh(q); bpy.data.meshes.remove(q)
    pone(f'cepas-{k // 6}', bm, 'seco', 0, .6, cort)

# ---------- el nido del Ente: la tierra reventada desde abajo, las raíces que trajo y el árbol que se secó ----------
CX, CZ = 2088, 74; bm = bmesh.new(); gx, gz = np.arange(1966, 2212, 7), np.arange(19, 134, 7); V = {}
def loma(x, z):
    a = math.atan2((z - CZ) * 1.5, x - CX); d = math.hypot(x - CX, (z - CZ) * 1.75) / (64 + 14 * noise.noise(Vector((math.cos(a) * 1.4, math.sin(a) * 1.4, 5)))); b = max(0, 1 - max(0, d - 1) / .75); b = b * b * (3 - 2 * b)
    if d < 1: b = max(.12, (d ** 3)) # adentro, el pozo
    return b * (11 + 5 * noise.noise(Vector((x * .05, z * .05, 2))) + 3 * noise.noise(Vector((x * .13, z * .13, 9)))) + .35
for x in gx:
    for z in gz: V[x, z] = bm.verts.new(B(x + 2 * noise.noise(Vector((x, z, 1.5)) * .3), F - loma(x, z) + (1.2 if x in (gx[0], gx[-1]) or z in (gz[0], gz[-1]) else 0), z))
for a, b in zip(gx, gx[1:]):
    for c, d in zip(gz, gz[1:]): bm.faces.new((V[a, c], V[b, c], V[b, d], V[a, d]))
pone('nido', bm, 'seco', .1, .9, lambda x, y, z, n: (BARRO[0] + 3 + (x - 1960) % 250, BARRO[1] + 118 - (z - 18) % 116))
rz = textura(RAIZ, lambda x, y, z: (x + z * .6) * .011, lambda x, y, z: (y * 1.6 + z) * .03)
for i in range(22):
    a = i / 22 * 6.283 + R.random() * .3; L = 60 + R.random() * 70; s = R.random() * 99; alt = 7 + R.random() * 20; pts = []
    for t in np.linspace(0, 1, 13): x = CX + math.cos(a) * (22 + L * t) + 13 * noise.noise(Vector((s, t * 3, 0))); z = CZ + math.sin(a) * (16 + L * .55 * t) + 9 * noise.noise(Vector((s, t * 3, 7))); z = max(17., z); pts.append(B(x, F - max(-1.5, loma(x, z) * (1 - t) + alt * math.sin(min(1, t * 1.25) * math.pi) * (.6 + .4 * noise.noise(Vector((s, t * 4, 3)))) - 2.5 * t), z))
    pone(f'raiz-{i}', tubo(pts, lambda t, g=3.4 + R.random() * 3: g * (1 - t) ** .7 + .5, 7), 'seco', .35, .7, rz)
for i in range(15): # la baba, en los charcos
    a = R.random() * 6.283; d = 30 + R.random() * 62; x, z = CX + math.cos(a) * d, max(18, CZ + math.sin(a) * d * .6); r = 3 + R.random() * 6; bm = bmesh.new(); c = bm.verts.new(B(x, F - loma(x, z) - .7, z)); an = [bm.verts.new(B(x + math.cos(t) * r * (1.2 + .4 * noise.noise(Vector((t, i, 0)))), F - loma(x, z) - .25, z + math.sin(t) * r * .62)) for t in np.arange(12) / 12 * 6.283]
    for j in range(12): bm.faces.new((c, an[j], an[(j + 1) % 12]))
    pone(f'baba-{i}', bm, 'baba', .9, .2, emite=.5)
def rama(bm, p, d, g, l, n):
    pts = [p]; s = R.random() * 99
    for i in range(5): d = (d + Vector((noise.noise(Vector((s, i * .8, 0))), noise.noise(Vector((s, i * .8, 5))) * .6, .1)) * .45).normalized(); pts.append(pts[-1] + d * l / 5)
    t = tubo(pts, lambda a: g * (1 - .55 * a), 6 if g > 2 else 4); t.to_mesh(q := bpy.data.meshes.new('t')); t.free(); bm.from_mesh(q); bpy.data.meshes.remove(q)
    if n: [rama(bm, pts[k], (d + Vector((math.cos(a := R.random() * 6.283), math.sin(a) * .5, R.random() * .7))).normalized(), g * .55, l * (.55 + R.random() * .2), n - 1) for k in (5, 5, 3)]
for x, z, h in ((2196, 104, 62), (1978, 122, 46)): bm = bmesh.new(); rama(bm, B(x, F + 1, z), Vector((.1, 0, 1)), 5.2 * h / 62, h, 3); pone(f'arbol-{x}', bm, 'seco', 0, .6, cort)
Image.fromarray(atlas).save(f'{D}/arte/atlas-valle.png'); bpy.context.view_layer.update()

# ---------- la luz ----------
im = bpy.data.images.load(f'{D}/arte/atlas-valle.png'); mapa = bpy.data.images.new('luz', LW, LH, float_buffer=True)
def material(nombre, hoja):
    mat = bpy.data.materials.new(nombre); mat.use_nodes = True; nt = mat.node_tree; nt.nodes.clear(); N = lambda t: nt.nodes.new('ShaderNode' + t); un = lambda a, b: nt.links.new(a, b)
    sal, dif, tr, mx, tx, um, lm, u2 = N('OutputMaterial'), N('BsdfDiffuse'), N('BsdfTransparent'), N('MixShader'), N('TexImage'), N('UVMap'), N('TexImage'), N('UVMap'); um.uv_map = 'atlas'; u2.uv_map = 'luz'; tx.image = im; tx.interpolation = 'Closest'; lm.image = mapa; cuerpo = dif
    un(um.outputs[0], tx.inputs[0]); un(u2.outputs[0], lm.inputs[0]); un(tx.outputs[0], dif.inputs[0]); un(tx.outputs[1], mx.inputs[0]); un(tr.outputs[0], mx.inputs[1])
    if hoja: tl, m2 = N('BsdfTranslucent'), N('MixShader'); m2.inputs[0].default_value = .5; un(tx.outputs[0], tl.inputs[0]); un(dif.outputs[0], m2.inputs[1]); un(tl.outputs[0], m2.inputs[2]); cuerpo = m2 # las hojas dejan pasar la luna, que viene de atrás
    un(cuerpo.outputs[0], mx.inputs[2]); un(mx.outputs[0], sal.inputs[0]); nt.nodes.active = lm; return mat
MATS = [material('suelo', False), material('hojas', True)]
fijos = [q for g, q in queda if g['tipo'] == 'fijo']; movil = [(g, [q for h, q in queda if h is g]) for g in INFO['grupos'] if g['tipo'] != 'fijo']
H = np.array(INFO['hojas']); hoja = [bool(((H[:, 0] - 1 <= (u := q[:, 3].mean())) & (u <= H[:, 0] + H[:, 2] + 1) & (H[:, 1] - 1 <= (v := q[:, 4].mean())) & (v <= H[:, 1] + H[:, 3] + 1)).any()) for q in fijos]
rec = []
for k, q in enumerate(fijos): # cada cuadrilátero tiene su rectángulo en el mapa de luz; cuanto más lejos, más chico
    p = q[:, :3].astype(float); e = p[1:] - p[0]; L = sorted((np.linalg.norm(v), i) for i, v in enumerate(e) if np.linalg.norm(v) > 1e-3)
    if not L: rec.append((k, 0, 0, p[:, :2] * 0)); continue
    zc = p[:, 2].min(); de = (.62 if zc < 60 else .45 if zc < 200 else .12 if zc < 700 else .03) * (.4 if hoja[k] else 1)
    if np.ptp(p[:, 2]) > 400 and abs(q[0, 6]) > .9: de = min(de, .2)
    u = e[L[0][1]] / L[0][0]; w = max((v - u * (v @ u) for v in e), key=np.linalg.norm); w = w / max(np.linalg.norm(w), 1e-6); c = np.stack([(p - p[0]) @ u, (p - p[0]) @ w], 1); c -= c.min(0); t = np.maximum(1, np.ceil(c.max(0) * de)); c = c / np.maximum(c.max(0), 1e-6) * t; rec.append((k, int(t[0]), int(t[1]), c))
uv2 = np.zeros((len(fijos), 6, 2)); x = y = h = 1
for k, a, b, c in sorted(rec, key=lambda r: -max(1, min(r[1], r[2]))):
    if a < b: a, b, c = b, a, c[:, ::-1]
    if x + a + 3 > LW: x = 1; y += h; h = 0
    uv2[k] = c + (x + .5, y + .5); x += a + 3; h = max(h, b + 3)
print('mapa de luz: filas usadas', y + h, 'de', LH, 'cuadriláteros', len(fijos), 'triángulos nuevos', sum(len(p.vertices) - 2 for o in OBJ for p in o.data.polygons), flush=True); assert y + h < LH
me = bpy.data.meshes.new('valle'); P = np.stack([q[:, :3] for q in fijos]).reshape(-1, 3); NO = np.stack([q[:, 5:8] for q in fijos]).reshape(-1, 3); W = P[:, [0, 2, 1]] * (1, 1, -1); gn = np.cross(W[1::3] - W[::3], W[2::3] - W[::3]); al = (gn * (NO[::3][:, [0, 2, 1]] * (1, 1, -1))).sum(1) >= 0
me.from_pydata([B(*p) for p in P.tolist()], [], [(i, i + 1, i + 2) if al[i // 3] else (i, i + 2, i + 1) for i in range(0, len(P), 3)])
for nom, dat in (('atlas', np.stack([q[:, 3:5] for q in fijos]).reshape(-1, 2) / ATLAS['lado']), ('luz', uv2.reshape(-1, 2) / (LW, LH))): l = me.uv_layers.new(name=nom); dat = np.stack([dat[:, 0], 1 - dat[:, 1]], 1)[[l2.vertex_index for l2 in me.loops]]; l.data.foreach_set('uv', dat.astype('f').ravel())
me.uv_layers['luz'].active = True; me.uv_layers['luz'].active_render = True; piso = bpy.data.objects.new('valle', me); E.collection.objects.link(piso); [me.materials.append(m) for m in MATS]; me.polygons.foreach_set('material_index', np.repeat(np.array(hoja, 'i'), 2))
for o in OBJ: o.data.materials.clear(); o.data.materials.append(MATS[1 if o.name.startswith('yuyos') else 0])
def foco(n, p, e, tam=None):
    l = bpy.data.lights.new(n, 'AREA' if tam else 'POINT'); l.energy = e; o = bpy.data.objects.new(n, l); o.location = p; E.collection.objects.link(o)
    if tam: l.shape = 'RECTANGLE'; l.size, l.size_y = tam; o.rotation_euler = (math.pi / 2, 0, 0) # de cara al camino
    else: l.shadow_soft_size = 2.2
    return o
sol = bpy.data.lights.new('luna', 'SUN'); sol.energy = math.pi; sol.angle = .02; os_ = bpy.data.objects.new('luna', sol); os_.rotation_mode = 'QUATERNION'; os_.rotation_quaternion = LUNA.to_track_quat('-Z', 'Y'); E.collection.objects.link(os_); FOCOS = []
for l in VAL['luces']: FOCOS.append(foco('fogon', B(l['x'], F - 14, -5), 2.3e5) if l['tipo'] == 'fuego' else foco('farol', B(l['x'], F - 55, 12) if l['x'] > 3400 else B(l['x'], F - 60, -4), 3.2e5) if l['tipo'] == 'farol' else foco('ventana', B(l['x'], F - 31, 44), 9e4, (16, 18)))
E.render.engine = 'CYCLES'; cy = E.cycles; cy.device = 'CPU'; cy.samples = MUESTRAS; cy.max_bounces = 3; cy.use_denoising = False; cy.transparent_max_bounces = 16; w = bpy.data.worlds.new('w'); E.world = w; w.light_settings.distance = 40; b = E.render.bake; b.margin = 2; b.use_clear = True; cy.sample_clamp_indirect = 4
for o in OBJ: o.data.color_attributes.new('luz', 'FLOAT_COLOR', 'POINT')
bpy.ops.wm.save_as_mainfile(filepath=f'{D}/modelos/valle.blend', compress=True)
info = {o.name: (o['emite'], o['brillo'], o['relieve']) for o in OBJ}; mf = []
for o in OBJ: mf += [info[o.name]] * len(o.data.vertices)
bpy.ops.object.select_all(action='DESELECT')
for o in OBJ: o.select_set(True)
bpy.context.view_layer.objects.active = OBJ[0]; junto = OBJ[0]; bpy.ops.object.join(); jm = junto.data; jm.color_attributes.active_color = jm.color_attributes['luz']; mf = np.array(mf, 'f')
def hornea(tipo, muestras, **k):
    r = {}; cy.samples = muestras
    for ob, meta in ((piso, 'IMAGE_TEXTURES'), (junto, 'VERTEX_COLORS')):
        bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active = ob; b.target = meta; bpy.ops.object.bake(type=tipo, **k)
        if meta == 'IMAGE_TEXTURES': a = np.empty(LW * LH * 4, 'f'); mapa.pixels.foreach_get(a); r['i'] = a.reshape(LH, LW, 4)[::-1, :, 0].copy()
        else: a = np.empty(len(ob.data.vertices) * 4, 'f'); ob.data.color_attributes['luz'].data.foreach_get('color', a); r['v'] = a.reshape(-1, 4)[:, 0].copy()
    return r
def prende(luna, focos): os_.hide_render = not luna; [setattr(o, 'hide_render', not focos) for o in FOCOS]
ao = hornea('AO', MUESTRAS); print('rincones', flush=True); prende(True, False); lu = hornea('DIFFUSE', max(4, MUESTRAS // 2), pass_filter={'DIRECT'}); re = hornea('DIFFUSE', MUESTRAS, pass_filter={'INDIRECT'}); print('luna', flush=True); prende(False, True); fa = hornea('DIFFUSE', MUESTRAS, pass_filter={'DIRECT', 'INDIRECT'}); print('faroles', flush=True)
for n, a in (('luna', lu), ('rebote', re), ('faroles', fa), ('rincones', ao)): print(n, 'medio', a['i'].mean().round(3), 'p99', np.percentile(a['i'], 99).round(3), 'vértices', a['v'].mean().round(3), np.percentile(a['v'], 99).round(3))
cod = lambda c, k=1.: np.sqrt(np.clip(c * k, 0, 1))
def alisa(a): n = np.pad(a, 1, 'edge'); return np.median(np.stack([n[1 + i:n.shape[0] - 1 + i, 1 + j:n.shape[1] - 1 + j] for i in (-1, 0, 1) for j in (-1, 0, 1)]), 0)
junta = lambda k, f: np.stack([cod(f(lu[k])), cod(f(fa[k]), .25), cod(f(re[k]), 3), np.clip(f(ao[k]), 0, 1)], -1) # verde: de 0 a 4
Image.fromarray((junta('i', alisa) * 255 + .5).astype(np.uint8), 'RGBA').save(f'{D}/arte/luz-valle.png')

# ---------- salida, igual que los pisos (18 números por vértice) ----------
def arma(q12, u, l): return np.concatenate([q12.reshape(-1, 12), u.reshape(-1, 2), l.reshape(-1, 4)], 1).astype('<f4')
sale, gr, i = [], [], 0
def suma(a, g):
    global i
    sale.append(a); gr.append({'i': i, 'n': len(a), **g}); i += len(a)
QUIETO = {'hx': 0, 'hz': 0, 'hy': 0, 'vel': 5, 'tipo': 'fijo'}; fq = np.stack(fijos); xc = fq[:, :, 0].mean(1); PASO = 480 # en tramos: Godot dibuja solo los que se ven
nz = np.minimum(1, (fq[:, :, 2].min(1) > 230).astype(int))
for t in range(-3, 12):
    m = (np.floor(xc / PASO) == t) & (nz == 0)
    if m.any(): suma(arma(fq[m], uv2[m], np.tile([0, 0, 0, -1.], (m.sum() * 6, 1))), QUIETO)
m = nz == 1; suma(arma(fq[m], uv2[m], np.tile([0, 0, 0, -1.], (m.sum() * 6, 1))), {**QUIETO, 'tipo': 'lejos'})
jm.calc_loop_triangles(); uvl = jm.uv_layers['atlas'].data; vl = junta('v', lambda a: a); por = {}
for t in jm.loop_triangles:
    f = por.setdefault(int(t.center.x // PASO), ([], []))
    for li in t.loops: vi = jm.loops[li].vertex_index; v = jm.vertices[vi]; n = v.normal if t.use_smooth else t.normal; u = uvl[li].uv; f[0].append((v.co.x, F - v.co.z, v.co.y, u.x * ATLAS['lado'], (1 - u.y) * ATLAS['lado'], n.x, -n.z, n.y, mf[vi, 0], mf[vi, 1], 1, mf[vi, 2])); f[1].append(vl[vi])
for k in sorted(por): m = np.array(por[k][0]); suma(arma(m, np.zeros((len(m), 2)), np.array(por[k][1])), {**QUIETO, 'tipo': 'muebles'})
for g, qs in movil: q = np.stack(qs); suma(arma(q, np.zeros((len(q) * 6, 2)), np.tile([.55, 0, 0, 1.], (len(q) * 6, 1))), {k: g[k] for k in ('hx', 'hz', 'hy', 'vel', 'tipo')})
np.concatenate(sale).tofile(f'{D}/datos/valle.malla.bin'); json.dump({'ancho': 18, 'luz': [LW, LH], 'grupos': gr}, open(f'{D}/datos/valle.grupos.json', 'w')); print('triángulos', i // 3, 'grupos', len(gr))
