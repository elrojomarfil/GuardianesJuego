"""Los voluntarios, vestidos para la nieve: campera inflada, guantes, gorro de lana, cuello y mochila. Los cuerpos, las armas y las animaciones son los del Cap. 5 (iso_cap5/herramientas/gente5.py); las armas de fuego, las de iso_sigilo/herramientas/voluntarios.py.
    python herramientas/gente.py [quién ...]     deja modelos/<quién>.glb"""
import os, sys
AQUI = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(AQUI, '../../iso_cap5/herramientas'))
import numpy as np
import gente5 as G5
import gente as G, vecinos as V, pasa
sys.path.append(os.path.join(AQUI, '../../iso_sigilo/herramientas')); import voluntarios as F # el arma de fuego de cada uno y sus poses
P, N = G.P, G.N; pasa.RAIZ = os.path.join(AQUI, '..')
ROPA = { # campera, pantalón, botas, gorro, cuello, guantes, mochila
    'chofer': dict(top='7a4a2a', bot='2f3138', pie='241c18', gorro='8a2f2a', cuello='c8bca0', guante='2a2422', mochila=None),
    'voluntaria': dict(top='d07a28', bot='33405a', pie='4a3426', gorro='e8e0cc', cuello='3c5a78', guante='7a2c2c', mochila='4a5a44'),
    'pibe': dict(top='3f6f8c', bot='2c2e36', pie='4a3a2c', gorro='d8b23c', cuello='a8443a', guante='22242a', mochila='6a3a34'),
    'soldado': dict(top='dcdfe2', bot='c4c9ce', pie='211e1c', gorro=None, cuello='56603c', guante='2a2c26', mochila='56603c'),
}
def abrigo(m, f, r):
    """Lo que va encima: r, la ropa; f, la ficha con las medidas."""
    c = f['med']; H, C, Y = c['hombro'], c['cadera'], c['ancho_h']; q = np.array((.5, 0, c['cab'] + 3.)); B = lambda p, t, k, n=10: m.huevo(q + np.array(p, float), t, 'cabeza', k, 'cabeza', n)
    for z, w in ((1.6, 4.3), (4.2, 4.5), (6.8, 4.35)): m.huevo((.2, 0, H - z), (w, w * 1.12, 1.75), 'pecho', r['top'], 'torso') # la campera, en rollos
    for z in (1.4, 3.4): m.huevo((.05, 0, C + z), (4.1, 4.5, 1.6), 'lomo', r['top'], 'torso')
    m.tubo((.2, 0, H + .1), (.35, 0, H + 1.9), 2.9, 2.5, 'pecho', r['cuello'], 'torso', False)
    for l, s in (('c', -1), ('l', 1)):
        a = np.array((0, s * Y, H)); b = a - (0, 0, c['brazo']); d = b - (0, 0, c['ante'])
        for k in (.18, .5, .82): m.huevo(a + (b - a) * k, (2.25, 2.25, 1.5), 'brazo' + l, r['top'], 'brazo' + l, 8)
        for k in (.15, .5, .8): m.huevo(b + (d - b) * k, (1.95, 1.95, 1.35), 'ante' + l, r['top'], 'brazo' + l, 8)
        m.huevo(d - (0, 0, 1.), (1.85, 1.6, 1.95), 'mano' + l, r['guante'], 'brazo' + l, 8)
    if r['gorro']: B((-.15, 0, 2.3), (3.75, 3.4, 2.9), r['gorro'], 12); m.tubo(q + (-.1, 0, 1.3), q + (-.05, 0, 2.6), 3.95, 3.85, 'cabeza', r['cuello'], 'cabeza', False, .9, m=18); B((-.4, 0, 5.3), (1.1, 1.1, 1.1), r['cuello'], 6)
    if r['mochila']: m.caja((-4.9, 0, H - 4.6), (1.7, 2.9, 4.2), 'pecho', r['mochila'], 'torso'); m.tubo((-4.8, -3.2, H + .4), (-4.8, 3.2, H + .4), 1.2, 1.2, 'pecho', r['cuello'], 'torso')
_cuerpo = G5.cuerpo; QUIEN = ['']
def cuerpo(f): m = _cuerpo(f); abrigo(m, f, ROPA[QUIEN[0]]); return m
G5.cuerpo = cuerpo
if __name__ == '__main__':
    pasa.guarda = F.con_fuego
    for q in sys.argv[1:] or ROPA:
        QUIEN[0] = q; f = G5.FICHAS[q]; r = ROPA[q]; f.update(top=r['top'], bot=r['bot'], pie=r['pie']); [f.pop(k, None) for k in ('chaleco', 'gorra', 'corto_pelo', 'correaje')]; G5.hace(q)
