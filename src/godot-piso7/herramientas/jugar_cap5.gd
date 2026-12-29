extends "res://herramientas/jugar.gd"
## Juega el Cap. 5 con toques simulados, por partes:
##   godot --headless --path . --fixed-fps 60 -s herramientas/jugar_cap5.gd -- campamento | viaje | viajemal | calle | plazoleta | hospital | jefe | jefemorir | jefepunos | vuelta | campana | morir | ruido | rafaga | negocios | perro
const CON := {"vida": 6.0, "vidas": 3, "escopeta": true, "con_escopeta": false, "mochila": true, "cartuchos": 8, "botiquines": 1}
const SOLOS := {"fal": true, "con_fal": true, "balas_fal": 12, "perro": true, "nombre_perro": "Moro", "visto": {"c5Sigan": true, "c5Pelea": true}} ## frente al hospital, ya sin los voluntarios
const FUSIL := {"fal": true, "con_fal": true, "balas_fal": 12}

func _capitulo() -> int:
	return 5

func _corre() -> void:
	await espera(20)
	match OS.get_cmdline_user_args()[0]:
		"campamento": await _campamento()
		"viaje": await _viaje(true)
		"viajemal": await _viaje(false)
		"calle": await _calle()
		"hospital": await _hospital()
		"plazoleta": await _plazoleta()
		"vuelta": await _vuelta()
		"jefe": await _jefe("tiros")
		"jefepunos": await _jefe("punos")
		"jefemorir": await _jefe("morir")
		"campana": await _campana()
		"morir": await _morir()
		"ruido": await _ruido()
		"rafaga": await _rafaga()
		"negocios": await _negocios()
		"perro": await _perro()
		"pasea": await _pasea()
		"companero": await _companero()
	print("  corazones %d, vidas %d, cartuchos %d, balas del fusil %d" % [j.partida.vida, j.partida.vidas, j.partida.cartuchos, j.partida.balas_fal])
	_fin()

## Entra al capítulo por la mitad, como si se hubiera guardado ahí.
func _desde(piso: int, momento: int, mas := {}) -> void:
	j.partida.de_cero()
	j.partida.de_dic(CON.merged(mas, true).merged({"c5": momento}, true).duplicate(true))
	j._al_cap5(piso)
	await espera(50)

func _nombres(tanda: String) -> Array:
	return (j.planta as Cap5)._de(tanda).map(func(e: Enemigo) -> String: return String(e.name))

func _hasta(que: Callable, cuadros: int) -> bool:
	for i in cuadros:
		if que.call():
			return true
		if h.hablando():
			await lee()
		else:
			await espera(1)
	return que.call()

## Camina para adelante hasta que pase eso, y pelea con los que se le acercan.
func _avanza(que: Callable) -> void:
	var t0 := reloj
	while not que.call() and reloj - t0 < 60 * 150:
		var cerca := j.rivales().filter(func(e: Enemigo) -> bool: return e.vivo() and e.visible and absf(e.x - j.josefa.centro()) < 110.0)
		if not cerca.is_empty() or not j.josefa.viva():
			palanca(Vector2.ZERO)
			await _pelea_con(cerca.map(func(e: Enemigo) -> String: return String(e.name)), false)
			continue
		palanca(Vector2(0.95, 0))
		if h.hablando():
			await lee()
		await espera(3)
	palanca(Vector2.ZERO)
	if not que.call():
		bien(false, "no pudo avanzar (x %.0f)" % j.josefa.centro())

func _campamento() -> void:
	var p := j.partida
	j.empezar_capitulo(5)
	await _hasta(func() -> bool: return h.capitulo_t >= 0.0, 400)
	bien(h.capitulo_t >= 0.0, "sale el título del capítulo")
	await espera(100)
	await toca(Vector2(190, 120))
	await oye("c5Llega")
	bien(p.escopeta and p.mochila and not p.fal, "Tomero llega con la escopeta y la mochila")
	bien(p.vida == j.ajustes.cap5_vida, "y llega cansado (%s corazones)" % p.vida)
	print("— lo reciben —")
	palanca(Vector2(0.95, 0))
	await _hasta(func() -> bool: return h.hablando(), 300)
	palanca(Vector2.ZERO)
	await oye("c5Enfermera")
	bien(h.opciones.size() == 2, "la enfermera le ofrece la cama")
	h._elige(0)
	await espera(100)
	var camp := j.planta as Campamento
	bien(j.zona == "carpa" and camp._duerme and camp._cama.quien == "tomero_duerme" and not j.josefa.visible, "se acuesta en la carpa")
	await oye("c5Durmio", 500)
	bien(p.vida == j.ajustes.vida and j.josefa.visible, "se despierta con toda la vida")
	bien(j._guardada(Juego.CAMAS[5][0]).get("cuando", "").begins_with("GUARDADA EL"), "y queda guardado: %s" % j._guardada(Juego.CAMAS[5][0]).get("cuando", ""))
	await usa(2748, "SALIR")
	await espera(60)
	print("— ayuda —")
	palanca(Vector2(0.95, 0))
	await oye("c5Voluntaria", 500)
	palanca(Vector2.ZERO)
	await espera(5)
	bien(j.tomero.lleva == "lona" and p.c5 == 1, "llevan la lona entre los dos")
	var x0 := j.josefa.centro()
	await toca(h._salto_c())
	await espera(20)
	bien(j.josefa.alto < 1.0 and "lleva" in j.josefa.clave(), "con las manos ocupadas no salta (%s)" % j.josefa.clave())
	palanca(Vector2(-0.95, 0))
	await espera(40)
	bien(absf(j.josefa.centro() - x0) < 4.0, "ni vuelve para atrás")
	palanca(Vector2.ZERO)
	await espera(3)
	palanca(Vector2(0.95, 0))
	await _hasta(func() -> bool: return p.c5 == 2, 900)
	palanca(Vector2.ZERO)
	bien(p.c5 == 2 and j.tomero.lleva == "", "la dejan en el armazón")
	await oye("c5Lona")
	await espera(200)
	await usa(776, "LEVANTAR", "c5Camilla")
	bien(j.tomero.lleva == "camilla", "llevan la camilla")
	palanca(Vector2(0.95, 0))
	await _hasta(func() -> bool: return p.c5 == 4, 900)
	palanca(Vector2.ZERO)
	await oye("c5Llegan")
	print("— la carpa —")
	await usa(1166, "ENTRAR")
	await espera(110)
	bien(j.zona == "carpa", "entra a la carpa")
	await usa(2889, "BEBEDERO", "c5NoTomar")
	await usa(3032, "FRASCOS", "c5Frascos")
	palanca(Vector2(0.95, 0))
	await _hasta(func() -> bool: return h.hablando(), 200)
	palanca(Vector2.ZERO)
	await oye("c5Medica")
	bien(p.c5 == 8 and camp._paciente.visible, "el que trajeron queda en su catre")
	bien(camp.enemigos.is_empty(), "y en el campamento no hay ningún zombie")
	print("— volver a la cama —")
	p.vida = 2.0
	await usa(3384, "DORMIR")
	await espera(400)
	bien(p.vida == j.ajustes.vida, "se puede volver a dormir cuando se quiera")
	j.empezar_capitulo(1) # prueba otro capítulo: pisa la que se guarda sola
	await espera(60)
	j.abrir_portada()
	await espera(20)
	var que: Array = j.menu.items().map(func(q: Array) -> String: return q[0])
	bien(que == ["CONTINUAR", "VOLVER AL CAMPAMENTO", "NUEVA PARTIDA", "CAPÍTULOS"], "la portada ofrece volver al campamento %s" % [que])
	j.menu.tapado = false
	await espera(40)
	j.menu._elige(1)
	await espera(200)
	bien(j.planta is Campamento and j.zona == "carpa" and p.c5 == 8 and absf(j.josefa.centro() - Campamento.CAMA + 40.0) < 4.0 and j.josefa.visible, "y se despierta al lado de la cama, donde iba la historia")
	camp = j.planta
	await usa(2748, "SALIR")
	await espera(110)
	bien(j.zona == "piso" and camp.gente.filter(func(g: Gente) -> bool: return g.visible and g.zona == "piso").size() > 14, "afuera siguen todos en lo suyo")
	palanca(Vector2(0.95, 0))
	await _hasta(func() -> bool: return h.hablando(), 1800)
	palanca(Vector2.ZERO)
	await oye("c5Lista")
	bien(p.fal and p.balas_fal == j.ajustes.fal_balas and h._tutorial, "le dan el fusil, con su tarjeta")
	await espera(50)
	await toca(Vector2(190, 120))
	await usa(2036, "SUBIR")
	await espera(120)
	bien(j.planta is Viaje and p.c5 == 10, "suben a la camioneta")

