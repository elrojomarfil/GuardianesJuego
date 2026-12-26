"""Los autos y los micros de la calle, modelados sobre la lámina que mandó Cris (trece autos y cuatro micros de los que andan por Mendoza). Se reconocen
por la silueta, los faros y los vidrios: no llevan marcas, escudos ni el nombre de la empresa de micros, porque el juego es público.
Cada auto sale de su contorno de costado (en medidas del juego: 26,5 por metro, así que un sedán mide unos 117 y una persona 45). arma() le da ancho,
hombros, techo más angosto y puntas redondeadas, y le pega el costado, la trompa y la cola pintados a un píxel por medida.
   auto(x, z, color, modelo='gol', giro=0.)     la trompa va a la derecha; giro: mirándolo desde arriba (math.pi: a la izquierda)
   python herramientas/autos.py /tmp/autos.png  la lámina con todos, para mirarlos"""
import math
import numpy as np
from formas import *
from formas import _g

CROMO, NEGRO, GOMA, VIDRIO, PATENTE = (190, 194, 200), (34, 35, 40), (27, 27, 31), (44, 56, 70), (222, 222, 214)
LUZ, NAR, ROJA = (226, 226, 210), (226, 128, 44), (176, 38, 36)

# contorno: de la cola a la trompa, (largo, altura). tramos: cola, luneta, techo, parabrisas, capó, frente (uno menos que puntos; b: la caja de la pickup).
# cint: a qué altura terminan las puertas, atrás y adelante. par: los parantes, (abajo, arriba, ancho). puertas: las líneas. ejes y R: las ruedas.
MODELOS = {
    'fitito': dict(L=88, W=19, cont=[(0, 9), (0, 16), (3, 23), (9, 29), (17, 33.5), (25, 36), (38, 37), (51, 36), (57, 34), (67, 23.5), (77, 22), (84, 18.5), (87, 14), (87, 9)], tramos='ccclttttpkkff', cint=(22.5, 23), par=[(33, 32, 2.4)], puertas=[33, 65], ejes=(17, 70), R=8, rueda='blanca', faro='redondo', cola='fino', parag='cromo', marco=1, k=(222, 186, 92), capo=(3, 4)),
    'cientocuarenta': dict(L=97, W=20.5, cont=[(0, 9), (0, 21), (2, 24), (13, 35), (20, 36), (49, 36), (55, 34.5), (67, 24), (91, 21.5), (95, 20), (96, 9)], tramos='ccltttpkff', cint=(23, 23), par=[(33, 34, 2.6)], puertas=[33, 66], ejes=(17, 78), R=8.2, rueda='chapa', faro='rect', cola='rect', parag='negro', moldura=NEGRO, k=(214, 200, 160)),
    'doce': dict(L=117, W=21.5, cont=[(0, 10), (0, 20), (3, 22), (23, 25.5), (35, 36.5), (43, 38), (66, 38), (72, 36), (84, 25), (111, 22), (115, 21), (116, 10)], tramos='cckltttpkff', cint=(24.5, 24), par=[(33, 39, 3), (57, 57.5, 2.4)], puertas=[36, 57, 82], ejes=(24, 95), R=8.4, rueda='chapa', faro='rect', cola='rect', parag='cromo', marco=1, k=(108, 160, 184)),
    'toro': dict(L=126, W=22.5, cont=[(0, 11), (0, 22), (3, 24), (28, 26), (45, 35.5), (53, 37), (67, 37), (73, 35.5), (85, 26), (119, 24), (124, 22.5), (125, 11)], tramos='cckltttpkff', cint=(25, 25), par=[(33, 41, 13)], puertas=[50, 84], ejes=(26, 98), R=9, rueda='rayos', faro='doble', cola='ancho', parag='cromo', marco=1, moldura=CROMO, baja=1, k=(176, 82, 48)),
    'cronos': dict(L=116, W=23, cont=[(0, 10), (0, 24), (2, 29), (14, 31), (30, 37.5), (42, 39.5), (58, 39.5), (66, 37.5), (85, 27.5), (103, 24.5), (111, 21), (115, 15), (116, 9)], tramos='cckltttpkkff', cint=(28.5, 25), par=[(29, 34, 3), (55, 56, 2.4)], puertas=[33, 56, 80], ejes=(23, 92), R=9, rueda='llanta', faro='filoso', cola='largo', parag='', k=(212, 214, 214)),
    'corola': dict(L=122, W=23.5, cont=[(0, 10), (0, 24), (2, 28), (17, 30), (34, 37), (45, 39), (62, 39), (70, 37), (89, 27.5), (108, 24), (116, 20.5), (121, 15), (122, 9)], tramos='cckltttpkkff', cint=(28, 25), par=[(32, 38, 3), (59, 60, 2.4)], puertas=[36, 60, 85], ejes=(24, 96), R=9, rueda='llanta', faro='filoso', cola='largo', parag='', k=(158, 162, 168)),
    'bora': dict(L=117, W=23, cont=[(0, 10), (0, 25), (3, 28.5), (19, 30), (32, 37.5), (41, 39), (59, 39), (67, 37), (83, 27), (106, 24), (113, 20.5), (116, 15), (117, 9)], tramos='cckltttpkkff', cint=(27, 25), par=[(32, 37, 3.4), (56, 57, 2.4)], puertas=[35, 57, 81], ejes=(24, 95), R=9, rueda='llanta', faro='ovalado', cola='rect', parag='', moldura=0, k=(48, 70, 120)),
    'clasico': dict(L=112, W=21.5, cont=[(0, 10), (0, 23), (3, 27), (20, 28.5), (32, 36.5), (41, 38), (58, 38), (65, 36), (79, 26), (102, 22.5), (109, 19), (111, 14), (112, 9)], tramos='cckltttpkkff', cint=(26, 24), par=[(30, 36, 3), (54, 55, 2.4)], puertas=[33, 55, 78], ejes=(23, 90), R=8.6, rueda='taza', faro='ovalado', cola='rect', parag='', moldura=0, k=(118, 122, 122)),
    'compacto': dict(L=103, W=22, cont=[(0, 10), (0, 23), (3, 28), (11, 36.5), (19, 38.5), (43, 39), (52, 37.5), (71, 27), (91, 22.5), (99, 17.5), (102, 12), (103, 9)], tramos='ccltttpkkff', cint=(27.5, 25), par=[(20, 18, 3.4), (42, 43, 2.4)], puertas=[22, 43, 67], ejes=(18, 83), R=8.8, rueda='taza', faro='gota', cola='alto', parag='', moldura=NEGRO, k=(152, 158, 168)),
    'argo': dict(L=107, W=22.5, cont=[(0, 10), (0, 24), (3, 29), (9, 36.5), (18, 39), (45, 39.5), (55, 37.5), (75, 27.5), (94, 24.5), (102, 21), (106, 15), (107, 9)], tramos='ccltttpkkff', cint=(29, 25.5), par=[(18, 17, 5), (43, 44, 2.4)], puertas=[22, 44, 70], ejes=(19, 85), R=9.2, rueda='llanta', faro='filoso', cola='largo', parag='', k=(158, 34, 38)),
    'furgon': dict(L=107, W=22.5, cont=[(0, 9), (0, 28), (3, 46), (8, 48.5), (56, 49), (64, 46.5), (79, 31), (97, 26), (104, 20.5), (106, 14), (107, 9)], tramos='cltttpkkff', cint=(29.5, 28), par=[(27, 27, 3), (50, 51, 3)], puertas=[27, 51, 76], ejes=(19, 85), R=8.8, rueda='taza', faro='gota', cola='alto', parag='negro', barras=1, moldura=NEGRO, k=(206, 208, 208)),
    'etio': dict(L=101, W=22, cont=[(0, 10), (0, 23), (3, 28), (9, 36), (18, 39.5), (43, 40), (52, 38), (70, 28), (90, 23.5), (97, 19), (100, 13), (101, 9)], tramos='ccltttpkkff', cint=(27, 25.5), par=[(18, 17, 4), (41, 42, 2.4)], puertas=[20, 42, 66], ejes=(17, 82), R=8.6, rueda='taza', faro='gota', cola='alto', parag='', k=(200, 204, 206)),
    'pickup': dict(L=140, W=24, cont=[(0, 15), (0, 31), (51, 31), (53.5, 45), (60, 48), (83, 48), (90, 46), (104, 33), (130, 30), (137, 26), (140, 20), (140, 13)], tramos='cbltttpkkff', cint=(31, 31), par=[(55, 57, 2.4), (77, 78, 2.6)], puertas=[55, 78, 101], ejes=(28, 112), R=11, rueda='tacos', faro='gota', cola='alto', parag='', piso=13, k=(202, 194, 174)),
}
CHICOS, SEDANES = ('fitito', 'cientocuarenta', 'compacto', 'argo', 'etio'), ('doce', 'cronos', 'corola', 'bora', 'clasico')

