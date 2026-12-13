"""Música de respaldo para Mendoza Invadida: tecno oscuro con momentos atmosféricos y un motivo
de "asombro" de cine de ciencia ficción (original, no copia ningún tema). Los graves los lleva un
ostinato de bajo tipo Moog (sierras por un filtro escalera con resonancia), pedido de Cris.

    pip install numpy scipy
    python3 tools/music/tecno_oscuro.py      # escribe music/camino.wav y music/ente.wav

Después se convierten a MP3 con ffmpeg (ver music/README.md). Cada tema se renderiza dos vueltas
seguidas y se guarda la segunda, así las colas de reverb y delay del final entran al principio y
el loop no tiene corte.

La técnica (síntesis por código con numpy, filtros que se mueven, reverb por convolución) sigue la
de las partituras en Python de lemo-opuscar (código MIT, Lemomo / LemoLab 2026).
"""
import os
import wave

import numpy as np
from scipy.signal import butter, sosfilt, sosfilt_zi, fftconvolve

SR = 44100
RNG = np.random.default_rng(1810)
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, '..', '..', 'music')

# Ostinatos (semitonos sobre la raíz del acorde, en semicorcheas). Originales.
OST_CAMINO = [0, 0, 12, 0, 7, 0, 10, 12, 0, 0, 12, 0, 7, 12, 10, 7]
OST_CAMINO_BREAK = [0, None, None, 0, None, None, 12, None, 0, None, None, 0, None, 7, None, None]
OST_ENTE = [0, 12, 0, 0, 13, 0, 12, 0, 0, 12, 0, 6, 0, 12, 13, 12]

NAMES = {'C': 0, 'D': 2, 'E': 4, 'F': 5, 'G': 7, 'A': 9, 'B': 11}


def hz(n):
    k = NAMES[n[0]]
    i = 1
    while i < len(n) and n[i] in '#b':
        k += 1 if n[i] == '#' else -1
        i += 1
    return 440.0 * 2 ** ((k + 12 * (int(n[i:]) + 1) - 69) / 12)


def up(n):
    """La misma nota una octava arriba."""
    return n[:-1] + str(int(n[-1]) + 1)


def ns(sec):
    return max(1, int(round(sec * SR)))


# ---------------- osciladores y filtros ----------------
def phase(f, n, drift=0.0):
    f = np.broadcast_to(np.asarray(f, dtype=np.float64), (n,)).copy()
    if drift:
        f *= 1 + drift * np.sin(2 * np.pi * 0.3 * np.arange(n) / SR + RNG.random() * 6)
    return np.cumsum(f / SR) % 1.0


def saw(f, n, drift=0.0):
    return 2 * phase(f, n, drift) - 1


def square(f, n, duty=0.5):
    return np.where(phase(f, n) < duty, 1.0, -1.0)


def sine(f, n):
    return np.sin(2 * np.pi * phase(f, n))


def tri(f, n):
    return 2 * np.abs(2 * phase(f, n) - 1) - 1


def noise(n):
    return RNG.standard_normal(n)


def lp(x, f, o=2):
    return sosfilt(butter(o, min(f, SR / 2 - 100), 'low', fs=SR, output='sos'), x)


def hp(x, f, o=2):
    return sosfilt(butter(o, f, 'high', fs=SR, output='sos'), x)


def bp(x, a, b, o=2):
    return sosfilt(butter(o, [a, b], 'band', fs=SR, output='sos'), x)


def sweep_lp(x, cut, block=256):
    """Pasabajos que se mueve: cut es un array del largo de x (Hz)."""
    y = np.empty_like(x)
    zi = None
    for i in range(0, len(x), block):
        f = float(np.clip(cut[min(i, len(cut) - 1)], 40, SR / 2 - 200))
        sos = butter(2, f, 'low', fs=SR, output='sos')
        if zi is None:
            zi = sosfilt_zi(sos) * 0
        y[i:i + block], zi = sosfilt(sos, x[i:i + block], zi=zi)
    return y


