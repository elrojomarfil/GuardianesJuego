class_name IsoMundo
extends Node3D
## El lugar: el terreno, el pasto, los árboles, la casa, la luz, y contra qué se choca. Todo sale de datos/, arte/ y modelos/campo.glb (herramientas/campo.py).

const LADO := 192.0
const N := 384
const TEX := ["adobe", "cal", "ladrillo", "teja", "chapa", "madera", "palo", "piso", "barro", "lisos", "letrero"]

var mapa: Dictionary
var alturas: PackedFloat32Array
var choques: Array = [] ## {c, m, r, x, y, alto, tipo}: r > 0 es un redondel; si no, un rectángulo de medio ancho m con ejes x, y
var grilla := {} ## por cuadrado de 4 metros, qué choques lo tocan
var agua: PackedVector2Array
var mat := {} ## los materiales, por nombre
var mat_mata: ShaderMaterial
var mat_suelo: ShaderMaterial
var _suelo: Image
var mat_hojas: ShaderMaterial
var objetos := {}
var rueda: Node3D
var huellas: Image ## por dónde pasó alguien: a qué hora y para dónde iba. Lo leen el pasto, el suelo y las hojas
var _huellas_t: ImageTexture
var _huellas_ya := false
var reloj := 0.0
var _sube_t := 0.0
var lampara: OmniLight3D
var der: Vector3
var arr: Vector3
var mira: Vector3

func arma(basis_camara: Basis) -> void:
	der = basis_camara.x; arr = basis_camara.y; mira = -basis_camara.z
	mapa = JSON.parse_string(FileAccess.get_file_as_string("res://iso/datos/mapa.json"))
	alturas = FileAccess.get_file_as_bytes("res://iso/datos/alturas.bin").to_float32_array()
	huellas = Image.create(HN, HN, false, Image.FORMAT_RGF); huellas.fill(Color(-999, 0, 0)); _huellas_t = ImageTexture.create_from_image(huellas)
	for p in mapa.agua: agua.append(Vector2(p[0], p[1]))
	_choques(); trancas.puerta = _uno_mas(Vector2(12.6, -30.68), Vector2(0.62, 0.18), 9.0); trancas.porton = _uno_mas(Vector2(20, -17.4), Vector2(3.3, 0.1), 1.3); tranca("puerta", true); tranca("porton", false)
	_luz(); _terreno(); _campo(); _pasto(); _arboles()

# ---------- alturas y choques ----------
func alto(x: float, z: float) -> float:
	var a := clampf((x / LADO + 0.5) * N, 0.0, N - 0.001); var b := clampf((z / LADO + 0.5) * N, 0.0, N - 0.001); var i := int(a); var j := int(b); a -= i; b -= j
	var k := j * (N + 1) + i; return lerpf(lerpf(alturas[k], alturas[k + 1], a), lerpf(alturas[k + N + 1], alturas[k + N + 2], a), b)

func en_puente(x: float, z: float) -> bool:
	var p: Array = mapa.puente; var d := Vector2(x - p[0], z - p[1]); var e := Vector2(cos(p[4]), -sin(p[4])); return absf(d.dot(e)) < p[2] and absf(d.dot(Vector2(-e.y, e.x))) < p[3]

## La altura de donde se pisa: el puente y los pisos de la casa cuentan.
func piso(x: float, z: float) -> float:
	if en_puente(x, z): return maxf(alto(x, z), mapa.puente[5])
	if x > 8.8 and x < 22.2 and z > -38.0 and z < -27.7: return 0.12
	return alto(x, z)

func en_el_agua(x: float, z: float) -> bool:
	if en_puente(x, z): return false
	var p := Vector2(x, z); var i := clampi(int((x + 98.0) / 196.0 * agua.size()), 0, agua.size() - 1)
	for k in range(maxi(0, i - 22), mini(agua.size(), i + 23)): if agua[k].distance_squared_to(p) < 0.95: return true
	return false

