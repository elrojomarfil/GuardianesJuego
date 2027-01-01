class_name IsoSHud
extends Iso5Hud
## Lo del sigilo en la pantalla: un ojo que dice si lo están por ver y cuánta luz le da, las botellas que quedan y la curva de la que está por tirar.

const OJO := [["...........", "...........", "...........", "#.........#", ".#########.", "..#..#..#..", "..........."], ["...........", "...#####...", ".##.....##.", "#...###...#", ".##.....##.", "...#####...", "..........."], ["...#####...", ".##.....##.", "#...###...#", "#..#####..#", "#...###...#", ".##.....##.", "...#####..."]]
const BOTELLA := [".##.", ".##.", ".##.", "####", "####", "####", "####", "####"]
var _sospecha := 0.0

func _tactil() -> void:
	super._tactil(); if j.apuntando or not j.puede_ahorcar() or j.historia.quieta(): return
	var k: Iso5Controles = j.controles; draw_arc(k.lugar_tiro(), k.medida() * 0.115, 0, TAU, 48, Color("ff6a4a"), maxf(2.0, e * 1.5), true)
func avanza(dt: float) -> void:
	var s := 0.0; if j.hay_sigilo(): for z: Iso5Poseido in j.poseidos: if z.vivo() and z.pos.distance_to(j.tomero.pos) < 34.0: s = maxf(s, 1.0 if z.estado in ["alerta", "busca", "ataca", "agarra", "traspie"] else z.alerta)
	_sospecha = move_toward(_sospecha, s, dt * 4.0); super.avanza(dt)
## Las frases de los voluntarios, arriba de cada uno, sin salirse de la pantalla.
func _lo_que_dicen() -> void:
	if hablando() or j.pausado: return
	for o in j.historia.amigos:
		if not o is IsoSVoluntario or o.dicho_t <= 0.0 or not o.visible: continue
		var p: Vector2 = j.en_pantalla(o.position + Vector3(0, 2.15, 0)); var w := _ancho(o.dicho) * e; p.x = clampf(p.x, w / 2 + 6 * e, size.x - w / 2 - 6 * e); p.y = clampf(p.y - 12 * e, 48 * e, size.y - 24 * e); var a := clampf(o.dicho_t * 3.0, 0.0, 1.0)
		_px(p.x - w / 2 - 4 * e, p.y - e, w + 8 * e, 14 * e, Color(0.05, 0.04, 0.07, 0.72 * a)); _texto(p, o.dicho, Color(0.95, 0.9, 0.8, a))
func debajo() -> float: return 14.0 * e if j.hay_sigilo() else 0.0
func _draw() -> void:
	super._draw(); if not j.tomero or j.titulo > 0.0 or j.acaba > 0.0 or j.historia == null: return
	var T: IsoSTomero = j.tomero; var m := 8.0 * e; var y := caja_arma().end.y + 4 * e # debajo de las dos armas
	if j.hay_sigilo():
		var k := Color("ff6a4a") if _sospecha > 0.95 else Color("ffd24a") if _sospecha > 0.08 else Color("b8c4d8"); _px(5 * e, y - 2 * e, 58 * e, 12 * e, Color(0.06, 0.05, 0.09, 0.55)); _icono(OJO[2 if _sospecha > 0.95 else 1 if _sospecha > 0.08 else 0], Vector2(m, y + e), k)
		var x := m + 15 * e; _px(x, y + 2 * e, 36 * e, 2 * e, Color(0.2, 0.2, 0.28, 0.9)); _px(x, y + 2 * e, 36 * e * clampf(_sospecha, 0, 1), 2 * e, k) # arriba, cuánto lo vieron; abajo, cuánta luz le da
		for i in 6: _px(x + i * 6 * e, y + 6 * e, 5 * e, 2 * e, Color("f0dcb0") if i < roundi(j.luz_de_tomero * 6.0) else Color(0.2, 0.2, 0.28, 0.9))
	_lo_que_dicen()
	if j.hay_sigilo(): for i in T.botellas: _icono(BOTELLA, Vector2(m + (62 + i * 7) * e, 19 * e), Color("7fc07a"))
	if j.apunta_botella: var de := T.position + Vector3(T.mira.x * 0.35, 1.6, T.mira.y * 0.35); for i in range(1, 13): var p: Vector2 = j.en_pantalla(j.arco(de, j.cae_en, i / 13.0)).round(); _px(p.x - e, p.y - e, 2 * e, 2 * e, Color(0.8, 0.95, 0.7, 0.75))
