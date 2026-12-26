"""Temas propios para Tunuyán y los Caps. 4 a 7 (pedido de Cris: más música, una para cada capítulo).

Todo ORIGINAL, compuesto para el juego. Regla de Cris: que no suene japonesa ni étnica; por eso solo hay cuerdas,
piano, órgano, coro, metales, guitarra eléctrica limpia y sintetizadores, y ningún ritmo folclórico.

    pip install numpy scipy
    python3 tools/music/capitulos.py            # los nueve, a music/*.wav
    python3 tools/music/capitulos.py espe horda # solo esos

Los une lo que ya sonaba en el juego: el motivo de TOMERO sale de `camino` y el de JOSEFA, de `miedo`.
  espe         Cap. 4  72 (3/4)  canción de cuna; el motivo de Josefa, pero el tritono por fin resuelve
  ascensor     Cap. 4  96        la pelea con el monstruo del ascensor: pesada, cables y hierro
  tunuyan      Tunuyán 80        el campo a caballo: guitarra limpia y cuerdas, el motivo de Tomero abierto
  gambarte     Cap. 5  76        el campamento: cansancio y algo de calor, piano y un pulso de sintetizador
  hospital     Cap. 5  54        sin ritmo: zumbido de tubo, un respirador, cuerdas que se rozan
  basilica     Cap. 6  60        susurros, un mantra grave y un coro barroco oscuro con cuerdas (pedido de Cris)
  horda        Cap. 6  138       resistir en la iglesia: el mismo lamento, ahora a los golpes
  encuentro    Cap. 7  88        los dos motivos, primero cada uno solo y después juntos
  mecatronico  Cap. 7  126 (5/4) la pelea con el mecatrónico: máquina, compás de cinco
"""
import os
import sys
import wave

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import miedo as base  # noqa: E402
from miedo import (SR, RNG, OUT, hz, lp, hp, bp, env, drone, tape_piano, metal, scrape, thump, kick, clank, snare, hat,  # noqa: E402
                   dist_bass, riser, fftconvolve)

TOMERO = [('D4', 2), ('A4', 2), ('G4', 1), ('F4', 1), ('E4', 2), ('F4', 1), ('G4', 1), ('A4', 1), ('C5', 1), ('D5', 4)]
RESPUESTA = [('F4', 2), ('Bb4', 2), ('C5', 2), ('E5', 2), ('F5', 2), ('E5', 1), ('D5', 1), ('C#5', 4)]
JOSEFA = [('D5', 1), ('A4', 1), ('F5', 1.5), ('E5', .5), ('G#4', 4)]
JOSEFA_RESUELVE = [('D5', 1), ('A4', 1), ('F5', 1.5), ('E5', .5), ('G#4', 1), ('A4', 3)]


# ---------- osciladores: una vuelta de onda guardada, limitada en banda ----------
_ondas = {}


def onda(f, caida=1.0, tope=15000, cual=None):
    """Una vuelta de la suma de armónicos 1/k^caida (o los pares {armónico: volumen} de `cual`)."""
    kmax = max(1, int(tope / f))
    clave = (caida, min(kmax, 60), tuple(cual.items()) if cual else None)
    if clave not in _ondas:
        ph = np.arange(4097) * 2 * np.pi / 4096
        arm = cual or {k: 1 / k ** caida for k in range(1, 61)}
        _ondas[clave] = sum(a * np.sin(k * ph + (k * k * .7 if not cual else 0)) for k, a in arm.items() if k <= max(1, min(kmax, 60)))
    return _ondas[clave]


def lee(tabla, frec, n):
    ph = (np.cumsum(np.broadcast_to(frec, (n,))) / SR + RNG.random()) % 1.0 * 4096
    i = ph.astype(np.int64)
    return tabla[i] + (tabla[i + 1] - tabla[i]) * (ph - i)


def curva(n, a, r):
    """Entra y sale redondo (coseno), no en línea recta."""
    return np.sin(env(n, a, r) * np.pi / 2) ** 2


class Mezcla(base.Mix):
    def put(self, sig, t0, pan=0.0, gain=1.0):
        super().put(sig, max(0.0, t0), pan, gain)

    def grupo(self, voces, t0, vol=1.0, ancho=.7, centro=0.0):
        """Cada voz de un grupo en su lugar del estéreo."""
        for i, v in enumerate(voces):
            self.put(v, t0, float(np.clip(centro + ancho * (2 * i / max(1, len(voces) - 1) - 1), -1, 1)), vol)

    def linea(self, notas, t0, negra, toca, humano=.012):
        """Una melodía: toca(frecuencia, segundos, t, cuál)."""
        t = t0
        for i, (nt, d) in enumerate(notas):
            if nt:
                toca(hz(nt), d * negra, max(0, t + RNG.normal(0, humano)), i)
            t += d * negra
        return t

    def cierra(self, nombre, wet=.4, rt=3.0, brillo=5200, rms=.11):
        """Sala, lazo sin corte, volumen parejo entre temas y un tope suave para los picos."""
        n = int(rt * 1.2 * SR)
        tt = np.arange(n) / SR
        sal = []
        for x, pre in ((self.L, .022), (self.R, .029)):
            ir = lp(RNG.standard_normal(n) * np.exp(-tt * 6.9 / rt), brillo)
            ir[:int(pre * SR)] = 0
            ir /= np.sqrt(np.sum(ir ** 2))
            cola = hp(fftconvolve(x, ir)[:len(x)], 130) # la sala no embarra los graves
            y = x + wet * cola
            o = y[:self.N].copy()
            o[:self.T] += y[self.N:self.N + self.T]
            sal.append(o)
        s = np.stack(sal, 1)
        s -= s.mean(0)
        s *= rms / np.sqrt(np.mean(s ** 2))
        a = np.abs(s)
        s = np.where(a > .6, np.sign(s) * (.6 + .32 * np.tanh((a - .6) / .32)), s)
        os.makedirs(OUT, exist_ok=True)
        with wave.open(os.path.join(OUT, nombre + '.wav'), 'wb') as w:
            w.setnchannels(2)
            w.setsampwidth(2)
            w.setframerate(SR)
            w.writeframes((s * 32767).astype('<i2').tobytes())
        print('music/%s.wav  %.1f s' % (nombre, self.N / SR), flush=True)


