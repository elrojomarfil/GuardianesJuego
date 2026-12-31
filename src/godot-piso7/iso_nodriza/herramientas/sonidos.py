"""Los sonidos propios de la nave: el arma de plasma, el zumbido, el latido, el golpe sordo y la descarga. Todo sintetizado, sin grabaciones.    python3 herramientas/sonidos.py"""
import os, wave
import numpy as np
from scipy.signal import butter, sosfilt
F = 32000; R = np.random.default_rng(5); D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../sonidos'); os.makedirs(D, exist_ok=True)
pasa = lambda x, a, b: sosfilt(butter(2, [a, b], 'band', fs=F, output='sos'), x); T = lambda s: np.arange(int(F * s)) / F; fase = lambda f: np.cumsum(f) / F * 2 * np.pi
def guarda(n, x, vol=.8):
    x = x / np.abs(x).max() * vol; w = wave.open(f'{D}/{n}.wav', 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(F); w.writeframes((x * 32767).astype('<i2').tobytes()); w.close()
def vuelta(x, k): y = x[:-k].copy(); t = np.linspace(0, 1, k); y[:k] = y[:k] * np.sqrt(t) + x[-k:] * np.sqrt(1 - t); return y
for i in range(3): t = T(.34); f = (900 + 90 * i) * np.exp(-t * 9) + 120; guarda(f'plasma-{i}', (np.sin(fase(f)) + .5 * np.sin(fase(f * 1.51)) + .35 * pasa(R.standard_normal(len(t)), 800, 5000) * np.exp(-t * 22)) * np.exp(-t * 11) * np.minimum(1, t * 400), .7)
t = T(.9); guarda('plasma-prende', np.sin(fase(140 + 560 * (t / .9) ** 2)) * np.sin(np.pi * t / .9) + .3 * np.sin(fase(280 + 1120 * (t / .9) ** 2)) * np.sin(np.pi * t / .9), .5)
t = T(.7); guarda('plasma-calor', pasa(R.standard_normal(len(t)), 1800, 6000) * np.exp(-t * 5), .5)
t = T(8); guarda('zumbido', vuelta(np.sin(fase(47 + .4 * np.sin(t))) + .6 * np.sin(fase(70.6 + 0 * t)) + .3 * np.sin(fase(141 + .8 * np.sin(t * .7))) * (1 + .4 * np.sin(t * 1.6)) + .25 * pasa(R.standard_normal(len(t)), 100, 300), F), .6)
t = T(.9); g = lambda a, k: np.exp(-np.maximum(0, t - a) * k) * (t > a); guarda('latido', np.sin(fase(62 * np.exp(-t) + 0 * t)) * (g(.0, 13) + .7 * g(.24, 15)), .9)
t = T(2.6); guarda('sordo', np.sin(fase(52 * np.exp(-t * .5))) * np.exp(-t * 2.2) + .6 * pasa(R.standard_normal(len(t)), 30, 160) * np.exp(-t * 2.6), .95)
t = T(.5); guarda('descarga', pasa(R.standard_normal(len(t)), 700, 7000) * (np.sin(fase(100 + 0 * t)) > .1) * np.exp(-t * 6) + .4 * np.sign(np.sin(fase(100 + 0 * t))) * np.exp(-t * 8), .6)
t = T(3.4); f = 90 + 40 * np.sin(t * 2.2) + 20 * np.sin(t * 5.1); guarda('cruje', pasa(np.sign(np.sin(fase(f))) + .5 * R.standard_normal(len(t)), 80, 700) * np.sin(np.pi * t / 3.4) ** 2, .7)
t = T(1.1); guarda('dispara-dron', (np.sin(fase(1400 * np.exp(-t * 6) + 180)) + .5 * pasa(R.standard_normal(len(t)), 400, 3000)) * np.exp(-t * 8), .6)
