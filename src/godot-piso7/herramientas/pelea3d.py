"""Los cuerpos de la pelea contra varios (rodeo.gd), modelados en 3D: Tomero (con camisa o campera, a los puños o con la barreta) y los tres poseídos de la calle.
Se arman en Blender con su esqueleto y se dibujan en pixel art al tamaño de siempre, con los colores sacados de los dibujos de arte/. Cómo se mueven está en
pelea3d_anda.py, que es el que se corre. Una unidad es un píxel del juego: x para adelante, z para arriba, -y hacia la cámara (el lado "c", de cerca, es el derecho)."""
from mochila import mochila
import math, os
import numpy as np

D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
SS = 4 # muestras por lado de cada píxel
AN, AL, BAJO = 120, 84, 2 # el cuadro: ancho, alto y cuánto queda por debajo del piso
LUZ = np.array((.3, -.62, .72)); LUZ /= np.linalg.norm(LUZ)

# ---------- los colores: contorno | de lo más oscuro a lo más claro (los mismos de arte/25) ----------
TONOS = {
    'paja': '372813|77552a 8f6c38 b0894f c9a25e d7ae67 ffe19b', 'cinta': '342113|671a25 6e2228 76282c', 'piel': '3d241b|8f523d b1755b ca8d6a d79a72 e6a67c f4b285',
    'barba': '371b16|6e4a34 7e563c 8c6246 ab8060', 'pelo': '1a1213|291917 2f2017 3a261c', 'pupila': '3d231a|3d231a', 'paniuelo': '3d1617|7a2226 972634 a3333a b03e42',
    'camisa': '1f1e17|43412c 575335 736e47 8a8656 97925f a59d69', 'cuero': '231716|362524 4a3430 61443d 6b4e43 76574a 816052', 'mochila': '241610|482b19 654127 7b5634 88603c aa7d4f b88958',
    'correa': '241610|4e321c 55391f 654628', 'jean': '0f182a|1a2e4e 26426a 324c70 3d5577 495e7f 657ca4', 'bota': '1a1213|261616 2c1d17 3a211d 4b3324 523828',
    'fierro': '101117|1c1d25 2a2c36 3e414d 5b5f6d 7d8291', 'estela': '|8f8b80 b4ae9f d6cfbd',
    'zpiel': '1b221a|3f4936 545f45 6a755a 818e6a 9ba67c a8b285', 'zpelo': '171518|231f1d 2b2623 342e26 3a3229', 'zmelena': '181114|251817 2a1e17 322319 4a3527 513b2b',
    'zojo': '192d1d|2bd16b 7dff9a', 'zboca': '23291f|23291f', 'zremera': '262220|60574a 786d5b 8f8370 9b8f78 a99b82 b7a78c', 'zpanta': '171518|272122 342e26 3d332f 4b4237 54493c 5c5041',
    'zvestido': '241522|3c1f38 4f3242 643a55 7a4f63 86596c 936374', 'zblanca': '272621|8f8a70 a49d8e bcb69f c9c3a8 d7cfb2 e6dcbd', 'tumor': '0a2312|0f2a14 133a1c 1b4220 224a24 2a5228 3f7a3a 68b25a', 'herida': '1a1418|2c1216 4a1a1e 6b2428', 'carne': '24100f|54201f 6e2a29 8a3a35 a3564a',
    'vlana': '1f1730|413058 524068 624f78 6e5a80 7b658a 8a7498', 'vpollera': '1a212d|4a5668 5f6d80 6e7d8f 7a8a9c 8896a6 9aa8b6', 'vcana': '313133|8a8880 b0aca2 d6d2c8 eeeae0', 'vpantufla': '38172a|7a2f4a a84868 c85a78 e07a96',
    'evestido': '251614|5e3a40 7e525a 9c6e74 a87a7c b98a8a c79694', 'epelo': '1c100c|3a2218 472b1f 533325 5a3a28 63412d', 'sangre': '3a0a0a|6a1414 8a1818 a01c1c b82424',
    'mpiel': '282121|4a3c38 63524e 79695d 857565 92806e b8a898', 'mcamisa': '131b2a|3f506b 4a6278 5d7c99 6f90af 7c9cb8 8ba8c3', 'mraya': '1e2838|72889e a8b8c8 cdd6de e2e8ee', 'mjean': '101a28|2a3c52 3a5068 4a6278 517090 5d7c99', 'mpelo': '100f13|141318 1c1a20 28231f 302a29',
    'mameluco': '101623|1e2a3e 2c3c57 344664 3f506b 4a5a72 56647b', 'zbota': '090812|0c0b14 14131e 1b1f28 262b36', 'llave': '1b1f28|515560 5c6068 7d8290 a4a9b4 c4c8d0', 'lonac': '241610|6a4a2c 80603c 97744a ab875a c09c6c d0ae80'}
hexa = lambda h: [int(h[i:i + 2], 16) for i in (0, 2, 4)]
MAT = list(TONOS); RAMPA = [np.array([hexa(c) for c in v.split('|')[1].split()], float) for v in TONOS.values()]
BORDE = [np.array(hexa(v.split('|')[0] or '000000'), float) for v in TONOS.values()]
BRILLO = {'fierro': .75, 'zojo': .9, 'tumor': .5, 'bota': .25, 'cuero': .3, 'llave': .75, 'sangre': .5, 'zbota': .25}
MANDA = {'pupila': 4., 'zojo': 5., 'zboca': 2.2, 'cinta': 1.5, 'fierro': 1.6, 'herida': 1.4, 'carne': 2.2, 'sangre': 1.8, 'mraya': 1.5, 'vpantufla': 1.3, 'llave': 1.7} # lo finito que no se tiene que perder al achicar
GRUPOS = ['torso', 'cabeza', 'brazoc', 'brazol', 'piernac', 'piernal', 'arma', 'espalda']

