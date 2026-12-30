# PROTOTYPE - NOT FOR PRODUCTION
class_name Lluvia
extends MultiMeshInstance3D
## La llovizna: rayitas que caen alrededor de donde mira la cámara y salpican en el suelo. Las mueve shaders/lluvia.gdshader.

const CUANTAS := 1300
var cuanta := 0.0
func _ready() -> void:
	var q := QuadMesh.new(); q.size = Vector2.ONE; var m := ShaderMaterial.new(); m.shader = load("res://shaders/lluvia.gdshader"); m.set_shader_parameter("ppm", Ajustes.PPM); material_override = m; cast_shadow = SHADOW_CASTING_SETTING_OFF; custom_aabb = AABB(Vector3(-1e4, -10, -1e4), Vector3(2e4, 60, 2e4))
	multimesh = MultiMesh.new(); multimesh.transform_format = MultiMesh.TRANSFORM_3D; multimesh.use_custom_data = true; multimesh.mesh = q; multimesh.instance_count = CUANTAS; var az := RandomNumberGenerator.new(); az.seed = 5
	for i in CUANTAS: multimesh.set_instance_transform(i, Transform3D()); multimesh.set_instance_custom_data(i, Color(az.randf(), az.randf(), az.randf(), float(i) / CUANTAS))
func avanza(dt: float, foco: Vector3, hasta: float) -> void:
	cuanta = move_toward(cuanta, hasta, dt * 0.2) if hasta > 0.0 else 0.0; visible = cuanta > 0.0; if visible: material_override.set_shader_parameter("foco", foco); material_override.set_shader_parameter("cuanta", cuanta)
