class_name IsoECuadrupedo
extends IsoERamirez
## El cuadrúpedo en la bajada: las sigue por las paredes y, cuando las acorrala, corre de un lado al otro, se agazapa y salta. En el 1º sube por la escalera hasta que revienta.
## Prendido de la pared se ubica con w (menos que cero, la del oeste; más que cero, la del norte: los metros desde el rincón) y h (la altura).

var b: IsoEBajada
var w := -2.2
var h := 0.0
var suelo := 0.0 ## la altura del palier o descanso donde está Josefa
var zona := "palier" ## palier, descanso, final
var aguanta := 2
var u := 0.0 ## en el final: cuánto subió del último tramo
var _mudas := 2
var _meta := Vector2.ZERO
var _rumbo := Vector2(0, -1)
var _de := Vector3.ZERO
var _a := Vector3.ZERO
var _cuanto := 0.4
var _q := Quaternion.IDENTITY
var _lados := 0.0

func arma_() -> void: super.arma_(); toda = 99.0
func fuera() -> void: estado = "fuera"; visible = false; _bulto(false); j.son.para("nada")
func vivo() -> bool: return not estado in ["fuera", "muere", "cadaver"]
func arriba() -> bool: return false
func tirable() -> bool: return not estado in ["fuera", "sigue", "huye", "encima", "muere", "cadaver"]
func en_el_piso() -> bool: return estado in ["salta", "descoloca"]
func pegable() -> bool: return en_el_piso()
func signo() -> String: return ""
func oye(_p: Vector2, _r: float) -> void: pass

# ---------- dónde se prende ----------
func _pared(w_: float, h_: float) -> Vector3: return Vector3(IsoEBajada.O.x, h_, IsoEBajada.O.y - w_) if w_ < 0.0 else Vector3(IsoEBajada.O.x + w_, h_, IsoEBajada.O.y)
func _normal() -> Vector3: return Vector3.RIGHT if w < 0.0 else Vector3.BACK
func _minimo(w_: float) -> float: # que no quede metido en el tramo que baja pegado a la pared
	if zona == "descanso": return suelo + clampf(1.44 - 0.655 * (-w_ - 1.2), 0.0, 1.44) + 0.55
	return suelo + (1.0 if w_ > -0.3 else 0.6)
func _otro_lugar() -> Vector2:
	var m := Vector2.ZERO
	for i in 8:
		var x := randf_range(-3.9, -1.7) if zona == "descanso" else randf_range(-2.5, 2.2); m = Vector2(x, clampf(suelo + randf_range(0.8, 2.2), _minimo(x), suelo + 2.3)); if m.distance_to(Vector2(w, h)) > 1.3: break
	return m
func _tramo(k: float) -> Vector3: var z := lerpf(4.0, 1.3, k); return Vector3(IsoEBajada.O.x + 0.62, suelo - 1.44 + clampf((3.4 - z) / 2.2, 0.0, 1.0) * 1.44, IsoEBajada.O.y + z)

func aparece(y: float) -> void: visible = true; w = -2.6; h = y; _pone("sigue", "corre"); _q = _derecho(); _voz("ataca", 1.0)
## Se frena y las acorrala.
func acorrala(donde: String, y: float, n: int) -> void:
	zona = donde; suelo = y; aguanta = n; _mudas = 2; visible = true
	if donde == "final": _salto(_tramo(0.25), 0.6, "entra", "salta"); u = 0.25
	else: var m := _otro_lugar(); w = m.x; h = m.y; _salto(_pared(w, h), 0.45, "entra", "salta")
	_voz("ataca", 1.0); _voz("chilla", 0.8); j.sacude(3.0)
func _salto(a: Vector3, s: float, e: String, an: String) -> void: _de = position; _a = a; _cuanto = s; _pone(e, an)
func _se_muda() -> void: _meta = _otro_lugar(); _pone("anda", "corre", 1.3)
## Sale despedido.
func _rebota() -> void:
	if zona == "final": u = maxf(0.25, u - 0.4); _salto(_tramo(u), 0.45, "cae", "empujado")
	else: var m := _otro_lugar(); w = m.x; h = m.y; _mudas = randi_range(1, 2); _salto(_pared(w, h), 0.45, "cae", "empujado")
func suelta() -> void: if estado == "encima": _rebota()
func empujado(_d: Vector2, _zafo := false) -> void: if estado in ["encima", "salta", "descoloca"]: _voz("chilla", 0.8); j.son.toca("golpe", 0.8, pos); _rebota()

