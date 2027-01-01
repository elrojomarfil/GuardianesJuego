class_name IsoMAjustes
## Los números de la batalla en la nave. Los de Tomero y sus armas son los del Cap. 5 (iso_cap5/scripts/ajustes.gd). Metros y segundos.

## El orden de las partes. PROPUESTA NUESTRA: para cambiarlo alcanza con mover los nombres.
const ORDEN := ["escudos", "tubo", "nidos", "energia", "otro", "nucleo", "salida"]
const NOMBRES := {"escudos": "TOMERO: LOS ESCUDOS", "tubo": "JOSEFA: EL TUBO", "nidos": "TOMERO: LOS NIDOS", "energia": "JOSEFA: LA ENERGÍA", "otro": "TOMERO CONTRA TOMERO", "nucleo": "EL NÚCLEO", "salida": "LA SALIDA"}
# Los drones
const TROTA := 2.2 ## Josefa, si corre mientras apunta o tira
const DRON := {"vida": 9.0, "vel": 3.0, "alto": 1.55, "lejos": 5.2, "avisa": 0.75, "cada": Vector2(2.0, 3.4), "bala": 8.5, "agarra": 0.24}
const RONDA_VEL := 1.25
const RONDA_VE := 6.0 ## hasta dónde llega la luz del que ronda entre los tubos
const RONDA_ABRE := 0.42
const RONDA_TARDA := 0.85
const RONDA_AVISA := 9.0 ## hasta dónde le avisa a otro
const V_ESQUIVA := 0.6 ## de las descargas que les tiran, cuántas intentan esquivar los voluntarios

# El sigilo. Lo demás está en iso_sigilo/scripts/ajustes.gd
const PENUMBRA := 0.12 ## cuánto se lo ve sin ninguna luz cerca
const ALUMBRA := 0.3 ## cuánto suman las luces de la nave
const CHAPOTEA := 6.5 ## a cuántos metros se oye caminar en el agua; corriendo, el doble
const CHAPOTEA_AGACHADO := 1.6
const TAPA_LINTERNA := 0.35 ## agachado, cuánto queda de la linterna
const LOS_BUSCAN := 14.0 ## rotas las bombas, cuánto tardan los que quedan en ir a buscar a Josefa

# Lo que se rompe
const VIDA := {"ancla": 26.0, "corazon": 14.0, "nido": 15.0, "conducto": 13.0, "ojo": 24.0}
const NIDO_CERRADO := 4.2
const NIDO_ABIERTO := 4.6

# El arma de plasma: no lleva balas, se calienta
const PLASMA := {"danio": 3.4, "vel": 17.0, "cada": 0.27, "calor": 0.17, "enfria": 0.42, "trabada": 1.5}
const GOLPES_VIDRIO := 9

# La gravedad
const INCLINA := [0.0, 0.05, -0.07, 0.10, -0.13, 0.16] ## cuánto gira la cámara con cada conducto roto (radianes)
const ARRASTRA := 5.2 ## por radián: cuánto empuja al que está parado
const ARCO := Vector2(1.5, 1.7) ## cuánto dura prendida y cuánto apagada la descarga

# Tomero contra sí mismo. Las copias repiten cada una "cada" segundos más tarde que la anterior
const ECO := {
	"cada": 4.4, "centro": Vector2(13, 49), "radio": 0.95, "queda": 1.2, ## cuánto sigue prendido un disco cuando se bajan
	"discos": [Vector2(13, 54.6), Vector2(19.4, 49), Vector2(13, 43.4), Vector2(6.6, 49)], "etapas": [[0, 1], [1, 2, 3], [0, 1, 2, 3]],
	"gracia": 9.0, "primera": 5.0, "suelta": 15.0, ## cada cuánto se suelta una
	"avisa": 1.3, "corre": 2.5, "cansa": 13.0}

# El núcleo
const NUCLEO_ABIERTO := 5.0
const RAFAGA_CADA := 1.15

# La salida
const DERRUMBE := 2.75 ## a qué velocidad viene el derrumbe (corriendo se va a 3,7)