## maneja: esquiva y tira. Si no, deja que la camioneta vaya sola.
func _viaje(maneja: bool) -> void:
	var p := j.partida
	await _desde(Cap5.VIAJE, 10, FUSIL)
	var v := j.planta as Viaje
	await _hasta(func() -> bool: return h._tutorial, 600)
	bien(h._tutorial and h._tarjeta[0] == "LA CAMIONETA", "sale la tarjeta de los controles")
	var x0 := v._x
	await espera(50)
	bien(v._x == x0, "y mientras se lee, no avanza")
	await toca(Vector2(190, 120))
	var cambios := 0
	var minimo := v._aguante
	var t := 0
	while j.planta == v and v._fin < 0.0 and t < 9000:
		t += 1
		if maneja:
			var cerca := [INF, INF] # a cuánto está lo primero que hay en cada carril
			var otro := 1 - v._carril
			var libre := true
			for o in v._estorbos:
				var medio: float = 0.0 if o.que == "caja" else float(Viaje.FICHA[o.que][1])
				var d: float = o.x - v._x
				var c := 0 if o.z < 0.0 else 1
				if o.ya or medio == 0.0 or d < -medio - 70.0:
					continue
				cerca[c] = minf(cerca[c], d - medio - 60.0)
				if c == otro and d - medio < 140.0:
					libre = false
			if cerca[v._carril] < 260.0 and cerca[otro] > cerca[v._carril] and libre:
				cambios += 1
				palanca(Vector2(0, -0.95 if otro == 1 else 0.95))
				await espera(3)
				palanca(Vector2.ZERO)
			elif cerca[v._carril] < 200.0 and not libre: # todavía no se puede: frena
				palanca(Vector2(-0.9, 0))
			else:
				palanca(Vector2.ZERO)
			if not v._blanco(40.0, 330.0, v._z, 26.0).is_empty() and v._tiro <= 0.0:
				dedo(1, h._accion_c(), true)
				await espera(2)
				dedo(1, h._accion_c(), false)
		minimo = minf(minimo, v._aguante)
		await espera(1)
	palanca(Vector2.ZERO)
	print("    %d segundos, %d cambios de carril, aguante al final %.0f (mínimo %.0f), %d poseídos menos" % [t / 60, cambios, v._aguante, minimo, v._van.filter(func(q: Dictionary) -> bool: return q.modo != "camina").size()])
	if maneja:
		bien(v._aguante > 0.0 and p.visto.get("c5Rota", false) == false, "llega con la camioneta entera")
		bien("fal" in sonaron, "tiran desde las ventanillas")
	else:
		bien(v._aguante <= 0.0 and p.visto.get("c5Rota", false), "sin manejar se rompe antes de llegar")
	await espera(260)
	bien(j.planta is Calle and p.c5 == 10 and p.vida >= 2.0, "y sigue en la calle del choque")
	await _hasta(func() -> bool: return p.c5 == 11, 1500)
	bien(p.c5 == 11, "chocan igual")

## Chocan contra la plazoleta, arrancan ahí, la recorren entera peleando y cruzan en diagonal en la esquina de San Juan.
func _plazoleta() -> void:
	await _desde(Cap5.CALLE, 10, FUSIL.merged({"visto": {"c5Pelea": true}})) # sin el cartel de cómo se pelea
	var calle := j.planta as Calle
	var pl := calle.plazoleta
	bien(pl.corrida == 0.0 and not calle.se_ve("plazoleta-3"), "van por Alem")
	var y0: float = calle._fuegos[0].position.z
	await _hasta(func() -> bool: return calle.asalto.choco(), 2400)
	await espera(2)
	bien(pl.corrida == Asalto.CORRE and calle.se_ve("plazoleta-1"), "chocan contra la plazoleta")
	await _hasta(func() -> bool: return pl.entrando(), 1500)
	bien(pl.entrando(), "bajan y corren para adentro")
	await oye("c5Choque", 500)
	await _hasta(func() -> bool: return not pl.entrando() and not j.josefa.quieta, 600)
	h.callar()
	bien(pl.enfrente and pl.corrida == Plazoleta.EJE and is_equal_approx(calle._fuegos[0].position.z, y0 - Plazoleta.EJE), "arranca en la plazoleta, con Alem al fondo")
	bien(calle.lugares().is_empty(), "sin ningún cartel para cruzar")
	palanca(Vector2(-0.95, 0))
	await espera(120)
	bien(pl.enfrente and pl.corrida == Plazoleta.EJE and j.josefa.centro() < Asalto.LUGAR.x + 30.0, "para atrás no se sale de la plazoleta")
	palanca(Vector2.ZERO)
	await _avanza(func() -> bool: return j.josefa.centro() > -800.0)
	bien(pl.enfrente and "galeria" in calle._sueltas(), "atraviesa la glorieta con la primera tanda")
	bien(calle._grupo().any(func(g: Peleador) -> bool: return g.visible and absf(g.x - j.josefa.centro()) < 300.0), "van con él")
	await _avanza(func() -> bool: return j.josefa.centro() > -640.0)
	bien(pl.corrida > 60.0 and pl.corrida < Plazoleta.EJE - 60.0, "en San Juan va en diagonal (Alem a %.0f)" % pl.corrida)
	await _avanza(func() -> bool: return j.josefa.centro() > Plazoleta.DIAGONAL.y + 5.0)
	bien(not pl.enfrente and pl.corrida == 0.0 and not calle.se_ve("plazoleta-3") and calle._fuegos[0].position.z == y0, "y queda en la vereda norte")
	bien(calle.lugares().any(func(q: Array) -> bool: return q[1] == "FERRETERÍA"), "con los negocios a mano otra vez")
	await _avanza(func() -> bool: return j.josefa.centro() > -300.0)
	bien(j.partida.visto.get("c5Cuadra", 0) == 1 and "mercado" in calle._sueltas(), "sigue por la segunda cuadra")

