"""Música del Cap. 3 "Miedo a la oscuridad" (Mendoza Invadida): terror de supervivencia, a la japonesa.

Pedido de Cris: una música para el capítulo en la línea del survival horror japonés (ambiente
inquietante, piano triste y desafinado, metales y chirridos lejanos), y para la pelea con Ramírez una
versión más movida y de acción, en la misma tonalidad, para que la transición sea natural. Cuando
Ramírez muere vuelve la del capítulo. Es ORIGINAL: el motivo, la armonía y los arreglos están
compuestos para el juego y no citan ninguna melodía existente.

    pip install numpy scipy
    python3 tools/music/miedo.py      # escribe music/miedo.wav y music/ramirez.wav (después: ffmpeg a .mp3)

miedo (62 negras por minuto, 24 compases, ~93 s, en lazo), re menor con la séptima alta y el tritono:
  drone grave que respira, colchón de cuerdas sintéticas con acordes que no terminan de resolver,
  un piano de cinta (se desafina despacio) con un motivo de cinco notas que aparece y se va,
  golpes de metal inarmónicos lejos, un chirrido de chapa cada tanto y un latido sordo al final.
ramirez (146 negras por minuto, 32 compases, ~53 s, en lazo), también en re:
  bajo distorsionado en semicorcheas (re frigio), percusión industrial (bombo, chapa, tachos),
  acordes cortados de cuerdas y el mismo motivo del piano, ahora rápido y en octavas.
"""
import os
import wave

import numpy as np
from scipy.signal import fftconvolve, butter, sosfilt

SR = 44100
RNG = np.random.default_rng(1977)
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


def lp(x, f, order=2):
    return sosfilt(butter(order, f / (SR / 2), 'low', output='sos'), x)


def hp(x, f, order=2):
    return sosfilt(butter(order, f / (SR / 2), 'high', output='sos'), x)


def bp(x, f0, f1):
    return sosfilt(butter(2, [f0 / (SR / 2), f1 / (SR / 2)], 'band', output='sos'), x)


class Mix:
    def __init__(self, seconds, tail=5.0):
        self.N = int(SR * seconds)
        self.T = int(SR * tail)
        self.L = np.zeros(self.N + self.T)
        self.R = np.zeros(self.N + self.T)

    def put(self, sig, t0, pan=0.0, gain=1.0):
        i = int(t0 * SR)
        j = min(len(self.L), i + len(sig))
        if j <= i:
            return
        s = sig[:j - i] * gain
        self.L[i:j] += s * np.sqrt(0.5 * (1 - pan))
        self.R[i:j] += s * np.sqrt(0.5 * (1 + pan))

    def render(self, name, wet=0.4, rt=3.0, pre=0.02, peak_to=0.89):
        """Reverb de sala grande (respuesta al impulso sintética), lazo sin corte y normalizado."""
        n = int(rt * 1.2 * SR)
        tt = np.arange(n) / SR
        irs = []
        for d in (pre, pre + 0.007):
            ir = RNG.standard_normal(n) * np.exp(-tt * 6.9 / rt)
            ir = lp(ir, 5200)
            ir[:int(d * SR)] = 0
            irs.append(ir / np.sqrt(np.sum(ir ** 2)))
        mL = self.L + wet * fftconvolve(self.L, irs[0])[:len(self.L)]
        mR = self.R + wet * fftconvolve(self.R, irs[1])[:len(self.R)]
        oL, oR = mL[:self.N].copy(), mR[:self.N].copy()
        oL[:self.T] += mL[self.N:self.N + self.T]
        oR[:self.T] += mR[self.N:self.N + self.T]
        pk = max(np.max(np.abs(oL)), np.max(np.abs(oR)))
        oL, oR = oL / pk * peak_to, oR / pk * peak_to
        pcm = (np.stack([oL, oR], 1) * 32767).astype('<i2')
        os.makedirs(OUT, exist_ok=True)
        with wave.open(os.path.join(OUT, name + '.wav'), 'wb') as w:
            w.setnchannels(2)
            w.setsampwidth(2)
            w.setframerate(SR)
            w.writeframes(pcm.tobytes())
        print('music/' + name + '.wav', round(self.N / SR, 1), 's')


def env(n, a, r):
    e = np.ones(n)
    na, nr = max(1, int(a * SR)), max(1, int(r * SR))
    e[:min(na, n)] = np.linspace(0, 1, na)[:min(na, n)]
    if nr < n:
        e[-nr:] *= np.linspace(1, 0, nr)
    return e


