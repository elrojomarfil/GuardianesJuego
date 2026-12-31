extends "res://herramientas/jugar_cap5.gd"
## Juega el Tunuyán de costado, el de antes (?costado), con toques simulados, por partes. El de ahora lo prueban jugar_iso.gd y iso/herramientas/probar.gd.
##   godot --headless --path . --fixed-fps 60 -s herramientas/jugar_tunuyan.gd -- caballo8 | vuelve8 | campo8 | directo8 | manada8 | parado8 | tarde8 | nada8 | noche8 | quieto8 | alba8 | guarda8 | menu8
const BAJA := {"vida": 6.0, "vidas": 3, "escopeta": true, "con_escopeta": true, "mochila": true, "mapa": true, "cartuchos": 8, "botiquines": 1}

func _capitulo() -> int:
	return Paquetes.TUNUYAN_DE_COSTADO

func _corre() -> void:
	await espera(20)
	j.costado = true
	match OS.get_cmdline_user_args()[0]:
		"caballo8": await _el_caballo()
		"vuelve8": await _va_y_viene()
		"campo8": await _el_campo()
		"directo8": await _directo()
		"manada8": await _la_manada()
		"parado8": await _parado()
		"tarde8": await _tarde()
		"nada8": await _nada()
		"noche8": await _noche()
		"quieto8": await _quieto()
		"alba8": await _el_alba()
		"guarda8": await _guarda()
		"menu8": await _menu()
	print("  corazones %d, vidas %d, cartuchos %d" % [j.partida.vida, j.partida.vidas, j.partida.cartuchos])
	_fin()

func _parte(piso: int, momento: int, mas := {}) -> void:
	j.partida.de_cero()
	j.partida.de_dic(BAJA.merged(mas, true).merged({"c8": momento}, true))
	j._al_cap5(piso)
	await espera(50)

func _el_caballo() -> void:
	var p := j.partida
	j._anota({"cartuchos": 9, "botiquines": 2, "campera": true})
	j.empezar_capitulo(Tunuyan.CAPITULO)
	await _hasta(func() -> bool: return h.capitulo_t >= 0.0, 400)
	bien(h.capitulo_t >= 0.0, "sale el título")
	await espera(100)
	await toca(Vector2(190, 120))
	await oye("tuBaja")
	bien(p.escopeta and p.cartuchos == 9 and p.botiquines == 2 and p.campera, "baja con lo que traía en la avioneta")
	await usa(330, "MIRAR", "tuVaca")
	await usa(486, "MIRAR", "tuOveja")
	var u := j.planta as Pueblo
	var x0 := u.caballo.x
	palanca(Vector2(1, 0))
	await espera(50)
	palanca(Vector2.ZERO)
	await espera(120)
	bien(absf(u.caballo.x - x0) > 40.0 and h.cartel != "MONTAR", "si le corre, el caballo se aparta (de %.0f a %.0f)" % [x0, u.caballo.x])
	for i in 40: # y caminando, espera
		if h.hablando():
			break
		palanca(Vector2(0.6 * signf(u.caballo.x - j.josefa.centro()), 0))
		await espera(12)
	palanca(Vector2.ZERO)
	await oye("tuCaballo")
	bien(p.hecho.get("tuCaballo", false), "caminando, se deja")
	await espera(40)
	await usa(u.caballo.x, "MONTAR")
	await espera(20)
	bien(u._monta and h._tutorial and h._tarjeta[0] == "A CABALLO", "monta, y sale la tarjeta")
	await espera(50)
	await toca(Vector2(190, 120))
	await espera(20)
	bien(not h.vuelo.is_empty() and h.vuelo.manda and h.con_controles(), "con la palanca y el botón a la vista")

