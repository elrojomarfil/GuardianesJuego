class_name IsoEHud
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

func _ready() -> void: set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; letra = load("res://iso_edificio/arte/letra.fnt")
func decir(l: Array) -> void: _dice = l.duplicate(); _dice_t = 0.0
func quien() -> String: return "" if _dice.is_empty() else String(_dice[0].who)
func hablando() -> bool: return not _dice.is_empty()
func sigue() -> bool:
	if _dice.is_empty() or _dice_t < 0.25: return false
	_dice.pop_front(); _dice_t = 0.0; return true
## El título del capítulo, con la misma letra y el mismo titileo que los demás (scripts/hud.gd, _dibuja_capitulo).
var _cap_t := 99.0
var _cap := ["", []]
const BLOQUE := preload("res://fuentes/anton.woff2")
func capitulo(arriba: String, frases: Array) -> void: _cap = [arriba, frases]; _cap_t = 0.0
func titula() -> bool: return _cap_t < 5.2
func _capitulo() -> void:
	var a := minf(clampf(_cap_t / 1.2, 0.0, 1.0), clampf((5.4 - _cap_t) / 0.8, 0.0, 1.0)); if _cap_t > 1.6 and (_cap_t > 3.68 and _cap_t < 3.72 or _cap_t > 3.8 and _cap_t < 3.84): a *= 0.6
	_px(0, 0, size.x, size.y, Color(0.01, 0.01, 0.02, 0.92 * a))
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

func avanza(dt: float) -> void:
	var s := 0.0; if j.historia and j.hay_sigilo(): for z: IsoEPoseido in j.poseidos: if z.vivo(): s = maxf(s, 1.0 if z.estado in ["alerta", "busca", "ataca", "agarra", "tiene", "traspie"] else z.alerta)
	_sospecha = move_toward(_sospecha, s, dt * 4.0); _cartel_t -= dt; _cap_t += dt; _ayuda_t -= dt; _dice_t += dt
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
const PISTOLA := ["############.", "#############", "############.", ".###.#.......", ".###.........", ".###........."]
const CRUZ := ["..###..", "..###..", "#######", "#######", "..###..", "..###.."]
func _icono(q: Array, p: Vector2, c: Color) -> void: for y in q.size(): for x in q[y].length(): if q[y][x] == "#": _px(p.x + x * e, p.y + y * e, e, e, c)
## Se tocan: la batería, para cambiar las pilas; el arma, para cargarla.
func caja_pila() -> Rect2: return Rect2(5 * e, 17 * e, 50 * e, 14 * e)
func caja_arma() -> Rect2: return Rect2(5 * e, 31 * e, 58 * e, 14 * e)
func caja_revolver() -> Rect2: return Rect2(5 * e, 45 * e, 58 * e, 14 * e)
const REVOLVER := ["..##########", ".###########", ".####.......", "####........", "###.........", "##.........."]
## El ojo dice si la están por ver; al lado, arriba cuánto la vieron y abajo cuánta luz le da. El dibujo es el de iso_sigilo/scripts/hud.gd.
var _sospecha := 0.0
func _el_ojo(m: float, y: float) -> void:
	var k := Color("ff6a4a") if _sospecha > 0.95 else Color("ffd24a") if _sospecha > 0.08 else Color("b8c4d8"); var o: Array = IsoSHud.OJO[2 if _sospecha > 0.95 else 1 if _sospecha > 0.08 else 0]; var x := m + 15 * e; _px(5 * e, y - 2 * e, 58 * e, 12 * e, Color(0.06, 0.05, 0.09, 0.55))
	for b in o.size(): for a in o[b].length(): if o[b][a] == "#": _px(m + a * e, y + (1 + b) * e, e, e, k)
	_px(x, y + 2 * e, 36 * e, 2 * e, Color(0.2, 0.2, 0.28, 0.9)); _px(x, y + 2 * e, 36 * e * clampf(_sospecha, 0, 1), 2 * e, k)
	for i in 6: _px(x + i * 6 * e, y + 6 * e, 5 * e, 2 * e, Color("f0dcb0") if i < roundi(j.luz_de_tomero * 6.0) else Color(0.2, 0.2, 0.28, 0.9))
