"""La nave nodriza y los drones, copiados de los diseños que pasó Cris (2026-12-26): chapas claras con óxido encima de una maraña de caños,
luces ámbar y brazos articulados con pinzas. La nave la usa tormenta.py (cielo de los Caps. 1, 2 y 7); acá se hacen los dibujos del dron.
    python herramientas/invasores.py            todos los cuadros, a arte/dron.png, arte/dron-n.png y datos/dron.json
    python herramientas/invasores.py vuela_0    un cuadro solo, para mirar (modelos/dron/)
Medidas en píxeles del juego. El dron mira a la derecha y el medio de su cuerpo es el (0, 0, 0): x hacia adelante, y hacia el fondo, z para arriba."""
import bpy, json, math, os, random, sys
import numpy as np
from mathutils import Matrix, Vector
from PIL import Image
import ente
from ente import bola, curva, malla, tubo
D = ente.D; SALE = f'{D}/modelos/dron'
rad = math.radians

def chapa(sup, u0, u1, a0, a1, mat, alto=1., canto=1.2, corre=lambda t: 0., n=10, m=10):
    """Una chapa curva pegada a la superficie sup(u, a, sube). corre(t): cuánto se mete el borde de adelante y el de atrás, para que no sea recto."""
    vs, fs = [], []
    for sube in (alto, alto - canto):
        for i in range(n + 1):
            for k in range(m + 1):
                t = k / m; d = corre(t); vs.append(sup(u0 + (u1 - u0) * i / n + d, a0 + (a1 - a0) * t, sube))
    w = m + 1; b = (n + 1) * w
    for i in range(n):
        for k in range(m): fs.append((i * w + k, i * w + k + 1, (i + 1) * w + k + 1, (i + 1) * w + k))
    borde = [k for k in range(w)] + [i * w + m for i in range(1, n + 1)] + [n * w + k for k in range(m - 1, -1, -1)] + [i * w for i in range(n - 1, 0, -1)]
    fs += [(p, q, q + b, p + b) for p, q in zip(borde, borde[1:] + borde[:1])]
    o = malla('chapa', vs, fs, mat); o.data.validate(); import bmesh; bm = bmesh.new(); bm.from_mesh(o.data); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(o.data); bm.free()
    for p in o.data.polygons[n * m:]: p.use_smooth = False
    return o

def cano(a, b, r, mat, lados=12): return tubo([a, b], lambda t: r, mat, lados)
def brazo(pts, r0, r1, mat, junta, paso):
    """Un brazo de anillos: chapa y junta, una atrás de la otra."""
    C = curva(pts, 14); L = [0.]
    for p, q in zip(C, C[1:]): L.append(L[-1] + (q - p).length)
    tubo(C, lambda t: (r0 + (r1 - r0) * t) * .72, junta, 7); n = max(2, round(L[-1] / paso))
    def en(l):
        i = max(1, next((i for i, v in enumerate(L) if v >= l), len(L) - 1)); return C[i - 1].lerp(C[i], (l - L[i - 1]) / max(1e-6, L[i] - L[i - 1]))
    for k in range(n):
        a, b = L[-1] * (k + .1) / n, L[-1] * (k + .78) / n; r = r0 + (r1 - r0) * k / n; cano(en(a), en(b), r, mat, 9)
    return C[-1], (C[-1] - C[-3]).normalized()
def pinza(p, d, abre, largo, r, mat, junta, dedos=3):
    """La garra: una muñeca y dedos de dos tramos. abre: de 0 (cerrada) a 1."""
    l = d.cross(Vector((0, 1, 0))); l = l.normalized() if l.length > .1 else Vector((0, 0, 1)); cano(p - d * r, p + d * largo * .3, r * 1.35, mat, 9); b = p + d * largo * .3
    for k in range(dedos):
        s = (l, -l, Vector((0, -1, 0)))[k]; c = b + d * largo * .3 + s * largo * (.22 + .3 * abre); e = b + d * largo * (.85 - .2 * abre) + s * largo * (.02 + .34 * abre)
        tubo([b + s * r * .7, c], lambda t: r * .62, junta, 6); tubo([c, e], lambda t: r * .7 * (1 - t) + .22, mat, 6)

