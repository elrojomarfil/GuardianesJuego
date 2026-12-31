class_name Iso8Hud
extends Iso5Hud
## Lo mismo que en el Cap. 5, más lo que lleva en la mochila, lo que hay en la casa y, con drones cerca, si lo tapan o no.

const DIBUJOS := {
	"agua": [["..#..", ".###.", ".###.", "#####", "#####", ".###."], Color("7ab8e0")],
	"comida": [[".###.", "#####", "#...#", "#...#", "#####", ".###."], Color("e0a050")],
	"remedios": [["..#..", "..#..", "#####", "#####", "..#..", "..#.."], Color("e06a60")],
	"pilas": [[".##..", "####.", "####.", "####.", "####.", "####."], Color("c8d058")]}
func _ready() -> void: super._ready()
func _texto(p: Vector2, s: String, c := Color("f2e6cc"), medio := true, k := 0.0) -> void: super._texto(p, s.replace("CAPÍTULO 5", "CAPÍTULO 8"), c, medio, k)
func _bolsa(x: float, y: float, titulo: String, l: Array) -> void:
	## l: [cuál, cuánto]
	if l.is_empty(): return
	var w := _ancho(titulo) + 6; for q in l: w += 9 + _ancho(str(q[1])) + 4
	_px(x, y, w * e, 13 * e, Color(0.06, 0.05, 0.09, 0.55)); _texto(Vector2(x + 3 * e, y), titulo, Color("c8c0b0"), false); x += (_ancho(titulo) + 6) * e
	for q in l: _icono(DIBUJOS[q[0]][0], Vector2(x, y + 4 * e), DIBUJOS[q[0]][1]); _texto(Vector2(x + 7 * e, y), str(q[1]), Color("f0dcb0"), false); x += (13 + _ancho(str(q[1]))) * e
func _draw() -> void:
	super._draw(); if not j.tomero or j.titulo > 0.0 or j.acaba > 0.0 or titula() or foto_que.is_valid(): return
	var h: Iso5Historia = j.historia
	if h is Iso8Refugio and not j.lejos:
		var y := 5 * e; var l: Array = h.bolsa(); var x := 72 * e + (0.0 if h.a_cuidar() == null else 60 * e)
		if l: _bolsa(x, y, "MOCHILA" if h.afuera() else "EN LA CASA", l)
	if h.has_method("drones") and not h.quieta():
		var cerca: bool = h.drones().any(func(d): return d.activo and d.foco.distance_to(j.tomero.pos) < 17.0)
		if cerca: var si := Iso8Ajustes.a_cubierto(j.mundo, j.tomero.pos, j.tomero.agachado); var p: Vector2 = j.en_pantalla(j.tomero.position + Vector3(0, 2.3, 0)) - Vector2(0, 8 * e); _texto(p, "A CUBIERTO" if si else "TE PUEDEN VER", Color("9fd8a8") if si else Color("ffb070"))
func _titulo() -> void:
	var a := clampf(j.titulo, 0, 1); _px(0, 0, size.x, size.y, Color(0.02, 0.02, 0.05, 0.42 * a)); var g := e * (3 if size.x > 420 * e else 2); _texto(Vector2(size.x / 2, size.y * 0.2), "OCHO DÍAS", Color(1, 0.9, 0.7, a), true, g); _texto(Vector2(size.x / 2, size.y * 0.2 + 13 * g), "CAP. 8, MUESTRA EN VISTA ISOMÉTRICA", Color(0.95, 0.9, 0.8, a))
	var o: Array = j.opciones(); for i in o.size(): var q: Rect2 = o[i]; _px(q.position.x, q.position.y, q.size.x, q.size.y, Color(0.05, 0.03, 0.05, 0.62 * a)); if i == j.elegido and not j.controles.dedos: _px(q.position.x, q.position.y, 2 * e, q.size.y, Color(0.92, 0.7, 0.34, a))
	for i in o.size(): _texto(Vector2(o[i].get_center().x, o[i].position.y + 2 * e), j.menu()[i][0], Color(1, 0.93, 0.76, a))
