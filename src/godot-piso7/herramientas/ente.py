"""El Ente del Cap. 1: un cuerpo de carne negra con un ojo enorme y una boca vertical, modelado en Blender y pasado a cuadros de píxeles.
Acá salen el cuerpo (respira, abre la boca, junta el rayo, se dobla, muere), el ojo mirando para varios lados, los párpados, los pedazos
de un tentáculo y su punta. Los tentáculos los arma el juego punto por punto (scripts/ente.gd).
    python3 herramientas/ente.py            todo, a arte/ente.png, arte/ente-n.png y datos/ente.json
    python3 herramientas/ente.py quieto_0   un cuadro solo, para mirar (modelos/ente/)
Un píxel es una unidad; x a la derecha, z para arriba, y hacia el fondo. El suelo es z=0 y mira a la izquierda."""
import bpy, json, math, os, sys
import numpy as np
from mathutils import Vector, Matrix
from PIL import Image
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'); SALE = f'{D}/modelos/ente'; os.makedirs(SALE, exist_ok=True)
AN, AL, LUPA = 152, 150, 4
OJO = Vector((45, -30, 94)); R_OJO = 18.5; BOCA = Vector((40, -29, 52))
PALETA = np.array([[int(h[i:i + 2], 16) for i in (0, 2, 4)] for h in ('120d18 1c1424 281d31 362840 463450 5a4464 73587a 8f7090 b08ea6 3a1622 5c1c28 862a32 b04440 d87058 6e6458 a89a82 d6c9a8 f2ead0 0c3a24 146a3a 24a455 4fe07e a8ffc0 e8fff0').split()], float)

def nueva():
    bpy.ops.wm.read_factory_settings(use_empty=True); s = bpy.context.scene; s.render.engine = 'CYCLES'; s.cycles.samples = 1; s.cycles.use_denoising = False
    s.render.film_transparent = True; s.view_settings.view_transform = 'Raw'; s.render.filter_size = .01; s.cycles.filter_width = .01; s.render.threads_mode = 'AUTO'; s.render.use_persistent_data = True
    s.render.image_settings.file_format = 'PNG'; s.render.image_settings.color_mode = 'RGBA'; return s

def camara(s, an, al, cx, cz):
    c = bpy.data.objects.new('cam', bpy.data.cameras.new('cam')); s.collection.objects.link(c); s.camera = c
    c.data.type = 'ORTHO'; c.data.ortho_scale = max(an, al); c.location = (cx, -400, cz); c.rotation_euler = (math.pi / 2, 0, 0); c.data.clip_end = 900
    s.render.resolution_x, s.render.resolution_y = an * LUPA, al * LUPA

MATS = []
def material(nombre, base, oscuro=None, escala=.12, brillo=.15, luz=0., vetas=None, panza=None):
    """Un material que se puede mirar de cuatro formas: color, relieve (la normal), hueco (cuánto lo tapa lo de al lado) y luz propia."""
    m = bpy.data.materials.new(nombre); m.use_nodes = True; nt = m.node_tree; nt.nodes.clear(); N = lambda t, **k: _n(nt, t, **k); L = nt.links.new
    lin = lambda h: tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)) + (1,)
    pos = N('TexCoord').outputs['Object']; geo = N('NewGeometry')
    col = N('RGB'); col.outputs[0].default_value = lin(base); c = col.outputs[0]
    def mezcla(f, a, b):
        x = N('MixRGB'); L(f, x.inputs[0]); L(a, x.inputs[1]); (x.inputs[2].__setattr__('default_value', b) if isinstance(b, tuple) else L(b, x.inputs[2])); return x.outputs[0]
    def escalon(f, a, b):
        r = N('MapRange'); L(f, r.inputs[0]); r.inputs[1].default_value = a; r.inputs[2].default_value = b; return r.outputs[0]
    if oscuro:
        t = N('TexNoise'); L(pos, t.inputs['Vector']); t.inputs['Scale'].default_value = escala; t.inputs['Detail'].default_value = 3
        c = mezcla(escalon(t.outputs[0], .42, .62), c, lin(oscuro))
    if panza: # más pálida abajo
        s = N('SeparateXYZ'); L(geo.outputs['Position'], s.inputs[0]); c = mezcla(escalon(s.outputs[2], 62, 28), c, lin(panza))
    if vetas: # membranas entre las costillas
        v = N('TexVoronoi', feature='DISTANCE_TO_EDGE'); L(pos, v.inputs['Vector']); v.inputs['Scale'].default_value = vetas[1]; c = mezcla(escalon(v.outputs[0], .1, .03), c, lin(vetas[0]))
    ao = N('AmbientOcclusion'); ao.samples = 24; ao.inputs['Distance'].default_value = 16
    sn = N('SeparateXYZ'); L(geo.outputs['Normal'], sn.inputs[0]); cn = N('CombineXYZ'); [L(sn.outputs[a], cn.inputs[b]) for a, b in ((0, 0), (2, 1), (1, 2))] # x, y de la pantalla y hacia la cámara
    nor = N('VectorMath', operation='MULTIPLY_ADD'); L(cn.outputs[0], nor.inputs[0]); nor.inputs[1].default_value = (.5, -.5, -.5); nor.inputs[2].default_value = (.5, .5, .5)
    salidas = {'color': c, 'normal': nor.outputs[0], 'hueco': ao.outputs['AO']}
    e = N('Emission'); o = N('OutputMaterial'); L(e.outputs[0], o.inputs[0]); m['q'] = (brillo, luz)
    MATS.append((m, e, salidas, luz)); return m
