extends SceneTree
# Juega sola, con teclas, mouse y dedos de verdad: godot --path . --fixed-fps 60 -s herramientas/probar.gd -- caso [carpeta]
# Casos: inicial (la del comienzo), cine (la cinemática del Ente), llegada (la del avión llegando al Gambarte), uno (el Cap. 1 hasta la cuarta compuerta), ente (la pelea entera), agarres, vidas, dedos, musica, sigilo, sigilo_pega, sigilo_dos (Cap. 2). SEMILLA=número cambia el azar
var j: Node
var dir := "/tmp/f"
var abajo := {}
var fallas := 0
var ve_inicial := false ## si no, desde(0) la saltea

func _init() -> void:
	var a := OS.get_cmdline_user_args(); if a.size() > 1: dir = a[1]
	RenderingServer.render_loop_enabled = false; seed(int(OS.get_environment("SEMILLA")) if OS.get_environment("SEMILLA") else 7); j = load("res://iso_valle/juego.tscn").instantiate(); root.add_child(j); if j.get_script() == null or not "titulo" in j: print("FALLA: no compila"); quit(1); return
	await pasa(1.5); await call(a[0]); print(a[0], ": ", "BIEN" if fallas == 0 else "%d FALLAS" % fallas); quit()
func ve(que: String, bien: bool) -> void: print("  ", "ok   " if bien else "FALLA ", que); if not bien: fallas += 1
func pasa(s: float) -> void:
	var n := int(s * (30.0 if "video" in OS.get_cmdline_user_args() else 60.0)); for i in n: await process_frame
func tecla(k: int, si: bool) -> void:
	if abajo.get(k, false) == si: return
	abajo[k] = si; var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = si; Input.parse_input_event(e)
func toque(k: int) -> void: tecla(k, true); await pasa(0.06); tecla(k, false); await pasa(0.06)
func clic(b: int, si: bool) -> void: var e := InputEventMouseButton.new(); e.button_index = b; e.pressed = si; e.position = raton; e.global_position = raton; e.button_mask = 0; Input.parse_input_event(e)
var raton := Vector2(640, 360)
func mueve_raton(p: Vector2) -> void: var e := InputEventMouseMotion.new(); e.relative = p - raton; raton = p; e.position = p; e.global_position = p; Input.parse_input_event(e)
func foto(n: String) -> void:
	RenderingServer.render_loop_enabled = true
	for i in 3: await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s/%s.png" % [dir, n]); RenderingServer.render_loop_enabled = false
func suelta() -> void: for k in [KEY_W, KEY_A, KEY_S, KEY_D, KEY_SHIFT, KEY_CTRL]: tecla(k, false)
## El camino para el robot: una grilla de 0,4 m sobre los mismos choques del juego.
var ruta := []
func busca(de: Vector2, a: Vector2) -> Array:
	var m := de.min(a) - Vector2(16, 16); var n := Vector2i(((de.max(a) + Vector2(16, 16)) - m) / 0.4); if n.x * n.y > 40000: return []
	var g := AStarGrid2D.new(); g.region = Rect2i(Vector2i.ZERO, n); g.cell_size = Vector2(0.4, 0.4); g.offset = m; g.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES; g.update(); var r := 0.27
	for y in n.y: for x in n.x: var q := m + Vector2(x, y) * 0.4; if j.mundo.saca(q, r).distance_to(q) > 0.02: g.set_point_solid(Vector2i(x, y), true)
	for c in [de, a]: g.set_point_solid(Vector2i((c - m) / 0.4 + Vector2(0.5, 0.5)), false)
	var l := Array(g.get_point_path(Vector2i((de - m) / 0.4 + Vector2(0.5, 0.5)), Vector2i((a - m) / 0.4 + Vector2(0.5, 0.5)), true)); return l.slice(2) if l.size() > 3 else []
## Va hasta un punto apretando W, A, S y D. ritmo: KEY_CTRL paso, KEY_SHIFT rápido, 0 normal.
func ir(p: Vector2, ritmo := 0, cerca := 1.0, limite := 40.0) -> bool:
	ruta = []; for i in int(limite * 60.0):
		var d: Vector2 = p - j.tomero.pos; if d.length() < cerca: suelta(); return true
		if i % 40 == 0 and d.length() > 1.2: ruta = busca(j.tomero.pos, p)
		while not ruta.is_empty() and ruta[0].distance_to(j.tomero.pos) < 0.45: ruta.remove_at(0)
		if not ruta.is_empty(): d = ruta[0] - j.tomero.pos
		var s := Vector2(Vector3(d.x, 0, d.y).dot(j.der), -Vector3(d.x, 0, d.y).dot(j.cam.basis.y) * 1.0).normalized(); tecla(KEY_D, s.x > 0.38); tecla(KEY_A, s.x < -0.38); tecla(KEY_S, s.y > 0.38); tecla(KEY_W, s.y < -0.38); tecla(KEY_SHIFT, ritmo == KEY_SHIFT); tecla(KEY_CTRL, ritmo == KEY_CTRL)
		if pelea and i % 20 == 0: var z = j._cercano(8.0); if z and z.estado in ["busca", "ataca", "agarra"] or j.tomero.estado == "agarrado": suelta(); await limpia()
		if j.hud.hablando() and i % 60 == 0: toque(KEY_E)
		await process_frame
	suelta(); print("    no llegó a ", p, ", quedó en ", j.tomero.pos); return false
func _process(_d: float) -> bool:
	if j and j.tomero and j.tomero.vida != ult: ult = j.tomero.vida; if "-v" in OS.get_cmdline_user_args() or ult <= 0: print("    vida ", ult, " en ", j.tomero.pos, " ", j.tomero.estado)
	return false
