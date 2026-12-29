"""La cordillera y la precordillera que se ven de fondo en todo el juego, modeladas en Blender con el relieve de verdad.
   python herramientas/montanas.py [lejos] [cerca] [blend]     (bpy, numpy, scipy, Pillow; MUESTRAS=8 para probar rápido)
El terreno es el de los Andes de Mendoza, del Aconcagua al Marmolejo, mirado desde el este: al sur (izquierda) el Valle de Uco con el Tupungato y el
Portillo, al norte (derecha) el Cordón del Plata y el Aconcagua. Sale de modelos/relieve/andes.png: alturas en pasos de 5 m, un punto cada 80 m, el norte
arriba (datos SRTM del USGS, de dominio público, bajados de las Terrain Tiles de Mapzen/Tilezen). Se estiran un poco para arriba, como se las recuerda.
Cycles calcula cada luz aparte, así el juego (shaders/sierra.gdshaderinc) las prende según la hora. Se guarda en gris, por la raíz:
  arte/sierra-a.png  rojo: la luna, del costado · verde: el sol que nace, de frente y bajo · azul: el sol de la mañana, ya alto y del norte · alfa: dónde hay cerro
  arte/sierra-b.png  rojo: el cielo · verde: el sol que se pone, de atrás · azul: qué tan lejos está · alfa: de qué es (hasta 127, roca; más, nieve)
Filas: la cordillera (0 a 103) y la precordillera (104 a 149)."""
import bpy, math, os, sys
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter, label, zoom
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'); N = int(os.environ.get('MUESTRAS', 64)); TMP = '/tmp/montanas'; os.makedirs(TMP, exist_ok=True)
QUE = sys.argv[1:] or ['lejos', 'cerca']
E = .1  # un píxel del juego
ANCHO = 1920
ANDES = np.asarray(Image.open(f'{D}/modelos/relieve/andes.png')).astype(np.float32) * 5

# De cada capa: qué pedazo del mapa (filas de norte a sur, columnas de oeste a este), cuántos píxeles de alto, desde qué altura (m), cuánto se estira hacia
# arriba, a cuántos km está el que mira (lo de atrás se ve más
# chico), cuánto se afinan los detalles que no entran en un píxel, cuánto se mira desde arriba (grados), y dónde empieza la nieve (m; None, no hay)
CAPAS = {
    'lejos': dict(fila=0, filas=(475, 2395), cols=(330, 1250), alto=104, base=1500, estira=2.75, ojo=70, suave=1.3, inclina=2.6, nieve=4650),
    'cerca': dict(fila=104, filas=(0, 1100), cols=(1130, 1640), alto=46, base=900, estira=2.1, ojo=400, suave=1.5, inclina=1.8, nieve=None),
}


def ruido(forma, escala, sem, octavas=4):
    r = np.random.default_rng(sem); o = np.zeros(forma, np.float32)
    for i in range(octavas):
        e = max(1.5, escala / 2 ** i); g = r.standard_normal([int(n / e) + 5 for n in forma]); o += zoom(g, e, order=3)[:forma[0], :forma[1]] / 2 ** i
    return o / o.std()


def terreno(c):
    """Las alturas en metros, [de este a oeste, de sur a norte]: la primera fila es la de más adelante."""
    h = ANDES[c['filas'][0]:c['filas'][1], c['cols'][0]:c['cols'][1]][::-1, ::-1].T
    fondo, ancho = h.shape
    if ancho != ANCHO: h = zoom(h, (1, ANCHO / ancho), order=1)
    liso = gaussian_filter(h, c['suave']); grande = gaussian_filter(h, 7)
    return liso + (liso - grande) * .35  # las quebradas y los filos, un poco más marcados


def materia(c, h):
    """De qué es cada punto: nieve (0 a 1) y tono de la roca (0 a 1)."""
    gy, gx = np.gradient(gaussian_filter(h, .8) / 80); pend = np.hypot(gx, gy); hueco = np.clip((gaussian_filter(h, 6) - h) / 160, -1, 1)
    vetas = np.sin((h + ruido(h.shape, 60, 5) * 130) / 95) * .5 + ruido(h.shape, 40, 6) * .5
    roca = np.clip(.42 + vetas * .13 + (h - h.mean()) / 9000 + np.clip(.35 - pend, 0, 1) * .3, 0, 1)
    if c['nieve'] is None: return np.zeros_like(h), roca
    cota = c['nieve'] + ruido(h.shape, 50, 7) * 55 + ruido(h.shape, 7, 8, 2) * 85 + gx * 380 - hueco * 420 + np.clip(pend - .8, 0, 1) * 900  # dura más en las quebradas y del lado sur; en lo muy parado no se junta
    return np.clip((h - cota) / 160 + .5, 0, 1), roca


