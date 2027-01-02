"""Los cuerpos de la muestra de sigilo: los mismos del Cap. 5 isométrico (iso_cap5/herramientas/gente.py), con las animaciones que faltaban.
    python iso_sigilo/herramientas/gente.py [quién ...]      deja modelos/*.glb y datos/cuerpos.json
Las de Tomero (ahorcar y tirar la botella) están en iso_cap5/herramientas/gente5.py. Las de andar salen de anda_z(): el pie que pisa se queda clavado en el piso, y lo que avanza el cuerpo en cada momento va a datos/cuerpos.json. El juego lo mueve con eso, y por eso no patinan."""
import json, math, os, sys
import numpy as np
AQUI = os.path.dirname(os.path.abspath(__file__)); RAIZ = os.path.join(AQUI, '..'); sys.path.insert(0, os.path.join(AQUI, '../../iso_cap5/herramientas'))
import gente as G
import pasa
P, A = G.P, G.A; pasa.RAIZ = RAIZ
TAU = math.tau; PZ = A.PARADO
S = lambda t, k=1, f=0.: math.sin((t * k + f) * TAU)
suave = lambda k: k * k * (3 - 2 * k)

def avance(largo, tiron):
    """Cuánto avanzó en el momento t (0 a 1) de un paso doble. tiron: [(cuánto, dónde, cada cuánto)]: por dónde se apura y dónde se frena."""
    n = 240; v = np.array([max(.12, 1 + sum(a * math.cos(TAU * k * (i / n - p)) for a, p, k in tiron)) for i in range(n)]); d = np.concatenate([[0], np.cumsum(v)]) / v.sum() * largo
    return lambda t: math.floor(t) * largo + float(np.interp((t % 1.) * n, np.arange(n + 1), d))

def anda_z(base, largo, tiron, cl=.5, doble=.12, cae=(5., 5.), alza=(3., 3.), arrastra=(0, 0), cuerpo=None):
    """El pie de cerca pisa en 0 y el de lejos en cl; doble: cuánto quedan los dos en el piso. cae: a cuánto adelante de la cadera pisa cada uno. arrastra: el que va raspando la punta."""
    D = avance(largo, tiron)
    def f(t):
        p = dict(base)
        for l, pisa, sale, i in (('c', 0., cl + doble, 0), ('l', cl, 1. + doble, 1)):
            u = t if t >= pisa else t + 1. # el último paso
            if u >= pisa and u < sale: x = cae[i] - (D(u) - D(pisa)); z, a = 0., 34 * max(0, (u - pisa) / (sale - pisa) - .62) / .38
            else: # en el aire, de donde levantó a donde va a pisar
                k = (u - sale) / (pisa + 1. - sale); x0 = cae[i] - (D(sale) - D(pisa)); x = x0 + (cae[i] - x0) * suave(k); z = alza[i] * math.sin(math.pi * k ** (.7 if arrastra[i] else .9)); a = 34 + (4 - 34) * k if arrastra[i] else 40 * (1 - k) - 16 * k
            p[f'p{l}x'] = x; p[f'p{l}z'] = z + max(0, a) * .03; p[f'p{l}a'] = a
        if cuerpo: p.update({k: base.get(k, 0) + v for k, v in cuerpo(t).items()})
        return p
    f.avance = D; f.largo = largo; return f