# ---------- instrumentos ----------
def cuerdas(f, dur, a=.5, r=.9, brillo=2600, voces=5, vib=.0035, caida=1.05):
    """Grupo de cuerdas: cada músico afina y vibra un poco distinto, y el vibrato llega tarde."""
    n = int((dur + r) * SR)
    t = np.arange(n) / SR
    e = curva(n, a, r)
    sal = []
    for _ in range(voces):
        v = vib * np.clip((t - .25) / .6, 0, 1) * np.sin(2 * np.pi * RNG.uniform(4.6, 5.9) * t + RNG.uniform(0, 6.28))
        paseo = .0012 * np.sin(2 * np.pi * RNG.uniform(.1, .4) * t + RNG.uniform(0, 6.28))
        s = lee(onda(f, caida), f * (1 + RNG.normal(0, .0022) + v + paseo), n)
        s = lp(s, brillo) + .25 * bp(s, 380, 900)
        s += bp(RNG.standard_normal(n), 1800, 5000) * .012 # el arco
        sal.append(s * e / voces * .3)
    return sal


def susurro(silabas, vol=1.0):
    """Alguien reza en voz baja: aire que pasa por la boca, sílaba por sílaba, sin que se entienda qué dice."""
    bocas = ((700, 1250, 2600), (450, 1900, 2700), (320, 2250, 3000), (480, 950, 2500), (350, 800, 2400))
    k = RNG.uniform(.92, 1.12)
    partes = []
    for i in range(silabas):
        d = RNG.uniform(.11, .2) * (1.7 if i == silabas - 1 else 1)
        n = int(d * SR)
        r = RNG.standard_normal(n + 400)
        b = bocas[RNG.integers(5)]
        v = sum(g * bp(r, c * k * .88, c * k * 1.12) for c, g in zip(b, (.7, 1.0, .6)))[400:] * curva(n, d * .35, d * .5)
        tipo = RNG.random()
        if tipo < .6: # s, sh, f / t, k
            m = int((.085 if tipo < .4 else .022) * SR)
            c = bp(RNG.standard_normal(m), *((4600, 9500) if tipo < .2 else (2300, 5600))) * curva(m, .02 if tipo < .4 else .002, .03 if tipo < .4 else .015)
            partes.append(c * .8)
        partes.append(v)
        if RNG.random() < .16:
            partes.append(np.zeros(int(RNG.uniform(.08, .3) * SR)))
    s = np.concatenate(partes)
    return s * vol * .2


def picado(f, dur=.16, vol=1.0, brillo=2200):
    """Cuerdas graves cortas, golpeando el arco."""
    n = int((dur + .16) * SR)
    t = np.arange(n) / SR
    s = sum(lee(onda(f, 1.0), f * (1 + d), n) for d in (-.004, .001, .005)) / 3
    s = lp(s, brillo) + bp(RNG.standard_normal(n), 900, 3500) * np.exp(-t * 60) * .3
    return s * env(n, .006, .14) * np.exp(-t * 5) * vol * .4


FORMANTES = {'a': ((640, 1.0, 130), (1080, .55, 160), (2600, .16, 300)), 'o': ((420, 1.0, 110), (780, .45, 130), (2500, .07, 280)),
             'u': ((320, 1.0, 100), (640, .2, 120), (2300, .03, 260))}


def coro(f, dur, vocal='o', a=.8, r=1.2, voces=6):
    n = int((dur + r) * SR)
    t = np.arange(n) / SR
    e = curva(n, a, r)
    sal = []
    for _ in range(voces):
        v = .005 * np.clip((t - .4) / .8, 0, 1) * np.sin(2 * np.pi * RNG.uniform(4.4, 5.8) * t + RNG.uniform(0, 6.28))
        tiembla = lp(RNG.standard_normal(n), 3) # lo que tiene de humano
        tiembla *= .002 / (np.std(tiembla) + 1e-9)
        s = lee(onda(f, .9, 8000), f * (1 + RNG.normal(0, .003) + v + tiembla), n) + RNG.standard_normal(n) * .05
        k = RNG.uniform(.95, 1.06)
        s = sum(g * bp(s, c * k - w, c * k + w) for c, g, w in FORMANTES[vocal]) + .12 * lp(s, 300)
        sal.append(s * e / voces * .75)
    return sal


def organo(f, dur, lleno=.5, r=.35):
    """Tubos: principal y octavas; `lleno` suma los registros de arriba. Con el soplido del ataque."""
    n = int((dur + r) * SR)
    t = np.arange(n) / SR
    sal = []
    for d in (-.0011, .0011):
        s = lee(onda(f, cual={1: 1.0, 2: .55, 3: .2, 4: .3}), f * (1 + d), n)
        s += lleno * lee(onda(f, cual={3: .25, 4: .35, 6: .3, 8: .25, 12: .12, 16: .08}), f * (1 - d * 1.4), n)
        s += bp(RNG.standard_normal(n), min(f * 2, 6000), min(f * 4, 9000)) * np.exp(-t * 28) * .12
        sal.append(s * env(n, .05, r) * .11)
    return sal


def trompa(f, dur, brillo=1300, a=.12, r=.45):
    """Metales graves: el brillo sube con el soplo."""
    n = int((dur + r) * SR)
    t = np.arange(n) / SR
    e = curva(n, a, r)
    sal = []
    for _ in range(3):
        s = lee(onda(f, .85), f * (1 + RNG.normal(0, .0018) + .003 * np.clip((t - .5) / .8, 0, 1) * np.sin(2 * np.pi * RNG.uniform(4.6, 5.4) * t)), n)
        s = (1 - e) * lp(s, 420) + e * lp(s, brillo)
        sal.append(s * e * .13)
    return sal


def fieltro(f, vol=1.0):
    """Piano con la sordina de fieltro: el mismo del edificio, más sano y más cerca."""
    n = int(4.2 * SR)
    t = np.arange(n) / SR
    s = np.zeros(n)
    for k, a in ((1, 1.0), (2, .42 * vol ** .5), (3, .2 * vol), (4, .09 * vol), (5, .04 * vol)):
        fk = f * k * (1 + .0003 * k * k)
        if fk < 9000:
            cae = (.55 + .42 * k) * (f / 262) ** .45
            s += a * (np.sin(2 * np.pi * fk * t) + .7 * np.sin(2 * np.pi * fk * 1.0009 * t)) * (.75 * np.exp(-t * cae * 1.6) + .25 * np.exp(-t * cae * .45))
    m = int(.05 * SR)
    s[:m] += lp(RNG.standard_normal(m), 900) * np.exp(-t[:m] * 90) * .5 # el macillo
    return s * np.minimum(1, t / .006) * env(n, .001, .5) * vol * .17


