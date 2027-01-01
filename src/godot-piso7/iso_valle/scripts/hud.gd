## 
class_name IsoVHud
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

func _ready() -> void: set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; letra = load("res://iso_valle/arte/letra.fnt")
func decir(l: Array) -> void: _dice = l.map(func(q): return {"who": "TOMERO", "text": q} if q is String else q); _dice_t = 0.0
## Una vista de frente (la cordillera, la cabina): tapa todo mientras dura.
var vista: Texture2D
var _vista_b: Texture2D
var _vista_c: Array = []
var vista_t := 0.0
var _vista_dura := 0.0
var _vista_corre := 0.0
## a: el dibujo; b: el mismo con el refucilo; luego: en qué se va convirtiendo.
func mira(a: String, b: String, dura: float, luego: Array = []) -> void: vista = _dibujo(a); _vista_b = _dibujo(b) if b else null; _vista_c = luego.map(_dibujo); vista_t = 0.0; _vista_dura = dura
var _guardados := {}
func _dibujo(n: String) -> Texture2D:
	if not _guardados.has(n): _guardados[n] = load("res://iso_valle/arte/vistas/%s.png" % n)
	return _guardados[n]
func mirando() -> bool: return vista != null
func _vista() -> void:
	var a := clampf(minf(vista_t / 0.7, (_vista_dura - vista_t) / 0.6), 0.0, 1.0); _px(0, 0, size.x, size.y, Color(0.02, 0.02, 0.04, a)); var k := maxf(size.y / 216.0, size.x / 540.0); var s := Vector2(540, 216) * k; var o := (size - s) / 2.0; if s.x > size.x + 4.0: o.x = lerpf(0.0, size.x - s.x, 0.62 + 0.3 * smoothstep(0.0, _vista_dura, vista_t))
	draw_texture_rect(vista, Rect2(o, s), false, Color(1, 1, 1, a)); var n := _vista_c.size(); if n > 0: var p := clampf((vista_t - 0.8) / (_vista_dura - 2.0), 0.0, 1.0) * n; for i in n: if p > i: draw_texture_rect(_vista_c[i], Rect2(o, s), false, Color(1, 1, 1, a * clampf(p - i, 0.0, 1.0)))
	if _vista_b and (fmod(vista_t, 3.1) > 2.2 and fmod(vista_t, 0.21) > 0.09): draw_texture_rect(_vista_b, Rect2(o, s), false, Color(1, 1, 1, a * (1.0 - (fmod(vista_t, 3.1) - 2.2))))
	_px(0, 0, size.x, size.y * 0.07 * a, Color.BLACK); _px(0, size.y * (1.0 - 0.07 * a), size.x, size.y, Color.BLACK)