## El control del caballo: paso, trote y galope según la palanca, se para solo, frena, gira para los dos lados, salta y se levanta de manos.
func _va_y_viene() -> void:
	await _parte(Tunuyan.PUEBLO, 1)
	var u := j.planta as Pueblo
	var c := j.ajustes
	for q in u._van: # sin nadie en el camino
		q.x = -5000.0
	u._estorbos.clear()
	var vistos := {}
	var mira := func(n: int) -> void:
		for i in n:
			vistos[u.caballo.haciendo] = true
			await espera(1)
	for q: Array in [[0.3, c.caballo_paso, "mcamina"], [0.55, c.caballo_trote, "mtrota"], [1.0, c.caballo_max, "mgalopa"]]:
		palanca(Vector2(q[0], 0))
		await mira.call(120)
		bien(absf(u._v - q[1]) < 1.0 and u.caballo.haciendo == q[2], "con la palanca a %.2f va a %.0f, %s" % [q[0], u._v, u.caballo.haciendo])
	palanca(Vector2.ZERO)
	var t := 0
	while u._v > 0.0 and t < 400:
		t += 1
		await mira.call(1)
	bien(t > 60 and t < 220, "si se la suelta, se para solo en %.1f s" % (t / 60.0))
	await mira.call(1000)
	bien(["magacha", "mcabecea", "mmira"].filter(func(k: String) -> bool: return vistos.has(k)).size() >= 2, "parado, hace cosas de caballo")
	palanca(Vector2(1, 0))
	await mira.call(130)
	var x := u._x
	palanca(Vector2(-1, 0))
	await mira.call(10)
	bien(u.caballo.haciendo == "mfrena" and "relincho" in sonaron, "para el otro lado, frena y relincha")
	bien(["casco-camina", "casco-trota", "casco-galopa", "bufido"].all(func(k: String) -> bool: return k in sonaron), "cada paso con su sonido, y quieto resopla")
	await mira.call(170)
	bien(vistos.has("mgira") and u._cara == -1 and u._x < x and u._v > 200.0 and u.foco() < u._x, "gira y vuelve al galope, y la cámara mira para allá")
	palanca(Vector2(1, 0))
	await mira.call(150)
	bien(vistos.has("mgiratras") and u._cara == 1 and u._v > 150.0, "y otra vez para adelante, por el otro lado del círculo")
	palanca(Vector2.ZERO)
	await espera(240)
	await toca(h._salto_c())
	await mira.call(20)
	bien(u._alza >= 0.0 and u.caballo.haciendo == "mencabrita", "parado, se levanta de manos")
	await espera(60)
	u._van[0].x = u._x + 40.0
	u._van[0].z = u._z
	await toca(h._salto_c())
	await espera(60)
	bien(u._van[0].modo == "vuela", "y voltea al que tiene adelante")
	j.partida.vida = c.vida # mientras se levantaba, lo pudo morder
	# a lo ancho del camino: para arriba se va al fondo, para abajo vuelve, y lo tirado lo esquiva solo
	palanca(Vector2(0, -1))
	await mira.call(200)
	bien(u._z > 50.0 and u._y <= 0.0 and u.caballo.hondo == u._z, "para arriba se va para el fondo, sin saltar (%.0f)" % u._z)
	palanca(Vector2(0, 1))
	await mira.call(260)
	bien(u._z == Pueblo.CERCA, "y para abajo, para acá (%.0f)" % u._z)
	u._estorbos.append({"x": u._x + 420.0, "que": "carro", "largo": 40.0, "desde": 30.0})
	u._z = 60.0
	var cerca := 99.0
	palanca(Vector2(1, 0))
	for i in 200:
		await espera(1)
		if absf(u._x - u._estorbos[0].x) < 40.0:
			cerca = minf(cerca, 30.0 - u._z)
	bien(cerca > 0.0 and cerca < 99.0 and u._v > 200.0, "al galope esquiva el carro sin frenar (le pasa a %.0f)" % cerca)
	palanca(Vector2(-1, 0))
	await espera(1500)
	bien(u._x == Pueblo.DESDE and j.partida.vida == c.vida, "para atrás llega hasta la avioneta, sin un rasguño (%.0f, %d)" % [u._x, j.partida.vida])
	palanca(Vector2(1, 0))
	await espera(200)
	palanca(Vector2.ZERO)
	await espera(240)
	var donde := u._x
	await toca(h._arma_c())
	await espera(20)
	bien(not u._monta and j.josefa.visible and h.vuelo.is_empty() and j.partida.c8 == 1, "se baja donde quiere")
	await ir(donde + 420.0)
	bien(j.josefa.centro() > donde + 400.0 and h.al_perro == "SILBAR", "camina por el campo, y el caballo queda ahí (%.0f)" % (u.caballo.x - donde))
	await toca(h._perro_c())
	await _hasta(func() -> bool: return not u.caballo.yendo() and absf(u.caballo.x - j.josefa.centro()) < 40.0, 400)
	bien("silbido" in sonaron and absf(u.caballo.x - j.josefa.centro()) < 40.0, "le silba y viene")
	await espera(20)
	await usa(u.caballo.x, "MONTAR")
	await espera(30)
	bien(u._monta and not h._tutorial, "y vuelve a montar, sin la tarjeta")

