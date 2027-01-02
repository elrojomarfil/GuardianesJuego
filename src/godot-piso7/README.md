# TEOREMA en Godot 4.8

El juego entero. **Los once capítulos y Tunuyán se juegan en vista isométrica**, cada uno en su carpeta; la portada se ve de costado. La carpeta se llama así porque empezó por el piso 7.
Los escenarios se modelan y se iluminan en Blender (`bpy`); los personajes son los dibujos pxl de `arte/`, en la raíz, y otros propios.
Lo abre `index.html`, en la raíz, desde `godot/` (el juego ya exportado). Los diálogos no se escriben acá: salen de `LINES` en `js.html` con el exportador, así que la historia es la misma.

## Los capítulos en vista isométrica

| Carpeta | Capítulos |
|---|---|
| `iso_valle/` | 1, Un grito en la noche, y 2, El viaje |
| `iso/` | Tunuyán, la misión escondida |
| `iso_edificio/` | 3, Miedo a la oscuridad, y 4, Una pequeña esperanza |
| `iso_cap5/` | 5, Campamento Gambarte |
| `iso_cap6/` | 6, Mateo 27:52-53, hasta la salida de la iglesia |
| `iso_cap7/` | 7, El encuentro (la historia nueva: Josefa y Tomero no se cruzan) |
| `iso_cap8/` | 8, Ocho días |
| `iso_nave/` | 9, La nieve |
| `iso_sueno/` | 10, En blanco |
| `iso_nodriza/` | 11, La nave |

El inventario de Josefa y el Tomero está en `iso_inventario/` (ver su README): en todos menos el 10, la escena que se abre es la de ahí, que hereda de la del capítulo.

Las pintadas por el agua que hay en las paredes del Centro (Caps. 5 a 8) están en `iso_pintadas/` (ver su README).

Los Caps. 8 a 11 no existen de costado (`ULTIMO_DE_COSTADO` en `scripts/juego.gd`). Tunuyán no lleva número en el menú; por dentro es el 12 (`Tunuyan.CAPITULO`), y una partida vieja que decía 8 se pasa sola. El Cap. 7 de antes, con el cruce y el mecatrónico, se abre con `?costado`.

Los nombres y el orden de los capítulos no se cambian: son importantes para la historia (Cris, 2026-12-30). Los títulos de cada escena dicen lo mismo que `CAPITULOS` en `scripts/menu.gd`, y `jugar_todo.gd` lo revisa.

- Cada carpeta es una escena aparte (`juego.tscn`). La abre `_abre_iso(capitulo, sigue)` de `scripts/juego.gd` (`ISO` dice cuál), y mientras tanto lo demás duerme (`_duerme()`).
- **Entra** con `adentro = true` y `trae`: capítulo, lo de la partida, si hay música y, si se continúa, `sigue`, el estado guardado.
- **Avisa** con señales: `guardo(estado)` en cada lugar seguro (va en `iso`, en `user://partida.json`), `paso(n)` si el capítulo que sigue es en la misma escena (del 1 al 2, del 3 al 4), y `termino(lleva)`. Lo que un capítulo le deja a los otros lo escribe `_anota_lo_de(n)` en `user://historia.json`.
- Las partidas guardadas de costado siguen en el lugar equivalente (`_lo_viejo()`). Las camas del 5 y del 6 guardan aparte, como siempre (`CAMAS`).
- Con `?costado` en la dirección se juega todo de costado. Una partida guardada en la isométrica empieza ahí el capítulo.
- Las clases llevan prefijo (`Iso`, `IsoV`, `IsoE`, `Iso5`, `Iso6`) porque los nombres son de todo el proyecto. Los sonidos, la música y las letras son los de `sonidos/`, `musica/` y `fuentes/`.
- En el Cap. 1 Tomero sale sin mochila y la agarra en su casa (corrección de Cris): en `iso_valle/modelos/tomero.glb` va como malla aparte.
- La mochila roll top de Tomero es una sola para todos sus modelos en 3D (`herramientas/mochila.py`, pedido de Cris): si cambia, se rehace `tomero` con el `gente.py` de `iso` e `iso_valle`, el `gente5.py` de `iso_cap5` y el `tomero.py` de `iso_nave`. La que está en la silla de la casa sale de `iso_valle/herramientas/campo.py`.
- El pelo de Josefa (cola alta, larga y lisa, sin vincha ni aros) y su tono de piel son uno solo para todos sus modelos en 3D (`herramientas/pelo_josefa.py`, pedido de Cris, para que coincida con la cinemática de Ramírez). Si cambia, se rehacen con el `josefa.py` de `iso_edificio` y de `iso_cap6`, y el `gente.py` de `iso_sueno` (`josefa andes tubo_josefa`) y de `iso_nodriza`. La cola son cuatro huesos, `cola1` a `cola4`, calculados con peso y choque contra la cabeza y la espalda.
- Los diálogos están copiados en `datos/` de cada carpeta: si cambia un texto, se cambia en los dos lados.
- Pruebas: `godot --headless --path . --fixed-fps 60 -s herramientas/jugar_todo.gd -- historia` (y `sur`, `seguir1`, `seguir3`, `seguir5` a `seguir11`, `viejas3`, `viejas5`, `viejas6`, `viejas7`, `camas`, `costado`). Cada capítulo por dentro, con el `herramientas/probar.gd` de su carpeta. Los demás `jugar_*.gd` prueban lo de costado.

## Cargar y tirar andando

Pedido de Cris (31/12/2026): que Tomero cargue la escopeta mientras se mueve, y que Josefa corra de verdad cuando tira en movimiento. En la isométrica, `scripts/dos_capas.gd` separa las piernas de los brazos: el AnimationPlayer lleva lo de arriba (`tira`, `apunta`, `recarga`) y las piernas siguen con `camina`, `corre` o los pasos cortos de apuntar, torcidas hacia donde va (para atrás, el paso al revés). Lo usan Tomero y Josefa en todos los motores: `piernas().anda(...)` al final de su `mueve()`. Las copias de Tomero (Cap. 11) lo repiten.

- Cargar se hace a la velocidad de caminar (`CAMINA`), o de agachado. Antes frenaba a 0,8.
- Josefa, si corre mientras apunta, va a `TROTA` (2,2) y la mira se abre más; sin correr, sigue en `APUNTANDO`. Tomero no trota apuntando (`_trota()`).
- Pruebas: `godot --headless --path . --fixed-fps 60 -s herramientas/probar_andando.gd -- CASO` (los casos están arriba de todo) y `herramientas/ver_capas.gd -- salida.png`, que lo dibuja en tiras.

## Dónde está cada cosa

