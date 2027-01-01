class_name IsoMDron
extends Iso5Poseido
## Un dron adentro de la nave: flota, da vueltas alrededor del que ve, avisa con el ojo rojo y una raya y tira algo que se puede esquivar. A veces baja y agarra. El que ronda entre los tubos no pelea: busca con su luz.

var alto := 0.0
var ojo := Color(1.0, 0.62, 0.24)
var ronda: Array[Vector2] = [] ## por dónde pasa el que busca
var visto := 0.0
var cual_mira: Variant = null ## el que lo distrae
var _k := 0
var _n: Node3D
var _va := Vector2.ZERO
var _cada := 1.6
var _apunto := Vector2.RIGHT
var _cayo := 0.0
var _suena := 0.0

func nace(juego: Node, p: Vector2, m := Vector2.LEFT, desde := 0.2) -> void:
	j = juego; tipo = "dron"; ficha = IsoMAjustes.DRON; vida = ficha.vida; ancho = 0.42; pos = p; mira = m; alto = desde; estado = "nace"; blanco = j.tomero; _cada = randf_range(0.9, 2.0); _lado = [-1.0, 1.0].pick_random()
	_n = load("res://iso_nodriza/modelos/dron.glb").instantiate(); _n.scale = Vector3.ONE * 0.54; add_child(_n)
	for q: MeshInstance3D in _n.find_children("*", "MeshInstance3D"): q.material_override = Iso5Cuerpo._mat; q.layers = 3; q.extra_cull_margin = 2.0; mallas.append(q)
	position = Vector3(p.x, alto, p.y); encara(m); _ojo(ojo, 0.9); j.son.toca("dron-ve", 0.4, pos)
func _ojo(c: Color, f: float) -> void: for m in mallas: m.set_instance_shader_parameter("luz_ojos", c); m.set_instance_shader_parameter("ojos", f)
func vivo() -> bool: return not estado in ["muerto", "cae"]
func parado() -> bool: return estado in ["busca", "avisa", "dolor", "agarra", "ronda"]
func manso() -> bool: return estado in ["nace", "ronda"]
func signo() -> String: return "?" if estado == "ronda" and visto > 0.15 else ""
func oye(donde: Vector2, radio: float, _dt: float) -> void: if estado == "ronda" and radio > 3.0 and pos.distance_to(donde) < radio: cual_mira = donde
func suelta(d: Vector2) -> void: estado = "dolor"; t = 0.0; _empuje = d * 6.0
func agarra() -> void: estado = "agarra"; t = 0.0; j.son.toca("agarra", 0.7, pos)

