## 
class_name IsoVAjustes
## Los números para ajustar la muestra. Metros, segundos y metros por segundo.

const PPM := 26.0 ## píxeles por metro, los mismos de los personajes del juego
const ALTO := 360.0 ## alto del dibujo chico, más o menos: se redondea para que cada píxel sea un cuadrado entero
const ALTO_CELU := 310.0 ## en el teléfono, un poco más de cerca
const MUSICA_VALLE := 0.65 ## el volumen de la música del camino y de la pelea (de 0 a 1)
const MUSICA_PELEA := 0.72
const MUSICA_GALPON := 0.72 ## y en el Cap. 2: a pie y el vuelo
const MUSICA_VUELO := 0.75
const ANGULO := -48.0 ## cuánto mira para abajo la cámara
const GIRO := 45.0 ## para dónde mira: al noroeste
const ESPEJO := -1.0 ## -1: el dibujo se muestra dado vuelta, de izquierda a derecha: así el agua y Tomero van hacia la derecha, subiendo por la pantalla, en los dos capítulos (pedido de Cris). Los vuelos no: ya van para la derecha
const ASOL := Vector3(0.62, 0.60, -0.42) ## hacia dónde está la luna. Si cambia, volver a correr herramientas/sol.py
## La luz de cada hora: la noche y el alba. sombra es el color de lo que no toca la luna; aire, el de los rayos
const HORAS := [
	{"sol": Color("a4c2ff"), "fuerza": 0.92, "asol": ASOL, "sombra": Color("44589c"), "sombra_fuerza": 0.62, "aire": Color("6a8ce0"), "bruma": Color("16203c"), "rayos": 0.17, "niebla": 0.24},
	{"sol": Color("ffc4a0"), "fuerza": 1.35, "asol": Vector3(0.90, 0.40, 0.10), "sombra": Color("7c8ad0"), "sombra_fuerza": 0.78, "aire": Color("ffb48c"), "bruma": Color("a49ab8"), "rayos": 0.42, "niebla": 0.24}]

# Tomero a pie
const CAMINA := 1.75
const CORRE := 3.7
const AGACHADO := 0.95
const APUNTANDO := 1.05
const EN_EL_AGUA := 0.55 ## cuánto baja la velocidad
const VIDAS := 6
const CURA := 3 ## lo que devuelve un botiquín, como en el resto del juego
const CARTUCHOS := 6 ## los que tiene como mínimo al volver a empezar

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

# Los poseídos
const ZOMBIE := {
	"poseido": {"vida": 7.0, "vel": 1.15, "corre": 2.5},
	"mujer": {"vida": 6.0, "vel": 1.25, "corre": 2.8},
	"gordo": {"vida": 12.0, "vel": 0.9, "corre": 1.7},
	"viejita": {"vida": 5.0, "vel": 0.8, "corre": 1.5},
}
# Lo que ven y lo que oyen está en iso_sigilo/scripts/ajustes.gd. Acá, lo del campo:
const LUNA := 0.45 ## cuánta luz le da la luna a Tomero, de 0 a 1, lejos de cualquier lámpara
const ADENTRO := 0.1 ## y adentro de una casa
const EN_LA_ZANJA := 0.35 ## agachado en la acequia, qué parte de la distancia de siempre lo ven
const ZANJA_DE_CERCA := 2.0 ## más cerca que esto, desde el borde se ve el fondo
const RUIDO_CHAPOTEO := 7.0 ## caminar por el agua
const RUIDO_CHAPOTEO_AGACHADO := 3.0
const RUIDO_ACEQUIA := 9.0 ## el agua que llega por la acequia seca: van a mirar
const AGARRE := 0.4 ## de cada diez manotazos, cuántos terminan en agarre
const AGARRE_SUELTA := 9.0 ## toques para zafarse
const AGARRE_MUERDE := 1.7

const EN_BRAZOS := 2.1 ## lo que camina con el bidón a la espalda

# El valle
const INTENTOS := 3 ## vidas: a la tercera se empieza otra vez desde la casa
const PUNIO := 1.5
const MEDIAS_VUELTAS := 3 ## lo que hay que girar cada compuerta
const AGUA := 4.6 ## metros por segundo que corre por la acequia
const OLA := 8.5
const CAMPERA := 0.92 ## con la campera de cuero duele un 8 % menos

# El Ente (los números del juego; las distancias, a 26 píxeles por metro)
const ENTE := {"vida": 40.0, "ojo": 3.6, "ojo_lejos": 0.75, "ojo_carga": 9.0, "ojo_cierra": 2.3, "cuerpo": 1.0, "corte": 2.0, "brazo": 4, "brazo_crece": 11.0, "pata": 2, "cortes": [30.0, 20.0, 10.0], "ola": 17.0,
	"cd": 1.7, "despierta": 13.0, "se_ve": 20.0, "alcance": 16.0, "agarra": 8.5, "golpe": 4.4, "vel": 0.6, "amaga": 0.85, "alza": 2.6, "arrastra": 2.4, "rayo_carga": 1.7, "rayo_dura": 0.7, "rayo_dano": 2, "acido_g": 9.0, "charco": 3.5, "quema": 0.7, "zafa": 9.0}
