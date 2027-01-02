class_name IsoVHistoria
extends Node
## Lo que pasa en el Cap. 1, igual que en el juego publicado (valle.gd, pieza.gd y ente.gd de src/godot-piso7, con los mismos textos), puesto en la vista isométrica.
## va: 1 el valle hasta el Ente.

var j: Node
var va := 1
var ente: IsoVEnte
var mira_a: Variant = null ## la cámara va con esto en vez de con Tomero
var abiertas := 0 ## compuertas ya abiertas del todo
var vueltas := 0 ## las medias vueltas de la que se está abriendo
var tomado := {} ## lo que ya se agarró
var _meta := 122.0 ## hasta dónde corre el agua
var _baja_ola := false
var _segura := 0
var _llama_t := 0.0
var _avisos := {}
var _fin_t := -1.0
var pista: IsoVPista ## la avioneta y la pista (Cap. 2)
var cabina := IsoVCabina.new()
var vuelo := IsoVVuelo.new()
var cargados := 0 ## bidones en el tanque
var bidones := 0 ## los que ya sacó del galpón
var refuerzos := false
var _tirado: Node3D ## el bidón que se le cayó

func arma(juego: Node) -> void: j = juego; cabina.j = j; pista = IsoVPista.new(); j.vp.add_child(pista); pista.arma(j); pista.despego.connect(_vuela); j.vp.add_child(vuelo); vuelo.arma(j); ente = IsoVEnte.new(); j.vp.add_child(ente); var p: Array = j.mundo.mapa.lugares.ente; ente.arma(j, Vector2(p[0], p[2])); cine = IsoVCinematica.new(); j.add_child(cine); cine.arma(j); llegada = IsoVLlegada.new(); j.add_child(llegada); llegada.arma(j); inicial = IsoVInicial.new(); j.add_child(inicial); inicial.arma(j)
## La música de andar: el Cap. 1 tiene la suya; el 2, una variación.
func tema() -> void:
	if va == 1: j.son.musica("res://musica/valle.ogg", IsoVAjustes.MUSICA_VALLE)
	else: j.son.musica("res://musica/galpon.ogg", IsoVAjustes.MUSICA_GALPON)
## Con sigilo se juega a pie. Con el Ente despierto o la avioneta en marcha ya no hay a quién esconderse.
func hay_sigilo() -> bool: return not cabina.abierta and not vuelo.activo and (pista.fase == "parada" if va == 2 else not ente.despierto() and ente.vivo())
func quieta() -> bool: return tapa() or j.hud.mirando() or mira_a != null or cabina.abierta
func lugar(n: String) -> Vector3: var p: Array = j.mundo.mapa.lugares[n]; return Vector3(p[0], p[1], p[2])
func _visto(o: String, si: bool) -> void: if j.mundo.objetos.has(o): j.mundo.objetos[o].visible = si

func de_cero() -> void:
	cine.corta(); llegada.corta(); inicial.corta(); vuelo.corta(); _del_viaje(); abiertas = 0; vueltas = 0; tomado = {}; _segura = 0; _avisos = {}; _fin_t = -1.0; _baja_ola = false; _meta = 122.3; j.mundo.llega = 122.3; j.mundo.ola = 0.0; j.mundo.corre_el_agua(); ente.revive()
	for c in j.mundo.compuertas: c.abre = 0.0
	for o in ["escopeta", "mochila", "mapa", "botiquin", "caja", "campera", "carta", "cartuchos"]: _visto(o, true)
	_visto("pala", true)
## Para probar directo la pelea: con lo que se junta en el camino, y las tres primeras compuertas abiertas.
func saltea() -> void:
	for o in ["escopeta", "mochila", "mapa", "botiquin"]: tomado[o] = true; _visto(o, false)
	abiertas = 3; _meta = -23.7; j.mundo.llega = -23.7; j.mundo.corre_el_agua(); for k in 3: j.mundo.compuertas[k].abre = 1.0
	_segura = 3; for k in ["casaTomero", "casaVecino", "cerrada"]: j._hechos[k] = true
