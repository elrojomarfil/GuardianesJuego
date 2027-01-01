"""Música de EL FORENSE, el jefe de la morgue (Cap. 5): la cinemática, lo que suena mientras se abren los cajones y una propuesta para la pelea.
ORIGINAL, compuesta para el juego; mismos instrumentos que titiritero.py (FluidR3, MIT, más los sintéticos).

    python3 tools/music/forense.py                 # las tres, a music/*.wav; o los nombres que se quieran

Su motivo es el CORTE EN Y de la autopsia: dos voces en espejo alrededor del re que arrancan en los dos hombros (sol sostenido arriba y abajo)
y se juntan, sol-la, fa-si, mi bemol-do sostenido, re; y de ahí el bajo baja derecho por el esternón, de a semitonos: re, do sostenido, do, si...
La de El Titiritero corre (124, en 5/4); este es pesado: 7/8 en 3+2+2, el brazo y dos pasos. Cada compás dura 2,375 s.
  forense_cine   19,75 s, clavada a los planos (ver forense_cine())
  cajones        11,88 s, en lazo: sigue de la cinemática sin corte y aguanta lo que tarde la cámara en los cajones
  forense        32 compases, 76 s, en lazo: la pelea. Arranca de golpe, desde cualquier punto de `cajones`
"""
import sys

import numpy as np

import titiritero as T
from titiritero import (C, SR, Obra, RNG, guarda, nivel, roce, midi, hz, lp, hp, env, drone, metal, scrape, thump, dist_bass, clank, riser, tape_piano, PIANO, CHELO, CONTRABAJO, TREMOLO,
                        PIZZ, TIMBAL, CUERDAS, LENTAS, CORO, VOCES, TROMBON, TUBA, TROMPA, CAMPANA)

VIBRAFONO = 11
CO = 2.375 / 7             # la corchea: del cuerpo que se para (15 s) al final (19,75 s) entran justo dos compases
COMPAS = 7 * CO
GOLPES = (0, 3, 5)         # 3+2+2
Y = (6, 5, 3, 1, 0)        # a cuántos semitonos del re está cada voz: una para arriba, la otra para abajo
BAJA = ('D', 'C#', 'C', 'B', 'Bb', 'A', 'G#', 'A') # el esternón


class Banda:
    """Los que tocan la pelea, y el final de la cinemática."""
    def __init__(self, m):
        self.m, p = m, m.parte
        self.cb, self.chelo, self.piano = p(CONTRABAJO, 1.8, .1), p(CHELO, 5, -.3), p(PIANO, 4, -.15, 3000)
        self.cortas, self.trem, self.arcos = p(CUERDAS, 2.2, .25), p(TREMOLO, 1.6, .2, 5400), p(CUERDAS, 1.0, -.1, 4800)
        self.trombon, self.tuba, self.trompa = p(TROMBON, .65, .3, 3000), p(TUBA, .65, 0), p(TROMPA, 1.35, -.35)
        self.coro, self.timbal, self.campana, self.vibra = p(CORO, 1.3, 0, 4200), p(TIMBAL, 1.9, .1), p(CAMPANA, 2.5, -.3), p(VIBRAFONO, 2.2, .4)

    def mazo(self, t, v=1.0, lleno=False):
        """El brazo (un golpe enorme) y dos pasos."""
        self.m.put(C.bombo(.62 * v), t)
        self.m.put(metal(58, .55 * v, 2.5), t, .2)
        self.piano.notas(t, ['D1', 'G#1'], 2 * CO, 104 * v, .003)
        for k, n, a in ((0, 'D2', 1.0), (3, 'A1', .72), (5, 'G#1', .8)) + (((4.5, 'A1', .5), (6, 'D2', .6), (6.5, 'D2', .7)) if lleno else ()):
            self.timbal.nota(t + k * CO, n, .5, 104 * v * a, .003)
            if k:
                self.m.put(C.bombo(.26 * a * v), t + k * CO)
        if lleno:
            self.m.put(clank(.4 * v), t + 3 * CO, -.45)
            self.m.put(clank(.5 * v), t + 5 * CO, .45)

    def sierra(self, t, raiz='D', v=1.0):
        """Semicorcheas de cuerdas graves, ida y vuelta, como una sierra."""
        r = midi(raiz + '2')
        r -= 12 * (r > 41)
        for k in range(14):
            d = (0, 0, 12, 0, 1, 0, 0, 12, 0, 1, 0, 6, 0, 1)[k]
            f = (1.2 if k in (0, 6, 10) else .8 if k % 2 else .92) * v
            self.chelo.nota(t + k * CO / 2, r + d, CO * .36, 86 * f, .003)
            if k % 2 == 0:
                self.cb.nota(t + k * CO / 2, r - 12 * (r > 38), CO * .7, 92 * f, .003)
                self.m.put(dist_bass(440 * 2 ** ((r - 69) / 12), CO * .7, .17 * f), t + k * CO / 2)

    def corte(self, t, v=100, coro=True, cola=4, agudo=False):
        """El motivo, en dos compases: las dos voces se juntan en el re."""
        for d, k, l in zip(Y, (0, 3, 5, 7, 10), (3, 2, 2, 3, cola)):
            x, dur = t + k * CO, l * CO * .96
            self.trombon.notas(x, sorted({50 + d, 50 - d}), dur, v, .004)
            self.trompa.notas(x, sorted({62 + d, 62 - d}), dur, v * .9, .004)
            self.tuba.nota(x, 38 - d if d < 6 else 32, dur, v * .9, .004)
            if coro:
                self.coro.notas(x, sorted({62 + d, 62 - d}), dur, v * .95)
            if agudo:
                self.vibra.notas(x, sorted({74 + d, 74 - d}), dur, v * .8)


