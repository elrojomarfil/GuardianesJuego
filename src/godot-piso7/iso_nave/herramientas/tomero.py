"""Tomero vestido para la misión rebelde (pedidos de Cris, 31/12/2026): una parca dubon verde oliva, con la capucha caída sobre la espalda, y su sombrero de paja y su mochila roll top de siempre.
De la dubon: acolchada, solapa al frente con cuatro broches de metal, dos bolsillos en diagonal, cintura ajustada, charreteras, coderas ovaladas y puños elásticos. De rebelde: brazalete y cartuchera (el pañuelo no le gustó a Cris).
El cuerpo mide lo mismo que el de siempre, y las armas y las animaciones son las suyas (iso_cap5/herramientas/gente5.py). Se usa en la nieve (iso_nave) y adentro de la nave (iso_nodriza).
    python herramientas/tomero.py     deja modelos/tomero.glb"""
import math, os, sys
AQUI = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(AQUI, '../../iso_cap5/herramientas'))
import numpy as np
import gente5 as G5
import gente as G, vecinos as V, pasa
from mochila import mochila, COLORES
P, N = G.P, G.N; pasa.RAIZ = os.path.join(AQUI, '..')
OLIVA, OLIVA2, OLIVA3, FORRO, METAL, PAJA, CINTA, CUERO, GUANTE, PANTALON, BOTA, BANDA, PELO, PELO2 = '636848', '454a32', '7b8060', '35391f', 'c2c4b4', 'a28148', '4e1116', '5c3a22', '2c2a26', '3e4032', '1e1a18', '8cc4e4', '2a1c16', '3e2a20'
F = dict(piel='c98a66', top=OLIVA, bot=PANTALON, pie=BOTA, pelo=PELO, med=P.CUERPOS['tomero']); C = F['med']
def cuerpo():
    m = V.cuerpo(F); H, c, Y = C['hombro'], C['cadera'], C['ancho_h']; q = np.array((.5, 0, C['cab'] + 3.)); B = lambda p, r, k, n=7: m.huevo(q + np.array(p, float), r, 'cabeza', k, 'cabeza', n)
    # el pelo que asoma, las cejas y el sombrero de siempre (el de herramientas/pelea3d.py)
    [B((.9, s * 2.75, .5), (.8, .5, 1.6), PELO, 5) for s in (-1, 1)]; [B((3.2, s * 1.5, 1.75), (.5, .9, .3), PELO, 5) for s in (-1, 1)]; B((-2., 0, .2), (1.9, 2.7, 2.1), PELO2, 8)
    a = q + (.1, 0, 2.5); m.tubo(a, a + (0, 0, 1.15), 7.7, 7.5, 'cabeza', PAJA, 'cabeza', False, .86, m=28); m.tubo(a + (0, 0, 1.), a + (0, 0, 2.3), 4.5, 4.4, 'cabeza', CINTA, 'cabeza', False, .9, m=22); m.tubo(a + (0, 0, 2.2), a + (0, 0, 5.2), 4.35, 3.9, 'cabeza', PAJA, 'cabeza', False, .9, m=22) # sin tapa redonda, como el de siempre
    # la parca: el cuerpo acolchado, la cintura con su cordón y el faldón hasta la cadera, que acompaña a las piernas
    m.huevo((.2, 0, H - 3.5), (4., 4.7, 4.5), 'pecho', OLIVA, 'torso', 13); m.huevo((.1, 0, c + 4.4), (3.7, 4.1, 3.2), 'lomo', OLIVA, 'torso', 12)
    def pesa(t, v): l = 'c' if v[1] < 0 else 'l'; w = .5 * t; k = min(1., abs(v[1]) / 2.5); return {'pelvis': 1 - w, 'muslo' + l: w * (.5 + .5 * k), 'muslo' + ('l' if l == 'c' else 'c'): w * (.5 - .5 * k)}
    m.tubo((0, 0, c + 2.8), (-.1, 0, c - 2.6), 3.75, 4.5, 'pelvis', OLIVA, 'torso', False, 1.08, pesa); m.tubo((-.1, 0, c - 1.9), (-.1, 0, c - 3.), 4.5, 4.4, 'pelvis', OLIVA2, 'torso', False, 1.08, lambda t, v: pesa(1., v)); m.tubo((0, 0, c + 2.5), (0, 0, c + 3.2), 3.95, 3.95, 'lomo', OLIVA2, 'torso', False, 1.1)
    # la solapa del cierre con los cuatro broches, y los bolsillos en diagonal
    m.caja((4.05, 0, H - 3.4), (.4, .95, 3.2), 'pecho', OLIVA3, 'torso'); m.caja((3.75, 0, c + 4.6), (.4, .95, 1.9), 'lomo', OLIVA3, 'torso'); m.caja((4.25, 0, c + .2), (.35, .95, 2.4), 'pelvis', OLIVA3, 'torso')
    [m.huevo((x, 0, z), (.35, .5, .5), h, METAL, 'torso', 5) for x, z, h in ((4.5, H - 1.4, 'pecho'), (4.5, H - 4.6, 'pecho'), (4.2, c + 4.2, 'lomo'), (4.65, c + .4, 'pelvis'))]; [m.tubo((3.6, s * 2.1, c + 1.9), (3.1, s * 3.6, c - .8), .55, .55, 'pelvis', FORRO, 'torso', m=5) for s in (-1, 1)]
    # la cartuchera cruzada, con los cartuchos
    a, b = np.array((3.7, 3.3, H - .8)), np.array((4., -3.2, c + 4.6)); m.tubo(a, b, .7, .7, 'pecho', CUERO, 'torso', m=6); m.tubo((-3.7, 3.3, H - .8), (-3.9, -3.2, c + 4.6), .7, .7, 'pecho', CUERO, 'torso', m=6)
    [m.huevo(a + (b - a) * k + (.75, 0, 0), (.45, .5, .85), 'pecho', 'c8443a' if i % 2 else 'd8ac50', 'torso', 5) for i, k in enumerate((.2, .36, .52, .68, .84))]
    # la capucha caída: el cuello alto abierto adelante, la bolsa atrás con su boca oscura, y los cordones
    m.huevo((-1., 0, H + 1.2), (3.6, 4.2, 1.9), 'pecho', OLIVA, 'torso', 12); m.huevo((-4.3, 0, H + .9), (3.3, 4.2, 2.7), 'pecho', OLIVA, 'torso', 12); m.huevo((-3.6, 0, H + 3.1), (2.5, 3., 1.), 'pecho', FORRO, 'torso', 9)
    aro = [(-3.6 + 3.1 * math.cos(w), 3.6 * math.sin(w), H + 3. - .5 * math.cos(w)) for w in (math.tau * i / 12 for i in range(13))]; [m.tubo(aro[i], aro[i + 1], .85, .85, 'pecho', OLIVA3, 'torso', m=6) for i in range(12)] # el borde de la capucha, que asoma por arriba de la mochila
    mochila(m, H, COLORES, 'torso', -1., -3., 4., .6)
    [m.huevo((2.3, s * 2.2, H + .4), (1.4, 1.1, 1.7), 'pecho', OLIVA3, 'torso', 7) for s in (-1, 1)]; [m.tubo((3.7, s * 1.5, H - .4), (4.4, s * 1.6, H - 2.8), .25, .25, 'pecho', 'd8d2b4', 'torso', m=4) for s in (-1, 1)]
    m.tubo((.2, 0, H + .9), (.35, 0, H + 2.), 2.75, 2.45, 'pecho', OLIVA2, 'torso', False) # el cuello de la parca, cerrado
    for l, s in (('c', -1), ('l', 1)):
        a = np.array((0, s * Y, H)); b = a - (0, 0, C['brazo']); d = b - (0, 0, C['ante']); g = 'brazo' + l
        m.caja((0, s * (Y - 1.1), H + 1.75), (.75, 1.5, .3), 'pecho', OLIVA3, 'torso'); m.huevo((0, s * (Y - 2.2), H + 2.1), (.35, .35, .3), 'pecho', METAL, 'torso', 4)
        m.huevo(a, (2.5, 2.3, 2.1), 'brazo' + l, OLIVA, g, 9); m.tubo(a, b, 2.4, 2.1, 'brazo' + l, OLIVA, g); m.huevo(b, (2.1, 2.1, 2.), 'ante' + l, OLIVA, g, 8); m.huevo(b + (-.85, 0, 0), (1.55, 1.5, 2.), 'ante' + l, OLIVA2, g, 7)
        m.tubo(b, d + (0, 0, 1.), 2.05, 1.85, 'ante' + l, OLIVA, g); m.tubo(d + (0, 0, 1.4), d + (0, 0, 0), 1.65, 1.55, 'ante' + l, FORRO, g); m.huevo(d - (0, 0, .9), (1.8, 1.55, 1.9), 'mano' + l, GUANTE, g, 8)
        if l == 'l': m.tubo(a - (0, 0, 2.4), a - (0, 0, 4.4), 2.6, 2.5, 'brazo' + l, BANDA, g, False); m.tubo(a - (0, 0, 3.1), a - (0, 0, 3.7), 2.67, 2.6, 'brazo' + l, 'f2f0e8', g, False)
        # los borceguíes y el bolsillo del pantalón
        y = s * C['ancho_c']; r, t = C['rodilla'], C['tobillo']; g = 'pierna' + l; m.tubo((0, y, t + 4.4), (0, y, t - .4), 2.05, 1.95, 'pierna' + l, BOTA, g); m.tubo((0, y, t + 5.2), (0, y, t + 4.), 2.25, 2.25, 'pierna' + l, PANTALON, g, False); m.caja((-.1, y + s * 2.1, r + 2.6), (1.3, .5, 1.5), 'muslo' + l, '34362a', g)
    return m
