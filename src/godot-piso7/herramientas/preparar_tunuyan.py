"""Lo que usa Godot en Tunuyán, la misión escondida del Cap. 2, además de los modelos: las hojas tunuyan y caballo recortadas (arte/), los cuadros y los
diálogos (datos/cap8.json; los diálogos se escriben en datos/dialogos-tunuyan.json) y los sonidos provisorios, sintetizados como los de preparar_cap5.py.
   sh tools/arte/tunuyan.sh, python3 tools/arte/sprites25.py tunuyan caballo  y después  python3 herramientas/preparar_tunuyan.py [sonidos]"""
import json, subprocess, sys
import numpy as np
from PIL import Image
from preparar_cap5 import D, F, R, hoja, pasa, ruido, t_

FPS = {'quieto': 5, 'habla': 6, 'camina': 11, 'corre': 16, 'come': 6, 'martilla': 12, 'mira': 5, 'agita': 10, 'tapa': 9, 'da': 5, 'senala': 5, 'pega': 15, 'alerta': 7, 'avanza': 13, 'forcejea': 12, 'caballito': 5, 'duerme': 3}
# lo del caballo; arriba del caballo, el paso, el salto y la vuelta los marca pueblo.gd según lo que avanza
FPS |= {p + k: v for p in ('', 'm') for k, v in {'quieto': 6, 'agacha': 7, 'cabecea': 11, 'mira': 6, 'trota': 16, 'galopa': 18, 'encabrita': 10, 'gira': 16}.items() if p or k not in ('quieto', 'mira')}
PROPIO = {'zaino_quieto': 6, 'zaino_come': 5, 'caballo_quieto': 6, 'caballo_mira': 6, 'caballo_come': 5, 'tunene_corre': 18}


