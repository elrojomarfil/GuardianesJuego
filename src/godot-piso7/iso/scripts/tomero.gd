class_name IsoTomero
extends IsoCuerpo
## Tomero: a pie o a caballo. La escopeta es de dos tiros; de cerca, culatazo o empujón. Si lo agarran, hay que zafarse.

const REPITEN := ["quieto", "camina", "corre", "agachado", "agachado_camina", "apunta", "apunta_adelante", "apunta_atras", "apunta_costado", "agarrado", "mquieto", "mcamina", "mtrota", "mgalopa", "mfrena", "mapunta", "lleva", "lleva_camina", "clava", "come", "aguanta"]

var j: Node
var pos := Vector2.ZERO
var mira := Vector2.RIGHT
var v := Vector2.ZERO
var vida := IsoAjustes.VIDAS
var estado := "libre" ## libre, golpe, empuja, recarga, dolor, agarrado, muerto
var t := 0.0
var agachado := false
var montado := false
var apunta := false
var abre := IsoAjustes.ABRE_MAL
var cargada := 2
var cartuchos := IsoAjustes.CARTUCHOS
var zafa := 0.0
var _agarra: IsoPoseido
var _espera := 0.0
var _intocable := 0.0
var _paso := 0.0
var _hecho := false
var _muerde := 0.0
var _mapunta := 0.0 ## a caballo, cuánto hace que levantó la escopeta
var arma: MeshInstance3D
var lleva := "" ## lo que tiene en brazos: tablas, lena, agua, comida, nafta
var _bulto: MeshInstance3D
var _luego := Callable()
var _cuanto := 0.0

## Le pone algo en los brazos (o se lo saca, con "").
func carga_cosa(que: String) -> void:
	lleva = que; agachado = false; if _bulto: _bulto.queue_free(); _bulto = null
	if que: _bulto = j.mundo.cosa(que); add_child(_bulto); _bulto.position = Vector3(0.42, 0.98, 0)
## Hace algo con las manos un rato y después sigue.
func hacer(a: String, cuanto: float, luego := Callable()) -> void: _pone("hace", a); _cuanto = cuanto; _luego = luego; v = Vector2.ZERO

func alcanzable() -> bool: return estado != "muerto" and _intocable <= 0.0 and estado != "agarrado"
func _pone(e: String, a := "", vel := 1.0) -> void: estado = e; t = 0.0; _hecho = false; if a: anima(a, vel, 0.06, true)

func monta(si: bool) -> void:
	montado = si; agachado = false; estado = "libre"; torcido = 0.0; apunta = false; ahora = ""
	if si: j.caballo.viene = false; j.son.toca("casco-camina", 0.5); mira = j.caballo.dir()
	else: var l := Vector2(-j.caballo.dir().y, j.caballo.dir().x) * -1.0; pos = j.mundo.saca(j.caballo.pos + l * 1.0, 0.32); position.y = j.mundo.piso(pos.x, pos.y)