def _n(nt, t, **k):
    n = nt.nodes.new('ShaderNode' + t)
    for a, v in k.items(): setattr(n, a, v)
    return n

def malla(nombre, vs, fs, mat, liso=True):
    me = bpy.data.meshes.new(nombre); me.from_pydata([tuple(v) for v in vs], [], fs); me.update(); o = bpy.data.objects.new(nombre, me); bpy.context.scene.collection.objects.link(o); me.materials.append(mat)
    for p in me.polygons: p.use_smooth = liso
    return o
def tubo(pts, radio, mat, lados=9, nombre='tubo'):
    """Un tubo por esos puntos. radio(k), con k de 0 a 1."""
    pts = [Vector(p) for p in pts]; vs = []; fs = []; n = len(pts); u = None
    for i, p in enumerate(pts):
        d = (pts[min(n - 1, i + 1)] - pts[max(0, i - 1)]).normalized(); u = (u - d * u.dot(d)).normalized() if u else d.orthogonal().normalized(); w = d.cross(u); r = max(.05, radio(i / (n - 1)))
        vs += [p + (u * math.cos(a) + w * math.sin(a)) * r for a in (2 * math.pi * k / lados for k in range(lados))]
        if i: b = i * lados; fs += [(b - lados + k, b - lados + (k + 1) % lados, b + (k + 1) % lados, b + k) for k in range(lados)]
    fs += [tuple(range(lados))[::-1], tuple(range(len(vs) - lados, len(vs)))]; return malla(nombre, vs, fs, mat)
def bola(c, r, mat, giro=None, n=24, recorta=None):
    vs = []; fs = []; r = Vector(r if hasattr(r, '__len__') else (r, r, r))
    for i in range(n + 1):
        for k in range(2 * n):
            a, b = math.pi * i / n, math.pi * k / n; vs.append(Vector((math.sin(a) * math.cos(b), math.sin(a) * math.sin(b), math.cos(a))))
    for i in range(n):
        for k in range(2 * n):
            f = (i * 2 * n + k, (i + 1) * 2 * n + k, (i + 1) * 2 * n + (k + 1) % (2 * n), i * 2 * n + (k + 1) % (2 * n))
            if recorta is None or recorta(sum((vs[q] for q in f), Vector()) / 4): fs.append(f)
    return malla('bola', [Vector(c) + (giro @ Vector([a * b for a, b in zip(v, r)]) if giro else Vector([a * b for a, b in zip(v, r)])) for v in vs], fs, mat)
def curva(pts, n=24):
    """Pasa suave por los puntos."""
    P = [Vector(p) for p in pts]; P = [P[0] * 2 - P[1]] + P + [P[-1] * 2 - P[-2]]; out = []
    for i in range(1, len(P) - 2):
        a, b, c, d = P[i - 1:i + 3]
        out += [.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3) for t in (k / n for k in range(n))]
    return out + [P[-2]]

def mira(yaw, pitch):
    """El giro que lleva -y (hacia la cámara) a mirar para ahí. yaw: a la izquierda; pitch: para abajo."""
    return Matrix.Rotation(math.radians(-yaw), 3, 'Z') @ Matrix.Rotation(math.radians(pitch), 3, 'X')

