class_name InvPantalla
extends Control
## La pantalla del inventario: a la izquierda, el objeto en 3D que gira; a la derecha, la cuadrícula, donde se acomoda. Se abre sola cuando agarran algo ("nuevo") o cuando la piden.
## Mouse y dedos: se arrastra; girar con R, clic derecho, la rueda u otro dedo. Teclado y joystick: un cursor.

signal cerro
const CELDA := 27 ## píxeles del dibujo por casillero; los íconos se hacen a esta medida (herramientas/iconos.gd)
const ORO := Color("e0a850")
const PAPEL := Color("f2e6cc")
const APAGADO := Color(0.62, 0.58, 0.55, 0.8)
var quien: Node ## el que sabe del capítulo: ver enlace.gd
var m: InvMochila
var abierta := false
var nuevo := {} ## lo que acaba de agarrar, o vacío
var mano := {} ## lo que no entró: hay que hacerle lugar o dejarlo
var elegida := {}
var e := 2.0
var dedos := false
var palanca := false
var visor := InvVisor.new()
var _cola: Array = []
var _foto := TextureRect.new()
var _encima := Control.new() ## lo que va adelante del objeto: lo que se arrastra
var _letra: Font
var _t := 0.0
var _abre := 0.0
var _arrastra := {} ## {c, gira, toma (en px del dibujo, desde su esquina)}
var _punta := Vector2.ZERO
var _dedo := -1
var _da_vuelta := -1 ## el dedo (o 100, el mouse) que da vuelta el objeto
var _cursor := Vector2i.ZERO
var _con_cursor := false
var _aviso := ""
var _aviso_t := 0.0
var _iconos := {}
var _dijo_toque := 0

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; visible = false; _letra = load("res://iso_inventario/arte/letra.fnt"); add_child(visor)
	_foto.texture = visor.get_texture(); _foto.stretch_mode = TextureRect.STRETCH_SCALE; _foto.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; _foto.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; _foto.mouse_filter = MOUSE_FILTER_IGNORE; var s := ShaderMaterial.new(); s.shader = load("res://iso_inventario/shaders/objeto.gdshader"); _foto.material = s; add_child(_foto)
	_encima.set_anchors_and_offsets_preset(PRESET_FULL_RECT); _encima.mouse_filter = MOUSE_FILTER_IGNORE; _encima.draw.connect(_dibuja_arrastre); add_child(_encima); set_process_input(false)
func _icono(id: String) -> Texture2D:
	if not _iconos.has(id): _iconos[id] = load("res://iso_inventario/arte/%s.png" % InvVisor.OTRO.get(id, id))
	return _iconos[id]
func ficha(c: Dictionary) -> Dictionary: return m.fichas[c.id]

# ---------- abrir y cerrar ----------
func abre() -> void:
	_prende(); nuevo = {}; if not elegida or not m._esta(elegida): elegida = m.cosas[0] if m.cosas else {}
	_muestra()
## Agarró algo. toca: la que cambió en la cuadrícula (o vacía, si se lleva puesto). falta: lo que no entró.
func muestra_nuevo(id: String, n: int, toca: Dictionary, falta := 0) -> void:
	_cola.append({"id": id, "n": n, "toca": toca, "falta": falta}); if not abierta: _prende(); _sigue()
func _prende() -> void: abierta = true; visible = true; _abre = 0.0; _t = 0.0; _con_cursor = false; _arrastra = {}; _dedo = -1; _da_vuelta = -1; _aviso_t = 0.0; set_process_input(true); quien.suena("lona", 0.5)
func _sigue() -> void:
	nuevo = _cola.pop_front(); mano = {"id": nuevo.id, "x": 0, "y": 0, "gira": false, "n": nuevo.falta} if nuevo.falta > 0 else {}; elegida = mano if mano else nuevo.toca if nuevo.toca else {"id": nuevo.id, "n": 1, "puesta": true}; quien.suena("agarra", 0.7)
	if mano: avisa("NO ENTRA. HACELE LUGAR" if ficha(mano).get("fija", false) else "NO ENTRA. HACÉ LUGAR O DEJALO", 9.0)
	visor.pone(""); _muestra()