var ult := 0.0
func nada() -> void: for i in 24: if j.hud.hablando(): await toque(KEY_E); await pasa(0.15)
func desde(k: int) -> void: raton = j.opciones()[k].get_center(); clic(MOUSE_BUTTON_LEFT, true); await pasa(0.05); clic(MOUSE_BUTTON_LEFT, false); await pasa(1.6); ve("empieza", j.titulo <= 0.0); if j.historia.inicial.tapa() and not ve_inicial: j.historia.inicial.toca(); j.historia.inicial.toca()
func apunta_y_tira(z) -> void:
	mueve_raton(j.en_pantalla(z.position + Vector3(0, 1.1, 0))); if not abajo.get("der", false): abajo["der"] = true; clic(MOUSE_BUTTON_RIGHT, true)
	await pasa(0.45)
	if z.vivo(): mueve_raton(j.en_pantalla(z.position + Vector3(0, 1.1, 0))); await pasa(0.05); clic(MOUSE_BUTTON_LEFT, true); await pasa(0.03); clic(MOUSE_BUTTON_LEFT, false)
## Tira (o pega, si no tiene con qué) a los que se acerquen, hasta que no quede ninguno a mano.
func limpia(r := 9.0, tope := 60) -> void:
	if j.tomero.lleva and j._cercano(r): j.boton("golpe"); await pasa(0.3)
	var n := 0; var antes := pelea; pelea = false
	while n < tope and j._muerto <= 0.0:
		n += 1; var z = j._cercano(r); if j.hud.hablando(): await toque(KEY_E)
		if j.tomero.estado == "agarrado": await toque(KEY_SPACE); n -= 1; continue
		if z == null: break
		var d: float = z.pos.distance_to(j.tomero.pos)
		if j.tiene.escopeta and j.tomero.cargada + j.tomero.cartuchos > 0: await apunta_y_tira(z); await pasa(0.45); continue
		if d > 1.35: await pasa(0.1); if z.estado == "quieto": await ir(z.pos, 0, 1.3, 3.0)
		else: mueve_raton(j.en_pantalla(z.position + Vector3(0, 1.1, 0))); clic(MOUSE_BUTTON_LEFT, true); await pasa(0.06); clic(MOUSE_BUTTON_LEFT, false); await pasa(0.4)
	clic(MOUSE_BUTTON_RIGHT, false); abajo["der"] = false; await pasa(0.2); pelea = antes
func usa(q: String, p: Vector2, cerca := 0.45) -> bool: ## va y aprieta cuando dice eso
	for k in 3:
		await limpia(); await ir(p, 0, cerca, 45.0); await nada(); if j.accion_texto().begins_with(q): await toque(KEY_E); await pasa(0.1); return true
	print("    quería ", q, " y dice '", j.accion_texto(), "' en ", j.tomero.pos, " ", j.tomero.estado); return false
func cosa(k: String, q: String, foto_ := "") -> void:
	var l: Vector3 = j.historia.lugar(k); var hecho := false
	for d: Vector2 in [Vector2(0, 0.9), Vector2(0.9, 0), Vector2(-0.9, 0), Vector2(0.7, 0.7), Vector2(-0.7, 0.7), Vector2(0, 0.5)]:
		if j._cercano(8.0) and j._cercano(8.0).estado != "quieto": await limpia()
		var p := Vector2(l.x, l.z) + d; if j.mundo.saca(p, 0.3).distance_to(p) > 0.05: continue
		await ir(p, 0, 0.25, 8.0); await nada(); var a: Array = j._accion(); if a and a[2] == q and Vector2(a[0].x, a[0].z).distance_to(Vector2(l.x, l.z)) < 0.2: hecho = true; await toque(KEY_E); await pasa(0.5); break
	ve("%s: %s (dice %s)" % [k, q, j.accion_texto()], hecho); if foto_: await foto(foto_)
	await pasa(0.3); ve("   habla", j.hud.hablando()); await nada()
func entra(n: String) -> void:

	var c: Vector3 = j.historia.lugar("casa_" + n); ve("va a la puerta de " + n, await ir(Vector2(c.x, 27.0), 0, 0.5, 60.0)); await ir(Vector2(c.x, 23.4), 0, 0.5, 9.0); await pasa(0.4); ve("entró: '%s'" % j.mundo.adentro(j.tomero.pos.x, j.tomero.pos.y), j.mundo.adentro(j.tomero.pos.x, j.tomero.pos.y) == n)
func sale(n: String) -> void: var c: Vector3 = j.historia.lugar("casa_" + n); ve("sale", await ir(Vector2(c.x, 28.6), 0, 0.5, 12.0))
func compuerta(k: int) -> void:
	var c: Dictionary = j.mundo.compuertas[k]; ve("compuerta %d" % (k + 1), await usa("ABRIR", Vector2(c.x, c.z - 2.6), 0.4)); await pasa(0.4); if k == 0: await foto("u-gira")
	await pasa(0.6); for i in 8:
		if j.historia.abiertas > k: break
		await limpia(); await ir(Vector2(c.x, c.z - 2.6), 0, 0.4, 5.0); await toque(KEY_E); await pasa(1.0)
	ve("   abierta (%d)" % j.historia.abiertas, j.historia.abiertas == k + 1)

var pelea := false
func uno() -> void:
	pelea = true; 	await foto("u-menu"); await desde(0); await pasa(2.0); await foto("u-vista"); await pasa(4.6); await foto("u-0"); ve("habla", j.hud.hablando()); await nada(); await pasa(0.5)
	await entra("tomero"); await nada(); await foto("u-casa")
	for k in [["radio", "ESCUCHAR"], ["foto", "MIRAR"], ["calendario", "MIRAR"], ["quinque", "MIRAR"], ["dulces", "MIRAR"], ["mate", "MIRAR"], ["damajuana", "MIRAR"], ["sombrero", "MIRAR"], ["pala", "MIRAR"], ["escopeta", "AGARRAR"], ["mochila", "AGARRAR"]]: await cosa(k[0], k[1])
	ve("tiene la escopeta y la mochila, %d + %d" % [j.tomero.cargada, j.tomero.cartuchos], j.tiene.escopeta and j.tiene.mochila and j.tomero.cartuchos == 13); await cosa("ventana", "MIRAR AFUERA", "u-ventana"); await pasa(6.0); await foto("u-casa2"); await sale("tomero")
	await usa("ABRIR", Vector2(85, j.mundo.compuertas[1].z - 2.6)); await pasa(0.3); await foto("u-seca"); ve("la segunda no anda antes que la primera", j.historia.abiertas == 0)
	await compuerta(0); await pasa(2.0); await foto("u-agua"); await compuerta(1); await entra("vecino"); await nada(); await foto("u-vecino")
	for k in [["nota", "LEER"], ["mancha", "MIRAR"], ["fotoVecino", "MIRAR"], ["ventanaRota", "MIRAR"], ["arañazos", "MIRAR"], ["alacena", "MIRAR"], ["juguete", "MIRAR"], ["mapa", "AGARRAR"], ["botiquin", "AGARRAR"]]: await cosa(k[0], k[1])
	ve("mapa y botiquín", j.tiene.mapa and j.botiquines == 1); await sale("vecino"); await compuerta(2)
	ve("la casa cerrada", await usa("ABRIR", Vector2(j.historia.lugar("casa_cerrada").x, 26.4))); await pasa(0.4); await foto("u-cerrada"); await nada(); var c: int = j.tomero.cartuchos; var l: Vector3 = j.historia.lugar("caja"); ve("la caja", await usa("AGARRAR", Vector2(l.x, l.z + 1.1))); ve("8 cartuchos: %d" % j.tomero.cartuchos, j.tomero.cartuchos == c + 8)
	print("    llega con vida ", j.tomero.vida, ", intentos ", j.intentos, ", cartuchos ", j.tomero.cartuchos, ", poseídos vivos ", j.poseidos.filter(func(z): return z.vivo()).size())