func avanza(dt: float) -> void:
	t += dt; _piensa -= dt; if _piensa <= 0.0 or not is_instance_valid(blanco): _piensa = 0.7; blanco = j.presa(self)
	var D := IsoMAjustes.DRON; var o: Vector2 = blanco.pos; var d := o - pos; var l := maxf(d.length(), 0.01); var meta: float = D.alto; var q := Vector2.ZERO
	_suena -= dt; if _suena <= 0.0 and vivo(): _suena = randf_range(2.0, 4.0); j.son.toca("dron", 0.22, pos, 0.3)
	match estado:
		"nace": if t > 0.9: estado = "busca"; t = 0.0
		"ronda": _ronda(dt); return
		"busca":
			mira = mira.slerp(d / l, minf(1.0, dt * 4.0)); var ve: bool = j.mundo.corta(pos, o, 1.4) > 0.98; _cada -= dt
			if not ve: q = (j.mundo.camino(pos, o, self) - pos).normalized() * D.vel
			else:
				var r: float = D.lejos + sin(t * 0.7 + _lado) * 0.8; q = d / l * clampf((l - r) * 1.4, -D.vel, D.vel) + Vector2(-d.y, d.x) / l * _lado * D.vel * 0.55; if randf() < dt * 0.3: _lado = -_lado
				if _cada <= 0.0 and blanco.alcanzable() and not j.historia.quieta() and j.poseidos.filter(func(z): return z is IsoMDron and z.estado in ["avisa", "baja"]).size() < 2: _avisa(d / l, l)
			for z: Iso5Poseido in j.poseidos: if z != self and z is IsoMDron and z.vivo(): var e := pos - z.pos; var f := e.length(); if f < 1.6 and f > 0.01: q += e / f * (1.6 - f) * 2.4
		"avisa":
			q = Vector2.ZERO; if t < D.avisa * 0.6: _apunto = d / l
			mira = mira.slerp(_apunto, minf(1.0, dt * 9.0)); _ojo(Color(1.0, 0.18, 0.08), 0.8 + t)
			if t > D.avisa: _tira()
		"baja": # se tira a agarrar
			q = _apunto * 7.5; meta = 0.85; if l < 0.75 and blanco.alcanzable(): _llega()
			elif t > 0.85: estado = "busca"; t = 0.0
		"agarra": pos = pos.lerp(j.tomero.pos + (pos - j.tomero.pos).normalized() * 0.55, minf(1.0, dt * 10.0)); meta = 1.15; mira = (j.tomero.pos - pos).normalized(); _ojo(Color(1.0, 0.18, 0.08), 1.2)
		"dolor": if t > 0.35: estado = "busca"; t = 0.0
		"cae":
			_cayo += dt * 11.0; alto -= _cayo * dt; _n.rotation.x += dt * 5.0 * _lado; _n.rotation.z -= dt * 2.0; if randf() < dt * 20.0: j.chispas.salta(position, 1, Color("ffb050"), 2.0)
			if alto <= 0.32: alto = 0.32; estado = "muerto"; t = 0.0; j.son.toca("revienta", 0.55, pos); j.sacude(2.0); j.chispas.salta(position, 22, Color("ffb050"), 4.5, Vector3.UP, 0.7, 1.8); j.chispas.salta(position, 10, Color("4a4440"), 1.4, Vector3.UP, 1.4, 3.0, -0.4); j.destello(position, Color(2.4, 1.3, 0.4), 5.0, 0.35)
		"muerto": if t > 9.0: j.poseidos.erase(self); queue_free(); return
	if vivo():
		_va = _va.move_toward(q, dt * (30.0 if estado == "baja" else 7.0)); pos = j.mundo.saca(pos + (_va + _empuje) * dt, 0.42); alto = move_toward(alto, meta + sin(j.mundo.reloj * 2.2 + _lado) * 0.09, dt * (2.4 if estado == "baja" else 1.5)); _n.rotation.z = lerpf(_n.rotation.z, -_va.dot(mira) * 0.05, dt * 5.0); _n.rotation.x = lerpf(_n.rotation.x, _va.cross(mira) * -0.06, dt * 5.0)
	_empuje = _empuje.move_toward(Vector2.ZERO, dt * 12.0); position = Vector3(pos.x, alto, pos.y); encara(mira)
func _avisa(d: Vector2, l: float) -> void:
	_apunto = d; t = 0.0; j.son.toca("dron-ve", 0.5, pos, 0.4); if blanco == j.tomero and l < 4.6 and randf() < IsoMAjustes.DRON.agarra * 2.0: estado = "baja"; _ojo(Color(1.0, 0.18, 0.08), 1.6); _cada = randf_range(2.4, 3.6); return
	estado = "avisa"; j.balas.avisa(pos + d * 0.6, pos + d * (l + 1.0), IsoMAjustes.DRON.avisa)
func _tira() -> void:
	estado = "busca"; t = 0.0; _cada = randf_range(IsoMAjustes.DRON.cada.x, IsoMAjustes.DRON.cada.y); _ojo(ojo, 0.9); j.son.toca("dispara-dron", 0.6, pos); _empuje = -_apunto * 1.6; var b := Vector3(pos.x + _apunto.x * 0.7, alto - 0.1, pos.y + _apunto.y * 0.7); j.destello(b, Color(2.0, 0.9, 0.3), 3.5, 0.12); j.balas.tira(b, _apunto * IsoMAjustes.DRON.bala, false)
