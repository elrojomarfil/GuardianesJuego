class_name IsoSPoseido
extends Iso5Poseido
## Un poseído con cuerpo: tiene peso, renguea a su modo, gira primero la cabeza y después lo demás, se lleva cosas por delante y, cuando cae, cae como caiga.
## Está en lo suyo (tarea) hasta que oye o ve algo. Si oye, se queda atento, mira para ese lado y algunos van; si ve a alguien, se sacude, se queja y lo sigue; si lo pierde, lo busca donde lo vio por última vez y vuelve a lo suyo.
## Con una horda (grupo "horda") no hay a quién esconderse: no lo pierden. También rodean al perro (acosa) y se van detrás de las campanas (escucha, se_va).
## Suma a los estados del Cap. 5: atento (oyó y todavía no se mueve), alerta (lo acaba de ver), traspie, atrapado (lo tienen del cuello), trapo (se cayó y se va a levantar).

const SUELTOS := ["quieto", "camina", "vaga", "renguea", "sigue", "apura", "pisotea", "mira", "come", "golpea"]
static var _datos: Dictionary

var tarea := "nada" ## nada, vaga, come, mira (algo), golpea (algo)
var casa := Vector2.ZERO ## adonde vuelve
var cosa := Vector2.ZERO ## lo que mira, come o golpea
var ronda: Array[Vector2] = [] ## por dónde vaga
var trapo: IsoSTrapo
var fantasma := false ## para mirarlos: no ve ni oye
var _medidas: Dictionary
var _gira_v := 0.0
var _ojos: Variant = null ## qué está mirando
var _ojea := 0.0
var _cab := Vector2.ZERO ## cuánto tiene girada la cabeza: al costado y para arriba
var _cab_v := Vector2.ZERO
var _inc := Vector2.ZERO ## cuánto se va el cuerpo: para adelante y para el costado
var _inc_v := Vector2.ZERO
var _cuelga := Vector2.ZERO ## lo mismo para los brazos, que llegan más tarde
var _cuelga_v := Vector2.ZERO
var _vel := Vector2.ZERO
var _antes_vel := Vector2.ZERO
var _antes_pos := Vector2.ZERO
var _rinv: Array[Transform3D] = []
var _hueso := {}
var _ritmo := 1.0
var _fase := 0.0
var _rengo := false
var _espera_ := 0.0 ## cuánto falta para que pase algo, según el estado
var _registra := 0
var _paso_r := 0
var _viene_de := {} ## los huesos de donde sale la mezcla, en el mundo
var _mezcla := 0.0
var _mezcla_en := 0.3
var _trabado := 0.0
var _pega_en := 0.0
var _piso_antes := 0.0
var _tropezo := 0.0
var _seguido := 0.0 ## cuánto hace que lo sigue
var _flanco := 0.0
var _anda_de := "" ## la animación de andar de este cuadro, y a cuánto
var _golpes := 0

func pone(juego: Node, cual: String, p: Vector2, g: String) -> void:
	if _datos.is_empty(): _datos = JSON.parse_string(FileAccess.get_file_as_string("res://iso_sigilo/datos/cuerpos.json"))
	j = juego; tipo = cual; ficha = ficha_de(cual); vida = ficha.vida; pos = p; casa = p; grupo = g; mira = Vector2.from_angle(randf() * TAU); _lado = [-1.0, 1.0].pick_random(); _antes_pos = p
	carpeta = de_donde(); _medidas = _datos.medidas[cual]; _ritmo = randf_range(0.86, 1.14); _fase = randf() * 9.0; _corre = cual != "gordo" and cual != "viejita" and randf() < IsoSAjustes.CORREN; _rengo = not _corre and randf() < IsoSAjustes.RENGOS; _flanco = randf_range(-0.8, 0.8); _ojea = randf() * 3.0
	carga(cual, ["quieto", "vaga", "renguea", "sigue", "apura", "pisotea", "mira", "come", "golpea"], Color.from_hsv(randf(), randf_range(0.0, 0.12), randf_range(0.9, 1.0)) * 1.08)
	for i in esq.get_bone_count(): _rinv.append(esq.get_bone_global_rest(i).affine_inverse()); _hueso[esq.get_bone_name(i)] = i
	position = Vector3(pos.x, j.mundo.piso(pos.x, pos.y), pos.y); _piso_antes = position.y; anima("quieto"); ap.seek(randf() * 2.0, true)

## Sus números, de dónde sale el modelo y hasta dónde ve: cada lugar puede poner los suyos.
func ficha_de(cual: String) -> Dictionary: return Iso5Ajustes.ZOMBIE[cual]
func de_donde() -> String: return "res://iso_sigilo/modelos/"
func alcance() -> float: return IsoSAjustes.VE
func ocupa(que: String, donde: Vector2, r: Array[Vector2] = []) -> void:
	tarea = que; cosa = donde; ronda = r; casa = pos
	if que in ["come", "mira", "golpea"]: mira = (donde - pos).normalized()
	if que == "come": anima("come", _ritmo); ap.seek(randf() * 2.0, true)
