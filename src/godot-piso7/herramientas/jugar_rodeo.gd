extends "res://herramientas/jugar_cap5.gd"
## Juega la pelea contra varios de la calle (scripts/rodeo.gd) con toques simulados, y mide qué tan difícil es:
##   godot --headless --path . --fixed-fps 60 -s herramientas/jugar_rodeo.gd -- reglas | prueba | caidas | tiros | piernas | loco | antes | piensa | distraido | empuja | quieto [cuántas veces] [semilla]
##   loco: pega sin parar. antes: lo mismo, con la pelea de siempre. empuja: empuja sin parar y pisa. piensa: empuja a uno contra otro y pisa. distraido: piensa, pero llega tarde a la mitad. quieto: no se defiende.
const SOLO := {"fal": false, "cartuchos": 0, "con_escopeta": false, "visto": {"c5Pelea": true}}

func _corre() -> void:
	await espera(20)
	var a := OS.get_cmdline_user_args()
	if a[0] == "reglas":
		await _reglas()
	elif a[0] == "prueba":
		await _prueba()
	elif a[0] == "caidas":
		await _caidas()
	elif a[0] == "piernas":
		await _piernas()
	elif a[0] == "tiros":
		await _tiros()
	else:
		seed(int(a[2]) if a.size() > 2 else 1)
		var veces := int(a[1]) if a.size() > 1 else 3
		for i in veces:
			await _una(a[0])
	_fin()

func _pone(quienes: Array) -> Array[Poseido]:
	var calle := j.planta as Calle
	var van: Array[Poseido] = []
	for e in calle.enemigos:
		e.modo = "nada"
		e.visible = false
	for q: Array in quienes:
		for e in calle.enemigos:
			if e.tipo == q[0] and e.zona == "piso" and e not in van and not e.get_meta("solo_a_ellos", false):
				_llama_a(e as Poseido, j.josefa.centro() + float(q[1]))
				van.append(e as Poseido)
				break
	return van

func _suelten() -> void:
	if j.josefa.estado == "agarrada":
		j._tiene.suelta()
		j.se_solto()
		j.josefa.agarre = null
		j.josefa.estado = "quieto"

