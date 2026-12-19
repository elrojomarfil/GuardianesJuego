# Espe en el placard (Cap. 4), en el estilo del juego. Uso: python3 tools/arte/espe_placard.py arte/espe-placard.png
# Espe en el placard, dibujada en el estilo del juego: formas planas, 2-3 tonos y contorno oscuro.
# La pose y el encuadre salen de la foto de Cris (espeenclapard1), calcados a 126x108; el juego la dibuja al doble.
import sys
import numpy as np
from PIL import Image, ImageDraw
W, H = 126, 108
def hx(h): return tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))
K = hx('#140c08')  # contorno
img = np.zeros((H, W, 3), np.uint8)
def m(poly=None, ell=None):
    im = Image.new('L', (W, H), 0); d = ImageDraw.Draw(im)
    if poly: d.polygon(poly, fill=1)
    if ell: d.ellipse(ell, fill=1)
    return np.asarray(im).astype(bool)
def sh(a, dx, dy):
    b = np.zeros_like(a); ys = slice(max(dy, 0), H + min(dy, 0)); yd = slice(max(-dy, 0), H + min(-dy, 0)); xs = slice(max(dx, 0), W + min(dx, 0)); xd = slice(max(-dx, 0), W + min(-dx, 0))
    b[ys, xs] = a[yd, xd]; return b
def edge(a): return a & ~(sh(a, 1, 0) & sh(a, -1, 0) & sh(a, 0, 1) & sh(a, 0, -1))
def part(a, base, dark, light=None, out=True, sd=(-2, -2), lt=(1, 1)):
    """pinta una parte: base, sombra abajo/derecha (lejos de la linterna), luz arriba/izquierda y contorno"""
    img[a] = hx(base)
    s = a & ~sh(a, *sd); img[s] = hx(dark)
    if light: l = a & ~sh(a, *lt) & ~s; img[l] = hx(light)
    if out: img[edge(a)] = K
def lines(pts, col, w=1):
    im = Image.fromarray(img); ImageDraw.Draw(im).line(pts, fill=hx(col), width=w); img[:] = np.asarray(im)
def px(x, y, col): img[y, x] = hx(col)

# ---- el fondo: el adentro del placard, oscuro, con el ruedo de la ropa colgada arriba
img[:] = hx('#0e0a08')
for x0, x1, c, d in [(31, 40, '#8a7a64', '#5a4e40'), (40, 49, '#3a2a20', '#241a14'), (49, 58, '#c8b8a0', '#8a7c68'), (58, 66, '#7a2430', '#4e1820')]:
    a = m([(x0, 0), (x1, 0), (x1 - 1, 5 + (x0 % 3)), (x0 + 1, 6 + (x1 % 2))]); part(a, c, d)
for (x, y) in [(51, 2), (54, 4), (52, 5), (56, 1)]: px(x, y, '#b0505a')  # florcitas de la camisa
img[96:, 30:72] = hx('#20140c'); img[96, 30:72] = hx('#3a2616')  # el piso del placard

# ---- Espe (de atrás para adelante)
hair = hx('#b07f4f')
pelo_atras = m([(43, 11), (51, 6), (62, 6), (69, 11), (72, 20), (72, 44), (66, 40), (60, 34), (48, 36), (42, 46), (38, 58), (35, 66), (31, 64), (31, 48), (34, 32), (38, 20)])
part(pelo_atras, '#9a6c40', '#6e4a2a', '#c09060')
for pts in [[(40, 24), (36, 40), (34, 58)], [(43, 20), (40, 34), (38, 46)], [(68, 16), (70, 30), (70, 40)], [(46, 14), (42, 28)]]: lines(pts, '#6e4a2a')
# el vestido que cae al costado (en la sombra)
falda = m([(38, 50), (46, 48), (48, 64), (47, 80), (40, 90), (31, 92), (31, 70)])
part(falda, '#2c331a', '#1c2210', '#3f4826')
for pts in [[(36, 60), (34, 86)], [(42, 62), (40, 86)]]: lines(pts, '#1c2210')
# piernas: canillas
for poly in [[(50, 64), (57, 64), (57, 77), (50, 77)], [(63, 64), (70, 64), (70, 78), (63, 78)]]:
    part(m(poly), '#e3b48c', '#b8865f', '#f0c8a0')
img[64:78, 58:63] = hx('#1a1210')  # el hueco entre las piernas
# medias (arrugadas)
for poly in [[(48, 75), (58, 75), (59, 79), (58, 84), (48, 84), (47, 79)], [(62, 76), (71, 76), (71, 84), (62, 84)]]:
    part(m(poly), '#f0ebde', '#bdb5a6')
for y, x0, x1 in [(78, 49, 56), (81, 50, 57), (79, 63, 69), (82, 64, 70)]: lines([(x0, y), (x1, y)], '#bdb5a6')
# zapatos bordó con cordones
for poly, lz in [([(47, 84), (59, 84), (60, 89), (61, 96), (45, 97), (45, 90)], [(50, 86), (56, 86), (50, 88), (56, 88)]), ([(62, 84), (71, 84), (71, 95), (61, 96), (61, 89)], [(64, 86), (69, 86), (64, 88), (69, 88)])]:
    part(m(poly), '#7a2b26', '#4c1a17', '#9a4038')
    for i in range(0, len(lz), 2): lines([lz[i], lz[i + 1]], '#d8c8b8')
