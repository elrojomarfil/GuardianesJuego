class_name Portada
extends Node3D
## La portada: la torre sobre la Ciudad de noche, con lluvia y la cordillera. La cámara está fija (pedido de Cris): se mueven la lluvia, las
## nubes, los autos y las luces. Los modelos salen de herramientas/exportar_portada.js y modelar_portada.py; el menú son las letras de menu.gd.

const OJO := 128.0
const SUELO := 348.0 ## la calle
const ESCALA := 0.575 ## la torre está medida a 8 px por metro y se ve a 4,6
const PUNTA := -129.0 ## la antena, en las medidas de la torre

var j: Juego
var materiales: Array[ShaderMaterial] = []
const NUBES := [[1.6, 0.0, 66.0, 380.0, 3.0], [2.6, 0.0, 84.0, 460.0, 11.0], [4.0, 0.0, 108.0, 560.0, 25.0]] ## como en el valle (valle.gd)
var _cielo := ShaderMaterial.new()
var _autos := MultiMesh.new()
var _auto: Array[Dictionary] = []
var _nodo := {}

func armar(juego: Juego) -> void:
	j = juego
	name = "Portada"
	var atlas: Texture2D = preload("res://arte/atlas-portada.png")
	var m := j.material_de(atlas)
	m.set_shader_parameter("uLuz", preload("res://arte/luz-portada.png"))
	var g := j.guia_de(atlas)
	materiales.append(m)
	for d: Dictionary in Piso.trae("portada").grupos:
		var eje := Node3D.new()
		add_child(eje)
		for par: Array in [[m, 1], [g, 2]]:
			var n := MeshInstance3D.new()
			n.mesh = d.malla
			n.material_override = par[0]
			n.layers = par[1]
			eje.add_child(n)
		_nodo[d.tipo] = eje
	_cielo.shader = preload("res://shaders/cielo_portada.gdshader")
	Tormenta.pone_sierra(_cielo, 1240.0) # el Cordón del Plata, que es lo que se ve desde la Ciudad
	_cielo.set_shader_parameter("uNubes", Tormenta.NUBES)
	_cielo.render_priority = -10
	var cuadro := QuadMesh.new()
	cuadro.size = Vector2.ONE
	_suelto(cuadro, _cielo)
	var agua := ShaderMaterial.new()
	agua.shader = preload("res://shaders/lluvia.gdshader")
	agua.set_shader_parameter("uViento", j.ajustes.portada_viento)
	_suelto(gotas(j.ajustes.portada_lluvia), agua)
	_arma_autos()
	_nodo.ventana.visible = false # la ventana de Josefa, del menú de antes
	visible = false

func _suelto(malla: Mesh, mat: ShaderMaterial) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = malla
	n.material_override = mat
	n.custom_aabb = AABB(Vector3(-20000, -3000, -9000), Vector3(60000, 6000, 18000))
	add_child(n)
	materiales.append(mat)
	return n

## Una tirita de un píxel por gota; lo demás lo hace el shader con cuatro números al azar.
static func gotas(cuantas: int) -> ArrayMesh:
	var azar := RandomNumberGenerator.new()
	azar.seed = 7
	var pts := PackedVector3Array()
	var az := PackedFloat32Array()
	for i in cuantas:
		var q := [azar.randf(), azar.randf(), azar.randf(), azar.randf()]
		for e: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
			pts.append(Vector3(e.x, e.y, 0))
			az.append_array(PackedFloat32Array(q))
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = pts
	arr[Mesh.ARRAY_CUSTOM0] = az
	var malla := ArrayMesh.new()
	malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	return malla

## Los autos que pasan por las calles: dos luces y el reflejo en el asfalto mojado.
func _arma_autos() -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = 71
	for i in 7:
		_auto.append({"z": 520.0 + (1 + i % 5) * 286.0 - 20.0 + (8.0 if i % 2 else -8.0), "x": azar.randf() * 2600.0, "v": (1.0 if i % 2 else -1.0) * (46.0 + azar.randf() * 40.0)})
	_autos.transform_format = MultiMesh.TRANSFORM_3D
	_autos.use_colors = true
	_autos.use_custom_data = true
	_autos.mesh = QuadMesh.new()
	_autos.instance_count = _auto.size() * 3
	var n := MultiMeshInstance3D.new()
	n.multimesh = _autos
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/mancha.gdshader")
	n.material_override = m
	n.custom_aabb = AABB(Vector3(-9000, -3000, -9000), Vector3(18000, 6000, 18000))
	add_child(n)
	materiales.append(m)