# ---------- la nave ----------
def nave(chapas, fierro, luz):
    """Como en las cuatro vistas de Cris, con la proa a la izquierda: 220 de largo. Devuelve lo que tiene luz propia, para prenderlo aparte."""
    r = random.Random(4); X = lambda u: -110 + 220 * u; luces = []
    def gordo(u): return max(.02, math.sin(math.pi * min(1, max(0, u)) ** .92)) ** .62
    def sup(u, a, sube): g = gordo(u); return Vector((X(u), -math.cos(a) * (27 * g + sube), math.sin(a) * ((22 if a > 0 else 19) * g + sube) + (3 * g if a > 0 else 0)))
    U = [i / 70 for i in range(71)]; vs = [sup(u, 2 * math.pi * k / 32 - math.pi, -3.4 * min(1, gordo(u) * 1.6)) for u in U for k in range(32)]
    malla('adentro', vs, [(i * 32 + k, i * 32 + (k + 1) % 32, (i + 1) * 32 + (k + 1) % 32, (i + 1) * 32 + k) for i in range(70) for k in range(32)], fierro)
    # las chapas: el lomo y la panza, cada tramo cortado en paños, y en el medio la franja de caños
    cortes = [.012, .15, .27, .385, .5, .60, .745, .86, .985]
    for i, (a, b) in enumerate(zip(cortes, cortes[1:])):
        if i == 5: continue # ahí va el collar
        for lado in (1, -1):
            paños = [(9, 48), (52, 90)] if i % 2 else [(9, 34), (38, 90)]
            if i == 0: paños = [(24, 56), (60, 90)] # el pico abierto, para que asome el ojo
            for k, (p, q) in enumerate(paños):
                z = (lambda t, s=r.choice((-1, 1)), v=r.uniform(.3, .7): .011 * s * (1 if t > v else -1)) if 0 < i < 7 else (lambda t: 0.)
                f = (lambda g: rad(g)) if lado == 1 else (lambda g: rad(180 - g)); chapa(sup, a + .006, b - .006, f(p), f(q), chapas, r.uniform(.4, 1.3), 2.6, z)
            for k, (p, q) in enumerate([(-14 - 14 * (i == 0), -40 - 8 * (i == 0)), (-44 - 8 * (i == 0), -74)]):
                if k and i in (3, 4): continue # la panza abierta, con los brazos
                f = (lambda g: rad(g)) if lado == 1 else (lambda g: rad(-180 - g)); chapa(sup, a + .008 + .03 * (i == 0), b - .008, f(p), f(q), chapas, r.uniform(.2, 1.1), 2.4, lambda t, s=(-1) ** (i + k): .009 * s * (1 if t > .5 else -1))
    for g in (5, 0, -5, -10): # los caños de la franja
        tubo([sup(.05 + .9 * k / 60, rad(g), -1.6 + .5 * math.sin(k * 1.7 + g)) for k in range(61)], lambda t, g=g: 1.1 + .55 * (int(t * 60 + g) % 7 < 2), fierro, 8)
    for i in range(15): u = .1 + .8 * i / 14 + r.uniform(-.01, .01); p = sup(u, rad(-2), .2); cano(p, p + Vector((r.uniform(2, 5), 0, 0)), r.uniform(1.8, 2.8), fierro)
    for i in range(20):
        u = r.uniform(.13, .93); p = sup(u, rad(r.choice((3, -3, -8))), 1.0); luces.append(cano(p, p + Vector((r.uniform(1.5, 4), 0, 0)), .75, luz, 6))
    # la proa: el pico abierto con el ojo grande y dos chicos al lado
    for x, y, z, q in ((-95, -9, -.5, 6.2), (-83, -18.5, .5, 3.3), (-73, -22, 1, 2.5)):
        d = Vector((-.8, -.6, 0)); p = Vector((x, y, z)); cano(p + d * -5, p + d * 2.4, q * 1.35, fierro, 18); tubo([p + d * 2.4, p + d * 3.3], lambda t: q * 1.42, chapas, 18); luces.append(cano(p + d * 3, p + d * 3.8, q * .98, luz, 16))
    for x, y, z, q in ((-66, -13, -17, 2.6), (-56, -15, -19.5, 2.6), (-60, -20, -12, 2.8)): cano((x + 24, y, z), (x, y, z), q * 1.25, fierro, 12); luces.append(cano((x + .2, y, z), (x - .9, y, z), q * .85, luz, 12))
    # el collar, con la ventana del hangar
    for a, b in ((.603, .742),): chapa(sup, a, b, rad(-58), rad(70), chapas, 4.6, 6, lambda t: 0., 14, 22); chapa(sup, a, b, rad(110), rad(238), chapas, 4.6, 6)
    def ovalo(w, h, y): # un estadio pegado al collar
        c = sup(.672, rad(12), 4.8); return [c + Vector((math.copysign(max(0, w - h), math.cos(t)) + h * math.cos(t), y, h * math.sin(t))) for t in (2 * math.pi * k / 40 for k in range(41))]
    tubo(ovalo(12.5, 6.4, -.6), lambda t: 1.6, chapas, 8); v = ovalo(11.6, 5.6, -.4)[:-1]; luces.append(malla('hangar', v, [tuple(range(40))], luz, False))
    for k in range(-3, 4): c = sup(.672, rad(12), 4.8); cano(c + Vector((k * 3.1, -.9, -5.3)), c + Vector((k * 3.1 - 1, -.9, 5.3)), .35, fierro, 5)
    # la cúpula del lomo, con sus costillas, las torretas, las antenas y las chimeneas
    bola((36, 0, 20), (25, 15, 12), fierro)
    for k in range(4): a = k * 13; S = lambda u, q, s: Vector((36 + (25 + s) * math.cos(math.pi * (1 - u)), -(15 + s) * math.sin(math.pi * u) * math.cos(q), 20 + (12 + s) * math.sin(math.pi * u) * math.sin(q))); chapa(S, .08 + .22 * k, .27 + .22 * k, rad(18), rad(162), chapas, 1.2, 2.4)
    for x, y in ((-30, -8), (-8, 5)):
        z = 26 if x < -20 else 29; bola((x, y, z), (8, 5.5, 3.6), chapas); cano((x + 2, y, z - 5), (x + 2, y, z), 5, fierro)
        for q in (-1.7, 1.7): cano((x - 6, y + q, z + .8), (x - 19, y + q, z + 2.6), .85, fierro, 7)
    for x, z, h in ((22, 32, 15), (28, 33, 8), (44, 32, 12), (-48, 22, 8), (-60, 19, 6), (6, 27, 8), (75, 20, 8)): tubo([(x, 0, z - 4), (x + h * .35, 0, z + h)], lambda t: .75 - .4 * t, fierro, 6)
    for x, y, z, h in ((66, 0, 22, 15), (80, -4, 18, 12), (90, 3, 14, 8)): cano((x, y, z - 6), (x + 4, y, z + h), 2.7, fierro, 12); cano((x + 3.4, y, z + h - 3), (x + 4.1, y, z + h + .4), 3.2, chapas, 12)
    # la panza: el bulbo con la boca de luz, las cajas, los brazos y los cables
    bola((22, 0, -16), (30, 19, 13), fierro)
    P = lambda u, a, s: Vector((22 - (30 + s) * math.cos(math.pi * u), -(19 + s) * math.sin(math.pi * u) * math.cos(a), -16 + (13 + s) * math.sin(math.pi * u) * math.sin(a)))
    for k in range(3): chapa(P, .1 + .27 * k, .34 + .27 * k, rad(-28), rad(-152), chapas, 1., 2.)
    cano((22, 0, -27), (22, 0, -31.5), 9, chapas, 20); luces.append(cano((22, -1, -31), (22, -1, -32.6), 6.2, luz, 18))
    for x, y, z in ((-8, -22, -13), (62, -17, -14), (-34, -18, -15)): chapa(lambda u, a, s: Vector((x + (u - .5) * 17, y - (5 + s) * math.cos(a), z + (5 + s) * math.sin(a))), 0, 1, rad(-95), rad(95), chapas, 0, 3); [luces.append(cano((x - 4 + k * 2.6, y - 5.2, z - 2), (x - 4 + k * 2.6, y - 5.2, z + 1.6), .8, luz, 6)) for k in range(4)]
    for pts, ab in ((((4, -12, -24), (0, -16, -33), (3, -16, -41), (-1, -16, -47)), .7), (((-16, -14, -22), (-26, -18, -28), (-36, -18, -27), (-43, -18, -31)), .9), (((40, -12, -24), (46, -15, -33), (42, -15, -41), (45, -15, -46)), .6), (((56, 4, -20), (62, 6, -29), (60, 6, -36), (63, 6, -40)), .6)):
        p, d = brazo(pts, 2.4, 1.7, chapas, fierro, 3.4); pinza(p, d, ab, 8, 1.7, chapas, fierro, 2)
    for i in range(9): x = r.uniform(-72, 74); w = r.uniform(7, 15); z = -19 * gordo((x + 110) / 220) + 1; h = r.uniform(4, 9); tubo(curva([(x, -9, z), (x + w * .5, -11, z - h), (x + w, -9, z)], 8), lambda t: .55, fierro, 6)
    for i in range(9): x = 8 + i * 3.4; tubo([(x, -6, -28), (x, -6, -31 - r.uniform(1, 8))], lambda t: .7 - .5 * t, fierro, 5)
    # la popa: las toberas
    for y, z in ((-10, 5), (9, 6), (-9, -7), (9, -7)): cano((88, y, z), (108, y, z), 5.4, fierro, 16); cano((101, y, z), (109, y, z), 6.6, chapas, 16); luces.append(cano((108.5, y, z), (109.6, y, z), 4.9, luz, 14))
    return luces

