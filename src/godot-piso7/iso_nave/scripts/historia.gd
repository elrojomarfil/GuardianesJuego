class_name IsoNHistoria
extends Node
## La llegada a la nave: la subida en camioneta, el alud, la quebrada a pie y el filo. Los diálogos son propuesta (datos/dialogos.json).

enum {MANEJA, ENCAJA, BAJAN, PIE, FILO}
var j: Node
var va := MANEJA
var amigos: Array[Iso5Companero] = []
var vagan := {232.0: 5.0, 82.0: -5.0} ## los de pie que dan vueltas en la quebrada, y de cuántos metros
var dron: IsoNDron
var mira_a: Variant = null
var guia: Variant = null
var remate := ""
var pasea: Array = []
var _quieta := false
var _chocando := false
var _t := 0.0
var _camino := 890.0 ## hasta dónde ya llegó
var _hora := 0.0
var _luces := 0.0
const NEVADA: Array[Vector2] = [Vector2(890, 0.015), Vector2(720, 0.05), Vector2(560, 0.13), Vector2(420, 0.24), Vector2(300, 0.34), Vector2(200, 0.42), Vector2(135, 0.52), Vector2(96, 1.0)] ## dónde del camino y qué parte de los copos
var _blanco := 0.0
var _ruidos := 0.0
var vista: Node3D
var nave: Node3D
var cine: IsoNCinematica
var _vista_cine := false ## ya la vieron llegar: hablan enseguida
var _nota := false
var _farol: OmniLight3D ## lo lleva el pibe, desde el refugio
var farol := 0.0
var _vienen := 4.0
var _bloques: Array = [] ## lo que baja con el alud

const QUIENES := [["chofer", Vector2(-1.6, -1.4)], ["voluntaria", Vector2(-1.5, 1.5)], ["pibe", Vector2(-2.9, 0.4)], ["soldado", Vector2(-3.0, -1.7)]]
## Los de la ruta: tipo, z, cuánto corrido. Los primeros están lejos, recortados contra el sol.
const RUTA := [["poseido", 822, 1.4], ["mujer", 790, -2.0], ["poseido", 784, 2.4], ["gordo", 746, -1.6], ["poseido", 740, -3.0], ["viejita", 712, 1.0], ["poseido", 684, 1.8], ["mujer", 680, 3.0], ["poseido", 674, 0.4], ["poseido", 640, -1.0], ["poseido", 612, 2.6], ["mujer", 606, -2.6], ["gordo", 574, 0.4], ["poseido", 545, -3.2], ["mujer", 541, 3.8], ["poseido", 520, 1.0], ["poseido", 500, -2.2], ["poseido", 474, 2.4], ["viejita", 468, -0.6], ["mujer", 440, 1.4], ["gordo", 433, 2.8], ["poseido", 410, -2.0], ["poseido", 392, 1.2], ["mujer", 386, -0.6], ["poseido", 356, 2.2], ["poseido", 348, -2.4], ["poseido", 342, 0.2]]
## Los que esperan en la quebrada. Verdadero: bajo la nieve.
const QUEBRADA := [["poseido", 257, 3.0, true], ["mujer", 252, -4.2, true], ["poseido", 246, 1.0, true], ["poseido", 232, -3.0, false], ["gordo", 222, 5.0, false], ["poseido", 196, 7.0, true],
	["poseido", 168, -4.5, true], ["mujer", 156, 3.2, true], ["poseido", 142, -4.0, true], ["poseido", 130, 5.0, true],
	["poseido", 106, 2.0, true], ["mujer", 103, -5.0, true], ["poseido", 95, 5.0, true], ["poseido", 90, -2.0, true], ["gordo", 82, 1.0, false], ["poseido", 76, -6.0, true], ["mujer", 70, 5.0, true], ["poseido", 62, 0.0, true]]

