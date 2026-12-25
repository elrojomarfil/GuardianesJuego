#!/bin/sh
# Arma las hojas del Cap. 6: arte/cap6.png y .json (los vecinos, el fraile y los refugiados, con el esqueleto de vecinos.px.js y lo de
# cap5.px.js) y arte/josefa6.png y .json (Josefa con el banco, la soga y de la mano con Espe, con el de personajes.px.js).
#   PXL=/ruta/a/pxl.js sh tools/arte/cap6.sh     Después: python3 tools/arte/sprites25.py cap6 josefa6, y herramientas/preparar_cap6.py
set -e
[ -n "$PXL" ] || { echo "falta PXL=/ruta/a/pxl.js"; exit 1; }
cd "$(dirname "$0")/../../arte"
T=$(mktemp -d)
for p in "cap6 vecinos cap5" "josefa6 personajes"; do
  set -- $p; n=$1; shift
  { for b in "$@"; do grep -v '^sheet(' "$b.px.js"; done; cat "$n.px.js"; } > "$T/$n.px.js"
  (cd "$T" && timeout 100 node "$PXL" build "$n.px.js" --only "$n") > "$T/$n.txt" || { tail -5 "$T/$n.txt"; exit 1; }
  cp "$T/out/$n.png" "$T/out/$n.json" .
done
rm -r "$T"