func arranca(cual: int) -> void:
	if j.titulo > 0.0: return
	if cual == 1: # la cinemática con la música del camino, y recién al volver el cartel y el grito, ya con el juego a la vista
		tema(); if inicial.hay(): inicial.empieza(_abre)
		else: _abre()
	else: j.son.musica("", 0.0); j.despues(0.9, func(): j.son.toca("ente-grita-lejos", 1.0)); j.despues(4.6, func(): if not ente.despierto(): tema())
	if cual == 11: j.despues(1.0, j.ayuda_escopeta)
	if cual in [2, 21]: _titulo_dos(cual == 21)
	if cual in [22, 23]: j._tiempos.clear(); j.hud._cap_t = 99.0; j.son.musica("res://musica/alba.ogg", IsoVAjustes.MUSICA_VUELO); vuelo.empieza(1 if cual == 22 else -1); mira_a = vuelo._mira()
## El comienzo del Cap. 1: el grito es el del sueño de Josefa, como debajo del agua.
func _abre() -> void: j.hud.capitulo("CAPÍTULO 1", ["UN GRITO", "EN LA NOCHE"]); j.despues(0.6, func(): j.son.toca("grito-ahogado", 1.0)); j.despues(6.0, func(): j.dice("intro")); j.despues(6.6, j._primera)
## Sigue desde lo guardado (estado() de juego.gd).
func sigue_desde(s: Dictionary) -> void:
	if int(s.va) == 2: pasa_al_dos(); cargados = int(s.cargados); bidones = cargados; refuerzos = s.refuerzos; for i in bidones: _visto("bidon%d" % i, false)
	else: # la última se abre de nuevo: con ella empieza la crecida, que es la mitad de la pelea
		_segura = int(s.segura); abiertas = mini(int(s.abiertas), 3); _meta = j.mundo.compuertas[abiertas].x + 0.3; j.mundo.llega = _meta; j.mundo.corre_el_agua(); for k in abiertas: j.mundo.compuertas[k].abre = 1.0
	tomado = {}; for k in s.tomado: tomado[str(k)] = true; _visto(str(k), false)
func acomoda(cual: int) -> void: va = cual; mira_a = null; j.gira()

# ---------- el Cap. 2 ----------
func _del_viaje() -> void:
	cargados = 0; bidones = 0; refuerzos = false; cabina.abierta = false; if _tirado: _tirado.queue_free(); _tirado = null
	for o in ["bidon0", "bidon1"]: _visto(o, true)
	pista.de_cero()
## Con lo que traía puesto: el Ente queda atrás, muerto, y sigue el camino para la pista.
func pasa_al_dos(lleno := false) -> void:
	_del_viaje(); va = 2; ente.muerto_ya(); _fin_t = -1.0; j._muertos.clear(); abiertas = 4; _meta = -192.0; _baja_ola = false; j.mundo.llega = -192.0; j.mundo.ola = 0.0; j.mundo.corre_el_agua(); j.mundo.compuertas[3].abre = 1.0; j._guarda = {"pos": Vector2(-50.0, 29.0), "va": 2}
	if lleno: cargados = 2; bidones = 2; refuerzos = true; for o in ["bidon0", "bidon1"]: _visto(o, false)
	if lleno: for i in 5: j._muertos[i] = true
	if lleno: j._guarda.pos = Vector2(-98.0, -45.0)
func _titulo_dos(lleno := false) -> void:
	j.hud.capitulo("CAPÍTULO 2", ["EL VIAJE"]); tema(); if lleno: j._hechos.nodriza = true
	else: j.despues(3.2, j.otra.bind("cap2"))
