class_name Iso5Conglomerado
extends Iso5Poseido
## El jefe de la morgue: los catorce cuerpos que faltan de los cajones, hechos uno. Lo que lo lastima son los forúnculos verdes, cinco grupos que se apagan de a uno; por la espalda casi no siente.
## El mazazo con las dos manos pasa por arriba si Tomero está agachado; la mano al ras del piso lo agarra; y una vez, a mitad de la pelea, se le despegan tres (desprendido.gd).

const GRUPOS := ["pierna", "panza", "brazo", "lomo", "hombro"]
const MAZAZO := Vector2(0.66, 0.92) ## entre qué segundos barre
const CIERRA := 0.5 ## cuándo se cierra la mano al ras del piso
const FRENTE := -0.62 ## el modelo va espejado: el cuerpo va un poco girado, para que se le vea el frente y los forúnculos
const PEGADOS := {"pegado1": "mujer", "pegado2": "medio", "pegado3": "parado"}

var activo := false
var le_queda := {}
var pegados := true
var sueltos: Array[Iso5Desprendido] = []
var _espera := 1.0
var _ataques := 0
var _nod := {}
var _pie := -1
var _aviso := false
var _verdes := {} ## dónde está cada grupo: al costado y a qué altura
signal cayo

func pone(juego: Node, _cual: String, p: Vector2, _g: String) -> void:
	j = juego; tipo = "jefe"; pos = p; grupo = "jefe"; mira = Vector2.LEFT; ancho = 0.85; estado = "quieto"; sabe = true; vida = Iso5Ajustes.CONG_GRUPO * GRUPOS.size()
	carga("jefe", ["quieto", "camina", "tiene"]); anima("quieto")
	(get_child(0) as Node3D).scale.z = -1.0
	for m in mallas: var n := String(m.name); if n.begins_with("nod_"): _nod[n.trim_prefix("nod_")] = m
	for g in GRUPOS: le_queda[g] = Iso5Ajustes.CONG_GRUPO; var c: Vector3 = _nod[g].get_aabb().get_center() if _nod.has(g) else Vector3.UP; _verdes[g] = c
	position = Vector3(p.x, 0, p.y); encara(mira.rotated(-FRENTE))
func vivo() -> bool: return estado != "muerto"
func parado() -> bool: return false
func oye(_a: Vector2, _r: float, _d: float) -> void: pass
func signo() -> String: return ""
func queda() -> float: return clampf(vida / (Iso5Ajustes.CONG_GRUPO * GRUPOS.size()), 0.0, 1.0)
## Tirado en el piso, si ya se lo mató.
func yace() -> void:
	estado = "muerto"; activo = false; pegados = false; _sin_pegados()
	for g in _nod: _nod[g].visible = false
	anima("muere"); ap.advance(20.0)
func _sin_pegados() -> void: for m in mallas: if PEGADOS.has(String(m.name)): m.visible = false
func empieza() -> void:
	activo = true; _espera = 1.2; _a("grita"); j.son.toca("ente-ruge", 1.0, pos, -0.28); j.son.toca("grito-mujer", 0.5, pos, -0.2); j.son.toca("grito-hombre", 0.6, pos, -0.25); j.sacude(4.0)
func _a(m: String, vel := 1.0) -> void: estado = m; t = 0.0; _pego = false; anima(m, vel, 0.12, true)
func _termino() -> bool: return t >= dura(estado)
func _agachado() -> bool: return j.tomero.agachado and not j.tomero.apunta
func _alcanza(ang: float, r := Iso5Ajustes.CONG_LLEGA) -> bool: var d: Vector2 = j.tomero.pos - pos; return d.length() < r and absf(angle_difference(mira.angle(), d.angle())) < ang

