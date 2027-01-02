"""El Hospital Central por dentro: la guardia, el pasillo, la farmacia, internación, el subsuelo, la morgue y la farmacia de abajo. Lo mismo que el publicado y en el mismo orden, puesto en planta.
Metros, ejes de Godot (x este, y arriba, z sur). Arriba, la planta baja; más al sur, el subsuelo: se pasa de una a otro con un fundido.
Deja modelos/hospital.glb, arte/hosp-capas.png, arte/hosp-planta.png y datos/hospital.json.    python herramientas/hospital.py"""
import json
import numpy as np
from PIL import Image
from scipy import ndimage
from dentro import *
from dentro import _base, _prende
import dentro_arte as arte

ALTO, G = 2.5, .16; TX, TZ = 50, 32
CUARTOS = {'guardia': (0, 5, 14, 13), 'pasillo': (14, 7.4, 46, 11), 'farmacia': (28, 1.6, 34, 7.4), 'internacion': (17, 11, 26, 15), 'esc1': (43, 3, 45.6, 7.4), 'esc2': (.6, 16.6, 3.2, 21), 'sub': (0, 21, 26, 24.4), 'morgue': (26, 17.4, 43, 31), 'farmacia2': (43, 20, 49, 26)}
PISO = {'guardia': 'baldosa', 'pasillo': 'baldosa', 'farmacia': 'baldosa', 'internacion': 'baldosa', 'esc1': None, 'esc2': None, 'sub': 'cementopiso', 'morgue': 'baldosamorgue', 'farmacia2': 'baldosa'}
PARED = {'esc1': 'muro', 'esc2': 'murosub', 'sub': 'murosub', 'morgue': 'muromorgue', '': 'murosub'}
# eje, línea, desde, hasta, de un lado (norte u oeste), del otro, aberturas: p puerta (desde, hasta, nombre, variante, bisagra al final, para dónde abre), v ventana, a paso libre
PAREDES = [
    ('h', 5, 0, 14, '', 'guardia', [('v', 9.6, 11.4)]), ('v', 0, 5, 13, '', 'guardia', [('v', 7.2, 9.6)]), ('h', 13, 0, 14, 'guardia', '', [('p', 4.0, 4.95, 'salida1', 4, 0, 1), ('p', 4.95, 5.9, 'salida2', 4, 1, 1)]), ('v', 14, 5, 7.4, 'guardia', '', []), ('v', 14, 7.4, 11, 'guardia', 'pasillo', [('a', 7.9, 10.5)]), ('v', 14, 11, 13, 'guardia', '', []),
    ('h', 7.4, 14, 28, '', 'pasillo', [('v', 18.6, 20.8)]), ('h', 7.4, 28, 34, 'farmacia', 'pasillo', [('p', 30.2, 31.15, 'farmacia', 1, 0, -1)]), ('h', 7.4, 34, 43, '', 'pasillo', [('v', 39.2, 41.4)]), ('h', 7.4, 43, 45.6, 'esc1', 'pasillo', [('a', 43.6, 45.0)]), ('h', 7.4, 45.6, 46, '', 'pasillo', []),
    ('h', 11, 14, 17, 'pasillo', '', []), ('h', 11, 17, 26, 'pasillo', 'internacion', [('a', 20.2, 22.8)]), ('h', 11, 26, 46, 'pasillo', '', []), ('v', 46, 7.4, 11, 'pasillo', '', []),
    ('h', 1.6, 28, 34, '', 'farmacia', [('v', 32.0, 33.4)]), ('v', 28, 1.6, 7.4, '', 'farmacia', []), ('v', 34, 1.6, 7.4, 'farmacia', '', []),
    ('v', 17, 11, 15, '', 'internacion', []), ('v', 26, 11, 15, 'internacion', '', []), ('h', 15, 17, 26, 'internacion', '', []),
    ('h', 3, 43, 45.6, '', 'esc1', []), ('v', 43, 3, 7.4, '', 'esc1', []), ('v', 45.6, 3, 7.4, 'esc1', '', []),
    ('h', 16.6, .6, 3.2, '', 'esc2', []), ('v', .6, 16.6, 21, '', 'esc2', []), ('v', 3.2, 16.6, 21, 'esc2', '', []),
    ('h', 21, 0, .6, '', 'sub', []), ('h', 21, .6, 3.2, 'esc2', 'sub', [('a', 1.2, 2.6)]), ('h', 21, 3.2, 26, '', 'sub', []), ('v', 0, 21, 24.4, '', 'sub', []), ('h', 24.4, 0, 26, 'sub', '', []),
    ('v', 26, 17.4, 21, '', 'morgue', []), ('v', 26, 21, 24.4, 'sub', 'morgue', [('p', 21.75, 22.7, 'morgue1', 3, 0, 1), ('p', 22.7, 23.65, 'morgue2', 3, 1, 1)]), ('v', 26, 24.4, 31, '', 'morgue', []),
    ('h', 17.4, 26, 43, '', 'morgue', []), ('h', 31, 26, 43, 'morgue', '', []), ('v', 43, 17.4, 20, 'morgue', '', []), ('v', 43, 20, 26, 'morgue', 'farmacia2', [('p', 22.4, 23.35, 'farmacia2', 1, 0, 1)]), ('v', 43, 26, 31, 'morgue', '', []),
    ('h', 20, 43, 49, '', 'farmacia2', []), ('v', 49, 20, 26, 'farmacia2', '', []), ('h', 26, 43, 49, 'farmacia2', '', [])]
