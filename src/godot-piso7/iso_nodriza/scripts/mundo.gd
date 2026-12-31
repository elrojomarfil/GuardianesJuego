class_name IsoMMundo
extends Iso5Mundo
## La nave por dentro: el modelo, las paredes que se bajan, las esclusas, por dónde se camina y lo que necesitan los shaders para saber qué se ve. Es el sistema del hospital (iso_cap5/scripts/adentro.gd) con cuartos de cualquier forma.

const TAM := Vector2(80, 80)
const SH := "res://iso_nodriza/shaders/%s.gdshader"
const PM := 16.0 ## píxeles por metro de planta.png
var datos: Dictionary
var lug: Dictionary
var todos: Array[ShaderMaterial] = [] ## los que usan luz.gdshaderinc
var mat_piso: ShaderMaterial
var mat_alcance: ShaderMaterial
var mat_memoria: ShaderMaterial
var piezas := {}
var muros := []
var puertas := {} ## nombre: {nodo, a, b, va, abierta, medio, de}
var cuartos := {}
var cajas := {} ## el rectángulo de cada cuarto
var ahi := ""
var corte := 1.0 ## 1, o casi nada después del apagón
var pulso := 1.0 ## las luces celestes
var _planta: Image
var _sv_alcance: SubViewport
var _sv_memoria: SubViewport
var _luces := []

func arma(_b: Basis) -> void:
	datos = JSON.parse_string(FileAccess.get_file_as_string("res://iso_nodriza/datos/nave.json")); lug = datos.lugares; var tex: Texture2D = load("res://iso_nodriza/arte/planta.png"); _planta = tex.get_image(); if _planta.is_compressed(): _planta.decompress()
	for n in datos.cuartos: cuartos[n] = PackedVector2Array(datos.cuartos[n].map(func(q): return Vector2(q[0], q[1])))
	for n in cuartos: var r := Rect2(cuartos[n][0], Vector2.ZERO); for q in cuartos[n]: r = r.expand(q); cajas[n] = r
	mat_piso = material("piso"); mat_piso.set_shader_parameter("capas", _capas()); var g: Node3D = load("res://iso_nodriza/modelos/nave.glb").instantiate(); add_child(g)
	for m: MeshInstance3D in g.find_children("*", "MeshInstance3D"): var n := String(m.name); _viste(m); m.set_instance_shader_parameter("pared", 1.0 if n.begins_with("m_") else 0.0); piezas[n] = m; m.visible = not (n.begins_with("t_") or n.begins_with("v_"))
	for q in datos.muros: if piezas.has("m_" + q.id): muros.append({"de": q.de, "alta": q.alta, "alto": 0.3, "nodo": piezas["m_" + q.id]})
	for p in datos.puertas: var n: MeshInstance3D = piezas["p_" + p.id]; n.position = Vector3(p.x, 0, p.z); puertas[p.id] = {"nodo": n, "a": Vector2(p.x, p.z - 1), "b": Vector2(p.x, p.z + 1), "va": 0.0, "abierta": false, "medio": Vector2(p.x, p.z), "de": p.de, "alto": 0.3}
	for q in datos.luces: _luces.append({"p": Vector3(q[0], q[1], q[2]), "r": q[3], "k": q[4], "c": q[5], "viva": 1.0})
	_sv_alcance = _tira(Vector2i(2048, 4), "alcance", SubViewport.CLEAR_MODE_ALWAYS); mat_alcance = _sv_alcance.get_child(0).material; mat_alcance.set_shader_parameter("planta", tex)
	_sv_memoria = _tira(Vector2i(480, 480), "memoria", SubViewport.CLEAR_MODE_NEVER); mat_memoria = _sv_memoria.get_child(0).material; todos.append(mat_memoria); olvida()
	_astar.region = Rect2i(0, 0, 320, 320); _astar.cell_size = Vector2(0.25, 0.25); _astar.offset = Vector2(0.125, 0.125); _astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES; _astar.update()
	for x in 320: for y in 320: var d := lejos(Vector2(x + 0.5, y + 0.5) * 0.25); _astar.set_point_solid(Vector2i(x, y), d < 0.22); _astar.set_point_weight_scale(Vector2i(x, y), 1.0 if d > 0.4 else 2.5)