- `scripts/juego.gd`: lleva todo (qué se está viendo, la pelea, la luz, el paso de un capítulo a otro y lo que queda guardado en `user://partida.json`).
- `scripts/portada.gd` y `menu.gd`: la torre y la Ciudad, con la cámara fija (pedido de Cris: los viajes de cámara y el vaivén se trababan en el celu); las letras. Las nubes se cruzan de un píxel al otro (`uEntre`) para que no avancen a los saltos.
- `scripts/planta*.gd`: los pisos. `escalera.gd` y `bajada.gd`: la escalera. `pieza.gd`: las piezas en primera persona. `monstruo.gd`: lo del ascensor. `espe.gd`: Espe.
- `scripts/valle.gd`: los Caps. 1 y 2 a pie. `ente.gd`: el Ente. `aerodromo.gd`, `avioneta.gd`, `cabina.gd` y `vuelo.gd`: la pista, el avión, la cabina y los viajes.
- `scripts/partida.gd`: lo que se lleva y lo que ya pasó.
- `scripts/ajustes.gd` y `datos/ajustes.tres`: los números para ajustar.
- `scripts/agarre.gd`: el forcejeo; cada enemigo tiene su ficha en `agarres` (`ajustes.gd`).
- `datos/*.malla`: los modelos listos para usar, comprimidos (`scripts/piso.gd`). `modelos/*.blend`: los mismos, para abrir en Blender.

## Rehacer los modelos y los dibujos

Con el repo servido en el puerto 8123 (`python3 -m http.server 8123` en la raíz). Los `.js` se corren desde la raíz; lo demás, desde esta carpeta. `python` es uno con `bpy`, numpy y Pillow.
`MUESTRAS=4` para probar rápido; la luz final va con 64 o 96.

| Qué | Sale de |
|---|---|
| Edificio | `exportar_desde_js.js` → `preparar_arte.py` (dibujos y letra; después `git checkout sonidos/cosa.wav`) → `modelar.py 7` (o 6, 5, 1, 0) |
| Piezas en primera persona | `modelar_piezas.py` (edificio) y `modelar_piezas.py casas` (valle y cabina); cada una en su `pieza_*.py` |
| Valle | `exportar_valle.js` → `modelar_valle.py` |
| Cordillera y precordillera de todo el juego | `montanas.py` (Blender, con el relieve real de `modelos/relieve/andes.png`; `MUESTRAS=128`; tarda segundos) |
| La ciudad que se ve al norte (Caps. 5 y 6) | `ciudad.py` (Blender, con el mapa de `modelos/ciudad/mendoza.json.gz`; medio minuto). El mapa lo baja `bajar_ciudad.py`, solo para actualizarlo |
| Vuelo | `exportar_vuelo.js`; las aves, `volantes.py` |
| Estadio Gambarte y la Ciudad alrededor (llegada del vuelo al norte) | `modelar_estadio.py`, sin nada exportado de JS (`MUESTRAS=0` si solo cambian los dibujos) |
| Nubes de todo el juego, tormenta del portal y nave nodriza | `tormenta.py`; la nave está modelada en `invasores.py` (Blender; cada luz en un canal, las prende `scripts/tormenta.gd`) |
| Drones del Cap. 7 | `invasores.py` (todos los cuadros, unos segundos) |
| Avioneta | `avioneta.py` |
| Cap. 5: campamento, calle y hospital | `modelar_cap5.py campamento\|calle\|hospital` (Blender, con `formas.py`; `MUESTRAS=48` alcanza), sin nada exportado de JS |
| Cap. 5: gente, perro, Clara y Tomero con el FAL | `tools/arte/cap5.sh` y `tools/arte/sprites25.py cap5 fal`, en la raíz; después `preparar_cap5.py` (con `sonidos`, hace también los provisorios) |
| Tomero con la escopeta, la recortada o el FAL en las manos mientras anda | `tools/arte/armas.sh` y `tools/arte/sprites25.py armas`, en la raíz; después `preparar_armas.py` |
| Cap. 5: los negocios y el Súper Express por dentro; el cuadrúpedo del choque | `modelar_negocios.py`; `cuadrupedo.py` |
| Los siete poseídos, animados en 3D, y Tomero en la pelea contra varios | `pelea3d_anda.py` (Blender, con los cuerpos de `pelea3d.py`; unos seis minutos, o menos con el nombre de los que cambiaron; `tira /tmp/x.png poseido cae` para mirar una sola) |
| Portada | `exportar_portada.js` → `modelar_portada.py` (usa `horno.py`) |
| Ente | `ente.py` |
| Sonidos | `grabar_sonidos.js [nombres]`: los toca `js.html` con su volumen y su eco, y los graba. `probar_sonidos.js` los mide |

Siempre al final: `python3 herramientas/aligera.py`, `godot --headless --path . --import` y `godot --headless --path . -s herramientas/armar_malla.gd [-- valle casas ...]`.

## Píxel único y paleta por escena

Con `?suave` en la dirección, o `-- suave` en la línea de comandos, se ve como antes. La escena 3D se achica a 216 de alto (cada píxel promedia sus muestras, `final.gdshader`) y pasa a la paleta de la escena (`paleta.gdshader`; `uFirme` dice cuánto manda la paleta).
La luz NO se pixela (pedido de Cris): los haces, la niebla, los rayos y los resplandores (`velo.gdshader`) se suman después, a la resolución de la pantalla, en `luces.gdshader`, que también agranda el dibujo. Los degradés que la paleta aplana en paredes, pisos y cielo vuelven suaves desde `resto.gdshader`. El tono y el aire están una sola vez, en `revelado.gdshaderinc`, y dan lo mismo que con `suave`.
Los colores están en `datos/paletas.json`; `herramientas/paletas.py` arma con ellos `arte/paleta-*.png` (después, `--import`) y `scripts/paletas.gd` dice cuál va en cada lugar. Las que empiezan con `_` son colores compartidos, que otras suman en `con`. Con `sinpaleta` se ve sin colores limitados, para sacar las fotos de `paletas.py proponer`.

## Neblina, faroles y lluvia

De noche, los Caps. 5 a 7 llevan neblina y luz con volumen, como la primera prueba del piso 7 en 2.5D. Todo está en `shaders/aire.gdshader`: la bruma de la calle, la de adentro (`uBruma`) y el cono de cada farol (`uCono`), que cortan los que pasan por delante. Una luz puesta con `pone.call(...)` es un farol con cono si su último número va de 0,29 a 0,36. Los números están en el grupo "Neblina" de `ajustes.gd`; `_luz_de_afuera()` (`cap5.gd`) los baja a medida que amanece.

Donde llueve, `_llueve()` (`cap5.gd`) suma `shaders/salpica.gdshader`: el chispazo, las gotitas y el anillo de cada gota que pega en el piso; `uCuanta` va de no llover a llover del todo. En el Cap. 7, cuando la lluvia se frena en el aire, no salpica nada.

## La cordillera

Es la de verdad (pedido de Cris: modelarla en Blender): `herramientas/montanas.py` levanta el terreno de los Andes de Mendoza, del Marmolejo al Aconcagua, y lo mira desde el este. Las alturas son datos SRTM del USGS (dominio público), bajados de las Terrain Tiles de Mapzen/Tilezen. Cada luz se calcula aparte (la luna, el sol que nace, el de la mañana, el cielo y la de atrás) y `shaders/sierra.gdshaderinc` las prende según la hora: al alba el sol les pega primero a las cumbres y va bajando; a la tarde (`uTarde`) quedan a contraluz; en el valle, el portal y los relámpagos les prenden los filos de verde. `Tormenta.pone_sierra()` dice qué parte se ve: el Tupungato desde el Valle de Uco, con la nave encima; el Cordón del Plata desde la Ciudad; el vuelo al norte va de uno al otro. `js.html` sigue con el dibujo de antes (`tools/arte/cordillera.py`).