## La cabina: lo de afuera, el avión, el tablero según lo que esté prendido, y lo que se mueve.
var _ko := Vector2.ZERO
var _kk := 1.0
func al_dibujo(p: Vector2) -> Vector2: return (p - _ko) / _kk
func _cabina(c: IsoVCabina) -> void:
	_kk = maxf(size.y / 216.0, size.x / 540.0); _ko = (size - Vector2(540, 216) * _kk) / 2.0; if size.x > size.y * 1.2: _ko.y = size.y - 216.0 * _kk
	var pista := c.fase not in ["arranque", "anda"]; var fuera := _dibujo("afuera-pista" if pista else "afuera-arranque"); var tr := roundf(sin(c.t * 31.0) * 0.6) if c.motor else 0.0
	if not pista: draw_texture_rect(fuera, Rect2(_ko + Vector2(0, tr) * _kk, Vector2(540, 216) * _kk), false)
	else: # al torcer la trompa, lo de cerca se corre más que la cordillera
		var y := 0
		while y < 216:
			var h := 112 if y == 0 else 4; var x := roundf(c.corrida * (0.4 if y < 112 else 0.4 + (y - 112) / 104.0 * 1.7)); draw_texture_rect_region(fuera, Rect2(_ko + Vector2(x, y + tr) * _kk, Vector2(540, h) * _kk), Rect2(0, y, 540, h))
			if x > 0: draw_texture_rect_region(fuera, Rect2(_ko + Vector2(0, y + tr) * _kk, Vector2(x, h) * _kk), Rect2(540 - x, y, x, h))
			elif x < 0: draw_texture_rect_region(fuera, Rect2(_ko + Vector2(540 + x, y + tr) * _kk, Vector2(-x, h) * _kk), Rect2(0, y, -x, h))
			y += h
	var H := _ko + Vector2(270, 119) * _kk # la hélice
	if c.motor: for i in 5: draw_arc(H, (20.0 + i * 11.0) * _kk, PI + 0.1, TAU - 0.1, 40, Color(0.75, 0.8, 0.95, 0.035 + 0.02 * sin(c.t * 23.0 + i)), 10.0 * _kk)
	else: var a := 1.2 - (1.1 - c.manivela) * 9.0 if c.manivela > 0.0 else 1.2; for s: float in [0.0, PI]: draw_line(H, H + Vector2.from_angle(a + s) * 58.0 * _kk, Color("33363f"), 5.0 * _kk)
	draw_texture_rect(_dibujo("cabina-pista" if pista else "cabina-arranque"), Rect2(_ko, Vector2(540, 216) * _kk), false)
	if not pista: var n := ("l" if c.llave else "") + ("c" if c.cebado else "") + ("a" if c.acel else ""); draw_texture_rect(_dibujo("tablero-" + (n if n else "0")), Rect2(_ko + Vector2(0, 118) * _kk, Vector2(540, 98) * _kk), false)
	var rpm := 0.35 + (0.15 if pista else 0.0) + sin(c.t * 30.0) * 0.02 if c.motor else 0.12 if c.manivela > 0.0 else 0.0
	for q: Array in [[191.0, 9, rpm, Color8(240, 240, 236)], [228.0, 7, 0.2 if c.llave else 0.0, Color8(255, 176, 80)], [309.5, 9, 0.02, Color8(240, 240, 236)], [345.5, 9, 0.0, Color8(240, 240, 236)]]:
		var a := -PI * 1.25 + clampf(q[2], 0.0, 1.0) * PI * 1.5; for i: int in q[1]: draw_rect(Rect2(_ko + (Vector2(q[0], 175) + Vector2.from_angle(a) * i).round() * _kk, Vector2.ONE * _kk), q[3])
	if hablando(): return
	if c.fase == "pista": _alinea(c)
	elif c.fase == "elige": _rumbo(c)
	elif c.fase == "arranque" and c.t > 0.8:
		var l := c.cosas()
		for i in l.size(): var g: Rect2 = l[i][3]; var m := _ko + g.get_center() * _kk; var va: bool = i == c.elegida; draw_arc(m, (3.0 + sin(c.t * 3.0 + i)) * _kk * (1.5 if va else 1.0), 0, TAU, 18, Color(1, 0.88, 0.6, 0.95 if va else 0.4), 0.8 * _kk)
		var k: Array = l[c.elegida]; _texto(Vector2(size.x / 2, 8 * e), k[1], Color("f2e6cc")); _texto(Vector2(size.x / 2, 20 * e), "tocá lo que quieras usar" if j.controles.dedos else "[E] %s   ·   A y D para cambiar" % c.que_hace(k), Color(1, 0.88, 0.7, 0.8))
## La barra de arriba: verde en el medio, rojo en las puntas.
func _alinea(c: IsoVCabina) -> void:
	_texto(Vector2(size.x / 2, 10 * e), "TOCÁ A LOS COSTADOS: LA TROMPA SOBRE LA HUELLA" if j.controles.dedos else "A Y D: LA TROMPA SOBRE LA HUELLA", Color(1, 0.88, 0.7, 0.75 + 0.25 * sin(c.t * 5.0)))
	var x := size.x / 2 - 60 * e; var y := 27 * e; _px(x - 3 * e, y - 3 * e, 126 * e, 13 * e, Color(0.06, 0.05, 0.09, 0.85)); for i in 120: var u := absf(i - 60) / 60.0; _px(x + i * e, y, ceilf(e), 7 * e, Color8(90, 210, 122) if u < 0.1 else Color8(184, 208, 80) if u < 0.22 else Color8(240, 192, 64) if u < 0.4 else Color8(216, 74, 58))
	var n := size.x / 2 + clampf(c.corrida / 40.0, -1.0, 1.0) * 60.0 * e; _px(n - 2 * e, y - 3 * e, 5 * e, 13 * e, Color8(16, 20, 28)); _px(n - e, y - 2 * e, 3 * e, 11 * e, Color8(200, 255, 208) if absf(c.corrida) < 4.0 else Color8(255, 242, 192)); _px(x, y + 11 * e, 120 * e * minf(1.0, c.derecha), 2 * e, Color8(90, 210, 122))
