## 
class_name IsoVTomero
extends IsoVCuerpo
## Tomero, a pie. Sale de la casa con las manos vacías: hasta que agarra la escopeta pega trompadas. La escopeta es de dos tiros; de cerca, culatazo o empujón. Si lo agarran, hay que zafarse.

const REPITEN := ["quieto", "camina", "corre", "agachado", "agachado_camina", "apunta", "apunta_adelante", "apunta_atras", "apunta_costado", "agarrado", "lleva", "lleva_camina", "clava", "quieto_m", "camina_m", "corre_m", "agachado_m", "agachado_camina_m", "gira", "espalda", "espalda_camina", "vuelca", "colgado"]

var j: Node
var pos := Vector2.ZERO
var mira := Vector2.RIGHT
var v := Vector2.ZERO
var vida := float(IsoVAjustes.VIDAS)
var quema := 0.0 ## el ácido le humea en la ropa
var en_el_aire := 0.0
var _ente: IsoVEnte
var estado := "libre" ## libre, golpe, empuja, recarga, dolor, agarrado, muerto
var t := 0.0
var agachado := false
var apunta := false
var abre := IsoVAjustes.ABRE_MAL
var cargada := 2
var cartuchos := IsoVAjustes.CARTUCHOS
var zafa := 0.0
var _agarra: IsoVPoseido
var _espera := 0.0
var _intocable := 0.0
var _paso := 0.0
var _hecho := false
var _muerde := 0.0
var arma: MeshInstance3D
var mochila: MeshInstance3D ## la agarra en su casa: hasta ahí, no se ve
var lleva := "" ## el bidón, a la espalda
var _bulto: Node3D
var _luego := Callable()
var _cuanto := 0.0

## Le pone algo en los brazos (o se lo saca, con "").
func carga_cosa(que: String) -> void:
	lleva = que; agachado = false; if _bulto: _bulto.queue_free(); _bulto = null
	if que: var h := BoneAttachment3D.new(); h.bone_name = "pecho"; esq.add_child(h); var b: MeshInstance3D = j.mundo.cosa(que); h.add_child(b); b.position = Vector3(-0.27, 0.30, 0); b.rotation = Vector3(0, PI / 2, 0); _bulto = h
func armado() -> bool: return j.tiene.escopeta and lleva == ""
## Hace algo con las manos un rato y después sigue.
func hacer(a: String, cuanto: float, luego := Callable()) -> void: _pone("hace", a); _cuanto = cuanto; _luego = luego; v = Vector2.ZERO

func alcanzable() -> bool: return estado != "muerto" and _intocable <= 0.0 and estado != "agarrado" and estado != "colgado"
func _pone(e: String, a := "", vel := 1.0) -> void: estado = e; t = 0.0; _hecho = false; if a: anima(a, vel, 0.06, true)

func dispara() -> void:
	if not armado(): return
	if estado != "libre" or _espera > 0.0: return
	if cargada <= 0:
		if cartuchos > 0: _pone("recarga", "recarga", dura("recarga") / IsoVAjustes.RECARGA); j.son.toca("amartilla", 0.6)
		else: _espera = 0.4; j.son.toca("vacia", 0.7)
		return
	cargada -= 1; _espera = IsoVAjustes.ENTRE_TIROS; t = 0.0; anima("tira", 1.0, 0.03, true); j.son.toca("escopeta", 0.9); j.ruido(pos, IsoVAjustes.RUIDO_TIRO, 1.2); j.sacude(3.0)
	var boca := Vector3(pos.x, position.y + 1.22, pos.y) + Vector3(mira.x, 0, mira.y) * 1.0; j.fogonazo(boca); j.chispas.salta(boca, 9, Color("ffd890"), 7.0, Vector3(mira.x, 0.05, mira.y), 0.09, 1.6, 0.0); j.chispas.salta(boca, 7, Color("b8b0a4"), 1.4, Vector3(mira.x, 0.3, mira.y), 0.8, 2.0, -0.3)
	var hasta: float = IsoVAjustes.ALCANCE * j.mundo.corta(pos, pos + mira * IsoVAjustes.ALCANCE, 1.25)
	for z: IsoVPoseido in j.poseidos.duplicate():
		if not z.vivo(): continue
		var d := z.pos - pos; var l := d.length(); if l > hasta + 0.3 or l < 0.05: continue
		var fuera := absf(angle_difference(mira.angle(), d.angle())); var ancho := atan2(0.32, l); var cono := deg_to_rad(abre); if fuera > cono + ancho: continue
		var parte := clampf((ancho * 1.6 + 0.02) / cono, 0.25, 1.0) * (1.0 if fuera < cono * 0.6 + ancho else 0.6); var c := 1.0 - clampf((l - 2.5) / (IsoVAjustes.ALCANCE - 2.5), 0.0, 1.0) # de lejos la perdigonada se abre
		z.pega(lerpf(IsoVAjustes.DANIO_LEJOS, IsoVAjustes.DANIO_CERCA, c) * parte, d.normalized(), l < 6.0, true)
	if j.historia.ente: j.historia.ente.tiro(pos, mira, abre, hasta)
	abre = IsoVAjustes.ABRE_MAL
	if cargada == 0 and cartuchos > 0: j.despues(IsoVAjustes.ENTRE_TIROS + 0.05, func() -> void: if estado == "libre": dispara())