func _reglas() -> void:
	var t := j.tomero
	await _desde(Cap5.CALLE, 12, SOLO)
	var calle := j.planta as Calle
	calle.prueba = PruebaPelea.new(calle) # solo: los que lo acompañan desde el PR 115 le tiran a los que ponemos acá
	calle.prueba._falta = INF
	calle.prueba.vacia()
	t.px = 1700.0
	await espera(30)
	print("— no se cansa —")
	_pone([])
	for i in 420:
		if i % 8 == 0:
			dedo(1, h._accion_c(), i % 16 == 0)
		await espera(1)
	dedo(1, h._accion_c(), false)
	bien(calle.rodeo.activo and t.aliento == 1.0, "pega siete segundos seguidos y no se cansa")
	print("— las piñas no lo frenan —")
	var uno := _pone([["poseido", 26.0]])[0]
	await espera(3)
	uno.vida = 9
	uno._a("ataca")
	await espera(8)
	uno.herir(1, Vector2(uno.x, Datos.PISO - 30.0), 1)
	bien(uno.modo == "ataca" and uno.vida < 9, "cuando ya se tiró, una piña lo lastima y no lo frena (%s)" % uno.modo)
	uno.empujar(1, j.ajustes.empujon)
	bien(uno.modo == "caido", "un empujón sí: lo voltea (%s)" % uno.modo)
	_suelten()
	await espera(30)
	print("— uno contra otro —")
	var z := _pone([["poseido", 30.0], ["mujer", 56.0]])
	await espera(6)
	palanca(Vector2(0.4, 0))
	await toca(h._empuja_c())
	palanca(Vector2.ZERO)
	await espera(24)
	bien(z[0].modo == "caido" and z[1].modo == "caido", "empujar a uno contra otro voltea a los dos (%s, %s)" % [z[0].modo, z[1].modo])
	await espera(60 * 5)
	bien(z.all(func(q: Poseido) -> bool: return q.vivo() and q.modo not in ["caido", "parando"]), "y se levantan (%s, %s)" % [z[0].modo, z[1].modo])
	print("— pisar —")
	_suelten()
	j.partida.vida = 6.0
	z = _pone([["poseido", 26.0]])
	await espera(3)
	z[0].tumba(1, 0.0)
	while not z[0].pisable(): # según cómo cae, tarda más o menos en quedar acostado
		await espera(1)
	await espera(3)
	bien(h.puede == "PISAR", "al que está en el piso se lo puede pisar (dice '%s')" % h.puede)
	await toca(h._accion_c())
	await espera(70)
	bien(not z[0].vivo(), "y no se levanta más")
	print("— por la espalda —")
	await espera(120)
	j.partida.vida = 6.0
	t.mirando = 1
	z = _pone([["poseido", 60.0], ["gordo", 90.0], ["poseido", 110.0]])
	var lados := {}
	var sujeto := false
	var mordio := false
	for i in 60 * 20:
		for q in z:
			lados[signi(int(q.x - t.centro()))] = true
		if t.estado == "agarrada" and t.agarre.ficha.el == "sujeta":
			sujeto = true
			for k in 200:
				await espera(1)
				j.partida.vida = 6.0
				mordio = mordio or calle.rodeo.aprovechados > 0
			break
		_suelten()
		j.partida.vida = 6.0
		z[0].vida = 9
		z[0]._sin_agarrar = 9.0 # el de adelante solo pega, y él no se da vuelta: acá se mira al de atrás
		t.mirando = 1
		if i % 30 < 2: # ocupado con el de adelante: ahí es cuando el de atrás se anima
			dedo(1, h._accion_c(), i % 30 == 0)
		await espera(1)
		if "dbg" in OS.get_cmdline_user_args() and i % 60 == 0:
			print(z.map(func(q: Poseido) -> String: return "%s %.0f h%.0f l%d r%s t%s" % [q.modo, q.x - t.centro(), q.hondo, q.lado, q.rodea, q.tuyo]), t.estado, calle.rodeo.todos.size())
	dedo(1, h._accion_c(), false)
	bien(lados.has(1) and lados.has(-1), "se reparten a los dos lados")
	bien(sujeto and mordio, "uno lo agarra de atrás y otro aprovecha")
	for i in 40:
		if t.estado != "agarrada":
			break
		palanca(Vector2(0.9 if i % 2 else -0.9, 0))
		await espera(9)
	palanca(Vector2.ZERO)
	bien(t.estado != "agarrada", "se lo saca sacudiéndose")

## La prueba de la pelea (`-- pelea`): caer y volver sigue siendo Tomero solo contra tres.
func _prueba() -> void:
	j._prueba_de_pelea()
	await espera(90)
	var calle := j.planta as Calle
	var solo := func() -> bool: return calle.prueba.van.size() == 3 and not calle._grupo().any(func(g: Peleador) -> bool: return g.visible) and absf(j.tomero.centro() - PruebaPelea.X) < 40.0
	bien(solo.call(), "empieza solo, contra tres")
	j.partida.vida = 0.5
	j.tomero.herir(1, j.tomero.centro() + 10.0)
	await espera(120)
	bien(j.partida.vidas == 2, "cae (le quedan %d vidas)" % j.partida.vidas)
	for i in 20:
		await toca(h._accion_c())
		await espera(10)
		if j.partida.vida > 1.0:
			break
	await espera(90)
	bien(solo.call() and not j.partida.barreta, "y vuelve al mismo lugar, solo, contra los tres de esa vuelta (%d, x %.0f)" % [calle.prueba.van.size(), j.tomero.centro()])

## Los zombies caen y se mueren de distintas formas, y ninguna sale dos veces cerca.
func _caidas() -> void:
	seed(7)
	await _desde(Cap5.CALLE, 12, SOLO)
	var calle := j.planta as Calle
	calle.prueba = PruebaPelea.new(calle)
	calle.prueba._falta = INF
	calle.prueba.vacia()
	j.tomero.px = 1980.0
	await espera(30)
	var como := {}
	var ultimas: Array[String] = []
	var repite := 0
	for i in 60:
		var z := _pone([[["poseido", "mujer", "gordo"][i % 3], 110.0], ["poseido", 200.0]])[0]
		await espera(2)
		z.cara = -1 if i % 4 else 1 # uno de cada cuatro, de espaldas
		z.golpe_de = "pjab"
		var clase: String = ["empujón", "piña", "patada"][int(i / 3.0) % 3]
		if clase == "empujón":
			z.tumba(1, 30.0)
		else:
			z.herir(99, Vector2(z.x, Datos.PISO - 24.0), 1, clase == "patada")
		var c := z._caida
		repite += int(c in ultimas)
		ultimas = [ultimas[-1] if not ultimas.is_empty() else "", c]
		como[clase] = como.get(clase, {})
		como[clase][c] = como[clase].get(c, 0) + 1
		await espera(130) # hasta el piso, y a algunos les da para pararse
		if i < 9 and clase == "empujón":
			await espera(240)
			bien(z.modo in ["camina", "quieto", "ataca"] and z.cara == -1, "después de '%s' se para y lo mira (%s)" % [c, z.modo])
			_suelten()
			j.partida.vida = 6.0
	print("  ", como)
	bien(repite <= 4, "casi nunca se repite una de las dos últimas (%d de 60)" % repite)

