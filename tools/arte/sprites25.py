#!/usr/bin/env python3
"""Rehace los sprites para el 2.5D a partir de las hojas originales (mismos cuadros, mismo tamaño, mismas posiciones).

Para cada hoja de arte/ escribe dos en arte/25/:
  X.png    el dibujo, con más tonos por material: volumen, pliegues, trama de la tela y del pelo, y el contorno teñido
           con el color de lo que rodea (antes era negro parejo)
  X-n.png  el mapa de normales (R = x, G = y; B = cuánto brilla), para que la linterna, la luna y los faroles le den volumen

Uso: python3 tools/arte/sprites25.py [hoja…]   (necesita numpy, scipy y Pillow). Correrlo cada vez que cambia una hoja de arte/.
"""
import json, os, sys
import numpy as np
from PIL import Image
from scipy import ndimage as nd
from scipy.cluster.hierarchy import fcluster, linkage

HOJAS = ['personajes', 'mutado', 'vecinos', 'ascensor', 'agarres']
RAIZ = os.path.join(os.path.dirname(__file__), '..', '..', 'arte')


def lab(c):
    c = np.asarray(c, float) / 255
    c = np.where(c > .04045, ((c + .055) / 1.055) ** 2.4, c / 12.92)
    x = c @ np.array([[.4124, .2126, .0193], [.3576, .7152, .1192], [.1805, .0722, .9505]]) / [.9505, 1, 1.089]
    f = np.where(x > .008856, np.cbrt(x), 7.787 * x + 16 / 116)
    return np.stack([116 * f[..., 1] - 16, 500 * (f[..., 0] - f[..., 1]), 200 * (f[..., 1] - f[..., 2])], -1)


def rgb(l):
    y = (l[..., 0] + 16) / 116
    f = np.stack([y + l[..., 1] / 500, y, y - l[..., 2] / 200], -1)
    x = np.where(f > .2069, f ** 3, (f - 16 / 116) / 7.787) * [.9505, 1, 1.089]
    c = np.clip(x @ np.array([[3.2406, -.9689, .0557], [-1.5372, 1.8758, -.204], [-.4986, .0415, 1.057]]), 0, 1)
    return np.clip(np.where(c > .0031308, 1.055 * c ** (1 / 2.4) - .055, 12.92 * c), 0, 1) * 255


def blur(h, m, s):
    """Suaviza h solo adentro de m."""
    k = nd.gaussian_filter(m.astype(np.float32), s)
    return nd.gaussian_filter(np.where(m, h, 0).astype(np.float32), s) / np.maximum(k, 1e-3)