func _viste(m: MeshInstance3D) -> void: m.material_override = mat_piso; m.layers = 3; m.extra_cull_margin = 3.0; m.set_instance_shader_parameter("corta", 9.0)
## Una copia de una pieza suelta (t_ancla, v_vidrio...), en un lugar.
func copia(n: String, p: Vector3, m: ShaderMaterial = null, padre: Node = self) -> MeshInstance3D:
	var c := MeshInstance3D.new(); c.mesh = piezas[n].mesh; _viste(c); c.position = p; padre.add_child(c)
	if m: c.material_override = m
	return c
func material(sh: String) -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = load(SH % sh); todos.append(m); return m
func pon(k: String, v: Variant) -> void: for m in todos: m.set_shader_parameter(k, v)
func reparte() -> void: pon("planta", load("res://iso_nodriza/arte/planta.png")); pon("alcance", _sv_alcance.get_texture()); for m in todos: if m != mat_memoria: m.set_shader_parameter("memoria", _sv_memoria.get_texture())
func _capas() -> Texture2DArray:
	var i: Image = load("res://iso_nodriza/arte/capas.png").get_image(); if i.is_compressed(): i.decompress()
	i.convert(Image.FORMAT_RGBA8); var l: Array[Image] = []; for k in i.get_height() / 128: l.append(i.get_region(Rect2i(0, k * 128, 128, 128)))
	var t := Texture2DArray.new(); t.create_from_images(l); return t
func _tira(t: Vector2i, sh: String, limpia: int) -> SubViewport:
	var v := SubViewport.new(); v.size = t; v.disable_3d = true; v.transparent_bg = false; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; v.render_target_clear_mode = limpia; var r := ColorRect.new(); r.size = t; var m := ShaderMaterial.new(); m.shader = load(SH % sh); r.material = m; v.add_child(r); add_child(v); return v
func olvida() -> void: _sv_memoria.render_target_clear_mode = SubViewport.CLEAR_MODE_ONCE

# ---------- por dónde se camina ----------
func alto(_x: float, _z: float) -> float: return 0.0
func piso(_x: float, _z: float) -> float: return 0.0
func adentro(_x: float, _z: float) -> int: return 2
func pasto_alto(_p: Vector2) -> float: return 0.0
func pisa(_p: Vector2, _r: float, _va: Vector2) -> void: pass
func faros(_f: Callable) -> void: pass
func _px(p: Vector2, canal: int) -> float:
	var q := (p * PM - Vector2(0.5, 0.5)).clamp(Vector2.ZERO, Vector2(1278.99, 1278.99)); var x := int(q.x); var y := int(q.y); var f := q - Vector2(x, y)
	return lerpf(lerpf(_planta.get_pixel(x, y)[canal], _planta.get_pixel(x + 1, y)[canal], f.x), lerpf(_planta.get_pixel(x, y + 1)[canal], _planta.get_pixel(x + 1, y + 1)[canal], f.x), f.y)
func _seg(p: Vector2, a: Vector2, b: Vector2) -> float: return p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b))
func lejos(p: Vector2) -> float: return _px(p, 2)
func _cerrada(p: Vector2) -> Dictionary:
	for d in puertas.values(): if d.va < 0.6 and _seg(p, d.a, d.b) < 0.45: return d
	return {}
func saca(p: Vector2, r: float, _salta := 0.0) -> Vector2:
	r = minf(r, 0.45)
	for i in 4:
		var d := lejos(p); if d >= r: break
		var g := Vector2(lejos(p + Vector2(0.08, 0)) - lejos(p - Vector2(0.08, 0)), lejos(p + Vector2(0, 0.08)) - lejos(p - Vector2(0, 0.08))); if g.length() < 0.001: break
		p += g.normalized() * (r - d)
	var c := _cerrada(p); if c: var s := signf(p.x - c.medio.x); p.x = c.medio.x + (s if s != 0.0 else 1.0) * maxf(r + 0.06, absf(p.x - c.medio.x))
	return p.clamp(Vector2(0.2, 0.2), TAM - Vector2(0.2, 0.2))