## Va al paso o al galope hasta ahí y se para. z: por qué parte del camino.
func _hasta_ahi(u: Pueblo, x: float, corre: float, z := 0.0) -> void:
	for i in 60 * 120:
		var d := x - u._x
		if j._cayo_t >= 0.0 or absf(d) < 14.0 and u._v < 60.0:
			break
		palanca(Vector2(signf(d) * (corre if absf(d) > 170.0 else 0.3), clampf((u._z - z) * 0.1, -0.7, 0.7)))
		await espera(1)
	palanca(Vector2.ZERO)
	await _hasta(func() -> bool: return u._v <= 0.0, 200)

func _baja_y_usa(u: Pueblo, x: float, que: String, clave: String) -> void:
	await toca(h._arma_c())
	await espera(10)
	bien(not u._monta, "se baja en %.0f" % u._x)
	await usa(x, que, clave)

func _monta_de_nuevo(u: Pueblo) -> void:
	await espera(20)
	await _usa_en(u.caballo, "MONTAR")
	await espera(20)
	bien(u._monta, "monta de nuevo")

func _usa_en(g: Gente, que: String) -> void:
	for i in 6:
		await ir(g.x)
		if h.cartel == que:
			await toca(h._salto_c())
			return
		await espera(30)

## Recorre todo: la ermita, el bebedero, el puesto, el almacén, los cajones, la plaza al paso, la tropilla y la casa.
func _el_campo() -> void:
	var p := j.partida
	await _parte(Tunuyan.PUEBLO, 1, {"vida": 3.0})
	var u := j.planta as Pueblo
	var t0 := reloj
	await _hasta_ahi(u, Pueblo.ERMITA - 26.0, 1.0)
	await _baja_y_usa(u, Pueblo.ERMITA, "MIRAR", "tuErmita")
	bien(p.vida == 5.0, "la botella sana lo cura (%d)" % p.vida)
	await _monta_de_nuevo(u)
	await _hasta_ahi(u, Pueblo.BEBEDERO - 40.0, 0.55, 20.0)
	await _hasta(func() -> bool: return h.hablando(), 300)
	await oye("tuHuele")
	p.vida = j.ajustes.vida
	await _hasta_ahi(u, 2310.0, 0.55)
	bien(u.puestero.haciendo == "agita" and p.hecho.get("tuArriba", false), "el del techo pide ayuda")
	for i in 5: # los pasa por encima, ida y vuelta
		if not u._hay_en_el_puesto():
			break
		var q: Dictionary = u._van.filter(func(o: Dictionary) -> bool: return o.de == "puesto" and o.modo == "camina")[0]
		print("    %d corazones en %.0f" % [p.vida, u._x])
		await _hasta_ahi(u, 2560.0 + (480.0 if i % 2 == 0 else -480.0), 1.0, minf(q.z, 40.0))
	bien(not u._hay_en_el_puesto(), "le saca los de abajo a caballo (%d corazones)" % p.vida)
	await _hasta_ahi(u, u.puestero.x - 26.0, 0.55)
	var antes := p.cartuchos
	await _baja_y_usa(u, u.puestero.x, "HABLAR", "tuPuestero")
	bien(p.cartuchos == antes + j.ajustes.tunuyan_puestero and p.hecho.get("tuManso", false), "le da cartuchos y le dice cómo se llama")
	await _monta_de_nuevo(u)
	p.vida = j.ajustes.vida
	for q in u._van: # los otros no vienen al caso
		if q.de == "":
			q.modo = "muerto"
	await _hasta_ahi(u, Pueblo.ALMACEN - 26.0, 1.0)
	await _baja_y_usa(u, Pueblo.ALMACEN, "GOLPEAR", "tuAlmacen")
	p.vida = 4.0
	await ir(Pueblo.CAJONES)
	await lee() # "Despacio."
	await usa(Pueblo.CAJONES, "REVISAR", "tuCajones")
	bien(p.vida == 5.0, "come algo")
	await toca(h._perro_c())
	await _hasta(func() -> bool: return not u.caballo.yendo() and absf(u.caballo.x - j.josefa.centro()) < 40.0, 400)
	await _monta_de_nuevo(u)
	await _hasta_ahi(u, Pueblo.CARRO - 26.0, 0.3, -20.0)
	bien(not u._vienen and p.vida == 5.0, "al paso, la manada ni se entera (%.2f)" % u._oyen)
	antes = p.cartuchos
	await _baja_y_usa(u, Pueblo.CARRO, "REVISAR", "tuCajones")
	bien(p.cartuchos == antes + j.ajustes.tunuyan_carro and p.botiquines == 2 and not u._vienen, "saca lo del carro delante de la manada")
	await _monta_de_nuevo(u)
	await _hasta_ahi(u, 5400.0, 0.3, -20.0)
	await _hasta_ahi(u, 5950.0, 1.0)
	palanca(Vector2(1, 0))
	await espera(200)
	bien(u._tropilla.any(func(q: Dictionary) -> bool: return q.v > 120.0 and q.dib.haciendo == "galopa"), "la tropilla corre con él")
	await _hasta_ahi(u, Pueblo.PUERTA - 30.0, 1.0)
	bien(Pueblo.LUGARES.all(func(q: Array) -> bool: return u._conoce(q[1])), "encontró todos los lugares, en %d s" % ((reloj - t0) / 60))
	await _baja_y_usa(u, Pueblo.PUERTA, "GOLPEAR", "tuPuerta")
	await espera(120)
	bien(j.planta is Casa and p.c8 == 10, "lo hacen pasar")

