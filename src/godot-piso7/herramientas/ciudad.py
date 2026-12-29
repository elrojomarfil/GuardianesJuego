"""La ciudad que se ve al norte (Caps. 5 y 6): la Mendoza real, levantada en Blender desde el mapa y mirada desde la calle Alem.
   python herramientas/ciudad.py [lejos] [cerca] [blend]     (bpy, numpy, Pillow; MUESTRAS=8 para probar rápido)
El mapa es modelos/ciudad/mendoza.json.gz (bajar_ciudad.py): © colaboradores de OpenStreetMap, con contornos de Microsoft y Google, licencia ODbL.
Es real dónde está cada edificio, su contorno, las calles y las plazas. La ALTURA solo está en unos 50: en los demás la inventa pisos(), según
cuánto ocupa y qué tan en el centro queda. También son inventados las ventanas, los tanques y cada árbol (en Mendoza las calles van arboladas).
Cycles calcula cada luz aparte y shaders/ciudad.gdshaderinc las prende según la hora, como con la cordillera (montanas.py):
  arte/ciudad-a.png  rojo: la luna · verde: el sol que nace, del este · azul: el cielo · alfa: dónde hay algo
  arte/ciudad-b.png  rojo: de qué es (PALETA del shader) · verde: qué tan lejos está · azul: ventana (0, no; más, con qué suerte se prende)
Filas: lo de lejos (0 a 103) y lo de cerca (104 a 207). El horizonte queda 4 píxeles antes de terminar cada una."""
import bpy, gzip, json, math, os, sys
import numpy as np
from PIL import Image
from mathutils import Vector
from mathutils.geometry import tessellate_polygon
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'); N = int(os.environ.get('MUESTRAS', 64)); TMP = '/tmp/ciudad'; os.makedirs(TMP, exist_ok=True)
QUE = sys.argv[1:] or ['lejos', 'cerca']
ANCHO, ALTO, HORIZONTE = 1280, 104, 100
OJO = (-40., -330.)  # desde dónde se mira, en metros desde Alem y San Juan
# De cada capa: desde y hasta qué distancia (m), a qué altura está el ojo, el foco (con 400, el de la
# cámara del juego, un edificio mide lo que mediría desde la calle; va más grande para que asome atrás de los de adelante) y cuánto se estira para arriba
CAPAS = {'lejos': dict(fila=0, de=640, a=3600, ojo=7., foco=560., estira=1.7), 'cerca': dict(fila=104, de=170, a=640, ojo=6., foco=540., estira=1.1)}
CENTRO = (-150., 420.)  # San Martín y Garibaldi, el microcentro
CLARO, CREMA, LADRILLO, GRIS, TECHO, HOJA, HOJA2, VIDRIO = range(8)  # PALETA en ciudad.gdshaderinc
MAPA = json.load(gzip.open(f'{D}/modelos/ciudad/mendoza.json.gz'))


def suerte(*k):
    """Un número de 0 a 1 que para el mismo lugar siempre da lo mismo."""
    v = math.sin(sum(a * b for a, b in zip(k, (12.9898, 78.233, 37.719)))) * 43758.5453; return v - math.floor(v)


def area(p): return abs(sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(p, p[1:] + p[:1]))) / 2


def pisos(p, cx, cy, s):
    """Los pisos de un edificio del que el mapa no los dice."""
    m = area(p); d = math.hypot(cx - CENTRO[0], cy - CENTRO[1]); r = suerte(cx, cy, 1); q = suerte(cx, cy, 2)
    if d < 900 and 170 < m < 1100 and r < .17 * (1 - d / 1500): return 6 + int(q * q * 9)  # los del centro
    if 200 < m < 900 and r < .012: return 4 + int(q * 6)
    return (2 if r > .45 else 1) + (1 if d < 700 and q > .5 else 0) + (1 if d < 450 and r > .75 else 0)


