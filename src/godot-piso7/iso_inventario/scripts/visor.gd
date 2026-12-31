class_name InvVisor
extends SubViewport
## Un objeto en 3D sobre fondo transparente, dibujado chico para que se vea en píxeles enteros. Gira solo; si lo agarran, se lo da vuelta con la mano.

const VUELTA := 6.5 ## segundos que tarda en dar una vuelta
const INCLINA := -0.30 ## radianes: se lo mira un poco desde arriba
var pivote := Node3D.new()
var cam := Camera3D.new()
var que := ""
var _nodo: Node3D
var _t := 9.0 ## desde que apareció
var _quieto := 0.0 ## cuánto hace que lo soltaron
var _radio := 1.0
var _escala := 1.0
var _de_frente := 0.0
var _mano := Vector2.ZERO ## el envión que le dejaron

func _init() -> void:
	transparent_bg = true; own_world_3d = true; msaa_3d = Viewport.MSAA_DISABLED; positional_shadow_atlas_size = 0; render_target_update_mode = SubViewport.UPDATE_DISABLED
	var a := Environment.new(); a.background_mode = Environment.BG_CLEAR_COLOR; var g := Gradient.new(); g.offsets = [0.0, 0.32, 0.47, 0.53, 0.7, 1.0]; g.colors = [Color(1.0, 0.95, 0.86), Color(0.62, 0.66, 0.78), Color(0.20, 0.23, 0.34), Color(0.11, 0.10, 0.14), Color(0.16, 0.13, 0.13), Color(0.30, 0.22, 0.17)]
	var t := GradientTexture2D.new(); t.gradient = g; t.width = 64; t.height = 256; t.fill_from = Vector2(0, 0); t.fill_to = Vector2(0, 1); var pm := PanoramaSkyMaterial.new(); pm.panorama = t; var s := Sky.new(); s.sky_material = pm; s.radiance_size = Sky.RADIANCE_SIZE_128; a.sky = s
	a.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; a.ambient_light_color = Color("9aa4c8"); a.ambient_light_energy = 0.55; a.reflected_light_source = Environment.REFLECTION_SOURCE_SKY; a.tonemap_mode = Environment.TONE_MAPPER_LINEAR; cam.environment = a; cam.fov = 24.0; cam.near = 0.05; cam.far = 50.0; add_child(cam); add_child(pivote)
	for q: Array in [[Vector3(-42, -38, 0), Color("ffe6c0"), 1.35], [Vector3(-18, 140, 0), Color("7aa0ff"), 0.9], [Vector3(30, 60, 0), Color("ffb080"), 0.18]]: var l := DirectionalLight3D.new(); l.rotation_degrees = q[0]; l.light_color = q[1]; l.light_energy = q[2]; l.shadow_enabled = false; add_child(l)
const OTRO := {"pistola_vacia": "pistola", "pilas_radio": "pilas"} ## los que comparten el modelo
static func trae(n: String) -> Node3D: return load("res://iso_inventario/modelos/%s.glb" % OTRO.get(n, n)).instantiate()
static func caja_de(n: Node3D) -> AABB:
	var c := AABB(); var primera := true
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false): var b: AABB = m.transform * m.get_aabb(); c = b if primera else c.merge(b); primera = false
	return c
## frente: hacia dónde queda mirando quieto, en grados.
func pone(n: String, frente := 0.0, aparece := true) -> void:
	if n == que: if aparece: _t = 0.0; pivote.basis = _base(0.0)
	if n == que: return
	que = n; if _nodo: _nodo.queue_free(); _nodo = null
	if n == "": render_target_update_mode = SubViewport.UPDATE_DISABLED; return
	_nodo = trae(n); pivote.add_child(_nodo); var c := caja_de(_nodo); _nodo.position = -c.get_center(); _radio = c.size.length() / 2.0; _de_frente = deg_to_rad(frente); pivote.basis = _base(0.0); _t = 0.0 if aparece else 9.0; _quieto = 9.0; _mano = Vector2.ZERO; render_target_update_mode = SubViewport.UPDATE_ALWAYS; _encuadra(c)
func _encuadra(c: AABB) -> void: ## que entre dando la vuelta entera: lo que más ocupa a lo ancho girando, y a lo alto inclinado
	var ancho := Vector2(c.size.x, c.size.z).length(); var alto := c.size.y * cos(INCLINA) + ancho * sin(-INCLINA); var tg := tan(deg_to_rad(cam.fov / 2.0)); var por := float(size.x) / maxf(1.0, size.y); cam.position = Vector3(0, 0, maxf(alto / 2.0 / tg, ancho / 2.0 / (tg * por)) * 1.12 + ancho * 0.35); cam.near = cam.position.z * 0.05; cam.far = cam.position.z * 4.0
func mide(t: Vector2i) -> void: if size != t: size = t; if _nodo: _encuadra(caja_de(_nodo))
func _base(a: float) -> Basis: return Basis(Vector3.RIGHT, -INCLINA) * Basis(Vector3.UP, _de_frente + a)
## Lo dan vuelta con el dedo, el mouse o la palanca.
func arrastra(d: Vector2) -> void: pivote.basis = (Basis(Vector3.UP, d.x) * Basis(Vector3.RIGHT, d.y) * pivote.basis).orthonormalized(); _quieto = 0.0; _mano = d
func avanza(dt: float) -> void:
	if _nodo == null: return
	_t += dt; _quieto += dt; var k := clampf(_t / 0.7, 0.0, 1.0); var sale := 1.0 - pow(1.0 - k, 3.0); pivote.scale = Vector3.ONE; var b := pivote.basis.orthonormalized()
	if _quieto > 1.6: # vuelve a girar solo, y de a poco se endereza
		b = Basis(Vector3.UP, 0.0) * b; var eje := b.y.normalized(); b = b.rotated(eje, dt * TAU / VUELTA * (1.0 + 9.0 * (1.0 - k))); var recto := (Basis(Vector3.RIGHT, -INCLINA) * Vector3.UP).normalized(); var q := eje.cross(recto); if q.length() > 0.001 or eje.dot(recto) < 0.0: b = b.rotated(q.normalized() if q.length() > 0.001 else Vector3.RIGHT, minf(eje.angle_to(recto), dt * 1.6))
	elif _quieto > 0.03 and _mano.length() > 0.001: b = Basis(Vector3.UP, _mano.x) * Basis(Vector3.RIGHT, _mano.y) * b; _mano *= exp(-dt * 5.0)
	pivote.basis = b.orthonormalized().scaled(Vector3.ONE * lerpf(0.25, 1.0, sale))
