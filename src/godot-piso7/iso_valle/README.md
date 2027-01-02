# Caps. 1 y 2 en vista isométrica: el valle del Tomero, el Ente y la avioneta

Es lo que se juega: Cris dio el OK para publicarlo el 2026-12-30. El de costado sigue entero y se abre con `?costado` en la dirección. Cómo está unido al resto del juego: "Los capítulos en vista isométrica", en el README de `src/godot-piso7/`.

## Probarlo
- Desde `src/godot-piso7/`: `godot --path . iso_valle/juego.tscn` lo abre solo, con un menú para empezar en cada parte.
- La cinemática del comienzo (`scripts/inicial.gd`, `video/inicial.ogv`): sale con NUEVA PARTIDA y al elegir el Cap. 1; no al reintentar ni al seguir una partida. Dos toques la saltean. El video no trae sonido ni letras: suena `valle`, y el cartel y el grito van al volver, con el juego a la vista.
- Pruebas que juegan solas, con teclas y dedos: `godot --path . --fixed-fps 60 -s iso_valle/herramientas/probar.gd -- caso carpeta` (Cap. 1: inicial, uno, ente, agarres, cine, vidas, dedos, agua, sigilo; Cap. 2: llegada, dos, sigilo_dos, lleno, norte, sur, cruza, dedosvuelo).
- Fotos: `herramientas/foto.gd`.

## Cómo se arma
1. `herramientas/arte.py` (texturas) y `campo.py` (el valle, en Blender: `modelos/campo.glb`, `datos/mapa.json`), después `sol.py` y `sol.py uno` (lo que alumbra la luna; usa el mapa).
2. `titiritero.py`: el Ente, El Titiritero, en `datos/titiritero.bin` (gzip). `gente.py`: Tomero (los poseídos son los de `iso_sigilo/`).
3. `arte/vistas/`: cuadros sacados del juego publicado con `vistas.gd` (cordillera, portal, nave y cabina).
4. Textos: copia de `src/godot-piso7/datos/textos.json`, sin cambios.

## El lugar
El camino, el canal y la pista siguen los del Aeroclub Tupungato en OpenStreetMap (pista de 1024 m, canal paralelo a unos 65 m), con el mapa girado unos 15,6 grados para que el canal corra derecho. El largo del callejón (210 m) sale del nivel publicado a 26 píxeles por metro. Las casas son del juego: en el mapa no están.
Mapa: © OpenStreetMap contributors.

## Para dónde mira la cámara
En los dos capítulos mira al noroeste y el dibujo se muestra espejado: el agua y Tomero van de izquierda a derecha, subiendo por la pantalla (pedido de Cris, 2026-12-30: primero se probó el Cap. 1 bajando, y prefirió la del Cap. 2). Los vuelos no se espejan, porque ya van hacia la derecha (`_mundo()` en `vuelo.gd` llama a `espeja()` al entrar y al salir). Está en `GIRO` y `ESPEJO` (`scripts/ajustes.gd`) y lo pone `gira()` (`scripts/juego.gd`). De eso dependen:
- El espejo lo hace `final.gdshader` al agrandar el dibujo; `der` (`juego.gd`) es la derecha de la pantalla y la usan los controles y la mira. Lo que lleve letras se modela al revés (`cartel_uva()` y el del galpón); la avioneta se da vuelta entera mientras está en el suelo (`espejado`), y en la pista dobla con `_dobla()`, para el lado que se eligió en la cabina.
- El agua (`agua.gdshader`) corre hacia -x, como la crecida. `UV.y` crece al revés en el juego que en Blender: por eso el ruido se suma.
- El Ente: la pupila nunca se esconde del todo (`_a_la_vista()`). Con el mouse, apuntar sobre el ojo es apuntarle a él.

## El sigilo
Los zombies son los de `iso_sigilo/` (`IsoVPoseido` hereda de `IsoSPoseido`): por eso los Caps. 1 y 2 bajan también ese paquete. Este juego no hereda de `sigilo.gd`: `juego.gd` y `tomero.gd` contestan lo que esas clases preguntan. En qué anda cada uno está en `HACEN` (`scripts/juego.gd`); los números del campo, en `scripts/ajustes.gd`.
- Hay sigilo a pie, hasta que se despierta el Ente o arranca la avioneta (`hay_sigilo()` en `historia.gd`).
- La luz sale de la luna, los faroles y el fuego (`alumbra()` en `mundo.gd`). Agachado en el pasto alto o en la acequia casi no se lo ve; desde el borde sí.
- El agua que llega por la acequia hace ruido y los distrae (`RUIDO_ACEQUIA`). Caminar por el agua también suena.
- Los tres que llegan después del segundo bidón vienen a ver qué fue ese ruido en el galpón, sin saber dónde está Tomero. Con el bidón a la espalda no se puede agachar ni atacar.
- Todo esto es propuesta nuestra, sin confirmar. No hay botellas para tirar: Cris las quiere en pocos lugares.

