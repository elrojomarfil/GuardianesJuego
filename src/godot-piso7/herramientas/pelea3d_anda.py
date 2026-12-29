"""Cómo se mueven los cuerpos de la pelea contra varios (pelea3d.py) y los dibujos que salen de ahí: arte/pelea3d.png, su -n.png, y datos/pelea3d.json. Los .blend quedan en /tmp/pelea3d.
    python herramientas/pelea3d_anda.py [quién ...]      después: python3 herramientas/aligera.py y godot --headless --path . --import
    python herramientas/pelea3d_anda.py tira /tmp/tira.png quién anim ...      para mirar una animación sin tocar nada
Cada animación es una lista de momentos: (segundo, lo que cambia). Lo que no se nombra sigue de largo entre los momentos que sí lo nombran. Los nombres están en NEUTRA y huesos()."""
import json, os, subprocess, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import pelea3d as P
from PIL import Image, ImageDraw
D = P.D
ZOMBIES, TOMEROS = ('poseido', 'mujer', 'gordo', 'viejita', 'esposa', 'marido', 'encargado'), ('tomero', 'tomerocuero')

# ---------- el Tomero ----------
GUARDIA = {**P.NEUTRA, 'z': -1.3, 'inc': 5, 'lomo': 8, 'giro': 22, 'tor': 8, 'cab': -4, 'cabg': -22, 'pcx': -6.5, 'pca': 14, 'pcz': .7, 'plx': 4.5, 'mcx': 5.5, 'mcz': -1.2, 'mcy': 0, 'mlx': 7.6, 'mlz': -2.4, 'mly': -.6, 'cc': 12, 'cl': 5}
CON_BARRETA = {**GUARDIA, 'mcx': 3.6, 'mcz': -5.4, 'mcy': 1., 'mlx': 6., 'mlz': -4.6, 'b': 68, 'bl': 12, 'cc': 20}
G = lambda t, *n: (t, {k: GUARDIA[k] for k in n} if n else GUARDIA); GB = lambda t: (t, CON_BARRETA)
T = {
    'pguardia': (10, 1., [G(0), (.5, {'z': -1.9, 'lomo': 10, 'mcz': -1.7, 'mlz': -3., 'mlx': 7.2, 'cab': -6}), G(1.)]),
    # el directo: baja, gira la cadera y estira el brazo de adelante con el hombro
    'pjab': (30, .42, [G(0), (.09, {'x': -1.6, 'z': -2.2, 'inc': 2, 'tor': -14, 'mlx': 3.4, 'mlz': -3., 'mcx': 5., 'plx': 4.5, 'cab': -2}), (.17, {'x': 2.8, 'z': -2.8, 'inc': 13, 'tor': 40, 'mlx': 14.8, 'mlz': 1.6, 'mly': -1.2, 'mcx': 4., 'plx': 7.5, 'cab': -10, 'cabg': -40, 'pca': 34, 'pcz': 1.8}),
        (.235, {'x': 3., 'mlx': 14.4, 'tor': 38, 'inc': 13}), (.42, GUARDIA)]),
    # el cruzado: lo arma bien atrás, y pasa de largo hasta quedar cruzado
    'pgancho': (30, .5, [G(0), (.13, {'x': -2.2, 'z': -2., 'inc': -3, 'giro': 34, 'tor': 34, 'mcx': -4.2, 'mcz': .8, 'mcy': 3.2, 'cc': 62, 'mlx': 7.5, 'mlz': -1., 'cab': 0, 'cabg': -58, 'plx': 4.5}), (.215, {'x': 3.6, 'z': -3.6, 'inc': 16, 'giro': -6, 'tor': -30, 'mcx': 14.6, 'mcz': 2.4, 'mcy': -1.6, 'cc': 40, 'mlx': 2., 'mlz': -4., 'plx': 8., 'pca': 48, 'pcz': 3.2, 'pcx': -5.5, 'cab': -8, 'cabg': 24}),
        (.3, {'x': 4.4, 'z': -4.4, 'inc': 22, 'tor': -46, 'mcx': 8.5, 'mcz': -6., 'mcy': -5., 'mlx': 0, 'cab': -12, 'cabg': 34}), (.38, {'x': 3., 'z': -3.2, 'inc': 14, 'tor': -20, 'mcx': 6., 'mcz': -5}), G(.5)]),
    # la patada de frente: junta la rodilla, empuja con la planta, y cae adelante
    'ppatada': (30, .58, [G(0), (.13, {'x': 1.2, 'z': -.6, 'inc': -8, 'lomo': 14, 'giro': 4, 'pcx': 5., 'pcz': 11.5, 'pca': 8, 'plx': 1.5, 'mcx': 5., 'mlx': 6., 'cab': 2, 'cabg': -6}), (.215, {'x': 3.4, 'z': -.2, 'inc': -24, 'lomo': 12, 'giro': -14, 'pcx': 18.5, 'pcz': 17., 'pca': -72, 'plx': 1.5, 'plz': .6, 'pla': 16, 'mcx': -1., 'mcz': -6, 'mcy': 3, 'mlx': 5., 'mlz': -4., 'cab': 14}),
        (.29, {'x': 3.8, 'inc': -22, 'pcx': 18., 'pcz': 16.}), (.39, {'x': 3., 'z': -1., 'inc': 0, 'pcx': 8., 'pcz': 7., 'pca': -10, 'mcx': 3.}), (.47, {'x': 1.5, 'z': -2.4, 'inc': 10, 'pcx': 0, 'pcz': 2.5, 'plx': 3.}), G(.58)]),
    # el empujón: se agazapa, y mete las dos manos con todo el cuerpo atrás
    'pempuja': (30, .54, [G(0), (.1, {'x': -2.2, 'z': -3.4, 'inc': 8, 'lomo': 14, 'giro': 8, 'tor': 0, 'mcx': 2.6, 'mcz': -3.4, 'mcy': 1.4, 'mlx': 2.8, 'mlz': -3.4, 'mly': 1.2, 'cc': 35, 'cl': 35, 'cab': -10, 'cabg': -6}), (.19, {'x': 5., 'z': -4., 'inc': 26, 'lomo': 10, 'mcx': 12.4, 'mcz': 4.4, 'mlx': 12.6, 'mlz': 4.2, 'plx': 11., 'plz': 0, 'pcx': -7., 'pca': 46, 'pcz': 3., 'cab': -26}),
        (.3, {'x': 6., 'z': -4.4, 'inc': 28, 'mcx': 12.4, 'mlx': 12.6, 'plx': 11.}), (.42, {'x': 2.5, 'z': -2.6, 'inc': 12, 'mcx': 7., 'mlx': 8.}), G(.54)]),
    # le pegan de frente: la cabeza va primero, los brazos quedan atrás, y se agarra las costillas al volver
    'pgolpeado': (24, .46, [G(0), (.05, {'x': -2., 'inc': -10, 'lomo': -8, 'cab': -30, 'cabg': 10, 'cabl': 12, 'mcx': 8., 'mcz': 1., 'mlx': 9.5, 'mlz': 1.5}), (.14, {'x': -4.2, 'z': -2.6, 'inc': -16, 'lomo': -6, 'tor': -20, 'cab': -22, 'pcx': -10.5, 'pcz': 1., 'mcx': 2., 'mcz': -5, 'mlx': 8., 'mlz': -2., 'plx': 4.}),
        (.28, {'x': -4., 'z': -4.4, 'inc': 14, 'lomo': 26, 'tor': 10, 'cab': 12, 'mcx': 5., 'mcz': -9., 'mcy': -1, 'mlx': 4.5, 'mlz': -8.}), (.46, GUARDIA)]),
    # de atrás: lo empuja para adelante y casi se va de boca
    'pgolpeado_a': (24, .46, [G(0), (.05, {'x': 2., 'inc': 4, 'lomo': -22, 'cab': -34, 'mcx': -1., 'mcz': -3, 'mcy': 3, 'mlx': 1., 'mlz': -3, 'mly': 3}), (.15, {'x': 5., 'z': -3.8, 'inc': 32, 'lomo': 12, 'cab': -12, 'pcx': -6., 'pca': 50, 'pcz': 3., 'plx': 10., 'mcx': 8., 'mcz': -6, 'mlx': 9., 'mlz': -4.}), (.3, {'x': 3.6, 'z': -3.6, 'inc': 22, 'lomo': 18, 'mcx': 6., 'plx': 8., 'cab': -14}), (.46, GUARDIA)]),
    'atras': (26, .46, [G(0), (.08, {'z': -3.6, 'inc': 10, 'x': 1.}), (.18, {'z': -.4, 'x': -2., 'inc': -8, 'pcx': -9., 'pcz': 3., 'plx': 3., 'plz': 2.6, 'mcx': 7., 'mlx': 9.}), (.3, {'z': -4., 'x': -1.5, 'inc': 12, 'pcx': -8., 'pcz': .4, 'plx': 4.5, 'plz': 0}), G(.46)]),
    # el pisotón: sube la rodilla, y baja con todo el peso
    'pisa': (24, .99, [G(0), (.16, {'x': 0, 'z': -2.6, 'inc': 14, 'lomo': 16, 'cab': 18}), (.36, {'x': 1.5, 'z': .2, 'inc': -4, 'lomo': 14, 'giro': 6, 'pcx': 8., 'pcz': 14.5, 'pca': -6, 'plx': -.5, 'mcx': 1., 'mcz': -5, 'mcy': 5, 'mlx': 4., 'mlz': -4, 'mly': 4, 'cab': 24, 'cabg': -4}), (.44, {'pcz': 15.5, 'z': .4, 'inc': -7}),
        (.515, {'x': 6., 'z': -4.2, 'inc': 18, 'lomo': 22, 'pcx': 12., 'pcz': 1.4, 'pca': 4, 'mcx': 0, 'mcz': -8, 'mlx': 2, 'mlz': -7}), (.6, {'x': 6.4, 'z': -5., 'pcz': 1.2, 'inc': 22}), (.76, {'x': 5., 'z': -3., 'inc': 16, 'pcx': 11., 'pcz': 1.6, 'mcx': 3., 'mcz': -5}), (.87, {'x': 1.5, 'pcx': 1., 'pcz': 4., 'inc': 10}), G(.99)])}
