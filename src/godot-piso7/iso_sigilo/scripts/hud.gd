class_name IsoSHud
extends Iso5Hud
## Lo del sigilo en la pantalla: un ojo que dice si lo están por ver y cuánta luz le da, las botellas que quedan y la curva de la que está por tirar.

const OJO := [["...........", "...........", "...........", "#.........#", ".#########.", "..#..#..#..", "..........."], ["...........", "...#####...", ".##.....##.", "#...###...#", ".##.....##.", "...#####...", "..........."], ["...#####...", ".##.....##.", "#...###...#", "#..#####..#", "#...###...#", ".##.....##.", "...#####..."]]
const BOTELLA := [".##.", ".##.", ".##.", "####", "####", "####", "####", "####"]
var _sospecha := 0.0

func _ready() -> void: super._ready(); cierre = "ACÁ TERMINA LA MUESTRA. TOCÁ PARA VOLVER AL MENÚ"
func _titulo() -> void:
	var a := clampf(j.titulo, 0, 1); _px(0, 0, size.x, size.y, Color(0.02, 0.02, 0.05, 0.42 * a)); var g := e * (3 if size.x > 420 * e else 2); _texto(Vector2(size.x / 2, size.y * 0.22), "SIN QUE TE VEAN", Color(1, 0.9, 0.7, a), true, g); _texto(Vector2(size.x / 2, size.y * 0.22 + 14 * g), "MUESTRA: SIGILO Y ZOMBIES CON PESO", Color(0.95, 0.9, 0.8, a))
	var o: Array = j.opciones(); for i in o.size(): var q: Rect2 = o[i]; _px(q.position.x, q.position.y, q.size.x, q.size.y, Color(0.05, 0.03, 0.05, 0.62 * a)); if i == j.elegido and not j.controles.dedos: _px(q.position.x, q.position.y, 2 * e, q.size.y, Color(0.92, 0.7, 0.34, a))
	for i in o.size(): _texto(Vector2(o[i].get_center().x, o[i].position.y + 2 * e), j.menu()[i][0], Color(1, 0.93, 0.76, a))
func _tactil() -> void:
	super._tactil(); if j.apuntando or not j.puede_ahorcar() or j.historia.quieta(): return
	var k: Iso5Controles = j.controles; draw_arc(k.lugar_tiro(), k.medida() * 0.115, 0, TAU, 48, Color("ff6a4a"), maxf(2.0, e * 1.5), true)
func avanza(dt: float) -> void:
	var s := 0.0; for z: Iso5Poseido in j.poseidos: if z.vivo(): s = maxf(s, 1.0 if z.estado in ["alerta", "busca", "ataca", "agarra", "traspie"] else z.alerta)
	_sospecha = move_toward(_sospecha, s, dt * 4.0); super.avanza(dt)
func _draw() -> void:
	super._draw(); if not j.tomero or j.titulo > 0.0 or j.acaba > 0.0 or j.historia == null: return
	var T: IsoSTomero = j.tomero; var m := 8.0 * e; var y := 34.0 * e
	if j.historia.modo == 0:
		var k := Color("ff6a4a") if _sospecha > 0.95 else Color("ffd24a") if _sospecha > 0.08 else Color("b8c4d8"); _px(5 * e, y - 2 * e, 58 * e, 12 * e, Color(0.06, 0.05, 0.09, 0.55)); _icono(OJO[2 if _sospecha > 0.95 else 1 if _sospecha > 0.08 else 0], Vector2(m, y + e), k)
		var x := m + 15 * e; _px(x, y + 2 * e, 36 * e, 2 * e, Color(0.2, 0.2, 0.28, 0.9)); _px(x, y + 2 * e, 36 * e * clampf(_sospecha, 0, 1), 2 * e, k) # arriba, cuánto lo vieron; abajo, cuánta luz le da
		for i in 6: _px(x + i * 6 * e, y + 6 * e, 5 * e, 2 * e, Color("f0dcb0") if i < roundi(j.luz_de_tomero * 6.0) else Color(0.2, 0.2, 0.28, 0.9))
	if j.historia.modo < 2: for i in T.botellas: _icono(BOTELLA, Vector2(m + (62 + i * 7) * e, 19 * e), Color("7fc07a"))
	if j.apunta_botella: var de := T.position + Vector3(T.mira.x * 0.35, 1.6, T.mira.y * 0.35); for i in range(1, 13): var p: Vector2 = j.en_pantalla(j.arco(de, j.cae_en, i / 13.0)).round(); _px(p.x - e, p.y - e, 2 * e, 2 * e, Color(0.8, 0.95, 0.7, 0.75))
