class_name IsoEJosefa
extends IsoECuerpo
## Josefa: camina, corre, alumbra con la linterna y, cuando la encuentra, apunta con la pistola. Si la agarran, hay que zafarse.

const REPITEN := ["quieto0", "camina0", "corre0", "quieto", "camina", "corre", "alumbra", "alumbra_anda", "apunta", "apunta_adelante", "apunta_atras", "apunta_costado", "agarrada", "colgada", "muneca", "agachado", "agachado_camina"]
const PASOS := {"camina": "camina0", "corre": "corre0"} ## sin la linterna en la mano
var j: Node
var pos := Vector2.ZERO
var mira := Vector2.DOWN
var v := Vector2.ZERO
var vida := IsoEAjustes.VIDAS
var estado := "libre" ## libre, hace, golpe, empuja, recarga, dolor, agarrada, muerta
var t := 0.0
var apunta := false
var abre := IsoEAjustes.ABRE_MAL
var linterna := false
var bateria := 1.0
var pilas := 0
var pistola := false
var cargada := 0
var balas := 0
var botiquin := 0
var zafa := 0.0
var como := {} ## la ficha del agarre
var piso := 0.0 ## a qué altura está: en la bajada cambia
var barreta := false
var agachado := false ## con el nombre que usan las clases de iso_sigilo/. Agachada, tapa la linterna con la mano
# el .38 de don Rubén
var revolver := false
var con_revolver := false
var tambor := 0
var balas38 := 0
var _m_revolver: MeshInstance3D
func quedan() -> int: return tambor if con_revolver else cargada
func sueltas() -> int: return balas38 if con_revolver else balas
func caben() -> int: return IsoEAjustes.TAMBOR if con_revolver else IsoEAjustes.BALAS
func _pone_balas(n: int) -> void: ## las que entran, de las sueltas
	if con_revolver: tambor += n; balas38 -= n
	else: cargada += n; balas -= n
func cambia_arma() -> void: if revolver and estado == "libre": con_revolver = not con_revolver; _iba = 0.0; j.son.toca("revolver-equipa" if con_revolver else "amartilla", 0.7)
var _lado := 0.0
var _agarra: Node3D
var _espera := 0.0
var _intocable := 0.0
var _paso := 0.0
var _hecho := false
var _muerde := 0.0
var _cuanto := 0.0
var _iba := 0.0 ## por dónde iba la recarga, si la cortaron: sigue desde ahí
var _luego := Callable()
var _m_pistola: MeshInstance3D
var _m_linterna: MeshInstance3D
var _m_barreta: MeshInstance3D

func arma_() -> void:
	carga("josefa", REPITEN)
	for m in mallas:
		m.set_instance_shader_parameter("propio", 1.0)
		if m.name == "pistola": _m_pistola = m
		elif m.name == "linterna": _m_linterna = m
		elif m.name == "barreta": _m_barreta = m
		elif m.name == "revolver": _m_revolver = m
	anima("quieto0")
func alcanzable() -> bool: return not estado in ["muerta", "agarrada"] and _intocable <= 0.0 and not j.historia.quieta()
func _pone(e: String, a := "", vel := 1.0) -> void: estado = e; t = 0.0; _hecho = false; if a: anima(a, vel, 0.06, true)
## Agarra o toca algo: la mano va y vuelve.
func toma(luego := Callable()) -> void: if estado == "libre": _pone("hace", "toma" if linterna else "toma0"); _cuanto = 0.6; _luego = luego; v = Vector2.ZERO
func susto() -> void: if estado == "libre": _pone("hace", "susto"); _cuanto = 0.45; v = Vector2.ZERO

