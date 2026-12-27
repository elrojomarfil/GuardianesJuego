"""Cómo se mueve el Conglomerado y sus dibujos. Usa el modelo de conglomerado.py (modelos/conglomerado.blend) con su esqueleto.
    python herramientas/conglomerado_anda.py                  todos los cuadros, a arte/conglomerado.png, su -n.png y datos/conglomerado.json
    python herramientas/conglomerado_anda.py quieto_0 muere_9  esos cuadros solos, para mirar (modelos/conglomerado/)
    python herramientas/conglomerado_anda.py hoja            solo junta la hoja, con los cuadros que ya están hechos
    python herramientas/conglomerado_anda.py anima            deja las animaciones puestas en el .blend, una atrás de la otra, con una marca en cada una
Cada animación es una lista de momentos (POSES): dónde van la cadera, las manos y los pies; los brazos y las piernas llegan solos (alcanza). Encima va lo que
no para nunca: cada cabeza y cada brazo de los que quedaron pegados se mueve por su cuenta (_la_gente). Ángulos en grados: positivo es para la derecha, que es para donde mira."""
import json, math, os, subprocess, sys
import numpy as np
from PIL import Image
import conglomerado as c
D = c.D; SALE = f'{D}/modelos/conglomerado'; BLEND = os.environ.get('BLEND', c.BLEND)
AN, AL, LUPA, X0, BAJO = 300, 188, 4, -146, 5 # el cuadro antes de recortarlo: x de X0 a X0 + AN; BAJO: cuánto se ve por debajo del piso
PALETA = np.array([[int(h[i:i + 2], 16) for i in (0, 2, 4)] for h in ('0d0a0f 1b1015 2a161c 33202c 44303c 524350 655562 7a6a77 918390 aba0a6 2a2624 443d38 5f554d 7a6e63 958879 b1a594 cdc3ae e8dfc6 5a1a1e 862a2c b4504a 1c2329 2c3640 42505c 5a6a74 12301f 1c4a30 10683a 20a050 48e078 78f8a0 d0ffe0 5e4a2c 86703f b09a62').split()], float)
FPS = {'quieto': 7, 'camina': 9, 'grita': 10, 'mazazo': 12, 'suelta': 10, 'agarra': 12, 'tiene': 8, 'duele': 12, 'muere': 9, 'yace': 3}
CICLO = {'quieto', 'camina', 'tiene'}

