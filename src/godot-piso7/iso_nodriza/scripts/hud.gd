class_name IsoMHud
extends IsoSHud
## Las letras y los botones de siempre; cambian las armas de Josefa, los avisos sobre lo que se rompe, el menú y el final.

## Josefa lleva un arma sola, y recién despierta, ninguna.
func caja_arma() -> Rect2:
	var c := super.caja_arma(); if j.tomero and j.tomero != j.tom: c.size.y = (13.0 if j.tomero == j.jos else -2.0) * e
	return c
func limpia() -> void: _dice = []; _cartel_t = 0.0; _ayuda_t = 0.0; _cap_t = 99.0; foto_que = Callable()
func _las_armas(T: Iso5Tomero, m: float) -> void:
	if j.historia.boton_solo() != "": return
	if T == j.tom: super._las_armas(T, m); return
	if T == j.des: return
	var c := Rect2(5 * e, 17 * e, 58 * e, 13 * e); _px(c.position.x, c.position.y, c.size.x, c.size.y, Color(0.06, 0.05, 0.09, 0.55)); _px(c.position.x, c.position.y, 2 * e, 13 * e, Color("58d8f0"))
	var x := m + e; var y := c.position.y + 4 * e; _px(x, y + 2 * e, 13 * e, 2 * e, Color("c8d0d0")); _px(x + 3 * e, y, 7 * e, 2 * e, Color("58f0ff")); _px(x + 2 * e, y + 4 * e, 3 * e, 2 * e, Color("8a7a68")) # el arma
	var w := 32 * e; var k: float = j.jos.calor; var mal: bool = j.jos.trabada > 0.0; _px(x + 17 * e, y + e, w + 2 * e, 5 * e, Color(0.05, 0.05, 0.09, 0.85)); _px(x + 18 * e, y + 2 * e, w * k, 3 * e, (Color("ff5038") if fmod(_dice_t, 0.3) < 0.18 else Color("803028")) if mal else Color("58d8f0").lerp(Color("ffb050"), k))
## Lo que falta romper, arriba a la derecha: un cuadradito por cada cosa.
func _falta() -> void:
	var l: Array = j.historia.cuenta(); if l.is_empty(): return
	var x: float = size.x - (16.0 * e if not j.controles.dedos else j.controles.medida() * 0.36) - l[1] * 10 * e; for i in l[1]: _px(x + i * 10 * e, 8 * e, 8 * e, 8 * e, Color(0.05, 0.05, 0.08, 0.85)); _px(x + (i * 10 + 2) * e, 10 * e, 4 * e, 4 * e, (l[3] if l.size() > 3 else Color(0.3, 0.28, 0.3, 0.8)) if i < l[0] else l[2])
func _draw() -> void:
	super._draw(); if not j.tomero or j.titulo > 0.0: return
	if not j.historia.quieta(): _falta()
	for z in j.poseidos: if z is IsoMDron and z.estado == "ronda" and z.visto > 0.02: var p: Vector2 = j.en_pantalla(z.position + Vector3(0, 1.0, 0)); var w := 24 * e; _px(p.x - w / 2, p.y, w, 4 * e, Color(0.08, 0.05, 0.08, 0.8)); _px(p.x - w / 2 + e, p.y + e, (w - 2 * e) * z.visto, 2 * e, Color("e8c060").lerp(Color("ff4a30"), z.visto))
	if j.final_t > 1.6: _texto(Vector2(size.x / 2, size.y * 0.90), "TOCÁ PARA VOLVER AL MENÚ" if j.controles.dedos else "[E] VOLVER AL MENÚ", Color(0.3, 0.34, 0.44, clampf(j.final_t - 1.6, 0.0, 0.8)))
func _titulo() -> void:
	var a := clampf(j.titulo, 0, 1); _px(0, 0, size.x, size.y, Color(0.02, 0.02, 0.05, 0.40 * a)); var k := size.y / 216.0; _bloque("ADENTRO DE LA NAVE", size.y * 0.36, 40.0 * k, Color(0.89, 0.09, 0.12, a), 2.0 * k); _texto(Vector2(size.x / 2, size.y * 0.385), "MUESTRA: LA BATALLA, DE LOS DOS LADOS", Color(0.95, 0.9, 0.8, a))
	if not j.hud: return
	var o: Array = j.opciones(); for i in o.size(): var q: Rect2 = o[i]; _px(q.position.x, q.position.y, q.size.x, q.size.y, Color(0.05, 0.03, 0.05, 0.62 * a)); if i == j.elegido and not j.controles.dedos: _px(q.position.x, q.position.y, 2 * e, q.size.y, Color(0.92, 0.7, 0.34, a))
	for i in o.size(): _texto(Vector2(o[i].get_center().x, o[i].position.y + 2 * e), "%d. %s" % [i + 1, j.menu()[i][0]], Color(1, 0.93, 0.76, a))
