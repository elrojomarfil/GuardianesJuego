"""Los muebles del piso 6: el 6 B de Hernán, el pasillo con el carrito y el 6 A de doña Nélida (ver piso7.py)."""
from muebles import *
SACA = [ # x0, x1, y0, y1, z0, z1 (y un 1 si son hojas: lo chato de alrededor queda)
    (146, 188, 132, 183.05, 26, 64),                                    # telescopio
    (212, 235, 149, 183.1, 26, 50),                                     # silla de escritorio
    (350.5, 374, 131, 183.1, 57, 84),                                   # heladera
    (39.5, 66.5, 165, 183.1, -96.5, -71.5), (69.5, 92.5, 169, 183.1, -120.5, -99.5), (499.5, 524.5, 167, 183.1, 49.5, 70.5), # cajas
    (643, 684, 155, 183.1, 37, 65),                                     # carrito
    (690, 710, 171, 183.1, -110, -90),                                  # bolsa
    (806, 838, 139, 171, 45, 85, 1), (480, 508, 149, 171, -136, -96, 1), (1020, 1052, 141, 171, -114, -74, 1), # hojas de las plantas
    (1195, 1261, 153, 183.1, 48, 82),                                   # sillón y la manta tejida
    (1113, 1133, 93, 181, 70, 82), (1162, 1183, 93, 181, 70, 82),       # cortinas de voile
    (1052, 1078, 124, 166, 45, 66),                                     # el tapado
    (1097, 1109, 110, 128.1, 73, 83),                                   # la Virgen
    (1343, 1392, 145, 183.1, 60, 82.5),                                 # la máquina de coser
    (1345, 1364, 148, 183.1, 30, 53),                                   # silla
    (1251, 1273, 165, 183.1, -104, -80)]                                # canasto de lanas
VENTANAS = [(118, 100, 56, 46, (.62, .66, 1.)), (1128, 100, 42, 44, (.76, .64, .9))]
SALIDA_X = 890
def tabla(n, x0, x1, y0, y1, z0, z1, t, r=.4, brillo=.1): objeto(n, blanda(x0, x1, y0, y1, z0, z1, r, 5), t, brillo, .3)
def barra(n, pts, g, t='metal', lados=6, brillo=.45): objeto(n, tubo([B(*p) for p in pts], g, lados), t, brillo, 0)
def telescopio():
    """El refractor de Hernán en su trípode, apuntado al sur por la ventana."""
    x, z = 160, 44; c = B(x, 150, z)
    for dx, dz in ((-11, -7), (11, -5), (0, 14)):
        barra('tele-pata', [(x + dx * .1, 153, z + dz * .1), (x + dx * .62, 170, z + dz * .62)], .95, 'madera', 6, .1); barra('tele-pata', [(x + dx * .55, 168, z + dz * .55), (x + dx, F - .3, z + dz)], .6)
        barra('tele-cruz', [(x + dx * .5, 167, z + dz * .5), (x, 165, z)], .3)
    objeto('tele-cabezal', torno(x, z, [(0, 155), (2.6, 155), (2.6, 152.5), (1.5, 151.6), (1.5, 149), (0, 149)], 14), 'oscuro', .3, 0)
    d = (B(x + 15, 137.4, z + 11) - B(x - 12, 152, z)).normalized(); o = B(x - 12, 152, z); L = (B(x + 15, 137.4, z + 11) - o).length; giro = Vector((0, 0, 1)).rotation_difference(d).to_matrix().to_4x4()
    def cano(n, perfil, t, br, corre=Vector()): bm = torno(0, 0, [(r, F - h) for r, h in perfil], 18); q = objeto(n, bm, t, br, 0); q.data.transform(Matrix.Translation(o + corre) @ giro)
    cano('tele-tubo', [(0, 4), (2.7, 4), (2.7, L - 8), (3.5, L - 7.6), (3.5, L), (3, L), (3, L - 1.2), (0, L - 1.2)], 'blanco', .5)
    cano('tele-aro', [(2.7, 9), (3.15, 9), (3.15, 11), (2.7, 11)], 'bronce', .6); cano('tele-aro', [(2.7, L - 12), (3.15, L - 12), (3.15, L - 10), (2.7, L - 10)], 'bronce', .6)
    cano('tele-ocular', [(0, -2), (1.3, -2), (1.3, 0), (.9, .4), (.9, 2.4), (1.7, 2.6), (1.7, 4.2), (0, 4.2)], 'oscuro', .4); cano('tele-buscador', [(0, 6), (.8, 6), (.8, 13), (1.1, 13.4), (1.1, 15), (0, 15)], 'oscuro', .4, Vector((0, 0, 3.9)))
