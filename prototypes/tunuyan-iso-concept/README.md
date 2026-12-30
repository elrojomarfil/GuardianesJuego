# PROTOTYPE - NOT FOR PRODUCTION: Tunuyán en vista isométrica

**Pregunta:** ¿la misión de Tunuyán gana si se juega desde arriba, en diagonal (referencia: Unfallen), con el mismo camino de trabajo Blender + Godot, sin perder el pixel art, la luz con volumen ni el control del caballo?

**Estado:** el nivel entero, en prueba (Cris aprobó hacerlo el 2026-12-30, después de jugar la muestra). El Tunuyán publicado (`src/godot-piso7/`) no cambia. Nada del juego usa esta carpeta.

## Qué tiene

La misión completa, en un campo de 192 x 192 metros: aterriza la avioneta, el molino y Manso, la Difunta Correa, la manada, el puesto con el puestero en el techo, el almacén, la plaza, la tropilla, la casa con la familia, la tarde (tablas, leña, agua y comida), la cena, la noche, la mañana y el despegue. Los diálogos son los del juego (`datos/dialogos.json`, copiados de `dialogos-tunuyan.json`). El menú deja empezar en la tarde, en la noche o en la mañana. Propuesta nuestra, sin confirmar: volver a caballo hasta la avioneta con el bidón, y los pájaros.

## Cómo se corre

- `godot --path .` (Godot 4.8). Para la web: `sh herramientas/exportar_web.sh`, queda en `salida/web`.
- Teclado: WASD, SHIFT corre o galopa, CTRL al paso, sostener X apunta (WASD lleva la mira) y al soltar tira, Z se arrepiente; con el mouse, clic derecho apunta, clic tira o golpea, ESPACIO empuja o salta, E acción, C agacharse, F silbar, Q montar o bajar, M silencio. En el teléfono: sostener TIRAR, la palanca izquierda lleva la mira, al soltar dispara; correr el dedo afuera del botón no tira; un toque corto tira apurado. Joystick: lo mismo con el gatillo derecho.
- Pruebas: `xvfb-run -a godot --path . --audio-driver Dummy --fixed-fps 60 -s herramientas/probar.gd -- viaje` (también `aterriza`, `campo`, `casa`, `tarde`, `noche`, `vuelta`, `pelea`, `galope`, `dedos`, `pasto`). Juegan con teclas y mouse, y dicen BIEN o cuántas fallas.
- Fotos: `herramientas/foto.gd`. El viento, filmado: `herramientas/viento.gd`.

## Cómo se rehace

Python con bpy, numpy, scipy y Pillow, desde `herramientas/`: `arte.py` (texturas), `gente.py`, `vecinos.py` (la familia y el puestero) y `caballo.py` (personajes; usan los moldes de `src/godot-piso7/herramientas/`), `campo.py` (terreno, casa y choques; con `MUESTRAS=48` hornea mejor la sombra de los rincones; `campo.py chata` para la camioneta) y `sol.py` (dónde da el sol, para el aire).

## Cómo funciona

- Cámara ortográfica a 45° y 48° hacia abajo, 26 píxeles por metro. Se dibuja chico y se agranda por un número entero; la cámara avanza de a píxeles y el resto se corrige al final.
- La luz (rayos, bruma, resplandor, bordes fuera de foco) va aparte, a la resolución de la pantalla: nunca se pixela. `shaders/final.gdshader`.
- El pasto son carteles de cara a la cámara que se abren cuando pasa alguien y quedan aplastados un rato. El viento es una sola cuenta (`shaders/viento.gdshaderinc`, copiada en `Mundo.racha()`) que leen el pasto, el suelo, los árboles y las briznas que vuelan. La historia, por fases, está en `scripts/historia.gd`. No se usó Terrain3D: el terreno sale de Blender.
- Los números están en `scripts/ajustes.gd`.

## Hallazgos

- Se juega entera en el navegador, con mouse y con dedos (probado en Chromium). Paquete de 16 MB más el motor.
- Falta medir la fluidez en un teléfono real.
