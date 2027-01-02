"""La gente del sueño: Josefa de siempre (con las poses nuevas), Josefa Tenorio con el uniforme de los Andes, Josefa en el tubo, el Futre, los pasajeros, Clara, los dos hombres de traje, Espe a la mesa y los soldados del Callao.
    python herramientas/gente.py [quién ...]      usa los cuerpos y las poses del Cap. 6 (iso_cap6/herramientas)"""
import math, os, sys
import numpy as np
AQUI = os.path.dirname(os.path.abspath(__file__)); IS = os.path.join(AQUI, '../..'); sys.path[:0] = [f'{IS}/iso_cap6/herramientas', f'{IS}/iso_edificio/herramientas']
import pasa; pasa.RAIZ = os.path.join(AQUI, '..')
import vecinos as V, josefa as J, espe as E, gente as G
from vecinos import P, S, N
cl = G.claves
D, SEN = V.D, V.SENTADO

# ---------- las armas y lo que llevan ----------
def asta(): m = V.M(); m.tubo((0, 0, -16.), (0, 0, 52.), .55, .5, 'arma', '7a5230', 'arma', m=7); m.huevo((0, 0, 53.4), (.9, .9, 2.2), 'arma', 'd8b050', 'arma', 6); return m
def fusil():
    m = V.M(); m.tubo((0, 0, 3.), (0, 0, 24.), .5, .45, 'arma', '8c8c94', 'arma', m=6); m.tubo((.35, 0, -2.), (.3, 0, 19.), .85, .6, 'arma', '6a4024', 'arma', m=6); m.tubo((.4, 0, -2.), (1.7, 0, -11.), 1., 1.5, 'arma', '6a4024', 'arma', m=6); m.tubo((-.2, 0, 24.), (-.2, 0, 34.), .35, .1, 'arma', 'c8ccd4', 'arma', m=4); return m
def hoja(): m = V.M(); m.caja((.6, 0, 4.), (.18, 3.9, 5.), 'arma', 'ece4cc', 'arma'); [m.caja((.36, y, z), (.1, a, .35), 'arma', k, 'arma') for y, z, a, k in ((0, 6.6, 2.4, 'c0402c'), (0, 2.2, 2.6, '5a4a3a'), (-1.2, 4.2, .4, '5a4a3a'), (1.2, 4.2, .4, '5a4a3a'), (2.6, 7.6, .8, '3aa050'))]; return m

# ---------- los cuerpos ----------
def traje(m, f, corbata=None, faldon=0.):
    c = f['med']; H, C = c['hombro'], c['cadera']; m.caja((3.2, 0, H - 3.8), (.5, 1.1, 3.), 'pecho', 'e8e4d8', 'torso')
    if corbata: m.caja((3.75, 0, H - 4.), (.25, .45, 2.8), 'pecho', corbata, 'torso')
    [m.caja((3.35, s * 1.7, H - 4.2), (.6, .8, 3.2), 'pecho', f['top'], 'torso', 8 * s) for s in (-1, 1)]; m.tubo((0, 0, C + 3.), (-.1, 0, C - 1.2 - faldon), 3.5, 3.9, 'pelvis', f['top'], 'torso', False, 1.02); return m
def sombrero(m, c, k, cinta, copa=3.4, ala=5.2): q = np.array((.4, 0, c['cab'] + 5.6)); m.tubo(q, q + (0, 0, .6), ala, ala - .2, 'cabeza', k, 'cabeza', True, .92, m=22); m.tubo(q + (0, 0, .5), q + (0, 0, 1.5), 3.9, 3.85, 'cabeza', cinta, 'cabeza', False, .94, m=18); m.tubo(q + (0, 0, 1.4), q + (0, 0, copa + 1.), 3.85, 3.3, 'cabeza', k, 'cabeza', True, .92, m=18); return m
def soldado(k, vivo, correa='e8e0cc', gala='1c1a1e', pelo='2a1c16', piel='b87a54'):
    f = dict(piel=piel, top=k, bot='d8d0bc' if vivo != 'c8a030' else 'c8c4b8', pie='1c1816', pelo=pelo, med=P.medidas(1.)); c = f['med']; m = V.cuerpo(f); H, C = c['hombro'], c['cadera']
    return uniforme(m, c, k, vivo, correa, gala), f
