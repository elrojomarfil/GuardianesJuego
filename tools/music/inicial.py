"""Música de la cinemática inicial (comienzo del Cap. 1): 41 s clavados a los planos. ORIGINAL, compuesta para el juego.

    python3 tools/music/inicial.py        # a music/inicial.wav; necesita lo mismo que titiritero.py

Segundos de los planos: 0 el valle en calma; 5,25 el agua se frena y corre al revés; 9,75 se abre el portal (golpes de luz en 10,42 y 12,25);
15,75 las 2:47; 19,75 se cortan las luces; 25 sale la nave (prende en 27,75); 31,25 queda la ventana de Tomero (el quinqué, en 32,7);
36,5 corte a negro. El grito NO va acá: lo pone el juego. Nada que tintinee: ni cajita, ni campanas, ni pizzicatos (pedido de Cris, 2027-01-02).
"""
import numpy as np

from titiritero import (C, SR, Obra, guarda, nivel, roce, hz, lp, env, drone, thump, PIANO, CHELO, CONTRABAJO, TREMOLO, TIMBAL,
                        LENTAS, CORO, VOCES, TROMBON, TUBA, TROMPA)

LARGO = 41.0
NEGRO = 36.5


def inicial():
    """Compone la pista y la guarda en music/inicial.wav."""
    m = Obra(LARGO, 5)
    p = m.parte
    chelo, piano, lentas = p(CHELO, 3.2, -.15), p(PIANO, 3.2, -.1, 1900), p(LENTAS, 2.0, .1, 3000)
    cb, trem, tim = p(CONTRABAJO, 2.6, .1), p(TREMOLO, 1.7, .25, 4800), p(TIMBAL, 1.7)
    coro, voces = p(CORO, 2.6, -.2, 2600), p(VOCES, 2.4, .3, 2400)
    trombon, tuba, trompa = p(TROMBON, 2.0, -.3, 1800), p(TUBA, 2.4, 0, 1200), p(TROMPA, 2.0, .3, 2000)
    # 0-5,25: el valle. La melodía de Tomero en el chelo, sobre re menor
    lentas.crece(0, 2.2, 20, 74)
    lentas.notas(0, ['D3', 'A3', 'F4'], 5.6, 62, 0)
    piano.notas(.25, ['D1', 'D2'], 4.5, 54, 0)
    for t, n, d in ((.7, 'D3', .95), (1.65, 'A3', 1.5), (3.15, 'G3', .55), (3.7, 'F3', .55), (4.25, 'E3', 2.1)):
        chelo.nota(t, n, d, 76, 0)
    # 5,25-9,75: el agua se frena. La última nota se queda y se cae un semitono; las cuerdas se rozan
    chelo.dobla(0, 6.2, 0, 0)
    roce(m, 5.6, 4.2, ['A4', 'Bb4', 'D#5'], .13, .25)
    s = drone(hz('D1'), 31, .42)
    m.put(s * env(len(s), 4.5, .05), 5.4)
    cb.nota(6.3, 'D2', 2.0, 58, 0)
    cb.nota(8.33, 'Eb2', 1.5, 70, 0)
    coro.crece(7.2, 9.7, 8, 96)
    coro.notas(7.2, ['D3', 'Eb3', 'A3'], 2.6, 74, 0)
    # 9,75-15,75: se abre el portal. Dos golpes de luz, y todo trepa hasta que queda abierto
    for t, v in ((10.42, 96), (12.25, 118)):
        m.put(C.bombo(.9 if v < 100 else 1.25), t)
        tim.nota(t, 'D2', 1.6, v, 0)
        piano.notas(t, ['D1', 'Eb1', 'A1'], 3, v, 0)
        tuba.notas(t, ['D1', 'D2'], 1.5, v - 14, 0)
        trombon.notas(t, ['D2', 'A2', 'Eb3'], 1.3, v - 16, 0)
    for i in range(8): # ocho voces que salen de la misma nota y se abren como el portal
        q = p((VOCES, TREMOLO)[i % 2], 1.15, (-.8, .8, -.5, .5, -.25, .25, -.65, .65)[i], 3800)
        q.crece(9.7, 14.3, 14, 116)
        q.crece(14.5, 15.7, 112, 34)
        q.dobla(0, .05, 0, 0)
        q.dobla(10.4, 14.3, 0, (-12, 12, -7, 7, -5, 8, -1, 1)[i], 1.25)
        q.nota(9.75, 'A3', 6.0, 84, 0)
    lentas.crece(12.2, 14.4, 30, 112)
    lentas.notas(12.3, ['D2', 'A2', 'D3', 'G#3'], 3.5, 88, 0)
    # 15,75-19,75: la casa, las 2:47. Casi nada: el pulso de la casa, que se para con el foco
    lentas.crece(15.8, 15.85, 46, 46)
    lentas.notas(15.85, ['D3', 'F3'], 3.2, 50, 0)
    for k in range(3):
        m.put(lp(thump(.34), 300), 15.95 + k * .85)
    piano.nota(16.3, 'D3', 2, 50, 0)
    piano.nota(18.0, 'Eb3', 2, 56, 0)
    trem.crece(17.6, 19.7, 6, 70)
    trem.notas(17.6, ['A4', 'Bb4'], 2.1, 66, 0)
    # 19,75-25: se cortan las luces. Un golpe grave por tanda y las cuerdas bajan de a semitono con cada una
    for k, (t, ns) in enumerate(((19.95, ['D3', 'A3', 'D4']), (20.85, ['C#3', 'G#3', 'C#4']), (21.7, ['C3', 'G3', 'C4']), (22.5, ['B2', 'F#3', 'B3']),
                                 (23.25, ['Bb2', 'F3', 'Bb3']))):
        v = 78 + 7 * k
        m.put(C.bombo(.6 + .1 * k), t)
        tim.nota(t, 'D2', .8, v, 0)
        cb.notas(t, [ns[0]], .7, v + 8, 0)
        lentas.crece(t - .02, t, 92, 92)
        lentas.notas(t, ns, .95, v, 0)
    lentas.crece(24.0, 24.9, 80, 8)
    # 25-31,25: la nave. Los metales más graves, lo que pesa; cuando prende, el acorde entero
    for q in (tuba, trombon, trompa):
        q.crece(24.9, 27.7, 26, 100)
    tuba.notas(25.0, ['D1', 'D2'], 2.75, 92, 0)
    trombon.notas(25.9, ['A2', 'D3'], 1.85, 84, 0)
    s = drone(hz('D1'), 7, .5)
    m.put(s * env(len(s), 1.2, 2), 25.0)
    for t, b, ac, d in ((27.75, 'D', ['D2', 'A2', 'F3', 'A3'], 1.8), (29.55, 'F#', ['F#2', 'A#2', 'F#3', 'C#4'], 2.0)):
        for q in (tuba, trombon, trompa, coro):
            q.crece(t - .02, t, 118, 118)
        m.put(C.bombo(1.25), t)
        tim.nota(t, b + '2', 1.6, 116, 0)
        tuba.notas(t, [b + '1', b + '2'], d, 110, 0)
        trombon.notas(t, ac[:3], d, 104, 0)
        trompa.notas(t, ac[2:], d, 98, 0)
        coro.notas(t, ac[1:], d, 104, 0)
        piano.notas(t, [b + '1'], 3, 104, 0)
    for q in (tuba, trombon, trompa, coro):
        q.crece(30.4, 31.5, 112, 20)
    # 31,25-36,5: la ventana. Vuelve la melodía de Tomero, sola y más lenta; el aire se junta para el grito
    lentas.crece(31.3, 32.4, 20, 60)
    lentas.notas(31.4, ['D3', 'A3'], 4.9, 52, 0)
    for t, n, d in ((32.7, 'D3', 1.15), (33.85, 'A3', 1.55), (35.4, 'G#3', 1.0)):
        chelo.nota(t, n, d, 78, 0)
    trem.crece(34.2, 36.45, 4, 92)
    trem.notas(34.2, ['A4', 'Bb4', 'D#5'], 2.25, 78, 0)
    voces.crece(34.6, 36.45, 10, 96)
    voces.notas(34.6, ['D3', 'Eb3'], 1.85, 76, 0)
    # 36,5: negro. Un golpe y lo que queda sonando, debajo del grito y del título
    m.put(C.bombo(1.2), NEGRO)
    piano.notas(NEGRO, ['D1', 'D2'], 4.4, 92, 0)
    s = drone(hz('D1'), LARGO - NEGRO, .4)
    m.put(s * env(len(s), .05, 3.6), NEGRO)
    s = m.junta(.42, 3.2, 4200)[:m.N]
    # las partes calladas suben un poco: en el parlante de un teléfono, si no, no se oyen
    e = np.sqrt(np.convolve((s ** 2).mean(1)[::100], np.ones(int(.7 * SR / 100)) / int(.7 * SR / 100), 'same')) + 1e-5
    g = np.minimum((e / e.max()) ** -.42, 3.4)
    s *= np.interp(np.arange(len(s)), np.arange(len(g)) * 100, g)[:, None]
    s *= nivel(s, .125)
    a, b = int(.05 * SR), int(1.6 * SR)
    s[:a] *= np.linspace(0, 1, a)[:, None]
    s[-b:] *= np.cos(np.linspace(0, np.pi / 2, b))[:, None]
    guarda('inicial', s)


if __name__ == '__main__':
    inicial()
