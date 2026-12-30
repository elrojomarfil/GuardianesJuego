# PROTOTYPE - NOT FOR PRODUCTION
"""Lo que hay cruzado en la Costanera, cada cosa suelta para que salga despedida: modelos/estorbo-*.glb. Las mismas del viaje publicado (src/godot-piso7/scripts/viaje.gd).   python herramientas/estorbos.py"""
from ciudad import *
import garibaldi
def suelta(nombre, que):
    PIEZAS.clear(); en('todo'); que(); L = [q for l in PIEZAS.values() for q in l]; exporta('estorbo-' + nombre, [objeto('estorbo-' + nombre, L)])
def bondi(): garibaldi.micro(0, 0, 0); [caja(-5.52, .9 + i * .0, s * .9, .04, .22, .3, 'luzr') for i, s in enumerate((-1, 1))]
def tronco_():
    tubo((.1, .34, -2.3), (0, .38, 1.4), .34, .27, 'palo', 9, 'madera'); tubo((0, .38, 1.4), (.3, .6, 2.5), .24, .1, 'palo', 7); tubo((0, .4, .9), (-.8, 1.3, 1.7), .13, .05, 'palo', 5); tubo((0, .4, .3), (.7, 1.2, 1.1), .12, .05, 'palo', 5); tubo((0, .4, 1.5), (-.3, 1.4, 2.4), .1, .04, 'palo', 5)
    [bola((azar(-.9, .9), azar(.3, 1.2), azar(1., 2.6)), (azar(.25, .5), azar(.18, .34), azar(.25, .5)), elige(['verde', 'verdem', 'verde', 'marron']), 4, 7) for _ in range(17)]; [tubo((.1, .34, -2.2), (.1 + azar(-.6, .6), .34 + azar(-.3, .6), -2.7), .1, .03, 'marron', 4) for _ in range(7)]
def gomas():
    for x, z, n in ((-.42, -.3, 3), (.4, .24, 2), (.1, -.72, 1)):
        for i in range(n):
            y = i * .24; q = azar(-.05, .05)
            for k in range(12): a, b = k / 12 * math.tau, (k + 1) / 12 * math.tau; P = lambda t, r, h: (x + q + math.cos(t) * r, y + h, z + math.sin(t) * r); cara([P(b, .4, 0), P(a, .4, 0), P(a, .4, .22), P(b, .4, .22)], 'goma'); cara([P(b, .4, .22), P(a, .4, .22), P(a, .2, .22), P(b, .2, .22)], 'carbon'); cara([P(b, .2, .1), P(a, .2, .1), P(a, 0, .12), P(b, 0, .12)], 'brasa')
def contenedor_(): contenedor(0, 0, 90)
def valla_(): valla(0, 0, 90)
def caja_(): caja(0, .1, 0, .62, .36, .42, 'rojo'); caja(0, .46, 0, .66, .07, .46, 'cromo'); caja(0, .53, 0, .34, .1, .05, 'cromo'); caja(0, .2, .22, .2, .14, .02, 'luzc'); [caja(s * .2, .2, .22, .06, .1, .02, 'cromo') for s in (-1, 1)]
for n, q in (('bondi', bondi), ('tronco', tronco_), ('gomas', gomas), ('contenedor', contenedor_), ('valla', valla_), ('caja', caja_)): bpy.ops.wm.read_factory_settings(use_empty=True); suelta(n, q)
