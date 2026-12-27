"""La farmacia del Hospital Central (Cap. 5), vista desde el mostrador: atrás, la farmacéutica y las estanterías casi vacías. La arma modelar_piezas.py
con «farmacia». El suero y las vendas se sacan (scripts/pieza.gd)."""
from __main__ import *
import __main__ as M
from dibuja_farmaceutica import mujer
from PIL import ImageDraw
VENTANA = (62., 0., 118., 34.); q = np.random.default_rng(83)
CR, AZ = (198, 198, 180), (112, 152, 150)
def azulejo(n, w, h):
    """El muro del hospital: crema arriba y azulejo celeste hasta la mitad."""
    im = liso(w, h, CR, .045); m = int(h * .46)
    for y in range(m, h, 7):
        for x in range(0, w, 7): im[y:y + 6, x:x + 6] = np.array(AZ) * q.uniform(.9, 1.08); im[y, x:x + 6] *= 1.14
        im[y + 6:y + 7] = np.array(AZ) * .66
    im[m - 3:m] = (84, 102, 104)
    for _ in range(8): x = int(q.integers(0, w - 3)); im[:int(q.integers(8, m)), x:x + int(q.integers(1, 4))] *= .84
    im[h - 6:] = (66, 72, 74); pinta(n, im)
azulejo('f-fondo', WB, HP); azulejo('f-lado', WL, HP)
def baldosa(w, h): im = np.zeros((h, w, 3)); [im.__setitem__((slice(y, y + 14), slice(x, x + 14)), np.array((170, 168, 154) if (x // 14 + y // 14) % 2 else (134, 140, 134)) * q.uniform(.92, 1.05)) for y in range(0, h, 14) for x in range(0, w, 14)]; return im
pinta('f-piso', baldosa(WB, WL)); pinta('f-techo', liso(WB, WL, (146, 148, 140), .05)); cascara('f', VENTANA)
with en(cosa='fmVentana'):
    ventana(*VENTANA, m=3.5); [obj('reja', tubo([B(x, VENTANA[1], ZP - 4), B(x, VENTANA[3], ZP - 4)], .9), 'acero') for x in range(68, 118, 8)]
plano('cielo', (-80, -130, 760), (480, 0, 0), (0, 300, 0), 'cielo-v', emite=.75)
for a in [('chapa', (138, 144, 142), 'liso', .05), ('estante', (170, 174, 170), 'liso', .04), ('formica', (176, 134, 88), 'madera', .08), ('canto', (206, 204, 190), 'liso', .04), ('carton', (178, 136, 92), 'liso', .06), ('heladera', (208, 210, 202), 'liso', .03), ('vidrio', (54, 78, 86), 'liso', .05), ('frasco', (128, 74, 40), 'liso', .06), ('suero', (188, 212, 214), 'liso', .04)]: parche(*a)
def dib(n, w, h, f, fondo=None): im = Image.new('RGBA', (w, h), fondo or (0, 0, 0, 0)); f(ImageDraw.Draw(im)); pinta(n, np.array(im))

# ---------- atrás: la estantería, con lo poco que queda ----------
X0, X1, Y0, Z0 = -188, 112, 44, 196
for x in np.linspace(X0, X1, 6): caja('parante', x - 1.6, x + 1.6, Y0 - 2, F, Z0, ZP - 1, 'chapa', .4, 12)
ESTANTES = [66, 92, 118, 146]; caja('fondo', X0, X1, Y0, F, ZP - 3, ZP - 1, 'gris', .3, 14); caja('tapa', X0 - 2, X1 + 2, Y0 - 4, Y0, Z0 - 2, ZP - 1, 'estante', .5, 12)
for y in ESTANTES: caja('estante', X0, X1, y, y + 2.4, Z0, ZP - 2, 'estante', .4, 12)
REM = [(214, 210, 196), (92, 140, 170), (190, 84, 70), (120, 160, 110), (214, 176, 90)]
for i, k in enumerate(REM):
    def remedio(d, k=k): d.rectangle((0, 0, 11, 8), fill=k); d.rectangle((0, 0, 11, 1), fill=tuple(int(c * 1.15) if c * 1.15 < 255 else 255 for c in k)); d.rectangle((1, 3, 7, 5), fill=(236, 232, 220)); d.line((2, 4, 6, 4), fill=(90, 90, 96))
    dib(f'remedio{i}', 12, 9, remedio)
for y in ESTANTES:
    x = X0 + 6
    while x < X1 - 16:
        if q.random() < .34 and not (y < 100 and x < -30):
            k = int(q.integers(0, 5)); w, h = q.uniform(9, 15), q.uniform(6, 13); z = q.uniform(Z0 + 3, Z0 + 14); caja('caja', x, x + w, y - h, y, z, z + 12, 'canto', .3, 20); plano('remedio', (x, y - h, z - .4), (w, 0, 0), (0, h, 0), f'remedio{k}', 30); x += w
        x += q.uniform(4, 16)
for x, y in ((-20, 146), (-6, 146), (48, 118), (62, 118), (-150, 146)): obj('frasco', torno(x, Z0 + 14, [(0, y), (4.6, y), (4.8, y - 9), (3, y - 12), (2.6, y - 15), (0, y - 15)], 10), 'frasco')
def bolsa(d): d.rounded_rectangle((1, 2, 13, 25), 2, fill=(178, 204, 206)); d.rectangle((3, 0, 11, 2), fill=(214, 224, 224)); d.rectangle((3, 7, 11, 15), fill=(230, 234, 230)); d.line((4, 9, 10, 9), fill=(60, 100, 150)); d.line((4, 11, 9, 11), fill=(120, 130, 140)); d.line((4, 13, 10, 13), fill=(120, 130, 140)); d.line((2, 4, 2, 23), fill=(220, 236, 236)); d.rectangle((6, 25, 8, 28), fill=(90, 130, 170))
dib('bolsa', 15, 29, bolsa)
with en('fmSuero', 'fmSuero'):
    for i in range(6): x = -182 + i * 11; caja('suero', x + 1, x + 10, 68, 91, Z0 + 5, Z0 + 9, 'suero', 1.4, 8); plano('bolsa', (x, 66.4, Z0 + 4.4), (11.5, 0, 0), (0, 25, 0), 'bolsa', 30)
with en('fmVendas', 'fmVendas'):
    for i, (x, y) in enumerate(((-100, 92), (-88, 92), (-76, 92), (-94, 83), (-82, 83))): obj('venda', torno(x, Z0 + 10, [(0, y), (5.6, y), (5.8, y - 1), (5.8, y - 8), (5.4, y - 8.8), (2, y - 8.8), (1.6, y - 7), (0, y - 7)], 14), 'hueso')
    obj('alcohol', torno(-62, Z0 + 10, [(0, 92), (4.6, 92), (4.8, 80), (2.6, 76), (2.4, 73), (0, 73)], 12), 'suero'); caja('alcohol-tapa', -64.2, -59.8, 70, 73.5, Z0 + 8, Z0 + 12, 'azul', .6, 4)
# la heladera de las vacunas, apagada
with en(cosa='fmHeladera'):
    caja('heladera', 122, 186, 50, F - 3, 176, 236, 'heladera', 2.4, 10); caja('puerta', 126, 182, 56, 132, 173, 177, 'heladera', 1.2, 10); caja('vidrio', 131, 177, 61, 127, 172, 174, 'vidrio', .8, 12); caja('manija', 128, 130.4, 80, 112, 168.6, 171, 'metal', .8, 8); caja('zocalo', 126, 182, 136, 176, 174, 178, 'canto', 1, 12)
    for y in (78, 95, 112): caja('rejita', 132, 176, y, y + 1, 170.6, 172, 'estante', .3, 20)
    for x, y in ((140, 78), (148, 78), (160, 95), (138, 112)): obj('ampolla', torno(x, 170.6, [(0, y), (1.6, y), (1.6, y - 6), (.8, y - 8), (0, y - 8)], 7), 'suero')

# ---------- la farmacéutica ----------
for n, c in (('mujer', False), ('mujer-ojos', True)): im = np.array(mujer(c)); pinta(n, im)
with en(cosa='fmFarma'): plano('mujer', (-34, 46, -4), (100, 0, 0), (0, 124, 0), 'mujer', 14, relieve=.1)
with en('parpadea'): plano('mujer-ojos', (-34, 46, -4.6), (100, 0, 0), (0, 124, 0), 'mujer-ojos', 14, relieve=.1)

# ---------- el mostrador, bien cerca ----------
Y = 128.; caja('mostrador', -XP + 1, XP - 1, Y + 4, F, -76, -30, 'formica', 1, 14); caja('tapa', -XP + 1, XP - 1, Y, Y + 4.6, -82, -26, 'canto', 1.4, 12); [caja('junta', x, x + 1, Y + 6, F, -76.6, -75, 'oscura', .2, 20) for x in range(-150, 190, 60)]
def vacia(d): d.rectangle((0, 0, 33, 19), fill=(206, 208, 200)); d.rectangle((0, 0, 33, 4), fill=(60, 120, 170)); d.rectangle((3, 7, 20, 9), fill=(70, 74, 90)); d.rectangle((3, 12, 14, 13), fill=(150, 150, 150)); d.rectangle((24, 8, 30, 14), fill=(190, 70, 60))
dib('vacia', 34, 20, vacia)
with en(cosa='fmCaja'):
    a, b, z0, z1 = -124, -88, -66, -42; plano('caja-frente', (a, Y - 21, z0), (36, 0, 0), (0, 21, 0), 'vacia', 30); caja('caja-atras', a, b, Y - 21, Y, z1 - .8, z1, 'carton', .2, 12); [caja('caja-lado', x, x + .8, Y - 21, Y, z0, z1, 'carton', .2, 12) for x in (a, b - .8)]
    n0 = len(OBJ); caja('tapa1', a, b, Y - 21.6, Y - 21, z1, z1 + 14, 'carton', .2, 12); [o.data.transform(Matrix.Translation(B((a + b) / 2, Y - 21, z1)) @ Matrix.Rotation(.9, 4, 'X') @ Matrix.Translation(-B((a + b) / 2, Y - 21, z1))) for o in OBJ[n0:]]
def receta(d, k=(232, 228, 212)): d.rectangle((0, 0, 23, 29), fill=k); d.rectangle((2, 2, 9, 3), fill=(50, 120, 86)); [d.line((2, y, 2 + int(q.integers(9, 19)), y), fill=(70, 76, 120)) for y in range(7, 24, 3)]; d.arc((12, 22, 20, 28), 160, 400, fill=(50, 60, 130))
for i in range(3): dib(f'receta{i}', 24, 30, lambda d: receta(d, ((232, 228, 212), (222, 226, 226), (236, 226, 196))[i]))
with en(cosa='fmRecetas'):
    for i, (x, z, g) in enumerate(((-66, -70, .1), (-60, -67, -.16), (-63, -72, .3), (-58, -70, .02))): c_, s_ = math.cos(g), math.sin(g); plano('receta', (x, Y - .6 - i * .5, z + 32), (24 * c_, 0, 24 * s_), (30 * s_, 0, -30 * c_), f'receta{i % 3}', 14)
# la lámpara de querosén, el timbre y la balanza
LX, LZ = 104, -52
obj('lampara', torno(LX, LZ, [(0, Y), (9, Y), (9.4, Y - 2), (8, Y - 5), (8.4, Y - 9), (5, Y - 12), (3.4, Y - 13), (4.6, Y - 15), (4.6, Y - 17), (0, Y - 17)], 16), 'laton'); obj('tubo', torno(LX, LZ, [(4, Y - 17), (6.4, Y - 22), (6, Y - 28), (3.6, Y - 36), (3.6, Y - 42), (3.2, Y - 42)], 14), 'pantalla', emite=.55); obj('llama', torno(LX, LZ, [(0, Y - 17), (2, Y - 20), (1.4, Y - 25), (0, Y - 29)], 8), 'luz', emite=1.6)
obj('timbre', torno(66, -60, [(0, Y), (7, Y), (7, Y - 1.6), (6, Y - 4), (3.4, Y - 6.4), (1, Y - 7), (1, Y - 9), (0, Y - 9)], 16), 'metal')
caja('balanza', 134, 168, Y - 9, Y, -66, -40, 'verde', 1.6, 7); obj('plato', torno(151, -53, [(2, Y - 9), (2, Y - 13), (15, Y - 14.4), (15.4, Y - 15.4), (0, Y - 14)], 18), 'metal'); caja('visor', 140, 162, Y - 7, Y - 2.6, -67, -65.6, 'hueso', .4, 8)
