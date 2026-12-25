class_name Cap6
extends Cap5
## Lo que comparten los dos lugares del Cap. 6, "Mateo 27:52" (centro.gd y basilica.gd): Josefa y Espe, la gente que escapó, la lluvia y desde dónde
## se vuelve. Las tandas, los que pelean y el guardado son los del Cap. 5; por dónde va la historia está en partida.c6.

const CENTRO := 24
const BASILICA := 25

var _agua: MeshInstance3D ## la lluvia
var _gotas: MeshInstance3D ## y lo que salta cuando pega en el piso

func _init() -> void:
	cual = "c6"
	hoja_gente = "cap6"

func archivo() -> String:
	return ["centro", "basilica"][numero - CENTRO]

func acomodar() -> void:
	j.nena.refugio = INF
	j.nena.queda = ""
	j.nena.pose = ""
	super()

func vuelve_a_su_modo() -> bool:
	j.partida.balas = maxi(j.partida.balas, j.ajustes.cap6_minimas)
	return super()

## Un poseído que entra con su tanda. Acá no hay perro: no hace falta la hoja de los mordidos.
func _uno(nombre: String, tipo: String, x: float, tanda := "", cara := -1, ve := 170.0, en := "piso", entre := Vector2(-400, 6400)) -> Poseido:
	var z := _pone_uno(nombre, tipo, en, x, cara, entre, ve)
	z.set_meta("tanda", tanda)
	return z

func _llueve(gotas: int) -> void:
	_agua = _de_agua("Lluvia", "lluvia", gotas)
	(_agua.material_override as ShaderMaterial).set_shader_parameter("uViento", j.ajustes.portada_viento)
	_gotas = _de_agua("Salpica", "salpica", roundi(gotas * 0.6))
	(_gotas.material_override as ShaderMaterial).set_shader_parameter("uFuerza", j.ajustes.salpica)

func _de_agua(nombre: String, shader: String, gotas: int) -> MeshInstance3D:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/%s.gdshader" % shader)
	var n := MeshInstance3D.new()
	n.name = nombre
	n.mesh = Portada.gotas(gotas)
	n.material_override = m
	n.custom_aabb = AABB(Vector3(-20000, -3000, -9000), Vector3(60000, 6000, 18000))
	add_child(n)
	materiales.append(m)
	return n

func paso(dt: float) -> void:
	super(dt)
	if _agua:
		_agua.visible = exterior()
		_gotas.visible = _agua.visible
	if not j.en_portada():
		j.sonido.sigue("lluvia", j.josefa.centro(), 0.8 if exterior() else 0.22, 1.0 if exterior() else 0.7)

func ocupado() -> bool:
	return j.josefa.estado == "hace"

func muro() -> Vector4:
	return Vector4.ZERO
