"""Av. España, de Espejo a Necochea, la plaza San Martín (plaza.py) y la Basílica de San Francisco por fuera. Calles, esquinas, largos de cada frente y planta de la basílica salen del mapa, a escala
(© colaboradores de OpenStreetMap, Microsoft y Google, por Overture Maps, ODbL). Los frentes son los del Cap. 6 publicado (frentes.py). Todos están en la vereda oeste,
así que miran a la cámara; la de enfrente va baja, para no tapar la calle. Escribe modelos/espana.glb, arte/*-espana.png, arte/frentes.png, arte/basilica.png y datos/*-espana.
    [MUESTRAS=16] python herramientas/avenida.py
Metros. El cero es el cruce de España y Gutiérrez; el mundo va girado 12,2 grados para que España quede derecha: x al este, z al sur."""
import contextlib
import ciudad as C
from ciudad import *
from piezas import _y
import frentes as FR, plaza as PZ, cuadra as CU
from frentes import ES, BA, F, frente, solo_pared

PRENDE.add('vidriol'); SUF = C.SUF = '-espana'; X0, Z0, ANCHO, FONDO = C.X0, C.Z0, C.ANCHO, C.FONDO = -124., -184., 270., 448.
MURO, ESTE = 10.5, 9.4 # a cuánto del medio de la calle están los frentes de cada lado
ESPEJO, GUTI, NECO = 119.3, 0., -121.5 # las esquinas
SARMIENTO = 227. # donde terminan los frentes de la cuadra del 1100: Sarmiento es peatonal, así que no corta la vereda
A = C.A = lambda s, f=0.: (-f, -s) # s: cuánto al norte de Gutiérrez; f: cuánto al oeste del medio
rumbo = C.rumbo = lambda s: 90.
C.ALEM = [[-152, 0], [264, 0]]
C.CALLES = {'espana': ([(0, 290), (0, -200)], 5.2), 'espejo': ([(-140, ESPEJO), (90, ESPEJO)], 4.4), 'gutierrez': ([(-140, GUTI), (190, GUTI)], 4.6), 'necochea': ([(-140, NECO), (190, NECO)], 5.), 'patricias': ([(-118.4, -200), (-118.4, -60)], 5.), 'julio': ([(118.2, 290), (118.2, -200)], 5.)}
ESQUINAS = C.ESQUINAS = [(0, ESPEJO), (0, GUTI), (0, NECO)]; MARCO = C.MARCO = box(X0, Z0, X0 + ANCHO, Z0 + FONDO); C.eje = LineString([(0, 264), (0, -190)])
calzada = unary_union([LineString(p).buffer(w, cap_style='flat', join_style='mitre') for p, w in C.CALLES.values()]).buffer(2.6).buffer(-2.6); C.calzada = calzada
# ---------- la basílica: su frente, en (BX, BZ), mira al este ----------
BX, BZ, BS = -21., -150.5, 13.1; BA.ALTO = 18; BA.CALLE = -18 / BA.U; ATRIO = 18 / BS; m_ = lambda a: a * BA.U / BS # medidas de allá a metros
def basilica_():
    """La de basilica3d.py, entera, con el techo que en el juego de costado no se veía."""
    F.grupo('_'); BA.basilica(lambda x: F.grupo('_'), 0, 0); en('iglesia'); FR._entrega(BX, BZ, 90, BS, (0, 0), 'basilica', escalones=ATRIO); en('iglesia')
    with con(BX, BZ, 90): # x: a la derecha del frente (norte); z: negativo hacia el fondo
        l0, l1, h, a = -m_(95), -m_(95 + 396), ATRIO + m_(108), m_(55); me = (l0 + l1) / 2; L = l0 - l1
        for s in (-1, 1): P = [(s * a, h, l0), (s * a, h, l1), (0, h + 2.6, l1), (0, h + 2.6, l0)]; cara(P if s > 0 else P[::-1], 'tejuela', u=(0, 0, 1))
        caja((a + m_(99)) / 2, 0, me, m_(44), ATRIO + m_(64), L, 'rev_rosa', tapa='tejuela'); caja(0, ATRIO + m_(60), me, a * 2 - .3, h - ATRIO - m_(60) - .1, L - .3, 'rev_rosa', lados='di'); caja(0, 0, l1 - .2, m_(200), h, .5, 'rev_rosa')
        cara([(-a, h, l0 + .05), (a, h, l0 + .05), (0, h + 2.6, l0 + .05)], 'rev_rosa'); tubo((0, h + 2.4, l0 + .2), (0, h + 5.2, l0 + .2), .09, .07, 'hierro', 5); caja(0, h + 4.1, l0 + .2, 1.3, .14, .14, 'hierro') # la cruz, atrás del frente
        # contra qué se choca: la nave, los cuerpos de los costados, los pilares y la pared de las tres puertas
        choca(0, (l1 - m_(39.5)) / 2, m_(204), m_(39.5) * -1 - l1); [choca(s * m_(89), -m_(68), m_(26), m_(56)) for s in (-1, 1)]
        for p, w in BA.PIL: choca(m_(p + w / 2), -m_(1), m_(w + 5), m_(15), alto=9.)
        for s in (-1, 1): choca(s * m_(76), -m_(33), m_(8), m_(14)) # los costados del pórtico, al lado de su arco
        luz(0, ATRIO + m_(56), -m_(26), 'ffc878', 3.2, 13., 'fija', 1.5); luz(0, ATRIO + 1.6, 3.4, 'ffb860', 1.6, 10., 'fija', .8)
        LUGAR['puerta'] = [*W(0, -m_(35))]; LUGAR['atrio'] = [*W(0, 1.2)]; LUGAR['escalera'] = [*W(0, 9.)]; LUGAR['iglesia'] = [*W(0, -m_(20))]
    # la puerta del costado, sobre Necochea: por ahí salen
    pa = -m_(95) - (BA.PUERTA + .5) * m_(44); x, z = BX + pa, BZ + m_(99); LUGAR['costado'] = [x, z + 1.6]; luz(x + 1.6, 3.2, z + 1.2, 'ffc078', 1.5, 7., 'fija', .9)
