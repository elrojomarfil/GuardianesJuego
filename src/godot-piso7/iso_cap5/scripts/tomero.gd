class_name Iso5Tomero
extends Iso5Cuerpo
## Tomero: a pie o a caballo. La escopeta es de dos tiros; de cerca, culatazo o empujón. Si lo agarran, hay que zafarse.

const REPITEN := ["quieto", "camina", "corre", "agachado", "agachado_camina", "apunta", "apunta_adelante", "apunta_atras", "apunta_costado", "agarrado", "lleva", "lleva_camina"]

var j: Node
var pos := Vector2.ZERO
var mira := Vector2.RIGHT
var v := Vector2.ZERO
var vida := Iso5Ajustes.VIDAS
var estado := "libre" ## libre, golpe, empuja, recarga, dolor, agarrado, muerto
var t := 0.0
var agachado := false
var apunta := false
var abre := Iso5Ajustes.ABRE_MAL
var cargada := 2
var cartuchos := Iso5Ajustes.CARTUCHOS
var zafa := 0.0
var _agarra: Iso5Poseido
var _espera := 0.0
var _intocable := 0.0
var _paso := 0.0
var _hecho := false
var _muerde := 0.0
var arma: MeshInstance3D
var fal: MeshInstance3D
var con_fal := false
var balas := Iso5Ajustes.BALAS_FAL
var _rafaga := 0
var _luego := Callable()
var _cuanto := 0.0
var carga_ := false ## lleva algo entre dos: va despacio y no corre

## Hace algo con las manos un rato y después sigue.
func hacer(a: String, cuanto: float, luego := Callable()) -> void: _pone("hace", a); _cuanto = cuanto; _luego = luego; v = Vector2.ZERO

func alcanzable() -> bool: return not j.historia.quieta() and estado != "muerto" and _intocable <= 0.0 and estado != "agarrado"
func _pone(e: String, a := "", vel := 1.0) -> void: estado = e; t = 0.0; _hecho = false; if a: anima(a, vel, 0.06, true)

func alcance() -> float: return Iso5Ajustes.FAL_ALCANCE if con_fal else Iso5Ajustes.ALCANCE
## Pasa de la escopeta al FAL y al revés.
func cambia(avisa := true) -> void:
	if estado in ["muerto", "agarrado"] or _rafaga > 0: return
	con_fal = not con_fal; _espera = maxf(_espera, 0.3); abre = _mal(); if estado == "recarga": estado = "libre"
	if avisa: j.son.toca("amartilla", 0.6)
func _mal() -> float: return Iso5Ajustes.FAL_ABRE_MAL if con_fal else Iso5Ajustes.ABRE_MAL
## A qué velocidad va si corre mientras apunta; y cómo se llaman sus pasos en el modelo.
func _trota() -> float: return Iso5Ajustes.APUNTANDO
func _pasos() -> Dictionary: return {}
func _bien() -> float: return Iso5Ajustes.FAL_ABRE if con_fal else Iso5Ajustes.ABRE
## Una bala del FAL: le da al primero que cruza.
func _bala() -> void:
	if estado != "libre" or balas <= 0: _rafaga = 0; return
	balas -= 1; _rafaga -= 1; anima("tira", 1.6, 0.02, true); t = 0.0; j.son.toca("fal", 0.75); j.ruido(pos, Iso5Ajustes.RUIDO_FAL, 0.5); j.sacude(1.6)
	var va := mira.rotated(deg_to_rad(randf_range(-abre, abre))); var boca := Vector3(pos.x, position.y + 1.22, pos.y) + Vector3(mira.x, 0, mira.y) * 1.05; j.fogonazo(boca); j.chispas.salta(boca, 6, Color("ffe0a0"), 7.0, Vector3(mira.x, 0.05, mira.y), 0.07, 1.4, 0.0); j.chispas.salta(boca - Vector3(mira.x, 0, mira.y) * 0.7, 1, Color("d8a850"), 2.0, Vector3(-mira.y, 0.8, mira.x), 1.2, 1.3)
	var hasta: float = Iso5Ajustes.FAL_ALCANCE * j.mundo.corta(pos, pos + va * Iso5Ajustes.FAL_ALCANCE, 1.25); var le: Iso5Poseido = null
	for z: Iso5Poseido in j.poseidos: if z.vivo() and not z.caido(): var d := z.pos - pos; var k := d.dot(va); if k > 0.05 and k < hasta + 0.3 and absf(d.cross(va)) < 0.04 + z.ancho: hasta = k; le = z
	j.traza(boca, boca + Vector3(va.x, 0, va.y) * hasta); if le: le.pega(Iso5Ajustes.FAL_DANIO, va, _rafaga == 0, true)
	abre = minf(_mal(), abre + 0.9)
	if _rafaga > 0: j.despues(Iso5Ajustes.ENTRE_BALAS, _bala)
	elif balas <= 0: j.despues(0.5, func() -> void: if con_fal: cambia())

