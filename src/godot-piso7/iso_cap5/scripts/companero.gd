class_name Iso5Companero
extends Iso5Cuerpo
## Uno de los que van con Tomero al hospital, o el portero. Lo siguen, pelean con lo que se acerque y no se mueren: ayudan, pero el trabajo es de él.

const REPITEN := ["agachado", "agachado_camina", "quieto", "camina", "corre", "habla", "guardia", "senala", "apunta", "apunta_adelante", "apunta_atras", "sentado", "atiende", "lleva", "llevaq", "foto", "asustada", "agacha"]
var j: Node
var quien := ""
var pos := Vector2.ZERO
var mira := Vector2.RIGHT
var lugar := Vector2.ZERO ## al lado de Tomero: x adelante, y al costado
var sigue := false
var hace := "quieto"
var hasta: Variant = null ## se queda peleando por acá
var estado := "libre" ## libre, pega, tira, sufre
var t := 0.0
var _espera := 0.0
var _presa: Iso5Poseido
var _hecho := false
var _piensa := 0.0
var _anda := false
var _va: Variant = null
var tumbado := 0.0 ## acostado, a esta altura
var pelea := true
var imita := false ## se agacha cuando Tomero se agacha, y se queda más atrás
var _bajo := false
var vida := -1 ## menos de cero: no se muere
var minimo := 0
var tope := 9.0 ## lo más rápido que puede ir
var apura := 1.1 ## a qué velocidad va adonde lo mandan
var _sana := 0.0

func pone(juego: Node, cual: String, p: Vector2, m: Vector2, l := Vector2.ZERO) -> void: j = juego; quien = cual; lugar = l; pelea = cual != "clara"; carga(cual, []); planta(p, m); for a in REPITEN: if ap.has_animation(a): ap.get_animation(a).loop_mode = Animation.LOOP_LINEAR
func planta(p: Vector2, m := Vector2.RIGHT, que := "quieto") -> void: pos = p; mira = m.normalized(); hace = que; estado = "libre"; _presa = null; _va = null; hasta = null; position = Vector3(p.x, j.mundo.piso(p.x, p.y), p.y); encara(mira); ahora = ""; anima(que)
func anda(p: Vector2) -> void: _va = p
func alcanzable() -> bool: return estado != "sufre" and quien != "portero"
func manotazo(z: Iso5Poseido) -> void:
	if vida > 0: vida = maxi(minimo, vida - 1); _sana = 0.0; j.son.toca("grito-mujer", 0.6, pos); if vida <= 0: anima("sufre", 0.6, 0.06, true); estado = "sufre"; j.hud.cartel("ALCANZARON A CLARA"); j.perdio(); return
	estado = "sufre"; t = 0.0; mira = (z.pos - pos).normalized(); anima("sufre", 1.0, 0.06, true); j.son.toca("golpe", 0.5, pos); j.chispas.salta(position + Vector3(0, 1.2, 0), 4, Color("8a1818"), 1.6)

func avanza(dt: float) -> void:
	t += dt; _espera -= dt; _piensa -= dt; var T: Iso5Tomero = j.tomero
	if vida > 0 and vida < Iso5Ajustes.CLARA_VIDAS: _sana += dt; if _sana > Iso5Ajustes.CLARA_SANA: _sana = 0.0; vida += 1
	match estado:
		"sufre": if t > 0.55: estado = "libre"
		"pega":
			if t > 0.36 and not _hecho: _hecho = true; j.son.toca("aire", 0.4, pos); if is_instance_valid(_presa) and _presa.vivo() and _presa.pos.distance_to(pos) < 1.9: _presa.pega(Iso5Ajustes.SIGUEN_PEGA, (_presa.pos - pos).normalized(), randf() < 0.25)
			if t > 0.8: estado = "libre"
		"tira": if t > 0.55: estado = "libre"
		"libre": _libre(dt, T)
	position = Vector3(pos.x, lerpf(position.y, j.mundo.piso(pos.x, pos.y), minf(1.0, dt * 14.0)), pos.y); encara(mira); super.avanza(dt)
	if tumbado > 0.0: position.y = tumbado; rotation.z = PI / 2

