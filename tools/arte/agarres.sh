#!/bin/sh
# Arma arte/agarres.png y .json: los agarres de cada enemigo (Caps. 1 a 4). Los dibujos usan el esqueleto de personajes.px.js:
# se pega un archivo atrás del otro. Imprime AGARRES_LAMP (dónde está la linterna en cada cuadro), que va en index.html.
#   PXL=/ruta/a/pxl.js sh tools/arte/agarres.sh     Después: python3 tools/arte/sprites25.py agarres
set -e
cd "$(dirname "$0")/../../arte"
T=$(mktemp -d)
{ grep -v '^sheet(' personajes.px.js; cat agarres.px.js; } > "$T/agarres.px.js"
(cd "$T" && timeout 100 node "$PXL" build agarres.px.js --only agarres) > "$T/salida.txt" || { tail -5 "$T/salida.txt"; exit 1; }
grep -o 'AGARRES_LAMP.*' "$T/salida.txt"
cp "$T/out/agarres.png" "$T/out/agarres.json" .
rm -r "$T"
