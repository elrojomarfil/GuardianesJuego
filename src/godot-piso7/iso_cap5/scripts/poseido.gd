class_name Iso5Poseido
extends Iso5Cuerpo
## Un poseído: si oye algo se da vuelta y va a mirar adonde sonó ("?"), sin saber dónde están; recién cuando ve a alguien ("!") lo busca, tira el manotazo y a veces se cuelga.

var j: Node
var tipo := ""
var ficha: Dictionary
var pos := Vector2.ZERO
var mira := Vector2.RIGHT
var vida := 1.0
var ancho := 0.32 ## medio cuerpo, para los tiros y para no pasarle por adentro
var estado := "quieto" ## quieto, duda, busca, ataca, dolor, cae, piso, para, agarra, acosa (al perro), mordido (lo tiene el perro), muerto
var t := 0.0
var alerta := 0.0 ## cuánto lo vio
var oyo := 0.0 ## cuánto lo oyó
var sabe := false ## ya lo vio, y no lo perdió
var _signo := 0.0 ## cuánto le queda al "!"
var _mirando := 0.0
var _busca := Vector2.ZERO ## el último lugar donde supo de él
var _olvida := 0.0
var _lado := 1.0
var _pego := false
var _empuje := Vector2.ZERO
var _corre := false
var grupo := ""
var blanco: Node3D ## a quién sigue: Tomero, o uno de los que van con él
var _piensa := 0.0
var cerco := 0.0 ## en qué lado de la ronda está, alrededor del perro
var terco := 1.0 ## cuánto ruido hace falta para que deje al perro
var llamado := 0.0 ## más de cero: oyó la campana y se va; lo que falta para que arranque
var sale: Array[Vector2] = [] ## por dónde se va
var minimo := 0.0
var _tirona := 0.0 ## más de cero: se le tira encima; menos: retrocede

func pone(juego: Node, cual: String, p: Vector2, g: String) -> void:
	j = juego; tipo = cual; ficha = Iso5Ajustes.ZOMBIE[cual]; vida = ficha.vida; pos = p; grupo = g; mira = Vector2.from_angle(randf() * TAU); _lado = [-1.0, 1.0].pick_random(); _corre = randf() < 0.3
	carga(cual, ["quieto", "camina"], Color.from_hsv(randf(), randf_range(0.0, 0.12), randf_range(0.9, 1.0)) * 1.08); anima("quieto"); ap.seek(randf() * 2.0, true)

func vivo() -> bool: return estado != "muerto"
func caido() -> bool: return estado == "piso" ## en el piso: no se le tira ni se le pega
func parado() -> bool: return estado in ["quieto", "duda", "busca", "ataca", "dolor", "agarra", "acosa", "mordido", "escucha", "se_va"]

func oye(donde: Vector2, radio: float, dt: float) -> void:
	var d := pos.distance_to(donde); if d > radio or not vivo(): return
	if estado == "acosa": alerta += (1.25 - d / radio) * dt * 2.2; _busca = donde
	elif estado == "quieto" and d < 30.0: oyo += (1.25 - d / radio) * dt * 2.2; _busca = donde
	elif estado == "duda": _busca = donde; _mirando = 0.0
	elif estado == "busca": _busca = donde; _olvida = Iso5Ajustes.OLVIDA

func _ve(o: Vector2) -> bool:
	var d := o - pos; var l := d.length(); var hasta: float = Iso5Ajustes.VE_AGACHADO if j.tomero.agachado else Iso5Ajustes.VE
	if estado == "busca": hasta *= 1.5
	return l < 1.2 or l < hasta and (l < 1.6 or absf(angle_difference(mira.angle(), d.angle())) < 1.15 or estado == "busca") and j.mundo.corta(pos, o, 1.4) >= 0.99

