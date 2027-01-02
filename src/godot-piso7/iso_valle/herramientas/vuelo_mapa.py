"""El suelo de los dos vuelos del Cap. 2, sacado del mapa real: tres ventanas por vuelo, a escala, giradas para que el avión vaya siempre hacia adelante (-z).
   python3 herramientas/vuelo_mapa.py [bajar]       (pyarrow y shapely; con "bajar" vuelve a traer los datos de Overture Maps a /tmp/v)
Escribe datos/vuelo/<ventana>.png (qué hay en cada medio metro: r el tipo, g para dónde van las hileras, b el lote) y <ventana>.bin (casas, autos, hileras y árboles).
© colaboradores de OpenStreetMap, Microsoft y Google, por Overture Maps, ODbL. De verdad: calles, ríos, canales, lotes, casas. Estimado: alturas, colores, árboles, para dónde van las hileras."""
import json, math, os, pickle, random, sys
import numpy as np
from PIL import Image, ImageDraw
from shapely import from_wkb, affinity, constrained_delaunay_triangles
from shapely.geometry import box, Point, LineString
from shapely.strtree import STRtree
import vuelo_verde
RAIZ = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'); TMP = '/tmp/v'; KY = 110900; PX = 2; W = 150; ATRAS, MAS = 130, 220
CAJA = (-69.22, -33.62, -68.80, -32.89); CAPAS = [('transportation', 'segment'), ('base', 'water'), ('base', 'land_use'), ('buildings', 'building')]
def bajar():
    import pyarrow.compute as pc, pyarrow.dataset as ds, pyarrow.fs as fs
    os.makedirs(TMP, exist_ok=True); s3 = fs.S3FileSystem(anonymous=True, region='us-west-2'); b = lambda k: pc.field('bbox', k)
    for t, k in CAPAS:
        cols = ['names', 'num_floors', 'geometry'] if k == 'building' else ['subtype', 'class', 'names', 'geometry']; d = ds.dataset(f'overturemaps-us-west-2/release/2026-12-16.0/theme={t}/type={k}/', filesystem=s3, format='parquet')
        pickle.dump(d.to_table(columns=cols, filter=(b('xmin') < CAJA[2]) & (b('xmax') > CAJA[0]) & (b('ymin') < CAJA[3]) & (b('ymax') > CAJA[1])).to_pylist(), open(f'{TMP}/{k}.pkl', 'wb'))
if 'bajar' in sys.argv: bajar()
DATOS = {k: [(r, from_wkb(r['geometry'])) for r in pickle.load(open(f'{TMP}/{k}.pkl', 'rb'))] for _, k in CAPAS}

# nombre: (lon, lat, rumbo, corrido al costado, corrido adelante, largo)
def corre(lon, lat, r, x, u): a = math.radians(r); return lon + (x * math.cos(a) + u * math.sin(a)) / (111320 * math.cos(math.radians(lat))), lat + (-x * math.sin(a) + u * math.cos(a)) / KY
CANCHA = next(g for r, g in DATOS['land_use'] if r['class'] == 'pitch' and g.contains(Point(-68.83917, -32.92032))).centroid
VENTANAS = {
    'n1': (*corre(-69.1326, -33.3541, 28, 30, 60), 28, 1010), # las viñas al norte del aeroclub y el arroyo Anchayuyo
    'n2': (*corre(-68.875, -33.062, 0, 440, 1000), 8, 1010), # la Ruta 40 cruza el río Mendoza
    'n3': (*corre(CANCHA.x, CANCHA.y, 78.6, 0, -1070), 78.6, 1010), # Godoy Cruz, el canal, y la cancha de Gambarte: el medio queda 1070 m adelante
    's1': (*corre(-69.1326, -33.3541, 150, 40, 90), 150, 822), # las fincas al sur
    's2': (*corre(-69.008, -33.535, 200, -140, 900), 200, 822), # la Ruta 40 y el arroyo Guiñazú
    's3': (*corre(-69.012, -33.556, 195, 150, -640), 195, 1000)} # la entrada a Tunuyán: la huella está en los lotes de al lado de la ruta
