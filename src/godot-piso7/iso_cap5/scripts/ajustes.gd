class_name Iso5Ajustes
## Los números para ajustar la muestra. Metros, segundos y metros por segundo.

const PPM := 26.0 ## píxeles por metro, los mismos de los personajes del juego
const ALTO := 360.0 ## alto del dibujo chico, más o menos: se redondea para que cada píxel sea un cuadrado entero
const ALTO_CELU := 310.0 ## en el teléfono, un poco más de cerca
const ALTO_DENTRO := 240.0 ## adentro del hospital, más cerrado
const BAJA := 0.32 ## a qué alto quedan las paredes que tapan
const ANGULO := -48.0 ## cuánto mira para abajo la cámara
const GIRO := 45.0
const ASOL := Vector3(0.72, 0.62, 0.34) ## dónde está la luna: recién salida, al este. Si cambia, cambiarlo en herramientas/ciudad.py
const NOCHE_LUZ := {"sol": Color("b4c4ec"), "fuerza": 0.70, "sombra": Color("5a6490"), "sombra_fuerza": 0.62, "aire": Color("6484d0"), "bruma": Color("1c2644"), "rayos": 0.10, "niebla": 0.22}
const TARDE_LUZ := {"sol": Color("ffc08c"), "fuerza": 0.85, "sombra": Color("8f8ab4"), "sombra_fuerza": 0.72, "aire": Color("f09870"), "bruma": Color("4a3458"), "niebla": 0.16} ## en el campamento, cuando llega
const ASOL_TARDE := Vector3(-0.80, 0.42, 0.30) ## por la cordillera
const CARGA := 1.35 ## a qué paso va llevando algo entre dos

const VISTAS := [1.0, 1.45, 2.0] ## las tres de la lupa: cuánto más grande se ve todo. Se redondea para que cada píxel siga siendo un cuadrado entero
const ACERCA := 0.4 ## segundos que tarda cada paso

# Tomero a pie
const CAMINA := 1.75
const CORRE := 3.7
const AGACHADO := 0.95
const APUNTANDO := 1.05
const VIDAS := 6
const CARTUCHOS := 30 ## los que tiene de más al empezar; la escopeta arranca cargada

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

# El FAL: al soltar, una ráfaga corta. Llega más lejos y derecho, pero hay pocas balas
const BALAS_FAL := 36
const RAFAGA := 3
const ENTRE_BALAS := 0.09
const FAL_ENTRE := 0.62
const FAL_ALCANCE := 21.0
const FAL_ABRE := 1.2
const FAL_ABRE_MAL := 5.0
const FAL_DANIO := 2.7
const RUIDO_FAL := 46.0

# Los que van con Tomero
const SIGUEN_PEGA := 1.7 ## la maza, la pala y el caño ayudan; no pelean por él
const SIGUEN_CADA := 1.5
const SOLDADO_DANIO := 2.2
const SOLDADO_CADA := 2.3
const PERRO_MUERDE := 1.5
const PERRO_CADA := 2.6
const PERRO_TIENE := Vector2(1.5, 2.2) ## si se lo mandan, cuánto lo tiene agarrado al zombie
const PERRO_ORDEN := 11.0 ## hasta dónde se le puede señalar uno
const PERRO_BUSCA := 24.0 ## hasta dónde encuentra cosas
const PERRO_MIMO := 35.0 ## cada cuánto se lo puede acariciar

# Clara, a la vuelta
const CLARA_VIDAS := 4
const CLARA_SANA := 11.0 ## segundos sin que la toquen para recuperar uno
const CLARA_CORRE := 2.6

# La horda del Gómez: los números de asedio.gd, el del capítulo publicado
const ASEDIO_HAY := Vector2(3, 15) ## cuántos hay a la vez, al principio y al final
const ASEDIO_CRECE := 36.0
const ASEDIO_CADA := Vector2(2.6, 0.7)
const ASEDIO_VIDA := 1.5
const ASEDIO_CERCA := 5.0
const ASEDIO_ENCIMA := 5
const ASEDIO_RODEADO := 8
const ASEDIO_AHOGO := 4.0
const ASEDIO_MINIMO := 32.0
const ASEDIO_MAXIMO := 95.0
const ASEDIO_SE_VAN := [0.0, 0.12, 0.32, 0.58, 0.84, 1.0] ## qué parte se fue con cada campanada
const CAMPANADAS := 8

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
const DUDA := 2.8 ## segundos que se queda mirando donde oyó el ruido
const DUDA_CAMINA := 1.15 ## cuánto más rápido que de costumbre va hasta ahí
const SIGNO := 1.3 ## segundos que se ve el "!"
const AGARRE := 0.4 ## de cada diez manotazos, cuántos terminan en agarre
const AGARRE_SUELTA := 9.0 ## toques para zafarse
const AGARRE_MUERDE := 1.7

# El Forense, el jefe de la morgue
const FORENSE_TANDA := 14.0 ## lo que aguanta cada una de las cinco tandas: dos ráfagas del FAL en la boca del pecho
const FORENSE_ESPALDA := 0.35 ## por atrás no está la boca: cuánto le hace un tiro
const FORENSE_LLEGA := 3.0 ## hasta dónde alcanzan las manos
const FORENSE_PASO := 1.0
const FORENSE_APURA := 1.7 ## si está lejos, viene más rápido
const FORENSE_GIRA := 1.5 ## radianes por segundo: se le puede dar la vuelta
const FORENSE_FRENTE := 0.75 ## cuánto se gira hacia la cámara, en radianes, para que se le vea el pecho
const FORENSE_PAUSA := Vector2(1.1, 1.9)
const FORENSE_MAZAZO := 2
const FORENSE_REVOLEA := 8.5
const FORENSE_RABIA := 0.55 ## con qué parte de la vida ruge y se pone más rápido
const FORENSE_APURO := 1.35
const FORENSE_SIN_PAUSA := 0.65
const FORENSE_CARGADOR := 8 ## las balas que hay al lado de la planilla
const FORENSE_MUSICA := 0.6 ## el volumen de la cinemática, los cajones y la pelea, que son una sola música
const FORENSE_BALAS := 24 ## con cuántas del FAL se vuelve a empezar la pelea, como mínimo

# La camioneta por la Costanera: los números del viaje publicado, llevados a metros
const VIAJE_AGUANTE := 10.0
const VIAJE_VEL := 11.0
const VIAJE_MIN := 6.0
const VIAJE_MAX := 15.0
const VIAJE_ACELERA := 6.0
const VIAJE_FRENA := 11.0
const VIAJE_DOBLA := 6.4 ## a cuánto se corre para el costado
const VIAJE_ESPERA := 0.5
const VIAJE_ARREGLA := 3.0
const VIAJE_PREMIO := 4 ## balas del FAL, si llega con más de la mitad
