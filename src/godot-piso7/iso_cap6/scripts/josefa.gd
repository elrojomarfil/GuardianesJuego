class_name Iso6Josefa
extends Iso6Cuerpo
## Josefa: camina, corre, apunta con la pistola o el .38, y de cerca usa la barreta o empuja. Si la agarran, hay que zafarse.

const REPITEN := ["quieto0", "camina0", "corre0", "apunta", "apunta_adelante", "apunta_atras", "apunta_costado", "agarrada", "banco", "sostiene", "agachado", "agachado_camina"]

const PASOS := {"camina": "camina0", "corre": "corre0"} ## sin la linterna en la mano
var j: Node
var pos := Vector2.ZERO
var mira := Vector2.RIGHT
var v := Vector2.ZERO
var vida := Iso6Ajustes.VIDAS
var estado := "libre" ## libre, hace, golpe, empuja, recarga, dolor, agarrado, muerto
var t := 0.0
var apunta := false
var agachado := false ## con el nombre que usan las clases de iso_sigilo/
var abre := Iso6Ajustes.ABRE_MAL
var pistola := true
var con_revolver := false
var cargada := Iso6Ajustes.BALAS
var balas := Iso6Ajustes.SUELTAS
var tambor := Iso6Ajustes.TAMBOR
var balas38 := Iso6Ajustes.SUELTAS38
var botiquin := 0
var zafa := 0.0
var minimo := 0 ## con cuántos corazones se queda, pase lo que pase
var _agarra: Iso6Poseido
var _espera := 0.0
var _intocable := 0.0
var _paso := 0.0
var _hecho := false
var _muerde := 0.0
var _iba := 0.0 ## por dónde iba la recarga, si la cortaron: sigue desde ahí
var _luego := Callable()
var _cuanto := 0.0
var _empuje := Vector2.ZERO
var _m := {} ## sus armas, por nombre

func arma_() -> void:
	carga("josefa", REPITEN); for m in mallas: m.set_instance_shader_parameter("propio", 1.0); _m[String(m.name)] = m
	_m.linterna.visible = false

## Hace algo con las manos un rato y después sigue.
func hacer(a: String, cuanto: float, luego := Callable()) -> void: _pone("hace", a); _cuanto = cuanto; _luego = luego; v = Vector2.ZERO
func alcanzable() -> bool: return not j.historia.quieta() and not estado in ["muerto", "agarrado"] and _intocable <= 0.0
func _pone(e: String, a := "", vel := 1.0) -> void: estado = e; t = 0.0; _hecho = false; if a: anima(a, vel, 0.06, true)
func alcance() -> float: return Iso6Ajustes.ALCANCE
func _bien() -> float: return Iso6Ajustes.ABRE
func quedan() -> int: return tambor if con_revolver else cargada
func sueltas() -> int: return balas38 if con_revolver else balas
func caben() -> int: return Iso6Ajustes.TAMBOR if con_revolver else Iso6Ajustes.BALAS
func _pone_balas(n: int) -> void: ## las que entran, de las sueltas
	if con_revolver: tambor += n; balas38 -= n
	else: cargada += n; balas -= n
## De la pistola al .38 y al revés. Si ya dio la pistola, no hay qué cambiar.
func cambia() -> void: if pistola and not estado in ["muerto", "agarrado"]: con_revolver = not con_revolver; _iba = 0.0; _espera = maxf(_espera, 0.3); abre = Iso6Ajustes.ABRE_MAL; j.son.toca("revolver-equipa" if con_revolver else "amartilla", 0.6); if estado == "recarga": estado = "libre"
## Le da la pistola a fray Agustín, con lo que tenga.
func da_pistola() -> void: pistola = false; con_revolver = true; _iba = 0.0
func cura() -> void: if botiquin > 0 and vida < Iso6Ajustes.VIDAS and vida > 0: botiquin -= 1; vida = mini(Iso6Ajustes.VIDAS, vida + Iso6Ajustes.BOTIQUIN); j.son.toca("agarra", 0.7)
func recarga() -> void: if estado == "libre" and sueltas() > 0 and quedan() < caben(): _pone("recarga", "recarga", dura("recarga") / Iso6Ajustes.RECARGA); t = _iba; ap.seek(t * dura("recarga") / Iso6Ajustes.RECARGA, true); j.son.toca("amartilla", 0.5)

