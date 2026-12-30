# PROTOTYPE - NOT FOR PRODUCTION
class_name Chispas
extends MultiMeshInstance3D
## El alfa del color dice cuánto prende solo.
## Lo que salta: sangre, polvo, agua, fogonazo. Cuadraditos de un píxel o dos que vuelan, caen y se quedan un rato.

const CUANTAS := 420
var _p: Array = []
var _i := 0
var mundo: Mundo
var suelo := 0.02 ## dónde caen: en la bajada, el palier donde está

func _ready() -> void:
	var b := BoxMesh.new(); b.size = Vector3.ONE / Ajustes.PPM; b.material = mundo.material("chispa"); layers = 3
	multimesh = MultiMesh.new(); multimesh.transform_format = MultiMesh.TRANSFORM_3D; multimesh.use_colors = true; multimesh.mesh = b; multimesh.instance_count = CUANTAS; cast_shadow = SHADOW_CASTING_SETTING_OFF; custom_aabb = AABB(Vector3(-110, -5, -110), Vector3(220, 40, 220))
	for i in CUANTAS: _p.append({"t": 0.0}); multimesh.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ZERO), Vector3.ZERO))

func salta(p: Vector3, n: int, color: Color, fuerza: float, hacia := Vector3.UP, queda := 0.5, tam := 1.4, pesa := 9.0) -> void:
	for k in n:
		var v := (hacia + Vector3(randf_range(-1, 1), randf_range(-0.6, 1), randf_range(-1, 1)) * 0.6) * fuerza * randf_range(0.4, 1.0)
		_p[_i] = {"t": queda * randf_range(0.6, 1.3), "p": p, "v": v, "g": pesa, "s": tam * randf_range(0.7, 1.4), "q": pesa > 5.0, "d": queda}; multimesh.set_instance_color(_i, _tono(color)); _i = (_i + 1) % CUANTAS
func _tono(c: Color) -> Color: var q := (c * randf_range(0.8, 1.15)).srgb_to_linear(); q.a = c.a; return q

func avanza(dt: float) -> void:
	for i in CUANTAS:
		var q: Dictionary = _p[i]; if q.t <= 0.0: continue
		q.t -= dt; q.v.y -= q.g * dt; q.p += q.v * dt
		if q.q and q.v.y < 0.0:
			var y := suelo; if q.p.y < y: q.p.y = y; q.v = Vector3.ZERO; q.g = 0.0
		if not q.q: q.v *= 1.0 - 2.0 * dt; q.s += dt * 1.6
		multimesh.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * (q.s if q.t > 0.0 else 0.0) * minf(1.0, q.t * 5.0)), q.p))
