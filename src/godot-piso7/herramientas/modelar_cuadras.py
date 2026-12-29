"""Las cuatro cuadras del Centro entre el choque y el Hospital Central (Cap. 5, pedido de Cris del 2026-12-27: "no pueden ser iguales a nada que hayamos hecho,
porque no es un lugar por donde nadie haya pasado"), y la calle por donde viene la camioneta. De oeste a este:
   1. el cine, la galería, la Casa del Maestro y la casa de música    2. la obra, el almacén de suelas, la ferretería vieja y el mercado
   3. la plaza de la calesita y la escuela                    4. los remedios: farmacia, ortopedia, kiosco, cochería y pensión
Los lugares y los nombres son inventados. Sigue en la calle del hospital (modelar_cap5.py calle), que empieza en X1. Escribe lo mismo que ese archivo.
   MUESTRAS=48 python herramientas/modelar_cuadras.py      después: aligera.py y armar_malla.gd -- cuadras"""
from formas import *
from camioneta import camioneta
from autos import auto, micro
from modelar_cap5 import copa, planta, poste, cable, cruz, MADERA, HIERRO, ROJO, ORO, MUESTRAS
import espana, formas
from espana import bloque, balcon, _piedra, _chorrea, _reja, _arco, _balaustres

X0, X1 = -4460, 2420
CRUZAN = ((-3440, -3405, -3275, -3240), (-2600, -2565, -2435, -2400), (-780, -750, -620, -590), (210, 240, 370, 400), (1220, 1250, 1380, 1410), (2220, 2250, 2390, 2420))
CHOQUE, HASTA = -2340, 340 # LUGAR y CORRE, en scripts/asalto.gd: se va contra la plazoleta, del otro lado de la calle
PUERTAS = {'suelas': -335, 'ferre': -125, 'kiosco': 1790} # las de scripts/negocios.gd
PRENDE = (-4300, -3900, -2700, -2100, -1700, -1100, -500, 100, 700, 1300, 1900, 2200)
LUZ, NOCHE = (240, 186, 108), (30, 38, 50)
CEMENTO, CREMA, NEGRO = (150, 148, 142), (208, 194, 164), (24, 24, 28)
FRENTE = (0, 0, -1)
corta = lambda x: grupo(f'cuadra{int((x - X0) // 480)}')
F = [] # las luces que se hornean

def lado(k): return una(('lado', k), lambda: tex(90, 260, lambda r, d: (_piedra(r, 90, 260, osc(k, .86)), _chorrea(r, 90, 0, 120, osc(k, .9)))))
def vano(px, tinta, h=56, z=124):
    """La puerta abierta de un negocio al que se puede entrar, con la luz de adentro que cae en la vereda."""
    def p(r, d): [r(0, i * 5, 34, 5, osc(LUZ, .45 + .5 * math.sin(math.pi * min(1, (i + 2) / 11)))) for i in range(12)]; r(0, 0, 4, h, osc(tinta, .5)); r(30, 0, 4, h, osc(tinta, .5)); r(4, 38, 26, 2, osc(LUZ, .5)); r(18, 21, 9, 17, osc(LUZ, .42)); r(7, 28, 7, 10, osc(LUZ, .55)); d.polygon([(4, h), (9, 47), (26, 47), (30, h)], fill=osc(LUZ, .75))
    panel((px - 17, G - 3 - h, z - .7), (34, 0, 0), (0, h, 0), FRENTE, tex(34, h, p, .03), (.62, 0, 1, 0)); plano((px - 25, G - 3.4, z - 1), (50, 0, 0), (0, 0, -30), (0, -1, 0), (190, 140, 84), (.16, 0, 1, .2)); F.append(((px, G - 46, 96), 7000))