def escena():
    bpy.ops.wm.read_factory_settings(use_empty=True); s = bpy.context.scene; s.render.engine = 'CYCLES'; c = s.cycles; c.samples = N; c.use_denoising = False; c.max_bounces = 3
    s.render.film_transparent = True; s.view_settings.view_transform = 'Raw'; s.render.image_settings.file_format = 'OPEN_EXR'; s.render.image_settings.color_depth = '16'; c.pixel_filter_type = 'BOX'; c.filter_width = 1
    w = bpy.data.worlds.new('w'); s.world = w; w.use_nodes = True; return s


def cerro(s, c):
    h = terreno(c); nieve, roca = materia(c, h); fondo, ancho = h.shape
    z = (h - c['base']) / 80 * c['estira'] * E / (1 + np.arange(fondo)[:, None] * .08 / c['ojo'])
    x, y = np.meshgrid((np.arange(ancho) - ancho / 2 + .5) * E, np.arange(fondo) * E); v = np.stack([x, y, z], -1).reshape(-1, 3).astype(np.float32)
    i = np.arange(fondo * ancho).reshape(fondo, ancho); q = np.stack([i[:-1, :-1], i[:-1, 1:], i[1:, 1:], i[1:, :-1]], -1).reshape(-1, 4)
    me = bpy.data.meshes.new('cerro'); me.vertices.add(len(v)); me.vertices.foreach_set('co', v.ravel()); me.loops.add(q.size); me.loops.foreach_set('vertex_index', q.ravel().astype(np.int32))
    me.polygons.add(len(q)); me.polygons.foreach_set('loop_start', np.arange(0, q.size, 4, dtype=np.int32)); me.update(calc_edges=True)
    a = me.attributes.new('de_que', 'FLOAT_COLOR', 'POINT'); a.data.foreach_set('color', np.stack([nieve, roca, np.broadcast_to(np.linspace(0, 1, fondo)[:, None], h.shape), np.ones_like(h)], -1).astype(np.float32).ravel())
    o = bpy.data.objects.new('cerro', me); s.collection.objects.link(o)
    m = bpy.data.materials.new('cerro'); m.use_nodes = True; nt = m.node_tree; nt.nodes.clear(); n = nt.nodes.new
    dif, emi, at, mez, sal = n('ShaderNodeBsdfDiffuse'), n('ShaderNodeEmission'), n('ShaderNodeAttribute'), n('ShaderNodeMixShader'), n('ShaderNodeOutputMaterial')
    dif.inputs[0].default_value = (.6, .6, .6, 1); at.attribute_name = 'de_que'; mez.name = 'modo'; mez.inputs[0].default_value = 0; L = nt.links.new
    L(at.outputs['Color'], emi.inputs[0]); L(dif.outputs[0], mez.inputs[1]); L(emi.outputs[0], mez.inputs[2]); L(mez.outputs[0], sal.inputs[0]); me.materials.append(m)
    # la cámara, sin perspectiva, mirando al oeste y apenas desde arriba; el cerro más alto queda a tres píxeles del borde
    t = math.radians(c['inclina']); arriba = v[:, 2] * math.cos(t) + v[:, 1] * math.sin(t); tope = arriba.max() + 3 * E; medio = tope - c['alto'] * E / 2
    print('alto en píxeles:', (arriba.max() - arriba.reshape(fondo, ancho)[0].min()) / E)
    k = bpy.data.cameras.new('c'); k.type = 'ORTHO'; k.ortho_scale = ANCHO * E; k.clip_end = 2000; oc = bpy.data.objects.new('c', k); s.collection.objects.link(oc)
    oc.rotation_euler = (math.pi / 2 - t, 0, 0); ade = np.array([0, math.cos(t), -math.sin(t)]); arr = np.array([0, math.sin(t), math.cos(t)]); oc.location = arr * medio - ade * 300
    s.camera = oc; s.render.resolution_x = ANCHO; s.render.resolution_y = c['alto']; return m


