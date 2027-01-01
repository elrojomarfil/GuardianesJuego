"""Música del Cap. 2, variación de la del 1 (pedido de Cris, 2027-01-01): los mismos instrumentos y la melodía de Tomero, en dos momentos. Original.

    python3 tools/music/cap2.py          # los dos, a music/*.wav; o los nombres que se quieran (instrumentos: ver titiritero.py)

  galpon   60 por minuto, 28 compases, 112 s, en lazo   a pie, buscando la nafta: re menor, más vacía que `valle`. El piano busca la melodía y la deja
           por la mitad; la dice el fagot; el motivo del Titiritero asoma en la cajita sin su última nota: está muerto, pero no del todo lejos.
  alba     80 por minuto, 40 compases, 120 s, en lazo   desde que arranca el motor: la misma melodía, nota por nota, armonizada en fa mayor (si bemol, do, fa, re menor).
           El do sostenido que en re menor quedaba colgado acá es do natural. En el medio, el cantábile del vuelo de antes (`vuelo.py`), llevado a fa.
"""
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import titiritero as T  # noqa: E402
from titiritero import (Obra, guarda, nivel, roce, midi, hz, lp, hp, env, drone, metal, SR, RNG, TOMERO, RESPUESTA, C,  # noqa: E402
                        PIANO, CAJITA, CHELO, CONTRABAJO, TREMOLO, PIZZ, ARPA, TIMBAL, CUERDAS, LENTAS, CORO, TROMPA, FAGOT)


def viento(m, vol, hasta=900):
    v = lp(hp(RNG.standard_normal(m.N + m.T), 180), hasta)
    x = np.arange(len(v)) / SR
    m.put(v * env(len(v), 8, 8) * (.55 + .45 * np.sin(2 * np.pi * x / 14)) * vol, 0)


