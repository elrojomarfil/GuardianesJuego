# Prueba: amanecer sobre el Valle de Uco (vuelo del Cap. 2)

**Hipótesis.** El vuelo del Cap. 2 se puede hacer en primera persona desde la cabina del
Puelche, con Canvas 2D (suelo proyectado tipo "modo 7", cielo por tabla y cordillera por
perfil), que se vea lindo mientras amanece y que ande en el celu.

**Cómo correrla.** `python3 -m http.server` en esta carpeta y abrir http://localhost:8000.
Parámetros: `?ruta=n` o `?ruta=s` saltea la elección; `&t=95` adelanta el reloj (segundos).

**Qué tiene.** Elección del camino (sur a Tunuyán con el mapa / norte a la Ciudad con el GPS
sin señal), carrera por la pista con polvo, despegue, cielo que pasa de noche a alba en
~3 minutos (botón x6), cordillera que se pone rosada antes que el valle, cinturón de Venus
del lado opuesto al sol, estrellas y luna que se apagan, luces de pueblo que se apagan,
nubes iluminadas desde abajo, álamos, río Tunuyán, ruta 40, el portal abierto y bichos
voladores que salen de él y te buscan. Tablero tomado del diagrama de la ficha técnica
(cuadrante de motor negro/azul/rojo, magnetos y master, GPS sin señal, el mapa de los
vecinos pegado con cinta).

**Real / ficción.** Real: el LAVIASA PA-25 Puelche, el tanque de 200 L en la trompa, los
Andes al oeste y el Tupungato al noroeste, el sol saliendo por el este, el alpenglow y el
cinturón de Venus. Ficción: el portal, los bichos y el trazado de fincas (se repite cada
10 km).

**Segunda vuelta (feedback de Cris: le faltaba el pixel art del juego, la jugabilidad no le gustó).**
Paleta en escalones con tramado Bayer, nubes de dos tonos, cordillera en facetas, brillos en
anillos y cabina con contorno de 1 px. Barra de avance hacia la meta (solo cuenta lo que vas en
el rumbo) y el amanecer avanza con ella. Interacción: acelerador (nafta 60 L), AGUA de la tolva
(680 L, moja y deshace a los bichos cercanos), hielo en el carburador (AIRE CAL., si no se para
y hay que darle ARRANQUE, que arranca de suerte), manta que se prende del ala (sacudir la
palanca), baba de medusa en el parabrisas, cóndor en picada, enjambre de racimos, daño del
avión y aterrizaje al llegar. Teclas: flechas, Q/E acelerador, espacio agua, C aire caliente.

**Estado.** En curso: esperando que Cris la pruebe.

**Hallazgos.** Pendiente.
