class_name SuCallao
extends SuEscena
## 5. El cerco del Callao. Josefa con el uniforme de los Andes: le queda en la mano la bandera del que cae y hay que correr con ella hasta el Real Felipe, entre el humo y los cañonazos. Nadie habla. Un cañonazo lo tapa todo.

const FIN := -108.0
var _choca: Array = []
var _bandera := false
var _tela: ShaderMaterial
var _punta := Vector3.ZERO
var _baja := Vector3.ZERO
var _caido: SuCuerpo
var _suelta_: Node3D
var _tiros: Array = [] ## los cañonazos que vienen: [dónde, cuánto falta, la marca]
var _espera := 2.0
var _pat: Array = []
var _rea: Array = []
var _golpe := 0.0
var _tapa := -1.0
var _humo := 0.30
var _seguro := Vector2(0, 11)
var _intocable := 0.0
var _embudo: MeshInstance3D
var _marca: MeshInstance3D

func _init() -> void: quien = "andes"
func arma() -> void:
	giro = 45.0; angulo = -40.0; lejos = 70.0; alcance = 170.0; j.encuadra(); aire(Color("b8a888"), Color("9a98a8"), 0.72); sol(Color("ffe8c8"), 0.95, Vector3(-0.55, -0.75, -0.5), true, 120.0); final("humo", _humo); final("color_humo", Color("d0c0a0")); final("bruma", 0.16); final("color_bruma", Color("c8b898")); final("filtro", Color(1.0, 0.97, 0.92))
	_choca = JSON.parse_string(FileAccess.get_file_as_string("res://iso_sueno/datos/callao.json")).choca; var l := modelo("callao", cosa()); _embudo = l.embudo; var ar := ShaderMaterial.new(); ar.shader = load("res://iso_sueno/shaders/arena.gdshader"); l.suelo.material_override = ar; _embudo.visible = false; l.puente.position = Vector3(0, -0.4, -118.2); _tela = _bandera_nueva(1.0, 1.35); var r := _bandera_nueva(0.0, 3.4); r.set_shader_parameter("arriba", Vector3(17, 18.8, -116)); r.set_shader_parameter("abajo", Vector3(17, 16.7, -116)); set_meta("rey", r)
	_marca = MeshInstance3D.new(); var d := PlaneMesh.new(); d.size = Vector2.ONE * 2.0; _marca.mesh = d; _marca.visible = false; add_child(_marca)
	_caido = alguien("patriota", Vector3(0.7, 0, 4.2), Vector2(0, -1), "corre", ["quieto", "corre", "camina", "apunta", "agacha"]); _caido.malla("fusil").visible = false
	for q in [[-2.6, 8.0], [2.9, 6.6], [-4.6, 12.0], [4.8, 11.0], [-1.2, 15.0], [2.0, 16.5]]: var c := alguien("patriota", Vector3(q[0], 0, q[1]), Vector2(0, -1), "agacha", ["quieto", "corre", "camina", "apunta", "agacha"]); _pat.append({"c": c, "p": Vector2(q[0], q[1]), "de": Vector2(q[0], q[1] - 11.0), "e": "sigue", "t": randf() * 4.0})
	for q in [[-1.6, -21.0], [3.6, -34.0], [-3.8, -46.0], [1.4, -61.0], [-0.6, -80.0], [4.2, -92.0]]: _rea.append({"c": alguien("realista", Vector3(q[0], 0, q[1]), Vector2(0, 1), "quieto", ["quieto", "corre", "camina", "apunta", "agacha"]), "p": Vector2(q[0], q[1]), "e": "espera", "t": randf()})
	for q in [[-6.8, 5.4, "agacha"], [7.6, 3.4, "agacha"], [6.9, 6.0, "agacha"]]: alguien("patriota", Vector3(q[0], 0, q[1]), Vector2(0, -1), q[2], ["agacha"])
func _bandera_nueva(andes: float, largo: float) -> ShaderMaterial:
	var o := MeshInstance3D.new(); var p := PlaneMesh.new(); p.size = Vector2.ONE; p.subdivide_width = 14; p.subdivide_depth = 5; o.mesh = p; o.custom_aabb = AABB(Vector3(-300, -50, -300), Vector3(600, 100, 600)); var m := ShaderMaterial.new(); m.shader = load("res://iso_sueno/shaders/tela.gdshader"); m.set_shader_parameter("andes", andes); m.set_shader_parameter("largo", largo); o.material_override = m; add_child(o); return m