func manso() -> bool: return estado in ["quieto", "atento", "duda", "escucha", "se_va", "atrapado"]
func parado() -> bool: return estado in ["quieto", "atento", "alerta", "duda", "busca", "ataca", "dolor", "agarra", "traspie", "atrapado", "acosa", "mordido", "escucha", "se_va"]
func suelto() -> bool: return vivo() and estado in ["quieto", "atento", "duda", "alerta", "busca"]
func caido() -> bool: return estado == "trapo"
func signo() -> String:
	if not vivo() or not visible: return ""
	return "!" if _signo > 0.0 else "?" if estado in ["atento", "duda"] or estado == "quieto" and maxf(alerta, oyo) > 0.3 else ""

# ---------- lo que ve y lo que oye ----------
func hacia() -> float: return mira.angle() - _cab.x ## para dónde mira la cabeza
## A qué velocidad se da cuenta de que hay alguien ahí, de 0 para arriba.
func cuanto_ve(o: Vector2) -> float:
	if fantasma or estado == "atrapado": return 0.0
	var d := o - pos; var l := d.length(); var T: Node3D = j.tomero; var bajo: bool = T.agachado
	if l < (0.42 if bajo else 0.95): return 9.0 # lo toca
	var fuera := absf(angle_difference(hacia(), d.angle())); if fuera > IsoSAjustes.DE_REOJO: return 0.0
	var r: float = alcance() * lerpf(IsoSAjustes.OSCURO, 1.0, j.luz_de_tomero) * (IsoSAjustes.AGACHADO if bajo else 1.0) * (0.85 if T.v.length() < 0.2 else 1.0) * (0.5 if tarea == "come" and estado == "quieto" and alerta < 0.3 else 1.0)
	if bajo: r *= escondite(o)
	if estado in ["busca", "alerta"]: r = maxf(r * 1.5, 5.0)
	if fuera > IsoSAjustes.ABRE: r *= 0.45
	if l > r or j.mundo.corta(pos, o, IsoSAjustes.ALTO_AGACHADO if bajo else 1.4) < 0.98: return 0.0
	return 0.55 + 2.6 * pow(1.0 - l / r, 1.2)
## Agachado ahí, qué parte de la distancia de siempre queda.
func escondite(o: Vector2) -> float: return IsoSAjustes.EN_EL_PASTO if j.mundo.pasto_alto(o) > 0.45 else 1.0
func _ve(o: Vector2) -> bool:
	if grupo == "horda": return pos.distance_to(o) < IsoSAjustes.VE_HORDA and j.mundo.corta(pos, o, 1.4) >= 0.98
	if blanco == j.tomero: return cuanto_ve(o) > 0.0
	return pos.distance_to(o) < alcance() and j.mundo.corta(pos, o, 1.4) >= 0.98 # a los que van con él los ven recién cuando ya hay lío

func oye(donde: Vector2, radio: float, dt: float) -> void:
	if fantasma or not vivo(): return
	var d := pos.distance_to(donde); if d > radio: return
	if j.mundo.corta(pos, donde, 1.8) < 0.98: radio *= IsoSAjustes.PARED; if d > radio: return
	var f := (1.25 - d / radio) * dt * 2.2
	if estado == "acosa": oyo += f; _busca = donde
	elif estado in ["quieto", "atento"]: oyo += f; _busca = donde; if oyo > 1.0 and estado == "quieto": _atiende(donde)
	elif estado == "duda" and f > 0.02: _busca = donde; _espera_ = 0.0; _registra = IsoSAjustes.REGISTRA
	elif estado == "busca" and not _ve(blanco.pos): _busca = donde; _olvida = IsoSAjustes.OLVIDA
## Oyó algo: deja lo que hacía, gira la cabeza, y recién después el cuerpo.
func _atiende(donde: Vector2) -> void:
	if estado == "atento": return
	estado = "atento"; t = 0.0; _busca = donde; _espera_ = randf_range(IsoSAjustes.ATENTO.x, IsoSAjustes.ATENTO.y); _da(Vector2(-0.6, randf_range(-0.6, 0.6))); if randf() < 0.6: _voz(0.3)
	if ahora == "come": anima("come_oye", 1.0, 0.12, true); _espera_ += 0.6
	elif ahora != "come_oye": anima("quieto", 1.0, 0.25)