def escalones(P):
    """El atrio y la escalinata en el mapa de alturas: siete escalones de 20 centímetros."""
    h, w = P.shape; X, Z = np.meshgrid((np.arange(w) + .5) / PM + X0, (np.arange(h) + .5) / PM + Z0); a, d = -(Z - BZ), -(X - BX); U, S = BA.U, BS
    for i in reversed(range(7)):
        r, x0, x1, z0 = (34 + i * 3) / S, (-84 * U - i * 13) / S, (90 * U + i * 2) / S, (-32 - i * 12) / S; F_ = 40 * U / S
        q = (a > x0) & (a < x1) & (d > z0) & (d < F_) & ~((a < x0 + r) & (d < z0 + r) & (np.hypot(a - x0 - r, d - z0 - r) > r)); P[q] = round((1 + VEREDA + ATRIO * (7 - i) / 7) * 50)
    return P
# ---------- las dos cuadras ----------
def atras(z0, z1, alto, f=13., m='rev_gris', x=-MURO, techo='membrana'):
    """El cuerpo del edificio, atrás del frente: el techo, con lo que tiene arriba."""
    w = z0 - z1
    with con(x, z0, 90): en('techos'); caja(w / 2, 0, -f / 2 - 2.2, w - .1, alto, f - 4.4, m, tapa=techo); caja(w / 2, alto - .05, -2.3, w - .1, .1, 4.4, techo, lados='t'); terraza(w, alto, f); [caja(s, alto, -f / 2, .24, .6, f - .2, m, tapa='cemento') for s in (.14, w - .14)]; caja(w / 2, alto, -.2, w, .6, .24, m, tapa='cemento'); choca(w / 2, -f / 2, w, f); _ = en('frente')
SUCURSAL = -70. # dónde empieza la sucursal chica: pegada al banco de piedra, al final del Edificio Buci
GASTA = (18, 18, 6882) # cuántos dados tiraban los edificios que estaban antes en esos lugares
def platano(x, z, r, h):
    """El plátano de las veredas de España: tronco claro y manchado, que se abre arriba, y la copa alta. h: dónde empieza la copa."""
    tubo((x, -.1, z), (x + .06, h * .62, z), .27, .21, 'corteza', 8); P = (x + .06, h * .62, z); redondo(x, z, .3)
    for a, b, c in ((.34, .1, 1.), (-.26, .24, 1.06), (.02, -.34, .96)): m = (x + a * r, h * .62 + (h + r * .4 - h * .62) * .55, z + b * r); tubo((P[0], P[1] - .1, P[2]), m, .15, .11, 'corteza', 6); tubo(m, (x + a * r * 1.5, (h + r * .45) * c, z + b * r * 1.5), .11, .06, 'corteza', 5)
    C.ARBOLES.append([round(x, 2), round(VEREDA + h - 3.2, 2), round(z, 2), round(r, 2), 0])
