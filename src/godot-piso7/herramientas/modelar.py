"""Los muebles nuevos de un piso, modelados con Blender, y la luz calculada con Cycles (rincones y rebotes).
Qué muebles lleva cada piso está en piso7.py, piso6.py…; cómo se hacen, en muebles.py.
Lee modelos/baseN.* (lo que salió del juego en JavaScript), saca los muebles hechos con cajas que se reemplazan, modela los nuevos,
calcula la luz y escribe datos/pisoN.malla.bin, pisoN.grupos.json, sueltos.bin/json, arte/atlas-pisoN.png y arte/luz-pisoN.png.
Deja además modelos/pisoN.blend para abrirlo en Blender.   python herramientas/modelar.py 7 (o 6, 5, 1, 0, esc1, esc5)   (con bpy instalado)
Medidas del juego: x a la derecha, y hacia abajo (el piso es 183), z hacia el fondo. En Blender: (x, z, 183 - y)."""
import importlib, json, math, os, sys
import bpy, bmesh
import numpy as np
from mathutils import Vector, noise, Matrix
from comun import *
NP = sys.argv[1] if len(sys.argv) > 1 else '7'; NOMBRE = NP if NP.startswith('esc') else 'piso' + NP; PISO = importlib.import_module('escalera' if NP.startswith('esc') else NOMBRE); SACA = PISO.SACA
ZF = getattr(PISO, 'FONDO', 84.)
MUESTRAS = int(os.environ.get('MUESTRAS', 96)); DENS = .5; LW, LH = 1024, 1024

# ---------- la base, por cuadriláteros ----------
base = np.fromfile(f'{D}/modelos/base{NP}.malla.bin', '<f4').reshape(-1, 6, 12)
grupos = json.load(open(f'{D}/modelos/base{NP}.grupos.json'))['grupos']
def frente(x0, x1, y0, y1):
    """Dónde está en el atlas el dibujo del frente de una caja de la base: así la heladera nueva conserva sus imanes."""
    for q in base:
        p = q[:, :3]
        if np.ptp(p[:, 2]) < .1:
            if abs(p[:, 0].min() - x0) < .6 and abs(p[:, 0].max() - x1) < .6 and abs(p[:, 1].min() - y0) < .6 and abs(p[:, 1].max() - y1) < .6 and p[0, 2] < 62: return q[:, 3].min(), q[:, 4].min()
    raise SystemExit('no encontré el frente')
