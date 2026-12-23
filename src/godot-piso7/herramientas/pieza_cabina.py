"""La cabina de la avioneta (Cap. 2), abierta adelante: por el parabrisas se ve el valle de verdad. Los caños de la jaula, el tablero con sus
relojes, el cuadrante del motor, el capó amarillo con la tapa de la tolva y las alas bajas con sus montantes. La arma modelar_piezas.py casas.
Las medidas salen de cómo se la ve: S(X, Y, z) es el punto que, a la profundidad z, cae X píxeles a la derecha del medio y a la altura Y."""
from __main__ import *
import __main__ as M
VENTANA = (-78., 20., 78., 130.); q = np.random.default_rng(52); OY = 84.
k = lambda z: (400. + z) / 400.
S = lambda X, Y, z: (X * k(z), OY + (Y - OY) * k(z), z)
Sb = lambda X, Y, z: B(*S(X, Y, z))
for a in [('cano', (92, 96, 106), 'liso', .07), ('amarillo', (224, 176, 40), 'liso', .035), ('amarillo2', (176, 134, 30), 'liso', .05), ('azul', (44, 66, 150), 'liso', .05), ('tablero-canto', (70, 72, 78), 'liso', .06), ('vinilo', (38, 38, 44), 'liso', .1), ('aluminio', (172, 176, 184), 'liso', .04), ('perilla-roja', (190, 40, 36), 'liso', .04), ('perilla-azul', (44, 80, 190), 'liso', .04), ('perilla-negra', (30, 30, 34), 'liso', .06), ('cuadrante', (72, 92, 130), 'liso', .06), ('baquelita', (28, 28, 32), 'liso', .08), ('cinta', (226, 226, 206), 'liso', .04), ('asiento', (84, 62, 46), 'liso', .1)]: parche(*a)

# ---------- lo pintado: el tablero, la tela acolchada, el capó y el mapa ----------
ZT = -170.
im = liso(216, 74, (134, 138, 146), .05); im[0] = (190, 194, 200); im[38:58] = liso(216, 20, (112, 116, 124), .05); im[38] = (156, 160, 168); im[58:] = liso(216, 16, (88, 92, 100), .05)
rect(im, 92, 4, 32, 30, (26, 26, 30)); rect(im, 93, 5, 30, 1, (56, 56, 62))
for X, Y in ((4, 4), (210, 4), (4, 33), (210, 33), (4, 52), (210, 52)): rect(im, X, Y, 2, 2, (84, 86, 92)); rect(im, X, Y, 1, 1, (170, 172, 178))
DIALES = ((-78, 11), (-41, 9), (40, 11), (76, 11))
for n, (X, rd) in enumerate(DIALES):
    yy, xx = np.mgrid[0:74, 0:216]; d = np.hypot(xx - 108 - X, yy - 19); im[d < rd + .4] = (14, 14, 17)
    for i in range(9): a = -math.pi * 1.25 + i / 8 * math.pi * 1.5; im[int(19 + math.sin(a) * (rd - 2) + .5), int(108 + X + math.cos(a) * (rd - 2) + .5)] = (226, 226, 220) if i < 7 or n else (226, 70, 60)
for x, w in ((9, 52), (72, 14), (146, 14), (168, 10)): rect(im, x, 55, w, 1, (208, 210, 214)) # los rotulitos
for x in range(10, 60, 4): im[55, x] = (112, 116, 124)
pinta('tablero', im)
im = liso(150, 60, (66, 66, 74), .07); Y, X = np.mgrid[0:60, 0:150]; im[(X + Y) % 14 == 0] *= .62; im[(X - Y) % 14 == 0] *= .62; im[((X + Y) % 14 == 7) & ((X - Y) % 14 == 7)] *= 1.3; im[:3] = liso(150, 3, (100, 100, 110)); pinta('acolchado', im)
im = liso(140, 96, (226, 178, 42), .03); im[:, 60:80] = liso(20, 96, (46, 68, 152), .04); im[:, 59] = im[:, 80] = (236, 226, 190); im[4::16, 3::5] *= .62; im[5::16, 3::5] *= 1.12; im[:, ::35] *= .72
pinta('capo', im)
im = liso(170, 60, (226, 178, 42), .03); im[4::14, 2::5] *= .64; im[:, ::28] *= .74; im[:, 128:] = liso(42, 60, (46, 68, 152), .04); im[:, 127] = (236, 226, 190); im[:5] *= 1.14; pinta('ala', im)
im = liso(33, 23, (214, 202, 162), .05); im[:, 16] = im[11] = (186, 172, 130)
for j in range(17): im[2 + j, int(20 + math.sin(j * .5) * 2)] = (192, 40, 40)
rect(im, 18, 17, 5, 4, (192, 40, 40)); im[3:18:3, 3:9] = (150, 134, 96); pinta('mapa-cabina', im)

