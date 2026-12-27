"""Temas propios para Tunuyán y los Caps. 5 a 7 (pedido de Cris: más música para cada capítulo; el edificio, Caps. 3 y 4, sigue con `miedo` y `ramirez`).

Todo ORIGINAL, compuesto para el juego. Regla de Cris: que no suene japonesa ni étnica; por eso solo hay cuerdas,
piano, órgano, coro, metales, guitarra eléctrica limpia y sintetizadores, y ningún ritmo folclórico.

    pip install numpy scipy
    python3 tools/music/capitulos.py            # todos, a music/*.wav
    python3 tools/music/capitulos.py basilica horda # solo esos

Los une lo que ya sonaba en el juego: el motivo de TOMERO sale de `camino` y el de JOSEFA, de `miedo`.
  tunuyan      Tunuyán 80        el campo a caballo: guitarra limpia y cuerdas, el motivo de Tomero abierto
  gambarte     Cap. 5  76        el campamento: cansancio y algo de calor, piano y un pulso de sintetizador
  hospital     Cap. 5  54        sin ritmo: zumbido de tubo, un respirador, cuerdas que se rozan
  basilica     Cap. 6  60        susurros, un mantra grave y un coro barroco oscuro con cuerdas (pedido de Cris)
  lacrimosa    Cap. 6  60        la misma música de `basilica` con un coro tipo Lacrimosa encima: desde que rompen la puerta hasta la campana
  horda        Cap. 5  84        rodeados en el edificio Gómez: el mismo lamento con todo el coro, el órgano y las cuerdas corriendo
  encuentro    Cap. 7  84        quodlibet: Tomero solo, Josefa sola, las dos melodías a la vez y después cambiadas de lugar
  mecatronico  Cap. 7  120       la pelea con el mecatrónico: el quodlibet otra vez, sobre un bajo de sintetizador que no para
"""
import os
import sys
import wave

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import miedo as base  # noqa: E402
from miedo import (SR, RNG, OUT, hz, lp, hp, bp, env, drone, tape_piano, metal, thump, kick, snare, hat, riser, fftconvolve)  # noqa: E402

TOMERO = [('D4', 2), ('A4', 2), ('G4', 1), ('F4', 1), ('E4', 2), ('F4', 1), ('G4', 1), ('A4', 1), ('C5', 1), ('D5', 4)]
RESPUESTA = [('F4', 2), ('Bb4', 2), ('C5', 2), ('E5', 2), ('F5', 2), ('E5', 1), ('D5', 1), ('C#5', 4)]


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


