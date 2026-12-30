# PROTOTYPE - NOT FOR PRODUCTION
"""Los autos de la calle: los del juego (src/godot-piso7/herramientas/autos3d), con menos caras y el color en los vértices.   python herramientas/autos.py [cuál ...]"""
import os, sys
import bpy
import numpy as np
AQUI = os.path.dirname(os.path.abspath(__file__)); RAIZ = os.path.join(AQUI, '..'); sys.path[:0] = [os.path.join(RAIZ, '../../src/godot-piso7/herramientas/autos3d')]
import hace
def uno(nombre, caras=5000):
    hace.arma(nombre); bpy.context.view_layer.update(); V, F, C = [], [], []; dg = bpy.context.evaluated_depsgraph_get()
    for o in list(bpy.data.objects):
        if o.type not in ('MESH', 'CURVE') or o.hide_render: continue
        e = o.evaluated_get(dg); me = e.to_mesh(); q = len(V); M = np.array(o.matrix_world); v = np.array([tuple(x.co) for x in me.vertices]).reshape(-1, 3); V.extend((v @ M[:3, :3].T + M[:3, 3]).tolist())
        for p in me.polygons: m = me.materials[p.material_index] if len(me.materials) else None; F.append([q + i for i in p.vertices]); C.append(tuple(m.diffuse_color)[:3] if m else (.5, .5, .5))
    V = np.array(V); bpy.ops.wm.read_factory_settings(use_empty=True); V[:, :2] -= (V[:, :2].min(0) + V[:, :2].max(0)) / 2; V[:, 2] -= V[:, 2].min(); print(nombre, len(F), 'mide', V.max(0) - V.min(0)); me = bpy.data.meshes.new(nombre); me.from_pydata(V.tolist(), [], F); me.update(); col = me.color_attributes.new('Color', 'FLOAT_COLOR', 'CORNER'); c = np.ones((len(me.loops), 4), 'f4')
    for p in me.polygons: c[p.loop_start:p.loop_start + p.loop_total, :3] = C[p.index]
    col.data.foreach_set('color', c.ravel()); o = bpy.data.objects.new(nombre, me); bpy.context.scene.collection.objects.link(o); bpy.context.view_layer.objects.active = o; o.select_set(True); d = o.modifiers.new('d', 'DECIMATE'); d.ratio = min(1, caras / max(1, len(me.polygons) * 2)); bpy.ops.object.modifier_apply(modifier='d')
    o.data.materials.append(bpy.data.materials.new('auto')); ruta = f'{RAIZ}/modelos/auto-{nombre}.glb'; bpy.ops.export_scene.gltf(filepath=ruta, export_format='GLB', use_selection=True, export_yup=True, export_animations=False, export_vertex_color='ACTIVE', export_image_format='NONE'); print(ruta, os.path.getsize(ruta) // 1024, 'KB')
for q in sys.argv[1:] or ('corola', 'fitito', 'clasico', 'furgon', 'rojo', 'doce'): uno(q)
