"""Los micros de la lámina: una misma carrocería con cuatro pinturas, y el eléctrico. El nombre de la empresa no va; los carteles llevan un destino."""
from armado import *

L, W, H = 10.6, 1.25, 3.02


def letras(texto, alto):
    """Un cartel luminoso: los casilleros prendidos de cada letra, en metros, desde el medio."""
    from PIL import Image, ImageDraw, ImageFont
    f = ImageFont.load_default_imagefont(); im = Image.new('1', (len(texto) * 12 + 8, 24)); ImageDraw.Draw(im).text((2, 4), texto, 1, f); m = np.array(im); y, x = np.where(m); m = m[y.min():y.max() + 1, x.min():x.max() + 1]; k = alto / m.shape[0]
    y, x = np.where(m); return [((a - m.shape[1] / 2 + .5) * k, (m.shape[0] / 2 - b - .5) * k) for b, a in zip(y, x)], k


def cartel(c, texto, centro, vista, alto, mat, sale=.012, sentido=1):
    """Escribe sobre la chapa. En el costado sale de los dos lados, cada uno al derecho."""
    P, k = letras(texto, alto); q = k * .5
    for g in ((1, -1) if vista == 'l' else (1,)):
        r = -g if vista == 'l' else 1; V, F = [], []; C = c.apoya([(centro[0] + a * r * sentido, centro[1] + b) for a, b in P], vista, sale) * (1, g, 1)
        for p in C: u = np.array((q, 0, 0)) if vista == 'l' else np.array((0, q, 0)); z = np.array((0, 0, q)); n = len(V); V += [p - u - z, p + u - z, p + u + z, p - u + z]; F.append((n, n + 1, n + 2, n + 3))
        objeto('letras', V, F, mat, False, f'letras{texto}{g}')