# ---------- el cuerpo ----------
def cuerpo(aire=0., boca=0., carga=0., dolor=0., cae=0., ojo_roto=False, brasa=0.):
    """aire: cuánto respira. boca: cuánto la abre. carga: se arquea para tirar el rayo. dolor: se dobla. cae: se derrumba. brasa: se enciende por dentro."""
    piel = material('piel', '46344e', '33253c', .1, .2, vetas=('5c4364', .16), panza='6a4a5c'); cuero = material('cuero', '281d31', '1c1424', .3, .5); encia = material('encia', '862a32', '5c1c28', .4, .5); adentro = material('adentro', '3a1622' if brasa < .3 and boca < .9 else '146a3a', '1c1424', .3, .2)
    hueso = material('hueso', 'd6c9a8', 'a89a82', .3, .3); venas = material('venas', '24a455' if brasa < .5 else '4fe07e', None, luz=1.); pus = material('pus', '4fe07e', None, luz=1.); costra = material('costra', '5a4464', '463450', .3, .4)
    baja = lambda p: _deforma(Vector(p), aire, carga, dolor, cae)
    mb = bpy.data.metaballs.new('masa'); mb.resolution = 2.2; mb.render_resolution = 2.2; mb.threshold = .35; ob = bpy.data.objects.new('masa', mb); bpy.context.scene.collection.objects.link(ob)
    for c, r in (((84, 2, 74), (52, 40, 44)), ((58, -4, 92), (38, 33, 36)), ((52, -6, 56), (28, 27, 36)), ((104, 8, 88), (36, 30, 36)), ((120, 10, 62), (26, 24, 28)), ((76, 0, 48), (42, 32, 26)), ((70, 8, 112), (24, 22, 18)), ((98, -18, 58), (22, 18, 22)), ((112, -12, 80), (16, 14, 18)), ((78, 2, 98), (40, 34, 34)), ((92, 6, 104), (32, 28, 26)), ((60, -2, 72), (32, 32, 34)), ((112, 6, 50), (28, 24, 22))):
        e = mb.elements.new(type='ELLIPSOID'); e.co = c; e.radius = 1; e.size_x, e.size_y, e.size_z = [v * .92 for v in r]; e.stiffness = 1.6; e.radius = 1.28
    bpy.context.view_layer.update(); me = bpy.data.meshes.new_from_object(ob.evaluated_get(bpy.context.evaluated_depsgraph_get())); bpy.data.objects.remove(ob)
    o = bpy.data.objects.new('cuerpo', me); bpy.context.scene.collection.objects.link(o); me.materials.clear(); me.materials.append(piel)
    from mathutils import noise
    co = np.empty(len(me.vertices) * 3, 'f4'); me.vertices.foreach_get('co', co); no = np.empty_like(co); me.vertices.foreach_get('normal', no); co = co.reshape(-1, 3); no = no.reshape(-1, 3); sale = []
    for p, n in zip(co, no):
        v = Vector(p); k = noise.noise(v * .07) * 3.2 + (noise.cell(v * .11) - .5) * .7 + abs(noise.noise(v * .16 + Vector((9, 1, 4)))) * -2.6
        arr = math.sin((v.z * .8 + v.x * .35) * .34 + noise.noise(v * .04) * 3) # pliegues de elefante
        sale.append(baja(v + Vector(n) * (k + max(0., arr) * 1.5)))
    me.vertices.foreach_set('co', np.array(sale, 'f4').ravel()); me.update()
    for p in me.polygons: p.use_smooth = True
    from mathutils.bvhtree import BVHTree
    bvh = BVHTree.FromObject(o, bpy.context.evaluated_depsgraph_get())
    def pega(x, z, sube=0.): # el punto de la piel que se ve en (x, z)
        q = baja((x, 0, z)); h = bvh.ray_cast(Vector((q.x, -200, q.z)), Vector((0, 1, 0))); return (h[0] + h[1] * sube) if h[0] else Vector((q.x, 0, q.z))
    # costillas de cartílago que bajan del lomo, como tubos
    for k, (a, b, c_, d) in enumerate((((74, 114), (84, 92), (84, 70), (76, 50)), ((92, 110), (102, 90), (102, 70), (94, 50)), ((110, 102), (118, 84), (117, 66), (110, 48)), ((124, 86), (130, 74), (128, 60), (122, 48)))):
        tubo(curva([pega(*q, .6) for q in (a, b, c_, d)], 10), lambda t, k=k: (3.1 - k * .35) * (.45 + .55 * math.sin(math.pi * min(1, t * .8 + .15))), cuero)
    # el lomo: púas torcidas hacia atrás
    for i, (x, z, l) in enumerate(((58, 122, 12), (72, 128, 17), (87, 125, 21), (101, 120, 19), (114, 111, 16), (125, 98, 13), (134, 82, 10))):
        h = bvh.ray_cast(Vector((baja((x, 2, z)).x, 2, 300)), Vector((0, 0, -1))); p = (h[0] if h[0] else baja((x, 2, z))) - Vector((0, 0, 2.5)); s = l * (1 + .03 * aire); tubo(curva([p, p + Vector((s * .35, 0, s * .62)), p + Vector((s * .95, -2, s * .86))], 6), lambda t, l=l: l * .21 * (1 - t) ** .8 + .25, cuero, 8); tubo(curva([p + Vector((s * .6, -.5, s * .74)), p + Vector((s * .97, -2, s * .87))], 5), lambda t, l=l: l * .09 * (1 - t) + .3, hueso, 6)
    # las venas, por encima de la piel
    for v in (((66, 74), (73, 80), (80, 76), (88, 82), (96, 77)), ((73, 80), (77, 90), (74, 100)), ((88, 82), (92, 94), (90, 103)), ((62, 40), (70, 46), (72, 57), (80, 61)), ((96, 77), (107, 71), (112, 60)), ((56, 118), (64, 113), (74, 115)), ((104, 100), (112, 94), (120, 95))):
        tubo(curva([pega(x, z, .25) for x, z in v], 8), lambda t: .95 - .45 * t, venas, 6)
    for x, z, r in ((88, 82, 2.5), (73, 80, 2.), (107, 71, 2.8), (72, 57, 2.1), (120, 60, 2.4), (112, 94, 1.8)): bola(pega(x, z), r * 1.35, cuero, n=10); bola(pega(x, z, r * .75), r * .8, pus, n=8)
    for x, z, r in ((96, 104, 3.4), (66, 104, 2.4), (122, 76, 3), (90, 54, 3.), (82, 42, 2.4), (106, 52, 2.2)): bola(pega(x, z), r, costra, n=10)
    # la cuenca y la ceja
    oj = baja(OJO); g = mira(38, 4); aro = [oj + g @ Vector((math.cos(a) * 19.6, 3.5 - 2.5 * math.sin(a), math.sin(a) * 19.4)) for a in (2 * math.pi * k / 40 for k in range(41))]
    bola(oj + g @ Vector((0, 7, 0)), 20.5, cuero); tubo(aro, lambda t: 3.6 + 1.2 * math.sin(t * 2 * math.pi), piel)
    ceja = [oj + g @ Vector((math.cos(a) * 22, -5.5 - 4 * math.sin(a), math.sin(a) * 21 + 1.5)) for a in (math.radians(v) for v in range(8, 173, 7))]; tubo(ceja, lambda t: 1.2 + 5.0 * math.sin(math.pi * t) ** .7, cuero)
    for a in (35, 62, 90, 118, 146): a = math.radians(a); p = oj + g @ Vector((math.cos(a) * 24, -8 - 3 * math.sin(a), math.sin(a) * 23 + 2)); q = g @ Vector((math.cos(a) * .6, -.45, math.sin(a))); tubo([p, p + q * 4, p + q * 7 + Vector((2.4, 0, 0))], lambda t: 1.9 * (1 - t) + .2, hueso, 7)
    if ojo_roto: # le reventó: un hueco con la carne colgando
        bola(oj + g @ Vector((0, 1, 0)), 17.5, adentro)
        for k in range(16): a = k * 2.399; r = 6 + 10 * ((k * 7) % 5) / 5; p = oj + g @ Vector((math.cos(a) * 17, -6, math.sin(a) * 17)); tubo(curva([p, oj + g @ Vector((math.cos(a) * r, -15, math.sin(a) * r)), oj + g @ Vector((math.cos(a) * r * .8, -17, math.sin(a) * r * .8 - 5))], 5), lambda t: 2.1 * (1 - t) + .4, encia, 7)
        for k in range(5): p = oj + g @ Vector((-8 + k * 4, -15, -6 - (k % 2) * 5)); tubo([p, p - Vector((0, 0, 5 + 3 * (k % 3)))], lambda t: 1.1, pus, 6)
    # la boca: un tajo vertical con dos hileras de dientes
    bo = baja(BOCA); gb = mira(33, 0); w = 2.2 + 9.5 * boca; h = 19.5 - 1.5 * boca; L = lambda a, k=1., y=0.: bo + gb @ Vector((math.cos(a) * w * k * (1 + .18 * math.sin(a)), y, math.sin(a) * h * (.5 + .5 * k)))
    bola(bo + gb @ Vector((0, 6, 0)), (w + 1.5, 5, h + 1), adentro, gb)
    tubo([L(2 * math.pi * (k - 12) / 48, 1.18, -1.2) for k in range(49)], lambda t: 3.3 + .5 * math.sin(t * 40), encia); tubo([L(2 * math.pi * (k - 12) / 48, 1.5, 2.2) + gb @ Vector((math.copysign(3.4, math.cos(2 * math.pi * (k - 12) / 48)) * abs(math.cos(2 * math.pi * (k - 12) / 48)) ** .4, 0, 0)) for k in range(49)], lambda t: 3.6, piel)
    for lado in (0, 1):
        for i in range(9):
            a = math.radians(-66 + i * 16.5) + math.pi * lado; p = L(a, 1.05, -3.6); s = -1 if not lado else 1; l = (5.2 + 2.6 * ((i * 3 + lado) % 3) / 2) * (.55 + .5 * boca) * (1 - .35 * abs(i - 4) / 4)
            tubo([p, p + gb @ Vector((s * l * .55, -1.4, -.5)), p + gb @ Vector((s * l, -.3, -1.6 - .5 * lado))], lambda t: 1.55 * (1 - t) ** .8 + .2, hueso, 7)
    if boca > .4 or brasa > .3: bola(bo + gb @ Vector((0, 2.5, -2)), (w * .7, 3.5, h * .72), pus, gb)
    if boca > .2: # hilos de baba
        for k in range(3): p = L(math.radians(-60 - k * 28), .95, -4); tubo([p, p - Vector((0, 0, 6 + 5 * boca * (k + 1)))], lambda t: .95 - .5 * t, pus, 6)
    # de dónde salen los tentáculos: muñones con pliegues
    for x, z, r, y in ((44, 34, 9.5, -12), (72, 30, 10, -16), (100, 32, 9.5, -14), (58, 34, 8, 10), (88, 34, 8, 12), (116, 38, 8, 8)):
        for q in range(3): bola(baja((x, y, z + 4 - q * 4)), (r * (1 - q * .13), r * (1 - q * .13), 4.2), cuero if q % 2 else piel)
    for q in range(4): bola(baja((66 - q * 3.6, -28 - q * 2.2, 64 - q * 1.1)), 8.6 - q * .9, piel if q % 2 else cuero)

