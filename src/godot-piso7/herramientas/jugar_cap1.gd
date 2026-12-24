extends "res://herramientas/jugar.gd"
## Juega el Cap. 1 con toques simulados:  godot --headless --path . --fixed-fps 60 -s herramientas/jugar_cap1.gd -- todo | ente | punos | morir | olas

var ultimo := ""

func _capitulo() -> int:
	return 1

func _corre() -> void:
	await espera(20)
	j.con(j.tomero)
	j.tomero.lastimada.connect(func() -> void: hizo["heridas"] += 1)
	j.tomero.zafo.connect(func(_d: int, _c: float) -> void: hizo["zafadas"] += 1)
	j.termino.connect(func(n: int) -> void: ultimo = "cap%d" % n)
	j.empezar_en_el_valle(1)
	for i in 400:
		if h.capitulo_t > 2.0:
			break
		await espera(1)
	bien(h.capitulo_t >= 0.0 and "ente-grita-lejos" in sonaron, "sale el título y se oye el grito")
	await espera(260)
	await oye("intro")
	match OS.get_cmdline_user_args()[0]:
		"todo": await _todo()
		"ente": await _directo()
		"olas": await _directo(true)
		"morir": await _morir()
	_cuenta()

func _armado() -> void:
	var p := j.partida
	p.escopeta = true
	p.con_escopeta = true
	p.mochila = true
	p.cartuchos = 23
	p.visto.merge({"tutorialEscopeta": true, "tutorialCompuerta": true})
	for e in j.planta.enemigos:
		e.modo = "nada"
		e.visible = false

func _todo() -> void:
	var p := j.partida
	print("— la casa —")
	await usa(335, "ENTRAR", "casaTomero")
	await cosa("radio", "Escuchar", "radio")
	await cosa("foto", "", "foto")
	await cosa("escopeta", "Tomar", "escopeta")
	await cosa("mochila", "Tomar", "mochila")
	bien(p.escopeta and p.mochila and p.cartuchos == 15, "sale armado, con 15 cartuchos")
	await cosa("salir")
	await espera(110)
	bien(h.tapado(), "aparece el tutorial de la escopeta")
	await toca(Vector2(190, 120))
	await espera(20)
	print("— las compuertas —")
	await _limpia_hasta(680)
	await _compuerta(0, true)
	await _limpia_hasta(1100)
	await _compuerta(1)
	print("— los vecinos —")
	await _limpia_hasta(1330)
	await usa(1240, "ENTRAR", "casaVecino")
	await cosa("mapa", "Tomar", "mapa")
	bien(h.mapa, "se abre el mapa")
	await toca(Vector2(190, 120))
	bien(not h.mapa, "se cierra")
	await cosa("botiquin", "Tomar", "botiquin")
	await cosa("nota", "Leer", "nota")
	await cosa("salir")
	await espera(110)
	await _limpia_hasta(1700)
	await _compuerta(2)
	await _limpia_hasta(1900)
	var antes := p.cartuchos
	await ir(1840)
	bien(p.cartuchos >= antes + 7, "junta la caja de cartuchos (%d)" % p.cartuchos)
	await usa(1805, "PUERTA", "cerrada")
	await _pelea_ente(true)

func _limpia_hasta(x: float) -> void:
	var l := []
	for e in j.planta.enemigos:
		if (e as Poseido).vivo() and e.x < x:
			l.append(String(e.name))
	if not l.is_empty():
		await _pelea_con(l, j.partida.cartuchos == 0)

func _compuerta(i: int, primera := false) -> void:
	var v := j.planta as Valle
	await ir(Valle.COMPUERTAS[i] + Valle.VOLANTE.x)
	await espera(3)
	if primera and h.tapado():
		bien(true, "aparece el tutorial de la compuerta")
		await toca(Vector2(190, 120))
		await espera(4)
	bien(h.puede == "GIRAR", "se puede girar el volante %d (dice '%s')" % [i, h.puede])
	for n in 12:
		if v.abiertas[i] > 0.0:
			break
		await toca(h._accion_c())
		await espera(26)
	bien(v.abiertas[i] > 0.0, "se abre la compuerta %d" % i)
	await espera(50)
	bien(j.josefa.hondo == 0.0 and j.josefa.estado == "quieto", "vuelve al camino (%s)" % j.josefa.estado)
	if i < 3:
		for n in 900:
			if v.agua >= Valle.COMPUERTAS[i + 1] - 1.0:
				break
			await espera(1)
		bien(v.agua >= Valle.COMPUERTAS[i + 1] - 1.0, "el agua llega a la otra compuerta")

func _directo(con_ola := false) -> void:
	_armado()
	var v := j.planta as Valle
	if con_ola:
		v.agua = Valle.COMPUERTAS[3]
		v._meta = v.agua
		for i in 3:
			v.abiertas[i] = 1.0
	j.josefa.px = 1700.0
	await espera(5)
	await _pelea_ente(con_ola)

func _soltar_todo() -> void:
	palanca(Vector2.ZERO)
	if h._dedo_accion >= 0:
		dedo(1, h._accion_c(), false)

