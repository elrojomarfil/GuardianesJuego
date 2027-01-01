class_name Iso6Hud
extends Control
## Las letras, la vida, la mira y los botones del teléfono. Todo en píxeles enteros.

var j: Node
var letra: Font
var e := 2.0 ## cuántos píxeles de pantalla mide uno del dibujo
var _dice: Array = []
var _dice_t := 0.0
var _cartel := ""
var _cartel_t := 0.0
var _ayuda := ""
var _ayuda_t := 0.0
var _muertes: Array = []

func _ready() -> void: set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; letra = load("res://iso_cap6/arte/letra.fnt")
func decir(l: Array) -> void: _dice = l.duplicate(); _dice_t = 0.0
func quien() -> String: return "" if _dice.is_empty() else String(_dice[0].who)
func hablando() -> bool: return not _dice.is_empty()
func sigue() -> bool:
	if _dice.is_empty() or _dice_t < 0.25: return false
	_dice.pop_front(); _dice_t = 0.0; return true
## Algo que se mira de cerca: el cuadro, o la Biblia abierta. Ocupa la pantalla hasta que lo dejen.
var foto_que := Callable()
var _foto: Texture2D
var _pagina: Dictionary = {}
var _foto_t := 0.0
func mostrar_foto(ruta: String, que: Callable) -> void: _foto = load(ruta); _pagina = {}; foto_que = que; _foto_t = 0.0; j.son.toca("papel", 0.5)
func mostrar_pagina(d: Dictionary, que: Callable) -> void: _pagina = d; foto_que = que; _foto_t = 0.0; j.son.toca("papel", 0.7)
func guarda_foto() -> void: if _foto_t > 0.8: var q := foto_que; foto_que = Callable(); q.call()
func _dibuja_foto() -> void:
	var a := clampf(_foto_t * 2.5, 0.0, 1.0); _px(0, 0, size.x, size.y, Color(0.02, 0.02, 0.04, 0.72 * a)); var baja := (1.0 - a) * 20 * e
	if _pagina: _dibuja_pagina(baja, a)
	else: var f := _foto; var k := maxf(1.0, floorf(minf(size.y * 0.72 / f.get_height(), size.x * 0.8 / f.get_width()))); var t := f.get_size() * k; _px((size.x - t.x) / 2 - 5 * e, (size.y - t.y) / 2 - 5 * e + baja, t.x + 10 * e, t.y + 10 * e, Color(0.42, 0.28, 0.12, a)); draw_texture_rect(f, Rect2(((size - t) / 2).round() + Vector2(0, baja), t), false, Color(1, 1, 1, a))
	if _foto_t > 1.4: _texto(Vector2(size.x / 2, size.y * 0.92), "TOCÁ PARA SEGUIR" if j.controles.dedos else "[A] SEGUIR" if j.controles.palanca else "[E] SEGUIR", Color("f2e6cc"))
## La Biblia del atril: dos páginas, y el versículo subrayado con lapicera.
func _dibuja_pagina(baja: float, a: float) -> void:
	var k := maxf(1.0, e - 1.0) if size.x < 330 * e else e; var w := 150.0 * k; var l := _renglones(_pagina.text, 126); var h := maxf(150.0, l.size() * 12.0 + 44) * k; var x := roundf(size.x / 2 - w); var y := roundf(size.y * 0.46 - h / 2 + baja)
	_px(x - 5 * k, y - 4 * k, w * 2 + 10 * k, h + 9 * k, Color(0.2, 0.08, 0.06, a)); _px(x, y, w * 2, h, Color(0.89, 0.83, 0.69, a)); _px(x + w - 5 * k, y, 5 * k, h, Color(0.7, 0.62, 0.48, a)); _px(x + w, y, 4 * k, h, Color(0.78, 0.7, 0.56, a))
	for i in int((h / k - 26) / 9): for q in [[12.0, 56.0], [76.0, 56.0]]: _px(x + q[0] * k, y + (14 + i * 9) * k, (q[1] - (i * 17 + int(q[0]) * 5) % 19) * k, 2 * k, Color(0.45, 0.38, 0.3, 0.55 * a))
	_tinta(Vector2(x + w + 14 * k, y + 8 * k), _pagina.who, Color(0.5, 0.14, 0.1, a), k)
	for i in l.size(): var p := Vector2(x + w + 14 * k, y + (26 + i * 12) * k); _tinta(p, l[i], Color(0.16, 0.11, 0.09, a), k); _px(p.x, p.y + 11 * k, _ancho(l[i]) * k, k, Color(0.12, 0.2, 0.62, 0.85 * a))