func _muestra() -> void: visor.pone(elegida.id if elegida else "", float(ficha(elegida).get("frente", 0)) if elegida else 0.0, visor.que != (elegida.id if elegida else ""))
func avisa(s: String, cuanto := 2.6) -> void: _aviso = s; _aviso_t = cuanto
func cierra() -> void:
	_suelta_arrastre(true)
	if mano:
		if ficha(mano).get("fija", false) or not quien.hay_piso(): avisa("ESTO NO LO PUEDO DEJAR. HACELE LUGAR"); quien.suena("vacia", 0.5); return
		quien.deja(mano.id, mano.n); mano = {}
	if not _cola.is_empty(): _sigue(); return
	abierta = false; visible = false; nuevo = {}; visor.pone(""); set_process_input(false); quien.suena("lona", 0.35); cerro.emit()

# ---------- las medidas ----------
func _pantalla() -> Vector2: return size
func _mide() -> void:
	var s := _pantalla(); e = maxf(1.0, floorf(minf(s.y / (236.0 if dedos else 262.0), s.x / (254.0 + m.ancho * CELDA))))
func grilla() -> Rect2: var t := Vector2(m.ancho, 5) * CELDA * e; var s := _pantalla(); return Rect2(Vector2(s.x - t.x - maxf(16 * e, (s.x - (264 + m.ancho * CELDA) * e) * 0.16), (s.y - t.y) * 0.5 - 14 * e).round(), t)
func _izquierda() -> Rect2: var g := grilla(); var x := maxf(12 * e, g.position.x - 262 * e - (g.position.x - 262 * e) * 0.35); return Rect2(x, 10 * e, g.position.x - 14 * e - x, _pantalla().y - 20 * e)
func _lugar_visor() -> Rect2:
	var q := _izquierda(); if mano: q.size.x -= _de_mano().size.x + 4 * e
	return Rect2(q.position + Vector2(0, 8 * e), Vector2(q.size.x, q.size.y - 76 * e))
func celda_en(p: Vector2) -> Vector2i: return Vector2i(((p - grilla().position) / (CELDA * e)).floor())
func _de(c: Dictionary) -> Rect2: var r := m.rect(c); return Rect2(grilla().position + Vector2(r.position) * CELDA * e, Vector2(r.size) * CELDA * e)
func _de_mano() -> Rect2: var g := grilla(); var t := Vector2(m.ocupa(mano)) * CELDA * e; return Rect2(Vector2(g.position.x - t.x - 8 * e, g.end.y - t.y), t) if mano else Rect2()
## Los botones de abajo: qué, dónde, letrero, si se puede.
func botones() -> Array:
	var g := grilla(); var l := []; var c := elegida; var f: Dictionary = ficha(c) if c else {}; var hay: bool = not c.is_empty() and not c.get("puesta", false); var y := g.end.y + 7 * e; var h := (25.0 if dedos else 17.0) * e; var a := g.size.x
	var usa: String = quien.puede(c.id) if hay and c != mano else ""; var k := func(t: String, tecla: String, boton: String) -> String: return t if dedos else ("[%s] " % (boton if palanca else tecla)) + t
	l.append(["usa", Rect2(g.position.x, y, a * 0.62 - 2 * e, h), k.call(usa if usa else String(f.get("usar", "USAR")), "F", "X"), usa != ""]); l.append(["gira", Rect2(g.position.x + a * 0.62, y, a * 0.38, h), k.call("GIRAR", "R", "Y"), hay and f.w != f.h]); y += h + 4 * e
	l.append(["deja", Rect2(g.position.x, y, a * 0.3 - 2 * e, h), k.call("DEJAR", "X", "LB"), hay and not f.get("fija", false)]); l.append(["ordena", Rect2(g.position.x + a * 0.3, y, a * 0.36 - 2 * e, h), k.call("ORDENAR", "T", "RB"), true]); l.append(["listo", Rect2(g.position.x + a * 0.66, y, a * 0.34, h), k.call("LISTO", "I" if _con_cursor or nuevo.is_empty() else "E", "B"), true]); return l

