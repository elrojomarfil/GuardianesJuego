class_name Tormenta
## Lo que cambia solo en el cielo: los relámpagos de la nube del portal, la nave que va saliendo y los bancos de nubes.

const NUBES := preload("res://arte/nubes.png")
const SIERRA := [preload("res://arte/sierra-a.png"), preload("res://arte/sierra-b.png")] ## la cordillera (herramientas/montanas.py)

## Le pone la cordillera a un cielo (shaders/sierra.gdshaderinc). desde: qué parte se ve a la izquierda de la pantalla, de sur a norte.
static func pone_sierra(m: ShaderMaterial, desde: float) -> void:
	m.set_shader_parameter("uSierraA", SIERRA[0])
	m.set_shader_parameter("uSierraB", SIERRA[1])
	m.set_shader_parameter("uDesde", desde)

## Cuánto alumbra cada uno de los tres relámpagos en este momento, y cuál es el que toca (0 si no se ve el hilo).
static func rayo(t: float) -> Vector4:
	var r := Vector4.ZERO
	for i in 3:
		var cada: float = [3.7, 5.3, 4.3][i]
		var n := floorf(t / cada + i * 0.37)
		var h := _azar(n + i * 31.0)
		if h < 0.3:
			continue
		var s := (t / cada + i * 0.37 - n) * cada - _azar(n * 1.7 + i) * (cada - 1.4)
		if s < 0.0:
			continue
		var k := 0.0
		for q: Array in [[0.0, 1.0], [0.11, 0.55], [0.24 + h * 0.2, 0.85]]: # titila: dos o tres golpes seguidos
			if s >= q[0]:
				k = maxf(k, q[1] * exp(-(s - q[0]) * 9.0))
		r[i] = (k + 0.18 * exp(-s * 2.2)) * (0.45 + 0.75 * h)
		if h > 0.72 and s < 0.3 and k > 0.4:
			r.w = n + i * 13.0 + 1.0
	return r

## Los tres bancos de nubes para los shaders (shaders/nubes.gdshaderinc). Cada uno: qué tan rápido va, cuánto lo corre la cámara, la altura
## de la panza, cada cuántos píxeles hay una y la semilla.
static func bancos(t: float, camara: float, cuales: Array) -> PackedVector4Array:
	var v := PackedVector4Array()
	for b: Array in cuales:
		v.append(Vector4(floorf(t * b[0] + camara * b[1]), b[2], b[3], b[4]))
	return v

static func _azar(n: float) -> float:
	var s := sin(n * 127.1 + 3.7) * 43758.5453
	return s - floorf(s)
