"""Los objetos del inventario, modelados en Blender (módulo bpy). Cada uno mira al frente (-y), en centímetros, con el largo en x.
    python iso_inventario/herramientas/objetos.py [nombre ...]     deja modelos/<nombre>.glb
Después: godot --headless --path . --import, e iconos.gd para los dibujos de la cuadrícula. Sin marcas reales."""
import math, os, sys
import bpy, bmesh
from mathutils import Matrix, Vector
from PIL import Image, ImageDraw, ImageFont
AQUI = os.path.dirname(os.path.abspath(__file__)); SALE = os.path.join(AQUI, '../modelos'); TMP = '/tmp/objetos-arte'; os.makedirs(TMP, exist_ok=True)
LETRA = os.path.join(AQUI, '../../fuentes/anton.woff2')

# ---------- materiales ----------
C = {'acero': ((58, 62, 70), .85, .38), 'pavon': ((36, 39, 48), .75, .34), 'hierro': ((92, 98, 108), .9, .42), 'cromo': ((176, 182, 192), .95, .22), 'laton': ((206, 158, 70), .9, .3), 'cobre': ((184, 104, 62), .9, .35), 'negro': ((26, 25, 30), 0, .6), 'hueco': ((8, 8, 10), 0, 1), 'goma': ((40, 38, 42), 0, .85),
     'madera': ((122, 70, 38), 0, .5), 'madera_osc': ((84, 46, 27), 0, .55), 'pino': ((196, 146, 88), 0, .65), 'cuero': ((104, 60, 34), 0, .5), 'cuero_osc': ((68, 39, 26), 0, .55), 'cuero_claro': ((150, 96, 54), 0, .5), 'lona': ((86, 94, 58), 0, .9), 'lona_osc': ((60, 66, 42), 0, .9), 'bolsa': ((52, 78, 112), 0, .85), 'bolsa_osc': ((36, 54, 82), 0, .85),
     'blanco': ((226, 222, 210), 0, .45), 'crema': ((214, 200, 168), 0, .7), 'carton': ((176, 136, 90), 0, .9), 'rojo': ((186, 40, 34), 0, .45), 'rojo_osc': ((130, 28, 26), 0, .5), 'amarillo': ((226, 172, 48), 0, .45), 'verde': ((48, 120, 78), 0, .4), 'celeste': ((94, 158, 200), 0, .5), 'gris': ((132, 136, 142), .3, .45), 'gris_claro': ((172, 176, 182), .35, .4), 'hilo': ((206, 190, 150), 0, .9),
     'mochila': ((126, 90, 53), 0, .8), 'mochila_clara': ((143, 108, 68), 0, .8), 'correa': ((58, 35, 15), 0, .55), 'fierro': ((124, 128, 136), .85, .35), 'manta': ((108, 112, 72), 0, .9), 'manta_osc': ((58, 60, 38), 0, .9), 'oliva': ((74, 80, 54), .2, .6), 'agua': ((120, 178, 206), 0, .15), 'plastico': ((188, 206, 214), 0, .3), 'gasa': ((234, 230, 216), 0, .95), 'plasma': ((70, 216, 240), 0, .3), 'traje': ((206, 210, 212), .1, .4), 'naranja': ((224, 118, 44), 0, .5)}
_m = {}
def mat(n):
    if n in _m: return _m[n]
    m = bpy.data.materials.new(n); m.use_nodes = True; b = m.node_tree.nodes['Principled BSDF']
    if n == 'plasma': b.inputs['Base Color'].default_value = (.1, .7, .9, 1); b.inputs['Emission Color'].default_value = (.1, .7, .95, 1); b.inputs['Emission Strength'].default_value = 1.0
    elif n == 'luz': b.inputs['Base Color'].default_value = (1, .93, .7, 1); b.inputs['Emission Color'].default_value = (1, .86, .5, 1); b.inputs['Emission Strength'].default_value = 1.0
    elif n.endswith('.png'):
        t = m.node_tree.nodes.new('ShaderNodeTexImage'); t.image = bpy.data.images.load(os.path.join(TMP, n)); t.interpolation = 'Closest'; m.node_tree.links.new(t.outputs[0], b.inputs['Base Color']); b.inputs['Roughness'].default_value = .8
    else:
        c, met, rug = C[n]; b.inputs['Base Color'].default_value = tuple((v / 255) ** 2.2 for v in c) + (1,); b.inputs['Metallic'].default_value = met; b.inputs['Roughness'].default_value = rug
    _m[n] = m; return m

# ---------- piezas ----------
P = []
def objeto(V, F, m, bisel=0.0, suave=40, pasos=2, uv=None):
    me = bpy.data.meshes.new('p'); me.from_pydata([tuple(v) for v in V], [], F); me.update()
    bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new('p', me); bpy.context.collection.objects.link(o); me.materials.append(mat(m))
    if bisel:
        b = o.modifiers.new('b', 'BEVEL'); b.width = bisel; b.segments = pasos; b.limit_method = 'ANGLE'; b.angle_limit = math.radians(32); aplica(o)
    alisa(o, suave); P.append(o); return o
def aplica(o):
    d = bpy.context.evaluated_depsgraph_get(); d.update(); me = bpy.data.meshes.new_from_object(o.evaluated_get(d)); o.modifiers.clear(); o.data = me
def alisa(o, g):
    for p in o.data.polygons: p.use_smooth = g > 0
    if g: o.data.set_sharp_from_angle(angle=math.radians(g))
def mueve(o, t=(0, 0, 0), r=(0, 0, 0), e=1.0):
    m = Matrix.Translation(t) @ Matrix.Rotation(math.radians(r[2]), 4, 'Z') @ Matrix.Rotation(math.radians(r[1]), 4, 'Y') @ Matrix.Rotation(math.radians(r[0]), 4, 'X') @ (Matrix.Scale(e, 4) if not isinstance(e, tuple) else Matrix.Diagonal((*e, 1)))
    o.data.transform(m); return o
def caja(c, t, m, bisel=.1, r=(0, 0, 0), pasos=2):
    x, y, z = (v / 2 for v in t); V = [(a, b, d) for a in (-x, x) for b in (-y, y) for d in (-z, z)]
    return mueve(objeto(V, [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)], m, bisel, pasos=pasos), c, r)
def lamina(perfil, y, m, bisel=.1, pasos=2, suave=40):
    """Un perfil en x,z con grueso y: de -y/2 a y/2, o (desde, hasta)."""
    a, b = (-y / 2, y / 2) if not isinstance(y, tuple) else y; n = len(perfil); V = [(p[0], a, p[1]) for p in perfil] + [(p[0], b, p[1]) for p in perfil]
    return objeto(V, [tuple(range(n)), tuple(range(2 * n - 1, n - 1, -1))] + [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)], m, bisel, suave, pasos)
def torno(perfil, m, lados=28, eje='x', suave=35):
    """Gira un perfil (a lo largo, radio) alrededor del eje."""
    V = []; F = []; n = len(perfil)
    for a, r in perfil:
        for k in range(lados):
            t = math.tau * k / lados; c, s = math.cos(t) * r, math.sin(t) * r; V.append((a, c, s) if eje == 'x' else (c, s, a) if eje == 'z' else (c, a, s))
    for i in range(n - 1): F += [(i * lados + k, i * lados + (k + 1) % lados, (i + 1) * lados + (k + 1) % lados, (i + 1) * lados + k) for k in range(lados)]
    if perfil[0] == perfil[-1]: return objeto(V, F, m, 0, suave) # cerrado: un anillo, sin tapas
    if perfil[0][1] > 1e-3: F.append(tuple(range(lados)))
    if perfil[-1][1] > 1e-3: F.append(tuple(range((n - 1) * lados, n * lados)))
    return objeto(V, F, m, 0, suave)
def cil(a, b, r, m, lados=20, r2=None):
    a, b = Vector(a), Vector(b); o = torno([(0, r), ((b - a).length, r if r2 is None else r2)], m, lados); q = Vector((1, 0, 0)).rotation_difference(b - a); o.data.transform(Matrix.Translation(a) @ q.to_matrix().to_4x4()); return o
def tubo(l, r, m, lados=10, cierra=False, chato=1.0):
    """Un caño que pasa por los puntos; r puede ser una función de 0 a 1 que da (ancho, alto)."""
    l = [Vector(p) for p in l]; n = len(l); V = []; F = []; up = Vector((0, 1, 0))
    for i, p in enumerate(l):
        d = ((l[(i + 1) % n] if cierra or i < n - 1 else p) - (l[i - 1] if cierra or i > 0 else p)).normalized(); s = d.cross(up); s = s.normalized() if s.length > .01 else Vector((1, 0, 0)); u = s.cross(d).normalized(); w, h = r(i / (n - 1)) if callable(r) else (r, r * chato)
        V += [p + s * math.cos(math.tau * k / lados) * w + u * math.sin(math.tau * k / lados) * h for k in range(lados)]
    for i in range(n if cierra else n - 1): j = (i + 1) % n; F += [(i * lados + k, i * lados + (k + 1) % lados, j * lados + (k + 1) % lados, j * lados + k) for k in range(lados)]
    if not cierra: F += [tuple(range(lados)), tuple(range((n - 1) * lados, n * lados))]
    return objeto(V, F, m, 0, 50)
