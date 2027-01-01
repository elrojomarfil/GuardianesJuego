"""El Ente nuevo, "El Titiritero" (elegido por Cris el 2027-01-01): un parásito que camina sobre tentáculos y lleva colgado al que fue su huésped.
Escribe datos/titiritero.bin y titiritero.json, con el mismo formato que ente_iso.py: por cada malla, vértices, normales, color (el alfa es cuánta luz propia tiene) y caras.
Acá se modela con el frente para -y y z para arriba; al guardar queda mirando a (1, 0, 1), que es de donde viene Tomero. El ojo queda mirando a +z, porque gira solo.
    python herramientas/titiritero.py          (numpy, scipy, scikit-image y bpy; un minuto)"""
import gzip, json, math, os
import bpy
import numpy as np
from scipy.interpolate import CubicSpline
from scipy.ndimage import gaussian_filter, map_coordinates
from skimage.measure import marching_cubes
AQUI = os.path.dirname(os.path.abspath(__file__)); V = lambda *a: np.array(a, 'f8'); R = np.random.default_rng
M = V(0, .15, 3.25); OJO = M + V(-.20, -.84, .10); RO = .46; BOCA = M + V(.70, -.80, -.22) # la masa, el ojo y la boca corrida a un costado
lin = lambda h: np.array([(lambda c: c / 12.92 if c <= .04045 else ((c + .055) / 1.055) ** 2.4)(int(h[i:i + 2], 16) / 255) for i in (0, 2, 4)])
HUECO, CARNE, GRASA, PIEL, PIEL2, HUESO, BOLSA, BOLSA2 = map(lin, ('1e080c', '5a1a1a', '9a4a3c', '8a7468', '5e4a4a', 'b4a482', '5c6a2c', '8e9a44'))

class Campo:
    """Campo de distancias en una grilla: cada pieza se funde con las demás."""
    def __init__(s, caja, paso): s.p = paso; s.o = V(*[c[0] for c in caja]); s.e = np.meshgrid(*[np.arange(a, b, paso, dtype='f4') for a, b in caja], indexing='ij', sparse=True); s.d = np.full([e.size for e in s.e], 9., 'f4')
    def _une(s, g, k, resta): a = s.d; g = -g if resta else g; h = np.clip(.5 + (a - g) * .5 / k * (-1 if resta else 1), 0, 1); s.d = (a * (1 - h) + g * h + k * h * (1 - h) if resta else a * (1 - h) + g * h - k * h * (1 - h)).astype('f4')
    def eli(s, c, r, k=.05, resta=False): q = np.sqrt(sum(((s.e[i] - c[i]) / r[i]) ** 2 for i in range(3))); s._une((q - 1) * min(r), k, resta)
    def cadena(s, pts, rad, k=.05):
        for a, b, ra, rb in zip(pts, pts[1:], rad, rad[1:]): a, b = V(*a), V(*b); ab = b - a; h = np.clip(sum((s.e[i] - a[i]) * ab[i] for i in range(3)) / (ab @ ab + 1e-9), 0, 1); s._une(np.sqrt(sum((s.e[i] - a[i] - ab[i] * h) ** 2 for i in range(3))) - (ra + (rb - ra) * h), k, False)
    def saca(s, caras, sem, piel, tinte=1.):
        """La malla con pocas caras, y el color de cada vértice: carne en los huecos, tendón en los filos, restos de piel."""
        v, f, _, _ = marching_cubes(s.d, 0., spacing=(s.p,) * 3); v, f = afina(v + s.o, f, caras); q = ((v - s.o) / s.p).T; cav = map_coordinates(gaussian_filter(s.d, 2.2) - s.d, q, order=1) / s.p
        n = lambda e, i: (lambda g: map_coordinates(g / g.std(), q, order=1))(gaussian_filter(R(sem + i).standard_normal(s.d.shape).astype('f4'), e / s.p)); a, b = n(.16, 1), n(.05, 2)
        t = np.clip(.45 + cav * .55 + a * .10 + b * .12, 0, 1)[:, None]; c = np.where(t < .5, HUECO + (CARNE - HUECO) * t * 2, CARNE + (GRASA - CARNE) * (t * 2 - 1)); k = np.clip((a + .35 * b + piel) * 2.5, 0, 1)[:, None] * np.clip(t * 2.2, .25, 1); m = np.clip(.5 + b * .35 + a * .2, 0, 1)[:, None]
        return v, f, np.c_[(c * (1 - k) + (PIEL * m + PIEL2 * (1 - m)) * k) * tinte, np.zeros(len(v))]