const HN := 256 ## cuadraditos de huella por lado: uno cada 25 centímetros
const HL := 64.0 ## metros que cubre: es una ventana que va con el jugador y da la vuelta
var _borra := Vector2i(99999, 0) ## hasta dónde está limpia
## Pisa el pasto en un redondel; queda aplastado hacia donde iba y se levanta de a poco.
func pisa(p: Vector2, r: float, va: Vector2) -> void:
	var c := p / HL * HN; var n := r / HL * HN; var a := va.angle() / TAU + 0.5
	for y in range(floori(c.y - n), ceili(c.y + n) + 1):
		for x in range(floori(c.x - n), ceili(c.x + n) + 1):
			if Vector2(x + 0.5, y + 0.5).distance_to(c) <= maxf(n, 0.75): huellas.set_pixel(posmod(x, HN), posmod(y, HN), Color(reloj, a, 0)); _huellas_ya = true
## Lo que entra en la ventana por un borde, entra sin pisar.
func _corre_ventana(p: Vector2) -> void:
	var c := Vector2i((p / HL * HN).floor()); var limpio := Color(-999, 0, 0)
	if absi(c.x - _borra.x) > HN / 2 or absi(c.y - _borra.y) > HN / 2: huellas.fill(limpio); _borra = c; _huellas_ya = true; return
	while _borra.x != c.x: var d := signi(c.x - _borra.x); _borra.x += d; huellas.fill_rect(Rect2i(posmod(_borra.x + d * (HN / 2 - 1), HN), 0, 1, HN), limpio)
	while _borra.y != c.y: var d := signi(c.y - _borra.y); _borra.y += d; huellas.fill_rect(Rect2i(0, posmod(_borra.y + d * (HN / 2 - 1), HN), HN, 1), limpio)
## La misma cuenta que shaders/viento.gdshaderinc: cuánto sopla ahí, de 0 a 1.
const VIENTO := Vector2(0.93, -0.37)
func racha(p: Vector2) -> float:
	var s := p.dot(VIENTO); var l := p.dot(Vector2(0.37, 0.93)); var t := reloj
	return smoothstep(0.30, 0.95, 0.5 + 0.5 * sin(s * 0.26 - t * 1.75 + 1.5 * sin(l * 0.13 + t * 0.11))) * (0.62 + 0.38 * sin(l * 0.21 - s * 0.05 + t * 0.31))
func avanza(dt: float, p: Vector2) -> void:
	reloj += dt; _sube_t -= dt; _corre_ventana(p); _siembra(p, 1); for m: ShaderMaterial in [mat_mata, mat_hojas, mat_suelo]: m.set_shader_parameter("reloj", reloj)
	if _huellas_ya and _sube_t <= 0.0: _huellas_ya = false; _sube_t = 0.08; _huellas_t.update(huellas)
## Cuánto pasto alto hay ahí, de 0 a 1.
func pasto_alto(p: Vector2) -> float: var M := _suelo.get_width(); return _suelo.get_pixel(clampi(int((p.x / LADO + 0.5) * M), 0, M - 1), clampi(int((p.y / LADO + 0.5) * M), 0, M - 1)).g

func adentro(x: float, z: float) -> int: ## 1 la casa, 2 el galpón
	if x > 8.6 and x < 22.4 and z > -38.2 and z < -27.4: return 1
	if x > 26.8 and x < 36.2 and z > -41.2 and z < -34.0: return 2
	return 0

## Para ir de p a q sin quedarse contra una pared o el cerco: el próximo punto (la puerta de adentro, la de la casa o la tranquera).
func camino(p: Vector2, q: Vector2, quien: Object = null) -> Vector2:
	if quien is IsoPoseido and quien.entrada >= 0: return q # de noche van derecho a lo que golpean
	var cuarto := func(a: Vector2) -> int: return 0 if a.x < 9.0 or a.x > 22.0 or a.y < -38.0 or a.y > -30.6 else 1 if a.x < 15.6 else 2
	var a: int = cuarto.call(p); var b: int = cuarto.call(q)
	if a != b:
		if a == 2: return _puerta(p, Vector2(15.6, -32.4), Vector2(-0.7, 0))
		if a == 1: return _puerta(p, Vector2(15.6, -32.4), Vector2(0.7, 0)) if b == 2 else _puerta(p, Vector2(12.6, -30.68), Vector2(0, 0.7))
		if patio(p): return _puerta(p, Vector2(12.6, -30.68), Vector2(0, -0.7))
	if patio(p) != patio(q): return _puerta(p, paso, Vector2(0, 0.8 if patio(p) else -0.8))
	return q