func empieza() -> void:
	var J: SuJosefa = j.josefa; J.pos = _seguro; J.mira = Vector2(0, -1); J.pisa = "paso-camina"; J.malla("asta").visible = false; var b := J.malla("asta"); var bb := b.mesh.get_aabb(); set_meta("caja", bb); j.son.musica("res://musica/horda.mp3", 0.30); j.son.toca("canion", 0.8)
func quieta() -> bool: return _quieta or j.josefa.estado == "muerto"
func piso(x: float, z: float) -> float: return (0.16 * sin(x * 0.5 + z * 0.23) + 0.12 * sin(z * 0.61 - x * 0.3)) * (0.4 if absf(x) < 9.0 else 1.0) - 0.1 * (0.4 if absf(x) < 9.0 else 1.0)
func saca(p: Vector2, r: float) -> Vector2: return fuera_cajas(p, r, _choca).clamp(Vector2(-8.8, FIN - 4.0), Vector2(8.8, 15.0))
func camara() -> Vector3: var J: SuJosefa = j.josefa; return Vector3(J.pos.x * 0.7, 1.0 + 1.5 * smoothstep(-78.0, -102.0, J.pos.y), J.pos.y - 2.4 - 6.0 * smoothstep(-78.0, -102.0, J.pos.y))
func botones() -> Array: return [["golpe", "GOLPEAR"]] if _bandera and _tapa < 0.0 else []
func lugares() -> Array: return [[Vector3(_caido.position.x, 1.0, _caido.position.z), 2.2, "TOMAR LA BANDERA", _toma]] if not _bandera and _caido.ahora == "cae" else []
func _toma() -> void:
	_bandera = true; var J: SuJosefa = j.josefa; J.malla("asta").visible = true; J.quieta_ = "bandera"; J.camina_ = "bandera_anda"; J.corre_ = "bandera_corre"; J.hacer("levanta"); j.son.toca("agarra", 0.7); for q in _pat: q.e = "sigue"
	j.hud.ayuda("Hasta la fortaleza.", 4.0)
func boton(_b: String) -> void:
	var J: SuJosefa = j.josefa; if J.estado != "libre": return
	var m := 2.6; for q in _rea: if q.e != "cae" and q.p.distance_to(J.pos) < m: m = q.p.distance_to(J.pos); J.mira = (q.p - J.pos).normalized()
	J.hacer("banderazo"); j.son.toca("aire", 0.6); j.despues(0.32, func(): for q in _rea: if q.e != "cae" and q.p.distance_to(J.pos) < SuAjustes.GOLPE_LEJOS and (q.p - J.pos).normalized().dot(J.mira) > 0.2: _cae(q))
func _cae(q: Dictionary) -> void: q.e = "cae"; q.c.anima("cae", 1.0, 0.06); j.son.toca("golpe", 0.8); j.sacude(1.6); j.chispas.salta(Vector3(q.p.x, 1.1, q.p.y), 8, Color("c8b088"), 2.0, Vector3.UP, 0.5, 1.6)
func _herida(d: Vector2) -> void:
	var J: SuJosefa = j.josefa; if _intocable > 0.0 or J.estado == "muerto" or _tapa >= 0.0: return
	_intocable = 1.3; J.vida -= 1; j.duele(0.75); J.empujon(d * 5.0); j.son.toca("golpe", 0.9)
	if J.vida <= 0: J.estado = "muerto"; J.v = Vector2.ZERO; J.anima("muere", 1.0, 0.08, true); j.despues(1.3, func(): j._abre = 1.0; _tapa = -2.0); j.despues(2.4, _otra_vez)
	elif J.estado == "libre": J.hacer("golpeada", 0.4)
## La bandera no se queda en el suelo: se levanta un poco más atrás.
func _otra_vez() -> void: var J: SuJosefa = j.josefa; J.vida = SuAjustes.VIDAS; J.pos = _seguro; J.estado = "libre"; J.hacer("levanta"); _tapa = -1.0; _intocable = 2.0; for q in _tiros.duplicate(): q[2].queue_free(); _tiros.erase(q)
func _canionazo(p: Vector2, falta: float) -> void:
	var m: MeshInstance3D = _marca.duplicate(); var a := StandardMaterial3D.new(); a.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; a.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; a.albedo_color = Color(0.10, 0.05, 0.03, 0.0); a.albedo_texture = _disco(); a.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST; m.material_override = a; m.visible = true; m.position = Vector3(p.x, piso(p.x, p.y) + 0.12, p.y); add_child(m); _tiros.append([p, falta, m, a, falta])
