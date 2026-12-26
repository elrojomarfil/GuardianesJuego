"""Arma los vehículos en Blender y los retrata.   python hace.py carpeta nombre [giro ...]"""
import os, sys, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
from PIL.PngImagePlugin import PngInfo
import taller, retrato
from fichas import TODOS


def arma(nombre):
    """Deja la escena con ese vehículo solo."""
    bpy.ops.wm.read_factory_settings(use_empty=True); f, pone = TODOS[nombre](); taller.basicos(f['color']); c = taller.Carroceria(f); pone(c); return c


if __name__ == '__main__':
    sale, nombre = sys.argv[1:3]; giros = [float(g) for g in sys.argv[3:]] or [38]; t = time.time(); c = arma(nombre); print('armado', round(time.time() - t, 1), flush=True)
    E = retrato.Escena(c); print('triángulos', len(E.F))
    for g in giros: # el centro del auto va anotado en la imagen, para encimar los giros
        im = retrato.foto(E, g); q = PngInfo(); q.add_text('centro', '%d %d' % im.info['centro']); im.save(f'{sale}/{nombre}-{g:.0f}.png', pnginfo=q)
    if os.environ.get('GUARDA'): bpy.ops.wm.save_as_mainfile(filepath=f"{os.environ['GUARDA']}/{nombre}.blend", compress=True)
    print('listo', round(time.time() - t, 1))