def aro(c, R, r, m, eje='y', lados=36):
    return tubo([(c[0] + math.cos(math.tau * k / lados) * R, c[1], c[2] + math.sin(math.tau * k / lados) * R) if eje == 'y' else (c[0], c[1] + math.cos(math.tau * k / lados) * R, c[2] + math.sin(math.tau * k / lados) * R) for k in range(lados)], r, m, 10, True)
def arco(cx, cz, r, a, b, n=8): return [(cx + math.cos(math.radians(a + (b - a) * i / n)) * r, cz + math.sin(math.radians(a + (b - a) * i / n)) * r) for i in range(n + 1)]
def blando(c, t, m, pot=4.0, n=18, r=(0, 0, 0), arruga=0.0):
    """Una caja de tela: un superelipsoide."""
    V = []; F = []; s = lambda v, p: math.copysign(abs(v) ** (2 / p), v)
    for i in range(n + 1):
        for k in range(2 * n):
            f, a = math.pi * (i / n - .5), math.tau * k / (2 * n); cf = s(math.cos(f), pot); q = 1 + arruga * (math.sin(a * 5 + f * 7) + math.sin(a * 3 - f * 11) * .7 + math.sin(f * 17 + a * 2) * .5)
            V.append((t[0] / 2 * cf * s(math.cos(a), pot) * q, t[1] / 2 * cf * s(math.sin(a), pot) * q, t[2] / 2 * s(math.sin(f), pot) * q))
    for i in range(n): F += [(i * 2 * n + k, i * 2 * n + (k + 1) % (2 * n), (i + 1) * 2 * n + (k + 1) % (2 * n), (i + 1) * 2 * n + k) for k in range(2 * n)]
    return mueve(objeto(V, F, m, 0, 60), c, r)
def hoja(puntos, alto, tex, dorso, grueso=.06, uv0=0.0, uv1=1.0):
    """Papel: una tira de puntos x,y vista de arriba, con un dibujo de cada lado."""
    n = len(puntos); L = [0.0]
    for i in range(1, n): L.append(L[-1] + math.dist(puntos[i], puntos[i - 1]))
    for lado, t in ((-1, tex), (1, dorso)):
        V = [(x, y + lado * grueso / 2, z) for x, y in puntos for z in (0, alto)]; F = [(2 * i, 2 * i + 2, 2 * i + 3, 2 * i + 1) if lado < 0 else (2 * i, 2 * i + 1, 2 * i + 3, 2 * i + 2) for i in range(n - 1)]
        me = bpy.data.meshes.new('h'); me.from_pydata(V, [], F); u = me.uv_layers.new(name='UVMap')
        for li, l in enumerate(me.loops): i, a = divmod(l.vertex_index, 2); k = L[i] / L[-1]; u.data[li].uv = (k if lado < 0 else 1 - k, a)
        me.materials.append(mat(t)); o = bpy.data.objects.new('h', me); bpy.context.collection.objects.link(o); P.append(o)
def cartel(c, t, tex, cara='frente'):
    """Un dibujo apoyado en una cara: frente (-y), atras, arriba, abajo."""
    x, z = t[0] / 2, t[1] / 2; V = {'frente': [(-x, 0, -z), (x, 0, -z), (x, 0, z), (-x, 0, z)], 'atras': [(x, 0, -z), (-x, 0, -z), (-x, 0, z), (x, 0, z)], 'arriba': [(-x, -z, 0), (x, -z, 0), (x, z, 0), (-x, z, 0)], 'abajo': [(-x, z, 0), (x, z, 0), (x, -z, 0), (-x, -z, 0)]}[cara]
    me = bpy.data.meshes.new('c'); me.from_pydata([tuple(Vector(v) + Vector(c)) for v in V], [], [(0, 1, 2, 3)]); u = me.uv_layers.new(name='UVMap')
    for i, q in enumerate([(0, 0), (1, 0), (1, 1), (0, 1)]): u.data[i].uv = q
    me.materials.append(mat(tex)); o = bpy.data.objects.new('c', me); bpy.context.collection.objects.link(o); P.append(o); return o

# ---------- dibujos ----------
CHICA = {}
def letra(alto): return ImageFont.truetype(LETRA, alto)
def dibujo(n, t, fondo, que): i = Image.new('RGB', t, fondo); d = ImageDraw.Draw(i); d.fontmode = '1'; que(d, i); i.save(os.path.join(TMP, n + '.png')); return n + '.png'
def rotulo(d, c, s, alto, col): d.text(c, s, font=letra(alto), fill=col, anchor='mm')

# ---------- los objetos ----------
def llave(x, z, giro, largo, m, cabeza='redonda', y=0.0):
    n = len(P); f = arco(0, 0, 1.15, 25, 335, 14) if cabeza == 'redonda' else [(1.0, .5), (.8, 1.1), (-.8, 1.1), (-1.1, .6), (-1.1, -.6), (-.8, -1.1), (.8, -1.1), (1.0, -.5)]
    lamina(f, .22, m, .05); lamina([(.9, -.34), (largo, -.34), (largo + .3, 0), (largo, .34), (.9, .34)], .2, m, .04)
    for i, h in enumerate((.42, .25, .5, .3)): lamina([(largo - .35 - i * .55, -.3), (largo - .35 - i * .55, -.3 - h), (largo - .65 - i * .55, -.3 - h), (largo - .75 - i * .55, -.3)], .2, m, 0)
    cil((-.35, -.13, 0), (-.35, .13, 0), .42, 'hueco', 14)
    for o in P[n:]: mueve(o, (.35, 0, 0)); mueve(o, (x, y, z), (0, giro, 0))
def llaves():
    aro((0, 0, 0), 1.9, .13, 'cromo'); llave(-.6, -1.8, 112, 4.4, 'laton', y=-.18); llave(.7, -1.75, 66, 4.0, 'cromo', 'cuadrada', y=.16)
    t = dibujo('siete', (24, 32), (150, 40, 34), lambda d, i: (d.rectangle((1, 1, 22, 30), outline=(214, 120, 90)), rotulo(d, (12, 16), '7B', 15, (246, 230, 200))))
    lamina([(-1.05, 1.6), (1.05, 1.6), (1.05, 4.5), (.6, 5.0), (-.6, 5.0), (-1.05, 4.5)], .34, 'rojo', .09); cartel((0, -.18, 2.95), (1.8, 2.5), t); cartel((0, .18, 2.95), (1.8, 2.5), t, 'atras')
def manojo():
    aro((0, 0, 0), 2.7, .17, 'hierro')
    for i, (g, l, m, c) in enumerate(((150, 4.2, 'laton', 'redonda'), (126, 5.0, 'hierro', 'cuadrada'), (104, 4.4, 'cromo', 'redonda'), (82, 5.2, 'laton', 'cuadrada'), (58, 4.3, 'cobre', 'redonda'), (32, 4.6, 'cromo', 'cuadrada'))): a = math.radians(-g); llave(math.cos(a) * 2.6, math.sin(a) * 2.6, g, l, m, c, (i % 3 - 1) * .3)
    t = dibujo('servicio', (48, 22), (214, 200, 168), lambda d, i: (d.rectangle((1, 1, 46, 20), outline=(120, 96, 70)), rotulo(d, (24, 11), 'SERVICIO', 11, (60, 40, 40))))
    lamina([(-2.4, 2.9), (2.4, 2.9), (2.4, 4.6), (1.9, 5.1), (-1.9, 5.1), (-2.4, 4.6)], .2, 'crema', .05); cartel((0, -.115, 3.9), (4.2, 1.8), t); cartel((0, .115, 3.9), (4.2, 1.8), t, 'atras')
def linterna():
    torno([(0, 1.45), (.2, 1.7), (1.5, 1.7), (1.7, 1.55)], 'negro'); torno([(1.7, 1.6), (12.5, 1.6)], 'rojo'); torno([(12.5, 1.72), (13.2, 1.72), (14.0, 1.9), (16.0, 2.75), (18.2, 2.8), (18.4, 2.7)], 'negro'); torno([(18.25, 2.72), (18.75, 2.72), (18.85, 2.6), (18.85, 2.3), (18.45, 2.25), (18.45, 0)], 'cromo'); torno([(18.5, 2.22), (18.58, 0)], 'luz')
    for x in (3, 4, 5, 6, 7): torno([(x, 1.6), (x + .1, 1.72), (x + .5, 1.72), (x + .6, 1.6)], 'rojo_osc')
    caja((10.2, 0, 1.7), (2.6, 1.1, .5), 'negro', .15); caja((10.6, 0, 2.05), (1.0, .8, .4), 'amarillo', .12); aro((-.5, 0, 0), .7, .11, 'cromo'); [torno([(x, 1.63), (x + .25, 1.63)], 'amarillo') for x in (12.0,)]
def pilas():
    for x, g, y in ((-1.0, 0, 0), (1.0, 8, .35)):
        n = len(P); torno([(0, .60), (.05, .66), (.35, .7)], 'cromo', eje='z'); torno([(.35, .71), (3.5, .71)], 'verde', eje='z'); torno([(3.5, .71), (4.7, .71)], 'crema', eje='z'); torno([(4.7, .7), (4.95, .66), (5.0, .3), (5.35, .28), (5.4, 0)], 'cromo', eje='z'); torno([(3.42, .72), (3.55, .72)], 'laton', eje='z')
        caja((0, -.7, 4.2), (.5, .06, .13), 'rojo', 0); caja((0, -.7, 4.2), (.13, .06, .5), 'rojo', 0); caja((0, -.7, .9), (.5, .06, .13), 'crema', 0)
        for o in P[n:]: mueve(o, (x, y, 0), (0, g, 0))
