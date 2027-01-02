# El Cap. 6, "Mateo 27:52-53", en vista isométrica

Es lo que se juega: Cris dio el OK para publicarlo el 2026-12-30. El de costado sigue entero y se abre con `?costado` en la dirección. Cómo está unido al resto del juego: "Los capítulos en vista isométrica", en el README de `src/godot-piso7/`.

Termina en la vereda de Necochea, al salir de la iglesia. Pedido de Cris: "La escena del mecatronico no la rehagas solo hasta la salida de la iglesia". El Cap. 7 sigue de costado.

## Qué tiene

Dos lugares (`PARTES` en `scripts/juego.gd`), cada uno con su historia:

| Lugar | Historia | Mundo |
|---|---|---|
| España 1224 (el edificio de Josefa y Espe), la plaza San Martín, Av. España hasta la basílica, y la salida al amanecer | `historia_espana.gd` | `herramientas/avenida.py`; la cuadra del 1200 en `cuadra.py`, la plaza en `plaza.py`, el monumento en `monumento.py`, los frentes de siempre en `frentes.py` |
| La basílica por dentro: nave, sacristía, galería, patio de la campana | `historia_basilica.gd` | `herramientas/iglesia.py`, `scripts/adentro.gd` |

Los diálogos son los del capítulo, copiados a `datos/dialogos.json`. Los de la plaza (`c6APlaza`, `c6Plaza`, `c6PlazaOtra`, `c6Monumento`) son nuevos y solo se usan acá; de costado siguen `c6Grupo` y `c6GrupoOtra`.

**El edificio de Josefa y Espe no es el Gómez** (corrección de Cris, 31/12/2026): es España 1224, al lado del hotel de la esquina de Espejo. De Espejo al norte: el hotel, el 1224, un edificio con negocios, el gremio, el súper con el edificio de vidrio arriba, un paredón con portón y el ex Banco Hipotecario con su entrada. El menú sigue con el Gómez, y de costado (`?costado`) todavía salen de ahí.

**La esquina de España y Espejo, de fotos reales** (Cris, 2/1/2027: "Las cuatro cosas"): el hotel con la laja más clara, ventanas apaisadas y la planta baja de vidrio en las dos calles; cruzando Espejo, el edificio de hormigón con la óptica y la farmacia (`esquina`) y el de al lado (`vecino`), donde había dos frentes inventados; el edificio blanco de Espejo pegado al hotel (`espejo_`); los plátanos altos de tronco claro (`platano`, solo en España) y los taxis negro y amarillo (`taxi.py`). Se modelaron mirando las fotos 360 de Panoramax de enero de 2025 (Bastian Greshake Tzovaras, CC BY-SA 4.0); no se usó ninguna como textura. Las fotos doblan en Espejo: no muestran de frente el resto de la cuadra, que quedó igual. Propuesta nuestra: los nombres de los carteles, cuántos pisos tiene cada uno, qué autos son taxis, y que los árboles de la vereda este sean más bajos, para no tapar la calle. `CU.aparte` hace que un edificio nuevo no cambie el azar de los demás. El lugar de los plátanos del oeste está elegido para no tapar las pintadas.

**España entre Espejo y Sarmiento, y el Edificio Buci** (Cris, 2/1/2027: "hace las correcciones"): la calle sigue hasta Sarmiento (z 227), donde están ahora las vallas. Los frentes del oeste salen de las mismas fotos de Panoramax: el local blanco de la obra social, el edificio de ladrillo rosado con la puerta en arco, la playa de estacionamiento y la esquina gris con la farmacia (`obra_social`, `rosado`, `playa` y `sarmiento`, en `cuadra.py`; los pone `al_sur`, y lo de la calle, `calle_sur`). La vereda este queda baja, como en las otras cuadras. En el 1300, el frente de ladrillo del Buci llega hasta la sucursal chica, que quedó pegada al banco de piedra, y salió la óptica inventada. Atrás va la torre (`buci`): 18 pisos, calculados con el mapa de alturas de Google (Open Buildings 2.5D, CC BY 4.0) contra edificios conocidos; jugando casi no se ve, porque la cámara mira para abajo. Inventado: los carteles, las ventanas de la torre y los autos.

