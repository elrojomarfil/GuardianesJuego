#!/bin/sh
# El Cap. 8, solo, con su menú.   sh iso_cap8/herramientas/exportar_sola.sh carpeta     queda en carpeta/web
# Lleva del Cap. 5 solo lo que usa: los scripts, las texturas, dos calles (Garibaldi y la cancha del Gambarte), las personas, los poseídos y los autos.
A="$(cd "$(dirname "$0")/../.." && pwd)"; mkdir -p "$1" && cd "$1" || exit 1
rm -rf proyecto web; mkdir -p proyecto/musica proyecto/.godot proyecto/iso_cap5/modelos proyecto/iso_cap5/datos web; cd proyecto
cp -r "$A/iso_cap8" "$A/iso_sigilo" "$A/sonidos" "$A/fuentes" .; cp -r "$A/iso_cap5/scripts" "$A/iso_cap5/shaders" "$A/iso_cap5/arte" iso_cap5/; rm -f iso_cap5/arte/hos* iso_cap5/arte/*-costanera*
for m in garibaldi gambarte; do cp "$A/iso_cap5/datos/mapa-$m.json" "$A/iso_cap5/datos/piso-$m.bin" iso_cap5/datos/; done
for m in garibaldi gambarte tomero perro clara chofer voluntaria pibe soldado portero vecino vecina senior seniora enfermera medico poseido mujer gordo viejita $(cd "$A/iso_cap5/modelos" && ls auto-*.glb | sed 's/.glb//'); do cp "$A/iso_cap5/modelos/$m.glb" "$A/iso_cap5/modelos/$m.glb.import" iso_cap5/modelos/; done
for m in miedo noche tunuyan encuentro gambarte; do cp "$A/musica/$m.mp3" "$A/musica/$m.mp3.import" musica/; done
mkdir -p scripts; cp "$A"/scripts/dos_capas.gd* scripts/ # las piernas aparte de los brazos, las usan todos
cp -r "$A/iso_pintadas" .; rm -rf iso_pintadas/herramientas # las pintadas de las paredes: las carga el mundo.gd de cada calle
cp -r "$A/.godot/imported" .godot/; cp iso_cap8/herramientas/sola-project.cfg project.godot; cp iso_cap8/herramientas/sola-presets.cfg export_presets.cfg
"${GODOT:-godot}" --headless --path . --import > ../import.log 2>&1; "${GODOT:-godot}" --headless --path . --export-release Web ../web/index.html > ../export.log 2>&1 || { tail -20 ../export.log; exit 1; }
cd ../web; mv index.pck datos.wasm
sed -i 's/"index.pck":[0-9]*/"datos.wasm":'"$(wc -c < datos.wasm)"'/; s/"executable":"index"/"executable":"index","mainPack":"datos.wasm"/' index.html
ls -la
