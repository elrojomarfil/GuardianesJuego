# PROTOTYPE - NOT FOR PRODUCTION
"""Las piezas con las que ciudad.py arma la calle: caras, cajas, tubos, choques, carteles, y el paso a Blender. Metros, ejes de Godot (x este, y arriba, z sur).
Todo se puede armar en un lugar propio: con(x, z, giro) corre y gira lo que venga después, así una fachada se piensa siempre de frente, con el borde de la vereda hacia +z."""
import json, math, os, sys
import bpy
import numpy as np
from PIL import Image, ImageDraw, ImageFont
AQUI = os.path.dirname(os.path.abspath(__file__)); RAIZ = os.path.join(AQUI, '..'); sys.path.insert(0, AQUI)
from arte import COLORES, PRENDE

R = np.random.default_rng(907); azar = lambda a, b: float(R.uniform(a, b)); elige = lambda l: l[int(R.integers(len(l)))]
TAM = {'palo': 64, 'vidriera': 104, 'marmolt': 104, 'hosala': 273, 'hostor': 273, 'hosvid': 104, 'hosliso': 104, 'hosmar': 104, 'trave': 104}
PIEZAS = {}; CHOCA = []; LUCES = []; _en = ['fijo']; _y = [0.]; _M = [(0., 0., 1., 0.)]
def en(n): _en[0] = n
class con:
    def __init__(s, x, z, giro=0.): g = math.radians(giro); s.m = (x, z, math.cos(g), math.sin(g))
    def __enter__(s):
        ox, oz, c, q = _M[-1]; x, z, c2, q2 = s.m; _M.append((ox + x * c + z * q, oz - x * q + z * c, c * c2 - q * q2, q * c2 + c * q2))
    def __exit__(s, *_): _M.pop()
def W(x, z): ox, oz, c, q = _M[-1]; return ox + x * c + z * q, oz - x * q + z * c
def giro_(): return math.degrees(math.atan2(_M[-1][3], _M[-1][2]))
def cara(P, mat, uv=None, u=None):
    """Cuatro (o más) puntos en orden contrario al reloj vistos de afuera. mat: una textura, o un color de COLORES. u: hacia dónde corre la textura."""
    P = [np.array(p, float) for p in P]; n = np.cross(P[1] - P[0], P[2] - P[0]); n /= max(np.linalg.norm(n), 1e-9)
    if mat in COLORES: i = list(COLORES).index(mat); cx, cy = i % 8 * 8, i // 8 * 8; uv = [((cx + 2 + 4 * (k in (1, 2))) / 64, 1 - (cy + 2 + 4 * (k in (2, 3))) / 128) for k in range(len(P))]; mat = 'prende' if mat in PRENDE else 'lisos'
    elif uv is None:
        if u is None: u = np.array((n[2], 0, -n[0])) if abs(n[1]) < .9 else np.array((1., 0, 0))
        u = np.array(u, float) / np.linalg.norm(u); v = np.cross(n, u); w = 26 / TAM.get(mat, 208); ref = np.array((0, _y[0], 0)); uv = [((p - ref) @ u * w, (p - ref) @ v * w) for p in P]
    Q = []
    for p in P: x, z = W(p[0], p[2]); Q.append(np.array((x, p[1], z)))
    PIEZAS.setdefault(_en[0], []).append((Q, uv, mat))
