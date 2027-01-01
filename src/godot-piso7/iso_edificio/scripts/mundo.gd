class_name IsoEMundo
extends Node3D
## Los pisos del edificio (cada uno se trae la primera vez que se entra, y queda): el modelo, las paredes que se bajan, las puertas, por dónde se camina, y lo que necesitan los shaders para saber qué ve Josefa.

const TAM := Vector2(21, 10)
var datos: Dictionary
var materiales: Array[ShaderMaterial] = [] ## todos los que usan luz.gdshaderinc
var mat_piso: ShaderMaterial
var mat_alcance: ShaderMaterial
var piezas := {} ## nombre: MeshInstance3D
var muros := [] ## {id, rect, eje, l, a, b, de, alto}
var puertas := {} ## nombre: {nodo, bisagra, gira (0 a 1), abierta, ...}
var cuartos := {}
var _planta: Image
var _astar := AStarGrid2D.new()
var reloj := 0.0
var _sv_alcance: SubViewport
var _sv_memoria: SubViewport
var mat_memoria: ShaderMaterial
var prendidas := true

var ahora := "" ## piso7, piso6 o escalera
var _pisos := {}
var _capas_: Texture2DArray
const DE_CADA := ["nodo", "datos", "piezas", "muros", "puertas", "cuartos", "_planta", "_astar", "_tex", "_sv_memoria", "_ven"]
var nodo: Node3D
var _tex: Texture2D

func arma(cual := "piso7") -> void:
	_capas_ = _capas(); mat_piso = material("piso"); mat_piso.set_shader_parameter("capas", _capas_); mat_memoria = ShaderMaterial.new(); mat_memoria.shader = load("res://iso_edificio/shaders/memoria.gdshader"); materiales.append(mat_memoria)
	_sv_alcance = _tira(Vector2i(1024, 4), "alcance", SubViewport.CLEAR_MODE_ALWAYS); mat_alcance = _sv_alcance.get_child(0).material; pone(cual)
## Pasa a otro piso. Lo que dejó abierto o ya vio del anterior queda como estaba.
func pone(cual: String) -> void:
	if cual == ahora: return
	if ahora: for q in DE_CADA: _pisos[ahora][q] = get(q)
	if ahora: nodo.visible = false; _sv_memoria.render_target_update_mode = SubViewport.UPDATE_DISABLED
	ahora = cual; _rutas = {}; ahi = ""
	if _pisos.has(cual): for q in DE_CADA: set(q, _pisos[cual][q])
	else: _pisos[cual] = {}; _trae(cual)
	agua = cuartos["pasillo5"] if cual == "piso5" else Rect2(); mat_piso.set_shader_parameter("agua", Vector4(agua.position.x, agua.position.y, agua.end.x, agua.end.y))
	nodo.visible = true; _sv_memoria.render_target_update_mode = SubViewport.UPDATE_ALWAYS; mat_alcance.set_shader_parameter("planta", _tex); reparte(); pon("cada", IsoEBajada.PISO if cual == "bajada" else 0.0); pon("niebla", 0.38 if cual in ["escalera", "bajada"] else 1.0); luces(prendidas and cual == "piso7")
