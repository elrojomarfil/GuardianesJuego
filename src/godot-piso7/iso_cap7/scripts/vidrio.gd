class_name Iso7Vidrio
extends CanvasLayer
## Adentro del auto de atrás: Espe dibuja un sol con el dedo en el vidrio empañado, y por el dibujo se ve pasar la calle. Nadie habla. Son 240 x 135 píxeles agrandados.

const TAM := Vector2i(240, 135)
const DURA := 12.5
const DIBUJA := Vector2(2.4, 9.6) ## desde y hasta cuándo dibuja
var j: Node
var t := -1.0
var _que := Callable()
var _vp: SubViewport
var _mat: ShaderMaterial
var _brazo: Node2D
var _negro: ColorRect
var _trazo: PackedVector2Array ## por dónde va el dedo, en orden; un punto de x negativa es levantarlo
func _ready() -> void:
	layer = 2; _vp = SubViewport.new(); _vp.size = TAM; _vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; add_child(_vp)
	var r := ColorRect.new(); r.size = TAM; _mat = ShaderMaterial.new(); _mat.shader = load("res://iso_cap7/shaders/vidrio.gdshader"); r.material = _mat; _vp.add_child(r); _mat.set_shader_parameter("trazo", load("res://iso_cap7/arte/sol-trazo.png"))
	var a := TextureRect.new(); a.texture = load("res://iso_cap7/arte/auto-adentro.png"); _vp.add_child(a); _brazo = Node2D.new(); _vp.add_child(_brazo); _brazo.draw.connect(_dibuja); var e := TextureRect.new(); e.texture = load("res://iso_cap7/arte/espe-de-atras.png"); _vp.add_child(e)
	_negro = ColorRect.new(); _negro.color = Color.BLACK; _negro.set_anchors_preset(Control.PRESET_FULL_RECT); _negro.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(_negro)
	var m := TextureRect.new(); m.texture = _vp.get_texture(); m.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; m.set_anchors_preset(Control.PRESET_FULL_RECT); m.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; m.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; m.mouse_filter = Control.MOUSE_FILTER_IGNORE; _negro.add_child(m)
	for q in JSON.parse_string(FileAccess.get_file_as_string("res://iso_cap7/datos/sol-trazo.json")): _trazo.append(Vector2(q[0], q[1]))
	visible = false
func abre(luego: Callable) -> void: t = 0.0; _que = luego; visible = true; _vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
func cierra() -> void: if t >= 0.0: t = -1.0; visible = false; _vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
func _va() -> float: return clampf((t - DIBUJA.x) / (DIBUJA.y - DIBUJA.x), 0.0, 1.0)
func _process(dt: float) -> void:
	if t < 0.0 or j.pausado: return
	t += minf(dt, 0.05); _mat.set_shader_parameter("va", _va()); _mat.set_shader_parameter("reloj", t); _brazo.queue_redraw()
	_negro.modulate.a = clampf(minf(t / 0.9, (DURA - t) / 0.9), 0.0, 1.0); if t > DURA: var q := _que; cierra(); q.call()
## El brazo sale del hombro y la punta del dedo va por el trazo.
func _dibuja() -> void:
	var a := _va(); var h := Vector2(88, 118); var baja := Vector2(112, 128); var p := baja
	if a > 0.0 and a < 1.0: var i := mini(int(a * _trazo.size()), _trazo.size() - 1); p = _trazo[i]
	var va := smoothstep(0.0, 1.0, (t - DIBUJA.x + 0.9) / 0.9) * smoothstep(0.0, 1.0, (DIBUJA.y + 0.9 - t) / 0.9); p = baja.lerp(_trazo[0] if a <= 0.0 else _trazo[-1] if a >= 1.0 else p, va); p = p.round()
	var codo := (h + p) / 2.0 + Vector2(6, 9); var piel := Color("8a6250"); var luz := Color("b98a70"); for q in [[h, codo, 9.0], [codo, p + Vector2(-3, 6), 7.0]]: _grueso(q[0], q[1], q[2], piel); _grueso(q[0] + Vector2(1, -2), q[1] + Vector2(1, -2), q[2] - 4.0, luz)
	_brazo.draw_rect(Rect2(p + Vector2(-7, 3), Vector2(8, 7)), piel); _brazo.draw_rect(Rect2(p + Vector2(-5, 3), Vector2(5, 3)), luz); _brazo.draw_rect(Rect2(p + Vector2(-1, 0), Vector2(3, 6)), luz); _brazo.draw_rect(Rect2(p + Vector2(-1, 0), Vector2(2, 1)), Color("d8ac90"))
func _grueso(a: Vector2, b: Vector2, w: float, c: Color) -> void: var n := int(a.distance_to(b)); for i in n + 1: _brazo.draw_rect(Rect2((a.lerp(b, float(i) / maxi(1, n)) - Vector2(w, w) / 2).round(), Vector2(w, w)), c)
