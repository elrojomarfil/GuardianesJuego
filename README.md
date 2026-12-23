# GuardianesJuego · Mendoza Invadida
Se tratá de un juego situado en Mza sobre una invasión que iremos descubriendo. Alguien trama algo. Alguien quiere algo. Mendoza tiene guardianes.

Survival de acción en pixel art con luz cinematográfica (niebla, luna, bloom, reflejos en la acequia): Tomero recorre el Valle de Uco de noche, entra a las casas, junta lo que necesita y enfrenta al Ente. El agua de las acequias es parte de la pelea.

## Jugar
- En línea: GitHub Pages sirve `index.html` desde la raíz: abre el juego entero hecho en Godot (`godot/`). La versión anterior, en JavaScript, sigue en `js.html` (también con `?js` en la dirección) y la clásica en `clasico.html`.
- En local: `python3 -m http.server` en esta carpeta y abrir http://localhost:8000

## Archivos
- `index.html`: carga el juego de Godot (`godot/`, fuentes en `src/godot-piso7/`).
- `js.html`: la versión anterior entera (Canvas 2D + WebGL). Lo que sigue en este archivo la describe a ella; la historia es la misma.
- `music/camino.mp3` y `music/ente.mp3`: música del recorrido y de la pelea (también sirven .ogg o .wav). Para cambiarla, reemplazá esos archivos por otros con el mismo nombre. Tecla M o botón ♪ para apagarla.
- `dos5d/`: los ambientes en 2.5D (es lo que se ve por defecto). Con `?2d` en la dirección se ve la versión plana.
- `original/`: el juego tal como era antes del 2.5D, guardado para comparar. Se abre en `/original/`.
- `clasico.html`: la primera versión del juego (el viñatero con la soda), con su `mendoza_pixel_pack/`.
- `arte/personajes.px.js`: los personajes hechos con un esqueleto y poses por cuadro
  (pxl). `arte/personajes.png` + `.json` son el spritesheet que usa el juego.

## Probar
`python3 -m http.server` en la raíz y abrir http://localhost:8000
Celu: palanca a la izquierda (poco = caminar, a fondo = correr, abajo = agacharse, mantener abajo = cuerpo a tierra, arriba = levantarse).
A la derecha: ACCIÓN, SALTO y ARMA. Con los puños, ACCIÓN tira una piña; si seguís apretando y los golpes conectan, sale el combo
piña, gancho y patada. Con la escopeta, mantener ACCIÓN apunta (la palanca mueve el caño en media luna) y soltar dispara.

Teclado: flechas para moverse (Shift para correr), Z acción, Q cambiar arma, X escopeta directa, espacio salto; ↑↓ apuntan.

Disparos: a la cabeza revienta la cabeza, a las piernas se desprende una (dos tiros, las dos y se arrastra), al pecho sale volando.
Poseídos: viñatero, mujer (rápida, frágil) y gordo (lento, aguanta más).

## El Ente (jefe)

Monstruo de un ojo con tentáculos. Cuerpo, patas y brazos son anims separadas del spritesheet
(`ente_*`), enganchadas en puntos fijos (`ESLOT` en js.html), así se pueden cortar.
Ataques: escupe ácido verde (charcos que humean y queman), rayo del ojo bajo (se salta) o alto
(agacharse o cuerpo a tierra) y latigazo con el brazo si estás cerca. El ojo es el punto débil;
cada tentáculo aguanta unos tiros y se cae, y al perder vida se le van cayendo patas.

Mecánica oculta: las compuertas de la acequia se abren agachado, en orden, solo si el agua llegó.
La última suelta una ola que le saca 13 de 24 al Ente. Hay una caja de cartuchos antes del jefe.

## Historia, casas y agarre
- Tomero arranca sin mochila ni escopeta. En **su casa** (primera puerta, ▲ ENTRAR) están la radio con las noticias, la foto del abuelo, la pala, la **escopeta** (15 cartuchos) y la **mochila**. En la **casa de los vecinos** está el **mapa** del Valle de Uco (hace falta la mochila), la nota y un botiquín. La tercera casa está cerrada.
- Las casas por dentro son en primera persona, pintadas en pixel art y iluminadas por el mismo shader (quinqué, velas, luz de luna por la ventana). Se toca un objeto y aparece el menú (Tomar, Examinar, Escuchar...). En la compu: flechas, Z para elegir, X o Esc para volver.
- Mochila: tocar el ícono de arriba a la izquierda o tecla I (escopeta, mapa, botiquín para curarse).
- Agarre: cuando un poseído te alcanza, te agarra y muerde el cuello (1 corazón por mordida). ACCIÓN repetido lo empuja (viñatero 3 toques, mujer 2, gordo 5). Valores en `CFG.agarre`.
- El ojo del Ente es el punto débil: 6 de daño de cerca (4,5 de lejos), de 24.

## Cap. 3 · Miedo a la oscuridad (Josefa)
- La misma noche, en un edificio de 7 pisos del centro de Mendoza (2 departamentos por piso). Josefa vive en el 7 B.
- Arranca en su pieza, en primera persona, mirando la ciudad por la ventana hasta que se corta la luz. Hay que agarrar la **linterna** para salir.
- Afuera de la pieza el juego es 2D: living, baño, cocina (pilas en el cajón, llaves en la mesita) y el pasillo, iluminados solo por la linterna (la batería baja; las pilas se usan desde la bandolera).
- El vecino del 7 A, Ramírez, trabaja en seguridad privada. Se le toca la puerta y se abre sola: adentro (otro departamento en 2D) no hay nadie, pero algo golpea desde el baño, cerrado con llave. Su pieza es en primera persona: ahí está la **pistola** (15 balas) y la foto con la nieta. Al salir de la pieza la puerta del baño está abierta y Ramírez, ya poseído, ataca. Con la pistola en mano se baja por la escalera: por ahora el capítulo termina en el piso 7.
- Apuntar con la palanca (celu): inclinarla arriba o abajo apunta la linterna mientras Josefa camina; con la pistola en mano apunta el arma y un toque de ACCIÓN dispara hacia ahí. Con teclado, mantener ▲ alumbra hacia arriba.
- Se elige con el botón CAP. 3 de la portada o la tecla 3. Josefa sin arma lleva la linterna en todas las animaciones (`josefal_*` en el spritesheet).

## Cómo se trabaja
El repo usa la plantilla [Claude Code Game Studios](https://github.com/Donchitos/Claude-Code-Game-Studios) (MIT, ver `CCGS-LICENSE`) con rigor mínimo y motor Web. Abrí Claude Code en esta carpeta; el diseño del juego está en `design/game-brief.md`.