func pega(_danio: float, d: Vector2, bala: bool, _fuerte := false) -> void:
	if not tirable(): return
	var c := position + (Vector3.UP if zona == "final" or estado in ["salta", "descoloca"] else _normal()) * 0.4; brilla(1.0); j.despues(0.07, brilla.bind(0.0)); j.son.toca("impacto" if bala else "golpe", 0.8, pos); _voz("chilla", 0.8); b.dio.emit()
	j.chispas.salta(c, 16, Color("6a1c22", 0.02), 2.8, Vector3(d.x, 0.5, d.y), 5.0, 1.5); j.chispas.salta(c, 7, Color(0.3, 0.8, 0.3, 0.3), 2.2, Vector3(-d.x, 0.6, -d.y), 4.0, 1.3)
	if estado == "herido": return # con uno alcanza hasta que se mueva
	aguanta -= 1
	if zona == "final":
		if aguanta <= 0: _pone("muere", "muere"); _de = position; _voz("muere", 1.0); j.despues(0.42, _revienta); b.reviento(); return
		if estado in ["salta", "descoloca", "entra"]: _rebota()
		else: u = maxf(0.28, u - 0.16); _pone("golpeado", "golpeado")
	elif aguanta <= 0: _meta = Vector2(-2.2, suelo + 4.6); _aferra(); _pone("huye", "corre", 1.6)
	elif estado in ["salta", "entra", "cae", "descoloca"]: _rebota()
	else: _mudas = 1; _pone("herido", "golpeado")
## Si estaba en el aire o en el piso, vuelve a la pared por donde quedó más cerca.
func _aferra() -> void: if estado in ["salta", "descoloca"]: w = -clampf(position.z - IsoEBajada.O.y, 1.7, 3.6); h = position.y + 0.6
func _revienta() -> void:
	_bulto(true); j.son.toca("revienta", 1.0, pos); j.son.toca("salpica", 0.9, pos); j.sacude(6.0); var p := position + Vector3.UP * 0.6
	j.chispas.salta(p, 60, Color("8a2c34", 0.02), 4.4, Vector3.UP * 0.9, 9.0, 1.9); j.chispas.salta(p, 44, Color(0.3, 0.75, 0.28, 0.35), 4.8, Vector3.UP, 9.0, 1.7); j.destello(p, Color(0.3, 1.0, 0.45), 6.0, 0.7)

func _derecho() -> Quaternion:
	var n := _normal(); var x := (Vector3.FORWARD if w < 0.0 else Vector3.RIGHT) * _rumbo.x + Vector3.UP * _rumbo.y; x = x.normalized() if x.length() > 0.1 else Vector3.UP; return Basis(x, n, x.cross(n)).get_rotation_quaternion()
func _parado(d: Vector3) -> Quaternion: # las cuatro patas en el piso, mirando para d
	d = d.normalized(); var z := d.cross(Vector3.UP).normalized(); return Basis(d, z.cross(d).normalized(), z).get_rotation_quaternion()
func _camina(m: Vector2, vel: float, dt: float) -> bool:
	var d := m - Vector2(w, h); var l := d.length(); if l < 0.06: return true
	_rumbo = _rumbo.slerp(d / l, minf(1.0, dt * 10.0)) if _rumbo.normalized().dot(d / l) > -0.95 else (d / l).rotated(0.3); _rumbo = _rumbo.normalized(); var p := Vector2(w, h) + d / l * minf(l, vel * dt); _paso += vel * dt; if _paso > 0.7: _paso = 0.0; _voz("paso", 0.9)
	w = p.x; h = p.y; if absf(w) < 0.02: w = 0.02 * signf(d.x)
	return false