func dispara() -> void:
	if lleva: return
	if estado != "libre" or _espera > 0.0: return
	if cargada <= 0:
		if cartuchos > 0 and not montado: _pone("recarga", "recarga", dura("recarga") / IsoAjustes.RECARGA); j.son.toca("amartilla", 0.6)
		elif cartuchos > 0: _espera = 1.3; _carga(); j.son.toca("amartilla", 0.6)
		else: _espera = 0.4; j.son.toca("vacia", 0.7)
		return
	cargada -= 1; _espera = IsoAjustes.ENTRE_TIROS; t = 0.0; anima("mtira" if montado else "tira", 1.0, 0.03, true); j.son.toca("escopeta", 0.9); j.ruido(pos, IsoAjustes.RUIDO_TIRO, 1.2); j.sacude(3.0)
	var boca := Vector3(pos.x, position.y + 1.22, pos.y) + Vector3(mira.x, 0, mira.y) * 1.0; j.fogonazo(boca); j.chispas.salta(boca, 9, Color("ffd890"), 7.0, Vector3(mira.x, 0.05, mira.y), 0.09, 1.6, 0.0); j.chispas.salta(boca, 7, Color("b8b0a4"), 1.4, Vector3(mira.x, 0.3, mira.y), 0.8, 2.0, -0.3)
	var hasta: float = IsoAjustes.ALCANCE * j.mundo.corta(pos, pos + mira * IsoAjustes.ALCANCE, 1.25)
	for z: IsoPoseido in j.poseidos.duplicate():
		if not z.vivo(): continue
		var d := z.pos - pos; var l := d.length(); if l > hasta + 0.3 or l < 0.05: continue
		var fuera := absf(angle_difference(mira.angle(), d.angle())); var ancho := atan2(0.32, l); var cono := deg_to_rad(abre); if fuera > cono + ancho: continue
		var parte := clampf((ancho * 1.6 + 0.02) / cono, 0.25, 1.0) * (1.0 if fuera < cono * 0.6 + ancho else 0.6); var c := 1.0 - clampf((l - 2.5) / (IsoAjustes.ALCANCE - 2.5), 0.0, 1.0) # de lejos la perdigonada se abre
		z.pega(lerpf(IsoAjustes.DANIO_LEJOS, IsoAjustes.DANIO_CERCA, c) * parte, d.normalized(), l < 6.0, true)
	abre = IsoAjustes.ABRE_MAL
	if cargada == 0 and cartuchos > 0 and not montado: j.despues(IsoAjustes.ENTRE_TIROS + 0.05, func() -> void: if estado == "libre": dispara())

func _carga() -> void: var n := mini(2 - cargada, cartuchos); cargada += n; cartuchos -= n; j.son.toca("casquillo", 0.5)
func golpea() -> void: if estado == "libre" and not montado and not lleva: _apunta_al_cercano(1.9); _pone("golpe", "culatazo"); j.son.toca("aire", 0.5)
func empuja() -> void: if estado == "libre" and not montado and not lleva: _apunta_al_cercano(1.9); _pone("empuja", "empuja"); j.son.toca("aire", 0.4)
## Por atrás, al que no lo vio: igual que en iso_sigilo/scripts/tomero.gd.
func de_espaldas() -> IsoSPoseido: return IsoSTomero.a_mano(j.poseidos, pos, mira) if estado == "libre" and not lleva and not montado else null
func ahorca() -> void:
	var z := de_espaldas(); if z == null: return
	mira = z.mira; pos = j.mundo.saca(z.pos - z.mira * 0.36, 0.25); hacer("ahorca", IsoSAjustes.AHORCA); z.lo_agarran(); j.ruido(pos, IsoSAjustes.RUIDO_AHORCA, 0.5)
func _apunta_al_cercano(r: float) -> void:
	var m := r; for z: IsoPoseido in j.poseidos: if z.vivo() and z.pos.distance_to(pos) < m and not z.caido(): m = z.pos.distance_to(pos); mira = (z.pos - pos).normalized()
func _alcanza(r: float, que: Callable) -> void:
	for z: IsoPoseido in j.poseidos.duplicate(): var d := z.pos - pos; if z.vivo() and d.length() < r and (d.length() < 0.5 or absf(angle_difference(mira.angle(), d.angle())) < 0.95): que.call(z, d.normalized())

func manotazo(z: IsoPoseido) -> void:
	if lleva: j.historia.se_le_cae()
	if estado == "hace": _luego = Callable()
	if montado: j.caballo.encabrita(); _hiere(1); _intocable = 2.2; return
	if randf() < IsoAjustes.AGARRE and _agarra == null: _agarra = z; zafa = 0.35; _muerde = IsoAjustes.AGARRE_MUERDE; z.agarra(); _pone("agarrado", "agarrado"); mira = (z.pos - pos).normalized(); return
	_hiere(1); if estado != "muerto": _pone("dolor", "golpeado"); _intocable = 1.7
func _hiere(n: int) -> void:
	vida -= n; j.duele(); j.son.toca("herida", 0.8); j.chispas.salta(position + Vector3(0, 1.2, 0), 7, Color("8a1818"), 1.8, Vector3.UP * 0.6, 6.0, 1.5)
	if vida <= 0: if _agarra: _agarra._sigue(); _agarra = null
	if vida <= 0: if montado: monta(false)
	if vida <= 0: _pone("muerto", "muere"); j.perdio()
