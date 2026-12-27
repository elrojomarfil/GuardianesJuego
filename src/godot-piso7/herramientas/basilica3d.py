"""La Basílica de San Francisco entera, en 3D, copiada de las fotos de Cris (25 y 27/12/2026): el pórtico de dos plantas, con tres arcos al frente y uno a cada
costado; atrás, un cuerpo liso de cada lado; y la pared larga que se va por Necochea, lisa, con contrafuertes crema y su puerta con frontón. Es un solo modelo:
modelar_cap6.py lo pone de frente (la llegada por España) y girado (la salida a Necochea).
   python herramientas/basilica3d.py carpeta     lo muestra de varios ángulos, de día
Medidas: a, desde el medio del frente hacia la derecha; b, desde el piso del atrio hacia arriba; d, desde el frente hacia el fondo. En U, lo que mide uno."""
import math, os, sys
import numpy as np
from formas import *
from formas import _g

SALMON, CREMA = (206, 130, 110), (218, 200, 168)
U, ALTO, K = 1.8, 36, 1.3 # cuánto mide uno en el juego, lo que levanta la escalinata y los píxeles de dibujo por medida
OS, VEN, PU_, LUZ = osc(SALMON, .62), (30, 30, 40), (58, 36, 28), (240, 176, 96); mate = (0, .05, 1, .25)
Y = lambda b: G - ALTO - b * U
CALLE = -ALTO / U # la vereda
ALA, D_ALA, D_NAVE, PANO, PANOS, PUERTA = 102, 40, 95, 44, 9, 6 # el borde de los cuerpos de atrás, dónde empiezan ellos y la nave, y el paño de la puerta
D_PUERTA = D_NAVE + (PUERTA + .5) * PANO
ARCOS = ((29, 13, 62), (78, 16.5, 68), (127, 13, 62)); PIL = ((-82, 20), (-36, 19.5), (16.5, 19.5), (62, 20))

def pinta(w, h, f, grano=.03):
    """Una textura que se dibuja en medidas del modelo."""
    def p(r, d):
        class L: # el lápiz, también en medidas
            def __getattr__(s, n): return lambda xy, **k: getattr(d, n)([tuple(v * K for v in q) for q in xy] if isinstance(xy[0], tuple) else tuple(v * K for v in xy), **k)
        f(lambda x, y, a, b, k: r(x * K, y * K, a * K, b * K, k), L())
    return tex(w * K, h * K, p, grano)
