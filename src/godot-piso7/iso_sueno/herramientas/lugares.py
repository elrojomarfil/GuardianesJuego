"""Los lugares del sueño: el coche del Trasandino con la montaña que pasa, el cerco del Callao, la mesa de Espe y el tubo.   python herramientas/lugares.py [tren|callao|mesa|tubo ...]
Metros, ejes de Godot (x este, y arriba, z sur). El color va en los vértices; el dibujo de cada cosa (madera, piedra, ladrillo...) lo hace shaders/cosa.gdshader, según lo que dice el canal alfa."""
import math, os, sys
import bpy
import numpy as np
AQUI = os.path.dirname(os.path.abspath(__file__)); RAIZ = os.path.join(AQUI, '..')
DIBUJO = dict(liso=.0, madera=.1, piedra=.2, ladrillo=.3, tierra=.4, tela=.5, prende=.6, vidrio=.7, nieve=.8, metal=.9)
OB = {}; _en = ['fijo']
def en(n): _en[0] = n
def rgb(h): return [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
def cara(P, k, d='liso'): OB.setdefault(_en[0], []).append(([np.array(p, float) for p in P], [*(rgb(k) if isinstance(k, str) else k), DIBUJO[d] + .02]))
def caja(x, y, z, w, a, f, k, d='liso', giro=0., tapa=None, incl=0.):
    """El centro de la base en x, y, z; ancho en x, alto, y fondo en z."""
    g, i = math.radians(giro), math.radians(incl); q = []
    for sx, sy, sz in ((-1, 0, -1), (1, 0, -1), (1, 0, 1), (-1, 0, 1), (-1, 1, -1), (1, 1, -1), (1, 1, 1), (-1, 1, 1)):
        px, py, pz = sx * w / 2, sy * a, sz * f / 2; py, pz = py * math.cos(i) - pz * math.sin(i), py * math.sin(i) + pz * math.cos(i); q.append((x + px * math.cos(g) + pz * math.sin(g), y + py, z - px * math.sin(g) + pz * math.cos(g)))
    for l, c in (((7, 6, 5, 4), tapa or k), ((3, 2, 6, 7), k), ((1, 0, 4, 5), k), ((2, 1, 5, 6), k), ((0, 3, 7, 4), k), ((0, 1, 2, 3), k)): cara([q[j] for j in l], c, d)
def tubo(a, b, ra, rb, k, d='liso', n=8, tapa=None, tapas=True):
    a, b = np.array(a, float), np.array(b, float); e = b - a; e /= np.linalg.norm(e); u = np.cross(e, (0, 0, 1.) if abs(e[2]) < .9 else (1., 0, 0)); u /= np.linalg.norm(u); v = np.cross(e, u); P = lambda j, r, o: o + (math.cos(j / n * math.tau) * u + math.sin(j / n * math.tau) * v) * r
    for j in range(n): cara([P(j, ra, a), P(j + 1, ra, a), P(j + 1, rb, b), P(j, rb, b)], k, d)
    if tapas: cara([P(j, rb, b) for j in range(n)], tapa or k, d); cara([P(-j, ra, a) for j in range(n)], tapa or k, d)
def bola(c, r, k, d='liso', n=5, m=8):
    r = np.broadcast_to(r, 3); P = lambda i, j: np.array(c) + r * (math.sin(math.pi * i / n) * math.cos(math.tau * j / m), math.cos(math.pi * i / n), math.sin(math.pi * i / n) * math.sin(math.tau * j / m))
    for i in range(n):
        for j in range(m): q = [P(i, j), P(i, j + 1), P(i + 1, j + 1), P(i + 1, j)]; cara(q if 0 < i < n - 1 else [q[0], q[2], q[3]] if i == 0 else [q[0], q[1], q[2]], k, d)
def malla(X, Z, Y, color, d='tierra'):
    """Un terreno: grillas de x, z y alturas; color(x, y, z, pendiente)."""
    f, c = Y.shape
    for i in range(f - 1):
        for j in range(c - 1):
            P = [(X[i + a, j + b], Y[i + a, j + b], Z[i + a, j + b]) for a, b in ((0, 0), (1, 0), (1, 1), (0, 1))]
            for T in ((P[0], P[1], P[2]), (P[0], P[2], P[3])):
                n = np.cross(np.subtract(T[1], T[0]), np.subtract(T[2], T[0])); n /= np.linalg.norm(n)
                if n[1] < 0: T = T[::-1]; n = -n
                m = np.mean(T, 0); k, q = color(*m, n[1]); cara(T, k, q or d)
B = lambda p: (p[0], -p[2], p[1])
def guarda(nombre):
    bpy.ops.wm.read_factory_settings(use_empty=True); mat = bpy.data.materials.new('cosa'); mat.use_nodes = True; nt = mat.node_tree; a = nt.nodes.new('ShaderNodeVertexColor'); a.layer_name = 'Color'; b = next(q for q in nt.nodes if q.type == 'BSDF_PRINCIPLED'); nt.links.new(a.outputs[0], b.inputs['Base Color']); nt.links.new(a.outputs[1], b.inputs['Alpha'])
    for n, L in OB.items():
        V, F, C = [], [], []
        for P, k in L: i = len(V); V += [B(p) for p in P]; F.append(tuple(range(i, i + len(P)))); C += [k] * len(P)
        me = bpy.data.meshes.new(n); me.from_pydata(V, [], F); me.color_attributes.new('Color', 'BYTE_COLOR', 'CORNER').data.foreach_set('color_srgb', np.array(C, 'f4').ravel()); me.materials.append(mat); me.update(); o = bpy.data.objects.new(n, me); bpy.context.scene.collection.objects.link(o)
    ruta = f'{RAIZ}/modelos/{nombre}.glb'; bpy.ops.export_scene.gltf(filepath=ruta, export_format='GLB', export_yup=True, export_animations=False, export_vertex_color='ACTIVE', export_all_vertex_colors=False); print(nombre, os.path.getsize(ruta) // 1024, 'KB', sum(len(l) for l in OB.values()), 'caras'); OB.clear(); en('fijo')

# ---------- el tren ----------
A2, L2 = 1.4, 7.4 # medio ancho y medio largo del coche, que va hacia -z
VENTANAS = [-5.55, -3.7, -1.85, 0., 1.85, 3.7, 5.55]
CAOBA, CAOBA2, CLARA, CUERO, BRONCE = '6a3420', '4c2416', '9a6238', '5a2a22', 'c89a48'
def tren():
    en('piso'); caja(0, -.12, 0, A2 * 2, .12, L2 * 2, '7a5636', 'madera'); caja(0, .001, 0, .62, .012, L2 * 2 - .4, '6a2028', 'tela'); [caja(s * .29, .003, 0, .03, .012, L2 * 2 - .4, 'b8923c', 'tela') for s in (-1, 1)]
    en('bajos'); caja(0, -.5, 0, A2 * 2 - .1, .38, L2 * 2, '2a2224', 'metal'); [tubo((s * .55, -.78, z), (s * .72, -.78, z), .36, .36, '3a3438', 'metal', 12) for s in (-1, 1) for z in (-5.6, -4.2, 4.2, 5.6)]
    # la pared de la izquierda, la que se ve: zócalo, ventanas grandes, friso y portaequipajes
    x = -A2 - .05; en('pared'); caja(x, 0, 0, .1, .82, L2 * 2, CAOBA, 'madera'); caja(x + .06, .78, 0, .05, .06, L2 * 2, CLARA, 'madera'); caja(x + .06, 0, 0, .04, .12, L2 * 2, CAOBA2, 'madera'); caja(x, 2.02, 0, .1, .42, L2 * 2, CAOBA, 'madera'); caja(x + .06, 2.0, 0, .05, .06, L2 * 2, CLARA, 'madera')
    B_ = [-L2, *[(a + b) / 2 for a, b in zip(VENTANAS, VENTANAS[1:])], L2]
    for i, z in enumerate(B_): w = .5 if i not in (0, len(B_) - 1) else 1.9; zz = z + (.72 if i == 0 else -.72 if i == len(B_) - 1 else 0); caja(x, .82, zz, .1, 1.2, w - .02 if w < 1 else 1.42, CAOBA, 'madera'); caja(x + .06, 1.0, zz, .03, .85, .22 if w < 1 else .9, CLARA, 'madera')
    for z in VENTANAS: caja(x, 1.42, z, .06, .035, 1.35, CLARA, 'madera'); caja(x + .07, .82, z, .1, .03, 1.38, CLARA, 'madera'); [caja(x + .08, 1.62, z + s * .6, .05, .4, .16, '5c6a48', 'tela') for s in (-1, 1)]; caja(x + .08, 1.92, z, .05, .1, 1.38, '5c6a48', 'tela')
    en('red'); [caja(-A2 + .22, 2.12, z, .38, .025, .03, BRONCE, 'metal') for z in np.arange(-6.6, 6.7, .66)]; [caja(-A2 + .05 + .17 * i, 2.14, 0, .02, .02, 13.2, BRONCE, 'metal') for i in range(3)]
    for z, w, k in ((-4.4, .6, '7a4a2a'), (-1.1, .5, '3a3230'), (2.4, .7, '8a5a34'), (4.9, .45, '5a2a2a')): caja(-A2 + .24, 2.17, z, .3, .3, w, k, 'tela'); caja(-A2 + .24, 2.2, z, .32, .05, w * .5, 'b8923c', 'metal')
    # la del lado de la cámara va cortada
    en('cerca'); caja(A2 + .05, 0, 0, .1, .34, L2 * 2, CAOBA, 'madera', tapa='2c1a14')
    # el frente, con la puerta, y el fondo cortado
    en('frente'); z = -L2 - .05; [caja(s * .95, 0, z, .9, 2.44, .1, CAOBA, 'madera') for s in (-1, 1)]; caja(0, 2.1, z, 1., .34, .1, CAOBA, 'madera'); caja(0, 0, z, .98, 1.1, .06, CAOBA2, 'madera'); caja(0, 1.1, z, .98, 1., .03, '10141e', 'vidrio'); [caja(s * .47, 0, z + .04, .07, 2.12, .08, CLARA, 'madera') for s in (-1, 1)]; caja(0, 2.08, z + .04, 1., .07, .08, CLARA, 'madera'); tubo((.34, 1.02, z + .05), (.34, 1.02, z + .12), .035, .035, BRONCE, 'metal', 6); caja(.95, 1.2, z + .06, .5, .62, .03, 'd8c8a0', 'liso'); caja(.95, 1.24, z + .075, .42, .54, .02, '6a5a40')
    en('fondo'); [caja(s * .95, 0, L2 + .05, .9, .34, .1, CAOBA, 'madera', tapa='2c1a14') for s in (-1, 1)]
    # los asientos: de a dos del lado de la ventana, de a uno del otro, enfrentados
    en('asientos')
    for i, z in enumerate(np.arange(-5.55, 6., 1.85)):
        for s in (-1, 1):
            for x, w in ((-.9, .92), (1.08, .56)):
                zc = z + s * .62; caja(x, .1, zc, w, .3, .46, CAOBA2, 'madera'); caja(x, .4, zc, w - .02, .1, .5, CUERO, 'tela'); caja(x, .42, zc + s * .25, w, .72, .07, CAOBA, 'madera'); caja(x, .5, zc + s * .2, w - .08, .58, .07, CUERO, 'tela'); tubo((x - w / 2, 1.15, zc + s * .25), (x + w / 2, 1.15, zc + s * .25), .035, .035, BRONCE, 'metal', 6)
    en('lamparas'); [(tubo((0, 2.5, z), (0, 2.28, z), .02, .02, BRONCE, 'metal', 5), tubo((0, 2.28, z), (0, 2.2, z), .16, .19, BRONCE, 'metal', 10)) for z in (-4.6, 0., 4.6)]; [bola((0, 2.14, z), (.1, .1, .1), 'ffe0a0', 'prende', 5, 8) for z in (-4.6, 0., 4.6)]
    # otro coche, cerrado, para armar la formación; y la plataforma de atrás del nuestro
    en('coche'); caja(0, 0, 0, A2 * 2 + .2, .82, L2 * 2, '5a1e22', 'madera'); caja(0, .82, 0, A2 * 2 + .12, 1.2, L2 * 2 - .1, '2a2026', 'madera'); caja(0, 2.02, 0, A2 * 2 + .2, .4, L2 * 2, '5a1e22', 'madera'); caja(0, 2.42, 0, A2 * 2 + .5, .12, L2 * 2 + .5, '3c3a40', 'metal'); caja(0, 2.54, 0, 1.6, .34, L2 * 2 - 1., '4a484e', 'metal'); [caja(s * (A2 + .08), .92, z, .08, .98, 1.3, 'ffcf80', 'prende') for s in (-1, 1) for z in VENTANAS]; [caja(s * (A2 + .12), .8, 0, .05, .05, L2 * 2, 'c89a48', 'metal') for s in (-1, 1)]
    caja(0, -.5, 0, A2 * 2 - .1, .5, L2 * 2, '2a2224', 'metal'); [tubo((s * .55, -.78, z), (s * .74, -.78, z), .36, .36, '3a3438', 'metal', 12) for s in (-1, 1) for z in (-5.6, -4.2, 4.2, 5.6)]; caja(0, -.1, L2 + .55, A2 * 2, .12, 1.1, '4a3426', 'madera'); caja(0, -.1, -L2 - .55, A2 * 2, .12, 1.1, '4a3426', 'madera')
    en('escalon'); [caja(A2 + .2, -.1 - .34 * i, L2 + .55, .45, .06, .9, '4a3426', 'madera') for i in range(3)]; [tubo((A2 + .05, -.1, L2 + z), (A2 + .05, 1.1, L2 + z), .03, .03, BRONCE, 'metal', 6) for z in (.08, 1.05)]
    en('locomotora'); tubo((0, .7, -3.6), (0, .7, 3.), .85, .85, '26262c', 'metal', 14); tubo((0, .7, -4.1), (0, .7, -3.6), .78, .9, '1a1a1e', 'metal', 14); tubo((0, 1.4, -2.9), (0, 2.5, -2.9), .2, .3, '1a1a1e', 'metal', 10); bola((0, 1.5, -.6), (.42, .5, .42), 'c89a48', 'metal'); caja(0, -.2, 4.1, 2.7, 2.6, 2.2, '26262c', 'metal'); caja(0, 2.4, 4.1, 3., .12, 2.6, '3c3a40', 'metal'); caja(0, -.6, 0, 1.9, .5, 9.6, '1e1c20', 'metal'); [tubo((s * .55, -.6, z), (s * .8, -.6, z), .55, .55, '3a3438', 'metal', 14) for s in (-1, 1) for z in (-2.6, -1.3, 0., 1.3)]; bola((0, 1.5, -4.1), (.22, .22, .12), 'fff0c0', 'prende')
    # la vía y los postes
    en('via'); caja(0, -1.13, 0, .09, .1, 96, '8a8890', 'metal'); [caja(0, -1.04, z, .1, .05, .1, '5a5860', 'metal') for z in np.arange(-47.8, 48, .2)] # la cremallera, entre los rieles: el Trasandino subía con ella
    [caja(s * .5, -1.14, 0, .07, .12, 96, '7a7880', 'metal') for s in (-1, 1)]; [caja(0, -1.2, z, 1.9, .1, .22, '4a3a30', 'madera') for z in np.arange(-47.7, 48, .8)]
    en('poste'); tubo((0, -1.4, 0), (0, 5.2, 0), .1, .07, '4a3a30', 'madera', 6); caja(0, 4.7, 0, 1.3, .1, .1, '4a3a30', 'madera'); [bola((s * .5, 4.86, 0), .07, 'b8d8d0', 'vidrio', 4, 6) for s in (-1, 1)]
    # lo que pasa por la ventanilla: Puente del Inca, el puente de hierro, el cobertizo contra la nieve y la boca del túnel
    en('estacion'); caja(-3.1, -1.25, 0, 1.6, .9, 15, '8a7c70', 'piedra', tapa='9a8c7c'); caja(-5.9, -.8, 1.5, 3.4, 3., 9., 'b89a78', 'piedra'); [cara([(x0, 2.2, 1.5 + s * 4.9), (x0, 2.2, 1.5 - s * 4.9), (-5.9, 3.9, 1.5 - s * 4.9), (-5.9, 3.9, 1.5 + s * 4.9)], '8a3a2c', 'metal') for x0, s in ((-3.6, 1), (-8.2, -1))]; [cara([(-3.8, 2.2, 1.5 + s * 4.5), (-8., 2.2, 1.5 + s * 4.5), (-5.9, 3.8, 1.5 + s * 4.5)], 'b89a78', 'piedra') for s in (-1, 1)]
    [caja(-4.16, -.35, z, .1, 2.1, 1.0, '4a5a48', 'madera') for z in (-.9, 3.9)]; [caja(-4.16, .5, z, .1, 1.1, .9, 'ffd890' if z == 1.5 else '2a3038', 'prende' if z == 1.5 else 'vidrio') for z in (-2.3, .4, 1.5, 2.6, 5.2)]; [tubo((-2.7, -.4, z), (-2.7, 1.5, z), .05, .05, 'e8e0cc', 'madera', 6) for z in (-6.2, -3.4)]; caja(-2.7, .75, -4.8, .07, .72, 3.1, 'e8e0cc', 'liso')
    en('hierro'); [caja(-2.3, y, 0, .16, .18, 30, '5a4a44', 'metal') for y in (-1.1, 2.9)]; [caja(-2.3, -1., z, .14, 4., .14, '5a4a44', 'metal') for z in np.arange(-15, 16, 3.)]; [tubo((-2.3, -1. if (i + s) % 2 else 2.9, z), (-2.3, 2.9 if (i + s) % 2 else -1., z + 3.), .05, .05, '6a5650', 'metal', 4) for i, z in enumerate(np.arange(-15, 14, 3.)) for s in (0, 1)]
    en('cobertizo'); [caja(-2.5, -1.2, z, .22, 4.6, .22, '5a4636', 'madera') for z in np.arange(-17, 18, 2.)]; [caja(-2.66, -.9 + .62 * i, 0, .07, .48, 34, '6e563f', 'madera') for i in range(7)]; [caja(-2.3, 3.4, z, .9, .2, .2, '5a4636', 'madera', incl=0) for z in np.arange(-17, 18, 2.)]
    en('boca'); caja(-22.2, -9, -45, 39.6, 24, 88, '4e4644', 'piedra'); [caja(-2.55, -1.2 + .62 * i, -.4, .75, .58, 1.3, '9a8e80', 'piedra') for i in range(9)]; [caja(-6, 4.4 + .1 * i, -.6 + .3 * i, 8, .7, 1.2, '8a7e72', 'piedra') for i in range(3)]
    guarda('tren')

# ---------- el Callao ----------
def callao():
    r = np.random.default_rng(8); en('suelo'); xs = np.linspace(-34, 34, 35); zs = np.linspace(-150, 26, 89); X, Z = np.meshgrid(xs, zs); Y = .16 * np.sin(X * .5 + Z * .23) + .12 * np.sin(Z * .61 - X * .3) - .1; Y = np.where(np.abs(X) < 9, Y * .4, Y)
    malla(X, Z, np.where(Z < -112, -2.6, Y), lambda x, y, z, n: ((lambda q: [.63 + q, .54 + q, .40 + q])(r.uniform(-.03, .03) - (.07 if math.sin(x * .8) * math.sin(z * .37 + 1) > .35 else 0)), 'tierra'))
    # el Real Felipe: el paño de muralla, el torreón redondo y el puente levantado
    en('fuerte'); P, P2 = 'b09a76', '9a8462'
    for a, b in ((-34, -3.), (3., 34)): [caja((a + b) / 2, -2.6 + 1.5 * i, -121 + .28 * i, b - a, 1.5, 3., P if i % 2 else P2, 'piedra') for i in range(6)]
    caja(0, 4.2, -120, 6.2, 2.2, 3., P, 'piedra'); caja(0, 6.4, -119.4, 7., .5, 3.6, P2, 'piedra'); [caja(s * 3.4, -2.6, -119, 1.1, 9.4, 3.4, P2, 'piedra') for s in (-1, 1)]; caja(0, 6.9, -119.2, 2.2, 1.5, .5, P, 'piedra')
    for x in np.arange(-32, 33, 4.): 
        if abs(x) > 5: caja(x, 6.4, -119.4, 2.6, 1.3, 1., P, 'piedra'); tubo((x + 2., 6.8, -120.4), (x + 2., 6.7, -118.2), .22, .17, '26262a', 'metal', 8)
    tubo((17, -2.6, -116), (17, 9.5, -116), 7.6, 6.4, P, 'piedra', 20, P2); tubo((17, 9.5, -116), (17, 10.6, -116), 6.8, 6.8, P2, 'piedra', 20, P2); tubo((17, 10.6, -116), (17, 13.5, -116), 4., 3.7, P, 'piedra', 16, P2); [caja(17 + 6.5 * math.sin(a), 6.6, -116 + 6.7 * math.cos(a), .9, .9, .9, '1c1a1c', 'liso', math.degrees(a)) for a in np.arange(-1.2, 1.3, .6)]
    en('puente'); caja(0, 0, 0, 5., 6., .3, '5a3c26', 'madera'); [caja(s * 2.2, 0, .18, .2, 6., .1, '2e2a2c', 'metal') for s in (-1, 1)]; [caja(0, 1. + 2 * i, .18, 5., .22, .1, '2e2a2c', 'metal') for i in range(3)]
    en('bandera_rey'); tubo((17, 13.5, -116), (17, 19, -116), .08, .06, '5a4a3a', 'madera', 6)
    # lo que hay en el camino
    def gavion(x, z): tubo((x, -.1, z), (x, 1.05, z), .52, .56, '8a6a42', 'tela', 9, '6a5238')
    def bolsas(x, z, n, g=0.): [bola((x + (i - n / 2) * .62 * math.cos(g), .16 + .26 * j, z - (i - n / 2) * .62 * math.sin(g)), (.36, .17, .24), 'a89068' if (i + j) % 2 else '9a835c', 'tela', 4, 7) for j in range(3) for i in range(n - j)]
    en('estorbos'); CH = []
    for x, z, n in ((-4.2, -8, 4), (4.6, -17, 5), (-5.4, -30, 5), (3.2, -44, 4), (-2.6, -57, 5), (5.4, -66, 4), (-6., -76, 5), (2.4, -88, 5), (-4., -98, 4)): [gavion(x + (i - n / 2) * 1.02, z + .12 * math.sin(i * 2.)) for i in range(n)]; CH.append([x - .5, z, n * .51, .55])
    for x, z, n in ((6.2, -5, 5), (-7.4, -20, 5), (7.2, -36, 5), (-7., -48, 6), (7.4, -80, 5), (-8., -90, 5)): bolsas(x, z, n); CH.append([x - .3, z, n * .31, .35])
    def canion(x, z, g, roto=False):
        c, s = math.cos(math.radians(g)), math.sin(math.radians(g)); W = lambda u, y, w: (x + u * c + w * s, y, z - u * s + w * c); tubo(W(0, .85 if not roto else .4, .7), W(0, 1. if not roto else .3, -1.3), .2, .13, 'a87c3a', 'metal', 9, '1a1a1a'); [tubo(W(q * .62, .62, 0), W(q * .74, .62, 0), .62, .62, '5a3c26', 'madera', 14) for q in ((-1, 1) if not roto else (-1,))]; caja(*W(0, .45, .9), .4, .22, 1.9, '5a3c26', 'madera', g, incl=10); CH.append([x, z, .9, .9])
    canion(-6.6, 4, 4); canion(7.4, 2, -6); canion(5.8, -26, 70, True); canion(-7.6, -63, 130, True)
    def carro(x, z, g): c, s = math.cos(math.radians(g)), math.sin(math.radians(g)); caja(x, .5, z, 1.5, .12, 2.6, '6a4a30', 'madera', g, incl=14); [caja(x + q * .74 * c, .6, z - q * .74 * s, .08, .5, 2.6, '5a3c26', 'madera', g, incl=14) for q in (-1, 1)]; tubo((x + .9 * c, .62, z - .9 * s), (x + 1.02 * c, .62, z - 1.02 * s), .62, .62, '5a3c26', 'madera', 12); CH.append([x, z, 1.1, 1.2])
    carro(-8.6, -12, 30); carro(8.4, -54, -40); carro(-3.4, -70, 70)
    [bola((r.uniform(-16, 16), .02, r.uniform(-108, 16)), (r.uniform(.12, .4), r.uniform(.08, .26), r.uniform(.12, .35)), '8a7a62', 'piedra', 4, 6) for _ in range(120)]
    [caja(s * (9.6 + abs(math.sin(z)) * 1.2), 0, z, .1, 1.5 + .4 * math.sin(z * 3), .1, '5a4430', 'madera', z * 40, incl=12 * math.sin(z)) for z in np.arange(-104, 12, 3.1) for s in (-1, 1)]
    en('embudo'); q = [(math.cos(a), math.sin(a)) for a in np.linspace(0, math.tau, 13)[:-1]]; cara([(x * .9, .025, -z * .9) for x, z in q], '3a3026', 'tierra'); [cara([(q[i][0] * .9, .03, -q[i][1] * .9), (q[(i + 1) % 12][0] * .9, .03, -q[(i + 1) % 12][1] * .9), (q[(i + 1) % 12][0] * 1.3, .1, -q[(i + 1) % 12][1] * 1.3), (q[i][0] * 1.3, .1, -q[i][1] * 1.3)], '7a6648', 'tierra') for i in range(12)]
    import json; json.dump({'choca': [[round(v, 2) for v in c] for c in CH]}, open(f'{RAIZ}/datos/callao.json', 'w')); guarda('callao')

# ---------- la mesa de Espe: el 5 A del Cap. 4, con la cuarta silla en su lugar ----------
def mesa():
    sys.path.insert(0, f'{RAIZ}/../iso_edificio/herramientas'); import piezas, piso5, edificio
    piezas.RAIZ = edificio.RAIZ = os.path.abspath(RAIZ); silla = piso5.silla; piso5.silla = lambda x, z, g, *a: silla(18.1, 8.08, 180, *a) if x == 18.95 else silla(x, z, g, *a); edificio.planta_png = lambda n: None
    edificio.empieza(piso5.CUARTOS_5, piso5.PISO_5, piso5.PARED_5, piso5.PAREDES_5); edificio.pisos(); edificio.paredes(); piso5.cinco_a(); piso5.colgado(); edificio.guarda('mesa')

# ---------- el tubo ----------
def tubo_():
    en('vidrio'); n = 22; [cara([(.95 * math.cos(a), y0, -.95 * math.sin(a)), (.95 * math.cos(b), y0, -.95 * math.sin(b)), (.95 * math.cos(b), y1, -.95 * math.sin(b)), (.95 * math.cos(a), y1, -.95 * math.sin(a))], '9fd8ec', 'vidrio') for a, b in zip(np.linspace(0, math.tau, n + 1), np.linspace(0, math.tau, n + 1)[1:]) for y0, y1 in ((.5, 3.6),)]
    en('base'); tubo((0, 0, 0), (0, .32, 0), 1.3, 1.22, '3a3e48', 'metal', 22); tubo((0, .32, 0), (0, .5, 0), 1.08, 1.02, '5a606c', 'metal', 22, 'c8f0ff'); tubo((0, 3.6, 0), (0, 3.85, 0), 1.02, 1.1, '5a606c', 'metal', 22); tubo((0, 3.85, 0), (0, 4.6, 0), 1.2, 1.0, '33363f', 'metal', 22); [tubo((1.12 * math.cos(a), .2, 1.12 * math.sin(a)), (1.12 * math.cos(a), 4., 1.12 * math.sin(a)), .06, .06, '4a4e5a', 'metal', 6) for a in np.arange(.4, 6.5, math.tau / 5)]
    en('anillo'); tubo((0, .5, 0), (0, .56, 0), 1.03, 1.03, 'a8ecff', 'prende', 22); tubo((0, 3.54, 0), (0, 3.6, 0), 1.03, 1.03, 'a8ecff', 'prende', 22)
    en('cables')
    for k, (a, y) in enumerate(((.3, 2.3), (1.4, 1.9), (2.6, 2.4), (3.9, 2.0), (5.1, 2.5), (5.9, 1.7))):
        p0, p3 = np.array((.55 * math.cos(a), 3.6, .55 * math.sin(a))), np.array((.13 * math.cos(a), y, .13 * math.sin(a))); p1, p2 = p0 - (0, .7, 0), np.array((.7 * math.cos(a), y + .25, .7 * math.sin(a))); L = [(1 - t) ** 3 * p0 + 3 * (1 - t) ** 2 * t * p1 + 3 * (1 - t) * t * t * p2 + t ** 3 * p3 for t in np.linspace(0, 1, 11)]; [tubo(L[i], L[i + 1], .028, .028, '22262e' if k % 2 else '5a2a34', 'liso', 5, tapas=False) for i in range(10)]
    en('sala'); caja(0, -.1, -3, 60, .1, 30, '23262e', 'metal'); [caja(x, 0, -14, .5, 9, .8, '1c1f27', 'metal') for x in np.arange(-24, 25, 3.)]; caja(0, 0, -14.6, 60, 9, .4, '16181f', 'metal'); [tubo((x, 5.4, -13), (x + 8, 4.8, -13), .2, .2, '2c303a', 'metal', 7) for x in range(-24, 24, 8)]; guarda('tubo')

if __name__ == '__main__':
    T = {'tren': tren, 'callao': callao, 'mesa': mesa, 'tubo': tubo_}
    for q in sys.argv[1:] or T: T[q]()
