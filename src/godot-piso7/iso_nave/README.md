# Cap. 9, "La nieve": la llegada a la nave

Pedido de Cris (31/12/2026): "llegas en camioneta con un grupo de voluntarios a través de la nieve, pero no pueden
avanzar más. Y tienen que seguir a pié". Va justo antes del sueño (Cap. 10). Cómo está unido al juego: "Los capítulos en vista isométrica", en el README de `src/godot-piso7/`.

Se abre con `godot --path src/godot-piso7 iso_nave/juego.tscn`. Usa los scripts, personas y poseídos de `iso_cap5/`.

| Parte | z del camino | Qué pasa |
|---|---|---|
| La subida | 900 a 305 | Se maneja; la luz va del atardecer a la noche con el camino (`HORAS` en `mundo.gd`) |
| Hasta acá llegamos | 305 a 283 | Alud: la camioneta se clava y bajan todos |
| A pie | 283 a 33 | Congelados que se levantan, refugio con el farol (206), dron (187 a 118), viento blanco (112 a 40) |
| El filo | menos de 33 | La cinemática (`scripts/cinematica.gd`, `video/llegada.ogv`) y la nave estacionada en el valle (`herramientas/valle.py`) |

- Números para ajustar: `scripts/ajustes.gd`. Diálogos: `datos/dialogos.json`.
- Píxeles: tecla O, el botón de cuadraditos o el menú. Arranca con píxeles: lo eligió Cris el 31/12/2026, "le da continuidad al estilo".
- La nevada (`scripts/nevada.gd`): crece con el camino según `NEVADA` en `historia.gd`; los copos están en 3D (`shaders/copo.gdshader`), la nieve que corre por
  el piso en `nieve.gdshader` y las cortinas de la tormenta en `final.gdshader`. El viento se acumula en `llevado`: no multiplicarlo por el reloj, que pega saltos.
- Modelos y datos (Blender, módulo bpy): `herramientas/hilux.py`, `gente.py`, `tomero.py`, `nave.py`, `cordillera.py`; sonidos: `sonidos.py`.
  Después de rehacerlos: `godot --headless --path . --import`.
- **Ropa de la misión** (pedido de Cris): Tomero va con `modelos/tomero.glb` (parca dubon verde oliva con la capucha caída y a la vista por arriba de la mochila, y su sombrero de paja de siempre), acá, en la caja de la camioneta y adentro de la nave (`iso_nodriza`), copias incluidas. Los otros capítulos siguen con el de `iso_cap5`. El brazalete y la cartuchera son propuesta nuestra.
- **Sigilo** (solo a pie; las reglas de Cris están en `iso_sigilo/README.md`): los que están bajo la nieve se levantan a 5,5 m si vas parado, a 1,3 m si vas agachado, o con un ruido fuerte cerca, como un tiro. Dos andan dando vueltas (z 232 y 82) y se los puede agarrar por la espalda. En el viento blanco ven a 4,5 m. El grupo se agacha con Tomero y no lo delata; agachado se tapa el farol. Con la camioneta, los atropellados vuelan con la velocidad que trae. No hay botellas. Los números están en `scripts/ajustes.gd`; las distancias y quiénes dan vueltas son propuesta nuestra.
- **Voluntarios** (a pie): van armados y deciden solos, como en el Cap. 5 ("Los voluntarios", en `iso_sigilo/README.md`). Acá los pone `scripts/voluntario.gd`: en el viento blanco ven menos de la mitad (`VEN_ELLOS`), con Tomero agachado no tiran si hay alguno bajo la nieve cerca, y el pibe sigue llevando el farol. Los modelos salen de `gente.py` con las armas de `iso_sigilo/herramientas/voluntarios.py`; los usan también la camioneta y el escuadrón del Cap. 11, que esconden las armas nuevas. Propuesta nuestra, sin confirmar.
- Terreno inventado (160 x 900 m); no es una quebrada real.
- Prueba que se juega sola: `godot --path . --fixed-fps 30 -s iso_nave/herramientas/probar.gd -- PARTE CARPETA [lisa] [dedos]`,
  con PARTE = menu, sube, noche, alud, pie, dron, quieto, viento, muere, filo, cine, sigilo, sigilo_blanco o foto0 a foto6, o foto7 (la tormenta, cuadro por cuadro).
- Web: `sh iso_nave/herramientas/exportar_sola.sh carpeta` deja la muestra sola en `carpeta/web`.

Propuesta nuestra, sin confirmar: Tomero protagonista, los diálogos, el alud, el farol, el dron y los congelados.
