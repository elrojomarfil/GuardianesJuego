extends SceneTree
# Fotos de una parte mientras corre sola: godot --path . -s iso_cap7/herramientas/mira.gd -- carpeta parte desde "x z" seg,seg,...   ("-" para no mover al jugador; pasa los diálogos solo)
func _init() -> void: _corre()
func _corre() -> void:
	var a := OS.get_cmdline_user_args(); RenderingServer.render_loop_enabled = false; seed(7); var fin := Time.get_ticks_msec() + 70000; var r = load("res://iso_cap7/juego.tscn").instantiate(); root.add_child(r); await process_frame
	r.abre(a[1], int(a[2])); while r.j == null or r._cartel:
		await process_frame; if Time.get_ticks_msec() > fin: print("no arrancó"); quit(); return
	var j = r.j; var T = j.get("josefa") if a[1] == "josefa" else j.get("tomero"); if a[3] != "-": var q := a[3].split_floats(" "); T.pos = Vector2(q[0], q[1]); j.foco = Vector3(q[0], 0.8, q[1])
	var t := 0.0; for s in a[4].split_floats(","):
		while t < s: t += 1.0 / 60; await process_frame; if j.hud.hablando() and int(t * 60) % 100 == 0: j.hud._dice_t = 9.0; j.hud.sigue()
		RenderingServer.render_loop_enabled = true; for i in 3: await process_frame
		await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s/%s-%s-%s.png" % [a[0], a[1], a[2], s]); RenderingServer.render_loop_enabled = false; print(s, " va ", j.historia.va, " en ", T.pos, " vida ", T.vida, " enemigos ", j.poseidos.size())
	quit()
