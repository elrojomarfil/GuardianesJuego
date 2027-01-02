"""La cuadra de España al 1200, de Espejo al ex Banco Hipotecario, en el orden de verdad (Cris, 31/12/2026, y sus capturas): el hotel de la esquina, España 1224, que es donde viven
Josefa y Espe, un edificio con negocios abajo, el gremio, el súper con el edificio de vidrio arriba, y un paredón con portón. Los tres primeros se modelan acá, de las fotos (el hotel, y las esquinas de Espejo que están más abajo, de las de Panoramax de enero de 2025, mirándolas: no se copió ninguna imagen); los demás son los
frentes de siempre (frentes.py). Los nombres de los carteles son inventados. Metros; cada edificio se piensa de frente, con x de sur a norte y la vereda hacia +z."""
from ciudad import *

class aparte:
    """Lo que se arma acá adentro tira sus propios dados, y el azar de afuera sigue como si hubiera gastado los mismos que antes: así un edificio nuevo no cambia nada de los demás."""
    def __init__(s, semilla, gasta=0, medio=None): s.d = (semilla, gasta, medio) # medio: la mitad del último dado, si sobró
    def __enter__(s): s.antes = R.bit_generator.state; R.bit_generator.state = np.random.default_rng(s.d[0]).bit_generator.state
    def __exit__(s, *_): R.bit_generator.state = s.antes; s.d[1] and R.bit_generator.advance(s.d[1]); R.bit_generator.state = {**R.bit_generator.state, **({'has_uint32': 1, 'uinteger': s.d[2]} if s.d[2] else {})}
class descarta:
    """Lo que se arma acá adentro no queda: ya no va en la cuadra, pero gasta sus dados, para que lo de alrededor salga idéntico."""
    def __enter__(s): s.n = {k: len(l) for k, l in PIEZAS.items()}, [len(l) for l in (CHOCA, LUCES, ARBOLES, AUTOS)]
    def __exit__(s, *_):
        for k, l in PIEZAS.items(): del l[s.n[0].get(k, 0):]
        for l, n in zip((CHOCA, LUCES, ARBOLES, AUTOS), s.n[1]): del l[n:]
def hueco(x, y, w, a, luz_=False, corrida=.0):
    """La ventana del hotel: apaisada, marco blanco, dos hojas y a veces la cortina."""
    caja(x, y, .03, w + .14, a + .14, .1, 'blanco', lados='tfdip'); caja(x, y + .07, .05, w, a, .08, 'luzc' if luz_ else 'noche', lados='f'); caja(x, y + .07, .08, .06, a, .06, 'blanco', lados='f')
    if corrida: caja(x - w / 2 + corrida / 2, y + .07, .07, corrida, a, .07, 'tela', lados='f')
