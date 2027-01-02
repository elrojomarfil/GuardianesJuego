# El Cap. 5, "Campamento Gambarte", en vista isométrica

Es lo que se juega: Cris dio el OK para publicarlo el 2026-12-30. El de costado sigue entero y se abre con `?costado` en la dirección. Cómo está unido al resto del juego: "Los capítulos en vista isométrica", en el README de `src/godot-piso7/`.

## Qué tiene

La camioneta chocada, la plazoleta con la pérgola, San Juan, las dos cuadras de Alem hasta Salta, la esquina de Salta donde los voluntarios se quedan peleando, la reja, el portero y la entrada. Se entra al almacén de suelas; el kiosco y el diario son opcionales. Los diálogos son los del capítulo, en `datos/dialogos.json`; los que nombraban al perro no están.

**De verdad:** el trazado y las medidas de las calles, los lugares ya decididos por Cris y el Hospital Central: el lugar y el ancho salen del contorno del mapa (la entrada está en x 294, no en los consultorios de x 208), y las formas, de sus cinco fotos (cuerpo del medio con cuatro aletas, torres curvas, alas, alero con las letras, rampa, escalera, helipuerto, fuente); los altos, los senderos y los árboles son aproximados. **Inventado:** casi todos los demás frentes. **Propuesta, sin confirmar:** que lleve la escopeta y el FAL y se cambie tocando el dibujo del arma, que los voluntarios no mueran, dónde aparecen los zombies, las balas y la vista de lejos del hospital.

## Sigilo y zombies con peso en la calle

La escena usa `iso_sigilo/scripts/juego_cap5.gd`, que hereda de este `juego.gd`: en Alem los zombies son los de `iso_sigilo/` y cada uno está en algo (`TAREAS`, en `historia_cap5.gd`). Los Caps. 7 a 11 usan las clases de acá, sin sigilo. Los voluntarios se agachan con Tomero (`imita`, en `companero.gd`). Pruebas: `sigilo` y `tramos` (fotos).

## Cómo se corre

- Desde `src/godot-piso7/`: `godot --path . iso_cap5/juego.tscn` lo abre solo, con un menú para empezar en cada parte.
- Teclado: WASD, SHIFT corre, sostener X apunta y al soltar tira, Z se arrepiente; clic derecho apunta, clic tira o golpea, ESPACIO empuja, E acción, C agacharse, R cambia de arma, V o la rueda acercan la cámara, P pausa, M silencio. Teléfono: sostener TIRAR, la palanca izquierda lleva la mira, al soltar dispara; tocar el arma la cambia; la lupa acerca la cámara.
- Pruebas: `xvfb-run -a godot --path . --audio-driver Dummy --fixed-fps 60 --resolution 1280x720 -s iso_cap5/herramientas/probar.gd -- final /tmp/f` (también `recorrido`, `torpes`, `suelas`, `hospital`, `dedos`, `muere`, `entrada`, `jardin`, `signos`, `corrido`, `musica`). Juegan con teclas, mouse o dedos.
- Fotos de la calle sin juego: `herramientas/mirar.gd`.

## Cómo se rehace

Python con bpy, numpy, scipy, shapely, scikit-image y Pillow, desde `herramientas/`: `arte.py` (texturas; `arte.py hospital` rehace solo las del hospital), `autos.py`, `camioneta.py`, `gente.py`, `vecinos.py`, `gente5.py` (voluntarios, soldado, portero y Tomero con el FAL), `perro.py` y `ciudad.py` (calle, frentes, plazoleta, hospital, choques y luces; `MUESTRAS=48` hornea mejor la sombra de los rincones). Los números de juego están en `scripts/ajustes.gd`; la historia, en `scripts/historia.gd`.

Datos de las calles: © colaboradores de OpenStreetMap, Microsoft y Google, por Overture Maps (ODbL).

