"""El cuadrúpedo que ataca la camioneta en el Cap. 5 (scripts/asalto.gd): es otro como Ramírez, con sus mismos dibujos (arte/mutado.png) pero con otra ropa.
Lleva solo los cuadros que usa, así no hay que bajar la hoja entera del Cap. 3. Escribe arte/cuadrupedo.png, su -n.png y datos/cuadrupedo.json.
   python3 herramientas/cuadrupedo.py      después: godot --headless --path . --import"""
import json, os
import numpy as np
from PIL import Image

D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
USA = ('corre', 'salto', 'ataca', 'pencima0', 'pempujado', 'golpeado', 'quieto')
ANCHO = 700


def otra_ropa(a):
    """El pantalón azul de Ramírez pasa a ser una bata bordó; la carne y los huesos quedan igual."""
    r, g, b = (a[..., i].astype(int) for i in range(3))
    azul = (b > r + 14) & (b > g + 8)
    luz = (r + g + b)[azul] / 3
    a[azul, 0], a[azul, 1], a[azul, 2] = np.clip(luz * 1.75, 0, 255), luz * .5, luz * .62
    return a


def main():
    c = json.load(open(f'{D}/datos/cuadros.json'))['mutado']
    claves = [k for k in c if k.startswith(tuple(f'mutado_{q}_' for q in USA))]
    hojas = [Image.open(f'{D}/arte/mutado{s}.png').convert('RGBA') for s in ('', '-n')]
    lugar, x, y, fila = {}, 0, 0, 0
    for k in claves:
        w, h = c[k][2:4]
        if x + w > ANCHO:
            x, y, fila = 0, y + fila + 1, 0
        lugar[k], x, fila = (x, y), x + w + 1, max(fila, h)
    for s, hoja in zip(('', '-n'), hojas):
        n = Image.new('RGBA', (ANCHO, y + fila))
        for k, p in lugar.items():
            a, b, w, h = c[k][:4]
            n.paste(hoja.crop((a, b, a + w, b + h)), p)
        if not s:
            n = Image.fromarray(otra_ropa(np.array(n)))
        n.save(f'{D}/arte/cuadrupedo{s}.png')
    json.dump({k.replace('mutado', 'cuad'): [*p, *c[k][2:]] for k, p in lugar.items()}, open(f'{D}/datos/cuadrupedo.json', 'w'))
    print(len(lugar), 'cuadros', n.size)


if __name__ == '__main__':
    main()