def hace():
    pasa.limpia(); V.COL.clear(); ar = pasa.esqueleto('tomero', list(P.huesos(C, N)[0])); m, f = cuerpo(), G5.fal(); de = lambda l: [V.COL[i] for i in l.M]
    pasa.cuerpo('cuerpo', ar, np.concatenate(m.V), m.F, m.H, de(m)); e = G.escopeta(); pasa.cuerpo('escopeta', ar, np.concatenate(e.V), e.F, e.H, [G.color(q) for q in e.M]); pasa.cuerpo('fal', ar, np.concatenate(f.V), f.F, f.H, de(f))
    for n, (d, fps, rep, arma, g) in G.TOMERO.items():
        if n[0] == 'm' and n != 'muere' or n in ('clava', 'come', 'aguanta'): continue
        k = round(d * fps); poses = [g(i / k * (1 if rep else d)) for i in range(k + 1)]; pasa.anima(ar, n, [G.con_escopeta(C, p) if arma else P.huesos(C, p)[0] for p in poses], k / d)
    for n, (d, fps, rep, g) in G5.SIGILO.items(): k = round(d * fps); pasa.anima(ar, n, [P.huesos(C, g(i / k * d))[0] for i in range(k + 1)], k / d)
    pasa.guarda('tomero')
if __name__ == '__main__': hace()
