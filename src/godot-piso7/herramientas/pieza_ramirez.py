"""La pieza de Ramírez, el vigilador del 7 A. La arma modelar_piezas.py, con sus mismas herramientas."""
from __main__ import *
import __main__ as M
VV = (90., -2., 170., 92.); cascara('v', VV)
with en(cosa='vgVentana'):
    ventana(*VV)
    for i in range(15): y = VV[1] + 2 + i * 4.1; o = caja('persiana', VV[0] + 1, VV[2] - 1, y, y + .5, ZP - 9, ZP - 5, 'persiana', .2, 40); o.data.transform(Matrix.Translation(B(130, y, ZP - 7)) @ Matrix.Rotation(-.5, 4, 'X') @ Matrix.Translation(-B(130, y, ZP - 7)))
    for x in (VV[0] + 14, VV[2] - 14): obj('persiana-hilo', tubo([B(x, VV[1], ZP - 8), B(x, VV[1] + 62, ZP - 8)], .35), 'crema', relieve=0)
plano('cielo', (-40, -130, 760), (480, 0, 0), (0, 300, 0), 'cielo-v', emite=.75); plano('barrio', (-20, 58, 520), (400, 0, 0), (0, 130, 0), 'barrio', emite=.7)
with en(cosa='vgFoto'): caja('marco-foto', -164, -130, 34, 72, ZP - 3, ZP, 'oscura', .6); plano('foto', (-161, 37, ZP - 3.4), (28, 0, 0), (0, 32, 0), 'foto-v', 30)
with en(cosa='vgPlanilla'):
    plano('planilla', (-112, 28, ZP - 1.4), (34, 0, 0), (1.5, 46, 0), 'planilla', 12); obj('chinche', torno(0, 0, [(0, F), (1.4, F), (1.1, F - 1.6), (0, F - 2)], 8), 'rojo').data.transform(Matrix.Translation(B(-95, 30.5, ZP - 1.6)) @ Matrix.Rotation(math.pi / 2, 4, 'X'))
with en(cosa='vgReloj'):
    obj('reloj', torno(0, 0, [(0, F), (15.4, F), (15.8, F - 1), (15.4, F - 3.2), (14.4, F - 3.4), (14.2, F - 2.2), (0, F - 2.2)], 26), 'oscura').data.transform(Matrix.Translation(B(-22, 34, ZP)) @ Matrix.Rotation(math.pi / 2, 4, 'X')); plano('esfera', (-36, 20, ZP - 2.5), (28, 0, 0), (0, 28, 0), 'reloj', 30)
# la mesa con lo que dejó
Y = 138.
for x in (-94, 74):
    for z in (52, 146): caja('mesa-pata', x, x + 6, Y + 3, F, z, z + 6, 'oscura', .9, 9)
caja('mesa', -100, 86, Y, Y + 4.4, 44, 158, 'madera', 1.2, 9); caja('mesa', -92, 78, Y + 4, Y + 11, 52, 54.6, 'madera', .5, 12); caja('mesa', -92, 78, Y + 4, Y + 11, 147, 150, 'madera', .5, 12)
def acostada(n0, x, y, z, g):
    """Lo modelado parado (en el origen, de costado) queda acostado sobre la mesa, girado g."""
    for o in OBJ[n0:]: o.data.transform(Matrix.Translation(B(x, y, z)) @ Matrix.Rotation(g, 4, 'Z') @ Matrix.Rotation(-math.pi / 2 + .12, 4, 'X') @ Matrix.Translation((0, 0, 0)))
bo = lambda n, x0, x1, y0, y1, z0, z1, t, rr=.6, **k: caja(n, x0, x1, F + y0, F + y1, z0, z1, t, rr, 4, **k)
with en('vgPistola', 'vgPistola'):
    n0 = len(OBJ); bo('corredera', -19, 13, -8, -1.4, -2.2, 2.2, 'acero', .8); bo('armazon', -17, 12, -1.6, 2.2, -1.9, 1.9, 'negro', .7); bo('cano', -20.4, -18.6, -6.2, -3.4, -1.2, 1.2, 'gris', .5); bo('mira', -17.6, -15.6, -9.2, -7.8, -.5, .5, 'negro', .2); bo('alza', 9.4, 12, -9.4, -7.8, -1.6, 1.6, 'negro', .3)
    for i in range(5): bo('estria', 5.6 + i * 1.4, 6.2 + i * 1.4, -7.2, -2.4, -2.5, 2.5, 'negro', .1)
    k = len(OBJ); bo('empunadura', 2, 12.4, 1, 19, -2.1, 2.1, 'negro', 1.2); bo('cachas', 3.2, 11.2, 4, 16, -2.6, 2.6, 'cuero', .8)
    for o in OBJ[k:]: o.data.transform(Matrix.Translation((7, 0, 0)) @ Matrix.Rotation(-.2, 4, 'Y') @ Matrix.Translation((-7, 0, 0)))
    obj('guardamonte', tubo([Vector((x, 0, z)) for x, z in ((-7, -1), (-7.4, -5), (-5, -8), (0, -8.4), (3, -6))], .8, 6), 'negro', relieve=0); obj('gatillo', tubo([Vector((x, 0, z)) for x, z in ((-1, -1), (-2, -4), (-1.2, -6.4))], .7, 5), 'gris', relieve=0); acostada(n0, -46, Y - 3.4, 84, .2)
