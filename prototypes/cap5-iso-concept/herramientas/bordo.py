# PROTOTYPE - NOT FOR PRODUCTION
"""El cuadrúpedo del choque: el mismo cuerpo que Ramírez mutado (el modelo del hilo del edificio, prototypes/piso7-iso-concept), con el guardapolvo bordó en vez del uniforme, como en el Cap. 5 publicado.
    python -I herramientas/bordo.py ramirez.glb modelos/cuadrupedo.glb [ver]"""
import colorsys, json, struct, sys
import numpy as np
b = bytearray(open(sys.argv[1], 'rb').read()); n = struct.unpack('<I', b[12:16])[0]; j = json.loads(b[20:20 + n]); o = 20 + n + 8; T = {5121: 'u1', 5123: '<u2', 5126: '<f4'}; M = {5121: 255, 5123: 65535, 5126: 1.}; vistos = {}
for m in j['meshes']:
    for p in m['primitives']:
        a = j['accessors'][p['attributes']['COLOR_0']]; v = j['bufferViews'][a['bufferView']]; k = 4 if a['type'] == 'VEC4' else 3; t = np.dtype(T[a['componentType']]); s = v.get('byteStride', t.itemsize * k); i0 = o + v.get('byteOffset', 0) + a.get('byteOffset', 0)
        for i in range(a['count']):
            q = np.frombuffer(b, t, k, i0 + i * s) / M[a['componentType']]; h, l, sat = colorsys.rgb_to_hls(*map(float, q[:3])); c = tuple(np.round(q[:3], 2)); vistos[c] = vistos.get(c, 0) + 1
            if .53 < h < .75 and sat > .12: r = colorsys.hls_to_rgb(.985, l * .95, .62); w = np.array([*r, *q[3:]]) * M[a['componentType']]; b[i0 + i * s:i0 + i * s + t.itemsize * k] = w.astype(t).tobytes()
if 'ver' in sys.argv: [print(c, n_) for c, n_ in sorted(vistos.items(), key=lambda q: -q[1])[:30]]
open(sys.argv[2], 'wb').write(b); print(sys.argv[2], len(b) // 1024, 'KB')