def cruz(y, z, e, atras=False): s = 1 if atras else -1; caja((0, y + s * .02, z), (e, .1, e * .32), 'rojo', .02); caja((0, y + s * .02, z), (e * .32, .1, e), 'rojo', .02)
def botiquin():
    caja((0, 0, 6), (20, 7, 12), 'blanco', 1.1, pasos=4); caja((0, 0, 8.6), (20.3, 7.3, .35), 'gris', .1); cruz(-3.55, 4.6, 5.2); cruz(3.55, 4.6, 5.2, True)
    tubo([(-3.6, 0, 11.7), (-3.6, 0, 13.2), (-3.0, 0, 14.0), (3.0, 0, 14.0), (3.6, 0, 13.2), (3.6, 0, 11.7)], .55, 'rojo'); [caja((x, -3.75, 8.6), (1.8, .5, 2.4), 'cromo', .15) for x in (-6.6, 6.6)]; [caja((x, 3.7, 8.6), (2.4, .3, 1.3), 'gris', .1) for x in (-6, 6)]
    caja((0, 0, -.1), (17, 5, .4), 'gris', .1)
def pistola():
    lamina([(-.6, 8.1), (-.4, 10.5), (.2, 10.9), (17.9, 10.9), (18.6, 10.5), (18.6, 8.6), (18.3, 8.1)], 2.5, 'pavon', .28, 3); lamina([(.6, 8.2), (18.0, 8.2), (17.8, 7.2), (15.8, 6.7), (9.5, 6.5), (4.6, 6.4), (.4, 6.9), (-1.6, 8.0), (-1.4, 8.3)], 2.2, 'acero', .2)
    lamina([(.6, 7.2), (5.2, 6.9), (4.6, 4.5), (3.6, 1.0), (3.0, -1.6), (-2.0, -1.4), (-1.6, .6), (-.4, 4.0), (-.6, 6.2)], 2.3, 'acero', .35, 3)
    for y in (-1.25, 1.25): lamina([(.8, 5.9), (4.2, 5.7), (3.0, .6), (2.5, -1.0), (-1.3, -.9), (-1.0, .6), (.4, 4.4)], (y - .25, y + .25), 'madera_osc', .18, 3); [cil((1.6 + k * .5, y * 1.05, 4.9 - (1 - k) * 4.6), (1.6 + k * .5, y * 1.22, 4.9 - (1 - k) * 4.6), .28, 'cromo', 10) for k in (0, 1)]
    for y in (-1.5, 1.5): [caja((.9 - k * .42, y, 3.2 - k * .95), (3.0, .1, .16), 'madera', 0, (0, 14, 0)) for k in range(4)]
    lamina([(3.2, -1.6), (3.4, -2.2), (-2.2, -2.0), (-2.1, -1.4)], 2.2, 'negro', .12)
    tubo([(4.9, 0, 6.6), (5.1, 0, 4.7), (5.8, 0, 4.0), (8.0, 0, 3.9), (9.0, 0, 4.6), (9.3, 0, 6.6)], lambda t: (.2, .5), 'acero'); tubo([(7.0, 0, 6.7), (6.7, 0, 5.8), (6.9, 0, 4.8)], lambda t: (.2, .38), 'cromo')
    cil((18.5, 0, 9.6), (18.75, 0, 9.6), .85, 'cromo'); cil((18.6, 0, 9.6), (18.8, 0, 9.6), .5, 'hueco'); cil((18.4, 0, 8.6), (18.7, 0, 8.6), .35, 'acero')
    [caja((.9 + i * .55, 0, 9.5), (.22, 2.62, 2.0), 'negro', 0, (0, 12, 0)) for i in range(6)]; caja((9.8, -1.0, 10.3), (3.6, .7, 1.0), 'hueco', .05); caja((9.8, -.95, 10.2), (3.3, .7, .7), 'laton', .1)
    caja((17.2, 0, 11.2), (.9, .4, .6), 'negro', .08); caja((.6, 0, 11.2), (.8, 1.7, .6), 'negro', .08); lamina([(-1.7, 8.5), (-2.4, 9.6), (-2.1, 10.4), (-1.5, 10.2), (-.5, 9.0), (-.6, 8.2)], .7, 'acero', .12)
    caja((2.3, -1.25, 7.6), (2.0, .4, .6), 'cromo', .1); cil((6.6, -1.3, 7.4), (6.6, 1.3, 7.4), .3, 'cromo'); caja((8.6, -1.2, 7.7), (2.4, .3, .5), 'negro', .08); cil((5.4, -1.3, 5.9), (5.4, -1.0, 5.9), .4, 'cromo')
def revolver():
    cil((8, 0, 9.4), (18.5, 0, 9.4), .95, 'cromo', 24); cil((18.4, 0, 9.4), (18.6, 0, 9.4), .55, 'hueco'); lamina([(8, 10.2), (18.2, 10.2), (18.2, 10.5), (8, 10.7)], .7, 'cromo', .06); cil((9, 0, 7.7), (15.6, 0, 7.7), .42, 'cromo'); lamina([(8, 8.8), (16.2, 8.8), (15.6, 7.5), (8, 7.3)], .5, 'cromo', .08); lamina([(16.6, 10.5), (17.9, 10.5), (17.7, 11.4)], .3, 'cromo', .04)
    lamina([(1.6, 11.0), (8.6, 10.9), (8.6, 6.4), (7.4, 5.7), (1.6, 5.7), (.6, 4.6), (-.8, 5.4), (-1.2, 7.6), (.2, 9.8)], 1.5, 'cromo', .25); caja((4.8, 0, 8.5), (4.7, 1.9, 4.0), 'hueco', 0)
    torno([(2.55, 1.7), (2.7, 1.95), (6.7, 1.95), (7.0, 1.75)], 'gris_claro', 36); mueve(P[-1], (0, 0, 8.5))
    for k in range(6): a = math.tau * k / 6; cil((6.6, math.cos(a) * 1.18, 8.5 + math.sin(a) * 1.18), (7.03, math.cos(a) * 1.18, 8.5 + math.sin(a) * 1.18), .45, 'hueco', 12); b = a + math.tau / 12; cil((4.1, math.cos(b) * 2.15, 8.5 + math.sin(b) * 2.15), (7.1, math.cos(b) * 2.05, 8.5 + math.sin(b) * 2.05), .42, 'acero', 10)
    lamina([(.8, 6.4), (1.0, 4.6), (.2, 2.6), (.6, -.6), (.2, -1.8), (-3.6, -1.9), (-4.2, -.6), (-3.2, 2.6), (-2.2, 5.2), (-1.4, 7.4)], 2.1, 'madera', .55, 4); cil((-1.6, -1.12, 2.4), (-1.6, 1.12, 2.4), .4, 'laton')
    tubo([(1.4, 0, 5.9), (1.5, 0, 3.8), (2.4, 0, 2.9), (4.6, 0, 2.9), (5.6, 0, 3.8), (5.9, 0, 5.9)], lambda t: (.2, .42), 'cromo'); tubo([(3.7, 0, 5.8), (3.2, 0, 4.8), (3.6, 0, 3.7)], lambda t: (.22, .34), 'cromo')
    lamina([(-.4, 9.2), (-1.8, 10.6), (-2.7, 10.7), (-2.6, 11.3), (-1.2, 11.5), (.6, 10.2)], .6, 'gris', .1)
def bala(p, r, alto, giro=(0, 0, 0)): n = len(P); torno([(0, r * 1.06), (.12, r * 1.06), (.14, r * .85), (.28, r), (alto * .66, r)], 'laton', 14, 'z'); torno([(alto * .66, r * .94), (alto * .82, r * .85), (alto * .95, r * .5), (alto, 0)], 'cobre', 14, 'z'); [mueve(o, p, giro) for o in P[n:]]
def balas9():
    lamina([(0, 0), (4.6, -.7), (6.6, 10.6), (6.0, 11.0), (2.4, 11.4), (1.9, 11.0)], 2.1, 'acero', .22, 3); lamina([(-.4, -.7), (5.0, -1.5), (5.1, -.7), (-.3, .1)], 2.5, 'negro', .14)
    for i in range(5): cil((2.6 + i * .33, -1.12, 2.1 + i * 1.7), (2.6 + i * .33, 1.12, 2.1 + i * 1.7), .3, 'laton', 12)
    n = len(P); bala((0, 0, 0), .55, 3.4); bala((9.2, -.4, -1.2), .55, 3.2); bala((11.2, .5, -1.2), .55, 3.2); [mueve(o, (2.4, 0, 11.6), (0, 82, 0)) for o in P[n:n + 2]]
