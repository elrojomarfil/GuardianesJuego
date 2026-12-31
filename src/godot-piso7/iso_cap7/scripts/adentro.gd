class_name Iso7Adentro
extends Iso5Adentro
## La basílica por dentro, después de la horda: el modelo y los planos del Cap. 6 (iso_cap6), en el motor del Cap. 5, que es el de Tomero. Es la copia de iso_cap6/scripts/adentro.gd más lo que quedó roto: _rotura().

const TAM7 := Vector2(68, 32)
var columnas := []
var bloques := {} ## lo que se mueve y no se puede atravesar: nombre: Rect2 (los bancos que se empujan)
var _tapan := {} ## y las celdas del camino que tapa cada uno
## Pone algo que no se puede atravesar, o lo mueve; los caminos lo rodean. Con un rectángulo vacío, lo saca.
func bloquea(n: String, r := Rect2()) -> void:
	if bloques.get(n, Rect2()) == r: return
	for c in _tapan.get(n, []): _astar.set_point_solid(c, false)
	bloques.erase(n); _tapan.erase(n); if not r.has_area(): return
	bloques[n] = r; var g := r.grow(0.24); var l := []
	for x in range(int(g.position.x / 0.25), int(g.end.x / 0.25) + 1): for y in range(int(g.position.y / 0.25), int(g.end.y / 0.25) + 1): var c := Vector2i(x, y); if _astar.is_in_boundsv(c) and not _astar.is_point_solid(c) and g.has_point((Vector2(c) + Vector2(0.5, 0.5)) * 0.25): _astar.set_point_solid(c, true); l.append(c)
	_tapan[n] = l
const SH7 := "res://iso_cap6/shaders/dentro/%s.gdshader"

func arma(_b: Basis) -> void:
	_arma7(); _rotura()
func _arma7() -> void:
	datos = JSON.parse_string(FileAccess.get_file_as_string("res://iso_cap6/datos/iglesia.json")); var tex: Texture2D = load("res://iso_cap6/arte/igl-planta.png"); _planta = tex.get_image(); if _planta.is_compressed(): _planta.decompress()
	for n in datos.cuartos: var c: Array = datos.cuartos[n]; cuartos[n] = Rect2(c[0], c[1], c[2] - c[0], c[3] - c[1])
	mat_piso = material("piso"); mat_piso.set_shader_parameter("capas", _capas()); var g: Node3D = load("res://iso_cap6/modelos/iglesia.glb").instantiate(); add_child(g)
	for m: MeshInstance3D in g.find_children("*", "MeshInstance3D"): var n := String(m.name); m.material_override = mat_piso; m.layers = 3; m.extra_cull_margin = 3.0; m.set_instance_shader_parameter("corta", 9.0); m.set_instance_shader_parameter("pared", 1.0 if n.begins_with("m") else 0.0); m.set_instance_shader_parameter("moja", 1.0 if n == "agua" else 0.0); piezas[n] = m
	for q in datos.muros: var h: bool = q.eje == "h"; muros.append({"id": q.id, "eje": q.eje, "l": q.l, "a": q.a, "b": q.b, "de": q.de, "tope": q.alto, "alto": q.alto, "piezas": piezas.keys().filter(func(n): return n == q.id or n.begins_with(q.id + "_")).map(func(n): return piezas[n])})
	for p in datos.puertas:
		var h: bool = p.eje == "h"; var s: float = p.b if p.fin else p.a; var o: float = p.a if p.fin else p.b; var bis := Vector2(s, p.l) if h else Vector2(p.l, s); var pun := Vector2(o, p.l) if h else Vector2(p.l, o); var hacia := Vector2(0, p.abre) if h else Vector2(p.abre, 0)
		var n: MeshInstance3D = piezas["p_" + String(p.id)]; n.position = Vector3(bis.x, 0, bis.y); puertas[p.id] = {"nodo": n, "bis": bis, "cierra": (pun - bis).normalized(), "largo": pun.distance_to(bis), "hacia": hacia, "va": 0.0, "abierta": false, "medio": (bis + pun) / 2.0, "muro": muros.filter(func(m): return m.id == p.muro)[0]}
	for i in datos.columnas.size(): columnas.append({"p": Vector2(datos.columnas[i][0], datos.columnas[i][1]), "nodo": piezas["c%d" % i], "alto": 6.4})
	_sv_alcance = _tira(Vector2i(2048, 4), "alcance", SubViewport.CLEAR_MODE_ALWAYS); mat_alcance = _sv_alcance.get_child(0).material; mat_alcance.set_shader_parameter("planta", tex)
	_sv_memoria = _tira(Vector2i(680, 320), "memoria", SubViewport.CLEAR_MODE_NEVER); mat_memoria = _sv_memoria.get_child(0).material; todos.append(mat_memoria); olvida()
	_astar.region = Rect2i(0, 0, 272, 128); _astar.cell_size = Vector2(0.25, 0.25); _astar.offset = Vector2(0.125, 0.125); _astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES; _astar.update()
	for x in 272: for y in 128: var d := lejos(Vector2(x + 0.5, y + 0.5) * 0.25); _astar.set_point_solid(Vector2i(x, y), d < 0.2); _astar.set_point_weight_scale(Vector2i(x, y), 1.0 if d > 0.4 else 2.5)