def acorde(m, notas, t0, dur, inst, vol, **k):
    for i, nt in enumerate(notas):
        m.grupo(inst(hz(nt), dur, **k), t0, vol, .8, 0)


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
    q = 60 / 84
    c = 4 * q
    m = Mezcla(24 * c, 6)
    suena = lambda linea: [nt for nt, d in linea for _ in range(int(d * 2))] # qué nota hay en cada corchea
    ba, te, al = suena(BAJO), suena(TENOR), suena(ALTO)
    def voz(linea, t0, vocal, v, donde, o=1.0):
        m.linea(linea, t0, q, lambda f, d, t, i: m.grupo(coro(f * o, d * .95, vocal, a=.09, r=.35, voces=5), t, v, .4, donde), .012)
    for b in range(24):
        t, p = b * c, b // 8
        for k in range(16): # las cuerdas corren en semicorcheas y no paran nunca
            i = (b % 8) * 8 + k // 2
            giro = (te[i], al[i], te[i], ba[i]) if k % 8 < 4 else (al[i], te[i], ba[i], te[i])
            f = hz(giro[k % 4]) * (2 if p == 2 and k % 4 == 1 else 1)
            m.put(picado(f, .11, (1.0 if k % 4 == 0 else .68) * RNG.uniform(.9, 1.1), 3000), t + k * q / 4 + RNG.normal(0, .005), -.45)
            m.put(picado(f * 2, .09, .42 if p else .25, 4200), t + k * q / 4 + RNG.normal(0, .007), .45)
            if k % 2 == 0:
                m.put(picado(hz(ba[i]), .2, 1.0 if k % 4 == 0 else .7, 1300), t + k * q / 4, .1)
        golpes = ((0, 1.0), (1.5, .6), (2, .8), (3.5, .6)) if b % 2 == 0 else ((0, 1.0), (2, .8), (3, .6), (3.25, .6), (3.5, .75), (3.75, .9))
        for x, v in golpes:
            m.put(bombo(v * (.75 if p == 0 else 1.05)), t + x * q)
        if b % 8 == 0:
            m.put(metal(147, .8, 5), t, .3)
    for p in range(3):
        t0 = p * 8 * c
        m.linea(BAJO, t0, q, lambda f, d, t, i: m.grupo(organo(f / 2, d * .98, .06), t, .8, .2), .005)
        m.linea(BAJO, t0, q, lambda f, d, t, i: m.grupo(trompa(f, d * .95, 700 + 350 * p, a=.06, r=.3), t, .55 + .15 * p, .4), .005)
        if p:
            for linea, donde in ((TENOR, .4), (ALTO, -.15), (SOPRANO, .15)):
                voz(linea, t0, 'a', 1.0, donde)
                m.linea(linea, t0, q, lambda f, d, t, i: m.grupo(organo(f, d * .97, .35), t, .38, .6), .005)
            voz(BAJO, t0, 'a', 1.0, -.35)
        else:
            voz(SOPRANO, t0, 'u', .6, 0, .5)
            voz(TENOR, t0, 'u', .6, .3)
    voz(CANTO, 16 * c, 'a', 1.05, .25)
    m.linea(CANTO, 16 * c, q, lambda f, d, t, i: m.grupo(cuerdas(f * 2, d, a=.08, r=.3, brillo=4600), t, .5, .8), .01)
    m.cierra('horda', wet=.55, rt=3.8, rms=.135)


# La misma música con un coro tipo Lacrimosa encima (pedido de Cris: conservar la de la iglesia, con más densidad). Las cuatro voces, el mantra y los
# susurros de `basilica` siguen, llevados a un compás que se mece (seis corcheas donde había cuatro negras). Encima va un coro que dice
# "Lacrimosa dies illa", con los violines suspirando de a dos notas. Las melodías son nuestras: de Mozart queda la manera, no las notas.
# Cada línea, en corcheas. Las del coro nuevo respetan las notas que se demoran en las voces de abajo, para que nada choque.
LAC_SOPRANO = [('D5', 2), ('D5', 1), ('F5', 2), ('D5', 1), ('F5', 2), ('E5', 1), ('G5', 3), ('D5', 2), ('E5', 1), ('F#5', 2), ('D5', 1), ('G5', 2), ('G5', 1), ('D5', 3),
               ('D5', 2), ('D5', 1), ('G5', 2), ('G5', 1), ('D5', 2), ('E5', 1), ('E5', 3), ('D5', 2), ('D5', 1), ('D5', 2), ('C#5', 1), ('D5', 6)]
LAC_CANTO = CANTO[:12] + [('A4', 2)] + CANTO[14:] # el de la iglesia, sin el si bemol que se apoyaba en el la: con el coro nuevo se rozaban
LAC_ALTO = [('A4', 2), ('A4', 1), ('A4', 2), ('A4', 1), ('A4', 2), ('A4', 1), ('A4', 3), ('A4', 2), ('A4', 1), ('A4', 2), ('A4', 1), ('G4', 2), ('G4', 1), ('G4', 3),
            ('G4', 2), ('G4', 1), ('Bb4', 2), ('Bb4', 1), ('A4', 2), ('A4', 1), ('G4', 3), ('G4', 2), ('G4', 1), ('F4', 2), ('E4', 1), ('F4', 6)]
