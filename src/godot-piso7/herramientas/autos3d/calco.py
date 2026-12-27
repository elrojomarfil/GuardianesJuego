"""Pasa los modelos completos (fichas.py, micros.py) a lo que usa el juego: un casco de pocas caras que sigue la misma chapa y, para pintarlo, el auto
visto derecho de cada lado a un píxel por medida del juego (26,5 por metro). Escribe calcos/NOMBRE.npz; autos.py los pone en las calles.
   python calco.py nombre …      sin nombres, todos
La chapa se guarda aparte (cuánta hay en cada píxel y con qué tono), así un mismo modelo sirve para cualquier color."""
import os, sys
import bpy
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from mathutils import Vector
import hace, retrato
from fichas import TODOS

PPM, SS = 26.5, 4
FUERA = ('rueda', 'espejo', 'luna', 'brazo', 'antena', 'base-antena', 'larguero', 'pata', 'parante-porta', 'travesano', 'varilla', 'bulto', 'cinta', 'soga', 'manija-valija', 'barrat', 'barrav', 'barraw', 'estribo', 'pe', 'barrero', 'bat', 'esc', 'aleron') # va modelado aparte, en autos.py
es_fuera = lambda p: p.startswith(FUERA) and p != 'espejo-tapa'
VISTAS = {'d': ((0, 1, 0), 0), 'i': ((0, -1, 0), 0), 'f': ((-1, 0, 0), 1), 'a': ((1, 0, 0), 1), 't': ((0, 0, -1), 0)} # el lado derecho, el izquierdo, la trompa, la cola, de arriba


def pinta(E, dirr, U, V, punto, pieza=None):
    """Las capas de una vista derecha: lo que no es chapa (rgb), cuánta chapa y qué tono, y si hay algo."""
    h, w = len(V), len(U); resto, chapa, hay = np.zeros((h, w, 3)), np.zeros((h, w)), np.zeros((h, w)); D = Vector(dirr); d = np.array(dirr, float); rc = E.bvh.ray_cast; vidrio = np.zeros((h, w))
    omite = {i for i, p in enumerate(E.partes) if (es_fuera(p) if pieza is None else p != pieza and not p.startswith(pieza))}; hueco = {i for i, p in enumerate(E.partes) if p.startswith(('pasarruedas', 'fondo-rueda'))}
    for j, b in enumerate(V):
        for i, a in enumerate(U):
            o = Vector(punto(a, b)); t = 1.; tinte = None
            for _ in range(24):
                p, _, k, _ = rc(o, D)
                if k is None: break
                if E.P[k] in omite: o = p + D * .001; continue
                if E.tipo[E.M[k]] == 'vidrio':
                    if tinte is None: tinte = (np.array(p), k)
                    o = p + D * .002; continue
                break
            if k is None and tinte is None or k is not None and E.P[k] in hueco and tinte is None: continue
            hay[j, i] = 1
            if k is None or E.P[k] in hueco: c, m, f = np.array((26, 32, 42.)), None, 1.
            else:
                m = E.M[k]; P = np.array(p); n = E.normal(k, P); c = E.color[m]
                if m in E.chapa and E.lisa is not None:
                    q = E.lisa.bvh.find_nearest(p)
                    if q[0] is not None and q[3] < .012: n = E.lisa.nv[list(E.lisa.F[q[2]])].mean(0); n = n / max(np.linalg.norm(n), 1e-9)
                n = n if n @ d < 0 else -n; T = E.tipo[m]
                if T == 'cromo': f = 1.12 if n[2] > .35 else .98 if n[2] > -.1 else .62
                elif T == 'luz': f = 1.
                else: f = .84 + .34 * n[2] + .10 * abs(n @ d); f = min((.62, .74, .86, .96, 1.06, 1.18), key=lambda v: abs(v - f))
            if tinte is not None: # el vidrio: lo de adentro apagado y el reflejo en diagonal
                P = tinte[0]; w_ = (P @ np.array((.8, .25, .62))) % (.62 if E.V[:, 0].max() < 8 else 1.1); c = c * f * .62 + np.array((44, 60, 74)) * .55; f = 1.; m = None; vidrio[j, i] = 1
                if w_ < .1 or .15 < w_ < .19: c = c + (np.array((150, 176, 190)) - c) * .32
            if m is not None and E.mats[m].name.split('.')[0] == 'chapa': chapa[j, i] = f
            else: resto[j, i] = np.clip(c * f, 0, 255)
    return resto, chapa, hay, vidrio


def achica(X): h, w = X.shape[0] // SS, X.shape[1] // SS; return X[:h * SS, :w * SS].reshape(h, SS, w, SS, *X.shape[2:]).mean((1, 3))


def simple(P, tol):
    """Los puntos del contorno que hacen falta para no apartarse más que tol."""
    def corta(a, b):
        if b - a < 2: return []
        u = P[b] - P[a]; d = np.abs(np.cross(np.r_[u, 0], np.c_[P[a + 1:b] - P[a], np.zeros(b - a - 1)])[:, 2]) / max(np.linalg.norm(u), 1e-9); i = int(d.argmax()) + a + 1
        return corta(a, i) + [i] + corta(i, b) if d.max() > tol else []
    return [0, *corta(0, len(P) - 1), len(P) - 1]