func _libre(dt: float, T: Iso5Tomero) -> void:
	if not sigue:
		if _va != null: _camina(_va, apura, dt); if pos.distance_to(_va) < 0.2: _va = null
		else: anima(hace, 1.0, 0.2)
		return
	if _piensa <= 0.0: _piensa = 0.3; _elige(T)
	_bajo = imita and T.agachado and hasta == null and _presa == null
	var centro: Vector2 = hasta if hasta != null else T.pos
	if _presa and is_instance_valid(_presa) and _presa.vivo():
		var d := _presa.pos - pos; var l := d.length()
		if quien == "soldado":
			mira = mira.slerp(d.normalized(), minf(1.0, dt * 9.0))
			if l < 2.6: pos = j.mundo.saca(pos - d.normalized() * 1.1 * dt, 0.3); anima("apunta_atras", 1.2, 0.15)
			else: anima("apunta", 1.0, 0.15)
			if _espera <= 0.0 and mira.dot(d.normalized()) > 0.97: _tira(d.normalized(), l)
			return
		if l < 1.3: 
			mira = mira.slerp(d.normalized(), minf(1.0, dt * 12.0))
			if _espera <= 0.0 and _presa.estado != "cae" and not _presa.caido(): estado = "pega"; t = 0.0; _hecho = false; _espera = Iso5Ajustes.SIGUEN_CADA + randf() * 0.5; anima("pega", 1.0, 0.08, true)
			else: anima("guardia", 1.0, 0.15)
		else: _camina(_presa.pos, 2.9, dt)
		return
	var f: Vector2 = j.rumbo; var q: Vector2 = centro + (f * (lugar.x - (2.2 if _bajo else 0.0)) + Vector2(-f.y, f.x) * lugar.y) * (0.8 if hasta != null else 1.0); q = j.mundo.saca(q, 0.35); var falta := pos.distance_to(q)
	if hasta == null and falta > 26.0: pos = j.mundo.saca(T.pos - f * 15.0 + Vector2(-f.y, f.x) * lugar.y, 0.3); return
	_anda = falta > (0.5 if _anda else 1.5)
	if _anda and _bajo: _camina(q, 2.4 if falta > 5.0 else Iso5Ajustes.AGACHADO, dt)
	elif _anda: _camina(q, 3.75 if falta > 3.2 or T.v.length() > 2.6 else 1.8, dt)
	else: mira = mira.slerp(T.mira if hasta == null else f * -1.0, minf(1.0, dt * 3.0)); anima("agachado" if _bajo else "quieto", 1.0, 0.25)

func _elige(T: Iso5Tomero) -> void:
	_presa = null; if not pelea: return
	var m := 12.0 if quien == "soldado" else 5.5; var centro: Vector2 = hasta if hasta != null else T.pos
	for z: Iso5Poseido in j.poseidos: if z.vivo() and not z.manso() and z.estado != "acosa" and z.pos.distance_to(centro) < (13.0 if quien == "soldado" else 7.5): var l := z.pos.distance_to(pos); if l < m and (quien != "soldado" or j.mundo.corta(pos, z.pos) > 0.98): m = l; _presa = z
func _tira(d: Vector2, l: float) -> void:
	if absf(d.angle_to(j.tomero.pos - pos)) < 0.25 and j.tomero.pos.distance_to(pos) < l: return # no tira con Tomero adelante
	estado = "tira"; t = 0.0; _espera = Iso5Ajustes.SOLDADO_CADA + randf(); anima("tira", 1.4, 0.04, true); var boca := Vector3(pos.x, position.y + 1.25, pos.y) + Vector3(d.x, 0, d.y); j.son.toca("fal", 0.45, pos); j.chispas.salta(boca, 6, Color("ffe0a0"), 6.0, Vector3(d.x, 0.05, d.y), 0.07, 1.4, 0.0); j.traza(boca, boca + Vector3(d.x, 0, d.y) * l); if randf() < 0.8: _presa.pega(Iso5Ajustes.SOLDADO_DANIO, d, false, true)
func _camina(q: Vector2, vel: float, dt: float) -> void:
	vel = minf(vel, tope)
	var d: Vector2 = j.mundo.camino(pos, q, self) - pos; var h := d.normalized(); if d.length() < 0.02: return
	for o in j.amigos() + [j.tomero]: if o != self: var e: Vector2 = pos - o.pos; var l := e.length(); if l < 0.75 and l > 0.01: h += e / l * (0.75 - l) * 1.8
	mira = mira.slerp(h.normalized(), minf(1.0, dt * 9.0)); pos = j.mundo.saca(pos + h.limit_length(1.0) * minf(vel * dt, maxf(d.length(), 0.01)), 0.28)
	if _bajo and estado == "libre" and ap.has_animation("agachado_camina"): anima("agachado_camina", vel / 0.83, 0.15)
	elif vel > 2.1 and ap.has_animation("corre"): anima("corre", vel / 3.4, 0.15)
	else: anima("lleva" if hace == "lleva" else "camina", vel / 1.25, 0.15)
