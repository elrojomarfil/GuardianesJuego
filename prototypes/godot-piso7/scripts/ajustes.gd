class_name Ajustes
extends Resource
## Todo lo que se ajusta de la prueba. Se edita en Godot abriendo datos/ajustes.tres.

@export_group("Josefa")
@export var vida := 6
@export var camina := 44.0
@export var corre := 92.0
@export var salto := 185.0
@export var gravedad := 540.0
@export var balas := 15
@export var espera_tiro := 0.35
@export var alcance_tiro := 230.0
@export var danio_cerca := 3
@export var danio_lejos := 2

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
