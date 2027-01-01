class_name Iso7Dron
extends Iso6Poseido
## Un dron que pelea. Da vueltas alrededor del que eligió; para atacar se queda quieto, lo busca con la luz roja y descarga adonde quedó la luz (se esquiva corriéndose), o se tira encima, y ahí abajo le llega la barreta.
## Es un Iso6Poseido para que las armas, la mira y la gente que pelea lo traten como a cualquier enemigo.
## estado: llega, ronda, apunta, baja, sube, muerto; o quieto (el que se lleva a Josefa, que lo mueve la historia).

var alto := 14.0 ## sobre el suelo
var foco := Vector2.ZERO ## dónde da la luz
var _giro := 0.0
var _para := 1.0
var _malla: MeshInstance3D
var _cuerpo: Node3D
var _luz: SpotLight3D
var _cae := 0.0
var _rojo := 0.0
var _f := 0.0
var _humo := 0.0

func pone(juego: Node, _cual: String, p: Vector2, g: String) -> void:
	set_meta("fierro", true); j = juego; tipo = "dron"; ficha = {"vida": Iso7Ajustes.DRON_VIDA, "vel": 3.0, "corre": 3.0}; vida = ficha.vida; pos = p; foco = p; grupo = g; ancho = 0.55; estado = "llega"; _f = randf() * 9.0; _giro = randf() * TAU; _para = [-1.0, 1.0].pick_random()
	_cuerpo = load("res://iso_cap7/modelos/dron.glb").instantiate(); add_child(_cuerpo); _cuerpo.scale = Vector3.ONE * 0.82; _malla = _cuerpo.find_children("*", "MeshInstance3D")[0]; var m := ShaderMaterial.new(); m.shader = load("res://iso_cap7/shaders/dron.gdshader"); _malla.material_override = m; _malla.extra_cull_margin = 2.0; _malla.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mallas.append(_malla)
	_luz = SpotLight3D.new(); _luz.spot_range = 9.0; _luz.spot_angle = 16.0; _luz.spot_attenuation = 0.5; _luz.spot_angle_attenuation = 0.6; add_child(_luz); blanco = j.josefa; _espera_t = randf_range(1.2, 2.6); _ubica(0.0)
var _espera_t := 2.0
func vivo() -> bool: return estado != "muerto"
func parado() -> bool: return false
func manso() -> bool: return estado in ["llega", "quieto"]
func signo() -> String: return ""
func oye(_donde: Vector2, _radio: float, _dt: float) -> void: pass
func escucha(_d: Vector2, _c: Array[Vector2] = [], _t0 := 0.0) -> void: pass
func suelta(d: Vector2) -> void: _empuje = d * 5.0
func viene() -> void: pass
func _elige_a() -> void:
	var l: Array = j.amigos().filter(func(q): return q.visible and q.pos.distance_to(pos) < 16.0); blanco = j.josefa if l.is_empty() or randf() < Iso7Ajustes.DRON_A_ELLA else l.pick_random()

func avanza(dt: float) -> void:
	t += dt; _f += dt; if not is_instance_valid(blanco): blanco = j.josefa
	var o: Vector2 = blanco.pos; pos += _empuje * dt; _empuje = _empuje.move_toward(Vector2.ZERO, 9.0 * dt); var rojo := 0.0
	match estado:
		"llega": alto = move_toward(alto, Iso7Ajustes.DRON_ALTO, dt * 6.0); foco = foco.lerp(o, minf(1.0, dt * 2.0)); if alto <= Iso7Ajustes.DRON_ALTO: estado = "ronda"; t = 0.0
		"ronda":
			alto = move_toward(alto, Iso7Ajustes.DRON_ALTO, dt * 3.0); _giro += _para * dt * Iso7Ajustes.DRON_VEL / Iso7Ajustes.DRON_RADIO; var va := o + Vector2.from_angle(_giro) * Iso7Ajustes.DRON_RADIO * (0.85 + 0.2 * sin(_f * 0.9))
			for z: Iso6Poseido in j.poseidos: if z != self and z.vivo(): var e := pos - z.pos; if e.length() < 2.4 and e.length() > 0.01: va += e.normalized() * 2.0
			pos = pos.move_toward(va, Iso7Ajustes.DRON_VEL * 1.35 * dt); foco = foco.lerp(o, minf(1.0, dt * 1.6)); _espera_t -= dt
			if _espera_t <= 0.0 and blanco.alcanzable() and pos.distance_to(o) < 8.5 and not j.poseidos.any(func(z): return z != self and z.estado in ["apunta", "baja"] and z.blanco == blanco): t = 0.0; estado = "apunta"; j.son.toca("dron-ve", 0.55, pos); set_meta("rayo", randf() < 0.6)
			elif _espera_t < -2.0: _elige_a(); _espera_t = 0.4
		"apunta": # avisa: la luz se pone roja y lo sigue cada vez más despacio
			rojo = 1.0; foco = foco.lerp(o, minf(1.0, dt * lerpf(7.0, 0.8, minf(1.0, t / Iso7Ajustes.DRON_APUNTA))))
			if t > Iso7Ajustes.DRON_APUNTA:
				if get_meta("rayo"): _rayo(); estado = "sube"
				else: estado = "baja"; j.son.toca("aire", 0.7, pos)
				t = 0.0
		"baja":
			rojo = 1.0; alto = move_toward(alto, 1.5, dt * 5.0); pos = pos.move_toward(foco, Iso7Ajustes.DRON_BAJA * dt)
			if pos.distance_to(o) < 1.05 and alto < 2.3: _lastima(); estado = "sube"; t = -0.5
			elif pos.distance_to(foco) < 0.1 and alto < 1.7: estado = "sube"; t = -1.1 # erró: se queda abajo un momento
		"sube": if t > 0.0: alto = move_toward(alto, Iso7Ajustes.DRON_ALTO, dt * 2.6); foco = foco.lerp(o, minf(1.0, dt)); if t > 0.7: estado = "ronda"; t = 0.0; _elige_a(); _espera_t = randf_range(Iso7Ajustes.DRON_CADA.x, Iso7Ajustes.DRON_CADA.y)
		"muerto":
			if alto > 0.55: _cae += 13.0 * dt; alto -= _cae * dt; _cuerpo.rotation.x += dt * 2.4 * _para; if alto <= 0.55: alto = 0.55; j.son.toca("choque", 0.55, pos); j.sacude(3.0); j.chispas.salta(position, 22, Color("ffb060"), 4.0, Vector3.UP, 0.6, 1.5)
			_humo -= dt; if _humo <= 0.0 and t < 14.0: _humo = 0.16; j.chispas.salta(position + Vector3(0, 0.4, 0), 1, Color(0.38, 0.40, 0.46), 0.7, Vector3.UP, 1.2, 1.8, -0.6); if randf() < 0.1: j.chispas.salta(position, 4, Color("9fd8ff"), 2.2, Vector3.UP, 0.25, 1.2)
	_rojo = move_toward(_rojo, rojo, dt * 5.0); if estado != "muerto" and estado != "quieto": pos = j.mundo.saca(pos, 0.4) if alto < 2.0 else pos
	_ubica(dt); if vivo(): j.son.sigue("dron", 0.4 * clampf(1.3 - j.josefa.pos.distance_to(pos) / 24.0, 0.0, 1.0))