## El hospital por dentro
- `juego.gd` tiene dos lugares, `ciudad` (Mundo) y `hospi` (Adentro, que hereda de Mundo), y una historia para cada uno. `_pasa_a()` cambia dibujo, luz, material de los cuerpos e historia; `a_otra_parte()` sigue la partida con lo que Tomero lleva encima. El hospital se arma recién la primera vez que se entra.
- La luz, las paredes que se bajan y "solo se ve lo que él alcanza a ver" son los del piso 7 isométrico (`iso_edificio/`): `scripts/adentro.gd` y `shaders/dentro/`. Tomero no tiene linterna; los faroles están en `Adentro.FAROLES`.
- El plano está en `herramientas/hospital.py` (texturas en `dentro_arte.py`): deja modelo, capas, planta y `datos/hospital.json`. La gente, en `gente_hospital.py`. El jefe, en `forense.py`.
- `historia_hospital.gd`: la historia; `forense.gd`: la pelea; los números, en `ajustes.gd` (`FORENSE_`).
- **La cinemática de El Forense** (pedido de Cris, 2027-01-01): `cinematica.gd`, la primera vez que se entra a la morgue. El video (`video/forense.ogv`, Theora 1280x536, sin audio) y las músicas (`musica/cinematica-forense.ogg`, `cajones.ogg` y `forense.ogg`, que se siguen sin corte) van en el paquete `morgue`. El grito es `Iso5Forense.grita`. Prueba: `cine`.
- **El Forense** (pedido de Cris, 2027-01-01: "algo así como un forense mutante", sin lámparas ni nada extra, con las garras y los dientes del pecho cortos) reemplaza al Conglomerado, que queda en la versión de costado. Pelea: el mazazo se esquiva agachado (pedido anterior de Cris), la garra al ras del piso agarra, y solo lo lastima del todo lo que le entra por la boca del pecho. Al modelo le va en UV y UV2 dónde estaba cada punto con el cuerpo quieto, y `cuerpo.gdshader` calcula con eso la piel y la tela; `brasa` prende el pecho. `_cara()` lo gira un poco hacia la cámara para que se le vea. Propuesta nuestra: las cinco tandas, que ruja y se apure con poco más de la mitad de la vida, y que ya no se despeguen los tres, porque ese lugar lo ocupan los de los cajones.
- **Los cajones de la morgue** (pedido de Cris, 2027-01-01: zombies que salen de los cajones de la pared, y que primero se vean las manos y los brazos): seis cajones cerrados se abren en la pelea con el jefe, tres al empezar y tres cuando le queda un tercio de la vida. `_asoman_las_manos()` en `historia_hospital.gd` es la escena de la primera vez; si se vuelve a empezar la pelea, se abren sin escena. Cada uno es un `IsoSDelCajon` (`iso_sigilo/scripts/del_cajon.gd`); cuánto están los brazos solos y cuánto aguantan, en `CAJON_*` de `iso_sigilo/scripts/ajustes.gd`; las animaciones `cajon*`, en `iso_sigilo/herramientas/gente.py`; cuáles se abren, en `SALEN` de `hospital.py`. No dependen del modelo del jefe. **Propuesta, sin confirmar:** que sean seis, que caigan cuando cae el jefe, que el brazo rasguñe al que pasa pegado a la pared y la frase "Los cajones no estaban vacíos."
- Pruebas: `cajones`, `interior` (de la puerta a Clara), `jefe_solo`, `jefe_torpe` (cuatro peleas errándole), `pared_lenta` (el mazazo contra la pared a 20 cuadros por segundo), `clara`. Fotos: `herramientas/ver.gd`.
- Ojo: una textura que se carga adentro de `_draw()` sin guardarla sale blanca; y un `var` después de un lambda en la misma línea queda adentro del lambda.

## El final: la despedida en la puerta del hospital

- El capítulo termina al salir del hospital (Cris, 2026-12-31). Tomero sale con Clara, y los voluntarios están en la calle con dos autos y la bolsa que les dio el médico. Se despiden (`c5Despedida`), los autos se van y ellos dos salen caminando para el Centro.
- `scripts/despedida.gd`: los autos, dónde espera cada uno, a qué puerta sube y los tiempos. Lo arranca `_sale_con_clara()` de `historia.gd` (`va` 30, punto de partida 5).
- De Cris: que termine ahí, que Tomero se separe de los voluntarios y que ellos vayan en dos autos. **Propuesta, sin confirmar:** los diálogos, que Clara cuente cómo está vestida Espe (así los voluntarios la reconocen cuando la crucen) y que no haya zombies en esa cuadra.
- Una partida guardada en la vuelta de antes sigue desde la puerta del hospital (`_al_final()` en `juego.gd`).
- Pruebas: `despedida`, `despedida_lejos` y `cierre` (desde que aparece Clara, adentro, hasta el final).

