class_name Iso5Adentro
extends Iso5Mundo
## El Hospital Central por dentro: el modelo, las paredes que se bajan, las puertas, por dónde se camina, y lo que necesitan los shaders para saber qué ve Tomero. Es el mismo sistema del piso 7 isométrico (prototypes/piso7-iso-concept), con otro plano.

const TAM := Vector2(50, 32)
var datos: Dictionary
var todos: Array[ShaderMaterial] = [] ## los que usan dentro/luz.gdshaderinc
var mat_piso: ShaderMaterial
var mat_alcance: ShaderMaterial
var mat_memoria: ShaderMaterial
var piezas := {} ## nombre: MeshInstance3D
var muros := []
var puertas := {} ## nombre: {nodo, bis, cierra, largo, hacia, va (0 a 1), abierta, medio, muro}
var cajones := [] ## las puertas de la morgue que se abren: nodo, x, y, z, fila, va (0 a 1), abierto
var cuartos := {}
var ahi := "" ## el cuarto donde está Tomero
var _planta: Image
var _sv_alcance: SubViewport
var _sv_memoria: SubViewport
const SH := "res://iso_cap5/shaders/dentro/%s.gdshader"

func arma(_b: Basis) -> void:
	datos = JSON.parse_string(FileAccess.get_file_as_string("res://iso_cap5/datos/hospital.json")); var tex: Texture2D = load("res://iso_cap5/arte/hosp-planta.png"); _planta = tex.get_image(); if _planta.is_compressed(): _planta.decompress()
	for n in datos.cuartos: var c: Array = datos.cuartos[n]; cuartos[n] = Rect2(c[0], c[1], c[2] - c[0], c[3] - c[1])
	mat_piso = material("piso"); mat_piso.set_shader_parameter("capas", _capas()); var g: Node3D = load("res://iso_cap5/modelos/hospital.glb").instantiate(); add_child(g)
	for m: MeshInstance3D in g.find_children("*", "MeshInstance3D"): var n := String(m.name); m.material_override = mat_piso; m.layers = 3; m.extra_cull_margin = 3.0; m.set_instance_shader_parameter("corta", 9.0); m.set_instance_shader_parameter("pared", 1.0 if n.begins_with("m") else 0.0); m.set_instance_shader_parameter("moja", 1.0 if n == "agua" else 0.0); piezas[n] = m
	for q in datos.muros: var h: bool = q.eje == "h"; muros.append({"id": q.id, "eje": q.eje, "l": q.l, "a": q.a, "b": q.b, "de": q.de, "alto": 0.3, "piezas": piezas.keys().filter(func(n): return n == q.id or n.begins_with(q.id + "_")).map(func(n): return piezas[n])})
	for p in datos.puertas:
		var h: bool = p.eje == "h"; var s: float = p.b if p.fin else p.a; var o: float = p.a if p.fin else p.b; var bis := Vector2(s, p.l) if h else Vector2(p.l, s); var pun := Vector2(o, p.l) if h else Vector2(p.l, o); var hacia := Vector2(0, p.abre) if h else Vector2(p.abre, 0)
		var n: MeshInstance3D = piezas["p_" + p.id]; n.position = Vector3(bis.x, 0, bis.y); puertas[p.id] = {"nodo": n, "bis": bis, "cierra": (pun - bis).normalized(), "largo": pun.distance_to(bis), "hacia": hacia, "va": 0.0, "abierta": false, "medio": (bis + pun) / 2.0, "muro": muros.filter(func(m): return m.id == p.muro)[0]}
	for q in datos.cajones: q["nodo"] = piezas[q.pieza]; q.nodo.position = Vector3(q.x - 0.45, q.y, q.z); q["va"] = 0.0; q["abierto"] = false; cajones.append(q)
	_sv_alcance = _tira(Vector2i(2048, 4), "alcance", SubViewport.CLEAR_MODE_ALWAYS); mat_alcance = _sv_alcance.get_child(0).material; mat_alcance.set_shader_parameter("planta", tex)
	_sv_memoria = _tira(Vector2i(500, 320), "memoria", SubViewport.CLEAR_MODE_NEVER); mat_memoria = _sv_memoria.get_child(0).material; todos.append(mat_memoria); olvida()
	_astar.region = Rect2i(0, 0, 200, 128); _astar.cell_size = Vector2(0.25, 0.25); _astar.offset = Vector2(0.125, 0.125); _astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES; _astar.update()
	for x in 200: for y in 128: var d := lejos(Vector2(x + 0.5, y + 0.5) * 0.25); _astar.set_point_solid(Vector2i(x, y), d < 0.2); _astar.set_point_weight_scale(Vector2i(x, y), 1.0 if d > 0.4 else 2.5)
