#!/bin/sh
# La llegada a la nave, sola, con su menú.   sh iso_nave/herramientas/exportar_sola.sh carpeta     queda en carpeta/web
# Lleva del Cap. 5 solo lo que usa: los scripts, las personas, los poseídos y los autos.
A="$(cd "$(dirname "$0")/../.." && pwd)"; mkdir -p "$1" && cd "$1" || exit 1
rm -rf proyecto web; mkdir -p proyecto/musica proyecto/.godot proyecto/iso_cap5/modelos proyecto/iso_cap5/arte web; cd proyecto
cp -r "$A/iso_nave" "$A/iso_sigilo" "$A/sonidos" "$A/fuentes" .; cp -r "$A/iso_cap5/scripts" "$A/iso_cap5/shaders" iso_cap5/; cp "$A"/iso_cap5/arte/letra* "$A"/iso_cap5/arte/foto-espe* iso_cap5/arte/
for m in poseido mujer gordo viejita auto-clasico auto-doce auto-furgon auto-fitito auto-corola; do cp "$A/iso_cap5/modelos/$m.glb" "$A/iso_cap5/modelos/$m.glb.import" iso_cap5/modelos/; done
for m in $(grep -rhoE 'res://musica/[a-z0-9-]+\.(mp3|ogg)' "$A/iso_nave/scripts" | sed 's|.*/||' | sort -u); do cp "$A/musica/$m" "$A/musica/$m.import" musica/; done
mkdir -p scripts; cp "$A"/scripts/dos_capas.gd* scripts/ # las piernas aparte de los brazos, las usan todos
cp -r "$A/iso_pintadas" .; rm -rf iso_pintadas/herramientas # las pintadas de las paredes: las carga el mundo.gd de cada calle
cp -r "$A/.godot/imported" .godot/; cp iso_nave/herramientas/sola-project.cfg project.godot; cp iso_nave/herramientas/sola-presets.cfg export_presets.cfg
"${GODOT:-godot}" --headless --path . --import > ../import.log 2>&1; "${GODOT:-godot}" --headless --path . --export-release Web ../web/index.html > ../export.log 2>&1 || { tail -20 ../export.log; exit 1; }
cd ../web; mv index.pck datos.wasm
sed -i 's/"index.pck":[0-9]*/"datos.wasm":'"$(wc -c < datos.wasm)"'/; s/"executable":"index"/"executable":"index","mainPack":"datos.wasm"/' index.html