def micro(color, pinta, destino, interno, electrico=False):
    f = dict(L=L, R=.47, ejes=(2.35, 8.02), color=color, n=430, perfil=[(.10, .42), (.02, .55, .05), (.0, 1.2, .1), (.0, 2.82, .1), (.10, H, .14), (10.25, H, .3), (10.47, 2.80, .2), (10.56, 1.1, .3), (10.60, .85, .1), (10.60, .45, .06), (10.45, .36)],
        piso=[(0, .42), (L, .36)], cint=[(0, 1.26), (L, 1.26)], ancho=[(0, W - .12), (.06, W - .05), (.2, W), (10.0, W), (10.3, W - .05), (10.5, W - .14), (L, W - .24)], comba=[(0, 0), (8, 0), (10.2, .06), (L, .13)], corona=[(0, .05), (L, .05)], radio=[(0, .12), (L, .14)], seccion=[(0, .03), (.1, .0), (1, .0)], lean=.045, panza=0, hombro=.004, hondo=1.0, hondo_atras=.5, boca=(1.16, 1.16))
    def arma(c):
        material('ambar', (250, 156, 48), 0, .3, luz=1); material('asiento', (70, 86, 110), 0, .9); material('cano', (214, 190, 70), 0, .5); material('vidrio negro', (54, 66, 78), 0, .5); z0, z1 = 1.36, 2.50
        X = [(.42, 1.10), (1.18, 2.16), (2.24, 3.36), (3.44, 4.56), (4.64, 5.76), (5.84, 6.96), (7.04, 8.16), (8.24, 9.08)]; v = [poligono([(a, z0), (a, z1), (b, z1), (b, z0)], .06) for a, b in X[1:]] + [poligono([(.62, z0 + .10), (.44, z0 + .35), (.44, z1), (1.10, z1), (1.10, z0), (.80, z0)], .06)]; ch = poligono([(9.20, 1.28), (9.20, 2.42), (10.10, 2.42, .1), (10.10, 1.08), (9.55, 1.10, .2)], .05); v.append(ch)
        if electrico: v = [poligono([(a, z0 if a < 9 else 1.2), (a, 2.32), (b, 2.32), (b, z0 if a < 9 else 1.2)], .04) for a, b in ((.95, 1.75), (1.83, 3.05), (3.13, 4.35), (4.43, 5.65), (5.73, 6.95), (7.03, 8.25), (8.60, 9.12), (9.20, 10.10))]
        def pone(nombre, P, vista, mat, sale=.003, r=.02, paso=.10): # una mancha de pintura, con las ventanillas y las bocas de las ruedas recortadas
            for i, o in enumerate(c.parche(nombre, poligono(P, r), vista, mat, sale, paso, vista == 'l', 'carroceria')):
                if vista != 'l': continue
                lado = (0, 2) if i == 0 else (-2, 0); [agujerea(o, q, 'y', *lado) for q in v]; a = np.linspace(0, math.tau, 40, False)
                for e in f['ejes']: agujerea(o, np.stack([e + .47 * 1.16 * np.cos(a), .485 + .47 * 1.16 * np.sin(a)], 1), 'y', *lado)
        pinta(c, pone)
        if electrico: pone('banda', [(.62, 1.26), (.62, 2.55), (.9, 2.80), (10.16, 2.80), (10.16, 1.18), (8.55, 1.10), (8.55, .78), (6.2, .78), (3.6, .78), (3.0, 1.26)], 'l', 'negro', .006, .08)
        else: pone('banda', [(.36, 1.62), (.36, 2.58), (10.14, 2.58), (10.14, 1.02), (9.50, 1.04), (9.14, 1.28), (.72, 1.28)], 'l', 'negro', .006, .06)
        vidrios(c, v, [(1.10, 1.02), (1.05, 2.38)], [(.95, 1.55), (.92, 2.45)], (.12, 10.30, .75), bordes=.03)
        for (a, b), q in zip(X[1:-1] if not electrico else X[2:-1], range(9)): c.linea('traviesa', [(a, 2.08 if not electrico else 2.05), (b, 2.08 if not electrico else 2.05)], 'l', .035, 'negro', .004)
        # adentro: el piso, los asientos, los caños y el puesto del chofer
        caja('piso-micro', (5.2, 0, .82), (9.9, 2.36, .06), 'tablero', 0)
        for x in np.arange(1.1, 8.3, .82):
            for g in (1, -1): caja('asiento-m', (x + .2, g * .74, 1.18), (.42, .82, .10), 'asiento', .03, parte=f'as{x:.1f}{g}'); caja('respaldo-m', (x, g * .74, 1.52), (.09, .82, .66), 'asiento', .04, parte=f'rs{x:.1f}{g}')
        for x in np.arange(1.9, 8.8, 1.64): [tubo('cano', [(x, g * .30, .85), (x, g * .30, 2.75)], .018, 'cano', 6, f'cano{x:.1f}{g}') for g in (1, -1)]
        [tubo('pasamano', [(1.0, g * .36, 2.32), (8.8, g * .36, 2.32)], .016, 'cano', 6, f'pasamano{g}') for g in (1, -1)]; caja('asiento-chofer', (9.05, .62, 1.22), (.46, .5, .12), 'negro', .04, parte='chofer'); caja('respaldo-chofer', (8.84, .62, 1.62), (.12, .5, .8), 'negro', .05, parte='chofer'); caja('tablero', (9.98, .1, 1.02), (.34, 1.9, .24), 'tablero', .05); a = np.linspace(0, math.tau, 24, False); tubo('volante', [(9.66 + math.cos(t) * .06, .62 + math.cos(t + 1.57) * .24, 1.30 + math.cos(t) * .22) for t in a], .018, 'negro', 6, cerrado=True)
        # la trompa
        c.linea('parante-f', [(0, 1.02), (0, 2.38)], 'f', .035, 'negro', .006, False); c.parche('fondo-cartel', poligono([(-1.06, 2.42), (-1.02, 2.84), (1.02, 2.84), (1.06, 2.42)], .04), 'f', 'negro', .006, espejo=False); cartel(c, destino, (0, 2.62), 'f', .25, 'ambar')
        if electrico: c.parche('frente-negro', poligono([(-1.0, 2.86), (-.9, 2.97), (.9, 2.97), (1.0, 2.86)], .03), 'f', 'negro', .006, espejo=False)
        for g in (1, -1): P = c.apoya([(g * .10, 1.06), (g * .32, 1.5), (g * .40, 1.95)], 'f', .03); tubo('limpia', P, .012, 'negro', 6, f'limpia{g}'); tubo('limpia-hoja', c.apoya([(g * .22, 1.62), (g * .52, 2.16)], 'f', .035), .010, 'negro', 6, f'hoja{g}')
        if electrico:
            for g in (1, -1):
                c.parche('foco', poligono([(.42, .86), (.92, .98), (.92, .80), (.52, .70)], .05), .62, 'negro', .005)
                for q, z in ((.56, .80), (.70, .83), (.83, .87)): ojo_buey(c, q, z, .62, .038)
                break
            c.parche('emblema-m', poligono([(-.14, .86), (.14, .86), (.12, .80), (-.12, .80)], .03), 'f', 'cromo', .006, espejo=False); c.linea('canto', [(-1.05, .64), (1.05, .64)], 'f', .014, 'hendija', espejo=False)
        else:
            c.parche('boca', poligono([(-.98, 1.02), (.98, 1.02), (.60, .90, .2), (-.60, .90, .2)], .02), 'f', 'negro', .005, espejo=False); c.parche('rejilla', poligono([(-.52, .62), (.52, .62), (.44, .52), (-.44, .52)], .03), 'f', 'negro', .005, espejo=False); [c.linea('surco', [(-.58, z + .05), (-.2, z), (.2, z), (.58, z + .05)], 'f', .012, 'hendija', .004, False) for z in (.72, .79)]
            faro_punta(c, [(.36, .72), (.46, .60, .05), (.74, .66, .05), (.90, .92), (.86, .97), (.60, .84, .08)], .62, giro=[(.78, .84), (.86, .92), (.84, .95), (.74, .87)]); ojo_buey(c, .60, .53, .62, .035)
        patente(c, 0, .47, 'f', .42, .12)
        for g in (1, -1): # los espejos de brazo largo
            p = c.apoya([(9.98, 2.52)], 'l', 0)[0] * (1, g, 1); tubo('brazo-m', redondea3([p, p + (.30, g * .16, .04), p + (.62, g * .16, -.10), p + (.62, g * .15, -.30)], .12), .022, 'negro', 8, f'brazom{g}'); caja('espejo-m', p + (.62, g * .15, -.52), (.12, .23, .46), 'negro', .05, parte=f'espejom{g}'); caja('luna-m', p + (.555, g * .15, -.52), (.008, .18, .38), 'cromo', .003, parte=f'lunam{g}')
        # los costados
        if not electrico: [c.linea('raya', [(a, .98), (b, .98)], 'l', .035, 'blanco', .008) for a, b in ((.95, 10.2),)]
        [c.linea('rejilla-m', [(.30, z), (.86, z)], 'l', .022, 'oscuro', .006) for z in (np.arange(.62, 1.20, .055) if not electrico else np.arange(.72, 1.05, .055))]; c.linea('panel', [(.24, .56), (.92, .56), (.92, 1.24)], 'l')
        for x in (3.3, 4.6, 5.9, 7.2, 8.9): c.linea('panel', [(x, .40), (x, .94 if not electrico else .76)], 'l')
        c.linea('canto-b', [(3.0, .50), (7.35, .50)], 'l'); [caja('luz-lado', c.apoya([(x, .72)], 'l', .006)[0] * (1, g, 1), (.09, .014, .045), 'giro', .006, parte=f'll{x}{g}') for x in (3.15, 5.2, 7.05, 9.0) for g in (1, -1)]
        def derecha(R): bpy.data.objects.remove(R[0]) # esto va solo del lado de la vereda: las puertas
        import bpy
        for a, b, q in ((9.22, 10.08, .46), (4.62, 5.78, .46)):
            derecha(c.parche('puerta', poligono([(a, q), (a, 2.52), (b, 2.52), (b, q)], .04), 'l', 'negro', .014)); m = (a + b) / 2
            for x0, x1 in ((a + .05, m - .03), (m + .03, b - .05)): derecha(c.parche('hoja-puerta', poligono([(x0, q + .08), (x0, 2.44), (x1, 2.44), (x1, q + .08)], .04), 'l', 'vidrio negro', .020))
            derecha(c.linea('medio', [(m, q), (m, 2.5)], 'l', .02, 'oscuro', .022))
        # la cola y el techo
        farol(c, [(.52, 1.18), (.72, 1.18), (.72, .72), (.52, .72)], 2.55, giro=[(.53, .92), (.71, .92), (.71, .80), (.53, .80)]); patente(c, 0, .62, 'a'); c.parche('motor', poligono([(-.75, .75), (.75, .75), (.75, 1.35), (-.75, 1.35)], .04), 'a', 'plastico', .005, espejo=False); [c.linea('ranura', [(-.66, z), (.66, z)], 'a', .02, 'oscuro', .009, False) for z in np.arange(.82, 1.32, .07)]; c.faja('paragolpes-a', .50, .14, .05, 'chapa', .3, True)
        if electrico:
            for x0, x1, h in ((.7, 4.3, .24), (5.3, 9.0, .16)): caja('bateria', ((x0 + x1) / 2, 0, H + h / 2 - .02), (x1 - x0, 2.0, h), 'chapa', .09, parte=f'bat{x0}')
            c.linea('cable', redondea([(3.4, 1.02), (2.4, 1.10), (1.75, 1.18, .2), (1.45, 1.55, .2), (1.38, 1.90)], 6), 'l', .035, 'verde', .016); t = np.linspace(math.pi, math.tau, 14); c.linea('enchufe', [(1.38 + math.cos(k) * .24, 2.14 + math.sin(k) * .24) for k in t], 'l', .035, 'verde', .016); [c.linea('pata-e', [(1.38 + q, 2.12), (1.38 + q, 2.36)], 'l', .035, 'verde', .016) for q in (-.12, .12)]; cartel(c, '100% ELECTRICO', (5.6, 2.56), 'l', .27, 'verde')
        else: [caja('escotilla', (x, 0, H + .03), (.8, .8, .09), 'chapa', .03, parte=f'esc{x}') for x in (2.4, 7.4)]; cartel(c, interno, (6.5, .72), 'l', .27, 'blanco')
        ruedas(c, 'micro', .28, .03)
    return f, arma


