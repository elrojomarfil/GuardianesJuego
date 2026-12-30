# PROTOTYPE - NOT FOR PRODUCTION
"""Las dos últimas cuadras de Garibaldi, de San Juan a San Martín, con el edificio Gómez en su esquina. Las calles, los anchos y la planta del Gómez salen del mapa, a escala
(© colaboradores de OpenStreetMap, Microsoft y Google, por Overture Maps, ODbL). El frente del Gómez es el del Cap. 5 publicado (gomez() en modelar_cap5.py) y la torre, la de la portada
(dos5d/portada.js), medida sobre la foto de Cris: 60 metros hasta el remate y 80 con la antena. Los otros frentes son inventados; los rubros, los que hay de verdad en esas cuadras.
El Gómez mira al norte y al oeste, y la cámara siempre mira para el mismo lado: acá el mundo va girado media vuelta (x al oeste, z al norte), así se le ven los dos frentes.
Escribe modelos/garibaldi.glb, arte/*-garibaldi.png, arte/gomez.png, granito.png y tejuela.png, y datos/*-garibaldi.
    [MUESTRAS=16] python herramientas/garibaldi.py
Metros. El cero está 210 m al oeste y 215 al norte del cero de ciudad.py."""
import ciudad as C
from ciudad import *
from piezas import _y