## Los tiros, apuntando con la palanca: a la cabeza que se ve la revienta, a las piernas les saca una, y al cuerpo ninguna de las dos.
func _tiros() -> void:
	j.ajustes.pelea_3d = "dibujada" not in OS.get_cmdline_user_args()
	await _desde(Cap5.CALLE, 12, SOLO)
	var calle := j.planta as Calle
	calle.prueba = PruebaPelea.new(calle)
	calle.prueba._falta = INF
	calle.prueba.vacia()
	var t := j.tomero
	t.px = 1980.0
	await espera(30)
	for arma: String in ["FAL", "escopeta", "recortada"]:
		for donde: String in ["cabeza", "cuerpo", "piernas"]:
			var va := {}
			for i in 9:
				_suelten()
				j.partida.de_dic({"vida": 6.0, "vidas": 3, "mochila": true, "fal": arma == "FAL", "con_fal": arma == "FAL", "balas_fal": 12, "escopeta": true, "recortada": arma == "recortada", "con_escopeta": arma != "FAL", "cartuchos": 8, "c5": 12, "visto": {"c5Pelea": true}})
				t.mirando = 1
				var z := _pone([[["poseido", "mujer", "gordo"][i % 3], 95.0]])[0]
				z.vida = 9
				dedo(1, h._accion_c(), true)
				await espera(2)
				var lejos := z.x - t.boca().x
				var alto := {"cabeza": 33.0 if j.ajustes.pelea_3d else 41.0, "cuerpo": 25.0, "piernas": 9.0}[donde] as float
				var ang := atan2(alto - (Datos.PISO - t.boca().y), lejos)
				for k in 20: # va corrigiendo, como el que mira la línea del arma
					var dif := tan(ang) * 2.0
					palanca(Vector2(0.45, -clampf(dif, -1.0, 1.0) * 0.45) if absf(ang) > 0.02 else Vector2.ZERO)
					await espera(1)
					z.x = t.centro() + 95.0
					z._a("camina") if z.modo == "ataca" else null
				t.angulo = atan2(alto - (Datos.PISO - t.boca().y), z.x - t.boca().x)
				palanca(Vector2.ZERO)
				dedo(1, h._accion_c(), false)
				await espera(4)
				var que := "revienta" if not z.vivo() and z._muerte == "sincabeza" else "sin pierna" if z.piernas < 2 else "muere" if not z.vivo() else "herido" if z.vida < 9 else "nada"
				va[que] = va.get(que, 0) + 1
				await espera(70)
			var debe: String = {"cabeza": "revienta", "piernas": "sin pierna"}.get(donde, "")
			bien(va.get(debe, 0) >= 8 if debe != "" else not va.has("revienta") and not va.has("sin pierna"), "%s, a %s (sale a %.0f del piso): %s" % [arma, donde, Datos.PISO - t.boca().y, va])

