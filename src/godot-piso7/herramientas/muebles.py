"""Los muebles y las cosas que se repiten en los pisos: cada uno se modela con sus medidas y su tela (ver comun.py)."""
import math
import bpy, bmesh
import numpy as np
from mathutils import Vector, noise, Matrix
from comun import *
ZF = 84. # la pared del fondo

def sillon(n, x, w, t1, t2, alm):
    z0, z1 = 50, ZF - 3; bm = blanda(x + 4, x + w - 4, F - 9, F - 2.5, z0 + 2, z1, 1.5); objeto(n + '-base', bm, t1)
    for a in (x + 6, x + w - 8): objeto(n + '-pata', torno(a, z0 + 4, [(.9, F), (1.4, F - 3)], 6), 'oscuro')
    m = (w - 12) / 2
    for i in (0, 1):
        objeto(f'{n}-asiento{i}', blanda(x + 6 + i * m + .2, x + 6 + (i + 1) * m - .2, F - 15, F - 8, z0 - .5, z1 - 8, 2.6, 2.1, 1.5, .5, i), t2)
        objeto(f'{n}-respaldo{i}', blanda(x + 5 + i * m + .2, x + 6 + (i + 1) * m + (.6 if i else -.2), F - 29, F - 13, z1 - 12, z1 - 3, 3.2, 2.1, 1.8, .6, 4 + i), t2)
    for i, a in enumerate((x - .5, x + w - 7)): objeto(f'{n}-brazo{i}', blanda(a, a + 7.5, F - 21.5, F - 2.5, z0 - 1.5, z1, 3.4, 1.7, .5, .35, 8 + i), t1)
    objeto(n + '-atras', blanda(x + 2, x + w - 2, F - 27, F - 3, z1 - 4, z1, 1.5, 3), t1)
    for i, (a, t, g) in enumerate(alm):
        o = objeto(f'{n}-almohadon{i}', blanda(-6.5, 6.5, F - 6.5, F + 6.5, -2, 2, 1.8, 1.3, 2.2, .3, 12 + i), t); o.data.transform(Matrix.Translation(B(a, F - 21.2, 63)) @ Matrix.Rotation(g, 4, 'Y') @ Matrix.Rotation(-.35, 4, 'X'))
def manta(sillon, x, z, w=32, l=46, giro=.12, tela='manta'):
    """Una manta dejada caer sobre un sillón con la simulación de tela de Blender (a escala 1:50)."""
    K = 1 / 50.; ch = []
    for o in [o for o in OBJ if o.name.startswith(sillon)]:
        c = o.copy(); c.data = o.data.copy(); c.data.transform(Matrix.Scale(K, 4)); E.collection.objects.link(c); c.modifiers.new('c', 'COLLISION'); c.collision.thickness_outer = .012; c.collision.cloth_friction = 25; ch.append(c)
    me = bpy.data.meshes.new('manta'); bm = bmesh.new(); bmesh.ops.create_grid(bm, x_segments=30, y_segments=34, size=.5); bm.to_mesh(me); bm.free(); o = bpy.data.objects.new('manta', me); E.collection.objects.link(o)
    o.data.transform(Matrix.Translation(B(x, F - 36, z) * K) @ Matrix.Rotation(giro, 4, 'Z') @ Matrix.Diagonal((w * K, l * K, 1, 1)))
    m = o.modifiers.new('t', 'CLOTH'); s = m.settings; s.quality = 6; s.mass = .25; s.bending_stiffness = .25; s.tension_stiffness = s.compression_stiffness = 12; m.collision_settings.distance_min = .012; m.collision_settings.use_self_collision = True; m.point_cache.frame_end = 70
    for f in range(1, 71): E.frame_set(f)
    dg = bpy.context.evaluated_depsgraph_get(); me2 = bpy.data.meshes.new_from_object(o.evaluated_get(dg)); me2.transform(Matrix.Scale(50, 4)); bpy.data.objects.remove(o)
    for c in ch: bpy.data.objects.remove(c)
    E.frame_set(1); o = bpy.data.objects.new('manta', me2); E.collection.objects.link(o); viste(o, tela, 0, .5)
    print('manta', [round(v, 1) for v in (min(p.co.z for p in me2.vertices), max(p.co.z for p in me2.vertices))])
