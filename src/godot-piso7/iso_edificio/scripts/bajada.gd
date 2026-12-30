class_name IsoEBajada
extends Node
## La bajada del 5 a la planta baja de un tirón, como en el juego publicado: Josefa y Espe corren solas; salen vecinos; el cuadrúpedo las sigue por la pared y las acorrala en el 3º y en el descanso del 2º al 1º; en el 2º hay que arrancarles a la rubia a los poseídos; y en el 1º él sube por la escalera hasta que revienta.
## Acorralada se juega como siempre: se mueve por el palier, apunta, tira y empuja. Si la mata, sigue desde esa misma frenada.

signal dio
const O := Vector2(1.5, 1.5) ## dónde está el rincón de la escalera en el plano
const PISO := 2.88
const PALIER := Rect2(1.8, 1.82, 2.1, 0.8)
const DESCANSO := Rect2(1.8, 5.12, 2.1, 0.78)
const PUERTAS := ["5", "4", "3", "2", "1", "pb"]
var j: Node
var bicho: IsoECuadrupedo
var estado := "" ## nada; sale (del piso); corre, caza, rubia, sigue (vuelve al camino), fin
var negro := 0.0
var baja := 0.0 ## cuánto inclina la linterna
var va := 0.0
var _camino: Array[Vector3] = []
var _marca := {}
var _largo := 0.0
var _van := 0 ## cuántas frenadas pasaron
var _eventos: Array = []
var _abiertas := {} ## puerta: cuánto está abierta
var _corren: Array = [] ## los vecinos: {c, s, v, sale, luz}
var _t := 0.0
var _st := 0.0
var _paso := 0.0
var _cortes := {}
var _luego := Callable()
var _acido: Array = []
var _escupe := 4.0
var _espe_p := Vector3.ZERO
var _apretada := {} ## lo de la rubia
var _tiempo := 0.0

func activa() -> bool: return estado != ""
func suya() -> bool: return estado != "" and estado != "sale"
## Cuando corre sola no se maneja.
func auto() -> bool: return suya() and not estado in ["caza", "rubia"]
func pide() -> bool: return estado == "rubia" and _apretada.get("fin", "") == "" and _apretada.has("p")

func arma(juego: Node) -> void:
	j = juego; bicho = IsoECuadrupedo.new(); bicho.j = j; bicho.b = self; j.vp.add_child(bicho); bicho.arma_()
	var P := func(x: float, y: float, z: float, m := "") -> void:
		var p := Vector3(O.x + x, y, O.y + z); if not _camino.is_empty(): _largo += _camino[-1].distance_to(p)
		_camino.append(p); if m: _marca[m] = _largo
	P.call(1.35, 0, 0.4); P.call(0.62, 0, 0.75)
	for k in 5:
		var y := -PISO * k; var m := y - PISO / 2.0; var a := y - PISO
		P.call(0.62, y, 1.2, "a%d" % k); P.call(0.62, m, 3.4, "d%d" % k); P.call(0.62, m, 4.05); P.call(1.4, m, 4.05, "medio%d" % k); P.call(2.07, m, 4.05); P.call(2.07, m, 3.4, "b%d" % k); P.call(2.07, a, 1.2, "llega%d" % (k + 1)); P.call(2.07, a, 0.7); P.call(1.4, a, 0.7, "palier%d" % (k + 1))
		if k < 4: P.call(0.62, a, 0.7)
	P.call(1.35, -PISO * 5, 0.3)
func _en(s: float) -> Array:
	for i in _camino.size() - 1:
		var l := _camino[i].distance_to(_camino[i + 1])
		if s <= l or i == _camino.size() - 2:
			var d := (_camino[i + 1] - _camino[i]) / l; var p := _camino[i] + d * clampf(s, 0.0, l); if absf(d.y) > 0.1: p.y += 0.07
			return [p, d]
		s -= l
	return []