func _carga() -> void: var n := mini(2 - cargada, cartuchos); cargada += n; cartuchos -= n; j.son.toca("casquillo", 0.5)
func golpea() -> void: if estado == "libre" and not lleva: _apunta_al_cercano(1.9); _pone("golpe", "culatazo" if armado() else "punio"); j.son.toca("aire", 0.5)
## Por atrás, al que no lo vio: igual que en iso_sigilo/scripts/tomero.gd.
func de_espaldas() -> IsoSPoseido: return IsoSTomero.a_mano(j.poseidos, pos, mira) if estado == "libre" and not lleva else null
func ahorca() -> void:
	var z := de_espaldas(); if z == null: return
	mira = z.mira; pos = j.mundo.saca(z.pos - z.mira * 0.36, 0.25); hacer("ahorca", IsoSAjustes.AHORCA); z.lo_agarran(); j.ruido(pos, IsoSAjustes.RUIDO_AHORCA, 0.5)
func empuja() -> void: if estado == "libre" and not lleva: _apunta_al_cercano(1.9); _pone("empuja", "empuja"); j.son.toca("aire", 0.4)
func _apunta_al_cercano(r: float) -> void:
	var m := r; for z: IsoVPoseido in j.poseidos: if z.vivo() and z.pos.distance_to(pos) < m and not z.caido(): m = z.pos.distance_to(pos); mira = (z.pos - pos).normalized()
func _alcanza(r: float, que: Callable) -> void:
	for z: IsoVPoseido in j.poseidos.duplicate(): var d := z.pos - pos; if z.vivo() and d.length() < r and (d.length() < 0.5 or absf(angle_difference(mira.angle(), d.angle())) < 0.95): que.call(z, d.normalized())

func manotazo(z: IsoVPoseido) -> void:
	if lleva: j.historia.se_le_cae()
	if estado == "hace": _luego = Callable()
	if randf() < IsoVAjustes.AGARRE and _agarra == null: _agarra = z; zafa = 0.0; _muerde = IsoVAjustes.AGARRE_MUERDE; z.agarra(); _pone("agarrado", "agarrado"); mira = (z.pos - pos).normalized(); return
	_hiere(1); if estado != "muerto": _pone("dolor", "golpeado"); _intocable = 1.7
func hiere(n: float) -> void: _hiere(n); if estado not in ["muerto", "colgado", "agarrado"]: _pone("dolor", "golpeado"); _intocable = 1.4
func _hiere(n: float) -> void:
	vida -= n * (IsoVAjustes.CAMPERA if j.tiene.campera else 1.0); j.duele(); j.son.toca("herida", 0.8); j.chispas.salta(position + Vector3(0, 1.2, 0), 7, Color("8a1818"), 1.8, Vector3.UP * 0.6, 6.0, 1.5)
	if vida > 0.0: return
	vida = 0.0; if _agarra: _agarra._sigue(); _agarra = null
	if lleva: j.historia.se_le_cae()
	_pone("muerto", "muere"); en_el_aire = 0.0; torcido = 0.0; j.perdio()