PRENDE.add('vidriol'); SUF = C.SUF = '-garibaldi'; X0, Z0, ANCHO, FONDO = C.X0, C.Z0, C.ANCHO, C.FONDO = -128., -56., 264., 112.
EJE = C.ALEM = [(-150, -14.2), (-105.8, -11.5), (-78, -8.6), (6.5, -.4), (101.8, 19.5), (150, 29.6)]
SM = [(88., 122.), (110.6, 20.5), (137.3, -101.2)] # San Martín, por el medio de las dos manos
C.CALLES = {'garibaldi': (EJE[:-1] + [(110.6, 21.3)], 5.), 'sanjuan': ([(-111.8, -126), (-105.8, -11.5), (-104.8, 120)], 5.), 'reta': ([(.8, -130), (6.5, -.4)], 4.5), 'sanmartin': (SM, 8.)}
ESQUINAS = C.ESQUINAS = [(-105.8, -11.5), (6.5, -.4), (110.6, 21.3)]
MARCO = C.MARCO = box(X0, Z0, X0 + ANCHO, Z0 + FONDO); C.eje = LineString(EJE)
calzada = unary_union([LineString(p).buffer(w, cap_style='flat', join_style='mitre') for p, w in C.CALLES.values()]).buffer(-2.5).buffer(2.5).buffer(3.).buffer(-3.); C.calzada = calzada
A, rumbo = C.A, C.rumbo
def texturas():
    from arte import tonos, ruido, rampa, hexa, guarda
    n = 208; a = tonos(ruido(n, (22, .7), (3, .4), (.7, .5)), rampa('a49a86 aea491 b8ae9b c2b8a5 ccc2ae')); r = np.random.default_rng(5) # el hormigón claro, con chorreaduras
    for _ in range(46): x, y, l = r.integers(n), r.integers(n), r.integers(10, 70); a[(y + np.arange(l)) % n, x] *= np.linspace(.8, 1., l)[:, None]
    guarda('gomez', a); a = tonos(ruido(n, (6, .4), (.7, .9)), rampa('4a474a 545054 5e5a5e 686468')); bh, bw = 26, 52 # el granito del zócalo, en bloques
    for j in range(n // bh):
        for i in range(n // bw): x = (i * bw + (j % 2) * 26) % n; q = np.arange(x, x + bw) % n; a[j * bh:j * bh + bh, q] *= r.uniform(.88, 1.12); a[j * bh:j * bh + bh, x] *= .55; a[j * bh:j * bh + bh, (x + 1) % n] *= 1.2
        a[j * bh] *= .55; a[j * bh + 1] *= 1.2
    guarda('granito', a); n = 104; y, x = np.mgrid[:n, :n]; a = tonos(ruido(n, (8, .6), (.8, .4)), rampa('544c44 5e554c 685f55 72685d')); a[((x + y) % 8 == 0) | ((x - y) % 8 == 0)] *= .6; m = ruido(n, (5, 1.), (1, .3)) > 1.; a[m] = a[m] * .45 + hexa('567a68') * .55; guarda('tejuela', a) # las tejuelas en rombo, con verdín
TAM['tejuela'] = 104

# ---------- el edificio Gómez ----------
GW, GF, GA = 27.3, 20.4, 37.2 # el frente sobre Garibaldi, el fondo por San Martín, el alto del cuerpo
def cara_gomez(w, bajos=()):
    """Un frente de w metros: el zócalo de granito, las pilastras de abajo hasta arriba y dos ventanas altas entre pilastra y pilastra."""
    n = round(w / 3.4); p = w / n; caja(w / 2, 0, .1, w, 4.6, .2, 'granito', lados='fdi'); caja(w / 2, 4.6, .16, w + .3, .34, .42, 'gomez'); caja(w / 2, 4.42, .12, w, .18, .3, 'cementoo')
    for i in range(n + 1): x = min(max(i * p, .32), w - .32); caja(x, 4.94, .16, .64, GA - 4.94, .34, 'gomez', lados='tfdi')
    for q in range(10):
        y = 5.5 + q * 3.15
        for i in range(n):
            for s in (-.62, .62): x = (i + .5) * p + s; on = R.random() < .035; caja(x, y, .02, .84, 2.02, .08, 'cementoo', lados='f'); caja(x, y + .06, .05, .7, 1.9, .08, 'vidriol' if on else 'noche', lados='f'); caja(x, y + .06, .08, .05, 1.9, .06, 'negro', lados='f'); caja(x, y + 1.2, .08, .7, .05, .06, 'negro', lados='f')
            caja((i + .5) * p, y - .3, .08, p - .7, .2, .2, 'gomez', lados='tf')
    caja(w / 2, GA, .1, w + .4, .5, .7, 'gomez'); caja(w / 2, GA + .5, -.1, w, .8, .3, 'gomez')
    for x in bajos: caja(x, 1.5, .16, 1.9, 1.5, .12, 'noche', lados='f'); caja(x, 1.38, .2, 2.1, .12, .24, 'granito'); [caja(x - .9 + i * .225, 1.5, .24, .04, 1.5, .04, 'negro', lados='fd') for i in range(9)]
def aletas(w, y0, y1, p, baja, g=.34, pil=1.):
    """Los contrafuertes de un lado de la torre: placas que salen p de la pared, con la punta en rampa y un arco calado contra el vidrio."""
    for u in w:
        hue = p - pil; ya = y1 - 2.2; arco = [(hue * math.sin(i / 5 * math.pi / 2), ya + 1.2 * math.cos(i / 5 * math.pi / 2)) for i in range(6)]; tapa = lambda d: y1 - baja * d / p
        for s in (-1, 1):
            q = lambda d, y: (u + s * g / 2, y, d); f = lambda P: cara(P if s > 0 else P[::-1], 'gomez', u=(0, 0, -s))
            for (d0, a0), (d1, a1) in zip(arco[:-1], arco[1:]): f([q(d1, a1), q(d0, a0), q(d0, tapa(d0)), q(d1, tapa(d1))])
            f([q(p, y0), q(hue, y0), q(hue, tapa(hue)), q(p, tapa(p))])
        a, b = u - g / 2, u + g / 2; cara([(a, y0, p), (b, y0, p), (b, tapa(p), p), (a, tapa(p), p)], 'gomez'); cara([(a, tapa(p), p), (b, tapa(p), p), (b, y1, 0), (a, y1, 0)], 'gomez')
def vidrios(a, y0, y1, z, cw, ch, prende, k='noche'):
    """Un ventanal de paños con marcos negros, de -a a a."""
    nx, ny = max(1, round(2 * a / cw)), max(1, round((y1 - y0) / ch))
    for i in range(nx):
        for j in range(ny): x = -a + (i + .5) * 2 * a / nx; caja(x, y0 + j * (y1 - y0) / ny, z, 2 * a / nx, (y1 - y0) / ny, .04, 'vidriol' if R.random() < prende else elige([k, k, 'vidrio']), lados='f')
    [caja(-a + i * 2 * a / nx, y0, z + .05, .07, y1 - y0, .06, 'negro', lados='fd') for i in range(nx + 1)]; [caja(0, y0 + j * (y1 - y0) / ny, z + .05, 2 * a, .07, .06, 'negro', lados='tf') for j in range(ny + 1)]
def tronco_piramide(r0, y0, r1, y1, mat): cara([(-r0, y0, r0), (r0, y0, r0), (r1, y1, r1), (-r1, y1, r1)], mat)
def torre():
    """La torre de la foto: el cuerpo ancho de esquinas cortadas, con el ventanal en arco y cuatro contrafuertes por lado; el de arriba, vidriado; la linterna, el remate de tejuelas y la antena."""
    L, ch = 1.94, 1.83; a = L + ch / math.sqrt(2); ac = (a + L) / math.sqrt(2)
    for g in range(4):
        with con(0, 0, g * 90):
            with con(0, a): vidrios(L, GA, 46.4, -.08, .62, 1.1, .04); caja(0, 46.3, .02, 2 * L, 1.1, .1, 'gomez', lados='tf'); aletas((-L, -L / 3, L / 3, L), GA, 47.4, 2.2, 1.4)
            for u in (-L, -L / 3, L / 3, L): tubo((u, 40., a + 2.36), (u, 50.4, a + 2.36), .06, .05, 'negro', 5); [caja(u, y, a + 2.3, .4, .1, .3, 'negro') for y in (42, 43, 50.2)]
            s = 1.92 # el cuerpo de arriba
            with con(0, s): vidrios(s, 48.4, 52., 0, .95, 1.2, .2); caja(0, 52., .02, 2 * s, 1., .1, 'gomez', lados='tf'); caja(0, 47.4, .05, 2 * s, 1., .2, 'gomez', lados='tf'); aletas((-s + .15, s - .15), 47.4, 53., 1.56, 1.4, .3, .8)
            with con(0, s): vidrios(s, 53., 54.9, .02, 1.28, .64, 1.); caja(0, 54.9, 0, 2 * s + .2, .24, .3, 'cementoo')
            tronco_piramide(1.75, 55.1, .92, 58.3, 'tejuela'); [caja(0, 58.3 + i * .27, .86, 1.8, .16, .14, 'marron', lados='tf') for i in range(3)]; tronco_piramide(1.05, 59.1, .07, 60., 'oxido')
        with con(0, 0, g * 90 + 45):
            with con(0, ac): vidrios(ch / 2, GA, 46.2, -.04, .62, 1.1, .05); caja(0, 46.2, .04, ch + .2, 1.2, .14, 'gomez', lados='tf')
    caja(0, 47.4, 0, 2 * a + .5, .24, 2 * a + .5, 'gomez'); luz(0, 54, 0, 'ffc878', 3., 16., 'fija', 1.6); caja(0, 58.9, 0, 10.2, .18, .22, 'oxido')
    for i in range(9): # el mástil, de tramos rojos y blancos, con sus diagonales
        y0, y1, r0, r1, k = 60 + i * 2.1, 62.1 + i * 2.1, .5 - i * .03, .47 - i * .03, ('rojo', 'blanco')[i % 2]
        for s, t in ((-1, -1), (1, -1), (1, 1), (-1, 1)): tubo((s * r0, y0, t * r0), (s * r1, y1, t * r1), .07, .07, k, 4, tapas=False); s2, t2 = -t, s; [tubo((s * r0, y0 + q * .7, t * r0), (s2 * r1, y0 + q * .7 + .7, t2 * r1), .035, .035, k, 3, tapas=False) for q in range(3)]
    tubo((0, 78.9, 0), (0, 80., 0), .06, .03, 'blanco', 4); caja(-.7, 63, 0, .5, .5, .5, 'blanco'); caja(-.7, 64.2, 0, .5, .5, .5, 'blanco')
    for s in (-1, 1): [tubo((s * 5.05, 59., 0), (s * .3, y, 0), .025, .025, 'negro', 3, tapas=False) for y in (66, 78)]; tubo((s * 5.05, 58.9, 0), (s * 3.3, 53., 1.), .03, .03, 'negro', 3, tapas=False); caja(s * 5.05, 59.1, 0, .24, .24, .24, 'luzr'); luz(s * 5.05, 59.3, 0, 'ff4a3c', .5, 4., 'fija', .7)
    caja(0, 79.6, 0, .3, .3, .3, 'luzr'); luz(0, 79.7, 0, 'ff4a3c', 1.2, 7., 'fija', 1.4)
def gomez():
    """El edificio de los Caps. 3 y 4. El frente a Garibaldi va de x 0 a GW; el de San Martín, a la derecha."""
    en('gomez'); _y[0] = 0.; caja(GW / 2, 0, -GF / 2, GW, GA, GF, 'gomez', tapa='membrana', lados='tbi'); caja(GW / 2, 0, -.05, GW, GA, .1, 'gomez', lados='f'); caja(GW - .05, 0, -GF / 2, .1, GA, GF, 'gomez', lados='d')
    cara_gomez(GW, (2.4, 5.4, 12., 22.6, 25.2))
    with con(GW, 0, 90): cara_gomez(GF, (2., 5.4, 8.8, 12.2, 15.6, 18.6))
    x = 17.4 # la entrada de siempre, con las cuatro hojas trabadas y el nombre arriba
    caja(x, 0, .2, 5., 3.9, .14, 'negro', lados='fdi'); [(caja(x - 1.72 + i * 1.15, 3., .3, .95, .62, .06, 'vidrio', lados='f'), caja(x - 1.72 + i * 1.15, .1, .3, .95, 2.75, .06, 'fierroc', lados='f'), caja(x - 1.72 + i * 1.15, .9, .34, .72, 1.7, .05, 'noche', lados='f'), caja(x - 1.72 + i * 1.15, 2.74, .34, .95, .1, .06, 'amarillo', lados='f'), caja(x - 1.3 + i * 1.15, 1.3, .4, .06, .5, .08, 'amarillo')) for i in range(4)]
    caja(x, 3.9, .5, 5.8, .28, 1., 'granito'); letras_gomez(x, 3.12, .42); luz(x, 3.2, 1.6, 'ffc070', 1.7, 8., 'titila', 1.); [caja(x + i * .42 - .84, .85 + (i % 2) * .3, .46, .9, .1, .06, 'madera', giro=0) for i in (1, 3)]
    x = 8.7 # la puerta de servicio, entreabierta
    caja(x, 0, .22, 1.9, 2.9, .12, 'negro', lados='fdi'); caja(x, 0, .26, 1.4, 2.6, .1, 'oscuro', lados='f'); caja(x - .52, 0, .6, .08, 2.6, .8, 'fierroc', 25); cartel('SERVICIO', x, 3.05, 2.5, .5, '2e343a', 'd2cebe', 12, z=.3); luz(x, 2.8, 1.2, 'ffb060', .9, 5., 'titila', .7); LUGAR['servicio'] = [*W(x, 1.1)]
    LUGAR['gomez'] = [*W(17.4, 1.6)]; LUGAR['gomez_alto'] = [*W(GW / 2, -GF / 2)]; choca(GW / 2, -GF / 2 + .15, GW + .3, GF + .3)
    en('techos'); 
    with con(0, -GF): terraza(1.5, GA, -2) if False else None
    en('gomez'); [(caja(a, GA, b, w, h, f, 'gomez', tapa='cementoo'), caja(a, GA + h - 1., b + f / 2 + .01, .9, .5, .04, 'noche', lados='f')) for a, b, w, h, f in ((5., -13., 6., 4.2, 5.), (22.5, -14, 5.5, 3.2, 6), (8., -5., 3., 2.6, 3.))]; [tanque(a, GA, b) for a, b in ((3.6, -4.), (24., -5.6))]
    with con(GW / 2, -GF / 2): torre()
def letras_gomez(x, y, z):
    """GOMEZ, en letras doradas."""
    F = {'G': ('0111', '1000', '1011', '1001', '0111'), 'O': ('0110', '1001', '1001', '1001', '0110'), 'M': ('10001', '11011', '10101', '10001', '10001'), 'E': ('1111', '1000', '1110', '1000', '1111'), 'Z': ('1111', '0001', '0110', '1000', '1111')}; q = .125; w = sum(len(F[c][0]) + 1 for c in 'GOMEZ') - 1; o = x - w * q / 2; caja(x, y - .1, z, w * q + .5, 5 * q + .2, .06, 'oscuro', lados='tfd')
    for c in 'GOMEZ':
        for j, f in enumerate(F[c]):
            for i, b in enumerate(f): b == '1' and caja(o + (i + .5) * q, y + (4 - j) * q, z + .06, q, q, .06, 'amarillo')
        o += (len(F[c][0]) + 1) * q

# ---------- los otros frentes: los rubros son los que hay en esas dos cuadras ----------
def liga(w):
    cuerpo(w, 9.4, 'rev_celeste', 14); pisos(w, 4.6, 1, 5, va=2., balcones=2, vw=1.3); puerta(w / 2, 2.2, 3., 'azul'); [ventana(x, 1.1, 1.5, 1.9, False, 'blanco', True) for x in (2.4, 5.2, w - 5.2, w - 2.4)]; cartel('LIGA MENDOCINA DE FÚTBOL', w / 2, 3.65, 9.4, .7, '24406a', 'f0e8d0', 13); [caja(w / 2 + s * 5.6, 8.2, .5, .06, 2.4, .06, 'fierroc', incl=24) for s in (-1, 1)]; caja(w / 2 - 5.6, 9., 1.4, .05, .8, 1.3, 'celeste'); caja(w / 2 + 5.6, 9., 1.4, .05, .8, 1.3, 'rojo'); luz(w / 2, 3.3, 1.2, 'ffc890', 1., 6., 'titila', .7)
def laboratorio(w): cuerpo(w, 7.6, 'rev_blanco', 13); pisos(w, 4.3, 1, 4); vidriera(3.6, 5., 2.3, .5, True); puerta(8.6, 1.2, 2.4, 'celeste'); cartel('LABORATORIO', w / 2, 3.1, w - 1.4, .8, 'e0e4e0', '2c6a70', 15, chico='MEDICINA LABORAL'); luz(3.6, 1.8, 1.4, 'c8e4ff', 1.3, 6., 'titila', .8)
def vinoteca(w):
    cuerpo(w, 4.8, 'ladrillo', 12); vidriera(3., 4.4, 2.1, .6); puerta(7.2, 1.1, 2.3, 'madera'); cartel('VINOTECA', w / 2, 3.2, w - 1.2, .8, '4a1c28', 'e8c890', 15); [tubo((x, 0, 1.), (x, .9, 1.), .3, .3, 'madera', 9, 'palo') for x in (.9, 8.2)]; [redondo(x, 1., .32, 1.) for x in (.9, 8.2)]; [tubo((x, .95, 1. + (x > 5) * .1), (x, 1.25, 1.), .05, .03, 'verdebot', 5) for x in (.8, 1., 8.2)]
def salud(w): cuerpo(w, 12.4, 'rev_gris', 14); pisos(w, 4., 2, 4, balcones=True, prendidas=.2); puerta(w / 2, 1.8, 2.6, 'fierro'); [vidriera(x, 3.2, 2.2, .5) for x in (2.3, w - 2.3)]; cartel('CONSULTORIOS', w / 2, 3.05, 6.4, .65, 'd8d4c8', '3a5470', 13)
def libreria(w):
    cuerpo(w, 8.6, 'rev_ocre', 14); pisos(w, 4.9, 1, 5, vw=1.3); vidriera(3.4, 5.4, 2.4, .4); vidriera(12.6, 5.4, 2.4, .4); puerta(8., 1.6, 2.6, 'madera'); cartel('LIBRERÍA', w / 2, 3.4, w - 1.6, 1., '2a4a38', 'f0e0b0', 21, True); luz(w / 2, 3.4, 1.4, 'e8f0c0', 1.2, 7., 'titila', .8)
    with con(12.8, 1.7): caja(0, .72, 0, 2.6, .08, .9, 'madera'); [caja(s * 1.15, 0, 0, .08, .72, .8, 'madera') for s in (-1, 1)]; [caja(-1.1 + i * .27, .8, azar(-.25, .25), .2, azar(.06, .24), .3, elige(['rojo', 'azul', 'crema', 'verde', 'amarillo', 'rosa']), giro=azar(-14, 14)) for i in range(9)]; choca(0, 0, 2.6, 1., alto=.8)
    [caja(azar(9, 15), .01, azar(1.2, 3.4), .22, .05, .3, elige(['crema', 'tela', 'blanco', 'rojo']), giro=azar(0, 90)) for _ in range(14)]
def juguetes(w): cuerpo(w, 5.2, 'rev_rosa', 13); vidriera(3.2, 4.8, 2.3, .5); puerta(6.8, 1.1, 2.3, 'rojo'); persiana(9.4, 2.4, 2.4); toldo(3.2, 5.2, 3.1, 1.5, 'amarillo', 'rojo'); cartel('JUGUETERÍA', w / 2, 3.5, w - 1., .9, 'c8a028', '7a1c28', 17, chico='CÓMICS'); caja(2.2, .5, .3, .5, .7, .4, 'marron'); bola((2.2, 1.4, .34), .24, 'marron', 5, 8); [bola((2.2 + s * .17, 1.6, .34), .09, 'marron', 4, 6) for s in (-1, 1)]
def galeria_t(w):
    cuerpo(w, 15.6, 'rev_crema', 15); pisos(w, 4.5, 3, 5, balcones=True, prendidas=.1); caja(w / 2, 0, .06, 5., 3.5, .1, 'oscuro', lados='f'); [caja(w / 2 + s * 2.55, 0, .2, .3, 3.6, .4, 'marmolt') for s in (-1, 1)]; vidriera(2.6, 4., 2.3); vidriera(w - 2.6, 4., 2.3); cartel('GALERÍA', w / 2, 3.6, 5., .75, '1c1a24', 'ffb060', 15, True, z=.5); cartel('FOTOCOPIAS', 2.6, 2.95, 4., .6, 'e8e0c8', '28405a', 13); cartel('TATUAJES', w - 2.6, 2.95, 4., .6, '28182c', 'e05a70', 13); luz(w / 2, 2.6, 1.4, 'ff9a50', 1.7, 7., 'titila', 1.)
    [caja(w / 2 - 2.2 + i * .37, 0, .3, .05, 2.6, .05, 'fierro', lados='fd') for i in range(6)]
def burger(w):
    cuerpo(w, 6.2, 'rev_rojo', 12); vidriera(3.4, 5.4, 2.4, .5, True); vidriera(10.4, 3.8, 2.4, .5, True); puerta(7.3, 1.4, 2.5, 'rojo'); cartel('HAMBURGUESAS', w / 2, 3.4, w - 1.4, 1., 'b0301c', 'f8d860', 19, True); luz(w / 2, 2.8, 1.6, 'ff8a50', 1.6, 7., 'titila', 1.1)
    for x in (3., 10.6): mesita(x, 2.4, 0); [silla(x + s * .75, 2.4 + azar(-.2, .2), 90 * s + azar(-20, 20)) for s in (-1, 1)]
def comida(w): cuerpo(w, 4.6, 'rev_verde', 12); vidriera(3.2, 4.4, 2.1); puerta(7.4, k='puertao'); cartel('MINUTAS', w / 2, 3.1, w - 1.2, .85, 'e8dcc0', '7a3420', 16, chico='LOMITOS · PIZZAS'); toldo(3.2, 4.8, 3., 1.4, 'verde', 'crema')
def confiteria(w):
    cuerpo(w, 11., 'rev_crema', 13); pisos(w, 4.6, 2, 4, balcones=True); vidriera(3.6, 5.6, 2.5, .4); vidriera(11., 4.6, 2.5, .4); puerta(7.6, 1.5, 2.6, 'madera'); toldo(w / 2, w - 1.4, 3.3, 1.8, 'marron', 'crema'); cartel('CONFITERÍA', w / 2, 3.55, 8.4, .85, '4a2c20', 'f0d8a0', 17)
    for x, c in ((2.4, 0), (5., 80), (11.4, 0)): mesita(x, 2.8, c); [silla(x + s * .8, 2.8 + azar(-.3, .3), 90 * s + azar(-30, 30)) for s in (-1, 1)]
def playa(w):
    """La playa de estacionamiento, al lado del Gómez: por ahí también salen."""
    caja(w / 2, 0, -13., w, 5.2, .3, 'ladrillo'); choca(w / 2, -13, w, .4); [(caja(x, 0, -6.6, .3, 3., 13., 'ladrillo'), choca(x, -6.6, .3, 13.)) for x in (.15, w - .15)]; [caja(i * 3.1 + 1.6, .02, -9.8, .1, .01, 5., 'linea', lados='t') for i in range(6)]; caja(2., 0, -1.6, 2., 2.4, 1.6, 'cartelv', tapa='verde'); choca(2., -1.6, 2., 1.6); caja(2., 1., -.78, 1.4, .9, .04, 'luzf', lados='f'); luz(2., 1.6, .4, 'd0e4ff', 1.1, 5.5, 'titila', .8)
    with con(w - 3, .2): tubo((0, 0, 0), (0, 4.4, 0), .08, .08, 'fierroc', 6); redondo(0, 0, .14); cartel('E', 0, 3.4, 1.2, 1.2, '2450a0', 'f0f0f0', 25, True)
    cartel('PLAYA · HORA $ 900', 2., 2.45, 3.6, .5, 'e0b030', '1c1a1e', 9, z=-2.2) if False else None
    for x, g, q in ((6.4, 88, 'corola'), (12.6, 92, 'etio')): auto(q, x, -9.6, g + giro_(), VEREDA)
    LUGAR['playa'] = [*W(w / 2, -4.)]
def banco_sm(w): cuerpo(w, 14., 'marmolt', 15, zocalo='granito'); [caja((i + .5) * w / 5, .5, .1, .8, 11.6, .5, 'gomez') for i in range(5)]; pisos(w, 5., 3, 4, vw=1.5, va=1.9); puerta(w / 2, 2., 3., 'fierro'); cartel('BANCO', w / 2, 3.6, 5., .8, '2a3a30', 'd8c890', 15)
def ropa(w): cuerpo(w, 7.4, 'rev_blanco', 14); pisos(w, 4.4, 1, 4); vidriera(w * .3, w * .45, 2.4); persiana(w * .76, w * .34, 2.6); cartel('LIQUIDACIÓN', w / 2, 3.2, w - 1.2, .85, 'c02838', 'f8f0e0', 16)

# ---------- el suelo y lo que hay en la calle ----------
def suelos():
    al = [C.eje.interpolate(s) for s in np.arange(4, C.eje.length, 1)]; ditch = calzada.buffer(1.3).difference(calzada.buffer(.35)); cordon = calzada.buffer(.35, join_style='round').difference(calzada)
    puentes = [Point(q).buffer(r) for q, r in zip(ESQUINAS, (15.5, 15., 23))]
    for s in (-86., -72., -61., -47.5, -36, -22., -12., 21., 32., 43., 58., 72., 86.): x, z = A(s); g = math.radians(rumbo(s)); d = np.array((math.cos(g), -math.sin(g))); n = np.array((-d[1], d[0])); w = 2.6 if s == 58. else 1.7; puentes.append(Polygon([tuple(np.array((x, z)) + d * a + n * b) for a, b in ((-w, -11), (w, -11), (w, 11), (-w, 11))]))
    acequia = ditch.difference(unary_union(puentes)).intersection(calzada.buffer(3)); vereda = MARCO.difference(calzada.buffer(.35)).difference(acequia); peatonal = LineString([(118, 23), (150, 29.6)]).buffer(6.5).difference(calzada.buffer(.35)); ancha = LineString(SM).buffer(18).difference(calzada.buffer(.35)).difference(acequia).difference(peatonal); nada = box(-900, -900, -890, -890)
    zonas = [('suelo_asfalto', calzada.intersection(MARCO), 0.), ('suelo_losa', cordon, VEREDA + .02), ('suelo_barro', acequia, -.42), ('suelo_plaza', peatonal.intersection(MARCO), VEREDA), ('suelo_losa', ancha.intersection(MARCO), VEREDA), ('suelo_vereda', vereda.difference(ancha).difference(peatonal), VEREDA)]
    return C.tiende(zonas, acequia, nada, False)
def micro(x, z, g):
    """Un micro atravesado en San Martín."""
    with con(x, z, g):
        en('fijo'); caja(0, .45, 0, 11., .95, 2.5, 'azul'); caja(0, 1.4, 0, 11., 1.15, 2.44, 'noche'); caja(0, 2.55, 0, 11., .45, 2.5, 'blanco', tapa='blanco'); [caja(-5.4 + i * 1.35, 1.4, 0, .14, 1.16, 2.52, 'blanco') for i in range(9)]; caja(0, .95, 0, 11.04, .16, 2.54, 'blanco'); [caja(a, .1, b, .95, .95, .3, 'goma') for a in (-3.6, 3.4) for b in (-1.14, 1.14)]; [caja(a, 3., 0, 1.6, .18, 1.2, 'telao') for a in (-2.6, 2.4)]; caja(5.53, .7, .8, .04, .25, .4, 'luzc'); caja(3.4, .5, 1.27, 1., 2.05, .04, 'oscuro', lados='f'); choca(0, 0, 11., 2.6, alto=3.); luz(5.9, .9, .8, 'ffe0a0', .9, 6., 'titila', .7)
def columna(x, z, g, prendido=True, tipo='fija'):
    """La luz alta de San Martín, de dos brazos."""
    with con(x, z, g): en('fijo'); tubo((0, 0, 0), (0, 7.6, 0), .13, .08, 'fierroc', 7); caja(0, 0, 0, .4, .4, .4, 'cemento'); redondo(0, 0, .18); en('techos'); [(tubo((0, 7.5, 0), (0, 7.9, s * 1.6), .05, .05, 'fierroc', 5), caja(0, 7.8, s * 1.9, .34, .16, .8, 'fierroc'), caja(0, 7.76, s * 1.9, .26, .05, .7, 'luzc' if prendido else 'noche', lados='fdip')) for s in (-1, 1)]; prendido and luz(0, 7.4, 0, 'ffc070', 3.4, 15., tipo, 1.4)
def cosas():
    for i, x in enumerate((-92, -66, -40, -14, 24, 50, 78)): farol(x, 7.4, i not in (3,), 'titila' if i in (1, 4) else 'fija')
    for i, x in enumerate((-79, -53, -27, 38, 64, 90)): farol(x, -7.4, i not in (1,), 'fija')
    s = lambda t, f: (lambda p, q: (p[0] + (q[0] - p[0]) * t + f * .977, p[1] + (q[1] - p[1]) * t + f * .214))(SM[1], SM[2]); u = lambda t, f: (lambda p, q: (p[0] + (q[0] - p[0]) * t + f * .977, p[1] + (q[1] - p[1]) * t + f * .214))(SM[1], SM[0])
    for q, g, on in ((s(.2, -10.4), 78, 1), (s(.42, -10.4), 78, 1), (s(.1, 10.4), 78, 1), (u(.18, -10.4), 78, 1), (u(.3, 10.4), 78, 0)): columna(*q, g, on)
    en('fijo')
    for x in (-88, -81, -69, -58, -44, -32, -25, -17, 18, 27.5, 36, 47, 66): X, Z = A(x, 7.2); arbol(X, Z, azar(1.8, 2.4))
    for x in (-84, -71, -60, -46, -34, -19, 20, 31, 45, 56, 71, 82): X, Z = A(x, -7.2); arbol(X, Z, azar(1.7, 2.1))
    for t in (.16, .27, .36): arbol(*s(t, -11.6), azar(2., 2.4)); arbol(*s(t, 11.6), azar(1.9, 2.2))
    for q in ((-96., -15., 'doce', 24), (-75., -5.4, 'corola', 186), (-63., -10.4, 'fitito', 12), (-50., -2.8, 'clasico', 172), (-36, -7.6, 'etio', 28), (-21., .6, 'toro', 184), (-4., -4.8, 'furgon', 150), (13., 4.6, 'corola', 20), (29., 1.4, 'fitito', -8), (43., 10.8, 'clasico', 196), (56, 7., 'etio', -20), (84., 19.6, 'doce', 170), (105., 34., 'corola', 100), (121., 8., 'etio', 62), (117., -14, 'clasico', 104)): auto(q[2], q[0], q[1], q[3])
    micro(112., 39., -12.); micro(122.5, -30., 8.)
    for x, z, g, q in ((-106., 6., 88, 'furgon'), (-108.4, -30, 86, 'corola'), (4.4, -18., 86, 'toro')): auto(q, x, z, g)
    # hasta dónde se puede ir: vallas en San Juan, en Reta y en la peatonal, y los micros en San Martín
    for c, w, g in (((-104.8, 9.), 22, 0), ((-107.8, -34.), 22, 0), ((4.4, -21.), 20, 0), ((131., 26.), 26, 90)):
        n = int(w / 2.3); [valla(c[0] + (i - (n - 1) / 2) * 2.35 * math.cos(math.radians(g)) + azar(-.3, .3), c[1] + (i - (n - 1) / 2) * 2.35 * math.sin(math.radians(g)) + azar(-.3, .3), g + azar(-12, 12)) for i in range(n)]; choca(c[0], c[1], w + 14, .6, g, alto=1.2)
    choca(-118., -12, .6, 60, alto=3.); [valla(-117.4, -19 + i * 2.3, 90 + azar(-8, 8)) for i in range(7)]; choca(100, 46., 60, .6, -8., alto=1.2); choca(124, -37., 44, .6, 8., alto=1.2)
    for x, f in ((-82., 3.4), (-55., -3.6), (-30., 5.6), (2., 4.6), (34., -4.4), (62., 4.8), (88., 9.6), (99., -4.2)): X, Z = A(x, f); tacho_fuego(X, Z)
    tacho_fuego(107., -4.)
    with alza():
        for x, f, n in ((-65., 11., 5), (-29., 11.2, 6), (-8., 10.6, 5), (39., 12.8, 5), (75., 13.4, 6), (-48., -9.6, 5), (50., -9.8, 4)): X, Z = A(x, f); bolsas(X, Z, n)
        X, Z = A(-78., 9.4); contenedor(X, Z, rumbo(-78)); X, Z = A(30., 9.6); contenedor(X, Z, rumbo(30) + 6); X, Z = A(-54., 9.4); banco(X, Z, rumbo(-54)); X, Z = A(80., 9.8); banco(X, Z, rumbo(80)); [banco(125. + i * 5, 25.4 + i, -12) for i in range(1)]
        [macetero(*p, .8) for p in ((103.4, -1.6), (105.4, -10.), (122.6, 30.8), (124.6, 17.2))]
    X, Z = A(93., 8.6); with_kiosco(X, Z, rumbo(93)); LUGAR['diarios'] = [X, Z + 1.6]
    papeles(-112, 116, 420)
    for x, f, r in ((-70, 2., 1.), (-33, 6., .8), (-5, -1., 1.), (27, 3., 1.1), (52, -2., .9), (76, 8., 1.2), (88, 4., 1.), (97, 1., .8)): mancha(*A(x, f), r)
def rayas():
    en('suelo'); L = lambda x, f, w, l, g, y=.012: (lambda q: [caja(q[0], y, q[1], w, .004, l, 'linea', giro=g, lados='t')])(A(x, f))
    for x in np.arange(-90, 94, 5.2):
        if all(abs(x - q[0]) > 13 for q in ESQUINAS) and R.random() > .12: L(x, 0, 2.4, .14, rumbo(x))
    for x, falta in ((-94.6, .1), (-3.4, .15), (16.2, .1), (97.4, .05)):
        for i in range(9): R.random() > falta and L(x, -4.2 + i * 1.04, 3., .5, rumbo(x))
    for i in range(15): caja(104.4 + i * 1.1, .012, 5.4 + i * .24, .5, .004, 3., 'linea', giro=-12, lados='t') # la que cruza San Martín
def fondo():
    """Lo que hay atrás, visto cuando la cámara sube por el Gómez: los techos de verdad de esas manzanas. El alto casi nunca está en el mapa: es estimado."""
    en('fondo'); d = json.load(open(f'{AQUI}/garibaldi-fondo.json')); calles = unary_union([LineString(l).buffer(w) for l, w in (([(-150, -14.2), (150, 29.6)], 11), ([(110.6, 20.5), (160., -204.)], 15), ([(6.5, -.4), (-1.4, -190)], 10), ([(-105.8, -11.5), (-114, -190)], 10), ([(-150, -88.), (133, -101)], 9))])
    ya = unary_union([Polygon([(c[0] + a * c[2] * math.cos(c[4]) + b * c[3] * math.sin(c[4]), c[1] - a * c[2] * math.sin(c[4]) + b * c[3] * math.cos(c[4])) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))]) for c in CHOCA if c[3] > 2. and c[5] > 5]).buffer(.4)
    cara([(-190, .13, -30), (190, .13, -30), (190, .13, -240), (-190, .13, -240)], 'membranar'); [caja(*(np.array(a) + (np.array(b) - a) * t).tolist()[:1], .14, float(a[1] + (b[1] - a[1]) * t), w, .02, 6.4, 'oscuro', giro=g, lados='t') for a, b, w, g in (((113, -56), (160, -204), 16, 12.4), ((4, -56), (-1.4, -190), 9, -2.4), ((-108, -56), (-114, -190), 9, -2.4)) for t in np.arange(0, 1, .04)]
    def bloque(p, h):
        for p in getattr(p, 'geoms', [p]):
            if p.geom_type != 'Polygon' or p.area < 14 or len(p.interiors): continue
            p = p.simplify(.3); P = list(p.exterior.coords)[:-1]; P = P[::-1] if p.exterior.is_ccw else P; m = elige(['rev_gris', 'rev_crema', 'rev_blanco', 'ladrillo', 'rev_ocre', 'rev_rosa']); t = elige(['membrana', 'membranar', 'chapa', 'membrana', 'chapa'])
            for (a, b), (c, e) in zip(P, P[1:] + P[:1]): cara([(c, 0, e), (a, 0, b), (a, h, b), (c, h, e)], m)
            for q in shapely.constrained_delaunay_triangles(p).geoms: Q = list(q.exterior.coords)[:3]; Q = Q if (Q[1][0] - Q[0][0]) * (Q[2][1] - Q[0][1]) - (Q[1][1] - Q[0][1]) * (Q[2][0] - Q[0][0]) < 0 else Q[::-1]; cara([(a, h, b) for a, b in Q], t, u=(1, 0, 0))
            x, z = p.representative_point().coords[0]; R.random() < .5 and tanque(x, h, z); R.random() < .4 and caja(x + 1.6, h, z + 1., 1.4, 1.8, 1.4, m)
            for (a, b), (c, e) in zip(P, P[1:] + P[:1]): # alguna ventana, de las paredes que se ven
                n = np.array((-(e - b), c - a)); L = np.hypot(*n); n = -n / max(L, .01)
                if L > 3 and max(n) > .6:
                    for y in np.arange(1.1, h - 1.6, 3.1):
                        for q in np.arange(1.5, L - 1, 3.): X, Z = a + (c - a) * q / L + n[0] * .06, b + (e - b) * q / L + n[1] * .06; caja(X, y, Z, 1., 1.3, .1, 'vidriol' if R.random() < .07 else 'noche', giro=math.degrees(math.atan2(n[0], n[1])), lados='f')
    reales = []
    for h, P in d['edificios']: p = Polygon(P).buffer(0).difference(ya).difference(calles); reales.append(p); bloque(p, h or azar(3.6, 7.) + (R.random() < .16) * azar(5, 14))
    todo = unary_union(reales + [ya, calles]).buffer(.3) # donde el satélite no marcó nada, casas bajas y patios
    for x in np.arange(-140, 176, 11.5):
        for z in np.arange(-190, -24, 13.):
            p = box(x + azar(0, 1.5), z + azar(0, 3), x + 11.3, z + 12.6).difference(todo)
            if R.random() < .8: bloque(p, azar(3., 4.6))
            elif p.area > 60: q = p.representative_point(); ARBOLES.append([round(q.x, 2), VEREDA + .5, round(q.y, 2), azar(1.8, 2.8), 0])

