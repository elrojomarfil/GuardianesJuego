"""Música del vuelo del Cap. 2 (Mendoza Invadida): aventura épica y emotiva en re mayor.

Pedido de Cris: que al arrancar el motor de la avioneta cambie la música, más emotiva, épica y de
aventura, en modo mayor. Es ORIGINAL: el tema, la armonía y los arreglos están compuestos para el
juego y no citan ninguna melodía existente.

    pip install numpy scipy
    python3 tools/music/vuelo.py      # escribe music/vuelo.wav (después: ffmpeg a music/vuelo.mp3)

Forma (108 negras por minuto, 48 compases, ~107 s, en lazo):
  intro (8)  colchón de cuerdas y celesta, la trompa anuncia el tema
  A (16)     marcha: cuerdas graves en corcheas, redoblante, timbal; trompetas con el tema
  B (8)      cantábile de cuerdas en blancas (la parte emotiva), con arpa
  A' (16)    todo el grupo: tema en trompetas y cuerdas, contracanto de trompas, platillos
La cola de la reverb del final se suma al principio para que el lazo no tenga corte.
"""
import os
import wave

import numpy as np
from scipy.signal import fftconvolve, butter, sosfilt

SR = 44100
BPM = 108
BEAT = 60 / BPM
BAR = 4 * BEAT
RNG = np.random.default_rng(2612)
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, '..', '..', 'music')
NAMES = {'C': 0, 'D': 2, 'E': 4, 'F': 5, 'G': 7, 'A': 9, 'B': 11}


def hz(n):
    k = NAMES[n[0]]
    i = 1
    while i < len(n) and n[i] in '#b':
        k += 1 if n[i] == '#' else -1
        i += 1
    return 440.0 * 2 ** ((k + 12 * (int(n[i:]) + 1) - 69) / 12)


NBARS = 48
N = int(SR * BAR * NBARS)
TAIL = int(SR * 4)
L = np.zeros(N + TAIL)
R = np.zeros(N + TAIL)


def put(sig, t0, pan=0.0, gain=1.0):
    i = int(t0 * SR)
    j = min(len(L), i + len(sig))
    if j <= i:
        return
    s = sig[:j - i] * gain
    L[i:j] += s * np.sqrt(0.5 * (1 - pan))
    R[i:j] += s * np.sqrt(0.5 * (1 + pan))


def env(n, a, r, sus=1.0):
    e = np.ones(n) * sus
    na, nr = max(1, int(a * SR)), max(1, int(r * SR))
    e[:na] = np.linspace(0, 1, na) * (1 if sus >= 1 else 1)
    if nr < n:
        e[-nr:] *= np.linspace(1, 0, nr)
    return e


def additive(f, dur, harm, vib=0.0, vibf=5.2, bright=None, detune=0.0):
    """Suma de armónicos (sin aliasing). harm(k) da la amplitud del armónico k; bright: envolvente de brillo."""
    n = int(dur * SR)
    t = np.arange(n) / SR
    ph_mod = vib * np.sin(2 * np.pi * vibf * t) * np.clip(t / 0.35, 0, 1)
    out = np.zeros(n)
    kmax = int(min(28, 16000 / f))
    base = 2 * np.pi * f * (1 + detune) * t + ph_mod * 2 * np.pi * f * 0.0
    vibr = 1 + vib * np.sin(2 * np.pi * vibf * t) * np.clip(t / 0.35, 0, 1)
    phase = 2 * np.pi * np.cumsum(f * (1 + detune) * vibr) / SR
    for k in range(1, kmax + 1):
        a = harm(k)
        if bright is not None:
            a = a * bright ** (0.12 * (k - 1))
        out += a * np.sin(k * phase + RNG.uniform(0, 6.28))
    return out


# ---------- instrumentos ----------
def strings(f, dur, vol=1.0, a=0.35):
    n = int((dur + 0.6) * SR)
    s = sum(additive(f, dur + 0.6, lambda k: 1 / k ** 1.25, vib=0.004, vibf=5.0 + d * 30, detune=d) for d in (-0.004, 0.0, 0.0045))
    return s * env(n, a, 0.6) * vol * 0.11


