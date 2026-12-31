# Adentro de la nave (muestra, sin publicar)

La batalla dentro de la nave nodriza: Tomero y Josefa la sabotean cada uno por su lado, sin verse, hasta destruirla. Sigue a `iso_nave` (la llegada por la nieve). No la usa el juego publicado.

**De Cris:** el sabotaje de los dos lados, Tomero contra sí mismo, Josefa que despierta en un tubo de líquido azul pálido con cables entre otros como ella, la ropa y el arma de plasma, y que no se sepa qué la despertó.
**Propuesta, sin confirmar:** todo lo demás: el orden, las anclas, las bombas, los nidos, los conductos, el piso que se inclina, el ojo que se abre de un lado cuando le tiran del otro, no saber cuál Tomero queda, la foto del abuelo, las huellas del final y los diálogos.

## Dónde se cambia
- `scripts/ajustes.gd`: los números. `ORDEN` es el orden de las partes; `DUDA := false` hace que se vea caer al otro Tomero.
- `scripts/historia.gd`: cada parte tiene `_a_<parte>()` (cómo empieza) y `_va_<parte>(dt)` (qué pasa).
- `datos/dialogos.json`: los textos.
- `scripts/mundo.gd` y `shaders/luz.gdshaderinc`: la luz, que nunca pasa por los píxeles.

Tomero, sus armas, los controles y los poseídos son los de `iso_cap5`; las personas de los tubos salen de `iso_cap5`, `iso_cap6` e `iso_nave`.

## Rehacer
- Modelos (Blender como módulo `bpy`): `python3 iso_nodriza/herramientas/{nave,gente,dron}.py`. Sonidos: `sonidos.py`. Después, `godot --headless --path . --import`.
- Probar: `xvfb-run -a godot --path . --audio-driver Dummy --fixed-fps 30 --resolution 1280x720 -s iso_nodriza/herramientas/probar.gd -- todo /tmp/fotos` (o una sola parte: `escudos tubo nidos energia otro nucleo salida`). Juega solo y saca fotos.
- Exportar la muestra: `sh iso_nodriza/herramientas/exportar_sola.sh carpeta`, queda en `carpeta/web`.