func arma(juego: Node) -> void:
	j = juego; for q in QUIENES: var c := IsoNVoluntario.new(); j.vp.add_child(c); c.pone(j, q[0], j.mundo.en(300.0), Vector2.RIGHT, q[1]); c.visible = false; c.imita = true; amigos.append(c)
	dron = IsoNDron.new(); j.vp.add_child(dron); dron.arma(j); _vista(); cine = IsoNCinematica.new(); j.add_child(cine); cine.arma(j)
	_farol = OmniLight3D.new(); _farol.light_color = Color("ffb25a"); _farol.omni_range = IsoNAjustes.FAROL; _farol.omni_attenuation = 0.9; j.vp.add_child(_farol)
	var n: Node3D = load("res://iso_nave/modelos/cosas.glb").instantiate(); var b: Array = [n.find_child("bloque0", true, false).mesh, n.find_child("bloque1", true, false).mesh]; n.free()
	for i in 14: var m := MeshInstance3D.new(); m.mesh = b[i % 2]; m.material_override = j.mundo.mat_cosa; m.set_instance_shader_parameter("nieve", 0.6); m.visible = false; j.vp.add_child(m); _bloques.append({"m": m, "e": randf_range(0.35, 1.0), "z": 289.0 + randf_range(-5, 4), "d": randf_range(-7, 6), "t": randf_range(0.0, 1.3), "g": Vector3(randf(), randf(), randf()).normalized()})
	_farol.visible = false
func a_cuidar() -> Iso5Companero: return null
func segura() -> bool: return false
func sin_fal() -> bool: return false
func maneja() -> bool: return va == MANEJA
func quieta() -> bool: return _quieta or va in [ENCAJA, BAJAN, FILO]
func ancha() -> bool: return va <= BAJAN
func saltea() -> bool: return false
func tira() -> void: j.hilux.tira()
func falta() -> float: return clampf((890.0 - _camino) / (890.0 - 300.0), 0.0, 1.0)
func vuelo() -> Variant: return _camara_filo() if va == FILO and _t > 0.0 else null
func lugares() -> Array:
	if va != PIE: return []
	var r: Array = j.mundo.mapa.refugio; var l := []; var p := Vector2(r[0], r[1]) + Vector2(0.9, 2.7).rotated(-0.62)
	if not _nota: l.append([Vector3(p.x, j.mundo.alto(p.x, p.y) + 1.5, p.y), 2.0, "MIRAR", func() -> void: _nota = true; j.son.toca("papel", 0.7); j.dice("nota"); j.al_callar(func() -> void: j.tomero.cartuchos += 12; j.tomero.balas += 15; j.tomero.vida = Iso5Ajustes.VIDAS; j.son.toca("casquillo", 0.7); j.hud.cartel("CARTUCHOS, BALAS Y UN MATE CALIENTE"))])
	return l

## Desde dónde se puede empezar: 0, la ruta; 1, de noche; 2, el alud; 3, a pie; 4, el dron; 5, el viento blanco; 6, el filo.
func desde(cual: int) -> void:
	cine.corta()
	for a in amigos: a.visible = false; a.sigue = false
	dron.termina(); farol = 0.0; _vienen = 4.0; for b in _bloques: b.m.visible = cual > 2
	mira_a = null; guia = null; _quieta = false; _chocando = false; _t = 0.0; _nota = cual > 3; _blanco = 0.0; vista.visible = false; j.hilux.visible = true; j.hilux.aguante = IsoNAjustes.AGUANTE; j.hilux.suben(); j.final_t = 0.0; j.cam.far = 90.0
	if cual <= 2:
		va = MANEJA; _camino = [889.0, 500.0, 336.0][cual]; var r: Vector2 = j.mundo.rumbo(_camino); j.hilux.planta(j.mundo.en(_camino, 0.6), r.angle()); j.tomero.visible = false
		for q in RUTA: if q[1] < _camino - 14.0: _frio(q[0], q[1], q[2], false)
		if cual == 0: j.despues(5.6, func() -> void: j.dice("sale")); j.hud.capitulo("CAPÍTULO 9", ["LA NIEVE"])
	else:
		j.hilux.planta(j.mundo.en(299.0, 0.3), j.mundo.rumbo(299.0).angle()); j.hilux.trabada = true; j.hilux.baja_a_todos(); _camino = [0, 0, 0, 292.0, 199.0, 116.0, 47.0][cual]; j.tomero.pos = j.mundo.saca(j.mundo.en(_camino, 0.0), 0.3); _a_pie()
	_hora = _que_hora(); _luces = _que_luces(); j.mundo.hora(_hora)
	if va == PIE: j.hilux.faros = 0.0