def brass(f, dur, vol=1.0):
    n = int((dur + 0.25) * SR)
    e = env(n, 0.045, 0.25)
    br = np.clip(e * 1.1, 0.02, 1)
    s = additive(f, dur + 0.25, lambda k: 1 / k, vib=0.005, vibf=5.5, bright=br)
    s += 0.5 * additive(f, dur + 0.25, lambda k: 1 / k, vib=0.005, vibf=5.8, bright=br, detune=0.003)
    sw = np.ones(n)
    sw[:int(0.08 * SR)] = np.linspace(0.6, 1.15, int(0.08 * SR))  # el ataque del metal
    return s * e * sw * vol * 0.12


def horn(f, dur, vol=1.0):
    n = int((dur + 0.3) * SR)
    e = env(n, 0.09, 0.3)
    s = additive(f, dur + 0.3, lambda k: 1 / k ** 1.8, vib=0.004, vibf=5.0, bright=np.clip(e, 0.05, 1))
    return s * e * vol * 0.16


def celesta(f, dur, vol=1.0):
    n = int(2.0 * SR)
    t = np.arange(n) / SR
    s = np.sin(2 * np.pi * f * t) + 0.3 * np.sin(2 * np.pi * 2 * f * t) * np.exp(-t * 6) + 0.12 * np.sin(2 * np.pi * 4.01 * f * t) * np.exp(-t * 12)
    return s * np.exp(-t * 2.6) * vol * 0.09


def harp(f, dur, vol=1.0):
    n = int(2.4 * SR)
    t = np.arange(n) / SR
    s = sum((0.8 ** k) * np.sin(2 * np.pi * k * f * t) * np.exp(-t * (1.6 + k * 0.9)) for k in range(1, 6))
    return s * np.minimum(1, t / 0.004) * vol * 0.1


def lowstr(f, dur, vol=1.0):
    n = int((dur + 0.12) * SR)
    e = env(n, 0.012, 0.12)
    e *= np.exp(-np.arange(n) / SR * 3)
    s = additive(f, dur + 0.12, lambda k: 1 / k ** 1.1, bright=np.clip(e, 0.05, 1))
    return s * e * vol * 0.16


def timpani(f, vol=1.0):
    n = int(1.6 * SR)
    t = np.arange(n) / SR
    fr = f * (1 + 0.04 * np.exp(-t * 30))
    s = np.sin(2 * np.pi * np.cumsum(fr) / SR) + 0.4 * np.sin(2 * np.pi * np.cumsum(fr * 1.5) / SR) * np.exp(-t * 4)
    nz = RNG.standard_normal(n) * np.exp(-t * 40) * 0.3
    return (s * np.exp(-t * 2.2) + nz) * vol * 0.32


def snare(vol=1.0):
    n = int(0.3 * SR)
    t = np.arange(n) / SR
    nz = sosfilt(butter(2, [1500, 7000], 'bandpass', fs=SR, output='sos'), RNG.standard_normal(n))
    return (nz * np.exp(-t * 22) * 0.9 + np.sin(2 * np.pi * 190 * t) * np.exp(-t * 30) * 0.5) * vol * 0.2


def cymbal(dur, swell=False, vol=1.0):
    n = int(dur * SR)
    t = np.arange(n) / SR
    nz = sosfilt(butter(2, 5000, 'highpass', fs=SR, output='sos'), RNG.standard_normal(n))
    e = (t / dur) ** 2 if swell else np.exp(-t * 1.3)
    return nz * e * vol * 0.06


# ---------- la partitura (re mayor, original) ----------
CH = {  # acordes: notas del colchón (de grave a agudo) y la fundamental para los bajos
    'D': (['D3', 'A3', 'D4', 'F#4'], 'D2'), 'Bm': (['B2', 'F#3', 'D4', 'F#4'], 'B1'), 'G': (['G2', 'D3', 'B3', 'D4'], 'G1'),
    'A': (['A2', 'E3', 'C#4', 'E4'], 'A1'), 'Em': (['E3', 'B3', 'E4', 'G4'], 'E2'), 'C': (['C3', 'G3', 'C4', 'E4'], 'C2'),
    'Gm': (['G2', 'D3', 'Bb3', 'D4'], 'G1'), 'A7': (['A2', 'E3', 'G3', 'C#4'], 'A1'), 'Asus': (['A2', 'E3', 'D4', 'E4'], 'A1'),
    'F#m': (['F#2', 'C#3', 'A3', 'C#4'], 'F#1'), 'D/F#': (['F#2', 'A3', 'D4', 'F#4'], 'F#1'),
}
# el tema (A): nota, duración en negras
THEME1 = [('A3', .75), ('D4', .25), ('F#4', 1), ('A4', 2),
          ('G4', .75), ('F#4', .25), ('E4', 1), ('B4', 2),
          ('A4', .75), ('G4', .25), ('F#4', 1), ('D5', 1.5), ('C#5', .5),
          ('B4', 3), ('A4', 1),
          ('G4', .75), ('A4', .25), ('B4', 1), ('E5', 2),
          ('D5', .75), ('C#5', .25), ('B4', 1), ('A4', 1), ('F#4', 1),
          ('G4', 1), ('B4', 1), ('A4', .75), ('G4', .25), ('E4', 1),
          ('D4', 4)]