def afina(v, f, caras):
    if len(f) <= caras: return v, f
    me = bpy.data.meshes.new('m'); me.from_pydata(v.tolist(), [], f.tolist()); o = bpy.data.objects.new('m', me); bpy.context.scene.collection.objects.link(o); d = o.modifiers.new('d', 'DECIMATE'); d.ratio = caras / len(f); e = o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh(); e.calc_loop_triangles()
    w = np.array([x.co[:] for x in e.vertices]); g = np.array([t.vertices[:] for t in e.loop_triangles]); bpy.data.objects.remove(o); return w, g
def suave(p, n): p = np.array(p, 'f8'); return CubicSpline(np.linspace(0, 1, len(p)), p)(np.linspace(0, 1, n))
def tubo(p, r, c0, c1=None, n=6, luz=0.):
    p = np.array(p, 'f8'); r = np.broadcast_to(r, len(p)); t = np.gradient(p, axis=0); t /= np.linalg.norm(t, axis=1)[:, None] + 1e-9; u = np.cross(t, V(.31, .17, .93)); u /= np.linalg.norm(u, axis=1)[:, None]; w = np.cross(t, u); a = np.arange(n) / n * 2 * np.pi
    v = (p[:, None] + r[:, None, None] * (u[:, None] * np.cos(a)[None, :, None] + w[:, None] * np.sin(a)[None, :, None])).reshape(-1, 3); k = np.linspace(0, 1, len(p)).repeat(n)[:, None]; c = c0 * (1 - k) + (c0 if c1 is None else c1) * k
    return v, rejilla(len(p), n), np.c_[c, np.full(len(v), luz)]
def rejilla(a, n): i, j = np.meshgrid(np.arange(a - 1), np.arange(n), indexing='ij'); q = (i * n + j).ravel(); w = (i * n + (j + 1) % n).ravel(); return np.r_[np.c_[q, w, w + n], np.c_[q, w + n, q + n]]
def bola(c, r, color, na=7, nb=10, luz=0.):
    A, B = np.meshgrid(np.linspace(0, np.pi, na), np.arange(nb) / nb * 2 * np.pi, indexing='ij'); s = np.stack([np.sin(A) * np.cos(B), np.sin(A) * np.sin(B), np.cos(A)], -1).reshape(-1, 3); co = color(s) if callable(color) else np.broadcast_to(color, (len(s), 3)); return c + s * r, rejilla(na, nb)[:, ::-1], np.c_[co, np.full(len(s), luz)]
def cuerno(b, d, L, r, curva=.25, lado=V(0, 0, 1)): d = np.array(d, 'f8'); d /= np.linalg.norm(d); t = np.linspace(0, 1, 6)[:, None]; return tubo(b + d * L * t + np.array(lado) * L * curva * t ** 2, r * (1 - t[:, 0]) ** .7 + .004, HUESO * .55, HUESO, 6, .04) # el alfa en .04 le avisa al shader que no es piel
def une(l):
    v, f, c, n = [], [], [], 0
    for a, b, d in l: v.append(a); f.append(b + n); c.append(d); n += len(a)
    return np.concatenate(v), np.concatenate(f), np.concatenate(c)

