class_name Iso6Companero
extends Iso6Cuerpo
## Uno de los otros: Espe, que va atrás de Josefa y tiene su propia vida; fray Agustín, el muchacho y el vecino, que pelean en la nave y no se mueren; y los refugiados.

const REPITEN := ["quieto", "camina", "corre", "habla", "guardia", "apunta", "sentado", "sentada", "asustada", "reza", "duerme", "aguanta", "tapa", "agacha", "agacha_camina"]
const PELEAN := ["fraile", "muchacho", "padre", "vecino"]
var j: Node
var quien := ""
var pos := Vector2.ZERO
var mira := Vector2.RIGHT
var lugar := Vector2.ZERO ## al lado de Josefa: x adelante, y al costado
var sigue := false
var hace := "quieto"
var hasta: Variant = null ## se queda peleando por acá
var estado := "libre" ## libre, pega, tira, sufre
var t := 0.0
var pelea := false
var vida := -1 ## menos de cero: no se muere
var minimo := 0
var tope := 9.0 ## lo más rápido que puede ir
var apura := 1.25 ## a qué velocidad va adonde la mandan
var _espera := 0.0
var _presa: Iso6Poseido
var _hecho := false
var _piensa := 0.0
var _anda := false
var _va: Variant = null
var _luego := Callable()
var _sana := 0.0
var _bajo := false ## Espe: se agacha con Josefa, y mientras nadie las vio no la delata
var _m := {}

func pone(juego: Node, cual: String, p: Vector2, m := Vector2.RIGHT, l := Vector2.ZERO) -> void:
	j = juego; quien = cual; lugar = l; pelea = cual in PELEAN; carga(cual, []); for q in mallas: _m[String(q.name)] = q
	for a in REPITEN: if ap.has_animation(a): ap.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	planta(p, m); armado(false)
func planta(p: Vector2, m := Vector2.RIGHT, que := "quieto") -> void: pos = p; mira = m.normalized(); hace = que; estado = "libre"; _presa = null; _va = null; _luego = Callable(); hasta = null; position = Vector3(p.x, j.mundo.piso(p.x, p.y), p.y); encara(mira); ahora = ""; anima(que); ap.seek(randf() * dura(que), true)
## Va hasta ahí y, cuando llega, hace eso.
func anda(p: Vector2, luego := Callable()) -> void: _va = p; _luego = luego
func quieto() -> bool: return _va == null
## Con qué tiene en la mano. con: "", lo suyo; o "pistola".
func armado(si: bool, con := "") -> void: for n in _m: if n != "cuerpo": _m[n].visible = si and ((n == "pistola") == (con == "pistola"))
func alcanzable() -> bool: return estado != "sufre"
func manotazo(z: Iso6Poseido) -> void:
	if vida > 0:
		vida = maxi(minimo, vida - 1); _sana = 0.0; j.son.toca("grito-mujer", 0.6, pos)
		if vida <= 0: anima("cae", 1.0, 0.06, true); estado = "sufre"; t = -99.0; j.hud.cartel("ALCANZARON A ESPE"); j.perdio(); return
	estado = "sufre"; t = 0.0; mira = (z.pos - pos).normalized(); anima("dolor" if ap.has_animation("dolor") else "sufre", 1.0, 0.06, true); j.son.toca("golpe", 0.5, pos); j.chispas.salta(position + Vector3(0, 1.1, 0), 4, Color("8a1818"), 1.6)

func avanza(dt: float) -> void:
	if not visible: return
	t += dt; _espera -= dt; _piensa -= dt; var T: Iso6Josefa = j.josefa
	if vida > 0 and vida < Iso6Ajustes.ESPE_VIDAS: _sana += dt; if _sana > Iso6Ajustes.ESPE_SANA: _sana = 0.0; vida += 1
	match estado:
		"sufre": if t > 0.55: estado = "libre"
		"pega":
			if t > 0.36 and not _hecho: _hecho = true; j.son.toca("aire", 0.4, pos); if is_instance_valid(_presa) and _presa.vivo() and _presa.pos.distance_to(pos) < 1.9: _presa.pega(Iso6Ajustes.SIGUEN_PEGA, (_presa.pos - pos).normalized(), randf() < 0.25)
			if t > 0.8: estado = "libre"
		"tira": if t > 0.45: estado = "libre"
		"libre": _libre(dt, T)
	position = Vector3(pos.x, lerpf(position.y, j.mundo.piso(pos.x, pos.y), minf(1.0, dt * 14.0)), pos.y); encara(mira); super.avanza(dt)