def _franjas_iglesia(z):
    """Las franjas amarillas y negras de ese paredón, que es el de una playa de estacionamiento: de la foto."""
    with con(-15.05, z, 90): CU.franjas(18., 1.15, .1)
def cuadras():
    en('frente'); x = -MURO; w = lambda m: round(m * 20)
    [F.grupo('_') or ES.edificio(0, w(a), *q) or F.GRUPOS.pop('_') for a, q in ((12, ('casona', (190, 170, 140), 'MERCERIA', (92, 48, 58))), (12.4, ('ladrillo', (160, 92, 72), 'ELECTRO', (40, 62, 96))))] # los dos frentes inventados que había acá no van más: se dibujan y se tiran para que los otros salgan idénticos
    for q, (z, que) in enumerate(((150, CU.vecino), (143.4, CU.esquina))):
        with CU.aparte(1190 + q, GASTA[q]), con(x, z, 90): que()
    with CU.aparte(1210, GASTA[2], 2722530810), con(x, 113, 90): CU.hotel()
    with CU.aparte(235), con(-43.8, 113, 0): CU.espejo_()
    for z, que in ((92, CU.casa), (80, CU.negocios), (50.1, CU.porton)): # el orden de la cuadra es el de verdad: cuadra.py
        with con(x, z, 90): que()
    en('frente'); frente(ES.gremial, x, 72, 90, 184); atras(72, 62.8, 13.2); frente(ES.super_express, x, 62.8, 90, 254, abierto=False, marquesa=True, vidrio=True); atras(62.8, 50.1, 18.9)
    frente(ES.hipotecario, x, 44, 90, True) # el ala, la entrada en diagonal y la placita
    with con(x, 44, 90):
        en('techos'); caja(5.5, 0, -9.6, 11, 13.9, 10.2, 'rev_ocre', tapa='tejuela'); caja(5.5, 0, -22, 11, 13.9, 14.6, 'rev_ocre', tapa='tejuela'); caja(5.5, 13.9, -22, 11, 4.8, 14, 'rev_ocre'); [cara([(a, 18.72, b) for a, b in P], 'tejuela', u=(1, 0, 0)) for P in (((11, -10), (25.1, -15.15), (25.1, -29), (11, -29)), ((11, -14.9), (11, -29), (0, -29), (0, -14.9)))]; en('frente')
        choca(5.5, -14.5, 11, 29); choca(17.5, -14., 15., 3., 20); choca(30.1, -17.2, 10., 4.); choca(18.5, -11.3, 12.4, 2.6, 20, alto=.8); choca(18., -27., 14., 6.); LUGAR['placita'] = [*W(20., -5.)]
        [choca(11 + (a + w / 2) / 20, -(b + f / 2) / 20, w / 20 + .2, f / 20 + .2, alto=1.) for a, b, w, f in ES.CANTEROS_H]
        u, v = math.cos(math.radians(20)), math.sin(math.radians(20)); D = lambda s, o: (11 + u * s + v * o, -10 - v * s + u * o) # a lo largo del frente, y saliendo de él
        for q, t in ((0., 'fija'), (15., 'titila')): a, b = D(q, 3.3); redondo(a, b, .42, 1.); luz(a, 4.2, b, 'ffd890', 1.8, 9., t, 1.)
        luz(5.5, 4., 1.6, 'ffc478', 1.4, 8., 'titila', .6); a, b = D(7.5, 2.4); luz(a, 5.4, b, 'ffcf90', 2., 11., 'fija', .5)
        en('suelo') # el óvalo de piedra negra del piso
        for r0, r1, k in ((2.7, 2.35, 'granegro'), (1.7, 1.5, 'granegro'), (.9, .0, 'cementoo')):
            for i in range(28): t = lambda q, r: (lambda e: (e[0], .02, e[1]))(D(7.5 + math.cos(q) * r * 1.5, 5.6 + math.sin(q) * r * .8)); a, b = i / 28 * math.tau, (i + 1) / 28 * math.tau; P = [t(a, r0), t(b, r0), t(b, r1), t(a, r1)][:3 if r1 == 0 else 4]; n = np.cross(np.subtract(P[1], P[0]), np.subtract(P[2], P[0])); cara(P if n[1] > 0 else P[::-1], k)
        en('frente')
    z = -9.
    for i in range(3): (frente if i == 0 else solo_pared)(ES.hotel_blanco, x, z - i * 9.5, 90)
    atras(z, z - 28.5, 11.9, m='rev_blanco'); frente(ES.torre_ladrillo, x, -37.5, 90); solo_pared(ES.torre_ladrillo, x, -46.5, 90, nombre=' '); frente(ES.sucursal, x, SUCURSAL, 90)
    with CU.descarta(): atras(-37.5, -55.5, 16.6); atras(-55.5, -60.5, 7.4); F.grupo('_'); ES.edificio(0, 290, 'deco', (150, 146, 138), 'OPTICA', (48, 70, 92)); F.GRUPOS.pop('_'); atras(-60.5, -75, 12.4) # acá había una óptica inventada: el terreno es del Buci
    with CU.aparte(1300): atras(-37.5, SUCURSAL, 16.6, m='ladrillo'); atras(SUCURSAL, -75, 7.4, m='rev_ocre')
    with CU.aparte(1301), con(-18., -50., 90): CU.buci()
    en('frente')
    frente(ES.banco_piedra, x, -75, 90, 780); atras(-75, -111.7, 11.4, 16., 'rev_crema')
    with FR.aparte(1302): solo_pared(ES.torre_ladrillo, x, -55.5, 90, nombre=' '); solo_pared(ES.torre_ladrillo, x, -64.5, 90, w(5.5), nombre=' ') # el Buci sigue hasta la sucursal
    en('frente'); caja(x + .06, 0, SUCURSAL + .14, .2, 16.5, .28, 'hormigon') # donde termina
    with con(x, 72, 90): luz(5.8, 2.2, 1.8, 'fff0c0', 1.8, 8., 'fija', .7); LUGAR['gremial'] = [*W(5, 2.4)]
    with con(x, 62.8, 90): luz(5, 3., 1.9, 'ff7a38', 2.2, 8., 'titila', .9); LUGAR['super'] = [*W(5, 1.5)]
    with con(x, -9, 90): luz(8.3, 2.4, 1.4, 'ffcf88', 1.7, 7., 'fija', .7); luz(4., 4.4, 2.4, 'dfe8ff', 1., 7., 'fija', .6); LUGAR['hotel'] = [*W(8, 2.)]
    with con(x, SUCURSAL, 90): luz(1.9, 2.2, 1.4, 'dff0e8', 1.5, 7., 'titila', .6)
    with con(x, -37.5, 90): luz(1.8, 2.2, 1.6, 'ffd8a0', 1.1, 6., 'fija', .5)
    # las otras esquinas del oeste: patios y casas, atrás de lo que se ve
    en('techos'); [(caja(a, 0, b, w, h, f, m, tapa=t), choca(a, b, w, f)) for a, b, w, f, h, m, t in ((-34, 137, 20, 25, 6., 'rev_crema', 'chapa'), (-60, 137, 28, 25, 5., 'rev_rosa', 'membranar'), (-88, 137, 24, 25, 7., 'rev_gris', 'membrana'), (-34, 86, 20, 24, 5.6, 'rev_celeste', 'chapa'), (-60, 92, 30, 36, 6.4, 'ladrillo', 'membrana'), (-88, 92, 24, 36, 5., 'rev_verde', 'chapa'), (-40, 58, 26, 28, 5., 'rev_blanco', 'membranar'), (-72, 58, 34, 28, 7., 'rev_crema', 'membrana'), (-70, 24, 38, 32, 6., 'rev_ocre', 'chapa'),
        (-36, -24, 24, 29, 7., 'rev_gris', 'membrana'), (-66, -24, 32, 29, 5., 'rev_rosa', 'chapa'), (-92, -24, 18, 29, 6., 'ladrillo', 'membrana'), (-42, -57, 36, 34, 5.6, 'rev_celeste', 'membranar'), (-80, -57, 38, 34, 6.6, 'rev_crema', 'chapa'), (-38, -94, 22, 40, 8.6, 'rev_crema', 'membrana'), (-64, -94, 28, 40, 5., 'rev_verde', 'chapa'), (-90, -94, 20, 40, 7., 'rev_gris', 'membranar'))]
    # al norte de la iglesia: la pared rosada, con el jardín atrás
    en('frente'); z = BZ - m_(102); caja(-15.4, 0, z - 9, .5, 3.2, 18., 'rev_rosa', tapa='marmol'); choca(-15.4, z - 9, .6, 18); caja(-18.4, 0, z - .4, 6., 3.2, .5, 'rev_rosa', tapa='marmol'); choca(-18.4, z - .4, 6, .6); caja(-15.4, 0, z - 9, .62, .7, 18., 'marmolt'); _franjas_iglesia(z); [palmera(a, z - b, c) for a, b, c in ((-20, 6, 7.4), (-24, 13, 6.))]; [arbol(a, z - b, 2.6) for a, b in ((-19, 11), (-26, 5), (-31, 12), (-39, 6))]