def puente(b, t):
    """Dos compases: se junta todo hasta volver al primer golpe."""
    for i in range(2):
        b.sierra(t + i * COMPAS, 'D', 1 + .1 * i)
        b.mazo(t + i * COMPAS, .9 + .1 * i, i == 1)
        for k in (3, 5, 6) if i == 0 else GOLPES:
            b.cortas.notas(t + i * COMPAS + k * CO, ['G#3', 'D4', 'G#4', 'A4'], .15, 90 + 3 * k + 8 * i, .003)
    b.trem.crece(t, t + 13.5 * CO, 55, 125)
    for k, d in ((0, 6), (3, 5), (5, 3), (7, 1)): # el corte, al revés: se abre
        b.trem.notas(t + (9 - k) * CO if k else t + 11 * CO, [74 + d, 74 - d], (3 if not k else 2.5) * CO, 98)
    for p, ns in ((b.trombon, ['D2', 'G#2', 'D3']), (b.coro, ['G#3', 'D4', 'G#4'])):
        p.crece(t + 6.9 * CO, t + 13.6 * CO, 30, 125)
        p.notas(t + 7 * CO, ns, 6.5 * CO, 112)
        p.crece(t + 14 * CO - .02, t + 14 * CO, 127, 127)
    for k in range(20):
        b.timbal.nota(t + 9 * CO + k * CO / 4, 'D2' if k % 4 < 2 else 'A1', .2, 44 + 3.4 * k, .003)
    s = riser(6 * CO, .4)
    b.m.put(s * env(len(s), .01, .05), t + 8 * CO)