THEME2 = THEME1[:13] + [('B4', 3), ('A4', 1),
                        ('B4', .75), ('C#5', .25), ('D5', 1), ('G5', 2),
                        ('D5', 1.5), ('Bb4', .5), ('G4', 2),
                        ('A4', 1.5), ('B4', .5), ('C#5', 1), ('E5', 1),
                        ('D5', 4)]
CH_A1 = [['D'], ['Em'], ['Bm'], ['G', 'A'], ['C'], ['D/F#'], ['G', 'A'], ['D']]
CH_A2 = [['D'], ['Em'], ['Bm'], ['G', 'A'], ['G'], ['Gm'], ['A7'], ['D']]
# el cantábile (B)
SONG = [('F#5', 2), ('E5', 1), ('D5', 1), ('D5', 2), ('B4', 2), ('A4', 2), ('F#4', 1), ('A4', 1), ('E5', 4),
        ('D5', 2), ('E5', 1), ('F#5', 1), ('G5', 3), ('F#5', .5), ('E5', .5), ('F#5', 2), ('D5', 2), ('E5', 4)]
CH_B = [['Bm'], ['G'], ['D'], ['A'], ['G'], ['Em'], ['Bm'], ['Asus', 'A']]
# contracanto de trompas para A' (blancas)
COUNTER = [('F#4', 2), ('A4', 2), ('G4', 2), ('E4', 2), ('F#4', 4), ('D4', 2), ('E4', 2),
           ('E4', 4), ('F#4', 4), ('G4', 2), ('F#4', 2), ('E4', 4)]


def play_line(line, t0, inst, vol=1.0, pan=0.0, oct=0):
    t = t0
    for n, d in line:
        if n:
            put(inst(hz(n) * 2 ** oct, d * BEAT * 0.96, vol), t, pan)
        t += d * BEAT
    return t


def pads(chords, t0, vol=1.0, oct=0):
    for b, bar in enumerate(chords):
        for i, c in enumerate(bar):
            d = BAR / len(bar)
            for j, n in enumerate(CH[c][0]):
                put(strings(hz(n) * 2 ** oct, d, vol), t0 + b * BAR + i * d, pan=-0.5 + j * 0.33)


def march_bass(chords, t0, vol=1.0):
    for b, bar in enumerate(chords):
        for i, c in enumerate(bar):
            d = BAR / len(bar)
            root = hz(CH[c][1]) * 2
            for k in range(int(d / (BEAT / 2))):
                pat = [1, 1, 1.5, 1, 1, 1, 2, 1][k % 8]
                put(lowstr(root * (1.5 if pat == 1.5 else 2 if pat == 2 else 1), BEAT / 2 * 0.8, vol * (1.15 if k % 4 == 0 else .85)), t0 + b * BAR + i * d + k * BEAT / 2, pan=-0.2)


def drums(bars, t0, vol=1.0, timp_root='D2'):
    for b in range(bars):
        tb = t0 + b * BAR
        for x, v in [(0, 1), (1.5, .6), (1.75, .7), (2, .9), (3, .8), (3.5, .6), (3.75, .7)]:
            put(snare(v * vol), tb + x * BEAT, pan=0.25)
        if b % 4 == 0:
            put(timpani(hz(timp_root), vol), tb, pan=-0.1)
        if b % 4 == 3:  # redoble de timbal hacia la frase siguiente
            for k in range(8):
                put(timpani(hz('A1'), vol * (0.3 + k * 0.08)), tb + 2 * BEAT + k * BEAT / 4, pan=-0.1)


