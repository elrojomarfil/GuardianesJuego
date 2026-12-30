# PROTOTYPE - NOT FOR PRODUCTION
class_name Ajustes
## Los números para ajustar la muestra. Metros, segundos y metros por segundo. Los de la pelea salen del piso 7 publicado (scripts/ajustes.gd), pasados a metros.

const PPM := 26.0 ## píxeles por metro, los mismos de los personajes del juego
const ALTO := 190.0 ## alto del dibujo chico, más o menos: se redondea para que cada píxel sea un cuadrado entero
const ALTO_CELU := 200.0
const ANGULO := -48.0
const GIRO := 45.0
const VISTAS := [1.0, 1.45, 2.0] ## las tres de la lupa
const ACERCA := 0.4
const BAJA := 0.32 ## a qué alto quedan las paredes que tapan

# Josefa
const CAMINA := 1.6
const CORRE := 3.4
const APUNTANDO := 0.95
const VIDAS := 6
const BATERIA := 300.0 ## segundos
const TITILA := 0.2 ## por debajo de esto, la linterna titila
const LUZ_MIN := 0.3 ## y nunca alumbra menos que esto
const NOCHE := 0.42 ## lo que se distingue cerca de ella sin ninguna luz
const LINTERNA_MIN := 0.55

# La pistola
const BALAS := 15
const CARGADOR := 15
const ENTRE_TIROS := 0.36
const RECARGA := 1.2
const ALCANCE := 14.0
const ABRE := 1.6 ## grados para cada lado, apuntando un rato
const ABRE_MAL := 9.0
const AFINA := 0.7
const DANIO := 1.0
const DANIO_MAL := 1.6 ## si está mal parado
const CULATAZO := 0.6
const EMPUJON_LEJOS := 1.6

# Ramírez
const R_VIDA := 16.0
const R_PISO := 2.75
const R_TECHO := 2.15
const R_RENGO := 0.68 ## con poca vida
const R_ALCANZA := 1.35
const R_PAUSA := 1.15
const R_TRAS_EMPUJON := 0.8 ## lo que tarda en volver a entrar
const R_SUBE := 4.5 ## después de tanto en el piso, trepa
const R_ACECHA := 1.15 ## arriba de ella, antes de caer: el aviso
const R_DESCOLOCA := 1.1
const R_AGARRA := 0.4
const R_RENDIDO := 4.0
const R_OLVIDA := 3.2
const AGARRE_TOQUES := 6.0 ## para sacárselo de encima
const AGARRE_CEDE := 0.16 ## lo que se pierde por segundo
const AGARRE_MUERDE := 1.3
const SIGNO := 1.1