def uniforme(m, c, k, vivo, correa, gala, morrion=True):
    H, C = c['hombro'], c['cadera']; Y = c['ancho_h']
    for s in (-1, 1): m.tubo((2.9, s * (Y - .9), H - .4), (3.2, -s * 1.9, C + 3.2), .62, .62, 'pecho', correa, 'torso', m=5); m.tubo((-2.7, s * (Y - .9), H - .4), (-2.8, -s * 1.9, C + 3.2), .62, .62, 'pecho', correa, 'torso', m=5); m.huevo((0, s * (Y + .3), H + .5), (1.5, 1.4, .8), 'pecho', vivo, 'torso', 7)
    m.tubo((0, 0, H + .2), (0, 0, H + 1.5), 2.3, 2.2, 'pecho', vivo, 'torso', False); m.tubo((-.2, 0, C + 2.4), (-.4, 0, C - .4), 3.5, 3.7, 'pelvis', k, 'torso', False); m.caja((-3.4, 0, C - 2.4), (.5, 2.2, 3.), 'pelvis', k, 'torso'); m.tubo((0, 0, C + 1.7), (0, 0, C + 2.7), 3.6, 3.6, 'pelvis', correa, 'torso', False); m.caja((-3.4, 2.4, C + .6), (1., 1.6, 1.4), 'pelvis', '1c1816', 'torso')
    if morrion: q = np.array((.3, 0, c['cab'] + 5.)); m.tubo(q, q + (.2, 0, 5.2), 3.5, 4.1, 'cabeza', gala, 'cabeza', True, 1., m=16); m.tubo(q + (0, 0, .1), q + (0, 0, 1.), 3.65, 3.65, 'cabeza', vivo, 'cabeza', False, 1., m=16); m.tubo(q + (2.6, 0, .2), q + (4.6, 0, -.2), 2.6, 2.2, 'cabeza', gala, 'cabeza', True, .3); m.huevo(q + (3.8, 0, 3.), (.5, 1., 1.2), 'cabeza', 'd8b050', 'cabeza', 6); m.huevo(q + (3.4, 0, 6.6), (.8, .8, 1.6), 'cabeza', vivo, 'cabeza', 6)
    return m
def andes():
    """Josefa con el uniforme: la casaca azul encima de su propio cuerpo, sin morrión y con la misma cola."""
    a = J.F.copy(); J.F.update(top='2c4478', bot='d8d0bc', pie='1c1816'); m = V.cuerpo(J.F); J.F.clear(); J.F.update(a); k = m.F.__len__(); viejo = V.cuerpo; V.cuerpo = lambda f: m; caja, tubo = m.caja, m.tubo
    C = J.C; salta = [False]
    m.caja = lambda c, *q: None if q[2] in ('4a6e96', '5e5238', '6a4426', 'c84a3e') else caja(c, *q); m.tubo = lambda *q, **w: None if q[5] in ('4a6e96', '3c5c80', '5a3a22') else tubo(*q, **w)
    J.cuerpo(); m.caja, m.tubo = caja, tubo; V.cuerpo = viejo; return uniforme(m, C, '2c4478', 'b83430', 'e8e0cc', '1c1a1e', False)
def tubo_():
    """En el tubo: un camisón claro, descalza."""
    a = J.F.copy(); J.F.update(top='c8dce0', bot='c8dce0', pie=J.F['piel']); m = V.cuerpo(J.F); J.F.clear(); J.F.update(a); viejo = V.cuerpo; V.cuerpo = lambda f: m; caja, tubo = m.caja, m.tubo
    m.caja = lambda c, *q: None if q[2] in ('4a6e96', '5e5238', '6a4426', 'c84a3e') else caja(c, *q); m.tubo = lambda *q, **w: None if q[5] in ('4a6e96', '3c5c80', '5a3a22') else tubo(*q, **w)
    J.cuerpo(); m.caja, m.tubo = caja, tubo; V.cuerpo = viejo; C = J.C; m.tubo((0, 0, C['cadera'] + 2.), (0, 0, C['cadera'] - 6.), 3.4, 4.4, 'pelvis', 'c8dce0', 'torso', False); return m