func _frio(tipo: String, z: float, d: float, tapado: bool) -> void:
	var p: Vector2 = j.mundo.saca(j.mundo.en(z, d), 0.35); var q := IsoNHelado.new(); j.vp.add_child(q); q.pone(j, tipo, p, ""); j.poseidos.append(q); if tapado: q.entierra()
	elif not maneja() and vagan.has(z): var r: Array[Vector2] = [p, j.mundo.saca(j.mundo.en(z - vagan[z], d + 1.5), 0.4), j.mundo.saca(j.mundo.en(z - vagan[z] * 0.4, d - 2.0), 0.4)]; q.ocupa("vaga", p, r)
func _a_pie() -> void:
	va = PIE; _t = 0.0; j.tomero.visible = true; j.tomero.estado = "libre"; j.tomero.mira = j.mundo.rumbo(j.tomero.pos.y); j.rumbo = j.tomero.mira; j.tomero.position = Vector3(j.tomero.pos.x, j.mundo.piso(j.tomero.pos.x, j.tomero.pos.y), j.tomero.pos.y)
	for a in amigos: if not a.visible: var f: Vector2 = j.rumbo; a.visible = true; a.planta(j.mundo.saca(j.tomero.pos + f * a.lugar.x + Vector2(-f.y, f.x) * a.lugar.y, 0.3), f)
	for a in amigos: a.sigue = true
	for q in QUEBRADA: if q[1] < j.tomero.pos.y - 7.0: _frio(q[0], q[1], q[2], q[3])
func _que_hora() -> float: return 2.0 if va != MANEJA else smoothstep(850.0, 640.0, _camino) + smoothstep(640.0, 500.0, _camino)
func _que_luces() -> float: return smoothstep(0.62, 0.85, _hora) if va <= ENCAJA else 0.0

func avanza(dt: float) -> void:
	if cine.tapa(): return
	_t += dt; var H: IsoNHilux = j.hilux; var W: IsoNMundo = j.mundo
	_hora = move_toward(_hora, _que_hora(), dt * 0.25); W.hora(_hora); if va <= ENCAJA: _luces = _que_luces()
	H.alumbra(dt, _luces); H.apuntan(dt); _aire(dt); _del_farol(dt); if va >= ENCAJA: _alud(_t if va == ENCAJA else 99.0)
	match va:
		MANEJA: _en_la_ruta(H)
		ENCAJA:
			H.maneja(H.adelante() * (1.0 if _t > 1.8 and _t < 4.4 and fmod(_t, 1.3) < 0.9 else 0.0), dt); j.tomero.pos = H.pos
			if _t > 5.0 and not j._hechos.has("encajada"): j.dice("encajada"); j.al_callar(_bajan)
		BAJAN: if _t > 2.6 and not j._hechos.has("apaga"): j.dice("apaga"); j.despues(2.4, func() -> void: _luces = 0.0; j.son.toca("clic", 0.8)); j.al_callar(func() -> void: _luces = 0.0; mira_a = null; j._mide_pantalla(); _a_pie(); j.hud.ayuda("SUBÍ POR LA QUEBRADA. EN LO HONDO SE CAMINA MÁS LENTO.", 7.0))
		PIE: _en_la_quebrada()
		FILO: if _t > (2.2 if _vista_cine else 5.5) and not j._hechos.has("filo"): j.dice("filo"); j.al_callar(func() -> void: j.termina())