CAJONES = []; MUROS, PUERTAS, VENTANAS, TAPA, LADRILLO = [], [], [], '1e2226', '34363a'
solido = []
COLH = ('4c5854', '3e4c58', '4a463c', '4c5454', '46503e')
def tramo(eje, l, a, b, y0, y1, ta, tb, tapa=TAPA):
    g = G / 2; P = (lambda u, w: (u, w)) if eje == 'h' else (lambda u, w: (w, u))
    def q(u0, w0, u1, w1, m): (x0, z0), (x1, z1) = P(u0, w0), P(u1, w1); cara([(x0, y0, z0), (x1, y0, z1), (x1, y1, z1), (x0, y1, z0)], m, desde=(0, 0, 0))
    if eje == 'h': q(a, l + g, b, l + g, tb); q(b, l - g, a, l - g, ta); q(b, l + g, b, l - g, LADRILLO); q(a, l - g, a, l + g, LADRILLO)
    else: q(b, l + g, a, l + g, tb); q(a, l - g, b, l - g, ta); q(b, l - g, b, l + g, LADRILLO); q(a, l + g, a, l - g, LADRILLO)
    x0, z0 = P(a, l - g); x1, z1 = P(b, l + g); cara([(x0, y1, z1), (x1, y1, z1), (x1, y1, z0), (x0, y1, z0)], tapa)
    if y0 > .1: cara([(x0, y0, z0), (x1, y0, z0), (x1, y0, z1), (x0, y0, z1)], TAPA)
def paredes():
    for i, (eje, l, a, b, ca, cb, ab) in enumerate(PAREDES):
        n = f'm{i}'; en(n); _base[0] = 0.; ta, tb = PARED.get(ca, 'muro'), PARED.get(cb, 'muro'); e = .08 if eje == 'h' else 0; u = a - e; MUROS.append({'id': n, 'eje': eje, 'l': l, 'a': a, 'b': b, 'de': [ca, cb]}); P = (lambda s, w: (s, w)) if eje == 'h' else (lambda s, w: (w, s))
        S = lambda s0, s1: s1 > s0 + .001 and solido.append((*P(s0, l - G / 2), *P(s1, l + G / 2)))
        for q in sorted(ab, key=lambda q: q[1]):
            _base[0] = 0.
            if q[1] > u + .01: tramo(eje, l, u, q[1], 0, ALTO, ta, tb); S(u, q[1])
            u = q[2]; marco = '5c6866'
            if q[0] == 'p':
                _base[0] = 2.12; tramo(eje, l, q[1], q[2], 2.12, ALTO, ta, tb); PUERTAS.append({'id': q[3], 'muro': n, 'eje': eje, 'l': l, 'a': q[1], 'b': q[2], 'fin': q[5], 'abre': q[6]}); hoja(q[3], q[2] - q[1], q[4]); en(n)
            if q[0] in 'pa':
                _base[0] = 0.; hasta = 2.2 if q[0] == 'p' else ALTO
                for s in (q[1] - .04, q[2] + .04):
                    if q[0] == 'p' and q[3][-1] in '12' and q[3] != 'farmacia2' and (s > q[2]) == (q[3][-1] == '1'): continue # las de dos hojas, sin marco al medio
                    x, z = P(s, l); w, f = (.1, G + .05) if eje == 'h' else (G + .05, .1); caja(x, 0, z, w, hasta, f, marco)
                _base[0] = 2.12
                if q[0] == 'p': x, z = P((q[1] + q[2]) / 2, l); w, f = (q[2] - q[1] + .1, G + .05) if eje == 'h' else (G + .05, q[2] - q[1] + .1); caja(x, 2.12, z, w, .1, f, marco)
            if q[0] == 'v':
                s0, s1 = q[1], q[2]; S(s0, s1); _base[0] = 0.; tramo(eje, l, s0, s1, 0, .9, ta, tb, 'a8aca4'); _base[0] = 2.15; tramo(eje, l, s0, s1, 2.15, ALTO, ta, tb); _base[0] = .9; marco = '8c9894'; VENTANAS.append({'eje': eje, 'l': l, 'a': s0, 'b': s1, 'y0': .9, 'y1': 2.15, 'cuarto': cb, 'muro': n})
                for s in (s0 + .03, s1 - .03, (s0 + s1) / 2): x, z = P(s, l + .02); w, f = (.06, .1) if eje == 'h' else (.1, .06); caja(x, .9, z, w, 1.25, f, marco)
                for y in (.9, 1.55, 2.09): x, z = P((s0 + s1) / 2, l + .02); w, f = (s1 - s0, .08) if eje == 'h' else (.08, s1 - s0); caja(x, y, z, w, .06 if y != 1.55 else .04, f, marco)
                with prende(.4):
                    w = l - .03
                    if eje == 'h': cara([(s0, .9, w), (s1, .9, w), (s1, 2.15, w), (s0, 2.15, w)], 'noche', desde=(0, -1.6, 0))
                    else: cara([(w, .9, s1), (w, .9, s0), (w, 2.15, s0), (w, 2.15, s1)], 'noche', desde=(0, -1.6, 0))
        _base[0] = 0.
        if b + e > u: tramo(eje, l, u, b + e, 0, ALTO, ta, tb); S(u, b + e)