func _los_del_dos(l: Array, donde: String) -> void:
	var T: IsoVTomero = j.tomero; var a := lugar("avion"); var con := T.lleva == "nafta"
	if donde == "galpon":
		for k in ["pizarron", "fotoPiloto", "tambor", "banco", "tractor", "baba"]: l.append([lugar(k) + Vector3(0, 1.3, 0), 1.6 if k == "tractor" else 1.3, "LEER" if k == "pizarron" else "MIRAR", j.otra.bind(k)])
		_agarra(l, "campera", "camperaVer", func(): j.tiene.campera = true; j.hud.cartel("CAMPERA DE CUERO · 8 % MENOS DE DAÑO"))
		_agarra(l, "carta", "carta", func(): j.tiene.mapa = true); _agarra(l, "cartuchos", "banco", func(): T.cartuchos += 6)
		for i in 2: if i >= bidones: var b := lugar("bidon%d" % i); l.append([b + Vector3(0, 1.0, 0), 1.45, "AGARRAR", _saca_bidon.bind(i)])
	elif pista.fase == "parada" and T.pos.distance_to(Vector2(a.x + 2.6, a.z + 2.6)) < 3.4: l.append([a + Vector3(2.2, 2.6, 1.2), 9.0, "SUBIR" if cargados >= 2 else "CARGAR NAFTA" if con else "AVIONETA · %d L" % (cargados * 20) if cargados else "AVIONETA", _la_avioneta])
	if _tirado and not con: l.append([_tirado.position + Vector3(0, 0.9, 0), 1.5, "AGARRAR", func(): _tirado.queue_free(); _tirado = null; j.son.toca("agarra", 0.9); T.carga_cosa("nafta")])
func _saca_bidon(i: int) -> void:
	if j.tomero.lleva or _tirado: j.otra("bidonUno"); return
	bidones += 1; _visto("bidon%d" % (0 if bidones == 1 else 1), false); j.son.toca("agarra", 0.9); j.tomero.carga_cosa("nafta"); j.otra("bidon2" if bidones > 1 else "bidon")
func _la_avioneta() -> void:
	var T: IsoVTomero = j.tomero
	if cargados < 2:
		if T.lleva == "nafta":
			T.mira = Vector2(-0.4, -1).normalized(); j.son.toca("nafta", 0.9); T.hacer("vuelca", 2.0, func(): cargados += 1; T.carga_cosa(""); j.son.toca("agarra", 0.8); j.otra("cargaHecha" if cargados >= 2 else "cargaMitad")); return
		j.son.toca("puerta-cerrada", 0.7); j.otra("cargaMitad" if cargados else "avionetaOtra" if j._hechos.has("avioneta") else "avionetaSeca"); j._hechos.avioneta = true
	elif not j.tiene.mapa: j.otra("sinMapa")
	else: j.otra("despegue"); j.al_callar(func(): j.funde(func(): T.visible = false; pista.pasa("cabina"); pista.avioneta.piloto(true); mira_a = pista.avioneta.position; cabina.entra("arranque", func(): j.son.musica("res://musica/alba.ogg", IsoVAjustes.MUSICA_VUELO); pista.pasa("calienta"))))
