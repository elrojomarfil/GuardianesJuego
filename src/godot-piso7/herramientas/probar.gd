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
		RenderingServer.render_loop_enabled = i >= n - 5 # sin placa de video, dibujar lo que no se guarda es lo que más tarda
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
	if cual == "casas":
		j.con(j.tomero)
		j.partida.linterna = false
		for p: Array in [["tomero", [0, 6, 11]], ["vecino", [0, 5, 7]], ["galpon", [1, 6, 9]]]:
			j.pieza.entrar(p[0])
			for i: int in p[1]:
				j.pieza.elegida = i
				await cuadros(30)
				await foto("%s-%d" % [p[0], i])
		j.hud.mapa = true
		await cuadros(5)
		await foto("mapa")
		quit()
		return
	if cual in ["valle", "ente"]:
		j.pieza.cual = ""
		j._por_pasar.clear()
		j.poner_piso(Valle.NUMERO)
		j.partida.mochila = true
		j.partida.escopeta = true
		j.partida.con_escopeta = true
		j.partida.cartuchos = 15
		j.empezar_en_el_valle(1)
		await cuadros(30)
		await foto("valle-titulo")
		j.hud.capitulo_t = 5.3
		await cuadros(30)
		j.hud._dialogo = []
		j.partida.mochila = true
		j.partida.escopeta = true
		j.partida.con_escopeta = true
		j.partida.cartuchos = 15
		j.partida.visto.tutorialCompuerta = true
		j.partida.vida = 60.0
		j.planta._meta = 1000.0
		j.planta.agua = 1000.0
		j.planta.abiertas[0] = 1.0
		if cual == "ente":
			var en_te: Ente = j.planta.ente
			en("piso", 1700)
			await cuadros(30)
			en_te.despertar()
			for z in j.planta.enemigos:
				(z as Poseido).modo = "nada"
				z.visible = false
			for f: Array in [["dormido", 1880, 2], ["quieto", 1880, 60], ["escupe", 1850, 16], ["bajo", 1880, 40], ["alto", 1880, 57], ["golpe", 1960, 20], ["pie", 1900, 16], ["pie2", 1900, 26], ["pie3", 1900, 24], ["cintura", 1940, 48], ["cintura2", 1940, 20], ["zafa", 1940, 12], ["muere", 1850, 30], ["muere2", 1850, 26]]:
				var n: String = f[0]
				if n not in ["muere2", "pie2", "pie3", "cintura2", "zafa"]:
					en("piso", f[1])
					j.partida.vida = 60.0
				en_te._cd = 9.0
				if n not in ["muere2", "pie2", "pie3", "cintura2", "zafa"] and j._tiene:
					j.josefa.reiniciar(f[1])
					j.se_solto()
				if n in ["escupe", "bajo", "alto", "golpe", "pie", "cintura"]:
					en_te._limpia()
					en_te.ataca_con(n)
				elif n == "dormido":
					en_te.reiniciar()
				elif n == "zafa":
					j.josefa.zafo.emit(1, 0.0)
				elif n == "muere":
					en_te._muere()
				await cuadros(f[2])
				await foto("ente-" + n)
				if n == "dormido":
					en_te.despertar()
			quit()
			return
		for x: float in [300, 900, 1250, 1960, 3000, 3560]:
			en("valle", x)
			await cuadros(25)
			await foto("valle-%d" % x)
		quit()
		return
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
	if cual.begins_with("cap4"): # cap4-5, cap4-1, cap4-0, cap4-bajada, cap4-final y cap4-ataque
		var que := cual.trim_prefix("cap4-")
		j.pieza.cual = ""
		j._entra({"entra": "escalera", "piso": 5 if que in ["bajada", "final", "ataque"] else int(que), "de": 6, "vidas": 3, "vida": 6, "balas": 60, "armada": true, "pistola": true, "linterna": true, "apagado": true, "bateria": 300.0, "etapa": "muerto", "llaves": true, "piso6": true,
			"piso5": true, "cap4": true, "espe": true, "ramirez5": "huyo", "puerta_5b": true, "puerta_1b": true, "piso1": true, "hall": true, "hecho": {"entro5A": true, "tras5A": true, "placard": true}})
		await cuadros(60)
		j.hud._dialogo = []
		match que:
			"bajada", "final", "ataque":
				j.bajar_todo()
				await cuadros(40)
				var b: Bajada = j.bajada
				if que == "final": # derecho a la pelea del 1º
					b._eventos.clear()
					b._rubia = {"libre": true}
					b.va = 0.1
					b.t = 20.0
					await cuadros(2)
					b._r.van = 2
					b._musica_t = -1.0
					b.va = b._final_t - 1.0
				j.hud.tactil = true
				if que == "ataque": # sin disparar: cómo la agarra, dos veces, hasta que la mata
					b.va = b._cuando(Escalera.ARRIBA + 200.0) - 0.6
					b.t = 10.0
					for i in 1500:
						await cuadros(1)
						if not b._ataque.is_empty() and i % 4 == 0:
							await foto("ataque%04d" % i)
						if j._cayo_t > 0.8:
							break
					await foto("ataque9999")
					return
				var n := 0
				for i in 1800: # una foto cada tanto, y más seguido cuando se juega
					var tipo: String = b.barra.get("tipo", "")
					if b._apunta() and b._blanco != Vector2.INF and b.barra.t > 1.0:
						j.hud._dedo_palanca = 5
						j.hud._palanca = (b._blanco - b._hombro()).normalized()
						j.hud._accion_toco = b.barra.t > (1.2 if tipo == "final" else 3.0) and i % 20 == 0
					elif tipo == "forcejeo":
						j.hud._accion_toco = i % 4 == 0
					await cuadros(1)
					if i % (4 if b._r.get("muere", -1.0) >= 0.0 and b._r.muere < 3.0 else 9 if tipo in ["caza", "final"] else 45) == 0 or b._tiro > 0.05 and tipo != "forcejeo":
						await foto("bajada%03d" % n)
						n += 1
					if not b.visible:
						break
			"5":
				for q: Array in [["piso", 130.0], ["piso", 210.0], ["piso", 330.0], ["piso", 560.0], ["piso", 700.0], ["piso", 860.0], ["5A", 1120.0], ["5A", 1330.0], ["5A", 1480.0]]:
					en(q[0], q[1])
					await cuadros(26)
					j.hud._dialogo = []
					await foto("p5-%d" % q[1])
			"1":
				for x: float in [90.0, 230.0, 360.0, 560.0, 860.0]:
					en("piso", x)
					await cuadros(26)
					await foto("p1-%d" % x)
			"0":
				j.partida.ascensor = "nada"
				for x: float in [110.0, 300.0, 440.0, 700.0, 860.0]:
					en("piso", x)
					await cuadros(26)
					j.hud._dialogo = []
					await foto("p0-%d" % x)
				en("piso", 700)
				j.planta._se_la_lleva()
				for i in 5:
					await cuadros(26)
					j.hud._dialogo = []
					await foto("p0-monstruo%d" % i)
				j.planta.monstruo.libre = true
				j.planta.monstruo.vida = 1
				j.planta.monstruo.tiro(Vector2(580, 145), 5)
				for i in 5:
					await cuadros(28)
					await foto("p0-muere%d" % i)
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