# lo que se puede mover en cada momento, y cómo está si no se dice nada. manoD, manoI: cuánto se corre la muñeca; dedosD, dedosI: + cierra, - abre
BASE = dict(cad=(0, 0), tor=0, gira=0, manoD=(0, 0), manoI=(0, 0), palmaD=0, palmaI=0, dedosD=0, dedosI=0, pieI=(0, 0), pieD=(0, 0), cara=(0, 0, 0), boca=0, bocas=0, gente=1, caen=0, luz=1, panza=0, busca=0, tira=0)
P = lambda t, **k: (t, k)
POSES = {
    'quieto': (12, [P(0, cad=(0, 0), tor=-.8, manoD=(0, 0), manoI=(0, 0), boca=-7), P(.5, cad=(1.5, -2.2), tor=1.4, manoD=(4, -4), manoI=(-3, -3), boca=0, dedosD=8, dedosI=9, panza=1, luz=1.25), P(1, cad=(0, 0), tor=-.8, manoD=(0, 0), manoI=(0, 0), boca=-7)]),
    # avanza 44 por vuelta, parejo, para que no patine lo que apoya: estira la mano grande, la clava y se arrastra; atrás viene la pierna con el que quedó sentado, y adelante lo llevan los dos que gatean
    'camina': (16, [P(0, cad=(-4, -7), tor=9, manoD=(20, -30), manoI=(18, -14), pieI=(-11, 0), pieD=(14, 0), dedosD=6, boca=-5), P(.14, cad=(1, -9), tor=11, manoD=(11.5, -33), manoI=(12, -20), pieI=(-6, 4), pieD=(8, 0), dedosD=16, boca=-3), P(.32, cad=(5, -5), tor=7, manoD=(1.5, -31), manoI=(-2, -26), pieI=(3, 5), pieD=(0, 0), dedosD=18, dedosI=8, boca=0, panza=.8),
        P(.5, cad=(3, -6), tor=6, manoD=(-5.5, -28), manoI=(-14, -27), pieI=(11, 0), pieD=(-8, 0), dedosD=9, dedosI=12, boca=-3), P(.66, cad=(1, -8), tor=5, manoD=(-4, -9), manoI=(-24, -23), pieI=(4, 0), pieD=(-15, 0), dedosD=-6, boca=-6), P(.84, cad=(-2, -5), tor=6, manoD=(14, -6), manoI=(-6, -6), pieI=(-4, 0), pieD=(0, 3), dedosD=-14, boca=2, panza=-.6), P(1, cad=(-4, -7), tor=9, manoD=(20, -30), manoI=(18, -14), pieI=(-11, 0), pieD=(14, 0), dedosD=6, boca=-5)]),
    'grita': (14, [P(0, boca=-7), P(.16, cad=(-1, -8), tor=10, manoD=(-10, -14), manoI=(12, -12), boca=-14, bocas=-9, dedosD=16, dedosI=16, cara=(0, 8, 0)), P(.36, cad=(-2, 2), tor=-10, manoD=(10, 34), manoI=(-10, 32), dedosD=-16, dedosI=-16, boca=17, bocas=8, gente=2.6, luz=1.9, cara=(0, -14, -4), panza=1.5), P(.72, cad=(-1, 1), tor=-7, manoD=(14, 26), manoI=(-13, 25), dedosD=-12, dedosI=-12, boca=14, bocas=6, gente=2.6, luz=1.6, cara=(0, -10, 5), panza=1), P(1, boca=-7)]),
    # el mazazo (pedido de Cris): junta las dos manos, las lleva atrás y barre de costado a la altura del pecho; agachado pasa por arriba. Pega en los cuadros 8 y 9
    'mazazo': (17, [P(0, boca=-7), P(.16, cad=(-2, -5), tor=2, gira=-6, manoD=(-62, -4), manoI=(56, 6), palmaD=30, palmaI=-20, dedosD=26, dedosI=26, boca=-4), P(.34, cad=(-7, -2), tor=-9, gira=-40, manoD=(-132, 56), manoI=(44, 62), palmaD=-40, palmaI=40, dedosD=44, dedosI=44, boca=8, bocas=5, luz=1.5, gente=1.5), P(.42, cad=(-8, -2), tor=-11, gira=-44, manoD=(-136, 60), manoI=(40, 66), palmaD=-46, palmaI=46, dedosD=46, dedosI=46, boca=13, bocas=6, luz=1.7, gente=1.8),
        P(.49, cad=(5, -10), tor=9, gira=14, manoD=(-52, -30), manoI=(126, -22), palmaD=6, palmaI=-40, dedosD=46, dedosI=46, boca=15, bocas=7, gente=2.2), P(.56, cad=(13, -12), tor=17, gira=46, manoD=(-4, -27), manoI=(170, -25), palmaD=-46, palmaI=-84, dedosD=46, dedosI=46, boca=13, bocas=7, gente=2.6, panza=2), P(.66, cad=(13, -11), tor=16, gira=52, manoD=(0, -18), manoI=(172, -16), palmaD=-58, palmaI=-96, dedosD=42, dedosI=42, boca=6, bocas=4, gente=2.2, panza=-1), P(.82, cad=(5, -8), tor=8, gira=16, manoD=(-24, -20), manoI=(74, -18), palmaD=-10, palmaI=-30, dedosD=20, dedosI=20), P(1, boca=-7)]),
    # se sacude y se arranca a uno de los que lleva pegados: el que se va, se va en el último cuadro
    'suelta': (14, [P(0, boca=-7), P(.18, cad=(-4, -9), tor=8, manoD=(-14, -18), manoI=(16, -16), dedosD=20, dedosI=20, boca=-10, bocas=-6, gente=1.8, cara=(0, 10, 0)), P(.34, cad=(-8, -4), tor=-9, gira=-10, manoD=(-6, 8), manoI=(-8, 10), boca=16, bocas=8, gente=3, luz=2.2, tira=.35, panza=-2), P(.5, cad=(7, -7), tor=9, gira=12, manoD=(6, -8), manoI=(8, -6), boca=10, bocas=7, gente=3, luz=1.4, tira=.55, panza=2), P(.66, cad=(-7, -5), tor=-8, gira=-8, manoD=(-4, 6), manoI=(-6, 6), boca=17, bocas=8, gente=3, luz=2.2, tira=.85, panza=-2), P(.84, cad=(3, -8), tor=7, manoD=(2, -8), manoI=(2, -10), boca=6, bocas=4, gente=2, luz=1.1, tira=1), P(1, boca=-7, tira=1)]),
    # se agacha y tira la mano larga al ras: cierra en el cuadro 6, y arrastra lo que agarró contra la panza
    'agarra': (12, [P(0, boca=-7), P(.24, cad=(-5, -8), tor=2, manoD=(-20, -16), palmaD=16, dedosD=-14, boca=-2, manoI=(6, -8)), P(.46, cad=(10, -14), tor=15, manoD=(40, -28), palmaD=-34, dedosD=-20, boca=9, bocas=4, manoI=(4, -22), busca=.6), P(.56, cad=(10, -14), tor=15, manoD=(37, -29), palmaD=-26, dedosD=22, boca=6, bocas=4, manoI=(10, -26), busca=1), P(1, cad=(4, -9), tor=11, manoD=(-24, -20), palmaD=22, dedosD=26, manoI=(34, -22), dedosI=12, boca=4, bocas=2, gente=2, busca=1, luz=1.4)]),
    'tiene': (8, [P(0, cad=(4, -9), tor=11, manoD=(-24, -20), palmaD=22, dedosD=26, manoI=(34, -22), dedosI=12, boca=4, bocas=2, gente=2, busca=1, luz=1.4, cara=(0, 8, 6)), P(.5, cad=(6, -12), tor=14, manoD=(-27, -22), palmaD=26, dedosD=30, manoI=(37, -24), dedosI=16, boca=14, bocas=6, gente=2.4, busca=1.2, luz=1.9, panza=1.6, cara=(3, 14, 12)), P(1, cad=(4, -9), tor=11, manoD=(-24, -20), palmaD=22, dedosD=26, manoI=(34, -22), dedosI=12, boca=4, bocas=2, gente=2, busca=1, luz=1.4, cara=(0, 8, 6))]),
    'duele': (7, [P(0, boca=-7), P(.2, cad=(-9, -5), tor=-12, manoD=(-20, 22), manoI=(-6, 14), dedosD=-14, dedosI=-14, boca=16, bocas=8, gente=3, luz=2.2, cara=(-2, -10, -14), panza=-2), P(.55, cad=(-6, -6), tor=-4, manoD=(-24, 0), manoI=(10, -6), dedosD=14, boca=8, bocas=4, gente=2, luz=.8, panza=1), P(1, boca=-7)]),
    # se le va una pierna, se agarra del aire, cae sobre los que lo llevaban; las cabezas se apagan de a una y al final las luces
    'muere': (20, [P(0, boca=-7), P(.1, cad=(-7, -4), tor=-13, manoD=(-10, 40), manoI=(-8, 34), dedosD=-16, dedosI=-16, boca=18, bocas=8, gente=3, luz=2.4, cara=(0, -14, -10)), P(.28, cad=(2, -17), tor=6, manoD=(12, -24), manoI=(0, -16), boca=10, bocas=5, gente=2.4, luz=1.7, pieI=(-6, 0)), P(.42, cad=(0, -20), tor=1, manoD=(16, -28), manoI=(-10, -28), boca=6, bocas=2, gente=1.6, luz=1.3, caen=.15, pieI=(-8, 0)), P(.56, cad=(6, -27), tor=13, manoD=(24, -46), palmaD=-34, manoI=(-14, -44), palmaI=26, dedosD=-8, dedosI=-8, boca=12, bocas=1, gente=1.2, luz=1, caen=.4, panza=4, pieI=(-14, 0), pieD=(10, 0)),
        P(.66, cad=(6, -24), tor=12, manoD=(24, -44), palmaD=-34, manoI=(-14, -42), palmaI=26, boca=4, gente=.7, luz=.75, caen=.6, panza=2, pieI=(-14, 0), pieD=(10, 0)), P(.84, cad=(7, -30), tor=17, manoD=(27, -50), palmaD=-42, manoI=(-15, -48), palmaI=34, dedosD=-14, dedosI=-14, boca=-2, bocas=-3, gente=.25, luz=.35, caen=.92, panza=5, pieI=(-15, 0), pieD=(11, 0), cara=(0, 12, 8)), P(1, cad=(7, -31), tor=18, manoD=(27, -51), palmaD=-44, manoI=(-15, -49), palmaI=36, dedosD=-16, dedosI=-16, boca=-6, bocas=-5, gente=0, luz=0, caen=1, panza=5, pieI=(-15, 0), pieD=(11, 0), cara=(0, 16, 10))])}