## Un material que sabe de la luz: queda anotado para que todos reciban lo mismo.
func material(sh: String) -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = load(SH % sh); todos.append(m); return m
func pon(k: String, v: Variant) -> void: for m in todos: m.set_shader_parameter(k, v)
## Después de crear todos los materiales: las imágenes que comparten y las ventanas.
func reparte() -> void:
	pon("planta", load("res://iso_cap5/arte/hosp-planta.png")); pon("alcance", _sv_alcance.get_texture()); for m in todos: if m != mat_memoria: m.set_shader_parameter("memoria", _sv_memoria.get_texture())
	pon("vent_c", PackedVector4Array(datos.ventanas.map(func(q): var r: Rect2 = cuartos[q.cuarto]; return Vector4(r.position.x, r.position.y, r.end.x, r.end.y)))); pon("vent", PackedVector4Array(datos.ventanas.map(func(q): return Vector4(0.0 if q.eje == "h" else 1.0, q.a, q.b, 0.8))))
func _capas() -> Texture2DArray:
	var i: Image = load("res://iso_cap5/arte/hosp-capas.png").get_image(); if i.is_compressed(): i.decompress()
	i.convert(Image.FORMAT_RGBA8); var l: Array[Image] = []; for k in i.get_height() / 128: l.append(i.get_region(Rect2i(0, k * 128, 128, 128)))
	var t := Texture2DArray.new(); t.create_from_images(l); return t
func _tira(t: Vector2i, sh: String, limpia: int) -> SubViewport:
	var v := SubViewport.new(); v.size = t; v.disable_3d = true; v.transparent_bg = false; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; v.render_target_clear_mode = limpia; var r := ColorRect.new(); r.size = t; var m := ShaderMaterial.new(); m.shader = load(SH % sh); r.material = m; v.add_child(r); add_child(v); return v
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
	var q := (p / TAM * Vector2(1000, 640) - Vector2(0.5, 0.5)).clamp(Vector2.ZERO, Vector2(998.99, 638.99)); var x := int(q.x); var y := int(q.y); var f := q - Vector2(x, y)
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
	var c := _cerrada(p)
	if c: var q := Geometry2D.get_closest_point_to_segment(p, c.bis, c.bis + c.cierra * c.largo); var n := Vector2(c.cierra.y, -c.cierra.x); var s := signf((p - q).dot(n)); if absf((p - q).dot(n)) < r + 0.04: p = q + n * (r + 0.04) * (s if s != 0.0 else 1.0) + c.cierra * (p - q).dot(c.cierra)
	return p.clamp(Vector2(0.2, 0.2), TAM - Vector2(0.2, 0.2))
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
	r = minf(r, 0.24); var l := a.distance_to(b); var n := maxi(1, int(l / 0.15)); for i in range(1, n + 1): var p := a.lerp(b, float(i) / n); if lejos(p) < r or _cerrada(p): return false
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
## Los cajones se abren de un golpe y rebotan.
func abre_cajon(i: int, si := true, ya := false) -> void: cajones[i].abierto = si; cajones[i].va = 1.0 if ya and si else 0.0
func _cajones(dt: float) -> void:
	for q in cajones: q.va = move_toward(q.va, 1.0 if q.abierto else 0.0, dt / 0.55); var k: float = q.va; q.nodo.rotation.y = -(1.95 * (1.0 - pow(1.0 - k, 3.0)) - 0.35 * sin(k * PI) * k) + sin(reloj * 55.0) * 0.03 * q.get("tiembla", 0.0); q["tiembla"] = move_toward(q.get("tiembla", 0.0), 0.0, dt * 4.0)
func avanza(dt: float, ojo: Vector2) -> void:
	_cajones(dt)
	reloj += dt; var h := PackedVector4Array()
	for q in puertas.values():
		q.va = move_toward(q.va, 1.0 if q.abierta else 0.0, dt / 0.45); var d := _hoja(q); q.nodo.rotation.y = atan2(-d.y, d.x) + sin(reloj * 60.0) * 0.012 * q.get("tiembla", 0.0); q["tiembla"] = move_toward(q.get("tiembla", 0.0), 0.0, dt * 5.0); h.append(Vector4(q.bis.x, q.bis.y, q.bis.x + d.x * q.largo, q.bis.y + d.y * q.largo))
	while h.size() < 8: h.append(Vector4(-9, -9, -9, -8))
	mat_alcance.set_shader_parameter("hojas", h); mat_alcance.set_shader_parameter("ojo", ojo); pon("ojo", ojo); baja(dt, ojo)
