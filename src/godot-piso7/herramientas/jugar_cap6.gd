extends "res://herramientas/jugar_cap5.gd"
## Juega el Cap. 6 con toques simulados, por partes:
##   godot --headless --path . --fixed-fps 60 -s herramientas/jugar_cap6.gd -- centro6 | iglesia6 | horda6 | quieta6 | campana6 | salida6 | morir6
const LLEGA := {"vida": 6.0, "vidas": 3, "armada": true, "pistola": true, "linterna": true, "bateria": 200.0, "balas": 12, "mochila": true, "botiquines": 1, "espe": true}

func _capitulo() -> int:
	return 6

func _corre() -> void:
	await espera(20)
	match OS.get_cmdline_user_args()[0]:
		"centro6": await _centro()
		"iglesia6": await _iglesia()
		"horda6": await _horda()
		"quieta6": await _quieta()
		"campana6": await _campana()
		"salida6": await _salida()
		"morir6": await _se_muere()
	print("  corazones %d, vidas %d, balas %d, Espe %d" % [j.partida.vida, j.partida.vidas, j.partida.balas, j.nena.vida])
	_fin()

func _suena(tema: String, donde: String, cuanto := 1.0) -> void:
	bien(j.sonido._tema == tema and is_equal_approx(j.sonido._baja, cuanto), "%s suena %s (%s, a %.1f)" % [donde, tema, j.sonido._tema, j.sonido._baja])

func _parte(piso: int, momento: int, mas := {}) -> void:
	j.partida.de_cero()
	j.partida.de_dic(LLEGA.merged(mas, true).merged({"c6": momento}, true))
	j._al_cap6(piso)
	await espera(50)

func _centro() -> void:
	var p := j.partida
	j.empezar_capitulo(6)
	await _hasta(func() -> bool: return h.capitulo_t >= 0.0, 400)
	bien(h.capitulo_t >= 0.0, "sale el título del capítulo")
	await espera(100)
	await toca(Vector2(190, 120))
	await oye("c6Sale")
	bien(j.nena.visible and p.pistola, "Josefa sale con Espe y la pistola")
	var bot := p.botiquines
	palanca(Vector2(0.95, 0))
	await _hasta(func() -> bool: return h.hablando(), 400)
	palanca(Vector2.ZERO)
	await oye("c6Vecinos")
	bien(p.c6 == 1 and p.botiquines == bot + 1, "los vecinos le dan un botiquín y pilas")
	await espera(40)
	await usa(Centro.VECINOS, "HABLAR", "c6VecinosOtra")
	palanca(Vector2(0.95, 0))
	await _hasta(func() -> bool: return p.c6 == 2, 1500)
	palanca(Vector2.ZERO)
	bien(p.c6 == 2, "el grupo del Súper le dice de la basílica")
	await lee()
	await espera(20)
	palanca(Vector2(0.95, 0))
	await _hasta(func() -> bool: return p.visto.get("c6Acequia", false), 1500)
	palanca(Vector2.ZERO)
	await lee()
	await espera(130)
	bien(j.josefa.estado != "hace" and j.nena.pose == "", "Espe no quiere que la pise, y siguen")
	await _pelea_con(_nombres("calle"), false)
	bien(not (j.planta as Cap5)._quedan("calle"), "la calle queda libre")
	await usa(Centro.IGLESIA, "ENTRAR")
	await espera(130)
	bien(j.planta is Basilica and p.c6 == 10, "entran a la basílica")