## Un material que sabe de la luz: queda anotado para que todos reciban lo mismo.
func material(sh: String) -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = load(SH7 % sh); todos.append(m); return m
func pon(k: String, v: Variant) -> void: for m in todos: m.set_shader_parameter(k, v)
## Después de crear todos los materiales: las imágenes que comparten y las ventanas.
func reparte() -> void:
	pon("planta", load("res://iso_cap6/arte/igl-planta.png")); pon("alcance", _sv_alcance.get_texture()); for m in todos: if m != mat_memoria: m.set_shader_parameter("memoria", _sv_memoria.get_texture())
	pon("vent_c", PackedVector4Array(datos.ventanas.map(func(q): var r: Rect2 = cuartos[q.cuarto]; return Vector4(r.position.x, r.position.y, r.end.x, r.end.y)))); pon("vent", PackedVector4Array(datos.ventanas.map(func(q): return Vector4(0.0 if q.eje == "h" else 1.0, q.a, q.b, 0.9))));  pon("vent_h", PackedVector2Array(datos.ventanas.map(func(q): return Vector2(q.y0, q.y1))))
func _capas() -> Texture2DArray:
	var i: Image = load("res://iso_cap6/arte/igl-capas.png").get_image(); if i.is_compressed(): i.decompress()
	i.convert(Image.FORMAT_RGBA8); var l: Array[Image] = []; for k in i.get_height() / 128: l.append(i.get_region(Rect2i(0, k * 128, 128, 128)))
	var t := Texture2DArray.new(); t.create_from_images(l); return t
func _tira(t: Vector2i, sh: String, limpia: int) -> SubViewport:
	var v := SubViewport.new(); v.size = t; v.disable_3d = true; v.transparent_bg = false; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; v.render_target_clear_mode = limpia; var r := ColorRect.new(); r.size = t; var m := ShaderMaterial.new(); m.shader = load(SH7 % sh); r.material = m; v.add_child(r); add_child(v); return v
func olvida() -> void: _sv_memoria.render_target_clear_mode = SubViewport.CLEAR_MODE_ONCE
## Afuera, nada de esto se calcula.
func prende(si: bool) -> void: visible = si; for v in [_sv_alcance, _sv_memoria]: v.render_target_update_mode = SubViewport.UPDATE_ALWAYS if si else SubViewport.UPDATE_DISABLED

# ---------- por dónde se camina ----------
func alto(_x: float, _z: float) -> float: return 0.0
func piso(_x: float, _z: float) -> float: return 0.0
func adentro(_x: float, _z: float) -> int: return 2
func pasto_alto(_p: Vector2) -> float: return 0.0
func pisa(_p: Vector2, _r: float, _va: Vector2) -> void: pass
func faros(_f: Callable) -> void: pass
func _px(p: Vector2, canal: int) -> float:
	var q := (p / TAM7 * Vector2(1360, 640) - Vector2(0.5, 0.5)).clamp(Vector2.ZERO, Vector2(1358.99, 638.99)); var x := int(q.x); var y := int(q.y); var f := q - Vector2(x, y)
	return lerpf(lerpf(_planta.get_pixel(x, y)[canal], _planta.get_pixel(x + 1, y)[canal], f.x), lerpf(_planta.get_pixel(x, y + 1)[canal], _planta.get_pixel(x + 1, y + 1)[canal], f.x), f.y)