func _calle() -> void:
	var p := j.partida
	await _desde(Cap5.CALLE, 10, FUSIL)
	await oye("c5Auto", 400)
	await _hasta(func() -> bool: return "miedo-fx" in sonaron, 900)
	bien("miedo-fx" in sonaron and h.limpio, "suena el violín y el cuadrúpedo cruza la calle, sin nada en la pantalla")
	await _hasta(func() -> bool: return "choque" in sonaron, 600)
	bien("choque" in sonaron, "lo atropellan")
	await _hasta(func() -> bool: return (j.planta as Calle).asalto.termino(), 900)
	bien((j.planta as Calle).asalto.termino() and not h.limpio, "chocan contra el árbol y bajan")
	await oye("c5Choque", 500)
	bien(p.c5 == 11 and not j.josefa.quieta, "siguen a pie")
	var calle := j.planta as Calle
	bien(calle.asalto.bicho.visible, "el cuadrúpedo queda tirado en la calle")
	var golpes := {}
	var mira := func() -> void:
		for g in calle.peleadores:
			if g.haciendo in ["pega", "dispara", "forcejea"]:
				golpes[g.quien + " " + g.haciendo] = 1
	process_frame.connect(mira)
	for t: Array in Calle.TANDAS:
		await _avanza(func() -> bool: return t[1] in calle._sueltas() and j.josefa.centro() > t[0] - 5.0 or h._tutorial)
		if t[1] == "galeria":
			await espera(5)
			bien(h._tutorial and h._tarjeta[0] == "VAN A RODEARTE", "en la primera cuadra sale la tarjeta de los que rodean")
			await espera(50)
			await toca(Vector2(190, 120))
			bien(calle.rodeo.activo and not h._tutorial, "y empieza la pelea contra varios")
		await _pelea_con(_nombres(t[1]), false)
		p.cartuchos = maxi(p.cartuchos, 4)
		bien(calle._grupo().filter(func(g: Peleador) -> bool: return g.visible and absf(g.x - j.josefa.centro()) < 300.0).size() >= 2, "en %s van con él" % t[1])
	process_frame.disconnect(mira)
	print("    ", golpes.keys())
	bien(golpes.size() >= 3, "los voluntarios y el militar pelean")
	bien(int(p.visto.get("c5Cuadra", 0)) >= 2, "y se guarda en cada cuadra (%d)" % p.visto.get("c5Cuadra", 0))
	print("— el perro —")
	await _avanza(func() -> bool: return j.josefa.centro() > Calle.PERRO - 200.0)
	await _pelea_con(_nombres("perro"), false)
	if absf(j.josefa.centro() - Calle.PERRO) > 120.0:
		await ir(Calle.PERRO - 90.0)
	await _hasta(func() -> bool: return h.nombra.is_valid(), 900)
	bien(h.nombra.is_valid() and salio[-1] == Datos.textos.c5Perro[0].text, "se acerca, y sale la tarjeta del nombre")
	for l: String in ["M", "O", "Ñ", "O"]:
		for t: Array in h._teclas():
			if t[1] == l:
				await toca((t[0] as Rect2).get_center())
	bien(h._nombre == "Moño", "se escribe tocando (%s)" % h._nombre)
	await toca((h._teclas()[-1][0] as Rect2).get_center())
	bien(p.perro and p.nombre_perro == "Moño" and p.c5 == 13, "va con él, y se llama %s" % p.nombre_perro)
	await _avanza(func() -> bool: return p.visto.get("c5Sigan", false))
	await oye("c5Sigan")
	await _hasta(func() -> bool: return calle._de("atras").any(func(e: Enemigo) -> bool: return (e as Poseido).rival != null), 400)
	bien(calle._de("atras").any(func(e: Enemigo) -> bool: return (e as Poseido).rival != null), "en la esquina del hospital se quedan parando a los que vienen")
	await ir(2760)
	bien(not calle.soldado.visible or calle.soldado.x < j.josefa.centro() - 100.0, "él sigue sin ellos")
	await _hasta(func() -> bool: return absf(j.perro.x - j.josefa.centro()) < 200.0, 480)
	bien(j.perro.visible and absf(j.perro.x - j.josefa.centro()) < 200.0, "y el perro lo sigue")
	await _pelea_con(["reja0", "reja1"], false)
	await usa(Calle.HOSPITAL_X, "ENTRAR", "c5Portero")
	bien("Ya vuelvo." in salio and p.nombre_perro in "".join(salio.slice(-3)), "le dice al perro que se quede, por su nombre (%s)" % [salio.slice(-3)])
	await _hasta(func() -> bool: return j.planta is Hospital, 300)
	await espera(60)
	bien(j.planta is Hospital and p.c5 == 20 and not j.perro.visible, "entra al hospital sin el perro")

## La pelea con el Conglomerado, desde que lo ve.
func _pelea_con_el_jefe(como: String) -> void:
	var m := (j.planta as Hospital).jefe
	var p := j.partida
	var t0 := reloj
	var visto := {}
	var comio := 0
	var antes := p.vida
	while m.vivo() and reloj - t0 < 60 * 240:
		visto[m.modo] = visto.get(m.modo, 0) + 1
		for d in m.sueltos:
			visto["%s %s" % [d.tipo, d.modo]] = 1
		if p.vida < antes:
			comio += 1
			if "dbg" in OS.get_cmdline_user_args():
				print("   . %.1f s: %s en %.2f, él %s a %.0f, alto %.0f, le queda %s, balas %d y %d" % [(reloj - t0) / 60.0, m.modo, m.t, j.josefa.estado, m.x - j.josefa.centro(), j.josefa.alto, m.le_queda, p.balas_fal, p.cartuchos])
		antes = p.vida
		if "dbg" in OS.get_cmdline_user_args() and reloj % 600 < 2:
			print("   : %.1f s: %s, él %s a %.0f mira %d, x %.0f, %s, habla %s" % [(reloj - t0) / 60.0, m.modo, j.josefa.estado, m.x - j.josefa.centro(), j.josefa.mirando, m.x, m.le_queda, h.hablando()])
		if h.hablando():
			await lee()
		if not j.josefa.viva():
			if como == "morir":
				return
			await espera(100)
			await toca(Vector2(190, 120))
			await espera(90)
			palanca(Vector2(0.95, 0))
			await _hasta(func() -> bool: return m.activo, 600)
			palanca(Vector2.ZERO)
			continue
		if como == "morir":
			await espera(1)
			continue
		if j.josefa.estado == "agarrada":
			dedo(1, h._accion_c(), false)
			palanca(Vector2(0.9 * h.tira, 0))
			await espera(7)
			palanca(Vector2(0.05, 0))
			await espera(7)
			continue
		if m.modo == "mazazo" and m.t > 0.3 and m.t < 0.95:
			dedo(1, h._accion_c(), false)
			palanca(Vector2(0, 0.95))
			await espera(2)
			if m.t > 0.7 and visto.get("abajo", 0) == 0:
				visto["abajo"] = 1
			continue
		if m.modo == "agarra" and m.t > 0.24 and m.t < 0.5 and j.josefa.alto <= 0.0:
			palanca(Vector2.ZERO)
			dedo(1, h._accion_c(), false)
			await toca(h._salto_c())
			continue
		var z: Enemigo = m
		for d in m.sueltos:
			if d.vivo() and d.modo != "sale" and absf(d.x - j.josefa.centro()) < absf(z.x - j.josefa.centro()):
				z = d
		var lejos := z.x - j.josefa.centro()
		if como == "punos" or not j.josefa.con_pistola():
			if absf(lejos) > 26.0 + z.medio() - 2.0 or signf(lejos) != j.josefa.mirando:
				palanca(Vector2(signf(lejos) * 0.95, 0))
			else:
				palanca(Vector2.ZERO)
				await toca(h._accion_c())
			await espera(3)
			continue
		var a := Vector2(z.x, Datos.PISO - 8.0)
		if z == m:
			for g: String in Conglomerado.GRUPOS:
				if m.le_queda[g] > 0:
					a = Vector2(m.x - 34.0, m.nodo(Conglomerado.GRUPOS[g][0]).y)
					break
		palanca((a - Vector2(j.josefa.centro() + 14.0, Datos.PISO - 28.0)).normalized())
		if h._dedo_accion < 0:
			dedo(1, h._accion_c(), true)
			await espera(12)
		dedo(1, h._accion_c(), false)
		palanca(Vector2.ZERO)
		await espera(14)
	palanca(Vector2.ZERO)
	dedo(1, h._accion_c(), false)
	print("    %.0f s, lo lastimó %d veces, %s corazones, %d vidas, %d balas y %d cartuchos; se vio %s" % [(reloj - t0) / 60.0, comio, p.vida, p.vidas, p.balas_fal, p.cartuchos, visto])
	bien(not m.vivo() and p.visto.get("c5Jefe", false), "cae el Conglomerado")
	bien(visto.has("suelta") and visto.has("mujer sale") and visto.has("medio sale") and visto.has("parado sale"), "se le despegan los tres")
	await oye("c5JefeCae", 400)
	await espera(120)
	bien(m.modo == "yace" and m.sueltos.all(func(d: Desprendido) -> bool: return not d.vivo()), "queda tirado, y los que soltó también")