func _iglesia() -> void:
	var p := j.partida
	await _parte(Cap6.BASILICA, 10)
	var b := j.planta as Basilica
	palanca(Vector2(0.95, 0))
	await _hasta(func() -> bool: return h.hablando(), 200)
	palanca(Vector2.ZERO)
	await oye("c6Adentro")
	await usa(Basilica.MAUSOLEO, "MAUSOLEO", "c6Mausoleo")
	for i in 3:
		await usa(Basilica.PREGUNTA[i][0], "PREGUNTAR", "c6Pide%d" % i)
	await oye("c6Capaz")
	await _hasta(func() -> bool: return p.c6 == 11, 300)
	await espera(90)
	bien(p.c6 == 11 and j.zona == "piso", "pasan las horas")
	await usa(Basilica.BIBLIA, "BIBLIA")
	bien(h.foto and String(h._libro.get("text", "")).contains("los sepulcros se abrieron"), "se ve la Biblia abierta con la cita")
	await espera(60)
	await toca(h._salto_c())
	bien(not h.foto, "la Biblia se cierra tocando")
	await oye("c6Biblia")
	await _hasta(func() -> bool: return "trompeta" in sonaron, 300)
	await usa(510, "HABLAR", "c6Tercera")
	bien("trompeta" in sonaron, "suena la tercera")
	await usa(Basilica.CONFESIONARIO, "CONFESIONARIO", "c6Confesionario")
	await usa(Basilica.A_LA_SACRISTIA, "SACRISTÍA")
	await espera(110)
	bien(j.zona == "sacristia" and j.nena.visible, "entran a la sacristía")
	await usa(Basilica.CUADRO, "CUADRO", "c6Cuadro")
	var antes := p.balas
	await usa(Basilica.CAJONERA, "CAJONERA", "c6Cajonera")
	bien(p.balas > antes, "hay balas en la cajonera")
	await usa(Basilica.CAJONERA, "CAJONERA", "c6Vacio")
	await usa(Basilica.A_LA_CALLE, "CALLE")
	await usa(Basilica.A_LA_NAVE, "SALIR")
	await espera(110)
	await _hasta(func() -> bool: return h.hablando(), 60 * 70)
	await oye("c6Golpes")
	await espera(10)
	bien(p.c6 == 12 and b._noche == 1.0, "de noche golpean las puertas")
	_suena("basilica", "cuando golpean")

## Reparte los bancos: dos en la puerta, uno en el vitral y dos al costado.
func _reparte() -> void:
	var b := j.planta as Basilica
	for i in [2, 2, 1, 0, 0]:
		var antes := b._bancos()
		await usa(Basilica.ENTRADAS[i][0], "TAPIAR · %d" % antes)
		await _hasta(func() -> bool: return j.josefa.estado != "hace", 200)
		bien(b._bancos() == antes - 1, "arrima un banco (%s)" % Basilica.ENTRADAS[i][1])

func _horda() -> void:
	var p := j.partida
	await _parte(Cap6.BASILICA, 12, {"balas": 26})
	var b := j.planta as Basilica
	await espera(10)
	await _reparte()
	await _hasta(func() -> bool: return b.va_por == 13, 400)
	bien(b.va_por == 13 and b.gente.any(func(g: Gente) -> bool: return g.yendo() or g.x > 1400.0), "empieza la horda, con la gente contra el altar")
	var t0 := reloj
	var sostuvo := 0
	while b.va_por == 13 and reloj - t0 < 60 * 200:
		var vivos := b.enemigos.filter(func(e: Enemigo) -> bool: return e.vivo() and e.visible and e.zona == "piso" and (e as Poseido).modo != "nada")
		if not vivos.is_empty():
			await _pelea_con([String(vivos[0].name)], false)
			continue
		var peor := -1
		for i in 3:
			if b._aguanta[i] > 0.0 and b._aguanta[i] < b._tope[i] - 0.25 and (peor < 0 or b._aguanta[i] < b._aguanta[peor]):
				peor = i
		if peor < 0:
			await espera(5)
			continue
		palanca(Vector2(signf(Basilica.ENTRADAS[peor][0] - j.josefa.centro()) * 0.95, 0))
		await espera(2)
		if absf(Basilica.ENTRADAS[peor][0] - j.josefa.centro()) < 8.0:
			palanca(Vector2.ZERO)
			await espera(3)
			if h.cartel == "SOSTENER":
				sostuvo += 1
				await toca(h._salto_c())
			await espera(66)
	palanca(Vector2.ZERO)
	_suena("basilica", "con las entradas rotas")
	bien(b.va_por == 14, "aguanta %.0f s (sostuvo %d veces, %d vidas, Espe con %d)" % [(reloj - t0) / 60.0, sostuvo, p.vidas, j.nena.vida])
	bien(sostuvo > 0, "se puede poner el cuerpo contra la puerta")
	await _a_la_sacristia()