## La ciudad

La que se ve al norte en los Caps. 5 y 6 es la Mendoza real (pedido de Cris: conectar con OpenStreetMap), mirada desde Alem y San Juan, a tres cuadras del Hospital Central. `herramientas/bajar_ciudad.py` baja el mapa y lo guarda en el repo: el juego no se conecta a nada mientras se juega. Sale de Overture Maps, que junta OpenStreetMap con los contornos que Microsoft y Google sacaron de fotos satelitales (la gran mayoría de las casas de Mendoza todavía no está dibujada en OpenStreetMap).

Qué es real: dónde está cada edificio, su contorno, las calles y las plazas. Qué no: la altura está en 56 de 49.047 edificios (el Gómez, el Sheraton y pocos más); en los demás la estima `pisos()` según cuánto ocupan y qué tan en el centro quedan. También se inventan ventanas, tanques, antenas, colores y cada árbol. Los edificios van algo agrandados (`foco` y `estira` en `CAPAS`) para que asomen atrás de los de adelante. Si alguien carga los pisos en OpenStreetMap, al volver a bajar el mapa salen solos.

`herramientas/ciudad.py` levanta todo en Blender y calcula cada luz aparte; `shaders/ciudad.gdshaderinc` las prende según la hora, como con la cordillera, y ahí están los colores y cuántas ventanas quedan con luz.

Licencia: © colaboradores de OpenStreetMap, ODbL (openstreetmap.org/copyright). Hay que nombrarlos: está en la portada (`MAPA`, en `menu.gd`). `mendoza.json.gz` se comparte con esa misma licencia.

## Capítulo 5

Es el primero que no sale de `js.html`: los diálogos están en `datos/dialogos-cap5.json` y pasan a `datos/cap5.json` con `herramientas/preparar_cap5.py`. Son cuatro plantas, `campamento.gd`, `viaje.gd`, `calle.gd` y `hospital.gd`, que heredan de `cap5.gd`; `partida.c5` dice por dónde va la historia, y cada paso se guarda. Los poseídos entran por tandas (`_uno` y `_larga`). `gente.gd` es la gente que no se maneja (camina, corre, trabaja, hace rondas); `peleador.gd`, los que además pelean: los militares tiran, los demás pegan, y `_reparte_rivales()` de `cap5.gd` decide qué poseído va con cada uno (dos por persona como mucho). `perro.gd` el perro y `clara.gd` la mamá de Espe, que acompaña igual que Espe. Los números (balas del FAL, ruido, velocidad con la camilla) están en "Capítulo 5" de `scripts/ajustes.gd`. 

Pelea contra varios (en las cuatro cuadras, hasta el hospital, `partida.c5` de 11 a 13): `rodeo.gd` reparte a los poseídos a los dos lados, da los turnos para atacar, hace que agarren de atrás y que al chocar se caigan; `calle.gd` lo prende y lo apaga. Ahí Tomero no se cansa (Cris descartó el cansancio): lo difícil son ellos, que cuando ya se tiraron encima no se frenan a piñas. Los números, en "Rodeo" de `scripts/ajustes.gd`. Con `-- pelea` el juego abre derecho en esa calle y no guarda.

Los poseídos de todo el juego van animados en 3D, también los que se cruzan en el viaje (`viaje.gd`), los de Tunuyán (`pueblo.gd`) y los dos de la rubia (`bajada.gd`), que no son un `Poseido` y usan `Poseido.cuadro_suelto()` o piden el cuadro ellos. Son siete cuerpos en dos hojas: `arte/zombies3d.png` (hombre, mujer y gordo, en la parte `comun`) y `arte/zombies3db.png` (Nélida, el marido, la esposa y el encargado, en la parte `zombies`). `Poseido.HOJA_3D` dice cuál va en cada una y `_clave_3d()` elige el cuadro. Solo cambian los dibujos: fuera de la pelea contra varios (`grupo` vacío), cada cosa dura lo mismo que antes, y `jugar_cuerpos.gd` lo comprueba. Al encargado no se le puede sacar la cabeza ni las piernas, así que no tiene esas caídas. Tomero usa `arte/pelea3d.png` solo en la pelea contra varios; caminar y las armas de fuego siguen con los dibujos de siempre. Se apaga con `pelea_3d` en `ajustes.gd`. En `-- pelea` (`prueba_pelea.gd`) Tomero está solo contra tres, una vuelta a los puños y otra con la barreta; `-- pelea dibujada` es lo mismo con los dibujos de antes, y `filmar_pelea.gd` lo filma con un jugador simulado (con `caidas`, muestra todas las caídas; con `tiros`, a la cabeza y a las piernas; con `piernas`, los que las pierden). Las caídas y muertes son nueve: `Poseido.CAIDAS` dice cuándo pega cada una contra el piso y con qué se levanta, y `POR`, cuáles pueden salir según el golpe; no se repite ninguna de las dos últimas. Un tiro a la cabeza se la vuela y otro a las piernas les saca una (con cualquier arma de fuego): `cabezas`, en `datos/pelea3d.json`, dice dónde la tienen en cada cuadro, porque van más encorvados que los dibujos de antes. El que pierde una pierna salta en la otra, y el que pierde las dos se arrastra: son otros cuerpos (`poseido1`, `poseido0`, y `poseidop` es la pierna que vuela), con sus animaciones en `U` y `A`; avanzan solo mientras saltan o tiran del cuerpo (`SALTA` y `TIRONES`, en `poseido.gd`).

La campana es una grabación de Cris (`preparar_cap5.py campanas ruta`: cada campanada va aparte, para que suene cuando Josefa tira de la soga). Los ladridos, el FAL, la trompeta, el auto, el choque, el arrastre y la lona son provisorios, hechos por código.

En la isométrica, que es la que se juega, el capítulo termina al salir del hospital (`iso_cap5/README.md`, "El final"). Lo que sigue es de la de costado y quedó guardado para el Cap. 7.

La vuelta del hospital llega al edificio Gómez (de costado hace de edificio de Josefa y Espe; el de verdad es España 1224, corrección de Cris del 31/12/2026, y así está en la isométrica; `gomez()` en `modelar_cap5.py`; la misma fachada está en el Centro del Cap. 6), y ahí los rodea la horda (`asedio.gd`, idea de Cris): llegan de los dos lados y de la bocacalle, cada vez más, y pelean con las reglas de `rodeo.gd`. No es una cinemática ni un reloj: cuando ya no da más (casi sin vida él o Clara, sin balas, o con demasiados encima, un rato seguido) suenan las campanas de San Francisco. Con la primera los zombies levantan la cabeza, y con las otras se van yendo, primero los de atrás y al final los que los tienen agarrados. Mientras dura, a Tomero y a Clara les queda siempre un corazón. Los números están en `ajustes.gd`, "La horda del edificio". Las campanas son las que toca Josefa al final del Cap. 6, en ese mismo momento. Por eso la hora (`ALBA_CASA`), la lluvia, que empieza unas cuadras antes, y el ritmo de los toques (`_campanadas()` en `calle.gd`) son los de allá: si cambia uno, cambian los dos.

