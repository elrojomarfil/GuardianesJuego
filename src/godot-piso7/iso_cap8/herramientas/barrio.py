"""Las dos cuadras de Lorenzo Barcala donde está la casa del Cap. 8, de Mitre a España, con Patricias Mendocinas en el medio. Las calles y las distancias salen del mapa, a escala
(© colaboradores de OpenStreetMap, Microsoft y Google, por Overture Maps, ODbL). La casa y los frentes son inventados. Usa las piezas del Cap. 5 (iso_cap5/herramientas), que no se tocan.
Escribe modelos/barrio.glb, arte/*-barrio.png y datos/*-barrio.      [MUESTRAS=16] python herramientas/barrio.py
Metros y ejes de Godot. El cero es Barcala y Patricias. Lo que se llama dia2_, dia5_ y dia7_ está solo ese día (scripts/mundo.gd); un choque con ese nombre también."""
import os, sys
YO = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(YO, '..', '..', 'iso_cap5', 'herramientas'))
import piezas as Z, ciudad as C
from ciudad import *
from piezas import _y
Z.RAIZ = C.RAIZ = RAIZ = os.path.join(YO, '..')
PRENDE.add('vidriol'); SUF = C.SUF = '-barrio'; X0, Z0, ANCHO, FONDO = C.X0, C.Z0, C.ANCHO, C.FONDO = -132., -48., 268., 96.
EJE = C.ALEM = [(-160, -17.8), (-116, -13), (0, 0), (118, 13), (160, 17.6)]
C.CALLES = {'barcala': (EJE, 4.6), 'mitre': ([(-117, -90), (-116, -13), (-138, 88)], 4.6), 'patricias': ([(13.5, -60), (0, 0), (-13.5, 60)], 4.6), 'espana': ([(131.5, -48), (118, 13), (104.5, 74)], 4.6)}
ESQUINAS = C.ESQUINAS = [(-116, -13), (0, 0), (118, 13)]
MARCO = C.MARCO = box(X0, Z0, X0 + ANCHO, Z0 + FONDO); C.eje = LineString(EJE)
calzada = unary_union([LineString(p).buffer(w, cap_style='flat', join_style='mitre') for p, w in C.CALLES.values()]).buffer(-2.).buffer(2.).buffer(3.).buffer(-3.); C.calzada = calzada
A, rumbo = C.A, C.rumbo; FR = 11.2 # de la línea del medio al frente de las casas

# ---------- los frentes: casas bajas, con reja y zócalo ----------
def casa(w, m, alto=4.1, k='puerta', vent=2, techo='membrana', garage=False, luz_=False):
    cuerpo(w, alto, m, 12, techo); puerta(1.5, 1., 2.3, k); n = vent; a = 2.8; b = w - (3.4 if garage else .5)
    for i in range(n): x = a + (i + .5) * (b - a) / n; ventana(x, .95, 1.3, 1.5, luz_ and i == 0, 'blanco', True)
    if garage: persiana(w - 1.8, 2.7, 2.3)
    caja(1.5, 2.75, .5, 1.8, .12, .9, 'cemento'); [tubo((x, 0, .3), (x, .35, .3), .16, .2, 'ladrilloliso', 7, 'marron') for x in (.5, 2.5)]