func _a_la_sacristia() -> void:
	var p := j.partida
	for i in 14: # si la agarran en el camino, se defiende
		print("    x %.0f, %d corazones, Espe %.0f con %d, %s" % [j.josefa.centro(), p.vida, j.nena.x, j.nena.vida, j.josefa.estado])
		if j.zona == "sacristia":
			break
		var cerca := j.planta.enemigos.filter(func(e: Enemigo) -> bool: return e.vivo() and e.visible and e.zona == "piso" and absf(e.x - j.josefa.centro()) < 90.0)
		if not cerca.is_empty():
			await _pelea_con([String(cerca[0].name)], false)
		await ir(Basilica.A_LA_SACRISTIA)
		if h.cartel == "SACRISTÍA":
			await toca(h._salto_c())
			await espera(110)
	if j.partida.vidas < 3:
		print("  cayó en el camino: %d corazones, Espe %d" % [p.vida, j.nena.vida])
	bien(j.zona == "sacristia" and p.c6 == 15, "se meten en la sacristía (%s, momento %d)" % [j.zona, p.c6])
	await oye("c6Campana", 400)

## Sin hacer nada: las entradas ceden solas y la alcanzan. Al volver, reparte los bancos de nuevo.
func _quieta() -> void:
	var p := j.partida
	await _parte(Cap6.BASILICA, 12)
	var b := j.planta as Basilica
	var ok: bool = await _hasta(func() -> bool: return b.va_por == 13, 60 * 60)
	bien(ok, "si no arrima los bancos, empiezan igual")
	ok = await _hasta(func() -> bool: return not j.josefa.viva() or j.nena.vida <= 0 or j._cayo_t >= 0.0, 60 * 120)
	bien(ok, "sin defenderse la alcanzan, a los %.0f s" % b._t)
	await espera(120)
	await toca(Vector2(190, 120))
	await espera(90)
	bien(p.c6 == 12 and b._bancos() == j.ajustes.bancos and b._aguanta == [1.0, 1.0, 1.0] and p.vidas == 2, "vuelve a repartir los bancos, con %d vidas" % p.vidas)
	bien(b.enemigos.filter(func(e: Enemigo) -> bool: return e.visible and e.zona == "piso").is_empty(), "y la iglesia está limpia")

func _campana() -> void:
	var p := j.partida
	await _parte(Cap6.BASILICA, 15, {"balas": 20})
	bien(j.zona == "sacristia", "sigue en la sacristía")
	_suena("basilica", "en la sacristía")
	await usa(Basilica.AL_PATIO, "PATIO", "c6Campana")
	await espera(20)
	await usa(Basilica.A_LA_CALLE, "CALLE", "c6Calle")
	await usa(Basilica.AL_PATIO, "PATIO")
	await espera(110)
	bien(j.zona == "patio" and j.nena.queda == "sacristia", "sale sola al patio")
	_suena("horda", "en el patio, antes de tocar", 1.0)
	var b := j.planta as Basilica
	for i in 60:
		if p.c6 == 16:
			break
		var cerca := b.enemigos.filter(func(e: Enemigo) -> bool: return e.vivo() and e.visible and e.zona == "patio" and absf(e.x - j.josefa.centro()) < 80.0)
		if not cerca.is_empty():
			await _pelea_con([String(cerca[0].name)], false)
		await ir(Basilica.SOGA)
		if h.cartel == "TOCAR":
			await toca(h._salto_c())
			await espera(62)
	bien(p.c6 == 16 and sonaron["campana"][0] >= j.ajustes.campanadas, "toca la campana (%d tirones, %d corazones)" % [b._camp, p.vida])
	_suena("horda", "con la campana", j.ajustes.horda_de_fondo)
	await espera(60)
	await _vuelve_y_sale()