FUT = dict(piel='d8c8b0', top='1e1c24', bot='2a2830', pie='121014', pelo='8a8478', med=P.medidas(1.03))
def futre(): c = FUT['med']; m = traje(V.cuerpo(FUT), FUT, None, 3.); m.tubo((3.6, -.9, c['hombro'] - 1.), (3.6, .9, c['hombro'] - 1.), .5, .5, 'pecho', 'e8e4d8', 'torso', m=6); q = np.array((.5, 0, c['cab'] + 3.)); m.huevo(q + (3.6, 0, -1.3), (.7, 1.9, .45), 'cabeza', '8a8478', 'cabeza', 6); [m.huevo(q + (1.4, s * 2.8, -1.4), (1.3, .5, 1.8), 'cabeza', '8a8478', 'cabeza', 6) for s in (-1, 1)]; m.tubo((3.9, .6, c['hombro'] - 6.4), (3.7, 2.4, c['hombro'] - 7.4), .25, .25, 'lomo', 'd8b050', 'torso', m=5); return m
def galera(): m = V.M(); m.tubo((0, 0, 0), (0, 0, .5), 5.6, 5.5, 'arma', '141218', 'arma', True, .92, m=20); m.tubo((0, 0, .5), (0, 0, 1.6), 3.8, 3.8, 'arma', '5a5048', 'arma', False, .94, m=16); m.tubo((0, 0, 1.5), (0, 0, 7.4), 3.8, 4.1, 'arma', '141218', 'arma', True, .94, m=16); return m
def planilla(): m = V.M(); m.caja((0, 0, 0), (3.2, 4.4, .3), 'manol', 'e8dcc0', 'arma'); [m.caja((-2.2 + .8 * i, 0, .32), (.12, 3.4, .04), 'manol', '6a5a48', 'arma') for i in range(6)]; return m
CLA = dict(piel='dcac8a', top='7a3a48', bot='4a4658', pie='3a2a26', pelo='94683e', largo=True, delantal='d8cfb8', med=P.medidas(.95, ancho_h=3.2, brazo=5.9, ante=5.9))
HO = [dict(piel='c89a78', top='34363e', bot='34363e', pie='141214', pelo='1c1816', med=P.medidas(1.03)), dict(piel='b88868', top='3e3a36', bot='3e3a36', pie='141214', pelo='3a3632', med=P.medidas(1.0))]
def hombre(i): f = HO[i]; m = traje(V.cuerpo(f), f, '6a1e24' if i == 0 else '2a3a5a', 1.); return m
PAS = {'pasajera': dict(piel='d8b090', top='4a3a5a', bot='4a3a5a', pie='1c1816', pelo='4a3022', largo=True, delantal='4a3a5a', med=P.medidas(.95, ancho_h=3.2, brazo=5.9, ante=5.9)), 'pasajero': dict(piel='c89a78', top='5a4a3a', bot='3a342e', pie='1c1816', pelo='3a2a1e', med=P.medidas(1.))}

