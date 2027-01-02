#!/bin/sh
# Los Caps. 3 y 4, solos, con su menú.   sh iso_edificio/herramientas/exportar_sola.sh carpeta     queda en carpeta/web
# Lleva de los otros capítulos solo lo que usa el sigilo: los scripts y los shaders del 5, y los zombies de iso_sigilo.
A="$(cd "$(dirname "$0")/../.." && pwd)"; mkdir -p "$1" && cd "$1" || exit 1
rm -rf proyecto web; mkdir -p proyecto/musica proyecto/.godot proyecto/iso_cap5/arte web; cd proyecto
cp -r "$A/iso_edificio" "$A/iso_sigilo" "$A/sonidos" "$A/fuentes" .; cp -r "$A/iso_cap5/scripts" "$A/iso_cap5/shaders" iso_cap5/; cp "$A"/iso_cap5/arte/letra* iso_cap5/arte/
for m in $(grep -rhoE 'res://musica/[a-z0-9-]+\.mp3' "$A/iso_edificio/scripts" | sed 's|.*/||' | sort -u); do cp "$A/musica/$m" "$A/musica/$m.import" musica/; done
for s in lluvia dron* mec-* casco-* caballo-* perro-* sierra-corta trompeta relincho murmullo martillo campana auto-motor; do rm -f sonidos/$s.ogg sonidos/$s.ogg.import; done
mkdir -p scripts; cp "$A"/scripts/dos_capas.gd* scripts/ # las piernas aparte de los brazos, las usan todos
cp -r "$A/iso_pintadas" .; rm -rf iso_pintadas/herramientas # las pintadas de las paredes: las carga el mundo.gd de cada calle
cp -r "$A/.godot/imported" .godot/; cp iso_edificio/herramientas/sola-project.cfg project.godot; cp iso_edificio/herramientas/sola-presets.cfg export_presets.cfg
"${GODOT:-godot}" --headless --path . --import > ../import.log 2>&1; "${GODOT:-godot}" --headless --path . --export-release Web ../web/index.html > ../export.log 2>&1 || { tail -20 ../export.log; exit 1; }
cd ../web; mv index.pck datos.wasm
sed -i 's/"index.pck":[0-9]*/"datos.wasm":'"$(wc -c < datos.wasm)"'/; s/"executable":"index"/"executable":"index","mainPack":"datos.wasm"/' index.html
