"""Música de la llegada a la nave (final del Cap. 9): la cinemática y el lazo que sigue bajito con los diálogos. ORIGINAL, compuesta para el juego;
mismos instrumentos que titiritero.py (FluidR3, MIT, más los sintéticos).

    python3 tools/music/llegada.py                 # las dos, a music/*.wav; o los nombres que se quieran

El tema de LA NAVE son dos acordes que no comparten ninguna nota y están a un semitono de tocarse: re menor y fa sostenido mayor. El segundo es mayor y
brilla, pero no es de este mundo. La gente del ventanal es un coro que entra de a uno, cada voz con su nota, y termina todo en la misma.
  llegada   29 s, clavada a los planos (ver llegada())
  filo      24 s, en lazo: sigue de la cinemática sin corte, bajito
"""
import sys

import numpy as np

from titiritero import (C, SR, Obra, guarda, nivel, roce, hz, lp, env, drone, metal, thump, tape_piano, PIANO, CHELO, CONTRABAJO, TREMOLO, TIMBAL, CUERDAS, LENTAS, CORO, VOCES,
                        TROMBON, TUBA, TROMPA, CAMPANA)

VIBRAFONO = 11
RE = ['D3', 'A3', 'D4', 'F4', 'A4']
FAS = ['C#3', 'A#3', 'C#4', 'F#4', 'A#4'] # cada voz se corre un semitono: de ahí lo raro


# ======================= después: el filo =======================
def filo(guardar=True):
    """Ocho acordes de 3 s, lejos. Un paso de piano por segundo, que son los cinco bajando."""
    m = Obra(24, 8)
    cb, grave, lentas, voces, vibra, chelo = m.parte(CONTRABAJO, 1.5, .1), m.parte(PIANO, 5, -.2, 2400), m.parte(LENTAS, 2.0, 0, 3000), m.parte(VOCES, 2.0, 0, 2400), m.parte(VIBRAFONO, 2.2, .35), m.parte(CHELO, 2.0, -.15)
    AC = (('D2', RE[1:4]), ('D2', FAS[1:4]), ('D2', RE[1:4]), ('Bb1', ['Bb3', 'D4', 'F4']), ('G1', ['Bb3', 'D4', 'G4']), ('G#1', ['B3', 'D4', 'F4']), ('A1', ['A3', 'D4', 'E4']), ('A1', ['A3', 'C#4', 'E4']))
    for k, (b, ac) in enumerate(AC):
        t = 3 * k
        cb.nota(t, b, 3.0, 62, 0)
        lentas.notas(t, ac, 3.1, 50, 0)
        if k in (1, 5, 7):
            voces.notas(t, ac, 3.1, 44, 0)
        for i, v in enumerate((60, 42, 46)):
            grave.nota(t + i, b, 1.6, v, .01)
        vibra.nota(t + 1.5, ac[2], 2.5, 46)
    for t, n, d in ((12, 'D3', 1.5), (13.5, 'G3', 1.5), (15, 'F3', 2), (17, 'D3', 1), (18, 'E3', 3), (21, 'C#3', 2.8)):
        chelo.nota(t, n, d, 58, 0)
    s = m.lazo(m.junta(.6, 4.4, 3800))
    s *= nivel(s, .05)
    if guardar:
        guarda('filo', s)
    return s


