class_name SuCuerpo
extends Node3D
## Alguien con esqueleto: carga el modelo y lleva la animación. (La copia de iso_cap6/scripts/cuerpo.gd, con los modelos del sueño y las copias para los reflejos.)

static var _mat: ShaderMaterial
var ap: AnimationPlayer
var esq: Skeleton3D
var mallas: Array[MeshInstance3D] = []
var ahora := ""

func carga(cual: String, ruta := "res://iso_sueno/modelos/%s.glb") -> SuCuerpo:
	if not _mat: _mat = ShaderMaterial.new(); _mat.shader = load("res://iso_sueno/shaders/cuerpo.gdshader")
	var n: Node3D = load(ruta % cual).instantiate(); add_child(n); ap = n.find_children("*", "AnimationPlayer")[0]; esq = n.find_children("*", "Skeleton3D")[0]; ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D"): m.material_override = _mat; m.extra_cull_margin = 2.0; mallas.append(m)
	return self
func repite(l: Array) -> SuCuerpo:
	for a in l: ap.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	return self
func malla(n: String) -> MeshInstance3D:
	for m in mallas: if String(m.name).begins_with(n): return m
	return null
func pone(que: String, v: Variant) -> void: for m in mallas: m.set_instance_shader_parameter(que, v)
func anima(a: String, vel := 1.0, funde := 0.12, desde := false) -> void:
	if a != ahora or desde:
		if desde and a == ahora: ap.stop(true)
		ap.play(a, funde); ahora = a
	ap.speed_scale = vel
func dura(a: String) -> float: return ap.get_animation(a).length
func avanza(dt: float) -> void: ap.advance(dt)
## Los modelos miran a +x.
func encara(d: Vector2) -> void: rotation.y = atan2(-d.y, d.x)
## Copia la pose de otro con el mismo esqueleto (los reflejos).
func copia(o: SuCuerpo) -> void: for i in esq.get_bone_count(): esq.set_bone_pose(i, o.esq.get_bone_pose(i))
## Dónde está en el mundo un punto del modelo en reposo, llevado por un hueso.
func punto(hueso: String, p: Vector3) -> Vector3: var i := esq.find_bone(hueso); return esq.global_transform * (esq.get_bone_global_pose(i) * esq.get_bone_global_rest(i).affine_inverse() * p)
