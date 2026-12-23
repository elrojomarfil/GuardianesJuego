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
	{"pose": "jab", "dura": 0.28, "pega": 0.12, "llega": 24.0, "saca": 1, "empuja": 40.0},
	{"pose": "gancho", "dura": 0.33, "pega": 0.17, "llega": 24.0, "saca": 1, "empuja": 60.0},
	{"pose": "patada", "dura": 0.44, "pega": 0.2, "llega": 30.0, "saca": 2, "empuja": 120.0}]
@export var barreta_llega := 8.0
@export var barreta_saca := 1

@export_group("Cosas")
@export var bateria := 300.0 ## segundos que dura la linterna con pilas nuevas
@export var bateria_baja := 0.2 ## desde qué parte de la carga empieza a titilar
@export var bateria_minimo := 0.3 ## cuánto alumbra sin pilas
@export var botiquin_cura := 3
@export var agua_cura := 1
@export var ascensor_cada := Vector2(9, 16) ## cada cuántos segundos se oye el ruido del hueco
@export var ascensor_vol := 0.3
@export var ascensor_adentro := 0.55 ## en el 7 A se oye menos
@export var apagon_solo := 30.0 ## si no mira por la ventana, la luz se corta sola a los tantos segundos

@export_group("Ramírez")
@export var r_vida := 14
@export var r_piso := 74.0
@export var r_trepa := 64.0
@export var r_techo := 58.0
@export var r_gravedad := 640.0
@export var r_tiempo_piso := 2.6
@export var r_alcance := 36.0
@export var r_pausa := 0.9
@export var r_acecha := 0.55

@export_group("Luz")
@export var ambiente := Vector3(0.18, 0.195, 0.3)
@export var cielo := Vector3(0.05, 0.058, 0.1)
@export var luna_color := Vector3(0.72, 0.9, 1.42)
@export var luna_dir := Vector3(-34, 80, -150)
## Cuánto se nota la luz que rebota y los rincones oscuros que calculó Blender.
@export var rebote := 1.7
@export var rincones := 1.0
@export var luna_volumen := 0.005
@export var linterna_color := Vector3(1.0, 0.933, 0.824)
@export var linterna_fuerza := 2.5
@export var linterna_largo := 330.0
@export var linterna_volumen := 0.0125
@export var hacia_fondo := 0.3

@export_group("Cámara")
@export var ojo_y := 84.0
@export var sigue := 0.4
@export var deriva := 5.0
@export var mira := 14.0
