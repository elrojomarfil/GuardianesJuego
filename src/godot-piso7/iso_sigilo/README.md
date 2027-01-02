# Sigilo y zombies con peso

Pedido de Cris del 31/12/2026: animaciones más sofisticadas, una dinámica más interesante con los zombies, sigilo, y que se muevan de forma más realista. Empezó como una muestra aparte, en la cuadra del almacén de suelas (`juego.tscn`). Con el OK de Cris del mismo día, lo usan la calle del Cap. 5, la parte de Tomero del Cap. 7, el Cap. 8, el Cap. 9 a pie, partes del Cap. 11 y los Caps. 1 y 2 (`iso_valle`, que tiene su propio Tomero y su propia historia: de acá usa los zombies, lo que ven y oyen, el ahorque, la sangre y el ojo) y, del mismo modo, los pisos 6 y 5 de los Caps. 3 y 4 (`iso_edificio`, con Josefa), la calle del Cap. 6 (`iso_cap6`) y Tunuyán (`iso`).

Todo sale de `iso_cap5/`, sin copiarlo: `scripts/sigilo.gd` hereda de su `juego.gd` y `_crea()` elige las clases de acá. De `sigilo.gd` heredan los que se juegan: `juego.gd` (la muestra, con `historia.gd` y `hud_muestra.gd`) y `juego_cap5.gd` (el Cap. 5, con `historia_cap5.gd`; lo abre `iso_cap5/juego.tscn`), `iso_cap7/scripts/juego_tomero.gd` y `iso_cap8/scripts/juego.gd` (arma su propio `_ready()` y llama a `_arma_sigilo()`). `hay_sigilo()` dice cuándo está prendido.

De Cris: el ruido existe pero no se dibuja; lo que ve cada zombie se marca apenas cuando aparece y después no; tirar cosas, solo en algunos lugares (en el Cap. 5, una botella en la mesa del café); matar por la espalda al que no te vio, y en el celular el botón TIRAR pasa a ser ATACAR. **Propuesta, sin confirmar:** los voluntarios se agachan con Tomero y no los delatan; los que salen de golpe, si venías agachado, salen a buscar sin saber dónde estás; en el Cap. 7, Clara también se agacha, el perro no ladra si vas agachado, y a los que rodean al perro se los puede agarrar por la espalda.

Para llevarlo a otro capítulo: que su juego herede de `sigilo.gd`, o que cree estos zombies con `_crea()`. `pone_a_hacer()` les da una tarea a cada uno. `IsoSPoseido` ya sabe rodear al perro (`acosa`, `mordido`) e irse con las campanas (`escucha`, `se_va`); los del grupo `horda` no pierden a Tomero. En el Cap. 11 (`iso_nodriza/`) son los que salen de los tubos, y Josefa también agarra por la espalda. En el Cap. 9 están los que esperan bajo la nieve (`iso_nave/scripts/helado.gd`) y su juego no hereda de `sigilo.gd` (el del 11 tampoco): usa las piezas sueltas (`tomero.gd`, `poseido.gd`, `piso.gd`), porque ahí el piso tiene pendiente y también se maneja.

Agacharse es igual con Tomero y con Josefa (pedido de Cris, 2/1/2027): el botón agacha y levanta; correr no la levanta; al apuntar, pegar o recibir un golpe se para un momento y después vuelve a agacharse sola; agachada recarga a paso de agachada. Lo que cambia con Josefa: agachada tapa la linterna (la destapa para apuntar), y solo se agacha donde hay de quién esconderse. Se prueba con `probar.gd -- agacharse`, en `iso_edificio/` y en `iso_cap6/`.

