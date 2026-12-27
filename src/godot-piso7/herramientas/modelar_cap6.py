"""Los dos lugares del Cap. 6, "Mateo 27:52-53": el Centro con lluvia (la vereda del edificio Gómez, el toldo del café, las calles que cruzan, la Basílica de San
Francisco de afuera y el paredón del convento) y la basílica por dentro (la nave, la sacristía y el patio de la campana).
   MUESTRAS=48 python herramientas/modelar_cap6.py centro | basilica      después: aligera.py y armar_malla.gd -- NOMBRE
La basílica está copiada de las fotos que mandó Cris (25/12/2026): por fuera, en la esquina, rosada con molduras crema, los tres arcos, el rosetón y la escalinata
que da la vuelta; por dentro, los pilares, el púlpito y el retablo dorado. En las fotos el retablo está al fondo de la nave; acá se lo ve de frente, a la
derecha, porque la cámara va de costado. La sacristía y el patio con la campana son inventados; el cuadro de 1861 es el que mandó Cris.
Las x son las de scripts/centro.gd y scripts/basilica.gd; todo lo que se juega va en z = 0."""
import os, sys
from PIL import Image
from modelar_cap5 import *
import espana
from formas import _g # en qué grupo se está

SALMON, CREMA, ACEITUNA, LILA = (204, 138, 118), (212, 200, 176), (170, 168, 126), (170, 160, 168)
PIEDRA, LADR, MARMOL, NOGAL = (196, 178, 148), (146, 92, 72), (206, 204, 198), (84, 56, 38)

