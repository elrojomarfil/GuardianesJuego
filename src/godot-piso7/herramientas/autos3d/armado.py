"""Las piezas que llevan casi todos los autos, puestas sobre la carrocería (taller.py). Los puntos van en metros, como en las fichas."""
import math
import numpy as np
from mathutils import Matrix, Vector
from taller import *


def vidrios(c, lados, frente, atras, cabina, parante=None, marco='negro', bordes=.022):
    """lados: polígonos (x, z). frente y atrás: [(medio ancho abajo, altura), (medio ancho arriba, altura)]."""
    tr = lambda q, r=.05: None if q is None else poligono([(-q[0][0], q[0][1]), (q[0][0], q[0][1]), (q[1][0], q[1][1]), (-q[1][0], q[1][1])], r); F, A = tr(frente), tr(atras); c.abre(lados, F, A, cabina)
    if parante: x, z0, z1 = parante; c.parche('parante', [(x - .035, z0), (x + .035, z0), (x + .035, z1), (x - .035, z1)], 'l', 'negro', .003)
    for i, v in enumerate(lados): c.parche(f'vidrio{i}', v, 'l', 'vidrio', -.006, .06); c.linea(f'burlete{i}', np.r_[v, v[:2]], 'l', bordes, marco, .004)
    for n, P, q in (('parabrisas', F, 'f'), ('luneta', A, 'a')):
        if P is not None: c.parche(n, P, q, 'vidrio', -.006, .06, False); c.linea('marco-' + n, np.r_[P, P[:2]], q, bordes, marco, .004, False)


def interior(c, xa, xb, piso, volante=None, tapizado='tapizado', ancho=.42, alto=1.0):
    """Los asientos (xa los de adelante, xb los de atrás), el tablero y el volante."""
    W = c.ancho(xa)
    for x, h in ((xa, .62), (xb, .56)):
        if x is None: continue
        z = piso + .16
        for s in (-1, 1) if x == xa else (0,):
            y = s * W * .42; w = ancho if s else W * 1.36; caja('asiento', (x + .1, y, z), (.5, w, .16), tapizado, .05, parte=f'asiento{x}{s}'); caja('respaldo', (x - .17, y, z + h * .42), (.13, w, h), tapizado, .05, Matrix.Rotation(-.22, 3, 'Y'), f'respaldo{x}{s}')
            for q in ((0,) if s else (-W * .4, W * .4)): caja('apoya', (x - .27, y + q, z + h * .86), (.09, .25, .17), tapizado, .04, Matrix.Rotation(-.22, 3, 'Y'), f'apoya{x}{s}{q}')
    xt = xa + .92; zt = c.cint(xt) - .03; caja('tablero', (xt, 0, zt - .10), (.34, W * 1.62, .2), 'tablero', .05); xv = xa + .60; a = np.linspace(0, math.tau, 24, False); M = Matrix.Rotation(-.45, 3, 'Y'); P = [np.array(M @ Vector((0, math.cos(t) * .18, math.sin(t) * .18))) + (xv, W * .42, zt + .02) for t in a]; tubo('volante', P, .014, 'negro', 6, cerrado=True); tubo('columna', [(xv, W * .42, zt + .02), (xv + .3, W * .42, zt - .1)], .02, 'negro', 6); caja('retrovisor', (c.f.get('xretro', xa + .38), 0, c.f.get('zretro', 1.27)), (.02, .22, .055), 'negro', .01)


def puertas(c, lineas, manijas=(), mat='hendija', manija='chapa', largo=.17):
    """Las hendijas (cada una, [(x, z, radio)]) y las manijas, por su centro."""
    for i, l in enumerate(lineas): c.linea(f'puerta{i}', redondea(l, 6), 'l', .010, mat)
    for i, (x, z) in enumerate(manijas):
        for g in (1, -1): p = c.apoya([(x, z)], 'l', .018)[0] * (1, g, 1); caja('manija', p, (largo, .024, .028), manija, .010, parte=f'manija{i}{g}')
        c.parche('hueco-manija', poligono([(x - largo * .36, z - .024), (x + largo * .36, z - .024), (x + largo * .3, z + .02), (x - largo * .3, z + .02)], .02), 'l', 'hendija', .002, .02)


def capo(c, P): Q = redondea(P, 6); c.linea('capo', np.r_[Q, Q[::-1][1:] * (1, -1)], 't', .010, espejo=False)
def baul(c, arriba, atras):
    Q = redondea(atras, 6)[:, ::1]; c.linea('baul', np.stack([Q[:, 0], Q[:, 1]], 1), 'a', .010)
    if arriba: c.linea('baul-t', redondea(arriba, 6), 't', .010)


