extends SceneTree
# Todos los objetos en una lámina, desde cuatro lados:  xvfb-run godot --path . -s iso_inventario/herramientas/lamina.gd -- salida.png [nombres]
func _init() -> void:
	var a := OS.get_cmdline_user_args(); var l: Array = Array(a.slice(1)) if a.size() > 1 else Array(DirAccess.get_files_at("res://iso_inventario/modelos")).filter(func(f): return f.ends_with(".glb")).map(func(f): return f.trim_suffix(".glb")); const T := 150
	var i := Image.create(T * 4 * 2, T * ceili(l.size() / 2.0), false, Image.FORMAT_RGBA8); i.fill(Color("1c1a22")); var v := InvVisor.new(); v.size = Vector2i(T, T); root.add_child(v)
	for n in l.size(): for k in 4:
		v.pone(l[n], 0.0, false); v.pivote.basis = v._base([0.45, 1.9, PI + 0.4, -0.5][k]); if k == 3: v.pivote.basis = Basis(Vector3.RIGHT, 0.9 if l[n] != "caballito" else -1.1) * Basis(Vector3.UP, -0.4)
		await process_frame; await RenderingServer.frame_post_draw; i.blend_rect(v.get_texture().get_image(), Rect2i(0, 0, T, T), Vector2i(T * (k + (n % 2) * 4), T * (n / 2)))
	i.save_png(a[0]); quit()
