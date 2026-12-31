# El inventario de Josefa y el Tomero

Pedido de Cris (31/12/2026): una cuadrícula para acomodar lo que lleva cada uno, y que al agarrar algo aparezca en primer plano, girando en 3D, al lado. "Onda Resident Evil". Está en todos los capítulos menos el 10 (el sueño). Los capítulos no se tocan: `scripts/juego.gd` del juego (`CON_INVENTARIO`) abre, en lugar de cada uno, un guion de acá que **hereda** del suyo.

- `scripts/josefa.gd` (3 y 4) y `scripts/tomero.gd` (1 y 2): contestan ellos mismos lo que pregunta el inventario.
- `scripts/cap5.gd` a `cap9.gd`, `cap11.gd` y `tunuyan.gd`: unas pocas líneas cada uno. Contesta un `InvLleva` (`scripts/lleva*.gd`): qué tiene, cuándo se puede abrir, qué se usa. El 7 abre `cap7j.gd` y `cap7t.gd`; en el 11 cada uno tiene el suyo, y Josefa arranca sin nada.
- De un capítulo al otro: `lleva()` suma `mochilas` ("tomero 5": cómo la tenía), que queda en la historia guardada. Cada capítulo toma la del último de antes. Las cosas de `InvEnlace.SUYAS` siguen con el personaje aunque el capítulo no las use (`propias`); el resto lo cuenta el capítulo. Dentro del capítulo va en la partida guardada (`inventario`).
- `juego.tscn` y `scripts/juego.gd`: el menú de la primera muestra (Caps. 1 a 4). El juego no los usa.
- `scripts/enlace.gd`: compara cuadro a cuadro lo que el capítulo dice tener (`cuanto()`) con la cuadrícula. Lo que apareció se muestra; lo gastado se saca. Con peligro cerca no corta: entra callado y late el botón. Lleva también lo que se deja en el piso.
- `scripts/mochila.gd`: la cuadrícula (Josefa 8 x 5; el Tomero 8 x 3 hasta agarrar la mochila en su casa, después 10 x 5). `scripts/pantalla.gd`: la pantalla y sus controles. `scripts/visor.gd`: el objeto en 3D.
- `datos/objetos.json`: nombre, tamaño, texto, cuántos por casillero (`pila`), con qué se combina (`va_con`), si no se puede dejar (`fija`).

Mientras está abierta el juego queda en pausa. Al perder, Josefa vuelve con la cuadrícula y el piso como estaban en el último guardado; el Tomero conserva lo que tenía, como ya hacía su capítulo.

## Sumar un objeto
1. Modelarlo en `herramientas/objetos.py` y correr `python3 iso_inventario/herramientas/objetos.py nombre` (Blender, `bpy`).
2. Su ficha en `datos/objetos.json`; el ícono, con `herramientas/iconos.gd`; después `--import`.
3. Que el capítulo lo cuente en `cuanto()` (`josefa.gd`, `tomero.gd` o su `lleva*.gd`), y si se usa, en `puede()` y `usa()`.

## Probar
`xvfb-run godot --path . --fixed-fps 60 --resolution 1280x720 -s iso_inventario/herramientas/probar.gd -- caso carpeta`, con caso `cuentas`, `josefa`, `llena`, `tomero`, `celu` (1280x576), `cap5`, `cap6`, `cap7j`, `cap7t`, `cap8`, `cap9`, `cap11`, `tunuyan`, `pasa_de` (de un capítulo al otro) o `dedos` (1520x684). `herramientas/lamina.gd` dibuja todos los modelos. La muestra web: `herramientas/exportar_sola.sh`.

Cuando se una el sigilo (`iso_sigilo/`), `cap5.gd` tiene que heredar de `iso_sigilo/scripts/juego_cap5.gd`.

Propuesta nuestra, sin confirmar: que el Tomero se lleve la pistola vacía de San Francisco, que coma lo que le da Norma (tres corazones, una vez), que los botiquines del Cap. 2 y de Tunuyán sigan con él, los tamaños, los textos, llevarse la foto del hermano y el caballito, lo escrito atrás y abajo de cada uno, y que las cosas de la historia no se puedan dejar.
