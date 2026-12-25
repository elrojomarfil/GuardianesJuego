"""Lo que usa Godot en el Cap. 7 además de los modelos: las hojas maquinas, cap7 y espe7 recortadas (arte/), los cuadros y los diálogos (datos/cap7.json;
los diálogos se escriben en datos/dialogos-cap7.json) y los sonidos provisorios, sintetizados como los de preparar_cap5.py.
   sh tools/arte/cap7.sh, python3 tools/arte/sprites25.py maquinas cap7 espe7  y después  python3 herramientas/preparar_cap7.py [sonidos]"""
import json, subprocess, sys
import numpy as np
from preparar_cap5 import D, F, hoja, pasa, ruido, t_

FPS = {'vuela': 14, 'carga': 12, 'fija': 14, 'baja': 14, 'golpeado': 14, 'cae': 12, 'quieto': 6, 'camina': 10, 'clava': 12, 'pisa': 12, 'abre': 12, 'abierto': 7, 'adentro': 14, 'muere': 9, 'planta': 14, 'flota': 6, 'mira': 5, 'abraza': 6, 'tapa': 5}
PROPIO = {'mec_golpeado': 12, 'clara7_baja': 7}


def anims(fr):
    n = {}
    for k in fr:
        a, _, i = k.rpartition('_')
        if i.isdigit():
            n[a] = max(n.get(a, 0), int(i) + 1)
    return {a: [c, PROPIO.get(a, FPS.get(a.split('_')[-1], 3))] for a, c in n.items()}


az = np.random.default_rng(7)


def suma(x, i, y):
    m = min(len(x) - i, len(y))
    x[i:i + m] += y[:m]


def dron():
    """El zumbido de uno: dos segundos que se repiten. Dos tonos casi iguales que se persiguen, y algo que respira."""
    t = np.arange(F * 2) / F
    x = sum(np.sin(2 * np.pi * f * k * t) / k ** 1.3 for f in (62., 63.5, 93.) for k in range(1, 9))
    return x * (.75 + .25 * np.sin(2 * np.pi * 1.5 * t)) + pasa(ruido(len(t)), 400, 2200) * (.5 + .5 * np.sin(2 * np.pi * 11 * t)) * .8


def dron_ve():
    """Los ve: tres notas quebradas que suben."""
    t = t_(.6)
    x = np.zeros(len(t))
    for i, f in enumerate((340, 505, 760)):
        u = t_(.3)
        suma(x, int(i * .11 * F), np.sin(2 * np.pi * f * u + 5 * np.sin(2 * np.pi * f * .497 * u) * np.exp(-u * 9)) * np.exp(-u * 11) * np.minimum(1, u / .008))
    return x


def dron_cae():
    t = t_(1.1)
    f = 300 * np.exp(-t * 2.6) + 44
    x = np.sin(2 * np.pi * np.cumsum(f) / F + 2 * np.sin(2 * np.pi * 37 * t)) * np.exp(-t * 2.2) * np.minimum(1, t / .01)
    i = int(.55 * F)
    suma(x, i, golpe_de_chapa(.55, 1.) * 1.4)
    return x


def golpe_de_chapa(dura, v):
    u = t_(dura)
    return v * (sum(np.sin(2 * np.pi * f * u) * np.exp(-u * a) * k for f, a, k in ((187, 16, .8), (413, 20, .5), (731, 28, .35), (1290, 40, .2))) + pasa(ruido(len(u)), 100, 2600) * np.exp(-u * 36) * 1.4)


def chispa():
    t = t_(.45)
    x = np.zeros(len(t))
    for _ in range(16):
        i = int(F * min(.35, az.exponential(.09)))
        u = t_(.03)
        suma(x, i, az.uniform(.4, 1) * pasa(ruido(len(u)), 1800, 11000) * np.exp(-u * 160))
    return x


def mec_pisa():
    """Tres patas y mucho peso: el golpe sordo, la chapa y las piedritas."""
    t = t_(1.)
    x = np.sin(2 * np.pi * (58 * np.exp(-t * 9) + 31) * t) * np.exp(-t * 7) * 1.6 + pasa(ruido(len(t)), 50, 420) * np.exp(-t * 16) * 1.8
    suma(x, 0, golpe_de_chapa(.6, .45))
    return x + pasa(ruido(len(t)), 900, 4200) * np.exp(-np.abs(t - .16) * 22) * .16


def mec_grita():
    """Una voz que fue de alguien, adentro de una caja de metal."""
    t = t_(2.2)
    env = np.minimum(1, t / .12) * np.minimum(1, (2.2 - t) / .7)
    f = 118 + 46 * np.sin(np.pi * np.minimum(1, t / 1.5)) + 5 * np.sin(2 * np.pi * 6.3 * t)
    fase = 2 * np.pi * np.cumsum(f) / F
    voz = sum(np.sin(fase * k + .3 * k) / k ** .7 for k in range(1, 16))
    boca = pasa(voz, 420, 980) * 1.2 + pasa(voz, 1500, 2300) * .6
    y = boca * (.55 + .45 * np.sign(np.sin(2 * np.pi * 43 * t))) + pasa(ruido(len(t)), 700, 3600) * .3
    for d in (.0113, .0171, .0233): # la caja
        n = int(d * F)
        y[n:] += .45 * y[:-n]
    return y * env


def mec_abre():
    t = t_(.95)
    x = pasa(ruido(len(t)), 900, 7000) * np.exp(-t * 5) * np.minimum(1, t / .02) * .7
    suma(x, int(.05 * F), golpe_de_chapa(.7, .9))
    suma(x, int(.34 * F), golpe_de_chapa(.5, .5))
    return x


def mec_golpe():
    """Una bala que rebota en la coraza."""
    t = t_(.5)
    return golpe_de_chapa(.5, .8) + np.sin(2 * np.pi * (2100 - 1500 * t) * t) * np.exp(-t * 14) * .25


def nave():
    """Lo que se siente más que se oye: cuatro segundos que se repiten."""
    t = np.arange(F * 4) / F
    return sum(np.sin(2 * np.pi * f * t + f) * k for f, k in ((38, 1.), (38.5, .9), (57, .6), (76.25, .4), (114, .18))) * (.8 + .2 * np.sin(2 * np.pi * .25 * t)) + pasa(ruido(len(t)), 60, 190) * .25


SONIDOS = {'dron': (dron, .3), 'dron-ve': (dron_ve, .5), 'dron-cae': (dron_cae, .7), 'chispa': (chispa, .5), 'mec-pisa': (mec_pisa, .9), 'mec-grita': (mec_grita, .7), 'mec-abre': (mec_abre, .7), 'mec-golpe': (mec_golpe, .55), 'nave': (nave, .55)}


def sonidos():
    for n, (f, pico) in SONIDOS.items():
        x = f()
        x = (x / np.abs(x).max() * pico * 32767).astype('<i2')
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 's16le', '-ar', str(F), '-ac', '1', '-i', '-', '-c:a', 'libvorbis', '-q:a', '3', f'{D}/sonidos/{n}.ogg'], input=x.tobytes(), check=True)
        print(n, round(len(x) / F, 2), 's')


if __name__ == '__main__':
    if 'sonidos' in sys.argv:
        sonidos()
    m, c, e = hoja('maquinas'), hoja('cap7'), hoja('espe7')
    json.dump({'maquinas': m, 'cap7': c, 'espe7': e, 'anims': {**anims(m), **anims(c), **anims(e)}, 'textos': json.load(open(f'{D}/datos/dialogos-cap7.json'))}, open(f'{D}/datos/cap7.json', 'w'), ensure_ascii=False, separators=(',', ':'))