## tiros: como corresponde. punos: sin balas. morir: no se defiende.
func _jefe(como: String) -> void:
	var p := j.partida
	await _desde(Cap5.HOSPITAL, 21, (FUSIL if como != "punos" else {"cartuchos": 0}).merged({"perro": true, "nombre_perro": "Moro", "visto": {"c5Abajo": true}}))
	var hosp := j.planta as Hospital
	j.cambiar_zona("morgue", 3660.0, 1, hosp._al_cambiar)
	await espera(110)
	p.balas_fal += j.ajustes.cong_cargador if como == "tiros" else 0
	bien(hosp.jefe.visible and hosp.jefe.modo == "quieto" and not hosp.jefe.activo, "el Conglomerado está en la morgue, quieto")
	palanca(Vector2(0.95, 0))
	await oye("c5Jefe", 600)
	palanca(Vector2.ZERO)
	bien(hosp.jefe.activo and h.cartel == "", "empieza la pelea")
	await _pelea_con_el_jefe(como)
	if como == "morir":
		bien(not j.josefa.viva(), "si no se defiende, lo mata")
		await espera(100)
		await toca(Vector2(190, 120))
		await espera(90)
		bien(j.josefa.viva() and j.zona == "morgue" and not hosp.jefe.activo and hosp.jefe.vida == j.ajustes.cong_grupo * 5 and p.balas_fal >= j.ajustes.cong_balas, "vuelve a la puerta de la morgue, con balas y el monstruo entero")
		return
	await usa(4580, "FARMACIA")
	await espera(110)
	bien(j.zona == "farmacia2", "y se puede pasar")
	await usa(5046, "SALIR")
	await espera(110)
	bien(hosp.jefe.modo == "yace", "al volver sigue ahí, muerto")

func _hospital() -> void:
	var p := j.partida
	await _desde(Cap5.HOSPITAL, 20, FUSIL.merged({"perro": true, "nombre_perro": "Moro"}))
	palanca(Vector2(0.95, 0))
	await _hasta(func() -> bool: return h.hablando(), 500)
	palanca(Vector2.ZERO)
	await oye("c5Medico")
	await usa(372, "HABLAR", "c5MedicoOtra")
	await usa(400, "RELOJ", "c5Reloj")
	await usa(70, "SALIR", "c5Falta")
	await usa(723, "ARMARIO", "c5Armario")
	await usa(723, "ARMARIO", "c5Vacio")
	bien(j.planta.enemigos.all(func(e: Enemigo) -> bool: return e.zona == "morgue"), "arriba no hay ningún zombie")
	bien(not j.perro.visible, "ni está el perro")
	var hosp := j.planta as Hospital
	await ir(930)
	await oye("c5Silla", 400)
	bien(hosp._silla > 40.0, "la silla de ruedas anda sola")
	print("— la farmacia —")
	await ir(1160)
	await espera(120)
	bien("portazo" in sonaron, "golpean una puerta de adentro")
	bien(hosp.figura.visible, "hay alguien parado al fondo")
	await ir(1240)
	await espera(60)
	bien(not hosp.figura.visible and "apagon" in sonaron, "se corta la luz, y ya no está")
	await usa(1450, "SUBSUELO", "c5SubsueloNo")
	await usa(1010, "FARMACIA")
	await oye("c5Farma")
	bien(j.pieza.cual == "farmacia", "la farmacia se ve en primera persona")
	await cosa("fmHeladera", "Mirar", "c5FarmaHeladera")
	await cosa("fmRecetas", "Leer", "c5FarmaRecetas")
	await cosa("fmVentana", "Mirar", "c5FarmaVentana")
	var b := p.botiquines
	await cosa("fmSuero", "Llevar", "c5FarmaSuero")
	await cosa("fmVendas", "Llevar", "c5FarmaVendas")
	bien(p.botiquines == b + 1 and hosp._tiene() == 3, "se lleva suero y vendas (%d de 5)" % hosp._tiene())
	await cosa("fmCaja", "Mirar", "c5FarmaCaja")
	await espera(10)
	await lee()
	bien(dijo("c5FarmaAbajo") and p.visto.get("c5Abajo", false), "le dicen de la otra farmacia, la de la morgue")
	await cosa("fmFarma", "Hablar", "c5FarmaOtra")
	await cosa("salir")
	await espera(100)
	bien(not j.pieza.abierta() and absf(j.josefa.centro() - 1010.0) < 20.0, "y sale al pasillo")
	print("— el subsuelo —")
	await usa(1450, "SUBSUELO")
	await espera(110)
	bien(j.zona == "subsuelo", "baja al subsuelo")
	await usa(2580, "PUERTA")
	await usa(Hospital.MORGUE, "MORGUE")
	await espera(110)
	bien(j.zona == "morgue", "entra a la morgue")
	var b0 := p.balas_fal
	await usa(3755, "PLANILLA", "c5Planilla")
	bien(p.balas_fal == b0 + j.ajustes.cong_cargador, "y encuentra un cargador (%d balas)" % p.balas_fal)
	palanca(Vector2(0.95, 0))
	await oye("c5Jefe")
	palanca(Vector2.ZERO)
	await _pelea_con_el_jefe("tiros")
	await usa(4580, "FARMACIA")
	await espera(110)
	bien(j.zona == "farmacia2", "y llega a la otra farmacia")
	await usa(Hospital.ESTANTE, "ESTANTE", "c5Estante")
	await usa(Hospital.HELADERA, "HELADERA", "c5Heladera")
	bien(hosp._tiene() == 5, "con todo lo que pidieron")
	await usa(5046, "SALIR")
	await espera(110)
	await usa(3660, "SALIR")
	await espera(110)
	await usa(2446, "SUBIR")
	await espera(110)
	palanca(Vector2(-0.95, 0))
	await _hasta(func() -> bool: return h.hablando(), 1200)
	palanca(Vector2.ZERO)
	print("— Clara —")
	await oye("c5Clara")
	await espera(70)
	bien(h.foto, "muestra la foto")
	await toca(Vector2(190, 120))
	await oye("c5ClaraSigue")
	bien(p.clara and j.espe == j.clara and j.clara.visible, "Clara va con él")
	await usa(70, "SALIR")
	await espera(120)
	bien(j.planta is Calle and p.c5 == 30 and j.clara.visible and j.perro.visible and j.perro.modo == "sentado", "sale con Clara, y el perro sigue sentado en la puerta")
	await oye("c5Volvio")
	await espera(200)
	bien(j.perro.modo != "sentado" and j.perro.visible, "y va con ellos")

func _veces(que: String) -> int:
	return sonaron[que][0] if que in sonaron else 0

## Desde que suenan hasta que se fueron todos. Lo que se ve y se oye es lo mismo que en el Cap. 6 a esa hora.
func _campanas() -> void:
	var c := j.planta as Calle
	await _hasta(func() -> bool: return h.hablando(), 60 * 40)
	bien(_veces("campana") >= 3, "se oyen las campanas (%d hasta que hablan)" % _veces("campana"))
	await oye("c5Campanas")
	bien(c.asedio.quedan().is_empty(), "se fueron todos para ese lado")
	await espera(300)
	bien(absf(c._alba - 0.24) < 0.02 and c._llovizna > 0.9 and c._agua.visible, "es la hora de cuando Josefa escapa (%.2f), y llueve (%.1f)" % [c._alba, c._llovizna])