def galpon():
    c = 4.0
    m = Obra(28 * c, 8)
    piano, grave, pizz, bajo = m.parte(PIANO, 7, .12, 4200), m.parte(PIANO, 6, -.25, 2400), m.parte(PIZZ, 2.2, .35), m.parte(PIZZ, 3, -.1, 1500)
    fagot, chelo, arcos, trem, cajita = m.parte(FAGOT, 2.0, .2, 2600), m.parte(CHELO, 2.2, -.2), m.parte(LENTAS, 1.9, 0, 3200), m.parte(TREMOLO, 2.6, .3, 4000), m.parte(CAJITA, 4, -.45, 5000)
    m.put(drone(hz('D2'), 28 * c + 6, .17), 0, -.1)
    # los pasos: el bajo pellizcado, de a dos por compás
    BAJOS = ['D2', 'D2', 'C2', 'D2', 'Bb1', 'D2', 'G1', 'A1'] + ['D2', 'Bb1', 'G1', 'A1', 'Bb1', 'C2', 'D2', 'A1'] + [None] * 6 + ['Bb1', 'A1', 'G1', 'C2', 'Bb1', 'A1']
    for b, n in enumerate(BAJOS):
        if n:
            bajo.nota(b * c, n, 1.2, 82, .012)
            bajo.nota(b * c + 2, midi(n) + 7, 1.0, 64, .012)
    # A. el piano busca la melodía de Tomero y la deja por la mitad
    grave.notas(0, ['D1', 'D2'], 6, 62)
    piano.linea([('D4', 2), ('A4', 3)], 1 * c, 1, 64, 0, 1.3)
    piano.linea([('G4', 1), ('F4', 1), ('E4', 3)], 3 * c, 1, 60, 0, 1.3)
    piano.linea([('D4', 2), ('A4', 2), ('G4', 1), ('F4', 1), ('E4', 3)], 5 * c, 1, 64, 0, 1.3)
    piano.nota(7 * c, 'C#4', 4, 54)
    arcos.notas(4 * c, ['F3', 'Bb3', 'D4'], 2 * c, 38)
    arcos.notas(6 * c, ['G3', 'Bb3', 'E4'], 2 * c, 42)
    roce(m, 2.2 * c, 8, ['A4', 'Bb4'], .1, .4)
    pizz.nota(2 * c + 3, 'A3', .4, 54)
    pizz.nota(4 * c + 2.5, 'D4', .4, 50)
    # B. la dice el fagot, entera; el arpegio de `valle`, dado vuelta: baja en vez de subir
    AC = [('D3', 'A3', 'D4', 'E4', 'F4'), ('Bb2', 'F3', 'A3', 'D4', 'E4'), ('G2', 'D3', 'Bb3', 'D4', 'E4'), ('A2', 'E3', 'G3', 'Bb3', 'D4'),
          ('Bb2', 'F3', 'A3', 'D4', 'F4'), ('C3', 'G3', 'C4', 'D4', 'E4'), ('D3', 'A3', 'D4', 'E4', 'F4'), ('A2', 'E3', 'G3', 'Bb3', 'C#4')]
    for k, a in enumerate(AC):
        for i, j in enumerate((4, 3, 2, 1, 0, 1)):
            piano.nota((8 + k) * c + 1 + i * .5, a[j], 1.6, 46 if i else 54, .014)
        if k >= 4:
            arcos.notas((8 + k) * c, a[1:4], c * 1.02, 44)
    fagot.linea(TOMERO + RESPUESTA, 8 * c, 1, 76, -1, .98)
    chelo.linea([('F3', 4), ('E3', 4), ('D3', 4), ('C#3', 4)], 12 * c, 1, 54, 0, 1.0)
    # C. todo se para. El motivo asoma, sin la última nota
    grave.notas(16 * c, ['D1', 'D2'], 7, 86)
    grave.notas(19 * c, ['Bb0', 'Bb1'], 7, 82)
    for i, n in enumerate(('D5', 'Eb5', 'A5')):
        cajita.nota(17 * c + i * 1.5, n, 2.5, 84)
        cajita.nota(20.5 * c + i * 1.1, n, 2.5, 72)
    trem.crece(18 * c, 20.9 * c, 14, 112)
    trem.notas(18 * c, ['D5', 'Eb5'], 2.9 * c, 82)
    roce(m, 19 * c, 10, ['D5', 'C#5'], .17, -.4)
    for x, n, v in ((18.5, 'D4', 52), (18.75, 'Eb4', 56), (20.1, 'A3', 58), (21.25, 'G#3', 66), (21.5, 'A3', 52)):
        pizz.nota(x * c, n, .4, v)
    m.put(lp(metal(92, .6, 6), 1700), 16.6 * c, .6) # la chapa del galpón
    m.put(lp(metal(71, .5, 6), 1500), 21.2 * c, -.6)
    # D. la pista: la armonía del vuelo, todavía a oscuras
    for k, a in enumerate((['Bb2', 'F3', 'A3', 'D4'], ['A2', 'F3', 'A3', 'C4'], ['G2', 'F3', 'Bb3', 'D4'], ['C3', 'G3', 'Bb3', 'E4'], ['Bb2', 'F3', 'A3', 'D4'], ['A2', 'E3', 'G3', 'D4'])):
        t = (22 + k) * c
        arcos.notas(t, a[1:], c * 1.03, (46, 52, 58, 64, 58, 48)[k])
        chelo.nota(t, a[0], c, 60)
        for i, j in enumerate((0, 1, 2, 3, 2, 1)):
            piano.nota(t + .5 + i * .5, a[j], 1.6, 42, .014)
    piano.linea([('D5', 2), ('A4', 2), ('C5', 3), ('A4', 1), ('Bb4', 2), ('D5', 2), ('E5', 2), ('C5', 2), ('D5', 3), ('A4', 1), ('G4', 2), ('E4', 2)], 22 * c, 1, 62, 0, 1.3)
    viento(m, .016)
    s = m.lazo(m.junta(.52, 4.2, 4600))
    guarda('galpon', s * nivel(s, .086))


# el cantábile de vuelo.py, tres semitonos más arriba: de re mayor a fa mayor
SONG = [('A5', 2), ('G5', 1), ('F5', 1), ('F5', 2), ('D5', 2), ('C5', 2), ('A4', 1), ('C5', 1), ('G5', 4), ('F5', 2), ('G5', 1), ('A5', 1), ('Bb5', 3), ('A5', .5), ('G5', .5), ('A5', 2), ('F5', 2), ('G5', 4)]
ALBA = TOMERO + RESPUESTA[:-1] + [('C5', 4)]
VA = [('Bb1', 'F3', 'A3', 'D4', 'F4'), ('C2', 'G3', 'C4', 'D4', 'E4'), ('F2', 'A3', 'C4', 'F4', 'G4'), ('D2', 'A3', 'D4', 'F4', 'A4'),
      ('Bb1', 'F3', 'Bb3', 'D4', 'F4'), ('C2', 'G3', 'C4', 'E4', 'G4'), ('D2', 'A3', 'D4', 'F4', 'A4'), ('A1', 'A3', 'C4', 'E4', 'G4')]
CANTA = [('D2', 'A3', 'D4', 'F4', 'A4'), ('Bb1', 'F3', 'Bb3', 'D4', 'F4'), ('F2', 'A3', 'C4', 'F4', 'A4'), ('C2', 'G3', 'C4', 'E4', 'G4'),
         ('Bb1', 'F3', 'Bb3', 'D4', 'F4'), ('G1', 'G3', 'Bb3', 'D4', 'F4'), ('D2', 'A3', 'D4', 'F4', 'A4'), ('C2', 'G3', 'C4', 'F4', 'G4')]


