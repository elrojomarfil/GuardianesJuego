class_name SuTren
extends SuEscena
## 2. El Trasandino, en otra época, en marcha. El Futre va con la galera en las rodillas; en el vidrio de la ventanilla no tiene cabeza. El túnel es el primer golpe.

const VIDRIO := -1.42 ## dónde está el vidrio
const ASIENTO := Vector3(-0.86, 0.0, -1.06)
var futre: SuCuerpo
var _refl: Array = [] ## [reflejo, de quién]
var _montes: Array = []
var _postes: Array = []
var nave: Node3D
var _sol: DirectionalLight3D
var _lampara: OmniLight3D
var _sentada := false
var _hablo := {}
var _tunel := -1.0
var _la_nave := -1.0
var _pasan: Array = [] ## lo que cruza la ventanilla: [qué, a cuántos metros de viaje]
var _tapado := 0.0
const LETRA := preload("res://iso_cap6/arte/letra.fnt")

func arma() -> void:
	giro = 52.0; angulo = -33.0; lejos = 60.0; alcance = 170.0; alto = 0.68; j.encuadra(); aire(Color("8a90a8"), Color("8088b4"), 0.75); _sol = sol(Color("ffd2a0"), 0.85, Vector3(0.45, -0.75, -0.5), true, 130.0); final("color_bruma", Color("a89aa8")); final("bruma", 0.16); final("filtro", Color(1.0, 0.95, 0.86)); final("gris", 0.18)
	var l := modelo("tren", cosa(1.2)); for k in ["coche", "escalon", "locomotora"]: l[k].visible = false
	l.via.position.z = 0.0; l.poste.visible = false
	var mo := _monte(); for i in 3: var m := MeshInstance3D.new(); m.mesh = mo[0]; m.material_override = mo[1]; m.visible = true; add_child(m); m.position.z = (i - 1) * 96.0; _montes.append(m)
	for i in 5: var p: MeshInstance3D = l.poste.duplicate(); p.visible = true; add_child(p); p.position = Vector3(-3.6, 0.0, (i - 2) * 26.0); _postes.append(p)
	for q in [["estacion", 46.0], ["hierro", 118.0], ["cobertizo", 196.0], ["estacion", 330.0], ["cobertizo", 420.0], ["hierro", 520.0]]: var o: MeshInstance3D = l[q[0]].duplicate(); add_child(o); o.visible = false; _pasan.append([o, q[1], q[0]]); if q[0] == "estacion": _letrero(o, "PUENTE DEL INCA" if q[1] < 100.0 else "LAS CUEVAS", "2720 m" if q[1] < 100.0 else "3150 m")
	for k in ["estacion", "hierro", "cobertizo", "boca"]: l[k].visible = false
	set_meta("boca", l.boca); _lampara = luz(Vector3(0, 2.1, -1.0), Color("ffc070"), 7.5, 1.1); luz(Vector3(0, 2.1, 4.6), Color("ffc070"), 6.0, 0.8)
	nave = Node3D.new(); add_child(nave); var nm := ShaderMaterial.new(); nm.shader = load("res://iso_sueno/shaders/nave.gdshader"); modelo("nave", nm, nave); nave.scale = Vector3.ONE * 0.075; nave.visible = false
	futre = alguien("futre", Vector3(-0.86, 0.0, -2.62), Vector2(0, 1), "sentado", ["sentado", "lee", "mira"])
	for q in [["pasajera", Vector3(-0.86, 0, 2.62), 1.0], ["pasajero", Vector3(1.05, 0, 0.82), 1.0], ["pasajero", Vector3(-0.86, 0, -6.32), 1.0], ["pasajera", Vector3(1.05, 0, -3.1), -1.0]]: alguien(q[0], q[1], Vector2(0, q[2]), "sentado", ["sentado"]).set_meta("va", true)
	_refleja(futre, "futre"); futre_sin_cabeza()
	var r: SuCuerpo = SuCuerpo.new(); add_child(r); r.carga("josefa"); r.malla("hoja").visible = false; r.pone("trama", 0.5); _refl.append([r, j.josefa]); j.josefa.malla("hoja").visible = false
