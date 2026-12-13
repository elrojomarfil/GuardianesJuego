# Mendoza Invadida v2 (en construcción)

Versión nueva del juego con estética "pixel art sobre escenario con profundidad":
niebla volumétrica, luz de luna, bloom, reflejos en la acequia y grano de película.
El juego publicado en la raíz (`index.html`) no cambia hasta que se apruebe esta versión.

## Etapas
1. **Personajes y tramo del Valle de Uco** (esta): spritesheet nuevo, Tomero survival
   (caminar, golpe, escopeta con 15 cartuchos, agacharse, daño), poseídos viñateros
   que se desintegran, el Ente esperando al final.
2. Agua: compuertas, acequias encadenadas y la ola contra el Ente (mecánica oculta).
3. Casas en primera persona, radio, mochila, mapa y botiquín.
4. Pelea con el Ente.

## Archivos
- `index.html`: el juego (Canvas 2D + un shader WebGL para la luz).
- `arte/personajes.px.js`: los personajes hechos con un esqueleto y poses por cuadro
  (pxl). `arte/personajes.png` + `.json` son el spritesheet que usa el juego.

## Probar
`python3 -m http.server` en la raíz y abrir http://localhost:8000/v2/
Celu: palanca a la izquierda (poco = caminar, a fondo = correr, abajo = agacharse, mantener abajo = cuerpo a tierra, arriba = levantarse).
A la derecha: ACCIÓN, SALTO y ARMA. Con los puños, ACCIÓN tira una piña; si seguís apretando y los golpes conectan, sale el combo
piña, gancho y patada. Con la escopeta, mantener ACCIÓN apunta (la palanca mueve el caño en media luna) y soltar dispara.

Teclado: flechas para moverse (Shift para correr), Z acción, Q cambiar arma, X escopeta directa, espacio salto; ↑↓ apuntan.

Disparos: a la cabeza revienta la cabeza, a las piernas se desprende una (dos tiros, las dos y se arrastra), al pecho sale volando.
Poseídos: viñatero, mujer (rápida, frágil) y gordo (lento, aguanta más).
