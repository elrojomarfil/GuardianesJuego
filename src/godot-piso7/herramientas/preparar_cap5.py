"""Lo que usa Godot en el Cap. 5 además de los modelos: las hojas cap5 y fal recortadas (arte/), dónde queda cada cuadro y los diálogos
(datos/cap5.json; los diálogos se escriben en datos/dialogos-cap5.json), la foto que muestra Clara y los sonidos provisorios.
Los sonidos de acá son sintetizados hasta que haya grabaciones: para cambiar uno alcanza con pisar su .ogg y sacarlo de la lista.
   python3 tools/arte/sprites25.py cap5 fal  y después  python3 herramientas/preparar_cap5.py [sonidos]"""
import re, json, os, subprocess, sys
import numpy as np
from PIL import Image
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'); R = os.path.join(D, '..', '..')

def hoja(nombre):
    """Color y relieve en la misma posición, sin repetir los cuadros iguales."""
    fr = {k: tuple(v['frame'][q] for q in 'xywh') for k, v in json.load(open(f'{R}/arte/{nombre}.json'))['frames'].items()}
    A, N = (Image.open(f'{R}/arte/25/{nombre}{s}.png').convert('RGBA') for s in ('', '-n')); W = 1024; x = y = h = 0; vis, out, put = {}, {}, []
    for k in sorted(fr, key=lambda k: (-fr[k][3], fr[k][1], fr[k][0])):
        fx, fy, w, hh = fr[k]; b = (w, hh, A.crop((fx, fy, fx + w, fy + hh)).tobytes())
        if b not in vis:
            if x + w + 1 > W: x = 0; y += h + 1; h = 0
            vis[b] = (x, y); put.append((fx, fy, w, hh, x, y)); x += w + 1; h = max(h, hh)
        out[k] = [*vis[b], w, hh]
    for im, s in ((A, ''), (N, '-n')):
        o = Image.new('RGBA', (W, y + h))
        for fx, fy, w, hh, px, py in put: o.paste(im.crop((fx, fy, fx + w, fy + hh)), (px, py))
        o.save(f'{D}/arte/{nombre}{s}.png')
    print(nombre, W, y + h, len(out), 'cuadros,', len(put), 'distintos'); return out

# cuántos cuadros por segundo va cada una; cuántos tiene se cuenta en la hoja
FPS = {'quieto': 5, 'habla': 5, 'corre': 20, 'camina': 12, 'lleva': 12, 'llevaq': 5, 'atiende': 6, 'da': 5, 'maneja': 6, 'mira': 6, 'foto': 4, 'asustada': 8, 'agacha': 12, 'esconde': 6, 'forcejea': 12, 'tose': 8, 'mueve': 8, 'levanta': 9,
       'camilla': 3, 'pega': 15, 'alerta': 7, 'avanza': 13, 'apunta': 4, 'dispara': 18, 'radio': 5, 'caja': 12, 'anota': 5, 'llevaat': 12, 'mazo': 9, 'sentada': 4, 'grune': 12, 'ladra': 12, 'miedo': 9, 'sentado': 5, 'huele': 8}
PROPIO = {'clara_camina': 10, 'clara_corre': 16, 'perro_quieto': 6, 'perro_sentado': 5, 'vecino_sentado': 4} # el paso del perro sale de lo que avanza (perro.gd)
def anims(fr):
    n = {}
    for k in fr:
        a, _, i = k.rpartition('_')
        if i.isdigit(): n[a] = max(n.get(a, 0), int(i) + 1)
    return {a: [c, PROPIO.get(a, FPS.get(a.split('_')[-1], 3))] for a, c in n.items()}

