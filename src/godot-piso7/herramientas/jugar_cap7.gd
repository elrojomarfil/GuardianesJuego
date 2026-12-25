extends "res://herramientas/jugar_cap5.gd"
## Juega el Cap. 7 con toques simulados, por partes, con uno o con el otro:
##   godot --headless --path . --fixed-fps 60 -s herramientas/jugar_cap7.gd -- cruce7t | cruce7j | drones7t | drones7j | jefe7t | jefe7j | final7t | final7j | quieto7 | morir7

func _capitulo() -> int:
	return 7

func _corre() -> void:
	await espera(20)
	var a: String = OS.get_cmdline_user_args()[0]
	var con := "josefa" if a.ends_with("j") else "tomero"
	match a.rstrip("tj") if a.begins_with("cruce") or a.begins_with("drones") or a.begins_with("jefe") or a.begins_with("final") else a:
		"cruce7": await _cruce(con)
		"drones7": await _drones(con)
		"jefe7": await _jefe(con)
		"final7": await _termina(con)
		"quieto7": await _quieto()
		"morir7": await _se_muere()
	print("  corazones %d, vidas %d, balas %d y %d" % [j.partida.vida, j.partida.vidas, j.partida.balas, j.partida.balas_fal])
	_fin()

func _e() -> Encuentro:
	return j.planta as Encuentro

func _parte(con: String, momento: int) -> void:
	j.empezar_capitulo(7)
	await espera(5)
	j.hud._elige(1 if con == "josefa" else 0)
	await espera(50)
	h.capitulo_t = -1.0
	j.partida.c7 = momento
	j._al_cap7()
	await espera(40)

func _cruce(con: String) -> void:
	var p := j.partida
	j.empezar_capitulo(7)
	await espera(40)
	bien(h.opciones.size() == 2 and not j.josefa.visible, "pregunta con quién se sigue")
	h._elige(1 if con == "josefa" else 0)
	await _hasta(func() -> bool: return h.capitulo_t >= 0.0, 400)
	bien(h.capitulo_t >= 0.0 and p.con_quien == con, "sale el título del capítulo, con " + con)
	await espera(100)
	await toca(Vector2(190, 120))
	await _hasta(func() -> bool: return h.capitulo_t < 0.0, 400)
	await espera(20)
	bien(j.josefa.quien().to_lower() == con and j.espe.visible and not _e().otro.visible and p.perro == (con == "tomero"), "empieza con los suyos, y el otro no está")
	palanca(Vector2(0.95, 0))
	await _hasta(func() -> bool: return _e()._escena, 900)
	palanca(Vector2.ZERO)
	print("    x %.0f, %s, quieta %s, c7 %d, t %.1f, mira %s" % [j.josefa.centro(), j.josefa.estado, j.josefa.quieta, p.c7, h.capitulo_t, _e().mira()])
	bien(_e()._escena and "perro-grune" in sonaron, "el perro gruñe")
	await espera(230)
	bien(_e().otro.visible and "apunta2" in j.josefa.clave() and "apunta2" in _e().otro.clave(), "se apuntan (%s, %s)" % [j.josefa.clave(), _e().otro.clave()])
	bien("fal" not in sonaron and "pistola" not in sonaron, "y nadie dispara")
	await oye("c7MamaGrita", 300)
	await espera(150)
	bien(j.nena.pose.begins_with("espe7_abraza") and j.clara.pose.begins_with("clara7_abraza") and absf(j.nena.x - j.clara.x) < 14.0, "Espe y Clara se abrazan")
	await oye("c7Mama", 400)
	await oye("c7Nombres", 400)
	await _hasta(func() -> bool: return p.c7 == 1, 200)
	bien(p.c7 == 1 and not j.josefa.quieta and j.nena.pose == "" and p.perro, "siguen los cuatro, con el perro")
	palanca(Vector2(0.95, 0))
	await _hasta(func() -> bool: return _e()._para >= 0.0, 900)
	var t := _e()._parada
	await espera(30)
	bien(_e()._parada > t + 0.3, "la lluvia se queda quieta en el aire")
	await espera(60)
	t = _e()._parada
	await espera(20)
	bien(_e()._parada == t and t > 0.9 and not h.hablando(), "y al segundo cae, y nadie lo comenta")
	await _hasta(func() -> bool: return p.c7 == 2, 900)
	palanca(Vector2.ZERO)
	bien(p.c7 == 2 and absf(_e().otro.centro() - j.josefa.centro()) < 160.0 and absf(_e().suya.x - j.josefa.centro()) < 260.0, "el que acompaña no se queda atrás (%.0f, %.0f)" % [_e().otro.centro() - j.josefa.centro(), _e().suya.x - j.josefa.centro()])
	bien(_e()._nave > 0.2, "la nave se acercó")

