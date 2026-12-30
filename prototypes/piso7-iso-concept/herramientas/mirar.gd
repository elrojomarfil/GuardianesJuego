extends SceneTree
# PROTOTYPE - NOT FOR PRODUCTION. Solo el lugar y la luz: godot --path . -s herramientas/mirar.gd -- x z angulo prueba nombre piso [puertas abiertas]
func _init() -> void:
	var a := OS.get_cmdline_user_args(); var s := Vector2i(1280, 720); root.size = s; var esc := 3.0; var t := Vector2i((Vector2(s) / esc).ceil()) + Vector2i(4, 4); t += t % 2
	var vp := SubViewport.new(); vp.size = t; vp.own_world_3d = true; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; root.add_child(vp); var vl := SubViewport.new(); vl.size = t * 2; vl.render_target_update_mode = SubViewport.UPDATE_ALWAYS; root.add_child(vl); vl.world_3d = vp.world_3d if vp.world_3d else vp.find_world_3d()
	var w := Mundo.new(); vp.add_child(w); w.arma(a[5]); var cs := []
	for k in 2: var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.near = 1; c.far = 90; c.size = t.y / 26.0; c.rotation_degrees = Vector3(-48, 45, 0); c.cull_mask = 1 + k; (vp if k == 0 else vl).add_child(c); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color.BLACK; c.environment = e; cs.append(c)
	var air := SubViewport.new(); air.size = t / 2; air.disable_3d = true; air.render_target_update_mode = SubViewport.UPDATE_ALWAYS; var ar := ColorRect.new(); ar.size = t / 2; ar.material = w.material("aire"); air.add_child(ar); root.add_child(air)
	w.reparte(); w.prendidas = false; w.luces(false); var p := Vector2(float(a[0]), float(a[1])); var g := deg_to_rad(float(a[2])); var d := Vector2.from_angle(g)
	for q in a.slice(6): w.abre(q, true, true)
	var foco := Vector3(p.x, 0.8, p.y); if float(a[3]) > 0.5: foco = Vector3(10.5, 0, 5)
	for c in cs: c.position = foco + c.basis.z * 42; if float(a[3]) > 0.5: c.size *= 1.45
	w.pon("lin_f", 1.0); w.pon("lin_p", Vector3(p.x + d.x * 0.4, 1.15, p.y + d.y * 0.4)); w.pon("lin_d", Vector3(d.x, -0.22, d.y).normalized()); w.pon("noche", Ajustes.NOCHE); w.pon("cuerpos", PackedVector4Array([Vector4(p.x, p.y, 0.25, 1.65), Vector4.ZERO, Vector4.ZERO])); var am: ShaderMaterial = ar.material; am.set_shader_parameter("centro", foco); am.set_shader_parameter("chico", vp.get_texture()); am.set_shader_parameter("clara", vl.get_texture()); am.set_shader_parameter("tam", Vector2(t)); am.set_shader_parameter("der", cs[0].basis.x); am.set_shader_parameter("arr", cs[0].basis.y); am.set_shader_parameter("mira", -cs[0].basis.z); am.set_shader_parameter("metros", Vector2(t) / 26.0)
	var f := ShaderMaterial.new(); f.shader = load("res://shaders/final.gdshader"); for k in {"chico": vp.get_texture(), "clara": vl.get_texture(), "aire": air.get_texture(), "pantalla": Vector2(s), "tam": Vector2(t), "escala": esc, "prueba": float(a[3])}.keys(): f.set_shader_parameter(k, {"chico": vp.get_texture(), "clara": vl.get_texture(), "aire": air.get_texture(), "pantalla": Vector2(s), "tam": Vector2(t), "escala": esc, "prueba": float(a[3])}[k])
	var r := ColorRect.new(); r.size = s; r.material = f; root.add_child(r)
	for i in 40: w.avanza(0.05, p); await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("/tmp/f/%s.png" % a[4]); var im := w._sv_alcance.get_texture().get_image(); print("ALC ", range(0, 1024, 100).map(func(x): return im.get_pixel(x, 0))); w._sv_memoria.get_texture().get_image().save_png("/tmp/f/mem.png"); vl.get_texture().get_image().save_png("/tmp/f/luz.png"); quit()