## Pelea como alguien más o menos hábil: se corre de los rastros, se agacha con el rojo y le tira al ojo.
func ente() -> void:
	await desde(1); await pasa(3.0); await foto("e-0"); await nada(); var H = j.historia; var E = H.ente; await compuerta(3); await foto("e-crecida"); var t := 0.0; var fotos := {}
	while E.vivo() and t < 240.0:
		await process_frame; t += 1.0 / 60.0; var T = j.tomero
		if E.mojado and not fotos.has("ola"): fotos.ola = 1; print("    la ola le dejó ", E.vida); ve("le pegó la ola", E.vida <= 23.0); await foto("e-ola")
		if not fotos.has(E.modo + str(E._bajo)) and E.t > 0.6: fotos[E.modo + str(E._bajo)] = 1; await foto("e-%s%s" % [E.modo, "-bajo" if E._bajo else ""])
		if T.estado == "colgado": if int(t * 60) % 7 == 0: await toque(KEY_SPACE); continue
		if T.estado == "agarrado": await toque(KEY_SPACE); continue
		if j._muerto > 0.0: continue
		if T.vida <= 2 and j.botiquines > 0 and E.modo == "quieto": await toque(KEY_H)
		var alto: bool = E.modo == "rayo" and not E._bajo and E.t > 1.2; if alto != T.agachado and T.estado == "libre": j.boton("agacha")
		var huye: bool = E.modo in ["agarra", "golpe"] and E.t > 0.5 and E.t < 1.2 or E.modo == "rayo" and E._bajo and E.t > 1.3 or E._charcos.any(func(q): return Vector2(q.o.position.x, q.o.position.z).distance_to(T.pos) < 1.4) or E._acido.size() > 0
		if huye: clic(MOUSE_BUTTON_RIGHT, false); abajo["der"] = false; var d: Vector2 = (T.pos - E.pos).normalized().orthogonal() * (1 if T.pos.y < 28.0 else -1); var s := Vector2(Vector3(d.x, 0, d.y).dot(j.der), -Vector3(d.x, 0, d.y).dot(j.cam.basis.y)); tecla(KEY_D, s.x > 0.3); tecla(KEY_A, s.x < -0.3); tecla(KEY_S, s.y > 0.3); tecla(KEY_W, s.y < -0.3); tecla(KEY_SHIFT, true); continue
		suelta(); if T.pos.distance_to(E.pos) > 9.0: await ir(E.pos + Vector2(7.0, 1.0), 0, 0.8, 1.0); continue
		if T.pos.distance_to(E.pos) < 5.0: await ir(E.pos + Vector2(8.0, 0.5), KEY_SHIFT, 0.8, 1.0); continue
		if T.cargada + T.cartuchos > 0 and E._cerrado <= 0.0 and T.estado == "libre" and not T.agachado: mueve_raton(j.en_pantalla(E.ojo())); clic(MOUSE_BUTTON_RIGHT, true); if T.abre < 9.0 and T.cargada > 0: clic(MOUSE_BUTTON_LEFT, true); await process_frame; clic(MOUSE_BUTTON_LEFT, false)
	ve("cayó en %.0f s, vida %.1f, intentos %d, cartuchos %d" % [t, j.tomero.vida, j.intentos, j.tomero.cartuchos + j.tomero.cargada], not E.vivo()); suelta(); clic(MOUSE_BUTTON_RIGHT, false); await pasa(1.0); await foto("e-muere1"); await pasa(1.2); await foto("e-muere2"); await pasa(3.0); await foto("e-muerto"); await pasa(6.5); await foto("e-sigue"); ve("sigue el Cap. 2", j.historia.va == 2 and j.tomero.pos.x < -47.0 and j.acaba <= 0.0)
func agarres() -> void:
	await desde(1); await nada(); j.historia._presentado = true; var E = j.historia.ente; j.tomero.pos = Vector2(-36, 29); await pasa(1.0)
	for q in ["pie", "cintura", "golpe", "escupe", "bajo", "alto"]:
		E._pone("quieto"); E._cd = 99.0; for b in E.brazos: b.modo = "suelto"
		j.tomero.vida = 6; j.tomero.pos = Vector2(-37.4, 30.5) if q == "golpe" else Vector2(-35.4, 29.5); await pasa(1.8); E.ataca_con(q); await pasa(0.6); await foto("g-%s-1" % q); await pasa(0.55 if q not in ["bajo", "alto"] else 1.45); await foto("g-%s-2" % q); await pasa(0.7); await foto("g-%s-3" % q); print("    ", q, ": ", j.tomero.estado, " vida ", j.tomero.vida)
		if q in ["pie", "cintura"]:
			ve("lo agarra", j.tomero.estado == "colgado" or j.tomero.vida < 6); for i in 14: if j.tomero.estado == "colgado": await toque(KEY_SPACE)
		else: ve("lastima", j.tomero.vida < 6)
		await pasa(0.3); ve("queda libre: " + j.tomero.estado, j.tomero.estado != "colgado"); E._cd = 99.0; await pasa(1.5) # entre una y otra, que no ataque por su cuenta