# ======================= la cinemática =======================
def llegada():
    """Segundos de los planos (hilo de la cinemática, 2027-01-01): 0 la fila en el viento blanco; 4,5 las botas y el resplandor; 7,5 de espaldas en el
    filo, 8,5-10,5 afloja el viento; 11,5 la nave; 18,5 el ventanal con la gente parada; 24 bajan; 29 vuelve al juego."""
    m = Obra(29, 6)
    p = m.parte
    grave, vibra, lentas, chelo, cb, trem = p(PIANO, 5, -.2, 2600), p(VIBRAFONO, 3.0, .35), p(LENTAS, 2.2, 0, 4200), p(CHELO, 3.4, -.15), p(CONTRABAJO, 2.8, .1), p(TREMOLO, 2.0, .25, 5400)
    trompa, trombon, tuba, coro, timbal, campana = p(TROMPA, 1.8, -.3, 2600), p(TROMBON, .7, .3, 3000), p(TUBA, 1.5), p(CORO, 1.5, 0, 4200), p(TIMBAL, 1.8, .1), p(CAMPANA, 2.5, -.3)
    s = drone(hz('D2'), 11.2, .22)
    m.put(s * env(len(s), 1.2, .3), 0)
    # 0-4,5: cinco que caminan. Cinco notas sueltas, el paso abajo y un hilo helado arriba
    for i, n in enumerate(('D5', 'A4', 'E5', 'F5', 'C#5')):
        vibra.nota(.3 + .85 * i, n, 2.2, 84 + 3 * i, .004)
    for i in range(5):
        grave.nota(.3 + .85 * i, 'D2' if i % 2 == 0 else 'A1', 1.2, 78 if i % 2 == 0 else 66, .004)
    roce(m, .2, 7, ['A5', 'E6'], .2, .3)
    # 4,5-7,5: los últimos pasos, más pesados; atrás se enciende algo
    for i, n in enumerate(('D1', 'Eb1', 'F1', 'F#1')):
        grave.notas(4.55 + .75 * i, [n, n[:-1] + '2'], 1.0, 70 + 6 * i, 0)
        timbal.nota(4.55 + .75 * i, n[:-1] + '2', .5, 50 + 8 * i, 0)
    lentas.crece(4.4, 7.45, 20, 100)
    lentas.notas(4.5, ['D3', 'A3', 'D4'], 3.0, 78, 0)
    lentas.notas(6.0, ['F#4', 'A#4'], 1.5, 84, 0) # el acorde de la nave, que asoma
    # 7,5-11,5: el filo. La melodía de Tomero en la trompa; el viento afloja y las cuerdas se abren para arriba
    lentas.crece(7.48, 8.6, 74, 58)
    lentas.crece(8.6, 11.3, 58, 120)
    for t, d, ns in ((7.5, 1.55, ['D3', 'A3', 'D4', 'F4']), (9.0, 1.1, ['Bb2', 'Bb3', 'D4', 'F4', 'Bb4']), (10.05, 1.25, ['A2', 'A3', 'E4', 'G4', 'C#5', 'E5'])):
        lentas.notas(t, ns, d, 80, 0)
        cb.nota(t, ns[0][:-1] + '2' if ns[0] != 'D3' else 'D2', d, 76, 0)
    for t, n, d in ((7.9, 'D4', .6), (8.5, 'A4', 1.1), (9.6, 'G4', .35), (9.95, 'F4', .35), (10.3, 'E4', .95)):
        trompa.nota(t, n, d, 82 + 6 * (t > 9), 0)
    trem.crece(9.6, 11.28, 4, 118)
    trem.notas(9.6, ['A4', 'C#5'], 1.7, 88, 0)
    trem.notas(10.4, ['E5', 'G5'], .9, 92, 0)
    for k in range(14):
        timbal.nota(10.3 + .07 * k, 'A1', .15, 34 + 5 * k, .002)
    # 11,5-18,5: LA NAVE. Re menor, fa sostenido mayor, re menor; el órgano y todos los metales, cada vez más lejos
    for i, (t, d, ac, b, v) in enumerate(((11.5, 2.4, RE, 'D2', 116), (13.85, 2.4, FAS, 'F#1', 120), (16.2, 2.35, RE, 'D2', 100))):
        m.put(C.bombo((1.0, .8, .5)[i]), t)
        timbal.nota(t, b if b != 'F#1' else 'F#2', 1.2, (122, 112, 84)[i], 0)
        tuba.nota(t, b, d, v - 6, 0)
        cb.nota(t, b if b != 'F#1' else 'F#2', d, v - 14, 0)
        trombon.notas(t, ac[:3], d, v - 8, 0)
        trompa.notas(t, ac[2:4], d, v - 12, 0)
        coro.notas(t, ac[1:], d, v, 0)
        lentas.notas(t, [n[:-1] + str(int(n[-1]) + 1) for n in ac[2:]], d, v - 18, 0)
        grave.notas(t, [b[:-1] + '1'], d, v - 24, 0)
        for n in [b] + ac[:4]:
            m.grupo(C.organo(hz(n), d, .6), t, .12, .5)
    s = drone(hz('D1'), 7, .5) # lo que pesa
    m.put(s * env(len(s), .05, 2), 11.5)
    lentas.crece(11.4, 11.5, 120, 112)
    m.put(metal(55, 1.3, 7), 11.5, .2)
    campana.nota(11.5, 'D4', 4, 104, 0)
    campana.nota(13.85, 'F#4', 4, 88, 0)
    for q in (coro, trombon, trompa, lentas):
        q.crece(16.9, 18.45, 118, 34)
    # 18,5-24: la gente. Cada uno entra con su nota; se van corriendo todos hasta que queda una sola
    for i, (n, t0) in enumerate(zip((57, 60, 54, 63, 51, 66, 58, 61, 55, 64, 52, 67), (18.5, 18.95, 19.3, 19.65, 19.95, 20.2, 20.45, 20.7, 20.9, 21.1, 21.3, 21.45))):
        q = p(VOCES if i % 3 else CORO, 4.6 if i % 3 else 3.2, (-.1, .5, -.5, .8, -.8, .25, -.25, .65, -.65, .4, -.4, .1)[i], 3200)
        a = 57 if n < 60 else 69 # el la de abajo o el de arriba
        q.crece(t0 - .05, t0, 30, 30)
        q.crece(t0, 23.3, 52, 124)
        q.dobla(0, .05, 0, 0)
        q.dobla(max(t0 + .3, 20.6), 23.1, 0, a - n, 1.5)
        q.nota(t0, n, 23.92 - t0, 84, 0)
    for k, t in enumerate((18.5, 19.6, 20.6, 21.5, 22.3, 23.0)): # un corazón, que se apura
        m.put(thump(.5 + .05 * k), t)
        m.put(thump(.3 + .04 * k), t + .24)
    grave.notas(18.5, ['D1', 'D2'], 3, 62, 0)
    cb.nota(18.5, 'D2', 2.6, 58, 0)
    cb.nota(21.1, 'Eb2', 2.8, 74, 0)
    trem.crece(21.0, 23.9, 10, 112)
    trem.notas(21.0, ['A5', 'Bb5'], 2.92, 80, 0)
    # 24-29: bajan. Su melodía en el chelo solo, y cinco pasos
    grave.notas(24, ['D1', 'D2'], 3, 80, 0)
    lentas.crece(23.95, 24, 62, 62)
    for t, ns in ((24, ['A3', 'D4', 'F4']), (26.5, ['A#3', 'C#4', 'F#4'])):
        lentas.notas(t, ns, 2.5, 66, 0)
        cb.nota(t, 'D2', 2.5, 66, 0)
    for t, n, d in ((24.1, 'D3', .9), (25, 'A3', 1.45), (26.5, 'G3', .5), (27, 'F3', .5), (27.5, 'E3', 1.5)):
        chelo.nota(t, n, d, 82 - 3 * (t > 26), 0)
    for i in range(1, 5):
        grave.nota(24 + i, 'D2', 1.3, 58 - 4 * i, .004)
    s = m.junta(.5, 3.8, 4800)[:m.N]
    s *= nivel(s, .115)
    s[:int(.03 * SR)] *= np.linspace(0, 1, int(.03 * SR))[:, None]
    n = int(1.2 * SR) # el final ya es el final del lazo: no hay salto al pasar de una al otro
    x = np.sin(np.linspace(0, np.pi / 2, n))[:, None] ** 2
    s[-n:] = s[-n:] * (1 - x) + filo(False)[-n:] * x
    guarda('llegada', s)


if __name__ == '__main__':
    for n in sys.argv[1:] or ('llegada', 'filo'):
        globals()[n]()