func dispara() -> void:
	if estado != "libre" or _espera > 0.0 or not pistola: return
	if quedan() <= 0:
		if sueltas() > 0: recarga()
		else: _espera = 0.4; j.son.toca("vacia", 0.8)
		return
	if con_revolver: tambor -= 1
	else: cargada -= 1
	_espera = IsoEAjustes.REVOLVER_ESPERA if con_revolver else IsoEAjustes.ENTRE_TIROS; t = 0.0; anima("tira", 1.0, 0.02, true); j.son.toca("revolver" if con_revolver else "pistola", 0.9); j.ruido(pos, 30.0); j.sacude(1.8); j.despues(0.35, func() -> void: if not con_revolver: j.son.toca("casquillo", 0.35))
	var va := mira.rotated(deg_to_rad(randf_range(-abre, abre))); var boca := Vector3(pos.x, piso + 1.2, pos.y) + Vector3(mira.x, 0, mira.y) * 0.75; j.fogonazo(boca)
	j.chispas.salta(boca, 7, Color("ffe0a0"), 6.0, Vector3(mira.x, 0.05, mira.y), 0.07, 1.3, 0.0); j.chispas.salta(boca - Vector3(mira.x, 0, mira.y) * 0.3, 1, Color(0.85, 0.66, 0.31, 0.1), 2.0, Vector3(-mira.y, 0.9, mira.x), 1.4, 1.1)
	var hasta: float = IsoEAjustes.ALCANCE * j.mundo.corta(pos, pos + va * IsoEAjustes.ALCANCE, 1.15); var R: Node3D = null
	for z in j.enemigos:
		if not z.tirable(): continue
		if z is IsoECarne:
			var cr: float = z.cruza(pos, va, hasta)
			if cr > 0.0 and (cr < hasta or R == null): hasta = cr; R = z
			continue
		var d: Vector2 = z.pos - pos; var k := d.dot(va); if k > 0.0 and k < hasta + 0.35 and absf(d.cross(va)) < (0.55 if z.arriba() else 0.5 if z is IsoERamirez else 0.36): hasta = k; R = z
	if R: _le_da(R, (IsoEAjustes.TIRO_FIRME if abre < IsoEAjustes.ABRE * 1.15 and not R is IsoERamirez and not R is IsoECarne else IsoEAjustes.DANIO) * (IsoEAjustes.REVOLVER_DANIO if con_revolver else 1.0), va, true, false); j.traza(boca, R.blanco() if R is IsoECarne else R.position + Vector3(0, 0.3, 0) if R is IsoECuadrupedo else Vector3(R.pos.x, 2.3 if R.arriba() else 0.8 if R is IsoERamirez else 1.25, R.pos.y)); abre = minf(IsoEAjustes.ABRE_MAL, abre + 1.6); return
	var fin := boca + Vector3(va.x, 0, va.y) * maxf(0.1, hasta - 0.75); j.traza(boca, fin); j.chispas.salta(fin, 5, Color("c8b898", 0.02), 1.6, Vector3(-va.x, 0.5, -va.y), 0.7, 1.2); abre = minf(IsoEAjustes.ABRE_MAL, abre + 1.6)
	if quedan() == 0 and sueltas() > 0: j.despues(0.5, func() -> void: if estado == "libre" and quedan() == 0: recarga())
func recarga() -> void: if estado == "libre" and pistola and sueltas() > 0 and quedan() < caben(): _pone("recarga", "recarga", dura("recarga") / IsoEAjustes.RECARGA); t = _iba; ap.seek(t * dura("recarga") / IsoEAjustes.RECARGA, true); j.son.toca("amartilla", 0.5)
func cambia_pila() -> void:
	if not linterna or pilas <= 0 or bateria > 0.85: return
	pilas -= 1; bateria = 1.0; j.son.toca("clic", 0.8); j.hud.ayuda("PILAS NUEVAS", 2.0)
