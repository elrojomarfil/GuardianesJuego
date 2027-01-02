# Tunuyán en vista isométrica

Es el Tunuyán que se juega: Cris pidió reemplazar el anterior por este el 2026-12-30. Referencia: Unfallen. El de costado (`scripts/pueblo.gd` y `casa.gd`) sigue entero y se abre con `?costado` en la dirección.

## Cómo está unido al resto

- Es una escena aparte (`iso/juego.tscn`) dentro del mismo programa. La abre `_abre_iso()` de `scripts/juego.gd`, y mientras está abierta todo lo demás duerme (`_duerme()`): sin proceso y sin dibujar. Dibuja a la medida de la pantalla, por eso cambia `content_scale_mode`, y al salir vuelve a quedar como estaba.
- Le llega `trae` (cartuchos, botiquines, vida, si Tomero encontró el caballito de madera, si hay música y, si se continúa, el estado guardado) y avisa con dos señales: `guardo` cada vez que pasa algo (se escribe en `partida.visto.tuIso`) y `termino` cuando despegan, con lo que se lleva. De ahí sigue el Cap. 3.
- Las partidas guardadas en el Tunuyán de costado siguen en el mismo momento (`_de_costado_a_iso()`). Los otros capítulos se unen igual: ver "Los capítulos en vista isométrica" en `src/godot-piso7/README.md`.
- Las clases llevan `Iso` adelante para no chocar con las del juego. Los sonidos y la música son los de `sonidos/` y `musica/`.
- En la web va en `iso.wasm`, con los sonidos en `tunuyan.wasm` y la música del vuelo en `volar.wasm`. El de costado está en `cap8.wasm`, que se baja solo con `?costado`.

## Qué tiene

La misión completa, en un campo de 192 x 192 metros: aterriza la avioneta, el molino y Manso, la Difunta Correa, la manada, el puesto con el puestero en el techo, el almacén, la plaza, la tropilla, la casa con la familia, la tarde (tablas, leña, agua y comida), la cena, la noche, la mañana y el despegue. Los diálogos son los del juego (`datos/dialogos.json`, copiados de `dialogos-tunuyan.json`). El menú deja empezar en la tarde, en la noche o en la mañana. Propuesta nuestra, sin confirmar: volver a caballo hasta la avioneta con el bidón, y los pájaros.

## Cómo se corre

Todo desde `src/godot-piso7/`.

- Sola, con un menú para empezar en cada parte: `godot --path . iso/juego.tscn`.
- Para mandar la prueba sola, sin el resto del juego: `GODOT=godot sh iso/herramientas/exportar_sola.sh carpeta`.
- Teclado: WASD, SHIFT corre o galopa, CTRL al paso, sostener X apunta (WASD lleva la mira) y al soltar tira, Z se arrepiente; con el mouse, clic derecho apunta, clic tira o golpea, ESPACIO empuja o salta, E acción, C agacharse, F silbar, Q montar o bajar, H usar un botiquín, V o la rueda acerca y aleja la cámara, P pausa, M silencio. En el teléfono: sostener TIRAR, la palanca izquierda lleva la mira, al soltar dispara; correr el dedo afuera del botón no tira; un toque corto tira apurado. Joystick: lo mismo con el gatillo derecho.
- Pruebas: `xvfb-run -a godot --path . --audio-driver Dummy --fixed-fps 60 -s iso/herramientas/probar.gd -- viaje` (también `aterriza`, `campo`, `casa`, `tarde`, `noche`, `vuelta`, `pelea`, `galope`, `dedos`, `pasto`, `lupa`, `signos`; del sigilo, `sigilo`, `sigilo_dedos`, `a_pie` y `patio`). `SEMILLA=3` adelante cambia la partida, que siempre se repite igual. Juegan con teclas y mouse, y dicen BIEN o cuántas fallas. Que esté bien unida al resto lo prueba `herramientas/jugar_iso.gd` (`entra`, `viejas`, `menu`), y `herramientas/foto_iso.gd` saca fotos de la entrada y la salida.
- Fotos: `iso/herramientas/foto.gd`. El viento, filmado: `iso/herramientas/viento.gd`.

