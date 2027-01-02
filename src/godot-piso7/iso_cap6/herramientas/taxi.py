"""El taxi de Mendoza, negro y amarillo, como los de las fotos de España: es el auto-corola de la calle, repintado y con el cartel en el techo. Sin número ni empresa.
    python herramientas/taxi.py      (desde iso_cap6; deja modelos/auto-taxi.glb)"""
import os
import bpy, bmesh
import numpy as np
AQUI = os.path.dirname(os.path.abspath(__file__)); M = os.path.join(AQUI, '..', 'modelos'); lin = lambda h: [((v / 255 + .055) / 1.055) ** 2.4 for v in bytes.fromhex(h)]
AMARILLO, NEGRO = lin('fcd834'), lin('1e1e24')
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=f'{M}/auto-corola.glb'); o = next(o for o in bpy.data.objects if o.type == 'MESH'); me = o.data; me.transform(o.matrix_world); o.matrix_world.identity(); o.parent = None
V = np.array([v.co for v in me.vertices]); a, b = V.min(0), V.max(0); L = b[0] - a[0]; print('mide', b - a)
CINT, P0, P1 = a[2] + .93, a[0] + L * .27, a[0] + L * .665 # la cintura, y dónde empiezan y terminan las puertas
bm = bmesh.new(); bm.from_mesh(me)
for p, n in (((0, 0, CINT), (0, 0, 1)), ((P0, 0, 0), (1, 0, 0)), ((P1, 0, 0), (1, 0, 0))): bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=p, plane_no=n)
bm.to_mesh(me); bm.free(); col = me.color_attributes[0]; n = len(col.data); print(col.name, col.domain, col.data_type); C = np.empty(n * 4, 'f4'); col.data.foreach_get('color', C); C = C.reshape(-1, 4)
cada = [tuple(np.round(C[p.loop_indices[0] if col.domain == 'CORNER' else p.vertices[0], :3], 2)) for p in me.polygons]; area = {}
for p, k in zip(me.polygons, cada): area[k] = area.get(k, 0) + p.area
top = sorted(area, key=area.get)[::-1]; print([(k, round(area[k], 2)) for k in top[:6]]); chapa = next(k for k in top if max(k) > .15)
N = np.ones((len(me.loops), 4), 'f4')
for p, k in zip(me.polygons, cada):
    c = p.center; q = C[p.loop_indices[0] if col.domain == 'CORNER' else p.vertices[0], :3]
    if max(abs(np.subtract(k, chapa))) < .06: q = AMARILLO if c[2] > CINT + .12 or P0 < c[0] < P1 and c[2] > a[2] + .3 else NEGRO
    N[list(p.loop_indices), :3] = q
[me.color_attributes.remove(x) for x in list(me.color_attributes)]; x = me.color_attributes.new('Color', 'FLOAT_COLOR', 'CORNER'); x.data.foreach_set('color', N.ravel()); me.materials.clear(); me.materials.append(bpy.data.materials.new('auto'))
m = bpy.data.meshes.new('cartel'); xc, y0, h = a[0] + L * .47, .30, b[2]; bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1); [setattr(v, 'co', (xc + v.co.x * .2, v.co.y * y0 * 2, h + .06 + v.co.z * .17)) for v in bm.verts]; bm.to_mesh(m); bm.free(); k = m.color_attributes.new('Color', 'FLOAT_COLOR', 'CORNER'); k.data.foreach_set('color', (lin('f6d060') + [1.]) * len(m.loops)); m.materials.append(me.materials[0]); q = bpy.data.objects.new('cartel', m); bpy.context.scene.collection.objects.link(q)
bpy.ops.object.select_all(action='DESELECT'); q.select_set(True); o.select_set(True); bpy.context.view_layer.objects.active = o; bpy.ops.object.join(); ruta = f'{M}/auto-taxi.glb'
bpy.ops.export_scene.gltf(filepath=ruta, export_format='GLB', use_selection=True, export_yup=True, export_animations=False, export_vertex_color='ACTIVE', export_image_format='NONE'); print(ruta, os.path.getsize(ruta) // 1024, 'KB')
