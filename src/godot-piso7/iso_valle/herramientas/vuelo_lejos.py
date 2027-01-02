"""Lo que se ve más allá del mapa de cerca en los dos vuelos del Cap. 2, hasta el horizonte: el mismo mapa real, más simple cuanto más lejos.
   python3 herramientas/vuelo_lejos.py [n1 n2 ...]      (pyarrow, shapely, numpy, Pillow; los datos son los de /tmp/v: vuelo_mapa.py bajar)
Escribe datos/vuelo/<ventana>-lejos.png (el color del suelo, a 3 m por píxel) y <ventana>-lejos.bin: gzip con las casas, que son cajas, y los árboles, ya listos para un MultiMesh.
© colaboradores de OpenStreetMap, Microsoft y Google, por Overture Maps, ODbL. De verdad: calles, ríos, lotes y contornos. Estimado: casi todas las alturas, los colores y los árboles."""
import gzip, math, os, pickle, random, sys
import numpy as np, shapely, shapely.affinity
import vuelo_verde
from PIL import Image, ImageDraw
AQUI = os.path.dirname(os.path.abspath(__file__)); TMP = '/tmp/v'; KY = 110900; M = 3; CELDA = 300
# los mismos lugares que VENTANAS en vuelo_mapa.py (lon, lat, rumbo); después, hasta dónde: izquierda, derecha, atrás, adelante
LUGARES = {'n1': (-69.132012, -33.353749, 28, 3300, 300, 900, 4200),
    'n2': (-68.870284, -33.052983, 8, 3300, 300, 900, 4200),
    'n3': (-68.850426, -32.922206, 78.6, 3900, 300, 2400, 2700),
    's1': (-69.132489, -33.354983, 150, 3300, 300, 900, 4200),
    's2': (-69.0099, -33.543058, 200, 3300, 300, 900, 4200),
    's3': (-69.011776, -33.550076, 195, 3300, 300, 900, 4200)}
