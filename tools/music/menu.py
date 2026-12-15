"""Música de la pantalla de inicio de "Teorema": triste y oscura, a la manera del terror japonés.

Pedido de Cris: para el menú de inicio (la portada con el edificio Gómez en una noche de nieve), una
música triste y algo oscura en la línea de los juegos de terror japoneses. Es ORIGINAL: la melodía,
la armonía y los arreglos están compuestos para el juego y no citan ninguna pieza existente.

    pip install numpy scipy
    python3 tools/music/menu.py      # escribe music/menu.wav (después: ffmpeg a .mp3)

menu (72 negras por minuto, 32 compases, ~107 s, en lazo), la menor:
  Am(add9) – Fmaj7 – Dm6 – E7(b9), la cadencia triste que vuelve siempre al mismo lugar.
  Viento con nieve y crujido de disco viejo de fondo, drone grave, guitarra con trémolo de púa
  (casi mandolina) lejos y con mucha sala, ritmo lento y polvoriento de bombo y tambor apagado,
  un piano de cinta con la melodía y, cada tanto, una radio que se sintoniza sola y un metal lejano.
"""
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from miedo import SR, RNG, Mix, hz, lp, hp, bp, env, drone, pad, tape_piano, metal, kick, snare, hat  # noqa: E402

BPM = 72
BEAT = 60 / BPM
BAR = 4 * BEAT
BARS = 32

# acordes (uno por compás): notas del colchón y del trémolo de la guitarra
CHORDS = [
    (['A2', 'E3', 'B3', 'C4'], ['A3', 'E4', 'B4', 'C5', 'E5', 'B4']),   # Am(add9)
    (['F2', 'C3', 'A3', 'E4'], ['F3', 'C4', 'E4', 'A4', 'C5', 'E4']),   # Fmaj7
    (['D2', 'A2', 'F3', 'B3'], ['D4', 'F4', 'A4', 'B4', 'D5', 'A4']),   # Dm6
    (['E2', 'B2', 'G#3', 'F4'], ['E4', 'G#4', 'B4', 'D5', 'F5', 'B4']),  # E7(b9)
]
# la melodía del piano (compuesta para el juego): dos frases de cuatro compases
MEL_A = [('E5', 1.5), ('D5', .5), ('C5', 1), ('B4', 1), ('A4', 2), ('C5', 1), ('A4', 1), ('F5', 1.5), ('E5', .5), ('D5', 1), ('A4', 1), ('G#4', 3), ('B4', 1)]
MEL_B = [('E5', 1), ('A5', 2), ('G5', 1), ('F5', 1.5), ('E5', .5), ('C5', 2), ('D5', 1), ('F5', 1), ('E5', 1), ('D5', 1), ('B4', 2), ('G#4', 1.5), ('A4', .5)]


def pluck(f, dur=0.5, vol=1.0):
    """Cuerda punteada con púa: brillo que se apaga rápido y un cuerpo de guitarra chico."""
    n = int(dur * SR)
    t = np.arange(n) / SR
    s = np.zeros(n)
    for k, a in ((1, 1.0), (2, .6), (3, .45), (4, .25), (5, .18), (6, .1), (8, .05)):
        s += a * np.sin(2 * np.pi * f * k * t * (1 + .0004 * k)) * np.exp(-t * (3 + 2.2 * k))
    s[:int(.003 * SR)] += RNG.standard_normal(int(.003 * SR)) * .3
    return bp(s, 160, 4200) * np.minimum(1, t / .002) * vol * .1


