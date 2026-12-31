"""La camioneta de la misión: una doble cabina de fines de los 90, sin marca (pedido de Cris: "tipo una Hilux doble cabina mod '97"). Usa el taller de los autos del juego.
Deja modelos/hilux.glb: `carroceria`, `rueda` (una sola, en el origen; el juego la pone cuatro veces) y `nieve` (la que lleva encima). La trompa mira a +x y el origen es el medio, en el piso.
    python herramientas/hilux.py [giro ...]     con giros, además la retrata en /tmp/hilux-<giro>.png"""
import os, sys
AQUI = os.path.dirname(os.path.abspath(__file__)); RAIZ = os.path.join(AQUI, '..'); sys.path[:0] = [os.path.join(RAIZ, '../herramientas/autos3d')]
import bpy
import taller
from fichas import *

LARGO, EJES, RADIO = 4.85, (1.13, 3.98), .375
def hilux():
    f = ficha(LARGO, .845, [(.10, .58), (.02, .64, .04), (.0, .90, .04), (.02, 1.13, .02), (1.44, 1.13, .02), (1.52, 1.17, .03), (1.60, 1.70, .06), (1.80, 1.79, .12), (2.45, 1.815, .4), (2.86, 1.765, .16), (3.44, 1.27, .08), (4.40, 1.165, .4), (4.68, 1.10, .07), (4.74, .92, .04), (4.76, .72, .05), (4.68, .50, .05), (4.50, .44)],
        [(0, 1.09), (1.44, 1.095), (1.62, 1.13), (3.0, 1.12), (3.5, 1.09), (4.4, 1.01), (4.85, .95)], EJES, RADIO, (170, 34, 30), piso=[(0, .62), (.3, .55), (1.4, .49), (4.85, .49)], ancho=[(0, .77), (.05, .79), (.3, .805), (4.2, .805), (4.55, .79), (4.70, .75), (4.85, .66)], guardabarro=(.055, .055), boca=(1.17, 1.17),
        comba=[(0, 0), (1.5, 0), (2.2, .015), (3.0, .04), (3.5, .09), (4.85, .11)], lean=.23, corona=[(0, .005), (1.44, .005), (1.8, .035), (3.4, .025), (4.85, .03)], radio=[(0, .03), (1.44, .03), (1.8, .07), (4.85, .05)], hondo=1.2, hondo_atras=.3, zretro=1.60, pliegues=((.93, .035, .007), (.66, .05, .007)))
    def arma(c):
        material('plata', (150, 154, 160), 0, .3); material('nieve', (236, 242, 250), 0, 1)
        v = [poligono([(1.76, 1.17), (1.79, 1.68, .05), (2.24, 1.70, .04), (2.24, 1.165)], .04), poligono([(2.33, 1.165), (2.33, 1.70, .04), (2.76, 1.68, .09), (3.20, 1.29, .05), (3.22, 1.155, .03)], .03)]
        # la caja, abierta: se ve el piso y las paredes
        agujerea(c.o, [(.09, -.70), (1.40, -.70), (1.40, .70), (.09, .70)], 'z', 1.0, 1.4); x0, x1, w, z = .07, 1.42, .72, .66
        for q, t, n in (((.75, 0, z), (1.36, 1.46, .03), 'piso'), ((x0, 0, .89), (.03, 1.46, .47), 'cola'), ((x1, 0, .89), (.03, 1.46, .47), 'cabeza'), ((.75, w, .89), (1.36, .03, .47), 'izq'), ((.75, -w, .89), (1.36, .03, .47), 'der')): caja('caja-' + n, q, t, 'plastico' if n == 'piso' else 'chapa', 0, parte='caja-' + n)
        for g in (1, -1): caja('pasarrueda-caja', (EJES[0], g * .60, .78), (.80, .22, .22), 'plastico', .04, parte=f'prc{g}'); tubo('canto-caja', [(.05, g * .745, 1.14), (1.43, g * .745, 1.14)], .022, 'negro', 6, f'canto{g}')
        [caja('nervio-piso', (.75, y, z + .018), (1.30, .05, .012), 'negro', 0, parte=f'np{y}') for y in (-.5, -.25, 0, .25, .5)]
        vidrios(c, v, [(.70, 1.29), (.58, 1.71)], [(.58, 1.27), (.53, 1.66)], (1.64, 3.36, .54)); interior(c, 2.62, 1.88, .50)
        puertas(c, [[(3.33, 1.10), (3.35, .80, .1), (3.28, .54, .06), (2.29, .52)], [(2.28, .52), (2.28, 1.72)], [(2.29, .52), (1.74, .54, .1), (1.64, .82, .1), (1.67, 1.70)]], [(2.42, 1.02), (1.80, 1.02)], manija='negro', largo=.15); c.linea('corte-caja', [(1.50, .52), (1.50, 1.12)], 'l', .022); P = poligono([(1.20, .97), (1.38, .97), (1.38, 1.07), (1.20, 1.07)], .02) if 0 else None
        capo(c, [(3.52, .68), (4.4, .66, .1), (4.66, .60, .06), (4.68, 0)]); [c.linea('nervio', [(3.60, y), (4.6, y - .06)], 't', .014) for y in (.40,)]
        # el frente: parrilla de barras y dos faros rectangulares, con el giro en la esquina
        rejilla(c, [(-.42, 1.045), (.42, 1.045), (.42, .845), (-.42, .845)], 'f', 3, 'plata', r=.015, grueso=.022, marco='cromo'); caja('emblema', c.apoya([(0, .945)], 'f', .02)[0], (.02, .12, .075), 'cromo', .01)
        for g in (1, -1):
            p = c.apoya([(g * .57, .945)], 'f', .012)[0]; caja('faro', p, (.05, .25, .165), 'faro', .015, parte=f'faro{g}'); caja('marco-faro', p - (.012, 0, 0), (.05, .28, .195), 'cromo', .012, parte=f'mfaro{g}')
        c.parche('giro', poligono([(4.44, .87), (4.60, .87), (4.60, 1.02), (4.44, 1.02)], .015), 'l', 'giro', .008, .02)
        c.faja('paragolpes', .66, .20, .08, 'plata', 4.42, False, .02, .3); c.faja('bajo-paragolpes', .52, .07, .05, 'negro', 4.42, False, .0, .3); [ojo_buey(c, g * .52, .66, 'f', .05) for g in ()]; p = c.apoya([(0, .66)], 'f', .115)[0]; caja('patente', p, (.012, .40, .12), 'patente', .004); caja('numeros', p + (.007, 0, 0), (.004, .3, .03), 'plastico', 0)
        # la defensa y los dos faros de niebla
        tubo('defensa', redondea3([(4.86, -.36, .60), (4.94, -.36, 1.08), (4.94, .36, 1.08), (4.86, .36, .60)], .12), .03, 'negro', 10); tubo('defensa2', [(4.94, -.36, .84), (4.94, .36, .84)], .022, 'negro', 8)
        for g in (1, -1): a = np.linspace(0, math.tau, 20, False); tubo('aux', [(4.92, g * .20, .95), (4.99, g * .20, .95)], .088, 'negro', 16, f'aux{g}'); bola('auxl', (4.985, g * .20, .95), (.02, .078, .078), 'faro', f'auxl{g}', 10)
        # atrás
        c.faja('paragolpes-a', .60, .13, .07, 'plata', .28, True, .04); patente(c, 0, .76, 'a'); c.linea('porton', redondea([(-.66, 1.12), (-.66, .70, .03), (.66, .70, .03), (.66, 1.12)], 5), 'a', espejo=False); caja('manija-porton', c.apoya([(0, 1.00)], 'a', .012)[0], (.03, .22, .06), 'negro', .01)
        farol(c, corre(.10, [(-.03, 1.08), (.12, 1.08), (.12, .74), (-.03, .74)]), 2.55, giro=corre(.10, [(-.02, .93), (.11, .93), (.11, .86), (-.02, .86)]))
        # la franja gris de abajo y los guardabarros negros
        c.linea('franja', [(1.56, .62), (3.44, .62)], 'l', .15, 'plata', .004); c.linea('filete', [(1.56, .725), (3.44, .725)], 'l', .018, 'negro', .006); c.linea('franja2', [(.06, .70), (.56, .70)], 'l', .10, 'plata', .004)
        for e in EJES:
            t = np.linspace(-.18, math.pi + .18, 26); r = RADIO * 1.17 + .035; c.linea('arco', [(e + math.cos(a) * r, RADIO + .015 + math.sin(a) * r) for a in t], 'l', .075, 'negro', .02)
            for g in (1, -1): caja('barrero', (e - .47, g * .74, .42), (.02, .22, .28), 'negro', .004, parte=f'barrero{e}{g}')
        for g in (1, -1):
            tubo('estribo', [(1.62, g * .83, .42), (3.40, g * .83, .42)], .042, 'negro', 10, f'estribo{g}'); [tubo('pata-estribo', [(x, g * .83, .42), (x, g * .60, .54)], .022, 'negro', 6, f'pe{x}{g}') for x in (1.85, 2.5, 3.15)]
            tubo('barra-v', redondea3([(1.36, g * .63, 1.13), (1.34, g * .62, 1.62), (1.32, g * .48, 1.84), (1.32, 0, 1.85)], .1), .034, 'negro', 10, f'barrav{g}'); tubo('barra-v2', [(.78, g * .69, 1.15), (1.33, g * .60, 1.66)], .028, 'negro', 8, f'barraw{g}')
        tubo('gancho', [(.0, 0, .52), (-.12, 0, .52), (-.12, 0, .58)], .025, 'negro', 6)
        espejo(c, 3.16, 1.17, 'negro', t=(.10, .17, .19)); limpia(c, 3.42, 1.32); antena(c, 3.40, 1.26, .9, .70); ruedas(c, 'tacos', .25, -.035)
    return f, arma