func _en_la_ruta(H: IsoNHilux) -> void:
	_camino = minf(_camino, H.pos.y); j.tomero.pos = H.pos; H.atropella()
	if _camino < 700.0: j.dice("radio")
	if _camino < 478.0: j.dice("noche")
	if j._hechos.has("arranca") == false: j._hechos.arranca = true; j.hud.ayuda("LLEVÁ LA PALANCA HACIA DONDE QUERÉS IR. TIRAR: DISPARAN LOS DE LA CAJA." if j.controles.dedos else "FLECHAS O WASD: HACIA DÓNDE IR. ESPACIO O CLIC: DISPARAN LOS DE LA CAJA.", 8.0)
	if H.aguante <= 0.0: j.hud.cartel("LA CAMIONETA NO DA MÁS"); j._muerto = 0.01; return
	if _camino < 305.0: # el alud
		va = ENCAJA; _t = 0.0; H.trabada = true; j.dice("alud"); j.son.toca("alud", 1.0); j.sacude(9.0); mira_a = Vector3(H.pos.x, j.mundo.alto(H.pos.x, H.pos.y) + 1.0, H.pos.y) + Vector3(j.mundo.rumbo(300.0).x, 0, j.mundo.rumbo(300.0).y) * 8.0
		for k in 26: j.despues(0.05 + k * 0.08, func() -> void: var p: Vector2 = j.mundo.en(286.0 + randf_range(-6, 9), randf_range(-14, 8)); j.sacude(4.0); j.chispas.salta(Vector3(p.x, j.mundo.alto(p.x, p.y) + 0.8, p.y), 10, Color("aeb8d4"), 5.0, Vector3(1.0, 0.6, 0.3), 1.4, 5.0, 4.0))
func _bajan() -> void:
	va = BAJAN; _t = 0.0; var H: IsoNHilux = j.hilux; H.baja_a_todos(); var f := H.adelante(); var l := Vector2(-f.y, f.x); j.son.toca("puerta-abre", 0.8); j.despues(0.5, func() -> void: j.son.toca("portazo", 0.6))
	j.tomero.visible = true; j.tomero.pos = H.pos - f * 1.2 + l * 1.7; j.tomero.position.y = j.mundo.alto(H.pos.x, H.pos.y); guia = H.pos + f * 3.4 + l * 1.4; j.tomero.mira = f
	var a := [[H.pos + f * 0.6 - l * 1.6, H.pos + f * 3.6 - l * 0.8], [H.pos - f * 2.0 - l * 1.7, H.pos + f * 2.7 - l * 2.2], [H.pos - f * 3.2, H.pos + f * 1.2 + l * 2.4], [H.pos - f * 2.6 + l * 1.6, H.pos + f * 4.6 + l * 2.7]]
	for i in 4: var c := amigos[i]; c.visible = true; c.sigue = false; c.planta(j.mundo.saca(a[i][0], 0.3), f); c.apura = 1.7; c.anda(j.mundo.saca(a[i][1], 0.3))
func _en_la_quebrada() -> void:
	guia = null; var z: float = j.tomero.pos.y
	if z < 262.0: j.dice("helados")
	if z < 258.0 and z > 200.0 and j._hechos.has("helados") and not j._hechos.has("sigilo") and not j.hud.hablando(): j._hechos.sigilo = true; j.hud.ayuda(j.como_se_hace(), 9.0)
	if _blanco > 0.5 and z > 46.0: # salen de lo blanco
		_vienen -= get_process_delta_time(); if _vienen <= 0.0 and j.poseidos.filter(func(q): return q.vivo() and not q.manso()).size() < IsoNAjustes.VIENEN_HASTA: _vienen = randf_range(IsoNAjustes.VIENEN.x, IsoNAjustes.VIENEN.y); _frio(["poseido", "mujer", "poseido", "viejita"].pick_random(), z + [-12.0, -10.0, 11.0].pick_random(), randf_range(-9, 9), false); _salio(j.poseidos[-1])
	if z < 187.0 and z > 128.0 and not dron.activo and not j._hechos.has("dron_ya"):
		j._hechos.dron_ya = true; var l: Array[Vector2] = []; for q in [[150, -8], [172, 5], [178, -4], [160, 8], [146, 3], [136, -7], [131, 6], [155, 0]]: l.append(j.mundo.en(q[0], q[1]))
		dron.empieza(l); j.son.toca("dron-ve", 0.6); j.dice("dron"); j.hud.ayuda("QUE NO TE TOQUE LA LUZ. DETRÁS DE LAS PIEDRAS NO TE VE.", 7.0)
	if dron.activo and (z < 118.0 or z > 204.0): dron.termina()
	if z < 112.0: j.dice("viento")
	_blanco = smoothstep(128.0, 96.0, z) * smoothstep(38.0, 60.0, z)
	if z < 33.0: _al_filo()

