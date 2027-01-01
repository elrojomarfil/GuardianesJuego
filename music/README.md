# Música del juego

Poné acá la música de Cris y el juego la toma sola (suena en loop, con fundido):

| Archivo | Cuándo suena |
|---|---|
| `camino.mp3` | Durante el recorrido |
| `ente.mp3` | En la pelea con el Ente (si no está, sigue `camino`) |
| `vuelo.mp3` | Cap. 2: desde que arranca el motor de la avioneta, en la cabina, el despegue y el vuelo |
| `miedo.mp3` | Cap. 3: desde que se corta la luz |
| `ramirez.mp3` | Cap. 3: la pelea con Ramírez (después vuelve `miedo`) |

También sirven `.ogg` o `.wav` con el mismo nombre. Si no hay ningún archivo, el juego no tiene música, pero los efectos de sonido siguen andando.
El botón ♪ (o la tecla M) prende y apaga la música. Adentro de las casas suena más baja.

Consejo: que el archivo termine donde empieza (loop sin corte) y que pese poco (un MP3 de 128 kbps de 1 a 2 minutos anda bien en el celu).

## Música de respaldo (tecno oscuro)

Los `camino.mp3` y `ente.mp3` que están ahora los generó `tools/music/tecno_oscuro.py` (tecno oscuro con
momentos atmosféricos, un ostinato de bajo tipo Moog para los graves y un motivo de metales de "asombro", original). Cuando Cris tenga su música,
se reemplazan esos dos archivos con los suyos y listo. Para regenerarlos:

    pip install numpy scipy
    python3 tools/music/tecno_oscuro.py
    ffmpeg -i music/camino.wav -b:a 160k music/camino.mp3
    ffmpeg -i music/ente.wav -b:a 160k music/ente.mp3

## Música del vuelo (Cap. 2)

`vuelo.mp3` la generó `tools/music/vuelo.py`: aventura épica y emotiva en re mayor, compuesta para el juego
(tema, armonía y arreglos originales; no cita melodías de otras películas). Marcha con trompetas, un cantábile
de cuerdas con arpa y un final con todo el grupo. Para regenerarla:

    python3 tools/music/vuelo.py
    ffmpeg -i music/vuelo.wav -q:a 3 music/vuelo.mp3

## Música del Cap. 3 (Miedo a la oscuridad)

`miedo.mp3` y `ramirez.mp3` los generó `tools/music/miedo.py`, compuestos para el juego en la línea del survival
horror japonés (originales, no citan temas existentes). `miedo`: drone grave, cuerdas sintéticas que no resuelven,
un piano de cinta con un motivo de cinco notas en re menor con el tritono, metales y chirridos lejos, un latido al final.
`ramirez`: lo mismo en re pero de acción (bajo distorsionado en re frigio, percusión industrial, el motivo rápido en
octavas). Al empezar la pelea suena un golpe y entra `ramirez`; cuando muere vuelve `miedo` con un fundido lento.

    python3 tools/music/miedo.py
    ffmpeg -i music/miedo.wav -b:a 160k music/miedo.mp3
    ffmpeg -i music/ramirez.wav -b:a 160k music/ramirez.mp3

## Música de Tunuyán y los Caps. 5 a 7

La genera `tools/music/capitulos.py` (original, compuesta para el juego). Regla de Cris: que no suene japonesa ni étnica.
Estos temas solo existen en Godot; también están copiados en `src/godot-piso7/musica/`.

| Archivo | Cuándo suena |
|---|---|
| `tunuyan.mp3` | Tunuyán, en el campo (si viene la manada, `ente`; en la casa, silencio) |
| `gambarte.mp3` | Cap. 5, el campamento |
| `hospital.mp3` | Cap. 5, el hospital (la morgue queda en silencio) |
| `basilica.mp3` | Cap. 6, la iglesia y la sacristía, hasta que cede la puerta |
| `lacrimosa.mp3` | Cap. 6, la misma música de `basilica` con un coro encima: entra cuando cede la puerta, en el mismo punto del bajo donde iba la otra (`se_suma` en `sonido.gd`), crece con la horda (`horda_musica`), baja con la campana (`horda_con_campana`) y termina cuando salen a Necochea |
| `horda.mp3` | Cap. 5, cuando rodean a Tomero en el edificio Gómez, hasta que se van. Baja cuando suenan las campanas (`horda_de_fondo`) |
| `encuentro.mp3` | Cap. 7, desde que Espe y Clara se abrazan hasta los drones, y otra vez al irse, desde donde las dos melodías van juntas (`encuentro_juntos` en `ajustes.gd`) |