func _trae(cual: String) -> void:
	piezas = {}; muros = []; puertas = {}; cuartos = {}; _astar = AStarGrid2D.new(); nodo = Node3D.new(); add_child(nodo)
	datos = JSON.parse_string(FileAccess.get_file_as_string("res://iso_edificio/datos/%s.json" % cual)); _tex = load("res://iso_edificio/arte/planta%s.png" % cual.trim_prefix("piso")); _planta = _tex.get_image(); if _planta.is_compressed(): _planta.decompress()
	for n in datos.cuartos: var c: Array = datos.cuartos[n]; cuartos[n] = Rect2(c[0], c[1], c[2] - c[0], c[3] - c[1])
	var g: Node3D = load("res://iso_edificio/modelos/%s.glb" % cual).instantiate(); nodo.add_child(g)
	for m: MeshInstance3D in g.find_children("*", "MeshInstance3D"): var n := String(m.name); m.material_override = mat_piso; m.layers = 3; m.extra_cull_margin = 3.0; m.set_instance_shader_parameter("corta", 9.0); m.set_instance_shader_parameter("pared", 1.0 if n.begins_with("m") else 0.0); m.set_instance_shader_parameter("moja", 1.0 if n == "baba" else 0.0); piezas[n] = m
	for q in datos.muros: var h: bool = q.eje == "h"; muros.append({"id": q.id, "eje": q.eje, "l": q.l, "a": q.a, "b": q.b, "de": q.de, "alto": 0.3, "piezas": piezas.keys().filter(func(n): return n == q.id or n.begins_with(q.id + "_")).map(func(n): return piezas[n]), "rect": Rect2(q.a, q.l, q.b - q.a, 0) if h else Rect2(q.l, q.a, 0, q.b - q.a)})
	for p in datos.puertas:
		var h: bool = p.eje == "h"; var s: float = p.b if p.fin else p.a; var o: float = p.a if p.fin else p.b; var bis := Vector2(s, p.l) if h else Vector2(p.l, s); var pun := Vector2(o, p.l) if h else Vector2(p.l, o); var hacia := Vector2(0, p.abre) if h else Vector2(p.abre, 0)
		var n: MeshInstance3D = piezas["p_" + p.id]; n.position = Vector3(bis.x, 0, bis.y); puertas[p.id] = {"nodo": n, "bis": bis, "cierra": (pun - bis).normalized(), "largo": pun.distance_to(bis), "hacia": hacia, "va": 0.0, "abierta": false, "medio": (bis + pun) / 2.0, "muro": muros.filter(func(m): return m.id == p.muro)[0]}
	_sv_memoria = _tira(Vector2i(252, 120), "", SubViewport.CLEAR_MODE_ONCE)
	_astar.region = Rect2i(0, 0, 84, 40); _astar.cell_size = Vector2(0.25, 0.25); _astar.offset = Vector2(0.125, 0.125); _astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES; _astar.update()
	for x in 84: for y in 40: var d := lejos(Vector2(x + 0.5, y + 0.5) * 0.25); _astar.set_point_solid(Vector2i(x, y), d < 0.2); _astar.set_point_weight_scale(Vector2i(x, y), 1.0 if d > 0.4 else 2.5)
	_ven = datos.ventanas.filter(func(q): return not q.cuarto in ["cocina", "cocina6", "cocina5"]) # entran cuatro
## Un material que sabe de la luz: queda anotado para que todos reciban lo mismo.
func material(sh: String) -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = load("res://iso_edificio/shaders/%s.gdshader" % sh); materiales.append(m); return m
func piso(_x: float, _z: float) -> float: return 0.0
## Si ahí da la luna que entra por alguna ventana, de 0 a 1.
func luna(p: Vector2) -> float:
	for q in _ven:
		var r: Rect2 = cuartos[q.cuarto]; if not r.has_point(p): continue
		var h: bool = q.eje == "h"; var u := p.x if h else p.y; var l := p.y - r.position.y if h else p.x - r.position.x; if u > q.a - 0.2 and u < q.b + 0.2 and l < 4.5: return _luna
	return 0.0
## El agua del caño roto.
var agua := Rect2()
func moja(p: Vector2) -> bool: return agua.has_point(p)
func pon(k: String, v: Variant) -> void: for m in materiales: m.set_shader_parameter(k, v)
## Las imágenes que comparten los materiales: al crearlos todos y en cada cambio de piso.
func reparte() -> void:
	pon("planta", _tex); pon("alcance", _sv_alcance.get_texture()); for m in materiales: if m != mat_memoria: m.set_shader_parameter("memoria", _sv_memoria.get_texture())
	var c := _ven.map(func(q): var r: Rect2 = cuartos[q.cuarto]; return Vector4(r.position.x, r.position.y, r.end.x, r.end.y)); while c.size() < 4: c.append(Vector4.ZERO)
	pon("vent_c", PackedVector4Array(c)); ventanas(_luna); if motas: motas.reparte(_ven, cuartos)
