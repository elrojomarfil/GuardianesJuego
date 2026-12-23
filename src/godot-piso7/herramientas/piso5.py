"""Los muebles del piso 5: el 5 B de la pareja, el pasillo inundado y el 5 A, la casa de Espe (ver piso7.py)."""
from muebles import *
SACA = [ # x0, x1, y0, y1, z0, z1 (y un 1 si son hojas: lo chato de alrededor queda)
    (103, 119, 93, 181, 70, 82),                                        # la cortina que quedó en su lugar
    (275.5, 291.5, 176, 183.1, 23.5, 38.5),                             # almohadón en el piso
    (267, 283, 151, 183.1, -122.5, -108.5),                             # la silla de adelante
    (789, 823, 123, 171, 40, 80, 1), (479, 509, 147, 171, -134, -100, 1), (835, 865, 147, 171, -134, -100, 1), # hojas de las plantas
    (1075, 1141, 153, 183.1, 48, 82),                                   # el sillón azul, con el conejo y la manta
    (1177.5, 1190.5, 93, 161, 70, 82), (1239.5, 1252.5, 93, 161, 70, 82), # cortinas
    (1359.5, 1382.5, 131, 183.1, 57, 84),                               # heladera
    (1243.5, 1258.5, 151, 183.1, 37, 52), (1289.5, 1304.5, 151, 183.1, 65, 80), (1339.5, 1354.5, 167, 183.1, 29, 45)] # sillas de la mesa
SACA_TIPOS = ['torcido'] # el sillón corrido del 5 B
VENTANAS = [(118, 100, 56, 46, (.62, .66, 1.)), (1190, 100, 50, 44, (.7, .68, .95))]
SALIDA_X = 890
def rota(x, z, a): return Matrix.Translation(B(x, F, z)) @ Matrix.Rotation(a, 4, 'Z') @ Matrix.Translation(-B(x, F, z))
def peluche(x, y, z):
    """El conejo de Espe, sentado en el sillón."""
    o = lambda n, *q: objeto('conejo-' + n, blanda(*q, 9, 1.2, .3, .25, 3), 'peluche', 0, .5)
    o('cuerpo', x - 3.4, x + 3.4, y - 8.5, y, z - 3, z + 3); o('cabeza', x - 2.9, x + 2.9, y - 14, y - 8, z - 3.2, z + 2.6)
    for s in (-1, 1): o('pata', x + s * 2.6 - 1.4, x + s * 2.6 + 1.4, y - 2.6, y, z - 7, z - 1); o('brazo', x + s * 3.8 - 1.1, x + s * 3.8 + 1.1, y - 7.6, y - 2.6, z - 2.4, z + .4); o('oreja', x + s * 1.6 - .9, x + s * 1.6 + .9, y - 21 + (s > 0) * 2, y - 13, z - .7, z + 1); objeto('conejo-ojo', blanda(x + s * 1.3 - .45, x + s * 1.3 + .45, y - 11.8, y - 10.8, z - 3.6, z - 2.8, .4, 2), 'oscuro', .6, 0)
def arma(frente):
    for a in (('verde', (84, 106, 98)), ('verde2', (96, 120, 110)), ('jean', (62, 88, 132)), ('jean2', (74, 104, 154)), ('peluche', (232, 226, 222), 'pana', .05), ('lila', (180, 150, 162), 'pana', .06), ('sol', (222, 168, 88), 'pana', .06), ('nene', (184, 74, 84), 'manta', .1)): parche(*a)
    HA = frente(1360, 1382, 132, 183)
    # ---------- el 5 B: lo que quedó de la noche de la pareja ----------
    sillon('sillon-5b', 206, 66, 'verde', 'verde2', [(216, 'mostaza', .3)]); T = rota(240, 60, .12)
    for o in OBJ:
        if o.name.startswith('sillon-5b'): o.data.transform(T)
    o = objeto('almohadon-caido', blanda(-7.5, 7.5, F - 7, F + 7, -2.2, 2.2, 2, 1.3, 2.4, .35, 21), 'mostaza', 0, .5); o.data.transform(Matrix.Translation(B(283, F - 3, 31)) @ Matrix.Rotation(1.35, 4, 'X') @ Matrix.Rotation(.4, 4, 'Y'))
    cortina('cortina-5b', 104, 17, 3., 'lila', 93); silla('silla-cena', Matrix.Translation(B(272, F - 6.8, -118)) @ Matrix.Rotation(.5, 4, 'Z') @ Matrix.Rotation(math.pi / 2, 4, 'Y') @ Matrix.Translation((0, 0, -13)))
    cascotes('vidrios', 322, 40, 12, 4); cable('cable-tele', [B(330 + 26 * math.sin(t * 2.2), F - .5, 60 - 24 * t) for t in np.linspace(0, 1, 18)])
    # ---------- el pasillo inundado ----------
    planta('planta-pasillo', 806, 168, 60, 17, 54, ('hoja3', 'hoja', 'hoja2'), 26, 5, 3.1, 82.5)
    for i, x in enumerate((494, 850)): planta(f'maceta-{i}', x, 172, -118, 17, 34, ('hoja3', 'hoja'), 8, 31 + i, 2.9)
    bolsa('bolsa-1', 520, 44, 8, 4.); bolsa('bolsa-2', 533, 52, 6, 9.); caja('caja-1', 540, 48, 22, 11, 18, .12, (2.3, 2.0, 2.2, 1.8)); cascotes('cascotes-1', 690, 70, 20, 7); cascotes('cascotes-2', 830, 66, 16, 8)
    cable('cable-1', [B(646 + 4 * math.sin(t * 5), 39 + 34 * t, 20 + 8 * t) for t in np.linspace(0, 1, 16)])
    # ---------- el 5 A: la casa de Espe ----------
    sillon('sillon-5a', 1076, 64, 'jean', 'jean2', [(1130, 'mostaza', -.3)]); peluche(1090, F - 15.6, 62); manta('sillon-5a', 1114, 64, 30, 44, .15, 'nene')
    cortina('cortina-a', 1177, 15, 2., 'sol', 93); cortina('cortina-b', 1240, 15, 8., 'sol', 93); heladera('heladera-5a', 1360, HA, 'crema', 149.5, 22)
    for i, (x, z, g) in enumerate(((1251, 44, 0.), (1297, 74, .1))): silla(f'silla-{i}', Matrix.Translation(B(x, F, z)) @ Matrix.Rotation(g, 4, 'Z'))
    silla('silla-caida', Matrix.Translation(B(1347, F - 7.2, 36)) @ Matrix.Rotation(-.3, 4, 'Z') @ Matrix.Rotation(-math.pi / 2, 4, 'Y') @ Matrix.Translation((0, 0, -14)))
    cascotes('cascotes-3', 1430, 58, 10, 9); bollo('bollo-1', 1222, 34, 1.6, 2.); bollo('bollo-2', 1420, 40, 1.8, 5.)