func dispara() -> void:
	if estado != "libre" or _espera > 0.0: return
	if quedan() <= 0:
		if sueltas() > 0: recarga()
		else: _espera = 0.4; j.son.toca("vacia", 0.7); if pistola and (cargada + balas if con_revolver else tambor + balas38) > 0: cambia()
		return
	if con_revolver: tambor -= 1
	else: cargada -= 1
	_espera = Iso6Ajustes.REVOLVER_ESPERA if con_revolver else Iso6Ajustes.ENTRE_TIROS; t = 0.0; anima("tira", 1.0, 0.02, true); j.son.toca("revolver" if con_revolver else "pistola", 0.9); j.ruido(pos, Iso6Ajustes.RUIDO_TIRO, 0.9); j.sacude(1.8)
	var va := mira.rotated(deg_to_rad(randf_range(-abre, abre))); var boca := Vector3(pos.x, position.y + 1.2, pos.y) + Vector3(mira.x, 0, mira.y) * 0.75; j.fogonazo(boca)
	j.chispas.salta(boca, 7, Color("ffe0a0"), 6.0, Vector3(mira.x, 0.05, mira.y), 0.07, 1.3, 0.0); if not con_revolver: j.chispas.salta(boca - Vector3(mira.x, 0, mira.y) * 0.3, 1, Color("d8a850"), 2.0, Vector3(-mira.y, 0.9, mira.x), 1.4, 1.1)
	var hasta: float = Iso6Ajustes.ALCANCE * j.mundo.corta(pos, pos + va * Iso6Ajustes.ALCANCE, 1.2); var le: Iso6Poseido = null
	for z: Iso6Poseido in j.poseidos: if z.vivo() and not z.caido(): var d := z.pos - pos; var k := d.dot(va); if k > 0.05 and k < hasta + 0.3 and absf(d.cross(va)) < 0.04 + z.ancho: hasta = k; le = z
	j.traza(boca, boca + Vector3(va.x, 0, va.y) * maxf(0.1, hasta - 0.75)); var firme := abre < Iso6Ajustes.ABRE * 1.15
	if le: le.pega(Iso6Ajustes.DANIO * (Iso6Ajustes.TIRO_FIRME if firme else 1.0) * (Iso6Ajustes.REVOLVER_DANIO if con_revolver else 1.0), va, con_revolver and firme, true)
	abre = minf(Iso6Ajustes.ABRE_MAL, abre + 1.6); if quedan() == 0 and sueltas() > 0: j.despues(0.5, func() -> void: if estado == "libre" and quedan() == 0: recarga())

func golpea() -> void: if estado == "libre": _apunta_al_cercano(2.2); _pone("golpe", "barretazo"); j.son.toca("aire", 0.5)
func empuja() -> void: if estado == "libre": _apunta_al_cercano(1.9); _pone("empuja", "empuja"); j.son.toca("aire", 0.4)
func _apunta_al_cercano(r: float) -> void:
	var m := r; for z: Iso6Poseido in j.poseidos: if z.vivo() and z.pos.distance_to(pos) < m and not z.caido(): m = z.pos.distance_to(pos); mira = (z.pos - pos).normalized()
func _alcanza(r: float, que: Callable) -> void:
	for z: Iso6Poseido in j.poseidos.duplicate(): var d := z.pos - pos; if z.vivo() and d.length() < r and (d.length() < 0.5 or absf(angle_difference(mira.angle(), d.angle())) < 0.95): que.call(z, d.normalized())

func manotazo(z: Iso6Poseido) -> void:
	if estado == "hace": _luego = Callable()
	if randf() < Iso6Ajustes.AGARRE and _agarra == null: lo_agarra(z); return
	_hiere(1); if estado != "muerto": _pone("dolor", "golpeada"); _intocable = 1.7
