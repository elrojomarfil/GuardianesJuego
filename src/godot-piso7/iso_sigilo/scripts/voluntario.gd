class_name IsoSVoluntario
extends Iso5Companero
## Un voluntario que decide solo (pedido de Cris, 31/12/2026: armas de fuego, y más inteligencia y autonomía). Cada tanto mira qué pasa y elige qué hacer, en este orden:
## sacarle el zombie de encima a Tomero o a otro voluntario; si está golpeado, quedarse atrás; pelear, con el arma o a mano, desde el lugar que más le convenga; y si no pasa nada, vigilar, revisar a los caídos y alcanzarle cartuchos a Tomero.
## No mueren. Mientras nadie los vio no tiran, y si Tomero va agachado con zombies sin enterarse cerca van a mano, para no despertarlos.
## Estados que suma: recarga, agarrado (lo tiene un zombie), saca (le saca el zombie a otro), revisa (a un caído).

static var _frases: Dictionary
static var _hablo := -99.0 ## cuándo habló el último, y cuándo se dijo cada cosa
static var _dijo := {}

var ficha: Dictionary
var cargadas := 0
var reserva := 0
var tiros := 0 ## para las pruebas
var bajas := 0
var dicho := "" ## lo que se lee arriba de la cabeza
var dicho_t := 0.0
var _fuego := false ## tiene el arma de fuego en la mano; si no, la maza, la pala o el caño
var _en_mano := {} ## cada arma, en la mano y en la espalda
var _voy: Variant = null ## el lugar que eligió para pelear
var _elige_lugar := 0.0
var _auxilia: Node3D ## a quién va a ayudar
var _tardo := 0.0
var _por: Iso5Poseido ## el que lo tiene agarrado
var _golpes := 0
var _herido := 0.0
var _sin_tiro := 0.0
var _calma := 0.0 ## cuánto hace que no hay ninguno despierto
var _hubo := false
var _caido: Iso5Poseido ## al que va a revisar
var _vigila := 0.0
var _trota := false
var _paso_t := 0.0 ## hasta cuándo sigue con el mismo paso
var _reloj := 0.0

func _modelos() -> String: return "res://iso_sigilo/modelos/"
func _espalda() -> float: return 0.2 ## cuánto sobresale lo que lleva a la espalda
## Uno que está ahí y todavía no los vio.
func _no_se_entero(z: Iso5Poseido) -> bool: return z.estado == "quieto"
func _a_que_alto(_z: Iso5Poseido) -> float: return 1.25 ## adónde apunta
## Hasta qué parte de lo normal ve: en la tormenta, menos.
func _ve_hasta() -> float: return 1.0
func pone(juego: Node, cual: String, p: Vector2, m: Vector2, l := Vector2.ZERO) -> void:
	carpeta = _modelos(); _hablo = -99.0; _dijo = {}; ficha = IsoSAjustes.ARMAS[cual]; if _frases.is_empty(): _frases = JSON.parse_string(FileAccess.get_file_as_string("res://iso_sigilo/datos/voces.json"))
	super.pone(juego, cual, p, m, l); for a in ["quietof", "caminaf", "corref", "agachadof", "agachado_caminaf", "apunta_costado", "agarrado"]: if ap.has_animation(a): ap.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	imita = true; for o: MeshInstance3D in mallas.duplicate():
		var n := String(o.name); if n.begins_with("cuerpo"): continue
		_en_mano["fuego" if n.begins_with("fuego") or n.begins_with("fal") else "mano"] = [o, null if n.contains("revolver") or cual == "soldado" else a_la_espalda(o, esq, _mat, _espalda())] # el revólver va en la cintura
	_empuna(false)
