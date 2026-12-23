class_name Ajustes
extends Resource
## Todo lo que se ajusta de la prueba. Se edita en Godot abriendo datos/ajustes.tres.

@export_group("Josefa")
@export var vida := 6
@export var camina := 44.0
@export var corre := 92.0
@export var salto := 185.0
@export var gravedad := 540.0
@export var vidas := 3
@export var repta := 16.0
@export var para_tirarse := 0.45 ## segundos agachada hasta echarse al piso
@export var balas := 15 ## las que trae la pistola de Ramírez
@export var cargador := 15
@export var balas_minimas := 6 ## con las que vuelve si la alcanzan
@export var espera_tiro := 0.35
@export var alcance_tiro := 230.0
@export var danio_cerca := 3
@export var danio_lejos := 2

## Piña, gancho y patada: cuánto dura, cuándo pega, hasta dónde llega y cuánto saca.
@export var combo: Array[Dictionary] = [
	{"pose": "pjab", "dura": 0.3, "pega": 0.13, "llega": 24.0, "saca": 1, "empuja": 40.0},
	{"pose": "pgancho", "dura": 0.36, "pega": 0.18, "llega": 24.0, "saca": 2, "empuja": 60.0},
	{"pose": "ppatada", "dura": 0.46, "pega": 0.17, "llega": 30.0, "saca": 3, "empuja": 120.0}]
@export var barreta_llega := 8.0
@export var barreta_saca := 1

@export_group("Pelea")
@export var esquive_largo := 46.0 ## cuánto se desliza; si va hacia Ramírez, lo pasa por abajo
@export var esquive_atras := 32.0 ## el paso atrás, sin la palanca
@export var esquive_libre := 0.34 ## segundos en los que no la pueden tocar
@export var esquive_pausa := 0.2 ## hasta que puede esquivar otra vez
@export var a_tiempo := 0.32 ## cuánto antes del golpe hay que esquivar para que él quede descolocado
@export var contra_saca := 5 ## el contragolpe a mano o con la barreta
@export var contra_tiro := 6 ## el contragolpe con la pistola, que gasta una bala
@export var lento := 0.3 ## a qué velocidad va todo en la cámara lenta
@export var remate_cerca := 90.0 ## desde qué distancia se puede rematar
@export var remate_zoom := 1.45 ## cuánto se acerca la cámara en el remate

@export_group("Cosas")
@export var bateria := 300.0 ## segundos que dura la linterna con pilas nuevas
@export var bateria_baja := 0.2 ## desde qué parte de la carga empieza a titilar
@export var bateria_minimo := 0.3 ## cuánto alumbra sin pilas
@export var botiquin_cura := 3
@export var agua_cura := 1
@export var ascensor_cada := Vector2(9, 16) ## cada cuántos segundos se oye el ruido del hueco
@export var musica_vol := 0.565 ## lo mismo que en el juego de siempre (lo mide herramientas/grabar_sonidos.js)
@export var musica_pieza := 0.4 ## cuánto queda de la música adentro de las piezas
@export var de_costado := 0.75 ## cuánto se corren los sonidos hacia su lado: 0 todo al medio, 1 del todo a un parlante
@export var ascensor_adentro := 0.55 ## en el 7 A se oye menos
@export var apagon_solo := 30.0 ## si no mira por la ventana, la luz se corta sola a los tantos segundos

@export_group("Ramírez")
@export var r_vida := 26
@export var r_piso := 74.0
@export var r_trepa := 64.0
@export var r_techo := 58.0
@export var r_gravedad := 640.0
@export var r_tiempo_piso := 2.6
@export var r_alcance := 36.0
@export var r_pausa := 0.9
@export var r_acecha := 0.55
@export var r_pega := 0.45 ## lo que tarda en bajar la garra: es el tiempo para esquivar
@export var r_descoloca := 1.2 ## cuánto queda abierto cuando le esquivan el golpe
@export var r_rendido := 4.0 ## cuánto espera el remate antes de morirse solo

@export_group("Luz")
@export var ambiente := Vector3(0.06, 0.066, 0.108)
@export var cielo := Vector3(0.018, 0.021, 0.038)
@export var luna_color := Vector3(0.5, 0.64, 1.05)
@export var luna_dir := Vector3(-34, 80, -150)
## Cuánto se nota la luz que rebota y los rincones oscuros que calculó Blender.
@export var rebote := 0.75
@export var rincones := 1.0
@export var luna_volumen := 0.0042
@export var linterna_color := Vector3(1.0, 0.933, 0.824)
@export var linterna_fuerza := 4.2
@export var linterna_largo := 330.0
@export var linterna_volumen := 0.006
@export var hacia_fondo := 0.3
@export var linterna_aire := 300.0 ## hasta dónde se ve el haz en el aire
@export var linterna_sombra := 0.9 ## cuánto oscurece lo que se cruza en el haz
@export var cartel_salida := 0.6 ## la luz verde de SALIDA

@export_group("Cámara")
@export var ojo_y := 84.0
@export var sigue := 0.4
@export var deriva := 5.0
@export var mira := 14.0