## Los enemigos grandes, arriba a la derecha.
func _jefe() -> void:
	var M: IsoEMasa = j.historia.cero.masa; if j.mundo.ahora != "piso0" or not M.estado in ["toma", "pelea", "muere"]: return
	var w := 86 * e; var x: float = size.x - w - (j.controles.medida() * 0.32 if j.controles.dedos else 10 * e); var y := 10 * e; _texto(Vector2(x, y - 3 * e), "EL ASCENSOR", Color("f0dcb0"), false); _px(x, y + 9 * e, w, 5 * e, Color(0.06, 0.05, 0.09, 0.8)); _px(x + e, y + 10 * e, (w - 2 * e) * clampf(M.vida / IsoEAjustes.M_VIDA, 0.0, 1.0), 3 * e, Color("5ac07a") if M.libre else Color("4a5a52")); if not M.libre: _texto(Vector2(x, y + 15 * e), "SOLTÁ A ESPE", Color(0.95, 0.8, 0.6, 0.85), false)
func _draw() -> void:
	if not j.josefa or j.titulo > 0.0: _titulo(); return
	var J: IsoEJosefa = j.josefa; var m := 8.0 * e; var si := Color("f0dcb0")
	if j.historia.oscuro or J.vida < IsoEAjustes.VIDAS:
		for i in IsoEAjustes.VIDAS: for y in 6: for x in 7: if CORAZON[y][x] == "1": _px(m + (i * 9 + x) * e, m + y * e, e, e, (Color("d84a3c") if y < 3 else Color("a82e2a")) if i < J.vida else Color(0.2, 0.14, 0.18, 0.7))
	if J.linterna:
		var c := caja_pila(); _px(c.position.x, c.position.y, c.size.x, c.size.y, Color(0.06, 0.05, 0.09, 0.5)); var y := c.position.y + 4 * e; var poca := J.bateria < IsoEAjustes.TITILA; var k := Color("e06a50") if poca and fmod(_dice_t, 0.8) < 0.5 else si
		_px(m, y, 20 * e, 7 * e, k); _px(m + 20 * e, y + 2 * e, 2 * e, 3 * e, k); _px(m + e, y + e, 18 * e, 5 * e, Color(0.08, 0.06, 0.09)); _px(m + 2 * e, y + 2 * e, roundf(16 * J.bateria) * e, 3 * e, Color("e06a50") if poca else Color("e8c060")); _texto(Vector2(m + 26 * e, c.position.y + 2 * e), "+%d" % J.pilas, si if J.pilas else Color(0.6, 0.58, 0.62, 0.55), false)
	if J.pistola: var c := caja_arma(); _px(c.position.x, c.position.y, c.size.x, c.size.y, Color(0.06, 0.05, 0.09, 0.5)); var tc := si if not J.con_revolver else Color(0.6, 0.56, 0.5, 0.6); _icono(PISTOLA, Vector2(m, c.position.y + 4 * e), tc); _texto(Vector2(m + 18 * e, c.position.y + 2 * e), "%d·%d" % [J.cargada, J.balas], tc, false)
	if J.revolver:
		var c := caja_revolver(); _px(c.position.x, c.position.y, c.size.x, c.size.y, Color(0.06, 0.05, 0.09, 0.5)); _icono(REVOLVER, Vector2(m, c.position.y + 4 * e), si if J.con_revolver else Color(0.6, 0.56, 0.5, 0.6)); _texto(Vector2(m + 18 * e, c.position.y + 2 * e), "%d·%d" % [J.tambor, J.balas38], si if J.con_revolver else Color(0.6, 0.56, 0.5, 0.6), false)
	_jefe()
	if J.botiquin > 0: _icono(CRUZ, Vector2(m + 58 * e, m), Color("7ac88a")); _texto(Vector2(m + 67 * e, m - 3 * e), str(J.botiquin), Color("7ac88a"), false)
	if j.espe.esta(): var y := (61 if J.revolver else 47 if J.pistola else 33) * e; _texto(Vector2(m, y), "ESPE", si, false); for i in IsoEAjustes.E_VIDA: for v in 6: for x in 7: if CORAZON[v][x] == "1": _px(m + 26 * e + (i * 9 + x) * e, y + (3 + v) * e, e, e, (Color("e8829a") if v < 3 else Color("b8506a")) if i < j.espe.vida else Color(0.2, 0.14, 0.18, 0.7))
	if j.hay_sigilo() and not j.historia.quieta(): _el_ojo(m, ((61 if J.revolver else 47 if J.pistola else 33) + (15 if j.espe.esta() else 3)) * e)
	if J.estado == "agarrada":
		var p: Vector2 = j.en_pantalla(J.position + Vector3(0, 2.4, 0)); var w := 40 * e; _px(p.x - w / 2, p.y, w, 4 * e, Color(0.08, 0.05, 0.08, 0.8)); _px(p.x - w / 2 + e, p.y + e, (w - 2 * e) * J.zafa, 2 * e, Color("e8c060"))
		_texto(p - Vector2(0, 14 * e), J.como.grito + (" PALANCA A LOS LADOS" if j.controles.dedos or j.controles.palanca else " A Y D" if J.como.pide == "lados" else "") if J.como.pide == "lados" else J.como.grito, Color("ffe0a0"))
	elif not j.bajada.barra().is_empty(): # la rubia: hay que tirar rápido
		var b: Dictionary = j.bajada.barra(); var p: Vector2 = j.en_pantalla(J.position + Vector3(0, 2.5, 0)); var w := 54 * e; _px(p.x - w / 2, p.y, w, 5 * e, Color(0.08, 0.05, 0.08, 0.8)); _px(p.x - w / 2 + e, p.y + e, (w - 2 * e) * b.lleno, 3 * e, Color("e8c060")); _px(p.x - w / 2, p.y + 6 * e, w * b.queda, e, Color("e06a50")); _texto(p - Vector2(0, 15 * e), b.texto + ("" if j.controles.dedos else " [A]" if j.controles.palanca else " [E]"), Color("ffe0a0"))
	elif J.apunta and J.pistola:
		var h: Vector3 = J.position + Vector3(J.mira.x, 0, J.mira.y) * j.mira_lejos + Vector3(0, j.alza, 0); if j.bajada.en_la_mira(): h = j.bajada.bicho.position + Vector3(0, 0.25, 0)
		var c: Vector2 = j.en_pantalla(h).round(); var r: float = roundf(3.0 + tan(deg_to_rad(J.abre)) * j.mira_lejos * IsoEAjustes.PPM * 0.8) * e; var k := Color("f4ecd8") if J.quedan() > 0 else Color("e06a50")
		for q: Vector2 in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]: var a := c + q * r; var t := Vector2(4 if q.x else 1, 4 if q.y else 1) * e; _px(a.x - t.x / 2 - e, a.y - t.y / 2 - e, t.x + 2 * e, t.y + 2 * e, Color(0.08, 0.05, 0.05, 0.55)); _px(a.x - t.x / 2, a.y - t.y / 2, t.x, t.y, k)
		_px(c.x - e / 2, c.y - e / 2, e, e, k)
	if j.accion_texto() != "" and not hablando():
		var p: Vector2 = j.en_pantalla(j.accion_donde())
		if j.controles.dedos: _px(p.x - 1.5 * e, p.y - 1.5 * e, 3 * e, 3 * e, Color(1, 0.92, 0.7, 0.75))
		else: _texto(p, ("[A] " if j.controles.palanca else "[E] ") + j.accion_texto()); if j.otra_accion(): _texto(p - Vector2(0, 12 * e), ("[ARRIBA] " if j.controles.palanca else "[Q] ") + j.otra_accion())
	if _cartel_t > 0.0: var a := clampf(minf(_cartel_t, 3.6 - _cartel_t) * 2.5, 0, 1); _texto(Vector2(size.x / 2, size.y * 0.15), _cartel, Color(0.96, 0.62, 0.5, a), true, e * 2)
	if _ayuda_t > 0.0 and not hablando():
		var l := _renglones(_ayuda, size.x * (0.44 if j.controles.dedos else 0.8) / e); var y0 := size.y * (0.29 if j.controles.dedos else 0.88) - (l.size() - 1) * 11 * e
		for i in l.size(): _texto(Vector2(size.x / 2, y0 + i * 11 * e), l[i], Color(1, 0.93, 0.76, clampf(_ayuda_t * 2, 0, 1)))
	if pizarra: _pizarra()
	elif cuadro: _de_cerca(CUADROS[cuadro], 0.4)
	if hablando():
		var d: Dictionary = _dice[0]; var l := _renglones(d.text, minf(size.x * 0.52 / e, 250)); var w := 0.0; for s in l: w = maxf(w, _ancho(s))
		w = maxf(w, _ancho(d.who)) * e; var y := size.y * 0.80 - l.size() * 11 * e; var x := size.x / 2 - w / 2; _px(x - 6 * e, y - 5 * e, w + 12 * e, (l.size() * 11 + 18) * e, Color(0.05, 0.04, 0.07, 0.78)); _texto(Vector2(x, y - e), d.who, Color("e0a850"), false); var n := int(_dice_t * 48)
		for i in l.size(): if n > 0: _texto(Vector2(x, y + (i + 1) * 11 * e), l[i].left(n), Color("f2e6cc"), false); n -= l[i].length()
	_signos(); if j.controles.dedos and not titula(): _tactil()
	if size.y > size.x * 1.1: _texto(Vector2(size.x / 2, size.y * 0.1), "GIRÁ EL TELÉFONO", Color("ffe0a0"))
	if _cap_t < 5.4: _capitulo()
	if j.pausado: _px(0, 0, size.x, size.y, Color(0, 0, 0, 0.6)); _texto(size / 2 - Vector2(0, 14 * e), "PAUSA"); _texto(size / 2 + Vector2(0, 4 * e), "tocá para seguir" if j.controles.dedos else "tocá una tecla para seguir", Color("c8d4e4"))
	if j.acaba > 0.0 and j.adentro: _px(0, 0, size.x, size.y, Color(0, 0, 0, j.acaba))
	elif j.acaba > 0.0: _texto(Vector2(size.x / 2, size.y * 0.46), "FIN DE LA MUESTRA. TOCÁ PARA VOLVER AL MENÚ", Color(0.95, 0.9, 0.8, clampf(j.acaba * 3.0 - 2.0, 0, 1)))