func _rumbo(c: IsoVCabina) -> void:
	_px(0, 0, size.x, size.y, Color(0.02, 0.02, 0.05, 0.45)); _bloque("¿ADÓNDE VAS?", size.y * 0.26, size.y * 0.13, Color(0.89, 0.09, 0.12), size.y * 0.006); var w := minf(172.0 * e, size.x / 2 - 8 * e)
	for q: Array in [[-1, "TUNUYÁN", ["Buscar a los vecinos.", "Al sur, con el mapa.", "Algo les pasó: lo sentís."]], [1, "CIUDAD DE MENDOZA", ["Ver qué queda de la Ciudad.", "Al norte. El GPS no anda:", "a pura intuición."]]]:
		var x := size.x / 2 - w - 4 * e if q[0] < 0 else size.x / 2 + 4 * e; var y := size.y * 0.38; var va: bool = q[0] == c.rumbo; _px(x, y, w, 62 * e, Color(0.10, 0.08, 0.13, 0.92)); if va: draw_rect(Rect2(x, y, w, 62 * e), Color("ffe0a0"), false, e)
		_texto(Vector2(x + w / 2, y + 6 * e), q[1], Color("ffe0a0")); for i in 3: _texto(Vector2(x + w / 2, y + 22 * e + i * 12 * e), q[2][i], Color8(200, 212, 228))
	_texto(Vector2(size.x / 2, size.y * 0.38 + 68 * e), "tocá una de las dos" if j.controles.dedos else "[E] para confirmar" if c.rumbo else "A y D para elegir", Color8(255, 225, 180))
var rollo := {} ## el título del capítulo que se está mostrando
func quien() -> String: return "" if _dice.is_empty() else String(_dice[0].who)
func hablando() -> bool: return not _dice.is_empty()
func sigue() -> bool:
	if _dice.is_empty() or _dice_t < 0.25: return false
	_dice.pop_front(); _dice_t = 0.0; return true
func cartel(s: String) -> void: _cartel = s; _cartel_t = 3.6
func ayuda(s: String, cuanto := 6.0) -> void: _ayuda = s; _ayuda_t = cuanto

func avanza(dt: float) -> void:
	if vista: vista_t += dt; if vista_t > _vista_dura: vista = null
	_cap_t += dt; _cartel_t -= dt; _ayuda_t -= dt; _dice_t += dt
	var s := 0.0; if j.historia and j.hay_sigilo(): for z: IsoVPoseido in j.poseidos: if z.vivo() and z.pos.distance_to(j.tomero.pos) < 34.0: s = maxf(s, 1.0 if z.estado in ["alerta", "busca", "ataca", "agarra", "traspie"] else z.alerta)
	_sospecha = move_toward(_sospecha, s, dt * 4.0)
	if hablando() and _dice_t > 1.6 + _dice[0].text.length() * 0.058: _dice.pop_front(); _dice_t = 0.0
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