func _duda() -> void: estado = "duda"; t = 0.0; sabe = false; alerta = 0.0; oyo = 0.0; _espera_ = 0.0; _registra = IsoSAjustes.REGISTRA; _voz(0.3)
func _calma() -> void: estado = "quieto"; t = 0.0; alerta = 0.0; oyo = 0.0; _ojos = null
func _lo_vio() -> void: if not sabe: sabe = true; _signo = Iso5Ajustes.SIGNO
## Lo vio: se sacude, se queja, y los de alrededor se dan vuelta de a uno, según lo lejos que estén.
func _despierta() -> void:
	if not sabe and j.historia.has_method("lo_vieron"): j.historia.lo_vieron()
	_lo_vio(); estado = "alerta"; t = 0.0; _olvida = IsoSAjustes.OLVIDA; _seguido = 0.0; _voz(1.0); var cerca: bool = pos.distance_to(j.tomero.pos) < 2.6; _espera_ = 0.38 if cerca else 0.85
	if ahora in ["come", "come_oye"]: anima("come_para", 1.5, 0.1, true); _espera_ = 0.74
	else: anima("alerta", 1.5 if cerca else 1.0, 0.1, true)
	var o: Vector2 = j.tomero.pos
	for z: Iso5Poseido in j.poseidos:
		var d := z.pos.distance_to(pos); if z == self or not z is IsoSPoseido or d > IsoSAjustes.CONTAGIA: continue
		j.despues(0.25 + d * 0.11 + randf() * 0.25, func() -> void: if is_instance_valid(z): z._se_entera(o))
func _se_entera(o: Vector2) -> void:
	if estado == "quieto": oyo = 1.1; _atiende(o)
	elif estado == "acosa": oyo += 0.6
## Oye la campana. Al que está en el piso o a los tropezones le llega igual: se va cuando se levanta.
func escucha(donde: Vector2, camino: Array[Vector2] = [], cuanto := 0.0) -> void:
	if not estado in ["trapo", "atrapado", "traspie"]: super.escucha(donde, camino, cuanto); alerta = 0.0; _signo = 0.0
	elif camino: sale = camino.duplicate(); llamado = cuanto
func viene() -> void: sabe = true; blanco = j.presa(self); alerta = 1.0; estado = "busca"; _busca = blanco.pos; _olvida = 25.0
## Va a ver qué es eso que suena, y se queda golpeándolo.
func va_al_auto(p: Vector2) -> void:
	if fantasma or not vivo() or not estado in ["quieto", "atento", "duda"]: return
	if estado == "quieto" and tarea == "golpea" and cosa == p: return
	_busca = p; if ahora == "come": anima("come_para", 1.0, 0.15, true)
	estado = "duda"; t = 0.0; _espera_ = 0.0; _registra = 0; set_meta("auto", p)

# ---------- lo que hace ----------
func avanza(dt: float) -> void:
	t += dt; _signo -= dt; _mezcla = maxf(0.0, _mezcla - dt / _mezcla_en); _tropezo -= dt
	_piensa -= dt; if estado in ["quieto", "atento", "duda", "atrapado", "acosa"] or not is_instance_valid(blanco): blanco = j.tomero
	elif estado in ["busca", "alerta"] and _piensa <= 0.0: _piensa = 0.5 + randf() * 0.4; blanco = j.presa(self)
	var o: Vector2 = blanco.pos; var d := o - pos; var l := d.length()
	if estado == "agarra" and j.tomero._agarra == self: blanco = j.tomero; o = blanco.pos; d = o - pos; l = d.length()
	if estado in ["muerto", "trapo"]: _cae_solo(dt); return
	visible = pos.distance_to(j.tomero.pos) < 34.0; if l > 34.0 and estado == "quieto": return
	_anda_de = ""; pos += _empuje * dt; _empuje = _empuje.move_toward(Vector2.ZERO, 7.0 * dt); _ojos = null
	match estado:
		"quieto": _en_lo_suyo(o, dt)
		"atento":
			_ojos = _busca; if t > 0.35 and not ahora in ["come_oye", "come_para"]: _gira(_busca - pos, IsoSAjustes.GIRA, dt)
			_mira_si_esta(o, dt)
			if estado == "atento" and t > _espera_:
				if ahora == "come_oye": anima("come_para", 1.0, 0.1, true); _espera_ = t + 1.05
				elif j.va_a_mirar(self): _duda(); _busca += Vector2.from_angle(randf() * TAU) * randf() * 0.8
				elif t > _espera_ + 3.5: _calma()
		"duda": _registra_lugar(o, dt)
		"alerta":
			_ojos = o; _gira(d, IsoSAjustes.GIRA_SIGUE, dt); if t > _espera_: estado = "busca"; t = 0.0; _busca = o; alerta = 1.0
		"busca": _sigue_a(o, d, l, dt)
		"traspie":
			pos = j.mundo.saca(pos + mira * maxf(0.0, 1.5 - t * 1.5) * dt, 0.3); _gira(d, 0.8, dt)
			if t > 0.26 and _golpes == 1: _golpes = 0; if randf() < IsoSAjustes.SE_CAE: _se_cae(mira * 2.2, 0.5); return
			if t > 0.9: estado = "busca"; t = 0.0
		"ataca":
			_ojos = o; if t < 0.6: _gira(d, 3.0, dt)
			if t > 0.58 and t < 0.82: pos = j.mundo.saca(pos + mira * 2.1 * dt * clampf(l - 0.55, 0.0, 1.0), 0.3) # se tira
			if t > 0.74 and not _pego:
				_pego = true; if l < 1.3 and blanco.alcanzable() and absf(angle_difference(mira.angle(), d.angle())) < 0.9: blanco.manotazo(self)
				else: j.son.toca("aire", 0.4, pos); _da(Vector2(3.0, randf_range(-2.0, 2.0)))
			if t > 1.0 and estado == "ataca": _sigue(); _espera_ = randf_range(0.2, 0.7)
		"atrapado": _lo_ahorcan(dt)
		"acosa": _con_el_perro(o, dt)
		"mordido": # el perro lo tiene de una pierna: no camina ni agarra
			_tirona -= dt; var al: Vector2 = j.perro.pos - pos; _ojos = j.perro.pos; _gira(al, 3.0, dt); pos += al.normalized() * maxf(0.0, sin(t * 11.0)) * 0.5 * dt; anima("panza", 0.5, 0.15); if fmod(t, 0.57) < dt: _da(Vector2(-1.6, _lado * 1.6))
			if _tirona <= 0.0: _sigue()
		"escucha":
			_ojos = _busca; if t > 0.4: _gira(_busca - pos, IsoSAjustes.GIRA, dt)
			anima("pisotea" if absf(_gira_v) > 0.4 else "quieto", _ritmo, 0.35); if sale: llamado -= dt; if llamado <= 0.0: estado = "se_va"; t = 0.0
		"se_va": _se_va(dt)
		"dolor": if t > dura(ahora): _sigue()
		"piso": _calma()
		"para": if t > 1.27: _sigue()
		"agarra" when j.tomero._agarra != self and blanco is IsoSVoluntario and not blanco.lo_tiene(self): _sigue()
		"agarra": pos = pos.lerp(o + (pos - o).normalized() * 0.52, minf(1.0, dt * 12.0)); mira = d.normalized(); anima("sigue", 1.5, 0.1); _ojos = o
	if not (estado == "se_va" and sale.size() == 1): pos = j.mundo.saca(pos, 0.3)
	_fisica(dt); position = Vector3(pos.x, lerpf(position.y, j.mundo.piso(pos.x, pos.y), minf(1.0, dt * 14.0)), pos.y); encara(mira); ap.advance(dt)
	if l < 26.0: _acomoda()