def uvp(v): x0 = v * 25; return [(x0 / 128, 1 - 55 / 128), ((x0 + 24) / 128, 1 - 55 / 128), ((x0 + 24) / 128, 1), (x0 / 128, 1)]
def hoja(n, w, var):
    en(f'p_{n}'); _base[0] = 0.; h, f = 2.08, .025; uv = uvp(var); c = COLH[var]; cara([(0, 0, f), (w, 0, f), (w, h, f), (0, h, f)], 'puerta', uv); cara([(w, 0, -f), (0, 0, -f), (0, h, -f), (w, h, -f)], 'puerta', [uv[1], uv[0], uv[3], uv[2]])
    cara([(w, 0, f), (w, 0, -f), (w, h, -f), (w, h, f)], c); cara([(0, 0, -f), (0, 0, f), (0, h, f), (0, h, -f)], c); cara([(0, h, f), (w, h, f), (w, h, -f), (0, h, -f)], c); [caja(w - .1, 1.0, s * .05, .04, .16, .05, 'd0d0c4') for s in (-1, 1)]
def pisos():
    en('suelo'); _base[0] = 0.
    for n, (x0, z0, x1, z1) in CUARTOS.items():
        if PISO[n]: cara([(x0, 0, z1), (x1, 0, z1), (x1, 0, z0), (x0, 0, z0)], PISO[n])
    # las escaleras: la de arriba baja hacia el fondo y la de abajo sube
    cara([(43, 0, 7.4), (45.6, 0, 7.4), (45.6, 0, 6.5), (43, 0, 6.5)], 'baldosa'); [caja(44.3, -.19 * (i + 1) - .5, 6.36 - i * .28, 2.6, .5, .28, '7a7c74', tapa='9a9a90') for i in range(12)]; choca(44.3, 4.8, 2.6, 3.2, .3); caja(43.12, 0, 4.9, .06, .9, 3.0, '6a3a34'); caja(45.48, 0, 4.9, .06, .9, 3.0, '6a3a34')
    cara([(.6, 0, 21), (3.2, 0, 21), (3.2, 0, 20.1), (.6, 0, 20.1)], 'cementopiso'); [caja(1.9, 0, 19.96 - i * .28, 2.6, .19 * (i + 1), .28, '5e605a', tapa='7e7e76') for i in range(12)]; choca(1.9, 18.4, 2.6, 3.3, 2.0)

# ---------- lo que cuelga: baja con su pared ----------
def muro_de(eje, l, s): return next(i for i, q in enumerate(PAREDES) if q[0] == eje and q[1] == l and q[2] <= s <= q[3])
def cuelga(x0, x1, y0, y1, l, mat, eje='h', f=.03, prendida=0.):
    en(f'm{muro_de(eje, l, (x0 + x1) / 2)}_cosas'); _base[0] = y0; p = l + G / 2
    with prende(prendida):
        if eje == 'h': caja((x0 + x1) / 2, y0, p + f / 2, x1 - x0, y1 - y0, f, '3a4042', frente=mat, lados='tfdip')
        else:
            with con(p + f / 2, (x0 + x1) / 2, 90): caja(0, y0, 0, x1 - x0, y1 - y0, f, '3a4042', frente=mat, lados='tfdip')
    en('fijo'); _base[0] = 0.
def chapa(s, x, l, eje='h', y=2.16, luz=.35): w = COSAS['ch_' + s][2] / 26 * .92; cuelga(x - w / 2, x + w / 2, y, y + .3, l, '@ch_' + s, eje, .04, luz)
def falsa(x, l, var, s=None, dos=False):
    """Una puerta que no se abre: pintada en la pared, con su marco."""
    en(f'm{muro_de("h", l, x)}_cosas'); _base[0] = 0.; z = l + G / 2; u = uvp(var)
    for d in ((-.46, .46) if dos else (0,)): q = [u[1], u[0], u[3], u[2]] if d > 0 else u; cara([(x + d - .46, 0, z + .025), (x + d + .46, 0, z + .025), (x + d + .46, 2.08, z + .025), (x + d - .46, 2.08, z + .025)], 'puerta', q)
    m = .97 if dos else .5; [caja(x + a * m, 0, z, .08, 2.16, .08, '4a5452') for a in (-1, 1)]; _base[0] = 2.08; caja(x, 2.08, z, 2 * m + .08, .08, .08, '4a5452'); en('fijo')
    if s: chapa(s, x, l)
