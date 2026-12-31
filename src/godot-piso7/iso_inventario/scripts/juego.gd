extends Node
## La muestra del inventario: un menú para entrar a los Caps. 1 a 4 con la mochila puesta. En el juego publicado no hay nada de esto todavía.

const PUNTOS := [["JOSEFA", "DESDE EL PRINCIPIO", "josefa", {"capitulo": 3, "sigue": {"desde": 0}}], ["JOSEFA", "CON LA LINTERNA", "josefa", {"capitulo": 3, "sigue": {"desde": 1}}], ["JOSEFA", "LA BANDOLERA LLENA (PISO 5)", "josefa", {"capitulo": 4, "sigue": {"desde": 7}}], ["TOMERO", "SU CASA", "tomero", {"capitulo": 1}], ["TOMERO", "EL VIAJE", "tomero", {"capitulo": 2, "con_mapa": true, "cartuchos": 14}]]
var juego: Node
var elegido := 0
var _t := 0.0
var _hoja := Control.new()
var _capa := CanvasLayer.new()
var _letra: Font
var _visor := InvVisor.new()
var _foto := TextureRect.new()
const GIRAN := ["linterna", "caballito", "revolver", "manojo", "botiquin", "escopeta", "mochila"]

func _ready() -> void:
	_letra = load("res://iso_inventario/arte/letra.fnt"); add_child(_capa); _capa.layer = 30; _hoja.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); _hoja.mouse_filter = Control.MOUSE_FILTER_IGNORE; _capa.add_child(_hoja); _hoja.draw.connect(_dibuja); add_child(_visor); _foto.texture = _visor.get_texture(); _foto.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; _foto.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; _foto.mouse_filter = Control.MOUSE_FILTER_IGNORE; var s := ShaderMaterial.new(); s.shader = load("res://iso_inventario/shaders/objeto.gdshader"); _foto.material = s; _hoja.add_child(_foto); _visor.pone(GIRAN[0])
	get_tree().root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED; Input.emulate_touch_from_mouse = false; Input.emulate_mouse_from_touch = false
func entra(i: int) -> void:
	elegido = i; _hoja.visible = false; _visor.pone(""); juego = load("res://iso_inventario/scripts/%s.gd" % PUNTOS[i][2]).new(); juego.adentro = true; juego.trae = PUNTOS[i][3].duplicate(true); juego.trae.musica = true; juego.termino.connect(func(_l): vuelve.call_deferred()); add_child(juego)
func vuelve() -> void: if juego: juego.queue_free(); juego = null; AudioServer.set_bus_mute(0, false); _hoja.visible = true; _visor.pone(GIRAN[0])
func _e() -> float: var s := _hoja.size; return maxf(1.0, floorf(minf(s.y / 236.0, s.x / 400.0)))
func _caja(i: int) -> Rect2: var e := _e(); var s := _hoja.size; return Rect2(s.x * 0.5 - 6 * e, s.y * 0.5 + (-52 + i * 27) * e, 190 * e, 23 * e).abs()
func _input(v: InputEvent) -> void:
	if juego: return
	var p := Vector2(-1, -1)
	if v is InputEventScreenTouch and v.pressed: p = v.position
	elif v is InputEventMouseButton and v.pressed and v.button_index == MOUSE_BUTTON_LEFT: p = v.position
	elif v is InputEventMouseMotion: for i in PUNTOS.size(): if _caja(i).has_point(v.position): elegido = i
	var k: int = v.physical_keycode if v is InputEventKey and v.pressed and not v.echo else {JOY_BUTTON_DPAD_UP: KEY_UP, JOY_BUTTON_DPAD_DOWN: KEY_DOWN, JOY_BUTTON_A: KEY_ENTER}.get(v.button_index, 0) if v is InputEventJoypadButton and v.pressed else 0
	if k in [KEY_UP, KEY_W]: elegido = posmod(elegido - 1, PUNTOS.size())
	elif k in [KEY_DOWN, KEY_S]: elegido = posmod(elegido + 1, PUNTOS.size())
	elif k in [KEY_ENTER, KEY_E, KEY_SPACE]: _va(elegido); return
	if p.x >= 0.0: for i in PUNTOS.size(): if _caja(i).has_point(p): _va(i); return
func _va(i: int) -> void: get_viewport().set_input_as_handled(); entra.call_deferred(i)
func _process(dt: float) -> void:
	if juego: return
	_t += dt; var e := _e(); var s := _hoja.size; _visor.mide(Vector2i(170, 170)); _foto.size = Vector2(170, 170) * e; _foto.position = Vector2(s.x * 0.5 - 188 * e, s.y * 0.5 - 70 * e).round(); var q: String = GIRAN[int(_t / 5.0) % GIRAN.size()]; if q != _visor.que: _visor.pone(q)
	_visor.avanza(dt); _hoja.queue_redraw()
func _dibuja() -> void:
	var e := _e(); var s := _hoja.size; _hoja.draw_rect(Rect2(Vector2.ZERO, s), Color("0e0b14")); _texto(Vector2(s.x / 2, s.y * 0.5 - 104 * e), "EL INVENTARIO", Color("ffe0a0"), 0.5, e * 2.0); _texto(Vector2(s.x / 2, s.y * 0.5 - 78 * e), "MUESTRA APARTE: CAPÍTULOS 1 A 4", Color(0.7, 0.65, 0.6), 0.5, e)
	for i in PUNTOS.size(): var r := _caja(i); var si := i == elegido; _hoja.draw_rect(r, Color("54432f") if si else Color("2a2530")); if si: _hoja.draw_rect(Rect2(r.position, Vector2(2 * e, r.size.y)), Color("e0a850"))
	for i in PUNTOS.size(): var r := _caja(i); _texto(r.position + Vector2(8, 1) * e, PUNTOS[i][0], Color("e0a850"), 0.0, e); _texto(r.position + Vector2(8, 11) * e, PUNTOS[i][1], Color("f2e6cc"), 0.0, e)
func _texto(p: Vector2, t: String, c: Color, donde: float, k: float) -> void: var w := _letra.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x; _hoja.draw_set_transform((p - Vector2(w * k * donde, 0)).round(), 0, Vector2.ONE * k); _hoja.draw_string(_letra, Vector2(0, 9), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, c); _hoja.draw_set_transform(Vector2.ZERO)
