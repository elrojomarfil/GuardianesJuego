"""Los que se despegan del Conglomerado (pedido de Cris): la mujer y el hombre que se arrastran cortados por la mitad, y el del pantalón, que se para.
Se arman con las mismas piezas del monstruo (conglomerado.py), a la medida de Tomero, y miran a la derecha.
    python herramientas/conglomerado_sueltos.py                todos los cuadros, a arte/desprendidos.png, su -n.png y datos/desprendidos.json
    python herramientas/conglomerado_sueltos.py mujer_anda_3   un cuadro solo, para mirar (modelos/conglomerado/)"""
import json, math, os, subprocess, sys
import numpy as np
from PIL import Image
import conglomerado as c
import conglomerado_anda as an
D, SALE = c.D, an.SALE; an.AN, an.AL, an.X0, an.BAJO = 96, 72, -48, 5
L = lambda x, z, y=0.: (1000 + x * c.S, 1045 - z * c.S, y) # de unidades a la lámina, que es como piden los lugares las piezas de conglomerado.py
FPS = {'sale': 9, 'anda': 9, 'ataca': 11, 'muere': 10}
QUIEN = {'mujer': ('k15', 'largo'), 'medio': ('k16', 'ralo'), 'parado': ('k13', 'ralo')}

def modela(q):
    from scipy.spatial import cKDTree
    az = np.random.default_rng(len(q)); c.HUESOS.clear(); c.M = M = c.Molde(); c.UNAS.clear(); h = c.hueso; V3 = lambda x, z, y=0.: np.array((x, y, z), float); k, pelo = QUIEN[q]; de_pie = q == 'parado'; piel = c.hexa(c.RASGOS[k][8]); rota = piel * .35 + c.CARNE * .65
    if de_pie:
        h('raiz', None, V3(0, 0), V3(0, 8)); h('cadera', 'raiz', V3(0, 22), V3(1, 28)); h('torso', 'cadera', V3(0, 24), V3(5, 34)); hom, cab, alto = V3(5, 33.5), V3(11.5, 38.5, -1), 60
        for l, y in (('a', -2.4), ('b', 2.4)): h(f'mus{l}', 'cadera', V3(0, 21, y), V3(2.5, 12, y)); h(f'pie{l}', f'mus{l}', V3(2.5, 12, y), V3(0, 2.5, y)); h(f'pun{l}', f'pie{l}', V3(0, 2.5, y), V3(5, 1.2, y)); M.cadena([V3(0, 21, y), V3(2.5, 12, y)], [3.1, 2.4], [f'mus{l}'] * 2, c.PANO, 1.); M.cadena([V3(2.5, 12, y), V3(.8, 6, y)], [2.3, 1.9], [f'pie{l}'] * 2, c.PANO, .6); M.cadena([V3(.8, 6, y), V3(0, 2.5, y)], [1.3, 1.1], [f'pie{l}'] * 2, piel, .5); M.cadena([V3(-.6, 1.5, y), V3(4.6, 1.1, y)], [1.3, .9], [f'pun{l}'] * 2, piel, .6)
        M.cadena([V3(0, 22), V3(.5, 27), V3(4, 33)], [3.9, 3.7, 4.4], ['cadera', 'torso', 'torso'], piel, 1.5); M.cadena([V3(4, 33, -4.6), V3(4, 33, 4.6)], [2.6, 2.6], ['torso'] * 2, piel, 1.5)
        for x, z, y, r in ((-1.5, 34, -3, 2.6), (-3, 30, -1.5, 2.4), (.5, 36.5, 1, 2.7)): M.huevo(V3(x, z, y), (r, r, r * .9), 'torso', c.CARNE, 1.6) # la espalda, de donde lo arrancaron
        manos = [((5, 33, -5.4), (9, 26, -7), (14, 23.5, -7.5), (19, 21.5, -8)), ((5, 33, 5.2), (10.5, 27, 6.5), (15.5, 25.5, 6), (20.5, 25, 6))]
    else:
        h('raiz', None, V3(0, 0), V3(0, 6)); h('cadera', 'raiz', V3(-13, 4.5), V3(-6, 6)); h('torso', 'cadera', V3(-9, 5), V3(4, 11)); cab, alto = V3(11.5, 15.5, -1), 62
        M.cadena([V3(-14, 4.2), V3(-7, 5.2), V3(3, 9.8)], [3.2, 3.8, 4.3], ['cadera', 'torso', 'torso'], piel, 1.5); M.cadena([V3(3, 10, -4.6), V3(3, 10, 4.4)], [2.5, 2.5], ['torso'] * 2, piel, 1.5); M.huevo(V3(-14.5, 4.2), (3.6, 3.6, 3.2), 'cadera', c.CARNE * .8, 1.5)
        manos = [((4, 9.5, -5.4), (9.5, 12.5, -8), (14.5, 5.5, -8.5), (19, 1.8, -9)), ((4, 9.5, 5.2), (9, 12, 7), (13.5, 5.5, 7), (18, 1.8, 7))]
    c.BRAZOS[:] = [(n, 'torso', *[L(x, z, y) for x, z, y in m], .72, .9, piel) for n, m in zip(('ma', 'mb'), manos)]; c.brazos(); M.cadena([cab + V3(-2, -2.6), V3(4, 33.5) if de_pie else V3(4, 10.5)], [2., 2.6], ['cab', 'torso'], piel, 1.5); h('cab', 'torso', cab, cab + V3(0, 5)); h('cabm', 'cab', cab, cab - V3(0, 3)); c.HUESOS[k] = c.HUESOS.pop('cab'); c.HUESOS[k + 'm'] = (k, *c.HUESOS.pop('cabm')[1:]); M.p = [tuple(k if v is x and isinstance(x, str) and x == 'cab' else x for v, x in zip(p, p)) for p in M.p]
    t = c.Todo(); t.nom = list(c.HUESOS); G = c.Grilla((-26, -13, -1), (28, 13, 52 if de_pie else 24), .3); [G.suma(p) for p in M.p]; V, F, N = G.malla(); H, W, C = c.pesos(V, M.p, t.nom, .8)
    m = c.suave(c.azar(V * .3, 5), -.05, .5)[:, None] * .5; C = C * (1 - m) + (C * .55 + c.CARNE2 * .3) * m; roto = c.suave(-V[:, 0], 8, 12) if not de_pie else c.suave(-V[:, 0] + (V[:, 2] - 30) * .35, -.5, 2) * c.suave(V[:, 2], 26, 29); r = (roto * c.suave(c.azar(V * .45, 7), -.6, .2))[:, None]; C = C * (1 - r) + c.hexa('5c1c26') * r; g = (c.suave(np.abs(c.azar(V * .35, 9)), .09, .02) * .5)[:, None]; C = C * (1 - g) + c.hexa('5a2a34') * g; V = V + N * (c.azar(V * .5, 3) * .35 + c.azar(V * 1.1, 4) * .12 - .5 * roto * np.abs(c.azar(V * .8, 6)))[:, None]; t.mete(V, F, C, (.25, 0, 0), H, W); arbol = cKDTree(V)
    c.cabeza(t, k, L(*cab[[0, 2]], cab[1]), alto, c.giro(-62, 4, 0), pelo, .8, piel, .4, az)
    def nodo(p, r): _, i = arbol.query(p); P, f = c.bolita(V[i] - N[i] * -.2 * r, r, 9); t.mete(P, f, c.NODO, (1., .8, 1), np.tile(H[i], (len(P), 1)), np.tile(W[i], (len(P), 1)))
    for p, r in (((V3(-2.5, 34, -5), 1.7), (V3(-4.5, 30, -4), 1.4), (V3(1, 38, -3), 1.2)) if de_pie else ((V3(-8, 9, -4), 1.6), (V3(-12, 7, -5), 1.3), (V3(-3, 13, -4), 1.1))): nodo(p, r)
    if not de_pie: # lo que arrastra
        for i in range(6): y = -3 + i * 1.2; l = az.uniform(6, 13); P = c.curva([V3(-15, 4, y * .7), V3(-18, 2.6, y), V3(-16 - l * .7, .9, y * 1.3), V3(-16 - l, .7, y * 1.6 + az.uniform(-1, 1))], 5); t.mete(*c.tubo(P, np.linspace(1.15, .35, len(P)), 7), c.CARNE2 if i % 2 else c.hexa('6a2430'), (.5, 0, 0), 'cadera')
    for i in range(5 if de_pie else 0): a = V3(-2.5, 33 - i * 1.6, -3 + i); P = c.curva([a, a + V3(-2.5, -1.5), a + V3(-3, -5 - az.uniform(0, 4))], 5); t.mete(*c.tubo(P, np.linspace(.7, .2, len(P)), 6), c.CARNE2, (.5, 0, 0), 'torso')
    return t