def azul(w): casa(w, 'rev_celeste')
def danza(w): en('interior'); caja(w / 2, 0, -6., w - .06, BAJO, 11.9, 'rev_celeste', tapa='cemento'); en('casa_techo'); cuerpo(w, 4.4, 'rev_celeste', 12); puerta(1.6, 1.1, 2.3, 'madera'); vidriera(5.6, 5.4, 2.1); cartel('DANZA', 5.6, 3.1, 4.4, .75, '4a2c4a', 'f0d0c0', 17); en('frente') # al entrar a la casa se abre también esta, que si no la tapa
def calzados(w): cuerpo(w, 4.6, 'rev_ocre', 12); vidriera(3.2, 4.4, 2.2); puerta(7., 1.1, 2.3, 'marron'); cartel('CALZADOS', w / 2, 3.2, w - 1.4, .8, 'e8dcc0', '5a2c20', 16)
def matriceria(w): cuerpo(w, 5.4, 'ladrillo', 13, 'chapa'); persiana(w * .6, w * .6, 3.4, media=True); puerta(1.6, 1., 2.2, 'fierro'); cartel('MATRICERÍA', w / 2, 3.95, w - 1.6, .8, '2c4a6a', 'e8e0cc', 16)
def rosa(w): casa(w, 'rev_rosa', 4.3, 'puertao', garage=True, vent=1)
def ocre(w): casa(w, 'rev_ocre', 3.9, 'marron', techo='teja')
def verde(w): casa(w, 'rev_verde', 4., 'madera', vent=2)
def esquina_(w): cuerpo(w, 7.4, 'rev_crema', 12); pisos(w, 4.1, 1, 4, balcones=True); puerta(2., 1.2, 2.4, 'madera'); ventana(5.2, 1., 1.4, 1.6, False, 'blanco', True); persiana(w - 3.2, 4., 2.6)
def altos(w): cuerpo(w, 10.6, 'rev_gris', 12); pisos(w, 4., 2, 4, balcones=True, prendidas=.0); puerta(2., 1.3, 2.4, 'fierro'); persiana(w - 3.6, 5., 2.6)
def deptos(w): cuerpo(w, 13.4, 'rev_blanco', 13); pisos(w, 3.8, 3, 5, balcones=2, prendidas=.0); puerta(w / 2, 1.8, 2.5, 'fierro'); [ventana(x, 1., 1.4, 1.5, False, 'fierroc', True) for x in (2.4, w - 2.4)]
def taller(w): cuerpo(w, 4.8, 'ladrillo', 12, 'chapa'); persiana(w * .56, w * .66, 3.3, media=True); cartel('GOMERÍA', w * .56, 3.75, w * .66, .75, 'c0a030', '1c1a1e', 15); [tubo((.9, .02 + i * .2, .5), (.9, .2 + i * .2, .5), .34, .34, 'goma', 9) for i in range(4)]; choca(.9, .5, .7, .7, alto=.9)
def kiosco_(w): cuerpo(w, 3.6, 'rev_rojo', 9); persiana(w * .5, w * .62, 2.3, media=True); cartel('KIOSCO', w / 2, 2.75, w - .8, .7, 'e8dcc0', 'a02820', 15); X, Z_ = W(w * .5, 1.); LUGAR['kiosco'] = [X, 1.2, Z_]
def panaderia(w): cuerpo(w, 4.6, 'rev_crema', 12); vidriera(3.4, 4.6, 2.2); puerta(7.6, 1.1, 2.3, 'madera'); toldo(3.4, 5., 3.1, 1.4, 'marron', 'crema'); cartel('PANADERÍA', w / 2, 3.3, w - 1.4, .8, '6a3c20', 'f0d8a0', 15)
def cochera_(w): cuerpo(w, 5.6, 'rev_gris', 12); caja(w / 2, 0, .06, 4.6, 3., .1, 'oscuro', lados='f'); persiana(w / 2, 4.6, 1.4, 1.6); cartel('COCHERA', w / 2, 3.5, 6., .8, '24406a', 'f0f0e8', 17)
def bar(w): cuerpo(w, 5., 'rev_verde', 11); vidriera(3.6, 5., 2.3); puerta(7.6, 1.3, 2.4, 'madera'); persiana(10., 2.4, 2.4); cartel('CAFÉ Y BILLARES', w / 2, 3.4, w - 1.8, .85, '1c3a30', 'e8d8a0', 15); mesita(2.6, 2.2, 80); mesita(5., 2.4)
def baldio(w):
    """El paredón con las pintadas, y al costado el altarcito de la Difunta Correa."""
    caja(w / 2, 0, -.15, w, 2.7, .3, 'rev_blanco', tapa='cemento'); choca(w / 2, -.15, w, .3); caja(w / 2, 0, -11, w, 2.6, .3, 'ladrillo'); [caja(q, 0, -5.6, .3, 2.6, 11, 'ladrillo') for q in (.15, w - .15)]; choca(w / 2, -5.6, w, 11)
    antes = Z._en[0]; en('dia5_pintada'); cartel('YA SONÓ LA CUARTA', w * .46, .95, 8.4, .95, 'c9c4b8', 'a0281c', 24, z=.02, sucio=.1); en(antes)
    with con(w - 1.4, .55): caja(0, 0, 0, 1.3, .3, .9, 'cemento'); caja(0, .3, -.1, 1., .95, .62, 'ladrilloliso'); caja(0, .42, .15, .7, .62, .16, 'oscuro', lados='f'); cara([(-.62, 1.2, .3), (.62, 1.2, .3), (.0, 1.72, .3)], 'ladrilloliso'); caja(0, 1.25, -.1, 1.2, .1, .8, 'rojo'); caja(0, .5, .25, .2, .4, .06, 'virgen'); [tubo((-.55 + i * .16, .3 if abs(i - 3) > 1 else .02, .42 + (i % 3) * .1), (-.55 + i * .16, .3 + .26, .42 + (i % 3) * .1), .055, .04, elige(['plastico', 'verdebot', 'vidrio']), 6) for i in range(8)]; choca(0, 0, 1.4, 1., alto=1.); LUGAR['difunta'] = [W(0, 1.3)[0], .9, W(0, 1.3)[1]]

# ---------- los locales donde se entra: la pared de adelante baja y la de atrás queda, como una casa de muñecas ----------
BAJO = 1.
def local(w, F, H, m, clave, huecos, dentro=True):
    """Paredes y techo. huecos: (x0, x1, y0, y1, qué) del frente. Lo que tapa (el techo y las paredes del lado de la cámara) va en clave_techo, que se borra al entrar."""
    E = .24; P = lambda x0, x1, y0, y1, z=-E / 2, k=m: caja((x0 + x1) / 2, y0, z, x1 - x0, y1 - y0, E, k, tapa='cemento')
    def corta(x0, x1, y0, y1):
        if y0 < BAJO: en('frente'); P(x0, x1, y0, min(y1, BAJO))
        if y1 > BAJO: en(f'{clave}_techo'); P(x0, x1, max(y0, BAJO), y1)
    en('interior'); caja(w / 2, -.08, -F / 2, w, .1, F, 'interior', lados='t'); x = 0.
    for x0, x1, y0, y1, q in huecos:
        corta(x, x0, 0, H); y0 > 0 and corta(x0, x1, 0, y0); corta(x0, x1, y1, H); choca((x + x0) / 2, -E / 2, x0 - x, .3); q != 'paso' and choca((x0 + x1) / 2, -E / 2, x1 - x0, .3); x = x1
        if q == 'vidrio': en(f'{clave}_techo'); caja((x0 + x1) / 2, y0, -.1, x1 - x0, y1 - y0, .05, 'vidriera', lados='fb')
    corta(x, w, 0, H); choca((x + w) / 2, -E / 2, w - x, .3)
    en('frente'); caja(w - E / 2, 0, -F / 2, E, BAJO, F, m, tapa='cemento'); en(f'{clave}_techo'); caja(w - E / 2, BAJO, -F / 2, E, H - BAJO, F, m, tapa='cemento'); choca(w - E / 2, -F / 2, E, F)
    en('interior'); caja(E / 2, 0, -F / 2, E, H, F, m, tapa='cemento'); choca(E / 2, -F / 2, E, F); caja(w / 2, 0, -F + E / 2, w, H, E, m, tapa='cemento'); choca(w / 2, -F + E / 2, w, E)
    en(f'{clave}_techo'); caja(w / 2, H - .1, -F / 2, w, .14, F, 'membrana'); caja(w / 2, H, -.12, w, .6, .3, m, tapa='cemento'); caja(w / 2, H - .1, .1, w, .2, .3, 'cemento')
    LUGAR[f'{clave}_caja'] = [*W(w / 2, -F / 2), w / 2 - .1, F / 2 - .1, math.radians(giro_())]; en('interior')