# ---------- lo que se puede hacer ----------
func aprieta(b: String) -> void:
	for q in botones(): if q[0] == b and not q[3]: quien.suena("vacia", 0.35); return
	match b:
		"usa": var id: String = elegida.id; _usa(id)
		"gira": gira()
		"deja":
			if not quien.hay_piso(): avisa("ACÁ NO LO PUEDO DEJAR"); return
			var c := elegida; if c == mano: quien.deja(c.id, c.n); mano = {}
			else: m.saca(c); quien.deja(c.id, c.n)
			quien.suena("arrastre", 0.3); avisa("QUEDÓ EN EL PISO"); elegida = m.cosas[0] if m.cosas else {}; _mano_entra(); _muestra()
		"ordena":
			_arrastra = {}; if m.ordena(mano) and mano: mano = {}; _aviso_t = 0.0
			quien.suena("arrastre", 0.35)
		"listo": cierra()
func _usa(id: String) -> void:
	_cola.clear(); if mano: avisa("PRIMERO, LO QUE TENÉS EN LA MANO"); return
	cierra(); quien.usa(id)
## Si ya hay lugar, lo que estaba en la mano se guarda solo.
func _mano_entra() -> void:
	if not mano: return
	var h := m.hueco(mano); if h.x >= 0: var c := mano; mano = {}; m.pone(c, Vector2i(h.x, h.y), h.z == 1); elegida = c; _aviso_t = 0.0
func gira() -> void:
	if _arrastra:
		var a := _arrastra; var t := Vector2(m.ocupa(a.c, a.gira)) * CELDA; a.gira = not a.gira; a.toma = Vector2(a.toma.y / t.y * t.y, a.toma.x / t.x * t.x); quien.suena("clic", 0.4); return
	var c := elegida; if not c or c.get("puesta", false): return
	if c == mano: c.gira = not c.gira; quien.suena("clic", 0.4); return
	for d: Vector2i in [Vector2i.ZERO, Vector2i(-1, 0), Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-2, 0), Vector2i(0, -2), Vector2i(-3, 0), Vector2i(0, -3), Vector2i(-4, 0), Vector2i(0, -4)]: # en el lugar, o corrida apenas si choca
		if m.pone(c, Vector2i(c.x, c.y) + d, not c.gira): quien.suena("clic", 0.4); return
	avisa("ACÁ NO DA LA VUELTA"); quien.suena("vacia", 0.4)
func elige(c: Dictionary) -> void: elegida = c; _muestra(); quien.suena("elige", 0.25)

func _toma(c: Dictionary, p: Vector2, esquina: Vector2) -> void:
	if not is_same(c, elegida): elige(c)
	_arrastra = {"c": c, "gira": c.gira, "toma": (p - esquina) / e, "desde": p, "movio": false}; _punta = p
func _esquina() -> Vector2: return _punta - Vector2(_arrastra.toma) * e - (Vector2(0, 14 * e) if dedos and _arrastra.movio else Vector2.ZERO)
func _celda_destino() -> Vector2i: return Vector2i(((_esquina() - grilla().position) / (CELDA * e)).round())
## La que tiene abajo y con la que sirve: las pilas con la linterna, las balas con el arma, o dos montones de lo mismo.
func _pareja() -> Dictionary:
	if not _arrastra: return {}
	var c: Dictionary = _arrastra.c; var a := m.en(celda_en(_punta - (Vector2(0, 14 * e) if dedos else Vector2.ZERO))); if not a or is_same(a, c): return {}
	if a.id in ficha(c).get("va_con", []) or a.id == c.id and m.pila(c.id) > 1 and a.n < m.pila(a.id): return a
	return {}
