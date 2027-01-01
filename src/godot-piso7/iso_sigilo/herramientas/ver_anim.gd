extends SceneTree
# Tiras de animación: godot --path . -s iso_sigilo/herramientas/ver_anim.gd -- salida.png cuadros quién anim anim ... + quién anim ...
func _init() -> void:
	var a := OS.get_cmdline_user_args(); var n := int(a[1]); var filas := []; var quien := ""
	for q in a.slice(2):
		if q == "+": quien = ""
		elif quien == "": quien = q
		else: filas.append([quien, q])
	var W := 1.5; var H := 1.9; root.size = Vector2i(n * 150, filas.size() * 190); var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = H * filas.size(); cam.rotation_degrees = Vector3(-25, 25, 0); root.add_child(cam); cam.position = cam.basis.z * 50; cam.far = 200
	var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color("404858"); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color.WHITE; e.ambient_light_energy = 0.7; cam.environment = e; var s := DirectionalLight3D.new(); s.rotation_degrees = Vector3(-50, -30, 0); root.add_child(s); var m := StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = false
	for f in filas.size(): for i in n:
		var o: Node3D = load("res://iso_sigilo/modelos/%s.glb" % filas[f][0]).instantiate(); root.add_child(o); var p: AnimationPlayer = o.find_children("*", "AnimationPlayer")[0]; p.play(filas[f][1]); p.seek(p.current_animation_length * i / (n - 1.0) * 0.999, true); p.pause()
		o.position = cam.basis.x * W * (i - (n - 1) / 2.0) + cam.basis.y * (H * ((filas.size() - 1) / 2.0 - f) - 0.72); for q: MeshInstance3D in o.find_children("*", "MeshInstance3D"): q.material_override = m; q.visible = not String(q.name) in ["fal", "maza", "pala", "canio"] or filas[f][0] == "soldado"
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(a[0]); quit()
