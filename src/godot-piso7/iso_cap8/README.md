# Cap. 8, "Ocho días", en vista isométrica

Cómo está unido al juego: "Los capítulos en vista isométrica", en el README de `src/godot-piso7/`. También se abre solo, con `iso_cap8/juego.tscn`. Tomero y Clara llegan a una casa con otras personas, pasan ocho días, y van al campamento, donde Clara encuentra a Espe. Guión: C8-01 a C8-08.

## Cómo está hecha

Usa el juego del Cap. 5 entero (`iso_cap5/`: Tomero, el perro, los poseídos, la cámara, las armas) con otras calles y otra historia. No se tocó ningún archivo de otra carpeta.

- `scripts/juego.gd`: el menú, los tres lugares y la partida guardada (`user://iso-cap8.cfg`).
- `scripts/refugio.gd`: la casa y las tres salidas. `camino.gd`: Garibaldi con Clara. `reencuentro.gd`: el campamento.
- `scripts/dron.gd`: la luz que barre la calle; no se los puede bajar. Un árbol, un techo o la acequia (agachado) tapan.
- `scripts/ajustes.gd`: todos los números y la luz de cada día. `datos/dialogos.json`: los textos.
- `herramientas/barrio.py` arma la calle y la casa; `gente.py`, `abrazo.py` y `cosas.py`, las personas y los objetos (Blender como módulo de Python). Después de cada uno: `godot --headless --path . --import`.
- `herramientas/exportar_sola.sh carpeta` deja la muestra para web.

## Sigilo

`juego.gd` hereda de `iso_sigilo/scripts/sigilo.gd`. Vale en las tres salidas y por Garibaldi (`hay_sigilo()`); en la casa y en el campamento, no. Qué hace cada zombie está en `TAREAS8` de `refugio.gd` y `TAREAS_C` de `camino.gd`. De día lo ven de más lejos que de noche, y menos a la sombra de un árbol (`SE_VE` y `A_LA_SOMBRA` en `ajustes.gd`); la luz de un dron lo deja a la vista de todos. Hay una sola botella, el día 5, entre los bidones que dejó la fila. La noche 7, el que come de un tirado se queda mirando cuando el dron se lo lleva. Clara se agacha con Tomero. Todo esto es propuesta nuestra sobre el sigilo que pidió Cris.

## Probar

`godot --path . --fixed-fps 60 -s iso_cap8/herramientas/probar.gd -- CASO CARPETA`, con el caso `dia1`, `dia2`, `dia5`, `noche7`, `cena`, `camino`, `campamento`, `secretos`, `luz`, `sigilo`, `sigilo_noche`, `sigilo_camino` o `sigilo_ida`. Juega con teclas y mouse y saca fotos. `ver.gd` solo saca fotos.

## Qué es dato y qué es inventado

- Lorenzo Barcala entre Mitre y España: ancho, largo, rumbo y rubros del mapa. © colaboradores de OpenStreetMap, Microsoft y Google, por Overture Maps (ODbL).
- La casa, su ubicación en la cuadra y los frentes son inventados.
- De Cris: la casa con otras personas, los insumos, los ocho días, la ciudad cada vez peor, el reencuentro en el campamento y Hernán en el escuadrón.
- Propuesta nuestra, sin confirmar: los nombres (Norma, Cacho), todos los diálogos, las tres salidas y lo que se busca en cada una, la mochila de seis, los drones que levantan cuerpos, el plato de más, y todo lo escondido.

## Lo escondido (propuesta)

Cartuchos en el medidor, botiquín en un baúl, tres lugares donde escarba el perro, las cuatro cartas de Cacho (las cambia por cartuchos), la Difunta Correa (dejarle agua se paga otro día), un gato que termina en la casa, la radio de un auto, un dibujo en tiza, el Archivo del Agua, y un auto negro limpio, cada día en otro lado. Ese auto **no se explica**: es a propósito.
