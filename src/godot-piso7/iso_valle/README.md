# Caps. 1 y 2 en vista isométrica: el valle del Tomero, el Ente y la avioneta

Es lo que se juega: Cris dio el OK para publicarlo el 2026-12-30. El de costado sigue entero y se abre con `?costado` en la dirección. Cómo está unido al resto del juego: "Los capítulos en vista isométrica", en el README de `src/godot-piso7/`.

## Probarlo
- Desde `src/godot-piso7/`: `godot --path . iso_valle/juego.tscn` lo abre solo, con un menú para empezar en cada parte.
- Pruebas que juegan solas, con teclas y dedos: `godot --path . --fixed-fps 60 -s iso_valle/herramientas/probar.gd -- caso carpeta` (Cap. 1: uno, ente, agarres, vidas, dedos, agua; Cap. 2: dos, lleno, norte, sur, cruza, dedosvuelo).
- Fotos: `herramientas/foto.gd`.

## Cómo se arma
1. `herramientas/arte.py` (texturas) y `campo.py` (el valle, en Blender: `modelos/campo.glb`, `datos/mapa.json`), después `sol.py` y `sol.py uno` (lo que alumbra la luna; usa el mapa).
2. `ente_iso.py`: el Ente publicado (`src/godot-piso7/herramientas/ente.py`) dado vuelta y con menos caras, en `datos/ente.bin` (gzip). `gente.py`: Tomero y los poseídos.
3. `arte/vistas/`: cuadros sacados del juego publicado con `vistas.gd` (cordillera, portal, nave y cabina).
4. Textos: copia de `src/godot-piso7/datos/textos.json`, sin cambios.

## El lugar
El camino, el canal y la pista siguen los del Aeroclub Tupungato en OpenStreetMap (pista de 1024 m, canal paralelo a unos 65 m), con el mapa girado unos 15,6 grados para que el canal corra derecho. El largo del callejón (210 m) sale del nivel publicado a 26 píxeles por metro. Las casas son del juego: en el mapa no están.
Mapa: © OpenStreetMap contributors.

## Para dónde mira la cámara
En el Cap. 1 mira al nordeste y el dibujo se muestra espejado: el agua y Tomero van de izquierda a derecha, bajando hacia el Ente (pedido de Cris, 2026-12-30). En el Cap. 2 mira al noroeste, también espejado: el agua y Tomero van de izquierda a derecha, subiendo. Los vuelos no se espejan, porque ya van hacia la derecha (`_mundo()` en `vuelo.gd` llama a `espeja()` al entrar y al salir). Está en `GIRO`, `ESPEJO` y `LUNA` (`scripts/ajustes.gd`) y lo cambia `gira()` (`scripts/juego.gd`). El mapa no cambia. De eso dependen:
- Las casas: `espejo()` en `campo.py` las arma dadas vuelta de este a oeste, para que la pared cortada sea la que da a la cámara.
- El espejo lo hace `final.gdshader` al agrandar el dibujo; `der` (`juego.gd`) es la derecha de la pantalla y la usan los controles y la mira. Lo que lleve letras se modela al revés (`cartel_uva()` y el del galpón); la avioneta se da vuelta entera mientras está en el suelo (`espejado`), y en la pista dobla con `_dobla()`, para el lado que se eligió en la cabina.
- El agua (`agua.gdshader`) corre hacia -x, como la crecida. `UV.y` crece al revés en el juego que en Blender: por eso el ruido se suma.
- La luna, que va del otro lado: `sol.py uno` hace `arte/sol-1.png`.
- El Ente: el cuerpo va girado (`FRENTE`) y la pupila nunca se esconde del todo (`_a_la_vista()`). Con el mouse, apuntar sobre el ojo es apuntarle a él.
- El encuadre: en el camino va un poco adelantado (`ADELANTE` en `historia.gd`), más en el teléfono, para ver lo que viene por abajo.

## Los vuelos
Cada uno pasa por tres lugares reales, a escala, separados por una nube (`herramientas/vuelo_mapa.py` baja los datos de Overture Maps y escribe `datos/vuelo/`; `vuelo_arte.py`, los árboles y el estadio). Al norte: las viñas de Tupungato, la Ruta 40 sobre el río Mendoza, y Godoy Cruz hasta la cancha de Gambarte, entrando desde el oeste. Al sur: las fincas, la Ruta 40 en el arroyo Guiñazú, y la entrada a Tunuyán.
El mapa viene girado para que el avión vaya siempre para el mismo lado de la pantalla. De verdad: calles, ríos, lotes y contornos de las casas. Estimado: alturas, colores, árboles, dirección de las hileras, y el ancho del río. La huella de Tunuyán es nuestra: el mapa no tiene una.
Los números del vuelo son los del juego publicado (velocidad, calor, altura, aire), con 0,35 m por píxel a lo largo y 0,30 para arriba (`scripts/vuelo.gd`). El estadio es el de la muestra del Cap. 5 (`modelos/gambarte.glb` de esa rama) sin el campamento.

## Propuestas nuestras, sin confirmar
Las casas se caminan desde arriba (antes en primera persona); seis corazones y tres vidas; rastros en el piso que avisan los ataques del Ente (rojo: agacharse o salir; verde: barre el piso); trompadas hasta agarrar la escopeta; tres medias vueltas por compuerta tocando el botón; el ojo del Ente saca 3,6 y se cierra 2,3 s. En el Cap. 2: la nube que une los lugares del vuelo; los arcos de la cancha no están, para que entre el avión; si uno se pasa de la huella, da otra vuelta solo.
