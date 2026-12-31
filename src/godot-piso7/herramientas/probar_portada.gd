extends "res://herramientas/probar.gd"
## Fotos de la portada.  godot --path . -s herramientas/probar_portada.gd -- carpeta [torre|escenas|viajes]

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
	j.menu._elige(j.menu.items().size() - 1)
	await cuadros(30)
	await foto("capitulos")
	if cual == "viajes":
		j.portada.viajar(1, func() -> void: print("llegó"), true)
		for i in 9:
			await cuadros(9)
			await foto("viaje%d" % i)
		quit()
		return
	for n in 11:
		j.menu._marca(n)
		j.portada.muestra(n + 1)
		await cuadros(20)
		await foto("va%d" % (n + 1))
		await cuadros(60)
		await foto("cap%d" % (n + 1))
	quit()