## El título del capítulo, con la misma letra y el mismo titileo que los demás (scripts/hud.gd, _dibuja_capitulo).
var _cap_t := 99.0
var _cap := ["", []]
func capitulo(arriba: String, frases: Array) -> void: _cap = [arriba, frases]; _cap_t = 0.0
func _capitulo() -> void:
	var a := minf(clampf(_cap_t / 1.2, 0.0, 1.0), clampf((5.4 - _cap_t) / 0.8, 0.0, 1.0)); if _cap_t > 1.6 and (_cap_t > 3.68 and _cap_t < 3.72 or _cap_t > 3.8 and _cap_t < 3.84): a *= 0.6
	var k := size.y / 216.0; var y := size.y / 2.0 - 34.0 * k; _bloque(_cap[0], y - 10.0 * k, 15.0 * k, Color(0.82, 0.08, 0.11, a), (5.0 + 12.0 * maxf(0.0, 1.0 - _cap_t)) * k)
	for f in _cap[1]: _bloque(f, y + 32.0 * k, 41.0 * k * (1.0 + 0.15 * pow(maxf(0.0, 1.0 - _cap_t / 1.6), 3.0)), Color(0.89, 0.09, 0.12, a), 0.0); y += 38.0 * k
func _bloque(s: String, y: float, alto: float, c: Color, aire: float) -> void:
	var f := BLOQUE; var n := roundi(alto); var x0 := (size.x - f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, n).x - aire * (s.length() - 1)) / 2.0
	for paso: Array in [[0.0, Color(1, 0, 0, 0.1 * c.a), 9], [2.0, Color(0.17, 0, 0.01, c.a), 0], [0.0, c, 0]]:
		var x := x0; for l in s:
			if paso[2] > 0: draw_string_outline(f, Vector2(x, y), l, HORIZONTAL_ALIGNMENT_LEFT, -1, n, roundi(paso[2] * size.y / 216.0), paso[1])
			else: draw_string(f, Vector2(x, y + paso[0] * size.y / 216.0), l, HORIZONTAL_ALIGNMENT_LEFT, -1, n, paso[1])
			x += f.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, n).x + aire

