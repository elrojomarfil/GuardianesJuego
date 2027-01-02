"""La cuadra de España al 1200, de Espejo al ex Banco Hipotecario, en el orden de verdad (Cris, 31/12/2026, y sus capturas): el hotel de la esquina, España 1224, que es donde viven
Josefa y Espe, un edificio con negocios abajo, el gremio, el súper con el edificio de vidrio arriba, y un paredón con portón. Los tres primeros se modelan acá, de las fotos (el hotel, y las esquinas de Espejo que están más abajo, de las de Panoramax de enero de 2025, mirándolas: no se copió ninguna imagen); los demás son los
frentes de siempre (frentes.py). Los nombres de los carteles son inventados. Metros; cada edificio se piensa de frente, con x de sur a norte y la vereda hacia +z."""
from ciudad import *

class aparte:
    """Lo que se arma acá adentro tira sus propios dados, y el azar de afuera sigue como si hubiera gastado los mismos que antes: así un edificio nuevo no cambia nada de los demás."""
    def __init__(s, semilla, gasta=0, medio=None): s.d = (semilla, gasta, medio) # medio: la mitad del último dado, si sobró
    def __enter__(s): s.antes = R.bit_generator.state; R.bit_generator.state = np.random.default_rng(s.d[0]).bit_generator.state
    def __exit__(s, *_): R.bit_generator.state = s.antes; s.d[1] and R.bit_generator.advance(s.d[1]); R.bit_generator.state = {**R.bit_generator.state, **({'has_uint32': 1, 'uinteger': s.d[2]} if s.d[2] else {})}
def hueco(x, y, w, a, luz_=False, corrida=.0):
    """La ventana del hotel: apaisada, marco blanco, dos hojas y a veces la cortina."""
    caja(x, y, .03, w + .14, a + .14, .1, 'blanco', lados='tfdip'); caja(x, y + .07, .05, w, a, .08, 'luzc' if luz_ else 'noche', lados='f'); caja(x, y + .07, .08, .06, a, .06, 'blanco', lados='f')
    if corrida: caja(x - w / 2 + corrida / 2, y + .07, .07, corrida, a, .07, 'tela', lados='f')
LETRAS.update(U='1001 1001 1001 1001 1001 0110'.split(), Y='101 101 101 010 010 010'.split())
def hotel(w=21., f=15., pisos_=9):
    """El hotel, de las fotos de enero de 2025: pisos de laja gris clara en franjas lisas, cada una un poco más salida abajo; ventanas chicas y apaisadas. La planta baja, toda de vidrio
    y metida para adentro en las dos calles, con una columna redonda en la esquina y las letras sueltas sobre la viga."""
    PB, P, ME = 4.1, 2.6, 1.6; alto = PB + pisos_ * P; en('techos'); caja(w / 2, PB, -f / 2, w, alto - PB, f, 'laja', tapa='membrana'); en('frente'); caja(w / 2 + ME / 2, 0, -f / 2 - ME / 2, w - ME, PB, f - ME, 'rev_gris', lados='bi')
    en('techos'); caja(w / 2, alto, -.12, w, .7, .24, 'laja', tapa='cemento'); caja(.12, alto, -f / 2, .24, .7, f, 'laja', tapa='cemento'); caja(w - .12, alto, -f / 2, .24, .7, f, 'laja', tapa='cemento'); terraza(w, alto, f); caja(w * .4, alto, -f * .55, 5., 2.6, 4., 'rev_gris', tapa='membrana')
    for lado in (0, 1): # la cara de España y la de Espejo
        with (con(0, 0, 0) if lado == 0 else con(0, -f, -90)):
            L = w if lado == 0 else f; n = 6 if lado == 0 else 4; en('techos')
            for p in range(pisos_):
                y = PB + p * P; caja(L / 2, y, .07, L + (.14 if lado == 0 else 0), 1.02, .14, 'laja', tapa='cemento', lados='tfdi'); caja(L / 2, y - .03, .075, L, .05, .15, 'oscuro', lados='fp')
                for i in range(n): hueco((i + .5) * L / n, y + 1.12, 1.35, .95, R.random() < .05, azar(.35, .9) if R.random() < .6 else 0.)
            en('frente'); caja(L / 2 + (ME / 2 if lado == 0 else -ME / 2), 0, -ME, L - ME, 3.1, .1, 'vidriera', lados='f'); caja(L / 2, 3.1, -.35, L, PB - 3.1, .7, 'marron', lados='fp'); caja(L / 2, 3.08, -ME / 2, L, .05, ME, 'cementoo', lados='p')
            [caja((ME if lado == 0 else 0) + i * (L - ME) / 9, 0, -ME + .07, .07, 3.1, .1, 'negro', lados='fdi') for i in range(10)]; letras('HOTEL CUYO', L * (.27 if lado == 0 else .5), 3.3, .06, .1, 'cromo')
            if lado == 0: [tubo((q, 0, -.45), (q, 3.1, -.45), .24, .24, 'cemento', 10) for q in (.5, w - .5)]; caja(L * .56, 2.45, -.1, 4., .16, 1.6, 'crema'); caja(L * .56, 0, -ME + .05, 2., 2.4, .1, 'noche', lados='f'); [caja(L * .56 + s, 0, -ME + .12, .07, 2.4, .08, 'cromo') for s in (-.5, .5)]; luz(L * .56, 2.3, .7, 'ffcf90', 1.3, 7., 'titila', .6)
            else: tubo((.5, 0, -.45), (.5, 3.1, -.45), .24, .24, 'cemento', 10)
    choca(w / 2, -f / 2, w, f)