func _tinta(p: Vector2, s: String, c: Color, k: float) -> void: draw_set_transform(p.round(), 0, Vector2.ONE * k); draw_string(letra, Vector2(0, 9), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, c); draw_set_transform(Vector2.ZERO)
## Dos respuestas para elegir: [letrero, qué hace].
var menu: Array = []
var _cual := 0
func elige(l: Array) -> void: menu = l; _cual = 0
func mueve_menu() -> void: _cual = (_cual + 1) % menu.size(); j.son.toca("elige", 0.3)
func _caja_menu(i: int) -> Rect2: var w := 118 * e; return Rect2((size.x / 2 + (i * 2 - 1) * (w / 2 + 4 * e) - w / 2), size.y * 0.66, w, 22 * e)
func toca_menu(p: Vector2) -> void:
	if p.x >= 0.0:
		_cual = -1; for i in menu.size(): if _caja_menu(i).grow(4 * e).has_point(p): _cual = i
		if _cual < 0: _cual = 0; return
	var q: Callable = menu[_cual][1]; menu = []; j.son.toca("elige", 0.6); q.call()
func _dibuja_menu() -> void:
	for i in menu.size():
		var r := _caja_menu(i); _px(r.position.x, r.position.y, r.size.x, r.size.y, Color(0.06, 0.05, 0.09, 0.86)); _texto(r.get_center() - Vector2(0, 6 * e), menu[i][0], Color("f2e6cc"))
		if i == _cual and not j.controles.dedos: _px(r.position.x, r.position.y, 2 * e, r.size.y, Color("e0a850"))
## Lo que aguanta la puerta principal, de 0 a 1; menos de cero, no se muestra. techo: hasta dónde se puede recuperar.
var puerta := -1.0
var techo := 1.0
func _barra_puerta() -> void:
	var w := roundf(130 * e); var x := (size.x - w) / 2; var y := 19 * e; _texto(Vector2(size.x / 2, 6 * e), "PUERTA", Color("f0dcb0")); _px(x - e, y - e, w + 2 * e, 6 * e, Color(0.05, 0.04, 0.06, 0.8)); _px(x, y, w * techo, 4 * e, Color(0.42, 0.32, 0.2, 0.7)); _px(x, y, w * puerta, 4 * e, Color("d8a04a") if puerta > 0.3 or fmod(j.mundo.reloj, 0.5) > 0.25 else Color("d84a3c"))
## El título del capítulo, con la misma letra y el mismo titileo que los demás (scripts/hud.gd, _dibuja_capitulo).
var _cap_t := 99.0
var _cap := ["", []]
const BLOQUE := preload("res://fuentes/anton.woff2")
func capitulo(arriba: String, frases: Array) -> void: _cap = [arriba, frases]; _cap_t = 0.0
func titula() -> bool: return _cap_t < 5.2
func _capitulo() -> void:
	var a := minf(clampf(_cap_t / 1.2, 0.0, 1.0), clampf((5.4 - _cap_t) / 0.8, 0.0, 1.0)); if _cap_t > 1.6 and (_cap_t > 3.68 and _cap_t < 3.72 or _cap_t > 3.8 and _cap_t < 3.84): a *= 0.6
	_px(0, 0, size.x, size.y, Color(0.01, 0.01, 0.03, 0.25 * a))
	var k := size.y / 216.0; var y := size.y / 2.0 - 34.0 * k; _bloque(_cap[0], y - 10.0 * k, 15.0 * k, Color(0.82, 0.08, 0.11, a), (5.0 + 12.0 * maxf(0.0, 1.0 - _cap_t)) * k)
	for f in _cap[1]: _bloque(f, y + 32.0 * k, 41.0 * k * (1.0 + 0.15 * pow(maxf(0.0, 1.0 - _cap_t / 1.6), 3.0)), Color(0.89, 0.09, 0.12, a), 0.0); y += 38.0 * k