def cortina(n, x, w, sem, tela='cortina', y0=92):
    bm = bmesh.new(); N, M = 34, 26; V = []
    for j in range(M + 1):
        t = j / M; fila = []
        for i in range(N + 1):
            s = i / N; a = 1.3 + 1.5 * t; o = noise.noise(Vector((s * 3 + sem, t * 1.4, 2.))) * 2.2 * t
            fila.append(bm.verts.new(B(x + s * w + o * .6 + math.sin(t * 3) * .5, y0 + t * (F - 4 - y0) + noise.noise(Vector((s * 5, sem, 0))) * 1.2 * t, ZF - 7.5 - a * math.sin(s * math.pi * 9 + o) - t * 1.4)))
        V.append(fila)
    for j in range(M):
        for i in range(N): bm.faces.new((V[j][i], V[j][i + 1], V[j + 1][i + 1], V[j + 1][i]))
    objeto(n, bm, tela, 0, .3)
def heladera(n, x, ori, t, corte, w=23):
    z0 = ZF - 24; uv = lambda a, y, z, nn: (ori[0] + min(max(a - x, .3), w - .3), ori[1] + min(max(y - 132, .3), 50.7)) if nn.y < -.6 else None
    objeto(n + '-cuerpo', blanda(x + .4, x + w - .4, 133, F - 1.5, z0 + 2.7, ZF - 1, 1), t, .12, 0); objeto(n + '-arriba', blanda(x, x + w, 131.6, corte - .4, z0 - .6, z0 + 2.6, 1.55, 1.6, .3), t, .2, .15, uv); objeto(n + '-abajo', blanda(x, x + w, corte + .4, F - 2.5, z0 - .6, z0 + 2.6, 1.55, 1.6, .3), t, .2, .15, uv)
    for a, b in ((corte - 12, corte - 3), (corte + 3, corte + 18)):
        objeto(n + '-manija', blanda(x + w - 4.3, x + w - 2.9, a, b, z0 - 3.4, z0 - 2.2, .55, 3), 'metal', .4, 0)
        for y in (a + 1, b - 1): objeto(n + '-soporte', blanda(x + w - 4.1, x + w - 3.1, y - .5, y + .5, z0 - 2.6, z0, .3, 3), 'metal', .4, 0)
def bolsa(n, x, z, r, sem):
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=3, radius=1)
    for v in bm.verts:
        p = v.co.copy(); a = math.atan2(p.y, p.x); q = max(0, p.z) ** 3; k = 1 + .22 * noise.noise(p * 1.7 + Vector((sem, 0, 0))) + .1 * abs(noise.noise(p * 5 + Vector((sem, 3, 0)))) + .07 * q * math.sin(a * 9)
        h = p.z * .72 if p.z < .86 else .62 + (p.z - .86) * 3.2; e = 1 if p.z < .86 else 1 + (p.z - .86) * 2
        v.co = B(x, F, z) + Vector((p.x * r * k * e, p.y * r * k * e, max(0, (h + .62) * r * k * .95)))
    objeto(n, bm, 'bolsa', .5, .6)
def caja(n, x, z, w, h, d, giro, solapas):
    """Caja de mudanza con las solapas abiertas."""
    T = Matrix.Translation(B(x + w / 2, F, z + d / 2)) @ Matrix.Rotation(giro, 4, 'Z'); p = []
    def tabla(a, b, c, m=Matrix.Identity(4), t='carton'): bm = blanda(-a / 2, a / 2, F - b / 2, F + b / 2, -c / 2, c / 2, .25, 6); o = objeto(n, bm, t, 0, .4); o.data.transform(T @ m)
    tr = lambda a, b, c: Matrix.Translation((a, b, c))
    tabla(w, h, .7, tr(0, -d / 2, h / 2)); tabla(w, h, .7, tr(0, d / 2, h / 2)); tabla(.7, h, d, tr(-w / 2, 0, h / 2)); tabla(.7, h, d, tr(w / 2, 0, h / 2)); tabla(w, .6, d, tr(0, 0, .4)); tabla(3, h * .5, .2, tr(0, -d / 2 - .4, h * .75), 'cinta')
    for (a, b, eje, s), g in zip(((0, -d / 2, 'X', -1), (0, d / 2, 'X', 1), (-w / 2, 0, 'Y', -1), (w / 2, 0, 'Y', 1)), solapas):
        l = d * .45 if eje == 'X' else w * .35; m = tr(a, b, h) @ (Matrix.Rotation(-s * g, 4, 'X') if eje == 'X' else Matrix.Rotation(s * g, 4, 'Y')) @ tr(0, 0, l / 2); tabla(w - .8 if eje == 'X' else .6, l, .6 if eje == 'X' else d - .8, m)