func dispara() -> void:
	if estado != "libre" or _espera > 0.0: return
	if con_fal:
		if balas <= 0: _espera = 0.4; j.son.toca("vacia", 0.7); cambia(false)
		else: _espera = Iso5Ajustes.FAL_ENTRE; _rafaga = mini(Iso5Ajustes.RAFAGA, balas); _bala()
		return
	if cargada <= 0:
		if cartuchos > 0: _pone("recarga", "recarga", dura("recarga") / Iso5Ajustes.RECARGA); j.son.toca("amartilla", 0.6)
		else: _espera = 0.4; j.son.toca("vacia", 0.7); if balas > 0: cambia(false)
		return
	cargada -= 1; _espera = Iso5Ajustes.ENTRE_TIROS; t = 0.0; anima("tira", 1.0, 0.03, true); j.son.toca("escopeta", 0.9); j.ruido(pos, Iso5Ajustes.RUIDO_TIRO, 1.2); j.sacude(3.0)
	var boca := Vector3(pos.x, position.y + 1.22, pos.y) + Vector3(mira.x, 0, mira.y) * 1.0; j.fogonazo(boca); j.chispas.salta(boca, 9, Color("ffd890"), 7.0, Vector3(mira.x, 0.05, mira.y), 0.09, 1.6, 0.0); j.chispas.salta(boca, 7, Color("b8b0a4"), 1.4, Vector3(mira.x, 0.3, mira.y), 0.8, 2.0, -0.3)
	var hasta: float = Iso5Ajustes.ALCANCE * j.mundo.corta(pos, pos + mira * Iso5Ajustes.ALCANCE, 1.25)
	for z: Iso5Poseido in j.poseidos.duplicate():
		if not z.vivo(): continue
		var d := z.pos - pos; var l := d.length(); if l > hasta + 0.3 or l < 0.05: continue
		var fuera := absf(angle_difference(mira.angle(), d.angle())); var ancho := atan2(z.ancho, l); var cono := deg_to_rad(abre); if fuera > cono + ancho: continue
		var parte := clampf((ancho * 1.6 + 0.02) / cono, 0.25, 1.0) * (1.0 if fuera < cono * 0.6 + ancho else 0.6); var c := 1.0 - clampf((l - 2.5) / (Iso5Ajustes.ALCANCE - 2.5), 0.0, 1.0) # de lejos la perdigonada se abre
		z.pega(lerpf(Iso5Ajustes.DANIO_LEJOS, Iso5Ajustes.DANIO_CERCA, c) * parte, d.normalized(), l < 6.0, true)
	abre = Iso5Ajustes.ABRE_MAL
	if cargada == 0 and cartuchos > 0: j.despues(Iso5Ajustes.ENTRE_TIROS + 0.05, func() -> void: if estado == "libre": dispara())

func _carga() -> void: var n := mini(2 - cargada, cartuchos); cargada += n; cartuchos -= n; j.son.toca("casquillo", 0.5)
func golpea() -> void: if estado == "libre": _apunta_al_cercano(1.9); _pone("golpe", "culatazo"); j.son.toca("aire", 0.5)
func empuja() -> void: if estado == "libre": _apunta_al_cercano(1.9); _pone("empuja", "empuja"); j.son.toca("aire", 0.4)
func _apunta_al_cercano(r: float) -> void:
	var m := r; for z: Iso5Poseido in j.poseidos: if z.vivo() and z.pos.distance_to(pos) < m and not z.caido(): m = z.pos.distance_to(pos); mira = (z.pos - pos).normalized()
