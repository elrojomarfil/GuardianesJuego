class_name IsoEMasa
extends IsoECarne
## Lo que vive en el ascensor de la planta baja, como en el juego publicado: un cuerpo metido en la cabina y tres tentáculos. Uno se lleva a Espe: primero hay que cortárselo y recién después se le puede hacer daño al cuerpo.
## Al morir tiembla todo, y un tentáculo se lleva puesta la columna de la entrada.

signal paso_algo(que: String) ## pelea, libre, muere, columna, muerto
const BOCA := Vector3(9.95, 0.95, 1.98)
const COLUMNA := Vector2(1.35, 3.75)
var brazos: Array[IsoETentaculo] = []
var quedan: Array = [Vector2(7.6, 4.6), Vector2(8.4, 3.0), Vector2(11.4, 4.4)]
var libre := false
var columna := 0.0 ## cuánto cayó, de 0 a 1
var reloj := 0.0
var _cuerpo: MeshInstance3D
var _ojos: MeshInstance3D
var _labio: Array = []
var _grita := 0.0
var _dreno := 0.0
var _rumor := 0.0
var _aviso := 0.0
var _cayo := false

func arma_() -> void:
	for i in 3: var q := IsoETentaculo.new(); j.vp.add_child(q); brazos.append(q)
	brazos[0].arma_(self, true, 0.0); brazos[1].arma_(self, false, -1.0); brazos[2].arma_(self, false, 1.0)
	var R := RandomNumberGenerator.new(); R.seed = 11; var v := PackedVector3Array(); var n := PackedVector3Array(); var c := PackedColorArray(); var tonos := [Color("5a2034"), Color("6e2c42"), Color("4a182a"), Color("7c3850")]
	bola(v, n, c, Vector3(0, .95, -.35), Vector3(.56, 1.0, .5), tonos[0], .12, 9, 12)
	for i in 17:
		var y := R.randf_range(.12, 1.85); var x := R.randf_range(-.38, .38); if absf(y - .92) < .36 and absf(x) < .26: continue
		bola(v, n, c, Vector3(x, y, R.randf_range(-.02, .16)), Vector3.ONE * R.randf_range(.12, .25), tonos[i % 4], .2)
	bola(v, n, c, Vector3(0, .92, .08), Vector3(.24, .27, .14), Color("12040a"))
	for i in 12: var g := TAU * i / 12.0; bola(v, n, c, Vector3(cos(g) * .21, .92 + sin(g) * .24, .2), Vector3(.026, .05, .05), Color("d8ccb0"), 0.0, 3, 5) # los dientes, en ronda
	_cuerpo = _malla_nueva(); _cuerpo.mesh = junta(v, n, c); v = PackedVector3Array(); n = PackedVector3Array(); c = PackedColorArray()
	for o: Array in [[-.3, 1.62, .24, .07], [.12, 1.72, .22, .055], [.34, 1.38, .22, .06], [-.42, 1.18, .2, .045], [.4, .7, .24, .05], [-.33, .52, .24, .06], [.05, .38, .26, .045]]: bola(v, n, c, Vector3(o[0], o[1], o[2]), Vector3.ONE * o[3], Color("50ff8c"), 0.0, 4, 7)
	_ojos = _malla_nueva(); _ojos.set_instance_shader_parameter("propio", 0.0); _ojos.mesh = junta(v, n, c); position = Vector3(BOCA.x, 0, 1.62); pos = Vector2(BOCA.x, 2.0); _tapa(); fuera()

