# Piso 7 en Godot 4.8 (prueba)

Prueba aparte del juego publicado: el piso 7 del Cap. 3 (7 B, pasillo, 7 A y la pelea con Ramírez) hecho en Godot 4.8, con muebles modelados en Blender.
No cambia ni reemplaza nada de `index.html`.

- `datos/`, `arte/`, `sonidos/`, `musica/`: lo que usa Godot. Los números para ajustar están en `scripts/ajustes.gd` y `datos/ajustes.tres`.
- `modelos/piso7.blend`: los muebles, cada uno como un objeto aparte, para abrir en Blender.
- No incluye: golpes, arrastrarse, batería, vidas ni las piezas en primera persona.

## Rehacer todo desde el juego en JavaScript

1. En la raíz del repo: `python3 -m http.server 8123` y `node prototypes/godot-piso7/herramientas/exportar_desde_js.js`
2. `python3 herramientas/preparar_arte.py` (numpy, Pillow): sprites, letra, sonidos y la base de los modelos.
3. `python herramientas/modelar.py` (bpy, numpy, Pillow): muebles y luz calculada. `MUESTRAS=16` para probar rápido.
4. `godot --headless --path . --import` y `godot --headless --path . -s herramientas/armar_malla.gd`

## Probar y exportar

- `godot --headless --path . --fixed-fps 60 -s herramientas/jugar.gd` juega sola de punta a punta (`-- morir` prueba la derrota).
- `godot --path . -s herramientas/probar.gd -- carpeta` saca fotos. Con `--rendering-method forward_plus` usa los gráficos completos.
- `GODOT=godot sh herramientas/exportar_web.sh` y `node herramientas/web.js carpeta`.
- Para publicar: copiar `salida/web/` a `godot/`, en la raíz del repo.