El Hospital Central de la calle (`central()` en `modelar_cap5.py`) está modelado sobre cinco fotos del edificio real que pasó Cris: no cambiarle los cuerpos (dos alas, torres curvas, cuerpo del medio con cuatro aletas, alero con las letras, rampa). Va al fondo del jardín y la cámara baja el ojo al llegar (`baja_ojo()` en `calle.gd`) para que entre entero; las letras miden un píxel de pantalla justo a esa distancia. Ocupa toda la manzana (pedido de Cris, con una foto aérea): en la vereda van la reja (`rejas()`), la entrada de cemento (`porton()`), los quioscos, las paradas y las flores, y se empieza a ver desde la esquina de las cuatro cuadras. En el portón el perro se queda sentado (`_en_el_porton()` en `calle.gd`) y al salir sigue ahí (`_se_reencuentran()`).

El campamento es un lugar seguro (pedido de Cris): no hay ningún zombie ni se despierta nadie. La enfermera lo recibe y le ofrece la cama libre de la carpa; se puede ir primero o más tarde, las veces que se quiera (`_se_acuesta()` en `campamento.gd`). Dormir devuelve toda la vida y guarda la partida en `user://campamento.json`, aparte de `user://partida.json`, que se pisa sola: en la portada aparece VOLVER AL CAMPAMENTO, con la fecha. En la web `user://` queda en el navegador de cada jugador (IndexedDB), sin cuentas ni servidor: no pasa de un aparato a otro y se pierde si se borran los datos del sitio. Tomero llega con la vida que traía del Cap. 2, o con `cap5_vida` si se empieza directo ahí. El perro elige el cuadro por lo que caminó (`ZANCADA` en `perro.gd`): si se cambia el largo del paso en `arte/cap5.px.js`, hay que cambiarlo ahí también.

En la calle se mira al norte, así que de fondo va la ciudad (ver "La ciudad") y no la cordillera, que está al oeste. En el campamento se mira al oeste, y ahí sí se ve.

La camioneta (`herramientas/camioneta.py`) copia la foto de Cris de una Bronco azul de fines de los 70: es la misma en el campamento, en el viaje y chocada en la calle, y las ruedas son grupos aparte para que giren. El viaje por la Costanera (`viaje.gd`, modelado por `modelar_viaje.py`) se maneja de costado en dos carriles: lo que hay en el camino está en `RECORRIDO`, lo que saca cada cosa en `FICHA` y los números en `viaje_*` de `ajustes.gd`. Pase lo que pase termina en el choque; si llega entera quedan más balas del FAL.

Los autos y los micros (`herramientas/autos.py`) salen de la lámina que mandó Cris: trece autos y cuatro micros de los que se ven en Mendoza, sin marcas ni el nombre de la empresa. Los modelos completos están en `autos3d/` (abajo); `autos3d/calco.py nombre` saca de cada uno un casco de pocas caras y su dibujo de cada lado al tamaño del juego, y lo guarda en `autos3d/calcos/`. Los ponen en la calle `auto(x, z, color, modelo, giro, roto, carga)` y `micro(x, z, linea)`, que suman lo que va suelto (espejos, antena, portaequipaje, barra). Si se toca un modelo hay que volver a correr `calco.py` y a hornear. `lejos=True` usa menos piezas y es para los de las calles que cruzan (`ESTACIONADOS`, en `espana.py`). Para mirarlos a todos: `python herramientas/autos.py /tmp/autos.png [giro]`. La Bronco es aparte. El atlas de la calle del Cap. 5 quedó casi lleno (unas 2020 filas de 2048).

El choque (`asalto.gd`) es todo seguido: van por la calle, un cuadrúpedo la cruza corriendo, lo atropellan y chocan contra el árbol del cine. No salta sobre la camioneta: eso era de antes y Cris lo cambió. El cuerpo pasa por arriba del techo y cae atrás; los cuadros salen de una caída calculada con huesos (`arte/atropello.px.js` y `tools/arte/atropello.sh`; `herramientas/cuadrupedo.py` los pasa al juego), y queda tirado en la calle (`queda_tirado()`). Todo cuelga del tiempo de `sonidos/miedo-fx.ogg`, el violín que grabó Cris.

Las cuatro cuadras entre el choque y el hospital (`herramientas/modelar_cuadras.py`, pedido de Cris: distintas de todo lo demás) tienen su propia malla, atlas y luz: casa de música, cine, galería y Casa del Maestro (la primera y la última están en el mapa: Alem 102 y 184; frentes inventados); obra, almacén de suelas (en el mapa está en Alem 252; no hay fotos, así que el frente y el interior son inventados), ferretería y mercado; plaza y escuela; farmacia, ortopedia, kiosco, cochería y pensión. Los cuatro voluntarios caminan con Tomero (`_van_con_el()`), en cada cuadra sale una tanda (`TANDAS`) y se guarda al empezarla (`CUADRAS`). En la esquina del hospital se quedan parando a los que vienen (`_se_separan()`).

La primera cuadra a pie es la plazoleta Carlos Pellegrini (`herramientas/modelar_plazoleta.py`, `scripts/plazoleta.gd`; pedidos de Cris: que se arranque ahí, que tenga el largo real, que se pase por adentro de la glorieta con Alem al fondo, y que en San Juan se cruce corriendo en diagonal hasta el lado norte). La camioneta cruza Alem, se lleva la baranda y choca contra un árbol de la plazoleta (`Asalto.corrida()`); de ahí corren para adentro. Tomero, los voluntarios y los zombies siguen siempre en z 0: lo que se corre es la calle (`corrida`, de 0 a `EJE`), así que la pelea y los tamaños son los de siempre. La cámara retrocede por el medio de la baranda rota: en `ROTA`, en el modelo, no puede haber nada. Con `-- plazoleta` el juego abre en el viaje, un rato antes del choque, y no guarda; se prueba con `jugar_cap5.gd -- plazoleta` y las fotos con `probar_cap5.gd -- carpeta plazoleta` y `atropello`.

**El Conglomerado** (`scripts/conglomerado.gd`, la morgue): el jefe, copiado de la lámina de Cris. Tapa el paso a la farmacia de abajo. Solo lo lastiman los forúnculos verdes, en cinco grupos (`GRUPOS`) que se apagan de a uno (`uApaga` en `personaje.gdshader`). El mazazo pasa por arriba del que está agachado; la mano al ras del piso se salta, y si agarra usa la ficha `masa` de `agarre.gd`; una vez se le despegan tres (`desprendido.gd`), que hasta entonces son capas `_p1` a `_p3` encima de su dibujo. Números: `cong_*` en `ajustes.gd`. Se dibuja con `conglomerado.py` (modelo y esqueleto), `conglomerado_anda.py` (sus cuadros y dónde queda cada forúnculo) y `conglomerado_sueltos.py` (los tres); después, `aligera.py`. Fotos: `probar_cap5.gd -- carpeta jefe`; partidas: `jugar_cap5.gd -- jefe | jefepunos | jefemorir`.

