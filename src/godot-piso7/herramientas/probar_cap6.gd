extends "res://herramientas/probar.gd"
## Fotos del Cap. 6.  xvfb-run godot --path . -s herramientas/probar_cap6.gd -- carpeta [titulo|biblia|centro|espana|llega|vecinos|iglesia|duerme|cuadro|horas|ayuda|espe|bancos|horda|sacristia|patio|salida|portada] [sinpaleta]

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
		"frente": # la basílica de lejos y de cerca, sin caminar
			await _va(24, 2, "piso", [3000, 3200, 3400, 3560, 3676])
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
		"horas": # la luz de la fachada no se mueve ni se apaga mientras camina, a ninguna hora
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
				j.planta._sostiene()
				for k in 2:
					await cuadros(16)
					await foto("sostiene%d%d" % [i, k])
				await cuadros(50)
			await foto("trabada")
		"anochece": # de cuando se despiertan a la noche, en el mismo lugar
			await _va(25, 11, "piso", [])
			for n: int in [0, 10, 35, 55, 70, 85, 100]:
				j.josefa.px = 600.0
				j.nena.venir(true)
				j.cam_x = 440.0
				await cuadros(20)
				j.planta._noche = n / 100.0
				await cuadros(3)
				j.hud.callar()
				await foto("anochece%03d" % n)
		"entra": # del centro a la iglesia por la puerta, a dormir y de vuelta a la nave: Espe tiene que verse en todas
			j.partida.visto.c6Acequia = true
			await _va(24, 2, "piso", [2900])
			for e: Enemigo in j.planta.enemigos:
				e.visible = false
				e.modo = "nada"
			_derecha(true)
			var hasta := Time.get_ticks_msec() + 300000
			while j.josefa.centro() < Centro.IGLESIA - 3.0 and Time.get_ticks_msec() < hasta:
				await cuadros(1)
			_derecha(false)
			await cuadros(60)
			await foto("entra0")
			j.nena.x = Centro.IGLESIA - 420.0 # quedó escondida en la esquina, y Josefa entra igual
			await cuadros(3)
			j._al_cap6(25)
			await cuadros(150)
			await foto("entra1")
			_derecha(true)
			await cuadros(50)
			_derecha(false)
			await cuadros(60)
			await foto("entra2")
			j.hud.callar()
			(j.planta as Basilica)._ir("sacristia", Basilica.A_LA_NAVE, 1).call()
			await cuadros(120)
			await foto("entra3")
			print("ESPE ", [j.nena.visible, j.nena.x, j.nena.hondo, j.nena.metido, j.nena.baja, j.nena.position, j.josefa.position])
		"ayuda":
			for i in 3:
				j.partida.hecho["c6Pide%d" % i] = true
			await _va(25, 11, "piso", [])
			await _sano(300)
			j.hud._letras = 999.0
			await cuadros(3)
			await foto("ayuda")
		"espe": # Espe en cada momento: con los demás en la nave, en la sacristía, esperando, y saliendo con Josefa
			await _va(25, 12, "piso", [])
			var b := j.planta as Basilica
			await cuadros(60)
			j.josefa.px = 1400.0
			await cuadros(80)
			j.hud.callar()
			await foto("espe0")
			b.va_por = 14
			b.j.partida.hecho.c6Campana = true
			b._le_da_la_pistola()
			b._ir("sacristia", Basilica.A_LA_NAVE + 26.0, 1).call()
			await cuadros(75)
			await foto("espe1")
			j.hud.callar()
			b._se_queda()
			await cuadros(40)
			await foto("espe2")
			await cuadros(260)
			await foto("espe3")
			b._al_patio()
			await cuadros(100)
			await foto("espe5")
			b._sigue(16)
			b._ir("sacristia", Basilica.AL_PATIO, -1).call()
			await cuadros(75)
			await foto("espe6")
			j.hud.callar()
			b._a_la_calle()
			await cuadros(140)
			await foto("espe7")
		"horda":
			await _va(25, 12, "piso", [])
			j.planta._cerro = true
			j.planta._tapas = 1
			j.planta._empieza_la_horda()
			for i in 24:
				for n in 240: # se la sacan de encima, para que siga
					j.partida.vida = 6.0
					if j.josefa.agarre and n % 60 == 0:
						j.josefa.agarre.empujar(-1, 95.0)
					await cuadros(1)
				await foto("horda%02d" % i)
				print(i, " lleno ", j.planta._lleno, " música ", j.sonido._baja, " va por ", j.planta.va_por)
				if j.planta.va_por == 14:
					break
		"peli1": # para filmar: la iglesia llena y lo de la campana. Con --fixed-fps 60, un cuadro de cada tres
			await _va(25, 12, "piso", [])
			var b := j.planta as Basilica
			b._cerro = true
			b._tapas = 1
			b._empieza_la_horda()
			b._cede()
			b._t = 50.0
			j.josefa.px = 330.0
			await _sano(60 * 9)
			await _filma("p1_", 60 * 34, func() -> bool: return j.zona == "sacristia" and j.hud._dialogo.is_empty() and b.va_por == 15)
		"peli2": # en la sacristía, y después la campana con los tiros del fraile y la puerta
			await _va(25, 15, "sacristia", [])
			_sin_pistola()
			await _filma("p2_0", 60 * 14, func() -> bool: return j.partida.hecho.get("c6Quedate", false) and not j.planta.senora.visible)
			j.planta._al_patio()
			await _filma("p2_1", 90)
			j.josefa.px = Basilica.SOGA - 22.0
			var b := j.planta as Basilica
			for i in j.ajustes.tirones:
				b._toca_la_campana()
				await _filma("p2_2%d" % i, 136)
			await _filma("p2_8", 80)
			j.josefa.px = Basilica.DEL_PATIO - 22.0
			await _filma("p2_9", 30)
			b._ir("sacristia", Basilica.AL_PATIO, -1).call()
			await _filma("p2_a", 60 * 11)
		"peli4": # cierran la puerta, arriman los tres bancos y la sostienen
			await _va(25, 12, "piso", [])
			await _espera_al_fraile()
			var b := j.planta as Basilica
			j.josefa.px = Basilica.PUERTA
			await _filma("p4_0", 50)
			b._cierra()
			await _filma("p4_1", 110)
			for i in 3:
				b._tapia()
				await _filma("p4_2%d" % i, 130)
			b._empieza_la_horda()
			await _filma("p4_3", 60)
			for i in 3:
				b._sostiene()
				await _filma("p4_4%d" % i, 76)
		"peli5": # salen de la sacristía y empieza a anochecer; al final, el fraile pide ayuda
			await _va(25, 11, "sacristia", [])
			var b := j.planta as Basilica
			b._ir("piso", Basilica.A_LA_SACRISTIA, -1).call()
			await _filma("p5_0", 100)
			for i in 3:
				_izquierda(true)
				await _filma("p5_1%d" % i, 60 * 8)
				j.partida.hecho["c6Pide%d" % i] = true
				_izquierda(false)
				await _filma("p5_2%d" % i, 60)
			b._busca = true
			await _filma("p5_3", 60 * 16)
		"peli3": # Necochea vacía, y en silencio
			await _va(24, 20, "piso", [])
			_sin_pistola()
			_derecha(true, true)
			await _filma("p3_", 60 * 34, func() -> bool: return j.planta._final >= 0.0 and j.josefa.clave().begins_with("josefa6_manocamina"))
			_derecha(false, true)
			await _filma("p3_z", 60 * 4)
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
			await _va(24, 20, "piso", [5040, 5300, 5520, 5700])
			j.josefa.px = 5790.0
			await cuadros(20)
			for i in 9:
				await cuadros(24)
				await foto("final%d" % i)
				if j.hud.hablando():
					j.hud._dialogo = []
					j.hud._al_terminar.call()
	quit()

