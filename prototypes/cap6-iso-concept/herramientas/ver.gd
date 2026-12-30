extends SceneTree
# PROTOTYPE - NOT FOR PRODUCTION. Fotos de un lugar: godot --path . -s herramientas/ver.gd -- carpeta [en=N] x z nombre [vista] + ...     en: el punto de partida (0, el Gómez; 10, España; 20 a 24, la basílica)
func _init() -> void:
	var a := OS.get_cmdline_user_args(); var j = load("res://juego.tscn").instantiate(); root.add_child(j); await process_frame
	j.titulo = 0.0; var en := 20; if a[1].begins_with("en="): en = int(a[1].trim_prefix("en=")); a.remove_at(1)
	j.empieza_en(en); j.set_process(true); for i in 5: await process_frame
	RenderingServer.render_loop_enabled = false # va con --fixed-fps 60
	for s in " ".join(a.slice(1)).split("+"):
		var q := s.strip_edges().split(" ", false); j.josefa.pos = Vector2(float(q[0]), float(q[1])); j.foco = Vector3(j.josefa.pos.x, 0.8, j.josefa.pos.y); j._paso_zoom = float(q[3]) if q.size() > 3 else 0.0; j.vista = int(j._paso_zoom); j._mide_pantalla(); j._negro = 0.0; j.hud._cartel_t = 0.0; j.hud._dice = []; j.hud._ayuda_t = 0.0; j.historia.set("_escena", false); j._negro = 0.0; j.hud.menu = []; j.historia.mira_a = null
		if j.parte == "basilica": for d in j.mundo.puertas: if q.size() > 4: j.mundo.abre(d, true, true)
		for i in 40: await process_frame
		RenderingServer.render_loop_enabled = true; for i in 5: await process_frame
		await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s/%s.png" % [a[0], q[2]]); RenderingServer.render_loop_enabled = false
	quit()
func foto(d: String, n: String) -> void:
	for i in 30: await process_frame
	RenderingServer.render_loop_enabled = true; for i in 8: await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s/%s.png" % [d, n]); RenderingServer.render_loop_enabled = false