const BLOQUE := preload("res://fuentes/anton.woff2")
const CORAZON := ["0110110", "1111111", "1111111", "0111110", "0011100", "0001000"]
func _draw() -> void:
	if not j.tomero or j.titulo > 0.0: _titulo(); return
	if j.historia.vuelo.activo: _vuelo(j.historia.vuelo); return
	var T: IsoVTomero = j.tomero; var m := 8.0 * e
	for i in IsoVAjustes.VIDAS: for y in 6: for x in 7: if CORAZON[y][x] == "1": _px(m + (i * 9 + x) * e, m + y * e, e, e, (Color("d84a3c") if y < 3 else Color("a82e2a")) if i < ceilf(T.vida - 0.05) else Color(0.12, 0.08, 0.1, 0.7))
	if j.tiene.escopeta:
		for i in 2: _px(m + i * 6 * e, m + 11 * e, 4 * e, 8 * e, Color("b83a2c") if i < T.cargada else Color(0.12, 0.08, 0.1, 0.7)); _px(m + i * 6 * e, m + 17 * e, 4 * e, 2 * e, Color("d8a850") if i < T.cargada else Color(0.12, 0.08, 0.1, 0.7))
		_texto(Vector2(m + 15 * e, m + 10 * e), str(T.cartuchos), Color("e8d8b0"), false)
	if j.historia.va == 1: _texto(Vector2(m + 58 * e, m - 3 * e), "x%d" % j.intentos, Color("e8d8b0"), false)
	if j.botiquines > 0: _px(m + 32 * e, m + 11 * e, 9 * e, 8 * e, Color("e8e0d0")); _px(m + 36 * e, m + 12 * e, e, 6 * e, Color("c03028")); _px(m + 34 * e, m + 14 * e, 5 * e, 2 * e, Color("c03028")); _px(m + 35 * e, m + 12 * e, 3 * e, 6 * e, Color("c03028")); _texto(Vector2(m + 44 * e, m + 10 * e), str(j.botiquines), Color("e8d8b0"), false)
	if T.estado in ["agarrado", "colgado"]:
		var p: Vector2 = j.en_pantalla(T.position + Vector3(0, 2.2, 0)); var w := 34 * e; _px(p.x - w / 2, p.y, w, 4 * e, Color(0.08, 0.05, 0.08, 0.8)); _px(p.x - w / 2 + e, p.y + e, (w - 2 * e) * T.zafa, 2 * e, Color("e8c060")); _texto(p - Vector2(0, 14 * e), "¡ZAFATE!" , Color("ffe0a0"))
	elif T.apunta:
		var h: Vector3 = T.position + Vector3(T.mira.x, 0, T.mira.y) * j.mira_lejos + Vector3(0, 1.1, 0); var c: Vector2 = j.en_pantalla(h).round(); var r: float = (2.0 + tan(deg_to_rad(T.abre)) * j.mira_lejos * IsoVAjustes.PPM * 0.55) * e; r = roundf(r / e) * e; var k := Color("f4ecd8") if T.cargada > 0 else Color("e06a50")
		for q: Vector2 in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]: var a := c + q * r; var t := Vector2(4 if q.x else 1, 4 if q.y else 1) * e; _px(a.x - t.x / 2 - e, a.y - t.y / 2 - e, t.x + 2 * e, t.y + 2 * e, Color(0.08, 0.05, 0.05, 0.55)); _px(a.x - t.x / 2, a.y - t.y / 2, t.x, t.y, k)
		_px(c.x - e / 2, c.y - e / 2, e, e, k)
	_el_ente(m); if j.hay_sigilo() and not j.historia.quieta(): _el_ojo(m, m + (23.0 if j.tiene.escopeta or j.botiquines > 0 else 12.0) * e)
	if j.accion_texto() != "" and not j.controles.dedos and not hablando():
		var p: Vector2 = j.en_pantalla(j.accion_donde())
		_texto(p, ("[A] " if j.controles.palanca else "[E] ") + j.accion_texto())
	if _cartel_t > 0.0: var a := clampf(minf(_cartel_t, 3.6 - _cartel_t) * 2.5, 0, 1); _px(0, size.y * 0.17 - 5 * e, size.x, 20 * e, Color(0.04, 0.03, 0.05, 0.5 * a)); _texto(Vector2(size.x / 2, size.y * 0.17), _cartel, Color(0.96, 0.9, 0.78, a))
	if _ayuda_t > 0.0 and not hablando():
		var l := _renglones(_ayuda, size.x * (0.44 if j.controles.dedos else 0.8) / e); var y0 := size.y * (0.29 if j.controles.dedos else 0.88) - (l.size() - 1) * 11 * e
		for i in l.size(): _texto(Vector2(size.x / 2, y0 + i * 11 * e), l[i], Color(1, 0.93, 0.76, clampf(_ayuda_t * 2, 0, 1)))
	if j.historia.cabina.abierta: _cabina(j.historia.cabina)
	if vista: _vista()
	if hablando():
		var d: Dictionary = _dice[0]; var l := _renglones(d.text, minf(size.x * 0.52 / e, 250)); var w := 0.0; for s in l: w = maxf(w, _ancho(s))
		w = maxf(w, _ancho(d.who)) * e; var y := size.y * 0.74 - l.size() * 11 * e; var x := size.x / 2 - w / 2; _px(x - 6 * e, y - 5 * e, w + 12 * e, (l.size() * 11 + 18) * e, Color(0.05, 0.04, 0.07, 0.78)); _texto(Vector2(x, y - e), d.who, Color("e0a850"), false); var n := int(_dice_t * 48)
		for i in l.size(): if n > 0: _texto(Vector2(x, y + (i + 1) * 11 * e), l[i].left(n), Color("f2e6cc"), false); n -= l[i].length()
	if not j.historia.quieta(): _signos()
	if j._paso_zoom > 0.5 and not j.historia.quieta(): _vienen()
	if j.controles.dedos and _cap_t > 5.0 and not vista: _tactil()
	if size.y > size.x * 1.1: _texto(Vector2(size.x / 2, size.y * 0.1), "GIRÁ EL TELÉFONO", Color("ffe0a0"))
	if _cap_t < 5.4: _capitulo()
	if j.pausado: _px(0, 0, size.x, size.y, Color(0, 0, 0, 0.6)); _texto(size / 2 - Vector2(0, 14 * e), "PAUSA"); _texto(size / 2 + Vector2(0, 4 * e), "tocá para seguir" if j.controles.dedos else "tocá una tecla para seguir", Color("c8d4e4"))
	if j.acaba > 0.0 and j.adentro: _px(0, 0, size.x, size.y, Color(0, 0, 0, j.acaba))
	elif j.acaba > 0.0: _px(0, 0, size.x, size.y, Color(0.03, 0.02, 0.04, minf(0.6, j.acaba))); _texto(Vector2(size.x / 2, size.y * 0.42), j.final_de, Color("ffe0a0"), true, e * 2 if size.x > 400 * e else e); _texto(Vector2(size.x / 2, size.y * 0.55), j.final_sigue)

