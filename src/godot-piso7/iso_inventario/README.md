# El inventario de Josefa y el Tomero (muestra)

Pedido de Cris (31/12/2026): una cuadrícula para acomodar lo que lleva cada uno, y que al agarrar algo aparezca en primer plano, girando en 3D, al lado. "Onda Resident Evil". Es una **muestra aparte**: no la abre `scripts/juego.gd` ni cambia ningún archivo de los capítulos.

- `juego.tscn`: el menú de la muestra. Entra a los Caps. 3 y 4 (`scripts/josefa.gd`) y 1 y 2 (`scripts/tomero.gd`), que **heredan** de `iso_edificio/scripts/juego.gd` e `iso_valle/scripts/juego.gd`.
- `scripts/enlace.gd`: compara cuadro a cuadro lo que el capítulo dice tener (`cuanto()`) con la cuadrícula. Lo que apareció se muestra; lo gastado se saca. Con peligro cerca no corta: entra callado y late el botón. Lleva también lo que se deja en el piso.
- `scripts/mochila.gd`: la cuadrícula (8 x 5; el Tomero, 8 x 3 hasta tener la mochila). `scripts/pantalla.gd`: la pantalla y sus controles. `scripts/visor.gd`: el objeto en 3D.
- `datos/objetos.json`: nombre, tamaño, texto, cuántos por casillero (`pila`), con qué se combina (`va_con`), si no se puede dejar (`fija`).

Mientras está abierta el juego queda en pausa. Al perder, Josefa vuelve con la cuadrícula y el piso como estaban en el último guardado; el Tomero conserva lo que tenía, como ya hacía su capítulo.

## Sumar un objeto
1. Modelarlo en `herramientas/objetos.py` y correr `python3 iso_inventario/herramientas/objetos.py nombre` (Blender, `bpy`).
2. Su ficha en `datos/objetos.json`; el ícono, con `herramientas/iconos.gd`; después `--import`.
3. Que el capítulo lo cuente en `cuanto()` (`josefa.gd` o `tomero.gd`), y si se usa, en `puede()` y `usa()`.

## Probar
`xvfb-run godot --path . --fixed-fps 60 --resolution 1280x720 -s iso_inventario/herramientas/probar.gd -- caso carpeta`, con caso `cuentas`, `josefa`, `llena`, `tomero` o `celu` (1280x576). `herramientas/lamina.gd` dibuja todos los modelos. La muestra web: `herramientas/exportar_sola.sh`.

Propuesta nuestra, sin confirmar: los tamaños, los textos, llevarse la foto del hermano y el caballito, lo escrito atrás y abajo de cada uno, y que las cosas de la historia no se puedan dejar.
