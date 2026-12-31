class_name IsoNMundo
extends Iso5Mundo
## La cordillera nevada: el terreno (herramientas/cordillera.py), lo que hay arriba, la luz según la hora y las huellas, que quedan marcadas en la nieve.

const D := "res://iso_nave/"
const HS := 512 ## cuadraditos de huella por lado, uno cada 12,5 cm, sobre HL metros
const TROZO := 32.0
## La luz a cada hora: 0, atardecer; 1, ya se fue el sol; 2, noche. sol: hacia dónde queda.
const HORAS := [
	{"a": Vector3(-0.90, 0.27, -0.30), "sol": Color("ffa75e"), "f": 2.3, "s": Color("6f86c8"), "sf": 0.78, "aire": Color("ffb98a"), "bruma": 0.13, "fondo": Color("8d86a8"), "luz": 1.0, "r": Color(0.50, 0.42, 0.46)},
	{"a": Vector3(-0.93, 0.12, -0.32), "sol": Color("ff6a52"), "f": 0.35, "s": Color("6670b4"), "sf": 0.62, "aire": Color("8a70a4"), "bruma": 0.17, "fondo": Color("4d4a78"), "luz": 0.35, "r": Color(0.30, 0.27, 0.36)},
	{"a": Vector3(-0.74, 0.50, -0.42), "sol": Color("a4b6e4"), "f": 0.44, "s": Color("2c3a78"), "sf": 0.30, "aire": Color("1b2748"), "bruma": 0.20, "fondo": Color("0c1224"), "luz": 0.0, "r": Color(0.13, 0.15, 0.24)}]
var _h: PackedFloat32Array
var nx := 0
var nz := 0
var largo := 900.0
var _eje: Array
var _marcas: Image
var _marcas_t: ImageTexture
var _marcas_ya := false
var _cuadro := 0
var mats: Array[ShaderMaterial] = []
var mat_nieve: ShaderMaterial
var mat_cosa: ShaderMaterial
var mat_auto: ShaderMaterial ## el mismo, para la camioneta y el dron: nunca se recortan
var nube: ImageTexture
var momento := 0.0
var _trozos := {}
var _grupos: Array = []
var fuera := false ## la quebrada: a pie. Si no, la ruta

func arma(b: Basis) -> void:
	der = b.x; arr = b.y; mira = -b.z
	mapa = JSON.parse_string(FileAccess.get_file_as_string(D + "datos/mapa.json")); nx = int(mapa.nx); nz = int(mapa.nz); _h = _bytes("alturas", nx * nz * 4).to_float32_array(); _eje = mapa.eje; ancho = 160.0; fondo = 330.0
	var r := FastNoiseLite.new(); r.seed = 7; r.frequency = 0.03; r.fractal_octaves = 4; nube = ImageTexture.create_from_image(r.get_seamless_image(256, 256))
	_marcas = Image.create(HS, HS, false, Image.FORMAT_R8); _marcas_t = ImageTexture.create_from_image(_marcas); _borra = Vector2i(99999, 0)
	mat_nieve = material("nieve"); mat_cosa = material("cosa"); mat_auto = material("cosa"); mat_auto.set_shader_parameter("jugador", Vector3(0, -900, 0)); recortan = [mat_cosa]
	mat_nieve.set_shader_parameter("alturas", ImageTexture.create_from_image(Image.create_from_data(nx, nz, false, Image.FORMAT_RF, _h.to_byte_array()))); mat_nieve.set_shader_parameter("datos", ImageTexture.create_from_image(Image.create_from_data(nx, nz, false, Image.FORMAT_RGBA8, _bytes("suelo", nx * nz * 4)))); mat_nieve.set_shader_parameter("marcas", _marcas_t)
	_terreno(); _choques(); _caminos(); _cosas(); _luz(); hora(0.0)
