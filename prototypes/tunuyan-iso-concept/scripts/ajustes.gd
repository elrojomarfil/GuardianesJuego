# PROTOTYPE - NOT FOR PRODUCTION
class_name Ajustes
## Los números para ajustar la muestra. Metros, segundos y metros por segundo.

const PPM := 26.0 ## píxeles por metro, los mismos de los personajes del juego
const ALTO := 360.0 ## alto del dibujo chico, más o menos: se redondea para que cada píxel sea un cuadrado entero
const ALTO_CELU := 310.0 ## en el teléfono, un poco más de cerca
const ANGULO := -48.0 ## cuánto mira para abajo la cámara
const GIRO := 45.0
const ASOL := Vector3(0.80, 0.52, -0.30) ## hacia dónde está el sol. Si cambia, volver a correr herramientas/sol.py
const SOL := Color("ffd29a")
const SOL_FUERZA := 1.72
const SOMBRA := Color("6c7cc4") ## el color de lo que no toca el sol
const SOMBRA_FUERZA := 0.72

# Tomero a pie
const CAMINA := 1.75
const CORRE := 3.7
const AGACHADO := 0.95
const APUNTANDO := 1.05
const EN_EL_AGUA := 0.55 ## cuánto baja la velocidad
const VIDAS := 6
const CARTUCHOS := 6 ## los que tiene de más al empezar; la escopeta arranca cargada

# La escopeta
const ENTRE_TIROS := 0.55
const RECARGA := 1.5
const ALCANCE := 13.0
const ABRE := 7.0 ## grados para cada lado, apuntando un rato
const ABRE_MAL := 17.0 ## recién levantada o caminando
const AFINA := 0.8 ## lo que tarda en cerrarse
const DANIO_CERCA := 10.0
const DANIO_LEJOS := 2.6
const RUIDO_TIRO := 42.0

# De cerca
const CULATAZO := 2.6
const CULATAZO_LEJOS := 1.45
const EMPUJON_LEJOS := 1.5

# El caballo
const PASO := 1.6
const TROTE := 4.0
const GALOPE := 9.2
const ACELERA := 4.2
const AFLOJA := 3.2
const FRENA := 10.5
const DOBLA_PASO := 2.7 ## radianes por segundo; al galope dobla más abierto
const DOBLA_GALOPE := 1.35
const SALTO := 4.3
const PESO := 11.0
const PISA := 5.2 ## desde esta velocidad se los lleva puestos
const RUIDO_PASO := 1.6
const RUIDO_TROTE := 8.0
const RUIDO_GALOPE := 19.0

# Los poseídos
const ZOMBIE := {
	"poseido": {"vida": 7.0, "vel": 1.15, "corre": 2.5},
	"mujer": {"vida": 6.0, "vel": 1.25, "corre": 2.8},
	"gordo": {"vida": 12.0, "vel": 0.9, "corre": 1.7},
	"viejita": {"vida": 5.0, "vel": 0.8, "corre": 1.5},
}
const VE := 11.0 ## hasta dónde ven, de frente
const VE_AGACHADO := 4.0
const OLVIDA := 9.0
const AGARRE := 0.4 ## de cada diez manotazos, cuántos terminan en agarre
const AGARRE_SUELTA := 9.0 ## toques para zafarse
const AGARRE_MUERDE := 1.7