func _bloque(s: String, y: float, alto: float, c: Color, aire: float) -> void:
	var f := BLOQUE; var n := roundi(alto); var x0 := (size.x - f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, n).x - aire * (s.length() - 1)) / 2.0
	for paso: Array in [[0.0, Color(1, 0, 0, 0.1 * c.a), 9], [2.0, Color(0.17, 0, 0.01, c.a), 0], [0.0, c, 0]]:
		var x := x0; for l in s:
			if paso[2] > 0: draw_string_outline(f, Vector2(x, y), l, HORIZONTAL_ALIGNMENT_LEFT, -1, n, roundi(paso[2] * size.y / 216.0), paso[1])
			else: draw_string(f, Vector2(x, y + paso[0] * size.y / 216.0), l, HORIZONTAL_ALIGNMENT_LEFT, -1, n, paso[1])
			x += f.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, n).x + aire
func cartel(s: String) -> void: _cartel = s; _cartel_t = 3.6
func ayuda(s: String, cuanto := 6.0) -> void: _ayuda = s; _ayuda_t = cuanto

## Cuánto sospecha el que más la vio, de 0 a 1. El sueño (iso_sueno) no tiene a nadie.
func _cuanto_sospechan() -> float:
	var s := 0.0; if j.hay_sigilo(): for z: Iso6Poseido in j.poseidos: if z.vivo(): s = maxf(s, 1.0 if z.estado in ["alerta", "busca", "ataca", "agarra", "traspie"] else z.alerta)
	return s
func avanza(dt: float) -> void:
	_sospecha = move_toward(_sospecha, _cuanto_sospechan(), dt * 4.0); _cartel_t -= dt; _cap_t += dt; _ayuda_t -= dt; _dice_t += dt; _foto_t += dt
	if hablando() and _dice_t > 1.6 + _dice[0].text.length() * 0.055: _dice.pop_front(); _dice_t = 0.0
	queue_redraw()

func _ancho(s: String) -> float: return letra.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
func _texto(p: Vector2, s: String, c := Color("f2e6cc"), medio := true, k := 0.0) -> void: ## p, en píxeles de pantalla
	k = k if k > 0.0 else e; var w := _ancho(s) * k; var q := (p - Vector2(w / 2 if medio else 0.0, 0)).round(); draw_set_transform(q, 0, Vector2.ONE * k)
	draw_string(letra, Vector2(1, 10), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.05, 0.03, 0.05, 0.85 * c.a)); draw_string(letra, Vector2(0, 9), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, c); draw_set_transform(Vector2.ZERO)
func _px(x: float, y: float, w: float, h: float, c: Color) -> void: draw_rect(Rect2(Vector2(x, y).round(), Vector2(w, h).round()), c)
func _renglones(s: String, w: float) -> Array:
	var l := [""]
	for p in s.split(" "):
		if _ancho(l[-1] + " " + p) > w and l[-1] != "": l.append(p)
		else: l[-1] = (l[-1] + " " + p).strip_edges()
	return l

