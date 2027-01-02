"""Los árboles vistos desde el avión (arte/vuelo-arboles.png: r y g son para dónde mira cada hoja, b el tono) y el estadio con el campamento del Cap. 5 (antes iba sin él), que ya existe (modelos/estadio.glb).
   python3 herramientas/vuelo_arte.py [gambarte.glb]     gambarte.glb es el de la muestra del Cap. 5 (herramientas/gambarte.py de esa rama)"""
import math, os, sys
import numpy as np
from PIL import Image
RAIZ = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'); PPM = 6.; AN, AL = 64, 80; A = math.radians(12); S, C = math.sin(A), math.cos(A)
# cada árbol, en metros: bolas de hojas (x, y, z hacia la cámara, radio)
def morera(r): return [(math.cos(a) * d * 2.5, 4.1 + y * 1.7, math.sin(a) * d * 2.5, r.uniform(.7, 1.15)) for a, d, y in ((r.uniform(0, math.tau), math.sqrt(r.uniform(0, 1)), r.uniform(-.6, 1)) for _ in range(46))], 3.6
def alamo(r): return [(math.cos(a) * w * .75, 1.4 + k * 12.6, math.sin(a) * w * .75, .28 + w * .5) for a, k, w in ((r.uniform(0, math.tau), k, math.sin(math.pi * k ** .55) * .9 + .1) for k in r.uniform(0, 1, 70))], 1.5
def frutal(r): return [(math.cos(a) * d * 1.2, 1.7 + y * .8, math.sin(a) * d * 1.2, r.uniform(.4, .7)) for a, d, y in ((r.uniform(0, math.tau), math.sqrt(r.uniform(0, 1)), r.uniform(-.6, 1)) for _ in range(22))], 1.2
def jarilla(r): return [(math.cos(a) * d * .7, .45 + y * .35, math.sin(a) * d * .7, r.uniform(.2, .38)) for a, d, y in ((r.uniform(0, math.tau), math.sqrt(r.uniform(0, 1)), r.uniform(-.6, 1)) for _ in range(13))], 0.
im = np.zeros((AL * 4, AN * 4, 4), 'u1')
for j, f in enumerate((morera, alamo, frutal, jarilla)):
    for i in range(4):
        r = np.random.default_rng(j * 9 + i); P, tronco = f(r); z = np.full((AL, AN), -99.); o = np.zeros((AL, AN, 4)); Y, X = np.mgrid[0:AL, 0:AN]; cx = np.mean([p[0] for p in P]); cy = np.mean([p[1] for p in P])
        def bola(x, y, d, ra, t, n0=None): # en la pantalla: derecha, arriba, hacia la cámara
            q = (X - AN / 2 + .5) / PPM - x; w = (AL - 8 - Y - .5) / PPM - (y * C - d * S); h = ra * ra - q * q - w * w * 1.; ok = h > 0; p = y * S + d * C + np.sqrt(np.maximum(h, 0)); ok &= p > z; z[ok] = p[ok]
            nx, ny, nz = q / ra, w / ra, np.sqrt(np.maximum(h, 0)) / ra
            if n0 is not None: nx, ny, nz = nx * .45 + n0[0], ny * .45 + n0[1], nz * .45 + n0[2]
            l = np.sqrt(nx ** 2 + ny ** 2 + nz ** 2) + 1e-6; o[ok] = np.stack([nx / l * .5 + .5, ny / l * .5 + .5, np.full_like(nx, t) + r.uniform(-.12, .12, nx.shape), np.ones_like(nx)], -1)[ok]
        for k in np.arange(0, tronco, .12): bola(0, k, 0, .17, .02)
        for x, y, d, ra in P:
            n = np.array([x - cx, .3 if f is alamo else y - cy, d]); n = n / (np.linalg.norm(n) + 1e-6); bola(x, y, d, ra, .35 + .45 * r.random() * (.6 + .4 * n[1]), (n[0], n[1] * C - n[2] * S, max(.05, n[1] * S + n[2] * C)))
        im[j * AL:(j + 1) * AL, i * AN:(i + 1) * AN] = np.clip(o * 255, 0, 255)
