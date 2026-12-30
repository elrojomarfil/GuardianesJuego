<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# Piso 7 en vista isométrica (muestra)

**Hipótesis:** visto desde arriba, el piso 7 del Cap. 3 sigue dando miedo si solo se dibuja lo que Josefa alcanza a ver: lo que tapa una pared o una puerta cerrada queda negro, y lo demás depende de la linterna y de la luna.

**Estado:** se juega entero, del insomnio de Josefa a la escalera. Espera la opinión de Cris. El juego publicado no cambia.

## Cómo se corre
- `godot --path .` (Godot 4.8). La primera vez: `godot --headless --path . --import`.
- Web: `GODOT=godot sh herramientas/exportar_web.sh`, queda en `salida/web/` (el `.pck` sale como `datos.wasm`, porque los artifacts no sirven `.pck`).
- Modelos: `python3 herramientas/arte.py`, `piso.py`, `josefa.py`, `ramirez.py` (con `bpy`).
- Pruebas, juegan solas con teclas, mouse o dedos: `xvfb-run godot --path . --fixed-fps 60 -s herramientas/probar.gd -- todo carpeta`. Casos: `titulo pieza depto pasillo sietea pelea ramirez torpes dedos todo`. `dedos` va con `--resolution 1600x720`.

## Cómo está hecho
- `scripts/ajustes.gd`: todos los números. `historia.gd`: los pasos y los lugares que se tocan. `mundo.gd`: paredes, puertas, choques. `juego.gd`: cámara y dibujo.
- **La vista** (`shaders/alcance.gdshader`): una franja de 1024 direcciones con lo lejos que llega la mirada de Josefa; `ve()` en `luz.gdshaderinc` la consulta para el piso, los cuerpos y el aire. La franja mide 4 de alto porque con 1 la placa no la deja leer.
- **El dibujo va en capas:** el color en píxeles enteros, la luz aparte y suave (nunca pixelada), el aire a media resolución, y `final.gdshader` los une.
- `planta.png`: distancia a las paredes, alto de los muebles y distancia a todo.
- Las paredes que tapan se bajan solas (`Mundo._baja`).
- Diálogos: `datos/dialogos.json`, copiados del juego sin cambios. Sonidos y música, los del juego.

## Qué se encontró
- La pelea parada contra Ramírez no se podía ganar: cada golpe cortaba la recarga y había que empezarla de nuevo. Ahora sigue desde donde quedó.
- De cerca, el haz pasa por arriba de Ramírez y no se lo distinguía; los cuerpos se alumbran por la dirección de la linterna, no por la altura.
- Peso: 38 MB, 32 son del motor. Falta medir la fluidez en un teléfono real.