def momento(anim, i):
    """Los números del cuadro i, entre los dos momentos que le tocan."""
    if anim == 'yace': anim, i = 'muere', POSES['muere'][0] - 1
    n, l = POSES[anim]; u = i / n if anim in CICLO else i / (n - 1); k = max(j for j in range(len(l)) if l[j][0] <= u + 1e-9); k = min(k, len(l) - 2); a, b = l[k], l[k + 1]; f = (u - a[0]) / (b[0] - a[0]); f = f if anim == 'camina' else f * f * (3 - 2 * f); r = {}
    for q, v in BASE.items(): x, y = (np.array(m[1].get(q, v), float) for m in (a, b)); r[q] = x + (y - x) * f
    return u, r

def ry(g): a = math.radians(g); return np.array(((math.cos(a), 0, math.sin(a)), (0, 1, 0), (-math.sin(a), 0, math.cos(a))))
def rx(g): a = math.radians(g); return np.array(((1, 0, 0), (0, math.cos(a), -math.sin(a)), (0, math.sin(a), math.cos(a))))
def rz(g): a = math.radians(g); return np.array(((math.cos(a), -math.sin(a), 0), (math.sin(a), math.cos(a), 0), (0, 0, 1)))
def angulo(v): return math.degrees(math.atan2(v[0], v[2])) # desde arriba, para la derecha