B = {
    'bar_pguardia': (10, 1., [GB(0), (.5, {'z': -1.9, 'lomo': 10, 'mcz': -6., 'b': 63, 'cab': -6}), GB(1.)]),
    # de costado: la lleva atrás de la espalda y barre a la altura de las costillas
    'bar_pjab': (30, .66, [GB(0), (.12, {'x': -1.6, 'z': -2.4, 'inc': 0, 'giro': 34, 'tor': 26, 'mcx': -3., 'mcz': -1., 'mcy': 2.5, 'cc': 50, 'b': 118, 'bl': 28, 'dos': 0, 'mlx': 5., 'cabg': -52}), (.2, {'x': -2.4, 'z': -2.8, 'inc': -2, 'tor': 40, 'mcx': -4.6, 'mcz': -1.4, 'b': 150, 'bl': 30, 'cabg': -62, 'plx': 4.5}),
        (.29, {'x': 3., 'z': -3.6, 'inc': 12, 'giro': 4, 'tor': -14, 'mcx': 9.6, 'mcz': -4., 'mcy': 0, 'cc': 25, 'b': 8, 'bl': 24, 'plx': 8., 'pca': 44, 'pcz': 2.6, 'cab': -8, 'cabg': 6, 'mlx': 2., 'mlz': -6}), (.36, {'x': 3.8, 'z': -4.2, 'inc': 16, 'giro': -10, 'tor': -38, 'mcx': 9., 'mcz': -6., 'mcy': -4., 'b': -14, 'bl': -38, 'cabg': 30}),
        (.45, {'x': 3.4, 'z': -3.8, 'inc': 14, 'mcx': 6.5, 'mcz': -7, 'b': -8, 'bl': -44, 'tor': -34}), (.55, {'x': 1.4, 'inc': 8, 'mcx': 4.5, 'b': 40, 'bl': -14, 'tor': -8}), GB(.66)]),
    # de arriba, con las dos manos
    'bar_pgancho': (30, .78, [GB(0), (.14, {'x': -1.2, 'z': -1.6, 'inc': -4, 'lomo': 0, 'giro': 16, 'tor': 10, 'mcx': 2.6, 'mcz': 4., 'mcy': -1.4, 'cc': 40, 'cl': 40, 'b': 100, 'bl': 4, 'dos': 1, 'cab': -4}), (.27, {'x': -2.6, 'z': -.4, 'inc': -12, 'lomo': -14, 'mcx': -.6, 'mcz': 8.6, 'b': 158, 'cab': 6, 'plx': 4.5}), (.31, {'mcz': 8.8, 'b': 164}),
        (.39, {'x': 3.4, 'z': -3.8, 'inc': 18, 'lomo': 16, 'giro': 4, 'tor': -4, 'mcx': 10., 'mcz': -.4, 'b': 24, 'plx': 8.5, 'pca': 44, 'pcz': 2.6, 'cab': -14}), (.45, {'x': 4.6, 'z': -5., 'inc': 28, 'lomo': 24, 'mcx': 8.6, 'mcz': -7.6, 'b': -34, 'cab': -20}), (.56, {'x': 4.4, 'z': -5., 'inc': 27, 'b': -30, 'mcx': 8.4, 'dos': 1}), (.67, {'x': 1.8, 'z': -2.8, 'inc': 14, 'lomo': 12, 'mcx': 5.5, 'mcz': -5.6, 'b': 30, 'dos': .3}), GB(.78)])}
con = lambda a: (a[0], a[1], [(t, {**p, **({'b': 74, 'bl': 14} if i in (0, len(a[2]) - 1) else {'b': 96 if i == 1 else 58})} | ({'mcx': 3.6, 'mcz': -5.4, 'mcy': 1.} if i in (0, len(a[2]) - 1) else {})) for i, (t, p) in enumerate(a[2])])
B |= {'bar_' + a: con(T[a]) for a in ('ppatada', 'pempuja', 'pgolpeado', 'pgolpeado_a', 'atras', 'pisa')}
SACUDE = {'bar_pjab': (.2, .4), 'bar_pgancho': (.31, .47)} # entre qué segundos deja estela

