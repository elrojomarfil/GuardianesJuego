extends "res://iso_valle/herramientas/probar.gd"
func _corre(cual: String) -> void:
	await cuadros(5)
	j.hud.tactil = false
	j.empezar_en_el_valle(1)
	await cuadros(10)
	j.hud.capitulo_t = 5.3
	await cuadros(20)
	j.hud._dialogo = []
	await call(cual)
	quit()
func _nada() -> void:
	for e in j.planta.enemigos: e.modo = "nada"; e.visible = false
	j.hud.visible = false
	j.josefa.visible = false
	j.tomero.visible = false
	j.tomero.silueta.visible = false
func valle() -> void:
	_nada()
	for x in [300, 610, 1240, 1805, 2040, 2700, 3557]:
		en("piso", x)
		j.cam_x = x - j.ancho / 2.0
		await cuadros(40)
		_nada()
		await cuadros(3)
		await foto("v-%d" % x)
func nodriza() -> void:
	j.planta.capitulo = 2
	_nada()
	for q in [[0.0, "a"], [6.0, "b"], [240.0, "c"], [480.0, "d"]]:
		en("piso", 2500)
		j.planta.pista._nave_t = q[0]
		j.partida.visto.nodriza = true
		await cuadros(40)
		_nada()
		await cuadros(3)
		await foto("n-" + q[1])
func piezas() -> void:
	for p in ["tomero", "vecino", "galpon"]:
		en("piso", 400)
		j.pieza.entrar(p)
		j.hud.visible = false
		await cuadros(50)
		await foto("z-" + p)
func _sin_ente() -> void:
	j.planta.ente.modo = "muerto"
	j.planta.ente._pedazos.clear()
	j.planta.ente.visible = false
func casas() -> void:
	_nada(); _sin_ente()
	for x in [900, 1240, 1500, 1805, 2700, 3557, 3200]:
		en("piso", x)
		j.cam_x = x - j.ancho / 2.0
		await cuadros(40)
		_nada(); _sin_ente()
		await cuadros(3)
		await foto("v-%d" % x)
func cielo() -> void:
	_nada(); _sin_ente()
	for q in [[1, 0.0, "a"], [2, 6.0, "b"], [2, 240.0, "c"], [2, 480.0, "d"]]:
		j.planta.capitulo = q[0]
		en("piso", 2300)
		j.planta.pista._nave_t = q[1] if q[0] == 2 else -1.0
		j.partida.visto.nodriza = true
		await cuadros(40)
		for i in 6:
			_nada(); _sin_ente()
			await cuadros(9)
			await foto("n-%s%d" % [q[2], i])
func cabina() -> void:
	var a: Aerodromo = j.planta.pista
	j.planta.capitulo = 2
	_nada(); _sin_ente()
	j.partida.cargados = 2
	j.partida.mapa = true
	en("piso", 2690)
	a._nave_t = 9.0
	await cuadros(20)
	a._subir()
	await cuadros(60)
	j.hud._dialogo = []
	j.hud.visible = false
	var c = j.pieza.cabina
	for i in j.pieza.cosas().size(): print(j.pieza.cosas()[i][0], " ", j.pieza.recuadro(i, j.ancho), " ancho ", j.ancho)
	for q in [[false, false, false, "0"], [true, false, false, "l"], [true, true, false, "lc"], [true, true, true, "lca"], [true, false, true, "la"], [false, true, false, "c"], [false, false, true, "a"], [false, true, true, "ca"]]:
		c.llave = q[0]; c.cebado = q[1]; c.acel = q[2]
		j.pieza._mira = Vector3.ZERO
		await cuadros(20)
		await foto("k-" + q[3])
	a.fase = "pista"
	j.pieza.entrar("cabina")
	for co in [0.0, 30.0, -30.0]:
		for i in 20:
			c.corrida = co; j.hud._dialogo = []; j.hud.visible = false
			await cuadros(1)
		RenderingServer.render_loop_enabled = true
		await cuadros(5)
		c.corrida = co
		await foto("k-pista%d" % co)
var tapa := []
func _antes() -> void:
	for n in tapa: if is_instance_valid(n): n.visible = false
	j.hud.visible = false
func cielo2() -> void:
	RenderingServer.frame_pre_draw.connect(_antes)
	tapa = [j.josefa, j.tomero, j.tomero.silueta, j.planta.ente] + j.planta.enemigos
	_sin_ente()
	for q in [[1, -1.0, "a"], [2, 1.0, "b"], [2, 200.0, "c"], [2, 480.0, "d"]]:
		j.planta.capitulo = q[0]
		_nada()
		en("piso", 2200)
		j.planta.pista._nave_t = q[1]
		j.partida.visto.nodriza = true
		await cuadros(40)
		for i in 14:
			await cuadros(11)
			await foto("m-%s%02d" % [q[2], i])
func cabina2() -> void:
	RenderingServer.frame_pre_draw.connect(_antes)
	tapa = [j.josefa, j.tomero, j.tomero.silueta, j.planta.ente]
	var a: Aerodromo = j.planta.pista
	j.planta.capitulo = 2
	_nada(); _sin_ente()
	j.partida.cargados = 2
	j.partida.mapa = true
	en("piso", 2690)
	a._nave_t = 480.0
	await cuadros(20)
	a._subir()
	await cuadros(60)
	var c = j.pieza.cabina
	for fa in ["arranque", "pista"]:
		if fa == "pista": a.fase = "pista"; j.pieza.entrar("cabina")
		for que in ["negro", "blanco", "afuera"]:
			tapa = tapa.slice(0, 4) + ([j.planta] if que != "afuera" else [j.pieza])
			RenderingServer.set_default_clear_color(Color.WHITE if que == "blanco" else Color.BLACK)
			for i in 20: c.corrida = 0.0; j.hud._dialogo = []; await cuadros(1)
			RenderingServer.render_loop_enabled = true
			for i in 5: c.corrida = 0.0; await process_frame
			await foto("q-%s-%s" % [fa, que])