class Cuerpo:
    """El esqueleto en un momento: para cada hueso, a dónde va lo que está atado a él (giro G y nacimiento N)."""
    def __init__(s, huesos): s.h = huesos; s.G, s.N = {}, {}
    def pon(s, n, g=np.eye(3), t=(0, 0, 0)):
        p, a, _ = s.h[n]
        if p is None: s.G[n], s.N[n] = g, a + t
        else: s.G[n] = s.G[p] @ g; s.N[n] = s.N[p] + s.G[p] @ (a - s.h[p][1]) + t
    def firme(s, n, g, z): # sigue al padre a lo largo, pero ni se inclina ni se hunde: va por el piso
        s.pon(n); s.G[n] = g; s.N[n] = np.array((s.N[n][0], s.N[n][1], s.h[n][1][2] + z))
    def alcanza(s, a, b, m, meta, gm):
        """Dobla a y b para que m, que nace al final de b, llegue a la meta (x, z). gm: cuánto gira m, además de lo que lo lleva b."""
        s.pon(a); p, q = s.N[a], np.array((meta[0], 0, meta[1])); u, v = s.h[b][1] - s.h[a][1], s.h[m][1] - s.h[b][1]; la, lb = math.hypot(u[0], u[2]), math.hypot(v[0], v[2]); d = q - p; d[1] = 0; l = min(max(np.linalg.norm(d), abs(la - lb) + .5), la + lb - .05)
        codo = 1 if u[0] * v[2] - u[2] * v[0] > 0 else -1; al = math.degrees(math.acos(np.clip((la * la + l * l - lb * lb) / (2 * la * l), -1, 1))); w = angulo(d) + codo * al; e = p + (la * math.sin(math.radians(w)), 0, la * math.cos(math.radians(w))); f = angulo(p + d / max(1e-6, np.linalg.norm(d)) * l - e)
        pad = s.G[s.h[a][0]]; ga = ry(w - angulo(u)); s.pon(a, pad.T @ ga); s.pon(b, ga.T @ ry(f - angulo(v))); s.pon(m, ry(gm))

def posa(anim, i, huesos):
    u, r = momento(anim, i); s = Cuerpo(huesos); X = lambda n: huesos[n][1]; H = {n for n in huesos}; s.pon('raiz'); s.pon('cadera', ry(r['tor'] * .25), (r['cad'][0], 0, r['cad'][1])); s.pon('torso', ry(r['tor'] * .75) @ rz(r['gira'])); s.pon('panza', ry(-r['tor'] * .3 + r['panza'] * 1.5), (r['panza'] * .4, -abs(r['panza']) * .3, -r['panza'] * .9))
    for l, k in (('D', 1), ('I', -1)):
        m = X('mano' + l); s.alcanza('brazo' + l, 'ante' + l, 'mano' + l, (m[0] + r['mano' + l][0] + r['cad'][0] * .5, m[2] + r['mano' + l][1]), float(r['palma' + l]))
        for n in sorted(q for q in H if q[:2] == 'd' + l): j = n[:-1]; a = -1 if X(j + 'a')[0] < huesos['mano' + l][2][0] + (3 if l == 'I' else 0) else 1; g = r['dedos' + l] * a + 3 * math.sin(2 * math.pi * u + int(j[2]) * 1.3) * float(r['gente'] > 0); s.pon(n, ry(g * (1 if n[-1] == 'a' else .9)))
    f = X('pieI'); s.alcanza('musloI', 'piernaI', 'pieI', (f[0] + r['pieI'][0], f[2] + r['pieI'][1]), 0); s.G['pieI'] = ry(-r['pieI'][1] * 1.2)
    m = huesos['piernaD'][2]; huesos = s.h = {**huesos, 'fin': ('piernaD', m, m)}; s.alcanza('musloD', 'piernaD', 'fin', (m[0] + r['pieD'][0], m[2] + r['pieD'][1]), 0); W = 2 * math.pi * u; aflo = r['caen']
    s.firme('sentado', ry(-3 * math.sin(W) * min(1, r['gente']) - 14 * aflo), r['pieI'][1] * .4 - 3 * aflo); s.pon('sentP', ry(2.5 * math.sin(W + 1) + 6 * aflo)); s.pon('sentQ', ry(-3 * math.sin(W + 1.4) + 0 * aflo))
    s.firme('rastra', ry(2 * math.sin(W + .5) * min(1, r['gente'])), r['pieD'][1] * .4 - 3 * aflo); s.pon('mujer', ry(2 * math.sin(W + 2) * min(1, r['gente']) + 3 * aflo)); s.firme('atras', ry(3 * math.sin(W + 1.2) * min(1, r['gente']) + 16 * aflo), -4 * aflo)
    e = float(r['tira']); tr = math.sin(W * 5) * (e > 0) * (e < 1); s.N['mujer'] = s.N['mujer'] + (11 * e + tr, 0, 0); s.N['sentado'] = s.N['sentado'] + (-10 * e - tr, 0, 0); s.N['atras'] = s.N['atras'] + (8 * e, 0, 5 * e + tr)
    _la_gente(s, r, W, anim); s.pon('cara', ry(r['cara'][2] + 1.5 * math.sin(W + 1)) @ rx(r['cara'][1] + 1.5 * math.sin(W)), (r['cara'][0], 0, 0)); s.pon('quijada', rx(r['boca']))
    return s, float(r['luz'])

