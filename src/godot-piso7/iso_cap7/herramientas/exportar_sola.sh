#!/bin/sh
# La muestra del Cap. 7, sola, con su menú.   sh iso_cap7/herramientas/exportar_sola.sh carpeta     queda en carpeta/web
# Lleva lo que usa de los Caps. 5 y 6: los motores, sus calles, la basílica y las personas.
A="$(cd "$(dirname "$0")/../.." && pwd)"; mkdir -p "$1" && cd "$1" || exit 1
rm -rf proyecto web; mkdir -p proyecto/musica proyecto/datos proyecto/.godot web; cd proyecto
cp -r "$A/iso_cap7" "$A/iso_cap6" "$A/iso_cap5" "$A/iso_sigilo" "$A/sonidos" "$A/fuentes" .; cp "$A/datos/dialogos-tunuyan.json" datos/
for m in basilica encuentro horda miedo noche; do cp "$A/musica/$m.mp3" "$A/musica/$m.mp3.import" musica/; done
for m in $(cat iso_cap7/herramientas/no-lleva.txt); do rm -f "$m" "$m.import"; done
mkdir -p scripts; cp "$A"/scripts/dos_capas.gd* scripts/ # las piernas aparte de los brazos, las usan todos
cp -r "$A/iso_pintadas" .; rm -rf iso_pintadas/herramientas # las pintadas de las paredes: las carga el mundo.gd de cada calle
cp -r "$A/.godot/imported" .godot/; cp iso_cap7/herramientas/sola-project.cfg project.godot; cp iso_cap7/herramientas/sola-presets.cfg export_presets.cfg
"${GODOT:-godot}" --headless --path . --import > ../import.log 2>&1; "${GODOT:-godot}" --headless --path . --export-release Web ../web/index.html > ../export.log 2>&1 || { tail -20 ../export.log; exit 1; }
cd ../web; mv index.pck datos.wasm
sed -i 's/"index.pck":[0-9]*/"datos.wasm":'"$(wc -c < datos.wasm)"'/; s/"executable":"index"/"executable":"index","mainPack":"datos.wasm"/' index.html
# Donde se publica entran archivos de hasta 32 MB: los datos van en dos y la página los junta al bajarlos.
split -b 24m -d -a 1 --additional-suffix=.wasm datos.wasm datos- && rm datos.wasm
sed -i "s#<head>#<head><script>(function(){var f=window.fetch;window.fetch=function(u,o){if(String(u.url||u).indexOf('datos.wasm')<0)return f.apply(this,arguments);return Promise.all(['datos-0.wasm','datos-1.wasm'].map(function(n){return f(n)})).then(function(l){l.forEach(function(r){if(!r.ok)throw new Error('datos '+r.status)});var i=0,q=l.map(function(r){return r.body.getReader()});return new Response(new ReadableStream({pull:function(c){return q[i].read().then(function(x){if(!x.done)return c.enqueue(x.value);if(++i<2)return this.pull(c);c.close()}.bind(this))}}),{status:200})})}})()</script>#" index.html
