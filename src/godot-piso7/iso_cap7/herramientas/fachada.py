# El frente y el techo de la casa de los vecinos, sobre Necochea, pegada a San Francisco. Inventada: una casa baja de principios de siglo, de las que quedan en el Centro.
# python3 iso_cap7/herramientas/fachada.py   (desde src/godot-piso7)
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
P = 26; az = np.random.default_rng(11); W, H, F = int(11.8 * P), int(4.8 * P), int(9.0 * P); PUERTA = 8.9 # metros desde la izquierda
g = lambda a, n: Image.fromarray(np.clip(a, 0, 255).astype('uint8')).save('iso_cap7/arte/' + n + '.png')
a = np.zeros((H, W, 3), float); a[:] = (176, 146, 98); a *= az.uniform(.95, 1.04, (H, W, 1)); im = Image.fromarray(a.astype('uint8')); d = ImageDraw.Draw(im)
# revoque caído: se ve el adobe
for x, y, r in [(46, 88, 13), (150, 40, 10), (176, 92, 9), (268, 34, 12), (12, 48, 9)]:
    m = [(x + r * np.cos(t) * az.uniform(.6, 1.25), y + r * .7 * np.sin(t) * az.uniform(.6, 1.25)) for t in np.linspace(0, 6.28, 13)]; d.polygon(m, fill=(120, 84, 58), outline=(206, 180, 134))
    for k in range(int(y - r), int(y + r), 4): d.line([(x - r * .5, k), (x + r * .5, k)], fill=(98, 66, 46))
C, O, S = (206, 188, 152), (120, 98, 70), (88, 74, 62)
d.rectangle((0, 0, W, 5), fill=C); d.rectangle((0, 6, W, 7), fill=O); d.rectangle((0, 19, W, 23), fill=C); d.rectangle((0, 24, W, 24), fill=O)
for x in range(6, W, 13): d.rectangle((x, 9, x + 4, 17), fill=(150, 122, 82)); d.line([(x, 9), (x + 4, 9)], fill=O)
d.rectangle((0, H - 21, W, H), fill=S); d.line([(0, H - 22), (W, H - 22)], fill=C)
for x in range(0, W, 26): d.line([(x, H - 20), (x, H)], fill=(70, 58, 50))
for cx in (2.3, 5.6): # ventanas altas con reja y postigos cerrados
    x = int(cx * P); d.rectangle((x - 20, 34, x + 20, 103), fill=C); d.rectangle((x - 23, 30, x + 23, 34), fill=C); d.line([(x - 23, 35), (x + 23, 35)], fill=O); d.rectangle((x - 16, 39, x + 16, 101), fill=(62, 82, 74)); d.line([(x, 39), (x, 101)], fill=(28, 36, 34))
    for y in range(42, 100, 3): d.line([(x - 13, y), (x - 3, y)], fill=(44, 60, 55)); d.line([(x + 3, y), (x + 13, y)], fill=(44, 60, 55))
    for k in range(-14, 16, 5): d.line([(x + k, 38), (x + k, 103)], fill=(26, 24, 28))
    for y in (52, 88): d.line([(x - 17, y), (x + 17, y)], fill=(26, 24, 28))
    d.rectangle((x - 22, 103, x + 22, 106), fill=C); d.line([(x - 22, 107), (x + 22, 107)], fill=O)
x = int(PUERTA * P); d.rectangle((x - 24, 40, x + 24, H), fill=C); d.rectangle((x - 17, 52, x + 17, H), fill=(18, 12, 12)); d.rectangle((x + 29, 66, x + 37, 72), fill=(48, 72, 120)); d.point([(x + 31, 69), (x + 33, 68), (x + 35, 70)], fill=(230, 230, 220))
d.rectangle((W - 5, 0, W - 3, H), fill=(108, 104, 100))
a = np.asarray(im).astype(float); s = Image.new('L', (W, H), 0); q = ImageDraw.Draw(s); q.rectangle((0, 24, W, 30), fill=150); q.rectangle((0, H - 6, W, H), fill=130)
for i in range(16): x0 = int(az.integers(0, W)); q.line([(x0, 24), (x0 + int(az.integers(-2, 3)), int(az.integers(40, 80)))], fill=110, width=2)
a *= 1 - .5 * np.asarray(s.filter(ImageFilter.GaussianBlur(2))).astype(float)[..., None] / 255; g(a, 'vecinos-frente')
t = np.zeros((F, W, 3), float); t[:] = (112, 108, 106)
for x in range(W): t[:, x] *= [.78, .92, 1.06, 1.12, 1.0, .88][x % 6]
for y in (60, 122, 184): t[y:y + 2] *= .6
o = Image.new('L', (W, F), 0); q = ImageDraw.Draw(o)
for i in range(46): x, y, r = az.integers(0, W), az.integers(0, F), az.integers(3, 14); q.ellipse((x - r / 2, y - r, x + r / 2, y + r), fill=int(az.integers(80, 200)))
o = np.asarray(o.filter(ImageFilter.GaussianBlur(1.5))).astype(float)[..., None] / 255; t = t * (1 - o) + np.array([116, 66, 42]) * o * az.uniform(.8, 1.1, (F, W, 1)); t[-8:] *= .55; g(t, 'vecinos-techo')
