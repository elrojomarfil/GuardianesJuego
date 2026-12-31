"""El monumento a San Martín de la plaza San Martín (bronce sobre granito de Uspallata, 1904), copiado de fotos actuales: la roca de dos cuerpos con sus placas, el caballo en dos patas y el
General señalando los Andes. El cantero es el del mapa (8 metros de radio), con su escalinata de granito negro al oeste y las cadenas entre cañones.
La roca y el bronce se funden de a formas simples (una distancia por forma, unidas con suavidad) y la malla sale de ahí. Las proporciones están medidas sobre las fotos; el alto total es estimado."""
from piezas import *
from piezas import _y
from skimage.measure import marching_cubes
from scipy.ndimage import gaussian_filter, map_coordinates
RADIO, ROCA, BRONCE, MIRA = 8.1, 6.1, 1.14, 180. # el cantero, el alto de la roca, cuánto se agranda el bronce, y para dónde va el caballo (al oeste)

def _une(a, b, k): h = np.clip(.5 + .5 * (b - a) / k, 0, 1); return b * (1 - h) + a * h - k * h * (1 - h)
def _hueso(P, a, b, ra, rb):
    """Un hueso de a hasta b, con un radio en cada punta."""
    a, b = np.array(a, float), np.array(b, float); d = b - a; t = np.clip(((P - a) @ d) / max(d @ d, 1e-9), 0, 1); return np.linalg.norm(P - a - t[..., None] * d, axis=-1) - (ra + (rb - ra) * t)
def _huevo(P, c, r): q = (P - np.array(c)) / np.array(r); l = np.linalg.norm(q, axis=-1); return (l - 1) * min(r)
def _grilla(a, b, p): e = [np.arange(u, v, p) for u, v in zip(a, b)]; return np.stack(np.meshgrid(*e, indexing='ij'), -1)
def _malla(D, a, p, caras):
    """La superficie, aligerada a esa cantidad de caras. Devuelve los triángulos, en orden contrario al reloj vistos de afuera."""
    v, f, *_ = marching_cubes(D, 0., spacing=(p, p, p)); v += np.array(a); me = bpy.data.meshes.new('m'); me.from_pydata(v.tolist(), [], f.tolist()); ob = bpy.data.objects.new('m', me); bpy.context.scene.collection.objects.link(ob)
    m = ob.modifiers.new('d', 'DECIMATE'); m.ratio = min(1., caras / len(f)); q = ob.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh(); q.calc_loop_triangles(); V = np.array([k.co[:] for k in q.vertices]); T = np.array([t.vertices[:] for t in q.loop_triangles]); bpy.data.objects.remove(ob)
    A, B_, C = V[T[:, 0]], V[T[:, 1]], V[T[:, 2]]; vol = np.einsum('ij,ij->i', A, np.cross(B_, C)).sum(); return np.stack([A, B_, C] if vol > 0 else [A, C, B_], 1)