var _ven := []
var motas: IsoEMotas
var _luna := 1.0
func ventanas(k: float) -> void:
	_luna = k; var v := _ven.map(func(q): return Vector4(0.0 if q.eje == "h" else 1.0, q.a, q.b, k)); while v.size() < 4: v.append(Vector4.ZERO)
	pon("vent", PackedVector4Array(v))
func _capas() -> Texture2DArray:
	var i: Image = load("res://iso_edificio/arte/capas.png").get_image(); if i.is_compressed(): i.decompress()
	i.convert(Image.FORMAT_RGBA8); var l: Array[Image] = []; for k in i.get_height() / 128: l.append(i.get_region(Rect2i(0, k * 128, 128, 128)))
	var t := Texture2DArray.new(); t.create_from_images(l); return t
func _tira(t: Vector2i, sh: String, limpia: int) -> SubViewport:
	var v := SubViewport.new(); v.size = t; v.disable_3d = true; v.transparent_bg = false; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; v.render_target_clear_mode = limpia; var r := ColorRect.new(); r.size = t; var m := mat_memoria; if sh: m = ShaderMaterial.new(); m.shader = load("res://iso_edificio/shaders/%s.gdshader" % sh)
	r.material = m; v.add_child(r); add_child(v); return v
func olvida() -> void: ## empieza otra partida
	_sv_memoria.render_target_clear_mode = SubViewport.CLEAR_MODE_ONCE; for n in _pisos: if n != ahora: _pisos[n]._sv_memoria.render_target_clear_mode = SubViewport.CLEAR_MODE_ONCE

# ---------- por dónde se camina ----------
func _px(p: Vector2, canal: int) -> float:
	var q := (p / TAM * Vector2(420, 200) - Vector2(0.5, 0.5)).clamp(Vector2.ZERO, Vector2(418.99, 198.99)); var x := int(q.x); var y := int(q.y); var f := q - Vector2(x, y)
	return lerpf(lerpf(_planta.get_pixel(x, y)[canal], _planta.get_pixel(x + 1, y)[canal], f.x), lerpf(_planta.get_pixel(x, y + 1)[canal], _planta.get_pixel(x + 1, y + 1)[canal], f.x), f.y)
func _seg(p: Vector2, a: Vector2, b: Vector2) -> float: return p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b))
## Distancia a lo más cercano: paredes, muebles y puertas cerradas.
func lejos(p: Vector2) -> float: return _px(p, 2)
func _cerrada(p: Vector2) -> Dictionary: ## la puerta cerrada que esté encima
	for d in puertas.values(): if d.va < 0.6 and _seg(p, d.bis, d.bis + d.cierra * d.largo) < 0.45: return d
	return {}
## Lo que se vino abajo y ahora corta el paso: [desde, hasta, radio].
var estorbos: Array = []
func saca(p: Vector2, r: float) -> Vector2:
	for e in estorbos: var q := Geometry2D.get_closest_point_to_segment(p, e[0], e[1]); var l := p.distance_to(q); if l < e[2] + r and l > 0.001: p = q + (p - q) / l * (e[2] + r)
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
	var l := a.distance_to(b); var n := maxi(1, int(l / 0.15)); for i in range(1, n + 1): var p := a.lerp(b, float(i) / n); if lejos(p) < r or _cerrada(p): return false
	return true