func _vuelve_y_sale() -> void:
	for i in 8:
		if j.zona == "sacristia":
			break
		var cerca := j.planta.enemigos.filter(func(e: Enemigo) -> bool: return e.vivo() and e.visible and e.zona == "patio" and absf(e.x - j.josefa.centro()) < 40.0 and (e as Poseido).modo.begins_with("tiene"))
		if not cerca.is_empty():
			await _pelea_con([String(cerca[0].name)], false)
		await ir(Basilica.DEL_PATIO)
		if h.cartel == "ENTRAR":
			await toca(h._salto_c())
			await espera(110)
	bien(j.zona == "sacristia", "vuelve a la sacristía")
	_suena("horda", "al volver a la sacristía", j.ajustes.horda_de_fondo)
	await usa(Basilica.A_LA_CALLE, "CALLE")
	await espera(130)
	bien(j.planta is Centro and j.partida.c6 == 20 and j.nena.visible, "salen a la calle, las dos")

func _salida() -> void:
	await _parte(Cap6.CENTRO, 20)
	var c := j.planta as Centro
	palanca(Vector2(0.95, 0))
	var ok: bool = await _hasta(func() -> bool: return c._final >= 0.0, 1800)
	palanca(Vector2.ZERO)
	bien(ok, "corren con los demás hasta el contenedor")
	bien(j.josefa.viva(), "los de la calle van para la campana (%d corazones)" % j.partida.vida)
	await oye("c6Afuera")
	await espera(260)
	bien(j.josefa.clave().begins_with("josefa6_manocamina"), "se van de la mano (%s)" % j.josefa.clave())
	await _hasta(func() -> bool: return j.planta is Encuentro, 1500)
	bien(j.planta is Encuentro, "y sigue el Cap. 7")

func _se_muere() -> void:
	var p := j.partida
	for q: Array in [[Cap6.CENTRO, 2], [Cap6.BASILICA, 15]]:
		await _parte(q[0], q[1], {"hecho": {"c6Campana": true}})
		if q[0] == Cap6.BASILICA:
			await usa(Basilica.AL_PATIO, "PATIO")
			await espera(110)
			for i in 3:
				await usa(Basilica.SOGA, "TOCAR")
				await espera(66)
		else:
			palanca(Vector2(0.95, 0))
			await _hasta(func() -> bool: return j.josefa.centro() > 2690.0 or not j.josefa.viva(), 60 * 60) # se queda parada entre los de la calle: corriendo los pasa
			palanca(Vector2.ZERO)
		var ok: bool = await _hasta(func() -> bool: return not j.josefa.viva() or j._cayo_t >= 0.0, 60 * 100)
		palanca(Vector2.ZERO)
		bien(ok, "cae en %d · %d (x %.0f, %s)" % [q[0], q[1], j.josefa.centro(), j.josefa.estado])
		await espera(110)
		await toca(Vector2(190, 120))
		await espera(80)
		await lee()
		if q[0] == Cap6.BASILICA:
			_suena("basilica", "otra vez en la sacristía", 1.0)
		bien(j.josefa.viva() and p.vida >= 3.0 and p.c6 == q[1] and p.vidas == 2 and j.planta.numero == q[0] and p.balas >= j.ajustes.cap6_minimas, "vuelve cerca, con %d vidas y %d balas" % [p.vidas, p.balas])
	j.abrir_portada()
	await espera(200)
	j._continua()
	await espera(120)
	bien(j.planta is Basilica and p.c6 == 15 and j.nena.visible, "CONTINUAR lo retoma en la sacristía, con Espe")