# ---------- el bronce: x para adelante, y para arriba, z para la derecha del caballo ----------
def bronce():
    a, b, p = (-2., -.45, -1.), (3.6, 4.9, 1.), .04; P = _grilla(a, b, p); H = lambda *q: _hueso(P, *q)
    def suma(l, k): d = l[0]; [d := _une(d, o, k) for o in l[1:]]; return d
    cuerpo = suma([_huevo(P, (.02, 1.42, 0), (.62, .56, .46)), H((.1, 1.5, 0), (1.05, 1.95, 0), .47, .5), H((1.05, 1.95, 0), (1.75, 2.3, 0), .5, .45), _huevo(P, (1.95, 2.2, 0), (.42, .5, .36))], .22)
    cuello = suma([H((1.75, 2.45, 0), (1.95, 3.0, 0), .37, .27), H((1.95, 3.0, 0), (2.22, 3.38, 0), .27, .2)], .15); cabeza = suma([H((2.24, 3.36, 0), (2.5, 3.05, 0), .19, .15), H((2.5, 3.05, 0), (2.72, 2.72, 0), .15, .105)], .06)
    crin = suma([H((1.5, 2.88, 0), (1.72, 3.22, 0), .1, .12), H((1.72, 3.22, 0), (2.08, 3.6, 0), .12, .08)], .08); orejas = np.minimum(H((2.2, 3.5, .09), (2.24, 3.72, .1), .055, .02), H((2.2, 3.5, -.09), (2.24, 3.72, -.1), .055, .02)); patas = []
    for z, dx in ((.24, 0.), (-.24, .22)): patas.append(suma([H((.02, 1.3, z), (.26 + dx, .92, z * 1.1), .36, .2), H((.26 + dx, .92, z * 1.1), (-.2 + dx, .58, z), .19, .11), H((-.2 + dx, .58, z), (.0 + dx, .14, z), .095, .075), H((.0 + dx, .14, z), (.1 + dx, .0, z), .1, .13)], .07))
    for z, r, m, c in ((.22, (2.72, 2.12), (2.62, 1.5), (2.74, 1.32)), (-.22, (2.95, 1.86), (3.02, 1.2), (3.16, 1.0))): patas.append(suma([H((2.05, 2.08, z), (*r, z), .25, .115), H((*r, z), (*m, z), .1, .07), H((*m, z), (*c, z), .085, .115)], .06))
    cola = suma([H((-.42, 1.6, 0), (-.82, 1.45, 0), .12, .17), H((-.82, 1.45, 0), (-1.14, .85, 0), .17, .22), H((-1.14, .85, 0), (-1.5, .02, 0), .22, .06)], .12); D = _une(cuerpo, cuello, .2); D = _une(D, cabeza, .08); D = _une(D, crin, .05); D = np.minimum(D, orejas); [D := _une(D, q, .12) for q in patas]; D = _une(D, cola, .08)
    # el General: el sable a la izquierda, las riendas en una mano y la otra señalando
    manta = np.maximum(_une(cuerpo, cuello, .2) - .07, np.maximum(np.abs((P[..., 0] - .8) * .9 + (P[..., 1] - 2.) * .42) - .42, 1.45 - P[..., 1])); D = np.minimum(D, manta)
    j = [suma([H((.8, 2.5, 0), (.7, 2.85, 0), .27, .25), H((.7, 2.85, 0), (.64, 3.2, 0), .25, .29)], .1), H((.63, 3.42, 0), (.62, 3.5, 0), .1, .1), _huevo(P, (.66, 3.68, 0), (.17, .2, .155)), H((.66, 3.84, -.3), (.66, 3.84, .3), .07, .07), H((.64, 3.86, 0), (.64, 3.98, 0), .16, .05)]
    for s in (1, -1): j += [H((.82, 2.42, s * .2), (1.22, 2.12, s * .56), .19, .15), H((1.22, 2.12, s * .56), (.98, 1.5, s * .6), .135, .095), H((.96, 1.46, s * .6), (1.22, 1.42, s * .62), .08, .065), H((.62, 3.26, 0), (.62, 3.24, s * .34), .15, .13), H((.6, 2.5, s * .12), (.3, 2.12, s * .34), .14, .08)]
    j += [H((.62, 3.26, .36), (.72, 3.72, .46), .115, .09), H((.72, 3.72, .46), (.84, 4.24, .42), .085, .06), H((.84, 4.24, .42), (.9, 4.4, .41), .07, .055), H((.9, 4.4, .41), (.96, 4.66, .4), .034, .028), H((.62, 3.24, -.36), (.8, 2.84, -.5), .11, .09), H((.8, 2.84, -.5), (1.2, 2.78, -.16), .085, .065), H((.75, 2.35, -.52), (.02, 1.62, -.66), .045, .035)]
    G = suma(j, .045); D = np.minimum(D, G); D = np.minimum(D, H((1.2, 2.78, -.14), (2.5, 2.95, -.14), .02, .02)); return _malla(gaussian_filter(D, .7), a, p, 5200)
