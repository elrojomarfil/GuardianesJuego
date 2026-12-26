extends "res://herramientas/probar_cap6.gd"
## Las calles del centro en los mismos lugares y sin nadie en el medio, para comparar las técnicas (scripts/tecnicas.gd).
##   xvfb-run -a godot --path . --fixed-fps 60 -s herramientas/probar_tecnicas.gd -- carpeta capitulo:x[,x...] [tecnicas=no] [liviana] [deauna]

func _corre(donde: String) -> void:
	seed(4)
	RenderingServer.render_loop_enabled = false
	await cuadros(5)
	j.hud.tactil = false
	var cap := int(donde.get_slice(":", 0))
	j.empezar_capitulo(cap)
	await cuadros(10)
	match cap:
		5: # la vuelta, ya lloviendo
			j.partida.set("c5", 31)
			j.partida.clara = true
			j._llega_al_cap5(Cap5.CALLE)
		6:
			j.partida.c6 = 2
			j._llega_al_cap5(Cap6.CENTRO)
		7:
			j.hud.opciones = []
			j._elige_con("tomero")
			await cuadros(60)
	j._negro = 0.0
	j._negro_meta = 0.0
	j.zona = "piso"
	for x in donde.get_slice(":", 1).split(","):
		for e: Enemigo in j.planta.enemigos:
			e.modo = "nada"
			e.visible = false
		j.josefa.px = float(x)
		j.cam_x = float(x) - j.ancho / 2.0
		await cuadros(100)
		j.hud.callar()
		j.hud.capitulo_t = -1.0
		j._negro = 0.0
		j.josefa.px = float(x)
		j.cam_x = float(x) - j.ancho / 2.0
		j.tiempo = 40.0
		RenderingServer.render_loop_enabled = true
		await cuadros(6)
		await foto("%d-%s" % [cap, x])
		if "deauna" in OS.get_cmdline_user_args():
			for q: String in Tecnicas.TODAS:
				j.tecnicas.cuales = [q]
				j.tecnicas.de_a_una()
				await cuadros(3)
				await foto("%d-%s-%s" % [cap, x, q])
			j.tecnicas.cuales = Tecnicas.TODAS
			j.tecnicas.de_a_una()
		RenderingServer.render_loop_enabled = false