var _luz_p: GradientTexture2D
var pizarra := false ## la pizarra de Hernán, de cerca
const PIZARRA := preload("res://iso_edificio/arte/pizarra.png")
const CUADROS := {"espe": preload("res://iso_edificio/arte/espe-placard.png")}
var cuadro := "" ## algo visto de cerca mientras hablan: la nena en el placard
func _pizarra() -> void: _de_cerca(PIZARRA, 1.0); if not hablando(): _texto(Vector2(size.x / 2, size.y - 16 * e), "TOCÁ PARA VOLVER" if j.controles.dedos else "E PARA VOLVER", Color(1, 0.93, 0.76, 0.8))
func _de_cerca(que: Texture2D, mueve: float) -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.02, 0.04, 0.94)); var t := que.get_size(); var k := maxf(1.0, floorf(minf(size.x * 0.96 / t.x, size.y * 0.94 / t.y) * 2.0) / 2.0); var o := ((size - t * k) / 2.0).round(); draw_texture_rect(que, Rect2(o, t * k), false, Color(1.0, 0.93, 0.80))
	var c := size / 2.0 + Vector2(sin(_dice_t * 0.7) * 26.0, sin(_dice_t * 0.9) * 10.0) * e * mueve # la linterna, que la recorre
	if _luz_p == null: _luz_p = GradientTexture2D.new(); _luz_p.width = 512; _luz_p.height = 512; _luz_p.fill = GradientTexture2D.FILL_RADIAL; _luz_p.fill_from = Vector2(0.5, 0.5); _luz_p.fill_to = Vector2(1.0, 0.5); var g := Gradient.new(); g.offsets = [0.0, 0.16, 0.3, 0.45, 1.0]; g.colors = [Color(0.02, 0.02, 0.05, 0.0), Color(0.02, 0.02, 0.05, 0.1), Color(0.02, 0.02, 0.05, 0.5), Color(0.02, 0.02, 0.05, 0.88), Color(0.02, 0.02, 0.05, 0.97)]; _luz_p.gradient = g
	draw_texture_rect(_luz_p, Rect2(c - Vector2.ONE * size.x * 1.25, Vector2.ONE * size.x * 2.5), false)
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
	for R in j.enemigos + [j.espe]: var s: String = R.signo(); if s != "" and (R == j.espe and R.modo == "agarrada" or j.se_ve(R.pos)): _con_signo(R, s)