def aca(n, x, z, y=1.): X, Z_ = W(x, z); LUGAR[n] = [round(X, 2), round(y + VEREDA, 2), round(Z_, 2)]
def gondola(x, z, l, giro=0, que=('rojo', 'amarillo', 'celeste', 'crema', 'verde'), lleno=.45):
    with con(x, z, giro):
        caja(0, 0, 0, l, 1.5, .08, 'fierroc'); [caja(0, y, s * .24, l, .05, .42, 'fierroc') for y in (.1, .6, 1.1) for s in (-1, 1)]; choca(0, 0, l, .95, alto=1.5)
        [caja(-l / 2 + .15 + i * .24, y + .05, s * .24, .17, azar(.16, .34), .2, elige(list(que))) for i in range(int(l / .24)) for y in (.1, .6, 1.1) for s in (-1, 1) if R.random() < lleno]
def almacen(w):
    F = 9.; local(w, F, 3.6, 'rev_ocre', 'almacen', [(1.4, 2.8, 0, 2.4, 'paso'), (4., 9.6, .7, 2.5, 'vidrio')]); en('frente'); cartel('ALMACÉN', 6.6, 2.72, 6., .75, '7a2a20', 'f0d8a0', 17)
    en('interior'); gondola(4.6, -3.4, 4.2); gondola(4.6, -5.8, 4.2); caja(9.2, 0, -4.6, .8, 1.02, 3.6, 'madera', tapa='mesa'); choca(9.2, -4.6, .8, 3.6, alto=1.1); caja(9.2, 1.02, -5.6, .45, .34, .5, 'fierroc'); caja(3., 0, -F + .55, 1.2, 2., .7, 'blanco'); caja(3., .3, -F + .92, 1., 1.5, .04, 'vidriol' if False else 'noche', lados='f'); choca(3., -F + .55, 1.2, .8)
    for x in (5.6, 8.2): caja(x, 0, -F + .5, 2.3, 2.3, .06, 'mesa'); [caja(x, y, -F + .62, 2.3, .06, .5, 'madera') for y in (.1, .7, 1.3, 1.9)]; [caja(x - 1. + i * .28, y + .06, -F + .66, .2, azar(.18, .36), .28, elige(['rojo', 'crema', 'amarillo', 'verde', 'tela'])) for i in range(8) for y in (.1, .7, 1.3) if R.random() < .4]
    choca(6.9, -F + .6, 5., .8); [caja(azar(1, 8), .02, azar(-7.6, -1), .2, .12, .26, elige(['crema', 'rojo', 'tela', 'amarillo']), giro=azar(0, 90)) for _ in range(12)]; luz(5.4, 2.6, -4.6, 'ffcf90', .9, 7., 'titila', .4)
    aca('almacen_a', 6.9, -7.6); aca('almacen_b', 8.4, -3.6); aca('almacen_c', 3., -7.7); aca('almacen', 2.1, 1.); aca('truco1', 1., -5., .4); en('interior'); caja(1., 0, -5., .7, .5, .7, 'madera', giro=14); choca(1., -5., .8, .8, alto=.6)
def farmacia_(w):
    F = 9.; local(w, F, 3.6, 'rev_blanco', 'farmacia', [(1.4, 2.9, 0, 2.4, 'paso'), (4., 9.6, .7, 2.5, 'vidrio')]); en('frente'); cartel('FARMACIA', 6.6, 2.72, 6., .75, 'e4e8e4', '2a7a50', 17)
    with con(w - .3, .7): caja(0, 2.6, 0, .16, .9, .3, 'verdebot'); caja(0, 2.9, 0, .16, .3, .9, 'verdebot')
    en('interior'); caja(5.6, 0, -4.8, 6., 1.02, .8, 'blanco', tapa='marmol'); choca(5.6, -4.8, 6., .8, alto=1.1); gondola(4., -2.4, 2.4, 0, ('blanco', 'celeste', 'rosa', 'tela'), .35)
    for x in (2.4, 5., 7.6): caja(x, 0, -F + .5, 2.4, 2.3, .06, 'blanco'); [caja(x, y, -F + .62, 2.4, .05, .45, 'fierroc') for y in (.1, .65, 1.2, 1.75)]; [caja(x - 1.05 + i * .23, y + .05, -F + .66, .17, azar(.12, .28), .22, elige(['blanco', 'celeste', 'rosa', 'verdem', 'tela'])) for i in range(10) for y in (.1, .65, 1.2, 1.75) if R.random() < .3]
    choca(5., -F + .6, 7.8, .8); [caja(azar(1, 9.6), .02, azar(-7.6, -.8), .14, .06, .2, elige(['blanco', 'celeste', 'rosa']), giro=azar(0, 90)) for _ in range(22)]; luz(5.4, 2.6, -5., 'c8e4ff', .8, 7., 'titila', .4)
    aca('farmacia_a', 5., -7.7); aca('farmacia_b', 9.4, -7.6); aca('farmacia_c', 4.2, -3.4); aca('farmacia', 2.1, 1.); aca('truco3', 9.6, -2., .3); en('interior'); caja(9.8, 0, -2., .6, .7, .9, 'fierroc'); choca(9.8, -2., .7, 1., alto=.8)