const CORAZON := ["0110110", "1111111", "1111111", "0111110", "0011100", "0001000"]
func _draw() -> void:
	if not j.josefa or j.titulo > 0.0: _titulo(); return
	var T: Iso6Josefa = j.josefa; var m := 8.0 * e
	for i in Iso6Ajustes.VIDAS: for y in 6: for x in 7: if CORAZON[y][x] == "1": _px(m + (i * 9 + x) * e, m + y * e, e, e, (Color("d84a3c") if y < 3 else Color("a82e2a")) if i < T.vida else Color(0.12, 0.08, 0.1, 0.7))
	_las_armas(T, m); if j.hay_sigilo() and not j.historia.quieta(): _el_ojo(m, caja_arma().end.y + 4 * e)
	var c_: Iso6Companero = j.historia.a_cuidar(); if c_ != null: var x0 := m + (Iso6Ajustes.VIDAS * 9 + 8) * e; _texto(Vector2(x0, m - 3 * e), "ESPE", Color("9fd0d8"), false); x0 += _ancho("ESPE ") * e; for i in Iso6Ajustes.ESPE_VIDAS: for y in 6: for x in 7: if CORAZON[y][x] == "1": _px(x0 + (i * 9 + x) * e, m + y * e, e, e, (Color("5ab0c0") if y < 3 else Color("3a8494")) if i < c_.vida else Color(0.12, 0.08, 0.1, 0.7))
	if T.estado == "agarrado":
		var p: Vector2 = j.en_pantalla(T.position + Vector3(0, 2.2, 0)); var w := 34 * e; _px(p.x - w / 2, p.y, w, 4 * e, Color(0.08, 0.05, 0.08, 0.8)); _px(p.x - w / 2 + e, p.y + e, (w - 2 * e) * T.zafa, 2 * e, Color("e8c060")); _texto(p - Vector2(0, 14 * e), "¡ZAFATE!" , Color("ffe0a0"))
	elif T.apunta:
		var h: Vector3 = T.position + Vector3(T.mira.x, 0, T.mira.y) * j.mira_lejos + Vector3(0, 1.1, 0); var c: Vector2 = j.en_pantalla(h).round(); var r: float = (2.0 + tan(deg_to_rad(T.abre)) * j.mira_lejos * Iso6Ajustes.PPM * 0.55) * e; r = roundf(r / e) * e; var k := Color("f4ecd8") if T.quedan() > 0 else Color("e06a50")
		for q: Vector2 in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]: var a := c + q * r; var t := Vector2(4 if q.x else 1, 4 if q.y else 1) * e; _px(a.x - t.x / 2 - e, a.y - t.y / 2 - e, t.x + 2 * e, t.y + 2 * e, Color(0.08, 0.05, 0.05, 0.55)); _px(a.x - t.x / 2, a.y - t.y / 2, t.x, t.y, k)
		_px(c.x - e / 2, c.y - e / 2, e, e, k)
	if j.accion_texto() != "" and not j.controles.dedos and not hablando():
		var p: Vector2 = j.en_pantalla(j.accion_donde())
		_texto(p, ("[A] " if j.controles.palanca else "[E] ") + j.accion_texto())
	if _cartel_t > 0.0: var a := clampf(minf(_cartel_t, 3.6 - _cartel_t) * 2.5, 0, 1); _px(0, size.y * 0.17 - 5 * e, size.x, 20 * e, Color(0.04, 0.03, 0.05, 0.5 * a)); _texto(Vector2(size.x / 2, size.y * 0.17), _cartel, Color(0.96, 0.9, 0.78, a))
	if _ayuda_t > 0.0 and not hablando():
		var l := _renglones(_ayuda, size.x * (0.44 if j.controles.dedos else 0.8) / e); var y0 := size.y * (0.29 if j.controles.dedos else 0.88) - (l.size() - 1) * 11 * e
		for i in l.size(): _texto(Vector2(size.x / 2, y0 + i * 11 * e), l[i], Color(1, 0.93, 0.76, clampf(_ayuda_t * 2, 0, 1)))
	if hablando():
		var d: Dictionary = _dice[0]; var l := _renglones(d.text, minf(size.x * 0.52 / e, 250)); var w := 0.0; for s in l: w = maxf(w, _ancho(s))
		w = maxf(w, _ancho(d.who)) * e; var y := size.y * 0.74 - l.size() * 11 * e; var x := size.x / 2 - w / 2; _px(x - 6 * e, y - 5 * e, w + 12 * e, (l.size() * 11 + 18) * e, Color(0.05, 0.04, 0.07, 0.78)); _texto(Vector2(x, y - e), d.who, Color("e0a850"), false); var n := int(_dice_t * 48)
		for i in l.size(): if n > 0: _texto(Vector2(x, y + (i + 1) * 11 * e), l[i].left(n), Color("f2e6cc"), false); n -= l[i].length()
	if not j.historia.quieta() and j.acaba <= 0.0: _signos(); if j._paso_zoom > 0.5: _vienen()
	if j.controles.dedos and not titula(): _tactil()
	if size.y > size.x * 1.1: _texto(Vector2(size.x / 2, size.y * 0.1), "GIRÁ EL TELÉFONO", Color("ffe0a0"))
	if puerta >= 0.0 and j.acaba <= 0.0: _barra_puerta()
	_lo_que_dicen()
	if foto_que.is_valid(): _dibuja_foto()
	if menu and not hablando(): _dibuja_menu()
	if _cap_t < 5.4: _capitulo()
	if j.pausado: _px(0, 0, size.x, size.y, Color(0, 0, 0, 0.6)); _texto(size / 2 - Vector2(0, 14 * e), "PAUSA"); _texto(size / 2 + Vector2(0, 4 * e), "tocá para seguir" if j.controles.dedos else "tocá una tecla para seguir", Color("c8d4e4"))
	if j.acaba > 0.0 and j.adentro: _px(0, 0, size.x, size.y, Color(0, 0, 0, j.acaba))
	elif j.acaba > 0.0: _px(0, 0, size.x, size.y, Color(0.02, 0.02, 0.05, minf(0.45, j.acaba * 0.6))); _texto(Vector2(size.x / 2, size.y * 0.1), j.historia.remate, Color(1.0, 0.88, 0.63, j.acaba), true, e * 2); _texto(Vector2(size.x / 2, size.y * 0.21), "HASTA ACÁ LLEGA LA MUESTRA. TOCÁ PARA VOLVER AL MENÚ", Color(0.95, 0.9, 0.8, j.acaba))

