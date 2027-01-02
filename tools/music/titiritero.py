"""Música nueva del Cap. 1, en la línea del survival horror de los noventa (pedido de Cris, 2027-01-01): todo el capítulo, la cinemática de
El Titiritero y la pelea. ORIGINAL, compuesta para el juego: no cita ninguna melodía existente.

    apt install fluidsynth fluid-soundfont-gm      # los instrumentos: FluidR3, licencia MIT
    pip install numpy scipy mido
    python3 tools/music/titiritero.py              # los tres, a music/*.wav; o los nombres que se quieran

Las tres salen de lo mismo: el motivo de EL TITIRITERO, dos semitonos separados por una quinta que tiran para lados opuestos
(re-mi bemol sube, la-sol sostenido baja), y la melodía de TOMERO, la de `camino`.
  valle        60 por minuto, 32 compases de 4, 128 s, en lazo   el camino de noche, hasta el Ente
  cinematica   23 s, clavada a los planos (ver cinematica())     termina justo donde empieza la pelea
  titiritero   124 por minuto, 32 compases de 5/4, 77 s, en lazo  la pelea: cinco tiempos, rengos, 3+3+4 corcheas
Los dos últimos compases de `titiritero` y los últimos 4,83 s de `cinematica` son la misma música (puente()): por eso una abre la otra.
"""
import os
import subprocess
import sys
import tempfile
import wave
from concurrent.futures import ThreadPoolExecutor

import mido
import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import capitulos as C  # noqa: E402
from capitulos import SR, RNG, OUT, TOMERO, RESPUESTA, hz, lp, hp, bp, env, curva, fftconvolve  # noqa: E402
from miedo import NAMES, drone, scrape, thump, dist_bass, riser, tape_piano  # noqa: E402
import miedo  # noqa: E402

FIERROS = [1.0]    # la cinemática los calla: a Cris las cajitas, campanas y chapas le sonaron a xilofón, a caricatura (2027-01-02)


def metal(*a, **k):
    return miedo.metal(*a, **k) * FIERROS[0]


def clank(*a, **k):
    return miedo.clank(*a, **k) * FIERROS[0]

BANCO = '/usr/share/sounds/sf2/FluidR3_GM.sf2'
AZAR = RNG.bit_generator.state    # cada pieza arranca del mismo azar: así la pelea sale igual sola o desde la cinemática
MOTIVO = ['D', 'Eb', 'A', 'G#']
PIANO, CAJITA, CAMPANA, CHELO, CONTRABAJO, TREMOLO, PIZZ, ARPA, TIMBAL, CUERDAS, LENTAS, CORO, VOCES, TROMBON, TUBA, TROMPA, FAGOT = (
    0, 10, 14, 42, 43, 44, 45, 46, 47, 48, 49, 52, 53, 57, 58, 60, 70)


def midi(n):
    if not isinstance(n, str):
        return int(n)
    i = 1
    while n[i] in '#b':
        i += 1
    return NAMES[n[0]] + n.count('#') - n[1:].count('b') + 12 * (int(n[i:]) + 1)