def hoja_caballo():
    """La hoja del caballo, sin el aire de alrededor: cada cuadro guarda x, y, ancho, alto, cuánto se corrió el medio y cuánto aire tenía abajo (gente.gd)."""
    fr = {k: tuple(v['frame'][q] for q in 'xywh') for k, v in json.load(open(f'{R}/arte/caballo.json'))['frames'].items()}
    A, N = (Image.open(f'{R}/arte/25/caballo{s}.png').convert('RGBA') for s in ('', '-n'))
    c, vis, out, W, x, y, h = {}, {}, {}, 1024, 0, 0, 0
    for k, (fx, fy, w, hh) in fr.items():
        a, b, d, e = A.crop((fx, fy, fx + w, fy + hh)).getchannel('A').getbbox()
        a -= (a + d - w) % 2 # que el medio caiga en un píxel entero
        c[k] = (fx + a, fy + b, d - a, e - b, (a + d - w) // 2, hh - e) if 'caballo_' in k or 'zaino_' in k or '_m' in k else (fx, fy, w, hh)
    for k in sorted(c, key=lambda k: (-c[k][3], k)):
        fx, fy, w, hh = c[k][:4]
        b = (w, hh, A.crop((fx, fy, fx + w, fy + hh)).tobytes())
        if b not in vis:
            if x + w + 1 > W:
                x, y, h = 0, y + h + 1, 0
            vis[b] = (x, y, fx, fy); x += w + 1; h = max(h, hh)
        out[k] = [*vis[b][:2], *c[k][2:]]
    for im, s in ((A, ''), (N, '-n')):
        o = Image.new('RGBA', (W, y + h))
        for (w, hh, _), (px, py, fx, fy) in vis.items():
            o.paste(im.crop((fx, fy, fx + w, fy + hh)), (px, py))
        o.save(f'{D}/arte/caballo{s}.png')
    print('caballo', W, y + h, len(out), 'cuadros,', len(vis), 'distintos')
    return out


def anims(fr):
    n = {}
    for k in fr:
        a, _, i = k.rpartition('_')
        if i.isdigit():
            n[a] = max(n.get(a, 0), int(i) + 1)
    return {a: [c, PROPIO.get(a, FPS.get(a.split('_')[-1], 3))] for a, c in n.items()}


az = np.random.default_rng(8)


def suma(x, i, y):
    m = min(len(x) - i, len(y))
    x[i:i + m] += y[:m]


def casco():
    """Un casco en la tierra: el golpe sordo y la tierra que salta."""
    t = t_(.24)
    tono, brillo = az.uniform(82, 104), az.uniform(.7, 1.1)
    return np.sin(2 * np.pi * (tono * np.exp(-t * 18) + 48) * t) * np.exp(-t * 30) * 1.5 + pasa(ruido(len(t)), 300, 1500) * np.exp(-t * 52) * brillo + pasa(ruido(len(t)), 1800, 5200) * np.exp(-np.abs(t - .05) * 60) * .16


def garganta(f, dura, formantes, aire):
    """Una voz de animal: un tono que sigue la curva f, pasado por la boca."""
    fase = 2 * np.pi * np.cumsum(f) / F
    v = sum(np.sin(fase * k) / k ** .8 for k in range(1, 14))
    return sum(pasa(v, a, b) * g for a, b, g in formantes) + pasa(ruido(len(f)), 900, 4200) * aire


def relincho():
    t = t_(1.7)
    k = t / 1.7
    f = np.interp(k, [0, .12, .3, 1], [480, 980, 860, 330]) * (1 + .09 * np.sin(2 * np.pi * (9 + 4 * k) * t) * np.minimum(1, k * 5))
    env = np.minimum(1, t / .05) * np.minimum(1, (1.7 - t) / .5) * (.65 + .35 * np.sin(2 * np.pi * (9 + 4 * k) * t))
    return garganta(f, 1.7, ((500, 1300, 1.), (1700, 3000, .6)), .3) * env


def bufido():
    """El aire por la nariz, con los labios que tiemblan."""
    t = t_(.75)
    return pasa(ruido(len(t)), 180, 1900) * np.minimum(1, t / .03) * np.exp(-t * 4.6) * (.5 + .5 * np.sin(2 * np.pi * (31 - 14 * t) * t)) * 2


def martillo():
    """Un golpe de martillo en un clavo, y la madera que contesta."""
    t = t_(.3)
    clavo = sum(np.sin(2 * np.pi * f * t) * np.exp(-t * a) * g for f, a, g in ((2350, 60, .4), (3720, 80, .25), (5200, 110, .12)))
    return clavo + sum(np.sin(2 * np.pi * f * t) * np.exp(-t * a) * g for f, a, g in ((168, 28, 1.), (312, 36, .6), (540, 48, .35))) + pasa(ruido(len(t)), 500, 6000) * np.exp(-t * 130)


def fuego():
    """El hogar prendido: tres segundos que se repiten. El soplido bajo y los chasquidos."""
    n = F * 3
    t = np.arange(n) / F
    x = pasa(ruido(n), 60, 420) * (.8 + .2 * np.sin(2 * np.pi * t / 3) * np.sin(2 * np.pi * t * 5 / 3))
    x = x * .5
    for _ in range(34):
        u = t_(.03)
        c = pasa(ruido(len(u)), 1200, 8000) * np.exp(-u * az.uniform(120, 320)) * az.exponential(.8)
        suma(x, int(az.uniform(0, n - len(u))), c)
    return x


SONIDOS = {**{f'casco-{i}': (casco, .7) for i in range(4)}, 'relincho': (relincho, .7), 'bufido': (bufido, .6), 'martillo-0': (martillo, .7), 'martillo-1': (martillo, .62), 'fuego': (fuego, .5)}


def sonidos():
    for n, (f, pico) in SONIDOS.items():
        x = f()
        x = (x / np.abs(x).max() * pico * 32767).astype('<i2')
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 's16le', '-ar', str(F), '-ac', '1', '-i', '-', '-c:a', 'libvorbis', '-q:a', '3', f'{D}/sonidos/{n}.ogg'], input=x.tobytes(), check=True)
        print(n, round(len(x) / F, 2), 's')


if __name__ == '__main__':
    if 'sonidos' in sys.argv:
        sonidos()
    v, c = hoja('tunuyan'), hoja_caballo()
    json.dump({'tunuyan': v, 'caballo': c, 'anims': {**anims(v), **anims(c)}, 'textos': json.load(open(f'{D}/datos/dialogos-tunuyan.json'))}, open(f'{D}/datos/cap8.json', 'w'), ensure_ascii=False, separators=(',', ':'))
