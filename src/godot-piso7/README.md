# Piso 7 en Godot 4.8

El piso 7 del Cap. 3 entero: la pieza de Josefa con el apagón, el 7 B, el pasillo, el 7 A, la pieza de Ramírez y la pelea.
Hecho en Godot 4.8, con muebles y piezas modelados en Blender. Es el que se juega en `index.html`, a través de `piso7-godot.js` (en la raíz) y `scripts/puente.gd`.
Los diálogos no se escriben acá: salen de `LINES` en `index.html` con el exportador (paso 1), así que la historia es la misma.

- `datos/`, `arte/`, `sonidos/`, `musica/`: lo que usa Godot. Los números para ajustar están en `scripts/ajustes.gd` y `datos/ajustes.tres`.
- La pelea con Ramírez tiene dibujos propios, que solo están acá: `arte/pelea.px.js` y `arte/pelea-mutado.px.js` (en la raíz) se arman con `tools/arte/pelea.sh`,
  se sombrean con `python3 tools/arte/sprites25.py pelea pelea-mutado` y `preparar_arte.py` los suma a las hojas. Lo que se ajusta de la pelea está en los grupos Pelea y Ramírez de `scripts/ajustes.gd`.
- Los agarres sirven para cualquier enemigo: `scripts/agarre.gd` lleva el forcejeo y cada enemigo tiene su ficha en `agarres` (`ajustes.gd`). Para sumar otro hacen falta la ficha, los dibujos de los dos y que el enemigo avise que la agarró (en Ramírez, la señal `agarra_a_josefa`).
- `modelos/piso7.blend`: los muebles, cada uno como un objeto aparte, para abrir en Blender.
- `modelos/piezas.blend`: las dos piezas en primera persona.
- `scripts/partida.gd`: lo que Josefa lleva y lo que ya pasó. Es lo que va y vuelve del resto del juego.

## Rehacer todo desde el juego en JavaScript

1. En la raíz del repo: `python3 -m http.server 8123` y `node src/godot-piso7/herramientas/exportar_desde_js.js`
2. `python3 herramientas/preparar_arte.py` (numpy, Pillow): sprites, letra, y la base de los modelos.
   Los sonidos salen de `node herramientas/grabar_sonidos.js` (Playwright, ffmpeg y el repo servido en el puerto 8123): los toca `index.html` con su volumen, reverberación y eco, y los graba. `probar_sonidos.js` los mide en la versión web.
3. `python herramientas/modelar.py` (bpy, numpy, Pillow): muebles y luz calculada. `MUESTRAS=16` para probar rápido.
4. `python herramientas/modelar_piezas.py`: las piezas en primera persona. Con `MUESTRAS=64` para la luz final.
5. `godot --headless --path . --import` y `godot --headless --path . -s herramientas/armar_malla.gd`

## Probar y exportar

- `godot --headless --path . --fixed-fps 60 -s herramientas/jugar.gd` juega sola de punta a punta (`-- morir` prueba perder las vidas `-- punos` pelear sin pistola, `-- empuje` y `-- empujepunos` ganar empujándolo y retrocediendo, y `-- solo` no rematarlo).
- `godot --path . -s herramientas/probar.gd -- carpeta` saca fotos. `-- carpeta empuja` (o `frente`, `techo`, `remate`) saca el empujón, los dos agarres o el remate cuadro por cuadro. Con `--rendering-method forward_plus` usa los gráficos completos.
- `GODOT=godot sh herramientas/exportar_web.sh` y `node herramientas/web.js carpeta`.
- `node src/godot-piso7/herramientas/probar_puente.js carpeta`, desde la raíz: la ida y vuelta con `index.html`.
- `node src/godot-piso7/herramientas/probar_entrada.js carpeta`, igual: que arranque donde tiene que arrancar, cargue antes o después de que el juego lo pida.
- Para publicar: copiar `salida/web/` a `godot/`, en la raíz del repo.