caja('cartuchera', -70, -24, Y - 1.4, Y, 70, 108, 'cuero', .6, 6)
with en('vgCargador', 'vgCargador'):
    for x, z, g in ((-6, 78, 1.3), (5, 88, 1.55)):
        n0 = len(OBJ); bo('cargador', -3.2, 3.2, -10, 9, -1.8, 1.8, 'acero', .6); bo('cargador-base', -4, 4, 8.4, 10.6, -2.2, 2.2, 'negro', .5); bo('bala', -1.8, 1.8, -12.6, -9.6, -1.1, 1.1, 'laton', .9); acostada(n0, x, Y - 2.4, z, g)
with en(cosa='vgHandy'):
    caja('handy', 22, 34, Y - 25, Y, 92, 100, 'negro', 1.6, 4); caja('handy-pantalla', 24.4, 31.6, Y - 21, Y - 16, 91.2, 93, 'verde', .4)
    for i in range(3): caja('handy-parlante', 24.6, 31.4, Y - 12.4 + i * 2.6, Y - 11.2 + i * 2.6, 91.2, 92.4, 'gris', .3)
    obj('handy-antena', torno(31, 96, [(1.3, Y - 24), (1.1, Y - 40), (0, Y - 41)], 8), 'negro'); obj('handy-perilla', torno(25, 96, [(1.6, Y - 24), (1.6, Y - 28), (0, Y - 28)], 8), 'gris')
obj('mate', torno(54, 96, [(0, Y), (3, Y), (5.6, Y - 3.4), (6, Y - 7.6), (4.6, Y - 11.6), (4.9, Y - 12.4), (4, Y - 12.4), (3.6, Y - 10.6), (0, Y - 10.4)], 16), 'cuero'); obj('yerba', torno(54, 96, [(3.8, Y - 11), (0, Y - 11.8)], 12), 'verdes'); obj('bombilla', tubo([B(55, Y - 9, 96), B(57.4, Y - 18, 95), B(61.4, Y - 21, 93.6)], .6, 6), 'metal', relieve=0)
obj('termo', torno(72, 104, [(0, Y), (6, Y), (6.2, Y - 1), (6.2, Y - 25), (5.4, Y - 28.6), (4.2, Y - 30), (4.4, Y - 37), (3.8, Y - 38), (0, Y - 38)], 18), 'acero'); obj('termo-aro', torno(72, 104, [(6.5, Y - 4), (6.5, Y - 6)], 18), 'gris'); obj('termo-manija', tubo([B(78, Y - 24, 104), B(83.4, Y - 22, 104), B(83.4, Y - 9, 104), B(78, Y - 7, 104)], 1, 6), 'negro', relieve=0)
# la mesita, con la linterna que quedó prendida
cajonera('mesita', 128, 186, 143, 24, 72, 2, 'oscura', 'madera')
with en('vgPilas', 'vgPilas'):
    k = len(OBJ); obj('linterna', torno(0, 0, [(0, F + 17), (3.4, F + 17), (3.6, F - 6), (5.6, F - 11), (5.8, F - 16), (5, F - 16)], 14), 'negro'); obj('linterna-luz', torno(0, 0, [(5, F - 15.6), (0, F - 15.2)], 14), 'luz', emite=.5)
    for o in OBJ[k:]: o.data.transform(Matrix.Translation(B(156, 143 - 5.6, 44)) @ Matrix.Rotation(.32, 4, 'Z') @ Matrix.Rotation(-math.pi / 2, 4, 'Y'))
# la cama deshecha
with en(cosa='vgCama'):
    caja('cama', -188, -104, F - 16, F - 5, -170, -14, 'oscura', 1.4, 10); caja('cabecera', -188, -102, 116, F, -12, -6, 'oscura', 2, 8); obj('colchon', blanda(-187, -105, 160, F - 14, -168, -15, 4, 7, .8, .6, 3), 'sabana'); obj('almohada', blanda(-178, -122, 148, 161, -44, -17, 5, 2.8, 3, 1.2, 9), 'hueso')
    colcha('frazada', -170, -106, 157.4, -166, -58, 14, 'frazada', 8., 4.2)
# lo que sale de abajo de la cama y sube por la pared
q = np.random.default_rng(12); bro = []
for i in range(11):
    x, z, a = 104 + q.uniform(-8, 78), -58 + q.uniform(-8, 74), q.uniform(2.2, 4.4); pts = []
    for j in range(22): pts.append(B(x, F - .7 - 1.6 * abs(math.sin(j * .5 + i)) * (j / 22), z)); x += math.cos(a) * 3.4; z += math.sin(a) * 3; a += q.uniform(-.5, .5) + .05
    obj('zarcillo', tubo(pts, lambda t, k=q.uniform(1.1, 2): k * (1 - t * .8), 6), 'verdes', brillo=.4); bro += pts[4::6] + [pts[-1]]
for p in bro: obj('brote', torno(p.x, p.y, [(0, F - p.z + .6), (1.5, F - p.z - .5), (0, F - p.z - 2.6)], 6), 'brote', emite=1.1)
VENTANA = VV
