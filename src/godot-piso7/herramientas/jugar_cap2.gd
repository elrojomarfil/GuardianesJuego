extends "res://herramientas/jugar.gd"
## Juega el Cap. 2 con toques simulados:  godot --headless --path . --fixed-fps 60 -s herramientas/jugar_cap2.gd -- N | NM (con el mapa, y elige la Ciudad) | S | caer | morir | volarN | volarS

var ultimo := ""

func _capitulo() -> int:
	return 2

func _corre() -> void:
	await espera(20)
	j.con(j.tomero)
	j.tomero.lastimada.connect(func() -> void: hizo["heridas"] += 1)
	j.termino.connect(func(n: int) -> void: ultimo = "cap%d" % n)
	j._anota({"mapaVecinos": OS.get_cmdline_user_args()[0] in ["S", "NM"], "destino": "N"}) # si en el 1 se llevó el mapa de los vecinos
	j.empezar_en_el_valle(2)
	for i in 400:
		if h.capitulo_t > 2.0:
			break
		await espera(1)
	bien(h.capitulo_t >= 0.0, "sale el título")
	await espera(260)
	var como := OS.get_cmdline_user_args()[0]
	match como:
		"N", "NM", "S":
			await _la_nafta()
			await _la_cabina(como)
			await _el_viaje(como.left(1))
		"volarN", "volarS", "caer":
			await lee()
			j.volar(como.right(1) if como != "caer" else "N")
			await espera(60)
			await _el_viaje("N" if como == "caer" else como.right(1), como == "caer")
		"morir": await _morir()
	print("  dijo: ", " | ".join(salio))
	print("  sonaron: ", ", ".join(sonaron.keys()))
	_fin()

func _limpia() -> void:
	var l := []
	for e: Enemigo in j.planta.enemigos:
		if e.vivo() and e.visible and e.modo != "nada":
			l.append(String(e.name))
	if not l.is_empty():
		await _pelea_con(l, false)
	await lee()

func _la_nafta() -> void:
	var p := j.partida
	print("— la pista —")
	await lee()
	print("   empieza en x %.0f con %d cartuchos" % [j.josefa.centro(), p.cartuchos])
	await _hasta(2724)
	await usa(2724, "AVIONETA", "avionetaSeca")
	await _limpia()
	await _hasta(3557)
	await usa(3557, "ENTRAR")
	await _que_abra()
	bien(j.pieza.cual == "galpon", "entra al galpón")
	await cosa("cartuchos", "Tomar")
	await lee()
	await cosa("bidon", "Tomar", "bidon")
	bien(p.bidon, "se carga un bidón")
	await cosa("bidon", "Tomar", "bidonUno")
	await cosa("salir")
	await espera(110)
	await lee()
	await _hasta(2724)
	await usa(2724, "CARGAR NAFTA")
	await _espera_dicho("cargaMitad")
	bien(p.cargados == 1 and not p.bidon, "carga el primer bidón")
	bien(p.visto.get("nodriza", false), "vio la nave nodriza")
	await _hasta(3557)
	await usa(3557, "ENTRAR")
	await _que_abra()
	await cosa("bidon", "Tomar", "bidon2")
	await cosa("salir")
	await espera(110)
	await lee()
	bien(j.planta.enemigos.any(func(e: Enemigo) -> bool: return e.visible and String(e.name).begins_with("r")), "llegan más")
	await _limpia()
	await _hasta(2724)
	await usa(2724, "CARGAR NAFTA")
	await _espera_dicho("cargaHecha")
	bien(p.cargados == 2, "carga el segundo bidón")

## Camina hasta ahí y pelea con el que se cruce.
func _hasta(x: float) -> void:
	for i in 60:
		if absf(j.josefa.centro() - x) < 6.0:
			return
		if not j.josefa.viva():
			await espera(100)
			await toca(Vector2(190, 120))
			await espera(80)
			hizo["muertes"] = hizo.get("muertes", 0) + 1
			continue
		await lee()
		var cerca := []
		for e: Enemigo in j.planta.enemigos:
			if e.vivo() and e.visible and e.modo not in ["nada", "vaga", "quieto"] and absf(e.x - j.josefa.centro()) < 190.0:
				cerca.append(String(e.name))
		if not cerca.is_empty():
			await _pelea_con(cerca, false)
			continue
		await ir(move_toward(j.josefa.centro(), x, 90.0))