def al_sur():
    """España entre Espejo y Sarmiento, que no estaba: los frentes del oeste, los techos del este y lo que hay atrás. El largo de cada uno sale del mapa y de las fotos."""
    with CU.aparte(1400):
        z = 150.
        for que, w in ((CU.obra_social, 9.4), (CU.rosado, 23.6), (CU.playa, 15.0), (CU.sarmiento, SARMIENTO - 198.)):
            z += w
            with con(-MURO, z, 90): que(w)
        en('techos'); [(caja(a, 0, b, w, h, f, m, tapa=t), choca(a, b, w, f)) for a, b, w, f, h, m, t in ((-40, 168, 26, 30, 7., 'rev_crema', 'membrana'), (-72, 170, 34, 34, 5.6, 'rev_rosa', 'chapa'), (-40, 213, 24, 28, 5., 'rev_gris', 'membranar'), (-72, 208, 34, 34, 6.4, 'ladrillo', 'membrana'))]
        sur(-228, -150, ESTE); [esquina_sur((23, a, 52, b), 3.5, m) for a, b, m in ((154, 190, 'rev_crema'), (194, 226, 'rev_celeste'))]
        caja(-112, 0, -94, 16, 6., 40, 'rev_crema', tapa='membrana'); choca(-112, -94, 16, 40); sur(-262, -243, ESTE); [esquina_sur((-40, 244, -12, 262), 3.4, 'rev_ocre')]
