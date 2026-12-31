extends Node
## El Cap. 7 en vista isométrica: la parte de Josefa (motor del Cap. 6) y la de Tomero (motor del Cap. 5), una después de la otra. Lo abre scripts/juego.gd (con `adentro`); sola (iso_cap7/juego.tscn) tiene un menú para probar cada parte. No cambia los capítulos 5 y 6: los usa.

signal guardo(estado: Dictionary) ## llegó a algo: es el momento de guardar la partida
signal termino(lleva: Dictionary) ## terminó: con qué se va
signal listo ## ya está todo armado y se puede ver

var adentro := false ## la abrió el juego: sin menú, y al terminar avisa
var trae := {} ## capitulo, musica, historia (lo que quedó de los capítulos de antes) y "sigue": lo de guardo
var son: Node: ## el de la parte que se está jugando, o nada mientras carga la otra
	get: return j.son if j and _cartel == "" else null
var hud: Control:
	get: return j.hud if j else null

## Letrero, qué parte y desde dónde.
const DESDE := [["DESDE EL PRINCIPIO", "josefa", 0], ["LOS DRONES", "josefa", 4], ["TOMERO Y CLARA", "tomero", 0], ["EL QUINTO", "tomero", 10], ["SAN FRANCISCO", "tomero", 13], ["LA IGLESIA", "tomero", 20], ["LA CASA", "tomero", 30]]
var guion := { ## qué motor usa cada parte (con inventario, los de iso_inventario)
	"josefa": "res://iso_cap7/scripts/juego_josefa.gd", "tomero": "res://iso_cap7/scripts/juego_tomero.gd"}
var j: Node ## la parte que se está jugando
var parte := ""
var elegido := 0
var menu := true
var _capa: CanvasLayer
var _dibuja: Control
var _letra: Font
var _nombre := "" ## el del perro, si ya se lo pusieron
var _cartel := "" ## lo que se lee mientras carga
var _t := 0.0
var _al_final := false

func _ready() -> void:
	get_tree().root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED; _letra = load("res://iso_cap6/arte/letra.fnt"); _capa = CanvasLayer.new(); _capa.layer = 20; add_child(_capa); _dibuja = Control.new(); _dibuja.set_anchors_preset(Control.PRESET_FULL_RECT); _dibuja.mouse_filter = Control.MOUSE_FILTER_IGNORE; _dibuja.draw.connect(_pinta); _capa.add_child(_dibuja)
	if adentro: var s: Dictionary = trae.get("sigue", {}); _nombre = str(s.get("nombre", "")); abre(s.get("quien", "josefa"), 0, "", s)
func _process(dt: float) -> void: _t += dt; _dibuja.queue_redraw()
func empieza(cual: int) -> void: elegido = cual; abre(DESDE[cual][1], DESDE[cual][2])
func pausar() -> void: if j and _cartel == "": j.pausar()
func lleva() -> Dictionary: return j.lleva() if j else {}
func estado() -> Dictionary: return j.estado().merged({"quien": parte, "nombre": _nombre})
## sigue: lo guardado, para volver a ese lugar.
func abre(cual: String, desde: int, cartel := "", sigue := {}) -> void:
	menu = false; _al_final = false; _cartel = cartel if cartel else "CARGANDO"; _t = 0.0; if j: j.queue_free(); j = null
	AudioServer.set_bus_mute(0, false); for i in 3: await get_tree().process_frame
	await get_tree().create_timer(2.6 if cartel else 0.05).timeout
	parte = cual; j = Node.new(); j.set_script(load(guion[cual])); j.adentro = true; j.trae = {"musica": true, "sigue": sigue if sigue.has("guarda") else {"desde": desde}, "perro": _nombre, "historia": trae.get("historia", {})}; if adentro: j.trae.musica = trae.get("musica", true)
	j.termino.connect(_termino); j.listo.connect(func(): _cartel = ""; listo.emit()); j.guardo.connect(func(e: Dictionary): guardo.emit(e.merged({"quien": parte, "nombre": _nombre}))); add_child(j)
func _termino(lleva: Dictionary) -> void:
	if lleva.get("nombre_perro", ""): _nombre = lleva.nombre_perro
	if parte == "josefa": abre("tomero", 0, "UN RATO ANTES")
	elif adentro: termino.emit(lleva)
	else: j.queue_free(); j = null; _al_final = true; _t = 0.0; menu = true
