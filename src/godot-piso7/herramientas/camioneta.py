"""La camioneta de los voluntarios (Cap. 5), copiada de la foto que pasó Cris: una todoterreno de dos puertas de fines de los setenta, levantada, azul
marino, con las franjas del amarillo al bordó entre dos molduras cromadas, el techo negro atrás con su ventana grande y las cubiertas de tacos con letras
blancas. Mide 120 de largo y 56 de alto. La usan modelar_cap5.py y modelar_viaje.py."""
import math
import numpy as np
from formas import *

L, W, ALTO, RADIO = 120, 24, 57, 13
EJES = (30, 97) ## a qué distancia de la cola va cada rueda
AZUL, NEGRO, CROMO, GRIS, GOMA = (30, 48, 92), (34, 36, 42), (196, 200, 206), (96, 106, 124), (26, 26, 30)
FRANJAS = [(244, 170, 58)] * 2 + [(236, 118, 44)] * 2 + [(206, 66, 48)] * 2 + [(136, 46, 58), (76, 40, 62)]
NAR, ROJA, LUZ = (244, 128, 40), (190, 40, 38), (255, 244, 208)
PERFIL = [(0, 20), (0, 41), (7, 55), (14, 57), (52, 57), (72, 56), (84, 41), (118, 38), (120, 36), (120, 22)] ## el contorno de costado, de la cola a la trompa: (largo, altura)


def costado_(rota):
    """El costado, con la trompa a la derecha. Lo que no se pinta queda abierto: por las ventanillas se ve a los que van adentro."""
    def p(r, d):
        y = lambda h: ALTO - h
        d.polygon([(0, y(41)), (84, y(42)), (118, y(39)), (119, y(36)), (119, y(20)), (0, y(20))], fill=AZUL)
        d.polygon([(0, y(41)), (6, y(55)), (13, y(57)), (53, y(57)), (53, y(41))], fill=NEGRO)
        d.polygon([(50, y(41)), (54, y(57)), (72, y(56)), (84, y(42))], fill=AZUL)
        r(14, 0, 38, 1, osc(NEGRO, 1.7)); d.line([(54, 0), (72, 1)], fill=osc(AZUL, 1.7)); d.line([(73, 2), (84, 14)], fill=osc(AZUL, 1.4))
        r(1, y(41), 83, 1, osc(AZUL, 1.55)); d.line([(84, y(41)), (118, y(38))], fill=osc(AZUL, 1.75)); d.line([(84, y(40)), (118, y(37))], fill=osc(AZUL, 1.3)); r(1, y(40), 83, 1, osc(AZUL, 1.2))
        # la moldura de arriba, las franjas, la de abajo y el zócalo gris
        r(0, y(36), 119, 1, CROMO); r(0, y(35), 119, 1, osc(AZUL, .6)); r(0, y(34), 119, 1, osc(CROMO, .8))
        for i, k in enumerate(FRANJAS): r(0, y(33) + i, 119, 1, k)
        r(0, y(25), 119, 1, CROMO); r(0, y(24), 119, 3, GRIS); r(0, y(22), 119, 1, osc(GRIS, 1.2)); r(0, y(21), 119, 2, osc(GRIS, .6))
        for e in EJES: # el guardabarros: la moldura lo rodea, y la boca queda abierta
            d.ellipse((e - 21, y(13) - 21, e + 21, y(13) + 21), fill=CROMO); d.ellipse((e - 20, y(13) - 20, e + 20, y(13) + 20), fill=osc(AZUL, .85)); d.ellipse((e - 17, y(13) - 17, e + 17, y(13) + 17), fill=(0, 0, 0, 0))
        # las ventanas con su marco cromado; la de atrás, grande y redondeada
        d.rounded_rectangle((9, y(54), 48, y(43)), 4, fill=CROMO); d.rounded_rectangle((10, y(53), 47, y(44)), 3, fill=(0, 0, 0, 0)); d.polygon([(9, y(54)), (13, y(54)), (9, y(47))], fill=NEGRO)
        d.polygon([(57, y(54)), (71, y(54)), (81, y(43)), (57, y(43))], fill=osc(CROMO, .85)); d.polygon([(58, y(53)), (70, y(53)), (79, y(44)), (58, y(44))], fill=(0, 0, 0, 0)); r(73, y(50), 1, 7, osc(CROMO, .85))
        for a, b in ((13, 17), (15, 19), (40, 43)): d.line([(a + 6, y(52)), (b - 3, y(45))], fill=(120, 142, 166)) # el reflejo
        d.line([(63, y(52)), (60, y(46))], fill=(120, 142, 166))
        for a in (55, 85): r(a, y(42), 1, 21, osc(AZUL, .45)) # la puerta
        r(58, y(39), 5, 1, CROMO); r(59, y(38), 3, 1, osc(AZUL, .5)); r(88, y(40), 7, 3, NEGRO); r(89, y(39), 5, 1, CROMO); r(91, y(38), 2, 1, ROJA)
        r(112, y(35), 6, 2, NAR); r(1, y(35), 3, 2, ROJA); d.ellipse((5, y(31), 9, y(27)), outline=(150, 60, 48))
        if rota: # la trompa hundida, el vidrio astillado y los raspones
            d.polygon([(119, y(38)), (119, y(20)), (110, y(20)), (114, y(27)), (108, y(33)), (113, y(39))], fill=(0, 0, 0, 0))
            for _ in range(11): a, b = azar(88, 112), azar(18, 34); d.line([(a, b), (a + azar(-14, 6), b + azar(-3, 4))], fill=elige([osc(AZUL, .5), osc(AZUL, 1.5), (120, 124, 130)]))
            d.line([(60, y(53)), (66, y(48)), (62, y(44))], fill=(206, 216, 224)); d.line([(66, y(48)), (74, y(46))], fill=(206, 216, 224))
    return p


