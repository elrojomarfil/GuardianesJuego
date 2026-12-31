class_name IsoMOtro
extends Iso5Poseido
## El otro Tomero. Pelea con el arma que más usó el jugador y le conoce las mañas: se corre cuando lo apuntan, se mete atrás de las columnas y castiga al que se queda quieto. Avisa antes de tirar y, cuando recarga, es el momento.

var arma_ := "escopeta" ## escopeta, fal o golpe
var _arma: MeshInstance3D
var _fal: MeshInstance3D
var _tiros := 0
var _cada := 1.2
var _va := Vector2.ZERO
var _apunto := Vector2.UP
var _amenaza := 0.0 ## cuánto hace que lo tienen en la mira
var _cubre: Variant = null
func aparece(juego: Node, p: Vector2, m: Vector2, con: String) -> void:
	j = juego; tipo = "otro"; pos = p; mira = m; arma_ = con; vida = IsoMAjustes.OTRO.vida; ancho = 0.3; estado = "quieto"; carga("tomero", Iso5Tomero.REPITEN); _arma = mallas.filter(func(q): return String(q.name).begins_with("escopeta"))[0]; _fal = mallas.filter(func(q): return String(q.name).begins_with("fal"))[0]; _arma.visible = con != "fal"; _fal.visible = con == "fal"
	blanco = j.tomero; anima("quieto"); position = Vector3(p.x, 0, p.y); encara(m)
func parado() -> bool: return not estado in ["muerto", "piso"]
func manso() -> bool: return estado == "quieto"
func signo() -> String: return ""
func oye(_a: Vector2, _b: float, _c: float) -> void: pass
func empieza() -> void: if estado == "quieto": estado = "rodea"; t = 0.0; _cada = 1.0
func _que(e: String, a := "", vel := 1.0) -> void: estado = e; t = 0.0; _pego = false; if a: anima(a, vel, 0.07, true)
func _boca() -> Vector3: return Vector3(pos.x + mira.x, 1.22, pos.y + mira.y)

func avanza(dt: float) -> void:
	t += dt; var T: Iso5Tomero = j.tomero; var O := IsoMAjustes.OTRO; var d := T.pos - pos; var l := maxf(d.length(), 0.01); d /= l; var q := Vector2.ZERO; var ve: bool = j.mundo.corta(pos, T.pos, 1.4) > 0.98
	var a_mi := T.apunta and absf(angle_difference(T.mira.angle(), (pos - T.pos).angle())) < 0.16 and ve; _amenaza = _amenaza + dt if a_mi else 0.0
	match estado:
		"quieto": pass
		"rodea":
			_cada -= dt; if ve: mira = mira.slerp(d, minf(1.0, dt * 7.0))
			var r: float = {"escopeta": 4.0, "fal": 6.8, "golpe": 1.2}[arma_]; q = (d * clampf((l - r) * 1.2, -1.0, 1.0) + Vector2(-d.y, d.x) * _lado * (0.75 if arma_ != "golpe" or l < 3.0 else 0.2)).limit_length(1.0) * (O.corre if arma_ == "golpe" or l > r + 2.0 else O.camina)
			if not ve: q = (j.mundo.camino(pos, T.pos, self) - pos).normalized() * O.corre * 0.8; mira = mira.slerp(q.normalized(), minf(1.0, dt * 7.0))
			if randf() < dt * 0.35: _lado = -_lado
			if _amenaza > 0.38 and arma_ != "golpe" or _amenaza > 0.2 and l < 5.0: _amenaza = 0.0; if randf() < O.esquiva: _lado = -_lado; _va = Vector2(-d.y, d.x) * _lado * 6.4; _que("esquiva"); j.son.toca("paso-corre", 0.6, pos)
			if estado == "rodea" and not T.estado in ["dolor", "muerto"]:
				if l < 1.45 and _cada < 0.6: mira = d; _que("empuja" if T.estado == "golpe" else "golpe", "empuja" if T.estado == "golpe" else "culatazo", 1.0 if T.estado == "golpe" else 0.85)
				elif _cada <= 0.0 and ve and arma_ != "golpe": _avisa(d, l)
				elif _cada <= -2.5 and ve: _avisa(d, l) # el que pelea a golpes igual tira cada tanto
		"esquiva": q = _va; if t > 0.32: _que("rodea"); _cada = minf(_cada, 0.35)
		"avisa":
			if t < O.avisa * 0.45: _apunto = d
			mira = mira.slerp(_apunto, minf(1.0, dt * 14.0)); anima("apunta", 1.0, 0.1); if t > O.avisa: _tira()
		"tira":
			if t > 0.45 and _tiros < O.get(arma_, 1): _avisa(d, l, 0.45)
			elif t > 0.45: _tiros = 0; _que("recarga", "recarga", dura("recarga") / O.recarga); j.son.toca("amartilla", 0.6, pos)
		"recarga": if t > O.recarga: _que("rodea"); _cada = randf_range(0.5, 1.1)
		"golpe":
			if t < 0.25: mira = mira.slerp(d, dt * 8.0); q = mira * 1.6
			if t > 0.34 and not _pego: _pego = true; j.son.toca("aire", 0.5, pos); if l < 1.5 and T.alcanzable() and mira.dot(d) > 0.4: T.revolea(1, d * 4.0)
			if t > 0.75: _que("rodea"); _cada = randf_range(0.5, 1.0); _lado = -_lado
		"empuja":
			if t > 0.2 and not _pego: _pego = true; if l < 1.6 and T.estado != "muerto": T._empuje = d * 6.0; T._pone("dolor", "golpeado"); j.son.toca("golpe", 0.6, pos)
			if t > 0.56: _avisa(d, l, 0.55)
		"dolor": if t > 0.45: _que("rodea"); _cada = minf(_cada, 0.7)
	if estado != "esquiva": _va = _va.move_toward(q, dt * 14.0)
	var antes := pos; if vivo(): pos = j.mundo.saca(pos + (_va + _empuje) * dt, 0.3)
	_empuje = _empuje.move_toward(Vector2.ZERO, dt * 14.0); var v := antes.distance_to(pos) / maxf(dt, 0.001)
	if estado in ["rodea", "esquiva"]:
		var f := mira.dot(_va.normalized()); if v < 0.2: anima("apunta", 1.0, 0.15)
		elif v > 2.4:
			anima("corre", v / 3.6, 0.12); if f < 0.3: mira = mira.slerp(_va.normalized(), minf(1.0, dt * 9.0))
		else: anima("apunta_adelante" if f > 0.5 else "apunta_atras" if f < -0.5 else "apunta_costado", v / 0.88, 0.14)
	position = Vector3(pos.x, 0, pos.y); encara(mira); ap.advance(dt)
