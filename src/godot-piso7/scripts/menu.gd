class_name Menu
extends Control
## Las letras de la portada: primero TOCÁ PARA EMPEZAR sobre negro (ese toque prende el sonido), después TEOREMA con CONTINUAR, NUEVA PARTIDA y
## CAPÍTULOS, que despliega la lista. Con el teclado o el mouse la cámara se adelanta al lugar del capítulo elegido (ver portada.gd).

signal empezo ## el primer toque
signal eligio(que: String, capitulo: int) ## "nueva", "continuar", "cama" o "capitulo"
signal mira(capitulo: int) ## el que está elegido en la lista, o 0
signal abre_lista ## se abrió CAPÍTULOS
signal salteo ## un toque mientras la cámara viaja

const CAPITULOS := ["UN GRITO EN LA NOCHE", "EL VIAJE", "MIEDO A LA OSCURIDAD", "UNA PEQUEÑA ESPERANZA", "CAMPAMENTO GAMBARTE", "MATEO 27:52-53", "EL ENCUENTRO", "OCHO DÍAS", "LA NIEVE", "EN BLANCO", "LA NAVE"]
const TUNUYAN := "PARA QUE NOS ENCUENTREN" ## la misión escondida: hasta que se la descubre, en la lista dice ???
const MAPA := "Mapa: OpenStreetMap" ## openstreetmap.org/copyright
const ROJO := Color8(176, 18, 26)
const VIVO := Color8(255, 42, 42)

var abierto := false
var tapado := true ## todavía no tocó la pantalla negra del principio
var puede_continuar := ""
var de_las_camas := [] ## las partidas guardadas durmiendo, cada una como un renglón de items()
var hud: Hud
var hasta := CAPITULOS.size() ## cuántos se muestran: con ?costado, hasta el 7
var descubierta := false ## ya estuvo en Tunuyán
var _lista := "main"
var _sel := 0
var _t := 0.0
var _sale := -1.0 ## hace cuánto eligió
var _abre := -9.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func abrir() -> void:
	abierto = true
	visible = true
	_lista = "main"
	_sel = 0
	_sale = -1.0
	_t = 0.0

func cerrar() -> void:
	abierto = false
	visible = false

## Ya eligió: las letras se van.
func eligiendo() -> bool:
	return _sale >= 0.0

## [texto, renglón chico de arriba (en la lista, el número que va adelante), acción, capítulo]
func items() -> Array:
	if _lista == "main":
		var l := [["NUEVA PARTIDA", "", "nueva", 1], ["CAPÍTULOS", "", "caps", 0]]
		l = de_las_camas + l
		if puede_continuar != "":
			l.push_front(["CONTINUAR", puede_continuar, "continuar", 0])
		return l
	var c := []
	for i in hasta:
		c.append([CAPITULOS[i], str(i + 1), "capitulo", i + 1])
		if i == 1: # entre el 2 y el 3, sin número
			c.append([TUNUYAN, "·", "capitulo", Tunuyan.CAPITULO] if descubierta else ["???", "·", "nada", 0])
	c.append(["‹ VOLVER", "", "volver", 0])
	return c

func _letra(q: Array) -> float:
	if _lista == "main":
		return minf(size.x * 0.07, size.y * 0.12) * [1.0, 0.8, 0.64][de_las_camas.size()] # con más renglones, que no toque el título
	return minf(size.x * 0.034, size.y * 0.06) if q[2] == "volver" else minf(size.x * 0.036, size.y * 0.076) # que entren dos columnas

## Cuántos renglones de la lista van en la primera columna: hasta el 6, con la misión escondida.
func _primera() -> int:
	return items().find_custom(func(q: Array) -> bool: return q[3] == 6) + 1

func _alto(q: Array) -> float:
	return _letra(q) * 1.18 + (9.0 if q[1] != "" and _lista == "main" else 0.0)

## Cuánto se corre el nombre para dejarle lugar al número.
func _sangria(q: Array) -> float:
	return 12.0 if q[2] in ["capitulo", "nada"] else 0.0

## Dónde va cada renglón: los del principio, de abajo para arriba; los capítulos, en dos columnas.
func cajas() -> Array[Rect2]:
	var l := items()
	var r: Array[Rect2] = []
	if _lista != "main":
		var n := _primera()
		var paso := size.y * 0.1
		for i in l.size():
			var w := Hud.BLOQUE.get_string_size(l[i][0], HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(_letra(l[i]))).x
			r.append(Rect2(size.x * (0.04 if i < n else 0.52), size.y * 0.2 + (i if i < n else i - n) * paso, w + _letra(l[i]) * 1.4 + _sangria(l[i]), _alto(l[i])))
		return r
	var y := size.y * 0.91
	for i in range(l.size() - 1, -1, -1):
		var h := _alto(l[i])
		y -= h
		var w := Hud.BLOQUE.get_string_size(l[i][0], HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(_letra(l[i]))).x
		r.push_front(Rect2(size.x * 0.04, y, w + _letra(l[i]) * 1.4 + _sangria(l[i]), h))
		y -= size.y * 0.012
	return r

