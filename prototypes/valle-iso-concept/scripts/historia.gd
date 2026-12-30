## PROTOTYPE - NOT FOR PRODUCTION
class_name IsoHistoria
extends Node
## Lo que pasa en el Cap. 1, igual que en el juego publicado (valle.gd, pieza.gd y ente.gd de src/godot-piso7, con los mismos textos), puesto en la vista isométrica.
## va: 1 el valle hasta el Ente.

var j: Node
var va := 1
var ente: IsoEnte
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

func arma(juego: Node) -> void: j = juego; ente = IsoEnte.new(); j.vp.add_child(ente); var p: Array = j.mundo.mapa.lugares.ente; ente.arma(j, Vector2(p[0], p[2]))
func quieta() -> bool: return j.hud.mirando() or mira_a != null
func lugar(n: String) -> Vector3: var p: Array = j.mundo.mapa.lugares[n]; return Vector3(p[0], p[1], p[2])
func _visto(o: String, si: bool) -> void: if j.mundo.objetos.has(o): j.mundo.objetos[o].visible = si

func de_cero() -> void:
	abiertas = 0; vueltas = 0; tomado = {}; _segura = 0; _avisos = {}; _fin_t = -1.0; _baja_ola = false; _meta = 122.3; j.mundo.llega = 122.3; j.mundo.ola = 0.0; j.mundo.corre_el_agua(); ente.revive()
	for c in j.mundo.compuertas: c.abre = 0.0
	for o in ["escopeta", "mochila", "mapa", "botiquin", "caja"]: _visto(o, true)
	_visto("pala", true)
## Para probar directo la pelea: con lo que se junta en el camino, y las tres primeras compuertas abiertas.
func saltea() -> void:
	for o in ["escopeta", "mochila", "mapa", "botiquin"]: tomado[o] = true; _visto(o, false)
	abiertas = 3; _meta = -23.7; j.mundo.llega = -23.7; j.mundo.corre_el_agua(); for k in 3: j.mundo.compuertas[k].abre = 1.0
	_segura = 3; for k in ["casaTomero", "casaVecino", "cerrada"]: j._hechos[k] = true
func arranca(cual: int) -> void:
	if j.titulo > 0.0: return
	if cual == 1: j.hud.capitulo("CAPÍTULO 1", ["UN GRITO", "EN LA NOCHE"])
	j.son.musica("", 0.0); j.despues(0.9, func(): j.son.toca("ente-grita-lejos", 1.0)); j.despues(4.6, func(): if not ente.despierto(): j.son.musica("res://musica/camino.mp3", 0.5))
	if cual == 1: j.hud.mira("cielo-a", "cielo-a-luz", 6.4); j.despues(6.0, func(): j.dice("intro")); j.despues(6.6, j._primera)
	else: j.despues(1.0, j.ayuda_escopeta)
func acomoda(cual: int) -> void: va = cual; mira_a = null

## Tomero cayó. La primera y la segunda vez sigue desde la última casa; a la tercera, el valle entero vuelve a empezar.
func otra_vez() -> void:
	j.intentos -= 1
	if j.intentos <= 0:
		j.empieza_en(1); j.hud.vista = null; j.hud._cap_t = 99.0; j._tiempos.clear(); j.son.musica("res://musica/camino.mp3", 0.5)
		j.hud.decir(["El valle vuelve a empezar...", "Otra vez a casa: la escopeta, la mochila, el mapa."]); return
	if not ente.mojado and abiertas == 4: abiertas = 3; j.mundo.compuertas[3].abre = 0.0; _baja_ola = false; j.mundo.ola = 0.0; _meta = -23.7; j.mundo.llega = maxf(j.mundo.llega, -23.7)
	j._empieza(); ente.espera()

## Mientras el Ente vive no se puede pasar; y más allá de la acequia no hay nada que hacer.
func limita(antes: Vector2, p: Vector2) -> Vector2:
	if ente.vivo(): p.x = maxf(p.x, ente.pos.x + 1.5); var d := p - ente.pos; if d.length() < 1.9: p = ente.pos + d.normalized() * 1.9
	elif va == 1: p.x = maxf(p.x, -70.0)
	p.x = minf(p.x, 184.0); p.y = minf(p.y, 36.2); return p
func al_ente() -> Vector2: ## adónde se arrima la mira
	if va != 1 or not ente.despierto() or ente.pos.distance_to(j.tomero.pos) > IsoAjustes.ALCANCE + 1.0: return Vector2.INF
	var o := ente.ojo(); return Vector2(o.x, o.z)
