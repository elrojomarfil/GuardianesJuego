# Cap. 7, "El encuentro", en vista isométrica

La historia nueva de Cris (31/12/2026): Josefa y Tomero no se cruzan. Raíz: `juego.tscn` (menú y las dos partes, una detrás de la otra). Cómo está unido al juego: "Los capítulos en vista isométrica", en el README de `src/godot-piso7/`.

- **Josefa** (`juego_josefa.gd`, motor de `iso_cap6`): sale por el costado de San Francisco con Espe, se cruzan con los voluntarios, los drones atacan el auto de adelante, la luz se lleva a Josefa y Espe se va con ellos. Los cuatro voluntarios van armados y deciden solos (`scripts/gente.gd`; los números, `V_*` en `ajustes.gd`): se reparten los drones, primero el que le apunta a Josefa; buscan lugar entre ella y el auto; cargan; a veces se corren de la luz roja; y la voluntaria le lleva balas si se queda sin. Prueba: `voluntarios`. Propuesta, sin confirmar.
- **Tomero** (`juego_tomero.gd`, motor de `iso_cap5`): un rato antes, de noche. `historia_garibaldi.gd` (a pie con Clara, el rescate del perro y su nombre), `historia_espana.gd` (el quinto, la horda, las campanas, la luz de lejos, la puerta de los vecinos y la casa) e `historia_iglesia.gd` (la basílica rota, el fraile, la pistola vacía, el sol de Espe).

Todo hereda: no se cambió nada de `iso_cap5` ni `iso_cap6`. Los números están en `scripts/ajustes.gd` y los textos en `datos/dialogos.json`. El fraile usa el esqueleto del poseído (`scripts/fraile.gd`). La puerta de los vecinos es la del paredón blanco, entre la estación de servicio y la basílica (`estacion`, en `iso_cap6/herramientas/cuadra.py`); el cuarto es inventado: `herramientas/casa.py`. `herramientas/fachada.py` hacía la casa que estaba antes ahí y ya no se usa.

**Sigue en el Cap. 8** en el mismo punto: los vecinos dicen que ahí no se pueden quedar y salen por los fondos.

## Probar

`xvfb-run -a godot --path . --audio-driver Dummy --fixed-fps 60 -s iso_cap7/herramientas/probar.gd -- CASO carpeta`, desde `src/godot-piso7`. Casos: `josefa`, `drones`, `muere`, `sigue`, `tomero`, `quinto`, `iglesia`, `casa`, `muere_tomero`, `dedos`. Con `SEMILLA=21` cambia el azar.

## Sigilo (la parte de Tomero)

`juego_tomero.gd` hereda de `iso_sigilo/scripts/sigilo.gd`: por Garibaldi, frente a San Francisco y adentro (hasta que se levanta el fraile, y después de que cae) se puede ir agachado y matar por la espalda; `hay_sigilo()` dice cuándo. Con la horda y cuando los corren, no. Qué hace cada zombie está en `TAREAS7` de `historia_garibaldi.gd` y de `historia_iglesia.gd`. No hay botellas (Cris: tirar cosas, solo en algunos lugares). El fraile se mueve y cae como los demás. Pruebas: `sigilo` y `sigilo_iglesia`.

## Exportar la muestra

`sh iso_cap7/herramientas/exportar_sola.sh carpeta` deja `carpeta/web`. Los datos van en dos archivos porque donde se publica entran de hasta 32 MB.

## Unido al juego

El perro aparece acá y ya no en el Cap. 5. En `?costado` queda la versión anterior, con el cruce y el mecatrónico.
