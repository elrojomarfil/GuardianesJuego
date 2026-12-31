# Los dibujos de la casa donde se refugian (piso y dos paredes, con la sombra de los muebles ya pintada) y la hoja con el sol de Espe.
# python3 iso_cap7/herramientas/casa.py   (desde src/godot-piso7)
import numpy as np
from PIL import Image, ImageFilter, ImageDraw
P = 26; A = 'iso_cap7/arte/'; az = np.random.default_rng(5)
def guarda(a, n): Image.fromarray(np.clip(a, 0, 255).astype('uint8')).save(A + n + '.png')
W, H, T = int(8.0 * P), int(6.4 * P), int(3.0 * P)
# piso de pinotea, con alfombra
a = np.zeros((H, W, 3), float)
for y in range(0, H, 5):
    x = -az.integers(0, 40)
    while x < W:
        l = az.integers(34, 70); c = np.array([104, 70, 44]) * az.uniform(.78, 1.12); a[y:y + 5, max(0, x):max(0, x + l)] = c; a[y:y + 5, max(0, min(W - 1, x))] *= .6; x += l
    a[y] *= .62
a *= az.uniform(.94, 1.05, (H, W, 1))
im = Image.fromarray(np.clip(a, 0, 255).astype('uint8')); d = ImageDraw.Draw(im); R = (66, 52, 152, 122); d.rectangle(R, fill=(96, 30, 34)); d.rectangle((R[0] + 4, R[1] + 4, R[2] - 4, R[3] - 4), outline=(176, 128, 70)); d.rectangle((R[0] + 10, R[1] + 10, R[2] - 10, R[3] - 10), outline=(58, 20, 30))
for x in range(R[0] + 14, R[2] - 12, 9):
    for y in range(R[1] + 14, R[3] - 12, 9): d.point([(x, y), (x + 1, y), (x, y + 1), (x + 3, y + 2)], fill=(140, 72, 48))
for y in range(R[1], R[3], 2): d.point([(R[0] - 1, y), (R[2] + 1, y)], fill=(176, 150, 110))
a = np.asarray(im).astype(float); s = Image.new('L', (W, H), 0); q = ImageDraw.Draw(s)
q.rectangle((0, 0, W, 12), fill=150); q.rectangle((0, 0, 12, H), fill=150)
for m in [(2.9, 2.5, 4.9, 3.7), (0.2, 3.4, 1.4, 5.8), (4.6, 0.1, 6.6, 0.95), (6.2, 3.6, 7.6, 5.6)]: q.rectangle([int(v * P) for v in m], fill=190)
s = np.asarray(s.filter(ImageFilter.GaussianBlur(5))).astype(float)[..., None] / 255; guarda(a * (1 - .6 * s), 'casa-piso')
def pared(w, puerta=None, ventana=None):
    a = np.zeros((T, w, 3), float); a[:] = (122, 112, 84)
    for x in range(0, w, 8): a[:, x:x + 1] = (104, 94, 72); a[:, (x + 4) % w] = (134, 122, 92)
    for y in range(4, T, 12):
        for x in range(2, w, 8): a[y:y + 2, x:x + 3] = (148, 118, 84)
    n = az.uniform(.93, 1.05, (T, w, 1)); a *= n; m = Image.new('L', (w, T), 0); q = ImageDraw.Draw(m)
    for i in range(6): x, y, r = az.integers(0, w), az.integers(0, 34), az.integers(8, 22); q.ellipse((x - r, y - r, x + r, y + r), fill=90)
    q.rectangle((0, 0, 5, T), fill=130); q.rectangle((0, T - 5, w, T), fill=120); m = np.asarray(m.filter(ImageFilter.GaussianBlur(6))).astype(float)[..., None] / 255; a *= 1 - .5 * m
    a[T - 28:T - 6] *= (.72, .62, .58); a[T - 29:T - 27] = (84, 60, 40); a[T - 6:] = (62, 42, 30); a[T - 6] = (96, 66, 44); a[:3] = (92, 82, 66)
    im = Image.fromarray(np.clip(a, 0, 255).astype('uint8')); d = ImageDraw.Draw(im)
    if puerta: x = int(puerta * P); d.rectangle((x - 2, T - 58, x + 26, T), fill=(70, 46, 32)); d.rectangle((x, T - 56, x + 24, T), fill=(108, 72, 46)); d.rectangle((x + 4, T - 52, x + 20, T - 32), outline=(78, 50, 34)); d.rectangle((x + 4, T - 27, x + 20, T - 6), outline=(78, 50, 34)); d.rectangle((x + 20, T - 29, x + 22, T - 27), fill=(210, 170, 90)); d.rectangle((x - 4, T - 40, x + 28, T - 36), fill=(132, 98, 62)); d.rectangle((x - 4, T - 36, x + 28, T - 36), fill=(76, 52, 34))
    if ventana:
        x = int(ventana * P); d.rectangle((x - 2, 14, x + 36, 50), fill=(66, 44, 32)); d.rectangle((x, 16, x + 34, 48), fill=(18, 20, 32)); 
        for i, (y, g) in enumerate([(18, 1), (27, -2), (36, 2), (43, -1)]): d.polygon([(x - 5, y + g), (x + 39, y - g), (x + 39, y - g + 6), (x - 5, y + g + 6)], fill=[(140, 104, 66), (118, 84, 54), (150, 112, 72), (126, 92, 58)][i]); d.line([(x - 5, y + g + 6), (x + 39, y - g + 6)], fill=(72, 50, 34)); d.point([(x - 2, y + g + 3), (x + 36, y - g + 3)], fill=(40, 34, 34))
    return im