func _suelta_arrastre(vuelve := false) -> void:
	if not _arrastra: return
	var a := _arrastra; var c: Dictionary = a.c; var con := _pareja(); var p := _celda_destino(); _arrastra = {}
	if vuelve or not a.movio: return
	if con:
		if con.id == c.id: m.junta(c, con); elegida = con if c.n <= 0 else c; if is_same(c, mano) and c.n <= 0: mano = {}; _aviso_t = 0.0
		if con.id == c.id: quien.suena("agarra", 0.5)
		elif is_same(c, mano): avisa("PRIMERO, HACELE LUGAR")
		elif quien.puede(c.id): _usa(c.id)
		else: avisa("AHORA NO HACE FALTA")
		return
	if is_same(c, mano):
		if m.pone(c, p, a.gira): mano = {}; _aviso_t = 0.0; quien.suena("agarra", 0.5)
		else: quien.suena("vacia", 0.35)
		return
	if not Rect2(grilla()).grow(CELDA * e).intersects(Rect2(_esquina_de(a), Vector2.ONE)) and not m.adentro(Rect2i(p, m.ocupa(c, a.gira))): return
	if m.cambia(c, p, a.gira): quien.suena("agarra", 0.45); _mano_entra()
	else: quien.suena("vacia", 0.35)
func _esquina_de(a: Dictionary) -> Vector2: return _punta - Vector2(a.toma) * e

# ---------- los controles ----------
func _baja(p: Vector2, d: int) -> void:
	for b in botones(): if b[1].grow(2 * e).has_point(p): aprieta(b[0]); return
	if mano and _de_mano().grow(3 * e).has_point(p): _dedo = d; _toma(mano, p, _de_mano().position); return
	if grilla().has_point(p):
		var c := m.en(celda_en(p)); _con_cursor = false; if c: _dedo = d; _toma(c, p, _de(c).position)
		return
	if _lugar_visor().has_point(p): _da_vuelta = d
func _mueve(p: Vector2, d: int, r: Vector2) -> void:
	if d == _dedo and _arrastra: _punta = p; if p.distance_to(_arrastra.desde) > 4 * e: _arrastra.movio = true
	if d == _da_vuelta: visor.arrastra(r / e * 0.022)
func _sube(d: int) -> void:
	if d == _dedo: _dedo = -1; _suelta_arrastre()
	if d == _da_vuelta: _da_vuelta = -1
func _input(v: InputEvent) -> void:
	if not abierta: return
	get_viewport().set_input_as_handled(); if _abre < 0.35 and not v is InputEventMouseMotion and not v is InputEventScreenDrag and v.is_pressed(): return # que el toque con el que agarró no la cierre
	if v is InputEventScreenTouch:
		_dijo_toque = Time.get_ticks_msec(); dedos = true; palanca = false
		if not v.pressed: _sube(v.index)
		elif _dedo >= 0 and _dedo != v.index: gira()
		else: _baja(v.position, v.index)
	elif v is InputEventScreenDrag: _dijo_toque = Time.get_ticks_msec(); _mueve(v.position, v.index, v.relative)
	elif v is InputEventMouse and _dijo_toque > 0 and Time.get_ticks_msec() - _dijo_toque < 1500: return
	elif v is InputEventMouseMotion:
		if v.relative.length() > 1.0: dedos = false; palanca = false
		_mueve(v.position, 100, v.relative)
	elif v is InputEventMouseButton:
		dedos = false; palanca = false
		if v.button_index == MOUSE_BUTTON_LEFT and v.pressed: _baja(v.position, 100)
		elif v.button_index == MOUSE_BUTTON_LEFT: _sube(100)
		elif v.pressed and v.button_index == MOUSE_BUTTON_RIGHT:
			if not _arrastra: _elige_en(v.position)
			gira()
		elif v.pressed and _arrastra and v.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: gira()
	elif v is InputEventKey and v.pressed and not v.echo: dedos = false; palanca = false; _tecla(v.physical_keycode)
	elif v is InputEventJoypadButton and v.pressed:
		palanca = true; dedos = false; var de := {JOY_BUTTON_DPAD_LEFT: KEY_LEFT, JOY_BUTTON_DPAD_RIGHT: KEY_RIGHT, JOY_BUTTON_DPAD_UP: KEY_UP, JOY_BUTTON_DPAD_DOWN: KEY_DOWN, JOY_BUTTON_A: KEY_E, JOY_BUTTON_B: KEY_I, JOY_BUTTON_BACK: KEY_I, JOY_BUTTON_START: KEY_I, JOY_BUTTON_X: KEY_F, JOY_BUTTON_Y: KEY_R, JOY_BUTTON_LEFT_SHOULDER: KEY_X, JOY_BUTTON_RIGHT_SHOULDER: KEY_T}; if de.has(v.button_index): _tecla(de[v.button_index])
