class_name Iso5Mundo
extends Node3D
## La Alem de noche: la calle, los frentes, los árboles, las luces, y contra qué se choca. Todo sale de datos/, arte/ y modelos/ciudad.glb (herramientas/ciudad.py).

const Pintadas := preload("res://iso_pintadas/scripts/pintadas.gd")
var mapa: Dictionary
var suf := "" ## qué calle es: vacío, Alem; "-garibaldi", la de la vuelta (herramientas/garibaldi.py). Van con ese nombre sus datos y sus dibujos
var x0 := 0.0; var z0 := 0.0; var ancho := 0.0; var fondo := 0.0; var pm := 4.0
var _piso: PackedByteArray
var _pw := 0; var _ph := 0
var choques: Array = [] ## {c, m, r, x, y, alto, tipo}: r > 0 es un redondel; si no, un rectángulo de medio ancho m con ejes x, y
var grilla := {} ## por cuadrado de 4 metros, qué choques lo tocan
var mat := {} ## los materiales, por nombre
var mat_mata: ShaderMaterial
var mat_suelo: ShaderMaterial
var mat_hojas: ShaderMaterial
var _suelo: Image
var objetos := {}
var huellas: Image ## por dónde pasó alguien: a qué hora y para dónde iba. Lo leen el pasto y las hojas
var _huellas_t: ImageTexture
var _huellas_ya := false
var reloj := 0.0
var _sube_t := 0.0
var der: Vector3
var arr: Vector3
var mira: Vector3
var recortan: Array[ShaderMaterial] = [] ## los que se abren alrededor de Tomero
var luces: Array = [] ## {n, base, tipo, halo, pos, color}
var cales: Node3D ## la calesita
var camioneta: Node3D ## la que quedó chocada
var lejanos: Array[MeshInstance3D] = [] ## lo que solo se ve con la cámara de lejos
var pausa_calesita := 1.0

func arma(b: Basis) -> void:
	der = b.x; arr = b.y; mira = -b.z
	mapa = JSON.parse_string(FileAccess.get_file_as_string("res://iso_cap5/datos/mapa%s.json" % suf)); var q: Array = mapa.marco; x0 = q[0]; z0 = q[1]; ancho = q[2]; fondo = q[3]; pm = q[4]; _pw = int(ancho * pm); _ph = int(fondo * pm)
	_piso = FileAccess.get_file_as_bytes("res://iso_cap5/datos/piso%s.bin" % suf).decompress(_pw * _ph, FileAccess.COMPRESSION_DEFLATE)
	huellas = Image.create(HN, HN, false, Image.FORMAT_RGF); huellas.fill(Color(-999, 0, 0)); _huellas_t = ImageTexture.create_from_image(huellas)
	_choques(); _caminos(); _luz(); _ciudad(); _pasto(); _arboles()

func lugar(n: String) -> Vector3: var q: Array = mapa.lugares[n]; return Vector3(q[0], q[1], q[2]) if q.size() > 2 else Vector3(q[0], 0.15, q[1])
func lugar_en(p: Vector2) -> Vector3: return Vector3(p.x, 0.15, p.y)
func lugar2(n: String) -> Vector2: var q := lugar(n); return Vector2(q.x, q.z)
## Un punto de Alem: la x, y cuánto corrido del medio (hacia el norte, positivo).
func alem(x: float, fuera := 0.0) -> Vector2:
	var l: Array = mapa.alem; var c := func(u: float) -> float:
		for i in l.size() - 1: if u <= l[i + 1][0] or i == l.size() - 2: return lerpf(l[i][1], l[i + 1][1], clampf((u - l[i][0]) / (l[i + 1][0] - l[i][0]), 0.0, 1.0))
		return 0.0
	var d := Vector2(2.0, c.call(x + 1) - c.call(x - 1)).normalized(); return Vector2(x + d.y * fuera, c.call(x) - d.x * fuera)

# ---------- alturas y choques ----------
func alto(x: float, z: float) -> float: return _piso[clampi(int((z - z0) * pm), 0, _ph - 1) * _pw + clampi(int((x - x0) * pm), 0, _pw - 1)] * 0.02 - 1.0
func piso(x: float, z: float) -> float: return alto(x, z)