## Un jugador que esquiva casi siempre y tira al ojo.
func _pelea_ente(con_ola: bool) -> void:
	var v := j.planta as Valle
	var e := v.ente
	if con_ola:
		while j.partida.vida < 6 and j.partida.botiquines > 0:
			j.partida.botiquines -= 1
			j.partida.vida = 6
	if con_ola: # lo despierta y vuelve a la compuerta
		await ir(1840)
		for i in 60:
			if e.despierto():
				break
			await espera(1)
		await ir(Valle.COMPUERTAS[3] + 8.0)
	print("— el Ente —")
	var t0 := reloj
	var modos := {}
	var esquivo := {}
	var gira := 0
	var ult := reloj
	while e.vivo() and reloj - t0 < 60 * 200:
		var q := j.josefa
		modos[e.modo] = modos.get(e.modo, 0) + 1
		if reloj - ult > 300:
			ult = reloj
			print("   . %.0f s: Ente %s x%.0f %.1f cd%.1f | él x%.0f %s apunta %s %.2f, %d cartuchos, vida %.1f, dedo %d, palanca %s" % [(reloj - t0) / 60.0, e.modo, e.x, e.vida, e._cd, q.centro(), q.estado, q.apunta, q.angulo, j.partida.cartuchos, j.partida.vida, h._dedo_accion, h.entrada().palanca])
		if not q.viva():
			_soltar_todo()
			await espera(100)
			await toca(Vector2(190, 120))
			await espera(70)
			bien(q.viva() and e.despierto() and absf(q.px - 1820.0) < 30.0, "vuelve al lado del Ente (%.0f, vida del Ente %.0f)" % [q.px, e.vida])
			continue
		if h.hablando():
			await lee()
			continue
		if con_ola and v.abiertas[3] == 0.0 and q.estado in ["quieto", "guardia"] and absf(q.centro() - 1908.0) > 10.0:
			await ir(1908)
			continue
		if q.estado == "agarrada":
			_soltar_todo()
			hizo["agarres " + h.forcejeo] = hizo.get("agarres " + h.forcejeo, 0) + 1
			while q.estado == "agarrada":
				if h.forcejeo == "lados":
					palanca(Vector2(0.9 if reloj % 24 < 12 else -0.9, 0))
					await espera(12)
				else:
					await toca(h._accion_c())
					await espera(9)
			palanca(Vector2.ZERO)
			continue
		if con_ola and v.abiertas[3] > 0.0 and not e.mojado:
			await espera(4)
			continue
		if con_ola and v.abiertas[3] == 0.0 and h.puede == "GIRAR" and e.modo != "rayo" and v.agua >= Valle.COMPUERTAS[3] - 2.0:
			gira += 1
			await toca(h._accion_c())
			await espera(24)
			continue
		if e.modo == "rayo" and e.t > j.ajustes.rayo_carga - 0.05 and e.t < j.ajustes.rayo_carga + j.ajustes.rayo_dura:
			_soltar_todo()
			if not e.bajo:
				palanca(Vector2(0, 0.9))
				await espera(20)
				palanca(Vector2.ZERO)
				esquivo.alto = true
			elif not e._rayo.is_empty() and e._rayo[1].x - q.centro() < 22.0 and e._rayo[1].x > q.centro() and q.alto == 0.0:
				await toca(h._salto_c())
				esquivo.bajo = true
			await espera(1)
			continue
		if e.modo in ["agarra", "golpe"] and q.alto == 0.0 and randf() < 0.05: # y a veces esquiva a tiempo
			_soltar_todo()
			await toca(h._salto_c())
		var d := e.ojo().distance_to(Vector2(q.centro(), Datos.PISO - 28.0))
		if d > 140.0:
			palanca(Vector2(0.95, 0))
			await espera(4)
			continue
		if q.estado in ["pecho", "tierra", "repta"]:
			palanca(Vector2(0, -0.9))
			await espera(6)
			palanca(Vector2.ZERO)
			await espera(20)
			continue
		if j.partida.cartuchos == 0:
			palanca(Vector2(0.95, 0))
			await espera(3)
			palanca(Vector2.ZERO)
			await toca(h._accion_c())
			await espera(8)
			continue
		var b := Vector2(q.centro() + 14.0, Datos.PISO - 30.0)
		palanca((e.ojo() - b).normalized())
		if h._dedo_accion < 0:
			dedo(1, h._accion_c(), true)
			await espera(14)
		dedo(1, h._accion_c(), false)
		await espera(4)
		palanca(Vector2.ZERO)
		await espera(16)
	_soltar_todo()
	bien(not e.vivo(), "muere el Ente (%.0f s, %.1f de vida; a él le quedan %.1f corazones, %d vidas y %d cartuchos)" % [(reloj - t0) / 60.0, e.vida, j.partida.vida, j.partida.vidas, j.partida.cartuchos])
	print("   ", modos, " esquivó ", esquivo, " ", hizo)
	if con_ola:
		bien(e.mojado, "le pegó la ola")
	for i in 700:
		if ultimo != "":
			break
		await espera(1)
	bien(ultimo == "cap1", "termina el capítulo")

func _morir() -> void:
	var p := j.partida
	j.josefa.px = 1000.0
	p.visto.tutorialCompuerta = true
	for v in [2, 1]:
		j.josefa.herir(99, 1200.0)
		await espera(120)
		bien(p.vidas == v, "queda con %d vidas" % p.vidas)
		await toca(Vector2(190, 120))
		await espera(70)
		bien(j.josefa.viva() and absf(j.josefa.px - 313.0) < 3.0, "vuelve a la última casa (%.0f)" % j.josefa.px)
		j.josefa.px = 1000.0
		j.josefa.inmune = 0.0
		await espera(3)
	j.josefa.herir(99, 1200.0)
	await espera(120)
	await toca(Vector2(190, 120))
	await espera(70)
	await lee()
	bien(p.vidas == 3 and absf(j.josefa.px - 80.0) < 3.0, "sin vidas, empieza de nuevo en su casa (%d vidas, x %.0f)" % [p.vidas, j.josefa.px])

func _cuenta() -> void:
	print("  sonaron: ", ", ".join(sonaron.keys()))
	_fin()
