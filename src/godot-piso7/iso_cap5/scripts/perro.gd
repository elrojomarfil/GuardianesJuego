class_name Iso5Perro
extends Iso5Cuerpo
## El perro: acorralado hasta que lo ayudan; después sigue a Tomero, avisa, muerde y encuentra lo que hay enterrado. También hace caso: orden() dice qué se le puede pedir ahora y manda() se lo pide, como en el capítulo de costado.

## A cuántos metros por segundo avanza cada paso sin patinar: lo dice herramientas/perro.py al hacerlo.
const PISA := {"camina": 1.21, "trota": 2.69, "corre": 5.44}
const TROTE := 1.9 ## desde qué velocidad trota, y desde cuál galopa
const GALOPE := 3.9
const CERCA := 0.8 ## lo más cerca que le pasa a Tomero cuando lo acompaña
const DOBLA := [["pecho", 0.06], ["cuello", 0.08], ["cabeza", 0.05], ["cadera", -0.05], ["cola0", -0.05], ["cola2", -0.06]] ## cuánto tuerce cada hueso al girar

var j: Node
var pos := Vector2.ZERO
var mira := Vector2.RIGHT
var activo := true ## en el hospital se queda afuera
var modo := "rincon" ## rincon, defiende, viene, sigue, sentado, escarba, mira, huele, mimo
var t := 0.0
var v := 0.0
var _espera := 0.0
var _presa: Iso5Poseido
var _mordio := false
var _muerde := -1.0
var _voz := 0.0
var _piensa := 0.0
var _vuelta := 0.0
var _a := Vector2.ZERO ## adónde va
var _al_lado := Vector2(-1.2, 1.0) ## por dónde acompaña a Tomero
var _pide := "" ## lo que le acaban de pedir, hasta que lo hace
var _pide_t := 0.0
var _manda: Iso5Poseido ## al que le señalaron
var _manda_t := 0.0
var _tiene := false
var _mimo := 0.0 ## hasta que se lo puede acariciar otra vez
var _luego := Callable()
var _clave := "" ## lo que está mostrando
var _veces := 0
var _rumbo := 0.0
var _gira := 0.0 ## para qué lado viene doblando, y cuánto