## Tienen al perro contra la pared: se balancean mirándolo y de a uno se le tiran. Están en eso: les cuesta darse cuenta de que viene alguien, y al que está de espaldas se lo puede agarrar. Hasta que Tomero los descubre no lo dejan, para que la escena se vea entera.
func _con_el_perro(o: Vector2, dt: float) -> void:
	var p: Vector2 = j.perro.pos; _ojos = p; _gira(p - pos, 2.6, dt); var r := 2.0 + sin(t * 0.9 + _lado + cerco * 3.0) * 0.35
	if _tirona > 0.0: _tirona = maxf(0.0, _tirona - dt); r = 1.05
	elif _tirona < 0.0: _tirona = minf(0.0, _tirona + dt); r = 2.6
	pos = pos.move_toward(p + Vector2.from_angle(cerco) * r, dt * (2.4 if _tirona != 0.0 else 0.45)); if _tirona == 0.0: anima("pisotea", _ritmo * 0.8, 0.25)
	alerta = maxf(0.0, alerta + (cuanto_ve(o) * IsoSAjustes.CON_EL_PERRO - 0.12) * dt); oyo = maxf(0.0, oyo - dt * 0.14); if (alerta > 1.0 or oyo > terco) and (j._hechos.has("rodeado") or pos.distance_to(o) < 3.4): _busca = o; _despierta()
func recula() -> void: super.recula(); if estado == "acosa": _da(Vector2(-3.0, randf_range(-1.5, 1.5)))
## Se va caminando detrás de las campanas. El último tramo lo hace entre los micros cruzados.
func _se_va(dt: float) -> void:
	var como := "renguea" if _rengo else "vaga"; var vel: float = ficha.vel * 1.25; _busca = sale[0]
	if sale.size() > 1: _camina_hasta(_busca, como, vel / _natural(como), dt); if pos.distance_to(_busca) < 2.6: sale.pop_front()
	else: _gira(_busca - pos, IsoSAjustes.GIRA, dt); var k := vel / _natural(como); anima(como, k, 0.22); pos += mira * vel * dt

## Mira a ver si está: junta sospecha. Con poca gira la cabeza, con bastante lo ve.
func _mira_si_esta(o: Vector2, dt: float) -> void:
	var c := cuanto_ve(o); if c > 0.0: alerta += c * dt; _busca = o
	else: alerta = maxf(0.0, alerta - dt * 0.18)
	oyo = maxf(0.0, oyo - dt * 0.14); if alerta > 1.0: _despierta()