- `scripts/ajustes.gd`: todos los números.
- `scripts/poseido.gd`: qué hace cada uno mientras no sabe nada, cómo ve (luz, agachado, pasto, para dónde mira la cabeza), cómo oye, y el cuerpo: avanza lo que avanza el pie, dobla de a poco, la cabeza gira primero, se inclina con envión, tropieza.
- `scripts/trapo.gd`: la caída. Dieciséis puntos unidos por palitos; de ahí salen los huesos.
- `scripts/piso.gd`: la sangre en el piso y la marca de lo que ve cada zombie; con `cuesta`, se acomodan a la pendiente.
- `scripts/sigilo.gd`: ruido (no se dibuja), luz sobre Tomero, la botella, vidrios que crujen, el fitito con alarma, sangre, y lo que ve cada zombie, que se marca apenas cuando aparece y después no.
- `scripts/historia.gd`: los tres modos del menú y dónde está cada zombie.
- `herramientas/gente.py`: Blender; hace `modelos/*.glb` (los zombies; lo de Tomero está en `iso_cap5/herramientas/gente5.py`) y `datos/cuerpos.json` (medidas y cuánto avanza cada paso).
- `herramientas/ver_anim.gd`: hoja de cuadros de una animación.
- `herramientas/probar.gd`: juega sola (`-- todo`, o un caso).
- `herramientas/exportar_sola.sh carpeta`: la muestra para la web; con `cap5`, el Cap. 5 solo.

## Los voluntarios

Pedidos de Cris del 31/12/2026: "que los voluntarios también anden con armas de fuego" y "que los NPC voluntarios tengan más inteligencia y autonomía". Primero, la calle del Cap. 5; después, el Cap. 9 a pie (`iso_nave/scripts/voluntario.gd`, que hereda de este y cambia la ropa y cuánto ven en la tormenta). Después, el Cap. 11 (`iso_nodriza/scripts/companero.gd`, que también hereda de este) y el Cap. 7 (`iso_cap7/scripts/gente.gd`, versión aparte porque ahí el motor es el del 6; usa las mismas armas, modelos y frases).

- `scripts/voluntario.gd` (`IsoSVoluntario`, hereda de `Iso5Companero`; lo pone `historia_cap5.gd` en `_voluntario()`). Deciden cada medio segundo, en este orden: sacarle el zombie de encima al que tienen agarrado (Tomero u otro voluntario); quedarse atrás si recibieron tres golpes; pelear; y si no hay nada, seguir a Tomero, vigilar cada uno para un lado, cargar y revisar a los caídos. Al pelear se reparten los blancos y buscan lugar: lejos de los zombies, con algo bajo en el medio y fuera de la línea de tiro de los demás.
- No tiran si Tomero u otro está en la línea. Con Tomero agachado y zombies que no se enteraron, no tiran nunca: van a mano. Sus tiros hacen ruido.
- Tienen balas contadas. Sin balas, vuelven a la maza, la pala o el caño.
- Los números están en `scripts/ajustes.gd` (`ARMAS` y los `V_*`); lo que dicen, en `datos/voces.json`.
- `herramientas/voluntarios.py`: Blender; hace `modelos/{voluntaria,chofer,pibe,soldado}.glb` a partir de `iso_cap5/herramientas/gente5.py`.
- `herramientas/probar_piernas.gd -- cap5`, `cap9` o `cap11`: corre con Tomero y mira que no avancen con las piernas quietas (le pasaba a los del Cap. 9, lo vio Cris).
- `herramientas/probar_voluntarios.gd`: `-- todo` o un caso; `SEMILLA=n` cambia el azar.

**Propuesta, sin confirmar:** qué arma lleva cada uno (voluntaria, revólver; chofer, escopeta; el pibe, carabina .22; el soldado, el FAL que ya tenía), las frases, todos los números, que a ellos también los agarren, que no se mueran, y que le pasen a Tomero los cartuchos que encuentran.

Medido con el jugador simulado de `iso_cap5/herramientas/probar.gd`, semillas 11 a 15: el atento reinicia 1,2 veces por partida, antes y ahora; el torpe, 5,2 antes y 5,0 ahora. Los cuatro juntos cuestan 0,2 ms por cuadro en la máquina de pruebas, con doce zombies despiertos.