class Malla:
    def __init__(s): s.v, s.c, s.q = [], [], []
    def cara(s, pts, de, id_=0.):
        i = len(s.v); s.v += pts; s.c.append(list(range(i, i + len(pts)))); s.q.append((de, id_))
    def prisma(s, p, z0, z1, de, id_, techo=TECHO):
        n = len(p)
        for i in range(n): a, b = p[i], p[(i + 1) % n]; s.cara([(*a, z0), (*b, z0), (*b, z1), (*a, z1)], de, id_)
        if n <= 4: s.cara([(*a, z1) for a in p], techo); return
        for t in tessellate_polygon([[Vector((*a, 0)) for a in p]]): s.cara([(*p[k], z1) for k in t], techo)
    def caja(s, x, y, a, b, z0, z1, de): s.prisma([(x - a, y - b), (x + a, y - b), (x + a, y + b), (x - a, y + b)], z0, z1, de, 0.)
    def copa(s, x, y, z, r, k):
        de = HOJA if suerte(x, y, k) < .6 else HOJA2; an = [(r * (.85 + .3 * suerte(x, i, k)) * math.cos(i * math.pi / 3), r * (.85 + .3 * suerte(y, i, k)) * math.sin(i * math.pi / 3)) for i in range(6)]
        for (h0, k0), (h1, k1) in (((-.75, .45), (-.1, 1.)), ((-.1, 1.), (.55, .75)), ((.55, .75), (.95, .15))):
            for i in range(6): a, b = an[i], an[(i + 1) % 6]; s.cara([(x + a[0] * k0, y + a[1] * k0, z + h0 * r), (x + b[0] * k0, y + b[1] * k0, z + h0 * r), (x + b[0] * k1, y + b[1] * k1, z + h1 * r), (x + a[0] * k1, y + a[1] * k1, z + h1 * r)], de)
    def objeto(s, sc):
        me = bpy.data.meshes.new('ciudad'); me.from_pydata(s.v, [], s.c); a = me.attributes.new('de_que', 'FLOAT_COLOR', 'FACE')
        a.data.foreach_set('color', np.array([(d / 8, i, 0, 1) for d, i in s.q], np.float32).ravel()); o = bpy.data.objects.new('ciudad', me); sc.collection.objects.link(o); return me


def se_ve(x, y, c, m=0.):
    """Si cae adentro de lo que muestra esta capa."""
    x -= OJO[0]; y -= OJO[1]; return c['de'] < y < c['a'] and abs(x) < y * ANCHO / 2 / c['foco'] + 30 + m


def levanta(c):
    m = Malla(); cuantos = [0, 0]
    for pts, f, h, de, nombre in MAPA['edificios']:
        p = list(zip(pts[::2], pts[1::2])); cx, cy = sum(a[0] for a in p) / len(p), sum(a[1] for a in p) / len(p)
        if not se_ve(cx, cy, c) or 'Hospital Central' in nombre: continue  # el hospital está modelado aparte, de cerca
        if sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(p, p[1:] + p[:1])) < 0: p.reverse()
        cuantos[1] += 1; cuantos[0] += bool(f or h); n = f or (max(1, round(h / 3.1)) if h else pisos(p, cx, cy, de)); z = (h or n * 3.1 + 1) * c['estira']; r = suerte(cx, cy, 4); id_ = .05 + .9 * suerte(cx, cy, 5)
        mat = (CLARO, CREMA, GRIS, LADRILLO)[int(r * 3.4) if n < 6 else int(r * 3.99)]
        if n >= 13: mat = VIDRIO if r > .5 else CLARO
        m.prisma(p, 0, z, mat, id_)
        if n > 5:  # la sala del ascensor y el tanque de agua; en algunos, la antena
            t = 1.6 + min(2.5, math.sqrt(area(p)) / 12); m.caja(cx, cy, t, t * .8, z, z + 3.2 * c['estira'], mat); m.caja(cx + t * .4, cy, 1.3, 1.3, z + 3 * c['estira'], z + 5 * c['estira'], GRIS)
            if suerte(cx, cy, 6) < .3: w = .3 * (cy - OJO[1]) / c['foco']; m.caja(cx - t, cy, w, w, z, z + 11 * c['estira'], GRIS)
        elif suerte(cx, cy, 7) < .35: m.caja(cx, cy, .8, .8, z, z + 2.2 * c['estira'], CLARO)
    paso = 9 if c['de'] < 600 else 16
    for pts, clase in MAPA['calles']:  # los plátanos y las moreras de las dos veredas
        q = list(zip(pts[::2], pts[1::2]))
        for (x0, y0), (x1, y1) in zip(q, q[1:]):
            l = math.hypot(x1 - x0, y1 - y0)
            for i in range(int(l / paso)):
                t = (i + .5) * paso / l; x, y = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t
                if not se_ve(x, y, c): continue
                for lado in (-1, 1):
                    r = suerte(x, y, lado + 3)
                    if r < .2: continue
                    a, b = x - (y1 - y0) / l * lado * 7 + r, y + (x1 - x0) / l * lado * 7 + r; g = 2.6 + 2.2 * r; m.copa(a, b, (4 + 4.5 * r) * min(1.25, c['estira']), g, lado)
    for pts in MAPA['parques']:
        p = np.array(pts).reshape(-1, 2); (x0, y0), (x1, y1) = p.min(0), p.max(0)
        if (x1 - x0) * (y1 - y0) > 4e5: continue
        for i in range(int((x1 - x0) * (y1 - y0) / 130)):
            x, y = x0 + (x1 - x0) * suerte(i, x0, 8), y0 + (y1 - y0) * suerte(i, y0, 9); dentro = False
            for a, b in zip(p, np.roll(p, -1, 0)):
                if (a[1] > y) != (b[1] > y) and x < (b[0] - a[0]) * (y - a[1]) / (b[1] - a[1]) + a[0]: dentro = not dentro
            if dentro and se_ve(x, y, c): r = suerte(x, y, 3); m.copa(x, y, 5 + 5 * r, 3 + 2.5 * r, 1)
    m.cara([(-6000, -400, 0), (6000, -400, 0), (6000, 6000, 0), (-6000, 6000, 0)], TECHO)
    print(cuantos[1], 'edificios,', cuantos[0], 'con la altura del mapa;', len(m.c), 'caras'); return m


