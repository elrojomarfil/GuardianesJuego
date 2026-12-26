"""Las formas y las texturas con las que se arman los lugares al aire libre y los del Cap. 5: un atlas que se pinta a mano, y cuadriláteros de 6 vértices
x 12 números, como los que exporta el juego. Las usa modelar_cap5.py; modelar_estadio.py, que es anterior, tiene las suyas.
Medidas del juego: x a la derecha, y hacia abajo (el piso es 183), z hacia el fondo. m: brillo propio, reflejo, 1, relieve de los píxeles."""
import json, math, os
import bpy
import numpy as np
from comun import B, D
import horno
from PIL import Image, ImageDraw

G, LADO = 183., 2048
R = np.random.default_rng(1921)
AT = np.zeros((LADO, LADO, 4), 'u1'); _alto = np.zeros(LADO, int); _hechos = {}; _liso = {}; GRUPOS = {}; _g = ['']
azar = lambda a, b: float(R.uniform(a, b)); elige = lambda l: l[int(R.integers(len(l)))]
osc = lambda k, f: tuple(int(max(0, min(255, v * f))) for v in k)

def nuevo(semilla):
    """Empieza otro lugar: el atlas vacío y sin formas."""
    global R
    R = np.random.default_rng(semilla); AT[:] = 0; _alto[:] = 0; _hechos.clear(); _liso.clear(); GRUPOS.clear(); _g[0] = ''
def tex(w, h, pinta, grano=.05):
    """Reserva un pedazo del atlas y lo pinta: pinta(r, d), con r(x, y, w, h, color) y el lápiz de Pillow."""
    w, h = max(1, round(w)), max(1, round(h)); im = Image.new('RGBA', (w, h)); d = ImageDraw.Draw(im)
    pinta(lambda x, y, a, b, k: d.rectangle((round(x), round(y), round(x) + max(1, round(a)) - 1, round(y) + max(1, round(b)) - 1), fill=tuple(k)), d)
    a = np.array(im).astype(float); a[..., :3] = np.clip(a[..., :3] * (1 + (R.random((h, w, 1)) - .5) * grano * 2 - (R.random((h, w, 1)) < .04) * grano * 1.5), 0, 255)
    tope = np.lib.stride_tricks.sliding_window_view(_alto, w + 2).max(1); x = int(np.argmin(tope)); y = int(tope[x]) + 1; assert y + h + 2 < LADO, 'atlas lleno' # va donde queda más arriba
    _alto[x:x + w + 2] = y + h + 1; x += 1
    AT[y - 1:y + h + 1, x - 1:x + w + 1] = np.pad(a, ((1, 1), (1, 1), (0, 0)), 'edge').astype('u1'); return (x, y, w, h)
def liso(k): k = tuple(int(v) for v in k); _liso[k] = _liso.get(k) or tex(16, 16, lambda r, d: r(0, 0, 16, 16, k), .06); return _liso[k]
LETRAS = {k: v.split() for k, v in {'A': '01110 10001 10001 11111 10001 10001 10001', 'B': '11110 10001 10001 11110 10001 10001 11110', 'C': '01111 10000 10000 10000 10000 10000 01111', 'D': '11110 10001 10001 10001 10001 10001 11110', 'E': '11111 10000 10000 11110 10000 10000 11111',
    'F': '11111 10000 10000 11110 10000 10000 10000', 'G': '01111 10000 10000 10011 10001 10001 01111', 'H': '10001 10001 10001 11111 10001 10001 10001', 'I': '111 010 010 010 010 010 111', 'K': '10001 10010 10100 11000 10100 10010 10001', 'L': '10000 10000 10000 10000 10000 10000 11111', 'M': '10001 11011 10101 10101 10001 10001 10001',
    'N': '10001 11001 10101 10011 10001 10001 10001', 'O': '01110 10001 10001 10001 10001 10001 01110', 'P': '11110 10001 10001 11110 10000 10000 10000', 'Q': '01110 10001 10001 10001 10101 10010 01101', 'R': '11110 10001 10001 11110 10100 10010 10001', 'S': '01111 10000 10000 01110 00001 00001 11110', 'T': '11111 00100 00100 00100 00100 00100 00100',
    'U': '10001 10001 10001 10001 10001 10001 01110', 'V': '10001 10001 10001 10001 10001 01010 00100', 'Y': '10001 10001 01010 00100 00100 00100 00100', 'Z': '11111 00001 00010 00100 01000 10000 11111', ' ': '000 000 000 000 000 000 000'}.items()}