# ---------- las medidas: caderas, rodillas, etc., desde el piso ----------
BASE = {'tobillo': 2.4, 'rodilla': 10.3, 'cadera': 18.6, 'pecho': 25., 'hombro': 31., 'cuello': 32.6, 'cab': 34.2, 'ancho_h': 3.7, 'ancho_c': 1.9, 'brazo': 6., 'ante': 5.9, 'esc': 1.}
def medidas(k=1., **otras): return {**{a: b * k if a != 'esc' else 1. for a, b in BASE.items()}, **otras}
CUERPOS = {'tomero': medidas(), 'tomerocuero': medidas(), 'poseido': medidas(.95, brazo=6.1, ante=6.3), 'mujer': medidas(.94, ancho_h=3.1, brazo=5.9, ante=6.1), 'gordo': medidas(.95, ancho_h=4.4, ancho_c=2.4, brazo=6., ante=6.),
    'viejita': medidas(.89, ancho_h=3.1, brazo=5.7, ante=5.9, esc=.94), 'esposa': medidas(.94, ancho_h=3.1, brazo=5.9, ante=6.1), 'marido': medidas(.95, brazo=6.1, ante=6.3), 'encargado': medidas(1.1, ancho_h=5., ancho_c=2.7, brazo=6.9, ante=6.9, esc=1.13)}
# de qué está hecho cada poseído: tela de arriba, pantalón (o pollera), piel, pelo y calzado
ROPA = {'poseido': ('zremera', 'zpanta', 'zpiel', 'zpelo', None), 'mujer': ('zvestido', 'zvestido', 'zpiel', 'zmelena', None), 'gordo': ('zblanca', 'zpanta', 'zpiel', None, None),
    'viejita': ('vlana', 'vpollera', 'zpiel', 'vcana', 'vpantufla'), 'esposa': ('evestido', 'evestido', 'zpiel', 'epelo', None), 'marido': ('mcamisa', 'mjean', 'mpiel', 'mpelo', None), 'encargado': ('mameluco', 'mameluco', 'zpiel', None, 'zbota')}


class Malla:
    """Junta esferas, conos y cajas; cada una va pegada a un hueso, con su material y su grupo."""
    def __init__(s, k=1.): s.k = k; s.V, s.F, s.H, s.M, s.n = [], [], [], [], 0
    def mete(s, V, F, hueso, mat, grupo):
        s.V.append(np.asarray(V, float)); s.F += [tuple(int(i) + s.n for i in f) for f in F]; s.n += len(V)
        s.H += [hueso if isinstance(hueso, dict) else {hueso: 1.}] * len(V) if not isinstance(hueso, list) else hueso; s.M += [MAT.index(mat) + 64 * GRUPOS.index(grupo)] * len(F)
    def huevo(s, c, r, hueso, mat, grupo, n=9):
        r = np.broadcast_to(r, 3) * s.k; m = 2 * n
        V = [(0, 0, 1)] + [(math.sin(a) * math.cos(b), math.sin(a) * math.sin(b), math.cos(a)) for a in (math.pi * i / n for i in range(1, n)) for b in (2 * math.pi * k / m for k in range(m))] + [(0, 0, -1)]
        F = [(0, 1 + k, 1 + (k + 1) % m) for k in range(m)] + [(1 + i * m + k, 1 + (i + 1) * m + k, 1 + (i + 1) * m + (k + 1) % m, 1 + i * m + (k + 1) % m) for i in range(n - 2) for k in range(m)] + [(len(V) - 1, 1 + (n - 2) * m + (k + 1) % m, 1 + (n - 2) * m + k) for k in range(m)]
        s.mete(np.array(V) * r + c, F, hueso, mat, grupo)
    def tubo(s, a, b, ra, rb, hueso, mat, grupo, tapas=True, aplasta=1., pesa=None, m=14):
        """De a hasta b. aplasta: cuánto más angosto es para el fondo. pesa: función (t, dirección) -> huesos, para la pollera."""
        ra, rb = ra * s.k, rb * s.k; a, b = np.asarray(a, float), np.asarray(b, float); e = (b - a) / np.linalg.norm(b - a); u = np.cross(e, (0, 1, 0)); u = u / np.linalg.norm(u) if np.linalg.norm(u) > .1 else np.array((1., 0, 0)); v = np.cross(e, u); V, H = [], []
        pasos = 5 if pesa else 2
        for i in range(pasos):
            t = i / (pasos - 1)
            for k in range(m): w = 2 * math.pi * k / m; q = (math.cos(w) * u + math.sin(w) * v * aplasta) * (ra + (rb - ra) * t); V.append(a + (b - a) * t + q); H.append(pesa(t, q) if pesa else hueso if isinstance(hueso, dict) else {hueso: 1.})
        F = [(i * m + k, i * m + (k + 1) % m, (i + 1) * m + (k + 1) % m, (i + 1) * m + k) for i in range(pasos - 1) for k in range(m)] + [tuple(range(m))[::-1], tuple(range((pasos - 1) * m, pasos * m))]
        s.mete(V, F, H, mat, grupo)
        if tapas: s.huevo(a, ra / s.k, hueso, mat, grupo, 6); s.huevo(b, rb / s.k, hueso, mat, grupo, 6)
    def caja(s, c, r, hueso, mat, grupo, giro=0.):
        c, r = np.asarray(c, float), np.asarray(r, float); g = math.radians(giro); n = 8; V = []
        for y in (-1, 1):
            for x, z in [(math.copysign(abs(math.cos(w)) ** .45, math.cos(w)), math.copysign(abs(math.sin(w)) ** .45, math.sin(w))) for w in (2 * math.pi * k / (2 * n) for k in range(2 * n))]: x, z = x * r[0], z * r[2]; V.append((c[0] + x * math.cos(g) - z * math.sin(g), c[1] + y * r[1], c[2] + x * math.sin(g) + z * math.cos(g)))
        m = 2 * n; s.mete(V, [(k, m + k, m + (k + 1) % m, (k + 1) % m) for k in range(m)] + [tuple(range(m)), tuple(range(m, 2 * m))[::-1]], hueso, mat, grupo)