def escena():
    bpy.ops.wm.read_factory_settings(use_empty=True); s = bpy.context.scene; s.render.engine = 'CYCLES'; c = s.cycles; c.samples = N; c.use_denoising = False; c.max_bounces = 2
    s.render.film_transparent = True; s.view_settings.view_transform = 'Raw'; s.render.image_settings.file_format = 'OPEN_EXR'; s.render.image_settings.color_depth = '32'; c.pixel_filter_type = 'BOX'
    s.render.resolution_x = ANCHO; s.render.resolution_y = ALTO; s.world = bpy.data.worlds.new('w'); s.world.use_nodes = True; return s


def camara(s, c):
    k = bpy.data.cameras.new('c'); k.sensor_width = 36; k.lens = 36 * c['foco'] / ANCHO; k.clip_start = 1; k.clip_end = 9000; k.shift_y = (HORIZONTE - ALTO / 2) / ANCHO
    o = bpy.data.objects.new('c', k); s.collection.objects.link(o); o.location = (*OJO, c['ojo']); o.rotation_euler = (math.pi / 2, 0, 0); s.camera = o


def materiales(me):
    """El de la luz, gris; y tres que en vez de luz muestran un dato: de qué es, dónde está y para dónde mira."""
    r = {}
    for n in ('luz', 'de', 'pos', 'nor'):
        m = bpy.data.materials.new(n); m.use_nodes = True; t = m.node_tree; t.nodes.clear(); sal = t.nodes.new('ShaderNodeOutputMaterial'); r[n] = m
        if n == 'luz': x = t.nodes.new('ShaderNodeBsdfDiffuse'); x.inputs[0].default_value = (.6, .6, .6, 1)
        else:
            x = t.nodes.new('ShaderNodeEmission')
            if n == 'de': q = t.nodes.new('ShaderNodeAttribute'); q.attribute_name = 'de_que'; t.links.new(q.outputs['Color'], x.inputs[0])
            else: q = t.nodes.new('ShaderNodeNewGeometry'); t.links.new(q.outputs['Position' if n == 'pos' else 'True Normal'], x.inputs[0])
        t.links.new(x.outputs[0], sal.inputs[0])
    me.materials.append(r['luz']); return r


def sol(s, de, ancho):
    l = bpy.data.lights.new('sol', 'SUN'); l.energy = 3; l.angle = math.radians(ancho); o = bpy.data.objects.new('sol', l); s.collection.objects.link(o); o.rotation_euler = Vector(de).to_track_quat('Z', 'Y').to_euler(); return o


