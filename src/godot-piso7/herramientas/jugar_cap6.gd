extends "res://herramientas/jugar_cap5.gd"
## Juega el Cap. 6 con toques simulados, por partes:
##   godot --headless --path . --fixed-fps 60 -s herramientas/jugar_cap6.gd -- centro6 | iglesia6 | horda6 | quieta6 | campana6 | salida6 | morir6
const LLEGA := {"vida": 6.0, "vidas": 3, "armada": true, "pistola": true, "linterna": true, "bateria": 200.0, "balas": 12, "mochila": true, "botiquines": 1, "espe": true}
const SIN_PISTOLA := {"pistola": false, "revolver": true, "con_revolver": true, "balas": 0, "balas38": 10}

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
	bien(j.sonido._tema == tema and absf(j.sonido._baja - cuanto) < 0.06, "%s suena %s (%s, a %.1f)" % [donde, tema, j.sonido._tema, j.sonido._baja])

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
	var antes := j._ojo.y
	var salto := 0.0
	var nena := j.nena
	var cuadro := -1
	var desliza := 0.0 # lo que Espe avanzó sin cambiar de dibujo
	var peor := 0.0
	var adelante := 0
	palanca(Vector2(0.6, 0)) # caminando, que es como más se le ven los pies
	for i in 3600:
		var nx := nena.x
		await espera(1)
		salto = maxf(salto, absf(j._ojo.y - antes))
		antes = j._ojo.y
		var a: Array = Datos.cuadros.anims[nena.prefijo + nena.modo]
		var k := int(nena.t * a[1]) % int(a[0]) # sin el modo: pasar de caminar a correr en cada cuadro también le deja los pies quietos
		desliza = desliza + absf(nena.x - nx) if k == cuadro else 0.0
		cuadro = k
		peor = maxf(peor, desliza)
		if i > 120 and nena.x > j.josefa.centro():
			adelante += 1
		if j.josefa.centro() > Centro.IGLESIA - 30.0:
			break
	palanca(Vector2.ZERO)
	await ir(Centro.IGLESIA)
	await espera(60)
	var c := j.planta as Centro
	bien(c._adentro > Centro.PUERTA_Z - 12.0 and is_equal_approx(c._sube_ya, Centro.ESCALINATA_ALTO), "suben la escalinata hasta la puerta (%.0f, %.0f)" % [c._adentro, c._sube_ya])
	bien(salto < 0.5, "el horizonte baja de a poco, sin saltos (%.2f por cuadro)" % salto)
	bien(peor < 12.0 and adelante == 0, "Espe va atrás de Josefa y mueve los pies (%.1f px sin cambiar de dibujo, %d cuadros adelante)" % [peor, adelante])
	j.nena.x = Centro.IGLESIA - 420.0 # aunque se haya quedado escondida en la esquina, lejos de la puerta
	await espera(2)
	await usa(Centro.IGLESIA, "ENTRAR")
	await espera(130)
	bien(j.planta is Basilica and p.c6 == 10, "entran a la basílica")
	bien(j.nena.visible and j.nena.metido == 0.0 and j.nena.baja == 0.0 and absf(j.nena.x - j.josefa.centro()) < 90.0, "y Espe se ve al lado de ella (al fondo %.0f, hundida %.0f)" % [j.nena.metido, j.nena.baja])

