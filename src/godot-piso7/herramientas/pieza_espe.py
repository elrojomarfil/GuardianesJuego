"""La pieza de Espe, la del 5 A: la carpa de sábanas entre dos sillas, los dibujos con el sol verde, la camita y el placard donde está
escondida. La arma modelar_piezas.py, con sus mismas herramientas."""
from __main__ import *
import __main__ as M
VENTANA = (-160., 10., -92., 80.); q = np.random.default_rng(77)
pared_pinta('e-fondo', WB, HP, (186, 160, 186), (146, 112, 140), 5); pared_pinta('e-lado', WL, HP, (170, 146, 172), (136, 104, 130), 5); pinta('e-piso', tablas(WB, WL, (146, 104, 70))); pinta('e-techo', liso(WB, WL, (160, 150, 164), .05))
c = cielo(120, 90, (10, 12, 30), (38, 36, 66)); yy, xx = np.mgrid[0:90, 0:120]; c = c + np.clip(1 - np.hypot((xx - 80) / 1.7, yy - 74) / 22, 0, 1)[..., None] * np.array((10, 84, 42)); pinta('cielo-e', c)
def sol(im, x, y, r0):
    yy, xx = np.mgrid[0:im.shape[0], 0:im.shape[1]]; d = np.hypot(xx - x, yy - y); a = np.arctan2(yy - y, xx - x); im[d < r0] = (66, 168, 84); im[(d > r0 + 1.4) & (d < r0 + 4) & (np.cos(a * 8) > .55)] = (66, 168, 84)
def garabato(que):
    def f(im):
        im[:] = (236, 232, 222); h, w = im.shape[:2]; im[h - 5:] = (110, 160, 92); sol(im, w - 7, 7, 3)
        if que == 0: rect(im, 4, h - 14, 9, 10, (176, 84, 70)); [rect(im, 4 + i, h - 14 - i, 9 - 2 * i, 1, (110, 60, 50)) for i in range(5)]; rect(im, 7, h - 9, 3, 5, (90, 60, 44)) # la casa
        for i, (a, col) in enumerate((((12, (190, 70, 90)), (9, (70, 110, 180)), (6, (90, 150, 80))) if que == 1 else ((7, (70, 130, 80)),))): x = 5 + i * 5 if que == 1 else w // 2 + 2; rect(im, x, h - 4 - a, 2, a, col); rect(im, x - 1, h - 6 - a, 4, 3, (222, 176, 144)) # la familia
        if que == 2: rect(im, 5, h - 18, 3, 14, (60, 54, 66)); rect(im, 3, h - 22, 7, 6, (60, 54, 66)); rect(im, 4, h - 20, 2, 1, (90, 220, 110)); rect(im, 7, h - 20, 2, 1, (90, 220, 110)); rect(im, 1, h - 15, 11, 1, (60, 54, 66)) # el que camina raro
        im[0] = im[-1] = (206, 200, 190)
    return f
