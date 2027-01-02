class_name Iso5Forense
extends Iso5Poseido
## El jefe de la morgue: el forense, mutado (pedido de Cris, 01/01/2027: "algo así como un forense mutante", sin lámparas ni nada extra). Lo que lo lastima es la boca que se le abrió en el pecho:
## aguanta cinco tandas y en cada una se dobla; por la espalda casi no siente. El mazazo del brazo enorme pasa por arriba si Tomero está agachado, y la garra al ras del piso lo agarra y lo acerca a la boca.
## Con poco más de la mitad de la vida ruge y se pone más rápido. Los que atacan con él salen de los cajones (historia_hospital.gd).

const TANDAS := 5
const MAZAZO := Vector2(0.70, 0.98) ## entre qué segundos barre
const CIERRA := 0.5 ## cuándo se cierra la garra al ras del piso

var activo := false
var rabia := false ## ya rugió: desde ahí descansa menos y camina más rápido
var _espera := 1.0
var _ataques := 0
var _pecho: MeshInstance3D ## lo que late adentro de la boca
var _pie := -1
var _aviso := false
var _al_frente := Iso5Ajustes.FORENSE_FRENTE
signal cayo

func pone(juego: Node, _cual: String, p: Vector2, _g: String) -> void:
	j = juego; tipo = "jefe"; pos = p; grupo = "jefe"; mira = Vector2.LEFT; ancho = 0.85; estado = "quieto"; sabe = true; vida = Iso5Ajustes.FORENSE_TANDA * TANDAS
	carga("jefe", ["quieto", "camina", "tiene"]); anima("quieto")
	for m in mallas: if String(m.name) == "nod_pecho": _pecho = m
	position = Vector3(p.x, 0, p.y); encara(_cara())
func vivo() -> bool: return estado != "muerto"
func parado() -> bool: return false
func oye(_a: Vector2, _r: float, _d: float) -> void: pass
func signo() -> String: return ""
func queda() -> float: return clampf(vida / (Iso5Ajustes.FORENSE_TANDA * TANDAS), 0.0, 1.0)
## Tirado en el piso, si ya se lo mató.
func yace() -> void:
	estado = "muerto"; activo = false; _brasa(0.0)
	anima("muere"); ap.advance(20.0)
func _brasa(x: float) -> void: if _pecho: _pecho.set_instance_shader_parameter("brasa", x)
func empieza() -> void:
	activo = true; _espera = 1.2; _a("grita"); grita(j.son, pos); j.sacude(4.0)
func _a(m: String, vel := 1.0) -> void: estado = m; t = 0.0; _pego = false; anima(m, vel, 0.12, true)
func _termino() -> bool: return t >= dura(estado)
func _agachado() -> bool: return j.tomero.agachado and not j.tomero.apunta
func _alcanza(ang: float, r := Iso5Ajustes.FORENSE_LLEGA) -> bool: var d: Vector2 = j.tomero.pos - pos; return d.length() < r and absf(angle_difference(mira.angle(), d.angle())) < ang

func avanza(dt: float) -> void:
	t += dt; if vivo(): _actua(dt)
	_al_frente = move_toward(_al_frente, 0.2 if estado in ["mazazo", "agarra", "tiene"] else Iso5Ajustes.FORENSE_FRENTE, dt * 2.0)
	pos = j.mundo.saca(pos + _empuje * dt, 0.3); _empuje = _empuje.move_toward(Vector2.ZERO, 6.0 * dt); position = Vector3(pos.x, 0, pos.y); encara(_cara())
	ap.advance(dt); if vivo(): _brasa(0.62 + 0.25 * sin(j.mundo.reloj * (9.0 if rabia else 5.0)))
## Hacia dónde se lo dibuja: un poco girado a la cámara, para que se le vea la boca del pecho. Cuando pega va derecho.
func _cara() -> Vector2: var c: Vector3 = j.cam.global_basis.z; return mira.rotated(clampf(angle_difference(mira.angle(), Vector2(c.x, c.z).angle()), -_al_frente, _al_frente))
func _gira(dt: float, vel: float) -> void: mira = Vector2.from_angle(rotate_toward(mira.angle(), (j.tomero.pos - pos).angle(), dt * vel))