func cura() -> void: if botiquin > 0 and vida < IsoEAjustes.VIDAS and vida > 0: botiquin -= 1; vida = mini(IsoEAjustes.VIDAS, vida + 3); j.son.toca("agarra", 0.7)
func golpea() -> void: if estado == "libre": _al_cercano(true); _pone("golpe", "barretazo" if barreta else "golpe"); j.son.toca("aire", 0.5)
func empuja() -> void: if estado == "libre": _al_cercano(); _pone("empuja", "empuja"); j.son.toca("aire", 0.4)
## El más cercano de los que tiene a mano. donde: adelante, o en cualquier lado. caido: también los que están tirados.
func _cual(r: float, adelante: bool, caido := false) -> Node3D:
	var m: Node3D = null
	for z in j.enemigos:
		if z == _agarra or not (z.en_el_piso() or caido and z.pegable()): continue
		var d: Vector2 = (z.cerca_de(pos) if z is IsoECarne else z.pos) - pos; var l := d.length(); if l < r and (not adelante or l < 0.6 or absf(angle_difference(mira.angle(), d.angle())) < 1.0): r = l; m = z
	return m
func _al_cercano(caido := false) -> void: var z := _cual(2.2, false, caido); if z: mira = ((z.cerca_de(pos) if z is IsoECarne else z.pos) - pos).normalized()

## Los de iso_sigilo/ reciben primero si el golpe es fuerte y después si es una bala; los otros, al revés.
func _le_da(z: Node3D, danio: float, d: Vector2, bala: bool, fuerte: bool) -> void:
	if z is IsoEPoseido: z.pega(danio, d, fuerte or bala and danio > 1.5, bala)
	else: z.pega(danio, d, bala, fuerte)
## z: el que le llegó. Los poseídos a veces, en vez de pegar, agarran.
func manotazo(z: Node3D = null) -> void:
	if z is IsoEPoseido and randf() < z.ficha.agarra: z.agarra(); return
	_hiere(1);
	if estado != "muerta": _pone("dolor", "golpeada"); _intocable = 1.4
func lo_soltaron(z: Node3D) -> void: if z == _agarra: _agarra = null; estado = "libre"; _intocable = 0.6

# ---------- el sigilo ----------
## Como Tomero: queda agachada hasta que se lo pidan de nuevo. Al apuntar, golpear o zafarse se para un momento y después vuelve sola.
func agacha() -> void: if agachado or linterna and j.se_puede_agachar(): agachado = not agachado
## Si tapa la linterna con la mano. Para apuntar la destapa.
func tapa() -> bool: return agachado and not apunta or ahorcando()
## Por atrás, al que no la vio. La del 5 B también, mientras come.
func de_espaldas() -> IsoSPoseido:
	if estado != "libre": return null
	var m := IsoSTomero.a_mano(j.poseidos, pos, mira); if m: return m
	for z: IsoEPoseido in j.poseidos: if z.dormida() and z.tipo == "esposa": var d := pos - z.pos; if d.length() < IsoSAjustes.POR_ATRAS and absf(angle_difference(z.mira.angle(), d.angle())) > 1.5 and absf(angle_difference(mira.angle(), (-d).angle())) < 2.3: return z
	return null
func ahorca() -> void:
	var z := de_espaldas(); if z == null: return
	mira = z.mira; pos = j.mundo.saca(z.pos - z.mira * 0.36, 0.2); _pone("hace", "ahorca"); _cuanto = IsoSAjustes.AHORCA; _luego = Callable(); v = Vector2.ZERO; z.lo_agarran(); j.ruido(pos, IsoSAjustes.RUIDO_AHORCA)
func ahorcando() -> bool: return estado == "hace" and ahora == "ahorca"
func la_agarra(R: Node3D, cual: String) -> void: _agarra = R; como = IsoEAjustes.AGARRES[cual]; zafa = 0.0; _lado = 0.0; _muerde = como.muerde * 1.15; _pone("agarrada", como.ella); v = Vector2.ZERO; j.son.toca("agarra", 0.8); j.sacude(3.0)
func _hiere(n: int) -> void:
	vida -= n; j.duele(); j.son.toca("herida", 0.8); j.chispas.salta(position + Vector3(0, 1.2, 0), 9, Color("8a1818", 0.02), 1.8, Vector3.UP * 0.6, 6.0, 1.4)
	if vida <= 0: if _agarra: _agarra.suelta(); _agarra = null
	if vida <= 0: _pone("muerta", "muere"); j.perdio()
