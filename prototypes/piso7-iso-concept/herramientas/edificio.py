# PROTOTYPE - NOT FOR PRODUCTION
"""Lo que comparten los pisos del edificio: paredes con puertas y ventanas, pisos, muebles, y cómo se guarda cada uno (modelo, planta y datos).
Cada piso es un archivo (piso7.py, piso6.py, escalera.py) con sus cuartos y lo que tiene adentro; piso.py los hace todos."""
import json
import numpy as np
from PIL import Image
from scipy import ndimage
import piezas
from piezas import *
from piezas import _base, _prende

ALTO, G = 2.5, .16
AFUERA = ['noche', 'ciudad'] # lo que se ve por las ventanas, apagado y prendido
CUARTOS, PISO, PARED, PAREDES = {}, {}, {}, []
MUROS, PUERTAS, VENTANAS, TAPA, LADRILLO = [], [], [], '241c22', '3a2f2c'
solido = [] # lo que tapa la vista

def tramo(eje, l, a, b, y0, y1, ta, tb, tapa=TAPA):
    """Un pedazo de pared, con una textura de cada lado."""
    g = G / 2; P = (lambda u, w: (u, w)) if eje == 'h' else (lambda u, w: (w, u))
    def q(u0, w0, u1, w1, m): (x0, z0), (x1, z1) = P(u0, w0), P(u1, w1); cara([(x0, y0, z0), (x1, y0, z1), (x1, y1, z1), (x0, y1, z0)], m, desde=(0, 0, 0))
    if eje == 'h': q(a, l + g, b, l + g, tb); q(b, l - g, a, l - g, ta); q(b, l + g, b, l - g, LADRILLO); q(a, l - g, a, l + g, LADRILLO)
    else: q(b, l + g, a, l + g, tb); q(a, l - g, b, l - g, ta); q(b, l - g, b, l + g, LADRILLO); q(a, l + g, a, l - g, LADRILLO)
    x0, z0 = P(a, l - g); x1, z1 = P(b, l + g); cara([(x0, y1, z1), (x1, y1, z1), (x1, y1, z0), (x0, y1, z0)], tapa)
    if y0 > .1: cara([(x0, y0, z0), (x1, y0, z0), (x1, y0, z1), (x0, y0, z1)], TAPA)

def paredes():
    for i, (eje, l, a, b, ca, cb, ab) in enumerate(PAREDES):
        n = f'm{i}'; en(n); _base[0] = 0.; ta, tb = PARED[ca], PARED[cb]; e = .08 if eje == 'h' else 0; u = a - e; MUROS.append({'id': n, 'eje': eje, 'l': l, 'a': a, 'b': b, 'de': [ca, cb]}); P = (lambda s, w: (s, w)) if eje == 'h' else (lambda s, w: (w, s))
        S = lambda s0, s1: solido.append((*P(s0, l - G / 2), *P(s1, l + G / 2)))
        for q in sorted(ab, key=lambda q: q[1]):
            _base[0] = 0.; tramo(eje, l, u, q[1], 0, ALTO, ta, tb); S(u, q[1]); u = q[2]
            if q[0] == 'p':
                _base[0] = 2.12; tramo(eje, l, q[1], q[2], 2.12, ALTO, ta, tb); PUERTAS.append({'id': q[3], 'muro': n, 'eje': eje, 'l': l, 'a': q[1], 'b': q[2], 'fin': q[5], 'abre': q[6]}); hoja(q[3], q[2] - q[1], q[4]); en(n); _base[0] = 0.
                for s in (q[1] - .05, q[2] + .05): x, z = P(s, l); w, f = (.1, G + .05) if eje == 'h' else (G + .05, .1); caja(x, 0, z, w, 2.2, f, '6a4a30' if q[4] in (0, 2) else 'c8bca0')
                _base[0] = 2.12; x, z = P((q[1] + q[2]) / 2, l); w, f = (q[2] - q[1] + .1, G + .05) if eje == 'h' else (G + .05, q[2] - q[1] + .1); caja(x, 2.12, z, w, .1, f, '6a4a30' if q[4] in (0, 2) else 'c8bca0')
            if q[0] == 'b': _base[0] = 2.12; tramo(eje, l, q[1], q[2], 2.12, ALTO, ta, tb); _base[0] = 0. # el hueco del ascensor
            if q[0] in 'vc':
                vidrio = q[0] == 'c'; bajo = .0 if vidrio else .9 # c: la puerta de calle, de vidrio hasta el piso
                s0, s1 = q[1], q[2]; S(s0, s1); _base[0] = 0.; None if vidrio else tramo(eje, l, s0, s1, 0, .9, ta, tb, 'cfc4ac'); _base[0] = 2.15; tramo(eje, l, s0, s1, 2.15, ALTO, ta, tb); _base[0] = bajo; marco = '6a5230' if cb == 'hall0' else 'd8cdb4' if cb in ('pieza', 'living', 'cocina', 'pieza6', 'living6', 'cocina6', 'cocina6a', 'cuarto6a', 'living5', 'cocina5', 'cocina5a', 'cuarto5a') else '8c8672'
                VENTANAS.append({'eje': eje, 'l': l, 'a': s0, 'b': s1, 'y0': .9, 'y1': 2.15, 'cuarto': cb, 'muro': n}); x, z = P((s0 + s1) / 2, l + .02)
                for s in (s0 + .03, s1 - .03) + ((s0 + s1) / 2,): x, z = P(s, l + .02); w, f = (.06, .1) if eje == 'h' else (.1, .06); caja(x, bajo, z, w, 2.15 - bajo, f, marco)
                for y in (bajo, 1.02 if vidrio else 1.55, 2.09): x, z = P((s0 + s1) / 2, l + .02); w, f = (s1 - s0, .08) if eje == 'h' else (.08, s1 - s0); caja(x, y, z, w, .06 if y not in (1.02, 1.55) else .04, f, marco)
                for t, k, sufijo in ((AFUERA[0], .5, 'noche'), (AFUERA[1], .8, 'ciudad')):
                    en(f'{n}_{sufijo}')
                    with prende(k):
                        w = l - .03
                        if eje == 'h': cara([(s0, bajo, w), (s1, bajo, w), (s1, 2.15, w), (s0, 2.15, w)], t, desde=(0, -1.6, 0))
                        else: cara([(w, bajo, s1), (w, bajo, s0), (w, 2.15, s0), (w, 2.15, s1)], t, desde=(0, -1.6, 0))
                en(n)
        _base[0] = 0.; tramo(eje, l, u, b + e, 0, ALTO, ta, tb); S(u, b + e)