**Con los links de Street View que pasó Cris** (2/1/2027; se miraron, no se copió ninguna imagen): la **estación de servicio** de Necochea y Patricias Mendocinas, pegada a la basílica (`estacion`, en `cuadra.py`), que faltaba: el mapa ahora llega hasta ahí (x -124) y las vallas están en Patricias. En el Cap. 7 los vecinos abren la puerta del paredón blanco que hay entre la estación y la iglesia, en lugar de la casa inventada que estaba ahí. En Necochea, frente a la plaza, el frente vidriado (`vidriado`) y los ventanales en arco del banco antiguo (`banco_n`), en `plaza.py`. De las veredas que se ven de atrás solo se hizo lo que esta cámara muestra: la playa de Gutiérrez (`playa_g`) y el portón azul con el cantero, enfrente del 1224. El paredón al norte de la iglesia lleva las franjas amarillas y negras. El frente clásico de 9 de Julio no se hizo: mira para el otro lado. Las marcas son inventadas.

**La plaza San Martín** (pedido de Cris): primero van a la plaza; ahí dicen que en la basílica están armando un refugio. Contorno, canteros, senderos y lugar del monumento, del mapa; monumento, piso, palmeras y bancos, de fotos (todas de la plaza de la Ciudad de Mendoza, no la de San Rafael). Los bancos van en la franja de adoquines que bordea cada cantero, a lo largo del sendero, y los taburetes en las puntas. No lleva fuente: Cris no la recuerda y no se ve en las fotos. El frente del ex Hipotecario gira unos 25 grados hacia España: en diagonal, como es, esta cámara lo ve justo de canto.

**De verdad:** el trazado y las distancias de las calles; la avenida se camina a su largo real, unos 270 m hasta Espejo y 110 más hasta Sarmiento. Los frentes de Av. España y de la basílica son los modelos ya trabajados en el juego.
**Inventado o aproximado:** nombres de los carteles, árboles, y el plano del interior, adaptado de la vista de costado.
**Propuesta, sin confirmar:** las palabras nuevas de la plaza; el viejo que se queda a esperar al hermano; dónde está cada árbol y cuántos bancos hay en la plaza; los frentes de Necochea; Espe camina atrás y tiene cuatro corazones; la barreta voltea; el tiro firme saca el doble y el .38 una vez y media; se empieza con 15+9 balas y 6+6 del .38; la rubia se da por salvada (+14 balas); nueve zombies atrás en vez de los 22 dibujados; los del patio llegan por la galería.

## El sigilo

Pedido de Cris (31/12/2026), capítulo por capítulo; cómo funciona y qué decidió, en `iso_sigilo/README.md`. Los zombies son los de ahí: `Iso6Poseido` hereda de `IsoSPoseido` y usa sus modelos, salvo el marido y la esposa, que están en `modelos/`.

- **En la calle y la plaza** (`con_sigilo()` en `historia_espana.gd`): no saben dónde está Josefa hasta que la ven o la oyen. Con C se agacha; por atrás de uno que no la vio, E lo ahorca, y con el dedo TIRAR pasa a ser ATACAR.
- **En la basílica, no**: vienen todos por ella. Cambian los movimientos y las caídas, no la pelea. Lo mismo en la parte de Josefa del Cap. 7, que usa estas clases.

**Propuesta, sin confirmar:** la lluvia tapa los pasos; Espe se agacha con ella y no la delata; qué hace cada uno de los seis de la calle; que en la basílica no haya sigilo; sin botellas; curarse pasa a la H.

## Cómo se corre

- Desde `src/godot-piso7/`: `godot --path . iso_cap6/juego.tscn` lo abre solo.
- Teclado: WASD, SHIFT corre, clic derecho apunta, clic tira o golpea, ESPACIO empuja, E acción, R recarga, TAB cambia de arma, C se agacha, H se cura, V o la rueda acercan la cámara. Teléfono: sostener TIRAR y llevar la mira con la palanca izquierda; al soltar dispara.
- El menú empieza en varios puntos (`DESDE` en `scripts/juego.gd`).
- Prueba: `xvfb-run -a godot --path . --audio-driver Dummy --fixed-fps 60 --resolution 1280x720 -s iso_cap6/herramientas/probar.gd -- todo /tmp/f`. Casos: `todo` (el capítulo entero), `salida`, `espana`, `plaza`, `derecho`, `tarde`, `puerta`, `horda`, `campana`, `salir`, `muerte`; del sigilo, `sigilo`, `quieta`, `sigilo_espe` y `dedos_sigilo`. `SEMILLA=3` adelante repite siempre la misma partida.
- Solo, para probarlo aparte: `sh iso_cap6/herramientas/exportar_sola.sh carpeta`.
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