LETRAS['J'] = '00111 00010 00010 00010 10010 10010 01100'.split(); LETRAS['X'] = '10001 10001 01010 00100 01010 10001 10001'.split(); LETRAS['2'] = '01110 10001 00001 00110 01000 10000 11111'.split(); LETRAS['4'] = '00010 00110 01010 10010 11111 00010 00010'.split(); LETRAS['7'] = '11111 00001 00010 00100 01000 01000 01000'.split(); LETRAS['1'] = '010 110 010 010 010 010 111'.split(); LETRAS['3'] = '11110 00001 00001 01110 00001 00001 11110'.split()
def letrero(r, s, x, y, k, e=1, ey=None):
    ey = ey or e
    for c in s:
        for j, f in enumerate(LETRAS[c]):
            for i, b in enumerate(f):
                if b == '1': r(x + i * e, y + j * ey, e, ey, k)
        x += (len(LETRAS[c][0]) + 1) * e
largo = lambda s, e=1: sum(len(LETRAS[c][0]) + 1 for c in s) * e - e

def una(clave, hace):
    """Lo que se usa muchas veces (una textura) se hace una sola vez por lugar."""
    if clave not in _hechos: _hechos[clave] = hace()
    return _hechos[clave]

# ---------- las formas ----------
def grupo(n): _g[0] = n
def repite(clave, arma, x, z):
    """Pone en (x, z) una copia de lo que arma() modela en (0, 0): un auto, por ejemplo. Todas comparten las texturas."""
    def molde(): antes = _g[0]; grupo('_molde'); arma(); q = GRUPOS.pop('_molde'); grupo(antes); return q
    d = np.zeros(12, 'f'); d[0], d[2] = x, z; GRUPOS.setdefault(_g[0], []).extend(q + d for q in una(clave, molde))
def cara(A, B, C, Dd, n, T, m=(0, 0, 1, 1), sub=None):
    """A y B arriba (izquierda y derecha), C y Dd abajo. T: textura; sub: el recorte que se usa."""
    x, y, w, h = T; s = sub or (0, 0, w, h); q = lambda p, a, b: [*p, x + s[0] + s[2] * a, y + s[1] + s[3] * b, *n, *m]
    a, b, c, d = q(A, 0, 0), q(B, 1, 0), q(C, 0, 1), q(Dd, 1, 1); GRUPOS.setdefault(_g[0], []).append(np.array([a, b, c, b, d, c], 'f'))
def panel(p, u, v, n, T, m=(0, 0, 1, 1), sub=None):
    p, u, v = map(np.array, (p, u, v)); cara(p, p + u, p + v, p + u + v, n, T, m, sub)
def plano(p, u, v, n, k, m=(0, 0, 1, 1)): panel(p, u, v, n, liso(k), m, (0, 0, min(16, np.linalg.norm(u)), min(16, np.linalg.norm(v))))
def caja(x, y, w, h, z0, z1, k=(120, 120, 120), f=None, t=None, s=None, m=(0, 0, 1, .5), fs=None, ss=None, ts=None):
    """f, t, s: textura del frente, la tapa y los costados (si no, el color k); fs, ss, ts: qué recorte."""
    d = z1 - z0
    panel((x, y, z0), (w, 0, 0), (0, h, 0), (0, 0, -1), f, m, fs) if f else plano((x, y, z0), (w, 0, 0), (0, h, 0), (0, 0, -1), k, m)
    panel((x, y, z1), (w, 0, 0), (0, 0, -d), (0, -1, 0), t, m, ts) if t else plano((x, y, z1), (w, 0, 0), (0, 0, -d), (0, -1, 0), osc(k, 1.1), m)
    for p, u, n in (((x, y, z1), (0, 0, -d), (-1, 0, 0)), ((x + w, y, z0), (0, 0, d), (1, 0, 0))): panel(p, u, (0, h, 0), n, s, m, ss) if s else plano(p, u, (0, h, 0), n, osc(k, .94), m)