## El techo de la cabina: desde arriba no se ve para adentro.
func _tapa() -> void: var q := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(3.4, .02, 2.8); var s := StandardMaterial3D.new(); s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; s.albedo_color = Color.BLACK; b.material = s; q.mesh = b; q.layers = 3; q.top_level = true; add_child(q); q.global_position = Vector3(10.95, 2.5, .38)
func vivo() -> bool: return estado in ["espera", "toma", "pelea"]
func tirable() -> bool: return estado == "pelea"
func pegable() -> bool: return estado == "pelea"
func conviene() -> bool: return libre
func alto() -> float: return 2.4
func cruza(a: Vector2, d: Vector2, hasta: float) -> float: var q := pos - a; var k := q.dot(d); return k if k > 0.0 and k < hasta + .6 and absf(q.cross(d)) < .5 else -1.0
func blanco() -> Vector3: return Vector3(BOCA.x, 1.0, 2.0)
func fuera() -> void: estado = "nada"; visible = false; for q in brazos: q.visible = false
func grita(vol := .9) -> void: _grita = 1.0; j.son.toca("monstruo", vol, pos)
func empieza() -> void:
	estado = "espera"; t = 0.0; vida = IsoEAjustes.M_VIDA; libre = false; columna = 0.0; _cayo = false; _dreno = 0.0; _grita = 0.0; visible = true; for q in brazos: q.empieza()
func deja_muerto() -> void:
	empieza(); estado = "muerto"; vida = 0.0; libre = true; columna = 1.0; _cayo = true
	for i in 3: brazos[i].estado = "tirado"; brazos[i].p = Vector3(quedan[i].x, .07, quedan[i].y)
func ataca() -> void: estado = "toma"; t = 0.0; brazos[0]._a("agarra")
func la_tiene() -> void: j.espe.la_levantan(); j.son.toca("aire", .9, j.espe.pos); j.son.toca("grito-mujer", .7, j.espe.pos, .45); grita(); j.sacude(3.0)
func solto() -> void: libre = true; j.espe.la_sueltan(); paso_algo.emit("libre")
func pega(danio: float, d: Vector2, bala: bool, _fuerte := false) -> void:
	if estado != "pelea": return
	j.chispas.salta(Vector3(pos.x, 1.0, pos.y + .3), 12, Color("4a1428", .02), 2.4, Vector3(-d.x, .4, -d.y), 7.0, 1.6)
	if not libre:
		j.son.toca("vacia", .6); if _aviso <= 0.0: _aviso = 2.5; j.hud.ayuda("¡PRIMERO SOLTÁ A ESPE!", 2.2)
		return
	vida -= danio; j.son.toca("impacto" if bala else "golpe", .9, pos); brilla(.4); j.despues(.07, brilla.bind(0.0)); if randf() < .3: grita(.7)
	if vida <= 0.0: _muere()
func _muere() -> void:
	estado = "muere"; t = 0.0; _rumor = 0.0; if j.josefa.estado == "agarrada": j.josefa.zafa = 9.0; j.josefa.forcejea()
	j.sacude(5.0); j.son.toca("revienta", 1.0, pos); grita(1.0); for i in 4: j.chispas.salta(Vector3(pos.x, .5 + i * .35, 2.1), 16, Color("4a1428", .02), 4.0, Vector3(0, .5, 1), 9.0, 2.0)
	for q in brazos: q._a("agonia")
	paso_algo.emit("muere")

func avanza(dt: float) -> void:
	if estado == "nada": return
	reloj += dt; _grita = maxf(0.0, _grita - dt); _aviso -= dt; var quieto: bool = j.hud.hablando() or j.historia.quieta()
	match estado:
		"toma":
			t += dt; if t > 2.0: estado = "pelea"; t = 0.0; paso_algo.emit("pelea")
		"pelea":
			if not quieto: t += dt; if not libre and j.josefa.estado != "muerta": _dreno += dt; if _dreno > IsoEAjustes.M_DRENO: _dreno = 0.0; j.espe._hiere()
		"muere": t += dt; _agoniza(dt)
	for q in brazos:
		if quieto and q.estado in ["amaga", "barre", "golpe", "quieto", "clavado"]: q.espera = maxf(q.espera, .8); if q.estado != "quieto": q._a("quieto")
		q.mueve(dt)
	# hasta que ataca está en el fondo, y solo se le ven los ojos
	var fondo := estado == "espera"; position.z = 1.12 if fondo else move_toward(position.z, 1.62, dt * 3.0); _cuerpo.visible = not fondo
	# respira; cuando grita se hincha; muerto, se desinfla
	var k := 1.0 + .035 * sin(reloj * 2.6) + .12 * _grita * absf(sin(reloj * 16.0)); var y := 1.0 + .02 * sin(reloj * 2.6 + 1.0); if estado == "muere": y = lerpf(1.0, .42, smoothstep(.6, 3.0, t)); k = lerpf(k, 1.12, smoothstep(.6, 3.0, t))
	if estado == "muerto": y = .42; k = 1.12
	scale = Vector3(minf(k, 1.0 / .98), y, k); _ojos.visible = estado != "muerto" and not (estado == "muere" and t > .5) and fmod(reloj, 4.3) > .14

