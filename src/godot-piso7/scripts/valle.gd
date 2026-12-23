class_name Valle
extends Planta
## El Valle de Uco de noche: los Caps. 1 y 2 a pie. La acequia de tierra, las casas, los viñedos y, atrás, la cordillera y el portal.
## Lo modelan herramientas/exportar_valle.js y herramientas/modelar_valle.py; el cielo sale de herramientas/cielo.py.

const NUMERO := 10
const LARGO := 3960.0
const COMPUERTAS := [610.0, 980.0, 1460.0, 1900.0]
const SUBE := 11.0 ## cuánto se levanta la hoja de una compuerta
const LUNA := Vector3(34, 58, -62)

var agua := -200.0 ## hasta qué x llegó el agua
var ola := -9999.0 ## por dónde va la ola del final
var abiertas: Array[float] = [0.0, 0.0, 0.0, 0.0] ## cuánto se levantó cada compuerta, de 0 a 1
var alba := 0.0 ## de noche (0) a que amanece (1)
var portal := 1.0
var _datos: Dictionary = Datos.json("res://datos/valle.json")
var _luces_fijas: Array = _datos.luces
var _cielo := ShaderMaterial.new()
var _agua := ShaderMaterial.new()

func _init() -> void:
	numero = NUMERO

func archivo() -> String:
	return "valle"

func exterior() -> bool:
	return true

func topes() -> Array:
	return [-20, LARGO + 20]

func _puebla() -> void:
	_cielo.shader = preload("res://shaders/cielo.gdshader")
	_cielo.set_shader_parameter("uCapas", preload("res://arte/cielo.png"))
	_cielo.render_priority = -10
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	_malla("Cielo", q, _cielo, Vector3.ZERO)
	_agua.shader = preload("res://shaders/agua.gdshader")
	var p := PlaneMesh.new()
	p.size = Vector2(2600, 78)
	p.subdivide_width = 520
	p.subdivide_depth = 3
	_malla("Agua", p, _agua, Datos.p3(1100, Datos.PISO + 3.0, -79))

func _malla(nombre: String, malla: Mesh, mat: ShaderMaterial, donde: Vector3) -> void:
	var n := MeshInstance3D.new()
	n.name = nombre
	n.mesh = malla
	n.material_override = mat
	n.position = donde
	n.layers = 1
	n.custom_aabb = AABB(Vector3(-9000, -3000, -3000), Vector3(18000, 6000, 6000))
	add_child(n)
	materiales.append(mat)

func camara() -> Vector2:
	return Vector2(0, LARGO)

func paredes() -> Vector2:
	return Vector2(-400, LARGO + 400)

func muro() -> Vector4:
	return Vector4.ZERO

func limites() -> Vector2:
	return Vector2(6, LARGO - 60)

## Las hojas de las compuertas, los molinos y lo que cuelga de los aleros.
func mover_puertas(_dt: float) -> void:
	for g in _grupos:
		var tipo: String = g.tipo
		var n: Node3D = g.nodo
		if tipo.begins_with("compuerta"):
			n.position.y = (g.pivote as Vector3).y + abiertas[int(tipo.right(1))] * SUBE
		elif tipo.begins_with("molino"):
			n.rotation.z = -j.tiempo * 0.7
		elif tipo.begins_with("colgante"):
			n.rotation.z = sin(j.tiempo * 1.1 + (g.pivote as Vector3).x) * 0.05
		elif tipo in ["fijo", "muebles"]: # lo que está lejos de la cámara no se dibuja
			n.visible = true

## La llama de cada luz titila distinto.
func _titila(i: int) -> float:
	return 0.86 + 0.09 * sin(j.tiempo * 7.0 + i * 5.0) + 0.05 * sin(j.tiempo * 17.0 + i * 3.0)

func luces(pone: Callable) -> void:
	var medio := j.cam_x + j.ancho / 2.0
	for i in _luces_fijas.size():
		var q: Dictionary = _luces_fijas[i]
		var x := float(q.x)
		if absf(x - medio) > j.ancho / 2.0 + 180.0:
			continue
		var k := _titila(i)
		match q.tipo: # .30 en la última: el paisaje ya las tiene calculadas y solo alumbran a los que se mueven
			"fuego": pone.call(Vector3(x, Datos.PISO - 13.0, -3), 190.0, Vector3(4.4, 1.9, 0.62) * k, 0.3)
			"farol": pone.call(Vector3(x, Datos.PISO - 59.0, -3), 200.0, Vector3(3.0, 1.85, 0.84) * k, 0.3)

func luz() -> Dictionary:
	var k := maxf(0.0, 1.0 - j.cam_x / 1700.0) * portal
	return {"uExt": 1.0, "uAmb": Vector3(0.2, 0.25, 0.4), "uCie": Vector3(0.05, 0.07 + 0.09 * k, 0.13 + 0.03 * k), "uLunaD": LUNA, "uLunaC": Vector3(0.5, 0.66, 1.05), "uVen": Vector4.ZERO, "uLamp": Vector4.ZERO,
		"uZF": 2000.0, "TECHO": -400.0, "uRincon": 1.0, "uFaro": Vector3(1.0, 0.6, 0.28) * _titila(0), "uHasta": agua, "uOla": ola, "uAbiertas": _donde_abiertas(), "uAlba": alba, "uPortal": portal}

func _donde_abiertas() -> Vector4:
	var v := Vector4(-9999, -9999, -9999, -9999)
	for i in 4:
		if abiertas[i] > 0.5:
			v[i] = COMPUERTAS[i]
	return v

func musica() -> String:
	return "camino"
