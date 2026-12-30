# PROTOTYPE - NOT FOR PRODUCTION
"""El campamento médico en la cancha del Feliciano Gambarte. La cancha, las tribunas, el codo y el tanque salen del mapa, a escala (© colaboradores de OpenStreetMap, Microsoft y Google, por
Overture Maps, ODbL): el mundo va girado 11,4 grados para que la línea de cal quede derecha. Las tribunas son las del vuelo publicado (src/godot-piso7/herramientas/modelar_estadio.py): la platea con
TOMBA en butacas blancas, los palcos con el nombre arriba, el codo azul, la popular de atrás y la de la Costanera con GODOY CRUZ. Las carpas, las de modelar_cap5.py.
Escribe modelos/gambarte.glb, arte/*-gambarte.png, arte/cancha.png, butaca.png, lonab.png, lonav.png y lonac.png, y datos/*-gambarte.
    [MUESTRAS=16] python herramientas/gambarte.py
Metros; el cero es el punto del medio. x al este (la Costanera), z al sur."""
import ciudad as C
from ciudad import *
import arte

SUF = C.SUF = '-gambarte'; X0, Z0, ANCHO, FONDO = C.X0, C.Z0, C.ANCHO, C.FONDO = -92., -68., 184., 136.
C.ALEM = [(-92, 0), (92, 0)]; C.CALLES = {}; C.ESQUINAS = []; MARCO = C.MARCO = box(X0, Z0, X0 + ANCHO, Z0 + FONDO); C.eje = LineString(C.ALEM); C.calzada = box(-900, -900, -890, -890); Y = VEREDA
def texturas():
    from arte import tonos, ruido, rampa, hexa, guarda, rayas as pinta
    n = 256; a = tonos(ruido(n, (22, .8), (5, .5), (.7, .75)), rampa('34522a 3c5e30 446a36 4e763c 588244')); pinta(a, 5200, (2, 4), 1, rampa('2e4a26 3a5a2e 507a3e 5e8a48'), 1); pinta(a, 160, (1, 2), 1, rampa('8a9a58 9aa868')); guarda('cancha', a)
    a = np.zeros((108, 104, 3)); r = np.random.default_rng(8) # butacas: azul, blanca y escalera; de cada una, el respaldo (16) y el asiento con el escalón (20)
    for v, k in enumerate(('2c4eae', 'dcdcd6', None)):
        b = a[v * 36:v * 36 + 36]; b[:16] = hexa('6c6c74'); b[16:] = hexa('8a8a8c')
        if k is None: b[:16] = hexa('8c8a86'); b[16:] = hexa('a8a49c'); b[16:18] = hexa('c0bcb2'); b[0:2] = hexa('c0bcb2'); continue
        for i in range(8):
            f = r.uniform(.88, 1.08); x = i * 13; c = hexa(k) * f; b[1:13, x + 1:x + 12] = c; b[1:3, x + 1:x + 12] = np.minimum(c * 1.25, 255); b[11:13, x + 1:x + 12] = c * .6; b[17:26, x + 1:x + 12] = c * .92; b[17, x + 1:x + 12] = c * .5; b[25, x + 1:x + 12] = np.minimum(c * 1.2, 255)
    guarda('butaca', a); n = 208
    for q, t in (('lonab', '9c988c aaa69a b6b2a6 c2beb2 cecabe'), ('lonav', '3e4a30 46543a 505e40 5a6848 647250'), ('lonac', '8a8064 988e70 a49a7c b0a688 bcb294')):
        a = tonos(ruido(n, (26, .6), (4, .4), (.6, .4)), rampa(t)); y = np.arange(n)[:, None]
        for x in range(0, n, 52): a[:, x] *= .74; a[:, (x + 1) % n] *= 1.1 # las costuras
        for _ in range(14): x, y0, l = r.integers(n), r.integers(n), r.integers(20, 80); a[(y0 + np.arange(l)) % n, (x + np.arange(l) // 9) % n] *= .86 # los pliegues
        guarda(q, a)

# ---------- las tribunas ----------
ESC, SUBE = .8, .42; BUT = .5
LETRAS = {'T': '11111 00100 00100 00100 00100 00100 00100', 'O': '01110 10001 10001 10001 10001 10001 01110', 'M': '10001 11011 10101 10101 10001 10001 10001', 'B': '11110 10001 10001 11110 10001 10001 11110', 'A': '01110 10001 10001 11111 10001 10001 10001', 'G': '01110 10001 10000 10111 10001 10001 01110', 'D': '11110 10001 10001 10001 10001 10001 11110', 'Y': '10001 10001 01010 00100 00100 00100 00100', 'C': '01110 10001 10000 10000 10000 10001 01110', 'R': '11110 10001 10001 11110 10100 10010 10001', 'U': '10001 10001 10001 10001 10001 10001 01110', 'Z': '11111 00001 00010 00100 01000 10000 11111'}
def escrito(t, w, filas, px, py, arriba):
    """Qué butacas forman las letras: {(fila, butaca)}. px, py: cuántas butacas y cuántas filas mide cada punto."""
    n = sum(6 if c != ' ' else 3 for c in t) - 1; x = round(w / BUT / 2 - n * px / 2); s = set()
    for c in t:
        for j, f in enumerate(LETRAS[c].split() if c != ' ' else []): s |= {(arriba - j * py - b, x + i * px + a) for i, v in enumerate(f) if v == '1' for a in range(px) for b in range(py)}
        x += (6 if c != ' ' else 3) * px
    return s
def tira(P, v, parte, u0, u1): a, b = ((0, 16), (16, 36))[parte]; t = 1 - (v * 36 + a + .02) / 108; q = 1 - (v * 36 + b - .02) / 108; cara(P, 'butaca', [(u0, q), (u1, q), (u1, t), (u0, t)])
def grada(w, filas, blancas=(), base=1.2, fondo_blanco=(), pasillo=22):
    """Una tribuna derecha de w metros, de frente a +z, con la primera fila en z = 0. Lo escrito, en butacas de otro color."""
    n = int(w / BUT); caja(w / 2, 0, -.1, w, base, .2, 'cementoo', lados='tdi')
    for f in range(filas):
        y, z = base + f * SUBE, -.2 - f * ESC; v = [2 if (i % pasillo) in (0, 1) else (1 if f in fondo_blanco else 0) ^ ((f, i) in blancas) for i in range(n)]; i = 0
        while i < n:
            k = i
            while k < n and v[k] == v[i]: k += 1
            a, b = i * BUT, min(k * BUT, w); tira([(a, y, z), (b, y, z), (b, y + SUBE, z), (a, y + SUBE, z)], v[i], 0, a / 4, b / 4); tira([(a, y + SUBE, z), (b, y + SUBE, z), (b, y + SUBE, z - ESC), (a, y + SUBE, z - ESC)], v[i], 1, a / 4, b / 4); i = k
    D, H = .2 + filas * ESC, base + filas * SUBE
    for x, s in ((0, -1), (w, 1)): P = [(x, 0, 0), (x, 0, -D), (x, H, -D), (x, base, 0)]; cara(P if s > 0 else P[::-1], 'gomez')
    cara([(w, 0, -D), (0, 0, -D), (0, H + 1, -D), (w, H + 1, -D)], 'rev_blanco'); caja(w / 2, H, -D + .1, w, 1., .2, 'azul'); choca(w / 2, -D / 2, w, D); return D, H
def codo(cx, cz, r0, a0, a1, filas, base=1.2, n=7):
    """La esquina redonda: de a0 a a1 grados (0 al este, 90 al norte)."""
    A_ = [math.radians(a0 + (a1 - a0) * i / n) for i in range(n + 1)]; P = lambda a, r, y: (cx + math.cos(a) * r, y, cz - math.sin(a) * r)
    for a, b in zip(A_[1:], A_[:-1]):
        cara([P(a, r0, 0), P(b, r0, 0), P(b, r0, base), P(a, r0, base)], 'cementoo')
        for f in range(filas): r, y = r0 + .2 + f * ESC, base + f * SUBE; L = r * abs(a - b) / 4; tira([P(a, r, y), P(b, r, y), P(b, r, y + SUBE), P(a, r, y + SUBE)], 0, 0, 0, L); tira([P(a, r, y + SUBE), P(b, r, y + SUBE), P(b, r + ESC, y + SUBE), P(a, r + ESC, y + SUBE)], 0, 1, 0, L)
        R_, H = r0 + .2 + filas * ESC, base + filas * SUBE; cara([P(b, R_, 0), P(a, R_, 0), P(a, R_, H + 1), P(b, R_, H + 1)], 'rev_blanco'); cara([P(a, R_ - .02, H), P(b, R_ - .02, H), P(b, R_ - .02, H + 1), P(a, R_ - .02, H + 1)], 'azul'); m = (a + b) / 2; q = P(m, (r0 + R_) / 2, 0); choca(q[0], q[2], R_ - r0, 2 * R_ * math.sin(abs(a - b) / 2), math.degrees(m))
def publicidad(w):
    """Los carteles del murito, azules y blancos."""
    n = round(w / 5.2); t = ['VINOS DE MENDOZA', 'EL TOMBA', 'FERRETERÍA', 'GODOY CRUZ', 'CONSERVAS', 'EL BODEGUERO']
    for i in range(n):
        x = (i + .5) * w / n
        if i % 3: caja(x, .06, .03, w / n - .1, 1.02, .06, ('azul', 'blanco')[i % 2], lados='tf')
        else: q = UV[(i // 3) % len(t)]; a, b = x - w / n / 2 + .05, x + w / n / 2 - .05; cara([(a, .06, .06), (b, .06, .06), (b, 1.08, .06), (a, 1.08, .06)], 'carteles', q)
UV = []
def carteles_():
    for i, t in enumerate(['VINOS DE MENDOZA', 'EL TOMBA', 'FERRETERÍA', 'GODOY CRUZ', 'CONSERVAS', 'EL BODEGUERO']):
        k = [('2c4eae', 'e4e4dc'), ('e4e4dc', '2c4eae'), ('b03a28', 'f4e8c8'), ('2c4eae', 'e4e4dc'), ('3c5e40', 'e8dcb0'), ('e4e4dc', '2c4eae')][i]
        def p(d, im): d.rectangle((0, 0, 132, 26), fill=hx(k[0])); texto(d, 66, 13, t, 13, k[1])
        UV.append(dibujo(132, 26, p))
def torre_luz(x, z, g):
    with con(x, z, g):
        en('fijo'); H = 21.
        for a in (-1, 1):
            for b in (-1, 1): tubo((a * .7, 0, b * .7), (a * .45, H, b * .45), .07, .06, 'fierroc', 4, tapas=False)
        for i in range(14):
            y0, y1 = i * 1.5, i * 1.5 + 1.5; r0, r1 = .7 - y0 * .012, .7 - y1 * .012; s = (-1) ** i
            for q in range(4):
                with con(0, 0, q * 90): tubo((-r0 * s, y0, r0), (r1 * s, y1, r1), .035, .035, 'fierroc', 3, tapas=False); tubo((-r1, y1, r1), (r1, y1, r1), .03, .03, 'fierroc', 3, tapas=False)
        caja(0, H, .3, 5.4, 3., .16, 'fierro', incl=8); [caja(-2.1 + i * 1.05, H + .2 + k * .92, .46 - k * .13, .82, .7, .1, 'luzf', lados='f') for i in range(5) for k in range(3)]; caja(0, 0, 0, 2., .5, 2., 'cemento'); choca(0, 0, 1.9, 1.9); luz(0, H + 1.4, 1., 'e8f0ff', 1., 9., 'fija', 1.6); luz(0, 9., 9., 'c8d8ff', 1.7, 19., 'fija', 0.)
def estadio():
    en('platea'); F = 20; w = 110.
    with con(-56, -38.3):
        D, H = grada(w, F, escrito('TOMBA', w, F, 4, 2, 16)); publicidad(w)
        for i in range(22): # los palcos, con las cortinas corridas
            x = (i + .5) * w / 22; on = R.random() < .14; caja(x, H, -D - 1.5, w / 22, 3.1, 3., 'azulo', tapa='membranar'); caja(x, H + .8, -D + .02, w / 22 - .5, 1.5, .08, 'luzc' if on else 'noche', lados='f'); caja(x, H + .8, -D + .06, .08, 1.5, .06, 'blanco', lados='f')
        caja(w / 2, H + 3.1, -D + .2, w + .4, .5, .6, 'blanco'); caja(w / 2, H + .1, -D + .06, w, .16, .1, 'blanco')
        for x0, x1 in ((-.2, 36), (74, 110.2)): caja((x0 + x1) / 2, H + 5.6, -D + 1.6, x1 - x0, .22, 9., 'chapa'); [caja(x, H + 3.4, -D - 1.6, .22, 2.3, .22, 'fierroc') for x in np.arange(x0 + .4, x1, 7.)]
        with con(0, -D + .2): cartel('ESTADIO FELICIANO GAMBARTE', w / 2, H + 3.6, 19.4, 1.8, '2c4eae', 'f0f0ea', 28, z=.3, marco='f0f0ea')
    en('codo')
    with con(-62, 33.5, 90): grada(65.5, 13)
    codo(-56, -32, 6, 90, 180, 13); codo(-56, 33.5, 6, 180, 270, 13)
    en('sur')
    with con(51, 39.6, 180): grada(102.5, 28)
    en('este')
    with con(58.6, -38, -90): grada(77., 30, escrito('GODOY CRUZ', 77, 30, 3, 2, 21), fondo_blanco=range(6, 24)); publicidad(77.)
    en('fijo'); [torre_luz(*q) for q in ((-58.6, -36., 45), (56.4, -36.6, -45), (55.4, 37.6, 225), (-56.4, 37.4, 135))]
    x, z = -83.4, 21.7; [tubo((x + a * 1.6, 0, z + b * 1.6), (x + a * 1.2, 13, z + b * 1.2), .16, .16, 'cemento', 5) for a in (-1, 1) for b in (-1, 1)]; [caja(x, y, z, 3., .2, 3., 'cemento') for y in (4.5, 9)]; [tubo((x, 13 + i * .9, z), (x, 13.9 + i * .9, z), 2.6, 2.6, ('azul', 'blanco')[i % 2], 14, 'cemento') for i in range(6)]
    for s in (-1, 1): # los arcos y los bancos
        x = s * 52.5; [caja(x, 0, q, .13, 2.44, .13, 'blanco') for q in (-3.72, 3.72)]; caja(x, 2.44, 0, .13, .13, 7.57, 'blanco'); [caja(x + s * 1.9, 0, q, .06, 1.6, .06, 'blanco') for q in (-3.72, 3.72)]; [redondo(x, q, .14) for q in (-3.72, 3.72)]
        for i in range(25): tubo((x, 2.44, -3.72 + i * .31), (x + s * 1.9, 0, -3.72 + i * .31), .014, .014, 'tela', 3, tapas=False)
        for i in range(1, 8): caja(x + s * 1.9 * i / 8, 2.44 * (1 - i / 8), 0, .02, .02, 7.44, 'tela', lados='td')
        x = s * 13.; caja(x, 0, -37.4, 7., .12, 1.5, 'cemento'); caja(x, .12, -37.9, 6.6, .42, .4, 'azul'); caja(x, .1, -38., 7., 2.1, .08, 'plastico'); caja(x, 2.1, -37.5, 7.1, .08, 1.3, 'azul'); choca(x, -37.6, 7., 1.3)
def cal():
    """Las líneas, corridas y gastadas."""
    en('suelo'); y = Y + .012; L = lambda x0, z0, x1, z1: [caja((x0 + x1) / 2, y, (z0 + z1) / 2, max(abs(x1 - x0), .13), .004, max(abs(z1 - z0), .13), 'cal', lados='t')]; X, Z = 52.5, 33.8
    def l(x0, z0, x1, z1):
        n = max(1, int(max(abs(x1 - x0), abs(z1 - z0)) / 1.6))
        for i in range(n): R.random() > .06 and L(x0 + (x1 - x0) * i / n, z0 + (z1 - z0) * i / n, x0 + (x1 - x0) * (i + 1) / n, z0 + (z1 - z0) * (i + 1) / n)
    for s in (-1, 1): l(-X, s * Z, X, s * Z); l(s * X, -Z, s * X, Z); [(l(s * (X - p), -m, s * (X - p), m), l(s * (X - p), -m, s * X, -m), l(s * (X - p), m, s * X, m)) for p, m in ((16.5, 20.15), (5.5, 9.16))]; caja(s * (X - 11), y, 0, .22, .004, .22, 'cal', lados='t')
    l(0, -Z, 0, Z)
    for i in range(48): a = (i + .5) / 48 * math.tau; R.random() > .05 and caja(math.cos(a) * 9.15, y, math.sin(a) * 9.15, .13, .004, 1.22, 'cal', giro=-math.degrees(a), lados='t')

# ---------- el campamento ----------
def cruz(x, y, z, r, m='rojo'): caja(x, y - r, z, r * .62, 2 * r, .03, m, lados='f'); caja(x, y - r * .31, z, 2 * r, r * .62, .034, m, lados='f')
def lona_(P, k): cara(P, k)
def carpa(w, f, h, c, k, puerta=1.5, px=None, cr=None, sogas=True, partes='frente techo este oeste norte'.split(), choque=True):
    """Una carpa de w x f, con la puerta al sur. La cumbrera corre a lo largo de x. px: dónde va la puerta; cr: dónde, la cruz."""
    a, b, F, N = -w / 2, w / 2, f / 2, -f / 2; px = 0. if px is None else px; p0, p1 = px - puerta / 2, px + puerta / 2; T = 2.05
    if 'frente' in partes:
        cara([(a, 0, F), (p0, 0, F), (p0, h, F), (a, h, F)], k); cara([(p1, 0, F), (b, 0, F), (b, h, F), (p1, h, F)], k); cara([(p0, T, F), (p1, T, F), (p1, h, F), (p0, h, F)], k)
        cara([(p0, 0, F + .03), (p0 + .1, 0, F + .5), (p0 + .1, T, F + .06), (p0, T, F + .03)], k); [cara([(q, 0, F + .02), (q + .34, 0, F + .16), (q + .1, T, F + .06), (q, T, F + .02)] if s > 0 else [(q - .34, 0, F + .16), (q, 0, F + .02), (q, T, F + .02), (q - .1, T, F + .06)], k) for q, s in ((p0, 1), (p1, -1))]
        if cr is not None: caja(cr, .75, F + .02, 1.3, 1.3, .03, 'blanco', lados='f'); cruz(cr, 1.4, F + .05, .48)
    if 'techo' in partes:
        e = .32; q = c * e / F
        cara([(a - .15, h - q, F + e), (b + .15, h - q, F + e), (b + .15, h + c, 0), (a - .15, h + c, 0)], k, u=(1, 0, 0)); cara([(b + .15, h - q, N - e), (a - .15, h - q, N - e), (a - .15, h + c, 0), (b + .15, h + c, 0)], k, u=(-1, 0, 0)); caja(0, h - q - .22, F + e, w + .3, .24, .02, k, lados='f')
    if 'este' in partes: cara([(b, 0, F), (b, 0, N), (b, h, N), (b, h + c, 0), (b, h, F)], k)
    if 'oeste' in partes: cara([(a, 0, N), (a, 0, F), (a, h, F), (a, h + c, 0), (a, h, N)], k)
    if 'norte' in partes: cara([(b, 0, N), (a, 0, N), (a, h, N), (b, h, N)], k)
    if sogas:
        for x in np.linspace(a + .4, b - .4, max(2, round(w / 3.2))): abs(x - px) > puerta / 2 + .3 and (tubo((x, h - .1, F + .3), (x, .02, F + 1.5), .018, .018, 'tela', 3, tapas=False), caja(x, 0, F + 1.5, .06, .16, .06, 'madera'))
    choque and choca(0, 0, w, f)
def hueco(px, f, w=1.5): caja(px, 0, f / 2 - .5, w - .02, 2.05, .02, 'oscuro', lados='f')
def cajon(x, z, k='blanco', g=0., y=0., s=1.):
    with con(x, z, g): caja(0, y, 0, .95 * s, .7 * s, .7 * s, k); [caja(0, y + q * s, .36 * s, .97 * s, .05, .03, 'cementoo' if k == 'blanco' else 'marron', lados='tf') for q in (.05, .6)]; k == 'blanco' and cruz(0, y + .36 * s, .37 * s, .17 * s); choca(0, 0, .95 * s, .7 * s, alto=.7)
def bidon(x, z, k='bidon', y=0.): tubo((x, y, z), (x, y + .88, z), .29, .29, k, 10, 'plastico'); [tubo((x, y + q, z), (x, y + q + .05, z), .305, .305, 'azul', 10, tapas=False) for q in (.25, .58)]; y == 0 and redondo(x, z, .32, .9)
def mesa(x, z, w, f=.8, g=0.):
    with con(x, z, g): caja(0, .74, 0, w, .05, f, 'tela'); [caja(a * (w / 2 - .08), 0, b * (f / 2 - .08), .05, .74, .05, 'fierro') for a in (-1, 1) for b in (-1, 1)]; choca(0, 0, w, f, alto=.8)
def remedios(x, z, w, y=.79):
    for i in range(int(w / .3)): k = elige(['blanco', 'azul', 'rojo', 'blanco', 'celeste', 'crema']); caja(x - w / 2 + .15 + i * .3, y, z + azar(-.2, .2), azar(.14, .24), azar(.1, .26), azar(.12, .24), k, giro=azar(-20, 20))
def catre(x, z, g=0., enfermo=None, suero=False):
    """Un catre a lo largo de z local, con la cabecera en -z."""
    with con(x, z, g):
        caja(0, .42, 0, .85, .06, 1.95, 'fierroc'); caja(0, .48, 0, .8, .12, 1.9, 'blanco'); caja(0, .6, -.72, .56, .09, .34, 'tela'); [caja(a * .38, 0, b * .9, .05, .42, .05, 'fierroc') for a in (-1, 1) for b in (-1, 1)]; [caja(a * .4, .42, -.95, .04, .5, .04, 'fierroc') for a in (-1, 1)]; caja(0, .88, -.95, .84, .04, .04, 'fierroc'); choca(0, 0, .9, 2., alto=.7)
        if enfermo is not None: tapado(enfermo)
        if suero: tubo((.62, 0, -.7), (.62, 1.85, -.7), .022, .022, 'cromo', 4); caja(.62, 1.5, -.62, .16, .28, .05, 'plastico'); tubo((.62, 1.5, -.6), (.3, .75, -.2), .01, .01, 'tela', 3, tapas=False); [tubo((.62, .03, -.7), (.62 + a, .03, -.7 + b), .02, .02, 'fierro', 3) for a, b in ((.25, .1), (-.2, .15), (0, -.25))]
def tapado(i, y=.6, sombrero=False):
    """Alguien acostado, tapado hasta el pecho. La cabeza queda en -z."""
    piel, pelo, manta = [('piel', 'marron', 'frazada'), ('hueso', 'ceniza', 'verdem'), ('cuero', 'negro', 'celeste'), ('piel', 'negro', 'cama')][i % 4]
    bola((0, y + .14, -.66), (.12, .12, .15), pelo, 5, 8); bola((0, y + .17, -.64), (.105, .11, .13), piel, 5, 8); caja(0, y + .02, -.34, .44, .16, .36, 'blanco' if not sombrero else 'crema'); caja(0, y + .02, .3, .52, .17, 1.12, manta); caja(0, y + .17, .28, .3, .06, 1., manta); caja(0, y + .1, .82, .34, .16, .16, manta); caja(0, y + .18, -.24, .54, .03, .14, 'tela'); caja(.27, y + .02, -.2, .09, .1, .6, piel)
    if sombrero: tubo((0, y + .24, -.64), (0, y + .27, -.6), .25, .25, 'paja', 12); tubo((0, y + .27, -.62), (0, y + .39, -.6), .14, .12, 'paja', 10); tubo((0, y + .275, -.62), (0, y + .31, -.61), .145, .142, 'rojo', 10, tapas=False)
def camilla(): [tubo((s * .3, 0, -1.25), (s * .3, 0, 1.25), .03, .03, 'madera', 5) for s in (-1, 1)]; caja(0, -.02, 0, .56, .04, 1.9, 'lona'); tapado(1, .0)
def rollo(): tubo((0, 0, -1.3), (0, 0, 1.3), .26, .26, 'lonab', 8); [tubo((0, 0, q), (0, 0, q + .06), .275, .275, 'cueror', 8, tapas=False) for q in (-.8, 0, .8)]; caja(.05, -.3, .3, .3, .2, 1.5, 'tela', giro=6)
def guirnalda(P):
    """La hilera de lamparitas, de palo en palo."""
    en('fijo'); [(tubo((x, 0, z), (x, 3.5, z), .06, .05, 'madera', 5), redondo(x, z, .1)) for x, z in P]
    for (x0, z0), (x1, z1) in zip(P[:-1], P[1:]):
        n = 10; q = [(x0 + (x1 - x0) * i / n, 3.42 - 2.4 * (i / n) * (1 - i / n), z0 + (z1 - z0) * i / n) for i in range(n + 1)]; [tubo(a, b, .016, .016, 'negro', 3, tapas=False) for a, b in zip(q[:-1], q[1:])]
        for i in (2, 5, 8): x, y, z = q[i]; caja(x, y - .2, z, .1, .14, .1, 'luzc'); caja(x, y - .07, z, .06, .08, .06, 'negro'); i == 5 and luz(x, y - .3, z + .2, 'ffc070', 1.5, 7.5, 'fija', .6)
def ambulancia(x, z, g):
    with con(x, z, g):
        en('fijo'); caja(-.5, .5, 0, 4.4, 1.9, 2., 'blanco', tapa='blanco'); caja(2.1, .5, 0, 1.5, .75, 1.9, 'blanco'); cara([(1.7, 2.1, .9), (2.35, 1.25, .9), (2.35, 1.25, -.9), (1.7, 2.1, -.9)], 'noche'); caja(1.72, 1.25, 0, .3, .8, 1.86, 'noche', tapa='blanco'); [caja(-.5, 1.12, s * 1.005, 4.4, .24, .03, 'rojo') for s in (-1, 1)]; [caja(-.6, 1.5, s * 1.01, .22, .7, .03, 'rojo') for s in (-1, 1)]; [caja(-.6, 1.74, s * 1.012, .7, .22, .03, 'rojo') for s in (-1, 1)]
        [tubo((a, .42, s * .75), (a, .42, s * 1.02), .4, .4, 'goma', 12) for a in (-1.7, 1.9) for s in (-1, 1)]; [tubo((a, .42, s * 1.02), (a, .42, s * 1.04), .2, .2, 'cromo', 9) for a in (-1.7, 1.9) for s in (-1, 1)]; caja(1.1, 2.4, 0, .3, .2, 1.2, 'luzr'); caja(2.87, .7, .6, .04, .2, .3, 'luzc'); caja(2.87, .7, -.6, .04, .2, .3, 'luzc'); caja(-2.72, .6, .5, .05, 1.7, .95, 'cementoo', giro=0); choca(0, 0, 5.8, 2.1, alto=2.5); luz(1.1, 2.9, 0, 'ff5040', 1.1, 7., 'titila', .9)
def camion(x, z, g):
    with con(x, z, g):
        en('fijo'); caja(-1., .75, 0, 5.6, .25, 2.3, 'fierro'); caja(-1., 1., 0, 5.6, .6, 2.3, 'camiono'); cara([(-3.8, 1.6, 1.16), (1.8, 1.6, 1.16), (1.8, 2.7, 1.), (-3.8, 2.7, 1.)], 'lonav'); cara([(-3.8, 2.7, 1.), (1.8, 2.7, 1.), (1.8, 3.1, 0), (-3.8, 3.1, 0)], 'lonav', u=(1, 0, 0)); cara([(1.8, 2.7, -1.), (-3.8, 2.7, -1.), (-3.8, 3.1, 0), (1.8, 3.1, 0)], 'lonav', u=(-1, 0, 0)); cara([(1.8, 1.6, 1.16), (1.8, 1.6, -1.16), (1.8, 2.7, -1.), (1.8, 3.1, 0), (1.8, 2.7, 1.)], 'lonav')
        caja(2.7, .75, 0, 1.5, 1.7, 2.2, 'camion'); caja(2.8, 1.6, 0, 1.36, .7, 2.22, 'noche'); caja(4., .75, 0, 1.2, .85, 1.7, 'camion'); [caja(4.62, .95, s * .55, .04, .24, .24, 'luzc') for s in (-1, 1)]; [tubo((a, .5, s * .8), (a, .5, s * 1.16), .5, .5, 'goma', 12) for a in (-2.8, -1.5, 3.8) for s in (-1, 1)]; choca(.3, 0, 8.6, 2.3, alto=3.)
def generador(x, z, g):
    with con(x, z, g): caja(0, .25, 0, 1.9, 1., 1., 'amarillo'); caja(0, .1, 0, 2., .15, 1.1, 'negro'); [caja(-.7 + i * .16, .5, .51, .08, .5, .02, 'negro', lados='f') for i in range(6)]; caja(.6, .75, .51, .42, .32, .03, 'fierro', lados='f'); caja(.6, .95, .53, .08, .06, .03, 'luzv', lados='f'); tubo((-.6, 1.25, 0), (-.6, 1.7, 0), .06, .06, 'fierro', 6); choca(0, 0, 2., 1.1, alto=1.3); LUGAR['generador'] = [*W(0, 0)]
GR = (16., -25., 17., 9.4) # la carpa grande
def grande():
    """La carpa grande: se entra. El techo y las paredes que tapan se van cuando uno está adentro."""
    x, z, w, f = GR; k = 'lonab'; h, c = 2.7, 1.5; a, b, F, N = -w / 2, w / 2, f / 2, -f / 2; P = -4.6
    with con(x, z):
        en('carpa'); caja(0, 0, 0, w - .1, .03, f - .1, 'lonac', lados='t'); caja(P, .03, F - 1.1, 1.6, .02, 1.4, 'cementoo', lados='t'); carpa(w, f, h, c, k, partes=['norte', 'oeste'], sogas=False, choque=False)
        en('carpa_techo'); carpa(w, f, h, c, k, puerta=1.7, px=P, cr=1.6, partes=['frente', 'techo', 'este'], choque=False)
        for (cx, cz, ww, ff) in ((0, N, w, .3), (a, 0, .3, f), (b, 0, .3, f), ((a + P - .85) / 2, F, P - .85 - a, .3), ((b + P + .85) / 2, F, b - P - .85, .3)): choca(cx, cz, ww, ff)
        en('carpa'); [caja(q, 0, 0, .1, h + c - .1, .1, 'fierroc') for q in (a + 3.6, b - 3.6)]; [redondo(q, 0, .12) for q in (a + 3.6, b - 3.6)]
        for i, q in enumerate((-7.2, -5.2, -3.2, -1.2)): catre(q, N + 1.35, 0, i, i in (0, 2)) if i != 3 else catre(q, N + 1.35, 0, None, True)
        LUGAR['catre'] = [*W(-1.2, N + 1.35)]; en('paciente'); 
        with con(-1.2, N + 1.35): tapado(1)
        en('carpa'); catre(.9, N + 1.35, 0, 2)
        for q in (2.3,): [caja(q, 0, N + .7 + i * .8, .05, 1.7, .74, 'celeste', giro=(-1) ** i * 18) for i in range(3)]; choca(q, N + 1.5, .3, 2.4) # el biombo
        catre(6.9, N + 1.35); LUGAR['cama'] = [*W(6.9, N + 1.35)]; en('dormido')
        with con(6.9, N + 1.35): tapado(0, sombrero=True)
        en('carpa'); mesa(5.6, N + .7, .7, .5); caja(5.6, .79, N + .7, .12, .2, .12, 'plastico'); mesa(4., N + .75, 1.9, .8); remedios(4., N + .75, 1.8) # al lado de la cama
        mesa(2.2, 2.2, 2.4, .9); LUGAR['frascos'] = [*W(2.2, 2.2)] # los tres frascos con agua
        for i, kk in enumerate(('plastico', 'verdem', 'vidrio')): tubo((1.5 + i * .7, .79, 2.2), (1.5 + i * .7, 1.12, 2.2), .12, .12, kk, 9, 'fierroc'); caja(1.5 + i * .7, .86, 2.33, .16, .1, .02, 'crema', lados='f')
        catre(-7.3, 2.6, 90, 3, True); mesa(6.8, 2.9, 2.2, .8); remedios(6.8, 2.9, 2.); [cajon(6.2 + i * 1.1, 1.3, elige(['blanco', 'madera']), azar(-8, 8)) for i in range(2)]
        q = -1.6; caja(q, 0, 3.6, .5, 1.1, .5, 'blanco'); tubo((q, 1.1, 3.6), (q, 1.6, 3.6), .2, .2, 'plastico', 9, 'azul'); cara([(q - .2, .55, 3.33), (q - .2, .95, 3.33), (q + .2, .95, 3.33), (q + .2, .55, 3.33)], 'crema'); caja(q, .8, 3.34, .5, .3, .03, 'crema', lados='bt'); choca(q, 3.6, .6, .6, alto=1.2); LUGAR['bebedero'] = [*W(q, 3.6)]
        for q in (-5.4, 0., 5.4): caja(q, 2.62, 0, .5, .12, .5, 'fierro'); caja(q, 2.56, 0, .4, .06, .4, 'luzc', lados='p'); luz(q, 2.3, .4, 'ffd090', 1.8, 7., 'adentro', .35)
        LUGAR['carpa'] = [*W(P, F + 1.)]; LUGAR['carpa_en'] = [*W(P, F - 1.6)]; LUGAR['medica'] = [*W(.2, N + 2.9)]; LUGAR['carpa_caja'] = [x, z, w / 2 - .05, f / 2 - .05, 0.]
        en('fijo')
def campamento():
    grande(); en('armazon'); ax, az, aw, af, ah, ac = -14., -26., 10., 6.4, 2.5, 1.4; LUGAR['armazon'] = [ax, az + af / 2 + 1.6]; K = 'cromo'
    with con(ax, az):
        for x in np.linspace(-aw / 2, aw / 2, 4): [tubo((x, 0, s * af / 2), (x, ah, s * af / 2), .05, .05, K, 5) for s in (-1, 1)]; [tubo((x, ah, s * af / 2), (x, ah + ac, 0), .045, .045, K, 5) for s in (-1, 1)]
        for y, q in ((ah, af / 2), (ah + ac, 0), (ah, -af / 2)): tubo((-aw / 2, y, q), (aw / 2, y, q), .045, .045, K, 5)
        en('lona'); carpa(aw, af, ah, ac, 'lonab', 1.6, -1.8, 1.8); hueco(-1.8, af, 1.6)
    en('frente')
    for x, z, w, f, h, c, k, px, cr in ((-34., -29., 8., 5.6, 2.3, 1.1, 'lonav', 1., None), (-1., -31.4, 7., 5., 2.2, 1., 'lonac', -.6, 1.7), (34., -28.6, 9., 6., 2.4, 1.2, 'lonav', -1.6, None), (47., -30., 7., 5.4, 2.3, 1.1, 'lonac', 0., 1.9), (-24.5, -31., 6.4, 5., 2.2, 1., 'lonac', .6, None)):
        with con(x, z): carpa(w, f, h, c, k, 1.4, px, cr); hueco(px, f, 1.4); luz(px, 1.6, f / 2 - 1., 'ffb868', .7, 5., 'fija', .3)
    en('fijo')
    for x, z in ((-12.6, -8.), (27.2, -7.4)): # la enfermería al aire libre: catres con toldo
        with con(x, z): [tubo((a * 3.2, 0, b * 2.), (a * 3.2, 2.5 if b < 0 else 2.1, b * 2.), .05, .05, 'fierroc', 5) for a in (-1, 1) for b in (-1, 1)]; [redondo(a * 3.2, b * 2., .1) for a in (-1, 1) for b in (-1, 1)]; en('techos'); cara([(-3.4, 2.1, 2.2), (3.4, 2.1, 2.2), (3.4, 2.5, -2.2), (-3.4, 2.5, -2.2)], 'lonac', u=(1, 0, 0)); en('fijo'); [catre(q, -.4, 0, e, s) for q, e, s in ((-2.1, 3, True), (0., None if x < 0 else 0, False), (2.1, 1, True))]; luz(0, 1.9, .6, 'ffd8a0', 1.1, 6., 'fija', .3)
    X, Z = 1., -16.4; LUGAR['camilla'] = [X, Z]
    with C._suelto(): en('camilla'); camilla(); en('camilla2'); camilla(); en('rollo'); rollo()
    en('fijo')
    guirnalda([(-41., -21.), (-33., -20.4), (-25., -20.8), (-17., -20.2), (-8.5, -20.8), (-.5, -20.2), (8., -19.), (17., -18.6), (26., -19.4), (35., -19.8), (43.6, -20.6), (50., -17.)]); guirnalda([(-22., -4.4), (-14., -3.6), (-5., -4.6), (4., -3.8), (13., -4.6), (22., -3.6), (31., -4.4), (40., -5.4)])
    for x, z, k, g, y in ((-20.2, -21.6, 'madera', 4, 0), (-20.4, -22.6, 'blanco', -6, 0), (-19.2, -22.2, 'blanco', 8, 0), (-20.2, -22., 'madera', 10, .7), (6., -21., 'verde', 0, 0), (7., -21.3, 'blanco', 6, 0), (6.5, -21.1, 'blanco', -8, .7), (27.6, -24.4, 'blanco', 4, 0), (28.6, -24.2, 'madera', -8, 0), (28., -24.3, 'verde', 12, .7), (41.2, -26.4, 'verde', 0, 0), (41.4, -25.4, 'verde', 10, 0), (-30.6, -10.4, 'madera', 20, 0), (50.6, -23.4, 'blanco', 88, 0), (50.8, -24.6, 'madera', 94, 0)): cajon(x, z, k, g, y)
    for x, z in ((-28.4, -26.4), (-27.7, -26.1), (6.2, -29.), (6.9, -28.6), (25.9, -27.), (39.6, -30.4), (-6.4, -28.8), (-20., -7.), (-19.3, -7.3)): bidon(x, z)
    generador(4.6, -24.2, 90); mesa(-26.6, -14.6, 2.6, .9, 8); remedios(-26.6, -14.6, 2.2); mesa(21.4, -14.8, 3., .9); remedios(21.4, -14.8, 2.8); mesa(33.6, -13., 2.2, .9, -10); caja(33.4, .79, -13., .5, .3, .3, 'verde'); tubo((33.6, 1.09, -13.), (33.7, 1.9, -13.), .012, .012, 'negro', 3); luz(33.4, 1.4, -12.6, '9affb0', .4, 3., 'titila', .3)
    [silla(x, z, g, 'azul') for x, z, g in ((-27.6, -13.4, 190), (-25.8, -13.2, 170), (20.4, -13.5, 185), (22.6, -13.4, 172), (33., -11.8, 160))]
    for x, z, g in ((9.4, -9., 10), (6.4, -7.8, 60), (9.6, -6.2, 170)): banco(x, z, g, 'madera') # la ronda del fuego
    tacho_fuego(8., -7.7); LUGAR['fuego'] = [8., -7.7]
    ambulancia(37.4, -16.6, 196); camion(24., -1.6, 8); LUGAR['auto'] = [46.6, -12.6, 62.]; choca(46.6, -12.6, 4.6, 2., 62., alto=1.8); luz(48.4, .9, -15.9, 'ffe0a0', 1.1, 6.5, 'fija', .8)
    for x, z in ((-40., 4.), (-36.4, 6.), (-31., 3.4)): caja(x, 0, z, .3, .03, .3, 'naranja'); tubo((x, .03, z), (x, .5, z), .12, .03, 'naranja', 7); redondo(x, z, .14, .5) # los conos de la pista
    LUGAR['avioneta'] = [-46.5, -11., 172.]; [choca(-46.5 + a, -11. + b, w, f, 0, alto=1.6) for a, b, w, f in ((0, 0, 9., 1.5), (-1.4, 0, 2.2, 11.))]
    with con(-1., -22.): tubo((0, 0, 0), (0, 6.4, 0), .06, .04, 'blanco', 6); redondo(0, 0, .12); [cara([(.05, 5.5 - i * .3, 0), (1.5, 5.4 - i * .3, .5), (1.5, 5.7 - i * .3, .5), (.05, 5.8 - i * .3, 0)], q) for i, q in enumerate(('celeste', 'blanco', 'celeste'))]
    # el portón por donde sale la camioneta, y lo demás cerrado
    for x, z, g in ((55.2, -40.4, 10), (58.6, -39.6, -14)): valla(x, z, g)
    choca(56.4, -41.4, 8, .6); choca(54.8, 40.4, 8, .8); [caja(51.4 + i * 1.05, 0, 40.2, 1., 2.4, .08, 'chapa') for i in range(7)]; [caja(54.2 + i * 1.05, 0, -46., 1., 2.4, .08, 'chapa') for i in range(5)]
    for x, z, n in ((-29., -23.6, 5), (30.4, -23.6, 6), (13.4, -14.4, 3)): bolsas(x, z, n)

def desgaste():
    """Por dónde pasan todos: el pasto se va pelando. Devuelve la tierra, de 0 a 1."""
    M, N = int(ANCHO * PM), int(FONDO * PM); im = Image.new('L', (M, N)); d = ImageDraw.Draw(im); E = lambda P: [((x - X0) * PM, (z - Z0) * PM) for x, z in P]
    for P, w, k in (([(-42, -14), (-30, -16), (-14, -19), (1, -17), (11.4, -18), (22, -16.5), (36, -14), (45, -15), (52, -30), (56, -40)], 2.6, 255), ([(11.4, -19), (11.4, -24)], 2.4, 255), ([(-14, -19), (-15.8, -23)], 2., 220), ([(-33, -17), (-33, -26)], 1.8, 220), ([(33, -15), (32.4, -26)], 1.8, 230), ([(-30, -15), (-18, -6), (6, -10), (8, -7.5), (14, -10), (28, -5), (44, -9)], 1.6, 200), ([(-1, -17), (-1.6, -28)], 1.6, 200), ([(46, -13), (47, -27)], 1.8, 220)): d.line(E(P), fill=k, width=int(w * PM), joint='curve')
    for x, z, r, k in ((8, -7.7, 3.2, 255), (46, -12, 4., 255), (-46, -11, 3., 170), (24, -1.6, 4.4, 170), (0, 0, 2., 120), (-52.5, 0, 4., 230), (52.5, 0, 4., 230)): d.ellipse(E([(x - r, z - r), (x + r, z + r)])[0] + E([(x - r, z - r), (x + r, z + r)])[1], fill=k)
    return gaussian_filter(np.array(im) / 255., 1.1 * PM)

if __name__ == '__main__':

    bpy.ops.wm.read_factory_settings(use_empty=True); texturas(); TAM['butaca'] = 104; carteles_()
    cancha = box(-58, -36.6, 58, 38.); nada = box(-900, -900, -890, -890)
    mascara, _, _ = C.tiende([('suelo_pasto', cancha, Y), ('suelo_losa', MARCO.difference(cancha), Y)], nada, cancha, False); cal()
    with alza(): estadio(); campamento()
    termina('gambarte', mascara); f = f'{RAIZ}/arte/suelo{SUF}.png'; a = np.array(Image.open(f)).astype(float); q = desgaste(); n = nube(mascara.shape, .9, 4); t = np.clip(q * 1.15 + n * .16 * (q > .03) + np.clip(nube(mascara.shape, 5., 9) - 1.7, 0, 1) * .5, 0, 1); p = mascara > .5
    a[..., 0] = np.where(p, t * 255, 255); a[..., 1] = np.where(p, np.clip(.16 + nube(mascara.shape, 4., 7) * .1, 0, .34) * (1 - np.clip(t * 1.6, 0, 1)) * 255, 0); a[..., 2] = np.where(p, np.clip(a[..., 2] - 60, 0, 90) * np.clip(t * 2, .2, 1), a[..., 2]); Image.fromarray(a.clip(0, 255).astype('u1'), 'RGBA').save(f, optimize=True)
