# Game Brief: Mendoza Invadida: Camino al portal

<!-- Escrito a partir del README del repo y del index.html actual (2026-12-12).
     Lo marcado *(guessed)* o *(inferred (strong))* lo propuso Claude: revisalo y
     corregilo con tus palabras. Los encabezados quedan en inglés porque las skills
     de Claude Code Game Studios los leen. -->

## In your words
Se tratá de un juego situado en Mza sobre una invasión que iremos descubriendo. Alguien trama algo. Alguien quiere algo. Mendoza tiene guardianes.

**Pitch:** Tomero, un viñatero mendocino de sombrero, defiende su tierra a chorros de soda contra una invasión que baja de un portal sobre los Andes. *(inferred (strong))*

**Genre:** Plataformas 2D de acción con scroll lateral (run and gun liviano). *(inferred (strong))*

**Controls:** ← → moverse · ↑ o Z saltar · ↓ o S agacharse · Espacio disparar el chorro de soda · Enter reiniciar. *(inferred (strong))*

**Question:** ¿Es divertido avanzar por un viñedo esquivando y sopapeando invasores con soda durante 3 a 5 minutos? *(guessed)*

**Hooks:** Mendoza reconocible (viñedos, álamos, acequias, adobe, cordillera) y humor local: el héroe es un viñatero que dispara soda, los ítems son uva, Malbec y empanadas. El misterio de quién trama la invasión y quiénes son los guardianes. *(inferred (strong))*

**Intent:** payoff builds · from your README ("una invasión que iremos descubriendo")

## Look and references
- Look: pixel art propio de 16 px, resolución interna 320x176 escalada 3x sin suavizado; paleta de 40 colores (`mendoza_pixel_pack/palette/`); cielo violeta con el portal verde y magenta como detalle firma; fondos en parallax (cielo, Andes, sierras, viñedo). *(inferred (strong))*
- References: *(guessed)* plataformas 2D clásicos de scroll lateral con un jefe al final del nivel.
- View: 2D · Camera: lateral, sigue al jugador en horizontal.

## First minute
Arrancás a la izquierda del viñedo. Caminás a la derecha, juntás una uva, aparece el primer bicho baboso arrastrándose hacia vos: lo saltás o lo bajás con soda. Más adelante un zombi viñatero. Al final del camino, bajo el portal, espera El Ente. *(inferred (strong))*

## Challenge
Desde los primeros 10 segundos hay invasores que caminan hacia el jugador y quitan un corazón al tocarlo (tres corazones, invulnerable un instante tras cada golpe). El Ente aguanta 15 chorros y también lastima al contacto. *(inferred (strong))*

## Core loop
- Avanzar por el nivel → juntar ítems (puntos) → enfrentar invasores (saltar o disparar) → seguir hacia el portal.
- Perder un corazón obliga a jugar con más cuidado; perder todos reinicia.

## Goal & fail state
- Gana: derrotar a El Ente al final del nivel. Puntaje = ítems + invasores + jefe.
- Pierde: quedarse sin los 3 corazones.

