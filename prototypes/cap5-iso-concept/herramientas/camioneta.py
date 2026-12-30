# PROTOTYPE - NOT FOR PRODUCTION
"""La camioneta de los voluntarios, la azul de la foto que pasó Cris: chocada (camioneta) y sana (camioneta-sana). Medidas y colores, de src/godot-piso7/herramientas/camioneta.py.   python herramientas/camioneta.py"""
from piezas import *
bpy.ops.wm.read_factory_settings(use_empty=True); en('camioneta'); A2, H0 = .92, .5
caja(-.1, H0, 0, 4.3, .55, 1.84, 'bronco'); caja(-1.45, 1.05, 0, 1.7, .5, 1.84, 'bronco'); caja(1.35, 1.05, 0, 1.6, .22, 1.74, 'bronco', tapa='broncoc'); caja(0, 1.05, 0, 1.2, .45, 1.84, 'bronco')
for s in (-1, 1):
    for i, k in enumerate(('franja1', 'franja2', 'franja3')): caja(-.1, 1.0 - i * .07, s * .925, 4.3, .07, .02, k)
    caja(-.1, 1.08, s * .93, 4.3, .03, .03, 'cromo'); caja(-.1, .78, s * .93, 4.3, .03, .03, 'cromo')
    for x in (-1.45, 1.3): tubo((x, .42, s * .7), (x, .42, s * .98), .44, .44, 'goma', 12); tubo((x, .42, s * .98), (x, .42, s * 1.), .24, .24, 'cromo', 10)
caja(-1.45, 1.55, 0, 1.75, .62, 1.7, 'negro', tapa='carbon'); caja(-.1, 1.5, 0, 1.3, .62, 1.66, 'noche', tapa='bronco'); caja(-.1, 2.1, 0, 1.4, .08, 1.74, 'bronco'); cara([(.56, 1.5, .8), (.95, 1.26, .8), (.95, 1.26, -.8), (.56, 1.5, -.8)], 'noche')
caja(2.1, .55, 0, .14, .5, 1.6, 'negro'); [tubo((2.16, .86, s * .62), (2.2, .86, s * .62), .14, .14, 'luzc' if s > 0 else 'cromo', 9) for s in (-1, 1)]; caja(2.2, .46, .1, .14, .16, 1.9, 'cromo', 6); caja(-2.32, .5, 0, .12, .16, 1.8, 'cromo')
import copy; sana = copy.deepcopy(PIEZAS['camioneta']); caja(1.4, 1.26, .1, 1.5, .07, 1.5, 'broncoc', 4, incl=5); caja(-.1, .7, 1.22, 1.05, .9, .06, 'bronco', 28) # el capó levantado y una puerta abierta
exporta('camioneta', [objeto('camioneta', PIEZAS['camioneta'])]); PIEZAS['camioneta'] = sana; [tubo((2.16, .86, s * .62), (2.21, .86, s * .62), .15, .15, 'luzc', 9) for s in (-1, 1)]; [caja(-2.34, .8, s * .8, .04, .2, .16, 'luzr') for s in (-1, 1)]; exporta('camioneta-sana', [objeto('camioneta-sana', PIEZAS['camioneta'])])