# ---------- la roca ----------
class Roca:
    def __init__(s):
        s.a, s.p = (-4.4, -.5, -4.2), .1; P = _grilla(s.a, (4.4, 7., 4.2), s.p); r = np.random.default_rng(1904); n = lambda t: (lambda q: q / q.std())(gaussian_filter(r.standard_normal(P.shape[:3]), t))
        def lomo(c, e, k=2.7): q = np.abs((P - np.array(c)) / np.array(e)); return ((q ** k).sum(-1) ** (1 / k) - 1) * min(e)
        D = _une(lomo((0, .95, 0), (3.5, 1.65, 3.15)), lomo((.15, 3.8, .05), (3.15, 1.9, 2.85)), .75); D = _une(D, lomo((-1.7, 3.1, .5), (1.55, 1.2, 1.5)), .3); D = _une(D, lomo((.1, 5.5, 0), (1.95, .62, 1.05)), .45); gr = np.abs(n(9)); s.D = D + n(11) * .16 + n(4) * .05 + .16 * np.exp(-(gr / .07) ** 2)
        s.D = np.where(P[..., 1] > ROCA - .05, np.maximum(s.D, P[..., 1] - ROCA), s.D); s.caras = _malla(s.D, s.a, s.p, 2600)
    def d(s, q): return float(map_coordinates(s.D, [[(q[i] - s.a[i]) / s.p] for i in range(3)], order=1, mode='nearest')[0])
    def toca(s, g, y):
        """Dónde está la superficie a esa altura mirando desde el rumbo g (0, el este; 90, el sur), y para dónde da."""
        u = np.array((math.cos(math.radians(g)), 0, math.sin(math.radians(g)))); t = 4.1
        while t > .5 and s.d(u * t + (0, y, 0)) > 0: t -= .03
        q = u * t + (0, y, 0); e = .3; n = np.array([s.d(q + e * k) - s.d(q - e * k) for k in np.eye(3)]); return q, n / np.linalg.norm(n)
def placa(R_, c, g, y, w, h, k, k2=None, marco=0.):
    """Una placa apoyada en la roca, inclinada como la roca."""
    q, n = R_.toca(g, y); n[1] *= .6; n /= np.linalg.norm(n); u = np.cross((0, 1, 0), n); u /= np.linalg.norm(u); v = np.cross(n, u)
    def tabla(w, h, z0, z1, k): p = lambda a, b, z: np.array(c) + q + u * a * w / 2 + v * b * h / 2 + n * z; cara([p(-1, -1, z1), p(1, -1, z1), p(1, 1, z1), p(-1, 1, z1)], k); [cara([p(a, b, z0), p(d, e, z0), p(d, e, z1), p(a, b, z1)], k) for a, b, d, e in ((-1, -1, 1, -1), (1, -1, 1, 1), (1, 1, -1, 1), (-1, 1, -1, -1))]
    tabla(w, h, -.3, .1, k); k2 and tabla(w - marco, h - marco, .1, .13, k2); return np.array(c) + q