func pone(juego: Node) -> void: j = juego; carga("perro", ["quieto", "camina", "trota", "corre", "sentado", "torea", "grune", "tironea", "escarba", "mimo", "huele"]); anima("quieto")
func planta(p: Vector2, m: Vector2, que: String) -> void: pos = p; mira = m.normalized(); modo = que; v = 0.0; t = 0.0; _muerde = -1.0; _presa = null; _manda = null; _tiene = false; _pide = ""; position = Vector3(p.x, j.mundo.piso(p.x, p.y), p.y); encara(mira)
func avanza(dt: float) -> void:
	if not activo: return
	t += dt; _espera -= dt; _voz -= dt; _piensa -= dt; _mimo -= dt; var T: Iso5Tomero = j.tomero
	if _pide: _pide_t -= dt; if _pide_t <= 0.0: _obedece(T)
	if _manda != null and not _tiene and (not is_instance_valid(_manda) or not _manda.vivo() or _manda_t <= 0.0): _manda = null
	if _tiene: _tironea(dt, T)
	elif _muerde >= 0.0:
		_muerde += dt; if _muerde > 0.28 and not _mordio: _mordio = true; _da(T)
		if _muerde > 0.6: _muerde = -1.0
	elif is_instance_valid(_manda) and _manda.vivo() and _manda_t > 0.0 and modo == "sigue": # va derecho al que le señalaron
		_manda_t -= dt; if pos.distance_to(_manda.pos) < 1.0: _presa = _manda; _muerde = 0.0; _mordio = false; mira = (_presa.pos - pos).normalized(); anima("muerde", 1.3, 0.05, true)
		else: _corre(_manda.pos, dt, 6.4)
	else:
		match modo:
			"rincon": _rodeado(dt, T)
			"defiende": if not _pelea(dt, pos, 12.0): v = 0.0; anima("torea" if fmod(t, 3.2) < 1.6 else "grune", 1.0, 0.1)
			"viene": if _corre(T.pos + (pos - T.pos).normalized() * 1.1, dt, 2.4 if pos.distance_to(T.pos) < 5.0 else 5.5): anima("quieto", 1.0, 0.2); mira = (T.pos - pos).normalized()
			"sentado": if _corre(_a, dt, 2.4): anima("sentado", 1.0, 0.3); mira = mira.slerp((T.pos - pos).normalized(), minf(1.0, dt * 4.0))
			"escarba":
				if _corre(_a, dt, 5.0): anima("escarba", 1.0, 0.1); if fmod(t, 0.2) < dt: j.chispas.salta(position + Vector3(mira.x, 0.3, mira.y) * 0.5, 2, Color("5a4630"), 2.0, Vector3(-mira.x, 0.9, -mira.y), 1.2, 1.5)
				if v > 0.0: t = 0.0
				elif t > 1.3 and _clave: j._hechos["cavo" + _clave] = true
				if T.pos.distance_to(_a) > Iso5Ajustes.PERRO_BUSCA + 6.0 or j._hechos.has(_clave): modo = "sigue"
			"mira": # no lo puede agarrar: se para al lado, lo mira y le ladra a Tomero
				if _corre(_a, dt, 5.0): var a_el := fmod(t, 3.0) > 1.4; mira = mira.slerp(((T.pos if a_el else _mira_a) - pos).normalized(), minf(1.0, dt * 6.0)); anima("torea" if a_el else "huele", 1.0 if a_el else 0.5, 0.15); if a_el and _voz <= 0.0: _voz = 2.6; j.son.toca("perro-ladra", 0.8, pos)
				if T.pos.distance_to(_a) > Iso5Ajustes.PERRO_BUSCA + 6.0 or j._hechos.has(_clave) or t > 25.0: modo = "sigue"
			"huele": # no hay nada: rastrea un poco y lo mira
				if t < 2.4: var q: Vector2 = pos + mira.rotated(0.9); pos = j.mundo.saca(pos + mira * 0.8 * dt, 0.24); mira = mira.slerp((q - pos).normalized(), minf(1.0, dt * 1.4)); anima("huele", 1.0, 0.15)
				else: v = 0.0; anima("quieto", 1.0, 0.2); mira = mira.slerp((T.pos - pos).normalized(), minf(1.0, dt * 5.0)); if t > 3.6: modo = "sigue"
			"mimo": _se_deja(dt, T)
			"sigue": _sigue(dt, T)
	position = Vector3(pos.x, lerpf(position.y, j.mundo.piso(pos.x, pos.y), minf(1.0, dt * 14.0)), pos.y); encara(mira); _dobla(dt)
## El lomo se dobla para el lado que gira, la cabeza va primero y la cola compensa. Parado, para darse vuelta da pasos.
func _dobla(dt: float) -> void:
	var w := angle_difference(_rumbo, mira.angle()) / maxf(dt, 0.001); _rumbo = mira.angle(); _gira = lerpf(_gira, clampf(w, -6.0, 6.0), minf(1.0, dt * 9.0)); super.avanza(dt)
	if absf(_gira) < 0.05: return
	for q: Array in DOBLA:
		var i := esq.find_bone(q[0]); var b := esq.get_bone_global_pose(esq.get_bone_parent(i)).basis.orthonormalized()
		esq.set_bone_pose_rotation(i, (b.inverse() * Basis(Vector3.UP, -_gira * q[1]) * b).get_rotation_quaternion() * esq.get_bone_pose_rotation(i))
func anima(que: String, vel := 1.0, funde := 0.12, desde := false) -> void:
	if que == "quieto" and absf(_gira) > (0.5 if ahora == "camina" else 1.0): super.anima("camina", clampf(absf(_gira) * 0.4, 0.6, 1.3), 0.15)
	else: super.anima(que, vel, funde, desde)
func a(que: String, p: Vector2) -> void: modo = que; _a = p; t = 0.0