## La misma malla, colgada de la espalda: sigue al pecho en vez de a la mano.
static func a_la_espalda(o: MeshInstance3D, esq_: Skeleton3D, mat: Material, sale: float) -> MeshInstance3D:
	var c: MeshInstance3D = o.duplicate(); var s: Skin = o.skin.duplicate(); var pecho := esq_.find_bone("pecho"); var de_costado := 1.0 if String(o.name).begins_with("fuego") else -1.0
	var x := Transform3D(Basis(Vector3.RIGHT, 0.42 * de_costado), Vector3(-sale, 1.02, -0.06 * de_costado)); var inv := esq_.get_bone_global_rest(pecho).affine_inverse()
	for i in s.get_bind_count(): s.set_bind_bone(i, pecho); s.set_bind_name(i, &""); s.set_bind_pose(i, inv * x)
	c.skin = s; o.get_parent().add_child(c); c.skeleton = c.get_path_to(esq_); c.material_override = mat; c.set_instance_shader_parameter("tinte", Color.WHITE); c.set_instance_shader_parameter("golpe", 0.0); return c
func _empuna(fuego: bool) -> void:
	if quien == "soldado": fuego = true
	_fuego = fuego; for k in _en_mano: var si: bool = (k == "fuego") == fuego; _en_mano[k][0].visible = si; if _en_mano[k][1]: _en_mano[k][1].visible = not si
## La animación con lo que tiene en la mano.
func _con(a: String) -> String: return a + "f" if _fuego and ap.has_animation(a + "f") else a
func planta(p: Vector2, m := Vector2.RIGHT, que := "quieto") -> void:
	if _por and is_instance_valid(_por) and _por.estado == "agarra": _por.suelta((_por.pos - pos).normalized())
	_por = null; _auxilia = null; _voy = null; _caido = null; _golpes = 0; _herido = 0.0; _calma = 0.0; _hubo = false; dicho_t = 0.0; cargadas = ficha.entran; reserva = ficha.lleva; _empuna(false); super.planta(p, m, que)
func alcanzable() -> bool: return not estado in ["sufre", "agarrado", "saca"]
func balas() -> int: return cargadas + reserva

# ---------- lo que dice ----------
## Una frase corta arriba de la cabeza. Entre todos no se pisan, y nadie repite lo mismo enseguida. Lo urgente pasa igual.
func dice(clave: String, urgente := false) -> void:
	if j.hud.hablando() or not visible or _reloj_de() - _hablo < (0.6 if urgente else IsoSAjustes.V_HABLA) or _reloj_de() - _dijo.get(clave, -99.0) < (4.0 if urgente else IsoSAjustes.V_REPITE): return
	_hablo = _reloj_de(); _dijo[clave] = _hablo; dicho = _frases[clave].pick_random(); dicho_t = 1.3 + dicho.length() * 0.05
func _reloj_de() -> float: return j.reloj_

# ---------- cada cuadro ----------
func manotazo(z: Iso5Poseido) -> void:
	_golpes += 1; _voy = null
	if z is IsoSPoseido and randf() < IsoSAjustes.V_AGARRAN: _por = z; estado = "agarrado"; t = 0.0; z.agarra(); mira = (z.pos - pos).normalized(); anima("agarrado", 1.0, 0.08, true); dice("ayuda", true); j.son.toca("grito-mujer" if quien == "voluntaria" else "grito-hombre", 0.4, pos)
	else: super.manotazo(z)
	if _golpes >= 3: _golpes = 0; _herido = IsoSAjustes.V_HERIDO; dice("herido")
## Si lo tiene ese zombie.
func lo_tiene(z: Iso5Poseido) -> bool: return estado == "agarrado" and _por == z

