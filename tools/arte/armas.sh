#!/bin/sh
# Arma arte/armas.png y .json: el Tomero con la escopeta, la recortada o el FAL en las manos mientras anda (arte/armas.px.js).
#   PXL=/ruta/a/pxl.js sh tools/arte/armas.sh     Después: python3 tools/arte/sprites25.py armas, y herramientas/preparar_armas.py
set -e
[ -n "$PXL" ] || { echo "falta PXL=/ruta/a/pxl.js"; exit 1; }
cd "$(dirname "$0")/../../arte"
T=$(mktemp -d)
{ grep -v '^sheet(' personajes.px.js; echo 'const PARA_TOMERO = true'; grep -v 'sheet("pelea' pelea.px.js; cat armas.px.js; } > "$T/armas.px.js"
(cd "$T" && timeout 100 node "$PXL" build armas.px.js --only armas) > "$T/armas.txt" || { tail -5 "$T/armas.txt"; exit 1; }
cp "$T/out/armas.png" "$T/out/armas.json" .
rm -r "$T"