def la_mochila(m, H):
    """La de Tomero, con sus correas. En el Cap. 1 va aparte: recién la agarra en su casa."""
    mochila(m, H)
    for s in (-1, 1): m.tubo((-2.6, s * 3.1, H - 1.), (-1.4, s * 3.5, H - 9.), .75, .75, 'pecho', 'correa', 'torso', False)
def cuerpo(quien, barreta=False, cabeza=True, piernas=2, con_mochila=True):
    """piernas: con 1 le falta la de cerca, y con 0 las dos; queda el muñón. Con -1 sale solo la pierna que le voló."""
    c = CUERPOS[quien]; z = quien not in ('tomero', 'tomerocuero'); m = Malla(1.24 if quien == 'encargado' else 1.); k = .95 * c['esc'] if z else 1.
    gordo, mujer = quien in ('gordo', 'encargado'), quien in ('mujer', 'esposa', 'viejita'); tela, panta, piel, pelo, zapato = ROPA[quien] if z else ({'tomero': 'camisa', 'tomerocuero': 'cuero'}[quien], 'jean', 'piel', None, None)
    H, Y, P = c['hombro'], c['ancho_h'], c['cadera']; g = 1.35 if gordo else .86 if mujer else 1.
    corte = .85 if mujer else .52 # a qué altura del muslo se la arrancan
    # el tronco
    m.huevo((0, 0, P + .6), (3. * g, 3.3 * g, 2.9), 'pelvis', panta, 'torso')
    m.huevo((.1, 0, P + 4.2), (2.9 * g, 3.4 * g, 3.4), 'lomo', tela, 'torso'); m.huevo((.2, 0, H - 3.6), (3.4 * (1.1 if gordo else 1.), 4. * (g + 1) / 2, 4.5), 'pecho', tela, 'torso')
    m.tubo((0, -Y + .4, H - .6), (0, Y - .4, H - .6), 2.1, 2.1, 'pecho', tela, 'torso')
    if not z: m.tubo((0, 0, P + 1.2), (0, 0, P + 3.4), 3.5, 3.3, 'lomo', tela, 'torso', False, 1.1) # la prenda sale por arriba del pantalón
    elif not mujer: m.tubo((-.1, 0, P + 1.4), (0, 0, P + 4.), 3.4 * g, 3.2 * g, 'lomo', tela, 'torso', False, 1.1)
    if gordo: m.huevo((2.2, 0, P + 4.2 * c['esc']), (4.2, 4.4, 4.2), 'lomo', tela, 'torso')
    if mujer: # la pollera sigue a las piernas
        def pesa(t, q): lado = 'c' if q[1] < 0 else 'l'; w = .62 * t; f = min(1., abs(q[1]) / 2.5); return {'pelvis': 1 - w, 'muslo' + lado: w * (.5 + .5 * f), 'muslo' + ('l' if lado == 'c' else 'c'): w * (.5 - .5 * f)}
        m.tubo((-.2, 0, P + 2.6), (-1., 0, P - (6.6 if quien == 'viejita' else 8.2)), 2.9, 5.4, 'pelvis', panta, 'torso', False, 1.02, pesa)
        m.huevo((2.4, -1.6, H - 3.2), (1.5, 1.4, 1.4), 'pecho', tela, 'torso'); m.huevo((2.4, 1.6, H - 3.2), (1.5, 1.4, 1.4), 'pecho', tela, 'torso')
    # las piernas
    for l, s in (('c', -1), ('l', 1)):
        y = s * c['ancho_c']; gr = 'pierna' + l; gm = 1.22 if gordo else .84 if mujer else 1.; a, b, d = (0, y, P), (0, y, c['rodilla']), (0, y, c['tobillo'])
        arriba = piel if mujer else panta; abajo = piel if mujer or quien in ('poseido', 'gordo') and l == 'l' else panta
        if piernas < 1 or piernas == 1 and l == 'c':
            a, b = np.array(a), np.array(b); f = a + (b - a) * corte; gm *= .68 if mujer and piernas >= 0 else 1. # que no asome por la pollera
            if piernas < 0: # la que voló
                if l == 'l': continue
                m = Malla(); a = f
            else:
                m.tubo(a, f, 2.45 * gm, 2.2 * gm, 'muslo' + l, arriba, gr); m.huevo(f - (0, 0, .9), (2.3 * gm, 2.3 * gm, 1.7), 'muslo' + l, 'carne', gr, 6); m.huevo(f - (-.6, .5, 2.4), .9, 'muslo' + l, 'tumor', gr, 5); m.huevo(f - (.7, -.3, 2.8), .8, 'muslo' + l, 'carne', gr, 5); continue
        m.tubo(a, b, 2.45 * gm, 2.05 * gm, 'muslo' + l, arriba, gr); m.tubo(b, d, 1.95 * gm, 1.6 * gm, 'pierna' + l, abajo, gr)
        if quien in ('poseido', 'gordo') and l == 'l': m.tubo(b, (0, y, c['rodilla'] - 1.8), 2.15 * gm, 2.3 * gm, 'pierna' + l, panta, gr, False)
        if zapato: m.tubo((-.9, y, 1.5), (3.4, y, 1.1), 1.7, 1.2, 'pie' + l, zapato, gr); m.huevo((0, y, c['tobillo']), 1.6, 'pierna' + l, piel if mujer else panta, gr, 6)
        elif z: m.tubo((-.7, y, 1.3), (3.2, y, .95), 1.35, .95, 'pie' + l, piel, gr); m.huevo((0, y, c['tobillo']), 1.5, 'pierna' + l, piel, gr, 6)
        else: m.tubo((0, y, 4.3), (0, y, 2.), 2.2, 2., 'pierna' + l, 'bota', gr); m.tubo((-1., y, 1.5), (3.6, y, 1.3), 1.6, 1.3, 'pie' + l, 'bota', gr)
    if piernas < 0: m.huevo(np.array((0, -c['ancho_c'], P + (c['rodilla'] - P) * corte + 2.)), (2.3, 2.2, 1.7), 'musloc', 'carne', 'piernac', 6); m.huevo((.8, -c['ancho_c'] - .6, P + (c['rodilla'] - P) * corte + 3.2), 1., 'musloc', 'tumor', 'piernac', 5); return m
    # los brazos
    for l, s in (('c', -1), ('l', 1)):
        y = s * Y; gr = 'brazo' + l; gm = 1.25 if gordo else .85 if mujer else 1.; a = np.array((0, y, H)); b = a - (0, 0, c['brazo']); d = b - (0, 0, c['ante'])
        m.tubo(a, b, 1.95 * gm, 1.6 * gm, 'brazo' + l, tela if not z else piel, gr); m.tubo(b, d, 1.55 * gm, 1.25 * gm, 'ante' + l, tela if not z else piel, gr)
        if z: # la manga corta, y los dedos en garra
            m.tubo(a + (0, 0, .3), a - (0, 0, c['brazo'] * (.9 if quien == 'viejita' else .35 if mujer else .62)), 2.3 * gm, 2.3 * gm, 'brazo' + l, tela, gr, False)
            m.huevo(d - (0, 0, .5), (1.35, 1.1, 1.5), 'mano' + l, piel, gr, 6); [m.tubo(d - (-.3 - q * .5, -q, 1.2), d - (-1. - q * 1.1, -q * 1.4, 4.2), .62, .42, 'mano' + l, piel, gr) for q in (-1, 0, 1)]
        else: m.huevo(d - (0, 0, .9), (1.75, 1.5, 1.85), 'mano' + l, 'piel', gr, 7)
    # la cabeza
    q = np.array((.5, 0, c['cab'] + 3.)); C = lambda p, r, mat, n=8: m.huevo(q + np.array(p, float) * k, np.array(r, float) * k, 'cabeza', mat, 'cabeza', n)
    m.tubo((0, 0, c['cuello'] - 1.4), (.3, 0, c['cab'] + (.8 if cabeza else -.6)), 1.9 * (1.25 if gordo else 1.), 1.8 * (1.3 if gordo else 1.), 'cabeza', piel, 'cabeza', False)
    if not cabeza: # se la voló un tiro: queda el cuello
        for x, y, h, r in ((.4, 0, 0, 1.75), (1.3, -.9, .7, .9), (-.7, .6, 1., .85), (.3, -1.2, -.6, .9)): m.huevo((x, y, c['cuello'] + 1.2 + h), r, 'cabeza', 'herida', 'cabeza', 6)
    C = C if cabeza else lambda *a: None
    C((.2, 0, .3), (3.4, 2.9, 3.7), piel); C((.9, 0, -1.7), (2.7, 2.35, 1.9), piel if z else 'barba'); C((3.7, 0, -.1), (.95, .6, .75), piel)
    if z:
        sale = 1.1 if quien == 'encargado' else 0. # la cara más chata
        for s in (-1, 1): C((2.75 + sale, s * (1.75 + sale), .95), (.95, .8, .72), 'zojo', 6)
        C((3. + sale, 0, -2.), (1.25, 1.9, .75), 'zboca', 6)
        pe = pelo
        if quien == 'encargado': m.caja(q + (.4, 0, .2), (3.6, 3.1, 4.3), 'cabeza', piel, 'cabeza')
        elif not gordo: C((-.5, 0, 2.1), (3.75, 3.35, 2.7), pe); C((1.9, 0, 3.2), (2.2, 2.7, 1.), pe)
        else: C((.4, -1.6, 3.2), (.9, .8, .7), 'tumor', 5)
        if quien == 'viejita': C((-3., 0, 2.6), (2.1, 2.2, 2.), pe) # el rodete
        elif mujer: C((-2., 0, .2), (2.4, 3.2, 4.2), pe); C((-2.6, 0, -3.2), (1.8, 2.9, 3.2), pe)
        for x, y, h, r in ((-3.2, -1., -1.6, 1.7), (-4.6, .6, .4, 1.6), (-3.9, -1.3, 2.2, 1.45), (-5.4, 0, 3.4, 1.35), (-4.4, .8, 5.2, 1.25), (-5.2, -.4, 7., 1.05), (-3.6, -.8, -3.8, 1.4)): m.huevo((x, y, H - 2.4 + h), r, 'pecho', 'tumor', 'espalda', 6)
        if quien in ('poseido', 'mujer', 'gordo'): m.huevo((1.6, -Y * .72, H - 6.6), (1.3, 1.2, 1.3), 'pecho', 'herida', 'torso', 6)
        if quien == 'esposa': # viene de comerse al marido
            C((2.9, 0, -3.), (1.3, 1.6, 1.), 'sangre', 6)
            for x, y, h, h2 in ((2.4, -2.4, H - 3., 'pecho'), (1.2, -3.3, H - 5.6, 'pecho'), (2.9, -1.6, H - 6.2, 'pecho'), (.6, -3.2, P + 3., 'lomo'), (1.9, -3.3, P - 1., 'pelvis')): m.huevo((x, y, h), .95, h2, 'sangre', 'torso', 5)
        if quien == 'marido': # la camisa a rayas, y donde lo mordieron
            for h, h2, w in ((H - 1.6, 'pecho', 3.6), (H - 4.2, 'pecho', 3.72), (H - 6.8, 'pecho', 3.4), (P + 4., 'lomo', 3.3)): m.tubo((.15, 0, h), (.15, 0, h - 1.05), w, w, h2, 'mraya', 'torso', False, 1.16)
            C((2.2, -1.6, -2.6), (1.2, 1.1, 1.3), 'sangre', 6); m.huevo((1.7, -Y * .8, H - 1.6), (1.6, 1.3, 1.5), 'pecho', 'sangre', 'torso', 6); m.huevo((1.6, -3.3, H - 6.), (1.2, 1., 1.3), 'pecho', 'sangre', 'torso', 6)
        if quien == 'encargado': # la llave inglesa, y el cartelito del mameluco
            m.huevo((3.2, -2.4, H - 4.2), (.7, 1.3, .9), 'pecho', 'mraya', 'torso', 5); m.tubo((0, 0, -2.), (0, 0, 9.), .85, .95, 'arma', 'llave', 'arma'); m.caja((-.9, 0, 11.4), (1.1, 1.1, 2.4), 'arma', 'llave', 'arma'); m.caja((1.3, 0, 10.2), (1.4, 1.1, 1.), 'arma', 'llave', 'arma'); m.caja((1.1, 0, 13.2), (1.6, 1.1, .9), 'arma', 'llave', 'arma')
    else:
        for s in (-1, 1): C((3., s * 1.65, .75), (.6, .75, .6), 'pupila', 6)
        C((-1.1, 0, .5), (2.75, 3.1, 3.), 'pelo'); m.huevo((-.3, 0, c['cuello'] - .5), (2.7, 3., 1.3), 'pecho', 'camisa', 'torso'); [m.tubo((-.8, s * 2.1, c['cuello'] + .5), (2.5, s * 1.1, c['cuello'] - 1.4), .8, .65, 'pecho', 'camisa', 'torso', m=6) for s in (-1, 1)] # el cuello de la camisa, abierto; el pañuelo se lo sacó Cris (31/12/2026)
        s = q + (.1, 0, 2.5); m.tubo(s, s + (0, 0, 1.15), 7.7, 7.5, 'cabeza', 'paja', 'cabeza', False, .86, m=28); m.tubo(s + (0, 0, 1.), s + (0, 0, 2.3), 4.5, 4.4, 'cabeza', 'cinta', 'cabeza', False, .9, m=22); m.tubo(s + (0, 0, 2.2), s + (0, 0, 5.2), 4.35, 3.9, 'cabeza', 'paja', 'cabeza', False, .9, m=22)
        if con_mochila: la_mochila(m, H)
        if barreta: # a lo largo de z en el hueso "arma", desde la mano
            m.tubo((0, 0, -3.5), (0, 0, 13.5), .85, .85, 'arma', 'fierro', 'arma'); m.tubo((0, 0, 13.5), (1.5, 0, 15.5), .9, .85, 'arma', 'fierro', 'arma'); m.tubo((1.5, 0, 15.5), (3.4, 0, 15.2), .85, .6, 'arma', 'fierro', 'arma')
    return m