func _que_abra() -> void:
	for i in 300:
		if j.pieza.abierta():
			break
		await espera(1)
	await espera(50)
	await lee()

func _espera_dicho(clave: String) -> void:
	for i in 400:
		if h.hablando():
			break
		await espera(1)
	await oye(clave)

func _la_cabina(a: String) -> void:
	print("— la cabina —")
	if not j.partida.mapa:
		await usa(2724, "SUBIR", "sinMapa")
		j.partida.mapa = true
	await usa(2724, "SUBIR", "despegue")
	await _que_abra()
	bien(j.pieza.cual == "cabina", "sube a la cabina")
	await cosa("ckArranque", "Arrancar", "ckSinLlave")
	await cosa("ckLlave", "Prender", "ckMaster")
	await cosa("ckArranque", "Arrancar")
	await espera(200)
	await lee()
	bien(not j.pieza.cabina.motor, "sin cebar no arranca")
	await cosa("ckCebador", "Bombear")
	await espera(60)
	await lee()
	await cosa("ckAcel", "Un poquito", "ckAcel")
	await cosa("ckArranque", "Arrancar")
	await _espera_dicho("ckArrancaBien")
	await espera(40)
	var pi: Aerodromo = (j.planta as Valle).pista
	bien(not j.pieza.abierta() and pi.fase == "calienta", "se la ve de afuera, con el motor en marcha (%s)" % pi.fase)
	for i in 1500:
		if j.pieza.abierta():
			break
		await espera(1)
	bien(pi.fase == "pista", "carretea y dobla hacia la cordillera")
	await espera(50)
	await lee()
	for i in 2000:
		if not j.pieza.cabina.alineando:
			break
		var c: float = j.pieza.cabina.corrida
		if absf(c) > 2.0 and h._dedo_palanca < 0 and i % 6 == 0:
			await toca(Vector2(j.ancho - 60.0 if c > 0.0 else 60.0, 150))
		await espera(1)
	palanca(Vector2.ZERO)
	await _espera_dicho("ckAlineado")
	await espera(40)
	if a == "N":
		bien(not dijo("elegirRumbo"), "sin el mapa de los vecinos no pregunta nada")
	else:
		await _espera_dicho("elegirRumbo")
		bien(not h.rumbo.is_empty(), "pregunta ¿ADÓNDE VAS?")
		await toca(Vector2(j.ancho / 2.0 + (-90.0 if a == "S" else 90.0), 80))
	await _espera_dicho("rumboSur" if a == "S" else "rumboNorte")
	bien(pi.fase == "despegue", "despega")
	for i in 700:
		if j.volando():
			break
		await espera(1)
	await espera(40)

