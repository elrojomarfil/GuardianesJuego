"""Baja la Ciudad de Mendoza de verdad (edificios, calles y parques) y la guarda en modelos/ciudad/mendoza.json.gz, que usa ciudad.py.
   python herramientas/bajar_ciudad.py [versión]      (pyarrow y shapely; un minuto. Solo hace falta para actualizar los datos)
Sale de Overture Maps, que publica en un solo lugar OpenStreetMap y, donde nadie dibujó todavía el edificio, los contornos que Microsoft y Google sacaron
de fotos satelitales. Licencia ODbL: hay que nombrar a los colaboradores de OpenStreetMap, y este archivo se comparte con esa misma licencia.
Todo queda en metros desde ORIGEN (x al este, y al norte), en pasos de medio metro."""
import gzip, json, math, os, sys
import pyarrow.compute as pc, pyarrow.dataset as ds, pyarrow.fs as fs
from shapely import from_wkb
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'); VERSION = sys.argv[1] if len(sys.argv) > 1 else '2026-12-16.0'
ORIGEN = (-68.8385, -32.8945)  # Alem y San Juan, a tres cuadras del Hospital Central
CAJA = (-68.872, -32.898, -68.805, -32.855)  # lo que se ve mirando al norte
KX, KY = 111320 * math.cos(math.radians(ORIGEN[1])), 110900
S3 = fs.S3FileSystem(anonymous=True, region='us-west-2')


def baja(tema, tipo, cols):
    d = ds.dataset(f'overturemaps-us-west-2/release/{VERSION}/theme={tema}/type={tipo}/', filesystem=S3, format='parquet'); b = lambda k: pc.field('bbox', k)
    return d.to_table(columns=cols, filter=(b('xmin') < CAJA[2]) & (b('xmax') > CAJA[0]) & (b('ymin') < CAJA[3]) & (b('ymax') > CAJA[1])).to_pylist()


def metros(q): return [v for x, y in q for v in (round((x - ORIGEN[0]) * KX * 2) / 2, round((y - ORIGEN[1]) * KY * 2) / 2)]
def partes(g): g = from_wkb(g); return getattr(g, 'geoms', [g])


edificios = []
for r in baja('buildings', 'building', ['names', 'sources', 'height', 'num_floors', 'geometry']):
    de = 'o' if r['sources'][0]['dataset'] == 'OpenStreetMap' else 's'  # de OpenStreetMap, o de satélite
    for p in partes(r['geometry']):
        p = p.simplify(4e-6)
        if p.area * KX * KY > 25: edificios.append([metros(p.exterior.coords[:-1]), r['num_floors'] or 0, r['height'] or 0, de, (r['names'] or {}).get('primary') or ''])
calles = [[metros(p.coords), r['class']] for r in baja('transportation', 'segment', ['subtype', 'class', 'geometry']) if r['subtype'] == 'road' and r['class'] in
    ('primary', 'secondary', 'tertiary', 'residential', 'trunk', 'unclassified') for p in partes(r['geometry'])]
parques = [metros(p.exterior.coords[:-1]) for r in baja('base', 'land_use', ['class', 'geometry']) if r['class'] in ('park', 'plaza', 'garden') for p in partes(r['geometry']) if p.geom_type == 'Polygon']
edificios.sort(key=lambda e: e[0]); calles.sort(); parques.sort()
os.makedirs(f'{D}/modelos/ciudad', exist_ok=True)
with gzip.GzipFile(f'{D}/modelos/ciudad/mendoza.json.gz', 'wb', mtime=0) as f:
    f.write(json.dumps({'fuente': f'© colaboradores de OpenStreetMap, Microsoft y Google, por Overture Maps {VERSION}. Licencia ODbL.', 'edificios': edificios, 'calles': calles, 'parques': parques},
        ensure_ascii=False, separators=(',', ':')).encode())
osm = [e for e in edificios if e[3] == 'o']
print(len(edificios), 'edificios;', len(osm), 'de OpenStreetMap;', sum(1 for e in edificios if e[1] or e[2]), 'con los pisos o la altura;', len(calles), 'calles;', len(parques), 'parques')
