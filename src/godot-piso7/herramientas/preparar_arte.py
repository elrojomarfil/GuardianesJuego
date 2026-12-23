"""Arma lo que usa Godot a partir de datos/crudo.json: la malla, el atlas, las hojas de sprites recortadas a lo que se usa,
la letra de píxeles (BMFont) y los sonidos que el juego sintetiza. Correr desde la raíz del repo, después del exportador."""
import base64, io, json, os, shutil, wave
import numpy as np
from PIL import Image
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'); R = os.path.join(D, '..', '..')
c = json.load(open(f'{D}/datos/crudo.json'))
def hoja(nombre, fr, usa, otra=None, agarres=None, de=None, W=1024):
    """Reempaqueta los cuadros que usa la prueba (color y relieve, en la misma posición). Los iguales se comparten.
    otra: una hoja más que se suma entera (la de la pelea, que solo está en Godot). agarres: cuadros de arte/agarres que también van. de: la hoja de donde salen, si se llama distinto. W: el ancho de la hoja (ninguna puede pasar los 4096 de alto)."""
    A, N = (Image.open(f'{R}/arte/25/{de or nombre}{s}.png').convert('RGBA') for s in ('', '-n'))
    if otra or agarres:
        q = {k: v['frame'] for k, v in json.load(open(f'{R}/arte/{otra}.json'))['frames'].items()} if otra else {k: dict(zip('xywh', v)) for k, v in agarres.items()}
        fr = {k: v for k, v in fr.items() if usa(k)} | {k: [f['x'], f['y'] + A.height, f['w'], f['h']] for k, f in q.items()}; usa = lambda k: True
        def junta(a, s):
            b = Image.open(f'{R}/arte/25/{otra or "agarres"}{s}.png').convert('RGBA'); o = Image.new('RGBA', (max(a.width, b.width), a.height + b.height)); o.paste(a, (0, 0)); o.paste(b, (0, a.height)); return o
        A, N = junta(A, ''), junta(N, '-n')
    x = y = h = 0; vis = {}; out = {}; put = []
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
JO = re.compile(r'josefa_(quieto|linterna|lcamina|lapunta\d|lagapunta\d|lpcamina\d|lmira\d|lmcamina\d|ptierrapunta\d)_\d+$|josefal_(quieto|camina|corre|salta|golpeado|cae|agachado|guardia|jab|gancho|patada|agarrado|empuja|baja|sube|tierrasin|reptasin|pecho)_\d+$|josefab_|josefar_|josefal_(tira|arranca)_')
jo = hoja('personajes', c['fr'], JO.match, 'pelea'); mu = hoja('mutado', c['mu'], lambda k: True, 'pelea-mutado')
# los poseídos van en su hoja, con sus agarres; los de ella cuando la agarran, en otra
po = hoja('poseidos', c['zo'], lambda k: True, None, c['zd'], 'personajes'); jg = hoja('agarrada', c['zt'], lambda k: True, de='agarres')
es = hoja('espe', c['ze'], lambda k: True, de='personajes'); ve = hoja('vecinos', c['zv'], lambda k: True); an = hoja('ascensor', c['za'], lambda k: True)
# el Tomero (Caps. 1 y 2), con sus golpes nuevos, y lo que hace cuando lo agarran
to = hoja('tomero', c['zto'], lambda k: not re.search(r'_(guardia|jab|gancho|patada|golpeado|gunHand)_\d+$', k), 'pelea-tomero', de='personajes', W=1600); ta = hoja('tomero-agarrado', c['zta'], lambda k: True, de='agarres')
c['lamp'] |= json.load(open(f'{R}/arte/pelea-luz.json'))
# de cada piso: la malla, el atlas y qué es cada grupo que se mueve o aparece (por lo que mira su función en index.html)
QUE = [('door7B', 'puertaB'), ('door7A', 'puertaA'), ('abierta()', 'puertaB'), ('puertaA()', 'puertaA'), ('bano', 'banio'), ('!C3.hecho.llaves', 'llaves'), ('!INV.barreta', 'barreta'), ('!!C3.hecho.pilasHn', 'cajon'), ('!C3.hecho.pilasHn', 'pilas'), ('!C3.hecho.aguaHn', 'agua'),
       ('!!C3.hecho.botiquin6', 'botiquinAbierto'), ('!C3.hecho.botiquin6', 'botiquin'), ('door5B', 'puertaB'), ('door1B', 'puertaB'), ('!C3.hecho.pilas5', 'pilas'), ('!C3.hecho.jugo', 'jugo'), ('ductoF() < DU.tira', 'rejilla'), ('ductoF() >= DU.tira', 'rejillaFloja'), ('llavesEdificio', 'manojo'), ('INV.revolver', 'cajon'), ('C3.hecho.cinta', 'cinta'),
       ('Math.pow(MON.col', 'columna'), ('MON.col >= 1', 'escombros'), ('Math.sin(time', 'lampara'), ('=> -.12', 'torcido')]