# ---------- empieza, termina ----------
func empieza(luego := Callable()) -> void: _luego = luego; estado = "sale"; _st = 0.0; negro = 0.0; j.guia = Vector2(11.3, 1.95); j.son.toca("puerta-abre", 0.8)
func corta() -> void: estado = ""; negro = 0.0; baja = 0.0; bicho.fuera(); _limpia(); j.chispas.suelo = 0.02; j.josefa.piso = 0.0
func _limpia() -> void:
	for q in _corren: q.c.queue_free()
	for q in _apretada.get("gente", []): q.queue_free()
	_corren = []; _apretada = {}; _acido = []
func foto() -> Dictionary: return {"va": va, "van": _van}
func _frenadas() -> Array: return [[_marca.palier2, "caza"], [_marca.palier3, "rubia"], [_marca.medio3, "caza"], [_marca.palier4, "final"]]
## Entra a la escalera, desde arriba o desde la frenada donde la mataron.
func entra(f := {}) -> void:
	if not _luego.is_valid(): _luego = j.historia.cero.llega
	_limpia(); j.mundo.pone("bajada"); j.quienes(); j.historia.paso = "bajada"; j.historia._quieta = false; j.guia = null; estado = "corre"; _t = 0.0; _st = 0.0; _paso = 0.2; negro = 1.0; va = f.get("va", 0.0); _van = f.get("van", 0); _escupe = 3.0; _tiempo = 0.0
	_cortes = {}; _abiertas = {}; for n in PUERTAS: _abiertas[n] = 0.0
	var J: IsoEJosefa = j.josefa; var q := _en(va); J.pos = Vector2(q[0].x, q[0].z); J.piso = q[0].y; J.position = q[0]; J.mira = Vector2(q[1].x, q[1].z).normalized(); J.estado = "libre"; j.foco = q[0] + Vector3(0, 0.8, 0); _espe_p = _en(maxf(0.0, va - 0.8))[0]
	bicho.fuera(); if va > _marca.d0: bicho.aparece(q[0].y + 3.0)
	var s: IsoESonidos = j.son; s.musica("res://musica/%s.mp3" % ("ramirez" if va > _marca.d0 else "miedo"), 0.55)
	_eventos = [[_marca.a0 + 0.9, s.toca.bind("grito-lejos", 0.8)], [_marca.d0 - 0.5, _aparece], [_marca.medio0, _abre.bind("4")], [_marca.medio0 + 0.5, _sale.bind("padre", 1)], [_marca.b0 + 0.6, _sale.bind("madre", 1)], [_marca.b0 + 0.6, s.toca.bind("llanto-bebe", 0.9)], [_marca.b0 + 1.2, s.toca.bind("grito-mujer", 0.7)], [_marca.a1 + 0.5, s.toca.bind("grito-lejos", 0.7)],
		[_marca.medio1, _abre.bind("3")], [_marca.medio1 + 0.5, _sale.bind("claudio", 2)], [_marca.medio1 + 0.6, s.toca.bind("grito-hombre", 0.9)], [_marca.b2 + 0.1, _sale_la_rubia], [_marca.a4 + 0.5, s.toca.bind("grito-lejos", 0.6)], [_largo - 1.6, _abre.bind("pb")]].filter(func(e): return e[0] > va)
	if va == 0.0: s.toca("puerta-cierra", 0.7)
	j.guarda("bajada"); _corta(9.0); _puertas(0.0)
func _abre(n: String) -> void: _abiertas[n] = maxf(_abiertas[n], 0.01); j.son.toca("puerta-abre", 1.0); j.son.toca("portazo", 0.6)
func _aparece() -> void: bicho.aparece(j.josefa.position.y + 3.2); j.son.toca("miedo-fx", 0.8); j.son.musica("res://musica/ramirez.mp3", 0.55); j.sacude(4.0); j.nervios = 1.0