func _avisa(d: Vector2, _l: float, desde := 0.0) -> void: _apunto = d; _que("avisa", "apunta"); t = desde * IsoMAjustes.OTRO.avisa; j.son.toca("amartilla", 0.45, pos); var a := pos + d * 0.9; j.balas.avisa(a, a + d * 9.0 * j.mundo.corta(a, a + d * 9.0, 1.3), IsoMAjustes.OTRO.avisa - t, Color(1.0, 0.86, 0.6), 1.22, 0.02)
func _tira() -> void:
	_que("tira", "tira"); _tiros += 1
	if arma_ == "fal":
		for i in 3: j.despues(i * 0.1, _sale.bind(0.05, 0.10, 14.0))
	else: _sale(0.17, 0.16, 6.0)
func _sale(abre: float, cuerpo: float, lejos: float) -> void:
	if estado == "muerto": return
	var T: Iso5Tomero = j.tomero; var b := _boca(); j.son.toca("fal" if arma_ == "fal" else "escopeta", 0.8, pos); j.fogonazo(b); j.sacude(2.0); j.chispas.salta(b, 8, Color("ffd890"), 7.0, Vector3(mira.x, 0.05, mira.y), 0.09, 1.5, 0.0); var hasta: float = 14.0 * j.mundo.corta(pos, pos + mira * 14.0, 1.25); if arma_ == "fal": j.traza(b, Vector3(pos.x, 1.2, pos.y) + Vector3(mira.x, 0, mira.y) * hasta)
	var d := T.pos - pos; var l := d.length(); if l < hasta and l < lejos * 1.6 and absf(angle_difference(mira.angle(), d.angle())) < abre * (1.0 if l < lejos else 0.6) + atan2(cuerpo, l) and T.alcanzable(): T.revolea(2 if arma_ != "fal" and l < 2.6 else 1, d.normalized() * 3.0)

func suelta(d: Vector2) -> void: if vivo() and estado != "quieto": _que("dolor", "golpeado"); _empuje = d * 4.5
func pega(danio: float, desde: Vector2, fuerte := false, bala := false) -> void:
	if not vivo() or estado == "piso": return
	empieza(); vida -= danio * (1.35 if estado == "recarga" else 1.0); brilla(0.8); j.despues(0.06, brilla.bind(0.0)); j.son.toca("impacto" if bala else "golpe", 0.8, pos); j.chispas.salta(position + Vector3(0, 1.2, 0), 9, Color("7a1616"), 2.2, Vector3(desde.x, 0.5, desde.y), 6.0, 1.5); _empuje = desde * (3.0 if fuerte else 1.2)
	if vida <= 0.0: vida = 0.0; estado = "piso"; j.murio(self); return
	if danio > 3.5 or not bala: _que("dolor", "golpeado")
## Queda tirado.
func cae(p: Vector2, m: Vector2) -> void: estado = "muerto"; pos = p; mira = m; position = Vector3(p.x, 0, p.y); encara(m); anima("muere", 1.0, 0.0, true); ap.seek(dura("muere") - 0.01, true)