func _libre(dt: float, T: Iso6Josefa) -> void:
	if not sigue:
		if _va != null:
			_camina(_va, apura, dt); if pos.distance_to(_va) < 0.25: _va = null; var l := _luego; _luego = Callable(); if l.is_valid(): l.call()
		else: anima(hace, 1.0, 0.2)
		return
	if _piensa <= 0.0: _piensa = 0.3; _elige(T)
	var centro: Vector2 = hasta if hasta != null else T.pos
	if _presa and is_instance_valid(_presa) and _presa.vivo():
		var d := _presa.pos - pos; var l := d.length()
		if l < 1.3:
			mira = mira.slerp(d.normalized(), minf(1.0, dt * 12.0))
			if _espera <= 0.0 and not _presa.caido(): estado = "pega"; t = 0.0; _hecho = false; _espera = Iso6Ajustes.SIGUEN_CADA + randf() * 0.5; anima("pega", 1.0, 0.08, true)
			else: anima("guardia", 1.0, 0.15)
		else: _camina(_presa.pos, 2.9, dt)
		return
	var cerca := quien == "espe" and _peligro() < 6.0; var f: Vector2 = j.rumbo; var q: Vector2 = centro + (f * lugar.x + Vector2(-f.y, f.x) * lugar.y) * (0.8 if hasta != null or cerca else 1.0); q = j.mundo.saca(q, 0.35); var falta := pos.distance_to(q)
	if hasta == null and falta > 26.0: pos = j.mundo.saca(T.pos - f * 15.0 + Vector2(-f.y, f.x) * lugar.y, 0.3); return
	_bajo = quien == "espe" and T.agachado and not cerca; _anda = falta > (0.4 if _anda else 1.2)
	if _anda: _camina(q, (1.9 if falta > 4.0 else 1.05) if _bajo else 3.75 if falta > 3.0 or T.v.length() > 2.6 else 1.9, dt)
	else: mira = mira.slerp(T.mira if hasta == null else f * -1.0, minf(1.0, dt * 3.0)); anima("asustada" if cerca else "agacha" if _bajo else "guardia" if hasta != null and pelea else "quieto", 1.0, 0.25)
func _peligro() -> float:
	var m := 99.0; for z: Iso6Poseido in j.poseidos: if z.vivo() and not z.manso(): m = minf(m, z.pos.distance_to(pos))
	return m

func _elige(T: Iso6Josefa) -> void:
	_presa = null; if not pelea: return
	var m := 5.5; var centro: Vector2 = hasta if hasta != null else T.pos
	for z: Iso6Poseido in j.poseidos: if z.vivo() and not z.manso() and z.pos.distance_to(centro) < 7.5: var l := z.pos.distance_to(pos); if l < m: m = l; _presa = z
## Fray Agustín, con la pistola: le tira al más cercano.
func tira() -> void:
	var m := 16.0; var z: Iso6Poseido = null; for q: Iso6Poseido in j.poseidos: if q.vivo() and not q.manso() and not q.caido() and q.pos.distance_to(pos) < m and j.mundo.corta(pos, q.pos) > 0.97: m = q.pos.distance_to(pos); z = q
	var d := (z.pos - pos).normalized() if z else mira; mira = d; estado = "tira"; t = 0.0; anima("tira", 1.0, 0.04, true); var boca := Vector3(pos.x, position.y + 1.3, pos.y) + Vector3(d.x, 0, d.y) * 0.75; j.fogonazo(boca); j.chispas.salta(boca, 6, Color("ffe0a0"), 6.0, Vector3(d.x, 0.05, d.y), 0.07, 1.4, 0.0)
	j.traza(boca, boca + Vector3(d.x, 0, d.y) * m); if z: z.pega(Iso6Ajustes.FRAILE_DANIO, d, true, true)
func _camina(q: Vector2, vel: float, dt: float) -> void:
	vel = minf(vel, tope)
	var d: Vector2 = j.mundo.camino(pos, q, self) - pos; var h := d.normalized(); if d.length() < 0.02: return
	for o in j.amigos() + [j.josefa]: if o != self: var e: Vector2 = pos - o.pos; var l := e.length(); if l < 0.65 and l > 0.01: h += e / l * (0.65 - l) * 1.8
	mira = mira.slerp(h.normalized(), minf(1.0, dt * 9.0)); pos = j.mundo.saca(pos + h.limit_length(1.0) * minf(vel * dt, maxf(d.length(), 0.01)), 0.26)
	if _bajo and estado == "libre" and sigue: anima("agacha_camina", vel / 0.7, 0.15)
	elif vel > 2.1 and ap.has_animation("corre"): anima("corre", vel / 3.4, 0.15)
	else: anima("camina", vel / 1.25, 0.15)