## Noventa y seis metros de montaña que empalman consigo mismos: la ladera de un lado, y del otro el barranco con el río.
func _monte() -> Array:
	var r := FastNoiseLite.new(); r.seed = 7; r.frequency = 0.035; r.fractal_octaves = 4; r.fractal_type = FastNoiseLite.FRACTAL_RIDGED; var f := FastNoiseLite.new(); f.seed = 3; f.frequency = 0.11; f.fractal_octaves = 3
	var X := PackedFloat32Array(); var x := -58.0; while x < 40.0: X.append(x); x += 1.0 if absf(x) < 30.0 else 2.0
	var alto_ := func(a: float, z: float) -> float:
		var g := z / 96.0 * TAU; var c := Vector3(a, cos(g) * 15.28, sin(g) * 15.28); var q := maxf(0.0, absf(a) - 2.9); var k := smoothstep(0.0, 9.0, q)
		if a < 0.0: return -1.25 + q * 0.44 + pow(q, 1.5) * 0.03 + k * (r.get_noise_3dv(c) * 4.2 + f.get_noise_3dv(c) * 1.3) + smoothstep(0.0, 2.5, q) * f.get_noise_3dv(c * 2.0) * 0.5
		return maxf(-9.6, -1.25 - minf(q, 16.0) * 0.56 + k * (r.get_noise_3dv(c) * 1.6 + f.get_noise_3dv(c)) + maxf(0.0, q - 22.0) * 0.5)
	var n := X.size(); var V := PackedVector3Array(); var N := PackedVector3Array(); var I := PackedInt32Array()
	for i in 97: for a in X: var z := float(i) - 48.0; V.append(Vector3(a, alto_.call(a, z), z)); N.append(Vector3(alto_.call(a - 0.7, z) - alto_.call(a + 0.7, z), 1.4, alto_.call(a, z - 0.7) - alto_.call(a, z + 0.7)).normalized())
	for i in 96: for k in n - 1: var a := i * n + k; I.append_array([a, a + 1, a + n, a + 1, a + n + 1, a + n])
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_NORMAL] = N; A[Mesh.ARRAY_INDEX] = I; var me := ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); var mt := ShaderMaterial.new(); mt.shader = load("res://iso_sueno/shaders/monte.gdshader"); return [me, mt]
func _letrero(en: Node3D, a: String, b: String) -> void:
	for q in [[a, 1.22], [b, 0.92]]: var e := Label3D.new(); e.text = q[0]; e.font = LETRA; e.font_size = 9; e.pixel_size = 1.0 / SuAjustes.PPM; e.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST; e.modulate = Color("1c1a20"); e.outline_size = 0; e.shaded = false; e.double_sided = false; en.add_child(e); e.position = Vector3(-2.65, q[1], -4.8); e.rotation.y = PI / 2
func _refleja(de: SuCuerpo, cual_: String) -> void: var r := SuCuerpo.new(); add_child(r); r.carga(cual_); r.pone("trama", 0.5); _refl.append([r, de])
## En el vidrio se ve la galera en las rodillas, el cuello blanco, y arriba nada.
func futre_sin_cabeza() -> void: var r: SuCuerpo = _refl[0][0]; var c := r.esq.find_bone("cabeza"); r.set_meta("sin", c)
func empieza() -> void: var J: SuJosefa = j.josefa; J.pos = Vector2(0.1, 5.6); J.mira = Vector2(0, -1); J.pisa = "paso-camina"; j.blanco = 1.0
func anda() -> bool: return not _sentada
func quieta() -> bool: return _sentada
func saca(p: Vector2, r: float) -> Vector2: return p.clamp(Vector2(-0.44 + r, -6.9), Vector2(0.84 - r, 6.7))
func camara() -> Vector3: return Vector3(-0.7, 1.1, clampf(j.josefa.pos.y, -4.4, 4.4)) if not _sentada else Vector3(-1.0, 1.1, -1.85)
func lugares() -> Array: return [[Vector3(-0.3, 1.5, -1.5), 0.85, "SENTARSE", _sienta]]
func _sienta() -> void: _sentada = true; j.josefa.puesta("sentada", ASIENTO, Vector2(0, -1), 0.3); futre.anima("mira", 1.0, 0.4); j.son.toca("papel", 0.3); j.despues(1.3, _pregunta)
func _pregunta() -> void:
	var l := []; if not _hablo.has("adonde"): l.append(["¿Adónde va este tren?", func(): _dice("adonde")])
	if not _hablo.has("lista"): l.append(["¿Yo estoy en la lista?", func(): _dice("lista")])
	if l.size() == 2: j.hud.elige(l)
	elif l.size() == 1: j.despues(1.4, l[0][1])
	else: j.despues(1.6, _nena)