var paso := Vector2(20.0, -17.4) ## por dónde se entra al patio: la tranquera, o el cerco caído si está cerrada
func patio(p: Vector2) -> bool: return p.x > 3.0 and p.x < 41.0 and p.y > -45.0 and p.y < -17.4
## Primero se pone enfrente, después la cruza.
func _puerta(p: Vector2, c: Vector2, d: Vector2) -> Vector2: var n := d.normalized(); var e := p - c; return c + d if absf(e.dot(Vector2(-n.y, n.x))) < 0.35 else c - d

var trancas := {} ## la puerta de la casa y la tranquera: chocan solo si están cerradas
func _uno_mas(c: Vector2, m: Vector2, alto_: float) -> int:
	var n := choques.size(); choques.append({"c": c, "m": m, "r": 0.0, "x": Vector2.RIGHT, "y": Vector2(0, 1), "alto": 0.0, "cerrada": alto_, "tipo": "tranca"})
	for i in range(floori((c.x - m.x - 1) / 4), floori((c.x + m.x + 1) / 4) + 1): for k in range(floori((c.y - m.y - 1) / 4), floori((c.y + m.y + 1) / 4) + 1): var q := Vector2i(i, k); if not grilla.has(q): grilla[q] = PackedInt32Array()
	for i in range(floori((c.x - m.x - 1) / 4), floori((c.x + m.x + 1) / 4) + 1): for k in range(floori((c.y - m.y - 1) / 4), floori((c.y + m.y + 1) / 4) + 1): grilla[Vector2i(i, k)].append(n)
	return n
func tranca(cual: String, si: bool) -> void: var c: Dictionary = choques[trancas[cual]]; c.alto = c.cerrada if si else -1.0
func cerrada(cual: String) -> bool: return choques[trancas[cual]].alto > 0.0

func _choques() -> void:
	for q in mapa.choca:
		var c := {"c": Vector2(q[0], q[1]), "m": Vector2(q[2], q[3]), "r": q[2] if q[3] == 0 else 0.0, "x": Vector2(cos(q[4]), -sin(q[4])), "y": Vector2(sin(q[4]), cos(q[4])), "alto": q[5], "tipo": q[6]}
		var n := choques.size(); choques.append(c); var e: Vector2 = Vector2.ONE * c.r if c.r > 0 else (c.x * c.m.x).abs() + (c.y * c.m.y).abs()
		for i in range(floori((c.c.x - e.x - 1) / 4), floori((c.c.x + e.x + 1) / 4) + 1):
			for j in range(floori((c.c.y - e.y - 1) / 4), floori((c.c.y + e.y + 1) / 4) + 1):
				var k := Vector2i(i, j); if not grilla.has(k): grilla[k] = PackedInt32Array()
				grilla[k].append(n)

## Saca a un redondel de radio r de adentro de las cosas. Con salta, pasa por arriba de los cercos. Devuelve el lugar nuevo.
func saca(p: Vector2, r: float, salta := 0.0) -> Vector2:
	for v in 2:
		for n in grilla.get(Vector2i(floori(p.x / 4), floori(p.y / 4)), PackedInt32Array()):
			var c: Dictionary = choques[n]; if c.alto < 0.0 or (c.alto < salta + 0.65 and salta > 0.0): continue
			var d: Vector2 = p - c.c
			if c.r > 0.0:
				var l := d.length(); if l < c.r + r: p = c.c + (d / l if l > 0.01 else Vector2.RIGHT) * (c.r + r)
				continue
			var a := d.dot(c.x); var b := d.dot(c.y); var ca := clampf(a, -c.m.x, c.m.x); var cb := clampf(b, -c.m.y, c.m.y); var e := Vector2(a - ca, b - cb); var l2 := e.length()
			if l2 >= r: continue
			if l2 > 0.001: e = e / l2 * r; a = ca + e.x; b = cb + e.y
			elif c.m.x - absf(a) < c.m.y - absf(b): a = signf(a) * (c.m.x + r)
			else: b = signf(b) * (c.m.y + r)
			p = c.c + c.x * a + c.y * b
	var t := 91.5; return p.clamp(Vector2(-t, -t), Vector2(t, t))

