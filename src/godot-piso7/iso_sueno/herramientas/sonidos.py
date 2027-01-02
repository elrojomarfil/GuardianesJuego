"""Los sonidos que no había: el silbato y la marcha del tren, el cañón, el zumbido del blanco, los pasos descalzos y el grito ahogado en el tubo (va en src/godot-piso7/sonidos porque también empieza el Cap. 1; sale de sonidos/ente-grita-lejos.ogg: si ese cambia, volver a correrlo).   python herramientas/sonidos.py"""
import os, subprocess, tempfile, wave
import numpy as np
from scipy import signal
AQUI = os.path.dirname(os.path.abspath(__file__)); SALE = f'{AQUI}/../sonidos'; F = 44100; r = np.random.default_rng(3)
def T(s): return np.arange(int(s * F)) / F
def pasa(x, a, b=None): return signal.sosfilt(signal.butter(2, a if b is None else [a, b], 'low' if b is None else 'band', fs=F, output='sos'), x)
def guarda(n, x, tope=.8):
    x = x / np.abs(x).max() * tope; t = tempfile.mktemp('.wav')
    with wave.open(t, 'wb') as w: w.setparams((1, 2, F, 0, 'NONE', '')); w.writeframes((x * 32767).astype('<i2').tobytes())
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', t, '-c:a', 'libvorbis', '-q:a', '3', f'{SALE}/{n}.ogg'], check=True); os.remove(t)
def eco(x, n=5, d=.19, k=.5):
    y = np.concatenate([x, np.zeros(int(n * d * F * (1 + .07 * n)) + 9)])
    for i in range(1, n): a = int(i * d * F * (1 + .07 * i)); y[a:a + len(x)] += pasa(x, 2400 / i) * k ** i
    return y
def cierra(x, s=.4): # para que el final empalme con el principio
    n = int(s * F); k = np.linspace(0, 1, n); y = x[:-n].copy(); y[:n] = x[:n] * np.sqrt(k) + x[-n:] * np.sqrt(1 - k); return y
def silbato():
    t = T(2.6); e = np.interp(t, [0, .12, 1.9, 2.6], [0, 1, .9, 0]); x = sum(np.sin(2 * np.pi * f * np.cumsum(np.interp(t, [0, .2, 2., 2.6], [.94, 1, 1, .93])) / F + .12 * np.sin(2 * np.pi * 5.2 * t)) for f in (392, 466, 588, 1180 * .5)); return eco((x * .8 + pasa(r.normal(size=len(t)), 900, 3000) * 1.4) * e, 6, .33, .55)
def marcha(): # dos golpes de bogie por riel, y el vagón que cruje
    s = 1.3; n = 4; x = pasa(r.normal(size=int((s * n + .4) * F)), 40, 260) * 1.6
    for k in range(n + 1):
        for d, a in ((0, 1.), (.13, .8), (.62, .9), (.75, .7)):
            i = int((k * s + d) * F); t = T(.16); g = (np.sin(2 * np.pi * 74 * t) * np.exp(-t * 26) * 3 + pasa(r.normal(size=len(t)), 700, 2600) * np.exp(-t * 60)) * a
            if i + len(g) < len(x): x[i:i + len(g)] += g
    return cierra(x)
def canion(): t = T(2.4); return eco(np.tanh((np.sin(2 * np.pi * np.cumsum(38 + 60 * np.exp(-t * 14)) / F) * np.exp(-t * 3.2) * 2.4 + pasa(r.normal(size=len(t)), 900) * np.exp(-t * 5) * 5) * 1.6), 4, .27, .45)
def zumbido(): t = T(8.4); return cierra(sum(np.sin(2 * np.pi * f * t + i) * (1 + .4 * np.sin(2 * np.pi * (i + 1) / 8 * t)) for i, f in enumerate((110, 164.75, 220.5, 329.6, 1760))) * np.array(1.) + pasa(r.normal(size=len(t)), 300, 1200) * .8)
def descalzo(k): t = T(.16); return pasa(r.normal(size=len(t)), 180 + 40 * k, 900) * np.exp(-t * 34) + np.sin(2 * np.pi * (92 + 6 * k) * t) * np.exp(-t * 38) * .7
def ladrillos(): x = np.zeros(int(1.5 * F)); [x.__iadd__(np.roll(np.pad(pasa(r.normal(size=int(.22 * F)), 90, 1500) * np.exp(-T(.22) * 26) * a, (0, len(x) - int(.22 * F))), int(d * F))) for d, a in zip(r.uniform(0, 1.2, 16), r.uniform(.3, 1., 16))]; return x
if __name__ == '__main__':
    os.makedirs(SALE, exist_ok=True); guarda('silbato', silbato()); guarda('marcha', marcha(), .7); guarda('canion', canion(), .9); guarda('zumbido', zumbido(), .5); guarda('ladrillos', ladrillos()); [guarda(f'descalzo-{k}', descalzo(k)) for k in range(3)]
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', f'{AQUI}/../../sonidos/ente-grita-lejos.ogg', '-af', 'lowpass=f=420,lowpass=f=700,aecho=0.8:0.7:60|130:0.4|0.25,volume=1.6', '-c:a', 'libvorbis', '-q:a', '3', f'{AQUI}/../../sonidos/grito-ahogado.ogg'], check=True); print(sorted(os.listdir(SALE)))
