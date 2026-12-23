extends "res://herramientas/probar.gd"
## Fotos del cielo del valle, los vuelos y la portada, sin nada adelante.  godot --path . -s herramientas/probar_cielo.gd -- carpeta [valle|vueloN|vueloS]

func _corre(cual: String) -> void:
	await cuadros(5)
	await call(cual)
	quit()

func valle() -> void:
	j.empezar_en_el_valle(1)
	await cuadros(5)
	j.hud.capitulo_t = 5.3
	for e in j.planta.enemigos:
		e.modo = "nada"
	for q: Array in [[1, 90, 0.0], [1, 1100, 0.0], [2, 2560, 5.0], [2, 2690, 400.0]]:
		(j.planta as Valle).capitulo = q[0]
		en("piso", q[1])
		await cuadros(6)
		j.planta.pista._nave_t = q[2] - 0.5 if q[2] > 0.0 else -1.0
		j.partida.visto.nodriza = true
		(j.planta as Valle).ente.visible = q[0] == 1
		j.partida.vida = 60.0
		j.hud._dialogo = []
		await foto("s%d-%d" % [q[0], q[1]])
		for i in 200: # hasta que haya un relámpago
			await cuadros(1)
			var r := Tormenta.rayo(j.tiempo)
			if r.w > 0.0 and maxf(r.x, maxf(r.y, r.z)) > 0.7:
				break
		await foto("s%d-%d-rayo" % [q[0], q[1]])

func vueloN() -> void:
	await _vuela("N")

func vueloS() -> void:
	await _vuela("S")

func _vuela(rumbo: String) -> void:
	j.empezar_en_el_valle(2)
	await cuadros(5)
	j.volar(rumbo)
	await cuadros(30)
	j.hud._dialogo = []
	j.hud.capitulo_t = 99.0
	for a: float in [0.0, 0.3, 0.5, 0.65, 0.8, 1.0]:
		var v: Vuelo = j.vuelo
		v.dist = a * 9000.0
		for i in 3:
			v.alba = a
			await cuadros(1)
		await foto("%s%d" % [rumbo, int(a * 100)])
