"""Los autos y los micros de la calle: los trece autos y los cuatro micros de la lámina que mandó Cris, sin marcas. Los modelos completos están en autos3d/;
calco.py saca de cada uno un casco de pocas caras y su dibujo de cada lado, a un píxel por medida del juego (26,5 por metro: un sedán mide unos 117 y una
persona 45). Acá se ponen en su lugar, con el color, las ruedas, los espejos, el portaequipaje y los golpes.
   auto(x, z, color, modelo='cronos', giro=0.)     la trompa va a la derecha; giro: mirándolo desde arriba (math.pi: a la izquierda)
   python herramientas/autos.py /tmp/autos.png [giro]  la lámina con todos, para mirarlos"""
import math, os
import numpy as np
from formas import *
from formas import _g
from PIL import Image as _Im

CROMO, NEGRO, GOMA, PPM = (190, 194, 200), (34, 35, 40), (27, 27, 31), 26.5
_leidos = {}


def _lee(n):
    """El calco de un modelo. V: el casco (sección, vuelta, xyz en metros); d, i, f, a, t: el dibujo de cada lado; chapa: cuánta y en qué tono."""
    if n not in _leidos: _leidos[n] = dict(np.load(f'{os.path.dirname(os.path.abspath(__file__))}/autos3d/calcos/{n}.npz'))
    return _leidos[n]


# lo que va suelto, en metros. espejo: (a lo largo, altura, color o None si es de la chapa); antena: (a lo largo, altura, cuánto se echa atrás)
SUELTO = {
    'fitito': dict(espejo=(2.06, .97, CROMO)), 'ciento': dict(espejo=(2.30, .98, NEGRO), porta=(.85, 1.90, .52, 1.44)), 'doce': dict(espejo=(2.86, 1.0, CROMO), porta=(1.55, 2.62, .56, 1.53)), 'toro': dict(espejo=(2.94, 1.02, CROMO), antena=(3.42, .92, -.02, .62)),
    'cronos': dict(espejo=(3.02, 1.0, None), antena=(1.75, 1.49, .2, 0)), 'corola': dict(espejo=(3.14, 1.0, None)), 'bora': dict(espejo=(2.76, .99, None), antena=(1.70, 1.44, .2, 0)), 'clasico': dict(espejo=(2.62, .96, None)), 'dos07': dict(espejo=(2.38, .98, NEGRO), antena=(.80, 1.45, .2, 0), aleron=1.40),
    'argo': dict(espejo=(2.54, 1.0, None), antena=(.85, 1.48, .2, 0), aleron=1.44), 'furgon': dict(espejo=(2.62, 1.07, None), antena=(2.14, 1.76, .2, 0), barras=((.22, 1.02), (1.18, 1.98))), 'etio': dict(espejo=(2.34, 1.0, None), antena=(1.76, 1.47, .25, 0), aleron=1.46), 'chata': dict(espejo=(3.42, 1.22, None))}
MODELOS = list(SUELTO)
MICROS = {'rojo': (178, 40, 36), 'electrico': (178, 40, 36), 'verde': (178, 40, 36), 'amarillo': (216, 176, 44)}


def _dibujo(n, v, k, roto, sucio):
    """El dibujo de un lado, del color k, con la tierra de abajo y los golpes."""
    M = _lee(n); X = M[v].astype(float); c = np.clip(X[..., :3] + np.array(k, float) * X[..., 3:4] / 128, 0, 255); h, w = c.shape[:2]; vid = X[..., 5] > 128
    if v in 'difa' and sucio: # la tierra sube desde el piso, despareja
        y = (h - np.arange(h))[:, None] - .5; a = np.arange(w)[None]; q = sucio * (1.15 - (y - 5) / (6 + 2.5 * np.sin(a * .21))); q = np.where(R.random((h, w)) < q, .55, 0) * ~vid; c = c * (1 - q[..., None]) + np.array((104, 88, 70)) * q[..., None]
    def p(r, d):
        d._image.paste(_Im.fromarray(np.dstack([c, X[..., 4]]).astype('u1'), 'RGBA'))
        if not roto: return
        ys, xs = np.where(vid & (np.arange(w)[None] > w * .5)) if v == 't' else np.where(vid)
        if len(xs) and v in 'tdf': # el vidrio astillado
            x, y = (float(np.median(xs)), float(np.median(ys))) if v != 'd' else (float(np.percentile(xs, 78)), float(np.median(ys)))
            for q in (.4, 1.5, 2.8, 3.9, 5.3): d.line([(x, y), (x + math.cos(q) * 9, y + math.sin(q) * 6)], fill=(176, 192, 200))
        if v == 'd': [d.line([(a, y), (a - g, y + azar(-2, 2))], fill=elige([osc(k, .5), osc(k, 1.45), (122, 120, 118)])) for a, y, g in ((azar(w * .25, w - 4), azar(h * .52, h - 11), azar(4, 13)) for _ in range(7))]
        if v == 'f': [d.line([(azar(6, w - 6), azar(h * .5, h - 9)), (azar(6, w - 6), azar(h * .5, h - 9))], fill=elige([osc(k, .5), (24, 24, 28), osc(k, 1.4)])) for _ in range(6)]
        if v in 'df': im = np.array(d._image); im[..., 3] = X[..., 4]; d._image.paste(_Im.fromarray(im, 'RGBA'))
    return tex(w, h, p, .02)


