extends "res://herramientas/probar.gd"
## Fotos del valle de punta a punta, y de las piezas en primera persona.  godot --path . -s herramientas/probar_cap1.gd -- carpeta

func _corre(_cual: String) -> void:
	await cuadros(5)
	j.hud.tactil = "tactil" in OS.get_cmdline_user_args()
	j.empezar_en_el_valle(1)
	await cuadros(10)
	j.hud.capitulo_t = 5.3
	await cuadros(20)
	j.hud._dialogo = []
	j.partida.escopeta = true
	j.partida.con_escopeta = true
	j.partida.cartuchos = 6
	for e in j.planta.enemigos:
		if e.x < 1500.0:
			e.modo = "nada"
	for x: int in [90, 420, 840, 1180, 1500, 1850]:
		en("piso", x)
		await cuadros(40)
		j.hud._dialogo = []
		await foto("v%d" % x)
	for c: String in ["tomero", "vecino", "galpon"]:
		j.pieza.entrar(c)
		await cuadros(40)
		j.hud._dialogo = []
		await foto("c-" + c)
	quit()
