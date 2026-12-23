class_name Avioneta
extends Node3D
## La avioneta del fumigador, un modelo de verdad (herramientas/avioneta.py): gira la hélice, abre las aletas del capó, se inclina y deja
## su sombra. El origen es donde apoyan las ruedas. Mira a la derecha con rumbo 0 y hacia el fondo con rumbo PI / 2.

const PARADA := 0.119 ## la trompa en alto, apoyada en la rueda de cola
const TAPA := Vector3(6, 41, 0) ## la boca de la tolva, desde las ruedas
const ESCAPE := Vector3(20, 17, -10)
const CAPO := Vector3(34, 30, 0)

var materiales: Array[ShaderMaterial] = []
var rumbo := 0.0
var cabeceo := PARADA
var alabeo := 0.0
var escala := 1.0
var vueltas := 0.0 ## cuánto gira la hélice, en radianes por segundo
var aletas := 0.0 ## de 0 (cerradas) a 1
var calor := 0.0
var piso := Datos.PISO ## dónde cae la sombra
var luna := Vector3(34, 58, -62) ## hacia dónde va la luz
var _partes := {}
var _m := ShaderMaterial.new()
var _disco := MeshInstance3D.new()
var _sombra := MeshInstance3D.new()

func armar(j: Juego) -> void:
	var atlas: Texture2D = preload("res://arte/atlas-avioneta.png")
	_m.shader = preload("res://shaders/avioneta.gdshader")
	_m.set_shader_parameter("uAt", atlas)
	var vidrio := ShaderMaterial.new()
	vidrio.shader = preload("res://shaders/vidrio.gdshader")
	var guia := j.guia_de(atlas)
	guia.set_shader_parameter("uEntero", 1.0)
	for d: Dictionary in (load("res://datos/avioneta.res") as Piso).grupos:
		var eje := Node3D.new()
		eje.name = (d.tipo as String).capitalize()
		eje.position = d.pivote
		add_child(eje)
		_partes[d.tipo] = eje
		for par: Array in ([[vidrio, 1]] if d.tipo == "vidrio" else [[_m, 1], [guia, 2]]):
			var n := MeshInstance3D.new()
			n.mesh = d.malla
			n.material_override = par[0]
			n.layers = par[1]
			eje.add_child(n)
	var dm := ShaderMaterial.new()
	dm.shader = preload("res://shaders/helice.gdshader")
	var q := QuadMesh.new()
	q.size = Vector2(50, 50)
	q.orientation = PlaneMesh.FACE_X
	_disco.mesh = q
	_disco.material_override = dm
	_disco.position = (_partes.helice as Node3D).position
	add_child(_disco)
	var sm := ShaderMaterial.new()
	sm.shader = preload("res://shaders/sombra.gdshader")
	sm.set_shader_parameter("uDibujo", preload("res://arte/sombra-avioneta.png"))
	var p := PlaneMesh.new()
	p.size = Vector2(256, 256)
	p.center_offset = Vector3(-24, 0, 0)
	_sombra.mesh = p
	_sombra.material_override = sm
	_sombra.top_level = true
	add_child(_sombra)
	materiales = [_m, vidrio, dm, sm]
	con_piloto(false)

func con_piloto(si: bool) -> void:
	(_partes.piloto as Node3D).visible = si

## Las ruedas en ese punto del juego.
func poner(x: float, y: float, z: float) -> void:
	position = Datos.p3(x, y, z)

## Un punto de la avioneta (hacia la trompa, para arriba, hacia el fondo) en medidas del juego.
func punto(p: Vector3) -> Vector3:
	var g := global_transform * Vector3(p.x, p.y, -p.z)
	return Vector3(g.x, -g.y, -g.z)

func paso(dt: float) -> void:
	basis = (Basis(Vector3.UP, rumbo) * Basis(Vector3.BACK, cabeceo) * Basis(Vector3.RIGHT, alabeo)).scaled(Vector3.ONE * escala)
	var rapida := smoothstep(14.0, 34.0, vueltas)
	var h: Node3D = _partes.helice
	h.rotation.x = wrapf(h.rotation.x + vueltas * dt, 0.0, TAU)
	for n in h.get_children(): # girando rápido se ve el disco; el cono queda
		(n as Node3D).scale = Vector3(1, 1.0 - rapida * 0.72, 1.0 - rapida * 0.72)
	_disco.visible = rapida > 0.0
	(_disco.material_override as ShaderMaterial).set_shader_parameter("uGira", rapida)
	(_partes.aleta1 as Node3D).rotation.y = -aletas * 0.75
	(_partes.aleta2 as Node3D).rotation.y = aletas * 0.75
	_m.set_shader_parameter("uCalor", calor)
	var g := global_position
	var alto := maxf(0.0, g.y + piso)
	_sombra.global_transform = Transform3D(Basis(Vector3.UP, rumbo).scaled(Vector3.ONE * escala), Vector3(g.x + luna.x / luna.y * alto, -piso + 0.7, g.z - luna.z / luna.y * alto))
	(_sombra.material_override as ShaderMaterial).set_shader_parameter("uCuanta", 0.55 * exp(-alto * 0.006))