def _la_gente(s, r, W, anim):
    """Los que quedaron adentro: cada uno tira para su lado. caen: se van aflojando, unos antes que otros."""
    az = np.random.default_rng(3); g = float(r['gente']); m = min(g, 1.6); anda = anim == 'camina'
    for n, padre, a, b, *_ in c.BRAZOS:
        f1, f2, f3 = az.uniform(0, 6.28, 3); k = az.integers(1, 3); fl = float(np.clip(r['caen'] * 1.7 - az.uniform(0, .7), 0, 1)); v = c.R(*b) - c.R(*a); al = angulo(v); suelto = n in ('b0', 'b1', 'b2', 'b5', 'b6', 'b9', 'b10'); amp = (9 if suelto else 3.5) * m; q = amp * math.sin(W * k + f1); w = 1.4 * amp * math.sin(W * k + f2)
        if n in ('b14', 'b15', 'b16'): q, w = (9 * math.sin(W + (n == 'b15') * 3.1), 9 * math.sin(W + 1.2 + (n == 'b15') * 3.1)) if anda else (1.5 * m * math.sin(W + f1), 2 * m * math.sin(W + f2))
        if n in ('b6', 'b8', 'b11', 'b7', 'b4') and r['busca'] > 0: q -= float(r['busca']) * {'b6': 34, 'b8': -46, 'b11': 22, 'b7': 14, 'b4': 10}[n]; w -= float(r['busca']) * {'b6': 30, 'b8': -40, 'b11': 0, 'b7': 0, 'b4': 0}[n] # los de adelante también manotean al que agarró
        if suelto and fl > 0: cae = (150 if al > 0 else -150) - al; cae = (cae + 180) % 360 - 180; q = q * (1 - fl) + cae * .72 * fl; w = w * (1 - fl) + (12 if al > 0 else -12) * fl
        s.pon(n, ry(q)); s.pon(n + 'b', ry(w)); s.pon(n + 'c', ry(1.2 * m * 6 * math.sin(W * k + f3)))
    for n, *_ in c.CABEZAS:
        f1, f2, f3 = az.uniform(0, 6.28, 3); k = az.integers(1, 3); lado = az.choice((-1, 1)); fl = float(np.clip(r['caen'] * 1.7 - az.uniform(0, .7), 0, 1)); m2 = m * (1 - fl)
        s.pon(n, ry(5 * m2 * math.sin(W * k + f1) + 17 * lado * fl) @ rz(7 * m2 * math.sin(W + f2)) @ rx(4 * m2 * math.sin(W * k + f3) + 24 * fl)); s.pon(n + 'm', rx(-5 + 6 * m2 * math.sin(W * k + f2) + float(r['bocas']) * (1 - fl) - 3 * fl))

# ---------- en Blender ----------
def abre():
    import bpy
    bpy.ops.wm.open_mainfile(filepath=BLEND); b = bpy.data.objects['huesos'].data.bones; return {x.name: (x.parent.name if x.parent else None, np.array(x.head_local), np.array(x.tail_local)) for x in b}