def silla_ruedas(x, z):
    for i in range(5):
        a = i * 1.2566 + .3; p = (x + math.cos(a) * 7.4, z + math.sin(a) * 7.4); barra('sr-pata', [(x, F - 3.4, z), (p[0], F - 2.4, p[1])], .75, 'oscuro'); objeto('sr-rueda', blanda(p[0] - 1, p[0] + 1, F - 2, F, p[1] - 1, p[1] + 1, .95, 2), 'oscuro', .3, 0)
    objeto('sr-eje', torno(x, z, [(1.3, F - 3), (1.3, F - 8), (.8, F - 8.2), (.8, F - 12)], 10), 'metal', .5, 0)
    T = Matrix.Translation(B(x, F, z)) @ Matrix.Rotation(-.5, 4, 'Z') @ Matrix.Translation(-B(x, F, z))
    for n, bm in (('sr-asiento', blanda(x - 8, x + 8, F - 15.4, F - 12, z - 7.5, z + 7.5, 1.7, 2.1, .8, .3, 3)), ('sr-respaldo', blanda(x - 7.5, x + 7.5, F - 33, F - 19, z - 9.4, z - 7, 1.2, 2.1, .7, .25, 5))): objeto(n, bm, 'gris', 0, .4).data.transform(T)
    objeto('sr-varilla', tubo([B(x, F - 13, z - 3), B(x, F - 13.6, z - 8), B(x, F - 18, z - 9.4), B(x, F - 25, z - 9)], .8, 6), 'oscuro', .3, 0).data.transform(T)
def carrito():
    """El carrito del súper volcado de costado, con alambre de verdad."""
    x0, x1, y0, y1, z0, z1 = 645, 679, 160, 178, 40, 62
    def al(a, b, g=.3): barra('carrito', [a, b], g, 'metal', 4, .6)
    for z in (z0, z1):
        for i in range(10): x = x0 + (x1 - x0) * i / 9; al((x, y0 + 1.5 * i / 9, z), (x, y1 - 1.5 * i / 9, z), .22)
        for j in range(5): y = y0 + (y1 - y0) * j / 4; al((x0, y, z), (x1, y + (1.5 if j == 0 else -1.5 if j == 4 else 0), z), .5 if j in (0, 4) else .22)
    for i in range(10): x = x0 + (x1 - x0) * i / 9; al((x, y0 + 1.5 * i / 9, z0), (x, y0 + 1.5 * i / 9, z1), .22)
    for k in range(7): z = z0 + (z1 - z0) * k / 6; al((x0, y0, z), (x1, y0 + 1.5, z), .22); al((x1, y0 + 1.5, z), (x1, y1 - 1.5, z), .22)
    barra('carrito-manija', [(x0 - 3, y0 - 1, z0), (x0 - 3, y0 - 1, z1)], 1, 'rojo', 8, .3)
    for z in (z0, z1): al((x0 - 3, y0 - 1, z), (x0, y0 + 3, z), .5)
    for a, b in ((x0 + 4, z0), (x0 + 4, z1), (x1 - 4, z0), (x1 - 4, z1)): al((a, y1 - 1, b), (a, y1 + 1.6, b), .5); objeto('carrito-rueda', blanda(a - 1.9, a + 1.9, F - 3.8, F, b - .7, b + .7, 1.8, 2), 'oscuro', .2, 0)
    for n, (x, z, r, t) in enumerate(((655, 50, 6.5, 'bolsa-blanca'), (669, 52, 5, 'naranja'))):
        bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=3, radius=1)
        for v in bm.verts: p = v.co.copy(); v.co = B(x, 178 - r * .62, z) + Vector((p.x * r, p.y * r * .9, p.z * r * .62)) * (1 + .3 * noise.noise(p * 1.9 + Vector((n * 5, 0, 0))) + .1 * noise.noise(p * 5))
        objeto(f'compra-{n}', bm, t, .3, .5)