## Ya dio la vuelta: otra vez a la cabina, de frente a la cordillera.
func en_la_pista() -> void: j.despues(0.5, func(): j.funde(func(): cabina.entra("pista", func(): pista.sale(cabina.rumbo))))
func _vuela(lado: int) -> void: j.funde(func(): j.son.musica("res://musica/alba.ogg", IsoVAjustes.MUSICA_VUELO); vuelo.empieza(lado); mira_a = vuelo._mira())
## En tierra. Al sur sigue Tunuyán, que ya está en esta vista en el juego; al norte, el Cap. 3.
func aterrizo(destino: String) -> void: j.destino = destino; j.despues(0.2, func(): j.son.musica("", 0.0); j.final_de = "FIN DEL CAPÍTULO 2"; j.final_sigue = "SIGUE EN TUNUYÁN" if destino == "S" else "SIGUE EN EL CAPÍTULO 3"; j.fin())
func _dos(dt: float) -> void:
	var T: IsoVTomero = j.tomero; var donde: String = j.mundo.adentro(T.pos.x, T.pos.y); cabina.avanza(dt); pista.avanza(dt)
	if pista.a_bordo(): mira_a = pista.avioneta.position + Vector3(cos(pista.rumbo), 0, sin(pista.rumbo)) * minf(5.0, 1.0 + pista.v * 0.5); return
	if T.pos.x < -66.0 and T.pos.y > 0.0 and not j._hechos.has("nodriza"): j._hechos.nodriza = true; j.hud.mira("cielo-b", "", 7.0, ["cielo-c", "cielo-d", "cielo-d-luz", "cielo-d"]); j.son.toca("ente-grita-lejos", 0.5); j.despues(4.0, j.otra.bind("nodriza"))
	if donde == "galpon" and not j._hechos.has("galpon"): j.dice("galpon"); j.son.toca("puerta-abre", 0.6)
	if bidones >= 2 and donde != "galpon" and not refuerzos and T.pos.distance_to(Vector2(-150, -52)) > 1.5:
		refuerzos = true; j.otra("refuerzos"); for q in [["mujer", Vector2(-131.0, -49.0)], ["poseido", Vector2(-126.0, -42.5)], ["gordo", Vector2(-136.0, -40.5)]]: var z: IsoVPoseido = j.suma(q[0], q[1]); z._duda(); z._busca = Vector2(-150.0, -50.5) # oyeron ruido en el galpón: vienen a ver, sin saber dónde está

## Tomero cayó. La primera y la segunda vez sigue desde la última casa; a la tercera, el valle entero vuelve a empezar.
func otra_vez() -> void:
	if va == 2: # el Cap. 2 no gasta vidas: vuelve a empezar entero
		pasa_al_dos(); j._empieza(); j.tomero.cartuchos = maxi(j.tomero.cartuchos, 8); j.hud.decir(j.dialogos.cap2Reinicio); return
	j.intentos -= 1
	if j.intentos <= 0:
		j.empieza_en(1); j.hud.vista = null; j.hud._cap_t = 99.0; j._tiempos.clear(); tema()
		j.hud.decir(["El valle vuelve a empezar...", "Otra vez a casa: la escopeta, la mochila, el mapa."]); return
	if not ente.mojado and abiertas == 4: abiertas = 3; j.mundo.compuertas[3].abre = 0.0; _baja_ola = false; j.mundo.ola = 0.0; _meta = -23.7; j.mundo.llega = maxf(j.mundo.llega, -23.7)
	j._empieza(); ente.espera()

## Mientras el Ente vive no se puede pasar; y más allá de la acequia no hay nada que hacer.
func limita(antes: Vector2, p: Vector2) -> Vector2:
	if va == 2: p.x = minf(p.x, -47.0); if pista.fase == "parada": var c := pista.pos; for q: Vector2 in [c + Vector2(1.2, 0), c, c + Vector2(-1.4, 0), c + Vector2(-3.0, 0), c + Vector2(-4.4, 0)]: if p.distance_to(q) < 0.95: p = q + (p - q).normalized() * 0.95
	elif ente.vivo(): p.x = maxf(p.x, ente.pos.x + 1.5); var d := p - ente.pos; if d.length() < 1.9: p = ente.pos + d.normalized() * 1.9
	elif va == 1: p.x = maxf(p.x, -70.0)
	p.x = minf(p.x, 184.0); p.y = minf(p.y, 36.2); return p
func al_ente() -> Vector2: ## adónde se arrima la mira
	if va != 1 or not ente.despierto() or ente.pos.distance_to(j.tomero.pos) > IsoVAjustes.ALCANCE + 1.0: return Vector2.INF
	var o := ente.ojo(); return Vector2(o.x, o.z)