# las rodillas, tapadas por el vestido
for poly in [[(44, 44), (52, 42), (59, 44), (60, 58), (59, 66), (52, 68), (45, 67), (43, 56)], [(60, 43), (66, 41), (71, 42), (72, 60), (72, 67), (66, 68), (61, 66)]]:
    part(m(poly), '#5f6b3a', '#3f4826', '#7f8c50')
lines([(53, 48), (54, 62)], '#3f4826'); lines([(66, 47), (66, 61)], '#3f4826')  # pliegues
# la cara (asoma entre el pelo, la tapa abajo el brazo)
cara = m(ell=(49, 15, 66, 36))
part(cara, '#e3b48c', '#b8865f', '#f0c8a0', out=False)
img[edge(cara)] = hx('#6e4a2a')
# ojos grandes, mirando
for ex in (52, 59):
    img[25:28, ex:ex + 4] = hx('#f0ebde'); img[25:28, ex + 1:ex + 3] = hx('#3a2418'); px(ex + 1, 25, '#f0ebde')
    lines([(ex, 24), (ex + 3, 24)], '#5a3a22')  # párpado
    lines([(ex, 28), (ex + 3, 28)], '#c99a74')  # ojera
lines([(52, 22), (55, 21)], '#6e4a2a'); lines([(59, 21), (62, 22)], '#6e4a2a')
px(57, 30, '#b8865f'); px(56, 31, '#b8865f')  # nariz
# flequillo desprolijo
fleq = m([(48, 14), (54, 12), (62, 12), (67, 16), (66, 22), (63, 19), (61, 23), (58, 18), (55, 22), (52, 19), (50, 24), (48, 21)])
part(fleq, '#b07f4f', '#7d5632', '#d2a273')
lines([(49, 22), (48, 31)], '#9a6c40'); lines([(66, 20), (67, 30)], '#9a6c40')  # mechones a los costados de la cara
# la vincha roja
lines([(46, 16), (49, 13), (53, 11), (60, 11), (64, 13), (67, 16)], '#cc302b', 2); lines([(47, 17), (50, 15), (53, 13), (60, 13), (64, 15), (66, 17)], '#86201c')
# los brazos cruzados sobre las rodillas (tapan la boca)
brazo_atras = m([(38, 38), (46, 35), (58, 34), (70, 31), (71, 40), (60, 42), (48, 44), (40, 45), (36, 42)])
part(brazo_atras, '#d8a47c', '#a8764f', '#e8bc94')
brazo_adelante = m([(40, 33), (50, 31), (60, 32), (70, 29), (71, 34), (62, 38), (52, 41), (44, 41), (38, 38)])
part(brazo_adelante, '#e3b48c', '#b8865f', '#f0c8a0')
mano_i = m(ell=(36, 32, 43, 40)); part(mano_i, '#e3b48c', '#b8865f', '#f0c8a0')
lines([(38, 35), (40, 35)], '#b8865f'); lines([(38, 37), (40, 37)], '#b8865f')  # dedos
mano_d = m(ell=(65, 27, 72, 34)); part(mano_d, '#e3b48c', '#b8865f')
# mechones que caen por delante de los brazos
for pts in [[(45, 26), (42, 33), (41, 40)], [(47, 28), (45, 36)]]: lines(pts, '#9a6c40')

# ---- las puertas: la izquierda abierta hacia vos, la derecha entornada (la tapa a la mitad)
def madera(x0, x1, y0, y1, base, oscuro, claro, seed):
    img[y0:y1, x0:x1] = hx(base); r = np.random.default_rng(seed)
    for x in range(x0 + 3, x1 - 1, 5):
        y = y0 + int(r.integers(0, 12))
        while y < y1 - 2:
            l = int(r.integers(6, 20)); img[y:min(y + l, y1 - 2), x] = hx(oscuro if r.random() < .7 else claro); y += l + int(r.integers(4, 14))
madera(0, 27, 0, H, '#7a4a28', '#6c4024', '#865230', 1)
img[:, 0:3] = hx('#4a2c16'); img[:, 27:31] = hx('#a06a3c'); img[:, 30] = K  # el canto de la hoja abierta
img[56:66, 28:30] = hx('#c8c0b0'); img[56:66, 27] = hx('#6a6060')  # la bisagra
madera(71, W, 0, 102, '#8a5530', '#7a4a28', '#96603a', 2)
img[:, 71] = K; img[:, 72:74] = hx('#a06a3c')  # el canto de la hoja entornada
img[102:, 71:] = hx('#2a1a10'); img[102, 71:] = hx('#140c08')  # el piso de la pieza
for x in range(74, W, 9): img[103:, x] = hx('#3a2616')
Image.fromarray(img).save(sys.argv[1])