def patricias():
    """La esquina de Necochea y Patricias Mendocinas: la estación, lo que hay atrás y las vallas."""
    with CU.aparte(1410):
        with con(-113., -134.6): CU.estacion()
        en('techos'); caja(-101, 0, -171.6, 24, 6.4, 20, 'rev_gris', tapa='membrana'); choca(-101, -171.6, 24, 20)
def vallas_patricias():
    with CU.aparte(1411): [valla(-112.2 + azar(-.2, .2), NECO + (i - 3) * 2.35, 90 + azar(-10, 10)) for i in range(7)]; choca(-112.2, NECO, .6, 26, alto=1.2); auto('corola', -95.4, -141.6, 91); auto('fitito', -106.3, -144.4, 92); bolsas(-94.2, -135.4, 4)
def calle_sur():
    """Lo de la calle de esa cuadra: faroles, plátanos, autos y las vallas de Sarmiento, que es hasta donde se puede ir."""
    with CU.aparte(1401):
        for s, f, p in ((-196, 6.6, 1), (-224, 6.6, 1), (-182, -6.6, 0), (-210, -6.6, 1)): farol(s, f, bool(p), 'titila' if s == -224 else 'fija')
        en('fijo'); [platano(-7.7, z, azar(1.8, 2.3) + 1.1, 8.2) for z in (154.5, 167, 177.6, 201.4, 212, 223)]; [platano(7.7, z, azar(1.7, 2.1) + .6, 5.) for z in (154, 172, 190, 208, 224)]
        for q in (('taxi', -3.9, 163, 91), ('doce', -3.8, 176, 89), ('corola', 3.8, 168, 270), ('furgon', -1., 194, 130), ('clasico', 3.9, 205, 268), ('taxi', -3.9, 214, 90)): auto(*q)
        for x in (-16, -23, -30): arbol(x, 235, 2.1); banco(x + 3.4, 234.4, 180)
        choca(20.7, 8., 5., .6) # por atrás de las casas del este había un pasillo por donde salirse del mapa
        bolsas(-9., 183, 4); bolsas(-9., 205., 5); contenedor(-7.4, 196., 90); tacho_fuego(-2.6, 186.); papeles(-250, -152, 200); mancha(1, 158, 1.); mancha(-2, 203, .9); semaforo(-6.6, 229.4, 90); chapa(-8.6, 228.6, 'SARMIENTO', 0)
        for (x, z), w, g in (((0, 231.6), 22, 0), ((-14.5, 234.6), 16, 90), ((14.5, 234.6), 16, 90)): n = int(w / 2.3); a, b = math.cos(math.radians(g)), -math.sin(math.radians(g)); [valla(x + (i - (n - 1) / 2) * 2.35 * a + azar(-.3, .3), z + (i - (n - 1) / 2) * 2.35 * b + azar(-.3, .3), g + azar(-10, 10)) for i in range(n)]; choca(x, z, w + 8, .6, g, alto=1.2)