## De punta a punta sin mirar nada ni saltar: se puede.
func _directo() -> void:
	var p := j.partida
	await _parte(Tunuyan.PUEBLO, 1)
	var u := j.planta as Pueblo
	var t0 := reloj
	await _hasta_ahi(u, Pueblo.PUERTA - 30.0, 1.0)
	print("    %d s, manada %s" % [(reloj - t0) / 60, u._vienen])
	bien(j._cayo_t < 0.0 and p.vida > 0.0 and u._x > Pueblo.LLEGA, "al galope llega a la casa sin saltar nada, con %d corazones" % p.vida)
	bien("casco-galopa" in sonaron and "grito-lejos" in sonaron, "y al pasar por la plaza al galope lo oyeron")
	await toca(h._arma_c())
	await usa(Pueblo.PUERTA, "GOLPEAR", "tuPuerta")
	await espera(120)
	bien(j.planta is Casa and p.c8 == 10, "lo hacen pasar")

## La manada: un tiro la trae, corriendo se la deja atrás, y si se vuelve sigue ahí.
func _la_manada() -> void:
	await _parte(Tunuyan.PUEBLO, 1)
	var u := j.planta as Pueblo
	for q in u._van:
		if q.de != "manada":
			q.modo = "muerto"
	u._x = 4120.0
	palanca(Vector2(0.3, 0))
	await espera(60)
	bien(not u._vienen, "al paso, no")
	palanca(Vector2.ZERO)
	await toca(h._accion_c())
	await espera(20)
	bien(u._vienen and "grito-lejos" in sonaron, "un tiro, y se vienen")
	palanca(Vector2(-1, 0))
	await _hasta(func() -> bool: return not u._vienen, 60 * 40)
	bien(not u._vienen and u._x > Pueblo.DESDE and u._cara == -1 and j._cayo_t < 0.0, "para el otro lado, los deja atrás en %.0f con %d corazones" % [u._x, j.partida.vida])
	palanca(Vector2.ZERO)
	await espera(260)
	bien(u._van.filter(func(q: Dictionary) -> bool: return q.de == "manada" and q.modo == "camina").all(func(q: Dictionary) -> bool: return not q.vio), "y se quedan por ahí")
	await toca(h._arma_c())
	await espera(20)
	u._oyen = 1.0
	j.josefa.px = u._van.filter(func(q: Dictionary) -> bool: return q.de == "manada" and q.modo == "camina")[0].real.x - 200.0
	await espera(30)
	bien(u._vienen and u.enemigos.filter(func(e: Enemigo) -> bool: return e.visible and e.vio).size() >= 5, "a pie, si lo oyen, vienen todos y pelean de verdad")