# ---------- los vecinos ----------
func _cuerpo(quien: String, repiten: Array) -> IsoECuerpo: var c := IsoECuerpo.new(); j.vp.add_child(c); c.carga(quien, repiten); return c
func _sale(quien: String, k: int) -> void: var c := _cuerpo(quien, ["corre"]); c.anima("corre", 1.2); _corren.append({"c": c, "s": _marca["palier%d" % k], "piso": -PISO * k, "sale": 0.0, "luz": quien == "padre", "v": IsoEAjustes.B_VECINO})
func _vecinos(dt: float) -> void:
	for q in _corren.duplicate():
		var p: Vector3; var d: Vector3
		if q.sale < 1.0: q.sale += dt * 3.4; p = Vector3(O.x + 1.35, q.piso, O.y - 0.7).lerp(_en(q.s)[0], minf(1.0, q.sale)); d = Vector3(0, 0, 1)
		else: q.s += q.v * dt; var e := _en(q.s); p = e[0]; d = e[1]
		var a := Vector2(d.x, d.z).angle(); q["a"] = rotate_toward(q.get("a", a), a, dt * 9.0); q.c.position = p; q.c.encara(Vector2.from_angle(q.a)); q.c.avanza(dt)
		if q.s >= _largo - 0.3: q.c.queue_free(); _corren.erase(q)

# ---------- cada cuadro ----------
func avanza(dt: float) -> void:
	_t += dt; _st += dt; var J: IsoEJosefa = j.josefa
	if estado == "sale":
		negro = clampf((_st - 0.35) / 0.4, 0.0, 1.0); if _st > 0.8: entra()
		return
	if estado == "fin":
		negro = move_toward(negro, 1.0, dt * 2.2); if negro < 1.0: return
		var l := _luego; corta(); j.historia._quieta = true
		if l.is_valid(): l.call()
		else: j.fin()
		return
	negro = move_toward(negro, 0.0, dt * 2.6); j.nervios = move_toward(j.nervios, 0.0, dt * 0.6); j.chispas.suelo = J.piso + 0.02
	while not _eventos.is_empty() and _eventos[0][0] <= va: _eventos.pop_front()[1].call()
	_puertas(dt); _corta(dt); _vecinos(dt); _rubia(dt); _baba(dt); _sigue_espe(dt)
## Lo que hace Josefa: corre sola, o la maneja quien juega.
func mueve(q: Vector2, corre: bool, al: Vector2, dt: float) -> void:
	var J: IsoEJosefa = j.josefa
	match estado:
		"corre", "fin":
			va = minf(_largo, va + IsoEAjustes.B_CORRE * dt); var e := _en(va); var d := Vector2(e[1].x, e[1].z); J.v = d.normalized() * IsoEAjustes.B_CORRE; J.pos = Vector2(e[0].x, e[0].z); J.piso = e[0].y; J.apunta = false; J.mira = Vector2.from_angle(rotate_toward(J.mira.angle(), d.angle(), dt * 8.0)); J.position = e[0]; J.encara(J.mira); J.anima("corre", IsoEAjustes.B_CORRE / 3.2, 0.12); J._m_barreta.visible = false; J._m_pistola.visible = true
			baja = move_toward(baja, clampf(e[1].y * 0.8, -0.5, 0.0), dt * 2.5); _paso -= dt; if _paso < 0.0 and absf(e[1].y) > 0.1: _paso = 1.25; j.son.toca("pasos-escalera", 0.75)
			_tiempo -= dt; if _tiempo < 0.0: _tiempo = 1.9; j.son.toca("respira", 0.5)
			if estado == "corre" and va >= _largo - 0.05: estado = "fin"
			elif estado == "corre" and _van < 4 and va >= _frenadas()[_van][0]: _frena(_frenadas()[_van][1])
		"caza":
			J.mueve(q, corre, al, dt); var r := DESCANSO if bicho.zona == "descanso" else PALIER; J.pos = J.pos.clamp(r.position, r.end); J.position = Vector3(J.pos.x, J.piso, J.pos.y)
			var c := bicho.position - J.position - Vector3(0, 1.0, 0); var l := Vector2(c.x, c.z).length(); var si := bicho.visible and absf(angle_difference(J.mira.angle(), Vector2(c.x, c.z).angle())) < 0.8; baja = move_toward(baja, clampf(c.y / maxf(l, 0.6) + 0.22, -0.7, 0.9) if si else 0.0, dt * 4.0)
		"rubia": _tironea(dt)
		"sigue": # vuelve a donde había frenado
			var p: Vector3 = _en(va)[0]; var d := Vector2(p.x, p.z) - J.pos; baja = move_toward(baja, 0.0, dt * 3.0)
			if J.estado in ["hace", "recarga", "empuja", "golpe", "dolor"] or _st < 0.25: J.mueve(Vector2.ZERO, false, Vector2.ZERO, dt)
			elif d.length() < 0.12 or _st > 2.0: estado = "corre"
			else: J.mueve(d.normalized(), true, Vector2.ZERO, dt)
			J.position = Vector3(J.pos.x, J.piso, J.pos.y)
