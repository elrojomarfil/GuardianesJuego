class_name SuTubo
extends SuEscena
## El corte del final: el tubo. El mismo grito, ahogado en el líquido. Negro.

var _tubo: Dictionary
var _burbuja := 0.0
func _init() -> void: quien = "tubo_josefa"
func arma() -> void:
	giro = 20.0; angulo = -10.0; alto = 0.50; lejos = 30.0; alcance = 70.0; j.encuadra(); aire(Color("05070c"), Color("3a5a80"), 0.55); sol(Color("7ab8e8"), 0.35, Vector3(-0.4, -0.7, -0.6), false); final("rincon", 1.5); final("resplandor", 0.8)
	_tubo = modelo("tubo", cosa(1.2)); var v := ShaderMaterial.new(); v.shader = load("res://iso_sueno/shaders/vidrio.gdshader"); _tubo.vidrio.material_override = v; luz(Vector3(0, 0.9, 0.3), Color("8adcff"), 5.0, 0.8); luz(Vector3(0, 3.3, 0.2), Color("8adcff"), 4.0, 0.6)
	for i in 5: for s in [-1.0, 1.0]: var c := Node3D.new(); add_child(c); c.position = Vector3(s * (3.4 + i * 3.4), 0, -5.0 - (i % 2) * 2.0); for k in ["base", "vidrio", "anillo"]: c.add_child(_tubo[k].duplicate())
func empieza() -> void: j.josefa.puesta("ahoga", Vector3(0, 0.95, 0), Vector2(0.3, 1).normalized(), 0.0); j.son.toca("grito-ahogado", 1.0); j.sacude(4.0); j.despues(3.3, func(): j._abre = 0.7; j.fin())
func quieta() -> bool: return true
func anda() -> bool: return false
func piso(_x: float, _z: float) -> float: return 0.95
func camara() -> Vector3: return Vector3(0, 1.95, 0)
func avanza(dt: float) -> void:
	_burbuja -= dt; if _burbuja <= 0.0: _burbuja = 0.06; var p: Vector3 = Vector3(0.12, 2.4, 0.3) if t < 2.0 else Vector3(randf_range(-0.6, 0.6), 0.6, randf_range(-0.5, 0.6)); j.chispas.salta(p, 1, Color("9ad0e8"), 0.9, Vector3(0, 1.4, 0.1), 0.8, 1.2, -1.5)
