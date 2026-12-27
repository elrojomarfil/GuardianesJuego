"""Dibuja en pixel art lo que está armado en Blender: un rayo por píxel, los tonos de cada color contados y el contorno marcado.
   foto(ruta, giro, alto, ppm)   giro: de qué lado se lo mira, en grados (0: el costado, con la trompa a la izquierda; 35: tres cuartos de adelante)"""
import math
import bpy
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from PIL import Image

FONDO = (38, 72, 110)


def TRAZOS(c):
    """Las hendijas van aparte: se dibujan como una línea de un píxel."""
    return {o.name.split('.')[0].split('-d')[0] for o in bpy.context.scene.objects if o.type == 'MESH' and o.data.materials and o.data.materials[0].name == 'hendija' and 'hueco' not in o.name}


class Escena:
    """Todos los triángulos juntos, con su material, su parte y sus normales. lisa: la carrocería entera, de donde salen las normales sin cortes."""
    def __init__(s, lisa=None):
        V, F, N, M, P = [], [], [], [], []; s.mats, s.partes = [], []; base = 0; s.lisa = lisa; s.apoyado = []
        for o in bpy.context.scene.objects:
            if o.type != 'MESH' or o.hide_render or (lisa and o.data.materials[0].name == 'hendija' and len(o.data.polygons) and o.name.split('.')[0].split('-d')[0] in TRAZOS(lisa)): continue
            me = o.data; me.calc_loop_triangles(); w = np.array(o.matrix_world); v = np.empty(len(me.vertices) * 3, 'f'); me.vertices.foreach_get('co', v); v = v.reshape(-1, 3) @ w[:3, :3].T + w[:3, 3]; n = len(me.loop_triangles)
            if not n: continue
            t = np.empty(n * 3, 'i'); me.loop_triangles.foreach_get('vertices', t); mi = np.empty(n, 'i'); me.loop_triangles.foreach_get('material_index', mi); cn = np.array([c.vector for c in me.corner_normals], 'f'); lp = np.empty(n * 3, 'i'); me.loop_triangles.foreach_get('loops', lp)
            ids = []
            for m in me.materials:
                if m not in s.mats: s.mats.append(m)
                ids.append(s.mats.index(m))
            p = o['parte'] if 'parte' in o else o.name
            if p not in s.partes: s.partes.append(p)
            V.append(v); F.append(t.reshape(-1, 3) + base); base += len(v); N.append(cn[lp].reshape(-1, 3, 3)); M.append(np.array(ids)[np.minimum(mi, len(ids) - 1)]); P.append(np.full(n, s.partes.index(p)))
        s.V, s.F, s.N, s.M, s.P = np.concatenate(V), np.concatenate(F), np.concatenate(N), np.concatenate(M), np.concatenate(P); s.bvh = BVHTree.FromPolygons(s.V.tolist(), s.F.tolist(), all_triangles=True); s.tipo = [m.get('tipo', 'mate') for m in s.mats]; s.color = np.array([list(m.get('srgb', (180, 60, 200))) for m in s.mats]); s.centro = (s.V.min(0) + s.V.max(0)) / 2; s.chapa = {i for i, m in enumerate(s.mats) if m.name.split('.')[0] in ('chapa', 'hendija') or m.name[:4] == 'faja'}
    def normal(s, i, p):
        a, b, c = s.V[s.F[i]]; v0, v1, v2 = b - a, c - a, p - a; d00, d01, d11, d20, d21 = v0 @ v0, v0 @ v1, v1 @ v1, v2 @ v0, v2 @ v1; q = d00 * d11 - d01 * d01
        if abs(q) < 1e-14: return s.N[i, 0]
        v = (d11 * d20 - d01 * d21) / q; w = (d00 * d21 - d01 * d20) / q; n = s.N[i, 0] * (1 - v - w) + s.N[i, 1] * v + s.N[i, 2] * w; return n / max(np.linalg.norm(n), 1e-9)


def tonos(c, t):
    """El color en el tono t (0 a 6, 3 es el propio): los oscuros tiran al azul y los claros al amarillo, como en una paleta pintada."""
    f = (.34, .52, .74, 1., 1.16, 1.34, 1.6)[t]; c = np.array(c, float); q = max(0, (c.mean() - 150) / 100); f = f + ((.5, .66, .84, 1., 1.05, 1.1, 1.14)[t] - f) * min(1, q); r = c * f
    if t < 3: r = r * .9 + np.array((20, 28, 58)) * (.1 + .05 * (3 - t))
    elif t > 3: r = r + (255 - r) * (.07 * (t - 3)) * np.array((1, .98, .9))
    return np.clip(r, 0, 255)