# ---------- de la pose a los huesos ----------
def rot(eje, g):
    a = math.radians(g); c, s = math.cos(a), math.sin(a); return np.array({'x': ((1, 0, 0), (0, c, -s), (0, s, c)), 'y': ((c, 0, s), (0, 1, 0), (-s, 0, c)), 'z': ((c, -s, 0), (s, c, 0), (0, 0, 1))}[eje])
def palanca(a, b, la, lb, codo):
    """Dos huesos desde a hasta b, que doblan para el lado de codo. Devuelve el codo y hasta dónde llega."""
    v = b - a; d = np.linalg.norm(v); e = v / max(d, 1e-6); d = min(max(d, abs(la - lb) + .3), (la + lb) * .998); b = a + e * d; x = (la * la - lb * lb + d * d) / (2 * d); n = codo - e * (codo @ e); n = n / max(np.linalg.norm(n), 1e-6); return a + e * x + n * math.sqrt(max(0, la * la - x * x)), b
def apunta(d, frente):
    """La base de un hueso que en reposo cuelga para abajo y ahora va para d; frente: para dónde queda su adelante."""
    z = -d / np.linalg.norm(d); x = frente - z * (frente @ z); x /= max(np.linalg.norm(x), 1e-6); return np.stack([x, np.cross(z, x), z], 1)