## El vuelo: por dónde va, el motor y la altura; lo que piensa se lee arriba, sin frenar nada.
func _vuelo(q: IsoVVuelo) -> void:
	var m := 8.0 * e; var osc := Color(0.06, 0.05, 0.09, 0.8); var w := 96.0 * e; var x := size.x / 2 - w / 2; var hu := q.fin == 0.0 and q.fuego == 0.0
	_px(x - 2 * e, m, w + 4 * e, 5 * e, osc); _px(x, m + 2 * e, w, e, Color(0.8, 0.76, 0.62, 0.5)); for k in [1, 2]: _px(x + w * k / 3, m + e, e, 3 * e, Color(0.8, 0.76, 0.62, 0.7))
	var px := x + w * q.alba(); _px(px - 3 * e, m + e, 7 * e, 3 * e, Color("f0c048")); _px(px - e, m - e, 2 * e, 7 * e, Color("4a6cd0")); _texto(Vector2(x + w + 6 * e, m - 3 * e), "GAMBARTE" if q.destino == "N" else "TUNUYÁN", Color("e8d8b0"), false)
	# el motor
	var t := q.temp / 100.0; var y0 := m + 13 * e; var tit := q.humo and fmod(q._t, 0.4) < 0.2; _texto(Vector2(m, y0 - 4 * e), "MOTOR", Color("ff8060") if tit else Color("e8d8b0"), false); _px(m + 34 * e, y0, 62 * e, 6 * e, osc); _px(m + 35 * e, y0 + e, 60 * e * t, 4 * e, Color("e04830") if t > 0.8 else Color("e8a838") if t > 0.55 else Color("6cc070")); _px(m + (35 + 48) * e, y0, e, 6 * e, Color(1, 0.9, 0.7, 0.6))
	# la altura: la raya roja es hasta donde se puede bajar
	var h := 62.0 * e; var ax := m + 3 * e; var ay := y0 + 14 * e; _px(ax - e, ay - e, 7 * e, h + 2 * e, osc); var r := (IsoVVuelo.SUELO - IsoVVuelo.BAJO) / (IsoVVuelo.SUELO - IsoVVuelo.TECHO); _px(ax, ay + h * (1 - r), 5 * e, h * r, Color(0.75, 0.18, 0.14, 0.75 if q.bajo > 0.0 and fmod(q._t, 0.24) < 0.12 else 0.4))
	var a := clampf((IsoVVuelo.SUELO - q.y) / (IsoVVuelo.SUELO - IsoVVuelo.TECHO), 0, 1); _px(ax - 2 * e, ay + h * (1 - a) - e, 9 * e, 3 * e, Color("f4ecd8")); _texto(Vector2(ax + 10 * e, ay + h * (1 - a) - 6 * e), "%d m" % roundi(q.alto()), Color("e8d8b0"), false)
	if q.bajo > 0.0 and hu and fmod(q._t, 0.24) < 0.12: for k in 5: draw_rect(Rect2(Vector2.ONE * k * e, size - Vector2.ONE * 2 * k * e), Color(0.8, 0.1, 0.06, 0.4 - k * 0.07), false, e)
	if q.linea: var l := _renglones(q.linea, minf(size.x * 0.6 / e, 260)); for i in l.size(): _texto(Vector2(size.x / 2, m + (13 + i * 11) * e), l[i], Color(0.96, 0.92, 0.82, q.linea_se_ve))
	if q.aviso: _texto(Vector2(size.x / 2, size.y * 0.80), q.aviso, Color("ff7050") if q.mal and fmod(q._t, 0.5) < 0.3 else Color("ffd890"))
	elif _ayuda_t > 0.0: var l := _renglones(_ayuda, size.x * (0.44 if j.controles.dedos else 0.8) / e); for i in l.size(): _texto(Vector2(size.x / 2, size.y * 0.84 + i * 11 * e), l[i], Color(1, 0.93, 0.76, clampf(_ayuda_t * 2, 0, 1)))
	if avisa_flecha(q): _texto(j.en_pantalla(Vector3(0, 6, -IsoVVuelo.HUELLA[q.destino].x)), "v" if true else "", Color("ffd890"))
	if j.controles.dedos: _tactil()
	if j.pausado: _px(0, 0, size.x, size.y, Color(0, 0, 0, 0.6)); _texto(size / 2 - Vector2(0, 14 * e), "PAUSA"); _texto(size / 2 + Vector2(0, 4 * e), "tocá para seguir" if j.controles.dedos else "tocá una tecla para seguir", Color("c8d4e4"))
	if j.acaba > 0.0 and j.adentro: _px(0, 0, size.x, size.y, Color(0, 0, 0, j.acaba))
	elif j.acaba > 0.0: _px(0, 0, size.x, size.y, Color(0.03, 0.02, 0.04, minf(0.6, j.acaba))); _texto(Vector2(size.x / 2, size.y * 0.42), j.final_de, Color("ffe0a0"), true, e * 2 if size.x > 400 * e else e); _texto(Vector2(size.x / 2, size.y * 0.55), j.final_sigue)
