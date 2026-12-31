# Muestra de sigilo y zombies con peso

Pedido de Cris del 31/12/2026: animaciones más sofisticadas, una dinámica más interesante con los zombies, sigilo, y que se muevan de forma más realista. Es una muestra aparte, en la cuadra del almacén de suelas (la calle Alem del Cap. 5). El juego publicado no la usa.

Todo sale de `iso_cap5/`, sin copiarlo: `scripts/juego.gd` extiende el suyo y `_crea()` elige las clases de acá. En `iso_cap5/` solo se agregaron tres enganches que no cambian nada: `juego.gd::_crea`, `cuerpo.gd::carpeta` y `hud.gd::cierre`.

- `scripts/ajustes.gd`: todos los números.
- `scripts/poseido.gd`: qué hace cada uno mientras no sabe nada, cómo ve (luz, agachado, pasto, para dónde mira la cabeza), cómo oye, y el cuerpo: avanza lo que avanza el pie, dobla de a poco, la cabeza gira primero, se inclina con envión, tropieza.
- `scripts/trapo.gd`: la caída. Dieciséis puntos unidos por palitos; de ahí salen los huesos.
- `scripts/juego.gd`: ruido (no se dibuja), luz sobre Tomero, la botella, vidrios que crujen, el fitito con alarma, sangre, y lo que ve cada zombie, que se marca apenas cuando aparece y después no.
- `scripts/historia.gd`: los tres modos del menú y dónde está cada zombie.
- `herramientas/gente.py`: Blender; hace `modelos/*.glb` y `datos/cuerpos.json` (medidas y cuánto avanza cada paso).
- `herramientas/ver_anim.gd`: hoja de cuadros de una animación.
- `herramientas/probar.gd`: juega sola (`-- todo`, o un caso).
- `herramientas/exportar_sola.sh carpeta`: la muestra para la web.