const HN := 256 ## cuadraditos de huella por lado: uno cada 25 centímetros
const HL := 64.0 ## metros que cubre: es una ventana que va con el jugador y da la vuelta
var _borra := Vector2i(99999, 0)
## Pisa el pasto en un redondel; queda aplastado hacia donde iba y se levanta de a poco.
func pisa(p: Vector2, r: float, va: Vector2) -> void:
	var c := p / HL * HN; var n := r / HL * HN; var a := va.angle() / TAU + 0.5
	for y in range(floori(c.y - n), ceili(c.y + n) + 1):
		for x in range(floori(c.x - n), ceili(c.x + n) + 1):
			if Vector2(x + 0.5, y + 0.5).distance_to(c) <= maxf(n, 0.75): huellas.set_pixel(posmod(x, HN), posmod(y, HN), Color(reloj, a, 0)); _huellas_ya = true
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
	_prende(p, dt); _girar(dt)
func _dato(p: Vector2) -> Color: return _suelo.get_pixel(clampi(int((p.x - x0) * pm), 0, _pw - 1), clampi(int((p.y - z0) * pm), 0, _ph - 1))
func pasto_alto(p: Vector2) -> float: return _dato(p).g
func en_pasto(p: Vector2) -> bool: return _dato(p).r < 0.5

const TECHOS := {"suelas_caja": "suelas_techo", "carpa_caja": "carpa_techo"} ## a dónde se entra, y qué se abre
func techo() -> String:
	for k in TECHOS: if mapa.lugares.has(k): return k
	return ""
func adentro(x: float, z: float) -> int: ## 1: el almacén de suelas, o la carpa grande
	var k := techo(); if k == "": return 0
	var q: Array = mapa.lugares[k]; var d := Vector2(x - q[0], z - q[1]); return 1 if absf(d.dot(Vector2(cos(q[4]), -sin(q[4])))) < q[2] and absf(d.dot(Vector2(sin(q[4]), cos(q[4])))) < q[3] else 0

# ---------- por dónde se va ----------
var _astar := AStarGrid2D.new()
const PASO := 0.5
func _caminos() -> void:
	_astar.region = Rect2i(0, 0, int(ancho / PASO), int(fondo / PASO)); _astar.cell_size = Vector2(PASO, PASO); _astar.offset = Vector2(x0, z0) + Vector2(PASO, PASO) / 2; _astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES; _astar.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE; _astar.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE; _astar.update()
	for c in choques:
		var e: Vector2 = Vector2.ONE * c.r if c.r > 0 else (c.x * c.m.x).abs() + (c.y * c.m.y).abs(); e += Vector2.ONE * 0.6; var a := _celda(c.c - e); var b := _celda(c.c + e)
		for i in range(a.x, b.x + 1): for k in range(a.y, b.y + 1): if _astar.is_in_boundsv(Vector2i(i, k)) and _dentro(c, _astar.get_point_position(Vector2i(i, k)), 0.32): _astar.set_point_solid(Vector2i(i, k), true)
func _celda(p: Vector2) -> Vector2i: return Vector2i(((p - Vector2(x0, z0)) / PASO).floor())
func _dentro(c: Dictionary, p: Vector2, r: float) -> bool:
	var d: Vector2 = p - c.c; if c.r > 0.0: return d.length() < c.r + r
	return absf(d.dot(c.x)) < c.m.x + r and absf(d.dot(c.y)) < c.m.y + r
func _libre(p: Vector2) -> Vector2i:
	var c := _celda(p).clamp(Vector2i.ZERO, _astar.region.size - Vector2i.ONE); if not _astar.is_point_solid(c): return c
	for r in range(1, 5): for i in range(-r, r + 1): for k in range(-r, r + 1): var q := c + Vector2i(i, k); if _astar.is_in_boundsv(q) and not _astar.is_point_solid(q): return q
	return c
