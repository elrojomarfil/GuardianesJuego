class_name IsoECuerpo
extends Node3D
## Alguien con esqueleto: carga el modelo, lleva la animación y, si hace falta, tuerce el torso hacia donde apunta sin mover las piernas.

const ARRIBA := ["lomo", "pecho", "cabeza", "brazoc", "brazol", "antec", "antel", "manoc", "manol", "arma", "linterna", "cola1", "cola2", "cola3", "cola4"]
static var mat: ShaderMaterial ## lo crea el juego, para que reciba la luz

var ap: AnimationPlayer
var esq: Skeleton3D
var mallas: Array[MeshInstance3D] = []
var ahora := ""
var torcido := 0.0 ## radianes
var _arriba := PackedInt32Array()
var capas: DosCapas ## las piernas aparte: solo los que tiran o cargan el arma andando

func carga(cual: String, repiten: Array) -> void:
	var n: Node3D = load("res://iso_edificio/modelos/%s.glb" % cual).instantiate(); add_child(n); ap = n.find_children("*", "AnimationPlayer")[0]; esq = n.find_children("*", "Skeleton3D")[0]; ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	for a in repiten: if ap.has_animation(a): ap.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D"): m.material_override = mat; m.layers = 3; m.extra_cull_margin = 2.0; m.set_instance_shader_parameter("golpe", 0.0); mallas.append(m)
	for b in ARRIBA: var i := esq.find_bone(b); if i >= 0: _arriba.append(i)

func anima(a: String, vel := 1.0, funde := 0.12, desde := false) -> void:
	if a != ahora or desde:
		if desde and a == ahora: ap.stop(true)
		ap.play(a, funde); ahora = a
	ap.speed_scale = vel

## Las piernas del que se mueve con el arma en las manos (scripts/dos_capas.gd).
func piernas() -> DosCapas:
	if capas == null: capas = DosCapas.new(ap, esq, _arriba)
	return capas
func dura(a: String) -> float: return ap.get_animation(a).length
func va() -> float: return ap.current_animation_position if ap.is_playing() else (ap.get_animation(ahora).length if ahora else 0.0)

func avanza(dt: float) -> void:
	ap.advance(dt)
	if capas: capas.aplica(dt)
	if absf(torcido) > 0.01:
		var r := Transform3D(Basis(Vector3.UP, torcido), Vector3.ZERO)
		for i in _arriba: esq.set_bone_pose(i, r * esq.get_bone_pose(i))

## Hacia dónde mira, en el suelo. Los modelos miran a +x.
func encara(d: Vector2) -> void: rotation.y = atan2(-d.y, d.x)
func brilla(f: float) -> void: for m in mallas: m.set_instance_shader_parameter("golpe", f)