def tremolo(notes, t0, bars, m, vol=1.0, pan=0.0):
    """Trémolo de púa: cada nota del arpegio se repite en fusas, con la mano que no es perfecta."""
    step = BEAT / 8
    k = 0
    t = t0
    while t < t0 + bars * BAR - step:
        nt = notes[(k // 8) % len(notes)]
        acc = 1.0 if k % 8 == 0 else .55 + .2 * RNG.random()
        m.put(pluck(hz(nt), .35, vol * acc), t + RNG.normal(0, .004), pan)
        t += step
        k += 1


def wind(dur, vol=1.0):
    """Viento con nieve: ruido filtrado que sube y baja en ráfagas."""
    n = int(dur * SR)
    t = np.arange(n) / SR
    s = lp(hp(RNG.standard_normal(n), 180), 1400, 2)
    g = .5 + .5 * np.sin(2 * np.pi * t / 13.0) * np.sin(2 * np.pi * t / 5.3 + 1)
    whistle = np.sin(2 * np.pi * np.cumsum(700 + 160 * np.sin(2 * np.pi * t / 9.0)) / SR) * .04 * (g ** 3)
    return (s * (.35 + .65 * g) + whistle) * vol * .06


def crackle(dur, vol=1.0):
    """Crujido de disco viejo."""
    n = int(dur * SR)
    s = np.zeros(n)
    idx = RNG.integers(0, n, int(dur * 9))
    s[idx] = RNG.choice([-1, 1], len(idx)) * RNG.uniform(.2, 1, len(idx))
    s = hp(s, 900) + lp(RNG.standard_normal(n), 2500) * .02
    return s * vol * .05


def radio(dur, vol=1.0):
    """Una radio que se sintoniza sola: estática que barre y un tono que casi es una voz."""
    n = int(dur * SR)
    t = np.arange(n) / SR
    fc = 600 + 1800 * (.5 + .5 * np.sin(2 * np.pi * t / dur * 1.5))
    st = bp(RNG.standard_normal(n), 500, 3200)
    tone = np.sin(2 * np.pi * np.cumsum(fc * .25) / SR) * (.5 + .5 * np.sin(2 * np.pi * 6.5 * t))
    return (st * .6 + tone * .25) * env(n, dur * .4, dur * .5) * vol * .05


def dusty(x):
    """Pasa el ritmo por un parlante viejo: sin graves profundos ni brillo."""
    return lp(hp(x, 70), 3200)


def menu():
    dur = BARS * BAR
    m = Mix(dur, tail=6)
    m.put(wind(dur + 6, 1.0), 0, -.2)
    m.put(crackle(dur + 6, 1.0), 0, .1)
    m.put(drone(hz('A1'), dur + 4, .9), 0)
    for b in range(BARS):
        t = b * BAR
        bass, arp = CHORDS[b % 4]
        if b >= 2 and b < 28:  # el colchón de cuerdas llega despacio y se va antes del lazo
            m.put(pad(bass, BAR, .7, 700), t, (-1) ** b * .15)
        if 4 <= b < 30:
            tremolo(arp, t, 1, m, .8 if b < 8 or b >= 26 else 1.0, .35)
        if 8 <= b < 26:  # ritmo lento y polvoriento (medio tiempo)
            for beat, inst in ((0, 'k'), (1.5, 'k'), (2, 's'), (3.75, 'k')):
                if inst == 'k':
                    m.put(dusty(kick(.8)), t + beat * BEAT, 0)
                else:
                    m.put(dusty(snare(.7)), t + beat * BEAT, .05)
            for e in range(8):
                m.put(hat(.55 if e % 2 else .8), t + e * BEAT / 2 + (.04 if e % 2 else 0), -.25)
        if b in (3, 15, 27):
            m.put(metal(hz('D#3'), .9, 6), t + 2 * BEAT, .6)
        if b in (11, 23):
            m.put(radio(BAR * 1.5, 1.0), t + BEAT, -.55)
    # la melodía del piano: entra en el compás 12, frase A, frase B, y otra vez A más lejos
    for start, mel, vol in ((12, MEL_A, 1.0), (16, MEL_B, 1.0), (20, MEL_A, .9), (24, MEL_B, .7)):
        tt = start * BAR
        for nt, d in mel:
            m.put(tape_piano(hz(nt), vol, .006), tt, -.1)
            m.put(tape_piano(hz(nt) / 2, vol * .35, .006), tt + .01, -.1)
            tt += d * BEAT
    # un piano solo, muy despacio, para abrir y cerrar (lo que suena cuando el lazo vuelve a empezar)
    for b, nts in ((0, ['A4', 'E5']), (1, ['C5']), (2, ['F4', 'A4']), (3, ['G#4']), (28, ['A4', 'E5']), (29, ['C5']), (30, ['F4', 'D5']), (31, ['G#4', 'B4'])):
        for i, nt in enumerate(nts):
            m.put(tape_piano(hz(nt), .75, .008), b * BAR + i * 1.5 * BEAT, .2)
    m.render('menu', wet=.55, rt=4.2, pre=.03)


if __name__ == '__main__':
    menu()
