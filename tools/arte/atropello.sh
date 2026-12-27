#!/bin/sh
# El atropello del Cap. 5: arte/atropello.png y .json, y dónde va cada cuadro de la caída (arte/atropello-caida.json).
#   PXL=/ruta/a/pxl.js sh tools/arte/atropello.sh     Después: python3 tools/arte/sprites25.py atropello, y herramientas/cuadrupedo.py
set -e
cd "$(dirname "$0")/../../arte"
T=$(mktemp -d)
{ grep -v '^sheet(' mutado.px.js; cat atropello.px.js; } > "$T/atropello.px.js"
(cd "$T" && timeout 100 node "$PXL" build atropello.px.js --only atropello) > "$T/sale.txt" || { tail -5 "$T/sale.txt"; exit 1; }
sed -n 's/^.*CAIDA //p' "$T/sale.txt" > atropello-caida.json
cp "$T/out/atropello.png" "$T/out/atropello.json" .
rm -r "$T"