def foto():
    """La foto de Espe: el vestido verde y la vincha roja. Se muestra al doble, como la de Espe en el placard."""
    c = json.load(open(f'{D}/datos/cuadros.json'))['espe']['espe_quieto_0']; e = Image.open(f'{D}/arte/espe.png').convert('RGBA').crop((c[0], c[1], c[0] + c[2], c[1] + c[3]))
    o = Image.new('RGBA', (64, 74), (0, 0, 0, 0)); p = Image.new('RGBA', (60, 70), (226, 220, 200, 255)); a = np.zeros((52, 52, 4), 'u1'); a[..., 3] = 255
    a[:34, :, :3] = (150, 188, 204); a[34:, :, :3] = (106, 140, 74); a[20:34, 30:, :3] = (196, 170, 132); a[24:34, 38:44, :3] = (110, 74, 50); a[18:20, 28:, :3] = (150, 84, 60); a[36::5, ::7, :3] = (126, 160, 86); a[:6, 6:15, :3] = (236, 226, 190)
    q = Image.fromarray(a); q.alpha_composite(e, ((52 - e.width) // 2 - 4, 50 - e.height)); p.paste(q, (4, 4)); v = np.asarray(p).astype(float); v[..., :3] = v[..., :3] * (1.02, .97, .86); p = Image.fromarray(v.clip(0, 255).astype('u1'))
    for x, y in ((56, 60), (57, 59), (58, 58), (59, 57), (2, 66), (3, 67)): p.putpixel((x, y), (184, 172, 146, 255)) # doblada en la punta
    s = Image.new('RGBA', (60, 70), (0, 0, 0, 120)); o.paste(s, (3, 4)); o.paste(p, (1, 1)); o.save(f'{D}/arte/foto-espe.png')

# ---------- los sonidos provisorios ----------
F = 44100; az = np.random.default_rng(5); t_ = lambda s: np.arange(int(F * s)) / F; ruido = lambda n: az.uniform(-1, 1, n)
def pasa(x, lo, hi):
    f = np.fft.rfft(x); q = np.fft.rfftfreq(len(x), 1 / F); return np.fft.irfft(f / (1 + (q / hi) ** 4) * (1 - 1 / (1 + (q / max(lo, 1)) ** 4)), len(x))
def sierra(f, n): p = np.cumsum(np.broadcast_to(f, n)) / F; return 2 * (p % 1) - 1
def ladra(base, dura):
    t = t_(dura); u = t / dura; f = base * (.72 + .55 * np.sin(np.pi * u ** .6)) * (1 + .02 * np.sin(t * 380)); x = sierra(f, len(t)) * .7 + ruido(len(t)) * .5; y = pasa(x, 380, 900) * 1.1 + pasa(x, 1100, 2200) * .7 + pasa(x, 90, 300) * .5
    return y * np.minimum(1, t / .008) * (1 - u) ** .8
def con_silencio(*l): return np.concatenate([np.zeros(int(F * q)) if isinstance(q, float) else q for q in l])
def grune():
    t = t_(1.7); f = 74 + 9 * np.sin(t * 5) + ruido(len(t)) * 14; x = sierra(f, len(t)) * (.6 + .4 * np.sign(np.sin(2 * np.pi * 27 * t + np.sin(t * 9)))) + ruido(len(t)) * .25; return (pasa(x, 60, 420) + pasa(x, 700, 1500) * .35) * np.sin(np.pi * t / 1.7) ** .5
def fal():
    t = t_(1.5); n = len(t); return np.tanh((ruido(n) * np.exp(-t * 42) * 1.7 + pasa(ruido(n), 40, 260) * np.exp(-t * 13) * 5 + np.sin(2 * np.pi * (95 * np.exp(-t * 9) + 38) * t) * np.exp(-t * 15) * 1.3 + pasa(ruido(n), 150, 1700) * np.exp(-t * 4.2) * .55) * 1.6)
def trompeta():
    t = t_(8.5); n = len(t); x = np.zeros(n)
    for f, a in ((49, 1), (73.4, .8), (98, .75), (98.7, .5), (146.8, .4), (196, .18)): x += a * sierra(f * (1 + .035 * np.exp(-t * 1.1) + .004 * np.sin(t * (1.1 + a))), n)
    sube = 180 + 900 * np.sin(np.pi * np.clip(t / 8.5, 0, 1)) ** 2; ab = pasa(x, 30, 300) * (1 - (sube - 180) / 900) + pasa(x, 40, 1100) * (sube - 180) / 900; return ab * np.minimum(1, t / 1.4) * np.minimum(1, (8.5 - t) / 2.6) * (1 + .12 * np.sin(t * 7))
def campana(f0, dura):
    t = t_(dura); return sum(a * np.sin(2 * np.pi * f0 * q * t + q) * np.exp(-t * d) for q, a, d in ((.5, .6, .5), (1, 1, .8), (1.19, .7, 1.1), (1.5, .45, 1.5), (2, .6, 1.7), (2.74, .32, 2.6), (3.76, .2, 4), (5.4, .1, 7))) * np.minimum(1, t / .003)
def motor():
    n = F * 2; t = np.arange(n) / F; x = sum(a * np.sin(2 * np.pi * 26 * k * t + k * k) for k, a in ((1, .7), (2, 1), (3, .5), (4, .7), (6, .3), (8, .22), (11, .12))); g = ruido(n); return np.tanh(x * .8) + pasa(g, 80, 900) * (.4 + .3 * np.sin(2 * np.pi * 52 * t)) * .8 # justo dos segundos: se repite sin que se note
def choque():
    t = t_(2.6); n = len(t); x = np.tanh(pasa(ruido(n), 30, 500) * np.exp(-t * 7) * 6) + ruido(n) * np.exp(-t * 20)
    for f, a, d in ((213, .5, 6), (347, .4, 7), (561, .35, 9), (907, .25, 12)): x += a * np.sin(2 * np.pi * f * t + 3 * np.sin(t * 40)) * np.exp(-t * d)
    for _ in range(34): i = int(F * (.12 + az.exponential(.32))); f = az.uniform(2400, 7600); m = min(n - i, 5000); x[i:i + max(0, m)] += .16 * np.sin(2 * np.pi * f * t[:max(0, m)]) * np.exp(-t[:max(0, m)] * 60) if m > 0 else 0
    return x
def arrastre():
    t = t_(3.4); return pasa(ruido(len(t)), 70, 520) * np.clip(np.sin(t * 5.4) * 1.4, 0, 1) ** .7 * np.minimum(1, (3.4 - t) / .6)
def lona():
    t = t_(1.1); return pasa(ruido(len(t)), 250, 2600) * (np.exp(-((t - .18) / .1) ** 2) + .7 * np.exp(-((t - .52) / .13) ** 2) + .3 * np.exp(-((t - .85) / .1) ** 2))
SONIDOS = {'perro-ladra-0': (lambda: con_silencio(ladra(430, .17), .16, ladra(400, .19)), .5), 'perro-ladra-1': (lambda: ladra(385, .22), .5), 'perro-ladra-2': (lambda: con_silencio(ladra(450, .14), .1, ladra(440, .15), .13, ladra(400, .2)), .5), 'perro-grune': (grune, .45),
    'fal': (fal, .85), 'trompeta': (trompeta, .7), 'campana': (lambda: campana(196, 5.5), .5), 'auto-motor': (motor, .35), 'choque': (choque, .85), 'arrastre': (arrastre, .4), 'lona': (lona, .4)}
def sonidos():
    for n, (f, pico) in SONIDOS.items():
        x = f(); x = (x / np.abs(x).max() * pico * 32767).astype('<i2'); subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 's16le', '-ar', str(F), '-ac', '1', '-i', '-', '-c:a', 'libvorbis', '-q:a', '3', f'{D}/sonidos/{n}.ogg'], input=x.tobytes(), check=True); print(n, round(len(x) / F, 2), 's')

if __name__ == '__main__':
    if 'sonidos' in sys.argv: sonidos()
    c, f = hoja('cap5'), {re.sub('fal_', '_fal_', k): v for k, v in hoja('fal').items()}; foto()
    for n, k, (x, y) in (('chofer', 'chofer_maneja_0', (14, 13)), ('chofer_mira', 'chofer_mira_0', (12, 11)), ('pibe', 'pibe_quieto_0', (13, 7)), ('voluntaria', 'voluntaria_quieto_0', (13, 7))): # las cabezas que se ven por las ventanillas del auto
        c['ventana_' + n] = [c[k][0] + x, c[k][1] + y, 14, 11]
    json.dump({'cap5': c, 'fal': f, 'anims': anims(c), 'boca': {'tomero_' + k: v for k, v in json.load(open(f'{R}/arte/fal-boca.json')).items()}, 'textos': json.load(open(f'{D}/datos/dialogos-cap5.json'))}, open(f'{D}/datos/cap5.json', 'w'), ensure_ascii=False, separators=(',', ':'))