Adentro del hospital no hay zombies (pedido de Cris): asusta lo que se oye, lo que se apaga y lo que se mueve solo (`_lo_raro()` en `hospital.gd`). Los insumos son cinco (`INSUMOS`): el armario del pasillo, dos en la farmacia y dos en la del subsuelo. La farmacia se ve en primera persona, como las piezas del edificio (`pieza.gd`; la modela `modelar_piezas.py farmacia` con `pieza_farmacia.py`, y a la farmacéutica la dibuja `dibuja_farmaceutica.py`). A la del subsuelo se llega por la morgue, que tiene el techo más alto y el piso despejado de x 3800 a 4440 para el jefe.

Los negocios (`negocios.gd`, modelados por `modelar_negocios.py`) son zonas de la calle con su propio lugar en las x. No hacen falta para terminar el capítulo. Lo raro de cada uno no se explica nunca: el único reloj que anda va para atrás desde las 2:47; el televisor desenchufado muestra a Tomero de espaldas y a nadie más (`shaders/tele.gdshader`), y si se queda quieto alguien se le acerca; en la casa de fotos hay una de los tres frente a una iglesia, con la fecha de mañana; en el Súper Express, la caja 3 imprimió un ticket con todos los renglones a las 2:47.

El Súper Express (pedido de Cris; el frente copia su foto, `super_express()` en `espana.py`, y el interior es inventado) está en la cuadra del Gómez: se entra a la vuelta del hospital, también después de la horda. En el Cap. 6 tiene las cortinas bajas. El kiosco copia tres fotos suyas. Ninguno lleva marcas reales.

La escopeta recortada (pedido de Cris): en la ferretería, el banco con la morsa (`Negocios.MORSA`) deja cortarle el caño a la escopeta. Pregunta antes, porque no tiene vuelta atrás. De cerca saca el doble (6 en vez de 3) y de lejos no llega; los números están en `ajustes.gd`, "La recortada". Se guarda en `partida.recortada` y sigue en el Cap. 7. Las poses son las `rec_*` de `arte/fal.px.js`; el sonido de la sierra es provisorio (`preparar_cap5.py`).

El FAL (pedido de Cris): un toque de ACCIÓN es un tiro, al soltar; apretada más de `fal_sostiene` segundos, tira solo a `fal_cadencia` tiros por minuto (el argentino, entre 650 y 700) hasta que se suelta o se queda sin balas (`_gatillo()` en `tomero.gd`). El compañero del Cap. 7 tira de a uno (`de_a_uno`), porque tiene balas de sobra. El arma elegida se ve en las manos también al andar, saltar y agacharse: `_anda()` en `tomero.gd` y la hoja `armas`. Fotos: `probar_cap5.gd -- carpeta rafaga`.

**Medidas.** Las cosas van a la medida de los personajes (45 px, unos 27 por metro), y no al revés: a Cris no le gustan ni los personajes agrandados ni el acercamiento. Puerta 56 a 60, mostrador 27, heladera 58, góndola 46, camilla 23, cielorraso 111. En los negocios y el hospital la cámara baja (`Negocios.OJO`) y el piso, el techo y los costados siguen hasta `CERCA`, para que la pantalla quede llena. También la casa de Tunuyán (por dentro y su frente) y la sacristía.

El perro pelea solo (`_ataca()` en `perro.gd`): se tira, agarra de una pierna o del brazo, tironea y los suelta. Mientras lo tiene, el otro no camina ni agarra, y si es el que agarró a Tomero lo ayuda a zafarse. Los dibujos del perro están en `arte/cap5.px.js` y los de los mordidos en `arte/fal.px.js` (`*_perropierna`, `*_perrobrazo`). Sus ladridos y gruñidos son grabaciones de Cris, cortadas en `sonidos/perro-*.ogg`: `ladra` son los normales, `torea` los de gruñido y ladrido, y `grune` el gruñido solo.

Cuando no hay zombies el perro se porta como un perro (pedido de Cris). Para dónde va es un ángulo (`_rumbo`), no solo izquierda o derecha: por eso para volver dobla, y se lo ve de frente (`perro_f`), de atrás (`perro_b`) o medio de costado (`perro_tf`, `perro_tb`). Al llegar afloja del galope al trote y al paso. Cada `perro_antojo` segundos se le ocurre algo: dar vueltas alrededor de Tomero (`_ronda()`), adelantarse y esperarlo, rastrear, sacudirse o invitar a jugar. Las tiras de `probar_cap5.gd` (`ronda`, `adelante`, `vuelve`, `rastrea`, `festeja`) lo muestran cuadro por cuadro.

También piensa por su cuenta (pedido de Cris). A quién ataca sale de `_elige()`: primero el que agarró a Tomero o a Clara, después el que viene por la espalda; al que Tomero ya apunta se lo deja a él. Si lo voltean tres veces queda rengo, se queda atrás y no ataca salvo para salvar a alguien; se repone con el tiempo o si lo acarician. Lo que puede mostrar sale de `tesoros()` de cada planta (cosas, puertas y lo que hay entre las bolsas de `ESCONDITES`, que solo encuentra él). El botón del perro (`F` en la compu) cambia según lo que pasa: `orden()`. `partida.confianza` va de 0 a 1 y hace que obedezca antes, ataque más seguido y se anime a más.

**Los modelos completos en 3D** (la plantilla de Cris, 13 autos y 4 micros) están en `herramientas/autos3d/`, en metros. En las calles van sus calcos (`autos.py`). `taller.py` arma la chapa a partir del contorno, los anchos y el hombro, abre ventanillas y pasarruedas y apoya encima vidrios, faros, molduras y paragolpes; `armado.py` trae las piezas que comparten; `fichas.py` tiene un auto por función y `micros.py` los cuatro micros. `hace.py carpeta nombre giros…` lo arma en Blender y lo dibuja en pixel art desde cada ángulo con `retrato.py` (con `GUARDA=carpeta` deja también el `.blend`), y `lamina.py` junta las láminas y los GIF. Sin marcas ni nombres de empresa.

## Capítulo 6

"Mateo 27:52-53": Josefa y Espe. Son dos plantas, `centro.gd` y `basilica.gd`, que heredan de `cap6.gd`, y este de `cap5.gd` (tandas, gente, guardado); `partida.c6` dice por dónde va la historia. Las modela `herramientas/modelar_cap6.py`; los personajes salen de `arte/cap6.px.js` y `arte/josefa6.px.js` (`tools/arte/cap6.sh`); los diálogos están en `datos/dialogos-cap6.json` y pasan a `datos/cap6.json` con `herramientas/preparar_cap6.py`. La basílica está copiada de las fotos de Cris: la fachada rosada en su esquina (`fachada()`) y la nave con los pilares, el púlpito y el retablo (`basilica()`). Está en la esquina de Necochea, a siete escalones de la vereda, como en la foto de Cris. Para llegar, el camino va doblando de a poco hacia el fondo desde antes de Necochea y termina de frente a la puerta (`_camino()` y `_sube()` en `centro.gd`, idea de Cris): Josefa se queda en su plano y lo que se corre es la calle entera, así que la cámara avanza y sube con ella. En ese trayecto la cámara baja (`MIRA_DE_ABAJO`) para que la iglesia se vea más grande, y el horizonte del cielo baja con ella, sin saltos. Adentro la cámara baja (`baja_ojo()`) para que se vea el retablo. Licencias: el retablo mira a la cámara (en la iglesia está al fondo de la nave), y las ventanas van más bajas. La sacristía y el patio con su campana son inventados. El cuadro de la sacristía es el que mandó Cris (las ruinas de San Francisco después del terremoto de 1861), con el sol pintado de verde: `arte/cuadro-1861.png` de cerca y `arte/cuadro-1861-chico.png`, en la raíz, para la pared.