## Cuánto se corre la cámara desde Tomero para que entre también el Ente.
func encuadra() -> Vector2:
	if va != 1 or ente.modo == "dormido": return Vector2.ZERO
	var d: Vector2 = ente.pos + Vector2(-1.2, -1.2) - j.tomero.pos; return d * 0.52 * clampf((27.0 - d.length()) / 8.0, 0.0, 1.0)
func desperto() -> void: j.despues(1.6, func(): if ente.vivo(): j.son.musica("res://musica/ente.mp3", 0.55))
func avisa(que: String) -> void:
	if _avisos.has(que): return
	_avisos[que] = true; j.hud.ayuda({"rayo": "Rastro rojo: el rayo pasa a la altura del pecho, agachate. Rastro verde: barre el piso, corréte al costado.", "agarre": "Te quiere agarrar: salí del rastro. Si te agarra, tocá rápido para zafarte."}[que], 7.0)
func cayo_el_ente() -> void: _fin_t = 0.0; j.hud.cartel("EL ENTE CAYÓ"); for z in j.poseidos: if z.vivo(): z.pega(99.0, Vector2(1, 0), true)

## Todo lo que se puede tocar: dónde, desde cuán cerca, el cartel y qué pasa.
func lugares() -> Array:
	var l := []; var T: IsoTomero = j.tomero; var donde: String = j.mundo.adentro(T.pos.x, T.pos.y)
	if j.hud.hablando(): return l
	var ve := func(k: String, cartel := "MIRAR") -> void: l.append([lugar(k) + Vector3(0, 1.3, 0), 1.35, cartel, j.otra.bind(k)])
	if donde == "tomero":
		for k in ["foto", "calendario", "quinque", "dulces", "mate", "damajuana", "sombrero", "pala"]: ve.call(k)
		l.append([lugar("radio") + Vector3(0, 1.3, 0), 1.35, "ESCUCHAR", func(): j.son.toca("radio", 0.8); j.otra("radioOtra" if j._hechos.has("radio") else "radio"); j._hechos.radio = true])
		l.append([lugar("ventana") + Vector3(0, 1.5, 0), 1.2, "MIRAR AFUERA", func(): j.hud.mira("cielo-a", "cielo-a-luz", 6.0); j.despues(0.8, j.otra.bind("ventana"))])
		_agarra(l, "escopeta", "escopetaVer", func(): j.tiene.escopeta = true; T.cargada = 2; T.cartuchos = 13; j.ayuda_escopeta())
		_agarra(l, "mochila", "mochilaVer", func(): j.tiene.mochila = true)
	elif donde == "vecino":
		for k in ["nota", "mancha", "fotoVecino", "ventanaRota", "arañazos", "alacena", "juguete"]: ve.call(k, "LEER" if k == "nota" else "MIRAR")
		if j.tiene.mochila or tomado.has("mapa"): _agarra(l, "mapa", "mapaVer", func(): j.tiene.mapa = true)
		else: ve.call("mapa", "AGARRAR"); l[-1][3] = j.otra.bind("mapaSinMochila")
		if j.tiene.mochila or tomado.has("botiquin"): _agarra(l, "botiquin", "botiquinVer", func(): j.botiquines += 1)
		else: ve.call("botiquin", "AGARRAR"); l[-1][3] = j.otra.bind("botiquinSinMochila")
	else:
		l.append([lugar("casa_cerrada") + Vector3(0, 1.6, -0.4), 1.5, "ABRIR", func(): j.son.toca("puerta-cerrada", 0.8); j.otra("cerrada")])
		if not tomado.has("caja") and j.tiene.escopeta: l.append([lugar("caja") + Vector3(0, 1.1, 0), 1.5, "AGARRAR", func(): tomado.caja = true; _visto("caja", false); T.cartuchos += 8; j.son.toca("agarra", 0.9); j.hud.cartel("8 CARTUCHOS")])
		for k in 4: if k >= abiertas: var c: Dictionary = j.mundo.compuertas[k]; l.append([Vector3(c.x, 1.9, c.z - 1.6), 1.7, "GIRAR %d/%d" % [vueltas, IsoAjustes.MEDIAS_VUELTAS] if k == abiertas and vueltas > 0 else "ABRIR LA COMPUERTA", _gira.bind(k)])
	return l
func _agarra(l: Array, k: String, ver: String, que: Callable) -> void:
	if tomado.has(k): l.append([lugar(k) + Vector3(0, 1.3, 0), 1.2, "MIRAR", j.otra.bind(ver)])
	else: l.append([lugar(k) + Vector3(0, 1.3, 0), 1.45, "AGARRAR", func(): tomado[k] = true; _visto(k, false); j.son.toca("agarra", 0.9); que.call(); j.otra(k)])
