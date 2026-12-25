"""El viaje en la camioneta (Cap. 5): la Costanera al lado del canal Cacique Guaymallén, yendo para el norte, así que de frente se mira al oeste, a la
cordillera. Son cinco tramos de 480 que el juego (scripts/viaje.gd) pone uno atrás del otro en cualquier orden, la camioneta y lo que hay que esquivar.
   MUESTRAS=48 python herramientas/modelar_viaje.py      después: aligera.py y armar_malla.gd -- viaje
Los carriles van en z = -30 y z = 30; el cordón, en z = 74."""
import os
from modelar_cap5 import *

MUESTRAS = int(os.environ.get('MUESTRAS', 48))
ASF, HO, PASTO = (70, 72, 78), (150, 146, 138), (74, 90, 48)
TRAMO, CANAL, ORILLA, FONDO = 480, (98, 226), 240, 330 ## el canal va de z a z; la otra orilla; donde empiezan las casas


def piso():
    """Lo que tienen todos los tramos: la calle, el cordón, la baranda, el canal hundido y la otra mano."""
    def asfalto(r, d):
        r(0, 0, 480, 140, ASF); [r(azar(0, 470), azar(0, 138), azar(6, 40), azar(1, 3), osc(ASF, azar(.86, 1.12))) for _ in range(380)]
        [r(a, 68, 52, 3, (204, 198, 178)) for a in range(14, 480, 96)]; r(0, 5, 480, 2, (196, 190, 172)); r(0, 132, 480, 2, (196, 190, 172)); [r(azar(0, 480), y, azar(4, 14), 2, ASF) for y in (5, 132) for _ in range(16)]
        for _ in range(5): # grietas y parches
            x, y = azar(0, 450), azar(8, 130); [r(x + i * 3, y + math.sin(i * azar(.6, 1.4)) * 3, 4, 1, (46, 48, 54)) for i in range(int(azar(6, 16)))]
        for _ in range(3): r(azar(0, 420), azar(10, 116), azar(24, 60), azar(8, 18), osc(ASF, .82))
        for _ in range(2): x, y = azar(0, 340), azar(20, 110); [r(x, y + q, azar(70, 130), 2, (44, 45, 50)) for q in (0, 13)] # frenadas
        [r(azar(0, 470), azar(0, 138), 5, 2, elige([(196, 188, 170), (122, 96, 62), (92, 104, 58)])) for _ in range(20)]
    AS = [tex(480, 140, asfalto) for _ in range(3)]
    ver = tex(480, 30, lambda r, d: (r(0, 0, 480, 30, PASTO), [r(azar(0, 476), azar(0, 28), azar(3, 12), 1, osc(PASTO, azar(.76, 1.3))) for _ in range(420)], r(0, 24, 480, 6, HO), r(0, 24, 480, 1, osc(HO, .7)), [r(azar(0, 460), azar(0, 22), azar(8, 26), 3, osc((120, 100, 66), azar(.8, 1.1))) for _ in range(12)]))
    pare = tex(480, 34, lambda r, d: (r(0, 0, 480, 34, (138, 134, 124)), [r(a, 0, 1, 34, (108, 104, 96)) for a in range(0, 480, 60)], r(0, 0, 480, 2, (172, 168, 156)), r(0, 22, 480, 12, (92, 96, 84)), [r(x + azar(-1, 1), i * 3, azar(2, 5), 3, (104, 104, 92)) for x in np.arange(6, 480, 22) for i in range(int(azar(2, 10)))], [r(azar(0, 470), azar(20, 32), azar(6, 20), 2, (70, 84, 60)) for _ in range(40)]))
    agua = tex(480, 60, lambda r, d: (r(0, 0, 480, 60, (44, 56, 60)), [r(azar(0, 450), azar(0, 59), azar(8, 44), 1, elige([(70, 92, 98), (96, 120, 124), (34, 44, 50)])) for _ in range(150)], [r(azar(0, 470), azar(0, 58), 5, 2, (112, 92, 62)) for _ in range(12)]), 0)
    bar = tex(480, 24, lambda r, d: ([(r(a, 0, 3, 24, (176, 180, 184)), r(a + 2, 1, 1, 23, (110, 114, 122))) for a in range(0, 480, 40)], [(r(0, y, 480, 1, (186, 190, 194)), r(0, y + 1, 480, 1, (112, 116, 124))) for y in (1, 9)], r(0, 22, 480, 2, (150, 144, 132))), .03) # la baranda de caños: entre medio se ve el canal
    otra = tex(480, 104, lambda r, d: (r(0, 0, 480, 104, osc(PASTO, .9)), [r(azar(0, 476), azar(0, 104), azar(3, 14), 1, osc(PASTO, azar(.7, 1.2))) for _ in range(160)], r(0, 22, 480, 46, osc(ASF, 1.05)), [r(a, 44, 26, 1, (180, 176, 160)) for a in range(10, 480, 62)], r(0, 68, 480, 12, (142, 134, 122)), [r(a, 68, 1, 12, (112, 106, 96)) for a in range(0, 480, 20)]))
    for i in range(5):
        x = i * TRAMO; grupo(f'tramo{i}'); panel((x, G, 72), (480, 0, 0), (0, 0, -140), (0, -1, 0), AS[i % 3], (0, .14, 1, .3)); panel((x, G, -68), (480, 0, 0), (0, 0, -110), (0, -1, 0), AS[(i + 1) % 3], (0, .14, 1, .3), (0, 0, 480, 110))
        panel((x, G - 4, 72), (480, 0, 0), (0, 4, 0), (0, 0, -1), ver, (0, 0, 1, .3), (0, 26, 480, 4)); panel((x, G - 4, CANAL[0]), (480, 0, 0), (0, 0, 72 - CANAL[0]), (0, -1, 0), ver, (0, 0, 1, .3))
        panel((x, G - 28, CANAL[0] - 1), (480, 0, 0), (0, 24, 0), (0, 0, -1), bar, (0, 0, 1, .4))
        panel((x, G + 12, CANAL[1]), (480, 0, 0), (0, 0, CANAL[0] - CANAL[1]), (0, -1, 0), agua, (0, .5, 1, 0), (0, 0, 480, 60)); panel((x, G - 6, CANAL[1]), (480, 0, 0), (0, 20, 0), (0, 0, -1), pare, (0, 0, 1, .4)); panel((x, G - 6, FONDO), (480, 0, 0), (0, 0, CANAL[1] - FONDO), (0, -1, 0), otra, (0, 0, 1, .3))
        plano((x, G - 5.5, 900), (480, 0, 0), (0, 0, FONDO - 900), (0, -1, 0), (62, 74, 48), (0, 0, 1, 0))