def saw(f, n, detune=0.0, drift=0.0, drift_f=0.1):
    """Diente de sierra limitado en banda (suma de armónicos)."""
    t = np.arange(n) / SR
    fr = f * (1 + detune) * (1 + drift * np.sin(2 * np.pi * drift_f * t + RNG.uniform(0, 6.28)))
    ph = 2 * np.pi * np.cumsum(fr) / SR
    out = np.zeros(n)
    for k in range(1, int(min(40, 15000 / f)) + 1):
        out += np.sin(k * ph) / k
    return out


# ---------- instrumentos ----------
def drone(f, dur, vol=1.0):
    n = int(dur * SR)
    t = np.arange(n) / SR
    s = saw(f, n, -0.003, 0.002, 0.05) + saw(f, n, 0.004, 0.002, 0.07) + 0.6 * np.sin(2 * np.pi * f / 2 * t)
    s = lp(s, 190, 4)
    breath = 0.7 + 0.3 * np.sin(2 * np.pi * t / 11.0)  # respira lento
    return s * breath * env(n, 4, 4) * vol * 0.22


def pad(notes, dur, vol=1.0, cutoff=900):
    n = int((dur + 2.5) * SR)
    s = np.zeros(n)
    for nt in notes:
        f = hz(nt)
        for d in (-0.006, 0.0, 0.007):
            s += saw(f, n, d, 0.0015, 0.2 + d * 20)
    s = lp(s, cutoff, 2)
    return s * env(n, 2.2, 2.5) * vol * 0.03


def tape_piano(f, vol=1.0, wow=0.004):
    """Piano viejo de cinta: ataque de martillo, armónicos apenas desafinados y la cinta que se estira."""
    n = int(4.5 * SR)
    t = np.arange(n) / SR
    fr = f * (1 + wow * np.sin(2 * np.pi * 0.35 * t) - 0.004 * (1 - np.exp(-t * 0.8)))
    ph = 2 * np.pi * np.cumsum(fr) / SR
    s = np.zeros(n)
    for k, a in ((1, 1.0), (2, 0.55), (3, 0.28), (4, 0.16), (5, 0.08), (7, 0.04)):
        s += a * np.sin(k * ph * (1 + 0.0007 * k * k)) * np.exp(-t * (1.1 + 0.55 * k))
    ham = bp(RNG.standard_normal(int(0.02 * SR)), 1500, 5000) * np.linspace(1, 0, int(0.02 * SR)) * 0.25
    s[:len(ham)] += ham
    return lp(s, 4200) * np.minimum(1, t / 0.003) * vol * 0.2


def metal(f, vol=1.0, dur=5.0):
    """Golpe de metal inarmónico (caño, chapa): parciales que no forman acorde."""
    n = int(dur * SR)
    t = np.arange(n) / SR
    s = np.zeros(n)
    for r, a, d in ((1.0, 1.0, 0.9), (2.76, 0.6, 1.4), (5.40, 0.35, 2.2), (8.93, 0.2, 3.5), (13.3, 0.12, 5.0)):
        s += a * np.sin(2 * np.pi * f * r * t + RNG.uniform(0, 6.28)) * np.exp(-t * d)
    return s * np.minimum(1, t / 0.002) * vol * 0.12


def scrape(dur, f0, f1, vol=1.0):
    """Chirrido de chapa: ruido en una banda angosta que se mueve, con un tono que roza."""
    n = int(dur * SR)
    t = np.arange(n) / SR
    fc = f0 * (f1 / f0) ** (t / dur)
    ph = 2 * np.pi * np.cumsum(fc) / SR
    tone = np.sin(ph) * (0.5 + 0.5 * np.sin(2 * np.pi * 13 * t)) + 0.4 * np.sin(2.01 * ph)
    nz = bp(RNG.standard_normal(n), 900, 3800) * 0.25
    return (tone * 0.6 + nz) * env(n, dur * 0.45, dur * 0.4) * vol * 0.05


def thump(vol=1.0):
    n = int(0.5 * SR)
    t = np.arange(n) / SR
    f = 55 * np.exp(-t * 4) + 32
    return np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 7) * vol * 0.5


def kick(vol=1.0):
    n = int(0.45 * SR)
    t = np.arange(n) / SR
    f = 140 * np.exp(-t * 28) + 45
    s = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 6)
    s[:int(0.004 * SR)] += RNG.standard_normal(int(0.004 * SR)) * 0.5
    return np.tanh(s * 2.2) * vol * 0.55


def clank(vol=1.0):
    """Golpe industrial: chapa + ruido corto."""
    n = int(0.6 * SR)
    t = np.arange(n) / SR
    s = metal(380 + RNG.uniform(-30, 30), 1.0, 0.6) * 4 * np.exp(-t * 5)
    s += hp(RNG.standard_normal(n), 1800) * np.exp(-t * 30) * 0.5
    return s * vol * 0.3