La cuadra que lleva a la basílica es Av. España, copiada de 13 capturas de Cris (`herramientas/espana.py`, un edificio por función): 1234, 1256 a 1282, Gutiérrez, 1312, 1334, 1364 y Necochea, en el orden de verdad (corregido por Cris el 27/12/2026): entre la torre del 1334 y el banco del 1364 va la sucursal chica (`sucursal()`), y el banco es más largo, con el mismo paño repetido ocho veces. La usan el Centro del 6 y la calle del 5, donde además está el hotel del 1231 (en la ciudad queda en la vereda de enfrente). Licencias: el edificio Gómez, el gremio (`gremial()`) y el Súper Express están en esa cuadra, y los nombres de hoteles, bancos y negocios son inventados. Fotos: `probar_cap6.gd` y `probar_cap5.gd`, modo `espana`; `cuadra`, en `probar_cap6.gd`, saca las tiras para armar la avenida entera en una imagen.

El Centro mira al oeste: atrás está la cordillera. En la nave las paredes del costado son ciegas y la luz entra de arriba, por los ventanales de la fachada (idea de Cris): cae en diagonal a lo largo de la nave (`fachada()` en `luz.gdshaderinc`, con `uFach`; `VENTANALES` y `LUZ_VA` en `basilica.gd`) y no depende de dónde esté Josefa; empieza a anochecer cuando salen de la sacristía y sigue mientras pregunta por Clara (`_noche`, `ANOCHECE`): de la tarde al sol bajo, al violeta y a la noche.

Al entrar, el fraile les ofrece descansar: duermen en las frazadas de la sacristía (`_se_acuestan()`), y ahí se guarda la partida en `user://basilica.json`. Es una por capítulo (`CAMAS` en `juego.gd`): no pisa la del campamento de Tomero, y en la portada aparece VOLVER A LA BASÍLICA. Después hay que preguntarles a tres por Clara, y el fraile viene a pedir ayuda para cerrar y trabar la puerta principal.

La iglesia de afuera es un solo modelo entero, `herramientas/basilica3d.py`, copiado de las fotos de Cris: el pórtico con arcos adelante y al costado, los cuerpos lisos de atrás y la pared de Necochea con sus contrafuertes y la puerta. Se usa de frente en `fachada()` y girado en `costado_por_necochea()`; corriendo el archivo solo (`basilica3d.py carpeta`) saca láminas de día y el `.blend`.

De la sacristía se sale a Necochea (`va_por` 20 de `centro.gd`): el costado de la iglesia se ve de lado hasta la esquina con España. No hay música ni nadie en la calle, porque todos entraron por la puerta principal.

La horda (`_resisten()` en `basilica.gd`): entra solo por la puerta principal, que se traba con tres bancos (van uno contra otro; `_apoyan()` y `_empujan()` llevan los cuerpos y el banco juntos, para que las manos de Josefa y del fraile no se despeguen, y `apoyo()` dice dónde van); su aguante (`_aguanta`, la barra de la derecha) baja con los golpes. Con el cuerpo se la sostiene (`_sostiene()`), pero cada vez rinde menos, y tarde o temprano cede (`horda_rompe`). Desde ahí entran dos tandas: `horda`, los que pelean (`horda_juntos`), y `atras`, que llenan la nave por atrás de los bancos y no pelean (`Enemigo.de_relleno`, `horda_atras`). `_lleno` dice cuánto se llenó, y con eso sube la música (`_cuanta_musica()`, hasta `horda_musica`); lo más alto es cuando Josefa sale a tocar la campana. El fraile, el muchacho y el vecino no se van nunca (`Peleador.firme`) y pelean al lado de ella (`_la_cubren()`). Los números están en "Capítulo 6" de `scripts/ajustes.gd`. La lluvia es la grabación de Cris; los golpes, la madera, el banco y el murmullo son provisorios, hechos por código.

Cuando ya no se puede más, el fraile dice lo de la campana y Josefa le da la pistola en un momento aparte (`_toma_padre()` y `_le_da_la_pistola()`; `hud.cada_linea` evita que los toques de la pelea salteen lo que dicen). Ella sigue con el revólver, también en el Cap. 7. Mientras Josefa ayuda con la puerta, Espe no la sigue: está con los demás contra el altar, corre con ellos a la sacristía y ahí la encuentra Josefa (`CON_LOS_DEMAS`). Los demás salen por la puerta del costado y Espe se queda a esperarla (`_espe_espera()`); a la sacristía no entra ninguno. La campana lleva `tirones` tirones y después no suena más (las que oye Tomero en el Cap. 5 son otras: `campanadas`). Los tiros del fraile van contados, ocho (`_los_tiros()`, según `tiros_fraile`): dos en la nave, tres mientras Josefa cruza la sacristía y los últimos entre una campanada y la otra (`tiro_tras_campana`); `Sonido.despeja()` baja la música y la campana para que se oigan. Cuando no tira más, la música casi se corta. Si Josefa se demora en la nave, los del fondo se le vienen encima (`_se_adelanta()`, `horda_demora`). Qué pasó con el fraile no se dice.

## Capítulo 7

**El que se juega es el de `iso_cap7/`, con la historia nueva de Cris (31/12/2026).** Lo que sigue describe el de costado, que se abre con `?costado`.

"El encuentro": se cruzan Tomero (con el perro y Clara) y Josefa (con Espe) en la peatonal San Martín, y se elige con quién jugarlo (`partida.con_quien`). Es una sola planta, `encuentro.gd`, que hereda de `cap6.gd`; `partida.c7` dice por dónde va la historia. La modela `herramientas/modelar_cap7.py`; los dibujos salen de `arte/maquinas.px.js`, `arte/cap7.px.js` y `arte/espe7.px.js` (`tools/arte/cap7.sh`), los drones de `herramientas/invasores.py`, y los diálogos (`datos/dialogos-cap7.json`) y los sonidos pasan por `herramientas/preparar_cap7.py`.

La nave nodriza y los drones copian los diseños de Cris (`herramientas/invasores.py`). La nave está en la montaña, es parte de la trama: se la ve solo desde el Valle de Uco (Caps. 1 y 2, `NAVE_*` en `aerodromo.gd`), derecha y de costado. Desde el centro no se ve: Cris la hizo sacar del Cap. 7.

