"""Reparte el paquete que exporta Godot: datos.wasm queda con el programa y la portada, y lo de cada capítulo va aparte, para bajarlo recién
cuando hace falta (scripts/paquetes.gd). No cambia ni un byte de lo que hay adentro.
   python3 herramientas/reparte.py salida/web/datos.wasm      deja las partes (comun.wasm, cap1.wasm...) al lado"""
import hashlib, json, os, re, struct, sys

ISO = ['iso_valle', 'iso_edificio', 'iso_cap5', 'iso_cap6', 'iso_cap7', 'iso_cap8', 'iso_nave', 'iso_sueno', 'iso_nodriza', 'iso_sigilo', 'iso_inventario', 'iso'] # Caps. 1 y 2, 3 y 4, 5 a 11, el sigilo, el inventario y Tunuyán

# lo que no está acá queda en datos.wasm
PARTES = {
    'sonidos': [], # los que no estén en otra: los usan todos
    'camino': ['musica/camino', 'musica/ente'],
    'musica1': ['musica/valle', 'musica/titiritero', 'musica/cinematica'], # el Cap. 1
    'musica2': ['musica/galpon', 'musica/alba'], # el Cap. 2, que sigue al 1 sin volver al menú
    'musica9': ['musica/llegada', 'musica/filo'], # la cinemática de la nave y lo que hablan después
    'ramirez': ['musica/ramirez'],
    'comun': ['poseidos', 'zombies3d'], # de acá a cap8, lo que se ve con ?costado
    'zombies': ['zombies3db'], # Nélida, los del 5 B y el encargado, que después aparecen en otros lados
    'josefa': ['agarrada', 'espe'],
    'cap1': ['valle', 'casas', 'avioneta', 'sombra-avioneta', 'tomero', 'tomero-agarrado', 'armas', 'ente', 'tormenta-a', 'tormenta-b'],
    'cap2': ['vuelo', 'gambarte', 'volantes'],
    'volar': ['musica/vuelo'], # Tunuyán, y el 2 de costado
    'miedo': ['musica/miedo'],
    'horda': ['ciudad-a', 'ciudad-b'], # la usan el 5 y el 6
    'cap3': ['piso7', 'piso6', 'piezas', 'esc1', 'mutado'],
    'cap4': ['piso5', 'piso1', 'piso0', 'esc5', 'vecinos', 'ascensor'],
    'cap5': ['campamento', 'viaje', 'calle', 'cuadras', 'plazoleta', 'hospital', 'farmacia', 'negocios', 'cap5', 'cuadrupedo', 'conglomerado', 'desprendidos', 'pelea3d', 'fal', 'foto-espe', 'foto-manana', 'tele-cap5'],
    'sonidos5': ['musica/gambarte', 'musica/horda', 'musica/hospital'] + ['sonidos/' + s for s in ('perro-ladra-0', 'perro-ladra-1', 'perro-ladra-2', 'perro-ladra-3', 'perro-ladra-4', 'perro-torea-0', 'perro-torea-1', 'perro-torea-2', 'perro-torea-3', 'perro-grune-0', 'perro-grune-1', 'fal', 'auto-motor', 'choque', 'lona', 'tictac', 'sierra-corta', 'alarma')], # el silbido va en lo común: también se le silba al caballo
    'morgue': ['musica/cinematica-forense', 'musica/cajones', 'musica/forense'], # y la cinemática: solo en el 5, que iso_cap5 y sonidos5 también los bajan otros capítulos
    'cap6': ['centro', 'basilica', 'cap6', 'josefa6', 'cuadro-1861'],
    'sonidos6': ['musica/basilica', 'musica/lacrimosa'] + ['sonidos/' + s for s in ('banco', 'murmullo')], # la lluvia va en lo común: también llueve al final del 5
    'cap7': ['encuentro', 'maquinas', 'dron', 'cap7', 'espe7'],
    'sonidos7': ['musica/encuentro'] + ['sonidos/' + s for s in ('dron', 'dron-ve', 'dron-cae')], # la música y los drones, del 7 en adelante
    'mecatronico': ['sonidos/' + s for s in ('mec-pisa', 'mec-grita', 'mec-abre', 'mec-golpe')], # el 7 de costado; en el 11 son las puertas y los golpes de la nave
    'cap8': ['pueblo', 'casa', 'tunuyan', 'caballo'], # el Tunuyán de costado
    **{c: [c + '/'] for c in ISO}, # y lo isométrico: todo lo que hay en cada carpeta, menos el programa
    'tunuyan': ['musica/tunuyan'] + ['sonidos/' + s for s in ['casco-camina-%d' % i for i in range(8)] + ['casco-trota-%d' % i for i in range(8)] + ['casco-galopa-%d' % i for i in range(6)] + ['relincho', 'caballo-asustado-0', 'caballo-asustado-1', 'martillo-0', 'martillo-1']],
}
SONIDOS_DEL_MENU = ['elige', 'aire', 'fondo']
DE_QUIEN = {n: parte for parte, l in PARTES.items() for n in l}
LISTA = 'datos/paquetes.json'