func avanza(dt: float) -> void:
	t += dt; if vivo(): _actua(dt)
	pos = j.mundo.saca(pos + _empuje * dt, 0.3); _empuje = _empuje.move_toward(Vector2.ZERO, 6.0 * dt); position = Vector3(pos.x, 0, pos.y); encara(mira.rotated(-FRENTE))
	ap.advance(dt); var late := 0.85 + 0.25 * sin(j.mundo.reloj * 5.0)
	for g in _nod: _nod[g].set_instance_shader_parameter("ojos", late)
func _gira(dt: float, vel: float) -> void: mira = Vector2.from_angle(rotate_toward(mira.angle(), (j.tomero.pos - pos).angle(), dt * vel))

func _actua(dt: float) -> void:
	var T: Iso5Tomero = j.tomero; var l := pos.distance_to(T.pos)
	match estado:
		"quieto", "camina":
			if not activo: return
			_espera -= dt; _gira(dt, Iso5Ajustes.CONG_GIRA)
			if pegados and queda() <= Iso5Ajustes.CONG_SUELTA and _espera < 0.6: _a("suelta"); j.son.toca("ente-ruge", 0.9, pos, -0.2); j.son.toca("deshace", 0.8, pos, -0.3); return
			if _espera <= 0.0 and _alcanza(0.6, Iso5Ajustes.CONG_LLEGA + 0.1) and T.estado != "muerto":
				_ataques += 1; var baja := _ataques % 3 == 0 or _ataques > 2 and _agachado() and randf() < 0.6
				_a("agarra" if baja else "mazazo"); j.son.toca("arrastre" if baja else "monstruo", 0.8, pos, -0.2)
				if not baja and not _aviso: _aviso = true; j.hud.cartel("JUNTA LAS MANOS: ¡AGACHATE!")
				return
			if l > Iso5Ajustes.CONG_LLEGA - 0.6 or absf(angle_difference(mira.angle(), (T.pos - pos).angle())) > 0.5:
				var paso: float = lerpf(Iso5Ajustes.CONG_PASO, Iso5Ajustes.CONG_APURA, smoothstep(4.0, 6.0, l))
				if estado != "camina": _a("camina")
				ap.speed_scale = paso / Iso5Ajustes.CONG_PASO
				if l > Iso5Ajustes.CONG_LLEGA - 0.6: pos = j.mundo.saca(pos + (j.mundo.camino(pos, T.pos, self) - pos).normalized() * paso * dt, 0.3)
				var pie := int(t * paso / Iso5Ajustes.CONG_PASO / 0.89); if pie != _pie: _pie = pie; j.son.toca("ente-pasos", 0.7, pos, -0.2); j.sacude(1.0)
			elif estado != "quieto": _a("quieto")
		"mazazo":
			if t < 0.45: _gira(dt, Iso5Ajustes.CONG_GIRA)
			if not _pego and t >= MAZAZO.x and t <= MAZAZO.y and _alcanza(1.2) and not _agachado() and T.alcanzable(): _pego = true; T.revolea(Iso5Ajustes.CONG_MAZAZO, (T.pos - pos).normalized() * Iso5Ajustes.CONG_REVOLEA); j.son.toca("golpe", 1.0, pos, -0.4); j.sacude(5.0)
			if t >= MAZAZO.x and _pie != 700: _pie = 700; j.son.toca("aire", 1.0, pos, -0.5)
			if _termino(): _descansa()
		"agarra":
			if t < 0.3: _gira(dt, Iso5Ajustes.CONG_GIRA)
			if not _pego and t >= CIERRA:
				_pego = true; j.sacude(2.0); j.son.toca("golpe", 0.7, pos, -0.3)
				if _alcanza(0.5, Iso5Ajustes.CONG_LLEGA + 0.2) and T.alcanzable(): T.lo_agarra(self); return
			if _termino(): _descansa(); _espera += 0.5 # le erró: queda estirado
		"tiene": T.pos = T.pos.lerp(pos + mira * 1.75, minf(1.0, dt * 5.0))
		"suelta":
			if fmod(t, 0.3) < dt: j.sacude(1.4); _verde(position + Vector3(randf_range(-1, 1), 0.6, randf_range(-1, 1)), 5)
			if _termino():
				pegados = false; _sin_pegados(); j.son.toca("revienta", 0.8, pos, -0.3); var i := 0
				for k in Iso5Ajustes.SUELTO: var d := Iso5Desprendido.new(); j.vp.add_child(d); var p := mira.rotated([2.0, -2.0, -0.9][i]); d.pone(j, k, j.mundo.saca(pos + p * 1.5, 0.3), "sueltos"); d.mira = mira; j.poseidos.append(d); sueltos.append(d); i += 1
				_espera = 2.2; _a("quieto")
		"grita": if _termino(): j.hud.cartel("TIRALE A LO VERDE"); _a("quieto")
		"duele": if _termino(): _a("quieto")