# ---------- los poseídos ----------
PARADO = {**P.NEUTRA, 'z': -1.4, 'inc': 7, 'lomo': 24, 'giro': 8, 'cab': -20, 'cabl': 8, 'pcx': 2.6, 'plx': -3.6, 'pla': 6, 'plz': .3, 'mcx': 4.4, 'mcz': -10.6, 'mlx': 6.4, 'mlz': -9.6, 'cc': 8, 'cl': 8}
ENCIMA = {**PARADO, 'inc': 12, 'lomo': 16, 'mcx': 11., 'mcz': -.6, 'mlx': 11.6, 'mlz': .8}
ESPALDA = {'x': -9, 'z': -16.5, 'inc': -88, 'lomo': 4, 'giro': 6, 'tor': 0, 'cab': 8, 'pcx': 7., 'pcz': 0, 'pca': -60, 'plx': 4.5, 'plz': 0, 'pla': -50, 'mcx': 1, 'mcz': 3., 'mcy': 6, 'mlx': 2, 'mlz': -4., 'mly': 7, 'cc': 70, 'cl': 60, 'lad': 0, 'cabl': 14, 'cabg': 20}
BOCA = {'x': 7, 'z': -16.5, 'inc': 86, 'lomo': 4, 'giro': 4, 'tor': 0, 'cab': -12, 'pcx': -9.5, 'pcz': 0, 'pca': 80, 'plx': -8., 'plz': 0, 'pla': 84, 'mcx': 3, 'mcz': 6., 'mcy': 4, 'mlx': 2., 'mlz': 3, 'mly': 6, 'cc': 60, 'cl': 60, 'lad': 0, 'cabl': 10, 'cabg': 30}
COSTADO = {'x': -7, 'z': -16., 'inc': -87, 'rueda': 72, 'lomo': 30, 'giro': 0, 'tor': 6, 'cab': 14, 'pcx': 5., 'pcz': 0, 'pca': -20, 'pcy': 3., 'plx': 1.5, 'plz': 1., 'pla': -20, 'ply': -3., 'mcx': .6, 'mcz': -3., 'mcy': 6, 'mlx': 1.6, 'mlz': 5., 'mly': -8, 'cc': 0, 'cl': 0, 'lad': 0, 'cabl': 6, 'cabg': 0}
ABIERTO = {**ESPALDA, 'pcx': 3.6, 'pca': 0, 'mcx': -1., 'mcz': 10., 'mcy': 3, 'mlx': 0, 'mlz': 1., 'cc': 20, 'cabg': -10} # de espaldas, con una rodilla levantada y un brazo por arriba de la cabeza
RENDIDO = {**ESPALDA, 'plx': 1.5, 'pla': 0, 'mcx': 3.4, 'mcz': -7., 'mcy': 0, 'cabg': 40, 'cabl': 4} # con una mano en la panza
VUELTA = {**BOCA, 'x': -7, 'giro': 180, 'pcx': 9.5, 'plx': 8., 'pcy': -4.4, 'ply': -4.4} # boca abajo, pero con la cabeza para el otro lado
DOBLADO = {'x': 1., 'z': -12., 'inc': 62, 'lomo': 66, 'giro': 6, 'tor': 0, 'cab': 26, 'pcx': -7.5, 'pcz': 0, 'pca': 80, 'plx': -9., 'plz': 0, 'pla': 84, 'mcx': -1., 'mcz': -6., 'mcy': 3, 'mlx': 0, 'mlz': -6., 'mly': 3, 'cc': 20, 'cl': 20, 'lad': 0, 'cabl': 10, 'cabg': 16}
Q = lambda t: (t, PARADO)
Z = {
    'quieto': (6, 2., [Q(0), (.7, {'x': .8, 'inc': 9, 'lomo': 27, 'cabl': -4, 'mcx': 5.4, 'mlx': 5.6, 'z': -1.8}), (1.4, {'x': -.5, 'inc': 6, 'lomo': 23, 'cabl': 12, 'mcx': 3.8, 'mlx': 6.8}), Q(2.)]),
    # la pierna de cerca pisa; la otra la arrastra
    'camina': (12, 1., [(0, {**ENCIMA, 'pcx': 6., 'plx': -7., 'pla': 26, 'plz': .8, 'x': 0}), (.2, {'pcx': 3., 'plx': -7.5, 'pla': 40, 'plz': 1.6, 'z': -.9, 'lad': -4, 'inc': 9, 'mcz': -2., 'cabl': 14}), (.42, {'pcx': -1., 'plx': -1., 'pla': 20, 'plz': .9, 'z': -1.2, 'lad': -5, 'inc': 13, 'mlz': -1., 'mlx': 10.4}), (.6, {'pcx': -4.5, 'pca': 16, 'pcz': .6, 'plx': 3.4, 'pla': 0, 'plz': .2, 'z': -2.4, 'inc': 17, 'lomo': 19, 'cabl': 2, 'mcx': 10.4}),
        (.8, {'pcx': .5, 'pca': 6, 'pcz': 3.2, 'plx': -2., 'pla': 6, 'z': -1.4, 'lad': 5, 'cabl': -6}), (1., {**ENCIMA, 'pcx': 6., 'plx': -7., 'pla': 26, 'plz': .8, 'x': 0})]),
    # se le tira encima: echa el cuerpo atrás, levanta los brazos, tiembla un momento y cae con todo el peso
    'ataca': (20, 1., [(0, ENCIMA), (.24, {'x': -2., 'z': -.6, 'inc': -8, 'lomo': 2, 'cab': -18, 'mcx': 4., 'mcz': 8.6, 'mlx': 6.4, 'mlz': 7.4, 'cc': 40, 'cl': 40, 'pcx': 3, 'plx': -5}), (.36, {'x': -2.6, 'inc': -11, 'mcz': 9.4, 'cabl': -6}), (.48, {'x': -2.2, 'inc': -9, 'mcz': 8.8, 'cabl': 12}), (.62, {'x': -2.8, 'z': -1.4, 'inc': -12, 'mcx': 2.5, 'mcz': 9.4, 'mlx': 5., 'mlz': 8.4, 'cabl': 2}),
        (.74, {'x': 5.5, 'z': -3.6, 'inc': 26, 'lomo': 18, 'cab': -34, 'mcx': 12., 'mcz': -1., 'mlx': 12., 'mlz': .2, 'cc': 15, 'cl': 15, 'pcx': 9., 'plx': -6., 'pla': 44, 'plz': 2.6}), (.84, {'x': 6.4, 'z': -4.6, 'inc': 32, 'mcx': 10., 'mcz': -6., 'mlx': 11., 'mlz': -5.}), (1., {**ENCIMA, 'x': 2., 'pcx': 4.6})]),
    # la piña en la cara: la cabeza se va para atrás y el cuerpo la sigue
    'cara': (24, .46, [(0, {**PARADO, 'inc': 0, 'lomo': 6, 'cab': -46, 'cabg': -30, 'x': -1.5}), (.06, {'inc': -10, 'lomo': -10, 'cab': -56, 'cabg': -46, 'cabl': 20, 'x': -3., 'mcx': 8, 'mcz': -8, 'mlx': 9., 'mlz': -7}), (.17, {'inc': -14, 'lomo': -8, 'cab': -34, 'x': -4.4, 'z': -2.4, 'plx': -9., 'plz': 0, 'mcx': 3., 'mcz': -9, 'mlx': 3, 'mlz': -10}), (.31, {'inc': 8, 'lomo': 24, 'cab': 8, 'cabg': 0, 'x': -3.4, 'z': -2.4, 'cabl': -10, 'mcx': 6.}), (.46, {**PARADO, 'x': -1.})]),
    # el cruzado: lo da vuelta de costado
    'cruza': (24, .46, [(0, {**PARADO, 'giro': -14, 'cabg': -50, 'cab': -20, 'inc': 4, 'lomo': 14}), (.07, {'giro': -34, 'tor': -34, 'cabg': -70, 'cabl': -24, 'x': -2., 'inc': 2, 'mcx': 10., 'mcz': -6., 'mlx': -1, 'mlz': -8, 'mly': 5}), (.18, {'giro': -40, 'tor': -36, 'x': -4., 'z': -3.2, 'inc': 10, 'lomo': 26, 'cabg': -40, 'plx': -8., 'pcx': 0, 'mcx': 9., 'mcz': -8}), (.32, {'giro': -14, 'tor': -10, 'inc': 12, 'lomo': 30, 'cabg': -10, 'cab': 4, 'z': -2.8}), (.46, {**PARADO, 'x': -1.})]),
    # al cuerpo: se dobla en dos
    'panza': (24, .5, [(0, {**PARADO, 'lomo': 34, 'x': -2., 'inc': 10, 'cab': 0}), (.07, {'x': -5., 'z': -3., 'inc': 22, 'lomo': 58, 'cab': 16, 'mcx': 9., 'mcz': -7, 'mlx': 10., 'mlz': -6.}), (.2, {'x': -5.4, 'z': -4.4, 'inc': 24, 'lomo': 62, 'cab': 24, 'pcx': 0, 'plx': -8., 'mcx': 5., 'mcz': -10., 'mcy': -1, 'mlx': 5., 'mlz': -10., 'mly': -1}), (.36, {'x': -3.4, 'z': -3., 'inc': 16, 'lomo': 42, 'cab': 4}), (.5, {**PARADO, 'x': -1.})]),
    # de atrás: el pecho se adelanta, y da un paso para no caerse
    'nuca': (24, .46, [(0, {**PARADO, 'inc': 4, 'lomo': -4, 'cab': -40, 'x': 1.5}), (.06, {'x': 3., 'inc': 8, 'lomo': -18, 'cab': -46, 'mcx': -1, 'mcz': -9, 'mcy': 3, 'mlx': 0, 'mlz': -9, 'mly': 3}), (.18, {'x': 4.6, 'z': -3.6, 'inc': 26, 'lomo': 26, 'cab': 6, 'pcx': 8., 'mcx': 7., 'mcz': -8., 'mlx': 8., 'mlz': -7.}), (.32, {'x': 3.4, 'z': -3., 'inc': 18, 'lomo': 32}), (.46, {**PARADO, 'x': 1.5, 'pcx': 5.})]),
    # el empujón: se va para atrás a los pasos cortos, manoteando el aire
    'empujado': (18, 1.12, [(0, {**PARADO, 'inc': -4, 'lomo': 20, 'cab': 10, 'mcx': 10, 'mcz': -3, 'mlx': 11, 'mlz': -2}), (.09, {'inc': -22, 'lomo': 6, 'cab': 14, 'x': -3., 'z': -1.6, 'mcx': 10.5, 'mcz': 1.5, 'mlx': 11., 'mlz': 3., 'pcx': 4., 'pcz': 1.4, 'pca': -22, 'plx': -8.}), (.22, {'inc': -24, 'x': -4.5, 'pcx': -11., 'pcz': 2.4, 'pca': 6, 'plx': -3., 'plz': 0, 'mcx': 3., 'mcz': 5., 'mcy': 5, 'mlx': 9.}), (.33, {'pcx': -9., 'pcz': 0, 'z': -3.}),
        (.45, {'inc': -14, 'x': -5., 'plx': -13., 'plz': 2., 'pcx': -5., 'mcx': 7., 'mcz': -2, 'mlx': 2., 'mlz': 3., 'mly': 5}), (.56, {'plx': -12., 'plz': 0, 'z': -4., 'pcx': -3.}), (.76, {'inc': 14, 'lomo': 34, 'x': -5., 'z': -4.2, 'cab': -4, 'mcx': 5., 'mcz': -10, 'mcy': 1, 'mlx': 5., 'mlz': -10, 'mly': 1}), (.95, {'inc': 10, 'lomo': 30, 'x': -3., 'z': -2.6, 'plx': -8., 'cab': -14}), (1.12, PARADO)]),
    # de espaldas: pierde los pies, cae sentado, la espalda y la nuca pegan después, y rebota apenas
    'cae': (20, 1.05, [(0, {**PARADO, 'inc': -8, 'lomo': 4, 'cab': -26}), (.12, {'x': -4., 'z': -1.4, 'inc': -30, 'lomo': 4, 'cab': 12, 'pcx': 4.6, 'pcz': 2., 'pca': -30, 'plx': -4, 'mcx': 9., 'mcz': 3., 'mlx': 8., 'mlz': 5.}), (.27, {'x': -7., 'z': -8.6, 'inc': -46, 'lomo': 12, 'cab': 24, 'pcx': 9., 'pcz': 5., 'pca': -44, 'plx': 1., 'plz': 1.5, 'pla': -30, 'mcx': 6., 'mcz': 6., 'mcy': 4, 'mlx': 3., 'mlz': 8., 'mly': 4}),
        (.37, {'x': -8.6, 'z': -16.2, 'inc': -58, 'lomo': 18, 'cab': 26, 'pcx': 9., 'pcz': 7.}), (.47, {**ESPALDA, 'cab': -4, 'pcx': 9., 'pcz': 8., 'plz': 4., 'plx': 6.5, 'mcz': 7.5, 'mcx': 5, 'mlx': 6}), (.56, {'z': -15.4, 'inc': -84, 'cab': 14, 'pcz': 4., 'plz': 1., 'mcx': 3.}), (.68, {**ESPALDA, 'pcz': 1.}), (.84, {'cabg': 26, 'mcx': 0}), (1.05, ESPALDA)]),
    # se le aflojan las rodillas y se va de boca
    'boca': (20, 1.1, [(0, {**PARADO, 'lomo': 30, 'cab': 6}), (.16, {'z': -5., 'x': .5, 'inc': 4, 'lomo': 22, 'cab': 20, 'pcx': 1, 'plx': -4.5, 'pla': 30, 'mcx': 2., 'mcz': -11.5, 'mlx': 3., 'mlz': -11.5}), (.32, {'z': -10.4, 'x': 0, 'inc': -4, 'lomo': 14, 'cab': 26, 'pcx': -8., 'pca': 76, 'plx': -9.5, 'pla': 80, 'plz': 0}), (.44, {'z': -10.8, 'x': .5, 'inc': 6, 'lomo': 26, 'cab': 30}),
        (.6, {'z': -12., 'x': 4., 'inc': 48, 'lomo': 22, 'cab': 10, 'mcx': 6., 'mcz': -6., 'mlx': 7, 'mlz': -4.}), (.7, {**BOCA, 'cab': 4, 'inc': 80, 'pcz': 3., 'plz': 2.}), (.78, {'z': -15.6, 'inc': 82, 'cab': -20, 'pcz': 5., 'plz': 2.4}), (.92, BOCA), (1.1, BOCA)]),
    # la patada o la barreta de lleno: los pies se despegan
    'vuela': (20, 1.05, [(0, {**PARADO, 'inc': 16, 'lomo': 44, 'cab': 12, 'x': -2}), (.08, {'x': -5., 'z': 1., 'inc': 4, 'lomo': 50, 'cab': 24, 'pcx': 6., 'pcz': 4., 'pca': -26, 'plx': 1., 'plz': 4., 'pla': -10, 'mcx': 11., 'mcz': -3., 'mlx': 11.5, 'mlz': -1.}), (.22, {'x': -11., 'z': -2., 'inc': -36, 'lomo': 30, 'cab': 14, 'pcx': 3., 'pcz': 10., 'pca': -50, 'plx': -.5, 'plz': 7.5, 'pla': -44, 'mcx': 11.4, 'mcz': 1.}),
        (.36, {'x': -17., 'z': -15.4, 'inc': -72, 'lomo': 14, 'cab': 24, 'pcx': -1., 'pcz': 13., 'plx': -3., 'plz': 9., 'mcx': 8., 'mcz': 6., 'mlx': 8., 'mlz': 5.}), (.45, {**ESPALDA, 'x': -20, 'inc': -96, 'cab': -8, 'pcx': -4., 'pcz': 12., 'plx': -6., 'plz': 7., 'mcx': 5., 'mcz': 8.}), (.56, {'x': -21.5, 'z': -14.8, 'inc': -86, 'pcx': -4., 'pcz': 5., 'plx': -7.5, 'plz': 2., 'cab': 10}), (.7, {**ESPALDA, 'x': -22.5, 'pcx': -6.5, 'plx': -9.}), (1.05, {**ESPALDA, 'x': -22.5, 'pcx': -6.5, 'plx': -9., 'cabg': 26})]),
    # le ceden las piernas: cae sentado, se queda un momento ahí con la cabeza colgando, y se va para atrás
    'sienta': (20, 1.5, [(0, {**PARADO, 'inc': -4, 'lomo': 12, 'cab': -16}), (.13, {'x': -3.6, 'z': -5., 'inc': -16, 'lomo': 26, 'cab': 6, 'pcx': 5., 'pcz': 1., 'pca': -16, 'plx': -1., 'mcx': 7., 'mcz': -3., 'mlx': 8., 'mlz': -2.}), (.3, {'x': -7., 'z': -16., 'inc': -14, 'lomo': 30, 'cab': 20, 'pcx': 9., 'pcz': 1.6, 'pca': -48, 'plx': 6., 'plz': 2.6, 'pla': -40, 'mcx': 3., 'mcz': -8., 'mcy': 3, 'mlx': 3., 'mlz': -8., 'mly': 3}),
        (.4, {'z': -15.4, 'inc': -8, 'lomo': 44, 'cab': 34, 'pcz': 0, 'plz': 0}), (.56, {'x': -7.6, 'z': -16.2, 'inc': -12, 'lomo': 40, 'cab': 30, 'cabl': 16}), (.82, {'x': -8., 'inc': -20, 'lomo': 34, 'cab': 24, 'cabl': -8, 'mcz': -9., 'mlz': -9.}), (1.04, {'x': -8.6, 'inc': -56, 'lomo': 20, 'cab': 24, 'mcx': 3., 'mcz': -2., 'mlx': 4.}), (1.16, {**ESPALDA, 'cab': -4, 'pcz': 2.4, 'plz': 1.}), (1.26, {'z': -15.8, 'inc': -85, 'cab': 14, 'pcz': 0}), (1.4, RENDIDO), (1.5, RENDIDO)]),
    # camina para atrás a los tropezones, manoteando, y se cae igual
    'tropieza': (20, 1.55, [(0, {**PARADO, 'inc': -6, 'lomo': 16, 'mcx': 10, 'mcz': -2, 'mlx': 11, 'mlz': -1}), (.14, {'x': -2., 'inc': -22, 'lomo': 6, 'cab': 12, 'pcx': -8., 'pcz': 3., 'plx': -2., 'plz': 0, 'mcx': 5., 'mcz': 6., 'mcy': 5, 'mlx': 10., 'mlz': 2.}), (.26, {'x': -3., 'z': -2.6, 'pcx': -10., 'pcz': 0, 'inc': -18}), (.4, {'x': -4., 'z': -1.8, 'inc': -24, 'plx': -12., 'plz': 3.4, 'pcx': -4., 'mcx': 9., 'mcz': 2., 'mlx': 4., 'mlz': 7., 'mly': 5}), (.52, {'plx': -13., 'plz': 0, 'pcx': -1., 'z': -3.6}),
        (.66, {'x': -5., 'z': -3., 'inc': -34, 'lomo': 8, 'cab': 18, 'pcx': 5., 'pcz': 6., 'pca': -34, 'plx': -5., 'mcx': 5., 'mcz': 8., 'mlx': 7., 'mlz': 6.}), (.8, {'x': -7.4, 'z': -11., 'inc': -54, 'lomo': 14, 'cab': 24, 'pcx': 8., 'pcz': 11., 'pca': -50, 'plx': 3., 'plz': 3., 'pla': -30}), (.91, {**ESPALDA, 'cab': -4, 'pcx': 7., 'pcz': 12., 'plx': 7., 'plz': 6., 'mcx': 3., 'mcz': 8., 'mlx': 4., 'mlz': 5.}), (1.02, {'z': -15.2, 'inc': -84, 'cab': 14, 'pcz': 5., 'plz': 1.}), (1.2, {**ABIERTO, 'pcz': 1.}), (1.32, ABIERTO), (1.55, ABIERTO)]),
    # cae sobre un hombro y queda de costado, encogido
    'costado': (20, 1.15, [(0, {**PARADO, 'giro': 14, 'lomo': 16, 'cab': -10, 'cabl': 22}), (.12, {'x': -3.4, 'z': -2., 'inc': -18, 'rueda': 20, 'lomo': 20, 'cab': 4, 'cabl': 30, 'pcx': 4., 'pcz': 1., 'plx': -5., 'mcx': 9., 'mcz': -4., 'mlx': 6., 'mlz': 3.}), (.28, {'x': -6., 'z': -9., 'inc': -48, 'rueda': 48, 'giro': 4, 'lomo': 30, 'cab': 14, 'pcx': 5.5, 'pcz': 3., 'pca': -24, 'plx': 0, 'plz': 1.5, 'mcx': 8., 'mcz': 0, 'mlx': 8., 'mlz': 4.}),
        (.42, {**COSTADO, 'z': -16.4, 'pcz': 5., 'plz': 6., 'lomo': 14, 'cab': -4, 'mcx': 4., 'mlx': 5., 'mlz': 6.}), (.52, {'z': -15., 'inc': -82, 'lomo': 38, 'pcz': 1.6, 'plz': 3., 'cab': 22}), (.68, COSTADO), (.86, {'lomo': 35, 'cab': 20, 'pcx': 4.}), (1.15, COSTADO)]),
    # el golpe lo da vuelta entero y cae de boca, para el lado contrario
    'gira': (24, 1.1, [(0, {**PARADO, 'giro': 26, 'tor': 24, 'cabg': 40, 'cab': -12, 'inc': 2, 'lomo': 14}), (.1, {'x': -3., 'z': -1., 'giro': 74, 'tor': 30, 'cabg': 34, 'inc': 8, 'lomo': 16, 'pcx': 2.6, 'plx': -5., 'plz': 2., 'mcx': 9., 'mcz': -2., 'mcy': 5, 'mlx': 9., 'mlz': 0, 'mly': 5}), (.22, {'x': -5., 'z': -3., 'giro': 142, 'tor': 16, 'cabg': 10, 'inc': 22, 'lomo': 18, 'cab': -10, 'pcx': 2., 'pcy': -2., 'plx': -8., 'plz': 0, 'ply': -2., 'pla': 20}), (.34, {'x': -7., 'z': -7., 'giro': 180, 'tor': 0, 'inc': 46, 'lomo': 16, 'pcx': 6., 'pca': 50, 'pcz': 1., 'plx': -1., 'plz': 1., 'pcy': -4.4, 'ply': -4.4, 'mcx': 8., 'mcz': -2., 'mlx': 9., 'mlz': 0}),
        (.46, {**VUELTA, 'inc': 80, 'cab': 4, 'pcz': 6., 'plz': 4., 'mcx': 5.}), (.56, {'z': -15.4, 'inc': 82, 'cab': -20, 'pcz': 7., 'plz': 2.}), (.72, {**VUELTA, 'pcz': .8}), (1.1, VUELTA)]),
    # de atrás: da dos pasos sin alcanzar a pararse, y se estira de cara
    'bruces': (20, 1.3, [(0, {**PARADO, 'inc': 8, 'lomo': 0, 'cab': -34, 'x': 1.}), (.12, {'x': 2., 'z': -2.4, 'inc': 26, 'lomo': 14, 'cab': -26, 'pcx': 8., 'pcz': 2., 'plx': -5., 'pla': 30, 'mcx': 9., 'mcz': -5., 'mcy': 3, 'mlx': 4., 'mlz': -9., 'mly': 4}), (.24, {'x': 3., 'z': -4., 'inc': 34, 'pcx': 8., 'pcz': 0, 'plx': -2., 'plz': 3.}), (.36, {'x': 4., 'z': -5., 'inc': 44, 'lomo': 10, 'pcx': 1., 'pca': 40, 'plx': 10., 'plz': .4, 'pla': 0, 'mcx': 11., 'mcz': -1., 'mlx': 12., 'mlz': 0}),
        (.5, {'x': 6., 'z': -10., 'inc': 66, 'lomo': 4, 'cab': -30, 'pcx': -7., 'pca': 70, 'pcz': 3., 'plx': 0, 'pla': 60, 'mcx': 11., 'mcz': 3.}), (.6, {**BOCA, 'inc': 82, 'cab': -24, 'pcz': 8., 'plx': -6., 'plz': 5., 'mcx': 6., 'mcz': 10., 'mlx': 5., 'mlz': 10.}), (.7, {'z': -15.6, 'inc': 86, 'cab': 0, 'pcz': 4., 'plz': 1.}), (.86, {**BOCA, 'mcz': 8., 'mlz': 6.}), (1.3, BOCA)]),
    # se muere de rodillas: queda un momento erguido, y se pliega hasta apoyar la frente
    'rodillas': (20, 1.75, [(0, {**PARADO, 'lomo': 28, 'cab': 4}), (.16, {'z': -5., 'x': .5, 'inc': 2, 'lomo': 18, 'cab': 16, 'pcx': 1, 'plx': -4.5, 'pla': 30, 'mcx': 2., 'mcz': -11.5, 'mlx': 3., 'mlz': -11.5}), (.32, {'z': -10.6, 'x': 0, 'inc': -8, 'lomo': 8, 'cab': 18, 'pcx': -7.5, 'pca': 78, 'plx': -9., 'pla': 82, 'plz': 0}), (.46, {'inc': -4, 'lomo': 22, 'cab': 28, 'z': -10.8}), (.74, {'inc': -10, 'lomo': 14, 'cab': -30, 'cabl': 14, 'x': -.5}), (.98, {'inc': 0, 'lomo': 34, 'cab': 24, 'z': -11.}),
        (1.2, {'x': .6, 'inc': 36, 'lomo': 52, 'cab': 28, 'mcx': 3., 'mcz': -9., 'mlx': 3., 'mlz': -9.}), (1.32, {**DOBLADO, 'inc': 66}), (1.42, {'inc': 57, 'cab': 18}), (1.55, DOBLADO), (1.75, DOBLADO)]),
    'parac': (15, 1.27, [(0, COSTADO), (.24, {'x': -5., 'z': -15., 'inc': -46, 'rueda': 60, 'lomo': 34, 'cab': 4, 'mcx': 6., 'mcz': -6., 'mlx': 6., 'mlz': -6., 'pcx': 3., 'pcy': 1, 'plx': -2., 'ply': 0}), (.46, {'x': -3., 'z': -12., 'inc': 14, 'rueda': 26, 'lomo': 44, 'cab': -4, 'pcx': 1., 'pcy': 0, 'pca': 0, 'plx': -10., 'plz': 0, 'pla': 66, 'mcx': 6., 'mcz': -11., 'mlx': 5., 'mlz': -11.5}), (.7, {'x': -2., 'z': -9.4, 'inc': 32, 'rueda': 8, 'lomo': 38, 'cab': -20, 'plx': -9., 'pla': 56}), (.86, {'z': -8.8, 'inc': 34}), (1.08, {'x': 0, 'z': -3., 'inc': 19, 'rueda': 0, 'lomo': 34, 'pcx': 2.8, 'plx': -5., 'pla': 14, 'mcx': 4., 'mcz': -11, 'mlx': 6, 'mlz': -10, 'mcy': 1, 'mly': 1}), (1.27, PARADO)]),
    # se levanta: rueda sobre un codo, junta una pierna y sube a los tirones
    'para': (15, 1.27, [(0, ESPALDA), (.2, {'inc': -70, 'lomo': 22, 'cab': 24, 'cabg': 0, 'mcx': -4., 'mcz': -8., 'mcy': 3, 'mlx': 6., 'mlz': -5}), (.4, {'x': -8.5, 'z': -15.6, 'inc': -34, 'lomo': 36, 'cab': 14, 'pcx': 2., 'pca': 0, 'plx': -3., 'pla': -10, 'mcx': -5., 'mcz': -9.6}), (.56, {'x': -7., 'z': -13., 'inc': 10, 'lomo': 44, 'pcx': 0, 'plx': -12., 'pla': 60, 'mcx': 5., 'mcz': -11.5, 'mlx': 4., 'mlz': -11.5}),
        (.78, {'x': -4.5, 'z': -9., 'inc': 30, 'lomo': 40, 'cab': -20, 'pcx': 1., 'plx': -10., 'pla': 50}), (.9, {'z': -8.6, 'x': -4., 'inc': 34}), (1.1, {'x': -1., 'z': -3., 'inc': 20, 'lomo': 36, 'cab': -10, 'pcx': 2.6, 'plx': -5., 'pla': 14, 'mcx': 4., 'mcz': -11, 'mcy': 1, 'mlx': 6, 'mlz': -10, 'mly': 1}), (1.27, PARADO)]),
    'parab': (15, 1.27, [(0, BOCA), (.22, {'inc': 74, 'lomo': -10, 'cab': -30, 'cabg': 0, 'mcx': 7., 'mcz': -1., 'mlx': 7, 'mlz': 0, 'mcy': 2, 'mly': 2}), (.46, {'x': 2., 'z': -10.4, 'inc': 60, 'lomo': 14, 'cab': -20, 'pcx': -9., 'plx': -9.5, 'mcx': 10., 'mcz': -4., 'mlx': 10., 'mlz': -4}), (.64, {'x': 0, 'z': -10., 'inc': 34, 'lomo': 32, 'pcx': 3., 'pcz': .8, 'pca': 0, 'plx': -9., 'pla': 74, 'mcx': 6, 'mcz': -9}), (.84, {'x': 0, 'z': -8., 'inc': 30, 'lomo': 38, 'cab': -4}),
        (1.08, {'x': .5, 'z': -3., 'inc': 18, 'lomo': 34, 'pcx': 2.8, 'plx': -5., 'pla': 14, 'mcx': 4., 'mcz': -11, 'mlx': 6, 'mlz': -10, 'mcy': 1, 'mly': 1}), (1.27, PARADO)])}

