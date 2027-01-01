"""Tomero y los poseídos, en 3D de verdad para la vista isométrica. Los cuerpos y las animaciones de los poseídos son los de la pelea del juego
(src/godot-piso7/herramientas/pelea3d.py y pelea3d_anda.py); acá se suman la escopeta, las poses de Tomero para apuntar a cualquier lado y las de ir a caballo.
    python herramientas/gente.py [quién ...]"""
import math, os, sys
import numpy as np
AQUI = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [AQUI, os.path.join(AQUI, '../../herramientas')]
import pasa
import pelea3d as P
import pelea3d_anda as A

S = lambda t, k=1, f=0: math.sin((t * k + f) * math.tau)
mez = lambda a, b, k: a + (b - a) * k

# ---------- menos caras: en pantalla miden 45 píxeles ----------
_h, _t = P.Malla.huevo, P.Malla.tubo
P.Malla.huevo = lambda s, c, r, hueso, mat, grupo, n=9: _h(s, c, r, hueso, mat, grupo, max(4, n - 3))
P.Malla.tubo = lambda s, a, b, ra, rb, hueso, mat, grupo, tapas=True, aplasta=1., pesa=None, m=14: _t(s, a, b, ra, rb, hueso, mat, grupo, tapas, aplasta, pesa, 8 if m == 14 else 16)

def color(m):
    r = P.RAMPA[m % 64]; return np.minimum(1, r[min(len(r) - 1, round((len(r) - 1) * .72))] / 255)

def tono(m, k):
    """El color del material, pero k escalones más claro o más oscuro de su propia paleta."""
    r = P.RAMPA[m % 64]; i = (len(r) - 1) * .72 + k; a = r[int(np.clip(math.floor(i), 0, len(r) - 1))]; b = r[int(np.clip(math.floor(i) + 1, 0, len(r) - 1))]; return np.minimum(1, (a + (b - a) * (i - math.floor(i))) / 255)
BARRO = np.array((.44, .34, .24))
def gastado(m, c):
    """Un color por cara en vez de uno por prenda: pliegues, rodillas gastadas, barro en los bajos, paja trenzada, lona con la base más oscura."""
    V = np.concatenate(m.V); r = np.random.default_rng(4); o = []
    for f, q in zip(m.F, m.M):
        x, y, z = V[list(f)].mean(0); n = np.cross(V[f[1]] - V[f[0]], V[f[2]] - V[f[0]]); n = n / (np.linalg.norm(n) + 1e-9); mat = P.MAT[q % 64]; k = .55 * n[2] + r.normal(0, .22); mezcla = 0.
        if mat == 'camisa': k += .95 * math.sin(z * 1.5 + y * .9 + x * .5) * (.6 + .4 * math.sin(y * 1.7)) + (.5 if z > c['hombro'] - 1 else 0) - (.7 if z < c['cadera'] + 3.4 else 0) + .45
        elif mat == 'jean': k += .7 * math.sin(z * 1.9 + y) + 1.5 * math.exp(-((z - c['rodilla']) / 1.7) ** 2) * (n[0] > .2) + .7 * math.exp(-((z - c['cadera'] + 4) / 2.5) ** 2) * (n[0] > .2); k += .35; mezcla = float(np.clip((8.2 - z) / 4.5 + r.normal(0, .12), 0, .8))
        elif mat == 'bota': mezcla = float(np.clip((3. - z) / 3. + r.normal(0, .15), 0, .7)); k += 2. + .8 * (x > 2)
        elif mat == 'paja': ra = math.hypot(x - .6, y); k = -1.6 if n[2] < -.3 else (-.55 if int(ra / .62) % 2 else .25) + r.normal(0, .38) - .9 * (ra > 7.) if z < c['cab'] + 7. else -.2 + .5 * (n[2] > .5) + r.normal(0, .45) # el ala, en vueltas de trenza
        elif mat in ('mochila', 'lonac'): k += .8 + .6 * math.sin(z * 1.6 + y * 1.3) - .7 * (z < c['hombro'] - 9)
        elif mat == 'correa': k += 1.6
        elif mat in ('pelo', 'barba', 'piel'): k += r.normal(0, .25)
        co = tono(q, k)
        if mat == 'jean': co = co * .62 + np.array((.40, .43, .46)) * .38 # desteñido
        o.append(co * (1 - mezcla) + BARRO * (1.1 + .25 * r.normal()) * mezcla)
    return o