func avanza(dt: float) -> void:
	t += dt; _signo -= dt; _piensa -= dt; if (_piensa <= 0.0 and estado in ["quieto", "duda", "busca"]) or not is_instance_valid(blanco): _piensa = 0.5 + randf() * 0.4; blanco = j.presa(self)
	var o: Vector2 = blanco.pos; var d := o - pos; var l := d.length()
	if l > 30.0 and estado in ["quieto", "muerto"]: visible = l < 40.0; return
	visible = true; pos += _empuje * dt; _empuje = _empuje.move_toward(Vector2.ZERO, 9.0 * dt)
	match estado:
		"acosa": # tienen al perro contra la pared
			var e: Vector2 = j.perro.pos - pos; mira = mira.slerp(e.normalized(), minf(1.0, dt * 5.0)); var r := 2.0 + sin(t * 1.3 + _lado + cerco * 3.0) * 0.3
			if _tirona > 0.0: _tirona = maxf(0.0, _tirona - dt); r = 1.05
			elif _tirona < 0.0: _tirona = minf(0.0, _tirona + dt); r = 2.6
			var q: Vector2 = j.perro.pos + Vector2.from_angle(cerco) * r; pos = pos.move_toward(q, dt * (2.4 if _tirona != 0.0 else 0.8)); if _tirona == 0.0: anima("camina", 0.6, 0.2)
			l = pos.distance_to(j.tomero.pos); if l < (6.0 if terco < 2.0 else 3.4) or alerta > terco: blanco = j.presa(self); _busca = blanco.pos; _despierta()
		"mordido": # el perro lo tiene de una pierna: no camina ni agarra
			_tirona -= dt; mira = mira.slerp((j.perro.pos - pos).normalized(), minf(1.0, dt * 3.0)); pos += (j.perro.pos - pos).normalized() * maxf(0.0, sin(t * 11.0)) * 0.5 * dt; anima("panza", 0.5, 0.15)
			if _tirona <= 0.0: _sigue()
		"quieto":
			if _ve(o): alerta += dt * 1.6; _busca = o
			else: alerta = maxf(0.0, alerta - dt * 0.12)
			oyo = maxf(0.0, oyo - dt * 0.12)
			if alerta > 1.0: _despierta()
			elif oyo > 1.0: _duda()
			elif maxf(alerta, oyo) > 0.3: mira = mira.slerp((_busca - pos).normalized(), minf(1.0, dt * 1.5))
		"duda": # va hasta donde sonó, mira para los dos lados y, si no hay nada, se queda ahí
			alerta = alerta + dt * 2.4 if _ve(o) else maxf(0.0, alerta - dt * 0.3)
			if alerta > 1.0 or l < 1.2: _busca = o; _despierta()
			elif pos.distance_to(_busca) < 0.9 or t > 14.0 or _mirando > 0.0:
				_mirando += dt; mira = mira.rotated(sin(_mirando * 2.6) * dt * 1.5); anima("quieto", 1.0, 0.3)
				if _mirando > Iso5Ajustes.DUDA: _calma()
			else: _camina_a(ficha.vel * Iso5Ajustes.DUDA_CAMINA, dt)
		"busca":
			if _ve(o): _busca = o; _olvida = Iso5Ajustes.OLVIDA
			_olvida -= dt; var a := _busca - pos
			var ahi := l < 1.2 or _ve(o)
			if (a.length() < 0.7 and not ahi) or _olvida <= 0.0: _duda() # lo perdió: se queda buscándolo
			elif l < 1.15 and blanco.alcanzable() and ahi and not j.poseidos.any(func(z): return z != self and z.blanco == blanco and (z.estado == "agarra" or z.estado == "ataca") and z.pos.distance_to(o) < 1.6): _ataca() # de a uno
			elif ahi and l < 1.0: mira = d.normalized(); anima("quieto", 1.0, 0.2) # espera a que se levante
			else:
				_camina_a(ficha.corre if _corre or l < 4.0 else ficha.vel, dt); if randf() < dt * 0.09: _voz(0.5)
		"ataca":
			mira = mira.slerp(d.normalized(), minf(1.0, dt * (3.0 if t < 0.6 else 0.0)))
			if t > 0.74 and not _pego:
				_pego = true
				if l < 1.35 and blanco.alcanzable(): blanco.manotazo(self)
				else: j.son.toca("aire", 0.4, pos)
			if t > 1.0 and estado == "ataca": _sigue()
		"escucha":
			mira = mira.slerp((_busca - pos).normalized(), minf(1.0, dt * 2.0)); anima("quieto", 1.0, 0.35)
			if sale: llamado -= dt; if llamado <= 0.0: estado = "se_va"; t = 0.0
		"se_va":
			_busca = sale[0]
			if sale.size() > 1: _camina_a(ficha.vel * 1.15, dt)
			else: mira = mira.slerp((_busca - pos).normalized(), minf(1.0, dt * 4.0)); pos += mira * ficha.vel * 1.15 * dt; anima("camina", ficha.vel * 1.15 / 0.62 * 0.72, 0.2)
			if pos.distance_to(sale[0]) < 2.6 and sale.size() > 1: sale.pop_front()
		"dolor": if t > dura(ahora): _sigue()
		"cae": if t > dura(ahora): estado = "piso"; t = 0.0
		"piso": if t > 1.1: estado = "para"; t = 0.0; anima("parab" if ahora == "boca" else "para", 1.0, 0.1)
		"para": if t > 1.27: _sigue()
		"agarra": pos = pos.lerp(j.tomero.pos + (pos - j.tomero.pos).normalized() * 0.52, minf(1.0, dt * 12.0)); mira = d.normalized(); anima("camina", 1.7, 0.1)
	if estado != "muerto" and not (estado == "se_va" and sale.size() == 1): pos = j.mundo.saca(pos, 0.3) # el último tramo lo hacen entre los micros
	position = Vector3(pos.x, lerpf(position.y, j.mundo.piso(pos.x, pos.y), minf(1.0, dt * 14.0)), pos.y); encara(mira); super.avanza(dt)