def esquina(w=17.8, f=15., pisos_=7):
    """La esquina de enfrente del hotel, cruzando Espejo, de las fotos: hormigón a la vista, balcones de antepecho macizo en las puntas y parasoles verticales en el medio; abajo, la óptica y la farmacia."""
    PB, P = 5.2, 2.9; alto = PB + pisos_ * P; en('techos'); caja(w / 2, PB, -f / 2, w, alto - PB, f, 'hormigon', tapa='membrana'); caja(w / 2, alto, -.12, w, .8, .24, 'hormigon', tapa='cemento'); [caja(x, alto, -f / 2, .24, .8, f, 'hormigon', tapa='cemento') for x in (.12, w - .12)]; terraza(w, alto, f)
    for p in range(pisos_):
        y = PB + p * P; caja(w / 2, y - .1, .12, w, .26, .24, 'hormigon', tapa='cemento')
        for x0, x1, sale in ((.0, 6.6, .9), (13., w + .5, 1.3)): # los balcones
            c, L = (x0 + x1) / 2, x1 - x0; caja(c, y + .1, .03, L - .8, 2.2, .06, 'telao' if R.random() < .4 else 'noche', lados='f'); [caja(x0 + .4 + (L - .8) * q, y + .1, .06, .07, 2.2, .08, 'fierroc', lados='fd') for q in (0, .34, .67, 1)]; R.random() < .13 and (caja(c + L * .17, y + .1, .05, L * .27, 2.2, .06, 'luzc', lados='f'), luz(c + L * .17, y + 1.3, 1., 'ffb868', .6, 4.5, halo=.5))
            caja(c, y - .1, sale / 2, L, .2, sale, 'hormigon', tapa='cementoo'); caja(c, y, sale - .07, L, .95, .14, 'hormigon', tapa='cemento'); [caja(q, y, sale / 2, .14, .95, sale, 'hormigon', tapa='cemento') for q in (x0 + .07, x1 - .07)]; R.random() < .6 and aire(x0 + azar(.8, 1.6), y + .1, .1)
        caja(9.8, y + .5, .03, 6.2, 1.9, .06, 'noche', lados='f'); [caja(6.9 + i * .58, y + .16, .16, .15, 2.48, .3, 'cemento', giro=18) for i in range(11)]
    en('frente'); caja(w / 2, 0, -f / 2 - .2, w, PB, f - .4, 'rev_gris', lados='fbdi'); caja(w / 2, PB - .5, -.05, w, .5, .4, 'hormigon'); [caja(x, 0, -.1, .5, PB - .4, .5, 'hormigon') for x in (.25, 3.3, 10.2, w - .25)]
    caja(1.8, 0, -.12, 2.5, 3.2, .1, 'marron'); [caja(.7 + i * .31, 0, -.05, .05, 3.2, .05, 'oscuro', lados='f') for i in range(8)]
    with con(0, -.2): persiana(6.75, 6.3, 2.9); vidriera(14., 6.6, 2.7, .25)
    cartel('ÓPTICA', 6.75, 3.1, 6.5, 1., '26386e', 'f0f0f4', 19, z=.3); cartel('FARMACIA', 12.9, 3.05, 4.4, .95, '8c2430', 'f4ece8', 18, z=.34); caja(16.2, 3.05, .17, 2.4, .95, .34, 'blanco'); [caja(16.2, 3.05 + .475 - b / 2, .36, a, b, .04, 'luzv') for a, b in ((.66, .22), (.22, .66))]; luz(16., 3., 1.4, '60ffa0', .7, 5., 'titila', .8)
    choca(w / 2, -f / 2, w, f)
