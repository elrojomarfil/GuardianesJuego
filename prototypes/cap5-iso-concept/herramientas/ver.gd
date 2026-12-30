extends SceneTree
# PROTOTYPE - NOT FOR PRODUCTION. Fotos de un lugar: godot --path . -s herramientas/ver.gd -- carpeta [en=N] x z nombre [vista] + ...     en: el punto de partida (10, el hospital; 20, Garibaldi)
func _init() -> void:
	var a := OS.get_cmdline_user_args(); var j = load("res://juego.tscn").instantiate(); root.add_child(j); await process_frame
	j.titulo = 0.0; var en := 10; if a[1].begins_with("en="): en = int(a[1].trim_prefix("en=")); a.remove_at(1)
	j.empieza_en(en); j.set_process(true); for i in 5: await process_frame
	RenderingServer.render_loop_enabled = false # va con --fixed-fps 60
	if a[1] == "torre": # la cámara de lejos, subiendo por el Gómez: necesita --fixed-fps 60
		var g: Vector2 = j.mundo.lugar2("gomez_alto"); j.lejos = true; j.lluvia.cuanta = 1.0
		for i in 4: var y := [5.0, 24.0, 44.0, 63.0][i] as float; j.historia.mira_a = Vector3(g.x + lerpf(6, 1, i / 3.0), y, g.y + lerpf(13, 1, i / 3.0)); j.foco = j.historia.mira_a; j._mide_pantalla(); j._negro = 0.0; await foto(a[0], "t%d" % i)
		quit(); return
	if a[1] == "vuelo": # la llegada al campamento
		for i in (int(a[2]) if a.size() > 2 else 6): j.historia._vuela = 0.9 + i * 1.95; await foto(a[0], "v%d" % i)
		quit(); return
	for s in " ".join(a.slice(1)).split("+"):
		var q := s.strip_edges().split(" ", false); j.tomero.pos = Vector2(float(q[0]), float(q[1])); j.foco = Vector3(j.tomero.pos.x, 0.8, j.tomero.pos.y); j._paso_zoom = float(q[3]) if q.size() > 3 else 0.0; j.vista = int(j._paso_zoom); j._mide_pantalla(); j._negro = 0.0; j.hud._cartel_t = 0.0; j.hud._dice = []; j.hud._ayuda_t = 0.0; j.historia.set("_escena", false); if j.historia.get("_vuela") != null and a[1] != "vuelo" and j.historia._vuela >= 0.0: j.historia._fin_vuelo()
		j.historia.mira_a = null
		if j.parte == "hospital": for d in j.mundo.puertas: if q.size() > 4: j.mundo.abre(d, true, true)
		for i in 40: await process_frame
		RenderingServer.render_loop_enabled = true; for i in 5: await process_frame
		await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s/%s.png" % [a[0], q[2]]); RenderingServer.render_loop_enabled = false
	quit()
func foto(d: String, n: String) -> void:
	for i in 30: await process_frame
	RenderingServer.render_loop_enabled = true; for i in 8: await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s/%s.png" % [d, n]); RenderingServer.render_loop_enabled = false
