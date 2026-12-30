# PROTOTYPE - NOT FOR PRODUCTION
"""La Alem de la plazoleta Pellegrini al Hospital Central, modelada en Blender. Las calles, las esquinas, la plazoleta y el hospital salen del mapa, a escala
(© colaboradores de OpenStreetMap, Microsoft y Google, por Overture Maps, ODbL; ver src/godot-piso7/modelos/ciudad). Los frentes son inventados: no hay fotos.
Escribe modelos/ciudad.glb, arte/suelo.png (pasto, humedad y rincones oscuros, que calcula Cycles), arte/carteles.png y datos/ (piso y mapa).
    [MUESTRAS=16] python herramientas/ciudad.py
Metros y ejes de Godot: x al este, y arriba, z al sur; el cero está a 235 m al este y 190 al norte de Alem y San Juan. La cámara mira desde el sudeste: se ven las caras +x y +z."""
from piezas import *
from piezas import _y
from scipy.ndimage import gaussian_filter
import shapely
import zlib
from shapely import Polygon, LineString, Point, box
from shapely.ops import unary_union

X0, Z0, ANCHO, FONDO, PM = -224., -80., 608., 152., 4; MUESTRAS = int(os.environ.get('MUESTRAS', 12)); ASOL = (.72, .62, .34); LUGAR = {}; AUTOS = []; ARBOLES = []; FLORES = []; VEREDA = .15; SUF = '' # SUF: otra calle (garibaldi.py) guarda lo suyo con otro nombre
# ---------- las calles, del mapa ----------
ALEM = [(-205, 27.4), (-121, 22), (19, 15), (38.5, 13), (58.5, 10.5), (135, -5.5), (146.5, -6.5), (245, -1.5), (284.5, 0), (319.5, 2), (358.5, -3.5), (407.5, -13.5)]
CALLES = {'alem': (ALEM, 6.5), 'reta': ([(-211, -90), (-205, 25.5), (-205.5, 39.5), (-206.5, 47), (-216, 90)], 4.5), 'reta2': ([(-205.5, 36), (-260, 24)], 4.5), 'sanjuan': ([(-135.5, 127), (-129, 63), (-125.5, 34.5), (-121, 22), (-115.5, 7), (-113.5, -6), (-111, -50.5), (-109, -100)], 5.), 'rioja': ([(24, -90), (19, 15), (5, 80)], 5.), 'moreno': ([(58.5, 10.5), (65, 90)], 3.8), 'frente': ([(284.5, 0), (281, 90)], 3.8), 'salta': ([(139, -90), (135, -5.5), (130.5, 80)], 5.)}
ESQUINAS = [(-205, 27), (-121, 22), (19, 15), (58.5, 10.5), (135, -5.5), (284.5, 0)]
MARCO = box(X0, Z0, X0 + ANCHO, Z0 + FONDO); SUELOS = []
eje = LineString(ALEM); calzada = unary_union([LineString(p).buffer(w, cap_style='flat', join_style='mitre') for p, w in CALLES.values()] + [Point(q).buffer(9.) for q in ESQUINAS])
calzada = calzada.buffer(-2.5).buffer(2.5).buffer(3.).buffer(-3.) # las esquinas, redondeadas
def A(x, fuera=0.):
    """El punto de Alem a esa x, corrido hacia el norte (fuera > 0) o hacia el sur."""
    c = lambda x: float(np.interp(x, [p[0] for p in ALEM], [p[1] for p in ALEM])); d = np.array((2., c(x + 1) - c(x - 1))); d /= np.linalg.norm(d); return x + d[1] * fuera, c(x) - d[0] * fuera
def rumbo(x): a, b = A(x - 1), A(x + 1); return math.degrees(math.atan2(a[1] - b[1], b[0] - a[0]))

# ---------- la gente vive acá: las partes de una fachada ----------
def ventana(x, y, w, a, luz_=False, marco='blanco', reja=False, z=0.):
    caja(x, y, z + .03, w + .16, a + .14, .1, marco); caja(x, y + .07, z + .06, w, a, .1, 'luzc' if luz_ else 'noche', lados='f'); caja(x, y + .07, z + .09, .06, a, .1, marco, lados='fd'); caja(x, y - .08, z + .08, w + .3, .1, .24, 'cemento')
    if luz_: X = x; luz(X, y + a / 2, z + 1.1, 'ffb868', .7, 4.5, halo=.5)
    if reja: [caja(x - w / 2 + i * w / max(2, round(w / .22)), y, z + .16, .035, a + .1, .035, 'fierro', lados='fd') for i in range(round(w / .22) + 1)]
def persiana(x, w, a, y=0., media=False): y0 = 1.1 if media else 0.; media and caja(x, y, .03, w, 1.1, .06, 'oscuro', lados='f'); caja(x, y + y0, .05, w, a - y0, .12, 'persiana'); caja(x, y + a, .08, w + .2, .34, .3, 'fierro'); [caja(x + s * (w / 2 + .05), y, .06, .1, a, .16, 'fierro') for s in (-1, 1)]
def vidriera(x, w, a, y=.45, prendida=False): caja(x, y, .04, w, a, .08, 'luzf' if prendida else 'vidriera', lados='f'); caja(x, y - .08, .08, w + .16, .1, .2, 'fierroc'); caja(x, y + a, .08, w + .16, .1, .2, 'fierroc'); n = max(2, round(w / 1.6)); [caja(x - w / 2 + i * w / n, y, .08, .07, a, .12, 'fierroc', lados='fdi') for i in range(n + 1)]
def puerta(x, w=1., a=2.2, k='puerta', y=0.): caja(x, y, .04, w + .2, a + .12, .14, 'marmolo'); caja(x, y, .09, w, a, .1, k); caja(x + w * .34, y + 1., .16, .06, .14, .06, 'amarillo'); caja(x, y + a * .55, .12, w * .6, a * .32, .08, 'oscuro', lados='f')
def balcon(x, y, w, prof=.95, k='fierro'):
    caja(x, y - .14, prof / 2, w, .14, prof, 'cemento'); caja(x, y + .92, prof - .05, w, .05, .06, k)
    for s in (-1, 1): caja(x + s * (w / 2 - .03), y + .92, prof / 2, .06, .05, prof, k)
    for i in range(int(w / .2) + 1): caja(x - w / 2 + .03 + i * (w - .06) / int(w / .2), y, prof - .05, .03, .92, .03, k, lados='fd')
    for i in range(4): caja(x + w / 2 - .03, y, prof * (i + .5) / 4, .03, .92, .03, k, lados='fd')
def toldo(x, w, y, prof, k1, k2, baja=.75):
    antes = en_ya(); en('techos'); n = round(w / .6)
    for i in range(n):
        a, b, k = x - w / 2 + w * i / n, x - w / 2 + w * (i + 1) / n, (k1, k2)[i % 2]; P = [(a, y - baja, prof), (b, y - baja, prof), (b, y, .1), (a, y, .1)]; cara(P, k); cara([(a, y - baja - .26, prof), (b, y - baja - .26, prof), (b, y - baja, prof), (a, y - baja, prof)], k); i == n - 1 and cara([(b, y - baja, prof), (b, y - baja, .1), (b, y, .1)], k)
    en(antes)
def en_ya(): import piezas; return piezas._en[0]
def marquesina(x, w, y, prof, k='cementoo', luces_=0):
    antes = en_ya(); en('techos'); caja(x, y, prof / 2, w, .26, prof, k, tapa='membrana'); [caja(x - w / 2 + (i + .5) * w / luces_, y + .06, prof + .01, .1, .12, .05, 'luzc') for i in range(luces_)]; en(antes)
def aire(x, y, z=.0): caja(x, y, z + .28, .8, .55, .5, 'tela'); caja(x - .12, y + .08, z + .54, .4, .4, .03, 'telao'); caja(x, y - .05, z + .25, .84, .05, .5, 'fierro')
def tanque(x, y, z, r=.6): [caja(x + a * r * .7, y, z + b * r * .7, .08, .9, .08, 'fierro') for a in (-1, 1) for b in (-1, 1)]; tubo((x, y + .9, z), (x, y + 2., z), r, r, elige(['tanque', 'tanqueo', 'azul']), 10, 'tanqueo'); tubo((x, y + 2., z), (x, y + 2.15, z), r * .5, r * .4, 'tanqueo', 8)
def terraza(w, y, f):
    """Lo que hay arriba de los techos: tanque, aires, antena, ropa."""
    tanque(azar(1.2, w - 1.2), y, -f + azar(2, 4))
    for _ in range(int(w / 5)): caja(azar(1, w - 1), y, azar(-f + 1.5, -2), .9, .6, .7, 'telao', giro=elige([0, 90]))
    if w > 8 and azar(0, 1) < .6:
        a, b, z = w * .25, w * .75, azar(-f * .6, -2.4); [tubo((q, y, z), (q, y + 1.7, z), .03, .03, 'fierro', 4) for q in (a, b)]; caja((a + b) / 2, y + 1.62, z, b - a, .02, .02, 'fierroc'); [caja(a + .5 + i * (b - a) / 6, y + 1.62 - h, z, .5, h, .03, elige(['blanco', 'celeste', 'rosa', 'tela', 'azul'])) for i in range(5) for h in [azar(.5, .9)]]
    q = azar(1, w - 1); tubo((q, y, -f + 1.4), (q, y + 2.6, -f + 1.4), .03, .025, 'fierroc', 4); [caja(q, y + 1.7 + i * .25, -f + 1.4, 1. - i * .22, .03, .03, 'fierroc') for i in range(4)]
def cuerpo(w, alto, mat, f=13., techo='membrana', pretil=.7, zocalo='marmolo', borde='cemento', cosas_=True, choque=True):
    """La caja de un edificio, de x 0 a w y para atrás, con zócalo, cornisa, pretil y las cosas del techo."""
    caja(w / 2, 0, -f / 2, w, alto, f, mat, tapa=techo); zocalo and caja(w / 2, 0, .04, w, .5, .12, zocalo); caja(w / 2, alto - .1, .1, w, .22, .32, borde)
    if pretil: caja(w / 2, alto, -.12, w, pretil, .26, mat, tapa=borde); [caja(s, alto, -f / 2, .24, pretil, f, mat, tapa=borde) for s in (.12, w - .12)]; caja(w / 2, alto, -f + .12, w, pretil, .24, mat, tapa=borde)
    cosas_ and terraza(w, alto, f); choque and choca(w / 2, -f / 2, w, f)
def pisos(w, desde, cuantos, n, alto=3.1, vw=1.2, va=1.5, balcones=False, prendidas=.12, marco='blanco'):
    for p in range(cuantos):
        for i in range(n):
            x, y = (i + .5) * w / n, desde + p * alto; b = balcones and (i % 2 == p % 2 or balcones == 2); ventana(x, y + (.05 if b else .85), vw, 2.1 if b else va, R.random() < prendidas, marco); b and balcon(x, y, vw + 1.)
            if not b and R.random() < .3: aire(x + vw * .9, y + .3)

# ---------- los frentes del lado norte, de Reta a Salta. (ancho, qué) ----------
def edificio(w): cuerpo(w, 15.4, 'rev_gris', 15); pisos(w, 3.4, 4, 5, balcones=True); puerta(2.2, 1.6, 2.5, 'fierro'); persiana(6.5, 4.6, 2.7); persiana(12.6, 5., 2.7, media=True); marquesina(w / 2, w - .4, 3., 1.5)
def tintoreria(w): cuerpo(w, 4.4, 'rev_celeste', 12); persiana(w * .62, w * .55, 2.6); puerta(1.4, k='puertao'); cartel('TINTORERÍA', w / 2, 3.15, w - 1.4, .75, '2c4a6a', 'e8e0cc', 13)
def musica(w):
    cuerpo(w, 7.8, 'rev_ocre', 14); pisos(w, 4., 1, 4, balcones=2); vidriera(3.7, 5., 2.3); vidriera(11., 4., 2.3); puerta(7.7, 1.4, 2.4, 'marron'); cartel('CASA DE MÚSICA', w / 2, 3.1, w - 2, .8, '3a1e22', 'e8c878', 14); toldo(3.7, 5.4, 3.05, 1.3, 'rojo', 'crema')
def repuestos(w): cuerpo(w, 4.8, 'ladrillo', 13); persiana(w * .3, w * .42, 3.); persiana(w * .76, w * .36, 3.); cartel('REPUESTOS', w / 2, 3.5, w - 1., .85, 'c0a030', '1c1a1e', 15); [caja(w * .5, i * .22, .4, .7, .22, .7, 'goma', giro=i * 14) for i in range(3)]
def maestro(w):
    cuerpo(w, 8.6, 'rev_crema', 15, borde='marmolo'); pisos(w, 4.4, 1, 6, vw=1.1, va=2.1, balcones=2); puerta(w / 2, 2., 3., 'marron'); [ventana(x, 1.1, 1.3, 1.9, False, 'marmolo', True) for x in (2.4, 5.2, w - 5.2, w - 2.4)]; [caja(x, .5, .14, .5, 7.8, .3, 'rev_crema') for x in (.5, w / 2 - 2., w / 2 + 2., w - .5)]; cartel('CASA DEL MAESTRO', w / 2, 3.6, 5.6, .55, '6c5c40', 'f0e4c4', 11)
    caja(w / 2, 8.6, 0, 5., 1.5, .3, 'rev_crema', tapa='marmolo'); [tubo((w / 2 - 2.6, 4.5, .3), (w / 2 - 2.6, 6.6, 1.7), .03, .03, 'blanco', 4) for _ in (0,)]
def cafe(w):
    cuerpo(w, 8.2, 'rev_rosa', 15); pisos(w, 4.4, 1, 5, balcones=True, prendidas=.3); vidriera(4., 6.4, 2.5, .4, False); vidriera(11.6, 3.4, 2.5, .4); puerta(8.6, 1.5, 2.5, 'marron'); cartel('CAFÉ', w / 2, 3.25, 4.4, .85, '2a1a16', 'f0c878', 18, True); luz(w / 2, 3.2, 1.2, 'ffb060', 1.4, 6.5, 'titila', .7); toldo(3.9, 6.6, 3.1, 1.7, 'verde', 'crema')
    for x, z, t in ((1.6, 2.6, 0), (4.2, 2.9, 1), (6.6, 2.5, 0)): mesita(x, z, t)
    for p in range(1): [ventana_d(w, z, 5.2, 1.2, 1.5) for z in (-4, -8, -12)]
def ventana_d(w, z, y, vw, va, luz_=False):
    """Una ventana en la pared del este."""
    with con(w, z, 90): ventana(0, y, vw, va, luz_)
def mesita(x, z, caida=0):
    if caida: tubo((x, .5, z - .1), (x + .7, .5, z + .1), .04, .04, 'fierro', 5); tubo((x + .7, .5, z + .1), (x + .74, .5, z + .1), .45, .45, 'marmol', 9)
    else: tubo((x, 0, z), (x, .72, z), .05, .05, 'fierro', 5); tubo((x, .72, z), (x, .76, z), .42, .42, 'marmol', 9)
    redondo(x, z, .42, .8)
    for a in (azar(0, 1), azar(2.4, 3.6)): silla(x + math.cos(a) * .85, z + math.sin(a) * .85, math.degrees(-a) + 90, k='marron')