func _alcanza(r: float, que: Callable) -> void:
	for z: Iso5Poseido in j.poseidos.duplicate(): var d := z.pos - pos; if z.vivo() and d.length() < r and (d.length() < 0.5 or absf(angle_difference(mira.angle(), d.angle())) < 0.95): que.call(z, d.normalized())

func manotazo(z: Iso5Poseido) -> void:
	if estado == "hace": _luego = Callable()
	if randf() < Iso5Ajustes.AGARRE and _agarra == null: lo_agarra(z); return
	_hiere(1); if estado != "muerto": _pone("dolor", "golpeado"); _intocable = 1.7
func lo_agarra(z: Iso5Poseido) -> void: _agarra = z; zafa = 0.35; _muerde = Iso5Ajustes.AGARRE_MUERDE; z.agarra(); _pone("agarrado", "agarrado"); mira = (z.pos - pos).normalized()
## Un golpe que lo manda lejos.
func revolea(n: int, d: Vector2) -> void:
	if estado == "hace": _luego = Callable()
	_hiere(n); _empuje = d; _intocable = 1.7; if estado != "muerto": _pone("dolor", "golpeado")
var _empuje := Vector2.ZERO
var minimo := 0 ## frente al Gómez siempre le queda un corazón: las campanas llegan a tiempo
func _hiere(n: int) -> void:
	vida = maxi(minimo, vida - n); j.duele(); j.son.toca("herida", 0.8); j.chispas.salta(position + Vector3(0, 1.2, 0), 7, Color("8a1818"), 1.8, Vector3.UP * 0.6, 6.0, 1.5)
	if vida <= 0: if _agarra: _agarra._sigue(); _agarra = null
	if vida <= 0: _pone("muerto", "muere"); j.perdio()
func forcejea() -> void:
	if estado != "agarrado": return
	zafa += 1.0 / Iso5Ajustes.AGARRE_SUELTA; j.sacude(0.8)
	if zafa >= 1.0:
		var z := _agarra; _agarra = null; z.suelta((z.pos - pos).normalized()); _pone("empuja", "empuja"); _hecho = true; _intocable = 1.5; j.son.toca("golpe", 0.8)
		for o: Iso5Poseido in j.poseidos: if o != z and o.parado() and not o.estado in ["quieto", "atento", "duda"] and o.pos.distance_to(pos) < 1.5: o.suelta((o.pos - pos).normalized()) # al soltarse abre lugar
## Lo sueltan porque empieza una escena.
func suelto() -> void:
	if _agarra: _agarra.suelta((_agarra.pos - pos).normalized()); _agarra = null
	_rafaga = 0; if estado != "muerto": _pone("libre")
func lo_soltaron(z: Iso5Poseido) -> void: if z == _agarra: _agarra = null; _pone("libre"); _intocable = 0.6

## Se da vuelta hacia donde apunta o, si no, hacia donde camina.
func _gira(q: Vector2, al: Vector2, dt: float) -> void:
	if al != Vector2.ZERO: mira = mira.slerp(al, minf(1.0, dt * 16.0)) if mira.dot(al) > -0.95 else al
	elif q.length() > 0.1: mira = Vector2.from_angle(rotate_toward(mira.angle(), q.angle(), dt * 11.0))

