"""Los muebles del 1er piso: el taller de don Rubén y el pasillo (ver piso7.py)."""
from muebles import *
SACA = [ # x0, x1, y0, y1, z0, z1 (y un 1 si son hojas: lo chato de alrededor queda)
    (789, 823, 131, 171, 42, 82, 1), (479, 509, 149, 171, -134, -100, 1), (835, 865, 149, 171, -134, -100, 1), # hojas de las plantas
    (493.5, 516.5, 158, 183.1, 47.5, 68.5),                             # cajas
    (639, 655, 151, 183.1, 59.5, 73.5),                                 # silla
    (107.5, 136.5, 168.5, 183.1, 49.5, 68.5)]                           # bolsas de cemento
VENTANAS = [(118, 115, 56, 31, (.62, .66, 1.))]
SALIDA_X = 890
def arma(frente):
    for a in (('cemento', (176, 170, 156), 'tela', .05), ('azul3', (70, 98, 146)), ('trapo', (150, 88, 60), 'pana', .1), ('lona', (92, 104, 84), 'tela', .08), ('goma', (34, 34, 38), 'liso', .06)): parche(*a)
    # bolsas de cemento apiladas, infladas de verdad
    for i, (x, y, z, g) in enumerate(((108, 0, 50, .04), (110, 7, 52, -.07), (109, 14, 51, .1))):
        T = Matrix.Translation(B(x + 13, F, z + 8)) @ Matrix.Rotation(g, 4, 'Z') @ Matrix.Translation(-B(x + 13, F, z + 8)); objeto(f'cemento-{i}', blanda(x, x + 27, F - y - 7.6, F - y, z, z + 17, 2.6, 2.1, .8, .5, i * 4.), 'cemento', 0, .3).data.transform(T); objeto(f'cemento-faja-{i}', blanda(x + 8, x + 19, F - y - 6.4, F - y - 1.6, z - .75, z - .3, .3, 3), 'azul3', 0, .2).data.transform(T)
    # una cubierta apoyada, un trapo sobre el banco, una lona sobre lo que está a medio arreglar
    bm = tubo([B(430 + 11 * math.cos(a), F - 11.6 + 11 * math.sin(a), 44) for a in np.linspace(0, 6.284, 30)], 3.3, 8); objeto('cubierta', bm, 'goma', .15, .6)
    objeto('trapo', blanda(256, 269, 156.8, 158.2, 56, 66, .6, 1.4, .3, 1.1, 5), 'trapo', 0, .5)
    objeto('lona', blanda(38, 74, F - 17, F, 48, 72, 6, 2.1, 1.4, 1.8, 8), 'lona', 0, .5)
    cable('cable-1', [B(300 + 40 * t + 6 * math.sin(t * 7), F - .4, 20 + 26 * math.sin(t * 3)) for t in np.linspace(0, 1, 30)], .55); cable('cable-2', [B(262 + 5 * math.sin(t * 3), 60 + 78 * t, 80) for t in np.linspace(0, 1, 16)])
    cascotes('viruta', 236, 40, 24, 3); cascotes('viruta-2', 150, 34, 12, 4)
    # el pasillo
    caja('caja-1', 494, 48, 23, 13, 20, .08, (2.2, .9, 2.0, 1.2)); caja('caja-2', 520, 54, 17, 11, 15, -.2, (1.9, .7, 1.6, 2.2)); silla('silla-pasillo', Matrix.Translation(B(648, F, 66)) @ Matrix.Rotation(-.2, 4, 'Z'))
    planta('planta-pasillo', 806, 168, 62, 16, 46, ('hoja3', 'hoja', 'hoja2'), 22, 15, 3., 82.5)
    for i, x in enumerate((494, 850)): planta(f'maceta-{i}', x, 172, -118, 15, 28, ('hoja3', 'hoja'), 7, 41 + i, 2.7)
    cascotes('cascotes-1', 726, 68, 20, 5); cable('cable-3', [B(610 + 40 * t, 40 + 50 * t * (1 - t), 44 + 10 * t) for t in np.linspace(0, 1, 22)])