func _bytes(n: String, largo_: int) -> PackedByteArray: return FileAccess.get_file_as_bytes(D + "datos/%s.bin" % n).decompress(largo_, FileAccess.COMPRESSION_DEFLATE)
func material(cual: String) -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = load(D + "shaders/%s.gdshader" % cual); m.set_shader_parameter("nube", nube); mats.append(m); return m
## Con píxeles: la luz en escalones, tramada. Sin píxeles, lisa.
func pixeles(si: bool) -> void: for m in mats + [Iso5Cuerpo._mat]: if m: m.set_shader_parameter("escalones", 1.0 if si else 0.0)

# ---------- el terreno ----------
func alto(x: float, z: float) -> float:
	var a := clampf(x * 2.0, 0.0, nx - 1.001); var b := clampf(z * 2.0, 0.0, nz - 1.001); var i := int(a); var k := int(b); a -= i; b -= k; var n := k * nx + i
	return lerpf(lerpf(_h[n], _h[n + 1], a), lerpf(_h[n + nx], _h[n + nx + 1], a), b)
func eje(z: float) -> float: var k := clampf(z / 2.0, 0.0, _eje.size() - 1.001); return lerpf(_eje[int(k)][0], _eje[int(k) + 1][0], k - int(k))
func medio(z: float) -> float: return _eje[clampi(int(z / 2.0), 0, _eje.size() - 1)][1]
func rumbo(z: float) -> Vector2: return Vector2(eje(z - 1.0) - eje(z + 1.0), -2.0).normalized() ## para dónde sigue el camino
func lado(p: Vector2) -> float: var r := rumbo(p.y); return (p.x - eje(p.y)) * -r.y ## cuánto se corrió: a la derecha, positivo
func en(z: float, d := 0.0) -> Vector2: var r := rumbo(z); return Vector2(eje(z), z) + Vector2(-r.y, r.x) * d
## Qué tan honda está la nieve: 0 en la ruta, 1 en lo que nadie pisó.
func honda(p: Vector2) -> float:
	if p.y > 296.0: return smoothstep(3.0, 5.0, absf(lado(p)))
	return 0.42 + 0.58 * smoothstep(1.5, 5.0, absf(lado(p) + sin(p.y * 0.09) * 1.5))
func piso(x: float, z: float) -> float: return alto(x, z) - 0.17 * honda(Vector2(x, z))
func saca(p: Vector2, r: float, _salta := 0.0) -> Vector2:
	p = super.saca(p, r); var m := medio(p.y) - 0.4; var d := lado(p); if absf(d) > m: p += Vector2(-rumbo(p.y).y, rumbo(p.y).x) * (signf(d) * m - d)
	p.y = clampf(p.y, 22.0, 893.0); return p
func camino(p: Vector2, q: Vector2, quien: Object = null) -> Vector2: return q if p.y > 320.0 or q.y > 320.0 else super.camino(p, q, quien)
func adentro(_x: float, _z: float) -> int: return 0
func techo() -> String: return ""
func pasto_alto(_p: Vector2) -> float: return 0.0
func _terreno() -> void:
	var g := PlaneMesh.new(); g.size = Vector2(TROZO, TROZO); g.subdivide_width = int(TROZO * 2) - 1; g.subdivide_depth = int(TROZO * 2) - 1
	for k in ceili(largo / TROZO): for i in int(ancho / TROZO):
		var m := MeshInstance3D.new(); m.mesh = g; m.material_override = mat_nieve; var c := Vector2(i + 0.5, k + 0.5) * TROZO; var a := 1e9; var b := -1e9
		for u in 5: for v in 5: var y := alto(c.x + (u - 2) * 8.0, c.y + (v - 2) * 8.0); a = minf(a, y); b = maxf(b, y)
		m.position = Vector3(c.x, 0, c.y); m.custom_aabb = AABB(Vector3(-TROZO / 2, a - 6, -TROZO / 2), Vector3(TROZO, b - a + 12, TROZO)); m.layers = 1; add_child(m); _trozos[Vector2i(i, k)] = m