def radio_(w):
    F = 8.; local(w, F, 3.5, 'rev_gris', 'radio', [(1.2, 2.5, 0, 2.4, 'paso'), (3.6, 8.6, .7, 2.4, 'vidrio')]); en('frente'); cartel('RADIO Y TV', 6.1, 2.62, 5., .72, '1c2434', 'e8c060', 15)
    en('interior'); caja(5.6, 0, -4., 4.6, .95, .9, 'madera', tapa='mesa'); choca(5.6, -4., 4.6, .9, alto=1.); caja(4.2, .95, -4., .7, .55, .55, 'marron'); caja(4.2, 1.03, -3.71, .5, .38, .03, 'noche', lados='f'); caja(5.8, .95, -4., .6, .3, .3, 'negro'); caja(7., .95, -3.9, .5, .12, .3, 'fierroc')
    for x in (2.4, 5., 7.6): caja(x, 0, -F + .5, 2.3, 2.2, .06, 'mesa'); [caja(x, y, -F + .62, 2.3, .06, .55, 'madera') for y in (.1, .8, 1.5)]; [(caja(x - .75 + i * .75, y + .06, -F + .66, .6, .46, .45, elige(['marron', 'negro', 'telao', 'rojo'])), caja(x - .8 + i * .75, y + .14, -F + .9, .36, .3, .03, 'noche', lados='f')) for i in range(3) for y in (.1, .8, 1.5) if R.random() < .75]
    choca(5., -F + .6, 7.8, .9); luz(5.4, 2.5, -4., 'ffb060', .5, 5., 'titila', .3); aca('radio_a', 5.6, -5.2); aca('radio_b', 7.4, -6.7); aca('taller_radio', 1.9, 1.); aca('truco4', 1., -6., .4)