var _rutas := {}
## Para ir de p a q sin quedarse contra un auto o una pared: el próximo punto. quien: el que camina, para no buscar todo de nuevo cada vez.
func camino(p: Vector2, q: Vector2, quien: Object = null) -> Vector2:
	if despejado(p, q, 0.3): return q
	var id := quien.get_instance_id() if quien else 0; var r: Dictionary = _rutas.get(id, {})
	if r.is_empty() or r.a.distance_to(q) > 1.2 or reloj - r.t > 2.5: r = {"a": q, "t": reloj + randf() * 0.5, "l": _astar.get_point_path(_libre(p), _libre(q), true)}; _rutas[id] = r
	var l: PackedVector2Array = r.l; if l.is_empty(): return q
	var k := 0; var m := 1e9
	for i in mini(l.size(), 40): var d := l[i].distance_squared_to(p); if d < m: m = d; k = i
	var s := mini(k + 1, l.size() - 1); for i in range(mini(k + 7, l.size() - 1), k, -1): if despejado(p, l[i], 0.28): s = i; break
	if k > 6: r.l = l.slice(k - 1)
	return l[s] if s < l.size() - 1 else q
## Si se puede ir derecho, con un cuerpo de ese radio.
func despejado(a: Vector2, b: Vector2, r: float) -> bool:
	var l := a.distance_to(b); if l > 26.0: return false
	var n := maxi(1, int(l / 0.4))
	for i in range(1, n): var p := a.lerp(b, float(i) / n); if _toca(p, r): return false
	return true
func _toca(p: Vector2, r: float) -> bool:
	for k in grilla.get(Vector2i(floori(p.x / 4), floori(p.y / 4)), PackedInt32Array()): if _dentro(choques[k], p, r): return true
	return false

func _choques() -> void:
	for q in mapa.choca:
		var c := {"c": Vector2(q[0], q[1]), "m": Vector2(q[2], q[3]), "r": q[2] if q[3] == 0 else 0.0, "x": Vector2(cos(q[4]), -sin(q[4])), "y": Vector2(sin(q[4]), cos(q[4])), "alto": q[5], "tipo": q[6]}; _suma(c)
func _suma(c: Dictionary) -> int:
	var n := choques.size(); choques.append(c); var e: Vector2 = Vector2.ONE * c.r if c.r > 0 else (c.x * c.m.x).abs() + (c.y * c.m.y).abs()
	for i in range(floori((c.c.x - e.x - 1) / 4), floori((c.c.x + e.x + 1) / 4) + 1):
		for j in range(floori((c.c.y - e.y - 1) / 4), floori((c.c.y + e.y + 1) / 4) + 1):
			var k := Vector2i(i, j); if not grilla.has(k): grilla[k] = PackedInt32Array()
			grilla[k].append(n)
	return n

## Saca a un redondel de radio r de adentro de las cosas. Devuelve el lugar nuevo.
func saca(p: Vector2, r: float, _salta := 0.0) -> Vector2:
	for v in 2:
		for n in grilla.get(Vector2i(floori(p.x / 4), floori(p.y / 4)), PackedInt32Array()):
			var c: Dictionary = choques[n]; var d: Vector2 = p - c.c
			if c.r > 0.0:
				var l := d.length(); if l < c.r + r: p = c.c + (d / l if l > 0.01 else Vector2.RIGHT) * (c.r + r)
				continue
			var a := d.dot(c.x); var b := d.dot(c.y); var ca := clampf(a, -c.m.x, c.m.x); var cb := clampf(b, -c.m.y, c.m.y); var e := Vector2(a - ca, b - cb); var l2 := e.length()
			if l2 >= r: continue
			if l2 > 0.001: e = e / l2 * r; a = ca + e.x; b = cb + e.y
			elif c.m.x - absf(a) < c.m.y - absf(b): a = signf(a) * (c.m.x + r)
			else: b = signf(b) * (c.m.y + r)
			p = c.c + c.x * a + c.y * b
	return p

## Hasta dónde llega un tiro o una mirada de a a b sin pegar en algo más alto que y. Devuelve la fracción, de 0 a 1.
func corta(a: Vector2, b: Vector2, y := 1.2) -> float:
	var l := a.distance_to(b); var n := maxi(1, int(l / 0.3))
	for i in range(1, n + 1):
		var p := a.lerp(b, float(i) / n)
		for k in grilla.get(Vector2i(floori(p.x / 4), floori(p.y / 4)), PackedInt32Array()): if choques[k].alto >= y and _dentro(choques[k], p, 0.0): return float(i - 1) / n
	return 1.0

