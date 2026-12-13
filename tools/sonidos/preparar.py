"""Prepara los efectos de sonido que mandó Cris para el juego.

Lee las grabaciones de tools/sonidos/originales/ y escribe en sonidos/ versiones cortas,
mono y normalizadas. Los pasos se arman como "tiras": cada pisada recortada y puesta a
intervalos fijos (PASO_* segundos), así el juego toca una pisada suelta en cada apoyo del pie.
Uso: python3 tools/sonidos/preparar.py   (necesita ffmpeg y numpy)
"""
import os, subprocess, numpy as np

RAIZ = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
ORIG = os.path.join(RAIZ, 'tools', 'sonidos', 'originales')
SAL = os.path.join(RAIZ, 'sonidos')
SR = 32000
# separación entre pisadas dentro de cada tira (el juego usa los mismos valores en CFG.sonidos)
PASO_CAMINA, PASO_CORRE = .4, .3

def leer(nombre):
    raw = subprocess.run(['ffmpeg', '-v', 'error', '-i', os.path.join(ORIG, nombre), '-ac', '1', '-ar', str(SR), '-f', 's16le', '-'], capture_output=True, check=True).stdout
    return np.frombuffer(raw, np.int16).astype(np.float32) / 32768

def escribir(nombre, x, kbps=64):
    x = np.clip(x, -1, 1); pcm = (x * 32767).astype(np.int16).tobytes()
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 's16le', '-ar', str(SR), '-ac', '1', '-i', '-', '-b:a', f'{kbps}k', os.path.join(SAL, nombre)], input=pcm, check=True)

def env(x, hop=.005):
    h = int(SR * hop); n = len(x) // h
    return np.sqrt((x[:n * h].reshape(n, h) ** 2).mean(1)), hop

def golpes(x, rel=.3, sep=.15):
    e, hop = env(x); thr = e.max() * rel; out = []
    for i in range(1, len(e) - 1):
        if e[i] > thr and e[i] >= e[i - 1] and e[i] >= e[i + 1] and (not out or (i - out[-1]) * hop > sep): out.append(i)
    return [i * hop for i in out]

def recortar_inicio(x, rel=.02):
    i = np.argmax(np.abs(x) > np.abs(x).max() * rel); return x[max(0, i - int(SR * .005)):]

def fundido(x, fin=.3, ini=.004):
    x = x.copy(); a = int(SR * ini); b = min(len(x), int(SR * fin))
    if a: x[:a] *= np.linspace(0, 1, a)
    x[-b:] *= np.linspace(1, 0, b) ** 2; return x

def normal(x, pico=.89): return x * (pico / (np.abs(x).max() + 1e-9))

def tira(x, tiempos, largo, sep, n):
    """Recorta n pisadas (las más fuertes y distintas) y las pone cada `sep` segundos."""
    e, hop = env(x); fuerza = [e[int(t / hop)] for t in tiempos]
    elegidos = sorted(sorted(range(len(tiempos)), key=lambda i: -fuerza[i])[:n], key=lambda i: tiempos[i])
    out = np.zeros(int(SR * sep * n))
    for k, i in enumerate(elegidos):
        a = max(0, int(SR * (tiempos[i] - .015))); seg = fundido(normal(x[a:a + int(SR * largo)]), fin=largo * .5)
        out[int(SR * sep * k):int(SR * sep * k) + len(seg)] += seg
    return out

os.makedirs(SAL, exist_ok=True)
# escopeta, gritos y pasos del Ente: sin silencio al principio y a volumen parejo
escribir('escopeta.mp3', normal(fundido(recortar_inicio(leer('escopeta.mp3'))[:int(SR * 2.6)], fin=.8)), 96)
escribir('ente-grito.mp3', normal(fundido(recortar_inicio(leer('ente-grito.mp3')), fin=.6)), 80)
escribir('ente-muere.mp3', normal(fundido(recortar_inicio(leer('ente-muere.mp3')), fin=.5)), 80)
escribir('ente-pasos.mp3', normal(fundido(recortar_inicio(leer('ente-pasos.mp3')), fin=.4), .8))
# pasos de Tomero: tiras de pisadas sueltas
cam = leer('pasos-camina.mp3'); escribir('pasos-camina.mp3', tira(cam, golpes(cam), .3, PASO_CAMINA, 6))
cor = leer('pasos-corre.mp3')[:int(SR * 20)]; escribir('pasos-corre.mp3', tira(cor, golpes(cor, .45, .2), .22, PASO_CORRE, 8))
# entrar a la casa: los primeros pasos sobre el piso de madera
casa = leer('pasos-casa.mp3'); escribir('pasos-casa.mp3', normal(fundido(casa[int(SR * 1.55):int(SR * 4.3)], fin=.7), .7))
for f in sorted(os.listdir(SAL)): print(f, os.path.getsize(os.path.join(SAL, f)))