BAYER = ((0, 2), (3, 1))


def _costado(M, k, roto, sucio):
    """El costado, con la trompa a la derecha. Lo que no se pinta queda abierto: por la boca de cada rueda se ve el hueco."""
    L, cont, R_, piso = M['L'], M['cont'], M['R'], M.get('piso', 7); H = math.ceil(max(h for _, h in cont)) + 1
    ca, ch = map(np.array, zip(*(cont[1:] if cont[1][0] == cont[0][0] else cont)))
    alto = lambda a: float(np.interp(a, ca, ch)); cint = lambda a: M['cint'][0] + (M['cint'][1] - M['cint'][0]) * a / (L * .7)
    pilar = lambda a, h: any(abs(a - (p + (q - p) * (h - cint(a)) / max(1, H - 3 - cint(a)))) < w / 2 for p, q, w in M['par'])
    a_vid, b_vid = [cont[i][0] for i, t in enumerate(M['tramos']) if t in 'lt'][0], [cont[i + 1][0] for i, t in enumerate(M['tramos']) if t == 'p'][0]
    vid = lambda a, h: a_vid + 1 < a < b_vid - 1 and cint(a) + 1 <= h < alto(a) - (2.6 if a < cont[M['tramos'].index('p')][0] else 3.4) and not pilar(a, h)
    mold = M.get('moldura'); mold = osc(k, .72) if mold == 0 else mold
    def p(r, d):
        for x in range(L):
            a = x + .5; t0, c = alto(a), cint(a); base = piso + (2.5 if a < 5 or a > L - 5 else 0)
            for y in range(H):
                h = H - y - .5
                if h > t0 + .4 or h < base: continue
                rueda = min(math.hypot(a - e, h - R_) for e in M['ejes'])
                if rueda < R_ + 1.8: continue
                t = (h - base) / (min(c, t0) - base) if h <= c else 2; tr = (BAYER[y % 2][x % 2] - 1.5) * .035
                if vid(a, h): # el vidrio, con los asientos adentro y el reflejo en diagonal
                    q = (a + h * .9) % 37; f = .62 + .5 * (h - c) / 12; col = osc(VIDRIO, f)
                    if any(abs(a - s) < 3.2 and h < c + 6.5 for s in (b_vid - 27, b_vid - 50 if L > 95 else -9)): col = osc(VIDRIO, .42)
                    if q < 2 or 4 < q < 5: col = osc(VIDRIO, 1.75 if q < 2 else 1.4)
                elif h > c and any(vid(a + i, h + j) for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))): col = CROMO if M.get('marco') else NEGRO
                elif h > c: col = osc(k, 1.3 if h > t0 - 1 else 1.08)
                else:
                    f = 1.32 if t > .95 else 1.14 if t + tr > .8 else 1.02 if t + tr > .6 else .92 if t + tr > .4 else .8 if t + tr > .2 else .66
                    if not mold and abs(t - .7) < .035: f *= .84 # el pliegue de la chapa
                    col = osc(k, f)
                    if mold and .42 < t < .54: col = mold
                    if M['parag'] == 'negro' and t < .34 and (a < 16 - R_ or a > L - 9): col = osc(NEGRO, 1.2)
                    if h < base + 1.6: col = osc(k, .45) if M['parag'] != 'negro' else NEGRO
                    if rueda < R_ + 2.9: col = CROMO if M.get('marco') and L != 88 else osc(k, 1.2 if h > R_ * 1.5 else .55)
                    if sucio and azar(0, 1) < sucio * (1.15 - (h - base) / (6 + 2.5 * math.sin(a * .21))): col = osc((112, 96, 78), .5 + .35 * f)
                d.point((x, y), fill=tuple(col))
        Y = lambda h: H - h; os_ = osc(k, .46)
        for a in M['puertas']: # las hendijas y las manijas
            c = cint(a); [d.point((a, y), fill=os_) for y in range(int(Y(c)), int(Y(piso + 2))) if min(math.hypot(a - e, H - y - R_) for e in M['ejes']) > R_ + 2.5]
        for a in M['puertas'][:-1] if L != 88 else M['puertas'][:1]: h = cint(a) - 3.5; r(a + 2, Y(h), 5, 1, CROMO if M.get('marco') else osc(k, 1.35)); r(a + 2, Y(h) + 1, 5, 1, osc(k, .55))
        lx, cx = max(h for a, h in cont if a > L - 6), max(h for a, h in cont[:3]) # la óptica y el farol de atrás, que dan la vuelta
        if M['faro'] in ('filoso', 'gota', 'ovalado'):
            n = {'filoso': 13, 'gota': 15, 'ovalado': 9}[M['faro']]; y = Y(alto(L - 6)) + (2 if M['faro'] == 'ovalado' else 1); d.polygon([(L - n, y - (1 if M['faro'] != 'ovalado' else 0)), (L - 2, y + 2), (L - 1, y + 6), (L - 5, y + 5)], fill=osc(LUZ, .5 if roto else .92)); d.line([(L - n, y), (L - 3, y + 2)], fill=osc(LUZ, 1.1)); r(L - 4, y + 4, 2, 1, NAR)
        elif M['faro'] in ('rect', 'doble'): r(L - 2, Y(lx - 1), 2, 5, LUZ); r(L - 5, Y(lx - 2), 3, 3, NAR)
        else: d.ellipse((L - 6, Y(20), L - 1, Y(15)), fill=osc(LUZ, .95), outline=CROMO); r(L - 13, Y(18), 2, 1, NAR)
        if M['cola'] == 'alto': d.polygon([(1, Y(cx + 3)), (4, Y(cx + 3)), (6, Y(cx - 6)), (0, Y(cx - 7))], fill=ROJA); r(1, Y(cx - 1), 4, 2, NAR)
        elif M['cola'] == 'largo': d.polygon([(0, Y(cx - 1)), (11, Y(cx - 1.5)), (6, Y(cx - 5)), (0, Y(cx - 6))], fill=ROJA); r(1, Y(cx - 2), 5, 1, osc(ROJA, 1.4))
        else: r(0, Y(cx - 2), 4 if M['cola'] != 'fino' else 2, 5, ROJA); r(0, Y(cx - 5), 3, 1, NAR)
        if M['L'] > 88: a = 11; r(a, Y(cint(a) - 5), 4, 4, osc(k, .8)); r(a, Y(cint(a) - 5), 4, 1, osc(k, .62)) # la tapa de la nafta
        if M.get('baja'): r(M['ejes'][0] + R_ + 5, Y(piso + 3), M['ejes'][1] - M['ejes'][0] - 2 * R_ - 10, 1, CROMO)
        if roto: # el vidrio astillado, las raspaduras y la chapa hundida
            for _ in range(7): a, h = azar(L * .25, L - 4), azar(piso + 3, cint(L) - 3); g = azar(4, 13); d.line([(a, Y(h)), (a - g, Y(h + azar(-2, 2)))], fill=elige([osc(k, .55), osc(k, 1.45), (122, 120, 118)]))
            a, y = b_vid - 24, Y(cint(L * .6) + 6); [d.line([(a, y), (a + math.cos(q) * 9, y + math.sin(q) * 6)], fill=(176, 192, 200)) for q in (.4, 1.5, 2.8, 3.9, 5.3)]
    return tex(L, H, p, .025)