class _Lugar:
    """Pone las piezas de un auto en la calle: (largo desde la cola, altura, ancho) a medidas del juego."""
    def __init__(s, x, z, L, giro, m): s.x, s.z, s.L, s.c, s.s, s.m = x, z, L, math.cos(giro), math.sin(giro), m
    def en(s, a, h, b): a -= s.L / 2; return (s.x + a * s.c - b * s.s, G - h, s.z + a * s.s + b * s.c)
    def chapa(s, P, T, uv, hacia, m=None):
        """Un cuadrilátero P (a, h, b) por arriba-izquierda, arriba-derecha, abajo-izquierda, abajo-derecha. uv: en píxeles del dibujo. hacia: para qué lado mira."""
        p = np.array(P, float); n = np.cross(p[1] - p[2], p[3] - p[0]); g = np.linalg.norm(n)
        if g < .2: return
        n = n / g; n = -n if n @ np.array(hacia, float) < 0 else n; N = (n[0] * s.c - n[2] * s.s, -n[1], n[0] * s.s + n[2] * s.c)
        q = [[*s.en(*v), T[0] + min(max(u, .02), T[2] - .02), T[1] + min(max(w, .02), T[3] - .02), *N, *(m or s.m)] for v, (u, w) in zip(p, uv)]; a, b, c, d = q
        GRUPOS.setdefault(_g[0], []).append(np.array([a, b, c, b, d, c], 'f'))
    def color(s, P, k, hacia, m=None): e = 6.; s.chapa(P, liso(k), ((0, 0), (e, 0), (0, e), (e, e)), hacia, m)
    def bloque(s, a0, a1, h0, h1, b0, b1, k, m=None):
        for b, n in ((b0, -1), (b1, 1)): s.color(((a0, h1, b), (a1, h1, b), (a0, h0, b), (a1, h0, b)), k, (0, 0, n), m)
        for a, n in ((a0, -1), (a1, 1)): s.color(((a, h1, b0), (a, h1, b1), (a, h0, b0), (a, h0, b1)), osc(k, .85), (n, 0, 0), m)
        s.color(((a0, h1, b1), (a1, h1, b1), (a0, h1, b0), (a1, h1, b0)), osc(k, 1.12), (0, 1, 0), m)
    def cano(s, p, q, g, k): tubo(s.en(*p), s.en(*q), g, k)
    def ruedas(s, ejes, R_, W, T, lejos, chata=()):
        for i, e in enumerate(ejes):
            y = R_ - (2.5 if i in chata else 0); D = 2 * R_
            for b in (-1, 1):
                f = b * W[i]; s.chapa(((e - R_, y + R_, f), (e + R_, y + R_, f), (e - R_, y - R_, f), (e + R_, y - R_, f)), T, ((0, 0), (T[2], 0), (0, T[3]), (T[2], T[3])), (0, 0, b), (0, .1, 1, .15))
                if lejos: # de lejos alcanza con lo que se ve de atrás y de adelante
                    for u in (-1, 1): S_ = e + u * R_ * .8; s.color(((S_, y + R_ * .7, f), (S_, y + R_ * .7, f - b * 6), (S_, y - R_, f), (S_, y - R_, f - b * 6)), GOMA, (u, 0, 0), (0, 0, 1, 0))
                    continue
                n = 12; P = lambda j, w: (e + math.cos(j / n * math.tau) * R_ * .98, y + math.sin(j / n * math.tau) * R_ * .98, w)
                for j in range(n): t = (j + .5) / n * math.tau; s.color((P(j, f), P(j + 1, f), P(j, f - b * 6), P(j + 1, f - b * 6)), GOMA if j % 2 else (46, 46, 52), (math.cos(t), math.sin(t), 0), (0, 0, 1, 0))


