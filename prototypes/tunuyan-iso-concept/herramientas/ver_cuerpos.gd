# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
# Una lámina con los cuerpos desde varios ángulos: godot --path . -s herramientas/ver_cuerpos.gd -- salida.png cuerpo anim [anim ...]
func _init():
	var a := OS.get_cmdline_user_args(); var q := a[1]; var anims := a.slice(2); var ang := 8; var W := 72; var H := 74
	var vp := SubViewport.new(); vp.size = Vector2i(W * ang, H * anims.size()); vp.own_world_3d = true; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; root.add_child(vp)
	var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = vp.size.y / 28.0; cam.rotation_degrees = Vector3(-40, 45, 0); vp.add_child(cam); cam.position = cam.basis.z * 60.0
	var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color("7a7a4a"); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color("7a86b8"); e.ambient_light_energy = 0.7; cam.environment = e
	var s := DirectionalLight3D.new(); s.rotation_degrees = Vector3(-40, 100, 0); s.light_color = Color("ffd9a0"); s.light_energy = 1.3; vp.add_child(s)
	var mat := ShaderMaterial.new(); mat.shader = load("res://shaders/cuerpo.gdshader")
	for f in anims.size():
		for k in ang:
			var n: Node3D = load("res://modelos/%s.glb" % q).instantiate(); vp.add_child(n)
			for m in n.find_children("*", "MeshInstance3D"): m.material_override = mat
			n.position = cam.basis.x * ((k + 0.5) * W - vp.size.x / 2.0) / 28.0 - cam.basis.y * ((f + 0.88) * H - vp.size.y / 2.0) / 28.0
			var p: AnimationPlayer = n.find_children("*", "AnimationPlayer")[0]; var an: String = anims[f]; var t := -1.0
			if an.contains("@"): t = float(an.split("@")[1]); an = an.split("@")[0]
			n.rotation.y = (k * TAU / ang) if t >= 0.0 or anims.size() > 0 else 0.0
			p.play(an); p.seek(t if t >= 0.0 else p.get_animation(an).length * k / ang, true); p.pause()
			if t < 0.0: n.rotation.y = -PI / 4 + 0.6
	for i in 4: await process_frame
	var im := vp.get_texture().get_image(); im.resize(im.get_width() * 2, im.get_height() * 2, Image.INTERPOLATE_NEAREST); im.save_png(a[0]); quit()