def tapado(x, y0, z):
    """El tapado de doña Nélida colgado del perchero, con el sombrero arriba."""
    bm = bmesh.new(); N, M = 30, 16; V = []
    for j in range(M + 1):
        t = j / M; w = 4 + 6.2 * min(1, t * 5) ** .6 + 1.8 * t; g = 1.8 + 2.4 * min(1, t * 4); V.append([])
        for i in range(N): a = i / N * 2 * math.pi; k = 1 + .13 * t * math.sin(a * 7 + 1) + .06 * noise.noise(Vector((math.cos(a) * 2, t * 4, math.sin(a) * 2))); V[-1].append(bm.verts.new(B(x + math.cos(a) * w * k, y0 + 30 * t + (.8 * math.sin(a * 3) if j == M else 0), z + math.sin(a) * g * k)))
    for a, b in zip(V, V[1:]):
        for i in range(N): bm.faces.new((a[i], a[(i + 1) % N], b[(i + 1) % N], b[i]))
    bm.faces.new(V[0]); objeto('tapado', bm, 'malva', 0, .5)
    for s in (-1, 1): objeto('tapado-manga', blanda(x + s * 9.6 - 2.1, x + s * 9.6 + 2.1, y0 + 2.5, y0 + 23, z - 2, z + 2, 1.9, 2.1, .4, .6, 5 + s), 'malva', 0, .5)
    objeto('tapado-cuello', blanda(x - 6, x + 6, y0 - 1.4, y0 + 2.6, z - 3.4, z + 2, 1.8, 2.1, .3, .7, 9), 'piel', 0, .8)
    for i in range(3): objeto('tapado-boton', torno(x + 1.5, z - 5.1, [(0, y0 + 9 + i * 6), (.8, y0 + 9 + i * 6), (.8, y0 + 8.3 + i * 6), (0, y0 + 8.3 + i * 6)], 8), 'bronce', .5, 0)
    objeto('sombrero', torno(x, z, [(7, y0 - 4.3), (7.2, y0 - 4.9), (4.4, y0 - 5.6), (4.1, y0 - 9), (3.2, y0 - 10.2), (0, y0 - 9.6)], 20), 'malva', 0, .5); objeto('sombrero-cinta', torno(x, z, [(4.6, y0 - 5.5), (4.5, y0 - 7)], 20), 'piel', .1, .2)
def virgen(x, y, z):
    objeto('virgen-manto', torno(x, z, [(0, y), (3.5, y), (3.4, y - 1), (2.7, y - 4), (2.5, y - 8), (2.6, y - 10.5), (1.8, y - 12), (1.7, y - 13.6), (1.2, y - 15), (0, y - 15.4)], 16), 'celeste', .45, 0)
    objeto('virgen-tunica', blanda(x - 1.5, x + 1.5, y - 10.6, y - .6, z - 3.2, z, 1, 2), 'blanco', .45, 0); objeto('virgen-cara', blanda(x - 1.05, x + 1.05, y - 14.2, y - 11.8, z - 2, z, .95, 2), 'piel-clara', .4, 0); objeto('virgen-manos', blanda(x - .8, x + .8, y - 9.6, y - 7.4, z - 4, z - 2.4, .6, 2), 'piel-clara', .4, 0)
    bm = tubo([B(x + 2.6 * math.cos(a), y - 14 + 2.6 * math.sin(a), z + .4) for a in np.linspace(0, 6.284, 18)], .25); objeto('virgen-aureola', bm, 'bronce', .7, 0)
