extends SceneTree
# Fotos de la calle sola, sin juego: godot --path . -s herramientas/mirar.gd -- carpeta nombre x z escala + ...
func _init() -> void:
	var a := OS.get_cmdline_user_args(); var l := " ".join(a.slice(1)).split("+")
	var vp := SubViewport.new(); vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.own_world_3d = true; root.add_child(vp); var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.near = 1.0; cam.far = 170.0; cam.rotation_degrees = Vector3(Iso6Ajustes.ANGULO, Iso6Ajustes.GIRO, 0); vp.add_child(cam)
	var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color("0a0c14"); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.tonemap_mode = Environment.TONE_MAPPER_LINEAR; cam.environment = e
	var f := ShaderMaterial.new(); f.shader = load("res://iso_cap6/shaders/final.gdshader"); var m := Iso6Mundo.new(); m.suf = "-" + (OS.get_environment("CALLE") if OS.get_environment("CALLE") else "espana"); m.ambiente = e; m.final = f; vp.add_child(m); await process_frame; m.arma(cam.basis); var r := ColorRect.new(); r.set_anchors_preset(Control.PRESET_FULL_RECT); r.material = f; root.add_child(r)
	for k in ["chico", "chicos"]: f.set_shader_parameter(k, vp.get_texture())
	for k in [["sol", load("res://iso_cap6/arte/sol%s.png" % m.suf)], ["der", cam.basis.x], ["arr", cam.basis.y], ["mira", -cam.basis.z], ["asol", Iso6Ajustes.ASOL.normalized()], ["ppm", Iso6Ajustes.PPM]]: f.set_shader_parameter(k[0], k[1])
	for s in l:
		var q := s.strip_edges().split(" ", false); var es := float(q[3]) if q.size() > 3 else 2.0; var t := Vector2i((Vector2(root.size) / es).ceil()) + Vector2i(4, 4); t += t % 2; vp.size = t; cam.size = t.y / Iso6Ajustes.PPM; var foco := Vector3(float(q[1]), 0.8, float(q[2])); cam.position = foco + cam.basis.z * (42.0 if es >= 2.0 else 80.0); m.sol.directional_shadow_max_distance = 78.0 if es >= 2.0 else 150.0
		for k in [["pantalla", Vector2(root.size)], ["tam", Vector2(t)], ["escala", es], ["centro", foco]]: f.set_shader_parameter(k[0], k[1])
		for x: ShaderMaterial in m.recortan + [m.mat_hojas]: x.set_shader_parameter("jugador", foco)
		m._elige_t = 0.0; m._siembra(Vector2(foco.x, foco.z), 60); m.avanza(0.1, Vector2(foco.x, foco.z)); m.faros(func(p): var d: Vector3 = p - foco; return Vector2(root.size) / 2.0 + Vector2(d.dot(cam.basis.x), -d.dot(cam.basis.y)) * Iso6Ajustes.PPM * es)
		for i in 4: await process_frame
		await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s/%s.png" % [a[0], q[0]])
	quit()