func _iglesia() -> void:
	var p := j.partida
	await _parte(Cap6.BASILICA, 10)
	var b := j.planta as Basilica
	palanca(Vector2(0.95, 0))
	await _hasta(func() -> bool: return h.hablando(), 200)
	palanca(Vector2.ZERO)
	await oye("c6Adentro")
	await espera(10)
	bien(h.opciones.size() == 2, "el fraile les ofrece descansar")
	h._elige(1)
	await espera(20)
	bien(h.cartel != "PREGUNTAR" and p.c6 == 10, "si no quieren todavía, siguen en la iglesia")
	await usa(40, "SALIR", "c6NoSalir")
	await usa(b.fraile.x, "HABLAR", "c6FraileOtra")
	await espera(10)
	p.vida = 2.0
	h._elige(0)
	await _hasta(func() -> bool: return b._duerme, 400)
	await espera(30)
	bien(j.zona == "sacristia" and not j.josefa.visible and not j.nena.visible and b._frazadas.quien == "c6duermen", "duermen en la sacristía, tapadas")
	await _hasta(func() -> bool: return p.c6 == 11, 500)
	await espera(10)
	bien(j.zona == "sacristia" and p.vida == j.ajustes.vida and j.josefa.visible and j.nena.visible, "se levantan en la sacristía, con toda la vida")
	bien(int(j._guardada(Juego.CAMAS[6][0]).get("capitulo", 0)) == 6, "y queda guardado aparte: %s" % j._guardada(Juego.CAMAS[6][0]).get("cuando", ""))
	await oye("c6Durmio", 200)
	await usa(Basilica.CUADRO, "CUADRO")
	bien(h.foto, "se ve el cuadro de cerca")
	await espera(60)
	await toca(h._salto_c())
	await oye("c6Cuadro")
	var antes := p.balas
	await usa(Basilica.CAJONERA, "CAJONERA", "c6Cajonera")
	bien(p.balas > antes, "hay balas en la cajonera")
	await usa(Basilica.CAJONERA, "CAJONERA", "c6Vacio")
	await usa(Basilica.A_LA_CALLE, "CALLE")
	await usa(Basilica.A_LA_NAVE, "SALIR")
	await espera(110)
	bien(j.zona == "piso", "salen a la iglesia")
	var hora := b._noche
	await espera(240)
	bien(hora < 0.2 and b._noche > hora + 0.05, "empieza a anochecer al salir de la sacristía (de %.2f a %.2f)" % [hora, b._noche])
	await usa(Basilica.MAUSOLEO, "MAUSOLEO", "c6Mausoleo")
	await usa(Basilica.BIBLIA, "BIBLIA")
	bien(h.foto and String(h._libro.get("text", "")).contains("los sepulcros se abrieron"), "se ve la Biblia abierta con la cita")
	await espera(60)
	await toca(h._salto_c())
	bien(not h.foto, "la Biblia se cierra tocando")
	await oye("c6Biblia")
	for i in 2:
		await usa(Basilica.PREGUNTA[i][0], "PREGUNTAR", "c6Pide%d" % i)
	await _hasta(func() -> bool: return "trompeta" in sonaron, 300)
	bien("trompeta" in sonaron, "suena la tercera")
	await ir(510)
	if not h.hablando() and h.cartel == "HABLAR": # si está cerca, la señora habla sola
		await toca(h._salto_c())
	await oye("c6Tercera", 500)
	await usa(Basilica.CONFESIONARIO, "CONFESIONARIO", "c6Confesionario")
	await usa(Basilica.PREGUNTA[2][0], "PREGUNTAR", "c6Pide2")
	await oye("c6Capaz")
	await _hasta(func() -> bool: return h.hablando(), 900)
	bien(absf(b.fraile.x - j.josefa.centro()) < 60.0, "el fraile se acerca")
	await oye("c6Ayuda")
	await espera(10)
	bien(p.c6 == 12 and not b._cerro, "van a cerrar la puerta principal, de noche (%.1f)" % b._noche)
	_suena("basilica", "cuando golpean")
	await _traba()
	j.abrir_portada()
	await espera(200)
	bien(j.menu.items().any(func(q: Array) -> bool: return q[0] == "VOLVER A LA BASÍLICA"), "la portada ofrece volver a la basílica")
	j._eligio("cama", 6)
	await espera(260)
	bien(j.planta is Basilica and p.c6 == 11 and j.zona == "sacristia" and j.nena.visible and (j.planta as Basilica)._preguntados() == 0, "y vuelve a las frazadas, antes de preguntar")

## Cierran la puerta entre los dos y la traban con los bancos.
func _traba() -> void:
	var b := j.planta as Basilica
	await usa(Basilica.PUERTA, "CERRAR")
	await _hasta(func() -> bool: return j.josefa.estado != "hace", 200)
	bien(b._cerro and b.fraile.x < 140.0, "cierran la puerta con el fraile")
	for i in j.ajustes.bancos:
		var antes := b._bancos()
		await usa(b.al_lado(), "TRABAR · %d" % antes)
		await _hasta(func() -> bool: return j.josefa.estado != "hace", 200)
		bien(b._bancos() == antes - 1, "arrima un banco")