func _elige_en(p: Vector2) -> void: var c := m.en(celda_en(p)) if grilla().has_point(p) else {}; if c and not is_same(c, elegida): elige(c)
const PASOS := {KEY_LEFT: Vector2i.LEFT, KEY_A: Vector2i.LEFT, KEY_RIGHT: Vector2i.RIGHT, KEY_D: Vector2i.RIGHT, KEY_UP: Vector2i.UP, KEY_W: Vector2i.UP, KEY_DOWN: Vector2i.DOWN, KEY_S: Vector2i.DOWN}
func _tecla(k: int) -> void:
	if PASOS.has(k):
		if not _con_cursor and elegida and m._esta(elegida): _cursor = Vector2i(elegida.x, elegida.y)
		_con_cursor = true
		if _arrastra: _cursor = (_cursor + PASOS[k]).clamp(Vector2i.ZERO, Vector2i(m.ancho, m.alto) - m.ocupa(_arrastra.c, _arrastra.gira)); _sigue_cursor(); return
		var a := m.en(_cursor); var q := _cursor + PASOS[k] as Vector2i # de una cosa a la otra, sin pasar por cada casillero que ocupa
		while a and m.adentro(Rect2i(q, Vector2i.ONE)) and is_same(m.en(q), a): q += PASOS[k] as Vector2i
		if m.adentro(Rect2i(q, Vector2i.ONE)): _cursor = q
		var c := m.en(_cursor); if c and not is_same(c, elegida): elige(c)
		return
	match k:
		KEY_E, KEY_ENTER, KEY_SPACE:
			if _arrastra:
				_suelta_arrastre(); if elegida and m._esta(elegida): _cursor = Vector2i(elegida.x, elegida.y)
			elif _con_cursor or mano:
				var c := mano if mano else m.en(_cursor); if c: elige(c); _con_cursor = true; _arrastra = {"c": c, "gira": c.gira, "toma": Vector2.ZERO, "desde": Vector2.ZERO, "movio": true}; if not is_same(c, mano): _cursor = Vector2i(c.x, c.y)
				_sigue_cursor()
			elif nuevo: cierra()
		KEY_R: gira(); if _arrastra: _cursor = _cursor.clamp(Vector2i.ZERO, (Vector2i(m.ancho, m.alto) - m.ocupa(_arrastra.c, _arrastra.gira)).max(Vector2i.ZERO)); _arrastra.toma = Vector2.ZERO; _sigue_cursor()
		KEY_F: aprieta("usa")
		KEY_X: aprieta("deja")
		KEY_T: aprieta("ordena")
		KEY_I, KEY_TAB, KEY_ESCAPE, KEY_B:
			if _arrastra: _arrastra = {}
			else: cierra()