func _en_lo_suyo(o: Vector2, dt: float) -> void:
	_mira_si_esta(o, dt); if estado != "quieto": return
	if alerta > 0.35: _ojos = _busca; _gira(_busca - pos, 0.6, dt); if ahora in ["vaga", "pisotea", "mira"]: anima("quieto", 1.0, 0.3)
	elif oyo > 0.3: _ojos = _busca
	if _ojos != null: return
	if tarea in ["nada", "vaga"]: # cada tanto mira para cualquier lado, como si hubiera oído algo
		_ojea -= dt; if _ojea < 0.0: _ojea = randf_range(2.0, 6.0); set_meta("ojo", pos + mira.rotated(randf_range(-1.3, 1.3)) * 4.0); if randf() < 0.25: _voz(0.22)
		if _ojea < 1.6 and has_meta("ojo"): _ojos = get_meta("ojo")
	match tarea:
		"come":
			if pos.distance_to(casa) > 0.5: _camina_hasta(casa, "vaga", 1.0, dt); return
			mira = mira.slerp((cosa - pos).normalized(), minf(1.0, dt * 3.0)); anima("come", _ritmo, 0.35); _pega_en -= dt; if _pega_en < 0.0: _pega_en = randf_range(2.0, 4.0); j.son.toca("comiendo", 0.25, pos)
		"golpea":
			if pos.distance_to(casa) > 0.4: _camina_hasta(casa, "renguea", 1.1, dt); return
			_golpea(dt)
		"mira":
			if pos.distance_to(casa) > 0.5: _camina_hasta(casa, "vaga", 1.0, dt); return
			_ojos = cosa; _gira(cosa - pos, 0.8, dt); if ahora != "pisotea": anima("quieto", _ritmo, 0.4)
		"vaga":
			_espera_ -= dt
			if _espera_ > 0.0: anima("mira" if _rengo else "quieto", _ritmo, 0.45); return
			var q := ronda[_paso_r % ronda.size()] if ronda else casa; if pos.distance_to(q) < 0.6 or t > 25.0: _paso_r += 1; t = 0.0; _espera_ = randf_range(1.5, 5.0); return
			_camina_hasta(q, "vaga", 1.0, dt)
		_:
			if pos.distance_to(casa) > 0.7: _camina_hasta(casa, "vaga", 1.0, dt)
			else: anima("quieto", _ritmo, 0.4)

func _golpea(dt: float) -> void:
	_ojos = cosa; _gira(cosa - pos, 2.0, dt); anima("golpea", _ritmo, 0.25); _pega_en -= dt
	if _pega_en < 0.0: _pega_en = 0.55 / _ritmo; j.son.toca("hueco", 0.35, pos); j.golpearon(cosa)

## Va adonde sonó, mira, revisa un par de lugares alrededor y vuelve a lo suyo.
func _registra_lugar(o: Vector2, dt: float) -> void:
	_mira_si_esta(o, dt); if estado != "duda": return
	if ahora == "come_para" and va() < 1.0: return
	if alerta > 0.35: _ojos = o
	if has_meta("auto"):
		var a: Vector2 = get_meta("auto"); if not j.suena(a): remove_meta("auto"); _busca = pos; return
		var p: Vector2 = j.lado_del_auto(self, a); cosa = a
		if pos.distance_to(p) > 0.35 and _trabado < 1.2: _camina_hasta(p, "apura" if _corre else "renguea", 1.25, dt)
		else: _golpea(dt)
		return
	if _espera_ > 0.0:
		_espera_ -= dt; anima("mira", _ritmo, 0.35)
		if _espera_ <= 0.0:
			if _registra <= 0: _calma(); return
			_registra -= 1; for k in 6: var q: Vector2 = j.mundo.saca(pos + Vector2.from_angle(randf() * TAU) * randf_range(2.0, 4.0), 0.35); if j.mundo.despejado(pos, q, 0.3): _busca = q; break
	elif pos.distance_to(_busca) < 0.9 or _trabado > 1.5: _espera_ = randf_range(2.0, 3.6); _trabado = 0.0
	else: _camina_hasta(_busca, "renguea" if _registra >= IsoSAjustes.REGISTRA else "vaga", 1.12, dt)

func _sigue_a(o: Vector2, d: Vector2, l: float, dt: float) -> void:
	_seguido += dt; _espera_ -= dt; var c := _ve(o)
	if c: _busca = o + (j.tomero.v * 0.25 if blanco == j.tomero else Vector2.ZERO); _olvida = IsoSAjustes.OLVIDA; _ojos = o
	else: _olvida -= dt; _ojos = _busca
	if not c and grupo == "horda": _busca = o; _olvida = IsoSAjustes.OLVIDA
	elif _olvida <= 0.0 or not c and pos.distance_to(_busca) < 0.8: _duda(); return # lo perdió
	if l < 1.12 and c and blanco.alcanzable() and _espera_ <= 0.0 and absf(angle_difference(mira.angle(), d.angle())) < 0.7 and not j.poseidos.any(func(z): return z != self and z.blanco == blanco and (z.estado == "agarra" or z.estado == "ataca")): _ataca(); return
	if c and l < 0.95: _gira(d, IsoSAjustes.GIRA_SIGUE, dt); anima("quieto", 1.0, 0.25); return
	var q := _busca; if c and l < 6.0 and l > 1.4: q = o + (pos - o).normalized().rotated(_flanco) * minf(l * 0.45, 1.6) # se abren: no vienen en fila
	var corre: bool = _corre and _seguido > 0.3; var como := "apura" if corre else "renguea" if _rengo else "sigue"
	var vel: float = ficha.corre * 1.02 if corre else ficha.vel * (1.32 if l < 4.0 else 1.12) * (0.92 if _rengo else 1.0)
	_camina_hasta(q, como, vel / _natural(como), dt); if randf() < dt * 0.12: _voz(0.5)
	_por_donde_pisa(vel, dt)

