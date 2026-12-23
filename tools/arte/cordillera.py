#!/usr/bin/env python3
"""La cordillera de la portada (dos5d/portada.js), hecha como se hace un cerro: se levanta el terreno y el agua lo gasta.

Simula alzamiento + erosión de ríos (potencia de corriente, esquema implícito de Braun y Willett) y arrastre de ladera; de ahí
salen crestas y quebradas que bajan y se ramifican. Después lo mira de frente, lo alumbra con la luna y lo pasa a pocos tonos.
Escribe arte/25/sierra-lejos.png (la cordillera, nieve solo en lo alto) y arte/25/sierra-cerca.png (la precordillera, oscura).

Uso: pip install numba numpy scipy pillow && python3 tools/arte/cordillera.py
"""
import os
import numpy as np
from numba import njit
from PIL import Image
from scipy.ndimage import gaussian_filter, zoom

SALIDA = os.path.join(os.path.dirname(__file__), '..', '..', 'arte', '25')


def ruido(ny, nx, escala, semilla, octavas=4):
    r = np.random.default_rng(semilla)
    out = np.zeros((ny, nx))
    for o in range(octavas):
        e = max(2, escala / 2 ** o)
        g = r.standard_normal((int(ny / e) + 4, int(nx / e) + 4))
        z = zoom(g, (e, e), order=3)[:ny, :nx]
        out += z / 2 ** o
    return out / np.abs(out).max()


@njit(cache=True)
def erosiona(h, u, pasos, dt, k, m, dif):
    ny, nx = h.shape
    n = ny * nx
    rec = np.zeros(n, np.int64)
    dist = np.ones(n)
    for _ in range(pasos):
        # a dónde baja el agua de cada celda; el frente (fila 0) y el fondo son la salida
        for y in range(ny):
            for x in range(nx):
                i = y * nx + x
                rec[i] = i
                if y == 0 or y == ny - 1:
                    continue
                mejor = 0.0
                for dy in (-1, 0, 1):
                    for dx in (-1, 0, 1):
                        if dx == 0 and dy == 0:
                            continue
                        X, Y = (x + dx) % nx, y + dy
                        d = 1.41421356 if dx and dy else 1.0
                        s = (h[y, x] - h[Y, X]) / d
                        if s > mejor:
                            mejor, rec[i], dist[i] = s, Y * nx + X, d
        orden = np.argsort(h.ravel())
        area = np.ones(n)
        for j in range(n - 1, -1, -1):
            i = orden[j]
            if rec[i] != i:
                area[rec[i]] += area[i]
        hf = h.ravel()
        for j in range(n):
            i = orden[j]
            y = i // nx
            if y == 0 or y == ny - 1:
                continue
            hf[i] += u[y, i % nx] * dt
            if rec[i] != i:
                f = k * dt * area[i] ** m / dist[i]
                hf[i] = (hf[i] + f * hf[rec[i]]) / (1 + f)
        h = hf.reshape(ny, nx).copy()
        g = h.copy()
        for y in range(1, ny - 1):
            for x in range(nx):
                h[y, x] += dif * (g[y - 1, x] + g[y + 1, x] + g[y, (x - 1) % nx] + g[y, (x + 1) % nx] - 4 * g[y, x])
    return h, area.reshape(ny, nx)


@njit(cache=True)
def mira(h, alto, sube, sub):
    """De frente: por cada columna, de adelante hacia atrás, qué celda del terreno se ve en cada fila de la pantalla."""
    ny, nx = h.shape
    H = alto * sub
    ve = -np.ones((H, nx), np.int64)
    for x in range(nx):
        tope = H
        for y in range(ny):
            s = int(H - (h[y, x] + y * sube) * sub)
            if s < 0:
                s = 0
            for q in range(s, tope):
                ve[q, x] = y
            if s < tope:
                tope = s
    return ve


