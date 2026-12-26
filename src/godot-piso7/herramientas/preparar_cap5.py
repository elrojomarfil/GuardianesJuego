"""Lo que usa Godot en el Cap. 5 además de los modelos: las hojas cap5 y fal recortadas (arte/), dónde queda cada cuadro y los diálogos
(datos/cap5.json; los diálogos se escriben en datos/dialogos-cap5.json), la foto que muestra Clara y los sonidos provisorios.
Los sonidos de acá son sintetizados hasta que haya grabaciones: para cambiar uno alcanza con pisar su .ogg y sacarlo de la lista.
   python3 tools/arte/sprites25.py cap5 fal  y después  python3 herramientas/preparar_cap5.py [sonidos]"""
import re, json, os, subprocess, sys
import numpy as np
from PIL import Image, ImageDraw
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
       'camilla': 3, 'pega': 15, 'alerta': 7, 'avanza': 13, 'apunta': 4, 'dispara': 18, 'radio': 5, 'caja': 12, 'anota': 5, 'llevaat': 12, 'mazo': 9, 'sentada': 4, 'grune': 12, 'ladra': 12, 'miedo': 9, 'sentado': 5, 'huele': 8, 'muerde': 13, 'cuelga': 13, 'salta': 14, 'perropierna': 13, 'perrobrazo': 13, 'para': 11, 'sujeta': 11}
PROPIO = {'clara_camina': 10, 'clara_corre': 16, 'perro_quieto': 6, 'perro_frena': 16, 'perro_sacude': 20, 'perro_juega': 14, 'perro_echado': 5, 'perro_escarba': 16, 'perro_cae': 9, 'perro_mimo': 9, 'perro_sentado': 5, 'vecino_sentado': 4} # el paso del perro sale de lo que avanza (perro.gd)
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

# De espaldas, que es como se los ve en el televisor y en la foto de los negocios.
ESPALDAS = {'tomero': """
.....hhhhhh.....
....hHHHHHHh....
....rrrrrrrr....
.hhHhhhhhhhhHhh.
..HHHHHHHHHHHH..
.....pppppp.....
.....pppppp.....
......ssss......
....rrrrrrrr....
...jjjjjjjjjj...
..jjmmmmmmmmjj..
..jMmmmmmmmmMj..
..jMmmmmmmmmMj..
..jMMMMMMMMMMj..
..jMmmmmmmmmMj..
..jMmmMMMMmmMj..
..jMmmMmmMmmMj..
..jMmmMMMMmmMj..
..JMMmmmmmmMMJ..
..s.MMMMMMMM.s..
....nnnnnnnn....
....nnnnnnnn....
....nnnNNnnn....
....nnn..nnn....
....nnn..nnn....
....nNn..nNn....
....nNn..nNn....
....bbb..bbb....
...bbbb..bbbb...""", 'clara': """
.....cccccc.....
....cccccccc....
....CccccccC....
....cCcccccc....
....cCccccCc....
....cCccccCc....
.....CccccC.....
.....vvvvvv.....
....vvvvvvvv....
...vvVvvvvVvv...
...vvVvvvvVvv...
...vV.vvvv.Vv...
...vV.vvvv.Vv...
...ss.ffff.ss...
.....ffffff.....
.....fFffFf.....
....ffFffFff....
....ffFffFff....
....FFFFFFFF....
.....ss..ss.....
.....ss..ss.....
.....ss..ss.....
.....zz..zz.....
.....zz..zz.....""", 'perro': """
...d...d..
..dDdddDd.
..ddddddd.
..DdddddD.
.ddddddddd
.ddddddddd
.dddDDdddd
.ddddddddd
.DdddddddD
..dd...dd.
.ddd...ddd"""}
TINTAS = dict(h=(215, 174, 103), H=(151, 112, 60), r=(150, 44, 36), p=(58, 38, 28), s=(201, 140, 98), j=(138, 134, 86), J=(74, 73, 48), m=(122, 86, 48), M=(78, 50, 28), n=(50, 76, 112), N=(26, 46, 78), b=(38, 24, 20),
    c=(162, 115, 71), C=(110, 72, 42), v=(126, 78, 86), V=(94, 58, 64), f=(174, 200, 203), F=(146, 175, 183), z=(230, 224, 208), d=(92, 54, 32), D=(58, 32, 20))