def hoja(n, w, var): # la hoja, desde la bisagra hacia +x; el juego la pone en su lugar y la gira
    en(f'p_{n}'); _base[0] = 0.; x0 = var * 25; h, f = 2.08, .025; uv = [(x0 / 128, 1 - 55 / 128), ((x0 + 23) / 128, 1 - 55 / 128), ((x0 + 23) / 128, 1), (x0 / 128, 1)]
    cara([(0, 0, f), (w, 0, f), (w, h, f), (0, h, f)], 'puerta', uv); cara([(w, 0, -f), (0, 0, -f), (0, h, -f), (w, h, -f)], 'puerta', [uv[1], uv[0], uv[3], uv[2]]); c = ('5a3820', '8e8068', '3c2618', '66726a', '2c3834')[var]
    cara([(w, 0, f), (w, 0, -f), (w, h, -f), (w, h, f)], c); cara([(0, 0, -f), (0, 0, f), (0, h, f), (0, h, -f)], c); cara([(0, h, f), (w, h, f), (w, h, -f), (0, h, -f)], c); [caja(w - .1, 1.0, s * .05, .1, .04, .05, 'd8b45a') for s in (-1, 1)]

def pisos():
    en('suelo'); _base[0] = 0.
    for n, (x0, z0, x1, z1) in CUARTOS.items(): cara([(x0, 0, z1), (x1, 0, z1), (x1, 0, z0), (x0, 0, z0)], PISO[n])
def alfombra_pasillo(): en('suelo'); w = 26 / 128; cara([(9.75, .012, 9.8), (11.25, .012, 9.8), (11.25, .012, 2.0), (9.75, .012, 2.0)], 'alfombra', [(0, 0), (1.5 * w, 0), (1.5 * w, 7.8 * w), (0, 7.8 * w)])
def alfo(x, z, a, f, c1, c2, c3): caja(x, 0, z, a, .015, f, c1); caja(x, .012, z, a - .16, .008, f - .16, c2); caja(x, .016, z, a - .26, .008, f - .26, c1); caja(x, .02, z, a * .4, .008, f * .4, c3)

# ---------- muebles ----------
def pata4(w, f, h, c, g=.05): [caja(sx * (w / 2 - g), 0, sz * (f / 2 - g), g, h, g, c, lados='fdbi') for sx in (-1, 1) for sz in (-1, 1)]
def mesa(x, z, w, f, h, c, giro=0, sombra='5a3a20'):
    with con(x, z, giro): pata4(w, f, h, sombra); caja(0, h - .05, 0, w, .05, f, c); choca(0, 0, w, f, h)