func lo_agarra(z: Iso6Poseido) -> void: _agarra = z; zafa = 0.35; _muerde = Iso6Ajustes.AGARRE_MUERDE; z.agarra(); _pone("agarrado", "agarrada"); mira = (z.pos - pos).normalized()
func _hiere(n: int) -> void:
	vida = maxi(minimo, vida - n); j.duele(); j.son.toca("herida", 0.8); j.chispas.salta(position + Vector3(0, 1.2, 0), 7, Color("8a1818"), 1.8, Vector3.UP * 0.6, 6.0, 1.5)
	if vida <= 0: if _agarra: _agarra._sigue(); _agarra = null
	if vida <= 0: _pone("muerto", "muere"); j.perdio()
func forcejea() -> void:
	if estado != "agarrado": return
	zafa += 1.0 / Iso6Ajustes.AGARRE_SUELTA; j.sacude(0.8)
	if zafa >= 1.0:
		var z := _agarra; _agarra = null; z.suelta((z.pos - pos).normalized()); _pone("empuja", "empuja"); _hecho = true; _intocable = 1.5; j.son.toca("golpe", 0.8)
		for o: Iso6Poseido in j.poseidos: if o != z and o.parado() and not o.manso() and o.pos.distance_to(pos) < 1.5: o.suelta((o.pos - pos).normalized()) # al soltarse abre lugar
## La sueltan porque empieza una escena.
func suelto() -> void:
	if _agarra: _agarra.suelta((_agarra.pos - pos).normalized()); _agarra = null
	_luego = Callable(); if estado != "muerto": _pone("libre")
func lo_soltaron(z: Iso6Poseido) -> void: if z == _agarra: _agarra = null; _pone("libre"); _intocable = 0.6

# ---------- el sigilo ----------
## Como Tomero: queda agachada hasta que se lo pidan de nuevo. Al apuntar, golpear o zafarse se para un momento y después vuelve sola.
func agacha() -> void: if agachado or j.se_puede_agachar(): agachado = not agachado
func de_espaldas() -> IsoSPoseido: return IsoSTomero.a_mano(j.poseidos, pos, mira) if estado == "libre" else null
func ahorca() -> void:
	var z := de_espaldas(); if z == null: return
	mira = z.mira; pos = j.mundo.saca(z.pos - z.mira * 0.36, 0.2); hacer("ahorca", IsoSAjustes.AHORCA); z.lo_agarran(); j.ruido(pos, IsoSAjustes.RUIDO_AHORCA, 0.4)
func ahorcando() -> bool: return estado == "hace" and ahora == "ahorca"

## Se da vuelta hacia donde apunta o, si no, hacia donde camina.
func _gira(q: Vector2, al: Vector2, dt: float) -> void:
	if al != Vector2.ZERO: mira = mira.slerp(al, minf(1.0, dt * 14.0)) if mira.dot(al) > -0.95 else al
	elif q.length() > 0.1: mira = Vector2.from_angle(rotate_toward(mira.angle(), q.angle(), dt * 11.0))