def espaldas(quien, cuero=False):
    l = ESPALDAS[quien].strip().split('\n'); i = Image.new('RGBA', (len(l[0]), len(l))); k = {**TINTAS, **(dict(j=(107, 78, 67), J=(62, 42, 36)) if cuero else {})}
    [i.putpixel((x, y), k[q] + (255,)) for y, f in enumerate(l) for x, q in enumerate(f) if q != '.']; return i
def tele():
    """arte/tele-cap5.png: el negocio visto desde atrás (46 x 36) y, abajo, lo que se le pone encima: Tomero parado y en dos pasos, con la campera de lona y la de cuero, y el otro."""
    o = Image.new('RGBA', (108, 104)); f = np.zeros((36, 46, 4), 'u1'); f[..., 3] = 255; f[:26, :, :3] = (58, 66, 72); f[26:, :, :3] = (96, 98, 94); f[26:, ::6, :3] = (74, 76, 74); f[30, :, :3] = (74, 76, 74)
    for a in (2, 31): # los estantes, y en el medio el televisor prendido
        f[5:26, a:a + 13, :3] = (34, 38, 44)
        for y in (6, 13, 20): f[y:y + 5, a + 1:a + 6, :3] = f[y:y + 5, a + 7:a + 12, :3] = (84, 58, 40); f[y + 1:y + 4, a + 2:a + 5, :3] = f[y + 1:y + 4, a + 8:a + 11, :3] = (28, 34, 40)
    f[10:19, 18:29, :3] = (64, 44, 32); f[11:18, 19:27, :3] = (196, 214, 214); f[19:27, 18:29, :3] = (78, 52, 36); o.paste(Image.fromarray(f), (0, 0))
    for c in (0, 1):
        t = espaldas('tomero', c); W, H = t.size
        for i in range(3): # en cada paso, una pierna más corta
            q = t.copy()
            if i: x0 = 3 if i == 1 else 9; pie = q.crop((x0, H - 5, x0 + 5, H)); q.paste((0, 0, 0, 0), (x0, H - 6, x0 + 5, H)); q.paste(pie, (x0, H - 7))
            o.paste(q, (i * 16, 38 + c * 32))
    s = np.zeros((44, 16, 4), 'u1') # flaco y muy alto: le falta detalle a propósito
    for y in range(44): m = 3 if y < 8 else 1 if y < 10 else 5 if y < 26 else 4; s[y, 8 - m:8 + m] = (10, 12, 14, 255)
    s[10:32, 1:3] = s[10:32, 13:15] = (10, 12, 14, 255); s[28:, 7:9] = 0; o.paste(Image.fromarray(s), (60, 38)); o.save(f'{D}/arte/tele-cap5.png')
def manana():
    """arte/foto-manana.png: los tres de espaldas frente a una iglesia, todavía húmeda. Es de un lugar al que no llegaron."""
    o = Image.new('RGBA', (64, 74), (0, 0, 0, 0)); p = Image.new('RGBA', (60, 70), (230, 224, 210, 255)); a = Image.new('RGBA', (52, 52), (168, 150, 158, 255)); d = ImageDraw.Draw(a); r = lambda x, y, w, h, k: d.rectangle((x, y, x + w - 1, y + h - 1), fill=k)
    r(0, 0, 52, 14, (120, 116, 148)); r(0, 14, 52, 10, (188, 156, 156)); M_, S_ = (150, 122, 100), (112, 86, 74); r(10, 12, 32, 28, M_); d.polygon([(10, 12), (26, 4), (41, 12)], fill=M_); [(r(x, 2, 8, 38, M_), r(x, 2, 8, 1, (190, 162, 134)), r(x + 2, 6, 4, 6, S_), d.polygon([(x, 2), (x + 4, -5), (x + 8, 2)], fill=S_)) for x in (6, 38)]
    r(22, 24, 8, 16, (40, 28, 30)); d.ellipse((22, 20, 29, 28), fill=(40, 28, 30)); d.ellipse((23, 11, 28, 16), fill=(70, 60, 80)); r(14, 26, 4, 8, S_); r(34, 26, 4, 8, S_); r(0, 40, 52, 12, (120, 108, 106)); [r(x, 43, 6, 1, (98, 88, 90)) for x in range(1, 52, 9)]
    for n, x in (('tomero', 13), ('clara', 29), ('perro', 4)): q = espaldas(n); a.alpha_composite(q, (x, 51 - q.height))
    v = np.asarray(a).astype(float); g = v[..., :3].mean(2, keepdims=True); v[..., :3] = (v[..., :3] * .72 + g * .28) * (1.04, .95, .9); p.paste(Image.fromarray(v.clip(0, 255).astype('u1')), (4, 4)); s = Image.new('RGBA', (60, 70), (0, 0, 0, 120)); o.paste(s, (3, 4)); o.paste(p, (1, 1)); [o.putpixel((x, y), (176, 190, 196, 255)) for x, y in ((9, 66), (10, 67), (10, 68), (40, 64), (40, 65))]; o.save(f'{D}/arte/foto-manana.png')

