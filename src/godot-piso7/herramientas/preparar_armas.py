"""El Tomero con el arma en las manos mientras anda: recorta la hoja armas (arte/) y anota dónde queda cada cuadro.
   PXL=/ruta/a/pxl.js sh tools/arte/armas.sh, python3 tools/arte/sprites25.py armas  y después  python3 herramientas/preparar_armas.py"""
import json
from preparar_cap5 import D, hoja

if __name__ == '__main__':
    json.dump(hoja('armas'), open(f'{D}/datos/armas.json', 'w'), separators=(',', ':'))