## GUARDADO para el Cap. 7: la vuelta, Garibaldi y el edificio Gómez

Ya no se juega en el capítulo. Está entero y se abre desde el menú de la escena sola (las entradas GUARDADO; puntos 7, 20 y 21). Ojo: las campanas eran las que toca Josefa al final del Cap. 6, en el mismo momento.


- El edificio Gómez real está en Garibaldi 7 y San Martín: del hospital son unos 800 metros, casi cuatro minutos corriendo. La muestra camina del hospital a la esquina de Salta, corta con un fundido y sigue en las dos últimas cuadras de Garibaldi (215 m). Qué hacer con el resto es decisión de Cris.
- `herramientas/garibaldi.py` usa las piezas de `ciudad.py` y guarda lo suyo con `-garibaldi`. El mundo está girado 180 grados (x hacia el oeste, z hacia el norte) para que la vereda del Gómez quede de frente a la cámara. Los techos de atrás salen de `garibaldi-fondo.json` (contornos reales) y se ven solo con la cámara de lejos.
- Sumar otro lugar: un `herramientas/<lugar>.py` con su `SUF`, una historia, y una entrada en `PARTES` y en `_arma_calle()` de `juego.gd`.
- `historia_vuelta.gd`: la cuadra, la vecina, el vecino que se suma, la torre, la horda (`ASEDIO_*` en `ajustes.gd`) y las campanas de San Francisco. `lluvia.gd`: la llovizna.
- Clara va con Tomero, tiene cuatro corazones, se cura sola si la dejan tranquila y si cae se pierde.
- Pruebas: `salida` (con `va` 35), `vuelta`, `gomez`, `rendido`.

## El campamento Gambarte

- `herramientas/gambarte.py`: el estadio con las medidas y el lugar del mapa (Overture Maps, que incluye OpenStreetMap; © colaboradores de OpenStreetMap), y los frentes que ya estaban modelados en el Cap. 5 de costado: la platea con TOMBA, el codo, GODOY CRUZ en la popular, los palcos, el cartel y el tanque. El mundo está girado 11,4 grados para que la cancha quede derecha; el origen es el medio de la cancha. Guarda con `-gambarte`. Las carpas, los catres y la gente son inventados, según el Cap. 5 publicado.
- `historia_campamento.gd` sigue `src/godot-piso7/scripts/campamento.gd`: la enfermera (descansar o dar una mano), la lona, la camilla, la médica, el FAL y la camioneta. Es un lugar seguro (`segura()`): no hay zombies ni se tira, y queda un solo botón.
- La llegada: una vuelta con perspectiva (`vuelo()`), la única vez que la cámara mira derecho, para que se vean las tribunas y la cordillera (`shaders/atardecer.gdshader`, con el relieve real del juego publicado). Se saltea con un toque.
- Anochece mientras se camina (`hora()` en `mundo.gd`).
- La cama cura y guarda en el dispositivo (`user://iso-cama.cfg`); el menú suma SEGUIR DESDE LA CAMA.
- Lo que se lleva entre dos (la lona y la camilla) se deja solo al llegar. Una flecha marca adónde va (`destino()` en la historia, `_adonde()` en `hud.gd`), en el borde de la pantalla si no se ve. La lona se puede dejar de cualquier lado del armazón (`LLEGA`).
- Pruebas: `campamento`, `cama`, `lona` (la deja desde cada lado), `dedos_campo`. Fotos: `herramientas/ver.gd` con `vuelo` para la llegada.

## La Costanera

- El tramo es el real, de Brasil y Berutti a Morón (565 metros), del mapa (OpenStreetMap vía Overture Maps), enderezado: `x` son los metros de recorrido y `z` lo corrido hacia el este. Quedan en su lugar el canal Cacique Guaymallén, los tres cruces con puente y semáforo, la lateral y la plaza. Los frentes son inventados, con los rubros que hay de verdad. El resto del viaje (unos 3 km) se corta con un fundido.
- `herramientas/costanera.py` hace el lugar; `estorbos.py`, lo que está tirado en la calle.
- `historia_viaje.gd`: se maneja con la palanca (arriba y abajo cambia de lado, izquierda frena, derecha acelera) y un solo botón, TIRAR. `VIAJE_*` en `ajustes.gd`. Si nadie toca nada, la camioneta se rompe, cuesta una vida y la historia sigue.

