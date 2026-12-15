"""Fondo de noche del menú: corta 2 minutos del audio de Cris ("menú sonido noche", 22 min) y los deja en lazo sin corte.

    python3 tools/sonidos/menu_noche.py ruta/al/original.mp3   # escribe music/noche.mp3

Toma de 6:00 a 8:06 (viento que sube y baja, sin golpes), funde los últimos 6 s con los primeros 6 s
(fundido de igual potencia) para que la vuelta no se note, normaliza el pico a 0,7 y exporta a MP3 128 kbps.
"""
import os
import subprocess
import sys
import tempfile

import numpy as np

SR, T0, DUR, X = 44100, 360, 126, 6
src = sys.argv[1]
out = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'music', 'noche.mp3')
raw = subprocess.run(['ffmpeg', '-v', 'error', '-ss', str(T0), '-t', str(DUR), '-i', src, '-ar', str(SR), '-ac', '2', '-f', 's16le', '-'], capture_output=True, check=True).stdout
a = np.frombuffer(raw, '<i2').reshape(-1, 2).astype(float) / 32768
n = X * SR
body, head = a[n:].copy(), a[:n]
f = np.linspace(0, 1, n)[:, None]
body[-n:] = body[-n:] * np.cos(f * np.pi / 2) + head * np.sin(f * np.pi / 2)
body = body / np.abs(body).max() * 0.7
with tempfile.NamedTemporaryFile(suffix='.raw', delete=False) as tmp:
    tmp.write((body * 32767).astype('<i2').tobytes())
subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 's16le', '-ar', str(SR), '-ac', '2', '-i', tmp.name, '-b:a', '128k', out], check=True)
os.unlink(tmp.name)
print('music/noche.mp3', round(len(body) / SR, 1), 's')