func _input(e: InputEvent) -> void:
	if adentro: return
	if not menu: 
		if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_ESCAPE and _cartel == "": j.queue_free(); j = null; menu = true
		return
	if _al_final:
		if _t > 1.5 and (e is InputEventKey or e is InputEventMouseButton or e is InputEventScreenTouch or e is InputEventJoypadButton) and e.is_pressed(): _al_final = false; get_viewport().set_input_as_handled()
	elif e is InputEventMouseMotion: elegido = maxi(0, _en(e.position)) if _en(e.position) >= 0 else elegido
	elif (e is InputEventMouseButton or e is InputEventScreenTouch) and e.pressed and _en(e.position) >= 0: get_viewport().set_input_as_handled(); empieza(_en(e.position))
	elif e is InputEventKey and e.pressed or e is InputEventJoypadButton and e.pressed:
		var k: int = e.physical_keycode if e is InputEventKey else 0; var b: int = e.button_index if e is InputEventJoypadButton else -1
		if k in [KEY_DOWN, KEY_S] or b == JOY_BUTTON_DPAD_DOWN: elegido = (elegido + 1) % DESDE.size()
		elif k in [KEY_UP, KEY_W] or b == JOY_BUTTON_DPAD_UP: elegido = posmod(elegido - 1, DESDE.size())
		elif k in [KEY_E, KEY_ENTER, KEY_SPACE] or b == JOY_BUTTON_A: get_viewport().set_input_as_handled(); empieza(elegido)

func _en(p: Vector2) -> int: return range(DESDE.size()).filter(func(i): return _caja(i).grow(3).has_point(p)).reduce(func(a, b): return b, -1)
func _e() -> float: return maxf(1.0, roundf(_dibuja.size.y / 330.0))
func _caja(i: int) -> Rect2: var e := _e(); var s := _dibuja.size; return Rect2((s.x / 2 - 86 * e), s.y * 0.44 + i * 20 * e, 172 * e, 17 * e)
func _texto(p: Vector2, s: String, c: Color, k: float) -> void:
	var w := _letra.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x * k; _dibuja.draw_set_transform((p - Vector2(w / 2, 0)).round(), 0, Vector2.ONE * k); _dibuja.draw_string(_letra, Vector2(1, 10), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.05, 0.03, 0.05, 0.85 * c.a)); _dibuja.draw_string(_letra, Vector2(0, 9), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, c); _dibuja.draw_set_transform(Vector2.ZERO)
func _pinta() -> void:
	var s := _dibuja.size; var e := _e(); var luz := Color("f2e6cc")
	if _cartel: _dibuja.draw_rect(Rect2(Vector2.ZERO, s), Color.BLACK); _texto(Vector2(s.x / 2, s.y * 0.48), _cartel, Color(luz, minf(1.0, _t * 1.5)), e * (2 if _cartel != "CARGANDO" else 1)); return
	if not menu: return
	_dibuja.draw_rect(Rect2(Vector2.ZERO, s), Color("0b0d16")); for i in 60: var f := float(i) / 60; _dibuja.draw_rect(Rect2(0, s.y * f, s.x, s.y / 60 + 1), Color("141a30").lerp(Color("4a2c34"), f * f))
	if _al_final: _texto(Vector2(s.x / 2, s.y * 0.40), "EL ENCUENTRO", Color("ffe6b2"), e * 2); _texto(Vector2(s.x / 2, s.y * 0.53), "HASTA ACÁ LLEGA LA MUESTRA. TOCÁ PARA VOLVER AL MENÚ", luz, e); return
	_texto(Vector2(s.x / 2, s.y * 0.15), "EL ENCUENTRO", Color("ffe6b2"), e * (3 if s.x > 420 * e else 2)); _texto(Vector2(s.x / 2, s.y * 0.15 + 40 * e), "CAP. 7, MUESTRA EN VISTA ISOMÉTRICA", luz, e)
	for i in DESDE.size(): var q := _caja(i); _dibuja.draw_rect(q, Color(0.05, 0.03, 0.05, 0.62)); if i == elegido: _dibuja.draw_rect(Rect2(q.position, Vector2(2 * e, q.size.y)), Color("e0a850"))
	for i in DESDE.size(): _texto(Vector2(s.x / 2, _caja(i).position.y + 2 * e), DESDE[i][0], luz, e)
