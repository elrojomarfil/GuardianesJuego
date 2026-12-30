"""arte/sol.png (Cap. 2) y arte/sol-1.png (Cap. 1, con la luna del otro lado): a qué partes del suelo llega la luna entre los árboles y las casas. El aire de la pantalla (shaders/final.gdshader) saca de acá los rayos.
    python herramientas/sol.py [uno]      ASOL tiene que ser igual al de scripts/ajustes.gd"""
import json, os
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter
import sys
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'); UNO = 'uno' in sys.argv; ASOL = np.array((-.62 if UNO else .62, .60, -.42)); LX, LZ, MX, MZ = 384., 160., 1536, 640
m = json.load(open(f'{D}/datos/mapa.json')); X, Z = np.meshgrid((np.arange(MX) + .5) / MX * LX - LX / 2, (np.arange(MZ) + .5) / MZ * LZ - LZ / 2); A = np.zeros((MZ, MX)); R = np.random.default_rng(3)
def pone(x, z, r, y): i, j, n = int((x / LX + .5) * MX), int((z / LZ + .5) * MZ), int(r * 4) + 2; s = np.s_[max(0, j - n):j + n, max(0, i - n):i + n]; A[s] = np.where(np.hypot(X[s] - x, Z[s] - z) < r, np.maximum(A[s], y), A[s])
for x, _, z, t in m['alamos']: pone(x, z, .75, t)
for x, _, z, r in m['algarrobos']: [pone(x + R.normal(0, r * .45), z + R.normal(0, r * .45), r * .3, r * R.uniform(1.1, 1.7)) for _ in range(16)]
for x0, x1, z0, z1, _ in m['pisos']: g = x1 - x0 > 12; A[(X > x0) & (X < x1) & (Z > z0) & (Z < z1)] = 4.6 if g else 3.2
luz = np.ones((MZ, MX)); h = ASOL / ASOL[1]
for y in np.arange(.4, 10, .22):
    i, j = np.clip(((X + h[0] * y + LX / 2) / LX * MX).astype(int), 0, MX - 1), np.clip(((Z + h[2] * y + LZ / 2) / LZ * MZ).astype(int), 0, MZ - 1); luz *= np.where(A[j, i] > y, .72, 1.)
Image.fromarray((gaussian_filter(np.clip(luz, 0, 1), .9) * 255).astype('u1')).save(f'{D}/arte/sol{"-1" * UNO}.png', optimize=True)
