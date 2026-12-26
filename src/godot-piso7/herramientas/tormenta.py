"""El cielo de la invasión: el cumulonimbus del portal, las nubes sueltas de todo el juego y la nave nodriza que sale de la tormenta.
   python herramientas/tormenta.py [nubes] [tormenta] [nave] [lejos]     (bpy, numpy, Pillow; MUESTRAS=16 para probar rápido)
Las nubes son volúmenes de verdad (Cycles) y cada luz se calcula aparte, así el juego las prende y apaga por separado. Se guarda en gris:
  arte/tormenta-a.png  rojo: la luna · verde: el cielo · azul: el portal · alfa: cuánto tapa
  arte/tormenta-b.png  rojo, verde y azul: tres relámpagos adentro de la nube · alfa: igual
Filas: la tormenta de atrás (0), la de adelante (136), la nave (272).
De la nave (herramientas/invasores.py), en -b el verde son sus luces y el azul, el óxido.
  arte/nave-a.png y -b.png  la misma nave más chica, como se la ve desde la ciudad (Cap. 7), sobre la cordillera: solo con «lejos»
  arte/nubes.png       rojo: la luz de arriba · verde: el cielo · azul: la luz de atrás · alfa. Ocho nubes de 200 x 64, en dos columnas."""
import bpy, os, sys, math, random
import numpy as np
from PIL import Image, ImageFilter
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'); N = int(os.environ.get('MUESTRAS', 96)); TMP = '/tmp/tormenta'; os.makedirs(TMP, exist_ok=True)
QUE = sys.argv[1:] or ['nubes', 'tormenta', 'nave']
E = .1 # un píxel del juego

def limpio():
    bpy.ops.wm.read_factory_settings(use_empty=True); s = bpy.context.scene; s.render.engine = 'CYCLES'; c = s.cycles; c.samples = N; c.use_denoising = True; c.volume_bounces = 12; c.max_bounces = 16; c.transparent_max_bounces = 16
    c.volume_step_rate = 1; s.render.film_transparent = True; s.view_settings.view_transform = 'Raw'; s.render.image_settings.file_format = 'OPEN_EXR'; s.render.image_settings.color_depth = '16'; c.pixel_filter_type = 'BOX'; c.filter_width = 1
    w = bpy.data.worlds.new('w'); s.world = w; w.use_nodes = True; return s

def camara(s, ancho, alto, cx, cy):
    c = bpy.data.cameras.new('c'); c.type = 'ORTHO'; c.ortho_scale = max(ancho, alto) * E; c.clip_end = 1000; o = bpy.data.objects.new('c', c); s.collection.objects.link(o); o.location = (cx * E, -100, cy * E); o.rotation_euler = (math.pi / 2, 0, 0); s.camera = o; s.render.resolution_x = ancho; s.render.resolution_y = alto

def cielo(s, v): b = s.world.node_tree.nodes.get('Background'); b.inputs[0].default_value = (1, 1, 1, 1); b.inputs[1].default_value = v

def sol(s, de, fuerza, ancho=.15):
    l = bpy.data.lights.new('sol', 'SUN'); l.energy = fuerza; l.angle = ancho; o = bpy.data.objects.new('sol', l); s.collection.objects.link(o)
    from mathutils import Vector
    o.rotation_euler = Vector(de).to_track_quat('Z', 'Y').to_euler(); return o

def foco(s, p, fuerza, r=6):
    l = bpy.data.lights.new('foco', 'POINT'); l.energy = fuerza; l.shadow_soft_size = r * E; o = bpy.data.objects.new('foco', l); s.collection.objects.link(o); o.location = [q * E for q in p]; return o

def nube(s, bolas, densidad=2.2, detalle=1.0, sem=1):
    """Junta las bolas (x, z, profundidad, radio, achatada) en una sola nube y la llena de humo."""
    import bmesh
    bm = bmesh.new()
    from mathutils import Matrix
    for x, y, z, r, k in bolas:
        bmesh.ops.create_icosphere(bm, subdivisions=3, radius=1, matrix=Matrix.Translation((x * E, z * E, y * E)) @ Matrix.Diagonal((r * E, r * E, r * E * k, 1)))
    me = bpy.data.meshes.new('n'); bm.to_mesh(me); bm.free(); o = bpy.data.objects.new('n', me); s.collection.objects.link(o)
    m = o.modifiers.new('r', 'REMESH'); m.mode = 'VOXEL'; m.voxel_size = .13
    for esc, fu in ((1.9, .9), (.85, .55), (.4, .3)):
        t = bpy.data.textures.new(f't{esc}', 'VORONOI'); t.noise_scale = esc; t.distance_metric = 'DISTANCE_SQUARED'; t.noise_intensity = 1.2
        d = o.modifiers.new('d', 'DISPLACE'); d.texture = t; d.texture_coords = 'GLOBAL'; d.strength = -fu * detalle; d.mid_level = .35
    mt = bpy.data.materials.new('h'); mt.use_nodes = True; nt = mt.node_tree; nt.nodes.clear(); out = nt.nodes.new('ShaderNodeOutputMaterial'); v = nt.nodes.new('ShaderNodeVolumeScatter'); v.inputs['Color'].default_value = (.995, .995, .995, 1); v.inputs['Density'].default_value = densidad; v.inputs['Anisotropy'].default_value = .35
    nt.links.new(v.outputs[0], out.inputs['Volume']); me.materials.append(mt); return o