def silla(x, z, g, k='madera', y=0.):
    with con(x, z, g): caja(0, y + .42, 0, .4, .05, .4, k); caja(0, y + .45, .19, .4, .45, .05, k); [caja(a * .16, y, b * .16, .04, .42, .04, 'mesa') for a in (-1, 1) for b in (-1, 1)]
def suelas(w):
    """El almacén de suelas (Alem 252): se puede entrar. Adentro anda un reloj, para atrás."""
    F, H, E = 9., 3.7, .24; en('interior'); caja(w / 2, -.1, -F / 2, w, .1, F, 'interior', lados='t')
    en('frente'); parte = lambda x0, x1, y0, y1: caja((x0 + x1) / 2, y0, -E / 2, x1 - x0, y1 - y0, E, 'rev_verde', tapa='cemento')
    parte(0, 1.5, 0, H); parte(1.5, 2.9, 2.35, H); parte(2.9, 3.6, 0, H); parte(3.6, 8., 0, .55); parte(3.6, 8., 2.6, H); parte(8., w, 0, H); caja(w / 2, H, -.12, w, .8, .3, 'rev_verde', tapa='cemento'); caja(w / 2, H - .1, .1, w, .2, .3, 'cemento'); cartel('SUELAS Y CUEROS', 5.2, 2.72, 6.2, .75, '5a3620', 'f0d8a0', 14, True); luz(5.2, 3., 1.3, 'ffb868', 1.2, 6., 'fija', .6)
    caja(5.8, .55, -.12, 4.4, 2.05, .05, 'vidriera', lados='f'); [caja(3.6 + i * 1.1, .55, -.06, .07, 2.05, .14, 'fierroc') for i in range(5)]; [caja(q, 0, -.12, .1, 2.35, .3, 'madera') for q in (1.5, 2.9)]; caja(2.86, 0, -.75, .06, 2.25, 1.25, 'puerta')
    for x, z, a, f in ((.12, -F / 2, .24, F), (w - .12, -F / 2, .24, F), (w / 2, -F + .12, w, .24)): caja(x, 0, z, a, H, f, 'rev_verde', tapa='cemento'); choca(x, z, a, f)
    choca(.75, -.12, 1.5, .3); choca(5.95, -.12, 6.1, .3)
    en('suelas_techo'); caja(w / 2, H - .2, -F / 2, w - .4, .14, F - .4, 'membrana'); en('interior')
    caja(5.4, 0, -4.6, 4.2, 1.02, .75, 'madera', tapa='mesa'); choca(5.4, -4.6, 4.2, .75, alto=1.1); caja(6.6, 1.02, -4.6, .5, .32, .4, 'fierroc'); caja(4.4, 1.02, -4.6, .8, .05, .5, 'cuero'); caja(4.1, 1.07, -4.55, .3, .04, .4, 'marron')
    for x in (1.6, 4., 6.4): # estantes con hormas y suelas
        caja(x, 0, -F + .5, 2.1, 2.3, .06, 'mesa'); [caja(x, y, -F + .62, 2.1, .06, .5, 'madera') for y in (.1, .7, 1.3, 1.9)]; [caja(x - .85 + i * .34, y + .06, -F + .66, .2, .16, .34, elige(['cuero', 'cueror', 'marron', 'negro', 'mesa'])) for i in range(6) for y in (.1, .7, 1.3, 1.9)]
    choca(4., -F + .6, 7.4, .7)
    for i in range(3): tubo((8.2, .02, -6.4 + i * .9), (8.2, .9, -6.4 + i * .9), .2, .2, elige(['cuero', 'cueror', 'marron']), 8)
    choca(8.2, -5.5, .5, 2.4, alto=1.); caja(.9, 0, -3., .8, .5, .8, 'madera', giro=12); caja(.95, .5, -3., .5, .3, .5, 'cuero'); choca(.9, -3., .9, .9, alto=.9)
    tubo((.26, 1.75, -5.4), (.36, 1.75, -5.4), .42, .42, 'marron', 14); tubo((.36, 1.75, -5.4), (.38, 1.75, -5.4), .36, .36, 'crema', 14) # el reloj, en la pared
    en('reloj_min'); caja(0, 0, 0, .02, .3, .04, 'negro'); en('reloj_hora'); caja(0, 0, 0, .02, .2, .06, 'negro'); en('frente'); X, Z = W(.4, -5.4); LUGAR['reloj'] = [X, 1.75 + VEREDA, Z]; X, Z = W(5.4, -3.8); LUGAR['mostrador'] = [X, 1.1, Z]; X, Z = W(4.6, -6.2); LUGAR['suelero'] = [X, 0, Z]; X, Z = W(2.2, -1.2); LUGAR['suelas'] = [X, 0, Z]; LUGAR['suelas_giro'] = giro_(); luz(5., 2.4, -5., 'ffc070', 1.3, 7., 'interior', .4)
    with con(0, 0): tapa_ = [(0.2, -F + .2), (w - .2, .0)]; LUGAR['suelas_caja'] = [*W(w / 2, -F / 2), w / 2 - .1, F / 2 - .05, math.radians(giro_())]
def academia(w): cuerpo(w, 8., 'rev_blanco', 13); pisos(w, 4.2, 1, 4, va=1.9); puerta(1.8, 1.3, 2.4, 'azul'); vidriera(6.2, 6., 2.2, .7); cartel('ACADEMIA', w / 2, 3.15, w - 1.6, .7, '24406a', 'f0f0e8', 14)
def optica(w):
    cuerpo(w, 4.6, 'rev_gris', 12); vidriera(4.4, 4.2, 2.3, .5); puerta(1.3, k='fierro'); cartel('ÓPTICA', w / 2, 3.1, w - 1., .75, 'e0dccf', '2c5a6a', 15)
    for s in (-1, 1): tubo((w / 2 + s * .5, 5.4, .1), (w / 2 + s * .5, 5.4, .2), .42, .42, 'negro', 12, 'celeste')
    caja(w / 2, 5.38, .15, .3, .07, .1, 'negro')
def galeria(w):
    """La galería: un pasillo ancho con negocios cerrados, por donde salen."""
    cuerpo(w, 8.8, 'rev_crema', 16, zocalo='marmolo'); pisos(w, 4.8, 1, 6, va=2.); caja(w / 2, 0, .05, 6.4, 3.6, .12, 'oscuro', lados='f'); [caja(w / 2 + s * 3.3, 0, .15, .5, 3.7, .5, 'marmolt') for s in (-1, 1)]; vidriera(2.4, 3.8, 2.4); vidriera(w - 2.4, 3.8, 2.4); marquesina(w / 2, 9., 3.9, 1.9, 'marmolo', 12); cartel('GALERÍA', w / 2, 4.2, 6., .9, '2c2624', 'f4d890', 19, True, z=1.95)
    for i in range(3): caja(w / 2 - 2 + i * 1.9, 0, .1, 1.5, 2.3, .05, 'noche', lados='f'); caja(w / 2 - 2 + i * 1.9, 2.4, .12, 1.3, .3, .05, elige(['luzr', 'luza', 'azul', 'morado']), lados='f')
    luz(w / 2, 2.8, 1.6, 'ff9a78', 1.3, 7., 'titila', .8); LUGAR['galeria'] = [*W(w / 2, .8)]
def obra(w):
    en('frente'); [caja((i + .5) * w / 9, 0, 0, w / 9 - .04, 2.3 + azar(-.1, .1), .06, 'chapa' if i % 4 else 'madera', incl=azar(-2, 2)) for i in range(9)]; choca(w / 2, 0, w, .3); choca(w / 2, -7, w, 13.6); cartel('OBRA', w * .3, 1.2, 1.6, .7, 'd0a040', '1c1a1e', 14)
    for x in (.8, w / 2, w - .8):
        for z in (-2, -7, -12): caja(x, 0, z, .4, 7.4, .4, 'cementoo')
    caja(w / 2, 3.4, -7, w - .6, .3, 11.6, 'losa', tapa='losa'); caja(w / 2, 7.2, -8, w - .6, .3, 9.6, 'losa'); [tubo((x, 7.4, z), (x + azar(-.1, .1), 8.3, z), .02, .02, 'oxido', 3) for x in (.8, w / 2, w - .8) for z in (-4, -7, -12)]; caja(w / 2, 0, -13.4, w, 7., .3, 'ladrillo'); bola((w * .6, .1, -4), (1.8, .9, 1.4), 'ladrilloliso', 4, 9)
def cine(w):
    cuerpo(w, 11.4, 'rev_rojo', 18, zocalo='marmolo'); [caja(x, 4.6, .15, .7, 6.4, .3, 'marmolo') for x in (2, 6.5, w - 6.5, w - 2)]; [puerta(w / 2 - 3.3 + i * 2.2, 1.8, 2.6, 'marron') for i in range(4)]; [caja(x, .9, .08, 1.7, 2.1, .1, 'fierroc') or cara([(x - .75, 1., .16), (x + .75, 1., .16), (x + .75, 2.9, .16), (x - .75, 2.9, .16)], 'carteles', afiche(i)) for i, x in enumerate((2., 4.1, w - 4.1, w - 2.))]
    marquesina(w / 2, w - 3, 3.7, 2.5, 'marmolo', 22); antes = en_ya(); en('techos'); cartel('HOY NO HAY FUNCIÓN', w / 2, 4., 9., .8, 'e8e0c8', '1c1a1e', 15, True, z=2.52); en(antes); cartel('CINE', w / 2, 8., 5.4, 1.5, '3a1418', 'ffd070', 34, True); luz(w / 2, 3.1, 1.8, 'ffc880', 1.6, 8., 'titila', .9)
def afiche(i):
    k = [('2a3c5a', 'e8b060'), ('5a2028', 'e8dcc0'), ('28443a', 'f0d070'), ('3c2a4a', 'e0a0a0')][i]
    def p(d, im): d.rectangle((0, 0, 40, 50), fill=hx(k[0])); d.ellipse((10, 8, 30, 30), fill=hx(k[1])); d.rectangle((6, 34, 33, 37), fill=hx(k[1])); d.rectangle((10, 41, 28, 43), fill=hx(k[1])); d.polygon([(14, 30), (20, 12), (26, 30)], fill=hx(k[0]))
    return dibujo(40, 50, p)
def ferreteria(w):
    cuerpo(w, 4.8, 'rev_ocre', 13); persiana(6.4, 5.4, 2.8); vidriera(2., 2.4, 2.1); cartel('FERRETERÍA', w / 2, 3.35, w - .8, .9, 'b03a28', 'f4e8c8', 16)
    for i in range(4): tubo((8.9 + i * .16, 0, .5), (9. + i * .16, 1.4, .2), .02, .02, 'madera', 4)
    tubo((.6, 0, .6), (.6, .5, .6), .22, .26, 'fierroc', 8, 'oscuro'); tubo((.75, 0, 1.2), (.75, .45, 1.2), .2, .25, 'rojo', 8, 'oscuro')
def mercado(w):
    cuerpo(w, 7.6, 'ladrillo', 19, 'chapa', borde='rev_crema'); n = 5
    for i in range(n):
        x = (i + .5) * w / n; [persiana(x, 3.6, 3.4, media=i == 2)]; caja(x, 3.9, .1, 3.8, .25, .3, 'marmolo'); caja(x, 4.6, .06, 2.6, 1.3, .1, 'noche'); [caja(x - 1.3 + q * .65, 4.6, .1, .06, 1.3, .1, 'fierroc') for q in range(5)]; caja(x - w / n / 2, 0, .12, .6, 7.6, .3, 'ladrillo')
    cartel('MERCADO', w / 2, 6.15, 9., 1.1, '2e4a34', 'f4e8c0', 26); toldo(w * .3, 7.4, 3.8, 2., 'naranja', 'crema'); toldo(w * .9, 4.8, 3.8, 2., 'verde', 'crema')
    for x, z, k in ((3.2, 1.6, 'rojo'), (4.6, 1.5, 'verdem'), (6., 1.7, 'naranja'), (7.6, 1.4, 'amarillo')): # los cajones de fruta, volcados
        with con(x, z, azar(-20, 20)): caja(0, 0, 0, .9, .5, .6, 'madera'); [bola((azar(-.35, .35), .52, azar(-.2, .2)), .09, k, 3, 5) for _ in range(9)]; choca(0, 0, .9, .6, alto=.6)
    [bola((azar(2, 10), .07, azar(2.2, 4.6)), .08, elige(['rojo', 'naranja', 'verdem', 'amarillo']), 3, 5) for _ in range(26)]
    for z in (-4, -9, -14): ventana_d(w, z, 4.4, 2.2, 1.4)
    with con(w, -9, 90): cartel('VERDURAS FRUTAS CARNES', 0, 2.2, 9., 1., 'd8c890', '2e4a34', 17)
    luz(w / 2, 3., 2., 'ffb060', 1., 6.5, 'titila', .7)