## El choque

- `asalto.gd`: la llegada por Primitivo de la Reta, el cuadrúpedo que corre al lado, se adelanta y cruza, el atropello y el árbol de la plazoleta, todo seguido, con los tiempos de `src/godot-piso7/scripts/asalto.gd` (los marca `sonidos/miedo-fx.ogg`). `CAMINO` es por dónde viene la camioneta y `CORRE`, por dónde corre él. `camioneta.gd` es la camioneta andando, la misma del viaje.
- La cámara va abierta mientras vienen y se cierra en el golpe. La baranda entera y la rota son dos objetos del modelo (`baranda`, `escombro`).
- `herramientas/bordo.py` hace el cuadrúpedo: el modelo de Ramírez con la ropa bordó.
- Los frentes de Reta son inventados, con los rubros y los lotes del mapa.
- `probar.gd -- todo` juega el capítulo entero de una sentada (unos veinte minutos de juego).

## Los signos

Iguales a los de Tunuyán: "?" si oyó algo (estado `duda`: va adonde sonó, mira y se calma) y "!" cuando ve a Tomero o a alguno de los que van con él. Los que aparecen ya persiguiéndolo (`viene()`) no llevan. Con la lupa, la flecha del borde lleva el mismo signo. `signo()` en `scripts/poseido.gd`, `_signos()` en `scripts/hud.gd`.

## El perro

**En este capítulo ya no aparece**: Cris lo pasó al camino al Centro (31/12/2026), que es el Cap. 7. El código sigue acá porque los Caps. 7 y 8 heredan de este: `con_perro` (en `scripts/juego.gd`) lo prende. Los casos `perro`, `sinperro`, `rescate` y `ordenes` de `probar.gd` lo prueban con `con_perro`. De costado (`?costado`) sigue como antes.

- El rescate: seis poseídos (`RONDA` en `scripts/historia.gd`) lo rodean frente al kiosco, en estado `acosa`. Se le tiran de a uno. La mitad se da vuelta con el primer tiro; los tercos, cuando Tomero se acerca o sigue tirando. Los voluntarios no se meten hasta que se dan vuelta. Cuando no queda ninguno encima, el perro pelea (`defiende`); al terminar viene, Tomero lo acaricia y le pone el nombre.
- Las órdenes siguen el Cap. 5 de costado: un solo botón que cambia (`orden()` en `scripts/perro.gd`): ATACÁ si hay a quién, VENÍ si está lejos u ocupado, MIMO si Tomero está quieto y sin peligro, BUSCÁ si no. `confianza` sube con los mimos y con lo que encuentra: obedece antes y muerde más seguido.
- Es un criollo caramelo, mediano tirando a grande (pedido de Cris, 2/1/2027, con dos fotos; antes era chocolate, chico y de pelo largo). Sale de `herramientas/perro.py`: una sola piel sobre 32 huesos encadenados (columna, cuello, mandíbula, orejas, cola de cinco tramos y patas de cuatro o cinco). El tamaño es `ESC`; los colores, `MIEL` y los que siguen; cada movimiento es una función en `ANIM`.
- Las patas se calculan desde donde pisan. Al rehacerlo, el script imprime a cuántos metros por segundo va cada paso sin patinar: si cambia, se copia en `PISA`, en `scripts/perro.gd`. Ahí también se dobla el lomo al girar (`_dobla()`) y, si gira parado, da pasos. `tironea` es cuando tiene agarrado a un zombie.
- Los ladridos y gruñidos son los de siempre: las grabaciones de Cris, `sonidos/perro-*.ogg`.
- Lo que muestra sale de `tesoros()` en `scripts/historia.gd`: lo que está a la vista y tres cosas escondidas que solo encuentra él (`ESCONDIDOS`).

## La lupa

Tres vistas, como en Tunuyán (`VISTAS` en `scripts/ajustes.gd`). En la más cercana, para apuntar se abre un paso.

## Hallazgos

- Se juega entera, con mouse y teclado simulados. La versión web abre y empieza en Chromium, en tamaño de computadora y de teléfono.
- Falta medir la fluidez en un teléfono real.
- Los voluntarios de la calle van armados y deciden solos: ver "Los voluntarios" en `iso_sigilo/README.md`.
