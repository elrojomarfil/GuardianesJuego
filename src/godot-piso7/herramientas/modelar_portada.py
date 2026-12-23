"""La portada: la torre del edificio Gómez, la Ciudad de noche y la ventana de Josefa, con la luz de la luna, de los faroles y del velador.
Lee modelos/baseportada.* (herramientas/exportar_portada.js); escribe datos/portada.malla.bin, portada.grupos.json, arte/atlas-portada.png y arte/luz-portada.png.
   MUESTRAS=64 python herramientas/modelar_portada.py"""
import json, os
import bpy
import numpy as np
from comun import *
import horno
from PIL import Image
MUESTRAS = int(os.environ.get('MUESTRAS', 64)); LW, LH = 2048, 1024; VX, VZ = 0, 40
base = np.fromfile(f'{D}/modelos/baseportada.malla.bin', '<f4').reshape(-1, 6, 12); INFO = json.load(open(f'{D}/modelos/baseportada.grupos.json')); a = Image.open(f'{D}/modelos/baseportada.atlas.png').convert('RGBA'); LADO = a.width
a = a.crop((0, 0, LADO, (int(np.nonzero(np.array(a)[..., 3].any(1))[0].max()) + 5) // 4 * 4 + 4)); a.save(f'{D}/arte/atlas-portada.png'); cuadrado = Image.new('RGBA', (LADO, LADO)); cuadrado.paste(a, (0, 0)); cuadrado.save('/tmp/atlas-portada.png')
quads = [(g['tipo'], q) for g in INFO['grupos'] for q in base[g['i'] // 6:(g['i'] + g['n']) // 6]]; brilla = lambda q: q[0, 8] >= .9 and q[0, 10] < .5
fijos = [(t, q) for t, q in quads if t in ('ciudad', 'torre', 'ventana')]
def de(k, p):
    t = fijos[k][0]; z = p[:, 2].min()
    if t == 'torre': return .8
    if t == 'ventana': return .6
    if np.ptp(p[:, 0]) > 1500: return .035 # la llanura
    return .2 if z < 900 else .13 if z < 1300 else .08 if z < 2000 else .03
Q = [q for _, q in fijos]; uv = horno.reparte(Q, de, LW, LH); im = bpy.data.images.load('/tmp/atlas-portada.png'); mapa = bpy.data.images.new('luz', LW, LH, float_buffer=True); mat = horno.material(im, mapa)
# los faroles de la calle, de sus lamparitas; y los que alumbran la torre desde abajo
farol = [horno.foco(B(q[:, 0].mean(), q[:, 1].mean(), q[:, 2].mean() - 3), 9e4) for t, q in fijos if t == 'ciudad' and 1.2 < q[0, 8] and q[0, 10] < .5 and q[:, 2].min() < 2000]; print('faroles', len(farol), flush=True)
farol += [horno.foco(B(x, 262, z), 1.5e5) for x, z in ((-44, -78), (46, -84))]
partes = []
for n, si, luna, focos in (('afuera', ('ciudad', 'torre'), (-60, 48, 40), farol), ('ventana', ('ventana',), (-60, 60, 60), [horno.foco(B(VX + 45, 136, VZ + 38), 1.1e5, 3), horno.foco(B(VX + 30, 96, VZ + 60), 3e4, 3)])):
    k = [i for i, (t, _) in enumerate(fijos) if t in si]; partes.append((horno.malla(n, [Q[i] for i in k], uv[k], mat, LADO, LW, LH), luna, focos))
bpy.ops.wm.save_as_mainfile(filepath=f'{D}/modelos/portada.blend', compress=True)
r = horno.hornea(partes, mapa, LW, LH, MUESTRAS); [print(n, x.mean().round(3), np.percentile(x, 99).round(3)) for n, x in zip(('luna', 'faroles', 'rebote', 'rincones'), r)]; horno.guarda(f'{D}/arte/luz-portada.png', *r)
sale, gr, i = [], [], 0
def suma(qs, u, tipo):
    global i
    q = np.stack(qs).reshape(-1, 12); l = np.tile([0, 0, 0, -1.] if u is not None else [.55, 0, 0, 1.], (len(q), 1)); sale.append(np.concatenate([q, (u if u is not None else np.zeros((len(q), 2))).reshape(-1, 2), l], 1).astype('<f4')); gr.append({'i': i, 'n': len(q), 'hx': 0, 'hz': 0, 'hy': 0, 'vel': 5, 'tipo': tipo}); i += len(q)
for t in ('ciudad', 'torre', 'ventana'): k = [n for n, (a, _) in enumerate(fijos) if a == t]; suma([Q[n] for n in k], uv[k], t)
for t in sorted({t for t, _ in quads} - {'ciudad', 'torre', 'ventana'}): suma([q for a, q in quads if a == t], None, t)
np.concatenate(sale).tofile(f'{D}/datos/portada.malla.bin'); json.dump({'ancho': 18, 'luz': [LW, LH], 'grupos': gr}, open(f'{D}/datos/portada.grupos.json', 'w')); print('triángulos', i // 3, [g['tipo'] for g in gr])
