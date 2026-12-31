class_name SuRuinas
extends SuEscena
## 3. Las ruinas jesuíticas, adentro del cuadro de la sacristía, con el sol verde. Mientras camina, los arcos se rearman; si para, se caen. Al fondo está la campana. Nadie habla.

const ARCOS := [-7.0, -15.5, -24.0, -32.5]
const FIN := -41.0
var _arco: Array = [] ## por arco: lo armado que está, de 0 a 1
var _bloques: Array = [] ## [en pie, caído, arco, demora]
var _mm: MultiMesh
var _cielo: ShaderMaterial
var _telon: MeshInstance3D
var _campana: Node3D
var _toco := -1.0
var _mueve := 0.0
var _sonó := {}

func arma() -> void:
	giro = 45.0; angulo = -27.0; lejos = 60.0; alcance = 150.0; alto = 0.82; j.encuadra(); aire(Color("6a4a28"), Color("b89a70"), 0.62); sol(Color("d8f0a8"), 1.15, Vector3(0.35, -0.62, 0.9), true, 110.0); final("pintura", 1.0); final("filtro", Color(1.0, 0.97, 0.88)); final("resplandor", 0.6); final("rincon", 1.25)
	_cielo = ShaderMaterial.new(); _cielo.shader = load("res://iso_sueno/shaders/cielo.gdshader"); _telon = telon(_cielo, Vector2(60, 40), 145.0)
	var m := cosa(); var az := RandomNumberGenerator.new(); az.seed = 12
	# el pedazo de tierra: baldosas de piedra y ladrillo que flotan en el cuadro
	for i in range(-2, 24): for k in range(-3, 4): if absi(k) < 3 or az.randf() < 0.55: caja(Vector3(k * 2.0 + az.randf_range(-0.05, 0.05), -0.6 + az.randf_range(-0.04, 0.0), -i * 2.0), Vector3(1.98, 1.2, 1.98), Color("a8804e").lerp(Color("8a6238"), az.randf()), 0.22 if az.randf() < 0.5 else 0.42, m)
	for i in 26: var z := 3.0 - i * 1.9; for s: float in [-1.0, 1.0]: if az.randf() < 0.7: caja(Vector3(s * (5.3 + az.randf() * 0.8), 0.0, z), Vector3(1.0, az.randf_range(0.4, 2.6 if s < 0 else 0.9), 1.6), Color("b0885a").lerp(Color("8c5a3c"), az.randf()), 0.32 if az.randf() < 0.5 else 0.22, m)
	var l := []
	for a in ARCOS.size():
		_arco.append(0.0); var z: float = ARCOS[a]; var c := Color("c09a68") if a % 2 == 0 else Color("b07850"); var w := 2.0
		for s: float in [-1.0, 1.0]: for i in 6: for q in 2: l.append([Transform3D(Basis(), Vector3(s * (w + 0.38), 0.27 + i * 0.54, z + (q - 0.5) * 0.56)), a, c, i * 0.09])
		for i in 13: var g := PI * (i + 0.5) / 13.0; for q in 2: l.append([Transform3D(Basis(Vector3.BACK, g - PI / 2), Vector3(cos(g) * (w + 0.35), 3.2 + sin(g) * (w + 0.35), z + (q - 0.5) * 0.56)), a, c, 0.5 + 0.36 * sin(g)])
	_mm = MultiMesh.new(); _mm.transform_format = MultiMesh.TRANSFORM_3D; _mm.use_colors = true; _mm.mesh = caja_malla(Vector3(0.66, 0.52, 0.54), Color.WHITE, 0.22); _mm.instance_count = l.size(); var o := MultiMeshInstance3D.new(); o.multimesh = _mm; o.material_override = m; o.custom_aabb = AABB(Vector3(-12, -2, -60), Vector3(24, 14, 70)); add_child(o)
	for i in l.size():
		var q: Array = l[i]; var cae := Transform3D(Basis.from_euler(Vector3(az.randf() * 6.0, az.randf() * 6.0, az.randf() * 6.0)), Vector3(az.randf_range(-3.4, 3.4), 0.22 + absf(az.randfn(0.0, 0.32)), ARCOS[q[1]] + az.randfn(0.0, 0.75))); _bloques.append([q[0], cae, q[1], q[3]]); var k: Color = (q[2] as Color).srgb_to_linear() * az.randf_range(0.82, 1.12); k.a = 1.0; _mm.set_instance_color(i, k)
	_campana = Node3D.new(); add_child(_campana); _campana.position = Vector3(0, 0, FIN); for s: float in [-1.0, 1.0]: caja(Vector3(s * 1.5, 1.6, 0), Vector3(0.7, 3.2, 0.8), Color("c09a68"), 0.22, m, _campana)
	caja(Vector3(0, 3.4, 0), Vector3(4.0, 0.5, 0.9), Color("a87c50"), 0.22, m, _campana); var b := MeshInstance3D.new(); var cy := CylinderMesh.new(); cy.top_radius = 0.26; cy.bottom_radius = 0.56; cy.height = 0.9; cy.radial_segments = 12; var bm := StandardMaterial3D.new(); bm.albedo_color = Color("9a7434"); bm.roughness = 1.0; cy.material = bm; b.mesh = cy; b.position.y = 2.5; var p := Node3D.new(); p.position.y = 3.1; _campana.add_child(p); b.position.y = -0.6; p.add_child(b); _campana.set_meta("b", p); _pone()