def plaza(w):
    """La plaza con la calesita: abierta, se puede pasar por adentro."""
    en('fijo'); P = [W(0, 0), W(w, 0), W(w, -20), W(0, -20)]; LUGAR['plaza'] = P; cx, cz = w * .48, -8.; X, Z = W(cx, cz); LUGAR['calesita'] = [X, VEREDA, Z]
    tubo((cx, 0, cz), (cx, .22, cz), 3.7, 3.7, 'marmolo', 20, 'madera'); redondo(cx, cz, 3.8, 3.); en('calesita')
    with con(-W(0, 0)[0], -W(0, 0)[1]) if False else _suelto():
        tubo((0, .22, 0), (0, 3.2, 0), .45, .4, 'crema', 10)
        for i in range(8):
            a = i / 8 * math.tau; q = lambda r, y, t=0.: (math.cos(a + t) * r, y, math.sin(a + t) * r); tubo(q(2.7, .22), q(2.7, 3.), .03, .03, 'amarillo', 4)
            with con(q(2.7, 0)[0], q(2.7, 0)[2], -math.degrees(a) - 90): y = .7 + .25 * (i % 2); caja(0, y, 0, .85, .38, .28, ('blanco', 'marron', 'negro', 'crema')[i % 4]); caja(.45, y + .28, 0, .26, .5, .2, ('blanco', 'marron', 'negro', 'crema')[i % 4], incl=0); caja(.62, y + .62, 0, .34, .2, .18, ('blanco', 'marron', 'negro', 'crema')[i % 4]); caja(0, y + .36, 0, .34, .1, .32, ('rojo', 'azul')[i % 2]); [caja(s * .32, y - .34, t * .09, .08, .36, .08, ('blanco', 'marron', 'negro', 'crema')[i % 4]) for s in (-1, 1) for t in (-1, 1)]
        en('calesita_techo')
        for i in range(16): a, b = i / 16 * math.tau, (i + 1) / 16 * math.tau; P = lambda t, r, y: (math.cos(t) * r, y, math.sin(t) * r); cara([P(b, 3.6, 3.1), P(a, 3.6, 3.1), P(a, .1, 4.5), P(b, .1, 4.5)], ('rojo', 'crema')[i % 2]); cara([P(b, 3.6, 2.7), P(a, 3.6, 2.7), P(a, 3.6, 3.1), P(b, 3.6, 3.1)], ('crema', 'rojo')[i % 2]); caja(*P(a, 3.62, 2.86), .09, .09, .09, 'luzc' if i % 3 else 'noche')
        bola((0, 4.6, 0), .16, 'amarillo', 4, 7)
    en('fijo'); luz(cx, 2.4, cz + 1.5, 'ffc070', 1.1, 7.5, 'titila', .8)
    x, z = w * .84, -6.4; caja(x, 0, z, 2., .3, 2., 'marmolo'); caja(x, .3, z, 1.2, 1.5, 1.2, 'marmolt'); choca(x, z, 2., 2., alto=1.8); tubo((x, 1.8, z), (x, 2.9, z), .26, .2, 'tanqueo', 7); tubo((x, 2.8, z), (x, 3.5, z), .3, .24, 'tanqueo', 7); bola((x, 3.75, z), .17, 'tanqueo', 5, 7); tubo((x, 3.4, z), (x + .7, 3.7, z + .3), .09, .07, 'tanqueo', 5) # la estatua
    x, z = w * .13, -9.; [tubo((x + s * 1.7, 0, z + t * .8), (x + s * 1.7, 2.3, z), .05, .05, 'rojo', 5) for s in (-1, 1) for t in (-1, 1)]; tubo((x - 1.7, 2.3, z), (x + 1.7, 2.3, z), .05, .05, 'rojo', 5); LUGAR['hamacas'] = [*W(x, z), giro_()]; choca(x - 1.7, z, .3, 1.7); choca(x + 1.7, z, .3, 1.7)
    for x, z, g in ((w * .24, -3.2, 0), (w * .7, -3., 0), (w * .3, -14, 0), (w * .74, -13.6, 0)): banco(x, z, g)
    for x, z in ((w * .06, -2.), (w * .94, -2.2), (w * .3, -11.6), (w * .66, -13)): X, Z = W(x, z); ARBOLES.append([X, VEREDA, Z, 2.3, 0]); tronco(x, z)
    for x in (w * .36, w * .62): farolito(x, -2., True)
    choca(w / 2, -20.3, w, .5); [caja((i + .5) * w / 8, 0, -20.3, w / 8, 2.6, .2, 'ladrillo') for i in range(8)]
class _suelto:
    """Una parte que el juego mueve: se arma en el cero, sin el lugar de la fachada."""
    def __enter__(s): import piezas; s.m = list(piezas._M); piezas._M[:] = [(0., 0., 1., 0.)]
    def __exit__(s, *_): import piezas; piezas._M[:] = s.m
def escuela(w):
    cuerpo(w, 8.4, 'rev_blanco', 15); [ventana(x, y, 1.9, 1.7, False, 'celeste', y < 2) for x in (2.4, 5.6, w - 5.6, w - 2.4) for y in (1.1, 4.9)]; puerta(w / 2, 2.6, 2.9, 'azul'); caja(w / 2, 4.2, .1, 5., .3, .4, 'celeste'); ventana(w / 2, 5., 3., 1.7, False, 'celeste'); cartel('ESCUELA', w / 2, 3.3, 5., .75, '3e5a80', 'f0ece0', 16); tubo((w / 2 - 3.4, 0, .9), (w / 2 - 3.4, 7., .9), .06, .04, 'blanco', 6); redondo(w / 2 - 3.4, .9, .15)
    for i, k in enumerate(('celeste', 'blanco', 'celeste')): cara([(w / 2 - 3.36, 6.2 - i * .3, .9), (w / 2 - 2., 6. - i * .3, 1.2), (w / 2 - 2., 6.3 - i * .3, 1.2), (w / 2 - 3.36, 6.5 - i * .3, .9)], k)
def farmacia(w):
    cuerpo(w, 4.8, 'rev_blanco', 13); vidriera(5.9, 6., 2.3, .5); puerta(1.6, 1.3, 2.4, 'fierroc'); cartel('FARMACIA', w / 2, 3.2, w - 1.4, .85, 'e8ece4', '1e8a58', 18, True)
    with con(w - 1., .1): caja(0, 4.3, .9, .3, 1.2, .1, 'fierro', lados='fd'); [caja(0, 4.2 + a, .75, b, c, .22, 'luzv') for a, b, c in ((0, .42, 1.3), (.42, 1.3, .44))]; luz(0, 4.2, 1.5, '50ff9c', 1.7, 8., 'titila', 1.1)
def kiosco(w):
    cuerpo(w, 4., 'rev_ocre', 9); caja(w / 2, 1., .04, 3.6, 1.7, .1, 'luzc', lados='f'); [caja(w / 2 - 1.5 + i * .33, 1.1 + (i % 2) * .05, .12, .24, .5 + .1 * (i % 3), .1, elige(['rojo', 'amarillo', 'azul', 'verde', 'naranja', 'rosa'])) for i in range(10)]; caja(w / 2, .86, .3, 3.9, .1, .6, 'madera'); caja(w / 2, 0, .2, 3.8, .86, .3, 'rojo'); cartel('KIOSCO', w / 2, 3., 4., .7, 'c83828', 'ffe8a0', 16, True); toldo(w / 2, 4.2, 2.95, 1.2, 'rojo', 'blanco', .4); luz(w / 2, 1.9, 1., 'ffd080', 1.8, 6.5, 'fija', .7); choca(w / 2, .3, 3.9, .7, alto=1.); LUGAR['kiosco'] = [W(w / 2, .5)[0], 1.2, W(w / 2, .5)[1]]
    caja(.6, 0, .7, .7, 1.2, .5, 'azul'); [caja(.6, .2 + i * .32, .96, .6, .24, .03, 'tela') for i in range(3)]; choca(.6, .7, .7, .5, alto=1.2); LUGAR['diario'] = [W(.6, 1.)[0], 1.1, W(.6, 1.)[1]]
def ortopedia(w): cuerpo(w, 7.6, 'rev_verde', 13); pisos(w, 4., 1, 3); vidriera(3.4, 4.4, 2.2); puerta(7.4, k='puertao'); cartel('ORTOPEDIA', w / 2, 3.05, w - 1., .7, 'd8d0b8', '3a5448', 14); tubo((2.2, 0, 1.2), (2.2, .06, 1.2), .3, .3, 'goma', 9); silla_ruedas(2.6, 2.4, 40)
def silla_ruedas(x, z, g):
    with con(x, z, g): caja(0, .48, 0, .5, .06, .5, 'negro'); caja(0, .5, .24, .5, .55, .05, 'negro'); [tubo((s * .3, .32, .1), (s * .34, .32, .1), .32, .32, 'fierroc', 10) for s in (-1, 1)]; [tubo((s * .2, .1, -.35), (s * .24, .1, -.35), .1, .1, 'goma', 6) for s in (-1, 1)]; caja(0, .12, -.5, .4, .04, .2, 'fierro')
    redondo(x, z, .4, .9)
def cocheria(w): cuerpo(w, 5.6, 'rev_gris', 14, zocalo='marmolt'); persiana(3.6, 5.2, 3.2, media=True); vidriera(9., 3.6, 2.3); cartel('COCHERÍA', w / 2, 3.85, w - 2., .85, '1c1a1e', 'd8c890', 18); [caja(9. + s * 1.2, .5, .5, .3, .5, .3, 'marmol') for s in (-1, 1)]
def pension(w): cuerpo(w, 10.6, 'rev_rosa', 14); pisos(w, 3.8, 2, 3, balcones=True, prendidas=.35); puerta(w / 2, 1.3, 2.5, 'marron'); [ventana(x, 1., 1.1, 1.5, False, 'crema', True) for x in (1.7, w - 1.7)]; cartel('PENSIÓN', w / 2, 2.85, 3.6, .6, '3c2a4a', 'f0c0a0', 13, True); luz(w / 2, 3., 1., 'ffb0a0', 1.1, 5.5, 'fija', .6); [ventana_d(w, z, y, 1.1, 1.5, z == -8 and y > 6) for z in (-4, -8, -12) for y in (4.6, 7.8)]; en('frente'); [cartel('HABITACIONES', w, 4.5, .02, .02, '000000', '000000', 9)] if False else None

LINEA = 15.4
def fila(desde, lista, fuera=LINEA):
    x = desde
    for w, que in lista:
        c = x + w / 2; a = A(c, fuera); g = rumbo(c); d = math.cos(math.radians(g)), -math.sin(math.radians(g))
        with con(a[0] - d[0] * w / 2, a[1] - d[1] * w / 2, g): en('frente'); _y[0] = 0.; que(w - .04)
        x += w * d[0]
    print(que.__name__, 'termina en', round(x, 1))
def sur(desde, hasta, fuera=12.):
    """Las casas de la vereda de enfrente: están de espaldas a la cámara, así que se ven los techos. Bajas, para que no tapen la calle."""
    x = desde
    while x < hasta - 4:
        w = min(azar(7, 13), hasta - x); w = hasta - x if hasta - x - w < 4 else w; c = x + w / 2; a = A(c, -fuera); g = rumbo(c); f = azar(9, 13); al = azar(3.1, 4.4); m = elige(['rev_crema', 'rev_celeste', 'rev_rosa', 'rev_ocre', 'rev_verde', 'ladrillo', 'rev_blanco']); d = math.cos(math.radians(g)), -math.sin(math.radians(g))
        with con(a[0] + d[0] * w / 2, a[1] + d[1] * w / 2, g + 180): # mirando al norte
            en('sur'); _y[0] = 0.; cuerpo(w - .04, al, m, f, elige(['membrana', 'chapa', 'membrana', 'membranar', 'teja'][:4]), pretil=.45)
        x += w
def esquina_sur(P, alto, m, techo='membrana'):
    en('sur'); (x0, z0, x1, z1) = P; caja((x0 + x1) / 2, 0, (z0 + z1) / 2, x1 - x0, alto, z1 - z0, m, tapa=techo); choca((x0 + x1) / 2, (z0 + z1) / 2, x1 - x0, z1 - z0); caja((x0 + x1) / 2, alto, z1 - .1, x1 - x0, .45, .2, m); caja(x1 - .1, alto, (z0 + z1) / 2, .2, .45, z1 - z0, m)
    with con(x0, z1): terraza(x1 - x0, alto, z1 - z0)

# ---------- lo de la calle ----------
def tronco(x, z, alto=3.4): tubo((x, -.1, z), (x + .08, alto, z), .2, .13, 'palo', 7); [tubo((x + .06, alto * .8, z), (x + a, alto + 1.1, z + b), .09, .05, 'palo', 5) for a, b in ((.8, .3), (-.7, .5), (.1, -.8))]; redondo(x, z, .26)
def arbol(x, z, r=2.1): tronco(x, z); X, Z = W(x, z); ARBOLES.append([round(X, 2), VEREDA + .5, round(Z, 2), round(r, 2), 0])
def farol(x, fuera, prendido=True, tipo='fija'):
    """La columna de alumbrado de la avenida, con el brazo hacia la calle."""
    X, Z = A(x, fuera); g = rumbo(x) + (0 if fuera > 0 else 180)
    with con(X, Z, g): en('fijo'); tubo((0, 0, 0), (0, 6.6, 0), .11, .07, 'fierroc', 7); caja(0, 0, 0, .34, .4, .34, 'cemento'); redondo(0, 0, .16); en('techos'); tubo((0, 6.5, 0), (0, 7.1, 1.7), .05, .05, 'fierroc', 5); caja(0, 7., 2.1, .34, .16, .8, 'fierroc'); caja(0, 6.96, 2.1, .26, .05, .7, 'luzc' if prendido else 'noche', lados='fdip'); prendido and luz(0, 6.7, 2.1, 'ffb466', 3., 13., tipo, 1.3)
def farolito(x, z, prendido=True, tipo='fija'): tubo((x, 0, z), (x, .5, z), .13, .09, 'hierro', 7); tubo((x, .5, z), (x, 2.9, z), .055, .045, 'hierro', 6); caja(x, 2.9, z, .3, .06, .3, 'hierro'); bola((x, 3.14, z), .23, 'luzc' if prendido else 'telao', 5, 8); caja(x, 3.34, z, .22, .08, .22, 'hierro'); redondo(x, z, .14); prendido and luz(x, 3.14, z, 'ffc070', 1.9, 8.5, tipo, 1.1)
def banco(x, z, g=0., k='marmol'):
    with con(x, z, g): caja(0, .4, 0, 1.9, .08, .5, k); [caja(s * .7, 0, 0, .14, .4, .42, k) for s in (-1, 1)]; caja(0, .5, -.24, 1.9, .42, .07, k); choca(0, 0, 1.9, .55, alto=.6)
def bolsas(x, z, n=5):
    for i in range(n): a, r = azar(0, 6.3), azar(.1, .6); bola((x + math.cos(a) * r, .22 + (i > 3) * .3, z + math.sin(a) * r), (azar(.26, .38), azar(.24, .32), azar(.26, .36)), elige(['bolsa', 'bolsac', 'bolsa', 'verde']), 4, 7)
    redondo(x, z, .65, .5)
def contenedor(x, z, g):
    with con(x, z, g): caja(0, .18, 0, 1.9, 1.1, 1.1, 'cartelv'); caja(0, 1.28, .02, 2., .1, 1.2, 'verde', incl=0); [caja(-.8 + i * .4, .3, .57, .07, .9, .05, 'verde') for i in range(5)]; [tubo((a * .8, .1, b * .5), (a * .8 + .06, .1, b * .5), .1, .1, 'goma', 6) for a in (-1, 1) for b in (-1, 1)]; caja(.5, 1.38, .1, .5, .25, .4, 'bolsa', 20); choca(0, 0, 2., 1.2, alto=1.4)
def tacho_fuego(x, z):
    y = piso(*W(x, z)); tubo((x, y, z), (x, y + .88, z), .3, .3, 'oxido', 9, 'brasa'); [tubo((x, y + .3 * i + .02, z), (x, y + .3 * i + .07, z), .32, .32, 'marron', 9, tapas=False) for i in range(1, 3)]; redondo(x, z, .34, 1.); X, Z = W(x, z); luz(x, y + 1.3, z, 'ff8c3c', 2.6, 9., 'fuego', 1.4)
def valla(x, z, g):
    y = piso(*W(x, z))
    with con(x, z, g): [caja(s * .95, y, 0, .08, 1.1, .5, 'fierroc') for s in (-1, 1)]; [caja(0, y + .3 + i * .36, .02, 2.1, .22, .05, ('rojo', 'blanco', 'rojo')[i]) for i in range(3)]; choca(0, 0, 2.2, .3, alto=1.1)
def auto(que, x, z, g, y=None): X, Z = W(x, z); AUTOS.append([que, round(X, 2), round(Z, 2), g, piso(X, Z) if y is None else y]); choca(x, z, 4.0 if que != 'fitito' else 3., 1.7, g, alto=1.35)
def papeles(x0, x1, n):
    for _ in range(n): x = azar(x0, x1); X, Z = A(x, azar(-10, 14)); caja(X, piso(X, Z) + .012, Z, azar(.14, .3), .01, azar(.12, .24), elige(['blanco', 'tela', 'crema', 'telao', 'amarillo']), giro=azar(0, 90), lados='t')