caida = lambda a, r: (-.35 - 1.15 * np.cos(2 * a) + .25 * np.sin(3 * a)) * np.clip((r - 4.) / 3.4, 0, 1) ** 1.3
def detalles(m, c):
    """Lo que antes no llevaba: cinto con hebilla y cartuchos, puños arremangados, tapeta con botones, bolsillos, suela, ala caída del sombrero."""
    P0, H, Y = c['cadera'], c['hombro'], c['ancho_h']
    q = np.array((.6, 0, c['cab'] + 6.72)); n = 28; w = np.arange(n) / n * math.tau; ra = (4., 4.62, 5.24, 5.86, 6.48, 7.1, 7.66) # el ala trenzada: vueltas de paja, una clara y una oscura
    V = np.concatenate([np.stack([a * np.cos(w), a * .86 * np.sin(w), caida(w, a)], 1) + q for a in ra]); m.mete(V, [(i * n + k, (i + 1) * n + k, (i + 1) * n + (k + 1) % n, i * n + (k + 1) % n) for i in range(len(ra) - 1) for k in range(n)], 'cabeza', 'paja', 'cabeza')
    m.tubo((0, 0, P0 + .9), (0, 0, P0 + 2.1), 3.62, 3.62, 'lomo', 'correa', 'torso', False, 1.12, m=28); m.caja((3.7, 0, P0 + 1.5), (.35, .8, .65), 'lomo', 'lonac', 'torso')
    for a in (-62, -44, 44, 62, 118, -118, 136, -136): w = math.radians(a); q = np.array((3.85 * math.cos(w), 4.25 * math.sin(w), P0 + 1.1)); m.tubo(q, q + (0, 0, 1.5), .42, .42, 'lomo', 'paniuelo', 'torso', False, m=5); m.tubo(q - (0, 0, .45), q + (0, 0, .15), .46, .46, 'lomo', 'lonac', 'torso', False, m=5)
    for z in (H - 2.4, H - 5., H - 7.6): m.huevo((3.35 if z > H - 7 else 3.05, 0, z), (.35, .35, .35), 'pecho', 'lonac', 'torso', 4)
    for s in (-1, 1): m.caja((3.05, s * 1.75, H - 4.3), (.45, .95, .85), 'pecho', 'camisa', 'torso'); m.caja((3.25, s * 1.75, H - 3.5), (.4, 1., .25), 'pecho', 'correa', 'torso')
    for l, s in (('c', -1), ('l', 1)):
        y = s * Y; d = np.array((0, y, H - c['brazo'] - c['ante'])); m.tubo(d + (0, 0, 2.5), d + (0, 0, 1.2), 1.75, 1.7, 'ante' + l, 'camisa', 'brazo' + l, False); m.tubo(d + (0, 0, 1.3), d + (0, 0, .3), 1.22, 1.2, 'ante' + l, 'piel', 'brazo' + l, False)
        y = s * c['ancho_c']; m.tubo((0, y, 4.9), (0, y, 3.5), 2.25, 2.4, 'pierna' + l, 'jean', 'pierna' + l, False); m.caja((1.2, y, .45), (3.4, 1.55, .45), 'pie' + l, 'fierro', 'pierna' + l)
def caer(m):
    """El ala del sombrero, caída adelante y atrás y levantada a los costados."""
    n = 0
    for k, V in enumerate(m.V):
        h = m.H[n]; n += len(V)
        if h == {'cabeza': 1.} and np.ptp(V[:, 0]) > 14.: a = np.arctan2(V[:, 1], V[:, 0] - .6); m.V[k] = V + np.stack([0 * a, 0 * a, caida(a, np.where(np.hypot(V[:, 0] - .6, V[:, 1]) > 6., 7.4, 0.)) - .15], 1)