def coloca(s, cuadro=None):
    import bpy
    from mathutils import Matrix
    ob = bpy.data.objects['huesos']; T = lambda n: Matrix.Translation(s.N[n]) @ Matrix(s.G[n].tolist()).to_4x4() @ Matrix.Translation(-s.h[n][1])
    for b in ob.pose.bones:
        q = T(b.parent.name).inverted() @ T(b.name) if b.parent else T(b.name); B = b.bone.matrix_local; b.matrix_basis = B.inverted() @ q @ B
        if cuadro is not None: [b.keyframe_insert(x, frame=cuadro) for x in ('location', 'rotation_quaternion')]
def prepara():
    """El material que se mira de varias formas a la vez (color, relieve, hueco, datos, hondo) y la cámara de costado."""
    import bpy
    s = bpy.context.scene; s.render.engine = 'CYCLES'; s.cycles.samples = 1; s.cycles.use_denoising = False; s.cycles.max_bounces = 0; s.render.film_transparent = True; s.view_settings.view_transform = 'Raw'; s.render.filter_size = .01; s.render.threads_mode = 'FIXED'; s.render.threads = 1 if 'parte' in ' '.join(sys.argv) else 4
    k = bpy.data.objects.new('cam', bpy.data.cameras.new('cam')); s.collection.objects.link(k); s.camera = k; k.data.type = 'ORTHO'; k.data.ortho_scale = AN; k.location = (X0 + AN / 2, -400, AL / 2 - BAJO); k.rotation_euler = (math.pi / 2, 0, 0); k.data.clip_end = 900; s.render.resolution_x, s.render.resolution_y = AN * LUPA, AL * LUPA
    r = s.render.image_settings; r.file_format = 'OPEN_EXR'; r.color_mode = 'RGBA'; r.color_depth = '32'; s.cycles.use_adaptive_sampling = False
    m = bpy.data.materials.new('mira'); nt = m.node_tree; nt.nodes.clear(); L = nt.links.new; N = lambda t: nt.nodes.new('ShaderNode' + t); e = N('Emission'); o = N('OutputMaterial'); L(e.outputs[0], o.inputs[0]); col, dat = N('VertexColor'), N('VertexColor'); col.layer_name, dat.layer_name = 'color', 'datos'; g = N('NewGeometry'); ao = N('AmbientOcclusion'); ao.samples = 20; ao.inputs['Distance'].default_value = 13
    def cuenta(op, *v):
        n = N('Math'); n.operation = op
        for k, x in enumerate(v): (L(x, n.inputs[k]) if hasattr(x, 'links') else n.inputs[k].__setattr__('default_value', x))
        return n.outputs[0]
    def partes(x): n = N('SeparateXYZ'); L(x, n.inputs[0]); return n.outputs
    byte = lambda x, mul=1., suma=0.: cuenta('FLOOR', cuenta('MULTIPLY', cuenta('MINIMUM', cuenta('MAXIMUM', cuenta('MULTIPLY_ADD', x, mul, suma), 0.), 1.), 255.)); junto = lambda a, b, c_: cuenta('ADD', cuenta('MULTIPLY', a, 65536.), cuenta('MULTIPLY_ADD', b, 256., c_)) # tres números de 8 bits en cada canal: con una sola pasada alcanza
    qn = N('Attribute'); qn.attribute_name = 'quien'; roto = N('MixRGB'); L(g.outputs['Backfacing'], roto.inputs[0]); L(col.outputs[0], roto.inputs[1]); roto.inputs[2].default_value = (.27, .06, .08, 1); C, Q, n, p = partes(roto.outputs[0]), partes(dat.outputs[0]), partes(g.outputs['Normal']), partes(g.outputs['Position']); luz = cuenta('MULTIPLY_ADD', cuenta('GREATER_THAN', Q[2], .5), .5, cuenta('MULTIPLY', Q[1], .498)); x = N('CombineXYZ')
    for k, v in enumerate((junto(*[byte(a) for a in C]), junto(byte(n[0], .5, .5), byte(n[2], .5, .5), byte(ao.outputs['AO'])), junto(cuenta('MULTIPLY_ADD', qn.outputs['Fac'], 64., cuenta('FLOOR', cuenta('MULTIPLY', Q[0], 63.))), byte(luz), byte(p[1], .008, .5)))): L(v, x.inputs[k])
    L(x.outputs[0], e.inputs[0]); tp, mx = N('BsdfTransparent'), N('MixShader'); sin = cuenta('MULTIPLY', cuenta('GREATER_THAN', qn.outputs['Fac'], .5), 0.); sin.node.name = 'sin'; L(sin, mx.inputs[0]); L(e.outputs[0], mx.inputs[1]); L(tp.outputs[0], mx.inputs[2]); L(mx.outputs[0], o.inputs[0]); s.cycles.transparent_max_bounces = 256; me = bpy.data.objects['conglomerado'].data; me.materials.clear(); me.materials.append(m)