func avanza(dt: float) -> void:
	if estado == "fuera": return
	t += dt; var J: IsoEJosefa = j.josefa; var q := _q; var ella := Vector3(J.pos.x, suelo, J.pos.y); var en_pared := not estado in ["entra", "cae", "salta", "encima", "descoloca", "trepa", "golpeado", "muere", "cadaver"] or zona != "final" and estado == "golpeado"
	match estado:
		"sigue": # a los tirones, un poco más arriba que ella
			_lados -= dt; if _lados < 0.0: _lados = randf_range(0.25, 0.8); _pego = not _pego
			var m := Vector2(-clampf(J.pos.y - IsoEBajada.O.y + 0.3, 0.6, 4.0), J.position.y + 2.0 + 0.4 * sin(Time.get_ticks_msec() * 0.002)); var l := m.distance_to(Vector2(w, h)); if _pego or l > 1.6: _camina(m, clampf(l * 2.2, 1.0, 5.5), dt); anima("corre", 1.2, 0.1)
			else: anima("acecha", 1.0, 0.15)
		"entra", "cae":
			var k := minf(1.0, t / _cuanto); position = _de.lerp(_a, k) + Vector3.UP * sin(PI * k) * 0.5; q = _parado(Vector3(_a.x - _de.x, 0, _a.z - _de.z + 0.01)) if k < 0.6 else _parado(_tramo(1.0) - _tramo(0.5)) if zona == "final" else _derecho()
			if k >= 1.0:
				j.son.toca("golpe", 0.8, pos); j.sacude(1.5); j.chispas.salta(position, 8, Color("b0a890", 0.02), 1.2, Vector3.UP * 0.4, 1.0, 1.3)
				if zona == "final": _pone("trepa", "corre", 0.9)
				elif estado == "cae": _se_muda()
				else: _pone("quieto", "acecha")
		"quieto": if t > _cuanto: _se_muda()
		"anda":
			if randf() < dt * 7.0: j.chispas.salta(_pared(w, h) + _normal() * 0.1, 1, Color(0.82, 0.78, 0.68, 0.08), 0.3, Vector3.DOWN, 1.4, 1.3, 6.0)
			var p := _meta; p.y = maxf(p.y, _minimo(w)); if _camina(p, IsoEAjustes.B_ANDA, dt) or t > 3.0:
				_mudas -= 1; _pone("tensa" if _mudas <= 0 else "quieto", "acecha", 2.0 if _mudas <= 0 else 1.0); _cuanto = randf_range(0.3, 0.65); if _mudas <= 0: _voz("sisea", 1.0)
		"tensa": # la mira y tiembla: el momento de tirarle
			var d := Vector2((J.pos.x - position.x) if w >= 0.0 else -(J.pos.y - position.z), suelo + 0.8 - h); if d.length() > 0.1: _rumbo = _rumbo.lerp(d.normalized(), minf(1.0, dt * 8.0))
			if t > IsoEAjustes.B_AVISA: _salto(ella, IsoEAjustes.B_SALTO, "salta", "salta"); _voz("ataca", 1.0)
		"salta":
			var k := minf(1.0, t / _cuanto); position = _de.lerp(_a, k * k) + Vector3.UP * sin(PI * k) * 0.25; q = _parado(Vector3(_a.x - _de.x, 0, _a.z - _de.z + 0.01))
			if k > 0.8 and Vector2(position.x, position.z).distance_to(J.pos) < 0.62 and J.alcanzable(): _pone("encima", "encima"); J.la_agarra(self, "encima"); J._hiere(1); j.son.toca("golpe", 0.9)
			elif k >= 1.0: j.son.toca("golpe", 1.0, pos); j.sacude(2.5); _pone("descoloca", "descoloca"); J._intocable = maxf(J._intocable, 0.6) # le erró
		"encima": position = Vector3(J.pos.x - J.mira.x * 0.3, suelo + 0.55, J.pos.y - J.mira.y * 0.3); q = _parado(Vector3(J.mira.x, 0, J.mira.y))
		"descoloca": if t > IsoEAjustes.B_ERRO: _mudas = 2; _rebota(); anima("salta", 1.0, 0.08, true); _mudas = 2
		"herido": if t > 0.34: _se_muda()
		"golpeado": position = position.lerp(_tramo(u), minf(1.0, dt * 12.0)); if t > 0.4: _pone("trepa", "corre", 0.9)
		"trepa":
			u += dt / IsoEAjustes.B_SUBE; position = _tramo(minf(1.0, u)); q = _parado(_tramo(0.8) - _tramo(0.6)); _paso += dt * 2.0; if _paso > 0.7: _paso = 0.0; _voz("paso", 0.9)
			if u > 0.92 and not _pego: _pego = true; _voz("sisea", 1.0)
			if u >= 1.0: anima("acecha", 2.0, 0.1)
			if u >= 1.12: _salto(ella, IsoEAjustes.B_SALTO, "salta", "salta"); _voz("ataca", 1.0)
		"huye": if _camina(_meta, IsoEAjustes.B_ANDA * 1.6, dt) or t > 0.75: _pone("sigue", "corre"); h = maxf(h, suelo + 3.0); b.se_fue()
		"muere": if t > 1.15: estado = "cadaver"
	if en_pared: position = position.lerp(_pared(w, h) + (_normal() * (randf_range(0.0, 0.05) if estado == "tensa" else 0.0)), minf(1.0, dt * 20.0)); q = _derecho()
	_q = _q.slerp(q, 1.0 - exp(-dt * 13.0)); basis = Basis(_q); pos = Vector2(position.x, position.z); mira = Vector2((J.pos - pos).x, (J.pos - pos).y).normalized() if pos.distance_to(J.pos) > 0.05 else mira; ap.advance(dt)