def snare(vol=1.0):
    n = int(0.3 * SR)
    t = np.arange(n) / SR
    s = bp(RNG.standard_normal(n), 900, 7000) * np.exp(-t * 16) + 0.5 * np.sin(2 * np.pi * 190 * t) * np.exp(-t * 22)
    return np.tanh(s * 1.5) * vol * 0.33


def hat(vol=1.0, open_=False):
    n = int((0.25 if open_ else 0.06) * SR)
    t = np.arange(n) / SR
    return hp(RNG.standard_normal(n), 7000) * np.exp(-t * (14 if open_ else 70)) * vol * 0.12


def dist_bass(f, dur, vol=1.0):
    n = int(dur * SR)
    s = saw(f, n, 0.0) + saw(f, n, 0.006) * 0.7 + np.sin(2 * np.pi * f / 2 * np.arange(n) / SR) * 0.8
    s = np.tanh(lp(s, 900) * 2.6)
    return lp(s, 1600) * env(n, 0.004, 0.03) * vol * 0.2


def stab(notes, dur, vol=1.0):
    n = int((dur + 0.1) * SR)
    s = sum(saw(hz(nt), n, d) for nt in notes for d in (-0.005, 0.005))
    s = np.tanh(lp(s, 2400) * 0.8)
    return s * env(n, 0.006, 0.09) * np.exp(-np.arange(n) / SR * 3) * vol * 0.07


def riser(dur, vol=1.0):
    n = int(dur * SR)
    t = np.arange(n) / SR
    s = np.zeros(n)
    for k in range(6):
        fc = 200 * (12 ** (t / dur))
        s += bp(RNG.standard_normal(n), 200 + k * 300, 800 + k * 900) * 0.15
    f = 80 * (8 ** (t / dur))
    s += np.sin(2 * np.pi * np.cumsum(f) / SR) * 0.3
    return s * (t / dur) ** 2 * vol * 0.25


# El motivo de la casa: cinco notas que suben y caen al tritono (re menor con sol#). Es del juego.
MOTIF = [('D5', 1.0), ('A4', 1.0), ('F5', 1.5), ('E5', 0.5), ('G#4', 3.0)]
MOTIF_B = [('D5', 1.0), ('A4', 1.0), ('Bb4', 1.5), ('A4', 0.5), ('C#5', 3.0)]


# ======================= MIEDO (el capítulo) =======================
def miedo():
    bpm = 62
    beat = 60 / bpm
    bar = 4 * beat
    bars = 24
    M = Mix(bars * bar, tail=6.0)
    # drone de re (y la quinta) todo el tema; el último tramo baja al mi bemol (frigio) y vuelve
    M.put(drone(hz('D2'), bars * bar + 4), 0, -0.1)
    M.put(drone(hz('A2'), bars * bar + 4, 0.45), 0, 0.2)
    # acordes cada 4 compases: no terminan de resolver
    chords = [['D3', 'F3', 'A3', 'E4'], ['Bb2', 'F3', 'A3', 'E4'], ['G2', 'Bb3', 'D4', 'A4'], ['A2', 'C#4', 'G4', 'Bb4'],
              ['D3', 'F3', 'A3', 'C#4'], ['Eb3', 'G3', 'Bb3', 'D4']]
    for i, ch in enumerate(chords):
        M.put(pad(ch, 4 * bar, 1.0 if i < 5 else 0.9, 700 + 200 * (i % 3)), i * 4 * bar, (-1) ** i * 0.25)
    # el piano: entra en el compás 2, aparece y se va; la segunda vez con la variante, la tercera más arriba
    def phrase(notes, t0, oct=0, vol=1.0, pan=0.0):
        t = t0
        for nt, d in notes:
            f = hz(nt) * 2 ** oct
            M.put(tape_piano(f, vol), t, pan)
            M.put(tape_piano(f * 1.002, vol * 0.18), t + 0.32, -pan)  # un eco de la sala
            t += d * beat
    phrase(MOTIF, 1 * bar, 0, 1.0, 0.15)
    phrase(MOTIF_B, 5 * bar, 0, 0.9, -0.1)
    phrase(MOTIF, 10 * bar, -1, 0.85, 0.2)
    phrase([('F5', 1.0), ('E5', 1.0), ('D5', 1.0), ('C#5', 1.0), ('Bb4', 2.0), ('A4', 2.0)], 13 * bar, 0, 0.7, -0.2)
    phrase(MOTIF, 17 * bar, 1, 0.6, 0.1)
    phrase(MOTIF_B, 21 * bar, 0, 0.8, -0.15)
    # notas sueltas graves del piano, como si alguien tocara en otro departamento
    for b, nt in ((3.5, 'D3'), (8.25, 'G#2'), (12.5, 'A2'), (15.75, 'D3'), (19.5, 'Eb3'), (23.25, 'G#2')):
        M.put(tape_piano(hz(nt), 0.7, 0.006), b * bar, -0.5)
    # metales lejos (sin compás)
    for t0, f, pan in ((2.7, 92, -0.7), (6.3, 131, 0.6), (9.9, 77, 0.3), (14.2, 110, -0.5), (18.6, 86, 0.7), (22.1, 123, -0.3)):
        M.put(lp(metal(f, 1.0, 6), 2500), t0 * bar, pan, 0.8)
    # chirridos de chapa
    for t0, f0, f1, pan in ((4.6, 700, 520, 0.5), (11.2, 480, 760, -0.6), (19.1, 900, 620, 0.3)):
        M.put(scrape(3.2, f0, f1), t0 * bar, pan)
    # latido sordo en los últimos compases, que se va antes de volver a empezar
    for b in range(16, 23):
        for k, off in enumerate((0, 0.32)):
            M.put(thump(0.35 + 0.08 * (b - 16) - 0.2 * k), b * bar + off * beat * 2, 0)
    M.render('miedo', wet=0.55, rt=4.2, pre=0.03)