def canio(x0, x1, l, y, g, k):
    a = x0
    while a < x1: b = min(x1, a + 3); en(f'm{muro_de("h", l, (a + b) / 2)}_cosas'); _base[0] = y - g; z = l + G / 2 + g + .02; tubo((a, y, z), (b, y, z), g, g, k, 7); tubo((a + 1, y, z), (a + 1.06, y, z), g * 1.35, g * 1.35, '50504c', 7); a = b
    en('fijo'); _base[0] = 0.

# ---------- muebles ----------
AC, HI = 'a8acb0', '4a4e54'
def pata4(w, f, h, c, g=.04): [caja(sx * (w / 2 - g), 0, sz * (f / 2 - g), g, h, g, c, lados='fdbi') for sx in (-1, 1) for sz in (-1, 1)]
def camilla(x, z, giro=0, sucia=False, vacia=True):
    with con(x, z, giro):
        for sx in (-.8, .8):
            for sz in (-.26, .26): tubo((sx, .1, sz), (sx, .68, sz), .02, .02, HI, 4, tapas=False); bola((sx, .07, sz), .07, '222226', 3, 5)
        caja(0, .3, 0, 1.6, .03, .04, HI); caja(0, .66, 0, 1.9, .05, .64, HI); s = 'sabanasucia' if sucia else 'sabana'; caja(0, .71, 0, 1.86, .1, .6, s); caja(-.68, .81, 0, .36, .08, .46, 'd6dad4')
        for s2 in (-.95,): caja(s2, .7, 0, .03, .36, .6, HI)
        choca(0, 0, 1.9, .66, .8)
def cama_int(x, z, giro=0, sucia=False, deshecha=False):
    with con(x, z, giro):
        caja(0, .28, 0, .95, .12, 1.95, AC); [caja(a, 0, b, .06, .4, .06, HI) for a in (-.42, .42) for b in (-.9, .9)]; caja(0, .4, 0, .9, .16, 1.9, 'sabanasucia' if sucia else 'sabana'); caja(0, .2, -.98, .96, .8, .05, 'b4b8b0'); caja(0, .2, .98, .96, .45, .05, 'b4b8b0'); caja(0, .56, -.7, .6, .1, .36, 'd6dad4')
        if deshecha: caja(.2, .55, .3, .8, .09, .8, '8aa4a4', 18); caja(.52, .1, .5, .2, .45, .5, '8aa4a4', -6)
        else: caja(0, .55, .32, .94, .05, 1.2, '8aa4a4')
        choca(0, 0, .95, 1.98, .6)
def biombo(x, z, giro=0, n=3):
    with con(x, z, giro):
        for i in range(n): d = (i - (n - 1) / 2) * .62; g = 14 if i % 2 else -14; caja(d, .22, 0, .6, 1.4, .025, 'a4beb6', g); caja(d, 1.62, 0, .62, .03, .04, HI, g); [caja(d + a * .3, 0, -a * .3 * math.sin(math.radians(g)), .03, 1.65, .03, HI) for a in (-1, 1)]
        choca(0, 0, n * .62, .2, 1.65)
def pie_suero(x, z): tubo((x, .05, z), (x, 1.85, z), .018, .018, AC, 5); [caja(x, .03, z, .5, .03, .04, HI, g) for g in (0, 60, 120)]; caja(x, 1.82, z, .34, .025, .025, AC); caja(x + .13, 1.45, z, .15, .32, .05, 'c0d4d4')
def silla(x, z, giro, k='aa6832'):
    with con(x, z, giro): pata4(.42, .42, .42, HI, .03); caja(0, .42, 0, .45, .05, .44, k); caja(0, .52, -.2, .44, .36, .04, k); choca(0, 0, .44, .44, .5)
def ruedas(x, z, giro=0, choque=True, tirada=False):
    with con(x, z, giro):
        q = '4c6896'; caja(0, .46, 0, .46, .05, .46, q); caja(0, .5, -.24, .46, .5, .04, q); [caja(a * .26, .68, -.02, .04, .04, .42, '222226') for a in (-1, 1)]
        for a in (-1, 1): [tubo((a * .3 - .015, .3, -.06), (a * .3 + .015, .3, -.06), r, r, k, 14, h) for r, k, h in ((.3, '50565e', '9aa0a8'),)]; bola((a * .22, .09, .34), .08, '24262a', 3, 6); caja(a * .2, .12, .44, .16, .03, .2, HI)
        [caja(a * .2, .98, -.32, .04, .04, .16, '222226') for a in (-1, 1)]
        if choque: choca(0, 0, .6, .7, .8)