def caja(x, y, z, w, a, f, mat, giro=0., tapa=None, incl=0., frente=None, lados='tfbdi'):
    """Centro del piso en (x, y, z); w de ancho en x, a de alto, f de fondo en z. giro alrededor de y, incl alrededor de x (grados). lados: tapa, frente (+z), atrás (b), derecha, izquierda, piso (p)."""
    g, i = math.radians(giro), math.radians(incl); q = []
    for sx, sy, sz in ((-1, 0, -1), (1, 0, -1), (1, 0, 1), (-1, 0, 1), (-1, 1, -1), (1, 1, -1), (1, 1, 1), (-1, 1, 1)):
        px, py, pz = sx * w / 2, sy * a, sz * f / 2; py, pz = py * math.cos(i) - pz * math.sin(i), py * math.sin(i) + pz * math.cos(i); q.append((x + px * math.cos(g) + pz * math.sin(g), y + py, z - px * math.sin(g) + pz * math.cos(g)))
    t = tapa or mat; eje = (math.cos(g), 0, -math.sin(g))
    if t in ('palo', 'madera'): eje = eje if w >= f else (math.sin(g), 0, math.cos(g))
    if incl or y > .6: lados += 'p'
    if 't' in lados: cara([q[7], q[6], q[5], q[4]], t, u=eje)
    if 'f' in lados: cara([q[3], q[2], q[6], q[7]], frente or mat)
    if 'b' in lados: cara([q[1], q[0], q[4], q[5]], mat)
    if 'd' in lados: cara([q[2], q[1], q[5], q[6]], mat)
    if 'i' in lados: cara([q[0], q[3], q[7], q[4]], mat)
    if 'p' in lados: cara([q[0], q[1], q[2], q[3]], t, u=eje)
def tubo(a, b, ra, rb, mat, n=6, tapa=None, tapas=True):
    a, b = np.array(a, float), np.array(b, float); e = b - a; L = np.linalg.norm(e); e /= L; u = np.cross(e, (0, 0, 1.) if abs(e[2]) < .9 else (1., 0, 0)); u /= np.linalg.norm(u); v = np.cross(e, u)
    P = lambda k, r, o: o + (math.cos(k / n * math.tau) * u + math.sin(k / n * math.tau) * v) * r; w = 26 / TAM.get(mat, 208)
    for k in range(n): A = [P(k, ra, a), P(k + 1, ra, a), P(k + 1, rb, b), P(k, rb, b)]; s = max(ra, rb) * math.tau / n; cara(A, mat, None if mat in COLORES else [(k * s * w, 0), ((k + 1) * s * w, 0), ((k + 1) * s * w, L * w), (k * s * w, L * w)])
    if tapas: cara([P(k, rb, b) for k in range(n)], tapa or mat); ra > .3 and cara([P(k, ra, a) for k in range(n)][::-1], tapa or mat)
def bola(c, r, mat, n=6, m=9):
    r = np.broadcast_to(r, 3); P = lambda i, k: np.array(c) + r * (math.sin(math.pi * i / n) * math.cos(math.tau * k / m), math.cos(math.pi * i / n), math.sin(math.pi * i / n) * math.sin(math.tau * k / m))
    for i in range(n):
        for k in range(m): q = [P(i, k), P(i, k + 1), P(i + 1, k + 1), P(i + 1, k)]; cara(q if 0 < i < n - 1 else [q[0], q[2], q[3]] if i == 0 else [q[0], q[1], q[2]], mat)
def choca(x, z, w, f, giro=0., alto=9., tipo=''): X, Z = W(x, z); CHOCA.append([round(v, 3) for v in (X, Z, w / 2, f / 2, math.radians(giro + giro_()), alto)] + [tipo])
def redondo(x, z, r, alto=9., tipo=''): X, Z = W(x, z); CHOCA.append([round(v, 3) for v in (X, Z, r, 0, 0, alto)] + [tipo])
def luz(x, y, z, color, fuerza, hasta, tipo='fija', halo=1.): X, Z = W(x, z); LUCES.append([round(X, 2), round(y, 2), round(Z, 2), color, fuerza, hasta, tipo, halo])