def balas38():
    t = dibujo('caja38', (64, 34), (70, 88, 128), lambda d, i: (d.rectangle((0, 22, 63, 33), fill=(214, 200, 168)), rotulo(d, (20, 11), '.38', 17, (240, 224, 180)), rotulo(d, (46, 28), '18 BALAS', 9, (60, 50, 60)), d.rectangle((38, 4, 60, 6), fill=(196, 60, 46)), d.rectangle((38, 9, 60, 11), fill=(196, 60, 46))))
    for c, s in (((0, -2.5, 1.8), (9, .2, 3.6)), ((0, 2.5, 1.8), (9, .2, 3.6)), ((-4.4, 0, 1.8), (.2, 5, 3.6)), ((4.4, 0, 1.8), (.2, 5, 3.6)), ((0, 0, .1), (9, 5, .2))): caja(c, s, 'crema', .02)
    cartel((0, -2.62, 1.8), (8.9, 3.5), t); cartel((0, 2.62, 1.8), (8.9, 3.5), t, 'atras'); caja((0, 3.7, 4.5), (8.9, .2, 3.0), 'crema', .02, (-52, 0, 0)); caja((0, 0, 1.6), (8.6, 4.8, 2.4), 'carton', 0)
    [bala((-3.5 + i * 1.4, -1.5 + k * 1.5, 1.2), .52, 3.2) for i in range(6) for k in range(3) if (i, k) != (4, 0)]; bala((6.4, -1.8, .55), .52, 3.2, (0, 90, 35))
def cartucho(p, giro=(0, 0, 0)): n = len(P); torno([(0, 1.15), (.15, 1.2), (.2, 1.02), (1.6, 1.02)], 'laton', 20, 'z'); torno([(1.6, 1.0), (6.2, 1.0), (6.45, .9), (6.45, .6), (6.2, .3), (6.2, 0)], 'rojo', 20, 'z'); torno([(-.02, .4), (.02, .4)], 'cobre', 12, 'z'); [caja((math.cos(math.tau * k / 6) * .5, math.sin(math.tau * k / 6) * .5, 6.42), (.6, .06, .1), 'rojo_osc', 0, (0, 0, 60 * k)) for k in range(6)]; [mueve(o, p, giro) for o in P[n:]]
def cartuchos():
    cartucho((-2.4, .4, 0)); cartucho((.1, 1.0, 0)); cartucho((2.5, .2, 0)); cartucho((-3.4, -2.6, 1.1), (0, 90, 12))
def escopeta():
    for y in (-1.15, 1.15): cil((18, y, 6.2), (78, y, 6.2), 1.08, 'pavon', 20, .98); cil((77.9, y, 6.2), (78.15, y, 6.2), .72, 'hueco', 14)
    lamina([(18, 7.2), (78, 7.0), (78, 6.6), (18, 6.7)], .8, 'pavon', .05); cil((76.6, 0, 7.1), (76.6, 0, 7.7), .28, 'laton', 10)
    lamina([(8.4, 3.2), (18.6, 3.4), (19, 7.6), (15, 8.1), (10.4, 7.6), (8.2, 6.2)], 4.4, 'hierro', .5, 3); [caja((13.4, y, 5.4), (6.4, .1, 2.4), 'gris', .04) for y in (-2.22, 2.22)]; [cil((x, -2.35, z), (x, 2.35, z), .38, 'cromo', 12) for x, z in ((10.6, 4.2), (16.6, 6.4))]
    lamina([(20, 5.6), (40, 5.5), (40.6, 4.8), (38, 3.6), (21, 3.0), (20, 3.4)], 4.0, 'madera', .8, 4); [caja((30, y, 4.5), (9, .1, .14), 'madera_osc', 0) for y in (-2.02, 2.02)]
    lamina([(8.8, 6.9), (4, 6.0), (-4, 4.6), (-26, 4.0), (-28, 2.8), (-28.6, -6.6), (-26.6, -7.6), (-9, -.6), (-2, 1.6), (3, 1.6), (8.8, 3.0)], 3.6, 'madera', 1.1, 4); lamina([(-28, 3.4), (-29.2, 3.2), (-29.8, -6.6), (-28.4, -7.2)], 3.5, 'negro', .4)
    [caja((x, y, 3.8 + (x - 1) * .13), (.22, .12, 2.6), 'madera_osc', 0, (0, g, 0)) for y in (-1.83, 1.83) for x in (-1, .2, 1.4, 2.6, 3.8) for g in (35, -35)]
    tubo([(4, 0, 2.4), (6.5, 0, .4), (10, 0, -.2), (13.4, 0, .4), (15.4, 0, 3.2)], lambda t: (.24, .62), 'hierro'); [tubo([(x, y, 3.2), (x - .5, y, 2.0), (x - .1, y, .9)], .26, 'cromo') for x, y in ((11.6, -.4), (9.4, .4))]
    [lamina([(8.8, 7.2), (6.8, 8.8), (6.0, 8.7), (6.2, 9.7), (8.4, 10.1), (10.6, 7.8)], (y - .4, y + .4), 'acero', .14) for y in (-1.2, 1.2)]; caja((6.4, 0, 6.9), (3.2, .8, .5), 'cromo', .15, (0, -8, 0)); aro((-22, 0, -6.6), .8, .16, 'hierro'); aro((44, 0, 3.9), .8, .16, 'hierro')
def barreta():
    l = [(x, 0, 0) for x in (0, 1.5, 3, 5, 8, 14, 24, 36, 46)] + [(46 + math.sin(math.radians(a)) * 5, 0, 5 - math.cos(math.radians(a)) * 5) for a in range(15, 196, 15)]; l += [(l[-1][0] - 2.2, 0, l[-1][2] - .8), (l[-1][0] - 3.8, 0, l[-1][2] - 2.2)]
    def r(t): return (.3 + min(1, t * 9) * .85, 1.75 - min(1, t * 9) * .6) if t < .12 else (1.15, 1.15) if t < .86 else (1.15 - (t - .86) / .14 * .85, 1.15 + (t - .86) / .14 * .75)
    tubo(l, r, 'acero', 6); alisa(P[-1], 20); z = l[-1]; lamina([(z[0] - .7, z[2] - .8), (z[0] + 1.7, z[2] + .3), (z[0] + 1.3, z[2] + 1.0), (z[0] - .9, z[2] + .4)], .55, 'hueco', 0); tubo([(26, 0, 0), (42, 0, 0)], 1.32, 'rojo', 6); alisa(P[-1], 20)
    [tubo([(x, 0, 0), (x + .5, 0, 0)], 1.45, 'rojo_osc', 6) for x in (26, 41.5)]
def cinta():
    torno([(-1.2, 3.8), (-1.2, 5.1), (1.2, 5.1), (1.2, 3.8), (-1.2, 3.8)], 'gris_claro', 48, 'y'); torno([(-1.22, 3.45), (-1.22, 3.85), (1.22, 3.85), (1.22, 3.45), (-1.22, 3.45)], 'carton', 40, 'y'); [torno([(-1.23, r), (-1.23, r + .06), (1.23, r + .06), (1.23, r), (-1.23, r)], 'gris', 48, 'y') for r in (4.2, 4.7)]
    a = [(math.cos(math.radians(g)) * 5.13, math.sin(math.radians(g)) * 5.13) for g in (100, 90, 78)] + [(2.6, 5.0), (4.2, 5.3), (5.6, 5.0)]; V = [(x, y, z) for x, z in a for y in (-1.2, 1.2)]; objeto(V, [(2 * i, 2 * i + 1, 2 * i + 3, 2 * i + 2) for i in range(len(a) - 1)], 'gris_claro'); objeto([(x, y, z + .05) for x, y, z in V], [(2 * i, 2 * i + 2, 2 * i + 3, 2 * i + 1) for i in range(len(a) - 1)], 'gris')
def foto():
    def frente(d, i):
        w, h = i.size
        for y in range(h): k = y / h; d.line((0, y, w, y), fill=(int(120 + 110 * k), int(168 + 40 * k), int(206 - 30 * k)))
        d.polygon([(4, 40), (22, 26), (36, 33), (52, 20), (70, 31), (84, 24), (100, 40)], fill=(126, 138, 168)); d.polygon([(48, 22), (52, 20), (57, 23), (52, 25)], fill=(232, 236, 244)); d.polygon([(0, 50), (30, 38), (66, 34), (104, 44), (104, 72), (0, 72)], fill=(112, 104, 66)); d.polygon([(0, 60), (50, 50), (104, 58), (104, 72), (0, 72)], fill=(142, 122, 78))
        d.polygon([(66, 40), (70, 26), (88, 26), (92, 41)], fill=(108, 98, 92)); d.polygon([(72, 26), (75, 18), (84, 18), (87, 26)], fill=(128, 116, 106)); d.line((79, 18, 79, 9), fill=(74, 88, 82), width=2); d.polygon([(79, 10), (71, 5), (76, 12)], fill=(74, 88, 82)); d.polygon([(80, 10), (88, 5), (83, 12)], fill=(74, 88, 82)); d.rectangle((70, 28, 88, 30), fill=(84, 92, 84))
        for x, pelo, ropa, piel, alto in ((30, (58, 36, 28), (168, 48, 62), (188, 132, 98), 36), (44, (44, 30, 26), (58, 92, 140), (180, 124, 92), 32)):
            d.rectangle((x - 5, alto + 10, x + 5, alto + 26), fill=ropa); d.rectangle((x - 5, alto + 26, x - 1, 71), fill=(52, 56, 74)); d.rectangle((x + 1, alto + 26, x + 5, 71), fill=(46, 50, 68)); d.ellipse((x - 4, alto, x + 4, alto + 10), fill=piel); d.pieslice((x - 5, alto - 2, x + 5, alto + 9), 180, 360, fill=pelo); d.point([(x - 2, alto + 5), (x + 2, alto + 5)], fill=(40, 26, 24)); d.line((x - 1, alto + 8, x + 1, alto + 8), fill=(140, 60, 56))
        d.line((25, 34, 24, 48), fill=(58, 36, 28), width=2); d.line((35, 49, 40, 46), fill=(180, 124, 92), width=2)
        for k in range(3): d.rectangle((k, k, w - 1 - k, h - 1 - k), outline=(238, 232, 216))
    def dorso(d, i): d.rectangle((0, 0, 103, 71), outline=(206, 192, 160)); rotulo(d, (52, 18), 'CERRO DE LA GLORIA', 14, (54, 66, 124)); rotulo(d, (52, 36), 'CUANDO QUIERAS', 13, (54, 66, 124)); rotulo(d, (52, 51), 'VOLVEMOS.', 13, (54, 66, 124)); d.line((26, 62, 76, 60), fill=(54, 66, 124)); d.rectangle((3, 3, 14, 8), fill=(222, 196, 120)); d.rectangle((90, 3, 101, 8), fill=(222, 196, 120))
    a = dibujo('foto', (104, 72), (0, 0, 0), frente); b = dibujo('foto-dorso', (104, 72), (226, 216, 190), dorso); hoja([(-7.5 + k * 1.5, .35 * math.sin(k / 10 * math.pi)) for k in range(11)], 10.4, a, b, .1)
    for k in range(10):
        for z in (0, 10.4): x = -7.5 + k * 1.5; y = [.35 * math.sin((k + q) / 10 * math.pi) for q in (0, 1)]; objeto([(x, y[0] - .05, z), (x + 1.5, y[1] - .05, z), (x + 1.5, y[1] + .05, z), (x, y[0] + .05, z)], [(0, 1, 2, 3)], 'blanco')