`lacrimosa` (pedido de Cris: conservar la de la iglesia y sumarle un coro tipo Lacrimosa, con más densidad) tiene las cuatro voces, el mantra y los susurros de `basilica`, al mismo paso y con el mismo bajo cada 32 segundos, mecidos en seis corcheas por compás. Encima van el coro que dice "Lacrimosa dies illa", los violines que suspiran de a dos notas, trombones, órgano y timbales. Las melodías son nuestras, no las de Mozart. Antes hubo un segundo movimiento aparte (`lamento`, en la historia del PR 120): a Cris no le gustó.
`encuentro` es un quodlibet: la melodía de Tomero (`camino`) y la de Josefa (`miedo`), las dos en re menor, sobre el bajo de `basilica`.
Cris probó también una versión con Tomero en fa mayor y eligió esta (2026-12-26). El programa hace además `mecatronico`, que no está en el juego: Cris quizás cambie esa escena.
El edificio (Caps. 3 y 4) sigue con `miedo` y `ramirez`.

    python3 tools/music/capitulos.py                 # todos, o los nombres que se quieran
    ffmpeg -i music/basilica.wav -b:a 160k music/basilica.mp3

## Música del Cap. 1 (survival horror)

`valle.ogg` (el camino, 128 s) y `titiritero.ogg` (la pelea con el Ente, 5/4, 77 s) suenan en el Cap. 1 isométrico desde el 2027-01-01, con el OK de Cris.
Las genera `tools/music/titiritero.py`, originales, en la línea del survival horror de los noventa. El mismo programa hace `cinematica` (23 s, clavada a
los planos de la cinemática de El Titiritero), que entra con ella: termina con los dos últimos compases de la pelea, así que `titiritero` tiene que
arrancar a los 23 s, al mismo volumen. `camino` y `ente` siguen en los otros lugares donde ya sonaban. Usa los instrumentos de FluidR3 (licencia MIT): cómo
instalarlos está arriba de todo en el programa.

    python3 tools/music/titiritero.py
    ffmpeg -i music/valle.wav -c:a libvorbis -q:a 5 music/valle.ogg

Van en OGG y no en MP3: el MP3 le suma unos 40 ms de silencio al lazo, y en la pelea se nota el tropezón.

## Música del Cap. 2

`galpon.ogg` (a pie, 112 s) y `alba.ogg` (desde que arranca el motor, 120 s) suenan en el Cap. 2 isométrico desde el 2027-01-01, con el OK de Cris: son una
variación de la del Cap. 1, con la misma melodía de Tomero (en `alba`, armonizada en fa mayor). Las genera `tools/music/cap2.py`; se pasan a OGG igual que las
del Cap. 1. `vuelo.mp3` queda para la avioneta de Tunuyán y `camino.mp3` para la versión de costado.

## El Forense (Cap. 5, la morgue): propuesta, todavía no suena en el juego

`tools/music/forense.py` hace tres, originales y con los mismos instrumentos que las de arriba: `forense_cine` (19,75 s, clavada a los planos de la
cinemática, sin el grito), `cajones` (11,88 s, en lazo: sigue de la cinemática sin corte y aguanta lo que tarde la cámara en los cajones) y `forense`
(la pelea, 7/8 en 3+2+2, 76 s, en lazo, que entra de golpe desde cualquier punto de `cajones`). Las tres van al mismo volumen, y los lazos en OGG.

    python3 tools/music/forense.py

## La llegada a la nave (final del Cap. 9): propuesta, todavía no suena en el juego

`tools/music/llegada.py` hace dos, originales y con los mismos instrumentos: `llegada` (29 s, clavada a los planos de la cinemática) y `filo` (24 s, en
lazo: sigue de la cinemática sin corte, bajito, para los diálogos). Las dos van al mismo volumen, en OGG.

    python3 tools/music/llegada.py
