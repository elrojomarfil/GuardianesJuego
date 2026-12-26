extends "res://herramientas/probar_cap6.gd"
## Av. España con cada técnica (scripts/tecnicas.gd), en los mismos lugares y sin nadie en el medio, para comparar.
##   xvfb-run -a godot --path . --fixed-fps 60 -s herramientas/probar_tecnicas.gd -- carpeta x [tecnicas] [liviana]

func _corre(donde: String) -> void:
	seed(4)
	RenderingServer.render_loop_enabled = false
	await cuadros(5)
	j.hud.tactil = false
	j.empezar_capitulo(6)
	await cuadros(10)
	j.hud.callar()
	j.hud.capitulo_t = -1.0
	await _va(24, 2, "piso", [])
	for e: Enemigo in j.planta.enemigos:
		e.modo = "nada"
		e.visible = false
	j.josefa.px = float(donde)
	j.cam_x = float(donde) - j.ancho / 2.0
	j.nena.x = float(donde) - 24.0
	await cuadros(120)
	j.tiempo = 40.0
	RenderingServer.render_loop_enabled = true
	await cuadros(6)
	await foto("%s" % donde)
	if j.tecnicas.hay():
		for q: String in Tecnicas.TODAS:
			j.tecnicas.cuales = [q]
			j.tecnicas.de_a_una(j.tecnicas._del_lugar, j._final)
			await cuadros(3)
			await foto("%s-%s" % [donde, q])