def sol(s, de, ancho):
    from mathutils import Vector
    l = bpy.data.lights.new('sol', 'SUN'); l.energy = 3; l.angle = math.radians(ancho); o = bpy.data.objects.new('sol', l); s.collection.objects.link(o); o.rotation_euler = Vector(de).to_track_quat('Z', 'Y').to_euler(); return o


def foto(s):
    f = f'{TMP}/{os.getpid()}.exr'; s.render.filepath = f; bpy.ops.render.render(write_still=True); im = bpy.data.images.load(f); im.colorspace_settings.name = 'Non-Color'
    a = np.array(im.pixels[:], np.float32).reshape(im.size[1], im.size[0], 4)[::-1]; bpy.data.images.remove(im); a[..., :3] /= np.maximum(a[..., 3:], .05); return a


def junta(si, hay, menos_nieve=80, menos_roca=110):
    """Sin manchas sueltas: la nieve muy chica se va y los huecos chicos se tapan. A este tamaño parecerían lunares."""
    for que, menos in ((si, menos_nieve), (~si & hay, menos_roca)):
        n, _ = label(que); si = np.where((np.bincount(n.ravel())[n] < menos) & (n > 0), ~que if menos == menos_nieve else True, si) & hay
    return si


def hojas(): return [np.array(Image.open(f).convert('RGBA')) if os.path.exists(f) else np.zeros((150, ANCHO, 4), 'u1') for f in (f'{D}/arte/sierra-a.png', f'{D}/arte/sierra-b.png')]


if __name__ == '__main__':
    A, B = hojas()
    for n, c in CAPAS.items():
        if n not in QUE: continue
        s = escena(); m = cerro(s, c); fondo = s.world.node_tree.nodes['Background']; fondo.inputs[0].default_value = (1, 1, 1, 1)
        # x: al norte; y: al oeste (hacia el fondo); z: arriba
        luces = [sol(s, q, a) for q, a in (((-.80, -.42, .42), 2), ((-.22, -1, .20), 3), ((.88, -.22, .5), 2), ((.35, 1, .28), 3))]; f = []
        for i in range(5):
            for k, l in enumerate(luces): l.hide_render = k != i
            fondo.inputs[1].default_value = float(i == 4); f.append(foto(s))
        for l in luces: l.hide_render = True
        fondo.inputs[1].default_value = 0; m.node_tree.nodes['modo'].inputs[0].default_value = 1; q = foto(s)
        if 'blend' in QUE: m.node_tree.nodes['modo'].inputs[0].default_value = 0; luces[0].hide_render = False; bpy.ops.wm.save_as_mainfile(filepath=f'{TMP}/{n}.blend', compress=True)
        hay = q[..., 3] > .5; g = lambda a: np.clip(a[..., 0] / max(1e-4, np.percentile(a[..., 0][hay], 99.5)), 0, 1) ** .5 * 255
        nieve, roca, lejos = q[..., 0], q[..., 1], q[..., 2]; de = np.where(junta(nieve > .5, hay), 128 + 127 * np.clip(nieve, 0, 1), 1 + 126 * np.clip(roca, 0, 1))
        y = c['fila']; z = slice(y, y + c['alto'])
        A[z] = (np.stack([g(f[0]), g(f[1]), g(f[2]), np.full(hay.shape, 255.)], -1) + .5) * hay[..., None]; B[z] = (np.stack([g(f[4]), g(f[3]), np.clip(lejos, 0, 1) * 255, de], -1)) * hay[..., None]
    for a in (A, B): a[:, 0] = a[:, 1]; a[:, -1] = a[:, -2]  # la orilla del modelo
    A[..., :3] = np.minimum(255, (A[..., :3].astype(int) + 4) // 8 * 8); B[..., :3] = np.minimum(255, (B[..., :3].astype(int) + 4) // 8 * 8)  # con 32 escalones no se nota y pesa la mitad
    Image.fromarray(A).save(f'{D}/arte/sierra-a.png'); Image.fromarray(B).save(f'{D}/arte/sierra-b.png')
