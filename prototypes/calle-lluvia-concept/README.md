<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# Prueba de estética: calle con lluvia

**Hipótesis:** el juego puede verse mucho más cinematográfico sin dejar el pixel
art si la escena se dibuja en píxeles con más detalle y un shader agrega la luz
encima: niebla que se ilumina, bloom de neones y faroles, reflejos en el piso
mojado, lluvia, relámpagos, grano y viñeta.

**Cómo correrlo:** desde la raíz del repo, `python3 -m http.server` y abrir
http://localhost:8000/prototypes/calle-lluvia-concept/ (usa el spritesheet del juego).
Flechas o botones ◀ ▶ para caminar.

**Cómo está hecho:** un lienzo de píxeles de 216 de alto (el ancho sigue la
pantalla) con capas en paralaje (nubes, portal, precordillera, ciudad lejana,
arboleda, fachadas, plátanos y faroles, primer plano). Un segundo lienzo guarda
solo lo que emite luz. Un shader WebGL de una pasada mezcla los dos: reflejos
espejados con charcos y ondas, estelas verticales de las luces sobre el asfalto,
bloom en tres escalas, rayos desde el portal, niebla baja iluminada, corrección
de color, viñeta y grano. Los personajes toman el color de las luces cercanas y
tienen borde iluminado. Sonido de lluvia y truenos con Web Audio.

**Estado:** en prueba.

**Hallazgos:**
- ~9 ms por cuadro en Chromium por software, así que en el celu debería ir fluido.
- Los sprites de 16×24 del juego quedan chicos y simples al lado de fachadas tan
  detalladas: para este estilo habría que redibujar los personajes con más
  detalle y más cuadros de animación.