def refugio(w):
    """La casa. Adelante el comedor; atrás el patio con la parra, el cuarto y la pileta. z hacia la calle."""
    F, H, E, m = 18., 3.3, .24, 'rev_crema'; pared = lambda x0, z0, x1, z1, y0=0., y1=H, k=m: caja((x0 + x1) / 2, y0, (z0 + z1) / 2, max(x1 - x0, E), y1 - y0, max(z1 - z0, E), k, tapa='cemento')
    def tapa(x0, z0, x1, z1): en('frente'); pared(x0, z0, x1, z1, 0, BAJO); en('casa_techo'); pared(x0, z0, x1, z1, BAJO, H)
    en('interior'); caja(w / 2, -.08, -3.5, w, .1, 7., 'interior', lados='t'); caja(2.6, -.08, -12.5, 5.2, .1, 11., 'interior', lados='t'); caja(9.6, -.08, -12.5, 8.8, .1, 11., 'suelo_plaza' if False else 'piso', lados='t')
    zf = -E # el frente: puerta en 2 a 3.1, ventana en 7.6 a 10
    tapa(0, zf, 2., 0); tapa(3.1, zf, 7.6, 0); tapa(10., zf, w, 0); en('frente'); pared(7.6, zf, 10., 0, 0, .95); en('casa_techo'); pared(2., zf, 3.1, 0, 2.3, H); pared(7.6, zf, 10., 0, 2.35, H); choca(w / 2, -E / 2, w, .3)
    en('frente'); ventana(8.8, .95, 2.2, 1.35, False, 'blanco', False, z=-.12) if False else None; en('casa_techo'); caja(2.55, 0, -.1, 1.1, 2.3, .1, 'puerta'); caja(2.9, 1., .0, .06, .14, .06, 'amarillo'); caja(8.8, .95, -.12, 2.4, 1.4, .05, 'noche', lados='fb'); [caja(8.8, y, -.02, 2.5, .08, .08, 'blanco') for y in (.95, 2.3)]; [caja(7.65 + i * .285, .95, .08, .03, 1.4, .03, 'fierro', lados='fd') for i in range(9)]; caja(w / 2, 0, .04, w, .5, .1, 'marmolo') ; caja(w / 2, H, -.12, w, .7, .3, m, tapa='cemento'); caja(w / 2, H - .1, .1, w, .22, .3, 'cemento')
    en('tapia'); [(caja(8.8 + azar(-.1, .1), 1.05 + i * .3, .14, 2.7, .2, .05, 'madera', giro=0, incl=azar(-3, 3)), caja(8.8, .3 + i * .22, -.3, 2.6, .18, .05, 'madera')) for i in range(4)]
    tapa(w - E, -F, w, 0); choca(w - E / 2, -F / 2, E, F); en('casa_muro'); pared(0, -F, E, 0, 0, H); choca(E / 2, -F / 2, E, F); pared(0, -F, w, -F + E, 0, 2.6); choca(w / 2, -F + E / 2, w, E)
    pared(0, -7., 5.6, -7. + E); pared(7., -7., w, -7. + E); pared(5.6, -7., 7., -7. + E, 2.3, H); choca(2.8, -6.9, 5.6, .3); choca(10.5, -6.9, 7., .3) # entre el comedor y el patio
    en('frente'); pared(5., -9.2, 5.2, -7., 0, BAJO); pared(5., -18., 5.2, -10.4, 0, BAJO); en('casa_techo'); pared(5., -9.2, 5.2, -7., BAJO, 2.9); pared(5., -18., 5.2, -10.4, BAJO, 2.9); pared(5., -10.4, 5.2, -9.2, 2.2, 2.9); choca(5.1, -8.1, .3, 2.2); choca(5.1, -14.2, .3, 7.6)
    en('casa_techo'); caja(w / 2, H - .1, -3.5, w, .14, 7., 'membrana'); caja(2.6, 2.9, -12.5, 5.2, .14, 11., 'chapa'); [tanque(1.6, H, -4.4)]
    en('interior') # el comedor
    caja(6.6, .72, -3.7, 4.8, .07, 1.25, 'mesa'); [caja(6.6 + a * 2.2, 0, -3.7 + b * .5, .1, .72, .1, 'madera') for a in (-1, 1) for b in (-1, 1)]; choca(6.6, -3.7, 4.8, 1.2, alto=.8); [silla(4.8 + i * .9, -3.7 + s * .95, 180 if s < 0 else 0) for i in range(5) for s in (-1, 1)]; silla(3.8, -3.7, 90)
    caja(10.9, 0, -6.45, 3.6, .9, .6, 'blanco', tapa='marmol'); choca(10.9, -6.45, 3.6, .7, alto=1.); caja(10.2, .9, -6.45, .7, .06, .45, 'negro'); caja(11.6, .92, -6.4, .5, .02, .4, 'fierroc'); tubo((10.1, .96, -6.4), (10.1, 1.2, -6.4), .17, .17, 'fierroc', 9); caja(13.25, 0, -6.2, .8, 1.75, .75, 'tela'); choca(13.25, -6.2, .8, .8); caja(10.9, 1.7, -6.6, 2.4, .6, .3, 'celeste')
    caja(.62, 0, -3.6, .06, 2.1, 3.2, 'mesa') if False else None; [caja(.52, y, -4., .5, .06, 3.4, 'madera') for y in (.12, .75, 1.38, 2.)]; [caja(.52, 0, -4. + s * 1.7, .5, 2.06, .06, 'mesa') for s in (-1, 1)]; choca(.52, -4., .6, 3.5) # la despensa
    caja(13.3, 0, -3.3, .7, .8, 1.4, 'madera', tapa='mesa'); choca(13.3, -3.3, .7, 1.4, alto=1.); en('radio_casa'); caja(13.25, .8, -3.3, .32, .42, .7, 'marron', lados='tfbdi'); caja(13.08, .9, -3.45, .02, .24, .3, 'amarillo'); tubo((13.3, 1.2, -3.), (13.3, 1.9, -2.8), .012, .012, 'fierroc', 4); en('interior')
    for i, (x, z) in enumerate(((12.4, -1.), (10.6, -1.))): caja(x, .02, z, 1.7, .16, .8, elige(['tela', 'celeste', 'crema'])); caja(x + .3, .18, z, 1.1, .07, .82, ('frazada', 'cama')[i]); caja(x - .65, .18, z, .32, .1, .5, 'blanco'); choca(x, z, 1.7, .8, alto=.3)
    caja(5.2, .0, -1., 1., .5, .5, 'madera'); choca(5.2, -1., 1., .5, alto=.5); caja(3.9, 0, -.6, .6, .55, .4, 'marron'); choca(3.9, -.6, .7, .5, alto=.6) # la mesita del truco y la valija
    for i in range(8): en(f'raya{i + 1}'); caja(1.5 + i * .16 + (i > 4) * .1, 1.3, -6.72, .05, .42 + (i % 3) * .03, .02, 'cal', lados='f') if i != 4 else caja(1.74, 1.46, -6.71, .74, .05, .02, 'cal', lados='f', incl=0)
    for i in range(8): en('platos'); x, s = 4.8 + (i % 4) * .9, (-1, 1)[i // 4]; tubo((x, .79, -3.7 + s * .36), (x, .81, -3.7 + s * .36), .15, .17, 'blanco', 10); tubo((x + .24, .79, -3.7 + s * .3), (x + .24, .92, -3.7 + s * .3), .04, .05, 'vidrio', 6); caja(x, .81, -3.7 + s * .36, .16, .03, .1, 'pan')
    en('plato_demas'); tubo((8.4, .79, -4.06), (8.4, .81, -4.06), .15, .17, 'blanco', 10); tubo((8.64, .79, -4.), (8.64, .92, -4.), .04, .05, 'vidrio', 6); caja(8.4, .81, -4.06, .2, .04, .13, 'pan'); en('vela'); tubo((6.8, .79, -3.7), (6.8, .98, -3.7), .03, .03, 'vela', 6); caja(6.8, .98, -3.7, .04, .07, .04, 'luzc'); en('bolso'); caja(4.6, .02, -1.5, .6, .36, .3, 'cueror'); caja(4.6, .38, -1.5, .3, .1, .04, 'marron')
    for k, y, n, f in (('agua', .18, 6, lambda z: (tubo((.52, .18, z), (.52, .56, z), .13, .13, 'bidon', 8), tubo((.52, .56, z), (.52, .64, z), .05, .05, 'blanco', 6))), ('comida', .81, 8, lambda z: (tubo((.48, .81, z), (.48, 1.02, z), .085, .085, elige(['rojo', 'amarillo', 'crema', 'verde']), 8), tubo((.66, .81, z + .1), (.66, 1.0, z + .1), .085, .085, elige(['rojo', 'crema', 'verde']), 8))), ('remedios', 1.44, 5, lambda z: (caja(.52, 1.44, z, .3, .2, .3, 'blanco'), caja(.68, 1.5, z, .02, .1, .03, 'rojo'), caja(.68, 1.535, z, .02, .03, .1, 'rojo')))):
        for i in range(n): en(f'ins{k}{i}'); f(-2.55 - i * (2.9 / n))
    en('interior') # el cuarto
    for i, z in enumerate((-8.4, -12.2, -14.4)): caja(1.5, .02, z, 2., .3, .95, 'madera'); caja(1.5, .32, z, 1.95, .14, .9, 'tela'); caja(1.8, .46, z, 1.3, .06, .94, ('frazada', 'cama', 'verde')[i]); caja(.75, .46, z, .35, .1, .55, 'blanco'); choca(1.5, z, 2., .95, alto=.6)
    caja(4.2, 0, -17.2, 1.4, 2., .6, 'madera'); choca(4.2, -17.2, 1.4, .7)
    for q in ((5.6, -7.2), (13.4, -7.2), (5.6, -11.4), (9.5, -11.4), (13.4, -11.4)): tubo((q[0], 0, q[1]), (q[0], 2.5, q[1]), .05, .05, 'fierro', 5); redondo(q[0], q[1], .08) # la parra
    [caja(9.5, 2.5, z, 8., .05, .05, 'fierro') for z in (-7.4, -8.7, -10., -11.4)]; [caja(x, 2.55, -9.3, .05, .05, 4.2, 'fierro') for x in (5.6, 7.6, 9.5, 11.4, 13.4)]
    for _ in range(150): X, Z_ = W(azar(5.7, 13.4), azar(-11.5, -7.3)); FLORES.append([round(X, 2), round(2.75 + azar(-.1, .25) + VEREDA, 2), round(Z_, 2), elige([1, 3])])
    tubo((13.1, 0, -11.2), (12.8, 2.5, -10.4), .11, .07, 'palo', 6); redondo(13.1, -11.2, .2); caja(12.6, 0, -15.8, 1.7, .85, .8, 'cemento'); caja(12.6, .6, -15.8, 1.4, .26, .55, 'agua' if False else 'cementoo'); choca(12.6, -15.8, 1.7, .8, alto=.9); tubo((12.6, .85, -16.3), (12.6, 1.4, -16.2), .03, .03, 'fierroc', 5) # la pileta
    tubo((7.4, 0, -15.6), (7.4, .75, -15.6), .75, .75, 'ladrilloliso', 12, 'oscuro'); tubo((7.4, .72, -15.6), (7.4, .8, -15.6), .84, .84, 'cemento', 12, 'oscuro'); redondo(7.4, -15.6, .85, .8); [caja(7.4 + s * .8, .7, -15.6, .07, 1.4, .07, 'fierro') for s in (-1, 1)]; caja(7.4, 2.08, -15.6, 1.7, .07, .07, 'fierro') # el aljibe
    [tubo((q, 0, -17.4), (q, .35, -17.4), .18, .24, 'ladrilloliso', 8, 'marron') for q in (9.4, 10.2, 11.)]; [bola((q, .55, -17.4), .28, 'verdem', 4, 7) for q in (9.4, 10.2, 11.)]; caja(9.6, 1.9, -13.2, 7., .015, .015, 'blanco'); [caja(7.4 + i * .8, 1.9 - h, -13.2, .5, h, .03, elige(['celeste', 'blanco', 'rosa', 'verdem'])) for i in range(6) for h in [azar(.5, .9)]]; banco(8.4, -8., 0, 'madera')
    luz(6.6, 2.1, -3.7, 'ffc070', 1.25, 7.5, 'fuego', .5); luz(10.9, 1.8, -5.6, 'ffb060', .7, 4.5, 'fuego', .3); luz(2.4, 1.9, -10.6, 'ffb868', .5, 4.5, 'fuego', .2); luz(9.4, 2.2, -9., 'ffc070', .8, 6., 'fuego', .4)
    LUGAR['casa_caja'] = [*W(w / 2, -F / 2), w / 2 - .1, F / 2 - .1, math.radians(giro_())]; LUGAR['casa_giro'] = giro_()
    for n, x, z, y in (('puerta_in', 2.55, -1., 1.2), ('puerta_out', 2.55, 1.1, 1.2), ('mesa', 6.6, -3.7, 1.), ('despensa', 1.3, -4., 1.2), ('radio', 12.6, -3.3, 1.2), ('rayas', 2.2, -6., 1.6), ('ventana', 8.8, -1., 1.4), ('patio', 9.6, -9.6, 1.), ('aljibe', 7.4, -14.4, 1.), ('cama', 2.9, -8.4, .8), ('truco', 5.2, -1.6, .8), ('cocina', 10.9, -5.6, 1.), ('cuarto', 3.6, -10., 1.), ('gato0', 12.6, -15.8, .9), ('ventana_mira', 8.8, -.9, 1.4), ('dibujo', 4.4, -6.2, 1.4)): aca(n, x, z, y)
    en('frente'); caja(4.4, .7, .1, .5, .6, .16, 'fierroc'); caja(4.4, .75, .19, .4, .5, .02, 'cementoo'); aca('medidor', 4.4, .8, .9); en('dibujos'); cartel(' ', 4.4, 1.35, .62, .46, 'e8e0c8', 'e8e0c8', 9, z=.02) if False else None

# ---------- el suelo ----------
PUENTES = (-98, -87, -76.4, -70.4, -55, -44, -31, -17, 17, 26, 34.8, 49, 63, 74, 84.4, 98)
def suelos():
    ditch = calzada.buffer(1.35).difference(calzada.buffer(.35)); cordon = calzada.buffer(.35, join_style='round').difference(calzada); puentes = [Point(q).buffer(r) for q, r in zip(ESQUINAS, (13.5, 13., 13.5))]
    for s in PUENTES: x, z = A(s); g = math.radians(rumbo(s)); d = np.array((math.cos(g), -math.sin(g))); n = np.array((-d[1], d[0])); puentes.append(Polygon([tuple(np.array((x, z)) + d * a + n * b) for a, b in ((-1.5, -9), (1.5, -9), (1.5, 9), (-1.5, 9))]))
    acequia = ditch.difference(unary_union(puentes)).intersection(calzada.buffer(3)); vereda = MARCO.difference(calzada.buffer(.35)).difference(acequia); verde_ = Polygon([(-124.6, -48), (-131.9, -48), (-131.9, 20), (-129, 12), (-124.4, -13)]).difference(calzada.buffer(1.6)); dueno = W_casa(); vereda = vereda.difference(dueno)
    return C.tiende([('suelo_asfalto', calzada.intersection(MARCO), 0.), ('suelo_losa', cordon.intersection(MARCO), VEREDA + .02), ('suelo_barro', acequia, -.42), ('suelo_pasto', verde_, VEREDA + .03), ('suelo_vereda', vereda.difference(verde_), VEREDA)], acequia, verde_, False)
def W_casa():
    q = LUGAR['casa_caja']; c, s = math.cos(q[4]), math.sin(q[4]); return Polygon([(q[0] + a * q[2] * c + b * q[3] * s, q[1] - a * q[2] * s + b * q[3] * c) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))]).buffer(-.3)