def faro_punta(c, P, ang, giro=None, r=.02, fondo='negro', mat='faro'):
    """La óptica que da la vuelta en la esquina de la trompa: el polígono se ve desde ese ángulo."""
    P = poligono(P, r); c.parche('optica', P, ang, mat, .006, .02); c.linea('borde-optica', np.r_[P, P[:2]], ang, .012, fondo, .007)
    m = np.array(P).mean(0); q = (m - P) * .42 + P; c.parche('lente', q, ang, 'cromo', .009, .02)
    if giro: c.parche('giro', poligono(giro, .01), ang, 'giro', .010, .02)
def corre(d, P): return [(p[0] + d, *p[1:]) for p in P]
def farol(c, P, ang, giro=None, r=.02):
    P = poligono(P, r); c.parche('stop', P, ang, 'stop', .008, .02); c.linea('borde-stop', np.r_[P, P[:2]], ang, .012, 'negro', .009)
    if giro: c.parche('giro-atras', poligono(giro, .01), ang, 'giro', .012, .02)
def ojo_buey(c, y, z, vista, r, mat='faro', aro='cromo'):
    """Un farito redondo, apoyado."""
    a = np.linspace(0, math.tau, 24, False); C = lambda k: [(y + math.cos(t) * k, z + math.sin(t) * k) for t in a]; c.parche('aro-farito', C(r * 1.25), vista, aro, .006, .02); c.parche('farito', C(r), vista, mat, .010, .02)
def patente(c, y, z, vista, w=.40, h=.13):
    p = c.apoya([(y, z)], vista, .012)[0]; caja('patente', p, (.012, w, h), 'patente', .004, parte='patente' + vista); g = 1 if vista == 'f' else -1; caja('chapa-patente', (p[0] + g * .007, y, z), (.004, w * .8, h * .22), 'plastico', 0, parte='numeros' + vista)


def espejo(c, x, z, mat='chapa', sale=.15, t=(.12, .20, .13), base='negro'):
    for g in (1, -1):
        p = c.apoya([(x, z)], 'l', 0)[0] * (1, g, 1); caja('espejo', p + (.0, g * sale, .05), t, mat, .045, Matrix.Rotation(-g * .12, 3, 'Z'), f'espejo{g}'); caja('luna', p + (-t[0] * .5, g * sale, .05), (.008, t[1] * .84, t[2] * .8), 'cromo', .003, Matrix.Rotation(-g * .12, 3, 'Z'), f'luna{g}'); tubo('brazo-espejo', [p, p + (0, g * sale * .8, .025)], .022, base, 6, f'brazo{g}')
def antena(c, x, z, largo, y=0., atras=False): tubo('antena', [(x, y, z), (x + (-.55 if atras else -.2) * largo, y, z + largo * .85)], .005, 'negro', 6); caja('base-antena', (x, y, z + .008), (.06, .035, .022), 'negro', .008)
def limpia(c, x, z, mat='negro', y=(.10, -.48), largo=.55):
    for i, a in enumerate(y): P = c.apoya([(a, z), (a + largo * .5, z + .045), (a + largo * .92, z + .10)], 'f', .022); tubo('limpia', P, .009, mat, 6, f'limpia{i}')
def zocalo(c, z, mat='negro', alto=.05): e0, e1 = c.f['ejes']; R = c.f['R']; c.linea('zocalo', [(e0 + R * 1.2, z), (e1 - R * 1.2, z)], 'l', alto, mat, .003)
def moldura(c, x0, x1, z0, z1, alto=.045, mat='negro', sale=.012, cortes=()):
    P = [(x0, z0), (x1, z1)]; c.linea('moldura', P, 'l', alto, mat, sale)
def ruedas(c, tipo, ancho=.19, mete=.012, barro=False):
    R = c.f['R']
    for e in c.f['ejes']:
        y = c.costado(e, R * 1.9, 0) - mete
        for g in (1, -1): rueda(e, y, R, tipo, g, ancho, barro)


def faro_redondo(c, y, z, r, x, hondo=.12, mat='faro', aro='cromo'):
    """Un faro redondo de los de antes: el tubo, el aro de cromo y el vidrio abombado. x: hasta dónde llega."""
    a = np.linspace(0, math.tau, 24, False)
    for g in (1, -1): tubo('cuenco', [(x - hondo, g * y, z), (x - .01, g * y, z)], r * 1.08, 'chapa', 24, f'cuenco{y}{g}'); tubo('aro-faro', [(x, g * y + math.cos(t) * r, z + math.sin(t) * r) for t in a], r * .13, aro, 6, f'aro{y}{g}', True); bola('vidrio-faro', (x - .012, g * y, z), (r * .3, r * .95, r * .95), mat, f'faro{y}{g}')