def sierra(nombre, w, alto, prof, semilla, perfil, alza, k, dif, cota, tonos, roca, luz, bruma, pasos=260, inclina=.35, grano=8):
    """perfil: dónde y cuánto se levanta (0 a 1 de fondo); cota: altura (0 a 1) desde la que hay nieve."""
    S = 2
    G = grano  # el agua corre en una grilla más gruesa que el dibujo: así las quebradas tienen el tamaño de las de verdad
    nx, ny = w * S // G, prof * S // G
    y = np.linspace(0, 1, ny)[:, None]
    u = np.interp(y, [p[0] for p in perfil], [p[1] for p in perfil]) * np.ones((1, nx))
    cres = ruido(1, nx, 420 / G, semilla, 4)[0]
    u *= (1 + .3 * cres[None, :]) * (1 + .75 * ruido(ny, nx, 150 / G, semilla + 1, 3))
    h = ruido(ny, nx, 60 / G + 4, semilla + 2, 4) * .6 + .6 + y * 2
    h, area = erosiona(h, np.clip(u, 0, None) * alza, pasos, 1.0, k, .45, dif)
    h = zoom(h, (G, G), order=3)
    ny, nx = h.shape
    assert nx == w * S
    h += ruido(ny, nx, 14, semilla + 9, 3) * h.max() * .012
    h -= h.min()
    sube = inclina * alto / ny  # se mira un poco desde arriba: así se ven los filos de adelante cruzando a los de atrás
    h *= alto * (.97 - inclina * .8) / h.max()
    tope = (h + np.arange(ny)[:, None] * sube).max()
    h, sube = h * alto * .97 / tope, sube * alto * .97 / tope
    hs = gaussian_filter(h, 1.2)
    gy, gx = np.gradient(hs)
    e = 1.25 * S
    n = np.stack([-gx * e, -gy * e * .55, np.ones_like(gx)], -1)  # x, hacia el fondo, arriba
    n /= np.linalg.norm(n, axis=-1, keepdims=True)
    l = np.array(luz, float)
    l /= np.linalg.norm(l)
    sol = np.clip((n * l).sum(-1), 0, 1)
    hueco = np.clip((gaussian_filter(hs, 9) - hs) / (alto * .05), -1, 1)  # las quebradas, más oscuras; los filos, más claros
    val = sol * 1.02 - hueco * .2 + .08
    hh = h / h.max()
    pend = np.hypot(gx, gy) * S
    nieve = hh + ruido(ny, nx, 30, semilla + 5, 4) * .13 - np.clip(pend - .9, 0, 2) * .07 - hueco * .1 - cota
    ve = mira(h, alto, sube, S)
    H = alto * S
    xs = np.broadcast_to(np.arange(nx), (H, nx))
    m = ve >= 0
    v = np.where(m, val[ve, xs], 0)
    nv = np.where(m, nieve[ve, xs], 0)
    red = lambda a: a.reshape(alto, S, w, S).mean((1, 3))
    A, V, N = red(m.astype(float)), red(v), red(nv)
    A2 = np.maximum(A, 1e-6)
    V, N = V / A2, N / A2
    img = np.zeros((alto, w, 4), np.uint8)
    T, R = np.array(tonos, float), np.array(roca, float)
    q = np.clip((V * .93 * len(T)).astype(int), 0, len(T) - 1)
    c = np.where((N > 0)[..., None], T[q], R[np.clip((V * 1.05 * len(R)).astype(int), 0, len(R) - 1)])
    med = (N > -.05) & (N <= 0) & (V > .5)
    c[med] = (c[med] + T[q][med]) / 2  # donde empieza la nieve, manchones
    yy = np.arange(alto)[:, None] / alto
    f = np.clip((yy - bruma[0]) / (1 - bruma[0]), 0, 1) ** 1.3 * bruma[1]
    f = np.round(f * 9) / 9
    c = c * (1 - f[..., None]) + np.array(bruma[2], float) * f[..., None]
    img[..., :3] = np.clip(c, 0, 255)
    img[..., 3] = (A > .5) * 255
    Image.fromarray(img).save(os.path.join(SALIDA, nombre + '.png'))
    return img


if __name__ == '__main__':
    BR = (44, 56, 92)
    sierra('sierra-lejos', 1100, 104, 300, 11, [(0, .1), (.3, .35), (.6, .9), (.85, 1), (1, .3)], .5, .05, .02, .56,
           [(38, 48, 88), (54, 68, 114), (78, 96, 146), (112, 132, 182), (156, 174, 214), (200, 214, 240)],
           [(24, 30, 58), (32, 40, 72), (42, 52, 88), (54, 66, 104), (68, 82, 122)], (.8, -.45, .5), (.5, .75, BR), inclina=.25)
    sierra('sierra-cerca', 1100, 46, 200, 23, [(0, .05), (.5, .6), (.8, 1), (1, .3)], .5, .05, .03, 1.1,
           [(60, 74, 112), (90, 106, 150), (120, 138, 180)],
           [(20, 26, 46), (28, 35, 60), (37, 46, 74), (47, 58, 88), (60, 72, 104)], (.8, -.45, .5), (.55, .55, (44, 54, 82)), inclina=.3)