func vidas() -> void:
	await desde(1); await nada(); j.historia._presentado = true; var E = j.historia.ente; j.tomero.pos = Vector2(-36, 29); await pasa(1.0); E._al_cuerpo(5.0, E.ojo(), 5); var v: float = E.vida
	for i in 3:
		j.tomero.vida = 1; j.tomero._intocable = 0.0; j.tomero.hiere(3); await pasa(1.4); await foto("v-cae"); await pasa(3.0); ve("intentos %d, en %s, Ente %.0f" % [j.intentos, j.tomero.pos, E.vida], j._muerto <= 0.0 and (E.vida == v if i < 2 else E.modo == "dormido" and j.intentos == 3 and not j.tiene.escopeta))
	await pasa(1.0); await foto("v-otra")
func grito() -> bool: return j.son._voces.any(func(v): return v.playing and v.stream.resource_path.ends_with("grito-ahogado.ogg"))
## La cinemática del comienzo: sale al elegir el Cap. 1, sin grito ni cartel; al terminar se ve el juego, con los dos. No sale al reintentar ni al seguir una partida.
func inicial() -> void:
	ve_inicial = true; await desde(0); var C = j.historia.inicial; var p: Vector2 = j.tomero.pos; ve("arranca con el Cap. 1", C.tapa()); suena("valle.ogg"); tecla(KEY_A, true); await pasa(4.0); tecla(KEY_A, false); ve("el juego queda quieto", p == j.tomero.pos); await foto("i-anda")
	await toque(KEY_E); ve("un toque no la saltea", C.tapa()); await pasa(0.2); await foto("i-saltea"); await pasa(3.5); ve("y se le pasa", C._pide <= 0.0); j._pausa(true); var t0: float = C.t; await pasa(1.0); ve("con la pausa se frena", C.t == t0 and not C.visible); j._pausa(false)
	while C.t < 36.0 and C.tapa(): await process_frame
	ve("todavía sin grito ni cartel", C.tapa() and not grito() and j.hud._cap_t > 5.4); await foto("i-fin"); var m: float = j.son._musica.get_playback_position()
	while C.tapa(): await process_frame
	ve("termina a los %.2f s" % (C.IMAGEN), true); await pasa(0.5); await foto("i-funde"); await pasa(0.7); ve("grita, con el juego a la vista", grito() and C.fase == "no" and not C.visible and j._negro == 0.0); ve("el cartel", j.hud._cap_t < 2.0); suena("valle.ogg"); ve("la música no volvió a empezar", j.son._musica.get_playback_position() >= m); await foto("i-juego")
	await pasa(5.5); ve("habla", j.hud.hablando()); await nada(); var g: Dictionary = JSON.parse_string(JSON.stringify(j.estado())); j.tomero.vida = 1; j.tomero._intocable = 0.0; j.tomero.hiere(3); await pasa(6.0); ve("al reintentar no se repite", not C.tapa())
	j.adentro = true; j.trae = {"capitulo": 1, "sigue": g}; j.son._voces.all(func(v): v.stop(); return true); j._entra(); await pasa(1.5); ve("al seguir la partida, tampoco", not C.tapa() and not grito() and j.hud._cap_t > 5.4)
	j.trae = {"capitulo": 1}; j._entra(); await pasa(1.0); ve("con NUEVA PARTIDA sale", C.tapa()); await toque(KEY_E); await toque(KEY_E); ve("dos toques la saltean", not C.tapa()); await pasa(1.3); ve("y va el grito", grito() and C.fase == "no")
## La cinemática del Ente: entra al verlo, el juego queda quieto, la música de la pelea arranca cuando termina, no se repite y se puede saltear.
func cine() -> void:
	await desde(1); await nada(); var C = j.historia.cine; var E = j.historia.ente; await pasa(5.0); ve("lejos no arranca", C.fase == "no" and E.modo == "dormido"); await ir(Vector2(-25.0, 29), 0, 0.5, 9.0)
	ve("arranca al verlo, a %.1f m" % j.tomero.pos.distance_to(E.pos), C.tapa()); var p: Vector2 = j.tomero.pos; await pasa(5.0); suelta(); ve("el juego queda quieto", p == j.tomero.pos and E.t < 0.1); suena("cinematica.ogg"); await foto("k-anda")
	await toque(KEY_E); await foto("k-saltea"); ve("un toque no la saltea", C.fase == "anda"); await pasa(4.0); ve("y se le pasa", C._pide <= 0.0); j._pausa(true); var t0: float = C.t; await pasa(2.0); ve("con la pausa se frena", C.t == t0 and not C.visible); j._pausa(false)
	while C.tapa() and C.t < 16.0: await process_frame
	await pasa(0.5); ve("grita, con la música abajo", C._grito != null and j.son._vol < 0.2); while C.fase == "anda": await process_frame
	ve("vuelve al juego", not j.historia.quieta() and E.modo == "quieto"); await pasa(1.2); await foto("k-vuelve"); ve("sigue la música de la cinemática", j.son._suena.ends_with("cinematica.ogg")); await pasa(3.0); ve("no atacó todavía", E.modo == "quieto"); ve("la música volvió", j.son._vol > 0.6); await pasa(0.8); suena("titiritero.ogg"); ve("ya no tapa nada", C.fase == "no" and not C.visible)
	j.tomero.vida = 1; j.tomero._intocable = 0.0; j.tomero.hiere(3); await pasa(6.0); ve("al reintentar no se repite", not C.tapa() and E.despierto())
	j.titulo = 1.0; j.elegido = 1; j._arranco = true; await pasa(3.0); await nada(); j.tomero.pos = Vector2(-25, 29); await pasa(1.0); ve("desde el menú, otra vez", C.fase == "anda"); await toque(KEY_E); await toque(KEY_E); ve("dos toques la saltean", not C.tapa()); suena("titiritero.ogg"); await pasa(1.0); ve("y queda el juego", C.fase == "no" and E.despierto()); await foto("k-pelea")