func _frena(que: String) -> void:
	va = _frenadas()[_van][0]; j.guarda("bajada"); j._guarda.bajada = {"va": _marca.b2 if que == "rubia" else va - 1.2, "van": _van}; _van += 1; _st = 0.0; var J: IsoEJosefa = j.josefa; J.v = Vector2.ZERO; J.piso = _en(va)[0].y
	if que == "rubia" and _apretada.is_empty(): _sale_la_rubia()
	if que == "rubia": estado = "rubia"; _apretada.merge({"p": 0.0, "t": 0.0, "fin": "", "ft": 0.0, "tiron": 0.0, "tiros": 0}, true); return
	estado = "caza"; j.nervios = 0.6; bicho.acorrala("final" if que == "final" else "descanso" if _van == 3 else "palier", J.piso, IsoEAjustes.B_AGUANTA[0 if _van == 1 else 1 if _van == 3 else 2])
	if _van == 1: j.hud.cartel("¡EL CUADRÚPEDO!")
func se_fue() -> void: if estado == "caza": estado = "sigue"; _st = 0.0
func reviento() -> void: j.son.musica("res://musica/miedo.mp3", 0.5); j.historia.tiene["cuadrupedo"] = true; j.despues(2.2, func() -> void: if estado == "caza": estado = "sigue"; _st = 0.0)

## Si la mira va a él: la cruz se dibuja encima, aunque esté prendido de la pared.
func en_la_mira() -> bool: return estado == "caza" and bicho.tirable() and absf(angle_difference(j.josefa.mira.angle(), (bicho.pos - j.josefa.pos).angle())) < 0.14
func _puertas(dt: float) -> void:
	for k in PUERTAS.size():
		var n: String = PUERTAS[k]; if _abiertas[n] > 0.0: _abiertas[n] = minf(1.0, _abiertas[n] + dt * 4.0)
		var p: MeshInstance3D = j.mundo.piezas["puerta" + n]; p.position = Vector3(O.x + 0.89, -PISO * k, O.y + 0.03); p.rotation.y = -1.75 * smoothstep(0.0, 1.0, _abiertas[n])
## Lo que quedó por encima de ella se baja, para que no tape.
func _corta(dt: float) -> void:
	for k in 5:
		var y := -PISO * k
		for g: Array in [["p%d" % k, y, "b%d" % k], ["a%d" % k, y, "b%d" % k], ["d%d" % k, y - PISO / 2.0, "palier%d" % (k + 1)], ["b%d" % k, y - PISO / 2.0, "palier%d" % (k + 1)]]:
			var pasa: bool = va > _marca[g[2]] + 1.2; var c: float = _cortes.get(g[0], g[1] + 1.3); c = move_toward(c, g[1] - PISO / 2.0 - 0.5 if pasa else g[1] + 1.3, dt * 7.0); _cortes[g[0]] = c; j.mundo.piezas[g[0]].set_instance_shader_parameter("corta", c)