# ======================= RAMÍREZ (la pelea) =======================
def ramirez():
    bpm = 146
    beat = 60 / bpm
    bar = 4 * beat
    s16 = beat / 4
    bars = 32
    M = Mix(bars * bar, tail=3.0)
    # bajo: re frigio en semicorcheas (el mi bemol muerde)
    riff = ['D2', 'D2', 'D3', 'D2', 'F2', 'D2', 'Eb2', 'D2', 'D2', 'D2', 'C3', 'D2', 'Ab2', 'G2', 'Eb2', 'D2']
    riff2 = ['Bb1', 'Bb1', 'Bb2', 'Bb1', 'D2', 'Bb1', 'C2', 'Bb1', 'A1', 'A1', 'A2', 'A1', 'C#2', 'A1', 'Eb2', 'A1']
    for b in range(bars):
        sec = b // 8
        if sec == 3 and b % 8 >= 7:
            continue  # el corte antes de volver
        rf = riff2 if (b % 4 == 3 and sec in (1, 2)) else riff
        for i, nt in enumerate(rf):
            if sec == 3 and i % 2:
                continue  # en la última parte, el bajo a la mitad
            M.put(dist_bass(hz(nt), s16 * 0.9, 1.0 if i % 4 == 0 else 0.8), b * bar + i * s16, 0)
    # percusión industrial
    for b in range(bars):
        sec = b // 8
        t = b * bar
        if sec == 3 and b % 8 >= 7:
            if b % 8 == 7:
                M.put(riser(bar), t, 0)
            continue
        for k in (0, 6, 8, 11) if sec else (0, 8):
            M.put(kick(), t + k * s16, 0)
        if sec:
            for k in (4, 12):
                M.put(snare(), t + k * s16, 0.05)
                M.put(clank(0.6), t + k * s16, -0.4)
        for k in range(16):
            if sec >= 1 or k % 2 == 0:
                M.put(hat(0.8 if k % 4 == 2 else 0.5, open_=(k == 14 and sec == 2)), t + k * s16, 0.3)
        if b % 2:
            M.put(clank(0.45), t + 15 * s16, 0.6)
    # acordes cortados (desde la segunda parte)
    ch = [['D4', 'F4', 'A4'], ['Eb4', 'G4', 'Bb4'], ['D4', 'F4', 'A4'], ['C#4', 'E4', 'G4']]
    for b in range(8, 24):
        c = ch[b % 4]
        for k in (0, 3, 6, 10):
            M.put(stab(c, s16 * 1.4, 1.0 if k == 0 else 0.7), b * bar + k * s16, (-1) ** k * 0.35)
    # el motivo del piano, rápido y en octavas (tercera parte) y una vez más en la última
    def run(notes, t0, vol):
        t = t0
        for nt, d in notes:
            f = hz(nt)
            M.put(tape_piano(f, vol, 0.002), t, -0.2)
            M.put(tape_piano(f * 2, vol * 0.6, 0.002), t, 0.2)
            t += d * beat * 0.5
    for b in range(16, 24, 2):
        run(MOTIF if b % 4 == 0 else MOTIF_B, b * bar, 1.0)
    run(MOTIF, 24 * bar, 0.8)
    run(MOTIF_B, 26 * bar, 0.8)
    # metales grandes al cambiar de parte
    for b in (0, 8, 16, 24):
        M.put(metal(98, 1.4, 4), b * bar, 0)
    M.render('ramirez', wet=0.25, rt=2.0, pre=0.015, peak_to=0.92)


if __name__ == '__main__':
    miedo()
    ramirez()