## Tira a lo que tenga más cerca, y se corre cuando lo fijan.
func _pelea7(hasta: Callable, tope: int, dispara := true) -> void:
	var a := 0
	var lado := 1.0
	for i in tope:
		if hasta.call() or not j.josefa.viva():
			break
		if h.hablando():
			await lee()
			continue
		if j.josefa.quieta:
			await espera(2)
			continue
		var q := j.josefa
		if q.estado == "agarrada":
			var f := q.agarre.ficha
			if f.pide == "toques":
				dedo(1, h._accion_c(), i % 2 == 0)
			else:
				palanca(Vector2(-q._lado if i % 6 < 3 else (0 if f.pide == "tiron" else q._lado), 0))
			await espera(2)
			continue
		var m := _e().mec
		if m.vivo() and m.por_pegar() and absf(m.x - q.centro()) < 135.0 and dispara:
			dedo(1, h._accion_c(), false)
			if m.modo == "pisa":
				if m.t > 0.42 and q.alto <= 0.0:
					await toca(h._salto_c())
				else:
					await espera(1)
			else:
				var atras := -signf(m.x - q.centro())
				var pared := _e().limites().x if atras < 0.0 else _e().limites().y
				# sin lugar para correrse, cuerpo a tierra: la garra pasa por arriba
				palanca(Vector2(0, 1) if absf(q.centro() - pared) < 95.0 - absf(m.x - q.centro()) or q.tirada() else Vector2(atras, 0))
				await espera(3)
			continue
		var peligro := _e().drones.filter(func(d: Dron) -> bool: return d.vivo() and not d.es_el_otro and d.modo in ["fija", "baja"])
		if not peligro.is_empty() and dispara:
			dedo(1, h._accion_c(), false)
			lado = -1.0 if q.centro() > _e().limites().y - 60.0 else 1.0 if q.centro() < _e().limites().x + 60.0 else lado
			palanca(Vector2(lado, 0))
			await espera(3)
			continue
		var blanco: Enemigo = null
		for e in j.rivales():
			if e.vivo() and e.alerta(q.centro()) and (blanco == null or absf(e.x - q.centro()) < absf(blanco.x - q.centro())):
				blanco = e
		if not dispara or blanco == null or q.balas() <= 0:
			palanca(Vector2.ZERO)
			if dispara and q.balas() <= 0 and m.vivo():
				await ir(Encuentro.MOCHILA)
				if h.cartel == "MOCHILA":
					await toca(h._salto_c())
			await espera(4)
			continue
		var p := Vector2(m.x - signf(m.x - q.centro()) * 18.0, Datos.PISO - 77.0) if blanco == m else blanco.caja().get_center()
		if blanco == m and q != j.tomero and not m.abierto(): # la coraza se la abre Tomero: a Josefa le conviene esperar
			palanca(Vector2(signf(q.centro() - m.x) if absf(m.x - q.centro()) < 110.0 else 0.0, 0))
			await espera(4)
			continue
		var d := p - Vector2(q.centro(), Datos.PISO - 36.0)
		var g := atan2(-d.y, maxf(absf(d.x), 6.0))
		palanca(Vector2(maxf(0.22, cos(g)) * signf(d.x), -sin(g)))
		dedo(1, h._accion_c(), true)
		await espera(16)
		dedo(1, h._accion_c(), false)
		await espera(3)
		a += 1
	palanca(Vector2.ZERO)
	dedo(1, h._accion_c(), false)
	print("    %d tiros" % a)

func _drones(con: String) -> void:
	var p := j.partida
	await _parte(con, 2)
	bien(_e().otro.visible and _e().suya.visible, "están los cuatro")
	palanca(Vector2(0.95, 0))
	await _hasta(func() -> bool: return _e()._escena, 400)
	palanca(Vector2.ZERO)
	await espera(150)
	bien(_e().drones[0].alumbra_abajo() and p.vida == 6, "los drones pasan la luz, y no atacan")
	await espera(220)
	bien(_e().tirados.all(func(g: Gente) -> bool: return g.alto > 30.0 or not g.visible), "se llevan a los tirados")
	await _hasta(func() -> bool: return _e()._pasa == "drones", 400)
	bien("dron-ve" in sonaron, "y ahí los ven")
	var t0 := reloj
	await _pelea7(func() -> bool: return p.c7 == 3, 60 * 40)
	for e in j.rivales():
		if e.vivo():
			print("    queda %s %s en %.0f, yo en %.0f (%s)" % [e.name, e.modo, e.x, j.josefa.centro(), _e()._pasa])
	bien(p.c7 == 3, "caen las dos tandas en %.0f s, con %d corazones y %d vidas" % [(reloj - t0) / 60.0, p.vida, p.vidas])
	await _hasta(func() -> bool: return "trompeta" in sonaron, 200)
	bien("trompeta" in sonaron, "suena la trompeta")