func _seg(p: Vector2, a: Vector2, b: Vector2) -> float: return p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b))
## Distancia a lo más cercano: paredes, muebles y puertas cerradas.
func lejos(p: Vector2) -> float: return _px(p, 2)
func _cerrada(p: Vector2) -> Dictionary: ## la puerta cerrada que esté encima
	for d in puertas.values(): if d.va < 0.6 and _seg(p, d.bis, d.bis + d.cierra * d.largo) < 0.45: return d
	return {}
func saca(p: Vector2, r: float, _salta := 0.0) -> Vector2:
	r = minf(r, 0.3)
	for i in 4:
		var d := lejos(p); if d >= r: break
		var g := Vector2(lejos(p + Vector2(0.06, 0)) - lejos(p - Vector2(0.06, 0)), lejos(p + Vector2(0, 0.06)) - lejos(p - Vector2(0, 0.06))); if g.length() < 0.001: break
		p += g.normalized() * (r - d)
	for q: Rect2 in bloques.values(): # los bancos sueltos
		var e := q.grow(r); if not e.has_point(p): continue
		var o := [p.x - e.position.x, e.end.x - p.x, p.y - e.position.y, e.end.y - p.y]; var k := o.find(o.min())
		if k == 0: p.x = e.position.x
		elif k == 1: p.x = e.end.x
		elif k == 2: p.y = e.position.y
		else: p.y = e.end.y
	var c := _cerrada(p)
	if c: var q := Geometry2D.get_closest_point_to_segment(p, c.bis, c.bis + c.cierra * c.largo); var n := Vector2(c.cierra.y, -c.cierra.x); var s := signf((p - q).dot(n)); if absf((p - q).dot(n)) < r + 0.04: p = q + n * (r + 0.04) * (s if s != 0.0 else 1.0) + c.cierra * (p - q).dot(c.cierra)
	return p.clamp(Vector2(0.2, 0.2), TAM7 - Vector2(0.2, 0.2))
## Hasta dónde llega una recta sin pared ni puerta cerrada: de 0 a 1. y: a qué altura; los muebles más altos también cortan.
func corta(a: Vector2, b: Vector2, y := 1.2) -> float:
	var l := a.distance_to(b); if l < 0.01: return 1.0
	var t := 0.0
	while t < l:
		var p := a + (b - a) * (t / l); var d := _px(p, 0) * 2.0
		for q in puertas.values(): d = minf(d, _seg(p, q.bis, q.bis + _hoja(q) * q.largo) - 0.03)
		if d < 0.03 or t > 0.3 and _px(p, 1) * 2.6 > y: return t / l
		t += maxf(0.06, minf(d * 0.9, 0.25))
	return 1.0
func despejado(a: Vector2, b: Vector2, r: float) -> bool:
	r = minf(r, 0.24); var l := a.distance_to(b); var n := maxi(1, int(l / 0.15)); for i in range(1, n + 1): var p := a.lerp(b, float(i) / n); if lejos(p) < r or _cerrada(p) or bloques.values().any(func(k): return k.grow(r).has_point(p)): return false
	return true
func camino(p: Vector2, q: Vector2, quien: Object = null) -> Vector2:
	if despejado(p, q, 0.24): return q
	var id := quien.get_instance_id() if quien else 0; var r: Dictionary = _rutas.get(id, {})
	if r.is_empty() or r.a.distance_to(q) > 0.6 or reloj - r.t > 1.0: r = {"a": q, "t": reloj, "l": _astar.get_point_path(_libre(p), _libre(q), true)}; _rutas[id] = r
	var l: PackedVector2Array = r.l; if l.is_empty(): return q
	var k := 0; var m := 1e9
	for i in l.size(): var d := l[i].distance_squared_to(p); if d < m: m = d; k = i
	var s := mini(k + 1, l.size() - 1); for i in range(mini(k + 8, l.size() - 1), k, -1): if despejado(p, l[i], 0.22): s = i; break
	return l[s] if s < l.size() - 1 else q
func _libre(p: Vector2) -> Vector2i:
	var c := Vector2i((p / 0.25).floor()); if _astar.is_in_boundsv(c) and not _astar.is_point_solid(c): return c
	var m := c; var d := 1e9; for x in range(-5, 6): for y in range(-5, 6): var q := c + Vector2i(x, y); if _astar.is_in_boundsv(q) and not _astar.is_point_solid(q): var e := (Vector2(q) * 0.25 + Vector2(0.125, 0.125)).distance_to(p); if e < d: d = e; m = q
	return m
func cuarto(p: Vector2) -> String:
	for n in cuartos: if cuartos[n].has_point(p): return n
	return ""

