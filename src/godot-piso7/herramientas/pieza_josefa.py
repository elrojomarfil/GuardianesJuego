"""La pieza de Josefa, con la Ciudad detrás de la ventana en tres filas de edificios que se apagan de a una. La arma modelar_piezas.py."""
from __main__ import *
import __main__ as M
VJ = (-108., 14., 66., 132.); cascara('j', VJ)
with en(cosa='pzVentana'): ventana(*VJ)
plano('cielo', (-250, -130, 760), (510, 0, 0), (0, 290, 0), 'cielo-j', emite=.62)
for i, (z, x, w, y1, h) in enumerate(((640, -215, 440, 190, 190), (520, -200, 405, 184, 172), (410, -170, 340, 182, 150))):
    plano(f'ciudad{i}', (x, y1 - h, z), (w, 0, 0), (0, h, 0), f'ciudad{i}', emite=.6)
    with en(f'ciudad{i}'): plano(f'ciudad{i}-luz', (x, y1 - h, z - 1), (w, 0, 0), (0, h, 0), f'ciudad{i}-luz', emite=1.5)
cortina('cortina-izq', -142, 34, 2, 170, 1.); cortina('cortina-der', 70, 30, 2, 170, 5.)
obj('barral', tubo([B(x, 3, ZP - 13) for x in np.linspace(-150, 108, 12)], 1.3, 6), 'metal', relieve=0)
# la cama, en primer plano
def acolchado(x0, z1, y): return lambda x, yy, z: (PAR['acolchado'][0] + min(max((x - x0) * T, 0), 169), PAR['acolchado'][1] + min(max((z1 - z + max(0, yy - y)) * T, 0), 95))
with en(cosa='pzCama'):
    caja('cama', -140, 112, F - 18, F - 6, -150, -70, 'madera', 1.5); caja('cabecera', 112, 118, 144, F, -154, -66, 'madera2', 2.2, 5); caja('piecera', -146, -140, 146, F, -154, -66, 'madera2', 2, 5)
    obj('colchon', blanda(-139, 111, 160, F - 16, -149, -71, 4, 8, .6, .4, 2), 'blanco')
    colcha('acolchado', -139, 62, 157.5, -150, -70, 17, 'acolchado', 3., 1.5, acolchado(-157, -53, 157.5))
    obj('sabana', blanda(50, 76, 155.4, 160.5, -151.5, -68.5, 2.4, 2.6, .5, .9, 7), 'blanco')
    obj('almohada', blanda(74, 109, 147.5, 159, -136, -84, 5, 2.8, 3.2, .9, 4), 'blanco')
# la mesa de luz, el velador y el celular
with en(cosa='pzCajon'): cajonera('mesa-de-luz', 132, 184, 142, -12, 32, 2, 'madera2', 'madera')
with en(cosa='pzVelador'):
    obj('velador-pie', torno(160, 12, [(0, 142), (8, 142), (8.4, 140.6), (6, 139), (2.2, 138), (3.6, 133), (4.2, 129.5), (3, 126), (1.2, 124), (1.2, 118), (0, 118)], 16), 'barro')
    obj('velador-pantalla', torno(160, 12, [(13.5, 122), (8.6, 101)], 20), 'pantalla', relieve=.3)
    with en('velador'): obj('velador-prendido', torno(160, 12, [(13.7, 122.1), (8.8, 100.9)], 20), 'luz', emite=1.15); obj('velador-foco', torno(160, 12, [(0, 119), (4, 116), (4.4, 112), (0, 108)], 10), 'luz', emite=2.4)
with en(cosa='pzCelu'): caja('celular', 137, 150, 140.4, 142, -6, 1, 'negro', .5, 9)
caja('libro', 170, 182, 139.4, 142, -6, 12, 'verde', .4, 9); caja('libro', 171, 181.5, 137.2, 139.4, -5, 10, 'mostaza', .4, 9)
# la tele de tubo, en su cómoda, girada para verla desde la cama
n0 = len(OBJ); cajonera('comoda', -188, -122, 136, 96, 134, 2)
with en(cosa='pzTele'):
    obj('tele', blanda(-181, -131, 96, 133, 98, 112, 3, 4, .3), 'negro'); obj('tele-atras', blanda(-174, -138, 99, 131, 110, 131, 5, 5), 'negro'); caja('tele-borde', -178.5, -143, 98.6, 130.4, 96.6, 99, 'gris', 1.4, 5); caja('tele-pie', -172, -140, 132.6, 136.2, 100, 124, 'gris', .8)
    for y in (104, 111): obj('perilla', torno(0, 0, [(0, F), (2.1, F), (1.8, F - 2), (0, F - 2)], 10), 'metal').data.transform(Matrix.Translation(B(-137, y, 98.4)) @ Matrix.Rotation(math.pi / 2, 4, 'X'))
    for i in range(4): caja('parlante', -140.4, -133.6, 117 + i * 2.6, 118.2 + i * 2.6, 97.3, 98.6, 'gris', .3)
    plano('pantalla-apagada', (-176, 101, 96.4), (30.6, 0, 0), (0, 27, 0), 'tele', emite=.05)
    with en('tele'): plano('pantalla-prendida', (-176, 101, 96.2), (30.6, 0, 0), (0, 27, 0), 'tele', emite=1.25)
    for a, b in ((-168, -186), (-150, -134)): obj('antena', tubo([B(-159, 97, 116), B(a, 84, 118), B(b, 68, 120)], .55), 'metal', relieve=0)