# ---------- los sonidos provisorios (los del perro son grabaciones de Cris: perro-ladra, perro-torea, con gruñido, y perro-grune) ----------
F = 44100; az = np.random.default_rng(5); t_ = lambda s: np.arange(int(F * s)) / F; ruido = lambda n: az.uniform(-1, 1, n)
def pasa(x, lo, hi):
    f = np.fft.rfft(x); q = np.fft.rfftfreq(len(x), 1 / F); return np.fft.irfft(f / (1 + (q / hi) ** 4) * (1 - 1 / (1 + (q / max(lo, 1)) ** 4)), len(x))
def sierra(f, n): p = np.cumsum(np.broadcast_to(f, n)) / F; return 2 * (p % 1) - 1
def fal():
    t = t_(1.5); n = len(t); return np.tanh((ruido(n) * np.exp(-t * 42) * 1.7 + pasa(ruido(n), 40, 260) * np.exp(-t * 13) * 5 + np.sin(2 * np.pi * (95 * np.exp(-t * 9) + 38) * t) * np.exp(-t * 15) * 1.3 + pasa(ruido(n), 150, 1700) * np.exp(-t * 4.2) * .55) * 1.6)
def silbido(): # Tomero le silba al perro: dos notas, la segunda sube
    t = t_(.42); f = np.where(t < .15, 1900 - 500 * t, np.where(t < .2, 0, 1750 + 3200 * (t - .2))); return (np.sin(2 * np.pi * np.cumsum(f) / F) + .06 * pasa(ruido(len(t)), 1500, 5000)) * np.where(t < .15, np.sin(np.pi * np.clip(t / .15, 0, 1)), np.sin(np.pi * np.clip((t - .2) / .22, 0, 1))) ** .5
def trompeta():
    t = t_(8.5); n = len(t); x = np.zeros(n)
    for f, a in ((49, 1), (73.4, .8), (98, .75), (98.7, .5), (146.8, .4), (196, .18)): x += a * sierra(f * (1 + .035 * np.exp(-t * 1.1) + .004 * np.sin(t * (1.1 + a))), n)
    sube = 180 + 900 * np.sin(np.pi * np.clip(t / 8.5, 0, 1)) ** 2; ab = pasa(x, 30, 300) * (1 - (sube - 180) / 900) + pasa(x, 40, 1100) * (sube - 180) / 900; return ab * np.minimum(1, t / 1.4) * np.minimum(1, (8.5 - t) / 2.6) * (1 + .12 * np.sin(t * 7))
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
def tictac():
    t = t_(1.); x = np.zeros(len(t))
    for a, f, v in ((0., 2100, 1.), (.5, 1500, .8)): i = int(a * F); u = t[:len(t) - i]; x[i:] += v * (np.sin(2 * np.pi * f * u) * np.exp(-u * 160) + np.sin(2 * np.pi * f * .23 * u) * np.exp(-u * 60) * .7)
    return x
def corta(): # una ida y vuelta de la sierra sobre el caño
    t = t_(.62); g = lambda a, b: np.clip((t - a) / .03, 0, 1) * np.clip((b - t) / .05, 0, 1); d = .6 + .4 * np.sign(np.sin(2 * np.pi * 62 * t))
    return pasa(ruido(len(t)), 1400, 5200) * d * (g(.02, .3) + .55 * g(.34, .6)) + .12 * np.sin(2 * np.pi * 1850 * t) * g(.02, .3)
