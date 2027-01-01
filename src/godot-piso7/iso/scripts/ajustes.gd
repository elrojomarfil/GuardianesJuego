class_name IsoAjustes
## Los números para ajustar la muestra. Metros, segundos y metros por segundo.

const PPM := 26.0 ## píxeles por metro, los mismos de los personajes del juego
const ALTO := 360.0 ## alto del dibujo chico, más o menos: se redondea para que cada píxel sea un cuadrado entero
const ALTO_CELU := 310.0 ## en el teléfono, un poco más de cerca
const ANGULO := -48.0 ## cuánto mira para abajo la cámara
const GIRO := 45.0
const ASOL := Vector3(0.80, 0.52, -0.30) ## hacia dónde está el sol. Si cambia, volver a correr herramientas/sol.py
## La luz de cada hora: la tarde, el sol que se va, la noche y el alba. sombra es el color de lo que no toca el sol; aire, el de los rayos
const HORAS := [
	{"sol": Color("ffd29a"), "fuerza": 1.72, "asol": ASOL, "sombra": Color("6c7cc4"), "sombra_fuerza": 0.72, "aire": Color("ffc77a"), "bruma": Color("8c85a8"), "rayos": 0.52, "niebla": 0.10},
	{"sol": Color("ff8648"), "fuerza": 1.45, "asol": Vector3(0.86, 0.34, -0.30), "sombra": Color("5a5298"), "sombra_fuerza": 0.62, "aire": Color("ff8a48"), "bruma": Color("6c4468"), "rayos": 0.46, "niebla": 0.18},
	{"sol": Color("8cb0ff"), "fuerza": 0.62, "asol": Vector3(-0.42, 0.74, -0.46), "sombra": Color("3a4c94"), "sombra_fuerza": 0.58, "aire": Color("5474c8"), "bruma": Color("18223e"), "rayos": 0.10, "niebla": 0.26},
	{"sol": Color("ffc4a0"), "fuerza": 1.35, "asol": Vector3(0.82, 0.44, -0.30), "sombra": Color("7c8ad0"), "sombra_fuerza": 0.78, "aire": Color("ffb48c"), "bruma": Color("a49ab8"), "rayos": 0.42, "niebla": 0.24}]

# Tomero a pie
const CAMINA := 1.75
const CORRE := 3.7
const AGACHADO := 0.95
const APUNTANDO := 1.05
const EN_EL_AGUA := 0.55 ## cuánto baja la velocidad
const VIDAS := 6
const CURA := 3 ## lo que devuelve un botiquín, como en el resto del juego
const CARTUCHOS := 6 ## los que tiene de más al empezar; la escopeta arranca cargada

# La escopeta
const ENTRE_TIROS := 0.55
const RECARGA := 1.5
const VISTAS := [1.0, 1.45, 2.0] ## las tres de la lupa: cuánto más grande se ve todo. Se redondea para que cada píxel siga siendo un cuadrado entero
const ACERCA := 0.4 ## segundos que tarda cada paso
const ABRE_AL_GALOPE := 6.0 ## a esta velocidad, aunque esté cerca, se abre del todo sola para ver lo que viene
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
# Lo que ven y lo que oyen está en iso_sigilo/scripts/ajustes.gd. Acá, lo de este campo:
const AL_PASO := 2.4 ## a caballo, más despacio que esto no les llama la atención
const VE_AL_PASO := 2.8 ## salvo así de cerca
const AL_GALOPE := 5.8 ## y más rápido que esto, al que está cerca no le quedan dudas
const OYE_GALOPE := 10.0
const LUZ := [1.0, 0.8, 0.4, 0.75] ## cuánta luz le da a Tomero a cada hora, como HORAS
const A_LA_SOMBRA := 0.55 ## y qué parte queda abajo de un árbol
const ADENTRO := 0.3
const RUIDO_CHAPOTEO := 7.0 ## caminar por la acequia
const RUIDO_CHAPOTEO_AGACHADO := 3.0
const AGARRE := 0.4 ## de cada diez manotazos, cuántos terminan en agarre
const AGARRE_SUELTA := 9.0 ## toques para zafarse
const AGARRE_MUERDE := 1.7

# La casa: la tarde y la noche (los números del nivel del juego)
const TARDE := 210.0 ## segundos de luz para juntar todo
const EN_BRAZOS := 2.1 ## cuánto camina con algo en brazos
const CLAVA := 1.9
const VECINO_CLAVA := 30.0 ## cada cuánto clava una él
const NOCHE := 78.0
const AGUANTA := 13.0 ## segundos que aguanta una entrada sin tapar
const TABLA := 9.0 ## y lo que suma cada tabla
const CADA := 5.2
const JUNTOS := 4
const FUEGO := 36.0
const SIN_FUEGO := 1.6 ## a oscuras empujan más fuerte
const SOSTIENE := 0.3
const CEDE := 0.1
const SE_ASUSTA := [3.0, 19.0, 34.0, 52.0, 68.0] ## a la noche, en qué segundos grita el caballo en el corral
