"""Lo suelto del Cap. 8: el gato, la linterna de Espe, el saco doblado, y la mesa de Hernán con el mapa y el dibujo del sol verde al lado.    python herramientas/cosas.py      deja modelos/cosas8.glb"""
import os, sys
YO = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(YO, '..', '..', 'iso_cap5', 'herramientas'))
import piezas as Z
from piezas import *
Z.RAIZ = os.path.join(YO, '..'); bpy.ops.wm.read_factory_settings(use_empty=True)
en('gato'); bola((0, .16, 0), (.2, .12, .11), 'negro', 5, 8); bola((.22, .27, 0), (.09, .085, .085), 'negro', 5, 8); [caja(.22, .33, s * .05, .03, .06, .03, 'negro') for s in (-1, 1)]; [caja(.3, .28, s * .035, .02, .025, .025, 'luzv') for s in (-1, 1)]; [tubo((x, 0, z), (x, .12, z), .025, .025, 'negro', 5) for x in (-.12, .14) for z in (-.05, .05)]; tubo((-.18, .18, 0), (-.34, .42, .04), .025, .015, 'negro', 5)
en('linterna'); tubo((0, 0, 0), (.2, 0, 0), .03, .03, 'rojo', 8); tubo((.2, 0, 0), (.27, 0, 0), .03, .05, 'negro', 8, 'luzc')
en('saco'); caja(0, 0, 0, .42, .07, .34, 'noche'); caja(.05, .07, .02, .3, .03, .3, 'negro'); caja(.05, .1, .1, .05, .01, .16, 'blanco')
en('seco'); caja(0, 0, 0, 4.3, .004, 1.9, 'cementoo', lados='t') # lo que queda en la calle mojada cuando se va un auto
en('mapa'); caja(0, .74, 0, 2.4, .07, 1.2, 'madera', tapa='mesa'); [caja(a * 1.05, 0, b * .45, .08, .74, .08, 'madera') for a in (-1, 1) for b in (-1, 1)]; caja(-.1, .81, 0, 1.6, .01, .95, 'crema'); [caja(-.7 + i * .16, .82, -.3 + abs(i - 4) * .09, .2, .006, .05, ('marron', 'cementoo')[i % 2], giro=(38 if i < 4 else -38)) for i in range(9)]; caja(.1, .82, .1, .1, .01, .1, 'rojo'); caja(.9, .81, .2, .24, .16, .18, 'verdebot'); tubo((.9, .97, .2), (.9, 1.3, .2), .01, .01, 'negro', 4); tubo((-1., .81, .3), (-1., .92, .3), .05, .05, 'blanco', 8)
[caja(a * 1.1, 0, -1.3, .07, 2.05, .07, 'madera') for a in (-1, 1)]; caja(0, .95, -1.28, 2.3, 1.1, .05, 'telao'); caja(-.42, 1.05, -1.24, 1.2, .9, .02, 'crema'); [caja(-.95 + i * .13, 1.2 + (i * 7 % 5) * .07, -1.225, .16, .05, .01, 'marron', lados='f') for i in range(9)]; caja(-.3, 1.42, -1.22, .08, .08, .01, 'rojo', lados='f')
def sol(d, im):
    d.rectangle((0, 0, 15, 19), fill=hx('ece4d0')); d.ellipse((4, 3, 11, 10), fill=hx('3c9a50')); [d.line((7.5, 6.5, 7.5 + a * 7, 6.5 + b * 6), fill=hx('5cb46a')) for a, b in ((1, 0), (-1, 0), (0, -1), (.7, -.7), (-.7, -.7), (.7, .7), (-.7, .7))]; d.ellipse((4, 3, 11, 10), fill=hx('3c9a50')); d.line((0, 15, 15, 15), fill=hx('6a4a34')); d.rectangle((3, 12, 7, 15), fill=hx('a05a3c')); d.line((9, 15, 9, 13), fill=hx('30303a')); d.line((12, 15, 12, 14), fill=hx('b04a5a'))
en('dibujo'); uv = dibujo(16, 20, sol); cara([(.42, 1.2, -1.23), (.86, 1.2, -1.23), (.86, 1.75, -1.23), (.42, 1.75, -1.23)], 'carteles', uv)
exporta('cosas8', [objeto(n, l) for n, l in Z.PIEZAS.items()]); Z.CART.save(f'{Z.RAIZ}/arte/carteles-cosas8.png', optimize=True)