def monumento(cx, cz):
    en('monumento'); c = (cx, .22, cz); R_ = Roca(); g = math.radians(MIRA); X = np.array((math.cos(g), 0, math.sin(g))); Z = np.array((-math.sin(g), 0, math.cos(g)))
    for t in R_.caras:
        if t[:, 1].max() > -.2 and np.linalg.norm(np.cross(t[1] - t[0], t[2] - t[0])) > 1e-6: cara([np.array(c) + p for p in t], 'roca')
    for t in bronce():
        P = [np.array(c) + X * (p[0] - .75) * BRONCE + Z * p[2] * BRONCE + (0, ROCA - .02 + p[1] * BRONCE, 0) for p in t]; n = np.cross(P[1] - P[0], P[2] - P[0]); n /= max(np.linalg.norm(n), 1e-9); cara(P, 'broncec' if n[1] > .62 else 'bronce' if n[1] > -.25 else 'bronceo')
    caja(cx + .05, .22 + ROCA - .3, cz, 1.9, .34, .95, 'bronceo')
    # las placas: al sur la grande, con sus laureles, la lisa y el mármol; al oeste, los escudos; al este, las de los homenajes
    p = placa(R_, c, 96, 3.55, 1.55, .8, 'bronceo', 'broncec', .3); [bola(p + (s * .78, -.1 - i * .2, .12), (.13, .16, .1), 'bronce', 3, 5) for s in (-1, 1) for i in range(3)]; bola(p + (0, .5, .06), (.5, .13, .12), 'bronceo', 3, 6); bola(p + (0, -.55, .12), (.42, .2, .1), 'bronceo', 3, 6)
    placa(R_, c, 66, 3.75, .8, .62, 'bronceo', 'bronce', .14); placa(R_, c, 104, 1.35, 1.0, .95, 'marmol', 'marmolo', .3)
    for a, y, w, h in ((78, 1.3, .32, .26), (52, 1.5, .9, .5), (30, 1.25, .75, .8), (8, 1.6, .5, .5), (18, 3.6, .7, .55), (-8, 3.9, .45, .6), (40, 3.4, .5, .4), (-30, 1.4, .8, .6), (180, 1.4, 1.1, .75), (160, 1.7, .8, .7), (205, 1.4, .5, .6), (172, 3.6, .6, .45), (192, 3.9, .5, .6), (215, 3.6, .7, .5), (150, 3.6, .6, .7), (128, 1.4, .5, .35)): placa(R_, c, a, y, w, h, 'bronceo', 'bronce', .12)
    # el cantero: el borde de granito negro, los tres escalones del oeste y las cadenas
    en('fijo'); n = 60; q = lambda r, a, y: (cx + math.cos(a) * r, y, cz + math.sin(a) * r); escalera = lambda a: abs((math.degrees(a) - 180 + 180) % 360 - 180) < 34
    for i in range(n):
        a, b = i / n * math.tau, (i + 1) / n * math.tau
        for r0, r1, y in [(RADIO - .55, RADIO, .42)] if not escalera((a + b) / 2) else [(RADIO - .8, RADIO, .2), (RADIO - 1.6, RADIO - .8, .4), (RADIO - 3.4, RADIO - 1.6, .6)]: cara([q(r1, b, y), q(r1, a, y), q(r0, a, y), q(r0, b, y)], 'granegroc'); cara([q(r1, b, 0), q(r1, a, 0), q(r1, a, y), q(r1, b, y)], 'granegro'); cara([q(r0, a, 0), q(r0, b, 0), q(r0, b, y), q(r0, a, y)], 'granegro')
    A = [math.radians(g) for g in np.linspace(-140, 140, 10)]
    for i, a in enumerate(A):
        x, _, z = q(RADIO - .28, a, 0); tubo((x, .4, z), (x, 1.32, z), .12, .1, 'granegro', 8); tubo((x, 1.32, z), (x, 1.42, z), .13, .06, 'fierro', 8)
        if i + 1 < len(A):
            b = A[i + 1]; ant = None
            for k in range(11): t = k / 10; w = a + (b - a) * t; o = np.array(q(RADIO - .28, w, 1.22 - .62 * (1 - (2 * t - 1) ** 2))); ant is not None and tubo(ant, o, .045, .045, 'granegro', 4, tapas=False); ant = o
    choca(cx + .1, cz, 5.4, 4.9); redondo(cx, cz, RADIO, .6)
if __name__ == '__main__':
    # python herramientas/monumento.py foto.png: lo muestra de costado, de frente y como se ve en el juego
    bpy.ops.wm.read_factory_settings(use_empty=True); monumento(0, 0); L = [q for l in PIEZAS.values() for q in l]; ob = objeto('m', L); S = bpy.context.scene; im = Image.open(f'{RAIZ}/arte/lisos.png'); K = list(COLORES)
    for m in ob.data.materials:
        m.use_nodes = True; t = m.node_tree.nodes.new('ShaderNodeTexImage'); t.image = bpy.data.images.load(f'{RAIZ}/arte/{m.name}.png'); t.interpolation = 'Closest'; b = next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'); m.node_tree.links.new(t.outputs[0], b.inputs['Base Color']); b.inputs['Roughness'].default_value = .8
    s = bpy.data.objects.new('s', bpy.data.lights.new('s', 'SUN')); s.data.energy = 3.4; s.rotation_euler = (.8, .1, .6); S.collection.objects.link(s); w = bpy.data.worlds.new('w'); w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (.5, .6, .75, 1); S.world = w
    from mathutils import Vector
    c = bpy.data.objects.new('c', bpy.data.cameras.new('c')); S.collection.objects.link(c); S.camera = c; S.render.engine = 'CYCLES'; S.cycles.samples = 12; S.render.resolution_x = S.render.resolution_y = 700; S.view_settings.view_transform = 'Standard'; o = Image.new('RGB', (2100, 700))
    for i, (p, f) in enumerate((((-2, -26, 2.5), 45), ((-24, -12, 2.5), 45), ((22, -22, 30), 60))): c.location = p; c.rotation_euler = (Vector((0, 0, 4.6)) - c.location).to_track_quat('-Z', 'Y').to_euler(); c.data.lens = f; S.render.filepath = f'/tmp/mon{i}.png'; bpy.ops.render.render(write_still=True); o.paste(Image.open(f'/tmp/mon{i}.png').convert('RGB'), (i * 700, 0))
    o.save(sys.argv[1]); print(len(L), 'caras')