## Features
- [x] Movimiento lateral con cámara y fondos en parallax
- [x] Salto con gravedad
- [x] Disparo de soda en la dirección en que mira el jugador
- [x] Invasores que caminan hacia el jugador y quitan vidas al contacto
- [x] Jefe El Ente con barra de vida
- [x] Ítems con puntaje, pantallas de victoria y derrota con reinicio
- [ ] Plataformas y obstáculos en el nivel (acequias, barriles, techos de adobe) *(guessed)*
- [x] El Ente ataca: camina por su zona, salta (la cámara tiembla al caer) y escupe bolas verdes en arco, que la soda puede apagar; con media vida se apura y tira tres en abanico
- [x] Poder especial de El Ente: rayo láser por el ojo, cada 5 a 9 s, con aviso (ojo rojo y mira punteada); quita 2 corazones y apunta en diagonal a los tobillos de Tomero, así que se esquiva saltando (o pasando detrás); la primera vez Tomero piensa cómo esquivarlo
- [x] Agacharse: sprite nuevo en el pack; agachado no camina ni salta, ocupa menos alto y dispara bajo
- [x] Acequias largas con compuertas de chapa y volante en cada corte (decorado)
- [x] Primer viñatero poseído: Tomero piensa "¡Parecen humanos, pero están diferentes! ...es como si algo los hubiera corrompido..." 
- [x] Balance (revisión de QA, 2026-12-13): soda con recarga (1 tiro cada 1/4 s, máximo 3 en pantalla, alcance de media pantalla; mantener apretado sigue tirando); El Ente con 24 de vida y solo se lo daña desde su zona; 10 enemigos en escalera con un poseído fuerte (ojos rojos, 2 tiros, persigue); empanada y mate curan 1 corazón; nivel de 2400 px con respiro antes del Ente
- [x] Misión de las compuertas (idea de Cris): las 6 acequias arrancan secas; agachado al lado de la compuerta Tomero gira el volante, la chapa sube y el agua avanza por el tramo. +300 por compuerta y +1000 si al ganar están todas abiertas ("¡Riego completo!"). Contador en el HUD
- [x] Acequias encadenadas (idea de Cris): cada acequia alimenta a la siguiente (el agua solo entra a un tramo cuando el anterior está lleno). La compuerta del final da al Ente: con la cadena llena, abrirla larga una ola que le baja 13 de 24 de vida (más de la mitad), apaga sus bolas y lo deja revolcado 2 s. Sin agua dice "SECA". También se le puede ganar solo con soda
- [x] Dificultad oculta: no hay marcas que indiquen la cadena de agua; solo una pista al pararse junto a la última compuerta y el cartel "-13" cuando la ola pega. La energía del Ente se muestra arriba a la derecha con la palabra ENTE.
- [x] 3 vidas (TOMERO xN): perder todos los corazones gasta una vida. Si ya llegaste al Ente, volvés frente a él (con el agua de las acequias guardada; el Ente conserva el daño y las patas cortadas, y la ola se usa una sola vez por partida); si no, volvés al principio del camino. Sin vidas, el nivel empieza de cero.
- [x] Desintegración con partículas (pedido de Cris): cada píxel del enemigo se vuelve una partícula con gravedad y rebote en el pasto, y se enciende antes de apagarse. El Ente tiembla y se le abren grietas de luz verde durante 1,3 s, después estalla con onda expansiva, fogonazo y lluvia de chispas; la pantalla de victoria llega después del estallido.
- [x] Sonido chiptune hecho en el navegador (Web Audio, sin archivos; paleta de pulso, triángulo y ruido LFSR con eco, idea del estilo "16-bit Pixel RPG" de lemo-opuscar): efectos de soda, salto, golpes, ítems, comida, volante y agua de las compuertas, salto, bolas y rayo del Ente, victoria ("riego completo") y derrota; la música la hace Cris: se carga desde music/camino y music/ente (mp3, ogg o wav, en loop; ver music/README.md). Botón ♪ o tecla M: todo / solo efectos / silencio (se recuerda)

## Your systems
- invasión que se va descubriendo (historia) · thin stand-in
- guardianes de Mendoza · later *(guessed)*

## Keep
- El protagonista se llama Tomero *(you said)*
- Fondo animado: portal vivo, estrellas, ovnis, luciérnagas *(you said: "me gusta")*

## Avoid
-

## Out of scope
- ~~Más de un nivel, por ahora.~~ Ya hay Cap. 2 (pedido de Cris, 2026-12-13).
- Guardado de partida, menús de opciones, sonido. *(guessed)*
- Historia y guardianes: entran después de que el nivel 1 sea divertido. *(guessed)*

## Build order
1. Nivel 1 jugable de punta a punta: moverse, saltar, disparar, recibir daño, ganar o perder. (Hecho en esta rama.)
2. Darle forma al nivel: plataformas, acequias y obstáculos usando los tiles y props del pack.
3. El Ente ataca (proyectiles o embestida) y usa los frames `_hit`.
4. Primer guiño de historia: quién abrió el portal y quiénes son los guardianes.

---
**Kill condition:** *(guessed)* si después de agregar plataformas el nivel sigue sintiéndose plano, repensar el movimiento antes de sumar contenido.

**Who it's for / what they feel:** *(guessed)* mendocinos y curiosos que quieren reírse con una partida corta y reconocer su tierra.

**Games you love / don't:**