## Quieto con la manada encima: lo alcanzan, y sigue desde el último lugar que encontró.
func _parado() -> void:
	var p := j.partida
	await _parte(Tunuyan.PUEBLO, 1)
	var u := j.planta as Pueblo
	u._x = Pueblo.ALMACEN
	await espera(10)
	u._x = 4300.0
	u._oyen = 1.0
	await _hasta(func() -> bool: return j._cayo_t >= 0.0, 60 * 40)
	bien(j._cayo_t >= 0.0, "quieto, lo alcanzan")
	await espera(100)
	await toca(Vector2(190, 120))
	await espera(90)
	bien(p.vidas == 2 and u._monta and u._x > 3700.0 and u._x < 4300.0 and p.vida == j.ajustes.vida and not u._vienen, "y sigue desde el almacén, a caballo (%.0f)" % u._x)

## Va a buscar algo afuera y lo deja adentro.
func _trae(que: String, de: float, cartel: String, deja: float, dice: String) -> void:
	if j.zona == "piso":
		await _usa_igual(Casa.PUERTA, "SALIR")
		await espera(62)
	await _usa_igual(de, cartel)
	await espera(2)
	bien(j.tomero.lleva == "cosa_" + que, "levanta %s" % que)
	await _usa_igual(Casa.AFUERA, "ENTRAR")
	await espera(62)
	await _usa_igual(deja, dice)
	await espera(45)
	await _hasta(func() -> bool: return j.josefa.estado != "hace", 200)
	await lee()

## Como usa(), pero si aparece alguno se defiende.
func _usa_igual(x: float, que: String) -> void:
	for i in 12:
		if j.planta != j.plantas.get(28) or j.partida.c8 != 10:
			return
		var cerca := j.planta.enemigos.filter(func(e: Enemigo) -> bool: return e.vivo() and e.visible and e.zona == j.zona and absf(e.x - j.josefa.centro()) < 110.0)
		if not cerca.is_empty():
			if j.tomero.lleva != "":
				await toca(h._accion_c())
				await espera(4)
			await _pelea_con([String(cerca[0].name)], false)
			await espera(4)
			var c := j.planta as Casa
			if c._suelto != "" and que in ["ENTRAR"]:
				await ir(c._tirada.x)
				await toca(h._salto_c())
				await espera(3)
			continue
		await ir(x)
		if h.cartel == que:
			await toca(h._salto_c())
			return
	bien(false, "no pudo usar %s (dice '%s')" % [que, h.cartel])

