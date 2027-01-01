## 
class_name IsoVMundo
extends Node3D
## El lugar: el terreno, el pasto, los árboles, la casa, la luz, y contra qué se choca. Todo sale de datos/, arte/ y modelos/campo.glb (herramientas/campo.py).

const LX := 384.0 ## metros de este a oeste, y de norte a sur
const LZ := 160.0
const NX := 768
const NZ := 320
const LADOS := Vector2(LX, LZ)
const TEX := ["adobe", "cal", "ladrillo", "cania", "chapa", "madera", "palo", "piso", "barro", "lisos", "letrero"]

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

func arma() -> void:
	mapa = JSON.parse_string(FileAccess.get_file_as_string("res://iso_valle/datos/mapa.json"))
	alturas = FileAccess.get_file_as_bytes("res://iso_valle/datos/alturas.bin").to_float32_array()
	huellas = Image.create(HN, HN, false, Image.FORMAT_RGF); huellas.fill(Color(-999, 0, 0)); _huellas_t = ImageTexture.create_from_image(huellas)
	for p in mapa.agua: agua.append(Vector2(p[0], p[1]))
	_choques()
	_luz(); _terreno(); _campo(); _pasto(); _arboles(); _compuertas()

## Lo que se dibuja de cara a la cámara.
func gira(b: Basis) -> void: _hora = -1.0; mat_suelo.set_shader_parameter("der", b.x); mat_suelo.set_shader_parameter("arr", b.y); mat_mata.set_shader_parameter("der", b.x)

# ---------- alturas y choques ----------
func alto(x: float, z: float) -> float:
	var a := clampf((x / LX + 0.5) * NX, 0.0, NX - 0.001); var b := clampf((z / LZ + 0.5) * NZ, 0.0, NZ - 0.001); var i := int(a); var j := int(b); a -= i; b -= j
	var k := j * (NX + 1) + i; return lerpf(lerpf(alturas[k], alturas[k + 1], a), lerpf(alturas[k + NX + 1], alturas[k + NX + 2], a), b)

## La altura de donde se pisa: los pisos de las casas y del galpón cuentan.
func piso(x: float, z: float) -> float:
	for q in mapa.pisos: if x > q[0] and x < q[1] and z > q[2] and z < q[3]: return q[4]
	return alto(x, z)

## La acequia corre derecho: a qué z pasa por ahí.
func acequia(x: float) -> float: var k := clampf((agua[0].x - x) / (agua[0].x - agua[-1].x) * (agua.size() - 1), 0.0, agua.size() - 1.001); var i := int(k); return lerpf(agua[i].y, agua[i + 1].y, k - i)
var llega := 122.0 ## hasta qué x llegó el agua (corre hacia -x)
func en_la_zanja(x: float, z: float) -> bool: return absf(z - acequia(x)) < 1.0
func en_el_agua(x: float, z: float) -> bool: return x > llega and en_la_zanja(x, z)
var mat_agua: ShaderMaterial
var ola := 0.0 ## 0 a 1: la crecida que baja cuando se abre la última
func corre_el_agua() -> void: mat_agua.set_shader_parameter("llega", llega); mat_agua.set_shader_parameter("ola", ola)

## Cada compuerta: el volante, la hoja que sube y dónde se para uno para girarlo.
var compuertas: Array = []
func _compuertas() -> void:
	for k in 4:
		var p: Array = mapa.lugares["compuerta%d" % k]; var v := cosa("volante"); add_child(v); v.position = Vector3(p[0], p[1] + 0.98, p[2] - 1.6); var h := cosa("hoja"); add_child(h); h.position = Vector3(p[0], p[1] - 0.95, p[2]); compuertas.append({"x": float(p[0]), "z": float(p[2]), "volante": v, "hoja": h, "y": p[1] - 0.95, "abre": 0.0, "va": 0.0})
func compuerta(k: int, dt: float) -> void: var c: Dictionary = compuertas[k]; c.va = move_toward(c.va, c.abre, dt * 0.9); c.volante.rotation.y = c.va * TAU * 1.5; c.hoja.position.y = c.y + c.va * 1.05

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
func pasto_alto(p: Vector2) -> float: return _pixel(p.x, p.y).g
func _pixel(x: float, z: float) -> Color: var w := _suelo.get_width(); var h := _suelo.get_height(); return _suelo.get_pixel(clampi(int((x / LX + 0.5) * w), 0, w - 1), clampi(int((z / LZ + 0.5) * h), 0, h - 1))

## En qué casa está: "tomero", "vecino", "galpon", o "" si está afuera.
func adentro(x: float, z: float) -> String:
	for q in mapa.adentro: if x > q[0] and x < q[1] and z > q[2] and z < q[3]: return q[4]
	return ""
