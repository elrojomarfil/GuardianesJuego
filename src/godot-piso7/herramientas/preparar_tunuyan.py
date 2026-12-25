"""Lo que usa Godot en Tunuyán, la misión escondida del Cap. 2, además de los modelos: las hojas tunuyan y caballo recortadas (arte/), los cuadros y los
diálogos (datos/cap8.json; los diálogos se escriben en datos/dialogos-tunuyan.json) y los sonidos provisorios, sintetizados como los de preparar_cap5.py.
   sh tools/arte/tunuyan.sh, python3 tools/arte/sprites25.py tunuyan caballo  y después  python3 herramientas/preparar_tunuyan.py [sonidos] [grabados carpeta]"""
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


SONIDOS = {'martillo-0': (martillo, .7), 'martillo-1': (martillo, .62), 'fuego': (fuego, .5)}
# Los del caballo son grabaciones de Cris (caballo camina, trota, galope, resopla, relincha y se asusta). De cada una: hasta dónde sube y qué pedazos se
# usan, en segundos. Del paso y del trote, un casco por toma; del galope, la pisada entera. No llevan ningún efecto: se cortan y se les iguala el volumen.
GRABADOS = {
    'casco-camina': ('camina', .6, [(.107, .19), (.725, .137), (.867, .119), (.991, .117), (1.113, .154), (1.691, .138), (1.916, .12), (2.419, .117)]),
    'casco-trota': ('trota', .65, [(1.824, .27), (2.106, .2), (2.31, .27), (2.597, .22), (2.827, .24), (3.083, .185), (3.825, .24), (4.083, .22)]),
    'casco-galopa': ('galope', .75, [(1.106, .48), (3.118, .5), (3.67, .47), (4.171, .48), (5.147, .5), (6.208, .5)]),
    'bufido': ('resopla', .6, [(.2, .56), (1.62, .48), (4.96, .6), (7.78, .64), (9.36, .5)]),
    'relincho': ('relincha', .8, [(0, 2.25)]),
    'caballo-asustado': ('asusta', .8, [(1.22, 1.7), (2.98, 1.85)])}


def guarda(n, x, pico):
    x = (x / np.abs(x).max() * pico * 32767).astype('<i2')
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 's16le', '-ar', str(F), '-ac', '1', '-i', '-', '-c:a', 'libvorbis', '-q:a', '3', f'{D}/sonidos/{n}.ogg'], input=x.tobytes(), check=True)
    print(n, round(len(x) / F, 2), 's')


def sonidos():
    for n, (f, pico) in SONIDOS.items():
        guarda(n, f(), pico)


def grabados(carpeta):
    for n, (de, pico, tomas) in GRABADOS.items():
        a = np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', f'{carpeta}/{de}.mp3', '-f', 's16le', '-ar', str(F), '-ac', '1', '-'], capture_output=True, check=True).stdout, '<i2') / 32768
        for i, (desde, dura) in enumerate(tomas):
            x = a[int(desde * F):int((desde + dura) * F)].copy()
            e, s = min(int(.002 * F), len(x) // 4), int(min(.12, dura * .3) * F)
            x[:e] *= np.linspace(0, 1, e); x[-s:] *= np.linspace(1, 0, s) ** 1.5
            guarda(n if len(tomas) == 1 else f'{n}-{i}', x, pico)


if __name__ == '__main__':
    if 'sonidos' in sys.argv:
        sonidos()
    if 'grabados' in sys.argv: # grabados carpeta: ahí están los mp3 de Cris
        grabados(sys.argv[sys.argv.index('grabados') + 1])
    v, c = hoja('tunuyan'), hoja_caballo()
    json.dump({'tunuyan': v, 'caballo': c, 'anims': {**anims(v), **anims(c)}, 'textos': json.load(open(f'{D}/datos/dialogos-tunuyan.json'))}, open(f'{D}/datos/cap8.json', 'w'), ensure_ascii=False, separators=(',', ':'))
