class_name IsoSHistoriaCap5
extends Iso5Historia
## La historia del Cap. 5 con sigilo en la calle: los mismos zombies, en los mismos lugares, cada uno en lo suyo hasta que oye o ve algo. Los diálogos y lo que pasa son los de siempre.

const FUEGO := Vector2(-92.8, 24.6) ## el tacho prendido, frente al almacén
## Qué hace cada uno de HAY, por su número: vaga (vueltas de tantos metros), come (con quién de muerto, en x de Alem y cuánto corrido), golpea (el frente que tenga al norte), mira (un punto). El que no está se queda quieto.
const TAREAS := {0: ["vaga", 6.0], 1: ["vaga", 4.0], 2: ["golpea"], 3: ["come", -86.0, 4.0], 4: ["vaga", 7.0],
	5: ["come", -44.2, 6.6], 6: ["come", -44.2, 6.6], 7: ["vaga", 5.0], 8: ["golpea"], 9: ["vaga", 7.0],
	10: ["vaga", 4.0], 11: ["vaga", -5.0], 12: ["come", 36.4, 9.8], 13: ["come", 36.4, 9.8], 14: ["vaga", 6.0], 16: ["golpea"], 17: ["vaga", -5.0],
	19: ["vaga", 6.0], 20: ["golpea"], 21: ["vaga", 7.0], 23: ["vaga", 8.0], 24: ["vaga", 4.0], 25: ["golpea"], 26: ["vaga", -5.0]}
## La única botella del capítulo: en una mesa de la vereda del café, antes de los del almacén.
const MESA := Vector2(-109.632, 8.616)
var _bot: Node3D
var _brillo := 0.0

func arma(juego: Node) -> void: super.arma(juego); for i in 4: amigos[i].imita = true
func acomoda(donde: int) -> void:
	super.acomoda(donde); if j.con_perro or donde >= 5: j.tomero.botellas = 0; _pone_botella(); return
	var muertos := {}
	for z: Iso5Poseido in j.poseidos.duplicate():
		if not z is IsoSPoseido or not z.has_meta("cual") or not TAREAS.has(z.get_meta("cual")): continue
		var q: Array = TAREAS[z.get_meta("cual")]; var h: Array = HAY[z.get_meta("cual")]
		match q[0]:
			"vaga":
				var r: Array[Vector2] = []; for p in [Vector2.ZERO, Vector2(1.0, 0.45), Vector2(0.35, -0.5)]: r.append(j.mundo.saca(j.mundo.alem(h[1] + p.x * q[1], clampf(h[2] + p.y * absf(q[1]), -4.0, 11.5)), 0.4))
				z.ocupa("vaga", z.pos, r)
			"come":
				var m: Vector2 = j.mundo.alem(q[1], q[2]); if not muertos.has(m): muertos[m] = 0; j.un_muerto(m)
				z.pos = j.mundo.saca(m + Vector2(0.75, 0.35).rotated(muertos[m] * PI), 0.3); muertos[m] += 1; z.ocupa("come", m)
			"golpea":
				var p := _pared(h[1], h[2]); if p == Vector2.INF: continue
				z.pos = j.mundo.saca(p, 0.35); z.ocupa("golpea", p + (p - j.mundo.alem(h[1], h[2] - 3.0)).normalized() * 0.8)
	j.tomero.botellas = int(j._hechos.get("botella", 0)); _pone_botella()
## Parado contra el frente que hay al norte de ese punto, o nada si está lejos.
func _pared(x: float, fuera: float) -> Vector2:
	for i in 50: var p: Vector2 = j.mundo.alem(x, fuera + i * 0.15); if j.mundo.corta(p, j.mundo.alem(x, fuera + i * 0.15 + 0.7), 1.2) < 0.98: return p
	return Vector2.INF
func _pone_botella() -> void:
	if _bot == null: _bot = j.una_botella(); _bot.position = Vector3(MESA.x, 1.0, MESA.y)
	_bot.visible = va < 3 and not j._hechos.has("botella") and not j.con_perro
func entra() -> void: super.entra(); if _bot: _pone_botella()
func sale() -> void: super.sale(); if _bot: _bot.visible = false
func lugares() -> Array:
	if j.puede_ahorcar(): var z: IsoSPoseido = j.tomero.de_espaldas(); return [[z.position + Vector3(0, 1.5, 0), 9.0, "MATAR", j.tomero.ahorca]]
	var l := super.lugares(); if _bot and _bot.visible: l.append([_bot.position, 1.9, "BOTELLA", _la_botella])
	return l
func _la_botella() -> void: j._hechos.botella = 1; j.tomero.botellas = 1; _bot.visible = false; j.son.toca("casquillo", 0.5); j.hud.ayuda(j.como_se_tira(), 9.0)
## Los que salen al paso. Si venía agachado y nadie lo vio, salen a ver qué hay, sin saber dónde está.
func _salen(s: Array) -> void:
	var antes: int = j.poseidos.size(); super._salen(s); if not j.tomero.agachado or _despiertos_sin(antes) > 0: return
	for z in j.poseidos.slice(antes): if z is IsoSPoseido: z.sabe = false; z.alerta = 0.0; z._signo = 0.0; z._busca = j.mundo.saca(j.tomero.pos + Vector2.from_angle(randf() * TAU) * randf_range(3.0, 6.0), 0.4); z._duda()
func _despiertos_sin(n: int) -> int: return j.poseidos.slice(0, n).filter(func(z): return z.vivo() and not z.manso() and z.pos.distance_to(j.tomero.pos) < 16.0).size()
func avanza(dt: float) -> void:
	super.avanza(dt); if not j.hay_sigilo(): return
	_brillo -= dt; if _brillo < 0.0 and _bot and _bot.visible: _brillo = 1.6; j.chispas.salta(_bot.position + Vector3(0, 0.28, 0), 1, Color("e8ffe0"), 0.05, Vector3.UP, 0.3, 1.8, 0.0) # un destello, para que se vea
	if va == 1 and not j._hechos.has("sigilo") and not j.hud.hablando() and _despiertos(12.0) == 0 and _t > 1.0: j._hechos.sigilo = true; j.hud.ayuda(j.como_se_hace(), 11.0)
