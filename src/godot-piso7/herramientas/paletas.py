#!/usr/bin/env python3
"""Las paletas de cada escena: de los colores de datos/paletas.json a los cubos arte/paleta-NOMBRE.png que usa shaders/paleta.gdshader.

  python3 herramientas/paletas.py                          arma los cubos
  python3 herramientas/paletas.py proponer N foto.png ...  dice N colores que resumen esas fotos (sacadas con `-- pixel sinpaleta`)

Lo que propone es un punto de partida: los colores se eligen a mano en paletas.json.
"""
import json, os, sys
import numpy as np
from PIL import Image

AQUI = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
CROMA = 1.35  # cuánto pesa el color frente a la claridad al buscar el más parecido: así lo cálido no se vuelve gris


def oklab(c):
    c = np.asarray(c, np.float32)
    l = np.where(c <= .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4)
    m = np.cbrt(l @ np.array([[.4122215, .2119035, .0883025], [.5363325, .6806995, .2817188], [.0514460, .1073970, .6299787]], np.float32))
    return m @ np.array([[.2104543, 1.9779985, .0259040], [.7936178, -2.4285922, .7827718], [-.0040720, .4505937, -.8086758]], np.float32)


def espacio(c):
    return oklab(c) * np.array([1, CROMA, CROMA], np.float32)


def cerca(p, pal):
    return np.argmin(((p[:, None] - pal[None]) ** 2).sum(-1), 1)


def armar():
    for nombre, grupos in json.load(open(f'{AQUI}/datos/paletas.json')).items():
        hexa = [h for g in grupos.values() for h in g.split()]
        pal = np.array([[int(h[i:i + 2], 16) for i in (0, 2, 4)] for h in hexa], np.uint8)
        g, b, r = np.meshgrid(np.arange(32), np.arange(32), np.arange(32), indexing='ij')  # x = r + b * 32, y = g
        cubo = np.stack([r, g, b], -1).reshape(-1, 3) / 31
        Image.fromarray(pal[cerca(espacio(cubo), espacio(pal / 255))].reshape(32, 1024, 3)).save(f'{AQUI}/arte/paleta-{nombre}.png')
        print(nombre, len(pal), 'colores')


def proponer(n, fotos):
    todo = []
    for f in fotos:
        i = Image.open(f).convert('RGB')
        k = i.height // 216
        a = np.asarray(i)[k // 2::k, k // 2::k]
        todo.append(np.concatenate([a[30:180].reshape(-1, 3), a[180:, :-130].reshape(-1, 3)]))  # sin lo que está escrito encima
    c, cuantos = np.unique(np.concatenate(todo) // 6 * 6 + 3, axis=0, return_counts=True)
    p, w = espacio(c / 255), cuantos ** .45  # lo que ocupa poco también cuenta: un farol, una boina
    pal = p[[int(np.argmax(w))]]
    for _ in range(n - 1):
        pal = np.vstack([pal, p[np.argmax(((p[:, None] - pal[None]) ** 2).sum(-1).min(1) * w)]])
    for _ in range(30):
        q = cerca(p, pal)
        pal = np.array([np.average(p[q == i], axis=0, weights=w[q == i]) if (q == i).any() else pal[i] for i in range(n)])
    q = cerca(p, pal)
    col = [np.average(c[q == i], axis=0, weights=w[q == i]) for i in range(n) if (q == i).any()]
    col.sort(key=lambda x: float(oklab(x / 255)[0]))
    print(' '.join('%02x%02x%02x' % tuple(int(round(v)) for v in x) for x in col))


if __name__ == '__main__':
    proponer(int(sys.argv[2]), sys.argv[3:]) if sys.argv[1:2] == ['proponer'] else armar()