func _horda() -> void:
	var p := j.partida
	await _parte(Cap6.BASILICA, 12, {"balas": 26, "revolver": true, "balas38": 6})
	var b := j.planta as Basilica
	await espera(10)
	await _traba()
	bien(absf(j.nena.x - Basilica.ALTAR) < 3.0 and j.nena.visible, "Espe no la sigue: se quedó atrás, con los demás (x %.0f)" % j.nena.x)
	await _hasta(func() -> bool: return b.va_por == 13, 400)
	bien(b.va_por == 13 and b.gente.any(func(g: Gente) -> bool: return g.yendo() or g.x > 1400.0), "empieza la horda, con la gente contra el altar")
	var t0 := reloj
	var sostuvo := 0
	var trabada := ""
	var vencida := ""
	while b.va_por == 13 and reloj - t0 < 60 * 200:
		if b._aguanta > 0.0:
			trabada = j.sonido._tema
		else:
			vencida = j.sonido._tema
		var vivos := b.enemigos.filter(func(e: Enemigo) -> bool: return e.vivo() and e.visible and not e.de_relleno and e.zona == "piso" and (e as Poseido).modo != "nada")
		if not vivos.is_empty():
			await _pelea_con([String(vivos[0].name)], false)
			continue
		if b._aguanta <= 0.0 or b._aguanta >= b._tope - 0.25:
			await espera(5)
			continue
		palanca(Vector2(signf(b.al_lado() - j.josefa.centro()) * 0.95, 0))
		await espera(2)
		if absf(b.al_lado() - j.josefa.centro()) < 8.0:
			palanca(Vector2.ZERO)
			await espera(3)
			if h.cartel == "SOSTENER":
				sostuvo += 1
				await toca(h._salto_c())
			await espera(66)
	palanca(Vector2.ZERO)
	bien(trabada == "basilica" and vencida == "lacrimosa", "con la puerta trabada suena %s, y cuando cede, %s" % [trabada, vencida])
	await _hasta(func() -> bool: return h.hablando(), 100)
	var pelean := b.peleadores.filter(func(g: Peleador) -> bool: return g.visible and g.en_guardia)
	var hay := b.enemigos.filter(func(e: Enemigo) -> bool: return e.vivo() and e.visible and e.zona == "piso")
	bien(hay.size() >= 14, "la iglesia se llenó: %d adentro" % hay.size())
	bien(b._lleno > 0.6, "y la música subió con ellos (%.2f)" % j.sonido._baja)
	bien(pelean.size() == 3, "el fraile, el muchacho y el vecino siguen peleando (%d)" % pelean.size())
	if h.hablando():
		await lee()
	bien(Datos.textos.c6Campana[1].text in salio, "el fraile dice lo de la campana")
	bien(Datos.textos.c6TomePadre[0].text in salio, "y Josefa se lo dice al dárselo")
	bien(not p.pistola and p.balas == 0 and p.revolver and j.josefa.con_revolver() and p.balas38 > 3 and b.fraile.tira, "le da la pistola y se queda con el revólver (%d balas)" % p.balas38)
	bien(b.va_por == 14, "aguanta %.0f s (sostuvo %d veces, %d vidas, Espe con %d)" % [(reloj - t0) / 60.0, sostuvo, p.vidas, j.nena.vida])
	bien(sostuvo > 0, "se puede poner el cuerpo contra la puerta")
	await _a_la_sacristia()