def ladrillos(w, h, k, manchas=6):
    def p(r, d):
        r(0, 0, w, h, osc(k, .72)); [r(a + 1, y + 1, 11, 4, osc(k, azar(.86, 1.1))) for y in range(0, h, 6) for a in range(-(y // 6 % 2) * 6, w, 12)]
        for _ in range(manchas): x = azar(0, w); [r(x + azar(-1, 1), i * 4, azar(2, 5), 4, osc(k, .7)) for i in range(int(azar(3, max(4, h / 8))))]
    return tex(w, h, p, .04)
def arco(x0, x1, y0, yb, z, T, n=8, m=(0, 0, 1, .4), sentido=-1):
    """La pared que queda arriba de un arco de medio punto que nace en yb, hasta y0. T cubre todo el ancho."""
    c, R_ = (x0 + x1) / 2, (x1 - x0) / 2; e = T[2] / (x1 - x0)
    for i in range(n):
        a, b = math.pi * (1 - i / n), math.pi * (1 - (i + 1) / n); xa, xb, ya, yb_ = c + math.cos(a) * R_, c + math.cos(b) * R_, yb - math.sin(a) * R_, yb - math.sin(b) * R_
        X, Y, W, H = T; q = lambda px, py: [px, py, z, X + min(W, max(0, (px - x0) * e)), Y + min(H - 1, max(0, py - y0)), 0, 0, sentido, *m]
        A, B_, C_, D_ = q(xa, y0), q(xb, y0), q(xa, ya), q(xb, yb_); GRUPOS.setdefault(_g[0], []).append(np.array([A, B_, C_, B_, D_, C_], 'f'))
def intrados(x0, x1, yb, z0, z1, k, n=8):
    c, R_ = (x0 + x1) / 2, (x1 - x0) / 2
    for i in range(n):
        a, b = math.pi * (1 - i / n), math.pi * (1 - (i + 1) / n); me = (a + b) / 2; f = lambda q, z: (c + math.cos(q) * R_, yb - math.sin(q) * R_, z)
        cara(f(a, z0), f(b, z0), f(a, z1), f(b, z1), (-math.cos(me), math.sin(me), 0), liso(k), (0, 0, 1, .2), (0, 0, 16, 14))

ASF, VER, HO = (58, 61, 68), (124, 118, 112), (128, 126, 122)
def suelos():
    """El asfalto con charcos y hojas de plátano (dos), la cuneta y la vereda de baldosas."""
    def asfalto(r, d):
        r(0, 0, 480, 150, ASF); [r(azar(0, 470), azar(0, 148), azar(4, 26), azar(1, 3), osc(ASF, azar(.86, 1.12))) for _ in range(300)]; [r(a, 72, 46, 3, (168, 164, 150)) for a in range(20, 480, 96)]
        for _ in range(9): x, y, a = azar(10, 400), azar(6, 140), azar(20, 60); d.ellipse((x, y, x + a, y + a * .16), fill=(34, 40, 50)); r(x + a * .2, y + a * .05, a * .4, 1, (96, 110, 126)) # charcos
        [r(azar(0, 470), azar(0, 148), 5, 2, elige([(150, 118, 62), (122, 86, 48), (92, 104, 58)])) for _ in range(36)] # hojas de plátano
    AS = [tex(480, 150, asfalto) for _ in range(2)]
    cuneta = tex(480, 20, lambda r, d: (r(0, 0, 480, 20, HO), r(0, 0, 480, 2, osc(HO, 1.15)), r(0, 3, 480, 13, (44, 54, 58)), [r(azar(0, 470), azar(4, 14), azar(5, 30), 1, (110, 128, 134)) for _ in range(60)], [r(azar(0, 470), azar(4, 14), 4, 2, (112, 88, 54)) for _ in range(24)], r(0, 16, 480, 4, osc(HO, 1.1)), [r(a, 0, 40, 20, HO) for a in (90, 330)], [r(a, 0, 1, 20, osc(HO, .7)) for a in (90, 130, 330, 370)]))
    vereda = tex(480, 54, lambda r, d: (r(0, 0, 480, 54, VER), [r(a, b, 11, 11, osc(VER, azar(.9, 1.08))) for a in range(0, 480, 12) for b in range(0, 54, 12)], [r(azar(0, 440), azar(0, 50), azar(14, 40), 2, (70, 78, 88)) for _ in range(18)]))
    return AS, cuneta, vereda
def frentes(corta):
    """Lo que hace falta para una cuadra: una ventana, las manchas de humedad, un local, un bloque con su medianera y la textura de la medianera."""
    R_ = lambda: azar(0, 1)
    def local(w, h, k, s=None, tinta=(60, 60, 70), abierto=False):
        """Un frente del Centro: el local con la persiana baja, la marquesina, dos o tres pisos con balcones y la cornisa."""
        def p(r, d):
            r(0, 0, w, h, k); [r(azar(0, w), azar(0, h), azar(6, 30), azar(2, 7), osc(k, azar(.93, 1.05))) for _ in range(w * h // 500)]; r(0, 0, w, 5, osc(k, 1.2)); r(0, 5, w, 3, osc(k, .55)); [r(a, 8, 4, 4, osc(k, .75)) for a in range(2, w, 9)]; manchas(r, w, h, k); y = h - 78
            n = max(1, w // 60)
            for f in range((y - 26) // 66 + (1 if (y - 26) % 66 > 50 else 0)):
                yy = y - 84 - f * 66
                if yy < 12: break
                r(0, yy + 56, w, 2, osc(k, .74)); [ventana(r, round((i + .5) * w / n - 13), yy, 26, 46, k, balcon=(i + f) % 2 == 0, luz=R_() < .07) for i in range(n)]
            m = max(1, w // 96); r(0, h - 9, w, 9, osc(k, .5)); PE = elige([(96, 102, 108), (72, 86, 100), (100, 84, 70)])
            for i in range(m):
                x = i * w / m + 6; q = w / m - 12; r(x - 2, y - 2, q + 4, 78, osc(k, .55)); r(x, y, q, 76, PE if not abierto else (180, 130, 76)); [(r(x, y + j, q, 1, osc(PE, .66)), r(x, y + j + 1, q, 1, osc(PE, 1.14))) for j in range(3, 76, 5) if not abierto]
                if abierto: r(x, y, q, 14, (120, 84, 52)); [(d.ellipse((x + a, y + 6, x + a + 7, y + 13), fill=(255, 224, 160)), r(x + a - 3, y + 44, 14, 2, (96, 62, 40)), r(x + a + 3, y + 46, 2, 26, (70, 46, 32)), r(x + a - 1, y + 38, 4, 6, (222, 214, 196))) for a in range(12, int(q) - 14, 30)]; [r(x + a, y, 2, 76, NOGAL) for a in (0, q / 2, q - 2)]; r(x, y + 56, q, 20, (92, 62, 42))
                elif R_() < .4: [r(x + azar(6, q - 26), y + azar(20, 62), azar(6, 20), 2, elige([(170, 52, 50), (62, 108, 150), (206, 200, 188)])) for _ in range(6)]
            if s: cartel(r, s, 5, y - 25, w - 10, 20, tinta, (236, 230, 214), 2 if largo(s, 2) < w - 20 else 1)
        return tex(w, h, p, .045)
    azotea = tex(200, 90, lambda r, d: (r(0, 0, 200, 90, (96, 94, 92)), [r(azar(0, 180), azar(0, 86), azar(8, 40), 3, osc((96, 94, 92), azar(.8, 1.15))) for _ in range(40)])); MED = ladrillos(150, 236, (128, 104, 88))
    def bloque(x, w, h, T, m=(0, .06, 1, .5)):
        corta(x); panel((x, G - h - 3, 124), (w, 0, 0), (0, h, 0), (0, 0, -1), T, m, (0, 0, w, h)); panel((x, G - h - 3, 214), (w, 0, 0), (0, 0, -90), (0, -1, 0), azotea, (0, 0, 1, .2), (0, 0, min(200, w), 90))
        for q, s in ((x, -1), (x + w, 1)): panel((q, G - h - 3, 124 + (90 if s < 0 else 0)), (0, 0, -90 if s < 0 else 90), (0, h, 0), (s, 0, 0), MED, (0, 0, 1, .3), (0, 0, 90, min(h, 236)))
    return ventana, manchas, local, bloque, MED

# ---------- el Centro ----------
def centro():
    nuevo(1860); X0, X1 = -300, 4560; corta = lambda x: grupo(f'afuera{int((x - X0) // 480)}')
    MOJA = (0, .55, 1, .2)
    AS, cuneta, vereda = suelos(); pb = espana.piedra_bola()
    # las calles que cruzan España: entre qué edificios, y dónde están sus cordones
    GUT, NEC = (1828, 1882, 2096, 2150), (3170, 3210, 3410, 3505); HUECOS = [c[1:3] for c in (GUT, NEC)]
    espana.suelo_del_centro(corta, X0, X1, HUECOS, AS, lambda x: pb if 1096 <= x < 3210 else cuneta, vereda, MOJA)
    # los edificios
    ventana, manchas, local, bloque, MED = frentes(corta)
    # el Súper Express, en la misma cuadra; a esa hora está cerrado (en la vuelta del Cap. 5 ya lo abrieron), pero le quedó prendido el marquesón: ahí abajo se junta la gente
    corta(896); espana.super_express(896, abierto=False, marquesa=True)
    # el edificio Gómez, de donde salen: gomez(), en modelar_cap5.py. Encima de la puerta de servicio va su lamparita
    bloque(0, 520, 236, tex(520, 236, gomez, .035)); caja(152, G - 92, 9, 5, 118, 124, (255, 214, 140), m=(1.5, 0, 0, 0))
    E = lambda x, w, *a, **k: (corta(x), espana.edificio(x, w, *a, **k)); E(-300, 300, 'casona', (186, 170, 142), 'SASTRERIA', (44, 58, 84))
    # Av. España, como en las fotos de Cris: el Gómez, el gremio, el Súper Express y el ex Banco Hipotecario con su placita, hasta Gutiérrez; de ahí a Necochea, el hotel, la torre de ladrillo, la sucursal chica y el banco de piedra
    corta(1096); luces = espana.hipotecario(1096); corta(2150); espana.hotel_blanco(2150); corta(520); luces += espana.gremial(520); corta(2340); luces += espana.torre_ladrillo(2340); corta(2520); luces += espana.sucursal(2520); corta(2620); espana.banco_piedra(2620)
    for a, b in ((1116, 1880), (2150, 3200)): corta(a); espana.bolardos(a, b, 92)
    for x in (610, 1150, 2200, 2380, 2570, 2690, 2830, 3060): corta(x); espana.rejilla(x)
    corta(1860); espana.esquina(1866, 'GUTIERREZ', 'AV ESPAÑA'); corta(3156); espana.esquina(3162, 'NECOCHEA', 'AV ESPAÑA')
    # las calles que cruzan, hasta la cordillera
    PL, VERDE, RALO = [espana.platano_alto() for _ in range(3)], [copa(150, 170, k) for k in ((62, 96, 44), (72, 104, 48), (54, 86, 42))], [espana.platano_alto(((134, 108, 62), (120, 104, 60))) for _ in range(2)]; CASAS = espana.casas()
    espana.cruza(corta, ASF, *GUT, izq=1008, der=214, casas_=CASAS, copas=([(PL, 210, 1.15, 760)], [(PL, 200, 1.15, 250)]), medio=None) # Gutiérrez: el túnel de plátanos
    espana.cruza(corta, ASF, *NEC, izq=660, der=928, casas_=CASAS, copas=([(RALO, 230, .95, 330)], [(VERDE, 170, 1.05, 430)]), medio='verde') # Necochea: pelados a la izquierda, verdes del lado de la basílica
    MOTOS = [espana.moto(k) for k in ((150, 40, 38), (44, 60, 104), (40, 42, 46), (186, 180, 168))]; corta(3338)
    for i in range(9): planta(MOTOS[(i + 2) % 4], NEC[2] - 27 + (i * 3 % 4) * 4, 190 + i * 36, 1., (0, .2, 1, .2)) # la fila de motos contra el cordón
    corta(1989); [planta(MOTOS[i % 4], GUT[1] + 26, 190 + i * 27, 1., (0, .2, 1, .2)) for i in range(4)]
    corta(1989); espana.semaforo(GUT[2] + 10); luces += [espana.lamparon(GUT[1] - 12, 330, 40), espana.lamparon(GUT[2] + 12, 700, -40), espana.lamparon(GUT[1] - 12, 1150, 40)]
    corta(3338); espana.semaforo(NEC[1] - 10); luces += [espana.lamparon(NEC[2] + 14, 360, -40), espana.lamparon(NEC[1] - 12, 740, 40), espana.lamparon(NEC[2] + 14, 1200, -40)]
    fachada(corta); costado_por_necochea(corta, AS, vereda, CASAS, VERDE)
    # el paredón del convento, sobre España
    corta(4190); lad = tex(210, 118, lambda r, d: rosado(r, 210, 118))
    for x in (4180, 4390): panel((x, G - 121, 124), (210, 0, 0), (0, 118, 0), (0, 0, -1), lad, (0, .05, 1, .6)); caja(x, G - 126, 210, 6, 118, 130, osc(PIEDRA, .8))
    # los plátanos, los faroles, los cables y lo que quedó
    AR = PL
    for i, x in enumerate((-190,)): corta(x); planta(AR[i % 3], x, 60, azar(.96, 1.14), (0, .1, 1, .15))
    for i, x in enumerate((526, 890, 1128, 1306, 1800, 2196, 2330, 2524, 2700, 2880, 3044)): corta(x); planta(PL[i % 3], x, 62, azar(.96, 1.1), (0, .1, 1, .15))
    P = (-120, 230, 744, 1170, 1620, 2166, 2610, 2960, 3434, 4110)
    for x in P: corta(x); poste(x, 76, 132, x in LUCES_C)
    for a, b in zip(P, P[1:]):
        if a == 3434: continue
        corta(a); cable((a, G - 128, 78), (b, G - 128, 78))
    for x, z, n, k, g, ro, ca in ((-60, 30, 'corola', None, math.pi, 0, 0), (326, 30, 'bora', None, 0, 0, 0), (470, 28, 'argo', None, -.2, 1, 0), (2478, 30, 'doce', (196, 192, 178), .05, 0, 2)): corta(x); auto(x, z, k, n, roto=bool(ro), giro=g, carga=ca)
    con = tex(74, 44, lambda r, d: (r(0, 0, 74, 44, (52, 96, 66)), r(0, 0, 74, 6, (72, 122, 84)), [r(a, 8, 2, 34, (38, 72, 50)) for a in range(8, 74, 14)], r(26, 18, 22, 10, (206, 206, 190)), r(0, 41, 74, 3, (30, 36, 34)))); bol = tex(30, 18, lambda r, d: (d.ellipse((0, 4, 18, 20), fill=(34, 34, 40)), d.ellipse((12, 2, 29, 20), fill=(44, 44, 52)), d.line([(6, 7), (4, 14)], fill=(84, 84, 96)), d.line([(20, 5), (18, 13)], fill=(96, 96, 108))), 0)
    for x in (2220,): corta(x); caja(x, G - 46, 74, 44, 20, 46, (52, 96, 66), f=con, m=(0, .3, 1, .3)); planta(bol, x + 92, 24, 1.1); planta(bol, x - 14, 32, 1.1)
    F = [((x, G - 120, 50), 24000) for x in LUCES_C] + [((156, G - 88, 104), 5000), ((990, G - 56, 100), 20000), ((PUERTITA - 26, G - 96, 150), 6000), ((FRENTE + 60, G - 110, 330), 30000), ((2318, G - 46, 92), 7000), ((3680, G - 130, 276), 26000), ((3592, G - 112, 276), 9000), ((3768, G - 112, 276), 9000), ((3680, G - 132, 130), 26000)] + luces
    guarda('centro', [('', (44, 60, 40), F, None, True)], 2048, 2048, lambda k, p: .34 if p[:, 2].min() < 300 else .2, MUESTRAS)
LUCES_C = (230, 744, 1170, 1620, 3434, 4110, 5170, 5450, 5838)
PUERTITA, FRENTE = 5020, 5704 # la puerta de la sacristía y el plano de la fachada, vistos desde Necochea

def rosado(r, w, h, k=SALMON):
    """El revoque pintado de rosa, lavado por la lluvia y con el zócalo crema."""
    r(0, 0, w, h, k); [r(azar(0, w), azar(0, h), azar(8, 40), azar(2, 8), osc(k, azar(.95, 1.05))) for _ in range(w * h // 420)]
    for _ in range(w // 16): x = azar(0, w); [r(x + azar(-1, 1), i * 4, azar(1, 4), 4, osc(k, .86)) for i in range(int(azar(3, max(4, h / 7))))]
    r(0, h - 16, w, 16, osc(CREMA, .88)); r(0, h - 17, w, 2, CREMA); r(0, 0, w, 3, CREMA); r(0, 3, w, 1, osc(k, .6))
def platano(w, h):
    """Un plátano como los de esa esquina: el tronco claro y manchado, que se abre en ramas largas, y las hojas arriba."""
    def p(r, d):
        cx = w / 2; T = (168, 158, 132); ramas = [((cx, h * .62), (cx - w * .2, h * .2), 5), ((cx, h * .56), (cx + w * .24, h * .16), 5), ((cx, h * .6), (cx + w * .04, h * .08), 4), ((cx - w * .1, h * .4), (cx - w * .36, h * .24), 3), ((cx + w * .12, h * .36), (cx + w * .4, h * .3), 3)]
        for a, b, g in ramas: d.line([a, b], fill=osc(T, .86), width=g)
        [r(cx - 5 + (y - h * .6) * .02, y, 10 if y > h * .9 else 8, 1, T) for y in range(int(h * .55), h)]; [r(cx - 4 + azar(0, 6), azar(h * .56, h - 4), azar(1, 4), azar(3, 9), osc(T, elige([.62, .74, 1.14]))) for _ in range(34)]
        for f, n in ((.6, 1.), (.85, .9), (1.12, .7)):
            for _, b, _g in ramas:
                for _ in range(int(w / 7 * n)): x, y, q = b[0] + azar(-1, 1) * w * .17, b[1] + azar(-1, 1) * h * .11, azar(4, 9); d.ellipse((x - q, y - q * .6, x + q, y + q * .6), fill=osc((112, 128, 62), f * azar(.86, 1.12)))
    return tex(w, h, p)
def fachada(corta):
    """La Basílica de San Francisco como en las fotos, en su esquina. Las medidas del dibujo van en píxeles (U: lo que mide uno); a: desde el medio, b: desde el piso del atrio."""
    CX, ZF, U, ALTO = 3680, 250, 1.8, 36; OS, VEN, PU_ = osc(SALMON, .62), (30, 30, 40), (58, 36, 28); mate = (0, .05, 1, .25); LUZ = (240, 176, 96)
    corta(3480); X = lambda a: CX + a * U; Y = lambda b: G - ALTO - b * U
    def pone(a, b, T, z, m=mate): panel((X(a), Y(b + T[3]), z), (T[2] * U, 0, 0), (0, T[3] * U, 0), (0, 0, -1), T, m)
    def bulto(a, b, w, h, z0, z1, k, T=None): caja(X(a), Y(b + h), w * U, h * U, z0, z1, k, f=T, m=mate)
    def arcoven(r, d, x, y, w, h, k=VEN, borde=CREMA, g=3): d.pieslice((x - g, y - g, x + w + g - 1, y + w + g - 1), 180, 360, fill=borde); r(x - g, y + w / 2, w + g * 2, h - w / 2, borde); d.pieslice((x, y, x + w - 1, y + w - 1), 180, 360, fill=k); r(x, y + w / 2, w, h - w / 2, k)
    def liso_(r, w, h, f=1.): r(0, 0, w, h, osc(SALMON, f)); [r(azar(0, w), azar(0, h), azar(4, 18), azar(1, 5), osc(SALMON, f * azar(.94, 1.06))) for _ in range(w * h // 160)]
    # abajo: los tres arcos entre los cuatro pilares. Los huecos son huecos: atrás están las puertas
    ARCOS = ((-49, 13, 62), (0, 16.5, 68), (49, 13, 62)); PIL = ((-78, 16), (-36, 19.5), (16.5, 19.5), (62, 16))
    def frente(r, d):
        liso_(r, 156, 72)
        for c, q, al in ARCOS:
            x, y = 78 + c - q, 72 - al; arcoven(r, d, x, y, q * 2, al, (0, 0, 0, 0)); [r(e, y + q, 4, 2, osc(CREMA, .8)) for e in (x - 4, x + q * 2)]; d.arc((x - 1, y - 1, x + q * 2, y + q * 2), 180, 360, fill=osc(CREMA, .72)); r(78 + c - 1.5, y - 4, 3, 5, osc(CREMA, 1.1))
    pone(-78, 0, tex(156, 72, frente, .03), ZF)
    for c, q, al in ARCOS:
        intrados(X(c - q), X(c + q), Y(al - q), ZF, ZF + 26, osc(CREMA, .74))
        for e, n in ((c - q, 1), (c + q, -1)): plano((X(e), Y(al - q), ZF if n > 0 else ZF + 26), (0, 0, 26 * n), (0, (al - q) * U, 0), (n, 0, 0), osc(SALMON, .8), mate)
    for a, w in PIL: # el pedestal crema, la hornacina con su frontón y las aristas
        def pilar(r, d, w=round(w)):
            liso_(r, w, 47, 1.04); r(0, 0, 1, 47, OS); r(w - 1, 0, 1, 47, OS); c = w / 2; arcoven(r, d, c - 3, 14, 6, 26, osc(CREMA, .78), CREMA, 2); d.polygon([(c - 6, 11), (c, 6), (c + 5, 11)], fill=CREMA); r(c - 6, 11, 12, 1, osc(CREMA, .66)); r(c - 6, 40, 12, 2, CREMA); r(c - 6, 42, 12, 1, osc(CREMA, .6))
        bulto(a, 25, w, 47, ZF - 9, ZF, SALMON, tex(w, 47, pilar, .03)); bulto(a - 1.5, 0, w + 3, 12, ZF - 18, ZF + 6, osc(CREMA, .92)); bulto(a - 1, 12, w + 2, 12, ZF - 14, ZF + 4, CREMA); bulto(a - 2, 23, w + 4, 3, ZF - 18, ZF + 6, osc(CREMA, 1.06))
    # adentro del pórtico: la pared en sombra y las tres puertas; la del medio, con luz
    def puertas(r, d):
        liso_(r, 156, 72, .7); r(0, 58, 156, 14, osc(CREMA, .6))
        for c, w, h in ((-49, 18, 48), (0, 26, 58), (49, 18, 48)):
            x, y = 78 + c - w / 2, 72 - h; arcoven(r, d, x, y, w, h, PU_, osc(CREMA, .66)); r(x + w / 2, y + 1, 1, h, osc(PU_, .5)); [r(x + e, y + b, w / 2 - 5, 9, osc(PU_, 1.35)) for e in (2, w / 2 + 3) for b in range(int(w / 2) + 3, h - 6, 13)]
        d.pieslice((67, 16, 88, 37), 180, 360, fill=LUZ); [d.line([(78, 27), (78 + math.cos(q) * 11, 27 - math.sin(q) * 11)], fill=PU_) for q in (.5, 1.05, 1.57, 2.1, 2.6)]; r(76, 28, 4, 44, LUZ); r(73, 70, 10, 2, LUZ)
    pone(-78, 0, tex(156, 72, puertas, .03), ZF + 48, (.2, 0, 1, .15)); plano((X(-78), Y(72), ZF + 48), (156 * U, 0, 0), (0, 0, -48), (0, 1, 0), osc(CREMA, .5), mate); tubo((CX, Y(72), ZF + 20), (CX, Y(58), ZF + 20), .7, (40, 34, 30)); caja(CX - 4, Y(58), 8, 9, ZF + 16, ZF + 24, LUZ, m=(1.4, 0, 0, 0))
    # la cornisa con dentículos, que sale un poco más arriba de cada pilar, y la baranda de arquitos
    def cornisa(w):
        def p(r, d): r(0, 0, w, 13, CREMA); r(0, 2, w, 1, osc(CREMA, .66)); [r(e, 4, 2, 2, osc(CREMA, .6)) for e in range(1, w, 4)]; r(0, 6, w, 5, SALMON); r(0, 11, w, 2, osc(CREMA, .9))
        return tex(w, 13, p, .02)
    bulto(-79, 71, 158, 13, ZF - 11, ZF + 30, osc(CREMA, .9), cornisa(158)); [bulto(a - 1.5, 71, w + 3, 13, ZF - 19, ZF - 10, osc(CREMA, .9), cornisa(round(w + 3))) for a, w in PIL]
    def baranda(r, d):
        liso_(r, 156, 15); r(0, 0, 156, 2, CREMA); r(0, 13, 156, 2, osc(CREMA, .8))
        for x0, x1 in ((17, 41), (63, 93), (115, 139)): [arcoven(r, d, e, 4, 3, 9, osc(SALMON, .5), CREMA, 1) for e in range(x0, x1 - 2, 6)]
    pone(-78, 84, tex(156, 15, baranda, .02), ZF - 3); [bulto(a, 84, w, 15, ZF - 9, ZF - 3, osc(SALMON, 1.03), tex(round(w), 15, lambda r, d: (liso_(r, round(w), 15, 1.03), r(0, 0, 40, 2, CREMA), r(0, 13, 40, 2, osc(CREMA, .8))), .02)) for a, w in PIL]
    plano((X(-78), Y(99), ZF + 6), (156 * U, 0, 0), (0, 0, -9), (0, -1, 0), CREMA, mate)
    # arriba: las dos ventanas gemelas y el rosetón en el medio
    H2 = 73
    def alto(r, d):
        liso_(r, 156, H2); r(0, 0, 156, 3, CREMA); r(0, 3, 156, 2, osc(CREMA, .62)); r(0, 7, 156, 2, CREMA); [r(e, 5, 2, 2, osc(CREMA, .7)) for e in range(1, 156, 4)]
        for c in (-49, 49): # las gemelas: dos arcos finos, un ojo de buey y un arco grande que las junta
            x = 78 + c; arcoven(r, d, x - 12, 23, 24, 50, osc(SALMON, 1.08), CREMA, 3)
            for e in (x - 10, x + 2): arcoven(r, d, e, 38, 8, 34, VEN, CREMA, 1); [r(e, y, 8, 1, (74, 70, 72)) for y in range(44, 72, 6)]; r(e + 3.5, 40, 1, 32, (74, 70, 72))
            d.ellipse((x - 4, 27, x + 3, 34), fill=CREMA); d.ellipse((x - 2, 29, x + 1, 32), fill=VEN)
        d.rectangle((56, 17, 99, 60), outline=osc(CREMA, .9), width=2); d.ellipse((56, 16, 100, 60), fill=CREMA); d.ellipse((59, 19, 97, 57), fill=osc(CREMA, .7)); d.ellipse((61, 21, 95, 55), fill=osc(CREMA, .92)) # el rosetón: una rueda de yeso calada
        for i in range(8): q = i / 8 * math.tau; a, b = 78 + math.cos(q) * 11.5, 38 + math.sin(q) * 11.5; d.ellipse((a - 4, b - 4, a + 4, b + 4), fill=VEN); d.ellipse((78 + math.cos(q + .39) * 15 - 1, 38 + math.sin(q + .39) * 15 - 1, 78 + math.cos(q + .39) * 15 + 1, 38 + math.sin(q + .39) * 15 + 1), fill=VEN)
        d.ellipse((72, 32, 84, 44), fill=osc(CREMA, 1.05)); d.ellipse((74, 34, 82, 42), fill=VEN); d.line((78, 34, 78, 42), fill=CREMA); d.line((74, 38, 82, 38), fill=CREMA)
    pone(-78, 99, tex(156, H2, alto, .03), ZF + 6)
    for a, w in PIL: bulto(a + w / 2 - 5, 99, 10, H2 - 9, ZF, ZF + 6, osc(SALMON, 1.05)); bulto(a + w / 2 - 6, 99 + H2 - 13, 12, 4, ZF - 3, ZF + 6, CREMA); bulto(a + w / 2 - 6, 99, 12, 3, ZF - 3, ZF + 6, CREMA)
    bulto(-80, 99 + H2 - 5, 160, 6, ZF - 6, ZF + 60, CREMA)
    # los cuerpos de los costados, más atrás: abajo salen, arriba se meten; en el de la izquierda, el cartel
    for a, w, e in ((-99, 21, -88), (78, 15, 78)):
        def ala(r, d, w=w):
            rosado(r, w, 84); r(0, 66, w, 18, osc(CREMA, .9)); r(0, 65, w, 2, osc(CREMA, 1.08)); r(0, 6, w, 1, osc(CREMA, .7))
            if w == 21: r(3, 20, 15, 34, (196, 184, 150)); r(4, 21, 13, 28, (70, 112, 156)); [d.line([(10, 36), (10 + math.cos(q) * 11, 36 - math.sin(q) * 15)], fill=(150, 190, 214)) for q in np.arange(.2, 3.1, .42)]; r(4, 41, 13, 8, (210, 200, 176)); r(8, 32, 5, 10, (222, 214, 200)); r(4, 50, 13, 1, (80, 60, 40)); r(6, 52, 9, 1, (80, 60, 40))
        bulto(a, 0, w, 84, ZF + 24, ZF + 90, osc(SALMON, .92), tex(w, 84, ala, .03)); bulto(a - 1.5, 83, w + 3, 5, ZF + 18, ZF + 92, osc(CREMA, .94)); bulto(e, 88, 10, 76, ZF + 36, ZF + 150, osc(SALMON, .88)); bulto(e - 1, 163, 12, 4, ZF + 32, ZF + 152, osc(CREMA, .9))
    # el costado que se va por Necochea: paños rosados entre contrafuertes crema
    fl = tex(80, 76, lambda r, d: (rosado(r, 80, 76), r(26, 12, 26, 1, OS)), .03); x = X(-97)
    for i in range(7):
        z = ZF + 90 + i * 84; panel((x, G - 142, z + 84), (0, 0, -84), (0, 142, 0), (-1, 0, 0), fl, mate); caja(x - 12, G - 130, 14, 130, z + 62, z + 84, osc(CREMA, .9), m=mate); caja(x - 9, G - 148, 14, 18, z + 64, z + 82, osc(CREMA, .84), m=mate); caja(x - 16, G - 34, 20, 34, z + 60, z + 86, osc(CREMA, .8), m=mate)
    # a la derecha: la capillita con la Virgen en su nicho y la puerta oscura, y la tapia que baja
    def capilla(r, d):
        d.polygon([(0, 16), (16, 0), (33, 16), (33, 78), (0, 78)], fill=SALMON); d.line([(0, 16), (16, 0), (33, 16)], fill=CREMA, width=2); d.polygon([(11, 12), (16, 6), (22, 12)], fill=CREMA); r(0, 66, 34, 12, osc(CREMA, .84)); r(0, 65, 34, 1, CREMA)
        arcoven(r, d, 11, 17, 11, 17, (62, 48, 50), CREMA, 2); d.polygon([(16, 21), (20, 34), (13, 34)], fill=(226, 224, 218)); d.ellipse((15, 19, 18, 22), fill=(226, 224, 218)); arcoven(r, d, 10, 42, 13, 36, (34, 26, 28), osc(CREMA, .92), 2)
    pone(93, -8, tex(34, 78, capilla, .03), ZF + 20)
    ta = tex(64, 60, lambda r, d: (d.polygon([(0, 0), (63, 10), (63, 59), (0, 59)], fill=SALMON), d.line([(0, 0), (63, 10)], fill=CREMA, width=3), r(0, 48, 64, 12, osc(CREMA, .84)), [r(azar(0, 54), azar(14, 44), azar(5, 14), 2, osc(SALMON, azar(.9, 1.08))) for _ in range(24)]), .03); pone(127, -12, ta, ZF + 14)
    # la escalinata de piedra, que da la vuelta en la esquina, y el atrio de arriba
    N = 7 # los siete de la foto: el de abajo casi llega al cordón
    for i in range(N):
        r_ = 34 + i * 3; x0, x1, z0 = X(-84) - i * 13, X(90) + i * 2, ZF - 32 - i * 12; y0, h = G - ALTO + i * ALTO / N, ALTO / N; k = osc((138, 128, 120), azar(.96, 1.03)); kt = liso(osc((206, 196, 180), azar(.96, 1.03))); ms = (0, .1, 1, .1); kc = liso(k)
        caja(x0 + r_, y0, x1 - x0 - r_, h, z0, ZF + (50 if i == 0 else -20 - i * 8), k, f=kc, t=kt, m=ms); caja(x0, y0, r_, h, z0 + r_, ZF + 30, k, f=kc, s=kc, t=kt, m=ms); torre(x0 + r_, z0 + r_, y0, y0 + h, r_, r_, k, 24, True, None, ms)
    la = tex(320, 150, lambda r, d: (r(0, 0, 320, 150, (170, 148, 110)), [r(a, b, 15, 7, osc((170, 148, 110), azar(.88, 1.1))) for a in range(0, 320, 16) for b in range(0, 150, 8)], [r(a, 0, 22, 150, osc((120, 118, 114), azar(.94, 1.06))) for a in (40, 200)], [r(azar(0, 280), azar(0, 146), azar(14, 50), 2, (84, 86, 90)) for _ in range(16)])); panel((3430, G - 3.3, 420), (590, 0, 0), (0, 0, -296), (0, -1, 0), la, (0, .45, 1, .2))
    plano((3430, G - 2, 1000), (590, 0, 0), (0, 0, -580), (0, -1, 0), (84, 80, 78), mate)
    # lo que se ve al fondo de Necochea y atrás del convento: casas bajas y arboleda
    def fondo(r, d):
        r(0, 40, 300, 60, (44, 54, 46))
        for x in range(0, 300, 6): [d.ellipse((a - q, b_ - q * .7, a + q, b_ + q * .7), fill=osc((58, 72, 58), azar(.8, 1.05))) for a, b_, q in ((x + azar(-6, 6), azar(12, 70), azar(5, 9)) for _ in range(9))]
        for x in range(0, 300, 50): h = azar(38, 54); k = osc(elige([(112, 98, 96), (96, 84, 90), (120, 104, 92)]), 1); r(x, 130 - h, 50, h, k); r(x, 130 - h, 50, 2, osc(k, 1.25)); r(x + 49, 130 - h, 1, h, osc(k, .6)); [r(x + a, 130 - h + 9, 6, 11, osc(k, .5)) for a in (7, 34)]; r(x + 20, 112, 8, 18, osc(k, .45))
        for x in range(10, 300, 34):
            r(x, 76, 3, 54, (74, 66, 62)); [d.ellipse((a - q, b_ - q * .7, a + q, b_ + q * .7), fill=osc((78, 94, 64), azar(.75, 1.15))) for a, b_, q in ((x + azar(-13, 16), azar(48, 78), azar(4, 8)) for _ in range(16))]
    LE = tex(300, 130, fondo); [panel((x, G - 262, 890), (640, 0, 0), (0, 262, 0), (0, 0, -1), LE, mate) or plano((x, G, 890), (640, 0, 0), (0, 40, 0), (0, 0, -1), (84, 80, 78), mate) for x in (3520, 4160)]
    # la esquina: el semáforo, el cartel de la calle, los bolardos y los plátanos
    x = 3448; espana.semaforo(x)
    c = tex(58, 13, lambda r, d: (r(0, 0, 58, 13, (34, 76, 130)), d.rectangle((0, 0, 57, 12), outline=(206, 212, 220)), letrero(r, 'NECOCHEA', 5, 3, (232, 234, 236)))); panel((x + 3, G - 92, 65), (58, 0, 0), (0, 13, 0), (0, 0, -1), c, (.12, 0, 1, 0))
    for i in range(5): torre(3488 + i * 34, 62, G - 14, G - 3, 3.4, 4, (52, 52, 56), 8)
    P1, P2 = platano(150, 200), platano(150, 200); planta(P1, 3440, 330, 1.4); planta(P2, 3976, 190, 1.35)
    pal = tex(90, 150, lambda r, d: ([r(42 + math.sin(y * .03) * 2, y, 6, 1, osc((104, 84, 62), .8 + .3 * (y // 4 % 2))) for y in range(44, 150)], [d.line([(45, 44), (45 + math.cos(q) * 26, 34 - math.sin(q) * 24), (45 + math.cos(q) * 42, 44 - math.sin(q) * 20 + 14)], fill=osc((72, 104, 62), azar(.7, 1.2)), width=3) for q in np.arange(-.3, 3.5, .24)])); planta(pal, 3930, 560, 2.) # la palmera de atrás

def costado_por_necochea(corta, AS, vereda, casas_, verde):
    """Cuando escapan salen a Necochea, y se mira al norte: el costado rosado de la iglesia hasta la esquina, con sus contrafuertes, y ahí el frente de perfil, la
    escalinata que da la vuelta y España que se va para el fondo. Copiado de las fotos de Cris. Se corre por la vereda (z = 0); los otros vienen por la calzada, más cerca de la cámara."""
    ZW, ZT, ALTO, X0, X1, ESP = 180, 168, 30, 4680, 6400, (5866, 6076); mate, MOJA = (0, .05, 1, .25), (0, .55, 1, .2); E_ = 1.4; OS, VEN, LUZ = osc(SALMON, .62), (30, 30, 40), (240, 176, 96)
    def pone(x, y, z, T, e=E_, m=mate): panel((x, y, z), (T[2] * e, 0, 0), (0, T[3] * e, 0), (0, 0, -1), T, m)
    def liso_(r, w, h, f=1., k=SALMON): r(0, 0, w, h, osc(k, f)); [r(azar(0, w), azar(0, h), azar(4, 18), azar(1, 5), osc(k, f * azar(.94, 1.06))) for _ in range(w * h // 160)]
    def arcoven(r, d, x, y, w, h, k=VEN, borde=CREMA, g=3): d.pieslice((x - g, y - g, x + w + g - 1, y + w + g - 1), 180, 360, fill=borde); r(x - g, y + w / 2, w + g * 2, h - w / 2, borde); d.pieslice((x, y, x + w - 1, y + w - 1), 180, 360, fill=k); r(x, y + w / 2, w, h - w / 2, k)
    # la calzada, el cordón y la vereda ancha, que se corta en España
    for i, x in enumerate(range(X0, X1, 480)):
        corta(x); w = min(480, X1 - x)
        for z, T, l, yy in ((-176, AS[i % 2], 150, 0), (-236, AS[(i + 1) % 2], 60, 0)): panel((x, G + 4, z + l), (w, 0, 0), (0, 0, -l), (0, -1, 0), T, MOJA, (0, yy, w, l))
        for a, b in ((x, min(x + w, ESP[0])), (max(x, ESP[1]), x + w)):
            if b - a < 1: continue
            caja(a, G, b - a, 4, -26, -20, (150, 146, 136), m=(0, .3, 1, .2))
            for z, l in ((-20, 54), (34, 54), (88, 54), (142, 54)): panel((a, G, z + l), (b - a, 0, 0), (0, 0, -l), (0, -1, 0), vereda, (0, .45, 1, .3), (a - x, 0, b - a, 54))
    corta(5960); panel((ESP[0], G, 124), (ESP[1] - ESP[0], 0, 0), (0, 4, -150), (0, -1, 0), AS[0], MOJA, (0, 0, ESP[1] - ESP[0], 150))
    senda = tex(210, 13, lambda r, d: (r(0, 0, 210, 13, ASF), r(0, 0, 210, 13, (206, 204, 194)), [r(azar(0, 206), azar(0, 12), azar(2, 7), 1, osc((206, 204, 194), .74)) for _ in range(60)])); [panel((ESP[0], G + (124 - z) * .0267 - 1, z + 11), (210, 0, 0), (0, 0, -11), (0, -1, 0), senda, (.05, .35, 1, .2)) for z in (-14, 10, 34, 58)]
    # el paredón del convento y el cuerpo bajo de la sacristía, con su puertita
    lad = tex(210, 84, lambda r, d: rosado(r, 210, 84))
    for x in range(X0 - 104, 4946, 210): corta(x); pone(x, G - 84 * E_, ZW, lad); caja(x, G - 126, 210 * E_, 6, ZW - 6, ZW + 6, osc(PIEDRA, .8))
    corta(PUERTITA); an = tex(84, 88, lambda r, d: (rosado(r, 84, 88), r(0, 6, 84, 1, OS))); pone(4958, G - 88 * E_, ZW - 8, an); caja(4954, G - 132, 126, 7, ZW - 16, ZW + 60, CREMA); plano((4958, G - 126, ZW), (0, 0, -8), (0, 123, 0), (-1, 0, 0), osc(SALMON, .8), mate)
    pu = tex(46, 80, lambda r, d: (r(0, 0, 46, 80, osc(PIEDRA, .8)), r(5, 6, 36, 74, NOGAL), [r(a, 6, 1, 74, osc(NOGAL, .6)) for a in range(5, 41, 7)], r(5, 22, 36, 3, HIERRO), r(5, 60, 36, 3, HIERRO), r(34, 42, 3, 5, (150, 146, 130)))); pone(PUERTITA - 23, G - 83, ZW - 9, pu, 1.); caja(PUERTITA - 30, G - 100, 8, 9, ZW - 16, ZW - 9, (255, 206, 128), m=(1.2, 0, 0, 0))
    # la nave del costado: paños rosados entre contrafuertes crema, muy seguidos, y arriba, más atrás, la nave del medio con sus ventanas
    def panio(luz):
        def p(r, d): liso_(r, 44, 98); r(0, 0, 44, 4, CREMA); r(0, 4, 44, 1, OS); arcoven(r, d, 16, 16, 12, 34, luz, CREMA, 2); [r(16, y, 12, 1, osc(luz, .6)) for y in range(24, 50, 6)]; r(21, 18, 1, 32, osc(luz, .6)); r(13, 51, 18, 2, CREMA); r(0, 76, 44, 22, osc(CREMA, .84)); r(0, 75, 44, 2, CREMA); [r(x + azar(-1, 1), 54 + i * 3, azar(1, 3), 3, osc(SALMON, .86)) for x in (azar(2, 40) for _ in range(3)) for i in range(int(azar(2, 7)))]
        return tex(44, 98, p, .03)
    PA = [panio(k) for k in (VEN, (214, 150, 76), VEN)]; CO = tex(12, 62, lambda r, d: (liso_(r, 12, 62, 1.06), r(0, 0, 1, 62, osc(SALMON, 1.2)), r(11, 0, 1, 62, OS))); x0, n, w = 5074, 8, 61.6
    for i in range(n):
        x = x0 + i * w; corta(x); pone(x, G - 98 * E_, ZW, PA[(i * 2 + 1) % 3]); a = x + w - 9
        caja(a, G - 41, 18, 41, ZW - 24, ZW, osc(CREMA, .88), m=mate); caja(a - 1, G - 44, 20, 4, ZW - 26, ZW, CREMA, m=mate); caja(a + 1, G - 128, 16, 84, ZW - 16, ZW, SALMON, f=CO, m=mate); caja(a - 1, G - 133, 20, 5, ZW - 19, ZW, CREMA, m=mate); caja(a + 2, G - 146, 14, 13, ZW - 12, ZW + 2, osc(CREMA, .92), m=mate); caja(a, G - 149, 18, 3, ZW - 14, ZW + 3, CREMA, m=mate)
    te = tex(120, 30, lambda r, d: [(r(q, 0, 9, 30, osc((148, 84, 60), azar(.8, 1.1))), r(q + 8, 0, 2, 30, (84, 46, 36)), [r(q, y, 9, 1, (96, 54, 42)) for y in range(5, 30, 8)]) for q in range(0, 120, 10)])
    cla = tex(88, 50, lambda r, d: (liso_(r, 88, 50, .92), r(0, 0, 88, 4, CREMA), r(0, 4, 88, 1, OS), [(d.pieslice((c - 9, 12, c + 8, 29), 180, 360, fill=CREMA), r(c - 9, 20, 18, 16, CREMA), d.pieslice((c - 7, 14, c + 6, 27), 180, 360, fill=VEN), r(c - 7, 20, 14, 14, VEN), r(c, 14, 1, 20, (74, 70, 72))) for c in (22, 66)]))
    for x in np.arange(4960, 5560, 123.2): corta(x); cara((x, G - 160, ZW + 70), (x + 123.2, G - 160, ZW + 70), (x, G - 138, ZW), (x + 123.2, G - 138, ZW), (0, -.9, -.42), te, (0, .2, 1, .3)); pone(x, G - 160 - 70, ZW + 70, cla); caja(x, G - 235, 123.2, 6, ZW + 62, ZW + 90, CREMA, m=mate)
    # el cuerpo del frente, de costado: el zócalo crema, el afiche, la cornisa con dentículos y, arriba, la ventanita con su frontón
    corta(5600); x, W, B = FRENTE - 142, 100, G - ALTO
    def torre_(r, d):
        liso_(r, W, 160); [(r(a, 0, 7, 160, osc(SALMON, 1.06)), r(a + (7 if a < 50 else -1), 0, 1, 160, OS)) for a in (0, W - 7)]
        r(0, 0, W, 4, CREMA); r(0, 4, W, 1, OS); r(0, 7, W, 2, CREMA); r(0, 62, W, 3, CREMA); r(0, 65, W, 1, OS) # la planta de arriba
        r(38, 24, 24, 34, CREMA); r(43, 28, 14, 26, osc(CREMA, .76)); r(46, 31, 8, 21, VEN); d.polygon([(35, 24), (50, 14), (65, 24)], fill=CREMA); d.polygon([(41, 22), (50, 16), (59, 22)], fill=osc(SALMON, .9)); r(35, 57, 30, 3, CREMA)
        r(62, 84, 26, 48, (196, 184, 150)); r(64, 86, 22, 36, (70, 112, 156)); [d.line([(75, 108), (75 + math.cos(q) * 10, 108 - math.sin(q) * 20)], fill=(150, 190, 214)) for q in np.arange(.2, 3.1, .3)]; r(64, 113, 22, 9, (210, 200, 176)); r(72, 100, 7, 14, (222, 214, 200)); r(66, 125, 18, 1, (80, 60, 40)); r(69, 128, 12, 1, (80, 60, 40)) # el afiche
    T = tex(W, 160, torre_, .03); pone(x, B - 224, ZT, T); plano((x, B - 224, ZW + 74), (0, 0, ZT - ZW - 74), (0, 224, 0), (-1, 0, 0), osc(SALMON, .82), mate)
    caja(x - 6, B - 26, 152, 26, ZT - 9, ZT + 20, osc(CREMA, .92), f=tex(108, 18, lambda r, d: (liso_(r, 108, 18, .92, CREMA), [r(a, 0, 1, 18, osc(CREMA, .76)) for a in range(18, 108, 18)], r(0, 9, 108, 1, osc(CREMA, .76)))), m=mate); caja(x - 4, B - 34, 148, 8, ZT - 6, ZT + 20, CREMA, m=mate)
    co = tex(106, 12, lambda r, d: (r(0, 0, 106, 12, CREMA), r(0, 2, 106, 1, osc(CREMA, .66)), [r(e, 4, 2, 3, osc(CREMA, .6)) for e in range(1, 106, 4)], r(0, 8, 106, 1, OS), r(0, 9, 106, 3, osc(CREMA, .9)))); caja(x - 5, B - 142, 150, 17, ZT - 10, ZT + 10, CREMA, f=co, m=mate); caja(x - 5, B - 230, 150, 9, ZT - 9, ZT + 300, CREMA, m=mate)
    # la fachada, que se ve de perfil: una sola pared que se va para el fondo, con los pilares que salen y, adentro de los arcos, las puertas
    def frente(r, d):
        liso_(r, 156, 160); r(0, 0, 156, 4, CREMA); r(0, 62, 156, 4, CREMA); r(0, 66, 156, 12, osc(SALMON, .96)); [arcoven(r, d, e, 68, 3, 9, osc(SALMON, .5), CREMA, 1) for x0_ in (17, 63, 115) for e in range(x0_, x0_ + 24, 6)]
        for c, q, al in ((29, 13, 62), (78, 17, 70), (127, 13, 62)): arcoven(r, d, c - q, 160 - al, q * 2, al, (58, 36, 28), CREMA, 3); c == 78 and (d.pieslice((c - 13, 98, c + 12, 123), 180, 360, fill=LUZ), r(c - 4, 112, 8, 48, LUZ))
        for c in (29, 127): [arcoven(r, d, e, 24, 8, 34, VEN, CREMA, 1) for e in (c - 10, c + 2)]
        d.ellipse((57, 12, 99, 54), fill=CREMA); d.ellipse((60, 15, 96, 51), fill=osc(CREMA, .7)); [d.ellipse((78 + math.cos(i / 8 * math.tau) * 11 - 4, 33 + math.sin(i / 8 * math.tau) * 11 - 4, 78 + math.cos(i / 8 * math.tau) * 11 + 4, 33 + math.sin(i / 8 * math.tau) * 11 + 4), fill=VEN) for i in range(8)]
    FT = tex(156, 160, frente, .03); LF = 280; panel((FRENTE, B - 224, ZT), (0, 0, LF), (0, 224, 0), (1, 0, 0), FT, (.05, .05, 1, .3))
    for z, a in ((ZT, 29), (ZT + 76, 35), (ZT + 170, 35), (ZT + 252, 28)): caja(FRENTE - 2, B - 26, 22, 26, z - 3, z + a + 3, osc(CREMA, .92), m=mate); caja(FRENTE - 2, B - 48, 17, 22, z - 1, z + a + 1, CREMA, m=mate); caja(FRENTE - 2, B - 128, 11, 80, z, z + a, SALMON, m=mate); caja(FRENTE - 2, B - 144, 20, 18, z - 3, z + a + 3, osc(CREMA, .94), m=mate); caja(FRENTE - 2, B - 224, 8, 80, z + a / 2 - 9, z + a / 2 + 9, osc(SALMON, 1.05), m=mate)
    caja(FRENTE - 2, B - 142, 12, 17, ZT, ZT + LF, CREMA, m=mate); caja(FRENTE - 4, B - 232, 16, 11, ZT - 9, ZT + LF, CREMA, m=mate)
    for i in range(7): # los siete escalones, que dan la vuelta en la esquina
        r_ = 34 + i * 3; a, b, z0, z1 = FRENTE - 120 - i * 7, FRENTE + 40 + i * 12, ZT - 12 - i * 8, 520 + i * 4; y0, h = G - ALTO + i * ALTO / 7, ALTO / 7; k = osc((138, 128, 120), azar(.96, 1.03)); t = liso(osc((206, 196, 180), azar(.96, 1.03))); ms = (0, .1, 1, .1); kc = liso(k)
        caja(a, y0, b - r_ - a, h, z0, ZT + 40, k, f=kc, s=kc, t=t, m=ms); caja(b - r_, y0, r_, h, z0 + r_, z1, k, f=kc, s=kc, t=t, m=ms); torre(b - r_, z0 + r_, y0, y0 + h, r_, r_, k, 24, True, None, ms)
    # España que se va hacia el norte, con sus árboles; de este lado, la tapia del convento y su arboleda
    ta = tex(150, 60, lambda r, d: rosado(r, 150, 60)); [costado(ta, FRENTE - 10, G - 63, z, z + 150, 1, mate) for z in (460, 610)]; [planta(verde[i % 3], 5560 + i * 66, 620 + (i % 2) * 90, 1.5) for i in range(3)]
    espana.cruza(corta, ASF, FRENTE + 96, *ESP, 6120, izq=760, der=300, casas_=casas_, copas=([(verde, 190, 1.1, 640)], [(verde, 190, 1.1, 250)]), medio=None); corta(6120); espana.edificio(6120, 230, 'casona', (196, 172, 140), 'HOTEL', (120, 42, 40))
    corta(5838); espana.semaforo(5852, 20); espana.esquina(5800, 'NECOCHEA')
    # los faroles, los plátanos entre la vereda y la pared, y un par de troncos del lado de la calle, que pasan por delante
    for x in (4890, 5170, 5450, 5838): corta(x); poste(x, 104 if x < 5800 else 76, 132, x in LUCES_C)
    P = platano(150, 200); [(corta(x), planta(P, x, 128, 1.2)) for x in (4870, 5300)]
    tr = tex(16, 200, lambda r, d: [(r(3 + math.sin(y * .02) * 2, y, 10, 1, (168, 158, 132)), r(3 + math.sin(y * .02) * 2, y, 2, 1, osc((168, 158, 132), .7))) for y in range(200)] and [r(azar(4, 10), azar(0, 190), azar(1, 4), azar(3, 10), osc((168, 158, 132), elige([.66, .78, 1.12]))) for _ in range(40)], .03)
    for x in (4950, 5376, 5640): corta(x); panel((x - 8, G - 200, -22), (16, 0, 0), (0, 200, 0), (-.25, -.4, -.88), tr, (0, .1, 1, .2)); torre(x, -22, G - 2, G, 13, 14, (70, 58, 46), 10)

# ---------- la basílica por dentro ----------
NAVE, SACR, PATIO = (0, 1700), (1900, 2340), (2500, 3750)
COLS = [130 + i * 200 for i in range(6)] + [1300]
def basilica():
    nuevo(1893); REV, REV2, OSC_ = (190, 172, 142), (160, 118, 88), (104, 86, 70); X0, X1 = NAVE; ZP, ZC, ZR = 230, 92, 120; PRES = 1390; BANCO_ = (112, 58, 38); grupo('piso')
    # ----- el piso de baldosas grandes color arena, lustradas
    def baldosas(r, d): [(r(x, y, 40, 40, osc((198, 170, 130), azar(.93, 1.05))), r(x, y, 40, 1, (156, 130, 98)), r(x, y, 1, 40, (156, 130, 98)), [r(x + azar(2, 30), y + azar(2, 38), azar(3, 9), 1, osc((198, 170, 130), azar(.88, 1.1))) for _ in range(5)]) for x in range(0, 240, 40) for y in range(0, 200, 40)]
    MO = tex(240, 200, baldosas, .04); tile(MO, X0, X1, -236, ZP, m=(0, .5, 1, .2))
    # ----- la pared de la nave de costado, verde oliva clara, con el zócalo y las molduras crema
    def muro(r, d):
        r(0, 0, 200, 300, ACEITUNA); r(0, 250, 200, 50, osc(CREMA, .84)); r(0, 247, 200, 3, CREMA); r(0, 250, 200, 1, OSC_); r(0, 290, 200, 10, osc(CREMA, .66)); r(0, 70, 200, 4, CREMA); r(0, 74, 200, 1, OSC_)
        for _ in range(5): x = azar(0, 196); [r(x + azar(-1, 1), 76 + i * 5, azar(1, 4), 5, osc(ACEITUNA, .9)) for i in range(int(azar(3, 18)))]
    MU = [tex(200, 300, muro, .03) for _ in range(2)]
    for i, x in enumerate(range(X0, 1500, 200)): w = min(200, 1500 - x); panel((x, G - 300, ZP), (w, 0, 0), (0, 300, 0), (0, 0, -1), MU[i % 2], (0, .03, 1, .4), (0, 0, w, 300))
    plano((X0, G - 300, ZP), (PRES - X0, 0, 0), (0, 0, -(ZP - ZC)), (0, 1, 0), osc(CREMA, .7))
    costado(MU[0], X0, G - 300, -146, ZP, 1); costado(MU[1], X1, G - 300, -146, ZR, -1)
    # ----- la arcada: pilares con su pilastra corintia adelante, arcos con moldura y, arriba, la cornisa que corre
    YB, CAP = G - 112, G - 202
    def capitel(r, d): r(0, 0, 32, 24, osc(CREMA, .84)); r(0, 0, 32, 3, osc(CREMA, 1.08)); r(0, 3, 32, 1, OSC_); [(d.pieslice((a - 4, y, a + 4, y + 13), 180, 360, fill=osc(CREMA, f)), d.line([(a, y + 1), (a, y + 9)], fill=OSC_)) for y, f, o in ((6, 1.04, 0), (13, .9, 4)) for a in range(4 + o, 34, 8)]; r(0, 22, 32, 2, CREMA); [d.ellipse((a, 4, a + 5, 9), outline=OSC_, fill=CREMA) for a in (0, 26)]
    def responsion(r, d): r(0, 0, 60, 112, ACEITUNA); r(0, 0, 60, 3, CREMA); r(0, 3, 60, 1, OSC_); r(0, 4, 60, 6, (134, 112, 92)); [r(a, 5, 2, 3, (176, 154, 124)) for a in range(1, 60, 4)]; r(0, 10, 60, 2, CREMA); r(0, 12, 60, 1, osc(ACEITUNA, .7)); [r(azar(0, 54), azar(16, 90), 3, azar(4, 14), osc(ACEITUNA, .93)) for _ in range(8)]; r(0, 100, 60, 12, osc(CREMA, .8)); r(0, 99, 60, 1, CREMA)
    def fuste(r, d): r(0, 0, 24, 146, CREMA); r(0, 0, 2, 146, osc(CREMA, 1.1)); r(22, 0, 2, 146, osc(CREMA, .74)); [r(azar(3, 20), azar(20, 140), 2, azar(4, 14), osc(CREMA, .92)) for _ in range(7)]
    CA, RE, FU = tex(32, 24, capitel, .02), tex(60, 112, responsion, .03), tex(24, 146, fuste, .03)
    bron = tex(18, 14, lambda r, d: (r(0, 0, 18, 14, (92, 66, 40)), r(1, 1, 16, 12, (64, 46, 32)), [r(3, y, azar(8, 12), 1, (150, 112, 66)) for y in (3, 5, 7, 9)]))
    esta = tex(18, 30, lambda r, d: (d.polygon([(9, 0), (13, 6), (17, 7), (17, 25), (9, 29), (0, 25), (0, 7), (4, 6)], fill=ORO), r(3, 9, 12, 14, (62, 48, 42)), r(5, 12, 3, 10, (140, 60, 48)), r(9, 11, 3, 11, (176, 150, 116)), r(8, 9, 1, 13, (100, 70, 40)), r(5, 11, 8, 1, (100, 70, 40))), .02) # una estación del vía crucis
    for x in COLS:
        caja(x - 30, G - 112, 60, 112, ZC, ZC + 28, ACEITUNA, f=RE, s=RE, ss=(0, 0, 28, 112), m=(0, .06, 1, .35))
        panel((x - 12, G - 180, ZC - 7), (24, 0, 0), (0, 146, 0), (0, 0, -1), FU, (0, .06, 1, .35)); [plano((x + s * 12, G - 180, ZC - 7 if s > 0 else ZC), (0, 0, 7 * s), (0, 146, 0), (s, 0, 0), osc(CREMA, .84)) for s in (-1, 1)]
        caja(x - 16, G - 34, 32, 34, ZC - 12, ZC, osc(CREMA, .9)); caja(x - 18, G - 37, 36, 4, ZC - 14, ZC, osc(CREMA, 1.06)); caja(x - 18, G - 5, 36, 5, ZC - 14, ZC, osc(CREMA, .74)); caja(x - 14, G - 40, 28, 3, ZC - 10, ZC, CREMA)
        caja(x - 16, CAP, 32, 24, ZC - 12, ZC, CREMA, f=CA, s=CA, ss=(0, 0, 12, 24)); panel((x - 9, G - 27, ZC - 12.4), (18, 0, 0), (0, 14, 0), (0, 0, -1), bron, (0, .4, 1, .3))
        if x in (130, 530): panel((x - 9, G - 92, ZC - 7.6), (18, 0, 0), (0, 30, 0), (0, 0, -1), esta, (.03, .25, 1, .2))
    def enjuta(r, d):
        r(0, 0, 200, 180, LILA)
    LISO = tex(100, 180, enjuta, .03); EN = tex(200, 180, enjuta, .03); MOLD = tex(120, 6, lambda r, d: (r(0, 0, 120, 6, CREMA), r(0, 0, 120, 1, osc(CREMA, 1.12)), r(0, 3, 120, 1, osc(CREMA, .66)), r(0, 5, 120, 1, osc(CREMA, .72))), .02)
    for a, b in zip([COLS[0] - 200] + COLS, COLS):
        A, B_ = a + 30, b - 30; arco(A, B_, G - 292, YB, ZC, EN, 14); intrados(A, B_, YB, ZC, ZC + 28, osc(CREMA, .84), 14); panel((a - 30, G - 292, ZC), (60, 0, 0), (0, 180, 0), (0, 0, -1), LISO)
        c, R_ = (A + B_) / 2, (B_ - A) / 2 # la moldura crema del arco, la clave y los triángulos de yeso
        for i in range(16):
            q0, q1 = math.pi * (1 - i / 16), math.pi * (1 - (i + 1) / 16); f = lambda q, r: (c + math.cos(q) * r, YB - math.sin(q) * r, ZC - 1.5); cara(f(q0, R_ + 8), f(q1, R_ + 8), f(q0, R_), f(q1, R_), (0, 0, -1), MOLD, (0, .05, 1, .3), (i * 7, 0, 7, 6))
        caja(c - 5, YB - R_ - 13, 10, 17, ZC - 7, ZC, CREMA); caja(c - 6, YB - R_ - 15, 12, 3, ZC - 8, ZC, osc(CREMA, 1.1))
    panel((COLS[-1] - 30, G - 292, ZC), (PRES - COLS[-1] + 30, 0, 0), (0, 180, 0), (0, 0, -1), LISO); caja(COLS[-1] + 30, G - 112, PRES - COLS[-1] - 30, 5, ZC - 2, ZC + 28, CREMA)
    cor = tex(200, 14, lambda r, d: (r(0, 0, 200, 14, CREMA), r(0, 3, 200, 1, osc(CREMA, .6)), [r(a, 5, 3, 3, osc(CREMA, .66)) for a in range(0, 200, 6)], r(0, 9, 200, 1, osc(CREMA, 1.12)), r(0, 12, 200, 2, osc(CREMA, .7))), .02)
    for x in range(X0, PRES, 200): w = min(200, PRES - x); caja(x, G - 216, w, 14, ZC - 14, ZC, CREMA, f=cor, fs=(0, 0, w, 14))
    caja(X0, G - 240, PRES - X0, 8, ZC - 18, ZC, osc(CREMA, 1.05))
    # ----- las ventanas de vidrio amarillo: vidrio0 es de día y vidrio6 de noche; al anochecer se pasa de una a otra y no se nota el salto
    TON = [(238, 196, 92), (250, 226, 150), (226, 166, 66), (244, 236, 200), (206, 190, 110)]
    def vitral(noche, tema=0):
        def p(r, d):
            f = .3 if noche else 1.12; PL = (58, 50, 44); r(0, 0, 64, 96, (0, 0, 0, 0)); d.pieslice((0, 0, 63, 63), 180, 360, fill=CREMA); r(0, 32, 64, 64, CREMA); d.pieslice((4, 4, 59, 59), 180, 360, fill=PL); r(4, 32, 56, 60, PL); est = np.random.default_rng(40 + tema)
            for x, w, k in ((6, 7, 2), (14, 16, 0), (31, 2, 3), (34, 16, 1), (51, 7, 2)): # paños largos, como en la nave
                for y in range(5, 92, 12):
                    for yy in range(y, min(y + 11, 92)):
                        for xx in range(x, x + w):
                            if yy >= 32 or (xx + .5 - 32) ** 2 + (yy + .5 - 32) ** 2 < 27 ** 2: d.point((xx, yy), fill=osc(TON[k], f * (1.04 if (y // 12 + x) % 2 else .92)))
        return tex(64, 96, p, .02)
    VENT = (230, 430, 630, 1030, 1230); SIL = G - 92; BRILLA = (.95, .7, .5, .34, .22, .12)
    for i, x in enumerate(VENT):
        q = ((x - 38, G - 206, ZP - 1), (76, 0, 0), (0, 114, 0), (0, 0, -1)); V = vitral(False, i)
        for e, b in enumerate(BRILLA): grupo(f'vidrio{e}'); panel(*q, V, (b, .03 * e, 1, 0))
        grupo('vidrio6'); panel(*q, vitral(True, i), (.12, .2, 1, 0))
        grupo('piso'); caja(x - 42, SIL - 1, 84, 5, ZP - 9, ZP, CREMA)
    # ----- la puerta principal, a la izquierda: abierta, cerrada y vencida
    def hoja(r, d, x, y, w, h): r(x, y, w, h, NOGAL); [(r(x + 4, y + b, w - 8, 22, osc(NOGAL, 1.3)), r(x + 5, y + b + 1, w - 10, 20, osc(NOGAL, .86))) for b in range(6, h - 20, 28)]; r(x, y + h // 2 - 2, w, 3, HIERRO); [r(x + a, y + h // 2 - 1, 1, 1, (170, 166, 156)) for a in range(3, w, 7)]
    def portal(ab):
        def p(r, d):
            r(0, 0, 110, 132, CREMA); r(5, 6, 100, 126, OSC_)
            if ab == 2: # las dos hojas para adentro, y la calle con lluvia
                r(9, 10, 92, 122, (70, 78, 98)); [r(9, y, 92, 1, (58 + y // 6, 66 + y // 6, 88 + y // 7)) for y in range(10, 104)]; r(9, 104, 92, 28, (54, 56, 66)); [r(a, 40 + a % 13, 13, 66, (44, 48, 62)) for a in (30, 66)]; [r(a, 58, 3, 46, (34, 34, 40)) for a in (48,)]; [d.line([(a, y), (a - 2, y + 9)], fill=(150, 162, 186)) for a, y in ((36, 20), (52, 34), (64, 16), (74, 48), (44, 70), (60, 84), (70, 98), (40, 108))]
                for P in ([(9, 10), (30, 18), (30, 124), (9, 132)], [(101, 10), (80, 18), (80, 124), (101, 132)]): d.polygon(P, fill=osc(NOGAL, .9)); d.line(P[1:3], fill=osc(NOGAL, 1.5))
                [r(x, y, 13, 20, osc(NOGAL, 1.15)) for x in (13, 85) for y in (24, 52, 80)]; r(8, 71, 21, 3, HIERRO); r(81, 71, 21, 3, HIERRO)
            elif ab: r(9, 10, 92, 122, (12, 14, 22)); d.polygon([(9, 10), (24, 22), (20, 126), (9, 132)], fill=osc(NOGAL, .8)); d.polygon([(101, 40), (84, 52), (92, 132), (101, 132)], fill=osc(NOGAL, .7)); [r(azar(20, 90), azar(110, 130), azar(6, 22), 2, NOGAL) for _ in range(12)]
            else: hoja(r, d, 9, 10, 45, 122); hoja(r, d, 56, 10, 45, 122); r(54, 10, 2, 122, (30, 20, 16)); r(48, 74, 3, 8, ORO); r(59, 74, 3, 8, ORO)
        return tex(110, 132, p, .03)
    for ab, n in ((0, 'puerta'), (1, 'vencida'), (2, 'abierta')):
        T = portal(ab); grupo(n); panel((1, G - 132, -48), (0, 0, 118), (0, 132, 0), (1, 0, 0), T, (0, .05, 1, .3))
    grupo('piso')
    # el coro arriba de la entrada, con su baranda, la columna que lo sostiene y el órgano
    ba = tex(120, 26, lambda r, d: (r(0, 0, 120, 26, CREMA), r(0, 4, 120, 1, OSC_), [r(a, 7, 4, 14, osc(CREMA, .56)) for a in range(3, 120, 8)], r(0, 22, 120, 1, OSC_)), .02)
    for z in range(-26, 90, 120): panel((34, G - 172, z), (0, 0, 120), (0, 26, 0), (1, 0, 0), ba, (0, .05, 1, .3))
    caja(0, G - 150, 36, 6, -30, ZC, osc(CREMA, .9)); torre(26, 82, G - 144, G - 6, 6, 7, CREMA, 10, False); caja(17, G - 6, 18, 6, 73, 91, osc(CREMA, .8)); caja(17, G - 150, 18, 7, 73, 91, osc(CREMA, 1.06))
    ORG = tex(80, 70, lambda r, d: (r(0, 10, 80, 60, (92, 44, 32)), [(r(4 + i * 5, 12 + abs(i - 7) * 2, 4, 50 - abs(i - 7) * 2, (150, 148, 146)), r(4 + i * 5, 12 + abs(i - 7) * 2, 1, 50, (206, 204, 200)), r(4 + i * 5, 50, 4, 3, (60, 56, 56))) for i in range(15)], r(0, 62, 80, 8, (70, 34, 26)), [d.polygon([(a, 10), (a + 8, 0), (a + 16, 10)], fill=(112, 56, 38)) for a in (0, 32, 64)]), .02); panel((3, G - 226, 0), (0, 0, 80), (0, 70, 0), (1, 0, 0), ORG, (0, .2, 1, .3))
    # ----- los bancos de la nave, de punta: se ve el costado tallado y el largo que se va para atrás
    cb = tex(28, 38, lambda r, d: (d.polygon([(1, 4), (0, 1), (4, 0), (7, 3), (8, 12), (10, 20), (27, 21), (27, 25), (23, 27), (25, 37), (18, 37), (17, 30), (9, 28), (8, 37), (0, 37), (3, 24), (1, 12)], fill=BANCO_), d.line([(5, 3), (8, 19)], fill=osc(BANCO_, 1.5)), r(10, 20, 17, 2, osc(BANCO_, 1.5)), r(2, 1, 4, 2, osc(BANCO_, 1.6))), .03)
    def banco(x, z0, z1, y=0, k=BANCO_):
        for z, n in ((z0, -1), (z1, 1)): panel((x, G - 38 - y, z), (28, 0, 0), (0, 38, 0), (0, 0, n), cb, (0, .14, 1, .3))
        caja(x + 8, G - 20 - y, 19, 2.6, z0 + 1, z1 - 1, osc(k, 1.2), m=(0, .16, 1, .3)); caja(x + 2, G - 36 - y, 3, 20, z0 + 1, z1 - 1, k); caja(x + 24, G - 7 - y, 6, 2, z0 + 1, z1 - 1, osc(k, .8))
    for x in BANCOS: banco(x, 30, 76)
    # ----- el presbiterio: los escalones con alfombra, el altar con su mantel, y el retablo dorado adentro del arco
    alf = tex(150, 60, lambda r, d: (r(0, 0, 150, 60, (126, 34, 36)), r(0, 4, 150, 2, ORO), r(0, 54, 150, 2, ORO), [r(azar(0, 140), azar(8, 50), azar(4, 16), 1, (104, 26, 30)) for _ in range(30)])); panel((1400, G - .5, 30), (280, 0, 0), (0, 0, -60), (0, -1, 0), alf, (0, 0, 1, .4))
    ROJO, MB = (128, 32, 36), liso((206, 196, 176)); caja(1416, G - 5, X1 - 1416, 5, 34, ZR, ROJO, f=MB, s=MB, m=(0, .15, 1, .3)); caja(1440, G - 10, X1 - 1440, 5, 44, ZR, ROJO, f=MB, s=MB, m=(0, .15, 1, .3))
    # la pared del presbiterio: oliva abajo, crema arriba del arco, con una pilastra de cada lado
    def pres(r, d): r(0, 0, 310, 300, ACEITUNA); r(0, 0, 310, 150, osc(CREMA, 1.02)); r(0, 148, 310, 3, CREMA); r(0, 151, 310, 2, OSC_); r(0, 154, 310, 6, CREMA); r(0, 160, 310, 1, OSC_); r(0, 270, 310, 30, osc(CREMA, .8)); r(0, 268, 310, 2, CREMA)
    panel((PRES, G - 300, ZR), (X1 - PRES, 0, 0), (0, 300, 0), (0, 0, -1), tex(310, 300, pres, .02), (0, .05, 1, .3)); plano((PRES, G - 300, ZP), (0, 0, ZR - ZP), (0, 300, 0), (-1, 0, 0), osc(ACEITUNA, .84)); plano((PRES, G - 300, ZR), (0, 0, ZC - ZR), (0, 180, 0), (1, 0, 0), osc(LILA, .8))
    for x in (1396, 1672): caja(x, G - 146, 24, 146, ZR - 8, ZR, CREMA, f=FU); caja(x - 4, G - 170, 32, 24, ZR - 13, ZR, CREMA, f=CA, s=CA, ss=(0, 0, 12, 24)); caja(x - 4, G - 32, 32, 32, ZR - 13, ZR, osc(CREMA, .88))
    W_, H_, RX, BASE = 200, 214, 1455, G - 10; C1, C2, C3, HU = (150, 106, 50), (116, 78, 38), (214, 170, 88), (40, 32, 34)
    def retablo(r, d):
        e = lambda a, b, k: d.pieslice((100 - a, 84 - b, 99 + a, 84 + b), 180, 360, fill=k)
        r(0, 0, W_, H_, (0, 0, 0, 0)); e(100, 84, osc(CREMA, 1.1)); e(98, 82, C3); e(96, 80, (142, 104, 80)); e(74, 62, C3); e(72, 60, C1); r(0, 84, W_, 6, CREMA)
        tinta, x = (82, 50, 38), 0; frase = 'VADE FRANCISCE REPARA DOMUM MEAM QUAE LABITUR'; an = [3 if c == ' ' else len(LETRAS[c][0]) + 1 for c in frase]
        for c, w in zip(frase, an): # la frase del arco, letra por letra: derecha arriba, acostada a los costados
            q = math.pi * (.985 - .97 * (x + w / 2) / sum(an)); x += w
            if c == ' ': continue
            g = 90 - math.degrees(q); g = 0 if abs(g) < 32 else math.copysign(90, g) if abs(g) > 66 else g; n = 8; L = Image.new('L', (11 * n, 11 * n)); f = LETRAS[c]
            [L.paste(255, ((2 + a) * n, (2 + b) * n, (3 + a) * n, (3 + b) * n)) for b, l in enumerate(f) for a, e in enumerate(l) if e == '1']
            L = L.rotate(-g, Image.BICUBIC).resize((11, 11), Image.BOX).point(lambda v: 255 if v > 105 else 0); d._image.paste((*tinta, 255), (round(100 + math.cos(q) * 85 - 5), round(84 - math.sin(q) * 72 - 5)), L)
        r(14, 90, 172, H_ - 90, C1); [r(14, y, 172, 1, osc(C1, .8)) for y in (100, 158, 166)]; [r(a, 90, 1, 124, C2) for a in (22, 36, 56, 84, 115, 135, 150, 171)]
        [d.line([(100, 34), (100 + math.cos(q) * 34, 34 - math.sin(q) * 24)], fill=C3) for q in np.arange(0, 3.2, .16)]; d.ellipse((91, 28, 108, 40), fill=C3); d.ellipse((96, 30, 103, 38), fill=(98, 66, 44)) # el sol de arriba
        for x in (36, 146): # los santos de arriba, en sus hornacinas
            d.pieslice((x, 42, x + 17, 60), 180, 360, fill=C3); r(x, 51, 18, 28, C3); d.pieslice((x + 2, 44, x + 15, 59), 180, 360, fill=HU); r(x + 2, 51, 14, 26, HU); d.polygon([(x + 9, 54), (x + 13, 76), (x + 5, 76)], fill=(84, 64, 54)); d.ellipse((x + 7, 50, x + 11, 55), fill=(190, 146, 112))
        d.polygon([(84, 60), (100, 50), (116, 60), (118, 92), (82, 92)], fill=C3); r(90, 48, 20, 8, C1); [r(a, 45, 3, 6, C3) for a in (90, 95, 100, 105)]; [r(azar(84, 114), azar(58, 88), 3, 2, elige([C1, (240, 204, 120)])) for _ in range(40)] # la corona y los follajes
        d.pieslice((86, 72, 113, 99), 180, 360, fill=(240, 204, 120)); r(86, 85, 28, 34, (240, 204, 120)); d.pieslice((88, 74, 111, 97), 180, 360, fill=(34, 34, 48)); r(88, 85, 24, 33, (34, 34, 48)) # el camarín de la Virgen
        d.polygon([(100, 88), (110, 118), (90, 118)], fill=(222, 206, 172)); d.polygon([(100, 92), (105, 118), (95, 118)], fill=(120, 78, 44)); d.ellipse((97, 82, 103, 90), fill=(212, 170, 134)); r(96, 79, 8, 4, C3); d.polygon([(104, 106), (112, 118), (100, 118)], fill=(176, 34, 48)); r(90, 96, 3, 22, (150, 176, 206)); r(103, 96, 3, 5, (232, 218, 196))
        for a, b, w in ((78, 117, 18), (90, 120, 20), (104, 117, 18), (84, 126, 16), (100, 127, 18)): d.ellipse((a, b, a + w, b + w * .5), fill=(214, 214, 212)); d.arc((a, b, a + w, b + w * .5), 20, 160, fill=(160, 164, 172)) # las nubes
        [d.line([(100, 134), (100 + math.cos(q) * 16, 134 + math.sin(q) * 18)], fill=C3) for q in np.arange(.4, 2.8, .2)]
        for x in (40, 146): # los santos de abajo, sobre repisas con forma de concha
            r(x, 112, 14, 32, C3); r(x + 2, 116, 10, 28, C2); d.polygon([(x + 7, 116), (x + 12, 144), (x + 2, 144)], fill=(92, 70, 56)); d.ellipse((x + 4, 113, x + 9, 119), fill=(196, 152, 118)); d.pieslice((x - 1, 138, x + 14, 156), 0, 180, fill=C3); [d.line([(x + 7, 147), (x + 7 + a, 154)], fill=C2) for a in (-5, 0, 5)]
        for x in (22, 56, 70, 121, 135, 170): r(x, 166, 13, 24, C3); d.ellipse((x + 2, 168, x + 10, 178), outline=C2); d.ellipse((x + 3, 177, x + 9, 187), outline=C2); r(x, 190, 13, 22, C1) # las hojas talladas debajo de cada columna
        d.pieslice((34, 172, 55, 190), 180, 360, fill=CREMA); r(35, 182, 20, 32, (190, 170, 120)); r(44, 184, 7, 30, HU); r(35, 182, 20, 1, C2) # la puertita de la izquierda
        r(147, 166, 26, 48, (118, 22, 32)); r(147, 166, 26, 5, (150, 32, 40)); [r(a, 171, 1, 43, (76, 14, 24)) for a in (151, 156, 164, 169)]; r(157, 184, 6, 8, (220, 214, 200)) # y la del cortinado
        r(84, 150, 32, 64, (200, 186, 150)); d.polygon([(82, 158), (100, 146), (118, 158)], fill=C3); d.pieslice((92, 158, 107, 173), 180, 360, fill=HU); r(92, 165, 16, 26, HU); r(99, 162, 2, 26, C3); r(95, 170, 10, 2, C3); [r(a, 160, 3, 54, C3) for a in (85, 112)] # el sagrario
    RT = tex(W_, H_, retablo, .02); panel((RX, BASE - H_, ZR - 1), (W_, 0, 0), (0, H_, 0), (0, 0, -1), RT, (.07, .3, 1, .3))
    # las columnas salomónicas: cilindros con la vuelta pintada
    sal = tex(24, 60, lambda r, d: (r(0, 0, 24, 60, C1), [(d.line([(-2, y + 8), (26, y)], fill=(250, 214, 130), width=3), d.line([(-2, y + 12), (26, y + 4)], fill=C2, width=1)) for y in range(-14, 64, 10)]), .02); br = (.06, .5, 1, .25)
    def salomon(x, y0, y1, g): torre(RX + x, ZR - 3 - g, BASE - H_ + y0, BASE - H_ + y1, g, g, C3, 10, False, sal, br); [caja(RX + x - g - 1.5, BASE - H_ + y, g * 2 + 3, 3, ZR - 5 - g * 2, ZR - 1, C3, m=br) for y in (y0 - 3, y1)]
    [salomon(x, 103, 163, 4.6) for x in (28, 62, 77, 127, 142, 176)]; [salomon(x, 47, 80, 2.6) for x in (62, 72, 128, 138)]
    for a, w in ((20, 16), (54, 31), (119, 31), (168, 16)): caja(RX + a, BASE - H_ + 90, w, 10, ZR - 17, ZR - 1, C3, f=tex(w, 10, lambda r, d: (r(0, 0, w, 10, C3), r(0, 2, w, 1, C2), r(2, 4, w - 4, 4, (206, 206, 200)), r(0, 9, w, 1, C2))), m=br)
    caja(RX + 58, BASE - H_ + 82, 84, 3, ZR - 6, ZR - 1, C3, m=br)
    # las arañas de cristal, prendidas
    for x, y, z in ((1500, 60, 90), (1610, 60, 90), (1527, 82, 104), (1583, 82, 104)): tubo((x, G - y, z), (x, BASE, z), .8, C3) if y == 60 else None; [caja(x - 7 + i * 3, G - y - 5 - (2 - abs(i - 2)) * 2, 1.6, 5, z - 1, z + 1, (255, 232, 176), m=(1.5, 0, 0, 0)) for i in range(5)]; caja(x - 8, G - y, 16, 2, z - 2, z + 2, C3, m=br)
    def mantel(r, d): r(0, 0, 90, 34, (190, 170, 124)); r(12, 14, 66, 20, (170, 146, 98)); [r(a, 12, 3, 22, (214, 190, 140)) for a in (6, 28, 58, 80)]; r(0, 0, 90, 10, (236, 232, 222)); [d.ellipse((a, 7, a + 6, 13), fill=(236, 232, 222)) for a in range(-2, 90, 6)]; [r(a + 1, 9, 1, 1, (170, 164, 150)) for a in range(0, 90, 6)]; r(42, 18, 6, 12, ORO)
    caja(1500, G - 44, 90, 34, 56, 86, (236, 232, 222), f=tex(90, 34, mantel, .02), m=(0, .2, 1, .2)); caja(1540, G - 58, 10, 14, 68, 78, ORO, m=(.12, .5, 1, .2)); torre(1545, 73, G - 63, G - 58, 1, 6, ORO, 8, False)
    # las banderas y el cortinado rojo
    for x, k in ((1430, ((120, 170, 210), (232, 232, 228), (120, 170, 210))), (1444, ((226, 196, 80), (226, 196, 80), (232, 232, 228)))): tubo((x, G - 86, 104), (x, G - 10, 104), .9, C3); panel((x, G - 82, 103), (13, 0, 0), (0, 44, 0), (0, 0, -1), tex(13, 44, lambda r, d: ([r(i * 4.4, 0, 5, 44, c) for i, c in enumerate(k)], [d.line([(a, 0), (a + 3, 44)], fill=osc(k[1], .7)) for a in (3, 8)])), (0, .05, 1, .3))
    cu = tex(60, 130, lambda r, d: (r(0, 0, 60, 130, (134, 24, 36)), [r(a, 0, 2, 130, osc((134, 24, 36), f)) for a, f in zip(range(0, 60, 5), (.6, 1.2, .7, 1.3) * 3)], r(0, 0, 60, 3, ORO))); panel((X1 - 2, G - 140, 100), (0, 0, -60), (0, 130, 0), (-1, 0, 0), cu, (0, .05, 1, .4))
    panel((1326, G - 92, ZP - 1.4), (52, 0, 0), (0, 92, 0), (0, 0, -1), tex(52, 92, lambda r, d: (r(0, 0, 52, 92, CREMA), hoja(r, d, 5, 6, 42, 86), r(38, 48, 3, 6, ORO))), (0, .04, 1, .3)) # la puerta de la sacristía
    # ----- el mausoleo de Merceditas, el confesionario, el atril con la Biblia, la pila
    def mau(r, d):
        cl, os_ = osc(MARMOL, 1.08), osc(MARMOL, .7); r(0, 0, 100, 90, MARMOL); [d.line([(azar(0, 100), 0), (azar(0, 100), 90)], fill=osc(MARMOL, .88)) for _ in range(10)]; d.polygon([(0, 17), (50, 0), (99, 17)], fill=cl); d.line([(0, 17), (50, 0), (99, 17)], fill=os_); r(0, 17, 100, 2, os_)
        for a in (4, 87): r(a, 19, 9, 60, cl); r(a + 8, 19, 1, 60, os_)
        r(18, 24, 64, 31, (62, 66, 66)); r(20, 26, 60, 27, (52, 56, 56)); letrero(r, 'MERCEDES', 50 - largo('MERCEDES') / 2, 29, ORO); letrero(r, 'TOMASA', 50 - largo('TOMASA') / 2, 41, ORO); r(16, 60, 68, 18, (126, 92, 52)); r(16, 60, 68, 2, (176, 134, 76)); [r(a, 64, 8, 10, (104, 74, 42)) for a in range(20, 80, 12)]; r(0, 79, 100, 11, osc(MARMOL, .9)); r(47, 6, 6, 8, (150, 116, 60))
    caja(380, G - 90, 100, 90, 196, ZP - 1, MARMOL, f=tex(100, 90, mau, .02), m=(0, .25, 1, .2)); caja(372, G - 6, 116, 6, 186, ZP - 1, osc(MARMOL, .92))
    conf = tex(84, 88, lambda r, d: (r(0, 0, 84, 88, NOGAL), r(0, 0, 84, 5, osc(NOGAL, 1.4)), r(28, 12, 28, 70, (96, 28, 34)), [r(a, 12, 1, 70, (66, 18, 24)) for a in range(30, 56, 5)], [(r(a, 14, 18, 68, osc(NOGAL, .7)), [r(a + 3 + i * 3, 30 + j * 3, 1, 1, (190, 150, 90)) for i in range(5) for j in range(6)]) for a in (5, 61)])); caja(966, G - 88, 84, 88, 190, ZP - 1, NOGAL, f=conf, m=(0, .06, 1, .3))
    # el altar del costado, crema y dorado, con sus columnitas y su santo
    def lateral(r, d):
        r(0, 0, 110, 170, (204, 196, 172)); [(r(a, 40, 13, 96, (222, 214, 190)), [d.polygon([(a + 6, y), (a + 11, y + 5), (a + 6, y + 10), (a + 1, y + 5)], outline=C3) for y in range(44, 130, 12)], r(a - 2, 34, 17, 6, C3), r(a - 2, 136, 17, 5, C3)) for a in (6, 24, 73, 91)]; r(0, 24, 110, 9, (222, 214, 190)); r(0, 32, 110, 2, C3); r(0, 22, 110, 2, C3); d.polygon([(20, 22), (55, 2), (90, 22)], fill=(222, 214, 190), outline=C3)
        d.pieslice((40, 40, 69, 70), 180, 360, fill=C3); r(40, 55, 30, 74, C3); d.pieslice((42, 42, 67, 68), 180, 360, fill=(74, 76, 88)); r(42, 55, 26, 72, (74, 76, 88)); d.polygon([(55, 66), (65, 126), (45, 126)], fill=(98, 70, 52)); d.ellipse((50, 54, 60, 67), fill=(200, 154, 118)); r(53, 82, 2, 44, (222, 208, 180)); r(48, 84, 6, 6, (200, 154, 118)); r(0, 141, 110, 29, (190, 182, 158)); r(0, 141, 110, 2, C3); [d.rectangle((a, 147, a + 28, 165), outline=C3) for a in (6, 41, 76)]
    caja(775, G - 170, 110, 170, 204, ZP - 1, CREMA, f=tex(110, 170, lateral, .02), m=(.02, .2, 1, .3)); caja(768, G - 34, 124, 34, 184, 206, (214, 206, 184), m=(0, .15, 1, .2)); caja(768, G - 36, 124, 3, 182, 206, (236, 232, 222))
    # el púlpito, en el último pilar: blanco y dorado, con su techito
    pu = tex(96, 34, lambda r, d: [(r(i * 12, 0, 12, 34, (226, 214, 190)), r(i * 12, 0, 12, 2, C3), r(i * 12, 30, 12, 4, C3), d.rectangle((i * 12 + 2, 5, i * 12 + 9, 26), outline=C3), (r(i * 12 + 5, 9, 2, 12, C3), r(i * 12 + 3, 12, 6, 2, C3)) if i % 2 else (d.ellipse((i * 12 + 4, 9, i * 12 + 7, 13), fill=(196, 150, 116)), r(i * 12 + 4, 13, 4, 10, (104, 78, 60)))) for i in range(8)], .02); x, z = 1300, 66
    torre(x, z, G - 94, G - 60, 17, 17, CREMA, 8, False, pu, (.03, .25, 1, .25)); torre(x, z, G - 60, G - 56, 18.5, 18, C3, 8, False, None, br); torre(x, z, G - 56, G - 44, 15, 5, (214, 196, 152), 8, False); torre(x, z, G - 44, G - 38, 3, 1.4, C3, 8, False, None, br); torre(x, z, G - 97, G - 94, 18.5, 18, C3, 8, False, None, br)
    torre(x, z, G - 150, G - 142, 14, 21, (214, 196, 152), 8); torre(x, z, G - 142, G - 138, 21, 21, C3, 8, False, None, br); caja(x - 8, G - 140, 16, 46, ZC - 10, ZC - 6, (222, 208, 180))
    # el crucifijo de un pilar, con su repisa
    x, z = 930, ZC - 12; caja(x - 2, G - 142, 4, 74, z - 2, z + 2, NOGAL); caja(x - 17, G - 126, 34, 4, z - 2, z + 2, NOGAL); panel((x - 16, G - 128, z - 3), (32, 0, 0), (0, 48, 0), (0, 0, -1), tex(32, 48, lambda r, d: (r(0, 0, 32, 48, (0, 0, 0, 0)), d.line([(1, 3), (13, 8)], fill=(214, 178, 146), width=2), d.line([(30, 3), (18, 8)], fill=(214, 178, 146), width=2), d.ellipse((13, 1, 18, 7), fill=(150, 104, 76)), d.polygon([(12, 8), (19, 8), (18, 24), (13, 24)], fill=(214, 178, 146)), r(12, 22, 8, 5, (232, 226, 212)), d.line([(15, 27), (14, 44)], fill=(200, 162, 130), width=3), d.line([(17, 27), (16, 44)], fill=(214, 178, 146), width=2)), .02), (.02, .1, 1, .2)); caja(x - 22, G - 62, 44, 4, ZC - 22, ZC, osc(CREMA, 1.06)); caja(x - 18, G - 58, 36, 5, ZC - 16, ZC, osc(CREMA, .8))
    caja(568, G - 31, 5, 31, 34, 39, NOGAL); caja(560, G - 3, 21, 3, 28, 46, NOGAL); bib = tex(28, 18, lambda r, d: (r(0, 0, 28, 18, (66, 30, 26)), r(1, 1, 12, 15, (232, 224, 200)), r(15, 1, 12, 15, (232, 224, 200)), [r(x, y, 10, 1, (120, 112, 100)) for x in (2, 16) for y in range(3, 15, 2)], r(16, 9, 10, 1, (176, 40, 36)))); cara((557, G - 44, 44), (585, G - 44, 44), (557, G - 32, 30), (585, G - 32, 30), (0, -.75, -.66), bib, (.06, 0, 1, .1)); plano((557, G - 32, 30), (28, 0, 0), (0, 3, 0), (0, 0, -1), osc(NOGAL, .8))
    torre(118, 40, G - 32, G - 28, 12, 9, MARMOL, 10); torre(118, 40, G - 28, G - 4, 3.6, 5, MARMOL, 8, False); torre(118, 40, G - 4, G, 9, 10, MARMOL, 8)
    # los apliques de bronce de los pilares, con sus lamparitas
    LAM = (330, 730, 1130)
    for x in LAM: caja(x - 2, G - 110, 4, 24, ZC - 9, ZC - 7, C3, m=br); [(tubo((x, G - 96, ZC - 8), (x + a, G - 100, ZC - 18), .8, C3), caja(x + a - 2, G - 109 - (3 if a == 0 else 0), 4, 8, ZC - 20, ZC - 16, (255, 232, 176), m=(1.6, 0, 0, 0))) for a in (-10, -5, 0, 5, 10)]
    # ----- lo que se apila contra la puerta: se ve de a uno
    def tirado(x, y, z0, z1, g): # un banco parado o cruzado contra algo
        q = GRUPOS.get(_g[0], []); n = len(q); banco(x, z0, z1); c, s = math.cos(g), math.sin(g)
        for v in GRUPOS[_g[0]][n:]:
            dx, dy = v[:, 0] - (x + 14), v[:, 1] - G; v[:, 0] = x + 14 + dx * c - dy * s; v[:, 1] = G - y + dx * s + dy * c; nx, ny = v[:, 5].copy(), v[:, 6].copy(); v[:, 5] = nx * c - ny * s; v[:, 6] = nx * s + ny * c
    for i, (x, y, z0, z1, g) in enumerate(((22, 0, 6, 64, 0), (18, 38, 4, 60, .12), (44, 6, 10, 62, -.5))): grupo(f'tapa{i + 1}'); tirado(x, y, z0, z1, g)
    # el que Josefa lleva empujando
    grupo('empujado'); banco(0, -14, 26); banco(20, -14, 26)

    # ---------- la sacristía ----------
    grupo('sacristia'); A, B_ = SACR; CAL = (188, 180, 160); TC = 72; HS = int(G) - TC # a la medida de los personajes, como los negocios del Cap. 5
    sm = tex(220, HS, lambda r, d: (r(0, 0, 220, HS, CAL), [r(azar(0, 210), azar(0, 66), azar(8, 40), azar(2, 6), osc(CAL, azar(.92, 1.05))) for _ in range(40)], r(0, 74, 220, 37, osc(NOGAL, 1.2)), [r(a, 76, 1, 35, osc(NOGAL, .7)) for a in range(0, 220, 16)], r(0, 73, 220, 2, osc(NOGAL, 1.6)), r(0, HS - 5, 220, 5, osc(NOGAL, .7)), [[r(x + azar(-1, 1), i * 4, azar(1, 4), 4, osc(CAL, .84)) for i in range(int(azar(4, 14)))] for x in (azar(0, 216) for _ in range(5))]))
    pared(sm, A, B_, TC, 84); tab = tex(220, 200, lambda r, d: [(r(0, y, 220, 11, osc((104, 74, 50), azar(.84, 1.06))), r(0, y + 11, 220, 1, (52, 36, 26)), [r(q + y * 7 % 60, y, 1, 11, (52, 36, 26)) for q in range(0, 220, 74)]) for y in range(0, 200, 12)]); tile(tab, A, B_, -116, 84, m=(0, .15, 1, .3))
    vig = tex(220, 200, lambda r, d: (r(0, 0, 220, 200, osc(CAL, .7)), [r(a, 0, 8, 200, osc(NOGAL, .9)) for a in range(10, 220, 35)])); [cara((x, TC, z), (x + 220, TC, z), (x, TC, z + h), (x + 220, TC, z + h), (0, 1, 0), vig, (0, 0, 1, .2), (0, 0, 220, h)) for x in (A, A + 220) for z, h in ((-116, 200), (-260, 144))]
    sl = tex(200, HS, lambda r, d: (r(0, 0, 200, HS, osc(CAL, .9)), r(0, 74, 200, 37, osc(NOGAL, 1.1)))); [(costado(sl, A, TC, a, b, 1), costado(sl, B_, TC, a, b, -1)) for a, b in ((-116, 84), (-260, -116))]
    for x, k in ((1948, NOGAL), (2024, osc(NOGAL, .8)), (2290, osc(NOGAL, 1.15))): panel((x - 17, G - 62, 83.4), (34, 0, 0), (0, 62, 0), (0, 0, -1), tex(34, 62, lambda r, d: (r(0, 0, 34, 62, osc(k, .5)), r(3, 3, 28, 59, k), [r(q, 3, 1, 59, osc(k, .7)) for q in range(3, 31, 6)], r(3, 13, 28, 2, HIERRO), r(3, 47, 28, 2, HIERRO), r(26, 32, 2, 4, ORO))), (0, .05, 1, .3))
    # el cuadro que mandó Cris: las ruinas de San Francisco después del terremoto de 1861, con el sol verde (el chico está en arte/, en la raíz; de cerca se ve arte/cuadro-1861.png, de acá)
    cu = Image.open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', 'arte', 'cuadro-1861-chico.png')).convert('RGB'); CW, CH = cu.size
    panel((2160 - CW / 2, G - 38 - CH, 82.6), (CW, 0, 0), (0, CH, 0), (0, 0, -1), tex(CW, CH, lambda r, d: d._image.paste(cu, (0, 0)), 0), (.2, .1, 1, .2)); [tubo((2160 + a, 74, 83), (2160 + a, G - 38 - CH, 83), .4, HIERRO) for a in (-14, 14)]
    com = tex(76, 27, lambda r, d: (r(0, 0, 76, 27, osc(NOGAL, 1.05)), [(r(2 + a * 25, 3 + b * 8, 22, 7, osc(NOGAL, 1.35)), r(11 + a * 25, 5 + b * 8, 4, 2, ORO)) for a in range(3) for b in range(3)])); caja(2122, G - 27, 76, 27, 56, 80, NOGAL, f=com, m=(0, .1, 1, .3)); caja(2132, G - 32, 14, 5, 62, 74, (222, 214, 194)); torre(2186, 68, G - 37, G - 27, 2, 3.4, ORO, 8)
    rop = tex(36, 66, lambda r, d: (r(0, 0, 36, 66, osc(NOGAL, .9)), r(3, 4, 30, 59, (20, 16, 18)), [(d.polygon([(a, 9), (a + 7, 9), (a + 9, 54), (a - 2, 54)], fill=k), r(a + 3, 10, 1, 43, ORO)) for a, k in ((6, (206, 200, 184)), (15, (118, 34, 40)), (24, (62, 92, 62)))], r(3, 7, 30, 1, HIERRO))); caja(2222, G - 66, 36, 66, 60, 83, NOGAL, f=rop, fs=(0, 0, 36, 66))
    tubo((2080, TC, 20), (2080, 86, 20), .5, (40, 40, 44)); torre(2080, 20, 84, 89, 2, 6.4, (92, 72, 50), 8, False); torre(2080, 20, 89, 92, 2.4, 1.4, (255, 228, 160), 6, False, None, (1.8, 0, 0, 0))

    # ---------- el patio ----------
    A, B_ = PATIO; grupo('patio'); PD = (112, 108, 104)
    loz = tex(240, 200, lambda r, d: ([(r(x, y, 29, 24, osc(PD, azar(.84, 1.1)))) for y in range(0, 200, 25) for x in range(-(y // 25 % 2) * 15, 240, 30)], [r(azar(0, 200), azar(0, 196), azar(14, 50), 2, (62, 70, 80)) for _ in range(18)], [r(azar(0, 236), azar(0, 196), 3, 1, (84, 98, 58)) for _ in range(50)])); tile(loz, A, B_, -206, 124, m=(0, .5, 1, .3))
    lp = ladrillos(210, 210, osc(LADR, .9), 14); gal = tex(210, 180, lambda r, d: (r(0, 0, 210, 180, (92, 78, 66)), r(0, 130, 210, 50, (76, 58, 50))))
    for x in range(A, B_, 210): # la galería del claustro
        a, b = x + 14, x + 196; arco(a, b, G - 172, G - 78, 124, tex(182, 100, lambda r, d: (r(0, 0, 182, 100, REV), [d.arc((-1 - q, 3 - q, 182 + q, 186 + q), 180, 360, fill=osc(LADR, 1.05 + q * .02), width=4) for q in (0, 4)], r(0, 0, 182, 5, osc(PIEDRA, 1.1)), r(0, 5, 182, 2, OSC_))))
        for q in (x, x + 196): plano((q, G - 172, 124), (14, 0, 0), (0, 172, 0), (0, 0, -1), REV)
        caja(x - 3, G - 80, 20, 5, 120, 138, osc(PIEDRA, 1.05)); caja(x + 193, G - 80, 20, 5, 120, 138, osc(PIEDRA, 1.05)); intrados(a, b, G - 78, 124, 140, osc(REV, .8)); panel((x, G - 172, 206), (210, 0, 0), (0, 172, 0), (0, 0, -1), gal, (0, 0, 1, .3), (0, 0, 210, 172)); plano((x, G - .3, 206), (210, 0, 0), (0, 0, -82), (0, -1, 0), (96, 72, 62))
        te = tex(210, 40, lambda r, d: [(r(q, 0, 9, 40, osc((148, 84, 60), azar(.8, 1.1))), r(q + 8, 0, 2, 40, (84, 46, 36)), [r(q, y, 9, 1, (96, 54, 42)) for y in range(5, 40, 8)]) for q in range(0, 210, 10)]); cara((x, G - 214, 206), (x + 210, G - 214, 206), (x, G - 170, 112), (x + 210, G - 170, 112), (0, -.9, -.42), te, (0, .2, 1, .3))
    costado(lp, A, G - 210, -206, 124, 1); costado(lp, B_, G - 210, -206, 124, -1)
    panel((2536, G - 90, 205), (52, 0, 0), (0, 90, 0), (0, 0, -1), tex(52, 90, lambda r, d: (r(0, 0, 52, 90, osc(PIEDRA, .8)), r(5, 6, 42, 84, (220, 160, 86)), d.polygon([(5, 6), (18, 12), (18, 84), (5, 90)], fill=NOGAL))), (.3, 0, 1, 0))
    alj = ladrillos(96, 30, LADR, 2); torre(2726, 60, G - 30, G, 24, 25, LADR, 12, False, alj); torre(2726, 60, G - 34, G - 30, 27, 27, PIEDRA, 12); [tubo((x, G - 82, 60), (x, G - 32, 60), 1.3, (44, 46, 52)) for x in (2704, 2748)]; tubo((2704, G - 82, 60), (2748, G - 82, 60), 1.3, (44, 46, 52)); torre(2726, 60, G - 80, G - 74, 4, 4, NOGAL, 6) # el aljibe
    planta(copa(110, 120, (54, 84, 44)), 2866, 84, 1.15); caja(2838, G - 9, 56, 9, 70, 98, LADR)
    # la campana vieja, colgada de un armazón de madera, con su soga
    for x in (3000, 3120): caja(x - 4, G - 128, 8, 128, 30, 38, NOGAL, m=(0, .15, 1, .4)); tubo((x + (-22 if x < 3050 else 22), G, 34), (x, G - 60, 34), 3, osc(NOGAL, .9))
    caja(2988, G - 134, 144, 9, 28, 40, osc(NOGAL, 1.1), m=(0, .15, 1, .4)); caja(2990, G - 4, 140, 4, 20, 48, PIEDRA)
    grupo('campana'); BR = (118, 104, 62); bt = tex(64, 44, lambda r, d: (r(0, 0, 64, 44, BR), [r(a, 0, 2, 44, osc(BR, f)) for a, f in ((4, 1.3), (6, 1.5), (30, .8), (44, .7))], r(0, 7, 64, 1, osc(BR, .6)), r(0, 30, 64, 2, osc(BR, 1.4)), r(0, 33, 64, 1, osc(BR, .6)), [r(azar(0, 62), azar(4, 40), 2, azar(3, 12), (84, 122, 96)) for _ in range(14)]))
    P = [(3, 4), (11, 7), (15, 14), (17, 30), (21, 42), (25, 47)]
    for (r0, y0), (r1, y1) in zip(P, P[1:]):
        n = 14
        for i in range(n):
            f = lambda q, r, y: (math.cos(q / n * math.tau) * r, y, math.sin(q / n * math.tau) * r); a = (i + .5) / n * math.tau; cara(f(i, r0, y0), f(i + 1, r0, y0), f(i, r1, y1), f(i + 1, r1, y1), (math.cos(a) * .95, -.3, math.sin(a) * .95), bt, (0, .4, 1, .2), (i * 64 / n, y0 * .9, 64 / n, max(1, (y1 - y0) * .9)))
    caja(-3, -2, 6, 8, -4, 4, HIERRO); caja(-3, 46, 6, 8, -3, 3, (70, 66, 60)); tubo((0, 6, 0), (0, 50, 0), 1, (70, 66, 60)); caja(17, -1, 26, 3, -2, 2, NOGAL); caja(-17, -4, 36, 4, -3, 3, osc(NOGAL, 1.1))
    grupo('soga'); tubo((0, 0, 0), (0, 74, 0), 1, (196, 176, 130)); caja(-2, 72, 4, 8, -2, 2, (206, 186, 140))
    MOV = {'campana': (3060, G - 124, 34), 'soga': (3100, G - 125, 24), 'empujado': (0, 0, 0)}
    for q in ('campana', 'soga'): GRUPOS[q] = [np.concatenate([t[:, :3] + np.array(MOV[q], 'f'), t[:, 3:]], 1) for t in GRUPOS[q]] # se modelan en el origen; Godot les resta el pivote
    f = lambda x, y, z, e: ((x, y, z), e)
    guarda('basilica', [('sacristia', None, [f(2080, 96, 14, 12000), f(2250, G - 44, 30, 4600)], (1., .7, .4), False), ('patio', (40, 62, -30), [f(2562, G - 40, 170, 20000)], None, True), ('campana', None, [], None, True), ('soga', None, [], None, True),
        ('', None, [f(x, G - 106, 58, 30000) for x in LAM] + [f(830, G - 90, 170, 9000), f(1545, G - 66, 40, 22000), f(430, G - 40, 170, 9000), f(1224, G - 60, 180, 9000), f(1555, G - 150, 62, 26000)], (1., .7, .42), False)], 2048, 2048, lambda k, p: .3 if np.ptp(p, axis=0).max() > 500 else .4, MUESTRAS, tuple(MOV), MOV)
BANCOS = [180 + i * 62 for i in range(5)] + [672 + i * 62 for i in range(8)]

if __name__ == '__main__': {'centro': centro, 'basilica': basilica}[sys.argv[1]]()