El que no se maneja lo lleva `companero.gd`: es el otro protagonista de verdad, con su propia `Partida` y toques inventados, así que tira, lo agarran y se defiende igual que cuando se lo juega. Los enemigos nuevos son `dron.gd` (avisa con la luz, se tira y, si le erra, queda un rato abajo) y `mecatronico.gd` (solo el FAL o la escopeta de cerca le abren la coraza; abierto, cualquier tiro adentro lo lastima). La garra se esquiva corriéndose o cuerpo a tierra; el pisotón, saltando. Los números están en "Capítulo 7" de `scripts/ajustes.gd`. Los sonidos del dron, el mecatrónico y la nave son provisorios, hechos por código.

## Tunuyán, la misión escondida

**El que se juega es el de vista isométrica, en `iso/` (ver `iso/README.md`).** Lo que sigue describe el de costado, con la misma historia: se abre con `?costado` en la dirección.

Es un desvío del Cap. 2, sin número: la avioneta pregunta ¿ADÓNDE VAS? solo si en el Cap. 1 se llevó el mapa de los vecinos. Si elige Tunuyán, sigue acá en vez del Cap. 3, y al volver sigue el 3 donde estaba. Adentro del código es el capítulo 8. En CAPÍTULOS aparece como `???` hasta que se llega una vez (`historia.tunuyan_visto`). Los diálogos están en `datos/dialogos-tunuyan.json` y pasan a `datos/cap8.json` con `herramientas/preparar_tunuyan.py`, que también arma las hojas y hace los sonidos (provisorios). Los lugares salen de `herramientas/modelar_tunuyan.py pueblo|casa` (Blender) y los dibujos, de `tools/arte/tunuyan.sh`.

- `scripts/pueblo.gd`: el aterrizaje, los animales secos, el caballo (si se le corre, se aparta), el campo para recorrerlo y, al final, la avioneta que sale. No es una carrera: se va por donde uno quiera, a caballo o a pie, y a la casa se llega cuando se quiere.
  - Los lugares están en `LUGARES` (la Difunta Correa, el bebedero, el puesto con el puestero en el techo, el almacén, la plaza, la tropilla y la casa). Al llegar a uno sale su nombre, se guarda la partida y, si lo alcanzan, se sigue desde ahí (`visto.tuDonde`). La barra de arriba muestra dónde está y cuáles ya encontró. Lo que se puede hacer en cada uno, en `lugares()`.
  - Los poseídos (`HAY`) son dibujos mientras va a caballo y pasan a ser `Poseido` de verdad al bajarse (`_a_pie`, `_a_caballo`). La manada de la plaza no mira, oye (`_oye_la_manada`): el paso no la despierta, el trote de a poco, el galope enseguida y un tiro de una (`manada_tiro`). Persigue para los dos lados y se la deja atrás a `manada_pierde` píxeles.
  - Lo tirado en el camino (`ESTORBOS`) no frena ni hay que saltarlo: el caballo lo rodea (`_rodea`).
  - El control del caballo: la palanca se mide hacia donde mira. Según cuánto se corre va al paso, al trote o al galope (`caballo_paso`, `caballo_trote`, `caballo_max`); al soltarla se para solo (`caballo_afloja`); para el otro lado frena resbalando (`caballo_frena`) y después pega la media vuelta (`caballo_vuelta`), así que el camino se anda para los dos lados. Arriba y abajo lo llevan a lo ancho del camino (`caballo_ancho`). El botón de salto (Espacio) salta; parado, se levanta de manos y voltea al que tenga adelante. BAJAR (Q) lo deja donde sea, y a pie SILBAR (F) lo llama. Yendo hacia la casa gira hacia la cámara y volviendo gira hacia el fondo: dos vueltas seguidas son un círculo.
  - El dibujo del tranco sale de lo que avanza (`TRANCO`, igual al largo de la pisada de `arte/caballo.px.js`): si se cambia uno, hay que cambiar el otro o las patas patinan. Los cascos suenan cuando pisa cada pata (`PISADAS`). Los sonidos del caballo son grabaciones de Cris: del paso y del trote se usa un casco por toma, y del galope la pisada entera (`GRABADOS` en `preparar_tunuyan.py`; se rehacen con `grabados carpeta`). Resopla cuando está quieto, relincha si se lo frena al galope y, de noche en la casa, se asusta (`caballo_se_asusta`).
  - Parado se entretiene solo (`_se_entretiene` en `tunuyan.gd`): baja la cabeza y resopla, cabecea o mira al costado.
  - `arte/caballo.px.js` arma el caballo con volúmenes y lo mira desde el ángulo que haga falta, por eso la media vuelta es el mismo caballo. Las poses están en `ANDA`; copiadas de las fotos y los GIF de Cris: el pelaje, el recado, el paso, el galope y el salto. `preparar_tunuyan.py` le saca el aire a cada cuadro (por eso tienen dos números más).
- `scripts/casa.gd`: la tarde (`tarde_dura` segundos para juntar tablas, leña, agua y comida, de a una cosa; el vecino clava las suyas), la cena, la manada (tres entradas, el fuego y lo que se tapó) y la mañana. Lo juntado queda en `partida.visto.tuCasa`. Si lo alcanzan de noche, vuelve con una tabla y leña más.
- En el Cap. 5, si estuvo, Tomero llega con los cartuchos que le dieron y lo dice (`tuPromesa`).

Los números están en "Tunuyán" de `scripts/ajustes.gd`.

## Probar

Juegan solos, con toques simulados, y dicen "todo bien" o qué falló: `godot --headless --path . --fixed-fps 60 -s herramientas/ARCHIVO -- MODO`

- `jugar_menu.gd -- menu`: la portada, el paso entre capítulos y CONTINUAR.
- `jugar_cap1.gd`: `todo`, `ente`, `olas`, `morir`. `jugar_cap2.gd`: `N`, `NM` (con el mapa, elige la Ciudad), `S`, `caer`, `morir`, `volarN`, `volarS`.
- `jugar_cuerpos.gd -- cuerpos`: los siete poseídos animados en 3D, uno por uno, con Josefa. Con `agarres carpeta` guarda fotos de cada agarre para ver que las manos caigan donde van.
- `jugar.gd` (pisos 7 y 6): sin modo, `punos`, `empuje`, `empujepunos`, `morir`, `solo`, `seis`, `seispunos`, `seismorir`. `jugar_cap4.gd`: `cinco`, `bajada`, `bajadamal`, `bajadamuere`, `hall`, `solaespe`. `jugar_cap5.gd`: `campamento`, `viaje`, `viajemal`, `calle`, `negocios`, `perro`, `pasea`, `companero`, `hospital`, `vuelta`, `campana`, `morir`, `ruido`, `rafaga`. `jugar_cap6.gd`: `centro6`, `iglesia6`, `horda6`, `quieta6`, `campana6`, `salida6`, `morir6`. `jugar_cap7.gd` (`t` con Tomero, `j` con Josefa): `cruce7t`, `cruce7j`, `drones7t`, `drones7j`, `jefe7t`, `jefe7j`, `final7t`, `final7j`, `quieto7`, `morir7`. `jugar_tunuyan.gd`: `caballo8`, `vuelve8`, `campo8`, `directo8`, `manada8`, `parado8`, `tarde8`, `nada8`, `noche8`, `quieto8`, `alba8`, `guarda8`, `menu8`. `jugar_rodeo.gd` (la pelea contra varios): `reglas`, `prueba`, `caidas`, `tiros`, `piernas`, y con cuántas veces y una semilla, `loco`, `antes`, `piensa`, `distraido`, `empuja`, `quieto`; dice quién gana y cuánto tarda. `jugar_asedio.gd` (la horda del edificio): `nada`, `pinias`, `piensa`, `tira`, `corre`, `invicto`, y una semilla; dice cuándo suenan las campanas y con cuánta vida llegan. `probar_rodeo.gd` le saca fotos. Si se corren varias a la vez, cada una necesita su `XDG_DATA_HOME`, porque comparten la partida guardada.