## Cuánto se corre la cámara desde Tomero para que entre también el Ente.
func encuadra() -> Vector2:
	if va != 1 or ente.modo == "dormido" or not ente.vivo(): return Vector2.ZERO
	var d: Vector2 = ente.pos + Vector2(-1.2, -1.2) - j.tomero.pos; return d * (0.68 if j.controles.dedos else 0.62) * clampf((27.0 - d.length()) / 8.0, 0.0, 1.0)
## La cinemática: una vez por partida, la primera vez que lo ve. Devuelve si la pasa.
var cine: IsoVCinematica
var llegada: IsoVLlegada ## la del avión llegando al Gambarte (Cap. 2)
var inicial: IsoVInicial ## la del comienzo del Cap. 1
## Mientras una de las tres tapa, el juego está quieto; un toque le va a ella.
func tapa() -> bool: return cine.tapa() or llegada.tapa() or inicial.tapa()
func toca_cine() -> void: (llegada if llegada.tapa() else inicial if inicial.tapa() else cine).toca()
var _presentado := false
func lo_ve() -> bool: return va == 1 and not _presentado and cine.hay() and j.tomero.estado == "libre" and not j.hud.hablando() and not quieta()
func presenta() -> bool:
	if _presentado or va != 1 or not cine.hay(): return false
	_presentado = true; cine.empieza(ente.presentado); return true
func desperto() -> void: j.despues(1.6, func(): if ente.vivo(): j.son.musica("res://musica/titiritero.ogg", IsoVAjustes.MUSICA_PELEA))
func avisa(que: String) -> void:
	if _avisos.has(que): return
	_avisos[que] = true; j.hud.ayuda({"rayo": "Rastro rojo: el rayo pasa a la altura del pecho, agachate. Rastro verde: barre el piso, corréte al costado.", "agarre": "Te quiere agarrar: salí del rastro. Si te agarra, tocá rápido para zafarte."}[que], 7.0)
func cayo_el_ente() -> void: _fin_t = 0.0; j.hud.cartel("EL ENTE CAYÓ"); for z in j.poseidos: if z.vivo(): z.pega(99.0, Vector2(1, 0), true)

## Todo lo que se puede tocar: dónde, desde cuán cerca, el cartel y qué pasa.
func lugares() -> Array:
	var l := []; var T: IsoVTomero = j.tomero; var donde: String = j.mundo.adentro(T.pos.x, T.pos.y)
	if j.hud.hablando(): return l
	if va == 2: _los_del_dos(l, donde); return l
	var ve := func(k: String, cartel := "MIRAR") -> void: l.append([lugar(k) + Vector3(0, 1.3, 0), 1.35, cartel, j.otra.bind(k)])
	if donde == "tomero":
		for k in ["foto", "calendario", "quinque", "dulces", "mate", "damajuana", "sombrero", "pala"]: ve.call(k)
		l.append([lugar("radio") + Vector3(0, 1.3, 0), 1.35, "ESCUCHAR", func(): j.son.toca("radio", 0.8); j.otra("radioOtra" if j._hechos.has("radio") else "radio"); j._hechos.radio = true])
		l.append([lugar("ventana") + Vector3(0, 1.5, 0), 1.2, "MIRAR AFUERA", func(): j.hud.mira("cielo-a", "cielo-a-luz", 6.0); j.despues(0.8, j.otra.bind("ventana"))])
		_agarra(l, "escopeta", "escopetaVer", func(): j.tiene.escopeta = true; T.cargada = 2; T.cartuchos = 13; j.ayuda_escopeta())
		_agarra(l, "mochila", "mochilaVer", func(): j.tiene.mochila = true)
	elif donde == "vecino":
		for k in ["nota", "mancha", "fotoVecino", "ventanaRota", "arañazos", "alacena"]: ve.call(k, "LEER" if k == "nota" else "MIRAR")
		ve.call("juguete"); l[-1][3] = func(): j._hechos.juguete = true; j.otra("juguete") # el caballito: el que lo vio, después se lo cuenta al nene en Tunuyán
		if j.tiene.mochila or tomado.has("mapa"): _agarra(l, "mapa", "mapaVer", func(): j.tiene.mapa = true)
		else: ve.call("mapa", "AGARRAR"); l[-1][3] = j.otra.bind("mapaSinMochila")
		if j.tiene.mochila or tomado.has("botiquin"): _agarra(l, "botiquin", "botiquinVer", func(): j.botiquines += 1)
		else: ve.call("botiquin", "AGARRAR"); l[-1][3] = j.otra.bind("botiquinSinMochila")
	else:
		l.append([lugar("casa_cerrada") + Vector3(0, 1.6, -0.4), 1.5, "ABRIR", func(): j.son.toca("puerta-cerrada", 0.8); j.otra("cerrada")])
		if not tomado.has("caja") and j.tiene.escopeta: l.append([lugar("caja") + Vector3(0, 1.1, 0), 1.5, "AGARRAR", func(): tomado.caja = true; _visto("caja", false); T.cartuchos += 8; j.son.toca("agarra", 0.9); j.hud.cartel("8 CARTUCHOS")])
		for k in 4: if k >= abiertas: var c: Dictionary = j.mundo.compuertas[k]; l.append([Vector3(c.x, 1.9, c.z - 1.6), 1.7, "GIRAR %d/%d" % [vueltas, IsoVAjustes.MEDIAS_VUELTAS] if k == abiertas and vueltas > 0 else "ABRIR LA COMPUERTA", _gira.bind(k)])
	return l
