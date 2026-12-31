"""La gente del Hospital Central: el médico, la enfermera, la farmacéutica, el de seguridad, los que esperan, y Clara. Colores, de arte/cap5.px.js.
    python herramientas/gente_hospital.py [quién ...]"""
import sys
import numpy as np
import gente as G
import vecinos as V
import gente5 as G5
P, S, N, pasa = G.P, G.S, G.N, G.pasa
flaca = dict(ancho_h=3.2, brazo=5.9, ante=5.9)
FICHAS = {
    'medico': dict(piel='c89470', top='dfe3e2', bot='4e5a68', pie='2e2a2a', pelo='8a8682', barba='8a8682', bata='dfe3e2', bata_l=9.5, med=P.medidas(1.0)),
    'enfermera': dict(piel='b87f5c', top='dfe5e6', bot='c9d4d8', pie='e8e8e2', pelo='1e1614', cola=True, barbijo='9cc8cc', cruz=True, med=P.medidas(.95, **flaca)),
    'medica': dict(piel='c08a64', top='3e8a7a', bot='3a7a6c', pie='e0dcd0', pelo='2a1c16', cola=True, bata='e4e6e2', bata_l=9., cruz=True, med=P.medidas(.96, **flaca)),
    'farmaceutica': dict(piel='d8a480', top='d9e0de', bot='56606e', pie='4a3a30', pelo='6e4a32', cola=True, bata='dfe3e2', bata_l=8., med=P.medidas(.94, **flaca)),
    'guardia': dict(piel='a8734e', top='2c3240', bot='24262e', pie='1c1a1a', pelo='201a18', gorra='20242e', placa=True, med=P.medidas(1.03)),
    'senior': dict(piel='c8906a', top='3e6a86', bot='5a5044', pie='403026', pelo='5a5450', med=P.medidas(1.0)),
    'seniora': dict(piel='dcaa86', top='a4823a', bot='38405a', pie='7a3a34', pelo='4a2c1c', melena=True, med=P.medidas(.94, **flaca)),
    'clara': dict(piel='dcac8a', top='8a5a5e', bot='d6a888', pie='b8b0a0', pelo='94683e', melena=True, corto=True, bata='9fbcc0', bata_l=9., venda=True, med=P.medidas(.95, **flaca)),
}
def cuerpo(f):
    m = G5.cuerpo(f); c = f['med']; H, C = c['hombro'], c['cadera']; q = np.array((.5, 0, c['cab'] + 3.)); B = lambda p, r, k, n=8: m.huevo(q + np.array(p, float), r, 'cabeza', k, 'cabeza', n)
    if f.get('bata'):
        def pesa(t, p): l = 'c' if p[1] < 0 else 'l'; w = .7 * t; k = min(1., abs(p[1]) / 2.5); return {'pelvis': 1 - w, 'muslo' + l: w * (.5 + .5 * k), 'muslo' + ('l' if l == 'c' else 'c'): w * (.5 - .5 * k)}
        m.tubo((-.1, 0, C + 3.4), (-.3, 0, C - f['bata_l']), 3.55, 4.5, 'pelvis', f['bata'], 'torso', False, 1.04, pesa); m.tubo((0, 0, C + 1.4), (0, 0, C + 4.4), 3.6, 3.5, 'lomo', f['top'], 'torso', False, 1.1)
    if f.get('melena'): B((-2.4, 0, -1.4), (1.9, 2.6, 3.4), f['pelo']); B((-3., 0, -4.8), (1.4, 1.9, 2.8), f['pelo'])
    if f.get('barbijo'): B((2.6, 0, -1.5), (1.6, 2.2, 1.6), f['barbijo'])
    if f.get('cruz'): m.caja((3.75, -1.7, H - 4.), (.25, .9, .3), 'pecho', 'b8322e', 'torso'); m.caja((3.75, -1.7, H - 4.), (.25, .3, .9), 'pecho', 'b8322e', 'torso')
    if f.get('placa'): m.caja((3.8, -1.8, H - 3.6), (.3, .7, .8), 'pecho', 'd8b84a', 'torso'); m.tubo((0, 0, C + 1.4), (0, 0, C + 2.6), 3.65, 3.65, 'lomo', '0e0e12', 'torso', False, 1.1)
    if f.get('venda'): m.tubo((0, 0, C + 1.6), (0, 0, C + 3.8), 3.8, 3.7, 'lomo', 'e6e0d0', 'torso', False, 1.08); m.huevo((3.3, -1.4, C + 2.7), (.7, 1.1, .9), 'lomo', 'a83232', 'torso', 6); y = -c['ancho_c']; r = c['rodilla']; m.tubo((0, y, r + 4.4), (0, y, r + 1.), 2.6, 2.4, 'musloc', 'e6e0d0', 'piernac', False)
    return m