def _deforma(p, aire, carga, dolor, cae):
    k = max(0., min(1., (p.z - 30) / 90)); c = Vector((80, 0, 70)); q = Vector(p)
    q.x = c.x + (p.x - c.x) * (1 + .022 * aire * (1 - .3 * k)); q.z = p.z + aire * 1.5 * k; q.y = p.y * (1 + .03 * aire)
    q.x += -7 * carga * k + 9 * dolor * k * k; q.z += 5 * carga * k * (1 if p.x < 80 else .3) - 7 * dolor * k
    if cae > 0: # se desinfla: baja, se ensancha y el lomo se vence
        q.z = q.z * (1 - .62 * cae) + 3 * math.sin(p.x * .09) * cae; q.x = c.x + (q.x - c.x) * (1 + .2 * cae) - 6 * cae
    return q

# ---------- lo suelto ----------
def ojo(yaw, pitch):
    """El globo entero, mirando para ahí. La pupila es un tajo vertical."""
    blanco = material('blanco', 'd6c9a8', 'b08ea6', .13, .9); rojo = material('rojo', '862a32', None, brillo=.6); borde = material('borde', '0c3a24', None, brillo=.9); iris = material('iris', '24a455', '146a3a', .5, .9, luz=1.); claro = material('claro', '4fe07e', None, luz=1.); negro = material('negro', '120d18', None, brillo=.9)
    c = Vector((0, 0, 0)); g = mira(yaw, pitch); bola(c, R_OJO, blanco)
    en = lambda x, z, r: c + g @ (Vector((x, -math.sqrt(max(1, R_OJO ** 2 - x * x - z * z)), z)).normalized() * r)
    for k in range(13): # venitas que vienen de los bordes
        a = k * 2 * math.pi / 13 + .2 * math.sin(k * 3); tubo(curva([en(math.cos(a + d) * r, math.sin(a + d) * r, R_OJO + .1) for d, r in ((0, 17.8), (.14 * (-1) ** k, 15), (-.1, 12.6 - k % 3))], 5), lambda t: .75 * (1 - t) + .2, rojo, 5)
    def disco(r, mat, alto, sx=1.):
        n = 40; vs = [en(0, 0, R_OJO + alto)]; fs = []
        for q in range(1, 7):
            vs += [en(math.cos(2 * math.pi * k / n) * r * sx * q / 6, math.sin(2 * math.pi * k / n) * r * q / 6, R_OJO + alto) for k in range(n)]
            b = 1 + (q - 2) * n; fs += [(0, 1 + (k + 1) % n, 1 + k) for k in range(n)] if q == 1 else [(b + k, b + (k + 1) % n, b + n + (k + 1) % n, b + n + k) for k in range(n)]
        malla('disco', vs, fs, mat)
    disco(10.6, borde, .3); disco(9.3, iris, .5)
    for k in range(18): a = 2 * math.pi * k / 18; tubo([en(math.cos(a) * r, math.sin(a) * r, R_OJO + .6) for r in (3.4, 5.2, 7.2 + k % 2)], lambda t: .45, claro, 5)
    disco(7.6, negro, .9, .34)
    # el resplandor de la luna en el globo
    bola(c + Vector((5.5, -15.6, 7.5)), (2.6, 1.6, 2.0), material('reflejo', 'f2ead0', None, brillo=.9)); bola(c + Vector((8.4, -15.3, 3.6)), 1., material('reflejo2', 'f2ead0', None, brillo=.9))