## Vuela como cualquiera: mantiene la altura, abre las aletas si calienta y frena para aterrizar.
func _el_viaje(a: String, cae := false) -> void:
	var u := j.vuelo
	bien(u != null and u.visible and u.destino == a, "empieza el viaje al %s" % a)
	print("— el viaje —")
	var t0 := reloj
	var mas := 0.0
	var dijo := {}
	var caidas := 0
	var antes := 0.0
	var sin_mandos := 0
	while ultimo == "" and reloj - t0 < 60 * 300:
		mas = maxf(mas, u.temp)
		sin_mandos += int(h.tactil and u.visible and j._negro < 0.1 and not h.con_controles())
		if not u._linea.is_empty():
			dijo[u._linea[0]] = true
		if u.fuego > 0.0:
			if antes == 0.0:
				caidas += 1
				print("   . se cae en %.0f de %.0f (%.0f°)" % [u.dist, u.largo, u.temp])
			antes = u.fuego
			_suelta()
			await espera(4)
			continue
		if antes > 0.0:
			antes = 0.0
			bien(absf(fmod(u.dist, u.largo / 3.0)) < 200.0, "vuelve a intentar desde %.0f" % u.dist)
		if reloj % 600 < 5:
			print("   . %.0f s: %.0f de %.0f, y %.0f, v %.0f, %.0f°%s" % [(reloj - t0) / 60.0, u.dist, u.largo, u.y, u.v, u.temp, " pista" if u.pista != Vector2.INF else ""])
		var p := Vector2.ZERO
		var aletas := false
		var ruedas := u.dist + u.x + Vuelo.RUEDAS
		if cae and caidas == 0 and u.dist > u.largo * 0.4: # a propósito: bajo y a fondo
			p = Vector2(1, 1 if u.y < 150.0 else -1 if u.y > 165.0 else 0)
		elif u.pista != Vector2.INF:
			p.x = -1.0
			var falta := u.pista.x + 60.0 - ruedas
			var debe := 95.0 if falta > 200.0 else 110.0 if falta > 0.0 else 185.0
			p.y = 1.0 if u.y < debe - 6.0 and u.vy < 50.0 else -1.0 if u.y > debe + 4.0 or u.vy > 60.0 else 0.0
			aletas = u.temp > 75.0
		else:
			p.x = 1.0 if u.temp < 70.0 else 0.0
			p.y = 1.0 if u.y < 70.0 else -1.0 if u.y > 100.0 else 0.0
			aletas = u.temp > 82.0 or aletas and u.temp > 60.0
		palanca(p.normalized() if p != Vector2.ZERO else Vector2(0.01, 0))
		if aletas != (h._dedo_accion >= 0):
			dedo(1, h._accion_c(), aletas)
		await espera(3)
	_suelta()
	print("   %.0f s, máximo %.0f°, %d caídas; dijo: %s" % [(reloj - t0) / 60.0, mas, caidas, " | ".join(dijo.keys())])
	bien(ultimo == "cap2", "aterriza y termina el capítulo")
	bien(sin_mandos == 0, "los controles se ven durante todo el viaje (faltaron %d veces)" % sin_mandos)
	if a == "S": # al sur sigue Tunuyán
		for i in 900:
			if j.planta is Pueblo and h.capitulo_t >= 0.0:
				break
			await espera(1)
		await espera(400)
		await lee()
		bien(j.planta is Pueblo and not j.volando() and h.vuelo.is_empty() and h.rumbo.is_empty() and not h.limpio and h.con_controles(), "empieza Tunuyán, con los controles a la vista")
		bien(j.historia().get("tunuyan_visto", false), "y queda descubierto en el menú")
		return
	for i in 900: # sigue el Cap. 3: no tiene que quedar nada del viaje
		if j.pieza.cual == "josefa" and h.capitulo_t < 0.0:
			break
		await espera(1)
	await espera(120)
	await lee()
	bien(j.pieza.cual == "josefa" and not j.volando() and h.vuelo.is_empty() and h.rumbo.is_empty() and not h.limpio, "empieza el Cap. 3 sin restos del vuelo")
	j.pieza.cual = ""
	await espera(30)
	bien(h.con_controles(), "y con los controles a la vista")

func _suelta() -> void:
	palanca(Vector2.ZERO)
	if h._dedo_accion >= 0:
		dedo(1, h._accion_c(), false)

func _morir() -> void:
	await lee()
	var p := j.partida
	p.cargados = 1
	j.josefa.px = 3000.0
	j.josefa.herir(99, 3200.0)
	await espera(120)
	await toca(Vector2(190, 120))
	await espera(80)
	await lee()
	bien(j.josefa.viva() and p.cargados == 1, "vuelve con lo cargado (x %.0f, %d vidas)" % [j.josefa.px, p.vidas])
	for i in p.vidas:
		j.josefa.inmune = 0.0
		j.josefa.herir(99, 3200.0)
		await espera(120)
		await toca(Vector2(190, 120))
		await espera(90)
	await lee()
	bien(p.vidas == 3 and j.josefa.viva() and p.cargados == 0, "sin vidas, empieza el capítulo de nuevo (x %.0f, %d vidas, %d cargados)" % [j.josefa.px, p.vidas, p.cargados])
