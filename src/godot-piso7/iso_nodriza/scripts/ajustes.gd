class_name IsoMAjustes
## Los números de la batalla en la nave. Los de Tomero y sus armas son los del Cap. 5 (iso_cap5/scripts/ajustes.gd). Metros y segundos.

## El orden de las partes. PROPUESTA NUESTRA: para cambiarlo alcanza con mover los nombres.
const ORDEN := ["escudos", "tubo", "nidos", "energia", "otro", "nucleo", "salida"]
const NOMBRES := {"escudos": "TOMERO: LOS ESCUDOS", "tubo": "JOSEFA: EL TUBO", "nidos": "TOMERO: LOS NIDOS", "energia": "JOSEFA: LA ENERGÍA", "otro": "TOMERO CONTRA TOMERO", "nucleo": "EL NÚCLEO", "salida": "LA SALIDA"}
## PROPUESTA NUESTRA: al terminar la pelea contra sí mismo se apaga todo y no se sabe cuál de los dos quedó. En falso, se lo ve caer.
const DUDA := true

# Los drones
const DRON := {"vida": 9.0, "vel": 3.0, "alto": 1.55, "lejos": 5.2, "avisa": 0.75, "cada": Vector2(2.0, 3.4), "bala": 8.5, "agarra": 0.24}
const RONDA_VEL := 1.25
const RONDA_VE := 6.0 ## hasta dónde llega la luz del que ronda entre los tubos
const RONDA_ABRE := 0.42
const RONDA_TARDA := 0.85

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

# El otro
const OTRO := {"vida": 50.0, "camina": 1.75, "corre": 3.5, "avisa": 0.72, "recarga": 1.7, "esquiva": 0.5, "escopeta": 2, "fal": 1}

# El núcleo
const NUCLEO_ABIERTO := 5.0
const RAFAGA_CADA := 1.15

# La salida
const DERRUMBE := 2.75 ## a qué velocidad viene el derrumbe (corriendo se va a 3,7)