func _camina_a(vel: float, dt: float) -> void:
	var h: Vector2 = (j.mundo.camino(pos, _busca, self) - pos).normalized()
	for z: Iso5Poseido in j.poseidos: # se abren para no ir encimados
		if z != self and z.parado(): var e := pos - z.pos; var q := e.length(); if q < 0.9 and q > 0.01: h += e / q * (0.9 - q) * 1.6
	var antes := pos; mira = mira.slerp(h.normalized(), minf(1.0, dt * 4.0)); pos = j.mundo.saca(pos + h.normalized() * vel * dt, 0.3)
	if antes.distance_to(pos) < vel * dt * 0.45: pos = j.mundo.saca(pos + Vector2(-h.y, h.x).normalized() * _lado * vel * dt, 0.3); if randf() < dt * 0.35: _lado = -_lado
	anima("camina", vel / 0.62 * 0.72, 0.2)

func _voz(vol := 0.7) -> void: j.son.toca({"gordo": "gordo", "viejita": "nelida", "mujer": "bufido"}.get(tipo, "bufido"), vol, pos)
## Lo que lleva sobre la cabeza: "?" si oyó algo y no sabe qué es, "!" cuando acaba de ver a alguien.
## Ya no pelea: está quieto, oyendo la campana, o se está yendo.
func manso() -> bool: return estado in ["quieto", "duda", "escucha", "se_va"]
## Oye la campana: levanta la cabeza y suelta lo que tenga. Con cuanto, además se va dentro de ese rato.
func escucha(donde: Vector2, camino: Array[Vector2] = [], cuanto := 0.0) -> void:
	if not vivo(): return
	_busca = donde; if camino: sale = camino.duplicate(); llamado = cuanto
	if estado == "agarra": j.tomero.lo_soltaron(self)
	if not estado in ["cae", "piso", "para", "dolor", "se_va"]: estado = "escucha"; t = 0.0; anima("quieto", 1.0, 0.35)
func signo() -> String:
	if not vivo() or not visible: return ""
	return "!" if _signo > 0.0 else "?" if estado == "duda" or estado == "quieto" and maxf(alerta, oyo) > 0.3 else ""