def unas(c, z, alto, mat='negro', y=(.32,), atras=False, sale=.075, w=.05):
    """Los topes verticales del paragolpes."""
    for q in y:
        for g in (1, -1): p = c.apoya([(g * q, z)], 'a' if atras else 'f', sale)[0]; caja('tope', p, (.06, w, alto), mat, .022, parte=f'tope{q}{g}{atras}')
def rejilla(c, P, vista, n, mat='plastico', fondo='negro', r=.012, grueso=.008, marco=None, vertical=0):
    """Una parrilla: el fondo negro y sus barras, siguiendo el alto del polígono."""
    P = poligono(P, r); c.parche('parrilla', P, vista, fondo, .004, espejo=False); lo, hi = P.min(0), P.max(0)
    for z in np.linspace(lo[1], hi[1], n + 2)[1:-1]:
        x = [a for a in np.linspace(lo[0], hi[0], 90) if adentro(P, a, z)]
        if len(x) > 2: c.linea('barra', [(x[0] + .01, z), (x[-1] - .01, z)], vista, grueso, mat, .009, False)
    for a in np.linspace(lo[0], hi[0], vertical + 2)[1:-1]: c.linea('barra-v', [(a, lo[1] + .01), (a, hi[1] - .01)], vista, grueso, mat, .010, False)
    if marco: c.linea('marco-parrilla', np.r_[P, P[:2]], vista, .018, marco, .012, False)
def portaequipaje(c, x0, x1, w, z, mat='negro', carga=False, alto=.09):
    for g in (1, -1):
        [tubo('larguero', [(x0, g * w, z + a), (x1, g * w, z + a)], .013, mat, 6, f'larguero{g}{a}') for a in (0, alto)]
        for x in (x0 + .22, x1 - .22): y = c.apoya([(x, g * (w + .03))], 't', 0)[0]; tubo('pata-porta', [y, (x, g * w, z)], .022, mat, 6, f'pata{x:.1f}{g}')
        for x in np.linspace(x0, x1, 5): tubo('parante-porta', [(x, g * w, z), (x, g * w, z + alto)], .010, mat, 5, f'larguero{g}0')
    for x in (x0, x1): [tubo('travesano', [(x, -w, z + a), (x, w, z + a)], .013, mat, 6, f'travesano{x:.1f}{a}') for a in (0, alto)]
    for x in np.linspace(x0, x1, 9)[1:-1]: tubo('varilla', [(x, -w, z), (x, w, z)], .008, mat, 5, f'varilla{x:.1f}')
    if carga:
        material('carton', (176, 128, 82), 0, .9); material('carton2', (150, 104, 66), 0, .9); material('valija', (56, 58, 68), 0, .6); material('cinta', (214, 180, 130), 0, .8); material('cuero', (134, 70, 44), 0, .6)
        for i, (x, y, t, m) in enumerate(((x1 - .22, .22, (.36, .42, .30), 'carton'), (x1 - .22, -.24, (.36, .40, .26), 'carton2'), (x1 - .62, .20, (.34, .44, .24), 'carton'), (x1 - .60, -.24, (.34, .40, .10), 'cuero'), (x0 + .33, .02, (.52, .72, .17), 'valija'))):
            caja('bulto', (x, y, z + .015 + t[2] / 2), t, m, .02, parte=f'bulto{i}'); m[:6] == 'carton' and caja('cinta', (x, y, z + .017 + t[2] / 2), (.05, t[1] + .004, t[2] + .004), 'cinta', 0, parte=f'cinta{i}')
        [tubo('soga', [(x, -.42, z + .02), (x, -.38, z + .3), (x, .38, z + .33), (x, .42, z + .02)], .007, 'cinta', 4, f'soga{x:.1f}') for x in (x1 - .42,)]; tubo('manija-valija', [(x0 + .07, -.08, z + .1), (x0 + .03, -.06, z + .1), (x0 + .03, .10, z + .1), (x0 + .07, .12, z + .1)], .010, 'negro', 5)
def aleron(c, x=.34, sale=.03, w=.50, gordo=.035):
    """El alerón de los hatch: sale del borde del techo y sigue su curva."""
    Y = np.linspace(-w, w, 15); A = c.apoya([(x, y) for y in Y], 't', .004); B = A + np.array((-(x + sale - .06), 0, -.012)); B[:, 0] += np.abs(Y / w) ** 3 * .05; Q = np.stack([A, B, B - (0, 0, gordo), A - (0, 0, gordo * 1.6)], 1); objeto('aleron', Q.reshape(-1, 3), reja(Q, True) + [(0, 1, 2, 3), (56, 57, 58, 59)], 'chapa', False, 'aleron')