const PUERTAS := {"tomero": Vector2(145.6, 24.8), "vecino": Vector2(59.6, 24.8), "galpon": Vector2(-150.0, -52.0)}
## Para ir de p a q sin quedarse contra una pared: el próximo punto (la puerta, si hay que cruzarla).
func camino(p: Vector2, q: Vector2, _quien: Object = null) -> Vector2:
	var a := adentro(p.x, p.y); var b := adentro(q.x, q.y); if a == b: return q
	return _puerta(p, PUERTAS[a], Vector2(0, 0.9)) if a else _puerta(p, PUERTAS[b], Vector2(0, -0.9))
## Primero se pone enfrente, después la cruza.
func _puerta(p: Vector2, c: Vector2, d: Vector2) -> Vector2: var n := d.normalized(); var e := p - c; return c + d if absf(e.dot(Vector2(-n.y, n.x))) < 0.35 else c - d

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
	return p.clamp(Vector2(-187.0, -68.5), Vector2(188.0, 39.0))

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

# ---------- lo que se ve ----------
var sol: DirectionalLight3D
var ambiente: Environment
var final: ShaderMaterial
var luces := {} ## las de adentro, el fuego y los faroles
var portal: DirectionalLight3D ## la luz verde que viene de la cordillera
var _hora := -1.0
func _luz() -> void:
	sol = DirectionalLight3D.new(); sol.shadow_enabled = true; sol.shadow_bias = 0.04; sol.shadow_normal_bias = 1.2; sol.shadow_opacity = 0.96
	sol.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; sol.directional_shadow_max_distance = 78.0; sol.directional_shadow_fade_start = 1.0; add_child(sol)
	portal = DirectionalLight3D.new(); portal.light_color = Color("4effa0"); portal.basis = Basis.looking_at(Vector3(1.0, -0.42, 0.16).normalized()); portal.light_energy = 0.1; add_child(portal)
	var L: Dictionary = mapa.lugares; var g := func(n: String, p: Vector3, c: String, r: float, f: float) -> void: var l := OmniLight3D.new(); l.position = p; l.light_color = Color(c); l.omni_range = r; l.omni_attenuation = 1.15; l.light_energy = f; l.set_meta("f", f); add_child(l); luces[n] = l
	var v := func(n: String, y := 0.0) -> Vector3: return Vector3(L[n][0], L[n][1] + y, L[n][2])
	g.call("tomero", v.call("luz_tomero", 0.4), "ffb060", 8.5, 2.6); g.call("vela", v.call("vela_tomero", 0.25), "ff9c4c", 4.0, 1.3); g.call("vecino", v.call("luz_vecino", 0.4), "ffb870", 7.5, 1.9); g.call("galpon", v.call("luz_galpon"), "ffe2b0", 11.0, 2.0); g.call("fuego", v.call("fuego", 1.0), "ff8a3c", 10.0, 3.2)
	for n in ["tomero", "vecino", "cerrada"]: var c := v.call("casa_" + n, 1.6) as Vector3; g.call("galeria_" + n, c + Vector3(0.3, 0, 0.9), "ffa850", 6.5, 1.7) # la que sale por las ventanas
	for i in mapa.faroles.size(): var p: Array = mapa.faroles[i]; g.call("farol%d" % i, Vector3(p[0], p[1], p[2]), "ffb35c", 9.5, 2.3)
## Cuánto alumbran las lámparas y el fuego en ese lugar del suelo. Con algo en el medio, casi nada.
func alumbra(o: Vector2) -> float:
	var s := 0.0
	for l: OmniLight3D in luces.values():
		var p := Vector2(l.position.x, l.position.z); var d := Vector2(p.distance_to(o), l.position.y - 0.9).length(); if d >= l.omni_range: continue
		s += pow(1.0 - d / l.omni_range, 1.2) * float(l.get_meta("f")) * 0.4 * (1.0 if corta(o, o.lerp(p, 0.9), 1.0 if l.position.y < 2.0 else 2.5) > 0.97 else 0.15)
	return s
## De qué hora es: 0 la noche, 1 el alba.
func hora(h: float) -> void:
	if is_equal_approx(h, _hora): return
	_hora = h; var a: Dictionary = IsoVAjustes.HORAS[int(h)]; var b: Dictionary = IsoVAjustes.HORAS[mini(int(h) + 1, IsoVAjustes.HORAS.size() - 1)]; var k := fmod(h, 1.0); var c := func(n: String) -> Color: return (a[n] as Color).lerp(b[n], k)
	sol.light_color = c.call("sol"); sol.light_energy = lerpf(a.fuerza, b.fuerza, k); sol.basis = Basis.looking_at(-(a.asol as Vector3).lerp(b.asol, k).normalized()); ambiente.ambient_light_color = c.call("sombra"); ambiente.ambient_light_energy = lerpf(a.sombra_fuerza, b.sombra_fuerza, k)
	final.set_shader_parameter("color_sol", c.call("aire")); final.set_shader_parameter("color_bruma", c.call("bruma")); final.set_shader_parameter("rayos", lerpf(a.rayos, b.rayos, k)); final.set_shader_parameter("bruma", lerpf(a.niebla, b.niebla, k))