def env(n, a=0.005, d=0.1, s=0.7, r=0.1):
    """ADSR en muestras (r se suma al final dentro de n)."""
    e = np.full(n, float(s))
    na, nd, nr = ns(a), ns(d), ns(r)
    na = min(na, n)
    e[:na] = np.linspace(0, 1, na)
    if na < n:
        k = min(nd, n - na)
        e[na:na + k] = np.linspace(1, s, k)
    if nr < n:
        e[-nr:] *= np.linspace(1, 0, nr)
    return e


def expd(n, tau):
    return np.exp(-np.arange(n) / (tau * SR))


# ---------------- instrumentos ----------------
def kick(v=1.0):
    n = ns(0.42)
    t = np.arange(n) / SR
    f = 46 + 110 * np.exp(-t / 0.035)
    body = np.sin(2 * np.pi * np.cumsum(f) / SR) * expd(n, 0.16)
    click = hp(noise(n), 2500) * expd(n, 0.004) * 0.3
    return np.tanh(1.6 * (body + click)) * v


def hat(v=1.0, open_=False):
    n = ns(0.22 if open_ else 0.045)
    x = hp(noise(n), 7000, 4) * expd(n, 0.07 if open_ else 0.012)
    return x * v


def clap(v=1.0):
    n = ns(0.25)
    x = bp(noise(n), 900, 2600)
    e = np.zeros(n)
    for off in (0, 0.011, 0.022):
        i = ns(off)
        e[i:] += expd(n - i, 0.008 if off < 0.02 else 0.09)
    return x * e * v * 0.6


def tom(f0, v=1.0):
    n = ns(0.35)
    t = np.arange(n) / SR
    f = f0 * (1 + 0.6 * np.exp(-t / 0.05))
    return np.sin(2 * np.pi * np.cumsum(f) / SR) * expd(n, 0.14) * v


def bass(note, dur, v=1.0, cut_peak=900, drive=1.0):
    n = ns(dur)
    f = hz(note)
    x = saw(f, n) * 0.7 + saw(f * 1.005, n) * 0.3 + sine(f / 2, n) * 0.5
    cut = 140 + cut_peak * expd(n, 0.06)
    y = sweep_lp(x, cut)
    if drive > 1:
        y = np.tanh(drive * y) / np.tanh(drive)
    return y * env(n, 0.003, 0.05, 0.8, 0.03) * v


def pad(notes, dur, v=1.0, cut0=350, cut1=1600, attack=1.6):
    n = ns(dur)
    x = np.zeros(n)
    for nt in notes:
        f = hz(nt)
        for det in (-0.006, 0.0, 0.0071):
            x += saw(f * (1 + det), n, drift=0.0015)
    x /= len(notes) * 3
    cut = np.linspace(cut0, cut1, n) * (1 + 0.15 * np.sin(2 * np.pi * 0.2 * np.arange(n) / SR))
    return sweep_lp(x, cut) * env(n, attack, 0.5, 0.9, min(1.2, dur / 2)) * v


def horn(note, dur, v=1.0, bright=2400):
    """Metal sintético: sierras con ataque lento y vibrato que entra tarde (aire de banda de cine)."""
    n = ns(dur)
    t = np.arange(n) / SR
    f = hz(note) * (1 + 0.006 * np.sin(2 * np.pi * 5.2 * t) * np.clip((t - 0.35) / 0.4, 0, 1))
    x = saw(f, n) * 0.6 + saw(f * 1.004, n) * 0.4 + square(f / 2, n) * 0.15
    cut = 500 + bright * np.clip(t / 0.25, 0, 1) * (0.75 + 0.25 * np.exp(-t / 0.8))
    return sweep_lp(x, cut) * env(n, 0.09, 0.3, 0.85, min(0.5, dur / 3)) * v


def bell(note, dur=1.6, v=1.0):
    n = ns(dur)
    f = hz(note)
    x = sine(f, n) + 0.4 * sine(f * 2.76, n) * expd(n, 0.25) + 0.2 * sine(f * 5.4, n) * expd(n, 0.08)
    return x * expd(n, 0.6) * v


