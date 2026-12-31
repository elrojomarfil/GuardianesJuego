"""Los muebles de la planta baja: el hall del edificio de Josefa y Espe, España 1224, con lo que sale del ascensor (ver piso7.py)."""
from muebles import *
SACA = [ # x0, x1, y0, y1, z0, z1 (y un 1 si son hojas: lo chato de alrededor queda)
    (388, 426, 113, 171, 36, 80, 1), (503, 537, 131, 171, 42, 82, 1), (819, 853, 129, 171, 42, 82, 1), (193, 227, 149, 171, -138, -100, 1), (673, 707, 149, 171, -138, -100, 1), # hojas de las plantas
    (417, 465, 153, 183.1, 48, 82),                                     # sillón
    (321, 337, 151, 183.1, 63, 78)]                                     # la silla del portero
VENTANAS = [(28, 90, 116, 80, (.6, .64, 1.))]
SALIDA_X = 890
def raiz(n, x, y, sx, sy, largo, sem):
    """Una raíz de carne que sale de la cabina y se agarra del mármol, cada vez más fina."""
    pts = []; q = np.array([x, y], float); a = math.atan2(sy, sx)
    for i in range(int(largo)): a += .5 * noise.noise(Vector((i * .23, sem, 0))); q = q + np.array([math.cos(a), math.sin(a)]) * 2; q[1] = min(q[1], F - .6); pts.append(B(q[0], q[1], ZF - 2.2 - 1.6 * noise.noise(Vector((i * .3, sem, 4)))))
    objeto(n, tubo(pts, lambda t: (2.9 * (1 - t) ** .8 + .35) * (1 + .16 * math.sin(t * 40 + sem)), 7), 'carne', .75, .6)
def arma(frente):
    for a in (('cuero', (104, 58, 46), 'liso', .07), ('cuero2', (118, 68, 54), 'liso', .07), ('carne', (116, 40, 54), 'pana', .14), ('carne2', (92, 30, 44), 'pana', .16), ('goma', (34, 34, 38), 'liso', .06)): parche(*a)
    sillon('sillon-hall', 418, 46, 'cuero', 'cuero2', []); silla('silla-portero', Matrix.Translation(B(330, F, 71)) @ Matrix.Rotation(.5, 4, 'Z'))
    planta('planta-alta', 407, 168, 58, 19, 64, ('hoja3', 'hoja', 'hoja2'), 34, 5, 3.2, 82.5); planta('planta-2', 520, 168, 62, 16, 44, ('hoja', 'hoja2'), 20, 6, 3., 82.5); planta('planta-3', 836, 168, 62, 16, 46, ('hoja3', 'hoja'), 22, 7, 3., 82.5)
    for i, x in enumerate((210, 690)): planta(f'maceta-{i}', x, 172, -120, 16, 30, ('hoja3', 'hoja'), 7, 51 + i, 2.8)
    # lo que se agarra del mármol alrededor del ascensor
    for i, (x, y, sx, sy, l) in enumerate(((553, 118, -1, -.6, 26), (551, 136, -1, .1, 34), (552, 160, -1, .5, 24), (607, 116, 1, -.7, 24), (608, 142, 1, -.1, 30), (607, 166, 1, .4, 22), (566, 108, -.3, -1, 24), (580, 107, .1, -1, 30), (594, 108, .5, -1, 20))): raiz(f'raiz-{i}', x, y, sx, sy, l, i * 3.7)
    for i, (x, y, r) in enumerate(((553, 126, 4.4), (606, 128, 4), (554, 172, 5), (606, 174, 4.6), (572, 108, 4), (590, 108, 3.6))): # los bultos de donde salen
        bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=3, radius=1)
        for v in bm.verts: v.co = B(x, y, ZF - 1) + Vector((v.co.x * r, v.co.y * r * .7, v.co.z * r * 1.3)) * (1 + .28 * noise.noise(v.co * 2.2 + Vector((i * 5, 0, 0))))
        objeto(f'bulto-{i}', bm, 'carne2', .8, .6)
    # un paraguas caído, diarios en el piso y revoque
    barra = [B(700 + 34 * t, F - 1.2 - 3 * math.sin(t * 3.1), 26 + 12 * t) for t in np.linspace(0, 1, 10)]; objeto('paraguas', tubo(barra, lambda t: 1.9 * math.sin(math.pi * min(1, t * 1.15 + .06)) + .3, 8), 'goma', .3, .5)
    cascotes('cascotes-1', 640, 66, 14, 5); cascotes('cascotes-2', 250, 66, 8, 6); bollo('bollo-1', 380, 24, 1.8, 2.)
