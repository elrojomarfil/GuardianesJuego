# Sigilo y zombies con peso

Pedido de Cris del 31/12/2026: animaciones más sofisticadas, una dinámica más interesante con los zombies, sigilo, y que se muevan de forma más realista. Empezó como una muestra aparte, en la cuadra del almacén de suelas (`juego.tscn`). Con el OK de Cris del mismo día, lo usan la calle del Cap. 5, la parte de Tomero del Cap. 7, el Cap. 8, el Cap. 9 a pie, partes del Cap. 11 y los Caps. 1 y 2 (`iso_valle`, que tiene su propio Tomero y su propia historia: de acá usa los zombies, lo que ven y oyen, el ahorque, la sangre y el ojo) y, del mismo modo, los pisos 6 y 5 de los Caps. 3 y 4 (`iso_edificio`, con Josefa); los demás capítulos, todavía no.

Todo sale de `iso_cap5/`, sin copiarlo: `scripts/sigilo.gd` hereda de su `juego.gd` y `_crea()` elige las clases de acá. De `sigilo.gd` heredan los que se juegan: `juego.gd` (la muestra, con `historia.gd` y `hud_muestra.gd`) y `juego_cap5.gd` (el Cap. 5, con `historia_cap5.gd`; lo abre `iso_cap5/juego.tscn`), `iso_cap7/scripts/juego_tomero.gd` y `iso_cap8/scripts/juego.gd` (arma su propio `_ready()` y llama a `_arma_sigilo()`). `hay_sigilo()` dice cuándo está prendido.

De Cris: el ruido existe pero no se dibuja; lo que ve cada zombie se marca apenas cuando aparece y después no; tirar cosas, solo en algunos lugares (en el Cap. 5, una botella en la mesa del café); matar por la espalda al que no te vio, y en el celular el botón TIRAR pasa a ser ATACAR. **Propuesta, sin confirmar:** los voluntarios se agachan con Tomero y no los delatan; los que salen de golpe, si venías agachado, salen a buscar sin saber dónde estás; en el Cap. 7, Clara también se agacha, el perro no ladra si vas agachado, y a los que rodean al perro se los puede agarrar por la espalda.

Para llevarlo a otro capítulo: que su juego herede de `sigilo.gd`, o que cree estos zombies con `_crea()`. `pone_a_hacer()` les da una tarea a cada uno. `IsoSPoseido` ya sabe rodear al perro (`acosa`, `mordido`) e irse con las campanas (`escucha`, `se_va`); los del grupo `horda` no pierden a Tomero. En el Cap. 11 (`iso_nodriza/`) son los que salen de los tubos, y Josefa también agarra por la espalda. En el Cap. 9 están los que esperan bajo la nieve (`iso_nave/scripts/helado.gd`) y su juego no hereda de `sigilo.gd` (el del 11 tampoco): usa las piezas sueltas (`tomero.gd`, `poseido.gd`, `piso.gd`), porque ahí el piso tiene pendiente y también se maneja.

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