def singer():
    """La máquina de coser a pedal: mesa, pie de hierro con volutas, volante, correa, cabezal negro y la tela a medio coser."""
    x, y, z = 1344, 161, ZF - 12; tabla('singer-tapa', x, x + 44, y, y + 2.6, z - 10, z + 9.6, 'madera', .7, .25); tabla('singer-cajon', x + 34, x + 42, y + 2.6, y + 8, z - 9, z + 7, 'madera', .5, .2)
    for a in (x + 5, x + 38):
        for s in (-1, 1): barra('singer-pie', [(a, y + 2.6, z + s * 3), (a, y + 8, z + s * 7), (a, y + 14, z + s * 2.4), (a, y + 19, z + s * 7), (a, F - .4, z + s * 9)], .75, 'oscuro', 6, .35)
        barra('singer-pie', [(a, y + 14, z - 2.4), (a, y + 14, z + 2.4)], .7, 'oscuro'); barra('singer-pie', [(a, y + 8.5 + 3 * math.sin(t), z + 3 * math.cos(t)) for t in np.linspace(0, 6.284, 16)], .5, 'oscuro')
    barra('singer-traba', [(x + 5, y + 17, z + 5), (x + 21, y + 9, z + 5), (x + 38, y + 17, z + 5)], .6, 'oscuro'); barra('singer-traba', [(x + 5, y + 9, z + 5), (x + 21, y + 17, z + 5), (x + 38, y + 9, z + 5)], .6, 'oscuro')
    for i in range(7): barra('singer-pedal', [(x + 13, y + 18.4, z - 8 + i * 2), (x + 28, y + 18.4, z - 8 + i * 2)], .45, 'oscuro', 4)
    c = (x + 34, y + 11, z - 7.4); barra('singer-volante', [(c[0] + 6 * math.cos(t), c[1] + 6 * math.sin(t), c[2]) for t in np.linspace(0, 6.284, 26)], .7, 'oscuro')
    for i in range(5): t = i * 1.2566; barra('singer-rayo', [c, (c[0] + 6 * math.cos(t), c[1] + 6 * math.sin(t), c[2])], .35, 'oscuro', 4)
    objeto('singer-base', blanda(x + 6, x + 34, y - 2, y, z - 4, z + 4, .8, 3), 'negro', .7, 0)
    objeto('singer-brazo', tubo([B(x + 30, y - 2, z), B(x + 30, y - 8, z), B(x + 28.6, y - 11.4, z), B(x + 24, y - 13, z), B(x + 16, y - 13, z), B(x + 10.6, y - 12.2, z), B(x + 9, y - 9, z)], lambda t: 3.1 - 1.7 * min(1, t * 1.7), 12), 'negro', .7, 0)
    objeto('singer-cabeza', blanda(x + 7.3, x + 10.9, y - 14.6, y - 5.5, z - 1.8, z + 1.8, 1.1, 2), 'negro', .7, 0); barra('singer-aguja', [(x + 9, y - 6, z), (x + 9, y - 2, z)], .4)
    for a, b in ((x + 13, x + 25),): tabla('singer-filete', a, b, y - 13.9, y - 13.2, z - 2, z - 1.4, 'bronce', .2, .8)
    objeto('singer-rueda', torno(0, 0, [(0, F + 1), (3.4, F + 1), (3.7, F), (3.4, F - 1), (0, F - 1)], 16), 'negro', .7, 0).data.transform(Matrix.Translation(B(x + 34, y - 9, z)) @ Matrix.Rotation(math.pi / 2, 4, 'Y'))
    objeto('singer-hilo', torno(x + 20, z, [(1.3, y - 14.4), (1.3, y - 17.4), (0, y - 17.4)], 10), 'rojo', 0, .3)
    bm = bmesh.new(); V = [] # el género cae por adelante de la mesa
    for j in range(19):
        s = j / 18 * 31; yy, zz = (y - 2.3 if s < 7 else y - .5, z + 3 - s) if s < 13.4 else (y - .5 + (s - 13.4), z - 10.6); V.append([bm.verts.new(B(x + 7 + i * 1.5 + .5 * noise.noise(Vector((i * .3, j * .2, 1))), yy, zz - (max(0, s - 13.4) * .07) * (1 + math.sin(i * 1.4)))) for i in range(13)])
    for a, b in zip(V, V[1:]):
        for i in range(12): bm.faces.new((a[i], a[i + 1], b[i + 1], b[i]))
    objeto('singer-tela', bm, 'celeste', 0, .4)