def _plano(nombre, titulo, tierra, camino, tapa, avion=False):
    import random
    def frente(d, i):
        az = random.Random(4); w, h = i.size
        for k in range(9): y = 6 + k * 12; d.line([(x, y + math.sin(x * .07 + k) * 4) for x in range(0, w, 4)], fill=tuple(int(c * .93) for c in tierra))
        d.polygon([(0, 0), (34, 0), (26, 30), (36, 60), (22, 112), (0, 112)], fill=(196, 168, 128)); [d.polygon([(x, y + 7), (x + 4, y), (x + 8, y + 7)], fill=(150, 124, 98)) for x, y in ((4, 12), (14, 26), (5, 44), (16, 62), (6, 80), (12, 96))]
        d.line([(30, 20), (62, 30), (96, 26), (160, 40)], fill=(94, 150, 190), width=2); d.line([(24, 84), (70, 74), (110, 86), (160, 78)], fill=(94, 150, 190), width=2)
        for _ in range(26): x, y = az.randint(44, 140), az.randint(8, 98); d.rectangle((x, y, x + az.randint(4, 9), y + az.randint(3, 6)), fill=az.choice([(168, 188, 120), (188, 196, 130), (150, 176, 112)]))
        r = [(118, 0), (112, 22), (104, 44), (98, 66), (92, 90), (88, 112)]; d.line(r, fill=(150, 130, 110), width=3)
        if avion:
            [d.ellipse((x - 9, y - 9, x + 9, y + 9), outline=(150, 60, 120)) for x, y in ((62, 32), (100, 60), (86, 92))]; [d.line((x - 5, y + 2, x + 5, y - 2), fill=(150, 60, 120), width=2) for x, y in ((62, 32), (100, 60), (86, 92))]; d.line((62, 32, 100, 60, 86, 92), fill=(60, 80, 150))
        else: d.line([(62, 30), (84, 38), (104, 44), (98, 66), (92, 88)], fill=(206, 40, 34), width=3); d.ellipse((87, 83, 97, 93), outline=(206, 40, 34), width=2)
        for x, y, s in ((52, 24, 'TUPUNGATO'), (72, 98, 'TUNUYÁN')): d.text((x, y - 12), s, font=letra(9), fill=(50, 40, 50))
    def dorso(d, i): d.rectangle((0, 0, 39, 111), fill=tapa); rotulo(d, (20, 26), titulo[0], 13, (246, 236, 210)); rotulo(d, (20, 44), titulo[1], 13, (246, 236, 210)); d.polygon([(4, 96), (14, 72), (20, 82), (28, 66), (37, 96)], fill=(236, 226, 200)); [d.line((k * 40, 0, k * 40, 111), fill=(196, 184, 156)) for k in (1, 2, 3)]; [d.line((48, y, 48 + (y * 37) % 60 + 40, y), fill=(176, 164, 140)) for y in range(14, 100, 8)]
    a = dibujo(nombre, (160, 112), tierra, frente); b = dibujo(nombre + '-dorso', (160, 112), (226, 216, 190), dorso); hoja([(-9.2, 1.3), (-4.7, -1.3), (0, 1.3), (4.7, -1.3), (9.2, 1.3)], 14, a, b, .1)
def mapa(): _plano('mapa', ('VALLE', 'DE UCO'), (222, 214, 170), 0, (66, 112, 84))
def carta(): _plano('carta', ('CARTA', 'DE VUELO'), (206, 220, 214), 0, (54, 84, 138), True)
def mochila():
    """La roll top de lona encerada, como la que lleva puesta (herramientas/mochila.py): la boca enrollada, dos correas al costado y la bolsa de dormir atada abajo."""
    lamina([(-14, 1), (-15, 6), (-13.6, 24), (-12.2, 33), (12.2, 33), (13.6, 24), (15, 6), (14, 1)], 15, 'mochila', 2.4, 4); blando((0, 0, 2.6), (30.4, 17, 7), 'correa', 5, 16); lamina([(-12.4, 32), (-13.4, 37.5), (13.4, 37.5), (12.4, 32)], 9.5, 'mochila_clara', 1.0, 3)
    torno([(-16.4, 0), (-16.4, 3.0), (-15.8, 3.7), (15.8, 3.7), (16.4, 3.0), (16.4, 0)], 'mochila_clara', 28); mueve(P[-1], (0, -.4, 39.4)); [(torno([(s * 16.42, r), (s * 16.5, r + .45)], 'mochila', 24), mueve(P[-1], (0, -.4, 39.4))) for s in (-1, 1) for r in (.8, 2.1)]
    [caja((0, -7.0 + k * -.05, 33.4), (24, .5, .5), 'correa', .1) for k in (0,)]; caja((0, -8.0, 30), (3.0, .6, 13), 'correa', .15, (-6, 0, 0)); caja((0, -8.9, 27.4), (4.4, .6, 3.4), 'fierro', .3); caja((0, -9.1, 27.4), (2.6, .5, 1.9), 'correa', .05); torno([(-1.5, 4.0), (1.5, 4.0)], 'correa', 28); mueve(P[-1], (0, -.4, 39.4))
    for s in (-1, 1): torno([(-1.0, 4.0), (1.0, 4.0)], 'correa', 28); mueve(P[-1], (s * 14.4, -.4, 39.4)); caja((s * 14.9, -.4, 27), (.6, 2.4, 20), 'correa', .15, (0, s * -4, 0)); caja((s * 15.4, -.4, 26), (.7, 3.4, 2.8), 'fierro', .25)
    blando((0, -8.8, 12), (20, 6.5, 13), 'mochila_clara', 6, 18, arruga=.006); blando((0, -9.2, 17.6), (21.2, 7.2, 4.6), 'mochila', 6, 16); caja((0, -12.7, 15.6), (2.2, .6, 5), 'correa', .15); caja((0, -13.0, 14.0), (3.0, .5, 2.4), 'fierro', .3)
    torno([(-17, 0), (-17, 3.9), (-16.4, 4.6), (16.4, 4.6), (17, 3.9), (17, 0)], 'manta', 28); mueve(P[-1], (0, -1.0, -5.0)); [(torno([(s * 17.05, r), (s * 17.12, r + .5)], 'manta_osc', 24), mueve(P[-1], (0, -1.0, -5.0))) for s in (-1, 1) for r in (.9, 2.4)]
    for x in (-8.5, 8.5): torno([(x - .8, 4.85), (x + .8, 4.85)], 'correa', 28); mueve(P[-1], (0, -1.0, -5.0)); caja((x, -6.1, -4), (2.4, .5, 2), 'fierro', .2)
    [tubo([(s * 6, 7.0, 32), (s * 7.5, 11, 29), (s * 8.5, 12.5, 21), (s * 9.5, 11, 11), (s * 11, 7.0, 4)], lambda t: (.6, 1.9), 'correa', 10) for s in (-1, 1)]; tubo([(-3, 5, 36), (-2.4, 8, 38.4), (2.4, 8, 38.4), (3, 5, 36)], .6, 'correa')