## Hasta dónde llega un tiro o una mirada de a a b sin pegar en algo más alto que y. Devuelve la fracción, de 0 a 1.
func corta(a: Vector2, b: Vector2, y := 1.2) -> float:
	var l := a.distance_to(b); var n := maxi(1, int(l / 0.3))
	for i in range(1, n + 1):
		var p := a.lerp(b, float(i) / n)
		for k in grilla.get(Vector2i(floori(p.x / 4), floori(p.y / 4)), PackedInt32Array()):
			var c: Dictionary = choques[k]; if c.alto < y: continue
			var d: Vector2 = p - c.c
			if (c.r > 0.0 and d.length() < c.r) or (c.r == 0.0 and absf(d.dot(c.x)) < c.m.x and absf(d.dot(c.y)) < c.m.y): return float(i - 1) / n
	return 1.0

## Si se puede ir derecho, con un cuerpo de ese radio.
func despejado(a: Vector2, b: Vector2, r: float) -> bool:
	var n := maxi(1, int(a.distance_to(b) / 0.4))
	for i in range(1, n): var p := a.lerp(b, float(i) / n); if saca(p, r).distance_to(p) > 0.02: return false
	return true
## Abajo de un algarrobo, entre los álamos o metido en la parra.
func a_la_sombra(p: Vector2) -> bool: return mapa.algarrobos.any(func(a): return Vector2(a[0], a[2]).distance_to(p) < a[3] * 0.9) or mapa.alamos.any(func(a): return Vector2(a[0], a[2]).distance_to(p) < 1.3) or mapa.parra.any(func(a): return Vector2(a[0], a[2]).distance_to(p) < 0.9)

# ---------- lo que se ve ----------
var sol: DirectionalLight3D
var ambiente: Environment
var final: ShaderMaterial
var luces := {} ## las de la casa
var _hora := -1.0
func _luz() -> void:
	sol = DirectionalLight3D.new(); sol.shadow_enabled = true; sol.shadow_bias = 0.04; sol.shadow_normal_bias = 1.2; sol.shadow_opacity = 0.96
	sol.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; sol.directional_shadow_max_distance = 78.0; sol.directional_shadow_fade_start = 1.0; add_child(sol)
	for q in [["mesa", Vector3(12.5, 1.9, -34.3), 7.0], ["pieza", Vector3(18.9, 1.7, -35.4), 7.0], ["hogar", Vector3(10.7, 1.0, -36.3), 9.0], ["afuera", Vector3(14.0, 1.7, -28.6), 8.0]]:
		var l := OmniLight3D.new(); l.position = q[1]; l.light_color = Color("ff9440") if q[0] == "hogar" else Color("ffb060"); l.omni_range = q[2]; l.omni_attenuation = 1.2; add_child(l); luces[q[0]] = l
	lampara = luces.mesa
## De qué hora es: 0 la tarde, 1 el sol que se va, 2 la noche, 3 el alba.
func hora(h: float) -> void:
	if is_equal_approx(h, _hora): return
	_hora = h; var a: Dictionary = IsoAjustes.HORAS[int(h)]; var b: Dictionary = IsoAjustes.HORAS[mini(int(h) + 1, 3)]; var k := fmod(h, 1.0); var c := func(n: String) -> Color: return (a[n] as Color).lerp(b[n], k)
	sol.light_color = c.call("sol"); sol.light_energy = lerpf(a.fuerza, b.fuerza, k); sol.basis = Basis.looking_at(-(a.asol as Vector3).lerp(b.asol, k).normalized()); ambiente.ambient_light_color = c.call("sombra"); ambiente.ambient_light_energy = lerpf(a.sombra_fuerza, b.sombra_fuerza, k)
	final.set_shader_parameter("color_sol", c.call("aire")); final.set_shader_parameter("color_bruma", c.call("bruma")); final.set_shader_parameter("rayos", lerpf(a.rayos, b.rayos, k)); final.set_shader_parameter("bruma", lerpf(a.niebla, b.niebla, k))