def rotulo(x, y, w, h, s, fondo, tinta, z, e=1, m=.12, borde=None):
    """Un cartel plano, con su marco."""
    caja(x, y, w, h, z - 2, z, osc(fondo, .6), f=tex(w, h, lambda r, d: (r(0, 0, w, h, borde or osc(fondo, .55)), r(1, 1, w - 2, h - 2, fondo), r(1, 1, w - 2, 1, osc(fondo, 1.4)), letrero(r, s, (w - largo(s, e)) // 2, (h - 7 * e) // 2, tinta, e)), .02), m=(m, .05, 1, 0))
def lampara(x, y, z, k=LUZ, n=3, e=1.6): torre(x, z, y - n * 2, y, n * .5, n, (70, 72, 72), 6, False); torre(x, z, y, y + n * 1.4, n, n * .6, k, 6, False, None, (e, 0, 0, 0))

# ---------- 1 y 2: el cine, la galería, la obra ----------
def cine(x, W=290, H=196):
    k, Y = CREMA, 68 # Y: lo que mide el hall
    def p(r, d):
        _piedra(r, W, H, k); [r(a, 24, 3, H - Y - 44, osc(k, .82)) for a in range(8, W, 9) if abs(a - W / 2) > 26]; [r(a + 3, 24, 1, H - Y - 44, osc(k, 1.12)) for a in range(8, W, 9) if abs(a - W / 2) > 26]
        for i, c in enumerate((1.2, .74, 1.1, .7)): r(0, i * 4, W, 4, osc(k, c))
        [(r(a, 46, 20, 62, osc(k, .7)), r(a + 2, 48, 16, 58, NOCHE), [r(a + 2, 48 + j, 16, 1, osc(k, .6)) for j in range(9, 58, 10)], r(a + 9, 48, 1, 58, osc(k, .6)), d.pieslice((a, 36, a + 19, 56), 180, 360, fill=osc(k, .7))) for a in (30, 66, W - 86, W - 50)] # ventanas altas y finas
        _chorrea(r, W, 18, 70, k); r(0, H - Y - 20, W, 20, osc(k, .7)); d.rectangle((44, H - Y, W - 45, H), fill=(0, 0, 0, 0)); r(0, H - 9, 44, 9, (72, 60, 58)); r(W - 44, H - 9, 44, 9, (72, 60, 58))
        for a in (8, W - 36): # las carteleras
            r(a, H - 60, 28, 44, ORO); r(a + 2, H - 58, 24, 40, elige([(96, 34, 40), (38, 60, 84)])); d.ellipse((a + 7, H - 52, a + 20, H - 38), fill=(206, 170, 130)); r(a + 9, H - 47, 9, 2, (20, 18, 22)); [r(a + 5, H - 32 + j * 4, 18 - j * 3, 2, (226, 210, 176)) for j in range(3)]
    bloque(x, W, H, tex(W, H, p, .035), lado(k)); cx = x + W / 2; caja(cx - 34, G - H - 17, 68, 16, 118, 150, osc(k, 1.08)); caja(cx - 20, G - H - 27, 40, 11, 118, 146, osc(k, 1.12)); m = (0, .3, 1, .2)
    # el hall: piso de granito, las puertas con manijas de bronce, la boletería y los afiches
    A, B_, ZF = x + 44, x + W - 45, 212; w = int(B_ - A)
    fo = tex(w, Y, lambda r, d: (r(0, 0, w, Y, (92, 40, 42)), r(0, 0, w, 4, ORO), [(r(a, 12, 26, 56, (58, 30, 28)), r(a + 3, 15, 20, 44, (34, 26, 30)), d.line([(a + 6, 52), (a + 16, 18)], fill=(74, 60, 62)), r(a + (21 if i % 2 else 3), 34, 2, 14, ORO)) for i, a in enumerate(range(14, w - 30, 28)) if abs(a + 13 - w / 2) > 26]), .03); panel((A, G - 3 - Y, ZF), (w, 0, 0), (0, Y, 0), FRENTE, fo, (.05, .15, 1, .2))
    da = tex(48, 44, lambda r, d: [r(a, b, 8, 11, ((150, 142, 130), (66, 54, 56))[(a // 8 + b // 11) % 2]) for a in range(0, 48, 8) for b in range(0, 44, 11)]); tile(da, A, B_, 124, ZF, G - 3.2, m); plano((A, G - 3 - Y, 124), (w, 0, 0), (0, 0, ZF - 124), (0, 1, 0), (196, 160, 110), (.2, 0, 1, 0))
    for q, s in ((A, 1), (B_, -1)): plano((q, G - 3 - Y, 124 if s > 0 else ZF), (0, 0, (ZF - 124) * s), (0, Y, 0), (s, 0, 0), (120, 58, 56), (0, .1, 1, .2))
    torre(cx, 176, G - 58, G - 3, 17, 17, (150, 104, 60), 10); torre(cx, 176, G - 50, G - 30, 17.4, 17.4, (255, 214, 150), 10, False, None, (.55, 0, 0, 0)); torre(cx, 176, G - 62, G - 56, 19, 19, ORO, 10) # la boletería, prendida y vacía
    # la marquesina: las letras sobre el vidrio blanco, con las que se cayeron, y los foquitos de abajo
    M_ = W - 60; za = 78; s = ('HOY', 'EL ULTIMO TURNO')
    def marq(r, d): r(0, 0, M_, 24, osc(ROJO, .8)); r(3, 3, M_ - 6, 18, (236, 226, 196)); letrero(r, s[0], 8, 9, (40, 34, 36)); letrero(r, s[1], (M_ - largo(s[1], 2)) // 2 + 10, 5, (150, 40, 38), 2); r((M_ - largo(s[1], 2)) // 2 + 74, 4, 11, 16, (236, 226, 196)); [r(a, 1, 2, 1, (255, 224, 150)) for a in range(2, M_, 6)]; [r(a, 22, 2, 1, (255, 224, 150)) for a in range(2, M_, 6)]
    caja(x + 30, G - 97, M_, 24, za, 124, osc(ROJO, .7), f=tex(M_, 24, marq, .02), m=(.5, 0, 1, 0)); foq = tex(M_, 44, lambda r, d: (r(0, 0, M_, 44, (70, 40, 36)), [r(a, b, 3, 3, (255, 226, 160) if azar(0, 1) < .7 else (90, 70, 56)) for a in range(4, M_, 11) for b in range(4, 44, 10)]), 0); panel((x + 30, G - 72.8, za), (M_, 0, 0), (0, 0, 124 - za), (0, 1, 0), foq, (.8, 0, 1, 0))
    # el cartel de punta: CINE, con dos letras quemadas
    for q, sg in ((cx - 5, -1), (cx + 5, 1)):
        T = una('cine', lambda: tex(34, 104, lambda r, d: (r(0, 0, 34, 104, (110, 28, 34)), r(1, 1, 32, 102, (72, 20, 28)), [letrero(r, c, (34 - largo(c, 3)) // 2, 5 + i * 25, (255, 120, 90) if i in (0, 3) else (96, 46, 46), 3) for i, c in enumerate('CINE')]), 0)); panel((q, G - 202, 122 if sg < 0 else 88), (0, 0, -34 * -sg), (0, 104, 0), (sg, 0, 0), T, (.7, 0, 1, 0))
    caja(cx - 5, G - 202, 10, 104, 88, 122, (170, 48, 44), m=(.35, 0, 1, 0)); F.extend((((cx, G - 60, 100), 26000), ((cx, G - 46, 170), 9000)))
def galeria(x, W=180, H=214):
    """El pasaje: un arco alto y, adentro, el piso en damero, las vidrieras de los dos lados y el techo de vidrio, que se van para el fondo."""
    k = (170, 178, 172); A, HA, ZF = 104, 108, 700; a0 = (W - A) // 2
    def p(r, d):
        _piedra(r, W, H, k); [r(a, 0, 5, H - HA - 14, osc(k, 1.14)) for a in range(6, W, 24)]; [(r(a + 7, y, 15, 26, (44, 58, 66)), r(a + 7, y, 15, 1, osc(k, .6)), r(a + 7, y + 13, 15, 1, osc(k, .7)), azar(0, 1) < .3 and r(a + 7, y, 15, azar(6, 24), (170, 160, 136))) for a in range(6, W - 20, 24) for y in (14, 48)]
        r(0, 82, W, 18, (34, 58, 70)); letrero(r, 'GALERIA', (W - largo('GALERIA', 2)) // 2, 84, (222, 214, 180), 2); _arco(r, d, a0, H - HA, A, HA, (0, 0, 0, 0), osc(k, 1.2), 6); d._image.paste((0, 0, 0, 0), (a0, H - HA + A // 2, a0 + A, H)); _chorrea(r, W, 0, 50, k)
        [r(q, H - 60, 24, 46, (40, 44, 48)) or r(q + 2, H - 58, 20, 42, (72, 60, 50)) for q in (7, W - 31)]
    bloque(x, W, H, tex(W, H, p, .035), lado(k), prof=60); A0, A1 = x + a0 - 4, x + a0 + A + 4
    dam = tex(56, 80, lambda r, d: [r(a, b, 14, 10, ((186, 178, 160), (64, 58, 60))[(a // 14 + b // 10) % 2]) for a in range(0, 56, 14) for b in range(0, 80, 10)]); tile(dam, A0, A1, 124, ZF, G - 3.2, (0, .3, 1, .2))
    def tiendas(r, d):
        r(0, 0, 144, 112, (124, 116, 104))
        for i, (c, s) in enumerate((((120, 46, 52), 'MODAS'), ((44, 80, 92), 'DISCOS'))): q = i * 72; r(q + 4, 44, 64, 11, c); letrero(r, s, q + 8, 46, (230, 220, 196)); r(q + 4, 57, 44, 48, (30, 34, 42)); [r(q + 8 + j * 13, 72, 8, 32, elige([(150, 130, 112), (110, 62, 66), (84, 96, 112)])) or r(q + 10 + j * 13, 65, 4, 6, (190, 160, 136)) for j in range(3)]; r(q + 51, 57, 17, 55, (72, 78, 82)); [r(q + 51, 58 + j, 17, 1, (48, 52, 56)) for j in range(0, 54, 4)]
        r(0, 40, 144, 2, osc((124, 116, 104), .6)); [r(j, 0, 5, 112, (150, 142, 126)) for j in (0, 70, 139)]
    T = tex(144, 112, tiendas, .03)
    for z in range(130, ZF, 144): costado(T, A0, G - 115, z, min(z + 144, ZF), 1, (0, .1, 1, .3)); costado(T, A1, G - 115, z, min(z + 144, ZF), -1, (0, .1, 1, .3))
    vi = tex(56, 40, lambda r, d: (r(0, 0, 56, 40, (58, 80, 96)), [r(a, 0, 2, 40, (40, 44, 46)) for a in range(0, 56, 14)], r(0, 0, 56, 2, (40, 44, 46)), r(9, 12, 6, 20, (92, 116, 128)))); [panel((A0 + a, G - 115, z), (56, 0, 0), (0, 0, 40), (0, 1, 0), vi, (.1, 0, 1, 0)) for z in range(124, ZF, 40) for a in (0, 56)]
    fo = tex(112, 112, lambda r, d: (r(0, 0, 112, 112, (40, 36, 40)), r(36, 48, 40, 64, (232, 176, 104)), r(50, 66, 11, 46, (40, 30, 30)), d.ellipse((51, 58, 60, 68), fill=(40, 30, 30))), .02); panel((A0, G - 115, ZF), (112, 0, 0), (0, 112, 0), FRENTE, fo, (.5, 0, 1, 0)) # al fondo, contra la luz, un maniquí
    [lampara(x + W / 2, G - 104, z) for z in (190, 480)]; F.extend((((x + W / 2, G - 90, 190), 12000), ((x + W / 2, G - 60, 640), 14000)))
def obra(x, W=200):
    """Una obra parada: el tapial con afiches y, atrás, los pisos de hormigón pelado, los puntales y la grúa."""
    HO = (138, 134, 126); ZA, ZB = 176, 330; lo = tex(W, 10, lambda r, d: (r(0, 0, W, 10, HO), r(0, 0, W, 1, osc(HO, 1.2)), r(0, 8, W, 2, osc(HO, .6)), [r(a, 0, 1, 10, osc(HO, .86)) for a in range(0, W, 22)]))
    for i in range(5):
        y = G - 62 - i * 52; caja(x + 4, y, W - 8, 9, ZA, ZB, HO, f=lo, fs=(0, 0, W - 8, 9))
        for a in (10, 68, 126, 182): caja(x + a, y - (43 if i < 4 else 24), 8, 43 if i < 4 else 24, ZA + 6, ZA + 16, osc(HO, .94)); caja(x + a, y - (43 if i < 4 else 14), 8, 43 if i < 4 else 14, ZB - 20, ZB - 10, osc(HO, .7))
        if i == 4: [tubo((x + a + q, y - 40, ZA + 10), (x + a + q, y - 20, ZA + 10), .7, (120, 74, 52)) for a in (10, 68, 126, 182) for q in (1, 4, 7)]
        elif i % 2 == 0: [tubo((x + a, y - 43, ZA + 30), (x + a + azar(-3, 3), y, ZA + 30), .9, (150, 116, 76)) for a in range(26, W - 14, 15)]
        else: red = una('red', lambda: tex(60, 42, lambda r, d: [r(a, b, 2, 2, (72, 112, 84)) for a in range(0, 60, 3) for b in range(0, 42, 3) if azar(0, 1) < .86], 0)); [panel((x + 14 + a, y - 43, ZA + 2), (60, 0, 0), (0, 42, 0), FRENTE, red, (0, 0, 1, .2)) for a in (0, 60)]
    plano((x, G - 3, ZB + 40), (W, 0, 0), (0, 0, -(ZB - 84)), (0, -1, 0), (112, 98, 80)); plano((x, G - 230, ZB + 40), (W, 0, 0), (0, 230, 0), FRENTE, (46, 48, 58))
    GX = x + 156; AM = (206, 160, 52); [tubo((GX + a, G - 420, 250 + b), (GX + a, G - 3, 250 + b), 1.6, AM) for a in (0, 12) for b in (0, 12)]; [tubo((GX, G - 3 - i * 14, 250), (GX + 12, G - 17 - i * 14, 250), .9, AM) for i in range(29)]
    PO = [((206, 196, 172), (130, 50, 46), 'CIRCO'), ((52, 92, 120), (226, 214, 180), 'VOTE'), ((196, 160, 60), (50, 40, 44), 'BAILE')]
    def tapial(r, d):
        [r(a, azar(0, 3), 12, 50, osc((132, 100, 68), azar(.8, 1.12))) for a in range(0, W, 13)]; r(0, 12, W, 2, osc(MADERA, .7)); r(0, 38, W, 2, osc(MADERA, .7))
        for i, a in enumerate(range(10, W - 60, 36)): f, t, s = PO[i % 3]; r(a, 9, 32, 32, f); letrero(r, s, a + (32 - largo(s)) // 2, 13, t); d.ellipse((a + 10, 23, a + 21, 34), fill=t); i % 2 and d.polygon([(a + 20, 9), (a + 32, 9), (a + 32, 26)], fill=osc((132, 100, 68), .9)) # uno roto
        d.rectangle((W - 34, 4, W - 8, 50), fill=(0, 0, 0, 0)); r(W - 36, 0, 2, 50, osc(MADERA, .6)); r(W - 8, 0, 2, 50, osc(MADERA, .6))
    panel((x, G - 53, 122), (W, 0, 0), (0, 50, 0), FRENTE, tex(W, 50, tapial, .04), (0, .03, 1, .5)); rotulo(x + 60, G - 72, 64, 15, 'PELIGRO', (206, 160, 52), (40, 34, 30), 121); lampara(x + W - 20, G - 58, 140, (255, 120, 60), 3, 2.); F.append(((x + W - 20, G - 50, 130), 12000))
    caja(x + W - 96, G - 24, 34, 21, 84, 108, (170, 70, 48)); [caja(x + W - 92 + i * 9, G - 28 - i % 2 * 3, 8, 6, 86, 104, (160, 88, 66)) for i in range(3)] # un volquete con ladrillos

# ---------- 1 y 2: la casa de música, la Casa del Maestro, el almacén de suelas, la ferretería vieja, el mercado ----------
def musica(x, W=180, H=150):
    """La casa de música (Alem 102 en el mapa). No hay fotos: el frente es inventado. Está cerrada, con los instrumentos en la vidriera."""
    k, VI = (104, 122, 128), (34, 30, 34); GU = [(186, 112, 52), (150, 62, 40), (206, 160, 92), (96, 54, 34)]
    def guitarra(r, d, a, b, c): r(a + 3, b, 2, 17, (60, 40, 28)); r(a + 2, b - 3, 4, 4, (40, 28, 22)); d.ellipse((a + 1, b + 13, a + 7, b + 20), fill=c); d.ellipse((a, b + 18, a + 8, b + 28), fill=c); d.ellipse((a + 3, b + 18, a + 5, b + 20), fill=(30, 20, 18))
    def p(r, d):
        _piedra(r, W, H, k); _chorrea(r, W, 10, 60, k); r(0, 0, W, 5, osc(k, 1.3)); r(0, 5, W, 2, osc(k, .55))
        for a in (18, 70, 122): r(a - 2, 16, 44, 36, CREMA); r(a, 18, 40, 32, NOCHE); r(a + 19, 18, 2, 32, CREMA); r(a, 33, 40, 1, CREMA)
        r(8, 60, W - 16, 24, (30, 34, 62)); r(8, 60, W - 16, 1, (90, 96, 150)); letrero(r, 'MUSICA', (W - largo('MUSICA', 2)) // 2, 66, (232, 206, 140), 2)
        for a in (12, 98): r(a - 2, H - 62, 74, 52, MADERA); r(a, H - 60, 70, 46, VI); r(a, H - 60, 70, 2, osc(VI, .5)); [guitarra(r, d, a + 4 + i * 13, H - 54 + i % 2 * 3, GU[(i + a) % 4]) for i in range(3)]
        r(56, H - 34, 22, 8, (70, 72, 80)); r(56, H - 26, 2, 12, (70, 72, 80)); r(76, H - 26, 2, 12, (70, 72, 80)); [r(57 + i * 3, H - 33, 2, 4, (226, 224, 214)) for i in range(7)] # el teclado
        for a, n in ((140, 13), (154, 9)): d.ellipse((a, H - 16 - n * 1.3, a + n, H - 15), fill=(156, 44, 40)); r(a, H - 16 - n * .7, n, 1, (206, 200, 186)) # los tambores
        for a in (12, 98): [r(a + q, H - 60, 1, 46, (92, 96, 100)) for q in range(5, 70, 11)] # la reja
        r(84, H - 62, 14, 62, osc(k, .6)); r(85, H - 60, 12, 60, (60, 40, 32)); r(87, H - 56, 8, 26, (36, 40, 50))
    bloque(x, W, H, tex(W, H, p, .04), lado(k)); caja(x - 3, G - H - 5, W + 6, 5, 114, 220, osc(k, 1.2)); lampara(x + W / 2, G - 92, 108); tubo((x + W / 2, G - 98, 124), (x + W / 2, G - 98, 107), .8, HIERRO); F.append(((x + W / 2, G - 80, 100), 8000))
def maestro(x, W=230, H=186):
    """La Casa del Maestro (Alem 184 en el mapa). No hay fotos: el frente es inventado. Dos pisos, con la entrada en el medio y un balcón."""
    k, LA = (196, 176, 138), (128, 72, 56); cx = W // 2
    def p(r, d):
        _piedra(r, W, H, k); _chorrea(r, W, 12, 60, k); r(0, 0, W, 6, osc(k, 1.2)); r(0, 6, W, 2, osc(k, .55)); r(0, 86, W, 4, osc(k, 1.15)); r(0, 90, W, 2, osc(k, .55)); r(0, H - 22, W, 22, osc(k, .66)); r(0, H - 22, W, 1, osc(k, 1.1))
        for a in (0, 74, W - 84, W - 10): r(a, 8, 10, H - 30, osc(k, 1.08)); r(a + 10, 8, 1, H - 30, osc(k, .62))
        for a in (26, 172):
            r(a - 3, 26, 38, 52, CREMA); r(a, 29, 32, 49, NOCHE); r(a + 15, 29, 2, 49, CREMA); r(a, 45, 32, 1, CREMA); r(a - 5, 78, 42, 3, osc(k, 1.2))
            r(a - 3, 106, 38, 48, CREMA); r(a, 109, 32, 45, (50, 46, 44)); [r(a + q, 109, 1, 45, (120, 116, 108)) for q in range(3, 32, 5)]; r(a, 130, 32, 1, (120, 116, 108))
        r(172, 29, 15, 49, osc(LUZ, .72)); r(172, 45, 15, 1, CREMA) # una luz, arriba
        for a in (cx - 26, cx + 6): r(a, 28, 20, 50, CREMA); r(a + 2, 30, 16, 48, NOCHE); r(a + 9, 30, 1, 48, CREMA)
        r(cx - 56, 93, 112, 14, (40, 58, 74)); r(cx - 56, 93, 112, 1, (100, 126, 146)); letrero(r, 'CASA DEL MAESTRO', (W - largo('CASA DEL MAESTRO', 1)) // 2, 97, (236, 222, 180))
        _arco(r, d, cx - 18, 114, 36, H - 114, (58, 38, 30), CREMA); r(cx - 1, 126, 2, H - 126, (30, 20, 16)); [r(a, b, 11, 16, LA) for a in (cx - 14, cx + 3) for b in (136, 158)]
        r(96 - 12, 128, 9, 13, (176, 146, 84)); r(85, 130, 7, 1, (90, 70, 40)); r(85, 133, 5, 1, (90, 70, 40)) # la placa de bronce
    bloque(x, W, H, tex(W, H, p, .04), lado(k)); caja(x - 3, G - H - 7, W + 6, 7, 113, 220, osc(k, 1.12)); balcon(x + cx - 34, G - H + 84, 68, CREMA, sale=12)
    [caja(x + cx - 24 - i * 4, G - 3 - 3 * (2 - i), 48 + i * 8, 3 * (2 - i), 112 - i * 5, 124, (170, 164, 150)) for i in (0, 1)] # los escalones
    for a in (cx - 27, cx + 27): lampara(x + a, G - 62, 116)
    tubo((x + 60, G - H + 72, 122), (x + 60, G - H + 30, 92), .8, (150, 150, 146)) # el mástil, sin bandera
    F.extend([((x + cx, G - 66, 92), 12000)])
def suelas(x, W=170, H=134):
    """El almacén de suelas (Alem 252 en el mapa, pedido de Cris del 2026-12-29). No hay fotos: el frente es inventado. Una casa baja de principios de siglo,
    revocada, con la cornisa, el cartel pintado y los cueros en la vidriera."""
    k, VI = (170, 136, 96), (48, 34, 26); CU = [(150, 92, 52), (120, 68, 40), (178, 124, 76), (92, 54, 36)]; px = int(PUERTAS['suelas'] - x)
    def suela(r, d, a, b, c): d.ellipse((a, b, a + 6, b + 9), fill=c); r(a + 2, b + 7, 3, 4, c); d.ellipse((a + 1, b + 9, a + 5, b + 14), fill=osc(c, .8))
    def p(r, d):
        _piedra(r, W, H, k); _chorrea(r, W, 14, 60, k); r(0, 0, W, 5, osc(k, 1.25)); r(0, 5, W, 2, osc(k, .5)); r(0, 13, W, 2, osc(k, .7)); [r(a, 7, 5, 6, osc(k, 1.12)) for a in range(4, W, 14)] # los dentículos
        for a in (0, W - 12): r(a, 15, 12, H - 15, osc(k, 1.1)); r(a + (12 if not a else -1), 15, 1, H - 15, osc(k, .6)); [r(a + 1, b, 10, 1, osc(k, .72)) for b in range(24, H, 11)]
        r(16, 20, W - 32, 34, (52, 30, 22)); r(18, 22, W - 36, 30, (92, 44, 30)); r(18, 22, W - 36, 1, (150, 84, 54)); letrero(r, 'SUELAS', (W - largo('SUELAS', 2)) // 2, 25, (240, 214, 150), 2); letrero(r, 'CUEROS Y HORMAS', (W - largo('CUEROS Y HORMAS', 1)) // 2, 42, (220, 186, 128))
        for a, e in ((16, px - 38), (px + 22, W - px - 38)): # las dos vidrieras
            r(a - 2, H - 60, e + 4, 48, MADERA); r(a, H - 58, e, 42, VI); r(a, H - 58, e, 2, osc(VI, .5)); r(a, H - 30, e, 2, (110, 74, 46)); r(a, H - 12, e, 9, osc(k, .6))
            for i in range(int(e // 13)): c = elige(CU); r(a + 2 + i * 13, H - 56, 10, 13, c); d.polygon([(a + 2 + i * 13, H - 44), (a + 11 + i * 13, H - 44), (a + 7 + i * 13, H - 38)], fill=c); r(a + 2 + i * 13, H - 56, 10, 1, osc(c, 1.4)) # los cueros colgados
            for i in range(int(e // 8)): suela(r, d, a + 1 + i * 8, H - 28 - 1 + 1, osc(elige(CU), 1.2))
            d.line([(a + 3, H - 18), (a + 13, H - 57)], fill=(120, 116, 112))
    bloque(x, W, H, tex(W, H, p, .04), lado(k)); caja(x - 3, G - H - 6, W + 6, 6, 114, 220, osc(k, 1.15)); vano(PUERTAS['suelas'], (92, 44, 30))
    [torre(PUERTAS['suelas'] + 40 + i * 9, 113, G - 24 + i * 3, G - 3, 3.6, 3.8, CU[i], 8) for i in range(3)] # los rollos de suela, en la vereda
    # el cartel en banderola: una suela de chapa
    ba = tex(20, 40, lambda r, d: (d.ellipse((1, 0, 18, 22), fill=(206, 154, 92)), r(5, 14, 10, 12, (206, 154, 92)), d.ellipse((4, 22, 16, 39), fill=(168, 112, 62)), d.ellipse((4, 3, 15, 18), outline=(120, 74, 44))), 0); panel((x + W - 26, G - 104, 100), (20, 0, 0), (0, 40, 0), FRENTE, ba, (.16, 0, 1, 0)); tubo((x + W - 28, G - 105, 100), (x + W - 4, G - 105, 100), .7, HIERRO); tubo((x + W - 16, G - 105, 100), (x + W - 16, G - 105, 124), .7, HIERRO)
    lampara(x + W / 2, G - H + 14, 108); tubo((x + W / 2, G - H + 8, 124), (x + W / 2, G - H + 8, 107), .8, HIERRO); F.append(((x + W / 2, G - H + 26, 100), 9000))
def ferreteria(x, W=190, H=126):
    """Un galpón viejo de chapa acanalada, con el frente pintado a mano."""
    k = (120, 134, 124); OX = (142, 84, 54); px = int(PUERTAS['ferre'] - x)
    def p(r, d):
        d.polygon([(0, 40), (W / 2, 0), (W, 40), (W, H), (0, H)], fill=k); [r(a, max(0, 40 - (a if a < W / 2 else W - a) * 80 / W) + 1, 1, H, osc(k, (.8, 1.14)[a // 3 % 2])) for a in range(0, W, 3)]
        for _ in range(46): a, b = azar(0, W - 8), azar(34, H - 10); r(a, b, azar(2, 9), azar(3, 16), osc(OX, azar(.8, 1.15))) # el óxido
        r(14, 34, W - 28, 24, (204, 188, 150)); r(14, 34, W - 28, 2, (96, 74, 50)); r(14, 56, W - 28, 2, (96, 74, 50)); letrero(r, 'FERRETERIA', (W - largo('FERRETERIA', 2)) // 2, 39, (36, 70, 62), 2)
        for a, e in ((10, px - 34), (px + 26, W - px - 36)): r(a - 2, H - 54, e + 4, 40, MADERA); r(a, H - 52, e, 36, (50, 42, 34)); [(r(a + 5 + i * 12, H - 50, 2, 15, (150, 104, 62)), r(a + 2 + i * 12, H - 50, 8, 3, (160, 166, 172)), r(a + 3 + i * 12, H - 26, 8, 9, elige([ROJO, (60, 108, 170), (226, 190, 80)]))) for i in range(int((e - 4) // 12))]
    T = tex(W, H, p, .04); panel((x, G - H - 3, 124), (W, 0, 0), (0, H, 0), FRENTE, T, (0, .1, 1, .6)); ch = tex(90, 60, lambda r, d: [r(a, 0, 3, 60, osc(k, (.7, .96)[a // 3 % 2])) for a in range(0, 90, 3)])
    for s in (-1, 1): a, b = (x, x + W / 2) if s < 0 else (x + W / 2, x + W); ya, yb = (G - H + 37, G - H - 3) if s < 0 else (G - H - 3, G - H + 37); cara((a, ya, 260), (b, yb, 260), (a, ya, 121), (b, yb, 121), (s * .4, -.9, 0), ch, (0, .15, 1, .5))
    vano(PUERTAS['ferre'], (36, 70, 62)); [tubo((x + 24 + i * 5, G - 44 + i, 118), (x + 20 + i * 7, G - 3, 104), .9, (150, 110, 70)) for i in range(4)]; caja(x + W - 44, G - 20, 30, 17, 98, 118, (150, 154, 156), m=(0, .3, 1, .2)); lampara(x + W / 2, G - H + 34, 112); tubo((x + W / 2, G - H + 28, 124), (x + W / 2, G - H + 28, 110), .9, HIERRO); F.append(((x + W / 2, G - H + 44, 104), 9000))
def mercado(x, W=240, H=150):
    """El mercado: el abanico de hierro y vidrio arriba, y tres arcos abiertos a los puestos, con sus lamparitas colgadas y los ganchos."""
    k = (176, 134, 92); VE = (54, 82, 70); ZF = 330; B3 = [(12, 64), (88, 64), (164, 64)]
    def p(r, d):
        _piedra(r, W, H, k); [r(0, y, W, 1, osc(k, .84)) for y in range(4, H, 10)]; cx = W // 2; d.pieslice((cx - 62, 8, cx + 62, 132), 180, 360, fill=VE); d.pieslice((cx - 57, 13, cx + 57, 127), 180, 360, fill=(64, 78, 80))
        for i, a in enumerate(np.linspace(math.pi, math.tau, 11)): d.line([(cx, 70), (cx + 57 * math.cos(a), 70 + 57 * math.sin(a))], fill=VE)
        [d.arc((cx - q, 70 - q, cx + q, 70 + q), 180, 360, fill=VE) for q in (20, 38)]; [d.polygon([(cx + q * math.cos(a), 70 + q * math.sin(a)) for q, a in ((22, a0), (36, a0), (36, a0 + .28), (22, a0 + .28))], fill=NOCHE) for a0 in (3.5, 4.1, 5.0, 5.6)] # los vidrios que faltan
        r(0, 68, W, 18, VE); letrero(r, 'MERCADO', (W - largo('MERCADO', 2)) // 2, 70, (240, 214, 140), 2); r(0, 0, W, 3, osc(k, 1.25)); _chorrea(r, W, 0, 60, k)
        for a, w in B3: _arco(r, d, a, 88, w, 62, (0, 0, 0, 0), osc(k, 1.18), 4); d._image.paste((0, 0, 0, 0), (a, 88 + w // 2, a + w, H))
        r(0, H - 6, 12, 6, (70, 60, 56)); r(76, H - 6, 12, 6, (70, 60, 56)); r(152, H - 6, 12, 6, (70, 60, 56)); r(228, H - 6, 12, 6, (70, 60, 56))
    bloque(x, W, H, tex(W, H, p, .035), lado(k), prof=30); da = tex(60, 40, lambda r, d: [r(a, b, 10, 10, osc((150, 146, 136), azar(.86, 1.08))) for a in range(0, 60, 10) for b in range(0, 40, 10)]); tile(da, x, x + W, 124, ZF, G - 3.2, (0, .4, 1, .2)); plano((x, G - 68, 154), (W, 0, 0), (0, 0, ZF - 154), (0, 1, 0), (52, 48, 46))
    fo = tex(W, 66, lambda r, d: (r(0, 0, W, 66, (190, 190, 180)), [r(a, 0, 1, 66, (150, 152, 146)) for a in range(0, W, 8)], [r(0, b, W, 1, (150, 152, 146)) for b in range(0, 66, 8)], [r(azar(0, W), azar(10, 60), azar(3, 14), azar(2, 9), (112, 44, 38)) for _ in range(12)])); panel((x, G - 69, ZF), (W, 0, 0), (0, 66, 0), FRENTE, fo)
    for q, s in ((x, 1), (x + W, -1)): plano((q, G - 69, 124 if s > 0 else ZF), (0, 0, (ZF - 124) * s), (0, 66, 0), (s, 0, 0), (150, 146, 132))
    CO = [(196, 70, 50), (222, 160, 50), (92, 132, 62), (150, 90, 130), (206, 196, 150)]
    def puesto(c): return tex(58, 26, lambda r, d: (r(0, 0, 58, 26, MADERA), r(0, 11, 58, 1, osc(MADERA, .6)), [d.ellipse((a, b, a + 5, b + 5), fill=osc(c[(a // 15) % len(c)], azar(.7, 1.1))) for b in (1, 5) for a in range(1, 54, 4)], [r(a, 13, 1, 13, osc(MADERA, .7)) for a in range(6, 58, 10)]))
    for a, z, c in ((14, 170, CO[:3]), (92, 190, CO[2:]), (168, 168, CO[1:4]), (40, 262, CO), (140, 266, CO[::-1])): caja(x + a, G - 27, 58, 24, z, z + 26, MADERA, f=puesto(c)); lampara(x + a + 29, G - 58, z + 8); tubo((x + a + 29, G - 68, z + 8), (x + a + 29, G - 62, z + 8), .6, NEGRO)
    tubo((x + 84, G - 62, 230), (x + 156, G - 62, 230), .9, HIERRO); res = tex(14, 34, lambda r, d: (d.ellipse((1, 4, 12, 33), fill=(142, 58, 52)), [r(3, 9 + i * 4, 8, 1, (214, 190, 170)) for i in range(5)], r(6, 0, 1, 5, (170, 172, 172))), 0); [panel((x + 92 + i * 20, G - 62, 230), (14, 0, 0), (0, 34, 0), FRENTE, res, (0, .2, 1, .2)) for i in range(3)]
    [caja(x + a, G - h, 18, h - 3, 96, 112, (150, 112, 70), f=una('cajon', lambda: tex(18, 12, lambda r, d: [r(0, b, 18, 3, osc((168, 126, 80), azar(.85, 1.1))) for b in (0, 4, 8)]))) for a, h in ((-2, 15), (0, 27), (78, 15), (154, 15), (230, 15))]; F.extend([((x + a, G - 50, 156), 24000) for a in (43, 121, 197)] + [((x + a, G - 50, 250), 20000) for a in (70, 170)])

# ---------- 3: la plaza de la calesita y la escuela ----------
def plaza(x, W=430):
    """Abierta hasta el fondo: los senderos, los bancos, el prócer sin placa, las hamacas y la calesita, que todavía da vueltas."""
    ZF = 760; PA, SE = (78, 92, 56), (164, 150, 122)
    def suelo(r, d):
        r(0, 0, W, 212, PA); [r(azar(0, W), azar(0, 210), azar(4, 22), azar(1, 3), osc(elige([PA, PA, (118, 104, 62)]), azar(.82, 1.14))) for _ in range(620)]; q = lambda px, z: (px, (ZF - z) / 3)
        d.polygon([q(150, 124), q(280, 124), q(262, ZF), q(168, ZF)], fill=SE); d.polygon([q(0, 330), q(W, 330), q(W, 410), q(0, 410)], fill=SE); d.ellipse((*q(120, 470), *q(310, 270)), fill=SE); d.ellipse((*q(4, 340), *q(150, 160)), fill=osc(SE, .92)); [r(azar(100, 330), azar(0, 210), azar(2, 6), 1, osc(SE, azar(.8, 1.1))) for _ in range(120)]; [r(azar(0, W), azar(0, 210), 3, 1, elige([(150, 108, 58), (170, 126, 60)])) for _ in range(160)]
    panel((x, G - 3, ZF), (W, 0, 0), (0, 0, 124 - ZF), (0, -1, 0), tex(W, 212, suelo, .03), (0, .1, 1, .3))
    CA = espana.casas(); [panel((x - 130 + i * 150, G - T[3] * 1.1, ZF), (150, 0, 0), (0, T[3] * 1.1, 0), FRENTE, T, (0, 0, 1, .3)) for i, T in enumerate((CA[0], CA[2], CA[1], CA[3], CA[0]))]
    # el pedestal: un busto al que le falta la cabeza
    MA = (190, 184, 170); caja(x + 178, G - 12, 74, 9, 330, 400, osc(MA, .8)); caja(x + 188, G - 20, 54, 9, 340, 390, osc(MA, .9)); caja(x + 200, G - 66, 30, 47, 352, 378, MA, f=tex(30, 47, lambda r, d: (r(0, 0, 30, 47, MA), r(5, 12, 20, 14, osc(MA, .72)), r(4, 11, 1, 1, NEGRO), r(25, 11, 1, 1, NEGRO), r(8, 30, 14, 2, (120, 40, 40)), r(11, 34, 9, 1, (120, 40, 40))))); caja(x + 197, G - 70, 36, 4, 349, 381, osc(MA, 1.08)); panel((x + 202, G - 88, 364), (26, 0, 0), (0, 18, 0), FRENTE, tex(26, 18, lambda r, d: (d.ellipse((1, 5, 24, 26), fill=(86, 100, 92)), r(10, 0, 6, 8, (86, 100, 92)), r(9, 0, 8, 1, (130, 146, 136)), r(12, 10, 1, 8, (60, 72, 66)))))
    # los bancos, los faroles de globo y las hamacas
    ba = tex(56, 24, lambda r, d: (r(0, 0, 56, 4, (124, 92, 60)), r(0, 6, 56, 4, (112, 82, 54)), r(0, 13, 56, 3, (140, 104, 68)), [r(a, 0, 3, 24, (48, 52, 50)) for a in (5, 48)]), 0)
    for a, z in ((96, 142), (286, 142), (110, 420), (270, 420)): panel((x + a, G - 27, z), (56, 0, 0), (0, 24, 0), FRENTE, ba, (0, .15, 1, .3)); caja(x + a, G - 14, 56, 2, z - 10, z, (132, 98, 64))
    for a, z, p in ((142, 150, 1), (290, 230, 1), (142, 470, 0), (290, 520, 1)): torre(x + a, z, G - 74, G - 3, 1.4, 3, (40, 54, 48), 6, False); torre(x + a, z, G - 86, G - 74, 4, 6, (255, 226, 170) if p else (150, 152, 146), 8, True, None, (1.5 if p else 0, 0, 0 if p else 1, 0)); p and F.append(((x + a, G - 80, z), 17000))
    HX, HZ = x + 352, 196; VE = (150, 60, 52); [(tubo((HX + a, G - 62, HZ), (HX + a - 9, G - 3, HZ - 12), 1.3, VE), tubo((HX + a, G - 62, HZ), (HX + a + 9, G - 3, HZ + 12), 1.3, VE)) for a in (-34, 34)]; tubo((HX - 34, G - 62, HZ), (HX + 34, G - 62, HZ), 1.5, VE)
    for i, a in enumerate((-15, 15)):
        antes = formas._g[0]; grupo(f'hamaca{i}'); [tubo((HX + a + s, G - 62, HZ), (HX + a + s, G - 19, HZ), .6, (120, 122, 120)) for s in (-6, 6)]; caja(HX + a - 8, G - 19, 16, 2, HZ - 5, HZ + 5, (170, 120, 60)); grupo(antes); MOV[f'hamaca{i}'] = (HX + a, G - 62, HZ)
    calesita(x + 76, 250); T = copa(110, 128, (74, 88, 50)); [planta(T, x + a, z, e) for a, z, e in ((24, 330, 1.05), (330, 380, 1.1), (400, 560, 1.2), (150, 640, 1.1), (408, 300, .9))]
    # el puesto de diarios, en la vereda
    di = tex(56, 58, lambda r, d: (r(0, 0, 56, 58, (52, 92, 78)), r(0, 0, 56, 10, (36, 64, 56)), letrero(r, 'DIARIOS', 8, 2, (230, 216, 170)), [r(3 + i * 10, 14 + j * 14, 8, 11, elige([(206, 196, 172), (170, 70, 60), (70, 110, 150), (220, 180, 80)])) for i in range(5) for j in range(3)], r(0, 55, 56, 3, (30, 44, 40)))); caja(x + 336, G - 61, 56, 58, 88, 114, (52, 92, 78), f=di); caja(x + 332, G - 64, 64, 4, 78, 118, (36, 64, 56))
def calesita(x, z, R_=50, H=58):
    """La calesita: gira entera (scripts/calle.gd). Doce gajos, seis caballitos colgados y el eje con espejos."""
    antes = formas._g[0]; grupo('calesita'); MOV['calesita'] = (x, G, z); P = lambda a, q, h: (x + math.cos(a) * q, G - h, z + math.sin(a) * q); n = 12; RA = [liso(k) for k in ((176, 52, 48), (222, 206, 160))]
    cb = tex(26, 22, lambda r, d: (d.ellipse((4, 7, 20, 14), fill=(214, 206, 190)), d.polygon([(17, 9), (21, 1), (25, 5), (20, 11)], fill=(214, 206, 190)), d.line([(18, 3), (15, 8)], fill=(130, 60, 50), width=2), d.line([(6, 13), (2, 20)], fill=(190, 182, 166), width=2), d.line([(17, 13), (22, 18)], fill=(190, 182, 166), width=2), r(9, 5, 7, 4, (170, 60, 56)), d.line([(4, 9), (0, 15)], fill=(130, 60, 50), width=2), r(22, 4, 1, 1, NEGRO)), 0)
    for i in range(n):
        a, b = i / n * math.tau, (i + 1) / n * math.tau; m = (a + b) / 2; N = (math.cos(m), -.5, math.sin(m)); T = RA[i % 2]
        cara(P(a, 3, H + 24), P(b, 3, H + 24), P(a, R_ + 5, H + 4), P(b, R_ + 5, H + 4), N, T, (.12, 0, 1, .1)); cara(P(a, R_ + 5, H + 4), P(b, R_ + 5, H + 4), P(a, R_ + 5, H - 5), P(b, R_ + 5, H - 5), (N[0], 0, N[2]), RA[1 - i % 2], (.2, 0, 1, 0)); cara(P(a, 0, 9), P(b, 0, 9), P(a, R_, 9), P(b, R_, 9), (0, -1, 0), liso((130, 96, 64)), (0, .15, 1, .2)); cara(P(a, R_, 9), P(b, R_, 9), P(a, R_, 3), P(b, R_, 3), (N[0], 0, N[2]), RA[i % 2])
        cara(P(a, 9, H + 4), P(b, 9, H + 4), P(a, 9, 9), P(b, 9, 9), (N[0], 0, N[2]), liso(((150, 170, 176), (190, 150, 76))[i % 2]), (.05, .4, 1, 0))
        f = P(a, R_ + 4, H - 2); torre(f[0], f[2], f[1], f[1] + 3, 1.6, 1.6, (255, 214, 130), 4, False, None, (1.6 if i % 4 else 0, 0, 0, 0))
        if i % 2 == 0: q = P(a, R_ * .72, 0); tubo((q[0], G - H - 6, q[2]), (q[0], G - 9, q[2]), .8, ORO); h = 16 + (i % 4) * 4; t = (-math.sin(a), 0, math.cos(a)); panel((q[0] - t[0] * 13, G - h - 22, q[2] - t[2] * 13), (t[0] * 26, 0, t[2] * 26), (0, 22, 0), (math.cos(a), 0, math.sin(a)), cb, (.08, .1, 1, .1))
    grupo(antes); F.append(((x, G - 40, z - 62), 14000))
def escuela(x, W=390, H=168):
    k, ZF = (190, 158, 116), 196; LA = (150, 82, 62)
    def p(r, d):
        _piedra(r, W, H, k); r(0, 0, W, 6, osc(k, 1.2)); [r(0, y, W, 34, LA) or [r(a + 1, y + b + 1, 7, 2, osc(LA, azar(.86, 1.14))) for b in range(0, 34, 4) for a in range(-(b // 4 % 2) * 4, W, 9)] for y in (62, H - 34)]
        for y in (20, 84):
            for i, a in enumerate(range(12, W - 40, 42)):
                if abs(a + 17 - W / 2) < 44: continue
                r(a - 2, y - 2, 38, 44, CREMA); r(a, y, 34, 40, (40, 52, 62)); [r(a + q, y, 1, 40, CREMA) for q in (11, 22)]; [r(a, y + q, 34, 1, CREMA) for q in (13, 26)]
                if i % 3 != 1: [(d.ellipse((a + 3 + j * 11, y + 27, a + 7 + j * 11, y + 31), fill=c), r(a + 4 + j * 11, y + 31, 3, 6, c), r(a + 2 + j * 11, y + 32, 7, 1, c)) for j, c in enumerate(((206, 90, 70), (226, 190, 90), (110, 160, 180)))] # la guirnalda de muñequitos de papel
                elif y > 50: r(a, y, 34, 40, NOCHE); d.polygon([(a + 4, y + 8), (a + 16, y + 2), (a + 28, y + 14), (a + 20, y + 34), (a + 8, y + 28)], fill=(12, 14, 20)) # el vidrio roto
        c = W // 2; r(c - 44, 0, 88, H, osc(k, 1.08)); r(c - 44, 10, 88, 20, (214, 200, 168)); letrero(r, 'ESCUELA', c - largo('ESCUELA', 2) // 2, 13, (70, 44, 38), 2); r(c - 26, 44, 52, 44, CREMA); r(c - 24, 46, 48, 40, (52, 66, 76)); [r(c - 24 + q, 46, 1, 40, CREMA) for q in (12, 24, 36)]; r(c - 30, H - 70, 60, 70, (44, 34, 32)); r(c - 28, H - 68, 27, 68, (92, 62, 44)); r(c + 1, H - 68, 27, 68, (92, 62, 44)); [r(q, H - 62, 19, 26, (34, 40, 46)) for q in (c - 24, c + 5)]; _chorrea(r, W, 6, 40, k)
    bloque(x, W, H, tex(W, H, p, .035), lado(k), z=ZF); pt = tex(98, 72, lambda r, d: (r(0, 0, 98, 72, (150, 140, 126)), [r(a, 0, 1, 72, osc((150, 140, 126), .8)) for a in range(0, 98, 14)], [r(0, a, 98, 1, osc((150, 140, 126), .8)) for a in range(0, 72, 12)], d.arc((20, 12, 78, 60), 0, 360, fill=(206, 200, 180)))); tile(pt, x, x + W, 124, ZF, G - 3.2, (0, .2, 1, .3)); c = x + W / 2
    [caja(c - 46 + i * 5, G - 3 - (i + 1) * 4, 92 - i * 10, 4, ZF - 34 + i * 10, ZF, osc(CREMA, .92)) for i in range(3)]; [torre(c + a, ZF - 18, G - 88, G - 15, 5, 5.6, osc(CREMA, 1.04), 8) for a in (-40, 40)]; caja(c - 50, G - 98, 100, 10, ZF - 28, ZF, CREMA)
    # la barricada de pupitres, la reja baja y el mástil
    pu = tex(20, 20, lambda r, d: (r(0, 0, 20, 4, (170, 126, 78)), r(1, 4, 2, 16, (70, 100, 96)), r(17, 4, 2, 16, (70, 100, 96)), r(2, 10, 16, 2, (70, 100, 96))), 0)
    for i in range(11): a, h, g = c - 38 + (i * 29) % 70, (i // 4) * 15, azar(-.5, .5); u = np.array((math.cos(g), math.sin(g), 0)) * 20; v = np.array((-math.sin(g), math.cos(g), 0)) * 20; panel((a, G - 36 - h, ZF - 40 - i % 3 * 3), u, v, FRENTE, pu, (0, .1, 1, .2))
    re = tex(72, 30, lambda r, d: (_reja(r, 0, 0, 71, 24, 5, (44, 78, 72)), r(0, 24, 72, 6, osc(k, .9))), 0)
    for a in (*range(int(x), int(c) - 60, 72), *range(int(c) + 60, int(x) + W - 20, 72)): w = min(72, x + W - a) if a > c else min(72, c - 50 - a); panel((a, G - 33, 126), (w, 0, 0), (0, 30, 0), FRENTE, re, (0, .1, 1, .2), (0, 0, w, 30))
    MX = x + 62; torre(MX, 150, G - 176, G - 3, .9, 2, (170, 172, 170), 6, False); ba = tex(34, 24, lambda r, d: (r(0, 0, 34, 8, (120, 160, 196)), r(0, 8, 30, 8, (216, 212, 200)), r(0, 16, 25, 7, (120, 160, 196)), d.ellipse((13, 10, 17, 14), fill=(220, 176, 80)), d.polygon([(34, 0), (28, 5), (34, 8)], fill=(0, 0, 0, 0))), 0); cara((MX + 1, G - 138, 150), (MX + 32, G - 130, 146), (MX + 1, G - 114, 150), (MX + 27, G - 108, 146), FRENTE, ba, (0, 0, 1, .1)) # a media asta
    F.append(((c, G - 80, ZF - 60), 9000)); lampara(c, G - 88, ZF - 14)

# ---------- 4: la cuadra de los remedios ----------
def farmacia(x, W=170, H=182):
    k = (196, 200, 190); VE = (50, 140, 92)
    def p(r, d):
        _piedra(r, W, H, k); [(r(a, y, 34, 30, osc(k, .74)), r(a + 2, y + 2, 30, 26, NOCHE), [r(a + 2, y + 3 + j, 30, 1, (150, 156, 150)) for j in range(0, int(azar(4, 26)), 2)], r(a - 2, y + 30, 38, 3, osc(k, 1.12))) for a in (14, 68, 122) for y in (16, 60)]; r(0, 0, W, 4, osc(k, 1.2)); _chorrea(r, W, 4, 60, k)
        r(0, H - 78, W, 20, osc(VE, .6)); r(2, H - 76, W - 4, 16, VE); letrero(r, 'FARMACIA', (W - largo('FARMACIA', 2)) // 2, H - 75, (232, 240, 226), 2); r(0, H - 58, W, 58, osc(k, .8)); r(6, H - 54, 96, 46, (24, 30, 32)); r(6, H - 54, 96, 46, (24, 30, 32))
        [r(8 + j * 9, H - 24 - (j * 7) % 9, 7, 5, elige([(210, 210, 200), (92, 140, 170), (190, 84, 70)])) for j in range(9) if j % 3]; [r(6, H - 54 + j, 96, 2, (128, 134, 134)) for j in range(0, 20, 3)]; d.polygon([(30, H - 36), (48, H - 26), (66, H - 38), (80, H - 34), (80, H - 40), (30, H - 40)], fill=(128, 134, 134)) # la persiana, levantada a palancazos
        r(112, H - 54, 46, 54, osc(k, .5)); [r(114, H - 52 + j, 42, 2, (120, 126, 126)) for j in range(0, 52, 3)]; r(118, H - 40, 34, 20, (226, 220, 200)); letrero(r, 'NO HAY', 120, H - 37, (150, 40, 36)); letrero(r, 'NADA', 124, H - 28, (150, 40, 36))
    bloque(x, W, H, tex(W, H, p, .03), lado(k)); cz = tex(44, 44, lambda r, d: (r(14, 0, 16, 44, (40, 120, 76)), r(0, 14, 44, 16, (40, 120, 76)), r(17, 3, 10, 38, (130, 255, 180)), r(3, 17, 38, 10, (130, 255, 180))), 0)
    antes = formas._g[0]; grupo('cruz-verde'); caja(x + 104, G - 142, 44, 44, 96, 99, (30, 70, 50), f=cz, m=(1.2, 0, 0, 0)); grupo(antes); MOV['cruz-verde'] = (x + 126, G - 120, 97); tubo((x + 126, G - 120, 99), (x + 126, G - 120, 124), 1.2, HIERRO)
    [plano((x + 14 + azar(0, 90), G - 3.3, azar(84, 120)), (azar(3, 7), 0, 0), (0, 0, -azar(2, 5)), (0, -1, 0), elige([(210, 210, 200), (92, 140, 170), (190, 84, 70)]), (0, 0, 1, 0)) for _ in range(16)]; F.append(((x + 126, G - 118, 70), 9000))
def ortopedia(x, W=150, H=166):
    k = (134, 112, 128); PI_ = (206, 170, 140)
    def p(r, d):
        _piedra(r, W, H, k); [_arco(r, d, a, 20, 26, 60, NOCHE, osc(k, 1.3)) for a in (18, 62, 106)]; r(0, 0, W, 5, osc(k, 1.3)); _chorrea(r, W, 5, 50, k); r(0, H - 74, W, 18, (40, 34, 48)); letrero(r, 'ORTOPEDIA', (W - largo('ORTOPEDIA', 2)) // 2, H - 72, (224, 200, 160), 2)
        r(6, H - 52, 104, 44, ORO); r(8, H - 50, 100, 40, (92, 78, 62)); r(8, H - 50, 100, 10, (112, 94, 70))
        for i, a in enumerate((14, 28, 42)): r(a, H - 42, 6, 20, PI_); r(a, H - 24, 6, 9, PI_); r(a, H - 17, 11, 4, PI_); r(a, H - 26, 6, 2, (90, 80, 78)) # las piernas
        d.ellipse((60, H - 48, 70, H - 37), fill=PI_); r(58, H - 37, 14, 22, (214, 208, 196)); r(62, H - 43, 2, 1, NEGRO); r(66, H - 43, 2, 1, NEGRO); d.ellipse((80, H - 28, 98, H - 11), outline=(170, 172, 176)); r(82, H - 34, 14, 3, (50, 60, 90)); r(82, H - 44, 3, 12, (50, 60, 90)); [d.line([(a, H - 11), (a + 5, H - 46)], fill=(170, 130, 84)) for a in (52, 74)]
        r(118, H - 54, 26, 54, osc(k, .5)); r(121, H - 51, 20, 51, (72, 50, 42)); r(124, H - 47, 14, 26, (44, 50, 56))
    bloque(x, W, H, tex(W, H, p, .035), lado(k), m=(0, .1, 1, .4)); lampara(x + 58, G - 60, 114); F.append(((x + 58, G - 44, 100), 8000))
def kiosquito(x, W=120, H=96):
    k = (206, 160, 60); px = int(PUERTAS['kiosco'] - x); CO = [(200, 60, 48), (232, 178, 62), (60, 108, 170), (226, 222, 206), (84, 140, 80), (190, 92, 150)]
    def p(r, d):
        r(0, 0, W, H, k); r(0, 0, W, 24, (170, 44, 50)); r(0, 23, W, 2, osc(k, .5)); letrero(r, 'KIOSCO', (W - largo('KIOSCO', 2)) // 2, 5, (246, 230, 180), 2); r(0, H - 8, W, 8, osc(k, .5))
        for a, e in ((5, px - 26), (px + 21, W - px - 26)): r(a, 32, e, 52, (60, 44, 40)); [r(a + 2 + i * 6, 36 + j * 12, 5, 8, elige(CO)) for i in range(int((e - 3) // 6)) for j in range(4)]
        [r(azar(2, W - 8), azar(26, H - 10), 6, 5, elige(CO)) for _ in range(9)]
    bloque(x, W, H, tex(W, H, p, .03), lado(k), prof=60); vano(PUERTAS['kiosco'], (150, 46, 42)); caja(x + 4, G - H - 16, W - 8, 13, 110, 122, (60, 70, 96), f=tex(W - 8, 13, lambda r, d: (r(0, 0, W - 8, 13, (44, 60, 110)), letrero(r, '24 HORAS', 26, 3, (230, 230, 220))), .02), m=(.5, 0, 1, 0)); caja(x + 6, G - 34, 16, 31, 96, 112, (190, 210, 220), f=tex(16, 31, lambda r, d: (r(0, 0, 16, 31, (60, 110, 170)), r(2, 16, 12, 12, (190, 210, 220))))); F.append(((x + W / 2, G - H - 10, 90), 7000))
def cocheria(x, W=190, H=190):
    """La funeraria: mármol negro, columnas y tres cajones en la vidriera, con las velas prendidas."""
    k = (76, 72, 78)
    def p(r, d):
        _piedra(r, W, H, k); [d.line([(azar(0, W), azar(0, H)), (azar(0, W), azar(0, H))], fill=osc(k, 1.2)) for _ in range(9)]; r(0, 0, W, 8, osc(k, 1.35)); r(0, 8, W, 3, osc(k, .5)); r(0, 34, W, 24, osc(k, .6)); letrero(r, 'COCHERIA', (W - largo('COCHERIA', 3)) // 2, 36, (255, 214, 130), 3); [(r(a, 72, 22, 34, osc(k, .5)), r(a + 2, 74, 18, 30, (66, 48, 66)), r(a + 10, 74, 1, 30, osc(k, .5))) for a in (18, 60, 108, 150)]
        d.rectangle((14, H - 60, 128, H - 12), fill=(0, 0, 0, 0)); r(12, H - 62, 119, 2, ORO); r(12, H - 12, 119, 2, ORO); r(140, H - 64, 38, 64, ORO); r(142, H - 62, 34, 62, (40, 26, 26)); r(146, H - 56, 12, 40, (70, 44, 40)); r(161, H - 56, 12, 40, (70, 44, 40))
    bloque(x, W, H, tex(W, H, p, .025), lado(k), m=(0, .35, 1, .2)); A, B_ = x + 14, x + 129; plano((A, G - 63, 168), (B_ - A, 0, 0), (0, 50, 0), FRENTE, (84, 28, 40)); plano((A, G - 15, 168), (B_ - A, 0, 0), (0, 0, -44), (0, -1, 0), (60, 40, 40)); [plano((q, G - 63, 124 if s > 0 else 168), (0, 0, 44 * s), (0, 50, 0), (s, 0, 0), (70, 26, 36)) for q, s in ((A, 1), (B_, -1))]; plano((A, G - 63, 124), (B_ - A, 0, 0), (0, 0, 44), (0, 1, 0), (50, 40, 40))
    cj = tex(60, 13, lambda r, d: (r(0, 0, 60, 13, (112, 70, 44)), r(0, 0, 60, 2, (156, 106, 68)), [r(a, 6, 6, 1, ORO) for a in (8, 27, 46)], r(0, 11, 60, 2, (70, 42, 30)))); [caja(x + a, G - 15 - h, 60, 13, z, z + 16, (112, 70, 44), f=cj, m=(0, .3, 1, .1)) for a, h, z in ((22, 13, 134), (62, 26, 148))]; caja(x + 58, G - 29, 68, 14, 146, 164, (70, 26, 36))
    for a in (20, 90, 122): torre(x + a, 132, G - 30, G - 15, 1.2, 1.4, (226, 220, 200), 6); torre(x + a, 132, G - 34, G - 30, .3, 1.1, (255, 220, 130), 5, False, None, (2.4, 0, 0, 0))
    for a in (4, 132): torre(x + a + 3, 118, G - 74, G - 3, 5, 5, (110, 104, 106), 8, True, None, (0, .4, 1, .1))
    F.extend((((x + 40, G - 38, 128), 5000), ((x + 108, G - 38, 128), 5000)))
def pension(x, W=180, H=222):
    """La pensión de los que tenían a alguien internado: las sábanas atadas cuelgan de las ventanas."""
    k = (168, 122, 104)
    def p(r, d):
        _piedra(r, W, H, k); r(0, 0, W, 6, osc(k, 1.2)); [r(0, y, W, 3, osc(k, 1.16)) for y in (74, 146)]; _chorrea(r, W, 6, 80, k)
        for y in (24, 94):
            for i, a in enumerate((12, 54, 96, 138)): r(a - 3, y - 3, 32, 50, osc(k, 1.2)); r(a, y, 26, 46, (196, 150, 86) if (i, y) == (2, 24) else NOCHE); [r(a + q, y, 8, 46, (72, 96, 92)) or [r(a + q, y + j, 8, 1, (50, 70, 68)) for j in range(1, 46, 3)] for q in ((0, 18) if i % 2 else (0,))]
        [r(a, 166, 30, 40, (40, 46, 50)) or _reja(r, a, 166, 30, 40, 5) for a in (10, 134)]; r(66, 152, 48, 70, osc(k, 1.2)); r(70, 156, 40, 66, (30, 24, 26)); r(70, 156, 18, 66, (86, 60, 46)); r(74, 160, 11, 24, (40, 46, 50)); r(0, H - 10, W, 10, osc(k, .55))
        for i, a in enumerate((62, 146)): # las sábanas anudadas
            y = 70 + i * 30; [(d.polygon([(a - 4 + math.sin(j) * 2, y + j * 15), (a + 5 + math.sin(j) * 2, y + j * 15), (a + 2 + math.sin(j + 1) * 2, y + 14 + j * 15), (a - 1 + math.sin(j + 1) * 2, y + 14 + j * 15)], fill=osc((206, 200, 186), 1 - j * .03)), r(a - 1 + math.sin(j + 1) * 2, y + 13 + j * 15, 3, 3, (150, 144, 132))) for j in range(6 - i)]
    bloque(x, W, H, tex(W, H, p, .035), lado(k)); [balcon(x + a, G - H + y + 43, 34, osc(k, .9), sale=9) for a in (8, 92) for y in (24, 94)]; T = tex(16, 78, lambda r, d: (r(0, 0, 16, 78, (40, 70, 100)), [letrero(r, c, (16 - largo(c)) // 2, 4 + i * 10, (240, 226, 190)) for i, c in enumerate('PENSION')])); caja(x + 42, G - 150, 16, 78, 100, 103, (30, 50, 74), f=T, m=(.45, 0, 1, 0)); tubo((x + 50, G - 140, 103), (x + 50, G - 140, 124), 1, HIERRO); F.append(((x + 50, G - 112, 84), 7000)); lampara(x + 90, G - 76, 114); F.append(((x + 90, G - 66, 100), 7000))

# ---------- la calle ----------
MOV = {}
def cuadras():
    nuevo(2712); MOV.clear(); F.clear(); ASF, VER, HO = (70, 72, 80), (144, 140, 134), (150, 146, 138)
    def asfalto(r, d):
        r(0, 0, 480, 150, ASF); [r(azar(0, 470), azar(0, 148), azar(4, 26), azar(1, 3), osc(ASF, azar(.86, 1.12))) for _ in range(420)]; [r(a, 72, 46, 3, (196, 190, 168)) for a in range(20, 480, 96)]
        for _ in range(4): x, y = azar(0, 460), azar(8, 140); [r(x + i * 3, y + math.sin(i * azar(.6, 1.4)) * 3, 4, 1, (46, 48, 54)) for i in range(int(azar(6, 18)))]
        [r(azar(0, 440), y, azar(20, 60), 2, osc(ASF, .8)) for y in (30, 38, 104, 112) for _ in range(3)]; [r(azar(0, 470), azar(0, 148), 5, 2, elige([(196, 188, 170), (122, 96, 62), (92, 104, 58)])) for _ in range(24)]
    AS = [tex(480, 150, asfalto) for _ in range(2)]
    vereda = tex(480, 54, lambda r, d: (r(0, 0, 480, 54, VER), [r(a, b, 11, 8, osc(VER, azar(.88, 1.08))) for a in range(0, 480, 12) for b in range(0, 54, 9)], [r(a, b, 5, 4, osc(VER, .74)) for a in range(6, 480, 24) for b in range(4, 54, 18)], [r(azar(0, 470), azar(0, 50), azar(4, 14), 2, osc(VER, azar(.7, .95))) for _ in range(50)]))
    espana.suelo_del_centro(corta, X0, X1, [c[1:3] for c in CRUZAN], AS, espana.piedra_bola(), vereda, (0, .16, 1, .3), (0, .3, 1, .3), (0, .05, 1, .3))
    # la calle por donde viene la camioneta: pasa rápido, así que se repiten cinco frentes
    T_ = [('sesenta', 190, (164, 158, 150), 'REPUESTOS', (44, 60, 96)), ('deco', 178, (186, 164, 130), 'TINTORERIA', (96, 48, 90)), ('ladrillo', 200, (142, 82, 66), None, (60, 60, 70)), ('casona', 170, (150, 164, 156), 'MUEBLES', (120, 76, 40)), ('deco', 164, (158, 150, 164), None, (60, 60, 70))]
    for a, b, o in ((X0, -3440, (0, 3, 2, 1, 4)), (-3240, -2600, (2, 1, 0, 3)), (-2220, -1620, (1, 0, 4, 3, 2))):
        x = a; i = 0
        while x < b - 40: e, w, k, s, t = T_[o[i % len(o)]]; i += 1; corta(x); (repite(('frente', e, k), lambda: espana.edificio(0, w, e, k, s, t, luz=True), x, 0) if x + w <= b else espana.edificio(x, b - x, 'sesenta', (150, 146, 140), None)); x += w
    corta(-2300); musica(-2400); corta(-1500); cine(-1620); corta(-1240); galeria(-1330); corta(-1000); maestro(-1150); corta(-850); espana.edificio(-920, 140, 'casona', (158, 120, 104), None)
    corta(-500); obra(-590); corta(-300); suelas(-390); corta(-120); ferreteria(-220); corta(60); mercado(-30); corta(600); plaza(400); corta(1000); escuela(830)
    corta(1450); farmacia(1410); corta(1640); ortopedia(1580); corta(1790); kiosquito(1730); corta(1900); cocheria(1850); corta(2100); pension(2040)
    # las calles que cruzan. A la última le falta el lado derecho: ahí empieza la manzana del hospital
    PL = [espana.platano_alto() for _ in range(3)]; VERDE, CASAS = [copa(140, 160, k) for k in ((66, 86, 48), (110, 98, 52))], espana.casas()
    for i, (c, der, medio) in enumerate(zip(CRUZAN, (214, 214, 214, 760, 214, None), (None, None, 'verde', None, 'electrico', None))):
        copas = ([(PL, 230, 1., 310)], [(VERDE, 220, .95, 350)] if der else []) if i % 2 else ([(VERDE, 230, .95, 320)], [(PL, 220, 1., 300)])
        espana.cruza(corta, ASF, *c, izq=(214, 214, 414, 424, 414, 214)[i], der=der, casas_=CASAS, copas=copas, moja=.16, lleno=(.6, .3, .8, .5, .7, .4)[i], medio=medio); F.extend([espana.lamparon(c[1] - 10, 340, 34), espana.lamparon(c[2] + 10, 760, -34)] if der else [espana.lamparon(c[1] - 10, 340, 34)])
        if i in (2, 4): espana.semaforo(c[2] + 9)
    corta(2204); espana.esquina(2204, 'ALEM', 'SALTA')
    # los árboles de la vereda (ninguno adelante de lo que hay que ver), los postes y los cables
    corta(CHOQUE)
    for i, x in enumerate((-4380, -4210, -4040, -3860, -3690, -3520, -3160, -3000, -2830, -2680, -2340, -2190, -2030, -1880, -1660, -1444, -1290, -1010, -610, -232, 424, 640, 836, 1206, 1570, 1846, 2034)): corta(x); planta(PL[i % 3], x, 62, azar(.92, 1.08))
    P = [x for x in range(-4300, X1, 200) if not any(a - 6 < x < b + 6 for _, a, b, _ in CRUZAN)]
    for x in P: corta(x); poste(x, 78, 128, x in PRENDE)
    for a, b in zip(P, P[1:]): corta(a); cable((a, G - 124, 78), (b, G - 124, 78)); cable((a, G - 117, 80), (b, G - 117, 80), 11)
    # lo que quedó tirado
    for x, z, n, k, g, ro, ca in ((-3960, 30, 'argo', None, 0, 0, 0), (-3080, 28, 'dos07', None, math.pi, 0, 0), (-2150, 30, 'chata', None, .05, 0, 0), (-1530, 30, 'bora', (96, 100, 108), math.pi, 0, 0), (-1960, 28, 'corola', None, 0, 0, 0), (-1040, 28, 'dos07', (150, 60, 52), .5, 1, 0), (-480, 30, 'etio', (196, 190, 176), math.pi - .08, 1, 0), (560, 28, 'ciento', None, .12, 1, 2), (1060, 28, 'argo', (60, 84, 110), -.4, 1, 0), (1500, 30, 'bora', None, math.pi, 0, 0), (2110, 28, 'furgon', (34, 34, 40), 0, 0, 0)):
        corta(x); auto(x, z, k, n, roto=bool(ro), giro=g, m=(0, .25, 1, .3), carga=ca)
    con = tex(62, 36, lambda r, d: (r(0, 0, 62, 36, (52, 96, 66)), r(0, 0, 62, 5, (72, 122, 84)), [r(a, 7, 2, 27, (38, 72, 50)) for a in range(6, 62, 12)], r(21, 14, 20, 9, (206, 206, 190)), r(0, 33, 62, 3, (30, 36, 34))))
    for x in (-1330, 152, 1920): corta(x); caja(x, G - 38, 62, 36, 18, 42, (52, 96, 66), f=con)
    bol = tex(30, 18, lambda r, d: (d.ellipse((0, 4, 18, 20), fill=(34, 34, 40)), d.ellipse((12, 2, 29, 20), fill=(44, 44, 52)), d.line([(6, 7), (4, 14)], fill=(84, 84, 96)), d.line([(20, 5), (18, 13)], fill=(96, 96, 108))), 0)
    for x, z in ((-1350, 16), (-1250, 26), (-560, 44), (130, 22), (222, 16), (800, 44), (1470, 44), (1900, 22), (1992, 16)): corta(x); planta(bol, x, z, 1.1, (0, .1, 1, 0))
    # la última defensa: bolsas de arena y caballetes en la bocacalle, antes de los remedios
    bo = tex(26, 11, lambda r, d: (d.ellipse((0, 0, 25, 10), fill=(150, 132, 96)), d.ellipse((2, 1, 22, 7), fill=(170, 152, 112)), r(24, 4, 2, 3, (110, 96, 70))), .04); [panel((x + a * 22 + (h % 2) * 11, G - 11 - h * 9, z - h), (26, 0, 0), (0, 11, 0), (0, -.3, -.95), bo, (0, .05, 1, .4)) for x, z, n in ((1262, 60, 5),) for h in range(4) for a in range(n - h) if corta(x) is None]
    va = tex(64, 34, lambda r, d: (r(0, 0, 64, 5, (226, 220, 206)), [r(a, 0, 8, 5, ROJO) for a in range(0, 64, 16)], r(0, 14, 64, 5, (226, 220, 206)), [r(a + 8, 14, 8, 5, ROJO) for a in range(0, 64, 16)], r(4, 0, 3, 34, HIERRO), r(57, 0, 3, 34, HIERRO)), 0)
    for x, z in ((-690, 74), (300, 40), (1350, 66), (2300, 74)): corta(x); planta(va, x, z, 1, (0, 0, 1, 0))
    grupo('arbol-choque'); planta(PL[0], CHOQUE + 56, 14 - HASTA, 1.12); MOV['arbol-choque'] = (CHOQUE + 56, G, 14 - HASTA); MOV.update(camioneta(-3000, 6, 'auto')); MOV.update(camioneta(CHOQUE, 38 - HASTA, 'chocado', rota=True, giro=-.36))
    luces = F + [((x, G - 116, 50), 26000) for x in PRENDE if x in P]
    guarda('cuadras', [('', (46, 50, 40), luces, None, True)], 2048, 2048, lambda k, p: .44 if p[:, 2].min() < 300 else .2, MUESTRAS, tuple(MOV), MOV)

if __name__ == '__main__': cuadras()
