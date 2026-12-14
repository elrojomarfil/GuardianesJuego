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