def _punta(M, k, roto, atras):
    """La trompa o la cola de frente, desde el piso hasta donde empieza el capó (o el vidrio de atrás)."""
    W, cont, tr = M['W'], M['cont'], M['tramos']; n = tr.index(next(t for t in tr if t not in 'c')) if atras else tr.index('f'); top = cont[n][1]; H = math.ceil(top) + 1; w = int(W * 2) + 2; m = w / 2; Y = lambda h: H - h; piso = M.get('piso', 7) + 1
    def p(r, d):
        for y in range(H): t = (H - y) / H; r(0, y, w, 1, osc(k, 1.25 if y < 2 else 1.08 if t > .72 else .96 if t > .5 else .82 if t > .34 else .62))
        dos = lambda f: [f(s, m if s > 0 else m) for s in (-1, 1)]; R2 = lambda a, y, b, h, c: (r(m + a, y, b, h, c), r(m - a - b, y, b, h, c)) # en los dos lados
        if atras:
            c = M['cola']; r(4, 3 if c != 'alto' else H * .52, w - 8, 1, osc(k, .6)); y = 4
            if c == 'largo': R2(W - 13, y, 13, 5, ROJA); R2(W - 12, y + 1, 11, 1, osc(ROJA, 1.5)); R2(W - 8, y + 3, 5, 2, (214, 170, 160)); r(m - 9, y + 1, 18, 1, CROMO)
            elif c == 'alto': R2(W - 5, 0, 5, 12, ROJA); R2(W - 4, 4, 3, 3, NAR); R2(W - 4, 8, 3, 2, (214, 206, 196))
            elif c == 'ancho': r(3, y, w - 6, 6, NEGRO); R2(W - 15, y + 1, 13, 4, ROJA); R2(W - 6, y + 1, 4, 4, NAR); r(m - 8, y + 2, 16, 1, CROMO)
            elif c == 'fino': R2(W - 6, y + 4, 4, 7, ROJA); R2(W - 6, y + 9, 4, 2, NAR); [r(m - 9, y + 1 + i * 2, 18, 1, osc(k, .55)) for i in range(4)]
            else: R2(W - 9, y, 8, 7, ROJA); R2(W - 9, y + 2, 8, 2, NAR); R2(W - 9, y + 5, 3, 2, (214, 206, 196))
            r(m - 7, H * .46 if c != 'alto' else H * .6, 14, 5, PATENTE); r(m - 5, (H * .46 if c != 'alto' else H * .6) + 2, 10, 1, (70, 74, 88))
        else:
            f = M['faro']; apag = osc(LUZ, .35) if roto else LUZ
            if f == 'redondo': [d.ellipse((m + s * (W - 5) - 4, 1, m + s * (W - 5) + 4, 9), fill=apag, outline=CROMO) for s in (-1, 1)]; r(m - 9, 5, 18, 1, CROMO); d.ellipse((m - 2, 3, m + 2, 7), fill=ROJA, outline=CROMO)
            elif f in ('rect', 'doble'):
                r(1, 2, w - 2, 9, NEGRO); [r(3, 3 + i * 2, w - 6, 1, (84, 86, 92)) for i in range(4)]
                if f == 'rect': R2(W - 11, 2, 9, 8, apag); R2(W - 11, 2, 9, 1, CROMO); R2(W - 2, 2, 3, 8, NAR)
                else: [d.ellipse((m + s * q - 3.5, 2, m + s * q + 3.5, 9), fill=apag, outline=CROMO) for s in (-1, 1) for q in (W - 5, W - 13)]; r(m - 7, 5, 14, 1, CROMO)
            else:
                alto = {'filoso': 4, 'ovalado': 6, 'gota': 7}[f]; n = {'filoso': 13, 'ovalado': 11, 'gota': 11}[f]
                for s in (-1, 1): d.polygon([(m + s * W, 0), (m + s * (W - n), 3), (m + s * (W - n + 2), 3 + alto * .7), (m + s * W, alto + 1)], fill=apag); d.line([(m + s * (W - 1), alto + 1), (m + s * (W - n + 2), 3 + alto * .7)], fill=(70, 74, 82)); r(m + s * (W - 2) - 1, alto - 1, 2, 2, NAR)
                r(m - W + n + 1, 3, 2 * (W - n) - 2, 3, NEGRO); r(m - W + n + 1, 4, 2 * (W - n) - 2, 1, CROMO)
                d.polygon([(m - W + 7, H * .56), (m + W - 7, H * .56), (m + W - 10, H - piso), (m - W + 10, H - piso)], fill=NEGRO); [r(m - W + 10, y, 2 * W - 20, 1, (70, 72, 78)) for y in range(int(H * .56) + 2, H - piso, 2)]; R2(W - 6, H * .62, 3, 2, (190, 190, 180))
            r(m - 7, H * .52, 14, 5, PATENTE); r(m - 5, H * .52 + 2, 10, 1, (70, 74, 88))
        if M['parag'] == 'negro': r(0, H * .48, w, H - piso - H * .48, NEGRO); r(0, H * .48, w, 1, (70, 72, 78)); r(m - 7, H * .52, 14, 5, PATENTE); r(m - 5, H * .52 + 2, 10, 1, (70, 74, 88))
        r(0, H - piso, w, piso, (24, 24, 28))
        if roto and not atras: [d.line([(azar(2, w - 2), azar(1, H - 8)), (azar(2, w - 2), azar(1, H - 8))], fill=elige([osc(k, .5), (24, 24, 28), osc(k, 1.4)])) for _ in range(8)]
    return tex(w, H, p, .02)


