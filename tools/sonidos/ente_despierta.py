"""El sonido del Ente al despertar (Cap. 1), aparte del grito del título.

Tres versiones para elegir, armadas con las grabaciones de Cris y con síntesis:
  garganta  el gruñido del cuadrúpedo y el del zombie gordo, mucho más graves, con una voz de pecho abajo
  bramido   una voz enorme y grave, sin grabaciones, que se abre y se cae
  agua      burbujas y chasquidos que se aceleran, y recién ahí el rugido
Uso: python3 tools/sonidos/ente_despierta.py CARPETA [versión]   (necesita ffmpeg y numpy)
La elegida va a src/godot-piso7/sonidos/ente-despierta.ogg.
"""
import os, subprocess, sys
import numpy as np

RAIZ = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SR = 44100
LUFS = -13.0  # lo mismo que el grito al que reemplaza
azar = np.random.default_rng(1861)


def leer(nombre):
    r = subprocess.run(['ffmpeg', '-v', 'error', '-i', os.path.join(RAIZ, 'sonidos', nombre), '-ac', '1', '-ar', str(SR), '-f', 'f32le', '-'], capture_output=True, check=True)
    return np.frombuffer(r.stdout, np.float32).astype(float)


def grave(x, k):
    """Más lento y más grave, como una cinta: k = 0.5 es una octava abajo."""
    return np.interp(np.arange(0, len(x) - 1, k), np.arange(len(x)), x)


def banda(x, a, b):
    f = np.fft.rfftfreq(len(x), 1 / SR); X = np.fft.rfft(x)
    with np.errstate(divide='ignore'):
        g = 1 / np.sqrt(1 + (a / np.maximum(f, 1e-3)) ** 6) / np.sqrt(1 + (f / b) ** 6)
    return np.fft.irfft(X * g, len(x))


def curva(n, *puntos):
    t, v = zip(*puntos); return np.interp(np.arange(n) / SR, t, v)


def norma(x): return x / (np.abs(x).max() + 1e-9)
def aspero(x, k): return np.tanh(k * norma(x)) / np.tanh(k)


def pon(donde, x, t, v=1.0):
    i = int(t * SR); m = min(len(x), len(donde) - i); donde[i:i + m] += x[:m] * v


def voz(n, tono, boca, rugoso=27.0, cuanto=0.35, tiembla=0.02):
    """Cuerdas vocales enormes: sierra con temblor lento, tono que se quiebra y formantes que se abren con «boca» (0 cerrada, 1 abierta)."""
    ruido = banda(azar.standard_normal(n), 0.5, 9); ruido /= ruido.std()
    f = tono * (1 + tiembla * ruido); fase = np.cumsum(f) / SR
    s = sum((2 * ((fase * m) % 1) - 1) * v for m, v in [(1, 1), (1.012, .8), (.5, .7)])
    s *= 1 - cuanto * (0.5 + 0.5 * np.sign(np.sin(2 * np.pi * rugoso * np.arange(n) / SR + 2 * ruido)))
    aire = banda(azar.standard_normal(n), 200, 3000); s = banda(s, 25, 6000) + 0.5 * aire
    cerrada = banda(s, 40, 260) + 0.4 * banda(s, 300, 480)
    abierta = banda(s, 40, 300) + 0.9 * banda(s, 420, 700) + 0.55 * banda(s, 900, 1300) + 0.2 * banda(s, 2100, 2700)
    return cerrada * (1 - boca) + abierta * boca


def golpe(n):
    t = np.arange(n) / SR; return np.sin(2 * np.pi * (34 * t + 9 * (1 - np.exp(-t * 7)))) * np.exp(-t * 3.2)


def cerros(x, cola=2.6, mojado=0.32):
    """Reverberación larga y dos ecos, como en el valle. Sale en estéreo."""
    x = np.concatenate([x, np.zeros(int(SR * cola))]); sale = []
    for lado in range(2):
        m = int(SR * cola); t = np.arange(m) / SR
        ir = banda(azar.standard_normal(m) * np.exp(-t * 2.6), 90, 2600); ir /= np.sqrt((ir ** 2).sum()); N = len(x) + m
        h = np.fft.irfft(np.fft.rfft(x, N) * np.fft.rfft(ir, N), N)[:len(x)]
        e = np.zeros(len(x)); pon(e, banda(x, 80, 1500), .42 + .05 * lado, .22); pon(e, banda(x, 80, 900), .91 - .06 * lado, .11)
        sale.append(x + mojado * h + e)
    y = np.array(sale).T; n = int(SR * .8); y[-n:] *= (np.linspace(1, 0, n) ** 2)[:, None]; return y