def parpado(cierra):
    piel = material('piel', '46344e', '281d31', .25, .4); filo = material('filo', '862a32', None, brillo=.6); g = mira(38, 4); a = math.radians(78 * (1 - cierra) - 4); b = math.radians(-66 * (1 - cierra) - 6)
    ang = lambda p: math.atan2((g.transposed() @ p).z, -(g.transposed() @ p).y)
    bola((0, 0, 0), R_OJO + 1.4, piel, n=40, recorta=lambda p: p.y < .15 and (ang(p) > a or ang(p) < b))
    for t in (a, b): tubo([g @ (Vector((math.sin(u), -math.cos(u) * math.cos(t), math.cos(u) * math.sin(t))) * (R_OJO + 1.5)) for u in (math.radians(v) for v in range(-80, 81, 8))], lambda k: 1.1, filo if t == b else piel, 7)
def pedazo(r):
    """Un pedazo de tentáculo de radio r: el juego los encima para armar el tentáculo."""
    piel = material('piel', '463450', '362840', .3, .35); bola((0, 0, 0), r, piel, n=16); bola((0, 1.2, -r * .42), (r * .8, r * .8, r * .62), material('abajo', '7a4c5c', '5c3a4a', .4, .3), n=16)
def ventosa(r):
    bola((0, 0, 0), (r, r * .6, r * .8), material('v', 'a87080', None, brillo=.5), n=10); bola((0, -r * .5, 0), (r * .5, r * .4, r * .4), material('h', '3a1622', None), n=8)
