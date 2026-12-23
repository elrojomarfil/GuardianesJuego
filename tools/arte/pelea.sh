#!/bin/sh
# Arma las hojas de la pelea del piso 7 en Godot: arte/pelea.png y .json (Josefa, con dónde está la linterna en pelea-luz.json)
# arte/pelea-mutado.png y .json (Ramírez) y arte/pelea-tomero.png y .json (el Tomero, con las mismas poses de pelea.px.js). Los dibujos usan el esqueleto de personajes.px.js y mutado.px.js: se pega un archivo atrás del otro.
#   PXL=/ruta/a/pxl.js sh tools/arte/pelea.sh     Después: python3 tools/arte/sprites25.py pelea pelea-mutado pelea-tomero, y herramientas/preparar_arte.py
set -e
cd "$(dirname "$0")/../../arte"
T=$(mktemp -d)
for p in "personajes pelea" "mutado pelea-mutado" "personajes pelea-tomero"; do
  set -- $p
  { grep -v '^sheet(' "$1.px.js"; if [ "$2" = pelea-tomero ]; then echo 'const PARA_TOMERO = true'; cat pelea.px.js; else cat "$2.px.js"; fi; } > "$T/$2.px.js"
  (cd "$T" && timeout 100 node "$PXL" build "$2.px.js" --only "$2") > "$T/$2.txt" || { tail -5 "$T/$2.txt"; exit 1; }
  sed -n 's/^.*PELEA //p' "$T/$2.txt" > "$T/$2.luz"
  cp "$T/out/$2.png" "$T/out/$2.json" .
done
cp "$T/pelea.luz" pelea-luz.json
rm -r "$T"