def _vidrio(W0, W1, largo_, k, limpia, roto):
    """El parabrisas o la luneta: abajo mide W0 de medio ancho y arriba W1; los parantes van del color del auto."""
    w, h = int(W0 * 2) + 2, max(3, round(largo_))
    def p(r, d):
        for y in range(h):
            q = W1 + (W0 - W1) * y / h; r(0, y, w, 1, osc(k, 1.05)); r(w / 2 - q + 2, y, 2 * q - 4, 1, NEGRO); r(w / 2 - q + 3, y, 2 * q - 6, 1, osc(VIDRIO, 1.25 - .6 * y / h))
        for a, g in ((.24, 3), (.38, 1), (.74, 2)): d.line([(w * a, h - 2), (w * a + h * .8, 1)], fill=osc(VIDRIO, 1.7), width=g)
        [r(w / 2 + s * W0 * .42 - 4, h * .58, 8, h, osc(VIDRIO, .45)) for s in (-1, 1)] # los asientos
        r(0, 0, w, 1, osc(k, 1.1)); r(3, h - 1, w - 6, 1, NEGRO)
        if limpia: [d.line([(w / 2 + a, h - 2), (w / 2 + a + 11, h - 5)], fill=(18, 18, 22)) for a in (-15, 1)]
        if roto: x, y = w * .35, h * .5; [d.line([(x, y), (x + math.cos(q) * 13, y + math.sin(q) * 8)], fill=(190, 206, 214)) for q in np.arange(0, 6.2, .8)]
    return tex(w, h, p, .02)


def _rueda(R_, tipo):
    def p(r, d):
        n = int(R_ * 2); c = (n - 1) / 2; O = lambda q, k: d.ellipse((c - q, c - q, c + q, c + q), fill=k); O(c, GOMA); O(c - 1, (38, 38, 43)); g = c * .66
        if tipo == 'blanca': O(c - 1, (204, 200, 186)); O(c - 2.4, GOMA); O(g - 1, CROMO); O(g - 2.4, osc(CROMO, .74)); O(1, (236, 238, 240))
        elif tipo == 'llanta': O(g + 1, (74, 78, 86)); O(g, (40, 42, 48)); [d.line([(c, c), (c + math.cos(a) * g, c + math.sin(a) * g)], fill=(178, 182, 190), width=2) for a in np.arange(5) * math.tau / 5 - math.pi / 2]; O(1.2, (206, 208, 214))
        elif tipo == 'rayos': O(g + 1, CROMO); O(g - .4, (44, 46, 52)); [d.line([(c, c), (c + math.cos(a) * g, c + math.sin(a) * g)], fill=(170, 174, 182)) for a in np.arange(8) * math.tau / 8]; O(1.6, CROMO)
        elif tipo == 'taza': O(g + 1, (160, 164, 170)); O(g - 1, (186, 190, 196)); [r(c + math.cos(a) * (g - 1.4) - .5, c + math.sin(a) * (g - 1.4) - .5, 1, 1, (62, 66, 74)) for a in np.arange(8) * math.tau / 8]; O(1.4, (120, 124, 132))
        elif tipo == 'micro': O(g + 1, (112, 114, 120)); O(g - 1, (74, 76, 82)); [r(c + math.cos(a) * (g - 2) - .5, c + math.sin(a) * (g - 2) - .5, 1, 1, (184, 186, 190)) for a in np.arange(8) * math.tau / 8]; O(2, (150, 152, 158))
        else: # de chapa; tacos: la misma, con la cubierta dentada
            if tipo == 'tacos': [r(round(c + math.cos(a) * c), round(c + math.sin(a) * c), 1, 1, (0, 0, 0, 0)) for a in np.arange(0, math.tau, math.tau / 14)]
            O(g + .6, (134, 138, 144)); O(g - 1, (98, 102, 110)); [r(c + math.cos(a) * (g - 1.6) - .5, c + math.sin(a) * (g - 1.6) - .5, 2, 1, (38, 40, 46)) for a in np.arange(6) * math.tau / 6]; O(1.6, (196, 198, 204))
    return tex(int(R_ * 2), int(R_ * 2), p, .02)