if __name__ == '__main__':
    bpy.ops.wm.read_factory_settings(use_empty=True); texturas()
    with alza():
        fila(-95., [(16, liga), (11, laboratorio), (9, vinoteca), (12, salud), (16, libreria), (11, juguetes), (16, galeria_t)], 12.2); fila(14.2, [(13, burger), (9.5, comida), (14, confiteria), (19, playa)], 14.4)
        with con(69.9, -1.9, -12.05): gomez()
        g = 77.6; d = (math.cos(math.radians(g)), -math.sin(math.radians(g))); x, z = 101.2, -18.4
        for w, que in ((11, ropa), (15, banco_sm)):
            with con(x, z, g): en('frente'); que(w - .04)
            x += w * d[0]; z += w * d[1]
        sur(-95, -4, 12.4); sur(16, 90, 14.); en('sur')
        for x0, z0, x1, z1, al, m in ((-128, -44, -114, -16, 3.6, 'rev_crema'), (-128, 0, -113, 20, 3.4, 'rev_ocre'), (125.4, 34, 136, 56, 4., 'rev_gris'), (127, -30, 136, 16, 3.8, 'rev_crema'), (76, 36, 92, 56, 4., 'rev_blanco')): esquina_sur((x0, z0, x1, z1), al, m)
    mascara, acequia, zonas = suelos(); cosas(); rayas(); fondo(); LUGAR['escondido'] = [*A(39., 11.6)]
    termina('garibaldi', mascara, {'sanmartin': SM})
