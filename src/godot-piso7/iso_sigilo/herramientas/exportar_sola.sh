#!/bin/sh
# La muestra de sigilo sola, con su menú, sin el resto del juego.
#   GODOT=/ruta/a/godot sh iso_sigilo/herramientas/exportar_sola.sh carpeta     queda en carpeta/web
#   Con cap5 al final, el Cap. 5 entero en vez de la muestra.
CUAL="${2:-muestra}"
A="$(cd "$(dirname "$0")/../.." && pwd)"; mkdir -p "$1" && cd "$1" || exit 1
rm -rf proyecto web; mkdir -p proyecto/musica proyecto/scripts proyecto/.godot web; cd proyecto
cp -r "$A/iso_sigilo" "$A/iso_cap5" "$A/sonidos" "$A/fuentes" .; for m in $([ $CUAL = cap5 ] && echo miedo horda gambarte hospital || echo miedo horda); do cp "$A/musica/$m.mp3" "$A/musica/$m.mp3.import" musica/; done
mkdir -p scripts; cp "$A"/scripts/dos_capas.gd* scripts/ # las piernas aparte de los brazos, las usan todos
cp -r "$A/iso_pintadas" .; rm -rf iso_pintadas/herramientas # las pintadas de las paredes: las carga el mundo.gd de cada calle
cp -r "$A/.godot/imported" .godot/; cp iso_sigilo/herramientas/sola-project.cfg project.godot; cp iso_sigilo/herramientas/sola-presets.cfg export_presets.cfg
mkdir -p datos; cp "$A/datos/dialogos-tunuyan.json" datos/; rm -rf iso_cap5/herramientas
if [ $CUAL = cap5 ]; then sed -i 's#iso_sigilo/juego.tscn#iso_cap5/juego.tscn#' project.godot; else # y afuera los modelos y dibujos que esta calle no usa
for m in jefe hospital garibaldi gambarte costanera cuadrupedo camioneta-sana gordo mujer viejita poseido chofer voluntaria pibe soldado portero clara medica medico enfermera farmaceutica guardia senior seniora vecino vecina estorbo-bondi estorbo-caja estorbo-contenedor estorbo-gomas estorbo-tronco estorbo-valla suelta_medio suelta_mujer suelta_parado; do rm -f "iso_cap5/modelos/$m.glb" "iso_cap5/modelos/$m.glb.import"; done
rm -f iso_cap5/arte/*-garibaldi.png* iso_cap5/arte/*-gambarte.png* iso_cap5/arte/*-costanera.png*; fi
printf 'class_name Hud\nconst BLOQUE := preload("res://fuentes/anton.woff2")\n' > scripts/hud.gd # lo único del juego que usa: la letra del título
"${GODOT:-godot}" --headless --path . --import > /dev/null 2>&1; "${GODOT:-godot}" --headless --path . --export-release Web ../web/index.html || exit 1
cd ../web; mv index.pck datos.wasm
sed -i 's/"index.pck":[0-9]*/"datos.wasm":'"$(wc -c < datos.wasm)"'/; s/"executable":"index"/"executable":"index","mainPack":"datos.wasm"/' index.html
# Más de 30 MB por archivo no entran en la página privada: va en dos mitades y la página las junta al bajarlas.
if [ "$(wc -c < datos.wasm)" -gt 31000000 ]; then
split -b 20000000 -d -a 1 datos.wasm datos- && rm datos.wasm && for p in datos-?; do mv $p $p.wasm; done
python3 - <<'PY'
import glob
partes = sorted(glob.glob("datos-?.wasm")); h = open("index.html").read()
junta = """<script>{ const baja = self.fetch.bind(self), partes = %r;
self.fetch = (que, ...a) => !String(que.url || que).endsWith("datos.wasm") ? baja(que, ...a) : (async () => {
	const todas = await Promise.all(partes.map(p => baja(p))); const mala = todas.find(r => !r.ok); if (mala) return mala;
	return new Response(new ReadableStream({ async start(c) { for (const r of todas) { const l = r.body.getReader(); for (;;) { const { done, value } = await l.read(); if (done) break; c.enqueue(value); } } c.close(); } }));
})(); }</script>
""" % partes
i = h.index("<script src=\"index.js\""); open("index.html", "w").write(h[:i] + junta + h[i:])
PY
fi
[ $CUAL = cap5 ] && sed -i "s#<title>[^<]*</title>#<title>TEOREMA · Capítulo 5</title>#; s#name='claude:search' content='[^']*'#name='claude:search' content='El Capítulo 5 del juego solo, en vista isométrica y pixel art: una calle de noche con zombies, sigilo y cuatro voluntarios que acompañan armados. Se juega con teclado y mouse, joystick o los dedos. Hecho en Blender y Godot.'#" index.html
exit 0