def silla(n, m):
    for a in (-6, 6):
        for b in (-5.5, 5.5): objeto(n, blanda(a - .9, a + .9, F - 14, F, b - .9, b + .9, .5, 5), 'madera').data.transform(m)
    objeto(n, blanda(-7.2, 7.2, F - 16, F - 14, -6.8, 6.8, .8, 3), 'madera').data.transform(m)
    for b in (-5.5, 5.5): objeto(n, blanda(-7, -5.2, F - 32, F - 15, b - .9, b + .9, .6, 5), 'madera').data.transform(m)
    for y in (30, 25.5, 21): objeto(n, blanda(-6.6, -5.6, F - y - 1.4, F - y + 1.4, -5.5, 5.5, .45, 5), 'madera').data.transform(m)
def planta(n, x, y, z, largo, cuantas, telas, alto, sem, ancho=2.4, tope=1e9):
    """Hojas de verdad: cada una con su nervadura, su doblez y su peso."""
    r = np.random.default_rng(sem); por = {t: bmesh.new() for t in telas}; tallos = bmesh.new()
    for i in range(cuantas):
        a = i * 2.39996 + r.uniform(-.3, .3); h = (i / cuantas) ** .8 * alto; e = r.uniform(.25, 1.0) * (1.25 - .6 * i / cuantas); l = largo * r.uniform(.7, 1.15); d = Vector((math.cos(a), math.sin(a), 0)); lado = Vector((-d.y, d.x, 0)); p = B(x, y - h * .8, z) + d * .5; s = math.pi / 2 - e; bm = por[telas[i % len(telas)]]; ant = None; N = 8
        for j in range(N + 1):
            t = j / N; w = ancho * math.sin(math.pi * min(1, max(0, (t - .22) / .78)) ** .75) + .18; dr = d * math.cos(s) + Vector((0, 0, math.sin(s))); up = lado.cross(dr); q = p.copy(); q.y = min(q.y, tope)
            f = [bm.verts.new(q + lado * w - up * w * .35), bm.verts.new(q), bm.verts.new(q - lado * w - up * w * .35)]
            if ant: bm.faces.new((ant[0], ant[1], f[1], f[0])); bm.faces.new((ant[1], ant[2], f[2], f[1]))
            ant = f; p += dr * l / N; s -= (1.9 / N) * (.35 + t) * r.uniform(.8, 1.2)
    tallos.free()
    for t, bm in por.items(): objeto(f'{n}-{t}', bm, t, .15, .4, None, 'hoja')
def cascotes(n, x, z, cuantos, sem):
    r = np.random.default_rng(sem); bm = bmesh.new()
    for i in range(cuantos):
        s = r.uniform(.5, 2.4) * (1 - .5 * i / cuantos); a = r.uniform(0, 6.3); d = abs(r.normal(0, 9)); b2 = bmesh.new(); bmesh.ops.create_icosphere(b2, subdivisions=1, radius=1); m = Matrix.Translation(B(x + math.cos(a) * d, F - s * .3, min(80, z + math.sin(a) * d * .6))) @ Matrix.Rotation(r.uniform(0, 6), 4, 'Z') @ Matrix.Diagonal((s, s * r.uniform(.5, 1), s * r.uniform(.25, .5), 1)); me = bpy.data.meshes.new('t'); b2.to_mesh(me); b2.free(); me.transform(m); bm.from_mesh(me); bpy.data.meshes.remove(me)
    objeto(n, bm, 'revoque', 0, .3, None, False)
def bollo(n, x, z, r, sem):
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=2, radius=1)
    for v in bm.verts: v.co = B(x, F - r * .7, z) + v.co * r * (1 + .45 * noise.noise(v.co * 2.3 + Vector((sem, 0, 0))))
    objeto(n, bm, 'papel', 0, 0, None, False)