def estatica(): t = t_(2.); return pasa(ruido(len(t)), 900, 7000) * (.8 + .2 * np.sign(np.sin(2 * np.pi * 7 * t))) + .25 * sierra(50, len(t))
SONIDOS = {'fal': (fal, .85), 'trompeta': (trompeta, .7), 'auto-motor': (motor, .35), 'choque': (choque, .85), 'arrastre': (arrastre, .4), 'lona': (lona, .4), 'tictac': (tictac, .5), 'estatica': (estatica, .3), 'silbido': (silbido, .4), 'sierra-corta': (corta, .4)}
CAMPANADAS = (.75, 3.75, 6.75) ## dónde empieza cada una en la grabación de Cris (campanasiglesia.mp3): son tres, cada 3 segundos
def campanas(ruta):
    """Cada campanada por separado, para que suenen cuando Josefa tira de la soga. Entre 270 y 680 Hz la campana no tiene nada: ahí solo hay ruidos del lugar, y se sacan."""
    a = np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', ruta, '-f', 's16le', '-ar', str(F), '-ac', '1', '-'], capture_output=True, check=True).stdout, '<i2') / 32768
    e = np.fft.rfft(a); f = np.fft.rfftfreq(len(a), 1 / F); e *= 1 - np.clip((f - 270) / 30, 0, 1) * np.clip((680 - f) / 30, 0, 1); a = np.fft.irfft(e, len(a))
    for i, desde in enumerate(CAMPANADAS):
        x = a[int(desde * F):int((desde + 2.88) * F)].copy(); n = int(.006 * F); x[:n] *= np.linspace(0, 1, n); n = int(1.3 * F); x[-n:] *= np.linspace(1, 0, n) ** 1.5
        x = (x / np.abs(x).max() * .55 * 32767).astype('<i2'); subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 's16le', '-ar', str(F), '-ac', '1', '-i', '-', '-c:a', 'libvorbis', '-q:a', '5', f'{D}/sonidos/campana-{i}.ogg'], input=x.tobytes(), check=True); print('campana', i, round(len(x) / F, 2), 's')
def sonidos():
    for n, (f, pico) in SONIDOS.items():
        if sys.argv[2:] and n not in sys.argv[2:]: continue # sonidos silbido: solo ese
        x = f(); x = (x / np.abs(x).max() * pico * 32767).astype('<i2'); subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 's16le', '-ar', str(F), '-ac', '1', '-i', '-', '-c:a', 'libvorbis', '-q:a', '3', f'{D}/sonidos/{n}.ogg'], input=x.tobytes(), check=True); print(n, round(len(x) / F, 2), 's')

if __name__ == '__main__':
    if 'sonidos' in sys.argv: sonidos()
    if 'campanas' in sys.argv: campanas(sys.argv[sys.argv.index('campanas') + 1]); sys.exit() # campanas ruta: el mp3 de Cris
    c, f = hoja('cap5'), {re.sub('fal_', '_fal_', k): v for k, v in hoja('fal').items()}; foto(); tele(); manana()
    for n, k, (x, y) in (('chofer', 'chofer_maneja_0', (14, 13)), ('chofer_mira', 'chofer_mira_0', (12, 11)), ('pibe', 'pibe_quieto_0', (13, 7)), ('voluntaria', 'voluntaria_quieto_0', (13, 7))): # las cabezas que se ven por las ventanillas del auto
        c['ventana_' + n] = [c[k][0] + x, c[k][1] + y, 14, 11]
    for i, k in enumerate(('soldado_apunta_0', 'soldado_dispara_0')): c[f'ventana_soldado_{i}'] = [c[k][0] + 11, c[k][1] + 12, 68, 26] # y los que van asomados, de la cintura para arriba
    for r in ('', 'cuero'):
        for i in (0, 1): q = f[f'tomero{r}sin_fal_apunta2_{i}']; f[f'ventana_tomero{r}_{i}'] = [q[0] + 9, q[1] + 16, 60, 26]
    json.dump({'cap5': c, 'fal': f, 'anims': {**anims(c), **anims([k for k in f if not k.startswith(('tomero', 'ventana'))])}, 'boca': {'tomero_' + k: v for k, v in json.load(open(f'{R}/arte/fal-boca.json')).items()}, 'textos': json.load(open(f'{D}/datos/dialogos-cap5.json'))}, open(f'{D}/datos/cap5.json', 'w'), ensure_ascii=False, separators=(',', ':'))