## Las frases cortas de los que pelean solos (los voluntarios del Cap. 7), arriba de cada uno.
func _lo_que_dicen() -> void:
	if hablando() or j.pausado: return
	for o in j.historia.amigos:
		if not "dicho" in o or o.dicho_t <= 0.0 or not o.visible: continue
		var p: Vector2 = j.en_pantalla(o.position + Vector3(0, 2.15, 0)); var w := _ancho(o.dicho) * e; p.x = clampf(p.x, w / 2 + 6 * e, size.x - w / 2 - 6 * e); p.y = clampf(p.y - 12 * e, 48 * e, size.y - 24 * e); var a := clampf(o.dicho_t * 3.0, 0.0, 1.0)
		_px(p.x - w / 2 - 4 * e, p.y - e, w + 8 * e, 14 * e, Color(0.05, 0.04, 0.07, 0.72 * a)); _texto(p, o.dicho, Color(0.95, 0.9, 0.8, a))

const PISTOLA := ["############.", "#############", "############.", ".###.#.......", ".###.........", ".###........."]
const REVOLVER := ["..##########", ".###########", ".####.......", "####........", "###.........", "##.........."]
const CRUZ := ["..###..", "..###..", "#######", "#######", "..###..", "..###.."]
func _icono(q: Array, p: Vector2, c: Color) -> void: for y in q.size(): for x in q[y].length(): if q[y][x] == "#": _px(p.x + x * e, p.y + y * e, e, e, c)
## Donde se ve qué arma lleva; se toca para cambiar.
func caja_arma() -> Rect2: return Rect2(5 * e, 17 * e, 58 * e, (26 if j.josefa.pistola else 13) * e)
func _las_armas(T: Iso6Josefa, m: float) -> void:
	var c := caja_arma(); _px(c.position.x, c.position.y, c.size.x, c.size.y, Color(0.06, 0.05, 0.09, 0.55)); var si := Color("f0dcb0"); var no := Color(0.6, 0.58, 0.62, 0.55)
	var n := c.position.y + 1 * e
	if T.pistola: _px(c.position.x, c.position.y + (13 * e if T.con_revolver else 0.0), 2 * e, 13 * e, Color("e0a850")); _icono(PISTOLA, Vector2(m + e, n + 3 * e), si if not T.con_revolver else no); _texto(Vector2(m + 18 * e, n - e), "%d·%d" % [T.cargada, T.balas], si if not T.con_revolver else no, false); n += 13 * e
	_icono(REVOLVER, Vector2(m + e, n + 3 * e), si if T.con_revolver else no); _texto(Vector2(m + 18 * e, n - e), "%d·%d" % [T.tambor, T.balas38], si if T.con_revolver else no, false)
	if T.botiquin > 0: _icono(CRUZ, Vector2(c.end.x + 5 * e, c.position.y + 4 * e), Color("7ac88a")); _texto(Vector2(c.end.x + 14 * e, c.position.y + e), str(T.botiquin), Color("7ac88a"), false)