func _a_la_sacristia() -> void:
	var p := j.partida
	for i in 14: # si la agarran en el camino, se defiende
		print("    x %.0f, %d corazones, Espe %.0f con %d, %s" % [j.josefa.centro(), p.vida, j.nena.x, j.nena.vida, j.josefa.estado])
		if j.zona == "sacristia":
			break
		var cerca := j.planta.enemigos.filter(func(e: Enemigo) -> bool: return e.vivo() and e.visible and not e.de_relleno and e.zona == "piso" and absf(e.x - j.josefa.centro()) < 60.0 and (e as Poseido).modo.begins_with("tiene"))
		if not cerca.is_empty():
			await _pelea_con([String(cerca[0].name)], false)
		await ir(Basilica.A_LA_SACRISTIA)
		if h.cartel == "SACRISTÍA":
			await toca(h._salto_c())
			await espera(110)
	if j.partida.vidas < 3:
		print("  cayó en el camino: %d corazones, Espe %d" % [p.vida, j.nena.vida])
	bien(j.zona == "sacristia" and p.c6 == 15, "se mete en la sacristía (%s, momento %d)" % [j.zona, p.c6])
	bien(j.nena.visible and absf(j.nena.x - Basilica.CON_LOS_DEMAS) < 3.0, "Espe ya estaba ahí, escondida con los demás (x %.0f)" % j.nena.x)
	bien((j.planta as Basilica).peleadores.all(func(g: Peleador) -> bool: return g.zona == "piso"), "los tres se quedaron aguantando")
	await _espe_se_queda()

func _espe_se_queda() -> void:
	var b := j.planta as Basilica
	await oye("c6Quedate", 400)
	await _hasta(func() -> bool: return not (b._refugiados + [b.senora]).any(func(g: Gente) -> bool: return g.visible), 700)
	bien(not b._refugiados.any(func(g: Gente) -> bool: return g.visible) and not b.senora.visible, "los demás salen a la calle")
	await _hasta(func() -> bool: return absf(j.nena.x - j.nena.refugio) < 3.0, 120)
	bien(j.nena.queda == "sacristia" and j.nena.visible and absf(j.nena.x - (Basilica.AL_PATIO - 46.0)) < 3.0, "Espe se queda a esperarla (x %.0f)" % j.nena.x)

## Cierra y no hace nada más: la puerta cede sola y la alcanzan. Al volver, hay que cerrarla de nuevo.
func _quieta() -> void:
	var p := j.partida
	await _parte(Cap6.BASILICA, 12)
	var b := j.planta as Basilica
	await usa(Basilica.PUERTA, "CERRAR")
	await _hasta(func() -> bool: return j.josefa.estado != "hace", 200)
	await ir(200)
	var ok: bool = await _hasta(func() -> bool: return b.va_por == 13, 60 * 60)
	bien(ok, "si no arrima los bancos, empiezan igual")
	ok = await _hasta(func() -> bool: return not j.josefa.viva() or j.nena.vida <= 0 or j._cayo_t >= 0.0, 60 * 120)
	bien(ok, "sin defenderse la alcanzan, a los %.0f s" % b._t)
	await espera(120)
	await toca(Vector2(190, 120))
	await espera(90)
	_suena("basilica", "de nuevo con la puerta sin trabar")
	bien(p.c6 == 12 and b._bancos() == j.ajustes.bancos and not b._cerro and p.vidas == 2, "vuelve a trabar la puerta, con %d vidas" % p.vidas)
	bien(b.enemigos.filter(func(e: Enemigo) -> bool: return e.visible and e.zona == "piso").is_empty(), "y la iglesia está limpia")