class _Lugar:
    """Pone las piezas de un auto en la calle: (largo desde la cola, altura, ancho) a medidas del juego."""
    def __init__(s, x, z, L, giro, m): s.x, s.z, s.L, s.c, s.s, s.m = x, z, L, math.cos(giro), math.sin(giro), m
    def en(s, a, h, b): a -= s.L / 2; return (s.x + a * s.c - b * s.s, G - h, s.z + a * s.s + b * s.c)
    def chapa(s, P, T, uv, hacia, m=None):
        """Un cuadrilátero P (a, h, b) por arriba-izquierda, arriba-derecha, abajo-izquierda, abajo-derecha. uv: en píxeles del dibujo. hacia: para qué lado mira."""
        p = np.array(P, float); n = np.cross(p[1] - p[2], p[3] - p[0]); g = np.linalg.norm(n)
        if g < .2: return
        n = n / g; n = -n if n @ np.array(hacia, float) < 0 else n; N = (n[0] * s.c - n[2] * s.s, -n[1], n[0] * s.s + n[2] * s.c)
        q = [[*s.en(*v), T[0] + min(max(u, .02), T[2] - .02), T[1] + min(max(w, .02), T[3] - .02), *N, *(m or s.m)] for v, (u, w) in zip(p, uv)]; a, b, c, d = q
        GRUPOS.setdefault(_g[0], []).append(np.array([a, b, c, b, d, c], 'f'))
    def color(s, P, k, hacia, m=None): e = 6.; s.chapa(P, liso(k), ((0, 0), (e, 0), (0, e), (e, e)), hacia, m)
    def bloque(s, a0, a1, h0, h1, b0, b1, k, m=None):
        for b, n in ((b0, -1), (b1, 1)): s.color(((a0, h1, b), (a1, h1, b), (a0, h0, b), (a1, h0, b)), k, (0, 0, n), m)
        for a, n in ((a0, -1), (a1, 1)): s.color(((a, h1, b0), (a, h1, b1), (a, h0, b0), (a, h0, b1)), osc(k, .85), (n, 0, 0), m)
        s.color(((a0, h1, b1), (a1, h1, b1), (a0, h1, b0), (a1, h1, b0)), osc(k, 1.12), (0, 1, 0), m)
    def cano(s, p, q, g, k): tubo(s.en(*p), s.en(*q), g, k)
    def ruedas(s, ejes, R_, W, T, lejos, chata=()):
        for i, e in enumerate(ejes):
            y = R_ - (2.5 if i in chata else 0); D = 2 * R_
            for b in (-1, 1):
                f = b * (W - .8); s.chapa(((e - R_, y + R_, f), (e + R_, y + R_, f), (e - R_, y - R_, f), (e + R_, y - R_, f)), T, ((0, 0), (T[2], 0), (0, T[3]), (T[2], T[3])), (0, 0, b), (0, .1, 1, .15))
                if lejos: # de lejos alcanza con lo que se ve de atrás y de adelante
                    for u in (-1, 1): S_ = e + u * R_ * .8; s.color(((S_, y + R_ * .7, f), (S_, y + R_ * .7, f - b * 6), (S_, y - R_, f), (S_, y - R_, f - b * 6)), GOMA, (u, 0, 0), (0, 0, 1, 0))
                    continue
                n = 12; P = lambda j, w: (e + math.cos(j / n * math.tau) * R_ * .98, y + math.sin(j / n * math.tau) * R_ * .98, w)
                for j in range(n): t = (j + .5) / n * math.tau; s.color((P(j, f), P(j + 1, f), P(j, f - b * 6), P(j + 1, f - b * 6)), GOMA if j % 2 else (46, 46, 52), (math.cos(t), math.sin(t), 0), (0, 0, 1, 0))


def _cuerpo(S, M, k, costados, punta, tapas, lejos):
    """La chapa: los dos costados (con hombro y el techo más angosto) y todo lo que va de lado a lado, siguiendo el contorno."""
    L, W, cont, tr = M['L'], M['W'], M['cont'], M['tramos']; piso = M.get('piso', 7); H = costados[0][3]; re = M.get('redondea', 5.)
    ca, ch = map(np.array, zip(*(cont[1:] if cont[1][0] == cont[0][0] else cont))); alto = lambda a: float(np.interp(a, ca, ch)); cint = lambda a: M['cint'][0] + (M['cint'][1] - M['cint'][0]) * a / (L * .7)
    plan = lambda a: W - re * max(0, 1 - min(a, L - a) / (re * 1.8)) ** 2 # visto de arriba, las puntas se cierran
    def medio(a, h):
        w, c = plan(a), cint(a); q = piso + (c - piso) * .6
        return w - 1.6 * max(0, (q - h) / (q - piso)) if h < q else w - (h - q) / (c - q) if h < c else w - 1 - (h - c) * M.get('mete', .3)
    E = sorted({0., 2.5, 6., L - 6., L - 2.5, float(L), *[float(a) for a, _ in cont]}); E = [a for i, a in enumerate(E) if i == 0 or a - E[i - 1] > .6 or a == L]
    if lejos: E = sorted({0., 5., L - 5., float(L), *[float(a) for a, _ in cont[1:-1] if 6 < a < L - 6]})
    for a, b in zip(E, E[1:]):
        f = [lambda a: piso - 1, lambda a: min(alto(a), piso + (cint(a) - piso) * .6), lambda a: min(alto(a), cint(a)), alto]
        if lejos: f = [f[0], f[2], f[3]]
        for lo, hi in zip(f, f[1:]):
            if hi(a) - lo(a) < .3 and hi(b) - lo(b) < .3: continue
            for n, T in ((-1, costados[0]), (1, costados[1])): S.chapa(((a, hi(a), n * medio(a, hi(a))), (b, hi(b), n * medio(b, hi(b))), (a, lo(a), n * medio(a, lo(a))), (b, lo(b), n * medio(b, lo(b)))), T, ((a, H - hi(a)), (b, H - hi(b)), (a, H - lo(a)), (b, H - lo(b))), (0, .1, n))
    N = []
    for (a, h), (b, g) in zip(cont, cont[1:]): u = np.array([a - b, 0.]) if 0 else np.array([-(g - h), b - a], float); N.append(u / np.linalg.norm(u))
    V = [N[0]] + [(p + q) / np.linalg.norm(p + q) for p, q in zip(N, N[1:])] + [N[-1]]; F = (-1, -.55, .55, 1) if not lejos else (-1, 1)
    for i, t in enumerate(tr):
        if t == 'b': continue
        (a, h), (b, g) = cont[i], cont[i + 1]; bul = {'c': 1.8, 'f': 2.2, 'l': .8, 'p': 1.}.get(t, .7) if not lejos else 0; wa, wb = medio(a, h), medio(b, g)
        for p, q in zip(F, F[1:]):
            pt = lambda j, w, e: (cont[j][0] + V[j][0] * bul * (abs(e) < 1), cont[j][1] + V[j][1] * bul * (abs(e) < 1), w * e); A, B_, C_, D_ = pt(i, wa, p), pt(i, wa, q), pt(i + 1, wb, p), pt(i + 1, wb, q)
            if t in 'cf': T = punta[t]; uv = [(T[2] / 2 + v[2] * (1 if t == 'f' else -1), T[3] - y) for v, y in zip((A, B_, C_, D_), (h, h, g, g))]
            else:
                T = tapas(t, i, wa, wb, math.hypot(b - a, g - h)); sube = t == 'l'; y0, y1 = (T[3], 0) if sube else (0, T[3]); uv = [(T[2] / 2 + v[2], y) for v, y in zip((A, B_, C_, D_), (y0, y0, y1, y1))]
            S.chapa((A, B_, C_, D_), T, uv, (N[i][0], N[i][1], 0))
    S.color(((3, 1, -W + 2), (L - 3, 1, -W + 2), (3, 1, W - 2), (L - 3, 1, W - 2)), (16, 17, 22), (0, 1, 0), (0, 0, 1, 0)) # lo que tapa del piso
    S.color(((2, piso - .5, -W + 2), (L - 2, piso - .5, -W + 2), (2, piso - .5, W - 2), (L - 2, piso - .5, W - 2)), (20, 20, 24), (0, -1, 0), (0, 0, 1, 0))
    for e in M['ejes'] if not lejos else (): # el hueco negro de cada rueda
        q = M['R'] + 3; t = min(2 * M['R'] + 3, cint(e) - 1); [S.color(((e - q, t, n * (W - 7.5)), (e + q, t, n * (W - 7.5)), (e - q, piso, n * (W - 7.5)), (e + q, piso, n * (W - 7.5))), (17, 17, 21), (0, 0, n), (0, 0, 1, 0)) for n in (-1, 1)]