## Survival: casas, mochila y escopeta (pedido de Cris, 2026-12-13)
- [x] Sin soda: el golpe básico son los puñetazos (alcance corto, empujan al enemigo). Pelear a las piñas es más difícil a propósito.
- [x] Se entra a las casas con ▲ frente a la puerta. Solo se abren las dos primeras; las demás están cerradas con llave.
- [x] Casa de Tomero: radio encendida con noticias de la invasión (quedarse en casa; zonas más afectadas: centro de Mendoza y Valle de Uco), escopeta del abuelo con 15 cartuchos y la mochila.
- [x] Casa del vecino: mapa del Valle de Uco para el nivel 2. Sin mochila no se puede llevar.
- [x] Mochila con inventario ([I] o botón MOCHILA); [Q] o botón ARMA cambia entre puños y escopeta para ahorrar balas.
- [x] Lo que llevás se conserva al perder una vida; se pierde si el nivel empieza de cero.
- [x] Interfaz estilo RPG (segunda ronda, pedido de Cris): letra de píxeles nítida en todo el juego, cuadro de diálogo abajo con retrato y nombre (Tomero / Radio 98.1) que se escribe letra por letra, menús con manito. Sigue el estilo "16-bit Pixel RPG" de lemo-opuscar (código MIT).
- [x] Casas en primera persona: cada casa es una imagen dibujada en perspectiva; se elige un objeto (tocándolo o con las flechas) y se abre un menú de acciones (Tomar, Examinar, Escuchar, Leer, Salir...).
- [x] Historia en las casas: foto del abuelo tomero, calendario, ventana al portal; en la de los vecinos, una nota que dice que se fueron al sur por la ruta 40, a Tunuyán, donde veranean, la ventana rota y la baba verde.
- [x] Mochila con casilleros: escopeta (equipar/guardar), cartuchos, mapa (Ver: mapa del Valle de Uco con Tupungato, Tunuyán y San Carlos) y botiquín (Usar: cura todos los corazones). El botiquín está en la casa de los vecinos.

- v2 (en construcción, carpeta `v2/`): rehacer el juego con pixel art detallado sobre escenario con profundidad, niebla volumétrica y luz por shader. Etapa 1: personajes nuevos (Tomero survival, poseídos con parra, el Ente de un ojo) y un tramo nocturno del Valle de Uco (cordillera, álamos, viñas, acequia, fogata). Los neones quedan para un nivel de ciudad (Av. San Martín).

## Cap. 2 · El Viaje (pedido de Cris, 2026-12-13)
- [x] Empieza cuando cae el Ente: título "CAP. 2 · EL VIAJE" como el del Cap. 1 (con una avioneta que se oye lejos) y el camino sigue detrás del Ente.
- [x] Pista del fumigador: avioneta agrícola amarilla (sprite nuevo, hélice girando aparte) junto a un farol y una manga de viento. La primera vez dice "No podés usarla aún: no tiene combustible."
- [x] Galpón del fumigador (sprite nuevo, chapa parabólica con óxido y portón entreabierto) custodiado por poseídos. Por dentro, en primera persona con luz: bidón de 20 l de nafta de aviación, campera de cuero del piloto, cartuchos (+6), pizarrón con turnos, foto del piloto, tractor, tambor vacío, baba verde, y una carta de vuelo si se llegó sin el mapa (para no quedar trabado).
- [x] El bidón va atado a la espalda (se ve) y con él no se puede correr (camina al 85 %). Al salir del galpón con el bidón aparecen 3 poseídos más que ven de lejos.
- [x] Campera de cuero: Tomero cambia de campera (variantes tomerocuero_* y tomerocuerosin_* en el spritesheet) y recibe 8 % menos de daño (CFG.cap2.campera); los corazones se pierden por pedacitos.
- [x] En la avioneta: "cargar nafta" (animación tomero_carga, volcando el bidón) y "subir". Sin mapa no sabe adónde volar. Con el mapa despega rumbo a Tunuyán (la nota de los vecinos; la foto de sus vacaciones da la pista): carrera con polvo, levanta la cola, trepa con faro y luz de navegación; cartel final "FIN DEL CAP. 2 · RUMBO A SAN CARLOS".
- [x] Vidas en el Cap. 2: se reaparece al inicio del capítulo, en el galpón o en la avioneta si ya tenés el bidón; sin vidas vuelve a empezar el Cap. 2 (no el 1).
- [x] Una vez que se llegó al Cap. 2, la pantalla de inicio ofrece empezar directo ahí (botón o tecla 2; también con ?cap=2).
- El valle del Cap. 1 sale idéntico: lo nuevo usa otra semilla de azar.

- [x] Despegue de costado (pedido de Cris): la avioneta carretea hasta el codo de la pista, dobla a la izquierda hacia la cordillera (sprite nuevo avioneta_atras, vista de atrás), el portal queda a la izquierda y se elige ◀ Tunuyán (sur, los vecinos) o Ciudad de Mendoza (norte) ▶. Se aleja hacia el fondo y despega. El vuelo en primera persona está en prueba aparte (prototypes/amanecer-vuelo-concept).