func corta(a: Vector2, b: Vector2, y := 1.2) -> float:
	var l := a.distance_to(b); if l < 0.01: return 1.0
	var t := 0.0
	while t < l:
		var p := a + (b - a) * (t / l); var d := _px(p, 0) * 2.0
		for q in puertas.values(): if q.va < 0.6: d = minf(d, _seg(p, q.a, q.b) - 0.03)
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
	var m := c; var d := 1e9; for x in range(-7, 8): for y in range(-7, 8): var q := c + Vector2i(x, y); if _astar.is_in_boundsv(q) and not _astar.is_point_solid(q): var e := (Vector2(q) * 0.25 + Vector2(0.125, 0.125)).distance_to(p); if e < d: d = e; m = q
	return m
func cuarto(p: Vector2) -> String:
	for n in cuartos: if Geometry2D.is_point_in_polygon(p, cuartos[n]): return n
	return ""

# ---------- esclusas y paredes ----------
func abre(n: String, si := true, ya := false) -> void: puertas[n].abierta = si; if ya: puertas[n].va = 1.0 if si else 0.0
func avanza(dt: float, ojo: Vector2) -> void:
	reloj += dt; var h := PackedVector4Array()
	for q in puertas.values(): q.va = move_toward(q.va, 1.0 if q.abierta else 0.0, dt / 0.8); q.nodo.position.y = -2.45 * smoothstep(0.0, 1.0, q.va); if q.va < 0.35: h.append(Vector4(q.a.x, q.a.y, q.b.x, q.b.y))
	while h.size() < 8: h.append(Vector4(-9, -9, -9, -8))
	mat_alcance.set_shader_parameter("hojas", h); mat_alcance.set_shader_parameter("ojo", ojo); pon("ojo", ojo); baja(dt, ojo)
## Quedan altas las paredes del fondo del cuarto donde se está; las otras se bajan para que no tapen.
func baja(dt: float, ojo: Vector2, ya := false) -> void:
	var c := cuarto(ojo); if c: ahi = c
	for m in muros: m.alto = move_toward(m.alto, 2.92 if m.alta and m.de == ahi else Iso5Ajustes.BAJA, 9.0 if ya else dt * 7.0); m.nodo.set_instance_shader_parameter("corta", m.alto + 0.001)
	for q in puertas.values(): q.alto = move_toward(q.alto, 2.92 if q.de[1] == ahi else Iso5Ajustes.BAJA + 0.1, 9.0 if ya else dt * 7.0); q.nodo.set_instance_shader_parameter("corta", q.alto)

# ---------- las luces ----------
const COLOR := {"ambar": Color(3.3, 1.85, 0.78), "azul": Color(1.2, 1.9, 2.2), "nieve": Color(1.1, 1.4, 2.1), "tubo": Color(0.8, 1.6, 2.0), "plasma": Color(0.4, 1.3, 1.6), "espejo": Color(3.0, 2.5, 1.9)}
func alumbran(cerca: Vector2) -> Array:
	var l := []
	for i in _luces.size():
		var q: Dictionary = _luces[i]; if q.viva < 0.02: continue
		var d: float = cerca.distance_to(Vector2(q.p.x, q.p.z)); if d > 15.0: continue
		var k: float = q.viva * (0.93 + 0.07 * sin(reloj * 5.0 + i * 4.0)); if q.k in ["ambar", "espejo"]: k *= corte * (0.35 if corte < 0.9 and sin(reloj * 19.0 + i) * sin(reloj * 2.3 + i) > 0.3 else 1.0)
		elif q.k == "tubo": k *= pulso * (0.85 + 0.15 * sin(reloj * 1.3 + i))
		if k > 0.02: l.append([d - (4.0 if q.c == ahi else 0.0), [q.p, q.r * (1.35 if q.k != "tubo" else 1.1), COLOR[q.k] * k, cajas[q.c]]])
	l.sort_custom(func(a, b): return a[0] < b[0]); return l.map(func(q): return q[1])