LAC_TENOR = [('F4', 2), ('F4', 1), ('D4', 2), ('F4', 1), ('D4', 2), ('E4', 1), ('E4', 3), ('F#4', 2), ('F#4', 1), ('D4', 2), ('F#4', 1), ('D4', 2), ('D4', 1), ('B3', 3),
             ('Bb3', 2), ('Bb3', 1), ('D4', 2), ('D4', 1), ('D4', 2), ('D4', 1), ('C#4', 3), ('Bb3', 2), ('Bb3', 1), ('A3', 2), ('A3', 1), ('A3', 6)]
LAC_BAJO = [('D3', 2), ('D3', 1), ('D3', 2), ('D3', 1), ('C#3', 2), ('C#3', 1), ('C#3', 3), ('C3', 2), ('C3', 1), ('C3', 2), ('C3', 1), ('B2', 2), ('B2', 1), ('B2', 3),
            ('Bb2', 2), ('Bb2', 1), ('Bb2', 2), ('Bb2', 1), ('A2', 2), ('A2', 1), ('A2', 3), ('G2', 2), ('G2', 1), ('A2', 2), ('A2', 1), ('D3', 6)]
# la subida: mientras el bajo baja, las voces trepan casi dos octavas
SUBE_SOPRANO = [('D4', 2), ('D4', 1), ('F4', 2), ('F4', 1), ('F4', 2), ('E4', 1), ('G4', 3), ('F#4', 2), ('F#4', 1), ('A4', 2), ('A4', 1), ('G4', 2), ('G4', 1), ('B4', 3),
                ('Bb4', 2), ('Bb4', 1), ('D5', 2), ('D5', 1), ('E5', 2), ('E5', 1), ('G5', 3), ('G5', 2), ('G5', 1), ('A5', 2), ('A5', 1), ('A5', 6)]
SUBE_ALTO = [('A3', 2), ('A3', 1), ('D4', 2), ('D4', 1), ('D4', 2), ('C#4', 1), ('E4', 3), ('D4', 2), ('D4', 1), ('F#4', 2), ('F#4', 1), ('D4', 2), ('D4', 1), ('G4', 3),
             ('G4', 2), ('G4', 1), ('Bb4', 2), ('Bb4', 1), ('A4', 2), ('A4', 1), ('C#5', 3), ('D5', 2), ('D5', 1), ('D5', 2), ('C#5', 1), ('D5', 6)]
SUBE_TENOR = [('F3', 2), ('F3', 1), ('A3', 2), ('A3', 1), ('A3', 2), ('A3', 1), ('A3', 3), ('A3', 2), ('A3', 1), ('D4', 2), ('D4', 1), ('B3', 2), ('B3', 1), ('D4', 3),
              ('D4', 2), ('D4', 1), ('G4', 2), ('G4', 1), ('D4', 2), ('D4', 1), ('E4', 3), ('G4', 2), ('G4', 1), ('F4', 2), ('E4', 1), ('F4', 6)]
SILABAS = ['la', 'ri', 'mo', 'sa', 'di', 'e', 'la', 'la', 'ri', 'mo', 'sa', 'di', 'e', 'la', 'ku', 're', 'su', 'ga', 'te', 'sa', 'la', 'la', 'ri', 'mo', 'sa', 'a']
SUSPIROS = [(('A5', 'F5'), ('F5', 'D5')), (('F5', 'E5'), ('G5', 'E5')), (('A5', 'F#5'), ('F#5', 'D5')), (('B5', 'G5'), ('G5', 'D5')),
            (('Bb5', 'G5'), ('G5', 'D5')), (('A5', 'E5'), ('G5', 'E5')), (('Bb5', 'G5'), ('F5', 'E5')), (('A5', 'F5'), ('F5', 'D5'))] # dos por compás
SUSPIROS_2 = [(('F5', 'D5'), ('D5', 'A4')), (('D5', 'C#5'), ('E5', 'C#5')), (('F#5', 'D5'), ('D5', 'A4')), (('G5', 'D5'), ('D5', 'B4')),
              (('G5', 'D5'), ('D5', 'Bb4')), (('D5', 'A4'), ('E5', 'C#5')), (('G5', 'D5'), ('D5', 'C#5')), (('F5', 'D5'), ('D5', 'A4'))]
