extends "res://herramientas/probar.gd"
## Fotos del Cap. 6.  xvfb-run godot --path . -s herramientas/probar_cap6.gd -- carpeta [titulo|biblia|centro|espana|llega|vecinos|iglesia|duerme|cuadro|horas|ayuda|bancos|horda|sacristia|patio|salida|portada] [sinpaleta]

func _corre(cual: String) -> void:
	await cuadros(5)
	j.hud.tactil = "tactil" in OS.get_cmdline_user_args()
	if cual == "portada":
		j.menu.tapado = false
		j._muestra(6)
		await cuadros(700)
		await foto("portada")
		quit()
		return
	j.empezar_capitulo(6)
	if cual == "titulo":
		j.hud.callar()
		j.titulo_de_capitulo(6, "MATEO\n27:52-53", Callable(), false)
		await cuadros(45)
		await foto("titulo")
		quit()
		return
	await cuadros(10)
	j.hud.callar()
	j.hud.capitulo_t = -1.0
	match cual:
		"centro":
			await _va(24, 2, "piso", [240, 620, 1000, 1500, 1990, 2300, 2600, 2900, 3310, 3680])
		"espana": # Av. España, como en las fotos de Cris
			await _va(24, 2, "piso", [430, 640, 860, 1210, 1400, 1560, 1720, 1960, 2250, 2400, 2550, 2700, 2850, 3000, 3150, 3290, 3420])
		"llega": # caminando de verdad hasta la puerta de la basílica: el horizonte no se mueve
			j.partida.visto.c6Acequia = true # si no, la charla de la acequia se corta y Espe queda señalando
			await _va(24, 2, "piso", [2900])
			for e: Enemigo in j.planta.enemigos:
				e.visible = false
				e.modo = "nada"
			_derecha(true)
			var hasta := Time.get_ticks_msec() + 300000
			var n := 0
			while j.josefa.centro() < Centro.IGLESIA - 3.0 and Time.get_ticks_msec() < hasta:
				await cuadros(3)
				await foto("llega%03d" % n)
				n += 1
			_derecha(false)
			for i in 16:
				await cuadros(3)
				await foto("llega%03d" % (n + i))
		"cuadra": # la cuadra entera, de a tiritas, para pegarlas una al lado de la otra
			await _va(24, 2, "piso", [])
			j.hud.visible = false
			for e: Enemigo in j.planta.enemigos:
				e.visible = false
				e.modo = "nada"
			for q: Node in [j.josefa, j.nena, j.josefa.silueta, j.nena.silueta].filter(func(n: Variant) -> bool: return n != null):
				for m: Node in [q] + q.find_children("*", "VisualInstance3D", true, false):
					if m is VisualInstance3D:
						(m as VisualInstance3D).layers = 0
				if q is CanvasItem:
					(q as CanvasItem).self_modulate.a = 0.0
			for i in 143:
				j.josefa.px = 200.0 + i * 24.0
				j.cam_x = 200.0 + i * 24.0 - j.ancho / 2.0
				j.josefa.quieta = true
				await cuadros(3)
				await foto("tira%03d_%d" % [i, roundi(j.cam_x * 10.0)])
		"vecinos":
			await _va(24, 0, "piso", [])
			await _habla("vecinos", 250)
			j.partida.c6 = 1
			await _habla("rubia", 430)
			await _habla("grupo", 910)
			await _habla("acequia", 1830)
			await cuadros(20)
			await foto("acequia-hombros")
		"iglesia":
			await _va(25, 10, "piso", [90, 330, 600, 900, 1224, 1352, 1500])
		"biblia":
			await _va(25, 11, "piso", [571])
			j.hud.mostrar_libro("c6Versiculo", Callable())
			await cuadros(80)
			await foto("biblia")
		"duerme":
			await _va(25, 10, "sacristia", [2060])
			j.planta._se_acuestan()
			while not j.planta._duerme or j._negro > 0.03:
				await cuadros(1)
			await cuadros(6)
			await foto("duerme")
		"cuadro":
			await _va(25, 11, "sacristia", [2160])
			j.planta._cuadro()
			await cuadros(80)
			await foto("cuadro-cerca")
			var f: Callable = j.hud._al_cerrar
			j.hud.foto = false
			f.call()
			await cuadros(60)
			j.hud._letras = 999.0
			await cuadros(3)
			await foto("cuadro-dicen")
		"horas": # la luz de los vitrales no se mueve ni se apaga mientras camina, a ninguna hora
			for n: int in [0, 2, 3]:
				for i in n:
					j.partida.hecho["c6Pide%d" % i] = true
				await _va(25, 11, "piso", [])
				j.planta._busca = false
				j.planta._noche = [0.0, 0.3, 0.6, 0.9][n]
				for x: int in [430, 530, 630, 730, 1130]:
					j.josefa.px = x - 22.0
					j.nena.venir(true)
					j.cam_x = x - 170.0
					await cuadros(30)
					j.hud.callar()
					await foto("horas%d-%04d" % [n, x])
		"bancos":
			await _va(25, 12, "piso", [130])
			await _espera_al_fraile()
			j.planta._cierra()
			await cuadros(40)
			await foto("cierra")
			await cuadros(70)
			await foto("cerrada")
			for i in 3:
				j.planta._tapia()
				await cuadros(40)
				await foto("tapia%d" % i)
				await cuadros(90)
			await foto("trabada")
		"ayuda":
			for i in 3:
				j.partida.hecho["c6Pide%d" % i] = true
			await _va(25, 11, "piso", [])
			await _sano(300)
			j.hud._letras = 999.0
			await cuadros(3)
			await foto("ayuda")
		"horda":
			await _va(25, 12, "piso", [])
			j.planta._cerro = true
			j.planta._tapas = 1
			j.planta._empieza_la_horda()
			for i in 16:
				await _sano(150)
				await foto("horda%02d" % i)
		"sacristia":
			await _va(25, 11, "sacristia", [2060, 2160, 2280])
			await _va(25, 15, "sacristia", [2010, 2160])
		"patio":
			await _va(25, 15, "patio", [2600, 2860, 3070])
			j.hud.callar()
			j.josefa.px = 3078.0
			for i in 5:
				j.planta._toca_la_campana()
				await cuadros(24)
				await foto("campana%d" % i)
				await _sano(50)
			await _sano(120)
			await foto("campana-vienen")
		"salida":
			await _va(24, 20, "piso", [4300, 4680])
			j.josefa.px = 5010.0
			await cuadros(20)
			for i in 9:
				await cuadros(24)
				await foto("final%d" % i)
				if j.hud.hablando():
					j.hud._dialogo = []
					j.hud._al_terminar.call()
	quit()

