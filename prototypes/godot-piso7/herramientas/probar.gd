extends SceneTree
## Corre la prueba sola, la lleva a cada momento y guarda fotos.  godot --path . -s herramientas/probar.gd -- carpeta [momento]
var j: Node
var dir := ""

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	dir = a[0]
	j = (load("res://escenas/juego.tscn") as PackedScene).instantiate()
	root.add_child(j)
	_corre(a[1] if a.size() > 1 else "")

func cuadros(n: int) -> void:
	for i in n:
		await process_frame

func foto(n: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [dir, n])
	print("foto ", n, " cuadro ", Engine.get_process_frames(), " ", Performance.get_monitor(Performance.TIME_FPS))

func en(zona: String, x: float) -> void:
	j.zona = zona
	j.josefa.px = x
	j.cam_x = x - 140.0

func _corre(cual: String) -> void:
	await cuadros(5)
	if cual in ["", "titulo"]:
		await foto("titulo")
	j._empieza()
	j.hud.aviso = ""
	j.hud.tactil = false
	if cual in ["", "7b"]:
		en("piso", 120)
		await cuadros(40)
		await foto("7b")
	j.puerta_b = true
	j.llaves = true
	if cual in ["", "pasillo"]:
		en("piso", 690)
		await cuadros(40)
		await foto("pasillo")
	j.puerta_a = true
	j.etapa = "encerrado"
	j._prox_golpe = 1e9
	if cual in ["", "7a"]:
		en("7A", 1180)
		await cuadros(40)
		await foto("7a")
	if cual in ["", "sillon"]:
		en("7A", 1062)
		j.cam_x = 1000.0
		await cuadros(40)
		await foto("sillon")
	if cual in ["", "pelea"]:
		en("7A", 1330)
		j.banio = true
		j._sale_ramirez()
		await cuadros(45)
		await foto("pelea")
		j.ramirez._revienta_prueba() if j.ramirez.has_method("_revienta_prueba") else j.ramirez._muere()
		await cuadros(40)
		await foto("revienta")
	quit()
