extends "res://herramientas/probar.gd"
## Fotos de la portada.  godot --path . -s herramientas/probar_portada.gd -- carpeta [torre|nubes]

func _corre(cual: String) -> void:
	await cuadros(12)
	j.hud.tactil = "tactil" in OS.get_cmdline_user_args()
	await foto("toca")
	j.menu.tapado = false
	j.menu._t = 0.0
	j.menu.empezo.emit()
	await cuadros(90)
	await foto("torre")
	if cual == "torre":
		quit()
		return
	if cual == "nubes": # doce segundos, una foto por segundo
		for i in 12:
			await cuadros(60)
			await foto("nubes%02d" % i)
		quit()
		return
	j.menu._elige(j.menu.items().size() - 1)
	await cuadros(30)
	await foto("capitulos")
	quit()