Image.fromarray(im, 'RGBA').save(f'{RAIZ}/arte/vuelo-arboles.png', optimize=True)
# el piso del galpón: cemento gastado, con juntas, rajaduras y aceite
r = np.random.default_rng(3); n = 364; y, x = np.mgrid[0:n, 0:n]; f = np.zeros((n, n))
for k, w in ((60, .5), (22, .3), (7, .2)): g = r.random((n // k + 2, n // k + 2)); a, b = y / k, x / k; i, j = a.astype(int), b.astype(int); a, b = a - i, b - j; f += w * (g[i, j] * (1 - a) * (1 - b) + g[i + 1, j] * a * (1 - b) + g[i, j + 1] * (1 - a) * b + g[i + 1, j + 1] * a * b)
f += r.uniform(-.09, .09, f.shape); f[(x % 91 < 1) | (y % 91 < 1)] -= .3
for _ in range(9):
    p, q, a = r.uniform(0, n), r.uniform(0, n), r.uniform(0, 6.3)
    for _ in range(90): f[int(p) % n, int(q) % n] -= .28; a += r.uniform(-.5, .5); p += math.sin(a); q += math.cos(a)
for cx, cy, w in ((250, 150, 26), (268, 190, 15), (120, 250, 18), (90, 90, 12), (200, 300, 20)): d = np.hypot(x - cx, (y - cy) * 1.2) / w + r.uniform(-.12, .12, f.shape); f[d < 1] -= .2; f[d < .6] -= .12
t = np.clip(np.floor(f * 7) / 6, 0, 1)[..., None]; Image.fromarray((np.array([52, 47, 44]) * (1 - t) + np.array([122, 114, 104]) * t).astype('u1'), 'RGB').save(f'{RAIZ}/arte/galpon.png', optimize=True)
if len(sys.argv) > 1:
    import bpy
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=sys.argv[1])
    for o in list(bpy.data.objects):
        n = o.name; si = n in ('platea', 'codo', 'este', 'carpa', 'carpa_techo', 'armazon') or n.startswith(('sur_', 'suelo_', 'fijo_', 'frente_', 'techos_')) # la lona de la que falta armar la pone Tomero en el Cap. 5
        if si and n.startswith('suelo_'): # del suelo, solo las rayas de cal
            m = o.data; k = [i for i, s in enumerate(m.materials) if s.name.startswith('lisos')]; mal = [p.index for p in m.polygons if p.material_index not in k]
            import bmesh
            b = bmesh.new(); b.from_mesh(m); b.faces.ensure_lookup_table(); bmesh.ops.delete(b, geom=[b.faces[i] for i in mal], context='FACES'); si = len(b.faces) > 0; b.to_mesh(m); b.free()
        if si and n.startswith('fijo_'): # los arcos y los conos del Cap. 5 no van: por ahí se baja (en Blender, y es el norte)
            import bmesh
            m = o.data; b = bmesh.new(); b.from_mesh(m); C = [(f, o.matrix_world @ f.calc_center_median()) for f in b.faces]
            bmesh.ops.delete(b, geom=[f for f, c in C if 51 < abs(c.x) < 55.5 and abs(c.y) < 4.2 or -41 < c.x < -30 and -7 < c.y < -3], context='FACES'); si = len(b.faces) > 0; b.to_mesh(m); b.free()
        if not si: bpy.data.objects.remove(o)
    l = [o for o in bpy.data.objects if o.type == 'MESH']; [o.select_set(True) for o in l]; bpy.context.view_layer.objects.active = l[0]; bpy.ops.object.join(); l = bpy.context.view_layer.objects.active; l.name = 'estadio'; print(len(l.data.polygons), [m.name for m in l.data.materials])
    bpy.ops.export_scene.gltf(filepath=f'{RAIZ}/modelos/estadio.glb', export_format='GLB', use_selection=True, export_image_format='NONE', export_materials='EXPORT')