def escopeta():
    m = P.Malla()
    for y in (-.62, .62): m.tubo((-.2, y, 3.), (-.2, y, 21.), .72, .66, 'arma', 'fierro', 'arma', False)
    m.caja((.2, 0, 1.6), (1.1, 1.1, 2.1), 'arma', 'fierro', 'arma'); m.tubo((.5, 0, 5.), (.4, 0, 11.), 1.05, .95, 'arma', 'mochila', 'arma')
    m.tubo((.5, 0, .4), (1.7, 0, -3.2), .95, .95, 'arma', 'mochila', 'arma'); m.tubo((1.6, 0, -2.6), (2.7, 0, -8.6), 1.1, 1.7, 'arma', 'mochila', 'arma'); return m

# ---------- la escopeta con las dos manos ----------
def con_escopeta(c, p, adelante=8.):
    """La mano derecha va donde dice la pose; la izquierda, al guardamanos."""
    O, info = P.huesos(c, {**p, 'dos': 0}); b, bl = math.radians(p['b']), math.radians(p['bl']); bw = np.array((math.cos(b) * math.cos(bl), -math.sin(bl), math.sin(b) * math.cos(bl)))
    T = O['pecho']; ho = T[:3, :3] @ (0, 0, c['hombro']) + T[:3, 3]; Rm = P.rot('y', p['inc'] + p['lomo']); q = Rm.T @ (info['mano'] + bw * adelante - ho)
    return P.huesos(c, {**p, 'dos': 0, 'mlx': q[0], 'mly': q[1] - c['ancho_h'] * .55, 'mlz': q[2]})[0]

N = P.NEUTRA
BAJA = {**N, 'z': -.6, 'inc': 3, 'lomo': 5, 'cab': -2, 'pcx': -2.2, 'plx': 2., 'pcy': .6, 'ply': .6, 'mcx': 2.6, 'mcz': -8.2, 'mcy': .4, 'cc': 28, 'cl': 20, 'b': -22, 'bl': -46} # cruzada adelante del cuerpo, con el caño para abajo
MIRA = {**N, 'z': -1.4, 'inc': 7, 'lomo': 6, 'giro': 26, 'tor': 12, 'cab': 0, 'cabg': -36, 'cabl': 8, 'pcx': -5., 'pca': 6, 'plx': 4.6, 'pcy': .8, 'ply': .4, 'mcx': 5.6, 'mcz': -1.1, 'mcy': -1.4, 'cc': 50, 'cl': 10, 'b': 0, 'bl': 0} # al hombro
AG = {'z': -6.2, 'inc': 26, 'lomo': 18, 'cab': -30}

CARGA = {**N, 'z': -.6, 'inc': 0, 'lomo': 3, 'mcx': 6.4, 'mlx': 6.4, 'mcz': -6.6, 'mlz': -6.6, 'mcy': .6, 'mly': .6, 'cc': 22, 'cl': 22, 'pcx': -1., 'plx': 1.}
MESA = {**N, 'z': -4.4, 'inc': 5, 'lomo': 6, 'pcx': 8.2, 'plx': 8.2, 'pcy': .5, 'ply': .5, 'mcx': 7.6, 'mcz': -6.8, 'mcy': .6, 'mlx': 7.4, 'mlz': -7., 'mly': .8, 'cc': 30, 'cl': 30}

SUELTO = {**N, 'z': -.4, 'inc': 2, 'lomo': 4, 'cab': -2, 'pcx': -1.2, 'plx': 1.2}
ESPALDA = {**N, 'z': -2.6, 'inc': 30, 'lomo': 16, 'cab': -26, 'pcx': -1.5, 'plx': 1.5, 'mcx': 1., 'mlx': 1., 'mcz': .8, 'mlz': .8, 'mcy': -1.6, 'mly': -1.6, 'cc': 70, 'cl': 70}