FORMANTES.update(e=((470, 1.0, 110), (1750, .4, 170), (2600, .18, 280)), i=((330, 1.0, 100), (2050, .3, 190), (2800, .16, 300)))


def mece(linea):
    """Una línea de cuatro negras por compás, en un compás de seis corcheas: cada par de negras queda larga y corta."""
    pone = lambda t: 6 * (t // 4) + 3 * (t % 4 // 2) + (t % 2 * 2 if t % 2 < 1 else t % 2 + 1)
    sal, t = [], 0
    for nt, d in linea:
        sal.append((nt, pone(t + d) - pone(t)))
        t += d
    return sal


def canta(f, dur, silaba, voces=7, a=.09, r=.45):
    """Un grupo del coro que dice una sílaba: la consonante de todos juntos y después la vocal."""
    sal = [s + .9 * bp(s, 1000, 4200) for s in coro(f, dur, silaba[-1], a=a, r=r, voces=voces)] # más adelante que el coro del fondo: se tiene que entender el ritmo
    n = len(sal[0])
    con = {'s': (.13, 4200, 9000, .05), 'k': (.05, 1400, 4200, .07), 't': (.035, 2600, 7000, .06), 'd': (.03, 900, 3200, .04)}.get(silaba[0])
    if con and len(silaba) > 1:
        m = int(con[0] * SR)
        for s in sal:
            d = int(RNG.uniform(0, .03) * SR)
            s[d:d + m] += bp(RNG.standard_normal(m), con[1], con[2]) * curva(m, con[0] * .4, con[0] * .5) * con[3] * 3 / voces
    elif silaba[0] in 'lmr': # estas entran con la boca casi cerrada
        m = int(.1 * SR)
        for i, s in enumerate(sal):
            s[:m] = lp(s[:m], 500) * .8 + s[:m] * np.linspace(0, 1, m) * .2 if m < n else s[:m]
    return sal


def tremolo(f, dur, de=.4, a=1.0, brillo=2600, a_t=.12, r=.6, voces=5):
    """Cuerdas que tiemblan sobre la misma nota, cada músico a su aire, y crecen (o se van) de `de` a `a`."""
    sal = []
    for s in cuerdas(f, dur, a=a_t, r=r, brillo=brillo, voces=voces, vib=.0012):
        n = len(s)
        t = np.arange(n) / SR
        arco = np.abs(np.sin(np.pi * RNG.uniform(10.5, 13) * t + RNG.uniform(0, 3.14) + .5 * np.sin(2 * np.pi * RNG.uniform(.4, .9) * t))) ** .7
        sal.append(s * (.42 + .58 * arco) * (de + (a - de) * np.minimum(1, t / dur) ** 1.5))
    return sal


def redoble(dur, de=.1, a=1.0):
    """Bombo con dos mazas, de lejos a cerca."""
    n = int((dur + 1.5) * SR)
    s = np.zeros(n)
    t = 0.0
    while t < dur:
        g = bombo((de + (a - de) * (t / dur) ** 1.8) * RNG.uniform(.8, 1.1) * .34)
        i = int(t * SR)
        k = min(len(g), n - i)
        s[i:i + k] += g[:k]
        t += RNG.uniform(.075, .1)
    return s


def lacrimosa():
    c = 4.0 # el compás dura lo mismo que en `basilica`, y cada ocho vuelve el mismo bajo: por eso una puede seguir donde iba la otra
    e = c / 6
    m = Mezcla(32 * c, 8)
    def dice(linea, t0, v, donde, crece=0.0, o=1.0, voces=7, ancho=.4):
        n = len(linea)
        def una(f, d, t, i):
            sal = canta(f * o, d * .97, SILABAS[i % len(SILABAS)], voces, r=.5)
            m.grupo(sal, t, v * (1 + crece * i / n), ancho, donde)
        m.linea(linea, t0, e, una, .018)
    def abajo(t0, vocal, v, arcos): # la música de la iglesia
        for linea, donde in ((BAJO, -.35), (TENOR, .4), (ALTO, -.15), (SOPRANO, .15)):
            li = mece(linea)
            m.linea(li, t0, e, lambda f, d, t, i: m.grupo(coro(f, d * .97, vocal, a=.28, r=.7), t, v, .35, donde), .02)
            m.linea(li, t0, e, lambda f, d, t, i: m.grupo(cuerdas(f, d, a=.2, r=.6, brillo=2200, vib=.0025), t, arcos, .5, donde), .02)
        m.linea(BAJO, t0, c / 4, lambda f, d, t, i: m.grupo(cuerdas(f / 2, d, a=.12, r=.6, brillo=1000, vib=.001), t, arcos * 1.5, .2), .02)
        m.linea(BAJO, t0, c / 4, lambda f, d, t, i: m.grupo(organo(f, d * .97, .05), t, .4, .2), .01)
        m.linea(BAJO, t0, c / 4, lambda f, d, t, i: m.grupo(organo(f / 2, d * .97, .03), t, .4, .2), .01)
    def suspira(t0, v, crece=0.0, o=1.0):
        for b in range(8):
            for lista, donde in ((SUSPIROS, -.55), (SUSPIROS_2, .5)):
                for h, (alta, baja) in enumerate(lista[b]):
                    t, g = t0 + b * c + h * 3 * e, v * (1 + crece * b / 7)
                    m.grupo(cuerdas(hz(alta) * o, e * .95, a=.05, r=.22, brillo=3600), t + e, g, .35, donde)
                    m.grupo(cuerdas(hz(baja) * o, e * .7, a=.05, r=.3, brillo=2600), t + 2 * e, g * .68, .35, donde)
    def metales(lineas, t0, v, crece=0.0):
        for linea, donde in lineas:
            n = len(linea)
            m.linea(linea, t0, e, lambda f, d, t, i: m.grupo(trompa(f, d * .93, 1500, a=.06, r=.35), t, v * (1 + crece * i / n), .3, donde), .012)
    def tubos(lineas, t0, v, lleno):
        for linea in lineas:
            m.linea(linea, t0, e, lambda f, d, t, i: m.grupo(organo(f, d * .97, lleno), t, v, .6), .005)
    def timbal(t0, v, crece=0.0): # con el bajo, y un paso corto antes de cada compás
        for b in range(8):
            g = v * (1 + crece * b / 7)
            for x, k in ((0, 1.0), (3, .55), (5, .4)):
                m.put(bombo(g * k), t0 + b * c + x * e)
    CORO = ((LAC_BAJO, -.45), (LAC_TENOR, .45), (LAC_ALTO, -.2), (LAC_SOPRANO, .15))
    SUBE = ((LAC_BAJO, -.45), (SUBE_TENOR, .45), (SUBE_ALTO, -.2), (SUBE_SOPRANO, .15))
    # el mantra no se va nunca, y los susurros tampoco
    for b in range(0, 32, 2):
        for k, (nt, voc) in enumerate((('D2', 'o'), ('A2', 'u'))):
            if b % 8 in (0, 6) or k == 0 and b % 8 == 2: # donde el bajo pasa por re o por la
                m.grupo(coro(hz(nt), 2 * c, voc, a=1.2, r=2.0, voces=4), b * c + k * .7, .4, .5)
    t, lado = 1.0, 1
    while t < 32 * c - 3:
        m.put(susurro(int(RNG.integers(5, 13)), RNG.uniform(.6, 1.0) * (2.6 if t > 24 * c else 1.8)), t, lado * RNG.uniform(.35, .95))
        lado = -lado
        t += RNG.uniform(2.2, 4.4)
    # 1. la iglesia sigue, y encima entra todo el coro
    abajo(0, 'o', .5, .5)
    suspira(0, .62)
    timbal(0, .5)
    for linea, donde in CORO:
        dice(linea, 0, 1.15, donde)
    tubos((LAC_TENOR, LAC_ALTO), 0, .26, .1)
    # 2. la subida
    t0 = 8 * c
    abajo(t0, 'o', .5, .5)
    suspira(t0, .45, .9)
    timbal(t0, .45, 1.2)
    for linea, donde in SUBE:
        dice(linea, t0, .95, donde, .55)
        m.linea(linea, t0, e, lambda f, d, t, i: m.grupo(tremolo(f, d, .7, 1, 2600), t, .22 + .3 * i / 26, .6, donde), .01)
    metales(((LAC_BAJO, -.3), (SUBE_TENOR, .3)), t0, .3, 1.6)
    m.put(redoble(1.9 * c, .05, 1.1), t0 + 6 * c)
    # 3. todos
    t0 = 16 * c
    abajo(t0, 'a', .55, .6)
    suspira(t0, .8)
    timbal(t0, 1.0)
    for linea, donde in CORO:
        dice(linea, t0, 1.55, donde, voces=9)
    dice(LAC_BAJO, t0, .9, 0, o=.5, voces=5)
    metales(((LAC_BAJO, -.4), (LAC_TENOR, .4), (LAC_ALTO, 0)), t0, .6)
    tubos((LAC_BAJO, LAC_TENOR, LAC_ALTO, LAC_SOPRANO), t0, .4, .35)
    m.linea(mece(LAC_CANTO), t0, e, lambda f, d, t, i: m.grupo(cuerdas(f * 2, d, a=.12, r=.5, brillo=4400), t, .5, .7, .2), .02)
    m.linea(mece(LAC_CANTO), t0, e, lambda f, d, t, i: m.grupo(coro(f, d * .97, 'a', a=.15, r=.6, voces=5), t, .55, .4, .3), .02)
    # 4. baja, sin quedarse vacía: dicen los hombres, contesta el canto arriba, y vuelve a crecer
    t0 = 24 * c
    abajo(t0, 'u', .75, .5)
    suspira(t0, .34, .8)
    timbal(t0, .3, 1.0)
    dice(LAC_BAJO, t0, .95, -.3, .4)
    dice(LAC_TENOR, t0, .85, .35, .4)
    dice(LAC_ALTO, t0, .75, 0, .5, .5)
    m.linea(mece(LAC_CANTO), t0, e, lambda f, d, t, i: m.grupo(coro(f, d * .97, 'a', a=.18, r=.7, voces=3), t, .9, .2, .1), .02)
    m.linea(mece(LAC_CANTO), t0, e, lambda f, d, t, i: m.grupo(cuerdas(f, d, a=.2, r=.6, brillo=2600), t, .4, .3, .2), .02)
    m.put(redoble(1.9 * c, .05, .7), t0 + 6 * c)
    m.cierra('lacrimosa', wet=.55, rt=4.2, brillo=4800, rms=.125)


# ======================= Cap. 7 =======================
# Quodlibet (pedido de Cris): las melodías de los dos, tal como suenan en sus capítulos y las dos en re menor, sobre el bajo de la iglesia.
# El lugar de cada entrada no es casual: el sol# de Josefa, que en `miedo` queda colgado, acá cae sobre un si bemol con séptima y resuelve.
SUELO = [('D2', ['A3', 'D4', 'F4']), ('C#2', ['A3', 'E4', 'G4']), ('C2', ['A3', 'C4', 'F4']), ('B1', ['G3', 'D4', 'F4']),
         ('Bb1', ['Ab3', 'D4', 'F4']), ('A1', ['A3', 'C4', 'E4']), ('G1', ['Bb3', 'D4', 'F4']), ('A1', ['A3', 'C#4', 'E4'])]
Q_TOMERO = TOMERO + RESPUESTA
Q_JOSEFA = [('F5', 1), ('E5', 1), ('D5', 1), ('C#5', 1), ('Bb4', 2), ('A4', 2), (None, 4), # el final de su frase
            ('D5', 1), ('A4', 1), ('F5', 1.5), ('E5', .5), ('G#4', 3), (None, 1), ('A4', 3), (None, 1), # su motivo
            ('D5', 1), ('A4', 1), ('Bb4', 1.5), ('A4', .5), ('C#5', 4)] # y la variante


def encuentro():
    q = 60 / 84
    c = 4 * q
    m = Mezcla(36 * c, 7)
    def trompas(v, o=.5, br=1500):
        return lambda f, d, t, i: m.grupo(trompa(f * o, d * .97, br, a=.1), t, v, .35, -.4)
    def arcos(v, o=1.0, donde=0.0, br=2600):
        return lambda f, d, t, i: m.grupo(cuerdas(f * o, d, a=.2, r=.5, brillo=br, voces=4), t, v, .3, donde)
    def piano(v, o=1.0):
        return lambda f, d, t, i: m.put(fieltro(f * o, v), t, .35)
    for b in range(36):
        t, p, (bajo, ac) = b * c, b // 8, SUELO[b % 8]
        if p == 4: # la cola: se queda en re
            bajo, ac = (('D2', ['A3', 'D4', 'F4']), ('Bb1', ['Bb3', 'D4', 'F4']), ('G1', ['Bb3', 'D4', 'G4']), ('A1', ['A3', 'D4', 'E4']))[b % 4]
        f = hz(bajo)
        if p in (0, 2, 3): # la guitarra de Tunuyán
            for k, i in enumerate((0, 1, 2, 1, 0, 1, 2, 1)):
                m.put(guitarra(hz(ac[i]), (.62 if k in (0, 4) else .42) * (1 if p == 0 else .75)), t + k * q / 2 + RNG.normal(0, .008), -.55)
        if p in (1, 2, 3): # el pulso del campamento
            for k in range(8):
                m.put(pulso(f * (2 if k in (3, 6) else 1), q * .42, (0, 380, 520, 760)[p], .85 if k in (0, 3, 6) else .5), t + k * q / 2)
        m.grupo(cuerdas(f * 2, c, a=.4, r=.8, brillo=900, voces=4), t, .5, .25)
        acorde(m, ac, t, c, cuerdas, (.26, .3, .32, .42, .3)[p], a=.6, r=1.0, brillo=(1200, 1300, 1600, 2200, 1200)[p])
        if p in (1, 3): # el coro de la iglesia
            for nt in ac:
                m.grupo(coro(hz(nt), c * .96, 'o' if p == 1 else 'a', a=.45), t, .3 if p == 1 else .52, .9)
        if p >= 2 and p < 4:
            m.put(bombo(.55 if p == 2 else .85), t)
            m.put(thump(.6), t + 2.5 * q)
            if p == 3:
                m.put(lp(snare(.5), 2600), t + 2 * q, .1)
    m.linea(Q_TOMERO, 0, q, trompas(1.1)) # él solo
    m.linea(Q_JOSEFA, 8 * c, q, piano(1.0)) # ella sola
    m.linea(Q_TOMERO, 16 * c, q, trompas(1.15)) # los dos a la vez, cada uno con su voz
    m.linea(Q_JOSEFA, 16 * c, q, piano(1.1))
    m.linea(Q_JOSEFA, 16 * c, q, arcos(.3, 1, .4))
    m.linea(Q_TOMERO, 24 * c, q, arcos(.85, 1, .35, 3200)) # y al revés: él arriba, en los violines, y ella abajo
    m.linea(Q_JOSEFA, 24 * c, q, trompas(1.25, .5, 1900))
    m.linea(Q_JOSEFA, 24 * c, q, piano(.8, 1))
    m.linea([('D5', 1), ('A4', 1), ('F5', 2), ('F5', 1), ('E5', 1), ('D5', 2), ('Bb4', 4), ('A4', 4)], 32 * c, q, piano(.7))
    m.linea([('D4', 2), ('A4', 2), ('Bb4', 4), ('G4', 4), ('E4', 4)], 32 * c, q, trompas(.6, .5, 900))
    m.cierra('encuentro', wet=.42, rt=3.4, rms=.105)


def mecatronico():
    q = 60 / 120
    c = 4 * q
    m = Mezcla(40 * c, 5)
    paso = [1, 1, 2, 1, 1.5, 1, 2, 1, 1, 2, 1, 1, 2, 1, 1.5, 2]
    for b in range(40):
        t, p, (bajo, ac) = b * c, b // 8, SUELO[b % 8]
        if p in (0, 4): # la máquina sola: re, y un mi bemol que empuja
            bajo, ac = ('Eb2', ['Bb3', 'Eb4', 'G4']) if b % 4 == 3 else ('D2', ['A3', 'D4', 'F4'])
        f = hz(bajo)
        abre = (420 + 110 * (b % 8), 1100, 1300, 1900, 1500 - 120 * (b % 8))[p]
        for k in range(16):
            m.put(pulso(f * paso[k], q * .23, abre * (1.25 if k % 4 == 0 else 1), 1.15 if k % 4 == 0 else .85), t + k * q / 4)
        m.put(lee(onda(f, cual={1: 1.0, 2: .25}), f / 2 if f > 60 else f, int(c * SR)) * env(int(c * SR), .02, .1) * .1, t)
        for k in range(4) if p in (1, 2, 3) else (0, 2):
            m.put(kick(.85), t + k * q)
        if p in (1, 2, 3):
            for k in (1, 3):
                m.put(lp(snare(.6), 3800), t + k * q, .05)
            for k in range(4):
                m.put(hat(.45), t + (k + .5) * q, .3)
        m.put(bombo(1.0), t)
        if b % 2:
            m.put(tacho(73, .7), t + 3.5 * q, -.3)
            m.put(tacho(61, .8), t + 3.75 * q, .3)
        acorde(m, ac, t, c * .98, cuerdas, .3 if p in (0, 4) else .42, a=.12, r=.4, brillo=1300 if p != 3 else 2600)
        if p in (2, 3):
            for nt in ac:
                m.grupo(coro(hz(nt), c * .95, 'a', a=.12, r=.35, voces=5), t, .5 if p == 2 else .68, .9)
        if p in (0, 4) and b % 4 == 3:
            m.grupo(trompa(hz('Eb2'), c * .9, 1100, a=.3), t, 1.0, .4)
        if b % 8 == 0:
            m.put(metal(73, 1.4, 5), t, -.2)
    baja = lambda v, br=2100: lambda f, d, t, i: m.grupo(trompa(f * .5, d * .94, br, a=.05, r=.22), t, v, .4, -.25)
    alta = lambda v, o=1: lambda f, d, t, i: m.grupo(cuerdas(f * o, d, a=.07, r=.25, brillo=4200), t, v, .5, .3)
    m.linea(Q_TOMERO, 8 * c, q, baja(1.3))
    m.linea(Q_JOSEFA, 16 * c, q, alta(.95))
    m.linea(Q_JOSEFA, 16 * c, q, lambda f, d, t, i: m.put(tape_piano(f, .8, .002), t, .3))
    m.linea(Q_TOMERO, 24 * c, q, baja(1.45, 2700)) # los dos pelean juntos
    m.linea(Q_JOSEFA, 24 * c, q, alta(.95))
    m.linea(Q_JOSEFA, 24 * c, q, alta(.4, 2))
    m.put(riser(2 * c, .7), 6 * c)
    m.cierra('mecatronico', wet=.24, rt=2.2, rms=.145)


TEMAS = [tunuyan, gambarte, hospital, basilica, horda, encuentro, mecatronico, lacrimosa] # los nuevos, al final: el lugar en la lista es la semilla

if __name__ == '__main__':
    for i, tema in enumerate(TEMAS):
        if len(sys.argv) < 2 or tema.__name__ in sys.argv[1:]:
            RNG.bit_generator.state = np.random.default_rng(2702 + i).bit_generator.state # cada tema sale igual siempre, se haga solo o con los otros
            tema()