COLGADO = {**PZ, 'inc': 6, 'lomo': 26, 'cab': 4, 'cabl': 10, 'mcx': 2.6, 'mcz': -11.4, 'mlx': 4.2, 'mlz': -11., 'mcy': 1.4, 'mly': 1.2, 'cc': 6, 'cl': 6, 'z': -1.2}
SIGUE = {**A.ENCIMA, 'cc': 14, 'cl': 10}
RAUDO = {**A.ENCIMA, 'inc': 22, 'lomo': 18, 'cab': -36, 'z': -2.2, 'mcx': 9.5, 'mcz': -2., 'mlx': 8., 'mlz': -4.4, 'cc': 24, 'cl': 30}
HINCADO = {**PZ, 'z': -10.8, 'x': 0, 'inc': 26, 'lomo': 44, 'cab': 18, 'cabl': 0, 'giro': 0, 'pcx': -8., 'pca': 78, 'pcz': 0, 'plx': -9.4, 'pla': 82, 'plz': 0, 'pcy': 1.4, 'ply': 1.4, 'mcx': 3., 'mcz': -11., 'mlx': 3.6, 'mlz': -11., 'mcy': .4, 'mly': .4, 'cc': 14, 'cl': 14}
C = lambda l: (lambda t: A.curva(l, t))
def cajon(alto, sale):
    """Acostado boca abajo adentro de un cajón de la morgue, con la cabeza para afuera. El origen queda debajo de la cadera; alto: cuánto más arriba de ese origen está la bandeja, para que los brazos puedan colgar. atras: cuánto queda la cabeza metida en lo oscuro, así primero se ven solo los brazos."""
    E = {**P.NEUTRA, 'x': 0, 'z': -16.5 + alto, 'inc': 86, 'lomo': -10, 'cab': -10, 'pcx': -20., 'plx': -20., 'pcz': alto, 'plz': alto, 'pca': 84, 'pla': 84, 'cc': 34, 'cl': 34}
    def b(l, adelante, abajo, afuera): return {f'm{l}x': abajo, f'm{l}z': adelante, f'm{l}y': afuera}
    if sale: # apoya las dos manos, saca la cabeza, mira, y se arrastra de dos tirones
        q = C([(0, {**E, **b('c', 12., 2., 1.), **b('l', 7.5, 8., 2.)}), (.22, {**b('c', 6.5, 9., 2.5), **b('l', 6.5, 9., 2.5)}), (.5, {'lomo': -22, 'cab': -30, 'cabl': 14}), (.72, {'lomo': -34, 'cab': -46, 'cabl': -10, **b('c', 3., 9.5, 4.)}), (.95, {'lomo': -24, 'cabl': 8, **b('c', 10., 5., 2.), **b('l', 3., 9.5, 4.)}), (1.2, {'lomo': -30, 'cab': -40, **b('c', 6., 9.5, 2.5)}), (1.5, {'lomo': -18, 'cab': -30, 'cabl': 0, **b('c', 9., 7., 2.), **b('l', 10., 6., 3.)})]); return lambda t: {**q(t), 'atras': float(np.interp(t, (.16, .5), (17., 0.)))}
    q = C([(0, {**E, **b('c', 12., 2., 1.), **b('l', 7.5, 8., 2.)}), (.3, b('c', 9., -7., 1.)), (.48, b('c', 6.5, 9.5, 1.5)), (.9, {**b('c', 6.5, 9.5, 1.5), **b('l', 12., 0., 5.)}), (1.3, {**b('c', 7., 9., 1.5), **b('l', 9.5, -5., 7.)}), (1.5, b('l', 6., 9.5, 4.)), (1.9, {**b('c', 12., 1., 6.), **b('l', 6.5, 9.5, 3.)}), (2.3, {**b('c', 11., -2., -4.), **b('l', 7., 9., 1.)}), (2.65, {**b('c', 10.5, 4., 5.), **b('l', 11., 3., 4.)}), (3., {**E, **b('c', 12., 2., 1.), **b('l', 7.5, 8., 2.)})]); return lambda t: {**q(t), 'atras': 17.}
def mira_lados(t):
    k = lambda a, b: suave(min(1, max(0, (t - a) / (b - a)))); cab = 46 * k(0, .12) - 92 * k(.38, .54) + 46 * k(.84, 1.); cu = 20 * k(.06, .22) - 42 * k(.46, .66) + 22 * k(.88, 1.)
    return {**PZ, 'cab': -14, 'cabg': cab - cu * .5, 'tor': cu, 'lad': cu * .12, 'lomo': 22 + 2 * S(t, 2), 'cabl': 8 * S(t, 1, .2), 'mcx': 4.4 + cu * .05, 'mlx': 6. - cu * .05}