func avisa_flecha(q: IsoVVuelo) -> bool: return q.avisa_huella() and q.fin == 0.0 and q.fuego == 0.0 and q._u() < IsoVVuelo.HUELLA[q.destino].x
func _barra(p: Vector2, w: float, k: float, c: Color) -> void: _px(p.x - w / 2 - e, p.y, w + 2 * e, 5 * e, Color(0.06, 0.04, 0.06, 0.8)); _px(p.x - w / 2, p.y + e, w * clampf(k, 0, 1), 3 * e, c)
func _el_ente(m: float) -> void:
	var E: IsoVEnte = j.historia.ente; if E == null or not E.despierto() or j.historia.va != 1: return
	var a := Vector2(size.x / 2, m); _texto(a - Vector2(0, 2 * e), "EL ENTE", Color("c8ffd4")); _barra(a + Vector2(0, 11 * e), 130 * e, E.vida / IsoVAjustes.ENTE.vida, Color("58e07c") if E._golpe < 0.3 else Color("f0fff0"))
## El ojo dice si lo están por ver; al lado, arriba cuánto lo vieron y abajo cuánta luz le da. El dibujo es el de iso_sigilo/scripts/hud.gd.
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
	var u := maxf(2.0, roundf(j._lejos * 1.3)) # apenas más grandes que el dibujo (Cris los pidió más chicos), y con la lupa no crecen
	for z: IsoVPoseido in j.poseidos:
		var s := z.signo(); if s == "" or z.pos.distance_to(j.tomero.pos) > 26.0: continue
		var k := z.desde_el_signo(); var salta := sin(clampf(k / 0.22, 0.0, 1.0) * PI) * 5.0 # el "!" pega un saltito
		_signo(s, j.en_pantalla(z.position + Vector3(0, 2.15, 0)) - Vector2(0, roundf(salta) * u), u)
