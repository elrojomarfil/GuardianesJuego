## 
class_name IsoVControles
extends Control
## Lo que pide el jugador, venga del teclado y el mouse, de un joystick o de los dedos.
## Teléfono: palanca a la izquierda; a la derecha, los botones. sostener TIRAR planta a Tomero y la palanca izquierda pasa a llevar la mira; al soltar, dispara (como ACCIÓN en el juego de costado).
## Un toque corto tira apurado al más cercano. Para arrepentirse, se corre el dedo afuera del botón antes de soltar.

var j: Node
var mueve := Vector2.ZERO ## en la pantalla, de largo 0 a 1
var apunta := Vector2.ZERO ## en la pantalla, o cero
var corre := false
var paso := false
var dedos := false ## la última vez usó la pantalla
var palanca := false ## o un joystick
var raton := Vector2.ZERO
var _toque := 0
var _izq := -1
var _izq0 := Vector2.ZERO
var _izq1 := Vector2.ZERO
var _botones := {} ## nombre: dedo
var _antes := {}
var _tiro := -1.0 ## cuánto hace que sostiene TIRAR, o menos de cero
var no_tira := false ## corrió el dedo: al soltar, baja el arma
var _anda := Vector2.ZERO ## a caballo, sigue como venía mientras apunta
var _anda_como := [false, false]
var _apuntaba := false
var _fija := Vector2.RIGHT ## la última dirección de la mira, en la pantalla

func _ready() -> void: set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; dedos = DisplayServer.is_touchscreen_available() and (OS.has_feature("web_android") or OS.has_feature("web_ios") or OS.has_feature("mobile"))

func medida() -> float: return minf(size.y, size.x * 0.6)
func lugar_palanca() -> Vector2: return Vector2(medida() * 0.24, size.y - medida() * 0.25)
func lugar_tiro() -> Vector2: return Vector2(size.x - medida() * 0.22, size.y - medida() * 0.23)
func radio() -> float: return medida() * 0.135
## Los botones que hay ahora: nombre, dónde, radio, letrero.
func botones() -> Array:
	var l := _de_la_mano(); if j.historia.vuelo.activo: return l
	if not l.is_empty() or not j.historia.quieta(): var m := medida(); l.append(["lupa", Vector2(size.x - m * 0.245, m * 0.1), m * 0.05, ""]) # arriba, lejos de los pulgares
	return l
func sostiene_aletas() -> bool:
	for p in Input.get_connected_joypads(): if Input.is_joy_button_pressed(p, JOY_BUTTON_A): return true
	return _botones.has("aletas") or _tecla([KEY_SPACE, KEY_Z, KEY_E]) > 0.0
func _de_la_mano() -> Array:
	var c := lugar_tiro(); var m := medida(); if j.historia.vuelo.activo: return [["aletas", c, m * 0.13, "ALETAS"]] if j.historia.vuelo.fin == 0.0 else []
	var r := m * 0.078; var l := [["tira", c, m * 0.115, "TIRAR"]]
	if j.tomero.estado in ["agarrado", "colgado"]: return [["golpe", c, m * 0.15, "ZAFARSE"]]
	if j.historia.quieta(): return []
	if j.apuntando: l[0][3] = "NO TIRA" if no_tira else "SOLTÁ"; return l
	if j.tomero.lleva: var a_: String = j.accion_texto(); l = [["golpe", c + Vector2(-0.01, -0.23) * m, r, "SOLTAR"]]; if a_: l.append(["accion", c, m * 0.115, a_])
	if j.tomero.lleva: return l
	if not j.tomero.armado(): l = [["golpe", c, m * 0.115, "GOLPEAR"]]
	var a: String = j.accion_texto(); if a: l.append(["accion", c + Vector2(-0.46, 0.08) * m, r * 1.2, a])
	l.append(["salta", c + Vector2(-0.215, -0.145) * m, r, "EMPUJAR"])
	if j.tomero.armado(): l.append(["golpe", c + Vector2(-0.01, -0.23) * m, r, "GOLPEAR"])
	l.append(["agacha", c + Vector2(-0.19, -0.32) * m, r * 0.86, "PARARSE" if j.tomero.agachado else "AGACHAR"])
	if j.puede_ahorcar(): l = l.filter(func(b): return b[0] != "accion"); l[0][3] = "ATACAR" # el botón grande pasa a ser este (pedido de Cris)
	if j.botiquines > 0 and j.tomero.vida < IsoVAjustes.VIDAS: l.append(["cura", Vector2(size.x - m * 0.09, m * 0.36), r * 0.8, "CURAR"])
	return l

