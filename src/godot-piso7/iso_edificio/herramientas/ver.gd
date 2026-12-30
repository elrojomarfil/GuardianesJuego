extends SceneTree
# Una lámina con las poses de alguien, a plena luz: -s herramientas/ver.gd -- josefa
func _init() -> void:
	var q: String = OS.get_cmdline_user_args()[0]; root.size = Vector2i(1500, 960); var vp := SubViewport.new(); vp.size = Vector2i(500, 320); vp.own_world_3d = true; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; root.add_child(vp)
	var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = 320 / 26.0; c.rotation_degrees = Vector3(-48, 45, 0); c.cull_mask = 1; vp.add_child(c); c.position = c.basis.z * 40; var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color("605850"); c.environment = e; var mat := ShaderMaterial.new(); mat.shader = load("res://iso_edificio/shaders/cuerpo.gdshader")
	await process_frame; var g: Node3D = load("res://iso_edificio/modelos/%s.glb" % q).instantiate(); var an: PackedStringArray = g.find_children("*", "AnimationPlayer")[0].get_animation_list(); var i := 0; print(an)
	for a in an:
		for k in 2:
			var n: Node3D = load("res://iso_edificio/modelos/%s.glb" % q).instantiate(); vp.add_child(n); var x := (i % 9 - 4) * 2.05; var y := (i / 9 - 2.0) * 2.9 + 1.0; i += 1; n.position = c.basis.x * x + Vector3(c.basis.z.x, 0, c.basis.z.z).normalized() * y; n.rotation.y = [-0.8, 0.6][k]
			for m: MeshInstance3D in n.find_children("*", "MeshInstance3D"): m.material_override = mat; m.set_instance_shader_parameter("propio", 1.0); if m.name == "roto": m.visible = a == "muere"
			var p: AnimationPlayer = n.find_children("*", "AnimationPlayer")[0]; p.play(a); p.seek(p.get_animation(a).length * (0.3 if k == 0 else 0.65), true); p.pause()
	var r := TextureRect.new(); r.texture = vp.get_texture(); r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; r.stretch_mode = TextureRect.STRETCH_SCALE; r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; r.size = root.size; root.add_child(r); for z in 4: await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("/tmp/f/ver-%s.png" % q); quit()
