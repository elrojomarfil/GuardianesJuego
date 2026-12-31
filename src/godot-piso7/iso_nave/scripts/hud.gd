class_name IsoNHud
extends Iso5Hud
## Las letras y los botones de siempre; cambian el tablero de la camioneta, el menú y el final.

func _tablero(m: float) -> void:
	var h: IsoNHistoria = j.historia; var n := int(IsoNAjustes.AGUANTE); var ya := ceili(j.hilux.aguante); _texto(Vector2(m, m - 3 * e), "CAMIONETA", Color("f0dcb0"), false); var x := m + (_ancho("CAMIONETA") + 6) * e; var k := Color("e0a850") if ya > 3 else Color("ff5038")
	for i in n: _px(x + i * 7 * e, m, 6 * e, 7 * e, Color(0.05, 0.05, 0.09, 0.85)); _px(x + (i * 7 + 1) * e, m + e, 4 * e, 5 * e, k if i < ya else Color("2e323e"))
	if j.controles.dedos: return
	var w := 90 * e; var a := size.x - w - m; _texto(Vector2(a - (_ancho("LA NAVE") + 6) * e, m - 3 * e), "LA NAVE", Color("f0dcb0"), false); _px(a - e, m + e, w + 2 * e, 5 * e, Color(0.05, 0.05, 0.09, 0.85)); _px(a, m + 2 * e, w, 3 * e, Color("323850")); _px(a, m + 2 * e, w * h.falta(), 3 * e, Color("e0a850"))
func _las_armas(T: Iso5Tomero, m: float) -> void: if j.historia.va == IsoNHistoria.PIE: super._las_armas(T, m)
## Sobre la nieve al sol la letra clara no se lee: la ayuda va con una franja oscura atrás.
func _franja() -> void:
	if _ayuda_t <= 0.0 or hablando() or j.titulo > 0.0 or not j.tomero: return
	var d: bool = j.controles.dedos; var l := _renglones(_ayuda, size.x * (0.44 if d else 0.8) / e); var y := size.y * (0.29 if d else 0.88) - (l.size() - 1) * 11 * e; var w := 0.0
	for s in l: w = maxf(w, _ancho(s))
	_px(size.x / 2 - (w / 2 + 6) * e, y - e, (w + 12) * e, (l.size() * 11 + 4) * e, Color(0.04, 0.04, 0.09, 0.6 * clampf(_ayuda_t * 2, 0, 1)))
func _draw() -> void:
	_franja(); super._draw(); if not j.tomero or j.titulo > 0.0: return
	if j.historia.dron.activo and j.historia.dron.visto > 0.02 and j.tomero.estado != "muerto": var p: Vector2 = j.en_pantalla(j.tomero.position + Vector3(0, 2.3, 0)); var w := 30 * e; _px(p.x - w / 2, p.y, w, 4 * e, Color(0.08, 0.05, 0.08, 0.8)); _px(p.x - w / 2 + e, p.y + e, (w - 2 * e) * j.historia.dron.visto, 2 * e, Color("e8c060").lerp(Color("ff4a30"), j.historia.dron.visto))
	if not j.controles.dedos and not j.historia.quieta(): var s := "[V] LUPA" if j.adentro else "[O] PÍXELES   [V] LUPA"; _texto(Vector2(size.x - (_ancho(s) + 9) * e, size.y - 17 * e), s, Color(0.95, 0.9, 0.8, 0.8), false)
	if j.final_t > 0.0 and not j.adentro:
		var a := clampf(j.final_t, 0.0, 1.0); _px(0, size.y * 0.80, size.x, size.y * 0.2, Color(0, 0, 0, 0.45 * a)); _bloque("CONTINUARÁ", size.y * 0.90, 24.0 * size.y / 216.0, Color(0.89, 0.09, 0.12, a), 2.0 * size.y / 216.0); if j.final_t > 1.0: _texto(Vector2(size.x / 2, size.y * 0.925), "TOCÁ PARA VOLVER AL MENÚ", Color(0.95, 0.9, 0.8, a * 0.8))
## Un cuadradito partido: grandes de un lado, chicos del otro.
func _cuadros(c: Vector2, r: float) -> void:
	var k := Color("f2e6cc"); var u := r * 0.26; var si: bool = j.pixeles
	for y in 4: for x in 4: if (x + y) % 2 == 0: draw_rect(Rect2(c + Vector2(x - 2, y - 2) * u, Vector2(u, u)), Color(k, 1.0 if si else 0.35))
func _tactil() -> void:
	super._tactil(); if j.historia.vuelo() != null: return
	for b in j.controles.botones(): if b[0] == "pixeles": _cuadros(b[1], b[2])
func _titulo() -> void:
	var a := clampf(j.titulo, 0, 1); _px(0, 0, size.x, size.y, Color(0.02, 0.02, 0.06, 0.42 * a)); var k := size.y / 216.0; _bloque("LA NAVE", size.y * 0.36, 44.0 * k, Color(0.89, 0.09, 0.12, a), 2.0 * k); _texto(Vector2(size.x / 2, size.y * 0.385), "MUESTRA: LA LLEGADA POR LA NIEVE", Color(0.95, 0.9, 0.8, a))
	if not j.hud: return
	var o: Array = j.opciones(); for i in o.size(): var q: Rect2 = o[i]; _px(q.position.x, q.position.y, q.size.x, q.size.y, Color(0.05, 0.03, 0.05, 0.62 * a)); if i == j.elegido and not j.controles.dedos: _px(q.position.x, q.position.y, 2 * e, q.size.y, Color(0.92, 0.7, 0.34, a))
	for i in o.size(): _texto(Vector2(o[i].get_center().x, o[i].position.y + 2 * e), j.menu()[i][0], Color(1, 0.93, 0.76, a))