def _casco(S, n, k, roto, sucio, lejos, m):
    """La chapa con su dibujo: cada cara toma el del lado hacia el que mira."""
    M = _lee(n); s_ = '_lejos' if lejos else ''; V, N = M['V' + s_].astype(float), M['N' + s_].astype(float); H, L = float(M['H']), float(M['L']); caja_ = n == 'chata'
    T = lambda v: una(('auto', n, v, tuple(k), roto and round(S.x)), lambda: _dibujo(n, v, k, roto, sucio)); g = GRUPOS.setdefault(_g[0], []); nb = M['f'].shape[1] / 2
    for i in range(len(V) - 1):
        for j in range(V.shape[1] - 1):
            q, o = V[[i, i, i + 1, i + 1], [j, j + 1, j, j + 1]], N[[i, i, i + 1, i + 1], [j, j + 1, j, j + 1]]; c = np.cross(q[3] - q[0], q[2] - q[1]); a = np.linalg.norm(c)
            if a < 2e-4: continue
            c = c / a; c = -c if c @ o.sum(0) < 0 else c
            if c[2] < -.7: continue
            v = ('d' if c[1] < 0 or 'i' not in M else 'i') if abs(c[1]) > .55 else 't' if c[2] > .5 else 'f' if c[0] > 0 else 'a'
            if caja_ and v == 't' and q[:, 0].max() < 1.60 and np.abs(q[:, 1]).max() < .87: continue
            t = T(v); z = (H + .5 / PPM - q[:, 2]) * PPM; u, w = (q[:, 0] * PPM, z) if v in 'di' else (q[:, 0] * PPM, np.abs(q[:, 1]) * PPM) if v == 't' else (q[:, 1] * PPM + nb, z)
            o = np.where((o @ c)[:, None] < .3, c, o); f = [[*S.en(p[0] * PPM, p[2] * PPM, p[1] * PPM), t[0] + min(max(b, .05), t[2] - .05), t[1] + min(max(d, .05), t[3] - .05), e[0] * S.c - e[1] * S.s, -e[2], e[0] * S.s + e[1] * S.c, *m] for p, b, d, e in zip(q, u, w, o)]
            g.append(np.array([f[0], f[1], f[2], f[1], f[3], f[2]], 'f'))