func avanza(dt: float) -> void:
	if not visible and not sigue: return
	_reloj += dt; t += dt; _espera -= dt; _piensa -= dt; _elige_lugar -= dt; _herido -= dt; dicho_t -= dt; var T: Iso5Tomero = j.tomero
	match estado:
		"sufre": if t > 0.55: estado = "libre"
		"pega":
			if t > 0.36 and not _hecho: _hecho = true; j.son.toca("aire", 0.4, pos); if _vale(_presa) and _presa.pos.distance_to(pos) < 1.9: _le_pega(_presa, Iso5Ajustes.SIGUEN_PEGA, (_presa.pos - pos).normalized(), randf() < 0.25, false)
			if t > 0.8: estado = "libre"
		"tira": if t > (0.42 if ficha.arma != "revolver" else 0.34): estado = "libre"
		"recarga":
			if t > ficha.carga: var n := mini(ficha.entran - cargadas, reserva); cargadas += n; reserva -= n; estado = "libre"; j.son.toca("amartilla", 0.4, pos); if reserva == 0: dice("pocas")
		"agarrado":
			if not is_instance_valid(_por) or not _por.vivo() or _por.estado != "agarra": _por = null; estado = "libre"; _voy = null; dice("gracias")
			else:
				mira = (_por.pos - pos).normalized(); if fmod(t, 1.7) < dt and t > 1.0: j.son.toca("muerde", 0.4, pos); j.chispas.salta(position + Vector3(0, 1.2, 0), 4, Color("8a1818"), 1.6); _golpes += 1
				if t > IsoSAjustes.V_ZAFA: _por.suelta(mira); _por = null; estado = "libre"; _golpes = 0; _herido = IsoSAjustes.V_HERIDO
		"saca":
			if t > 0.36 and not _hecho: _hecho = true; _saca()
			if t > 0.75: estado = "libre"
		"revisa": if t > 1.6: _encuentra()
		"libre": _libre(dt, T)
	position = Vector3(pos.x, lerpf(position.y, j.mundo.piso(pos.x, pos.y), minf(1.0, dt * 14.0)), pos.y); encara(mira); ap.advance(dt)

func _vale(z: Variant) -> bool: return is_instance_valid(z) and z.vivo()
## Los que ya saben que están. También el que quedó herido y se calmó: a ese lo terminan.
func _despierto(z: Iso5Poseido) -> bool: return z.vivo() and not z.estado in ["acosa", "atrapado"] and (not z.manso() or z.vida < z.ficha.vida and z.estado in ["quieto", "duda", "atento"])

func _libre(dt: float, T: Iso5Tomero) -> void:
	if not sigue: if _fuego and quien != "soldado": _empuna(false)
	if not sigue: super._libre(dt, T); return
	if _piensa <= 0.0: _piensa = randf_range(IsoSAjustes.V_PIENSA.x, IsoSAjustes.V_PIENSA.y); _elige(T); _a_quien_ayuda(T)
	_bajo = T.agachado and hasta == null and _presa == null
	if _auxilia: _tardo -= dt; if _tardo <= 0.0: _va_a_ayudar(dt); return
	if _herido > 0.0 and hasta == null and not (_presa and _vale(_presa) and _presa.pos.distance_to(pos) < 2.4): _formado(dt, T, -2.0); return
	if _presa and _vale(_presa): _calma = 0.0; _hubo = true; _pelea_(dt, T); return
	_presa = null; _voy = null; _calma += dt; if _hubo and _calma > 1.6: _hubo = false; dice("limpio")
	_tranquilo(dt, T)

# ---------- a quién ----------
## El más peligroso, no el más cercano: el que está encima de Tomero, el que viene por él, el que todavía no eligió nadie.
func _elige(T: Iso5Tomero) -> void:
	var antes := _presa; _presa = null; var m := 1e9; var centro: Vector2 = hasta if hasta != null else T.pos; var uno_atras: Iso5Poseido = null
	for z: Iso5Poseido in j.poseidos:
		if not _despierto(z): continue
		var l := z.pos.distance_to(pos); var c := z.pos.distance_to(centro); if minf(l, c) > IsoSAjustes.V_ATENTOS * _ve_hasta(): continue
		if c < 8.0 and absf(angle_difference(T.mira.angle(), (z.pos - T.pos).angle())) > 1.9: uno_atras = z
		if z.caido() and l > 3.0: continue
		var p := l + (4.0 if z.caido() else 0.0); var de_el: bool = z.blanco == T
		if de_el and z.estado in ["ataca", "agarra"]: p -= 6.0
		elif de_el and c < 4.0: p -= 2.5
		if z.blanco == self and l < 3.0: p -= 5.0
		if z == antes: p -= 1.5
		for o in j.amigos(): if o != self and o is IsoSVoluntario and o._presa == z: p += 1.0 if z.vida > 8.0 else 3.0
		if l > 3.0 and j.mundo.corta(pos, z.pos) < 0.98: p += 5.0
		if p < m: m = p; _presa = z
	if _presa and antes == null and not _hubo: dice("vienen")
	elif uno_atras and not T.estado in ["agarrado", "muerto"] and uno_atras.pos.distance_to(T.pos) < 5.0: dice("atras", true)
	if _presa != antes: _elige_lugar = minf(_elige_lugar, 0.1)