## Si se corta después de la horda, sigue frente al edificio y con las campanas.
func _campana() -> void:
	await _desde(Cap5.CALLE, 32, FUSIL.merged({"perro": true, "nombre_perro": "Moro", "clara": true, "balas_fal": 14}))
	bien(absf(j.josefa.centro() - Calle.CASA) < 30.0, "vuelve frente al edificio")
	bien((j.planta as Calle)._de("horda").all(func(e: Enemigo) -> bool: return e.modo == "nada"), "y sin la horda")
	await _campanas()
	await espera(1500)
	bien(_veces("campana") >= 8, "siguen sonando (%d)" % _veces("campana"))
	bien(j.partida.vida == j.ajustes.vida, "nadie lo toca")

func _vuelta() -> void:
	var p := j.partida
	var mas := FUSIL.merged({"perro": true, "nombre_perro": "Moro", "clara": true, "balas_fal": 14, "cartuchos": 10})
	await _desde(Cap5.CALLE, 30, mas)
	await oye("c5Volvio")
	palanca(Vector2(0.95, 0))
	await _hasta(func() -> bool: return h.hablando(), 500)
	palanca(Vector2.ZERO)
	await oye("c5ClaraAnda")
	await _pelea_con(_nombres("vuelta").slice(0, 3) + _nombres("ruido"), false)
	palanca(Vector2(0.95, 0))
	await _hasta(func() -> bool: return j.josefa.centro() > 4230.0, 900)
	palanca(Vector2.ZERO)
	await _pelea_con(_nombres("vuelta").slice(0, 4) + _nombres("ruido"), false)
	await _pelea_con(_nombres("vuelta") + _nombres("ruido"), false)
	bien(j.partida.visto.get("c5Vecino", false) and (j.planta as Calle).vecino.visible, "el vecino que peleaba solo sigue con ellos")
	bien(j.partida.visto.get("c5Vecina", false), "una mujer pasa escapando")
	bien(j.clara.visible, "Clara llega (%d corazones)" % j.clara.vida)
	palanca(Vector2(0.95, 0))
	await _hasta(func() -> bool: return h.hablando(), 4000)
	palanca(Vector2.ZERO)
	await oye("c5Casa")
	bien(p.c5 == 31 and absf(j.josefa.centro() - Calle.CASA) < 60.0, "llegan al edificio Gómez")
	var tenia := p.vidas # si en la calle perdió una, no cuenta: acá se mira solo la horda
	await _hasta(func() -> bool: return p.c5 == 32, 60 * 110)
	bien(p.c5 == 32 and p.vidas == tenia and p.vida >= 1.0 and j.clara.vida >= 1, "la horda los rodea y nadie cae: %d corazones, Clara %d, a los %d segundos (momento %d, %d vidas)" % [p.vida, j.clara.vida, (j.planta as Calle).asedio.t, p.c5, p.vidas])
	await _campanas()
	palanca(Vector2(0.95, 0))
	await _hasta(func() -> bool: return (j.planta as Calle)._fin >= 0.0, 1800)
	palanca(Vector2.ZERO)
	bien((j.planta as Calle)._fin >= 0.0, "termina el capítulo")
	await espera(500)
	await lee()
	await _hasta(func() -> bool: return j.planta is Centro, 900)
	await espera(30)
	bien(j.planta is Centro and p.c6 == 0 and j.nena.visible and not j.en_portada(), "sigue el 6, con Josefa y Espe")

## Sin defenderse, en cada parte: vuelve cerca, con lo que tenía.
func _morir() -> void:
	var p := j.partida
	for q: Array in [[Cap5.CALLE, 12, FUSIL.merged({"visto": {"c5Pelea": true}})], [Cap5.CALLE, 30, FUSIL.merged({"perro": true, "nombre_perro": "Moro", "clara": true})]]:
		await _desde(q[0], q[1], q[2])
		await lee()
		palanca(Vector2(0.95, 0)) # se mete solo donde están
		var ok: bool = await _hasta(func() -> bool: return not j.josefa.viva() or j._cayo_t >= 0.0, 60 * 90)
		palanca(Vector2.ZERO)
		bien(ok, "cae en %d · %d (x %.0f, %s, %d corazones)" % [q[0], q[1], j.josefa.centro(), j.josefa.estado, p.vida])
		await espera(110)
		await toca(Vector2(190, 120))
		await espera(80)
		await lee()
		bien(j.josefa.viva() and p.vida >= 3.0 and p.c5 == q[1] and p.vidas == 2 and j.planta.numero == q[0], "vuelve ahí mismo, con %d vidas y %d corazones" % [p.vidas, p.vida])
	var d := {}
	d = JSON.parse_string(JSON.stringify(p.a_dic()))
	j.abrir_portada()
	await espera(200)
	j._continua()
	await espera(120)
	bien(j.planta is Calle and p.c5 == 30 and p.clara and p.nombre_perro == d.nombre_perro and j.clara.visible and j.perro.visible, "CONTINUAR lo retoma en la calle, con Clara y %s" % p.nombre_perro)

func _ruido() -> void:
	await _desde(Cap5.CALLE, 13, SOLOS)
	await ir(2600)
	var b := j.partida.balas_fal
	for i in 2:
		palanca(Vector2(1, 0))
		dedo(1, h._accion_c(), true)
		await espera(14)
		dedo(1, h._accion_c(), false)
		palanca(Vector2.ZERO)
		await espera(50)
	bien(j.partida.balas_fal == b - 2 and "fal" in sonaron, "dispara el fusil")
	await espera(120)
	bien((j.planta as Cap5)._de("ruido").any(func(e: Enemigo) -> bool: return e.vivo()), "el ruido trae a otro")
	for q in ["PUÑOS", "ESCOPETA", "FAL"]:
		await toca(h._arma_c())
		await espera(6)
		print("    ARMA: escopeta %s, fusil %s" % [j.partida.con_escopeta, j.partida.con_fal])