- `probar_voces.gd` (sin modo): que ningún poseído suene a caballo, que cada tipo tenga varias voces y varias muertes, y que no se repita la misma seguida.

Las voces de los poseídos salen de las grabaciones de Cris y se arman en `VOCES`, en `herramientas/grabar_sonidos.js`: `grune`, `grune-mujer`, `gordo` y `nelida`, y al morir `muere`, `muere-mujer`, `muere-gordo` y `muere-nelida`. Quién usa cada una está en `VOZ` y `MUERE`, en el `scripts/sonidos.gd` de cada motor isométrico; se piden con `voz()` y `muere()`, no con `toca()`. `bufido` es del caballo, solo para Tunuyán.

Fotos: `godot --path . -s herramientas/probar_portada.gd -- carpeta` (y `probar_cap1.gd`, `probar_cap2.gd`, `probar_cap5.gd`, `probar_cap6.gd`, `probar_tunuyan.gd`, `probar_cielo.gd`, `probar.gd`).

## Exportar

`GODOT=godot sh herramientas/exportar_web.sh` y copiar `salida/web/` a `godot/`, en la raíz.

Se baja por partes. `herramientas/reparte.py` separa lo que exporta Godot: `datos.wasm` (el programa y la portada), una parte por carpeta isométrica (`iso_valle.wasm`...), `sonidos.wasm` (los que usan todos), los sonidos y músicas de algunos capítulos (`musica1` y `musica2`, las de los Caps. 1 y 2, `camino`, `volar`, `miedo`, `ramirez`, `sonidos5`, `sonidos6`, `tunuyan`) y lo que se ve de costado (`comun`, `zombies`, `josefa`, `horda` y `cap1` a `cap8`; el 8 es Tunuyán), que solo se baja con `?costado`. `sonidos7` y `mecatronico` son del Cap. 7. En `DE_CADA`, lo de costado lleva 20 más el número (`DE_COSTADO`). `DE_CADA`, en `scripts/paquetes.gd`, dice qué usa cada capítulo y las pide en la web: primero lo que hace falta y, mientras se juega uno, lo del que sigue. En el menú bajan la partida guardada y el Cap. 1.

- Lo que está en una de esas partes se trae con `load()` recién al armar el lugar, nunca con `preload()`: el programa se abre antes de que llegue. Un dibujo o una música nueva se anota en `PARTES`, en `reparte.py`; si no, queda en `datos.wasm`.
- Para jugar en la compu solo con lo que se baja: `PAQUETES=salida/web godot --headless --path OTRA --main-pack salida/web/datos.wasm -s res://herramientas/jugar_cap1.gd -- todo`, donde OTRA es una carpeta que solo tiene una copia de `herramientas/`. Si falta algo en una parte, da error.
- Todo se comprime sin pérdida: las texturas en `project.godot`, las mallas con `herramientas/aprieta.gd`. En las hojas de personajes `fix_alpha_border` va apagado, porque se leen píxel por píxel y ese borde invisible pesaba 6 MB.
`probar_puente.js` y `probar_entrada.js` prueban el piso 7 adentro de `js.html`, que lo sigue usando.

## Las esquinas de Av. España (Centro del Cap. 6)

Las cuadras, de sur a norte: Gómez, el gremio, Súper Express, ex Banco Hipotecario (`hipotecario()` en `espana.py`: el frente va en diagonal, metido hacia adentro, con dos alas y una placita; la vereda sigue recta), Gutiérrez, hotel, la torre de ladrillo, la sucursal chica, el banco de piedra, Necochea y la basílica. Las calles que cruzan son calles de verdad hasta z 2500 (`cruza()`): calzada, cordones, senda, autos, motos, árboles y faroles. Dónde están los cordones: `GUT, NEC, SUR` en `centro()` y `CRUCES` en `centro.gd`, donde la bruma se corre para que se vea el fondo. Frente al banco la cámara baja (`BAJA_BANCO`), como en la basílica. La lluvia es la grabación de Cris: `python3 herramientas/preparar_cap6.py lluvia ruta.mp3`; el volumen, `lluvia_vol`.

## El centro de los Caps. 5, 6 y 7

Los tres se arman con las mismas piezas de `herramientas/espana.py`: `edificio()` (un frente con sus pisos, balcones, toldo y cartel; estilos `casona`, `sesenta`, `ladrillo` y `deco`), `suelo_del_centro()` (calzada, cuneta de piedra bola y vereda, con los huecos de las esquinas), `cruza()` (la calle que cruza, o la Peatonal si lleva `losa`), `platano_alto()`, `semaforo()` y `lamparon()`. Los nombres de los negocios son inventados. Las calles que cruzan se dicen dos veces y tienen que coincidir: en el modelo (`CRUZAN` en `calle()`, `CALLE` en `encuentro()`) y en `CRUCES` de `calle.gd`, `centro.gd` y `encuentro.gd`; ahí `cap5.gd` corre la bruma (`_cruce()`). La calle del Cap. 5 mira al norte: al fondo no va la cordillera. Fotos: `probar_cap5.gd -- carpeta centro`.

## Las cinco técnicas de luz

Reflejos, oclusión ambiental, relieve, ruido procedural y sombras suaves (idea de Cris), en las calles del centro de los Caps. 5, 6 y 7: `scripts/tecnicas.gd`, `shaders/tecnicas.gdshaderinc`, `mundo_tecnicas.gdshader` y `final_tecnicas.gdshader`. Cada lugar dice si las lleva con `tecnicas()` (ver `cap5.gd`); en el 5 los charcos aparecen a medida que llueve. Todo va al tamaño de píxel del dibujo, en pocos tonos (`pocos()`) y pasa por la paleta de la escena: lo único suave es la luz. Cuánto se aclaran los frentes y cuánto oscurecen los rincones: `fachadas_claras` y `oclusion` en `ajustes.gd`.
Hay dos niveles: completa (PC) y liviana (celu, o `-- liviana`). Si el juego anda lento, `_calidad()` baja de completa a liviana, después las apaga y recién después baja la resolución. Sin técnicas, para comparar: `-- tecnicas=no` o `?tecnicas=no`; de a una, `-- tecnicas=reflejo,oclusion`; `tecnicas=si` las deja puestas aunque ande lento.
La luna de borde blando es otro mapa, `arte/luz-NOMBRE-suave.png`: si cambia el modelo hay que rehacerlo con `SOL=.14 MUESTRAS=48 python herramientas/modelar_cap5.py calle` (o `modelar_cap6.py centro`, `modelar_cap7.py encuentro`) y correr `aligera.py`. Fotos: `probar_tecnicas.gd`.