def cuerpo(aire=0., boca=.15, brasa=0., dolor=0., cae=0., roto=False):
    """La masa: aire la infla, boca la abre, brasa prende las bolsas de ácido, dolor la encoge de un lado, cae la desinfla."""
    C = Campo(((-1.75, 1.75), (-1.45, 1.55), (2.0, 4.75)), .042); r = R(41); g = 1 + .035 * aire
    C.eli(M, (1.02 * g, .95 * g, .76 * g), .1); C.eli(M + V(.55, .15, .40), (.70 * g, .66, .54 * g), .18); C.eli(M + V(-.62, .1, .10 - .1 * dolor), (.62, .66, .55), .18); C.eli(M + V(.1, -.42, -.15), (.70, .52, .58), .15); C.eli(OJO + V(0, .22, 0), (.68, .46, .64), .12)
    for i in range(24): # haces de músculo que la envuelven
        a, b, e = r.uniform(0, 6.283), r.uniform(-.6, 1.1), r.uniform(.07, .12); q = [M + V(1.05 * np.cos(a + t) * np.cos(b + .5 * math.sin(t * 2 + i)), .97 * np.sin(a + t) * np.cos(b + .5 * math.sin(t * 2 + i)), .78 * np.sin(b + .5 * math.sin(t * 2 + i)) + .10) * 1. for t in np.linspace(0, 1.5, 7)]; C.cadena(q, np.interp(np.linspace(0, 1, 7), [0, .5, 1], [.03, e, .03]), .03)
    for i in range(6): a = math.radians((20, -48, -112, 75, 150, 205)[i]); d = V(math.sin(a), -math.cos(a), 0); C.cadena([M + d * .7 - V(0, 0, .15), M + d * 1.15 - V(0, 0, .05)], [.40, .30], .12) # de donde salen las patas
    C.eli(OJO, (RO * 1.02,) * 3, .03, True); ab = .12 + .88 * boca; rim = [BOCA + V(.25 * np.cos(t) * (.5 + .5 * ab) + .09 * np.sin(t), -.05 + .10 * np.cos(t), (.24 + .22 * ab) * np.sin(t)) for t in np.linspace(0, 6.283, 13)]; C.cadena(rim, [.085] * 13, .05); C.eli(BOCA - V(0, .05, 0), (.05 + .19 * ab, .50, .20 + .22 * ab), .04, True)
    if roto: C.eli(OJO - V(0, .25, .05), (.60, .50, .55), .05, True)
    p = [C.saca(7200, 5, .10)]; L = .14 + .09 * ab; p += [cuerno(q, (BOCA - q) * V(1, 0, 1) + V(0, -.16, 0), L * (.7 + .5 * (i % 2)), .042) for i, q in enumerate(rim[:-1])] # dientes
    for c, t in (((.52, -.05, .84), .36), ((.98, -.05, .52), .27), ((.12, -.08, .82), .25), ((-.50, .0, .68), .28), ((.80, -.42, .66), .22), ((-.86, -.05, .42), .21), ((.34, -.42, .76), .19), ((-.16, -.1, .78), .18), ((1.14, .25, .28), .22)): # las bolsas de ácido
        h = 1 + .05 * aire + .22 * brasa - .55 * cae; f = lambda s: BOLSA * .55 + (BOLSA2 - BOLSA * .55) * np.clip(.5 + .5 * s[:, 2:] + .35 * np.sin(s[:, :1] * 7 + s[:, 1:2] * 5), 0, 1); p.append(bola(M + V(*c), t * h * V(1, 1, 1.12), f, 7, 11, .10 + 1.5 * brasa))
    for i in range(20): a = r.uniform(3.0, 6.4); b = M + V(.80 * np.cos(a), .72 * np.sin(a), -.48); l = r.uniform(.4, 1.0); t = np.linspace(0, 1, 6)[:, None]; p.append(tubo(b + V(.18 * np.cos(a) + .1 * aire, -.1, -l) * t + V(.12 * math.sin(i + aire), 0, 0) * np.sin(t * 4), .045 * (1 - t[:, 0]) + .012, HUECO * 1.3, CARNE, 4)) # lo que le cuelga
    v, f, c = une(p); v = v.copy()
    if dolor: v[:, 2] -= .12 * dolor * np.cos((v[:, 0] - .2) * 1.6); v[:, 0] += .10 * dolor * np.sin(v[:, 2] * 3)
    if cae: v[:, 2] = v[:, 2] * (1 - .80 * cae) + .02 * cae * np.sin(v[:, 0] * 6); v[:, :2] *= 1 + .38 * cae; c = c * np.array([1 - .45 * cae] * 3 + [1 - cae])
    return v, f, c