func _elige(i: int) -> void:
	var q: Array = items()[i]
	_sel = i
	if q[2] == "nada":
		hud.pieza.sonido.toca("puerta-cerrada")
		return
	hud.pieza.sonido.toca("elige")
	match q[2]:
		"caps":
			_lista = "caps"
			_sel = 0
			_abre = _t
			abre_lista.emit()
		"volver":
			_vuelve()
		_:
			_sale = 0.0
			eligio.emit(q[2], q[3])

func _vuelve() -> void:
	_lista = "main"
	_sel = items().size() - 1
	_abre = _t
	mira.emit(0)

func _marca(i: int) -> void:
	if i == _sel:
		return
	_sel = i
	hud.pieza.sonido.toca("elige")
	mira.emit(int(items()[i][3]) if _lista == "caps" else 0)

func _en(p: Vector2) -> int:
	var r := cajas()
	for i in r.size():
		if r[i].grow_individual(8, 1, 8, 1).has_point(p):
			return i
	return -1

func _input(e: InputEvent) -> void:
	if not abierto:
		return
	var toque: bool = e is InputEventScreenTouch and e.pressed or e is InputEventMouseButton and e.pressed and not hud.tactil
	var tecla: Key = e.physical_keycode if e is InputEventKey and e.pressed and not e.echo else KEY_NONE
	if tapado:
		if toque or tecla not in [KEY_NONE, KEY_ESCAPE, KEY_TAB, KEY_SHIFT, KEY_CTRL, KEY_ALT, KEY_META]:
			tapado = false
			_t = 0.0
			empezo.emit()
		return
	if _sale >= 0.0:
		if (toque or tecla != KEY_NONE) and _sale > 0.25:
			salteo.emit()
		return
	if toque:
		var i := _en(e.position)
		if i >= 0 and _t > 0.4:
			_elige(i)
	elif e is InputEventMouseMotion and not hud.tactil:
		if _en(e.position) >= 0:
			_marca(_en(e.position))
	elif tecla in [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8, KEY_9, KEY_KP_1, KEY_KP_2, KEY_KP_3, KEY_KP_4, KEY_KP_5, KEY_KP_6, KEY_KP_7, KEY_KP_8, KEY_KP_9]:
		var n := tecla - (KEY_1 if tecla <= KEY_9 else KEY_KP_1) + 1
		if n > hasta:
			return
		_lista = "caps"
		_elige(items().find_custom(func(q: Array) -> bool: return q[2] == "capitulo" and q[3] == n))
	elif tecla in [KEY_UP, KEY_W]:
		_marca(posmod(_sel - 1, items().size()))
	elif tecla in [KEY_DOWN, KEY_S]:
		_marca(posmod(_sel + 1, items().size()))
	elif _lista == "caps" and (tecla in [KEY_RIGHT, KEY_D] or tecla in [KEY_LEFT, KEY_A] and _sel >= _primera()): # a la otra columna
		var n := _primera()
		_marca(mini(_sel + n, items().size() - 1) if _sel < n else mini(_sel - n, n - 1) if tecla in [KEY_LEFT, KEY_A] else _sel)
	elif tecla in [KEY_ENTER, KEY_SPACE, KEY_Z, KEY_RIGHT]:
		_elige(_sel)
	elif tecla in [KEY_ESCAPE, KEY_BACKSPACE, KEY_X, KEY_LEFT] and _lista == "caps":
		hud.pieza.sonido.toca("elige")
		_vuelve()

func _process(dt: float) -> void:
	if not abierto:
		return
	_t += dt
	if _sale >= 0.0:
		_sale += dt
	queue_redraw()

# ---------- dibujo ----------

func _bloque(s: String, x: float, base: float, alto: float, c: Color, brillo: float, aire := 0.0) -> void:
	var f := Hud.BLOQUE
	var a := roundi(alto)
	for paso: Array in [[Vector2.ZERO, Color(1, 0, 0, 0.05 * brillo * c.a), roundi(alto * 0.34)], [Vector2.ZERO, Color(1, 0, 0, 0.09 * brillo * c.a), roundi(alto * 0.16)], [Vector2(0, alto * 0.05), Color(0.23, 0, 0.02, c.a), 0], [Vector2.ZERO, c, 0]]:
		var px := x
		for i in s.length():
			var p := Vector2(px, base) + (paso[0] as Vector2)
			if paso[2] > 0:
				draw_string_outline(f, p, s[i], HORIZONTAL_ALIGNMENT_LEFT, -1, a, paso[2], paso[1])
			else:
				draw_string(f, p, s[i], HORIZONTAL_ALIGNMENT_LEFT, -1, a, paso[1])
			px += f.get_string_size(s[i], HORIZONTAL_ALIGNMENT_LEFT, -1, a).x + aire