def garganta():
    n = int(4.2 * SR); y = np.zeros(n)
    a = grave(leer('mutado-grune.mp3'), .52); b = grave(leer('zombi-gordo.mp3'), .60)
    pon(y, norma(banda(a, 50, 3500)), 0, .9); pon(y, norma(banda(b, 40, 2200)), .12, .8)
    v = voz(n, curva(n, (0, 44), (.5, 78), (1.8, 70), (3.6, 36)), curva(n, (0, .1), (.45, .9), (2, .8), (3.5, 0)))
    y += .7 * norma(v) * curva(n, (0, 0), (.08, .8), (.5, 1), (2.2, .8), (3.9, 0)); y += .8 * golpe(n)
    return aspero(y, 2.2) * curva(n, (0, 0), (.015, 1), (2.6, .9), (4.2, 0))


def bramido():
    n = int(5.0 * SR)
    v = voz(n, curva(n, (0, 58), (.35, 92), (1.5, 104), (2.0, 88), (2.5, 112), (3.2, 80), (5, 40)), curva(n, (0, 0), (.6, .75), (1.6, 1), (2.0, .5), (2.6, 1), (4.2, .1)), 19, .25, .006)
    o = voz(n, curva(n, (0, 87), (.35, 138), (1.5, 149), (2.0, 131), (2.5, 170), (3.2, 118), (5, 60)), curva(n, (0, 0), (.8, .8), (2.6, 1), (4, 0)), 23, .3, .006)
    y = norma(v) + .55 * norma(o) * curva(n, (0, 0), (.5, .6), (2.5, 1), (4.5, 0)) + .7 * golpe(n)
    y = norma(y); y += 1.6 * banda(y, 260, 2400)  # si no, en el parlante del celu casi no se oye
    return aspero(y, 1.8) * curva(n, (0, 0), (.05, .7), (.5, 1), (2.9, 1), (5, 0))


def agua():
    n = int(4.6 * SR); y = np.zeros(n); t, paso = 0.0, .15
    while t < 1.35:  # chasquidos de garganta mojada, cada vez más juntos
        m = int(.05 * SR); q = np.arange(m) / SR
        c = np.sin(2 * np.pi * azar.uniform(260, 620) * q * (1 + 6 * q)) * np.exp(-q * 90) + .5 * banda(azar.standard_normal(m), 700, 3500) * np.exp(-q * 160)
        pon(y, c, t, .5 + .4 * t); t += paso; paso = max(.018, paso * .87)
    for _ in range(130):  # burbujas
        m = int(azar.uniform(.03, .1) * SR); q = np.arange(m) / SR; f = azar.uniform(180, 760)
        pon(y, np.sin(2 * np.pi * f * (q + 5 * q * q)) * np.sin(np.pi * q / q[-1]) ** 2, azar.uniform(0, 3.6), azar.uniform(.1, .34))
    k = int(1.15 * SR); r = n - k
    v = voz(r, curva(r, (0, 50), (.3, 96), (1.3, 84), (3.2, 38)), curva(r, (0, .2), (.3, 1), (1.6, .8), (3, 0)), 31, .5)
    g = norma(v) + .7 * np.pad(norma(banda(grave(leer('mutado-grune.mp3'), .62), 60, 3500)), (0, r))[:r]
    y[k:] += aspero(g, 2.4) * curva(r, (0, 0), (.12, 1), (1.7, .85), (3.4, 0)); y += .8 * golpe(n)
    return aspero(y, 1.5) * curva(n, (0, 0), (.004, 1), (3.9, 1), (4.6, 0))


def guarda(y, ruta):
    import re
    y = norma(y)
    crudo = lambda z: np.asarray(z, np.float32).tobytes()
    e = ['-f', 'f32le', '-ar', str(SR), '-ac', '2', '-i', '-']
    m = subprocess.run(['ffmpeg', '-hide_banner', *e, '-af', 'ebur128', '-f', 'null', '-'], input=crudo(y), capture_output=True, check=True).stderr.decode()
    y = y * 10 ** ((LUFS - float(re.findall(r'I:\s+(-?[\d.]+) LUFS', m)[-1])) / 20)
    subprocess.run(['ffmpeg', '-v', 'error', '-y', *e, '-af', 'alimiter=limit=0.7:level=false', '-ar', str(SR), *(['-c:a', 'libvorbis', '-q:a', '4'] if ruta.endswith('.ogg') else ['-b:a', '160k']), ruta], input=crudo(y), check=True)


if __name__ == '__main__':
    os.makedirs(sys.argv[1], exist_ok=True)
    for f in [garganta, bramido, agua]:
        azar = np.random.default_rng(1861)
        if len(sys.argv) < 3 or f.__name__ == sys.argv[2]: guarda(cerros(f()), os.path.join(sys.argv[1], f'ente-despierta-{f.__name__}.ogg'))