## fuego: 0 a 1. Las llamas tiemblan.
func casa_prendida(fuego: float) -> void:
	var de_noche := clampf(1.0 - absf(_hora - 2.0) * 1.2, 0.0, 1.0); var t := Time.get_ticks_msec() * 0.001; var ll := 0.86 + 0.09 * sin(t * 9.0) + 0.06 * sin(t * 23.0)
	luces.mesa.light_energy = lerpf(2.4, 1.5, de_noche) * ll * (1.0 if fuego > 0.0 else 0.6); luces.pieza.light_energy = lerpf(1.3, 0.9, de_noche); luces.hogar.light_energy = 3.2 * ll * sqrt(fuego); luces.afuera.light_energy = 1.1 * de_noche * ll

func _material(sombra: String, pone := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://iso/shaders/%s.gdshader" % sombra)
	for k in pone: m.set_shader_parameter(k, pone[k])
	return m
func _arte(n: String) -> Texture2D: return load("res://iso/arte/%s.png" % n)

func _terreno() -> void:
	mat_suelo = _material("suelo", {"huellas": _huellas_t, "mapa": _arte("suelo"), "pasto": _arte("pasto"), "tierra": _arte("tierra"), "barro": _arte("barro"), "ruido": _arte("ruido"), "der": der, "arr": arr, "ppm": IsoAjustes.PPM}); var m := mat_suelo; var paso := LADO / N; var T := 32
	var normal := func(i: int, j: int) -> Vector3:
		var f := func(a: int, b: int) -> float: return alturas[clampi(b, 0, N) * (N + 1) + clampi(a, 0, N)]
		return Vector3(f.call(i - 1, j) - f.call(i + 1, j), paso * 2.0, f.call(i, j - 1) - f.call(i, j + 1)).normalized()
	var ind := PackedInt32Array()
	for j in T: for i in T: var a := j * (T + 1) + i; ind.append_array([a, a + 1, a + T + 1, a + 1, a + T + 2, a + T + 1])
	for cj in N / T:
		for ci in N / T:
			var v := PackedVector3Array(); var n := PackedVector3Array()
			for j in T + 1: for i in T + 1: var x := ci * T + i; var z := cj * T + j; v.append(Vector3(x * paso - LADO / 2, alturas[z * (N + 1) + x], z * paso - LADO / 2)); n.append(normal.call(x, z))
			var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = n; a[Mesh.ARRAY_INDEX] = ind; var me := ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); var o := MeshInstance3D.new(); o.mesh = me; o.material_override = m; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(o)
	# más allá del alambrado sigue el campo
	var lejos := MeshInstance3D.new(); var p := PlaneMesh.new(); p.size = Vector2(400, 400); lejos.mesh = p; lejos.position.y = -1.6; lejos.material_override = m; lejos.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(lejos)

func _campo() -> void:
	var c: Node3D = load("res://iso/modelos/campo.glb").instantiate(); add_child(c)
	for t in TEX: mat[t] = _material("mundo", {"dibujo": _arte(t)})
	for o: MeshInstance3D in c.find_children("*", "MeshInstance3D"):
		objetos[String(o.name)] = o; var tapa := String(o.name).begins_with("muros") or String(o.name).begins_with("techo") or String(o.name).begins_with("tapa") or String(o.name).begins_with("ventana") or String(o.name).begins_with("rota")
		for i in o.mesh.get_surface_count():
			var n: String = o.mesh.surface_get_material(i).resource_name
			if n == "agua": o.set_surface_override_material(i, _material("agua", {"ruido": _arte("ruido")})); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; continue
			var m: ShaderMaterial = mat[n]
			if tapa: m = m.duplicate(); m.set_shader_parameter("recorta", 1.0)
			if n == "lisos" and not tapa: m.set_shader_parameter("brilla", 0.06)
			o.set_surface_override_material(i, m)
	for n: String in objetos: if n.begins_with("cosa_"): objetos[n].visible = false
	rueda = Node3D.new(); add_child(rueda); var q: Array = mapa.lugares.molino; rueda.position = Vector3(q[0], q[1], q[2]); rueda.rotation.y = 0.9
	for n in ["rueda_molino", "cola_molino"]: objetos[n].reparent(rueda, false); objetos[n].transform = Transform3D(Basis(), Vector3(0, 0, 0.45))
	var ch: Node3D = load("res://iso/modelos/chata.glb").instantiate(); ch.position = Vector3(33.2, 0.0, -23.6); ch.rotation_degrees.y = 24; add_child(ch); var mc := _material("cuerpo")
	for o: MeshInstance3D in ch.find_children("*", "MeshInstance3D"): o.material_override = mc