def armario(x, z, giro=0, w=1.0, cruz=True, k='b0b4b0'):
    with con(x, z, giro): caja(0, 0, 0, w, 1.75, .45, k, frente='@armario' if cruz else k); None if cruz else [caja(0, 1.5 - i * .1, .23, w * .7, .03, .01, '7c807c') for i in range(3)] + [caja(0, .05, .228, .015, 1.65, .01, '6c706c')]; choca(0, 0, w, .45, 1.75)
def cajas(x, z, s=0):
    q = np.random.default_rng(s + int(x * 10)); [caja(x + a, h0, z + b, w, h, .42, 'b08658', q.uniform(-15, 15), tapa='c0986a') for a, b, h0, w, h in ((-.25, 0, 0, .5, .4), (.32, .08, 0, .46, .34), (-.1, .02, .4, .42, .3))]; choca(x, z, 1.05, .5, .7)
def farol(x, y, z):
    caja(x, y, z, .16, .03, .16, HI); 
    with prende(.9): tubo((x, y + .03, z), (x, y + .2, z), .055, .055, 'ffd078', 7)
    caja(x, y + .2, z, .13, .03, .13, HI); tubo((x, y + .23, z), (x, y + .29, z), .02, .02, HI, 4)
def pie_farol(x, z): caja(x, 0, z, .36, .5, .36, '6a5a44', tapa='8a7656'); farol(x, .5, z); choca(x, z, .36, .36, .5)
def papeles(x0, z0, x1, z1, n, s=1):
    q = np.random.default_rng(s); [caja(q.uniform(x0, x1), 0, q.uniform(z0, z1), .21, .012, .29, ('d0ccba', 'b8b4a4', 'c4c0ae')[i % 3], q.uniform(0, 180), lados='t') for i in range(n)]
def arrastre(P, ancho=.34, s=3, k=('5a1c18', '6a221c', '481612')):
    """Lo que dejó algo arrastrado: tiras finas a lo largo del camino."""
    q = np.random.default_rng(s); P = [np.array(p, float) for p in P]; h = .013
    for a, b in zip(P, P[1:]):
        d = b - a; l = np.linalg.norm(d); d /= l; n = np.array((-d[1], d[0])); u = 0.
        while u < l:
            v = min(l, u + q.uniform(.25, .7))
            for c in (-1, 0, 1):
                if q.random() < .8: o = c * ancho * .4 + q.uniform(-.05, .05); w = q.uniform(.03, .1); A, B_ = a + d * u, a + d * v; h += .00002; cara([(A[0] + n[0] * (o - w), h, A[1] + n[1] * (o - w)), (A[0] + n[0] * (o + w), h, A[1] + n[1] * (o + w)), (B_[0] + n[0] * (o + w * .8), h, B_[1] + n[1] * (o + w * .8)), (B_[0] + n[0] * (o - w * .8), h, B_[1] + n[1] * (o - w * .8))], k[int(q.integers(3))])
            u = v