## Los vuelos
Cada uno pasa por tres lugares reales, a escala, separados por una nube (`herramientas/vuelo_mapa.py` baja los datos de Overture Maps y escribe `datos/vuelo/`; `vuelo_arte.py`, los árboles y el estadio). Al norte: las viñas de Tupungato, la Ruta 40 sobre el río Mendoza, y Godoy Cruz hasta la cancha de Gambarte, entrando desde el oeste. Al sur: las fincas, la Ruta 40 en el arroyo Guiñazú, y la entrada a Tunuyán.
El mapa viene girado para que el avión vaya siempre para el mismo lado de la pantalla. De verdad: calles, ríos, lotes y contornos de las casas. Estimado: alturas, colores, árboles, dirección de las hileras, y el ancho del río. La huella de Tunuyán es nuestra: el mapa no tiene una.
Los números del vuelo son los del juego publicado (velocidad, calor, altura, aire), con 0,35 m por píxel a lo largo y 0,30 para arriba (`scripts/vuelo.gd`). El estadio es el del Cap. 5 (`iso_cap5/modelos/gambarte.glb`) con las carpas del campamento (pedido de Cris, 2027-01-02); por eso se baja por la mitad sur de la cancha (`CARPAS`). La lona que arma Tomero en el Cap. 5 todavía no está puesta.

**La cámara del vuelo** es otra (pedido de Cris, 2027-01-02: que se vean las nubes, el amanecer, la montaña, la ciudad y el estadio): baja y con perspectiva, solo mientras se vuela (`CAMARA` y `encuadra()` en `vuelo.gd`; al salir, `corta()` vuelve a la de siempre). En el último tramo al Gambarte mira un poco para atrás, al noroeste, para que detrás de la platea queden la Ciudad y la cordillera, como en su foto de dron; al llegar sube (`SOBRE_LA_POPULAR`) para no meterse en la tribuna sur.
- El cielo es el del vuelo de costado (`shaders/vuelo_cielo.gdshader`: cordillera, nubes y sol; `SIERRA` elige qué pedazo de montaña se ve).
- Lo de lejos, hasta el horizonte: `herramientas/vuelo_lejos.py` escribe `datos/vuelo/*-lejos.png` (el suelo) y `*-lejos.bin` (casas y árboles) con el mismo mapa. Estimado: las torres del Centro y su altura, las parcelas y los álamos donde el mapa no trae nada.
- Del club son reales la forma y el lugar de la pileta, las canchas y la sede; los colores salen de las fotos.
- **El verde del Valle de Uco es el de verdad** (pedido de Cris, 2027-01-02: Tunuyán más verde): `herramientas/vuelo_verde.py` baja una imagen del satélite Sentinel-2 del 11 de enero de 2026 y de ahí salen qué finca está verde, cuál seca, y cuántos árboles hay, de cerca y de lejos. Hay que nombrar la fuente: "Contiene datos modificados de Copernicus Sentinel 2026". Nuestros: los tonos, las alamedas al borde de las calles y que la zona de la huella sea un poco más verde que en la imagen.
- La huella de Tunuyán es de tierra suelta, con dos surcos, yuyos en el medio y bordes comidos (`vuelo_suelo.gdshader`, tipo 7).
- **El aterrizaje** (pedido de Cris, 2027-01-02: frenaba de golpe): cerca del piso el avión baja más despacio y levanta la trompa (`_cerca_del_piso()`), toca, y rueda frenando de a poco, con la pista que le quede, entre 2 y 6,5 s (`FRENA`, `_rueda`); la cola se apoya al final. Si llega demasiado rápido, rebota como siempre.
- `python3 herramientas/vuelo_mapa.py n3` rehace un solo lugar. Después, importar.

**La cinemática de la llegada** (pedido de Cris, 2027-01-02) es `scripts/llegada.gd`, con `video/gambarte.ogv`. En el vuelo al norte arranca cuando se ve la cancha (`_presenta()` en `vuelo.gd`) y al terminar el avión ya está en la última (`SIGUE`). Se ve una vez por viaje y dos toques la saltean. El video no tiene sonido: la música es `alba.ogg`, desde los 94,6 s, para que terminen juntas.

## Propuestas nuestras, sin confirmar
Las casas se caminan desde arriba (antes en primera persona); seis corazones y tres vidas; rastros en el piso que avisan los ataques del Ente (rojo: agacharse o salir; verde: barre el piso); trompadas hasta agarrar la escopeta; tres medias vueltas por compuerta tocando el botón; el ojo del Ente saca 3,6 y se cierra 2,3 s. En el Cap. 2: la nube que une los lugares del vuelo; los arcos de la cancha no están, para que entre el avión; si uno se pasa de la huella, da otra vuelta solo.
- **Textura (pedido de Cris, 01/01/2027: "no me gusta que el ente no tenga texturas", "mejorar muchos detalles en el Tomero")**: la piel de El Titiritero se calcula en `shaders/ente.gdshader` (arrugas, venas, llagas, poros; con `textura` en 0 vuelve la lisa). El alfa del color dice qué es cada parte: 0 piel, 0,04 hueso, más es ojo o bolsa. Los tentáculos usan una copia del material con `tramos` y `paso`, para que el dibujo siga de un pedazo al otro. En Tomero, `detalles()` y `gastado()` de `herramientas/gente.py` suman cinto con cartuchos, puños, bolsillos, ala trenzada y un color por cara; `tomero.glb` se importa sin LOD, porque con LOD la sombra pierde el cuerpo.
