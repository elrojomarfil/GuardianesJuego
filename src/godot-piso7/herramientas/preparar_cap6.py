"""Lo que usa Godot en el Cap. 6 además de los modelos: las hojas cap6 y josefa6 recortadas (arte/), los cuadros y los diálogos (datos/cap6.json;
los diálogos se escriben en datos/dialogos-cap6.json) y los sonidos provisorios, sintetizados como los de preparar_cap5.py.
   sh tools/arte/cap6.sh, python3 tools/arte/sprites25.py cap6 josefa6  y después  python3 herramientas/preparar_cap6.py [sonidos]"""
import json, subprocess, sys
import numpy as np
from preparar_cap5 import D, F, hoja, pasa, ruido, t_

FPS = {'quieto': 5, 'habla': 5, 'camina': 12, 'corre': 20, 'reza': 3, 'sentado': 4, 'tapa': 9, 'duerme': 2, 'c6duermen': 2, 'rosario': 4, 'senala': 5, 'empuja': 9, 'vela': 5, 'da': 5, 'paraguas': 5, 'celular': 4, 'pega': 15, 'alerta': 7, 'avanza': 13, 'forcejea': 12,
       'alta': 9, 'media': 9, 'baja': 9, 'c6velon': 9, 'banco': 12, 'soga': 11, 'mano': 5, 'manocamina': 10, 'pregunta': 5, 'apunta': 4, 'dispara': 18, 'a': 8, 'b': 8, 'c': 8}
PROPIO = {'c6fraile_senala': 5, 'c6fraile_aguanta': 8, 'c6fraile_alto': 8, 'c6fraile_tira': 9, 'josefa6_aguanta': 9, 'espe6_senala': 4, 'espe6_manocamina': 14}


def anims(fr):
    n = {}
    for k in fr:
        a, _, i = k.rpartition('_')
        if i.isdigit():
            n[a] = max(n.get(a, 0), int(i) + 1)
    return {a: [c, PROPIO.get(a, FPS.get(a.split('_')[-1], 3))] for a, c in n.items()}


az = np.random.default_rng(6)


def lluvia(ruta):
    """La lluvia que grabó Cris (ruidolluviaambiente.mp3, parejita de punta a punta): 32 segundos que se repiten, con el final fundido con el principio para que no se note la vuelta."""
    L, C = F * 32, F * 3
    x = np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-ss', '20', '-t', '35', '-i', ruta, '-f', 'f32le', '-ac', '2', '-ar', str(F), '-'], check=True, capture_output=True).stdout, '<f4').reshape(-1, 2)[:L + C].copy()
    q = np.linspace(0, np.pi / 2, C)[:, None]; x[:C] = x[:C] * np.sin(q) + x[L:L + C] * np.cos(q); x = x[:L]
    x = np.clip(x * 10 ** (-24 / 20) / np.sqrt((x ** 2).mean()), -.98, .98)
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(F), '-ac', '2', '-i', '-', '-c:a', 'libvorbis', '-q:a', '2', f'{D}/sonidos/lluvia.ogg'], input=x.astype('<f4').tobytes(), check=True)


def vidrio():
    t = t_(1.9)
    x = pasa(ruido(len(t)), 2500, 12000) * np.exp(-t * 16) * 1.4 + pasa(ruido(len(t)), 80, 500) * np.exp(-t * 22)
    for _ in range(70):
        i, f = int(F * min(1.5, az.exponential(.28))), az.uniform(2600, 9000)
        m = min(len(t) - i, 6000)
        x[i:i + m] += az.uniform(.05, .3) * np.sin(2 * np.pi * f * t[:m]) * np.exp(-t[:m] * az.uniform(18, 60))
    return x


def portazos():
    """Golpes de muchos contra una puerta grande."""
    t = t_(1.5)
    x = np.zeros(len(t))
    for a, v in ((.0, 1.), (.31, .7), (.47, .9), (.83, .6), (1.02, .8)):
        i = int(a * F)
        u = t[:len(t) - i]
        x[i:] += v * (np.sin(2 * np.pi * (74 * np.exp(-u * 6) + 42) * u) * np.exp(-u * 13) * 1.2 + pasa(ruido(len(u)), 150, 1300) * np.exp(-u * 32) * 1.6 + np.sin(2 * np.pi * 212 * u) * np.exp(-u * 24) * .3)
    return x


def madera():
    """La puerta que cede."""
    t = t_(1.7)
    x = pasa(ruido(len(t)), 60, 900) * np.exp(-t * 6) * 2.4
    for _ in range(26):
        i = int(F * min(1.3, az.exponential(.2)))
        m = min(len(t) - i, 3500)
        x[i:i + m] += az.uniform(.4, 1.3) * pasa(ruido(m), 500, 5200) * np.exp(-t[:m] * az.uniform(50, 130))
    return x


def banco():
    """Un banco de iglesia arrastrado por el mosaico."""
    t = t_(1.6)
    v = np.abs(np.sin(2 * np.pi * 31 * t + 3 * np.sin(t * 9))) ** 6
    return (pasa(ruido(len(t)), 180, 1500) * (.35 + v) + pasa(ruido(len(t)), 50, 200) * .8) * np.minimum(1, t / .12) * np.minimum(1, (1.6 - t) / .2) + np.where(t > 1.42, pasa(ruido(len(t)), 60, 500), 0) * 2


def murmullo():
    """La gente adentro de la iglesia: no se entiende lo que dicen. Cuatro segundos que se repiten."""
    n = F * 4
    t = np.arange(n) / F
    x = np.zeros(n)
    for _ in range(14):
        f0 = round(az.uniform(95, 230) * 4) / 4
        silabas = np.clip(np.sin(2 * np.pi * round(az.uniform(2.6, 4.6) * 4) / 4 * t + az.uniform(0, 7)) + .2, 0, 1) * np.clip(np.sin(2 * np.pi * az.integers(1, 3) / 4 * t + az.uniform(0, 7)) + .5, 0, 1)
        voz = sum(np.sin(2 * np.pi * f0 * k * t + k) / k ** .8 for k in range(1, 12))
        x += pasa(voz, az.uniform(250, 420), az.uniform(700, 1100)) * silabas
    return x


SONIDOS = {'vidrio': (vidrio, .7), 'portazos': (portazos, .8), 'madera': (madera, .85), 'banco': (banco, .5), 'murmullo': (murmullo, .22)}


def sonidos():
    for n, (f, pico) in SONIDOS.items():
        x = f()
        x = (x / np.abs(x).max() * pico * 32767).astype('<i2')
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 's16le', '-ar', str(F), '-ac', '1', '-i', '-', '-c:a', 'libvorbis', '-q:a', '3', f'{D}/sonidos/{n}.ogg'], input=x.tobytes(), check=True)
        print(n, round(len(x) / F, 2), 's')


if __name__ == '__main__':
    if 'lluvia' in sys.argv: # lluvia ruta: el mp3 de Cris
        lluvia(sys.argv[sys.argv.index('lluvia') + 1])
    if 'sonidos' in sys.argv:
        sonidos()
    c, q = hoja('cap6'), hoja('josefa6')
    json.dump({'cap6': c, 'josefa6': q, 'anims': {**anims(c), **anims(q)}, 'textos': json.load(open(f'{D}/datos/dialogos-cap6.json'))}, open(f'{D}/datos/cap6.json', 'w'), ensure_ascii=False, separators=(',', ':'))