func desde_el_signo() -> float: return Iso5Ajustes.SIGNO - _signo if _signo > 0.0 else 9.0
func _duda() -> void: estado = "duda"; t = 0.0; sabe = false; alerta = 0.0; oyo = 0.0; _mirando = 0.0; _voz(0.3)
func _calma() -> void: estado = "quieto"; alerta = 0.0; oyo = 0.0; anima("quieto", 1.0, 0.3)
func _lo_vio() -> void: if not sabe: sabe = true; _signo = Iso5Ajustes.SIGNO
## Ya viene: sabe dónde están, así que no lleva signo.
func viene() -> void: sabe = true; blanco = j.presa(self); alerta = 1.0; estado = "busca"; _busca = blanco.pos; _olvida = 25.0; _corre = randf() < 0.6
func _despierta() -> void:
	_lo_vio(); estado = "busca"; _olvida = Iso5Ajustes.OLVIDA; _voz(0.9)
	for z: Iso5Poseido in j.poseidos: # se contagian
		if z == self or z.pos.distance_to(pos) >= 5.0: continue
		if z.estado == "quieto": z.oyo += 0.45; z._busca = _busca
		elif z.estado == "acosa": z.alerta += 0.45
func _ataca() -> void: estado = "ataca"; t = 0.0; _pego = false; anima("ataca", 1.0, 0.1, true); if randf() < 0.5: _voz()
func _sigue() -> void:
	if sale: estado = "escucha"; t = 0.0; return
	_lo_vio(); estado = "busca"; _busca = blanco.pos if blanco else j.tomero.pos; _olvida = Iso5Ajustes.OLVIDA; t = 0.0
## Se le tira al perro; recula: el perro lo sacó de un tarascón.
func se_tira() -> void: _tirona = 0.75; anima("ataca", 1.3, 0.1, true)
func recula() -> void: if estado == "acosa": _tirona = -0.7; anima("empujado", 1.0, 0.06, true); brilla(0.7); j.despues(0.06, brilla.bind(0.0))
func lo_muerde(cuanto: float) -> void: estado = "mordido"; t = 0.0; _tirona = cuanto; anima("panza", 0.5, 0.1, true)
func agarra() -> void: estado = "agarra"; t = 0.0; j.son.toca("agarra", 0.7, pos)
func suelta(d: Vector2) -> void: estado = "dolor"; t = 0.0; _empuje = d * 4.2; anima("empujado", 1.0, 0.06, true)

## desde: hacia dónde va el golpe. Los fuertes lo voltean; el que pierde toda la vida no se levanta.
func pega(danio: float, desde: Vector2, fuerte := false, bala := false) -> void:
	if not vivo(): return
	if estado == "agarra": j.tomero.lo_soltaron(self)
	vida -= danio; var de_frente := mira.dot(desde) < 0.0; brilla(1.0); j.despues(0.06, brilla.bind(0.0))
	j.chispas.salta(position + Vector3(0, 1.15, 0), 16 if bala else 6, Color("7a1616"), 2.6, Vector3(desde.x, 0.5, desde.y), 7.0, 1.7); j.son.toca("impacto" if bala else "golpe", 0.8, pos); _empuje = desde * (3.4 if fuerte else 1.4); t = 0.0
	if vida <= 0.0:
		estado = "muerto"; anima(["vuela", "cae", "rodillas"].pick_random() if de_frente and fuerte else ["cae", "rodillas"].pick_random() if de_frente else "boca", 1.0, 0.05, true); j.son.toca("muere", 0.6, pos); j.murio(self); return
	if estado in ["cae", "piso", "para"]: estado = "piso"; return
	alerta = 1.0
	if fuerte: estado = "cae"; mira = -desde if de_frente else desde; anima("cae" if de_frente else "boca", 1.0, 0.05, true)
	else: estado = "dolor"; anima(["cara", "panza"].pick_random() if de_frente else "nuca", 1.0, 0.05, true)