## La del avión llegando al Gambarte: entra al ver la cancha, se frena con la pausa, vuelve ya en la última, no se repite en ese viaje y se puede saltear.
func _hasta_la_cancha(q: IsoVVuelo) -> void:
	q.dist = q.pista().x - 980.0; q._pone_lugar(2); q.y = 90.0; for i in 400: if not j.historia.tapa(): await process_frame
func llegada() -> void:
	await desde(4); var q: IsoVVuelo = j.historia.vuelo; var C: IsoVLlegada = j.historia.llegada; await pasa(2.0); ve("al salir no arranca", C.fase == "no"); await _hasta_la_cancha(q)
	ve("arranca al ver la cancha", C.tapa()); await pasa(6.0); var d: float = q.dist; await foto("g-anda"); await pasa(1.0); ve("el avión queda quieto", q.dist == d); suena("alba.ogg"); ve("la música salta a la parte que va con el video", j.son._musica.get_playback_position() >= C.DESDE - 0.1)
	await toque(KEY_E); ve("un toque no la saltea", C.fase == "anda"); await foto("g-saltea"); await pasa(4.0); ve("y se le pasa", C._pide <= 0.0); j._pausa(true); var t0: float = C.t; await pasa(1.0); ve("con la pausa se frena", C.t == t0 and not C.visible); j._pausa(false)
	while C.tapa(): await process_frame
	ve("termina a los %.1f s" % C.SEGUNDOS, C.fase == "cola"); await pasa(0.1); ve("vuelve en la última, a %d px" % (q.pista().x - q.dist), q.pista().x - q.dist < 425.0 and q.fuego == 0.0); await pasa(1.0); await foto("g-vuelve"); ve("ya no tapa nada", C.fase == "no" and not C.visible)
	q.dist = q.pista().x - 980.0; await pasa(3.0); ve("no se repite en el viaje", not C.tapa() and q._visto)
	j.titulo = 1.0; j.elegido = 4; j._arranco = true; await pasa(3.0); await nada(); await _hasta_la_cancha(q); await pasa(1.0); ve("en otro viaje, otra vez", C.fase == "anda"); await toque(KEY_E); await toque(KEY_E); ve("dos toques la saltean", not C.tapa()); await pasa(1.0); ve("y queda el juego", C.fase == "no" and q.fuego == 0.0)
## Qué música suena en cada momento.
func suena(n: String) -> void: ve("suena %s" % n, j.son._suena == "res://musica/%s" % n and j.son._musica.playing and j.son._musica.stream.get_length() > 20.0)
func musica() -> void:
	j.empieza_en(1); j.titulo = 0.0; j.historia.arranca(1); suena("valle.ogg"); for i in 2: j.historia.inicial.toca()
	await pasa(1.2); ve("empieza con el grito debajo del agua", j.son._voces.any(func(v): return v.playing and v.stream.resource_path.ends_with("grito-ahogado.ogg"))); await pasa(3.8); suena("valle.ogg"); var E = j.historia.ente; E._pone("quieto"); j.historia.desperto(); await pasa(2.0); suena("titiritero.ogg")
	j.intentos = 1; j.historia.otra_vez(); await pasa(0.3); suena("valle.ogg"); var g: Dictionary = JSON.parse_string(JSON.stringify(j.estado())); ve("lo guardado es del 1", int(g.va) == 1)
	j.historia.pasa_al_dos(); j.historia.tema(); await pasa(0.3); suena("galpon.ogg"); j.historia.arranca(22); await pasa(0.5); suena("alba.ogg"); print("    largos ", load("res://musica/valle.ogg").get_length(), " ", load("res://musica/titiritero.ogg").get_length())
func agua() -> void: ## la crecida, sin pelear
	await desde(1); await nada(); for z in j.poseidos: z.pos = Vector2(150, 60)
	await compuerta(3); for i in 5: await pasa(0.7); await foto("w-%d" % i); print("    ", j.mundo.llega)
func dedo(i: int, p: Vector2, si: bool) -> void: var e := InputEventScreenTouch.new(); e.index = i; e.position = p; e.pressed = si; Input.parse_input_event(e)
func corre_dedo(i: int, p: Vector2) -> void: var e := InputEventScreenDrag.new(); e.index = i; e.position = p; Input.parse_input_event(e)
func boton(n: String) -> void:
	for b in j.controles.botones(): if b[0] == n: dedo(5, b[1], true); await pasa(0.08); dedo(5, b[1], false); await pasa(0.08); return
	ve("está el botón " + n, false)
func dedos() -> void: ## con el teléfono: sin la escopeta pega; con ella, TIRAR sostenido apunta y al soltar dispara
	dedo(0, Vector2(300, 60), true); dedo(0, Vector2(300, 60), false); await pasa(0.3); await foto("d-menu"); var p: Vector2 = j.opciones()[0].get_center(); dedo(0, p, true); await pasa(0.05); dedo(0, p, false); await pasa(1.6); ve("empieza", j.titulo <= 0.0); await pasa(7.0); await foto("d-habla")
	for i in 20: if j.hud.hablando(): p = j.hud.size * Vector2(0.5, 0.75); dedo(0, p, true); await pasa(0.05); dedo(0, p, false); await pasa(0.15)
	ve("pasa el diálogo", not j.hud.hablando()); await pasa(0.5); print("    ", j.controles.botones().map(func(b): return b[3])); await foto("d-manos"); await boton("golpe"); ve("pega", j.tomero.estado == "golpe"); await pasa(1.0)
	var c: Vector2 = j.controles.lugar_palanca(); var a: Vector2 = j.tomero.pos; dedo(1, c, true); corre_dedo(1, c + Vector2(-90, -60)); await pasa(1.0); ve("camina", a.distance_to(j.tomero.pos) > 1.0); dedo(1, c, false)
	j.empieza_en(11); j.historia._presentado = true; await pasa(1.5); j.tomero.pos = Vector2(-34.5, 29); await pasa(1.2); print("    ", j.controles.botones().map(func(b): return b[3])); await foto("d-ente"); var E = j.historia.ente; E._cd = 99.0; E._pone("quieto"); var k: int = j.tomero.cargada; var v: float = E.vida
	dedo(5, j.controles.lugar_tiro(), true); await pasa(1.2); ve("apunta", j.tomero.apunta); await foto("d-apunta"); dedo(5, j.controles.lugar_tiro(), false); await pasa(0.3); ve("tira al soltar y le da: %.1f de %.1f" % [E.vida, v], j.tomero.cargada == k - 1 and E.vida < v)