def riser(dur, v=1.0):
    n = ns(dur)
    x = noise(n)
    cut = np.geomspace(300, 9000, n)
    y = sweep_lp(hp(x, 200), cut)
    return y * np.linspace(0, 1, n) ** 2 * v


def stab(notes, dur=0.25, v=1.0):
    n = ns(dur)
    x = sum(saw(hz(nt), n) for nt in notes) / len(notes)
    return np.tanh(2.5 * sweep_lp(x, 300 + 3500 * expd(n, 0.05))) * expd(n, 0.09) * v


_MOOG_CACHE = {}


def ladder(x, cut, k=0.6):
    """Filtro escalera de 4 polos con saturación (estilo Moog): cut es un array en Hz, k la resonancia."""
    g = 1 - np.exp(-2 * np.pi * np.clip(cut, 30, SR / 3) / SR)
    y1 = y2 = y3 = y4 = 0.0
    out = np.empty_like(x)
    th = np.tanh
    for i in range(len(x)):
        u = th(x[i] - 4 * k * y4)
        gi = g[i]
        y1 += gi * (u - th(y1))
        y2 += gi * (th(y1) - th(y2))
        y3 += gi * (th(y2) - th(y3))
        y4 += gi * (th(y3) - y4)
        out[i] = y4
    return out


def moog(f, dur, v=1.0, cut0=120, cut_peak=900, decay=0.09, res=0.6):
    """Bajo de ostinato tipo Moog: tres sierras desafinadas + sub, filtro escalera con golpe de
    envolvente. Se cachea por nota porque el ostinato repite las mismas una y otra vez."""
    key = (round(f, 2), round(dur, 4), int(cut0), int(cut_peak), decay, res)
    if key not in _MOOG_CACHE:
        n = ns(dur)
        x = (saw(f, n) + saw(f * 1.004, n) * 0.8 + saw(f * 0.996, n) * 0.8) / 2.6 + square(f / 2, n) * 0.5
        cut = cut0 + cut_peak * expd(n, decay)
        y = ladder(x * 1.6, cut, res) * 1.8
        y = lp(y, 2800)
        _MOOG_CACHE[key] = y * env(n, 0.002, 0.04, 0.85, 0.02)
    return _MOOG_CACHE[key] * v


def ostinato(m, root, tb, step, pattern, gain, cut0, cut_peak, accent=(0, 8), pan=0.0, res=0.6):
    """Pone un compás de ostinato en semicorcheas. pattern: semitonos sobre la raíz (None = silencio)."""
    f0 = hz(root)
    for i, semi in enumerate(pattern):
        if semi is None:
            continue
        acc = 1.0 if i in accent else 0.78
        cp = cut_peak * (1.5 if i in accent else 1.0)
        m.put(moog(f0 * 2 ** (semi / 12), step * 0.92, cut0=cut0, cut_peak=cp, res=res), tb + i * step, gain * acc, pan=pan)


# ---------------- mezcla ----------------
class Mix:
    def __init__(self, seconds):
        self.n = ns(seconds)
        self.buses = {k: np.zeros((2, self.n)) for k in ('dry', 'verb', 'delay')}

    def put(self, x, at, gain=1.0, pan=0.0, verb=0.0, delay=0.0):
        i = ns(at)
        if i >= self.n:
            return
        x = x[:self.n - i] * gain
        l, r = np.cos((pan + 1) * np.pi / 4), np.sin((pan + 1) * np.pi / 4)
        for bus, amt in (('dry', 1.0), ('verb', verb), ('delay', delay)):
            if amt:
                self.buses[bus][0, i:i + len(x)] += x * l * amt
                self.buses[bus][1, i:i + len(x)] += x * r * amt

    def render(self, beat):
        out = self.buses['dry'].copy()
        # reverb: ruido con caída exponencial, distinto en cada lado (ancho)
        ir_n = ns(3.2)
        for ch in range(2):
            ir = noise(ir_n) * expd(ir_n, 0.75)
            ir = lp(ir, 5200)
            ir /= np.sqrt(np.sum(ir ** 2))
            out[ch] += fftconvolve(self.buses['verb'][ch], ir)[:self.n] * 0.9
        # delay de corchea con puntillo, rebotando de un lado al otro
        d = ns(beat * 0.75)
        dl = self.buses['delay']
        acc = np.zeros_like(dl)
        src = dl.copy()
        for k in range(1, 7):
            src = np.roll(src, d, axis=1)
            src[:, :d] = 0
            src *= 0.55
            acc[k % 2] += lp(src[0] + src[1], 3500) * 0.5
        out += acc
        out = hp(out, 28)
        peak = np.max(np.abs(out))
        out = np.tanh(out / peak * 1.25) / np.tanh(1.25) * 0.89
        return out