# ---------- el dron ----------
AN, AL = 104, 100
ente.PALETA = np.array([[int(h[i:i + 2], 16) for i in (0, 2, 4)] for h in ('14100f 211b19 332a27 473c37 5f524a 7a6c61 968779 b1a292 cbbeac e4dac8 5a3626 7e4c30 a06a44 6a4216 b87820 f0b040 ffdc80 fff6d0 5a1410 b8301c ff7a40').split()], float)

# hacia dónde va cada brazo según lo que hace: (de dónde sale, dónde termina), los cuatro de adelante y los finos de atrás
SALEN = [(9, -6, -8), (2, -8, -9), (-6, -7, -9), (-12, -5, -7), (6, 5, -8), (-3, 6, -9), (-10, 5, -8)]
POSES = {
    'cuelga': [(25, -14, -25), (8, -15, -37), (-13, -12, -32), (-32, -9, -18), (19, 12, -32), (0, 14, -38), (-21, 12, -30)],
    'junta': [(29, -14, -20), (18, -15, -31), (-9, -12, -27), (-31, -9, -13), (24, 12, -28), (6, 14, -31), (-22, 12, -20)],
    'tira': [(38, -12, -15), (32, -14, -27), (17, -13, -34), (-27, -9, -3), (34, 12, -22), (22, 14, -32), (-29, 12, -9)],
    'carga': [(10, -13, -33), (3, -15, -37), (-5, -12, -36), (-15, -9, -31), (8, 12, -36), (0, 14, -36), (-10, 12, -33)],
    'piso': [(41, -12, -9), (27, -16, -10), (-21, -15, -10), (-39, -9, -9), (34, 12, -8), (13, 16, -10), (-31, 12, -8)],
    'encoge': [(25, -13, -10), (13, -16, -12), (-14, -14, -12), (-28, -9, -8), (22, 12, -11), (4, 14, -12), (-20, 12, -10)],
    'cae': [(28, -12, 15), (14, -17, 19), (-13, -16, 21), (-31, -9, 17), (22, 12, 20), (2, 14, 25), (-22, 12, 20)],
}
def dron(pose='cuelga', onda=0., mece=2., abre=.6, cabeceo=0., ojo=1., x=0., z=0., gira=24., rola=0., roto=False):
    """onda: por dónde va el vaivén de los brazos. abre: las pinzas. cabeceo: la trompa para abajo, en grados. ojo: 1 prendido, 2 fijando, 0 apagado."""
    M = ente.material; ch = M('chapa', 'c8bcaa', '9a7860', .16, .45); os_ = M('chapa2', 'a4968a', '7e5a42', .2, .4); fi = M('fierro', '54483f', '2c2420', .5, .5); ne = M('hueco', '241c19', None, brillo=.2)
    am = M('ambar', 'f0b040' if ojo else '332a27', None, brillo=.9, luz=float(ojo > 0)); cl = M('claro', 'fff6d0' if ojo else '473c37', None, brillo=.9, luz=float(ojo > 0)); aro = M('aro', 'ffdc80' if ojo > 1 else ('b87820' if ojo else '332a27'), None, brillo=.9, luz=float(ojo > 0))
    RX, RY, RZ = 22., 14., 13.5
    def sup(u, a, s): # u de la cola (0) a la trompa (1); a: 0 el costado de acá, 90 el lomo
        q = math.pi * u; g = math.sin(q) ** .72; return Vector((-math.cos(q) * (RX + s), -math.cos(a) * (RY * g + s), math.sin(a) * ((RZ if a > 0 else 9.) * g + s) + (1.5 * g if a > 0 else 0)))
    bola((0, 0, 0), (RX - 2, RY - 1.8, 10.5), ne)
    # el caparazón: cinco chapas que se pisan, con el borde ondulado
    for i, (a, b, baja) in enumerate(((.03, .2, 4), (.225, .37, -4), (.40, .545, -12), (.575, .72, -4), (.75, .93, 20))):
        chapa(sup, a, b, rad(baja), rad(180 - baja), ch, 1.1 + .25 * i, 2.6, lambda t, i=i: .018 * math.sin(t * math.pi * 6 + i), 8, 26)
    for u in (.212, .385, .56, .735): tubo([sup(u, rad(g), -.4) for g in range(-5, 186, 10)], lambda t: .75, fi, 6)
    # abajo: caños, la reja del costado y los escapes
    for g, r in ((-14, 1.5), (-30, 1.7), (-48, 1.5)): tubo([sup(.12 + .74 * k / 20, rad(g), -.4 + .5 * math.sin(k * 1.4 + g)) for k in range(21)], lambda t, r=r: r * (1 + .22 * (int(t * 20) % 4 == 0)), fi, 8)
    tubo([Vector((-7 + (4.2 if math.cos(t) > 0 else -4.2) + 3 * math.cos(t), -14.4, -2.6 + 3 * math.sin(t))) for t in (2 * math.pi * k / 24 + .01 for k in range(25))], lambda t: 1.1, os_, 7); [cano((-12 + 2.5 * k, -14.6, -4.6), (-12 + 2.5 * k, -14.6, -.6), .55, os_, 5) for k in range(5)]
    for p, d in (((-15, -8, -5), (-1, -.3, -.35)), ((-15, -5, 9), (-.9, -.1, .55))): p, d = Vector(p), Vector(d).normalized(); cano(p, p + d * 9, 2.2, os_, 10); cano(p + d * 8.8, p + d * 9.5, 1.5, am, 8)
    for q, h in (((-9, -3, 13), (-9, 0, 10)), ((-6, -3, 14), (-5, 0, 6)), ((3, 0, 15), (-2, 0, 6))): tubo([q, Vector(q) + Vector(h)], lambda t: .62 - .2 * t, os_, 6)
    # la cara: el ojo grande, uno chico a cada lado y otro en la frente
    d = Vector((.86, -.5, -.06)).normalized(); p = Vector((15.5, -5.5, -1)); cano(p - d * 5, p + d * 2.6, 7.2, fi, 24); tubo([p + d * 1.6, p + d * 3.4], lambda t: 6.9, os_, 24); cano(p + d * 3, p + d * 3.7, 5.5, ne, 24)
    cano(p + d * 3.4, p + d * 4.2, 4.6 if ojo < 2 else 5.2, aro, 20); cano(p + d * 4, p + d * 4.7, 3.5, am, 20); bola(p + d * 4.4, 2.5, cl, n=10)
    for q, r in (((13.5, -14, -2.5), 1.7), ((19.5, 5, -2.5), 1.6)): q = Vector(q); cano(q - d * 4, q + d * 1.2, r * 1.5, os_, 10); cano(q + d, q + d * 1.7, r, am, 10)
    # los brazos
    for i, (s, f) in enumerate(zip(SALEN, POSES[pose])):
        s, f = Vector(s), Vector(f); fino = i in (3, 6); fondo = i > 3; w = math.sin(onda + i * 1.7) * mece; v = math.cos(onda + i * 2.3) * mece
        f = f + Vector((w, 0, v * .6)); m1 = s + Vector(((f.x - s.x) * .12 + v * .5, (f.y - s.y) * .5, (f.z - s.z) * .42)); m2 = s.lerp(f, .68) + Vector((-(f.x - s.x) * .10 - w * .7 + (3.5 if i % 2 else -3.5), 0, -2.5 if pose not in ('piso', 'encoge', 'cae') else 1.5))
        r = (1.15 if fino else 1.5 if fondo else 2.5); a = (fi if fondo else os_)
        if not fondo and not fino: bola(s + Vector((0, 0, 1)), 3.1, fi, n=10)
        e, q = brazo([s, m1, m2, f], r * 1.15, r * .8, a, ne, 3.1); pinza(e, q, abre, (9 if fondo else 11) if not fino else 6, r * .74, a if fondo else ch, a, 2 if fondo or fino else 3)
    for a, b in (((2, -12), (-6, -8)), ((12, -10), (6, -9))): tubo(curva([(a[0], a[1], -6), ((a[0] + b[0]) / 2, a[1] - 1, -12), (b[0], b[1], -7)], 8), lambda t: .6, fi, 6)
    G = Matrix.Translation((x, 0, z)) @ Matrix.Rotation(rad(rola), 4, 'X') @ Matrix.Rotation(rad(cabeceo), 4, 'Y') @ Matrix.Rotation(rad(-gira), 4, 'Z')
    for o in bpy.context.scene.objects:
        if o.type == 'MESH': o.matrix_world = G @ o.matrix_world