## Con Tomero agachado y alguno cerca que todavía no se enteró, un tiro empeora todo.
func _callados() -> bool:
	if not j.hay_sigilo() or not j.tomero.agachado: return false
	var hay := false; var lio := 0
	for z: Iso5Poseido in j.poseidos:
		if not z.vivo() or z.pos.distance_to(pos) > IsoSAjustes.V_CALLADOS: continue
		if _despierto(z): lio += 1
		elif _no_se_entero(z) or z.estado == "helado": hay = true
	return hay and lio <= 2

# ---------- pelear ----------
func _pelea_(dt: float, T: Iso5Tomero) -> void:
	var d := _presa.pos - pos; var l := d.length(); var n := d.normalized(); var a_mano := balas() == 0 or _callados()
	if l < IsoSAjustes.V_CERCA or a_mano and l < 6.0: # encima: a los golpes. El soldado, con la culata
		if quien != "soldado" and _fuego and (a_mano or l < 1.2): _empuna(false)
		if l < 1.35:
			mira = mira.slerp(n, minf(1.0, dt * 12.0)); if _espera > 0.0: anima("apunta" if _fuego else "guardia", 1.0, 0.15); return
			estado = "pega"; t = 0.0; _hecho = false; _espera = Iso5Ajustes.SIGUEN_CADA + randf() * 0.4; anima("saca" if quien == "soldado" else "pega", 1.0, 0.08, true); if _fuego and quien != "soldado": _empuna(false)
			return
		if a_mano: _camina(_presa.pos, 2.9, dt); return
	elif a_mano: _formado(dt, T, 0.0); mira = mira.slerp(n, minf(1.0, dt * 4.0)); return
	if not _fuego and l > 1.9: _empuna(true)
	if cargadas <= 0: # carga mientras los otros tiran; si lo tienen encima, primero se aleja
		if l > 2.6 or _espera < -1.5: estado = "recarga"; t = 0.0; anima("recarga", dura("recarga") / float(ficha.carga), 0.12, true); j.son.toca("amartilla", 0.35, pos); dice("recarga"); return
	if _elige_lugar <= 0.0: _elige_lugar = randf_range(0.6, 0.9); _voy = _mejor_lugar(T)
	var q: Vector2 = _voy if _voy != null else pos; var falta := pos.distance_to(q); var libre: bool = l < ficha.llega * _ve_hasta() and j.mundo.corta(pos, _presa.pos) > 0.98
	if falta > 3.0 or falta > 0.4 and not libre: _camina(q, 3.5, dt); return
	mira = mira.slerp(n, minf(1.0, dt * 9.0))
	if falta > 0.3: # se acomoda sin dejar de apuntar
		var va_: Vector2 = (j.mundo.camino(pos, q, self) - pos).normalized(); var vel := 1.9 if l < 2.8 else 1.15; pos = j.mundo.saca(pos + va_ * minf(vel * dt, falta), 0.28); var f := mira.dot(va_)
		anima("apunta_adelante" if f > 0.5 else "apunta_atras" if f < -0.5 else "apunta_costado", vel / 0.88, 0.15)
	else: anima("apunta", 1.0, 0.15)
	if not libre or cargadas <= 0 or _espera > 0.0 or _presa.caido() or mira.dot(n) < 0.97: return
	if not _alguien_adelante(n, l): _dispara(n, l, falta > 0.3); return
	_sin_tiro += dt; if _sin_tiro > 1.6: _sin_tiro = 0.0; _elige_lugar = 0.0; dice("correte")
