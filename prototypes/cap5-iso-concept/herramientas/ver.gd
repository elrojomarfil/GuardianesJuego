extends SceneTree
# PROTOTYPE - NOT FOR PRODUCTION. Fotos del hospital por dentro: godot --path . -s herramientas/ver.gd -- carpeta x z nombre [vista] + ...
func _init() -> void:
	var a := OS.get_cmdline_user_args(); var j = load("res://juego.tscn").instantiate(); root.add_child(j); await process_frame
	j.titulo = 0.0; j.empieza_en(10); j.set_process(true); for i in 5: await process_frame
	RenderingServer.render_loop_enabled = false # va con --fixed-fps 60
	for s in " ".join(a.slice(1)).split("+"):
		var q := s.strip_edges().split(" ", false); j.tomero.pos = Vector2(float(q[0]), float(q[1])); j.foco = Vector3(j.tomero.pos.x, 0.8, j.tomero.pos.y); j._paso_zoom = float(q[3]) if q.size() > 3 else 0.0; j.vista = int(j._paso_zoom); j._mide_pantalla(); j._negro = 0.0; j.hud._cartel_t = 0.0; j.hud._dice = []; j.hud._ayuda_t = 0.0; j.historia.set("_escena", false); j.historia.mira_a = null
		for d in j.mundo.puertas: if q.size() > 4: j.mundo.abre(d, true, true)
		for i in 40: await process_frame
		RenderingServer.render_loop_enabled = true; for i in 5: await process_frame
		await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s/%s.png" % [a[0], q[2]]); RenderingServer.render_loop_enabled = false
	quit()
