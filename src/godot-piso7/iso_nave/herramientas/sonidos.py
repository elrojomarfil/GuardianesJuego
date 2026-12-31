"""Los sonidos que le faltaban al juego: pasos en la nieve, el viento, el motor forzado y el alud. Ruido filtrado, sin grabaciones.   python herramientas/sonidos.py"""
import os, wave
import numpy as np
from scipy.signal import butter, sosfilt
F = 32000; R = np.random.default_rng(3); D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../sonidos'); os.makedirs(D, exist_ok=True)
pasa = lambda x, a, b: sosfilt(butter(2, [a, b], 'band', fs=F, output='sos'), x)
def guarda(n, x, vol=.8):
    x = x / np.abs(x).max() * vol; w = wave.open(f'{D}/{n}.wav', 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(F); w.writeframes((x * 32767).astype('<i2').tobytes()); w.close()
def vuelta(x, k): y = x[:-k].copy(); t = np.linspace(0, 1, k); y[:k] = y[:k] * np.sqrt(t) + x[-k:] * np.sqrt(1 - t); return y # que el final pegue con el principio
for i in range(6): # el crujido: muchos granitos, dos apoyos
    n = int(F * .30); t = np.arange(n) / F; e = np.exp(-((t - .06) / .035) ** 2) + .7 * np.exp(-((t - .15) / .05) ** 2); g = (R.random(n) < .05) * R.standard_normal(n) * 3 + .25 * R.standard_normal(n); guarda(f'nieve-{i}', pasa(g, 500 + 60 * i, 5200) * e + .5 * pasa(R.standard_normal(n), 90, 260) * np.exp(-((t - .05) / .03) ** 2), .55)
n = F * 9; t = np.arange(n) / F; s = pasa(R.standard_normal(n), 180, 700) * (1 + .5 * np.sin(t * .7) + .3 * np.sin(t * 1.9 + 1)); q = pasa(R.standard_normal(n), 900, 1300) * np.clip(np.sin(t * 1.1 + 2), 0, 1) ** 2 * .5; guarda('viento', vuelta(s + q, F), .6)
n = F * 6; t = np.arange(n) / F; a = np.minimum(1, t / 1.2) * np.exp(-np.maximum(0, t - 2.6) / 1.1); guarda('alud', (pasa(R.standard_normal(n), 25, 130) * 2.2 + pasa(R.standard_normal(n), 130, 900) * .35 + pasa((R.random(n) < .0009) * R.standard_normal(n) * 40, 60, 800)) * a, .95)
