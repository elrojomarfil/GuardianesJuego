"""Los frentes del Cap. 6 publicado, los mismos: los arma src/godot-piso7/herramientas (espana.py y basilica3d.py, copiados de las fotos de Cris) y acá se pasan a metros y
se apoyan en la vereda, mirando a donde haga falta. No se redibuja nada: es el mismo dibujo, con su mismo relieve. Un dibujo ocupa 20 píxeles por metro."""
import math, os, sys
import numpy as np
from PIL import Image
import piezas as Z
SRC = os.path.join(Z.AQUI, '..', '..', 'herramientas'); sys.path.append(SRC)
_yo = sys.modules.pop('arte', None) # allá también hay un arte.py: que cada uno use el suyo
import formas as F, espana as ES, basilica3d as BA
sys.modules['arte'] = _yo or sys.modules.get('arte')
S = 20.

def _entrega(x, z, giro, s, ancho, mat, y0=0., saca=None, escalones=0.):
    """Lo armado, a metros: el frente (z 124 de allá) queda sobre el borde de (x, z), mirando a +z propio."""
    with Z.con(x, z, giro):
        for q in F.GRUPOS.pop('_', []):
            P = q[[0, 1, 4, 5] if False else [0, 1, 4, 2]]; p = [np.array(((v[0] - ancho[0]) / s, y0 + (F.G - v[1]) / s, -(v[2] - ancho[1]) / s)) for v in P]
            if saca and saca(p): continue
            n = np.array((P[0][5], -P[0][6], -P[0][7])); uv = [(v[3] / F.LADO, 1 - v[4] / F.LADO) for v in P]; c = np.cross(p[1] - p[0], p[3] - p[0])
            if np.linalg.norm(c) < 1e-6: c = np.cross(p[2] - p[1], p[3] - p[1])
            if c @ n < 0: p, uv = p[::-1], uv[::-1]
            if np.linalg.norm(p[0] - p[1]) < 1e-5: p, uv = p[1:], uv[1:]
            elif np.linalg.norm(p[2] - p[3]) < 1e-5: p, uv = p[:3], uv[:3]
            brillo = P[0][8]
            if escalones: Z.en('escalones' if max(q_[1] for q_ in p) < escalones + .02 else 'iglesia') # la escalinata no se abre alrededor de Josefa
            Z.cara(p, mat + ('_luz' if brillo > .2 else ''), uv)
def frente(que, x, z, giro, *a, s=S, **k):
    """que: una función de espana.py. (x, z): la punta izquierda del frente, mirándolo."""
    F.grupo('_'); que(0, *a, **k); _entrega(x, z, giro, s, (0, 124), 'frentes', saca=k.pop('saca', None))
def solo_pared(que, x, z, giro, *a, s=S, **k):
    """El mismo frente sin carteles, palmeras ni marquesina: para que un edificio siga."""
    no = lambda *a, **k: None; antes = {n: ES.__dict__[n] for n in ('panel', 'caja', 'planta', 'torre')}; bl = ES.bloque
    def b(*q, **w): ES.__dict__.update(antes); bl(*q, **w); ES.__dict__.update({n: no for n in antes})
    ES.bloque = b; ES.__dict__.update({n: no for n in antes})
    try: F.grupo('_'); que(0, *a, **k)
    finally: ES.bloque = bl; ES.__dict__.update(antes)
    _entrega(x, z, giro, s, (0, 124), 'frentes')
class aparte:
    """Los frentes que se pintan acá adentro tiran sus propios dados: los de después salen iguales que antes."""
    def __init__(s, semilla): s.d = semilla
    def __enter__(s): s.antes = F.R.bit_generator.state; F.R.bit_generator.state = np.random.default_rng(s.d).bit_generator.state
    def __exit__(s, *_): F.R.bit_generator.state = s.antes
ES.planta = lambda *a, **k: None # las plantas de allá son figuras planas: acá van con hojas de verdad
def atlas(nombre): alto = F.LADO; Image.fromarray(F.AT, 'RGBA').save(f'{Z.RAIZ}/arte/{nombre}.png', optimize=True); print(nombre, 'hasta la fila', int(F._alto.max()), 'de', alto)
def nuevo(semilla, lado=2048): F.LADO = lado; F.AT = np.zeros((lado, lado, 4), 'u1'); F._alto = np.zeros(lado, int); F.nuevo(semilla)