def cajita(f, vol=1.0):
    n = int(2.6 * SR)
    t = np.arange(n) / SR
    s = np.sin(2 * np.pi * f * t) * np.exp(-t * 2.4) + .3 * np.sin(2 * np.pi * f * 3.93 * t) * np.exp(-t * 9) + .1 * np.sin(2 * np.pi * f * 9.2 * t) * np.exp(-t * 26)
    return s * np.minimum(1, t / .002) * vol * .09


def guitarra(f, vol=1.0, dur=3.2):
    """Guitarra eléctrica limpia con trémolo de equipo."""
    n = int(dur * SR)
    t = np.arange(n) / SR
    s = np.zeros(n)
    for k in range(1, 13):
        if f * k < 5000:
            s += abs(np.sin(np.pi * k * .19)) / k * np.sin(2 * np.pi * f * k * (1 + .00012 * k * k) * t) * np.exp(-t * (.9 + .38 * k))
    s = lp(np.tanh(s * 1.3), 2600)
    return s * np.minimum(1, t / .002) * (1 - .28 * (.5 + .5 * np.sin(2 * np.pi * 4.4 * t))) * env(n, .001, .4) * vol * .3


def pulso(f, dur, abre=600, vol=1.0):
    """Bajo de sintetizador redondo: el filtro se cierra solo."""
    n = int((dur + .05) * SR)
    t = np.arange(n) / SR
    s = lee(onda(f), f, n) + lee(onda(f), f * 1.004, n)
    e = np.exp(-t * 7)
    s = e * lp(s, abre) + (1 - e) * lp(s, abre * .35)
    return s * env(n, .006, .05) * vol * .16


def bombo(vol=1.0):
    """Bombo de orquesta: grande, sin chasquido."""
    n = int(2.2 * SR)
    t = np.arange(n) / SR
    s = np.sin(2 * np.pi * np.cumsum(44 + 38 * np.exp(-t * 16)) / SR) * np.exp(-t * 2.8)
    s += lp(RNG.standard_normal(n), 260) * np.exp(-t * 15) * 1.2
    return s * vol * .5


def tacho(f, vol=1.0):
    """Tom grave de batería."""
    n = int(.6 * SR)
    t = np.arange(n) / SR
    s = np.sin(2 * np.pi * np.cumsum(f * (1 + .5 * np.exp(-t * 26))) / SR) * np.exp(-t * 7.5) + bp(RNG.standard_normal(n), 400, 2600) * np.exp(-t * 45) * .4
    return np.tanh(s * 1.4) * vol * .4


def fm(f, dur, razon=1.41, indice=6.0, vol=1.0, cae=5.0):
    """Metal de máquina: modulación de frecuencia que no forma acorde."""
    n = int(dur * SR)
    t = np.arange(n) / SR
    m = np.sin(2 * np.pi * f * razon * t) * indice * np.exp(-t * cae)
    return lp(np.sin(2 * np.pi * f * t + m), 6500) * np.exp(-t * cae * .5) * env(n, .002, .04) * vol * .2


def acorde(m, notas, t0, dur, inst, vol, **k):
    for i, nt in enumerate(notas):
        m.grupo(inst(hz(nt), dur, **k), t0, vol, .8, 0)


# ======================= Cap. 4 =======================
def espe():
    q = 60 / 72
    c = 3 * q
    m = Mezcla(28 * c, 7)
    A = [['F2', 'C3', 'A3'], ['E2', 'C3', 'G3'], ['D2', 'A2', 'F3'], ['Bb1', 'F2', 'D3'], ['F2', 'C3', 'A3'], ['G2', 'D3', 'Bb3'], ['C2', 'G2', 'F3'], ['C2', 'G2', 'E3']]
    B = [['D2', 'A2', 'F3'], ['A1', 'E2', 'C3'], ['Bb1', 'F2', 'D3'], ['F2', 'C3', 'A3'], ['G2', 'D3', 'Bb3'], ['A1', 'E2', 'C#3'], ['D2', 'A2', 'F3'], ['C2', 'G2', 'E3']]
    COLA = [['Bb1', 'F2', 'D3'], ['Bb1', 'F2', 'Db3'], ['F2', 'C3', 'A3'], ['C2', 'G2', 'D3']]
    melA = [('A4', 2), ('C5', 1), ('G4', 3), ('F4', 1), ('A4', 1), ('D5', 1), ('D5', 2), ('C5', 1), ('A4', 2), ('C5', 1), ('D5', 2), ('Bb4', 1), ('C5', 2), ('F4', 1), ('G4', 3)]
    melB = [('D5', 1), ('A4', 1), ('F5', 1), ('E5', 3), ('D5', 1), ('C5', 1), ('Bb4', 1), ('A4', 3), ('Bb4', 1), ('D5', 1), ('G5', 1), ('E5', 2), ('C#5', 1), ('D5', 3), ('E5', 1), ('C5', 2)]
    for b, ac in enumerate(A + B + A + COLA):
        t = b * c
        for k, nt in enumerate(ac):
            m.put(fieltro(hz(nt), .62 if k == 0 else .45), t + k * q + RNG.normal(0, .012), -.25 + .12 * k)
        if b >= 8:
            acorde(m, [ac[1], ac[2]], t, c, cuerdas, .5 if b < 24 else .38, a=.9, r=1.4, brillo=1500)
        if 8 <= b < 24:
            m.grupo(cuerdas(hz(ac[0]), c, a=.7, r=1.2, brillo=900), t, .55, .3)
    piano = lambda v, p=.1: lambda f, d, t, i: m.put(fieltro(f, v), t, p)
    m.linea(melA, 0, q, piano(.85))
    m.linea(melB, 8 * c, q, piano(.95))
    m.linea(melB, 8 * c, q, lambda f, d, t, i: m.grupo(cuerdas(f, d, a=.3, r=.7, brillo=2200), t, .42, .5, .25))
    m.linea(melA, 16 * c, q, piano(.7))
    m.linea(melA, 16 * c, q, lambda f, d, t, i: m.put(cajita(f * 2, .8), t, .4))
    m.linea([('D5', 1), ('F5', 2), ('Db5', 1), ('F5', 2), ('C5', 3), ('D5', 1), ('G4', 2)], 24 * c, q, lambda f, d, t, i: m.put(cajita(f * 2, .75), t, .35))
    m.cierra('espe', wet=.5, rt=3.4, rms=.085)