pared(W, puerta=1.6, ventana=3.4).save(A + 'casa-norte.png'); g = pared(H); d = ImageDraw.Draw(g)
for x, y, w, h, c in [(30, 14, 16, 20, (150, 132, 108)), (54, 18, 12, 14, (116, 100, 96)), (72, 12, 14, 18, (138, 120, 92))]: d.rectangle((x, y, x + w, y + h), fill=(74, 50, 32)); d.rectangle((x + 2, y + 2, x + w - 2, y + h - 2), fill=c); d.ellipse((x + w // 2 - 2, y + 5, x + w // 2 + 2, y + 9), fill=(70, 56, 52)); d.rectangle((x + w // 2 - 3, y + 10, x + w // 2 + 3, y + h - 3), fill=(60, 50, 54))
g.save(A + 'casa-oeste.png')
# la hoja con el sol: el mismo trazo que Espe hizo en el vidrio, con crayón
s = Image.open(A + 'sol-trazo.png').convert('RGBA'); t = s.crop(s.getbbox()); k = 44 / max(t.size); t = t.resize((max(1, int(t.width * k)), max(1, int(t.height * k))), Image.LANCZOS); w, h = 64, 74
a = np.zeros((h, w, 4), 'uint8'); a[2:-2, 2:-2] = (228, 218, 194, 255); n = az.integers(-7, 6, (h, w, 1)); a[..., :3] = np.clip(a[..., :3].astype(int) + n * (a[..., 3:] > 0), 0, 255); a[36, 2:-2, :3] = (200, 188, 164); a[2:-2, 32, :3] = (206, 194, 170)
o = np.asarray(t)[..., 3] > 70; y0, x0 = (h - o.shape[0]) // 2 - 3, (w - o.shape[1]) // 2
for y, x in zip(*np.nonzero(o)): a[y0 + y, x0 + x, :3] = (226, 150, 34) if az.random() < .82 else (240, 186, 90)
i = Image.fromarray(a); d = ImageDraw.Draw(i); d.line([(8, 64), (20, 63), (34, 65), (55, 63)], fill=(74, 120, 66, 255), width=2); i.save(A + 'hoja-sol.png')