def cuadros():
    """nombre: (cómo está, ancho, alto, centro). El medio del cuerpo va en el medio del cuadro; roto, con el piso dos píxeles arriba del borde."""
    q = {}; c = lambda **k: (k, AN, AL, (0, 0)); T = 2 * math.pi; S = math.sin
    for i in range(12): t = T * i / 12; q[f'vuela_{i}'] = c(onda=t, mece=3, abre=.5 + .25 * S(t), cabeceo=4 + 2 * S(t))
    for i in range(8): t = T * i / 8; q[f'carga_{i}'] = c(pose='carga', onda=t, mece=1.2, abre=.12, cabeceo=2, ojo=2)
    for i in range(6): q[f'fija_{i}'] = c(pose='junta', onda=T * i / 6, mece=1., abre=.5 + .1 * i, cabeceo=12, x=(0, 1, 0, -1, 0, 0)[i], ojo=1 + (i % 3 > 0))
    for i in range(4): q[f'baja_{i}'] = c(pose='tira', onda=T * i / 4, mece=1.4, abre=1., cabeceo=26, ojo=2)
    for i in range(6): q[f'clavado_{i}'] = c(pose='piso', onda=T * i / 6, mece=(3, 2.4, 1.6, 1, 1, 1.2)[i], abre=(1, .8, .6, .5, .45, .5)[i], cabeceo=(18, 14, 10, 12, 10, 8)[i])
    for i in range(4): q[f'golpeado_{i}'] = c(pose='encoge', onda=i * 2., mece=3, abre=1., cabeceo=(-22, 14, -10, 6)[i], rola=(14, -10, 6, 0)[i], x=(-2, 1, -1, 0)[i], ojo=i % 2)
    for i in range(6): q[f'cae_{i}'] = c(pose='cae', onda=i * 1.6, mece=3, abre=.8, cabeceo=-8 + i * 11, rola=i * 6, ojo=i % 2)
    q['roto_0'] = (dict(pose='piso', onda=1., mece=2., abre=.2, cabeceo=15, rola=-16, ojo=0), AN, 44, (0, 11))
    return {f'dron_{k}': v for k, v in q.items()}