## Suelta todo: al pausar o cambiar de pantalla no tiene que quedar nada apretado.
func nada() -> void: _botones.clear(); _izq = -1; _tiro = -1.0; no_tira = false; j.apuntando = false

const CORTO := 0.17 ## menos que esto es un toque: tiro apurado
var _pudo := 0.0 ## cuánto hace que el botón dejó de decir ATACAR: un toque que llega tarde no tiene que ser un tiro
func sostiene() -> void:
	if dedos and not j.historia.quieta() and j.tomero.estado not in ["agarrado", "colgado"]:
		if j.puede_ahorcar(): j.boton("ataca"); return
		if _pudo < 0.4 and not j.poseidos.any(func(z): return z.sabe and z.vivo()): return
	if not j.tomero.armado() and j.tomero.estado not in ["agarrado", "colgado"]: j.boton("golpe"); return
	if j.tomero.estado in ["agarrado", "colgado"] or j.tomero.lleva or j.historia.quieta(): j.boton("tira"); return
	_tiro = 0.0; no_tira = false; _anda = mueve; _anda_como = [corre, paso]
func suelta() -> void:
	if _tiro < 0.0: return
	_tiro = -1.0; if not no_tira: j.boton("tira")
	no_tira = false
func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch or e is InputEventScreenDrag: _toque = Time.get_ticks_msec()
	elif e is InputEventMouse:
		if _toque > 0 and (Time.get_ticks_msec() - _toque < 1500 or _izq >= 0): return # el navegador repite cada toque como si fuera el mouse
		raton = e.position
	if e is InputEventScreenTouch:
		if not dedos: dedos = true; j._mide_pantalla()
		palanca = false
		if e.pressed:
			if j.toco(e.position): return
			for b in botones(): if e.position.distance_to(b[1]) < b[2] * 1.25: 
				_botones[b[0]] = e.index
				if b[0] == "tira": sostiene()
				else: j.boton(b[0])
				return
			if e.position.x < size.x * 0.45 and _izq < 0: _izq = e.index; _izq0 = e.position; _izq1 = e.position
		else:
			for b in _botones.keys(): 
				if _botones[b] != e.index: continue
				_botones.erase(b)
				if b == "tira": suelta()
			if e.index == _izq: _izq = -1
	elif e is InputEventScreenDrag:
		if _botones.get("tira", -1) == e.index: no_tira = e.position.distance_to(lugar_tiro()) > medida() * 0.21
		if e.index == _izq: _izq1 = e.position; var d := _izq1 - _izq0; if d.length() > radio() * 1.25: _izq0 = _izq1 - d.normalized() * radio() * 1.25
	elif e is InputEventMouseButton:
		dedos = false; palanca = false
		if e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: j.acerca(j.vista + (1 if e.button_index == MOUSE_BUTTON_WHEEL_UP else -1)); return
		if e.pressed and j.toco(e.position): return
		if e.button_index == MOUSE_BUTTON_LEFT and e.pressed: j.boton("tira" if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) else "golpe")
	elif e is InputEventMouseMotion:
		if e.relative.length() > 2.0: dedos = false; palanca = false
	elif e is InputEventKey and not e.pressed and e.physical_keycode == KEY_X: suelta()
	elif e is InputEventKey and e.pressed and not e.echo and j.pausado: j._pausa(false)
	elif e is InputEventKey and e.pressed and not e.echo:
		dedos = false; palanca = false
		if (e.physical_keycode in [KEY_ENTER, KEY_E] or (e.physical_keycode == KEY_SPACE and j.titulo > 0.0)) and j.toco(): return
		if j.historia.cabina.abierta:
			if e.physical_keycode in [KEY_LEFT, KEY_A]: j.historia.cabina.mueve(-1)
			elif e.physical_keycode in [KEY_RIGHT, KEY_D]: j.historia.cabina.mueve(1)
		if j.titulo > 0.0 and e.physical_keycode in [KEY_UP, KEY_DOWN, KEY_W, KEY_S]: j.elegido = posmod(j.elegido + (1 if e.physical_keycode in [KEY_DOWN, KEY_S] else -1), j.DESDE.size())
		match e.physical_keycode:
			KEY_X: sostiene()
			KEY_Z: no_tira = _tiro >= 0.0
			KEY_E: j.boton("accion")
			KEY_SPACE: j.boton("salta")
			KEY_C: j.boton("agacha")
			KEY_H: j.boton("cura")
			KEY_V: j.boton("lupa")
			KEY_P, KEY_ESCAPE: j.pausar()
			KEY_M: j.boton("mudo")
	elif e is InputEventJoypadButton and e.pressed and j.pausado: j._pausa(false)
	elif e is InputEventJoypadButton and e.pressed:
		palanca = true; dedos = false; if (e.button_index == JOY_BUTTON_A or j.titulo > 0.0) and j.toco(): return
		if j.historia.cabina.abierta and e.button_index in [JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT]: j.historia.cabina.mueve(1 if e.button_index == JOY_BUTTON_DPAD_RIGHT else -1)
		if j.titulo > 0.0 and e.button_index in [JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN]: j.elegido = posmod(j.elegido + (1 if e.button_index == JOY_BUTTON_DPAD_DOWN else -1), j.DESDE.size())
		match e.button_index:
			JOY_BUTTON_A: j.boton("accion" if j.accion_texto() else "salta")
			JOY_BUTTON_X: j.boton("golpe")
			JOY_BUTTON_B: j.boton("agacha")
			JOY_BUTTON_Y: j.boton("golpe")
			JOY_BUTTON_LEFT_SHOULDER: j.boton("cura")
			JOY_BUTTON_RIGHT_STICK: j.boton("lupa")
			JOY_BUTTON_START: j.pausar()
			JOY_BUTTON_RIGHT_SHOULDER: j.boton("salta")