queda, sacados = [], [0] * len(SACA)
for g in grupos:
    if g['tipo'] in getattr(PISO, 'SACA_TIPOS', []): continue
    for k in range(g['i'] // 6, (g['i'] + g['n']) // 6):
        p = base[k, :, :3]; f = False
        if g['tipo'] == 'fijo':
            for i, s in enumerate(SACA):
                if p[:, 0].min() >= s[0] and p[:, 0].max() <= s[1] and p[:, 1].min() >= s[2] and p[:, 1].max() <= s[3] and p[:, 2].min() >= s[4] and p[:, 2].max() <= s[5] and (len(s) < 7 or np.ptp(p[:, 1]) > 15): f = True; sacados[i] += 1; break
        if not f: queda.append((g, base[k]))
print('sacados', sacados); assert all(sacados), 'algo de SACA no está en la base'

# ---------- texturas nuevas: parches de 96 x 96 en la parte libre del atlas ----------
from PIL import Image
atlas = ATLAS['im'] = np.array(Image.open(f'{D}/modelos/base{NP}.atlas.png').convert('RGBA')); ATLAS['y0'] = max(ATLAS['y0'], int(np.nonzero(atlas[..., 3].any(1))[0].max()) + 5) # el del 5 llega más abajo
for a in [('azul', (60, 92, 100)), ('azul2', (72, 108, 116)), ('mostaza', (186, 148, 62)), ('rosa', (156, 72, 82)), ('marron', (112, 80, 60), 'pana'), ('marron2', (126, 92, 70), 'pana'), ('manta', (146, 54, 48), 'manta', .12),
          ('cortina', (132, 64, 78), 'pana', .07), ('carton', (166, 126, 82), 'liso', .06), ('cinta', (204, 176, 128), 'liso', .04), ('puf', (150, 84, 92), 'pana'), ('bolsa', (40, 40, 48), 'bolsa'), ('hoja', (60, 112, 66), 'hoja'), ('hoja2', (78, 128, 70), 'hoja'), ('hoja3', (46, 88, 54), 'hoja'),
          ('madera', (122, 88, 58), 'madera'), ('blanco', (212, 212, 206), 'liso', .03), ('crema', (216, 212, 196), 'liso', .05), ('metal', (150, 150, 150), 'liso', .05), ('oscuro', (44, 40, 40), 'liso'), ('revoque', (190, 184, 160), 'liso', .1), ('papel', (214, 210, 194), 'liso', .05), ('tallo', (96, 74, 54), 'madera')]: parche(*a)
PISO.arma(frente); Image.fromarray(atlas).save(f'{D}/arte/atlas-{NOMBRE}.png') # el piso puede sumar sus propias telas
bpy.context.view_layer.update()

# ---------- lo suelto: lo mueve la física de Godot, con el color en los vértices (es lo mismo en todos los pisos) ----------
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
im = bpy.data.images.load(f'{D}/arte/atlas-{NOMBRE}.png'); mapa = bpy.data.images.new('luz', LW, LH, float_buffer=True)
mat = bpy.data.materials.new('atlas'); mat.use_nodes = True; nt = mat.node_tree; nt.nodes.clear(); N = lambda t: nt.nodes.new('ShaderNode' + t)
sal, dif, tr, mx, tx, um, lm, u2 = N('OutputMaterial'), N('BsdfDiffuse'), N('BsdfTransparent'), N('MixShader'), N('TexImage'), N('UVMap'), N('TexImage'), N('UVMap'); um.uv_map = 'atlas'; u2.uv_map = 'luz'; tx.image = im; tx.interpolation = 'Closest'; lm.image = mapa
for a, b in ((um.outputs[0], tx.inputs[0]), (u2.outputs[0], lm.inputs[0]), (tx.outputs[0], dif.inputs[0]), (tx.outputs[1], mx.inputs[0]), (tr.outputs[0], mx.inputs[1]), (dif.outputs[0], mx.inputs[2]), (mx.outputs[0], sal.inputs[0])): nt.links.new(a, b)
nt.nodes.active = lm
fijos = [q for g, q in queda if g['tipo'] == 'fijo']; movil = [(g, [q for h, q in queda if h is g]) for g in grupos if g['tipo'] != 'fijo' and g['tipo'] not in getattr(PISO, 'SACA_TIPOS', [])]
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
for i, (x, y, w, h, c) in enumerate(PISO.VENTANAS):
    k = (F - y - h / 2) / 80; LUNAS.append(foco(f'luna-{i}', B(x + w / 2 - 34 * k, F - 1, ZF - 150 * k), .42 * math.pi * w * h, c, (w, h * 1.8)))
SALIDA = [foco('salida', B(x, y, ZF - 16), 4e4, (.2, 1., .5)) for x, y in getattr(PISO, 'SALIDAS', [])] or [foco('salida', B(PISO.SALIDA_X, 103, ZF - 16), 4e4, (.2, 1., .5))]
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
bpy.ops.wm.save_as_mainfile(filepath=f'{D}/modelos/{NOMBRE}.blend', compress=True) # antes de juntar todo: cada mueble queda como un objeto aparte
info = {o.name: (o['brillo'], o['relieve']) for o in OBJ}
nv = 0; mf = []
for o in OBJ: mf += [info[o.name]] * len(o.data.vertices)
for o in OBJ: o.select_set(True)
bpy.context.view_layer.objects.active = OBJ[0]; junto = OBJ[0]; bpy.ops.object.join(); jm = junto.data; jm.color_attributes.active_color = jm.color_attributes['luz']; mf = np.array(mf, 'f')
ao = hornea('AO'); 
def luces(l, s):
    for o in l: o.hide_render = not s
luces(SALIDA, False); reb = hornea('DIFFUSE', {'DIRECT', 'INDIRECT'}); luces(LUNAS, False); luces(SALIDA, True); r2 = hornea('DIFFUSE', {'INDIRECT'}); reb = {k: reb[k] + r2[k] for k in reb}
print('rebote: máximo', reb['i'].max((0, 1)), 'percentil 99', np.percentile(reb['i'], 99, (0, 1)), 'ao medio', ao['i'].mean())
G = float(os.environ.get('GANA', 1)); cod = lambda c: np.sqrt(np.clip(c * G, 0, 1))
def alisa(a): # saca el grano que deja el cálculo con pocas muestras
    n = np.pad(a, ((1, 1), (1, 1), (0, 0)), 'edge'); return np.median(np.stack([n[1 + i:n.shape[0] - 1 + i, 1 + j:n.shape[1] - 1 + j] for i in (-1, 0, 1) for j in (-1, 0, 1)]), 0)
rgba = np.dstack([cod(alisa(reb['i'])), np.clip(ao['i'][..., :1], 0, 1)]); Image.fromarray((rgba * 255 + .5).astype(np.uint8), 'RGBA').save(f'{D}/arte/luz-{NOMBRE}.png')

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
np.concatenate(sale).tofile(f'{D}/datos/{NOMBRE}.malla.bin'); json.dump({'ancho': 18, 'luz': [LW, LH], 'grupos': gr}, open(f'{D}/datos/{NOMBRE}.grupos.json', 'w'))
print('caras dadas vuelta', int((~al).sum()), 'de', len(al)); print('triángulos', i // 3, 'de Blender', len(m) // 3)
