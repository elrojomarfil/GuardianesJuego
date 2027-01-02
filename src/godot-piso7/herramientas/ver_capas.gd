extends SceneTree
# Las piernas y los brazos por separado (scripts/dos_capas.gd), en tiras: godot --path . --fixed-fps 60 -s herramientas/ver_capas.gd -- salida.png
# Cada renglón: quién, lo que hace con los brazos, a qué velocidad va y hacia dónde (grados respecto de hacia donde apunta).
const N := 9
const RENGLONES := [["iso_cap5", "tomero", "recarga", 1.75, 0], ["iso_cap5", "tomero", "recarga", 0.95, 0, true], ["iso_cap5", "tomero", "tira", 1.05, 0], ["iso_cap6", "josefa", "tira", 2.2, 0], ["iso_cap6", "josefa", "tira", 2.2, 90], ["iso_cap6", "josefa", "tira", 2.2, 135], ["iso_cap6", "josefa", "tira", 2.2, 180], ["iso_cap6", "josefa", "recarga", 1.75, 0]]
func _init() -> void:
	await process_frame
	var W := 1.4; var H := 1.95; root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED; root.size = Vector2i(N * 140, RENGLONES.size() * 195); var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = H * RENGLONES.size(); cam.rotation_degrees = Vector3(-25, 25, 0); root.add_child(cam); cam.position = cam.basis.z * 50; cam.far = 200
	var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color("404858"); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color.WHITE; e.ambient_light_energy = 0.7; cam.environment = e; var s := DirectionalLight3D.new(); s.rotation_degrees = Vector3(-50, -30, 0); root.add_child(s); var m := StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true
	for f in RENGLONES.size(): for i in N:
		var R: Array = RENGLONES[f]; var o: Node3D = load("res://%s/modelos/%s.glb" % [R[0], R[1]]).instantiate(); root.add_child(o); var p: AnimationPlayer = o.find_children("*", "AnimationPlayer")[0]; var q: Skeleton3D = o.find_children("*", "Skeleton3D")[0]; p.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		var l := PackedInt32Array(); for b in ["lomo", "pecho", "cabeza", "brazoc", "brazol", "antec", "antel", "manoc", "manol", "arma", "linterna", "cola1", "cola2", "cola3", "cola4"]: if q.find_bone(b) >= 0: l.append(q.find_bone(b))
		var c := DosCapas.new(p, q, l); p.play(R[2]); var v: Vector2 = Vector2.from_angle(deg_to_rad(R[4])) * R[3]; var otros := {"camina": "camina0", "corre": "corre0"} if R[1] == "josefa" else {}
		for k in 30 + i * 5:
			if R[2] == "tira" and k % 22 == 0: p.stop(true); p.play("tira")
			c.anda(v, R[3], Vector2.RIGHT, R.size() > 5, otros); p.advance(1.0 / 60.0); c.aplica(1.0 / 60.0)
		o.position = cam.basis.x * W * (i - (N - 1) / 2.0) + cam.basis.y * (H * ((RENGLONES.size() - 1) / 2.0 - f) - 0.72); for z: MeshInstance3D in o.find_children("*", "MeshInstance3D"): z.material_override = m; z.visible = String(z.name) in ["cuerpo", "escopeta", "pistola"]
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0]); quit()