t = 0.0
# intro: colchón y celesta, la trompa anuncia el tema
INTRO_CH = [['D'], ['D'], ['Bm'], ['Bm'], ['G'], ['G'], ['A'], ['Asus', 'A']]
pads(INTRO_CH, t, 0.8)
for b, bar in enumerate(INTRO_CH):
    notes = CH[bar[0]][0][1:] + [CH[bar[0]][0][2]]
    for k in range(8):
        put(celesta(hz(notes[k % 4]) * 2, 0.4, 0.8 if k % 4 == 0 else 0.6), t + b * BAR + k * BEAT / 2, pan=0.45)
play_line(THEME1[:7], t + 4 * BAR, horn, 0.9, -0.3)
put(cymbal(BAR, swell=True, vol=0.8), t + 7 * BAR)
put(timpani(hz('A1'), 0.6), t + 7 * BAR + 2 * BEAT)
t += 8 * BAR
# A: la marcha con el tema en trompetas
pads(CH_A1 + CH_A2, t, 0.55)
march_bass(CH_A1 + CH_A2, t)
drums(16, t)
play_line(THEME1, t, brass, 1.0, 0.15)
play_line(THEME2, t + 8 * BAR, brass, 1.05, 0.15)
put(cymbal(2.5, vol=0.9), t)
put(cymbal(2.5, vol=0.9), t + 8 * BAR)
t += 16 * BAR
# B: el cantábile (la parte emotiva)
pads(CH_B, t, 0.9)
play_line(SONG, t, strings, 1.6, 0.05, oct=0)
play_line(SONG, t, strings, 0.9, -0.1, oct=-1)
for b, bar in enumerate(CH_B):
    ns = CH[bar[0]][0]
    for k in range(8):
        put(harp(hz(ns[[0, 1, 2, 3, 2, 3, 1, 2][k]]) * 2, 0.4, 0.7), t + b * BAR + k * BEAT / 2, pan=-0.4)
    put(lowstr(hz(CH[bar[0]][1]) * 2, BAR * 0.9, 0.5), t + b * BAR)
put(cymbal(BAR, swell=True), t + 7 * BAR)
for k in range(16):
    put(snare(0.25 + k * 0.04), t + 7 * BAR + 2 * BEAT + k * BEAT / 8, pan=0.25)
t += 8 * BAR
# A': todo el grupo
pads(CH_A1 + CH_A2, t, 0.7)
march_bass(CH_A1 + CH_A2, t, 1.1)
drums(16, t, 1.1)
play_line(THEME1, t, brass, 1.1, 0.2)
play_line(THEME2, t + 8 * BAR, brass, 1.15, 0.2)
play_line(THEME1, t, strings, 1.3, -0.25, oct=1)
play_line(THEME2, t + 8 * BAR, strings, 1.3, -0.25, oct=1)
play_line(COUNTER + COUNTER, t, horn, 0.8, -0.45)
for b in (0, 4, 8, 12, 15):
    put(cymbal(3, vol=1.0), t + b * BAR)
t += 16 * BAR

# reverb de sala (respuesta al impulso sintética, estéreo) y lazo sin corte
ir_n = int(2.6 * SR)
tt = np.arange(ir_n) / SR
irL = RNG.standard_normal(ir_n) * np.exp(-tt * 2.4)
irR = RNG.standard_normal(ir_n) * np.exp(-tt * 2.4)
irL[:int(0.012 * SR)] = 0
irR[:int(0.017 * SR)] = 0
irL /= np.sqrt(np.sum(irL ** 2))
irR /= np.sqrt(np.sum(irR ** 2))
wetL = fftconvolve(L, irL)[:len(L)]
wetR = fftconvolve(R, irR)[:len(R)]
mixL = L + 0.32 * wetL
mixR = R + 0.32 * wetR
outL = mixL[:N].copy()
outR = mixR[:N].copy()
outL[:TAIL] += mixL[N:N + TAIL]
outR[:TAIL] += mixR[N:N + TAIL]
peak = max(np.max(np.abs(outL)), np.max(np.abs(outR)))
outL, outR = outL / peak * 0.89, outR / peak * 0.89
pcm = (np.stack([outL, outR], 1) * 32767).astype('<i2')
os.makedirs(OUT, exist_ok=True)
with wave.open(os.path.join(OUT, 'vuelo.wav'), 'wb') as w:
    w.setnchannels(2)
    w.setsampwidth(2)
    w.setframerate(SR)
    w.writeframes(pcm.tobytes())
print('music/vuelo.wav', round(N / SR, 1), 's')