## El fusil: un toque es un tiro, apretado es una ráfaga a la cadencia del FAL; y el arma elegida se ve en las manos mientras anda.
func _rafaga() -> void:
	var p := j.partida
	var a := j.ajustes
	await _desde(Cap5.CALLE, 13, SOLOS.merged({"balas_fal": 40, "cartuchos": 4}, true))
	for e in j.planta.enemigos:
		e.modo = "nada"
	await ir(2600)
	dedo(1, h._accion_c(), true)
	await espera(14)
	dedo(1, h._accion_c(), false)
	await espera(40)
	bien(p.balas_fal == 39, "un toque es un tiro (quedan %d)" % p.balas_fal)
	var cuando: Array[int] = []
	var mira := func(_d: Vector2, _g: float) -> void: cuando.append(reloj)
	j.tomero.disparo.connect(mira)
	var fogonazos := 0
	var antes := false
	dedo(1, h._accion_c(), true)
	for i in 21 + 120: # lo que tarda en arrancar y dos segundos
		await espera(1)
		var ve := j.tomero.clave().contains("apunta") and j.tomero.clave().ends_with("_1")
		fogonazos += int(ve and not antes)
		antes = ve
	var van := cuando.size()
	var por_minuto := (van - 1) * 3600.0 / (cuando[-1] - cuando[0])
	dedo(1, h._accion_c(), false)
	await espera(30)
	bien(cuando.size() == van and p.balas_fal == 39 - van, "al soltar corta, sin un tiro de más (%d tiros)" % van)
	bien(por_minuto >= 650.0 and por_minuto <= 700.0, "tira a la cadencia del FAL (%.0f por minuto, pedidos %.0f)" % [por_minuto, a.fal_cadencia])
	bien(fogonazos >= van - 1, "se ve cada fogonazo (%d de %d)" % [fogonazos, van])
	p.balas_fal = 5
	dedo(1, h._accion_c(), true)
	await espera(90)
	bien(p.balas_fal == 0 and cuando.size() == van + 5 and not j.tomero.apunta and p.con_fal, "sin balas se corta sola, y no pasa de cero")
	dedo(1, h._accion_c(), false)
	await espera(20)
	await toca(h._accion_c())
	await espera(10)
	bien(not p.con_fal and p.con_escopeta, "y al volver a apretar pasa a la escopeta")
	j.tomero.disparo.disconnect(mira)
	p.balas_fal = 12
	for q: Array in [["fal_", true, false, false], ["esc_", false, true, false], ["rec_", false, true, true], ["", false, false, false]]:
		p.con_fal = q[1]
		p.con_escopeta = q[2]
		p.recortada = q[3]
		j.tomero.estado = "quieto"
		await espera(4)
		var vistas := [j.tomero.clave()]
		palanca(Vector2(0.6, 0))
		await espera(12)
		vistas.append(j.tomero.clave())
		palanca(Vector2(0.98, 0))
		await espera(20)
		vistas.append(j.tomero.clave())
		palanca(Vector2.ZERO)
		await espera(20)
		palanca(Vector2(0, 0.9))
		await espera(6)
		vistas.append(j.tomero.clave())
		palanca(Vector2.ZERO)
		await espera(40)
		var poses := ["quieto", "camina", "corre", "agachado"]
		bien(range(4).all(func(i: int) -> bool: return vistas[i].contains("_" + q[0] + poses[i] + "_") and (q[0] != "" or vistas[i].count("_") == 2)), "%s en las manos: %s" % [q[0] if q[0] else "nada", vistas])

## Los negocios: entrar, agarrar lo que hay, lo raro de cada uno, y salir.
## Cortar la escopeta en la morsa, y lo que cambia: cuánto saca de cerca, hasta dónde llega y cómo se dibuja.
func _la_recortada() -> void:
	var p := j.partida
	p.cartuchos = 8
	p.con_fal = false
	p.con_escopeta = true
	var tira := func(lejos: float) -> int:
		var z: Poseido = (j.planta as Calle).enemigos[0]
		z.zona = "ferre"
		z.entre = Vector2(8810, 9210)
		z.volver(true)
		z.vida = 40
		z.visible = true
		z.x = j.josefa.centro() + lejos
		j._escopetazo(j.josefa.boca(), 0.0)
		z.modo = "nada"
		return 40 - z.vida
	await espera(20)
	j.josefa.mirando = 1
	j.josefa.px = 8900.0
	var antes := [tira.call(45.0), tira.call(135.0)]
	await usa(Negocios.MORSA, "MORSA", "c5Morsa")
	await espera(20)
	bien(not p.recortada and h.opciones.size() == 2, "la morsa pregunta antes de cortar")
	h._elige(1)
	await espera(20)
	bien(not p.recortada, "si la deja, sigue entera")
	await usa(Negocios.MORSA, "MORSA", "c5Morsa")
	h._elige(0)
	await espera(50)
	bien(j.josefa.estado == "hace" and j.josefa.clave().contains("rec_corta"), "la corta con la sierra")
	await espera(130)
	await oye("c5Recortada")
	bien(p.recortada and p.con_escopeta, "queda la recortada, en la mano")
	await espera(30)
	await usa(Negocios.MORSA, "MORSA", "c5MorsaYa")
	j.josefa.mirando = 1
	j.josefa.px = 8900.0
	var ahora := [tira.call(45.0), tira.call(135.0)]
	print("   entera ", antes, " recortada ", ahora)
	bien(ahora[0] >= antes[0] * 2 and antes[1] > 0 and ahora[1] == 0, "de cerca saca el doble, y de lejos no llega")
	bien(Partida.new().a_dic().has("recortada"), "y se guarda")