# ---------- la luz ----------
var sol: DirectionalLight3D
var ambiente: Environment
var final: ShaderMaterial
const PRENDIDAS := 11 ## cuántas luces juntas, las más cercanas
const FAROS := 12 ## a cuántas se les ve el resplandor en el aire
func _luz() -> void:
	sol = DirectionalLight3D.new(); sol.shadow_enabled = true; sol.shadow_bias = 0.04; sol.shadow_normal_bias = 1.2; sol.shadow_opacity = 0.94
	sol.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; sol.directional_shadow_max_distance = 78.0; sol.directional_shadow_fade_start = 1.0; add_child(sol); var h: Dictionary = Iso5Ajustes.NOCHE_LUZ
	sol.light_color = h.sol; sol.light_energy = h.fuerza; sol.basis = Basis.looking_at(-(Iso5Ajustes.ASOL as Vector3).normalized()); ambiente.ambient_light_color = h.sombra; ambiente.ambient_light_energy = h.sombra_fuerza
	final.set_shader_parameter("color_sol", h.aire); final.set_shader_parameter("color_bruma", h.bruma); final.set_shader_parameter("rayos", h.rayos); final.set_shader_parameter("bruma", h.niebla); final.set_shader_parameter("marco", Vector4(x0, z0, ancho, fondo))
	if suf == "-gambarte": hora(1.0)
	for q in mapa.luces:
		var l := OmniLight3D.new(); l.position = Vector3(q[0], q[1], q[2]); l.light_color = Color(q[3]); l.omni_range = q[5]; l.omni_attenuation = 1.15; l.visible = false; add_child(l); luces.append({"n": l, "base": q[4], "tipo": q[6], "halo": q[7], "pos": l.position, "color": Color(q[3]), "f": randf() * 50.0, "va": 1.0})
## Del atardecer (1) a la noche cerrada (0). El sol se va por la cordillera; después, la luna sale del otro lado.
var tarde := 0.0
func hora(k: float) -> void:
	tarde = k; var n: Dictionary = Iso5Ajustes.NOCHE_LUZ; var d: Dictionary = Iso5Ajustes.TARDE_LUZ; var s := smoothstep(0.35, 1.0, k); var l := smoothstep(0.35, 0.0, k)
	sol.light_color = d.sol if s > 0.0 else n.sol; sol.light_energy = d.fuerza * s + n.fuerza * l; sol.basis = Basis.looking_at(-(Iso5Ajustes.ASOL_TARDE if s > 0.0 else Iso5Ajustes.ASOL as Vector3).normalized()); ambiente.ambient_light_color = n.sombra.lerp(d.sombra, k); ambiente.ambient_light_energy = lerpf(n.sombra_fuerza, d.sombra_fuerza, k)
	final.set_shader_parameter("color_sol", n.aire.lerp(d.aire, k)); final.set_shader_parameter("color_bruma", n.bruma.lerp(d.bruma, k)); final.set_shader_parameter("rayos", n.rayos * l); final.set_shader_parameter("bruma", lerpf(n.niebla, d.niebla, k))
var _elige_t := 0.0
var _cerca: Array = []
func _prende(p: Vector2, dt: float) -> void:
	_elige_t -= dt
	if _elige_t <= 0.0:
		_elige_t = 0.25; var o := Vector3(p.x, 1.0, p.y); var l := luces.duplicate(); l.sort_custom(func(a, b): return a.pos.distance_squared_to(o) - a.n.omni_range * 14.0 < b.pos.distance_squared_to(o) - b.n.omni_range * 14.0); for i in l.size(): l[i].n.visible = i < PRENDIDAS and l[i].pos.distance_to(o) < 34.0
		_cerca = l.slice(0, FAROS)
	var t := reloj
	for q in _cerca:
		var f := 1.0
		match q.tipo:
			"fuego": f = 0.80 + 0.13 * sin(t * 9.0 + q.f) + 0.09 * sin(t * 23.0 + q.f * 2.0)
			"titila": f = 0.12 if fmod(t * 0.37 + q.f, 1.0) > 0.86 and sin(t * 41.0 + q.f) > -0.2 else 1.0
		q.va = f * (1.0 - 0.45 * tarde); q.n.light_energy = q.base * q.va
