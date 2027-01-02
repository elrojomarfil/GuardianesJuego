#!/bin/sh
# La muestra del inventario, sola, con su menú.   sh iso_inventario/herramientas/exportar_sola.sh carpeta     queda en carpeta/web
# Lleva los Caps. 1 a 4 isométricos tal cual (iso_valle, iso_edificio) y esta carpeta. Sin los sonidos que esos capítulos no usan: un artifact deja hasta 32 MB por archivo.
A="$(cd "$(dirname "$0")/../.." && pwd)"; mkdir -p "$1" && cd "$1" || exit 1
rm -rf proyecto web; mkdir -p proyecto/musica proyecto/.godot web; cd proyecto
cp -r "$A/iso_valle" "$A/iso_edificio" "$A/iso_inventario" "$A/iso_sigilo" "$A/sonidos" "$A/fuentes" .
mkdir -p iso_cap5/arte; cp -r "$A/iso_cap5/scripts" "$A/iso_cap5/shaders" iso_cap5/; cp "$A"/iso_cap5/arte/letra* iso_cap5/arte/ # los Caps. 1 y 2 usan los scripts del sigilo
for m in $(grep -rhoE 'res://musica/[a-z0-9-]+\.(mp3|ogg)' "$A/iso_valle/scripts" "$A/iso_edificio/scripts" | sed 's|.*/||' | sort -u); do cp "$A/musica/$m" "$A/musica/$m.import" musica/; done
for s in lluvia dron* mec-* casco-* caballo-* perro-* sierra-corta trompeta relincho murmullo martillo campana auto-motor; do rm -f sonidos/$s.ogg sonidos/$s.ogg.import; done
mkdir -p scripts; cp "$A"/scripts/dos_capas.gd* scripts/ # las piernas aparte de los brazos, las usan todos
cp -r "$A/iso_pintadas" .; rm -rf iso_pintadas/herramientas # las pintadas de las paredes: las carga el mundo.gd de cada calle
cp -r "$A/.godot/imported" .godot/; cp iso_inventario/herramientas/sola-project.cfg project.godot; cp iso_inventario/herramientas/sola-presets.cfg export_presets.cfg
"${GODOT:-godot}" --headless --path . --import > ../import.log 2>&1; "${GODOT:-godot}" --headless --path . --export-release Web ../web/index.html > ../export.log 2>&1 || { tail -20 ../export.log; exit 1; }
cd ../web; mv index.pck datos.wasm
sed -i 's/"index.pck":[0-9]*/"datos.wasm":'"$(wc -c < datos.wasm)"'/; s/"executable":"index"/"executable":"index","mainPack":"datos.wasm"/' index.html
ls -la