# ---------- al que le volaron una pierna (la de cerca) ----------
def suelo(p, c, l):
    """p con las manos puestas a (adelante, arriba) del hombro sin que cuente cuánto está inclinado: para apoyarlas en el piso."""
    a = np.radians(p['inc'] + p['lomo']); k, s = np.cos(a), np.sin(a); return {**p, 'mcx': k * c[0] - s * c[1], 'mcz': s * c[0] + k * c[1], 'mlx': k * l[0] - s * l[1], 'mlz': s * l[0] + k * l[1]}
COJO = {**PARADO, 'z': -1., 'inc': 12, 'lomo': 18, 'lad': 5, 'cab': -20, 'pcx': -9., 'pcz': 5., 'pca': 70, 'plx': 1.4, 'plz': 0, 'pla': 0, 'ply': -1.4, 'mcx': 9.6, 'mcz': -3.6, 'mcy': 3, 'mlx': 10.6, 'mlz': .6, 'mly': 2, 'cc': 20, 'cl': 20}
C = lambda t, **q: (t, {**COJO, **q})
cruza_pies = lambda p: {{'pc': 'pl', 'pl': 'pc'}.get(k[:2], k[:2]) + k[2:]: v for k, v in p.items()}
def sube(a): # se levanta igual, pero la que apoya es la de lejos
    f, d, l = Z[a]; return f, d + .2, [l[0]] + [(t * 1.1, q if i < 1 else cruza_pies(q)) for i, (t, q) in enumerate(l[1:-1])] + [(d + .2, COJO)]
