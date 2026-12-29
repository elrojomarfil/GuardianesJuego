extends "res://herramientas/probar.gd"
## Fotos del Cap. 5.  xvfb-run godot --path . -s herramientas/probar_cap5.gd -- carpeta [campamento|carpa|calle|atropello|cuadras|manzana|vuelta|campanas|espana|hospital|jefe|cartas|rafaga] [sinpaleta]

func _corre(cual: String) -> void:
	await cuadros(5)
	j.hud.tactil = "tactil" in OS.get_cmdline_user_args()
	j.empezar_capitulo(5)
	await cuadros(10)
	j.hud.callar()
	j.hud.capitulo_t = -1.0
	match cual:
		"campamento":
			await _va(20, 0, "piso", [150])
			await _va(20, 2, "piso", [560])
			await _va(20, 4, "piso", [900, 1300, 1700])
			await _va(20, 8, "piso", [1200, 1700, 1940])
		"carpa":
			await _va(20, 4, "carpa", [2800, 3100, 3340])
			j.partida.c5 = 8
			j.planta.acomodar()
			j.hud.callar()
			j.planta._se_acuesta()
			await cuadros(110)
			await foto("duerme")
			await cuadros(260)
			await foto("despierta")
			j.hud.callar()
			j.hud.elegir([["DESCANSAR", func() -> void: pass], ["DAR UNA MANO", func() -> void: pass]])
			await cuadros(5)
			await foto("elige")
			j.hud.opciones = []
			j.abrir_portada()
			j.menu.tapado = false
			j.menu.empezo.emit()
			await cuadros(120)
			await foto("menu")
		"perro":
			await _va(21, 13, "piso", [2700])
			for i in 8:
				j.perro.muestra("trota", j.perro.x + 0.9, 1, 1.0 / 60.0)
				j.josefa.px += 60.0
				await cuadros(9)
				await foto("perro%d" % i)
		"ronda", "adelante", "vuelve", "rastrea", "festeja": # lo que se le antoja, en tira: camina Tomero y cada foto son 4 cuadros
			await _va(21, 13, "piso", [2500])
			j.planta.enemigos.clear()
			await cuadros(30)
			var q: Perro = j.perro
			_tecla(KEY_RIGHT, true)
			await cuadros(40)
			q._antojo = 99.0
			match cual:
				"ronda": q._empieza("vuelta")
				"adelante":
					q._meta = j.josefa.centro() + 190.0
					q._empieza("adelante", 3.5)
				"rastrea": q._empieza("rastrea", 1.4, "huele")
				"festeja": q._empieza("sacude", 0.9, "vuelta")
				"vuelve":
					_tecla(KEY_RIGHT, false)
					_tecla(KEY_LEFT, true)
			for i in 48:
				if cual == "vuelve" and i == 16:
					_tecla(KEY_LEFT, false)
				await cuadros(4)
				await foto("%s-%02d" % [cual, i])
		"mimo", "escarba", "mira", "voltean": # lo que hace de compañero, en tira
			var escarba := cual == "escarba"
			await _va(21, 13, "piso", [2600 if escarba else 2720 if cual == "mira" else 2500])
			j.planta.enemigos.clear()
			await cuadros(40)
			var q: Perro = j.perro
			q._antojo = 99.0
			j.hud.tactil = cual == "mimo"
			await cuadros(2)
			await foto("%s-boton" % cual)
			match cual:
				"mimo":
					q._pide = "MIMO"
				"escarba", "mira":
					q._mostrados.clear()
					q._pide = "BUSCÁ"
				"voltean":
					q.aguante = 1
					q._lo_voltean(-1)
					_tecla(KEY_RIGHT, true)
			for i in 48:
				await cuadros(4)
				await foto("%s-%02d" % [cual, i])
		"viaje":
			await _va(23, 10, "piso", [])
			for x: float in [300.0, 700.0, 1700.0, 2900.0, 4600.0, 5700.0, 8400.0]:
				j.planta._x = x
				j.partida.visto.c5Manejo = true
				j.cam_x = x - 100.0
				j.planta._golpe = 9.0
				await cuadros(50)
				await foto("viaje%d" % x)
				j.planta._tira()
				await cuadros(2)
				await foto("viaje%d-tira" % x)
				j.planta._aguante = maxf(3.0, j.planta._aguante - 1.0)
		"calle":
			await _va(21, 10, "piso", [])
			for i in 9:
				await cuadros(70)
				await foto("auto%d" % i)
			await _va(21, 11, "piso", [1376])
			await _va(21, 12, "piso", [1700, 2300, 2560])
			await _va(21, 13, "piso", [2700, 2950, 3300, 3500])
		"centro": # todas las cuadras y las calles que cruzan, sin nadie que moleste
			j.partida.visto.c5Pelea = true
			await _va(21, 13, "piso", [])
			for e: Enemigo in j.planta.enemigos:
				e.modo = "nada"
				e.visible = false
			await _va(21, 30, "piso", [3000, 4060, 4220, 4420, 4760, 5100, 5400, 5810, 6000, 6200, 6400])
		"cuadras", "manzana": # las cuatro cuadras, y la del hospital desde la esquina
			j.partida.visto.c5Pelea = true
			j.partida.visto.c5Sigan = cual == "manzana"
			await _va(21, 13, "piso", [])
			for e: Enemigo in j.planta.enemigos:
				e.modo = "nada"
				e.visible = false
			var xs: Array = range(2140, 4200, 150) if cual == "manzana" else range(-1500, 2300, 200)
			await _va(21, 13, "piso", xs)
		"plazoleta": # la vereda de enfrente y la diagonal de San Juan
			j.partida.visto.c5Pelea = true
			await _va(21, 11, "piso", [])
			for e: Enemigo in j.planta.enemigos:
				e.modo = "nada"
				e.visible = false
			var pl: Plazoleta = (j.planta as Calle).plazoleta
			await _va(21, 11, "piso", [-1335])
			pl._empieza()
			for i in 5:
				await cuadros(30)
				await foto("cruza%d" % i)
			await cuadros(30)
			for x: int in [-2250, -1950, -1600, -1335, -1150, -1060, -900, -790, -735, -680, -620, -560, -500, -440]:
				j.josefa.px = x - 22.0
				j.cam_x = x - 170.0
				await cuadros(26)
				j.hud.callar()
				await foto("p%d" % (x + 3000))
		"atropello":
			await _va(21, 10, "piso", [])
			await cuadros(490)
			for i in 45:
				await cuadros(5)
				await foto("atropello-%02d" % i)
		"mordidas":
			await _va(21, 13, "piso", [2300])
			for q: Array in [["poseido", "perropierna"], ["mujer", "perrobrazo"], ["gordo", "perropierna"], ["poseido", "perrobrazo"]]:
				for e in j.planta.enemigos:
					e.modo = "nada"
				var z: Poseido = j.planta.enemigos.filter(func(e: Enemigo) -> bool: return e.tipo == q[0] and e.zona == "piso")[0]
				z.volver(true)
				z.entre = Vector2(1300, 6380)
				z.x = 2390.0
				z.hondo = 0.0
				z.despertar()
				j.perro.venir()
				j.perro._descansa = 0.0
				j.hud.callar()
				for i in 90:
					if j.perro._hace == "salta":
						j.perro._de = q[1]
					await cuadros(1)
					if i % 3 == 0:
						await foto("mordida-%s-%s-%02d" % [q[0], q[1], i])
		"recortada": # cortarla en la morsa, y un tiro con la entera y otro con la recortada
			await _va(21, 13, "ferre", [9010])
			for e in j.planta.enemigos:
				e.modo = "nada"
			for i in 2:
				j.partida.con_fal = false
				j.partida.con_escopeta = true
				j.partida.cartuchos = 8
				j.josefa.px = 8930.0
				j.josefa.mirando = 1
				j.josefa.apunta = false
				await cuadros(30)
				await foto("recortada-guardia%d" % i)
				j.josefa._pasa("apunta")
				j.josefa.apunta = true
				j.josefa._tira()
				await cuadros(2)
				await foto("recortada-tiro%d" % i)
				j.josefa.apunta = false
				await cuadros(60)
				if i == 0:
					j.planta.negocios._corta()
					for k in 3:
						await cuadros(9)
						await foto("recortada-corta%d" % k)
					await cuadros(170)
					j.hud._dialogo = []
					await cuadros(30)
			j.hud.mochila.abrir()
			await cuadros(20)
			await foto("recortada-mochila")
		"negocios":
			await _va(21, 13, "piso", [-1235, -125, 1790])
			await _va(21, 30, "piso", [4340, 4506])
			for q: Array in [["reloj", 7110], ["reloj", 7290], ["ferre", 8900], ["ferre", 9080], ["kiosco", 8330], ["kiosco", 8500], ["super", 10080], ["super", 10240], ["super", 10400], ["super", 10560], ["foto", 9520], ["foto", 9740], ["tele", 7720], ["tele", 7838]]:
				await _va(21, 13, q[0], [q[1]])
			for i in 6:
				j.planta.negocios._mira_tele = 3.0 + i * 1.15
				await cuadros(3)
				await foto("tele-cerca%d" % i)
			j.hud.mostrar_foto(func() -> void: pass, "foto-manana")
			await cuadros(70)
			await foto("foto-manana")
		"vuelta":
			await _va(21, 30, "piso", [3560, 4180, 4640])
			await _va(21, 31, "piso", [5400, 5560, 5800, 6000])
		"campanas": # la horda los rodea frente al edificio Gómez, suenan, y se van de a poco
			j.partida.visto.c5Vecino = true
			await _va(21, 31, "piso", [])
			j.planta._alba = 0.23
			for i in 4:
				await cuadros(60 * 9)
				await foto("horda-%d" % i)
			if j.partida.c5 == 31:
				j.planta._la_campana()
			for i in 6:
				await cuadros(150)
				await foto("campanas-%d" % i)
			await cuadros(400)
			await foto("campanas-dicen")
		"espana": # Av. España: el hotel gris, el Gómez y la esquina que sigue en el Cap. 6
			await _va(21, 30, "piso", [4760, 4930, 5380])
			await _va(21, 32, "piso", [5900, 6200, 6370])
		"hospital":
			await _va(22, 20, "piso", [160, 420, 740])
			await _va(22, 21, "piso", [890, 1100, 1190, 1450])
			await _va(22, 21, "subsuelo", [2500, 2760, 3020, 3180])
			await _va(22, 21, "morgue", [3680, 3860, 4120, 4380, 4560])
			await _va(22, 21, "farmacia2", [5140, 5260])
		"jefe": # el Conglomerado, en cada cosa que hace
			await _va(22, 21, "morgue", [3950])
			var m := (j.planta as Hospital).jefe
			m.activo = true
			m.x = 4120.0
			for q: Array in [["quieto", 0.2, []], ["mazazo", 0.3, []], ["mazazo", 0.74, []], ["agarra", 0.5, []], ["suelta", 0.7, ["pierna", "panza"]], ["quieto", 0.2, ["pierna", "panza", "brazo"]], ["muere", 1.2, ["pierna", "panza", "brazo", "lomo", "hombro"]]]:
				for g: String in Conglomerado.GRUPOS:
					m.le_queda[g] = 0 if g in q[2] else j.ajustes.cong_grupo
				j.partida.vida = 6.0
				m._pego = true
				m._a(q[0])
				m._espera = 9.0
				m.t = q[1]
				await cuadros(3)
				await foto("jefe-%s-%.0f-%d" % [q[0], q[1] * 100.0, q[2].size()])
		"farmacia": # en primera persona
			await _va(22, 21, "piso", [1010])
			j.pieza.entrar("farmacia")
			for i in 8:
				j.pieza.elegida = i
				await cuadros(60)
				await foto("farmacia%d" % i)
			j.pieza.elegida = 0
			j.pieza._acciones_de_la_farmacia("fmSuero")[0][1].call()
			await cuadros(60)
			await foto("farmacia-suero")
			j.hud._dialogo = []
			j.pieza._acciones_de_la_farmacia("fmVendas")[0][1].call()
			j.hud._dialogo = []
			j.pieza._la_otra()
			await cuadros(90)
			await foto("farmacia-dice")
		"pelea":
			await _va(20, 6, "carpa", [2900])
			for i in 5:
				await cuadros(60)
				await foto("sube%d" % i)
			await _va(21, 13, "piso", [2000])
			j.planta._larga("ida")
			for i in 5:
				j.tomero.estado = "apunta"
				j.tomero.angulo = i * 0.3
				j.tomero.t = 0.0
				j.set_process(false)
				j.tomero.estado = "dispara" if i % 2 else "apunta"
				j.tomero._dibuja() if j.tomero.has_method("_dibuja") else j.tomero.dibuja()
				await cuadros(3)
				await foto("fal%d" % i)
				j.set_process(true)
			await _va(21, 10, "piso", [])
			j.planta._auto = 880.0
			j.planta._trompeta = 0.8
			await cuadros(20)
			j.hud.callar()
			await cuadros(2)
			await foto("mira")
		"rafaga": # el arma en las manos mientras anda, y el FAL con ACCIÓN apretada, en tira
			await _va(21, 13, "piso", [2500])
			j.planta.enemigos.clear()
			for q: Array in [["escopeta", false, true, false], ["recortada", false, true, true], ["fal", true, false, false]]:
				j.partida.con_fal = q[1]
				j.partida.con_escopeta = q[2]
				j.partida.recortada = q[3]
				j.josefa.px = 2500.0
				await cuadros(30)
				await foto(q[0] + "-quieto")
				_tecla(KEY_RIGHT, true)
				await cuadros(26)
				await foto(q[0] + "-camina")
				_tecla(KEY_SHIFT, true)
				await cuadros(24)
				await foto(q[0] + "-corre")
				_tecla(KEY_SHIFT, false)
				_tecla(KEY_RIGHT, false)
			j.partida.balas_fal = 12
			_tecla(KEY_X, true)
			for i in 90:
				await cuadros(1)
				await foto("rafaga-%02d" % i)
			_tecla(KEY_X, false)
		"cartas":
			await _va(21, 12, "piso", [])
			j.hud.nombrar(func(_n: String) -> void: pass)
			await cuadros(5)
			await foto("nombre")
			for l in "Moro":
				j.hud._pone_letra(l)
			await cuadros(5)
			await foto("nombre2")
			j.hud.nombra = Callable()
			j.hud.mostrar_foto(func() -> void: pass)
			await cuadros(70)
			await foto("foto")
			j.hud.foto = false
			j.hud.tutorial("fal")
			await cuadros(40)
			await foto("tutorial")
			j.hud._tutorial = false
			j.abrir_portada()
			await cuadros(20)
			j.menu.tapado = false
			j.menu.empezo.emit()
			await cuadros(20)
			j.menu._elige(j.menu.items().size() - 1)
			await cuadros(5)
			j.menu._marca(4)
			j.portada.muestra(5)
			await cuadros(260)
			await foto("portada")
	quit()

func _tecla(cual: Key, abajo: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = cual
	e.physical_keycode = cual
	e.pressed = abajo
	Input.parse_input_event(e)

func _va(piso: int, n: int, zona: String, xs: Array) -> void:
	j.partida.fal = n > 8
	j.partida.con_fal = n > 8
	j.partida.balas_fal = 12 if n > 8 else 0
	j.partida.perro = n > 12
	j.partida.nombre_perro = "Moro"
	j.partida.clara = n > 22
	j.partida.c5 = n
	j._llega_al_cap5(piso)
	j._negro = 0.0
	j._negro_meta = 0.0
	j.zona = zona
	for x: int in xs:
		j.josefa.px = x - 22.0
		j.partida.vida = 6.0
		j.espe.venir(true)
		j.perro.venir()
		j._ojo_x = 0.0
		j.cam_x = x - 170.0
		await cuadros(26)
		j.hud.callar()
		j._negro = 0.0
		await cuadros(2)
		await foto("%s-%d-%s-%d" % [piso, n, zona, x])
