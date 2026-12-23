class_name Hud
extends Control
## Corazones, balas, textos y los controles táctiles. Todo en los 216 px de alto del juego.

signal toco ## cualquier toque o tecla, para empezar y para pasar los diálogos

const LETRA := preload("res://arte/letra.fnt")
var vida := 6
var balas := 15
var cartel := "" ## lo que se puede usar ahí (▲ PUERTA)
var cartel_x := 0.0
var aviso := ""
var aviso_t := 0.0
var titulo := true
var jefe := -1.0
var muestra_fps := false ## para medir la prueba en cada teléfono
var tactil := DisplayServer.is_touchscreen_available()
var _dialogo: Array = []
var _al_terminar := Callable()
var _letras := 0.0
var _dedo_palanca := -1
var _dedo_accion := -1
var _palanca := Vector2.ZERO
var _salto := false
var _accion_toco := false
var _t := 0.0

func _palanca_c() -> Vector2: return Vector2(46, size.y - 44)
func _accion_c() -> Vector2: return Vector2(size.x - 34, size.y - 36)
func _salto_c() -> Vector2: return Vector2(size.x - 78, size.y - 28)

func hablando() -> bool:
	return not _dialogo.is_empty()

func decir(clave: String, al_terminar := Callable()) -> void:
	_dialogo = (Datos.textos[clave] as Array).duplicate()
	_al_terminar = al_terminar
	_letras = 0.0

func avisar(s: String) -> void:
	aviso = s
	aviso_t = 0.0

func _avanza() -> void:
	toco.emit()
	if not hablando():
		return
	if _letras < (_dialogo[0].text as String).length():
		_letras = 999.0
		return
	_dialogo.pop_front()
	_letras = 0.0
	if _dialogo.is_empty() and _al_terminar.is_valid():
		var f := _al_terminar
		_al_terminar = Callable()
		f.call()

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		var p: Vector2 = e.position
		if e.pressed:
			if titulo or hablando():
				_avanza()
			elif p.distance_to(_accion_c()) < 32.0:
				_dedo_accion = e.index
				_accion_toco = true
			elif p.distance_to(_salto_c()) < 22.0:
				_salto = true
			elif p.x < size.x * 0.45 and p.y > 50.0:
				_dedo_palanca = e.index
				_mueve_palanca(p)
			toco.emit()
		else:
			if e.index == _dedo_palanca:
				_dedo_palanca = -1
				_palanca = Vector2.ZERO
			if e.index == _dedo_accion:
				_dedo_accion = -1
	elif e is InputEventScreenDrag and e.index == _dedo_palanca:
		_mueve_palanca(e.position)
	elif e is InputEventKey and e.pressed and not e.echo:
		if titulo or hablando():
			_avanza()
		elif e.physical_keycode in [KEY_UP, KEY_W, KEY_SPACE, KEY_E]:
			_salto = true
		elif e.physical_keycode in [KEY_X, KEY_Z]:
			_accion_toco = true
		toco.emit()

func _mueve_palanca(p: Vector2) -> void:
	_palanca = ((p - _palanca_c()) / 25.0).limit_length(1.0)

## Lo que quiere hacer el jugador en este cuadro.
func entrada() -> Dictionary:
	var k := func(a: Key, b: Key) -> float: return 1.0 if Input.is_physical_key_pressed(a) or Input.is_physical_key_pressed(b) else 0.0
	var corre := Input.is_physical_key_pressed(KEY_SHIFT)
	var tecla := Vector2((k.call(KEY_RIGHT, KEY_D) - k.call(KEY_LEFT, KEY_A)) * 0.7, k.call(KEY_DOWN, KEY_S) - k.call(KEY_UP, KEY_W))
	var accion := _dedo_accion >= 0 or Input.is_physical_key_pressed(KEY_X) or Input.is_physical_key_pressed(KEY_Z)
	var r := {"palanca": _palanca if _dedo_palanca >= 0 else tecla, "accion": accion, "accion_toco": _accion_toco, "salto": _salto, "corre": corre}
	_salto = false
	_accion_toco = false
	return r

func _process(dt: float) -> void:
	_t += dt
	aviso_t += dt
	_letras += dt * 45.0
	queue_redraw()

func _ancho(s: String) -> float:
	return LETRA.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x

func _texto(s: String, x: float, y: float, c := Color.WHITE) -> void:
	draw_string(LETRA, Vector2(roundf(x) + 1, roundf(y) + 10), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0, 0, 0, c.a * 0.8))
	draw_string(LETRA, Vector2(roundf(x), roundf(y) + 9), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, c)

func _centrado(s: String, y: float, c: Color) -> void:
	_texto(s, (size.x - _ancho(s)) / 2.0, y, c)

func _partir(s: String, ancho: float) -> PackedStringArray:
	var filas := PackedStringArray()
	var f := ""
	for p in s.split(" "):
		var q := p if f == "" else f + " " + p
		if _ancho(q) > ancho:
			filas.append(f)
			f = p
		else:
			f = q
	filas.append(f)
	return filas