def torre(x, z, y0, y1, r0, r1, k, n=8, tapa=True, T=None, m=(0, 0, 1, .5)):
    P = lambda i, r, y: (x + math.cos(i / n * math.tau) * r, y, z + math.sin(i / n * math.tau) * r); T = T or liso(k)
    for i in range(n):
        a = (i + .5) / n * math.tau; w = T[2] / n; cara(P(i, r0, y0), P(i + 1, r0, y0), P(i, r1, y1), P(i + 1, r1, y1), (math.cos(a), 0, math.sin(a)), T, m, (i * w, 0, w, T[3]))
        if tapa and i % 2 == 0: cara(P(i, r0, y0), P(i + 1, r0, y0), (x, y0, z), P(i + 2, r0, y0), (0, -1, 0), T, m, (0, 0, 4, 2))

def tile(T, x0, x1, z0, z1, y=G, m=(0, 0, 1, .3)):
    """Un piso, repitiendo la textura."""
    for x in np.arange(x0, x1, T[2]):
        for z in np.arange(z0, z1, T[3]): w, h = min(T[2], x1 - x), min(T[3], z1 - z); panel((x, y, z + h), (w, 0, 0), (0, 0, -h), (0, -1, 0), T, m, (0, 0, w, h))
def pared(T, x0, x1, y0, z, m=(0, 0, 1, .5), n=(0, 0, -1)):
    """Una pared de frente, repitiendo la textura a lo largo."""
    for x in np.arange(x0, x1, T[2]): w = min(T[2], x1 - x); panel((x, y0, z), (w, 0, 0), (0, T[3], 0), n, T, m, (0, 0, w, T[3]))
def costado(T, x, y0, z0, z1, hacia, m=(0, 0, 1, .5)):
    """Una pared que va hacia el fondo; hacia: 1 mira a la derecha, -1 a la izquierda."""
    w = min(T[2], z1 - z0); a, b = ((z0, z1) if hacia > 0 else (z1, z0)); panel((x, y0, a), (0, 0, b - a), (0, T[3], 0), (hacia, 0, 0), T, m, (0, 0, w, T[3]))
def tubo(A, B_, g, k, m=(0, 0, 1, .2)):
    """Un caño fino entre dos puntos: dos cintas cruzadas."""
    a, b = np.array(A, float), np.array(B_, float); u = b - a; T = liso(k); s = (0, 0, 4, 16)
    for w, n in (((0, 0, 1), (1, 0, 0)), ((1, 0, 0), (0, 0, -1)) if abs(u[1]) > max(abs(u[0]), abs(u[2])) else ((0, 1, 0), (0, 0, -1) if abs(u[0]) > abs(u[2]) else (-1, 0, 0))):
        w = np.array(w, float) * g; cara(a - w, a + w, b - w, b + w, n, T, m, s)