def rojo(): return micro((196, 42, 38), lambda c, pone: None, '100 CENTRO', '107')


def electrico():
    def pinta(c, pone): material('verde', (104, 216, 74), 0, .5, luz=.6)
    return micro((186, 32, 38), pinta, '120 CENTRO', '', True)


def onda(c, pone, a, b):
    """La pintura de las líneas de barrio: dos colores que suben en curva hacia la cola, con un filete claro."""
    s = lambda P: [tuple(p) for p in redondea(P, 9)]; sube = [(3.0, .42), (4.6, .50, 1.0), (5.4, 1.30)] # la curva grande, de adelante abajo a la ventanilla
    pone('onda', s([(7.2, .37), (5.6, .46, 1.2), (4.0, .84, 1.2), (3.0, 1.30)]) + s([(1.9, 1.30), (2.9, .80, 1.2), (4.2, .37)]), 'l', b, .0035, 0); pone('filete', s([(4.2, .37), (2.9, .80, 1.2), (1.9, 1.30)]) + s([(1.6, 1.30), (2.6, .78, 1.2), (3.6, .37)]), 'l', 'blanco', .0035, 0)
    pone('punta', s([(10.45, .37), (10.45, 1.0), (10.2, 1.05, .1), (9.3, .80, .6), (8.75, .37)]), 'l', b, .006, 0, .04); pone('cola', [(.02, .43), (.02, 1.70), (.34, 1.45, .3), (.98, .95, .4), (.98, .43)], 'l', b, .008, .02, .04)