# ---------- la jaula de caños ----------
def cano(n, p, g=2.6): return obj(n, tubo([B(*a) for a in p], g, 8), 'cano', brillo=.5, relieve=0)
for s in (-1, 1):
    cano('parante', [(s * 78, 33, -150), (s * 74, 80, -128), (s * 70, 131, -106)], 2.8); cano('larguero', [(s * 78, 33, -150), (s * 80, 33, -330)], 2.8); cano('borda', [(s * 70, 131, -106), (s * 78, 131, -150), (s * 80, 131, -330)], 2.4)
    cano('parante2', [(s * 79, 33, -232), (s * 79, 131, -236)], 2.); cano('montante-del-ala', [(s * 74, 60, -108), (s * 210, 140, 10)], 2.2)
cano('dintel', [(-78, 33, -150), (0, 28, -146), (78, 33, -150)], 3.4); cano('medio', [(0, 28, -146), (0, 80, -122), (0, 126, -100)], 1.); cano('pie', [(-70, 131, -106), (0, 124, -98), (70, 131, -106)], 2.2)
for x in (-78, 78): obj('nudo', torno(x, -150, [(0, 29), (4, 30), (4.4, 34), (3.4, 38), (0, 38)], 10), 'cano', brillo=.4)
# la brújula, colgada del dintel
caja('brujula', 13, 25, 36, 47, -152, -142, 'baquelita', 2, 3); caja('brujula-cara', 15, 23, 39, 43, -153, -151.6, 'cinta', .3, 4); cano('brujula-pie', [(19, 31, -148), (19, 37, -148)], .8)

# ---------- las paredes de tela y el asiento ----------
for s in (-1, 1): plano('pared', (s * 80, 131, -106 if s < 0 else -336), (0, 0, -230 if s < 0 else 230), (0, 70, 0), 'acolchado', 9)
plano('piso-cabina', (-80, 200, -106), (160, 0, 0), (0, 0, -230), 'acolchado', 16)
# ---------- la visera y el tablero ----------
bm = bmesh.new(); V = []
for j, z in enumerate((-178., -174., -160., -140., -118.)):
    f = []
    for i in range(25): X = -114 + i * 9.5; Y = 155 - 25 * (1 - (X / 114) ** 2) + (3 if j == 0 else 0); w = S(X, Y, ZT); f.append(bm.verts.new(B(w[0], S(X, Y + (0, -1.6, -1.2, .4, 3)[j], z)[1], z)))
    V.append(f)
for a, b in zip(V, V[1:]):
    for i in range(24): bm.faces.new((a[i], b[i], b[i + 1], a[i + 1]))
obj('visera', bm, 'vinilo', brillo=.12, relieve=.6)
a, b = S(-108, 156, ZT), S(108, 230, ZT); plano('tablero', a, (b[0] - a[0], 0, 0), (0, b[1] - a[1], 0), 'tablero', 5, relieve=.2)
bm = bmesh.new(); f = [bm.verts.new(Sb(X, 156, ZT + .3)) for X in np.linspace(-108, 108, 25)]; g = [bm.verts.new(Sb(X, 155.5 - 25 * (1 - (X / 114) ** 2), ZT + .3)) for X in np.linspace(-108, 108, 25)]
for i in range(24): bm.faces.new((f[i], g[i], g[i + 1], f[i + 1]))
obj('tablero-arriba', bm, 'tablero-canto', suave='hoja')
def disco(n, X, Y, z, perfil, tela, seg=16, **kk): # torneado que mira al que maneja: perfil de (radio, cuánto sale)
    bm = torno(0, 0, [(r0 * k(z), F - h) for r0, h in perfil], seg); o = obj(n, bm, tela, **kk); p = S(X, Y, z); o.data.transform(Matrix.Translation(B(*p)) @ Matrix.Rotation(math.pi / 2, 4, 'X')); return o
