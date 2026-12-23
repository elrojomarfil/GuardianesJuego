class_name Brillos
extends Node2D
## Lo que brilla solo y va sumado encima: la mira, el tiro que viaja, el fogonazo y los ojos verdes de Ramírez.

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
	for q in juego.estela: # lo que deja atrás al esquivar
		var r2 := Rect2((q.en as Vector2) + o, (q.cuadro as Rect2).size)
		if q.espejo:
			r2.size.x *= -1.0
		draw_texture_rect_region(j.silueta.texture, r2, q.cuadro, Color(0.3, 0.42, 0.75) * (q.vida / 0.28) * 0.55)
	var l := Vector2(j.lampara.x, j.lampara.y) + o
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
	var r := juego.ramirez
	if r.visible and r.modo == "ataca" and r.t > 0.16 and r.t < 0.36: # la garra en alto avisa el golpe
		var g := r.garra() + o
		var f := 1.0 - absf(r.t - 0.26) / 0.1
		halo(g, 9.0 * f, Color(0.5, 0.42, 0.3) * f)
		for i in range(-3, 4):
			punto(g + Vector2(i, 0), Color(1, 0.94, 0.8) * f * (1.0 - absf(i) / 4.0))
			punto(g + Vector2(0, i), Color(1, 0.94, 0.8) * f * (1.0 - absf(i) / 4.0))
	if r.visible and (r.vivo() or r.modo == "rendido"):
		var c := r.ojos() + o
		var luz := juego.alumbra(r.ojos()) # como los de un animal: devuelven la luz de la linterna
		for i in 5:
			var k := 0.55 + 0.35 * sin(t * 5.0 + i) + luz * 0.5
			punto(c + Vector2(sin(i * 2.3) * 7.0, cos(i * 1.7) * 4.0), Color(0.43 * k, k, 0.63 * k))
		halo(c, 12.0 + luz * 4.0, Color(0.05, 0.16, 0.09) * (1.0 + luz * 0.7))
