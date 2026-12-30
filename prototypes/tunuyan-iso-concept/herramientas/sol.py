# PROTOTYPE - NOT FOR PRODUCTION
"""arte/sol.png: a qué partes del suelo llega el sol entre los árboles y la casa. El aire de la pantalla (shaders/final.gdshader) saca de acá los rayos.
    python herramientas/sol.py      ASOL tiene que ser igual al de scripts/ajustes.gd"""
import json, os
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'); ASOL = np.array((.80, .52, -.30)); L, M = 192., 768
m = json.load(open(f'{D}/datos/mapa.json')); e = (np.arange(M) + .5) / M * L - L / 2; X, Z = np.meshgrid(e, e); A = np.zeros((M, M)); R = np.random.default_rng(3)
def pone(x, z, r, y): A[:] = np.where(np.hypot(X - x, Z - z) < r, np.maximum(A, y), A)
for x, _, z, t in m['alamos']: pone(x, z, .75, t)
for x, _, z, r in m['algarrobos']: [pone(x + R.normal(0, r * .45), z + R.normal(0, r * .45), r * .3, r * R.uniform(1.1, 1.7)) for _ in range(16)]
for x0, x1, z0, z1, y in ((8.5, 22.5, -38.5, -27.5, 3.), (8.5, 22.5, -36, -32.5, 4.2), (26.6, 36.4, -41.3, -34, 3.), (64, 73, -9.5, -3.2, 3.8), (56.5, 61.5, -8.4, -3.4, 3.), (86.6, 92, -9, -3.6, 3.6), (56.6, 62, 11, 16, 3.4), (77, 82.5, -12.4, -3.4, 5.), (-77, -71, 20, 25, 2.7)): A[(X > x0) & (X < x1) & (Z > z0) & (Z < z1)] = y
luz = np.ones((M, M)); h = ASOL / ASOL[1]
for y in np.arange(.4, 10, .22):
    i, j = (np.clip(((q + d * y + L / 2) / L * M).astype(int), 0, M - 1) for q, d in ((X, h[0]), (Z, h[2]))); luz *= np.where(A[j, i] > y, .72, 1.)
Image.fromarray((gaussian_filter(np.clip(luz, 0, 1), .9) * 255).astype('u1')).save(f'{D}/arte/sol.png', optimize=True)