# nombre: (segundos, cuadros por segundo, pose según el momento (0 a 1), o en segundos si no se repite), se repite
Z = {
    # sin nada que perseguir: la cabeza colgando, arrastra el pie de lejos
    'vaga': (1.7, 16, anda_z(COLGADO, 17., [(.45, .30, 1), (.25, .1, 2)], .56, .16, (4., 2.4), (1.9, .9), (0, 1), lambda t: {'z': -.8 * (.5 + .5 * math.cos(TAU * 2 * (t - .06))), 'lad': 5 * S(t, 1, .02), 'tor': 6 * S(t, 1, .2), 'cabl': 9 * S(t, 1, -.12), 'cab': 5 * S(t, 2, .1), 'mcx': -1.6 * S(t, 1, .16), 'mlx': 1.4 * S(t, 1, .1), 'inc': 2.5 * S(t, 1, .1)}), 1),
    # una pierna que no le sirve: se deja caer en la buena y arrastra la otra de un tirón
    'renguea': (1.3, 20, anda_z({**PZ, 'inc': 11, 'lomo': 20, 'mcx': 7., 'mcz': -7., 'mlx': 4.6, 'mlz': -10.4}, 21., [(.62, .22, 1), (.2, .7, 2)], .62, .1, (6.4, 1.6), (3.6, .5), (0, 1), lambda t: {'z': -2.2 * max(0., S(t, 1, -.60)) - .4, 'lad': 9 * S(t, 1, -.06), 'tor': 12 * S(t, 1, .18), 'giro': 6 * S(t, 1, .15), 'inc': 7 * S(t, 1, .02), 'cabl': 12 * S(t, 1, -.16), 'cab': 6 * S(t, 1, .1), 'mcx': 2. * S(t, 1, .3), 'mcz': 1.4 * S(t, 1, .1), 'mlx': -1.6 * S(t, 1, .2)}), 1),
    # lo vio: los brazos por delante y el cuerpo echado encima; cada paso es una caída que se ataja
    'sigue': (1.05, 20, anda_z(SIGUE, 29., [(.34, .24, 1), (.3, .1, 2)], .54, .08, (7., 5.4), (3.2, 2.2), (0, 0), lambda t: {'z': -1.5 * (.5 + .5 * math.cos(TAU * 2 * (t - .08))), 'lad': 6 * S(t, 1, .0), 'tor': 11 * S(t, 1, .22), 'inc': 4 * S(t, 2, .05), 'cabl': 9 * S(t, 1, -.14), 'mcz': 1.6 * S(t, 1, .12), 'mlz': 1.6 * S(t, 1, .55), 'mcx': 1.2 * S(t, 1, .2), 'mlx': -1.2 * S(t, 1, .2)}), 1),
    # los que corren: desarmados, con los brazos sin gobierno
    'apura': (.66, 24, anda_z(RAUDO, 45., [(.2, .2, 1), (.16, .1, 2)], .53, -.1, (8., 6.6), (6.6, 5.), (0, 0), lambda t: {'z': 1.4 * S(t, 2, -.05), 'lad': 7 * S(t, 1, .0), 'tor': 20 * S(t, 1, .22), 'inc': 5 * S(t, 2, .1), 'cabl': 12 * S(t, 1, -.1), 'mcx': 3.4 * S(t, 1, .45), 'mlx': 4.2 * S(t, 1, .02), 'mcz': 3.4 * S(t, 1, .2), 'mlz': 3.8 * S(t, 1, .8), 'mcy': 1.5 * S(t, 1, .1), 'mly': 2. * S(t, 1, .5)}), 1),
    # se da vuelta en el lugar, a los pasitos
    'pisotea': (.9, 16, lambda t: {**PZ, 'pcx': 1.6 + 1.4 * S(t, 1), 'pcz': 1.7 * max(0., S(t)), 'plx': -2. + 1.6 * S(t, 1, .5), 'plz': 1.4 * max(0., S(t, 1, .5)), 'pla': 6, 'lad': -5 * S(t, 1, .03), 'z': -1.6 + .5 * S(t, 2), 'cabl': 8 * S(t, 1, .2)}, 1),
    'mira': (3.6, 14, mira_lados, 1),
    # comiendo, de rodillas: las dos manos en el piso, tironea y se lo lleva a la boca
    'come': (2.2, 16, C([(0, HINCADO), (.24, {'inc': 34, 'lomo': 52, 'cab': 26, 'mcz': -11.6, 'mlz': -11.8, 'cabl': -10}), (.42, {'inc': 36, 'cabg': 16, 'cabl': 14}), (.58, {'inc': 33, 'cabg': -16, 'cabl': -12, 'mcx': 2.}), (.8, {'inc': 16, 'lomo': 40, 'cab': 10, 'cabg': 0, 'mcx': 5.4, 'mcz': -5., 'mlx': 5.2, 'mlz': -5.4}), (1.05, {'inc': 13, 'lomo': 42, 'cab': 22, 'mcx': 4.6, 'mcz': -1.6, 'mlx': 4.6, 'mlz': -1.8, 'cabl': 6}), (1.25, {'cab': 14, 'cabl': -6}), (1.42, {'cab': 24, 'cabl': 6}), (1.62, {'cab': 14, 'inc': 15}), (2.2, HINCADO)]), 2),
    # levanta la cara, quieto, con las manos todavía abajo
    'come_oye': (.9, 20, C([(0, HINCADO), (.16, {'inc': 8, 'lomo': 26, 'cab': -26, 'mcx': 5., 'mcz': -9.}), (.26, {'inc': 5, 'lomo': 22, 'cab': -30, 'cabl': 14}), (.5, {'cabl': -4}), (.9, {'cabl': 8})]), 0),
    'come_para': (1.1, 20, C([(0, {**HINCADO, 'inc': 8, 'lomo': 26, 'cab': -26}), (.3, {'z': -9.4, 'inc': 32, 'lomo': 34, 'cab': -24, 'pcx': 3., 'pcz': 0, 'pca': 0, 'plx': -9., 'pla': 70, 'mcx': 6., 'mcz': -9., 'mlx': 7., 'mlz': -9.}), (.52, {'z': -7.4, 'inc': 34, 'lad': 6}), (.8, {'x': 1., 'z': -3., 'inc': 20, 'lomo': 30, 'lad': -4, 'plx': -5., 'pla': 14, 'pcy': 0, 'ply': 0}), (1.1, PZ)]), 0),
    # se lleva algo por delante: el cuerpo sigue de largo, da dos pasos ligeros con los brazos abiertos y se endereza
    'traspie': (.95, 24, C([(0, SIGUE), (.1, {'x': 1.6, 'z': -2., 'inc': 28, 'lomo': 26, 'cab': -20, 'pcx': -6., 'pca': 50, 'pcz': 2., 'plx': 1., 'mcx': 9., 'mcz': -5., 'mcy': 4, 'mlx': 8., 'mlz': -2., 'mly': 5}), (.26, {'x': 4., 'z': -4.6, 'inc': 44, 'lomo': 24, 'cab': -30, 'pcx': 11., 'pca': 0, 'pcz': 0, 'plx': -7., 'pla': 50, 'plz': 1.4, 'mcx': 10., 'mcz': -8., 'mlx': 11., 'mlz': -4., 'lad': 8}), (.44, {'x': 4., 'z': -4., 'inc': 36, 'pcx': 2., 'plx': 9., 'pla': 0, 'plz': 0, 'lad': -8, 'mcx': 11., 'mcz': -3., 'mlx': 7., 'mlz': -8.}), (.68, {'x': 2., 'z': -2.4, 'inc': 18, 'lomo': 24, 'lad': 4, 'pcx': 5., 'plx': -2., 'mcy': 1, 'mly': 1}), (.95, {**SIGUE, 'x': 0})]), 0),
    # contra un auto o una puerta: levanta los puños de a uno y los deja caer con todo el cuerpo
    'golpea': (1.15, 22, C([(0, {**SIGUE, 'pcx': 3.4, 'plx': -5., 'mcx': 9.4, 'mcz': -1.6, 'mlx': 9.4, 'mlz': -1.2}), (.2, {'x': -1., 'inc': 0, 'lomo': 8, 'tor': 24, 'mcx': 3., 'mcz': 9., 'cc': 40, 'cab': -26}), (.36, {'x': 1.6, 'z': -2.6, 'inc': 22, 'lomo': 26, 'tor': -14, 'mcx': 10.4, 'mcz': -.6, 'cc': 10, 'cab': -10, 'cabl': 12}), (.46, {'x': 1.2, 'inc': 19}), (.72, {'x': -1., 'inc': 0, 'lomo': 8, 'tor': -26, 'mlx': 3.6, 'mlz': 9., 'cl': 40, 'cab': -26, 'cabl': 0}), (.88, {'x': 1.8, 'z': -2.8, 'inc': 23, 'lomo': 27, 'tor': 12, 'mlx': 10.6, 'mlz': -.4, 'cl': 10, 'cab': -10, 'cabl': -12}), (.98, {'x': 1.2, 'inc': 18}), (1.15, {**SIGUE, 'x': 0, 'tor': 0, 'pcx': 3.4, 'plx': -5., 'mcx': 9.4, 'mcz': -1.6, 'mlx': 9.4, 'mlz': -1.2})]), 2),
    # lo vio: se sacude, se infla y le salen los brazos
    'alerta': (.85, 24, C([(0, PZ), (.1, {'x': -1., 'inc': -4, 'lomo': 6, 'cab': -34, 'cabl': -8, 'mcx': 1., 'mcz': -10., 'mlx': 2., 'mlz': -9.4, 'mcy': 3, 'mly': 3}), (.26, {'x': -1.6, 'inc': -9, 'lomo': -4, 'cab': -30, 'mcx': 1., 'mcz': -7.4, 'mcy': 5, 'mlx': 1.6, 'mlz': -6.6, 'mly': 5, 'cc': 34, 'cl': 34, 'z': -.6, 'cabl': 10}), (.42, {'cabl': -10, 'inc': -8}), (.54, {'cabl': 8, 'x': -1.4}), (.85, {**SIGUE, 'x': 0, 'pcx': 5., 'plx': -4.6})]), 0),
    # los cajones de la morgue: los brazos que tantean, y después salir. Los de abajo de todo (cajon0) casi no tienen adónde colgar
    'cajon': (3., 16, cajon(9., False), 2), 'cajon0': (3., 16, cajon(2., False), 2), 'cajon_sale': (1.5, 20, cajon(9., True), 0), 'cajon0_sale': (1.5, 20, cajon(2., True), 0),
    # lo agarran del cuello de atrás: manotea, patalea y se afloja
    'atrapado': (2., 20, C([(0, PZ), (.12, {'x': -2., 'inc': -14, 'lomo': -8, 'cab': -30, 'cabl': 0, 'mcx': 6., 'mcz': -3., 'mlx': 7., 'mlz': -2., 'cc': 40, 'cl': 40}), (.3, {'x': -2.6, 'z': -2.4, 'inc': -17, 'lomo': 0, 'mcx': 3.4, 'mcz': 1.8, 'mlx': 3.4, 'mlz': 2., 'mcy': -.6, 'mly': -.6, 'cc': 60, 'cl': 60, 'pcx': 5., 'pcz': 2., 'plx': 0, 'pla': 0}), (.48, {'pcx': 1., 'pcz': 0, 'plx': 7., 'plz': 4., 'pla': -20, 'lad': 7, 'cabl': 14}), (.66, {'pcx': 7., 'pcz': 4.4, 'pca': -20, 'plx': 1., 'plz': 0, 'lad': -7, 'cabl': -10, 'mcz': 2.6}), (.84, {'pcx': 2., 'pcz': 0, 'plx': 6., 'plz': 3., 'lad': 6}), (1.04, {'z': -4., 'plx': 5., 'plz': 0, 'pcx': 6., 'lad': -4, 'mcz': .6, 'cabl': 8}), (1.3, {'z': -6.6, 'inc': -20, 'lomo': 12, 'cab': 0, 'pcx': 7.5, 'plx': 6., 'mcx': 3., 'mcz': -6., 'mlx': 3., 'mlz': -5., 'lad': 0, 'cc': 20, 'cl': 20}), (1.65, {'z': -12., 'x': -4., 'inc': -30, 'lomo': 26, 'cab': 26, 'cabl': 16, 'pcx': 9., 'pca': -34, 'plx': 8., 'pla': -30, 'mcx': 1.6, 'mcz': -10., 'mlx': 1.6, 'mlz': -10., 'mcy': 2, 'mly': 2}), (2., {'z': -14.6, 'x': -5., 'inc': -40, 'cab': 30})]), 0),
}
def cuadros(d, fps, f, rep):
    k = round(d * fps); return [f(i / k if rep == 1 else i / k * d) for i in range(k + 1)], k / d