func _sigue_cursor() -> void: if _arrastra: _punta = grilla().position + (Vector2(_cursor) * CELDA + Vector2(2, 2)) * e; _arrastra.toma = Vector2(2, 2)

func avanza(dt: float) -> void:
	if not abierta: return
	_t += dt; _abre += dt; _aviso_t -= dt; _mide(); var q := _lugar_visor(); visor.mide(Vector2i((q.size / e).floor().max(Vector2(32, 32)))); _foto.position = q.position.round(); _foto.size = Vector2(visor.size) * e; _foto.modulate.a = clampf(_abre * 6.0, 0.0, 1.0)
	for p in Input.get_connected_joypads(): var r := Vector2(Input.get_joy_axis(p, JOY_AXIS_RIGHT_X), Input.get_joy_axis(p, JOY_AXIS_RIGHT_Y)); if r.length() > 0.25: visor.arrastra(r * dt * 3.5)
	visor.avanza(dt); queue_redraw(); _encima.queue_redraw()

# ---------- el dibujo ----------
func _ancho(s: String) -> float: return _letra.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
func _texto(en: CanvasItem, p: Vector2, s: String, c := PAPEL, donde := 0.0, k := 0.0) -> void: ## donde: 0 a la izquierda, 0.5 al medio, 1 a la derecha
	k = k if k > 0.0 else e; var q := (p - Vector2(_ancho(s) * k * donde, 0)).round(); en.draw_set_transform(q, 0, Vector2.ONE * k); en.draw_string(_letra, Vector2(1, 10), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.04, 0.02, 0.05, 0.9 * c.a)); en.draw_string(_letra, Vector2(0, 9), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, c); en.draw_set_transform(Vector2.ZERO)
func _px(r: Rect2, c: Color) -> void: draw_rect(Rect2(r.position.round(), r.size.round()), c)
func _marco(en: CanvasItem, r: Rect2, c: Color, g := 1.0) -> void: r = Rect2(r.position.round(), r.size.round()); var w := g * e; en.draw_rect(Rect2(r.position, Vector2(r.size.x, w)), c); en.draw_rect(Rect2(r.position + Vector2(0, r.size.y - w), Vector2(r.size.x, w)), c); en.draw_rect(Rect2(r.position, Vector2(w, r.size.y)), c); en.draw_rect(Rect2(r.position + Vector2(r.size.x - w, 0), Vector2(w, r.size.y)), c)
func _renglones(s: String, w: float) -> Array:
	var l := [""]
	for p in s.split(" "):
		if _ancho(l[-1] + " " + p) > w and l[-1] != "": l.append(p)
		else: l[-1] = (l[-1] + " " + p).strip_edges()
	return l
func _dibujo(en: CanvasItem, id: String, r: Rect2, gira_: bool, c := Color.WHITE) -> void:
	var t := _icono(id); r = Rect2(r.position.round(), r.size.round())
	if not gira_: en.draw_texture_rect(t, r, false, c); return
	en.draw_set_transform(r.position + Vector2(r.size.x, 0), PI / 2.0, Vector2.ONE); en.draw_texture_rect(t, Rect2(Vector2.ZERO, Vector2(r.size.y, r.size.x)), false, c); en.draw_set_transform(Vector2.ZERO)
