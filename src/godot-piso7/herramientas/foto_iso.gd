extends SceneTree
## Fotos de la entrada y la salida de Tunuyán isométrico, para ver que el resto del juego se vuelve a dibujar bien:
##   xvfb-run -a godot --path . --fixed-fps 60 --resolution 1280x576 -s herramientas/foto_iso.gd -- carpeta
var j: Juego

func _initialize() -> void:
	RenderingServer.render_loop_enabled = false # solo se dibuja lo que se guarda; necesita --fixed-fps
	j = (load("res://escenas/juego.tscn") as PackedScene).instantiate()
	root.add_child(j)
	await _pasa(20)
	j._cierra_portada()
	j._anota({"cartuchos": 9, "botiquines": 2, "destino": "S"})
	j._tunuyan()
	await _pasa(150)
	await _foto("1-titulo")
	while j.iso.historia.va != 0:
		await _pasa(1)
	await _pasa(200)
	await _foto("2-baja")
	j.iso.historia.acomoda(15)
	j.iso.historia.despega()
	await _pasa(420)
	await _foto("3-despega")
	while j.iso:
		await _pasa(1)
	await _pasa(170)
	await _foto("4-titulo-cap3")
	await _pasa(400)
	await _foto("5-cap3")
	quit()

func _pasa(n: int) -> void:
	for i in n:
		await process_frame

func _foto(n: String) -> void:
	RenderingServer.render_loop_enabled = true
	for i in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0].path_join(n + ".png"))
	RenderingServer.render_loop_enabled = false