def bidon(x, z, k='bidon'): y = piso(*W(x, z)); tubo((x, y, z), (x, y + .36, z), .13, .13, k, 8); tubo((x, y + .36, z), (x, y + .43, z), .045, .045, 'blanco', 6)
def camion(x, z, g):
    """El camión de agua, atravesado en la esquina."""
    with con(x, z, g):
        en('camion'); caja(0, .55, 0, 7.4, .22, 2.1, 'negro'); tubo((-3.6, 1.85, 0), (1.5, 1.85, 0), 1.15, 1.15, 'celeste', 14, 'azul'); [tubo((q, 1.85, 0), (q + .1, 1.85, 0), 1.18, 1.18, 'blanco', 14, tapas=False) for q in (-2.6, -.9, .8)]; caja(-1., 2.95, 0, .8, .2, .8, 'azul'); caja(2.7, .7, 0, 1.8, 1.9, 2.2, 'blanco'); caja(3.05, 1.5, 0, 1.2, .85, 2.24, 'noche'); caja(3.61, 1.5, 0, .02, .8, 1.9, 'noche'); caja(3.62, .8, 0, .06, .25, 2., 'fierroc'); [tubo((a, .48, b - .16), (a, .48, b + .16), .48, .48, 'goma', 11) for a in (-2.8, -1.7, 2.6) for b in (-1., 1.)]; choca(-.1, 0, 7.5, 2.4, alto=3.)
        cara([(-2.5, 1.5, 1.2), (.6, 1.5, 1.2), (.6, 2.1, 1.2), (-2.5, 2.1, 1.2)], 'carteles', dibujo(83, 16, lambda d, im: (d.rectangle((0, 0, 83, 16), fill=(124, 160, 180)), texto(d, 41, 8, 'AGUA POTABLE', 9, 'f0f0e8')))); tubo((-3.7, 1., 1.), (-3.7, 1., 1.5), .05, .05, 'fierroc', 6); X, Z_ = W(-3.7, 2.1); LUGAR['camion'] = [X, 1.2, Z_]; LUGAR['camion_giro'] = g
