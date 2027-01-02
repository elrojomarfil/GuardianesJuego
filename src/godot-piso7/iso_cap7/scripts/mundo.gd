class_name Iso7Mundo
extends Iso5Mundo
## Av. España y Necochea, el mapa del Cap. 6 (iso_cap6), en el motor del Cap. 5, que es el de Tomero: lo que cambia es de dónde sale cada cosa.

const BRILLA7 := {"prende": 1.25, "carteles_luz": 0.9, "carteles": 0.10, "lisos": 0.03, "frentes": 0.05, "frentes_luz": 0.9, "basilica": 0.10, "basilica_luz": 0.95}
const DIBUJO7 := {"prende": "lisos", "carteles_luz": "carteles", "frentes_luz": "frentes", "basilica_luz": "basilica"}
const ABRE7 := {"frente": 1.7, "techos": 1.9, "sur": 5.2, "suelas": 1.9, "calesita": 1.9, "iglesia": 1.7, "monumento": 1.9}
var faroles := 1.0 ## al amanecer pierden fuerza
func techo() -> String: return ""
func arma(b: Basis) -> void:
	der = b.x; arr = b.y; mira = -b.z
	mapa = JSON.parse_string(FileAccess.get_file_as_string("res://iso_cap6/datos/mapa%s.json" % suf)); var q: Array = mapa.marco; x0 = q[0]; z0 = q[1]; ancho = q[2]; fondo = q[3]; pm = q[4]; _pw = int(ancho * pm); _ph = int(fondo * pm)
	_piso = FileAccess.get_file_as_bytes("res://iso_cap6/datos/piso%s.bin" % suf)
	huellas = Image.create(HN, HN, false, Image.FORMAT_RGF); huellas.fill(Color(-999, 0, 0)); _huellas_t = ImageTexture.create_from_image(huellas)
	_choques(); _caminos(); _luz(); _ciudad(); _pasto(); _arboles()
func alem(x: float, fuera := 0.0) -> Vector2:
	if mapa.has("norte"): return Vector2(-fuera, -x) # España: x es cuánto al norte de Gutiérrez, y fuera, para el oeste
	var l: Array = mapa.alem; var c := func(u: float) -> float:
		for i in l.size() - 1: if u <= l[i + 1][0] or i == l.size() - 2: return lerpf(l[i][1], l[i + 1][1], clampf((u - l[i][0]) / (l[i + 1][0] - l[i][0]), 0.0, 1.0))
		return 0.0
	var d := Vector2(2.0, c.call(x + 1) - c.call(x - 1)).normalized(); return Vector2(x + d.y * fuera, c.call(x) - d.x * fuera)
func adentro(x: float, z: float) -> int: ## 1: el almacén de suelas
	if not mapa.lugares.has("suelas_caja"): return 0
	var q: Array = mapa.lugares.suelas_caja; var d := Vector2(x - q[0], z - q[1]); return 1 if absf(d.dot(Vector2(cos(q[4]), -sin(q[4])))) < q[2] and absf(d.dot(Vector2(sin(q[4]), cos(q[4])))) < q[3] else 0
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
		q.va = f * faroles; q.n.light_energy = q.base * f * faroles
func _material(sombra: String, pone := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://iso_cap6/shaders/%s.gdshader" % sombra)
	for k in pone: m.set_shader_parameter(k, pone[k])
	return m
func _arte(n: String) -> Texture2D: return load("res://iso_cap6/arte/%s%s.png" % [n, suf if n in ["suelo", "carteles"] else ""])
func _ciudad() -> void:
	var c: Node3D = load("res://iso_cap6/modelos/%s.glb" % (suf.trim_prefix("-") if suf else "ciudad")).instantiate(); add_child(c); var marco := Vector4(x0, z0, ancho, fondo); var hechos := {}
	mat_suelo = _material("suelo", {"huellas": _huellas_t, "mapa": _arte("suelo"), "pasto": _arte("pasto"), "tierra": _arte("tierra"), "barro": _arte("barro"), "ruido": _arte("ruido"), "der": der, "arr": arr, "ppm": Iso5Ajustes.PPM, "marco": marco})
	for o: MeshInstance3D in c.find_children("*", "MeshInstance3D"):
		var n := String(o.name); objetos[n] = o; var fam := n.get_slice("_", 0); if n == "suelas_techo": fam = "suelas"
		for i in o.mesh.get_surface_count():
			var q: String = o.mesh.surface_get_material(i).resource_name.get_slice(".", 0); var k := q + "|" + fam
			if not hechos.has(k):
				if q == "suelo_pasto": hechos[k] = mat_suelo
				elif q.begins_with("suelo_"): hechos[k] = _material("calle", {"dibujo": _arte(q.trim_prefix("suelo_")), "mapa": _arte("suelo"), "ruido": _arte("ruido"), "der": der, "arr": arr, "ppm": Iso5Ajustes.PPM, "marco": marco, "asfalto": 1.0 if q in ["suelo_asfalto", "suelo_barro"] else 0.0})
				else:
					var m := _material("mundo", {"dibujo": _arte(DIBUJO7.get(q, q)), "brilla": BRILLA7.get(q, 0.0)}); hechos[k] = m; mat[q] = m
					if ABRE7.has(fam): m.set_shader_parameter("recorta", 1.0); m.set_shader_parameter("abre", ABRE7[fam]); recortan.append(m)
			o.set_surface_override_material(i, hechos[k])
		if fam == "fondo": lejanos.append(o); o.visible = false
		if fam in ["suelo", "fondo"]: o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if objetos.has("calesita"): _calesita()
	_autos(); Pintadas.pone(self, suf, recortan)
func _autos() -> void:
	var mc := _material("cuerpo"); var hechosa := {}
	for a in mapa.autos:
		if not hechosa.has(a[0]): hechosa[a[0]] = load("res://iso_cap6/modelos/auto-%s.glb" % a[0])
		var ch: Node3D = hechosa[a[0]].instantiate(); ch.position = Vector3(a[1], a[4], a[2]); ch.rotation_degrees.y = a[3]; add_child(ch)
		for o: MeshInstance3D in ch.find_children("*", "MeshInstance3D"): o.material_override = mc; o.set_instance_shader_parameter("tinte", Color(0.72, 0.74, 0.8)); o.visibility_range_end = 150.0
	if mapa.lugares.has("camioneta"):
		var v: Node3D = load("res://iso_cap6/modelos/camioneta.glb").instantiate(); var q := lugar("camioneta"); v.position = Vector3(q.x, 0.15, q.y); v.rotation_degrees = Vector3(0, q.z, 4); add_child(v)
		for o: MeshInstance3D in v.find_children("*", "MeshInstance3D"): for i in o.mesh.get_surface_count(): var r: String = o.mesh.surface_get_material(i).resource_name.get_slice(".", 0); o.set_surface_override_material(i, _material("mundo", {"dibujo": _arte(DIBUJO7.get(r, r)), "brilla": BRILLA7.get(r, 0.0)}))