def anillo(r): # los pliegues, para que no sea un caño liso
    bola((0, 0, 0), r, material('a', '281d31', '1c1424', .3, .5), n=14)
def acido(i):
    m = material('acido', '4fe07e', '24a455', .3, .9, luz=1.); s = 1 + .18 * math.sin(i * 2.1); bola((0, 0, 0), (3.4 * s, 3, 3.4 / s), m, n=12); bola((-1.2, -2, 1.4), 1.2, material('claro', 'e8fff0', None, luz=1.), n=8)
def charco(i):
    m = material('charco', '24a455', '146a3a', .25, .9, luz=1.); c = material('borbo', 'a8ffc0', None, luz=1.); bola((0, 0, 0), (9.5, 6, 1.7), m, n=14)
    for k in range(3): bola((-5 + k * 4.6 + math.sin(i + k), -4, .5 + ((i + k) % 4) * .4), .5 + ((i + k * 2) % 4) * .28, c, n=8)
def punta(d, abre):
    """La punta en 16 direcciones: tres uñas que se abren para agarrar, con carne adentro."""
    a = d * math.pi / 8; f = Vector((math.cos(a), -.12, -math.sin(a))); lado = Vector((math.sin(a), 0, math.cos(a))); piel = material('piel', '463450', '362840', .3, .35); una = material('una', 'a89a82', '6e6458', .3, .6); carne = material('carne', '862a32', None, brillo=.6)
    tubo([f * q for q in (-6, -3, 0, 3, 5)], lambda t: 3.4 + 1.3 * math.sin(t * 3), piel, 12); bola(f * 4.4, 3.3, carne, n=10); bola(f * 6.6, 1.5, material('g', '4fe07e', None, luz=1.), n=8)
    for s, y in ((1, -1.5), (-1, -1.5), (0, -3.4)):
        o = lado * s; b = f * 3 + o * 3.6 + Vector((0, y, 0)); tubo(curva([b, b + f * 5 + o * (1.4 + 4.6 * abre), b + f * (11 - 2.4 * abre) + o * (-1.6 + 6.2 * abre)], 6), lambda t: 2.0 * (1 - t) ** .7 + .3, una, 8)