func _llega() -> void:
	if blanco != j.tomero: blanco.sufre(_apunto); estado = "busca"; t = 0.0; return
	if j.tomero._agarra == null: j.tomero.lo_agarra(self)
	else: estado = "busca"; t = 0.0

## El que ronda: va y viene, y alumbra adelante. Agachado y detrás de un tubo no se lo ve.
func _ronda(dt: float) -> void:
	var T: Iso5Tomero = j.tomero; var a: Vector2 = cual_mira if cual_mira != null else ronda[_k]; var h: Vector2 = j.mundo.camino(pos, a, self) - pos; if pos.distance_to(a) < 0.8 or t > 11.0: t = 0.0; cual_mira = null; _k = (_k + 1) % ronda.size()
	var frena := 0.15 if visto > 0.1 else 1.0; mira = mira.slerp(h.normalized() if visto < 0.1 else (T.pos - pos).normalized(), minf(1.0, dt * (1.8 if visto < 0.1 else 2.6))); _va = _va.move_toward(h.normalized() * IsoMAjustes.RONDA_VEL * frena, dt * 2.0); pos = j.mundo.saca(pos + _va * dt, 0.4)
	var d := T.pos - pos; var l := d.length(); var hasta: float = IsoMAjustes.RONDA_VE * (0.62 if T.agachado else 1.0); var ve: bool = not j.historia.quieta() and (l < 1.0 or l < hasta and absf(angle_difference(mira.angle(), d.angle())) < IsoMAjustes.RONDA_ABRE) and j.mundo.corta(pos, T.pos, 0.75 if T.agachado else 1.5) > 0.98
	visto = clampf(visto + dt * (1.0 / IsoMAjustes.RONDA_TARDA * (2.0 if l < 2.5 else 1.0) if ve else -0.7), 0.0, 1.0); _ojo(ojo.lerp(Color(1.0, 0.16, 0.08), visto), 0.9 + visto); alto = move_toward(alto, 1.75, dt); position = Vector3(pos.x, alto + sin(j.mundo.reloj * 2.0) * 0.08, pos.y); encara(mira)
	alerta = visto; if visto < 1.0: return
	if T != j.des: descubre(); return
	estado = "avisa"; t = 0.0; visto = 0.0; j.son.toca("dron-ve", 0.8); j.historia.la_vio(self)
## Deja de rondar y pelea. Los otros que rondan cerca se enteran.
func descubre() -> void:
	estado = "busca"; t = 0.0; visto = 0.0; alerta = 0.0; _cada = 1.1; blanco = j.tomero; j.son.toca("dron-ve", 0.8, pos)
	for z: Iso5Poseido in j.poseidos: if z is IsoMDron and z.estado == "ronda" and z.pos.distance_to(pos) < IsoMAjustes.RONDA_AVISA: var d: IsoMDron = z; j.despues(0.9, func() -> void: if is_instance_valid(d) and d.estado == "ronda": d.descubre())

func pega(danio: float, desde: Vector2, fuerte := false, _bala := false) -> void:
	if not vivo(): return
	if estado == "agarra": j.tomero.lo_soltaron(self); estado = "dolor"; t = 0.0
	if estado == "ronda" and j.tomero != j.des: descubre()
	vida -= danio; brilla(1.0); j.despues(0.06, brilla.bind(0.0)); j.son.toca("impacto", 0.5, pos, 0.5); j.chispas.salta(position, 8, Color("ffc060"), 3.4, Vector3(desde.x, 0.4, desde.y), 0.4, 1.4); _empuje = desde * (4.0 if fuerte else 2.0)
	if vida <= 0.0: estado = "cae"; t = 0.0; _cayo = 0.0; _ojo(ojo, 0.0); j.son.toca("dron-cae", 0.7, pos); j.murio(self)
	elif estado in ["avisa", "baja"] and (fuerte or danio > 5.0): estado = "dolor"; t = 0.0; _ojo(ojo, 0.9)
