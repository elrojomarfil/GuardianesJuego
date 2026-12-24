"""Lo que se ve al norte del Hospital Central (Cap. 5, la calle): la ciudad baja con sus árboles, sin montañas, que están al oeste. Va en
arte/ciudad.png con la misma disposición que arte/cielo.png, así la dibuja el mismo shader: lejos en la fila 0 (104 de alto), cerca en la 104 (46),
y abajo las nubes de siempre.   python3 herramientas/ciudad.py"""
import os
import random
from PIL import Image, ImageDraw

D = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ANCHO = {0: 1280, 104: 1100}  # lo que repite el shader en cada fila
LEJOS = [(58, 70, 108), (46, 57, 92), (36, 45, 76)]  # cara con luna, cara en sombra, ventana
CERCA = [(50, 60, 92), (38, 47, 76), (28, 35, 60)]
HOJAS = [(26, 40, 52), (34, 54, 62), (46, 72, 76), (62, 92, 90)]
TECHO = (78, 92, 130)
PRENDIDA = (240, 196, 120)

def edificio(d, r, x, piso, ancho, alto, tonos, prendidas):
    y = piso - alto
    lado = max(2, ancho // 4)
    d.rectangle([x, y, x + ancho - 1, piso], fill=tonos[0])
    d.rectangle([x + ancho - lado, y, x + ancho - 1, piso], fill=tonos[1])
    d.line([x, y, x + ancho - 1, y], fill=TECHO)
    for j in range(y + 3, piso - 1, 4):
        for i in range(x + 2, x + ancho - lado - 1, 3):
            d.point((i, j), fill=PRENDIDA if r.random() < prendidas else tonos[2])
    if alto > 12 and r.random() < 0.7:  # el tanque de agua
        t = x + r.randrange(1, max(2, ancho - lado - 4))
        d.rectangle([t, y - 3, t + 4, y - 1], fill=tonos[1])
    if r.random() < 0.2:
        d.line([x + ancho // 2, y - 7, x + ancho // 2, y], fill=tonos[1])

def arbol(d, r, x, piso, radio):
    """Copas redondas, amontonadas, con la luna de arriba."""
    bolas = [(x + r.randint(-radio, radio), piso - radio + r.randint(-radio // 2, radio // 3), r.randint(radio // 2, radio)) for _ in range(6)]
    for tono, corre, achica in ((0, 1, 0), (1, 0, 1), (2, -1, 3), (3, -2, 5)):
        for bx, by, b in bolas:
            q = b - achica
            if q > 0:
                d.ellipse([bx - q + corre, by - q + corre, bx + q + corre, by + q // 2 + corre], fill=HOJAS[tono])
    d.rectangle([x - radio, piso - radio // 2, x + radio, piso], fill=HOJAS[0])

def main():
    r = random.Random(7)
    o = Image.open(f'{D}/arte/cielo.png').convert('RGBA')
    o.paste((0, 0, 0, 0), (0, 0, o.width, 150))
    lejos = Image.new('RGBA', (ANCHO[0], 104))
    d = ImageDraw.Draw(lejos)
    x = 0
    while x < ANCHO[0]:  # casi todo bajo, y cada tanto un edificio
        torre = r.random() < 0.16
        a = r.randint(9, 15) if torre else r.randint(12, 26)
        edificio(d, r, x, 103, a, r.randint(24, 37) if torre else r.randint(11, 18), LEJOS, 0.05)
        x += a + r.choice([0, 0, 1, 3])
    for _ in range(90):
        arbol(d, r, r.randrange(ANCHO[0]), 103, r.randint(4, 6))
    cerca = Image.new('RGBA', (ANCHO[104], 46))
    d = ImageDraw.Draw(cerca)
    x = 0
    while x < ANCHO[104]:
        a = r.randint(18, 38)
        if r.random() < 0.6:
            edificio(d, r, x, 45, a, r.randint(9, 16), CERCA, 0.04)
        x += a + r.randint(0, 8)
    for _ in range(100):
        arbol(d, r, r.randrange(ANCHO[104]), 45, r.randint(5, 9))
    o.paste(lejos, (0, 0))
    o.paste(cerca, (0, 104))
    o.save(f'{D}/arte/ciudad.png')

main()