MONTE, VINIA, LABRADO, FRUTAL, PASTO, PATIO, ASFALTO, TIERRA, AGUA, RIPIO, VEREDA, CANCHA_, RAYA, LOSA, AZUL = range(15)
USO = {'vineyard': VINIA, 'farmland': LABRADO, 'orchard': FRUTAL, 'park': PASTO, 'grass': PASTO, 'pitch': PASTO, 'meadow': PASTO, 'garden': PASTO, 'golf_course': PASTO, 'recreation_ground': PASTO, 'residential': PATIO, 'farmyard': PATIO, 'industrial': PATIO, 'commercial': LOSA, 'retail': LOSA, 'school': PATIO, 'construction': PATIO, 'stadium': LOSA}
ANCHO = {'motorway': 11, 'trunk': 10, 'primary': 10, 'secondary': 9, 'tertiary': 8, 'residential': 7, 'living_street': 5.5, 'unclassified': 6, 'service': 4, 'track': 3.4, 'unknown': 4}
CASA = [(214, 204, 186), (196, 172, 140), (222, 196, 160), (178, 126, 98), (232, 228, 218), (170, 160, 150), (202, 150, 118), (190, 200, 196)]; TECHO = [(150, 150, 152), (176, 176, 178), (132, 126, 122), (168, 92, 66), (150, 80, 58), (190, 192, 196), (120, 124, 132)]; AUTO = [(200, 200, 204), (150, 40, 36), (60, 74, 110), (40, 42, 48), (226, 222, 212), (120, 128, 120)]