# ---------- puertas y paredes ----------
func _hoja(q: Dictionary) -> Vector2: return (q.cierra as Vector2).rotated(q.cierra.angle_to(q.hacia) * 1.08 * smoothstep(0.0, 1.0, q.va)) # abre un poco más que derecho
func abre(n: String, si := true, ya := false) -> void: puertas[n].abierta = si; if ya: puertas[n].va = 1.0 if si else 0.0
func avanza(dt: float, ojo: Vector2) -> void:
	reloj += dt; var h := PackedVector4Array()
	for q in puertas.values():
		q.va = move_toward(q.va, 1.0 if q.abierta else 0.0, dt / 0.45); var d := _hoja(q); q.nodo.rotation.y = atan2(-d.y, d.x) + sin(reloj * 60.0) * 0.012 * q.get("tiembla", 0.0); q["tiembla"] = move_toward(q.get("tiembla", 0.0), 0.0, dt * 5.0); h.append(Vector4(q.bis.x, q.bis.y, q.bis.x + d.x * q.largo, q.bis.y + d.y * q.largo))
	while h.size() < 8: h.append(Vector4(-9, -9, -9, -8))
	mat_alcance.set_shader_parameter("hojas", h); mat_alcance.set_shader_parameter("ojo", ojo); pon("ojo", ojo); baja(dt, ojo)
## Quedan altas las paredes del fondo de donde está Josefa (y de lo que se une sin puerta); las otras se bajan para que no tapen.
const JUNTOS7 := {"nave": ["nave", "atrio"], "atrio": ["nave"]}
func baja(dt: float, ojo: Vector2) -> void:
	var c := cuarto(ojo); if c: ahi = c
	var ven: Array = JUNTOS7.get(ahi, [ahi])
	for m in muros:
		var sube: bool = m.de[0] != ahi and m.de[1] in ven # la de atrás (norte u oeste) de ese cuarto
		if m.de[1] == "atrio": sube = false
		m.alto = move_toward(m.alto, m.tope if sube else Iso5Ajustes.BAJA, dt * 16.0); for n: MeshInstance3D in m.piezas: n.set_instance_shader_parameter("corta", m.alto + 0.001)
	for q in puertas.values(): q.nodo.set_instance_shader_parameter("corta", maxf(q.muro.alto, 0.95 if q.largo > 1.5 else 0.6))
	for c_ in columnas: # las que quedan adelante de ella se cortan
		var tapa: bool = ahi != "nave" or c_.p.x + c_.p.y > ojo.x + ojo.y - 1.0
		c_.alto = move_toward(c_.alto, 0.62 if tapa else 6.4, dt * 16.0); c_.nodo.set_instance_shader_parameter("corta", c_.alto + 0.001)

# ---------- las luces ----------
## Las velas: dónde, hasta dónde, cuánto y en qué cuarto. Se van gastando con las horas.
const VELA := Color(2.7, 1.62, 0.72)
## Casi todas las velas se apagaron. Quedan dos caídas en el altar, una en la sacristía y lo que se prendió con ellas.
const FAROLES7 := [[Vector3(20.6, 0.7, 14.2), 9.0, 0.85, "nave"], [Vector3(47.0, 0.5, 20.4), 9.5, 1.15, "nave"], [Vector3(33.0, 0.5, 9.8), 7.5, 0.7, "nave"], [Vector3(8.45, 1.15, 23.5), 8.5, 0.8, "sacristia"]]
var gastan := 1.0 ## 1, recién prendidas; baja con las horas
func alumbran(cerca: Vector2) -> Array:
	var l := []
	for i in FAROLES7.size():
		var q: Array = FAROLES7[i]; var k: float = (0.9 + 0.06 * sin(reloj * 8.0 + i * 4.0) + 0.05 * sin(reloj * 13.0 + i * 7.0)) * q[2] * gastan
		var d: float = cerca.distance_to(Vector2(q[0].x, q[0].z)); if d < 26.0: l.append([d, [q[0], q[1], VELA * k, cuartos[q[3]]]])
	l.sort_custom(func(a, b): return a[0] < b[0]); return l.map(func(q): return q[1])

