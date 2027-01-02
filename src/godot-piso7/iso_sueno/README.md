# El sueño de Josefa (Cap. 10, "En blanco"), en vista isométrica

Cómo está unido al juego: "Los capítulos en vista isométrica", en el README de `src/godot-piso7/`. Guión: C10-01 a 04, 06 y 07. La pelea contra sí misma (C10-05) salió del sueño: es de Tomero, adentro de la nave (Cris, 31/12/2026).

Se abre con `godot --path . res://iso_sueno/juego.tscn`. El menú arranca en cualquier escena.

| Escena | Archivo | Qué se hace |
|---|---|---|
| 1. El blanco | `scripts/e_blanco.gd` | Correr. Los pasos de otro paran cuando ella para. Llega un tren y hay que subirse corriendo |
| 2. El Trasandino | `scripts/e_tren.gd` | Hablar con el Futre. En el vidrio no tiene cabeza. El túnel es el primer golpe |
| 3. Las ruinas | `scripts/e_ruinas.gd` | Los arcos se arman mientras camina y se caen si para. Al fondo, la campana |
| 4. La mesa | `scripts/e_mesa.gd` | Solo mirar. `MESA_MUDA` en `true` le saca las dos líneas |
| 5. El Callao | `scripts/e_callao.gd` | Levantar la bandera y correr hasta la fortaleza |
| 6. La casa del dibujo | `scripts/e_casa.gd` | Mover la hoja hasta que calce, entrar, mirar por la ventana y gritar |
| 7. El tubo | `scripts/e_tubo.gd` | El corte final |

- `scripts/juego.gd` lleva las escenas y los cortes; cada escena extiende `SuEscena`. Los números que se ajustan están en `scripts/ajustes.gd`, los diálogos en `datos/dialogos.json`.
- El dibujo de Espe (`scripts/dibujo.gd`) está en metros y sale de las medidas de la casa de `iso_valle`: si cambia la casa o la cámara de `e_casa.gd`, hay que volver a sacarlas.
- El grito es `sonidos/ente-grita-lejos.ogg`. Ahogado, adentro del tubo (`sonidos/grito-ahogado.ogg`), es el mismo con el que empieza el Cap. 1 (pedido de Cris, 02/01/2027).
- Usa de otras carpetas: `iso_valle` (el valle, la casa y Tomero), `iso_cap6` (controles, letras y sonidos), `iso_edificio/arte/capas.png`, `sonidos/`, `musica/` y `fuentes/`.

## Qué es real y qué es inventado

- **Trasandino**: trocha de un metro, cremallera Abt, cobertizos contra la nieve, túnel de la cumbre en Las Cuevas y estación Puente del Inca. No encontramos fotos en color del interior: la caoba y el rojo vino de los coches son inventados. La ladera no es un lugar exacto.
- **Callao**: los uniformes son aproximados y la forma de la muralla y del torreón no está confirmada.

## Rehacer

- Modelos: `python herramientas/lugares.py [tren|callao|mesa|tubo]` y `python herramientas/gente.py` (con `bpy`). Sonidos: `python herramientas/sonidos.py`.
- Prueba con el robot: `godot --fixed-fps 30 --path . -s iso_sueno/herramientas/probar.gd -- de=0 hasta=6 cada=5 sale=/tmp/fotos` (`dedos` para jugar con toques).
- Muestra sola para la web: `sh iso_sueno/herramientas/exportar_sola.sh carpeta`.
