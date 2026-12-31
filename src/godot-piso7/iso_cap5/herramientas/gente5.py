"""Los que van con Tomero hasta el hospital: la voluntaria (maza), el chofer (pala), el pibe (caño) y el soldado (FAL); y el portero. Colores, de arte/cap5.px.js.
También le suma el FAL a Tomero.    python herramientas/gente5.py [quién ...]"""
import sys
import numpy as np
import gente as G
import vecinos as V
P, S, N, pasa = G.P, G.S, G.N, G.pasa
FICHAS = {
    'voluntaria': dict(piel='c08a64', top='4a5e52', bot='40557a', pie='6e4c34', pelo='3a241a', cola=True, chaleco='c86a2c', med=P.medidas(.96, ancho_h=3.2, brazo=5.9, ante=5.9)),
    'chofer': dict(piel='b98660', top='5e5348', bot='4a4a44', pie='3a2c22', pelo='4a4440', gorra='3c4c66', barba='4a4440', chaleco='c86a2c', med=P.medidas(1.02)),
    'pibe': dict(piel='d09a74', top='8c3a3a', bot='34363e', pie='d8d4c8', pelo='241a16', corto_pelo=True, chaleco='c86a2c', med=P.medidas(.94)),
    'soldado': dict(piel='b98660', top='5c6642', bot='525b3c', pie='211e1c', pelo='2a221c', casco='56603c', correaje='3c4430', med=P.medidas(1.02)),
    'vecino': dict(piel='c08a64', top='6a7484', bot='4a4238', pie='2e2622', pelo='6a625a', barba='7a7268', med=P.medidas(1.02)),
    'vecina': dict(piel='cf9d78', top='b87c78', bot='3c4258', pie='d8d4c8', pelo='2e1e18', cola=True, med=P.medidas(.93, ancho_h=3., brazo=5.7, ante=5.7)),
    'portero': dict(piel='a8734e', top='2c3240', bot='24262e', pie='1c1a1a', pelo='241c18', gorra='20242e', med=P.medidas(1.)),
}
def cuerpo(f):
    m = V.cuerpo(f); c = f['med']; H, C = c['hombro'], c['cadera']; q = np.array((.5, 0, c['cab'] + 3.)); B = lambda p, r, k, n=8: m.huevo(q + np.array(p, float), r, 'cabeza', k, 'cabeza', n)
    k = f.get('chaleco') or f.get('correaje')
    if k:
        m.tubo((.15, 0, H - 7.4), (.2, 0, H - 1.2), 3.75, 3.5, 'pecho', k, 'torso', False, 1.18)
        if f.get('chaleco'): [m.tubo((.15, 0, H - z), (.15, 0, H - z + .9), 3.86, 3.8, 'pecho', 'e8e4c8', 'torso', False, 1.18) for z in (6.4, 3.6)]
        else: [m.caja((3.5, s * 1.9, H - 7.6), (.9, 1.2, 1.4), 'pecho', '2e3426', 'torso') for s in (-1, 1)]
    if f.get('cola'): B((-3.4, 0, .6), (1.2, 1.2, 1.2), f['pelo'], 6); m.tubo(q + (-3.8, 0, .4), q + (-4.8, 0, -4.4), 1.15, .6, 'cabeza', f['pelo'], 'cabeza')
    if f.get('casco'): B((-.2, 0, 1.9), (4.4, 4., 3.2), f['casco'], 10); m.tubo(q + (-.1, 0, 1.2), q + (0, 0, 1.9), 4.9, 4.5, 'cabeza', f['casco'], 'cabeza', False, .92, m=18)
    return m
def maza(): m = V.M(); m.tubo((0, 0, -7.), (0, 0, 15.), .6, .6, 'arma', '8a6840', 'arma'); m.caja((0, 0, 16.4), (1.7, 3., 1.7), 'arma', '6c7078', 'arma'); return m
def canio(): m = V.M(); m.tubo((0, 0, -3.), (0, 0, 17.), .62, .62, 'arma', '8c96a0', 'arma'); return m
def fal():
    m = V.M(); m.caja((.1, 0, 1.4), (1.25, .85, 4.2), 'arma', '2c2e34', 'arma'); m.tubo((.35, 0, 5.4), (.3, 0, 13.), 1.05, .9, 'arma', '4a3a2a', 'arma'); m.tubo((-.2, 0, 5.), (-.2, 0, 24.), .5, .45, 'arma', '26282e', 'arma'); m.tubo((-.2, 0, 24.), (-.2, 0, 26.), .7, .7, 'arma', '26282e', 'arma')
    m.caja((-3., 0, 2.6), (2.4, .6, 1.15), 'arma', '34363c', 'arma') if False else m.caja((3., 0, 3.), (2.4, .6, 1.2), 'arma', '34363c', 'arma'); m.tubo((1., 0, -.6), (2.9, 0, -1.6), .7, .6, 'arma', '26282e', 'arma'); m.caja((.7, 0, -6.4), (1.5, .75, 4.), 'arma', '4a3a2a', 'arma'); m.caja((-1.3, 0, 21.), (.7, .2, .3), 'arma', '26282e', 'arma'); return m
