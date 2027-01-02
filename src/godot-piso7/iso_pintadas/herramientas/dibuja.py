"""Las pintadas de las calles, hechas a mano alzada por código: cada letra son trazos de aerosol o de brocha que tiemblan, chorrean y se gastan. Salen a 26 píxeles por metro, el tamaño de píxel de las paredes.
    python iso_pintadas/herramientas/dibuja.py        → arte/<nombre>.png  (numpy y Pillow; después, godot --headless --path . --import)
Las frases "El agua de Mendoza no se negocia", "La 7722 no se toca" y "El agua no se vende" son de Cris (2/1/2027). Dónde va cada una: scripts/pintadas.gd."""
import math, os, zlib
import numpy as np
from PIL import Image, ImageDraw
SALE = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'arte'); PM = 26; S = 4

def arco(cx, cy, rx, ry, a, b, n=10): return [(cx + rx * math.cos(math.radians(a + (b - a) * i / n)), cy + ry * math.sin(math.radians(a + (b - a) * i / n))) for i in range(n + 1)]
O = arco(.31, .5, .31, .5, 90, 450, 18)
# ancho de la letra y sus trazos, en una caja de 1 de alto, con la y para arriba
LETRAS = {
    ' ': (.34, []), 'A': (.66, [[(0, 0), (.33, 1), (.66, 0)], [(.12, .34), (.55, .34)]]), 'B': (.56, [[(0, 0), (0, 1)], [(0, 1), *arco(.26, .76, .26, .24, 90, -90), (0, .52)], [(0, .52), *arco(.28, .26, .28, .26, 90, -90), (0, 0)]]),
    'C': (.58, [arco(.34, .5, .34, .5, 48, 312, 14)]), 'D': (.6, [[(0, 0), (0, 1), *arco(.2, .5, .4, .5, 90, -90, 12), (0, 0)]]), 'E': (.5, [[(.5, 1), (0, 1), (0, 0), (.5, 0)], [(0, .52), (.42, .52)]]),
    'G': (.64, [[*arco(.34, .5, .34, .5, 48, 340, 14), (.64, .46), (.36, .46)]]), 'H': (.58, [[(0, 0), (0, 1)], [(.58, 0), (.58, 1)], [(0, .5), (.58, .5)]]), 'I': (.06, [[(.03, 0), (.03, 1)]]),
    'L': (.48, [[(0, 1), (0, 0), (.48, 0)]]), 'M': (.76, [[(0, 0), (.04, 1), (.38, .3), (.72, 1), (.76, 0)]]), 'N': (.6, [[(0, 0), (0, 1), (.6, 0), (.6, 1)]]), 'O': (.62, [O]), 'Q': (.64, [O, [(.38, .24), (.66, -.08)]]),
    'R': (.56, [[(0, 0), (0, 1), *arco(.26, .74, .28, .26, 90, -90), (0, .48)], [(.24, .48), (.56, 0)]]), 'S': (.52, [[*arco(.26, .75, .26, .25, 40, 250, 9), *arco(.26, .25, .27, .25, 70, -140, 9)]]), 'T': (.6, [[(0, 1), (.6, 1)], [(.3, 1), (.3, 0)]]),
    'U': (.58, [[(0, 1), *arco(.29, .29, .29, .29, 180, 360), (.58, 1)]]), 'V': (.62, [[(0, 1), (.31, 0), (.62, 1)]]), 'X': (.58, [[(0, 0), (.58, 1)], [(0, 1), (.58, 0)]]), 'Y': (.6, [[(0, 1), (.3, .5), (.6, 1)], [(.3, .5), (.3, 0)]]), 'Z': (.56, [[(0, 1), (.56, 1), (0, 0), (.56, 0)]]),
    '2': (.52, [[*arco(.26, .74, .26, .26, 165, -35, 9), (0, 0), (.54, 0)]]), '7': (.54, [[(0, 1), (.54, 1), (.18, 0)], [(.14, .48), (.5, .48)]]), '?': (.48, [[*arco(.24, .76, .24, .24, 170, -60, 9), (.24, .46), (.24, .28)], [(.24, .02), (.25, .0)]]), '!': (.08, [[(.04, 1), (.04, .3)], [(.04, .02), (.05, 0)]]),
}
LETRAS['¿'] = (.48, [[(.48 - x, .9 - y) for x, y in t] for t in LETRAS['?'][1]])
for a, b in (('Á', 'A'), ('É', 'E'), ('Ó', 'O')): w, t = LETRAS[b]; LETRAS[a] = (w, t + [[(w * .48, 1.1), (w * .74, 1.27)]])