def calca(nombre):
    from scipy import ndimage
    from taller import parejo
    c = hace.arma(nombre); f = c.f; E = retrato.Escena(c); L = f['L']; W = float(c.V[:, :, 1].max()); H = float(c.V[:, :, 2].max()); micro = L > 8; g = 1 / (PPM * SS); sale = {}
    bocas = list(zip(f['ejes'], f.get('boca', (1.13, 1.13))))
    U = lambda n: (np.arange(n * SS) + .5) * g; na, nh, nb = [int(np.ceil(v * PPM)) + 1 for v in (L, H, W)]; A, Z, B = U(na), H + .5 / PPM - U(nh), U(nb)
    puntos = {'d': lambda a, z: (a, -4, z), 'i': lambda a, z: (a, 4, z), 'f': lambda y, z: (L + 3, y, z), 'a': lambda y, z: (-3, y, z), 't': lambda a, y: (a, y, 6)}
    for v, (d, k) in VISTAS.items():
        if v == 'i' and not micro: continue
        ancho = np.r_[-B[::-1], B] if k else A; alto = B if v == 't' else Z; X = list(pinta(E, d, ancho, alto, puntos[v]))
        for T in c.trazos: # las hendijas, de un píxel fino
            T = np.asarray(T); i, j = {0: (0, 2), 1: (1, 2)}[k] if v != 't' else (0, 1); lado = {'d': T[:, 1].mean() < 0, 'i': T[:, 1].mean() > 0, 'f': T[:, 0].min() > L * .55, 'a': T[:, 0].max() < L * .4, 't': T[:, 2].min() > H * .4 and T[:, 1].mean() > -.02}[v]
            if not lado: continue
            N = np.concatenate([np.linspace(a, b, 30) for a, b in zip(T, T[1:])]); x = ((N[:, i] - ancho[0]) / g + .5).astype(int); y = ((N[:, j] - alto[0]) / (alto[1] - alto[0]) + .5).astype(int)
            for q in range(3): u, w = np.clip(x + (q if abs(np.ptp(x)) < abs(np.ptp(y)) else 0), 0, X[1].shape[1] - 1), np.clip(y + (0 if abs(np.ptp(x)) < abs(np.ptp(y)) else q), 0, X[1].shape[0] - 1); X[1][w, u] = np.minimum(X[1][w, u], .3)
        R, C, Y, G_ = [achica(q) for q in X]; ok = Y > .5; Y_ = np.maximum(Y, .01); R, C, G_ = R / Y_[..., None], C / Y_, G_ / Y_ # y el borde se estira hacia afuera, salvo en las bocas de las ruedas
        ii = ndimage.distance_transform_edt(~ok, return_distances=False, return_indices=True); R, C, G_ = R[ii[0], ii[1]], C[ii[0], ii[1]], G_[ii[0], ii[1]]; lleno = np.ones_like(ok) # por las bocas se ve el hueco
        if v in 'di':
            a, z = np.meshgrid((np.arange(na) + .5) / PPM, H - np.arange(nh) / PPM)
            for e, kb in bocas: lleno &= np.hypot(a - e, z - f['R'] - .015) > f['R'] * kb
        sale[v] = np.dstack([R, C * 128, lleno * 255, G_ * 255]).clip(0, 255).astype('u1')
    e = f['ejes'][1]; n = int(round(f['R'] * 2 * PPM)); u = (np.arange(n * SS) + .5) / (n * SS) * 2 * f['R'] - f['R']; X = pinta(E, (0, 1, 0), e + u, f['R'] - u, puntos['d'], f'rueda{e:.1f}-1'); Y = achica(X[2]); C = achica(X[1] / 1.); sale['rueda'] = np.dstack([achica(X[0]) / np.maximum(Y, .01)[..., None], C / np.maximum(Y, .01) * 128, (Y > .45) * 255, Y * 0]).clip(0, 255).astype('u1')
    sale['rueda_y'] = np.array([E.V[E.F[np.isin(E.P, [i for i, p in enumerate(E.partes) if p.startswith(f'rueda{x:.1f}1')])]].reshape(-1, 3)[:, 1].max() for x in f['ejes']])
    P = parejo(c.perfil, f.get('n', 190)); m = c.V.shape[1]; medio = 75 if m > 140 else m // 2 + 1
    for sufijo, tol, cols in (('', .012 if not micro else .02, (5, 14, 26, 38, 47, 54, 60, 72)), ('_lejos', .05, (5, 26, 44, 54, 72))):
        filas = simple(P, tol); cc = [min(q, m // 2) for q in cols]; cc[-1] = m // 2; todas = cc + [m - q for q in cc[:-1][::-1]]; sale['V' + sufijo], sale['N' + sufijo] = c.V[filas][:, todas].astype('f4'), c.nv.reshape(c.V.shape)[filas][:, todas].astype('f4')
    np.savez_compressed(f'{os.path.dirname(os.path.abspath(__file__))}/calcos/{nombre}.npz', L=L, W=W, H=H, R=f['R'], ejes=f['ejes'], color=f['color'], micro=micro, **sale); print(nombre, sale['V'].shape, sale['V_lejos'].shape, {k: v.shape for k, v in sale.items() if k in VISTAS}, flush=True)


if __name__ == '__main__':
    os.makedirs(os.path.dirname(os.path.abspath(__file__)) + '/calcos', exist_ok=True)
    for n in sys.argv[1:] or TODOS: calca(n)
