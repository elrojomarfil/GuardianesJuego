#!/bin/sh
# El sueño de Josefa, solo, con su menú.   sh iso_sueno/herramientas/exportar_sola.sh carpeta     queda en carpeta/web
# Lleva del Cap. 1 el valle y la casa, del Cap. 6 los controles y las letras, y del edificio las capas de los muros.
A="$(cd "$(dirname "$0")/../.." && pwd)"; mkdir -p "$1" && cd "$1" || exit 1
rm -rf proyecto web; mkdir -p proyecto/musica proyecto/.godot proyecto/iso_cap6/arte proyecto/iso_edificio/arte web; cd proyecto
cp -r "$A/iso_sueno" "$A/iso_valle" "$A/sonidos" "$A/fuentes" .; cp -r "$A/iso_cap6/scripts" "$A/iso_cap6/shaders" iso_cap6/; cp "$A"/iso_cap6/arte/letra* iso_cap6/arte/; cp "$A"/iso_edificio/arte/capas* iso_edificio/arte/
cp -r "$A/iso_sigilo" .; mkdir -p iso_cap5/arte; cp -r "$A/iso_cap5/scripts" "$A/iso_cap5/shaders" iso_cap5/; cp "$A"/iso_cap5/arte/letra* iso_cap5/arte/ # los scripts de iso_valle usan los del sigilo
rm -rf iso_valle/datos/vuelo iso_valle/herramientas iso_valle/modelos/avioneta* iso_valle/modelos/estadio* iso_valle/juego.tscn
for m in basilica horda; do cp "$A/musica/$m.mp3" "$A/musica/$m.mp3.import" musica/; done
mkdir -p scripts; cp "$A"/scripts/dos_capas.gd* scripts/ # las piernas aparte de los brazos, las usan todos
cp -r "$A/iso_pintadas" .; rm -rf iso_pintadas/herramientas # las pintadas de las paredes: las carga el mundo.gd de cada calle
cp -r "$A/.godot/imported" .godot/; cp iso_sueno/herramientas/sola-project.cfg project.godot; cp iso_sueno/herramientas/sola-presets.cfg export_presets.cfg
"${GODOT:-godot}" --headless --path . --import > ../import.log 2>&1; "${GODOT:-godot}" --headless --path . --export-release Web ../web/index.html > ../export.log 2>&1 || { tail -20 ../export.log; exit 1; }
cd ../web; mv index.pck datos.wasm
sed -i 's/"index.pck":[0-9]*/"datos.wasm":'"$(wc -c < datos.wasm)"'/; s/"executable":"index"/"executable":"index","mainPack":"datos.wasm"/' index.html
