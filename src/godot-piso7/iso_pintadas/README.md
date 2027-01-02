# Las pintadas por el agua

Pedido de Cris (2/1/2027): que en las calles del Centro haya pintadas y graffitis, "para sumar contexto a la idea de que el juego también es una metáfora de la contaminación del agua". Son decorado: no se tocan, no frenan a nadie y nadie habla de ellas.

- **De Cris:** "El agua de Mendoza no se negocia", "La 7722 no se toca" y "El agua no se vende"; y que el banco de antes de llegar a Necochea tenga una.
- **Propuesta, sin confirmar:** "El agua vale más que el oro", "Sin agua no hay vendimia" y "El agua tiene memoria" (de antes); "Nos avisaron", "No tomes de la canilla" y "¿Qué le echaron al agua?" (de después, en rojo o con la pintura corrida); la gota con la calavera; y en qué pared va cada una.

La 7722 es la ley provincial de 2007 que prohíbe usar cianuro, mercurio, ácido sulfúrico y otras sustancias tóxicas en la minería metalífera.

## Dónde están

| Calle | Capítulo |
|---|---|
| La Alem: el edificio gris de San Juan, el mercado, el paredón de la calesita, la pensión | 5 |
| La Costanera, en el talud del canal Cacique Guaymallén | 5, el viaje |
| España y Necochea: el banco, el hotel de Gutiérrez, las persianas del 1200, el banco grande | 6 y 7 |
| Garibaldi | 7 |
| Lorenzo Barcala | 8 |

## Cómo funciona

- `scripts/pintadas.gd`: `DONDE` dice qué dibujo va en cada calle y en qué lugar. El `mundo.gd` de cada capítulo llama a `pone()` al final de `_ciudad()`. Para mover, sacar o sumar una alcanza con tocar esa lista; los modelos no se rehacen.
- `shaders/pintada.gdshader`: la misma luz que las casas, y se abren con ellas cuando tapan al que juega.
- `herramientas/dibuja.py`: dibuja las letras, trazo por trazo, a 26 píxeles por metro. Cada pintada es una línea: texto, alto, color, cuánto chorrea y cuánto se gastó. Después, `godot --headless --path . --import`, y en el `.import` nuevo `detect_3d/compress_to=0`.
- `herramientas/paredes.py modelo.glb`: lista los pedazos de pared libres que miran a la cámara.
- `herramientas/mira.gd`: fotos de una calle sin jugar.

En Av. España, frente al banco, dos árboles quedaron más chicos y uno sin hojas para que se lea la frase (`avenida.py` y `datos/mapa-espana.json` de `iso_cap6`). Va en tres dibujos para que las copas caigan entre las palabras.

Lo de esta carpeta viaja en `datos.wasm`, no en el paquete de un capítulo, porque lo usan cuatro.