func _tarde() -> void:
	var p := j.partida
	j._anota({"caballito": true})
	await _parte(Tunuyan.CASA, 10)
	var c := j.planta as Casa
	await _hasta(func() -> bool: return h.hablando(), 200)
	await oye("tuCaballito")
	bien(dijo("tuTarde"), "y el vecino explica la tarde")
	await espera(50)
	bien(h._tutorial, "sale la tarjeta de la tarde")
	await toca(Vector2(190, 120))
	await usa(Casa.ALMANAQUE, "ALMANAQUE", "tuAlmanaque")
	await _trae("agua", Casa.AGUA, "AGUA", Casa.DEJA.agua, "DEJAR AGUA")
	bien(c.junto().agua == 1 and dijo("tuAgua"), "deja el agua, y no hay que tomar de la canilla")
	await _trae("tablas", Casa.TABLAS, "TABLAS", 560, "CLAVAR")
	bien(c.junto().tapas[1] >= 1, "clava en la cocina")
	await _usa_igual(Casa.PUERTA, "SALIR")
	await espera(62)
	await _usa_igual(Casa.LENA, "LEÑA")
	await espera(3)
	var v := j.josefa.centro()
	palanca(Vector2(-0.95, 0))
	await espera(60)
	palanca(Vector2.ZERO)
	bien(v - j.josefa.centro() > 40.0 and j.josefa.mirando < 0, "cargado va para los dos lados (%.0f)" % (v - j.josefa.centro()))
	await toca(h._accion_c())
	await espera(5)
	bien(j.tomero.lleva == "" and c._suelto == "lena", "con ACCIÓN la suelta")
	await _usa_igual(c._tirada.x, "LEVANTAR")
	await espera(3)
	await _usa_igual(Casa.AFUERA, "ENTRAR")
	await espera(62)
	await _usa_igual(Casa.DEJA.lena, "DEJAR LEÑA")
	bien(c.junto().lena == 1, "y la deja al lado del hogar")
	var vueltas := 0
	while p.c8 == 10 and vueltas < 12:
		var que: Array = [["tablas", Casa.TABLAS, "TABLAS", Casa.PUERTA - 28.0, "DEJAR PARA LA PUERTA"], ["tablas", Casa.TABLAS, "TABLAS", 92.0, "CLAVAR"], ["lena", Casa.LENA, "LEÑA", Casa.DEJA.lena, "DEJAR LEÑA"], ["comida", Casa.COMIDA, "COMIDA", Casa.DEJA.comida, "DEJAR COMIDA"]][vueltas % 4]
		vueltas += 1
		if j.zona == "piso":
			await _usa_igual(Casa.PUERTA, "SALIR")
			await espera(62)
		await _usa_igual(que[1], que[2])
		await espera(3)
		await _usa_igual(Casa.AFUERA, "ENTRAR")
		await espera(62)
		await _usa_igual(que[3], que[4])
		await espera(130)
	await _hasta(func() -> bool: return c._en_mesa, 600)
	print("    juntó: %s en %.0f s" % [c.junto(), c._tarde])
	bien(p.c8 == 11 and c._en_mesa, "se hace de noche y entran")
	await espera(120)
	bien(j.josefa.visible and j.josefa.estado == "hace" and "cena" in j.josefa.clave(), "Tomero se sienta a la mesa")
	await _hasta(func() -> bool: return p.c8 == 12, 60 * 50)
	bien(p.c8 == 12 and (dijo("tuCena") or dijo("tuCenaPoca")) and dijo("tuCallo"), "cenan, el nene se duerme y el caballo se calla")

## Sin hacer nada en toda la tarde: igual llega la noche, y come poco.
func _nada() -> void:
	var p := j.partida
	await _parte(Tunuyan.CASA, 10, {"visto": {"tuTardeDicha": true}})
	var c := j.planta as Casa
	var ok: bool = await _hasta(func() -> bool: return c._en_mesa, 60 * 230)
	bien(ok and (c.junto().tapas as Array).min() >= 1, "llega la noche igual: el vecino tapó lo que pudo (%s)" % [c.junto().tapas])
	await _hasta(func() -> bool: return p.c8 == 12, 60 * 50)
	bien(dijo("tuCenaPoca"), "y es lo que hay")