def fal():
    cil((40, 0, 8.4), (82, 0, 8.4), .95, 'pavon', 18); cil((82, 0, 8.4), (90, 0, 8.4), 1.25, 'acero', 18); cil((89.9, 0, 8.4), (90.2, 0, 8.4), .6, 'hueco', 12); [caja((84 + i * 1.6, 0, 8.4), (.6, 2.7, .7), 'hueco', 0) for i in range(4)]; cil((40, 0, 10.6), (70, 0, 10.6), .72, 'pavon', 14); caja((70.4, 0, 9.8), (2.4, 1.8, 3.4), 'acero', .3); lamina([(76, 9.2), (79, 9.2), (78.2, 13.0), (77.2, 13.0)], .9, 'pavon', .12); aro((77.7, 0, 13.2), 1.1, .2, 'pavon', 'x')
    lamina([(39, 5.6), (66, 6.4), (67, 7.4), (67, 10.6), (65.6, 11.2), (39, 11.2)], 4.2, 'madera_osc', .7, 4); [caja((44 + i * 4.4, y, 9.4), (2.4, .12, .8), 'hueco', 0) for i in range(5) for y in (-2.12, 2.12)]
    lamina([(12, 5.4), (39.4, 5.4), (39.4, 11.2), (36, 11.9), (13.6, 11.9), (11.4, 10.4)], 3.8, 'pavon', .3, 3); caja((26, -1.95, 9.9), (8.6, .2, 1.5), 'hueco', 0); caja((25, -2.0, 9.9), (6.6, .24, 1.0), 'gris', .05); cil((33, 1.8, 9.9), (33, 3.6, 9.9), .6, 'acero', 12); lamina([(14.6, 11.8), (17.6, 11.8), (17.0, 14.0), (15.2, 14.0)], 1.8, 'acero', .2); [cil((x, -2.05, z), (x, 2.05, z), .4, 'acero', 10) for x, z in ((14, 7), (37.4, 6.8), (20, 7.2))]
    lamina([(26.2, 5.8), (34.2, 5.8), (36.8, -5.6), (35.8, -6.6), (29.4, -8.0), (28.6, -7.4)], 2.7, 'acero', .25, 3); [lamina([(28.0 + k * 2.6, 4.6), (28.7 + k * 2.6, 4.6), (30.6 + k * 2.6, -5.8 + k * .5), (29.9 + k * 2.6, -5.8 + k * .5)], 2.95, 'pavon', 0) for k in range(3)]
    lamina([(12.6, 5.8), (17.6, 5.6), (14.6, -4.2), (10.0, -3.2)], 3.0, 'negro', .7, 4); tubo([(17.4, 0, 5.4), (18.0, 0, 3.2), (20.4, 0, 2.6), (23.6, 0, 3.2), (24.4, 0, 5.4)], lambda t: (.2, .5), 'acero'); tubo([(20.4, 0, 5.4), (19.9, 0, 4.4), (20.3, 0, 3.4)], lambda t: (.2, .36), 'acero')
    lamina([(12, 11.0), (4, 10.2), (-18, 8.8), (-18.8, 7.6), (-18.8, -3.0), (-17.2, -3.8), (-2, 2.2), (7, 4.6), (12, 5.6)], 3.4, 'madera_osc', .9, 4); lamina([(-18.5, 8.9), (-20.2, 8.6), (-20.2, -3.6), (-18.0, -3.8)], 3.5, 'negro', .4)
    tubo([(48, 0, 5.8), (44, -.8, -1.6), (28, -1.6, -10.4), (8, -1.0, -9.0), (-6, 0, -3.6), (-11, 0, -1.2)], lambda t: (.18, .9), 'oliva', 8)
def balas_fal():
    lamina([(0, 0), (8.6, -.8), (11.0, 12.0), (9.8, 12.8), (2.6, 13.6), (1.6, 12.8)], 2.6, 'acero', .25, 3); [lamina([(1.8 + k * 2.5, 1.2 - k * .2), (2.6 + k * 2.5, 1.2 - k * .2), (4.4 + k * 2.5, 11.6 - k * .3), (3.6 + k * 2.5, 11.6 - k * .3)], 2.9, 'pavon', 0) for k in range(3)]; lamina([(-.5, -.8), (9.0, -1.8), (9.2, -.8), (-.3, .2)], 3.0, 'pavon', .15)
    def tiro(p, g): n = len(P); torno([(0, .62), (.2, .62), (.24, .5), (.4, .6), (4.4, .56), (4.9, .42), (5.4, .42)], 'laton', 16, 'z'); torno([(5.4, .4), (6.4, .34), (7.3, .16), (7.6, 0)], 'cobre', 16, 'z'); [mueve(o, p, g) for o in P[n:]]
    tiro((2.9, 0, 13.6), (0, 84, 0)); tiro((13.6, -.5, -1.6), (0, 0, 0)); tiro((15.6, .5, -1.6), (0, 0, 0)); tiro((12.6, -2.6, -1.0), (0, 90, 20))
def gasas():
    for k in range(4): blando((.3 * (-1) ** k, 0, k * 1.5), (9, 9, 1.7), 'gasa', 7, 14, (0, 0, 4 * (-1) ** k), .006)
    caja((0, 0, 2.2), (2.4, 9.6, 6.4), 'celeste', .2); torno([(-3.4, 0), (-3.4, 2.4), (3.4, 2.4), (3.4, 0)], 'gasa', 26); mueve(P[-1], (0, .4, 7.8)); [(torno([(s * 3.42, r), (s * 3.48, r + .3)], 'crema', 22), mueve(P[-1], (0, .4, 7.8))) for s in (-1, 1) for r in (.6, 1.4)]; torno([(-.5, 2.46), (.5, 2.46)], 'celeste', 26); mueve(P[-1], (0, .4, 7.8))
def vendas():
    for x, y, g in ((-3.4, 0, 0), (2.6, .8, 0)): n = len(P); torno([(0, 0), (0, 2.6), (6.4, 2.6), (6.4, 0)], 'gasa', 28, 'z'); [torno([(6.42, r), (6.5, r + .3)], 'crema', 26, 'z') for r in (.5, 1.3, 2.0)]; caja((0, -2.62, 3.2), (.9, .2, 6.2), 'crema', .05); [mueve(o, (x, y, 0), (0, 0, g)) for o in P[n:]]
    torno([(0, 1.9), (.3, 2.1), (6.6, 2.1), (7.4, 1.4), (8.0, .95), (8.8, .95)], 'plastico', 24, 'z'); mueve(P[-1], (-.4, -4.4, 0)); torno([(8.6, 1.1), (10.2, 1.1), (10.3, 0)], 'azul' if 'azul' in C else 'celeste', 18, 'z'); mueve(P[-1], (-.4, -4.4, 0)); torno([(1.4, 2.14), (5.4, 2.14)], 'blanco', 24, 'z'); mueve(P[-1], (-.4, -4.4, 0)); cruz(-6.58, 3.4, 1.9)
    [mueve(o, (-.4, 0, 0)) for o in P[-2:]]
def suero():
    blando((0, 0, 0), (11, 3.4, 16), 'agua', 5, 20); lamina([(-5.2, 7.2), (5.2, 7.2), (3.6, 10.2), (-3.6, 10.2)], .6, 'plastico', .15); cil((0, -.5, 9.0), (0, .5, 9.0), .9, 'hueco', 16)
    t = dibujo('suero', (60, 76), (236, 238, 232), lambda d, i: (rotulo(d, (30, 16), 'SUERO', 19, (40, 84, 130)), rotulo(d, (30, 36), '500 ML', 13, (60, 60, 70)), [d.line((40, y, 54 if y % 3 else 48, y), fill=(120, 130, 140)) for y in range(48, 74, 5)], d.rectangle((6, 50, 20, 54), fill=(186, 40, 34)), d.rectangle((11, 45, 15, 59), fill=(186, 40, 34)))); cartel((0, -1.76, 0), (7.4, 9.4), t); cartel((0, 1.76, 0), (7.4, 9.4), t, 'atras')
    cil((-1.8, 0, -7.6), (-1.8, 0, -10.2), .7, 'plastico', 14); cil((1.8, 0, -7.6), (1.8, 0, -9.6), .7, 'celeste', 14); tubo([(-1.8, 0, -10), (-2.0, -1.0, -12.4), (1.5, -2.6, -13.2), (4.4, -2.2, -10.6), (6.6, -1.8, -4), (6.4, -1.6, 2)], .28, 'plastico', 8)
def _cajita(n, t, fondo, color, titulo, abajo, m='blanco'):
    a = dibujo(n, (72, 40), fondo, lambda d, i: (d.rectangle((0, 0, 9, 39), fill=color), rotulo(d, (41, 15), titulo, 12, color), rotulo(d, (41, 30), abajo, 9, (70, 70, 80)), d.rectangle((13, 36, 70, 37), fill=color))); x, y, z = t; caja((0, 0, 0), t, m, .06); cartel((0, -y / 2 - .06, 0), (x - .1, z - .1), a); cartel((0, y / 2 + .06, 0), (x - .1, z - .1), a, 'atras')
def _blister(p, giro):
    n = len(P); caja((0, 0, 0), (8.4, 3.8, .12), 'gris_claro', .03); [torno([(0, .62), (.3, .6), (.5, .35), (.55, 0)], 'blanco', 12, 'z') and mueve(P[-1], (-3.3 + i * 1.32, y, .06)) for i in range(6) for y in (-.95, .95)]; [mueve(o, p, giro) for o in P[n:]]
def antibioticos():
    _cajita('antibio', (10, 3.6, 5.6), (240, 240, 234), (44, 116, 96), 'ANTIBIÓTICO', '500 MG · 16'); n = len(P); _cajita('antibio2', (10, 3.6, 5.6), (240, 240, 234), (44, 116, 96), 'ANTIBIÓTICO', '500 MG · 16'); [mueve(o, (.6, .3, 5.7), (0, 0, 7)) for o in P[n:]]; _blister((2.0, -4.0, -2.0), (24, 0, -12))
