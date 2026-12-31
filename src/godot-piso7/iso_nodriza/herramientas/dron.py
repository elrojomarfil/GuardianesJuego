"""El dron de Cris (herramientas/invasores.py) para adentro de la nave: el mismo modelo, con el color de cada parte. El alfa del color marca lo que tiene luz propia.    python3 herramientas/dron.py"""
import os, sys
AQUI = os.path.dirname(os.path.abspath(__file__)); RAIZ = os.path.join(AQUI, '..'); sys.path[:0] = [os.path.join(RAIZ, '../herramientas'), os.path.join(RAIZ, '../iso_nave/herramientas')]
import bpy
import ente, invasores as inv, nave as N
N.RAIZ = RAIZ; ente.nueva(); inv.dron('cuelga', gira=0., mece=0.); print('MATERIALES', sorted({x.name for x in bpy.data.materials}))
N.exporta('dron', 7000, 1 / 26, 0., dict(chapa=(.42, .37, .31, 1), chapa2=(.34, .29, .24, 1), claro=(.5, .45, .38, 1), fierro=(.15, .13, .125, 1), aro=(.1, .085, .08, 1), hueco=(.05, .045, .045, 1), ambar=(1., .55, .18, .5)))