def quemado(x, z, g, fam):
    """Los restos y el choque; el auto quemado lo pone scripts/refugio.gd."""
    LUGAR['quemado%d' % (1 + sum(k.startswith('quemado') for k in LUGAR))] = [round(x, 2), round(z, 2), g]
    with con(x, z, g): en(fam); y = piso(*W(0, 0)); [caja(azar(-2.6, 2.6), y, azar(-1.7, 1.7), azar(.12, .5), .03 + azar(0, .05), azar(.1, .35), elige(['carbon', 'oscuro', 'oxido']), giro=azar(0, 90)) for _ in range(26)]; choca(0, 0, 4., 1.7, alto=1.3, tipo=fam.split('_')[0])
def barricada(x, z, g, w, fam):
    """Muebles y chapas cruzados en la calle, con un paso contra la vereda."""
    with con(x, z, g):
        en(fam); y = piso(*W(0, 0))
        for i in range(int(w / 1.1)): a = -w / 2 + .5 + i * 1.1; elige([lambda: caja(a, y, azar(-.3, .3), 1., azar(.8, 1.5), .5, 'madera', giro=azar(-14, 14)), lambda: caja(a, y, azar(-.3, .3), .9, azar(1.4, 1.8), .6, 'tela', giro=azar(-10, 10)), lambda: caja(a, y, 0, 1.2, 1.1, .08, 'chapa', giro=azar(-10, 10), incl=azar(-16, 16)), lambda: caja(a, y, azar(-.2, .2), 1.2, .7, .7, elige(['frazada', 'celeste', 'verde']), giro=azar(-20, 20))])()
        choca(0, 0, w, .9, alto=1.3, tipo=fam.split('_')[0])
def valija(x, z, g, k):
    y = piso(*W(x, z)); caja(x, y, z, .65, .42, .24, k, giro=g); caja(x, y + .42, z, .2, .07, .05, 'negro', giro=g)