def huesped(pose):
    """El que fue: 0 cuelga, 1 estira los brazos, 2 se arquea, 3 de rodillas (cuando el Ente duerme)."""
    P = V(-.05, -1.12, 0); q = lambda *a: P + V(*a); z = 1.15 if pose == 3 else 0.
    pel, pec, cab, cod, man, rod, pie = [
        (q(.02, .05, 1.22), q(0, 0, 1.78), q(.10, -.24, 1.98), (q(-.36, .0, 1.38), q(.34, -.05, 1.42)), (q(-.44, -.10, .92), q(.42, -.20, 1.02)), (q(-.14, -.16, .80), q(.17, -.04, .76)), (q(-.16, .06, .30), q(.20, .10, .24))),
        (q(.02, .18, 1.25), q(0, 0, 1.80), q(.02, -.20, 2.06), (q(-.42, -.34, 1.86), q(.42, -.30, 1.94)), (q(-.34, -.86, 1.82), q(.42, -.84, 2.02)), (q(-.16, .02, .82), q(.18, .18, .80)), (q(-.20, .22, .34), q(.24, .42, .36))),
        (q(.02, -.20, 1.26), q(0, .02, 1.76), q(-.08, .22, 2.00), (q(-.46, .12, 1.62), q(.46, .10, 1.60)), (q(-.70, -.18, 1.84), q(.74, -.10, 1.78)), (q(-.20, -.10, .80), q(.24, -.06, .80)), (q(-.28, .26, .46), q(.36, .28, .44))),
        (q(.02, .08, .50 + z), q(0, -.08, 1.02 + z), q(.06, -.34, 1.10 + z), (q(-.34, -.10, .62 + z), q(.32, -.14, .64 + z)), (q(-.38, -.28, .12 + z), q(.34, -.34, .12 + z)), (q(-.18, -.36, .13 + z), q(.20, -.34, .13 + z)), (q(-.16, .28, .10 + z), q(.18, .30, .10 + z)))][pose]
    C = Campo(((-1.05, 1.0), (-2.2, -.2), (0, 3.15)), .034); cin = (pel + pec) / 2; C.cadena([pel, cin, pec], [.14, .105, .17], .06); C.eli(pec - V(0, 0, .06), (.21, .15, .22), .05); cu = pec + (cab - pec) * .55; C.cadena([pec, cu, cab], [.09, .06, .07], .04); d = (cab - cu) / np.linalg.norm(cab - cu); C.eli(cab + d * .05, (.125, .14, .155), .03)
    for s, i in ((-1, 0), (1, 1)):
        h = pec + V(s * .22, .0, .08); a = pel + V(s * .10, 0, -.05); C.cadena([pec, h, cod[i], man[i]], [.10, .085, .058, .045], .03); C.cadena([pel, a, rod[i], pie[i]], [.12, .11, .078, .052], .04); e = man[i] - cod[i]; e /= np.linalg.norm(e); [C.cadena([man[i], man[i] + e * .10 + V(k * .07, 0, 0), man[i] + e * .24 + V(k * .11, 0, -.03)], [.045, .032, .024], .02) for k in (-1, 0, 1)]; g = V(0, -.16, -.10) if pose < 3 else V(0, .14, 0); C.cadena([pie[i], pie[i] + g], [.05, .032], .03)
        C.eli(cab + d * .05 + V(s * .055, -.13, .01), (.04, .06, .036), .015, True)
    C.eli(cab + V(0, -.13, -.06), (.05, .07, .06), .02, True); t = np.linspace(0, 1, 6)[:, None]
    for s in (-.14, .0, .15): b = pec + V(s, .12, .08); e = V(s * 1.6, -.62, 2.95); C.cadena(b + (e - b) * t + V(s * .8, .10, 0) * np.sin(t * np.pi), np.interp(t[:, 0], [0, .5, 1], [.060, .046, .10]), .03) # los cordones que lo manejan
    return C.saca(3400, 23, .55, 1.25)