def trompa(rota):
    """De frente: el marco cromado con la parrilla negra, los faros cuadrados y los giros naranjas debajo."""
    def p(r, d):
        w = W * 2; r(0, 0, w, 18, AZUL); r(0, 0, w, 2, osc(AZUL, 1.5)); [r(a, 1, 2, 1, CROMO) for a in (13, 19, 26, 32)]
        r(1, 3, w - 2, 13, CROMO); r(2, 4, w - 4, 11, (28, 28, 32)); r(12, 4, 1, 11, CROMO); r(w - 13, 4, 1, 11, CROMO)
        for a in range(15, w - 14, 4): r(a, 5, 1, 9, (74, 76, 82))
        for b in (7, 10, 13): r(14, b, w - 28, 1, (74, 76, 82))
        for a in (4, w - 11): r(a, 5, 7, 6, (30, 32, 36) if rota else LUZ); r(a - 1, 12, 9, 3, NAR)
        if rota: [d.line([(azar(8, 40), 3), (azar(8, 40), 16)], fill=(12, 12, 14)) for _ in range(7)]
    return p


def cola(r, d):
    w = W * 2; r(0, 0, w, 35, AZUL); r(0, 0, w, 16, NEGRO); d.rounded_rectangle((6, 3, w - 7, 14), 2, fill=(50, 62, 78)); d.line([(12, 13), (18, 4)], fill=(120, 142, 166)); r(0, 16, w, 1, osc(AZUL, 1.5))
    r(6, 21, w - 12, 1, CROMO); r(6, 31, w - 12, 1, CROMO); [r(6, 23 + i, w - 12, 1, k) for i, k in enumerate(FRANJAS)]
    for a in (1, w - 5): r(a, 20, 4, 10, ROJA); r(a, 27, 4, 3, (232, 226, 210))


def rueda_():
    def p(r, d):
        c = RADIO; d.ellipse((0, 0, 25, 25), fill=GOMA)
        for i in range(20): # los tacos: el borde no es liso
            a = i / 20 * math.tau; r(round(c - .5 + math.cos(a) * 12.4), round(c - .5 + math.sin(a) * 12.4), 1, 1, (58, 58, 64) if i % 2 else (0, 0, 0, 0))
        d.ellipse((4, 4, 21, 21), fill=(40, 40, 46))
        for a in list(np.arange(3.8, 5.7, .15)) + list(np.arange(.8, 2.4, .15)): r(round(c - .5 + math.cos(a) * 9.2), round(c - .5 + math.sin(a) * 9.2), 1, 1, (206, 206, 200)) # las letras
        d.ellipse((6, 6, 19, 19), fill=(214, 218, 224)); d.ellipse((7, 7, 18, 18), fill=(150, 156, 166)); d.ellipse((8, 8, 17, 17), fill=(196, 202, 210))
        for i in range(6): a = i / 6 * math.tau + .3; r(round(c - .5 + math.cos(a) * 3.8) - .5, round(c - .5 + math.sin(a) * 3.8), 2, 1, (60, 64, 74))
        r(11, 11, 4, 4, (232, 236, 240)); r(12, 12, 2, 2, (84, 88, 98))
    return tex(RADIO * 2, RADIO * 2, p, 0)