func _corazon(x: float, y: float, c: Color) -> void:
	for f: Array in [[1, 0, 2, 1], [4, 0, 2, 1], [0, 1, 7, 2], [1, 3, 5, 1], [2, 4, 3, 1], [3, 5, 1, 1]]:
		draw_rect(Rect2(x + f[0], y + f[1], f[2], f[3]), c)

func _draw() -> void:
	if titulo:
		_centrado("PISO 7", 74, Color8(226, 48, 48))
		_centrado("prueba en Godot", 88, Color8(200, 200, 210))
		if fmod(_t, 1.2) < 0.8:
			_centrado("tocá para empezar" if tactil else "tocá una tecla para empezar", 116, Color8(255, 225, 180))
		_centrado("palanca: mover y alumbrar · ACCIÓN: mantené para apuntar, soltá para disparar" if tactil else "flechas: mover y alumbrar · X: mantené para apuntar, soltá para disparar · arriba: usar · Shift: correr", 140, Color8(140, 150, 170))
		return
	for i in 6:
		_corazon(8 + i * 9, 8, Color8(224, 74, 74) if i < vida else Color8(58, 42, 42))
	_texto("PISTOLA · %d" % balas, 8, 16, Color8(255, 216, 144))
	if jefe >= 0.0:
		var x := size.x - 94.0
		_texto("RAMÍREZ", x - _ancho("RAMÍREZ") - 5, 5, Color8(191, 255, 208))
		draw_rect(Rect2(x - 1, 9, 86, 6), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(x, 10, 84, 4), Color8(29, 58, 40))
		draw_rect(Rect2(x, 10, floorf(84 * jefe), 4), Color8(125, 255, 154))
	elif muestra_fps:
		var f := "%d fps" % Engine.get_frames_per_second()
		_texto(f, size.x - _ancho(f) - 8, 5, Color(0.6, 0.66, 0.8, 0.6))
	if cartel != "" and not hablando():
		_flecha(cartel_x - _ancho(cartel) / 2.0 - 5.0, 109.0, Color(1, 0.88, 0.7, 0.7 + 0.3 * sin(_t * 5.0)))
		_texto(cartel, cartel_x - _ancho(cartel) / 2.0 + 4.0, 105, Color(1, 0.88, 0.7, 0.7 + 0.3 * sin(_t * 5.0)))
	if aviso != "" and aviso_t < 3.5:
		var a := minf(minf(1.0, aviso_t * 3.0), (3.5 - aviso_t) * 2.0)
		draw_rect(Rect2(0, 40, size.x, 16), Color(0, 0, 0, 0.45 * a))
		_centrado(aviso, 43, Color(0.9, 0.94, 1.0, a))
	if hablando():
		_dibuja_dialogo()
	elif tactil:
		_dibuja_controles()

func _flecha(x: float, y: float, c: Color) -> void:
	for i in 3:
		draw_rect(Rect2(x - i, y + i, 1 + i * 2, 1), c)

func _dibuja_dialogo() -> void:
	var d: Dictionary = _dialogo[0]
	var w := minf(size.x - 24.0, 330.0)
	var x := (size.x - w) / 2.0
	var filas := _partir(d.text, w - 20.0)
	var h := 22.0 + filas.size() * 11.0
	var y := size.y - h - 8.0
	draw_rect(Rect2(x, y, w, h), Color(0.02, 0.025, 0.05, 0.9))
	draw_rect(Rect2(x, y, w, 1), Color8(110, 120, 160))
	draw_rect(Rect2(x, y + h - 1, w, 1), Color8(50, 56, 80))
	_texto(d.who, x + 10, y + 4, Color8(236, 150, 200))
	var n := int(_letras)
	for i in filas.size():
		_texto(filas[i].left(maxi(0, n)), x + 10, y + 15 + i * 11, Color8(230, 234, 244))
		n -= filas[i].length()

func _dibuja_controles() -> void:
	var c := Color(0.8, 0.86, 1.0, 0.22)
	draw_arc(_palanca_c(), 30, 0, TAU, 40, c, 1.5)
	draw_circle(_palanca_c() + _palanca * 25.0, 11, Color(0.8, 0.86, 1.0, 0.3))
	draw_arc(_accion_c(), 25, 0, TAU, 40, c, 1.5)
	draw_circle(_accion_c(), 24, Color(1, 0.6, 0.4, 0.28 if _dedo_accion >= 0 else 0.1))
	_texto("ACCIÓN", _accion_c().x - _ancho("ACCIÓN") / 2.0, _accion_c().y - 6, Color(1, 0.9, 0.8, 0.7))
	draw_arc(_salto_c(), 16, 0, TAU, 30, c, 1.5)
	_flecha(_salto_c().x, _salto_c().y - 1, Color(1, 0.9, 0.8, 0.8 if cartel != "" else 0.4))