func _noche() -> void:
	var p := j.partida
	await _parte(Tunuyan.CASA, 12, {"visto": {"tuCasa": {"tapas": [2, 2, 3], "lena": 2, "agua": 1, "comida": 1}}})
	var c := j.planta as Casa
	var t0 := reloj
	var sostuvo := 0
	var echo := 0
	var tomo := 0
	while p.c8 == 12 and reloj - t0 < 60 * 150 and p.vidas == 3:
		var vivos := c.enemigos.filter(func(e: Enemigo) -> bool: return e.vivo() and e.visible and e.modo != "nada")
		var va := INF
		var cartel := ""
		if c._se_van >= 0.0:
			await espera(5)
			continue
		if not vivos.is_empty() and absf(vivos[0].x - j.josefa.centro()) < 200.0:
			await _pelea_con([String(vivos[0].name)], false)
			continue
		if c._fuego < 0.3 and c.junto().lena > 0:
			va = Casa.HOGAR
			cartel = "ECHAR LEÑA"
		elif p.vida <= 3.0 and c._raciones() > 0:
			va = Casa.MESA
			cartel = "TOMAR ALGO"
		else:
			var peor := -1
			for i in 3:
				if c._aguanta[i] > 0.0 and c._aguanta[i] < c._tope[i] - 0.2 and (peor < 0 or c._aguanta[i] < c._aguanta[peor]):
					peor = i
			if peor >= 0:
				va = Casa.ENTRADAS[peor][0]
				cartel = "SOSTENER"
		if va == INF:
			await espera(5)
			continue
		palanca(Vector2(signf(va - j.josefa.centro()) * 0.95, 0))
		await espera(2)
		if absf(va - j.josefa.centro()) < 8.0:
			palanca(Vector2.ZERO)
			await espera(3)
			if h.cartel.begins_with(cartel):
				sostuvo += int(cartel == "SOSTENER")
				echo += int(cartel == "ECHAR LEÑA")
				tomo += int(cartel == "TOMAR ALGO")
				await toca(h._salto_c())
			await espera(66)
	palanca(Vector2.ZERO)
	print("    %d s, sostuvo %d, leña %d, tomó %d, entradas %s" % [(reloj - t0) / 60, sostuvo, echo, tomo, c._aguanta])
	bien(p.c8 == 13 and p.vidas == 3, "aguantan la noche")
	bien(sostuvo > 0 and echo > 0, "puso el cuerpo y echó leña")
	bien("trompeta" in sonaron, "suena la trompeta y se van")
	bien("caballo-asustado" in sonaron, "y afuera el caballo se asustaba")
	await _hasta(func() -> bool: return dijo("tuRadio"), 700)
	bien(dijo("tuRadio"), "a la mañana, la radio")
	bien(c.enemigos.all(func(e: Enemigo) -> bool: return not e.visible), "y no queda ninguno")

## De noche, sin defenderse: lo alcanzan, y la segunda vez está mejor tapada.
func _quieto() -> void:
	var p := j.partida
	await _parte(Tunuyan.CASA, 12, {"visto": {"tuCasa": {"tapas": [0, 0, 1], "lena": 0, "agua": 0, "comida": 0}}})
	var c := j.planta as Casa
	var ok: bool = await _hasta(func() -> bool: return j._cayo_t >= 0.0, 60 * 90)
	bien(ok, "sin tapar y sin defenderse, lo alcanzan a los %.0f s" % c._t)
	await espera(120)
	await toca(Vector2(190, 120))
	await espera(90)
	bien(p.c8 == 12 and p.vidas == 2 and c._aguanta.min() > 0.8 and c.junto().tapas == [1, 0, 1] and c.junto().lena == 1, "vuelve a la noche con una tabla y leña más (%s)" % [c.junto()])