func _sigue_espe(dt: float) -> void:
	if not j.espe.esta(): return
	var J: IsoEJosefa = j.josefa; var como := "corre"; var p: Vector3; var d := Vector2.ZERO
	if estado in ["corre", "fin"]: var e := _en(maxf(0.0, va - IsoEAjustes.B_ESPE)); p = e[0]; d = Vector2(e[1].x, e[1].z)
	else: # se arrima al rincón de atrás y se tapa
		p = Vector3(O.x + 2.42, J.piso, O.y + (4.4 if estado != "rubia" and bicho.zona == "descanso" and _van == 3 else 0.32)); if _espe_p.distance_to(p) < 0.1: como = "esconde" if estado == "caza" else "asustada"; d = J.pos - Vector2(p.x, p.z)
	var l := _espe_p.distance_to(p); var antes := _espe_p; _espe_p = _espe_p.move_toward(p, dt * maxf(3.4, l * 6.0)); if como == "corre" and l > 0.1 and d == Vector2.ZERO: d = Vector2(p.x - antes.x, p.z - antes.z)
	j.espe.en_escalera(_espe_p, d, dt, como)

## La baba que escupe mientras corre por la pared: siempre cae por donde ya pasaron.
func _baba(dt: float) -> void:
	if estado == "corre" and bicho.estado == "sigue": _escupe -= dt
	if _escupe < 0.0 and va > 3.0: _escupe = randf_range(2.4, 4.2); var a: Vector3 = _en(va - 2.3)[0]; var de := bicho.position + Vector3(0.3, 0, 0); _acido.append({"de": de, "a": a, "t": 0.0, "hum": 0.0}); j.son.toca("mutado-sisea", 0.8)
	for q in _acido.duplicate():
		q.t += dt; var k: float = q.t / 0.6
		if k < 1.0: j.chispas.salta((q.de as Vector3).lerp(q.a, k) + Vector3.UP * sin(PI * k) * 0.7, 2, Color(0.5, 1.0, 0.36, 0.45), 0.2, Vector3.DOWN, 0.18, 1.8, 0.0); continue
		if q.hum == 0.0: j.son.toca("acido", 0.8); j.chispas.salta(q.a + Vector3.UP * 0.1, 12, Color(0.5, 1.0, 0.36, 0.4), 1.6, Vector3.UP, 0.6, 1.3)
		q.hum += dt; if fmod(q.hum, 0.12) < dt: j.chispas.salta(q.a + Vector3(randf_range(-0.2, 0.2), 0.08, randf_range(-0.15, 0.15)), 1, Color(0.3, 0.5, 0.25, 0.06), 0.4, Vector3.UP, 1.1, 2.0, 0.0); j.chispas.salta(q.a + Vector3(randf_range(-0.22, 0.22), 0.05, randf_range(-0.15, 0.15)), 1, Color(0.5, 1.0, 0.36, 0.4), 0.1, Vector3.UP, 0.4, 1.6, 0.0)
		if q.hum > 4.0: _acido.erase(q)

# ---------- la rubia del 2º ----------
const MANO := Vector2(1.35, 0.40) ## dónde queda ella en la puerta
func _sale_la_rubia() -> void:
	_abre("2"); var r := _cuerpo("rubia", ["corre", "sale", "forcejea", "arrastra", "tapa"]); var a := _cuerpo("poseido", ["quieto", "camina", "tira"]); var b := _cuerpo("mujer", ["quieto", "camina", "tira"]); a.anima("camina", 2.6); b.anima("camina", 2.6); r.anima("sale", 1.2); _apretada = {"gente": [r, a, b], "sale": 0.0, "grune": 0.4}