def mancha(x, z, r):
    """Sangre seca en el suelo: un borde irregular y algunas gotas alrededor. Usa su propio azar para no mover el resto de la ciudad."""
    [azar(0, 1) for _ in range(18)]; q = np.random.default_rng(int(abs(x * 71 + z * 13) * 10)); n = 30; f = q.uniform(0, math.tau, 4); y = piso(x, z) + .014
    def borde(cx, cz, r, k): a = -k / n * math.tau; s = r * (.72 + .2 * math.sin(2 * a + f[0]) + .16 * math.sin(3 * a + f[1]) + .1 * math.sin(7 * a + f[2]) + .06 * math.sin(11 * a + f[3])); return (cx + math.cos(a) * s, y, cz + math.sin(a) * s * .8)
    for cx, cz, t in [(x, z, r)] + [(x + math.cos(a) * d, z + math.sin(a) * d, t) for a, d, t in zip(q.uniform(0, math.tau, 9), q.uniform(1.0, 1.9, 9) * r, q.uniform(.05, .17, 9))]:
        for k in range(n): cara([(cx, y, cz), borde(cx, cz, t, k), borde(cx, cz, t, k + 1)], 'sangre')
def palmera(x, z, alto=6., cual=1):
    tubo((x, 0, z), (x + azar(-.2, .2), alto, z), .3 if cual else .22, .2 if cual else .15, 'palo', 8); redondo(x, z, .34); en('techos'); n = 18 if cual else 14
    for i in range(n):
        a = i / n * math.tau + azar(-.1, .1); L = azar(1.9, 2.5) if cual else azar(1.2, 1.6); sube = azar(.2, 1.) ; p = [np.array((x + math.cos(a) * L * t, alto + sube * 1.5 * t - 2.1 * t * t * (1.2 - sube * .4), z + math.sin(a) * L * t)) for t in (0, .35, .7, 1.)]; s = np.array((-math.sin(a), 0, math.cos(a)))
        for j in range(3): w0, w1 = (.1, .3, .26, .03)[j], (.1, .3, .26, .03)[j + 1]; k = ('verde', 'verdem', 'verde')[(i + j) % 3]; q = [p[j] + s * w0, p[j + 1] + s * w1, p[j + 1] - s * w1, p[j] - s * w0]; cara(q, k)
    en('fijo')

# ---------- la plazoleta Pellegrini ----------
PLZ = [(-193.4, 35.4), (-195.4, 48.), (-142., 60.), (-136.6, 33.)]
def balaustrada(a, b, abre=()):
    """La baranda blanca. abre: tramos sin nada (distancia desde a, ancho)."""
    a, b = np.array(a), np.array(b); L = np.linalg.norm(b - a); d = (b - a) / L; g = -math.degrees(math.atan2(d[1], d[0])); t = 0.; tramos = []
    for c, w in sorted(abre): tramos.append((t, c - w / 2)); t = c + w / 2
    tramos.append((t, L))
    for t0, t1 in tramos:
        if t1 - t0 < .4: continue
        m = a + d * (t0 + t1) / 2; l = t1 - t0
        with con(m[0], m[1], g):
            caja(0, 0, 0, l, .2, .34, 'marmol'); caja(0, .82, 0, l, .13, .32, 'marmol'); choca(0, 0, l, .34, alto=.95); [tubo((-l / 2 + .2 + i * .3, .2, 0), (-l / 2 + .2 + i * .3, .82, 0), .085, .06, 'marmol', 4, tapas=False) for i in range(int((l - .3) / .3) + 1)]; n = max(1, round(l / 4.2))
            for i in range(n + 1): caja(-l / 2 + i * l / n, 0, 0, .42, 1.06, .42, 'marmol'); caja(-l / 2 + i * l / n, 1.06, 0, .5, .08, .5, 'marmolo')
def macetero(x, z, r=.75, palma=True): tubo((x, 0, z), (x, .55, z), r * .8, r, 'marmol', 12, 'marron'); redondo(x, z, r, .7); palma and palmera(x, z, azar(4.4, 6.6), 1)
def plazoleta():
    en('fijo'); _y[0] = 0.; a, b, c, d = PLZ; balaustrada(a, b, [(6.4, 3.4)]); balaustrada(b, c, []); balaustrada(c, d, [(14., 4.6)]); balaustrada(d, a, [(3.4, 5.2), (28., 3.4), (47.2, 5.)])
    en('escombro')
    for t in (45.4, 46.1, 47.4, 48.3): q = np.array(d) + (np.array(a) - np.array(d)) / np.linalg.norm(np.array(a) - np.array(d)) * t; caja(q[0] + azar(-.4, .9), 0, q[1] + azar(.6, 2.2), azar(.4, 1.1), .3, .3, 'marmol', giro=azar(0, 90), incl=azar(-12, 12)) # lo que rompió la camioneta
    en('baranda'); q = [np.array(d) + (np.array(a) - np.array(d)) / np.linalg.norm(np.array(a) - np.array(d)) * t for t in (44.7, 49.7)]; balaustrada(tuple(q[0]), tuple(q[1])); del CHOCA[-1]; en('fijo') # y cómo estaba antes
    # la pérgola: columnas de hierro verde en redondo, con la enredadera florecida arriba
    x, z, r = LUGAR['glorieta'] = (-171.5, 43.4, 4.7); n = 14
    for i in range(n):
        t = (i + .5) / n * math.tau; p = lambda q, y, u=t: (x + math.cos(u) * q, y, z + math.sin(u) * q * .82)
        for q in (r, r - 1.7): tubo(p(q, 0), p(q, 2.75), .055, .05, 'hierro', 6); caja(*p(q, 0), .24, .16, .24, 'marmolo'); (q == r) and redondo(p(q, 0)[0], p(q, 0)[2], .12)
        en('techos'); u = t + math.tau / n; [tubo(p(q, 2.78), p(q, 2.78, u), .05, .05, 'hierro', 4) for q in (r, r - 1.7)]; [tubo(p(r + .3, 2.86, t + k * math.tau / n / 3), p(r - 2.1, 2.86, t + k * math.tau / n / 3), .035, .035, 'hierroc', 4) for k in range(3)]; en('fijo')
        for _ in range(17): u, q = t + azar(-.24, .24), azar(r - 2., r + .35); FLORES.append([round(v, 2) for v in p(q, 2.95 + azar(-.1, .3), u)] + [int(R.integers(0, 4))])
        i % 3 == 0 and [FLORES.append([round(v, 2) for v in p(r + azar(-.15, .15), azar(.5, 2.6), t + azar(-.03, .03))] + [int(R.integers(0, 4))]) for _ in range(9)]
    banco(x - 1.4, z - 1.8, 20); banco(x + 1.6, z + 1.7, 200)
    # la fuente: baja, de mármol, en cruz de lóbulos
    x, z = -156.5, 45.; LUGAR['fuente'] = [x, .2, z]
    for k, (h0, h1, e, m) in enumerate(((0, .42, 1., 'marmolt'),)):
        for s, t in ((1, 0), (-1, 0), (0, 1), (0, -1)): tubo((x + s * 1.35, h0, z + t * 1.35), (x + s * 1.35, h1, z + t * 1.35), 1.3, 1.3, 'marmol', 14, 'marmolo'); tubo((x + s * 1.35, h1, z + t * 1.35), (x + s * 1.35, h1 + .01, z + t * 1.35), 1.08, 1.08, 'azul', 14); redondo(x + s * 1.35, z + t * 1.35, 1.32, .6)
        caja(x, .3, z, 2.5, .135, 2.5, 'azul'); choca(x, z, 2.6, 2.6, alto=.6)
    tubo((x, 0, z), (x, .95, z), .3, .2, 'marmol', 9); tubo((x, .95, z), (x, 1.08, z), .5, .75, 'marmol', 12, 'azul'); tubo((x, 1.08, z), (x, 1.5, z), .1, .07, 'marmol', 7)
    # la feria de antigüedades: las mesas con mantel blanco, como quedaron
    for i, (x, z, g, volcada) in enumerate(((-148.6, 38.6, 6, 0), (-145.4, 38.2, -4, 0), (-150.2, 52.2, 14, 0), (-146.6, 53.2, 10, 1), (-163.4, 50.8, 12, 0), (-179.6, 48.6, 12, 1))):
        with con(x, z, g):
            if volcada: caja(0, 0, 0, 1.9, .8, .08, 'madera', incl=8); caja(.3, 0, .7, 1.6, .03, 1.3, 'tela', giro=20)
            else: caja(0, .1, 0, 1.9, .66, .85, 'tela', tapa='blanco'); [f() for f in (lambda: caja(-.6, .76, 0, .3, .34, .16, 'marron'), lambda: tubo((-.1, .76, .1), (-.1, 1.05, .1), .07, .04, 'celeste', 7), lambda: caja(.35, .76, -.05, .34, .2, .26, 'cueror'), lambda: tubo((.72, .76, .1), (.72, .8, .1), .14, .14, 'amarillo', 8))]
            choca(0, 0, 1.9, .9, alto=.8)
    for x, z in ((-147.4, 40.4), (-161.6, 52.2), (-149.6, 50.6)): silla(x, z, azar(0, 360))
    for x, z in ((-187.6, 46.2), (-181.6, 38.6), (-164.4, 38.6), (-148.6, 45.4), (-141.6, 53.6)): macetero(x, z)
    for x, z, al in ((-190.6, 40.4, 8.), (-140.6, 37.6, 8.6), (-153., 55., 7.6)): palmera(x, z, al, 0)
    for x, z, p in ((-184., 44.4, 1), (-163.6, 45.8, 1), (-150.6, 42., 1), (-141.8, 45.8, 1), (-159.4, 52., 0), (-176.6, 51., 1)): farolito(x, z, bool(p), 'titila' if x == -141.8 else 'fija')
    for x, z, g in ((-160.6, 40., 0), (-152.6, 48.6, 190), (-168.6, 50.4, 192), (-187., 42.4, 100), (-144.6, 49.4, 100)): banco(x, z, g)
    for x, z, r in ((-180.9, 42.1, 2.3), (-190.2, 45.6, 2.), (-168., 53., 2.2), (-146., 56., 2.1)): arbol(x, z, r)
    LUGAR['camioneta'] = [-182.6, 38.7, -64]
    for s in (0, 1): p = (-140.2 + s * 3.2, 0, 33.3); tubo(p, (p[0], .8, p[2]), .05, .05, 'hierro', 6) # la cadena de la entrada, caída
    [caja(-140. + i * .17, .02, 33.6 + .1 * math.sin(i * .9), .12, .05, .07, 'hierro') for i in range(14)]
    for x0, x1, z0, z1, al, m in ((-198, -190, 62, 72, 3.2, 'rev_celeste'), (-189.6, -181, 62.4, 72, 3.6, 'rev_rojo'), (-180.6, -170, 63, 72, 3.1, 'rev_ocre'), (-169.6, -160, 64, 72, 3.7, 'rev_celeste'), (-159.6, -150, 65, 72, 3.2, 'rev_rojo'), (-149.6, -140, 66, 72, 3.4, 'rev_verde')): esquina_sur((x0, z0, x1, z1), al, m, elige(['membrana', 'chapa']))

# ---------- el hospital, de las cinco fotos de Cris y el contorno del mapa: la entrada está a 160 metros de Salta, no en los consultorios ----------
CX = 294.5; RAMPA = (4.5, -17., -50., -62.6, 3.); PB = 4.2; PISO_H = 3.5 # la rampa: medio ancho, dónde empieza, dónde llega arriba, la puerta, cuánto sube
FUENTE = (337., -34., 7.); HELI = (262., -31., 21., 17.)
AUTOS_H = Polygon([(236, -73), (360, -73), (360, -57.6), (236, -57.6)]) # por donde pasan los autos, pegado al edificio y por abajo de la rampa
JARDIN = Polygon([(222.4, -57.6), (366, -57.6), (366, -15.4), (346, -11.4), (318, -10.2), (284, -12.2), (245, -13.8), (222.4, -14.4)])
def senda(P, w): return LineString(P).buffer(w / 2, join_style='round', cap_style='flat')
SENDEROS = [box(CX - 11, -18.5, CX + 11, -10), senda([(305.4, -14), (305.4, -46), (303, -50), (300, -50)], 2.4), senda([(305.4, -42), (314, -44), (322, -43), (331.5, -39)], 2.2), senda([(334, -29), (324, -19.6), (314, -16.4), (304, -15.6)], 2.4), senda([(341, -31), (352, -24), (366, -21)], 2.4), Point(FUENTE[:2]).buffer(FUENTE[2] + 2.3),
    box(HELI[0] - HELI[2] / 2 - 1.2, HELI[1] - HELI[3] / 2 - 1.2, HELI[0] + HELI[2] / 2 + 1.2, HELI[1] + HELI[3] / 2 + 1.2), senda([(272, -25), (282, -21), (288, -15)], 3.), senda([(247, -57), (247, -44), (253, -38)], 2.2), senda([(222.4, -34), (252, -33)], 2.2), senda([(236, -56.6), (286, -56.6)], 2.), senda([(301, -56.6), (354, -56.6)], 2.)]
def alto_rampa(z): w, z0, z1, _, h = RAMPA; return h * float(np.clip((z - z0) / (z1 - z0), 0, 1))
ESC = (CX + 4.85, CX + 7.4, -57.2, -54.6, -47.) # la escalera del costado: x, x, dónde empieza el descanso, dónde empieza a bajar, el pie
def sube_rampa(P):
    """La altura de la rampa y de la escalera, para los pies."""
    P = P.copy(); j = lambda z: int((z - Z0) * PM); i = lambda x: int((x - X0) * PM)
    for k in range(j(-63.4), j(RAMPA[1]) + 1): z = Z0 + (k + .5) / PM; P[k, i(CX - 4.7):i(CX + 4.7)] = round((1 + VEREDA + alto_rampa(z)) * 50)
    for k in range(j(ESC[2]), j(ESC[4]) + 1): z = Z0 + (k + .5) / PM; P[k, i(CX + 4.4):i(ESC[1])] = round((1 + VEREDA + 3. * float(np.clip((ESC[4] - z) / (ESC[4] - ESC[3]), 0, 1))) * 50) if z > ESC[3] else round((1 + VEREDA + 3.) * 50)
    for k in range(j(ESC[3]), j(ESC[4]) + 1): P[k, i(CX - 4.7):i(CX + 4.6)] = round((1 + VEREDA + alto_rampa(Z0 + (k + .5) / PM)) * 50)
    return P
def quad(P, mat, hacia, uv=None, u=None):
    """Una cara, dada vuelta si hace falta para que mire hacia ese lado."""
    P = [np.array(p, float) for p in P]
    if np.dot(np.cross(P[1] - P[0], P[2] - P[0]), hacia) < 0: P = P[::-1]; uv = uv and uv[::-1]
    cara(P, mat, uv, u)