LETRAS.update(D='1110 1001 1001 1001 1001 1110'.split(), U='1001 1001 1001 1001 1001 0110'.split(), Y='101 101 101 010 010 010'.split())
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
def buci(w=22., f=22., pisos_=18, base=16.6):
    """La torre del Edificio Buci, atrás de su frente de ladrillo. El lugar y el ancho son los del mapa de alturas por satélite (Google Open Buildings 2.5D); la cantidad de pisos sale de
    comparar esa altura con la de edificios conocidos del Centro, y las ventanas son una propuesta: no hay fotos libres de esta cuadra."""
    P = 3.; n0 = int(base // P); alto = pisos_ * P; en('techos'); caja(w / 2, 0, -f / 2, w, alto, f, 'ladrillo', tapa='membrana'); caja(w / 2, alto, -.12, w, .9, .24, 'ladrillo', tapa='cemento'); [caja(x, alto, -f / 2, .24, .9, f, 'ladrillo', tapa='cemento') for x in (.12, w - .12)]
    caja(w / 2, alto, -f / 2, 7., 3.4, 6., 'hormigon', tapa='membrana'); tanque(w / 2, alto + 3.4, -f / 2, 1.1)
    for p in range(n0, pisos_):
        y = p * P
        for g, n in ((0, 5), (1, 4)): # las dos caras que da a la calle y al sur
            with (con(0, 0, 0) if g == 0 else con(0, -f, -90)):
                caja(w / 2, y - .1, .06, w, .24, .14, 'hormigon', tapa='cemento', lados='tfp')
                for i in range(n): x = (i + .5) * w / n; caja(x, y + .9, .03, 2.4, 1.5, .08, 'luzc' if R.random() < .03 else 'noche', lados='f'); R.random() < .5 and caja(x - .6, y + .9, .05, 1.2, azar(.5, 1.5), .08, 'telao', lados='f'); caja(x, y + .8, .08, 2.6, .1, .16, 'cemento', lados='tf')
    choca(w / 2, -f / 2, w, f)
# ---------- España al 1100, de Espejo a Sarmiento: los frentes del oeste, mirando las fotos de Panoramax de enero de 2025 (carteles inventados) ----------
def obra_social(w=9.4, f=15., pisos_=6):
    """El mismo edificio del mercadito, que sigue: los balcones de caño metidos, un entrepiso con ventanas y aires, y abajo el local blanco con la persiana pintada."""
    PB, P = 3.5, 2.9; alto = 4.2 + pisos_ * P; en('techos'); caja(w / 2, 6.9, -f / 2 - 1.1, w, alto - 6.9, f - 2.2, 'rev_crema', tapa='membrana'); caja(w / 2, alto, -2.3, w, .7, .24, 'rev_crema', tapa='cemento'); terraza(w, alto, f); caja(w / 2, 6.7, -1.1, w, .2, 2.4, 'marron', tapa='membrana')
    for p in range(1, pisos_):
        y = 4.2 + p * P
        for c in (w * .25, w * .75): caja(c, y + .05, -2.16, 3.2, 2.1, .08, 'noche', lados='f'); caja(c + azar(-.8, .8), y + .05, -2.1, 1.2, 2.1, .06, 'telao', lados='f'); caja(c, y - .14, -1.3, 4.3, .2, 1.9, 'crema', tapa='cementoo'); [caja(c, y + h, -.4, 4.3, .05, .05, 'blanco') for h in (.45, .92)]; [caja(c - 2.1 + i * .7, y + .06, -.4, .05, .9, .05, 'blanco', lados='fd') for i in range(7)]
    en('frente'); caja(w / 2, 0, -f / 2, w, 6.7, f, 'rev_crema', lados='fbdi'); [(caja(x, 4.7, .03, 1.9, 1.25, .08, 'noche', lados='f'), caja(x - .5, 4.7, .06, .8, 1.25, .06, 'tela', lados='f'), caja(x, 4.6, .08, 2.1, .1, .2, 'cemento')) for x in (1.5, 4.6, 7.9)]; aire(3., 5.1, .05); aire(6.3, 5.1, .05); caja(w / 2, 6.45, .2, w, .25, .5, 'marron')
    persiana(w - 2.6, 3.8, 2.6); vidriera(3.2, 4.4, 2.3, .3); [caja(x, 0, .08, .34, PB, .2, 'rev_blanco') for x in (.2, 5.6, w - .2)]; cartel('OBRA SOCIAL', w / 2 - .3, 3.05, w - .8, .9, 'e4e4de', '2c5f96', 19, z=.34)
    tubo((w - .7, 4.1, .1), (w - .7, 5.6, 1.1), .03, .03, 'blanco', 4); caja(w - .7, 4.5, .95, .04, .9, .55, 'celeste', lados='di'); choca(w / 2, -f / 2, w, f)
def rosado(w=23.6, f=16., pisos_=8):
    """El grande de ladrillo rosado: planta baja de sillares crema con la puerta en arco, balaustrada encima, y los balcones crema arriba. Abajo, un café y una agencia de viajes."""
    PB, P = 5., 3.; alto = PB + pisos_ * P; en('techos'); caja(w / 2, PB, -f / 2 - .5, w, alto - PB, f - 1., 'ladrillo', tapa='membranar'); caja(w / 2, alto, -.6, w, .8, .3, 'rev_crema', tapa='cemento'); [caja(x, alto, -f / 2, .24, .8, f, 'ladrillo', tapa='cemento') for x in (.12, w - .12)]; terraza(w, alto, f)
    for p in range(pisos_):
        y = PB + p * P
        for i in range(6):
            x = (i + .5) * w / 6; bal = i in (1, 4); L = 2.2 if bal else 1.3; a, y0 = (2.2, y + .1) if bal else (1.6, y + .8); caja(x, y0 - .08, -.99, L + .34, a + .2, .1, 'crema', lados='tfdip'); caja(x, y0, -.95, L, a, .08, 'luzc' if R.random() < .04 else 'noche', lados='f'); R.random() < .6 and caja(x, y0 + a * .45, -.92, L, a * .55, .06, elige(['marron', 'telao', 'pajao']), lados='f')
            if bal: caja(x, y - .1, -.55, 3.2, .18, 1., 'crema', tapa='cementoo'); caja(x, y + .08, -.1, 3.2, .8, .12, 'rev_crema', tapa='cemento'); [caja(x + s * 1.54, y + .08, -.5, .12, .8, .9, 'rev_crema') for s in (-1, 1)]; R.random() < .5 and bola((x + azar(-1, 1), y + .95, -.2), (.4, .26, .22), 'verde', 4, 7)
    en('frente'); caja(w / 2, 0, -f / 2, w, PB, f, 'rev_crema', lados='fbdi', tapa='cemento'); [caja(w / 2, h, .02, w, .035, .06, 'marmolo', lados='f') for h in (.55, 1.1, 3.65, 4.05)]; caja(w / 2, PB - .22, .14, w, .26, .5, 'crema', tapa='cemento')
    for a, b in ((.4, 9.6), (13.2, 19.4)): [tubo((x, PB + .04, .1), (x, PB + .62, .1), .09, .07, 'crema', 5) for x in np.arange(a + .3, b, .42)]; caja((a + b) / 2, PB + .62, .1, b - a, .14, .3, 'crema', tapa='cemento'); [caja(x, PB + .04, .1, .4, .8, .4, 'crema', tapa='cemento') for x in (a, b)]
    X = 11.4; caja(X, 0, .03, 2.1, 2.9, .1, 'noche', lados='f'); n = 9; Q = [(X + math.cos(math.pi * i / n) * 1.05, 2.9 + math.sin(math.pi * i / n) * .75) for i in range(n + 1)]; cara([(a, b, .085) for a, b in Q], 'noche') # la puerta en arco
    for i in range(n): (a, b), (c, d) = Q[i], Q[i + 1]; g = lambda u, v: (X + (u - X) * 1.28, 2.9 + (v - 2.9) * 1.36); cara([(a, b, .2), (*g(a, b), .2), (*g(c, d), .2), (c, d, .2)][::-1], 'marmol'); cara([(*g(a, b), .2), (*g(a, b), .0), (*g(c, d), .0), (*g(c, d), .2)], 'marmolo')
    [caja(X + s * 1.2, 0, .1, .3, 2.9, .24, 'marmol') for s in (-1, 1)]; [caja(X + s * .35, .1, .1, .06, 2.7, .06, 'marron', lados='fd') for s in (-3, -1, 1, 3)]; caja(X, 2.86, .11, 2.1, .1, .08, 'marron'); luz(X, 2.5, 1., 'ffcf90', 1.2, 6.5, 'titila', .6)
    caja(4.9, .5, .0, 7.6, 2.9, .1, 'marron'); vidriera(4.9, 7.2, 2.2, .7); cartel('CAFÉ', 4.9, 2.95, 7.2, .5, '2a2018', 'e8d8b0', 13, z=.14); caja(17.4, .0, .0, 8.2, 3.5, .1, 'marmolt'); vidriera(15.6, 3.8, 2.4, .2); persiana(19.4, 3.2, 2.6); cartel('VIAJES Y TURISMO', 17.4, 2.85, 8., .85, '2a6a9c', 'f0f0ec', 18, z=.34); choca(w / 2, -f / 2, w, f); LUGAR['cafe'] = [*W(4.9, 1.6)]
def playa(w=15.6, f=34.):
    """La playa de estacionamiento: los muros cortos de franjas amarillas y negras, las mallas verdes de sombra y la medianera clara del fondo."""
    en('fijo')
    for a, b in ((.3, 5.4), (9.4, w - .2)): # los muros de la entrada
        c, L = (a + b) / 2, b - a; caja(c, 0, -.5, L, 1.25, .25, 'amarillo', tapa='cementoo'); n = int(L / .5); [cara([(x, .0, -.37), (x + .25, .0, -.37), (min(x + .75, b), 1.25, -.37), (min(x + .5, b), 1.25, -.37)], 'negro') for x in (a + i * .5 for i in range(n - 1))]; choca(c, -.5, L, .3, alto=1.25)
        [caja(c, 1.3 + h, -.5, L, .05, .05, 'fierroc') for h in (.1, .5, .9)]; [caja(a + i * L / 5, 1.25, -.5, .05, 1.05, .05, 'fierroc', lados='fd') for i in range(6)]
    caja(6.2, 0, -1.6, 1.5, 2.3, 1.6, 'rev_blanco', tapa='chapa'); caja(6.2, 1., -.78, 1., .9, .06, 'noche', lados='f'); choca(6.2, -1.6, 1.5, 1.6, alto=2.3) # la casilla
    en('techos')
    for x, z in ((4., -8.), (11.4, -7.), (4., -17.), (11.4, -16.), (4., -26.), (11.4, -25.)): # cada malla: cuatro caños y la tela en punta
        R_ = 3.4; h = 3.2; E = [(x + a * R_, h + azar(-.2, .2), z + b * R_) for a, b in ((-1, 1), (1, 1), (1, -1), (-1, -1))]; top = (x, 4.7, z)
        for i in range(4): cara([E[i], E[(i + 1) % 4], top], 'verde'); tubo(E[i], E[(i + 1) % 4], .05, .05, 'hierro', 4)
        tubo((x, 0, z), top, .1, .07, 'hierro', 6); redondo(x, z, .2)
    en('frente'); caja(.1, 0, -f / 2 - 1, .2, 5., f - 2, 'rev_ocre', tapa='cemento'); choca(.1, -f / 2, .3, f); choca(w - .1, -f / 2 - 1, .3, f - 2); caja(w / 2, 0, -f, w, 5., .3, 'rev_crema', tapa='cemento'); choca(w / 2, -f, w, .4); en('fijo')
    for q, x, z, g in (('corola', 3., -9., 96), ('toro', 11.6, -8., 84), ('fitito', 3.4, -18., 90), ('doce', 11.2, -18., 274)): auto(q, x, z, g)
def franjas(w, h=1.1, f=.25):
    """Un muro corto de playa de estacionamiento, con las franjas amarillas y negras en la cara de adelante."""
    caja(w / 2, 0, 0, w, h, f, 'amarillo', tapa='cementoo'); [cara([(x, .0, f / 2 + .01), (x + .25, .0, f / 2 + .01), (x + .75, h, f / 2 + .01), (x + .5, h, f / 2 + .01)], 'negro') for x in np.arange(0, w - .7, .5)]; choca(w / 2, 0, w, f + .1, alto=h)
def sarmiento(w=29., f=16.):
    """La esquina de Sarmiento: dos pisos de revoque gris con el alero ancho; la farmacia de cartel violeta, un local de turismo cerrado y otro con la vereda pintada."""
    H = 7.; en('techos'); caja(w / 2, 3.6, -f / 2, w, H - 3.6, f, 'rev_gris', tapa='membrana'); caja(w / 2, H, -f / 2 + .5, w + .6, .9, f + 1., 'cemento', tapa='membrana'); terraza(w, H + .9, f)
    en('frente'); caja(w / 2, 0, -f / 2, w, 3.6, f, 'rev_gris', lados='fbdi'); en('techos')
    for x, L in ((3.4, 3.2), (12.6, 4.2), (19., 4.), (26., 3.6)): caja(x, 4.5, .03, L, 1.9, .08, 'noche', lados='f'); [caja(x + s * L / 2, 4.45, .06, .1, 2., .12, 'fierroc') for s in (-1, 0, 1)]; caja(x, 4.4, .08, L + .2, .1, .2, 'cemento')
    aire(28.2, 4.5, .05); en('frente'); [caja(x, 0, .06, .4, 3.6, .2, 'cemento') for x in (.2, 7.4, 15.4, 21.4, w - .2)]
    vidriera(26.9, 3., 2.4, .2); persiana(23.3, 3.2, 2.6); cartel('FARMACIA', 25.2, 3.05, 7.2, .9, '6a3478', 'f0e8f0', 19, z=.34); persiana(18.4, 5., 2.7); cartel('EXCURSIONES', 18.4, 3.05, 5.6, .85, '5a8a96', 'f0f0e8', 16, z=.34)
    vidriera(3.8, 5.4, 2.5, .3); cartel('SEGUROS', 3.8, 3.05, 6.6, .95, 'c0502c', 'f4ece4', 19, z=.34); puerta(10., 1.2, 2.4, 'fierro'); persiana(13., 3.4, 2.6); luz(25., 3., 1.5, 'c8a0ff', .8, 6., 'titila', .6); choca(w / 2, -f / 2, w, f)
    with con(0, 0, -90): [(caja(-3 - i * 4.4, .3, .04, 3.4, 2.5, .08, 'vidriera', lados='f'), caja(-3 - i * 4.4, 4.5, .04, 3., 1.8, .08, 'noche', lados='f')) for i in range(3)]
def pintado(t, x, z, q):
    """Una palabra pintada en el piso, que se lee desde la calle. q: el lado de cada cuadrito."""
    for c in t:
        for j, f in enumerate(LETRAS[c]): [caja(x + (i + .5) * q, .013, z + (j + .5) * q * 1.3, q, .004, q * 1.3, 'blanco', lados='t') for i, b in enumerate(f) if b == '1']
        x += (len(LETRAS[c][0]) + 1) * q
def estacion():
    """La estación de servicio de Necochea y Patricias Mendocinas, al lado de la basílica, de la foto que pasó Cris (2/1/2027): el techo blanco de borde azul sobre columnas cuadradas, que se corre hasta el local del fondo;
    el cartel alto de la esquina, la playa pintada, los postes amarillos y el paredón blanco con la puerta, pegado a la iglesia. La marca es inventada. x: de Patricias hacia la iglesia; z: negativo hacia el fondo."""
    en('frente'); W0, W1 = 19.8, 24.9; caja((W0 + W1) / 2, 0, -7.7, W1 - W0, 3.6, 15.4, 'rev_blanco', tapa='membrana'); caja((W0 + W1) / 2, 3.6, -.1, W1 - W0, .14, .3, 'cemento'); choca((W0 + W1) / 2, -7.7, W1 - W0, 15.4, alto=3.6) # el paredón de la puerta
    caja(22., 0, .0, 1.7, 2.7, .12, 'fierroc'); caja(22., 0, .02, 1.2, 2.5, .12, 'noche', lados='f'); caja(W0 - .1, 0, -21., .3, 3.6, 11.4, 'rev_blanco', tapa='cemento'); choca(W0 - .1, -21., .4, 11.4)
    # el local del fondo
    en('techos'); caja(11.6, 3.2, -23.9, 16.2, .9, 5.6, 'blanco', tapa='membrana'); en('frente'); caja(11.6, 0, -23.9, 16.2, 3.2, 5.6, 'rev_blanco', lados='fbdi')
    with con(0, -21.1): vidriera(8.4, 8.6, 2.5, .25, True); vidriera(16.6, 5., 2.5, .25); puerta(13.4, 1.1, 2.4, 'azul'); cartel('PARADOR', 11.6, 3.3, 5.4, .66, '1c4a9a', 'f4f4f0', 17, True, z=.1); luz(8.4, 2.6, 1.6, 'd8e8ff', 1.1, 7., 'titila', .5)
    choca(11.6, -23.9, 16.2, 5.6)
    en('techos') # el techo: un cuerpo sobre los surtidores y otro corrido hacia el local
    for x0, x1, z0, z1 in ((1.2, 12.4, -16.4, -4.4), (12.4, 19.2, -21.2, -12.)):
        x, z = (x0 + x1) / 2, (z0 + z1) / 2; caja(x, 4.8, z, x1 - x0, 1., z1 - z0, 'blanco', tapa='membrana'); [caja(x, 5.5, a, x1 - x0 + .1, .36, .1, 'azul', tapa='azul') for a in (z0, z1)]; [caja(a, 5.5, z, .1, .36, z1 - z0 + .1, 'azul', tapa='azul') for a in (x0, x1)]; caja(x, 4.78, z, x1 - x0 - 1., .05, .3, 'luzc', lados='p')
    with con(0, -4.4): cartel('NAFTA', 8.6, 4.95, 3.4, .95, '1c3f8c', 'f4f4f0', 20, True, z=.2)
    en('fijo')
    for x in (4., 9.6): # las dos islas
        caja(x, 0, -10.4, 1.3, .18, 8.4, 'cementoo', tapa='cemento'); choca(x, -10.4, 1.3, 8.4, alto=1.6); [caja(x, .18, z, .8, 4.65, .8, 'blanco') for z in (-6.9, -13.9)]; [caja(x, 1.1, z + .42, .7, 1.5, .05, 'azul', lados='f') for z in (-6.9, -13.9)]
        for z in (-8.8, -12.): caja(x, .18, z, .8, 1.7, .55, 'telao', tapa='azul'); [caja(x + s * .41, 1.15, z, .03, .45, .4, 'noche') for s in (-1, 1)]; caja(x, .9, z + .28, .6, .6, .03, 'azul', lados='f'); tubo((x + .43, 1.4, z + .2), (x + .6, .5, z + .24), .03, .03, 'goma', 4); tubo((x + .6, .5, z + .24), (x + .42, .95, z - .1), .03, .03, 'goma', 4)
    caja(16.2, 0, -12.6, .8, 4.8, .8, 'blanco'); choca(16.2, -12.6, .8, .8)
    caja(1.4, 0, -.9, 2.3, .5, .9, 'cementoo', tapa='cemento'); caja(1.4, .5, -.9, 2.1, 4.9, .5, 'oscuro', tapa='azul'); choca(1.4, -.9, 2.3, .9)
    with con(0, -.66): cartel('NAFTA', 1.4, 4.2, 2., 1., '1c3f8c', 'f4f4f0', 15, True, z=.06) # el cartel alto
    [caja(1.4, 1.5 + i * .6, -.63, 1.6, .2, .03, 'blanco', lados='f') for i in range(4)]
    luz(6.8, 4.5, -7., 'dfeaff', 1.9, 11., 'titila', .5)
    for x in (16.2, 17.6, 19., 20.6, 23.4): tubo((x, 0, 2.2), (x, .85, 2.2), .1, .1, 'amarillo', 7); redondo(x, 2.2, .12, .9)
    en('suelo'); [caja(4.4 + i * 1.15, .012, -1.4, .55, .004, 2.6, 'linea', lados='t') for i in range(13)]; pintado('ENTRADA', 4.2, 1.1, .2); pintado('ENTRADA', 12., 1.1, .2)
    LUGAR['estacion'] = [*W(14., -4.)]