def silla(x, z, giro, c='7a5230', t='9a6a40'):
    with con(x, z, giro): pata4(.42, .42, .45, c, .04); caja(0, .43, 0, .44, .05, .44, t); caja(0, .48, -.2, .42, .48, .04, t); choca(0, 0, .4, .4, .5)
def cama(x, z, giro, sab, manta, almo, madera='7a4e2c', deshecha=False):
    with con(x, z, giro): # la cabecera, hacia -z
        caja(0, 0, 0, 1.0, .3, 1.95, madera); caja(0, .3, .02, .94, .18, 1.86, sab); caja(0, 0, -1.0, 1.06, .95, .07, madera); caja(0, .48, -.72, .62, .1, .34, almo)
        if deshecha: caja(.1, .47, .45, .8, .07, .8, manta, 14); caja(-.2, .5, .1, .5, .09, .4, manta, -20); caja(.45, .1, .5, .2, .36, .5, manta, 6)
        else: caja(0, .45, .35, 1.0, .06, 1.2, manta); caja(0, .5, -.2, 1.0, .03, .16, sab)
        choca(0, 0, 1.0, 1.98, .5)
def sillon(x, z, giro, w, c, c2, roto=False):
    with con(x, z, giro):
        caja(0, .08, 0, w, .3, .82, c); caja(0, .38, -.32, w, .42, .2, c); [caja(s * (w / 2 - .08), .08, .02, .17, .52, .82, c) for s in (-1, 1)]; n = 2 if w > 1.2 else 1; k = (w - .36) / n
        for i in range(n): caja(-(w - .36) / 2 + k * (i + .5), .37, .08, k - .04, .13, .6, c2)
        if roto: mancha(.2, .1, .22, '3f7a3a', .51); caja(-.3, .5, -.05, .3, .04, .25, 'd8d0b8', 20)
        choca(0, 0, w, .84, .8)
def biblio(x, z, giro, w, h, cual, c='6a4428'):
    with con(x, z, giro): caja(0, 0, 0, w, h, .3, c, frente=cual); caja(0, h, 0, w + .04, .04, .34, '8a5c38'); caja(-w * .22, h + .04, 0, .16, .2, .14, 'c86a3a'); choca(0, 0, w, .3, h)
def planta(x, z, y=0., k=1., c=('4a8a4a', '3a7040', '6aa85a')):
    if y == 0: choca(x, z, .3, .3, .6)
    tubo((x, y, z), (x, y + .24 * k, z), .11 * k, .15 * k, 'b05a34', 8, '4a3020'); q = np.random.default_rng(int(x * 31 + z * 17))
    for i in range(13): w = i * 2.4; r = q.uniform(.12, .3) * k; h = q.uniform(.28, .75) * k; bola((x + math.cos(w) * r, y + h, z + math.sin(w) * r), (.12 * k, .035 * k, .1 * k), c[i % 3], 3, 5)
def mesada(x0, x1, z, sucia=False):
    x, w = (x0 + x1) / 2, x1 - x0; c, t = ('7c8a74', '8a8a80') if sucia else ('4e7a72', 'd0c8b8'); caja(x, 0, z, w, .86, .56, c, tapa=t); caja(x, .86, z, w + .02, .05, .6, t); n = round(w / .48)
    for i in range(n): u = x0 + w * (i + .5) / n; caja(u, .1, z + .29, w / n - .05, .7, .02, '8e9c84' if sucia else '6a968c', lados='tfdi'); caja(u + .1, .62, z + .305, .1, .03, .02, 'd8d0b8')
    choca(x, z, w, .6, .9)
def heladera(x, z, c='d8dcd4'): caja(x, 0, z, .66, 1.68, .62, c); caja(x, 1.14, z + .315, .62, .015, .02, '7c8480'); caja(x - .25, .75, z + .33, .03, .3, .04, '8c9490'); caja(x - .25, 1.22, z + .33, .03, .24, .04, '8c9490'); choca(x, z, .66, .66, 1.68)
def horno(x, z, sucia=False): c = 'a8a898' if sucia else 'e0dcd0'; caja(x, 0, z, .56, .88, .58, c, tapa='3a3a3c'); caja(x, .25, z + .295, .44, .36, .02, '23262a'); caja(x, .68, z + .3, .4, .03, .04, '8c9490'); [tubo((x + a, .88, z + b), (x + a, .9, z + b), .09, .09, '1c1c1e', 8, '5a5a5c') for a in (-.13, .13) for b in (-.13, .13)]; choca(x, z, .56, .6, .9)
def inodoro(x, z, giro, c='e4e8e4'):
    with con(x, z, giro): caja(0, .4, -.24, .42, .36, .18, c); tubo((0, 0, .05), (0, .38, .08), .13, .2, c, 9, 'b8c4c0'); choca(0, 0, .42, .66, .5)