def nieve(c):
    """La que se fue juntando en el techo, el capó y los bordes de la caja: un manto sobre la chapa, con el borde comido."""
    az = np.random.default_rng(7); R = az.uniform(-1, 1, (60, 60))
    def manto(x0, x1, w, alto, n=26, m=18):
        V = []; F = []
        for i in range(n + 1):
            for k in range(m + 1):
                u, t = i / n, k / m; x = x0 + (x1 - x0) * u + .05 * R[k % 60, 3]; y = (-1 + 2 * t) * w + .05 * R[i % 60, 9]; p = c.apoya([(x, y)], 't', 0)[0]; b = min(u, 1 - u, t, 1 - t) * 7; V.append((p[0], p[1], p[2] - .012 + alto * min(1, b) ** .5 * (1 + .25 * R[i % 60, k % 60])))
        for i in range(n):
            for k in range(m): a = i * (m + 1) + k; F.append((a, a + m + 1, a + m + 2, a + 1))
        return objeto('nieve', V, F, 'nieve', True, 'nieve')
    manto(1.80, 2.78, .52, .075); manto(3.58, 4.52, .60, .035)

def exporta():
    dg = bpy.context.evaluated_depsgraph_get(); G = {'carroceria': [], 'rueda': [], 'nieve': []}
    for o in list(bpy.data.objects):
        if o.type != 'MESH': continue
        p = o.get('parte', o.name)
        if p.startswith('rueda'):
            if p.startswith(f'rueda{EJES[1]:.1f}1'): G['rueda'].append(o)
        else: G['nieve' if p == 'nieve' else 'carroceria'].append(o)
    junta = {}
    for g, l in G.items():
        V, F, C = [], [], []
        for o in l:
            me = o.evaluated_get(dg).to_mesh(); q = len(V); M = np.array(o.matrix_world); v = np.array([tuple(x.co) for x in me.vertices]).reshape(-1, 3); V.extend((v @ M[:3, :3].T + M[:3, 3]).tolist())
            for p in me.polygons: m = me.materials[p.material_index]; F.append([q + i for i in p.vertices]); C.append((*tuple(m.diffuse_color)[:3], {'faro': .5, 'stop': .25, 'vidrio': .8}.get(m.name.split('.')[0], 1.))) # el alfa dice qué es: faro, stop, vidrio, chapa
        junta[g] = (np.array(V), F, C)
    bpy.ops.wm.read_factory_settings(use_empty=True); mat = bpy.data.materials.new('auto')
    for g, (V, F, C) in junta.items():
        if g == 'rueda': V -= ((V[:, 0].min() + V[:, 0].max()) / 2, (V[:, 1].min() + V[:, 1].max()) / 2, (V[:, 2].min() + V[:, 2].max()) / 2)
        else: V -= (LARGO / 2, 0, 0)
        me = bpy.data.meshes.new(g); me.from_pydata(V.tolist(), [], F); me.update(); col = me.color_attributes.new('Color', 'FLOAT_COLOR', 'CORNER'); c = np.ones((len(me.loops), 4), 'f4')
        for p in me.polygons: c[p.loop_start:p.loop_start + p.loop_total] = C[p.index]
        col.data.foreach_set('color', c.ravel()); o = bpy.data.objects.new(g, me); bpy.context.scene.collection.objects.link(o); bpy.ops.object.select_all(action='DESELECT'); bpy.context.view_layer.objects.active = o; o.select_set(True); me.materials.append(mat)
        caras = {'carroceria': 24000, 'rueda': 2200, 'nieve': 1500}[g]; d = o.modifiers.new('d', 'DECIMATE'); d.ratio = min(1, caras / max(1, sum(len(f) - 2 for f in F))); bpy.ops.object.modifier_apply(modifier='d'); bpy.ops.object.shade_smooth_by_angle(angle=math.radians(32)); print(g, 'mide', (V.max(0) - V.min(0)).round(2), len(o.data.polygons), 'caras')
    bpy.ops.object.select_all(action='SELECT'); ruta = f'{RAIZ}/modelos/hilux.glb'; bpy.ops.export_scene.gltf(filepath=ruta, export_format='GLB', use_selection=True, export_yup=True, export_animations=False, export_vertex_color='ACTIVE', export_image_format='NONE'); print(ruta, os.path.getsize(ruta) // 1024, 'KB')

if __name__ == '__main__':
    bpy.ops.wm.read_factory_settings(use_empty=True); f, pone = hilux(); taller.basicos(f['color']); c = taller.Carroceria(f); pone(c)
    if sys.argv[1:]:
        import retrato
        E = retrato.Escena(c); [retrato.foto(E, float(g), 22).save(f'/tmp/hilux-{g}.png') for g in sys.argv[1:]]
    nieve(c); exporta()