def vecino(w=6.5, f=15., pisos_=6):
    """El que sigue hacia el sur: balcones blancos de caño y un mercadito de cartel rojo."""
    PB, P = 4.2, 2.9; alto = PB + pisos_ * P; en('techos'); caja(w / 2, PB, -f / 2 - .6, w, alto - PB, f - 1.2, 'rev_crema', tapa='membrana'); caja(w / 2, alto, -.72, w, .7, .24, 'rev_crema', tapa='cemento'); terraza(w, alto, f)
    for p in range(pisos_):
        y = PB + p * P; caja(w / 2, y - .14, -.25, w, .2, 1.5, 'crema', tapa='cementoo'); caja(w / 2, y + .05, -1.16, w - 1.4, 2.1, .08, 'noche', lados='f'); caja(w * .3, y + .05, -1.1, 1.6, 2.1, .06, 'telao', lados='f'); [caja(w / 2, y + h, .44, w, .05, .05, 'blanco') for h in (.45, .92)]; [caja(.06 + i * (w - .12) / 6, y + .06, .44, .05, .9, .05, 'blanco', lados='fd') for i in range(7)]
    en('frente'); caja(w / 2, 0, -f / 2, w, PB, f, 'rev_crema', lados='fbdi'); persiana(w / 2, w - 1.2, 2.8); cartel('MERCADITO', w / 2, 3.1, w - .4, .85, '9c2a28', 'f4e8d0', 17, z=.34); choca(w / 2, -f / 2, w, f)
def espejo_(w=18.2, f=14., pisos_=6):
    """Espejo, pegado al hotel, de las fotos: blanco, con los balcones metidos en el medio y ventanas corridas en los costados; abajo, negocios chicos y una verdulería."""
    PB, P, H = 4., 2.85, 1.2; alto = PB + pisos_ * P; en('techos'); caja(w / 2, PB, -f / 2 - H / 2, w, alto - PB, f - H, 'rev_blanco', tapa='membrana'); caja(w / 2, alto, -.12, w, .7, .24, 'rev_blanco', tapa='cemento'); [caja(x, alto, -f / 2, .24, .7, f, 'rev_blanco', tapa='cemento') for x in (.12, w - .12)]; terraza(w, alto, f)
    for x0, x1 in ((0., 4.2), (13.6, w)): caja((x0 + x1) / 2, PB - .3, -H / 2, x1 - x0, alto - PB + .3, H, 'rev_blanco', lados='fdi')
    caja(8.9, PB - .3, -H / 2, .4, alto - PB + .3, H, 'rev_blanco', lados='fdi'); caja(8.9, alto - .2, -H / 2, 9.4, .2, H, 'cemento')
    for p in range(pisos_):
        y = PB + p * P
        for c, L in ((2.1, 3.), (15.9, 3.)): caja(c, y + 1., .02, L + .12, 1.2, .08, 'blanco'); caja(c, y + 1.06, .04, L, 1.08, .08, 'luzc' if (p, c) == (3, 2.1) else 'noche', lados='f'); R.random() < .6 and caja(c - L / 4, y + 1.06, .06, L / 2, azar(.5, 1.08), .08, 'telao', lados='f'); caja(c, y + 1.06, .07, .06, 1.08, .06, 'fierroc', lados='f')
        for c in (6.55, 11.25): caja(c, y + .05, -H + .04, 3.9, 2.2, .06, 'noche', lados='f'); caja(c + azar(-1, 1), y + .05, -H + .08, 1.2, 2.2, .05, elige(['tela', 'telao', 'crema']), lados='f'); caja(c, y - .12, -H / 2 + .15, 4.5, .2, H + .3, 'blanco'); caja(c, y + .08, .24, 4.5, .78, .12, 'rev_blanco', tapa='cemento'); R.random() < .5 and aire(c + 1.3, y + 1.4, -H)
    en('frente'); caja(w / 2, 0, -f / 2, w, PB, f, 'rev_gris', lados='fbdi'); persiana(2.4, 3.6, 2.7); vidriera(6.9, 3.8, 2.4); persiana(11., 3., 2.7); caja(15.6, 0, .04, 4.4, 2.9, .08, 'noche', lados='f')
    cartel('INMOBILIARIA', 4.6, 3., 8.2, .8, 'c8b078', '3a2c20', 16, z=.3); cartel('MODAS', 11., 3., 3.6, .8, 'dcd8cc', '4a4450', 15, z=.3); cartel('VERDULERÍA', 15.6, 3., 4.5, .8, '2e5a34', 'f0e8c0', 15, z=.3)
    for i in range(6): # los cajones, con lo que quedó
        x, k = 13.9 + i % 3 * 1.1, ('naranja', 'verdem', 'rojo', 'amarillo', 'verde', 'naranja')[i]; y = .0 if i < 3 else .42; z = 1.3 - .5 * (i > 2); caja(x, y, z, .95, .36, .6, 'madera'); [bola((x + azar(-.34, .34), y + .38, z + azar(-.18, .18)), .09, k, 3, 5) for _ in range(7)]
    choca(w / 2, -f / 2, w, f)