def lavatorio(x, z, giro, c='e4e8e4'):
    with con(x, z, giro): caja(0, .72, 0, .56, .14, .42, c); caja(0, .861, .03, .4, .005, .28, '9cb0ac'); tubo((0, 0, 0), (0, .74, 0), .07, .09, c, 8); tubo((0, .86, -.15), (0, 1.0, -.1), .02, .02, 'a8b0b0', 5); choca(0, 0, .56, .42, .86)
def banera(x, z, giro, c='e4e8e4', dentro='b8ccc8'):
    with con(x, z, giro): [caja(a, 0, b, w, .5, f, c) for a, b, w, f in ((0, -.33, 1.6, .06), (0, .33, 1.6, .06), (-.77, 0, .06, .7), (.77, 0, .06, .7))]; caja(0, 0, 0, 1.5, .2, .62, dentro); choca(0, 0, 1.62, .72, .5)
def velador(x, y, z, c='e8b060', luz=''):
    tubo((x, y, z), (x, y + .03, z), .08, .08, '6a4a30', 8); tubo((x, y, z), (x, y + .2, z), .015, .015, '6a4a30', 5)
    tubo((x, y + .18, z), (x, y + .34, z), .13, .08, c, 9)
    if luz:
        en(luz)
        with prende(.8): tubo((x, y + .175, z), (x, y + .345, z), .134, .084, c, 9)
        en('fijo')
def tvtubo(x, y, z, giro, apagada='2a3034'):
    with con(x, z, giro): caja(0, y, -.05, .56, .44, .4, '2c2a2c'); caja(0, y + .05, .155, .46, .33, .02, apagada); caja(.0, y + .02, .16, .3, .015, .015, '6a6a6c')

def en_pared(i): en(f'm{i}_cosas')
def cuelga(x0, x1, y0, y1, l, mat, eje='h', f=.03):
    """Un cuadro o algo así, en una pared que mira al sur (h) o al este (v)."""
    _base[0] = y0; p = l + G / 2
    if eje == 'h': caja((x0 + x1) / 2, y0, p + f / 2, x1 - x0, y1 - y0, f, '3a2a20', frente=mat, lados='tfdip')
    else:
        with con(p + f / 2, (x0 + x1) / 2, 90): caja(0, y0, 0, x1 - x0, y1 - y0, f, '3a2a20', frente=mat, lados='tfdip')
def planta_png(nombre):
    K = 40; A, B_ = 21 * K, 10 * K; m = np.zeros((B_, A), bool); al = np.zeros((B_, A)); c = lambda v: int(round(v * K))
    for x0, z0, x1, z1 in solido: x0, x1, z0, z1 = min(x0, x1), max(x0, x1), min(z0, z1), max(z0, z1); m[max(0, c(z0)):max(0, c(z1)), max(0, c(x0)):max(0, c(x1))] = True
    fuera = np.ones_like(m); [fuera.__setitem__((slice(c(z0), c(z1)), slice(c(x0), c(x1))), False) for x0, z0, x1, z1 in CUARTOS.values()]; m |= fuera
    for x0, z0, x1, z1, h in CHOCA: s = al[max(0, c(z0)):c(z1), max(0, c(x0)):c(x1)]; np.maximum(s, h, out=s)
    d = lambda q: ndimage.distance_transform_edt(~q) / K; ve, pisa = d(m), d(m | (al > .1)); r = np.stack([np.clip(ve / 2, 0, 1), np.clip(al / 2.6, 0, 1), np.clip(pisa, 0, 1)], -1)[1::2, 1::2]; Image.fromarray((r * 255).round().astype('u1')).save(f'{RAIZ}/arte/planta{nombre}.png')

def empieza(cuartos, piso, pared, paredes_):
    """Limpia todo para armar otro piso."""
    for d in (CUARTOS, PISO, PARED, PIEZAS): d.clear()
    for l in (PAREDES, MUROS, PUERTAS, VENTANAS, solido, CHOCA): l.clear()
    CUARTOS.update(cuartos); PISO.update(piso); PARED.update(pared); PAREDES.extend(paredes_); en('fijo'); _base[0] = 0.; bpy.ops.wm.read_factory_settings(use_empty=True)
def guarda(nombre):
    planta_png(nombre.replace('piso', ''))
    for n, L in PIEZAS.items(): objeto(n, L)
    exporta(nombre); json.dump({'cuartos': CUARTOS, 'muros': MUROS, 'puertas': PUERTAS, 'ventanas': VENTANAS}, open(f'{RAIZ}/datos/{nombre}.json', 'w'))