## El ojo dice si la están por ver; al lado, arriba cuánto la vieron y abajo cuánta luz le da. El dibujo es el de iso_sigilo/scripts/hud.gd.
var _sospecha := 0.0
func _el_ojo(m: float, y: float) -> void:
	var k := Color("ff6a4a") if _sospecha > 0.95 else Color("ffd24a") if _sospecha > 0.08 else Color("b8c4d8"); var o: Array = IsoSHud.OJO[2 if _sospecha > 0.95 else 1 if _sospecha > 0.08 else 0]; var x := m + 15 * e; _px(5 * e, y - 2 * e, 58 * e, 12 * e, Color(0.06, 0.05, 0.09, 0.55))
	for b in o.size(): for a in o[b].length(): if o[b][a] == "#": _px(m + a * e, y + (1 + b) * e, e, e, k)
	_px(x, y + 2 * e, 36 * e, 2 * e, Color(0.2, 0.2, 0.28, 0.9)); _px(x, y + 2 * e, 36 * e * clampf(_sospecha, 0, 1), 2 * e, k)
	for i in 6: _px(x + i * 6 * e, y + 6 * e, 5 * e, 2 * e, Color("f0dcb0") if i < roundi(j.luz_de_tomero * 6.0) else Color(0.2, 0.2, 0.28, 0.9))

func _aro(c: Vector2, r: float, lleno := 0.10) -> void: draw_circle(c, r, Color(0.10, 0.07, 0.08, 0.30)); draw_circle(c, r, Color(1, 0.96, 0.86, lleno)); draw_arc(c, r, 0, TAU, 48, Color(1, 0.96, 0.86, 0.5), maxf(1.5, e * 0.7), true)
func _lupa(c: Vector2, r: float) -> void: ## con un más si se puede acercar, con un menos si ya está en la más cercana; los puntos dicen en cuál de las tres está
	var k := Color("f2e6cc"); var w := maxf(1.5, r * 0.13); var o := c - Vector2(r, r) * 0.14; draw_arc(o, r * 0.42, 0, TAU, 24, k, w, true); draw_line(o + Vector2(0.3, 0.3) * r, c + Vector2(0.48, 0.48) * r, k, w * 1.5, true); draw_line(o - Vector2(r * 0.2, 0), o + Vector2(r * 0.2, 0), k, w)
	for i in 3: draw_circle(c + Vector2((i - 1) * 0.42, 1.32) * r, r * (0.13 if i == j.vista else 0.08), Color(k, 1.0 if i == j.vista else 0.5))
	if j.vista < 2: draw_line(o - Vector2(0, r * 0.2), o + Vector2(0, r * 0.2), k, w)
const SIGNOS := {"!": ["11111", "11111", "11111", "01110", "01110", "01110", "00000", "01110", "01110"], "?": ["0111110", "1111111", "1100011", "0000111", "0011110", "0011000", "0000000", "0011100", "0011100"]}
const TINTA := {"!": Color("ff4a30"), "?": Color("ffd24a")}
## Un signo en pixel art. u: el tamaño de cada píxel. p: el pie, en el medio.
func _signo(que: String, p: Vector2, u: float) -> void:
	var g: Array = SIGNOS[que]; var w: int = g[0].length(); var o := (p - Vector2(w * u / 2, g.size() * u)).round()
	for borde in [true, false]: for y in g.size(): for x in w: if g[y][x] == "1":
		if borde: draw_rect(Rect2(o + Vector2(x - 1, y - 1) * u, Vector2(3, 3) * u), Color(0.09, 0.04, 0.05, 0.9))
		else: draw_rect(Rect2(o + Vector2(x, y) * u, Vector2(u, u)), TINTA[que].lightened(0.35) if y < 2 else TINTA[que])