def remedios():
    _cajita('remedio', (9, 3.4, 5), (240, 240, 234), (150, 60, 96), 'FIEBRE', 'JARABE · 1'); torno([(-2.5, 0), (-2.5, 2.0), (-2.2, 2.2), (3.6, 2.2), (4.8, 1.2), (5.4, 1.1)], 'madera_osc', 24, 'z'); mueve(P[-1], (7.4, 0, 0)); torno([(5.2, 1.4), (6.8, 1.4), (6.9, 0)], 'blanco', 20, 'z'); mueve(P[-1], (7.4, 0, 0)); torno([(-1.4, 2.24), (2.8, 2.24)], 'crema', 24, 'z'); mueve(P[-1], (7.4, 0, 0)); _blister((.6, -3.8, -1.8), (24, 0, 10))
def insulina():
    for x, y in ((-2.6, 0), (1.0, .8), (4.4, -.2)): n = len(P); torno([(0, 0), (0, 1.45), (.2, 1.6), (3.6, 1.6), (4.3, 1.0), (4.7, .95)], 'plastico', 24, 'z'); torno([(4.6, 1.15), (5.7, 1.15), (5.8, .5), (5.8, 0)], 'cromo', 20, 'z'); torno([(5.75, .55), (5.95, .5), (5.95, 0)], 'naranja', 14, 'z'); torno([(.8, 1.63), (3.0, 1.63)], 'blanco', 24, 'z'); torno([(2.4, 1.66), (2.9, 1.66)], 'naranja', 24, 'z'); [mueve(o, (x, y, 0)) for o in P[n:]]
    n = len(P); torno([(0, .7), (6.0, .7)], 'plastico', 16); torno([(6.0, .45), (6.7, .3)], 'blanco', 12); torno([(6.7, .08), (9.6, .05)], 'cromo', 8); torno([(-3.2, .3), (0, .3)], 'blanco', 10); torno([(-3.4, .8), (-3.1, .8)], 'blanco', 16); torno([(-.2, 1.0), (.1, 1.0)], 'blanco', 16); torno([(3.0, .73), (3.4, .73)], 'naranja', 16); [mueve(o, (-3.4, -3.4, .8), (0, 0, 8)) for o in P[n:]]
def agua():
    blando((0, 0, 0), (17, 17, 24), 'agua', 7, 22); [torno([(z, 8.5), (z + .5, 8.8), (z + 1.0, 8.5)], 'agua', 30, 'z') for z in (-8, -4.5, 4.5)]; torno([(11.4, 7.6), (14.6, 3.4), (15.6, 2.4), (17.2, 2.4)], 'agua', 28, 'z'); torno([(16.6, 2.9), (18.8, 2.9), (18.9, 0)], 'celeste', 24, 'z'); [caja((math.cos(math.tau * k / 12) * 2.9, math.sin(math.tau * k / 12) * 2.9, 17.7), (.3, .3, 1.8), 'blanco', 0, (0, 0, 30 * k)) for k in range(12)]
    tubo([(3.0, 0, 14.6), (5.4, 0, 18.0), (8.0, 0, 17.4), (8.0, 0, 11.6)], .8, 'celeste'); t = dibujo('agua', (72, 40), (232, 238, 240), lambda d, i: (rotulo(d, (36, 14), 'AGUA', 20, (36, 92, 150)), rotulo(d, (36, 31), '5 LITROS', 11, (70, 80, 96)))); cartel((0, -8.75, .6), (12.5, 6.9), t); cartel((0, 8.75, .6), (12.5, 6.9), t, 'atras')
def comida():
    def lata(p, col, s):
        n = len(P); torno([(0, 0), (0, 3.5), (.3, 3.75), (.6, 3.6), (10.0, 3.6), (10.3, 3.75), (10.6, 3.5), (10.5, 3.2), (10.3, 0)], 'cromo', 30, 'z'); torno([(1.0, 3.66), (9.6, 3.66)], col, 30, 'z'); torno([(4.0, 3.7), (7.4, 3.7)], 'crema', 30, 'z')
        t = dibujo('lata-' + s.lower(), (52, 26), (214, 200, 168), lambda d, i: rotulo(d, (26, 13), s, 14, (70, 40, 30))); cartel((0, -3.74, 5.7), (5.2, 2.6), t); [mueve(o, p) for o in P[n:]]
    lata((-3.6, .6, 0), 'rojo', 'TOMATE'); lata((4.2, 0, 0), 'verde', 'ARVEJAS'); blando((.4, -5.6, 2.2), (17, 5, 4.6), 'amarillo', 4, 16, arruga=.01); t = dibujo('fideos', (72, 20), (226, 172, 48), lambda d, i: rotulo(d, (36, 10), 'FIDEOS', 15, (130, 28, 26))); cartel((.4, -8.15, 2.3), (9.6, 2.7), t); [cil((-9.4 + (k % 2) * .4, -6.6 + k * .5, 1.4 + (k * 7 % 5) * .4), (-7, -6.6 + k * .5, 1.4 + (k * 7 % 5) * .4), .12, 'pino', 6) for k in range(5)]
def botella():
    torno([(-11, 0), (-11, 3.0), (-10.4, 3.5), (3.0, 3.5), (5.4, 2.7), (7.6, 1.5), (12.0, 1.35), (12.1, 1.7), (13.0, 1.7), (13.1, 1.2), (12.4, 0)], 'verde', 30, 'z')
    t = dibujo('botella', (44, 44), (222, 206, 164), lambda d, i: (d.rectangle((2, 2, 41, 41), outline=(120, 40, 36), width=2), rotulo(d, (22, 15), 'VINO', 14, (120, 40, 36)), rotulo(d, (22, 31), 'DE MESA', 9, (80, 60, 50)))); cartel((0, -3.56, -4.2), (3.8, 4.6), t)
def vianda():
    blando((0, 0, 0), (20, 16, 8), 'gasa', 4, 20, arruga=.012); [caja((x, 0, 0), (1.0, 16.3, 8.2), 'rojo', .4) for x in (-5.6, 0, 5.6)]; [caja((0, y, 0), (20.3, 1.0, 8.2), 'rojo', .4) for y in (-4.4, 4.4)]; blando((0, 0, 4.8), (5, 5, 3.4), 'gasa', 3, 12, arruga=.03)
    for g in (30, 150, 215, 325): tubo([(0, 0, 4.6), (math.cos(math.radians(g)) * 3.4, math.sin(math.radians(g)) * 3.4, 7.8), (math.cos(math.radians(g)) * 7.4, math.sin(math.radians(g)) * 7.4, 6.4)], lambda t: (.8 + 1.6 * t, .5 - .2 * t), 'gasa' if g < 200 else 'rojo', 10)
def cartas():
    def naipe(n, palo, num):
        def f(d, i):
            d.rectangle((3, 3, 44, 68), outline=(40, 60, 120)); rotulo(d, (9, 11), num, 11, (40, 40, 60)); rotulo(d, (38, 61), num, 11, (40, 40, 60)); k = {'1': [(24, 36)], '7': [(14, 20), (34, 20), (14, 36), (34, 36), (24, 28), (14, 52), (34, 52)]}[num]; g = 2.6 if num == '1' else 1
            for x, y in k:
                if palo == 'espada': d.polygon([(x, y - 8 * g), (x + 2 * g, y + 3 * g), (x - 2 * g, y + 3 * g)], fill=(70, 120, 170)); d.rectangle((x - 4 * g, y + 3 * g, x + 4 * g, y + 4 * g), fill=(214, 166, 50)); d.rectangle((x - g, y + 4 * g, x + g, y + 7 * g), fill=(170, 50, 40))
                elif palo == 'basto': d.polygon([(x - 2 * g, y + 8 * g), (x + 2 * g, y + 8 * g), (x + 4 * g, y - 6 * g), (x, y - 8 * g), (x - 4 * g, y - 6 * g)], fill=(60, 130, 70)); d.line((x, y - 5 * g, x, y + 7 * g), fill=(130, 84, 40), width=max(1, int(g)))
                else: d.ellipse((x - 5, y - 5, x + 5, y + 5), fill=(222, 172, 50), outline=(150, 90, 30)); d.ellipse((x - 2, y - 2, x + 2, y + 2), fill=(190, 50, 40))
        return dibujo(n, (48, 72), (240, 234, 214), f)
    dorso = dibujo('naipe-dorso', (48, 72), (150, 44, 40), lambda d, i: (d.rectangle((3, 3, 44, 68), outline=(236, 220, 180)), [d.line((x, 4, x - 40, 68), fill=(196, 110, 90)) for x in range(8, 90, 8)], d.rectangle((0, 0, 47, 71), outline=(236, 230, 210), width=2)))
    for k, (palo, num) in enumerate((('espada', '1'), ('basto', '1'), ('espada', '7'), ('oro', '7'))): n = len(P); hoja([(-3, 0), (3, 0)], 9.4, naipe('naipe%d' % k, palo, num), dorso, .12); [mueve(o, (0, 0, 0), (0, -33 + k * 22, 0)) for o in P[n:]]; [mueve(o, (0, .3 - k * .22, 0)) for o in P[n:]]