func _tecla(l: Array) -> float:
	for k in l: if Input.is_physical_key_pressed(k): return 1.0
	return 0.0

func lee(dt: float) -> void:
	_pudo = 0.0 if j.puede_ahorcar() or j.tomero.ahora == "ahorca" and j.tomero.estado == "hace" else _pudo + dt
	mueve = Vector2(_tecla([KEY_D, KEY_RIGHT]) - _tecla([KEY_A, KEY_LEFT]), _tecla([KEY_S, KEY_DOWN]) - _tecla([KEY_W, KEY_UP])).limit_length(1.0); corre = Input.is_physical_key_pressed(KEY_SHIFT); paso = Input.is_physical_key_pressed(KEY_CTRL) or Input.is_physical_key_pressed(KEY_ALT); var a := Vector2.ZERO; var gatillo := false
	if _izq >= 0:
		var d := (_izq1 - _izq0) / radio(); mueve = d.limit_length(1.0) if d.length() > 0.14 else Vector2.ZERO; corre = d.length() > 0.9; paso = d.length() < 0.5
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and not dedos: a = (raton - j.en_pantalla(j.tomero.position + Vector3(0, 1.2, 0))).normalized()
	for p in Input.get_connected_joypads():
		var l := Vector2(Input.get_joy_axis(p, JOY_AXIS_LEFT_X), Input.get_joy_axis(p, JOY_AXIS_LEFT_Y)); if l.length() > 0.2: mueve = l.limit_length(1.0); corre = l.length() > 0.93; paso = l.length() < 0.55; palanca = true; dedos = false
		var r := Vector2(Input.get_joy_axis(p, JOY_AXIS_RIGHT_X), Input.get_joy_axis(p, JOY_AXIS_RIGHT_Y)); if r.length() > 0.35: a = r.normalized()
		var g := Input.get_joy_axis(p, JOY_AXIS_TRIGGER_RIGHT) > 0.5; 
		if g and not _antes.get(p, false): sostiene()
		elif not g and _antes.get(p, false): suelta()
		_antes[p] = g
		if Input.get_joy_axis(p, JOY_AXIS_TRIGGER_LEFT) > 0.4: no_tira = _tiro >= 0.0; gatillo = _tiro < 0.0
	if _tiro >= 0.0: _tiro += dt; if j.tomero.estado in ["agarrado", "colgado", "muerto"] or j.tomero.lleva: _tiro = -1.0; no_tira = false
	j.apuntando = _tiro > CORTO
	if (j.apuntando or gatillo) and a == Vector2.ZERO: # la palanca de caminar pasa a llevar la mira
		if not _apuntaba: _fija = j.primera_mira()
		_apuntaba = true
		if mueve.length() > 0.2: _fija = mueve.normalized()
		a = _fija; mueve = Vector2.ZERO
	else: _apuntaba = false
	apunta = a