def auto(x, z, k=None, modelo='cronos', roto=False, m=(0, .4, 1, .3), giro=0., lejos=False, sucio=.35, carga=None):
    """Un auto con el medio en (x, z) y la trompa a la derecha. lejos: con menos piezas, para los que se ven chicos al fondo. carga: portaequipaje, con bultos si es 2."""
    M = MODELOS[modelo]; k = k or M['k']; L, W = M['L'], M['W']; S = _Lugar(x, z, L, giro, m); cl = (modelo, k, roto and round(x))
    lado = una(('lado', *cl), lambda: _costado(M, k, roto, sucio)); pu = {t: una((t, *cl), lambda: _punta(M, k, roto, t == 'c')) for t in 'cf'}
    def tapas(t, i, wa, wb, largo_):
        if t in 'lp': return una(('vid', t, *cl), lambda: _vidrio(max(wa, wb), min(wa, wb), largo_, k, t == 'p', roto and t == 'p'))
        def p(r, d): # el techo y el capó: la chapa con sus pliegues
            w, h = int(W * 2) + 2, 30; r(0, 0, w, h, osc(k, 1.12)); r(0, 0, 3, h, osc(k, .95)); r(w - 3, 0, 3, h, osc(k, .95))
            if t == 'k': [r(w / 2 + s * W * .5, 0, 1, h, osc(k, .86)) for s in (-1, 1)]; [r(azar(3, w - 6), azar(0, h - 1), 2, 1, elige([(150, 118, 62), (122, 86, 48)])) for _ in range(3)]
        return una(('tapa', t, *cl), lambda: tex(W * 2 + 2, 30, p, .02))
    _cuerpo(S, M, k, (lado, lado), pu, tapas, lejos)
    ru = una(('rueda', M['R'], M['rueda']), lambda: _rueda(M['R'], M['rueda'])); S.ruedas(M['ejes'], M['R'], W, ru, lejos, (1,) if roto and round(x) % 2 else ())
    cint = lambda a: M['cint'][0] + (M['cint'][1] - M['cint'][0]) * a / (L * .7); techo = max(h for _, h in M['cont'])
    if M['parag'] == 'cromo': # el paragolpes de antes: un caño de cromo que abraza la punta
        for a0, a1, s in ((L - 3, L + 2.4, 1), (-2.4, 3, -1)): S.bloque(a0, a1, 9, 12.6, -W + 1, W - 1, CROMO); S.bloque(a0 - .1, a1 + .1, 9, 10, -W + .8, W - .8, osc(CROMO, .55)); [S.bloque(L - 11 if s > 0 else -.5, L + .5 if s > 0 else 11, 9.6, 12.4, *sorted((n * W, n * (W + .9))), CROMO) for n in (-1, 1)]
    elif M['parag'] == 'negro':
        for a0, a1 in ((L - 3, L + 2), (-2, 3)): S.bloque(a0, a1, 8, 14, -W + 1.5, W - 1.5, osc(NEGRO, 1.15))
    if lejos: return
    b_vid = M['cont'][M['tramos'].index('p') + 1][0]; q = cint(b_vid) + 1
    for n in (-1, 1): S.bloque(b_vid - 7, b_vid - 3.6, q, q + 4, *sorted((n * (W - .5), n * (W + 4))), CROMO if M.get('marco') else osc(k, .95)) # los espejos
    if modelo in ('cronos', 'bora', 'compacto', 'argo', 'etio', 'pickup'): S.cano((b_vid - 22, techo, 0), (b_vid - 30, techo + 8, 0), .4, (30, 30, 34))
    if modelo == 'toro': S.cano((L - 32, 25, -W + 5), (L - 33, 41, -W + 5), .4, CROMO)
    if modelo == 'pickup':
        S.color(((1, 25, -W + 3), (52, 25, -W + 3), (1, 25, W - 3), (52, 25, W - 3)), (30, 30, 34), (0, 1, 0), (0, 0, 1, .2)); [S.color(((1, 31, n * (W - 1)), (52, 31, n * (W - 1)), (1, 31, n * (W - 4)), (52, 31, n * (W - 4))), osc(k, 1.15), (0, 1, 0)) for n in (-1, 1)] # la caja abierta
        [S.color(((1, 31, n * (W - 4)), (52, 31, n * (W - 4)), (1, 25, n * (W - 4)), (52, 25, n * (W - 4))), (38, 38, 42), (0, 0, -n)) for n in (-1, 1)]; S.color(((52, 44, -W + 5), (52, 44, W - 5), (52, 25, -W + 5), (52, 25, W - 5)), osc(VIDRIO, .7), (-1, 0, 0))
        [(S.cano((49, 30, n * (W - 4)), (47, 47, n * (W - 7)), 1.1, NEGRO), S.cano((47, 47, n * (W - 7)), (30, 31, n * (W - 4)), .9, NEGRO), S.cano((40, 9, n * W), (100, 9, n * W), 1.4, (70, 72, 78))) for n in (-1, 1)]; S.cano((47, 47, -W + 7), (47, 47, W - 7), 1.1, NEGRO)
    if M.get('barras') or carga:
        t0, t1 = (24, 62) if L < 100 else (12, 58) if M.get('barras') else (37, 73); [S.cano((t0, techo + 3, n * (W - 6)), (t1, techo + 3, n * (W - 6)), .8, NEGRO) for n in (-1, 1)]; [S.cano((a, techo - 1, n * (W - 6)), (a, techo + 3, n * (W - 6)), .7, NEGRO) for a in (t0 + 2, t1 - 2) for n in (-1, 1)]
        if carga: [S.cano((a, techo + 3, -W + 6), (a, techo + 3, W - 6), .6, NEGRO) for a in np.linspace(t0, t1, 5)]
        if carga == 2: S.bloque(t0 + 2, t0 + 14, techo + 3.5, techo + 13, -10, 8, (152, 112, 70)); S.bloque(t0 + 14.5, t0 + 25, techo + 3.5, techo + 11, -11, 4, (134, 98, 62)); S.bloque(t0 + 25.5, t1 - 1, techo + 3.5, techo + 8.5, -10, 9, (42, 44, 52)); S.cano((t0 + 2, techo + 13.4, -3), (t1 - 1, techo + 9, -3), .4, (196, 178, 120))