def plasma():
    """El arma de la nave: clara, sin tornillos ni cargador, con las venas de luz."""
    lamina([(0, 5.0), (4, 9.6), (16, 11.2), (34, 10.6), (46, 8.6), (46, 6.8), (36, 5.0), (18, 4.0), (6, 3.4)], 6.0, 'traje', 1.6, 5); lamina([(4, 9.4), (14, 11.9), (30, 11.7), (38, 10.4), (30, 9.6), (14, 9.6)], 4.2, 'gris', .9, 4)
    lamina([(3, 5.6), (9, 5.4), (7.0, -4.4), (1.0, -5.0), (-1.2, -3.4)], 3.8, 'negro', 1.1, 4); lamina([(1.2, 7.0), (-8, 7.6), (-14, 4.4), (-14.6, -.6), (-11.4, -1.4), (-7.6, 2.8), (1.0, 3.8)], 4.2, 'traje', 1.2, 4); tubo([(9.4, 0, 4.6), (10.4, 0, .4), (13.8, 0, -.6), (17.6, 0, .6), (18.4, 0, 4.2)], lambda t: (.6, .9), 'gris')
    for z, y in ((9.2, 1.5), (6.2, 1.5)): cil((38, 0, z), (56, 0, z), .9, 'gris_claro', 16, .55)
    for x in (42, 46.5, 51): aro((x, 0, 7.7), 2.7 - (x - 42) * .05, .42, 'gris', 'x', 28); aro((x + .9, 0, 7.7), 2.3 - (x - 42) * .05, .3, 'plasma', 'x', 28)
    cil((36, 0, 7.7), (54, 0, 7.7), .5, 'plasma', 14); blando((57, 0, 7.7), (3.4, 2.6, 2.6), 'plasma', 2, 12); torno([(20, 3.35), (29, 3.35)], 'hueco', 28); mueve(P[-1], (0, 0, 7.6)); torno([(20.8, 3.45), (22.4, 3.45)], 'plasma', 28); mueve(P[-1], (0, 0, 7.6)); torno([(23.7, 3.45), (25.3, 3.45)], 'plasma', 28); mueve(P[-1], (0, 0, 7.6)); torno([(26.6, 3.45), (28.2, 3.45)], 'plasma', 28); mueve(P[-1], (0, 0, 7.6))
    [tubo([(4, y, 7.6), (10, y * 1.03, 8.6), (18, y * 1.03, 8.4)], .22, 'plasma', 8) for y in (-3.0, 3.0)]; [tubo([(-11, y, 3.2), (-6, y, 5.6), (0, y, 5.6)], .2, 'plasma', 8) for y in (-2.1, 2.1)]; caja((33, -3.0, 6.6), (3.0, .3, 1.2), 'naranja', .1)
def campera():
    blando((0, 0, 0), (30, 9, 30), 'cuero', 6, 26, arruga=.012); [blando((s * 11.5, -3.2, -1.5), (9.5, 7, 26), 'cuero', 4, 18, (0, s * -4, 0), .018) for s in (-1, 1)]; [caja((s * 11.0, -6.9, -14), (7.6, 1.2, 2.6), 'cuero_osc', .5) for s in (-1, 1)]; blando((0, -.2, -15), (29, 9.4, 4), 'cuero_osc', 5, 16)
    for s in (-1, 1): lamina([(s * 1.0, 10.0), (s * 9.6, 15.2), (s * 8.4, 18.0), (s * 2.2, 17.4), (s * .2, 13.6)], (-6.2, -4.9), 'crema', .5, 3); lamina([(s * .6, 9.0), (s * 6.6, 11.4), (s * 6.0, 4.6), (s * 1.6, -.6)], (-5.7, -4.8), 'cuero_claro', .3, 3)
    blando((0, 1.2, 15.6), (17, 7, 6), 'crema', 3, 14, arruga=.02); [caja((0, -4.75, -13 + i * 1.0), (.9, .4, .5), 'laton', .05) for i in range(22)]; caja((0, -4.95, 8.6), (1.2, .5, 1.8), 'cromo', .2)
    def parche(d, i): d.ellipse((0, 0, 47, 47), fill=(40, 58, 104), outline=(222, 176, 74), width=3); d.polygon([(6, 34), (15, 20), (20, 26), (28, 15), (42, 34)], fill=(228, 232, 240)); d.rectangle((9, 34, 38, 37), fill=(96, 132, 80)); d.line((13, 13, 33, 11), fill=(236, 186, 60), width=3); d.line((22, 7, 24, 17), fill=(236, 186, 60), width=2); d.line((32, 8, 34, 13), fill=(236, 186, 60), width=2)
    t = dibujo('parche', (48, 48), (104, 60, 34), parche); cartel((-6.6, -5.0, 1.0), (5.6, 5.6), t); caja((6.0, -4.8, .4), (5.4, .5, .6), 'laton', .1, (0, 12, 0)); caja((0, 4.5, 2), (24, .4, .5), 'cuero_osc', .1); t2 = cartel((0, 4.72, -4), (13, 13), t, 'atras')
def caballito():
    caja((0, 0, 2.6), (19, 7, 1.4), 'verde', .35, pasos=3)
    for x in (-6.8, 6.8): cil((x, -4.3, 1.9), (x, 4.3, 1.9), .4, 'madera_osc', 10); [(cil((x, y - .55, 1.9), (x, y + .55, 1.9), 1.9, 'rojo', 26), cil((x, y - .62, 1.9), (x, y + .62, 1.9), .7, 'amarillo', 16)) for y in (-4.0, 4.0)]
    lamina([(-7.2, 8.4), (-7.6, 11.6), (-6.4, 13.4), (-2, 13.0), (2.4, 13.2), (4.4, 16.4), (5.4, 19.2), (6.6, 20.8), (7.0, 19.8), (8.6, 18.8), (10.8, 16.4), (10.6, 15.0), (9.2, 14.6), (7.6, 15.6), (7.0, 13.0), (6.8, 10.4), (6.0, 8.4), (2.5, 7.8), (-3.5, 7.8)], 4.0, 'pino', .9, 4)
    [lamina([(x - 1.2, 9.4), (x + 1.3, 9.4), (x + .8 + d, 3.2), (x - .8 + d, 3.2)], (y - .75, y + .75), 'pino', .3, 3) for x, d in ((-5.4, -.6), (5.0, .8)) for y in (-1.5, 1.5)]
    lamina([(5.6, 20.4), (4.6, 20.2), (2.4, 16.6), (.6, 13.6), (1.8, 12.8), (4.0, 15.4)], 2.0, 'madera_osc', .5, 3); tubo([(-7.2, 0, 12.2), (-8.8, 0, 11.8), (-9.8, 0, 9.6), (-9.6, 0, 7.0)], lambda t: (.9 - .5 * t, .9 - .5 * t), 'madera_osc'); blando((-1.6, 0, 12.8), (6.4, 4.8, 2.0), 'rojo', 4, 14); torno([(-2.6, 2.75), (-.6, 2.75)], 'amarillo', 26); mueve(P[-1], (0, 0, 10.4), e=(1, .80, 1.0))
    [cil((8.0, y, 18.0), (8.0, y * 1.04, 18.0), .42, 'negro', 12) for y in (-2.02, 2.02)]; tubo([(9.9, -2.1, 15.2), (9.3, -2.15, 17.6), (7.4, -2.15, 18.9)], .18, 'rojo'); tubo([(9.9, 2.1, 15.2), (9.3, 2.15, 17.6), (7.4, 2.15, 18.9)], .18, 'rojo'); tubo([(9.4, 0, 2.8), (12, -.6, 2.2), (14.5, .4, 1.0), (17, -.2, .4)], .22, 'hilo'); blando((17.6, -.2, .5), (1.8, 1.8, 1.8), 'amarillo', 2, 10)
    t = dibujo('abajo', (96, 34), (48, 120, 78), lambda d, i: (rotulo(d, (48, 11), 'PARA EL VIAJE', 13, (238, 220, 160)), rotulo(d, (48, 25), 'A TUNUYÁN', 13, (238, 220, 160)))); cartel((0, 0, 1.86), (13, 4.6), t, 'abajo')
TODOS = [llaves, manojo, linterna, pilas, botiquin, pistola, revolver, balas9, balas38, cartuchos, escopeta, barreta, cinta, foto, mapa, carta, mochila, campera, caballito, fal, balas_fal, gasas, vendas, suero, antibioticos, insulina, agua, comida, remedios, vianda, cartas, plasma, botella]

def guarda(n):
    bpy.ops.object.select_all(action='DESELECT')
    for o in P: o.select_set(True)
    bpy.context.view_layer.objects.active = P[0]; bpy.ops.object.join(); o = bpy.context.view_layer.objects.active; o.name = n; o.data.name = n
    v = [x.co for x in o.data.vertices]; a = [min(q[i] for q in v) for i in range(3)]; b = [max(q[i] for q in v) for i in range(3)]; o.data.transform(Matrix.Translation([-(p + q) / 2 for p, q in zip(a, b)]))
    bpy.ops.export_scene.gltf(filepath=os.path.join(SALE, n + '.glb'), export_format='GLB', use_selection=True, export_yup=True, export_animations=False, export_apply=True)
    print(n, 'cm', [round(q - p, 1) for p, q in zip(a, b)], 'caras', len(o.data.polygons))
if __name__ == '__main__':
    for f in TODOS:
        if sys.argv[1:] and f.__name__ not in sys.argv[1:]: continue
        bpy.ops.wm.read_factory_settings(use_empty=True); _m.clear(); P.clear(); f(); guarda(f.__name__)