def write_wav(path, stereo):
    data = (np.clip(stereo.T, -1, 1) * 32767).astype('<i2')
    with wave.open(path, 'wb') as w:
        w.setnchannels(2)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(data.tobytes())


# ---------------- temas ----------------
def camino():
    bpm = 118
    beat = 60 / bpm
    bar = 4 * beat
    bars = 32
    L = bars * bar
    m = Mix(2 * L)
    prog = [['D3', 'F3', 'A3'], ['Bb2', 'D3', 'F3'], ['G2', 'Bb2', 'D3'], ['A2', 'C#3', 'E3']]
    roots = ['D2', 'Bb1', 'G1', 'A1']
    wonder = [['Bb2', 'D3', 'F3', 'A3'], ['C3', 'E3', 'G3'], ['D3', 'F3', 'A3'], ['A2', 'D3', 'E3']]
    motif = [('D4', 0, 2), ('A4', 2, 2), ('G4', 4, 1), ('F4', 5, 1), ('E4', 6, 2),
             ('F4', 8, 1), ('G4', 9, 1), ('A4', 10, 1), ('C5', 11, 1), ('D5', 12, 4)]
    answer = [('F4', 0, 2), ('Bb4', 2, 2), ('C5', 4, 2), ('E5', 6, 2),
              ('F5', 8, 2), ('E5', 10, 1), ('D5', 11, 1), ('C#5', 12, 4)]
    arp = ['D5', 'A5', 'F5', 'E5', 'D5', 'A4', 'C5', 'E5']

    for lap in range(2):
        t0 = lap * L
        for b in range(bars):
            tb = t0 + b * bar
            ch = b % 4
            section = 'atmos' if b < 8 else 'grooveA' if b < 16 else 'grooveB' if b < 24 else 'break'
            # colchón y drone
            if section == 'break':
                m.put(pad(wonder[ch], bar * 1.05, cut0=600, cut1=2600, attack=1.0), tb, 0.55, verb=0.6)
            else:
                m.put(pad(prog[ch], bar * 1.05, cut0=250 if section == 'atmos' else 400,
                          cut1=1200 if section == 'atmos' else 1500), tb, 0.42 if section == 'atmos' else 0.3, verb=0.5)
            if section in ('atmos', 'break'):
                m.put(sine(hz(roots[ch]) / 2, ns(bar)) * env(ns(bar), 0.5, 0.1, 1, 0.5), tb, 0.35)
            # campanitas lejanas (atmósfera)
            if section in ('atmos', 'break', 'grooveB'):
                for k in range(0, 8, 2 if section != 'atmos' else 3):
                    m.put(bell(arp[(b * 3 + k) % 8]), tb + k * beat / 2, 0.08, pan=0.6 * np.sin(b + k), verb=0.7, delay=0.6)
            # batería
            if section == 'atmos':
                m.put(kick(0.7), tb, 0.6, verb=0.25)                      # latido
                if b % 2 == 1:
                    m.put(kick(0.5), tb + beat * 0.75, 0.45, verb=0.25)
            if section in ('grooveA', 'grooveB'):
                for q in range(4):
                    m.put(kick(), tb + q * beat, 0.85)
                    m.put(hat(0.5), tb + q * beat + beat / 2, 0.5, pan=0.25)
                    if section == 'grooveB':
                        for s in (1, 3):
                            m.put(hat(0.22), tb + q * beat + s * beat / 4, 0.4, pan=-0.3)
                for q in (1, 3):
                    m.put(clap(), tb + q * beat, 0.5, verb=0.35)
            # ostinato tipo Moog (graves): entra filtrado en la atmósfera y se abre con el groove
            if b >= 4:
                if section == 'atmos':
                    o = (b - 4) / 4
                    ostinato(m, roots[ch], tb, beat / 4, OST_CAMINO, 0.5, 90 + 60 * o, 250 + 450 * o, res=0.7)
                elif section == 'break':
                    ostinato(m, roots[ch], tb, beat / 4, OST_CAMINO_BREAK, 0.5, 100, 380, res=0.75)
                else:
                    ostinato(m, roots[ch], tb, beat / 4, OST_CAMINO, 0.62, 140,
                             900 if section == 'grooveA' else 1400, res=0.6)
            # metal de "asombro"
            if section == 'grooveB' and ch == 0:
                for nt, st, du in motif:
                    m.put(horn(nt, du * beat * 0.98), tb + st * beat, 0.32, pan=-0.1, verb=0.45, delay=0.15)
            if section == 'break' and b in (24, 28):
                for nt, st, du in answer:
                    m.put(horn(nt, du * beat * 0.98, bright=1800 if b == 24 else 2800), tb + st * beat, 0.3, pan=0.1, verb=0.6, delay=0.2)
            if b == 30:
                m.put(riser(2 * bar), tb, 0.25, verb=0.3)
            if b == 6:
                m.put(riser(2 * bar), tb, 0.2, verb=0.3)
    out = m.render(beat)
    return out[:, ns(L):ns(2 * L)]