func _con_signo(R: Node3D, s: String) -> void:
	var u := maxf(2.0, roundf(j._lejos * 1.05)); _signo(s, j.en_pantalla(R.position + Vector3(0, R.alto(), 0)) - Vector2(0, roundf(sin(clampf(R.desde_el_signo() / 0.22, 0.0, 1.0) * PI) * 5.0) * u), u)
func _tactil() -> void:
	if pizarra or cuadro: return
	var k: IsoEControles = j.controles; var r := k.radio(); var c := k._izq0 if k._izq >= 0 else k.lugar_palanca(); _aro(c, r, 0.05); _aro(c + ((k._izq1 - k._izq0).limit_length(r) if k._izq >= 0 else Vector2.ZERO), r * 0.42, 0.22)
	var f := maxf(1.0, e - 1.0 if e > 3.0 else e)
	for b in k.botones(): _aro(b[1], b[2], 0.24 if k._botones.has(b[0]) else 0.10); _texto(b[1] - Vector2(0, 5 * f), b[3], Color("f2e6cc"), true, f); if b[0] == "lupa": _lupa(b[1], b[2])
	if j.puede_ahorcar() and not j.apuntando: draw_arc(k.lugar_tiro(), k.medida() * 0.115, 0, TAU, 48, Color("ff6a4a"), maxf(2.0, e * 1.5), true)

