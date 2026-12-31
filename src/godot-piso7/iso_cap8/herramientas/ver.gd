extends SceneTree
# Fotos: godot --path . --fixed-fps 60 -s iso_cap8/herramientas/ver.gd -- carpeta punto [nombre:x,z[,lupa]] ...     punto: el renglón del menú (0 a 7). Sin lugares, donde empieza. a,b con c adelante son metros de la casa.
func _init() -> void:
	var a := OS.get_cmdline_user_args(); var j = load("res://iso_cap8/juego.tscn").instantiate(); root.add_child(j); await process_frame
	j.titulo = 0.0; j.empieza_en(int(a[1])); RenderingServer.render_loop_enabled = false; for i in 10: await process_frame
	for s in (a.slice(2) if a.size() > 2 else ["inicio"]):
		var q: PackedStringArray = s.split(":"); if q.size() > 1:
			var c: PackedStringArray = q[1].trim_prefix("c").split(","); var p := Vector2.ZERO if c.size() < 2 or q[1].begins_with("l") else Vector2(float(c[0]), float(c[1])); if q[1].begins_with("c"): p = j.mundo.casa(p.x, p.y)
			elif q[1].begins_with("l"): p = j.mundo.lugar2(q[1].trim_prefix("l").get_slice(",", 0)) + Vector2(0, 1.0)
			j.tomero.pos = j.mundo.saca(p, 0.3); j._paso_zoom = float(c[2]) if c.size() > 2 else 0.0; j.vista = int(j._paso_zoom); j._mide_pantalla()
		for i in 24: j.historia.mira_a = null; j.hud._dice = []; j._callar = []; j.hud._cartel_t = 0.0; j.hud._ayuda_t = 0.0; j.hud._cap_t = 99.0; j.tomero.vida = 6; await process_frame
		j.foco = Vector3(j.tomero.pos.x, 0.8, j.tomero.pos.y); j._negro = 0.0
		RenderingServer.render_loop_enabled = true; for i in 5: await process_frame
		await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s/%s.png" % [a[0], q[0]]); RenderingServer.render_loop_enabled = false
	quit()
