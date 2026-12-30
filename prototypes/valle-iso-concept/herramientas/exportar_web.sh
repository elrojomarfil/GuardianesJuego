#!/bin/sh
# PROTOTYPE - NOT FOR PRODUCTION
# GODOT=/ruta/a/godot sh herramientas/exportar_web.sh     queda en salida/web/ (el .pck sale como datos.wasm, porque los artifacts no sirven .pck)
cd "$(dirname "$0")/.." || exit 1
rm -rf salida; mkdir -p salida/web; "${GODOT:-godot}" --headless --path . --import > /dev/null 2>&1; "${GODOT:-godot}" --headless --path . --export-release Web salida/web/index.html > /dev/null 2>&1 || exit 1
cd salida/web; mv index.pck datos.wasm
sed -i 's/"index.pck":[0-9]*/"datos.wasm":'"$(wc -c < datos.wasm)"'/; s/"executable":"index"/"executable":"index","mainPack":"datos.wasm"/' index.html; ls -la