# ======================= la pelea =======================
def forense(guardar=True):
    m = Obra(32 * COMPAS, 4)
    b = Banda(m)
    at = lambda n: n * COMPAS
    b.trem.crece(0, .1, 92, 92)
    # 1. el brazo y los dos pasos; el corte en los metales
    m.put(C.bombo(.8), 0)
    m.put(metal(83, 1.3, 5), 0, -.2)
    b.cortas.notas(0, ['G#3', 'D4', 'G#4', 'A4', 'D5', 'Eb5'], .4, 122, 0)
    b.trombon.notas(0, ['D2', 'G#2', 'D3'], 3 * CO, 116, 0)
    for n in range(8):
        b.sierra(at(n), 'D', .92)
        b.mazo(at(n), .88, n >= 4)
        if n % 2:
            for k in (3, 5, 6):
                b.cortas.notas(at(n) + k * CO, ['G#4', 'A4', 'D5', 'Eb5'], .15, 92 if k < 6 else 104, .003)
    for n in (2, 4, 6):
        b.corte(at(n), 92 + n, n == 6)
    # 2. el esternón: el bajo baja de a semitonos; órgano, cuerdas que tiemblan y el vibráfono, frío
    ACORDES = (['F4', 'A4', 'D5'], ['F4', 'G#4', 'C#5'], ['F4', 'A4', 'D5'], ['F4', 'G#4', 'D5'], ['F4', 'Bb4', 'D5'], ['E4', 'G4', 'C#5'], ['F4', 'B4', 'D5'], ['G4', 'C#5', 'E5'])
    for i, (r, ac) in enumerate(zip(BAJA, ACORDES)):
        t = at(8 + i)
        b.sierra(t, r, .9)
        b.mazo(t, .85, i >= 4)
        b.trem.notas(t, ac, COMPAS * .98, 76 + 3 * i)
        b.coro.notas(t, [midi(x) - 12 for x in ac], COMPAS * .98, 66 + 4 * i)
        m.grupo(C.organo(hz(r + ('2' if r in 'DC#C' else '1')), COMPAS, .3), t, .07, .4, 0)
        for k, j in zip((0, 1, 2, 3, 4, 5, 6), (0, 1, 2, 1, 2, 1, 0)):
            b.vibra.nota(t + k * CO, ac[j], CO * 1.8, 74 if k in GOLPES else 60)
        for k in GOLPES:
            b.cortas.notas(t + k * CO, [midi(x) - 12 for x in ac], .16, 100 if k == 0 else 80, .003)
    # 3. Tomero: su melodía en las trompas, sobre la misma bajada
    CANTA = [[('D4', 3), ('A4', 4)], [('G4', 3), ('F4', 2), ('E4', 2)], [('F4', 2), ('G4', 1), ('A4', 2), ('C5', 2)], [('D5', 7)],
             [('F4', 3), ('Bb4', 4)], [('C5', 3), ('E5', 4)], [('F5', 3), ('E5', 2), ('D5', 2)], [('C#5', 7)]]
    for i, (r, ac) in enumerate((('D', ['A3', 'D4', 'F4']), ('C#', ['A3', 'C#4', 'G4']), ('C', ['A3', 'C4', 'F4']), ('B', ['B3', 'D4', 'F4']),
                                 ('Bb', ['Bb3', 'D4', 'F4']), ('C', ['C4', 'E4', 'G4']), ('D', ['A3', 'D4', 'F4']), ('A', ['A3', 'C#4', 'G4']))):
        t = at(16 + i)
        raiz = midi(r + ('1' if r in ('B', 'Bb', 'A') else '2'))
        for k in range(7): # la sierra afloja: solo la fundamental y su octava
            f = 1.1 if k in GOLPES else .75
            b.cb.nota(t + k * CO, raiz, CO * .7, 84 * f, .003)
            b.chelo.nota(t + k * CO, raiz + (12 if k in (2, 4, 6) else 0), CO * .6, 84 * f, .003)
        b.mazo(t, .74, i >= 4)
        b.arcos.notas(t, ac, COMPAS * .98, 70 + 3 * i)
        x = t
        for n, d in CANTA[i]:
            b.trompa.nota(x, midi(n) - 12, d * CO * .97, 112, .004)
            b.trompa.nota(x, n, d * CO * .97, 84, .004)
            if i >= 4:
                b.arcos.nota(x, midi(n) + 12, d * CO * .97, 94, .004)
                b.coro.nota(x, n, d * CO * .97, 88, .004)
            x += d * CO
    # 4. todo junto: el corte con coro, la sierra, y las cuerdas corriendo arriba
    for n in range(24, 30):
        b.sierra(at(n), 'D' if n < 28 else 'C#', 1.0)
        b.mazo(at(n), 1.0, True)
        esc = (74, 75, 74, 69, 68, 69, 74) if n % 2 == 0 else (77, 76, 74, 73, 74, 69, 68)
        for k in range(14):
            b.cortas.nota(at(n) + k * CO / 2, esc[k // 2] - (12 if k % 2 else 0), CO * .42, 94 if k in (0, 6, 10) else 76, .003)
        if n % 2 == 0:
            b.corte(at(n), 104, True, 4, True)
            b.campana.nota(at(n), 'D4', 3, 84)
            m.put(scrape(1.1, 900, 1500, .22), at(n) + 5 * CO, -.5)
    puente(b, at(30))
    s = m.lazo(m.junta(.3, 2.3, 5200))
    g = nivel(s, .135)
    if guardar:
        guarda('forense', s * g)
    return s * g, g


# ======================= los cajones =======================
def cajones(guardar=True):
    """Un corazón, el re de abajo y dos notas arriba que no se resuelven. Nada en el medio: ahí van los golpes de los cajones."""
    _, g = forense(False)
    m = Obra(5 * COMPAS, 6)
    chelo, grave, trem, voces = m.parte(CHELO, 4.4, -.2), m.parte(PIANO, 7, -.2, 3000), m.parte(TREMOLO, 3.4, .3, 5200), m.parte(VOCES, 3.4, 0, 2600)
    dur = 5 * COMPAS
    x = np.arange(int(dur * SR) + 3 * SR) / SR
    a = np.clip(np.minimum(x / 3, (dur + 3 - x) / 3), 0, 1)
    for f, v in ((hz('D1'), .08), (hz('D2'), .09), (hz('G#2'), .03)): # entra y sale en los mismos 3 s: el lazo no se nota
        f = round(f * dur) / dur
        m.put(v * np.sin(np.pi / 2 * a) ** 2 * (np.sin(2 * np.pi * f * x) + .35 * np.sin(4 * np.pi * f * x) + .15 * np.sin(6 * np.pi * f * x)), 0)
    for n in range(5):
        for k, v in ((0, .5), (1, .3), (3, .2)):
            m.put(thump(v), n * COMPAS + k * CO)
    grave.notas(0, ['D1', 'D2'], 5, 66, 0)
    grave.notas(3 * COMPAS, ['G#1', 'D2'], 4, 58, 0)
    trem.crece(0, dur * .5, 50, 84)
    trem.crece(dur * .5, dur + 1, 84, 50)
    trem.notas(.3, ['A5', 'Bb5'], dur - .2, 56, 0)
    chelo.nota(COMPAS, 'D2', 2 * COMPAS, 62, 0)
    chelo.nota(3 * COMPAS, 'C#2', 2 * COMPAS, 62, 0)
    voces.notas(2 * COMPAS, ['D3', 'G#3'], 2.5 * COMPAS, 46, 0)
    s = m.lazo(m.junta(.5, 3.4, 4200)) * g
    s *= nivel(s, .05)
    if guardar:
        guarda('cajones', s)
    return s, g


# ======================= la cinemática =======================
def forense_cine():
    """Segundos de los planos (hilo de la cinemática, 2027-01-01): 0-4,5 alguien de espaldas; 4,5-7,5 la cámara sube por el guardapolvo hasta la
    columna; 8,4 apoya la garra; 10,75-12,5 da vuelta la cara; 13,6 grito (va aparte) y se abre el pecho; 15 se para; 17,4 el brazo arriba; 19,75 cajones."""
    cama, g = cajones(False)
    m = Obra(19.75, 5)
    b = Banda(m)
    chelo, grave, vibra, pizz, espalda, caras, agudas = (m.parte(CHELO, 3.4, -.15), m.parte(PIANO, 5, -.2, 2600), m.parte(VIBRAFONO, 3.2, .35), m.parte(PIZZ, 2.6, -.35), m.parte(CUERDAS, 1.5, -.3, 4200),
                                                         m.parte(LENTAS, 2.4, .1, 4000), m.parte(TREMOLO, 1.9, .25, 5600))
    s = drone(hz('D2'), 13.4, .22)
    m.put(s * env(len(s), .6, .3), 0)
    # 0-4,5: entra. Dos notas de su melodía, y el vibráfono que le contesta con las dos primeras del corte
    grave.notas(.05, ['D1', 'D2'], 4, 68, 0)
    for t, n, v in ((.5, 'D4', .5), (1.3, 'A4', .46)):
        m.put(tape_piano(hz(n), v * .32), t, -.2)
    chelo.nota(.5, 'D3', .8, 70, 0)
    chelo.nota(1.3, 'A3', 1.5, 76, 0)
    for t, d, v in ((2.45, 6, 64), (3.4, 5, 70)):
        vibra.notas(t, [74 + d, 74 - d], 2.2, v, 0)
    roce(m, 1.9, 3.4, ['A5', 'Bb5'], .09, .4)
    # 4,5-7,5: vértebra por vértebra. Una voz sube de a una nota y la otra baja, en espejo
    VERT = (0, 1, 3, 4, 6, 7, 9, 10, 12, 13, 15, 16, 18)
    espalda.crece(4.5, 7.45, 20, 122)
    agudas.crece(4.5, 7.45, 4, 96)
    agudas.notas(4.5, ['D5', 'Eb5'], 2.96, 84, 0)
    for i, d in enumerate(VERT):
        t = 4.5 + i * 3 / len(VERT)
        pizz.notas(t, [50 + d, 51 + d], .3, 52 + 4 * i, .003)
        espalda.nota(t, 50 + d, 7.46 - t, 66 + 3 * i, 0)
        espalda.nota(t, max(26, 50 - d), .3, 76, 0)
    grave.notas(4.5, ['C#1', 'C#2'], 2.9, 62, 0)
    # 7,5: se corta. 8,4: la garra, dedo por dedo, y el peso
    for i, n in enumerate(('A2', 'F2', 'Eb2', 'C#2')):
        grave.nota(8.16 + i * .06, n, .5, 70 + 8 * i, 0)
    grave.notas(8.4, ['C1', 'D1', 'G#1'], 2.2, 88, 0)
    m.put(C.bombo(.8), 8.4)
    m.put(lp(metal(52, 1.5, 4), 2400), 8.4, .3)
    b.timbal.nota(8.4, 'D2', 1, 118, 0)
    b.cb.nota(8.4, 'D2', 2.2, 84, 0)
    b.tuba.nota(8.4, 'D1', 1.4, 80, 0)
    # Tomero, chiquito allá atrás: las mismas dos notas, temblando
    for t, n in ((9.2, 'D4'), (9.9, 'A4')):
        b.trem.nota(t, n, .75, 74, 0)
        m.put(tape_piano(hz(n), .12), t, -.4)
    for t in (9.0, 9.85, 10.45):
        m.put(thump(.34), t)
        m.put(thump(.2), t + .25)
    # 10,75-12,5: da vuelta la cara. El corte entero, lento; en el re aparecen los ojos
    caras.crece(10.7, 12.45, 50, 104)
    for i, d in enumerate(Y[:4]):
        t = 10.75 + i * .4375
        caras.notas(t, [62 + d, 62 - d, 50 + d, 50 - d], .46, 96, 0)
        vibra.notas(t, [74 + d, 74 - d], .5, 78 + 5 * i, 0)
        b.cb.nota(t, 38 - d if d < 6 else 32, .44, 84 + 4 * i, 0)
    b.campana.nota(12.5, 'D4', 3, 106, 0)
    vibra.notas(12.5, ['D5', 'D6'], 2, 92, 0)
    b.trombon.notas(12.5, ['D2', 'D3'], .5, 100, 0)
    grave.notas(12.5, ['D1', 'D2'], 1, 104, 0)
    m.put(C.bombo(.6), 12.5)
    # 12,75-13,6: toma aire, y el golpe. Desde acá el medio queda libre para el grito
    agudas.crece(12.7, 13.56, 4, 127)
    agudas.notas(12.7, ['G#4', 'A4', 'D5', 'Eb5', 'G#5'], .88, 96, 0)
    m.put(C.bombo(.9), 13.6)
    m.put(metal(46, 1.3, 4), 13.6, -.2)
    grave.notas(13.6, ['C1', 'D1', 'G#1'], 1.3, 96, 0)
    b.timbal.nota(13.6, 'D2', 1, 124, 0)
    b.tuba.nota(13.6, 'D1', 1.3, 92, 0)
    b.cb.crece(13.55, 13.6, 110, 110)
    b.cb.notas(13.6, ['D1', 'Eb1'], 1.3, 92, 0)
    for k in range(10): # el redoble hasta que se para
        b.timbal.nota(14.15 + k * .085, 'D2' if k % 2 else 'A1', .2, 46 + 7 * k, .002)
    # 15-19,75: se para. Dos compases de la pelea: primero solo abajo (todavía grita), y con el brazo arriba entra todo el corte
    b.cb.crece(14.95, 15, 127, 127)
    b.sierra(15, 'D', 1.3)
    b.mazo(15, 1.2, True)
    fila = m.parte(CUERDAS, 2.6, .2, 2600)
    for k in range(14): # la sierra doblada por toda la fila, cada vez más fuerte
        fila.notas(15 + k * CO / 2, [38, 45 if k % 2 == 0 else 39], CO * .42, 76 + 3.5 * k, .003)
    b.tuba.crece(14.99, 15, 127, 127)
    for n, k, d in (('D', 0, 3), ('C#', 3, 2), ('C', 5, 2)): # el bajo ya baja por el esternón
        b.tuba.nota(15 + k * CO, n + '2', d * CO * .97, 118, 0)
        b.trombon.notas(15 + k * CO, [n + '2', midi(n + '2') + 6], d * CO * .97, 108 + 2 * k, 0)
        grave.notas(15 + k * CO, [n + '1', n + '2'], d * CO, 80, 0)
    for k in range(16):
        b.timbal.nota(15 + 3 * CO + k * CO / 4, 'D2' if k % 4 < 2 else 'A1', .2, 50 + 4 * k, .002)
    t = 15 + COMPAS
    b.mazo(t, 1.15)
    m.put(metal(83, 1.3, 5), t, -.2)
    b.cortas.notas(t, ['G#3', 'D4', 'G#4', 'A4', 'D5', 'Eb5'], .4, 124, 0)
    grave.notas(t, ['D1', 'D2', 'G#2'], 2, 96, 0)
    for p, ns, v in ((b.trombon, ['D2', 'G#2', 'D3'], 118), (b.trompa, ['G#3', 'D4', 'G#4'], 112), (b.tuba, ['D1'], 112), (b.coro, ['G#3', 'D4', 'G#4', 'D5'], 116), (b.trem, ['G#5', 'A5'], 92)):
        p.crece(t - .02, t, 127, 127)
        p.crece(t + 2 * CO, t + 6.2 * CO, 127, 18) # se va apagando hasta que quedan los cajones
        p.notas(t, ns, 6.2 * CO, v, 0)
    b.campana.nota(t, 'D4', 3, 96, 0)
    for k in range(6):
        b.chelo.nota(t + k * CO, 'D2', CO * .5, 92 - 10 * k, 0)
        b.cb.nota(t + k * CO, 'D2', CO * .7, 92 - 9 * k, 0)
    s = m.junta(.4, 2.8, 5000)[:m.N] * g
    s[:int(.03 * SR)] *= np.linspace(0, 1, int(.03 * SR))[:, None]
    n = int(1.2 * SR) # el final ya es el final del lazo de los cajones: no hay salto al pasar de una a la otra
    x = np.sin(np.linspace(0, np.pi / 2, n))[:, None] ** 2
    s[-n:] = s[-n:] * (1 - x) + cama[-n:] * x
    guarda('forense_cine', s)


if __name__ == '__main__':
    for n in sys.argv[1:] or ('forense_cine', 'cajones', 'forense'):
        globals()[n]()