func _draw() -> void:
	var titulo := minf(size.x * 0.124, size.y * 0.23)
	var aire := titulo * 0.06
	if tapado:
		draw_rect(Rect2(Vector2.ZERO, size), Color.BLACK)
		var w := aire * 6.0
		for q in "TEOREMA":
			w += Hud.BLOQUE.get_string_size(q, HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(titulo)).x
		_bloque("TEOREMA", (size.x - w) / 2.0, size.y * 0.52, titulo, Color8(227, 22, 30, 255), 1.0, aire)
		var s := "TOCÁ PARA EMPEZAR" if hud.tactil else "TOCÁ UNA TECLA PARA EMPEZAR"
		hud.texto(self, s, (size.x - hud.mide(s)) / 2.0, size.y * 0.66, Color(0.96, 0.89, 0.8, 0.55 + 0.45 * sin(_t * 3.0)))
		return
	var ve := clampf(1.0 - _sale / 0.55, 0.0, 1.0) if _sale >= 0.0 else 1.0
	for q: Array in [[0.0, 0.62, 0.26, 0.34], [0.26, 0.34, 0.48, 0.0]] if _lista == "main" else [[0.0, 0.66, 0.55, 0.5], [0.55, 0.5, 1.0, 0.18]]: # el velo de la izquierda, para que se lean las letras
		var a := Color(0.024, 0.027, 0.063, q[1] * ve)
		var b := Color(0.024, 0.027, 0.063, q[3] * ve)
		draw_polygon([Vector2(size.x * q[0], 0), Vector2(size.x * q[2], 0), Vector2(size.x * q[2], size.y), Vector2(size.x * q[0], size.y)], [a, b, b, a])
	if _t < 1.0: # el negro del principio se va
		draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 1.0 - _t))
	var entra := clampf((_t - 0.2) / 1.6, 0.0, 1.0)
	var tic := fmod(_t, 7.0) # titila como un cartel
	var luz := 0.6 if _t > 2.0 and (tic > 6.62 and tic < 6.67 or tic > 6.76 and tic < 6.81) else 1.0
	if _lista != "main": # se achica para que entren todos los capítulos
		titulo *= 0.36
		aire *= 0.36
	_bloque("TEOREMA", size.x * (0.04 if _lista == "main" else 0.052), size.y * 0.03 + titulo * 0.98, titulo, Color(0.89, 0.086, 0.118, entra * ve * luz), 1.0, aire)
	var l := items()
	var r := cajas()
	for i in l.size():
		var a := clampf((_t - (_abre if _abre > 0.0 else 0.5) - i * 0.05) / 0.35, 0.0, 1.0) * ve
		var on := i == _sel
		var alto := _letra(l[i])
		var x := r[i].position.x + (alto * 0.25 if on else 0.0) - (1.0 - a) * 6.0 * ve
		if on:
			draw_rect(Rect2(x, r[i].position.y, maxf(1.5, alto * 0.12), r[i].size.y), Color(VIVO, a))
		if l[i][1] != "":
			hud.texto(self, l[i][1], x + alto * 0.6 + 1.0 - (4.0 if l[i][1].length() > 1 and _lista != "main" else 0.0), r[i].position.y - 1.0 if _lista == "main" else r[i].get_center().y - 7.0, Color(0.94, 0.85, 0.78, a))
		_bloque(l[i][0], x + alto * 0.6 + _sangria(l[i]), r[i].end.y - alto * 0.16, alto, Color(VIVO if on else ROJO, a), 1.0 if on else 0.0, alto * 0.03)
	hud.texto(self, "tocá para elegir" if hud.tactil else "▲ ▼ elegir · Enter aceptar · Esc volver · 1 a %d" % mini(hasta, 9), size.x * 0.046, size.y * 0.935, Color(0.96, 0.89, 0.8, 0.9 * ve * entra))
	if _lista == "main": # lo pide la licencia del mapa (herramientas/ciudad.py)
		hud.texto(self, MAPA, size.x * 0.97 - hud.mide(MAPA), size.y * 0.935, Color(0.96, 0.89, 0.8, 0.6 * ve * entra))