NEUTRA = {'x': 0, 'z': 0, 'giro': 0, 'inc': 0, 'lad': 0, 'rueda': 0, 'lomo': 0, 'tor': 0, 'cab': 0, 'cabg': 0, 'cabl': 0, 'pcx': 0, 'pcz': 0, 'pcy': 0, 'pca': 0, 'plx': 0, 'plz': 0, 'ply': 0, 'pla': 0, 'mcx': 0, 'mcz': -11.5, 'mcy': 1, 'mlx': 0, 'mlz': -11.5, 'mly': 1, 'cc': 0, 'cl': 0, 'b': 80, 'bl': 10, 'dos': 0}
LARGOS = {a + b + e for a, b in ('pc', 'pl', 'mc', 'ml') for e in 'xzy'} | {'x', 'z'}
def huesos(c, p):
    """Las matrices de cada hueso para la pose p. Los ángulos, en grados: inc y lomo se inclinan para adelante, giro y tor doblan hacia la cámara, y rueda lo gira sobre su propio largo (tirado, lo pone de costado). Las distancias están pensadas para uno de tamaño común: 'esc' las agranda. Los pies van en el piso (x, z), las
    manos respecto del pecho (x adelante, z arriba, y hacia afuera). cc, cl: cuánto abren los codos. b: para dónde va la barreta (0 adelante, 90 arriba, 180 atrás)."""
    p = {n: v * c['esc'] if n in LARGOS else v for n, v in p.items()}
    Rp = rot('z', -p['giro']) @ rot('y', p['inc']) @ rot('x', p['lad']) @ rot('z', -p['rueda']); O = {}; cad = np.array((p['x'], 0, c['cadera'] + p['z']))
    Rl = Rp @ rot('y', p['lomo'] * .5) @ rot('z', -p['tor'] * .4); Rt = Rl @ rot('y', p['lomo'] * .5) @ rot('z', -p['tor'] * .6)
    def arma():
        lomo = cad + Rp @ (0, 0, 1.4); pecho = lomo + Rl @ (0, 0, c['pecho'] - c['cadera'] - 1.4); return lomo, pecho, pecho + Rt @ (0, 0, c['cuello'] - c['pecho'])
    lomo, pecho, cuello = arma(); g = 1.35 if c['ancho_h'] > 4 else 1.
    falta = max(0, 2.9 * g - cad[2], 3.1 * g - pecho[2] - (Rt @ (0, 0, 3.))[2] * .7, 3.3 * g - lomo[2]) # nada se hunde en el piso
    cad[2] += falta; lomo, pecho, cuello = arma(); reposo = {}
    def pone(n, R, donde, origen): T = np.eye(4); T[:3, :3] = R; T[:3, 3] = donde - R @ np.asarray(origen, float); O[n] = T
    pone('pelvis', Rp, cad, (0, 0, c['cadera'])); pone('lomo', Rl, lomo, (0, 0, c['cadera'] + 1.4)); pone('pecho', Rt, pecho, (0, 0, c['pecho']))
    Rc = Rt @ rot('z', -p['cabg']) @ rot('y', p['cab']) @ rot('x', p['cabl']); alto = (cuello + Rc @ (0, 0, 5.))[2]
    if alto < 3.4: # la cabeza apoya
        for q in range(0, 91, 4):
            s = -1 if Rt[0, 2] < 0 else 1; R2 = rot('y', -s * q) @ Rc
            if (cuello + R2 @ (0, 0, 5.))[2] >= 3.4: Rc = R2; break
    pone('cabeza', Rc, cuello, (0, 0, c['cuello']))
    for l, s in (('c', -1), ('l', 1)):
        a = cad + Rp @ (0, s * c['ancho_c'], 0); fr = Rp @ (1., 0, 0); arr = Rp @ (0, 0, 1.); pie = np.array((p[f'p{l}x'], s * c['ancho_c'] * 1.15 + s * p[f'p{l}y'], c['tobillo'] + max(0, p[f'p{l}z']))); r, pie = palanca(a, pie, c['cadera'] - c['rodilla'], c['rodilla'] - c['tobillo'], fr + arr * .15 + (0, s * .12, 0))
        if r[2] < 2.: r[2] = 2.
        pone('muslo' + l, apunta(r - a, fr), a, (0, s * c['ancho_c'], c['cadera'])); fp = np.array((math.cos(math.radians(p[f'p{l}a'])), 0, -math.sin(math.radians(p[f'p{l}a'])))); Rg = rot('z', -p['giro'] * .6)
        pone('pierna' + l, apunta(pie - r, Rg @ fp * .4 + fr), r, (0, s * c['ancho_c'], c['rodilla'])); x = Rg @ fp; up = np.cross(x, np.cross((0, 0, 1.), x)); up = up if np.linalg.norm(up) > .2 else np.array((-1., 0, 0)); up /= np.linalg.norm(up); up = up if abs(p[f'p{l}a']) < 90 else -up
        pone('pie' + l, np.stack([x, np.cross(up, x), up], 1), pie, (0, s * c['ancho_c'], c['tobillo']))
    manos = {}; Rm = rot('y', p['inc'] + p['lomo']) # las manos no giran con el pecho: una piña va derecho para adelante
    for l, s in (('c', -1), ('l', 1)):
        a = pecho + Rt @ (0, s * c['ancho_h'], c['hombro'] - c['pecho']); m = pecho + Rt @ (0, 0, c['hombro'] - c['pecho']) + Rm @ (p[f'm{l}x'], s * (c['ancho_h'] * .55 + p[f'm{l}y']), p[f'm{l}z']); manos[l] = [a, m]
    bw = np.array((math.cos(math.radians(p['b'])) * math.cos(math.radians(p['bl'])), -math.sin(math.radians(p['bl'])), math.sin(math.radians(p['b'])) * math.cos(math.radians(p['bl']))))
    for l, s in (('c', -1), ('l', 1)):
        a, m = manos[l]
        if l == 'l' and p['dos'] > 0: m = m * (1 - p['dos']) + (fin - bw * 2.8) * p['dos'] # agarra la barreta con las dos
        m = np.array((m[0], m[1], max(1.2, m[2]))); ab = math.radians(p['c' + l]); codo = Rt @ np.array((-.75 * math.cos(ab), s * (.25 + math.sin(ab)), -.65 * math.cos(ab))); r, fin2 = palanca(a, m, c['brazo'], c['ante'], codo); r[2] = max(1.2, r[2])
        if l == 'c': fin = fin2
        pone('brazo' + l, apunta(r - a, Rt @ (1., 0, 0)), a, (0, s * c['ancho_h'], c['hombro'])); R = apunta(fin2 - r, Rt @ (1., 0, 0) + (0, 0, .3)); pone('ante' + l, R, r, (0, s * c['ancho_h'], c['hombro'] - c['brazo'])); pone('mano' + l, R, fin2, (0, s * c['ancho_h'], c['hombro'] - c['brazo'] - c['ante']))
    pone('arma', apunta(-bw, np.cross((0, 1., 0), bw)), fin, (0, 0, 0)); punta = fin + bw * 14.
    return O, {'mano': fin, 'punta': punta, 'medio': fin + bw * 5.}