# ---------- los carteles: todos en una sola imagen ----------
CART = Image.new('RGB', (512, 512), (20, 20, 24)); _donde = [0, 0, 0]; _letra = {}
hx = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))
def dibujo(w, h, pinta):
    """Un lugar de w x h píxeles en la imagen de los carteles, pintado por pinta(d, im). Devuelve sus uv."""
    if _donde[0] + w > 512: _donde[:] = [0, _donde[1] + _donde[2] + 1, 0]
    x, y = _donde[0], _donde[1]; _donde[0] += w + 1; _donde[2] = max(_donde[2], h); assert y + h <= 512, 'no entran más carteles'
    im = Image.new('RGB', (w, h)); pinta(ImageDraw.Draw(im), im); CART.paste(im, (x, y)); return [(x / 512, 1 - (y + h) / 512), ((x + w) / 512, 1 - (y + h) / 512), ((x + w) / 512, 1 - y / 512), (x / 512, 1 - y / 512)]
def texto(d, x, y, t, tam, color, ancla='mm'):
    f = _letra.setdefault(tam, ImageFont.load_default(tam)); b = f.getbbox(t, anchor='lt'); w, h = b[2] - b[0] + 2, b[3] - b[1] + 2; m = Image.new('L', (w + 4, h + 2)); [ImageDraw.Draw(m).text((1 - b[0] + k, 1 - b[1]), t, 255, f, anchor='lt') for k in ((0, 1) if tam < 24 else (0, 1, 2))]; m = m.point(lambda v: 255 if v > 118 else 0) # letras de píxeles enteros, sin suavizar
    d._image.paste(Image.new('RGB', m.size, hx(color)), (int(x - (w / 2 if ancla[0] == 'm' else 0)), int(y - h / 2)), m)
def cartel(t, x, y, w, a, fondo, letra, tam=13, prende=False, z=.2, marco=None, chico=None, sucio=.12):
    """Un cartel de w x a metros, de frente, con el pie en y."""
    pw, ph = round(w * 26), round(a * 26)
    def pinta(d, im):
        d.rectangle((0, 0, pw, ph), fill=hx(fondo)); marco and d.rectangle((0, 0, pw - 1, ph - 1), outline=hx(marco)); texto(d, pw / 2, ph / 2 - (4 if chico else 0), t, tam, letra); chico and texto(d, pw / 2, ph - 6, chico, 9, letra)
        q = np.array(im).astype(float); q *= 1 - sucio + sucio * 1.4 * R.random((ph, pw, 1)); im.paste(Image.fromarray(q.clip(0, 255).astype('u1')))
    uv = dibujo(pw, ph, pinta); caja(x, y, z / 2, w, a, z, 'fierro', lados='tdib'); cara([(x - w / 2, y, z + .01), (x + w / 2, y, z + .01), (x + w / 2, y + a, z + .01), (x - w / 2, y + a, z + .01)], 'carteles_luz' if prende else 'carteles', uv)

# ---------- Blender ----------
B = lambda p: (p[0], -p[2], p[1])
def objeto(nombre, L):
    V, F, UV, MI, mats = [], [], [], [], []
    for P, uv, m in L:
        if m not in mats: mats.append(m)
        n = len(V); V += [B(p) for p in P]; F.append(tuple(range(n, n + len(P)))); UV += uv; MI.append(mats.index(m))
    me = bpy.data.meshes.new(nombre); me.from_pydata(V, [], F); u = me.uv_layers.new(name='uv'); u.data.foreach_set('uv', np.array(UV, 'f4').ravel()); me.polygons.foreach_set('material_index', MI)
    for m in mats: me.materials.append(bpy.data.materials.get(m) or bpy.data.materials.new(m))
    me.update(); ob = bpy.data.objects.new(nombre, me); bpy.context.scene.collection.objects.link(ob); return ob
def exporta(nombre, obs, **k):
    bpy.ops.object.select_all(action='DESELECT'); [o.select_set(True) for o in obs]; ruta = f'{RAIZ}/modelos/{nombre}.glb'; bpy.ops.export_scene.gltf(filepath=ruta, export_format='GLB', use_selection=True, export_yup=True, export_animations=False, export_materials='EXPORT', export_image_format='NONE', **k); print(nombre, os.path.getsize(ruta) // 1024, 'KB', sum(len(o.data.polygons) for o in obs), 'caras')
