"""Arma lo que usa Godot a partir de datos/crudo.json: la malla, el atlas, las hojas de sprites recortadas a lo que se usa,
la letra de píxeles (BMFont) y los sonidos que el juego sintetiza. Correr desde la raíz del repo, después del exportador."""
import base64, io, json, os, shutil, wave
import numpy as np
from PIL import Image
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'); R = os.path.join(D, '..', '..')
c = json.load(open(f'{D}/datos/crudo.json'))
open(f'{D}/modelos/base.malla.bin', 'wb').write(base64.b64decode(c['malla']))
at = Image.open(io.BytesIO(base64.b64decode(c['atlas'].split(',')[1]))).convert('RGBA'); at.save(f'{D}/modelos/base.atlas.png')
def hoja(nombre, fr, usa):
    """Reempaqueta los cuadros que usa la prueba (color y relieve, en la misma posición). Los iguales se comparten."""
    A = Image.open(f'{R}/arte/25/{nombre}.png').convert('RGBA'); N = Image.open(f'{R}/arte/25/{nombre}-n.png').convert('RGBA')
    W = 1024; x = y = h = 0; vis = {}; out = {}; put = []
    for k in sorted((k for k in fr if usa(k)), key=lambda k: -fr[k][3]):
        fx, fy, w, hh = fr[k]
        if (fx, fy) not in vis:
            if x + w + 1 > W: x = 0; y += h + 1; h = 0
            vis[fx, fy] = (x, y); put.append((fx, fy, w, hh, x, y)); x += w + 1; h = max(h, hh)
        out[k] = [*vis[fx, fy], w, hh]
    H = y + h
    for im, s in ((A, ''), (N, '-n')):
        o = Image.new('RGBA', (W, H))
        for fx, fy, w, hh, px, py in put: o.paste(im.crop((fx, fy, fx + w, fy + hh)), (px, py))
        o.save(f'{D}/arte/{nombre}{s}.png')
    print(nombre, W, H, len(out)); return out
import re
# las poses de Josefa: con linterna (josefal), con linterna y pistola (josefa_l…), con la barreta de Hernán (josefab), cuerpo a tierra y las que alumbran hacia donde va la palanca
JO = re.compile(r'josefa_(linterna|lcamina|lapunta\d|lagapunta\d|lpcamina\d|lmira\d|lmcamina\d|ptierrapunta\d)_\d+$|josefal_(quieto|camina|corre|salta|golpeado|cae|agachado|guardia|jab|gancho|patada|tierrasin|reptasin|pecho)_\d+$|josefab_')
jo = hoja('personajes', c['fr'], JO.match); mu = hoja('mutado', c['mu'], lambda k: 'ducto' not in k and 'escalera' not in k)
G = []
for g in c['grupos']:
    a = g['ang'] or ''; q = {'i': g['i'], 'n': g['n'], 'hx': g['hx'], 'hz': g['hz'], 'vel': g['vel'], 'tipo': 'fijo'}
    q['tipo'] = 'puerta7B' if 'door7B' in a else 'puerta7A' if 'door7A' in a else 'banio' if 'bano' in a else 'lampara' if a else 'llaves' if g['ver'] else 'fijo'
    G.append(q)
json.dump({'ancho': c['ancho'], 'grupos': G}, open(f'{D}/modelos/base.grupos.json', 'w'))
json.dump({'josefa': jo, 'mutado': mu, 'lamp': {k: v for k, v in c['lamp'].items() if k in jo}, 'boca': c['muz']}, open(f'{D}/datos/cuadros.json', 'w'))
# todo lo que se dice en el piso 7 y sus piezas (lo de los otros pisos queda en index.html)
no = re.compile(r'c3(Hn|.*6|Hernan|PiezaHernan|Telescopio|PilasHn|EscritorioVacio|HeladeraHn|Vieja|Ruben|Fotos)')
json.dump({k: v for k, v in c['lines'].items() if isinstance(v[0], dict) and not no.match(k)}, open(f'{D}/datos/textos.json', 'w'), ensure_ascii=False, indent=1)
# la letra: cada glifo con 1 px de aire, en formato BMFont, que Godot importa solo
im = Image.new('RGBA', (256, 128)); x = y = 1; filas = []
for ch, g in c['font'].items():
    if len(ch) != 1: continue
    w = max(len(r) for r in g['rows']); h = len(g['rows'])
    if x + w + 1 > 256: x = 1; y += 13
    for j, r in enumerate(g['rows']):
        for i, v in enumerate(r):
            if v == '#': im.putpixel((x + i, y + j), (255, 255, 255, 255))
    filas.append(f'char id={ord(ch)} x={x} y={y} width={w} height={h} xoffset=0 yoffset={g["dy"] + 2} xadvance={w + 1} page=0 chnl=15'); x += w + 2