func muestra(que: String, si: bool) -> void: objetos[que].visible = si
## Una copia de algo de lo que se lleva en brazos.
func cosa(que: String) -> MeshInstance3D: var o: MeshInstance3D = objetos["cosa_" + que].duplicate(); o.visible = true; return o
func materiales(objeto: String) -> Array: var o: MeshInstance3D = objetos[objeto]; return range(o.mesh.get_surface_count()).map(func(i): return o.get_surface_override_material(i))

func _cartel(w: float, h: float, desde: float, variantes: int) -> ArrayMesh:
	var a := []; a.resize(Mesh.ARRAY_MAX); var x := w / 2; a[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-x, desde, 0), Vector3(x, desde, 0), Vector3(x, desde + h, 0), Vector3(-x, desde + h, 0)]); a[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]); a[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP]); a[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 2, 1, 0, 3, 2])
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m
func _muchos(malla: Mesh, m: Material, datos: PackedFloat32Array, caja: AABB, sombra: bool) -> void:
	if datos.is_empty(): return
	var u := MultiMesh.new(); u.transform_format = MultiMesh.TRANSFORM_3D; u.use_colors = true; u.use_custom_data = true; u.mesh = malla; u.instance_count = datos.size() / 20; u.buffer = datos
	var o := MultiMeshInstance3D.new(); o.multimesh = u; o.material_override = m; o.custom_aabb = caja; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if sombra else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(o)
func _uno(d: PackedFloat32Array, p: Vector3, c: Color, q: Vector4) -> void: d.append_array([1, 0, 0, p.x, 0, 1, 0, p.y, 0, 0, 1, p.z, c.r, c.g, c.b, 1, q.x, q.y, q.z, q.w])

func _pasto() -> void:
	var im: Image = _arte("suelo").get_image(); if im.is_compressed(): im.decompress()
	_suelo = im
	var M := im.get_width(); mat_mata = _material("mata", {"huellas": _huellas_t, "dibujo": _arte("matas"), "ppm": IsoAjustes.PPM, "der": der}); var malla := _cartel(20, 30, -1, 8); var az := RandomNumberGenerator.new(); az.seed = 5; var ru := FastNoiseLite.new(); ru.frequency = 0.05; ru.seed = 3
	_matas = [malla, az, ru]
const B := 8.0 ## metros de cada cantero
const CANTEROS := 24
var _matas: Array = []
var _sembrado := {}
## Siembra los canteros que faltan alrededor, de a pocos por cuadro.
func _siembra(p: Vector2, cuantos: int) -> void:
	var c := Vector2i(((p + Vector2(LADO, LADO) / 2) / B).floor())
	for r in 4:
		for j in range(-r, r + 1):
			for i in range(-r, r + 1):
				if maxi(absi(i), absi(j)) != r: continue
				var k := c + Vector2i(i, j); if _sembrado.has(k) or k.x < 0 or k.y < 0 or k.x >= CANTEROS or k.y >= CANTEROS: continue
				_sembrado[k] = true; _cantero(k); cuantos -= 1; if cuantos <= 0: return