U = {a: Z[a] for a in ('cae', 'sienta', 'vuela', 'costado', 'gira', 'boca', 'bruces')} | {a: sube(a) for a in ('para', 'parab', 'parac')} | {
    # se bambolea para no caerse
    'quieto': (8, 2., [C(0), C(.45, lad=9, cabl=-6, mcz=-1., mlz=-2.4, z=-2.6), C(.95, lad=-2, inc=8, cabl=14, mcz=-6., mlz=3., z=-1.8), C(1.45, lad=6, inc=16, lomo=22, z=-3., mcz=-3.), C(2.)]),
    # salta en la que le queda: se agacha, despega y cae pesado. En el aire es cuando avanza (poseido.gd, SALTA)
    'camina': (16, 1., [C(0), C(.24, z=-6., inc=22, lomo=30, cab=-34, mcx=5., mcz=-8., mlx=6.5, mlz=-6.5, pcx=-6., pcz=2.), C(.36, z=.2, inc=16, lomo=14, pla=26, mcx=9., mcz=1., mlx=10., mlz=4., pcx=-11., pcz=8.), C(.48, z=2.6, inc=12, lomo=14, plx=-2.4, plz=3.8, pla=30, mcx=8., mcz=4., mcy=6, mlx=9., mlz=6., mly=5, pcx=-12., pcz=10.), C(.6, z=1., inc=12, plx=2.4, plz=1.8, pla=-8, mcz=2., mlz=5., pcx=-10., pcz=8.),
        C(.68, z=-2.4, inc=18, lomo=26, cab=-12), C(.78, z=-6.2, inc=26, lomo=36, cab=-6, mcx=8., mcz=-7., mlx=9., mlz=-5., pcx=-5., pcz=2.), C(1.)]),
    # se le tira encima parado en una sola: levanta los brazos, se tambalea y se deja caer
    'ataca': (20, 1., [C(0), C(.24, x=-1.6, z=-3., inc=-4, lomo=2, cab=-16, mcx=4., mcz=8., mlx=6., mlz=7.4, lad=8), C(.4, x=-1., inc=-8, z=-2., lad=-4, mcx=3., mcz=9., mlx=5., mlz=8.4, cabl=-6), C(.6, x=-2., z=-4.6, inc=-8, lomo=4, lad=6, mcx=2.5, mcz=9., mlx=5., mlz=8.4), C(.74, x=5., z=-3.6, inc=36, lomo=20, cab=-42, mcx=12., mcz=0, mlx=12., mlz=1.4, pcx=-13., pcz=12., pca=90), C(.84, x=6., z=-5.6, inc=42, lomo=22, mcx=10., mcz=-4., mlx=11., mlz=-3., pcx=-13., pcz=13., pca=90), C(1., x=2.)]),
    'cara': (24, .42, [C(0, inc=-2, lomo=2, cab=-46, cabg=-30), C(.07, x=-2., inc=-12, lomo=-8, cab=-54, cabg=-44, cabl=18, mcx=8., mcz=2., mlx=9., mlz=5., pcx=4., pcz=8.), C(.18, x=-2.4, z=-4.4, inc=-6, lomo=10, lad=-8, cab=-20, mcx=4., mcz=5., mcy=7, mlx=6.), C(.3, x=-.6, z=-4., inc=20, lomo=30, lad=10), C(.42)]),
    # el tiro se la arranca: el muñón sale para atrás, se va de costado y manotea hasta hacer pie
    'pierde': (20, .75, [(0, {**COJO, 'inc': 16, 'lomo': 30, 'pcx': -3., 'pcz': 4., 'pca': 60, 'plx': -2., 'cab': -6}), (.1, {'x': 1.5, 'z': -4., 'inc': 34, 'lomo': 30, 'lad': -14, 'cab': -10, 'pcx': -10., 'pcz': 9., 'pca': 90, 'mcx': 11., 'mcz': -6., 'mlx': 12., 'mlz': -4.}), (.24, {'x': 1., 'z': -7., 'inc': 30, 'lomo': 26, 'lad': -16, 'plx': 1.4, 'mcx': 8., 'mcz': -9., 'mlx': 6., 'mlz': 6., 'mly': 7, 'pcx': -7.}), (.42, {'x': -1.4, 'z': -3.4, 'inc': -4, 'lomo': 10, 'lad': 14, 'cab': -4, 'plx': .4, 'mcx': 6., 'mcz': 6., 'mcy': 7, 'mlx': 9., 'mlz': -3., 'pcx': -4., 'pcz': 3., 'pca': 40}), (.58, {'x': .6, 'z': -4., 'inc': 18, 'lomo': 26, 'lad': -2, 'mcz': -4., 'mlz': 3.}), (.75, COJO)]),
    # lo empujan: dos saltos para atrás, cada vez más torcido
    'empujado': (18, 1.12, [C(0, inc=-2, lomo=16, cab=10), C(.1, x=-2., z=-3., inc=-20, lomo=6, cab=12, mcx=10., mcz=3., mlx=11., mlz=5., pcx=7., pcz=9.), C(.2, x=-3., z=1., inc=-20, lomo=8, cab=10, plx=-4., plz=3., mcx=6., mcz=7., mcy=6, mlx=9., mlz=6., pcx=7., pcz=9.), C(.3, x=-3., z=-4.6, inc=-14, lomo=14, cab=6, plx=-6., lad=-10, mcx=8., mcz=0, mlx=3., mlz=7., mly=7), C(.42, x=-3., z=.6, inc=-18, lomo=10, plx=-7., plz=2.6, lad=8, mcx=3., mcz=6., mcy=7, mlx=9., mlz=0, pcx=6., pcz=9.),
        C(.54, x=-4., z=-5.4, inc=-4, lomo=26, plx=-6., pcx=-3., lad=10, mcx=6., mcz=3., mlx=8.), C(.74, x=-3., z=-6., inc=24, lomo=34, plx=-3., mcx=7., mcz=-8., mlx=8., mlz=-7.), C(.94, x=-1., z=-3.6, inc=18, lomo=26, plx=1.4), C(1.12)])}