def pasos(t, largo, alza, pisa, lado=False):
    """Dónde va cada pie en el momento t (0 a 1): pisa, va para atrás con el piso, y vuelve por el aire."""
    s = {}
    for l, f in (('c', 0.), ('l', .5)):
        u = (t + f) % 1.; A2 = largo / 2
        if u < pisa: x, z, a = A2 - largo * u / pisa, 0., 26 * max(0, u / pisa - .72) / .28 - 14 * max(0, .16 - u / pisa) / .16
        else: k = (u - pisa) / (1 - pisa); e = k * k * (3 - 2 * k); x, z, a = -A2 + largo * e, alza * math.sin(math.pi * k ** .8), mez(36, -16, e)
        if lado: s |= {f'p{l}y': (x * .55) * (-1 if l == 'c' else 1) + 1.2, f'p{l}z': z, f'p{l}a': 0, f'p{l}x': 1.2 if l == 'l' else -1.6}
        else: s |= {f'p{l}x': x, f'p{l}z': z + max(0, a) * .03, f'p{l}a': a}
    return s
def anda(base, largo, alza, pisa, baja, brazo=1.6, inc=0., gira=5., adelante=1, lado=False):
    def f(t):
        u = t if adelante > 0 else 1 - t; p = {**base, **pasos(u, largo, alza, pisa, lado)}
        p['z'] = base['z'] - baja * (.5 + .5 * math.cos(2 * math.tau * (u - pisa * .5 + .25 * 0))) - baja * .4; p['inc'] = base['inc'] + inc; p['tor'] = base['tor'] + gira * S(u, 1, .25); p['lad'] = 2.2 * S(u, 1, .2)
        p['mcz'] = base['mcz'] + .5 * S(u, 2); p['mcx'] = base['mcx'] + brazo * .3 * S(u, 1, .25); p['b'] = base['b'] + brazo * S(u, 2, .1); return p
    return f
def brazos(f, k): # y los brazos, al revés de las piernas
    def g(t): p = f(t); p['mcx'] = p.get('mcx', 0) + k * S(t, 1, .75) * -1; p['mlx'] = p.get('mlx', 0) + k * S(t, 1, .75); return p
    return g
CORRE = {**BAJA, 'inc': 15, 'lomo': 9, 'cab': -10, 'mcz': -6.6, 'b': 4, 'bl': -52}
def claves(l): return lambda t: A.curva(l, t)
def quieto(b, z=.35): return lambda t: {**b, 'z': b['z'] - z * (.5 - .5 * math.cos(t * math.tau)), 'mcz': b['mcz'] - .3 * (.5 - .5 * math.cos((t - .08) * math.tau)), 'cab': b['cab'] + 1.5 * S(t)}
SILLA = {**N, 'pcx': 4.4, 'pcz': 3.2, 'pcy': 6.6, 'pca': -8, 'plx': 4.4, 'plz': 3.2, 'ply': 6.6, 'pla': -8, 'inc': 0, 'lomo': 5, 'mcx': 5.6, 'mcz': -8.6, 'mcy': -1.6, 'mlx': 6.4, 'mlz': -8., 'mly': -1.8, 'cc': 24, 'cl': 24, 'b': 110, 'bl': 40}
SGAL = {**SILLA, 'z': 2.2, 'inc': 28, 'lomo': 18, 'cab': -30, 'pcx': 2., 'plx': 2., 'mcx': 8.6, 'mlx': 9.2, 'mcz': -6., 'mlz': -5.6}