def canasto(x, z):
    bm = torno(x, z, [(0, F - .2), (6.4, F - .2), (8.6, F - 6), (9, F - 11), (8.3, F - 11), (7.8, F - 6), (5.8, F - 1.4), (0, F - 1.4)], 24)
    for v in bm.verts: v.co += Vector((v.co.x - x, v.co.y - z, 0)) * .035 * math.sin(math.atan2(v.co.y - z, v.co.x - x) * 12 + v.co.z * 2)
    objeto('canasto', bm, 'mimbre', 0, .9)
    barra('canasto-manija', [(x + 8.7 * math.cos(t), F - 11 - 9 * math.sin(t), z) for t in np.linspace(0, math.pi, 14)], .6, 'mimbre', 6, 0)
    for i, (dx, dz, h, r, t) in enumerate(((-3.4, -2.6, 10.5, 3.8, 'rosa'), (3.4, -1, 10, 3.6, 'azul3'), (0, 3.2, 11, 3.7, 'mostaza'), (13, -4, 2.6, 2.6, 'rosa'))):
        bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=3, radius=1); eje = Vector((math.sin(i * 2), math.cos(i * 3), .6)).normalized()
        for v in bm.verts: v.co = B(x + dx, F - h, z + dz) + v.co * r * (1 + .05 * math.sin(v.co.dot(eje) * 26))
        objeto(f'ovillo-{i}', bm, t, 0, .6)
    barra('ovillo-hebra', [(x + 13 + 2 * t + 2 * math.sin(t * 2), F - .3, z - 5 - t * 1.6 - 2 * math.cos(t * 1.7)) for t in np.linspace(0, 6, 20)], .22, 'rosa', 4, 0)
    for s in (-1, 1): barra('aguja-tejer', [(x - 3 + s, F - 9, z), (x - 3 + s * 7, F - 23, z - 3)], .32, 'metal', 5)
def pila_libros(n, x, z, cuantos, sem):
    r = np.random.default_rng(sem)
    for i in range(cuantos):
        w, d = r.uniform(10, 13), r.uniform(7.5, 9.5); T = Matrix.Translation(B(x, F, z)) @ Matrix.Rotation(r.uniform(-.35, .35), 4, 'Z') @ Matrix.Translation(-B(x, F, z)); y = F - i * 2.5; t = ('rojo', 'azul3', 'mostaza', 'hoja', 'papel')[int(r.integers(0, 5))]
        for nom, q, tt in (('tapa', (x - w / 2, x + w / 2, y - .5, y, z - d / 2, z + d / 2), t), ('hojas', (x - w / 2 + .4, x + w / 2 - .5, y - 2, y - .5, z - d / 2 + .4, z + d / 2 - .4), 'papel'), ('tapa', (x - w / 2, x + w / 2, y - 2.5, y - 2, z - d / 2, z + d / 2), t), ('lomo', (x - w / 2 - .2, x - w / 2 + .5, y - 2.5, y, z - d / 2, z + d / 2), t)): objeto(f'{n}-{nom}', blanda(*q, .15, 9), tt, .05, .2).data.transform(T)