def ascensor():
    q = 60 / 96
    c = 4 * q
    m = Mezcla(24 * c, 5)
    graves = ['D1', 'D1', 'Eb1', 'D1', 'F1', 'E1', 'Eb1', 'D1']
    alto = [['D3', 'Ab3'], ['D3', 'A3'], ['Eb3', 'A3'], ['D3', 'Ab3'], ['F3', 'B3'], ['E3', 'Bb3'], ['Eb3', 'A3'], ['D3', 'Ab3']]
    for b in range(24):
        t, p = b * c, b // 8
        g = hz(graves[b % 8])
        m.grupo(trompa(g * 2, q * 1.6, 700 + 350 * p, a=.05), t, 1.5, .35)
        m.grupo(trompa(g * 2, q * .7, 700 + 350 * p, a=.04), t + 2.5 * q, 1.2, .35)
        for k in (0, 1.5, 2.5, 3) if p else (0, 2.5):
            m.put(dist_bass(g * 2, q * .42, .8), t + k * q)
        m.put(bombo(1.1), t)
        m.put(bombo(.7), t + 2.5 * q)
        if p:
            m.put(snare(.9), t + 2 * q, .05)
            m.put(clank(.75), t + 2 * q, -.35)
            for k in range(8):
                m.put(picado(g * 4 * (2 ** (1 / 12) if k in (3, 6) else 1), .12, .9 if k % 2 == 0 else .6), t + k * q / 2, .3)
        m.put(tacho(82, .7), t + 3.5 * q, -.3)
        m.put(tacho(65, .8), t + 3.75 * q, .3)
        if p == 2:
            acorde(m, alto[b % 8], t, c * .9, coro, .5, vocal='o', a=.15, r=.5)
            for k in range(16):
                m.put(hat(.5 if k % 4 else .8), t + k * q / 4, -.3)
        elif p == 1:
            acorde(m, alto[b % 8], t, c * .9, cuerdas, .6, a=.1, r=.4, brillo=3200)
        # los cables: un hierro grave que se queja, corrido del pulso
        if b % 2 == 1:
            m.put(scrape(2.2, 210, 130 + 20 * (b % 5), 2.0), t + 1.5 * q, .7 if b % 4 == 1 else -.7)
        if b % 4 == 0:
            m.put(metal(61, 2.0, 5), t, -.4)
            m.put(metal(97, 1.0, 4), t + .04, .4)
    # el motivo de Josefa en los metales, contra el monstruo
    m.linea(JOSEFA, 8 * c, q, lambda f, d, t, i: m.grupo(trompa(f / 2, d * .9, 1900, a=.05), t, .95, .4))
    m.linea(JOSEFA, 12 * c, q, lambda f, d, t, i: m.grupo(trompa(f / 2, d * .9, 1900, a=.05), t, .95, .4))
    m.linea(JOSEFA + JOSEFA_RESUELVE, 16 * c, q, lambda f, d, t, i: m.grupo(trompa(f / 2, d * .9, 2400, a=.05), t, 1.1, .5))
    m.put(riser(2 * c, .9), 6 * c)
    m.put(riser(2 * c, .9), 22 * c)
    m.cierra('ascensor', wet=.28, rt=2.4, rms=.15)


# ======================= Tunuyán =======================
def tunuyan():
    q = 60 / 80
    c = 4 * q
    m = Mezcla(32 * c, 7)
    pasos = {'Dm': ['D2', 'A2', 'E3', 'F3', 'A3', 'F3', 'E3', 'A2'], 'C': ['C2', 'G2', 'D3', 'E3', 'G3', 'E3', 'D3', 'G2'], 'Bb': ['Bb1', 'F2', 'C3', 'D3', 'F3', 'D3', 'C3', 'F2'],
             'F': ['F2', 'C3', 'G3', 'A3', 'C4', 'A3', 'G3', 'C3'], 'Gm': ['G2', 'D3', 'A3', 'Bb3', 'D4', 'Bb3', 'A3', 'D3'], 'A': ['A1', 'E2', 'B2', 'C#3', 'E3', 'C#3', 'B2', 'E2'],
             'Eb': ['Eb2', 'Bb2', 'F3', 'G3', 'Bb3', 'G3', 'F3', 'Bb2'], 'Am': ['A1', 'E2', 'B2', 'C3', 'E3', 'C3', 'B2', 'E2']}
    orden = ['Dm', 'Dm', 'Bb', 'C'] * 2 + ['Dm', 'C', 'Bb', 'Dm', 'Bb', 'C', 'F', 'A'] + ['Bb', 'C', 'Dm', 'F', 'Gm', 'Bb', 'C', 'A'] + ['Dm', 'Am', 'Bb', 'F', 'Eb', 'Eb', 'Dm', 'Am']
    for b, n in enumerate(orden):
        t, ac = b * c, pasos[n]
        fuerza = .75 if b < 8 else 1.0 if b < 24 else .7
        for k, nt in enumerate(ac):
            if b < 4 and k in (3, 6) or b >= 28 and k % 2:
                continue
            m.put(guitarra(hz(nt) * 2, fuerza * (.9 if k in (0, 4) else .62) * RNG.uniform(.9, 1.08)), t + k * q / 2 + RNG.normal(0, .009), -.3)
        if b >= 4:
            acorde(m, [ac[0], ac[1], ac[4]], t, c, cuerdas, .5 if b < 8 or b >= 24 else .72, a=1.1, r=1.6, brillo=1500 if b < 16 else 2300)
        if 16 <= b < 24:
            m.grupo(cuerdas(hz(ac[3]) * 4, c, a=1.0, r=1.6, brillo=3600), t, .3, .9)
            m.put(bombo(.45), t)
            m.put(bombo(.25), t + 2.5 * q)
    chelo = lambda v, o=1.0: lambda f, d, t, i: m.grupo(cuerdas(f * o, d, a=.22, r=.55, brillo=2100, voces=4), t, v, .3, .2)
    m.linea(TOMERO + RESPUESTA, 8 * c, q, chelo(.85, .5))
    alto = [('D5', 2), ('F5', 2), ('G5', 3), ('E5', 1), ('F5', 2), ('A5', 2), ('A5', 3), ('G5', 1), ('Bb5', 3), ('A5', 1), ('F5', 2), ('D5', 2), ('E5', 2), ('G5', 2), ('E5', 2), ('C#5', 2)]
    m.linea(alto, 16 * c, q, chelo(.62))
    m.linea(alto, 16 * c, q, lambda f, d, t, i: m.grupo(trompa(f / 2, d * .95, 1000, a=.18), t, .7, .4, -.2))
    m.linea([('D5', 1), ('A4', 1), ('F5', 2), ('E5', 4)], 24 * c, q, lambda f, d, t, i: m.put(fieltro(f, .7), t, .3)) # Josefa, lejos
    for b, nt in ((28, 'Bb4'), (29, 'G4'), (30, 'F4'), (31, 'E4')):
        m.put(fieltro(hz(nt), .6), b * c + q, .3)
    aire = lp(hp(RNG.standard_normal(m.N + m.T), 200), 1300) # viento de campo; la cola se funde sola en el lazo
    x = np.arange(len(aire)) / SR
    m.put(aire * env(len(aire), 7, 7) * (.5 + .5 * np.sin(2 * np.pi * x / 12)) * .012, 0)
    m.cierra('tunuyan', wet=.45, rt=3.8, rms=.095)


