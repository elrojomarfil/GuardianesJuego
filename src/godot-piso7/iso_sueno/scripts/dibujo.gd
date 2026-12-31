class_name SuDibujo
## El dibujo de Espe: la casa del Tomero, con crayones. Las medidas son las de la casa de verdad (iso_valle/modelos/campo.glb), vista de frente: metros desde el medio del frente, a la altura del piso.

const TOMERO := Color("3a4ab0")
## [color, puntos]: lo que se calca arriba de la casa
static var trazos: Array = _trazos()
## Los trazos, en metros: x hacia la derecha, y para arriba, como se la ve desde el camino (la cámara de e_casa, que mira 9 grados para abajo).
static func _trazos() -> Array:
	var l := []; var pared := Color("9a4a30"); var techo := Color("6a5a48"); var verde := Color("2a9a5a"); var monte := Color("5a6a9a"); var luz := Color("d8a020")
	l.append([monte, [Vector2(-7.2, 3.9), Vector2(-6.5, 4.9), Vector2(-5.9, 4.3), Vector2(-5.5, 4.8)]]); l.append([monte, [Vector2(5.5, 4.7), Vector2(6.1, 5.2), Vector2(6.6, 4.4), Vector2(7.2, 4.8)]])
	l.append([pared, [Vector2(-5.25, 0), Vector2(5.25, 0)]])
	for x in [-4.9, -1.63, 1.63, 4.9]: l.append([pared, [Vector2(x, 0), Vector2(x, 2.2)]])
	l.append([techo, [Vector2(-5.45, 2.2), Vector2(5.45, 2.2), Vector2(5.45, 4.85), Vector2(-5.45, 4.85), Vector2(-5.45, 2.2)]]); for x in [-4.0, -2.6, -1.2, 0.2, 1.6, 3.0, 4.3]: l.append([Color(techo, 0.55), [Vector2(x, 2.4), Vector2(x + 0.1, 4.6)]])
	l.append([pared, [Vector2(-3.6, 4.85), Vector2(-3.6, 6.1), Vector2(-2.75, 6.1), Vector2(-2.75, 4.85)]]); l.append([pared, [Vector2(-0.2, 0.4), Vector2(-0.2, 2.15)]]); l.append([pared, [Vector2(1.0, 0.4), Vector2(1.0, 2.15)]])
	for x in [-2.8, 3.1]: l.append([luz, [Vector2(x - 0.7, 1.3), Vector2(x + 0.7, 1.3), Vector2(x + 0.7, 2.1), Vector2(x - 0.7, 2.1), Vector2(x - 0.7, 1.3)]]); l.append([luz, [Vector2(x, 1.3), Vector2(x, 2.1)]])
	var e := []; for i in 34: var a := i * 0.56; var r := 1.0 - i / 42.0; e.append(Vector2(1.5 + cos(a) * 1.9 * r, 5.95 + sin(a) * 0.9 * r))
	l.append([verde, e]); l.append([TOMERO, [Vector2(6.0, 0), Vector2(6.25, 0.8), Vector2(6.5, 0)]]); l.append([TOMERO, [Vector2(6.25, 0.8), Vector2(6.25, 1.5)]]); l.append([TOMERO, [Vector2(5.85, 1.2), Vector2(6.65, 1.2)]]); l.append([TOMERO, [Vector2(6.25, 1.5), Vector2(6.45, 1.7), Vector2(6.25, 1.9), Vector2(6.05, 1.7), Vector2(6.25, 1.5)]]); l.append([TOMERO, [Vector2(5.8, 1.95), Vector2(6.7, 1.95)]])
	return l
static func hoja(h: Control, r: Rect2, a: float) -> void:
	h.draw_rect(Rect2(r.position + Vector2(3, 4) * h.e, r.size), Color(0, 0, 0, 0.35 * a)); h.draw_rect(r, Color(0.93, 0.89, 0.78, a)); for i in 5: h.draw_rect(Rect2(r.position + Vector2(0, r.size.y * (i + 1) / 6.0).round(), Vector2(r.size.x, h.e)), Color(0.80, 0.76, 0.66, 0.35 * a))
## Un trazo de crayón: a cuadraditos, con el pulso de una nena.
static func linea(h: Control, l: Array, c: Color, u: float, tiembla := 1.0, grueso := 2.0) -> void:
	for i in l.size() - 1:
		var a: Vector2 = l[i]; var b: Vector2 = l[i + 1]; var n := maxi(1, int(a.distance_to(b) / u)); var d := (b - a).orthogonal().normalized()
		for k in n + 1:
			var f := float(k) / n; var s := fposmod(sin(a.x * 0.7 + k * 12.9898 + i * 78.2) * 43758.5453, 1.0); if s < 0.10: continue
			var p := a.lerp(b, f) + d * (sin(f * 5.0 + i * 2.1) * 1.5 + sin(f * 17.0 + i) * 0.5) * u * tiembla; h.draw_rect(Rect2((p / u).round() * u, Vector2.ONE * u * grueso), Color(c, c.a * (0.72 + 0.28 * s)))
## La casa entera, chica (la hoja del hombre) o a su tamaño (cuando se la calza). o: el pie, en el medio; m: píxeles de pantalla por metro.
static func casa(h: Control, o: Vector2, k: float, u: float, a: float, espejo := 1.0) -> void:
	for q in trazos: var l := []; for p in q[1]: l.append(o + Vector2(p.x * espejo, -p.y) * k * 7.6); linea(h, l, Color(q[0], a * q[0].a), maxf(1.0, u * 0.5), 1.0)
