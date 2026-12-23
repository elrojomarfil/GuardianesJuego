"""La pieza de Hernán, el del 6 B: la pizarra llena de cuentas, el escritorio con todo a medio hacer, la cama deshecha y los
papeles por el piso. La arma modelar_piezas.py, con sus mismas herramientas."""
from __main__ import *
import __main__ as M
VENTANA = (46., 2., 122., 86.); q = np.random.default_rng(41); dibujo = lambda n: np.asarray(Image.open(f'{D}/modelos/dibujos/{n}.png').convert('RGB'), float)
pared_pinta('h-fondo', WB, HP, (156, 168, 156), (80, 70, 56), 9); pared_pinta('h-lado', WL, HP, (142, 154, 142), (80, 70, 56), 9); pinta('h-piso', tablas(WB, WL, (112, 86, 62))); pinta('h-techo', liso(WB, WL, (150, 152, 144), .05))
pinta('pizarra', dibujo('pizarra-lejos')); pinta('carpeta', dibujo('carpeta'))
c = cielo(160, 110, (8, 10, 26), (30, 32, 58)); yy, xx = np.mgrid[0:110, 0:160]; c[88:] = (16, 16, 26); c = c + np.clip(1 - np.hypot((xx - 62) / 1.6, yy - 88) / 26, 0, 1)[..., None] * np.array((10, 90, 44)); pinta('cielo-h', c) # el verde, al sur
def hoja(im, papel=(236, 232, 220), dibujito=False):
    im[:] = papel; h, w = im.shape[:2]
    for y in range(3, h - 2, 3): a = int(q.integers(w // 3, w - 4)); im[y, 2:2 + a] = (74, 84, 132); im[y, 2 + int(q.integers(1, max(2, a)))] = papel
    if dibujito: x = w // 2; [im.__setitem__((slice(h // 2 - 4 + abs(i), h // 2 + 5 - abs(i), 8 - 2 * abs(i) or 1), x + i), (186, 44, 44)) for i in range(-3, 4)]
for i, (p, d) in enumerate((((236, 232, 220), 0), ((226, 224, 214), 1), ((240, 236, 200), 0), ((206, 220, 236), 0))): cuadro(f'hoja{i}', 16, 20, lambda im: hoja(im, p, d))
def abierto(im): hoja(im); im[:, 18:20] = (196, 190, 172); im[0] = im[-1] = (206, 200, 184)
cuadro('cuaderno', 38, 26, abierto)
def parcial(im): hoja(im); rect(im, 3, 9, 9, 1, (200, 40, 40)); rect(im, 14, 2, 4, 4, (200, 40, 40)); rect(im, 15, 3, 2, 2, (236, 232, 220))
cuadro('parcial', 20, 26, parcial); parche('frazada-h', (70, 92, 136), 'manta', .1); parche('sabana-h', (196, 196, 190), 'tela', .06); parche('hoja-lisa', (236, 232, 220), 'liso', .03)

cascara('h', VENTANA)
with en(cosa='hnVentana'): ventana(*VENTANA)
plano('cielo', (-70, -120, 760), (420, 0, 0), (0, 290, 0), 'cielo-h', emite=.75); plano('barrio', (-60, 60, 520), (400, 0, 0), (0, 130, 0), 'barrio', emite=.7)
# la pizarra, con su bandeja y los marcadores
with en(cosa='hnPizarra'):
    plano('pizarra', (-184, 2, ZP - 3.2), (158, 0, 0), (0, 98, 0), 'pizarra', 12, relieve=.1)
    for a in ((-186.5, -23.5, -.5, 2.4), (-186.5, -23.5, 99, 102), (-186.5, -183.6, 0, 101), (-26.4, -23.5, 0, 101)): caja('pizarra-marco', *a, ZP - 5, ZP, 'metal', .8, 10)
    caja('pizarra-bandeja', -170, -40, 101, 103, ZP - 12, ZP, 'metal', .6, 10); caja('borrador', -160, -146, 97, 101, ZP - 10, ZP - 5, 'oscura', .8, 5)
    for x, t in ((-130, 'azul'), (-114, 'rojo'), (-96, 'negro')): caja('marcador', x, x + 12, 99, 101, ZP - 9, ZP - 7, t, .8, 6)
for i, (x, y) in enumerate(((-12, 14), (8, 24), (-15, 46), (12, 58), (18, 6))): # los papeles pinchados
    a = q.uniform(-1.6, 1.6); plano('pinchado', (x, y, ZP - 1.2), (17, a, 0), (-a, 22, -1.2), f'hoja{i % 4}', 8); obj('chinche', torno(0, 0, [(0, F), (1.1, F), (.9, F - 1.4), (0, F - 1.8)], 8), 'rojo').data.transform(Matrix.Translation(B(x + 8.5, y + 2, ZP - 1.6)) @ Matrix.Rotation(math.pi / 2, 4, 'X'))
# la biblioteca, a reventar
with en(cosa='hnLibros'):
    a, b, c0, z = 134, 191, 14, ZP - 32
    for x in (a, b - 3): caja('biblioteca', x, x + 3, c0, F, z, ZP, 'oscura', .6, 12)
    caja('biblioteca', a, b, c0, F, ZP - 2, ZP, 'oscura', .5, 16)
    for i in range(6): y = c0 + (F - 6 - c0) * i / 5; caja('estante', a + 2, b - 2, y, y + 3, z + .6, ZP - 1, 'madera', .5, 12)
    for i in range(5):
        y = c0 + (F - 6 - c0) * (i + 1) / 5; x = a + 4
        while x < b - 7:
            w, h = q.uniform(2.6, 6), q.uniform(17, 27); caja('libro', x, x + w, y - h, y, z + 4 + q.uniform(0, 5), ZP - 7, ['rojo', 'azul', 'mostaza', 'verde', 'crema', 'negro'][int(q.integers(0, 6))], .45, 12); x += w + .3 + (6 if q.random() < .08 else 0)
    y = c0
    for i in range(4): h = q.uniform(3, 5); w = q.uniform(20, 26); caja('libro-acostado', a + 10 + q.uniform(-3, 3), a + 10 + w, y - h, y, z + 5, ZP - 5, ['azul', 'crema', 'rojo', 'verde'][i], .4, 9); y -= h
# el escritorio
Y = 138.
for x in (-104, 74):
    for z in (62, 146): caja('mesa-pata', x, x + 5, Y + 3, F, z, z + 5, 'negro', .9, 9)
caja('mesa', -112, 88, Y, Y + 4, 54, 158, 'madera2', 1.2, 9); cajonera('cajones', 42, 82, Y + 4, 66, 140, 2, 'oscura', 'madera')
with en(cosa='hnCompu'):
    n0 = len(OBJ); caja('compu', -92, -46, Y - 2.6, Y, 88, 118, 'gris', .9, 6); caja('teclado', -88, -50, Y - 3, Y - 2.2, 92, 106, 'negro', .3, 6)
    for i in range(4): caja('teclas', -87, -51, Y - 3.4, Y - 2.8, 93 + i * 3.2, 95.4 + i * 3.2, 'acero', .3, 3)
    n1 = len(OBJ); caja('pantalla', -92, -46, Y - 34, Y - 2, 118, 120.4, 'gris', .9, 6); caja('vidrio', -89.5, -48.5, Y - 31.5, Y - 5, 117.2, 118.4, 'negro', .3, 9)
    for o in OBJ[n1:]: o.data.transform(Matrix.Translation(B(-69, Y - 2, 118)) @ Matrix.Rotation(-.22, 4, 'X') @ Matrix.Translation(-B(-69, Y - 2, 118)))
    gira(n0, -69, 104, -.16)
    with en('luzCompu'): obj('lucecita', blanda(-85, -83, Y - 1.8, Y - .6, 86, 88, .3, 3), 'luz', emite=1.6)
with en(cosa='hnCuaderno'): caja('cuaderno-tapa', -34, 6, Y - 1.2, Y, 74, 102, 'azul', .4, 9); plano('cuaderno', (-33, Y - 1.7, 101), (38, -.2, 0), (0, 0, -26), 'cuaderno', 9); obj('birome', tubo([B(-2, Y - 2.4, 80), B(10, Y - 2.2, 92)], .7, 6), 'negro', relieve=0)
with en(cosa='hnParciales'):
    for i in range(7): g = q.uniform(-.2, .2); plano('parcial', (13 + q.uniform(-1, 1), Y - .3 - i * .55, 100), (20 * math.cos(g), 0, 20 * math.sin(g)), (26 * math.sin(g), 0, -26 * math.cos(g)), 'parcial', 14)
    obj('birome-roja', tubo([B(16, Y - 5, 82), B(30, Y - 5, 88)], .7, 6), 'rojo', relieve=0)
with en(cosa='hnTaza'):
    obj('taza', torno(48, 88, [(0, Y), (4.6, Y), (5, Y - 1), (5, Y - 11), (4.2, Y - 11), (4.2, Y - 8.6)], 16), 'crema'); obj('cafe', torno(48, 88, [(4.3, Y - 8.4), (0, Y - 8.5)], 14), 'oscura', brillo=.8); obj('taza-asa', tubo([B(52.6, Y - 9, 88), B(57, Y - 8, 88), B(56.6, Y - 3.6, 88), B(52.4, Y - 2.6, 88)], .9, 6), 'crema', relieve=0)
for i in range(16): g = q.uniform(-.14, .14); x = 58 + q.uniform(-1.4, 1.4); caja('papers', x, x + 21, Y - 1 - i * 1.05, Y - i * 1.05, 104, 130, 'hoja-lisa' if i % 4 else 'crema', .2, 14); gira(len(OBJ) - 1, 68, 117, g)
obj('lampara-pie', torno(-102, 138, [(0, Y), (8, Y), (8, Y - 2), (1.4, Y - 3), (1.1, Y - 26), (0, Y - 26)], 14), 'negro'); obj('lampara-brazo', tubo([B(-102, Y - 26, 138), B(-92, Y - 44, 132), B(-80, Y - 46, 126)], .9, 6), 'gris', relieve=0); obj('lampara-pantalla', torno(-78, 124, [(8, Y - 38), (3, Y - 48), (0, Y - 49)], 16), 'verde')
# la cama deshecha, con la frazada en el piso y una hoja en la almohada
with en(cosa='hnCama'):
    caja('cama', -190, -112, F - 16, F - 5, -170, -6, 'oscura', 1.4, 10); caja('cabecera', -190, -110, 118, F, -6, 0, 'oscura', 2, 8); obj('colchon', blanda(-189, -113, 159, F - 14, -168, -8, 4, 7, .8, .7, 5), 'sabana-h'); obj('almohada', blanda(-180, -126, 146, 160, -38, -10, 5, 2.8, 3, 1.3, 12), 'crema')
    colcha('sabana-suelta', -178, -118, 156.6, -150, -70, 9, 'sabana-h', 5., 4.4); colcha('frazada', -150, -106, 154.6, -166, -96, 26, 'frazada-h', 14., 4.6)
    plano('hoja-almohada', (-160, 145, -20), (16, .6, 3), (3, 1.4, -18), 'hoja1', 7)
# la silla volcada
n0 = len(OBJ); caja('silla-asiento', 98, 132, 150, 155, 20, 52, 'azul', 2, 5); caja('silla-respaldo', 100, 130, 108, 138, 50, 54, 'azul', 2, 5); caja('silla-lomo', 112, 118, 136, 156, 53, 55, 'negro', .7, 6); caja('silla-cano', 113, 117, 154, 172, 34, 38, 'gris', .8, 6)
for i in range(5): g = i * 2 * math.pi / 5; obj('silla-pata', tubo([B(115, 171, 36), B(115 + 16 * math.cos(g), 178, 36 + 16 * math.sin(g))], 1.6, 6), 'negro', relieve=0); obj('silla-rueda', torno(115 + 16 * math.cos(g), 36 + 16 * math.sin(g), [(0, 183), (2.4, 182), (2.4, 179), (0, 178)], 8), 'gris')
for o in OBJ[n0:]: o.data.transform(Matrix.Translation(B(118, F - 17, 60)) @ Matrix.Rotation(.7, 4, 'Z') @ Matrix.Rotation(-math.pi / 2, 4, 'X') @ Matrix.Translation(-B(115, 150, 36)))
low = min((F - v.co.z) * -1 + F for o in OBJ[n0:] for v in o.data.vertices)
for o in OBJ[n0:]: o.data.transform(Matrix.Translation((0, 0, -low)))
# las hojas por el piso, los libros abiertos y la carpeta
for i in range(30):
    x, z, g = q.uniform(-100, 180), q.uniform(-120, 170), q.uniform(0, 6.28); w, h = 16, 21; y = F - .3 - i * .04; u = (w * math.cos(g), -q.uniform(0, 1.2), w * math.sin(g)); v = (h * math.sin(g), -q.uniform(0, 1.6), -h * math.cos(g)); plano('hoja', (x, y, z), u, v, f'hoja{i % 4}', 9)
for x, z, g, t in ((78, -70, .5, 'rojo'), (150, -20, -.7, 'verde')):
    n0 = len(OBJ); caja('libro-tapa', x - 15, x + 15, F - 1, F, z - 10, z + 10, t, .3, 9)
    for s in (-1, 1): obj('libro-hojas', blanda(min(x, x + s * 14), max(x, x + s * 14), F - 4, F - 1, z - 9, z + 9, 1.4, 3, .5), 'hoja-lisa')
    gira(n0, x, z, g)
with en(cosa='hnPapeles'):
    n0 = len(OBJ); caja('carpeta', -44, 44, F - 1.6, F - .4, -92, -62, 'mostaza', .4, 9); caja('carpeta-hojas', -42, 42, F - 3, F - 1.4, -90.6, -63.4, 'hoja-lisa', .3, 9); plano('carpeta-tapa', (-42, F - 3.3, -63.6), (84, 0, 0), (0, 0, -26.6), 'carpeta', 10, relieve=.1); gira(n0, 0, -76, .07)