func se_le_cae() -> void: j.tomero.carga_cosa("")

func _gira(k: int) -> void:
	var c: Dictionary = j.mundo.compuertas[k]; var T: IsoTomero = j.tomero; T.mira = (Vector2(c.x, c.z - 1.6) - T.pos).normalized()
	if k > abiertas or j.mundo.llega > c.x + 0.6: j.son.toca("vacia", 0.8); j.hud.cartel("ACÁ NO LLEGA EL AGUA" if k == abiertas else "ACÁ NO LLEGA EL AGUA · PRIMERO LA COMPUERTA DE ATRÁS"); return
	j.son.toca("manivela", 0.9); T.hacer("gira", 0.75, func():
		if k != abiertas: return
		vueltas += 1; c.abre = float(vueltas) / IsoAjustes.MEDIAS_VUELTAS; if vueltas >= IsoAjustes.MEDIAS_VUELTAS: _abrio(k))
func _abrio(k: int) -> void:
	vueltas = 0; abiertas = k + 1; j.son.toca("compuerta", 1.0); j.sacude(2.0)
	if k < 3: _meta = j.mundo.compuertas[k + 1].x + 0.3; j.hud.cartel("CORRE EL AGUA")
	else: _meta = -192.0; _baja_ola = true; j.mundo.ola = 1.0; j.son.toca("chapoteo", 1.0); j.hud.cartel("¡LA CRECIDA!")

var _chapotea := 0.0
func avanza(dt: float) -> void:
	var M: IsoMundo = j.mundo; var T: IsoTomero = j.tomero; for k in 4: M.compuerta(k, dt)
	if M.llega > _meta:
		M.llega = maxf(_meta, M.llega - (IsoAjustes.OLA if _baja_ola else IsoAjustes.AGUA) * dt); M.corre_el_agua(); var p := Vector3(M.llega, 0.1, M.acequia(M.llega)); _chapotea -= dt
		j.chispas.salta(p + Vector3(randf(), 0.1, randf_range(-0.8, 0.8)), 5 if _baja_ola else 1, Color("c4dce0"), 3.2 if _baja_ola else 1.4, Vector3(-0.7, 0.8, 0), 0.5, 1.6, 8.0); if _chapotea <= 0.0: _chapotea = 0.35; j.son.toca("chapoteo", 0.9, Vector2(p.x, p.z))
		if _baja_ola and M.llega < ente.pos.x + 2.4 and ente.vivo(): ente.ola()
	elif _baja_ola: M.ola = move_toward(M.ola, 0.0, dt * 0.5); M.corre_el_agua(); if M.ola <= 0.0: _baja_ola = false
	ente.avanza(dt); var donde := M.adentro(T.pos.x, T.pos.y) # los lugares seguros: cada casa que se pasa, y antes del Ente
	for q in [[1, 150.0, Vector2(145.6, 28.6)], [2, 62.0, Vector2(59.6, 28.6)], [3, -7.0, Vector2(-8.4, 28.6)], [4, -20.0, Vector2(-20.0, 29.0)]]: if _segura < q[0] and T.pos.x < q[1]: _segura = q[0]; j._guarda.pos = q[2]
	if donde == "tomero" and not j._hechos.has("casaTomero"): j.dice("casaTomero"); j.son.toca("puerta-abre", 0.6)
	if donde == "vecino" and not j._hechos.has("casaVecino"): j.dice("casaVecino"); j.son.toca("puerta-abre", 0.6)
	_llama_t -= dt; if _llama_t <= 0.0: # el fuego del callejón
		_llama_t = 0.045; var f := lugar("fuego"); if T.pos.distance_to(Vector2(f.x, f.z)) < 26.0: j.chispas.salta(f + Vector3(randf_range(-0.25, 0.25), 0.05, randf_range(-0.2, 0.2)), 2, [Color("ffb040"), Color("ff7a28"), Color("ffe090")].pick_random(), 1.5, Vector3.UP * 1.3, 0.55, 2.4, -1.0); j.son.sigue("fuego", clampf(0.5 - T.pos.distance_to(Vector2(f.x, f.z)) / 26.0, 0.0, 0.5))
	if _fin_t >= 0.0: _fin_t += dt; if _fin_t > 6.0 and va == 1 and j.acaba <= 0.0: termino_el_uno()
func termino_el_uno() -> void: _fin_t = -1.0; j.final_de = "FIN DEL CAPÍTULO 1"; j.fin()
