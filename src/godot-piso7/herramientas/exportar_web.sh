#!/bin/sh
# Exporta la versión web a salida/web.   GODOT=/ruta/a/godot sh herramientas/exportar_web.sh
# Lo de cada capítulo va en un archivo aparte (herramientas/reparte.py). El paquete del juego se renombra a datos.wasm: algunos servidores no entregan archivos .pck a la página.
cd "$(dirname "$0")/.." && mkdir -p salida/web && touch salida/.gdignore && rm -f salida/web/*.wasm
"${GODOT:-godot}" --headless --path . --export-release Web salida/web/index.html || exit 1
mv salida/web/index.pck salida/web/datos.wasm
python3 herramientas/reparte.py salida/web/datos.wasm || exit 1
sed -i 's/"index.pck":[0-9]*/"datos.wasm":'"$(wc -c < salida/web/datos.wasm)"'/; s/"executable":"index"/"executable":"index","mainPack":"datos.wasm"/' salida/web/index.html
grep -o 'GODOT_CONFIG = .*' salida/web/index.html