def ente():
    bpm = 136
    beat = 60 / bpm
    bar = 4 * beat
    bars = 16
    L = bars * bar
    m = Mix(2 * L)
    roots = ['D2', 'Eb2', 'D2', 'C#2']
    pads = [['D3', 'F3', 'A3'], ['Eb3', 'G3', 'Bb3'], ['D3', 'F3', 'A3'], ['C#3', 'E3', 'G3']]
    motif = [('D5', 0, 1.5), ('A4', 1.5, 1.5), ('Bb4', 3, 1)]
    for lap in range(2):
        t0 = lap * L
        for b in range(bars):
            tb = t0 + b * bar
            ch = b % 4
            m.put(pad(pads[ch], bar * 1.02, cut0=300, cut1=900, attack=0.4), tb, 0.25, verb=0.4)
            for q in range(4):
                m.put(kick(1.0), tb + q * beat, 0.95)
                m.put(hat(0.6, open_=True), tb + q * beat + beat / 2, 0.35, pan=0.3)
                for s in range(4):
                    m.put(hat(0.25 + 0.15 * (s == 2)), tb + q * beat + s * beat / 4, 0.35, pan=-0.35)
            ostinato(m, roots[ch], tb, beat / 4, OST_ENTE, 0.62, 160, 1700 if b % 2 else 1200,
                     accent=(0, 6, 12), res=0.68)
            for q in (1, 3):
                m.put(clap(1.0), tb + q * beat, 0.55, verb=0.3)
            # alarma: segunda menor que pica
            m.put(stab(['D4', 'Eb4']), tb + 2.5 * beat, 0.22, pan=0.4, verb=0.3, delay=0.35)
            if b % 4 == 0:
                for nt, st, du in motif:
                    m.put(horn(nt, du * beat * 0.95, bright=3000), tb + st * beat, 0.3, verb=0.35, delay=0.2)
            if b % 8 == 7:  # redoble de toms
                for k, f in enumerate([220, 196, 165, 147, 130, 110, 98, 82]):
                    m.put(tom(f), tb + 2 * beat + k * beat / 4, 0.5, pan=0.6 - 0.15 * k, verb=0.3)
            if b == 15:
                m.put(riser(bar), tb, 0.2)
    out = m.render(beat)
    return out[:, ns(L):ns(2 * L)]


if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    for name, fn in (('camino', camino), ('ente', ente)):
        x = fn()
        path = os.path.join(OUT, f'{name}.wav')
        write_wav(path, x)
        print(path, f'{x.shape[1] / SR:.1f} s')