def cosas():
    for i, x in enumerate((-96, -64, -36, 22, 54, 88)): farol(x, 6.4, True, 'titila' if i in (1, 4) else 'fija')
    for i, x in enumerate((-80, -48, -20, 38, 71, 102)): farol(x, -6.4, True, 'fija')
    en('fijo'); ar = [x for x in np.arange(-103, 107, 7.6) if abs(x) > 14 and min(abs(x - q) for q in PUENTES) > 1.7 and min(abs(x - q) for q in (-96, -64, -36, 22, 54, 88)) > 1.2]
    for x in ar: X, Z_ = A(x + azar(-.3, .3), 7.); arbol(X, Z_, azar(2.1, 2.7))
    for x in np.arange(-101, 107, 8.2):
        if abs(x) > 13 and min(abs(x - q) for q in PUENTES) > 1.7: X, Z_ = A(x, -7.); arbol(X, Z_, azar(1.9, 2.4))
    [arbol(-127.6, z, 2.4) for z in (-40, -31, -22)]
    # los autos de la cuadra, y el negro que no es de nadie (lo pone el juego)
    for q in ((-101, 3.4, 'doce', 0), (-84.5, -3.4, 'fitito', 180), (-52., 3.4, 'clasico', 0), (-39., -3.5, 'corola', 180), (-24.6, 3.5, 'toro', 0), (21., -3.4, 'etio', 180), (43., 3.4, 'fitito', 0), (56.4, -3.3, 'doce', 176), (78., 3.5, 'clasico', 4), (93., -3.4, 'furgon', 180)): X, Z_ = A(q[0], q[1]); auto(q[2], X, Z_, rumbo(q[0]) + q[3])
    for n, x, f in (('baul', -54.9, 3.4), ('auto_radio', 76.4, 5.4), ('negro0', -58.4, -3.4), ('negro1', 12.6, 3.4), ('negro2', -71.4, -3.4), ('gato1', -47., 9.6), ('gato2', 52., 9.6)): X, Z_ = A(x, f); LUGAR[n] = [round(X, 2), 1., round(Z_, 2)]
    camion(5.4, -7.2, 77.)
    en('dia2_valijas'); [valija(*A(x, f), g, k) for x, f, g, k in ((-61, 2., 20, 'cueror'), (-59.6, 1.2, 70, 'azul'), (-33, -1., 10, 'rojo'), (-11, 3., 50, 'marron'), (26, 1., 0, 'verde'))]
    c = LUGAR['camion']; d = lambda i: (c[0] - 1.1 - i * 1.15, c[2] + .3 + i * .28 + (i % 2) * .12); LUGAR['fila'] = [v for i in range(8) for v in d(i)]
    en('dia5_bidones'); [bidon(*d(i), elige(['bidon', 'tela', 'bidon', 'amarillo'])) for i in range(8)]; [bidon(d(i)[0] + .3, d(i)[1] + .3) for i in (1, 4, 6)]
    quemado(*A(-32., .6), rumbo(-32) + 24, 'dia5_quemado'); quemado(*A(61., -.4), rumbo(61) - 38, 'dia5_quemado'); X, Z_ = A(-90., 1.); barricada(X, Z_, rumbo(-90) + 90, 7., 'dia5_barricada'); X, Z_ = A(69., -1.5); barricada(X, Z_, rumbo(69) + 90, 6., 'dia5_barricada')
    en('dia5_mas'); [tacho_fuego(*A(x, f)) for x, f in ()]
    for q in ((-14., 2.6, 40), (40.5, -1.2, -30)): quemado(*A(q[0], q[1]), rumbo(q[0]) + q[2], 'dia7_quemado')
    with con(*A(47.4, 6.4), rumbo(47) + 12): en('dia7_poste'); tubo((0, .3, 0), (.6, .5, 7.4), .11, .08, 'fierroc', 7); choca(.3, 3.6, .4, 7.4, alto=.6, tipo='dia7'); [tubo((-3 + i * 1.5, .16 + .05 * (i % 2), 3. + (i % 2)), (-1.5 + i * 1.5, .16, 3. + ((i + 1) % 2)), .02, .02, 'negro', 3, tapas=False) for i in range(4)]
    en('fijo')
    with alza():
        for x, f, n in ((-93., 9.6, 4), (-34., 9.8, 5), (-13., 9.4, 4), (30., 9.8, 5), (67., 9.6, 5), (100., 9.6, 4), (-60., -8.8, 4), (47., -8.8, 5)): X, Z_ = A(x, f); bolsas(X, Z_, n)
        X, Z_ = A(-41.4, 9.); contenedor(X, Z_, rumbo(-41)); X, Z_ = A(57., 9.); contenedor(X, Z_, rumbo(57) + 5); LUGAR['truco2'] = [*[round(v, 2) for v in A(57., 10.4)]]; X, Z_ = A(24., 9.2); banco(X, Z_, rumbo(24))
    for n, x, f in (('escarba0', -34., 8.8), ('escarba1', 45., 9.2), ('escarba2', 95., -8.6), ('chalk', 31., 9.)): LUGAR[n] = [*[round(v, 2) for v in A(x, f)]]
    with con(*A(100.5, -8.8), rumbo(100)): [tubo((q, 0, 0), (q, 2.6, 0), .05, .05, 'fierroc', 5) for q in (-1.5, 1.5)]; redondo(-1.5, 0, .1); redondo(1.5, 0, .1); cartel('ARCHIVO HISTÓRICO', 0, 2.02, 3.6, .5, '1c4a6a', 'e8f0f0', 12, z=.08); cartel('DEL AGUA', 0, 1.5, 3.6, .52, '1c4a6a', 'e8f0f0', 14, z=.08); LUGAR['archivo'] = [W(0, .9)[0], 1.2, W(0, .9)[1]] # en Barcala 202 está de verdad
    # hasta dónde se puede ir
    for c_, w, g in ((A(-108.5), 15, 90 + rumbo(-108)), (A(109.5), 15, 90 + rumbo(109)), ((5.2, -23.), 16, -13), ((-5.2, 23.), 16, -13)):
        n = int(w / 2.3); q = math.radians(g); [valla(c_[0] + (i - (n - 1) / 2) * 2.35 * math.cos(q) + azar(-.2, .2), c_[1] - (i - (n - 1) / 2) * 2.35 * math.sin(q) + azar(-.2, .2), g + azar(-10, 10)) for i in range(n)]; choca(c_[0], c_[1], w + 10, .6, g, alto=1.2)
    papeles(-106, 106, 260)
    for x, f, r in ((-50, 1., .9), (-19, -2., 1.), (28, 2., .8), (59, 5., 1.), (83, 1., 1.1)): en('dia5_manchas'); mancha(*A(x, f), r)
def rayas():
    en('suelo'); L = lambda x, f, w, l, g, y=.012: (lambda q: [caja(q[0], y, q[1], w, .004, l, 'linea', giro=g, lados='t')])(A(x, f))
    for x, falta in ((-106.8, .1), (-8.6, .15), (8.6, .1), (108., .05)):
        for i in range(8): R.random() > falta and L(x, -3.8 + i * 1.08, 2.6, .5, rumbo(x))

def calcareo():
    """El piso de la casa: calcáreos en damero, gastados."""
    from PIL import Image as I; r = np.random.default_rng(4); a = np.zeros((208, 208, 3))
    for j in range(26):
        for i in range(26): k = np.array(((172, 156, 128), (128, 92, 78))[(i + j) % 2]) * r.uniform(.93, 1.07); s = np.s_[j * 8:j * 8 + 8, i * 8:i * 8 + 8]; a[s] = k if r.random() > .02 else (96, 86, 76); a[j * 8, i * 8:i * 8 + 8] *= .8; a[j * 8:j * 8 + 8, i * 8] *= .8
    n = gaussian_filter(r.normal(size=(208, 208)), 16, mode='wrap'); a *= (1 + .16 * n / abs(n).max())[..., None] * r.uniform(.97, 1.03, (208, 208, 1)); I.fromarray(a.clip(0, 255).astype('uint8')).save(f'{Z.RAIZ}/arte/interior.png', optimize=True)
if __name__ == '__main__':
    calcareo()
    bpy.ops.wm.read_factory_settings(use_empty=True); os.makedirs(f'{RAIZ}/arte', exist_ok=True)
    with alza():
        fila(-106., [(12, altos), (9, verde), (9, taller), (14, refugio), (9, danza), (7, kiosco_), (12, baldio), (11, almacen), (13, esquina_)], FR); fila(9.6, [(12, bar), (9, rosa), (11, farmacia_), (15, deptos), (9.4, calzados), (10, panaderia), (11, matriceria), (10, radio_), (9, azul)], FR)
        sur(-106, -10, FR); sur(8, 106, FR); en('sur')
    mascara, acequia, zonas = suelos(); cosas(); rayas(); termina('barrio', mascara)
    m = json.load(open(f'{RAIZ}/datos/mapa-barrio.json')); print(len(json.dumps(m)))