## Un tentáculo lo agarró: del pie lo arrastra, de la cintura lo levanta. Hay que zafarse a los toques.
func lo_agarra_el_ente(e: IsoVEnte, alto: bool) -> void: _ente = e; zafa = 0.0; agachado = false; _pone("colgado", "colgado" if alto else "agarrado"); if not alto: anima("boca" if ap.has_animation("boca") else "colgado", 1.0, 0.1)
func cae_del_ente() -> void: _ente = null; en_el_aire = 0.0; pos = j.mundo.saca(pos, 0.3); if estado == "colgado": _pone("dolor", "golpeado"); _intocable = 1.5
func forcejea() -> void:
	if estado == "colgado":
		zafa += 1.0 / IsoVAjustes.ENTE.zafa; j.sacude(0.8); if zafa >= 1.0: var e := _ente; cae_del_ente(); if e: e.se_zafo()
		return
	if estado != "agarrado": return
	zafa += 1.0 / IsoVAjustes.AGARRE_SUELTA; j.sacude(0.8)
	if zafa >= 1.0:
		var z := _agarra; _agarra = null; z.suelta((z.pos - pos).normalized()); _pone("empuja", "empuja"); _hecho = true; _intocable = 1.5; j.son.toca("golpe", 0.8)
		for o: IsoVPoseido in j.poseidos: if o != z and o.parado() and o.estado != "quieto" and o.pos.distance_to(pos) < 1.5: o.suelta((o.pos - pos).normalized()) # al soltarse abre lugar
func lo_soltaron(z: IsoVPoseido) -> void: if z == _agarra: _agarra = null; _pone("libre"); _intocable = 0.6

## Se da vuelta hacia donde apunta o, si no, hacia donde camina.
func _gira(q: Vector2, al: Vector2, dt: float) -> void:
	if al != Vector2.ZERO: mira = mira.slerp(al, minf(1.0, dt * 16.0)) if mira.dot(al) > -0.95 else al
	elif q.length() > 0.1: mira = Vector2.from_angle(rotate_toward(mira.angle(), q.angle(), dt * 11.0))