func forcejea() -> void:
	if estado != "agarrado": return
	zafa += 1.0 / IsoAjustes.AGARRE_SUELTA; j.sacude(0.8)
	if zafa >= 1.0:
		var z := _agarra; _agarra = null; z.suelta((z.pos - pos).normalized()); _pone("empuja", "empuja"); _hecho = true; _intocable = 1.5; j.son.toca("golpe", 0.8)
		for o: IsoPoseido in j.poseidos: if o != z and o.parado() and not o.manso() and o.pos.distance_to(pos) < 1.5: o.suelta((o.pos - pos).normalized()) # al soltarse abre lugar
func lo_soltaron(z: IsoPoseido) -> void: if z == _agarra: _agarra = null; _pone("libre"); _intocable = 0.6

## Se da vuelta hacia donde apunta o, si no, hacia donde camina.
func _gira(q: Vector2, al: Vector2, dt: float) -> void:
	if al != Vector2.ZERO: mira = mira.slerp(al, minf(1.0, dt * 16.0)) if mira.dot(al) > -0.95 else al
	elif q.length() > 0.1: mira = Vector2.from_angle(rotate_toward(mira.angle(), q.angle(), dt * 11.0))

## quiere: hacia dónde camina (0 a 1 de largo, en el suelo). al: hacia dónde apunta, o cero.
func mueve(quiere: Vector2, corre: bool, al: Vector2, dt: float) -> void:
	t += dt; _espera -= dt; _intocable -= dt
	if montado: _a_caballo(al, dt); return
	var vel := 0.0; var q := quiere; apunta = al != Vector2.ZERO and estado in ["libre"] and not lleva
	match estado:
		"libre":
			vel = IsoAjustes.EN_BRAZOS if lleva else IsoAjustes.APUNTANDO if apunta else IsoAjustes.AGACHADO if agachado else IsoAjustes.CORRE if corre else IsoAjustes.CAMINA
			_gira(q, al if apunta else Vector2.ZERO, dt)
		"hace": if t > _cuanto: estado = "libre"; var l := _luego; _luego = Callable(); if l.is_valid(): l.call()
		"golpe":
			vel = 0.35; if t > 0.25 and not _hecho: _hecho = true; _alcanza(IsoAjustes.CULATAZO_LEJOS, func(z: IsoPoseido, d: Vector2) -> void: z.pega(IsoAjustes.CULATAZO, d, randf() < 0.3)); j.ruido(pos, 5.0, 0.3)
			if t > 0.62: estado = "libre"
		"empuja":
			vel = 0.3; if t > 0.2 and not _hecho: _hecho = true; _alcanza(IsoAjustes.EMPUJON_LEJOS, func(z: IsoPoseido, d: Vector2) -> void: if z.parado(): z.suelta(d); j.son.toca("golpe", 0.5))
			if t > 0.56: estado = "libre"
		"recarga": vel = IsoAjustes.AGACHADO if agachado else IsoAjustes.CAMINA; _gira(q, al, dt); if t > IsoAjustes.RECARGA: _carga(); j.son.toca("amartilla", 0.7); estado = "libre"
		"dolor": if t > 0.42: estado = "libre"
		"agarrado":
			zafa = maxf(0.0, zafa - dt * 0.22); _muerde -= dt; mira = (_agarra.pos - pos).normalized()
			if _muerde <= 0.0: _muerde = IsoAjustes.AGARRE_MUERDE; j.son.toca("muerde", 0.8); _hiere(1)
	abre = move_toward(abre, IsoAjustes.ABRE * (1.45 if quiere.length() > 0.1 else 1.0), dt * (IsoAjustes.ABRE_MAL - IsoAjustes.ABRE) / IsoAjustes.AFINA) if apunta else IsoAjustes.ABRE_MAL
	var agua: bool = j.mundo.en_el_agua(pos.x, pos.y); if agua: vel *= IsoAjustes.EN_EL_AGUA
	v = v.move_toward(q.limit_length(1.0) * vel, dt * 16.0); var antes := pos; pos = j.mundo.saca(pos + v * dt, 0.3); var va_ := antes.distance_to(pos) / maxf(dt, 0.0001)
	if estado == "hace" and ahora == "ahorca": pos = antes
	else: for z: IsoPoseido in j.poseidos: if z.parado() and z != _agarra: var e := pos - z.pos; var l := e.length(); if l < 0.55 and l > 0.01: pos += e / l * (0.55 - l) * 0.5
	if not j.caballo.viene or j.caballo.v < 0.5: # no se atraviesa al caballo
		var c: Vector2 = j.caballo.pos; var h: Vector2 = j.caballo.dir(); var k := clampf((pos - c).dot(h), -0.7, 0.9); var e := pos - c - h * k; var l := e.length(); if l < 0.62 and l > 0.01: pos += e / l * (0.62 - l)
	if estado == "libre":
		if t > 0.4 or not ahora in ["tira"]:
			if lleva: anima("lleva" if va_ < 0.15 else "lleva_camina", 1.0 if va_ < 0.15 else va_ / 1.25, 0.14)
			elif va_ < 0.15: anima("apunta" if apunta else "agachado" if agachado else "quieto", 1.0, 0.14)
			elif apunta: anima("apunta", 1.0, 0.14)
			elif agachado: anima("agachado_camina", va_ / 0.83, 0.14)
			elif va_ > 2.5: anima("corre", va_ / 3.6, 0.12)
			else: anima("camina", va_ / 1.38, 0.12)
	if estado == "recarga" or estado == "libre" and (ahora == "tira" or apunta and ahora == "apunta"): piernas().anda(v, va_, mira, agachado and estado == "recarga")
	elif capas: capas.suelta(estado == "libre" and va_ >= 0.15)
	_paso += va_ * dt
	if _paso > (1.15 if va_ > 2.5 else 0.68):
		_paso = 0.0
		if agua: j.son.toca("chapoteo", 0.5); j.chispas.salta(position + Vector3(0, 0.3, 0), 5, Color("8a9a98"), 1.7, Vector3.UP, 0.4, 1.3)
		else: j.son.toca("paso-corre" if va_ > 2.5 else "paso-camina", 0.2 if agachado else 0.5 if va_ > 2.5 else 0.38)
	if va_ > 0.2: j.ruido(pos, (IsoAjustes.RUIDO_CHAPOTEO_AGACHADO if agachado else IsoAjustes.RUIDO_CHAPOTEO) if agua and va_ < 2.5 else 1.2 if agachado else 9.0 if va_ > 2.5 else 3.6, dt)
	var y: float = j.mundo.piso(pos.x, pos.y) - (0.12 if agua else 0.0); position = Vector3(pos.x, lerpf(position.y, y, minf(1.0, dt * 14.0)), pos.y); encara(mira)
	arma.visible = lleva == "" and not (estado == "hace") and not j.historia.sin_arma()