def guarda(nombre, partes, LW, LH, dens, muestras, moviles=(), pivotes={}):
    """Hornea y escribe todo. partes: [(empieza el nombre del grupo, hacia dónde va la luna o None, focos [(lugar, fuerza)], tinte o None, abierto)].
    abierto: al aire libre el mapa guarda luna, faroles, rebote y rincones; adentro, el color de lo que alumbran las lámparas."""
    es = lambda t: next(i for i, p in enumerate(partes) if t.startswith(p[0]))
    orden = [t for t in GRUPOS if t not in moviles]; fijos = [q for t in orden for q in GRUPOS[t]]; de = [i for t in orden for i in [es(t)] * len(GRUPOS[t])]
    print(nombre, 'triángulos', len(fijos) * 2, 'atlas hasta la fila', int(_alto.max()), {t: len(l) for t, l in GRUPOS.items()}, flush=True)
    alto = (int(_alto.max()) + 5) // 4 * 4; im = Image.fromarray(AT, 'RGBA'); im.crop((0, 0, LADO, alto)).save(f'{D}/arte/atlas-{nombre}.png'); im.save(f'/tmp/atlas-{nombre}.png')
    uv = horno.reparte(fijos, dens, LW, LH)
    if muestras:
        img = bpy.data.images.load(f'/tmp/atlas-{nombre}.png'); mapa = bpy.data.images.new('luz', LW, LH, float_buffer=True); mat = horno.material(img, mapa); obs = []
        for i, (pre, luna, focos, tinte, abierto) in enumerate(partes):
            cu = [k for k, d_ in enumerate(de) if d_ == i]
            if cu: ob = horno.malla(f'{nombre}-{pre}', [fijos[k] for k in cu], uv[cu], mat, LADO, LW, LH); obs.append((ob, luna or (0, 60, 40), [horno.foco(B(*p), e, 3) for p, e in focos], i))
        bpy.ops.wm.save_as_mainfile(filepath=f'{D}/modelos/{nombre}.blend', compress=True); sale = np.zeros((LH, LW, 4), 'u1'); base = np.zeros((LH, LW), bool)
        cod = lambda c, k=1.: np.sqrt(np.clip(horno.alisa(c) * k, 0, 1))
        for ob, luna, focos, i in obs: # de a uno: cada parte tiene su rincón del mapa
            for o, *_ in obs: o.hide_render = o is not ob
            r = horno.hornea([(ob, luna, focos)], mapa, LW, LH, muestras); pre, _, _, tinte, abierto = partes[i]; ao = np.clip(horno.alisa(r[3]), 0, 1)
            a = np.stack([cod(r[0]), cod(r[1], .25), cod(r[2], 3), ao], -1) if abierto else np.dstack([*[cod(r[1] * t, .25) for t in tinte], ao])
            q = _mascara(uv, [k for k, d_ in enumerate(de) if d_ == i], LW, LH); sale[q] = (a[q] * 255 + .5).astype('u1')
        if horno.SUAVE: Image.fromarray(sale[..., 0]).save(f'{D}/arte/luz-{nombre}-suave.png'); return
        Image.fromarray(sale, 'RGBA').save(f'{D}/arte/luz-{nombre}.png')
    filas, gr, i, k = [], [], 0, 0
    for t, l in GRUPOS.items():
        q = np.stack(l).reshape(-1, 12); n = len(q); hx, hy, hz = pivotes.get(t, (0, 0, 0))
        if t in moviles: u, v = np.zeros((n, 2)), np.tile([1, 0, 0, 1.] if partes[es(t)][4] else [0, 0, 0, 1.], (n, 1))
        else: u, v = uv[k:k + len(l)].reshape(-1, 2), np.tile([0, 0, 0, -1.], (n, 1)); k += len(l)
        filas.append(np.concatenate([q, u, v], 1)); gr.append({'i': i, 'n': n, 'hx': hx, 'hz': hz, 'hy': hy, 'vel': 5, 'tipo': t}); i += n
    np.concatenate(filas).astype('<f4').tofile(f'{D}/datos/{nombre}.malla.bin'); json.dump({'ancho': 18, 'luz': [LW, LH], 'grupos': gr}, open(f'{D}/datos/{nombre}.grupos.json', 'w'))
def _mascara(uv, cuales, LW, LH):
    q = np.zeros((LH, LW), bool)
    for k in cuales: a, b = uv[k].min(0), uv[k].max(0); q[max(0, int(a[1]) - 2):int(b[1]) + 3, max(0, int(a[0]) - 2):int(b[0]) + 3] = 1
    return q