## Si van agachados, el que sale de lo blanco sabe que hay alguien pero no dónde.
func _salio(z: IsoNHelado) -> void:
	z.viene(); if j.tomero.agachado and not j.poseidos.any(func(q): return q != z and q.vivo() and q.sabe): z.sabe = false; z.alerta = 0.0; z._signo = 0.0; z._busca = j.mundo.saca(j.tomero.pos + Vector2.from_angle(randf() * TAU) * randf_range(3.0, 6.0), 0.4); z._duda()
## El alud: los bloques bajan de la izquierda y quedan cruzados en la ruta.
func _alud(t: float) -> void:
	for b in _bloques:
		var k := clampf((t - b.t) / 1.7, 0.0, 1.0); var m: MeshInstance3D = b.m; if k <= 0.0 or m.has_meta("quieto") and k >= 1.0 and m.visible: continue
		m.visible = true; var p: Vector2 = j.mundo.en(b.z, lerpf(b.d - 24.0, b.d, 1.0 - pow(1.0 - k, 1.8))); m.position = Vector3(p.x, j.mundo.alto(p.x, p.y) + absf(sin(k * 11.0)) * (1.0 - k) * 1.6 - 0.1, p.y); m.basis = Basis(b.g, (1.0 - k) * 9.0).scaled(Vector3.ONE * b.e)
		if k >= 1.0: m.set_meta("quieto", true)
		else: m.remove_meta("quieto")
## El farol: cálido y tembloroso. Con el dron cerca, o si van agachados, lo tapan.
func _del_farol(dt: float) -> void:
	var hay: bool = va == PIE and (_nota or j.tomero.pos.y < 196.0) and not dron.activo and not j.tomero.agachado; farol = move_toward(farol, 1.0 if hay else 0.0, dt * 2.0); _farol.visible = farol > 0.01; _farol.light_energy = farol * (1.45 + 0.18 * sin(_t * 9.0) + 0.2 * sin(_t * 23.0)); var a := amigos[2]; _farol.position = a.position + Vector3(a.mira.x * 0.45 - a.mira.y * 0.35, 1.0, a.mira.y * 0.45 + a.mira.x * 0.35)

# ---------- el filo ----------
func _vista() -> void: # el valle, la nave estacionada y el cielo; solo se ve al final
	vista = Node3D.new(); j.vp.add_child(vista); vista.visible = false; var m: Node3D = load("res://iso_nave/modelos/valle.glb").instantiate(); vista.add_child(m); var k := ShaderMaterial.new(); k.shader = load("res://iso_nave/shaders/monte.gdshader"); k.set_shader_parameter("nube", j.mundo.nube)
	for q: MeshInstance3D in m.find_children("*", "MeshInstance3D"): q.material_override = k; q.layers = 4; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; q.extra_cull_margin = 500.0
	nave = Node3D.new(); vista.add_child(nave); var n: Node3D = load("res://iso_nave/modelos/nave.glb").instantiate(); nave.add_child(n); var c := ShaderMaterial.new(); c.shader = load("res://iso_nave/shaders/nave.gdshader"); c.set_shader_parameter("detalle", 1.0)
	for q: MeshInstance3D in n.find_children("*", "MeshInstance3D"): q.material_override = c; q.layers = 4; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var cielo := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 1500.0; s.height = 3000.0; s.flip_faces = true; cielo.mesh = s; var ck := ShaderMaterial.new(); ck.shader = load("res://iso_nave/shaders/cielo.gdshader"); ck.set_shader_parameter("nube", j.mundo.nube); cielo.material_override = ck; cielo.layers = 4; cielo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; vista.add_child(cielo)
	var o: Vector2 = j.mundo.en(24.0); var y: float = j.mundo.alto(o.x, o.y); vista.position = Vector3(o.x, y, o.y); m.scale = Vector3.ONE * VALLE; nave.position = NAVE * VALLE; nave.scale = Vector3.ONE * NAVE_E * VALLE; nave.rotation = Vector3(0.0, 0.24, 0.0)