def hex_(c): return np.array([int(c[i:i + 2], 16) for i in (0, 2, 4)])
def pintada(nombre, renglones, alto, color, trazo=.15, fondo=None, chorrea=.35, gasta=.10, sube=.0, junto=.23, firma=None, tacha=False):
    """alto: el de la letra, en metros. trazo: su grosor, en partes del alto. fondo: el color de la mano de cal que hay abajo. chorrea: cuántas letras gotean. gasta: cuánto se saltó. sube: cuánto trepa el renglón."""
    R = np.random.default_rng(zlib.crc32(nombre.encode())); u = alto * PM * S; g = trazo * u; aire = int(u * .30) + 6 * S; linea = u * 1.42
    anchos = [sum(LETRAS[c][0] + junto for c in t) * u for t in renglones]; W = int(max(anchos) + aire * 2 + u * .1); H = int(aire * 2 + u * 1.12 + linea * (len(renglones) - 1) + abs(sube) * max(anchos)); W += -W % S; H += -H % S
    im = Image.new('L', (W, H)); d = ImageDraw.Draw(im); gotas = []
    def traza(P, g):
        P = [np.array(p) for p in P]; Q = []
        for a, b in zip(P, P[1:]): n = max(1, int(np.hypot(*(b - a)) / (g * .3))); Q += [a + (b - a) * i / n for i in range(n)]
        Q.append(P[-1]); f = R.uniform(0, 6, 2)
        for i, q in enumerate(Q): # la mano tiembla, y aprieta más o menos
            r = g / 2 * (1 + .13 * math.sin(i * .21 + f[0])); x, y = q + np.array((math.sin(i * .13 + f[1]), math.cos(i * .17 + f[0]))) * g * .10; d.ellipse((x - r, y - r, x + r, y + r), fill=255)
        return Q
    for k, t in enumerate(renglones):
        x = aire + (max(anchos) - anchos[k]) * R.uniform(.15, .75); y0 = H - aire - (len(renglones) - 1 - k) * linea; x_ = x
        for c in t:
            w, T = LETRAS[c]; e = R.uniform(.93, 1.07); b = R.uniform(-.035, .035) * u; inc = R.uniform(-.05, .05)
            for P in T:
                Q = traza([(x + (px + inc * py) * u, y0 + b - sube * (x - x_) - py * u * e) for px, py in P], g)
                if R.random() < chorrea: gotas.append(max(Q, key=lambda q: q[1] + R.uniform(0, g * .5)))
            x += (w + junto) * u
    for x, y in gotas: # la pintura que se corrió para abajo
        l = R.uniform(.12, .5) * u; r = max(S * .62, g * .15); d.rectangle((x - r, y, x + r, y + l), fill=255); d.ellipse((x - r * 1.35, y + l - r, x + r * 1.35, y + l + r * 1.9), fill=255)
    m = np.asarray(im, float).reshape(H // S, S, W // S, S).mean((1, 3)) / 255; h, w = m.shape
    def ruido(n): q = np.asarray(Image.fromarray((R.random((h // n + 2, w // n + 2)) * 255).astype('uint8')).resize((w + n, h + n), Image.BILINEAR), float)[:h, :w] / 255; return q
    grano = R.random((h, w)); viejo = ruido(7) * .55 + ruido(3) * .3 + grano * .15; salta = viejo < np.quantile(viejo, gasta); F = np.zeros((h, w, 4), 'uint8')
    if fondo: # la mano de cal: un rectángulo de rodillo, desparejo en los bordes
        yy, xx = np.mgrid[:h, :w]; j = 2 + ruido(5) * 5; cal = (yy > j) & (yy < h - j) & (xx > j) & (xx < w - j) & (viejo > np.quantile(viejo, .07)); c = hex_(fondo); F[cal, :3] = (c * (.9 + .14 * ruido(9)[..., None]))[cal].clip(0, 255); F[cal, 3] = 255
    c = hex_(color); lleno = (m > .5) & ~salta; borde = (m > .5) & (np.minimum.reduce([np.roll(m, s, a) for s, a in ((1, 0), (-1, 0), (1, 1), (-1, 1))]) <= .5)
    halo = np.asarray(Image.fromarray((m * 255).astype('uint8')).resize((w // 3 + 1, h // 3 + 1), Image.BOX).resize((w, h), Image.BILINEAR), float) / 255; polvo = (m <= .5) & (grano < halo * (.0 if fondo else .34)) # las gotitas del aerosol alrededor
    tono = np.where(borde, .86, 1.)[..., None] * (.93 + .12 * ruido(5)[..., None]); q = lleno | polvo; F[q, :3] = (c * tono)[q].clip(0, 255); F[q, 3] = 255
    guarda(nombre, F)
def guarda(nombre, F):
    Image.fromarray(F).save(os.path.join(SALE, nombre + '.png'), optimize=True); print('%-14s %5.1f x %.1f m' % (nombre, F.shape[1] / PM, F.shape[0] / PM))
def gota(nombre, color, alto=1.5):
    """El esténcil: una gota con una calavera adentro."""
    n = 120; im = Image.new('L', (n, int(n * 1.4))); d = ImageDraw.Draw(im); c = n / 2; y = n * .88
    P = [(c, 4)] + [(c + n * .44 * math.sin(a) * (1 - .0 * a), y - n * .46 * math.cos(a)) for a in np.linspace(.95, math.tau - .95, 40)]; d.polygon(P, fill=255)
    d.ellipse((c - 31, y - 34, c + 31, y + 18), fill=0); d.rectangle((c - 17, y + 8, c + 17, y + 33), fill=0); [d.ellipse((c + s * 14 - 9, y - 16, c + s * 14 + 9, y + 4), fill=255) for s in (-1, 1)]; d.polygon([(c, y + 2), (c - 5, y + 12), (c + 5, y + 12)], fill=255); [d.rectangle((c + q - 1.6, y + 20, c + q + 1.6, y + 33), fill=255) for q in (-8, 0, 8)]
    h = int(alto * PM); w = int(h / 1.4); m = np.asarray(im.resize((w, h), Image.BOX)) > 128; R = np.random.default_rng(5); F = np.zeros((h, w, 4), 'uint8'); q = m & (R.random((h, w)) > .05); F[q, :3] = hex_(color); F[q, 3] = 255; guarda(nombre, F)

if __name__ == '__main__':
    os.makedirs(SALE, exist_ok=True); B, N, RO, AZ, CE = 'e9e6dc', '16151a', 'b3261f', '1f4fa0', '5fb4e0'
    # las de Cris
    for n, t in (('1', 'EL AGUA DE'), ('2', 'MENDOZA'), ('3', 'NO SE NEGOCIA')): pintada('negocia-banco-' + n, [t], 1.12, B, chorrea=.28, gasta=.05) # en tres, para que los árboles de la vereda caigan entre las palabras
    pintada('negocia-mural', ['EL AGUA DE MENDOZA', 'NO SE NEGOCIA'], 1.05, AZ, .17, fondo='d9d6ca', chorrea=.06)
    pintada('negocia-canal', ['EL AGUA DE MENDOZA NO SE NEGOCIA'], 1.5, B, .15, chorrea=.1, gasta=.14)
    pintada('7722-ladrillo', ['LA 7722 NO SE TOCA'], 1.05, B, chorrea=.3)
    pintada('7722-negro', ['LA 7722', 'NO SE TOCA'], .74, B, .16, chorrea=.3, gasta=.05)
    pintada('7722-canal', ['LA 7722 NO SE TOCA'], 1.6, CE, .16, chorrea=.1, gasta=.14)
    pintada('vende-canal', ['EL AGUA NO SE VENDE'], 1.5, B, .16, chorrea=.1, gasta=.14)
    pintada('vende-rojo', ['EL AGUA', 'NO SE VENDE'], 1.2, RO, .15, chorrea=.45, sube=.02)
    pintada('vende-negro', ['EL AGUA NO SE VENDE'], 1.3, N, .14, chorrea=.35)
    # las nuestras: las de antes
    pintada('oro', ['EL AGUA VALE MÁS QUE EL ORO'], .84, N, .16, chorrea=.25, gasta=.05)
    pintada('oro-canal', ['EL AGUA VALE MÁS QUE EL ORO'], 1.5, 'e0b23c', .15, chorrea=.1, gasta=.14)
    pintada('vendimia', ['SIN AGUA', 'NO HAY VENDIMIA'], 1.0, '5a1f4a', .16, chorrea=.3)
    pintada('vendimia-cal', ['SIN AGUA NO', 'HAY VENDIMIA'], 1.05, '7a2050', .17, fondo='d9d6ca', chorrea=.06)
    pintada('memoria', ['EL AGUA TIENE MEMORIA'], 1.15, B, .14, chorrea=.3)
    # y las que aparecieron después
    pintada('avisaron', ['NOS', 'AVISARON'], 1.2, RO, .15, chorrea=.7, gasta=.02)
    pintada('avisaron-grande', ['NOS AVISARON'], 1.5, RO, .14, chorrea=.7, gasta=.02)
    pintada('canilla', ['NO TOMES', 'DE LA CANILLA'], 1.05, RO, .15, chorrea=.6, gasta=.02)
    pintada('echaron', ['¿QUÉ LE ECHARON', 'AL AGUA?'], .72, B, .17, chorrea=.45, gasta=.03)
    gota('gota-negra', N)