# ---------- las poses ----------
BANCO = {**N, 'z': -5.4, 'inc': -2, 'lomo': 4, 'pcx': 10.4, 'plx': 10.4, 'pcy': .2, 'ply': .2, 'mcx': 6.8, 'mcz': -9.2, 'mcy': .2, 'mlx': 6.8, 'mlz': -9.2, 'mly': .2, 'cc': 18, 'cl': 18, 'b': 90, 'bl': 0} # sentado derecho, las manos en las rodillas
BA = {**N, 'mcx': 5.4, 'mcz': -3.6, 'mcy': -1.2, 'cc': 30, 'b': 80, 'bl': 0, 'dos': 1, 'inc': 3, 'lomo': 3, 'cl': 30, 'lb': -60., 'pcx': -1.6, 'plx': 1.6}
BC = {**BA, 'inc': 14, 'lomo': 7, 'cab': -10, 'b': 66, 'mcx': 6., 'mcz': -4.4}
Jd = J.D
FL = lambda t: {**N, 'z': .9 * S(t), 'inc': 5, 'lomo': 14, 'cab': 22 + 3 * S(t, 1, .2), 'pcx': 1.4 + .6 * S(t, 1, .1), 'pcz': 4., 'pca': 48, 'plx': -.6 + .6 * S(t, 1, .4), 'plz': 4.6, 'pla': 54, 'mcx': 3.6 + .6 * S(t, 1, .3), 'mcz': -8., 'mcy': 3., 'mlx': 3.2, 'mlz': -7.6 + .6 * S(t), 'mly': 3.4, 'cc': 40, 'cl': 40, 'lb': -60.}
GR = {**Jd, 'z': -2., 'inc': -6, 'lomo': -8, 'cab': -34, 'mcx': 2.4, 'mcz': -5., 'mcy': 4.4, 'mlx': 2.4, 'mlz': -5., 'mly': 4.4, 'cc': 40, 'cl': 40, 'pcx': -2.6, 'plx': 2.6}
JOS = {
    'bandera': (2., 10, 1, 0, J.q(BA, .3)), 'bandera_corre': (.62, 26, 1, 85, J.paso(BC, 20., 5.6, .4, 1.4, .4, 5., luz=False)), 'bandera_anda': (.92, 22, 1, 40, J.paso(BA, 15., 2.6, .6, .7, .3, luz=False)),
    'banderazo': (.7, 26, 0, 0, cl([(0, BA), (.18, {**BA, 'x': -1.6, 'tor': 34, 'giro': 24, 'mcx': 1., 'mcz': 0., 'b': 130, 'bl': 20}), (.34, {**BA, 'x': 3.6, 'z': -2.6, 'inc': 16, 'tor': -30, 'mcx': 10., 'mcz': -3., 'b': 8, 'bl': -14, 'plx': 8., 'pcx': -4.}), (.44, {**BA, 'x': 3.8, 'inc': 18, 'tor': -34, 'mcx': 9., 'mcz': -4.6, 'b': -6, 'bl': -24, 'plx': 8., 'pcx': -4.}), (.7, {**BA, 'x': 0})])),
    'levanta': (.9, 22, 0, 0, cl([(0, {**BA, 'z': -7., 'inc': 34, 'lomo': 20, 'mcx': 7., 'mcz': -9., 'b': 4}), (.35, {'z': -6., 'b': 12}), (.9, BA)])),
    'hoja': (2.4, 10, 1, 0, J.q({**Jd, 'mcx': 7.8, 'mcz': -1., 'mcy': -1.4, 'mlx': 7.6, 'mlz': -1.2, 'mly': -1.2, 'cc': 26, 'cl': 26, 'cab': 8, 'b': 78, 'bl': 0}, .2)), 'sube': (.7, 24, 0, 0, cl([(0, {**J.R0, 'x': 0}), (.2, {'z': 3., 'x': 3., 'mcx': 9., 'mcz': 5., 'mlx': 9., 'mlz': 5., 'plx': 8., 'plz': 8.}), (.7, {**Jd, 'x': 0, 'z': 0})])),
    'sentada': (2.6, 8, 1, 0, J.q({**BANCO, 'cab': 2, 'lb': -60.}, .15)), 'grita': (.5, 24, 1, 0, lambda t: {**GR, 'x': .3 * S(t, 3), 'z': GR['z'] - .3 * S(t, 2), 'cabl': 3 * S(t, 4)}), 'flota': (4., 8, 1, 0, FL),
    'ahoga': (.7, 20, 1, 0, lambda t: {**FL(0.), 'z': .6 * S(t, 2), 'inc': -8 + 5 * S(t), 'lomo': -8, 'cab': -30, 'cabg': 10 * S(t, 2), 'mcx': 8.2 + 1. * S(t, 2), 'mcz': 1. + 2. * S(t), 'mlx': 8.2 - 1. * S(t, 2), 'mlz': 1. - 2. * S(t), 'mcy': 1., 'mly': 1., 'pcx': 3. + 3. * S(t), 'plx': 3. - 3. * S(t)}),
}
FU = {**V.LARGA, 'b': 40}; FC = {**V.LARGA, 'inc': 13, 'lomo': 9, 'b': 34}; FA = {**G.MIRA, 'b': 0, 'bl': 0, 'dos': 1}
SOL = {'quieto': (2., 10, 1, V.respira(FU)), 'corre': (.6, 24, 1, lambda t, f=V.paso(FC, 20., 5.4, .4, 1.3, .3): {**f(t), 'dos': 1}), 'camina': (.96, 20, 1, lambda t, f=V.paso(FU, 15., 2.4, .6, .7, .3): {**f(t), 'dos': 1}), 'apunta': (1.6, 10, 1, V.respira(FA, .2)), 'tira': (.4, 26, 0, cl([(0, {**FA, 'x': -1.2, 'b': 9}), (.12, {'x': -1.4}), (.4, {**FA, 'x': 0})])),
    'agacha': (2., 8, 1, V.respira({**G.RODILLA, 'b': 40, 'dos': 1}, .2)), 'bayoneta': (.75, 26, 0, cl([(0, {**FU, 'b': 6}), (.26, {'x': -2., 'mcx': .6, 'mcz': -5., 'b': 4, 'tor': 20}), (.4, {'x': 4.6, 'z': -2.4, 'inc': 17, 'mcx': 9., 'mcz': -4., 'b': 2, 'tor': -14, 'plx': 8., 'pcx': -5.}), (.75, {**FU, 'x': 0, 'b': 6})])),
    'dolor': (.45, 24, 0, cl([(0, FU), (.08, {'x': -2.6, 'inc': -14, 'cab': -18}), (.2, {'x': -3.6, 'inc': 10, 'lomo': 18, 'z': -2.4}), (.45, {**FU, 'x': 0})])), 'cae': (1.1, 24, 0, cl([(0, FU), (.12, {'x': -2., 'inc': -12, 'cab': -20, 'dos': 0}), (.42, {'z': -10., 'inc': 6, 'lomo': 20, 'pcx': -8., 'pca': 76, 'plx': -9., 'pla': 80, 'dos': 0}), (.78, {**G.A.BOCA, 'b': 0, 'bl': -60, 'dos': 0}), (1.1, {**G.A.BOCA, 'b': 0, 'bl': -60, 'dos': 0})]))}