func _actua(dt: float) -> void:
	var T: Iso5Tomero = j.tomero; var l := pos.distance_to(T.pos)
	match estado:
		"quieto", "camina":
			if not activo: return
			_espera -= dt; _gira(dt, Iso5Ajustes.FORENSE_GIRA)
			if not rabia and queda() <= Iso5Ajustes.FORENSE_RABIA and _espera < 0.6: rabia = true; _a("suelta"); j.despues(0.4, func(): j.son.toca("ente-ruge", 1.0, pos, -0.28); j.sacude(5.0)); return
			if _espera <= 0.0 and _alcanza(0.6, Iso5Ajustes.FORENSE_LLEGA + 0.1) and T.estado != "muerto":
				_ataques += 1; var baja := _ataques % 3 == 0 or _ataques > 2 and _agachado() and randf() < 0.6
				_a("agarra" if baja else "mazazo"); j.son.toca("arrastre" if baja else "monstruo", 0.8, pos, -0.2)
				if not baja and not _aviso: _aviso = true; j.hud.cartel("LEVANTA EL BRAZO: ¡AGACHATE!")
				return
			if l > Iso5Ajustes.FORENSE_LLEGA - 0.6 or absf(angle_difference(mira.angle(), (T.pos - pos).angle())) > 0.5:
				var paso: float = lerpf(Iso5Ajustes.FORENSE_PASO, Iso5Ajustes.FORENSE_APURA, smoothstep(4.0, 6.0, l)) * (Iso5Ajustes.FORENSE_APURO if rabia else 1.0)
				if estado != "camina": _a("camina")
				ap.speed_scale = paso / Iso5Ajustes.FORENSE_PASO
				if l > Iso5Ajustes.FORENSE_LLEGA - 0.6: pos = j.mundo.saca(pos + (j.mundo.camino(pos, T.pos, self) - pos).normalized() * paso * dt, 0.3)
				var pie := int(t * paso / Iso5Ajustes.FORENSE_PASO / 0.89); if pie != _pie: _pie = pie; j.son.toca("ente-pasos", 0.7, pos, -0.2); j.sacude(1.0)
			elif estado != "quieto": _a("quieto")
		"mazazo":
			if t < 0.45: _gira(dt, Iso5Ajustes.FORENSE_GIRA)
			if not _pego and t >= MAZAZO.x and t <= MAZAZO.y and _alcanza(1.2) and not _agachado() and T.alcanzable(): _pego = true; T.revolea(Iso5Ajustes.FORENSE_MAZAZO, (T.pos - pos).normalized() * Iso5Ajustes.FORENSE_REVOLEA); j.son.toca("golpe", 1.0, pos, -0.4); j.sacude(5.0)
			if t >= MAZAZO.x and _pie != 700: _pie = 700; j.son.toca("aire", 1.0, pos, -0.5)
			if _termino(): _descansa()
		"agarra":
			if t < 0.3: _gira(dt, Iso5Ajustes.FORENSE_GIRA)
			if not _pego and t >= CIERRA:
				_pego = true; j.sacude(2.0); j.son.toca("golpe", 0.7, pos, -0.3)
				if _alcanza(0.5, Iso5Ajustes.FORENSE_LLEGA + 0.2) and T.alcanzable(): T.lo_agarra(self); return
			if _termino(): _descansa(); _espera += 0.5 # le erró: queda estirado
		"tiene": T.pos = T.pos.lerp(pos + mira * 1.75, minf(1.0, dt * 5.0))
		"suelta": if _termino(): _espera = 0.5; _a("quieto")
		"grita": if _termino(): j.hud.cartel("TIRALE A LA BOCA DEL PECHO"); _a("quieto")
		"duele": if _termino(): _a("quieto")
func _descansa() -> void: _espera = randf_range(Iso5Ajustes.FORENSE_PAUSA.x, Iso5Ajustes.FORENSE_PAUSA.y) * (Iso5Ajustes.FORENSE_SIN_PAUSA if rabia else 1.0); _a("quieto")
func agarra() -> void: _a("tiene"); j.son.toca("ente-ruge", 0.5, pos, 0.1); j.son.toca("agarra", 0.8, pos)
func suelta(_d: Vector2) -> void: if estado == "tiene": _espera = Iso5Ajustes.FORENSE_PAUSA.y; _a("duele")

func _donde() -> Vector3: return position + Vector3(mira.x * 0.45, 2.1, mira.y * 0.45)
func pega(danio: float, desde: Vector2, _fuerte := false, bala := false) -> void:
	if not vivo() or not activo: return
	brilla(0.6); j.despues(0.06, brilla.bind(0.0)); var de_frente := mira.dot(desde) < 0.15; var p := _donde() if de_frente else position + Vector3(-desde.x * 0.5, 1.9, -desde.y * 0.5)
	if not de_frente: danio *= Iso5Ajustes.FORENSE_ESPALDA
	j.son.toca("impacto" if bala else "golpe", 0.8, pos); j.chispas.salta(p, 14 if de_frente else 6, Color("8a1414"), 2.6, Vector3(-desde.x, 0.5, -desde.y), 6.0, 1.8)
	var tanda := ceili(vida / Iso5Ajustes.FORENSE_TANDA); vida = maxf(0.0, vida - danio); if ceili(vida / Iso5Ajustes.FORENSE_TANDA) == tanda: return
	j.chispas.salta(p, 30, Color("a01a14"), 3.2, Vector3(-desde.x, 0.8, -desde.y), 6.0, 2.0); j.son.toca("revienta", 0.9, pos, -0.2); j.sacude(2.0); _empuje = desde * 1.6
	if vida <= 0.0: _se_muere(); return
	j.son.toca("ente-ruge", 0.6, pos)
	if estado in ["quieto", "camina", "grita", "agarra"] or estado == "mazazo" and t < MAZAZO.x - 0.1: _a("duele")
func _se_muere() -> void:
	if estado == "tiene": j.tomero.lo_soltaron(self)
	estado = "muerto"; activo = false; t = 0.0; _brasa(0.0); anima("muere", 1.0, 0.1, true); j.son.toca("ente-muere", 1.0, pos, -0.2); j.despues(1.15, func(): j.son.toca("golpe", 1.0, pos, -0.5); j.sacude(7.0))
	cayo.emit()
## Su grito: el de la cinemática y el de cuando empieza la pelea.
static func grita(son: Iso5Sonidos, donde: Variant = null) -> void: son.toca("ente-ruge", 1.0, donde, -0.28); son.toca("grito-mujer", 0.5, donde, -0.2); son.toca("grito-hombre", 0.6, donde, -0.25)
