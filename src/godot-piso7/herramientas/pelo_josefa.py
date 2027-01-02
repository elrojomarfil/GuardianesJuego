"""El pelo de Josefa, el mismo en todos sus modelos en 3D (pedidos de Cris, 2/1/2027): estirado hacia una cola alta, larga y lisa que le cae por la espalda, con la vincha y la gomita mostaza y sin aros, como en la cinemática de Ramírez.
Lo usan iso_edificio/herramientas/josefa.py e iso_cap6/herramientas/josefa.py y, por ellos, el sueño (iso_sueno) y la nave (iso_nodriza). Las medidas, en píxeles del juego (26 por metro)."""
import math
import numpy as np
PIEL = 'a0694a'; PELO, PELO2, MECHON, MOSTAZA = '2c1a14', '432720', '5a382a', 'd8a032'
HUESOS = ['cola1', 'cola2', 'cola3', 'cola4']
TRAMO = 4.1; LARGO = TRAMO * 4; PARTES = 2 # cada hueso son dos tramitos de la cuenta
ANCHO = ([0, .05, .2, .4, .65, .85, 1.], [.95, 1.3, 2.1, 2.35, 2.05, 1.45, .4]) # medio ancho según lo que se aleja de la gomita
def nace(c): return np.array((-2.7, 0, c['cab'] + 7.1))
def _pesos(x):
    """De qué huesos cuelga lo que está a x de la gomita: se reparte entre los dos vecinos, para que se doble sin quiebres."""
    q = min(max(x / TRAMO - .5, 0.), 2.999); i = int(q); w = q - i; w = w * w * (3 - 2 * w); return {HUESOS[i]: 1 - w, HUESOS[i + 1]: w}
def _mechon(m, y, z, ancho, grueso, largo, color, n=10, k=12):
    """Un mechón estirado para atrás (x negativo); z es el lado de afuera."""
    V, H = [], []
    for i in range(k):
        t = i / (k - 1); x = largo * t; u = np.interp(x / LARGO, *ANCHO); pu = min(1., (1 - t) * 3.5 + .12); abre = u / 2.15
        for j in range(n): w = 2 * math.pi * j / n; V.append((-x, y * abre + math.cos(w) * ancho * abre * pu, z * abre + math.sin(w) * grueso * abre * pu)); H.append(_pesos(x))
    F = [(i * n + j, (i + 1) * n + j, (i + 1) * n + (j + 1) % n, i * n + (j + 1) % n) for i in range(k - 1) for j in range(n)] + [tuple(range(n)), tuple(range((k - 1) * n, k * n))[::-1]]
    m.mete(np.array(V), F, H, color, 'cabeza')
def peina(m, c, gomita=MOSTAZA, vincha=MOSTAZA):
    """El casco de pelo, el flequillo, la vincha, la gomita, la cola y la boca. gomita o vincha en None: no lleva."""
    q = np.array((.5, 0, c['cab'] + 3.)); B = lambda p, r, k, n=8: m.huevo(q + np.array(p, float), r, 'cabeza', k, 'cabeza', n)
    B((-.8, 0, 1.5), (3.45, 3.35, 3.3), PELO, 10); B((-.6, 0, 3.3), (3., 2.8, 1.7), PELO, 9); B((-2.3, 0, 3.1), (1.7, 1.9, 1.5), PELO) # estirado, sube hasta la gomita
    B((2.35, 0, 2.95), (1.25, 2.35, .85), PELO); [B((2.1, s * 2.15, 2.1), (.9, .65, 1.2), PELO2, 6) for s in (-1, 1)]; [B((1.1, s * 2.85, .1), (.65, .4, 2.1), PELO2, 6) for s in (-1, 1)]; B((3.3, 0, -1.9), (.6, .9, .4), '7a3434', 5)
    if vincha: m.tubo(q + (.45, 0, 3.15), q + (.6, 0, 3.65), 3.4, 3.2, 'cabeza', vincha, 'cabeza', False, .97, m=16)
    for y, z, a, g, l, k in ((0, 0, 2.0, 1.25, .96, PELO), (-1.05, .5, .85, .95, .9, PELO2), (1.05, .5, .85, .95, 1., PELO2), (.1, .95, .7, .6, .93, MECHON), (-.55, .75, .5, .7, 1., PELO), (.65, .8, .5, .65, .86, PELO)): _mechon(m, y, z, a, g, l * LARGO, k)
    if gomita: m.tubo((.1, 0, 0), (-.5, 0, 0), 1., 1.05, 'cola1', gomita, 'cabeza')