def casa(w=12., f=14., pisos_=7):
    """España 1224, el edificio de Josefa y Espe: blanco, con los balcones corridos metidos entre las medianeras y las barandas de caño; abajo, el hall y dos locales."""
    PB, P, H = 3.9, 2.95, 1.35; alto = PB + pisos_ * P; en('techos'); caja(w / 2, PB, -f / 2 - H / 2, w, alto - PB, f - H, 'rev_blanco', tapa='membrana'); [caja(x, PB - .3, -H / 2, .3, alto - PB + .3, H, 'rev_blanco', tapa='cemento') for x in (.15, w / 2, w - .15)]
    caja(w / 2, alto, -.12, w, .75, .24, 'rev_blanco', tapa='cemento'); [caja(x, alto, -f / 2, .24, .75, f, 'rev_blanco', tapa='cemento') for x in (.12, w - .12)]; caja(w / 2, alto - .16, -H / 2, w, .16, H + .1, 'cemento'); terraza(w, alto, f)
    for p in range(pisos_):
        y = PB + p * P; caja(w / 2, y - .16, -H / 2 + .1, w - .02, .2, H + .3, 'blanco')
        for m in (0, 1):
            x0 = .3 + m * (w / 2 - .15); L = w / 2 - .45; cx = x0 + L / 2; prende = (p, m) in ((2, 1), (5, 0)); caja(cx - L * .16, y + .04, -H + .04, L * .52, 2.2, .08, 'luzc' if prende else 'noche', lados='f'); [caja(cx - L * .16 + k * L * .26, y + .04, -H + .07, .07, 2.2, .08, 'blanco', lados='fd') for k in (-1, 0, 1)]
            caja(cx + L * .33, y + .9, -H + .04, L * .2, 1.2, .08, 'noche', lados='f'); caja(cx + L * .33, y + .82, -H + .08, L * .24, .08, .12, 'cemento'); prende and luz(cx, y + 1.4, -.3, 'ffb868', .6, 4.5, halo=.5)
            k = R.random()
            if k < .5: caja(cx - L * .33, y + .04, -H + .1, L * .17, 2.15, .05, elige(['tela', 'crema', 'telao']), lados='f')
            if k > .35: aire(x0 + L - .55, y + 1.5, -H)
            if k > .7: caja(cx - L * .2, y + .04, -.5, .34, .3, .34, 'marron'); bola((cx - L * .2, y + .6, -.5), (.28, .34, .28), 'verde', 4, 7)
            [caja(cx, y + h, .2, L + .1, .045, .045, 'fierro') for h in (.16, .36, .56, .76)]; caja(cx, y + .98, .2, L + .1, .07, .07, 'fierroc'); [caja(x0 + q * L, y + .02, .2, .05, .98, .05, 'fierroc', lados='fd') for q in (0, .33, .66, 1.)]
    en('frente'); caja(w / 2, 0, -f / 2 - .3, w, PB, f - .6, 'rev_gris', lados='fbdi'); [caja(x, 0, -.25, .5, PB - .16, .6, 'rev_blanco') for x in (.25, 4.1, 7.9, w - .25)]
    with con(0, -.35): persiana(2.2, 3.2, 2.7); persiana(w - 2.1, 3.1, 2.7)
    cartel('FARMACIA', 2.2, 2.95, 3.3, .72, '2c7a48', 'eceadc', 14, z=.12); cartel('LOTERÍA', w - 2.1, 2.95, 3.2, .72, '7a2a4a', 'f0d890', 14, z=.12)
    # el hall: la puerta de vidrio que quedó abierta, el número y los timbres
    caja(6., 0, -.26, 3.3, 2.7, .1, 'noche', lados='f'); caja(6., 2.7, -.2, 3.4, .5, .3, 'fierroc'); caja(6., 0, -.28, 3.3, .06, .5, 'marmol'); [caja(q, 0, -.18, .08, 2.7, .12, 'fierroc') for q in (4.4, 5.35, 6.65, 7.6)]; caja(6.95, .05, .28, .07, 2.6, 1., 'vidrio'); caja(6.95, 0, .78, .09, 2.7, .08, 'fierroc')
    cartel('1224', 6., 2.74, 1.5, .42, '20242c', 'f0e8d0', 12, z=.02); caja(7.75, 1.1, .08, .26, .5, .06, 'cromo'); caja(6., 2.55, -.5, 2.2, .06, .4, 'luzc', lados='fp'); luz(6., 2.3, .8, 'ffd8a0', 1.7, 8., 'fija', .8); choca(w / 2, -f / 2, w, f); LUGAR['servicio'] = [*W(6., .5)]
