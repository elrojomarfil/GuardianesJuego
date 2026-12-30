class_name IsoCaballo
extends IsoCuerpo
## Manso. La palanca dice para dónde y cuánto; él pone el envión: tarda en arrancar, dobla más abierto cuanto más rápido va, y para volver frena y pega la vuelta.

const REPITEN := ["quieto", "camina", "trota", "galopa", "frena", "gira", "mira", "cabecea"]
const PISADAS := {"camina": [0.0, 0.25, 0.5, 0.75], "trota": [0.0, 0.5], "galopa": [0.0]}

var j: Node ## juego.gd
var pos := Vector2.ZERO
var rumbo := 0.0 ## en el suelo: 0 es +x
var v := 0.0
var y := 0.0
var vy := 0.0
var en_aire := false
var frena := false
var hace := "" ## encabrita, agacha, mira, cabecea
var _hace_t := 0.0
var _antojo := 4.0
var _va := 0.0
var _agua := false
var viene := false ## lo silbaron
var _susto := 0.0
var casa := Vector2.ZERO ## los de la tropilla: dónde pastan
var corre := 0.0
var huye := Vector2.RIGHT

func haga(que: String) -> void: hace = que; _hace_t = dura(que); _antojo = 6.0; anima(que, 1.0, 0.25, true)
func dir() -> Vector2: return Vector2.from_angle(rumbo)

## quiere: hacia dónde (de largo 0 a 1); marcha: 0 paso, 1 trote, 2 galope.
func manda(quiere: Vector2, marcha: int, dt: float) -> void:
	var m := quiere.length(); var tope := 0.0; if m > 0.1: tope = [IsoAjustes.PASO, IsoAjustes.TROTE, IsoAjustes.GALOPE][marcha]
	if _agua: tope = minf(tope, 2.2)
	if hace == "encabrita": tope = 0.0; m = 0.0
	if m > 0.1 and not en_aire:
		var d := angle_difference(rumbo, quiere.angle())
		if absf(d) > 2.1 and v > 3.2 and not frena: frena = true; if v > 6.0: j.son.toca("relincho", 0.5, pos)
		if frena: tope = 0.0
		else:
			var k := clampf((v - IsoAjustes.PASO) / (IsoAjustes.GALOPE - IsoAjustes.PASO), 0.0, 1.0); var g := lerpf(IsoAjustes.DOBLA_PASO, IsoAjustes.DOBLA_GALOPE, k)
			rumbo += clampf(d, -g * dt, g * dt)
			if absf(d) > 0.9: tope = minf(tope, lerpf(0.7, 4.5, clampf(v / 6.0, 0.0, 1.0))) # doblando cerrado, afloja
	elif m <= 0.1: frena = false
	var a := IsoAjustes.FRENA if frena else IsoAjustes.ACELERA if tope > v else IsoAjustes.AFLOJA; v = move_toward(v, tope, a * dt)
	if frena and v < 0.8: frena = false
	if frena and randf() < dt * 30.0: j.chispas.salta(Vector3(pos.x, y + 0.05, pos.y), 2, Color("b08a60"), 1.2, Vector3(dir().x, 0.8, dir().y), 0.5, 2.6, 1.0)

func salta() -> void:
	if en_aire or hace == "encabrita": return
	if v > 2.4: en_aire = true; vy = IsoAjustes.SALTO; anima("salta", 0.83 / (2.0 * IsoAjustes.SALTO / IsoAjustes.PESO), 0.06, true); hace = ""
	else: encabrita()
func encabrita() -> void:
	if hace == "encabrita" or en_aire: return
	hace = "encabrita"; _hace_t = dura("encabrita"); v = 0.0; anima("encabrita", 1.0, 0.1, true); j.son.toca("relincho", 0.7, pos); j.encabrito()
func asusta() -> void: if _susto <= 0.0: _susto = 3.0; j.son.toca("caballo-asustado", 0.6, pos)