def lee(ruta):
    b = open(ruta, 'rb').read()
    assert b[:4] == b'GDPC' and struct.unpack_from('<I', b, 4)[0] >= 3, 'no es un paquete de Godot 4.5 o más nuevo'
    banderas, base, indice = struct.unpack_from('<IQQ', b, 20)
    base = base if banderas & 2 else 0
    p, archivos = indice + 4, []
    for _ in range(struct.unpack_from('<I', b, indice)[0]):
        largo = struct.unpack_from('<I', b, p)[0]
        nombre = b[p + 4:p + 4 + largo].rstrip(b'\0').decode()
        p += 4 + largo
        lugar, peso = struct.unpack_from('<QQ', b, p)
        marcas = struct.unpack_from('<I', b, p + 32)[0]
        assert marcas == 0, nombre
        archivos.append((nombre.removeprefix('res://'), b[base + lugar:base + lugar + peso], b[p + 16:p + 32]))
        assert hashlib.md5(archivos[-1][1]).digest() == archivos[-1][2], nombre
        p += 36
    return b[:20], archivos


def escribe(ruta, cabeza, archivos):
    justo = lambda n: n + (-n % 32)
    base = justo(4 * 5 + 4 + 8 + 8 + 64)
    datos, indice = bytearray(), bytearray(struct.pack('<I', len(archivos)))
    for nombre, b, md5 in archivos:
        datos += bytes(justo(len(datos)) - len(datos))
        n = nombre.encode()
        n += bytes(-len(n) % 4)
        indice += struct.pack('<I', len(n)) + n + struct.pack('<QQ', len(datos), len(b)) + md5 + struct.pack('<I', 0)
        datos += b
    datos += bytes(justo(len(datos)) - len(datos))
    todo = (cabeza + struct.pack('<IQQ', 2, base, base + len(datos))).ljust(base, b'\0') + datos + indice
    open(ruta, 'wb').write(todo)
    return {'peso': len(todo), 'marca': hashlib.md5(todo).hexdigest()[:10]}


def de_iso(archivos):
    """nombre -> parte, para lo que es de cada carpeta isométrica: sus modelos, dibujos, sonidos y datos, y lo importado de cada uno (lo dice el .import que va en el paquete). Los scripts, los shaders y la escena quedan en datos.wasm."""
    van = {}
    for nombre, b, _ in archivos:
        m = re.match(r'(\w+)/(arte|modelos|datos|sonidos|video)/', nombre)
        if m and m[1] in ISO:
            van[nombre] = 'musica2' if nombre.startswith('iso_valle/video/gambarte') else {'iso_cap5': 'morgue', 'iso_nave': 'musica9', 'iso_valle': 'musica1'}.get(m[1], m[1]) if m[2] == 'video' else m[1]
            if nombre.endswith('.import'):
                van.update(dict.fromkeys(re.findall(r'"res://(\.godot/imported/[^"]+)"', b.decode()), m[1]))
    return van


def parte_de(nombre, iso={}):
    if nombre in iso:
        return iso[nombre]
    f = nombre.removeprefix('.godot/imported/').removesuffix('.import').removesuffix('.remap')
    f = re.sub(r'-[0-9a-f]{32}\.\w+$', '', f)  # lo importado: cielo.png-<md5>.ctex
    n = os.path.basename(f).split('.')[0]
    if f.endswith('.ogg'):
        return None if n in SONIDOS_DEL_MENU else DE_QUIEN.get('sonidos/' + n) or DE_QUIEN.get('musica/' + n, 'sonidos')
    if f.endswith('.mp3'):
        return DE_QUIEN.get('musica/' + n)
    if f.endswith('.malla'):
        return DE_QUIEN.get(n)
    if f.endswith('.png'):
        return DE_QUIEN.get(n) or DE_QUIEN.get(re.sub(r'^(atlas|luz)-|-n$|-suave$', '', n))
    return None


def main(ruta):
    cabeza, archivos = lee(ruta)
    archivos = [a for a in archivos if a[0] != LISTA]
    iso = de_iso(archivos)
    van = {p: [] for p in [None, *PARTES]}
    for a in archivos:
        van[parte_de(a[0], iso)].append(a)
    hallados = {re.sub(r'^(atlas|luz)-|-n$|-suave$', '', os.path.basename(a[0]).split('.')[0]) for p in PARTES for a in van[p]}
    faltan = [n for n in DE_QUIEN if not n.endswith('/') and os.path.basename(n) not in hallados] + [c for c in ISO if c not in iso.values()]
    assert not faltan, f'no están en el paquete: {faltan}'
    carpeta = os.path.dirname(ruta)
    lista = {p: escribe(os.path.join(carpeta, p + '.wasm'), cabeza, van[p]) for p in PARTES}
    j = json.dumps(lista).encode()
    base = escribe(ruta, cabeza, van[None] + [(LISTA, j, hashlib.md5(j).digest())])
    for p, q in {'datos': base, **lista}.items():
        print(f"{p:12} {q['peso'] / 1e6:6.2f} MB  {len(van[None if p == 'datos' else p])} archivos")


if __name__ == '__main__':
    main(sys.argv[1])