ARMAS = {'voluntaria': ('maza', maza), 'chofer': ('pala', V.pala), 'pibe': ('canio', canio), 'vecino': ('canio', canio), 'soldado': ('fal', fal)}
L = V.LARGA; D = V.D; PELEA = {**L, 'inc': 9, 'z': -1.6}
LLEVA = {**D, 'mcx': 2.2, 'mcz': -9.6, 'mcy': 1.8, 'b': 24, 'bl': 10} # el arma en la mano, colgando
def con_arma(f):
    def q(t): p = f(t); p['b'] = LLEVA['b'] + 5 * S(t, 2); p['bl'] = 12; p['cc'] = 26; return p
    return q
MELE = {'quieto': (2.4, 8, 1, V.respira(LLEVA)), 'camina': (.96, 20, 1, con_arma(V.paso({**LLEVA}, 15., 2.4, .6, .7, 2.6))), 'corre': (.62, 24, 1, con_arma(V.paso({**LLEVA, 'inc': 12, 'mcz': -7.4, 'mlz': -7.4, 'mlx': 1.6}, 20., 5.4, .4, 1.3, 4.))),
    'agachado': (2.4, 8, 1, G.quieto({**LLEVA, **G.AG, 'mcz': -7.})), 'agachado_camina': (1.05, 20, 1, G.anda({**LLEVA, **G.AG, 'mcz': -7.}, 14., 2.4, .62, .5)),
    'guardia': (1.4, 12, 1, V.respira(PELEA)), 'habla': (1.6, 12, 1, lambda t: {**LLEVA, 'mlx': 4.8 + 1.2 * S(t), 'mlz': -5.6 + 1.8 * S(t, 2, .1), 'mly': 1.4, 'cl': 34, 'cab': 3 * S(t, 2), 'tor': 4 * S(t)}),
    'senala': (1.6, 10, 1, lambda t: {**LLEVA, 'mlx': 11., 'mlz': -.4 + .5 * S(t, 2), 'mly': .4, 'tor': 14, 'cabg': -8}),
    'pega': (.8, 24, 0, G.claves([(0, PELEA), (.2, {**PELEA, 'mcx': -.6, 'mcz': 2., 'b': 132, 'bl': 6, 'tor': 34, 'inc': -6, 'x': -1.}), (.38, {**PELEA, 'mcx': 9.4, 'mcz': -3., 'b': -6, 'bl': 0, 'tor': -28, 'inc': 22, 'x': 4., 'plx': 8., 'pcx': -5.}), (.52, {**PELEA, 'mcx': 8., 'mcz': -7., 'b': -34, 'bl': -6, 'tor': -28, 'inc': 22, 'x': 4., 'plx': 8., 'pcx': -5.}), (.8, PELEA)])),
    'sufre': (.5, 24, 0, G.claves([(0, PELEA), (.08, {**PELEA, 'x': -3., 'inc': -12, 'lomo': -6, 'cab': -18, 'tor': -20}), (.24, {**PELEA, 'x': -4.4, 'z': -3., 'inc': 6, 'lomo': 18, 'pcx': -8.}), (.5, PELEA)]))}
CARGA2 = {'mcx': 6., 'mcz': -5.4, 'mcy': 1., 'mlx': 6., 'mlz': -5.4, 'mly': 1., 'cc': 50, 'cl': 50} # las dos manos adelante: una camilla, un cajón
MELE |= {'lleva': (1.0, 20, 1, lambda t: {**V.paso(D, 14., 2.2, .6, .7, 0.)(t), **CARGA2}), 'llevaq': (2.4, 8, 1, V.respira({**D, **CARGA2})), 'sentado': V.COMUN['sentado']}
RIFLE = {k: G.TOMERO[k] for k in ('quieto', 'camina', 'corre', 'agachado', 'agachado_camina', 'apunta', 'apunta_adelante', 'apunta_atras', 'tira', 'golpeado')}
def hace(q):
    V.COL.clear(); f = FICHAS[q]; c = f['med']; pasa.limpia(); ar = pasa.esqueleto(q, list(P.huesos(c, N)[0])); l = [('cuerpo', cuerpo(f))] + ([(ARMAS[q][0], ARMAS[q][1]())] if q in ARMAS else [])
    for n, m in l: pasa.cuerpo(n, ar, np.concatenate(m.V), m.F, m.H, [V.COL[i] for i in m.M])
    if q == 'soldado':
        for n, (d, fps, rep, arma, g) in RIFLE.items(): k = round(d * fps); n = 'sufre' if n == 'golpeado' else n; pasa.anima(ar, n, [G.con_escopeta(c, g(i / k * (1 if rep else d))) for i in range(k + 1)], k / d)
        d, fps, _, g = MELE['habla']; k = round(d * fps); pasa.anima(ar, 'habla', [G.con_escopeta(c, {**G.BAJA, 'cab': 4 * S(i / k, 2), 'tor': 5 * S(i / k)}) for i in range(k + 1)], k / d)
    else:
        for n, (d, fps, rep, g) in ({k: V.COMUN[k] for k in ('quieto', 'camina', 'habla')} | {'senala': V.UNO['vecino']['senala']} if q == 'portero' else MELE).items(): k = round(d * fps); pasa.anima(ar, n, [P.huesos(c, g(i / k * (1 if rep else d)))[0] for i in range(k + 1)], k / d)
    pasa.guarda(q)