def _pone(S, n, k, roto, sucio, lejos, m, chata=()):
    """El casco, las ruedas, lo que tapa del piso y el hueco negro de cada rueda."""
    M = _lee(n); L, W, R_ = float(M['L']) * PPM, float(M['W']) * PPM, float(M['R']) * PPM; ejes = [float(e) * PPM for e in M['ejes']]; piso = float(M['V'][len(M['V']) // 2, 0, 2]) * PPM; _casco(S, n, k, roto, sucio, lejos, m)
    S.color(((3, 1, -W + 2), (L - 3, 1, -W + 2), (3, 1, W - 2), (L - 3, 1, W - 2)), (16, 17, 22), (0, 1, 0), (0, 0, 1, 0)); S.color(((2, piso + .3, -W + 3), (L - 2, piso + .3, -W + 3), (2, piso + .3, W - 3), (L - 2, piso + .3, W - 3)), (20, 20, 24), (0, -1, 0), (0, 0, 1, 0))
    for e in ejes if not lejos else (): q = R_ * 1.2; t = R_ * 2.2; [S.color(((e - q, t, b * (W - 7.5)), (e + q, t, b * (W - 7.5)), (e - q, piso - 1, b * (W - 7.5)), (e + q, piso - 1, b * (W - 7.5))), (17, 17, 21), (0, 0, b), (0, 0, 1, 0)) for b in (-1, 1)]
    def ru(r, d): X = M['rueda'].astype(float); d._image.paste(_Im.fromarray(np.dstack([np.clip(X[..., :3] + np.array(k, float) * X[..., 3:4] / 128, 0, 255), X[..., 4]]).astype('u1'), 'RGBA'))
    S.ruedas(ejes, R_, [float(y) * PPM - .4 for y in M['rueda_y']], una(('rueda', n, tuple(k)), lambda: tex(*M['rueda'].shape[1::-1], ru, .02)), lejos, chata); return L, W


def auto(x, z, k=None, modelo='cronos', roto=False, m=(0, .4, 1, .3), giro=0., lejos=False, sucio=.35, carga=None):
    """Un auto con el medio en (x, z) y la trompa a la derecha. lejos: con menos piezas, para los que se ven chicos al fondo. carga: portaequipaje, con bultos si es 2."""
    M, F = _lee(modelo), SUELTO[modelo]; k = tuple(int(v) for v in (k if k is not None else M['color'])); S = _Lugar(x, z, float(M['L']) * PPM, giro, m); L, W = _pone(S, modelo, k, roto, sucio, lejos, m, (1,) if roto and round(x) % 2 else ()); P = PPM
    if modelo == 'chata': # la caja abierta y la barra
        w = .82 * P; S.color(((3, .68 * P, -w), (42, .68 * P, -w), (3, .68 * P, w), (42, .68 * P, w)), (34, 34, 38), (0, 1, 0), (0, 0, 1, .2)); [S.color(((3, 1.18 * P, b * w), (42, 1.18 * P, b * w), (3, .68 * P, b * w), (42, .68 * P, b * w)), (40, 40, 44), (0, 0, -b)) for b in (-1, 1)]; [S.color(((a, 1.18 * P, -w), (a, 1.18 * P, w), (a, .68 * P, -w), (a, .68 * P, w)), (40, 40, 44), (n, 0, 0)) for a, n in ((3, 1), (42, -1))]
        for b in (-1, 1): S.bloque(1, 42, 1.165 * P, 1.20 * P, *sorted((b * w, b * (w + 1.6))), NEGRO)
    if lejos: return
    a, h, c = F['espejo']; a, h = a * P, h * P; [S.bloque(a - 1.6, a + 1.6, h, h + 3.4, *sorted((b * (W - 2), b * (W + 3.4))), c or osc(k, .95)) for b in (-1, 1)]
    if 'antena' in F: a, h, t, y = F['antena']; S.cano((a * P, h * P, -y * P), ((a - t) * P, (h + .3) * P if not y else (h + .5) * P, -y * P), .4, (30, 30, 34) if not y else CROMO)
    if 'aleron' in F: h = F['aleron'] * P; S.bloque(1, 9, h - 1.2, h + .2, -.50 * P, .50 * P, osc(k, 1.05))
    if modelo == 'chata':
        for b in (-1, 1): Q = [(1.60, 1.18, .70), (1.56, 1.72, .66), (1.50, 1.90, .50)]; Q = [(q * P, h * P, y * b * P) for q, h, y in Q]; [S.cano(p, q, .95, CROMO) for p, q in zip(Q, Q[1:])]; S.cano((.50 * P, 1.19 * P, .70 * b * P), (1.48 * P, 1.84 * P, .54 * b * P), .8, CROMO); S.bloque(1.72 * P, 3.44 * P, .40 * P, .47 * P, *sorted((b * .80 * P, b * .95 * P)), (150, 154, 160))
        S.cano((1.50 * P, 1.90 * P, -.50 * P), (1.50 * P, 1.90 * P, .50 * P), .95, CROMO)
    for a, b_ in F.get('barras', ()): [(S.cano(((a + .07) * P, 1.875 * P, y), ((b_ - .1) * P, 1.875 * P, y), .8, NEGRO), S.cano((a * P, 1.80 * P, y), ((a + .07) * P, 1.875 * P, y), .8, NEGRO), S.cano(((b_ - .1) * P, 1.875 * P, y), (b_ * P, 1.79 * P, y), .8, NEGRO)) for y in (-.6 * P, .6 * P)]
    if carga or modelo == 'ciento' and carga is None:
        t0, t1, w, h = (v * P for v in F.get('porta', (1.5, 2.5, .55, 1.5))); [(S.cano((t0, h + e, b * w), (t1, h + e, b * w), .5, NEGRO), [S.cano((q, h - 2.5, b * w), (q, h, b * w), .6, NEGRO) for q in (t0 + 5, t1 - 5)]) for b in (-1, 1) for e in (0, 2.4)]; [S.cano((q, h, -w), (q, h, w), .45, NEGRO) for q in np.linspace(t0, t1, 6)]; [S.cano((q, h + 2.4, -w), (q, h + 2.4, w), .45, NEGRO) for q in (t0, t1)]
        if carga == 2: S.bloque(t1 - 11, t1 - 1, h + .5, h + 8.5, -11, 11, (176, 128, 82)); S.bloque(t1 - 20.5, t1 - 11.5, h + .5, h + 7, -11, 8, (150, 104, 66)); S.bloque(t0 + 1, t1 - 21, h + .5, h + 5, -9, 10, (56, 58, 68)); [S.bloque(q, q + 1.4, h + .5, h + e, -11.2, 11.2, (214, 180, 130)) for q, e in ((t1 - 6.8, 8.8),)]


def micro(x, z, linea='rojo', giro=0., m=(0, .4, 1, .3), lejos=False):
    """Un micro de la ciudad: 281 de largo, 80 de alto. linea: rojo, electrico, verde o amarillo."""
    M = _lee(linea); k = MICROS[linea]; S = _Lugar(x, z, float(M['L']) * PPM, giro, m); L, W = _pone(S, linea, k, False, .3, lejos, m); P = PPM; h = 3.0 * P; techo = (54, 130, 66) if linea == 'verde' else k
    if linea == 'electrico': S.bloque(.7 * P, 4.3 * P, h, h + 6, -25, 25, osc(k, .97)); S.bloque(5.3 * P, 9 * P, h, h + 4, -25, 25, osc(k, .97))
    else: [S.bloque(a * P - 10, a * P + 10, h, h + 2.4, -10, 10, osc(techo if a < 8 else k, .95)) for a in (2.4, 7.4)]
    if not lejos: [(S.cano((L - 16, 67, b * W), (L + 1, 66, b * (W + 4)), 1., NEGRO), S.bloque(L - 1, L + 2, 48, 62, *sorted((b * (W + .5), b * (W + 6))), NEGRO)) for b in (-1, 1)] # las orejas


if __name__ == '__main__':
    import sys
    import horno
    from comun import E
    from PIL import Image as Im
    GIRO = float(sys.argv[2]) if len(sys.argv) > 2 else 0.; nuevo(7); grupo('autos'); todos = MODELOS; N = 4
    for i, n in enumerate(todos): auto((i % N) * 175, 0, modelo=n, carga={'ciento': 1, 'doce': 2}.get(n), giro=GIRO); fila = GRUPOS.pop('autos'); GRUPOS.setdefault('todo', []).extend(q + np.array([0, (i // N) * 74 * (1 if len(sys.argv) < 3 else 1.25), 0] + [0] * 9, 'f') for q in fila)
    for i, n in enumerate(MICROS): micro(60 + (i % 2) * 330, 0, n, giro=GIRO); fila = GRUPOS.pop('autos'); GRUPOS['todo'].extend(q + np.array([0, (4.45 + i // 2 * 1.45) * 74 * (1 if len(sys.argv) < 3 else 1.25), 0] + [0] * 9, 'f') for q in fila)
    print('piezas', len(GRUPOS['todo']))
    Im.fromarray(AT, 'RGBA').save('/tmp/atlas-autos.png'); Q = GRUPOS['todo']; mapa = bpy.data.images.new('luz', 8, 8); mat = horno.material(bpy.data.images.load('/tmp/atlas-autos.png'), mapa); horno.malla('autos', Q, np.zeros((len(Q), 6, 2)), mat, LADO, 8, 8)
    w = bpy.data.worlds.new('w'); E.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (.36, .42, .55, 1)
    sol = bpy.data.lights.new('s', 'SUN'); sol.energy = 3; so = bpy.data.objects.new('s', sol); so.rotation_euler = (.75, .25, 0); E.collection.objects.link(so)
    c = bpy.data.cameras.new('c'); c.type = 'ORTHO'; c.ortho_scale = 720; co = bpy.data.objects.new('c', c); co.location = B(265, 183 + (215 if len(sys.argv) < 3 else 275) - 40, -600); co.rotation_euler = (math.pi / 2, 0, 0); E.collection.objects.link(co); E.camera = co
    E.render.engine = 'CYCLES'; E.cycles.samples = 12; E.cycles.use_denoising = False; E.render.resolution_x, E.render.resolution_y = 1440, 1230 if len(sys.argv) < 3 else 1480; E.render.filepath = sys.argv[1]; E.view_settings.view_transform = 'Standard'; bpy.ops.render.render(write_still=True)