## Lo tienen en el medio: se da vuelta para un lado y para el otro. De a uno se le tiran: a dos los saca de un tarascón, y el tercero lo voltea.
func _rodeado(dt: float, T: Iso5Tomero) -> void:
	var l: Array = j.poseidos.filter(func(z): return z.vivo() and z.estado == "acosa")
	if l.is_empty(): modo = "defiende"; t = 0.0; return
	if _presa == null or not is_instance_valid(_presa) or _presa.estado != "acosa": _presa = l.pick_random()
	mira = mira.slerp((_presa.pos - pos).normalized(), minf(1.0, dt * 7.0)); if ahora != "cae" or t > 0.75: anima("torea" if fmod(t, 3.2) < 2.2 else "grune", 1.0, 0.1)
	if _voz <= 0.0 and T.pos.distance_to(pos) < 30.0: _voz = randf_range(0.5, 1.3); j.son.toca(["perro-torea", "perro-ladra", "perro-grune"].pick_random(), 0.9, pos)
	if _espera > 0.0: return
	_espera = randf_range(1.9, 2.8); _presa = l.pick_random(); var z := _presa; z.se_tira(); _veces += 1
	if _veces % 3 == 0: j.despues(0.5, func(): if modo == "rincon": t = 0.0; anima("cae", 1.0, 0.05, true); j.son.toca("golpe", 0.6, pos); j.son.toca("perro-ladra", 0.8, pos, 0.75)) # el quejido
	else: j.despues(0.32, func(): if modo == "rincon" and is_instance_valid(z): _presa = z; _muerde = 0.0; _mordio = false; anima("muerde", 1.0, 0.05, true))
## El tarascón.
func _da(T: Iso5Tomero) -> void:
	j.son.toca("muerde", 0.7, pos); if not is_instance_valid(_presa) or not _presa.vivo(): return
	if _presa.estado == "acosa": _presa.recula(); return
	if _presa != _manda: _presa.pega(Iso5Ajustes.PERRO_MUERDE, (_presa.pos - pos).normalized()); return
	_tiene = true; _manda_t = randf_range(Iso5Ajustes.PERRO_TIENE.x, Iso5Ajustes.PERRO_TIENE.y) * lerpf(0.9, 1.3, confianza()); j.son.toca("perro-grune", 0.8, pos); j.chispas.salta(_presa.position + Vector3(0, 0.5, 0), 5, Color("7a1616"), 1.6)
	if _presa.estado != "agarra" and _presa.parado(): _presa.lo_muerde(_manda_t + 1.0) # lo suelta el perro
## Lo tiene de una pierna y tironea. Si es el que agarró a Tomero, lo ayuda a zafarse.
func _tironea(dt: float, T: Iso5Tomero) -> void:
	_manda_t -= dt; var z := _manda; _muerde = -1.0
	if not is_instance_valid(z) or not z.vivo() or _manda_t <= 0.0 or not z.estado in ["mordido", "agarra"]:
		_tiene = false; _manda = null; _espera = Iso5Ajustes.PERRO_CADA; if is_instance_valid(z) and z.vivo() and z.estado == "mordido": z.pega(Iso5Ajustes.PERRO_MUERDE * 1.6, (z.pos - pos).normalized(), true)
		return
	var d := (z.pos - pos).normalized(); mira = d; pos = j.mundo.saca(z.pos - d * 0.95, 0.24); anima("tironea", 1.0, 0.1); if z.estado == "agarra": T.zafa += dt * lerpf(0.4, 0.6, confianza())

# ---------- lo que le piden ----------
func confianza() -> float: return j._hechos.get("confianza", 0.0)
func confia(n: float) -> void: j._hechos.confianza = clampf(confianza() + n, 0.0, 1.0)
## Lo que se le puede pedir en este momento, según lo que pasa. Vacío: nada, y el botón no está.
func orden() -> String:
	var T: Iso5Tomero = j.tomero; if not activo or not j._hechos.has("perro") or modo in ["rincon", "defiende", "viene", "sentado", "mimo"] or j.historia.quieta() or j.acaba > 0.0 or T.estado in ["muerto", "hace"] or _pide: return ""
	if _manda == null and a_quien(): return "ATACÁ"
	if T.estado == "agarrado": return ""
	if modo in ["escarba", "mira", "huele"] or _manda != null or pos.distance_to(T.pos) > 8.0: return "VENÍ"
	if _mimo <= 0.0 and T.estado == "libre" and T.v.length() < 0.1 and pos.distance_to(T.pos) < 3.2 and not _hay(10.0): return "MIMO"
	return "BUSCÁ"