## Suelto: come, mira, cabecea; y si lo silban, viene al trote.
func solo(dt: float) -> void:
	if viene:
		var d: Vector2 = j.tomero.pos - pos
		if d.length() < 2.4: viene = false; manda(Vector2.ZERO, 0, dt); j.son.toca("respira", 0.6, pos)
		else: manda(d.normalized(), 2 if d.length() > 14.0 else 1 if d.length() > 5.0 else 0, dt)
		return
	manda(Vector2.ZERO, 0, dt); _antojo -= dt
	if v < 0.05 and _antojo < 0.0 and hace == "": hace = ["agacha", "mira", "cabecea", "agacha"].pick_random(); _hace_t = dura(hace); _antojo = randf_range(4, 9); anima(hace, 1.0, 0.25, true); if hace == "agacha": j.son.toca("respira", 0.4, pos)

func avanza(dt: float) -> void:
	_susto -= dt; var p := pos + dir() * v * dt; var w: IsoMundo = j.mundo; var q := w.saca(p, 0.55, maxf(0.0, y - w.piso(pos.x, pos.y)) if en_aire else 0.0)
	var frente := q + dir() * 0.95; q += w.saca(frente, 0.42, maxf(0.0, y - w.piso(pos.x, pos.y)) if en_aire else 0.0) - frente # el pecho también choca
	if p.distance_to(q) > 0.6 * maxf(v * dt, 0.001) and v > 1.0 and not en_aire: v = move_toward(v, 0.6, 26.0 * dt)
	pos = q; var s := w.piso(pos.x, pos.y); _agua = not en_aire and w.en_el_agua(pos.x, pos.y)
	if en_aire:
		vy -= IsoAjustes.PESO * dt; y += vy * dt
		if vy < 0.0 and y <= s: en_aire = false; y = s; j.son.toca("casco-galopa", 0.9, pos); j.chispas.salta(Vector3(pos.x, y + 0.05, pos.y), 10, Color("b08a60"), 1.4, Vector3.UP * 0.5, 0.6, 2.8, 1.0); ahora = ""
	else: y = lerpf(y, s, minf(1.0, dt * 14.0))
	if _hace_t > 0.0:
		_hace_t -= dt
		if _hace_t <= 0.0 or (v > 0.2 and hace != "encabrita"): hace = ""; _hace_t = 0.0
	if hace == "" and not en_aire:
		if frena: anima("frena", 1.0, 0.1)
		elif v < 0.12: anima("quieto", 1.0, 0.25)
		elif v < 2.5: anima("camina", v / 1.42, 0.2)
		elif v < 5.8: anima("trota", v / 3.35, 0.16)
		else: anima("galopa", v / 7.6, 0.16)
		if PISADAS.has(ahora) and ap.is_playing(): # los cascos suenan cuando pisa cada pata
			var f := ap.current_animation_position / dura(ahora)
			for k in PISADAS[ahora]: if (_va < k and f >= k) or (f < _va and (k <= f or k > _va)): _pisa()
			_va = f
	position = Vector3(pos.x, y, pos.y); encara(dir()); super.avanza(dt)

func _pisa() -> void:
	if _agua: j.son.toca("chapoteo", 0.6, pos); j.chispas.salta(Vector3(pos.x, y + 0.3, pos.y), 8, Color("8a9a98"), 2.2, Vector3.UP, 0.4, 1.4); return
	j.son.toca({"camina": "casco-camina", "trota": "casco-trota", "galopa": "casco-galopa"}[ahora], {"camina": 0.45, "trota": 0.6, "galopa": 0.85}[ahora], pos)
	if v > 3.0: j.chispas.salta(Vector3(pos.x, y + 0.05, pos.y) - Vector3(dir().x, 0, dir().y) * 0.5, int(v * 0.6), Color("b58f66"), 0.7, Vector3(-dir().x, 0.7, -dir().y), 0.7, 2.4, 0.6)

## Dónde va sentado Tomero: sigue al lomo.
func silla() -> Transform3D:
	var b := esq.find_bone("tronco"); return esq.global_transform * esq.get_bone_pose(b) * esq.get_bone_rest(b).affine_inverse() * Transform3D(Basis(), Vector3(-1.0, 22.4, 0.0) / IsoAjustes.PPM)
