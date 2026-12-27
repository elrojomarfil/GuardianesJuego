"""El cuadrúpedo que atropella la camioneta en el Cap. 5 (scripts/asalto.gd): es otro como Ramírez, con el mismo esqueleto pero con otra ropa. La carrera sale
de arte/mutado.png; cruzar la calle y la caída, de arte/atropello.px.js (tools/arte/atropello.sh y sprites25.py atropello), que calcula hueso por hueso cómo
rueda el cuerpo. Escribe arte/cuadrupedo.png, su -n.png y datos/cuadrupedo.json; ahí, "caida" dice dónde va el centro de cada cuadro que vuela.
   python3 herramientas/cuadrupedo.py      después: godot --headless --path . --import"""
import json, os
import numpy as np
from PIL import Image

D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
ANCHO = 1000
RAIZ = f'{D}/../../arte'


def otra_ropa(a):
    """El pantalón azul de Ramírez pasa a ser una bata bordó; la carne y los huesos quedan igual."""
    r, g, b = (a[..., i].astype(int) for i in range(3))
    azul = (b > r + 14) & (b > g + 8)
    luz = (r + g + b)[azul] / 3
    a[azul, 0], a[azul, 1], a[azul, 2] = np.clip(luz * 1.75, 0, 255), luz * .5, luz * .62
    return a


def main():
    c = json.load(open(f'{D}/datos/cuadros.json'))['mutado']
    f = json.load(open(f'{RAIZ}/atropello.json'))['frames']
    mutado = [Image.open(f'{D}/arte/mutado{s}.png').convert('RGBA') for s in ('', '-n')]
    golpe = [Image.open(f'{RAIZ}/25/atropello{s}.png').convert('RGBA') for s in ('', '-n')]
    cuadros = {} # nombre: [las dos imágenes, lo que va después en la ficha]
    for k in c:
        if k.startswith('mutado_corre_'):
            a, b, w, h = c[k][:4]
            cuadros[k] = [[q.crop((a, b, a + w, b + h)) for q in mutado], c[k][4:]]
    caida, centros = [], json.load(open(f'{RAIZ}/atropello-caida.json'))
    for k, v in f.items():
        a, b, w, h = (v['frame'][q] for q in 'xywh')
        par = [q.crop((a, b, a + w, b + h)) for q in golpe]
        if 'vuela' in k: # recortado, con el lugar de la esquina respecto del golpe
            x0, y0, x1, y1 = par[0].getbbox()
            x, alto = centros[int(k.rsplit('_', 1)[1])]
            caida.append([round(x + x0 - w / 2, 1), round(alto - y0 + h / 2, 1)])
            par = [q.crop((x0, y0, x1, y1)) for q in par]
        cuadros[k] = [par, []]
    lugar, x, y, fila = {}, 0, 0, 0
    for k, (par, _) in cuadros.items():
        w, h = par[0].size
        if x + w > ANCHO:
            x, y, fila = 0, y + fila + 1, 0
        lugar[k], x, fila = (x, y), x + w + 1, max(fila, h)
    for i, s in enumerate(('', '-n')):
        n = Image.new('RGBA', (ANCHO, y + fila))
        for k, p in lugar.items():
            n.paste(cuadros[k][0][i], p)
        if not s:
            n = Image.fromarray(otra_ropa(np.array(n)))
        n.save(f'{D}/arte/cuadrupedo{s}.png')
    d = {k.replace('mutado', 'cuad'): [*p, *cuadros[k][0][0].size, *cuadros[k][1]] for k, p in lugar.items()}
    json.dump(d | {'caida': caida}, open(f'{D}/datos/cuadrupedo.json', 'w'))
    print(len(lugar), 'cuadros', n.size)


if __name__ == '__main__':
    main()
