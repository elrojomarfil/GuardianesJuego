#!/bin/sh
# La batalla adentro de la nave, sola, con su menú.   sh iso_nodriza/herramientas/exportar_sola.sh carpeta     queda en carpeta/web
# Lleva de los otros capítulos solo lo que usa: los scripts del 5 y las personas del 5, el 6 y la nieve.
A="$(cd "$(dirname "$0")/../.." && pwd)"; mkdir -p "$1" && cd "$1" || exit 1
rm -rf proyecto web; mkdir -p proyecto/musica proyecto/.godot proyecto/iso_cap5/modelos proyecto/iso_cap5/arte proyecto/iso_cap6/modelos proyecto/iso_nave/modelos web; cd proyecto
cp -r "$A/iso_nodriza" "$A/iso_sigilo" "$A/sonidos" "$A/fuentes" .; cp -r "$A/iso_cap5/scripts" "$A/iso_cap5/shaders" iso_cap5/; cp "$A"/iso_cap5/arte/letra* "$A"/iso_cap5/arte/foto-espe* iso_cap5/arte/
lleva() { c=$1; shift; for m in "$@"; do cp "$A/$c/modelos/$m.glb" "$A/$c/modelos/$m.glb.import" "$c/modelos/" || exit 1; done; }
lleva iso_cap5 poseido mujer gordo viejita vecina senior medica enfermera vecino seniora
lleva iso_cap6 viejo oficinista joven senora obrero muchacho
lleva iso_nave tomero soldado voluntaria pibe
for m in miedo ente noche ramirez horda; do cp "$A/musica/$m.mp3" "$A/musica/$m.mp3.import" musica/; done
mkdir -p scripts; cp "$A"/scripts/dos_capas.gd* scripts/ # las piernas aparte de los brazos, las usan todos
cp -r "$A/iso_pintadas" .; rm -rf iso_pintadas/herramientas # las pintadas de las paredes: las carga el mundo.gd de cada calle
cp -r "$A/.godot/imported" .godot/; cp iso_nodriza/herramientas/sola-project.cfg project.godot; cp iso_nodriza/herramientas/sola-presets.cfg export_presets.cfg
"${GODOT:-godot}" --headless --path . --import > ../import.log 2>&1; "${GODOT:-godot}" --headless --path . --export-release Web ../web/index.html > ../export.log 2>&1 || { tail -20 ../export.log; exit 1; }
cd ../web; mv index.pck datos.wasm
sed -i 's/"index.pck":[0-9]*/"datos.wasm":'"$(wc -c < datos.wasm)"'/; s/"executable":"index"/"executable":"index","mainPack":"datos.wasm"/' index.html
