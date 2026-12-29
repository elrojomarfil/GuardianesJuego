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

## Con los cuerpos en 3D (herramientas/pelea3d_anda.py), la pierna es la de ese cuerpo.
var _en_3d := false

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
	if _en_3d: # gira de a octavos, y termina apoyada a lo largo
		var i := int(_gira * 2.0) % 8
		if absf(_v.x) < 12.0 and _y >= Datos.PISO - 12.0:
			i = 0 if i < 2 or i > 5 else 4
		poner("%s_n_pierna_%d" % [_tipo, i], _x - 4.0, _y - 6.0, false)
	else:
		poner("%s_pierna_%d" % [_tipo, int(_gira) % 4], _x, _y, false)
	if _t > DURA + 1.0:
		silueta.queue_free()
		queue_free()