def huesos(c, p):
    O = P.huesos(c, {k: v for k, v in p.items() if k != 'atras'})[0]; O['cabeza'][0, 3] -= p.get('atras', 0); return O
def hace(quien):
    pasa.limpia(); c = P.CUERPOS[quien]; ar = pasa.esqueleto(quien, list(P.huesos(c, P.NEUTRA)[0])); m = P.cuerpo(quien); pasa.cuerpo('cuerpo', ar, np.concatenate(m.V), m.F, m.H, [G.color(q) for q in m.M])
    for n in G.POSEIDO:
        if n == 'camina': continue
        fps, d, cl = A.Z[n]; k = round(d * fps); pasa.anima(ar, n, [P.huesos(c, A.curva(cl, i / fps))[0] for i in range(k + 1)], fps)
    for n, (d, fps, f, rep) in Z.items(): q, v = cuadros(d, fps, f, rep); pasa.anima(ar, n, [huesos(c, p) for p in q], v)
    pasa.guarda(quien)

def datos():
    M = {q: {k: round(v / pasa.PX, 4) for k, v in c.items() if k != 'esc'} for q, c in P.CUERPOS.items() if q in G.QUIENES or q in ('esposa', 'marido')} # los del 5 B, en el edificio de Josefa
    V = {n: {'dura': d, 'largo': round(f.largo / pasa.PX, 4), 'avance': [round((f.avance(i / 32) if i < 32 else f.largo) / pasa.PX, 4) for i in range(33)]} for n, (d, _, f, _r) in Z.items() if hasattr(f, 'avance')}
    json.dump({'medidas': M, 'anda': V, 'repiten': [n for n, q in Z.items() if q[3]]}, open(f'{RAIZ}/datos/cuerpos.json', 'w'), separators=(',', ':'))

if __name__ == '__main__':
    datos(); [hace(q) for q in sys.argv[1:] or [q for q in G.QUIENES if q != 'tomero']]