if ' ' not in c['font']: filas.append('char id=32 x=0 y=0 width=0 height=0 xoffset=0 yoffset=0 xadvance=3 page=0 chnl=15')
im.save(f'{D}/arte/letra.png')
open(f'{D}/arte/letra.fnt', 'w').write('info face="letra" size=9 bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=0 aa=1 padding=0,0,0,0 spacing=1,1 outline=0\ncommon lineHeight=11 base=9 scaleW=256 scaleH=128 pages=1 packed=0 alphaChnl=0 redChnl=4 greenChnl=4 blueChnl=4\npage id=0 file="letra.png"\nchars count=%d\n' % len(filas) + '\n'.join(filas) + '\n')
# sonidos sintetizados: los mismos ruidos y tonos de sfx() en index.html
S = 32000; rng = np.random.default_rng(7)
def filtro(x, f, q, tipo):
    w = 2 * np.pi * f / S; a = np.sin(w) / (2 * q); cs = np.cos(w)
    B = {'lowpass': [(1 - cs) / 2, 1 - cs, (1 - cs) / 2], 'highpass': [(1 + cs) / 2, -1 - cs, (1 + cs) / 2], 'bandpass': [a, 0, -a]}[tipo]
    b0, b1, b2 = (v / (1 + a) for v in B); a1, a2 = -2 * cs / (1 + a), (1 - a) / (1 + a); x1 = x2 = y1 = y2 = 0.; o = []
    for v in x.tolist(): y = b0 * v + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2; x2, x1, y2, y1 = x1, v, y1, y; o.append(y)
    return np.array(o)
def ruido(d, f, q, v, tipo='lowpass', t0=0): n = int(d * S); return t0, filtro(rng.uniform(-1, 1, n), f, q, tipo) * v * np.exp(-6.9 * np.arange(n) / n)
def tono(f0, f1, d, v, forma='sine', t0=0):
    n = int(d * S); f = f0 * (f1 / f0) ** (np.arange(n) / n); ph = np.cumsum(f) / S
    o = {'sine': np.sin(2 * np.pi * ph), 'square': np.sign(np.sin(2 * np.pi * ph)), 'sawtooth': 2 * (ph % 1) - 1}[forma]; return t0, o * v * np.exp(-6.9 * np.arange(n) / n)
def sube_y_baja(par, sube): # la misma onda sin la caída, con entrada y salida suaves
    t0, x = par; n = len(x); k = np.arange(n) / S; return t0, x * np.exp(6.9 * np.arange(n) / n) * np.minimum(1, k / sube) * np.exp(-5 * np.maximum(0, k - sube) / (n / S - sube))
FX = {'hueco': [sube_y_baja(ruido(2., 330, 14, .9, 'bandpass'), .25), sube_y_baja((0, filtro(tono(46, 38, 1.8, .5, 'sawtooth')[1], 160, .7, 'lowpass')), .4), tono(70, 32, .4, .9, t0=.2), tono(70, 32, .4, .9, t0=.95)],
 'golpe-musica': [ruido(1.4, 220, .7, .9), tono(90, 28, 1.6, .7), ruido(.9, 2600, 9, .35, 'bandpass'), tono(1900, 1300, .8, .08, 'sawtooth')],
 'impacto': [ruido(.12, 600, 1, .5), tono(140, 50, .12, .4)], 'herida': [tono(220, 90, .25, .35, 'sawtooth'), ruido(.15, 500, 1, .3)], 'portazo': [ruido(.5, 160, 1, .9), tono(70, 30, .5, .6)],
 'salpica': [ruido(1.4, 900, .4, .6), ruido(1.8, 300, .5, .5)], 'revienta': [ruido(1.6, 120, .7, 1), ruido(1.2, 2500, .5, .4, 'highpass'), tono(60, 25, 1.4, .7)], 'golpe': [ruido(.4, 140, 1, .9), tono(70, 35, .35, .5)],
 'apagon': [(0, filtro(tono(100, 28, 2.8, 1, 'sawtooth')[1] * np.exp(6.9 * np.arange(int(2.8 * S)) / int(2.8 * S)) * np.interp(np.arange(int(2.8 * S)) / S, [0, .2, 2.3, 2.8], [0, .3, .2, 0]), 300, 1, 'lowpass'))], 'elige': [tono(520, 520, .04, .12, 'square')], 'clic': [ruido(.03, 3000, 4, .4, 'bandpass')], 'toca': [tono(130, 60, .1, .5, t0=i * .22) for i in range(3)], 'amartilla': [ruido(.05, 2400, 2, .4, 'bandpass'), ruido(.06, 1500, 2, .5, 'bandpass', .09)], 'vacia': [ruido(.04, 2600, 3, .4, 'bandpass')], 'agarra': [tono(660, 660, .07, .15, 'square'), tono(990, 990, .1, .15, 'square', .07)], 'aire': [ruido(.16, 900, .8, .3, 'bandpass')]}
for k, P in FX.items():
    o = np.zeros(int(max(t + len(a) / S for t, a in P) * S) + 1)
    for t, a in P: i = int(t * S); o[i:i + len(a)] += a
    with wave.open(f'{D}/sonidos/{k}.wav', 'wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(S); w.writeframes((np.tanh(o) * 30000).astype('<i2').tobytes())
for n in ('pistola', 'casquillo', 'mutado-ataca', 'mutado-grune', 'mutado-muere', 'pasos-casa', 'pasos-corre', 'puerta-abre', 'puerta-cierra', 'puerta-cerrada', 'papel', 'ascensor'): shutil.copy(f'{R}/sonidos/{n}.mp3', f'{D}/sonidos/')
for n in ('miedo', 'ramirez'): shutil.copy(f'{R}/music/{n}.mp3', f'{D}/musica/')