func _rubia(dt: float) -> void:
	var q := _apretada; if q.is_empty() or q.gente.is_empty(): return
	q.sale += dt; var y := -PISO * 3; var r: IsoECuerpo = q.gente[0]; var s: float = q.sale; var p := Vector2(MANO.x, lerpf(-0.8, MANO.y, clampf(s / 0.4, 0.0, 1.0))); var zs := [Vector2(1.06, lerpf(-1.0, -0.12, clampf((s - 0.15) / 0.45, 0.0, 1.0))), Vector2(1.64, lerpf(-1.0, -0.06, clampf((s - 0.3) / 0.45, 0.0, 1.0)))]; var mira := Vector2.DOWN; var fin: String = q.get("fin", "")
	if s > 0.4 and not q.has("agarrada"): q["agarrada"] = true; r.anima("forcejea", 1.0, 0.1); j.son.toca("rubia", 1.0); j.son.toca("grune", 0.9); j.despues(0.2, func() -> void: j.son.toca("gordo", 0.8))
	if s > 0.6 and fin == "": for i in 2: if q.gente[i + 1].ahora != "tira": q.gente[i + 1].anima("tira", 1.0 + i * 0.12, 0.12)
	if fin == "" and s > 0.6: q.grune -= dt; if q.grune < 0.0: q.grune = randf_range(0.55, 1.05); j.son.toca(["grune", "gordo"].pick_random(), 0.8)
	if fin == "": p.y += q.get("p", 0.0) * 0.12 + q.get("tiron", 0.0) * 0.5
	elif fin == "bien":
		var ft: float = q.ft; p = p.lerp(Vector2(0.72, 0.82), smoothstep(0.0, 0.5, ft))
		if ft > 0.8 and ft < 1.5 and r.ahora != "tapa": r.anima("tapa", 1.0, 0.1)
		if ft > 1.5 and r.ahora == "tapa": r.anima("levanta", 1.0, 0.1)
		if ft > 1.95 and r.visible: r.visible = false; _sale("rubia", 3); var v: Dictionary = _corren[-1]; v.sale = 1.0; v.s = _marca.palier3 + 0.75; v["a"] = PI * 0.6
		for i in 2: zs[i].y = lerpf(zs[i].y, 0.22 + i * 0.05, smoothstep(0.05, 0.5, ft))
	elif fin == "mal": p.y = lerpf(MANO.y, -1.1, smoothstep(0.0, 1.5, q.ft)); zs = [Vector2(1.06, p.y - 0.5), Vector2(1.6, p.y - 0.42)]; if q.ft > 1.5: for z in q.gente: z.visible = false
	r.position = Vector3(O.x + p.x, y, O.y + p.y); r.encara(mira)
	for i in 2: var z: IsoECuerpo = q.gente[i + 1]; if not z.ahora == "cae": z.position = Vector3(O.x + zs[i].x, y, O.y + zs[i].y); z.encara(mira.rotated(0.25 * (1 if i else -1)))
	for z in q.gente: z.avanza(dt)