T2 = 2 * math.pi
def posa(q, anim, i, huesos):
    n = N_[anim]; u = i / n if anim == 'anda' else i / (n - 1); s = an.Cuerpo(huesos); W = T2 * u; ry, rx = an.ry, an.rx; k = QUIEN[q][0]; X = lambda b: huesos[b][1]; w = lambda x: x * x * (3 - 2 * x); s.pon('raiz')
    if q == 'parado':
        baja = {'sale': 1 - w(u), 'muere': w(min(1, u * 1.15))}.get(anim, 0.); emb = math.sin(math.pi * u) if anim == 'ataca' else 0.; incl = (66 if anim == 'muere' else 56) * baja + 14 * emb + 4 + (3 * math.sin(2 * W) if anim == 'anda' else 0)
        s.pon('cadera', ry(incl * .4), (6 * emb - (4 * baja if anim == 'muere' else 7 * baja), 0, -(18 if anim == 'muere' else 13) * baja - 1.5 * emb - (abs(math.sin(W)) * 1.4 if anim == 'anda' else 0))); s.pon('torso', ry(incl * .6) @ an.rz(8 * math.sin(W) if anim == 'anda' else 0))
        for l, f in (('a', 0.), ('b', .5)):
            v = (u + f) % 1; p, g = X(f'pun{l}'), 0. # un paso arrastrado: 16 por vuelta apoyado la mitad
            if anim == 'anda': px, pz = (7 - 24 * v, 0) if v < .58 else (-7 + 14 * (v - .58) / .42, 3.2 * math.sin(math.pi * (v - .58) / .42)); g = 18 * (v > .5) * math.sin(math.pi * min(1, (v - .5) / .3)) if v < .8 else 0
            else: px, pz = ((5 if l == 'a' else -5) + 5 * emb * (l == 'a') - ((25 if l == 'a' else 28) if anim == 'muere' else 9 * (l == 'b')) * baja), 0
            s.alcanza(f'mus{l}', f'pie{l}', f'pun{l}', (p[0] + px, p[2] + pz), 0); s.G[f'pun{l}'] = ry(g)
        for m, f in (('ma', 0), ('mb', 1.9)): a = -10 - 34 * emb + 9 * math.sin(W + f) + incl * .5 - 25 * baja; s.pon(m, ry(a)); s.pon(m + 'b', ry(-6 - 14 * emb + 7 * math.sin(W + f + 1) + 20 * baja)); s.pon(m + 'c', ry(8 * math.sin(W + f + 2)))
        for m in ('ma', 'mb'):
            if s.N[m + 'c'][2] < 2.2: s.alcanza(m, m + 'b', m + 'c', (s.N[m + 'c'][0], 2.2), 0) # la mano apoya, no se hunde
        s.pon(k, ry(-incl * .55 + 5 * math.sin(W + 1) + (22 * baja if anim == 'muere' else 0)))
    else:
        cae = w(u) if anim == 'muere' else 0.; sal = 1 - w(u) if anim == 'sale' else 0.; emb = math.sin(math.pi * u ** .8) if anim == 'ataca' else 0.; t_ = -9 * emb + 9 * cae + 6 * sal + (3 * math.sin(2 * W) if anim == 'anda' else 0)
        s.pon('cadera', ry(1.5 * math.sin(2 * W + 1) * (anim == 'anda')), (7 * emb, 0, 0)); s.pon('torso', ry(t_), (0, 0, -1.5 * cae))
        for m, f in (('ma', 0.), ('mb', .5)):
            v = (u + f) % 1; p = X(m + 'c'); px, pz, g = 0., 0., 0.
            if anim == 'anda': px, pz = (5 - 13.4 * v / .56, 0) if v < .56 else (-8.4 + 13.4 * (v - .56) / .44, 5 * math.sin(math.pi * (v - .56) / .44)) # clava la mano y tira: 24 por vuelta
            elif anim == 'ataca': px, pz, g = (9 * emb, 9 * emb, -40 * emb) if m == 'ma' else (2 * emb, 0, 0)
            elif anim == 'muere': px, pz = 4 * cae, -1.2 * cae
            else: px = -5 * sal
            s.alcanza(m, m + 'b', m + 'c', (p[0] + px, p[2] + pz), g + (10 * math.sin(W + f * 6) if anim == 'anda' else 0))
        s.pon(k, ry(-t_ * .8 + 6 * math.sin(W + .5) * (1 - cae) + 26 * cae + 14 * sal - 8 * emb))
    s.pon(k + 'm', rx(-9 + 9 * math.sin(2 * W) + 12 * (anim == 'ataca')))
    return s, 1. if anim != 'muere' else max(0., 1 - u * 1.2)