def saca(s, luces, pone):
    """Una foto con cada luz sola. pone: lo que hay que prender (función) o una lista de luces."""
    sale = []
    for i, q in enumerate(luces):
        for l in pone: l.hide_render = l not in (q if isinstance(q, list) else [])
        cielo(s, 1.0 if q == 'cielo' else 0.0); f = f'{TMP}/{os.getpid()}-{i}.exr'; s.render.filepath = f; bpy.ops.render.render(write_still=True)
        im = bpy.data.images.load(f); im.colorspace_settings.name = 'Non-Color'; a = np.array(im.pixels[:], np.float32).reshape(im.size[1], im.size[0], 4)[::-1]; bpy.data.images.remove(im); sale.append(a)
    return sale

def junta(fotos, topes): # lo premultiplicado se deshace y cada canal se estira hasta su tope
    al = np.asarray(Image.fromarray((fotos[0][..., 3] * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.MinFilter(3)), np.float32) / 255; c = [np.clip(f[..., 0] / np.maximum(al, .05) / t, 0, 1) ** .5 for f, t in zip(fotos, topes)]
    return [Image.fromarray((np.clip(np.stack([*c[i:i + 3], al], -1), 0, 1) * 255 + .5).astype(np.uint8)) for i in range(0, len(c), 3)]

def tope(f): a = f[..., 0][f[..., 3] > .5] / f[..., 3][f[..., 3] > .5]; return max(1e-4, float(np.percentile(a, 99)))

def suelta(sem, ancho, alto):
    """Un cúmulo suelto: panza chata y lomo de coliflor."""
    r = random.Random(sem); l = []; n = 10 + ancho // 9
    for i in range(n):
        x = (r.random() ** .9) * r.choice((-1, 1)) * ancho * .42; cerca = 1 - abs(x) / (ancho * .5); a = max(4.5, alto * .3 * (.45 + cerca)); l.append((x, 6 + r.random() * max(0, alto * .62 * cerca ** 1.2), r.uniform(-14, 14), a * r.uniform(.7, 1.1), .85))
    for i in range(ancho // 12): l.append(((i / (ancho // 12 - 1) - .5) * ancho * .92, 5, r.uniform(-8, 8), r.uniform(4, 7), .6))
    return l

if 'nubes' in QUE:
    hoja = Image.new('RGBA', (400, 256))
    for i, (an, al) in enumerate(((180, 40), (120, 34), (190, 26), (80, 24), (150, 48), (100, 18), (186, 34), (60, 16))):
        s = limpio(); camara(s, 200, 64, 0, 27); nube(s, suelta(i * 7 + 3, an, al), 2.6, .8); a, b = sol(s, (-.35, -.35, 1), 4), sol(s, (.1, 1, .35), 6, .3)
        f = saca(s, [[a], 'cielo', [b]], [a, b]); hoja.paste(junta(f, [tope(q) for q in f])[0], (200 * (i % 2), 64 * (i // 2)))
    hoja.save(f'{D}/arte/nubes.png')

def hojas():
    r = []
    for q in 'ab':
        f = f'{D}/arte/tormenta-{q}.png'; r.append(Image.open(f).convert('RGBA') if os.path.exists(f) else Image.new('RGBA', (400, 376)))
    return r

if 'tormenta' in QUE:
    r = random.Random(11); atras = []; adelante = []
    B = lambda l, n, x, y, rr, z=(-30, 30), k=1: [l.append((r.uniform(*x), r.uniform(*y), r.uniform(*z), r.uniform(*rr), k)) for _ in range(n)]
    B(atras, 34, (-180, 180), (4, 14), (8, 15), k=.8); B(atras, 26, (-130, 140), (12, 30), (12, 20)) # la falda
    B(atras, 34, (-60, 66), (28, 90), (17, 27)); B(atras, 9, (-98, -62), (22, 58), (11, 18)); B(atras, 9, (66, 104), (22, 66), (12, 19)) # la torre y los dos torreones
    B(atras, 40, (-150, 136), (100, 110), (13, 19), k=.6); B(atras, 18, (-84, 78), (92, 112), (16, 23), k=.8); B(atras, 16, (-188, -120), (103, 108), (8, 12), k=.5); B(atras, 8, (120, 172), (104, 108), (6, 10), k=.5) # el yunque
    B(adelante, 26, (-70, 150), (6, 24), (9, 16), (-70, -50)); B(adelante, 24, (-26, 92), (20, 52), (10, 18), (-70, -50)); B(adelante, 8, (30, 84), (48, 70), (8, 13), (-70, -50)) # lo que tapa la cola de la nave
    h = hojas()
    for fila, bolas in ((0, atras), (136, adelante)):
        s = limpio(); camara(s, 400, 136, 0, 62); nube(s, bolas, 1.5, 1.0)
        z = -50 if fila else 0
        luna = sol(s, (-.8, -.55, .62), 4); portal = foco(s, (20, z - 45, 84), 900, 10); b1, b2, b3 = [foco(s, p, 800, 14) for p in (((-30, -54, 14), (16, -54, 34), (62, -54, 38)) if fila else ((-78, 0, 48), (6, 0, 78), (84, 0, 42)))]
        f = saca(s, [[luna], 'cielo', [portal], [b1], [b2], [b3]], [luna, portal, b1, b2, b3])
        T = [tope(q) for q in f] if not fila else T[:3] + [tope(q) * 1.15 for q in f[3:]]
        for a, b in zip(h, junta(f, T)): a.paste(b, (0, fila))
    for q, a in zip('ab', h): a.save(f'{D}/arte/tormenta-{q}.png')

for LEJOS in [q == 'lejos' for q in ('nave', 'lejos') if q in QUE]:
    # La de los diseños de Cris (herramientas/invasores.py), chica porque está allá, en la montaña. Se la mira un poco de abajo y con la proa a la izquierda.
    from mathutils import Matrix
    import invasores
    ancho = 74 if LEJOS else 104; s = limpio(); camara(s, *((90, 44) if LEJOS else (400, 104)), 0, 0); r_ = math.radians
    def material(n, claro, oscuro, oxido): # oxido: cuánto. Sirve para la luz (gris) y, con «modo» en 1, para ver solo dónde hay óxido
        m = bpy.data.materials.new(n); m.use_nodes = True; nt = m.node_tree; p = nt.nodes['Principled BSDF']; p.inputs['Roughness'].default_value = .5; p.inputs['Metallic'].default_value = .2; L = nt.links.new
        t = nt.nodes.new('ShaderNodeTexNoise'); t.inputs['Scale'].default_value = .09; t.inputs['Detail'].default_value = 5; c = nt.nodes.new('ShaderNodeTexCoord'); L(c.outputs['Object'], t.inputs['Vector']); k = nt.nodes.new('ShaderNodeMapRange'); k.inputs[1].default_value = .55; k.inputs[2].default_value = .7; k.inputs[4].default_value = oxido; L(t.outputs[0], k.inputs[0])
        x = nt.nodes.new('ShaderNodeMapRange'); x.inputs[3].default_value = claro; x.inputs[4].default_value = oscuro; L(k.outputs[0], x.inputs[0]); L(x.outputs[0], p.inputs['Base Color'])
        e = nt.nodes.new('ShaderNodeEmission'); L(k.outputs[0], e.inputs[0]); q = nt.nodes.new('ShaderNodeMixShader'); q.name = 'modo'; q.inputs[0].default_value = 0; L(p.outputs[0], q.inputs[1]); L(e.outputs[0], q.inputs[2]); L(q.outputs[0], nt.nodes['Material Output'].inputs[0]); return m
    chapas, fierro = material('chapas', .62, .3, 1.), material('fierro', .07, .05, .25)
    luz = bpy.data.materials.new('l'); luz.use_nodes = True; nt = luz.node_tree; nt.nodes.clear(); em = nt.nodes.new('ShaderNodeEmission'); em.inputs[1].default_value = 6; o = nt.nodes.new('ShaderNodeOutputMaterial'); nt.links.new(em.outputs[0], o.inputs[0])
    luces = invasores.nave(chapas, fierro, luz); G = Matrix.Scale(ancho / 220 * E, 4) @ Matrix.Rotation(r_(5), 4, 'Y') @ Matrix.Rotation(r_(-14), 4, 'X') @ Matrix.Rotation(r_(24), 4, 'Z')
    for o in s.objects:
        if o.type == 'MESH': o.matrix_world = G @ o.matrix_world
    sols = [sol(s, (-.7, -.45, .7), 3), sol(s, (.8, .45, .15), 4, .3), sol(s, (.1, -.6, .9), 3, .4)]; f = []
    for q in ([sols[0]], 'cielo', [sols[1]], [sols[2]], 'luces'):
        for l in luces: l.hide_render = q != 'luces'
        f += saca(s, [q if q != 'luces' else []], sols)
    for m in (chapas, fierro): m.node_tree.nodes['modo'].inputs[0].default_value = 1
    for l in luces: l.hide_render = True
    f += saca(s, [[]], sols); f[4][..., 3] = f[0][..., 3]
    dos = junta(f, [tope(q) for q in f[:4]] + [3, 1])
    if LEJOS: c = dos[0].getbbox(); dos[0].crop(c).save(f'{D}/arte/nave-a.png'); dos[1].crop(c).save(f'{D}/arte/nave-b.png'); continue
    h = hojas()
    for a, b in zip(h, dos): a.paste(b, (0, 272))
    for q, a in zip('ab', h): a.save(f'{D}/arte/tormenta-{q}.png')
