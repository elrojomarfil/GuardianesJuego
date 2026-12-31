"""La cuadra de España al 1200, de Espejo al ex Banco Hipotecario, en el orden de verdad (Cris, 31/12/2026, y sus capturas): el hotel de la esquina, España 1224, que es donde viven
Josefa y Espe, un edificio con negocios abajo, el gremio, el súper con el edificio de vidrio arriba, y un paredón con portón. Los tres primeros se modelan acá, de las fotos; los demás son los
frentes de siempre (frentes.py). Los nombres de los carteles son inventados. Metros; cada edificio se piensa de frente, con x de sur a norte y la vereda hacia +z."""
from ciudad import *

def hueco(x, y, w, a, luz_=False, corrida=.0):
    """La ventana del hotel: marco blanco, dos hojas y a veces la cortina."""
    caja(x, y, .03, w + .14, a + .14, .1, 'blanco', lados='tfdip'); caja(x, y + .07, .05, w, a, .08, 'luzc' if luz_ else 'noche', lados='f'); caja(x, y + .07, .08, .06, a, .06, 'blanco', lados='f')
    if corrida: caja(x - w / 2 + corrida / 2, y + .07, .07, corrida, a, .07, 'tela', lados='f')
def hotel(w=21., f=15., pisos_=9):
    """El hotel: nueve pisos de laja gris que avanzan sobre la planta baja de vidrio, con las columnas de la esquina y el cartel marrón con letras de bronce."""
    PB, P = 4.1, 2.6; alto = PB + pisos_ * P; en('techos'); caja(w / 2, PB, -f / 2, w, alto - PB, f, 'laja', tapa='membrana'); en('frente'); caja(w / 2, 0, -f / 2 - .6, w, PB, f - 1.2, 'rev_gris', lados='bi')
    en('techos'); caja(w / 2, alto, -.12, w, .7, .24, 'laja', tapa='cemento'); caja(.12, alto, -f / 2, .24, .7, f, 'laja', tapa='cemento'); caja(w - .12, alto, -f / 2, .24, .7, f, 'laja', tapa='cemento'); terraza(w, alto, f); caja(w * .4, alto, -f * .55, 5., 2.6, 4., 'rev_gris', tapa='membrana')
    for lado in (0, 1): # la cara de España y la de Espejo
        with (con(0, 0, 0) if lado == 0 else con(0, -f, -90)):
            L = w if lado == 0 else f; n = 6 if lado == 0 else 4; en('techos')
            for p in range(pisos_):
                y = PB + p * P; caja(L / 2, y, .015, L, .07, .03, 'negro', lados='f')
                for i in range(n): hueco((i + .5) * L / n + .3, y + .75, 1.25, 1.35, R.random() < .05, azar(.2, .6) if R.random() < .55 else 0.)
            en('frente'); caja(L / 2, 0, -1.25, L - 2.4, 3., .1, 'vidriera', lados='f'); caja(L / 2, 3., -.55, L, PB - 3., 1.1, 'marron', lados='fp'); caja(L / 2, 2.96, .0, L, .06, .08, 'bronceo')
            [caja(1.2 + i * (L - 2.4) / 9, 0, -1.18, .07, 3., .1, 'negro', lados='fdi') for i in range(10)]
            cartel('HOTEL CUYO', L * (.56 if lado == 0 else .5), 3.16, 6.4, .78, '342a28', 'd8b070', 19, z=.05); [caja(q, 0, -.35, .5, 3., .5, 'cemento') for q in ((.5, L / 2, L - .5) if lado else (.5, L - .5))]
            if lado == 0: caja(L * .56, 2.45, -.1, 4., .16, 1.6, 'crema'); caja(L * .56, 0, -1.12, 2., 2.4, .1, 'noche', lados='f'); caja(L * .56 - .5, 0, -1.06, .07, 2.4, .08, 'bronceo'); caja(L * .56 + .5, 0, -1.06, .07, 2.4, .08, 'bronceo'); luz(L * .56, 2.3, .7, 'ffcf90', 1.3, 7., 'titila', .6)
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