# ---------- los micros ----------
LETRAS.setdefault('5', '11111 10000 11110 00001 00001 10001 01110'.split()); LETRAS.setdefault('9', '01110 10001 10001 01111 00001 00001 01110'.split())
MICROS = {'rojo': ('1OO', (178, 40, 36), None, None), 'electrico': ('9OO', (178, 40, 36), (40, 42, 50), (96, 206, 70)), 'verde': ('3OO', (178, 40, 36), (46, 132, 66), (224, 222, 208)), 'amarillo': ('5OO', (216, 176, 44), (184, 46, 38), (232, 228, 214))}
MICRO = dict(L=286, W=28, cont=[(0, 10), (0, 72), (3, 79), (8, 81), (274, 81), (281, 79), (284.5, 70), (286, 38), (285.5, 10)], tramos='cctttfff', cint=(90, 90), ejes=(72, 226), R=12.5, piso=9, redondea=6., mete=0.)


def _flanco(num, k, banda, filete, puertas):
    """El costado de un micro, con la trompa a la derecha (el izquierdo se dibuja espejado y sin puertas, para que el número se lea bien)."""
    L, H = 286, 82; X = (lambda a: a) if puertas else (lambda a: L - a); O = NEGRO
    def p(r, d):
        rr = lambda a, y, w, h, c: r(a if puertas else L - a - w, y, w, h, c); pol = lambda P, c: d.polygon([(X(a), y) for a, y in P], fill=c)
        for y in range(H): r(0, y, L, 1, osc(k, 1.3 if y < 2 else 1.12 if y < 8 else 1.05 if 42 < y < 47 else .96 if y < 58 else .84 if y < 68 else .66))
        if banda and num == '9OO': pol([(0, 6), (266, 6), (258, 73), (0, 73)], banda); [pol([(a, 66 - i), (a + 26, 62 - i), (a + 44, 50 - i), (a + 70, 48 - i), (a + 70, 50 - i), (a + 46, 52 - i), (a + 28, 64 - i), (a, 68 - i)], filete) for i, a in ((0, 14),)]
        elif banda: pol([(0, 0), (L, 0), (L, 5), (0, 5)], banda); pol([(0, 40), (22, 40), (76, 73), (0, 73)], banda); pol([(22, 40), (30, 40), (86, 73), (76, 73)], filete); pol([(200, 73), (258, 44), (L, 44), (L, 73)], banda); pol([(192, 73), (250, 44), (258, 44), (200, 73)], filete)
        r(0, 72, L, 1, osc(k, .5)); r(0, 73, L, 9, (48, 50, 56)); rr(4, 11, 262, 30, O)
        for i, a in enumerate(range(8, 262, 32)): # las ventanillas, con la hoja de arriba corrediza y los respaldos
            for y in range(13, 39): rr(a, y, 29, 1, osc(VIDRIO, 1.3 - .75 * (y - 13) / 26))
            rr(a, 21, 29, 1, O); rr(a + 14, 13, 1, 8, O); [rr(a + 4 + q * 13, 30, 8, 9, (62, 60, 74)) for q in (0, 1)]; [d.line([(X(a + q), 38), (X(a + q + 12), 22)], fill=osc(VIDRIO, 1.7)) for q in (3, 6)]
            if i % 3 == 1: rr(a + 6, 14, 2, 14, (190, 170, 70)) # los pasamanos
        for a in (238, 122) if puertas else (): # las puertas, de dos hojas de vidrio
            rr(a - 1, 10, 34, 64, O); [[rr(a + q, y, 14, 1, osc(VIDRIO, 1.25 - .8 * (y - 13) / 58)) for y in range(13, 71)] for q in (1, 17)]; [rr(a + q, 40, 1, 14, (206, 176, 60)) for q in (13, 18)]; [d.line([(X(a + q + 2), 60), (X(a + q + 11), 30)], fill=osc(VIDRIO, 1.6)) for q in (1, 17)]
        if not puertas: rr(262, 14, 18, 26, O); [rr(264, y, 14, 1, osc(VIDRIO, 1.2 - .6 * (y - 16) / 22)) for y in range(16, 38)]
        for a, w in ((14, 40), (100, 18), (166, 44)): rr(a, 60, w, 10, osc(k if not banda or num != '9OO' else banda, .82)); rr(a, 60, w, 1, osc(k, .55)) # las tapas del motor y las baterías
        [rr(17, 50 + i * 2, 24, 1, osc(k, .5)) for i in range(5)] if num != '9OO' else None
        a = 178; r(X(a) if puertas else X(a) - 26, 46, 26, 11, (222, 220, 210)); letrero(r, num, round(X(a) if puertas else X(a) - 26) + 4, 48, (40, 42, 50)) # el número de grupo
        rr(0, 44, 2, 9, ROJA); rr(283, 56, 3, 7, LUZ); [rr(a, 71, 3, 1, NAR) for a in range(20, 270, 50)]
        for e in MICRO['ejes']: a = X(e); d.ellipse((a - 17, H - 30, a + 16, H + 4), fill=osc(k, .55)); d.ellipse((a - 15, H - 28, a + 14, H + 2), fill=(0, 0, 0, 0))
        for _ in range(420): a, y = azar(0, L), 81 - abs(R.normal(0, 6)); d._image.getpixel((min(L - 1, int(a)), int(y)))[3] and r(a, y, 2, 1, (104, 92, 78))
    return tex(L, H, p, .025)