## quiere: hacia dónde camina (0 a 1 de largo, en el suelo). al: hacia dónde apunta, o cero.
func mueve(quiere: Vector2, corre: bool, al: Vector2, dt: float) -> void:
	t += dt; _espera -= dt; _intocable -= dt
	var vel := 0.0; var q := quiere; apunta = al != Vector2.ZERO and estado == "libre"
	match estado:
		"libre":
			vel = Iso5Ajustes.CARGA if carga_ else (_trota() if corre else Iso5Ajustes.APUNTANDO) if apunta else Iso5Ajustes.AGACHADO if agachado else Iso5Ajustes.CORRE if corre else Iso5Ajustes.CAMINA
			_gira(q, al if apunta else Vector2.ZERO, dt)
		"hace": if t > _cuanto: estado = "libre"; var l := _luego; _luego = Callable(); if l.is_valid(): l.call()
		"golpe":
			vel = 0.35; if t > 0.25 and not _hecho: _hecho = true; _alcanza(Iso5Ajustes.CULATAZO_LEJOS, func(z: Iso5Poseido, d: Vector2) -> void: z.pega(Iso5Ajustes.CULATAZO, d, randf() < 0.3)); j.ruido(pos, 5.0, 0.3)
			if t > 0.62: estado = "libre"
		"empuja":
			vel = 0.3; if t > 0.2 and not _hecho: _hecho = true; _alcanza(Iso5Ajustes.EMPUJON_LEJOS, func(z: Iso5Poseido, d: Vector2) -> void: if z.parado(): z.suelta(d); j.son.toca("golpe", 0.5))
			if t > 0.56: estado = "libre"
		"recarga": vel = Iso5Ajustes.AGACHADO if agachado else Iso5Ajustes.CAMINA; _gira(q, al, dt); if t > Iso5Ajustes.RECARGA: _carga(); j.son.toca("amartilla", 0.7); estado = "libre"
		"dolor": if t > 0.42: estado = "libre"
		"agarrado":
			zafa = maxf(0.0, zafa - dt * 0.22); _muerde -= dt; mira = (_agarra.pos - pos).normalized()
			if _muerde <= 0.0: _muerde = Iso5Ajustes.AGARRE_MUERDE; j.son.toca("muerde", 0.8); _hiere(1)
	abre = move_toward(abre, _bien() * (1.45 if quiere.length() > 0.1 else 1.0), dt * (_mal() - _bien()) / Iso5Ajustes.AFINA) if apunta or _rafaga > 0 else _mal()
	v = v.move_toward(q.limit_length(1.0) * vel, dt * 16.0); var antes := pos; var lleva_ := (v + _empuje) * dt; var pasos := maxi(1, ceili(lleva_.length() / 0.15))
	for i in pasos: pos = j.mundo.saca(pos + lleva_ / pasos, 0.3) # de a poco: a pocos cuadros por segundo, el mazazo lo pasaba del otro lado de la pared
	_empuje = _empuje.move_toward(Vector2.ZERO, dt * 16.0); var va_ := antes.distance_to(pos) / maxf(dt, 0.0001)
	for z: Iso5Poseido in j.poseidos: if (z.parado() or z.ancho > 0.5 and z.vivo()) and z != _agarra: var e := pos - z.pos; var l := e.length(); var m := 0.23 + z.ancho; if l < m and l > 0.01: pos += e / l * (m - l) * 0.5
	if estado == "libre":
		if t > 0.4 or not ahora in ["tira"]:
			if carga_: anima("lleva" if va_ < 0.15 else "lleva_camina", 1.0 if va_ < 0.15 else va_ / 1.25, 0.14)
			elif va_ < 0.15: anima("apunta" if apunta else "agachado" if agachado else "quieto", 1.0, 0.14)
			elif apunta: anima("apunta", 1.0, 0.14)
			elif agachado: anima("agachado_camina", va_ / 0.83, 0.14)
			elif va_ > 2.5: anima("corre", va_ / 3.6, 0.12)
			else: anima("camina", va_ / 1.38, 0.12)
	if estado == "recarga" or estado == "libre" and (ahora == "tira" or apunta and ahora == "apunta"): piernas().anda(v, va_, mira, agachado and estado == "recarga", _pasos())
	elif capas: capas.suelta(estado == "libre" and va_ >= 0.15)
	_paso += va_ * dt
	if _paso > (1.15 if va_ > 2.5 else 0.68):
		_paso = 0.0
		j.son.toca("paso-corre" if va_ > 2.5 else "paso-camina", 0.2 if agachado else 0.5 if va_ > 2.5 else 0.38)
	if va_ > 0.2: j.ruido(pos, 1.2 if agachado else 9.0 if va_ > 2.5 else 3.6, dt)
	var y: float = j.mundo.piso(pos.x, pos.y); position = Vector3(pos.x, lerpf(position.y, y, minf(1.0, dt * 14.0)), pos.y); encara(mira)
	arma.visible = not con_fal and not carga_; fal.visible = con_fal and not carga_
