"""La luz al aire libre, horneada con Cycles sobre lo que exporta el juego (cuadriláteros con su textura en un atlas). Lo usa modelar_portada.py.
En el mapa de luz: rojo = la luna que llega, con sus sombras; verde = faroles y lámparas; azul = lo que rebota de la luna; alfa = rincones."""
import json, math, os
import bpy
import numpy as np
from mathutils import Vector
from comun import B, D, E
from PIL import Image

SUAVE = 'SOL' in os.environ # solo la luna, con la sombra de borde blando (scripts/tecnicas.gd): SOL=.14 python herramientas/modelar_cap6.py centro

def reparte(fijos, de, LW, LH):
    """Le da a cada cuadrilátero su rectángulo en el mapa de luz. de(k, p): píxeles de mapa por medida."""
    rec = []
    for k, q in enumerate(fijos):
        p = q[:, :3].astype(float); e = p[1:] - p[0]; L = sorted((np.linalg.norm(v), i) for i, v in enumerate(e) if np.linalg.norm(v) > 1e-3)
        if not L: rec.append((k, 0, 0, p[:, :2] * 0)); continue
        u = e[L[0][1]] / L[0][0]; w = max((v - u * (v @ u) for v in e), key=np.linalg.norm); w = w / max(np.linalg.norm(w), 1e-6); c = np.stack([(p - p[0]) @ u, (p - p[0]) @ w], 1); c -= c.min(0); t = np.maximum(1, np.ceil(c.max(0) * de(k, p))); c = c / np.maximum(c.max(0), 1e-6) * t; rec.append((k, int(t[0]), int(t[1]), c))
    uv = np.zeros((len(fijos), 6, 2)); x = y = h = 1
    for k, a, b, c in sorted(rec, key=lambda r: -max(1, min(r[1], r[2]))):
        if a < b: a, b, c = b, a, c[:, ::-1]
        if x + a + 3 > LW: x = 1; y += h; h = 0
        uv[k] = c + (x + .5, y + .5); x += a + 3; h = max(h, b + 3)
    print('mapa de luz: filas usadas', y + h, 'de', LH, 'cuadriláteros', len(fijos), flush=True); assert y + h < LH, 'no entra en el mapa de luz'
    return uv

def material(im, mapa):
    mat = bpy.data.materials.new('todo'); mat.use_nodes = True; nt = mat.node_tree; nt.nodes.clear(); N = lambda t: nt.nodes.new('ShaderNode' + t); un = nt.links.new
    sal, dif, tr, mx, tx, um, lm, u2 = N('OutputMaterial'), N('BsdfDiffuse'), N('BsdfTransparent'), N('MixShader'), N('TexImage'), N('UVMap'), N('TexImage'), N('UVMap'); um.uv_map = 'atlas'; u2.uv_map = 'luz'; tx.image = im; tx.interpolation = 'Closest'; lm.image = mapa
    un(um.outputs[0], tx.inputs[0]); un(u2.outputs[0], lm.inputs[0]); un(tx.outputs[0], dif.inputs[0]); un(tx.outputs[1], mx.inputs[0]); un(tr.outputs[0], mx.inputs[1]); un(dif.outputs[0], mx.inputs[2]); un(mx.outputs[0], sal.inputs[0]); nt.nodes.active = lm; return mat

