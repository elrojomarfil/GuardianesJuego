"""El relieve de los pisos y las paredes: sale de arte/capas.png y queda en arte/relieve.png, con las mismas capas en el mismo orden.
r y g: para dónde se inclina la superficie (0,5 es plana); b: cuánto brilla (la madera encerada y los azulejos sí, la cal no).
    python herramientas/relieve.py"""
import os
import numpy as np
from PIL import Image
from scipy.ndimage import median_filter, gaussian_filter, label
from arte import CAPAS, N, RAIZ
R = np.random.default_rng(311)
# capa: (hondo de las juntas, cuánto se ladea cada tabla o baldosa, ondas del revoque, brillo)
QUE = {'parquet': (.55, .10, .10, .55), 'parquet7a': (.65, .16, .25, .22), 'parquet6a': (.55, .11, .12, .50), 'cocina': (.45, .05, .08, .55), 'cocina7a': (.55, .09, .25, .25), 'azulejo': (.50, .05, .05, .75), 'azulejo7a': (.55, .08, .15, .35),
    'granito': (.45, .03, .08, .60), 'alfombra': (.12, 0, .35, 0), 'papel': (.22, 0, .22, 0), 'papel6a': (.20, 0, .30, 0), 'pared': (.15, 0, .50, 0), 'pared6b': (.15, 0, .50, 0), 'pared7a': (.30, 0, 1.0, .10), 'paredcocina': (.45, .03, .25, .40), 'paredpasillo': (.60, .04, .28, .22),
    'puerta': (.60, 0, .06, .22), 'hormigon': (.30, 0, .90, 0), 'paredescalera': (.15, 0, .55, .15),
    'marmol': (.40, .02, .06, .75), 'paredhall': (.40, .03, .15, .30), 'paredtaller': (.35, 0, .70, 0), 'pisotaller': (.40, .03, .60, .12), 'calle': (.40, 0, .80, .10)}
ZOCALO = ('pared', 'pared6b', 'pared7a', 'papel', 'papel6a')
def liso(s): a = gaussian_filter(R.standard_normal((N, N)), s, mode='wrap'); return a / a.std()
def relieve(n, a):
    if n not in QUE: return np.dstack([np.full((N, N), 128), np.full((N, N), 128), np.zeros((N, N))]).astype('u1')
    junta, ladeo, onda, brillo = QUE[n]; l = a.mean(2) / 255; m = median_filter(l, 5, mode='wrap'); g = np.clip(((m - l) / np.maximum(m, .05) - .09) / .25, 0, 1)
    if n in ('cocina', 'cocina7a'): y, x = np.mgrid[:N, :N]; g = ((x % 8 == 0) | (y % 8 == 0)) * 1. # el damero: los dos colores están al mismo alto
    h = -junta * g + onda * (.16 * liso(1.1) + .55 * liso(4)) * .5
    if n in ZOCALO: h[-4:] += .7; h[-5] += .25
    if n == 'pared7a': h += .5 * gaussian_filter((l < np.percentile(l, 30)) * 1., 1.2, mode='wrap') # la humedad infla el revoque
    dx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) / 2; dy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) / 2
    if ladeo: q, k = label(g < .4); t = R.normal(0, ladeo, (k + 1, 2)); t[0] = 0; dx += t[q, 0]; dy += t[q, 1]
    if n in ZOCALO: dy[0] = 0; dy[-1] = 0
    b = brillo * (1 - .8 * g) * np.clip(1 - .25 * onda * np.abs(liso(5)), .3, 1)
    return np.dstack([np.clip(dx * .5 + .5, 0, 1) * 255 + .5, np.clip(dy * .5 + .5, 0, 1) * 255 + .5, b * 255]).clip(0, 255).astype('u1')
if __name__ == '__main__':
    c = np.asarray(Image.open(f'{RAIZ}/arte/capas.png').convert('RGB')).astype(float); Image.fromarray(np.concatenate([relieve(n, c[i * N:i * N + N]) for i, n in enumerate(CAPAS)])).save(f'{RAIZ}/arte/relieve.png'); print(len(CAPAS), 'capas')