def ojo():
    def pinta(s): # el frente es -y
        r = np.hypot(s[:, 0], s[:, 2]) + (s[:, 1] > 0) * 2; a = np.arctan2(s[:, 2], s[:, 0]); es = lin('a8946a') * (1 - .55 * np.clip((r - .5) / .5, 0, 1))[:, None]; v = (np.sin(a * 9 + np.sin(r * 9) * 1.3) > .72) * np.clip((r - .48) * 3, 0, 1); es = es * (1 - v[:, None]) + lin('6a1410') * v[:, None]
        ir = np.where(r[:, None] < .30, lin('e0a838'), lin('9a5a18')); c = np.where(r[:, None] < .46, ir, es); c = np.where((r[:, None] > .42) & (r[:, None] < .49), lin('2a1008'), c); return np.where(r[:, None] < .18, lin('050203'), c)
    A = np.r_[np.linspace(0, .55, 15), np.linspace(.62, np.pi, 16)]; B = np.arange(36) / 36 * 2 * np.pi; A, B = np.meshgrid(A, B, indexing='ij'); s = np.stack([np.sin(A) * np.cos(B), -np.cos(A), np.sin(A) * np.sin(B)], -1).reshape(-1, 3); c = pinta(s); r = np.hypot(s[:, 0], s[:, 2]); return s * RO, rejilla(31, 36)[:, ::-1], np.c_[c, np.where((s[:, 1] < 0) & (r > .18) & (r < .46), .55, .06)]
def parpado(cierra):
    """Dos medialunas de carne que bajan y suben sobre la bola."""
    p = []
    for s, ab in ((1, .66 * (1 - cierra) - .02), (-1, .46 * (1 - cierra) - .02)):
        e, t = np.meshgrid(np.linspace(0, 1, 7), np.linspace(-1.45, 1.45, 17), indexing='ij'); el = (ab * np.cos(t) ** .7 * (1 - e) + e * 1.35); r = RO * (1.07 + .10 * np.exp(-(e / .16) ** 2) + .03 * np.sin(e * 14)); v = np.stack([r * np.cos(el) * np.sin(t), -r * np.cos(el) * np.cos(t), s * r * np.sin(el) + (-.02 * cierra)], -1).reshape(-1, 3)
        i, j = np.meshgrid(np.arange(6), np.arange(16), indexing='ij'); q = (i * 17 + j).ravel(); f = np.r_[np.c_[q, q + 1, q + 18], np.c_[q, q + 18, q + 17]]; k = np.clip(e.ravel() * 2.2 + .15 * np.sin(t.ravel() * 9), 0, 1)[:, None]; p.append((v, f if s > 0 else f[:, ::-1], np.c_[GRASA * .8 * (1 - k) + PIEL2 * k, np.zeros(len(v))]))
    return une(p)
def punta(): return une([bola(V(0, 0, 0), .15, GRASA * .8, 5, 7)] + [cuerno(V(0, y * .08, 0), (-1, y * .9, 0), .34, .055, -.3, V(0, y, 0)) for y in (-1, 0, 1)]) # el pie de una pata
def pinza(abre): return une([bola(V(0, 0, 0), .19, CARNE, 6, 8)] + [cuerno(V(0, 0, s * .10), (-1, 0, s * (.35 + .75 * abre)), .92, .115, -.45 - .25 * abre, V(0, 0, s)) for s in (-1, 1)]) # los brazos terminan en dos garras de hueso
def tramo():
    """Un pedazo de tentáculo: fibras a lo largo, la piel arriba y la carne abajo."""
    A, B = np.meshgrid(np.linspace(0, np.pi, 6), np.arange(12) / 12 * 2 * np.pi, indexing='ij'); g = (np.arange(12) % 2 * 1.)[None]; r = np.sin(A) ** .7 * (.90 + .16 * g); v = np.stack([np.cos(A) * 1.1, r * np.cos(B), r * np.sin(B)], -1).reshape(-1, 3); k = np.broadcast_to(g, A.shape).ravel()[:, None]; z = np.clip(.5 + v[:, 2:] * .7 + .25 * np.sin(v[:, :1] * 3), 0, 1); c = (CARNE * .55 * (1 - k) + GRASA * .75 * k) * (1 - z) + (PIEL2 * .7 * (1 - k) + PIEL * .9 * k) * z; return v, rejilla(6, 12)[:, ::-1], np.c_[c, np.zeros(len(v))]