def enfrente():
    """La vereda este, baja y de espaldas."""
    sur(-150, -125, ESTE)
    with CU.descarta(): sur(-113, -6.4, ESTE)
    with CU.aparte(1403): # enfrente del 1224, de la foto: entre dos edificios, una entrada con un cantero y un portón azul
        sur(-113, -73, ESTE); sur(-59, -6.4, ESTE); en('sur'); caja(18.6, 0, 62.4, .2, 2.3, 6.8, 'marmolt'); choca(18.6, 62.4, .4, 7.); caja(18.6, 0, 69.3, .16, 2.4, 7., 'azul'); choca(18.6, 69.3, .4, 7.4); [caja(18.5, 0, z, .3, 2.5, .3, 'fierro') for z in (59.1, 65.8, 72.9)]
        tubo((13.6, 0, 62.6), (13.6, .55, 62.6), 2., 2., 'cementoo', 14, 'marron'); redondo(13.6, 62.6, 2.05, .8); [bola((13.6 + a, .95 + h, 62.6 + b), r, 'verde', 5, 8) for a, b, h, r in ((-.7, .3, 0, .8), (.6, -.4, .2, .95), (.2, .8, .1, .7))]; arbol(13.9, 62.3, 1.5); [tubo((11., 0, z), (11., .9, z), .07, .07, 'azul', 6) for z in (65.4, 68.4, 71.4)]; caja(16.6, 0, 72.3, 2.2, 1.2, .9, 'azul', tapa='cementoo'); choca(16.6, 72.3, 2.2, 1.)
    en('sur');  sur(128, 184, ESTE)
    for x0, z0, x1, z1, al, m in ((23, 126, 52, 150, 3.4, 'rev_ocre'), (23, 8, 52, 112, 3.6, 'rev_gris'), (23, -184, 31, -131.6, 3.6, 'rev_rosa')): esquina_sur((x0, z0, x1, z1), al, m)
def suelos():
    ditch = calzada.buffer(1.3).difference(calzada.buffer(.35)); cordon = calzada.buffer(.35, join_style='round').difference(calzada); puentes = [box(-14, z - 13, 14, z + 13) for _, z in ESQUINAS] + [box(-14, SARMIENTO, 14, 264), box(-60, NECO - 8, -13, NECO + 8), box(-112, NECO - 8, -72, NECO + 8), box(-124, NECO - 12, -108, NECO + 12), box(-13, -166, -3, -130), box(-13, 13, -3, 33)] + PZ.PUENTES
    for z in (230, 216, 205, 190, 181, 166, 156, 143, 131, 101, 87, 76, 67.6, 58, 48.6, 38.6, -16, -26, -35, -43, -52, -58, -68, -80, -90, -100): puentes.append(box(-9, z - 1.6, -3, z + 1.6))
    for z in (222, 200, 180, 160, 140, 100, 80, 60, 40, 22, -20, -40, -80, -100, -140, -160): puentes.append(box(3, z - 1.4, 9, z + 1.4))
    acequia = ditch.difference(unary_union(puentes)).intersection(calzada.buffer(3)); vereda = MARCO.difference(calzada.buffer(.35)).difference(acequia); atrio = box(-88.4, -184, -5, NECO - 5).intersection(vereda); plz = box(-26, 7.4, -MURO, 33).intersection(vereda)
    q = C.tiende([('suelo_asfalto', calzada.intersection(MARCO), 0.), ('suelo_losa', cordon, VEREDA + .02), ('suelo_barro', acequia, -.42), ('suelo_placita', plz, VEREDA), ('suelo_losa', atrio, VEREDA), ('suelo_sanmartin', PZ.PLAZA.difference(PZ.PASTO).difference(PZ.ADOQUIN).intersection(vereda), VEREDA), ('suelo_pasto', PZ.PASTO, VEREDA + .03), ('suelo_franja', PZ.ADOQUIN, VEREDA + .01), ('suelo_vereda', vereda.difference(atrio).difference(plz).difference(PZ.PLAZA), VEREDA)], acequia, PZ.PASTO, False)
    C.PISO = escalones(C.PISO.copy()); C.PISO.tofile(f'{RAIZ}/datos/piso{SUF}.bin')
    en('suelo'); [caja((a + c) / 2, -.3, (b + d) / 2, c - a, .01, d - b, 'vidrio', lados='t') for p in getattr(acequia, 'geoms', [acequia]) for a, b, c, d in [p.bounds] if min(c - a, d - b) < 1.2]
    return q