# ---------- al que le volaron las dos ----------
TUMBADO = {**P.NEUTRA, **BOCA, 'x': -5, 'z': -16.5, 'inc': 82, 'lomo': -24, 'giro': 8, 'cab': -34, 'cabg': 6, 'cabl': 6, 'pcx': -20., 'pcz': 1., 'plx': -20., 'plz': 1., 'mcy': 3, 'mly': 3, 'cc': 45, 'cl': 45}
def R(t, c=(8., -5.), l=(4., -5.), **q): return t, suelo({**TUMBADO, **q}, c, l)
REPTA = R(0, (10.5, -4.5), (3., -5.))[1]
CARA = dict(lomo=-2, cab=-4, cabg=40) # la cara contra el piso
A = {
    'quieto': (6, 2., [R(0), R(.7, cabl=-8, lomo=-28, cabg=-6), R(1.4, cabl=14, lomo=-20, cab=-28), R(2.)]),
    # clava una mano, tira del cuerpo y estira la otra
    'camina': (14, 1.2, [(0, REPTA), R(.16, (8., -5.), (5., -2.5), lomo=-34, giro=0, cabl=-8, x=-5.), R(.4, (3.6, -5.), (9., -2.), lomo=-20, giro=-8, x=-3.4, cab=-28, plz=2.), R(.54, (3., -5.), (10.5, -4.5), lomo=-14, giro=-8, x=-4.), R(.74, (5., -2.4), (8., -5.), lomo=-34, giro=2, cabl=14, x=-5.), R(1., (9., -2.), (3.6, -5.), lomo=-20, giro=12, x=-3.4, cab=-28, pcz=2.), (1.2, REPTA)]),
    # se levanta sobre un brazo y tira el manotazo con el otro
    'ataca': (20, 1., [R(0), R(.24, (3., 2.), (4.5, -7.), inc=74, lomo=-48, cab=-26, x=-6.), R(.42, (-1., 8.), (4.5, -8.), inc=70, lomo=-58, cab=-18, x=-7., giro=22), R(.6, (-2., 9.), (4.5, -8.), inc=70, lomo=-60, cab=-14, x=-7., giro=26, cabl=-10), R(.74, (12., 1.), (3., -6.), inc=78, lomo=-40, cab=-40, x=-2., giro=-10), R(.84, (10.5, -5.), (3., -5.), inc=82, lomo=-20, cab=-34, x=-2., giro=-14), R(1.)]),
    'cara': (24, .42, [R(0, **{**CARA, 'cabg': 0}), R(.08, (6., -3.), (5., -3.), lomo=6, cab=6, cabg=30, x=-6.), R(.2, (6., -4.), (5., -4.), lomo=-4, cab=-8, cabg=24, x=-6.), R(.42)]),
    # pierde la que le quedaba: se desploma de boca y ya no se levanta
    'pierde': (20, .85, [(0, {**COJO, 'pcx': -4., 'pcz': 6., 'plx': -4., 'plz': 6., 'z': -3., 'inc': 18, 'lomo': 26}), (.14, {'x': 1., 'z': -8., 'inc': 36, 'lomo': 18, 'lad': 0, 'cab': -20, 'pcx': -9., 'plx': -10., 'mcx': 10., 'mcz': 2., 'mlx': 11., 'mlz': 3.}), R(.3, (9., -2.), (8., -1.), x=-1., z=-14.6, inc=70, lomo=-2, cab=-24, pcz=6., plz=7.), R(.4, (8., -3.), (7., -3.), **CARA, x=-3., inc=86, pcz=5., plz=6.), R(.6, (7., -4.), (6., -4.), lomo=-6, cab=-8, cabg=30), R(.85)]),
    # lo empujan: resbala para atrás raspando con las manos
    'empujado': (18, 1.12, [R(0), R(.1, (11., -2.), (10., 0.), lomo=-44, cab=-6, inc=76, x=-7.), R(.3, (12., -4.), (11., -4.), lomo=-8, cab=-20, x=-7., pcz=3., plz=3.), R(.6, (10., -5.), (8., -5.), **CARA, x=-6.), R(.85, (7., -5.), (6., -5.), lomo=-10, cab=-16, cabg=20), R(1.12)]),
    # se muere: levanta la cabeza y se hunde
    'hunde': (20, 1., [R(0, **{**CARA, 'cabg': 0}), R(.16, (5., -6.), (4., -6.), lomo=-46, inc=78, cab=-40, x=-6.), R(.3, (6., -5.), (5., -5.), lomo=-40, inc=78, cab=0, cabl=16), R(.42, (8., -3.4), (3., -3.), **CARA, inc=88, pcz=3.), R(.52, (8., -3.), (3., -3.), lomo=-8, cab=-6, cabg=36), R(.7, (8., -3.4), (3., -3.), **CARA, inc=88), R(1., (8., -3.4), (3., -3.), **CARA, inc=88)]),
    # estira una mano hasta el final, y se le cae
    'estira': (20, 1.45, [R(0, **{**CARA, 'cabg': 0}), R(.2, (8., -1.), (4., -6.), lomo=-34, cab=-30), R(.5, (12., 2.4), (4., -5.), lomo=-36, cab=-34, cabl=-8, x=-4.), R(.66, (11.4, 3.2), (4., -5.), lomo=-32, cab=-30, cabl=6), R(.84, (12., 1.6), (4., -5.), lomo=-30, cab=-24), R(1., (12., -3.4), (3., -3.), **CARA, inc=88), R(1.08, (11.6, -2.2), (3., -3.), lomo=-6, cab=-6, cabg=40), R(1.2, (12., -3.4), (3., -3.), **CARA, inc=88), R(1.45, (12., -3.4), (3., -3.), **CARA, inc=88)]),
    # el golpe lo da vuelta: queda panza arriba
    'vuelca': (20, 1.1, [R(0), R(.12, (4., 3.), (6., -5.), lomo=-30, rueda=-30, cab=-20, x=-6.), R(.3, (1., 8.), (6., -2.), lomo=-10, rueda=-100, cab=-6, x=-7., z=-15.), R(.46, (4., 5.), (5., 3.), lomo=0, rueda=-172, inc=86, cab=0, cabg=0, x=-7., pcz=5., plz=5.), R(.56, (3., 3.), (4., 4.), lomo=4, rueda=-180, inc=86, cab=8, cabg=-10, x=-7., pcz=2.), R(.74, (7., -2.6), (-4., -2.4), lomo=0, rueda=-180, inc=88, cab=4, cabg=-24, x=-7.), R(1.1, (7., -2.6), (-4., -2.4), lomo=0, rueda=-180, inc=88, cab=4, cabg=-24, x=-7.)])}