func _jefe(con: String) -> void:
	var p := j.partida
	await _parte(con, 3)
	await ir(Encuentro.MOCHILA)
	palanca(Vector2(0.95, 0))
	await _hasta(func() -> bool: return _e()._pasa == "jefe", 600)
	palanca(Vector2.ZERO)
	await _hasta(func() -> bool: return _e().mec.modo == "planta", 200)
	bien("mec-pisa" in sonaron, "cae el mecatrónico")
	await _hasta(func() -> bool: return not j.josefa.quieta, 300)
	var m := _e().mec
	m.herir(2, Vector2(m.x, Datos.PISO - 70.0), 1, false, true)
	bien(m.vida == j.ajustes.mec_vida and m.coraza == j.ajustes.mec_coraza, "la pistola no le hace nada a la coraza")
	var t0 := reloj
	await _pelea7(func() -> bool: return not m.vivo(), 60 * 60)
	if j._cayo_t >= 0.0: # con Josefa a veces cuesta una vida: vuelve y la termina
		print("    perdió una vida a los %.0f s" % ((reloj - t0) / 60.0))
		await espera(110)
		await toca(Vector2(190, 120))
		await espera(90)
		palanca(Vector2(0.95, 0))
		await _hasta(func() -> bool: return _e()._pasa == "jefe", 600)
		palanca(Vector2.ZERO)
		await _hasta(func() -> bool: return m.modo == "planta", 200)
		await _hasta(func() -> bool: return not j.josefa.quieta, 300)
		await _pelea7(func() -> bool: return not m.vivo(), 60 * 60)
	bien(not m.vivo() and "mec-abre" in sonaron, "cae en %.0f s, con %d corazones y %d vidas" % [(reloj - t0) / 60.0, p.vida, p.vidas])
	if m.vivo():
		return
	await _hasta(func() -> bool: return j.clara.pose == "clara7_mira", 900)
	bien(j.clara.pose == "clara7_mira" and absf(j.clara.x - m.x) < 90.0, "Clara mira lo que había adentro")
	await _hasta(func() -> bool: return j.clara.pose == "clara7_tapa", 300)
	bien(j.clara.pose == "clara7_tapa" and not h.hablando(), "y se tapa la pulsera, sin decir nada")
	await _hasta(func() -> bool: return p.c7 == 5, 500)
	await oye("c7Fin", 200)

func _termina(con: String) -> void:
	await _parte(con, 5)
	bien(_e().mec.modo == "yace", "la máquina quedó tirada")
	await oye("c7Fin", 300)
	await _hasta(func() -> bool: return _e()._final > 2.0, 60 * 50)
	bien(_e()._hora == 47 and j.josefa.centro() > j.cam_x + j.ancho and absf(j.cam_x + j.ancho / 2.0 - Encuentro.RELOJ) < 3.0, "se van caminando, y queda el reloj: 2:47")
	await espera(260)
	bien(_e().otro.centro() > j.cam_x + j.ancho and j.nena.x > j.cam_x + j.ancho and j.clara.x > j.cam_x + j.ancho, "no queda nadie en la cuadra")
	bien(_e()._hora == 48 and "tictac" in sonaron, "pasa a 2:48")
	await _hasta(func() -> bool: return j.en_portada(), 1500)
	bien(j.en_portada() and j.tomero.partida == j.partida and j.ella.partida == j.partida, "vuelve a la portada, y cada uno con lo suyo")

## Sin tirar: el que acompaña se defiende, pero no la gana solo.
func _quieto() -> void:
	await _parte("tomero", 3)
	palanca(Vector2(0.95, 0))
	await _hasta(func() -> bool: return _e()._pasa == "jefe", 600)
	palanca(Vector2.ZERO)
	await _pelea7(func() -> bool: return false, 60 * 25, false)
	bien(not j.josefa.viva() or j._cayo_t >= 0.0, "sin hacer nada, el mecatrónico lo alcanza")
	await espera(110)
	await toca(Vector2(190, 120))
	await espera(90)
	bien(j.josefa.viva() and _e().va_por == 3 and _e()._pasa == "" and not _e().mec.visible and j.partida.vidas == 2, "vuelve antes de la plazoleta, con 2 vidas")

func _se_muere() -> void:
	for con: String in ["josefa", "tomero"]:
		await _parte(con, 2)
		palanca(Vector2(0.95, 0))
		await _hasta(func() -> bool: return _e()._pasa == "drones", 900)
		palanca(Vector2.ZERO)
		# un dron se prende del que acompaña, y se lo sacan de un tiro
		var d := _e().drones[1]
		d.llega(_e().otro.centro() + 40.0)
		d.es_el_otro = true
		d.objetivo = _e().otro
		_e().otro._pasa("quieto")
		_e().compa._apunta = 0.0
		_e().compa.agarrado(d)
		await espera(30)
		bien(_e().otro.estado == "agarrada" and d.modo == "tiene", "un dron se le prende a %s" % _e().otro.quien())
		d.herir(1, Vector2(d.x, 150), 1, false, true)
		await espera(20)
		bien(_e().otro.estado != "agarrada" and d.modo != "tiene", "y con un tiro lo larga")
		await _hasta(func() -> bool: return j.partida.vida < 6.0, 60 * 40)
		bien(j.partida.vida < 6.0, "si se queda quieto, le dan")
		await _parte(con, 2)
		palanca(Vector2(0.95, 0))
		await espera(200)
		palanca(Vector2.ZERO)
	j.abrir_portada()
	await espera(200)
	j._continua()
	await espera(120)
	bien(_e() != null and j.partida.c7 == 2 and j.josefa == j.tomero and _e().otro.visible, "CONTINUAR lo retoma en la bocacalle, con los cuatro")