func _derecha(si: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = KEY_RIGHT
	e.physical_keycode = KEY_RIGHT
	e.pressed = si
	Input.parse_input_event(e)

func _sano(n: int) -> void:
	for i in n:
		j.partida.vida = 6.0
		await cuadros(1)

func _habla(n: String, x: float) -> void:
	j.josefa.px = x - 22.0
	j.cam_x = x - 170.0
	await cuadros(40)
	j.josefa.px += 30.0
	await cuadros(30)
	j.hud._letras = 999.0
	await cuadros(3)
	await foto(n)
	var f: Callable = j.hud._al_terminar
	j.hud.callar()
	if f.is_valid():
		f.call()

func _espera_al_fraile() -> void:
	j.planta._al_altar()
	await _sano(130)

func _va(piso: int, n: int, zona: String, xs: Array) -> void:
	j.partida.c6 = n
	j._llega_al_cap5(piso)
	j._negro = 0.0
	j._negro_meta = 0.0
	j.zona = zona
	for x: int in xs:
		j.josefa.px = x - 22.0
		j.partida.vida = 6.0
		j.nena.venir(true)
		j._ojo_x = 0.0
		j.cam_x = x - 170.0
		await cuadros(26)
		j.hud.callar()
		j._negro = 0.0
		await cuadros(2)
		await foto("%s-%d-%s-%d" % [piso, n, zona, x])