func _titulo() -> void:
	var a := clampf(j.titulo, 0, 1); _px(0, 0, size.x, size.y, Color(0.02, 0.02, 0.05, 0.42 * a)); var g := e * 2; _texto(Vector2(size.x / 2, size.y * 0.13), "MIEDO A LA OSCURIDAD", Color(1, 0.9, 0.7, a), true, g); _texto(Vector2(size.x / 2, size.y * 0.13 + 13 * g), "EL EDIFICIO DE JOSEFA, MUESTRA EN VISTA ISOMÉTRICA", Color(0.95, 0.9, 0.8, a))
	if not j.hud: return
	var o: Array = j.opciones(); for i in o.size(): var q: Rect2 = o[i]; _px(q.position.x, q.position.y, q.size.x, q.size.y, Color(0.05, 0.03, 0.05, 0.62 * a)); if i == j.elegido and not j.controles.dedos: _px(q.position.x, q.position.y, 2 * e, q.size.y, Color(0.92, 0.7, 0.34, a))
	for q in [[0, "CAP. 3"], [j.DEL_3, "CAP. 4"]]: _texto(o[q[0]].position + Vector2(74, -13) * e, q[1], Color(0.92, 0.7, 0.34, a))
	for i in o.size(): _texto(Vector2(o[i].get_center().x, o[i].position.y + 2 * e), j.DESDE[i][0], Color(1, 0.93, 0.76, a))