func _hay(r: float) -> bool: return j.poseidos.any(func(z): return z.vivo() and not z.manso() and z.pos.distance_to(j.tomero.pos) < r)
## Al que le señala Tomero: el que lo agarró, y si no, el más cercano para el lado que mira.
func a_quien() -> Iso5Poseido:
	var T: Iso5Tomero = j.tomero; var m: Iso5Poseido = null; var d := Iso5Ajustes.PERRO_ORDEN + 2.0
	for z: Iso5Poseido in j.poseidos:
		if z.vivo() and z == T._agarra: return z
		if not z.vivo() or z.caido() or z.estado in ["cae", "acosa", "escucha", "se_va", "atrapado"]: continue
		var e := z.pos - T.pos; var l := e.length(); if l > Iso5Ajustes.PERRO_ORDEN: continue
		l += absf(angle_difference(T.mira.angle(), e.angle())) * 1.5; if l < d and j.mundo.corta(T.pos, z.pos, 1.4) > 0.98: d = l; m = z
	return m
func manda() -> void: var q := orden(); if q: _pide = q; _pide_t = lerpf(0.5, 0.06, confianza()); j.son.toca("silbido", 0.6)
func _obedece(T: Iso5Tomero) -> void:
	var q := _pide; _pide = ""
	match q:
		"ATACÁ": var z := a_quien(); if z: modo = "sigue"; _manda = z; _manda_t = 4.0; _muerde = -1.0; j.son.toca("perro-torea", 0.9, pos)
		"VENÍ": modo = "sigue"; _manda = null; _tiene = false; _presa = null; _vuelta = 0.0; _espera = maxf(_espera, 1.0)
		"BUSCÁ": if not descubre(Iso5Ajustes.PERRO_BUSCA): a("huele", pos)
		"MIMO": acaricia(func(): confia(0.14))
## Va a mostrar lo más cercano que haya para agarrar; primero, lo escondido. solo: se le ocurrió a él, y cada cosa la muestra una vez.
var _mira_a := Vector2.ZERO
func descubre(hasta: float, solo := false) -> bool:
	var m := {}; var d := hasta
	for q: Dictionary in j.historia.tesoros():
		var l: float = q.p.distance_to(j.tomero.pos); if l > hasta or (solo and (q.como != "escarba" or j._hechos.has("vio" + q.clave))): continue
		if q.como == "escarba": l -= 5.0
		if l < d: d = l; m = q
	if m.is_empty(): return false
	j._hechos["vio" + m.clave] = true; _clave = m.clave; _mira_a = m.p; a(m.como, m.p if m.como == "escarba" else j.mundo.saca(m.p + (j.tomero.pos - m.p).normalized() * 1.1, 0.35)); j.son.toca("perro-ladra", 0.9, pos); return true
## Se le pone adelante y Tomero lo acaricia; al terminar hace lo que sigue.
func acaricia(que := Callable()) -> void: _mimo = Iso5Ajustes.PERRO_MIMO; _luego = que; _a = Vector2.ZERO; j.tomero.mira = (pos - j.tomero.pos).normalized(); modo = "mimo"; t = 0.0
func _se_deja(dt: float, T: Iso5Tomero) -> void:
	if _a == Vector2.ZERO: # todavía no llegó
		if T.estado != "libre" or T.v.length() > 0.3: modo = "sigue"; _mimo = 0.0; if j.historia.quieta() and _luego.is_valid(): _luego.call()
		var q: Vector2 = T.pos + T.mira * 1.1
		if pos.distance_to(q) < 0.32 or t > 3.0: _a = q; t = 0.0; T.agachado = false; T.hacer("acaricia", 2.6); j.son.toca("perro-grune", 0.25, pos, 0.4)
		else: _corre(q, dt, 1.6)
		return
	pos = pos.move_toward(_a, dt); v = 0.0; mira = mira.slerp((T.pos - pos).normalized(), minf(1.0, dt * 9.0)); anima("mimo", 1.0, 0.25)
	if T.estado != "hace": var bien := t > 2.4; modo = "sigue"; if bien and _luego.is_valid(): _luego.call()