def arriba():
    en('fijo'); _base[0] = 0.
    # la guardia
    x = 6.2; caja(7.6, 0, 7.4, 3.8, 1.02, .5, '966f48', tapa='bcb8aa'); [caja(5.8 + i * .45, .06, 7.66, .02, .9, .01, '6e5034') for i in range(9)]; choca(7.6, 7.4, 3.8, .5, 1.0); caja(6.5, 1.02, 7.35, .42, .36, .1, '363a3e', -14); caja(8.4, 1.02, 7.4, .3, .05, .22, 'd6d2c4', 10); caja(9.0, 1.02, 7.35, .22, .14, .2, 'beba b0'.replace(' ', '')); farol(7.6, 1.02, 7.5); silla(7.2, 6.6, 180, '2c3a5a')
    caja(7.4, 0, 5.32, 3.0, 1.1, .4, '8c928c', frente='@fichero'); choca(7.4, 5.32, 3.0, .4, 1.1); chapa('INFORMES', 7.4, 5, y=1.7); cuelga(4.9, 5.45, 1.5, 2.05, 5, '@reloj'); falsa(12.7, 5, 0, 'CONSULTORIO')
    [silla(.55, 10.2 + i * .56, 90) for i in range(4)]; [silla(3.9 + i * .56, 9.6, 180) for i in range(4)]; [silla(3.9 + i * .56, 10.15, 0) for i in range(4)]
    camilla(2.2, 5.62, 0, True); pie_suero(1.0, 5.9); biombo(3.5, 6.3, 90, 2); camilla(12.9, 12.2, 0); camilla(10.4, 12.3, 0, True); pie_suero(11.6, 12.3); cajas(.7, 5.75); armario(13.0 - 3.6 + .0, 5.32 + 40, 0) if 0 else None
    cuelga(2.6, 3.3, 1.2, 2.1, 5, '@afiche1'); cuelga(6.0, 6.7, 1.2, 2.1, 0, '@afiche2', 'v'); cuelga(11.0, 11.7, 1.2, 2.1, 0, '@afiche3', 'v'); papeles(1, 8, 13, 12.6, 22); arrastre([(5.0, 12.7), (5.6, 11.2), (9.6, 10.9), (10.2, 11.9)], .3, 5)
    en('m2_cosas'); _base[0] = 2.2; caja(4.95, 2.2, 12.9, 1.9, .26, .04, '28563a'); en('fijo'); _base[0] = 0.
    # el pasillo
    armario(23.6, 7.72); armario(24.8, 7.72, 0, .8, False, '78888c'); falsa(16.2, 7.4, 0); falsa(26.6, 7.4, 0, 'RAYOS X'); falsa(36.6, 7.4, 0, None, True); chapa('FARMACIA', 30.7, 7.4); chapa('SUBSUELO', 44.3, 7.4)
    camilla(22.2, 7.86, 0, True); pie_suero(21.0, 7.85); camilla(27.4, 10.5, 0); camilla(38.2, 10.45, 180, True); pie_suero(39.5, 10.6); [silla(32.6 + i * .56, 7.8, 0, '3c6082') for i in range(2)]; [silla(34.1 + i * .56, 10.65, 180, '3c6082') for i in range(3)]; biombo(35.6, 8.6, 70, 2) if 0 else None
    pie_farol(18.0, 7.75); pie_farol(29.4, 7.75); pie_farol(42.6, 7.75); cajas(45.3, 10.5); cajas(15.2, 10.6, 3); armario(41.0, 10.72, 180, .9, False, '96927f')
    cuelga(17.0, 17.7, 1.2, 2.1, 7.4, '@afiche2'); cuelga(28.3, 29.0, 1.2, 2.1, 7.4, '@afiche3'); cuelga(35.0, 35.7, 1.2, 2.1, 7.4, '@afiche1'); en(f'm{muro_de("h", 7.4, 42.2)}_cosas'); _base[0] = .9; caja(42.1, 1.0, 7.52, .4, .7, .1, '963c32', frente='343c42'); en('fijo'); _base[0] = 0.; papeles(14.5, 7.9, 45, 10.7, 46, 4); arrastre([(37.6, 9.9), (40.6, 9.4), (43.4, 8.6), (44.2, 7.0)], .3, 8)
    canio(14, 46, 7.4, 2.36, .05, '787a74')
    # internación: las camas vacías
    for i, (d, s) in enumerate(((0, 1), (1, 0), (0, 0))): cama_int(18.2 + i * 2.6, 13.9, 180, bool(s), bool(d)) if i != 1 else None
    cama_int(18.0, 12.2, 90, False, True); cama_int(18.0, 14.0, 90, True, False); cama_int(25.0, 12.2, -90, False, False); cama_int(25.0, 14.0, -90, False, True); biombo(18.0, 13.1, 0, 3); biombo(25.0, 13.1, 0, 3); pie_suero(19.2, 11.6); pie_suero(23.7, 14.6); caja(21.5, 0, 14.6, .5, .8, .4, 'b0b4b0'); choca(21.5, 14.6, .5, .4, .8); caja(21.4, .8, 14.6, .2, .1, .14, 'c0d4d4'); chapa('INTERNACIÓN', 13.1, 17, 'v', 1.7) if 0 else None; papeles(18, 11.4, 25, 14.6, 12, 9)
    # la farmacia
    [(caja(28.75 + i * 1.55, 0, 1.92, 1.5, 1.8, .4, '80847f', frente='@estantevacio')) for i in range(2)]; choca(29.5, 1.92, 3.1, .4, 1.8); en('fijo')
    with con(28.32, 3.7, 90): caja(0, 0, 0, 1.6, 1.8, .4, '80847f', frente='@estantevacio'); choca(0, 0, 1.6, .4, 1.8)
    caja(30.6, 0, 4.4, 3.7, 1.02, .55, 'b0865a', tapa='cecc be'.replace(' ', '')); [caja(28.9 + i * .5, .06, 4.69, .02, .9, .01, '80603c') for i in range(8)]; choca(30.6, 4.4, 3.7, .55, 1.0); farol(31.9, 1.02, 4.35)
    caja(33.5, 0, 2.3, .8, 1.7, .6, 'ced0c8', frente='@heladera'); choca(33.5, 2.3, .8, .6, 1.7); chapa('FARMACIA', 30.0, 1.6, y=1.95); silla(33.4, 5.6, -90, '3c6082'); silla(33.4, 6.2, -90, '3c6082'); cajas(28.7, 6.9, 5); papeles(28.6, 5, 33.4, 7, 8, 12); cuelga(5.2, 5.9, 1.2, 2.1, 28, '@afiche2', 'v')
    en('c_vacia'); caja(29.6, 1.02, 4.4, .42, .26, .3, 'd0d2ca', 8, frente='3c78aa', lados='fbdi'); en('c_recetas'); [caja(30.7 + .05 * i, 1.02 + .006 * i, 4.42, .22, .008, .29, ('e8e4d4', 'dee2e2', 'ece2c4')[i], 9 * i - 6) for i in range(3)]
    en('c_suero'); [caja(28.5 + .02 * (i % 2), .62 + .0 * i, 3.25 + i * .15, .1, .26, .12, 'b2ccce') for i in range(6)]
    en('c_vendas'); [tubo((29.9 + i * .16, 1.8, 1.98), (29.9 + i * .16, 1.9, 1.98), .07, .07, 'ece6d6', 8) for i in range(4)]; tubo((30.6, 1.8, 1.98), (30.6, 2.02, 1.98), .06, .06, 'b2ccce', 7, '3c78aa')
    en('silla'); ruedas(0, 0, 90, False); en('fijo')