## Para el aire de la pantalla: dónde está cada luz y cuánto resplandece.
func faros(a_pantalla: Callable) -> void:
	var a := PackedVector4Array(); var c := PackedVector3Array(); a.resize(FAROS); c.resize(FAROS)
	for i in mini(FAROS, _cerca.size()): var q: Dictionary = _cerca[i]; var s: Vector2 = a_pantalla.call(q.pos); a[i] = Vector4(s.x, s.y, q.n.omni_range * Iso5Ajustes.PPM * 0.36, q.halo * q.va * q.base * 0.5); var k: Color = q.color.srgb_to_linear(); c[i] = Vector3(k.r, k.g, k.b)
	final.set_shader_parameter("faros", a); final.set_shader_parameter("faroc", c)

func _material(sombra: String, pone := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://iso_cap5/shaders/%s.gdshader" % sombra)
	for k in pone: m.set_shader_parameter(k, pone[k])
	return m
func _arte(n: String) -> Texture2D: return load("res://iso_cap5/arte/%s%s.png" % [n, suf if n in ["suelo", "carteles"] else ""])

# ---------- lo que se ve ----------
const BRILLA := {"prende": 1.25, "carteles_luz": 0.9, "carteles": 0.10, "lisos": 0.03}
const DIBUJO := {"prende": "lisos", "carteles_luz": "carteles"}
## Cuánto se abre cada cosa alrededor de Tomero cuando lo tapa: las casas de enfrente, mucho.
const ABRE := {"frente": 1.7, "techos": 1.9, "sur": 5.2, "suelas": 1.9, "calesita": 1.9}
func _ciudad() -> void:
	var c: Node3D = load("res://iso_cap5/modelos/%s.glb" % (suf.trim_prefix("-") if suf else "ciudad")).instantiate(); add_child(c); var marco := Vector4(x0, z0, ancho, fondo); var hechos := {}
	mat_suelo = _material("suelo", {"huellas": _huellas_t, "mapa": _arte("suelo"), "pasto": _arte("cancha" if suf == "-gambarte" else "pasto"), "franja": 0.16 if suf == "-gambarte" else 0.0, "tierra": _arte("tierra"), "barro": _arte("barro"), "ruido": _arte("ruido"), "der": der, "arr": arr, "ppm": Iso5Ajustes.PPM, "marco": marco})
	for o: MeshInstance3D in c.find_children("*", "MeshInstance3D"):
		var n := String(o.name); objetos[n] = o; var fam := n.get_slice("_", 0); if n == "suelas_techo": fam = "suelas"
		elif n.ends_with("_techo"): fam = n
		for i in o.mesh.get_surface_count():
			var q: String = o.mesh.surface_get_material(i).resource_name.get_slice(".", 0); var k := q + "|" + fam
			if not hechos.has(k):
				if q == "suelo_pasto": hechos[k] = mat_suelo
				elif q.begins_with("suelo_"): hechos[k] = _material("calle", {"dibujo": _arte(q.trim_prefix("suelo_")), "mapa": _arte("suelo"), "ruido": _arte("ruido"), "der": der, "arr": arr, "ppm": Iso5Ajustes.PPM, "marco": marco, "asfalto": 1.0 if q in ["suelo_asfalto", "suelo_barro"] else 0.0, "agua": 1.0 if q == "suelo_agua" else 0.0})
				else:
					var m := _material("mundo", {"dibujo": _arte(DIBUJO.get(q, q)), "brilla": BRILLA.get(q, 0.0)}); hechos[k] = m; mat[q] = m
					if ABRE.has(fam): m.set_shader_parameter("recorta", 1.0); m.set_shader_parameter("abre", ABRE[fam]); recortan.append(m)
			o.set_surface_override_material(i, hechos[k])
		if fam == "fondo": lejanos.append(o); o.visible = false
		if fam in ["suelo", "fondo"]: o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if objetos.has("calesita"): _calesita()
	_autos(); Pintadas.pone(self, suf, recortan)
func _calesita() -> void:
	cales = Node3D.new(); add_child(cales); cales.position = lugar("calesita"); for n in ["calesita", "calesita_techo"]: objetos[n].reparent(cales, false)
	for n in ["reloj_min", "reloj_hora"]: objetos[n].position = lugar("reloj") + Vector3(0.02, 0, 0); objetos[n].rotation.y = deg_to_rad(mapa.lugares.suelas_giro)
func _autos() -> void:
	var mc := _material("cuerpo"); var hechosa := {}
	for a in mapa.autos:
		if not hechosa.has(a[0]): hechosa[a[0]] = load("res://iso_cap5/modelos/auto-%s.glb" % a[0])
		var ch: Node3D = hechosa[a[0]].instantiate(); ch.position = Vector3(a[1], a[4], a[2]); ch.rotation_degrees.y = a[3]; add_child(ch)
		for o: MeshInstance3D in ch.find_children("*", "MeshInstance3D"): o.material_override = mc; o.set_instance_shader_parameter("tinte", Color(0.72, 0.74, 0.8)); o.visibility_range_end = 150.0
	if mapa.lugares.has("camioneta"):
		var v := modelo("camioneta"); var q := lugar("camioneta"); v.position = Vector3(q.x, 0.15, q.y); v.rotation_degrees = Vector3(0, q.z, 4); add_child(v); camioneta = v
## Un modelo suelto, con los materiales de la calle.
func modelo(cual: String) -> Node3D:
	var v: Node3D = load("res://iso_cap5/modelos/%s.glb" % cual).instantiate()
	for o: MeshInstance3D in v.find_children("*", "MeshInstance3D"): for i in o.mesh.get_surface_count(): var r: String = o.mesh.surface_get_material(i).resource_name.get_slice(".", 0); o.set_surface_override_material(i, _material("mundo", {"dibujo": _arte(DIBUJO.get(r, r)), "brilla": BRILLA.get(r, 0.0)}))
	return v
func _girar(dt: float) -> void:
	if cales == null: return
	cales.rotation.y += dt * 0.16 * pausa_calesita
	var s := -reloj; objetos.reloj_min.rotation.x = s * 0.05; objetos.reloj_hora.rotation.x = 1.4 + s * 0.004 # anda para atrás

func materiales(objeto: String) -> Array: var o: MeshInstance3D = objetos[objeto]; return range(o.mesh.get_surface_count()).map(func(i): return o.get_surface_override_material(i))

func _cartel(w: float, h: float, desde: float) -> ArrayMesh:
	var a := []; a.resize(Mesh.ARRAY_MAX); var x := w / 2; a[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-x, desde, 0), Vector3(x, desde, 0), Vector3(x, desde + h, 0), Vector3(-x, desde + h, 0)]); a[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]); a[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP]); a[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 2, 1, 0, 3, 2])
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m
func _muchos(malla: Mesh, m: Material, datos: PackedFloat32Array, caja: AABB, sombra: bool) -> void:
	if datos.is_empty(): return
	var u := MultiMesh.new(); u.transform_format = MultiMesh.TRANSFORM_3D; u.use_colors = true; u.use_custom_data = true; u.mesh = malla; u.instance_count = datos.size() / 20; u.buffer = datos
	var o := MultiMeshInstance3D.new(); o.multimesh = u; o.material_override = m; o.custom_aabb = caja; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if sombra else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(o)