for n, q in c['pisos'].items():
    # modelar.py trabaja de a cuadriláteros (0 1 2, 1 4 2): los triángulos sueltos se completan con uno sin superficie
    v = np.frombuffer(base64.b64decode(q['malla']), '<f4').reshape(-1, q['ancho']); sale = []; total = 0
    for g in q['grupos']:
        i, fin = g['i'], g['i'] + g['n']; g['i'] = total
        while i < fin:
            cuad = i + 6 <= fin and (v[i + 1] == v[i + 3]).all() and (v[i + 2] == v[i + 5]).all(); sale.append(v[i:i + 6] if cuad else v[[i, i + 1, i + 2, i + 1, i + 2, i + 2]]); i += 6 if cuad else 3; total += 6
        g['n'] = total - g['i']
    np.concatenate(sale).tofile(f'{D}/modelos/base{n}.malla.bin')
    Image.open(io.BytesIO(base64.b64decode(q['atlas'].split(',')[1]))).convert('RGBA').save(f'{D}/modelos/base{n}.atlas.png')
    G = []; puertas = numeros = 0
    for g in q['grupos']:
        f = (g['ang'] or '') + (g['ver'] or '') + (g['az'] or ''); tipo = next((t for k, t in QUE if k in f), None) if f else 'fijo'
        if 'escAbierta' in f: tipo = f'puerta{puertas}'; puertas += 1
        if 'ESC.pisos' in f: tipo = f'num{numeros // 8}-{numeros % 8}'; numeros += 1 # el número pintado de cada palier: están los ocho y se muestra uno
        if not tipo: raise SystemExit(f'piso {n}: no sé qué es {f}')
        G.append({'i': g['i'], 'n': g['n'], 'hx': g['hx'], 'hz': g['hz'], 'vel': g['vel'], 'tipo': tipo})
    json.dump({'ancho': q['ancho'], 'grupos': G}, open(f'{D}/modelos/base{n}.grupos.json', 'w')); print('piso', n, [g['tipo'] for g in G if g['tipo'] != 'fijo'])
json.dump({'josefa': jo, 'mutado': mu, 'poseidos': po, 'agarrada': jg, 'espe': es, 'vecinos': ve, 'ascensor': an, 'tomero': to, 'tomero-agarrado': ta, 'celular': c['vecinos'], 'anims': c['anims'], 'lamp': {k: v for k, v in c['lamp'].items() if k in jo or k in jg}, 'boca': c['muz']}, open(f'{D}/datos/cuadros.json', 'w'))
# todo lo que se dice en el juego (los renglones sin nombre son de quien juega)
json.dump({k: v for k, v in c['lines'].items() if isinstance(v, list)}, open(f'{D}/datos/textos.json', 'w'), ensure_ascii=False, indent=1)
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
# el ruidito de las cosas tiradas por el piso, que solo está en Godot. Los demás sonidos los graba herramientas/grabar_sonidos.js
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
FX = {'cosa': [ruido(.04, 2600, 3, .4, 'bandpass')]}
for k, P in FX.items():
    o = np.zeros(int(max(t + len(a) / S for t, a in P) * S) + 1)
    for t, a in P: i = int(t * S); o[i:i + len(a)] += a
    with wave.open(f'{D}/sonidos/{k}.wav', 'wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(S); w.writeframes((np.tanh(o) * 30000).astype('<i2').tobytes())
for n in ('miedo', 'ramirez'): shutil.copy(f'{R}/music/{n}.mp3', f'{D}/musica/')
