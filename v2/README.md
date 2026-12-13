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
Teclado: flechas para caminar (Shift o doble toque para correr), Z golpe, espacio salto.
X: mantener para apuntar (↑↓ suben y bajan el caño) y soltar para disparar; un toque corto tira al frente.
▼ agacharse (se puede apuntar agachado); mantener ▼ para quedar cuerpo a tierra, ◀▶ para reptar, ▲ o ▼ para levantarse.

En el celu: doble toque en ◀ o ▶ para correr. TIRO: apoyar el dedo apunta, arrastrarlo en media luna
alrededor del botón mueve el caño (arriba, al frente o abajo) y soltarlo dispara.