for X, rd in DIALES: disco('aro', X, 175, ZT, [(rd + .4, 0), (rd + .5, 2), (rd + 1.8, 2.2), (rd + 2.4, 1), (rd + 2.4, 0)], 'baquelita', 22, brillo=.5)
with en(cosa='ckNafta'): disco('aro-nafta', -41, 175, ZT, [(9.6, 2.2), (10.6, 2.6), (11, 2)], 'laton', 22, brillo=.5)
with en(cosa='ckLlave'):
    p, w = S(-101, 196, ZT), S(-46, 213, ZT); caja('llave-base', p[0], w[0], p[1], w[1], ZT - .8, ZT + 1, 'tablero-canto', .6, 6)
for g, dy in (('llaveNo', 3), ('llaveSi', -3)):
    with en(g):
        for i in range(6):
            up = dy if i < 3 else 3; X = -97 + i * 9; disco('tuerca', X, 204, ZT - 1, [(2.4, 0), (2.4, 1.6), (0, 1.8)], 'aluminio', 8, brillo=.5); c = Sb(X, 204, ZT - 2); obj('tecla', tubo([c, Sb(X, 204 + up, ZT - 7)], 1., 6), 'perilla-roja' if i in (2, 3) else 'aluminio', brillo=.5, relieve=0)
with en(cosa='ckArranque'): disco('arranque', -28, 204, ZT, [(6, 0), (6, 1.4), (5, 2.2), (4.4, 2.2), (4.2, 3.4), (0, 3.8)], 'aluminio', 16, brillo=.6)
with en(cosa='ckCebador'):
    disco('cebador-base', 46, 204, ZT, [(5, 0), (5, 1.4), (0, 1.8)], 'aluminio', 14, brillo=.5)
for g, l in (('cebadorNo', 5), ('cebadorSi', 12)):
    with en(g): disco('cebador', 46, 204, ZT, [(1.4, 0), (1.4, l), (4, l), (4.4, l + 2), (0, l + 2.6)], 'perilla-negra', 12, brillo=.4)
disco('aire', 64, 204, ZT, [(1.4, 0), (1.4, 5), (4, 5), (4.2, 7), (0, 7.6)], 'perilla-azul', 12, brillo=.4)
with en(cosa='ckGps'): p, w = S(-17, 128.6, ZT - 8), S(17, 146, ZT - 8); caja('gps', p[0], w[0], p[1], w[1], ZT - 8, ZT + 4, 'baquelita', 1.6, 4); a, b = S(-13.5, 131.6, ZT - 8.4), S(7.5, 143, ZT - 8.4); caja('gps-pantalla', a[0], b[0], a[1], b[1], ZT - 8.6, ZT - 7, 'verdes', .2, 6); [disco('gps-boton', 12.5, 133.5 + i * 4, ZT - 8, [(1.6, 0), (1.4, 1), (0, 1.2)], 'aluminio', 8) for i in range(3)]
# el cuadrante del motor, a la izquierda: acelerador, hélice y mezcla
with en(cosa='ckAcel'):
    p, w = S(-153, 174, ZT - 14), S(-119, 214, ZT - 14); caja('cuadrante', p[0], w[0], p[1], w[1], ZT - 14, ZT + 10, 'cuadrante', 1.6, 6)
    for X in (-145, -136, -127): p, w = S(X - 1.2, 178, ZT - 14.4), S(X + 1.2, 210, ZT - 14.4); caja('ranura', p[0], w[0], p[1], w[1], ZT - 14.8, ZT - 13, 'baquelita', .3, 8)
for g, dy in (('acelNo', 0), ('acelSi', -9)):
    with en(g):
        for i, (X, t) in enumerate(((-145, 'perilla-negra'), (-136, 'perilla-azul'), (-127, 'perilla-roja'))): Y = 192 + (dy if i == 0 else -8 if i == 1 else 0); obj('palanquita', tubo([Sb(X, Y + 3, ZT - 14), Sb(X, Y, ZT - 26)], .8, 6), 'aluminio', brillo=.5, relieve=0); disco('bocha', X, Y, ZT - 26, [(1.6, 0), (3.4, 1), (3.6, 3), (2, 4.6), (0, 5)], t, 12, brillo=.5)
with en('mapaCabina', 'ckMapa'):
    a = S(121, 133, ZT - 6); b = S(155, 137, ZT - 14); c = S(118, 157, ZT - 6); plano('mapa-pegado', a, tuple(np.subtract(b, a)), tuple(np.subtract(c, a)), 'mapa-cabina', 5, relieve=.2)
    for X, Y in ((124, 132), (150, 136)): p, w = S(X - 4, Y - 2, ZT - 9), S(X + 4, Y + 1.4, ZT - 9); caja('cinta', p[0], w[0], p[1], w[1], ZT - 15, ZT - 8, 'cinta', .1, 9)