func _agarra(l: Array, k: String, ver: String, que: Callable) -> void:
	if tomado.has(k): l.append([lugar(k) + Vector3(0, 1.3, 0), 1.2, "MIRAR", j.otra.bind(ver)])
	else: l.append([lugar(k) + Vector3(0, 1.3, 0), 1.45, "AGARRAR", func(): tomado[k] = true; _visto(k, false); j.son.toca("agarra", 0.9); que.call(); j.otra(k)])
func se_le_cae() -> void:
	if j.tomero.lleva == "nafta": _tirado = j.mundo.cosa("nafta"); j.vp.add_child(_tirado); _tirado.position = j.tomero.position + Vector3(0, 0.02, 0); j.son.toca("golpe", 0.6)
	j.tomero.carga_cosa("")

func _gira(k: int) -> void:
	var c: Dictionary = j.mundo.compuertas[k]; var T: IsoVTomero = j.tomero; T.mira = (Vector2(c.x, c.z - 1.6) - T.pos).normalized()
	if k > abiertas or j.mundo.llega > c.x + 0.6: j.son.toca("vacia", 0.8); j.hud.cartel("ACÁ NO LLEGA EL AGUA" if k == abiertas else "ACÁ NO LLEGA EL AGUA · PRIMERO LA COMPUERTA DE ATRÁS"); return
	j.son.toca("manivela", 0.9); T.hacer("gira", 0.75, func():
		if k != abiertas: return
		vueltas += 1; c.abre = float(vueltas) / IsoVAjustes.MEDIAS_VUELTAS; if vueltas >= IsoVAjustes.MEDIAS_VUELTAS: _abrio(k))
func _abrio(k: int) -> void:
	vueltas = 0; abiertas = k + 1; j.son.toca("compuerta", 1.0); j.sacude(2.0)
	if k < 3: _meta = j.mundo.compuertas[k + 1].x + 0.3; j.hud.cartel("CORRE EL AGUA")
	else: _meta = -192.0; _baja_ola = true; j.mundo.ola = 1.0; j.son.toca("chapoteo", 1.0); j.hud.cartel("¡LA CRECIDA!")