# ---------- lo que hay ----------
func _cosas() -> void:
	var n: Node3D = load(D + "modelos/cosas.glb").instantiate(); var malla := {}; for m: MeshInstance3D in n.find_children("*", "MeshInstance3D"): malla[String(m.name)] = m.mesh
	n.free(); var gr := {}
	for q in mapa.cosas: var k := [q[0], int(q[3] / 50.0)]; if not gr.has(k): gr[k] = []
	for q in mapa.cosas: gr[[q[0], int(q[3] / 50.0)]].append(Transform3D(Basis(Vector3.UP, q[4]).scaled(Vector3.ONE * q[5]), Vector3(q[1], q[2], q[3])))
	for k in gr:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = malla[k[0]]; mm.instance_count = gr[k].size(); for i in gr[k].size(): mm.set_instance_transform(i, gr[k][i])
		var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.material_override = mat_cosa; o.set_instance_shader_parameter("nieve", {"pino": 0.75, "alamo": 0.25, "bloqu": 0.6, "estac": 0.2, "refug": 1.25, "roca0": 1.0, "roca1": 1.0, "roca2": 1.0}.get(k[0].left(5), {"pino": 0.75}.get(k[0].left(4), 0.85))); add_child(o); _grupos.append([o, k[1] * 50.0])
	var t: Node3D = load(D + "modelos/tendido.glb").instantiate(); add_child(t); for m: MeshInstance3D in t.find_children("*", "MeshInstance3D"): m.material_override = mat_cosa; m.set_instance_shader_parameter("nieve", 0.15); _grupos.append([m, int(String(m.name).trim_prefix("tramo")) * 60.0])
	for q in mapa.autos: var a: Node3D = load("res://iso_cap5/modelos/auto-%s.glb" % q[0]).instantiate(); add_child(a); a.position = Vector3(q[1], q[2] - 0.12, q[3]); a.rotation = Vector3(0.05, q[4], 0.04); for m: MeshInstance3D in a.find_children("*", "MeshInstance3D"): m.material_override = mat_cosa; m.set_instance_shader_parameter("nieve", 1.0); _grupos.append([a, q[3] - 25.0])
	for q in mapa.cosas: if q[0] == "cartel": var l := Label3D.new(); l.text = "PORTILLO\nARGENTINO" if q[3] > 600.0 else "CAMINO\nCORTADO"; l.font = load("res://fuentes/anton.woff2"); l.font_size = 40; l.pixel_size = 0.0088; l.modulate = Color("e8f0e8"); l.outline_size = 0; l.line_spacing = -8; l.shaded = true; l.position = Vector3(q[1], q[2] + 2.06, q[3]) + Vector3(0, 0, 0.105); add_child(l); _grupos.append([l, q[3] - 25.0])

# ---------- las huellas ----------
## Hunde la nieve en un redondel. hondo: de 0 a 1.
func pisa_nieve(p: Vector2, r: float, hondo: float) -> void:
	var c := p / HL * HS; var n := r / HL * HS; var k := Color(hondo, 0, 0)
	for y in range(floori(c.y - n), ceili(c.y + n) + 1): for x in range(floori(c.x - n), ceili(c.x + n) + 1):
		if Vector2(x + 0.5, y + 0.5).distance_to(c) <= maxf(n, 0.7): var a := posmod(x, HS); var b := posmod(y, HS); if _marcas.get_pixel(a, b).r < hondo: _marcas.set_pixel(a, b, k); _marcas_ya = true
func borra_huellas() -> void: _marcas.fill(Color.BLACK); _marcas_ya = true; _borra = Vector2i(99999, 0)
## La tormenta va tapando las huellas: un cuarto de la ventana por vez, así no se nota el trabajo.
var _cuarto := 0
func tapa_huellas(k: float) -> void:
	_cuarto = (_cuarto + 1) % 4; var m := HS / 2; var r := Rect2i(_cuarto % 2 * m, _cuarto / 2 * m, m, m); var q := _marcas.get_region(r); q.adjust_bcs(k, 1.0, 1.0); _marcas.blit_rect(q, Rect2i(0, 0, m, m), r.position); _marcas_ya = true