func tira() -> void: if pide(): _apretada.p += IsoEAjustes.RUBIA_TIRON; _apretada.tiron = 0.15; j.sacude(0.8)
func barra() -> Dictionary: return {"texto": "¡TIRÁ!", "lleno": minf(1.0, _apretada.p), "queda": maxf(0.0, 1.0 - _apretada.t / IsoEAjustes.RUBIA_DURA)} if pide() else {}
func _tironea(dt: float) -> void:
	var J: IsoEJosefa = j.josefa; var q := _apretada; var p := O + Vector2(1.42, 1.02); J.apunta = false; J.pos = J.pos.move_toward(p, dt * 3.0); J.mira = Vector2.from_angle(rotate_toward(J.mira.angle(), -PI / 2, dt * 10.0)); baja = move_toward(baja, 0.0, dt * 3.0)
	if q.fin == "":
		if J.pos.distance_to(p) > 0.1: J.anima("corre", 0.9, 0.1)
		else: J.anima("muneca", 1.0, 0.12)
		q.t += dt; q.p = maxf(0.0, q.p - IsoEAjustes.RUBIA_CEDE * dt); q.tiron = maxf(0.0, q.tiron - dt)
		if q.p >= 1.0: q.fin = "bien"; j.historia.tiene["rubia"] = true; q.gente[0].anima("cae", 1.0, 0.08, true); j.sacude(2.5); j.son.toca("impacto", 0.7); j.son.toca("grune", 1.0); for i in 2: q.gente[i + 1].anima("ataca", 0.8, 0.12, true)
		elif q.t >= IsoEAjustes.RUBIA_DURA: q.fin = "mal"; q.gente[0].anima("arrastra", 1.0, 0.1); j.son.toca("gordo", 0.9); j.son.toca("rubia", 1.0); j.despues(1.3, func() -> void: j.son.toca("rubia", 0.4))
	else:
		q.ft += dt
		if q.fin == "bien": # a quemarropa, uno a cada uno
			if q.ft < 0.2: J.anima("empuja", 1.0, 0.08)
			elif q.tiros == 0 and J.ahora != "apunta": J.anima("apunta", 1.0, 0.1)
			var z: IsoECuerpo = q.gente[1 + mini(1, q.tiros)]; if q.tiros < 2: J.mira = Vector2.from_angle(rotate_toward(J.mira.angle(), (Vector2(z.position.x, z.position.z) - J.pos).angle(), dt * 14.0))
			if q.tiros < 2 and q.ft >= [0.55, 0.95][q.tiros]:
				q.tiros += 1; J.anima("tira", 1.0, 0.02, true); J.cargada = maxi(0, J.cargada - 1); j.son.toca("pistola", 0.9); j.son.toca("muere", 0.8, null, 0.1 if q.tiros > 1 else -0.05); j.sacude(3.0); var b := J.position + Vector3(J.mira.x * 0.6, 1.25, J.mira.y * 0.6); j.fogonazo(b); j.chispas.salta(z.position + Vector3(0, 1.55, 0), 22, Color("6a1c22", 0.02), 2.6, Vector3(J.mira.x, 0.6, J.mira.y), 5.0, 1.5); z.anima("cae", 1.0, 0.05, true)
			if q.ft > 1.4 and J.ahora == "tira": J.anima("quieto", 1.0, 0.2)
			if q.ft > 2.3: estado = "sigue"; _st = 0.0
		else: J.anima("quieto", 1.0, 0.2); if q.ft > 1.5: estado = "sigue"; _st = 0.0
	J.v = Vector2.ZERO; J.position = Vector3(J.pos.x, J.piso, J.pos.y); J.encara(J.mira)

## Los carteles de salida, los celulares y lo verde.
func luces() -> Array:
	var r := Rect2(O.x - 0.1, O.y - 1.2, 2.9, 6.1); var l := []; var y: float = j.josefa.position.y
	for q in _corren: if q.luz: var f := Vector2.from_angle(q.a) * 0.55; l.append([q.c.position + Vector3(f.x, 1.35, f.y), 3.6, Color(0.8, 0.9, 1.0) * 1.5, r])
	if not _apretada.is_empty(): var ra: IsoECuerpo = _apretada.gente[0]; l.append([Vector3(O.x + 1.75, -PISO * 3 + 0.25, O.y + 0.75) if _apretada.has("agarrada") else ra.position + Vector3(0, 1.3, 0.5), 3.2, Color(0.8, 0.9, 1.0) * 1.1, r]) # el celular se le cae
	for k in 6: if absf(-PISO * k - y + 0.8) < 3.4: l.append([Vector3(O.x + 1.35, 2.05 - PISO * k, O.y + 0.35), 3.6, Color(0.10, 0.85, 0.40) * 0.8, r])
	if bicho.visible and bicho.vivo(): l.append([bicho.position + (Vector3(0.6, 0.2, 0.2)), 2.3, Color(0.35, 0.95, 0.45) * (1.0 if bicho.estado == "tensa" else 0.6), r])
	for q in _acido: if q.t > 0.6 and l.size() < 8: l.append([q.a + Vector3(0, 0.3, 0), 1.3, Color(0.4, 0.95, 0.3) * minf(1.0, 4.0 - q.hum) * 0.9, r])
	return l