func _campana() -> void:
	var p := j.partida
	await _parte(Cap6.BASILICA, 15, SIN_PISTOLA)
	bien(j.zona == "sacristia", "sigue en la sacristía")
	_suena("lacrimosa", "en la sacristía, lo más alto", j.ajustes.horda_musica)
	await _espe_se_queda()
	await usa(Basilica.A_LA_CALLE, "CALLE", "c6Calle")
	var b := j.planta as Basilica
	await usa(Basilica.AL_PATIO, "PATIO")
	bien(b._van_tiros == 5 and sonaron.get("pistola", [0])[0] == 6, "cruzando la sacristía se oyen tres tiros del fraile, con su eco (van %d)" % b._van_tiros)
	await espera(110)
	bien(j.zona == "patio" and j.nena.queda == "sacristia", "sale sola al patio")
	bien(not b.enemigos.any(func(e: Enemigo) -> bool: return e.vivo() and e.visible and e.zona == "patio"), "el patio está vacío")
	var espe := j.nena.vida
	for i in 90:
		if p.c6 == 16 or not j.josefa.viva():
			break
		var cerca := b.enemigos.filter(func(e: Enemigo) -> bool: return e.vivo() and e.visible and e.zona == "patio" and absf(e.x - j.josefa.centro()) < 80.0)
		if not cerca.is_empty():
			await _pelea_con([String(cerca[0].name)], false)
		await ir(Basilica.SOGA)
		if h.cartel == "TOCAR":
			await toca(h._salto_c())
			await espera(62)
	bien(p.c6 == 16 and sonaron["campana"][0] == j.ajustes.tirones, "toca la campana (%d tirones, %d corazones)" % [b._camp, p.vida])
	bien(j.nena.vida == espe and not b.enemigos.any(func(e: Enemigo) -> bool: return e.zona == "sacristia"), "a la sacristía no entra ninguno, y a Espe no la tocan")
	bien(b._van_tiros == 8 and b._callo_t >= 0.0, "se oyen ocho tiros del fraile y no más (%d)" % b._van_tiros)
	await espera(330)
	bien(sonaron["campana"][0] == j.ajustes.tirones, "y después no suena más")
	_suena("lacrimosa", "con la campana", j.ajustes.horda_con_campana)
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
	bien(j.zona == "sacristia" and j.nena.visible, "vuelve a la sacristía, con Espe")
	var tiros: int = sonaron["pistola"][0]
	await oye("c6SeFueron", 300)
	bien(Datos.textos.c6SeFueron[0].text == "Ya no se escuchan disparos." and sonaron["pistola"][0] == tiros, "ya no se escuchan disparos, y Espe lo dice")
	bien((j.planta as Basilica).peleadores.all(func(g: Peleador) -> bool: return g.zona == "piso"), "del fraile y los otros dos no se sabe nada")
	await usa(Basilica.A_LA_CALLE, "CALLE")
	await espera(130)
	bien(j.planta is Centro and j.partida.c6 == 20 and j.nena.visible, "salen a la calle, las dos")
	_suena("", "en Necochea no")

func _salida() -> void:
	await _parte(Cap6.CENTRO, 20)
	var c := j.planta as Centro
	bien(not c.enemigos.any(func(e: Enemigo) -> bool: return e.visible and e.x > 4600.0), "la calle está vacía")
	bien(not c.gente.any(func(g: Gente) -> bool: return g.visible), "y no se ve a nadie entrando a la iglesia")
	palanca(Vector2(0.95, 0))
	await espera(60)
	bien(j.josefa.estado == "corre", "se puede correr (%s)" % j.josefa.estado)
	var ok: bool = await _hasta(func() -> bool: return c._final >= 0.0, 3000)
	palanca(Vector2.ZERO)
	bien(ok, "llegan a la esquina")
	await oye("c6Afuera")
	await espera(260)
	bien(j.josefa.clave().begins_with("josefa6_manocamina"), "se van de la mano (%s)" % j.josefa.clave())
	await _hasta(func() -> bool: return j.planta is Encuentro, 1500)
	bien(j.planta is Encuentro, "y sigue el Cap. 7")

func _se_muere() -> void:
	var p := j.partida
	for q: Array in [[Cap6.CENTRO, 2], [Cap6.BASILICA, 15]]:
		await _parte(q[0], q[1], ({} if q[0] == Cap6.CENTRO else SIN_PISTOLA).merged({"hecho": {"c6Campana": true, "c6Quedate": true}}))
		if q[0] == Cap6.BASILICA:
			await usa(Basilica.AL_PATIO, "PATIO")
			await espera(110)
			for i in 2: # con la segunda llega el primero, que la agarra
				await usa(Basilica.SOGA, "TOCAR")
				await espera(150) # lo que tarda en volver la soga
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
			_suena("lacrimosa", "otra vez en la sacristía", j.ajustes.horda_musica)
		bien(j.josefa.viva() and p.vida >= 3.0 and p.c6 == q[1] and p.vidas == 2 and j.planta.numero == q[0] and j.josefa.balas() >= (j.ajustes.cap6_minimas if p.pistola else j.ajustes.cap6_minimas38), "vuelve cerca, con %d vidas y %d balas" % [p.vidas, j.josefa.balas()])
	j.abrir_portada()
	await espera(200)
	j._continua()
	await espera(120)
	bien(j.planta is Basilica and p.c6 == 15 and j.nena.visible, "CONTINUAR lo retoma en la sacristía, con Espe")