func _natural(como: String) -> float: var q: Dictionary = _datos.anda[como]; return q.largo / q.dura

## Camina hacia ahí. Avanza lo que avanza el pie en la animación, y para donde está mirando el cuerpo: por eso no patina, y dobla de a poco.
func _camina_hasta(q: Vector2, como: String, rapido: float, dt: float) -> void:
	var h: Vector2 = j.mundo.camino(pos, q, self) - pos; if h.length() < 0.05: return
	h = h.normalized(); for z: Iso5Poseido in j.poseidos: # no se encima con los demás
		if z != self and z.parado(): var e := pos - z.pos; var m := e.length(); if m < 0.95 and m > 0.01: h += e / m * (0.95 - m) * 1.5
	var falta := absf(angle_difference(mira.angle(), h.angle())); var sigue: bool = estado in ["busca", "alerta"]; _gira(h, IsoSAjustes.GIRA_SIGUE if sigue else IsoSAjustes.GIRA, dt)
	if falta > (1.5 if sigue else 0.9) and not como == "apura": anima("pisotea", 1.3 if sigue else 0.9, 0.2); _trabado = 0.0; return # primero se da vuelta
	var r := clampf(rapido * _ritmo * (1.0 + 0.14 * sin(t * 1.1 + _fase)), 0.55, 1.6); anima(como, r, 0.22); var u: float = va() / dura(como); var avanzo: float = _avance(como, u + dt * r / dura(como)) - _avance(como, u)
	var antes := pos; pos = j.mundo.saca(pos + mira * avanzo * clampf(1.2 - falta * 0.5, 0.45, 1.0), 0.3)
	if antes.distance_to(pos) < avanzo * 0.45: # se la llevó por delante
		if _trabado == 0.0 and rapido > 0.9: _da(Vector2(2.4, _lado * 1.4))
		_trabado += dt; pos = j.mundo.saca(pos + Vector2(-h.y, h.x) * _lado * avanzo, 0.3); if randf() < dt * 0.6: _lado = -_lado
	else: _trabado = maxf(0.0, _trabado - dt * 2.0)
func _avance(como: String, u: float) -> float:
	var q: Dictionary = _datos.anda[como]; var n := floorf(u); var k := (u - n) * 32.0; var i := mini(int(k), 31); return n * q.largo + lerpf(q.avance[i], q.avance[i + 1], k - i)
## Gira el cuerpo, con envión: arranca despacio y se pasa apenas.
func _gira(h: Vector2, tope: float, dt: float) -> void:
	if h.length() < 0.01: return
	var f := angle_difference(mira.angle(), h.angle()); _gira_v = move_toward(_gira_v, clampf(f * 3.4, -tope, tope), dt * tope * 5.0); mira = mira.rotated(_gira_v * dt)

## Un cordón o un cuerpo en el piso, de apuro: puede tropezar.
func _por_donde_pisa(vel: float, _dt: float) -> void:
	var y: float = j.mundo.piso(pos.x, pos.y); var salto := absf(y - _piso_antes) > 0.07; _piso_antes = y; if _tropezo > 0.0 or vel < 0.9: return
	var cuerpo: bool = j.poseidos.any(func(z): return z is IsoSPoseido and z.trapo != null and z.pos.distance_to(pos) < 0.45)
	if not salto and not cuerpo: return
	_tropezo = 1.6; if randf() > IsoSAjustes.TROPIEZA * (1.0 if cuerpo else 0.3) * (1.5 if _corre else 1.0): return
	estado = "traspie"; t = 0.0; _golpes = 1; anima("traspie", 1.0, 0.08, true); _da(Vector2(3.0, _lado * 2.0))