## Cómo se rehace

Python con bpy, numpy, scipy y Pillow, desde `iso/herramientas/`: `arte.py` (texturas), `gente.py` (Tomero), `vecinos.py` (la familia y el puestero) y `caballo.py` (personajes; usan los moldes de `src/godot-piso7/herramientas/`), `campo.py` (terreno, casa y choques; con `MUESTRAS=48` hornea mejor la sombra de los rincones; `campo.py chata` para la camioneta) y `sol.py` (dónde da el sol, para el aire).

## El sigilo

Pedido de Cris (31/12/2026), capítulo por capítulo; cómo funciona y qué decidió, en `iso_sigilo/README.md`. Con C Tomero se agacha; por atrás de uno que no lo vio, E lo ahorca, y con el dedo TIRAR pasa a ser ATACAR. El ruido no se muestra, y el cono de lo que ven sale apenas aparece cada uno.

- **En el campo, el puesto, la plaza y el patio de tarde** (`hay_sigilo()` en `scripts/juego.gd`): no saben dónde está hasta que lo ven o lo oyen. `HACEN` dice qué hace cada uno: dos comen la vaca muerta, otros golpean el puesto o miran la fuente. Los que llegan de tarde oyeron los martillazos y vienen a ver.
- **A caballo**: al paso (`AL_PASO`) casi ni lo miran; al galope, el que está cerca ya sabe lo que es (`OYE_GALOPE`).
- **En la noche de la casa, no**: vienen todos (grupo `horda`). Cambian los movimientos y las caídas, no la pelea.

**Propuesta, sin confirmar:** el pasto alto lo tapa si va agachado, la sombra de los árboles lo disimula y caminar por la acequia hace ruido; qué hace cada uno; que de noche no haya sigilo; sin botellas.

## Cómo funciona

- Cámara ortográfica a 45° y 48° hacia abajo, 26 píxeles por metro. Se dibuja chico y se agranda por un número entero; la cámara avanza de a píxeles y el resto se corrige al final.
- La lupa (`_zoom()` en `scripts/juego.gd`) da la vuelta por tres vistas: la de siempre, una 1,5 veces más cerca y otra al doble. Las tres usan un número entero de píxeles de pantalla por píxel del dibujo, así que no se deforma nada; solo en los 0,4 segundos de cada pase la escala no es entera. De cerca, la cámara se corre más al apuntar, los poseídos que oyeron a Tomero y quedan afuera se marcan en el borde, al galope se abre del todo sola y, en la más cercana, para apuntar se abre un paso. Lo elegido queda en `user://iso.cfg`.
- Los poseídos son los de `iso_sigilo/` (`IsoPoseido` hereda de `IsoSPoseido` y usa sus modelos). Con el ruido se dan vuelta ("?") y pasan a `duda`: van adonde sonó, miran para los lados y se calman si no hay nadie. Recién cuando lo ven aparece "!" y lo buscan; si lo pierden, vuelven a dudar. El tiro, el trote y el galope hacen ruido; agachado y al paso, casi nada. Los signos los dibuja `_signos()` en `scripts/hud.gd`; en la noche de la casa no salen.
- La luz (rayos, bruma, resplandor, bordes fuera de foco) va aparte, a la resolución de la pantalla: nunca se pixela. `shaders/final.gdshader`.
- Los verdes (pedido de Cris, 2027-01-02: Tunuyán más verde) están en tres lugares que van juntos: `pasto()` en `herramientas/arte.py`, los tonos de matas y árboles en `_cantero()` y `_arboles()` (`scripts/mundo.gd`), y los manchones secos en `shaders/suelo.gdshader`.
- El pasto son carteles de cara a la cámara que se abren cuando pasa alguien y quedan aplastados un rato. El viento es una sola cuenta (`shaders/viento.gdshaderinc`, copiada en `IsoMundo.racha()`) que leen el pasto, el suelo, los árboles y las briznas que vuelan. La historia, por fases, está en `scripts/historia.gd`. No se usó Terrain3D: el terreno sale de Blender.
- Los números están en `scripts/ajustes.gd`.

## Falta

- Medir la fluidez en un teléfono real.