# ---------- lo que quedó ----------
const PALO := [Color("4a3220"), Color("5c4028"), Color("3a2618")]
const CASCOTE := [Color("8a7a6a"), Color("a08c78"), Color("6e6258"), Color("9a4a38")]
## Vigas caídas, cascotes y bancos partidos. Las vigas grandes no se pueden atravesar.
const VIGAS := [[Vector2(40.0, 14.6), 5.6, 0.5], [Vector2(41.4, 16.2), 4.4, -0.35], [Vector2(28.8, 18.8), 4.6, 1.15], [Vector2(52.5, 11.4), 4.0, -0.9]]
const MONTONES := [[Vector2(41.0, 15.3), 2.0, 70], [Vector2(29.0, 19.4), 1.4, 40], [Vector2(53.0, 11.0), 1.3, 34], [Vector2(24.2, 12.4), 1.0, 24], [Vector2(61.2, 18.6), 1.1, 30]]
const ASTILLAS := [Vector2(58.6, 11.6), Vector2(58.4, 20.0), Vector2(56.2, 21.6), Vector2(49.5, 18.4), Vector2(36.0, 12.0), Vector2(32.0, 20.0)]
func _rotura() -> void:
	var az := RandomNumberGenerator.new(); az.seed = 7; var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 3: var a: Vector2 = [Vector2(58.6, 11.6), Vector2(58.4, 20.0), Vector2(56.2, 21.6)][i]; var n: MeshInstance3D = piezas["b%d" % (i + 1)]; n.position = Vector3(a.x, 0, a.y); n.rotation = Vector3(0, [0.9, -1.1, 0.5][i], 0); bloquea("b%d" % (i + 1), Rect2(a - Vector2(0.7, 0.8), Vector2(1.4, 1.6)))
	for i in VIGAS.size():
		var v: Array = VIGAS[i]; caja(st, Transform3D(Basis(Vector3.UP, v[2]) * Basis(Vector3.BACK, 0.06 + 0.03 * i), Vector3(v[0].x, 0.26 + 0.05 * i, v[0].y)), Vector3(v[1], 0.26, 0.24), PALO[i % 3])
		for k in 5: var q: Vector2 = v[0] + Vector2.from_angle(-v[2]) * (k - 2) * v[1] * 0.2; bloquea("viga%d%d" % [i, k], Rect2(q - Vector2(0.24, 0.24), Vector2(0.48, 0.48)))
	for m in MONTONES: for i in m[2]: var d: float = m[1] * sqrt(az.randf()); var q: Vector2 = m[0] + Vector2.from_angle(az.randf() * TAU) * d; var t: float = az.randf_range(0.06, 0.24) * (1.3 - d / m[1] * 0.6); caja(st, Transform3D(Basis.from_euler(Vector3(az.randf(), az.randf() * TAU, az.randf())), Vector3(q.x, t * 0.4 + 0.22 * maxf(0.0, 1.0 - d / m[1]) * az.randf(), q.y)), Vector3(t * 1.5, t, t * 1.2), CASCOTE[az.randi() % 4])
	for p in ASTILLAS: for i in 9: caja(st, Transform3D(Basis.from_euler(Vector3(0, az.randf() * TAU, az.randf_range(-0.12, 0.25))), Vector3(p.x + az.randf_range(-1.1, 1.1), 0.06, p.y + az.randf_range(-1.1, 1.1))), Vector3(az.randf_range(0.3, 1.1), 0.06, az.randf_range(0.06, 0.16)), PALO[az.randi() % 3])
	st.generate_normals(); suelto(st.commit(), "cuerpo")
## Una malla suelta con los colores en los vértices.
func suelto(m: Mesh, sh := "cuerpo") -> MeshInstance3D:
	var n := MeshInstance3D.new(); n.mesh = m; n.material_override = material(sh); n.layers = 3; n.extra_cull_margin = 2.0; n.set_instance_shader_parameter("tinte", Color.WHITE); n.set_instance_shader_parameter("golpe", 0.0); add_child(n); return n
static func caja(st: SurfaceTool, t: Transform3D, m: Vector3, c: Color) -> void:
	var h := m / 2.0; st.set_color(c.srgb_to_linear()); for e in [Vector3.RIGHT, Vector3.LEFT, Vector3.UP, Vector3.DOWN, Vector3.BACK, Vector3.FORWARD]:
		var u := Vector3(e.y, e.z, e.x); var w: Vector3 = e.cross(u); var q := [e - u - w, e + u - w, e + u + w, e - u + w].map(func(p): return t * (p * h))
		for k in [0, 2, 1, 0, 3, 2]: st.add_vertex(q[k])