## No tira si Tomero o un compañero está en el medio.
func _alguien_adelante(n: Vector2, l: float) -> bool: return ([j.tomero] + j.amigos()).any(func(o): return o != self and _en_la_linea(o.pos, pos, n, l + 2.0)) # ni atrás del zombie, por si erra
func _en_la_linea(p: Vector2, de: Vector2, n: Vector2, largo: float) -> bool: var e := p - de; var k := e.dot(n); return k > 0.1 and k < largo and absf(e.cross(n)) < 0.42 + k * 0.03
func _dispara(d: Vector2, l: float, andando: bool) -> void:
	cargadas -= 1; tiros += 1; _sin_tiro = 0.0; estado = "tira"; t = 0.0; _espera = ficha.cada * randf_range(0.85, 1.3); anima("tira", 1.0, 0.04, true); var k := clampf(l / ficha.llega, 0.0, 1.0); var alto := 1.25
	var boca := Vector3(pos.x, position.y + alto, pos.y) + Vector3(d.x, 0, d.y) * (0.62 if ficha.arma == "revolver" else 1.0); j.fogonazo(boca); j.son.toca(ficha.suena, 0.45, pos); j.ruido(pos, ficha.ruido, 0.5)
	j.chispas.salta(boca, 6, Color("ffe0a0"), 6.0, Vector3(d.x, 0.05, d.y), 0.07, 1.4, 0.0); var bien: bool = randf() < lerpf(ficha.da.x, ficha.da.y, k) * (0.75 if andando else 1.0); var va_ := d if bien else d.rotated(randf_range(0.05, 0.14) * [-1.0, 1.0].pick_random()); var hasta_ := l if bien else l + 2.0; hasta_ *= 1.0 if bien else j.mundo.corta(pos, pos + va_ * hasta_, 1.25)
	var fin := boca + Vector3(va_.x, 0, va_.y) * hasta_; fin.y += _a_que_alto(_presa) - alto; j.traza(boca, fin); if bien: _le_pega(_presa, lerpf(ficha.danio.x, ficha.danio.y, k), d, ficha.arma == "escopeta" and l < 4.0, true)
	if balas() == 0: dice("sin", true)
func _le_pega(z: Iso5Poseido, danio: float, d: Vector2, fuerte: bool, bala: bool) -> void: z.pega(danio, d, fuerte, bala); if not z.vivo(): bajas += 1

## Prueba unos lugares alrededor y se queda con el mejor: lejos de los zombies pero a tiro, con algo bajo en el medio si hay, cerca de Tomero y afuera de su línea de fuego.
func _mejor_lugar(T: Iso5Tomero) -> Variant:
	var l := [[_puntos(pos, T) - 0.8, pos]]; var centro: Vector2 = hasta if hasta != null else T.pos; var huye := (pos - _presa.pos).normalized(); var g := randf() * TAU
	for i in 6: var q: Vector2 = j.mundo.saca(pos + Vector2.from_angle(g + i * TAU / 6.0) * randf_range(1.4, 2.8), 0.35); l.append([_puntos(q, T), q])
	for a in [huye.rotated(0.4), huye.rotated(-0.4), huye.rotated(PI / 2) * lugar.y * 0.5]: var q: Vector2 = j.mundo.saca(centro + a * 2.6, 0.35); l.append([_puntos(q, T), q])
	l.sort_custom(func(a, b): return a[0] < b[0]); var m := 1e9; var r: Variant = null
	for c in l.slice(0, 4): # los muros se miran recién con los mejores: es lo que cuesta
		var p: float = c[0]; if j.mundo.corta(c[1], _presa.pos, 1.2) < 0.98: p += 6.0
		elif j.mundo.corta(c[1], _presa.pos, 0.6) < 0.98: p -= 2.5 # una mesa, un cantero, un capó: tienen que dar la vuelta
		if c[1] != pos and not j.mundo.despejado(pos, c[1], 0.28): p += 1.5
		if p < m: m = p; r = c[1]
	return r
func _puntos(q: Vector2, T: Iso5Tomero) -> float:
	var centro: Vector2 = hasta if hasta != null else T.pos; var p := absf(q.distance_to(_presa.pos) - ficha.comodo) * 0.5 + maxf(0.0, q.distance_to(centro) - IsoSAjustes.V_LEJOS) * 1.5 + pos.distance_to(q) * 0.15
	for z: Iso5Poseido in j.poseidos: if _despierto(z): var e := maxf(0.0, 3.4 - z.pos.distance_to(q)); p += e * e * 1.4
	if T.apunta and _en_la_linea(q, T.pos, T.mira, 12.0): p += 8.0
	var n := q.direction_to(_presa.pos); var l := q.distance_to(_presa.pos) + 1.0
	for o in j.amigos() + [T]: if o != self: p += maxf(0.0, 1.4 - o.pos.distance_to(q)) * 4.0 + (4.0 if _en_la_linea(o.pos, q, n, l) else 0.0); if o is IsoSVoluntario and o._voy != null: p += maxf(0.0, 1.2 - o._voy.distance_to(q)) * 3.0
	return p

