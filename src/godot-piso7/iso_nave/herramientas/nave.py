"""La nave nodriza y el dron, en 3D: los mismos modelos de herramientas/invasores.py (los diseños de Cris), con el color en los vértices.
Dejan modelos/nave.glb (220 de largo, la proa a -x; el juego la agranda) y modelos/dron.glb (la proa a +x, en metros). El alfa del color dice qué tiene luz propia (0.5).
    python herramientas/nave.py"""
import os, sys
AQUI = os.path.dirname(os.path.abspath(__file__)); RAIZ = os.path.join(AQUI, '..'); sys.path[:0] = [os.path.join(RAIZ, '../herramientas')]
import bpy, math
import numpy as np
import ente, invasores as inv

def exporta(nombre, caras, escala=1., gira=0., colores=None):
    """Junta todo lo que hay en la escena en una malla con color por material."""
    dg = bpy.context.evaluated_depsgraph_get(); V, F, C = [], [], []
    for o in list(bpy.data.objects):
        if o.type != 'MESH' or o.hide_render: continue
        me = o.evaluated_get(dg).to_mesh(); q = len(V); M = np.array(o.matrix_world); v = np.array([tuple(x.co) for x in me.vertices]).reshape(-1, 3); V.extend((v @ M[:3, :3].T + M[:3, 3]).tolist())
        for p in me.polygons: n = me.materials[p.material_index].name.split('.')[0] if me.materials else ''; F.append([q + i for i in p.vertices]); C.append(colores.get(n, (.2, .2, .2, 1)))
    V = np.array(V) * escala; c, s = math.cos(gira), math.sin(gira); V = V @ np.array([[c, s, 0], [-s, c, 0], [0, 0, 1]])
    bpy.ops.wm.read_factory_settings(use_empty=True); me = bpy.data.meshes.new(nombre); me.from_pydata(V.tolist(), [], F); me.update(); col = me.color_attributes.new('Color', 'FLOAT_COLOR', 'CORNER'); k = np.ones((len(me.loops), 4), 'f4')
    for p in me.polygons: k[p.loop_start:p.loop_start + p.loop_total] = C[p.index]
    col.data.foreach_set('color', k.ravel()); me.materials.append(bpy.data.materials.new('m')); o = bpy.data.objects.new(nombre, me); bpy.context.scene.collection.objects.link(o); bpy.context.view_layer.objects.active = o; o.select_set(True)
    d = o.modifiers.new('d', 'DECIMATE'); d.ratio = min(1, caras / max(1, sum(len(f) - 2 for f in F))); bpy.ops.object.modifier_apply(modifier='d'); bpy.ops.object.shade_smooth_by_angle(angle=math.radians(38))
    ruta = f'{RAIZ}/modelos/{nombre}.glb'; bpy.ops.export_scene.gltf(filepath=ruta, export_format='GLB', use_selection=True, export_yup=True, export_animations=False, export_vertex_color='ACTIVE', export_image_format='NONE'); print(nombre, 'mide', (V.max(0) - V.min(0)).round(2), 'desde', V.min(0).round(2), len(o.data.polygons), 'caras', os.path.getsize(ruta) // 1024, 'KB')

if __name__ == '__main__':
    ente.nueva(); m = lambda n: bpy.data.materials.new(n); inv.nave(m('chapas'), m('fierro'), m('luz')); exporta('nave', 42000, 1., 0., dict(chapas=(.30, .27, .24, 1), fierro=(.10, .095, .10, 1), luz=(1., .55, .18, .5)))
    ente.nueva(); inv.dron('cuelga', gira=0., mece=0.); print('materiales del dron:', sorted({x.name for x in bpy.data.materials})); exporta('dron', 9000, 1 / 26, math.pi if 0 else 0., DRON if 'DRON' in globals() else {})