gira(n0, -155, 115, -.34)
# las paredes: la foto, el afiche, la biblioteca y las lucecitas
with en(cosa='pzFoto'): caja('marco-foto', -181, -149, 26, 64, ZP - 3, ZP, 'oscura', .6); plano('foto', (-178, 29, ZP - 3.4), (26, 0, 0), (0, 32, 0), 'foto', 30)
plano('afiche', (-XP + .8, 6, 128), (0, 0, 52), (0, 82, 0), 'afiche', 20)
with en(cosa='pzBiblio'):
    a, b, c, z = 112, 188, 12, ZP - 34
    for x in (a, b - 3): caja('biblioteca', x, x + 3, c, F, z, ZP, 'oscura', .6, 12)
    caja('biblioteca', a, b, c, F, ZP - 2, ZP, 'oscura', .5, 16)
    for i in range(6): y = c + (F - 6 - c) * i / 5; caja('estante', a + 2, b - 2, y, y + 3, z + .6, ZP - 1, 'madera', .5, 12)
    for i in range(5):
        y = c + (F - 6 - c) * (i + 1) / 5; x = a + 5 + r.uniform(0, 2)
        while x < b - 9:
            w, h = r.uniform(2.6, 6), r.uniform(17, 27); t = ['rojo', 'azul', 'mostaza', 'verde', 'crema', 'violeta'][int(r.integers(0, 6))]; g = r.uniform(.16, .3) if r.random() < .1 else 0; k = len(OBJ); caja('libro', x, x + w, y - h, y, z + 5 + r.uniform(0, 5), ZP - 7, t, .45, 12)
            if g: OBJ[k].data.transform(Matrix.Translation(B(x, y, 0)) @ Matrix.Rotation(-g, 4, 'Y') @ Matrix.Translation(-B(x, y, 0))); x += h * math.sin(g)
            x += w + .35 + (r.uniform(5, 12) if r.random() < .13 else 0)
with en(cosa='pzGuirnalda'):
    P = [B(-124 + 206 * t, 3 + 6 * abs(math.sin(t * math.pi * 4)), ZP - 20) for t in np.linspace(0, 1, 60)]; obj('cable', tubo(P, .5), 'negro', relieve=0)
    for i in range(1, 59, 3):
        p = P[i]; v = [(0, 0), (1.7, 1), (2, 2.6), (0, 4.6)]; obj('foquito', torno(p.x, p.y, [(a, F - p.z + b) for a, b in v], 8), 'crema')
        with en('guirnalda'): obj('foquito-luz', torno(p.x, p.y, [(a * 1.12, F - p.z + b * 1.04 - .1) for a, b in v], 8), 'foquito', emite=2.2)
def potus(n, x, y, z, largos, sem):
    q = np.random.default_rng(sem); ho = {t: bmesh.new() for t in ('hoja', 'hoja2')}
    for i, l in enumerate(largos):
        a = i * 2 * math.pi / len(largos) + .4; pts = [B(x + math.cos(a) * (3 + 5 * min(1, t * 4)) + math.sin(t * 7 + i) * 1.6, y - 2 + max(0, t - .06) * l, z + math.sin(a) * (3 + 5 * min(1, t * 4))) for t in np.linspace(0, 1, 16)]; obj(n, tubo(pts, .4), 'verdes', relieve=0)
        for j, p in enumerate(pts[1:]):
            bm = ho['hoja' if (i + j) % 3 else 'hoja2']; g = q.uniform(0, 6.3); s = q.uniform(3.2, 5.2) * (1.15 - .5 * j / 16); d = Vector((math.cos(g), math.sin(g), -.75)).normalized(); l2 = d.cross(Vector((0, 0, 1))).normalized(); u = l2.cross(d); f = [bm.verts.new(p + d * s * b + l2 * s * c + u * s * e) for b, c, e in ((0, 0, 0), (.35, .5, .12), (.75, .4, .06), (1.25, 0, -.18), (.75, -.4, .06), (.35, -.5, .12), (.55, 0, -.05))]
            for k in range(6): bm.faces.new((f[6], f[k], f[(k + 1) % 6]))
    for t, bm in ho.items(): obj(n, bm, t, suave='hoja', brillo=.15)
with en(cosa='pzPlanta'):
    obj('maceta', torno(98, 176, [(0, 38), (6, 38), (9.6, 24), (10.4, 24), (10.4, 21.6), (9, 21.6), (8.4, 25), (0, 25)], 16), 'barro')
    for i in range(3): g = i * 2.1; obj('macrame', tubo([B(98 + math.cos(g) * a, y, 176 + math.sin(g) * a) for a, y in ((0, TE), (1, 2), (10.6, 23), (7, 38), (0, 45))], .55), 'soga', relieve=0)
    potus('potus', 98, 24, 176, (74, 52, 88, 60, 46, 70, 38), 4)
obj('alfombra', blanda(-86, 72, F - 1.6, F, 10, 150, .7, 9, .2, .3, 3), 'alfombra', esc=.55)
for x, g in ((92, .5), (106, .15)): n0 = len(OBJ); obj('zapatilla', blanda(x - 5, x + 5, F - 2.4, F, -8, 16, 1, 3), 'blanco'); obj('zapatilla', blanda(x - 4.6, x + 4.6, F - 9, F - 2, -7, 6, 3, 2.4, .6), 'rojo'); obj('zapatilla', blanda(x - 4.6, x + 4.6, F - 6, F - 2, 4, 15, 2.4, 2.4, .8), 'rojo'); gira(n0, x, 4, g)
VENTANA = VJ
