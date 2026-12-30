"""PROTOTYPE - NOT FOR PRODUCTION
El Ente en 3D para la vista isométrica: es el mismo cuerpo del juego (src/godot-piso7/herramientas/ente.py), dado vuelta para que mire a Tomero, con menos caras y el color en los vértices.
Escribe datos/ente.bin y ente.json (qué pose empieza dónde). La opacidad del color dice cuánta luz propia tiene.
    python herramientas/ente_iso.py"""
import gzip, json, math, os, sys
import bpy
import numpy as np
from mathutils import noise, Vector
AQUI = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(AQUI, '../../../src/godot-piso7/herramientas'))
import ente as E
PX = 26.; COL = {}; lin = lambda h: np.array([(lambda c: c / 12.92 if c <= .04045 else ((c + .055) / 1.055) ** 2.4)(int(h[i:i + 2], 16) / 255) for i in (0, 2, 4)])
_m = E.material
def material(nombre, base, oscuro=None, escala=.12, brillo=.15, luz=0., vetas=None, panza=None): m = _m(nombre, base, oscuro, escala, brillo, luz, vetas, panza); COL[m.name] = (lin(base), lin(oscuro or base), escala, luz, lin(panza) if panza else None); return m
E.material = material

def junta(caras):
    """Todo lo que hay en la escena, en una sola malla con el color por vértice y pocas caras."""
    # cada pieza por separado: las chicas (espinas, dientes, venas) quedan enteras y solo se simplifican las grandes
    ms = [o for o in list(bpy.data.objects) if o.type == 'MESH']; cu = {o: sum(len(p.vertices) - 2 for p in o.data.polygons) for o in ms}; chicas = sum(n for n in cu.values() if n <= 160); grandes = sum(cu.values()) - chicas; r = max(.03, (caras - chicas) / max(1, grandes)); print(len(ms), chicas, grandes, round(r, 3), end=' ')
    if r < 1:
        for o in ms:
            if cu[o] > 160: d = o.modifiers.new('d', 'DECIMATE'); d.ratio = max(r, 110 / cu[o])
        dg = bpy.context.evaluated_depsgraph_get()
        for o in ms:
            if cu[o] > 160: m = bpy.data.meshes.new_from_object(o.evaluated_get(dg)); o.modifiers.clear(); mt = o.data.materials[0]; o.data = m; m.materials.clear(); m.materials.append(mt)
    V, F, C = [], [], []
    for o in list(bpy.data.objects):
        if o.type != 'MESH': continue
        me = o.data; base, osc, esc, luz, panza = COL[me.materials[0].name]; q = len(V)
        for v in me.vertices:
            p = o.matrix_world @ v.co; k = min(1., max(0., (noise.noise(Vector(p) * esc * 1.6) * .5 + .5 - .4) / .25)); c = base * (1 - k) + osc * k
            if panza is not None: a = min(1., max(0., (62 - p.z) / 34)) * .8; c = c * (1 - a) + panza * a
            V.append(tuple(p)); C.append((*c, luz))
        F += [tuple(q + i for i in p.vertices) for p in me.polygons]
    me = bpy.data.meshes.new('todo'); me.from_pydata(V, [], F); me.update(); a = me.color_attributes.new('Color', 'FLOAT_COLOR', 'POINT'); a.data.foreach_set('color', np.array(C, 'f4').ravel()); o = bpy.data.objects.new('todo', me); bpy.context.scene.collection.objects.link(o)
    o.modifiers.new('t', 'TRIANGULATE'); e = o.evaluated_get(bpy.context.evaluated_depsgraph_get()); m = e.to_mesh(); nv = len(m.vertices)
    v = np.empty(nv * 3, 'f4'); m.vertices.foreach_get('co', v); v = v.reshape(-1, 3); nn = np.empty(nv * 3, 'f4'); m.vertices.foreach_get('normal', nn); nn = nn.reshape(-1, 3); c = np.empty(nv * 4, 'f4'); m.color_attributes['Color'].data.foreach_get('color', c); c = c.reshape(-1, 4)
    f = np.array([tuple(p.vertices) for p in m.polygons], 'i4'); return v, nn, c, f

D = []; IND = {}; TOTAL = 0
def suma(nombre, caras, x0=0.):
    """x0: qué x del dibujo queda en el origen. Se da vuelta en x, y también las caras."""
    global TOTAL
    v, n, c, f = junta(caras); v = np.stack([-(v[:, 0] - x0), v[:, 2], -v[:, 1]], 1) / PX; n = np.stack([-n[:, 0], n[:, 2], -n[:, 1]], 1); f = f.astype('<i4') # al espejarse, el orden queda como lo quiere Godot
    b = b''.join(a.astype('<f4').tobytes() for a in (v, n, c)) + f.tobytes(); IND[nombre] = [TOTAL, len(v), len(f)]; TOTAL += len(b); D.append(b); print(nombre, len(v), len(f), v.min(0).round(2), v.max(0).round(2), flush=True)
def hace(nombre, que, caras, x0=0.): COL.clear(); E.MATS.clear(); E.nueva(); que(); suma(nombre, caras, x0)

if __name__ == '__main__':
    c = lambda **k: (lambda: E.cuerpo(**k))
    P = {f'quieto_{i}': c(aire=a) for i, a in enumerate((0., .95, -.9))}
    P |= {f'escupe_{i}': c(aire=a, boca=b, carga=k) for i, (a, b, k) in enumerate(((-1.2, .3, -.4), (.4, .7, .2), (1., 1., .7), (.4, .5, .2)))}
    P |= {f'carga_{i}': c(carga=k, aire=a, brasa=b) for i, (k, a, b) in enumerate(((.5, .3, .2), (1., -.5, .6), (1., .6, .6)))} | {f'herido_{i}': c(dolor=d, boca=b) for i, (d, b) in enumerate(((1., .6), (.4, .2)))}
    for i in range(6): k = i / 5; P[f'muere_{i}'] = c(ojo_roto=True, dolor=.5 * (1 - k) + .25 * math.sin(i * 2), boca=.5 + .5 * abs(math.sin(i * 1.3)), cae=max(0, (k - .2) / .8) ** 1.5, brasa=k + .3)
    for n, f in P.items(): hace(n, f, 6000, 80.)
    hace('ojo', lambda: E.ojo(0, 0), 9000)
    for i, a in enumerate((.3, .7, 1.)): hace(f'parpado_{i}', lambda a=a: E.parpado(a), 1400)
    for i, a in enumerate((0., 1.)): hace(f'punta_{i}', lambda a=a: E.punta(0, a), 420)
    def seg(): piel = E.material('piel', '5a4464', '463450', .3); E.bola((0, 0, 0), 26, piel, n=8); E.bola((0, 0, -9), (22, 21, 19), E.material('abajo', '8a5a6c', '6c4658', .4), n=6); [E.bola((x, 0, -26), (5, 7, 4), E.material('v', 'b88494'), n=4) for x in (-10, 8)]; E.tubo([(18, 0, 0), (22, 0, 0)], lambda t: 19, E.material('pliegue', '281d31'), 10)
    hace('seg', seg, 160)
    os.makedirs(f'{AQUI}/../datos', exist_ok=True); open(f'{AQUI}/../datos/ente.bin', 'wb').write(gzip.compress(b''.join(D), 9)); json.dump(IND, open(f'{AQUI}/../datos/ente.json', 'w')); print(TOTAL // 1024, 'KB')