AGAC = {**G.BAJA, **G.AG, 'mcz': -7.}
SUELTO = {**N, 'z': -1.6, 'inc': 8, 'lomo': 8, 'pcx': -5., 'plx': 5., 'pcy': .8, 'ply': .8}
# Lo del sigilo: las hace con las manos vacías.
SIGILO = {
    # por atrás: un brazo le cruza el cuello y el otro cierra; se echa atrás y lo va bajando
    'ahorca': (2., 20, 0, G.claves([(0, {**SUELTO, 'mcx': 8., 'mcz': -2., 'mlx': 8., 'mlz': -1., 'z': -3.}), (.12, {'x': 2.6, 'z': -.8, 'inc': 8, 'mcx': 9.6, 'mcz': 1.4, 'mcy': -2.4, 'mlx': 8.4, 'mlz': 1.2, 'mly': -1.6, 'cc': 44, 'cl': 50, 'plx': 7.}), (.3, {'x': 0, 'z': -2., 'inc': -9, 'lomo': 10, 'mcx': 7., 'mcz': .8, 'mcy': -3., 'mlx': 6.4, 'mlz': 2.2, 'mly': -2.4, 'cab': 6, 'cabg': -16, 'pcx': -7.}), (.5, {'lad': 5, 'inc': -11}), (.68, {'lad': -5, 'inc': -8}), (.86, {'lad': 4, 'inc': -11}), (1.06, {'lad': -2, 'z': -3.}), (1.3, {'lad': 0, 'z': -5., 'inc': 0, 'x': -1.}), (1.65, {'z': -8.6, 'x': -3., 'inc': 18, 'lomo': 18, 'mcz': -1.6, 'mlz': -1., 'pcx': -9., 'pca': 58, 'plx': 3.}), (2., {'z': -9., 'inc': 24, 'mcx': 8., 'mcz': -4.6, 'mlx': 8., 'mlz': -4.4, 'mcy': 0, 'mly': 0})])),
    # la botella, con la zurda, de abajo de la cintura hasta arriba de la cabeza
    'lanza': (.7, 24, 0, G.claves([(0, {**AGAC, 'mlx': 5., 'mlz': -7.}), (.2, {'x': -2., 'z': -4., 'inc': 0, 'lomo': 2, 'tor': -30, 'mlx': -4., 'mlz': 5., 'mly': 3, 'cl': 60, 'cab': -10, 'cabg': 20, 'plx': -5., 'pcx': 5.}), (.3, {'x': 2., 'z': -4., 'inc': 18, 'lomo': 14, 'tor': 26, 'mlx': 9., 'mlz': 7., 'mly': 0, 'cabg': -14}), (.4, {'x': 2.6, 'inc': 26, 'tor': 34, 'mlx': 10., 'mlz': -3., 'mly': -3}), (.7, {**AGAC, 'x': 0, 'mlx': 5., 'mlz': -7., 'tor': 0, 'cabg': 0})])),
}

def tomero():
    """Tomero, con la escopeta y el FAL: el juego muestra uno u otro."""
    quien = 'tomero'; pasa.limpia(); c = P.CUERPOS[quien]; ar = pasa.esqueleto(quien, list(P.huesos(c, N)[0])); m = P.cuerpo(quien); V.COL.clear()
    pasa.cuerpo('cuerpo', ar, np.concatenate(m.V), m.F, m.H, [G.color(q) for q in m.M]); e = G.escopeta(); pasa.cuerpo('escopeta', ar, np.concatenate(e.V), e.F, e.H, [G.color(q) for q in e.M]); e = fal(); pasa.cuerpo('fal', ar, np.concatenate(e.V), e.F, e.H, [V.COL[i] for i in e.M])
    for n, (d, fps, rep, arma, f) in G.TOMERO.items():
        if n[0] == 'm' and n != 'muere' or n in ('clava', 'come', 'aguanta'): continue
        k = round(d * fps); poses = [f(i / k * (1 if rep else d)) for i in range(k + 1)]; pasa.anima(ar, n, [G.con_escopeta(c, p) if arma else P.huesos(c, p)[0] for p in poses], k / d)
    for n, (d, fps, rep, f) in SIGILO.items(): k = round(d * fps); pasa.anima(ar, n, [P.huesos(c, f(i / k * d))[0] for i in range(k + 1)], k / d)
    pasa.guarda(quien)
if __name__ == '__main__':
    for q in sys.argv[1:] or [*FICHAS, 'tomero']: tomero() if q == 'tomero' else hace(q)