def casa(x, w, h, z, k, hondo=120, tejas=False, prende=0):
    """Una casa baja del otro lado: ventanas con reja, puerta, medianera y el tanque."""
    def p(r, d):
        r(0, 0, w, h, k); r(0, 0, w, 3, osc(k, 1.2)); r(0, 3, w, 1, osc(k, .65)); r(0, h - 8, w, 8, osc(k, .6)); [r(azar(0, w), azar(6, h), azar(6, 24), azar(2, 6), osc(k, azar(.9, 1.06))) for _ in range(w * h // 300)]
        n = max(2, w // 34); pu = int(R_(n))
        for i in range(n):
            a = (w - n * 34) / 2 + i * 34 + 7
            if i == pu: r(a, h - 42, 18, 42, (72, 50, 36)); r(a + 2, h - 39, 14, 16, (54, 38, 28)); r(a + 14, h - 22, 2, 2, (200, 170, 90)); continue
            for y in range(h - 40, 6, -40): r(a - 2, y - 2, 24, 26, osc(k, 1.15)); r(a, y, 20, 22, (232, 186, 110) if azar(0, 1) < prende else (34, 42, 54)); r(a, y, 20, int(azar(0, 18)), (124, 112, 94)); [r(a + q, y, 1, 22, (28, 28, 32)) for q in range(0, 21, 4)]; r(a, y + 11, 20, 1, (28, 28, 32))
        for _ in range(w // 24): q = azar(0, w); [r(q + azar(-1, 1), 4 + i * 4, azar(1, 3), 4, osc(k, .82)) for i in range(int(azar(3, 11)))]
    T = tex(w, h, p, .04); panel((x, G - 6 - h, z), (w, 0, 0), (0, h, 0), (0, 0, -1), T, (0, 0, 1, .5)); [plano((q, G - 6 - h, z + (hondo if s < 0 else 0)), (0, 0, -hondo * s if s > 0 else -hondo), (0, h, 0), (s, 0, 0), osc(k, .8)) for q, s in ((x, -1),)]; plano((x + w, G - 6 - h, z), (0, 0, hondo), (0, h, 0), (1, 0, 0), osc(k, .8))
    if tejas:
        te = tex(w, 26, lambda r, d: (r(0, 0, w, 26, (150, 78, 54)), [r(0, y, w, 1, (108, 52, 38)) for y in range(4, 26, 5)], [r(a + (y // 5 % 2) * 3, y, 1, 4, (118, 58, 42)) for y in range(0, 26, 5) for a in range(0, w, 6)]), .06); cara((x - 4, G - 6 - h - 22, z + 40), (x + w + 4, G - 6 - h - 22, z + 40), (x - 4, G - 4 - h, z - 6), (x + w + 4, G - 4 - h, z - 6), (0, -.8, -.6), te, (0, 0, 1, .5))
    else: plano((x, G - 6 - h, z + hondo), (w, 0, 0), (0, 0, -hondo), (0, -1, 0), osc(k, .7)); torre(x + w * .7, z + 30, G - 6 - h - 20, G - 6 - h, 7, 7, (128, 130, 134), 8)
R_ = lambda n: azar(0, n)


def tramos():
    # 0: casas bajas con techo de tejas y el arbolado
    grupo('tramo0')
    for x, w, h, k, t in ((8, 120, 62, (196, 176, 146), True), (136, 104, 74, (150, 160, 156), False), (250, 96, 58, (178, 116, 90), True), (356, 116, 68, (206, 198, 182), False)): casa(x, w, h, FONDO + azar(0, 10), k, tejas=t, prende=.08)
    # 1: el paredón de una bodega: ladrillo, arcos tapiados, y atrás las naves con su chimenea
    grupo('tramo1'); LA = (150, 82, 60)
    def lad(r, d):
        r(0, 0, 440, 84, LA); [r(a, y, 7, 2, osc(LA, azar(.82, 1.14))) for y in range(0, 84, 3) for a in range(-(y // 3 % 2) * 4, 440, 8)]; r(0, 0, 440, 5, osc(LA, 1.25)); r(0, 5, 440, 2, osc(LA, .6)); r(0, 76, 440, 8, (110, 104, 96))
        for a in range(16, 420, 58): d.pieslice((a, 20, a + 40, 60), 180, 360, fill=osc(LA, .62)); r(a, 40, 41, 36, osc(LA, .62)); d.arc((a - 2, 18, a + 42, 62), 180, 360, fill=osc(LA, 1.3), width=2); r(a + 6, 44, 28, 22, (46, 44, 46)); [r(a + 6 + q, 44, 1, 22, osc(LA, .62)) for q in range(0, 29, 7)]
        for _ in range(20): q = azar(0, 440); [r(q + azar(-1, 1), 7 + i * 4, azar(1, 4), 4, osc(LA, .8)) for i in range(int(azar(3, 12)))]
    panel((20, G - 90, FONDO), (440, 0, 0), (0, 84, 0), (0, 0, -1), tex(440, 84, lad, .03), (0, 0, 1, .5)); plano((20, G - 90, FONDO + 40), (440, 0, 0), (0, 0, -40), (0, -1, 0), osc(LA, .7)); [plano((q, G - 90, FONDO + (40 if s < 0 else 0)), (0, 0, -40 * -s), (0, 84, 0), (s, 0, 0), osc(LA, .8)) for q, s in ((20, -1), (460, 1))]
    na = tex(200, 70, lambda r, d: (d.polygon([(0, 26), (100, 0), (200, 26), (200, 70), (0, 70)], fill=osc(LA, .92)), d.line([(0, 26), (100, 0), (200, 26)], fill=(186, 180, 168), width=3), d.ellipse((86, 20, 114, 48), fill=(40, 42, 50)), [r(a, 46, 14, 20, (40, 42, 50)) for a in (30, 156)]), .05)
    for x in (30, 236): panel((x, G - 172, FONDO + 90), (200, 0, 0), (0, 70, 0), (0, 0, -1), na, (0, 0, 1, .4)); plano((x, G - 104, FONDO + 90), (200, 0, 0), (0, 98, 0), (0, 0, -1), osc(LA, .8))
    torre(226, FONDO + 130, G - 236, G - 90, 6, 10, osc(LA, .9), 8)
    # 2: el puente que cruza el canal, con la calle que se va al oeste
    grupo('tramo2'); calz = tex(150, 200, lambda r, d: (r(0, 0, 150, 200, osc(ASF, 1.08)), [r(74, y, 3, 22, (196, 190, 170)) for y in range(6, 200, 40)], [r(azar(0, 140), azar(0, 198), azar(4, 20), 2, osc(ASF, azar(.86, 1.1))) for _ in range(80)]))
    panel((165, G - 6.4, FONDO + 30), (150, 0, 0), (0, 0, 72 - FONDO - 30), (0, -1, 0), calz, (0, .1, 1, .2)); panel((165, G - 6, 900), (150, 0, 0), (0, 0, -570), (0, -1, 0), calz, (0, .1, 1, .2)); plano((165, G - 6, CANAL[0]), (150, 0, 0), (0, 14, 0), (0, 0, -1), HO)
    for x in (157, 315): # las barandas del puente
        caja(x, G - 26, 8, 20, 78, CANAL[1] + 14, (178, 172, 158)); [caja(x - 1.5, G - 32, 11, 28, z, z + 9, (196, 190, 176)) for z in (76, CANAL[1] + 8)]
    for x, s in ((146, 1), (330, 1)): torre(x, 88, G - 118, G, 1.4, 2, (84, 88, 94), 6); caja(x - 5, G - 132, 10, 26, 84, 92, (34, 36, 40), f=tex(10, 26, lambda r, d: (r(0, 0, 10, 26, (30, 32, 36)), [d.ellipse((2, 1 + i * 8, 7, 6 + i * 8), fill=k) for i, k in enumerate(((90, 30, 28), (120, 92, 30), (28, 70, 44)))]), 0))
    casa(4, 128, 70, FONDO + 4, (188, 170, 140), tejas=True); casa(346, 126, 78, FONDO, (134, 142, 150), prende=.06)
    s = 'CENTRO'; w = largo(s, 2) + 20; caja(348, G - 128, w * .9, 22, 92, 95, (28, 96, 62), f=tex(w, 24, lambda r, d: (r(0, 0, w, 24, (232, 236, 228)), r(1, 1, w - 2, 22, (28, 96, 62)), letrero(r, s, 10, 5, (240, 242, 234), 2)), .02), m=(.12, .2, 1, 0)); [caja(x, G - 106, 2.4, 104, 95, 97, (104, 108, 112)) for x in (356, 348 + w * .9 - 10)]
    # 3: los monoblocs y un cartel de chapa pelado
    grupo('tramo3')
    def mono(r, d):
        k = (178, 160, 138); r(0, 0, 150, 150, k); r(0, 0, 150, 4, osc(k, 1.2)); [r(a, 0, 3, 150, osc(k, .82)) for a in (0, 48, 98, 147)]
        for j in range(4):
            y = 14 + j * 35; r(0, y + 30, 150, 2, osc(k, .7))
            for a in (8, 28, 56, 78, 106, 128): r(a - 1, y - 1, 16, 21, osc(k, 1.18)); r(a, y, 14, 19, (236, 190, 112) if azar(0, 1) < .06 else (36, 44, 58)); r(a, y, 14, int(azar(0, 16)), (132, 122, 104)); r(a, y + 15, 14, 1, (26, 28, 32))
            if azar(0, 1) < .8: x = azar(4, 110); [r(x + q * 6, y + 21, 5, int(azar(5, 9)), elige([(176, 60, 50), (210, 204, 190), (66, 96, 140), (88, 120, 80)])) for q in range(5)] # la ropa tendida
    MO = tex(150, 150, mono, .03)
    for x, z in ((14, FONDO + 6), (186, FONDO + 26)): panel((x, G - 156, z), (150, 0, 0), (0, 150, 0), (0, 0, -1), MO, (0, 0, 1, .4)); plano((x + 150, G - 156, z), (0, 0, 70), (0, 150, 0), (1, 0, 0), (140, 124, 106)); plano((x, G - 156, z + 70), (0, 0, -70), (0, 150, 0), (-1, 0, 0), (140, 124, 106)); plano((x, G - 156, z + 70), (150, 0, 0), (0, 0, -70), (0, -1, 0), (110, 104, 96))
    def car(r, d): r(0, 0, 120, 52, (196, 188, 168)); [d.polygon([(a, 0), (a + azar(10, 30), 0), (a + azar(0, 24), 52), (a - 6, 52)], fill=osc(elige([(196, 188, 168), (150, 60, 50), (70, 104, 130)]), azar(.8, 1.1))) for a in range(0, 120, 20)]; [r(azar(0, 116), azar(0, 50), azar(4, 16), azar(3, 10), (120, 116, 108)) for _ in range(16)]; r(0, 0, 120, 1, (90, 92, 96)); r(0, 51, 120, 1, (90, 92, 96))
    panel((352, G - 136, 232), (120, 0, 0), (0, 52, 0), (0, 0, -1), tex(120, 52, car), (0, 0, 1, .3)); [caja(x, G - 86, 3, 82, 234, 237, (94, 98, 104)) for x in (370, 450)]
    # 4: un baldío con el alambrado, y se ve la cordillera entera
    grupo('tramo4'); al = tex(480, 40, lambda r, d: ([r(a, 0, 3, 40, (128, 122, 110)) for a in range(6, 480, 48)], [r(0, y, 480, 1, (104, 106, 110)) for y in (3, 14, 25)], [r(azar(0, 470), 40 - q, azar(1, 4), q, osc((112, 104, 60), azar(.7, 1.2))) for q in map(int, R.uniform(3, 14, 300))]), 0); panel((0, G - 46, FONDO - 6), (480, 0, 0), (0, 40, 0), (0, 0, -1), al, (0, 0, 1, .2))
    casa(380, 90, 52, FONDO + 130, (170, 150, 126), tejas=True); torre(120, FONDO + 210, G - 170, G - 6, 3, 5, (120, 122, 128), 8); torre(120, FONDO + 210, G - 204, G - 170, 22, 16, (172, 176, 178), 10) # el tanque de agua del barrio
    # los árboles, los faroles y los cables, en todos
    AR = [copa(130, 150, k) for k in ((62, 88, 44), (74, 92, 42), (104, 92, 46))]; al_ = tex(34, 170, lambda r, d: (r(15, 120, 4, 50, (74, 62, 52)), [d.ellipse((17 - q - 2, y - 8, 17 + q, y + 9), fill=osc((58, 84, 46), azar(.75, 1.25))) for y in range(10, 140, 7) for q in (min(14, 4 + (y / 9)),)]), .05) # un álamo
    for i, l in enumerate(((60, 210, 330, 440), (110, 400), (60, 400), (170, 340), (250, 60))):
        grupo(f'tramo{i}')
        for a in l: planta(AR[int(azar(0, 3))], a, ORILLA + azar(0, 10), azar(.8, 1.05))
        for a in ((26, 300) if i in (1, 4) else (460,) if i != 2 else ()): planta(al_, a, 92, azar(.8, 1))
        poste(240 if i != 2 else 60, 90, 132, i in (0, 3), 34); q = 240 if i != 2 else 60
    for i in range(5): # recién ahora cada uno va a su lugar
        for q in GRUPOS[f'tramo{i}'][PISO_N[i]:]: q[:, 0] += i * TRAMO


def estorbos():
    """Lo que está cruzado en la calle: cada cosa en su grupo, con el medio en x = 4000, 4400... El juego las repite."""
    piv = {}; quien = lambda n, x: (grupo(n), piv.update({n: (x, 0, 0)}), n.startswith('auto') and plano((x - 54, G - .3, 22), (108, 0, 0), (0, 0, -44), (0, -1, 0), (18, 19, 24), (0, 0, 1, 0)))
    quien('auto0', 4000); auto(4000, 0, (168, 60, 52), roto=True, giro=.1); quien('auto1', 4400); auto(4400, 0, (196, 194, 184), roto=True, giro=-.22); quien('auto2', 4800); auto(4800, 0, (54, 88, 118), roto=True, rural=True, giro=.04)
    quien('contenedor', 5200); con = tex(74, 44, lambda r, d: (r(0, 0, 74, 44, (52, 96, 66)), r(0, 0, 74, 6, (72, 122, 84)), [r(a, 8, 2, 34, (38, 72, 50)) for a in range(8, 74, 14)], r(26, 18, 22, 10, (206, 206, 190)), r(0, 41, 74, 3, (30, 36, 34)))); caja(5163, G - 46, 74, 44, -16, 16, (52, 96, 66), f=con)
    quien('valla', 5600); val = tex(64, 34, lambda r, d: (r(0, 0, 64, 6, (226, 220, 206)), [r(a, 0, 8, 6, ROJO) for a in range(0, 64, 16)], r(0, 14, 64, 6, (226, 220, 206)), [r(a + 8, 14, 8, 6, ROJO) for a in range(0, 64, 16)], r(4, 0, 3, 34, HIERRO), r(57, 0, 3, 34, HIERRO)), 0)
    for z in (-14, 8): panel((5568, G - 34, z), (64, 0, 0), (0, 34, 0), (0, 0, -1), val, (0, 0, 1, 0))
    quien('gomas', 6000)
    for a, b, h in ((-12, -8, 0), (12, -4, 0), (0, 10, 0), (0, 0, 8)): torre(6000 + a, b, G - h - 8, G - h, 12, 12, (30, 30, 34), 10); torre(6000 + a, b, G - h - 8.3, G - h - 8, 6, 6, (12, 12, 14), 8)
    quien('tronco', 6400); T = liso((96, 76, 56))
    for i in range(6): a, b = i / 6 * math.tau, (i + 1) / 6 * math.tau; P = lambda q, x, r_: (6400 + x, G - 9 + math.sin(q) * r_, math.cos(q) * r_ + x * .25); cara(P(a, -60, 9), P(a, 50, 6), P(b, -60, 9), P(b, 50, 6), (0, math.sin((a + b) / 2), math.cos((a + b) / 2)), T, (0, 0, 1, .4), (0, 0, 16, 16))
    def ramas(r, d):
        for _ in range(9): d.line([(4, 30), (azar(30, 84), azar(4, 50))], fill=(84, 66, 48), width=2)
        for f in (.6, .85, 1.1): [d.ellipse((q - n, y - n * .6, q + n, y + n * .6), fill=osc((66, 92, 46), f * azar(.85, 1.15))) for q, y, n in ((44 + math.cos(a) * b * 36, 28 + math.sin(a) * b * 21, azar(3, 8)) for a, b in zip(R.uniform(0, 6.28, 34), R.uniform(0, 1, 34) ** .5))]
    RA = tex(90, 54, ramas, .03); planta(RA, 6450, 14, 1.); planta(RA, 6440, -10, .84)
    quien('caja', 6800); caja(6786, G - 22, 28, 22, -12, 12, (206, 202, 188), f=tex(28, 22, lambda r, d: (r(0, 0, 28, 22, (214, 210, 196)), r(0, 0, 28, 1, (240, 238, 228)), r(0, 10, 28, 1, (150, 146, 134)), cruz(r, 8, 5, 4)), .02), m=(.16, 0, 1, .3))
    COL = (44, 96, 150); quien('bondi', 7200)
    def bondi(r, d): r(0, 0, 250, 80, COL); r(0, 0, 250, 5, osc(COL, 1.4)); r(0, 50, 250, 7, (232, 226, 210)); [(r(a, 12, 32, 28, VIDRIO), d.polygon([(a + 6, 12), (a + 16, 12), (a + 6, 40), (a, 40), (a, 28)], fill=osc(VIDRIO, 1.5))) for a in range(40, 216, 37)]; [(r(a, 10, 24, 66, (48, 56, 66)), r(a + 11, 10, 2, 66, osc(COL, .6))) for a in (8, 144, 220)]; [d.pieslice((a - 17, 64, a + 17, 98), 180, 360, fill=(20, 20, 24)) for a in (58, 196)]; r(0, 76, 250, 4, osc(COL, .5)); [r(azar(0, 240), azar(54, 76), azar(4, 26), 1, osc(COL, .7)) for _ in range(26)]
    x = 7075; panel((x, G - 92, -22), (250, 0, 0), (0, 80, 0), (0, 0, -1), tex(250, 80, bondi), (0, .2, 1, .3)); plano((x, G - 92, 22), (250, 0, 0), (0, 0, -44), (0, -1, 0), (170, 172, 172)); ru = tex(30, 30, lambda r, d: (d.ellipse((0, 0, 29, 29), fill=(26, 26, 30)), d.ellipse((9, 9, 20, 20), fill=(140, 142, 148))), 0)
    co = tex(44, 80, lambda r, d: (r(0, 0, 44, 80, osc(COL, .85)), r(4, 10, 36, 32, VIDRIO), r(4, 60, 7, 5, (190, 44, 40)), r(33, 60, 7, 5, (190, 44, 40)), r(0, 50, 44, 7, (210, 204, 190)))); costado(co, x, G - 92, -22, 22, -1); costado(co, x + 250, G - 92, -22, 22, 1); [panel((x + a - 15, G - 30, -22.6), (30, 0, 0), (0, 30, 0), (0, 0, -1), ru, (0, 0, 1, .2)) for a in (58, 196)]; plano((x + 6, G - .3, 22), (238, 0, 0), (0, 0, -44), (0, -1, 0), (18, 19, 24), (0, 0, 1, 0))
    return piv


if __name__ == '__main__':
    nuevo(1561); piso(); PISO_N = [len(GRUPOS[f'tramo{i}']) for i in range(5)]; tramos(); MOV = {**estorbos(), **camioneta(3600, 0, 'auto')}
    if os.environ.get('VER'):
        import sys; sys.path.insert(0, '/tmp/v'); import pickle; pickle.dump((GRUPOS, AT.copy()), open('/tmp/v/viaje.pkl', 'wb')); sys.exit()
    faroles = [((240, G - 128, 58), 26000), ((3 * TRAMO + 240, G - 128, 58), 26000)]
    guarda('viaje', [('', (60, 50, -34), faroles, None, True)], 2048, 2048, lambda k, p: .34 if p[:, 2].min() < 260 else .2, MUESTRAS, tuple(MOV), {**{f'tramo{i}': (i * TRAMO, 0, 0) for i in range(5)}, **MOV})
