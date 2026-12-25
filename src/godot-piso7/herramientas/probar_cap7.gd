extends "res://herramientas/probar.gd"
## Fotos del Cap. 7.  xvfb-run godot --path . -s herramientas/probar_cap7.gd -- carpeta [calle|elige|cruce|cruceJ|drones|dronesJ|jefe|jefeJ|pulsera|final|portada] [sinpaleta]

func _corre(cual: String) -> void:
	await cuadros(5)
	j.hud.tactil = "tactil" in OS.get_cmdline_user_args()
	if cual == "portada":
		j.menu.tapado = false
		j._muestra(7)
		await cuadros(180)
		await foto("portada")
		quit()
		return
	j.empezar_capitulo(7)
	if cual == "elige":
		await cuadros(60)
		await foto("elige")
		j.hud._elige(1)
		await cuadros(190)
		await foto("titulo")
		quit()
		return
	var con := "josefa" if cual.ends_with("J") else "tomero"
	j.hud.opciones = []
	j._elige_con(con)
	await cuadros(60)
	j.hud.callar()
	j.hud.capitulo_t = -1.0
	match cual.trim_suffix("J"):
		"calle":
			await _va(1, [420, 760, 1000, 1300, 1640, 1950, 2300, 2560, 2850, 3100])
		"cruce":
			j.josefa.px = 536.0
			await _serie("cruce", 26, 24)
		"drones":
			await _va(2, [])
			j.josefa.px = 1380.0
			await _serie("drones", 46, 20)
		"jefe":
			await _va(3, [])
			j.josefa.px = 2185.0
			await _serie("jefe", 24, 24)
			j.planta.mec.coraza = 1
			j.planta.mec.modo = "quieto"
			j.planta.mec.herir(3, Vector2(j.planta.mec.x, 120), 1, true, true)
			await _serie("abierto", 10, 16)
			j.planta.mec.vida = 1
			j.planta.mec._a("abierto")
			j.planta.mec.herir(1, Vector2(j.planta.mec.x, 125), 1, false, true)
			await _serie("pulsera", 26, 26)
		"final":
			await _va(5, [])
			j.josefa.px = 2900.0
			await _serie("final", 26, 26)
	quit()

func _serie(n: String, cuantas: int, cada: int) -> void:
	for i in cuantas:
		for k in cada:
			j.partida.vida = 6.0
			j._negro = minf(j._negro, 0.0) if j._negro_meta == 0.0 else j._negro
			await cuadros(1)
		await foto("%s-%02d" % [n, i])
		if j.hud.hablando() and j.hud._letras > 10.0:
			var f: Callable = j.hud._al_terminar
			j.hud.callar()
			if f.is_valid():
				f.call()

func _va(n: int, xs: Array) -> void:
	j.partida.c7 = n
	j._llega_al_cap5(26)
	j._negro = 0.0
	j._negro_meta = 0.0
	for x: int in xs:
		j.josefa.px = x - 22.0
		j.planta._junta()
		j._ojo_x = 0.0
		j.cam_x = x - 170.0
		await cuadros(26)
		j.hud.callar()
		await foto("calle-%d" % x)