func _cuantos(en: CanvasItem, c: Dictionary, r: Rect2) -> void: if m.pila(c.id) > 1: _texto(en, r.end - Vector2(3, 13) * e, str(c.n), Color("ffe9b8"), 1.0)
func _draw() -> void:
	if not abierta: return
	var a := clampf(_abre * 6.0, 0.0, 1.0); var g := grilla(); draw_rect(Rect2(Vector2.ZERO, size), Color(0.035, 0.03, 0.055, 0.90 * a)); var iz := _izquierda()
	# el piso del objeto: una luz redonda y su sombra
	var lv := _lugar_visor(); var ce := Vector2(lv.get_center().x, lv.end.y - 16 * e); for k in 7: var w := (118.0 - k * 15.0) * e; draw_set_transform(ce, 0, Vector2(1.0, 0.24)); draw_circle(Vector2.ZERO, w, Color(0.85, 0.66, 0.40, 0.022 * a)); draw_set_transform(Vector2.ZERO)
	# lo que es
	if nuevo: _texto(self, iz.position + Vector2(iz.size.x / 2, 0), "AGARRASTE", Color(ORO, a), 0.5)
	if elegida:
		var f := ficha(elegida); var y := lv.end.y + 1 * e; var cx := iz.get_center().x; var k := e * 2.0 if _ancho(f.nombre) * e * 2.0 < iz.size.x else e; _texto(self, Vector2(cx, y), f.nombre, Color("ffe0a0"), 0.5, k); y += 22 * e if k > e else 14 * e
		var cu: String = "+%d" % nuevo.n if nuevo and nuevo.id == elegida.id and m.pila(nuevo.id) > 1 else quien.detalle(elegida.id); if cu: _texto(self, Vector2(cx, y), cu, ORO, 0.5); y += 12 * e
		for s in _renglones(f.texto, minf(iz.size.x / e - 8, 230)): _texto(self, Vector2(cx, y), s, Color(PAPEL, 0.9), 0.5); y += 11 * e
	# la cuadrícula
	_texto(self, g.position - Vector2(0, 16 * e), quien.titulo(), ORO); var usadas := 0; for c in m.cosas: usadas += m.rect(c).get_area()
	_texto(self, Vector2(g.end.x, g.position.y - 16 * e), "%d/%d" % [usadas, m.ancho * m.alto], APAGADO, 1.0); _px(g.grow(4 * e), Color("15121a")); _marco(self, g.grow(4 * e), Color("5a4a3c")); _marco(self, g.grow(3 * e), Color("2c2526"))
	for y in 5: for x in m.ancho: var r := Rect2(g.position + Vector2(x, y) * CELDA * e, Vector2.ONE * CELDA * e).grow(-0.5 * e); _px(r, Color("2a2530") if y < m.alto else Color("17141b")); _px(Rect2(r.position, Vector2(r.size.x, e)), Color("1d1922") if y < m.alto else Color("17141b"))
	if m.alto < 5: _texto(self, Vector2(g.get_center().x, g.position.y + (m.alto + 5) * 0.5 * CELDA * e - 6 * e), "ME FALTA LA MOCHILA", APAGADO, 0.5)
	for c in m.cosas:
		if _arrastra and is_same(c, _arrastra.c) and _arrastra.movio: _marco(self, _de(c).grow(-1 * e), Color(1, 1, 1, 0.12)); continue
		_cosa(self, c, _de(c))
	if mano and not (_arrastra and is_same(mano, _arrastra.c) and _arrastra.movio): var r := _de_mano(); _px(r.grow(2 * e), Color(0.1, 0.05, 0.05, 0.9)); _cosa(self, mano, r); _marco(self, r.grow(2 * e), Color(0.88, 0.36, 0.28, 0.6 + 0.4 * sin(_t * 6.0)))
	if _con_cursor and not _arrastra: var c := m.en(_cursor); _marco(self, _de(c) if c else Rect2(g.position + Vector2(_cursor) * CELDA * e, Vector2.ONE * CELDA * e), Color(PAPEL, 0.75 + 0.25 * sin(_t * 7.0)))
	# los botones
	for b in botones(): var r: Rect2 = b[1]; _px(r, Color("3a3038") if b[3] else Color("1c181f")); _px(Rect2(r.position, Vector2(r.size.x, e)), Color("5a4a50") if b[3] else Color("241f27")); if b[0] == "listo": _marco(self, r, ORO)
	for b in botones(): var r: Rect2 = b[1]; _texto(self, Vector2(r.get_center().x, r.get_center().y - 6.5 * e), b[2], PAPEL if b[3] else Color(0.5, 0.47, 0.48, 0.6), 0.5)
	var pie: Array = quien.puesto(); var ab: float = botones()[-1][1].end.y + 3 * e
	if _aviso_t > 0.0: _texto(self, Vector2(g.get_center().x, g.position.y - 28 * e), _aviso, Color(0.98, 0.62, 0.46, clampf(_aviso_t * 3.0, 0, 1)), 0.5)
	elif pie: _texto(self, Vector2(g.position.x, g.position.y - 28 * e), "PUESTO: " + ", ".join(pie), APAGADO)
	if _t < 9.0 and ab + 11 * e < size.y: _texto(self, Vector2(g.get_center().x, ab), "ARRASTRÁ PARA ACOMODAR" if dedos else "LA CRUZ MUEVE, A LEVANTA Y APOYA" if palanca else "ARRASTRÁ CON EL MOUSE, O FLECHAS Y E", Color(APAGADO, clampf(9.0 - _t, 0, 1) * 0.8), 0.5)
	if size.y > size.x * 1.1: _texto(self, Vector2(size.x / 2, size.y * 0.06), "GIRÁ EL TELÉFONO", Color("ffe0a0"), 0.5)