TIENE = {**BANCO, 'inc': 4, 'mcx': 8.6, 'mcz': -5.4, 'mcy': -1.4, 'cc': 34, 'b': 58, 'bl': 0, 'cab': 8}
EM = {**N, 'z': -4.2, 'inc': 3, 'lomo': 6, 'cab': 10, 'pcx': 9., 'pcz': 5., 'plx': 9., 'plz': 5., 'pcy': .2, 'ply': .2, 'mcx': 5.6, 'mcz': -6., 'mlx': 5.6, 'mlz': -6., 'mcy': -.6, 'mly': -.6, 'cc': 24, 'cl': 24, 'pca': 20, 'pla': 20}
def hace(nombre, c, mallas, ANIM, colita=False, agua=False):
    pasa.limpia(); hu = J.huesos if colita else lambda p: P.huesos(c, p)[0]; O = hu({**N, 'lb': -8.} if colita else N); ar = pasa.esqueleto(nombre, [*O] + (J.K.HUESOS if colita else []))
    for n, m in mallas: pasa.cuerpo(n, ar, np.concatenate(m.V), m.F, m.H, [V.COL[i] for i in m.M])
    for n, a in ANIM.items():
        d, fps, rep, f = a[0], a[1], a[2], a[-1]; k = round(d * fps); L = [hu(f(i / k * (1 if rep else d))) for i in range(k + 1)]; pasa.anima(ar, n, J.con_cola(L, k / d, rep, a[3] if len(a) > 4 else 0, agua=agua) if colita else L, k / d)
    pasa.guarda(nombre)