func _ubica(dt: float) -> void:
	position = Vector3(pos.x, j.mundo.alto(pos.x, pos.y) + alto + (sin(_f * 2.1) * 0.12 if vivo() else 0.0), pos.y); var d := foco - pos
	if vivo() and d.length() > 0.2: mira = mira.slerp(d.normalized(), minf(1.0, dt * 6.0)); encara(mira); _cuerpo.rotation.z = lerpf(_cuerpo.rotation.z, -0.75 if estado == "baja" else -0.2, minf(1.0, dt * 6.0))
	var f := Vector3(foco.x, j.mundo.alto(foco.x, foco.y), foco.y); if vivo() and f.distance_to(position) > 0.3: _luz.look_at(f, Vector3(0.3, 0, 1).normalized())
	_luz.light_color = Color("cfe4ff").lerp(Color("ff3a20"), _rojo); _luz.light_energy = 0.0 if not vivo() else lerpf(3.2, 9.0, _rojo); _malla.set_instance_shader_parameter("rojo", _rojo); _malla.set_instance_shader_parameter("apagado", 0.0 if vivo() else 1.0)
func _rayo() -> void:
	var p := Vector3(foco.x, j.mundo.alto(foco.x, foco.y) + 0.1, foco.y); j.son.toca("chispa", 0.8, pos); j.fogonazo(p + Vector3(0, 0.8, 0)); var a := position
	for i in 5: var b := position.lerp(p, (i + 1) / 5.0) + (Vector3(randf_range(-0.3, 0.3), 0, randf_range(-0.3, 0.3)) if i < 4 else Vector3.ZERO); _linea(a, b); a = b
	j.chispas.salta(p, 14, Color("ffb080"), 3.4, Vector3.UP, 0.35, 1.5); if blanco.pos.distance_to(foco) < Iso7Ajustes.DRON_ACIERTA: _lastima()
func _linea(a: Vector3, b: Vector3) -> void: var n := int(a.distance_to(b) / 0.09); for i in n: j.chispas.salta(a.lerp(b, float(i) / n), 1, Color("fff0e0"), 0.02, Vector3.UP, 0.13, 1.7, 0.0)
func _lastima() -> void:
	if not blanco.alcanzable(): return
	if blanco != j.josefa: blanco.manotazo(self); return
	var J: Iso6Josefa = j.josefa; J._hiere(1); if J.estado != "muerto": J._pone("dolor", "golpeada"); J._intocable = 1.5; J._empuje = (J.pos - pos).normalized() * 3.0
func pega(danio: float, desde: Vector2, _fuerte := false, bala := false) -> void:
	if not vivo() or estado == "quieto" or not bala and alto > Iso7Ajustes.DRON_ALCANCE_MANO: return
	vida -= danio; brilla(1.0); j.despues(0.07, brilla.bind(0.0)); _empuje = desde * 3.0; j.son.toca("impacto" if bala else "golpe", 0.8, pos); j.chispas.salta(position, 12, Color("ffd090"), 4.5, Vector3(desde.x, 0.4, desde.y), 0.3, 1.4)
	if vida <= 0.0: estado = "muerto"; t = 0.0; _cae = 0.0; j.son.toca("dron-cae", 0.9, pos); j.murio(self)
	elif estado == "apunta" and danio > 3.0: estado = "sube"; t = 0.0 # un buen tiro le corta el ataque
