"""Tomero vestido para la misión rebelde (pedido de Cris, 31/12/2026): boina, campera larga verde con cuello de corderito, pañuelo colorado, el brazalete de la resistencia, cartuchera cruzada y polainas.
El cuerpo mide lo mismo que el de siempre, y las armas y las animaciones son las suyas (iso_cap5/herramientas/gente5.py). Se usa en la nieve (iso_nave) y adentro de la nave (iso_nodriza).
    python herramientas/tomero.py     deja modelos/tomero.glb"""
import os, sys
AQUI = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(AQUI, '../../iso_cap5/herramientas'))
import numpy as np
import gente5 as G5
import gente as G, vecinos as V, pasa
P, N = G.P, G.N; pasa.RAIZ = os.path.join(AQUI, '..')
CAMPERA, CAMPERA2, CORDERO, PANIUELO, BOINA, CUERO, PANTALON, BOTA, BANDA = '5a6440', '454d33', 'e2d4b4', 'b8322c', '23222a', '5c3a22', '34343c', '2a1f1a', '8cc4e4'
F = dict(piel='c98a66', top=CAMPERA, bot=PANTALON, pie=BOTA, pelo='2a1c16', med=P.CUERPOS['tomero']); C = F['med']
def cuerpo():
    m = V.cuerpo(F); H, c, Y = C['hombro'], C['cadera'], C['ancho_h']; q = np.array((.5, 0, C['cab'] + 3.)); B = lambda p, r, k, n=10: m.huevo(q + np.array(p, float), r, 'cabeza', k, 'cabeza', n)
    # la campera: el torso ancho y los faldones hasta medio muslo, que acompañan a las piernas
    m.huevo((.2, 0, H - 3.4), (3.9, 4.5, 4.6), 'pecho', CAMPERA, 'torso', 12); m.huevo((.1, 0, c + 4.), (3.7, 4.1, 3.6), 'lomo', CAMPERA, 'torso', 12)
    def pesa(t, v): l = 'c' if v[1] < 0 else 'l'; w = .55 * t; k = min(1., abs(v[1]) / 2.5); return {'pelvis': 1 - w, 'muslo' + l: w * (.5 + .5 * k), 'muslo' + ('l' if l == 'c' else 'c'): w * (.5 - .5 * k)}
    m.tubo((0, 0, c + 3.4), (-.2, 0, c - 4.4), 3.75, 4.5, 'pelvis', CAMPERA, 'torso', False, 1.08, pesa); m.tubo((-.18, 0, c - 3.6), (-.2, 0, c - 4.8), 4.5, 4.6, 'pelvis', CAMPERA2, 'torso', False, 1.08, lambda t, v: pesa(1., v))
    m.tubo((0, 0, c + 2.2), (0, 0, c + 3.5), 4.05, 4., 'lomo', CUERO, 'torso', False, 1.1); m.caja((4., 0, c + 2.9), (.4, .9, .8), 'lomo', 'c8a24c', 'torso')
    [m.caja((3.5, s * 2.3, H - 5.), (.5, 1.2, 1.1), 'pecho', CAMPERA2, 'torso') for s in (-1, 1)]
    # la cartuchera cruzada, con los cartuchos
    a, b = np.array((3.5, 3.3, H - .8)), np.array((3.9, -3.2, c + 4.6)); m.tubo(a, b, .75, .75, 'pecho', CUERO, 'torso', m=6); m.tubo((-3.4, 3.3, H - .8), (-3.8, -3.2, c + 4.6), .75, .75, 'pecho', CUERO, 'torso', m=6)
    [m.huevo(a + (b - a) * k + (.75, 0, 0), (.45, .5, .85), 'pecho', 'c8443a' if i % 2 else 'd8ac50', 'torso', 5) for i, k in enumerate((.2, .36, .52, .68, .84))]
    # el corderito y el pañuelo
    m.huevo((-.5, 0, H + 1.1), (3.7, 4.3, 1.7), 'pecho', CORDERO, 'torso', 12); [m.huevo((2.6, s * 1.9, H - .7), (1.3, 1.3, 2.), 'pecho', CORDERO, 'torso', 7) for s in (-1, 1)]
    m.tubo((.4, 0, H + 1.6), (.55, 0, H + 3.), 2.7, 2.3, 'pecho', PANIUELO, 'torso', False); m.huevo((3.2, .2, H + .9), (1., 1.5, 1.7), 'pecho', PANIUELO, 'torso', 7)
    for l, s in (('c', -1), ('l', 1)):
        a = np.array((0, s * Y, H)); b = a - (0, 0, C['brazo']); d = b - (0, 0, C['ante']); g = 'brazo' + l
        m.tubo(a + (0, 0, .4), b, 2.35, 2.05, 'brazo' + l, CAMPERA, g); m.huevo(b, (2.05, 2.05, 2.), 'ante' + l, CAMPERA, g, 8); m.tubo(b, d + (0, 0, .8), 2., 1.8, 'ante' + l, CAMPERA, g); m.tubo(d + (0, 0, 1.6), d + (0, 0, .2), 2.05, 2.05, 'ante' + l, CORDERO, g); m.huevo(d - (0, 0, .9), (1.85, 1.6, 1.95), 'mano' + l, CUERO, g, 8)
        if l == 'l': m.tubo(a - (0, 0, 2.2), a - (0, 0, 4.2), 2.55, 2.5, 'brazo' + l, BANDA, g, False); m.tubo(a - (0, 0, 2.9), a - (0, 0, 3.5), 2.62, 2.6, 'brazo' + l, 'f2f0e8', g, False)
        y = s * C['ancho_c']; r, t = C['rodilla'], C['tobillo']; m.tubo((0, y, r - 1.2), (0, y, t - .4), 2.3, 2.1, 'pierna' + l, '6e6248', 'pierna' + l); m.tubo((0, y, r - 1.2), (0, y, r - 2.), 2.45, 2.45, 'pierna' + l, CUERO, 'pierna' + l, False)
    # la boina, caída para un costado
    m.tubo(q + (.1, 0, 2.2), q + (0, 0, 3.2), 3.75, 3.7, 'cabeza', BOINA, 'cabeza', False, .92, m=18); m.huevo(q + (-.5, .8, 4.), (4.7, 4.7, 1.45), 'cabeza', BOINA, 'cabeza', 13); m.huevo(q + (-.7, 1.1, 5.4), (.5, .5, .6), 'cabeza', '3c3a46', 'cabeza', 5)
    # lo que lleva: una matera de cuero y la frazada enrollada
    m.caja((-5., 0, H - 5.), (1.6, 2.9, 3.6), 'pecho', '7a5230', 'torso'); m.tubo((-5., -3.5, H - .6), (-5., 3.5, H - .6), 1.45, 1.45, 'pecho', '8a3a34', 'torso'); [m.tubo((-5., s * 1.9, H - .6), (-5., s * 2.4, H - .6), 1.6, 1.6, 'pecho', CUERO, 'torso', False) for s in (-1, 1)]
    return m
def hace():
    pasa.limpia(); V.COL.clear(); ar = pasa.esqueleto('tomero', list(P.huesos(C, N)[0])); m, f = cuerpo(), G5.fal(); de = lambda l: [V.COL[i] for i in l.M]
    pasa.cuerpo('cuerpo', ar, np.concatenate(m.V), m.F, m.H, de(m)); e = G.escopeta(); pasa.cuerpo('escopeta', ar, np.concatenate(e.V), e.F, e.H, [G.color(q) for q in e.M]); pasa.cuerpo('fal', ar, np.concatenate(f.V), f.F, f.H, de(f))
    for n, (d, fps, rep, arma, g) in G.TOMERO.items():
        if n[0] == 'm' and n != 'muere' or n in ('clava', 'come', 'aguanta'): continue
        k = round(d * fps); poses = [g(i / k * (1 if rep else d)) for i in range(k + 1)]; pasa.anima(ar, n, [G.con_escopeta(C, p) if arma else P.huesos(C, p)[0] for p in poses], k / d)
    pasa.guarda('tomero')
if __name__ == '__main__': hace()