## Tiembla el edificio, caen polvo y pedazos, y un tentáculo se agarra de la columna de la entrada y la voltea.
func _agoniza(dt: float) -> void:
	var c := Vector3(COLUMNA.x, 1.9, COLUMNA.y)
	if t < IsoEAjustes.M_TIEMBLA:
		var k := 1.0 - t / IsoEAjustes.M_TIEMBLA; j.sacude(1.0 + 1.6 * k); _rumor -= dt; if _rumor <= 0.0: _rumor = randf_range(.32, .52); j.son.toca("golpe", .7, Vector2(randf_range(2, 9), 5))
		var o: Vector2 = j.josefa.pos; for i in 3: j.chispas.salta(Vector3(o.x + randf_range(-5, 5), 2.45, clampf(o.y + randf_range(-4, 4), 2.0, 9.8)), 1, Color("b0aa9c", .03), .3, Vector3.DOWN, 1.4, 1.2, 5.5)
		if randf() < .4: j.chispas.salta(Vector3(c.x + randf_range(-.4, .4), 2.4, c.z + randf_range(-.4, .4)), 2, Color("9a8872", .03), .5, Vector3.DOWN, 2.0, 2.4)
	if t > .9 and t < 3.0: var q := brazos[1]; q.estado = "agonia"; q.p = q.p.lerp(c + Vector3(0, 0, .2), 1.0 - exp(-dt * 9.0))
	if t > 1.7 and columna < 1.0:
		if columna == 0.0: j.son.toca("portazo", 1.0); j.sacude(3.0); paso_algo.emit("cae_columna")
		columna = minf(1.0, columna + dt / IsoEAjustes.M_CAE)
	elif columna >= 1.0 and not _cayo:
		_cayo = true; j.sacude(7.0); j.son.toca("revienta", 1.0); j.son.toca("golpe", 1.0); for i in 14: j.chispas.salta(Vector3(COLUMNA.x + randf_range(-.4, .4), .2, COLUMNA.y + i * .22), 8, Color("b0a08a", .03), 2.6, Vector3(0, .7, 0), 1.8, 2.4, 6.0)
		for q in brazos: q._a("tirado")
		paso_algo.emit("columna")
	if t > 4.4 and _cayo: estado = "muerto"; paso_algo.emit("muerto")
## Lo que alumbra: los ojos, y el lugar donde está por caer un golpe.
func luces() -> Array:
	var l := []; var r := Rect2(0, 0, 12, 10); if estado in ["nada", "muerto"]: return l
	l.append([Vector3(9.95, 1.4, 2.75), 3.8, Color(.42, .85, .48) * (.75 + .2 * sin(reloj * 1.3)) * (.25 if estado in ["muere", "espera"] else 1.0), r])
	if estado in ["toma", "pelea", "muere"]: l.append([Vector3(8.0, 2.3, 5.0), 8.0, Color(.34, .44, .56) * .9, r])
	for q in brazos: if q.estado == "amaga": l.append([Vector3(q.meta.x, .5, q.meta.y), 1.5, Color(1.0, .30, .18) * (1.0 + .5 * sin(reloj * 20.0)), r])
	if not libre and estado in ["toma", "pelea"]: l.append([j.espe.position + Vector3(.5, .9, .7), 2.6, Color(.9, .95, .85) * .8, r])
	if estado == "muere" and t > .8: l.append([Vector3(2.6, 1.6, 5.4), 5.0, Color(.6, .66, .8) * .9, r]) # el polvo, en la luz de la calle
	return l