# ---------- de Blender a píxeles ----------
def mirar(s, nombre, modo):
    for m, e, sal, luz in MATS:
        nt = m.node_tree
        for l in list(e.inputs[0].links): nt.links.remove(l)
        if modo in sal: nt.links.new(sal[modo], e.inputs[0])
        else: e.inputs[0].default_value = (m['q'][0], luz, 0, 1)
    s.render.filepath = f'/tmp/ente_{os.getpid()}.png'; bpy.ops.render.render(write_still=True)
    return np.asarray(Image.open(s.render.filepath).convert('RGBA'), 'f4') / 255
def achica(a, w):
    h, l = a.shape[0] // LUPA, a.shape[1] // LUPA; f = lambda q: q.reshape(h, LUPA, l, LUPA, -1).sum((1, 3)); return f(a * w[..., None]) / np.maximum(1e-6, f(w[..., None]))
def pixeles(s, contorno=True, sombra=1.):
    """El cuadro en color (con su sombreado, en la paleta) y su relieve: normal en rojo y verde, brillo en azul. Y lo que tiene luz propia."""
    c, n, a, q = (mirar(s, '', m) for m in ('color', 'normal', 'hueco', 'datos')); w = (c[..., 3] > .5).astype('f4')
    llena = achica(w[..., None], np.ones_like(w))[..., 0] > .45; col, nor, ao, dat = (achica(v[..., :3], w) for v in (c, n, a, q))
    m = nor * 2 - 1; m /= np.maximum(1e-3, np.linalg.norm(m, axis=2, keepdims=True)); propia = dat[..., 1:2]
    luz = .66 + .42 * (-m[..., 1:2]) + .16 * m[..., 0:1] + .10 * m[..., 2:3]; luz = (luz.clip(.25, 1.35) * (.34 + .66 * ao[..., :1] ** 1.3) * 1.18) ** sombra; col = col * (luz * (1 - propia) + propia) * 255
    if contorno: # el borde de afuera, más oscuro
        v = np.pad(llena, 1); borde = llena & ~(v[:-2, 1:-1] & v[2:, 1:-1] & v[1:-1, :-2] & v[1:-1, 2:]); col[borde] *= .45
    d = ((col[:, :, None] - PALETA[None, None]) * np.array([.55, .75, .5])); col = PALETA[(d ** 2).sum(3).argmin(2)]
    A = (llena * 255).astype('u1'); C = np.dstack([col.astype('u1'), A]); N = np.dstack([((m[..., :2] * .8 * .5 + .5) * 255).clip(0, 255), (dat[..., :1] * 255).clip(0, 255)]).astype('u1'); N = np.dstack([N, A])
    C[A == 0] = 0; N[A == 0] = 0; B = C.copy(); B[(propia[..., 0] < .5) | (A == 0)] = 0
    return C, N, B