func _cosa(en: CanvasItem, c: Dictionary, r: Rect2) -> void:
	var el := is_same(c, elegida); var q := r.grow(-1 * e); en.draw_rect(Rect2(q.position.round(), q.size.round()), Color("54432f") if el else Color("3b3540")); if nuevo and el: en.draw_rect(Rect2(q.position.round(), q.size.round()), Color(1.0, 0.8, 0.45, 0.10 + 0.10 * sin(_t * 5.0)))
	_dibujo(en, c.id, r, c.gira); _marco(en, q, ORO if el else Color("5c5360")); _cuantos(en, c, r)
func _dibuja_arrastre() -> void:
	if not abierta or not _arrastra or not _arrastra.movio: return
	var a := _arrastra; var c: Dictionary = a.c; var t := m.ocupa(c, a.gira); var p := _celda_destino(); var con := _pareja(); var g := grilla()
	if con: _marco(_encima, _de(con).grow(e), Color("8fe08a"), 2.0); var le: String = "JUNTAR" if con.id == c.id else ficha(c).usar; var lp := Vector2(_de(con).get_center().x, _de(con).end.y + 4 * e); var lw := (_ancho(le) + 8) * e; _encima.draw_rect(Rect2(lp - Vector2(lw / 2, e), Vector2(lw, 13 * e)), Color(0.05, 0.1, 0.05, 0.9)); _texto(_encima, lp, le, Color("b8f0b0"), 0.5)
	elif Rect2i(Vector2i.ZERO, Vector2i(m.ancho, 5)).intersects(Rect2i(p, t)):
		var va := m.entra(c, p, a.gira); var troca := not va and m.adentro(Rect2i(p, t)) and m.pisa(Rect2i(p, t), c).size() == 1; var co := Color(0.45, 0.9, 0.5, 0.34) if va else Color(0.95, 0.75, 0.35, 0.34) if troca else Color(0.95, 0.3, 0.25, 0.34)
		for y in t.y: for x in t.x: var q := p + Vector2i(x, y); if q.x >= 0 and q.y >= 0 and q.x < m.ancho and q.y < 5: _encima.draw_rect(Rect2(g.position + Vector2(q) * CELDA * e, Vector2.ONE * CELDA * e).grow(-0.5 * e), co)
	var r := Rect2(_esquina(), Vector2(t) * CELDA * e); _encima.draw_rect(Rect2(r.position + Vector2(3, 4) * e, r.size), Color(0, 0, 0, 0.35)); _encima.draw_rect(r, Color(0.33, 0.27, 0.2, 0.75)); _dibujo(_encima, c.id, r, a.gira); _marco(_encima, r, ORO); _cuantos(_encima, c, r)