def con_cola(L, c, fps, rep, vel=0., agua=False, espalda=0.):
    """La cola, calculada como una soga con peso: queda atrás al correr, se apoya en la cabeza y en la espalda, y no las atraviesa.
    vel: a cuántos píxeles por segundo va. agua: flota (los tubos). espalda: cuánto más afuera está lo que lleva puesto (el aire del traje)."""
    n = len(L); N = 4 * PARTES; l = TRAMO / PARTES; sub = 8; dt = 1 / fps / sub; raiz = nace(c); H = c['hombro']; centro = np.array((-.3, 0, c['cab'] + 4.5)); vivo = n - 1 if rep else n
    g = np.array((-.5 * vel, 0, -14.)) if agua else np.array((-1.15 * vel, 0, -210.)); freno = math.exp(-(6. if agua else 3.2) * dt); en = lambda M, p: M[:3, :3] @ p + M[:3, 3]
    firme = np.array([0, 0] + [60.] * 2 + [28.] * (N - 3))[:, None] # el pelo no se quiebra: quiere seguir derecho
    vueltas = max(2, math.ceil(4. * fps / vivo)) + 1 if rep else 1; quieta = 0 if rep else round(3. * fps); P = A = None; sale = []
    for w in range(vueltas * vivo + quieta):
        i = w % vivo if rep else max(0, w - quieta); j = (i - 1) % vivo if rep else max(0, i - 1); O, Q = L[i], L[j]
        for s in range(sub):
            f = (s + 1) / sub; mez = {h: Q[h] + (O[h] - Q[h]) * f for h in ('cabeza', 'pecho', 'lomo')}; C = mez['cabeza']; a = en(C, raiz); fuera = C[:3, :3] @ np.array((-.86, 0, .5))
            if P is None: P = np.array([a + fuera * l * k for k in range(N + 1)]); A = P.copy()
            v = (P - A) * freno; A = P.copy(); d = np.zeros_like(P); d[2:] = P[1:-1] * 2 - P[:-2] - P[2:]; P = P + v + (g + d * firme) * dt * dt; P[0] = a; P[1] += (a + fuera * l - P[1]) * .5
            for _ in range(10):
                P[0] = a
                for k in range(N):
                    d = P[k + 1] - P[k]; e = np.linalg.norm(d); d *= (e - l) / max(e, 1e-6)
                    if k: P[k] += d * .5; P[k + 1] -= d * .5
                    else: P[1] -= d
                for k in range(1, N + 1):
                    gr = np.interp(k / N, *ANCHO) * .55; o = en(C, centro); d = P[k] - o; e = np.linalg.norm(d)
                    if e < 3.4 + gr: P[k] = o + d / max(e, 1e-6) * (3.4 + gr)
                    M = mez['pecho'] if en(np.linalg.inv(mez['pecho']), P[k])[2] > H - 7 else mez['lomo']; p = en(np.linalg.inv(M), P[k]); tope = -np.interp(p[2], [H - 16, H - 11, H - 7, H - 3, H, H + 2, H + 4], [3.9, 3.3, 3.5, 3.6, 2.9, 2., 1.2]) - gr - espalda * (1 if p[2] < H - .5 else max(0., 1 - (p[2] - H + .5) / 2.5))
                    if p[0] > tope and p[0] < 3.5 and p[2] < H + 4 and abs(p[1]) < 5.5: p[0] = tope; P[k] = en(M, p)
                    P[k][2] = max(P[k][2], .9)
        if w >= vueltas * vivo + quieta - vivo or not rep and w >= quieta: sale.append((i, P.copy()))
    for i, P in sale[-vivo:]:
        al = L[i]['cabeza'][:3, 1]; tr = L[i]['pecho'][:3, 1]; y0 = None
        for b, h in enumerate(HUESOS):
            u, z = P[b * PARTES], P[(b + 1) * PARTES]; x = (u - z) / np.linalg.norm(u - z); y = (al + (tr - al) * b / 3); y = y - x * (x @ y)
            if np.linalg.norm(y) < .25 and y0 is not None: y = y0 - x * (x @ y0)
            y0 = y = y / np.linalg.norm(y); T = np.eye(4); T[:3, :3] = np.stack([x, y, np.cross(x, y)], 1); T[:3, 3] = u + x * TRAMO * b; L[i][h] = T
    if rep: L[-1] = {**L[-1], **{h: L[0][h] for h in HUESOS}}
    return L
