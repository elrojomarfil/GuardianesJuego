# PROTOTYPE - NOT FOR PRODUCTION: el Cap. 6 en vista isométrica

**Pregunta:** ¿cómo queda "Mateo 27:52-53" jugado desde arriba, en diagonal? Cris confirmó todo el juego en esta vista el 2026-12-30, con un límite: "La escena del mecatronico no la rehagas solo hasta la salida de la iglesia". Por eso termina en la vereda de Necochea; el Cap. 7 queda como está publicado.

**Estado:** muestra, esperando que Cris la juegue. El Cap. 6 publicado (`src/godot-piso7/`) no cambia y nada del juego usa esta carpeta. Sale de la muestra del Cap. 5 (`prototypes/cap5-iso-concept`) y del interior del piso 7 (`prototypes/piso7-iso-concept`), en las ramas de esos hilos.

## Qué tiene

Tres lugares (`PARTES` en `scripts/juego.gd`), cada uno con su historia:

| Lugar | Historia | Mundo |
|---|---|---|
| Puerta del edificio Gómez, Garibaldi | `historia_salida.gd` | `herramientas/garibaldi.py` |
| Av. España hasta la basílica, y la salida al amanecer | `historia_espana.gd` | `herramientas/avenida.py`, frentes de `frentes.py` |
| La basílica por dentro: nave, sacristía, galería, patio de la campana | `historia_basilica.gd` | `herramientas/iglesia.py`, `scripts/adentro.gd` |

Los diálogos son los del capítulo, copiados a `datos/dialogos.json` sin cambios.

**De verdad:** el trazado y las distancias de las calles; la avenida se camina a su largo real, unos 270 m. Los frentes de Av. España y de la basílica son los modelos ya trabajados en el juego.
**Inventado o aproximado:** nombres de los carteles, árboles, y el plano del interior, adaptado de la vista de costado.
**Propuesta, sin confirmar:** corte con fundido entre el Gómez y España; Espe camina atrás y tiene cuatro corazones; la barreta voltea; el tiro firme saca el doble y el .38 una vez y media; se empieza con 15+9 balas y 6+6 del .38; la rubia se da por salvada (+14 balas); nueve zombies atrás en vez de los 22 dibujados; los del patio llegan por la galería.

## Cómo se corre

- `godot --path .` (Godot 4.8). Web: `sh herramientas/exportar_web.sh`, queda en `salida/web`.
- Teclado: WASD, SHIFT corre, clic derecho apunta, clic tira o golpea, ESPACIO empuja, E acción, R recarga, TAB cambia de arma, C se cura, V o la rueda acercan la cámara. Teléfono: sostener TIRAR y llevar la mira con la palanca izquierda; al soltar dispara.
- El menú empieza en nueve puntos (`DESDE` en `scripts/juego.gd`).
- Prueba: `xvfb-run -a godot --path . --audio-driver Dummy --fixed-fps 60 --resolution 1280x720 -s herramientas/probar.gd -- todo /tmp/f`. Casos: `todo` (el capítulo entero), `salida`, `espana`, `tarde`, `puerta`, `horda`, `campana`, `salir`, `muerte`.
- Fotos: `herramientas/ver.gd` y `mirar.gd`.

## Cómo se rehace

Python con bpy, numpy, scipy, shapely, scikit-image y Pillow, desde `herramientas/`. `josefa.py`, `gente6.py`, `gente5.py` y `vecinos.py` hacen los personajes. `MUESTRAS=16` hornea la sombra de los rincones. Los números de juego están en `scripts/ajustes.gd`.

**Ojo:** no correr `basilica()` de `src/godot-piso7/herramientas/modelar_cap6.py` para sacar piezas: reescribe dos archivos publicados.

Los bancos que se mueven tapan el paso de los que buscan camino: `Adentro.bloquea(nombre, rect)`.

Datos de las calles: © colaboradores de OpenStreetMap, Microsoft y Google, por Overture Maps (ODbL).

## Hallazgos

- El robot juega el capítulo entero y llega a Necochea; al morir se retoma cerca.
- La versión web abre en Chromium en tamaño de teléfono; la palanca, TIRAR y el menú andan con el dedo.
- Falta medir la fluidez en un teléfono real.