def malla(nombre, fijos, uv, mat, lado, LW, LH):
    me = bpy.data.meshes.new(nombre); P = np.stack([q[:, :3] for q in fijos]).reshape(-1, 3); NO = np.stack([q[:, 5:8] for q in fijos]).reshape(-1, 3); W = P[:, [0, 2, 1]] * (1, 1, -1); gn = np.cross(W[1::3] - W[::3], W[2::3] - W[::3]); al = (gn * (NO[::3][:, [0, 2, 1]] * (1, 1, -1))).sum(1) >= 0
    me.from_pydata([B(*p) for p in P.tolist()], [], [(i, i + 1, i + 2) if al[i // 3] else (i, i + 2, i + 1) for i in range(0, len(P), 3)])
    orden = [l.vertex_index for l in me.loops]
    for nom, dat in (('atlas', np.stack([q[:, 3:5] for q in fijos]).reshape(-1, 2) / lado), ('luz', uv.reshape(-1, 2) / (LW, LH))): l = me.uv_layers.new(name=nom); l.data.foreach_set('uv', np.stack([dat[:, 0], 1 - dat[:, 1]], 1)[orden].astype('f').ravel())
    me.uv_layers['luz'].active = True; me.uv_layers['luz'].active_render = True; o = bpy.data.objects.new(nombre, me); E.collection.objects.link(o); me.materials.append(mat); return o

def foco(p, e, r=2.2):
    l = bpy.data.lights.new('foco', 'POINT'); l.energy = e; l.shadow_soft_size = r; o = bpy.data.objects.new('foco', l); o.location = p; E.collection.objects.link(o); return o

def hornea(objetos, mapa, LW, LH, muestras, rebotes=3):
    """objetos: [(objeto, hacia dónde va la luna en medidas del juego, focos)]. Cada uno se hornea solo, como si los otros no estuvieran."""
    E.render.engine = 'CYCLES'; cy = E.cycles; cy.device = 'CPU'; cy.max_bounces = rebotes; cy.use_denoising = False; cy.transparent_max_bounces = 16; cy.sample_clamp_indirect = 4; w = bpy.data.worlds.new('w'); E.world = w; w.light_settings.distance = 40; b = E.render.bake; b.margin = 2; b.use_clear = True; b.target = 'IMAGE_TEXTURES'
    sol = bpy.data.lights.new('luna', 'SUN'); sol.energy = math.pi; sol.angle = float(os.environ.get('SOL', .02)); so = bpy.data.objects.new('luna', sol); so.rotation_mode = 'QUATERNION'; E.collection.objects.link(so); sale = np.zeros((4, LH, LW), 'f')
    for ob, luna, focos in objetos:
        for o, _, fs in objetos: o.hide_render = o is not ob; [setattr(f, 'hide_render', True) for f in fs]
        so.rotation_quaternion = Vector((luna[0], luna[2], -luna[1])).to_track_quat('-Z', 'Y'); bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active = ob
        for i, (tipo, n, si, k) in enumerate((('DIFFUSE', max(4, muestras // 2) * (4 if SUAVE else 1), 'luna', {'pass_filter': {'DIRECT'}}), ('DIFFUSE', muestras, 'focos', {'pass_filter': {'DIRECT', 'INDIRECT'}}), ('DIFFUSE', muestras, 'luna', {'pass_filter': {'INDIRECT'}}), ('AO', muestras, '', {}))):
            if SUAVE and i: break
            so.hide_render = si != 'luna'; [setattr(f, 'hide_render', si != 'focos') for f in focos]; cy.samples = n; bpy.ops.object.bake(type=tipo, **k); a = np.empty(LW * LH * 4, 'f'); mapa.pixels.foreach_get(a); sale[i] += a.reshape(LH, LW, 4)[::-1, :, 0]; print(ob.name, tipo, si, flush=True)
    return sale

def alisa(a): n = np.pad(a, 1, 'edge'); return np.median(np.stack([n[1 + i:n.shape[0] - 1 + i, 1 + j:n.shape[1] - 1 + j] for i in (-1, 0, 1) for j in (-1, 0, 1)]), 0)
def guarda(ruta, luna, focos, rebote, rincon):
    cod = lambda c, k=1.: np.sqrt(np.clip(alisa(c) * k, 0, 1)); a = np.stack([cod(luna), cod(focos, .25), cod(rebote, 3), np.clip(alisa(rincon), 0, 1)], -1); Image.fromarray((a * 255 + .5).astype(np.uint8), 'RGBA').save(ruta)
