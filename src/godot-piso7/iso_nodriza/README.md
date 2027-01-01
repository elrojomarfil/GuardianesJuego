# Cap. 11, "La nave": adentro de la nave nodriza

La batalla dentro de la nave nodriza: Tomero y Josefa la sabotean cada uno por su lado, sin verse, hasta destruirla. Sigue a `iso_nave` (la llegada por la nieve). En el medio va el sueño (Cap. 10). Cómo está unido al juego: "Los capítulos en vista isométrica", en el README de `src/godot-piso7/`.

**De Cris:** el sabotaje de los dos lados; Tomero contra sí mismo, con más de una copia, sin resolverlo a los tiros y con el verdadero saliendo a la vista; Josefa que despierta en un tubo de líquido azul pálido con cables entre otros como ella, la ropa y el arma de plasma; que no se sepa qué la despertó. Sacado por Cris: la foto del abuelo, y la duda sobre cuál Tomero quedó.
**Propuesta, sin confirmar:** el orden, las anclas, las bombas, los nidos, los conductos, el piso que se inclina, el ojo que se abre de un lado cuando le tiran del otro, los discos y las copias que repiten, las huellas del final y los diálogos.

## Tomero contra sí mismo
`scripts/ecos.gd` guarda el rastro del jugador, los discos y las etapas; `scripts/eco.gd` es cada copia. Repiten lo que él hizo 4,4 segundos antes (la segunda, 8,8; la tercera, 13,2). Hay que tener dos, tres y cuatro discos pisados a la vez. Cada tiro vuelve: la copia lo repite para el mismo lado. Desde la segunda etapa alguna se suelta y lo persigue; se deshace si choca con otra que está repitiendo, o si la alcanza un tiro repetido. Los números, en `ECO` de `ajustes.gd`.

## El escuadrón
Los tres que entran con Tomero van armados y deciden solos, como en el Cap. 5 ("Los voluntarios", en `iso_sigilo/README.md`). Acá los pone `scripts/companero.gd`: se reparten los drones, a veces se corren de la raya roja (`V_ESQUIVA`), le sacan a Tomero el que lo agarra y, mientras los drones rondan y él va agachado, no tiran. A las anclas no les tiran. Prueba: `voluntarios`. Propuesta, sin confirmar.

## Dónde se cambia
- `scripts/ajustes.gd`: los números. `ORDEN` es el orden de las partes.
- `scripts/historia.gd`: cada parte tiene `_a_<parte>()` (cómo empieza) y `_va_<parte>(dt)` (qué pasa).
- `datos/dialogos.json`: los textos.
- `scripts/mundo.gd` y `shaders/luz.gdshaderinc`: la luz, que nunca pasa por los píxeles.

## Sigilo
Las reglas de Cris están en `iso_sigilo/README.md`. Se juega con sigilo en tres lugares (`hay_sigilo()` en `historia.gd`); en lo demás se pelea. Lo que sigue es propuesta nuestra, sin confirmar:
- **El primer pasillo:** los dos drones rondan. Agachado lo ven de más cerca. Si descubren a Tomero, o si les tira, pelean.
- **La sala de los tubos:** los que se levantan (`scripts/salido.gd`) salen perdidos y van a mirar la bomba que reventó. Josefa los puede agarrar por la espalda. Rotas las tres bombas, si los deja, la van a buscar. Los drones llegan rondando. Al principio, sin ropa ni arma, el que la ve la mata, como antes.
- **El pasillo inundado:** tres que siguieron el agua, en lugar de los dos drones de antes. En el agua cada paso se oye. Si lo ven, viene un dron.
- La sangre y lo que ve cada zombie se dibujan con `scripts/piso.gd` y `shaders/marca.gdshader`, porque acá el color y la luz van por separado.

Tomero, sus armas y los controles son los de `iso_cap5` con lo que les suma `iso_sigilo`; las personas de los tubos salen de `iso_cap5`, `iso_cap6` e `iso_nave`.

## Rehacer
- **Ropa** (pedido de Cris): Tomero lleva la de la misión (`iso_nave/modelos/tomero.glb`); Josefa, al vestirse, un traje de viajera espacial (`con_traje` en `gente.py`; las líneas de luz van con el alfa del color y `luz_ojos`).
- Modelos (Blender como módulo `bpy`): `python3 iso_nodriza/herramientas/{nave,gente,dron}.py`. Sonidos: `sonidos.py`. Después, `godot --headless --path . --import`.
- Probar: `xvfb-run -a godot --path . --audio-driver Dummy --fixed-fps 30 --resolution 1280x720 -s iso_nodriza/herramientas/probar.gd -- todo /tmp/fotos` (o una sola parte: `escudos tubo nidos energia otro nucleo salida`, o el sigilo: `sigilo_drones sigilo_tubos sigilo_agua`, o `voluntarios`). Juega solo y saca fotos.
- Exportar la muestra: `sh iso_nodriza/herramientas/exportar_sola.sh carpeta`, queda en `carpeta/web`.