# ---------- los golpes ----------
## Un envión al cuerpo: para adelante y para el costado de él.
func _da(f: Vector2) -> void: _inc_v += f; _cuelga_v += f * 1.6; _cab_v += Vector2(-f.y * 1.5, -f.x * 1.2)
func suelta(d: Vector2) -> void: super.suelta(d); _da(Vector2(d.dot(mira), d.dot(Vector2(-mira.y, mira.x))) * 4.0)
func pega(danio: float, desde: Vector2, fuerte := false, bala := false) -> void:
	if not vivo() or estado == "atrapado": return
	if estado == "trapo": _espera_ = maxf(_espera_, t + 0.5); trapo.golpe(Vector3(desde.x, 0.4, desde.y) * 1.6, IsoSTrapo.PECHO)
	var ya := estado == "trapo"; var de_pie := _ahora_en_el_mundo(); super.pega(danio, desde, fuerte, bala); alerta = 1.0
	var f := (4.6 if bala else 2.8) if fuerte else 2.4 if bala else 1.7
	if estado == "muerto" and ya: return
	if estado == "muerto": _a_trapo(de_pie, Vector3(desde.x * f, 0.8 if fuerte else 0.2, desde.y * f), 0.0 if fuerte else 0.4)
	elif ya: estado = "trapo"
	elif fuerte: _a_trapo(de_pie, Vector3(desde.x * f, 0.7, desde.y * f), 0.12); estado = "trapo"; _espera_ = randf_range(1.4, 2.4)
	else: _da(Vector2(desde.dot(mira), desde.dot(Vector2(-mira.y, mira.x))) * f * 1.6)
func _se_cae(v: Vector2, firme: float) -> void: _a_trapo(_ahora_en_el_mundo(), Vector3(v.x, 0.2, v.y), firme); estado = "trapo"; t = 0.0; _espera_ = randf_range(1.3, 2.2)

## Lo agarran por atrás. Deja de hacer lo que hacía.
func lo_agarran() -> void:
	estado = "atrapado"; t = 0.0; _signo = 0.0; alerta = 0.0; if has_meta("auto"): remove_meta("auto")
	anima("atrapado", 1.0, 0.12, true); j.son.toca("agarra", 0.35, pos)
func _lo_ahorcan(dt: float) -> void:
	var T: Node3D = j.tomero; if T.ahora != "ahorca" or T.estado != "hace": _despierta(); return
	mira = T.mira; pos = pos.lerp(T.pos + T.mira * 0.36, minf(1.0, dt * 14.0))
	if t > 1.72: vida = 0.0; var h := _ahora_en_el_mundo(); estado = "muerto"; t = 0.0; j.murio(self); _a_trapo(h, Vector3(-mira.x, 0, -mira.y) * 0.2, 0.0)

# ---------- cuando cae ----------
func _ahora_en_el_mundo() -> Dictionary:
	var h := {}; for n in _hueso: h[n] = global_transform * esq.get_bone_pose(_hueso[n]) * _rinv[_hueso[n]]
	return h
func _a_trapo(h: Dictionary, v: Vector3, firme: float) -> void:
	var va_ := _vel.limit_length(3.0); trapo = IsoSTrapo.new(j.mundo, _medidas, h, Vector3(va_.x, 0, va_.y)); trapo.firme = firme; trapo.golpe(v, IsoSTrapo.PECHO, 0.3); _viene_de = h; _mezcla = 1.0; _mezcla_en = 0.14; _golpes = 0; _empuje = Vector2.ZERO; _vel = Vector2.ZERO
func _cae_solo(dt: float) -> void:
	if trapo == null: return
	visible = pos.distance_to(j.tomero.pos) < 34.0
	if not trapo.quieto or _mezcla > 0.0:
		trapo.avanza(dt); if trapo.golpes > _golpes: j.son.toca("pisa", 0.35 if _golpes == 0 else 0.15, pos); _golpes = trapo.golpes + 3
		var c := trapo.p[IsoSTrapo.CADERA]; pos = Vector2(c.x, c.z); position = Vector3(pos.x, j.mundo.piso(pos.x, pos.y), pos.y); _pone_huesos(trapo.huesos())
	if estado == "trapo" and t > _espera_: _se_levanta()
## Se levanta de como quedó: boca arriba o boca abajo.
func _se_levanta() -> void:
	var arriba := trapo.boca_arriba(); var c := trapo.adonde_la_cabeza(); _viene_de = trapo.huesos(); trapo = null; mira = -c if arriba else c; pos = j.mundo.saca(pos + mira * (0.25 if arriba else -0.25), 0.3); _antes_pos = pos; _mezcla = 1.0; _mezcla_en = 0.45; _inc = Vector2.ZERO; _inc_v = Vector2.ZERO; _cuelga = Vector2.ZERO; _cuelga_v = Vector2.ZERO
	estado = "para"; t = 0.0; anima("para" if arriba else "parab", 1.0, 0.0, true); position = Vector3(pos.x, j.mundo.piso(pos.x, pos.y), pos.y); encara(mira); ap.advance(0.0); _acomoda()

