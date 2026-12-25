#!/bin/sh
# Arma las hojas del Cap. 5: arte/cap5.png y .json (la gente, Clara y el perro, con el esqueleto de vecinos.px.js) y arte/fal.png y .json
# (el Tomero con el fusil y llevando la camilla, con el de personajes.px.js), y arte/fal-boca.json (dónde queda la punta del caño).
#   PXL=/ruta/a/pxl.js sh tools/arte/cap5.sh     Después: python3 tools/arte/sprites25.py cap5 fal, y herramientas/preparar_cap5.py
set -e
[ -n "$PXL" ] || { echo "falta PXL=/ruta/a/pxl.js"; exit 1; }
cd "$(dirname "$0")/../../arte"
T=$(mktemp -d)
for p in "vecinos cap5" "personajes fal"; do
  set -- $p
  { grep -v '^sheet(' "$1.px.js"; [ "$2" != fal ] || { echo 'const PARA_TOMERO = true'; grep -v '^sheet(' pelea.px.js; }; cat "$2.px.js"; } > "$T/$2.px.js"
  (cd "$T" && timeout 100 node "$PXL" build "$2.px.js" --only "${SOLO:-$2}") > "$T/$2.txt" || { tail -5 "$T/$2.txt"; exit 1; }
  cp "$T/out/$2.png" "$T/out/$2.json" .
done
sed -n 's/^.*FAL_BOCA //p' "$T/fal.txt" > fal-boca.json
rm -r "$T"