class Parte:
    """Un instrumento: sus notas, cuánto se dobla la afinación y cómo crece."""
    def __init__(self, programa, vol=1.0, pan=0.0, corte=None):
        self.p, self.vol, self.pan, self.corte, self.ev = programa, vol, pan, corte, []

    def nota(self, t, n, dur, v=80, humano=.008):
        t = max(0.0, t + RNG.normal(0, humano))
        v = int(np.clip(v + RNG.normal(0, 3), 1, 127))
        self.ev += [(t, 2, mido.Message('note_on', note=midi(n), velocity=v)), (t + dur, 1, mido.Message('note_off', note=midi(n)))]

    def notas(self, t, ns, dur, v=80, humano=.008):
        for n in ns:
            self.nota(t, n, dur, v, humano)

    def linea(self, notas, t, q, v=80, o=0, largo=.97):
        for n, d in notas:
            if n:
                self.nota(t, midi(n) + 12 * o, d * q * largo, v)
            t += d * q

    def crece(self, t0, t1, a, b):
        for x in np.linspace(0, 1, max(2, int((t1 - t0) * 25))):
            self.ev.append((t0 + (t1 - t0) * x, 0, mido.Message('control_change', control=11, value=int(np.clip(a + (b - a) * x, 0, 127)))))

    def dobla(self, t0, t1, a, b, forma=1.0):
        """De `a` a `b` semitonos (hasta 24)."""
        for x in np.linspace(0, 1, max(2, int((t1 - t0) * 60))):
            self.ev.append((t0 + (t1 - t0) * x, 0, mido.Message('pitchwheel', pitch=int(np.clip((a + (b - a) * x ** forma) / 24 * 8191, -8192, 8191)))))

    def suena(self):
        with tempfile.TemporaryDirectory() as d:
            pista = mido.MidiTrack([mido.Message('program_change', program=self.p)] + [
                mido.Message('control_change', control=c, value=v) for c, v in ((101, 0), (100, 0), (6, 24), (7, 100), (10, 64), (11, 127))])
            ya = 0
            for t, _, m in sorted(self.ev, key=lambda e: (e[0], e[1])):
                k = int(round(t * 1920)) # 960 pulsos por negra, a 120
                pista.append(m.copy(time=k - ya))
                ya = k
            mid = mido.MidiFile(ticks_per_beat=960)
            mid.tracks.append(pista)
            mid.save(d + '/a.mid')
            subprocess.run(['fluidsynth', '-ni', '-q', '-R', '0', '-C', '0', '-g', '.6', '-r', str(SR), '-O', 'float', '-T', 'raw', '-F', d + '/a.raw', BANCO, d + '/a.mid'],
                           check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            s = np.fromfile(d + '/a.raw', '<f4').reshape(-1, 2).astype(float) * self.vol
        if self.corte:
            s = np.stack([lp(s[:, 0], self.corte), lp(s[:, 1], self.corte)], 1)
        return s * [min(1, 1 - self.pan), min(1, 1 + self.pan)]


class Obra(C.Mezcla):
    def __init__(self, seg, cola=6):
        RNG.bit_generator.state = AZAR
        super().__init__(seg, cola)
        self.partes = []

    def parte(self, *a, **k):
        self.partes.append(Parte(*a, **k))
        return self.partes[-1]

    def junta(self, wet, rt, brillo):
        """Toca todas las partes y les pone la sala. Devuelve el sonido con la cola, sin nivelar."""
        with ThreadPoolExecutor(4) as ex:
            for s in ex.map(Parte.suena, [p for p in self.partes if p.ev]):
                n = min(len(s), len(self.L))
                self.L[:n] += s[:n, 0]
                self.R[:n] += s[:n, 1]
        n = int(rt * 1.2 * SR)
        tt = np.arange(n) / SR
        sal = []
        for x, pre in ((self.L, .022), (self.R, .029)):
            ir = lp(RNG.standard_normal(n) * np.exp(-tt * 6.9 / rt), brillo)
            ir[:int(pre * SR)] = 0
            ir /= np.sqrt(np.sum(ir ** 2))
            sal.append(hp(x, 24) + wet * hp(fftconvolve(x, ir)[:len(x)], 130))
        return np.stack(sal, 1)

    def lazo(self, s):
        o = s[:self.N].copy()
        o[:self.T] += s[self.N:self.N + self.T]
        return o


def guarda(nombre, s):
    a = np.abs(s)
    s = np.where(a > .6, np.sign(s) * (.6 + .32 * np.tanh((a - .6) / .32)), s)
    os.makedirs(OUT, exist_ok=True)
    with wave.open(os.path.join(OUT, nombre + '.wav'), 'wb') as w:
        w.setnchannels(2)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((s * 32767).astype('<i2').tobytes())
    print('music/%s.wav  %.2f s' % (nombre, len(s) / SR), flush=True)


def nivel(s, rms):
    return rms / np.sqrt(np.mean(s ** 2))


def roce(m, t, dur, notas, v=.5, pan=0.0):
    """Cuerdas que se rozan: entran de a una, sin vibrar, y se van."""
    for k, n in enumerate(notas):
        m.grupo(C.cuerdas(hz(n), dur - k * .5, a=dur * .35, r=dur * .4, brillo=2600, vib=.001, voces=4), t + k * .5, v, .6, pan)


# ======================= el camino =======================
def valle():
    q = 1.0
    c = 4 * q
    m = Obra(32 * c, 8)
    piano, grave, pizz, chelo, cb = m.parte(PIANO, 7, .12, 4200), m.parte(PIANO, 6, -.25, 2400), m.parte(PIZZ, 2.2, .35), m.parte(CHELO, 2.5, -.15), m.parte(CONTRABAJO, 1.3, .1)
    arcos, trem, cajita, trompa, coro = m.parte(LENTAS, 1.9, 0, 3400), m.parte(TREMOLO, 3.4, .3, 4200), m.parte(CAJITA, 4, -.45, 5200), m.parte(TROMPA, 1.8, .3, 1800), m.parte(VOCES, 2.2, 0, 2600)
    m.put(drone(hz('D2'), 32 * c + 6, .24), 0, -.1)
    m.put(drone(hz('A2'), 32 * c + 6, .09), 0, .2)
    # el arpegio del piano: corcheas, siempre la misma figura, y de tanto en tanto una nota que no va
    ACORDES = {'Dm': ('D3', 'A3', 'D4', 'E4', 'F4'), 'Bb': ('Bb2', 'F3', 'A3', 'D4', 'E4'), 'Gm': ('G2', 'D3', 'Bb3', 'D4', 'E4'), 'Asus': ('A2', 'E3', 'G3', 'Bb3', 'D4'), 'A': ('A2', 'E3', 'G3', 'Bb3', 'C#4'),
               'C': ('C3', 'G3', 'C4', 'D4', 'E4'), 'DmG#': ('D3', 'G#3', 'D4', 'E4', 'F4')}
    def arpegio(b, n, v):
        a = ACORDES[n]
        for k, i in enumerate((0, 1, 2, 3, 4, 3, 2, 1)):
            piano.nota(b * c + k * q / 2, a[i], 1.6 if k else 3.4, v * (1.12 if k == 0 else .95 if k == 4 else .8), .014)
    def motivo(p, t, paso, oct_, v, dur=None):
        for i, n in enumerate(MOTIVO):
            p.nota(t + i * paso, n + str(oct_), (dur or paso) * (1 if i < 3 else 1.8), v)
    # A. la noche: casi nada
    for b in (0, 2, 4, 6):
        grave.notas(b * c, ['D1', 'D2'] if b % 4 == 0 else ['D2', 'G#2'], 7, 76)
    motivo(cajita, 1 * c, q, 5, 68)
    roce(m, 2 * c, 9, ['A4', 'Bb4'], .17, .4)
    motivo(grave, 5 * c, q, 3, 74)
    for b in (4, 5, 6, 7):
        arpegio(b, 'DmG#' if b == 7 else 'Dm', 60)
    # B. Tomero: su melodía en el chelo, sobre el arpegio
    for k, n in enumerate(('Dm', 'Bb', 'Gm', 'Asus', 'Bb', 'C', 'Dm', 'A')):
        b = 8 + k
        arpegio(b, n, 56)
        cb.nota(b * c, midi(ACORDES[n][0]) - 12, c * .95, 62)
        if k >= 4:
            arcos.notas(b * c, ACORDES[n][1:4], c * 1.02, 46)
    chelo.linea(TOMERO + RESPUESTA, 8 * c, q, 68, -1, 1.0)
    # C. algo anda entre las viñas: el motivo abajo, los pizzicatos que no caen donde uno espera, el temblor arriba
    for b in range(16, 24):
        grave.notas(b * c, ['D1', 'D2'], 3.6, 66)
        for x, v in ((0, .5), (.38, .32)):
            m.put(thump(.5 * v * (.7 + .06 * (b - 16))), b * c + x)
            if b >= 20:
                m.put(thump(v * .4), b * c + 2 * q + x)
    motivo(cb, 16 * c, 2 * q, 2, 78, 2.1)
    motivo(grave, 16 * c, 2 * q, 2, 56, 2.1)
    motivo(cb, 20 * c, 2 * q, 2, 86, 2.1)
    motivo(trompa, 20 * c, 2 * q, 3, 60, 2.1)
    for x, n, v in ((2.5, 'D4', 50), (3, 'Eb4', 58), (7.25, 'A3', 52), (9, 'G#3', 64), (9.5, 'D4', 46), (13.75, 'Eb4', 60), (14, 'A4', 66), (17.5, 'D4', 58), (18, 'Eb4', 62), (18.25, 'D4', 52), (21, 'G#3', 70), (23.5, 'A3', 60),
                    (24, 'D4', 64), (24.5, 'Eb4', 68), (25, 'A4', 72), (25.5, 'G#4', 74), (28, 'C#4', 66), (28.25, 'D4', 70), (30.5, 'G#3', 74)):
        pizz.nota(16 * c + x * q, n, .4, v)
    for b0, ns, tope in ((17, ['E5', 'F5'], 62), (19.5, ['C#5', 'D5', 'G#5'], 78), (21.5, ['D5', 'Eb5', 'A5', 'Bb5'], 100)):
        trem.crece(b0 * c, (b0 + 1.9) * c, 8, tope)
        trem.notas(b0 * c, ns, 1.9 * c, 74)
    motivo(cajita, 19 * c, q * .75, 5, 50)
    m.put(scrape(3.2, 620, 480, .45), 18.5 * c, -.6)
    # D. se aleja, y queda la pena: las cuerdas enteras y el piano cantando arriba
    PENA = [(['G2', 'D3', 'Bb3', 'D4'], 'Gm'), (['F2', 'D3', 'A3', 'D4'], 0), (['Eb2', 'D3', 'G3', 'Bb3'], 0), (['Bb1', 'D3', 'F3', 'Bb3'], 0),
            (['G2', 'D3', 'Bb3', 'D4'], 0), (['Eb2', 'Eb3', 'G3', 'Bb3'], 0), (['A1', 'E3', 'G3', 'D4'], 0), (['A1', 'E3', 'G3', 'C#4'], 0)]
    for k, (ac, _) in enumerate(PENA):
        t, v = (24 + k) * c, (50, 54, 58, 62, 66, 72, 66, 54)[k]
        arcos.notas(t, ac[1:], c * 1.03, v)
        cb.nota(t, ac[0], c, v)
        for i, n in enumerate((ac[1], ac[2], ac[3], ac[2])):
            piano.nota(t + i * q + q / 2, n, 1.6, 36, .014)
        if k >= 4:
            coro.notas(t, ac[2:], c, 40)
    canta = [('Bb4', 2), ('A4', 1), ('G4', 1), ('A4', 3), ('F4', 1), ('G4', 2), ('F4', 1), ('Eb4', 1), ('D4', 4), ('G4', 1), ('A4', 1), ('Bb4', 2), ('A4', 2), ('G4', 1), ('Bb4', 1), ('D5', 2), ('A4', 1), ('G4', 1), ('C#4', 4)]
    piano.linea(canta, 24 * c, q, 62, 0, 1.3)
    piano.linea(canta[9:], 28 * c, q, 46, 1, 1.3)
    chelo.linea(canta[9:], 28 * c, q, 62, -1, 1.0)
    # chapas y galpones, lejos
    for b, f, p in ((3.4, 92, -.7), (7.6, 74, .6), (15.3, 110, -.4), (18.1, 83, .7), (22.9, 66, -.6), (31.2, 98, .5)):
        m.put(lp(metal(f, .6, 6), 1700), b * c, p)
    viento = lp(hp(RNG.standard_normal(m.N + m.T), 180), 900)
    x = np.arange(len(viento)) / SR
    m.put(viento * env(len(viento), 8, 8) * (.55 + .45 * np.sin(2 * np.pi * x / 16)) * .014, 0)
    s = m.lazo(m.junta(.5, 4.2, 4600))
    guarda('valle', s * nivel(s, .092))


# ======================= la pelea =======================
NEGRA = 4.833333 / 10      # dos compases de 5/4 entran justo entre el corte a negro (18,17 s) y el final de la cinemática (23 s)
CO = NEGRA / 2             # la corchea
COMPAS = 10 * CO
GOLPES = (0, 3, 6)         # 3+3+4


class Banda:
    """Los que tocan la pelea, y el final de la cinemática."""
    def __init__(self, m):
        self.m = m
        p = m.parte
        self.piano, self.cb, self.chelo = p(PIANO, 3.5, -.2, 3400), p(CONTRABAJO, 1.7, .1), p(CHELO, 5, -.3)
        self.cortas, self.arcos, self.trem = p(CUERDAS, 2.2, .25), p(CUERDAS, 1.0, -.1, 4800), p(TREMOLO, 1.5, .2, 5600)
        self.trombon, self.tuba, self.trompa = p(TROMBON, .65, .3, 3000), p(TUBA, .6, 0), p(TROMPA, 1.25, -.35)
        self.coro, self.timbal, self.pizz, self.campana = p(CORO, 1.2, 0, 4200), p(TIMBAL, 1.8, .1), p(PIZZ, .7, .5), p(CAMPANA, 2.5, -.3)

    def rueda(self, t, raiz='D', v=1.0, sinte=True):
        """El bajo que no para: diez corcheas, con el motivo adentro."""
        r = midi(raiz + '2')
        for k, d in enumerate((0, 0, 1, 0, 0, 7, 0, 6, 7, 1)):
            f = (1.15 if k in GOLPES else .85) * v
            self.cb.nota(t + k * CO, r + d - 12 * (r > 40), CO * .6, 88 * f, .004)
            self.chelo.nota(t + k * CO, r + d, CO * .55, 84 * f, .004)
            self.piano.notas(t + k * CO, [r + d - 12, r + d], CO * .8, 66 * f, .004)
            if sinte:
                self.m.put(dist_bass(440 * 2 ** ((r + d - 69) / 12), CO * .8, .24 * f), t + k * CO)

    def parche(self, t, v=1.0, lleno=False):
        for k, a in ((0, 1.0), (3, .7), (6, .85)) + (((5, .4), (8, .5), (9, .65)) if lleno else ()):
            self.m.put(C.bombo(a * v * .45), t + k * CO)
            self.timbal.nota(t + k * CO, 'D2' if k != 6 else 'A2', .5, 96 * a * v, .004)
        if lleno:
            for k in (3, 8):
                self.m.put(clank(.55 * v), t + k * CO, -.4)

    def hachazo(self, t, ns, v=100, dur=.16):
        self.cortas.notas(t, ns, dur, v, .004)

    def motivo(self, t, v=90, o=2, coro=False, final=10):
        """En dos compases: re, mi bemol, la... y sol sostenido, que se queda."""
        for n, k, d in zip(MOTIVO, (0, 3, 6, 10), (3, 3, 4, final)):
            dur = d * CO * .96
            self.trombon.notas(t + k * CO, [n + str(o), n + str(o + 1)], dur, v, .005)
            self.tuba.nota(t + k * CO, n + str(o), dur, v * .9, .005)
            if coro:
                self.coro.notas(t + k * CO, [n + str(o + 1), n + str(o + 2)], dur, v * .95)


def puente(b, t):
    """Dos compases que abren la pelea: el golpe, y todo sube hasta el primer tiempo."""
    m = b.m
    m.put(C.bombo(.9), t)
    m.put(metal(73, 1.6, 4), t, -.2)
    b.timbal.nota(t, 'D2', 1, 122, 0)
    b.hachazo(t, ['D3', 'Eb3', 'A3', 'G#4', 'D5', 'Eb5'], 122, .3)
    b.trombon.notas(t, ['D2', 'D3', 'G#3'], 3 * CO, 116, 0)
    b.tuba.nota(t, 'D2', 3 * CO, 112, 0)
    for i in range(2):
        b.rueda(t + i * COMPAS, 'D', 1.0 + .1 * i)
        b.parche(t + i * COMPAS, .85 + .15 * i, i == 1)
    b.trem.crece(t + 3 * CO, t + 19.5 * CO, 25, 127)
    for k, ns in ((3, ['D4', 'Eb4']), (6, ['F4', 'G#4']), (10, ['A4', 'Bb4']), (13, ['C#5', 'D5']), (16, ['Eb5', 'G#5', 'A5'])):
        b.trem.notas(t + k * CO, ns, (3.8 if k in (6, 16) else 3) * CO, 100)
    for k in range(24): # los parches aprietan el paso
        b.timbal.nota(t + 14 * CO + k * CO / 4, 'D2' if k % 4 < 2 else 'A1', .2, 44 + 3 * k, .004)
    s = riser(8 * CO, .5)
    m.put(s * env(len(s), .01, .05), t + 12 * CO)


def titiritero(guardar=True):
    m = Obra(32 * COMPAS, 4)
    b = Banda(m)
    at = lambda n: n * COMPAS
    # 1. arranca: la rueda, los hachazos y el motivo en los metales
    for n in range(0, 8):
        b.rueda(at(n), 'D', .92)
        b.parche(at(n), .85, n >= 4)
        for k in ((0,) if n % 2 == 0 else (3, 6, 8)):
            b.hachazo(at(n) + k * CO, ['A4', 'Bb4', 'Eb5'] if n < 4 else ['G#4', 'A4', 'D5', 'Eb5'], 92 if k else 104)
    m.put(C.bombo(.8), 0)
    m.put(metal(98, 1.2, 4), 0, .3)
    for n in (2, 4, 6):
        b.motivo(at(n), 88 + n)
    # 2. el suelo se mueve: re, mi bemol, do sostenido. Arriba tiembla todo
    for n, (r, ac) in enumerate((('D', ['F4', 'A4', 'D5']), ('D', ['F4', 'G#4', 'D5']), ('Eb', ['G4', 'Bb4', 'D5']), ('Eb', ['F4', 'A4', 'Eb5']),
                                 ('C#', ['G4', 'Bb4', 'E5']), ('C#', ['G4', 'Bb4', 'F5']), ('D', ['A4', 'D5', 'F5']), ('A', ['G4', 'C#5', 'E5'])), 8):
        b.rueda(at(n), r, .95)
        b.parche(at(n), .9, True)
        b.trem.notas(at(n), ac, COMPAS * .98, 74 + 3 * (n - 8))
        for k in (0, 3, 6, 8):
            b.hachazo(at(n) + k * CO, [midi(x) - 12 for x in ac], 100 if k == 0 else 82)
        b.trompa.nota(at(n), r + '3', 6 * CO, 86)
        b.trompa.nota(at(n) + 6 * CO, midi(r + '3') + 1, 4 * CO, 92)
    b.trem.crece(0, .1, 90, 90)
    # 3. Tomero: su melodía, con las trompas, encima del mismo paso rengo
    enc = [[('D4', 3), ('A4', 7)], [('G4', 3), ('F4', 3), ('E4', 4)], [('F4', 3), ('G4', 3), ('A4', 2), ('C5', 2)], [('D5', 10)],
           [('F4', 3), ('Bb4', 7)], [('C5', 3), ('E5', 7)], [('F5', 6), ('E5', 2), ('D5', 2)], [('C#5', 10)]]
    for n, (r, ac) in enumerate((('D', ['A3', 'D4', 'F4']), ('Bb', ['Bb3', 'D4', 'F4']), ('G', ['Bb3', 'D4', 'G4']), ('D', ['A3', 'D4', 'F4']),
                                 ('Bb', ['Bb3', 'D4', 'F4']), ('C', ['C4', 'E4', 'G4']), ('D', ['A3', 'D4', 'F4']), ('A', ['A3', 'C#4', 'G4']))):
        t = at(16 + n)
        raiz = midi(r + '1') if r in ('Bb', 'G', 'A') else midi(r + '2')
        for k in range(10): # acá la rueda respira: solo la nota de abajo y su quinta
            f = 1.1 if k in GOLPES else .75
            b.cb.nota(t + k * CO, raiz, CO * .6, 84 * f, .004)
            b.chelo.nota(t + k * CO, raiz + (7 if k in (5, 8) else 12 if k == 9 else 0) + 12 * (raiz < 36), CO * .55, 80 * f, .004)
            b.piano.nota(t + k * CO, raiz, CO * .8, 62 * f, .004)
        b.parche(t, .75, n >= 4)
        b.arcos.notas(t, ac, COMPAS * .98, 68 + 3 * n)
        x = t
        for nt, d in enc[n]:
            b.trompa.nota(x, midi(nt) - 12, d * CO * .97, 108, .005)
            if n >= 4:
                b.arcos.nota(x, midi(nt) + 12, d * CO * .97, 92, .005)
                b.coro.nota(x, nt, d * CO * .97, 84, .005)
            x += d * CO
    # 4. los dos a la vez: el motivo con coro, las cuerdas corriendo
    for n in range(24, 30):
        b.rueda(at(n), 'D' if n < 28 else 'Eb', 1.0)
        b.parche(at(n), 1.0, True)
        esc = ['D5', 'Eb5', 'D5', 'A4', 'G#4', 'A4', 'D5', 'F5', 'E5', 'D5'] if n % 2 == 0 else ['A5', 'G#5', 'F5', 'D5', 'Eb5', 'D5', 'A4', 'G#4', 'A4', 'C#5']
        for k in range(20):
            b.cortas.nota(at(n) + k * CO / 2, midi(esc[k // 2]) - (12 if k % 2 else 0), CO * .42, 92 if k % 4 == 0 else 74, .004)
        if n % 2 == 0:
            b.motivo(at(n), 104, 2, True)
            m.put(metal(98, .9, 4), at(n), .3)
            b.campana.nota(at(n), 'D4', 3, 80)
    puente(b, at(30))
    s = m.lazo(m.junta(.28, 2.2, 5200))
    g = nivel(s, .135)
    if guardar:
        guarda('titiritero', s * g)
    return s * g, g


# ======================= la cinemática =======================
def cinematica():
    """Segundos de los planos (hilo de la cinemática, 2027-01-01): 2,8 se frena; 6,5 los pies no tocan el suelo; 8,5 levanta la cabeza; 11,6 tiembla
    el párpado; 12-12,25 se abre; 12,5 la pupila lo encuentra; 13,75-15,5 se levanta; 15,63 grito (va aparte); 18,17 corte a negro; 23 pelea.
    Sin nada que tintinee ni que imite un efecto: graves, cuerdas que se rozan y coro. El único efecto es el grito del Ente."""
    FIERROS[0] = 0.0
    pelea, g = titiritero(False) # al mismo volumen que la pelea, para que el empalme no salte
    corte = 23 - 2 * COMPAS
    m = Obra(23, 5)
    b = Banda(m)
    chelo, piano, hondo, agudas, tam = m.parte(CHELO, 3.4, -.15), m.parte(PIANO, 3.5, -.2, 900), m.parte(CONTRABAJO, 1.35, .1, 2200), m.parte(TREMOLO, 1.8, .2, 3800), m.parte(TIMBAL, 1.7)
    m.put(drone(hz('D2'), corte - .2, .26), 0)
    # 0-4: llega. Su melodía, dos notas, y se corta con él
    piano.notas(.1, ['D1', 'D2'], 4, 64, 0)
    chelo.nota(.55, 'D3', 1.15, 74, 0)
    chelo.nota(1.7, 'A3', 1.25, 80, 0)
    roce(m, 2.6, 6, ['A5', 'Bb5'], .1, .3)
    # 4-7,25: el motivo, en el fondo, con el arco; la última nota cae cuando se ven los pies y se queda
    for x, n, du, v in ((4.1, 'D2', .85, 78), (4.9, 'Eb2', .85, 78), (5.7, 'A2', .85, 84), (6.5, 'G#2', 2.0, 96)):
        hondo.nota(x, n, du, v, 0)
        hondo.nota(x, midi(n) - 12, du, v, 0)
    roce(m, 6.3, 2.3, ['G#3', 'A3', 'D4'], .3, -.3)
    # 7,25-8,5: aire que se junta, y el golpe
    agudas.crece(7.2, 8.44, 4, 105)
    agudas.notas(7.2, ['C#4', 'D4', 'G#4', 'A4'], 1.24, 86, 0)
    m.put(C.bombo(1.1), 8.5) # un golpe sordo y las cuerdas abajo, apretadas, que no se van
    b.timbal.nota(8.5, 'D2', 1, 112, 0)
    b.tuba.nota(8.5, 'D1', 1.4, 104, 0)
    hondo.crece(8.5, 8.6, 127, 127)
    hondo.notas(8.5, ['D1', 'Eb1', 'G#1', 'D2', 'Eb2'], 1.6, 110, 0)
    chelo.notas(8.5, ['G#2', 'A2', 'Eb3'], 1.3, 92, 0)
    # 9,75-12: los cordones. Ocho cuerdas trepan cada una por su lado y los pizzicatos se apuran
    for i in range(8):
        p = m.parte(CUERDAS if i % 2 else TREMOLO, .95, (-.8, .8, -.5, .5, -.25, .25, 0, .65)[i], 4800)
        t0 = 9.6 + i * .17
        p.dobla(0, .05, 0, 0)
        p.dobla(t0, 12.2, 0, 15 + i * 1.1, 1.0 + .12 * i)
        p.crece(t0, 12.2, 14, 118)
        p.nota(t0, 50 + i, 12.24 - t0, 92, 0)
    # 12,25: se corta todo. 12,5: lo encontró
    b.tuba.nota(12.5, 'D1', .85, 104, 0)
    hondo.notas(12.5, ['D1', 'G#1', 'D2'], .85, 108, 0)
    m.put(C.bombo(.7), 12.5)
    # 13,33-18,17: se levanta. El motivo entero, ya en el paso de la pelea; el sol sostenido llega con el grito y le deja el medio libre
    t0 = corte - 2 * COMPAS
    for k, d, n in ((0, 3, 'D'), (3, 3, 'Eb'), (6, 4, 'A')):
        x = t0 + k * CO
        v = 92 + 2 * k
        b.trombon.notas(x, [n + '2', n + '3'], d * CO * .97, v, 0)
        b.tuba.nota(x, n + '1' if n != 'A' else 'A1', d * CO * .97, v, 0)
        b.coro.notas(x, [n + '3', n + '4'], d * CO * .97, v, 0)
        b.trem.notas(x, [n + '4', midi(n + '4') + 1], d * CO * .97, v - 14, 0)
        b.timbal.nota(x, 'D2', 1, v, 0)
        m.put(C.bombo(.45 + .03 * k), x)
    x = t0 + COMPAS
    b.tuba.nota(x, 'G#1', 8 * CO, 104, 0)
    b.trombon.nota(x, 'G#2', 5 * CO, 92, 0)
    m.put(C.bombo(.9), x)
    piano.notas(x, ['D1', 'G#1'], 3, 100, 0)
    for k in range(5, 10): # la rueda, que empieza a girar abajo del grito
        b.cb.nota(x + k * CO, 'D2', CO * .6, 70 + 6 * (k - 5), 0)
        b.piano.notas(x + k * CO, ['D1', 'D2'], CO * .8, 58 + 6 * (k - 5), 0)
    i, t = 0, x + 2 * CO
    while t < corte - .04: # el redoble
        tam.nota(t, 'D2' if i % 2 else 'A1', .2, 30 + 80 * (t - x) / COMPAS, .004)
        t, i = t + .075, i + 1
    puente(b, corte)
    s = m.junta(.38, 2.8, 5000)[:m.N]
    s[:int(.03 * SR)] *= np.linspace(0, 1, int(.03 * SR))[:, None]
    s *= g
    n = int(1.2 * SR) # el último segundo ya es el final del lazo de la pelea, tal cual: no hay salto al pasar de una a la otra
    x = np.sin(np.linspace(0, np.pi / 2, n))[:, None] ** 2
    s[-n:] = s[-n:] * (1 - x) + pelea[-n:] * x
    guarda('cinematica', s)


if __name__ == '__main__':
    for n in sys.argv[1:] or ('valle', 'cinematica', 'titiritero'):
        globals()[n]()