# ---------- el cuerpo encima de la animación ----------
## La inercia: el cuerpo se va para el otro lado cuando arranca, frena o le pegan, y vuelve pasándose un poco. Los brazos llegan más tarde.
func _fisica(dt: float) -> void:
	var v := (pos - _antes_pos) / maxf(dt, 0.001); _antes_pos = pos; if v.length() > 8.0: v = Vector2.ZERO
	_vel = _vel.lerp(v, minf(1.0, dt * 9.0)); var ac := (_vel - _antes_vel) / maxf(dt, 0.001); _antes_vel = _vel; ac = ac.limit_length(9.0); var c := Vector2(-mira.y, mira.x); var tira := Vector2(-ac.dot(mira), -ac.dot(c) - _gira_v * _vel.length() * 0.8)
	_inc_v += (tira * 0.9 - _inc * 85.0 - _inc_v * 8.5) * dt; _inc += _inc_v * dt; _inc = _inc.limit_length(0.5)
	_cuelga_v += (tira * 2.2 - _cuelga * 42.0 - _cuelga_v * 4.6) * dt; _cuelga += _cuelga_v * dt; _cuelga = _cuelga.limit_length(0.8)
	var q := Vector2.ZERO; if _ojos != null: var e: Vector2 = _ojos - pos; if e.length() > 0.2: q = Vector2(clampf(-angle_difference(mira.angle(), e.angle()), -IsoSAjustes.CABEZA, IsoSAjustes.CABEZA), 0.22 if estado != "quieto" else 0.0)
	_cab_v += ((q - _cab) * 60.0 - _cab_v * 11.0) * dt; _cab += _cab_v * dt; if randf() < dt * 0.25: _cab_v += Vector2(randf_range(-3, 3), randf_range(-2, 2)) # un tic
	_gira_v = move_toward(_gira_v, 0.0, dt * 1.2)

const BRAZOS := [["brazoc", "antec", "manoc", 1.0], ["brazol", "antel", "manol", -1.0]]
## Suma todo eso a los huesos de este cuadro.
func _acomoda() -> void:
	var h := {}; for n in _hueso: h[n] = esq.get_bone_pose(_hueso[n]) * _rinv[_hueso[n]]
	var m := _medidas; var floja := 0.35 if ahora in ["ataca", "come", "atrapado", "golpea"] else 1.0
	var pv: Vector3 = h.pelvis * Vector3(0, m.cadera, 0); var r := Basis(Vector3.BACK, -_inc.x) * Basis(Vector3.RIGHT, _inc.y); var tor := Basis(Vector3.UP, _cab.x * 0.32 * floja); _rota(h, ["lomo"], pv, r * tor); _rota(h, ["pecho", "cabeza", "brazoc", "antec", "manoc", "brazol", "antel", "manol", "arma"], pv, r * r * tor)
	var cu: Vector3 = h.cabeza * Vector3(0, m.cuello, 0); _rota(h, ["cabeza"], cu, Basis(Vector3.UP, _cab.x * 0.68) * Basis(Vector3.BACK, _cab.y))
	var b := Basis(Vector3.BACK, _cuelga.x * floja) * Basis(Vector3.RIGHT, -_cuelga.y * floja)
	for q in BRAZOS: var ho: Vector3 = h[q[0]] * Vector3(0, m.hombro, m.ancho_h * q[3]); _rota(h, [q[0], q[1], q[2]], ho, b); var co: Vector3 = h[q[1]] * Vector3(0, m.hombro - m.brazo, m.ancho_h * q[3]); _rota(h, [q[1], q[2]], co, b)
	for n in h: h[n] = global_transform * h[n]
	_pone_huesos(h)
func _rota(h: Dictionary, cuales: Array, eje: Vector3, b: Basis) -> void: var x := Transform3D(b, eje - b * eje); for n in cuales: h[n] = x * h[n]
## h: la matriz de cada uno en el mundo. Si venía de otra pose, la mezcla.
func _pone_huesos(h: Dictionary) -> void:
	var inv := global_transform.affine_inverse(); var k := smoothstep(0.0, 1.0, _mezcla)
	for n in h:
		var x: Transform3D = h[n]; if k > 0.0 and _viene_de.has(n): x = _entre(x, _viene_de[n], k, n)
		esq.set_bone_pose(_hueso[n], inv * x * _rinv[_hueso[n]].affine_inverse())
## Entre dos poses, por donde está el hueso y no por el origen.
func _entre(x: Transform3D, y: Transform3D, k: float, n: String) -> Transform3D:
	var c: Vector3 = _medio(n); var b := Basis(x.basis.get_rotation_quaternion().slerp(y.basis.get_rotation_quaternion(), k)); return Transform3D(b, (x * c).lerp(y * c, k) - b * c)
func _medio(n: String) -> Vector3:
	var m := _medidas; var z: float = 1.0 if n.ends_with("c") else -1.0
	match n:
		"pelvis", "lomo": return Vector3(0, m.cadera, 0)
		"pecho": return Vector3(0, m.pecho, 0)
		"cabeza": return Vector3(0, m.cuello, 0)
		"musloc", "muslol": return Vector3(0, m.cadera, m.ancho_c * z)
		"piernac", "piernal": return Vector3(0, m.rodilla, m.ancho_c * z)
		"piec", "piel": return Vector3(0, m.tobillo, m.ancho_c * z)
		"brazoc", "brazol": return Vector3(0, m.hombro, m.ancho_h * z)
		"antec", "antel": return Vector3(0, m.hombro - m.brazo, m.ancho_h * z)
	return Vector3(0, m.hombro - m.brazo - m.ante, m.ancho_h * z)