## El Cap. 2 en tierra: la nave, la avioneta seca, el galpón, los dos bidones y los refuerzos.
func dos() -> void:
	pelea = true; await desde(2); await pasa(2.2); await foto("c-titulo"); await pasa(2.0); await nada(); var a: Vector2 = j.historia.pista.pos + Vector2(2.6, 2.2); ve("sale para el oeste", await ir(Vector2(-68, 28.6), 0, 0.8)); print("    ", j._hechos, j.hud.vista, j.hud.vista_t); await pasa(1.0); await foto("c-nave1"); await pasa(3.0); await foto("c-nave2"); ve("vio la nave", j._hechos.has("nodriza")); await nada(); await pasa(3.0)
	ve("sube al norte", await ir(Vector2(-84, 5), 0, 1.0, 60.0)); await foto("c-senda"); ve("la avioneta", await usa("AVIONETA", a, 0.6)); await pasa(0.4); await foto("c-avioneta"); await nada()
	for v in 2:
		ve("va al galpón", await ir(Vector2(-150, -50), 0, 0.6, 70.0)); if v == 0: await foto("c-galpon0")
		await ir(Vector2(-150, -55), 0, 0.5, 8.0); await nada(); await pasa(0.5)
		if v == 0:
			await foto("c-galpon"); for k in [["pizarron", "LEER"], ["campera", "AGARRAR"], ["fotoPiloto", "MIRAR"], ["carta", "AGARRAR"], ["banco", "MIRAR"], ["cartuchos", "AGARRAR"], ["tambor", "MIRAR"], ["tractor", "MIRAR"], ["baba", "MIRAR"]]: await cosa(k[0], k[1])
			ve("la campera", j.tiene.campera)
		await cosa("bidon%d" % v, "AGARRAR"); ve("lo lleva a la espalda", j.tomero.lleva == "nafta"); await ir(Vector2(-150, -50), 0, 0.6, 12.0); await pasa(0.4); await foto("c-bidon%d" % v); if v == 1: ve("vienen más", j.historia.refuerzos)
		for k in 30:
			await nada(); if j._muerto > 0.0: ve("no se muere", false); break
			if j.tomero.lleva == "" and j.historia._tirado and not (j._cercano(8.0) and j._cercano(8.0).estado in ["busca", "ataca"]): await ir(Vector2(j.historia._tirado.position.x, j.historia._tirado.position.z), 0, 0.7, 10.0); await toque(KEY_E); await pasa(0.3)
			elif j._cercano(5.0) and j.tomero.lleva != "":
				j.boton("golpe"); await pasa(0.2); await foto("c-suelta")
			elif await ir(a, 0, 0.6, 3.0): break
		ve("carga: " + j.accion_texto(), j.accion_texto() == "CARGAR NAFTA"); await toque(KEY_E); await pasa(1.0); await foto("c-carga%d" % v); await pasa(1.8); ve("%d litros" % (j.historia.cargados * 20), j.historia.cargados == v + 1); await nada()
	print("    vida ", j.tomero.vida, " cartuchos ", j.tomero.cartuchos); await cabina_()
func lleno() -> void: await desde(3); await pasa(0.6); await cabina_()
func cabina_() -> void:
	var a: Vector2 = j.historia.pista.pos + Vector2(2.6, 2.2); ve("sube", await usa("SUBIR", a, 0.6)); await nada(); await pasa(2.5); var C = j.historia.cabina; ve("la cabina", C.abierta); await foto("k-0"); await nada(); await pasa(1.0); await foto("k-1")
	for q in ["ckPista", "ckGps", "ckArranque", "ckLlave", "ckGps", "ckNafta", "ckMapa", "ckCebador", "ckAcel"]: await toca_en(q); ve(q, j.hud.hablando()); await nada()
	await foto("k-2"); await toca_en("ckArranque"); await pasa(0.5); await foto("k-gira"); await pasa(0.7); ve("arranca", C.motor); await foto("k-anda"); await nada(); await pasa(1.4); await foto("k-calienta"); for i in 60: if j.historia.pista.fase != "giro": await pasa(0.5)
	await pasa(3.0); await foto("k-giro"); for i in 60: if C.fase != "pista" or not C.abierta: await pasa(0.5)
	await pasa(1.0); await nada(); await pasa(0.3); ve("a alinearse", C.fase == "pista"); await foto("k-alinea"); var t := 0
	while C.fase == "pista" and t < 1500: t += 1; tecla(KEY_D, C.corrida > 1.5); tecla(KEY_A, C.corrida < -1.5); await process_frame
	suelta(); ve("derecha en %.0f s" % (t / 60.0), C.fase != "pista"); await nada(); await pasa(0.6); await nada(); await pasa(0.4); ve("elige: " + C.fase, C.fase == "elige"); await foto("k-elige"); await toque(KEY_A); await pasa(0.2); await toque(KEY_E); await pasa(0.4); await nada(); await pasa(3.2); await foto("k-corre"); await pasa(2.0); await foto("k-sube"); await pasa(1.4); await foto("k-sube2"); await pasa(3.0); ve("vuela al sur", j.historia.vuelo.activo and j.historia.vuelo.destino == "S"); await foto("k-vuela")
func toca_en(q: String) -> void:
	var C = j.historia.cabina; for i in C.cosas().size(): if C.cosas()[i][0] == q: raton = j.hud._ko + C.cosas()[i][3].get_center() * j.hud._kk; clic(MOUSE_BUTTON_LEFT, true); await pasa(0.05); clic(MOUSE_BUTTON_LEFT, false); await pasa(0.25)