def arma(frente):
    for a in (('gris', (84, 92, 108)), ('bronce', (186, 146, 72), 'liso', .05), ('rojo', (176, 54, 46)), ('bolsa-blanca', (222, 218, 208), 'bolsa', .04), ('naranja', (216, 146, 62), 'bolsa', .06), ('malva', (98, 76, 90), 'pana', .06), ('piel', (150, 126, 108), 'hoja', .16), ('celeste', (110, 146, 200), 'tela', .05),
              ('piel-clara', (226, 198, 168), 'liso', .03), ('negro', (30, 30, 36), 'liso', .08), ('mimbre', (166, 128, 82), 'manta', .14), ('azul3', (74, 116, 170)), ('voile', (214, 206, 192), 'pana', .05), ('crochet', (200, 96, 84), 'tela', .1)): parche(*a)
    x, y = PAR['crochet'] # la manta tejida al crochet: cuadraditos de colores con el borde crudo
    for j in range(8):
        for i in range(8): q = ATLAS['im'][y + j * 12:y + j * 12 + 12, x + i * 12:x + i * 12 + 12]; q[..., :3] = ((200, 80, 80), (230, 190, 80), (90, 140, 190), (120, 170, 100))[(i + j * 3) % 4]; q[3:9, 3:9, :3] = ((236, 226, 200), (170, 60, 70), (236, 226, 200), (226, 180, 90))[(i + j) % 4]; q[0, :, :3] = q[:, 0, :3] = (226, 216, 192)
    HB = frente(351, 373, 132, 183)
    # ---------- el 6 B ----------
    telescopio(); silla_ruedas(223, 38); heladera('heladera-6b', 351, HB, 'blanco', 149.5, 22)
    caja('caja-1', 40, -96, 26, 16, 24, .08, (2.0, 1.1, 2.3, .9)); caja('caja-2', 70, -120, 22, 12, 20, -.15, (2.2, .7, 1.4, 2.0)); pila_libros('pila-1', 112, 40, 6, 4); pila_libros('pila-2', 284, 30, 4, 9)
    for i, (x, z, r) in enumerate(((196, 24, 1.8), (240, 28, 1.6), (250, 16, 1.9), (204, 50, 1.5), (330, 40, 1.7), (92, 26, 1.5))): bollo(f'bollo-{i}', x, z, r, i * 3.)
    # ---------- el pasillo ----------
    carrito(); bolsa('bolsa-1', 700, -100, 9.5, 3.); bolsa('bolsa-2', 716, -92, 7, 8.); caja('caja-3', 500, 50, 24, 14, 20, .1, (2.3, .8, 2.0, 1.6))
    planta('planta-pasillo', 822, 168, 64, 17, 50, ('hoja3', 'hoja', 'hoja2'), 24, 5, 3.1, 82.5); planta('maceta-0', 494, 172, -118, 17, 34, ('hoja3', 'hoja'), 8, 11, 2.9)
    cascotes('cascotes-1', 600, 72, 14, 1); cascotes('cascotes-2', 778, 66, 22, 2); cascotes('cascotes-3', 840, 30, 9, 3)
    cable('cable-1', [B(700 + 5 * math.sin(t * 5), 39 + 26 * t, 6 + 9 * t) for t in np.linspace(0, 1, 16)]); cable('cable-2', [B(612 + 70 * t, 40 + 66 * t * (1 - t) + 2 * math.sin(t * 8), 48 + 14 * t) for t in np.linspace(0, 1, 26)])
    # ---------- el 6 A ----------
    tapado(1065, 133, 56); virgen(1102, 128, ZF - 6); sillon('sillon-6a', 1196, 64, 'rosa', 'rosa', [(1210, 'voile', .15)]); manta('sillon-6a', 1232, 64, 34, 44, -.1, 'crochet')
    cortina('voile-izq', 1114, 19, 2., 'voile', 93); cortina('voile-der', 1165, 19, 7., 'voile', 93); singer(); canasto(1262, -92)
    silla('silla-costura', Matrix.Translation(B(1354, F, 40)) @ Matrix.Rotation(1.9, 4, 'Z')); planta('planta-6a', 1036, 166, -96, 15, 22, ('hoja3', 'hoja'), 8, 21, 2.4)
    cascotes('cascotes-4', 1530, 52, 26, 5); cable('cable-3', [B(1496 + 3 * math.sin(t * 4), 39 + 30 * t, 30 + 5 * t) for t in np.linspace(0, 1, 16)])