## Al que le falta una pierna, o las dos, todo lo que le puede pasar se ve con los cuerpos en 3D, y sigue siendo igual de peligroso.
func _piernas() -> void:
	seed(5)
	await _desde(Cap5.CALLE, 12, SOLO)
	var calle := j.planta as Calle
	calle.prueba = PruebaPelea.new(calle)
	calle.prueba._falta = INF
	calle.prueba.vacia()
	var t := j.tomero
	t.px = 1980.0
	await espera(30)
	for quedan: int in [1, 0]:
		var con: String = "con una pierna" if quedan else "sin piernas"
		var otros := {} # lo que se dibujó con otra cosa
		var vio := {}
		var mira := func(z: Poseido, n: int, hasta := Callable()) -> void:
			for i in n:
				await espera(1)
				if z.visible:
					var k := z._clave_3d()
					if not k.begins_with("%s_n_%s%d" % [z.tipo, "sc_" if z.modo == "muere" and z._muerte == "sincabeza" else "", quedan]):
						otros[z.modo + " " + k] = true
					vio[k.get_slice("_", 3 if "_sc_" in k else 2)] = true
				if hasta.is_valid() and hasta.call():
					return
		for q: String in ["poseido", "mujer", "gordo"]:
			var nuevo := func() -> Poseido:
				_suelten()
				j.partida.vida = 6.0
				var z := _pone([[q, 120.0]])[0]
				z.vida = 9
				for i in 2 - quedan:
					z.herir(1, Vector2(z.x, Datos.PISO - 8.0), 1, false, true)
				return z
			var z: Poseido = nuevo.call()
			await mira.call(z, 60)
			var de := z.x
			await mira.call(z, 240)
			var debe: float = z.ficha.anda * (0.6 if quedan else 0.45) * z.prisa * 4.0
			bien(z.piernas == quedan and absf(de - z.x - debe) < debe * 0.3 + 2.0, "%s %s avanza %.0f en 4 s (antes, %.0f)" % [q, con, de - z.x, debe])
			z.x = t.centro() + 24.0
			await mira.call(z, 400, func() -> bool: return j.partida.vida < 6.0)
			bien(j.partida.vida < 6.0, "%s %s le pega" % [q, con])
			z = nuevo.call()
			await mira.call(z, 60)
			z.golpe_de = "pjab"
			z.herir(1, Vector2(z.x, Datos.PISO - 24.0), 1)
			await mira.call(z, 40)
			z.empujar(1, j.ajustes.empujon)
			await mira.call(z, 120)
			bien(z.modo in ["camina", "quieto", "ataca"], "%s %s se repone del empujón (%s)" % [q, con, z.modo])
			if quedan:
				for i in 6:
					z.cara = 1 if i % 3 == 0 else -1
					z.tumba(1, 30.0)
					await mira.call(z, 400, func() -> bool: return z.modo == "camina")
				bien(z.modo == "camina" and z.piernas == 1, "%s %s cae seis veces y se para" % [q, con])
			for i in 8:
				z = nuevo.call()
				await mira.call(z, 50 if i % 2 else 5)
				if i > 4 and quedan:
					z.herir(1, Vector2(z.x, Datos.PISO - 36.0), -1 if i == 6 else 1, false, true)
				else:
					z.herir(99, Vector2(z.x, Datos.PISO - (24.0 if quedan else 8.0)), -1 if i % 4 == 3 else 1, i % 3 == 1)
				bien(not z.vivo() and (z._muerte == "sincabeza") == (i > 4 and quedan == 1), "%s %s muere (%s, %s)" % [q, con, z._muerte, z._caida]) if i > 4 else null
				await mira.call(z, 300, func() -> bool: return z.modo == "nada")
				if z.modo != "nada":
					bien(false, "%s %s no se deshace" % [q, con])
		print("  ", vio.keys())
		bien(otros.is_empty(), "%s, siempre con los cuerpos en 3D %s" % [con, otros.keys()])