func _dice(k: String) -> void: _hablo[k] = true; j.dice(k); futre.anima("mira" if k == "adonde" else "lee", 1.0, 0.4); j.despues(1.4, func(): if k == "lista": j.son.toca("papel", 0.6)); j.al_callar(_pregunta)
func _nena() -> void: _la_nave = 0.0; nave.visible = true; futre.anima("mira", 1.0, 0.5); j.dice("nena"); j.al_callar(func(): j.despues(2.2, func(): j.son.toca("silbato", 0.6); j.despues(1.5, func(): _tunel = 0.0; j.son.toca("golpe-musica", 0.5))))
func avanza(dt: float) -> void:
	var v := SuAjustes.VEL_TREN; j.blanco = move_toward(j.blanco, 0.0, dt * 1.6); j.son.sigue("marcha", 0.34 if _tunel < 0.0 else 0.7); if j.titulo > 0.0: return
	for m in _montes: m.position.z += v * dt; if m.position.z > 144.0: m.position.z -= 288.0
	for p in _postes: p.position.z += v * dt; if p.position.z > 60.0: p.position.z -= 130.0
	var tapa := 0.0
	for q in _pasan:
		var z: float = t * v - q[1]; q[0].position.z = z; q[0].visible = absf(z) < 62.0 and _tunel < 0.35; if q[2] == "cobertizo" and absf(z + 1.0) < 17.0: tapa = 0.75
	_tapado = move_toward(_tapado, tapa, dt * 4.0); _sol.light_energy = 1.25 * (1.0 - _tapado * (1.0 if fmod(t * v, 2.0) < 1.5 else 0.45)); if t * v > 560.0 and _la_nave < 0.0: for q in _pasan: q[1] += 520.0 # si se queda charlando, el viaje da otra vuelta
	if randf() < dt * 14.0: j.chispas.salta(Vector3(-0.6, 3.6, -11.0), 2, Color("c8c4c8"), 1.2, Vector3(-0.2, 0.7, 3.4), 2.0, 5.0, -0.2) # el humo de la máquina
	var s := sin(t * 9.6) * 0.012 + sin(t * 4.1) * 0.01; _lampara.light_energy = 1.1 + s * 6.0; if fmod(t, 1.3) < dt: j.sacude(0.7)
	for c in get_children(): if c is SuCuerpo and (c == futre or c.has_meta("va")): c.avanza(dt)
	for q in _refl:
		var r: SuCuerpo = q[0]; var d: SuCuerpo = q[1]; r.copia(d); r.position = Vector3(2.0 * VIDRIO - d.position.x + 0.45, d.position.y, d.position.z); r.scale = Vector3(-1, 1, 1); r.rotation.y = -d.rotation.y
		if r.has_meta("sin"): r.esq.set_bone_pose_scale(r.get_meta("sin"), Vector3.ONE * 0.001)
	if _la_nave >= 0.0: _la_nave += dt; nave.position = Vector3(-26.0, 9.0 + sin(t * 0.5) * 0.25, -21.0 + _la_nave * 1.9)
	if _tunel >= 0.0:
		_tunel += dt; var bo: Node3D = get_meta("boca"); bo.visible = true; bo.position.z = -13.0 + _tunel * v; var k := smoothstep(0.7, 1.6, _tunel); _sol.light_energy = 1.25 * (1.0 - k); aire(Color.BLACK, Color("8088b4"), 0.75 * (1.0 - k) + 0.05); final("bruma", 0.16 * (1.0 - k)); for m in _montes: m.visible = k < 0.6
		nave.visible = k < 0.6; _lampara.light_energy *= 1.0 if _tunel < 2.2 else (0.2 if fmod(_tunel, 0.22) < 0.12 else 0.9); if _tunel > 2.7: futre.visible = false; _refl[0][0].visible = false
		if _tunel > 3.7: _tunel = -9.0; j.son.toca("impacto", 0.9); j.corta(0.5)
