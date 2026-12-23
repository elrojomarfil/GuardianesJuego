"""La escalera de emergencia: el hueco con sus tramos de hormigón, los palieres y los descansos (ver piso7.py). esc1 es el paso de un
piso a otro; esc5, la bajada del 5º a planta baja del Cap. 4. x desde el centro del hueco; el palier i está en y = 72 + 100 · i."""
import sys
from muebles import *
N = int(sys.argv[1][3:]); FONDO = 40.; Y = lambda i: 72 + 100 * i
VENTANAS = [(-104, Y(i) + 4, 26, 32, (.6, .64, 1.)) for i in range(N)]
SALIDAS = [(90, Y(i) - 52) for i in range(N + 1)]
SACA = [(-60, 60, Y(i) - 20, Y(i) + 105, 26.8, 30.2) for i in range(N)] + [(109, 116, Y(i) - 26, Y(i) - 5.5, 30, 38) for i in range(N + 1)] + [(-119, -107, 0, Y(N) + 13, 31, 39)] # barandas, matafuegos y caños
def cano(n, pts, g, t, lados=8, brillo=.4): objeto(n, tubo([B(*p) for p in pts], g, lados), t, brillo, .2)
def arma(frente):
    for a in (('hierro', (78, 82, 90), 'liso', .1), ('rojo', (190, 44, 36), 'liso', .06), ('pasamano', (166, 112, 66), 'madera', .1), ('oxido', (134, 66, 46), 'liso', .16), ('gris', (120, 122, 124), 'liso', .08)): parche(*a)
    q = np.random.default_rng(8)
    for i in range(N):
        for fx, fy, d in ((36, Y(i), -1), (-36, Y(i) + 50, 1)): # cada tramo: barrotes redondos, planchuela y pasamanos con la punta doblada
            p = lambda k, h, z=28.5: (fx + d * (2 + 8 * k), fy + 2 + 5 * k - h, z)
            for k in range(11):
                doblado = q.uniform(-1.6, 1.6) if q.random() < .12 else 0; a, b = p(k, -2), p(k, 17); cano('barrote', [a, ((a[0] + b[0]) / 2 + doblado, (a[1] + b[1]) / 2, 28.5 - abs(doblado)), b], .55, 'hierro', 6)
            cano('planchuela', [p(0, 9), p(10, 9)], .45, 'hierro', 6); cano('pasamanos', [(p(0, 14)[0] - d * 2.6, p(0, 14)[1] + 1, 28.5), (p(0, 17)[0] - d * 2, p(0, 17)[1] - 1, 28.5), p(0, 18), p(10, 18), (p(10, 17)[0] + d * 2, p(10, 17)[1], 28.5), (p(10, 14)[0] + d * 2.6, p(10, 14)[1] + 1, 28.5)], 1.35, 'pasamano', 10, .3)
    for i in range(N + 1): # el matafuego en su gancho
        y = Y(i) - 6; objeto('matafuego', torno(112, 34, [(0, y), (2.9, y), (3.1, y - .8), (3.1, y - 12.6), (2.4, y - 14.8), (1.1, y - 15.8), (1.1, y - 17), (0, y - 17)], 18), 'rojo', .55, .1); objeto('mata-valvula', blanda(110.6, 113.4, y - 19, y - 17, 33, 35, .5, 2), 'hierro', .4, 0)
        cano('mata-manguera', [(113, y - 18, 34), (116.4, y - 17, 33.6), (116.8, y - 11, 33.4), (115.4, y - 5, 33.2)], .55, 'oscuro', 6, .2); cano('mata-manija', [(111, y - 19, 34), (107.6, y - 20.4, 34)], .45, 'hierro', 6); objeto('mata-etiqueta', blanda(110.4, 113.6, y - 10, y - 5, 30.6, 31.2, .2, 3), 'papel', 0, .1)
    y1 = Y(N) + 10
    for x, z, g, t in ((-116, 34, 2.4, 'oxido'), (-110, 36, 1.5, 'gris')): # los caños que bajan por todo el hueco, con sus uniones
        cano('cano', [(x, 10, z), (x, y1, z)], g, t, 12, .35)
        for y in range(40, int(y1), 62): objeto('union', torno(x, z, [(g, y + 3), (g + .9, y + 3), (g + .9, y - 3), (g, y - 3)], 12), t, .4, .2); cano('grampa', [(x - g - 1.5, y + 14, FONDO - 1), (x - g - .4, y + 14, z - g - .3), (x + g + .4, y + 14, z - g - .3), (x + g + 1.5, y + 14, FONDO - 1)], .5, 'hierro', 6)
    cano('gotera', [(-116, Y(0) + 34, 31.6), (-116.2, Y(0) + 36, 31), (-116, Y(0) + 38, 31.4)], .8, 'gris', 6, .8)
    # lo que cuelga y lo que quedó tirado al correr
    for i in range(N): cano('cable', [(x, Y(i) + 10 + 9 * math.sin((x - 34) / 40 * math.pi) + 1.4 * math.sin(x), 36) for x in np.linspace(34, 74, 16)], .5, 'oscuro', 6, .1)
    for i in range(N + 1):
        for k in range(5): x, z = q.uniform(44, 74), q.uniform(-18, 30); bollo(f'papel-{i}-{k}', x, z, q.uniform(1, 1.7), i * 7. + k); OBJ[-1].data.transform(Matrix.Translation((0, 0, F - Y(i)))) if Y(i) != F else None
    for i in range(N):
        for k in range(4): x, z = q.uniform(-100, -46), q.uniform(-18, 24); bollo(f'papel-d{i}-{k}', x, z, q.uniform(1, 1.7), i * 9. + k + 40); OBJ[-1].data.transform(Matrix.Translation((0, 0, F - Y(i) - 50)))