## Quedan altas las paredes del fondo de donde está Tomero (y de lo que se une sin puerta); las otras se bajan para que no tapen.
const JUNTOS := {"pasillo": ["pasillo", "guardia"], "esc1": ["esc1", "pasillo"], "esc2": ["esc2", "sub"]}
func baja(dt: float, ojo: Vector2) -> void:
	var c := cuarto(ojo); if c: ahi = c
	var ven: Array = JUNTOS.get(ahi, [ahi])
	for m in muros:
		var sube: bool = m.de[0] != ahi and m.de[1] in ven # la de atrás (norte u oeste) de ese cuarto
		m.alto = move_toward(m.alto, 2.5 if sube else Iso5Ajustes.BAJA, dt * 7.0); for n: MeshInstance3D in m.piezas: n.set_instance_shader_parameter("corta", m.alto + 0.001)
	for q in puertas.values(): q.nodo.set_instance_shader_parameter("corta", maxf(q.muro.alto, Iso5Ajustes.BAJA))

# ---------- las luces ----------
## Las que alumbran siempre: dónde, hasta dónde, color, cuarto y cómo se porta. Las de kerosén son las del capítulo publicado; el resto del lugar, casi nada.
const KEROSEN := Color(2.9, 1.85, 0.85)
const FAROLES := [[Vector3(7.6, 1.3, 7.5), 9.5, KEROSEN, "guardia", 0], [Vector3(18.0, 0.75, 7.85), 7.2, KEROSEN, "pasillo", 0], [Vector3(29.4, 0.75, 7.85), 7.2, KEROSEN, "pasillo", 1], [Vector3(42.6, 0.75, 7.85), 7.0, KEROSEN, "pasillo", 0], [Vector3(31.9, 1.3, 4.45), 7.0, KEROSEN, "farmacia", 0],
	[Vector3(5.6, 0.75, 21.5), 6.4, KEROSEN, "sub", 0], [Vector3(24.6, 0.75, 21.5), 6.0, KEROSEN, "sub", 0], [Vector3(13.0, 2.2, 22.7), 6.6, Color(0.85, 1.05, 0.72), "sub", 2], # el único tubo que anda
	[Vector3(26.7, 0.75, 21.0), 6.0, KEROSEN, "morgue", 0], [Vector3(42.3, 0.75, 24.3), 6.4, KEROSEN, "morgue", 0], [Vector3(35.0, 2.6, 24.2), 11.0, Color(0.62, 0.92, 0.9), "morgue", 3],
	[Vector3(47.8, 1.25, 23.6), 6.6, KEROSEN, "farmacia2", 0], [Vector3(48.3, 1.2, 21.0), 2.8, Color(0.5, 1.0, 0.95), "farmacia2", 0]]
var corte := 1.0 ## 1, o casi nada mientras dura un apagón
func alumbran(cerca: Vector2) -> Array:
	var l := []
	for i in FAROLES.size():
		var q: Array = FAROLES[i]; var k := 0.92 + 0.08 * sin(reloj * 8.0 + i * 4.0)
		match q[4]:
			1: k *= 0.25 if sin(reloj * 11.0) * sin(reloj * 2.3) > 0.4 else 1.0
			2: k = 1.0 if sin(reloj * 31.0) * sin(reloj * 2.7) < 0.3 else 0.2
			3: k = 1.0 if sin(reloj * 23.0) * sin(reloj * 1.9) < 0.55 else 0.3
		var r: Rect2 = cuartos[q[3]]; if q[3] == "guardia": r = Rect2(0, 5, 22, 10)
		elif q[3] == "pasillo": r = Rect2(0, 7.4, 46, 7.6) # se une sin puertas
		var d: float = cerca.distance_to(Vector2(q[0].x, q[0].z)); if d < 20.0: l.append([d, [q[0], q[1], q[2] * k * corte, r]])
	l.sort_custom(func(a, b): return a[0] < b[0]); return l.map(func(q): return q[1])