D = []; IND = {}; total = 0
def guarda(nombre, m, gira=True):
    """De acá a Godot: y para arriba, y el frente girado 45 grados salvo en lo que se orienta solo."""
    global total
    v, f, c = m; w = np.stack([v[:, 0], v[:, 2], -v[:, 1]], 1); s = math.sqrt(.5)
    if gira: w = np.stack([(w[:, 0] + w[:, 2]) * s, w[:, 1], (w[:, 2] - w[:, 0]) * s], 1)
    n = np.zeros_like(w); k = np.cross(w[f[:, 1]] - w[f[:, 0]], w[f[:, 2]] - w[f[:, 0]]); [np.add.at(n, f[:, i], k) for i in range(3)]; n /= np.linalg.norm(n, axis=1)[:, None] + 1e-12; f = f[:, ::-1] # Godot quiere las caras al revés
    fuera = ((w[f].mean(1) - w.mean(0)) * np.cross(w[f[:, 2]] - w[f[:, 0]], w[f[:, 1]] - w[f[:, 0]])).sum(1); print(nombre, len(w), len(f), w.min(0).round(2), w.max(0).round(2), 'hacia afuera %.2f' % (fuera > 0).mean(), flush=True)
    b = b''.join(a.astype('<f4').tobytes() for a in (w, n, np.clip(c, 0, 4))) + f.astype('<i4').tobytes(); IND[nombre] = [total, len(w), len(f)]; total += len(b); D.append(b)

if __name__ == '__main__':
    bpy.ops.wm.read_factory_settings(use_empty=True)
    P = {f'quieto_{i}': dict(aire=a) for i, a in enumerate((0., 1., -1.))} | {f'escupe_{i}': dict(aire=a, boca=b, brasa=k) for i, (a, b, k) in enumerate(((1.4, .1, .5), (.5, .8, .7), (-.6, 1., .4), (-.3, .5, .15)))}
    P |= {f'carga_{i}': dict(aire=a, brasa=k) for i, (a, k) in enumerate(((.6, .3), (1.2, .8), (.7, 1.)))} | {f'herido_{i}': dict(aire=-1.5, dolor=d, boca=b) for i, (d, b) in enumerate(((1., .9), (.4, .4)))} | {f'muere_{i}': dict(dolor=.6 * (1 - i / 5), boca=(.9, .5, 1., .6, .8, .6)[i], cae=max(0., (i - 1) / 4) ** 1.4, brasa=.5 * (i < 2), roto=True) for i in range(6)}
    for n, k in P.items(): guarda(n, cuerpo(**k))
    for i in range(4): guarda(f'huesped_{i}', huesped(i))
    guarda('ojo', ojo(), False)
    for i, a in enumerate((0., .55, 1.)): guarda(f'parpado_{i}', parpado(a))
    guarda('punta', punta(), False); guarda('pinza_0', pinza(0.), False); guarda('pinza_1', pinza(1.), False); guarda('seg', tramo(), False)
    g = lambda p: [round(float(x), 3) for x in ((p[0] - p[1]) * math.sqrt(.5), p[2], (-p[1] - p[0]) * math.sqrt(.5))]; print('OJO', g(OJO), 'BOCA', g(BOCA), 'CUELGA', g(V(-.05, -1.0, 2.75)))
    open(f'{AQUI}/../datos/titiritero.bin', 'wb').write(gzip.compress(b''.join(D), 9)); json.dump(IND, open(f'{AQUI}/../datos/titiritero.json', 'w')); print(total // 1024, 'KB', os.path.getsize(f'{AQUI}/../datos/titiritero.bin') // 1024, 'KB en el paquete')