D = V.D
def cojea(b, largo, brazo, vence):
    f = V.paso(b, largo, 1.6, .62, .9, brazo)
    def q(t): p = f(t); k = max(0., S(t, 1, .1)); p['z'] = p.get('z', 0) - vence * k; p['inc'] = b['inc'] + 5 * k; p['mcx'] = 2.6; p['mcz'] = -7.6; p['mcy'] = -1.6; p['cc'] = 60; return p # con la mano en la venda
    return q
HERIDA = {**D, 'inc': 6, 'lomo': 6, 'mcx': 2.6, 'mcz': -7.6, 'mcy': -1.6, 'cc': 60}
BAJO = {**HERIDA, **G.AG, 'cab': -26} # agachada detrás de Tomero
MIEDO = {**D, 'z': -4., 'inc': 14, 'lomo': 20, 'cab': 16, 'pcx': 1.8, 'plx': -1.8, 'mcx': 3., 'mcz': 2.4, 'mcy': .2, 'mlx': 3., 'mlz': 2.4, 'mly': .2, 'cc': 80, 'cl': 80}
CARGA2 = {'mcx': 6., 'mcz': -5.4, 'mcy': 1., 'mlx': 6., 'mlz': -5.4, 'mly': 1., 'cc': 50, 'cl': 50} # las dos manos adelante, a la altura de la cintura
LLEVAN = {'lleva': (1.0, 20, 1, lambda t: {**V.paso(D, 14., 2.2, .6, .7, 0.)(t), **CARGA2}), 'llevaq': (2.4, 8, 1, V.respira({**D, **CARGA2}))}
UNO = {
    'clara': {'quieto': (2.4, 8, 1, V.respira(HERIDA)), 'camina': (1.1, 20, 1, cojea(HERIDA, 12., 2.4, 1.4)), 'corre': (.74, 24, 1, cojea({**HERIDA, 'inc': 13}, 17., 3.4, 1.8)), 'agachado': (2.4, 8, 1, V.respira(BAJO)), 'agachado_camina': (1.05, 20, 1, cojea(BAJO, 14., 1.2, .5)), 'foto': (2., 10, 1, V.respira({**HERIDA, 'mlx': 8.4, 'mlz': -.8, 'mly': .6, 'cl': 24})), 'asustada': (.6, 14, 1, lambda t: {**MIEDO, 'x': .25 * S(t, 2), 'tor': 2 * S(t)}),
        'sufre': (.5, 24, 0, G.claves([(0, HERIDA), (.08, {**HERIDA, 'x': -3., 'inc': -8, 'cab': -14, 'tor': -20}), (.24, {**HERIDA, 'x': -4., 'z': -4., 'inc': 12, 'lomo': 22, 'pcx': -7.}), (.5, HERIDA)]))},
    'enfermera': {'atiende': (1.6, 12, 1, lambda t: {**D, 'inc': 26, 'lomo': 14, 'cab': 14, 'mcx': 7. + .8 * S(t), 'mcz': -5.6 + .8 * S(t, 2), 'mlx': 7.2 - .8 * S(t), 'mlz': -5.8, 'cc': 34, 'cl': 34}), **LLEVAN, 'corre': V.COMUN['corre']},
    'medico': {'atiende': (2.2, 10, 1, lambda t: {**D, 'inc': 8, 'cab': 18, 'mcx': 5. + .5 * S(t, 2), 'mcz': -3.4, 'mcy': 0., 'mlx': 5.4, 'mlz': -4., 'mly': 0., 'cc': 60, 'cl': 60})},
}
UNO['medica'] = {'atiende': UNO['enfermera']['atiende']}
def hace(q):
    V.COL.clear(); f = FICHAS[q]; c = f['med']; pasa.limpia(); ar = pasa.esqueleto(q, list(P.huesos(c, N)[0])); m = cuerpo(f); pasa.cuerpo('cuerpo', ar, np.concatenate(m.V), m.F, m.H, [V.COL[i] for i in m.M])
    for n, (d, fps, rep, g) in ({k: V.COMUN[k] for k in ('quieto', 'camina', 'habla', 'sentado')} | UNO.get(q, {})).items(): k = round(d * fps); pasa.anima(ar, n, [P.huesos(c, g(i / k * (1 if rep else d)))[0] for i in range(k + 1)], k / d)
    pasa.guarda(q)
if __name__ == '__main__':
    for q in sys.argv[1:] or FICHAS: hace(q)
