extends SceneTree
# Fotos de una calle sola, sin juego, para ver las pintadas: xvfb-run -a godot --path . --fixed-fps 60 --resolution 1280x720 -s iso_pintadas/herramientas/mira.gd -- CALLE carpeta nombre x z escala + ...
# CALLE: alem, garibaldi, costanera, espana, espana7 (la del Cap. 7, en el motor de Tomero) o barrio. escala 2 es como se juega.
func _init() -> void:
	var a := OS.get_cmdline_user_args(); var l := " ".join(a.slice(2)).split("+"); var cap := "iso_cap6" if a[0].begins_with("espana") else "iso_cap5"; var aj: Script = load("res://%s/scripts/ajustes.gd" % cap); var ppm: float = aj.PPM
	var vp := SubViewport.new(); vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.own_world_3d = true; root.add_child(vp); var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.near = 1.0; cam.far = 170.0; cam.rotation_degrees = Vector3(aj.ANGULO, aj.GIRO, 0); vp.add_child(cam)
	var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color("0a0c14"); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.tonemap_mode = Environment.TONE_MAPPER_LINEAR; cam.environment = e
	var f := ShaderMaterial.new(); f.shader = load("res://%s/shaders/final.gdshader" % cap); var m: Node3D = load({"espana": "res://iso_cap6/scripts/mundo.gd", "espana7": "res://iso_cap7/scripts/mundo.gd", "barrio": "res://iso_cap8/scripts/mundo.gd"}.get(a[0], "res://iso_cap5/scripts/mundo.gd")).new(); m.suf = "" if a[0] == "alem" else "-" + a[0].trim_suffix("7"); m.ambiente = e; m.final = f; vp.add_child(m); await process_frame; m.arma(cam.basis)
	var r := ColorRect.new(); r.set_anchors_preset(Control.PRESET_FULL_RECT); r.material = f; root.add_child(r); var sol := "res://%s/arte/sol%s.png" % ["iso_cap8" if a[0] == "barrio" else cap, m.suf]
	for k in ["chico", "chicos"]: f.set_shader_parameter(k, vp.get_texture())
	for k in [["sol", load(sol)], ["der", cam.basis.x], ["arr", cam.basis.y], ["mira", -cam.basis.z], ["asol", aj.ASOL.normalized()], ["ppm", ppm]]: f.set_shader_parameter(k[0], k[1])
	for s in l:
		var q := s.strip_edges().split(" ", false); var es := float(q[3]) if q.size() > 3 else 2.0; var t := Vector2i((Vector2(root.size) / es).ceil()) + Vector2i(4, 4); t += t % 2; vp.size = t; cam.size = t.y / ppm; var foco := Vector3(float(q[1]), 0.8, float(q[2])); cam.position = foco + cam.basis.z * (42.0 if es >= 2.0 else 80.0); m.sol.directional_shadow_max_distance = 78.0 if es >= 2.0 else 150.0
		for k in [["pantalla", Vector2(root.size)], ["tam", Vector2(t)], ["escala", es], ["centro", foco]]: f.set_shader_parameter(k[0], k[1])
		for x: ShaderMaterial in m.recortan + [m.mat_hojas]: x.set_shader_parameter("jugador", foco)
		m._elige_t = 0.0; m._siembra(Vector2(foco.x, foco.z), 60); m.avanza(0.1, Vector2(foco.x, foco.z)); m.faros(func(p): var d: Vector3 = p - foco; return Vector2(root.size) / 2.0 + Vector2(d.dot(cam.basis.x), -d.dot(cam.basis.y)) * ppm * es)
		for i in 4: await process_frame
		await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s/%s.png" % [a[1], q[0]])
	quit()