## quiere: hacia dónde camina (0 a 1 de largo, en el suelo). al: hacia dónde apunta, o cero.
func mueve(quiere: Vector2, corre: bool, al: Vector2, dt: float) -> void:
	t += dt; _espera -= dt; _intocable -= dt
	quema = maxf(0.0, quema - dt); if quema > 0.0 and randf() < 0.5: j.chispas.salta(position + Vector3(randf_range(-0.2, 0.2), randf_range(0.6, 1.5), 0), 1, Color("8affa8"), 0.8, Vector3.UP, 0.6, 1.4, -0.5)
	var vel := 0.0; var q := quiere; apunta = al != Vector2.ZERO and estado == "libre" and armado()
	match estado:
		"libre":
			vel = IsoVAjustes.EN_BRAZOS if lleva else IsoVAjustes.APUNTANDO if apunta else IsoVAjustes.AGACHADO if agachado else IsoVAjustes.CORRE if corre else IsoVAjustes.CAMINA
			_gira(q, al if apunta else Vector2.ZERO, dt)
		"hace": if t > _cuanto: estado = "libre"; var l := _luego; _luego = Callable(); if l.is_valid(): l.call()
		"golpe":
			vel = 0.35; if t > (0.25 if armado() else 0.19) and not _hecho:
				_hecho = true; var f := IsoVAjustes.CULATAZO if armado() else IsoVAjustes.PUNIO; _alcanza(IsoVAjustes.CULATAZO_LEJOS, func(z: IsoVPoseido, d: Vector2) -> void: z.pega(f, d, randf() < (0.3 if armado() else 0.12))); j.ruido(pos, 5.0, 0.3)
				if j.historia.ente and j.historia.ente.de_cerca(pos + mira * 0.4, IsoVAjustes.CULATAZO_LEJOS): j.son.toca("golpe", 0.8)
			if t > (0.62 if armado() else 0.5): estado = "libre"
		"empuja":
			vel = 0.3; if t > 0.2 and not _hecho: _hecho = true; _alcanza(IsoVAjustes.EMPUJON_LEJOS, func(z: IsoVPoseido, d: Vector2) -> void: if z.parado(): z.suelta(d); j.son.toca("golpe", 0.5))
			if t > 0.56: estado = "libre"
		"recarga": vel = IsoVAjustes.AGACHADO if agachado else IsoVAjustes.CAMINA; _gira(q, al, dt); if t > IsoVAjustes.RECARGA: _carga(); j.son.toca("amartilla", 0.7); estado = "libre"
		"dolor": if t > 0.42: estado = "libre"
		"colgado":
			zafa = maxf(0.0, zafa - dt * 0.22); v = Vector2.ZERO; if _ente: mira = (_ente.pos - pos).normalized()
			position = Vector3(pos.x, j.mundo.piso(pos.x, pos.y) + en_el_aire, pos.y); encara(mira); arma.visible = false; mochila.visible = j.tiene.mochila; return
		"agarrado":
			zafa = maxf(0.0, zafa - dt * 0.22); _muerde -= dt; mira = (_agarra.pos - pos).normalized()
			if _muerde <= 0.0: _muerde = IsoVAjustes.AGARRE_MUERDE; j.son.toca("muerde", 0.8); _hiere(1)
	abre = move_toward(abre, IsoVAjustes.ABRE * (1.45 if quiere.length() > 0.1 else 1.0), dt * (IsoVAjustes.ABRE_MAL - IsoVAjustes.ABRE) / IsoVAjustes.AFINA) if apunta else IsoVAjustes.ABRE_MAL
	var agua: bool = j.mundo.en_el_agua(pos.x, pos.y); if agua: vel *= IsoVAjustes.EN_EL_AGUA
	elif j.mundo.en_la_zanja(pos.x, pos.y) and not agachado: vel *= 0.7
	v = v.move_toward(q.limit_length(1.0) * vel, dt * 16.0); var antes := pos; pos = j.historia.limita(antes, j.mundo.saca(pos + v * dt, 0.3)); var va_ := antes.distance_to(pos) / maxf(dt, 0.0001)
	if estado == "hace" and ahora == "ahorca": pos = antes
	else: for z: IsoVPoseido in j.poseidos: if z.parado() and z != _agarra: var e := pos - z.pos; var l := e.length(); if l < 0.55 and l > 0.01: pos += e / l * (0.55 - l) * 0.5
	if estado == "libre":
		var m := "" if armado() else "_m"
		if t > 0.4 or not ahora in ["tira"]:
			if lleva: anima("espalda" if va_ < 0.15 else "espalda_camina", 1.0 if va_ < 0.15 else va_ / 1.1, 0.14)
			elif va_ < 0.15: anima("apunta" if apunta else "agachado" + m if agachado else "quieto" + m, 1.0, 0.14)
			elif apunta: anima("apunta", 1.0, 0.14)
			elif agachado: anima("agachado_camina" + m, va_ / 0.83, 0.14)
			elif va_ > 2.5: anima("corre" + m, va_ / 3.6, 0.12)
			else: anima("camina" + m, va_ / 1.38, 0.12)
	if estado == "recarga" or estado == "libre" and (ahora == "tira" or apunta and ahora == "apunta"): piernas().anda(v, va_, mira, agachado and estado == "recarga")
	elif capas: capas.suelta(estado == "libre" and va_ >= 0.15)
	_paso += va_ * dt
	if _paso > (1.15 if va_ > 2.5 else 0.68):
		_paso = 0.0
		if agua: j.son.toca("chapoteo", 0.5); j.chispas.salta(position + Vector3(0, 0.3, 0), 5, Color("8a9a98"), 1.7, Vector3.UP, 0.4, 1.3)
		else: j.son.toca("paso-corre" if va_ > 2.5 else "paso-camina", 0.2 if agachado else 0.5 if va_ > 2.5 else 0.38)
	if va_ > 0.2: j.ruido(pos, (IsoVAjustes.RUIDO_CHAPOTEO_AGACHADO if agachado else IsoVAjustes.RUIDO_CHAPOTEO) if agua and va_ < 2.5 else 1.2 if agachado else 9.0 if va_ > 2.5 else 3.6, dt)
	var y: float = j.mundo.piso(pos.x, pos.y) - (0.12 if agua else 0.0); position = Vector3(pos.x, lerpf(position.y, y, minf(1.0, dt * 14.0)), pos.y); encara(mira)
	arma.visible = armado() and estado != "hace"; mochila.visible = j.tiene.mochila

