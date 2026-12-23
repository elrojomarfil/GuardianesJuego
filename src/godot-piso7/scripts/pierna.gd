class_name Pierna
extends SpriteMundo
## La pierna que le vuela a un poseído: rebota, queda tirada y se deshace.

const DURA := 2.5
var _tipo := ""
var _x := 0.0
var _y := 0.0
var _v := Vector2.ZERO
var _gira := 0.0
var _t := 0.0

func soltar(tipo: String, donde: Vector2, hacia: int) -> void:
	_tipo = tipo
	_x = donde.x - 9.0
	_y = donde.y - 9.0
	_v = Vector2(hacia * randf_range(40, 80), -randf_range(90, 140))

func _process(dt: float) -> void:
	_t += dt
	_v.y += 420.0 * dt
	_x += _v.x * dt
	_y += _v.y * dt
	_gira += dt * (absf(_v.x) / 6.0 + 2.0) if absf(_v.x) > 2.0 else 0.0
	if _y > Datos.PISO - 12.0:
		_y = Datos.PISO - 12.0
		_v = Vector2(_v.x * 0.6, _v.y * -0.35)
	(material_override as ShaderMaterial).set_shader_parameter("uDeshace", clampf(_t - DURA, 0.0, 1.0))
	poner("%s_pierna_%d" % [_tipo, int(_gira) % 4], _x, _y, false)
	if _t > DURA + 1.0:
		silueta.queue_free()
		queue_free()