def ventana(nom):
    lon, lat, rumbo, L = VENTANAS[nom]; R = random.Random(nom); kx = 111320 * math.cos(math.radians(lat)); a = math.radians(rumbo); c, s = math.cos(a), math.sin(a)
    M = [c * kx, -s * KY, s * kx, c * KY, -(c * kx * lon - s * KY * lat), -(s * kx * lon + c * KY * lat)]; B = box(-W, -ATRAS, W, L + MAS); d = (L + 500) / 85000
    def capa(n):
        for r, g in DATOS[n]:
            b = g.bounds
            if b[0] > lon + d or b[2] < lon - d or b[1] > lat + d or b[3] < lat - d: continue
            g = affinity.affine_transform(g, M).buffer(0) if 'Poly' in g.geom_type else affinity.affine_transform(g, M)
            if g.intersects(B): yield r, g
    AN, AL = 2 * W * PX, (L + MAS + ATRAS) * PX; im = {k: Image.new('L', (AN, AL), v) for k, v in (('t', PATIO if nom == 'n3' else MONTE), ('g', 0), ('v', 0))}; D = {k: ImageDraw.Draw(v) for k, v in im.items()}; T = lambda q: [((p[0] + W) * PX, AL - (p[1] + ATRAS) * PX) for p in q]
    def pinta(g, t, ang=0, v=0):
        for p in getattr(g, 'geoms', [g]):
            if p.geom_type != 'Polygon': continue
            for k, w in (('t', t), ('g', ang), ('v', v)): D[k].polygon(T(p.exterior.coords), fill=w)
    def tipo(x, u): i, j = int((x + W) * PX), int(AL - (u + ATRAS) * PX); return im['t'].getpixel((i, j)) if 0 <= i < AN and 0 <= j < AL else -1
    uco = nom in ('n1', 's1', 's2', 's3'); verde = vuelo_verde.lugar(lon, lat, rumbo) if uco else None # en el valle, lo verde sale de la foto satelital
    casas, techos, hileras, arboles = [], [], [], [] # caras de colores; hileras (x0, u0, x1, u1); árboles (x, u, tipo, tamaño)
    V = []
    def cara(P, n, k, uv): # dos triángulos; x, y, z
        for i in (0, 1, 2, 0, 2, 3): V.extend((*P[i], *n, *k, *uv[i]))
    def bloque(g, h, muro, techo, y0=0., liso=0., chapa=0.):
        g = g.simplify(.35); q = list(g.exterior.coords)[:-1]; q = q if g.exterior.is_ccw else q[::-1]
        for (x0, u0), (x1, u1) in zip(q, q[1:] + q[:1]):
            l = math.hypot(x1 - x0, u1 - u0)
            if l < .2: continue
            cara([(x0, y0, -u0), (x1, y0, -u1), (x1, h, -u1), (x0, h, -u0)], ((u1 - u0) / l, 0, (x1 - x0) / l), (*muro, .5 if liso else 1.), [(0, y0), (l, y0), (l, h), (0, h)])
        for t in constrained_delaunay_triangles(g).geoms:
            t = list(t.exterior.coords)[:3]
            if (t[1][0] - t[0][0]) * (t[2][1] - t[0][1]) - (t[2][0] - t[0][0]) * (t[1][1] - t[0][1]) < 0: t = t[::-1]
            for x, u in t: V.extend((x, h, -u, 0, 1, 0, *techo, chapa, x, u))
    def rgb(k, f=1.): return tuple(min(1., v / 255 * f) for v in k)
    # ---------- lotes ----------
    lotes = sorted(((r, g) for r, g in capa('land_use') if r['class'] in USO), key=lambda q: -q[1].area)
    for r, g in lotes:
        t = USO[r['class']]; q = list(g.minimum_rotated_rectangle.exterior.coords); e = max(zip(q, q[1:]), key=lambda e: math.dist(*e)); ang = math.degrees(math.atan2(e[1][1] - e[0][1], e[1][0] - e[0][0])) % 180; v = R.randrange(1, 255)
        if uco and t == LABRADO: q_ = g.intersection(B); q_ = [(q_ if not q_.is_empty else g).representative_point()]; m_ = float(np.mean(verde([a.x + i * 12 for a in q_ for i in (-2, 0, 2) for j in (-2, 0, 2)], [a.y + j * 12 for a in q_ for i in (-2, 0, 2) for j in (-2, 0, 2)]))); v = 200 if m_ > .22 else 110 # cada lote, de un color: el verde que tiene en la foto
        pinta(g, t, int(ang / 180 * 255), v); g = g.intersection(B)
        if t in (VINIA, FRUTAL):
            paso = 2.6 if t == VINIA else 5.; gi = affinity.rotate(g.buffer(-3), -ang, origin=(0, 0)); x0, y0, x1, y1 = gi.bounds if not gi.is_empty else (0, 0, 0, 0); ca, sa = math.cos(math.radians(ang)), math.sin(math.radians(ang)); vuelve = lambda x, y: (x * ca - y * sa, x * sa + y * ca)
            for y in np.arange(y0 + paso / 2, y1, paso):
                o = gi.intersection(LineString([(x0 - 1, y), (x1 + 1, y)]))
                for p in getattr(o, 'geoms', [o]):
                    if p.geom_type != 'LineString' or p.length < 4: continue
                    a0, a1 = p.bounds[0], p.bounds[2]
                    if t == VINIA:
                        for k in np.arange(a0, a1 - 1, 60): hileras.append((*vuelve(k, y), *vuelve(min(k + 59., a1), y)))
                    else: arboles += [(*vuelve(k + R.uniform(-.4, .4), y + R.uniform(-.4, .4)), 2, R.uniform(.8, 1.15)) for k in np.arange(a0 + 2, a1, 4.6) if R.random() < .95]
        if t in (VINIA, FRUTAL, LABRADO): # las cortinas de álamos
            for p in getattr(g, 'geoms', [g]):
                if p.geom_type != 'Polygon': continue
                q = list(p.simplify(4).exterior.coords)
                for e0, e1 in zip(q, q[1:]):
                    l = math.dist(e0, e1)
                    if l > 60 and R.random() < .4 and max(abs(e0[0]), abs(e1[0])) < W - 1: arboles += [(e0[0] + (e1[0] - e0[0]) * k / l, e0[1] + (e1[1] - e0[1]) * k / l, 1, R.uniform(.8, 1.1)) for k in np.arange(4, l - 4, 2.7) if R.random() < .92]
    # ---------- agua ----------
    for r, g in capa('water'):
        if 'Poly' in g.geom_type: pinta(g.buffer(2.5), AZUL, 0, 20) if r['class'] == 'swimming_pool' else None; pinta(g, AZUL if r['class'] == 'swimming_pool' else AGUA, 0, 200); continue
        k = r['class']; rio = k == 'river' or 'Seco' in ((r['names'] or {}).get('primary') or ''); n = (r['names'] or {}).get('primary') or ''; w = 26 if 'Mendoza' in n else 8 if k == 'river' else 6 if rio or k == 'canal' else 2.4
        if 'Mendoza' in n: pinta(g.buffer(95), RIPIO, 0, 40); [pinta(affinity.translate(g, R.uniform(-60, 60), R.uniform(-55, 55)).buffer(R.uniform(1.5, 5)), AGUA) for _ in range(5)]
        elif k in ('river', 'stream'): pinta(g.buffer(w * .5 + 4), RIPIO, 0, 40)
        elif k == 'canal' and nom == 'n3': pinta(g.buffer(w * .5 + 1.5), LOSA)
        pinta(g.buffer(w * .5), AGUA)
        if k in ('ditch', 'canal', 'drain', 'river', 'stream') and nom != 'n3':
            for q in np.arange(0, g.length, 6): p = g.interpolate(q); R.random() < .45 and arboles.append((p.x + R.choice((-1, 1)) * (w * .5 + R.uniform(2, 5)), p.y + R.uniform(-2, 2), R.choice((0, 0, 1, 3)), R.uniform(.6, 1.)))
    # ---------- calles ----------
    calles = [(r, g) for r, g in capa('segment') if r['subtype'] == 'road' and r['class'] in ANCHO]; calles.sort(key=lambda q: ANCHO[q[0]['class']]); ciudad = nom == 'n3'; Y = lambda k: k in ('residential', 'tertiary', 'secondary', 'living_street', 'primary')
    for r, g in calles:
        if Y(r['class']): pinta(g.buffer(ANCHO[r['class']] / 2 + 3, cap_style='flat'), VEREDA if ciudad or nom == 's3' else TIERRA)
        elif r['class'] in ('motorway', 'trunk'): pinta(g.buffer(ANCHO[r['class']] / 2 + 3.5, cap_style='flat'), TIERRA)
    for r, g in calles: k = r['class']; pinta(g.buffer(ANCHO[k] / 2), TIERRA if k in ('track', 'unknown') else ASFALTO)
    for r, g in calles:
        k = r['class']
        if k in ('motorway', 'trunk', 'primary', 'secondary'):
            for q in np.arange(0, g.length - 3, 9): D['t'].line(T([g.interpolate(q).coords[0], g.interpolate(q + 4).coords[0]]), fill=RAYA)
        if Y(k) and (k != 'primary' or ciudad):
            for q in np.arange(5, g.length - 4, 9.5):
                p, p1 = g.interpolate(q), g.interpolate(q + 1); n = (-(p1.y - p.y), p1.x - p.x)
                for l in (-1, 1): w = l * (ANCHO[k] / 2 + 1.4); R.random() < (.85 if ciudad or nom == 's3' else .4) and arboles.append((p.x + n[0] * w, p.y + n[1] * w, 0, R.uniform(.75, 1.15)))
        if nom[0] == 's' and k not in ('motorway', 'trunk') and g.length > 60: # los callejones, con sus alamedas
            tt = R.choice((1, 1, 0)); qq = np.arange(3, g.length - 3, 3.1 if tt == 1 else 8.); pp = [(g.interpolate(q), g.interpolate(q + 1)) for q in qq]; ve = verde([a.x for a, _ in pp], [a.y for a, _ in pp]); w = ANCHO[k] / 2 + 2.6; l = R.choice((-1, 1))
            arboles += [(a.x - (b.y - a.y) * w * l, a.y + (b.x - a.x) * w * l, tt, R.uniform(.85, 1.2)) for (a, b), v in zip(pp, ve) if v > .3 and R.random() < .9]
        if k not in ('track', 'service', 'unknown'):
            for q in np.arange(R.uniform(5, 50), g.length - 4, 45 if ciudad else 70): # los autos que quedaron
                if R.random() > .55: continue
                p, p1 = g.interpolate(q), g.interpolate(q + 1); an = math.degrees(math.atan2(p1.y - p.y, p1.x - p.x)) + R.choice((0, 0, 0, 25, -40)); w = R.choice((-1, 1)) * ANCHO[k] * .27; n = (-(p1.y - p.y), p1.x - p.x); kk = rgb(R.choice(AUTO)); X, U = p.x + n[0] * w, p.y + n[1] * w
                if abs(X) > W - 5: continue
                caja = lambda a, b, dx=0: affinity.translate(affinity.rotate(box(-a / 2 + dx, -b / 2, a / 2 + dx, b / 2), an, origin=(0, 0)), X, U)
                bloque(caja(4.2, 1.7), .95, kk, kk, .25, 1.); bloque(caja(2.1, 1.5, -.2), 1.5, (.08, .09, .12), kk, .95, 1.)
    # ---------- casas ----------
    est = box(-75, 1070 - 79, 78, 1070 + 95) if ciudad else None; n = 0; PILETA = next((g for r, g in capa('water') if r['class'] == 'swimming_pool' and g.area > 900), Point(9999, 0))
    huella = box(-9, 640, 9, 640 + 165) if nom == 's3' else None
    for r, g in capa('building'):
        for p in getattr(g, 'geoms', [g]):
            if p.geom_type != 'Polygon' or p.area < 12 or not p.intersects(B) or (est is not None and p.intersects(est)) or (huella is not None and p.intersects(huella.buffer(22))): continue
            if ciudad and p.intersects(box(2, 860, 24, 1000)): continue # por ahí entra el avión, bajito
            if ciudad and p.intersects(PILETA): continue # el mapa la trae también como si fuera un techo
            pisos = r['num_floors'] or 0; h = pisos * 3. if pisos else 3.1 + R.random() * .8 if p.area < 260 else R.choice((4.5, 6.2, 6.8)) if p.area < 1500 else 7.5; h += .5; k = rgb(R.choice(CASA), R.uniform(.85, 1.05)); t = rgb(R.choice(TECHO if p.area < 260 else TECHO[:3] + TECHO[5:]), R.uniform(.85, 1.1)); club = ciudad and p.within(box(-150, 920, -76, 1040)); k, t = (rgb((236, 240, 246)), rgb((206, 212, 220))) if club else (k, t); bloque(p, h, k, t, chapa=.1 if p.area > 500 else 0.); n += 1
            if club: bloque(p.buffer(.15), h * .36, rgb((38, 72, 190)), rgb((38, 72, 190)), 0., 1.) # la sede del club, blanca con el zócalo azul
            if p.area < 420 and R.random() < .4: q = p.representative_point(); t = rgb(R.choice(((206, 212, 218), (74, 88, 112), (182, 178, 170)))); bloque(box(q.x - .65, q.y - .65, q.x + .65, q.y + .65), h + 1.9, t, t, h + .3, 1.) # el tanque de agua
            pinta(p.buffer(.8), PATIO, 0, 90); D['t'].polygon(T(p.exterior.coords), fill=LOSA)
    if ciudad: # las canchas del club, azules, como en la foto
        for r, g in capa('land_use'):
            if r['class'] == 'pitch' and g.centroid.x < -76 and 900 < g.centroid.y < 1060:
                pinta(g, AZUL, 0, 90); q = g.minimum_rotated_rectangle; c0 = [((a[0] + b[0]) / 2, (a[1] + b[1]) / 2) for a, b in zip(q.exterior.coords, q.exterior.coords[1:])]; D['t'].line(T(q.buffer(-2).exterior.coords), fill=AZUL * 1, width=1); [D[k].line(T(l), fill=f, width=1) for k, f in (('v', 20),) for l in (q.buffer(-2).exterior.coords, c0[0::2] if math.dist(c0[0], c0[2]) < math.dist(c0[1], c0[3]) else c0[1::2])]
    if ciudad: pinta(est, LOSA); pinta(box(-37.5, 1070 - 58, 37.5, 1070 + 58), CANCHA_); [pinta(LineString([(z, 1070 + x) for x, z in P]).buffer(w), TIERRA, 0, 30) for P, w in ( # por donde pasan los del campamento, pelado: lo mismo que en iso_cap5/herramientas/gambarte.py
        ([(-42, -14), (-30, -16), (-14, -19), (1, -17), (11.4, -18), (22, -16.5), (36, -14), (45, -15), (52, -30)], 1.5), ([(-33, -17), (-33, -25)], 1.), ([(33, -15), (32.4, -25)], 1.), ([(-30, -15), (-18, -6), (6, -10), (14, -10), (28, -5), (44, -9)], .9), ([(7, -7.7), (9, -7.7)], 2.4))]
    if huella is not None:
        pinta(huella.buffer(16), MONTE, 0, 90); pinta(LineString([(7, 470), (2, 560), (0, 640), (0, 805), (-3, 900), (4, 1010), (0, 1230)]).buffer(2.4), TIERRA, 0, 12)
        pinta(box(-7.5, 636, 7.5, 809), TIERRA, 0, 12); [pinta(Point(l * R.uniform(5.5, 8.6), u).buffer(R.uniform(1.2, 3.4)), TIERRA, 0, 12) for u in np.arange(632, 813, 1.6) for l in (-1, 1)] # un callejón de finca que ahí se ensancha, con los bordes comidos
        hileras[:] = [q for q in hileras if not LineString([q[:2], q[2:]]).intersects(huella.buffer(14))]
    pistas = [box(-9, -ATRAS, 9, 60)] if nom in ('n1', 's1') else []; [pinta(p, TIERRA, 0, 7) for p in pistas]
    if uco: # qué tan verde está cada medio metro: el pasto entre las jarillas, y lo sembrado de cada lote
        ta, va = np.array(im['t']), np.array(im['v']).astype(int); X, U = np.meshgrid((np.arange(0, AN, 4) + 2) / PX - W, (AL - np.arange(0, AL, 4) - 2) / PX - ATRAS); ve = np.array(Image.fromarray((verde(X, U) * 255).astype('u1')).resize((AN, AL), Image.BILINEAR)).astype(int)
        if nom == 's3': ve = np.minimum(255, ve * 7 // 5 + 25) # alrededor de la huella, un poco más verde que en la foto
        if huella is not None: q = Image.new('L', (AN, AL), 0); ImageDraw.Draw(q).polygon(T(huella.buffer(1).exterior.coords), fill=1); ve = np.where(np.array(q) > 0, ve * 6 // 10, ve)
        va = np.where(ta == MONTE, np.maximum(ve, 1), va); im['v'] = Image.fromarray(va.astype('u1')); VE = ve
    # ---------- patios y monte ----------
    for _ in range(int((L + MAS + ATRAS) * 2 * W / 26)):
        x, u = R.uniform(-W, W), R.uniform(-ATRAS, L + MAS); t = tipo(x, u)
        if t == RIPIO and R.random() < .12: arboles.append((x, u, 3, R.uniform(.5, 1.1)))
        if uco and t in (MONTE, PASTO, PATIO):
            g = VE[min(AL - 1, max(0, int(AL - (u + ATRAS) * PX))), min(AN - 1, int((x + W) * PX))] / 255
            if g > .8 and R.random() < .30: arboles.append((x, u, R.choice((0, 0, 1, 2)), R.uniform(.8, 1.3))); continue
            if g > .45: R.random() < .12 and arboles.append((x, u, R.choice((0, 2, 2, 3)), R.uniform(.6, 1.1))); continue
            if t == MONTE and R.random() < g * 1.1: continue
        if t == MONTE: q = R.random(); arboles.append((x, u, 3 if q < .93 else 0, R.uniform(.6, 1.3) * (.7 if q >= .93 else 1)))
        elif t in (PATIO, PASTO) and R.random() < .22: arboles.append((x, u, R.choice((0, 0, 2, 2, 3)), R.uniform(.7, 1.1)))
    libre = [q for q in (est, huella.buffer(14) if huella is not None else None, *[p.buffer(12) for p in pistas]) if q is not None]; malos = (ASFALTO, AGUA, RAYA, LOSA, CANCHA_, AZUL)
    if nom == 's3': arboles = [q for q in arboles if not (-12 < q[0] < 75 and 470 < q[1] < 880 and (q[2] != 3 or q[3] > .9))] # que no tapen el aterrizaje
    arboles = [q for q in arboles if abs(q[0]) < W and -ATRAS < q[1] < L + MAS and tipo(q[0], q[1]) not in malos and not any(z.contains(Point(q[0], q[1])) for z in libre)]; hileras = [q for q in hileras if not any(z.intersects(LineString([q[:2], q[2:]])) for z in libre)]
    # ---------- a los archivos ----------
    Image.merge('RGB', [im['t'].point([i * 16 for i in range(256)]), im['g'], im['v']]).save(f'{RAIZ}/datos/vuelo/{nom}.png', optimize=True)
    v = np.array(V, 'f4').reshape(-1, 12); h = np.array(hileras, 'f4').reshape(-1, 4); t = np.array(arboles, 'f4').reshape(-1, 4)
    import gzip
    v8 = np.zeros(len(v), [('p', '<i2', 3), ('n', 'i1', 3), ('k', 'u1', 4), ('uv', '<i2', 2), ('_', 'u1')]); v8['p'] = np.round(v[:, :3] * 20); v8['n'] = np.round(v[:, 3:6] * 127); v8['k'] = np.round(np.clip(v[:, 6:10], 0, 1) * 255); v8['uv'] = np.round(v[:, 10:12] * 20)
    open(f'{RAIZ}/datos/vuelo/{nom}.bin', 'wb').write(np.array([len(v), len(h), len(t)], '<i4').tobytes() + v8.tobytes() + np.round(h * 20).astype('<i2').tobytes() + np.stack([np.round(t[:, 0] * 20), np.round(t[:, 1] * 20), t[:, 2], np.round(t[:, 3] * 100)], 1).astype('<i2').tobytes())
    print(nom, f'{lat:.5f}, {lon:.5f}', n, 'casas', len(v) // 3, 'triángulos', len(h), 'hileras', len(t), 'árboles', os.path.getsize(f'{RAIZ}/datos/vuelo/{nom}.bin') // 1024, 'KB')
os.makedirs(f'{RAIZ}/datos/vuelo', exist_ok=True)
if __name__ == '__main__': [ventana(k) for k in ([a for a in sys.argv[1:] if a in VENTANAS] or VENTANAS)]