# ---------- Blender ----------
def escena():
    import bpy
    bpy.ops.wm.read_factory_settings(use_empty=True); s = bpy.context.scene; s.render.engine = 'CYCLES'; y = s.cycles; y.samples = 1; y.use_denoising = False; y.max_bounces = 0; y.use_adaptive_sampling = False; y.pixel_filter_type = 'BOX'; y.filter_width = .01
    r = s.render; r.film_transparent = True; s.view_settings.view_transform = 'Raw'; r.resolution_x, r.resolution_y = AN * SS, AL * SS; r.image_settings.file_format = 'OPEN_EXR'; r.image_settings.color_mode = 'RGBA'; r.image_settings.color_depth = '32'; r.use_persistent_data = True; r.threads_mode = 'FIXED'; r.threads = 1
    k = bpy.data.objects.new('cam', bpy.data.cameras.new('cam')); s.collection.objects.link(k); s.camera = k; k.data.type = 'ORTHO'; k.data.ortho_scale = AN; k.location = (0, -200, AL / 2 - BAJO); k.rotation_euler = (math.pi / 2, 0, 0); k.data.clip_end = 500
    m = bpy.data.materials.new('mira'); m.use_nodes = True; t = m.node_tree; t.nodes.clear(); N, L = t.nodes.new, t.links.new # rojo y verde: la normal; azul: el material y el grupo, y en los decimales, la profundidad
    g = N('ShaderNodeNewGeometry'); sn = N('ShaderNodeSeparateXYZ'); sp = N('ShaderNodeSeparateXYZ'); L(g.outputs['Normal'], sn.inputs[0]); L(g.outputs['Position'], sp.inputs[0]); a = N('ShaderNodeAttribute'); a.attribute_name = 'cual'
    h = N('ShaderNodeMath'); h.operation = 'MULTIPLY_ADD'; h.inputs[1].default_value = .01; h.inputs[2].default_value = .5; L(sp.outputs['Y'], h.inputs[0]); q = N('ShaderNodeMath'); L(h.outputs[0], q.inputs[0]); L(a.outputs['Fac'], q.inputs[1])
    j = N('ShaderNodeCombineXYZ'); L(sn.outputs['X'], j.inputs[0]); L(sn.outputs['Z'], j.inputs[1]); L(q.outputs[0], j.inputs[2]); e = N('ShaderNodeEmission'); L(j.outputs[0], e.inputs[0]); o = N('ShaderNodeOutputMaterial'); L(e.outputs[0], o.inputs[0]); return s