static var _d: ImageTexture
func _disco() -> ImageTexture:
	if _d != null: return _d
	var i := Image.create(52, 52, false, Image.FORMAT_RGBA8)
	for y in 52: for x in 52: var r := Vector2(x - 25.5, y - 25.5).length() / 26.0; i.set_pixel(x, y, Color(1, 1, 1, 0.0 if r > 1.0 else 1.0 if r > 0.9 else (0.55 if (x + y) % 2 == 0 else 0.25)))
	_d = ImageTexture.create_from_image(i); return _d
func _estalla(p: Vector2) -> void:
	var y := piso(p.x, p.y); j.son.toca("canion", 0.75); j.sacude(3.5); var c := Vector3(p.x, y + 0.2, p.y); j.chispas.salta(c, 20, Color("7a5c3c"), 6.5, Vector3.UP * 1.3, 1.1, 2.4); j.chispas.salta(c, 9, Color("ffd890"), 5.0, Vector3.UP, 0.16, 3.0, 0.0); j.chispas.salta(c, 12, Color("d8c8a8"), 2.2, Vector3.UP, 1.8, 6.0, -0.3)
	var e: MeshInstance3D = _embudo.duplicate(); e.visible = true; e.position = Vector3(p.x, y, p.y); add_child(e); var J: SuJosefa = j.josefa; if J.pos.distance_to(p) < SuAjustes.RADIO: _herida((J.pos - p).normalized())
	for q in _pat + _rea: if q.e != "cae" and q.p.distance_to(p) < SuAjustes.RADIO: q.e = "cae"; q.c.anima("cae", 1.0, 0.05)
func avanza(dt: float) -> void:
	if j.titulo > 0.0: return
	var J: SuJosefa = j.josefa; _intocable -= dt; _tela.set_shader_parameter("reloj", t); get_meta("rey").set_shader_parameter("reloj", t * 0.7)
	if t > 1.1 and _caido.ahora == "corre": _caido.anima("cae", 1.0, 0.1); j.son.toca("fal", 0.5); j.chispas.salta(Vector3(0.7, 1.2, _caido.position.z), 6, Color("8a2a20"), 1.6)
	elif _caido.ahora == "corre": _caido.position.z -= dt * 3.0
	_caido.avanza(dt)
	if _bandera: var bb: AABB = get_meta("caja"); var c := bb.get_center(); var ej := bb.get_longest_axis_index(); var a := c; var b := c; a[ej] = bb.end[ej] - 0.12; b[ej] = bb.end[ej] - 0.95; _punta = J.punto("arma", a); _baja = J.punto("arma", b)
	else: var h := _caido.punto("manoc", _caido.esq.get_bone_global_rest(_caido.esq.find_bone("manoc")).origin); _punta = h + Vector3(0.1, 1.5 if _caido.ahora == "corre" else 0.35, -1.0 if _caido.ahora == "cae" else 0.0); _baja = h + Vector3(0.1, 0.7 if _caido.ahora == "corre" else 0.05, -0.4 if _caido.ahora == "cae" else 0.0)
	_tela.set_shader_parameter("arriba", _punta); _tela.set_shader_parameter("abajo", _baja); _tela.set_shader_parameter("viento", Vector3(0.75, 0, 0.65) - Vector3(J.v.x, 0, J.v.y) * 0.25)
	for q in [-14.0, -40.0, -66.0]: if J.pos.y < q and _seguro.y > q: _seguro = Vector2(clampf(J.pos.x, -3, 3), q)
	_soldados(dt)
	for q in _tiros.duplicate(): q[1] -= dt; var k := clampf(1.0 - q[1] / q[4], 0.0, 1.0); q[3].albedo_color.a = 0.25 + 0.6 * k; q[2].scale = Vector3.ONE * SuAjustes.RADIO * lerpf(0.45, 1.0, k); if q[1] <= 0.0: _tiros.erase(q); q[2].queue_free(); _estalla(q[0])
	_espera -= dt; if _espera <= 0.0 and _tapa < 0.0: var lejos_ := clampf(-J.pos.y / 100.0, 0.0, 1.0); _espera = lerpf(1.9, 0.8, lejos_) * randf_range(0.7, 1.3); var p := J.pos + (Vector2(J.v.x * 0.9, J.v.y * 1.15) if randf() < 0.6 and _bandera else Vector2(randf_range(-6, 6), randf_range(-12, 3))); if p.y < 6.0: _canionazo(Vector2(clampf(p.x, -9, 9), p.y), SuAjustes.AVISO); if randf() < 0.5: j.son.toca("canion", 0.16, null, -0.2)
	if randf() < dt * 1.6: var x := randf_range(-26, 26); j.chispas.salta(Vector3(x, 6.6, -117.5), 10, Color("f0e4c8"), 2.4, Vector3(0, 0.2, 1.0), 1.3, 5.0, -0.2)
	if randf() < dt * 0.9: j.son.toca("fal", 0.07, null, -0.3)
	if _tapa < 0.0: _humo = lerpf(0.30, 0.42, clampf(-J.pos.y / 100.0, 0.0, 1.0)) + 0.05 * sin(t * 0.4); final("humo", _humo)
	if J.pos.y < FIN and _tapa == -1.0 and _bandera: _tapa = 0.0; _quieta = true; j.son.toca("canion", 1.0, null, -0.25); j.sacude(9.0); j.chispas.salta(Vector3(J.pos.x, 1.0, J.pos.y - 5.0), 40, Color("fff0c8"), 9.0, Vector3(0, 0.6, 0.8), 0.7, 5.0, 0.0)
	if _tapa >= 0.0: _tapa += dt; final("humo", lerpf(_humo, 1.0, minf(1.0, _tapa * 1.7))); if _tapa > 1.9: _tapa = -9.0; set_meta("ya", true); j.son.calla(); j.va_a(5)
	if _tapa == -2.0: j.negro = 1.0
