"""La casa de Tomero: adobe a la vista, el quinqué del abuelo sobre la mesa, la radio que sigue hablando sola, la escopeta colgada
arriba del baúl y la mochila en la silla. La arma modelar_piezas.py casas, con sus mismas herramientas."""
from __main__ import *
import __main__ as M
VENTANA = (-150., 26., -80., 104.); q = np.random.default_rng(7)
def adobe(n, w, h, c, ado, zoc, caidos, grietas=0):
    """Revoque pasado con llana, partes caídas que dejan ver las hiladas de adobe, y la humedad que sube del piso. caidos: (x, y, ancho, alto), de 0 a 1."""
    im = liso(w, h, c, .04)
    for _ in range(w * h // 220): x, y = int(q.integers(0, w - 4)), int(q.integers(0, h - 2)); im[y:y + 2, x:x + int(q.integers(5, 16))] *= .95 if q.random() < .5 else 1.045
    for x, y, a, b in caidos:
        x, y, a, b = int(x * w), int(y * h), int(a * w), int(b * h)
        for j in range(b):
            m = 1 + abs(2 * j / b - 1) ** 3 * a * .3 + q.uniform(-1, 1.4); x0, x1 = max(0, int(x + m)), min(w, int(x + a - m))
            if x1 <= x0 or y + j >= h: continue
            im[y + j, max(0, x0 - 1):x1 + 1] = np.array(c) * .72; im[y + j, x0:x1] = np.array(ado) * q.uniform(.95, 1.05)
            if j % 6 == 0: im[y + j, x0:x1] = np.array(ado) * .62
            elif j > 0:
                for k in range(x0 + (j // 6 % 2) * 8, x1, 16): im[y + j, k:k + 1] = np.array(ado) * .62
    for _ in range(grietas):
        x, y = q.uniform(.05, .95) * w, q.uniform(0, .5) * h
        for _ in range(int(q.integers(14, 34))):
            if 0 <= int(x) < w and int(y) < h: im[int(y), int(x)] = np.array(c) * .62
            x += q.uniform(-1.2, 1.2); y += 1
    X = np.arange(w); hh = 12 + np.sin(X * .11) * 3 + np.sin(X * .031) * 5
    for x in X: k = int(hh[x]); im[h - k:, x] = np.array(zoc) * q.uniform(.92, 1.05); im[h - k - 1, x] = np.array(zoc) * 1.25
    pinta(n, im)
def cuarto(k, ven, c, lado, ado, zoc, piso, cana, viga, caidos):
    """Las cuatro paredes, el piso de ladrillo y el techo de cañas con sus rollizos."""
    adobe(k + '-fondo', WB, HP, c, ado, zoc, caidos, 3); adobe(k + '-lado', WL, HP, lado, ado, zoc, [(.55, .3, .14, .16), (.2, .55, .1, .12)], 3)
    im = liso(WB, WL, piso, .1); a, b = 21, 11
    for j in range(0, WL, b):
        im[j:j + 1] *= .5
        for i in range(-a, WB, a):
            x = i + (j // b % 2) * a // 2; im[j + 1:j + b, max(0, x):max(0, x + a)] *= q.uniform(.8, 1.12)
            if 0 <= x < WB: im[j:j + b, x] *= .5
    pinta(k + '-piso', im); im = liso(WB, WL, cana, .1); im[:, ::4] *= .5; im[:, 1::4] *= 1.12; pinta(k + '-techo', im); cascara(k, ven); parche(k + '-viga', viga, 'madera', .12)
    for i in range(5): z = -150 + i * 88; obj('rollizo', tubo([B(x, TE + 5 + math.sin(x * .03 + i) * .7, z) for x in np.linspace(-XP, XP, 14)], 5.4, 9), k + '-viga')
def noche(k, luz=True):
    c = cielo(160, 110, (9, 11, 28), (28, 38, 62)); yy, xx = np.mgrid[0:110, 0:160]; c = c + np.clip(1 - np.hypot((xx - 96) / 1.7, yy - 40) / 34, 0, 1)[..., None] * np.array((6, 74, 44)) # el portal, atrás de la cordillera
    for i in range(160):
        a = int(66 - abs(math.sin(i * .05 + 1)) * 24 - math.sin(i * .21) * 3); c[a:, i] = (22, 26, 44); n = max(0, int((60 - a) * .6)); c[a:a + n, i] = np.array((150, 164, 196)) * (.6 + .4 * ((i * 5 + a) % 3 > 0)); s = 84 + int(math.sin(i * .4) * 2 + (i * 7 % 3)); c[s:, i] = (10, 16, 18)
        if i % 5 == 0: c[92:, i] = (18, 30, 22)
    pinta('cielo-' + k, c); plano('cielo', (-330, -130, 760), (560, 0, 0), (0, 330, 0), 'cielo-' + k, emite=.75)
def frasco(x, z, y, c, alto=15): obj('frasco', torno(x, z, [(0, y), (5.4, y), (5.8, y - 1.4), (5.8, y - alto + 3), (4.4, y - alto), (0, y - alto)], 14), c, brillo=.5); obj('frasco-tapa', torno(x, z, [(4.8, y - alto + .4), (4.8, y - alto - 2.2), (0, y - alto - 2.4)], 14), 'crema')
def vela(x, z, y, alto=11): obj('vela-plato', torno(x, z, [(0, y), (6.4, y), (7, y - 1.6), (0, y - 1.2)], 14), 'metal'); obj('vela', torno(x, z, [(3, y - 1), (2.8, y - alto + 1), (2, y - alto), (0, y - alto + .6)], 10), 'crema', brillo=.2); obj('llama', torno(x, z, [(0, y - alto), (1.5, y - alto - 2.4), (1.2, y - alto - 4.4), (0, y - alto - 8)], 8), 'foquito', emite=2.4)
def silla(x, z, g, asiento='soga'):
    n0 = len(OBJ); a, y = 21, 139
    for i in (-1, 1):
        obj('silla-pata', tubo([B(x + i * (a - 2), F, z - 17), B(x + i * (a - 2.4), y, z - 16)], 1.9, 8), 'madera'); obj('silla-pata', tubo([B(x + i * (a - 2), F, z + 17), B(x + i * (a - 2.4), y, z + 16), B(x + i * (a - 3), 92, z + 20)], 2, 8), 'madera')
        obj('silla-palo', tubo([B(x + i * (a - 2.2), 163, z - 16), B(x + i * (a - 2.2), 163, z + 16)], 1.1, 6), 'madera')
    for y1 in (98, 111, 124): obj('silla-respaldo', blanda(x - a + 3, x + a - 3, y1 - 3, y1 + 3, z + 17, z + 19.4, 1, 5), 'madera2')
    obj('silla-asiento', blanda(x - a, x + a, y - 2.6, y + 2, z - 18, z + 18, 2, 4, .4), asiento); obj('silla-palo', tubo([B(x - a + 2, 158, z - 16.4), B(x + a - 2, 158, z - 16.4)], 1.1, 6), 'madera'); gira(n0, x, z, g); return n0
def mesa(x0, x1, y, z0, z1, t='madera2', p='madera'):
    for x in (x0 + 4, x1 - 9):
        for z in (z0 + 4, z1 - 9): caja('mesa-pata', x, x + 5, y + 3, F, z, z + 5, p, .9, 9)
    caja('mesa', x0, x1, y, y + 4, z0, z1, t, 1.2, 8); caja('mesa', x0 + 5, x1 - 5, y + 4, y + 11, z0 + 6, z0 + 8, p, .5, 12)

cuarto('t', VENTANA, (184, 150, 110), (168, 134, 98), (136, 94, 64), (116, 58, 44), (138, 78, 56), (150, 118, 72), (96, 68, 44), [(.55, .52, .13, .14), (.04, .05, .07, .1), (.78, .8, .09, .1)]); noche('t')
for a in [('membrillo', (170, 66, 38), 'liso', .05), ('durazno', (206, 142, 52), 'liso', .05), ('mimbre', (150, 120, 74), 'manta', .12), ('botella', (56, 88, 68), 'liso', .05), ('paja', (198, 162, 98), 'tela', .12), ('bronce', (180, 138, 66), 'liso', .06), ('lona', (170, 122, 74), 'tela', .1), ('lona2', (122, 82, 48), 'tela', .1), ('oliva', (76, 98, 66), 'tela', .1), ('fierro', (104, 106, 114), 'liso', .08), ('ajo', (216, 206, 184), 'liso', .06), ('caja-roja', (156, 42, 32), 'liso', .05), ('nogal', (118, 72, 42), 'madera', .1), ('dial', (255, 186, 96), 'liso', .02)]: parche(*a)
def foto_abuelo(im): # con la pala, en la acequia
    im[:] = (72, 46, 28); w, h = im.shape[1], im.shape[0]; rect(im, 3, 3, w - 6, h - 6, (176, 144, 98)); rect(im, 3, h - 13, w - 6, 10, (132, 102, 66)); rect(im, 3, h - 10, w - 6, 2, (96, 72, 46)); c = (62, 44, 30)
    for a in ((11, 9, 9, 1), (13, 7, 5, 3), (13, 10, 5, 4), (12, 14, 7, 9), (12, 23, 2, 6), (16, 23, 2, 6), (21, 9, 1, 20), (20, 27, 3, 4)): rect(im, *a, c)
def almanaque(im): im[:] = (214, 204, 180); w = im.shape[1]; rect(im, 0, 0, w, 6, (172, 52, 42)); [rect(im, 2, 9 + i * 4, w - 4, 1, (120, 110, 96)) for i in range(4)]; rect(im, 12, 17, 4, 3, (196, 50, 40))
cuadro('abuelo', 30, 36, foto_abuelo); cuadro('almanaque', 19, 25, almanaque)
def jarapa(w, h):
    im = liso(w, h, (150, 60, 44), .08)
    for i, c in enumerate(((200, 150, 60), (60, 90, 110), (220, 210, 180)) * 5): x = 8 + i * (w - 12) // 15; im[:, x:x + 4] = np.array(c) * (.94 + .1 * r.random((h, min(4, w - x), 1)))
    return im
pinta('jarapa', jarapa(120, 46))
with en(cosa='ventana'): ventana(*VENTANA)
cortina('cortina', -166, 30, 16, 118, 3.); obj('barral', tubo([B(x, 17, ZP - 13) for x in np.linspace(-172, -62, 8)], 1.2, 6), 'madera', relieve=0)
with en(cosa='foto'): caja('foto-marco', -40, 8, 26, 82, ZP - 3, ZP, 'oscura', .7); plano('foto', (-39, 27, ZP - 3.4), (46, 0, 0), (0, 54, 0), 'abuelo', 30)
with en(cosa='calendario'): plano('almanaque', (18, 38, ZP - 1.4), (28, 0, 0), (.8, 37, 0), 'almanaque', 12)
with en(cosa='sombrero'): # el de paja, en su clavo
    n0 = len(OBJ); obj('ala', torno(0, 0, [(21, F), (22, F - 1), (11, F - 3), (10.4, F - 3)], 26), 'paja'); obj('copa', torno(0, 0, [(11, F - 2), (10, F - 13), (7, F - 16), (0, F - 15)], 22), 'paja'); obj('cinta', torno(0, 0, [(11.4, F - 3), (11, F - 7)], 22), 'rojo')
    for o in OBJ[n0:]: o.data.transform(Matrix.Translation(B(106, 48, ZP - 2)) @ Matrix.Rotation(.2, 4, 'Y') @ Matrix.Rotation(math.pi / 2 - .18, 4, 'X'))
# la ristra de ajos
obj('piolin', tubo([B(-58, TE + 6, 214), B(-58, 46, 214)], .5, 5), 'soga', relieve=0)
for i in range(9): g = i * 2.4; obj('ajo', torno(-58 + math.cos(g) * 3.6, 214 + math.sin(g) * 3.6, [(0, 34 + i * 4.2), (3.6, 33 + i * 4.2), (4, 30 + i * 4.2), (1.2, 27 + i * 4.2), (0, 26 + i * 4.2)], 10), 'ajo')
# la escopeta del abuelo, en dos clavos arriba del baúl
for x in (84, 158): obj('clavo', tubo([B(x, 106, ZP), B(x, 105, ZP - 9), B(x, 101, ZP - 10)], 1.1, 6), 'fierro', relieve=0)
with en('escopeta', 'escopeta'):
    n0 = len(OBJ); z = ZP - 7
    for d in (-1.5, 1.5): obj('cano', tubo([B(100, 99, z + d), B(184, 99, z + d)], 1.6, 8), 'fierro')
    caja('bascula', 88, 104, 95.6, 103, z - 2.6, z + 2.6, 'gris', 1.1, 4); caja('guardamano', 108, 134, 100, 104, z - 2.6, z + 2.6, 'nogal', 1.3, 6)
    o = obj('culata', blanda(56, 90, 97, 107, z - 2.4, z + 2.4, 2, 4), 'nogal')
    for v in o.data.vertices: k = max(0, 90 - v.co.x) / 34; v.co.z -= k * 9 - (v.co.z - (F - 102)) * k * .5
    obj('guardamonte', tubo([B(90, 103, z), B(92, 108, z), B(98, 108, z), B(101, 103, z)], .7, 6), 'gris', relieve=0); obj('gatillo', tubo([B(95, 103, z), B(94.4, 106.4, z)], .6, 5), 'gris', relieve=0)
# el baúl, con la vela y la caja de cartuchos
caja('baul', 66, 176, 146, F - 1, 196, 237, 'oscura', 1.4, 8); o = obj('baul-tapa', blanda(64, 178, 136, 148, 194, 238, 5, 5), 'madera')
for x in (82, 154): caja('baul-herraje', x, x + 6, 135.4, F - 1, 193, 196.4, 'fierro', .6, 8)
caja('baul-cierre', 116, 126, 144, 155, 192.6, 196, 'bronce', .8, 4); vela(160, 214, 136.4, 13)
with en('escopeta'):
    caja('cartuchos', 90, 112, 126, 136.4, 206, 222, 'caja-roja', .5, 5)
    for i in range(4): obj('cartucho', torno(94 + i * 4.8, 211, [(1.9, 126.4), (1.9, 123), (0, 123)], 8), 'bronce')
# el aparador con los frascos de dulce
cajonera('aparador', -166, -72, 128, 204, 236, 2, 'madera', 'madera2')
with en(cosa='dulces'):
    for i, c in enumerate(('membrillo', 'durazno', 'membrillo', 'durazno', 'membrillo')): frasco(-152 + i * 16, 220 - (i % 2) * 5, 128, c, 15 + (i % 2) * 5)
with en(cosa='pala'):
    obj('pala-mango', tubo([B(180, 62, 232), B(174, 146, 212)], 1.7, 8), 'madera2'); obj('pala-punio', tubo([B(174, 62, 233), B(186, 61, 231)], 1.8, 8), 'madera2'); o = obj('pala-hoja', blanda(162, 184, 144, 180, 206, 208.4, 1, 4), 'fierro')
    for v in o.data.vertices: k = max(0, (F - v.co.z) - 166) / 14; v.co.x = 173 + (v.co.x - 173) * (1 - k * k * .8); v.co.y -= (v.co.x - 173) ** 2 * .012
# la mesa, cerca: la radio, el quinqué, el mate y la pava; abajo, la damajuana
Y = 138.; mesa(-186, -46, Y, 24, 92); plano('jarapa', (-196, F - .5, 116), (172, 0, 0), (0, 0, -120), 'jarapa', 12)
with en(cosa='radio'):
    caja('radio', -172, -122, Y - 31, Y, 52, 76, 'nogal', 3, 5); caja('radio-parlante', -168, -147, Y - 26, Y - 5, 50.8, 53, 'paja', .8, 5)
    for i in range(6): caja('radio-rejilla', -166 + i * 3.4, -165 + i * 3.4, Y - 26, Y - 5, 50.2, 51.4, 'oscura', .2, 9)
    caja('radio-frente', -143, -126, Y - 26, Y - 15, 50.8, 53, 'negro', .5, 6)
    with en('dial'): caja('dial', -141.4, -127.6, Y - 24.4, Y - 16.6, 50, 51.6, 'dial', .3, 6, emite=1.25); caja('aguja', -136, -135.2, Y - 24.4, Y - 16.6, 49.4, 50.4, 'rojo', .1, 6, emite=.9)
    for x in (-139, -130): n0 = len(OBJ); obj('perilla', torno(0, 0, [(0, F), (3, F), (2.6, F - 3), (0, F - 3)], 12), 'oscura'); [o.data.transform(Matrix.Translation(B(x, Y - 8, 52)) @ Matrix.Rotation(math.pi / 2, 4, 'X')) for o in OBJ[n0:]]
    obj('antena', tubo([B(-126, Y - 31, 72), B(-112, Y - 66, 78)], .6, 6), 'metal', relieve=0)
with en(cosa='quinque'):
    x, z = -98, 62; obj('quinque', torno(x, z, [(0, Y), (8.4, Y), (8, Y - 2), (3, Y - 4), (3, Y - 7), (8, Y - 10), (8.4, Y - 14), (4, Y - 17), (4, Y - 20), (0, Y - 20)], 18), 'bronce', brillo=.4)
    obj('mecha', torno(x, z, [(1.6, Y - 19), (1.6, Y - 23), (0, Y - 23)], 8), 'oscura'); obj('llama', torno(x, z, [(0, Y - 22), (2.4, Y - 26), (2, Y - 30), (0, Y - 37)], 10), 'foquito', emite=2.8)
    for i in range(8): g = i * math.pi / 4; obj('tubo', tubo([B(x + math.cos(g) * a, y, z + math.sin(g) * a) for a, y in ((4.6, Y - 20), (6, Y - 27), (4.4, Y - 36), (3.6, Y - 46))], .28, 4), 'blanco', relieve=0, brillo=.8)
    obj('tubo-aro', torno(x, z, [(3.8, Y - 45.6), (3.8, Y - 46.6)], 16), 'blanco'); obj('manija', tubo([B(x + math.cos(t) * 10, Y - 26 - math.sin(t) * 24, z) for t in np.linspace(0, math.pi, 13)], .6, 6), 'bronce', relieve=0)
with en(cosa='mate'):
    obj('mate', torno(-70, 46, [(0, Y), (3, Y), (5.8, Y - 3.6), (6.2, Y - 8), (4.8, Y - 12), (5.1, Y - 13), (4.2, Y - 13), (3.8, Y - 11), (0, Y - 11)], 16), 'cuero'); obj('yerba', torno(-70, 46, [(4, Y - 11.4), (0, Y - 12.2)], 12), 'verdes'); obj('bombilla', tubo([B(-69, Y - 9, 46), B(-66.6, Y - 19, 45), B(-62.4, Y - 22, 43.6)], .65, 6), 'metal', relieve=0)
obj('pava', torno(-62, 76, [(0, Y), (9, Y), (10.4, Y - 4), (9, Y - 12), (4, Y - 15), (4, Y - 16.4), (0, Y - 18.4)], 18), 'fierro'); obj('pava-pico', tubo([B(-53, Y - 6, 74), B(-46, Y - 14, 71)], 1.5, 7), 'fierro', relieve=0); obj('pava-manija', tubo([B(-62 + math.cos(t) * 8, Y - 15 - math.sin(t) * 10, 76) for t in np.linspace(.2, math.pi - .2, 9)], .8, 6), 'oscura', relieve=0)
with en(cosa='damajuana'): x, z = -128, 62; obj('damajuana', torno(x, z, [(0, F), (13, F), (17, F - 5), (17.4, F - 17), (12, F - 25), (5, F - 28), (5, F - 30)], 20), 'mimbre'); obj('damajuana-cuello', torno(x, z, [(4, F - 29), (3.4, F - 38), (4.2, F - 39), (4.2, F - 41), (0, F - 41)], 14), 'botella', brillo=.5)
# la silla con la mochila
silla(162, 66, -.35)
with en('mochila', 'mochila'):
    n0 = len(OBJ); x, z, y = 162, 64, 136.6; obj('mochila', blanda(x - 17, x + 17, y - 38, y, z - 9, z + 11, 6, 3, 1.6, .7, 4), 'lona'); obj('mochila-tapa', blanda(x - 18, x + 18, y - 41, y - 24, z - 11, z + 12, 5, 3, 1, .5, 8), 'lona2'); obj('mochila-bolsillo', blanda(x - 11, x + 11, y - 18, y - 3, z - 14, z - 7, 3, 3, 1, .4, 2), 'lona2')
    for i in (-9, 9): caja('mochila-correa', x + i - 1.6, x + i + 1.6, y - 34, y - 16, z - 12.4, z - 10, 'cuero', .5, 4); caja('hebilla', x + i - 2.4, x + i + 2.4, y - 20, y - 16.4, z - 13.4, z - 11.6, 'bronce', .5, 3)
    o = obj('bolsa-dormir', torno(0, 0, [(0, F + 22), (6.6, F + 22), (7.2, F + 20), (7.2, F - 20), (6.6, F - 22), (0, F - 22)], 16), 'oliva'); o.data.transform(Matrix.Translation(B(x, y - 47, z + 2)) @ Matrix.Rotation(math.pi / 2, 4, 'Y'))
    for i in (-12, 12): o = obj('bolsa-correa', torno(0, 0, [(7.5, F + 1.4), (7.5, F - 1.4)], 16), 'cuero'); o.data.transform(Matrix.Translation(B(x + i, y - 47, z + 2)) @ Matrix.Rotation(math.pi / 2, 4, 'Y'))
    gira(n0, x, z, -.3)