## Un cuadro de cada tres, pasando los diálogos a un ritmo que se lea. En la nave, cuando el fraile dice lo de la campana, corre a la sacristía.
func _filma(n: String, dura: int, basta := Callable()) -> void:
	var dice := 0
	var corre := false
	if OS.has_feature("movie"): # con --write-movie y --fixed-fps 20 graba Godot, con sonido
		for i in dura / 3:
			j.partida.vida = maxf(j.partida.vida, 3.0)
			await process_frame
			dice = dice + 3 if j.hud.hablando() else 0
			if dice > 100:
				dice = 0
				j.hud._letras = 999.0
				j.hud._avanza()
			if basta.is_valid() and basta.call():
				break
		return
	for i in dura:
		j.partida.vida = maxf(j.partida.vida, 3.0)
		RenderingServer.render_loop_enabled = i % 3 == 0
		await process_frame
		if i % 3 == 0:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg("%s/%s%04d.jpg" % [dir, n, i / 3], 0.93)
		dice = dice + 1 if j.hud.hablando() else 0
		if dice > 100:
			dice = 0
			j.hud._letras = 999.0
			j.hud._avanza()
		if j.planta is Basilica and j.zona == "piso" and j.planta.va_por == 14 and not j.hud.hablando():
			if not corre and j.planta._t > 1.9:
				_derecha(true, true)
				corre = true
			if j.josefa.agarre and i % 30 == 0:
				j.josefa.agarre.empujar(-1, 95.0)
			if j.josefa.centro() > Basilica.A_LA_SACRISTIA - 6.0:
				_derecha(false, true)
				j.planta.lugares().filter(func(q: Array) -> bool: return q[1] == "SACRISTÍA")[0][2].call()
				corre = false
				await process_frame
		if basta.is_valid() and basta.call():
			break

func _derecha(si: bool, corriendo := false) -> void:
	for k: Key in [KEY_RIGHT, KEY_SHIFT] if corriendo else [KEY_RIGHT]:
		var e := InputEventKey.new()
		e.keycode = k
		e.physical_keycode = k
		e.pressed = si
		Input.parse_input_event(e)

func _izquierda(si: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = KEY_LEFT
	e.physical_keycode = KEY_LEFT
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


## Como queda después de dársela al fraile: con el revólver.
func _sin_pistola() -> void:
	j.partida.pistola = false
	j.partida.con_revolver = true
	j.partida.balas38 = 8