func _soldados(dt: float) -> void:
	var J: SuJosefa = j.josefa
	for q in _pat:
		var c: SuCuerpo = q.c; c.avanza(dt)
		if q.e == "cae":
			q.t += dt; if q.p.y < J.pos.y + 16.0 or q.t < 9.0: continue
			q.e = "sigue"; q.t = 0.0; q.p = Vector2(clampf(J.pos.x + q.de.x * 1.4, -8, 8), J.pos.y + 13.0) # viene otro
		if not _bandera: continue
		var m: Vector2 = J.pos + Vector2(q.de.x, q.de.y + 4.5); m.x = clampf(m.x, -8.4, 8.4); var d: Vector2 = m - q.p; var va := d.length()
		if va > 0.7: var u := d.normalized() * minf(4.5, 1.2 + va) * dt; q.p = saca(q.p + u, 0.3); c.anima("corre" if va > 1.6 else "camina", 1.0); c.encara(Vector2(lerpf(d.normalized().x, 0.0, 0.3), d.normalized().y).normalized())
		else: c.anima("apunta" if fmod(t + q.de.x, 5.0) < 2.6 else "quieto", 1.0, 0.25); c.encara(Vector2(0, -1))
		c.position = Vector3(q.p.x, piso(q.p.x, q.p.y), q.p.y)
	for q in _rea:
		var c: SuCuerpo = q.c; c.avanza(dt); if q.e == "cae": continue
		var d: Vector2 = J.pos - q.p; var l := d.length(); q.t += dt; if not _bandera or l > 13.0: continue
		if d.y < -9.0: q.e = "queda"
		match q.e:
			"espera", "viene": q.e = "viene"; c.encara(d.normalized()); if l > 1.7: q.p = saca(q.p + d.normalized() * 2.7 * dt, 0.3); c.anima("corre", 0.75)
			"pincha": if q.t > 0.4 and q.t - dt <= 0.4 and l < 2.15: _herida(d.normalized())
		if q.e == "viene" and l <= 1.75: q.e = "pincha"; q.t = 0.0; c.anima("bayoneta", 0.9, 0.08, true); j.son.toca("aire", 0.4)
		if q.e == "pincha" and q.t > 1.5: q.e = "viene"
		c.position = Vector3(q.p.x, piso(q.p.x, q.p.y), q.p.y)