with en('palanca'): # la palanca de mando, entre las piernas
    obj('baston', tubo([B(0, 200, -214), B(0, 172, -222), B(0, 152, -226)], 1.6, 8), 'perilla-negra', brillo=.4, relieve=0); obj('puno', torno(0, -226, [(0, 156), (2.6, 155.4), (3, 149), (2.5, 143), (3.2, 139), (2, 136.6), (0, 136)], 12), 'vinilo', brillo=.3); caja('gatillo', -.9, .9, 139.6, 142, -230.4, -228, 'perilla-roja', .4, 3)

# ---------- afuera: el capó, la tapa de la tolva, el escape y las alas ----------
def arco(z): # medio ancho, alto del lomo y cuánto baja a los costados
    t = (z + 100) / 170; return 62 - 9 * t - 16 * max(0, t - .72) ** 1.2 * 3, 118 + 2 * t + 34 * max(0, t - .86) ** 1.4 * 4, 44
bm = bmesh.new(); V = []; uvc = {}; w0, h0 = TAM['capo']; px, py = PAR['capo']
for j in range(15):
    z = -100 + 170 * j / 14; a, y, c = arco(z); f = []
    for i in range(29):
        g = -1 + 2 * i / 28; x = a * math.sin(g * math.pi / 2) ; yy = y + c * (1 - abs(math.cos(g * math.pi / 2)) ** .62); v = bm.verts.new(B(x, yy, z)); f.append(v); uvc[tuple(round(e, 2) for e in v.co)] = (px + (g + 1) / 2 * (w0 - 1), py + (h0 - 1) * (1 - j / 14))
    V.append(f)
for a, b in zip(V, V[1:]):
    for i in range(28): bm.faces.new((a[i], a[i + 1], b[i + 1], b[i]))
obj('capo', bm, 'capo', brillo=.35, relieve=.3, uv=lambda x, y, z, n: uvc[tuple(round(e, 2) for e in (x, z, F - y))])
caja('tapa', -19, 19, 115.8, 119.4, -78, -44, 'amarillo2', 1.2, 6, brillo=.3); caja('tapa-manija', -7, 7, 113.8, 115.6, -64, -61, 'aluminio', .6, 5, brillo=.6)
for s in (-1, 1): caja('tapa-bisagra', s * 15 - 2, s * 15 + 2, 114.8, 116.6, -46, -42, 'aluminio', .5, 4, brillo=.5)
obj('boca', torno(0, 4, [(5, 122), (5, 116.6), (3.6, 115.2), (0, 115)], 14), 'aluminio', brillo=.6)
for s in (-1, 1):
    for i in range(5): caja('rejilla', s * 34 - 5, s * 34 + 5, 0, 1, 6 + i * 9, 9 + i * 9, 'baquelita', .3, 6).data.transform(Matrix.Translation((0, 0, F - arco(10 + i * 9)[1] - 9.6)) @ Matrix.Translation((0, 0, -F + .5)))
    obj('escape', tubo([B(s * 50, 150, 40), B(s * 60, 156, 20), B(s * 64, 160, -10)], 3.2, 8), 'baquelita', brillo=.3)
    n, m = 14, 5; bm = bmesh.new(); V = []; uva = {}; w0, h0 = TAM['ala']; px, py = PAR['ala']
    for j in range(m * 2 + 1): # el ala, con su lomo: de la punta de ataque al borde de fuga
        a = j / (m * 2); z = 70 - 124 * a; f = []
        for i in range(n + 1): b = i / n; x = s * (56 + 330 * b); y = 143 - 9 * b - 7 * math.sin(min(1, a * 1.25) ** .6 * math.pi) * (1 - .3 * b); v = bm.verts.new(B(x, y, z)); f.append(v); uva[tuple(round(e, 2) for e in v.co)] = (px + b * (w0 - 1), py + a * (h0 - 1))
        V.append(f)
    for a, b in zip(V, V[1:]):
        for i in range(n): bm.faces.new((a[i], a[i + 1], b[i + 1], b[i]))
    obj('ala', bm, 'ala', brillo=.3, relieve=.3, uv=lambda x, y, z, nn: uva[tuple(round(e, 2) for e in (x, z, F - y))])