const VALLE := 0.24 ## el mismo valle que en la cinemática, más chico para que entre en lo que ve la cámara (herramientas/valle.py)
const NAVE_E := 21.5 ## tan grande que no entra en cuadro (pedido de Cris)
const NAVE := Vector3(-190.0, -270.0 + 27.0 * NAVE_E, -2400.0)
func _al_filo() -> void:
	va = FILO; _t = 0.0; _quieta = true; _chocando = true; dron.termina(); for z in j.poseidos: z.queue_free()
	j.poseidos.clear(); j.tomero.suelto(); j.funde(func() -> void:
		_t = 0.001; vista.visible = true; _blanco = 0.0; var W: IsoNMundo = j.mundo; j.tomero.pos = W.en(24.5, 0.2); j.tomero.position = Vector3(j.tomero.pos.x, W.piso(j.tomero.pos.x, j.tomero.pos.y), j.tomero.pos.y); j.tomero.mira = Vector2(0, -1); j.tomero.v = Vector2.ZERO
		var l := [[25.6, -1.7], [25.0, 1.5], [25.0, 2.9], [24.8, -3.3]]; for i in 4: amigos[i].sigue = false; amigos[i].planta(W.en(l[i][0], l[i][1]), Vector2(0.1 * (i - 1.5), -1.0))
		_vista_cine = cine.hay(); if _vista_cine: cine.empieza(func() -> void: _t = 0.001; j._negro = 0.0)
		else: j.son.musica(IsoNCinematica.DESPUES, IsoNCinematica.VOLUMEN))
func _camara_filo() -> Transform3D:
	var o := vista.position; var k := smoothstep(0.0, 1.0, clampf(_t / 11.0, 0.0, 1.0)); var p := o + Vector3(0.6, 2.6, 9.0).lerp(Vector3(-0.4, 4.6, 13.5), k); return Transform3D(Basis.looking_at((o + Vector3(1.0, 3.2, 0).lerp(Vector3(0.5, 3.0, 0), k) + Vector3(0, 0, -40)) - p), p)

## Cuánto nieva: unos copos sueltos al salir, y cada vez más hasta la tormenta. Al llegar al filo, paró.
func nieva() -> float:
	if va == FILO: return 0.0
	var z: float = _camino if va < PIE else minf(j.tomero.pos.y, 300.0); var k := 1.0
	for i in range(1, NEVADA.size()):
		if z >= NEVADA[i].x: k = NEVADA[i - 1].y + (NEVADA[i].y - NEVADA[i - 1].y) * clampf((NEVADA[i - 1].x - z) / (NEVADA[i - 1].x - NEVADA[i].x), 0.0, 1.0); break
	return k * (smoothstep(34.0, 58.0, z) * 0.85 + 0.15)
func _aire(dt: float) -> void:
	var f: ShaderMaterial = j.final; j._blanco = move_toward(j._blanco, _blanco, dt * 0.14); f.set_shader_parameter("blanco", j._blanco); j.son.viento(0.0 if j.titulo > 0.0 else lerpf(0.05, 0.66, maxf(j._blanco * lerpf(0.62, 1.0, j.nevada.racha), 0.35 if va == FILO else j.nevada.cuanto * lerpf(0.15, 0.45, j.nevada.racha))), lerpf(0.88, 1.0, j._blanco) + 0.18 * j._blanco * j.nevada.racha); if va != FILO: j.son.baja_musica(0.16 if j._blanco > 0.3 else 0.34)
	_ruidos -= dt; if _ruidos < 0.0 and va == PIE: _ruidos = randf_range(9.0, 18.0); j.son.toca("grito-lejos", 0.25)