def arma(nombre, malla, nombres):
    """La malla en Blender con su esqueleto."""
    import bpy
    from mathutils import Matrix
    col = bpy.context.scene.collection; me = bpy.data.meshes.new(nombre); me.from_pydata(np.concatenate(malla.V).tolist(), [], malla.F); me.materials.append(bpy.data.materials['mira']); me.attributes.new('cual', 'FLOAT', 'FACE').data.foreach_set('value', np.array(malla.M, 'f4')); me.polygons.foreach_set('use_smooth', [True] * len(me.polygons)); me.update()
    ob = bpy.data.objects.new(nombre, me); col.objects.link(ob); ar = bpy.data.objects.new(nombre + '-huesos', bpy.data.armatures.new(nombre)); col.objects.link(ar); bpy.context.view_layer.objects.active = ar; bpy.ops.object.mode_set(mode='EDIT')
    for n in nombres: b = ar.data.edit_bones.new(n); b.head = (0, 0, 0); b.tail = (0, 3, 0)
    bpy.ops.object.mode_set(mode='OBJECT'); gr = {n: ob.vertex_groups.new(name=n) for n in nombres}
    for i, h in enumerate(malla.H):
        for n, w in h.items(): gr[n].add([i], w, 'REPLACE')
    ob.modifiers.new('huesos', 'ARMATURE').object = ar
    for b in ar.pose.bones: b.rotation_mode = 'QUATERNION'
    return ob, ar

def posa(ar, O, cuadro=None):
    from mathutils import Matrix
    for n, T in O.items():
        b = ar.pose.bones[n]; r = b.bone.matrix_local; b.matrix_basis = r.inverted() @ Matrix(T.tolist()) @ r
        if cuadro is not None: b.keyframe_insert('location', frame=cuadro); b.keyframe_insert('rotation_quaternion', frame=cuadro)
    if cuadro is not None: import bpy; bpy.context.scene.frame_set(cuadro) # si no, manda la animación del cuadro de antes

def mira():
    import bpy
    r = bpy.context.scene.render; r.filepath = f'/tmp/pelea3d_{os.getpid()}.exr'; bpy.ops.render.render(write_still=True); im = bpy.data.images.load(r.filepath); a = np.empty(AN * AL * SS * SS * 4, 'f4'); im.pixels.foreach_get(a); bpy.data.images.remove(im); return a.reshape(AL * SS, AN * SS, 4)[::-1]

