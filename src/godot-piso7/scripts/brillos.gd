class_name Brillos
extends Node2D
## Lo que brilla solo y va sumado encima: la mira, el tiro que viaja, el fogonazo y los ojos verdes de los enemigos.

var juego: Juego
var tiros: Array[Dictionary] = []
var _halo := GradientTexture2D.new()

func _ready() -> void:
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = m
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(0, 0, 0, 1))
	_halo.gradient = g
	_halo.fill = GradientTexture2D.FILL_RADIAL
	_halo.fill_from = Vector2(0.5, 0.5)
	_halo.fill_to = Vector2(1.0, 0.5)
	_halo.width = 32
	_halo.height = 32

func halo(p: Vector2, r: float, c: Color) -> void:
	draw_texture_rect(_halo, Rect2(p - Vector2(r, r), Vector2(r, r) * 2.0), false, c)

func punto(p: Vector2, c: Color, s := 1.0) -> void:
	draw_rect(Rect2(p.floor(), Vector2(s, s)), c)

func _process(dt: float) -> void:
	for i in range(tiros.size() - 1, -1, -1):
		tiros[i].vida -= dt
		if tiros[i].vida <= 0.0:
			tiros.remove_at(i)
	queue_redraw()

func _draw() -> void:
	var o := Vector2(-juego.cam_x, 0)
	var j := juego.josefa
	var t := juego.tiempo
	var l := Vector2(j.lampara.x, j.lampara.y) + o
	if j.alumbra_al_andar() and not j.de_la_mano() and not juego.volando() and juego._negro < 0.6:
		punto(l - Vector2(1, 1), Color(1, 0.94, 0.82, 0.8), 2)
		halo(l, 7, Color(0.5, 0.45, 0.36))
	if j.apunta:
		var b := j.boca() + o
		var d := Vector2(cos(j.angulo) * j.mirando, -sin(j.angulo))
		for i in range(4, 70, 3):
			var k := (0.35 + 0.15 * sin(t * 8.0)) * (1.0 - i / 70.0)
			punto(b + d * i, Color(1.0 * k, 0.75 * k, 0.47 * k))
	for q in tiros:
		var p: Vector2 = (q.a as Vector2).lerp(q.b, 1.0 - q.vida / 0.09) + o
		punto(p, Color(1, 0.88, 0.67))
		punto(p - q.d * 2.0, Color(0.5, 0.4, 0.28))
	if juego.fogonazo > 0.0:
		halo(j.boca() + o, 26, Color(1, 0.78, 0.47) * juego.fogonazo)
	var suyos: Array = juego.lo_que_brilla()
	for q: Array in suyos:
		if q.size() == 4: # un rayo: de dónde, hasta dónde, color y ancho
			draw_line(q[0] + o, q[1] + o, (q[2] as Color) * 0.5, q[3] * 3.0)
			draw_line(q[0] + o, q[1] + o, q[2], q[3])
			draw_line(q[0] + o, q[1] + o, Color(0.9, 1, 0.94) * (q[2] as Color).g, q[3] * 0.4)
			continue
		if q.size() == 5: # un cono de luz: de dónde, hasta dónde, color y ancho en cada punta
			var a: Vector2 = q[0] + o
			var b: Vector2 = q[1] + o
			var w := (b - a).orthogonal().normalized()
			for k: float in [1.0, 0.55]: # el borde se deshace: uno ancho y flojo, otro angosto adentro
				var c0: Color = (q[2] as Color) * 0.6
				draw_polygon([a + w * q[3] * k, a - w * q[3] * k, b - w * q[4] * k, b + w * q[4] * k], [c0, c0, c0 * 0.35, c0 * 0.35])
			continue
		halo(q[0] + o, q[1], q[2])
		punto(q[0] + o, (q[2] as Color) * 2.0)
	if juego.en_escalera() or juego.volando() or juego.en_portada() and not juego.planta.visible:
		return
	for q: Enemigo in juego.planta.enemigos:
		if not q.visible or q.zona != juego.zona:
			continue
		if q.ojos() == Vector2.INF:
			continue
		var c := juego.al_plano(Vector4(q.ojos().x, q.ojos().y, q.hondo, 0.0)) + o # con lo cerca o lejos que esté
		var luz := juego.alumbra(q.ojos()) # como los de un animal: devuelven la luz de la linterna
		if q is Ramirez:
			for i in 5:
				var k := 0.55 + 0.35 * sin(t * 5.0 + i) + luz * 0.5
				punto(c + Vector2(sin(i * 2.3) * 7.0, cos(i * 1.7) * 4.0), Color(0.43 * k, k, 0.63 * k))
			halo(c, 12.0 + luz * 4.0, Color(0.05, 0.16, 0.09) * (1.0 + luz * 0.7))
		else:
			halo(c, 5.0 + luz * 3.0, Color(0.04, 0.2, 0.09) * (0.8 + 0.2 * sin(t * 4.0 + q.x) + luz * 0.8))