var _rutas := {}
func camino(p: Vector2, q: Vector2, quien: Object = null) -> Vector2:
	if despejado(p, q, 0.24): return q
	var id := quien.get_instance_id() if quien else 0; var r: Dictionary = _rutas.get(id, {})
	if r.is_empty() or r.a.distance_to(q) > 0.6 or reloj - r.t > 1.0: r = {"a": q, "t": reloj, "l": _astar.get_point_path(_libre(p), _libre(q), true)}; _rutas[id] = r
	var l: PackedVector2Array = r.l; if l.is_empty(): return q
	var k := 0; var m := 1e9
	for i in l.size(): var d := l[i].distance_squared_to(p); if d < m: m = d; k = i
	var s := mini(k + 1, l.size() - 1); for i in range(mini(k + 8, l.size() - 1), k, -1): if despejado(p, l[i], 0.22): s = i; break
	return l[s] if s < l.size() - 1 else q
## Si se puede ir de un lado al otro sin cruzar una puerta cerrada.
func sin_puerta(p: Vector2, q: Vector2) -> bool:
	var l := _astar.get_point_path(_libre(p), _libre(q)); if l.is_empty(): return false
	for x in l: if _cerrada(x) and _seg(x, _cerrada(x).bis, _cerrada(x).bis + _cerrada(x).cierra * _cerrada(x).largo) < 0.2: return false
	return true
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
	reloj += dt; if agua.has_area(): mat_piso.set_shader_parameter("reloj", reloj)
	var h := PackedVector4Array()
	for q in puertas.values():
		q.va = move_toward(q.va, 1.0 if q.abierta else 0.0, dt / 0.45); var d := _hoja(q); q.nodo.rotation.y = atan2(-d.y, d.x) + (sin(reloj * 60.0) * 0.012 * q.get("tiembla", 0.0)); q["tiembla"] = move_toward(q.get("tiembla", 0.0), 0.0, dt * 5.0); h.append(Vector4(q.bis.x, q.bis.y, q.bis.x + d.x * q.largo, q.bis.y + d.y * q.largo))
	while h.size() < 8: h.append(Vector4(-9, -9, -9, -8))
	mat_alcance.set_shader_parameter("hojas", h); mat_alcance.set_shader_parameter("ojo", ojo); pon("ojo", ojo); _baja(dt, ojo);
## Quedan altas las paredes del fondo de donde está Josefa (y de lo que se une sin puerta); las otras se bajan para que no tapen.
const JUNTOS := {"hall": ["hall", "living"], "cocina": ["cocina", "living"], "living": ["living"], "cocina7a": ["cocina7a", "living7a"], "hall6": ["hall6", "living6"], "cocina6": ["cocina6", "living6"], "living6": ["living6"], "cocina6a": ["cocina6a", "living6a"], "hall5": ["hall5", "living5"], "cocina5": ["cocina5", "living5"], "living5": ["living5"], "cocina5a": ["cocina5a", "living5a"], "hall0": ["hall0", "cabina"]}
var ahi := ""
func _baja(dt: float, ojo: Vector2) -> void:
	var c := cuarto(ojo); if c: ahi = c
	var ven: Array = JUNTOS.get(ahi, [ahi]); var ya := ahi == ""
	for m in muros:
		var sube: bool = m.de[1] == ahi or m.de[1] in ven and m.de[0] != ahi # la de atrás (norte u oeste) de ese cuarto
		if m.de[0] == ahi: sube = false
		m.alto = move_toward(m.alto, 2.5 if sube else IsoEAjustes.BAJA, dt * 7.0) if not ya else IsoEAjustes.BAJA; for n: MeshInstance3D in m.piezas: n.set_instance_shader_parameter("corta", m.alto + 0.001)
	for q in puertas.values(): q.nodo.set_instance_shader_parameter("corta", maxf(q.muro.alto, IsoEAjustes.BAJA))
func baja_ya(ojo: Vector2) -> void: _baja(10.0, ojo)
## Antes y después del apagón.
func luces(si: bool) -> void:
	prendidas = si; si = si and ahora == "piso7"
	for n in piezas:
		if n.ends_with("_ciudad") or n.ends_with("_luces") or n in ["tele_luz", "velador_luz"]: piezas[n].visible = si
		elif n.ends_with("_noche") or n.ends_with("_apagadas"): piezas[n].visible = not si