func _sigue(dt: float, T: Iso5Tomero) -> void: if not _pelea(dt, T.pos, 8.0): _acompania(dt, T)
## Muerde a los que se acercan. Devuelve si está en eso.
func _pelea(dt: float, centro: Vector2, r: float) -> bool:
	if _piensa <= 0.0:
		_piensa = 0.35; _presa = null; var m := minf(r, 9.0) - 1.5; for z: Iso5Poseido in j.poseidos: if z.vivo() and not z.manso() and not z.caido() and not z.estado in ["acosa", "cae"] and z.pos.distance_to(centro) < r and z.pos.distance_to(pos) < m: m = z.pos.distance_to(pos); _presa = z
		if _voz <= 0.0 and not j.tomero.agachado and j.poseidos.any(func(z): return z.vivo() and z.pos.distance_to(pos) < 11.0): _voz = randf_range(1.4, 3.6); j.son.toca(["perro-ladra", "perro-grune"].pick_random(), 0.6, pos)
	if not (_presa and is_instance_valid(_presa) and _presa.vivo()): return false
	var d := _presa.pos - pos
	if _espera <= 0.0:
		if d.length() < 1.0: _muerde = 0.0; _mordio = false; _espera = Iso5Ajustes.PERRO_CADA * lerpf(1.1, 0.7, confianza()); mira = d.normalized(); anima("muerde", 1.0, 0.05, true)
		else: _corre(_presa.pos, dt, 5.4)
	if _espera > 0.0 and _muerde < 0.0: # da vueltas alrededor hasta el próximo tarascón
		var s := _presa.pos + (pos - _presa.pos).normalized().rotated(0.9) * 1.9; _corre(s, dt, 3.6)
	return true
func _acompania(dt: float, T: Iso5Tomero) -> void:
	_vuelta -= dt; if _vuelta <= 0.0: _vuelta = randf_range(2.5, 6.0); _al_lado = Vector2.from_angle(randf() * TAU) * randf_range(1.2, 2.2)
	var q: Vector2 = j.mundo.saca(T.pos + _al_lado + T.v * 0.5, 0.3); var l := pos.distance_to(q); if l > 26.0: pos = j.mundo.saca(T.pos - j.rumbo * 14.0, 0.3); return
	if l < (1.4 if v < 0.1 else 0.3): v = move_toward(v, 0.0, dt * 9.0); anima("quieto", 1.0, 0.2); mira = mira.slerp((T.pos - pos).normalized(), minf(1.0, dt * 2.0))
	else: _corre(q, dt, clampf(l * 1.5, 1.2, 6.0))
	var al := pos - T.pos; if al.length() < CERCA: pos = j.mundo.saca(pos + al.normalized().rotated(0.5) * minf(CERCA - al.length(), dt * 4.0), 0.24) # lo rodea: no le pasa por el medio
## Va hasta q; devuelve si ya está.
func _corre(q: Vector2, dt: float, vel: float) -> bool:
	if pos.distance_to(q) < 0.3: v = 0.0; return true
	var d: Vector2 = j.mundo.camino(pos, q, self) - pos; v = move_toward(v, vel, dt * 9.0); var h := d.normalized(); mira = Vector2.from_angle(rotate_toward(mira.angle(), h.angle(), dt * 9.0)); pos = j.mundo.saca(pos + h * minf(v * dt, d.length()), 0.24)
	if v > GALOPE: anima("corre", v / PISA.corre, 0.14)
	elif v > TROTE: anima("trota", v / PISA.trota, 0.16)
	else: anima("camina", v / PISA.camina, 0.16)
	return false
