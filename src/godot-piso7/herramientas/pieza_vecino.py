"""La casa de los vecinos, que se fueron apurados: la ventana rota, la silla volcada, la loza en el piso, el mapa sobre la mesa y la
mancha verde que cruza el cuarto. La arma modelar_piezas.py casas, con sus mismas herramientas."""
from __main__ import *
import __main__ as M
from pieza_tomero import cuarto, noche, vela, silla, mesa
VENTANA = (62., 20., 144., 108.); q = np.random.default_rng(23)
cuarto('n', VENTANA, (168, 172, 158), (150, 154, 142), (128, 96, 70), (62, 90, 76), (118, 76, 58), (132, 112, 80), (84, 62, 44), [(.3, .62, .12, .12), (.52, .06, .09, .08), (.06, .72, .1, .09)]); noche('n')
for a in [('sangre-verde', (34, 104, 62), 'liso', .12), ('baba', (96, 236, 140), 'liso', .1), ('loza', (212, 212, 202), 'liso', .04), ('papel', (228, 224, 208), 'liso', .04), ('adobe-oscuro', (112, 82, 58), 'liso', .1), ('vidrio', (176, 204, 224), 'liso', .05), ('caballito', (176, 114, 62), 'madera', .1)]: parche(*a)
def familia(im):
    im[:] = (74, 52, 36); w, h = im.shape[1], im.shape[0]; rect(im, 3, 3, w - 6, h - 6, (122, 160, 180)); rect(im, 3, h // 2 + 2, w - 6, h // 2 - 5, (128, 138, 96))
    for x, a, c in ((8, 13, (150, 60, 50)), (14, 12, (70, 90, 140)), (20, 8, (200, 160, 70))): rect(im, x, h - 4 - a, 4, a, c); rect(im, x, h - 7 - a, 4, 4, (204, 158, 126)); rect(im, x, h - 8 - a, 4, 1, (60, 44, 36))
def el_mapa(im): # el Valle de Uco, con la ruta marcada en rojo
    im[:] = (210, 194, 148); h, w = im.shape[:2]; rect(im, w // 3, 0, 1, h, (180, 162, 118)); rect(im, 2 * w // 3, 0, 1, h, (180, 162, 118)); rect(im, 0, h // 2, w, 1, (180, 162, 118))
    for x in range(w): im[min(h - 1, int(h * .62 + math.sin(x * .2) * 3)), x] = (86, 126, 168)
    for i in range(5): rect(im, 3 + i % 2 * 3, 3 + i * 5, 5, 1, (140, 122, 82)); rect(im, 4 + i % 2 * 3, 2 + i * 5, 3, 1, (140, 122, 82))
    for y in range(3, h - 4): im[y, int(w * .72 + math.sin(y * .3) * 3)] = (196, 42, 40)
    rect(im, int(w * .66), h - 10, 5, 1, (196, 42, 40)); rect(im, int(w * .66), h - 6, 5, 1, (196, 42, 40)); rect(im, int(w * .66) - 1, h - 10, 1, 5, (196, 42, 40)); rect(im, int(w * .66) + 5, h - 10, 1, 5, (196, 42, 40))
def la_nota(im): im[:] = (228, 224, 208); [rect(im, 2, y, int(q.integers(6, im.shape[1] - 4)), 1, (110, 110, 130)) for y in range(3, im.shape[0] - 2, 3)]
cuadro('familia', 28, 27, familia); cuadro('el-mapa', 52, 34, el_mapa); cuadro('la-nota', 16, 20, la_nota)
with en(cosa='ventanaRota'):
    ventana(*VENTANA); c = (103, 58) # el vidrio estallado: quedan las puntas contra el marco
    for i, (a, b) in enumerate((((62, 20), (62, 52)), ((62, 78), (62, 108)), ((62, 108), (92, 108)), ((118, 108), (144, 108)), ((144, 108), (144, 80)), ((144, 44), (144, 20)), ((144, 20), (116, 20)), ((88, 20), (62, 20)))):
        k = q.uniform(.35, .7); p = [(a[0], a[1]), (b[0], b[1]), (a[0] * .5 + b[0] * .5 + (c[0] - (a[0] + b[0]) / 2) * k, a[1] * .5 + b[1] * .5 + (c[1] - (a[1] + b[1]) / 2) * k)]; bm = bmesh.new(); bm.faces.new([bm.verts.new(B(x, y, ZP + .4)) for x, y in p]); obj('vidrio-roto', bm, 'vidrio', suave='hoja', brillo=1., relieve=0)
cortina('cortina-arrancada', 50, 24, 10, 92, 9.); obj('barral', tubo([B(44, 9, ZP - 13), B(100, 11, ZP - 13), B(158, 30, ZP - 16)], 1.2, 6), 'madera', relieve=0)
with en('botiquin', 'botiquin'):
    caja('botiquin', -164, -118, 44, 86, ZP - 13, ZP, 'blanco', 1.4, 6); caja('cruz', -146, -136, 52, 78, ZP - 14.4, ZP - 12, 'rojo', .5, 6); caja('cruz', -154, -128, 60, 70, ZP - 14.4, ZP - 12, 'rojo', .5, 6)
with en(cosa='fotoVecino'):
    n0 = len(OBJ); caja('foto-marco', -88, -44, 30, 72, ZP - 3, ZP, 'oscura', .7); plano('foto', (-86, 32, ZP - 3.4), (40, 0, 0), (0, 38, 0), 'familia', 30); p = B(-66, 30, ZP)
    for o in OBJ[n0:]: o.data.transform(Matrix.Translation(p) @ Matrix.Rotation(-.14, 4, 'Y') @ Matrix.Translation(-p))
with en(cosa='arañazos'):
    for i in range(4): x = -22 + i * 10; obj('surco', tubo([B(x + t * 13 + math.sin(t * 5 + i) * .8, 60 + i * 2 + t * 46, ZP - .3) for t in np.linspace(0, 1, 9)], lambda t: .5 + 1.7 * math.sin(math.pi * min(1, t + .06)), 5), 'adobe-oscuro', relieve=.6)
with en(cosa='alacena'):
    a, b, y0, z = 152, 190, 62, 212
    for x in (a, b - 3): caja('alacena', x, x + 3, y0, F, z, ZP - 1, 'madera', .6, 12)
    caja('alacena', a, b, y0, F, ZP - 3, ZP - 1, 'oscura', .5, 16); caja('alacena', a - 2, b, y0 - 3, y0, z - 2, ZP - 1, 'madera2', .8, 9)
    for y in (90, 116, 142, 168): caja('estante', a + 2, b - 2, y, y + 2.6, z + 1, ZP - 2, 'madera', .5, 12)
    for x, y in ((160, 90), (172, 90), (163, 116), (180, 142)): obj('plato', torno(x, 226, [(0, y), (3, y), (6, y - 6), (5.4, y - 6), (0, y - 1.4)], 14), 'loza')
    n0 = len(OBJ); caja('alacena-puerta', a - 30, a, y0 + 2, 138, z - 2, z, 'madera2', .8, 9); gira(n0, a, z, -.9)
# la mesa del medio: el mapa, la nota y la vela
Y = 138.; mesa(-100, 92, Y, 46, 128)
with en('mapa', 'mapa'): plano('el-mapa', (-74, Y - .5, 112), (76, -1, 5), (5, -.6, -50), 'el-mapa', 9)
with en(cosa='nota'): plano('la-nota', (16, Y - .5, 96), (23, 0, 4), (4, -.4, -27), 'la-nota', 9)
vela(66, 92, Y, 12)
# lo que quedó tirado
n0 = silla(-140, 40, 0.)
for o in OBJ[n0:]: o.data.transform(Matrix.Translation(B(-136, F - 20, 20)) @ Matrix.Rotation(.5, 4, 'Z') @ Matrix.Rotation(math.pi / 2, 4, 'Y') @ Matrix.Translation(-B(-140, 140, 40)))
low = min(v.co.z for o in OBJ[n0:] for v in o.data.vertices)
for o in OBJ[n0:]: o.data.transform(Matrix.Translation((0, 0, -low)))
for i in range(26): x, z, g = q.uniform(20, 170), q.uniform(120, 220), q.uniform(0, 6.3); obj('astilla', blanda(x - 2, x + 2, F - .7, F, z - 1.2, z + 1.2, .2, 3), 'vidrio', brillo=1.); gira(len(OBJ) - 1, x, z, g)
for i in range(9): x, z, g = 120 + q.uniform(-34, 44), 150 + q.uniform(-60, 40), q.uniform(0, 6.3); obj('loza-rota', blanda(x - q.uniform(2, 4), x + 3, F - 1.6, F, z - 2.4, z + 2.4, .5, 3), 'loza'); gira(len(OBJ) - 1, x, z, g)
with en(cosa='juguete'): # el caballito de madera del nene
    n0 = len(OBJ); x, z = 126, 6; caja('caballito', x - 14, x + 12, F - 24, F - 13, z - 4, z + 4, 'caballito', 2.4, 3); o = caja('caballito-cuello', x + 7, x + 15, F - 36, F - 18, z - 3, z + 3, 'caballito', 1.8, 3); caja('caballito-cabeza', x + 10, x + 24, F - 39, F - 31, z - 3, z + 3, 'caballito', 1.8, 3); caja('caballito-montura', x - 6, x + 4, F - 25.4, F - 15, z - 4.8, z + 4.8, 'rojo', .8, 3)
    for a in (-11, 9):
        for b in (-3, 3): obj('caballito-pata', tubo([B(x + a, F - 14, z + b), B(x + a * 1.2, F - 4, z + b)], 1.4, 6), 'caballito')
    for b in (-4.4, 4.4): obj('balancin', tubo([B(x + t, F - 1.6 - (t / 22) ** 2 * 6, z + b) for t in np.linspace(-22, 24, 12)], 1.5, 6), 'rojo')
    gira(n0, x, z, .45)
with en(cosa='mancha'): # la baba: entra por la ventana rota y se va para la puerta
    for i, (x, z, a) in enumerate(((70, 210, 7), (40, 196, 6), (6, 186, 8), (-34, 178, 7), (-70, 160, 9), (-104, 134, 10), (-128, 98, 13), (-104, 60, 9), (-70, 14, 15), (-40, -30, 18), (-14, -80, 22))):
        for k in range(4): dx, dz, s = q.uniform(-a, a) * .8, q.uniform(-a, a) * .6, a * q.uniform(.45, 1); obj('baba', torno(x + dx, z + dz, [(0, F), (s, F - .2), (s * .8, F - .9), (0, F - 1.5)], 12), 'sangre-verde', brillo=.9)
        obj('baba-luz', torno(x, z, [(0, F - 1), (a * .5, F - 1.2), (a * .3, F - 1.9), (0, F - 2.2)], 10), 'baba', emite=.7)