def semaforo(x, z, g):
    with con(x, z, g): en('fijo'); [caja(0, i * .5, 0, .16, .5, .16, ('amarillo', 'negro')[i % 2]) for i in range(7)]; caja(0, 3.5, .1, .34, .95, .3, 'amarillo'); [caja(0, 3.62 + i * .28, .27, .2, .2, .04, k, lados='f') for i, k in enumerate(('verde', 'amarillo', 'rojo'))]; redondo(0, 0, .16)
def chapa(x, z, t, g):
    with con(x, z, g): en('fijo'); tubo((0, 0, 0), (0, 2.9, 0), .05, .05, 'fierroc', 5); cartel(t, 0, 2.6, 2.3, .42, '2450a0', 'f0f0f0', 11, z=.06)
def cosas():
    for i, s in enumerate((-140, -104, -82, -61, -36, -22, 18, 36, 58, 80, 104, 136, 168)): farol(s, 6.6, i not in (4, 9), 'titila' if i in (2, 7) else 'fija')
    for i, s in enumerate((-126, -92, -70, -48, -26, 14, 44, 70, 94, 130, 152)): farol(s, -6.6, i not in (3, 6), 'fija')
    en('fijo')
    for z in (146, 139, 105.6, 96.2, 83.6, 73.4, 50., 41.4, -13.4, -30.6, -40.6, -49.6, -62., -69.2, -85, -95, -105): platano(-7.7, z, azar(1.8, 2.3) + 1.1, 8.2)
    for z in (136, 106, 90, 72, 54, 34, 16, -14, -32, -50, -72, -90, -108, -136, -152, -170): platano(7.7, z, azar(1.7, 2.1) + .6, 5.)
    for x in (-38, -49, -66, -78, -85.5): arbol(x, NECO - 6.6, 2.1); arbol(x + 4, NECO + 6.6, 2.)
    for q in ((-3.9, 97, 'taxi', 92), (-3.8, 78, 'corola', 88), (3.9, 86, 'fitito', 270), (3.8, 63, 'taxi', 268), (-1.2, 41., 'furgon', 118), (3.7, 31, 'clasico', 90), (-3.9, -20., 'doce', 90), (1.2, -33, 'taxi', 64), (-3.8, -47, 'clasico', 91), (3.9, -58, 'toro', 270), (-1.8, -79, 'fitito', 142), (3.7, -94, 'taxi', 92), (3.8, -146, 'corola', 90), (-3.9, -168, 'furgon', 88)): auto(q[2], q[0], q[1], q[3])
    for x, z, g, q in ((-30, ESPEJO - 1.5, 4, 'taxi'), (-19, GUTI + 1.6, 172, 'furgon'), (-31, GUTI - 2., 6, 'etio'), (-52, NECO + 2.6, 0, 'toro'), (-68, NECO + 3.2, 180, 'clasico'), (-80, NECO + 2.8, 2, 'corola'), (19, GUTI - 1, 170, 'doce'), (18, NECO + 1, 12, 'clasico')): auto(q, x, z, g)
    # hasta dónde se puede ir: Espejo, Gutiérrez, el lado este de Necochea y España más al norte
    for c, w, g in (((0, 126.6), 22, 0), ((-15., ESPEJO), 16, 90), ((14., ESPEJO), 16, 90), ((-15.6, GUTI), 15, 90), ((0, -173.), 22, 0)):
        with CU.descarta() if c[1] == 126.6 else contextlib.nullcontext(): # la de España y Espejo ya no está: se puede seguir hasta Sarmiento
            n = int(w / 2.3); a, b = math.cos(math.radians(g)), -math.sin(math.radians(g)); [valla(c[0] + (i - (n - 1) / 2) * 2.35 * a + azar(-.3, .3), c[1] + (i - (n - 1) / 2) * 2.35 * b + azar(-.3, .3), g + azar(-10, 10)) for i in range(n)]; choca(c[0], c[1], w + 8, .6, g, alto=1.2)
    choca(-16, -174, .6, 12)
    for x, z in ((-3., 109.), (2.4, 71.), (-2.4, 20.), (3.2, -14.), (2., -70.), (-3., -112.)): tacho_fuego(x, z)
    [semaforo(*q) for q in ((-6.6, 6.4, 90), (6.4, -6.2, 0), (-6.8, NECO + 6.8, 90), (6.4, NECO - 6.6, 0), (-6.6, ESPEJO - 6., 90))]
    [chapa(*q) for q in ((-8.6, 7.4, 'AV. ESPAÑA', 90), (-9.9, 7., 'GUTIÉRREZ', 0), (-8.8, -114.6, 'AV. ESPAÑA', 90), (-13.6, NECO - 6.6, 'NECOCHEA', 0), (-8.6, 111., 'ESPEJO', 0))]
    with alza():
        for x, z, n in ((-9.2, 90, 5), (-9., 69, 4), (-9., -39.6, 5), (-9., -71.5, 6), (8.2, 26, 5), (8.4, -64, 5)): bolsas(x, z, n)
        contenedor(-7.4, -24.4, 90); contenedor(7.5, 46., 90)
        [(tubo((-6.4, 0, z), (-6.4, .55, z), .13, .11, 'hierro', 7), redondo(-6.4, z, .15, .6)) for z in np.arange(-164, -132, 3.2)] # los bolardos de la iglesia
    papeles(-150, 176, 520)
    for x, z, r in ((-2, 84, 1.), (3, 47, .9), (-7.6, 27, .8), (1, 6, 1.1), (-3, -28, 1.), (2, -52, .9), (-1, -88, 1.2), (4, -106, .8), (-1, -118, 1.)): mancha(x, z, r)
