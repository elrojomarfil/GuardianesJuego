"""El galpón del fumigador (Cap. 2): chapa acanalada, cabriadas de hierro, el banco de trabajo, el tractor viejo, la campera del piloto y
los dos bidones de nafta. La arma modelar_piezas.py casas, con sus mismas herramientas."""
from __main__ import *
import __main__ as M
VENTANA = (62., -7., 138., 14.); q = np.random.default_rng(41)
def chapa(n, w, h, c, zoc):
    im = liso(w, h, c, .04); X = np.arange(w) % 5; im[:, X == 0] *= 1.16; im[:, X == 4] *= .74; im[:, X == 3] *= .88; im[h * 9 // 20] *= .62; im[h * 9 // 20 + 1] *= 1.2
    for _ in range(w // 9): # el óxido que chorrea de los tornillos
        x, y = int(q.integers(0, w)), [2, h * 9 // 20 + 2][int(q.integers(0, 2))]; im[y:y + int(q.integers(5, 26)), x] = (124, 72, 42)
    im[h - 20:] = liso(w, 20, zoc, .1); im[h - 21] *= .6; pinta(n, im)
chapa('g-fondo', WB, HP, (124, 130, 136), (76, 72, 66)); chapa('g-lado', WL, HP, (106, 112, 118), (76, 72, 66)); im = liso(WB, WL, (92, 96, 102), .05); im[:, ::5] *= .72; pinta('g-techo', im)
im = liso(WB, WL, (118, 116, 108), .06); yy, xx = np.mgrid[0:WL, 0:WB]; im[::60] *= .7; im[:, ::62] *= .7
for x, y, a in ((60, 200, 20), (150, 120, 26), (196, 60, 15), (90, 90, 12), (30, 60, 14)): d = np.hypot((xx - x) / 1.5, yy - y) + np.sin(xx * .5) + q.random((WL, WB)) * 2; im[d < a] *= .62; im[d < a * .6] *= .78
pinta('g-piso', im); cascara('g', VENTANA)
for a in [('chapa-luz', (150, 176, 214), 'pana', .05), ('hierro', (72, 76, 84), 'liso', .08), ('oxido', (128, 78, 48), 'liso', .14), ('tambor', (58, 92, 140), 'liso', .07), ('campera', (62, 44, 38), 'liso', .14), ('corderito', (150, 122, 100), 'tela', .14), ('tractor', (164, 54, 40), 'liso', .07), ('goma', (42, 42, 46), 'liso', .12), ('militar', (72, 100, 60), 'liso', .06), ('militar2', (44, 64, 38), 'liso', .06), ('panel', (128, 112, 86), 'madera', .06), ('manguera', (60, 140, 72), 'liso', .05), ('papel', (222, 212, 180), 'liso', .04), ('arpillera', (164, 152, 122), 'tela', .1), ('sangre-verde', (34, 104, 62), 'liso', .12), ('baba', (96, 236, 140), 'liso', .1), ('caja-roja', (156, 42, 32), 'liso', .05), ('laton2', (214, 184, 92), 'liso', .05)]: parche(*a)
caja('chapa-luz', VENTANA[0], VENTANA[2], VENTANA[1], VENTANA[3], ZP + 3, ZP + 4, 'chapa-luz', .3, 9, emite=.8)
for z in (-100, 10, 120, 226): # las cabriadas
    obj('cabriada', tubo([B(-XP, TE + 10, z), B(XP, TE + 10, z)], 2.4, 6), 'hierro')
    for i in range(8): x = -XP + i * 48; obj('cabriada', tubo([B(x, TE + 10, z), B(x + 24, TE + 1, z), B(x + 48, TE + 10, z)], 1.2, 5), 'hierro', relieve=0)
for x in (-XP + 3, XP - 3): caja('columna', x - 4, x + 4, TE, F, 224, 232, 'hierro', .8, 12); caja('columna', x - 4, x + 4, TE, F, 116, 124, 'hierro', .8, 12)
def turnos(im):
    im[:] = (36, 46, 42); w = im.shape[1]
    for i in range(6): x = 4; y = 5 + i * 5; n = int(q.integers(3, 6)); [rect(im, (x := x + int(q.integers(5, 9))) - 5, y, int(q.integers(2, 5)), 2, (188, 194, 184)) for _ in range(n)]
    rect(im, 5, 35, w - 14, 1, (210, 90, 80)); rect(im, 9, 31, w - 24, 3, (214, 206, 190))
def avioneta(im): im[:] = (70, 50, 34); w, h = im.shape[1], im.shape[0]; rect(im, 3, 3, w - 6, h - 6, (160, 178, 194)); rect(im, 3, h - 8, w - 6, 5, (140, 134, 104)); rect(im, 6, h - 13, w - 13, 4, (212, 172, 54)); rect(im, w - 9, h - 18, 3, 6, (212, 172, 54)); rect(im, 9, h - 17, 6, 4, (90, 110, 140)); rect(im, 5, h - 11, 1, 5, (40, 40, 40)); rect(im, 18, h - 18, 3, 9, (60, 50, 44)); rect(im, 18, h - 20, 3, 3, (204, 158, 126))
def vuelo(im): el = im; el[:] = (222, 212, 180); h, w = im.shape[:2]; [rect(im, 0, y, w, 1, (190, 196, 190)) for y in range(4, h, 6)]; [rect(im, x, 0, 1, h, (190, 196, 190)) for x in range(5, w, 7)]; rect(im, 3, h // 2, w - 8, 1, (80, 120, 160)); rect(im, 14, 6, 3, 3, (190, 50, 40)); rect(im, 24, 12, 3, 3, (190, 50, 40))
cuadro('turnos', 52, 38, turnos); cuadro('avioneta', 30, 26, avioneta); cuadro('vuelo', 32, 22, vuelo)
with en(cosa='pizarron'):
    plano('pizarron', (-178, 26, ZP - 3), (80, 0, 0), (0, 58, 0), 'turnos', 12, relieve=.1)
    for a in ((-181, -95, 23, 26), (-181, -95, 84, 87), (-181, -178, 23, 87), (-98, -95, 23, 87)): caja('pizarron-marco', *a, ZP - 5, ZP, 'madera', .7, 10)
obj('clavo', tubo([B(-54, 42, ZP), B(-54, 41, ZP - 7)], 1.2, 6), 'hierro', relieve=0)
with en('campera', 'campera'):
    z = ZP - 8; obj('percha', tubo([B(-76, 52, z), B(-54, 43, z), B(-32, 52, z)], 1, 6), 'madera2', relieve=0)
    obj('campera', blanda(-74, -34, 48, 112, z - 6, z + 6, 5, 3, 1.4, 1.2, 5), 'campera')
    for s in (-1, 1): x = -54 + s * 23; o = obj('manga', blanda(x - 6, x + 6, 50, 106, z - 5, z + 5, 4.6, 3, 1, 1.4, 7 + s), 'campera'); p = B(x, 50, z); o.data.transform(Matrix.Translation(p) @ Matrix.Rotation(-s * .13, 4, 'Y') @ Matrix.Translation(-p))
    obj('cuello', blanda(-67, -41, 45, 56, z - 8.4, z + 4, 4, 2.6, 1, 1.4, 3), 'corderito'); caja('cierre', -54.6, -53.4, 56, 111, z - 8, z - 6, 'metal', .3, 5); caja('parche', -48, -40, 70, 77, z - 8.4, z - 6.4, 'mostaza', .5, 3)
    for x in (-69, -45): caja('bolsillo', x, x + 11, 92, 94, z - 8.2, z - 6.4, 'negro', .3, 4)
with en(cosa='fotoPiloto'): caja('foto-marco', -16, 32, 30, 70, ZP - 3, ZP, 'oscura', .7); plano('foto', (-15, 31, ZP - 3.4), (46, 0, 0), (0, 38, 0), 'avioneta', 30)
# el tablero de herramientas
caja('tablero', 52, 168, 30, 90, ZP - 3, ZP, 'panel', .7, 12)
for x, y, h in ((62, 38, 30), (72, 38, 38), (82, 38, 26)): caja('llave', x, x + 3.4, y, y + h, ZP - 5.4, ZP - 3, 'hierro', .7, 5); obj('llave-boca', torno(0, 0, [(2.4, F), (5, F), (5, F - 2.4), (2.4, F - 2.4), (2.4, F)], 10), 'hierro').data.transform(Matrix.Translation(B(x + 1.7, y + h + 3, ZP - 3)) @ Matrix.Rotation(math.pi / 2, 4, 'X'))
caja('martillo', 100, 103.4, 44, 76, ZP - 6, ZP - 3, 'madera2', .8, 5); caja('martillo', 93, 111, 38, 46, ZP - 8, ZP - 3, 'hierro', 1.4, 4); caja('serrucho', 122, 152, 40, 50, ZP - 4.6, ZP - 3, 'metal', .4, 6); caja('serrucho', 150, 162, 36, 54, ZP - 6, ZP - 3, 'madera2', 1.6, 4)
obj('soga', torno(0, 0, [(7, F), (9, F - 2), (11, F), (9, F + 1.4), (7, F)], 18), 'soga').data.transform(Matrix.Translation(B(136, 70, ZP - 4)) @ Matrix.Rotation(math.pi / 2, 4, 'X'))
with en(cosa='tambor'):
    x, z = -162, 204; obj('tambor', torno(x, z, [(0, F), (21, F), (21, F - 18), (22, F - 19.4), (22, F - 21), (21, F - 22), (21, F - 42), (22, F - 43.4), (22, F - 45), (21, F - 46), (21, F - 63), (22, F - 64), (20, F - 65), (20, F - 62.6), (0, F - 62.6)], 26), 'tambor'); obj('tambor-tapon', torno(x + 9, z - 6, [(3, F - 62), (3, F - 65), (0, F - 65)], 10), 'metal')
    o = caja('tambor-rotulo', x - 13, x + 13, F - 38, F - 26, z - 23, z - 20, 'papel', .3, 4)
    for v in o.data.vertices: v.co.y = z - math.sqrt(max(0, 21.6 ** 2 - (v.co.x - x) ** 2)) + (.4 if v.co.y > z - 21.5 else -.2)
# el banco de trabajo, con la morsa y lo que dejó el fumigador
Y = 134.
with en(cosa='banco'):
    caja('banco', 30, 184, Y, Y + 6, 188, 236, 'madera2', 1.2, 9); caja('banco-estante', 36, 178, 166, 169, 194, 234, 'madera', .6, 12)
    for x in (34, 172):
        for z in (192, 228): caja('banco-pata', x, x + 7, Y + 5, F, z, z + 7, 'madera', .9, 9)
    caja('morsa', 156, 176, Y - 5, Y, 196, 212, 'hierro', 1, 5); caja('morsa', 158, 165, Y - 15, Y - 4, 198, 210, 'hierro', 1, 5); caja('morsa', 169, 175, Y - 15, Y - 4, 198, 210, 'hierro', 1, 5); obj('morsa-tornillo', tubo([B(174, Y - 9, 204), B(186, Y - 9, 204)], 1.4, 7), 'metal', relieve=0)
    for i in range(4): x = 52 + i * 30; obj('bolsa', blanda(x - 13, x + 13, 146, 166, 200, 224, 5, 3, 2, 1.6, i), 'arpillera')
with en('carta', 'carta'): plano('carta', (44, Y - .6, 224), (44, -.4, 3), (3, -.4, -30), 'vuelo', 9)
with en('cartuchos', 'cartuchos'):
    caja('cartuchos', 126, 150, Y - 13, Y, 200, 216, 'caja-roja', .5, 5); caja('cartuchos-banda', 125.6, 150.4, Y - 9.4, Y - 5, 199.4, 201, 'laton2', .3, 5)
for i in range(3): obj('manguera', tubo([B(106 + math.cos(t) * (11 - i * .6), Y - 2 - i * 3 + math.sin(t * 2) * .6, 210 + math.sin(t) * (11 - i * .6)) for t in np.linspace(0, 2 * math.pi, 22)], 1.6, 7), 'manguera', relieve=0)
# el tractor viejo, a la derecha y cerca
with en(cosa='tractor'):
    n0 = len(OBJ); z0, z1 = 40, 92
    caja('capot', 104, 200, 108, 138, z0 + 8, z1 - 8, 'tractor', 5, 6); caja('trompa', 98, 106, 110, 150, z0 + 10, z1 - 10, 'hierro', 2, 6)
    for i in range(7): caja('rejilla', 96.6, 99, 114 + i * 5, 116 + i * 5, z0 + 13, z1 - 13, 'negro', .4, 9)
    caja('motor', 110, 196, 136, 160, z0 + 14, z1 - 14, 'oxido', 2, 8); obj('escape', tubo([B(150, 110, z0 + 16), B(150, 74, z0 + 16), B(153, 70, z0 + 16)], 2.6, 9), 'oxido')
    for z in (z0 + 11, z1 - 11): obj('farol', torno(0, 0, [(0, F), (6, F), (6.4, F - 4), (3, F - 9), (0, F - 9)], 14), 'metal').data.transform(Matrix.Translation(B(102, 106, z)) @ Matrix.Rotation(math.pi / 2, 4, 'Y') @ Matrix.Rotation(math.pi, 4, 'X'))
    for x, z, ra, an in ((126, z0 - 6, 27, 14), (126, z1 + 6, 27, 14)):
        k = len(OBJ); obj('rueda', torno(0, 0, [(ra * .5, F + an / 2), (ra * .86, F + an / 2), (ra, F + an * .34), (ra, F - an * .34), (ra * .86, F - an / 2), (ra * .5, F - an / 2)], 26), 'goma'); obj('llanta', torno(0, 0, [(0, F + an * .2), (ra * .52, F + an * .4), (ra * .52, F - an * .4), (0, F - an * .2)], 20), 'tractor'); obj('maza', torno(0, 0, [(0, F + an * .5), (4, F + an * .46), (4, F - an * .46), (0, F - an * .5)], 12), 'metal')
        for i in range(16): g = i * math.pi / 8; o = obj('taco', blanda(-1.7, 1.7, F - an * .5, F + an * .5, ra - 2, ra + 1.6, .6, 6), 'goma'); o.data.transform(Matrix.Rotation(g, 4, 'Z'))
        for o in OBJ[k:]: o.data.transform(Matrix.Translation(B(x, F - ra - 1.2, z)) @ Matrix.Rotation(math.pi / 2, 4, 'X'))
    gira(n0, 150, 66, .22)
# los bidones de nafta, de chapa
for i, x in enumerate((-116, -78)):
    with en(f'bidon{i + 1}', 'bidon'):
        n0 = len(OBJ); z = 92 + i * 8; caja('bidon', x - 15, x + 15, F - 46, F, z - 7, z + 7, 'militar', 2.4, 4)
        for a, b in ((-1, 1), (1, -1)): obj('bidon-cruz', tubo([B(x + a * 11, F - 40, z - 7.2), B(x + b * 11, F - 8, z - 7.2)], 1.2, 6), 'militar2', relieve=0)
        caja('bidon-marco', x - 13, x + 13, F - 43, F - 41, z - 8, z - 6.6, 'militar2', .5, 6); caja('bidon-marco', x - 13, x + 13, F - 7, F - 5, z - 8, z - 6.6, 'militar2', .5, 6)
        for k in (-3, 0, 3): obj('bidon-manija', tubo([B(x - 11, F - 45, z + k), B(x - 9, F - 51, z + k), B(x + 3, F - 51, z + k), B(x + 5, F - 45, z + k)], 1, 6), 'militar2', relieve=0)
        obj('bidon-tapa', torno(x + 10, z, [(3.6, F - 45), (3.6, F - 50), (0, F - 50.4)], 12), 'metal'); gira(n0, x, z, -.14 + i * .3)
# la lamparita, y la baba que cruza el piso
obj('cable', tubo([B(-30, TE, 96), B(-29.4, 30, 96)], .6, 5), 'negro', relieve=0); obj('portalampara', torno(-29.4, 96, [(2.6, 37), (2.8, 30), (0, 29)], 10), 'negro'); obj('pantalla', torno(-29.4, 96, [(15, 41), (15.4, 40), (4, 31), (3.4, 31)], 20), 'hierro'); obj('lamparita', torno(-29.4, 96, [(2, 36), (4.4, 40), (3.4, 44.4), (0, 46)], 12), 'luz', emite=2.6)
with en(cosa='baba'):
    for x, z, a in ((40, 120, 9), (14, 96, 11), (-14, 66, 10), (-34, 30, 14), (-26, -12, 16), (0, -56, 20)):
        for k in range(4): dx, dz, s = q.uniform(-a, a) * .8, q.uniform(-a, a) * .6, a * q.uniform(.45, 1); obj('baba', torno(x + dx, z + dz, [(0, F), (s, F - .2), (s * .8, F - .9), (0, F - 1.5)], 12), 'sangre-verde', brillo=.9)
        obj('baba-luz', torno(x, z, [(0, F - 1), (a * .5, F - 1.2), (a * .3, F - 1.9), (0, F - 2.2)], 10), 'baba', emite=.7)