def foto(s):
    f = f'{TMP}/{os.getpid()}.exr'; s.render.filepath = f; bpy.ops.render.render(write_still=True); im = bpy.data.images.load(f); im.colorspace_settings.name = 'Non-Color'
    a = np.array(im.pixels[:], np.float32).reshape(im.size[1], im.size[0], 4)[::-1]; bpy.data.images.remove(im); return a


def ventanas(p, n, de, id_, c):
    """Una cada piso y cada dos metros y pico a lo largo de la pared; si caen más juntas que los píxeles, se saltean."""
    e = c['foco'] / np.maximum(1, p[..., 1] - OJO[1])  # píxeles por metro
    pared = (np.abs(n[..., 2]) < .3) & (id_ > .01); largo = np.where(np.abs(n[..., 0]) > np.abs(n[..., 1]), p[..., 1], p[..., 0])
    alto = 3.1 * c['estira']; pz = alto * np.ceil(np.maximum(1, 2.6 / (e * alto))); px = 2.4 * np.ceil(np.maximum(1, 2. / (e * 2.4)))
    fz, fx = np.floor(p[..., 2] / pz), np.floor(largo / px + id_ * 7); v = pared & (p[..., 2] / pz - fz > .42) & (largo / px + id_ * 7 - fx > .45) & (p[..., 2] > 3.4)
    s = np.sin(fz * 12.9898 + fx * 78.233 + np.round(id_, 3) * 371.9) * 43758.5453; return np.where(v, 40 + 215 * (s - np.floor(s)), 0)


def hojas(): return [np.array(Image.open(f).convert('RGBA')) if os.path.exists(f) else np.zeros((ALTO * 2, ANCHO, 4), 'u1') for f in (f'{D}/arte/ciudad-a.png', f'{D}/arte/ciudad-b.png')]


if __name__ == '__main__':
    A, B = hojas()
    for nombre, c in CAPAS.items():
        if nombre not in QUE: continue
        s = escena(); me = levanta(c).objeto(s); mats = materiales(me); camara(s, c); mundo = s.world.node_tree.nodes['Background']; mundo.inputs[0].default_value = (1, 1, 1, 1); f = []
        luces = [sol(s, q, a) for q, a in (((-.80, -.50, .55), 2), ((.90, -.34, .24), 3))]  # x: al este; y: al norte (hacia el fondo)
        for i in range(3):
            for k, l in enumerate(luces): l.hide_render = k != i
            mundo.inputs[1].default_value = float(i == 2); f.append(foto(s))
        if 'blend' in QUE: luces[0].hide_render = False; bpy.ops.wm.save_as_mainfile(filepath=f'{TMP}/{nombre}.blend', compress=True)
        for l in luces: l.hide_render = True
        mundo.inputs[1].default_value = 0; s.cycles.samples = 1; s.cycles.filter_width = .01; dato = {}
        for k in ('de', 'pos', 'nor'): me.materials[0] = mats[k]; dato[k] = foto(s)
        p, de = dato['pos'], np.round(dato['de'][..., 0] * 8); hay = (dato['de'][..., 3] > .5) & (p[..., 2] > .1)
        y = np.arange(ALTO)[:, None]; hay &= y < HORIZONTE + 2; hay[HORIZONTE + 1:] = True  # abajo sigue, para que no quede un hilo de cielo
        g = lambda a: np.clip(a[..., 0] / max(1e-4, np.percentile(a[..., 0][hay], 99)), 0, 1) ** .5 * 255
        v = ventanas(p, dato['nor'], de, dato['de'][..., 1], c); v[de == TECHO] = 0; lejos = np.clip((p[..., 1] - OJO[1] - c['de']) / (c['a'] - c['de']), 0, 1) ** .6 * 255
        z = slice(c['fila'], c['fila'] + ALTO); A[z] = np.stack([g(f[0]), g(f[1]), g(f[2]), np.full(hay.shape, 255.)], -1) * hay[..., None]; B[z] = np.stack([de * 32 + 16, lejos, v, np.full(hay.shape, 255.)], -1) * hay[..., None]
    A[..., :3] = np.minimum(255, (A[..., :3].astype(int) + 4) // 8 * 8); B[..., 1] = np.minimum(255, (B[..., 1].astype(int) + 8) // 16 * 16)
    Image.fromarray(A).save(f'{D}/arte/ciudad-a.png'); Image.fromarray(B).save(f'{D}/arte/ciudad-b.png')
