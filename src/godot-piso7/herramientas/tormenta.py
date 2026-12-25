"""El cielo de la invasión: el cumulonimbus del portal, las nubes sueltas de todo el juego y la nave nodriza que sale de la tormenta.
   python herramientas/tormenta.py [nubes] [tormenta] [nave] [cerca]     (bpy, numpy, Pillow; MUESTRAS=16 para probar rápido)
Las nubes son volúmenes de verdad (Cycles) y cada luz se calcula aparte, así el juego las prende y apaga por separado. Se guarda en gris:
  arte/tormenta-a.png  rojo: la luna · verde: el cielo · azul: el portal · alfa: cuánto tapa
  arte/tormenta-b.png  rojo, verde y azul: tres relámpagos adentro de la nube · alfa: igual
Filas: la tormenta de atrás (0), la de adelante (136), la nave (272).
  arte/nave-a.png y -b.png  la misma nave ya encima de la ciudad (Cap. 7), vista de abajo: solo con «cerca»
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

def rejas(q): # las bocas de la panza son planas: una reja y los bordes gastados, para que no parezcan carteles
    a = np.array(q); g = a[..., 1].astype(float); y = np.arange(g.shape[0])[:, None]
    boca = np.array(Image.fromarray(((g > 235) * 255).astype('u1')).filter(ImageFilter.MinFilter(5)).filter(ImageFilter.MaxFilter(7))) > 0
    g = np.where(boca, g * np.where(y % 4 < 2, .26, .72), g); a[..., 1] = np.where(boca, np.array(Image.fromarray(g.astype('u1')).filter(ImageFilter.GaussianBlur(.6))), g)
    return Image.fromarray(a)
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

for ENCIMA in [q == 'cerca' for q in ('nave', 'cerca') if q in QUE]:
    # Gigantesca, mitad hueso y mitad catedral: el lomo con vértebras, el cráneo largo adelante, tubos que lo recorren y, abajo, los órganos que cuelgan.
    from mathutils import Vector
    LEJOS = 1.6 # está del otro lado de la cordillera
    s = limpio(); camara(s, 400, 104, 0, 0); s.camera.data.ortho_scale *= LEJOS; r = random.Random(5)
    if ENCIMA: camara(s, 1040, 330, 0, 0); s.camera.data.ortho_scale = 352 * E; g_ = .6; s.camera.rotation_euler = (math.pi / 2 + g_, 0, 0); s.camera.location = (0, -100 * math.cos(g_), -100 * math.sin(g_))
    piel = bpy.data.materials.new('p'); piel.use_nodes = True; b = piel.node_tree.nodes['Principled BSDF']; b.inputs['Base Color'].default_value = (.5, .5, .5, 1); b.inputs['Roughness'].default_value = .42; b.inputs['Metallic'].default_value = .35
    luz = bpy.data.materials.new('l'); luz.use_nodes = True; nt = luz.node_tree; nt.nodes.clear(); em = nt.nodes.new('ShaderNodeEmission'); em.inputs[1].default_value = 6; o = nt.nodes.new('ShaderNodeOutputMaterial'); nt.links.new(em.outputs[0], o.inputs[0])
    def eje(u): return Vector((-168 + 336 * u, 0, 15 * math.sin(u * 2.9) - 11 + 22 * max(0, u - .55) ** 1.5)) # la proa, a la izquierda
    def grueso(u): # medio alto del casco en cada punto
        craneo = 19 * math.exp(-((u - .15) / .1) ** 2); cuerpo = 27 * math.exp(-((u - .52) / .2) ** 2); cola = 21 * math.exp(-((u - .88) / .15) ** 2)
        return max(1.2, (craneo ** 4 + (8.5 * min(1, u / .12)) ** 4 + cuerpo ** 4 + cola ** 4) ** .25 * min(1, (u + .004) / .06) ** .7)
    def malla(v, c, m, suave=True):
        me = bpy.data.meshes.new('m'); me.from_pydata(v, [], c); me.materials.append(m); o = bpy.data.objects.new('m', me); s.collection.objects.link(o)
        if suave: me.polygons.foreach_set('use_smooth', [True] * len(me.polygons))
        return o
    def tubo(ps, rs, m=piel, lados=10):
        v = []; c = []
        for i, p in enumerate(ps):
            t = (Vector(ps[min(i + 1, len(ps) - 1)]) - Vector(ps[max(i - 1, 0)])).normalized(); a = t.cross(Vector((0, 1, 0))).normalized(); q = t.cross(a)
            for k in range(lados): w = k / lados * 2 * math.pi; v.append((Vector(p) + (a * math.cos(w) + q * math.sin(w)) * rs[i]) * E)
        for i in range(len(ps) - 1):
            for k in range(lados): c.append((i * lados + k, i * lados + (k + 1) % lados, (i + 1) * lados + (k + 1) % lados, (i + 1) * lados + k))
        return malla(v, c, m)
    U = 460; L = 48; v = []; c = []
    for i in range(U): # el casco, con costillas
        u = i / (U - 1); p = eje(u); g = grueso(u); cos = .5 + .5 * math.cos(u * 336 / 7.5 * 2 * math.pi); hondo = .1 + .1 * math.exp(-((u - .34) / .06) ** 2) + .1 * math.exp(-((u - .7) / .06) ** 2)
        for k in range(L):
            w = k / L * 2 * math.pi; z = math.cos(w); y = math.sin(w); f = 1 - (hondo * cos ** 3 * (.4 + .6 * abs(y)) if u > .22 else .03 * cos)
            quilla = 1.12 if z > .93 else 1; panza = .72 if z < 0 else 1; v.append(((p.x) * E, y * g * 1.1 * f * E, (p.z + z * g * f * quilla * panza) * E))
    for i in range(U - 1):
        for k in range(L): c.append((i * L + k, i * L + (k + 1) % L, (i + 1) * L + (k + 1) % L, (i + 1) * L + k))
    malla(v, c, piel)
    for al, ade, gr in ((.55, .8, 1.7), (.2, 1.02, 1.3), (-.12, 1.08, 1.9), (-.4, .92, 1.2)): # tubos por el costado, de la nuca a la cola
        ps = [];
        for i in range(60): u = .17 + .8 * i / 59; g = grueso(u); p = eje(u); ps.append((p.x, -g * 1.1 * ade - .6, p.z + g * (al + .09 * math.sin(u * 23 + al * 9))))
        tubo(ps, [gr * (1 + .25 * (i % 4 == 0)) for i in range(60)])
    for i in range(26): # las espinas del lomo, echadas para atrás
        u = .24 + .7 * i / 25; g = grueso(u); p = eje(u); h = (5 + 9 * math.exp(-((u - .42) / .12) ** 2) + 7 * math.exp(-((u - .84) / .08) ** 2)) * r.uniform(.8, 1.15); y = r.uniform(-3, 3)
        tubo([(p.x + t * t * h * .9, y, p.z + g * .9 + t * h) for t in (0, .25, .5, .75, 1)], [1.7, 1.4, 1, .6, .15], lados=6)
    for i in range(3): # tres arcos, como arbotantes, del casco a la cola
        u0, u1 = .3 + .16 * i, .52 + .16 * i; a, b2 = eje(u0), eje(u1); h = 19 - 3 * i
        tubo([(a.x + (b2.x - a.x) * t, -5 + 5 * i, a.z + (b2.z - a.z) * t + grueso(u0 + (u1 - u0) * t) * .8 + h * math.sin(math.pi * t) ** .7) for t in [k / 16 for k in range(17)]], [1.5] * 17, lados=8)
    for i in range(34): # los órganos que cuelgan de la panza
        u = .27 + .62 * i / 33; g = grueso(u); p = eje(u); h = r.uniform(5, 13) + 15 * math.exp(-((u - .53) / .05) ** 2) + 9 * math.exp(-((u - .78) / .04) ** 2); y = r.uniform(-7, 4); w = r.uniform(.8, 1.7)
        tubo([(p.x + 2.5 * math.sin(t * 3 + i), y, p.z - g * .55 - t * h) for t in (0, .2, .4, .6, .8, 1)], [w, w * 1.25, w * .9, w * 1.1, w * .7, w * .15], lados=7)
    for k in range(5): # las mandíbulas del cráneo
        p = eje(.05); tubo([(p.x + 4 + 34 * t, -10 + 3 * k, p.z - 6 - 7 * math.sin(math.pi * t) - k * .5) for t in [q / 10 for q in range(11)]], [.3 + 1.1 * math.sin(math.pi * q / 10) for q in range(11)], lados=6)
    luces = []
    for i in range(70): # ventanitas: dan la escala
        u = r.uniform(.24, .95); g = grueso(u); p = eje(u); al = r.choice((.33, .02, -.27)) + r.uniform(-.03, .03); q = Vector((p.x, -g * 1.14 - 1.4, p.z + g * al)); luces.append(tubo([(q.x - .5, q.y, q.z), (q.x + .5, q.y, q.z)], [.5, .5], luz, 4))
    p = eje(.11); g = grueso(.11); luces.append(tubo([(p.x - 15 + 32 * t, -g * 1.14 * math.cos((t - .5) * 1.5), p.z + 1 + 3.5 * math.sin(math.pi * t)) for t in [q / 14 for q in range(15)]], [.2 + .9 * math.sin(math.pi * q / 14) for q in range(15)], luz, 6)) # la visera del cráneo
    for u in (.36, .53, .7): p = eje(u); luces.append(tubo([(p.x - 4, -4, p.z - grueso(u) * .74), (p.x + 4, -4, p.z - grueso(u) * .74)], [1.5, 1.5], luz, 8))
    sols = [sol(s, (-.7, -.45, .7), 3), sol(s, (.8, .45, .15), 4, .3), sol(s, (.1, -.6, .9), 3, .4)]; f = []
    for q in ([sols[0]], 'cielo', [sols[1]], [sols[2]], 'luces'):
        for l in luces: l.hide_render = q != 'luces'
        f += saca(s, [q if q != 'luces' else []], sols)
    f[4][..., 3] = f[0][..., 3]; f.append(f[0]) # la última no se usa
    dos = junta(f, [tope(q) for q in f[:4]] + [3, 1e9])
    if ENCIMA: c = dos[0].getbbox(); dos[0].crop(c).save(f'{D}/arte/nave-a.png'); rejas(dos[1].crop(c)).save(f'{D}/arte/nave-b.png'); continue
    h = hojas()
    for a, b in zip(h, dos): a.paste(b, (0, 272))
    for q, a in zip('ab', h): a.save(f'{D}/arte/tormenta-{q}.png')