func _corre_ventana(p: Vector2) -> void:
	var c := Vector2i((p / HL * HS).floor()); var m := HS / 2
	if absi(c.x - _borra.x) > m or absi(c.y - _borra.y) > m: _marcas.fill(Color.BLACK); _borra = c; _marcas_ya = true; return
	while _borra.x != c.x: var d := signi(c.x - _borra.x); _borra.x += d; _marcas.fill_rect(Rect2i(posmod(_borra.x + d * (m - 1), HS), 0, 1, HS), Color.BLACK); _marcas_ya = true
	while _borra.y != c.y: var d := signi(c.y - _borra.y); _borra.y += d; _marcas.fill_rect(Rect2i(0, posmod(_borra.y + d * (m - 1), HS), HS, 1), Color.BLACK); _marcas_ya = true
func avanza(dt: float, p: Vector2) -> void:
	reloj += dt; _corre_ventana(p); _cuadro += 1; mat_nieve.set_shader_parameter("centro", p)
	if _marcas_ya and _cuadro % 2 == 0: _marcas_ya = false; _marcas_t.update(_marcas)
	if _cuadro % 12 == 0: for q in _grupos: q[0].visible = q[1] < p.y + 75.0 and q[1] + 60.0 > p.y - 85.0
func todo_a_la_vista() -> void: for q in _grupos: q[0].visible = true

# ---------- la luz ----------
func _luz() -> void:
	sol = DirectionalLight3D.new(); sol.shadow_enabled = true; sol.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; sol.directional_shadow_max_distance = 95.0; sol.shadow_bias = 0.10; sol.shadow_normal_bias = 2.0; sol.shadow_blur = 2.6; RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM); RenderingServer.positional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_LOW); add_child(sol)
func hora(k: float) -> void:
	momento = k; var i := clampi(int(k), 0, 1); var t := clampf(k - i, 0.0, 1.0); var A: Dictionary = HORAS[i]; var B: Dictionary = HORAS[i + 1]
	var a: Vector3 = A.a.slerp(B.a, t) if i == 0 else (A.a if t < 0.4 else B.a); var f := lerpf(A.f, B.f, t); if i == 1: f = lerpf(A.f, 0.0, t / 0.4) if t < 0.4 else lerpf(0.0, B.f, (t - 0.4) / 0.6)
	sol.look_at_from_position(Vector3.ZERO, -a.normalized()); sol.light_color = (A.sol as Color).lerp(B.sol, t if i == 0 else float(t >= 0.4)); sol.light_energy = f
	ambiente.ambient_light_color = (A.s as Color).lerp(B.s, t); ambiente.ambient_light_energy = lerpf(A.sf, B.sf, t); ambiente.background_color = (A.fondo as Color).lerp(B.fondo, t)
	for q in [["color_bruma", (A.aire as Color).lerp(B.aire, t)], ["bruma", lerpf(A.bruma, B.bruma, t)], ["tarde", lerpf(A.luz, B.luz, t)]]: final.set_shader_parameter(q[0], q[1])
	var re := (A.r as Color).lerp(B.r, t); for m in [mat_cosa, mat_auto, Iso5Cuerpo._mat]: m.set_shader_parameter("relleno", Vector3(re.r, re.g, re.b))
	mat_cosa.set_shader_parameter("noche", smoothstep(0.7, 1.6, k)); mat_auto.set_shader_parameter("noche", smoothstep(0.7, 1.6, k)); mat_nieve.set_shader_parameter("noche", smoothstep(0.7, 1.6, k))
func faros(_a: Callable) -> void: pass