# ---------- de la imagen al pixel art ----------
def pixela(a, estela=None):
    """Cada píxel toma el material que más lo ocupa y uno de sus pocos tonos, según la luz. Lleva contorno por afuera y donde una parte pasa por delante de otra. Devuelve el dibujo y su relieve."""
    hay = a[..., 3] > .5; hay[-BAJO * SS + SS:] = False; q = a[..., 2]; cual = np.floor(q).astype(int); hondo = ((q - cual) - .5) * 100; B = lambda v: v.reshape(AL, SS, AN, SS, *v.shape[2:]).swapaxes(1, 2).reshape(AL, AN, SS * SS, *v.shape[2:])
    hay, cual, hondo, nx, nz = B(hay), B(cual), B(hondo), B(a[..., 0]), B(a[..., 1]); lleno = hay.sum(-1); mate = cual % 64
    votos = np.stack([((mate == i) & hay).sum(-1) * MANDA.get(n, 1.) for i, n in enumerate(MAT)], -1); g = votos.argmax(-1); fino = np.isin(g, [MAT.index('fierro')]); on = (lleno >= 8) | fino & (lleno >= 5); w = (mate == g[..., None]) & hay; n = np.maximum(1, w.sum(-1))
    X, Z = (nx * w).sum(-1) / n, (nz * w).sum(-1) / n; Yy = -np.sqrt(np.clip(1 - X * X - Z * Z, 0, 1)); H = np.where(on, (hondo * w).sum(-1) / n, 99.); G = np.where(on, np.where(w, cual // 64, 0).max(-1), -1)
    s = X * LUZ[0] + Yy * LUZ[1] + Z * LUZ[2]; S = np.pad(np.where(on, s, np.nan), 1, constant_values=np.nan); rgb = np.zeros((AL, AN, 3)); esp = np.zeros((AL, AN))
    lejos = (G == GRUPOS.index('piernal')) | (G == GRUPOS.index('brazol'))
    for i, r in enumerate(RAMPA):
        k = on & (g == i)
        if not k.any(): continue
        t = np.clip((s[k] + .12) / 1.06, 0, .999) - .2 * lejos[k]; rgb[k] = r[np.clip((t * len(r)).astype(int), 0, len(r) - 1)]; esp[k] = BRILLO.get(MAT[i], .12 + .35 * rgb[k].mean(-1) / 255)
    dentro = np.zeros_like(on) # el contorno de adentro
    for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)):
        v = np.roll(H, (dy, dx), (0, 1)); vg = np.roll(G, (dy, dx), (0, 1)); dentro |= on & (vg >= 0) & (vg != G) & (v < H - .9)
    dentro &= ~np.isin(g, [MAT.index(q) for q in ('zojo', 'pupila', 'fierro', 'paniuelo')])
    borde = np.array(BORDE); rgb[dentro] = borde[g[dentro]] * .5 + rgb[dentro] * .22 + 6
    fuera = np.zeros_like(on); de = np.zeros(on.shape, int); cerca = np.full(on.shape, 99.)
    for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)):
        v = np.roll(on, (dy, dx), (0, 1)); vh = np.where(v, np.roll(H, (dy, dx), (0, 1)), 99.); k = ~on & v & (vh < cerca); cerca[k] = vh[k]; de[k] = np.roll(g, (dy, dx), (0, 1))[k]; fuera |= ~on & v
    rgb[fuera] = borde[de[fuera]]; alfa = on | fuera; N = np.stack([X, -Z, esp], -1); N[~on] = 0
    if estela is not None: # la barrida, por detrás del cuerpo
        k = ~alfa & (estela >= 0); r = RAMPA[MAT.index('estela')]; rgb[k] = r[estela[k]]; alfa = alfa | k; N[k] = (0, -.4, .3)
    dib = np.dstack([rgb, alfa * 255.]).round().astype('u1'); nor = np.dstack([N[..., 0] * 127 + 128, N[..., 1] * 127 + 128, N[..., 2] * 255, alfa * 255.]).round().clip(0, 255).astype('u1'); dib[~alfa] = 0; nor[~alfa] = 0; return dib, nor

def barrida(tramo):
    """Lo que barrió la barreta en este cuadro: tramo, los (medio, punta) de varios instantes, del más viejo al más nuevo. Los más viejos, más finos y oscuros."""
    e = np.full((AL, AN), -1); yy, xx = np.mgrid[0:AL, 0:AN]; px = lambda p: (p[0] + AN / 2 - .5, AL - BAJO - p[2] - .5); n = len(tramo)
    for i in range(n - 1):
        k = (i + 1) / (n - 1); (a, b), (c, d) = tramo[i], tramo[i + 1]; a, c = b + (a - b) * k * .75, d + (c - d) * k * .75; P = [np.array(px(q)) for q in (a, b, d, c)]
        if np.linalg.norm(P[1] - P[2]) < .8: continue
        for T in ((P[0], P[1], P[2]), (P[0], P[2], P[3])):
            A = (T[1][0] - T[0][0]) * (T[2][1] - T[0][1]) - (T[1][1] - T[0][1]) * (T[2][0] - T[0][0])
            if abs(A) < 1e-3: continue
            u = ((xx - T[0][0]) * (T[2][1] - T[0][1]) - (yy - T[0][1]) * (T[2][0] - T[0][0])) / A; v = ((T[1][0] - T[0][0]) * (yy - T[0][1]) - (T[1][1] - T[0][1]) * (xx - T[0][0])) / A; e[(u >= -.02) & (v >= -.02) & (u + v <= 1.02)] = min(2, int(k * 3))
    return e