## quiere: hacia dónde camina (0 a 1 de largo, en el suelo). al: hacia dónde apunta, o cero.
func mueve(quiere: Vector2, corre: bool, al: Vector2, dt: float) -> void:
	t += dt; _espera -= dt; _intocable -= dt
	var vel := 0.0; var q := quiere; apunta = al != Vector2.ZERO and estado == "libre"; if not j.se_puede_agachar(): agachado = false
	match estado:
		"libre":
			vel = (Iso6Ajustes.TROTA if corre else Iso6Ajustes.APUNTANDO) if apunta else Iso6Ajustes.AGACHADA if agachado else Iso6Ajustes.CORRE if corre else Iso6Ajustes.CAMINA
			_gira(q, al if apunta else Vector2.ZERO, dt)
		"hace": if t > _cuanto: estado = "libre"; var l := _luego; _luego = Callable(); if l.is_valid(): l.call()
		"golpe":
			vel = 0.35; if t > 0.3 and not _hecho: _hecho = true; _alcanza(Iso6Ajustes.BARRETA_LEJOS, func(z: Iso6Poseido, d: Vector2) -> void: z.pega(Iso6Ajustes.BARRETAZO, d, true)); j.ruido(pos, 5.0, 0.3)
			if t > 0.7: estado = "libre"
		"empuja":
			vel = 0.3; if t > 0.18 and not _hecho: _hecho = true; _alcanza(Iso6Ajustes.EMPUJON_LEJOS, func(z: Iso6Poseido, d: Vector2) -> void: if z.parado() and not z.manso(): z.suelta(d); j.son.toca("golpe", 0.5))
			if t > 0.54: estado = "libre"
		"recarga": vel = Iso6Ajustes.AGACHADA if agachado else Iso6Ajustes.CAMINA; _gira(q, al, dt); _iba = minf(t, Iso6Ajustes.RECARGA * 0.7); if t > Iso6Ajustes.RECARGA: _iba = 0.0; _pone_balas(mini(caben() - quedan(), sueltas())); j.son.toca("amartilla", 0.7); estado = "libre"
		"dolor": if t > 0.42: estado = "libre"
		"agarrado":
			zafa = maxf(0.0, zafa - dt * 0.22); _muerde -= dt; mira = (_agarra.pos - pos).normalized()
			if _muerde <= 0.0: _muerde = Iso6Ajustes.AGARRE_MUERDE; j.son.toca("muerde", 0.8); _hiere(1)
	abre = move_toward(abre, Iso6Ajustes.ABRE * (3.2 if v.length() > DosCapas.CORRE else 2.2 if quiere.length() > 0.1 else 1.0), dt * Iso6Ajustes.ABRE_MAL / Iso6Ajustes.AFINA) if apunta else Iso6Ajustes.ABRE_MAL
	v = v.move_toward(q.limit_length(1.0) * vel, dt * 16.0); var antes := pos; if not estado in ["muerto", "hace"]: pos = j.mundo.saca(pos + (v + _empuje) * dt, 0.3)
	_empuje = _empuje.move_toward(Vector2.ZERO, dt * 16.0); var va_ := antes.distance_to(pos) / maxf(dt, 0.0001)
	if estado != "hace": for z: Iso6Poseido in j.poseidos: if z.parado() and z != _agarra: var e := pos - z.pos; var l := e.length(); var m := 0.23 + z.ancho; if l < m and l > 0.01: pos += e / l * (m - l) * 0.5
	if estado == "libre" and (t > 0.3 or ahora != "tira"):
		if agachado and not apunta: anima("agachado_camina" if va_ > 0.12 else "agachado", maxf(0.5, va_ / 0.85) if va_ > 0.12 else 1.0, 0.18)
		elif va_ < 0.15: anima("apunta" if apunta else "quieto0", 1.0, 0.14)
		elif apunta: anima("apunta", 1.0, 0.14)
		elif va_ > 2.5: anima("corre0", va_ / 3.5, 0.12)
		else: anima("camina0", va_ / 1.4, 0.12)
	if estado == "recarga" or estado == "libre" and (ahora == "tira" or apunta and ahora == "apunta"): piernas().anda(v, va_, mira, agachado and estado == "recarga", PASOS)
	elif capas: capas.suelta(estado == "libre" and va_ >= 0.15)
	_paso += va_ * dt; if _paso > (1.05 if va_ > DosCapas.CORRE else 0.64): _paso = 0.0; j.son.toca("paso-corre" if va_ > 2.5 else "paso-camina", (0.5 if va_ > 2.5 else 0.38) * (0.45 if agachado else 1.0))
	if va_ > 0.2: j.ruido(pos, (Iso6Ajustes.RUIDO_CORRE if va_ > 2.5 else Iso6Ajustes.RUIDO_AGACHADA if agachado else Iso6Ajustes.RUIDO_CAMINA) * (1.0 - Iso6Ajustes.LLUVIA_TAPA * j.historia.llueve()), dt) # la lluvia tapa los pasos
	var y: float = j.mundo.piso(pos.x, pos.y); position = Vector3(pos.x, lerpf(position.y, y, minf(1.0, dt * 14.0)), pos.y); encara(mira)
	var libres := estado == "hace"; _m.barreta.visible = ahora == "barretazo"; _m.pistola.visible = not libres and pistola and not con_revolver and ahora != "barretazo"; _m.revolver.visible = not libres and con_revolver and ahora != "barretazo"