func _negocios() -> void:
	var p := j.partida
	var calle: Calle
	await _desde(Cap5.CALLE, 13, SOLOS.merged({"cartuchos": 4, "balas_fal": 6}, true))
	calle = j.planta as Calle
	for e in calle.enemigos: # la calle vacía: acá se prueban los negocios
		if e.zona == "piso":
			e.modo = "nada"
	print("— la ferretería —")
	j.josefa.px = Negocios.PUERTAS.ferre[0] - 90.0 # hasta ahí son cuadras
	await usa(Negocios.PUERTAS.ferre[0], "FERRETERÍA")
	await espera(110)
	bien(j.zona == "ferre" and j.perro.visible and absf(j.perro.x - j.josefa.centro()) < 120.0, "entra a la ferretería, y el perro con él")
	await _pelea_con(["ferretero", "ferretera"], false)
	await usa(8972, "TABLERO", "c5Barreta")
	bien(p.barreta, "se lleva la barreta")
	await usa(8972, "TABLERO", "c5Vacio")
	var b := p.botiquines
	await usa(9110, "CAJONES", "c5Cajones")
	bien(p.botiquines == b + 1, "y un botiquín")
	await _la_recortada()
	p.con_fal = false
	p.con_escopeta = false
	await espera(30)
	calle.enemigos[0].zona = "ferre"
	(calle.enemigos[0] as Poseido).entre = Vector2(8810, 9210)
	calle.enemigos[0].volver(true)
	calle.enemigos[0].x = j.josefa.centro() - 40.0
	(calle.enemigos[0] as Poseido).despertar()
	await espera(6)
	var vio := {}
	for i in 90:
		if i % 25 == 0:
			await toca(h._accion_c())
		await espera(1)
		vio[j.josefa.clave().get_slice("_", 1) + j.josefa.clave().get_slice("_", 2)] = 1
	bien(vio.keys().any(func(k: String) -> bool: return k.begins_with("bar")), "pelea con la barreta en la mano (%s)" % [vio.keys()])
	calle.enemigos[0].modo = "nada"
	if j.josefa.estado == "agarrada":
		j.se_solto()
		j.josefa.estado = "quieto"
	p.vida = 2.0
	await usa(8846, "SALIR")
	await espera(110)
	bien(j.zona == "piso" and absf(j.josefa.centro() - Negocios.PUERTAS.ferre[0]) < 30.0, "sale por la misma puerta (x %.0f)" % j.josefa.centro())
	print("— el almacén de suelas —")
	j.josefa.px = Negocios.PUERTAS.suelas[0] - 90.0 # hasta ahí son cuadras
	await usa(Negocios.PUERTAS.suelas[0], "SUELAS")
	await espera(110)
	var antes := _aguja(calle, "suelas-min")
	await _hasta(func() -> bool: return "tictac" in sonaron, 100)
	await espera(150)
	bien("tictac" in sonaron and _aguja(calle, "suelas-min") > antes, "un reloj hace tictac, y va para atrás")
	var c := p.cartuchos
	await usa(7180, "MOSTRADOR", "c5RelojCartuchos")
	bien(p.cartuchos == c + j.ajustes.negocio_cartuchos, "hay cartuchos abajo de la caja")
	await ir(7282)
	await _pelea_con(["suelero"], false)
	await usa(7296, "RELOJ", "c5RelojAnda")
	await usa(7046, "SALIR")
	await espera(110)
	print("— el kiosco —")
	p.vida = 2.0
	j.josefa.px = Negocios.PUERTAS.kiosco[0] - 90.0 # hasta ahí son cuadras
	await usa(Negocios.PUERTAS.kiosco[0], "KIOSCO")
	await espera(110)
	await usa(8306, "GOLOSINAS", "c5Alfajores")
	bien(p.vida == 3.0, "los alfajores devuelven un corazón")
	await usa(8356, "DIARIO", "c5Diario")
	await usa(8442, "HELADERA", "c5Botella")
	bien(p.vida == 4.0, "y el agua, otro")
	await usa(8246, "SALIR")
	await espera(110)
	print("— a la vuelta, con Clara —")
	p.visto.c5Volvio = true
	var mas := p.a_dic()
	await _desde(Cap5.CALLE, 30, mas.merged({"clara": true, "c5": 30}, true))
	calle = j.planta as Calle
	for e in calle.enemigos:
		if e.zona == "piso":
			e.modo = "nada"
	calle.vecino.visible = false
	p.visto.c5Vecino = true
	p.visto.c5Vecina = true
	p.visto.c5ClaraAnda = true
	p.visto.c5Volvio = true
	await usa(4340, "AUDIO TV")
	await espera(110)
	bien(j.zona == "tele" and j.clara.visible and p.barreta, "entra al de televisores con Clara")
	await _pelea_con(["cliente"], false)
	await usa(7770, "CAJA", "c5Caja")
	await usa(7838, "TELE", "c5Tele")
	sonaron.clear()
	await espera(330)
	bien(calle.negocios._mira_tele > 3.5 and "perro-grune" in sonaron, "si se queda quieto, en la pantalla se le acerca alguien y el perro gruñe")
	await ir(7780)
	bien(calle.negocios._mira_tele == 0.0 and not p.hecho.get("c5TeleNada", false), "se mueve, y no hay nadie")
	await ir(7838)
	await _hasta(func() -> bool: return p.hecho.get("c5TeleNada", false), 700)
	bien(p.hecho.get("c5TeleNada", false), "si espera, llega y la tele se apaga")
	await usa(7838, "TELE", "c5TeleNada")
	await usa(7646, "SALIR")
	await espera(110)
	await usa(4506, "FOTO")
	await espera(110)
	var bf := p.balas_fal
	await usa(9540, "MOSTRADOR", "c5FotoCargador")
	bien(p.balas_fal == bf + j.ajustes.negocio_balas, "quedó un cargador")
	await usa(9752, "FOTOS")
	await espera(80)
	bien(h.foto, "aparece la foto")
	await toca(Vector2(190, 120))
	await oye("c5Fotos")
	await usa(9446, "SALIR")
	await espera(110)
	bien(j.zona == "piso" and j.clara.visible and absf(j.josefa.centro() - 4506.0) < 30.0, "vuelve a la calle con Clara y el perro")
	bien(calle.va_por == 30, "y el capítulo sigue donde estaba")
	print("— el Súper Express, después de la horda —")
	await _desde(Cap5.CALLE, 32, p.a_dic().merged({"clara": true, "c5": 32}, true))
	calle = j.planta as Calle
	for e in calle.enemigos:
		if e.zona == "piso":
			e.modo = "nada"
	for i in 3: # en el camino hablan, y mientras hablan no camina
		await ir(6246)
		await lee()
	await usa(6246, "SÚPER EXPRESS")
	await espera(110)
	bien(j.zona == "super" and j.clara.visible, "entra al Súper Express con Clara")
	await _pelea_con(["cajera"], false)
	await usa(10258, "CAJA 3", "c5SuperTicket")
	p.vida = 2.0
	await _pelea_con(["repositor"], false)
	p.vida = 2.0
	await usa(10325, "GÓNDOLA", "c5SuperLatas")
	bien(p.vida == 3.0, "las latas devuelven un corazón")
	b = p.botiquines
	await usa(10400, "LIMPIEZA", "c5SuperVendas")
	bien(p.botiquines == b + 1, "hay un botiquín")
	await usa(10538, "HELADERAS", "c5SuperAgua")
	c = p.cartuchos
	await usa(10631, "DEPÓSITO", "c5SuperDeposito")
	bien(p.cartuchos == c + j.ajustes.negocio_cartuchos, "y cartuchos en el depósito")
	await usa(10046, "SALIR")
	await espera(110)
	bien(j.zona == "piso" and calle.va_por == 32 and absf(j.josefa.centro() - 6246.0) < 30.0, "y vuelve a la misma puerta")

func _aguja(calle: Calle, cual: String) -> float:
	for g in calle._grupos:
		if g.tipo == cual:
			return (g.nodo as Node3D).rotation.z
	return 0.0

## El perro pelea solo: Tomero no hace nada.
func _perro() -> void:
	var p := j.partida
	await _desde(Cap5.CALLE, 13, SOLOS)
	var calle := j.planta as Calle
	for e in calle.enemigos:
		e.modo = "nada"
	for tipo: String in ["poseido", "mujer", "gordo", "marido"]:
		var z: Poseido = null
		for e in calle.enemigos:
			if (e as Poseido).tipo == tipo and e.zona == "piso":
				z = e
				break
		z.volver(true)
		z.entre = Vector2(-3400, 6380)
		z.visible = true
		z.modo = "quieto"
		z.x = j.josefa.centro() + 150.0
		z.despertar()
		p.vida = 6.0
		sonaron.clear()
		var hizo := {}
		var vida := z.vida
		var t := 0
		while t < 1500 and z.vida == vida and z.vivo():
			t += 1
			hizo[j.perro.modo] = 1
			p.vida = 6.0
			await espera(1)
		bien((hizo.has("muerde") or hizo.has("cuelga")) and z.vida < vida, "le muerde a %s (%s) en %.1f s" % [tipo, hizo.keys().filter(func(m: String) -> bool: return m in ["muerde", "cuelga", "salta"]), t / 60.0])
		bien("perro-torea" in sonaron and "perro-grune" in sonaron, "ladra y gruñe")
		z.modo = "nada"
		if j.josefa.estado == "agarrada":
			j.se_solto()
			j.josefa.estado = "quieto"
		await espera(30)
	print("— agarraron a Tomero —")
	var q: Poseido = calle._de("galeria")[0]
	q.visible = true
	q.volver(true)
	q.entre = Vector2(-3400, 6380)
	q.x = j.josefa.centro() + 30.0
	q.despertar()
	j.perro._descansa = 5.0
	await _hasta(func() -> bool: return j.josefa.estado == "agarrada", 600)
	p.vida = 6.0
	j.perro._descansa = 0.0
	var ok: bool = await _hasta(func() -> bool: return j.perro._hace == "tiene" and j.josefa.agarre != null and j.josefa.agarre.lleva > 1.0, 300)
	bien(ok, "si agarran a Tomero, lo muerde y lo ayuda a zafarse")
	await _hasta(func() -> bool: return j.josefa.estado != "agarrada", 600)
	bien(j.josefa.viva(), "se lo sacan de encima")