## El vuelo entero: mantiene la altura, abre las aletas si calienta, y baja en la huella. "mal": primero lo deja recalentar abajo y se quema.
func norte() -> void: await _vuelo(4, "n")
func sur() -> void: await _vuelo(5, "s")
func cruza() -> void: # mal volado: a fondo y pegado al piso, tiene que prenderse, caerse y volver a intentar
	await desde(4); var q: IsoVVuelo = j.historia.vuelo; await pasa(1.0); tecla(KEY_D, true); tecla(KEY_S, true); var t := 0.0; while q.y < 140.0: await pasa(0.05)
	tecla(KEY_S, false); while q.fuego == 0.0 and t < 40.0: tecla(KEY_W, q.y > 160.0); await pasa(0.05); t += 0.05
	ve("se prende, abajo y recalentado, a los %d s" % t, q.fuego > 0.0); suelta(); await foto("v-fuego"); t = 0.0; while q.estalla == 0.0 and t < 9.0: await pasa(0.05); t += 0.05
	ve("revienta", q.estalla > 0.0); await pasa(0.3); await foto("v-revienta"); await pasa(5.0); ve("vuelve a intentar", q.fuego == 0.0 and q.avioneta.visible and q.y < 120.0); await foto("v-vuelve")
	q.temp = 95.0; while not q.humo and t < 60.0: tecla(KEY_W, q.y > 60.0); tecla(KEY_D, true); await pasa(0.05); t += 0.05
	ve("arriba, recalentado, solo humea", q.humo and q.fuego == 0.0); await pasa(1.0); await foto("v-humo"); suelta()
	q._visto = true; q.dist = q.pista().x - 300.0; q._pone_lugar(2); q.y = 70.0; tecla(KEY_D, true); t = 0.0; while not q._dicho.has("otraVuelta") and t < 30.0: tecla(KEY_W, q.y > 90.0); await pasa(0.05); t += 0.05
	suelta(); ve("si se pasa, da otra vuelta", t < 30.0); await pasa(3.0); ve("y vuelve a tener la huella adelante", q.dist < q.pista().x)
func _vuelo(k: int, s: String) -> void:
	await desde(k); var q: IsoVVuelo = j.historia.vuelo; ve("vuela", q.activo); var t := 0.0; var f := 0; var tope := 0.0; var salen := {}
	while q.fin == 0.0 and t < 260.0:
		var lejos := q.pista().x - q.dist; var a := 95.0; var baja := lejos < 330.0 and q.cual == 2 and q._sigue < 0.0
		if baja: a = 150.0 if lejos > 0.0 else 190.0
		tecla(KEY_A, lejos < 700.0 and q.cual == 2); tecla(KEY_W, q.y > a + 5.0 and not (baja and lejos < 20.0)); tecla(KEY_S, q.y < a - 12.0 and q.vy < 40.0); tecla(KEY_SPACE, q.temp > 70.0 and not baja and q.y < 110.0)
		await pasa(0.05); t += 0.05; tope = maxf(tope, q.temp); if q.linea: salen[q.linea] = true
		if int(t / 9.0) > f: f = int(t / 9.0); await foto("v%s-%02d" % [s, f]); print("    %d s  lugar %d  %d m  %d m de alto  %d°  %s" % [t, q.cual + 1, q._u(), q.alto(), q.temp, q.linea])
		if q._sigue >= 0.0 and q._nube > 0.45 and q._nube < 0.52: await foto("v%s-nube%d" % [s, q.cual])
	suelta(); ve("aterriza a los %d s, el motor llegó a %d°" % [t, tope], q.fin > 0.0); for l in salen: print("      ", l)
	await foto("v%s-toca" % s); await pasa(3.5); await foto("v%s-para" % s); await pasa(8.0); await foto("v%s-fin" % s); ve("termina el capítulo", j.acaba > 0.9); await toque(KEY_ENTER); await pasa(0.5); ve("vuelve al menú", j.titulo > 0.0 and not q.activo and j.ppm == 26.0); await pasa(1.0); await foto("v%s-menu" % s)
func dedosvuelo() -> void: ## volar con el teléfono
	j.controles.dedos = true; j.titulo = 0.0; j.empieza_en(22); await pasa(1.5); var q: IsoVVuelo = j.historia.vuelo; var y0: float = q.y; var c: Vector2 = j.controles.lugar_palanca(); dedo(1, c, true); corre_dedo(1, c + Vector2(60, -90)); await pasa(0.8); ve("sube y acelera", q.y < y0 and q.v > 80.0); var b: Array = j.controles.botones()[0]; dedo(5, b[1], true); await pasa(0.4); ve("abre las aletas", q.aletas); await foto("d-vuela"); dedo(5, b[1], false); dedo(1, c, false); await pasa(0.2); ve("las cierra", not q.aletas)
# ---------- el sigilo ----------
## Deja a uno solo, parado ahí y mirando para ese lado, y a Tomero donde diga.
func _uno_solo(p: Vector2, mira: Vector2, yo: Vector2, bajo: bool) -> IsoVPoseido:
	for z in j.poseidos: z.queue_free()
	j.poseidos.clear(); var z: IsoVPoseido = j.suma("poseido", p); z.mira = mira; z.ocupa("mira", p + mira * 6.0); j.tomero.pos = yo; j.tomero.agachado = bajo; j.tomero.mira = (p - yo).normalized(); j.tomero.vida = 6; await pasa(0.4); return z