## De cerca se ve menos: los que lo oyeron (amarillo) o lo vieron (rojo) y están fuera de la pantalla se marcan en el borde.
func _vienen() -> void:
	for z: IsoVPoseido in j.poseidos:
		if not z.vivo() or z.estado == "quieto" and z.signo() == "" or z.pos.distance_to(j.tomero.pos) > 15.0: continue
		var p: Vector2 = j.en_pantalla(z.position + Vector3(0, 1.0, 0)); if Rect2(Vector2.ZERO, size).grow(-4 * e).has_point(p): continue
		var d := (p - size / 2).normalized(); var m := size / 2 - Vector2(17, 17) * e; var q := size / 2 + d * minf(m.x / maxf(absf(d.x), 0.001), m.y / maxf(absf(d.y), 0.001)); var n := d.orthogonal() * 3.6 * e
		draw_colored_polygon(PackedVector2Array([q + d * 13 * e, q + n * 1.4, q - n * 1.4]), Color(0.08, 0.04, 0.05, 0.7)); draw_colored_polygon(PackedVector2Array([q + d * 10 * e, q + n * 0.9, q - n * 0.9]), TINTA["?" if z.signo() == "?" else "!"]); _signo("?" if z.signo() == "?" else "!", q - d * 14 * e + Vector2(0, 5 * e), maxf(1.0, e - 1.0))
func _tactil() -> void:
	var k: IsoVControles = j.controles; var r := k.radio(); var c := k._izq0 if k._izq >= 0 else k.lugar_palanca(); _aro(c, r, 0.05); _aro(c + ((k._izq1 - k._izq0).limit_length(r) if k._izq >= 0 else Vector2.ZERO), r * 0.42, 0.22)
	var f := maxf(1.0, e - 1.0 if e > 3.0 else e)
	for b in k.botones(): _aro(b[1], b[2], 0.24 if k._botones.has(b[0]) else 0.10); _texto(b[1] - Vector2(0, 5 * f), b[3], Color("f2e6cc"), true, f); if b[0] == "lupa": _lupa(b[1], b[2])
	if j.puede_ahorcar() and not j.apuntando and not j.historia.quieta(): draw_arc(k.lugar_tiro(), k.medida() * 0.115, 0, TAU, 48, Color("ff6a4a"), maxf(2.0, e * 1.5), true)

func _titulo() -> void:
	var a := clampf(j.titulo, 0, 1); var f := _dibujo("cielo-a-luz" if fmod(_cap_t, 7.0) > 6.2 and fmod(_cap_t, 0.21) > 0.08 else "cielo-a"); var k := maxf(size.y / 216.0, size.x / 540.0); var s := Vector2(540, 216) * k; draw_texture_rect(f, Rect2(Vector2(minf(0.0, (size.x - s.x) * 0.8), (size.y - s.y) * 0.5), s), false, Color(0.72, 0.72, 0.78, a)); _px(0, 0, size.x, size.y, Color(0.03, 0.02, 0.04, 0.3 * a)); var g := e * (3 if size.x > 420 * e else 2); _texto(Vector2(size.x / 2, size.y * 0.33), "UN GRITO EN LA NOCHE" if j.DESDE.size() < 3 else "EL VALLE", Color(1, 0.9, 0.7, a), true, g); _texto(Vector2(size.x / 2, size.y * 0.33 + 12 * g), "CAPÍTULO 1 EN VISTA ISOMÉTRICA · MUESTRA" if j.DESDE.size() < 3 else "CAPÍTULOS 1 Y 2 EN VISTA ISOMÉTRICA · MUESTRA", Color(0.95, 0.9, 0.8, a)); _texto(Vector2(size.x / 2, size.y - 12 * e), "MAPA: (C) OPENSTREETMAP CONTRIBUTORS", Color(0.8, 0.8, 0.85, a * 0.7))
	if not j.hud: return
	var o: Array = j.opciones(); for i in o.size(): var q: Rect2 = o[i]; _px(q.position.x, q.position.y, q.size.x, q.size.y, Color(0.05, 0.03, 0.05, 0.62 * a)); if i == j.elegido and not j.controles.dedos: _px(q.position.x, q.position.y, 2 * e, q.size.y, Color(0.92, 0.7, 0.34, a))
	for i in o.size(): _texto(Vector2(size.x / 2, o[i].position.y + 2 * e), j.DESDE[i][0], Color(1, 0.93, 0.76, a))
	if false and fmod(Time.get_ticks_msec() / 1000.0, 1.2) < 0.8: _texto(Vector2(size.x / 2, size.y * 0.72), "TOCÁ PARA EMPEZAR" if j.controles and j.controles.dedos else "HACÉ CLIC PARA EMPEZAR", Color(1, 0.93, 0.76, a))
