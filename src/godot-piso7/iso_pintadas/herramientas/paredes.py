"""Busca paredes lisas donde quepa una pintada: lee un .glb de una calle y lista, de mayor a menor, los rectángulos libres (sin ventanas, puertas ni nada adelante) que miran a la cámara.
    python iso_pintadas/herramientas/paredes.py iso_cap6/modelos/espana.glb [x0 x1 z0 z1]       → x z (el centro), giro, ancho, desde y hasta qué altura, material, objeto"""
import json, struct, sys
import numpy as np
PASO = .1; ALTO = 5.2

def lee(ruta):
    """Los triángulos del modelo: (n, 3, 3), y de cada uno el objeto y el material."""
    b = open(ruta, 'rb').read(); n = struct.unpack_from('<I', b, 12)[0]; j = json.loads(b[20:20 + n]); datos = b[28 + n:]
    def saca(i):
        a = j['accessors'][i]; v = j['bufferViews'][a['bufferView']]; t = {5126: '<f4', 5125: '<u4', 5123: '<u2', 5121: 'u1'}[a['componentType']]; k = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4}[a['type']]
        o = v.get('byteOffset', 0) + a.get('byteOffset', 0); s = v.get('byteStride'); assert not s or s == np.dtype(t).itemsize * k
        return np.frombuffer(datos, t, a['count'] * k, o).reshape(-1, k)
    T, de = [], []
    for o in j['nodes']:
        if 'mesh' not in o: continue
        for p in j['meshes'][o['mesh']]['primitives']:
            P = saca(p['attributes']['POSITION']).astype(float) + o.get('translation', (0, 0, 0)); t = P[saca(p['indices']).ravel()].reshape(-1, 3, 3); T.append(t); de += [(o.get('name', ''), j['materials'][p['material']]['name'])] * len(t)
    return np.concatenate(T), de

def mayor(L):
    """El rectángulo libre más grande de una grilla de sí y no, sin pasar de 1,9 m de alto: (área, fila, columna, alto, ancho)."""
    h = np.zeros(L.shape[1], int); mejor = (0, 0, 0, 0, 0)
    for f in range(L.shape[0]):
        h = np.where(L[f], h + 1, 0); pila = []
        for c in range(len(h) + 1):
            a = h[c] if c < len(h) else 0; ini = c
            while pila and pila[-1][1] >= a:
                ini, k = pila.pop(); u = min(k, int(1.9 / PASO)); w = c - ini
                if k >= 9 and w * u * (1 + .02 * u) > mejor[0]: mejor = (w * u * (1 + .02 * u), f - k + 1, ini, k, w)
            pila.append((ini, a))
    return mejor

def busca(T, de, marco=None, minimo=2.4):
    n = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0]); l = np.linalg.norm(n, axis=1); n = n / np.maximum(l, 1e-9)[:, None]; c = T.mean(1)
    mira = (np.abs(n[:, 1]) < .05) & (n @ np.array((.707, 0, .707)) > .3) & (T[:, :, 1].min(1) < 2.6) & (l > 1e-4) # la cámara está al sudeste
    grupos = {}
    for i in np.nonzero(mira)[0]:
        if marco and not (marco[0] < c[i, 0] < marco[1] and marco[2] < c[i, 2] < marco[3]): continue
        if de[i][0].split('_')[0] in ('fijo', 'fondo', 'suelo'): continue
        g = round(np.degrees(np.arctan2(n[i, 0], n[i, 2])), 0); d = round(float(c[i] @ n[i]), 1); grupos.setdefault((g, d, *de[i]), []).append(i)
    res = []
    for (g, d, obj, m), I in grupos.items():
        N = n[I].mean(0); N /= np.linalg.norm(N); U = np.array((N[2], 0, -N[0])); D = float(np.mean(c[I] @ N)); u = T[I] @ U; u0, u1 = u.min(), u.max()
        if u1 - u0 < minimo: continue
        W = int((u1 - u0) / PASO) + 1; H = int(ALTO / PASO); hay = np.zeros((H, W), bool); tapa = np.zeros((H, W), bool)
        def pinta(G, t):
            a = np.stack([(t @ U - u0) / PASO, t[:, 1] / PASO], 1); x0, y0 = np.maximum(np.floor(a.min(0)).astype(int), 0); x1, y1 = np.minimum(np.ceil(a.max(0)).astype(int) + 1, (W, H))
            if x1 <= x0 or y1 <= y0: return
            X, Y = np.meshgrid(np.arange(x0, x1) + .5, np.arange(y0, y1) + .5); s = [(a[(k + 1) % 3, 0] - a[k, 0]) * (Y - a[k, 1]) - (a[(k + 1) % 3, 1] - a[k, 1]) * (X - a[k, 0]) for k in range(3)]
            G[y0:y1, x0:x1] |= np.all([q >= -.01 for q in s], 0) | np.all([q <= .01 for q in s], 0)
        for i in I: pinta(hay, T[i])
        pr = T @ N - D; uu = T @ U
        for i in np.nonzero((pr.max(1) > .012) & (pr.min(1) < 1.1) & (uu.max(1) > u0) & (uu.min(1) < u1) & (T[:, :, 1].min(1) < ALTO))[0]:
            if 'suelo' not in de[i][1]: pinta(tapa, T[i])
        L = hay & ~tapa
        for _ in range(12):
            a, f, k, h, w = mayor(L)
            if w * PASO < minimo: break
            q = U * (u0 + (k + w / 2) * PASO) + N * D; res.append((w * h * PASO ** 2, q[0], q[2], g, w * PASO, f * PASO, (f + h) * PASO, m, obj)); L[f:f + h, k:k + w] = False
    return sorted(res, reverse=True)

if __name__ == '__main__':
    for r in busca(*lee(sys.argv[1]), [float(a) for a in sys.argv[2:6]] or None): print('x %7.2f z %7.2f  giro %4d  ancho %5.1f  y %.1f a %.1f  %s  %s' % (*r[1:7], r[7], r[8]))