var _chapotea := 0.0
func avanza(dt: float) -> void:
	var M: IsoVMundo = j.mundo; var T: IsoVTomero = j.tomero; for k in 4: M.compuerta(k, dt)
	if M.llega > _meta:
		M.llega = maxf(_meta, M.llega - (IsoVAjustes.OLA if _baja_ola else IsoVAjustes.AGUA) * dt); M.corre_el_agua(); var p := Vector3(M.llega, 0.1, M.acequia(M.llega)); _chapotea -= dt
		j.chispas.salta(p + Vector3(randf(), 0.1, randf_range(-0.8, 0.8)), 5 if _baja_ola else 1, Color("c4dce0"), 3.2 if _baja_ola else 1.4, Vector3(-0.7, 0.8, 0), 0.5, 1.6, 8.0); if _chapotea <= 0.0: j.ruido(Vector2(p.x, p.z), IsoVAjustes.RUIDO_ACEQUIA, 0.35); _chapotea = 0.35; j.son.toca("chapoteo", 0.9, Vector2(p.x, p.z))
		if _baja_ola and M.llega < ente.pos.x + 2.4 and ente.vivo(): ente.ola()
	elif _baja_ola: M.ola = move_toward(M.ola, 0.0, dt * 0.5); M.corre_el_agua(); if M.ola <= 0.0: _baja_ola = false
	ente.avanza(dt); _explica(); if va == 2: _dos(dt); return
	pista.avanza(dt); var donde := M.adentro(T.pos.x, T.pos.y) # los lugares seguros: cada casa que se pasa, y antes del Ente
	for q in [[1, 150.0, Vector2(145.6, 28.6)], [2, 62.0, Vector2(59.6, 28.6)], [3, -7.0, Vector2(-8.4, 28.6)], [4, -20.0, Vector2(-20.0, 29.0)]]: if _segura < q[0] and T.pos.x < q[1]: _segura = q[0]; j._guarda.pos = q[2]
	if donde == "tomero" and not j._hechos.has("casaTomero"): j.dice("casaTomero"); j.son.toca("puerta-abre", 0.6)
	if donde == "vecino" and not j._hechos.has("casaVecino"): j.dice("casaVecino"); j.son.toca("puerta-abre", 0.6)
	_llama_t -= dt; if _llama_t <= 0.0: # el fuego del callejón
		_llama_t = 0.045; var f := lugar("fuego"); if T.pos.distance_to(Vector2(f.x, f.z)) < 26.0: j.chispas.salta(f + Vector3(randf_range(-0.25, 0.25), 0.05, randf_range(-0.2, 0.2)), 2, [Color("ffb040"), Color("ff7a28"), Color("ffe090")].pick_random(), 1.5, Vector3.UP * 1.3, 0.55, 2.4, -1.0); j.son.sigue("fuego", clampf(0.5 - T.pos.distance_to(Vector2(f.x, f.z)) / 26.0, 0.0, 0.5))
	if _fin_t >= 0.0: _fin_t += dt; if _fin_t > 6.0 and va == 1 and j.acaba <= 0.0: termino_el_uno()
## La primera vez que tiene uno cerca y todavía no lo vio: cómo se hace para que no lo vean.
func _explica() -> void:
	if j._hechos.has("sigilo") or not hay_sigilo() or j.hud.hablando() or quieta() or j.mundo.adentro(j.tomero.pos.x, j.tomero.pos.y): return
	if j.poseidos.any(func(z): return z.vivo() and not z.sabe and z.pos.distance_to(j.tomero.pos) < 13.0): j._hechos.sigilo = true; j.hud.ayuda(j.como_se_hace(), 11.0)
func termino_el_uno() -> void: _fin_t = -1.0; j.funde(func(): j.botiquines = maxi(1, j.botiquines); j.tomero.cartuchos = maxi(j.tomero.cartuchos, 8); j.paso.emit(1); pasa_al_dos(); j._empieza(); _titulo_dos())