def alba():
    q = .75
    c = 4 * q
    m = Obra(40 * c, 7)
    piano, arpa, bajo, chelo = m.parte(PIANO, 6, .15, 5000), m.parte(ARPA, 2.4, .45), m.parte(CONTRABAJO, 1.5, .1), m.parte(CHELO, 2.4, -.2)
    arcos, violines, trompa, coro, timbal = m.parte(LENTAS, 1.7, 0, 4000), m.parte(CUERDAS, 1.5, -.3), m.parte(TROMPA, 1.15, .3, 3000), m.parte(CORO, 1.0, 0, 4000), m.parte(TIMBAL, 1.5, .1)
    orden = VA * 3 + CANTA + VA
    for b, a in enumerate(orden):
        t, p = b * c, b // 8
        fz = (1.12, .98, 1.08, .92, 1.12)[p]
        if b >= 38: # afloja para volver a empezar
            fz = .8
        for k, i in enumerate((1, 2, 3, 4, 3, 2, 3, 2)): # la figura de `valle`, ahora en movimiento
            piano.nota(t + k * q / 2, a[i], 1.3, (56 if k in (0, 3, 6) else 44) * fz, .01)
            if p >= 2 and p != 3:
                arpa.nota(t + k * q / 2 + q / 4, midi(a[4 - i % 4]) + 12, .9, 48 * fz, .01)
        arcos.notas(t, a[1:], c * 1.02, 50 * fz)
        if b >= 4:
            bajo.nota(t, a[0], c * .97, 70 * fz)
        if p in (1, 2, 4) and b < 38: # el motor, abajo
            for k in range(8):
                chelo.nota(t + k * q / 2, midi(a[0]) + (12 if k % 4 != 3 else 19), q * .42, (64 if k % 4 == 0 else 50) * fz, .006)
        if p in (2, 4) and b < 38:
            m.put(C.bombo(.3 * fz), t)
            timbal.nota(t, a[0] if midi(a[0]) >= 36 else midi(a[0]) + 12, .8, 66 * fz)
            coro.notas(t, a[2:], c, 58 * fz)
    # 1. enciende: la trompa prueba las primeras notas
    trompa.linea(TOMERO[:5], 4 * c, q, 88, -1, 1.0)
    trompa.linea([('F4', 1), ('G4', 1), ('A4', 1), ('C5', 1), ('C5', 4)], 6 * c, q, 92, -1, 1.0)
    # 2. Tomero, en las trompas y el chelo
    trompa.linea(ALBA, 8 * c, q, 88, -1, 1.0)
    # 3. y se abre: los violines arriba
    violines.linea(ALBA, 16 * c, q, 92, 1, 1.0)
    violines.linea(ALBA, 16 * c, q, 80, 0, 1.0)
    trompa.linea([('D4', 4), ('C4', 2), ('E4', 2), ('C4', 4), ('F4', 2), ('E4', 2), ('D4', 4), ('E4', 2), ('G4', 2), ('F4', 4), ('E4', 4)], 16 * c, q, 76, 0, 1.0)
    # 4. lo que dejó atrás: el cantábile del vuelo, solo y despacio
    violines.linea(SONG, 24 * c, q, 74, 0, 1.0)
    piano.linea(SONG, 24 * c, q, 66, 0, 1.2)
    chelo.linea([('D3', 4), ('D3', 2), ('F3', 2), ('A3', 4), ('G3', 4), ('F3', 4), ('D3', 2), ('G3', 2), ('F3', 2), ('A3', 2), ('G3', 4)], 24 * c, q, 66, 0, 1.0)
    for k in range(12):
        timbal.nota(31 * c + 1.5 * q + k * q * .2, 'C2', .2, 30 + 4 * k, .004)
    # 5. todos, y al final se queda solo el piano
    violines.linea(ALBA[:-4], 32 * c, q, 100, 1, 1.0)
    trompa.linea(ALBA[:-4], 32 * c, q, 98, -1, 1.0)
    for n, o in (('F5', 0), ('F4', 0)):
        violines.nota(38 * c, n, 2 * q, 70)
    piano.linea([('F5', 2), ('E5', 1), ('D5', 1), ('C5', 4)], 38 * c, q, 66, 0, 1.3)
    viento(m, .012, 1400)
    s = m.lazo(m.junta(.42, 3.4, 5400))
    guarda('alba', s * nivel(s, .1))


if __name__ == '__main__':
    for n in sys.argv[1:] or ('galpon', 'alba'):
        globals()[n]()
