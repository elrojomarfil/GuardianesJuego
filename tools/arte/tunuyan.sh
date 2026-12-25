#!/bin/sh
# Arma las hojas de Tunuyán: arte/tunuyan.png y .json (los vecinos, con el esqueleto de vecinos.px.js y lo de cap5.px.js) y arte/caballo.png
# y .json (el caballo, solo y montado, y los animales secos, con el Tomero de personajes.px.js).
#   PXL=/ruta/a/pxl.js sh tools/arte/tunuyan.sh     Después: python3 tools/arte/sprites25.py tunuyan caballo, y herramientas/preparar_tunuyan.py
set -e
[ -n "$PXL" ] || { echo "falta PXL=/ruta/a/pxl.js"; exit 1; }
cd "$(dirname "$0")/../../arte"
T=$(mktemp -d)
for p in "tunuyan vecinos cap5" "caballo personajes"; do
  set -- $p; n=$1; shift
  { for b in "$@"; do grep -v '^sheet(' "$b.px.js"; done; cat "$n.px.js"; } > "$T/$n.px.js"
  (cd "$T" && timeout 100 node "$PXL" build "$n.px.js" --only "$n") > "$T/$n.txt" || { tail -5 "$T/$n.txt"; exit 1; }
  cp "$T/out/$n.png" "$T/out/$n.json" .
done
rm -r "$T"