# ======================= Cap. 5 =======================
def gambarte():
    q = 60 / 76
    c = 4 * q
    m = Mezcla(28 * c, 6)
    ac = [['D2', 'A3', 'D4', 'F4'], ['Bb1', 'F3', 'D4', 'F4'], ['F2', 'A3', 'C4', 'F4'], ['C2', 'G3', 'C4', 'E4'], ['G1', 'G3', 'Bb3', 'D4'], ['D2', 'F3', 'A3', 'D4'], ['Bb1', 'F3', 'Bb3', 'D4'], ['A1', 'E3', 'A3', 'C#4']]
    for b in range(28):
        t, a, p = b * c, ac[b % 8], b // 8
        for k in range(8):
            fz = .85 if k in (0, 3, 6) else .5
            m.put(pulso(hz(a[0]) * (2 if k in (3, 6) else 1), q * .42, 380 + 220 * min(p, 2), fz * (.7 if p == 0 else 1)), t + k * q / 2)
        acorde(m, a[1:], t, c, cuerdas, .3 if b < 8 else .46, a=.9, r=1.3, brillo=1300 + 300 * min(p, 2))
        if b >= 4:
            for k, i in ((0, 1), (1.5, 2), (2.5, 3)):
                m.put(fieltro(hz(a[i]), .42), t + k * q + RNG.normal(0, .012), -.35)
        if 8 <= b < 24:
            m.put(thump(.75), t)
            m.put(thump(.45), t + 2.5 * q)
            m.put(lp(snare(.35), 1600), t + 2 * q, .15) # un parche tapado, lejos
            for k in range(8):
                m.put(hat(.22 if k % 2 else .32), t + k * q / 2 + (.02 if k % 2 else 0), .4)
    piano = lambda v: lambda f, d, t, i: m.put(fieltro(f, v), t, .15)
    mel1 = [('D5', 2), ('A4', 2), ('F4', 1), ('G4', 1), ('A4', 2), ('C5', 3), ('A4', 1), ('G4', 4), ('Bb4', 2), ('D5', 2), ('A4', 3), ('F4', 1), ('F4', 1), ('G4', 1), ('Bb4', 2), ('A4', 4)]
    m.linea(mel1, 8 * c, q, piano(.9))
    m.linea(mel1, 16 * c, q, lambda f, d, t, i: m.grupo(cuerdas(f, d, a=.25, r=.6, brillo=2500), t, .62, .5, .1))
    m.linea(mel1, 16 * c, q, piano(.6))
    m.linea([('D4', 2), ('A4', 2), ('G4', 1), ('F4', 1), ('E4', 2)], 2 * c, q, lambda f, d, t, i: m.grupo(trompa(f / 2, d, 600, a=.2), t, .6, .3, .3)) # Tomero
    m.linea([('D5', 2), ('A4', 2), ('F4', 4), ('C5', 2), ('A4', 2), ('G4', 4)], 24 * c, q, piano(.6))
    m.cierra('gambarte', wet=.38, rt=2.8, rms=.1)