# ---------- lo que hacen cuando agarran a alguien, y lo demás de cada uno ----------
def T8(d, *l): return (8 / d, d, [(d * i / len(l), q) for i, q in enumerate(l)] + [(d, l[0])]) # ocho cuadros que se repiten
E = lambda **q: {**ENCIMA, **q}
MUERDE = E(x=1., inc=13, lomo=16, mcx=11.4, mcz=3.4, mlx=12., mlz=4.4, cab=-24, pcx=3.6, plx=-5.6, pla=26, plz=.4)
# lo tiene de los hombros y le busca el cuello
N_MUERDE = (9, .667, [(0, MUERDE), (.2, {'inc': 22, 'x': 2., 'cab': -8, 'cabl': 16, 'mcz': 2., 'mlz': 3.}), (.36, {'inc': 20, 'cab': -16, 'cabl': -10}), (.52, {'inc': 10, 'cab': -32, 'x': 0}), (.667, MUERDE)])
TIRA = E(x=-1., z=-3., inc=-8, lomo=14, cab=-10, mcx=11.6, mcz=-1., mlx=12., mlz=.4, pcx=6., plx=-6., pla=20, plz=0)
N_TIRA = T8(.727, TIRA, {**TIRA, 'x': -3.6, 'z': -4.4, 'inc': -16, 'cab': -18, 'cabl': 14, 'mcx': 12.}, {**TIRA, 'x': -3., 'inc': -13, 'cabl': 0}, {**TIRA, 'x': 0, 'inc': -4, 'cabl': -8, 'mcz': -2.})
SUJETA = E(x=0, z=-2.4, inc=8, lomo=10, cab=-14, mcx=9.4, mcz=1., mlx=10., mlz=2.6, mcy=1.5, mly=1.5, cc=30, cl=30, pcx=4., plx=-6., pla=24)
N_SUJETA = T8(.727, SUJETA, {**SUJETA, 'x': 1., 'inc': 14, 'lad': 6, 'cab': -4, 'cabl': 14}, {**SUJETA, 'z': -3.2, 'inc': 11, 'cab': -20}, {**SUJETA, 'x': -.6, 'inc': 4, 'lad': -6, 'cabl': -10})
CUELGA = E(x=0, z=-3.4, inc=14, lomo=20, cab=-22, mcx=9.6, mcz=1.6, mlx=10.4, mlz=2.4, cc=24, cl=24, pcx=7., pcz=5., pca=20, plx=2., plz=1.6, pla=30)
N_CUELGA = T8(.8, CUELGA, {**CUELGA, 'inc': 20, 'cab': -10, 'cabl': 16, 'pcx': 5.6, 'plx': .6, 'z': -2.8}, {**CUELGA, 'inc': 18, 'z': -2.4, 'cab': -18, 'pcz': 6.}, {**CUELGA, 'inc': 10, 'cab': -28, 'cabl': -10, 'pcx': 8., 'plx': 3.6})
ABRAZA = E(x=0, z=-2., inc=6, lomo=14, cab=-16, mcx=9., mcz=-.4, mlx=9.6, mlz=1.4, mcy=2.5, mly=2.5, cc=46, cl=46, pcx=4., plx=-5., pla=20)
N_ABRAZA = T8(1., ABRAZA, {**ABRAZA, 'mcx': 7.4, 'mlx': 8., 'mcy': .6, 'mly': .6, 'inc': 0, 'z': -2.8, 'cab': -6}, {**ABRAZA, 'mcx': 7.2, 'mlx': 7.8, 'mcy': .4, 'mly': .4, 'inc': -4, 'z': -2.4, 'cab': -2, 'cabl': 12}, {**ABRAZA, 'inc': 4})
TIRONEA = E(x=0, z=-3., inc=-8, lomo=12, cab=-8, mcx=11., mcz=-3., mlx=11.6, mlz=-2., pcx=7., pca=-8, plx=-3.6, pla=10, plz=0)
N_TIRONEA = T8(.889, TIRONEA, {**TIRONEA, 'x': -3., 'z': -4.6, 'inc': -18, 'cab': -14, 'cabl': 14}, {**TIRONEA, 'x': -2.4, 'inc': -14, 'cabl': 0}, {**TIRONEA, 'x': 1.4, 'inc': 6, 'z': -3.4, 'mcx': 10., 'cabl': -8})
# el perro lo tiene de la pierna de adelante, o del brazo
PERRO = E(x=-1., z=-3.6, inc=-10, lomo=22, cab=2, mcx=8., mcz=-5., mcy=4, mlx=6., mlz=5., mly=6, pcx=9.5, pcz=2.4, pca=-10, plx=-5., pla=6, plz=0)
N_PERROP = T8(.615, PERRO, {**PERRO, 'x': -2.4, 'inc': -20, 'pcx': 11.5, 'pcz': 4., 'mcx': 6., 'mcz': 4., 'mlx': 9., 'mlz': 0, 'cabl': 14}, {**PERRO, 'x': -1.6, 'z': -4.6, 'inc': -14, 'pcx': 11., 'mlz': 7.}, {**PERRO, 'inc': -2, 'pcx': 9., 'pcz': 1.6, 'mcz': -7., 'cabl': -10})
PERROB = E(x=-1., z=-3., inc=2, lomo=18, cab=-6, mcx=12., mcz=-3.4, mlx=3., mlz=4., mly=6, pcx=5., plx=-5.6, pla=12)
N_PERROB = T8(.615, PERROB, {**PERROB, 'x': 1., 'inc': 14, 'mcz': -6., 'mlx': 5., 'mlz': 6., 'cabl': 14}, {**PERROB, 'x': 0, 'inc': 10, 'mcz': -5., 'z': -4.}, {**PERROB, 'x': -2., 'inc': -8, 'mcz': -2., 'mlx': 1., 'cabl': -10})
# la que estaba comiendo, de rodillas sobre lo que come: arranca, tira para arriba y mastica
def K(t, c=(7., -7.), l=(8., -7.), **q): return t, suelo({**P.NEUTRA, **DOBLADO, 'x': -5., 'z': -13., 'inc': 48, 'lomo': 34, 'cab': 18, 'cabg': 0, **q}, c, l)
N_COME = (10, 1.6, [K(0), K(.16, cab=28, inc=52), K(.3, cabl=16, cab=22, inc=50), K(.44, cab=28, cabl=-14, inc=52), K(.66, (7., -4.), (8., -3.4), inc=26, lomo=30, cab=-10, cabl=6), K(.84, (6.6, -2.), (7.4, -1.6), inc=20, lomo=28, cab=-20), K(1.04, (6.6, -2.4), (7.4, -2.), inc=22, lomo=30, cab=-8, cabl=10), K(1.24, (7., -4.), (8., -4.), inc=30, cab=0, cabl=-8), K(1.6)])
N_COMELEV = (12, .583, [K(0), K(.12, (6., -5.), (7., -4.), inc=26, lomo=34, cab=-14), (.28, {**PARADO, 'x': -3., 'z': -9., 'inc': 30, 'lomo': 32, 'pcx': 2., 'plx': -9., 'pla': 60, 'mcx': 8., 'mcz': -7., 'mlx': 9., 'mlz': -6.}), (.42, {'x': -1., 'z': -5., 'inc': 22, 'lomo': 26, 'plx': -6., 'pla': 30, 'mcx': 10., 'mcz': -3., 'mlx': 11., 'mlz': -2.}), (.583, ENCIMA)])
# el que está tirado, panza arriba: se sacude cada tanto, hasta que se levanta
YACE = {**P.NEUTRA, **ESPALDA, 'x': -5., 'mcx': 1., 'mcz': 5., 'mlx': 3., 'mlz': -6., 'mly': 1., 'cabg': 30}
N_TIRADO = (9, 2.222, [(0, YACE), (.5, YACE), (.62, {'cabg': 0, 'cab': 20, 'mlz': -4., 'inc': -86}), (.75, {'cabg': 40, 'cab': 4, 'mlz': -6., 'pcz': 1.}), (.9, {'cabg': 6, 'pcz': 0}), (1.3, YACE), (1.75, {'mcz': 6.4, 'cabg': 20, 'plz': .8}), (1.9, YACE), (2.222, YACE)])
N_TIRLEV = (10, 1.2, [(0, YACE)] + [(t * .93, q) for t, q in Z['para'][2][1:-1]] + [(1.2, ENCIMA)])
VARIOS = {'poseido': {'muerde': N_MUERDE, 'tira': N_TIRA, 'sujeta': N_SUJETA, 'perropierna': N_PERROP, 'perrobrazo': N_PERROB}, 'mujer': {'muerde': N_MUERDE, 'cuelga': N_CUELGA, 'tira': N_TIRA, 'perropierna': N_PERROP, 'perrobrazo': N_PERROB},
    'gordo': {'muerde': N_MUERDE, 'abraza': N_ABRAZA, 'sujeta': N_SUJETA, 'perropierna': N_PERROP, 'perrobrazo': N_PERROB}, 'viejita': {'muerde': N_MUERDE, 'tironea': N_TIRONEA}, 'esposa': {'muerde': N_MUERDE, 'cuelga': N_CUELGA, 'come': N_COME, 'levanta': N_COMELEV},
    'marido': {'muerde': N_MUERDE, 'sujeta': N_SUJETA, 'perropierna': N_PERROP, 'perrobrazo': N_PERROB, 'tirado': N_TIRADO, 'levanta': N_TIRLEV}}
# el encargado: los mismos movimientos, con la llave en la mano
def lleva(a, *b): f, d, l = Z[a]; return f, d, [(t, {**q, **({'b': b[min(i, len(b) - 1)], 'bl': 14} if i < len(b) or i == len(l) - 1 else {})}) for i, (t, q) in enumerate(l)]
W = {'quieto': lleva('quieto', -14, -20, -8, -14), 'camina': lleva('camina', 34, 24, 40, 48, 28, 34), 'ataca': lleva('ataca', 34, 96, 124, 118, 136, 4, -30, 20), 'cara': lleva('cara', 10, 60, 30, -10, -14), 'cruza': lleva('cruza', 10, 40, 20, -10, -14), 'panza': lleva('panza', 0, -10, -30, -20, -14), 'nuca': lleva('nuca', -10, -40, 10, 0, -14),
    'empujado': lleva('empujado', 20, 60, 90, 50, 70, 40, -20, -14, -14), 'cae': lleva('cae', 10, 60, 110, 140, 165, 172, 178), 'sienta': lleva('sienta', 10, 30, 10, -4, -4, 0, 60, 150, 176, 178), 'rodillas': lleva('rodillas', 0, -30, -20, -10, -10, -10, -6, 0, 0, 0), 'boca': lleva('boca', 0, -30, -20, -10, 10, 4, 6, 0, 0)}