# ---------- ayudar ----------
## Si tienen agarrado a Tomero o a otro, va el que esté más cerca y pueda.
func _a_quien_ayuda(T: Iso5Tomero) -> void:
	if _auxilia and _quien_lo_tiene(_auxilia) == null: _auxilia = null
	if _auxilia: return
	for o in [T] + j.amigos():
		if o == self or _quien_lo_tiene(o) == null or o.pos.distance_to(pos) > IsoSAjustes.V_AYUDA: continue
		var libre := true; for v in j.amigos(): if v != self and v is IsoSVoluntario and (v._auxilia == o or v.estado == "libre" and v.pos.distance_to(o.pos) < pos.distance_to(o.pos) - 0.3): libre = false
		if libre: _auxilia = o; _tardo = IsoSAjustes.V_REACCIONA; dice("voy", true); return
func _quien_lo_tiene(o: Node3D) -> Iso5Poseido:
	var z: Iso5Poseido = o._agarra if o is Iso5Tomero else o._por if o is IsoSVoluntario else null; return z if is_instance_valid(z) and z.vivo() and z.estado == "agarra" else null
func _va_a_ayudar(dt: float) -> void:
	var z := _quien_lo_tiene(_auxilia); if z == null: _auxilia = null; return
	if pos.distance_to(z.pos) > 1.25: _camina(z.pos, 3.75, dt); return
	mira = (z.pos - pos).normalized(); estado = "saca"; t = 0.0; _hecho = false; anima("saca", 1.0, 0.08, true)
func _saca() -> void:
	var z := _quien_lo_tiene(_auxilia) if _auxilia else null; _auxilia = null; if z == null or z.pos.distance_to(pos) > 2.0: return
	j.son.toca("golpe", 0.7, pos); _le_pega(z, 1.5, Vector2(-mira.y, mira.x) * [-1.0, 1.0].pick_random(), true, false)

# ---------- cuando no pasa nada ----------
func _tranquilo(dt: float, T: Iso5Tomero) -> void:
	if not _fuego and not _bajo and _calma > 0.4: _empuna(true)
	if cargadas < ficha.entran and reserva > 0 and _calma > 1.2 and pos.distance_to(T.pos) < 6.0: estado = "recarga"; t = 0.0; anima("recarga", dura("recarga") / float(ficha.carga), 0.15, true); return
	if _caido: _va_a_revisar(dt); return
	if _piensa > IsoSAjustes.V_PIENSA.x - 0.02 and _calma > 2.0 and not T.agachado and hasta == null: _busca_caido(T)
	if j.hay_sigilo() and _calma > 1.0: _marca_dormido(T)
	_formado(dt, T, 0.0)
## Con Tomero, cada uno en su lugar. Si se queda parado, se abren y vigilan para afuera.
func _formado(dt: float, T: Iso5Tomero, atras: float) -> void:
	var centro: Vector2 = hasta if hasta != null else T.pos; var f: Vector2 = j.rumbo; _vigila = _vigila + dt if T.v.length() < 0.2 and not T.agachado and atras == 0.0 else 0.0
	var afuera := (f * lugar.x + Vector2(-f.y, f.x) * lugar.y).normalized(); if quien == "voluntaria": afuera = (f + afuera * 0.5).normalized() # ella mira adelante
	var q: Vector2 = centro + afuera * (2.6 + 0.3 * absf(lugar.y)) if _vigila > 2.5 and hasta == null else centro + (f * (lugar.x + atras - (2.2 if _bajo else 0.0)) + Vector2(-f.y, f.x) * lugar.y) * (0.8 if hasta != null else 1.0)
	q = j.mundo.saca(q, 0.35); var falta := pos.distance_to(q); if hasta == null and falta > 26.0: pos = j.mundo.saca(T.pos - f * 15.0 + Vector2(-f.y, f.x) * lugar.y, 0.3); return
	_anda = falta > (0.4 if _anda else 1.5)
	if _anda and _bajo: _camina(q, 2.4 if falta > 5.0 else Iso5Ajustes.AGACHADO, dt)
	elif _anda: # para empezar a correr hace falta más que para seguir corriendo: en el límite justo cambiaban de paso en cada cuadro y las piernas no se movían
		var va_ := falta > (1.6 if _trota else 3.2) or T.v.length() > (2.1 if _trota else 2.6); if va_ != _trota and _reloj > _paso_t: _trota = va_; _paso_t = _reloj + 0.45
		_camina(q, 3.75 if _trota else 1.8, dt)
	else: mira = mira.slerp((afuera.rotated(sin(_reloj * 0.55 + lugar.x * 3.0) * 0.8) if _vigila > 2.5 else T.mira if hasta == null else -f), minf(1.0, dt * 2.5)); anima(_con("agachado" if _bajo else "quieto"), 1.0, 0.25)