def negocios(w=8., f=14.):
    """El de al lado del gremio: hormigón, balcones chicos con celosías y dos negocios de persianas abajo."""
    PB, P = 3.9, 3.05; alto = PB + 5 * P; en('techos'); caja(w / 2, PB, -f / 2, w, alto - PB, f, 'rev_gris', tapa='membranar'); caja(w / 2, alto, -.12, w, .7, .24, 'rev_gris', tapa='cemento'); [caja(x, alto, -f / 2, .24, .7, f, 'rev_gris', tapa='cemento') for x in (.12, w - .12)]; terraza(w, alto, f)
    for p in range(5):
        y = PB + p * P; caja(w / 2, y - .1, .06, w, .22, .16, 'cementoo')
        for i in range(2):
            x = (i + .5) * w / 2; caja(x, y + .1, .04, 2.6, 2.3, .1, 'telao'); [caja(x, y + .22 + q * .16, .1, 2.4, .05, .04, 'pajao' if (p + i) % 3 else 'marron', lados='tf') for q in range(13)]; (p + i) % 3 == 1 and caja(x - .6, y + .16, .09, 1.1, 2.1, .08, 'noche', lados='f'); caja(x, y - .1, .5, 3., .16, .9, 'cemento'); caja(x, y + .06, .92, 3., .75, .07, 'cementoo'); [caja(x + s * 1.46, y + .06, .5, .07, .75, .85, 'cementoo') for s in (-1, 1)]
    en('frente'); caja(w / 2, 0, -f / 2, w, PB, f, 'rev_gris', lados='fbdi'); caja(w / 2, 0, .05, w, .5, .12, 'granegro'); persiana(1.9, 3., 2.7); persiana(w - 1.9, 3., 2.7); puerta(w / 2, .9, 2.3, 'fierro'); cartel('CERRAJERÍA', 1.95, 3.02, 3.2, .7, 'b07a20', '241c18', 13, z=.34); cartel('KIOSCO', w - 1.95, 3.02, 3.2, .7, '244a7a', 'f4e8c8', 14, z=.34); luz(w - 2., 3., 1.4, 'a8c8ff', .8, 5.5, 'titila', .5); choca(w / 2, -f / 2, w, f)
def porton(w=6.1, f=10.):
    """El paredón ocre con el portón verde de lanzas, antes del ex Banco Hipotecario."""
    en('frente'); [caja(x, 0, -.15, a, 3.7, .3, 'rev_ocre', tapa='cemento') for x, a in ((.5, 1.), (w - .7, 1.4))]; q = (w - 2.4); c = 1. + q / 2; caja(c, 0, -.12, q, 2.2, .1, 'verde'); [caja(1.04 + i * q / 14, 0, -.05, .05, 2.3 + 1.1 * math.sin(math.pi * i / 14), .06, 'hierro', lados='fd') for i in range(15)]; caja(c, 2.2, -.06, q, .08, .1, 'hierro'); choca(w / 2, -.2, w, .5)
    en('techos'); caja(w / 2, 0, -f + 2.5, w, 3.2, 5., 'rev_ocre', tapa='chapa')