## Una pelea entera desde el principio hasta el perro, o hasta caer.
func _una(como: String) -> void:
	await _desde(Cap5.CALLE, 12, SOLO)
	var calle := j.planta as Calle
	calle.rodeo.anda = como != "antes" # con la pelea de siempre, para comparar
	var t := j.tomero
	t.px = 1740.0
	var t0 := reloj
	var antes := calle.rodeo.choques
	var vol := calle.rodeo.volteados
	var agarres := {}
	var estaba := ""
	var atras := 0.0
	while j.partida.vidas == 3 and calle._escena < 0.0 and reloj - t0 < 60 * 150:
		await espera(1)
		if "dbg" in OS.get_cmdline_user_args() and (reloj - t0) % 5 == 0:
			print("  — ", (reloj - t0) / 60.0, " ", t.estado, " cara", t.mirando, " x", int(t.centro()), " v", j.partida.vida, " ", calle.rodeo.todos.map(func(q: Poseido) -> String: return "%s:%s %.1f d%d v%d%s%s" % [q.name, q.modo, q.t, int(q.x - t.centro()), q.vida, "*" if q.tuyo else "", " h%d" % q.hondo if q.hondo > 0 else ""]))
		if t.estado != estaba:
			if t.estado == "agarrada":
				agarres[t.agarre.ficha.el] = agarres.get(t.agarre.ficha.el, 0) + 1
			estaba = t.estado
		if h.hablando():
			await lee()
			continue
		if h._dedo_accion >= 0 and reloj % 4 == 0:
			dedo(1, h._accion_c(), false)
		if t.estado == "agarrada": # se resiste como cualquiera: un cambio de lado cada 0,2 s, o cinco toques por segundo
			if como == "quieto":
				continue
			if h.forcejeo == "lados":
				palanca(Vector2(0.9 if reloj % 24 < 12 else -0.9, 0))
			elif reloj % 12 == 0:
				dedo(1, h._accion_c(), true)
			continue
		var l: Array[Poseido] = calle.rodeo.todos
		if como == "antes":
			l = []
			for e in j.rivales():
				if e.vivo() and e.alerta(t.centro()):
					l.append(e as Poseido)
			l.sort_custom(func(a: Poseido, b: Poseido) -> bool: return absf(a.x - t.centro()) < absf(b.x - t.centro()))
		var parados := l.filter(func(q: Poseido) -> bool: return q.modo not in ["caido", "parando"] and q.hondo < 12.0)
		if parados.is_empty() and l.is_empty() or como == "quieto":
			palanca(Vector2(0.95, 0))
			continue
		if como in ["piensa", "distraido"] and reloj % 9 == 0 and t.estado not in ["empuja", "pisa"]: # lo ve venir y lo empuja, si llega a tiempo
			var viene := parados.filter(func(q: Poseido) -> bool: return q.modo == "ataca" and q.t > (0.1 if como == "piensa" else 0.3) and (como == "piensa" or hash([q.name, int((reloj - q.t * 60.0) / 20.0)]) % 2 == 0))
			if not viene.is_empty():
				palanca(Vector2(signf(viene[0].x - t.centro()) * 0.5, 0))
				await espera(1)
				await toca(h._empuja_c())
				palanca(Vector2.ZERO)
				continue
		if reloj % 14 != 0: # nadie reacciona en cada cuadro
			continue
		var z: Poseido = parados[0] if not parados.is_empty() else l[0]
		var d := z.x - t.centro()
		if como == "empuja":
			palanca(Vector2(signf(d) * (0.6 if absf(d) > 34.0 else 0.0), 0))
			await toca(h._accion_c() if h.puede == "PISAR" else h._empuja_c())
			continue
		if como in ["loco", "antes"]:
			palanca(Vector2(signf(d) * (0.95 if absf(d) > 34.0 else 0.0), 0))
			dedo(1, h._accion_c(), true)
			continue
		if h.puede == "PISAR" and not parados.any(func(q: Poseido) -> bool: return q.tuyo):
			palanca(Vector2.ZERO)
			dedo(1, h._accion_c(), true)
			continue
		var fila := parados.filter(func(q: Poseido) -> bool: return (q.x - z.x) * d > 0.0 and absf(q.x - z.x) < 34.0)
		if absf(d) < 32.0 and not fila.is_empty():
			palanca(Vector2(signf(d) * 0.5, 0))
			await espera(2)
			await toca(h._empuja_c())
			palanca(Vector2.ZERO)
		elif absf(d) < 34.0 and z._pinias > 0 and como in ["piensa", "distraido"]: # una piña y un empujón, antes de que se tire
			palanca(Vector2(signf(d) * 0.5, 0))
			await espera(2)
			await toca(h._empuja_c())
			palanca(Vector2.ZERO)
		elif absf(d) < 34.0:
			palanca(Vector2.ZERO)
			dedo(1, h._accion_c(), true)
		else:
			palanca(Vector2(signf(d) * 0.6, 0))
	palanca(Vector2.ZERO)
	dedo(1, h._accion_c(), false)
	var quedan := calle.enemigos.filter(func(e: Enemigo) -> bool: return e.vivo() and e.get_meta("tanda") in ["pelea", "perro"] or e.vivo() and String(e.name).begins_with("solo") and e.x < 2700.0).size()
	print("  %-7s %s en %3.0f s: %d corazones, quedan %d de 8, %d choques, %d volteados, agarres %s" % [como, "GANA" if calle._escena >= 0.0 else "cae ", (reloj - t0) / 60.0, j.partida.vida, quedan, calle.rodeo.choques - antes, calle.rodeo.volteados - vol, agarres])
	await espera(30)