def todas(*q): return {n: J.ANIM[n] for n in q} | JOS
CUALES = {
    'josefa': lambda: hace('josefa', J.C, [('cuerpo', J.cuerpo()), ('hoja', hoja())], todas('quieto0', 'camina0', 'corre0', 'toma0', 'susto'), True),
    'andes': lambda: hace('andes', J.C, [('cuerpo', andes()), ('asta', asta())], todas('quieto0', 'camina0', 'corre0', 'golpeada', 'muere'), True),
    'tubo_josefa': lambda: hace('tubo_josefa', J.C, [('cuerpo', tubo_())], {n: JOS[n] for n in ('flota', 'ahoga')}, True, True),
    'futre': lambda: hace('futre', FUT['med'], [('cuerpo', futre()), ('galera', galera()), ('planilla', planilla())], {'sentado': (3., 8, 1, V.respira({**BANCO, 'mlx': 7.6, 'mlz': -6.6, 'mcx': 8.4, 'mcz': -8.6, 'b': 90}, .15)), 'lee': (3., 10, 1, lambda t: {**BANCO, 'mlx': 7.8, 'mlz': -4.6 + .2 * S(t), 'cab': 20 + 2 * S(t, 2), 'cabg': -6 + 5 * S(t), 'mcx': 8.4, 'mcz': -8.6, 'b': 90}), 'mira': (3., 8, 1, V.respira({**BANCO, 'mlx': 7.6, 'mlz': -6.6, 'cabg': 0, 'cab': -4, 'lomo': 0, 'mcx': 8.4, 'mcz': -8.6, 'b': 90}, .1))}),
    'clara': lambda: hace('clara_mesa', CLA['med'], [('cuerpo', V.cuerpo(CLA))], {'sentada': (3., 8, 1, V.respira({**BANCO, 'inc': 2, 'mcx': 6.4, 'mcz': -5.6, 'mlx': 6.4, 'mlz': -5.6, 'cab': 8}, .12)), 'a_la_nena': (3., 8, 1, V.respira({**BANCO, 'inc': 4, 'mcx': 6.4, 'mcz': -5.6, 'mlx': 7.4, 'mlz': -5.4, 'mly': 3.6, 'cabg': -46, 'tor': -12, 'cab': 8}, .12))}),
    'hombre0': lambda: hace('hombre0', HO[0]['med'], [('cuerpo', hombre(0)), ('hoja', hoja())], {'sentado': (3., 8, 1, V.respira(TIENE, .1)), 'muestra': (3., 8, 1, V.respira({**TIENE, 'mcx': 11., 'mcz': -3.8, 'inc': 9, 'b': 66}, .1))}),
    'hombre1': lambda: hace('hombre1', HO[1]['med'], [('cuerpo', hombre(1))], {'sentado': (3., 8, 1, V.respira({**BANCO, 'inc': 3, 'mcx': 7., 'mcz': -5.4, 'mlx': 7., 'mlz': -5.4}, .1))}),
    'espe': lambda: hace('espe_mesa', E.C, [('cuerpo', E.cuerpo())], {'mesa': (3., 8, 1, V.respira({**EM, 'cab': 20}, .12)), 'mira': (3., 8, 1, V.respira({**EM, 'cab': -6}, .08))}),
    'pasajera': lambda: hace('pasajera', PAS['pasajera']['med'], [('cuerpo', sombrero(V.cuerpo(PAS['pasajera']), PAS['pasajera']['med'], '3a2c44', 'a87c8c', 1.8, 6.4))], {'sentado': (3.4, 8, 1, V.respira({**BANCO, 'cab': 14}, .2))}),
    'pasajero': lambda: hace('pasajero', PAS['pasajero']['med'], [('cuerpo', sombrero(traje(V.cuerpo(PAS['pasajero']), PAS['pasajero'], '3a2a22'), PAS['pasajero']['med'], '4a3e34', '1c1816'))], {'sentado': (3.8, 8, 1, V.respira({**BANCO, 'cab': 22, 'lomo': 9}, .2))}),
    'patriota': lambda: (lambda q: hace('patriota', q[1]['med'], [('cuerpo', q[0]), ('fusil', fusil())], SOL))(soldado('2c4478', 'b83430')),
    'realista': lambda: (lambda q: hace('realista', q[1]['med'], [('cuerpo', q[0]), ('fusil', fusil())], SOL))(soldado('e0dccc', '8a2028', '8a6a42', '2a2224', piel='d0a080')),
}
if __name__ == '__main__':
    for q in sys.argv[1:] or CUALES: V.COL.clear(); CUALES[q]()
