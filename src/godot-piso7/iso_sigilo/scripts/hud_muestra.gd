class_name IsoSHudMuestra
extends IsoSHud
## El título y el final de la muestra.

func _ready() -> void: super._ready(); cierre = "ACÁ TERMINA LA MUESTRA. TOCÁ PARA VOLVER AL MENÚ"
func _titulo() -> void:
	var a := clampf(j.titulo, 0, 1); _px(0, 0, size.x, size.y, Color(0.02, 0.02, 0.05, 0.42 * a)); var g := e * (3 if size.x > 420 * e else 2); _texto(Vector2(size.x / 2, size.y * 0.22), "SIN QUE TE VEAN", Color(1, 0.9, 0.7, a), true, g); _texto(Vector2(size.x / 2, size.y * 0.22 + 14 * g), "MUESTRA: SIGILO Y ZOMBIES CON PESO", Color(0.95, 0.9, 0.8, a))
	var o: Array = j.opciones(); for i in o.size(): var q: Rect2 = o[i]; _px(q.position.x, q.position.y, q.size.x, q.size.y, Color(0.05, 0.03, 0.05, 0.62 * a)); if i == j.elegido and not j.controles.dedos: _px(q.position.x, q.position.y, 2 * e, q.size.y, Color(0.92, 0.7, 0.34, a))
	for i in o.size(): _texto(Vector2(o[i].get_center().x, o[i].position.y + 2 * e), j.menu()[i][0], Color(1, 0.93, 0.76, a))