def cuadros():
    """nombre: (qué se arma, ancho, alto, centro). El cuerpo va con el suelo en el borde de abajo."""
    q = {}; c = lambda **k: ((lambda: cuerpo(**k)), AN, AL, (AN / 2, AL / 2), k); s = lambda t: math.sin(t * math.pi)
    for i in range(10): q[f'quieto_{i}'] = c(aire=math.sin(i / 10 * 2 * math.pi))
    for i, b in enumerate((.12, .35, .7, 1., .95, .55, .2)): q[f'escupe_{i}'] = c(aire=(-1.2, -.6, .4, 1, .8, .4, 0)[i], boca=b, carga=(-.3, -.5, .2, .7, .5, .2, 0)[i])
    for i in range(8): q[f'carga_{i}'] = c(carga=min(1, (i + 1) / 4), aire=.6 * math.sin(i * math.pi / 2), brasa=.2 if i < 3 else .6)
    for i in range(4): q[f'herido_{i}'] = c(dolor=(.6, 1., .6, .25)[i], boca=(.4, .6, .3, .1)[i])
    for i in range(14): k = i / 13; q[f'muere_{i}'] = c(ojo_roto=True, dolor=.5 * (1 - k) + .25 * math.sin(i * 2), boca=.5 + .5 * abs(math.sin(i * 1.3)), cae=max(0, (k - .2) / .8) ** 1.5, brasa=k + .3)
    for y in range(7):
        for p in range(4): q[f'ojo_{y}_{p}'] = ((lambda y=y, p=p: ojo(-20 + y * 16, -26 + p * 20)), 40, 40, (0, 0))
    for i in range(4): q[f'parpado_{i}'] = ((lambda i=i: parpado((.12, .5, .8, 1.)[i])), 44, 44, (0, 0))
    for r in range(1, 13): n = r * 2 + 2; q[f'seg_{r}'] = ((lambda r=r: pedazo(r)), n, n, (0, 0)); q[f'aro_{r}'] = ((lambda r=r: anillo(r + .4)), n, n, (0, 0))
    for r in (1, 2, 3): q[f'vent_{r}'] = ((lambda r=r: ventosa(r + .3)), 2 * r + 2, 2 * r + 2, (0, 0))
    for i in range(4): q[f'acido_{i}'] = ((lambda i=i: acido(i)), 10, 10, (0, 0)); q[f'charco_{i}'] = ((lambda i=i: charco(i)), 22, 8, (0, 0))
    for d in range(16):
        for i, a in enumerate((0., .5, 1.)): q[f'punta{d}_{i}'] = ((lambda d=d, a=a: punta(d, a)), 40, 40, (0, 0))
    return q

def uno(q):
    MATS.clear(); s = nueva(); arma, an, al, c = q[:4]; arma(); camara(s, an, al, *c); chico = an < 30
    return pixeles(s, contorno=not chico, sombra=1. if an > 60 else .8)

if __name__ == '__main__':
    Q = cuadros(); pide = [a for a in sys.argv[1:] if a in Q]; parte = next((a[6:].split('/') for a in sys.argv if a.startswith('parte=')), None)
    if pide or parte:
        for i, k in enumerate(pide or Q):
            if parte and i % int(parte[1]) != int(parte[0]): continue
            for im, x in zip(uno(Q[k]), ('', '-n', '-b')): Image.fromarray(im).save(f'{SALE}/{k}{x}.png')
        sys.exit()
    import subprocess
    n = os.cpu_count() or 2; ps = [subprocess.Popen([sys.executable, os.path.abspath(__file__), f'parte={i}/{n}'], stdout=subprocess.DEVNULL) for i in range(n)]
    if any(p.wait() for p in ps): raise SystemExit('falló un cuadro')
    W = 1024; x = y = h = 0; fr = {}; put = []
    todo = [(k, '') for k in Q] + [(k, '-b') for k in Q if k.split('_')[0] in ('quieto', 'escupe', 'carga', 'herido', 'muere', 'ojo')]
    for k, b in sorted(todo, key=lambda t: -Q[t[0]][2]):
        C = Image.open(f'{SALE}/{k}{b}.png').convert('RGBA'); w, al = C.size
        if x + w + 1 > W: x = 0; y += h + 1; h = 0
        fr[('brilla_' if b else '') + k] = [x, y, w, al]; put.append((C, Image.open(f'{SALE}/{k}-n.png').convert('RGBA'), x, y)); x += w + 1; h = max(h, al)
    for j, suf in ((0, ''), (1, '-n')):
        o = Image.new('RGBA', (W, y + h))
        for p in put: o.paste(p[j], (p[2], p[3]))
        o.save(f'{D}/arte/ente{suf}.png')
    # dónde quedan el ojo y la boca en cada cuadro del cuerpo, que se mueven con él
    sitio = {}
    for k, v in Q.items():
        if len(v) > 4:
            a = {n: v[4].get(n, 0.) for n in ('aire', 'carga', 'dolor', 'cae')}; sitio[k] = [round(t, 1) for p in (OJO, BOCA) for q in (_deforma(p, **a),) for t in (q.x, AL - q.z)]
    json.dump({'cuadros': fr, 'sitio': sitio}, open(f'{D}/datos/ente.json', 'w')); print('ente', W, y + h, len(fr))