func _signos() -> void:
	var u := maxf(2.0, roundf(j._base * 1.3)) # apenas más grandes que el dibujo (Cris los pidió más chicos), y con la lupa no crecen
	for z: Iso6Poseido in j.poseidos:
		var s := z.signo(); if s == "" or z.pos.distance_to(j.josefa.pos) > 26.0: continue
		var k := z.desde_el_signo(); var salta := sin(clampf(k / 0.22, 0.0, 1.0) * PI) * 5.0 # el "!" pega un saltito
		_signo(s, j.en_pantalla(z.position + Vector3(0, 2.15, 0)) - Vector2(0, roundf(salta) * u), u)
## De cerca se ve menos: los que lo oyeron (amarillo) o lo vieron (rojo) y están fuera de la pantalla se marcan en el borde.
func _vienen() -> void:
	var l: Array = j.poseidos.filter(func(z): return z.vivo() and (not z.manso() or z.signo() != "")); l.sort_custom(func(a, b): return a.pos.distance_to(j.josefa.pos) < b.pos.distance_to(j.josefa.pos))
	for z: Iso6Poseido in l.slice(0, 5):
		if not z.vivo() or z.manso() and z.signo() == "" or z.pos.distance_to(j.josefa.pos) > 15.0: continue
		var p: Vector2 = j.en_pantalla(z.position + Vector3(0, 1.0, 0)); if Rect2(Vector2.ZERO, size).grow(-4 * e).has_point(p): continue
		var d := (p - size / 2).normalized(); var m := size / 2 - Vector2(17, 17) * e; var q := size / 2 + d * minf(m.x / maxf(absf(d.x), 0.001), m.y / maxf(absf(d.y), 0.001)); var n := d.orthogonal() * 3.6 * e
		draw_colored_polygon(PackedVector2Array([q + d * 13 * e, q + n * 1.4, q - n * 1.4]), Color(0.08, 0.04, 0.05, 0.7)); draw_colored_polygon(PackedVector2Array([q + d * 10 * e, q + n * 0.9, q - n * 0.9]), TINTA["?" if z.signo() == "?" else "!"]); _signo("?" if z.signo() == "?" else "!", q - d * 14 * e + Vector2(0, 5 * e), maxf(1.0, e - 1.0))
func _tactil() -> void:
	var k: Iso6Controles = j.controles; var r := k.radio(); var c := k._izq0 if k._izq >= 0 else k.lugar_palanca(); _aro(c, r, 0.05); _aro(c + ((k._izq1 - k._izq0).limit_length(r) if k._izq >= 0 else Vector2.ZERO), r * 0.42, 0.22)
	var f := maxf(1.0, e - 1.0 if e > 3.0 else e)
	for b in k.botones(): _aro(b[1], b[2], 0.24 if k._botones.has(b[0]) else 0.10); _texto(b[1] - Vector2(0, 5 * f), b[3], Color("f2e6cc"), true, f); if b[0] == "lupa": _lupa(b[1], b[2])
	if j.puede_ahorcar() and not j.apuntando: draw_arc(k.lugar_tiro(), k.medida() * 0.115, 0, TAU, 48, Color("ff6a4a"), maxf(2.0, e * 1.5), true)

func _titulo() -> void:
	var a := clampf(j.titulo, 0, 1); _px(0, 0, size.x, size.y, Color(0.02, 0.02, 0.05, 0.42 * a)); var g := e * (3 if size.x > 420 * e else 2); _texto(Vector2(size.x / 2, size.y * 0.24), "MATEO 27:52-53", Color(1, 0.9, 0.7, a), true, g); _texto(Vector2(size.x / 2, size.y * 0.24 + 13 * g), "CAP. 6, MUESTRA EN VISTA ISOMÉTRICA", Color(0.95, 0.9, 0.8, a))
	if not j.hud: return
	var o: Array = j.opciones(); for i in o.size(): var q: Rect2 = o[i]; _px(q.position.x, q.position.y, q.size.x, q.size.y, Color(0.05, 0.03, 0.05, 0.62 * a)); if i == j.elegido and not j.controles.dedos: _px(q.position.x, q.position.y, 2 * e, q.size.y, Color(0.92, 0.7, 0.34, a))
	for i in o.size(): _texto(Vector2(o[i].get_center().x, o[i].position.y + 2 * e), j.DESDE[i][0], Color(1, 0.93, 0.76, a))