def verde():
    def pinta(c, pone):
        material('faja2', (58, 142, 72), 0, .25); onda(c, pone, None, 'faja2'); pone('techo', [(.12, -1.17), (.12, 1.17), (8.2, 1.17), (9.4, .2, .8), (8.2, -1.17)], 't', 'faja2', .010, .02, .05); pone('alero', [(.1, 2.60), (.1, 3.0), (8.4, 3.0), (7.2, 2.60)], 'l', 'faja2', .010, .02, .05); pone('trompa', [(-1.0, .40), (-1.04, .62), (-.5, .52, .2), (.5, .52, .2), (1.04, .62), (1.0, .40)], 'f', 'faja2', .006, .02, .04)
    return micro((192, 42, 40), pinta, '300 LUJAN', '312')


def amarillo():
    def pinta(c, pone):
        material('faja2', (190, 46, 38), 0, .25); material('faja3', (226, 122, 48), 0, .25); onda(c, pone, None, 'faja2'); pone('alero', [(.1, 2.60), (.1, 2.90), (1.6, 2.90, .3), (2.8, 2.60)], 'l', 'faja2', .0035, .02); pone('alero2', [(7.0, 2.60), (8.2, 2.90), (9.7, 2.90), (9.2, 2.60)], 'l', 'faja3', .0035, .02)
    return micro((236, 184, 52), pinta, '500 MAIPU', '521')


MICROS = dict(rojo=rojo, electrico=electrico, verde=verde, amarillo=amarillo)