## El perro cuando no pasa nada: Tomero va y viene, corre y se queda parado un rato. No salta de un lugar a otro ni se pierde.
func _pasea() -> void:
	var p := j.partida
	await _desde(Cap5.CALLE, 13, SOLOS)
	for e in (j.planta as Calle).enemigos:
		e.modo = "nada"
		e.visible = false
		e.zona = "nada"
	var q := j.perro
	for c: Dictionary in j.planta.tesoros(): # lo que encuentra se prueba en companero
		q._mostrados[c.clave] = true
	var de := j.josefa.centro()
	var modos := {}
	var planes := {}
	var vistas := {}
	var salto := 0.0
	var brusco := 0.0
	var lejos := 0.0
	var hondo := Vector2(99, -99)
	var ronda := Vector2.ZERO ## cuánto se fue para cada lado de Tomero mientras daba vueltas
	var x := q.x
	var v := 0.0
	var t := 0
	for tramo: Array in [[0.7, 420], [0.0, 1500], [-0.7, 420], [0.95, 300], [0.0, 300], [-0.95, 420], [0.7, 420], [0.0, 1500]]:
		palanca(Vector2(tramo[0], 0) if tramo[0] != 0.0 else Vector2.ZERO)
		for i: int in tramo[1]:
			if i % 200 == 0 and tramo[0] != 0.0 and absf(j.josefa.centro() - de) > 900.0:
				break
			await espera(1)
			t += 1
			var ahora := q.x - x
			salto = maxf(salto, absf(ahora))
			brusco = maxf(brusco, absf(ahora - v))
			v = ahora
			x = q.x
			modos[q.modo] = true
			planes[q._plan] = true
			vistas[q._vista()] = true
			lejos = maxf(lejos, absf(q.x - j.josefa.centro()))
			hondo = Vector2(minf(hondo.x, q._h), maxf(hondo.y, q._h))
			if q._plan == "vuelta":
				ronda = Vector2(minf(ronda.x, q.x - j.josefa.centro()), maxf(ronda.y, q.x - j.josefa.centro()))
		palanca(Vector2.ZERO)
	bien(salto < 4.2, "nunca avanza de golpe (lo más, %.1f px por cuadro; cambia hasta %.1f)" % [salto, brusco])
	bien(lejos < 300.0, "no se pierde (se alejó hasta %.0f)" % lejos)
	bien(ronda.x < -20.0 and ronda.y > 20.0 and hondo.x < -4.0 and hondo.y > 6.0, "da vueltas alrededor: de %.0f a %.0f, y de %.0f a %.0f de hondo" % [ronda.x, ronda.y, hondo.x, hondo.y])
	for m: String in ["camina", "trota", "corre", "quieto", "sentado"]:
		bien(modos.has(m), "hace: " + m)
	for m: String in ["f", "b", "tf", "tb"]:
		bien(vistas.has(m), "se lo ve doblar: " + m)
	print("  en %d s se le antojó %s, y se lo vio %s" % [t / 60, planes.keys(), modos.keys()])

## Toca el botón del perro, que tiene que decir eso.
func _manda(que: String) -> void:
	await _hasta(func() -> bool: return h.al_perro == que, 400)
	bien(h.al_perro == que, "el botón del perro dice %s (dice '%s')" % [que, h.al_perro])
	await toca(h._perro_c())

func _llama_a(z: Poseido, x: float) -> void:
	z.volver(true)
	z.entre = Vector2(-3400, 6380)
	z.visible = true
	z.x = x
	z.hondo = 0.0
	z.despertar()

## Lo que piensa el perro, y si hace caso.
func _companero() -> void:
	var p := j.partida
	await _desde(Cap5.CALLE, 13, SOLOS.merged({"botiquines": 0}, true))
	var calle := j.planta as Calle
	var q := j.perro
	var todos := {}
	for e in calle.enemigos:
		if e.zona != "piso":
			continue
		e.modo = "nada"
		e.visible = false
		if e.get_meta("tanda") in ["plaza", "mercado"] and not todos.has(e.tipo):
			todos[e.tipo] = e
	print("— encuentra cosas —")
	await ir(2080)
	var ok: bool = await _hasta(func() -> bool: return p.visto.get("cavoc5Chapita", false), 1500)
	bien(ok, "encuentra solo lo que hay entre las bolsas, y escarba")
	await usa(1998, "BOLSAS")
	await espera(10)
	bien(h.hablando() and h._dialogo[-1].text == "Dice Moro.", "la chapita tiene el nombre que le pusieron")
	await lee()
	await espera(30)
	var antes := p.confianza
	bien(antes > 0.2, "toma confianza al encontrar algo juntos (%.2f)" % antes)
	print("— hace caso —")
	q.aguante = 1
	q._plan = ""
	q._antojo = 99.0
	q._mimo = 0.0
	await _manda("MIMO")
	await _hasta(func() -> bool: return j.josefa.estado == "acaricia", 200)
	bien(j.josefa.estado == "acaricia", "Tomero se agacha a acariciarlo")
	await _hasta(func() -> bool: return j.josefa.estado != "acaricia", 400)
	bien(p.confianza > antes + 0.1 and q.aguante == Perro.AGUANTA, "acariciarlo le da confianza y lo cura (%.2f)" % p.confianza)
	await ir(2900)
	await _manda("BUSCÁ")
	ok = await _hasta(func() -> bool: return q._plan == "muestra", 200)
	bien(ok, "busca cuando se lo piden (%s)" % q._busca.get("clave", "nada"))
	await _hasta(func() -> bool: return q._cavo > 0.5, 500)
	bien(q._cavo > 0.5, "y lo señala: " + q.modo)
	await _manda("VENÍ")
	await _hasta(func() -> bool: return absf(q.x - j.josefa.centro()) < 45.0, 400)
	bien(absf(q.x - j.josefa.centro()) < 45.0, "viene cuando lo llaman")
	print("— pelea con cabeza —")
	var c := j.josefa.centro()
	q._descansa = 99.0
	j.josefa.mirando = 1
	_llama_a(todos.poseido, c + 130.0)
	_llama_a(todos.mujer, c - 160.0)
	await espera(4)
	bien(q._a_quien() == todos.poseido, "la orden de atacar va para donde mira Tomero")
	await _manda("ATACÁ")
	await _hasta(func() -> bool: return q.presa != null, 100)
	bien(q.presa == todos.poseido, "ataca al que le señalan")
	await _hasta(func() -> bool: return q.presa == null, 900)
	p.vida = 6.0
	todos.poseido.modo = "nada"
	todos.mujer.modo = "nada"
	await _hasta(func() -> bool: return j.josefa.estado == "quieto", 300)
	c = j.josefa.centro()
	j.josefa.mirando = 1
	_llama_a(todos.mujer, c)
	todos.mujer.x = c - 150.0
	_llama_a(todos.gordo, c + 90.0)
	q.presa = null
	q._elige()
	bien(q.presa == todos.mujer, "elige al que viene por la espalda antes que al que Tomero ve")
	q._suelta()
	q.aguante = 0
	q._descansa = 0.0
	todos.mujer.modo = "nada"
	todos.gordo.x = c + 170.0
	todos.gordo.modo = "sigue"
	await espera(170)
	bien(q.presa == null and q.x < j.josefa.centro(), "rengo no ataca solo: se queda atrás de Tomero")
	await _hasta(func() -> bool: return j.josefa.estado == "agarrada", 1500)
	bien(j.josefa.estado == "agarrada", "el gordo agarra a Tomero")
	p.vida = 6.0
	ok = await _hasta(func() -> bool: return q._hace == "tiene" and q.presa == todos.gordo, 900)
	bien(ok, "pero si agarran a Tomero va igual")
	await _hasta(func() -> bool: return j.josefa.estado != "agarrada", 600)
	bien(j.josefa.viva(), "y se lo saca de encima")
	await _hasta(func() -> bool: return j.josefa.estado == "quieto", 200)
	todos.gordo.zona = "nada"
	q._suelta()
	q.aguante = 3
	q._lo_voltean(-1)
	bien(q.aguante == 2 and q.modo == "cae", "lo pueden voltear")
	await espera(120)
	bien(q.modo != "cae", "y se para")
	print("— avisa —")
	q._descansa = 99.0
	q._antojo = 99.0
	q._plan = ""
	q._avisados.clear()
	sonaron.clear()
	await _hasta(func() -> bool: return absf(q.x - j.josefa.centro()) < 45.0, 400)
	_llama_a(todos.poseido, j.josefa.centro() + 350.0)
	todos.poseido.ve = 900.0
	await _hasta(func() -> bool: return q.modo == "alerta", 200)
	bien(q.modo == "alerta" and "perro-grune" in sonaron and q.cara == 1, "avisa del que viene antes de que se vea")