# nombre: (segundos, cuadros por segundo, se repite, con escopeta en las manos, la pose según el momento)
TOMERO = {
    'quieto': (2.4, 8, 1, 1, quieto(BAJA)), 'camina': (.84, 20, 1, 1, anda(BAJA, 18., 2.6, .6, .8, inc=3.)), 'corre': (.6, 24, 1, 1, anda(CORRE, 21., 6., .38, 1.5, 3., gira=9.)),
    'agachado': (2.4, 8, 1, 1, quieto({**BAJA, **AG, 'mcz': -7.})), 'agachado_camina': (1.05, 20, 1, 1, anda({**BAJA, **AG, 'mcz': -7.}, 14., 2.4, .62, .5)),
    'apunta': (2., 8, 1, 1, quieto(MIRA, .25)), 'apunta_adelante': (.92, 20, 1, 1, anda(MIRA, 13., 2., .62, .5, .4, gira=1.5)), 'apunta_atras': (.92, 20, 1, 1, anda(MIRA, 12., 2., .62, .5, .4, gira=1.5, adelante=-1)),
    'apunta_costado': (.92, 20, 1, 1, anda({**MIRA, 'giro': 10, 'cabg': -20}, 13., 1.8, .62, .5, .4, gira=1., lado=True)),
    'tira': (.42, 24, 0, 1, claves([(0, {**MIRA, 'mcx': 3., 'mcz': -.4, 'b': 9, 'inc': -4, 'x': -1.6, 'cab': 6}), (.05, {'mcx': 2.4, 'b': 15, 'inc': -7, 'x': -2.4}), (.2, {'mcx': 4.6, 'b': 5, 'inc': 3, 'x': -1.}), (.42, {**MIRA, 'x': 0})])),
    # la quiebra, mete dos y la cierra de un golpe
    'recarga': (1.5, 20, 0, 1, claves([(0, MIRA), (.22, {**BAJA, 'mcx': 5., 'mcz': -6.4, 'b': 24, 'bl': -24, 'cab': 22, 'lomo': 12, 'giro': 10, 'cabg': -10}), (.5, {'b': -30, 'mcz': -5.4}), (.75, {'b': -34, 'mcz': -5.8}), (1., {'b': -30, 'mcz': -5.4}), (1.14, {'b': 22, 'mcz': -5.4}), (1.24, {'b': 14}), (1.5, MIRA)])),
    # el culatazo: carga atrás y mete la culata con la cadera
    'culatazo': (.62, 24, 0, 1, claves([(0, BAJA), (.16, {'x': -2., 'z': -2.4, 'inc': 0, 'giro': 30, 'tor': 30, 'mcx': 0., 'mcz': -5., 'mcy': 2.6, 'b': 60, 'bl': -40, 'cabg': -50, 'plx': 4.}), (.27, {'x': 4., 'z': -3.4, 'inc': 15, 'giro': -8, 'tor': -30, 'mcx': 9.6, 'mcz': -.6, 'mcy': -1., 'b': 128, 'bl': -34, 'cabg': 22, 'plx': 8., 'pca': 40, 'pcz': 2.4}), (.36, {'x': 4.6, 'inc': 18, 'tor': -38, 'mcx': 9.}), (.62, {**BAJA, 'x': 0})])),
    # con la escopeta atravesada, a dos manos
    'empuja': (.56, 24, 0, 1, claves([(0, BAJA), (.12, {'x': -2., 'z': -3., 'inc': 6, 'lomo': 12, 'mcx': 2., 'mcz': -4., 'mcy': 1.2, 'b': 6, 'bl': -82, 'plx': 4.}), (.21, {'x': 5., 'z': -3.6, 'inc': 24, 'lomo': 8, 'mcx': 11.6, 'mcz': -1., 'plx': 11., 'pcx': -7., 'pca': 44, 'pcz': 2.6, 'cab': -22}), (.32, {'x': 5.6, 'inc': 26}), (.56, {**BAJA, 'x': 0})])),
    'golpeado': (.42, 24, 0, 1, claves([(0, BAJA), (.06, {'x': -2.4, 'inc': -12, 'lomo': -6, 'cab': -20, 'tor': -22}), (.18, {'x': -4., 'z': -2.8, 'inc': 4, 'lomo': 20, 'cab': 8, 'pcx': -9.}), (.42, {**BAJA, 'x': 0})])),
    # lo tienen agarrado: hace fuerza con la escopeta en el medio
    'agarrado': (.7, 20, 1, 1, lambda t: {**BAJA, 'z': -3.4 + .5 * S(t, 2), 'inc': -7 + 5 * S(t), 'lomo': 12, 'tor': 12 * S(t, 1, .2), 'lad': 5 * S(t, 1, .4), 'cab': -14, 'cabg': 16 * S(t, 1, .1), 'mcx': 6.6 + 1.6 * S(t, 2), 'mcz': -1.6, 'mcy': 1., 'b': 10 + 8 * S(t), 'bl': -80, 'pcx': -7., 'pca': 22, 'pcz': 1., 'plx': 5.}),
    'muere': (1.2, 20, 0, 1, claves([(0, BAJA), (.18, {'z': -5., 'inc': 8, 'lomo': 20, 'cab': 14}), (.42, {'z': -10.6, 'inc': 2, 'lomo': 20, 'cab': 26, 'pcx': -8., 'pca': 76, 'plx': -9., 'pla': 80, 'mcz': -9.}), (.72, {'z': -12., 'x': 4., 'inc': 50, 'lomo': 20, 'mcx': 6.}), (.86, {**A.BOCA, 'b': 0, 'bl': -60, 'mcx': 5., 'mcz': 2.}), (1.2, A.BOCA)])),
    # con las manos: lo que lleva en brazos, clavar, comer, sostener una puerta
    'lleva': (2.4, 8, 1, 0, quieto(CARGA)), 'lleva_camina': (.92, 20, 1, 0, anda(CARGA, 15., 2.4, .6, .7, .3, gira=3.)),
    'clava': (.62, 20, 1, 0, lambda t: (lambda k: {**CARGA, 'lomo': 5, 'plx': 3., 'pcx': -3., 'mlx': 8.4, 'mlz': -1.4, 'mly': .2, 'mcx': 4.2 + 3.4 * (1 - k), 'mcz': -1. + 5.4 * k, 'b': 20 + 95 * k, 'cc': 40, 'tor': 10 * k})(max(0., math.sin(t * math.tau)) if t < .5 else 0.)),
    'come': (2.6, 12, 1, 0, lambda t: (lambda k: {**MESA, 'mcx': 7.6 - 2.8 * k, 'mcz': -6.8 + 8. * k, 'cab': 14 - 10 * k, 'lomo': 9 - 2 * k})(max(0., math.sin(t * math.tau)) ** 1.5)),
    'aguanta': (.7, 20, 1, 0, lambda t: {**CARGA, 'inc': 24 + 3 * S(t, 2), 'lomo': 6, 'cab': -12, 'z': -2., 'x': .4 * S(t, 2), 'pcx': -7., 'pca': 20, 'plx': 1., 'mcx': 8., 'mlx': 8., 'mcz': -1.6, 'mlz': -1.2, 'mcy': 1.4, 'mly': 1.4}),
    'agacha': (.8, 20, 0, 0, claves([(0, CARGA), (.35, {'z': -7., 'inc': 34, 'lomo': 20, 'cab': -10, 'mcx': 6., 'mlx': 6., 'mcz': -9., 'mlz': -9., 'pcx': -3., 'plx': 3.}), (.8, CARGA)])),
    # sin nada en las manos: así sale de la casa
    'quieto_m': (2.4, 8, 1, 0, quieto(SUELTO)), 'camina_m': (.84, 20, 1, 0, brazos(anda(SUELTO, 18., 2.6, .6, .8, inc=2.), 4.6)), 'corre_m': (.6, 24, 1, 0, brazos(anda({**SUELTO, 'inc': 15, 'lomo': 7, 'cab': -10, 'mcz': -7., 'mlz': -7., 'cc': 60, 'cl': 60}, 21., 6., .38, 1.5, 0., gira=9.), 7.)),
    'agachado_m': (2.4, 8, 1, 0, quieto({**SUELTO, **AG})), 'agachado_camina_m': (1.05, 20, 1, 0, brazos(anda({**SUELTO, **AG}, 14., 2.4, .62, .5), 2.5)),
    'punio': (.5, 24, 0, 0, claves([(0, {**SUELTO, 'mcx': 4., 'mcz': -3., 'mlx': 5., 'mlz': -2.}), (.13, {'x': -1.6, 'z': -2., 'inc': 2, 'tor': 34, 'giro': 20, 'mcx': 0., 'mcz': -2.6, 'plx': 4., 'cabg': -40}), (.23, {'x': 4., 'z': -2.6, 'inc': 16, 'tor': -34, 'giro': 0, 'mcx': 13., 'mcz': .6, 'mcy': -1., 'plx': 7., 'pca': 36, 'pcz': 2., 'cabg': 10}), (.32, {'x': 4.4, 'mcx': 12.}), (.5, {**SUELTO, 'x': 0})])),
    # el volante de la compuerta: las dos manos van en redondo
    'gira': (1.2, 20, 1, 0, lambda t: {**CARGA, 'z': -2.2, 'inc': 20 + 4 * S(t), 'lomo': 12, 'tor': 16 * S(t, 1, .2), 'cab': 4, 'pcx': -4., 'plx': 3.4, 'mcx': 8.4 + 3. * math.cos(t * math.tau), 'mlx': 8.4 - 3. * math.cos(t * math.tau), 'mcy': .4 + 2.2 * math.sin(t * math.tau), 'mly': .4 - 2.2 * math.sin(t * math.tau), 'mcz': -8.6, 'mlz': -8.6}),
    # el bidón a la espalda, doblado por el peso
    'espalda': (2., 10, 1, 0, quieto(ESPALDA, .5)), 'espalda_camina': (1.1, 20, 1, 0, anda(ESPALDA, 13., 2., .66, .9, 0., gira=3.)),
    'vuelca': (2., 12, 1, 0, lambda t: {**CARGA, 'inc': -4, 'lomo': 0, 'cab': -16, 'mcx': 8.4, 'mlx': 8., 'mcz': 3.2 + .3 * S(t, 2), 'mlz': 1.6 + .3 * S(t, 2), 'cc': 40, 'cl': 40, 'plx': 3., 'pcx': -3.}),
    # lo tiene colgado de un pie
    'colgado': (.9, 20, 1, 0, lambda t: {**SUELTO, 'inc': 8 * S(t), 'lomo': -10 + 10 * S(t, 1, .2), 'cab': 20, 'cabg': 20 * S(t, 1, .3), 'mcx': 5 * S(t), 'mlx': -5 * S(t), 'mcz': 6. + 2 * S(t, 2), 'mlz': 6. - 2 * S(t, 2), 'cc': 30, 'cl': 30, 'pcx': 6 + 3 * S(t, 2), 'pcz': 6., 'plx': 0., 'plz': 0.}),
}
POSEIDO = ('quieto', 'camina', 'ataca', 'cara', 'panza', 'nuca', 'empujado', 'cae', 'boca', 'vuela', 'rodillas', 'para', 'parab')
SIGUEN = {'quieto', 'camina'}
QUIENES = ('tomero',) # los poseídos son los de iso_sigilo/herramientas/gente.py