var relampago := 0.0 ## el de la nube del portal: ilumina todo de verde desde el oeste
var _rayo_t := 5.0
## Las llamas tiemblan, y cada tanto refucila en la cordillera. Devuelve si acaba de caer uno.
func tiembla(dt: float) -> bool:
	var t := reloj; var ll := 0.88 + 0.08 * sin(t * 9.0) + 0.05 * sin(t * 23.0); var cayo := false
	for n: String in luces: var l: OmniLight3D = luces[n]; var f: float = l.get_meta("f"); l.light_energy = f * (ll if n != "galpon" else 1.0 if fmod(t, 7.3) > 0.12 else 0.35)
	_rayo_t -= dt; if _rayo_t <= 0.0: _rayo_t = randf_range(5.0, 13.0); relampago = 1.0; cayo = true
	relampago = maxf(0.0, relampago - dt * 1.7); portal.light_energy = 0.13 + 0.03 * sin(t * 1.3) + relampago * (0.9 if fmod(relampago, 0.24) > 0.1 else 0.25); return cayo

func _material(sombra: String, pone := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://iso_valle/shaders/%s.gdshader" % sombra)
	for k in pone: m.set_shader_parameter(k, pone[k])
	return m
func _arte(n: String) -> Texture2D: return load("res://iso_valle/arte/%s.png" % n)

func _terreno() -> void:
	mat_suelo = _material("suelo", {"huellas": _huellas_t, "mapa": _arte("suelo"), "pasto": _arte("pasto"), "tierra": _arte("tierra"), "barro": _arte("barro"), "ruido": _arte("ruido"), "ppm": IsoVAjustes.PPM, "lados": LADOS}); var m := mat_suelo; var paso := LX / NX; var T := 32
	var normal := func(i: int, j: int) -> Vector3:
		var f := func(a: int, b: int) -> float: return alturas[clampi(b, 0, NZ) * (NX + 1) + clampi(a, 0, NX)]
		return Vector3(f.call(i - 1, j) - f.call(i + 1, j), paso * 2.0, f.call(i, j - 1) - f.call(i, j + 1)).normalized()
	var ind := PackedInt32Array()
	for j in T: for i in T: var a := j * (T + 1) + i; ind.append_array([a, a + 1, a + T + 1, a + 1, a + T + 2, a + T + 1])
	for cj in NZ / T:
		for ci in NX / T:
			var v := PackedVector3Array(); var n := PackedVector3Array()
			for j in T + 1: for i in T + 1: var x := ci * T + i; var z := cj * T + j; v.append(Vector3(x * paso - LX / 2, alturas[z * (NX + 1) + x], z * paso - LZ / 2)); n.append(normal.call(x, z))
			var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = n; a[Mesh.ARRAY_INDEX] = ind; var me := ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); var o := MeshInstance3D.new(); o.mesh = me; o.material_override = m; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(o)
	# más allá del alambrado sigue el campo
	var lejos := MeshInstance3D.new(); var p := PlaneMesh.new(); p.size = Vector2(900, 500); lejos.mesh = p; lejos.position.y = -1.4; lejos.material_override = m; lejos.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(lejos)