func sale() -> void: _telon.queue_free()
func empieza() -> void: var J: SuJosefa = j.josefa; J.malla("hoja").visible = false; J.pos = Vector2(0, 1.5); J.mira = Vector2(0, -1); J.pisa = "paso-camina"; j.son.musica("res://musica/basilica.mp3", 0.28)
func anda() -> bool: return _toco < 0.0
func quieta() -> bool: return _toco >= 0.0
func camara() -> Vector3: var J: SuJosefa = j.josefa; return Vector3(J.pos.x * 0.5, 1.7, J.pos.y - 1.6)
func saca(p: Vector2, r: float) -> Vector2:
	var antes: float = j.josefa.pos.y; p = p.clamp(Vector2(-4.3, FIN + 0.9), Vector2(4.3, 3.6))
	for a in ARCOS.size(): var z: float = ARCOS[a]; if _arco[a] < SuAjustes.PASO and absf(p.y - z) < 1.25 + r and antes > z: p.y = maxf(p.y, minf(antes, z + 1.25 + r)) # el escombro no deja pasar hasta que vuelve a su lugar
	var l := []; for z: float in ARCOS: if absf(p.y - z) < 2.0: for s in [-1.0, 1.0]: l.append([s * 2.55, z, 0.55, 0.6])
	return fuera_cajas(p, r, l)
func lugares() -> Array: return [[Vector3(0, 2.2, FIN + 0.3), 2.0, "TOCAR LA CAMPANA", _toca]]
func _toca() -> void: _toco = 0.0; j.josefa.hacer("toma0"); j.son.toca("campana", 1.0); j.sacude(1.5)
func _pone() -> void:
	for i in _bloques.size(): var q: Array = _bloques[i]; var k := smoothstep(q[3] * 0.72, q[3] * 0.72 + 0.34, _arco[q[2]]); var p: Transform3D = (q[1] as Transform3D).interpolate_with(q[0], k); p.origin.y += sin(k * PI) * 0.5; _mm.set_instance_transform(i, p)
func avanza(dt: float) -> void:
	if j.titulo > 0.0: return
	var J: SuJosefa = j.josefa; var quiere: bool = j.controles.mueve.length() > 0.1 or _toco >= 0.0; _mueve = clampf(_mueve + (dt if quiere else -dt) * 6.0, 0.0, 1.0); var va := _mueve > 0.5
	for a in ARCOS.size():
		var cerca := absf(J.pos.y - ARCOS[a]) < 11.0 or _toco >= 0.0; var antes: float = _arco[a]; _arco[a] = clampf(antes + ((SuAjustes.ARMA if cerca else 0.0) if va else -SuAjustes.CAE) * dt, 0.0, 1.0)
		if antes > 0.5 and _arco[a] <= 0.5 and absf(J.pos.y - ARCOS[a]) < 14.0: j.son.toca("ladrillos", 0.6); j.sacude(1.6); for i in 8: j.chispas.salta(Vector3(randf_range(-3, 3), 0.5, ARCOS[a] + randf_range(-1, 1)), 3, Color("c8a878"), 1.6, Vector3.UP, 0.9, 3.0, 0.5)
		if antes < 0.4 and _arco[a] >= 0.4 and absf(J.pos.y - ARCOS[a]) < 14.0: j.son.toca("ladrillos", 0.22, null, 0.35)
	_pone(); var k := clampf((1.5 - J.pos.y) / (1.5 - FIN), 0.0, 1.0); var x := -J.pos.y * 0.06
	var r := lerpf(1.1, 2.7, k); if _toco >= 0.0: _toco += dt; r += pow(maxf(0.0, _toco - 0.9), 2.0) * 2.6; var b: Node3D = _campana.get_meta("b"); b.rotation.x = sin(_toco * 4.6) * 0.5 * exp(-_toco * 0.35); j.sacude(0.3); if _toco > 1.36 and _toco - dt <= 1.36: j.son.toca("campana", 0.8)
	_cielo.set_shader_parameter("radio", r); _cielo.set_shader_parameter("sol", Vector2(lerpf(5.4, 2.2, k), lerpf(5.2, 4.4, k))); _cielo.set_shader_parameter("corre", x)
	if _toco > 3.1: _toco = -99.0; _quieta = true; j.corta(0.1)
