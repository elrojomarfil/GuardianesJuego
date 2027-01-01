#!/bin/sh
# Tunuyán isométrico solo, con el menú para empezar en cada parte, para probarlo sin el resto del juego.
#   GODOT=/ruta/a/godot sh iso/herramientas/exportar_sola.sh carpeta     queda en carpeta/web
A="$(cd "$(dirname "$0")/../.." && pwd)"; mkdir -p "$1" && cd "$1" || exit 1
rm -rf proyecto web; mkdir -p proyecto/musica proyecto/scripts proyecto/.godot web; cd proyecto
cp -r "$A/iso" "$A/sonidos" "$A/fuentes" .; for m in tunuyan vuelo miedo; do cp "$A/musica/$m.mp3" "$A/musica/$m.mp3.import" musica/; done
mkdir -p scripts; cp "$A"/scripts/dos_capas.gd* scripts/ # las piernas aparte de los brazos, las usan todos
cp -r "$A/.godot/imported" .godot/; cp iso/herramientas/sola-project.cfg project.godot; cp iso/herramientas/sola-presets.cfg export_presets.cfg
printf 'class_name Hud\nconst BLOQUE := preload("res://fuentes/anton.woff2")\n' > scripts/hud.gd # lo único del juego que usa: la letra del título
"${GODOT:-godot}" --headless --path . --import > /dev/null 2>&1; "${GODOT:-godot}" --headless --path . --export-release Web ../web/index.html || exit 1
cd ../web; mv index.pck datos.wasm
sed -i 's/"index.pck":[0-9]*/"datos.wasm":'"$(wc -c < datos.wasm)"'/; s/"executable":"index"/"executable":"index","mainPack":"datos.wasm"/' index.html
