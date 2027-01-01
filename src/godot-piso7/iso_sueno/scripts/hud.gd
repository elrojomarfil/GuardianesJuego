class_name SuHud
extends Iso6Hud
## Las letras del sueño. Sin vida ni armas: solo lo que dicen, lo que se puede hacer y, en la casa, la hoja de Espe.

func _draw() -> void:
	if j.titulo > 0.0: _titulo(); return
	if j.escena: j.escena.dibuja(self)
	if j.accion_texto() != "" and not j.controles.dedos and not hablando(): _texto(j.en_pantalla(j.accion_donde()), ("[A] " if j.controles.palanca else "[E] ") + j.accion_texto())
	if not j.controles.dedos and not hablando(): for b in j.escena.botones(): _texto(Vector2(size.x / 2, size.y * 0.80), ("[X] " if j.controles.palanca else "[ESPACIO] ") + b[1])
	if _ayuda_t > 0.0 and _cap_t > 4.6 and not hablando():
		var l := _renglones(_ayuda, size.x * (0.44 if j.controles.dedos else 0.8) / e); var y0 := size.y * (0.20 if j.controles.dedos else 0.88) - (l.size() - 1) * 11 * e
		for i in l.size(): _texto(Vector2(size.x / 2, y0 + i * 11 * e), l[i], Color(1, 0.93, 0.76, clampf(_ayuda_t * 2, 0, 1)))
	if hablando():
		var d: Dictionary = _dice[0]; var l := _renglones(d.text, minf(size.x * 0.52 / e, 250)); var w := 0.0; for s in l: w = maxf(w, _ancho(s))
		w = maxf(w, _ancho(d.who)) * e; var y := size.y * 0.76 - l.size() * 11 * e; var x := size.x / 2 - w / 2; _px(x - 6 * e, y - 5 * e, w + 12 * e, (l.size() * 11 + 18) * e, Color(0.05, 0.04, 0.07, 0.78)); _texto(Vector2(x, y - e), d.who, Color("e0a850"), false); var n := int(_dice_t * 40)
		for i in l.size(): if n > 0: _texto(Vector2(x, y + (i + 1) * 11 * e), l[i].left(n), Color("f2e6cc"), false); n -= l[i].length()
	if j.controles.dedos and not titula() and j.acaba <= 0.0: _tactil()
	if size.y > size.x * 1.1: _texto(Vector2(size.x / 2, size.y * 0.1), "GIRÁ EL TELÉFONO", Color("ffe0a0"))
	if menu and not hablando(): _dibuja_menu()
	if _cap_t < 5.4: _capitulo()
	if j.pausado: _px(0, 0, size.x, size.y, Color(0, 0, 0, 0.6)); _texto(size / 2 - Vector2(0, 14 * e), "PAUSA"); _texto(size / 2 + Vector2(0, 4 * e), "tocá para seguir" if j.controles.dedos else "tocá una tecla para seguir", Color("c8d4e4"))
	if j.acaba > 0.0 and not j.adentro: _texto(Vector2(size.x / 2, size.y * 0.44), "HASTA ACÁ LLEGA LA MUESTRA", Color(1.0, 0.88, 0.63, j.acaba)); _texto(Vector2(size.x / 2, size.y * 0.44 + 16 * e), "TOCÁ PARA VOLVER AL MENÚ", Color(0.75, 0.72, 0.7, j.acaba))
func _tactil() -> void:
	var k: SuControles = j.controles; var r := k.radio(); var c := k._izq0 if k._izq >= 0 else k.lugar_palanca(); if k.hay_palanca(): _aro(c, r, 0.05); _aro(c + ((k._izq1 - k._izq0).limit_length(r) if k._izq >= 0 else Vector2.ZERO), r * 0.42, 0.22)
	var f := maxf(1.0, e - 1.0 if e > 3.0 else e); for b in k.botones(): _aro(b[1], b[2], 0.24 if k._botones.has(b[0]) else 0.10); _texto(b[1] - Vector2(0, 5 * f), b[3], Color("f2e6cc"), true, f)
## Sobre el blanco, los aros claros no se verían: van con más sombra.
func _aro(c: Vector2, r: float, lleno := 0.10) -> void: draw_circle(c, r, Color(0.10, 0.07, 0.08, 0.30)); draw_circle(c, r, Color(1, 0.96, 0.86, lleno)); draw_arc(c, r, 0, TAU, 48, Color(0.1, 0.08, 0.1, 0.35), maxf(2.5, e * 1.4), true); draw_arc(c, r, 0, TAU, 48, Color(1, 0.96, 0.86, 0.6), maxf(1.5, e * 0.7), true)
func _titulo() -> void:
	var a := clampf(j.titulo, 0, 1); _px(0, 0, size.x, size.y, Color(0.02, 0.02, 0.05, 0.42 * a)); var g := e * (3 if size.x > 420 * e else 2); _texto(Vector2(size.x / 2, size.y * 0.24), "EN BLANCO", Color(1, 0.9, 0.7, a), true, g); _texto(Vector2(size.x / 2, size.y * 0.24 + 13 * g), "CAP. 10, EL SUEÑO DE JOSEFA. MUESTRA", Color(0.95, 0.9, 0.8, a))
	var o: Array = j.opciones(); for i in o.size(): var q: Rect2 = o[i]; _px(q.position.x, q.position.y, q.size.x, q.size.y, Color(0.05, 0.03, 0.05, 0.62 * a)); if i == j.elegido and not j.controles.dedos: _px(q.position.x, q.position.y, 2 * e, q.size.y, Color(0.92, 0.7, 0.34, a))
	for i in o.size(): _texto(Vector2(o[i].get_center().x, o[i].position.y + 2 * e), j.DESDE[i][0], Color(1, 0.93, 0.76, a))
func _cuanto_sospechan() -> float: return 0.0