DE = (150, 130) # lo que ya está en el mapa de cerca: a los lados y atrás
CASA = [(214, 204, 186), (226, 214, 196), (222, 196, 160), (190, 142, 112), (236, 233, 226), (184, 176, 168), (208, 162, 132), (228, 226, 220)]
TECHO = [(222, 222, 220), (232, 230, 224), (196, 196, 194), (168, 90, 64), (206, 200, 188), (154, 156, 160), (176, 100, 74)]
SUELO = {'monte': (116, 100, 70), 'vineyard': (78, 92, 44), 'farmland': (126, 104, 66), 'orchard': (66, 82, 40), 'park': (72, 96, 42), 'patio': (122, 110, 92), 'losa': (146, 142, 136), 'calle': (88, 86, 90), 'tierra': (150, 126, 92), 'agua': (74, 104, 118), 'ripio': (150, 138, 120)}
VERDE = ('park', 'grass', 'pitch', 'meadow', 'garden', 'golf_course', 'recreation_ground', 'forest', 'cemetery'); GRIS = ('industrial', 'commercial', 'retail', 'stadium', 'school')
ANCHO = {'motorway': 14, 'trunk': 13, 'primary': 12, 'secondary': 10, 'tertiary': 8, 'residential': 7, 'living_street': 6, 'unclassified': 6, 'service': 4, 'track': 3.4}
def lee(k): r = pickle.load(open(f'{TMP}/{k}.pkl', 'rb')); return r, shapely.from_wkb([q['geometry'] for q in r])
def lugar(nom):
    lon, lat, rumbo, IZ, DER, AT, AD = LUGARES[nom]; R = random.Random(nom); az = np.random.default_rng(7); kx = 111320 * math.cos(math.radians(lat)); a = math.radians(rumbo); c, s = math.cos(a), math.sin(a); ciudad = nom == 'n3'
    al = lambda p: np.stack([(p[:, 0] - lon) * kx * c - (p[:, 1] - lat) * KY * s, (p[:, 0] - lon) * kx * s + (p[:, 1] - lat) * KY * c], 1); B = shapely.box(-IZ, -AT, DER, AD)
    def capa(k): r, g = DATOS[k]; b = shapely.bounds(g); m = np.stack([(b[:, 0] + b[:, 2]) / 2, (b[:, 1] + b[:, 3]) / 2], 1); m = al(m); t = np.hypot((b[:, 2] - b[:, 0]) * kx, (b[:, 3] - b[:, 1]) * KY) / 2; i = np.where((m[:, 0] > -IZ - t) & (m[:, 0] < DER + t) & (m[:, 1] > -AT - t) & (m[:, 1] < AD + t))[0]; return [r[j] for j in i], shapely.transform(g[i], al)
    W, H = (IZ + DER) // M, (AT + AD) // M; im = Image.new('RGB', (W, H), SUELO['patio' if ciudad else 'monte']); D = ImageDraw.Draw(im); T = lambda q: [((x + IZ) / M, H - (u + AT) / M) for x, u in q]; f = lambda k, v: tuple(int(max(0, min(255, q * v))) for q in k)
    def pinta(g, k):
        for p in shapely.get_parts(g):
            if p.geom_type == 'Polygon' and not p.is_empty: D.polygon(T(p.exterior.coords), fill=k)
    def linea(g, w, k):
        for p in shapely.get_parts(g):
            if p.geom_type == 'LineString': D.line(T(p.coords), fill=k, width=max(1, round(w / M)))
    uco = nom in ('n1', 's1', 's2', 's3')
    arboles = [] # x, u, tipo (0 morera, 1 álamo, 2 frutal, 3 jarilla), tamaño
    # si no dice qué es, igual son lotes: manchones apenas distintos
    for _ in range(W * H // 900): x, y, w = R.randrange(W), R.randrange(H), R.randrange(4, 22); D.ellipse((x, y, x + w, y + w * .6), fill=f(im.getpixel((x, y)), R.uniform(.94, 1.06)))
    r, g = capa('land_use'); o = np.argsort(-shapely.area(g))
    def surcos(p, col, w=9): # las hileras, de a muchas
        q = list(p.minimum_rotated_rectangle.exterior.coords); e0, e1 = max(zip(q, q[1:]), key=lambda e: math.dist(*e)); an = math.atan2(e1[1] - e0[1], e1[0] - e0[0]); cx, cy = p.centroid.coords[0]; L = math.dist(q[0], q[2]); n = (-math.sin(an), math.cos(an)); d = (math.cos(an), math.sin(an))
        l = [shapely.LineString([(cx + n[0] * t - d[0] * L, cy + n[1] * t - d[1] * L), (cx + n[0] * t + d[0] * L, cy + n[1] * t + d[1] * L)]) for t in np.arange(-L / 2, L / 2, w)]
        for z in shapely.intersection(np.array(l, object), p): linea(z, 3, f(col, .8))
    def cortina(p, cuanto):
        q = list(p.simplify(6).exterior.coords)
        for e0, e1 in zip(q, q[1:]): # de álamos
            l = math.dist(e0, e1)
            if l > 70 and R.random() < cuanto: arboles.extend((e0[0] + (e1[0] - e0[0]) * t / l, e0[1] + (e1[1] - e0[1]) * t / l, 1, R.uniform(.85, 1.2)) for t in np.arange(4, l - 4, 3.4) if R.random() < .93)
    if uco: # el valle de verdad: cuánto verde tiene cada pedazo en enero, pintado con nuestros colores
        verde = vuelo_verde.lugar(lon, lat, rumbo); X, U = np.meshgrid((np.arange(W) + .5) * M - IZ, (H - np.arange(H) - .5) * M - AT); ve, foto = verde(X, U, True); luz = (np.round(np.clip(foto.mean(-1) / .11, .6, 1.5) * 5) / 5)[..., None]; ve = np.round(ve * 12) / 12
        q = ve[..., None]; seco, medio, tupido = (np.array(k, float) for k in ((138, 114, 76), (104, 122, 52), (58, 96, 36))); c0 = np.where(q < .5, seco + (medio - seco) * q * 2, medio + (tupido - medio) * (q * 2 - 1)) * (.55 + .45 * luz); im.paste(Image.fromarray(np.clip(c0, 0, 255).astype('u1')))
        for _ in range(70000): # donde está tupido hay árboles: los que bordean el río, las acequias y las casas
            x, u = -IZ * R.random() ** 1.7, R.uniform(-AT, AD); v = ve[min(H - 1, max(0, int(H - 1 - (u + AT) / M))), min(W - 1, max(0, int((x + IZ) / M)))]
            if v > .86: arboles.append((x, u, R.choice((0, 0, 1, 2)), R.uniform(.9, 1.5)))
    elif not ciudad: # el mapa no dice qué se cultiva en casi todo el valle: fincas inventadas, parecidas a las que sí están
        an = math.radians(R.uniform(8, 24)); u = -AT - 800.
        while u < AD + 800:
            du = R.uniform(150, 330); x = DER + 500.
            while x > -IZ - 800:
                dx = R.uniform(180, 420); k = R.random(); p = shapely.affinity.rotate(shapely.box(x - dx + 9, u + 9, x, u + du), math.degrees(an), origin=(0, 0)); x -= dx
                if k > .74: continue
                col = f(SUELO['vineyard'] if k < .42 else SUELO['orchard'] if k < .5 else R.choice([(126, 104, 66), (150, 130, 74), (90, 102, 48), (112, 84, 58)]), R.uniform(.82, 1.18)); pinta(p, col); cortina(p, .3)
                if k < .5: surcos(p, col)
            u += du
    for i in o:
        k = r[i]['class']; p = g[i]; k = k if k in SUELO else 'park' if k in VERDE else 'losa' if k in GRIS else 'patio' if k in ('residential', 'farmyard', 'construction') else None
        if k is None or 'Poly' not in p.geom_type: continue
        col = f(SUELO[k], R.uniform(.82, 1.2) if k in ('vineyard', 'farmland', 'orchard') else 1)
        if k == 'farmland': col = f(R.choice([(126, 104, 66), (150, 130, 74), (90, 102, 48), (112, 84, 58)]), R.uniform(.9, 1.1))
        if uco and k in ('vineyard', 'farmland', 'orchard', 'park', 'patio'):
            q = p.representative_point(); col = im.getpixel((min(W - 1, max(0, int((q.x + IZ) / M))), min(H - 1, max(0, int(H - 1 - (q.y + AT) / M))))) # el color ya está
        else: pinta(p, col)
        if k in ('vineyard', 'farmland', 'orchard'):
            for p in shapely.get_parts(p):
                if p.geom_type != 'Polygon' or p.area < 1: continue
                if k != 'farmland': surcos(p, col)
                cortina(p, .42)
    r, g = capa('water')
    for q, p in zip(r, g):
        n = (q['names'] or {}).get('primary') or ''
        if 'Poly' in p.geom_type: pinta(p, SUELO['agua']); continue
        if 'Mendoza' in n and q['class'] == 'river': pinta(p.buffer(95), SUELO['ripio']); linea(p, 24, SUELO['agua']); linea(shapely.affinity.translate(p, 40, 25), 6, SUELO['agua']); continue
        if q['class'] in ('river', 'stream'): linea(p, 18, SUELO['ripio'])
        linea(p, 7 if q['class'] in ('river', 'canal') else 3, SUELO['agua'])
        if not ciudad: arboles += [(t.x + R.choice((-1, 1)) * R.uniform(4, 8), t.y, R.choice((0, 1, 1, 3)), R.uniform(.7, 1.1)) for t in (p.interpolate(v) for v in np.arange(0, p.length, 11)) if R.random() < .5]
    r, g = capa('segment'); o = sorted((i for i in range(len(r)) if r[i]['subtype'] == 'road' and r[i]['class'] in ANCHO), key=lambda i: ANCHO[r[i]['class']])
    for i in range(len(r)):
        if r[i]['subtype'] == 'rail': linea(g[i], 7, SUELO['tierra']); linea(g[i], 3, (84, 74, 66))
    for i in o: k = r[i]['class']; linea(g[i], ANCHO[k], SUELO['tierra' if k in ('track', 'unclassified') else 'calle'])
    for i in o:
        k = r[i]['class']
        if k not in ('residential', 'tertiary', 'secondary', 'living_street', 'primary') or (not ciudad and R.random() < .5): continue
        for p in shapely.get_parts(g[i]):
            L = p.length; t = np.arange(4, L - 3, 10.)
            if len(t): q = shapely.get_coordinates(shapely.line_interpolate_point(p, t)); q1 = shapely.get_coordinates(shapely.line_interpolate_point(p, t + 1)); d = q1 - q; w = ANCHO[k] / 2 + 1.5
            else: continue
            for (x, u), (dx, du) in zip(q, d):
                for l in (-1, 1):
                    if R.random() < .8: arboles.append((x - du * w * l, u + dx * w * l, 0, R.uniform(.75, 1.2)))
    # ---------- las casas: cajas del ancho, el largo y el giro del contorno ----------
    r, g = capa('building'); g = np.array([max(shapely.get_parts(p), key=lambda q: q.area) for p in g], object); ar = shapely.area(g); ob = shapely.oriented_envelope(g); cajas = []; cx = shapely.get_coordinates(shapely.centroid(g)); alta = 0
    for i, p in enumerate(ob):
        x, u = cx[i]
        if p.geom_type != 'Polygon' or ar[i] < 30 or not (-IZ < x < DER and -AT < u < AD) or (-DE[0] < x and -DE[1] < u < (1230 if ciudad else 1000)): continue
        d = math.hypot(max(0, -x - 150), 0); lej = math.hypot(x + 60, max(0, -u, u - 1100)); h = r[i]['height'] or (r[i]['num_floors'] or 0) * 3.1
        centro = ciudad and -IZ < x < -900 and lej > 900 # hacia el centro hay torres: casi ninguna tiene la altura en el mapa
        if not h: h = R.choice((3.4, 3.6, 4.0, 6.6)) if ar[i] < 260 else R.choice((5, 6.5, 7.5, 9)) if ar[i] < 1500 else R.uniform(7, 10)
        if centro and 180 < ar[i] < 900 and h < 12 and R.random() < .014 + .05 * min(1, max(0, (lej - 1500) / 2000)): h = R.choice((18, 22, 27, 33, 40, 48)); alta += 1
        pinta(p, f(R.choice(TECHO[:5] if ar[i] < 400 else TECHO[:3]), .92))
        if lej > 900 and h < 5.5 and ar[i] < 140 or lej > 1700 and h < 9 and ar[i] < 420: continue # tan lejos alcanza con el techo pintado en el suelo
        q = np.array(p.exterior.coords); e0, e1 = q[1] - q[0], q[2] - q[1]; w, l = np.hypot(*e0), np.hypot(*e1); k = math.sqrt(ar[i] / max(1, w * l)); cajas.append((x, u, w * k, l * k, h + .4, e0 / max(w, .01), R.choice(CASA) if h < 14 else R.choice(CASA[:2] + CASA[4:6]), R.choice(TECHO) if ar[i] < 260 else R.choice(TECHO[:3] + TECHO[5:6]), R.random()))
    T0 = len(cajas)
    for x, u, w, l, h, e, m, t, z in list(cajas): # los tanques de agua, mientras se alcancen a ver
        if w * l < 420 and math.hypot(x + 60, max(0, -u, u - 1100)) < 480 and R.random() < .35: cajas.append((x + R.uniform(-.2, .2) * w, u + R.uniform(-.2, .2) * l, 1.4, 1.4, 1.7, e, R.choice(((206, 212, 218), (74, 88, 112), (182, 178, 170))), (210, 214, 218), h))
    if not ciudad: # jarillas y algarrobos del monte
        P = im.load(); mo = SUELO['monte']
        for _ in range(9000):
            x, u = -150 - 700 * R.random() ** 1.4, R.uniform(-AT, AD); q = P[min(W - 1, int((x + IZ) / M)), min(H - 1, int(H - 1 - (u + AT) / M))]
            if (ve[min(H - 1, max(0, int(H - 1 - (u + AT) / M))), min(W - 1, int((x + IZ) / M))] < .35 if uco else abs(q[0] - mo[0]) < 12): arboles.append((x, u, 3 if R.random() < .85 else 0, R.uniform(.8, 1.5)))
    P = im.load(); cal = {SUELO['calle'], SUELO['agua']}; ok = []
    for x, u, t, e in arboles:
        if not (-IZ < x < DER and -AT < u < AD) or (-DE[0] < x and -DE[1] < u < (1230 if ciudad else 1000)): continue
        lej = math.hypot(x + 60, max(0, -u, u - 1100)); px = min(W - 1, int((x + IZ) / M)), min(H - 1, max(0, int(H - 1 - (u + AT) / M)))
        if t != 1 and lej > 420: P[px] = f((70, 86, 42), R.uniform(.8, 1.15)) # lejos, la copa es un punto en el suelo; queda uno de cada tantos parado
        if t != 1 and R.random() > min(1, (460 / max(lej, 1)) ** 1.5) or t == 1 and R.random() > min(1, 1300 / max(lej, 1)): continue
        ok.append((x, u, t, e))
    # ---------- a los archivos ----------
    if uco: im = im.quantize(96, dither=Image.Dither.NONE).convert('RGB')
    im.save(f'{AQUI}/../datos/vuelo/{nom}-lejos.png', optimize=True); lin = lambda k: [(v / 255) ** 2.2 for v in k]
    def celdas(xy, F):
        k = np.floor(xy / CELDA).astype(int); o = np.lexsort((k[:, 1], k[:, 0])); k = k[o]; F = F[o]; c = np.flatnonzero(np.any(np.diff(k, axis=0), axis=1)) + 1; c = np.concatenate([[0], c]); n = np.diff(np.append(c, len(k))); return np.concatenate([[[len(c)] + [0] * 3], np.stack([k[c, 0], k[c, 1], c, n], 1)]).astype('<i4').tobytes(), F
    C = np.zeros((len(cajas), 20), '<f4')
    for i, (x, u, w, l, h, e, m, t, z) in enumerate(cajas): C[i] = [e[0] * w, 0, e[1] * l, x, 0, h, 0, z if i >= T0 else 0, -e[1] * w, 0, e[0] * l, -u, *lin(m), min(z, 1), *lin(t), h] # la caja de 1 x 1 x 1, con su lugar; el color del techo va aparte
    A = np.zeros((len(ok), 20), '<f4'); tono = [(70, 112, 40), (80, 122, 46), (82, 126, 44), (104, 116, 56)] if nom[0] == 's' else [(86, 104, 46), (106, 116, 52), (94, 116, 50), (110, 108, 58)]
    for i, (x, u, t, e) in enumerate(ok):
        k = np.array(tono[t]) * (1 - .3 * R.random()) + np.array((154, 120, 56)) * (.34 if R.random() < .2 and t != 1 else .1); A[i] = [1, 0, 0, x, 0, 1, 0, 0, 0, 0, 1, -u, *lin(k * R.uniform(.9, 1.1)), 1, R.randrange(4), t, e, 0]
    ic, C = celdas(np.array([q[:2] for q in cajas]), C); ia, A = celdas(np.array([q[:2] for q in ok]), A); q = lambda F: np.round(F, 2 if len(F) else 0).astype('<f4').tobytes()
    b = gzip.compress(ic + ia + q(C) + q(A), 9); open(f'{AQUI}/../datos/vuelo/{nom}-lejos.bin', 'wb').write(b); print(nom, im.size, len(cajas), 'casas', alta, 'torres', len(ok), 'árboles', len(b) // 1024, 'KB', os.path.getsize(f'{AQUI}/../datos/vuelo/{nom}-lejos.png') // 1024, 'KB')
if __name__ == '__main__':
    DATOS = {k: lee(k) for k in ('land_use', 'water', 'segment', 'building')}; [lugar(k) for k in (sys.argv[1:] or LUGARES)]
