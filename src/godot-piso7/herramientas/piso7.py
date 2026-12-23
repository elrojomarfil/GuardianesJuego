"""Los muebles del piso 7: qué se saca de la base (lo hecho con cajas) y qué se modela en su lugar."""
from muebles import *
SACA = [ # x0, x1, y0, y1, z0, z1 (y un 1 si son hojas: lo chato de alrededor queda)
    (87, 149, 154, 183.1, 48, 82), (1079, 1141, 154, 183.1, 48, 82),   # sillones
    (100, 119, 93, 181, 70, 82), (174, 192, 93, 181, 70, 82),          # cortinas
    (342.5, 368, 131, 183.1, 57, 84), (1292.5, 1317.5, 131, 183.1, 57, 84), # heladeras
    (259, 281, 173, 183.1, -95, -73),                                  # puf
    (684, 713, 171, 183.1, -106, -80),                                 # bolsas
    (27.5, 54.5, 165, 183.1, -74.5, -51.5), (32.5, 53.5, 169, 183.1, -112.5, -93.5), (1221.5, 1246.5, 167, 183.1, -96.5, -75.5), # cajas
    (1325, 1361, 168, 183.1, 21, 37.5),                                # silla volcada
    (236, 280, 130, 171, 40, 80, 1), (760, 850, 108, 161, 40, 83.5, 1),      # hojas de las plantas
    (470, 518, 150, 173, -135, -100, 1), (822, 870, 150, 173, -135, -100, 1)]
# las ventanas: x, y, ancho, alto y el color de la luna que rebota en esa pieza
VENTANAS = [(118, 100, 56, 46, (.62, .62, 1.)), (1190, 115, 50, 29, (.72, .66, 1.))]
SALIDA_X = 890 # el cartel verde de la escalera
def arma(frente):
    HB, HA = frente(343, 366, 132, 183), frente(1293, 1316, 132, 183)
    sillon('sillon-7b', 88, 60, 'azul', 'azul2', [(100, 'mostaza', .2), (134, 'rosa', -.5)]); sillon('sillon-7a', 1080, 60, 'marron', 'marron2', [])
    manta('sillon-7a', 1123, 66)
    cortina('cortina-izq', 100, 19, 1.); cortina('cortina-der', 174, 18, 5.)
    heladera('heladera-7b', 343, HB, 'blanco', 149.5); heladera('heladera-7a', 1293, HA, 'crema', 151.5)
    # el puf y las bolsas de basura
    bm = torno(270, -84, [(0, F), (8.6, F), (10.6, F - 2), (11, F - 5), (10.2, F - 8), (7.6, F - 10.4), (3.5, F - 10.6), (0, F - 9.4)], 28)
    for v in bm.verts: v.co += Vector((v.co.x - 270, v.co.y + 84, 0)) * .05 * math.sin(math.atan2(v.co.y + 84, v.co.x - 270) * 8) + Vector((0, 0, .6 * noise.noise(v.co * .2)))
    objeto('puf', bm, 'puf')
    bolsa('bolsa-1', 690, -96, 10, 1.); bolsa('bolsa-2', 705, -88, 7.5, 7.)
    caja('caja-1', 28, -74, 26, 17, 22, .06, (2.2, 1.0, 1.9, 1.2)); caja('caja-2', 33, -112, 20, 13, 18, -.12, (1.9, .6, 1.5, 2.1)); caja('caja-3', 1222, -96, 24, 15, 20, .1, (2.4, .9, 2.0, .7))
    silla('silla-volcada', Matrix.Translation(B(1343, F - 7.2, 30)) @ Matrix.Rotation(.25, 4, 'Z') @ Matrix.Rotation(-math.pi / 2, 4, 'Y') @ Matrix.Translation((0, 0, -14)))
    planta('planta-7b', 258, 168, 60, 18, 46, ('hoja', 'hoja2', 'hoja3'), 22, 3, 3.1, 82.5); planta('planta-pasillo', 806, 158, 66, 18, 72, ('hoja3', 'hoja', 'hoja2'), 42, 5, 3.1, 82.5)
    for i, x in enumerate((494, 846)): planta(f'maceta-{i}', x, 172, -118, 17, 34, ('hoja3', 'hoja'), 8, 11 + i, 2.9)
    cascotes('cascotes-1', 1112, 34, 26, 1); cascotes('cascotes-2', 1296, 28, 18, 2); cascotes('cascotes-3', 1440, 62, 22, 3); cascotes('cascotes-4', 668, 74, 9, 4)
    for i, (x, z, r) in enumerate(((1186, 30, 1.9), (1193, 41, 1.5), (718, 60, 1.8), (1390, 47, 1.7), (292, 52, 1.6))): bollo(f'bollo-{i}', x, z, r, i * 3.)
    cable('cable-1', [B(1210 + 66 * t, 40 + 74 * t * (1 - t) + 2 * math.sin(t * 9), 40 + 22 * t) for t in np.linspace(0, 1, 28)]); cable('cable-2', [B(1468 + 3 * math.sin(t * 4), 39 + 34 * t, 30 + 5 * t) for t in np.linspace(0, 1, 16)])