func _uno(d: PackedFloat32Array, p: Vector3, c: Color, q: Vector4) -> void: d.append_array([1, 0, 0, p.x, 0, 1, 0, p.y, 0, 0, 1, p.z, c.r, c.g, c.b, 1, q.x, q.y, q.z, q.w])

func _pasto() -> void:
	var im: Image = _arte("suelo").get_image(); if im.is_compressed(): im.decompress()
	_suelo = im; mat_mata = _material("mata", {"huellas": _huellas_t, "dibujo": _arte("matas"), "ppm": Iso5Ajustes.PPM, "der": der}); var az := RandomNumberGenerator.new(); var ru := FastNoiseLite.new(); ru.frequency = 0.05; ru.seed = 3; _matas = [_cartel(20, 30, -1), az, ru]
const B := 8.0 ## metros de cada cantero
var _matas: Array = []
var _sembrado := {}
## Siembra los canteros que faltan alrededor, de a pocos por cuadro.
func _siembra(p: Vector2, cuantos: int) -> void:
	var c := Vector2i(((p - Vector2(x0, z0)) / B).floor()); var n := Vector2i(int(ancho / B), int(fondo / B))
	for r in 4:
		for j in range(-r, r + 1):
			for i in range(-r, r + 1):
				if maxi(absi(i), absi(j)) != r: continue
				var k := c + Vector2i(i, j); if _sembrado.has(k) or k.x < 0 or k.y < 0 or k.x >= n.x or k.y >= n.y: continue
				_sembrado[k] = true; _cantero(k); cuantos -= 1; if cuantos <= 0: return