def hoja(n):
    im = np.array(Image.open(f'{RAIZ}/{n}.png').convert('RGBA'))
    a = im[..., 3] > 100
    col, inv = np.unique(im[..., :3].reshape(-1, 3), axis=0, return_inverse=True)
    inv = inv.reshape(a.shape)
    L = lab(col)
    # familias de color: la misma tela, la misma piel, en todos sus tonos
    fam = fcluster(linkage(L[:, 1:] + np.stack([L[:, 0] * .06, L[:, 0] * 0], 1), 'complete'), 17, 'distance')
    linea = L[:, 0] < 9  # el contorno
    F = np.where(a, fam[inv], 0)
    ln = linea[inv] & a
    F[ln] = 9999
    P = L[inv].astype(np.float32)
    # altura: cada parte es un bulto redondeado, y todo el cuerpo es otro más grande
    borde = np.zeros(a.shape, bool)
    for dy, dx in ((0, 1), (1, 0), (0, -1), (-1, 0)):
        borde |= np.roll(F, (dy, dx), (0, 1)) != F
    d = nd.distance_transform_edt(a & ~borde & ~ln) + .5
    ds = nd.distance_transform_edt(a)
    h = np.sqrt(np.clip(1 - (1 - np.clip(d / 4.5, 0, 1)) ** 2, 0, 1)) * 2.6 + np.sqrt(np.clip(1 - (1 - np.clip(ds / 9, 0, 1)) ** 2, 0, 1)) * 4.6
    # lo que estaba pintado claro sobresale y lo oscuro se hunde (pliegues, músculos, cara)
    cuerpo = a & ~ln
    base = blur(P[..., 0], cuerpo, 2.6)
    h += np.clip((P[..., 0] - base) / 16, -1, 1) * np.where(ln, 0, .8)
    h = blur(h, a, .75)
    gy, gx = np.gradient(h)
    N = np.stack([-gx * .8, -gy * .8, np.ones_like(h)], -1)
    N /= np.linalg.norm(N, axis=-1, keepdims=True)
    # el dibujo: el color medio de cada material con una luz pareja de arriba y un poco de costado, en escalones
    medio = np.zeros((fam.max() + 1, 3), np.float32)
    cuenta = np.bincount(inv[a], minlength=len(col))
    for k in range(1, fam.max() + 1):
        q = (fam == k) & ~linea
        if q.any():
            medio[k] = np.average(L[q], axis=0, weights=cuenta[q] + 1)
    luz = np.array([.3, -.72, .62]); luz /= np.linalg.norm(luz)
    s = np.clip(N @ luz, 0, 1)
    yy, xx = np.indices(a.shape)
    # la trama y el tramado se cuentan desde la esquina de cada cuadro: así no titilan al animar
    fx, fy = np.zeros(a.shape, int), np.zeros(a.shape, int)
    fr = json.load(open(f'{RAIZ}/{n}.json'))['frames']
    for f in (fr.values() if isinstance(fr, dict) else fr):
        f = f['frame']; c = (slice(f['y'], f['y'] + f['h']), slice(f['x'], f['x'] + f['w']))
        fx[c], fy[c] = f['x'], f['y']
    yy, xx = yy - fy, xx - fx
    bay = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]])[yy % 4, xx % 4] / 16 - .47
    trama = nd.gaussian_filter(np.random.default_rng(7).normal(size=(256, 256)), (.9, .45), mode='wrap') * 1.6
    ruido = trama[yy % 256, xx % 256]  # trama: vetas verticales finas
    ton = (s - .62) * 33 + ruido * .8
    ton = np.round(ton / 4.6 + bay * .55) * 4.6
    l2 = P.copy()
    l2[..., 0] += ton * np.clip(P[..., 0] / 42, .3, 1)
    # las sombras se van al azul violeta y las luces a cálido
    t = np.clip(ton / 14, -1, 1)
    l2[..., 1] += np.where(t < 0, -t * 2.5, t * 1.2)
    l2[..., 2] += np.where(t < 0, t * 6, t * 3.5)
    brillante = P[..., 0] > 84  # ojos, dientes, fogonazos: quedan como están
    croma = np.hypot(P[..., 1], P[..., 2]) > 62
    l2[brillante | croma] = P[brillante | croma]
    # el contorno toma el color de lo que tiene al lado, muy oscuro
    vec = np.zeros_like(P); w = np.zeros(a.shape, np.float32)
    for dy, dx in ((0, 1), (1, 0), (0, -1), (-1, 0), (1, 1), (-1, -1), (1, -1), (-1, 1)):
        q = np.roll(cuerpo, (dy, dx), (0, 1)); vec += np.roll(P, (dy, dx), (0, 1)) * q[..., None]; w += q
    vec /= np.maximum(w, 1)[..., None]
    q = ln & (w > 0)
    l2[q] = np.stack([vec[q][:, 0] * .2 + 3.5, vec[q][:, 1] * .55 + 1, vec[q][:, 2] * .5 - 4], -1)
    out = np.dstack([rgb(l2), im[..., 3]]).round().astype(np.uint8); out[~a, :3] = 0
    esp = np.clip((P[..., 0] - 20) / 200 + .1, 0, 1); esp[ln] = 0
    nm = np.dstack([N[..., 0] * 127 + 128, N[..., 1] * 127 + 128, esp * 255, np.where(a, 255, 0)]).round().astype(np.uint8); nm[~a] = 0
    os.makedirs(f'{RAIZ}/25', exist_ok=True)
    Image.fromarray(out).save(f'{RAIZ}/25/{n}.png', optimize=True)
    Image.fromarray(nm).save(f'{RAIZ}/25/{n}-n.png', optimize=True)
    print(n, im.shape, 'materiales', fam.max())


if __name__ == '__main__':
    for n in sys.argv[1:] or HOJAS:
        hoja(n)