def abajo():
    en('fijo'); _base[0] = 0.
    falsa(6.4, 21, 2, 'LAVADERO'); falsa(12.4, 21, 2, 'CALDERAS'); falsa(18.0, 21, 2); chapa('PLANTA BAJA', 1.9, 21); chapa('MORGUE', 20.6, 26, 'v') if 0 else None
    for y, g, k in ((2.3, .09, '84543e'), (2.08, .055, '6e7470'), (1.9, .035, '969286')): canio(3.3, 26, 21, y, g, k)
    armario(4.4, 21.32, 0, .9, False, '787c76'); ruedas(9.4, 23.8, 200); camilla(14.6, 21.7, 0, True); camilla(20.6, 23.9, 180); caja(16.4, 0, 23.9, 1.3, .8, .7, '969282', frente='@ropa', tapa='bebcb2'); choca(16.4, 23.9, 1.3, .7, .8); [bola((16.1 + i * .3, .85, 23.9), (.24, .14, .24), k, 4, 7) for i, k in enumerate(('c8cac0', 'a8b4b0', '8a3a34'))]; pie_farol(5.6, 21.4); pie_farol(24.6, 21.4); cajas(.7, 23.8); tubo((8.0, 0, 21.24), (8.0, 2.3, 21.24), .07, .07, '84543e', 7) if 0 else None
    for x, z, r, s in ((7.6, 22.8, .8, 2), (12.8, 22.2, 1.0, 3), (17.9, 23.0, .9, 4), (22.2, 22.2, .7, 5)): en('agua'); mancha(x, z, r, '4c6066', .011, 13, s); en('fijo')
    arrastre([(8.0, 23.0), (13.0, 22.7), (18.5, 23.0), (22.0, 22.4), (26.2, 22.7), (28.6, 22.9)], .4, 11); papeles(1, 21.6, 25, 24, 10, 14)
    # la morgue
    fila = lambda i, j: (i * 5 + j * 3) % 11 not in (2, 7); W_ = .98; H_ = .6
    SALEN = ((5, 1), (7, 2), (10, 0), (3, 1), (9, 2), (12, 1)) # los que se abren en la pelea: los tres primeros, al empezar (historia_hospital.gd). Su puerta es una pieza aparte
    for k, (i, j) in enumerate(SALEN):
        m = f'm{muro_de("h", 17.4, 30)}_cajon{k}'; y = .06 + j * H_; en(m); _base[0] = y; caja(.45, .02, .02, .9, H_ - .04, .04, '8a9496', frente='@nicho'); CAJONES.append({'pieza': m, 'x': round(27.6 + i * W_ + .5, 3), 'y': round(y, 3), 'z': 17.97, 'fila': j})
    en(f'm{muro_de("h", 17.4, 30)}_cosas')
    for i in range(15):
        for j in range(4): _base[0] = .06 + j * H_; x = 27.6 + i * W_ + .5; ab = fila(i, j) or j == 3 and i % 3 or (i, j) in SALEN; caja(x, .06 + j * H_, 17.72, W_, H_, .5, '70787c', frente='@nichoabierto' if ab else '@nicho', lados='tfdi')
    choca(35, 17.74, 14.9, .52, 2.4); en('fijo'); _base[0] = 0.
    for i, j in ((0, 0), (2, 1), (4, 0), (6, 1), (8, 0), (11, 1), (13, 0)): x = 27.6 + i * W_ + .5; y = .06 + j * H_ + .12; en(f'm{muro_de("h", 17.4, 30)}_cosas'); _base[0] = y; caja(x, y, 18.45, .8, .05, 1.0, 'a0a8aa'); caja(x, y - .1, 18.97, .92, .55, .05, '969ea0', frente='@nicho'); en('fijo'); _base[0] = 0.; choca(x, 18.45, .9, 1.1, 1.0)
    def mesa(x, z, giro=0, sucia=True):
        with con(x, z, giro): caja(0, .82, 0, 2.1, .1, .8, 'a6aeb0', tapa='b8c0c2'); caja(0, 0, 0, .5, .82, .4, '787e82'); caja(0, .925, 0, 1.9, .01, .6, '6e2a24' if sucia else '98a2a4'); choca(0, 0, 2.1, .8, .92)
    mesa(28.3, 28.7, 90); mesa(41.2, 19.8, 90, False); mesa(41.4, 28.9, 0); camilla(28.0, 25.6, 90, True); camilla(41.7, 26.6, 80); armario(42.6, 21.1, -90, .9, False, '788a90'); pie_farol(26.6, 21.0); pie_farol(42.4, 24.3)
    with con(33.0, 30.2, 20): caja(0, .3, 0, 2.0, .08, .7, 'a6aeb0', incl=38); choca(0, 0, 2.0, .8, .6)
    en('fijo'); tubo((34.8, .004, 24.4), (34.8, .012, 24.4), .3, .3, '303438', 12, '22262a'); [mancha(x, z, r, '5a1c18', .014 + .001 * i, 15, 20 + i) for i, (x, z, r) in enumerate(((36.5, 23.2, 1.5), (33.2, 25.8, 1.0), (38.4, 26.0, .9), (30.4, 23.0, .7)))]; mancha(35.0, 24.6, .8, '4a6468', .02, 13, 44)
    arrastre([(28.6, 22.9), (32, 23.4), (35.6, 23.2)], .5, 15); arrastre([(29.6, 18.9), (31.5, 21.4), (35, 22.8)], .4, 16); arrastre([(37.6, 19.1), (37.2, 21.2), (36.6, 22.6)], .4, 17); arrastre([(40.4, 28.4), (38.4, 26.0), (36.8, 24.2)], .4, 18); papeles(27, 19.5, 42, 30, 12, 19)
    caja(27.3, 0, 21.0 - .2, .7, .9, .4, '7c8488', tapa='969ea2'); choca(27.3, 20.8, .7, .4, .9); en('c_planilla'); caja(27.25, .9, 20.8, .24, .02, .32, 'e2decc', 12); en('c_cargador'); caja(27.5, .9, 20.85, .06, .04, .2, '4a525a', -20); en('fijo'); canio(26.2, 43, 17.4, 2.4, .05, '785040')
    chapa('FARMACIA', 22.87, 43, 'v') if 0 else None
    # la farmacia de abajo: está llena, porque nadie quiso bajar
    for i in range(3): caja(44.2 + i * 1.55, 0, 20.32, 1.5, 1.8, .4, '80847f', frente='@estante')
    choca(45.75, 20.32, 4.65, .4, 1.8); chapa('MEDICAMENTOS', 45.7, 20, y=1.95); caja(48.35, 0, 20.4, .82, 1.7, .56, 'ced0c8', frente='@heladera'); choca(48.35, 20.4, .82, .56, 1.7); caja(47.2, 0, 23.6, 2.0, .95, .55, '966f48', tapa='bcb8aa'); choca(47.2, 23.6, 2.0, .55, .95); farol(47.8, .95, 23.6); cajas(44.0, 25.4, 2); cajas(46.0, 25.4, 6); cajas(48.3, 25.4, 9); papeles(43.6, 21, 48.6, 25, 6, 21)