func _cuanto(p: Vector2, mira: Vector2, yo: Vector2, bajo: bool) -> float: var z := await _uno_solo(p, mira, yo, bajo); z._cab = Vector2.ZERO; return z.cuanto_ve(yo)
func sigilo() -> void:
	await desde(0); await pasa(6.6); await nada(); await pasa(6.0); await nada(); var M: IsoVMundo = j.mundo
	j.tomero.pos = Vector2(114.5, 28.6); await pasa(1.2); await foto("s-aparece"); await pasa(1.0); ve("explica cómo se hace: " + j.hud._ayuda, j._hechos.has("sigilo") and "ATACAR" not in j.hud._ayuda); await foto("s-ayuda"); await pasa(3.0); await foto("s-despues")
	var z = j.poseidos[1]; ve("la del fuego lo mira: %s" % z.tarea, z.tarea == "mira" and z.estado == "quieto"); await toque(KEY_C); ve("se agacha", j.tomero.agachado); ve("llega por atrás", await ir(z.pos - z.mira * 1.1, 0, 0.35, 20.0)); await pasa(0.2)
	ve("dice MATAR (%s, ella %s)" % [j.accion_texto(), z.estado], j.accion_texto() == "MATAR"); await foto("s-matar"); await toque(KEY_E); await pasa(0.8); await foto("s-ahorca"); await pasa(2.2); ve("murió sin que nadie se entere", not z.vivo() and not j.poseidos.any(func(q): return q.sabe)); await foto("s-muerta"); ve("queda anotada", j._muertos.has(1)); ve("libre: " + j.tomero.estado, j.tomero.estado == "libre")
	# dónde se esconde uno: a cinco metros, de frente
	var x := 60.0; var zanja := Vector2(x, M.acequia(x)); var de := Vector2(x + 4.0, zanja.y - 3.0); var al := (zanja - de).normalized(); var yo := Vector2(48.0, 28.5) # lejos de los faroles
	ve("parado en el camino lo ve", await _cuanto(yo + Vector2(5, 0), Vector2.LEFT, yo, false) > 0.0); ve("agachado, a cinco metros, no", await _cuanto(yo + Vector2(5, 0), Vector2.LEFT, yo, true) == 0.0)
	ve("parado en la acequia lo ve", await _cuanto(de, al, zanja, false) > 0.0); de = zanja + (de - zanja).normalized() * 2.8; ve("agachado en la acequia, a menos de tres metros, no", await _cuanto(de, al, zanja, true) == 0.0); await foto("s-acequia"); ve("si se asoma, sí", await _cuanto(zanja + (de - zanja).normalized() * 1.5, al, zanja, true) > 0.0)
	z = await _uno_solo(yo + Vector2(5.5, 0), Vector2.LEFT, yo, false); await pasa(2.0); ve("de frente y parado, lo descubre: " + z.estado, z.sabe); await foto("s-lo-vio")
	# el agua que llega los distrae
	z = await _uno_solo(Vector2(100.0, 29.5), Vector2.LEFT, Vector2(119.0, 28.0), true); j.historia._abrio(0); var fue := false; for i in 80: await pasa(0.1); fue = fue or z.estado in ["atento", "duda"]
	ve("el agua de la acequia lo distrae", fue); await pasa(3.5); print("    quedó ", z.estado, " en ", z.pos); await foto("s-agua"); ve("y no sabe de Tomero", not z.sabe)
	var agua := Vector2(110.0, M.acequia(110.0)); z = await _uno_solo(agua + Vector2(-4.5, -3.0), Vector2.LEFT, agua, false); tecla(KEY_D, true); await pasa(1.6); suelta(); ve("caminar por el agua hace ruido: " + z.estado, z.estado != "quieto")
	# con el teléfono
	z = await _uno_solo(Vector2(80, 28.5), Vector2.LEFT, Vector2(81.1, 28.5), true); dedo(0, Vector2(300, 60), true); dedo(0, Vector2(300, 60), false); await pasa(0.2); var b: Array = j.controles.botones().map(func(q): return q[3]); ve("sin escopeta, el botón dice ATACAR: %s" % [b], b[0] == "ATACAR"); await foto("s-celu"); await boton("golpe"); await pasa(3.0); ve("y lo mata", not z.vivo())
	j.tiene.escopeta = true; j.tomero.cargada = 2; z = await _uno_solo(Vector2(80, 28.5), Vector2.LEFT, Vector2(81.1, 28.5), true); b = j.controles.botones().map(func(q): return q[3]); ve("con escopeta, TIRAR pasa a ATACAR: %s" % [b], b[0] == "ATACAR" and not "TIRAR" in b); await foto("s-celu2"); await boton("tira"); await pasa(3.0); ve("lo mata sin gastar cartuchos", not z.vivo() and j.tomero.cargada == 2)
	z = await _uno_solo(Vector2(92, 28.5), Vector2.LEFT, Vector2(81.1, 28.5), true); await boton("tira"); await pasa(0.5); ve("lejos, tira: %d" % j.tomero.cargada, j.tomero.cargada == 1); await pasa(2.0); ve("y el tiro lo trae: " + z.estado, z.estado != "quieto")
func sigilo_dos() -> void:
	await desde(2); await pasa(4.5); await nada(); for i in j.poseidos.size(): var q = j.poseidos[i]; print("    ", q.tipo, " ", q.tarea, " ", q.pos)
	var z = j.poseidos[4]; j.tomero.pos = Vector2(-155.0, -46.0); await pasa(2.0); await foto("s2-galpon"); ve("golpea la chapa: " + z.ahora, z.ahora == "golpea"); await toque(KEY_C); await ir(z.pos - z.mira * 1.1, 0, 0.35, 15.0); await pasa(0.2); ve("dice MATAR: " + j.accion_texto(), j.accion_texto() == "MATAR"); await toque(KEY_E); await pasa(3.0); ve("la mata", not z.vivo()); await foto("s2-muerta")
	j.historia.bidones = 2; j.tomero.pos = Vector2(-144.5, -48.5); j.tomero.agachado = true; await pasa(0.3); ve("vienen más, sin saber dónde está", j.historia.refuerzos and j.poseidos.slice(5).all(func(q): return q.estado == "duda" and not q.sabe)); await nada(); await pasa(6.0); await foto("s2-refuerzos"); print("    ", j.poseidos.slice(5).map(func(q): return [q.estado, q.pos, q.sabe]))
func sigilo_pega() -> void: ## si Tomero no hace nada, lo lastiman
	await desde(0); await pasa(6.6); await nada(); await pasa(6.0); await nada(); var z := await _uno_solo(Vector2(90, 28.5), Vector2.LEFT, Vector2(86, 28.5), false); var l := {}
	for i in 40: if j._muerto <= 0.0 and j.tomero.vida > 3.0: l[z.estado] = 1; await pasa(0.5)
	print("    pasó por ", l.keys()); ve("lo lastimó: %.1f" % j.tomero.vida, j.tomero.vida < 6.0 or j._muerto > 0.0 or j.intentos < 3)