N_ = {'sale': 6, 'anda': 10, 'ataca': 8, 'muere': 7}
CUADROS = [f'{q}_{a}_{i}' for q in QUIEN for a, n in N_.items() for i in range(n)]

def saca(q, lista):
    import bpy
    c.arma(modela(q)); b = bpy.data.objects['huesos'].data.bones; h = {x.name: (x.parent.name if x.parent else None, np.array(x.head_local), np.array(x.tail_local)) for x in b}; an.prepara(); bpy.context.scene.render.threads = 1
    for k in lista:
        _, a, i = k.split('_'); s, luz = posa(q, a, int(i), h); an.coloca(s)
        for im, x in zip(an.pixeles(luz)[:3], ('', '-n', '-b')): Image.fromarray(im).save(f'{SALE}/{k}{x}.png')
if __name__ == '__main__':
    os.makedirs(SALE, exist_ok=True); pide = [a for a in sys.argv[1:] if a in CUADROS] or CUADROS
    if 'uno' in sys.argv: saca(pide[0].split('_')[0], pide); sys.exit()
    ps = [subprocess.Popen([sys.executable, os.path.abspath(__file__), 'uno', *[k for k in pide if k.startswith(q)]], stdout=subprocess.DEVNULL) for q in QUIEN if any(k.startswith(q) for k in pide)]
    if any([p.wait() for p in ps]): raise SystemExit('falló un cuadro')
    if len(pide) < len(CUADROS): sys.exit()
    W = 1024; x = y = alto = 0; fr = {}; put = []; caja = {k: Image.open(f'{SALE}/{k}.png').getbbox() for k in CUADROS}
    for k in sorted(CUADROS, key=lambda k: caja[k][1] - caja[k][3]):
        a, b, e, g = caja[k]; w, h = e - a, g - b
        if x + w > W: x = 0; y += alto + 1; alto = 0
        fr[k] = [x, y, w, h, a, b]; put.append((k, x, y)); x += w + 1; alto = max(alto, h)
    for suf in ('', '-n'):
        o = Image.new('RGBA', (W, y + alto)); [o.paste(Image.open(f'{SALE}/{k}{suf}.png').crop(caja[k]), (a, b)) for k, a, b in put]; o.save(f'{D}/arte/desprendidos{suf}.png')
    json.dump({'cuadros': fr, 'eje': -an.X0, 'suelo': an.AL - an.BAJO, 'anims': {f'{q}_{a}': [n, FPS[a]] for q in QUIEN for a, n in N_.items()}}, open(f'{D}/datos/desprendidos.json', 'w')); print('desprendidos', W, y + alto, len(fr))
