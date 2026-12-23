extends SceneTree
## Corre la prueba sola, la lleva a cada momento y guarda fotos.  godot --path . -s herramientas/probar.gd -- carpeta [momento]
var j: Node
var dir := ""

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	dir = a[0]
	j = (load("res://escenas/juego.tscn") as PackedScene).instantiate()
	root.add_child(j)
	_corre(a[1] if a.size() > 1 else "")

func cuadros(n: int) -> void:
	for i in n:
		await process_frame

func foto(n: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [dir, n])
	print("foto ", n, " cuadro ", Engine.get_process_frames(), " ", Performance.get_monitor(Performance.TIME_FPS))

func en(zona: String, x: float) -> void:
	j.zona = zona
	j.josefa.px = x
	j.cam_x = x - 140.0

func _corre(cual: String) -> void:
	await cuadros(5)
	if cual in ["", "titulo"]:
		await foto("titulo")
	j.hud.tactil = "tactil" in OS.get_cmdline_user_args()
	j._empieza()
	await cuadros(30)
	j.hud._dialogo = []
	j.set_process(true)
	if cual in ["", "josefa"]:
		await cuadros(20)
		await foto("josefa-antes")
		j.pieza.elegida = 5
		await cuadros(40)
		await foto("josefa-antes2")
		j.partida.apagado = true
		await cuadros(20)
		await foto("josefa-corte")
		j.partida.linterna = true
		for i in [8, 1]:
			j.pieza.elegida = i
			await cuadros(40)
			await foto("josefa-linterna%d" % i)
	j.partida.apagado = true
	j.partida.linterna = true
	if cual in ["", "ramirez"]:
		j.pieza.entrar("ramirez")
		await cuadros(40)
		await foto("ramirez")
		for i in [3, 6, 8]:
			j.pieza.elegida = i
			await cuadros(40)
			await foto("ramirez%d" % i)
	if cual == "espe":
		j.pieza.entrar("espe")
		await cuadros(40)
		for i in 6:
			j.pieza.elegida = i
			await cuadros(30)
			await foto("espe%d" % i)
		j.partida.hecho.placard = true
		j.pieza.elegida = 0
		await cuadros(30)
		await foto("espe-abierto")
		j.pieza._con_espe()
		await cuadros(30)
		await foto("espe-cerca")
		j.hud._dialogo = []
		j.hud.de_cerca = false
	if cual == "hernan":
		j.pieza.entrar("hernan")
		await cuadros(40)
		for i in 9:
			j.pieza.elegida = i
			await cuadros(30)
			await foto("hernan%d" % i)
		j.hud.pizarra = true
		await cuadros(20)
		await foto("pizarra")
		j.hud.pizarra = false
	j.pieza.cual = ""
	j.partida.pistola = true
	j.partida.armada = true
	j.partida.balas = 15
	if cual in ["", "7b"]:
		en("piso", 120)
		await cuadros(40)
		await foto("7b")
	if cual in ["", "cuerpo"]: # golpes y cuerpo a tierra
		en("piso", 190)
		j.hud.tactil = true
		for p: Array in [["patada", "ataque", 2, 0.22, false], ["tierra", "pecho", -1, 0.0, true], ["agachada", "agachado", -1, 0.0, true]]:
			await cuadros(30)
			j.josefa.set_process(false)
			j.partida.armada = p[4]
			for i in 6:
				j.josefa.estado = p[1]
				j.josefa._combo = p[2]
				j.josefa.t = p[3]
				j.josefa.quieta = false
				await process_frame
				j.josefa.estado = p[1]
				j.josefa.t = p[3]
				j.josefa._combo = p[2]
				j.josefa._dibuja()
			await foto(p[0])
			j.josefa.estado = "quieto"
		j.partida.pilas = 1
		j.partida.botiquines = 1
		j.partida.armada = true
		j.hud.mochila.abrir()
		await foto("bandolera")
		j.hud.mochila.cerrar()
		j.hud.tutorial()
		await cuadros(30)
		await foto("tarjeta")
		j.hud._tutorial = false
	j.partida.puerta_b = true
	j.partida.llaves = true
	if cual in ["", "pasillo"]:
		en("piso", 690)
		await cuadros(40)
		await foto("pasillo")
	j.partida.puerta_a = true
	j.partida.etapa = "encerrado"
	j.planta.prox_golpe = 1e9
	if cual in ["", "7a"]:
		en("7A", 1180)
		await cuadros(40)
		await foto("7a")
	if cual in ["", "sillon"]:
		en("7A", 1062)
		j.cam_x = 1000.0
		await cuadros(40)
		await foto("sillon")
	if cual in ["", "pelea"]:
		en("7A", 1330)
		j.partida.banio = true
		j.planta.sale_ramirez()
		await cuadros(45)
		await foto("pelea")
		for d: Array in [[70.0, "cerca"], [130.0, "lejos"]]: # cómo le pega la linterna
			for i in 12:
				j.ramirez.modo = "piso"
				j.ramirez.x = j.josefa.centro() + d[0]
				j.josefa.mirando = 1
				j.josefa.inmune = 0.0
				j.josefa.estado = "quieto"
				await process_frame
			await foto("ramirez-" + d[1])
		j.ramirez._revienta_prueba() if j.ramirez.has_method("_revienta_prueba") else j.ramirez._muere()
		await cuadros(40)
		await foto("revienta")
	if cual == "escalera":
		j.poner_piso(6)
		j.hud._dialogo = []
		for sube: bool in [false, true]:
			j.por_la_escalera(["7", "6"], sube, func() -> void: j._llega_por_la_escalera(6, 7))
			await cuadros(25)
			for i in 7:
				await cuadros(38)
				await foto("escalera-%s%d" % ["s" if sube else "b", i])
			j.escalera.va = 100.0
			await cuadros(20)
	if cual.begins_with("6"): # el piso 6, por partes
		j.poner_piso(6)
		j.hud._dialogo = []
		j.partida.piso6 = true
		j.partida.hecho.entro6B = true
		for q: Array in [["6a", "piso", 60], ["6b", "piso", 250], ["6c", "piso", 420], ["6d", "piso", 640], ["6e", "piso", 850], ["6f", "6A", 1040], ["6g", "6A", 1220], ["6h", "6A", 1400]]:
			if cual not in ["6", q[0]]:
				continue
			en(q[1], q[2])
			await cuadros(40)
			j.hud._dialogo = []
			await foto(q[0])
	if cual in ["empuja", "frente", "techo", "remate"]: # la pelea cuadro por cuadro, con punos o con la pistola
		j.partida.banio = true
		j.partida.armada = "punos" not in OS.get_cmdline_user_args()
		en("7A", 1240)
		j.partida.etapa = "vivo"
		var r: Ramirez = j.ramirez
		r.aparece()
		r.x = j.josefa.centro() + (45.0 if cual != "techo" else 10.0)
		r.espera = 0.0
		r._agarro = false
		if cual == "remate":
			r.vida = 0
			r._se_rinde()
		elif cual == "techo":
			r.modo = "acecha"
			r.t = 0.2
		else:
			r.modo = "agarra"
			r.t = 0.0
		for i in 150:
			if cual == "empuja" and i == 8:
				j.hud._empuja = true
			elif cual == "remate" and i == 12:
				j.hud._accion_toco = true
			elif j.josefa.estado == "agarrada" and i > 30:
				if cual == "techo":
					j.hud._dedo_palanca = 9
					j.hud._palanca = Vector2(0.9 if i % 20 < 10 else -0.9, 0)
				else:
					j.hud._accion_toco = i % 8 == 0
			else:
				j.hud._dedo_palanca = -1
			await process_frame
			if i % 5 == 0:
				await foto("%s-%03d" % [cual, i])
	quit()