func _cantero(q: Vector2i) -> void:
	var K := [Color("4a6229"), Color("628036"), Color("7f9444"), Color("a49c54")].map(func(c): return c.srgb_to_linear()); var im := _suelo; var M := im.get_width(); var az: RandomNumberGenerator = _matas[1]; var ru: FastNoiseLite = _matas[2]; az.seed = q.x * 31 + q.y * 977
	var d := PackedFloat32Array(); var x0 := q.x * B - LADO / 2; var z0 := q.y * B - LADO / 2
	for i in 330:
		var x := x0 + az.randf() * B; var z := z0 + az.randf() * B; var s := im.get_pixel(clampi(int((x / LADO + 0.5) * M), 0, M - 1), clampi(int((z / LADO + 0.5) * M), 0, M - 1)); var g := s.g; var r := az.randf()
		if r > g * 1.05 + 0.10 * (1.0 - s.r) - s.r * 0.12: continue
		if adentro(x, z) == 1: continue
		var n := ru.get_noise_2d(x, z) + az.randf_range(-0.22, 0.22); var alta := g > 0.45 + az.randf_range(-0.12, 0.12); var v := az.randi_range(4, 5); var flor := 0.0
		if alta: v = az.randi_range(0, 3); if az.randf() < 0.10: v = 7
		if az.randf() < 0.035 and n > 0.0: v = 6; flor = 1.0 if az.randf() < 0.6 else 0.0
		var t := clampf(1.15 + n * 2.6 + (0.45 if v == 7 else 0.0) + (0.25 if alta else -0.2), 0.0, 2.99); _uno(d, Vector3(x, alto(x, z), z), K[int(t)].lerp(K[int(t) + 1], fmod(t, 1.0)) * (0.55 + 0.45 * s.a), Vector4(v, flor, 0, 0))
	_muchos(_matas[0], mat_mata, d, AABB(Vector3(x0 - 1, -2, z0 - 1), Vector3(B + 2, 5, B + 2)), false)

func _arboles() -> void:
	mat_hojas = _material("hoja", {"huellas": _huellas_t, "dibujo": _arte("hojas"), "ppm": IsoAjustes.PPM}); var malla := _cartel(32, 32, -16, 4); var az := RandomNumberGenerator.new(); az.seed = 11; var por := {}
	var mete := func(p: Vector3, c: Color, n: Vector3, v: int) -> void:
		var k := Vector2i(floori(p.x / 21.4), floori(p.z / 21.4)); if not por.has(k): por[k] = []
		por[k].append([p, c, n, v])
	var al := [Color("3f5c2c"), Color("527438"), Color("6c8a42")]; var ag := [Color("3e522a"), Color("506a34"), Color("68803e")]; var pa := [Color("466a2c"), Color("5e8436"), Color("80983e")]
	for a in mapa.alamos:
		var t: float = a[3]; var tono := az.randf()
		for i in int(t * 5.5):
			var k := az.randf(); var r := 0.62 * sin(PI * pow(k, 0.6)) + 0.08; var g := az.randf() * TAU; var n := Vector3(cos(g), 0.35 + k * 0.5, sin(g)); mete.call(Vector3(a[0], a[1] + 0.9 + k * (t - 1.2), a[2]) + Vector3(cos(g), 0, sin(g)) * r, al[clampi(int(tono * 1.6 + az.randf() * 1.6), 0, 2)].srgb_to_linear(), n, az.randi_range(0, 1))
	for a in mapa.algarrobos:
		var r: float = a[3]
		for i in int(r * r * 9.0):
			var g := az.randf() * TAU; var q := sqrt(az.randf()); var y := az.randf(); var n := Vector3(cos(g) * q, 0.15 + y, sin(g) * q); mete.call(Vector3(a[0], a[1] + r * 0.85, a[2]) + Vector3(cos(g) * q * r, (y * 0.62 * sqrt(maxf(0.0, 1.0 - q * q * 0.8)) + az.randf() * 0.1) * r, sin(g) * q * r), ag[az.randi_range(0, 2)].srgb_to_linear(), n, 3)
	for a in mapa.parra:
		for i in 7: var o := Vector3(az.randf_range(-0.75, 0.75), az.randf_range(0.75, 1.65), az.randf_range(-0.22, 0.22)); mete.call(Vector3(a[0], a[1], a[2]) + o, pa[az.randi_range(0, 2)].srgb_to_linear(), Vector3(az.randf_range(-0.4, 0.4), o.y - 0.7, signf(o.z) * 0.9), 2)
	for k: Vector2i in por:
		var d := PackedFloat32Array(); for q in por[k]: _uno(d, q[0], q[1], Vector4(q[2].x, q[2].y, q[2].z, q[3]))
		_muchos(malla, mat_hojas, d, AABB(Vector3(k.x * 21.4 - 1, -2, k.y * 21.4 - 1), Vector3(23.4, 14, 23.4)), true)