def rayas():
    en('suelo'); r = lambda x, z, w, l: caja(x, .012, z, w, .004, l, 'linea', lados='t')
    for z in np.arange(-170, 148, 5.2):
        for x in (-1.75, 1.75): all(abs(z - q[1]) > 12 for q in ESQUINAS) and R.random() > .12 and r(x, z, .14, 2.4)
    for z in (ESPEJO - 8.6, 8.4, -8.6, NECO + 9., NECO - 9.): [R.random() > .1 and r(-4.4 + i * 1.1, z, .5, 3.) for i in range(9)]
    for x in (-8.6, 8.4): [R.random() > .1 and r(x, z + i * 1.05, 3., .5) for z in (GUTI - 3.8, NECO - 4.2, ESPEJO - 3.6) for i in range(8)]
    with CU.aparte(1402): # la cuadra que sigue, hasta Sarmiento
        for z in np.arange(152.6, 226, 5.2): [R.random() > .12 and r(x, z, .14, 2.4) for x in (-1.75, 1.75)]
        for z in (ESPEJO + 8.6, 234.): [R.random() > .1 and r(-4.4 + i * 1.1, z, .5, 3.) for i in range(9)]
if __name__ == '__main__':
    bpy.ops.wm.read_factory_settings(use_empty=True); FR.nuevo(6)
    with alza(): cuadras(); enfrente(); PZ.alrededor(); al_sur(); patricias()
    FR.atlas('frentes'); FR.nuevo(1861); BA.K = 3.6
    with alza(): basilica_()
    FR.atlas('basilica'); mascara, acequia, zonas = suelos(); cosas(); rayas(); PZ.plaza(); calle_sur(); vallas_patricias(); LUGAR['espejo'] = [-7.6, 121.]; LUGAR['acequia'] = [-6., 14.5]; termina('espana', mascara, {'norte': [1]})
