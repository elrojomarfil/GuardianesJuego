"""El valle donde está estacionada la nave, lo que se ve desde el filo: dos macizos del relieve real (modelos/relieve/andes.png) acomodados a los lados, otro cordón atrás y la nieve amontonada contra el casco.
Es el mismo lugar que en la cinemática (iso_nave/video/llegada.ogv), cien veces más liviano.   python herramientas/valle.py     deja modelos/valle.glb
Medidas de la cinemática: x a la derecha, adelante es -z y el 0 es el filo. El rojo del color de cada punto dice cuánta nieve tiene."""
import json, math, os, struct
import numpy as np
from scipy.ndimage import gaussian_filter as GF, map_coordinates, zoom
from PIL import Image
RAIZ = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
PISO, NAVE, GIRO, E, FINO, SALE = -270., (-190., 2400.), .24, 21.5, 7.5, 4 # de cada SALE puntos queda uno
def ruido(nx, ny, esc, sem, oct=4):
    r = np.random.default_rng(sem); o = np.zeros((nx, ny))
    for i in range(oct): e = max(1.5, esc / 2 ** i); o += zoom(r.standard_normal((int(nx / e) + 5, int(ny / e) + 5)), e, order=3)[:nx, :ny] / 2 ** i
    return o / o.std()
def crestas(X, Y, l=980., sem=21):
    """Filos y canaletas: cada octava crece sobre la anterior."""
    s = tt = 0; w = 1.; am = .5; r = np.random.default_rng(sem)
    for k in range(6):
        g = r.standard_normal((256, 256)); a = r.uniform(0, 3.1); u = (X * math.cos(a) + Y * math.sin(a)) / l * 2 + r.uniform(0, 200); v = (-X * math.sin(a) + Y * math.cos(a)) / l * 2 + r.uniform(0, 200)
        q = map_coordinates(g, [u, v], order=3, mode='grid-wrap'); q = np.clip(1.08 - np.sqrt(q * q + .012) * .85, 0, 1) ** 1.25; s = s + am * w * q; tt += am; w = np.clip(q * 1.5, .25, 1); am *= .6; l /= 2.03
    return s / tt * 1.35
sua = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
A = np.asarray(Image.open(f'{RAIZ}/../modelos/relieve/andes.png')).astype('f4') * 5
def pico(X, Y, i, j, x0, y0, alto, esc=1 / 3.4, r=80, k=5):
    h = zoom(GF(A[i - r:i + r + 1, j - r:j + r + 1], .6), k, order=3); c = r * k; iy, ix = np.unravel_index(np.argmax(np.where(np.hypot(*(np.mgrid[:h.shape[0], :h.shape[1]] - c)) < 60, h, 0)), h.shape); u = 80 * esc / k
    return (map_coordinates(h, [iy - (Y - y0) / u, ix + (X - x0) / u], order=1, mode='nearest') - h[iy, ix]) * esc + alto
xs = np.arange(-2600, 2601, FINO); ys = np.arange(180, 5300, FINO); X, Y = np.meshgrid(xs, ys, indexing='ij'); n, m = X.shape
a, b, c = pico(X, Y, 1536, 631, -1180, 2950, 690.), pico(X, Y, 1664, 710, 1320, 2850, 560.), pico(X, Y, 1379, 457, 350, 5000, 560.)
xc = NAVE[0] + 150 * np.sin((Y - NAVE[1]) / 900.); l = sua(0, 1, (np.abs(X - xc) - 690 - .1 * np.abs(Y - NAVE[1])) / 620); w = np.clip((X - xc) / 500 + .5, 0, 1); M = np.maximum(a * (1 - w) + b * w, PISO - 40)
Z = PISO + (M - PISO) * l * sua(700, 1700, Y); Z = np.logaddexp(Z / 18, (PISO + (c - PISO) * sua(3300, 4600, Y)) / 18) * 18
pend = lambda: np.hypot(*np.gradient(Z, FINO)); su = sua(.12, .6, pend()); e = 5.5 / FINO; r1, r2, r3 = ruido(n, m, 40 * e, 5, 5), ruido(n, m, 70 * e, 9, 6), ruido(n, m, 150 * e, 12, 4)
Z = Z + su * (crestas(X + 30 * r1, Y + 30 * r2) - .55) * 215 + (1 - su) * 5 * ruido(n, m, 30 * e, 3, 4)
q = np.hypot(((X - NAVE[0]) * math.cos(GIRO) + (Y - NAVE[1]) * math.sin(GIRO)) / (113 * E), ((Y - NAVE[1]) * math.cos(GIRO) - (X - NAVE[0]) * math.sin(GIRO)) / (36 * E)); Z = Z + 26 * np.exp(-((q - 1) / .22) ** 2) * (1 + .5 * r1) * (q < 2)
hu = np.clip((GF(Z, 4 * e) - Z) / 25, -1, 1); nieve = np.clip(1.5 - pend() * .6 + hu * .55 + r2 * .12 + r3 * .08, 0, 1)
gx, gy = np.gradient(GF(Z, 1.2), FINO); no = np.stack([-gx, np.ones_like(gx), gy], -1); no /= np.linalg.norm(no, axis=-1, keepdims=True)
s = (slice(None, None, SALE),) * 2; P = np.stack([X, Z, -Y], -1)[s]; n, m = P.shape[:2]; i = np.arange(n * m).reshape(n, m); a, b, c, d = i[:-1, :-1], i[1:, :-1], i[1:, 1:], i[:-1, 1:]; I = np.stack([a, b, c, a, c, d], -1).reshape(-1, 3)
v = P.reshape(-1, 3); k = np.cross(v[I[:1, 1]] - v[I[:1, 0]], v[I[:1, 2]] - v[I[:1, 0]])[0]; I = I if k[1] > 0 else I[:, ::-1]
K = np.zeros((n * m, 4), 'u1'); K[:, 0] = (nieve[s].ravel() * 255).round(); K[:, 3] = 255
B = [v.astype('<f4').tobytes(), no[s].reshape(-1, 3).astype('<f4').tobytes(), K.tobytes(), I.astype('<u4').tobytes()]; o = np.cumsum([0] + [len(x) for x in B])
T = [(5126, n * m, 'VEC3'), (5126, n * m, 'VEC3'), (5121, n * m, 'VEC4'), (5125, I.size, 'SCALAR')]; ac = [{'bufferView': x, 'componentType': t, 'count': q, 'type': y} for x, (t, q, y) in enumerate(T)]; ac[0].update(min=v.min(0).tolist(), max=v.max(0).tolist()); ac[2]['normalized'] = True
j = json.dumps({'asset': {'version': '2.0'}, 'scene': 0, 'scenes': [{'nodes': [0]}], 'nodes': [{'name': 'valle', 'mesh': 0}], 'meshes': [{'name': 'valle', 'primitives': [{'attributes': {'POSITION': 0, 'NORMAL': 1, 'COLOR_0': 2}, 'indices': 3}]}], 'accessors': ac, 'bufferViews': [{'buffer': 0, 'byteOffset': int(o[x]), 'byteLength': len(B[x])} for x in range(4)], 'buffers': [{'byteLength': int(o[-1])}]}).encode(); j += b' ' * (-len(j) % 4); B = b''.join(B)
open(f'{RAIZ}/modelos/valle.glb', 'wb').write(struct.pack('<III', 0x46546C67, 2, 28 + len(j) + len(B)) + struct.pack('<II', len(j), 0x4E4F534A) + j + struct.pack('<II', len(B), 0x004E4942) + B); print(n, m, len(I), 'caras', (len(j) + len(B)) // 1024, 'KB')