def hace(quien):
    pasa.limpia(); c = P.CUERPOS[quien]; ar = pasa.esqueleto(quien, list(P.huesos(c, N)[0])); m = P.cuerpo(quien, con_mochila=False); caer(m); detalles(m, c)
    pasa.cuerpo('cuerpo', ar, np.concatenate(m.V), m.F, m.H, gastado(m, c))
    if quien == 'tomero':
        b = P.Malla(); P.la_mochila(b, c['hombro']); pasa.cuerpo('mochila', ar, np.concatenate(b.V), b.F, b.H, gastado(b, c)) # aparte: sale de la casa sin ella hasta que la agarra
        e = escopeta(); pasa.cuerpo('escopeta', ar, np.concatenate(e.V), e.F, e.H, [color(q) for q in e.M])
        for n, (d, fps, rep, arma, f) in TOMERO.items():
            k = round(d * fps); poses = [f(i / k * (1 if rep else d)) for i in range(k + 1)] # las que se repiten van de 0 a 1; las otras, en segundos
            pasa.anima(ar, n, [con_escopeta(c, p) if arma else P.huesos(c, p)[0] for p in poses], k / d)
        import importlib.util; s = importlib.util.spec_from_file_location('gente_cap5', os.path.join(AQUI, '../../iso_cap5/herramientas/gente5.py')); G5 = importlib.util.module_from_spec(s); sys.path.append(os.path.dirname(s.origin)); s.loader.exec_module(G5) # agarrar por atrás: la misma del resto del juego
        d, fps, _, f = G5.SIGILO['ahorca']; k = round(d * fps); pasa.anima(ar, 'ahorca', [P.huesos(c, f(i / k * d))[0] for i in range(k + 1)], k / d)
    else:
        for n in POSEIDO:
            fps, d, cl = A.Z[n]; k = round(d * fps); pasa.anima(ar, n, [P.huesos(c, A.curva(cl, i / fps))[0] for i in range(k + 1)], fps)
    pasa.guarda(quien)

if __name__ == '__main__':
    for q in sys.argv[1:] or QUIENES: hace(q)