def muro(a, b, ha, hb, base=0., alto=.95, g=.36, m='trave'):
    """Un parapeto de travertino que puede subir en rampa: de a a b, con el piso a esas alturas."""
    a, b = np.array(a, float), np.array(b, float); d = (b - a) / np.linalg.norm(b - a); n = np.array((-d[1], d[0])) * g / 2; y = VEREDA; Q = lambda p, h: (p[0], y + h, p[1])
    for s in (-1, 1): quad([Q(a + n * s, base), Q(b + n * s, base), Q(b + n * s, hb + alto), Q(a + n * s, ha + alto)], m, (n[0] * s, 0, n[1] * s), u=(d[0], 0, d[1]))
    quad([Q(a - n, ha + alto), Q(b - n, hb + alto), Q(b + n, hb + alto), Q(a + n, ha + alto)], 'marmolo', (0, 1, 0)); [quad([Q(p - n, base), Q(p + n, base), Q(p + n, h + alto), Q(p - n, h + alto)], m, (d[0] * s, 0, d[1] * s)) for p, h, s in ((a, ha, -1), (b, hb, 1))]
    c = (a + b) / 2; choca(c[0], c[1], np.linalg.norm(b - a), g, -math.degrees(math.atan2(d[1], d[0])), alto=1.)
LETRAS = {k: v.split() for k, v in {'H': '1001 1001 1111 1001 1001 1001', 'O': '0110 1001 1001 1001 1001 0110', 'S': '0111 1000 0110 0001 0001 1110', 'P': '1110 1001 1001 1110 1000 1000', 'I': '1 1 1 1 1 1', 'T': '111 010 010 010 010 010', 'A': '0110 1001 1001 1111 1001 1001', 'L': '100 100 100 100 100 111', 'C': '0111 1000 1000 1000 1000 0111', 'E': '111 100 110 100 100 111', 'N': '1001 1101 1101 1011 1011 1001', 'R': '1110 1001 1001 1110 1010 1001', ' ': '00 00 00 00 00 00'}.items()}
def letras(t, x, y, z, q, m='luzf'):
    """Letras sueltas, paradas, de cubitos: x es el medio."""
    x -= (sum(len(LETRAS[c][0]) + 1 for c in t) - 1) * q / 2
    for c in t:
        for j, f in enumerate(LETRAS[c]):
            i = 0
            while i < len(f):
                n = len(f[i:]) - len(f[i:].lstrip('1'))
                if n: caja(x + (i + n / 2) * q, y + (5 - j) * q, z, n * q, q, .14, m, lados='tfd')
                i += max(n, 1)
        x += (len(LETRAS[c][0]) + 1) * q
def cuerpo_h(x0, x1, z0, z1, y0, y1, m, techo='membranar', pretil=.55, ref=None):
    """Un cuerpo del edificio, con el borde del techo."""
    _y[0] = y0 if ref is None else ref; caja((x0 + x1) / 2, y0, (z0 + z1) / 2, x1 - x0, y1 - y0, z1 - z0, m, tapa=techo, lados='tfdib'); _y[0] = VEREDA
    if pretil: [caja(x, y1, z, w, pretil, f, 'hosliso', tapa='marmolo') for x, z, w, f in (((x0 + x1) / 2, z1 - .15, x1 - x0, .3), (x1 - .15, (z0 + z1) / 2, .3, z1 - z0), (x0 + .15, (z0 + z1) / 2, .3, z1 - z0))]