def mira(sin=0.):
    """Color, relieve (x, y, z), hueco, datos (brillo, luz, nódulo) y hondo de cada punto, y si hay algo."""
    import bpy
    bpy.data.materials['mira'].node_tree.nodes['sin'].inputs[1].default_value = sin; r = bpy.context.scene.render; r.filepath = f'/tmp/cong_{os.getpid()}.exr'; bpy.ops.render.render(write_still=True); im = bpy.data.images.load(r.filepath); im.colorspace_settings.name = 'Non-Color'; a = np.empty(AN * LUPA * AL * LUPA * 4, 'f4'); im.pixels.foreach_get(a); bpy.data.images.remove(im); a = a.reshape(AL * LUPA, AN * LUPA, 4)[::-1]; v = np.round(a[..., :3]).astype('i8'); b = np.stack([v >> 16 & 255, v >> 8 & 255, v & 255], -1).astype('f4') / 255
    C, G, Q = b[:, :, 0], b[:, :, 1], b[:, :, 2]; nx, nz = G[..., 0] * 2 - 1, G[..., 1] * 2 - 1; nod = Q[..., 1] >= .4999; return C, np.dstack([nx, -np.sqrt(np.clip(1 - nx * nx - nz * nz, 0, 1)), nz]), G[..., 2:3], np.dstack([(v[..., 2] >> 16 & 63) / 63., (Q[..., 1] - .5 * nod) / .498, nod]).astype('f4'), (Q[..., 2] - .5) / .008, (a[..., 3] > .5).astype('f4'), v[..., 2] >> 22 & 3

def pixeles(luz, sin=0.):
    """El cuadro en la paleta, con sombra de arriba a la izquierda como en la lámina, los contornos marcados (también los de adentro) y su relieve."""
    C, N, A, Q, Y, w, G = mira(sin); f = lambda a: a.reshape(AL, LUPA, AN, LUPA, -1).sum((1, 3)); W = f(w); chica = lambda a: f(a * w[..., None]) / np.maximum(1e-6, W); llena = W[..., 0] > .45 * LUPA ** 2
    col, nor, ao, dat = chica(C), chica(N), chica(A), chica(Q); y = np.where(w > 0, Y, 99).reshape(AL, LUPA, AN, LUPA).min((1, 3)); nor /= np.maximum(1e-3, np.linalg.norm(nor, axis=2, keepdims=True)); n = np.dstack([nor[..., 0], -nor[..., 2], nor[..., 1]]) # x, abajo y hacia el fondo
    l = np.array((-.42, .72, -.55)); l /= np.linalg.norm(l); d = nor @ np.array((l[0], l[2], l[1])); s = .5 + .74 * np.clip(d, 0, 1)[..., None] + .1 * np.clip(-nor[..., 1:2], 0, 1); s *= .3 + .78 * ao ** 1.25; s += .32 * dat[..., :1] * np.clip(d, 0, 1)[..., None] ** 14
    nod = dat[..., 2:3]; prende = dat[..., 1:2] * np.where(nod > .3, luz, 1. if luz > .2 else luz * 4); prende = np.clip(prende, 0, 1.25); c0 = np.where(nod > .3, col * (.55 + .45 * min(1, luz)), col); K = c0 * (s * (1 - np.minimum(1, prende)) + np.minimum(1, prende) * (.72 + .36 * np.clip(d, 0, 1)[..., None])) * 1.04 + np.maximum(0, prende - 1) * .5
    p = np.pad(y, 1, mode='edge'); v = np.stack([p[1:-1, :-2], p[1:-1, 2:], p[:-2, 1:-1], p[2:, 1:-1]]); atras = (y - v.min(0) > 3.4) & (y < 90) & (prende[..., 0] < .5); K[atras] *= .5 # detrás de un borde: la línea de tinta
    a = np.pad(llena, 1); borde = llena & ~(a[:-2, 1:-1] & a[2:, 1:-1] & a[1:-1, :-2] & a[1:-1, 2:]); K[borde] *= .42; K = K * 255; dd = (K[:, :, None] - PALETA[None, None]) * np.array([.6, .75, .55]); K = PALETA[(dd ** 2).sum(3).argmin(2)]
    al = (llena * 255).astype('u1'); I = np.dstack([K.astype('u1'), al]); R = np.dstack([((n[..., :2] * .8 * .5 + .5) * 255).clip(0, 255), (dat[..., :1] * 255).clip(0, 255)]).astype('u1'); R = np.dstack([R, al]); I[al == 0] = 0; R[al == 0] = 0
    B = I.copy(); B[(dat[..., 1] < .15) | (nod[..., 0] < .3) | (al == 0)] = 0; de = np.stack([f(((G == k) & (w > 0)).astype('f4'))[..., 0] for k in range(4)]).argmax(0); return I, R, B, de