func _el_alba() -> void:
	var p := j.partida
	await _parte(Tunuyan.CASA, 13)
	await _hasta(func() -> bool: return dijo("tuRadio"), 400)
	bien(dijo("tuRadio"), "suena la radio")
	await usa(Casa.ALMANAQUE - 8.0, "ALMANAQUE", "tuAlmanaqueOtro")
	var antes := p.cartuchos
	await usa((j.planta as Casa).vecina.x + 8.0, "HABLAR", "tuRegalo")
	bien(p.cartuchos == antes + j.ajustes.tunuyan_cartuchos and p.botiquines == 2, "la vecina le da cartuchos y un botiquín")
	await usa((j.planta as Casa).vecino.x, "HABLAR", "tuNafta")
	bien(p.c8 == 14, "el vecino le dice de la nafta")
	await usa(Casa.PUERTA, "SALIR")
	await espera(70)
	await usa(Casa.BIDON, "LLEVAR")
	await espera(4)
	bien(j.tomero.lleva == "cosa_nafta", "lleva el bidón")
	await usa(Casa.CORRAL - 26.0, "MONTAR")
	await _hasta(func() -> bool: return dijo("tuChau"), 400)
	bien(dijo("tuChau"), "el nene sale a despedirlo")
	await _hasta(func() -> bool: return j.planta is Pueblo, 200)
	bien(p.c8 == 20 and h.limpio, "la avioneta sale")
	await _hasta(func() -> bool: return j.pieza.cual == "josefa" and h.capitulo_t >= 0.0, 60 * 20)
	bien(j.pieza.cual == "josefa" and not h.limpio, "y sigue el Cap. 3, donde estaba la historia")
	var hi := j.historia()
	bien(hi.get("tunuyan", false) and hi.get("destino") == "S" and int(hi.get("cartuchos")) == antes + 6, "queda anotado para el 5 (%s cartuchos)" % hi.get("cartuchos"))
	await espera(420)
	await lee()
	j.pieza.cual = ""
	j.con_lo_de(5, func() -> void: j.empezar_capitulo(5))
	await _hasta(func() -> bool: return h.capitulo_t >= 0.0, 400)
	await espera(100)
	await toca(Vector2(190, 120))
	await oye("tuPromesa")
	bien(p.cartuchos >= 12, "en el Gambarte lo recuerda, y llega con más cartuchos (%d)" % p.cartuchos)
	bien(j.tomero.lleva == "" and not h.limpio, "y sin nada de Tunuyán encima")

func _guarda() -> void:
	await _parte(Tunuyan.CASA, 10, {"visto": {"tuTardeDicha": true}})
	(j.planta as Casa).junto().tapas[0] = 2
	j.guardar_cap5(Tunuyan.CASA)
	var g := j._guardada()
	bien(g.nombre == "TUNUYÁN · LA CASA" and int(g.capitulo) == Tunuyan.CAPITULO, "se guarda como %s" % g.nombre)
	j.abrir_portada()
	await espera(60)
	j._retoma(j._guardada())
	await espera(60)
	var c := j.planta as Casa
	bien(c != null and j.partida.c8 == 10 and c.junto().tapas[0] == 2 and j.zona == "piso", "y se retoma con lo que había juntado")
	await usa(Casa.PUERTA, "SALIR")
	await espera(70)
	bien(j.zona == "patio", "se puede seguir")
	for n: int in [11, 12, 13]:
		j.partida.c8 = n
		j.guardar_cap5(Tunuyan.CASA)
		j._retoma(j._guardada())
		await espera(80)
		bien(j.planta is Casa and j.partida.c8 == n and j.josefa.visible and j.zona == "piso", "se retoma en el momento %d" % n)

func _menu() -> void:
	j._anota({"tunuyan_visto": false})
	j.abrir_portada()
	j.menu.tapado = false
	await espera(40)
	j.menu._lista = "caps"
	var l := j.menu.items()
	bien(l[2][0] == "???" and l[3][3] == 3, "entre el 2 y el 3 hay un ???")
	j.menu._elige(2)
	await espera(20)
	bien(not j.menu.eligiendo() and j.menu.abierto, "y no se abre")
	j._anota({"tunuyan_visto": true})
	j.abrir_portada()
	await espera(20)
	j.menu._lista = "caps"
	l = j.menu.items()
	bien(l[2][0] == Menu.TUNUYAN and l[2][3] == Tunuyan.CAPITULO, "descubierto, tiene nombre")
	var r := j.menu.cajas()
	bien(r[0].position.y > j.menu.size.y * 0.11, "la lista entra en la pantalla (empieza en %.0f de %.0f)" % [r[0].position.y, j.menu.size.y])
	j.menu._elige(2)
	await _hasta(func() -> bool: return j.planta is Pueblo and h.capitulo_t >= 0.0, 900)
	bien(j.planta is Pueblo and h.capitulo_t >= 0.0, "y se entra")