def camioneta(x, z, nombre, rota=False, giro=0., m=(0, .3, 1, .2)):
    """Arma la camioneta con el medio en (x, z). Quedan tres grupos: nombre (la carrocería), nombre + '-r0' (las ruedas de atrás) y '-r1' (las de adelante),
    para que giren y se muevan aparte. Devuelve los pivotes. rota: chocada. giro: mirándola desde arriba."""
    c, s = math.cos(giro), math.sin(giro); C = lambda a, h, b: (x + (a - L / 2) * c - b * s, G - h, z + (a - L / 2) * s + b * c); N = lambda a, b, h=0.: (a * c - b * s, -h, a * s + b * c)
    grupo(nombre); T = tex(L, ALTO - 19, costado_(rota), .015)
    for b, n in ((-W, -1), (W, 1)): cara(C(0, ALTO, b), C(L, ALTO, b), C(0, 19, b), C(L, 19, b), N(0, n), T, m)
    def franja(a, h, a1, h1, k, w=W, mm=m): # una chapa que va de lado a lado
        u = np.array([a1 - a, h1 - h], float); u /= np.linalg.norm(u); cara(C(a, h, w), C(a1, h1, w), C(a, h, -w), C(a1, h1, -w), N(-u[1], 0, u[0]), liso(k), mm, (0, 0, 16, 16))
    for (a, h), (a1, h1), k in zip(PERFIL[1:], PERFIL[2:], (None, NEGRO, NEGRO, AZUL, None, AZUL, AZUL)):
        if k: franja(a, h, a1, h1, k)
    pb = tex(W * 2, 18, lambda r, d: (r(0, 0, W * 2, 18, AZUL), d.rectangle((3, 2, W * 2 - 4, 16), fill=(0, 0, 0, 0)), [d.line([(q, 15), (q + 8, 3)], fill=(130, 150, 172)) for q in (7, 10, 34)], r(8, 16, 14, 1, NEGRO), r(26, 16, 14, 1, NEGRO)), .01) # el parabrisas
    cara(C(72, 56, W), C(72, 56, -W), C(84, 42, W), C(84, 42, -W), N(.76, 0, .65), pb, m)
    ct = tex(W * 2, 35, cola, .015); cara(C(7, 55, W), C(7, 55, -W), C(0, 41, W), C(0, 41, -W), N(-.9, 0, .4), ct, m, (0, 0, W * 2, 15)); cara(C(0, 41, W), C(0, 41, -W), C(0, 20, W), C(0, 20, -W), N(-1, 0), ct, m, (0, 15, W * 2, 20))
    ft = tex(W * 2, 18, trompa(rota), .015); a = 112 if rota else L; cara(C(a, 38, W), C(a, 38, -W), C(a, 20, W), C(a, 20, -W), N(1, 0), ft, m)
    if not rota:
        for b in (-16.5, 16.5): cara(C(L + .4, 33, b + 3.5), C(L + .4, 33, b - 3.5), C(L + .4, 27, b + 3.5), C(L + .4, 27, b - 3.5), N(1, 0), liso(LUZ), (1.7, 0, 0, 0))
    def bloque(a0, a1, h0, h1, b0, b1, k, mm=m): # una caja en el eje de la camioneta
        for b, n in ((b0, -1), (b1, 1)): cara(C(a0, h1, b), C(a1, h1, b), C(a0, h0, b), C(a1, h0, b), N(0, n), liso(k), mm, (0, 0, 16, 16))
        for q, n in ((a0, -1), (a1, 1)): cara(C(q, h1, b0), C(q, h1, b1), C(q, h0, b0), C(q, h0, b1), N(n, 0), liso(osc(k, .85)), mm, (0, 0, 16, 16))
        cara(C(a0, h1, b1), C(a1, h1, b1), C(a0, h1, b0), C(a1, h1, b0), N(0, 0, 1), liso(osc(k, 1.12)), mm, (0, 0, 16, 16))
    t = lambda p, q, g, k: tubo(C(*p), C(*q), g, k)
    f = 111 if rota else L; bloque(f, f + 5, 17 - rota * 3, 24 - rota * 3, -W - 1, W + 1, CROMO); bloque(-4, 0, 18, 23, -W - 1, W + 1, CROMO) # los paragolpes, con el filo de abajo en sombra
    bloque(f, f + 5.2, 17 - rota * 3, 19 - rota * 3, -W - 1.2, W + 1.2, (104, 110, 122)); bloque(f + .2, f + 5.4, 21 - rota * 3, 22 - rota * 3, -W - 1.2, W + 1.2, (236, 240, 244)); bloque(-4.2, 0, 18, 19.6, -W - 1.2, W + 1.2, (104, 110, 122))
    bloque(4, 114, 15, 20, -11, 11, (36, 36, 42), (0, 0, 1, .2)); bloque(8, 112, 20, 30, -W + 5, W - 5, (20, 20, 24), (0, 0, 1, 0)) # el chasis y el fondo oscuro de los guardabarros
    for e in EJES:
        t((e, 13, -W), (e, 13, W), 1.6, (58, 60, 66)); bloque(e - 4, e + 4, 9, 17, -5, 5, (48, 50, 56)); [t((e + q, 14, -17), (e + q * .4, 27, -17), .8, (120, 124, 132)) for q in (-5, 5)]
    t((8, 15, -19), (-3, 14, -20), 1.2, (150, 154, 160)) # el escape
    bloque(56, 66, 30, 48, -20, -5, (54, 46, 44), (0, 0, 1, .2)); bloque(56, 66, 30, 48, 5, 20, (54, 46, 44), (0, 0, 1, .2)); bloque(16, 28, 30, 45, -20, 20, (54, 46, 44), (0, 0, 1, .2)); t((74, 40, 8), (71, 47, 8), .8, (22, 22, 26)); bloque(74, 82, 34, 43, -W + 1, W - 1, (30, 30, 36), (0, 0, 1, 0)) # los asientos, el volante y el tablero
    for b in (-W, W):
        g = math.copysign(1, b); bloque(76, 80, 43, 49, min(b + g * 3, b + g * 8), max(b + g * 3, b + g * 8), CROMO); t((78, 44, b + g * 5), (75, 38, b), .6, CROMO) # el espejo, con su brazo
    if not rota: t((88, 41, -W + 4), (85, 60, -W + 4), .4, (30, 30, 34)) # la antena
    plano(C(2, .4, W), (np.array(C(118, 0, 0)) - C(2, 0, 0)), (np.array(C(0, 0, -W)) - C(0, 0, W)), (0, -1, 0), (18, 19, 24), (0, 0, 1, 0)) # lo que tapa del piso
    ru, piv = rueda_(), {nombre: (x, 0, z)}
    for i, e in enumerate(EJES):
        g = f'{nombre}-r{i}'; grupo(g); piv[g] = (C(e, 0, 0)[0], G - RADIO, C(e, 0, 0)[2]); chata = 3 if rota and i else 0
        P = lambda a, b, r_=RADIO: C(e + math.cos(a) * r_, RADIO + math.sin(a) * r_ - chata, b)
        for b in (-1, 1):
            f0, f1 = b * (W + 2), b * (W - 8)
            cara(C(e - RADIO, 26, f0), C(e + RADIO, 26, f0), C(e - RADIO, 0, f0), C(e + RADIO, 0, f0), N(0, b), ru, (0, .2, 1, .1)); cara(C(e - RADIO, 26, f1), C(e + RADIO, 26, f1), C(e - RADIO, 0, f1), C(e + RADIO, 0, f1), N(0, -b), ru, (0, 0, 1, 0))
            for q in range(14): # la banda de rodamiento
                a0, a1 = q / 14 * math.tau, (q + 1) / 14 * math.tau; me = (a0 + a1) / 2; cara(P(a0, f0), P(a1, f0), P(a0, f1), P(a1, f1), N(math.cos(me), 0, math.sin(me)), liso(GOMA if q % 2 else (52, 52, 58)), (0, 0, 1, 0), (0, 0, 6, 10))
    return piv
