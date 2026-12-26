#!/bin/sh
# Arma las hojas del Cap. 7: arte/maquinas.png y .json (el mecatrónico, suelto; los drones salen de src/godot-piso7/herramientas/invasores.py), arte/cap7.png y .json (Clara que abraza y se tapa
# la pulsera, y los cuerpos que se levantan, con el esqueleto de vecinos.px.js y lo de cap5.px.js) y arte/espe7.png y .json (Espe que abraza).
#   PXL=/ruta/a/pxl.js sh tools/arte/cap7.sh     Después: python3 tools/arte/sprites25.py maquinas cap7 espe7, y herramientas/preparar_cap7.py
set -e
[ -n "$PXL" ] || { echo "falta PXL=/ruta/a/pxl.js"; exit 1; }
cd "$(dirname "$0")/../../arte"
T=$(mktemp -d)
for p in "maquinas" "cap7 vecinos cap5" "espe7 personajes"; do
  set -- $p; n=$1; shift
  { for b in "$@"; do grep -v '^sheet(' "$b.px.js"; done; cat "$n.px.js"; } > "$T/$n.px.js"
  (cd "$T" && timeout 100 node "$PXL" build "$n.px.js" --only "$n") > "$T/$n.txt" || { tail -5 "$T/$n.txt"; exit 1; }
  cp "$T/out/$n.png" "$T/out/$n.json" .
done
rm -r "$T"