FPS = {'vuela': 12, 'carga': 10, 'fija': 14, 'baja': 14, 'clavado': 9, 'golpeado': 14, 'cae': 12, 'roto': 3}

def uno(q):
    ente.MATS.clear(); s = ente.nueva(); dron(**q[0]); ente.camara(s, *q[1:3], *q[3]); return ente.pixeles(s)

if __name__ == '__main__':
    os.makedirs(SALE, exist_ok=True); Q = cuadros(); pide = [f'dron_{a}' for a in sys.argv[1:] if f'dron_{a}' in Q]; parte = next((a[6:].split('/') for a in sys.argv if a.startswith('parte=')), None)
    if pide or parte:
        for i, k in enumerate(pide or Q):
            if parte and i % int(parte[1]) != int(parte[0]): continue
            for im, x in zip(uno(Q[k])[:2], ('', '-n')): Image.fromarray(im).save(f'{SALE}/{k}{x}.png')
        sys.exit()
    import subprocess
    n = os.cpu_count() or 2; ps = [subprocess.Popen([sys.executable, os.path.abspath(__file__), f'parte={i}/{n}'], stdout=subprocess.DEVNULL) for i in range(n)]
    if [p.wait() for p in ps].count(0) < n: raise SystemExit('falló un cuadro')
    W = 1024; x = y = h = 0; fr = {}; put = []; cuenta = {}
    for k in sorted(Q, key=lambda k: -Q[k][2]):
        w, al = Q[k][1:3]
        if x + w + 1 > W: x = 0; y += h + 1; h = 0
        fr[k] = [x, y, w, al]; put.append((k, x, y)); x += w + 1; h = max(h, al); a = k.rpartition('_')[0]; cuenta[a] = cuenta.get(a, 0) + 1
    for suf in ('', '-n'):
        o = Image.new('RGBA', (W, y + h))
        for k, a, b in put: o.paste(Image.open(f'{SALE}/{k}{suf}.png'), (a, b))
        o.save(f'{D}/arte/dron{suf}.png')
    json.dump({'cuadros': fr, 'anims': {a: [c, FPS[a[5:]]] for a, c in cuenta.items()}}, open(f'{D}/datos/dron.json', 'w')); print('dron', W, y + h, len(fr))