## Avisa bajito del que todavía no los vio, una vez por cada uno.
func _marca_dormido(T: Iso5Tomero) -> void:
	if _reloj_de() - _hablo < IsoSAjustes.V_HABLA or _reloj_de() - _dijo.get("dormido", -99.0) < IsoSAjustes.V_REPITE: return
	for z: Iso5Poseido in j.poseidos: if z.vivo() and _no_se_entero(z) and not z.has_meta("avisado") and z.pos.distance_to(T.pos) < 13.0 and j.mundo.corta(pos, z.pos, 1.3) > 0.98: z.set_meta("avisado", true); mira = (z.pos - pos).normalized(); dice("dormido"); return
## Si le faltan balas, o a Tomero cartuchos, revisa a uno de los caídos. A cada uno, una sola vez.
func _busca_caido(T: Iso5Tomero) -> void:
	if reserva > ficha.lleva / 2 and T.cartuchos >= IsoSAjustes.V_REPARTE: return
	if j.amigos().any(func(o): return o is IsoSVoluntario and o != self and (o._caido or o.estado == "revisa")): return
	for z: Iso5Poseido in j.poseidos: if z.estado == "muerto" and not z.has_meta("revisado") and z.has_method("caido") and z.pos.distance_to(T.pos) < 8.0 and z.pos.distance_to(pos) < 9.0: _caido = z; z.set_meta("revisado", true); return
func _va_a_revisar(dt: float) -> void:
	if not is_instance_valid(_caido) or j.tomero.agachado or _caido.pos.distance_to(j.tomero.pos) > 11.0: _caido = null; return
	if pos.distance_to(_caido.pos) > 0.8: _camina(_caido.pos, 2.4, dt); return
	mira = (_caido.pos - pos).normalized(); estado = "revisa"; t = 0.0; anima(_con("agachado"), 1.0, 0.2)
func _encuentra() -> void:
	estado = "libre"; _caido = null; if randf() < 0.45: return
	var T: Iso5Tomero = j.tomero; j.son.toca("casquillo", 0.5, pos)
	if T.cartuchos < IsoSAjustes.V_REPARTE: T.cartuchos += 3; dice("reparte", true)
	else: reserva = mini(ficha.lleva, reserva + int(ficha.entran / 2.0)); dice("encontro")

func _camina(q: Vector2, vel: float, dt: float) -> void:
	vel = minf(vel, tope); var d: Vector2 = j.mundo.camino(pos, q, self) - pos; var h := d.normalized(); if d.length() < 0.02: return
	for o in j.amigos() + [j.tomero]: if o != self: var e: Vector2 = pos - o.pos; var l := e.length(); if l < 0.75 and l > 0.01: h += e / l * (0.75 - l) * 1.8
	mira = mira.slerp(h.normalized(), minf(1.0, dt * 9.0)); pos = j.mundo.saca(pos + h.limit_length(1.0) * minf(vel * dt, maxf(d.length(), 0.01)), 0.28)
	if _bajo and estado == "libre": anima(_con("agachado_camina"), vel / 0.83, 0.15)
	elif vel > (1.8 if ahora.begins_with("corre") else 2.1): anima(_con("corre"), vel / 3.4, 0.15)
	else: anima("lleva" if hace == "lleva" else _con("camina"), vel / 1.25, 0.15)