func _mueve_autos() -> void:
	var i := 0
	for a in _auto:
		var x := fposmod(float(a.x) + j.tiempo * float(a.v), 2600.0) - 1700.0
		var s := signf(a.v)
		var l := maxf(2.0, (400.0 + a.z) / 400.0 * 1.1)
		for q: Array in [[Vector3(x, SUELO - 6.0, a.z), Vector2(l * 1.4, l), Color8(255, 240, 208), 2.4], [Vector3(x + s * (l * 2.0 + 30.0), SUELO - 0.6, a.z + 4.0), Vector2(60, 8), Color8(255, 226, 176), 0.5], [Vector3(x - s * 22.0, SUELO - 6.0, a.z), Vector2(l, l), Color8(255, 44, 30), 1.8]]:
			var piso: bool = q[1].x == 60.0
			var b := Basis(Vector3(q[1].x, 0, 0), Vector3(0, 0, -q[1].y) if piso else Vector3(0, q[1].y, 0), Vector3.UP if piso else Vector3.BACK)
			_autos.set_instance_transform(i, Transform3D(b, Datos.p3(q[0].x, q[0].y, q[0].z)))
			_autos.set_instance_color(i, q[2])
			_autos.set_instance_custom_data(i, Color(q[3], 0, 0, 0))
			i += 1

## Un cuadro: lo que se mueve solo.
func paso() -> void:
	visible = true
	if j.sonido.tiene("lluvia"): # llueve sobre la Ciudad
		j.sonido.sigue("lluvia", j.ancho / 2.0, j.ajustes.lluvia_adentro)
	var t := j.tiempo
	j.cam_x = 0.0
	position = Vector3(-_corrida().x, _corrida().y, 0.0)
	for i in 3:
		_nodo["baliza%d" % i].visible = _baliza(i)
		_nodo["radio%d" % i].visible = sin(t * 1.9 + i * 2.1) > 0.1
	for i in 6:
		_nodo["luces%d" % i].visible = sin(t * TAU / 26.0 + i * 2.1) + sin(t * 0.083 + i * 4.0) * 0.6 > -0.75
	_mueve_autos()
	_cielo.set_shader_parameter("uLejosY", -_corrida().y * 0.05)
	_cielo.set_shader_parameter("uEntre", Vector3(fposmod(t * NUBES[0][0], 1.0), fposmod(t * NUBES[1][0], 1.0), fposmod(t * NUBES[2][0], 1.0)))

## Cuánto se corre la escena para que la torre quede a la derecha, sea como sea de ancha la pantalla.
func _corrida() -> Vector3:
	return Vector3(88.0 - j.ancho, -30.0, 0.0)

func _baliza(i: int) -> bool:
	return sin(j.tiempo * 2.4 - i) > 0.2

func ojo() -> Vector3:
	return Vector3(j.ancho / 2.0, OJO, -400.0)

# ---------- la luz ----------

func _t8(y: float) -> float:
	return OJO + (y - OJO) * ESCALA

func luces(pone: Callable) -> void:
	var t := j.tiempo
	var p := func(x: float, y: float, z: float, r: float, c: Vector3, w: float) -> void: pone.call(Vector3(x, y, z) - _corrida(), r, c, w)
	var f := 0.86 + 0.14 * sin(t * 2.3) * sin(t * 5.1)
	p.call(1.0, _t8(85), -10.0, 78.0, Vector3(2.3, 1.45, 0.62) * f, 0.9) # la linterna de la torre
	p.call(-27.0, _t8(240), -44.0, 90.0, Vector3(1.25, 0.82, 0.46), 0.5)
	p.call(31.0, _t8(240), -52.0, 90.0, Vector3(1.25, 0.82, 0.46), 0.5)
	if _baliza(0):
		p.call(0.0, _t8(PUNTA), -4.0, 40.0, Vector3(2, 0.3, 0.2), 0.9)

func luz() -> Dictionary:
	var luna := Vector2(floorf(maxf(j.ancho * 0.5, j.ancho - 88.0 - 76.0)), 30.0)
	return {"uAstro": Vector4(luna.x, luna.y, j.ajustes.rayos_luna, 250.0), "uAstroC": Vector3(0.42, 0.56, 0.9), "uBan": Tormenta.bancos(j.tiempo, 0.0, NUBES), "uExt": 1.0, "uAmb": Vector3(0.155, 0.185, 0.29), "uCie": Vector3(0.05, 0.07, 0.13), "uLunaD": Vector3(-60, 48, 40),
		"uLunaC": Vector3(0.62, 0.72, 1.0), "uVen": Vector4.ZERO, "uNiebla": Vector4(0.0001, 700.0, 120.0, 0.00016), "uNieC": Vector3(0.085, 0.115, 0.205),
		"uZF": 9000.0, "PISO": SUELO - _corrida().y, "TECHO": -900.0, "uRincon": 1.0, "uFaro": Vector3(1.4, 0.77, 0.34), "uVol": Vector4.ZERO, "uFlo": 0.0, "uLim": Vector2(-1e6, 1e6)}

## Se va: arranca un capítulo.
func cerrar() -> void:
	visible = false