def hospital():
    q = 60 / 54
    c = 4 * q
    m = Mezcla(20 * c, 8)
    total = m.N + m.T
    x = np.arange(total) / SR
    # el tubo que zumba, apenas desparejo
    zumba = sum(a * np.sin(2 * np.pi * f * x) for f, a in ((100, 1.0), (200, .5), (300, .22), (700, .05), (1100, .03)))
    falla = lp((RNG.random(total // 2205 + 1) > .06).astype(float).repeat(2205)[:total], 30)
    m.put(zumba * falla * env(total, 8, 8) * .011, 0, -.3)
    m.put(drone(hz('D2'), 20 * c + 8, .42), 0)
    m.put(drone(hz('Ab2'), 20 * c + 8, .28), 0, .3)
    # el respirador: sopla y vuelve, siempre igual, aunque no quede nadie
    for i in range(20):
        for t0, d, g, f1 in ((0, 1.5, 1.0, 900), (2.1, 1.9, .6, 600)):
            n = int(d * SR)
            m.put(bp(RNG.standard_normal(n), 180, f1) * curva(n, d * .4, d * .5) * g * .055, i * c + t0, .45)
    rozan = [(['A4', 'Bb4'], 0), (['D5', 'Eb5'], 3), (['G#4', 'A4', 'E5'], 6), (['F4', 'E5'], 9), (['Bb4', 'B4', 'F5'], 12), (['C#5', 'D5'], 15), (['A4', 'G#5'], 17)]
    for notas, b in rozan:
        for k, nt in enumerate(notas):
            m.grupo(cuerdas(hz(nt), 2.2 * c, a=3.5, r=4.0, brillo=2600, vib=.001, voces=4), b * c + k * 1.1, .26, .9)
    for b, nt, v in ((1, 'D5', .6), (1.25, 'A4', .5), (4.5, 'F5', .5), (4.75, 'G#4', .6), (8, 'D4', .7), (8.5, 'Eb4', .5), (11, 'F5', .5), (11.37, 'E5', .45), (11.5, 'G#4', .6), (14, 'A2', .8), (16, 'D5', .5), (16.25, 'A4', .45), (18, 'C#4', .6), (18.5, 'D4', .5)):
        m.put(tape_piano(hz(nt), v, .007), b * c, .15)
        m.put(tape_piano(hz(nt) * 1.004, v * .2, .007), b * c + .41, -.6)
    for b, f, p in ((2.4, 74, -.7), (7.3, 58, .6), (13.1, 83, -.5), (19, 66, .5)):
        m.put(lp(metal(f, 1.2, 7), 1500), b * c, p)
    for b, p in ((5.6, .8), (12.4, -.8)): # una camilla que rueda en otro pasillo
        n = int(3.5 * SR)
        r = lp(bp(RNG.standard_normal(n), 250, 1400) * (.5 + .5 * np.abs(np.sin(2 * np.pi * 3.7 * x[:n]))), 900)
        m.put(r * curva(n, 1.5, 1.6) * .05, b * c, p)
    m.cierra('hospital', wet=.6, rt=4.6, brillo=4200, rms=.085)


# ======================= Cap. 6 =======================
# El lamento de la basílica, a cuatro voces: el bajo baja de a medio tono de re a la, como en los lamentos barrocos
# ingleses que pidió Cris (a la manera de Purcell; las voces son nuestras). Ocho compases de cuatro.
BAJO = [('D3', 4), ('C#3', 4), ('C3', 4), ('B2', 4), ('Bb2', 4), ('A2', 4), ('G2', 2), ('A2', 2), ('D3', 4)]
TENOR = [('A3', 4), ('A3', 4), ('A3', 4), ('G3', 4), ('G3', 2), ('D4', 2), ('E3', 4), ('Bb3', 2), ('A3', 2), ('A3', 4)]
ALTO = [('F4', 4), ('F4', 1), ('E4', 1), ('G4', 2), ('F#4', 4), ('G4', 4), ('G4', 4), ('D4', 2), ('C#4', 2), ('D4', 3), ('C#4', 1), ('D4', 4)]
SOPRANO = [('D5', 4), ('D5', 1), ('E5', 3), ('D5', 4), ('D5', 4), ('D5', 1), ('C5', 1), ('Bb4', 2), ('A4', 4), ('Bb4', 2), ('A4', 1), ('G4', 1), ('F4', 4)]
CANTO = [('A4', 2), ('D5', 2), ('F5', 1), ('E5', 3), ('D5', 1), ('E5', 1), ('F#5', 2), ('G5', 3), ('F5', 1), ('E5', 1), ('D5', 2), ('C5', 1), ('Bb4', 1.5), ('A4', .5), ('C#5', 2), ('D5', 3), ('C#5', 1), ('D5', 4)]
CORAL = [['D3', 'A3', 'D4', 'F4'], ['C#3', 'A3', 'E4', 'G4'], ['C3', 'A3', 'D4', 'F#4'], ['B2', 'G3', 'D4', 'G4'], ['Bb2', 'G3', 'D4', 'G4'], ['A2', 'E3', 'C#4', 'A4'], ['G2', 'Bb3', 'D4', 'G4'], ['D3', 'A3', 'D4', 'F4']]


def basilica():
    q = 1.0
    c = 4 * q
    m = Mezcla(30 * c, 9)
    # el mantra: voces graves que repiten la misma nota y respiran por turnos; no para nunca, solo se aleja
    for b in range(0, 30, 2):
        solo = b < 6 or 14 <= b < 22 or b >= 28
        v = 1.0 if solo else .3
        for k, (nt, voc) in enumerate((('D2', 'o'), ('A2', 'u'), ('D3', 'u'))):
            m.grupo(coro(hz(nt), 2 * c, voc, a=1.6, r=2.4, voces=4), b * c + k * .7, v * (1.0, .7, .5)[k], .5)
        if solo:
            for k in range(8): # las sílabas, todas iguales
                m.grupo(coro(hz('D3' if k != 6 else 'C3'), .55, 'o' if k % 2 else 'a', a=.12, r=.35, voces=3), b * c + k * q, .34, .35)
    # los susurros: de los costados, nunca dos en el mismo lugar
    t, lado = 1.0, 1
    while t < 30 * c - 3:
        solo = t < 6 * c or 14 * c < t < 22 * c or t > 28 * c
        m.put(susurro(int(RNG.integers(5, 13)), RNG.uniform(.55, 1.0) * (3.2 if solo else 1.6)), t, lado * RNG.uniform(.35, .95))
        lado = -lado
        t += RNG.uniform(1.3, 3.2) if solo else RNG.uniform(3.5, 6)
    def voces(t0, vocal, v, pone):
        for linea, donde in ((BAJO, -.35), (TENOR, .4), (ALTO, -.15), (SOPRANO, .15)):
            m.linea(linea, t0, q, lambda f, d, t, i: m.grupo(coro(f, d * .97, vocal, a=.28, r=.7), t, v, .35, donde), .02)
            m.linea(linea, t0, q, lambda f, d, t, i: m.grupo(cuerdas(f, d, a=.3, r=.6, brillo=1900, voces=4, vib=.0018), t, pone, .5, donde), .02)
        m.linea(BAJO, t0, q, lambda f, d, t, i: m.grupo(cuerdas(f / 2, d, a=.3, r=.6, brillo=900, voces=3, vib=.001), t, pone * 1.1, .2), .02)
        m.linea(BAJO, t0, q, lambda f, d, t, i: m.grupo(organo(f, d * .97, .03), t, .32, .2), .01)
    voces(6 * c, 'o', .85, .3) # el coro, desde el fondo de la nave
    # las cuerdas solas, con el canto encima; el mantra vuelve abajo
    for linea, donde in ((BAJO, -.3), (TENOR, .4), (ALTO, -.1)):
        m.linea(linea, 14 * c, q, lambda f, d, t, i: m.grupo(cuerdas(f, d, a=.35, r=.7, brillo=1700, vib=.0018), t, .5, .5, donde), .02)
    m.linea(CANTO, 14 * c, q, lambda f, d, t, i: m.grupo(cuerdas(f, d, a=.2, r=.6, brillo=2900, voces=3), t, .75, .25, .2), .02)
    voces(20 * c + 2 * c, 'a', 1.15, .45) # y todo el coro
    m.linea(CANTO, 22 * c, q, lambda f, d, t, i: m.grupo(coro(f, d * .97, 'a', a=.2, r=.7, voces=4), t, .7, .3, .3), .02)
    m.cierra('basilica', wet=.8, rt=5.5, brillo=4800, rms=.09)


def horda():
    q = 60 / 138
    c = 4 * q
    s = q / 4
    m = Mezcla(32 * c, 5)
    raiz = ['D2', 'C#2', 'C2', 'B1', 'Bb1', 'A1', 'G1', 'D2']
    ost = [1, 0, 1, 2, 0, 1, 3, 0]
    for b in range(32):
        t, p = b * c, b // 8
        i = (b // 2) % 8 if p == 0 else b % 8
        f, a = hz(raiz[i]), CORAL[i]
        for k in range(8): # cuerdas graves en corcheas, con la segunda menor que empuja
            m.put(picado(f * [1, 1, 1.5, 2 ** (13 / 12)][ost[k]] * 2, .13, 1.0 if k in (0, 3, 6) else .7), t + k * q / 2 + RNG.normal(0, .004), -.25)
            m.put(picado(f * 2, .1, .5), t + k * q / 2 + s, .3)
        if p != 2 or b % 8 >= 4:
            for k in (0, 6, 10) if b % 2 == 0 else (0, 3, 6, 10):
                m.put(bombo(.8 if k else 1.0), t + k * s)
            for k in (4, 12):
                m.put(snare(.75 if p else .4), t + k * s, .05)
            for k, g in ((7, 110), (11, 98), (14, 82), (15, 73)):
                m.put(tacho(g, .65), t + k * s, .5 - (k - 7) * .12)
            for k in range(8):
                m.put(hat(.45 if k % 2 else .3), t + k * q / 2, .35)
        m.put(dist_bass(f, q * 1.4, .55), t)
        m.put(dist_bass(f, q * .9, .45), t + 2.5 * q)
        if p >= 1:
            for k in (0, 3, 6) if p != 2 else (0,):
                dur = s * 1.8 if p != 2 else c * .95
                for nt in a[1:]:
                    m.grupo(coro(hz(nt), dur, 'a', a=.03 if p != 2 else .4, r=.18 if p != 2 else .5, voces=4), t + k * q / 2, .85 if p != 2 else .62, .9)
        if p == 2:
            for nt in a:
                m.grupo(organo(hz(nt), c * .98, .8), t, .62, .7)
        if b % 8 == 0:
            m.put(metal(147, 1.0, 5), t, .3)
            m.put(bombo(1.3), t)
    metales = lambda v, br: lambda f, d, t, i: m.grupo(trompa(f / 2, d * .92, br, a=.05, r=.25), t, v, .5)
    m.linea(CANTO, 8 * c, q, metales(.9, 1900))
    m.linea(CANTO, 16 * c, q, metales(1.0, 1500)) # el órgano entero
    m.linea(CANTO, 24 * c, q, metales(1.15, 2600))
    m.linea(CANTO, 24 * c, q, lambda f, d, t, i: m.grupo(cuerdas(f, d, a=.06, r=.25, brillo=4200), t, .6, .9))
    m.put(riser(2 * c, .8), 6 * c)
    m.put(riser(2 * c, .8), 22 * c)
    m.cierra('horda', wet=.35, rt=3.0, rms=.15)


# ======================= Cap. 7 =======================
def encuentro():
    q = 60 / 88
    c = 4 * q
    m = Mezcla(32 * c, 7)
    baj = ['D2', 'Bb1', 'F2', 'C2', 'D2', 'Bb1', 'G1', 'A1']
    acs = [['A3', 'D4', 'F4'], ['Bb3', 'D4', 'F4'], ['A3', 'C4', 'F4'], ['G3', 'C4', 'E4'], ['A3', 'D4', 'F4'], ['Bb3', 'D4', 'F4'], ['Bb3', 'D4', 'G4'], ['A3', 'C#4', 'E4']]
    for b in range(32):
        t, p, i = b * c, b // 8, b % 8
        juntos = 1 if p == 2 else 0
        f = hz(baj[i])
        if b < 28:
            for k in range(8 if p == 0 else 16):
                paso = q / 2 if p == 0 else q / 4
                m.put(pulso(f * (2 if k % 4 == 3 else 1), paso * .8, 320 + 200 * p + 250 * juntos, .75 if k % 4 == 0 else .48), t + k * paso)
        acorde(m, acs[i], t, c, cuerdas, (.3, .4, .62, .34)[p], a=.8, r=1.2, brillo=(1200, 1500, 2600, 1200)[p])
        if p in (1, 2):
            m.put(kick(.55 + .2 * juntos), t)
            m.put(kick(.45 + .2 * juntos), t + 2.5 * q)
            m.put(snare(.3 + .25 * juntos), t + 2 * q, .1)
            for k in range(8):
                m.put(hat(.3), t + k * q / 2, .35)
        if juntos:
            m.put(bombo(.7), t)
            m.grupo(cuerdas(f * 2, c, a=.3, r=.8, brillo=1200), t, .7, .3)
            m.grupo(coro(hz(acs[i][2]) * 1, c, 'a', a=.5), t, .5, .9)
        # la nave: una nota que no es de acá y no se mueve con los acordes
        if b % 8 in (3, 7):
            m.put(fm(hz('Eb3'), 5, 1.007, 2.2, .5, .35) * env(5 * SR, 1.8, 2.5), t, .75 if b % 16 == 3 else -.75)
    tom = lambda v, o=.5: lambda f, d, t, i: m.grupo(trompa(f * o, d * .97, 1300 if v < .9 else 2000, a=.09), t, v, .4, -.35)
    jos = lambda v: lambda f, d, t, i: m.put(fieltro(f, v), t, .4)
    # cada uno por su lado
    m.linea(TOMERO, 0, q, tom(.75))
    m.linea(JOSEFA + [(None, 4), (None, 4)], 4 * c, q, jos(.8))
    m.linea(TOMERO, 8 * c, q, tom(.85))
    m.linea([(None, 8)] + JOSEFA, 8 * c, q, jos(.75))
    m.linea(RESPUESTA, 12 * c, q, tom(.9))
    # juntos: suenan a la vez y el tritono de Josefa resuelve
    for d0 in (16, 20):
        m.linea(TOMERO if d0 == 16 else RESPUESTA, d0 * c, q, tom(1.15))
        if d0 == 16:
            m.linea([('D5', 1), ('A4', 1), ('F5', 1.5), ('E5', .5), ('C5', 1), ('A4', 1), ('C5', 2), ('F5', 1), ('E5', 1), ('C5', 1), ('A4', 1), ('G4', 4)], 16 * c, q, jos(1.0))
            m.linea([('D5', 1), ('A4', 1), ('F5', 1.5), ('E5', .5), ('C5', 1), ('A4', 1), ('C5', 2), ('F5', 1), ('E5', 1), ('C5', 1), ('A4', 1), ('G4', 4)], 16 * c, q, lambda f, d, t, i: m.grupo(cuerdas(f * 2, d, a=.15, r=.5, brillo=4000), t, .4, .8))
        else:
            m.linea([('D5', 1), ('A4', 1), ('F5', 1.5), ('E5', .5), ('D5', 1), ('Bb4', 1), ('F5', 2), ('G5', 2), ('D5', 2), ('G#4', 1), ('A4', 3)], 20 * c, q, jos(1.0))
            m.linea([('D5', 1), ('A4', 1), ('F5', 1.5), ('E5', .5), ('D5', 1), ('Bb4', 1), ('F5', 2), ('G5', 2), ('D5', 2), ('G#4', 1), ('A4', 3)], 20 * c, q, lambda f, d, t, i: m.grupo(cuerdas(f * 2, d, a=.15, r=.5, brillo=4000), t, .4, .8))
    m.linea(JOSEFA_RESUELVE, 25 * c, q, jos(.65))
    m.linea([('D4', 2), ('A4', 2), ('G4', 1), ('F4', 1), ('E4', 2)], 28 * c, q, tom(.6))
    m.cierra('encuentro', wet=.4, rt=3.2, rms=.115)


def mecatronico():
    q = 60 / 126
    c = 5 * q
    s = q / 4
    m = Mezcla(24 * c, 4)
    riff = ['D2', None, 'D2', 'D2', None, 'Ab2', None, 'D2', 'D2', None, 'Eb2', None, 'D2', None, 'A2', 'Ab2', 'D2', None, 'Eb2', 'D2']
    for b in range(24):
        t, p = b * c, b // 8
        corre = 1 if b % 4 != 3 else 2 ** (1 / 12)
        for k, nt in enumerate(riff):
            if nt and not (p == 2 and b % 8 < 2 and k % 5):
                m.put(dist_bass(hz(nt) * corre, s * .85, .95), t + k * s)
                if p:
                    m.put(fm(hz(nt) * 4 * corre, .14, 1.41, 4 + 3 * (k % 3), .55, 14), t + k * s, .5 if k % 2 else -.5)
        # las pisadas: el compás de cinco se apoya en 1, 3 y medio
        for k in (0, 10):
            m.put(kick(1.0), t + k * s)
            m.put(bombo(.9), t + k * s)
        m.put(clank(1.0), t + 10 * s, -.3)
        m.put(fm(55, .9, 2.76, 9, 1.3, 5), t, 0)
        if p:
            for k in (4, 14, 18):
                m.put(snare(.8), t + k * s, .1)
            for k in range(20):
                m.put(hat(.55 if k % 5 == 0 else .3), t + k * s, .4 * (-1) ** k)
        # el servo: un tono que sube, siempre igual
        n = int(q * 1.5 * SR)
        fr = np.linspace(310, 620, n)
        m.put(lp(np.sign(np.sin(2 * np.pi * np.cumsum(fr) / SR)), 1800) * env(n, .02, .08) * .035, t + 3.5 * q, .7 if b % 2 else -.7)
        if p == 2 or b % 4 == 3:
            acorde(m, ['D3', 'Eb3', 'A3'] if b % 2 == 0 else ['Eb3', 'E3', 'Bb3'], t, c * .9, cuerdas, .62, a=.05, r=.3, brillo=3800)
        if b % 4 == 0:
            m.grupo(coro(hz('D3'), c * 1.8, 'a', a=.1, r=.8), t, .8, .9) # lo que fue una persona, adentro
            m.grupo(coro(hz('Eb3'), c * 1.6, 'a', a=.9, r=.8), t + q, .7, .9)
    # los dos pelean juntos: Tomero en los metales y Josefa arriba
    tema = [('D4', 2), ('A4', 2), ('G4', 1), ('F4', 1), ('E4', 2), ('F4', 1), ('G4', 1), ('A4', 5), ('F4', 2), ('Bb4', 2), ('A4', 1), ('G4', 1), ('F4', 2), ('E4', 2), ('C#4', 5)]
    m.linea(tema, 10 * c, q, lambda f, d, t, i: m.grupo(trompa(f / 1, d * .9, 2400, a=.04, r=.2), t, .95, .5))
    m.linea(tema, 18 * c, q, lambda f, d, t, i: m.grupo(trompa(f / 1, d * .9, 2800, a=.04, r=.2), t, 1.1, .5))
    m.linea([('D5', 1), ('A4', 1), ('F5', 1.5), ('E5', .5), ('G#4', 1)] * 4, 18 * c, q, lambda f, d, t, i: m.put(tape_piano(f * 2, .8, .002), t, .3))
    m.put(riser(c, .9), 7 * c)
    m.put(riser(c, .9), 23 * c)
    m.cierra('mecatronico', wet=.2, rt=1.8, rms=.155)


TEMAS = [espe, ascensor, tunuyan, gambarte, hospital, basilica, horda, encuentro, mecatronico]

if __name__ == '__main__':
    for i, tema in enumerate(TEMAS):
        if len(sys.argv) < 2 or tema.__name__ in sys.argv[1:]:
            RNG.bit_generator.state = np.random.default_rng(2700 + i).bit_generator.state # cada tema sale igual siempre, se haga solo o con los otros
            tema()