def revoque(r, w, h, f=1., k=SALMON, juntas=False):
    r(0, 0, w, h, osc(k, f)); [r(azar(0, w), azar(0, h), azar(3, 14), azar(1, 4), osc(k, f * azar(.95, 1.05))) for _ in range(int(w * h // 110))]
    if juntas: [r(0, y, w, .7, osc(k, f * .93)) for y in np.arange(9, h, 9)]; [r(x + (i % 2) * 9, y, .7, 9, osc(k, f * .94)) for i, y in enumerate(np.arange(0, h, 9)) for x in np.arange(6, w, 18)]
def llueve(r, w, y, h, k, n): # lo que chorrea abajo de una cornisa
    for _ in range(n): x = azar(1, w - 2); [r(x + azar(-.5, .5), y + i * 2.4, azar(.8, 2), 2.4, osc(k, .88)) for i in range(int(azar(2, h / 2.4)))]
def arcoven(r, d, x, y, w, h, k=VEN, borde=CREMA, g=2.):
    d.pieslice((x - g, y - g, x + w + g, y + w + g), start=180, end=360, fill=borde); r(x - g, y + w / 2, w + g * 2, h - w / 2, borde); d.pieslice((x, y, x + w, y + w), start=180, end=360, fill=k); r(x, y + w / 2, w, h - w / 2, k)

# ---------- las piezas ----------
def _pasa(l, giro, x, z):
    """giro 1: lo que mira al frente pasa a mirar a la izquierda; -1: a la derecha; 0: queda."""
    s = []
    for q in l:
        q = q.copy()
        if giro: q[:, 0], q[:, 2] = (q[:, 2].copy(), -q[:, 0]) if giro > 0 else (-q[:, 2], q[:, 0].copy()); q[:, 5], q[:, 7] = (q[:, 7].copy(), -q[:, 5]) if giro > 0 else (-q[:, 7], q[:, 5].copy())
        q[:, 0] += x; q[:, 2] += z; s.append(q)
    return s
def en(giro, a, d, arma):
    antes = _g[0]; grupo(antes + '+'); arma(); l = GRUPOS.pop(antes + '+'); grupo(antes); GRUPOS.setdefault(antes, []).extend(_pasa(l, giro, a * U, d * U))
def cj(a0, a1, b0, b1, d0, d1, k, f=None, s=None, t=None): caja(a0 * U, Y(b1), (a1 - a0) * U, (b1 - b0) * U, d0 * U, d1 * U, k, f=f, s=s, t=t, m=mate)
def fr(a, b, w, h, d, T, m=mate): panel((a * U, Y(b + h), d * U), (w * U, 0, 0), (0, h * U, 0), (0, 0, -1), T, m)
def hueco(c, q, b0, cima, d0, d1, k, kj):
    """El espesor de la pared en un arco: el intradós y las dos jambas."""
    yb = Y(cima - q)
    for i in range(10):
        e, f = math.pi * (1 - i / 10), math.pi * (1 - (i + 1) / 10); me = (e + f) / 2; P = lambda v, z: ((c + math.cos(v) * q) * U, yb - math.sin(v) * q * U, z * U)
        cara(P(e, d0), P(f, d0), P(e, d1), P(f, d1), (-math.cos(me), math.sin(me), 0), liso(k), (0, 0, 1, .2), (0, 0, 16, 14))
    for x, n in ((c - q, 1), (c + q, -1)): plano((x * U, yb, (d0 if n > 0 else d1) * U), (0, 0, (d1 - d0) * U * n), (0, (cima - q - b0) * U, 0), (n, 0, 0), kj, mate)
def cornisa(a0, a1, b, d0, d1, sale=5, alto=13):
    """La cornisa con dentículos: tres filetes, cada uno más salido, y la tapa. El dibujo da la vuelta por los costados."""
    def p(w): return una(('cornisa', round(w), alto), lambda: pinta(max(4, w), alto * .5, lambda r, d: (r(0, 0, w, alto, CREMA), r(0, .8, w, .8, osc(CREMA, .7)), [r(e, 2.3, 1.6, 2, osc(CREMA, .56)) for e in np.arange(.6, w, 3.2)], r(0, 5.4, w, .8, osc(CREMA, .74))), .02))
    h = alto; cj(a0 - sale * .35, a1 + sale * .35, b, b + h * .28, d0 - sale * .35, d1, osc(CREMA, .92)); cj(a0 - sale * .55, a1 + sale * .55, b + h * .28, b + h * .78, d0 - sale * .55, d1, CREMA, f=p(a1 - a0), s=p(d1 - d0)); cj(a0 - sale, a1 + sale, b + h * .78, b + h, d0 - sale, d1, osc(CREMA, 1.04))
def fronton(c, b, w, h, d0, d1, k=CREMA):
    """Un triángulo con su borde, que sale de la pared."""
    z0, z1 = d0 * U, d1 * U; A, B_, C = ((c - w / 2) * U, Y(b)), ((c + w / 2) * U, Y(b)), (c * U, Y(b + h)); m = lambda p, z: (p[0], p[1], z); T = liso(k); n = w / 2, h; l = math.hypot(*n)
    cara(m(C, z0), m(C, z0), m(A, z0), m(B_, z0), (0, 0, -1), T, mate); g = 1.5 * U
    for p, s in ((A, -1), (B_, 1)): q = [m(C, z0 - 2), m(p, z0 - 2), m(C, z1), m(p, z1)]; cara(*q, (s * n[1] / l, -n[0] / l, 0), liso(osc(k, 1.08)), mate); e = [(C[0], C[1] - g, z0 - 2), (p[0] + s * g, p[1], z0 - 2), m((C[0], C[1] + g * .3), z0 - 2), m((p[0], p[1] + g * .4), z0 - 2)]; cara(*e, (0, 0, -1), liso(osc(k, 1.06)), mate)
    cj(c - w / 2 - 1, c + w / 2 + 1, b - 1.6, b, d0 - 1.4, d1, osc(k, 1.04))
def edicula(c, b):
    """La ventanita con marco y frontón de los cuerpos de los costados."""
    T = una('edicula', lambda: pinta(14, 22, lambda r, d: (r(0, 0, 14, 22, CREMA), r(2.4, 2, 9.2, 18, osc(CREMA, .86)), r(4.4, 6, 5.2, 11, VEN), r(4.4, 6, 5.2, 1, (12, 12, 18)), r(4.4, 17, 5.2, .8, osc(CREMA, 1.1))), .02))
    cj(c - 7, c + 7, b, b + 22, -1.8, 0, CREMA, f=T); cj(c - 9, c + 9, b - 2.4, b, -3, 0, osc(CREMA, .95)); fronton(c, b + 23.6, 18, 7, -2.6, 0)
def gemelas(c, b):
    """Las dos ventanas finas adentro de un arco grande, metidas en la pared, con el ojo de buey arriba."""
    def p(r, d):
        r(0, 0, 24, 48, osc(SALMON, 1.05)); d.ellipse((8.8, 3.4, 15.2, 9.8), fill=CREMA); d.ellipse((10.2, 4.8, 13.8, 8.4), fill=VEN)
        for x in (2.2, 13.2): arcoven(r, d, x, 11, 8.6, 37, VEN, CREMA, 1.2); [r(x, y, 8.6, .7, (70, 70, 84)) for y in np.arange(17, 48, 4.4)]; r(x + 4, 12, .8, 36, (70, 70, 84)); r(x + 1, 16, 2, 14, (44, 50, 72))
        r(11.2, 14, 1.6, 34, osc(CREMA, 1.06))
    fr(c - 12, b, 24, 48, 3.4, una('gemelas', lambda: pinta(24, 48, p))); hueco(c, 12, b, b + 48, 0, 3.4, osc(CREMA, .8), osc(CREMA, .84)); cj(c - 15, c + 15, b - 1, b + 1.6, -2.4, 3, CREMA)
    fr(c - 15, b + 1, 30, 50, -1.2, una('arcada', lambda: pinta(30, 50, lambda r, d: (d.pieslice((0, 0, 30, 30), start=180, end=360, fill=CREMA), d.arc((1.6, 1.6, 28.4, 28.4), start=180, end=360, fill=osc(CREMA, .74)), r(0, 14, 3, 36, CREMA), r(27, 14, 3, 36, CREMA), r(2.4, 15, .7, 36, osc(CREMA, .74)), r(27, 15, .7, 36, osc(CREMA, .74)), d.pieslice((3, 3, 27, 27), start=180, end=360, fill=(0, 0, 0, 0)), r(3, 15, 24, 36, (0, 0, 0, 0)), r(0, 14, 3, 1.6, osc(CREMA, .8)), r(27, 14, 3, 1.6, osc(CREMA, .8)))))) # el arco que las junta
def roseton(c, b, R_=21):
    """La rueda de yeso calada: el vidrio al fondo, la rueda en el medio y dos aros afuera."""
    D2 = R_ * 2; gira = lambda n, q, f0=0.: [(R_ + math.cos(i / n * math.tau + f0) * q, R_ + math.sin(i / n * math.tau + f0) * q) for i in range(n)]; Z = (0, 0, 0, 0)
    fr(c - R_ + 5, b - R_ + 5, D2 - 10, D2 - 10, 4, una('vidrio', lambda: pinta(D2 - 10, D2 - 10, lambda r, d: (r(0, 0, D2, D2, VEN), [r(azar(0, 30), azar(0, 30), 2, 1.4, elige([(52, 60, 92), (84, 50, 60), (60, 72, 66)])) for _ in range(46)]))))
    def rueda(r, d):
        d.ellipse((3, 3, D2 - 3, D2 - 3), fill=osc(CREMA, .9))
        for x, y in gira(12, 12.6): d.ellipse((x - 2.7, y - 2.7, x + 2.7, y + 2.7), fill=Z)
        for x, y in gira(12, 7.4, .26): d.ellipse((x - 1.5, y - 1.9, x + 1.5, y + 1.9), fill=Z)
        d.ellipse((R_ - 3.6, R_ - 3.6, R_ + 3.6, R_ + 3.6), fill=osc(CREMA, 1.06)); d.ellipse((R_ - 1.8, R_ - 1.8, R_ + 1.8, R_ + 1.8), fill=Z)
    fr(c - R_, b - R_, D2, D2, 1.6, una('rueda', lambda: pinta(D2, D2, rueda)))
    for i, (a, q, k) in enumerate(((0, 4.4, .97), (2.4, 2.4, 1.08))): fr(c - R_, b - R_, D2, D2, -.8 - i * 1.1, una(('aro', i), lambda: pinta(D2, D2, lambda r, d: (d.ellipse((a, a, D2 - a, D2 - a), fill=osc(CREMA, k)), d.ellipse((a, a, D2 - a, D2 - a), outline=osc(CREMA, .72)), d.ellipse((a + q, a + q, D2 - a - q, D2 - a - q), fill=osc(CREMA, .7)), d.ellipse((a + q + .8, a + q + .8, D2 - a - q - .8, D2 - a - q - .8), fill=Z)))))
    for i in range(24): e, f = i / 24 * math.tau, (i + 1) / 24 * math.tau; P = lambda v, z: ((c + math.cos(v) * (R_ - 4.8)) * U, Y(b + math.sin(v) * (R_ - 4.8)), z * U); cara(P(e, -1.8), P(f, -1.8), P(e, 4), P(f, 4), (-math.cos((e + f) / 2), math.sin((e + f) / 2), 0), liso(osc(CREMA, .8)), mate)
def pared(w, abajo, arcos, arriba, adornos, espesor=7):
    """Un lado del pórtico: abajo, los arcos; en el medio, el friso y la baranda de arquitos; arriba, las ventanas."""
    def p(r, d):
        revoque(r, w, 71, 1., juntas=True); llueve(r, w, 6, 24, SALMON, int(w / 14)); r(0, 3, w, 1.6, CREMA); r(0, 4.6, w, .7, OS)
        for c, q, al in arcos:
            x, y = c - q, 71 - al; d.pieslice((x - 3.4, y - 3.4, x + q * 2 + 3.4, y + q * 2 + 3.4), start=180, end=360, fill=CREMA); d.arc((x - 2.2, y - 2.2, x + q * 2 + 2.2, y + q * 2 + 2.2), start=180, end=360, fill=osc(CREMA, .74))
            for e in (x - 4.4, x + q * 2): r(e, y + q - 1, 4.4, 3.2, CREMA); r(e, y + q + 2.2, 4.4, .8, osc(CREMA, .66))
            r(0, 53, w, 18, osc(CREMA, .9)); r(0, 52, w, 1.4, CREMA)
        for c, q, al in arcos: x, y = c - q, 71 - al; d.pieslice((x, y, x + q * 2, y + q * 2), start=180, end=360, fill=(0, 0, 0, 0)); r(x, y + q, q * 2, al, (0, 0, 0, 0))
    fr(0, 0, w, 71, 0, pinta(w, 71, p)); [hueco(c, q, 0, al, 0, espesor, osc(CREMA, .84), osc(SALMON, .84)) for c, q, al in arcos]
    def baranda(r, d):
        revoque(r, w, 15); r(0, 0, w, 1.8, CREMA); r(0, 13, w, 2, osc(CREMA, .84))
        for x0, x1 in adornos:
            n = max(1, int((x1 - x0) // 6)); [arcoven(r, d, x0 + (x1 - x0 - n * 6) / 2 + i * 6 + 1.4, 3.6, 3.4, 9.4, osc(SALMON, .52), CREMA, 1.2) for i in range(n)]
    fr(0, 84, w, 15, 0, pinta(w, 15, baranda)); plano((0, Y(99), 2.4 * U), (w * U, 0, 0), (0, 0, -3.4 * U), (0, -1, 0), CREMA, mate)
    def alto(r, d):
        revoque(r, w, 66, 1.); llueve(r, w, 8, 30, SALMON, int(w / 16)); r(0, 3, w, 1.4, CREMA); r(0, 4.4, w, .7, OS)
        for t, c in arriba:
            if t == 'g': d.pieslice((c - 12, 16.4, c + 12, 40.4), start=180, end=360, fill=(0, 0, 0, 0)); r(c - 12, 28.4, 24, 37.6, (0, 0, 0, 0))
            else: d.rectangle((c - 22.5, 10, c + 22.5, 58), outline=CREMA); d.rectangle((c - 21, 11.4, c + 21, 56.6), outline=osc(CREMA, .8)); d.ellipse((c - 16.6, 34.4 - 16.6, c + 16.6, 34.4 + 16.6), fill=(0, 0, 0, 0))
    en(0, 0, 2, lambda: (fr(0, 99, w, 66, 0, pinta(w, 66, alto)), [gemelas(c, 101) if t == 'g' else roseton(c, 99 + 66 - 34.4) for t, c in arriba]))
def zocalo(a0, a1, d0, d1, b0=0., alto=18, sale=2.4):
    """El zócalo crema de dos cuerpos, con su moldura; b0: hasta dónde baja."""
    P = lambda w, h, f: una(('zocalo', round(w), round(h), f), lambda: pinta(max(3, w), h, lambda r, d: (revoque(r, w, h, f, CREMA), [r(x, 0, .7, h, osc(CREMA, f * .82)) for x in np.arange(9, w, 14)], [r(azar(0, w), h - azar(1, h * .5), azar(1, 5), azar(1, 3), osc(CREMA, f * .82)) for _ in range(int(w / 3))]), .04))
    m = alto * .48; cj(a0 - sale, a1 + sale, b0, m, d0 - sale, d1, osc(CREMA, .88), f=P(a1 - a0, m - b0, .88), s=P(d1 - d0, m - b0, .86)); cj(a0 - sale * .5, a1 + sale * .5, m, alto, d0 - sale * .5, d1, CREMA, f=P(a1 - a0, alto - m, .97), s=P(d1 - d0, alto - m, .94)); cj(a0 - sale * 1.1, a1 + sale * 1.1, alto, alto + 2.2, d0 - sale * 1.1, d1, osc(CREMA, 1.05))

# ---------- los cuerpos ----------
def portico():
    en(0, -78, 0, lambda: pared(156, 0, ARCOS, (('g', 29), ('r', 78), ('g', 127)), ((17, 41), (63, 93), (115, 139))))
    lado = lambda: pared(D_ALA, 0, ((D_ALA / 2 - 1, 11.5, 60),), (('g', D_ALA / 2 - 1),), ((6, D_ALA - 6),))
    en(1, -78, D_ALA, lado); en(-1, 78, 0, lado)
    # adentro: la pared del fondo con las tres puertas; la del medio, con luz. El techo y el piso
    def puertas(r, d):
        revoque(r, 156, 71, .74); r(0, 57, 156, 14, osc(CREMA, .66)); r(0, 56, 156, 1.2, osc(CREMA, .8))
        for c, w, h in ((29, 18, 48), (78, 26, 58), (127, 18, 48)):
            x, y = c - w / 2, 71 - h; arcoven(r, d, x, y, w, h, PU_, osc(CREMA, .7)); r(x + w / 2 - .4, y + 1, .8, h, osc(PU_, .5)); [(r(x + e, y + b, w / 2 - 4, 9, osc(PU_, 1.3)), r(x + e, y + b, w / 2 - 4, .7, osc(PU_, .6))) for e in (1.6, w / 2 + 2.4) for b in np.arange(w / 2 + 3, h - 8, 12)]
        d.pieslice((67, 15, 89, 37), start=180, end=360, fill=LUZ); [d.line([(78, 26), (78 + math.cos(q) * 11, 26 - math.sin(q) * 11)], fill=PU_) for q in (.5, 1.05, 1.57, 2.1, 2.6)]; r(76, 27, 4, 44, LUZ)
    fr(-78, 0, 156, 71, D_ALA - .5, pinta(156, 71, puertas), (.2, 0, 1, .15)); plano((-78 * U, Y(71), D_ALA * U), (156 * U, 0, 0), (0, 0, -D_ALA * U), (0, 1, 0), osc(CREMA, .6), mate)
    tubo((0, Y(71), 20 * U), (0, Y(58), 20 * U), .7, (40, 34, 30)); caja(-4, Y(58), 8, 9, 20 * U - 4, 20 * U + 4, LUZ, m=(1.4, 0, 0, 0))
    # los cuatro pilares, con su pedestal, la hornacina con frontón, y arriba la pilastra con su capitel
    fu = una('fuste', lambda: pinta(20, 49, lambda r, d: (revoque(r, 20, 49, 1.05), r(0, 0, .8, 49, osc(SALMON, 1.16)), r(19.2, 0, .8, 49, OS)))); ni = una('hornacina', lambda: pinta(10, 31, lambda r, d: (r(0, 0, 10, 31, CREMA), arcoven(r, d, 2, 3, 6, 25, osc(CREMA, .8), osc(CREMA, .9), .8), r(2, 5, 1, 23, osc(CREMA, .62)), r(0, 29.4, 10, 1.6, osc(CREMA, .84)))))
    pi = una('pilastra', lambda: pinta(12, 58, lambda r, d: (revoque(r, 12, 58, 1.06), r(0, 0, .8, 58, osc(SALMON, 1.16)), r(11.2, 0, .8, 58, OS)))); ca = una('capitel', lambda: pinta(14, 7, lambda r, d: (r(0, 0, 14, 7, CREMA), r(0, 0, 14, 1, osc(CREMA, 1.1)), [(d.arc((x, 1.4, x + 4, 6), start=0, end=360, fill=osc(CREMA, .6)), r(x + 1.6, 3, 1, 3, osc(CREMA, .7))) for x in (.4, 5, 9.6)], r(0, 6.2, 14, .8, osc(CREMA, .7)))))
    for i, (a, w) in enumerate(PIL):
        esq = i in (0, 3); d1 = 11 if esq else 7; c = a + w / 2
        cj(a, a + w, 20, 71, -5, d1, SALMON, f=fu, s=fu); zocalo(a, a + w, -5, d1 + (3 if esq else 0), 0, 21, 2.6)
        cj(c - 5, c + 5, 27, 58, -6.6, -5, CREMA, f=ni); cj(c - 6.4, c + 6.4, 25, 27.4, -7.6, -5, osc(CREMA, .95)); fronton(c, 59.6, 13, 5, -7.2, -5)
        cj(a - .8, a + w + .8, 64.4, 66.4, -5.8, d1, CREMA); cornisa(a, a + w, 71, -5, d1 + 2, 5.4)
        cj(a, a + w, 84, 97, -5, d1 + 2, SALMON, f=una('dado', lambda: pinta(20, 13, lambda r, d: revoque(r, 20, 13, 1.04)))); cj(a - 1.2, a + w + 1.2, 97, 99.4, -6.2, d1 + 3, CREMA)
        e = c if not esq else c + (4 if i == 0 else -4) * -1; x0, x1 = (a + 1, a + 14) if i == 0 else (a + w - 14, a + w - 1) if i == 3 else (c - 6, c + 6)
        cj(x0, x1, 99, 157, -2.4, 9 if esq else 2.4, SALMON, f=pi, s=pi if esq else None); cj(x0 - 1, x1 + 1, 157, 164, -3.6, 10 if esq else 2.4, CREMA, f=ca, s=ca if esq else None); cj(x0 - 1, x1 + 1, 99, 102, -3.6, 10 if esq else 2.4, CREMA)
        cornisa(x0, x1, 165, -2.4, 10, 5, 9); cj(x0, x1, 174, 187, -1.6, 9, osc(SALMON, 1.05)); cj(x0 - 1, x1 + 1, 187, 189, -2.6, 10, CREMA)
    cornisa(-78, 78, 71, 0, D_ALA, 4.4); cornisa(-78, 78, 165, 2, 60, 4.4, 9)
    pre = pinta(156, 11, lambda r, d: (revoque(r, 156, 11, .98), r(0, 0, 156, 1.2, CREMA))); cj(-77, 77, 174, 185, 3, 60, SALMON, f=pre, s=una('pretil', lambda: pinta(58, 11, lambda r, d: (revoque(r, 58, 11, .98), r(0, 0, 58, 1.2, CREMA)))))
    [cj(s * 74 - 6, s * 74 + 6, 102, 157, D_ALA - 5, D_ALA + 2, SALMON, s=pi) for s in (-1, 1)]
def afiche(r, x, y, d):
    r(x, y, 17, 32, (196, 184, 150)); r(x + 1, y + 1, 15, 23, (70, 112, 156)); [d.line([(x + 8.5, y + 15), (x + 8.5 + math.cos(q) * 7, y + 15 - math.sin(q) * 13)], fill=(150, 190, 214)) for q in np.arange(.2, 3.1, .3)]; r(x + 1, y + 18, 15, 6, (210, 200, 176)); r(x + 6, y + 10, 5, 9, (222, 214, 200)); r(x + 2.5, y + 27, 12, .9, (80, 60, 40)); r(x + 4, y + 29, 9, .9, (80, 60, 40))
def cuerpo(s):
    """El cuerpo liso que hay atrás del pórtico, de cada lado (s: -1, el de Necochea): zócalo, cornisas y una ventanita arriba en cada cara."""
    a0, a1 = sorted((s * 76, s * ALA)); w, l = a1 - a0, D_NAVE - D_ALA
    def lisa(w, h, afi=False): return lambda r, d: (revoque(r, w, h, 1., juntas=h == 71), llueve(r, w, 1, 20, SALMON, int(w / 9)), r(0, 0, .8, h, osc(SALMON, 1.12)), afi and afiche(r, 4.5, 14, d))
    en(0, a0, D_ALA, lambda: (fr(0, 0, w, 71, 0, pinta(w, 71, lisa(w, 71, s < 0))), fr(0, 84, w, 80, 0, pinta(w, 80, lisa(w, 80))), edicula(w / 2 + s * 1.5, 116)))
    en(-s, s * ALA, D_NAVE if s < 0 else D_ALA, lambda: (fr(0, CALLE, l, 71 - CALLE, 0, pinta(l, 71 - CALLE, lisa(l, 71))), fr(0, 84, l, 80, 0, pinta(l, 80, lisa(l, 80))), edicula(l / 2, 116))) if s < 0 else en(-1, ALA, D_ALA, lambda: (fr(0, 0, l, 71, 0, liso(SALMON)), fr(0, 84, l, 80, 0, liso(SALMON))))
    zocalo(a0, a1, D_ALA, D_NAVE + 1, CALLE if s < 0 else 0, 18); cornisa(a0, a1, 71, D_ALA, D_NAVE + 2, 4.4); cj(a0 - 1.6, a1 + 1.6, 96, 99.4, D_ALA - 1.6, D_NAVE + 1, CREMA); cornisa(a0, a1, 160, D_ALA, D_NAVE + 2, 4.4, 8); cj(a0 + 1, a1 - 1, 168, 178, D_ALA + 1, D_NAVE, osc(SALMON, .98)); cj(a0, a1, 178, 180, D_ALA, D_NAVE + 1, CREMA)
def nave():
    """La pared larga de Necochea: lisa, con el borde crema, y los contrafuertes de tres escalones que terminan en un dado. En un paño, la puerta con su frontón."""
    A, T, B0 = -ALA + 3, 62, CALLE; L_ = PANO * PANOS; al = T - B0
    def pano(puerta):
        def p(r, d):
            revoque(r, PANO, al); llueve(r, PANO, 5, 30, SALMON, 4); r(0, 0, PANO, 3.4, CREMA); r(0, 3.4, PANO, .8, OS); r(0, al - 24, PANO, 24, osc(CREMA, .9)); r(0, al - 25, PANO, 1.6, CREMA); [r(azar(0, PANO), al - azar(1, 14), azar(2, 7), azar(1, 3), osc(CREMA, .78)) for _ in range(14)]
        return pinta(PANO, al, p)
    TP = [pano(0) for _ in range(3)]; fu = pinta(9, 40, lambda r, d: (revoque(r, 9, 40, 1., osc(CREMA, .96)), r(8.2, 0, .8, 40, osc(CREMA, .74)), llueve(r, 9, 2, 26, CREMA, 2))); ba = pinta(12, 22 - B0, lambda r, d: (revoque(r, 12, 22 - B0, .9, CREMA), r(0, 20, 12, .8, osc(CREMA, .7)), [r(azar(0, 11), azar(20, 40), 3, 2, osc(CREMA, .76)) for _ in range(8)]))
    def linea(): # de izquierda a derecha, mirándola de frente: el último paño es el que toca el cuerpo de la esquina
        for i in range(PANOS):
            x, n = (PANOS - 1 - i) * PANO, i; fr(x, B0, PANO, al, 0, TP[i % 3]); c = x if i < PANOS else 0
            cj(c - 6, c + 6, B0, 22, -8, 0, osc(CREMA, .9), f=ba, s=ba); cj(c - 6.8, c + 6.8, 22, 24, -8.8, 0, CREMA); cj(c - 4.5, c + 4.5, 24, 58, -5.4, 0, osc(CREMA, .96), f=fu, s=fu)
            cara(((c - 4.5) * U, Y(64), 0), ((c + 4.5) * U, Y(64), 0), ((c - 4.5) * U, Y(58), -5.4 * U), ((c + 4.5) * U, Y(58), -5.4 * U), (0, -.67, -.74), liso(CREMA), mate); cj(c - 5, c + 5, 60, 74, -2.4, 6, osc(CREMA, .95)); cj(c - 6, c + 6, 74, 76, -3.4, 7, CREMA)
        # la puerta del costado
        c = (PANOS - 1 - PUERTA + .5) * PANO; b = B0 + 7; al_ = 50
        pu = pinta(18, 36, lambda r, d: (arcoven(r, d, 0, 0, 18, 36, PU_, PU_, 0), [r(x, 8, .7, 28, osc(PU_, .55)) for x in (4.4, 13)], r(8.6, 1, .8, 36, osc(PU_, .45)), [r(x, y, 5.4, 7, osc(PU_, 1.34)) for x in (2, 10.6) for y in (12, 22)], r(11, 21, 1, 2, (178, 160, 110))))
        ma = pinta(28, 46, lambda r, d: (r(0, 0, 28, 46, osc(CREMA, .98)), r(0, 0, .8, 46, osc(CREMA, 1.1)), r(27.2, 0, .8, 46, osc(CREMA, .72)), d.arc((3, 6, 25, 28), start=180, end=360, fill=osc(CREMA, .72)), d.pieslice((5, 8, 23, 26), start=180, end=360, fill=(0, 0, 0, 0)), r(5, 17, 18, 30, (0, 0, 0, 0))))
        fr(c - 14, b, 28, 46, -4, ma); hueco(c, 9, b, b + 38, -4, -.6, osc(CREMA, .82), osc(CREMA, .78)); fr(c - 9, b, 18, 36 + 2, -.4, pu); cj(c - 14, c - 13.9, b, b + 46, -4, 0, osc(CREMA, .9)); cj(c + 13.9, c + 14, b, b + 46, -4, 0, osc(CREMA, .8)); cj(c - 15.4, c + 15.4, b + 46, b + 48, -5.4, 0, CREMA); fronton(c, b + 49.6, 31, 10, -5, 0)
        for i in range(3): h = 7 / 3; cj(c - 15 - i * 3, c + 15 + i * 3, B0, B0 + 7 - i * h, -9 - i * 4.4, 0, osc((138, 128, 120), 1.02), t=liso((196, 186, 170)))
        caja((c - 19) * U, Y(b + 36), 7, 9, -6 * U, -2 * U, (255, 206, 128), m=(1.2, 0, 0, 0))
    en(1, A, D_NAVE + L_, linea)
    # el techo de la nave del costado y la del medio, más alta y también lisa
    te = una('tejas', lambda: tex(120, 40, lambda r, d: [(r(q, 0, 9, 40, osc((148, 84, 60), azar(.8, 1.1))), r(q + 8, 0, 2, 40, (84, 46, 36)), [r(q, y, 9, 1, (96, 54, 42)) for y in range(5, 40, 8)]) for q in range(0, 120, 10)])); li = una('alta', lambda: pinta(66, 30, lambda r, d: (revoque(r, 66, 30, .95), r(0, 0, 66, 2.6, CREMA), r(0, 2.6, 66, .8, OS), llueve(r, 66, 4, 16, SALMON, 5))))
    def arriba():
        for i in range(PANOS * 2 // 3): x = i * 66; cara((x * U, Y(78), 44 * U), ((x + 66) * U, Y(78), 44 * U), (x * U, Y(63), 5 * U), ((x + 66) * U, Y(63), 5 * U), (0, -.93, -.36), te, (0, .2, 1, .3)); fr(x, 78, 66, 30, 44, li)
        cj(0, L_, 108, 110.4, 42, 50, CREMA)
    en(1, A, D_NAVE + L_, arriba)
def escalinata():
    """Los siete escalones de piedra, que dan la vuelta en la esquina y terminan contra el cuerpo de atrás, con su baranda baja de piedra en rampa."""
    N, F = 7, D_ALA * U; ms = (0, .1, 1, .1)
    for i in range(N):
        r_ = 34 + i * 3; x0, x1, z0 = -84 * U - i * 13, 90 * U + i * 2, -32 - i * 12; y0, h = G - ALTO + i * ALTO / N, ALTO / N; k = osc((138, 128, 120), azar(.96, 1.03)); kt = liso(osc((206, 196, 180), azar(.96, 1.03))); kc = liso(k)
        caja(x0 + r_, y0, x1 - x0 - r_, h, z0, F if i == 0 else z0 + r_, k, f=kc, t=kt, m=ms); caja(x0, y0, r_, h, z0 + r_, F, k, f=kc, s=kc, t=kt, m=ms); i and caja(x0 + r_, y0, 24, h, z0 + r_, F, k, t=kt, m=ms)
        for j in range(8): # el cuarto de vuelta
            e, f = math.pi + j / 16 * math.pi, math.pi + (j + 1) / 16 * math.pi; P = lambda v, y: (x0 + r_ + math.cos(v) * r_, y, z0 + r_ + math.sin(v) * r_); q = (e + f) / 2; c = (x0 + r_, y0, z0 + r_)
            cara(P(e, y0), P(f, y0), P(e, y0 + h), P(f, y0 + h), (math.cos(q), 0, math.sin(q)), kc, ms, (0, 0, 8, 5)); cara(P(e, y0), P(f, y0), c, c, (0, -1, 0), kt, ms, (0, 0, 8, 8))
    x0, x1 = -84 * U - 6 * 13 - 14, -84 * U; k = (150, 140, 130); y = lambda b: G - b # la rampa baja del costado
    for z, n in ((F - 12, -1), (F + 2, 1)): cara((x0, y(4), z), (x1, y(ALTO + 5), z), (x0, y(0), z), (x1, y(0), z), (0, 0, n), liso(k), mate)
    cara((x0, y(4), F + 2), (x1, y(ALTO + 5), F + 2), (x0, y(4), F - 12), (x1, y(ALTO + 5), F - 12), (-.4, -.9, 0), liso(osc(k, 1.2)), mate)

def basilica(corta, x, z, giro=0):
    """La pone con el medio del frente en (x, z). giro -1: Necochea de frente, y el pórtico queda a la derecha, de perfil."""
    def todo(): l = GRUPOS.pop('_basilica', []); assert not l; antes = _g[0]; grupo('_basilica'); portico(); cuerpo(-1); cuerpo(1); nave(); escalinata(); grupo(antes); return GRUPOS.pop('_basilica')
    for q in _pasa(una('basilica', todo), giro, x, z): corta(float(q[:, 0].mean())); GRUPOS.setdefault(_g[0], []).append(q)

def muestra(carpeta):
    """Láminas de día, para compararla con las fotos."""
    import bpy, horno
    from comun import B, E
    nuevo(1861); basilica(lambda x: grupo('todo'), 0, 0); plano((-900, G, 1500), (2400, 0, 0), (0, 0, -2400), (0, -1, 0), (168, 150, 124), mate); l = GRUPOS['todo']; print('caras', len(l), 'fila', int(__import__('formas')._alto.max()))
    Image.fromarray(AT, 'RGBA').save('/tmp/atlas-b3d.png'); im = bpy.data.images.load('/tmp/atlas-b3d.png'); mapa = bpy.data.images.new('luz', 8, 8); horno.malla('basilica', l, np.zeros((len(l), 6, 2)), horno.material(im, mapa), LADO, 8, 8)
    sol = bpy.data.lights.new('sol', 'SUN'); sol.energy = 4.2; sol.angle = .02; so = bpy.data.objects.new('sol', sol); E.collection.objects.link(so); so.rotation_mode = 'QUATERNION'; from mathutils import Vector; so.rotation_quaternion = Vector(B(.5, 1.1, 1.)).to_track_quat('-Z', 'Y') if False else (Vector(B(60, 120, 90)) - Vector(B(0, 0, 0))).to_track_quat('-Z', 'Y')
    w = bpy.data.worlds.new('dia'); w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (.5, .66, .9, 1); w.node_tree.nodes['Background'].inputs[1].default_value = .75; E.world = w
    E.render.engine = 'CYCLES'; E.cycles.device = 'CPU'; E.cycles.samples = int(os.environ.get('MUESTRAS', 12)); E.cycles.use_denoising = False; E.cycles.transparent_max_bounces = 24; E.view_settings.view_transform = 'Standard'; E.render.resolution_x, E.render.resolution_y = 960, 640
    ca = bpy.data.cameras.new('c'); co = bpy.data.objects.new('c', ca); E.collection.objects.link(co); E.camera = co; ca.clip_end = 1e5
    pide = sys.argv[2:]
    for n, p, q, lente in (('esquina', (-420, 150, -520), (-30, 30, 30), 28), ('cerca', (-430, 140, -250), (-90, 70, 60), 22), ('frente', (0, 120, -900), (20, 30, 0), 40), ('costado', (-1050, 120, 420), (0, 60, 420), 26), ('alto', (-900, -420, -700), (0, 60, 260), 30)):
        if pide and n not in pide: continue
        P, Q = Vector(B(*p)), Vector(B(*q)); co.location = P; co.rotation_mode = 'QUATERNION'; co.rotation_quaternion = (Q - P).to_track_quat('-Z', 'Y'); ca.lens = lente; E.render.filepath = f'{carpeta}/{n}.png'; bpy.ops.render.render(write_still=True)
    bpy.ops.wm.save_as_mainfile(filepath=f'{carpeta}/basilica.blend', compress=True)
if __name__ == '__main__': os.makedirs(sys.argv[1], exist_ok=True); muestra(sys.argv[1])