def hospital_():
    """La torre: el cuerpo del medio con el marco azulado, los paños y las cuatro aletas que se abren sobre el alero; las dos torres curvas; las alas; las esquinas vidriadas."""
    en('hospital'); y = _y[0] = VEREDA; B_ = y + PB; r = np.random.default_rng(5); fondo = -86.
    prende_ = lambda x, yy, z, w=1.12, a=1.5: caja(x, yy, z, w, a, .06, 'luzc' if r.random() < .7 else 'luzf', lados='f')
    for s in (-1, 1):
        X = lambda a, b: tuple(sorted((CX + s * a, CX + s * b)))
        # el ala: planta baja de travertino, seis pisos de ventanas corridas y el último más atrás, con terraza
        x0, x1 = X(20., 51.); cuerpo_h(x0, x1, fondo, -67., y, B_ + 6 * PISO_H, 'hosala', ref=B_); caja((x0 + x1) / 2, y, -66.94, x1 - x0, PB, .12, 'trave', lados='tfd'); caja((x0 + x1) / 2, B_ - .12, -66.86, x1 - x0, .2, .3, 'marmolo')
        [caja(x0 + 2 + i * 3., y + 1.6, -66.86, 1.5, 1.2, .06, 'oscuro', lados='f') for i in range(int((x1 - x0) / 3.)) if r.random() < .8]
        a0, a1 = X(20., 46.); cuerpo_h(a0, a1, -83., -70.4, B_ + 6 * PISO_H, B_ + 7 * PISO_H, 'hosala', ref=B_ + 6 * PISO_H)
        for _ in range(5): k = math.ceil(x0 / 1.5) + int(r.integers(int((x1 - x0) / 1.5) - 1)); prende_(k * 1.5 + .61, B_ + PISO_H * int(r.integers(6)) + 1.08, -66.99)
        # la entrada de la punta, con su alero oscuro
        c = CX + s * 47; caja(c, y + 3.3, -65.4, 5.6, .3, 3.2, 'hosmar', tapa='membrana'); caja(c, y, -66.82, 3.4, 2.7, .06, 'vidriera', lados='f'); [caja(c - 2.1 + i * 1.4, y + 2.8, -66., .16, .5, 1.8, 'blanco') for i in range(4)]
        # la esquina vidriada, de arriba abajo
        x0, x1 = X(51., 56.4); cuerpo_h(x0, x1, fondo, -65.2, y, B_ + 6 * PISO_H + 1.5, 'hosliso'); g = x1 - 1.7 if s > 0 else x0 + 1.7; _y[0] = y; caja(g, B_ - .6, -65.16, 3., 6 * PISO_H, .1, 'hosvid', lados='tfd'); caja((x0 + x1) / 2, y, -65.1, x1 - x0 + .1, PB - .7, .16, 'trave', lados='tfd'); caja(CX + s * 53.6, B_ + 6 * PISO_H + 1.5, -71, 3.4, 2.6, 4., 'hosliso', tapa='membrana')
        if s > 0:
            caja(x1 + .02, B_ - .6, -66.9, .1, 6 * PISO_H, 3.2, 'hosvid', lados='tdf'); _y[0] = B_; quad([(x1 + .06, B_, -84), (x1 + .06, B_, -70), (x1 + .06, B_ + 6 * PISO_H, -70), (x1 + .06, B_ + 6 * PISO_H, -84)], 'hostor', (1, 0, 0), u=(0, 0, -1)); _y[0] = y
        # la torre curva: un pedazo derecho contra el cuerpo del medio y la esquina redonda
        H, RA, zt = B_ + 7 * PISO_H, 4.6, -63.4; w = 26 / 273; arco = [(CX + s * 11.5, zt), (CX + s * 15.6, zt)] + [(CX + s * (15.6 + math.sin(t) * RA), zt - RA + math.cos(t) * RA) for t in np.linspace(0, math.pi / 2, 9)[1:]]; l = 0.
        for (xa, za), (xb, zb) in zip(arco, arco[1:]):
            d = math.hypot(xb - xa, zb - za); n = (s * (za - zb) if xb != xa else s, 0, abs(xb - xa)); u0, u1 = l * w, (l + d) * w; l += d
            for ya, yb, m, k in ((y, B_, 'trave', 26 / 104), (B_, H, 'hostor', w)): quad([(xa, ya, za), (xb, ya, zb), (xb, yb, zb), (xa, yb, za)], m, n, [(u0 / w * k, 0), (u1 / w * k, 0), (u1 / w * k, (yb - ya) * k), (u0 / w * k, (yb - ya) * k)])
            quad([(xa, H, za), (xb, H, zb), (xb, H + .55, zb), (xa, H + .55, za)], 'hosliso', n); quad([(xa, H + .55, za), (xb, H + .55, zb), (xb + (CX - xb) * .02, H + .55, zb - .3), (xa + (CX - xa) * .02, H + .55, za - .3)], 'marmolo', (0, 1, 0))
        quad([(p[0], H, p[1]) for p in arco] + [(arco[-1][0], H, -80.), (arco[0][0], H, -80.)], 'membranar', (0, 1, 0), u=(1, 0, 0)); cuerpo_h(*X(11.5, 20.2), fondo, -68., B_ + 5 * PISO_H, H, 'hosliso', pretil=0)
        for _ in range(2): prende_(CX + s * 12.85, B_ + PISO_H * int(r.integers(7)) + 1.08, zt + .03, 1.46)
        choca(CX + s * 36, -77., 42, 21.); choca(CX + s * 15.8, -74.8, 9., 22.8)
    # el cuerpo del medio
    HC, z = y + 31.2, -61.; cuerpo_h(CX - 11.5, CX + 11.5, fondo, z - .9, y, HC, 'hosmar', pretil=0); abajo = y + 8.2
    for s in (-1, 1): caja(CX + s * 10., y + 7., z - .45, 3., HC - y - 7., .9, 'hosmar', tapa='marmolo'); caja(CX + s * 11.4, y + 7, (z + fondo) / 2, .3, HC - y - 6.5, z - fondo, 'hosmar', tapa='marmolo')
    caja(CX, HC - 1.9, z - .45, 17., 1.9, .9, 'hosmar', tapa='marmolo'); caja(CX, HC, z - .6, 23., .5, .6, 'hosmar', tapa='marmolo'); quad([(CX - 8.5, abajo, z - .86), (CX + 8.5, abajo, z - .86), (CX + 8.5, HC - 1.9, z - .86), (CX - 8.5, HC - 1.9, z - .86)], 'hospano', (0, 0, 1), [(0, 0), (1, 0), (1, 1), (0, 1)])
    for i, p in ((1, 1), (3, 2), (7, 11), (8, 2)): prende_(CX - 8.5 + ((4, 94, 182, 270, 360)[i // 2] + i % 2 * 39 + 17) / 26, HC - 1.9 - (p * 42 + 38) / 26 * 1., z - .82, 1.2, 1.2) if p != 1 else None
    for i in range(4): # las aletas blancas, que abajo se curvan hacia afuera
        x = CX - 5.1 + i * 3.4; F = [(HC + .7, .5), (y + 12.4, .5), (y + 10.6, .8), (y + 9.4, 1.5), (y + 8.5, 2.6), (y + 7.9, 4.3)]; en('hospital')
        for k, ((ya, fa), (yb, fb)) in enumerate(zip(F, F[1:])):
            en('hospital' if k == 0 else 'techos'); q = .32; quad([(x - q, yb, z + fb), (x + q, yb, z + fb), (x + q, ya, z + fa), (x - q, ya, z + fa)], 'blanco', (0, .3, 1)); [quad([(x + s * q, ya, z - .9), (x + s * q, yb, z - .9), (x + s * q, yb, z + fb), (x + s * q, ya, z + fa)], 'tela', (s, 0, 0)) for s in (-1, 1)]
        en('hospital'); caja(x, HC + .6, z - .6, .64, .1, 2.2, 'blanco')
    # arriba: la sala de máquinas con sus rejillas, los tanques, la antena roja y blanca
    cuerpo_h(CX - 9.6, CX + 8., -78., -66., HC, HC + 3.8, 'hosliso', 'membrana', .3); [caja(CX - 7. + i * 5., HC + 1.2 + j * .5, -65.96, 3.6, .22, .08, 'oscuro', lados='f') for i in range(3) for j in range(4)]; [tubo((CX + a, HC + 4.1, -72), (CX + a, HC + 6.1, -72), 1., 1., 'tanque', 10, 'tanqueo') for a in (4.4, 1.8)]
    base = np.array((CX - 5.6, HC + 3.8, -73.)); P_ = lambda k, h: base + np.array((math.cos(k * math.tau / 3) * (.9 - h * .055), h, math.sin(k * math.tau / 3) * (.9 - h * .055)))
    for h in range(0, 12, 2): k_ = ('rojo', 'blanco')[h // 2 % 2]; [(tubo(P_(k, h), P_(k, h + 2), .07, .07, k_, 4, tapas=False), tubo(P_(k, h), P_(k + 1, h + 2), .04, .04, k_, 4, tapas=False)) for k in range(3)]
    caja(base[0], HC + 15.9, base[2], .3, .3, .3, 'luzr'); luz(base[0], HC + 16.2, base[2], 'ff4a3c', 1., 5., 'titila', 1.2)
    for s in (-1, 1):
        for _ in range(7): caja(CX + s * float(r.uniform(23, 44)), B_ + 7 * PISO_H, float(r.uniform(-81, -73)), 1.2, .8, .9, elige(['telao', 'tanqueo', 'cemento']))
    # la entrada: el alero finito con las letras paradas, las dos vueltas de travertino con sus ventanas y la puerta
    h = y + RAMPA[4]; za = -55.8; choca(CX, -74.4, 23.4, 23.)
    for s in (-1, 1):
        caja(CX + s * 9.6, y, -62.4, 4., 7., 2.8, 'trave'); tubo((CX + s * 7.6, y, -63.2), (CX + s * 7.6, y + 7., -63.2), 2.2, 2.2, 'trave', 20); [tubo((CX + s * 7.6, h + a, -63.2), (CX + s * 7.6, h + a + .75, -63.2), 2.23, 2.23, 'noche', 20) for a in (1., 2.2)]; [caja(CX + s * 9.7, h + a, -60.98, 3., .75, .04, 'noche', lados='f') for a in (1., 2.2)]; redondo(CX + s * 7.6, -63.2, 2.25); choca(CX + s * 9.6, -62.4, 4., 2.8)
        caja(CX + s * 10.6, h + 1.9, -60.9, .24, .5, .24, 'luzc'); tubo((CX + s * 10.3, y + 7.4, za + .4), (CX + s * 11.8, y + 10.6, za + 1.3), .05, .04, 'cromo', 5)
        for i, k_ in enumerate(('celeste', 'blanco', 'celeste')): a, b = (np.array((CX + s * (10.3 + 1.5 * t), y + 7.4 + 3.2 * t, za + .4 + .9 * t)) for t in (.98 - i * .19, .79 - i * .19)); quad([a, b, b + (.3, -1.5, .3), a + (.3, -1.5, .3)], k_, (0, 0, 1))
    caja(CX, h, -62.9, 11.4, 3.5, .1, 'luzc', lados='f'); [caja(CX - 5.6 + i * 1.4, h, -62.8, .12, 3.5, .16, 'marron' if 2 < i < 6 else 'fierroc') for i in range(9)]; caja(CX, h + 2.35, -62.8, 11.4, .12, .18, 'fierroc'); [caja(CX + s * 4.3, h, -62.75, 2.4, 2.35, .14, 'marmol') for s in (-1, 1)]; [caja(CX + s * 4.3 - .9 + i * .36, h + .2 + j * .36, -62.66, .2, .2, .02, 'oscuro', lados='f') for s in (-1, 1) for i in range(6) for j in range(6)]
    en('techos'); caja(CX, y + 7., (za - 61) / 2, 21.6, .42, 61 + za, 'hosmar', tapa='membrana'); caja(CX, y + 7.42, za + .06, 21.6, .1, .14, 'marmolo'); [caja(CX + s * 5.4, y + 6.94, -58.4, 5., .06, .3, 'luzf', lados='fdip') for s in (-1, 1)]
    letras('HOSPITAL CENTRAL', CX, y + 7.7, za - .15, .19); caja(CX, y + 7.56, za - .15, 13.6, .08, .1, 'fierro'); en('hospital')
    luz(CX, h + 2.8, -58.6, 'ffe6bc', 2.4, 11., 'fija', .25); luz(CX, y + 11., za + 5., 'dce8ff', 1.1, 13., 'fija', .0); [luz(CX + s * 10.4, h + 2.4, -59.6, 'ffc070', 1.2, 6., 'fija', .8) for s in (-1, 1)]; LUGAR['puerta_hospital'] = [CX, h, -61.4]
    # la rampa ancha, de adoquines, con sus muros; por abajo pasan los autos
    w, z0, z1, z2, a = RAMPA; quad([(CX - w, y + .01, z0), (CX + w, y + .01, z0), (CX + w, h, z1), (CX - w, h, z1)], 'adoq', (0, 1, 0), u=(1, 0, 0)); quad([(CX - w, h, z1), (CX + w, h, z1), (CX + w, h, z2 - .4), (CX - w, h, z2 - .4)], 'adoq', (0, 1, 0), u=(1, 0, 0))
    for s in (-1, 1):
        x = CX + s * (w + .18); muro((x, z0 - .2), (x, z1), 0, a); caja(x, y, z0 + .1, .7, 1.25, .7, 'trave', tapa='marmolo')
        if s < 0: muro((x, z1), (x, -61.2), a, a)
        else: muro((x, z1), (x, ESC[3]), a, a); muro((x, ESC[2]), (x, -61.2), a, a)
        for k in (0, 1, 2): zz = -22. - k * 11; caja(x, y + alto_rampa(zz) + .95, zz, .26, .4, .26, 'luzc'); luz(x, y + alto_rampa(zz) + 1.7, zz, 'ffc070', 1.5, 7.5, 'titila' if (s, k) == (-1, 1) else 'fija', .8)
    xo = CX + w + .4; quad([(xo, y, -61), (xo, y, -57.6), (xo, y + 2.5, -57.6), (xo, y + 2.5, -61)], 'negro', (1, 0, 0)); caja(xo, y, -57.5, .16, 2.7, .4, 'trave'); caja(xo, y + 2.5, -59.3, .16, .3, 3.6, 'marmolo') # el paso de los autos
    for i, zz in enumerate((-45.4, -42.6, -39.8)): al = alto_rampa(zz + 1.2) - .35; caja(xo + .0, y + .1, zz, .1, al, 2.3, 'vidriera', lados='tdf'); caja(xo + .04, y + .1 + al, zz, .2, .1, 2.5, 'fierroc') # los locales de abajo
    # la escalera del costado
    x0, x1, e0, e1, e2 = ESC; xm = (x0 + x1) / 2; caja(xm - .1, y, (e0 + e1) / 2, x1 - x0 + .4, 3., e1 - e0, 'trave', tapa='losa'); n = 17
    for i in range(n): f = (e2 - e1) / n; caja(xm, y, e1 + (i + .5) * f, x1 - x0, 3. * (1 - (i + 1) / (n + 1)), f, 'trave', tapa='marmolo', lados='tfd')
    muro((x1 + .18, e0 - .1), (x1 + .18, e1), 3., 3.); muro((x1 + .18, e1), (x1 + .18, e2), 3., 0.); muro((x0 - .2, e0 - .1), (x1 + .3, e0 - .1), 3., 3.)
def consultorios():
    """Los consultorios externos, que están antes: tres pisos grises, el frente de vidrio y el alero que llega a la vereda. Contorno del mapa."""
    en('hospital'); y = _y[0] = VEREDA
    for x0, x1, z0, z1, al in ((151.5, 209.5, -74, -36, 10.8), (209.5, 218.5, -50.3, -36.5, 7.4), (209.5, 239, -88, -73, 7.4), (350.8, 384, -84, -68, 6.4)): cuerpo_h(x0, x1, z0, z1, y, y + al, 'hosmar' if al > 10 else 'hosliso', 'membrana'); choca((x0 + x1) / 2, (z0 + z1) / 2, x1 - x0, z1 - z0)
    for p in range(2):
        for i in range(12): x = 154 + i * 3.; ventana(x, y + 4.6 + p * 3.1, 1.9, 1.2, R.random() < .08, 'fierroc', z=-36.)
    for i in range(8): caja(155 + i * 4.4, y + .9, -35.94, 3., 1.5, .08, 'vidriera', lados='f')
    caja(197.4, y + .3, -35.9, 14., 8.6, .14, 'hosvid', lados='tfd')
    with con(197.4, -35.8): cartel('CONSULTORIOS', 0, y + 9.2, 11., 1.05, '4a5468', 'e8ecf0', 24, sucio=.05)
    x0, x1, z0 = 201.6, 215.4, -22.4; en('techos'); caja((x0 + x1) / 2, y + 3.7, (z0 - 36.4) / 2, x1 - x0, .5, 14., 'rev_gris', tapa='membrana'); en('hospital'); [tubo((x, y, z), (x, y + 3.7, z), .26, .26, 'marmol', 10) or redondo(x, z, .3) for x in (x0 + 1, 208.5, x1 - 1) for z in (z0 - .6, z0 - 7)]; luz(208.5, y + 3., z0 - 5, 'e8f0ff', 1.6, 9., 'titila', .7)
    for x, z, r in ((160, -26, 2.6), (170, -30, 2.4), (182, -25, 2.6), (191, -29, 2.3), (156, -33, 2.), (196, -20.6, 1.9)): arbol(x, z, r)
    palmera(178, -20.5, 7., 0); palmera(166, -21, 6.4, 0)
    for x, z in ((172, -19.6), (188, -19.)): farolito(x, z, x != 188)
    for x, z, g in ((164, -23, 0), (186, -21.6, 0)): banco(x, z, g)
def jardin():
    """Lo que hay entre la reja y el edificio: el helipuerto con su cruz, la fuente redonda, los senderos, el busto, los árboles de las fotos."""
    en('fijo'); y = _y[0] = VEREDA; hx_, hz, w, f = HELI; caja(hx_, y, hz, w + .5, .1, f + .5, 'marmolo', lados='tfd'); quad([(hx_ - w / 2, y + .12, hz + f / 2), (hx_ + w / 2, y + .12, hz + f / 2), (hx_ + w / 2, y + .12, hz - f / 2), (hx_ - w / 2, y + .12, hz - f / 2)], 'helip', (0, 1, 0), [(0, 0), (1, 0), (1, 1), (0, 1)])
    for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1)): caja(hx_ + a * w / 2, y + .1, hz + b * f / 2, .24, .22, .24, 'luzr'); a == b and luz(hx_ + a * w / 2, y + .6, hz + b * f / 2, 'ff5a48', .9, 4.5, 'titila', .7)
    x, z, r = FUENTE; O = [(math.cos(-i / 28 * math.tau), math.sin(-i / 28 * math.tau)) for i in range(28)]; cara([(x + a * r, y + .16, z + b * r) for a, b in O], 'vidrio'); redondo(x, z, r + .3, alto=.6)
    for (a, b), (c, d) in zip(O, O[1:] + O[:1]): q = lambda k, h: ((x + a * k, y + h, z + b * k), (x + c * k, y + h, z + d * k)); (p0, p1), (p2, p3) = q(r + .5, 0), q(r + .5, .5); quad([p0, p1, p3, p2], 'travertino', (a, 0, b)); (p4, p5), (p6, p7) = q(r, .5), q(r, .1); quad([p2, p3, p5, p4], 'marmolo', (0, 1, 0)); quad([p4, p5, p7, p6], 'cementoo', (-a, 0, -b))
    tubo((x, y, z), (x, y + .55, z), 1.9, 1.7, 'travertino', 14, 'cementoo'); tubo((x, y + .55, z), (x, y + 1.2, z), .3, .2, 'cemento', 8)
    # los muros bajos que acompañan la bajada de autos, y se abren en las puntas
    for s, P in ((1, [(303., -55.4), (334., -55.4), (342, -53.4), (348, -49.4)]), (-1, [(289.8, -55.4), (256, -55.4), (249.4, -53.4)])): [muro(a, b, 0, 0, alto=.8) for a, b in zip(P, P[1:])]
    caja(CX + 16, y, -45., .8, 1.5, .8, 'hierro'); bola((CX + 16, y + 2.05, -45), (.24, .34, .26), 'marmol', 7, 10); caja(CX + 16, y + 1.5, -45, .62, .3, .4, 'marmol'); choca(CX + 16, -45, .8, .8) # el busto
    with con(CX + 14.5, -19.4): caja(0, y, 0, 2.6, 2.5, 2.2, 'rev_blanco', tapa='membrana'); caja(0, y + 1., 1.12, 2., 1.1, .04, 'luzc', lados='f'); caja(1.32, y + 1., 0, .04, 1.1, 1.6, 'vidriera', lados='d'); caja(0, y + 2.5, 0, 2.9, .3, 2.5, 'celeste'); choca(0, 0, 2.6, 2.2); luz(0, y + 1.8, 2., 'ffc880', 1., 5.5, 'fija', .5) # la casilla
    for x, z, r in ((279., -46., 3.3), (285., -49.4, 2.7), (240., -47., 2.6), (232., -26., 2.5), (244., -20.4, 2.), (278., -34., 1.8), (314., -50., 3.), (324., -28., 2.2), (351., -44., 3.2), (349., -32., 2.3), (359., -36., 2.8), (340., -17.4, 2.2), (326., -52., 2.), (358., -52., 2.6)): arbol(x, z, r)
    palmera(354., -27, 7.4, 0); palmera(229, -44, 7., 0)
    for x, z, k in ((283.6, -26., 1), (303.4, -30., 1), (304., -44.6, 1), (321., -38.6, 1), (345.6, -22.6, 0), (250., -43., 1), (274.6, -20.6, 0), (320, -53.8, 1), (270, -53.8, 1)): farolito(x, z, k)
    for x, z, g in ((307.6, -34., 90), (326., -44.6, 0), (337., -22.4, 0), (276.4, -27., 90)): banco(x, z, g)
    auto('furgon', 311., -61.4, 4, y); caja(311.6, y + 2.0, -61.4, .3, .14, 1.2, 'luzr', 4); auto('fitito', 333., -60.6, 176, y); auto('corola', 262., -61., 8, y)
def reja(a, b, pilar=3.4):
    """El murete, los pilares de cemento y los barrotes, como en la foto."""
    a, b = np.array(a), np.array(b); L = np.linalg.norm(b - a); n = max(1, round(L / pilar)); g = -math.degrees(math.atan2(b[1] - a[1], b[0] - a[0])); m = (a + b) / 2
    with con(m[0], m[1], g):
        caja(0, 0, 0, L, .5, .3, 'rev_gris', tapa='cemento'); choca(0, 0, L, .4, alto=2.2); [caja(-L / 2 + i * L / n, 0, 0, .42, 2.3, .42, 'rev_gris', tapa='cemento') for i in range(n + 1)]; [caja(0, y, 0, L, .06, .05, 'hierro') for y in (.68, 1.92)]; [caja(-L / 2 + .12 + i * .2, .5, 0, .035, 1.66, .035, 'hierro', lados='fdt') for i in range(int(L / .2))]
def entrada():
    """El portón de la vereda: la losa larga de cemento, de puntas redondas y apenas curva, sobre columnas gordas, y las hojas de hierro."""
    x, z = A(CX - .6, 11.); LUGAR['porton'] = [x, z]; g = rumbo(CX); en('fijo'); _y[0] = VEREDA; y = VEREDA; L, F = 9.4, 2.1; comba = lambda a: 1.1 * (1 - (a / (L + F)) ** 2) - .6
    with con(x, z, g):
        [tubo((a, y, comba(a)), (a, y + 3.1, comba(a)), .46, .46, 'rev_gris', 12) or redondo(a, comba(a), .5) for a in (-8.6, -3.9, 3.9, 8.6)]; en('techos')
        O = [(a, comba(a) + F) for a in np.linspace(-L, L, 13)] + [(L + math.cos(t) * F, comba(L) + math.sin(t) * F) for t in np.linspace(math.pi / 2, -math.pi / 2, 9)[1:-1]] + [(a, comba(a) - F) for a in np.linspace(L, -L, 13)] + [(-L - math.cos(t) * F, comba(L) - math.sin(t) * F) for t in np.linspace(math.pi / 2, -math.pi / 2, 9)[1:-1]]
        N = len(O) // 2; top = lambda i, h: (O[i][0], y + h, O[i][1])
        for i in range(12): quad([top(i, 3.7), top(i + 1, 3.7), top(31 - i, 3.7), top(32 - i, 3.7)] if False else [(O[i][0], y + 3.7, O[i][1]), (O[i + 1][0], y + 3.7, O[i + 1][1]), (O[i + 1][0], y + 3.7, O[i + 1][1] - 2 * F), (O[i][0], y + 3.7, O[i][1] - 2 * F)], 'rev_gris', (0, 1, 0), u=(1, 0, 0))
        for s in (-1, 1): quad([(s * L, y + 3.7, comba(L) + F)] + [(s * (L + math.cos(t) * F), y + 3.7, comba(L) + math.sin(t) * F) for t in np.linspace(math.pi / 2, -math.pi / 2, 9)[1:-1]] + [(s * L, y + 3.7, comba(L) - F)], 'rev_gris', (0, 1, 0), u=(1, 0, 0))
        for i in range(len(O)): (a, b), (c, d) = O[i], O[(i + 1) % len(O)]; m = np.array(((a + c) / 2, (b + d) / 2)); quad([(a, y + 3.1, b), (c, y + 3.1, d), (c, y + 3.7, d), (a, y + 3.7, b)], 'cemento', (m[0] if abs(m[0]) > L else 0., 0, m[1] - comba(np.clip(m[0], -L, L))))
        [caja(a, y + 3.0, comba(a), 3., .1, .3, 'luzf') for a in (0., 6.4, -6.4)]; en('fijo'); [luz(a, y + 2.7, comba(a) + .9, 'dfe8ff', 1.6, 7.5, 'fija', .7) for a in (0., 6.4)]
        with con(-3.4, .5, 78): caja(1.4, y, 0, 2.8, .1, .06, 'hierro'); [caja(i * .2, y, 0, .04, 2.3, .04, 'hierro') for i in range(15)]; caja(1.4, y + 2.2, 0, 2.8, .08, .06, 'hierro'); choca(1.4, 0, 2.8, .2)
        choca(1.75, .4, 3.3, .2, alto=1.); en('hoja'); caja(1.75, y, .4, 3.3, .1, .06, 'hierro'); [caja(.1 + i * .2, y, .4, .04, 2.3, .04, 'hierro') for i in range(17)]; caja(1.75, y + 2.2, .4, 3.3, .08, .06, 'hierro'); en('fijo')
        with con(-13.4, .9): caja(0, y + 2.1, .1, 3.6, .1, .1, 'fierro'); [caja(s * 1.6, y, .1, .12, 3., .12, 'fierro') for s in (-1, 1)]; cartel('GUARDIA', 0, y + 2.2, 3.4, .8, 'b02820', 'ffffff', 18, True, sucio=.05); luz(0, y + 2.4, 1.6, 'ff5a48', 1.4, 6., 'fija', .8)
        with con(14., 5.): tubo((0, y, 0), (0, y + 2.4, 0), 1.3, 1.3, 'rev_blanco', 14, 'membrana'); tubo((0, y + 1., 0), (0, y + 2., 0), 1.33, 1.33, 'noche', 14, tapas=False); tubo((0, y + 2.4, 0), (0, y + 2.65, 0), 1.6, 1.6, 'marmolo', 14); redondo(0, 0, 1.4) # el kiosco redondo de la vereda
    def larga(P):
        with alza(): [reja(a, b, 3.4) for a, b in zip(P, P[1:])]
    larga([(150.4, -72), (150.4, A(141.5, 11.)[1] - .6), (200., A(200, 11.)[1]), (245., A(245, 11.)[1]), W2(x, z, g, -8.9, 0.)]); larga([W2(x, z, g, -8.3, 0.), W2(x, z, g, -4.3, .5)]); larga([W2(x, z, g, 4.3, .5), W2(x, z, g, 8.3, 0.)]); larga([W2(x, z, g, 8.9, 0.), (320., A(320, 11.)[1]), (345, A(345, 11.)[1]), (366, A(366, 11.)[1]), (366, -66.)]); larga([(222., A(222, 11.)[1]), (222., -72.6)])
def W2(x, z, g, a, b):
    with con(x, z, g): return W(a, b)
class alza:
    """Sube a la altura de la vereda lo que se arma con el piso en cero."""
    def __enter__(s): s.n = {k: len(v) for k, v in PIEZAS.items()}; s.l = len(LUCES)
    def __exit__(s, *_):
        for k, v in PIEZAS.items():
            for i in range(s.n.get(k, 0), len(v)): v[i] = ([p + np.array((0, VEREDA, 0)) for p in v[i][0]], v[i][1], v[i][2])
        for l in LUCES[s.l:]: l[1] = round(l[1] + VEREDA, 2)

# ---------- el suelo ----------
def suelos():
    """Asfalto, cordón, acequia con sus puentes, veredas y pasto: polígonos cortados de las calles del mapa."""
    global PISO
    cordon = calzada.buffer(.35, join_style='round').difference(calzada); ditch = calzada.buffer(1.2).difference(calzada.buffer(.35)); al = [eje.interpolate(s) for s in np.arange(8, eje.length, 1)]
    puentes = [Point(q).buffer(17.5 if q[0] < 100 else 19) for q in ESQUINAS] + [box(150, -30, 390, 30)] # frente al hospital va tapada
    for s in (-174., -150., -97.6, -74., -58., -40, -22., -3, 32., 44., 66., 82., 96., 110.): x, z = A(s); g = math.radians(rumbo(s)); d = np.array((math.cos(g), -math.sin(g))); n = np.array((-d[1], d[0])); puentes.append(Polygon([tuple(np.array((x, z)) + d * a + n * b) for a, b in ((-1.7, -12), (1.7, -12), (1.7, 12), (-1.7, 12))]))
    puentes = unary_union(puentes); acequia = ditch.difference(puentes).intersection(calzada.buffer(3)); vereda = MARCO.difference(calzada.buffer(.35)).difference(acequia); plz = Polygon(PLZ).buffer(.6); pasto_ = [Polygon(LUGAR['plaza']).buffer(-1.6), Polygon([(152, -36), (200, -36), (200, -17), (152, -20)]), JARDIN.difference(unary_union(SENDEROS + [AUTOS_H, box(CX - 7, -61, CX + 7, -11)]))]
    px = Polygon([(-191.6, 37.6), (-193., 46.4), (-184.6, 48.2), (-181., 46.6), (-180.6, 37.2)]).union(Polygon([(-164.6, 36.6), (-164.6, 41.4), (-150.4, 40.8), (-150.4, 36.)])).union(Point(-156.5, 45).buffer(4.4)).union(Polygon([(-176, 50.6), (-155, 55.4), (-155, 51.6), (-174, 48.8)])).union(Polygon([(-150.6, 47), (-143, 48), (-144.6, 57.8), (-152.4, 56)]))
    caminos = unary_union([LineString([W_(.0, -1.), W_(.3, -8), W_(.48, -3), W_(.7, -9), W_(1., -4)]).buffer(1.), Point(LUGAR['calesita'][0], LUGAR['calesita'][2]).buffer(5.2), Point(LUGAR['hamacas'][0], LUGAR['hamacas'][1]).buffer(2.6)]); pasto_[0] = pasto_[0].difference(caminos); pasto_.append(px.intersection(Polygon(PLZ).buffer(-.6))); pasto_ = unary_union(pasto_); plaza_ = Polygon(LUGAR['plaza'])
    zonas = [('suelo_asfalto', calzada.intersection(MARCO), 0.), ('suelo_asfalto', AUTOS_H, VEREDA + .01), ('suelo_losa', cordon, VEREDA + .02), ('suelo_barro', acequia, -.42), ('suelo_plaza', plz.union(plaza_).difference(pasto_).intersection(vereda), VEREDA), ('suelo_pasto', pasto_, VEREDA + .03), ('suelo_losa', vereda.intersection(box(-120, -60, 20, 60)).union(vereda.intersection(box(141, -80, 390, 60))).difference(plz.union(plaza_)).difference(pasto_), VEREDA)]
    ya = unary_union([z[1] for z in zonas]); zonas.append(('suelo_vereda', vereda.difference(ya), VEREDA)); return tiende(zonas, acequia, pasto_)
def tiende(zonas, acequia, pasto_, rampa=True):
    """Pone en el suelo los polígonos, los cordones y el mapa de alturas (datos/piso.bin)."""
    global PISO
    en('suelo')
    for m, z, y in zonas:
        for i in range(math.ceil(ANCHO / 32)):
            for j in range(math.ceil(FONDO / 38)):
                q = z.intersection(box(X0 + i * 32, Z0 + j * 38, X0 + i * 32 + 32, Z0 + j * 38 + 38))
                for p in getattr(q, 'geoms', [q]):
                    if p.geom_type != 'Polygon' or p.area < .01: continue
                    for t in shapely.constrained_delaunay_triangles(p).geoms: P = list(t.exterior.coords)[:3]; P = P if (P[1][0] - P[0][0]) * (P[2][1] - P[0][1]) - (P[1][1] - P[0][1]) * (P[2][0] - P[0][0]) < 0 else P[::-1]; cara([(a, y, b) for a, b in P], m, u=(1, 0, 0))
    def filo(zona, y0, y1, m):
        for p in getattr(zona, 'geoms', [zona]):
            for r in [p.exterior, *p.interiors]:
                C = list(r.coords); C = C if r.is_ccw == (r is p.exterior) else C[::-1]
                for (a, b), (c, d) in zip(C[:-1], C[1:]):
                    if abs(a - c) + abs(b - d) > .02 and not (min(a, c) <= X0 + .1 or max(a, c) >= X0 + ANCHO - .1): cara([(a, y0, b), (c, y0, d), (c, y1, d), (a, y1, b)], m); cara([(c, y0, d), (a, y0, b), (a, y1, b), (c, y1, d)], m)
    filo(calzada, -.02, VEREDA + .02, 'cemento'); filo(acequia, -.42, VEREDA + .01, 'cementoo')
    im = Image.new('L', (int(ANCHO * PM), int(FONDO * PM)), round((1 + VEREDA) * 50)); d = ImageDraw.Draw(im); E = lambda C: [((a - X0) * PM, (b - Z0) * PM) for a, b in C]
    for z, y in ((calzada, 0.), (acequia, -.34)):
        for p in getattr(z, 'geoms', [z]): d.polygon(E(p.exterior.coords), fill=round((1 + y) * 50)); [d.polygon(E(r.coords), fill=round((1 + VEREDA) * 50)) for r in p.interiors]
    PISO = sube_rampa(np.array(im)) if rampa else np.array(im); open(f'{RAIZ}/datos/piso{SUF}.bin', 'wb').write(zlib.compress(PISO.tobytes(), 9)); q = Image.new('L', im.size, 0); d = ImageDraw.Draw(q)
    for p in getattr(pasto_, 'geoms', [pasto_]): d.polygon(E(p.exterior.coords), fill=255); [d.polygon(E(r.coords), fill=0) for r in p.interiors]
    return np.array(q) / 255., acequia, zonas
def W_(k, z):
    P = LUGAR['plaza']; a, b, c, d = (np.array(p) for p in P); f = -z / 20; q = a + (b - a) * k; r = d + (c - d) * k; return tuple(q + (r - q) * f)
PISO = None
def piso(x, z): return .0 if PISO is None else float(PISO[int(np.clip((z - Z0) * PM, 0, PISO.shape[0] - 1)), int(np.clip((x - X0) * PM, 0, PISO.shape[1] - 1))]) / 50 - 1
def rayas():
    """Las sendas y la línea del medio, gastadas."""
    en('suelo'); L = lambda x, f, w, l, g, y=.012: (lambda q: [caja(q[0], y, q[1], w, .004, l, 'linea', giro=g, lados='t')])(A(x, f))
    for x in np.arange(-190, 322, 5.2):
        if all(abs(x - q[0]) > 15 for q in ESQUINAS) and R.random() > .12: L(x, 0, 2.4, .14, rumbo(x))
    for x, falta in ((-111., .1), (-131., .15), (8.6, .1), (29.6, .1), (125.2, .1), (145., .1)): # las sendas que cruzan Alem
        for i in range(12): R.random() > falta and L(x, -5.6 + i * 1.02, 3., .5, rumbo(x))
    for (x, z), d in ((( -115.4, 7.6), (-.28, 1)), ((20.2, 1.6), (.06, 1)), ((136.3, -17.4), (.05, 1))): # y las que cruzan las otras
        for i in range(9): R.random() > .12 and caja(x - 4.4 + i * 1.1, .012, z, .5, .004, 2.8, 'linea', giro=0, lados='t')
def ocluye(mascara):
    """Cycles calcula cuánto cielo ve cada punto del suelo: el pie de las cosas y los rincones quedan más oscuros."""
    M, N = int(ANCHO * PM), int(FONDO * PM)
    if not MUESTRAS: return np.array(Image.open(f'{RAIZ}/arte/suelo{SUF}.png'))[..., 3] / 255.
    me = bpy.data.meshes.new('ao'); y = VEREDA + .035; me.from_pydata([(X0, -Z0, y), (X0 + ANCHO, -Z0, y), (X0 + ANCHO, -Z0 - FONDO, y), (X0, -Z0 - FONDO, y)], [], [(3, 2, 1, 0)]); u = me.uv_layers.new(name='uv'); u.data.foreach_set('uv', np.array([(0, 0), (1, 0), (1, 1), (0, 1)], 'f4').ravel()); g = bpy.data.objects.new('ao', me); s = bpy.context.scene; s.collection.objects.link(g)
    m = bpy.data.materials.new('ao'); m.use_nodes = True; im = bpy.data.images.new('ao', M, N, float_buffer=True); t = m.node_tree.nodes.new('ShaderNodeTexImage'); t.image = im; m.node_tree.nodes.active = t; me.materials.append(m); V, F = [], []
    for x, yy, z, r, *_ in ARBOLES: q = len(V); V.extend([(x + r * a, -z + r * b, yy + 3.9 + r * .6 * d) for a, b, d in ((1, 0, 0), (0, 1, 0), (-1, 0, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1))]); F.extend([(q + i, q + (i + 1) % 4, q + 4) for i in range(4)] + [(q + (i + 1) % 4, q + i, q + 5) for i in range(4)])
    for x, z, g_, yy in [(a[1], a[2], math.radians(a[3]), a[4]) for a in AUTOS]: q = len(V); V.extend([(x + a * math.cos(g_) - b * math.sin(g_), -z + a * math.sin(g_) + b * math.cos(g_), VEREDA + h) for h in (.2, 1.) for a, b in ((-2, -.8), (2, -.8), (2, .8), (-2, .8))]); F.extend([(q, q + 1, q + 2, q + 3), (q + 4, q + 5, q + 6, q + 7)])
    c = bpy.data.meshes.new('copas'); c.from_pydata(V, [], F); co = bpy.data.objects.new('copas', c); s.collection.objects.link(co); s.render.engine = 'CYCLES'; s.cycles.samples = MUESTRAS; s.world = s.world or bpy.data.worlds.new('w'); s.world.light_settings.distance = 3.4; bpy.ops.object.select_all(action='DESELECT'); g.select_set(True); bpy.context.view_layer.objects.active = g; bpy.ops.object.bake(type='AO', margin=2)
    a = np.empty(M * N * 4, 'f4'); im.pixels.foreach_get(a); a = a.reshape(N, M, 4)[::-1, :, 0]; bpy.data.objects.remove(co); bpy.data.objects.remove(g); return gaussian_filter(np.clip(a, 0, 1), .8)

def luna():
    """arte/sol.png: a qué partes del suelo llega la luna. El aire de la pantalla (shaders/final.gdshader) saca de acá los rayos. ASOL, igual al de scripts/ajustes.gd."""
    P = 2; w, h = int(ANCHO * P), int(FONDO * P); X, Z = np.meshgrid((np.arange(w) + .5) / P + X0, (np.arange(h) + .5) / P + Z0); A_ = np.zeros((h, w)); r = np.random.default_rng(3); s = np.array(ASOL) / ASOL[1]
    for c in CHOCA:
        if c[5] < 5: continue
        dx, dz = X - c[0], Z - c[1]; q = np.hypot(dx, dz) < c[2] if not c[3] else (np.abs(dx * math.cos(c[4]) - dz * math.sin(c[4])) < c[2]) & (np.abs(dx * math.sin(c[4]) + dz * math.cos(c[4])) < c[3]); A_[q] = 5.5 if c[3] else 4.
    for x, _, z, t, *_ in ARBOLES:
        for _ in range(16): q = np.hypot(X - x - r.normal(0, t * .45), Z - z - r.normal(0, t * .45)) < t * .3; A_[q] = np.maximum(A_[q], r.uniform(4, 6))
    L = np.ones((h, w))
    for y in np.arange(.4, 9, .3): i = np.clip(((X + s[0] * y - X0) * P).astype(int), 0, w - 1); j = np.clip(((Z + s[2] * y - Z0) * P).astype(int), 0, h - 1); L *= np.where(A_[j, i] > y, .7, 1.)
    Image.fromarray((gaussian_filter(np.clip(L, 0, 1), .9) * 255).astype('u1')).save(f'{RAIZ}/arte/sol{SUF}.png', optimize=True)
def nube(n, s, k): a = gaussian_filter(np.random.default_rng(k).standard_normal(n), s * PM * .5, mode='wrap'); return a / a.std()
def cosas():
    """Lo que quedó tirado en la calle, los árboles, los faroles y lo que corta las bocacalles."""
    for i, x in enumerate((-166, -141, -98, -71, -44, -17, 5, 34, 56, 80, 104, 124, 152, 176, 199, 226, 252, 277, 312, 338)): farol(x, 8.6, i not in (3, 9), 'titila' if i in (5, 12) else 'fija')
    for i, x in enumerate((-86, -32, 44, 92, 164, 218, 262, 304)): farol(x, -8.3, i not in (2,), 'fija')
    en('fijo')
    for x in (-160, -147, -90, -79, -66, -50, -34, -14, 1, 62, 73, 88, 101, 114): X, Z = A(x, 8.9); arbol(X, Z, azar(1.8, 2.4))
    for x in (-104, -76, -54, -26, -6, 78, 100, 120, 158, 186, 206, 232, 256, 272, 318): X, Z = A(x, -8.4); arbol(X, Z, azar(1.7, 2.1))
    for q in ((-133.4, 13., 'clasico', 200), (-114.8, 25.2, 'etio', 62), (-101., 16., 'corola', 12), (-83., 24.4, 'fitito', 184), (-63.4, 12.4, 'doce', -14), (-47., 21., 'toro', 160), (-29.6, 13.6, 'clasico', 48), (-9.4, 20.4, 'corola', 176), (13.4, 9., 'furgon', 96), (28., 19.6, 'doce', 20), (43.4, 6.8, 'fitito', -30), (70., 11.6, 'corola', 200), (88.4, 2.4, 'etio', 34), (109., 5.4, 'clasico', 188), (127., -9.4, 'doce', 70), (157., .4, 'toro', 14), (180., -9.4, 'corola', 170), (212., 3.4, 'fitito', 160), (247., -8.6, 'doce', 182), (263., 2.6, 'etio', 24)): auto(q[2], q[0], q[1], q[3])
    # las bocacalles, cortadas
    for x, z, g, q in ((-113.4, -9., 84, 'furgon'), (-129.6, 45., 80, 'corola'), (23.2, -11., 96, 'clasico'), (13.4, 36., 100, 'toro'), (62., 28., 84, 'doce'), (137.6, -24., 90, 'furgon'), (133., 14., 92, 'clasico'), (-202.2, 1., 86, 'corola'), (322., 1.6, 84, 'furgon'), (283.4, 17., 88, 'corola')): auto(q, x, z, g + 90)
    for c, w, g in (((-113.6, -11), 17, 0), ((-129, 47.6), 18, 0), ((20.6, -13), 18, 0), ((13, 38.6), 18, 0), ((62.4, 30), 15, 0), ((136, -26), 18, 0), ((132.6, 16), 18, 0), ((283.4, 13.5), 15, 0)):
        c == (283.4, 13.5) and [azar(0, 1) for _ in range(14)]; n = int(w / 2.3); [valla(c[0] + (i - (n - 1) / 2) * 2.35, c[1] + azar(-.4, .4), g + azar(-12, 12)) for i in range(n)]; choca(c[0], c[1], w + 6, .6, g, alto=1.2) # los azares de más son los de las vallas de Reta, que ahora pone el juego (scripts/asalto.gd)
    choca(-205.6, 6., 23, .6, alto=1.2); choca(-206.5, 38, .6, 40); choca(328.5, 0, .6, 40, alto=3); [valla(328., -8.2 + i * 2.3, 90 + azar(-8, 8)) for i in range(8)]; [valla(-206., 21. + i * 2.3, 90 + azar(-8, 8)) for i in range(8)]
    for x, f in ((-150., 5.), (-93., -4.), (-56.5, 6.2), (-20., -3.6), (14.6, -5.4), (50., 4.4), (95., -4.6), (131., 7.4), (170., 5.2), (222., 5.6), (268., -4.8)): X, Z = A(x, f); tacho_fuego(X, Z)
    with alza():
        for x, f, n in ((-88.5, 13.6, 5), (-37., 13.8, 6), (3., 14., 5), (69., 14., 4), (105.5, 13.8, 6), (-70., -10.6, 5), (121., 9.8, 4)): X, Z = A(x, f); bolsas(X, Z, n)
        X, Z = A(84.6, 10.2); contenedor(X, Z, rumbo(84.6)); LUGAR['rincon'] = [*A(91.2, 11.2)]; X, Z = A(82.2, 11.2); bolsas(X, Z, 6); LUGAR['escarba'] = [*A(105.5, 13.)]
        X, Z = A(-30., 11.); contenedor(X, Z, rumbo(-30) + 8); X, Z = A(116., 10.4); banco(X, Z, rumbo(116)); X, Z = A(-52, 11.); banco(X, Z, rumbo(-52))
    X, Z = A(-5.6, 11.6); with_kiosco(X, Z, rumbo(-5.6))
    papeles(-200, 322, 500)
    for x, f, r in ((-55.4, 9.4, .9), (-12, 2., 1.1), (40, 6., .8), (-99, 3., .7), (142, 3.6, 1.2), (150, -1.4, .8), (100., 1., .8), (-176, -14, .6)): mancha(*A(x, f), r)
def with_kiosco(x, z, g):
    """El puesto de diarios de la vereda, chapa verde."""
    with con(x, z, g):
        with alza(): caja(0, 0, 0, 2.4, 2.5, 1.5, 'cartelv', tapa='verde'); caja(0, .9, .76, 2., 1.2, .05, 'oscuro', lados='f'); caja(0, .8, 1., 2.2, .08, .6, 'verde'); [caja(-.8 + i * .4, .9, .95, .3, .4, .05, elige(['tela', 'rojo', 'amarillo', 'celeste'])) for i in range(5)]; choca(0, .1, 2.4, 1.8); en('techos'); cartel('DIARIOS', 0, 2.5, 2.2, .5, '20483a', 'f0e8c0', 12, z=.1); en('fijo')

# ---------- Primitivo de la Reta al norte de Alem: por ahí llega la camioneta. Los lotes, del mapa; los rubros (alquiler de autos, cochera, ortopedia, hotel), los que hay ----------
def rentacar(w): cuerpo(w, 4.4, 'rev_blanco', 11); vidriera(w * .4, w * .62, 2.5, .3); puerta(w - 1.3, 1.2, 2.4, 'fierroc'); cartel('ALQUILER DE AUTOS', w / 2, 3.1, w - 1., .85, 'd0a040', '1c1a1e', 14); luz(w / 2, 2.8, 1.4, 'f0e0b0', 1., 6., 'titila', .7)
def cochera(w): cuerpo(w, 6.4, 'rev_gris', 11); caja(w / 2, 0, .06, 4.6, 3., .1, 'oscuro', lados='f'); caja(w / 2, 3., .3, 5., .3, .6, 'amarillo'); cartel('COCHERA', w / 2, 3.5, 6., .9, '24406a', 'f0f0e8', 18); cartel('E', w - 1.4, 3.4, 1.1, 1.1, '2450a0', 'f0f0f0', 24, True); [caja(w / 2 + s * 2.6, 0, .4, .2, .9, .2, 'amarillo') for s in (-1, 1)]
def oliva(w): cuerpo(w, 8.2, 'rev_ocre', 11); pisos(w, 4.4, 1, 4, balcones=2); vidriera(w * .34, w * .5, 2.3); puerta(w - 2., 1.3, 2.4, 'madera'); cartel('OLIVAS Y VINOS', w / 2, 3.05, w - 1.4, .8, '3a4a24', 'f0e4b0', 14); toldo(w * .34, w * .55, 3., 1.3, 'verde', 'crema')
def pisos_reta(w): cuerpo(w, 19.6, 'rev_crema', 12); pisos(w, 4., 5, 4, balcones=True, prendidas=.1); puerta(w / 2, 1.8, 2.7, 'fierro'); persiana(2.6, 3.6, 2.6); persiana(w - 2.6, 3.6, 2.6)
def torre_hotel():
    """El hotel de diecisiete pisos de Reta y Alem, en su lugar del mapa: se le ve el costado sur mientras pasa la camioneta. El frente es inventado."""
    en('frente'); x0, x1, z = -192.6, -122.2, -42.6; caja((x0 + x1) / 2, 0, z - 20, x1 - x0, 7.4, 40, 'marmolt', tapa='membrana'); choca((x0 + x1) / 2, z - 20, x1 - x0, 40); xt = -170.; caja(xt, 7.4, z - 17, 42, 50, 24, 'rev_crema', tapa='membrana')
    with con(x0, z): [caja((i + .5) * 5, .5, .05, 3.8, 4.6, .1, 'vidriera', lados='f') for i in range(14)]; caja(35, 5.6, .3, 70.4, .5, .7, 'marmolo')
    for p in range(15): caja(xt, 9.2 + p * 3.2, z - 4.95, 41.4, 1.7, .12, 'noche', lados='f'); caja(xt, 8.9 + p * 3.2, z - 4.8, 42.2, .3, .4, 'cemento', lados='tf'); [caja(xt - 20 + R.integers(0, 14) * 3., 9.3 + p * 3.2, z - 4.85, 2.2, 1.5, .1, 'luzc', lados='f') for _ in range(int(R.integers(0, 3)))]
def la_reta():
    with alza():
        x, z = -214.2, 16.4; g = 92.9; d = (math.cos(math.radians(g)), -math.sin(math.radians(g)))
        for w, que in ((10, ortopedia), (13, rentacar), (12, pisos_reta), (13, oliva), (14, cochera), (11, rentacar), (12, pension)):
            with con(x, z, g): en('frente'); _y[0] = 0.; que(w - .04)
            x += w * d[0]; z += w * d[1]
        torre_hotel()
        for x0, z0, x1, z1, al, m in ((-199.4, -39.4, -182., -27.6, 3.4, 'rev_ocre'), (-199.8, -22.6, -176., -11., 3.6, 'rev_celeste'), (-174., -28., -157., -3., 6.4, 'rev_blanco'), (-181., -41., -157., -30., 3.2, 'rev_rosa')): esquina_sur((x0, z0, x1, z1), al, m)
    en('fijo'); [arbol(x, z, azar(1.6, 2.)) for x, z in ((-213.4, -30), (-213.8, -44))]; [auto(q, x, z, g) for q, x, z, g in (('etio', -204.2, -14., 88), ('fitito', -205., -31., 84))]
    for x, z in ((-213.9, -24.), (-213.1, 3.)):
        with con(x, z, 90): en('fijo'); tubo((0, 0, 0), (0, 6.6, 0), .11, .07, 'fierroc', 7); en('techos'); tubo((0, 6.5, 0), (0, 7.1, 1.7), .05, .05, 'fierroc', 5); caja(0, 7., 2.1, .34, .16, .8, 'fierroc'); caja(0, 6.96, 2.1, .26, .05, .7, 'luzc', lados='fdip'); luz(0, 6.7, 2.1, 'ffb466', 3., 13., 'fija', 1.3)
    en('suelo'); [caja(-207.3 + (z + 8) * .055, .012, z, .14, .004, 2.4, 'linea', lados='t') for z in np.arange(-76, 14, 5.2)]
def termina(nombre, mascara, mas={}):
    """Parte todo en trozos, lo exporta y calcula la sombra del suelo y la luna."""
    trozos = {}
    for n, l in PIEZAS.items():
        for q in l:
            k = n
            if n in ('fijo', 'frente', 'techos', 'sur', 'suelo', 'hospital', 'fondo'): c = np.mean(q[0], 0); k = f'{n}_{int((c[0] - X0) // 24)}_{int((c[2] - Z0) // 38)}'
            trozos.setdefault(k, []).append(q)
    obs = [objeto(n, l) for n, l in trozos.items()]
    for o in obs: o.hide_render = o.name.startswith(('suelo', 'fondo', 'techos', 'reloj', 'calesita', 'hoja', 'suelas_techo'))
    exporta(nombre, obs); ao = ocluye(mascara); S = mascara.shape; n1, n2 = nube(S, 1.4, 1), nube(S, 6., 2); X, Z = np.meshgrid((np.arange(S[1]) + .5) / PM + X0, (np.arange(S[0]) + .5) / PM + Z0)
    tierra = np.where(mascara > .5, np.clip((n2 + n1 * .5 - 1.) * 1.5, 0, 1), 1.); alto = np.where(mascara > .5, np.clip(.35 + n2 * .3 + n1 * .12, 0, .85) * (1 - np.clip(tierra * 1.4, 0, 1)), 0.); humedo = np.clip((n2 * .7 + n1 * .4 - 1.1) * 1.4, 0, 1) * (PISO < 53); humedo[PISO < 45] = .8
    Image.fromarray((np.clip(np.stack([tierra, alto, humedo, ao], -1), 0, 1) * 255 + .5).astype('u1'), 'RGBA').save(f'{RAIZ}/arte/suelo{SUF}.png', optimize=True); CART.save(f'{RAIZ}/arte/carteles{SUF}.png', optimize=True)
    luna(); MAPA = {'choca': CHOCA, 'luces': LUCES, 'arboles': ARBOLES, 'flores': FLORES, 'autos': AUTOS, 'lugares': LUGAR, 'marco': [X0, Z0, ANCHO, FONDO, PM], 'alem': ALEM, **mas}
    json.dump(MAPA, open(f'{RAIZ}/datos/mapa{SUF}.json', 'w'), separators=(',', ':')); print({k: len(v) for k, v in MAPA.items()}, {k: v for k, v in LUGAR.items() if k != 'plaza'})

if __name__ == '__main__':
    bpy.ops.wm.read_factory_settings(use_empty=True); os.makedirs(f'{RAIZ}/datos', exist_ok=True)
    with alza():
        fila(-196.6, [(9, tintoreria), (15, musica), (10, repuestos), (17, maestro), (15.4, edificio)]); fila(-110.6, [(14, cafe), (9, suelas), (10, academia), (7, optica), (16, galeria), (11, obra), (18, cine), (10, ferreteria), (25.6, mercado)]); fila(28.4, [(29, plaza), (21, escuela), (10, farmacia), (6, kiosco), (9, ortopedia), (12, cocheria), (9.4, pension)])
        sur(-112, 9); sur(24, 52); sur(66, 125.4); sur(143, 278); sur(290, 380)
        for q in ((-141, 74, -134, 80),): pass
        for x0, z0, x1, z1, al, m in ((-108.6, 38, -100, 50, 3.6, 'rev_rosa'), (18, 34, 28, 46, 3.4, 'rev_verde'), (-2, 36, 6, 46, 3.4, 'rev_ocre'), (68.4, 24, 78, 36, 3.6, 'rev_celeste')): esquina_sur((x0, z0, x1, z1), al, m)
    for q in ('camion',): pass
    mascara, acequia, zonas = suelos()
    with alza(): plazoleta()
    hospital_(); consultorios(); jardin(); entrada(); cosas(); rayas(); la_reta(); termina('ciudad', mascara)
