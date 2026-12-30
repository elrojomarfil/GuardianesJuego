# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
# Fotos del nivel: godot --path . --fixed-fps 60 -s herramientas/foto.gd -- carpeta nombre x z [monta rumbo] [limpio] [en parte] [espera segundos] + ...
func _init() -> void:
	var a := OS.get_cmdline_user_args(); var dir := a[0]; var l := " ".join(a.slice(1)).split("+"); RenderingServer.render_loop_enabled = false; seed(3)
	var j = load("res://juego.tscn").instantiate(); root.add_child(j)
	for i in 6: await process_frame
	j.titulo = 0.0; j._negro = 0.0; j._hechos.tuBaja = true; j._hechos.llego = true; j.historia.acomoda(0); j._guarda.va = 0
	for s in l:
		var q := s.strip_edges().split(" ")
		if "en" in q: j.empieza_en(int(q[q.find("en") + 1])); await process_frame
		if q[1] != "-":
			j.tomero.pos = Vector2(float(q[1]), float(q[2]))
			if "monta" in q: j.caballo.pos = j.tomero.pos; j.caballo.rumbo = float(q[4]); j.tomero.monta(true)
			else: j.tomero.montado = false
			j.foco = Vector3(j.tomero.pos.x, 0.8, j.tomero.pos.y); j.mundo._siembra(j.tomero.pos, 60)
		if not "hud" in q: j.hud._cartel_t = 0.0; j.hud._ayuda_t = 0.0; j.hud._dice = []
		j.hud.visible = not "limpio" in q
		for i in int((float(q[q.find("espera") + 1]) if "espera" in q else 0.8) * 60): j._negro = minf(j._negro, 0.2); await process_frame
		RenderingServer.render_loop_enabled = true # con --fixed-fps: solo se dibuja lo que se guarda
		for i in 3: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/%s.png" % [dir, q[0]]); RenderingServer.render_loop_enabled = false
	quit()