def foto(E, giro=35, alto=16, ppm=78, borde=8, fondo=FONDO, sombra=True, suelo=0., lente=9.):
    """Una imagen en pixel art, sin agrandar. ppm: píxeles por metro."""
    g, h = math.radians(giro), math.radians(alto); d = np.array((math.sin(g) * math.cos(h), math.cos(g) * math.cos(h), math.sin(h))); der = np.array((-math.cos(g), math.sin(g), 0)); arr = np.cross(der, d) * -1; arr = arr if arr[2] > 0 else -arr # d: desde dónde se mira
    C = E.centro.copy(); dist = lente * max(1., (E.V[:, 0].max() - E.V[:, 0].min()) / 4.4); ojo = C + d * dist; Q = E.V - ojo; z = -(Q @ d); u, v = (Q @ der) / z * dist, (Q @ arr) / z * dist; x0, x1, y0, y1 = u.min(), u.max(), v.min(), v.max(); W, H = int((x1 - x0) * ppm) + 2 * borde + (26 if sombra else 0), int((y1 - y0) * ppm) + 2 * borde + 6 + (int(dist / lente * 22) - 22)
    luz = der * -.2 + d * .55 + np.array((0, 0, .95)); luz /= np.linalg.norm(luz); L = Vector(luz)
    col = np.zeros((H, W, 3)) + fondo; idp = np.full((H, W), -1); prof = np.full((H, W), 99.); nor = np.zeros((H, W, 3)); base = np.zeros((H, W, 3)); ton = np.full((H, W), -1); mt = np.full((H, W), -1); som = np.zeros((H, W), bool); rc = E.bvh.ray_cast; O = Vector(ojo); paso = (dist / lente) ** .8
    for j in range(H):
        for i in range(W):
            a, b = x0 + (i - borde + .5) / ppm, y1 - (j - borde + .5) / ppm; r = der * a + arr * b - d * dist; r /= np.linalg.norm(r); R = Vector(r); p, _, k, t = rc(O, R); tinte = None; capas = 0
            while k is not None and E.tipo[E.M[k]] == 'vidrio' and capas < 3: # se ve a través del vidrio, con su reflejo
                if tinte is None: tinte = (k, np.array(p), t)
                p, _, k, q = rc(p + R * .002, R); capas += 1; t = (t + q) if q else t
            if k is None and tinte is None:
                if sombra and r[2] < 0: # el piso
                    s = (suelo - ojo[2]) / r[2]; som[j, i] = rc(Vector(ojo + r * s) + Vector((0, 0, .003)), L)[0] is not None
                continue
            if k is not None:
                P = np.array(p); m = E.M[k]; n = E.normal(k, P)
                if m in E.chapa and E.lisa is not None:
                    c = E.lisa.bvh.find_nearest(p)
                    if c[0] is not None and c[3] < .012: f = E.lisa.F[c[2]]; ve = E.lisa.V.reshape(-1, 3); w = np.array([1 / (np.linalg.norm(ve[q] - P) + 1e-4) ** 2 for q in f]) if len(f) == 4 else None; n = (E.lisa.nv[list(f)] * w[:, None]).sum(0) / w.sum() if w is not None else n; n = n / max(np.linalg.norm(n), 1e-9)
                n = n if n @ r < 0 else -n; tapa = rc(p + Vector(n) * .006, L)[0] is not None and not (tinte is None and E.tipo[m] == 'luz'); T = E.tipo[m]; c = E.color[m]; lam = max(0., n @ luz) * (0 if tapa else 1); rf = r - 2 * (r @ n) * n; cielo = .5 + .5 * n[2]
                if T == 'cromo': e = rf[2]; s = 5 if e > .62 else 6 if e > .3 else 4 if e > .12 else 1 if e > -.12 else 2 if e > -.5 else 3; s = max(0, s - tapa)
                else:
                    q = .12 + .3 * cielo + .6 * lam
                    if T == 'chapa': q += (.08 if rf[2] > .5 else 0) + (.32 if rf @ luz > .955 and not tapa else 0)
                    s = 0 if q < .24 else 1 if q < .38 else 2 if q < .56 else 3 if q < .8 else 4 if q < 1.0 else 5 if q < 1.16 else 6
                    if T == 'luz': s = max(s, 3)
                co = tonos(c, s)
                if T == 'chapa' and tinte is None: ton[j, i] = s; mt[j, i] = m
            else: co = np.array(fondo, float) * .8; m = E.M[tinte[0]]; n = E.normal(tinte[0], tinte[1]); P = tinte[1]
            if tinte is not None:
                kk, pp, tt = tinte; n = E.normal(kk, pp); n = n if n @ r < 0 else -n; rf = r - 2 * (r @ n) * n; co = co * .8 + np.array((62, 88, 102)) * .42; w = (pp @ np.array((.8, .25, .62))) % (.62 * paso) / paso # el reflejo en diagonal
                if .0 < w < .1 or .15 < w < .18: co = co + (np.array((170, 196, 206)) - co) * .3
                if rf[2] > .5: co = co * .8 + np.array((150, 176, 190)) * .2
                P, m, t = pp, E.M[kk], tt; idp[j, i] = E.P[kk]
            else: idp[j, i] = E.P[k]
            col[j, i] = co; prof[j, i] = t; nor[j, i] = n; base[j, i] = E.color[m]
    for _ in range(2): # los tonos de la chapa, en manchas limpias: cada píxel toma el que más se repite alrededor
        v = np.stack([np.roll(np.where(mt >= 0, ton, -9), (a, b), (0, 1)) for a in (-1, 0, 1) for b in (-1, 0, 1)]); im = np.stack([np.roll(idp * 100 + mt, (a, b), (0, 1)) for a in (-1, 0, 1) for b in (-1, 0, 1)]); v = np.where(im == idp * 100 + mt, v, -9); cu = np.stack([(v == t).sum(0) for t in range(7)]); cu[ton, np.arange(H)[:, None], np.arange(W)[None]] += 1; ton = np.where(mt >= 0, cu.argmax(0), ton)
    for m in set(mt[mt >= 0].tolist()):
        for t in range(7): col[(mt == m) & (ton == t)] = tonos(E.color[m], t)
    lados = {i for i, p in enumerate(E.partes) if p in ('carroceria', 'caja')}
    if sombra: col[som] = np.array(fondo) * .62
    for T in E.lisa.trazos if E.lisa else (): # las hendijas de puertas, capó y baúl
        T = np.asarray(T); N = np.concatenate([np.linspace(a, b, 12) for a, b in zip(T, T[1:])]) - ojo; z = -(N @ d); a, b = np.floor((N @ der / z * dist - x0) * ppm + borde).astype(int), np.floor((y1 - N @ arr / z * dist) * ppm + borde).astype(int); q = np.linalg.norm(N, axis=1); ok = (a >= 0) & (a < W) & (b >= 0) & (b < H); a, b, q = a[ok], b[ok], q[ok]; v = q < prof[b, a] + .035; a, b = a[v], b[v]; ch = np.array([m_ in lados for m_ in idp[b, a]]) if len(a) else []; a, b = (a[ch], b[ch]) if len(a) else (a, b); col[b, a] = base[b, a] * .36 + np.array((8, 10, 20))
    # el contorno: afuera, casi negro; adentro, el color de cada pieza muy oscurecido
    lleno = idp >= 0; out = col.copy(); neg = np.array((18, 18, 26))
    for dj, di in ((0, 1), (1, 0), (0, -1), (-1, 0)):
        o = np.roll(idp, (dj, di), (0, 1)); op = np.roll(prof, (dj, di), (0, 1)); on = np.roll(nor, (dj, di), (0, 1)); fuera = lleno & (o < 0); out[fuera] = neg
        if (dj, di) in ((0, 1), (1, 0)): pieza = lleno & (o >= 0) & (o != idp) & (op >= prof - .02); otra = lleno & (o >= 0) & (op - prof > .09)
        else: pieza = np.zeros_like(lleno); otra = lleno & (o >= 0) & (op - prof > .09)
        q = (pieza | otra) & ~fuera; out[q] = np.minimum(out[q], base[q] * .3 + np.array((8, 10, 22)))
    im = Image.fromarray(np.clip(out + .5, 0, 255).astype('u1')); im.info['centro'] = (int(round(borde - x0 * ppm)), int(round(borde + y1 * ppm))); return im