def cuadros(): return [f'{a}_{i}' for a, (n, _) in POSES.items() for i in range(n)] + ['yace_0']
def punto_de(s, h, p, hs, ws, r):
    """Dónde queda un nódulo en el dibujo (x, y y radio), con el cuerpo en esa pose."""
    q = sum(w * (s.G[n] @ (np.array(p) - h[n][1]) + s.N[n]) for n, w in zip(hs, ws)); return [round(float(q[0]) - X0, 1), round(AL - BAJO - float(q[2]), 1), round(r, 1)]
def saca(lista):
    import bpy
    h = abre(); prepara(); nodos = json.loads(bpy.data.objects['conglomerado']['nodos'])
    for k in lista:
        a, _, i = k.rpartition('_'); s, luz = posa(a, int(i), h); coloca(s)
        json.dump([punto_de(s, h, *q) for q in nodos], open(f'{SALE}/{k}.json', 'w'))
        T = pixeles(luz); solo = pixeles(luz, 1.)
        for g in range(1, 4): # cada uno de los que se despegan, solo lo que se ve de él: va encima del cuerpo mientras sigue pegado
            for im, x in zip(T[:2], ('', '-n')): u = im.copy(); u[T[3] != g] = 0; Image.fromarray(u).save(f'{SALE}/{k}_p{g}{x}.png')
        for im, x in zip(solo[:3], ('', '-n', '-b')): Image.fromarray(im).save(f'{SALE}/{k}{x}.png')
def anima():
    import bpy
    h = abre(); f = 1; sc = bpy.context.scene
    for a, (n, _) in POSES.items():
        sc.timeline_markers.new(a, frame=f)
        for i in range(n): coloca(posa(a, i, h)[0], f); f += 1
    sc.frame_end = f - 1; sc.render.fps = 10; bpy.ops.wm.save_as_mainfile(filepath=BLEND, compress=True)

if __name__ == '__main__':
    os.makedirs(SALE, exist_ok=True); Q = cuadros(); pide = [a for a in sys.argv[1:] if a in Q]; parte = next((a[6:].split('/') for a in sys.argv if a.startswith('parte=')), None)
    if 'anima' in sys.argv: anima(); sys.exit()
    if parte: saca((pide or Q)[int(parte[0])::int(parte[1])]); sys.exit()
    n = min(os.cpu_count() or 2, len(pide or Q)) if 'hoja' not in sys.argv else 0; ps = [subprocess.Popen([sys.executable, os.path.abspath(__file__), f'parte={i}/{n}', *pide], stdout=subprocess.DEVNULL) for i in range(n)]
    if any([p.wait() for p in ps]): raise SystemExit('falló un cuadro')
    if pide: sys.exit()
    # la hoja: cada cuadro recortado, con cuánto se corrió desde (X0, arriba). Los _p1 a _p3 son los que se despegan
    W = 2048; x = y = alto = 0; fr = {}; put = []; todo = [k + p for k in Q for p in ('', '_p1', '_p2', '_p3')]; caja = {k: Image.open(f'{SALE}/{k}.png').getbbox() or (0, 0, 1, 1) for k in todo}
    for k in sorted(todo, key=lambda k: caja[k][1] - caja[k][3]):
        a, b, e, g = caja[k]; w, h = e - a, g - b
        if x + w > W: x = 0; y += alto + 1; alto = 0
        fr[k] = [x, y, w, h, a, b]; put.append((k, x, y)); x += w + 1; alto = max(alto, h)
    for suf in ('', '-n'):
        o = Image.new('RGBA', (W, y + alto))
        for k, a, b in put: o.paste(Image.open(f'{SALE}/{k}{suf}.png').crop(caja[k]), (a, b))
        o.save(f'{D}/arte/conglomerado{suf}.png')
    json.dump({'cuadros': {f'cong_{k}': v for k, v in fr.items()}, 'nodos': {f'cong_{k}': json.load(open(f'{SALE}/{k}.json')) for k in Q}, 'eje': -X0, 'suelo': AL - BAJO, 'anims': {f'cong_{a}': [POSES[a][0] if a in POSES else 1, FPS[a]] for a in FPS}}, open(f'{D}/datos/conglomerado.json', 'w')); print('conglomerado', W, y + alto, len(fr))