var recortan: Array = [] ## los que se abren alrededor de Tomero
func _campo() -> void:
	var c: Node3D = load("res://iso_valle/modelos/campo.glb").instantiate(); add_child(c)
	for t in TEX: mat[t] = _material("mundo", {"dibujo": _arte(t)})
	for o: MeshInstance3D in c.find_children("*", "MeshInstance3D"):
		objetos[String(o.name)] = o; var tapa := String(o.name).begins_with("muros") or String(o.name).begins_with("techo")
		for i in o.mesh.get_surface_count():
			var n: String = o.mesh.surface_get_material(i).resource_name
			if n == "agua": mat_agua = _material("agua", {"ruido": _arte("ruido")}); o.set_surface_override_material(i, mat_agua); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; continue
			var m: ShaderMaterial = mat[n]
			if tapa: m = m.duplicate(); m.set_shader_parameter("recorta", 1.0); recortan.append(m)
			if n == "lisos" and not tapa: m.set_shader_parameter("brilla", 0.06)
			o.set_surface_override_material(i, m)
	var g := MeshInstance3D.new(); var gp := PlaneMesh.new(); gp.size = Vector2(13.8, 13.8); g.mesh = gp; g.position = Vector3(-150.0, 0.135, -59.0); g.material_override = _material("mundo", {"dibujo": _arte("galpon")}); g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(g) # el piso del galpón
	for n: String in objetos: if n.begins_with("cosa_"): objetos[n].visible = false
	rueda = Node3D.new(); add_child(rueda); var q: Array = mapa.lugares.molino; rueda.position = Vector3(q[0], q[1], q[2]); rueda.rotation.y = 0.6
	for n in ["rueda_molino", "cola_molino"]: objetos[n].reparent(rueda, false); objetos[n].transform = Transform3D(Basis(), Vector3(0, 0, 0.45))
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
	mat_mata = _material("mata", {"huellas": _huellas_t, "dibujo": _arte("matas"), "ppm": IsoVAjustes.PPM}); var malla := _cartel(20, 30, -1, 8); var az := RandomNumberGenerator.new(); az.seed = 5; var ru := FastNoiseLite.new(); ru.frequency = 0.05; ru.seed = 3
	_matas = [malla, az, ru]
const B := 8.0 ## metros de cada cantero
const CANTEROS := Vector2i(48, 20)
var _matas: Array = []
var _sembrado := {}
## Siembra los canteros que faltan alrededor, de a pocos por cuadro.
func _siembra(p: Vector2, cuantos: int) -> void:
	var c := Vector2i(((p + LADOS / 2) / B).floor())
	for r in 4:
		for j in range(-r, r + 1):
			for i in range(-r, r + 1):
				if maxi(absi(i), absi(j)) != r: continue
				var k := c + Vector2i(i, j); if _sembrado.has(k) or k.x < 0 or k.y < 0 or k.x >= CANTEROS.x or k.y >= CANTEROS.y: continue
				_sembrado[k] = true; _cantero(k); cuantos -= 1; if cuantos <= 0: return
func _cantero(q: Vector2i) -> void:
	var K := [Color("6c6a30"), Color("8a8440"), Color("a49a50"), Color("b8a45c")].map(func(c): return c.srgb_to_linear()); var az: RandomNumberGenerator = _matas[1]; var ru: FastNoiseLite = _matas[2]; az.seed = q.x * 31 + q.y * 977
	var d := PackedFloat32Array(); var x0 := q.x * B - LX / 2; var z0 := q.y * B - LZ / 2
	for i in 330:
		var x := x0 + az.randf() * B; var z := z0 + az.randf() * B; var s := _pixel(x, z); var g := s.g; var r := az.randf()
		if r > g * 1.05 + 0.10 * (1.0 - s.r) - s.r * 0.12: continue
		if piso(x, z) == 0.12: continue
		var n := ru.get_noise_2d(x, z) + az.randf_range(-0.22, 0.22); var alta := g > 0.45 + az.randf_range(-0.12, 0.12); var v := az.randi_range(4, 5); var flor := 0.0
		if alta: v = az.randi_range(0, 3); if az.randf() < 0.10: v = 7
		if az.randf() < 0.035 and n > 0.0: v = 6; flor = 1.0 if az.randf() < 0.6 else 0.0
		var t := clampf(1.15 + n * 2.6 + (0.45 if v == 7 else 0.0) + (0.25 if alta else -0.2), 0.0, 2.99); _uno(d, Vector3(x, alto(x, z), z), K[int(t)].lerp(K[int(t) + 1], fmod(t, 1.0)) * (0.55 + 0.45 * s.a), Vector4(v, flor, 0, 0))
	_muchos(_matas[0], mat_mata, d, AABB(Vector3(x0 - 1, -2, z0 - 1), Vector3(B + 2, 5, B + 2)), false)

func _arboles() -> void:
	mat_hojas = _material("hoja", {"huellas": _huellas_t, "dibujo": _arte("hojas"), "ppm": IsoVAjustes.PPM}); var malla := _cartel(32, 32, -16, 4); var az := RandomNumberGenerator.new(); az.seed = 11; var por := {}
	var mete := func(p: Vector3, c: Color, n: Vector3, v: int) -> void:
		var k := Vector2i(floori(p.x / 21.4), floori(p.z / 21.4)); if not por.has(k): por[k] = []
		por[k].append([p, c, n, v])
	var al := [Color("4e5e2c"), Color("66763a"), Color("7e8a44")]; var ag := [Color("46502a"), Color("5c6434"), Color("747640")]; var pa := [Color("5a6a30"), Color("74803a"), Color("94923e")]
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
