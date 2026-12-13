<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# Prueba 2.5D (Three.js)

**Hipótesis:** el juego gana profundidad y espectacularidad si el nivel se arma
en 3D real (luces, sombras, viñedos y álamos en profundidad, montañas) pero se
juega de costado con los mismos sprites pixel art, y la cámara gira solo en
momentos clave (entrada, aparición del Ente, victoria).

**Cómo correrlo:** desde la raíz del repo, `python3 -m http.server` y abrir
http://localhost:8000/prototypes/2-5d-concept/ (usa `../../mendoza_pixel_pack/spritesheet.png`).

**Qué tiene:** Three.js 0.186.1 vendorizado (`vendor/three.js`, ver
`assets/provenance.yaml`), render a 270 px de alto escalado pixelado, luz de
luna con sombras, faroles con luz puntual, ventanas que brillan, acequia con
agua animada, portal con remolino en parallax, sprites como planos con sombra,
partículas en cubos que toman los colores del sprite al desintegrarse,
10 enemigos, Ente con saltos y bolas verdes, cámara cinemática (intro, órbita
del Ente, órbita de la explosión final). Controles táctiles y de teclado.

**Estado:** en prueba. No toca el juego publicado (`index.html` de la raíz).

**Hallazgos:**
- Corre a ~60 fps en Chromium por software (swiftshader), así que en un celu
  actual debería ir bien.
- Los sprites pixel art se ven bien como planos con sombra en un mundo 3D.
- Los álamos en primer plano tapaban la acción: se sacaron.
- Las montañas con niebla se lavaban: se dibujan sin niebla.
- Pasar el juego completo a 2.5D implica rehacer casas, compuertas, inventario
  y diálogos sobre Three.js; conviene decidir con esta prueba antes.
