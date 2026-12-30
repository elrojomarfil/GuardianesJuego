# PROTOTYPE - NOT FOR PRODUCTION
class_name Perro
extends Cuerpo
## El perro: acorralado hasta que lo ayudan; después sigue a Tomero, avisa, muerde y encuentra lo que hay enterrado.

var j: Node
var pos := Vector2.ZERO
var mira := Vector2.RIGHT
var modo := "rincon" ## rincon, viene, sigue, sentado, escarba
var t := 0.0
var v := 0.0
var _espera := 0.0
var _presa: Poseido
var _mordio := false
var _muerde := -1.0
var _voz := 0.0
var _piensa := 0.0
var _vuelta := 0.0
var _a := Vector2.ZERO

func pone(juego: Node) -> void: j = juego; carga("perro", ["quieto", "camina", "trota", "corre", "sentado", "torea", "grune", "escarba"], Color(1.12, 1.24, 1.3)); anima("quieto")
func planta(p: Vector2, m: Vector2, que: String) -> void: pos = p; mira = m.normalized(); modo = que; v = 0.0; t = 0.0; _muerde = -1.0; _presa = null; position = Vector3(p.x, j.mundo.piso(p.x, p.y), p.y); encara(mira)
func avanza(dt: float) -> void:
	t += dt; _espera -= dt; _voz -= dt; _piensa -= dt; var T: Tomero = j.tomero
	if _muerde >= 0.0:
		_muerde += dt; if _muerde > 0.28 and not _mordio: _mordio = true; if is_instance_valid(_presa) and _presa.vivo(): _presa.pega(Ajustes.PERRO_MUERDE, (_presa.pos - pos).normalized()); j.son.toca("muerde", 0.7, pos)
		if _muerde > 0.6: _muerde = -1.0
	else:
		match modo:
			"rincon":
				var c: Poseido = null; var m := 9.0; for z: Poseido in j.poseidos: if z.vivo() and z.pos.distance_to(pos) < m: m = z.pos.distance_to(pos); c = z
				if c: mira = mira.slerp((c.pos - pos).normalized(), minf(1.0, dt * 6.0))
				anima("torea" if fmod(t, 3.2) < 2.2 else "grune", 1.0, 0.1); if _voz <= 0.0 and T.pos.distance_to(pos) < 30.0: _voz = randf_range(0.5, 1.3); j.son.toca(["perro-torea", "perro-ladra", "perro-grune"].pick_random(), 0.9, pos)
			"viene": if _corre(T.pos + (pos - T.pos).normalized() * 1.1, dt, 2.4 if pos.distance_to(T.pos) < 5.0 else 5.5): anima("quieto", 1.0, 0.2); mira = (T.pos - pos).normalized()
			"sentado": if _corre(_a, dt, 2.4): anima("sentado", 1.0, 0.3); mira = mira.slerp((T.pos - pos).normalized(), minf(1.0, dt * 4.0))
			"escarba":
				if _corre(_a, dt, 5.0): anima("escarba", 1.0, 0.1); if fmod(t, 0.2) < dt: j.chispas.salta(position + Vector3(mira.x, 0.3, mira.y) * 0.5, 2, Color("5a4630"), 2.0, Vector3(-mira.x, 0.9, -mira.y), 1.2, 1.5)
				if T.pos.distance_to(_a) > 17.0: modo = "sigue"
			"sigue": _sigue(dt, T)
	position = Vector3(pos.x, lerpf(position.y, j.mundo.piso(pos.x, pos.y), minf(1.0, dt * 14.0)), pos.y); encara(mira); super.avanza(dt)
func a(que: String, p: Vector2) -> void: modo = que; _a = p; t = 0.0

func _sigue(dt: float, T: Tomero) -> void:
	if _piensa <= 0.0:
		_piensa = 0.35; _presa = null; var m := 6.5; for z: Poseido in j.poseidos: if z.vivo() and not z.estado in ["quieto", "duda", "cae", "piso"] and z.pos.distance_to(T.pos) < 8.0 and z.pos.distance_to(pos) < m: m = z.pos.distance_to(pos); _presa = z
		if _voz <= 0.0 and j.poseidos.any(func(z): return z.vivo() and z.pos.distance_to(pos) < 11.0): _voz = randf_range(1.4, 3.6); j.son.toca(["perro-ladra", "perro-grune"].pick_random(), 0.6, pos)
	if _presa and is_instance_valid(_presa) and _presa.vivo():
		var d := _presa.pos - pos
		if _espera <= 0.0:
			if d.length() < 1.0: _muerde = 0.0; _mordio = false; _espera = Ajustes.PERRO_CADA; mira = d.normalized(); anima("muerde", 1.0, 0.05, true)
			else: _corre(_presa.pos, dt, 5.4)
		if _espera > 0.0 and _muerde < 0.0: # da vueltas alrededor hasta el próximo tarascón
			var s := _presa.pos + (pos - _presa.pos).normalized().rotated(0.9) * 1.9; _corre(s, dt, 3.6)
		return
	_vuelta -= dt; if _vuelta <= 0.0: _vuelta = randf_range(2.5, 6.0); _a = Vector2.from_angle(randf() * TAU) * randf_range(1.2, 2.2)
	var q: Vector2 = j.mundo.saca(T.pos + _a + T.v * 0.5, 0.3); var l := pos.distance_to(q); if l > 26.0: pos = j.mundo.saca(T.pos - j.rumbo * 14.0, 0.3); return
	if l < (1.4 if v < 0.1 else 0.3): v = move_toward(v, 0.0, dt * 9.0); anima("quieto", 1.0, 0.2); mira = mira.slerp((T.pos - pos).normalized(), minf(1.0, dt * 2.0))
	else: _corre(q, dt, clampf(l * 1.5, 1.2, 6.0))
## Va hasta q; devuelve si ya está.
func _corre(q: Vector2, dt: float, vel: float) -> bool:
	if pos.distance_to(q) < 0.3: v = 0.0; return true
	var d: Vector2 = j.mundo.camino(pos, q, self) - pos; v = move_toward(v, vel, dt * 9.0); var h := d.normalized(); mira = Vector2.from_angle(rotate_toward(mira.angle(), h.angle(), dt * 9.0)); pos = j.mundo.saca(pos + h * minf(v * dt, d.length()), 0.24)
	if v > 3.4: anima("corre", v / 5.0, 0.1)
	elif v > 1.7: anima("trota", v / 2.4, 0.1)
	else: anima("camina", v / 0.95, 0.12)
	return false
