# PROTOTYPE - NOT FOR PRODUCTION: Tunuyán en vista isométrica

**Pregunta:** ¿la misión de Tunuyán gana si se juega desde arriba, en diagonal (referencia: Unfallen), con el mismo camino de trabajo Blender + Godot, sin perder el pixel art, la luz con volumen ni el control del caballo?

**Estado:** muestra jugable, en prueba. El Tunuyán publicado (`src/godot-piso7/`) no cambia. Nada del juego usa esta carpeta.

## Qué tiene

Un campo de 128 x 128 metros: el molino y Manso, la Difunta Correa, el puente de la acequia, la manada, y la casa con su patio, el galpón y seis poseídos. Termina al entrar a la casa ya limpia; después se puede seguir recorriendo. No está la familia ni el final. Los diálogos son los del juego (`datos/dialogos.json`, copiados de `dialogos-tunuyan.json`).

## Cómo se corre

- `godot --path .` (Godot 4.8). Para la web: `sh herramientas/exportar_web.sh`, queda en `salida/web`.
- Teclado: WASD, SHIFT corre o galopa, CTRL al paso, clic derecho apunta, clic tira o golpea, ESPACIO empuja o salta, E acción, C agacharse, F silbar, Q montar o bajar, M silencio. También joystick y pantalla táctil.
- Pruebas: `xvfb-run -a godot --path . --audio-driver Dummy --fixed-fps 60 -s herramientas/probar.gd -- viaje` (también `casa`, `pelea`, `galope`). Juegan con teclas y mouse, y dicen BIEN o cuántas fallas.
- Fotos: `herramientas/foto.gd`.

## Cómo se rehace

Python con bpy, numpy, scipy y Pillow, desde `herramientas/`: `arte.py` (texturas), `gente.py` y `caballo.py` (personajes; usan los moldes de `src/godot-piso7/herramientas/`), `campo.py` (terreno, casa y choques; con `MUESTRAS=48` hornea mejor la sombra de los rincones; `campo.py chata` para la camioneta) y `sol.py` (dónde da el sol, para el aire).

## Cómo funciona

- Cámara ortográfica a 45° y 40° hacia abajo, 26 píxeles por metro. Se dibuja chico y se agranda por un número entero; la cámara avanza de a píxeles y el resto se corrige al final.
- La luz (rayos, bruma, resplandor, bordes fuera de foco) va aparte, a la resolución de la pantalla: nunca se pixela. `shaders/final.gdshader`.
- El pasto son carteles de cara a la cámara que se abren cuando pasa alguien. No se usó Terrain3D: el terreno sale de Blender.
- Los números están en `scripts/ajustes.gd`.

## Hallazgos

- Se juega entera en el navegador, con mouse y con dedos (probado en Chromium). Paquete de 7,6 MB más el motor.
- Falta medir la fluidez en un teléfono real.
