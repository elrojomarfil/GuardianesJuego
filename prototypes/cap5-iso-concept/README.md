# PROTOTYPE - NOT FOR PRODUCTION: el Cap. 5 en vista isométrica

**Pregunta:** ¿el juego entero gana si se juega desde arriba, en diagonal? Esta muestra es el Cap. 5, de la Plazoleta Pellegrini al Hospital Central. Cris la aprobó el 2026-12-30 para decidir con esto (y con un piso del edificio de Josefa) si se rehace todo así.

**Estado:** muestra. El Cap. 5 publicado (`src/godot-piso7/`) no cambia y nada del juego usa esta carpeta. Sale de la muestra de Tunuyán (`prototypes/tunuyan-iso-concept/`, después `src/godot-piso7/iso/`).

## Qué tiene

La camioneta chocada, la plazoleta con la pérgola, San Juan, las dos cuadras de Alem hasta Salta, el perro acorralado (se le pone nombre y va con Tomero), la esquina de Salta donde los voluntarios se quedan peleando, la reja, el portero y la entrada. Se entra al almacén de suelas; el kiosco, el diario y lo que desentierra el perro son opcionales. Los diálogos son los del capítulo, copiados a `datos/dialogos.json` sin cambios.

**De verdad:** el trazado y las medidas de las calles, los lugares ya decididos por Cris y el Hospital Central: el lugar y el ancho salen del contorno del mapa (la entrada está en x 294, no en los consultorios de x 208), y las formas, de sus cinco fotos (cuerpo del medio con cuatro aletas, torres curvas, alas, alero con las letras, rampa, escalera, helipuerto, fuente); los altos, los senderos y los árboles son aproximados. **Inventado:** casi todos los demás frentes. **Propuesta, sin confirmar:** que lleve la escopeta y el FAL y se cambie tocando el dibujo del arma, que los voluntarios no mueran, dónde aparecen los zombies, las balas y la vista de lejos del hospital.

## Cómo se corre

- `godot --path .` (Godot 4.8). Web: `sh herramientas/exportar_web.sh`, queda en `salida/web`.
- Teclado: WASD, SHIFT corre, sostener X apunta y al soltar tira, Z se arrepiente; clic derecho apunta, clic tira o golpea, ESPACIO empuja, E acción, C agacharse, R cambia de arma, V o la rueda acercan la cámara, M silencio. Teléfono: sostener TIRAR, la palanca izquierda lleva la mira, al soltar dispara; tocar el arma la cambia; la lupa acerca la cámara.
- Pruebas: `xvfb-run -a godot --path . --audio-driver Dummy --fixed-fps 60 --resolution 1280x720 -s herramientas/probar.gd -- final /tmp/f` (también `recorrido`, `torpes`, `suelas`, `hospital`, `dedos`, `muere`, `entrada`, `jardin`, `signos`, `corrido`, `musica`). Juegan con teclas, mouse o dedos.
- Fotos de la calle sin juego: `herramientas/mirar.gd`.

## Cómo se rehace

Python con bpy, numpy, scipy, shapely, scikit-image y Pillow, desde `herramientas/`: `arte.py` (texturas; `arte.py hospital` rehace solo las del hospital), `autos.py`, `camioneta.py`, `gente.py`, `vecinos.py`, `gente5.py` (voluntarios, soldado, portero y Tomero con el FAL), `perro.py` y `ciudad.py` (calle, frentes, plazoleta, hospital, choques y luces; `MUESTRAS=48` hornea mejor la sombra de los rincones). Los números de juego están en `scripts/ajustes.gd`; la historia, en `scripts/historia.gd`.

Datos de las calles: © colaboradores de OpenStreetMap, Microsoft y Google, por Overture Maps (ODbL).

## Los signos

Iguales a los de Tunuyán: "?" si oyó algo (estado `duda`: va adonde sonó, mira y se calma) y "!" cuando ve a Tomero o a alguno de los que van con él. Los que aparecen ya persiguiéndolo (`viene()`) no llevan. Con la lupa, la flecha del borde lleva el mismo signo. `signo()` en `scripts/poseido.gd`, `_signos()` en `scripts/hud.gd`.

## Hallazgos

- Se juega entera, con mouse y teclado simulados. La versión web abre y empieza en Chromium, en tamaño de computadora y de teléfono.
- Falta medir la fluidez en un teléfono real.