BASE = lambda q: q.rstrip('+-10p')
COMUNES = [q for q in ZOMBIES if q != 'encargado'] # él no pierde nada
QUIENES = {**{q: {**Z, **VARIOS[q]} for q in COMUNES}, 'encargado': W, **{q: T for q in TOMEROS}, **{q + '+': B for q in TOMEROS}, **{q + '-': {a: Z[a] for a in ('cae', 'costado', 'rodillas', 'boca')} for q in COMUNES},
    **{q + '1': U for q in COMUNES}, **{q + '1-': {a: U[a] for a in ('cae', 'costado', 'boca')} for q in COMUNES}, **{q + '0': A for q in COMUNES}, **{q + 'p': {'pierna': (8, 1., [])} for q in COMUNES}}
# con +, los que llevan la barreta; con -, los que se quedaron sin cabeza; con 1 o 0, las piernas que les quedan; y con p, la pierna que vuela
def CLAVE(q, a): b = BASE(q); n = q[len(b):]; return f'{b}_{"n" if b in ZOMBIES else "g"}_{"sc_" if "-" in n else ""}{n.strip("+-p")}{a}'


def curva(claves, t):
    """La pose en el segundo t: pasa por todos los momentos sin pasarse de largo."""
    from scipy.interpolate import PchipInterpolator
    p = {}
    for n in P.NEUTRA:
        k = [(a, v[n]) for a, v in claves if n in v]; x, y = [q[0] for q in k], [q[1] for q in k]
        p[n] = y[0] if len(k) < 2 or t <= x[0] else y[-1] if t >= x[-1] else float(PchipInterpolator(x, y)(t))
    return p

def malla(q): n = q[len(BASE(q)):]; return P.cuerpo(BASE(q), '+' in n, '-' not in n, -1 if 'p' in n else 1 if '1' in n else 0 if '0' in n else 2)

REPITEN = ('quieto', 'camina', 'muerde', 'tira', 'sujeta', 'cuelga', 'abraza', 'tironea', 'perropierna', 'perrobrazo', 'come', 'tirado')
def cuadros(ar, quien, anim, desde=None):
    """Los dibujos de una animación, uno por cuadro. desde: además la deja guardada en el esqueleto, a partir de ese cuadro."""
    fps, dura, claves = QUIENES[quien][anim]; c = P.CUERPOS[BASE(quien)]; repite = anim in REPITEN or anim.endswith('pguardia'); n = round(dura * fps) + (0 if repite else 1); sale = []
    if anim == 'pierna': # gira en el aire, alrededor de su medio
        O, _ = P.huesos(c, {**P.NEUTRA, 'pcx': -2.5, 'pcz': 1.}); me = O['piernac'] @ (0, -c['ancho_c'], c['rodilla'] - 1.5, 1)
        for i in range(8):
            T, V = np.eye(4), np.eye(4); T[:3, :3] = P.rot('y', 90 + i * 45); T[:3, 3] = (0, 0, 30.); V[:3, 3] = -me[:3]; P.posa(ar, {h: T @ V @ M for h, M in O.items()}, None if desde is None else desde + i); sale.append(tuple(q[P.AL - P.BAJO - 44:P.AL - P.BAJO - 16, P.AN // 2 - 14:P.AN // 2 + 14] for q in P.pixela(P.mira())))
        return sale
    for i in range(n):
        t = i / fps; O, _ = P.huesos(c, curva(claves, t)); P.posa(ar, O, None if desde is None else desde + i); e = None
        if anim in SACUDE and SACUDE[anim][0] < t <= SACUDE[anim][1] + .03:
            tramo = [P.huesos(c, curva(claves, q))[1] for q in np.linspace(max(SACUDE[anim][0], t - .075), min(t, SACUDE[anim][1]), 14)]; e = P.barrida([(q['medio'], q['punta']) for q in tramo])
        sale.append(P.pixela(P.mira(), e))
    return sale

def recorta(par):
    """Sin lo vacío, pero con el medio del cuadro en el mismo lugar y apoyado abajo: así cae donde siempre."""
    a = par[0][..., 3] > 0; x = np.where(a.any(0))[0]; y = np.where(a.any(1))[0]; m = max(P.AN // 2 - x[0], x[-1] + 1 - P.AN // 2); return [q[y[0]:, P.AN // 2 - m:P.AN // 2 + m] for q in par]

def uno(quien, guarda):
    import bpy
    P.escena(); c = P.CUERPOS[BASE(quien)]; ob, ar = P.arma(quien, malla(quien), list(P.huesos(c, P.NEUTRA)[0])); f, sale = 1, {}
    for a in QUIENES[quien]:
        bpy.context.scene.timeline_markers.new(a, frame=f); l = cuadros(ar, quien, a, f); f += len(l) + 4
        for i, par in enumerate(l): q = par if a == 'pierna' else recorta(par); sale[f'{CLAVE(quien, a)}_{i}'] = q
    np.savez(f'{guarda}/{quien}.npz', **{f'{k}|{s}': v for k, q in sale.items() for s, v in zip('cn', q)}); bpy.context.scene.frame_end = f; bpy.ops.wm.save_as_mainfile(filepath=f'{guarda}/{quien}.blend', compress=True)

HOJAS = {'pelea3d': TOMEROS, 'zombies3d': ZOMBIES[:3], 'zombies3db': ZOMBIES[3:]} # los tres más comunes se bajan con cualquier capítulo; los otros, donde aparecen
def junta(guarda):
    todo = {}
    for q in QUIENES:
        z = np.load(f'{guarda}/{q}.npz')
        for k in z.files: todo.setdefault(k.split('|')[0], {})[k[-1]] = z[k]
    W = 2048; out = {h: {} for h in HOJAS}
    for h, de in HOJAS.items():
        x = y = alto = 0; vis, put = {}, []
        for k in sorted((k for k in todo if k.split('_')[0] in de), key=lambda k: (-todo[k]['c'].shape[0], -todo[k]['c'].shape[1], k)):
            a, n = todo[k]['c'], todo[k]['n']; b = (a.shape, a.tobytes())
            if b not in vis:
                if x + a.shape[1] + 1 > W: x = 0; y += alto + 1; alto = 0
                vis[b] = (x, y); put.append((a, n, x, y)); x += a.shape[1] + 1; alto = max(alto, a.shape[0])
            out[h][k] = [*vis[b], a.shape[1], a.shape[0]]
        for i, s in enumerate(('', '-n')):
            o = np.zeros((y + alto, W, 4), 'u1')
            for p in put: a = p[i]; o[p[3]:p[3] + a.shape[0], p[2]:p[2] + a.shape[1]] = a
            Image.fromarray(o).save(f'{D}/arte/{h}{s}.png', optimize=True)
        print(h, W, y + alto, len(out[h]), 'cuadros')
    an = {CLAVE(q, a): [sum(1 for k in todo if k.rpartition('_')[0] == CLAVE(q, a)), v[0]] for q, l in QUIENES.items() for a, v in l.items()}
    # dónde tienen la cabeza en cada cuadro mientras están parados (adelante del medio, alto): ahí es donde un tiro se la vuela, y donde les brillan los ojos
    cab = {CLAVE(q, a): [[round(float(v), 1) for v in (P.huesos(P.CUERPOS[BASE(q)], curva(QUIENES[q][a][2], i / QUIENES[q][a][0]))[0]['cabeza'] @ (.5, 0, P.CUERPOS[BASE(q)]['cab'] + 3., 1))[[0, 2]]] for i in range(an[CLAVE(q, a)][0])] for q in QUIENES if BASE(q) in ZOMBIES and q[-1] not in '-p' for a in QUIENES[q] if a in ('quieto', 'camina', 'ataca', 'cara', 'cruza', 'panza', 'nuca', 'empujado', 'para', 'parab', 'parac', 'pierde', 'perropierna', 'perrobrazo', 'muerde', 'tira', 'sujeta', 'cuelga', 'abraza', 'tironea')}
    json.dump({'cuadros': out, 'anims': an, 'cabezas': cab}, open(f'{D}/datos/pelea3d.json', 'w'), separators=(',', ':'))

def tira(ruta, pares, z=4):
    import bpy
    P.escena(); filas = []
    for q, a in pares:
        c = P.CUERPOS[BASE(q)]; ob, ar = P.arma(q, malla(q), list(P.huesos(c, P.NEUTRA)[0])); l = [np.pad(d[0], ((17, 17), (24, 24), (0, 0))) if a == 'pierna' else d[0][22:, 22:98] for d in cuadros(ar, q, a)]; ob.hide_render = True
        for i in range(0, len(l), 13): filas.append(np.hstack(l[i:i + 13] + [np.zeros_like(l[0])] * (13 - len(l[i:i + 13]))))
    o = Image.fromarray(np.vstack(filas)); b = Image.new('RGBA', o.size, (110, 115, 125, 255)); b.alpha_composite(o); b.resize((b.width * z // 2, b.height * z // 2), 0).save(ruta)

if __name__ == '__main__':
    a = sys.argv[1:]
    if a[:1] == ['tira']: tira(a[1], list(zip(a[2::2], a[3::2])))
    elif a[:1] == ['uno']: uno(a[1], a[2])
    else:
        g = '/tmp/pelea3d'; os.makedirs(g, exist_ok=True); van = a or list(QUIENES); cola = []
        for q in van:
            if len(cola) >= 4: assert cola.pop(0).wait() == 0
            cola.append(subprocess.Popen([sys.executable, __file__, 'uno', q, g], stdout=subprocess.DEVNULL))
        assert all(p.wait() == 0 for p in cola); junta(g)