func forcejea(cuanto := 1.0) -> void:
	if estado != "agarrada": return
	zafa += cuanto / como.toques; j.sacude(0.8 if cuanto > 0.3 else 0.3)
	if zafa >= 1.0: var R := _agarra; _agarra = null; mira = (R.pos - pos).normalized() if R.pos.distance_to(pos) > 0.05 else mira; R.empujado(mira, true); _pone("empuja", "empuja"); _hecho = true; _intocable = 1.4; j.son.toca("golpe", 0.8)

## Se da vuelta hacia donde apunta o, si no, hacia donde camina.
func _gira(q: Vector2, al: Vector2, dt: float) -> void:
	if al != Vector2.ZERO: mira = mira.slerp(al, minf(1.0, dt * 13.0)) if mira.dot(al) > -0.95 else al.rotated(0.4)
	elif q.length() > 0.1: mira = Vector2.from_angle(rotate_toward(mira.angle(), q.angle(), dt * 9.0))

## quiere: hacia dónde camina, en el suelo. al: hacia dónde apunta o alumbra, o cero.
func mueve(quiere: Vector2, corre: bool, al: Vector2, dt: float) -> void:
	t += dt; _espera -= dt; _intocable -= dt; var vel := 0.0; var q := quiere; apunta = al != Vector2.ZERO and estado == "libre" and linterna; if not j.se_puede_agachar(): agachado = false
	match estado:
		"libre":
			vel = (IsoEAjustes.TROTA if corre and pistola else IsoEAjustes.APUNTANDO) if apunta else IsoEAjustes.AGACHADA if agachado else IsoEAjustes.CORRE if corre else IsoEAjustes.CAMINA
			_gira(q, al if apunta else Vector2.ZERO, dt)
		"hace": if t > _cuanto: estado = "libre"; var l := _luego; _luego = Callable(); if l.is_valid(): l.call()
		"golpe":
			vel = 0.3; if t > (0.3 if barreta else 0.22) and not _hecho: _hecho = true; var z := _cual(IsoEAjustes.BARRETA_LEJOS if barreta else 1.6, true, true); if z: _le_da(z, IsoEAjustes.BARRETAZO if barreta else IsoEAjustes.CULATAZO, mira, false, barreta); if barreta: j.sacude(1.5)
			if t > (0.7 if barreta else 0.55): estado = "libre"
		"empuja":
			vel = 0.3; if t > 0.18 and not _hecho: _hecho = true; var z := _cual(IsoEAjustes.EMPUJON_LEJOS, true); if z: z.empujado(mira); j.son.toca("golpe", 0.6)
			if t > 0.52: estado = "libre"
		"recarga": vel = IsoEAjustes.AGACHADA if agachado else IsoEAjustes.CAMINA; _gira(q, al, dt); _iba = minf(t, IsoEAjustes.RECARGA * 0.7); if t > IsoEAjustes.RECARGA: _iba = 0.0; _pone_balas(mini(caben() - quedan(), sueltas())); j.son.toca("amartilla", 0.7); estado = "libre"
		"dolor": if t > 0.4: estado = "libre"
		"agarrada":
			zafa = maxf(0.0, zafa - dt * como.cede); _muerde -= dt; if como.pide != "lados" and _agarra.pos.distance_to(pos) > 0.05: mira = (_agarra.pos - pos).normalized()
			var x: float = j.controles.mueve.x; if absf(x) > 0.4 and signf(x) != _lado: _lado = signf(x); forcejea(1.0 if como.pide == "lados" else 0.0 if como.pide == "tiron" else 0.6)
			if como.pide == "tiron" and estado == "agarrada" and j.al_suelo(j.controles.mueve).dot(mira) < -0.45: forcejea(dt * 3.6)
			if estado == "agarrada" and _muerde <= 0.0: _muerde = como.muerde; j.son.toca("muerde", 0.8); _hiere(1)
	abre = move_toward(abre, IsoEAjustes.ABRE * (3.2 if v.length() > DosCapas.CORRE else 2.2 if quiere.length() > 0.1 else 1.0), dt * IsoEAjustes.ABRE_MAL / IsoEAjustes.AFINA) if apunta else IsoEAjustes.ABRE_MAL
	v = v.move_toward(q.limit_length(1.0) * vel, dt * 14.0); var antes := pos; if estado != "muerta": pos = j.mundo.saca(pos + v * dt, 0.24)
	if ahorcando(): pos = antes
	var va_ := antes.distance_to(pos) / maxf(dt, 0.0001)
	if not ahorcando(): for z in j.enemigos: if z.en_el_piso() and z.vivo() and z != _agarra: var e: Vector2 = pos - z.pos; var l := e.length(); if l < 0.62 and l > 0.01: pos = j.mundo.saca(pos + e / l * (0.62 - l) * 0.5, 0.24)
	if estado == "libre" and (t > 0.28 or ahora != "tira"):
		var c := "" if linterna else "0"
		if agachado and not apunta: anima("agachado_camina" if va_ > 0.12 else "agachado", maxf(0.5, va_ / 0.85) if va_ > 0.12 else 1.0, 0.18)
		elif va_ < 0.12: anima(("apunta" if pistola else "alumbra") if apunta else "quieto" + c, 1.0, 0.14)
		elif apunta and pistola: anima("apunta", 1.0, 0.14)
		elif apunta: anima("alumbra_anda", va_ / 0.8, 0.14)
		elif va_ > 2.3: anima("corre" + c, va_ / 3.5, 0.12)
		else: anima("camina" + c, va_ / 1.4, 0.12)
	if estado == "recarga" or estado == "libre" and (ahora == "tira" or apunta and ahora == "apunta"): piernas().anda(v, va_, mira, agachado and estado == "recarga", {} if linterna else PASOS)
	elif capas: capas.suelta(estado == "libre" and va_ >= 0.15)
	_paso += va_ * dt; if _paso > (1.05 if va_ > DosCapas.CORRE else 0.64): _paso = 0.0; j.pisa(pos, va_ > 2.3, 0.45 if agachado else 1.0); var agua: bool = j.mundo.moja(pos); j.ruido(pos, (IsoEAjustes.AGUA_RUIDO if agua else IsoEAjustes.RUIDO_CORRE) if va_ > 2.3 else (IsoEAjustes.AGUA_AGACHADA if agua else IsoEAjustes.RUIDO_AGACHADA) if agachado else IsoEAjustes.AGUA_CAMINA if agua else IsoEAjustes.RUIDO_CAMINA)
	if linterna and j.historia.oscuro and j.titulo <= 0.0 and not j.historia.quieta(): bateria = maxf(0.0, bateria - dt / IsoEAjustes.BATERIA)
	position = Vector3(pos.x, piso, pos.y); encara(mira); _m_barreta.visible = barreta and ahora == "barretazo"; _m_pistola.visible = pistola and not _m_barreta.visible and not con_revolver; _m_revolver.visible = con_revolver and not _m_barreta.visible; _m_linterna.visible = linterna; if ahorcando(): _m_linterna.visible = false; _m_pistola.visible = false; _m_revolver.visible = false # las dos manos ocupadas
## Cuánto alumbra: con poca pila baja y titila.
var _parpadeo := 1.0
var _destapada := 1.0
func fuerza(dt: float) -> float:
	if not linterna: return 0.0
	if bateria < IsoEAjustes.TITILA and randf() < dt * 3.0 or randf() < dt * j.nervios * 4.0: _parpadeo = randf_range(0.1, 0.5)
	_parpadeo = move_toward(_parpadeo, 1.0, dt * 7.0); _destapada = move_toward(_destapada, IsoEAjustes.TAPA if tapa() else 1.0, dt * 3.0); return _destapada * lerpf(IsoEAjustes.LUZ_MIN, 1.0, smoothstep(0.0, 0.35, bateria)) * _parpadeo * (0.25 if estado == "muerta" else 1.0)