func _cantero(q: Vector2i) -> void:
	var K := [Color("46582e"), Color("56683a"), Color("6e7844"), Color("8a8850")].map(func(c): return c.srgb_to_linear()); var az: RandomNumberGenerator = _matas[1]; var ru: FastNoiseLite = _matas[2]; az.seed = q.x * 31 + q.y * 977; var d := PackedFloat32Array(); var a := x0 + q.x * B; var b := z0 + q.y * B; var cancha := suf == "-gambarte"; if cancha: K = [Color("4c7434"), Color("5a8238"), Color("6c8c40"), Color("8a9448")].map(func(c): return c.srgb_to_linear())
	for i in 330:
		var x := a + az.randf() * B; var z := b + az.randf() * B; var s := _dato(Vector2(x, z)); var g := s.g; if az.randf() > g * 0.8 + 0.10 * (1.0 - s.r) - s.r * 0.2: continue
		if cancha and (az.randf() < 0.62 or adentro(x, z) > 0): continue # el césped de la cancha, corto y con pocas matas
		var n := ru.get_noise_2d(x, z) + az.randf_range(-0.22, 0.22); var v := az.randi_range(4, 5); if g > 0.62 + az.randf_range(-0.12, 0.12): v = az.randi_range(1, 3)
		if az.randf() < 0.03: v = 6
		var t := clampf(1.0 + n * 2.6, 0.0, 2.99); _uno(d, Vector3(x, 0.17, z), K[int(t)].lerp(K[int(t) + 1], fmod(t, 1.0)) * (0.55 + 0.45 * s.a), Vector4(v, 0, 0, 0))
	_muchos(_matas[0], mat_mata, d, AABB(Vector3(a - 1, -1, b - 1), Vector3(B + 2, 4, B + 2)), false)

func _arboles() -> void:
	mat_hojas = _material("hoja", {"huellas": _huellas_t, "dibujo": _arte("hojas"), "ppm": Iso5Ajustes.PPM, "abre": 2.6}); var az := RandomNumberGenerator.new(); az.seed = 11; var por := {}
	var mete := func(p: Vector3, c: Color, n: Vector3, v: int) -> void:
		var k := Vector2i(floori(p.x / 21.4), floori(p.z / 21.4)); if not por.has(k): por[k] = []
		por[k].append([p, c, n, v])
	var ag := [Color("3e5230"), Color("50663a"), Color("667840"), Color("7c7a40")]; var fl := [Color("d08aa0"), Color("4a6a38"), Color("e0c0c8"), Color("587a42")]
	for a in mapa.arboles:
		var r: float = a[3]; var tono := az.randf()
		for i in int(r * r * 11.0):
			var g := az.randf() * TAU; var q := sqrt(az.randf()); var y := az.randf(); var n := Vector3(cos(g) * q, 0.15 + y, sin(g) * q); mete.call(Vector3(a[0], a[1] + 3.2, a[2]) + Vector3(cos(g) * q * r, (y * 0.95 * sqrt(maxf(0.0, 1.0 - q * q * 0.8)) + az.randf() * 0.1) * r, sin(g) * q * r), ag[clampi(int(tono * 1.6 + az.randf() * 2.2), 0, 3)].srgb_to_linear(), n, 3)
	for a in mapa.flores: mete.call(Vector3(a[0], a[1], a[2]), fl[int(a[3])].srgb_to_linear(), Vector3(az.randf_range(-0.5, 0.5), 0.8, az.randf_range(-0.2, 0.6)), 2 if int(a[3]) % 2 else 3)
	for k: Vector2i in por:
		var d := PackedFloat32Array(); for q in por[k]: _uno(d, q[0], q[1], Vector4(q[2].x, q[2].y, q[2].z, q[3]))
		_muchos(_cartel(32, 32, -16), mat_hojas, d, AABB(Vector3(k.x * 21.4 - 1, -2, k.y * 21.4 - 1), Vector3(23.4, 14, 23.4)), true)
