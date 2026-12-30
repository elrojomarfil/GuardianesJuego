# PROTOTYPE - NOT FOR PRODUCTION
class_name Carne
extends Cuerpo
## Lo que tienen en común el cuerpo del ascensor y sus tentáculos: no llevan esqueleto, la malla se hace con cuentas.

const NEGRO := Color("2a0c18")
var j: Node
var pos := Vector2.ZERO ## a dónde se le apunta
var estado := "nada"
var t := 0.0
var vida := 1.0

func vivo() -> bool: return false
func despierto() -> bool: return vivo()
func dormida() -> bool: return false
func arriba() -> bool: return false
func en_el_piso() -> bool: return false
func tirable() -> bool: return vivo()
func pegable() -> bool: return vivo()
func signo() -> String: return ""
func desde_el_signo() -> float: return 9.0
func oye(_p: Vector2, _r: float) -> void: pass
func empujado(_d: Vector2, _z := false) -> void: pass
func suelta() -> void: pass
func pega(_danio: float, _d: Vector2, _bala: bool, _fuerte := false) -> void: pass
## Si conviene apuntarle solo.
func conviene() -> bool: return true
## Por dónde lo cruza un tiro: cuántos metros desde a, o menos de cero.
func cruza(_a: Vector2, _d: Vector2, _hasta: float) -> float: return -1.0
## La parte que tiene más a mano.
func cerca_de(_p: Vector2) -> Vector2: return pos
func blanco() -> Vector3: return Vector3(pos.x, 1.0, pos.y)

func _malla_nueva() -> MeshInstance3D: var m := MeshInstance3D.new(); m.material_override = Cuerpo.mat; m.layers = 3; m.extra_cull_margin = 12.0; add_child(m); mallas.append(m); m.set_instance_shader_parameter("golpe", 0.0); m.set_instance_shader_parameter("propio", 1.0); return m
## Una pelota deformada, sumada a unas listas de vértices.
static func bola(v: PackedVector3Array, n: PackedVector3Array, c: PackedColorArray, o: Vector3, r: Vector3, color: Color, deforma := 0.0, a := 7, b := 10) -> void:
	var col := color.srgb_to_linear(); var P := func(i: int, k: int) -> Vector3: var u := PI * i / a; var w := TAU * (k % b) / b; var d := Vector3(sin(u) * cos(w), cos(u), sin(u) * sin(w)); return d * (1.0 + deforma * sin(d.x * 5.0 + o.y * 9.0) * cos(d.y * 6.0 + o.x * 7.0))
	for i in a: for k in b:
		var q := [P.call(i, k), P.call(i, k + 1), P.call(i + 1, k + 1), P.call(i + 1, k)]
		for x: int in [0, 2, 1, 0, 3, 2]: v.append(o + q[x] * r); n.append((q[x] / r).normalized()); c.append(col)
static func junta(v: PackedVector3Array, n: PackedVector3Array, c: PackedColorArray) -> ArrayMesh: var l := []; l.resize(Mesh.ARRAY_MAX); l[Mesh.ARRAY_VERTEX] = v; l[Mesh.ARRAY_NORMAL] = n; l[Mesh.ARRAY_COLOR] = c; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, l); return m