func _a_caballo(al: Vector2, dt: float) -> void:
	var c: IsoCaballo = j.caballo; pos = c.pos; agachado = false; apunta = al != Vector2.ZERO; var h := c.dir()
	if apunta: mira = al; _mapunta = 0.35
	else: _mapunta -= dt; if _mapunta <= 0.0: mira = h
	abre = move_toward(abre, IsoAjustes.ABRE * (1.0 + c.v * 0.14), dt * 12.0) if apunta else IsoAjustes.ABRE_MAL
	var arriba := _mapunta > 0.0; torcido = lerp_angle(torcido, -angle_difference(h.angle(), mira.angle()) if arriba else 0.0, minf(1.0, dt * 14.0)); arma.visible = arriba
	if ahora == "mtira" and t < 0.4: pass
	elif arriba: anima("mapunta", 1.0, 0.12)
	elif c.en_aire: anima("msalta", c.dura("salta") / 0.83, 0.08)
	elif c.hace == "encabrita": anima("mencabrita", 1.0, 0.08)
	elif c.frena: anima("mfrena", 1.0, 0.1)
	else: anima({"camina": "mcamina", "trota": "mtrota", "galopa": "mgalopa"}.get(c.ahora, "mquieto"), c.ap.speed_scale if c.v > 0.1 else 1.0, 0.18)
	global_transform = c.silla()
