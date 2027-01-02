"""Qué está verde de verdad en el Valle de Uco en enero, para los vuelos del Cap. 2: la imagen de Sentinel-2 del 11 de enero de 2026 (10 m por píxel).
   python3 herramientas/vuelo_verde.py      la baja a /tmp/v/verde.npz (rasterio, pyproj, scipy); después la usan vuelo_mapa.py y vuelo_lejos.py
Contiene datos modificados de Copernicus Sentinel 2026."""
import math, os
import numpy as np
AQUI = '/tmp/v/verde.npz'; CAJA = (-69.18, -33.62, -68.94, -33.30); DIA = '20260111'
def baja():
    import rasterio
    from rasterio.windows import from_bounds
    from rasterio.warp import transform_bounds
    from concurrent.futures import ThreadPoolExecutor
    os.environ.update(GDAL_DISABLE_READDIR_ON_OPEN='EMPTY_DIR', CPL_VSIL_CURL_ALLOWED_EXTENSIONS='.tif')
    def una(q):
        with rasterio.open(f'/vsicurl/https://sentinel-cogs.s3.us-west-2.amazonaws.com/sentinel-s2-l2a-cogs/19/H/{q[0]}/2026/1/S2A_19H{q[0]}_{DIA}_0_L2A/{q[1]}.tif') as d:
            w = from_bounds(*transform_bounds('EPSG:4326', d.crs, *CAJA), d.transform).round_offsets().round_lengths(); tr = d.window_transform(w); return q, d.read(1, window=w, boundless=True, fill_value=0).astype('f4') / 10000, (tr.c, tr.f)
    with ThreadPoolExecutor(8) as e: R = {q: (a, o) for q, a, o in e.map(una, [(t, b) for t in ('DC', 'DD') for b in ('B04', 'B03', 'B02', 'B08')])}
    c = [np.where(R['DC', b][0] > 0, R['DC', b][0], R['DD', b][0]) for b in ('B04', 'B03', 'B02', 'B08')]; o = R['DC', 'B04'][1]
    np.savez_compressed(AQUI, rgb=np.stack(c[:3], -1).astype('f2'), ndvi=((c[3] - c[0]) / (c[3] + c[0] + 1e-4)).astype('f2'), x0=o[0], y0=o[1])
def lugar(lon, lat, rumbo, KY=110900):
    """Devuelve f(x, u): cuánto verde hay (0 pelado, 1 tupido) y el color, en las medidas de ese lugar del vuelo."""
    from pyproj import Transformer
    from scipy.ndimage import map_coordinates
    z = np.load(AQUI); T = Transformer.from_crs(4326, 32719, always_xy=True); nd = z['ndvi'].astype('f4'); rgb = z['rgb'].astype('f4'); kx = 111320 * math.cos(math.radians(lat)); a = math.radians(rumbo); c, s = math.cos(a), math.sin(a)
    def f(x, u, color=False):
        x, u = np.asarray(x, 'f8'), np.asarray(u, 'f8'); e, n = T.transform(lon + (x * c + u * s) / kx, lat + (-x * s + u * c) / KY); p = [(z['y0'] - n) / 10 - .5, (e - z['x0']) / 10 - .5]
        v = np.clip((map_coordinates(nd, p, order=1, mode='nearest') - .14) / .56, 0, 1) ** .75; return (v, np.stack([map_coordinates(rgb[..., k], p, order=1, mode='nearest') for k in range(3)], -1)) if color else v
    return f
if __name__ == '__main__': baja()
