extends "res://herramientas/probar_cap5.gd"
## Fotos de la pelea contra varios.  xvfb-run godot --path . -s herramientas/probar_rodeo.gd -- carpeta fotos [tactil]
## Pone a cada zombie donde hace falta, para que cada foto muestre una cosa.

func _corre(_cual: String) -> void:
	await cuadros(5)
	j.hud.tactil = "tactil" in OS.get_cmdline_user_args()
	j.empezar_capitulo(5)
	await cuadros(10)
	j.hud.callar()
	j.hud.capitulo_t = -1.0
	j.partida.visto.c5Pelea = true
	await _va(21, 12, "piso", [1700])
	j.partida.fal = false
	j.hud.tutorial("pelea")
	await cuadros(50)
	await foto("1-tarjeta")
	j.hud._tutorial = false
	var t: Tomero = j.tomero
	var z := _pone([["poseido", 30.0], ["mujer", 56.0]])
	await cuadros(4)
	t._empuja_o_atras({"empuja": true}, 1)
	for i in 6:
		await cuadros(9)
		await foto("2-choque%d" % i)
	_calma(z)
	for i in 3:
		z[i % 2].tumba(1, 0.0)
		await cuadros(50)
	z[0].modo = "parando"
	z[0].t = 0.0
	for i in 3:
		await cuadros(16)
		await foto("3-parando%d" % i)
	z = _pone([["gordo", 36.0], ["poseido", -34.0], ["mujer", 64.0]])
	t.mirando = 1
	for i in 3:
		await cuadros(14)
		await foto("4-rodeado%d" % i)
	_calma(z)
	z = _pone([["poseido", 24.0]])
	await cuadros(4)
	z[0].tumba(1, 0.0)
	await cuadros(40)
	t.pisar(z[0])
	for i in 5:
		await cuadros(10)
		await foto("5-pisa%d" % i)
	_calma(z)
	z = _pone([["gordo", 36.0], ["poseido", -34.0], ["mujer", 64.0]])
	for i in 900: # hasta que uno lo agarre de atrás
		j.partida.vida = 5.0
		if t.estado == "agarrada" and t.agarre.ficha.el == "sujeta":
			break
		if t.estado == "agarrada":
			j._tiene.suelta()
			j.se_solto()
			t.agarre = null
			t.estado = "quieto"
		if i % 60 == 0:
			z[1].x = t.centro() - 30.0
			t.mirando = 1
			t.estado = "quieto"
			z[1]._sin_agarrar = 0.0
			z[1]._pego = false
			z[1]._a("ataca")
		await cuadros(1)
	for i in 5:
		await cuadros(14)
		await foto("6-de-atras%d" % i)
	quit()

func _calma(z: Array[Poseido]) -> void:
	for q in z:
		q.modo = "nada"
		q.visible = false

func _pone(quienes: Array) -> Array[Poseido]:
	var van: Array[Poseido] = []
	for e: Enemigo in j.planta.enemigos:
		e.modo = "nada"
		e.visible = false
	for q: Array in quienes:
		for e: Enemigo in j.planta.enemigos:
			if e.tipo == q[0] and e.zona == "piso" and e not in van and not e.get_meta("solo_a_ellos", false):
				e.x = j.josefa.centro() + float(q[1])
				e.modo = "camina"
				e.visible = true
				(e as Poseido).despertar()
				van.append(e as Poseido)
				break
	return van