def _cara_micro(num, k, banda, atras):
    w, H = 58, 82
    def p(r, d):
        for y in range(H): r(0, y, w, 1, osc(k, 1.2 if y < 3 else 1. if y < 60 else .8))
        if atras:
            r(6, 8, w - 12, 28, NEGRO); [r(8, y, w - 16, 1, osc(VIDRIO, 1.2 - .6 * (y - 10) / 24)) for y in range(10, 34)]; r(19, 11, 20, 9, (22, 22, 26)); letrero(r, num, 21, 12, (244, 164, 50)); [r(12, 42 + i * 3, w - 24, 1, osc(k, .5)) for i in range(5)]; [(r(a, 42, 5, 8, ROJA), r(a, 50, 5, 4, NAR), r(a, 54, 5, 4, (214, 206, 196)), r(a, 6, 4, 2, ROJA)) for a in (2, w - 7)]; r(22, 60, 14, 5, PATENTE); r(24, 62, 10, 1, (70, 74, 88))
        else:
            r(3, 4, w - 6, 46, NEGRO); r(8, 6, w - 16, 11, (20, 20, 24)); letrero(r, num, 11, 8, (255, 178, 60)); r(30, 9, 17, 1, (214, 140, 46)); r(30, 12, 13, 1, (214, 140, 46)); [r(5, y, w - 10, 1, osc(VIDRIO, 1.3 - .7 * (y - 19) / 30)) for y in range(19, 48)]; [d.line([(a, 46), (a + 18, 20)], fill=osc(VIDRIO, 1.7), width=g) for a, g in ((10, 3), (17, 1), (32, 2))]; [d.line([(w / 2 + a, 47), (w / 2 + a + 14, 40)], fill=(16, 16, 20)) for a in (-17, 2)]
            r(12, 53, w - 24, 2, CROMO); [d.polygon([(m, 55), (m + s * 11, 57), (m + s * 9, 64), (m, 63)], fill=LUZ) for m, s in ((3, 1), (w - 4, -1))]; r(16, 60, w - 32, 6, (44, 46, 52)); r(22, 66, 14, 5, PATENTE); r(24, 68, 10, 1, (70, 74, 88))
        r(0, 73, w, 9, (44, 46, 52))
    return tex(w, H, p, .02)


def micro(x, z, linea='rojo', giro=0., m=(0, .4, 1, .3), lejos=False):
    """Un micro de la ciudad: 286 de largo (acá se acorta un poco), 81 de alto. linea: rojo, electrico, verde o amarillo."""
    num, k, banda, filete = MICROS[linea]; M = MICRO; L, W = M['L'], M['W']; S = _Lugar(x, z, L, giro, m); assert len(M['tramos']) == len(M['cont']) - 1
    der, izq = [una(('micro', linea, q), lambda: _flanco(num, k, banda, filete, q)) for q in (True, False)]; techo = banda if banda and linea != 'electrico' else k
    pu = {t: una(('micro', linea, t), lambda: _cara_micro(num, k, banda, t == 'c')) for t in 'cf'}
    tapas = lambda t, i, wa, wb, l: una(('techo', techo), lambda: tex(W * 2 + 2, 60, lambda r, d: (r(0, 0, 58, 60, osc(techo, 1.1)), [r(a, 0, 1, 60, osc(techo, .85)) for a in (12, 28, 44)]), .03))
    n0 = len(GRUPOS.get(_g[0], [])); _cuerpo(S, M, k, (der, izq), pu, tapas, lejos)
    for q in GRUPOS[_g[0]][n0:]: # el lado izquierdo está dibujado con la trompa a la izquierda
        if izq[0] <= q[:, 3].min() and q[:, 3].max() <= izq[0] + izq[2] and izq[1] <= q[:, 4].min() and q[:, 4].max() <= izq[1] + izq[3]: q[:, 3] = 2 * izq[0] + izq[2] - q[:, 3]
    S.ruedas(M['ejes'], M['R'], W, una(('rueda', 'micro'), lambda: _rueda(M['R'], 'micro')), lejos)
    S.bloque(60, 118, 81, 87 if linea != 'electrico' else 90, -19, 19, osc(techo, .95)); linea == 'electrico' and S.bloque(150, 250, 81, 88, -21, 21, osc(k, .9)) # el aire y las baterías
    if not lejos: [(S.cano((283, 66, n * 26), (291, 68, n * 31), 1.1, NEGRO), S.bloque(289, 292, 52, 67, *sorted((n * 27.5, n * 33)), NEGRO)) for n in (-1, 1)] # las orejas


if __name__ == '__main__':
    import sys
    import horno
    from comun import E
    from PIL import Image as Im
    GIRO = float(sys.argv[2]) if len(sys.argv) > 2 else 0.; nuevo(7); grupo('autos'); todos = list(MODELOS); N = 4
    for i, n in enumerate(todos): auto((i % N) * 175, 0, modelo=n, carga={'cientocuarenta': 1, 'doce': 2}.get(n), giro=GIRO); fila = GRUPOS.pop('autos'); GRUPOS.setdefault('todo', []).extend(q + np.array([0, (i // N) * 74 * (1 if len(sys.argv) < 3 else 1.25), 0] + [0] * 9, 'f') for q in fila)
    for i, n in enumerate(MICROS): micro(60 + (i % 2) * 330, 0, n, giro=GIRO); fila = GRUPOS.pop('autos'); GRUPOS['todo'].extend(q + np.array([0, (4.45 + i // 2 * 1.45) * 74 * (1 if len(sys.argv) < 3 else 1.25), 0] + [0] * 9, 'f') for q in fila)
    print('piezas', len(GRUPOS['todo']))
    Im.fromarray(AT, 'RGBA').save('/tmp/atlas-autos.png'); Q = GRUPOS['todo']; mapa = bpy.data.images.new('luz', 8, 8); mat = horno.material(bpy.data.images.load('/tmp/atlas-autos.png'), mapa); horno.malla('autos', Q, np.zeros((len(Q), 6, 2)), mat, LADO, 8, 8)
    w = bpy.data.worlds.new('w'); E.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (.36, .42, .55, 1)
    sol = bpy.data.lights.new('s', 'SUN'); sol.energy = 3; so = bpy.data.objects.new('s', sol); so.rotation_euler = (.75, .25, 0); E.collection.objects.link(so)
    c = bpy.data.cameras.new('c'); c.type = 'ORTHO'; c.ortho_scale = 720; co = bpy.data.objects.new('c', c); co.location = B(265, 183 + (215 if len(sys.argv) < 3 else 275) - 40, -600); co.rotation_euler = (math.pi / 2, 0, 0); E.collection.objects.link(co); E.camera = co
    E.render.engine = 'CYCLES'; E.cycles.samples = 12; E.cycles.use_denoising = False; E.render.resolution_x, E.render.resolution_y = 1440, 1230 if len(sys.argv) < 3 else 1480; E.render.filepath = sys.argv[1]; E.view_settings.view_transform = 'Standard'; bpy.ops.render.render(write_still=True)