func _descansa() -> void: _espera = randf_range(Iso5Ajustes.CONG_PAUSA.x, Iso5Ajustes.CONG_PAUSA.y) + (Iso5Ajustes.CONG_ACOMPANADO if sueltos.any(func(d): return is_instance_valid(d) and d.vivo()) else 0.0); _a("quieto")
func agarra() -> void: _a("tiene"); j.son.toca("ente-ruge", 0.5, pos, 0.1); j.son.toca("agarra", 0.8, pos)
func suelta(_d: Vector2) -> void: if estado == "tiene": _espera = Iso5Ajustes.CONG_PAUSA.y; _a("duele")

func _verde(p: Vector3, n: int) -> void: j.chispas.salta(p, n, Color("5ae08a"), 2.6, Vector3.UP * 0.6, 1.2, 1.8)
func _donde(g: String) -> Vector3: var p: Vector3 = _verdes[g]; return global_transform * Vector3(p.x, p.y, -p.z)
func pega(danio: float, desde: Vector2, _fuerte := false, bala := false) -> void:
	if not vivo() or not activo: return
	brilla(0.6); j.despues(0.06, brilla.bind(0.0)); var de_frente := mira.dot(desde) < 0.15; var vivos := GRUPOS.filter(func(g): return le_queda[g] > 0.0); if vivos.is_empty(): return
	var lado := Vector2(-desde.y, desde.x); var g: String = vivos[0]; var m := 1e9
	for q in vivos: var p := _donde(q); var k := absf((Vector2(p.x, p.z) - j.tomero.pos).dot(lado)) + absf(p.y - 1.2) * 0.3; if k < m: m = k; g = q
	if not de_frente: danio *= Iso5Ajustes.CONG_ESPALDA
	var p := _donde(g); j.son.toca("impacto" if bala else "golpe", 0.8, pos)
	if de_frente: _verde(p, 9)
	j.chispas.salta(p, 6, Color("7a1616"), 2.4, Vector3(-desde.x, 0.4, -desde.y), 6.0, 1.7); var antes: float = le_queda[g]; le_queda[g] = maxf(0.0, antes - danio); vida = le_queda.values().reduce(func(a, b): return a + b, 0.0)
	if le_queda[g] <= 0.0:
		if _nod.has(g): _nod[g].visible = false
		_verde(p, 26); j.son.toca("revienta", 0.9, pos, -0.2); j.sacude(2.0); _empuje = desde * 1.6
		if vida <= 0.0: _se_muere(); return
		j.son.toca("ente-ruge", 0.6, pos)
		if estado in ["quieto", "camina", "grita", "agarra"] or estado == "mazazo" and t < MAZAZO.x - 0.1: _a("duele")
func _se_muere() -> void:
	if estado == "tiene": j.tomero.lo_soltaron(self)
	estado = "muerto"; activo = false; t = 0.0; anima("muere", 1.0, 0.1, true); j.son.toca("ente-muere", 1.0, pos, -0.2); j.despues(1.15, func(): j.son.toca("golpe", 1.0, pos, -0.5); j.sacude(7.0))
	for d in sueltos: if is_instance_valid(d): j.despues(randf_range(0.4, 1.4), d.cae) # sin él no andan
	cayo.emit()