for i in range(3): cuadro(f'garabato{i}', 26, 30, garabato(i))
def soldepuerta(im): im[:] = (238, 234, 224); sol(im, 13, 13, 6)
cuadro('sol-puerta', 27, 27, soldepuerta)
yy, xx = np.mgrid[0:88, 0:110]; m = liso(110, 88, (90, 110, 170), .05); m[((xx // 11 + yy // 11) % 2) == 0] *= .9
for j in range(6, 88, 15):
    for i in range(6 + (j // 15 % 2) * 8, 110, 16): d = np.abs(xx - i) + np.abs(yy - j); m[d < 3] = (232, 200, 96); m[((xx == i) | (yy == j)) & (d < 4)] = (232, 200, 96)
pinta('colcha-e', m)
for a in [('ropero', (166, 114, 72), 'madera', .1), ('ropero-adentro', (92, 62, 42), 'madera', .1), ('sabana-e', (214, 200, 220), 'tela', .06), ('sabana-e2', (196, 178, 206), 'tela', .06), ('rosa', (206, 130, 150), 'tela', .08), ('estrella', (150, 230, 140), 'liso', .02), ('musgo', (92, 112, 66), 'tela', .1), ('peluche', (200, 186, 170), 'tela', .1), ('hueco', (10, 9, 13), 'liso', .02), ('alfombra-e', (124, 96, 150), 'tela', .12)]: parche(*a)

cascara('e', VENTANA)
with en(cosa='lcVentana'): ventana(*VENTANA)
plano('cielo', (-420, -120, 760), (460, 0, 0), (0, 290, 0), 'cielo-e', emite=.75); plano('barrio', (-360, 62, 520), (380, 0, 0), (0, 130, 0), 'barrio', emite=.7)
cortina('cortina-e', -168, 24, 4, 96, 5, 'rosa'); cortina('cortina-e', -84, 22, 4, 96, 9, 'rosa')
# los dibujos, pegados con cinta: en todos el sol es verde
with en(cosa='lcDibujos'):
    for i, (x, y) in enumerate(((-52, 34), (-22, 28), (8, 37), (-40, 70), (-8, 68))): a = q.uniform(-2, 2); plano('garabato', (x, y, ZP - 1.2), (26, a, 0), (-a, 30, -1.4), f'garabato{(1, 0, 2, 2, 1)[i]}', 8); caja('cinta', x + 9, x + 17, y - 2, y + 2, ZP - 2, ZP - 1.2, 'crema', .2, 9)
# las estrellitas del techo, que todavía juntan un poco de luz
with en(cosa='lcEstrellas'):
    for i in range(18):
        x, z, k = q.uniform(-70, 80), q.uniform(20, 225), q.uniform(2.2, 3.6); bm = bmesh.new(); c0 = bm.verts.new(B(x, TE + .9, z)); V = [bm.verts.new(B(x + math.sin(a * math.pi / 5 + i) * (k if a % 2 == 0 else k * .42), TE + .9, z + math.cos(a * math.pi / 5 + i) * (k if a % 2 == 0 else k * .42))) for a in range(10)]
        for a in range(10): bm.faces.new((c0, V[(a + 1) % 10], V[a]))
        obj('estrella', bm, 'estrella', emite=.5)
# el placard: un ropero de dos puertas
X0, X1, Y0, Z0 = 64., 160., 16., 188.
with en(cosa='lcPlacard'):
    for a, b in ((X0, X0 + 4), (X1 - 4, X1)): caja('ropero', a, b, Y0, F - 5, Z0, ZP, 'ropero', .7, 9)
    caja('ropero-techo', X0 - 3, X1 + 3, Y0 - 5, Y0, Z0 - 3, ZP, 'ropero', 1.2, 9); caja('ropero-zocalo', X0, X1, F - 9, F, Z0 + 3, ZP, 'ropero', .8, 9); caja('ropero-fondo', X0 + 3, X1 - 3, Y0, F - 8, ZP - 3, ZP - 1, 'ropero-adentro', .4, 9); caja('ropero-estante', X0 + 3, X1 - 3, Y0 + 24, Y0 + 27, Z0 + 4, ZP - 2, 'ropero-adentro', .5, 9)
    obj('barral', tubo([B(X0 + 4, Y0 + 34, 214), B(X1 - 4, Y0 + 34, 214)], 1.3, 6), 'gris', relieve=0); caja('caja-zapatos', X0 + 14, X0 + 46, Y0 + 9, Y0 + 24, 200, 230, 'rosa', .8, 9)
    for x, t, l in ((80, 'azul', 50), (92, 'rosa', 58), (104, 'musgo', 46), (130, 'violeta', 60), (142, 'mostaza', 44)): obj('percha', tubo([B(x, Y0 + 33, 214), B(x, Y0 + 39, 214)], .6, 5), 'gris', relieve=0); obj('ropa', blanda(x - 4.5, x + 4.5, Y0 + 39, Y0 + 39 + l, 200, 228, 3, 6, .7, .8, int(x)), t)
    caja('zapatilla', 118, 126, F - 14, F - 9, 198, 212, 'rojo', 1.4, 5); caja('zapatilla', 129, 137, F - 14, F - 9, 199, 213, 'rojo', 1.4, 5)
    def puerta(a, b, manija):
        caja('puerta-ropero', a, b, Y0 + 1, F - 10, Z0 - 3.4, Z0 - .4, 'ropero', .6, 9)
        for y0, y1 in ((Y0 + 8, 90), (98, F - 17)): caja('panel-ropero', a + 7, b - 7, y0, y1, Z0 - 4.6, Z0 - 3, 'ropero-adentro', .9, 9); caja('panel-ropero2', a + 9.5, b - 9.5, y0 + 2.5, y1 - 2.5, Z0 - 5.4, Z0 - 4, 'ropero', .9, 9)
        obj('manija', tubo([B(manija, 92, Z0 - 4), B(manija, 93, Z0 - 7.6), B(manija, 100, Z0 - 7.6), B(manija, 101, Z0 - 4)], 1, 6), 'laton', relieve=0)
    with en('placardCerrado'): puerta(X0, 111.6, 107); puerta(112.4, X1, 117); plano('sol-puerta', (75, 40, Z0 - 6), (24, 1, 0), (-1, 24, 0), 'sol-puerta', 8)
    with en('placardAbierto'):
        for a, b, m, eje, g in ((X0, 111.6, 107, X0, -1.95), (112.4, X1, 117, X1, 1.95)):
            n0 = len(OBJ); puerta(a, b, m)
            if m == 107: plano('sol-puerta', (75, 40, Z0 - 6), (24, 1, 0), (-1, 24, 0), 'sol-puerta', 8)
            gira(n0, eje, Z0 - 2, g)
# la carpa: dos sillas y una sábana por encima, con la entrada a oscuras
def silla(x, z, s):
    for a in (-11, 9):
        for b in (-11, 9): caja('silla-pata', x + a, x + a + 2.4, F - 32 if b * s < 0 else F - 66, F, z + b, z + b + 2.4, 'madera2', .6, 9)
    caja('silla-asiento', x - 12, x + 12, F - 34, F - 31, z - 12, z + 12, 'madera2', .8, 8); caja('silla-lomo', x - 11, x + 11, F - 66, F - 58, z + (9 if s > 0 else -11), z + (12 if s > 0 else -8), 'madera2', .8, 8)
with en(cosa='lcCarpa'):
    silla(-62, 112, 1); silla(34, 112, 1); n = 34
    for lado in (0, 1): # una sábana cuelga atrás y la otra hace de techo y cae a los costados
        bm = bmesh.new(); V = []
        for j in range(n + 1):
            v = j / n; fila = []
            for i in range(n * 2 + 1):
                u = i / n - 1; x = -14 + u * 74; pliegue = math.sin(u * 21 + 1.3 * math.sin(v * 5)) * (1.6 + 3 * abs(u) ** 3); alto = 70 - 13 * (1 - min(1, abs(u) / .66) ** 2) if abs(u) < .66 else max(0, 70 - (abs(u) - .66) / .34 * 72)
                if lado: x = -14 + max(-1, min(1, u / .8)) * 62 + pliegue * .3; y, z = max(0, alto - 3) * (1 - v), 142 + pliegue * .5 + v * 4
                else: x = -14 + max(-.72, min(.72, u)) * 70 + math.copysign(max(0, abs(u) - .72) * 22, u); y, z = alto + pliegue * .25 - 2.5 * math.sin(v * math.pi), 80 + v * 64 + pliegue * (abs(u) > .66)
                fila.append(bm.verts.new(B(x, F - .4 - max(.2, y), z)))
            V.append(fila)
        for j in range(n):
            for i in range(n * 2): bm.faces.new((V[j][i], V[j + 1][i], V[j + 1][i + 1], V[j][i + 1]) if lado else (V[j][i], V[j][i + 1], V[j + 1][i + 1], V[j + 1][i]))
        obj('sabana-carpa', bm, 'sabana-e' if not lado else 'sabana-e2', suave='hoja', brillo=.05)
    obj('almohadon', blanda(-44, -8, F - 9, F - 1, 96, 128, 4, 5, 3, 1.4, 3), 'mostaza'); obj('mantita', blanda(-6, 26, F - 6, F - 1, 92, 126, 3, 4, 2, 1.2, 8), 'rosa')
    # el conejo de peluche, sentado en la entrada
    x, z = 14, 74; obj('conejo-cuerpo', torno(x, z, [(0, F), (6.5, F - 1), (7.4, F - 6), (5, F - 13), (0, F - 15)], 14), 'peluche'); obj('conejo-cabeza', torno(x, z - 1, [(0, F - 13), (4.8, F - 15), (5.4, F - 19), (3.4, F - 23), (0, F - 24)], 14), 'peluche')
    for s in (-1, 1): obj('conejo-oreja', tubo([B(x + 2 * s, F - 23, z), B(x + 3.4 * s, F - 30, z), B(x + (7 if s > 0 else -4), F - (31 if s > 0 else 37), z - 1)], lambda t: 1.9 - .7 * t, 7), 'peluche'); obj('conejo-pata', tubo([B(x + 4 * s, F - 2.6, z - 3), B(x + 6 * s, F - 2.6, z - 12)], 2.5, 7), 'peluche'); obj('conejo-brazo', tubo([B(x + 5 * s, F - 11, z), B(x + 8 * s, F - 5, z - 4)], 1.8, 7), 'peluche'); caja('conejo-ojo', x + 2 * s - .6, x + 2 * s + .6, F - 20.6, F - 19.2, z - 6.6, z - 5.8, 'negro', .3, 3)
# la camita, bien tendida
with en(cosa='lcCama'):
    caja('cama', -190, -118, F - 14, F - 5, -150, 10, 'crema', 1.4, 10); caja('cabecera', -190, -116, 126, F, 10, 15, 'crema', 2, 8); caja('piecera', -190, -116, 150, F, -154, -150, 'crema', 2, 8); obj('colchon', blanda(-189, -119, 158, F - 13, -149, 9, 4, 8, .8, .6, 5), 'sabana-e'); obj('almohada', blanda(-182, -128, 146, 160, -18, 8, 5, 3, 2.4, 1.1, 12), 'blanco')
    plano('colcha', (-191, 156.4, -24), (76, 0, 0), (0, 0, -124), 'colcha-e', 7); plano('colcha-caida', (-115, 156.4, -24), (0, 0, -124), (1.6, 17, 0), 'colcha-e', 7, uv=(0, 0, 1, .18))
# lo que quedó en el piso
caja('alfombra', -56, 60, F - .8, F, -92, -6, 'alfombra-e', .3, 9)
for x, y, z, t, g in ((74, 0, -40, 'rojo', .3), (84, 0, -26, 'azul', -.4), (66, 0, -22, 'mostaza', .9), (76, 9, -32, 'verde', .1)): n0 = len(OBJ); caja('cubo', x - 4.5, x + 4.5, F - 9 - y, F - y, z - 4.5, z + 4.5, t, .8, 4); gira(n0, x, z, g)
bm = bmesh.new(); bmesh.ops.create_uvsphere(bm, u_segments=18, v_segments=12, radius=9); bmesh.ops.translate(bm, verts=bm.verts, vec=B(150, F - 9, 40)); obj('pelota', bm, 'rojo', suave=True) if False else obj('pelota', bm, 'rojo')
for i, t in enumerate(('verde', 'rojo', 'azul', 'mostaza', 'violeta')): a = q.uniform(0, 6.28); x, z = -20 + i * 13, -52 + q.uniform(-14, 14); obj('crayon', tubo([B(x, F - 1.9, z), B(x + 8 * math.cos(a), F - 1.9, z + 8 * math.sin(a))], .9, 6), t, relieve=0)
plano('garabato-piso', (-14, F - 1.1, -30), (25, 0, 5), (6, 0, -29), 'garabato2', 9)