def planta_png():
    K = 40; A, B_ = TX * K, TZ * K; m = np.zeros((B_, A), bool); al = np.zeros((B_, A)); c = lambda v: int(round(v * K))
    for x0, z0, x1, z1 in solido: x0, x1, z0, z1 = min(x0, x1), max(x0, x1), min(z0, z1), max(z0, z1); m[max(0, c(z0)):max(0, c(z1)), max(0, c(x0)):max(0, c(x1))] = True
    fuera = np.ones_like(m); [fuera.__setitem__((slice(c(z0), c(z1)), slice(c(x0), c(x1))), False) for x0, z0, x1, z1 in CUARTOS.values()]; m |= fuera
    for x0, z0, x1, z1, h in CHOCA: s = al[max(0, c(z0)):c(z1), max(0, c(x0)):c(x1)]; np.maximum(s, h, out=s)
    d = lambda q: ndimage.distance_transform_edt(~q) / K; ve, pisa = d(m), d(m | (al > .1)); r = np.stack([np.clip(ve / 2, 0, 1), np.clip(al / 2.6, 0, 1), np.clip(pisa, 0, 1)], -1)[1::2, 1::2]; Image.fromarray((r * 255).round().astype('u1')).save(f'{RAIZ}/arte/hosp-planta.png')

bpy.ops.wm.read_factory_settings(use_empty=True); pisos(); paredes(); arriba(); abajo(); planta_png(); arte.guarda()
for n, L in PIEZAS.items(): objeto(n, L)
exporta('hospital'); json.dump({'cuartos': CUARTOS, 'muros': MUROS, 'puertas': PUERTAS, 'ventanas': VENTANAS, 'cajones': CAJONES}, open(f'{RAIZ}/datos/hospital.json', 'w'))
