"""La mochila de Tomero, la que trae desde el primer nivel, rediseñada a pedido de Cris (31/12/2026): una roll top de lona encerada. La boca se enrolla sobre sí misma y se cierra con dos correas a los costados;
tiene bolsillo con tapa, base de cuero y la bolsa de dormir atada abajo. La usan todos los modelos en 3D de Tomero: pelea3d.py (los de siempre) e iso_nave/herramientas/tomero.py (el de la misión)."""
NOMBRES = dict(lona='mochila', cuero='correa', metal='fierro', bolsa='camisa', punta='correa', claro='lonac') # los materiales de pelea3d.py
COLORES = dict(lona='7e5a35', cuero='3a230f', metal='7c8088', bolsa='6c7048', punta='3a3c26', claro='8f6c44') # para las mallas que van con el color a mano

def mochila(m, H, k=NOMBRES, grupo='espalda', dx=0., dz=0., frente=3.3, ancho=0.):
    """H: la altura del hombro. dx, dz: cuánto se corre para atrás o para abajo si la ropa abulta. frente: hasta dónde sale el pecho, para las correas."""
    L, C, M, B, T = (k[q] for q in ('lona', 'cuero', 'metal', 'bolsa', 'punta')); claro = k['claro']; x, z = -5.4 + dx, H + dz; c = lambda p, r, q: m.caja((x + p[0], p[1], z + p[2]), r, 'pecho', q, grupo); t = lambda a, b, r, q, tapas=False, n=8: m.tubo((x + a[0], a[1], z + a[2]), (x + b[0], b[1], z + b[2]), r, r, 'pecho', q, grupo, tapas, m=n)
    # el cuerpo: más ancho abajo, se afina hasta el cuello de la boca, con la base de cuero
    c((0, 0, -6.6), (2.1, 3.5, 3.9), L); c((.1, 0, -3.), (1.7, 3.2, 1.6), L); c((.2, 0, -1.4), (1.1, 3.1, 1.1), claro); c((0, 0, -9.7), (2.3, 3.7, 1.1), C)
    # la boca enrollada: el rollo acostado de lado a lado, más ancho que la mochila, con la vuelta de la lona, y una sola correa al medio que baja hasta la base
    t((.1, -3.7, .2), (.1, 3.7, .2), 1.75, claro, True, 10); c((-1.2, 0, -.7), (.35, 3.4, .5), C)
    t((-1.5, 0, .9), (-2.3, 0, -3.2), .6, C, False, 5); t((-2.2, 0, -3.), (-3.4, 0, -9.4), .6, C, False, 5); c((-2.45, 0, -3.3), (.4, .95, .7), M)
    for s in (-1, 1):
        t((.1, s * 3.5, .2), (.1, s * 4.3, .2), 1.05, C, True); t((.1, s * 4.2, -.4), (0, s * 3.9, -5.6), .42, C, False, 5); c((-.1, s * 4.35, -3.), (.6, .25, .4), M) # la correa del costado, que lo sujeta
    # el bolsillo de atrás, con su tapa
    c((-2.3, 0, -7.4), (.9, 2.5, 1.9), claro); c((-2.4, 0, -5.8), (.95, 2.7, .55), L); c((-2.6, 0, -6.4), (.8, 2.6, .22), C)
    # la bolsa de dormir, atada abajo
    t((-.3, -4.1, -12.1), (-.3, 4.1, -12.1), 1.75, B, False, 12)
    for s in (-1, 1): t((-.3, s * 4.05, -12.1), (-.3, s * 4.35, -12.1), 1.35, T, False, 10); t((-.3, s * 2., -12.1), (-.3, s * 2.6, -12.1), 1.95, C, False, 12)
    # las correas de los hombros
    for s in (-1, 1): m.tubo((-2.6 + dx * .5, s * 2.5, H + 1.1), (frente - 1.1, s * 2.6, H + .9), .6, .6, 'pecho', C, grupo, True, m=5); m.tubo((frente - 1.1, s * 2.6, H + .9), (frente + .5, s * 2.7, H - 4.), .6, .5, 'pecho', C, grupo, True, m=5); m.tubo((frente + .5, s * 2.7, H - 4.), (frente - 2.2, s * (4. + ancho), H - 8.2), .5, .45, 'pecho', C, grupo, False, m=5)
