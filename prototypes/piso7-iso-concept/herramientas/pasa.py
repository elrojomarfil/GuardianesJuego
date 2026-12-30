# PROTOTYPE - NOT FOR PRODUCTION
"""Lo que comparten gente.py y caballo.py: pasar un cuerpo con huesos y sus animaciones de Blender a un .glb.
Las medidas de los cuerpos son las del juego (26 píxeles por metro, x para adelante, z para arriba); el .glb sale en metros."""
import math, os, sys
import bpy
import numpy as np
from mathutils import Matrix

AQUI = os.path.dirname(os.path.abspath(__file__)); RAIZ = os.path.join(AQUI, '..')
PX = 26. # píxeles por metro: los de los personajes del juego
FPS = 24

def limpia(): bpy.ops.wm.read_factory_settings(use_empty=True); bpy.context.scene.render.fps = FPS

def esqueleto(nombre, huesos):
    """Todos los huesos sueltos, parados en el origen: así cada matriz de la pose es la del hueso, sin cuentas."""
    ar = bpy.data.objects.new(nombre, bpy.data.armatures.new(nombre)); bpy.context.scene.collection.objects.link(ar); bpy.context.view_layer.objects.active = ar
    bpy.ops.object.mode_set(mode='EDIT')
    for n in huesos: b = ar.data.edit_bones.new(n); b.head = (0, 0, 0); b.tail = (0, .1, 0)
    bpy.ops.object.mode_set(mode='OBJECT')
    for b in ar.pose.bones: b.rotation_mode = 'QUATERNION'
    return ar

def cuerpo(nombre, ar, V, F, pesos, colores):
    """V en píxeles; pesos: por vértice, {hueso: cuánto}; colores: por cara (0 a 1, sRGB)."""
    me = bpy.data.meshes.new(nombre); me.from_pydata((np.asarray(V) / PX).tolist(), [], F); me.update()
    col = me.color_attributes.new('Color', 'BYTE_COLOR', 'CORNER'); c = np.ones((len(me.loops), 4), 'f4')
    for p in me.polygons: c[p.loop_start:p.loop_start + p.loop_total, :3] = colores[p.index]
    col.data.foreach_set('color_srgb', c.ravel()); me.polygons.foreach_set('use_smooth', [True] * len(me.polygons))
    m = bpy.data.materials.get('cuerpo') or bpy.data.materials.new('cuerpo'); m.use_nodes = True; n = m.node_tree
    if not any(q.type == 'VERTEX_COLOR' for q in n.nodes): a = n.nodes.new('ShaderNodeVertexColor'); a.layer_name = 'Color'; n.links.new(a.outputs[0], next(q for q in n.nodes if q.type == 'BSDF_PRINCIPLED').inputs['Base Color'])
    me.materials.append(m); ob = bpy.data.objects.new(nombre, me); bpy.context.scene.collection.objects.link(ob); ob.parent = ar
    g = {b.name: ob.vertex_groups.new(name=b.name) for b in ar.data.bones}
    for i, h in enumerate(pesos):
        for k, w in h.items(): g[k].add([i], w, 'REPLACE')
    ob.modifiers.new('huesos', 'ARMATURE').object = ar; return ob

def anima(ar, nombre, cuadros, fps):
    """cuadros: una lista de {hueso: matriz 4x4 en píxeles}. Deja una pista con ese nombre."""
    ar.animation_data_create(); ac = bpy.data.actions.new(nombre); ar.animation_data.action = ac; antes = {}
    for i, O in enumerate(cuadros):
        f = 1 + i * FPS / fps
        for n, T in O.items():
            M = Matrix(np.asarray(T, float).tolist()); M.translation /= PX; b = ar.pose.bones[n]; r = b.bone.matrix_local; b.matrix_basis = r.inverted() @ M @ r
            q = b.rotation_quaternion.copy()
            if n in antes and antes[n].dot(q) < 0: q.negate(); b.rotation_quaternion = q
            antes[n] = q; b.keyframe_insert('location', frame=f); b.keyframe_insert('rotation_quaternion', frame=f)
    ar.animation_data.action = None; t = ar.animation_data.nla_tracks.new(); t.name = nombre; t.strips.new(nombre, 1, ac); t.mute = False

def guarda(nombre):
    os.makedirs(f'{RAIZ}/modelos', exist_ok=True); ruta = f'{RAIZ}/modelos/{nombre}.glb'
    bpy.ops.export_scene.gltf(filepath=ruta, export_format='GLB', export_animation_mode='NLA_TRACKS', export_force_sampling=True, export_frame_step=1, export_vertex_color='ACTIVE', export_all_vertex_colors=False, export_yup=True, export_optimize_animation_size=True, export_skins=True, export_apply=False)
    print(nombre, os.path.getsize(ruta) // 1024, 'KB', sum(len(o.data.polygons) for o in bpy.data.objects if o.type == 'MESH'), 'caras')

def curva(claves, t):
    """La pose en el segundo t, con las medidas que haya (la primera clave las trae todas)."""
    from scipy.interpolate import PchipInterpolator
    p = {}
    for n in claves[0][1]:
        k = [(a, v[n]) for a, v in claves if n in v]; x, y = [q[0] for q in k], [q[1] for q in k]
        p[n] = y[0] if len(k) < 2 or t <= x[0] else y[-1] if t >= x[-1] else float(PchipInterpolator(x, y)(t))
    return p
