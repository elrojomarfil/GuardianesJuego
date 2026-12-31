extends SceneTree
# Los dibujos de la cuadrícula, sacados de los modelos:  xvfb-run godot --path . -s iso_inventario/herramientas/iconos.gd [-- nombres]     (después, --import)
const DE := {"pilas": [0, 0.0], "botiquin": [-22, 0.25], "balas38": [-24, 0.5], "cartuchos": [-10, 0.35], "caballito": [-18, 0.2], "cinta": [-28, 0.15], "barreta": [0, 0.0], "linterna": [0, 0.25], "llaves": [0, 0.0], "manojo": [0, 0.0], "foto": [-8, 0.1], "mapa": [-6, 0.35], "carta": [-6, 0.35], "gasas": [-20, 0.3], "vendas": [0, 0.2], "suero": [0, 0.0], "agua": [-20, 0.15], "comida": [0, 0.3], "vianda": [-20, 0.4], "antibioticos": [-10, 0.2]}
func _init() -> void:
	var f := InvMochila.lee_fichas(); var v := InvVisor.new(); root.add_child(v); v.cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	var solo := OS.get_cmdline_user_args(); for id: String in f:
		if int(f[id].w) == 0 or InvVisor.OTRO.has(id) or solo and not id in solo: continue
		var t := Vector2i(int(f[id].w), int(f[id].h)) * InvPantalla.CELDA; v.size = t; v.pone(id, 0.0, false); var d: Array = DE.get(id, [0, 0.12]); v.pivote.basis = Basis(Vector3.RIGHT, d[1]) * Basis(Vector3.UP, deg_to_rad(d[0]))
		if id == "manojo": v.pivote.basis = Basis(Vector3.BACK, PI / 2) * v.pivote.basis
		var c := AABB(); var p := true
		for m: MeshInstance3D in v._nodo.find_children("*", "MeshInstance3D", true, false): for q in m.mesh.get_faces():
			var w: Vector3 = v.pivote.basis * (m.transform * q + v._nodo.position); c = AABB(w, Vector3.ZERO) if p else c.expand(w); p = false
		v.cam.size = maxf(c.size.y * t.y / (t.y - 6.0), c.size.x * t.y / (t.x - 6.0)); v.cam.position = Vector3(c.get_center().x, c.get_center().y, c.size.length() * 2 + 1); v.cam.far = 500.0
		await process_frame; await RenderingServer.frame_post_draw; var i := v.get_texture().get_image(); i.convert(Image.FORMAT_RGBA8); var o := i.duplicate() as Image
		for y in t.y: for x in t.x:
			var k := i.get_pixel(x, y)
			if k.a > 0.5: o.set_pixel(x, y, Color(roundf(pow(k.r / k.a, 0.9) * 22) / 22, roundf(pow(k.g / k.a, 0.9) * 22) / 22, roundf(pow(k.b / k.a, 0.9) * 22) / 22)); continue
			var b := false; for q: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]: var r := Vector2i(x, y) + q; if Rect2i(Vector2i.ZERO, t).has_point(r) and i.get_pixelv(r).a > 0.5: b = true
			o.set_pixel(x, y, Color("0d0a12") if b else Color(0, 0, 0, 0))
		o.save_png(ProjectSettings.globalize_path("res://iso_inventario/arte/%s.png" % id))
	quit()
