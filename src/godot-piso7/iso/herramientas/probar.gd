extends SceneTree
# Juega sola, con teclas y mouse de verdad: godot --path . --fixed-fps 60 -s herramientas/probar.gd -- caso [carpeta]
var j: Node
var dir := "/tmp/f"
var abajo := {}
var reloj := 0.0
var fallas := 0
var ult := 0

func _init() -> void:
	var a := OS.get_cmdline_user_args(); if a.size() > 1: dir = a[1]
	RenderingServer.render_loop_enabled = false; seed(int(OS.get_environment("SEMILLA")) if OS.get_environment("SEMILLA") else 7); j = load("res://iso/juego.tscn").instantiate(); root.add_child(j); if j.get_script() == null or not "titulo" in j: print("FALLA: no compila"); quit(1); return
	await pasa(1.5); raton = j.opciones()[0].get_center(); clic(MOUSE_BUTTON_LEFT, true); await pasa(0.05); clic(MOUSE_BUTTON_LEFT, false); await pasa(2.0); ve("empieza", j.titulo <= 0.0)
	if a[0] in ["viaje", "casa", "pelea", "galope", "dedos", "pasto", "video", "mira", "campo", "lupa", "signos", "sigilo", "sigilo_dedos", "a_pie", "patio"]: j.historia.acomoda(0); j._guarda.va = 0; j._hechos.llego = true; j._hechos.tuBaja = true; j.hud._dice = []; j.foco = j.tomero.position; await pasa(0.3)
	await call(a[0]); print(a[0], ": ", "BIEN" if fallas == 0 else "%d FALLAS" % fallas); quit()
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
	var g := AStarGrid2D.new(); g.region = Rect2i(Vector2i.ZERO, n); g.cell_size = Vector2(0.4, 0.4); g.offset = m; g.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES; g.update(); var r := 0.55 if j.tomero.montado else 0.27
	for y in n.y: for x in n.x: var q := m + Vector2(x, y) * 0.4; if not (absf(q.x - 12.6) < 0.25 and absf(q.y + 30.7) < 1.0) and j.mundo.saca(q, r).distance_to(q) > 0.02: g.set_point_solid(Vector2i(x, y), true)
	for c in [de, a]: g.set_point_solid(Vector2i((c - m) / 0.4 + Vector2(0.5, 0.5)), false)
	var l := Array(g.get_point_path(Vector2i((de - m) / 0.4 + Vector2(0.5, 0.5)), Vector2i((a - m) / 0.4 + Vector2(0.5, 0.5)), true)); return l.slice(2) if l.size() > 3 else []
## Va hasta un punto apretando W, A, S y D. ritmo: KEY_CTRL paso, KEY_SHIFT rápido, 0 normal.
func ir(p: Vector2, ritmo := 0, cerca := 1.0, limite := 40.0) -> bool:
	ruta = []; for i in int(limite * 60.0):
		var d: Vector2 = p - j.tomero.pos; if d.length() < cerca: suelta(); return true
		if j.tomero.montado and j.tomero.pos.y > -13.0: ruta = [] # a caballo va derecho, como lo llevaría alguien
		elif i % 40 == 0 and d.length() > 1.2: ruta = busca(j.tomero.pos, p)
		while not ruta.is_empty() and ruta[0].distance_to(j.tomero.pos) < 0.45: ruta.remove_at(0)
		if not ruta.is_empty(): d = ruta[0] - j.tomero.pos
		var s := Vector2(Vector3(d.x, 0, d.y).dot(j.cam.basis.x), -Vector3(d.x, 0, d.y).dot(j.cam.basis.y) * 1.0).normalized(); tecla(KEY_D, s.x > 0.38); tecla(KEY_A, s.x < -0.38); tecla(KEY_S, s.y > 0.38); tecla(KEY_W, s.y < -0.38); tecla(KEY_SHIFT, ritmo == KEY_SHIFT); tecla(KEY_CTRL, ritmo == KEY_CTRL)
		if j.hud.hablando() and i % 60 == 0: toque(KEY_E)
		await process_frame
	suelta(); print("    no llegó a ", p, ", quedó en ", j.tomero.pos); return false
func _process(_d: float) -> bool:
	if j and j.tomero and j.tomero.vida != ult: ult = j.tomero.vida; if "-v" in OS.get_cmdline_user_args(): print("    vida ", ult, " en ", j.tomero.pos, " ", j.tomero.estado)
	return false
func despiertos() -> int: return j.poseidos.filter(func(z): return z.vivo() and not z.manso() and z.grupo == "manada").size()
func nada() -> void: for i in 8: if j.hud.hablando(): await toque(KEY_E); await pasa(0.3)

func viaje() -> void:
	for z in j.poseidos: if z.grupo == "campo": z.pos = Vector2(-55, 55) # este caso mira el caballo, no la pelea
	ve("llega al caballo", await ir(j.caballo.pos + Vector2(1.0, 1.0), 0, 0.5)); ve("ofrece montar", j.accion_texto() == "MONTAR"); await foto("p-montar"); await toque(KEY_E); ve("monta", j.tomero.montado); await pasa(0.6); await foto("p-montado"); ve("habla", j.hud.hablando()); await nada()
	for p in [[-9, 38, 0], [-2, 27.5, 0]]: ve("va a %s" % [p], await ir(Vector2(p[0], p[1]), p[2], 1.5))
	await foto("p-trote"); await pasa(1.5); ve("frena solo", j.caballo.v < 0.3); await nada(); await toque(KEY_E); ve("baja", not j.tomero.montado); ve("va a la ermita", await ir(Vector2(2.2, 30.4), 0, 0.5)); await nada(); ve("ofrece mirar: " + j.accion_texto(), j.accion_texto() == "MIRAR"); await toque(KEY_E); await pasa(0.8); await foto("p-ermita"); await nada()
	await toque(KEY_F); await pasa(5.0); ve("el caballo viene", j.caballo.pos.distance_to(j.tomero.pos) < 4.0); await ir(j.caballo.pos, 0, 1.7); await toque(KEY_E); ve("vuelve a montar", j.tomero.montado); print("    ", j.tomero.pos, j.caballo.pos, j.tomero.estado, " ", j.tomero.vida, " ", j._cercano(5.0) != null); await nada()
	for p in [[5, 17.5], [5, 9], [13, 6]]: ve("al paso %s" % [p], await ir(Vector2(p[0], p[1]), KEY_CTRL, 1.3))
	await foto("p-manada"); ve("al paso no los despierta: %s" % [j.poseidos.filter(func(z): return z.grupo == "manada" and not z.manso()).map(func(z): return [z.estado, z.tarea, z.sabe, z.pos.round(), snappedf(z.pos.distance_to(j.tomero.pos), 0.1)])], despiertos() <= 1)
	for p in [[19, -2], [20, -11], [20, -17]]: ve("galopa a %s" % [p], await ir(Vector2(p[0], p[1]), KEY_SHIFT, 1.6))
	await foto("p-porton"); ve("llega a la casa", j._hechos.has("lugar5")); ve("vive", j.tomero.vida > 0)

func apunta_y_tira(z) -> void:
	mueve_raton(j.en_pantalla(z.position + Vector3(0, 1.1, 0))); if not abajo.get("der", false): abajo["der"] = true; clic(MOUSE_BUTTON_RIGHT, true)
	await pasa(0.45)
	if z.vivo(): mueve_raton(j.en_pantalla(z.position + Vector3(0, 1.1, 0))); await pasa(0.05); clic(MOUSE_BUTTON_LEFT, true); await pasa(0.03); clic(MOUSE_BUTTON_LEFT, false)
## Tira a los que estén a mano hasta que no quede ninguno del grupo.
func limpia(grupo: String, tope := 40) -> int:
	var n := 0
	while n < tope and j.tomero.vida > 0:
		n += 1; if j.hud.hablando(): await toque(KEY_E)
		var z = null; var m := 99.0
		for q in j.poseidos: if q.vivo() and (q.grupo == grupo or q.pos.distance_to(j.tomero.pos) < (15.0 if grupo == "patio" and not q.manso() else 5.0)) and q.pos.distance_to(j.tomero.pos) < m: m = q.pos.distance_to(j.tomero.pos); z = q
		if z == null: break
		if j.tomero.estado == "agarrado":
			for i in 12: if j.tomero.estado == "agarrado": await toque(KEY_SPACE)
			continue
		if m > 8.0 or j.mundo.corta(j.tomero.pos, z.pos) < 0.99: clic(MOUSE_BUTTON_RIGHT, false); abajo["der"] = false; await ir(z.pos, 0, 4.0, 2.0); continue
		await apunta_y_tira(z); await pasa(0.45)
	clic(MOUSE_BUTTON_RIGHT, false); abajo["der"] = false; await pasa(0.3); return n
func casa() -> void:
	j.tomero.pos = Vector2(20, -15); j.tomero.cartuchos = 40; await pasa(1.0); var n: int = await limpia("patio"); ve("limpió el patio en %d vueltas, vida %d, cartuchos %d" % [n, j.tomero.vida, j.tomero.cartuchos], j.tomero.vida > 0); await foto("h-patio")
	ve("va a la puerta", await ir(Vector2(12.6, -29.6), 0, 0.5, 25.0)); ve("ofrece golpear: " + j.accion_texto(), j.accion_texto() == "GOLPEAR")
	for k in 4: # a los tiros vinieron otros: primero esos
		if j.historia._los_siguen(): print("    lo siguen ", j.poseidos.filter(func(z): return z.vivo() and not z.manso()).map(func(z): return [z.grupo, z.estado, snappedf(z.pos.distance_to(j.tomero.pos), 0.1)]), " vida ", j.tomero.vida); await limpia("patio"); await ir(Vector2(12.6, -29.6), 0, 0.5, 25.0)
	await toque(KEY_E); await pasa(1.6); ve("le abren: va %d, %s" % [j.historia.va, j.historia._los_siguen()], j.hud.hablando()); await foto("h-abre"); await nada(); await pasa(4.5); ve("empieza la tarde", j.historia.va == 10); await foto("h-tarde"); await nada(); await pasa(0.5); await foto("h-tarde2")
func elige(k: int) -> void: j.titulo = 1.0; j._arranco = false; j.elegido = 0; j.hud._dice = []; for i in k: await toque(KEY_S)
func desde(k: int) -> void: await elige(k); await foto("h-menu"); await toque(KEY_E); await pasa(2.2)
func aterriza() -> void:
	await foto("a-baja"); await pasa(1.6); await foto("a-toca"); for i in 14: if j.historia.va == -1: await pasa(1.0)
	ve("se baja, va %d" % j.historia.va, j.historia.va == 0 and j.tomero.visible); await pasa(0.7); await foto("a-parada"); ve("habla", j.hud.hablando()); await nada(); await pasa(5.0); ve("camina", await ir(Vector2(-30, 74), 0, 1.0, 9.0)); await foto("a-camina")
func campo() -> void: # el puesto y el almacén, a caballo, con las teclas
	j.tomero.pos = Vector2(-60, 33); j.caballo.pos = Vector2(-58, 34); await pasa(0.6); var n: int = await limpia("puesto"); ve("limpia el puesto en %d, vida %d" % [n, j.tomero.vida], j.tomero.vida > 0); await nada(); await ir(Vector2(-73.5, 26.6), 0, 0.8, 20.0); ve("ofrece " + j.accion_texto(), j.accion_texto() == "HABLAR"); var c: int = j.tomero.cartuchos; await toque(KEY_E); await pasa(0.7); await foto("c-puestero"); await nada(); await pasa(0.5); ve("le da cartuchos", j.tomero.cartuchos == c + 6)
	j.tomero.pos = Vector2(60, 3); j.poseidos.map(func(z): if z.grupo != "plaza": z.pos = Vector2(-55, 55)); await pasa(0.5); ve("va al almacén", await ir(Vector2(68.5, -1.6), 0, 0.5, 14.0)); ve("golpea: " + j.accion_texto(), j.accion_texto() == "GOLPEAR"); await toque(KEY_E); await pasa(1.4); await foto("c-almacen"); ve("hablan", j.hud.hablando()); await nada()
	j.tomero.pos = Vector2(74, 7); j.tomero.agachado = true; await pasa(0.4); ve("va al carro", await ir(Vector2(82.4, 7.6), KEY_CTRL, 0.9, 16.0)); ve("revisa: " + j.accion_texto(), j.accion_texto() == "REVISAR"); await foto("c-plaza"); await toque(KEY_E); ve("no los despertó: %s" % [j.poseidos.filter(func(z): return z.grupo == "plaza").map(func(z): return [z.estado, z.pos.round()])], not j.poseidos.any(func(z): return z.grupo == "plaza" and z.sabe))
	j.tomero.pos = Vector2(60, -50); j.caballo.pos = Vector2(60, -50); j.tomero.monta(true); await pasa(0.3); await ir(Vector2(66, -58), KEY_SHIFT, 2.0, 5.0); await pasa(0.8); await foto("c-tropilla"); ve("corren", j.historia.tropilla.any(func(q): return q.v > 2.0))
func usa(q: String, p: Vector2, cerca := 0.6) -> bool: ## va y aprieta cuando dice eso
	for k in 3:
		if j.tomero.lleva == "" and j.historia.va == 10 and j.poseidos.any(func(z): return z.vivo() and z.pos.distance_to(j.tomero.pos) < 9.0): await limpia("nadie", 14)
		if j.tomero.lleva != "" and j.historia.va == 10 and j.poseidos.any(func(z): return z.vivo() and z.pos.distance_to(j.tomero.pos) < 9.0): # suelta, pelea y vuelve a agarrar
			clic(MOUSE_BUTTON_LEFT, true); await pasa(0.05); clic(MOUSE_BUTTON_LEFT, false); await limpia("nadie", 14); await ir(j.historia._tirado_en, 0, 0.6, 8.0); await toque(KEY_E); await pasa(0.7)
		await ir(p, 0, cerca, 24.0); if j.hud.hablando(): await nada()
		if j.accion_texto() == q: await toque(KEY_E); await pasa(0.1); return true
		if j.tomero.estado == "agarrado": for i in 12: if j.tomero.estado == "agarrado": await toque(KEY_SPACE)
	print("    ruta ", busca(j.tomero.pos, p).size(), " "); print("    quería ", q, " y dice '", j.accion_texto(), "' en ", j.tomero.pos, " ", j.tomero.estado); return false
func tarde() -> void:
	await desde(1); var H = j.historia; ve("es la tarde", H.va == 10); await pasa(1.0); await foto("t-0"); await nada(); await pasa(0.5); var fotos := {}
	for q in [["tablas", 0], ["tablas", 1], ["tablas", 2], ["lena", 0], ["agua", 0], ["comida", 0], ["lena", 0], ["tablas", 0], ["tablas", 1], ["agua", 0], ["comida", 0], ["tablas", 2], ["tablas", 0], ["tablas", 1], ["tablas", 2], ["tablas", 0], ["tablas", 1]]:
		if H.va != 10 or (H.h.get(q[0], 0) is int and H.h.get(q[0], 0) >= 2) or (q[0] == "tablas" and H.h.tapas[q[1]] >= 3): continue
		var de: Array = {"tablas": ["TABLAS", Vector2(32.4, -38.4)], "lena": ["LEÑA", Vector2(5.8, -28.7)], "agua": ["AGUA", Vector2(32.3, -22.4)], "comida": ["COMIDA", Vector2(34.4, -23.4)]}[q[0]]; if not await usa(de[0], de[1]): if H.va == 10: ve("agarra " + de[0], false); continue
		await pasa(0.7); if j.tomero.lleva != q[0]: print("    no lleva ", q[0], " lleva '", j.tomero.lleva, "'"); continue
		if not fotos.has(q[0]): fotos[q[0]] = 1; await foto("t-" + q[0])
		var a: Vector2 = H.HOGAR + Vector2(0.4, 1.1) if q[0] == "lena" else H.ALACENA + Vector2(0.3, 0.9) if q[0] != "tablas" else H.ENTRADAS[q[1]].adentro + Vector2(0.1, -0.1); var dice := "DEJAR" if q[0] != "tablas" or q[1] == 2 else "CLAVAR"
		if await usa(dice, a, 0.5): if q[0] == "tablas" and q[1] < 2: await pasa(0.7); if not fotos.has("clava"): fotos.clava = 1; await foto("t-clava")
		await pasa(1.4); print("    %.0f s: tapas %s %s, vida %d, poseídos %d" % [H.tarde, H.h.tapas, H.cuenta(), j.tomero.vida, j.poseidos.filter(func(z): return z.vivo()).size()])
	await foto("t-fin"); var t := 0
	while H.va == 10 and t < 200: t += 1; await pasa(1.0); if j.tomero.estado == "agarrado": await toque(KEY_SPACE)
	ve("juntó algo: %s %s" % [H.h.tapas, H.cuenta()], H.h.lena > 0); await nada(); await pasa(3.0); ve("cenan", H.va == 11 or H.va == 12 and H._paso_cena == 5); await foto("t-cena"); t = 0
	while H.va == 11 and t < 60: t += 1; await pasa(0.8); if j.hud.hablando(): await toque(KEY_E)
	ve("empieza la manada", H.va == 12); await foto("t-manada")
func noche() -> void:
	await desde(2); var H = j.historia; ve("es la noche", H.va == 12); await foto("n-0"); var t := 0; var hizo := 0; var n := 0
	while H.va == 12 and j._muerto <= 0.0 and t < 900:
		t += 1; if t % 90 == 40: n += 1; await foto("n-%d" % n); print("    %.0f s: aguanta %s fuego %.2f vida %d adentro %d" % [H._t, H.aguanta.map(func(v): return snappedf(v, 0.01)), H.fuego, j.tomero.vida, H.adentro().size()])
		if H._se_van >= 0.0: await foto("n-trompeta"); await pasa(9.0); break
		if j.tomero.estado == "agarrado": await toque(KEY_SPACE); continue
		if j.hud.hablando(): await toque(KEY_E)
		var d: Array = H.adentro()
		if not d.is_empty(): clic(MOUSE_BUTTON_RIGHT, false); await apunta_y_tira(d[0]); clic(MOUSE_BUTTON_RIGHT, false); abajo["der"] = false; await pasa(0.2); continue
		if H.fuego < 0.3 and H.h.lena > 0: if await usa("ECHAR LEÑA", H.HOGAR + Vector2(0.4, 1.1)): await pasa(0.8); continue
		var e := -1; for i in 3: if H.aguanta[i] > 0.0 and H.aguanta[i] < H.tope[i] - 0.12 and H.le_dan[i] and (e < 0 or H.aguanta[i] < H.aguanta[e]): e = i
		if e < 0: await pasa(0.2); continue
		await ir(H.ENTRADAS[e].adentro, 0, 0.6, 5.0); if j.accion_texto() == "SOSTENER": await toque(KEY_E); hizo += 1; await pasa(1.0)
	ve("aguantó (sostuvo %d veces), vida %d, va %d" % [hizo, j.tomero.vida, H.va], H.va == 13); await foto("n-amanece")
func vuelta() -> void:
	await desde(3); var H = j.historia; await pasa(1.5); ve("la radio", j.hud.hablando()); await foto("v-0"); await nada(); ve("habla con el vecino", await usa("HABLAR", H.vecino.pos + Vector2(-0.8, -0.6), 0.4)); await nada(); await pasa(0.3); ve("cuenta de la nafta", H.va == 14); ve("la vecina", await usa("HABLAR", H.vecina.pos + Vector2(-0.8, 0.6), 0.5)); await nada()
	ve("el bidón", await usa("LLEVAR", H.BIDON + Vector2(-0.6, 0.9))); await pasa(0.8); ve("lo lleva", j.tomero.lleva == "nafta"); await foto("v-bidon"); ve("monta", await usa("MONTAR", j.caballo.pos + Vector2(0.8, -1.0), 0.7)); await pasa(2.4); await foto("v-chau"); await nada(); await pasa(1.0)
	for p in [Vector2(20, -19), Vector2(20, -14), Vector2(19, -2), Vector2(14, 13), Vector2(4.6, 19.5), Vector2(-2, 27.5), Vector2(-9, 38), Vector2(-13.4, 60), Vector2(-16, 78), Vector2(-31, 78.8)]: ve("va a %s" % p, await ir(p, 0 if p.y < -10 or p.x < -30 else KEY_SHIFT, 1.8, 14.0))
	await pasa(1.6); await foto("v-llega"); ve("ofrece " + j.accion_texto(), j.accion_texto() == "CARGAR NAFTA"); await toque(KEY_E); await pasa(1.0); await foto("v-carga"); await pasa(6.0); ve("despega", H.va == 20); await foto("v-arranca"); await pasa(3.6); await foto("v-corre"); await pasa(1.4); await foto("v-sube"); for i in 10: if j.acaba <= 0.0: await pasa(1.0)
	ve("final", j.acaba > 0.0); await pasa(3.0); await foto("v-fin"); await toque(KEY_E); await pasa(0.3); ve("vuelve al menú", j.titulo > 0.0); await foto("v-menu")

func pelea() -> void:
	j.tomero.pos = Vector2(-13.6, 24.8); await pasa(0.5); j.boton("golpe"); await pasa(1.0); var z = j._cercano(9.0); ve("hay uno cerca", z != null); z.viene(); var k := 0
	while j.tomero.estado != "agarrado" and k < 1800 and j.tomero.vida > 0:
		k += 1; if k % 30 == 0 and "-v" in OS.get_cmdline_user_args(): print(z.estado, " %.2f " % z.pos.distance_to(j.tomero.pos), z.alerta, " ", z._olvida, " ", j.tomero.estado)
		await process_frame
	ve("lo agarran a los %.1f s, vida %d" % [k / 60.0, j.tomero.vida], j.tomero.estado == "agarrado"); await pasa(0.3); await foto("p-agarrado"); for i in 9: if j.tomero.estado == "agarrado": await toque(KEY_E)
	ve("se zafa", j.tomero.estado != "agarrado"); await foto("p-zafa"); await pasa(0.7); var pegadas := 0
	while z.vivo() and pegadas < 25 and j.tomero.vida > 0:
		if j.tomero.estado == "agarrado": await toque(KEY_E); continue
		if z.pos.distance_to(j.tomero.pos) < 1.4: pegadas += 1; clic(MOUSE_BUTTON_LEFT, true); await pasa(0.3); clic(MOUSE_BUTTON_LEFT, false); if pegadas == 1: await foto("p-culatazo")
		await pasa(0.1)
	ve("lo voltea a culatazos: %d, vida %d" % [pegadas, j.tomero.vida], not z.vivo()); j.tomero.vida = 1; j.tomero.pos = Vector2(16, 13.5); await pasa(1.0); k = 0
	while j.tomero.vida > 0 and k < 1800: k += 1; await process_frame
	ve("muere a los %.1f s" % (k / 60.0), j.tomero.vida <= 0); await pasa(1.6); await foto("p-muere"); await pasa(4.0); ve("vuelve a empezar", j.tomero.vida == IsoAjustes.VIDAS and j.tomero.estado == "libre"); await foto("p-vuelve")

func galope() -> void:
	j.caballo.pos = Vector2(3, 21); j.tomero.pos = j.caballo.pos; j.caballo.rumbo = -0.9; await pasa(0.2); await toque(KEY_Q); ve("monta", j.tomero.montado); await nada(); var vivos: int = j.poseidos.filter(func(z): return z.vivo()).size()
	await ir(Vector2(9, 17), KEY_SHIFT, 1.5, 6.0); await ir(Vector2(14, 14.5), KEY_SHIFT, 1.4, 4.0); await foto("p-atropella"); ve("galopa a %.1f" % j.caballo.v, j.caballo.v > 3.0); await ir(Vector2(24, 9), KEY_SHIFT, 2.0, 6.0); ve("los despierta: %d" % despiertos(), despiertos() >= 3); print("    atropelló a ", vivos - j.poseidos.filter(func(z): return z.vivo()).size())
	j.caballo.pos = Vector2(-13.4, 60); j.tomero.pos = j.caballo.pos; await ir(Vector2(-9, 38), KEY_SHIFT, 2.0, 6.0); ve("velocidad %.1f" % j.caballo.v, j.caballo.v > 8.0); tecla(KEY_SHIFT, true); tecla(KEY_A, true); tecla(KEY_S, true); await pasa(0.35); await foto("p-frena"); await pasa(1.6); ve("dio la vuelta", j.caballo.dir().x < 0.3); await pasa(0.8); await toque(KEY_SPACE); await pasa(0.25); ve("salta", j.caballo.en_aire); await foto("p-salta"); suelta()
	mueve_raton(Vector2(400, 200)); clic(MOUSE_BUTTON_RIGHT, true); await pasa(0.5); clic(MOUSE_BUTTON_LEFT, true); await pasa(0.06); await foto("p-tiroacaballo"); ve("tira a caballo", j.tomero.cargada == 1)
func dedo(i: int, p: Vector2, si: bool) -> void: var e := InputEventScreenTouch.new(); e.index = i; e.position = p; e.pressed = si; Input.parse_input_event(e)
func corre_dedo(i: int, p: Vector2) -> void: var e := InputEventScreenDrag.new(); e.index = i; e.position = p; Input.parse_input_event(e)
func boton(n: String) -> void:
	for b in j.controles.botones(): if b[0] == n: dedo(5, b[1], true); await pasa(0.08); dedo(5, b[1], false); await pasa(0.08); return
	ve("está el botón " + n, false)
## Con los dedos: APUNTAR, la palanca izquierda lleva la mira y TIRAR dispara.
func dedos() -> void:
	dedo(0, Vector2(700, 60), true); dedo(0, Vector2(700, 60), false); await pasa(0.2); j.tomero.pos = Vector2(-13.6, 21.5); j.poseidos.map(func(z): if z.grupo != "campo": z.pos = Vector2(-55, 55)); var z = j.poseidos.filter(func(q): return q.tipo == "viejita" and q.grupo == "campo")[0]; z.pos = Vector2(-13.6, 27.5); j.foco = j.tomero.position; await pasa(0.3)
	var aca: Vector2 = j.controles.lugar_tiro(); var k: int = j.tomero.cargada; dedo(5, aca, true); await pasa(0.4); ve("sostener apunta", j.apuntando and j.tomero.apunta); ve("no gasta el tiro", j.tomero.cargada == k); ve("empieza en el más cercano", absf(angle_difference(j.tomero.mira.angle(), (z.pos - j.tomero.pos).angle())) < 0.4)
	var c: Vector2 = j.controles.lugar_palanca(); var p: Vector2 = j.tomero.pos; dedo(1, c, true); corre_dedo(1, c + Vector2(80, -60)); await pasa(0.5); ve("no camina", p.distance_to(j.tomero.pos) < 0.1); var m: Vector2 = j.tomero.mira; ve("la mira va adonde dice la palanca", Vector3(m.x, 0, m.y).dot(j.cam.basis.x) > 0.3); await foto("d-apunta")
	corre_dedo(5, aca + Vector2(-10, -240)); await pasa(0.2); await foto("d-notira"); dedo(5, aca + Vector2(-10, -240), false); await pasa(0.2); ve("con el dedo afuera no tira", j.tomero.cargada == k and not j.apuntando)
	corre_dedo(1, c); dedo(1, c, false); await pasa(0.2); dedo(5, aca, true); await pasa(0.3); dedo(1, c, true); var a: Vector2 = j.en_pantalla(z.position) - j.en_pantalla(j.tomero.position); corre_dedo(1, c + a.normalized().rotated(0.12) * 90.0); await pasa(0.7); await foto("d-apunta2"); dedo(5, aca, false); await pasa(0.3); ve("al soltar tira y le pega", z.vida < 5.0 and j.tomero.cargada == k - 1); ve("deja de apuntar", not j.apuntando); p = j.tomero.pos; corre_dedo(1, c + Vector2(-90, 0)); await pasa(0.7); ve("vuelve a caminar", p.distance_to(j.tomero.pos) > 0.5); dedo(1, c, false); await foto("d-camina")
	await pasa(1.0); k = j.tomero.cargada; await boton("tira"); await pasa(0.3); ve("un toque tira apurado", j.tomero.cargada == k - 1); await pasa(4.0)
	tecla(KEY_X, true); tecla(KEY_D, true); await pasa(0.5); m = j.tomero.mira; ve("con X apunta, D lleva la mira", j.tomero.apunta and Vector3(m.x, 0, m.y).dot(j.cam.basis.x) > 0.7); k = j.tomero.cargada; tecla(KEY_X, false); await pasa(0.1); ve("al soltar X tira: %d de %d, %s %.1f" % [j.tomero.cargada, k, j.tomero.estado, j.tomero._espera], j.tomero.cargada == k - 1); suelta(); await pasa(2.0)
	j.caballo.pos = Vector2(-9, 40); j.caballo.rumbo = PI; j.tomero.monta(true); await pasa(2.0); dedo(1, c, true); corre_dedo(1, c + Vector2(-60, 0)); await pasa(1.2); p = j.tomero.pos; k = j.tomero.cargada; dedo(5, aca, true); await pasa(0.3); corre_dedo(1, c + Vector2(0, -80)); await pasa(0.6); m = j.tomero.mira; await foto("d-caballo"); ve("a caballo apunta y sigue andando", j.tomero.apunta and p.distance_to(j.tomero.pos) > 1.0 and -Vector3(m.x, 0, m.y).dot(j.cam.basis.y) < -0.4); dedo(5, aca, false); await pasa(0.1); ve("a caballo tira al soltar: %d de %d" % [j.tomero.cargada, k], j.tomero.cargada < k or k == 0); dedo(1, c, false)
func pasto() -> void:
	j.poseidos.map(func(z): z.pos = Vector2(-55, 55)); var a := Vector2.ZERO; var m := 0.0
	for x in range(-40, 40, 2): for y in range(30, 56, 2):
		var g := 0.0; for i in 12: g += j.mundo.pasto_alto(Vector2(x + i, y))
		if g > m and absf(x - 5) > 6: m = g; a = Vector2(x, y)
	print("    pasto alto en ", a, " ", m); j.tomero.pos = a; await ir(a + Vector2(6, 0), 0, 0.6, 9.0); await ir(a + Vector2(6, -5), 0, 0.6, 6.0); j.hud._ayuda_t = 0; j.hud._cartel_t = 0; await foto("d-pasto"); j.caballo.pos = a + Vector2(-2, 4); j.caballo.rumbo = 0.0; j.tomero.monta(true); await ir(a + Vector2(10, 3), KEY_SHIFT, 1.0, 6.0); await foto("d-pasto2")

## Para el video: --write-movie x.avi --fixed-fps 30, con el dibujo siempre prendido.
func video() -> void:
	RenderingServer.render_loop_enabled = true; j.hud._ayuda_t = 0.0; j.tomero.pos = Vector2(-17, 37.4); await pasa(0.4); await ir(j.caballo.pos + Vector2(0.9, 0.9), 0, 0.5, 2.0); await toque(KEY_E); await pasa(0.8); j.hud._dice = []; j._tiempos.clear()
	await ir(Vector2(-9, 38), KEY_SHIFT, 1.5, 4.0); await ir(Vector2(-2, 27.3), KEY_SHIFT, 1.5, 4.0); await ir(Vector2(5, 18.6), KEY_SHIFT, 1.5, 4.0); await ir(Vector2(14.4, 14.6), KEY_SHIFT, 1.5, 4.0); await ir(Vector2(19, -1), KEY_SHIFT, 1.5, 4.0); suelta(); await pasa(0.5)
	if j.tomero.montado: j.tomero.monta(false)
	j.tomero.pos = Vector2(18.5, -21.5); j.tomero.vida = 6; j.foco = Vector3(18.5, 0.8, -21.5); await pasa(0.3); var n := 0
	while n < 14 and not j._hechos.has("limpia"):
		n += 1; var z = null; var m := 9.0
		for q in j.poseidos: if q.vivo() and q.pos.distance_to(j.tomero.pos) < m: m = q.pos.distance_to(j.tomero.pos); z = q
		if j.tomero.estado == "agarrado":
			for i in 12: if j.tomero.estado == "agarrado": await toque(KEY_SPACE)
		elif z: await apunta_y_tira(z); await pasa(0.3)
		else: await pasa(0.3)
	clic(MOUSE_BUTTON_RIGHT, false); j._hechos.limpia = true; j.tomero.pos = Vector2(12.6, -28.4); j.poseidos.map(func(z): z.pos = Vector2(-50, -50)); j.hud._ayuda_t = 0.0; await ir(Vector2(12.6, -32.6), 0, 0.5, 5.0); await pasa(1.5)
func mira() -> void:
	j.tomero.pos = j.caballo.pos + Vector2(1, 1); await pasa(0.3); print(j.tomero.pos, j.caballo.pos, j.tomero.estado, " ", j._lugares().size(), j._accion(), j.titulo, " ", j._muerto); await toque(KEY_E); print(j.tomero.montado, " ", j.hud.hablando(), " ", j._hechos); j.boton("monta"); print(j.tomero.montado)

## La lupa: acerca y aleja sin deformar el píxel, y se abre sola al galope.
func lupa() -> void:
	j.acerca(0); dedo(0, Vector2(700, 60), true); dedo(0, Vector2(700, 60), false); await pasa(1.0); j.tomero.pos = Vector2(-13.6, 21.5); j.poseidos.map(func(z): if z.grupo != "campo": z.pos = Vector2(-55, 55)); var z = j.poseidos.filter(func(q): return q.tipo == "viejita" and q.grupo == "campo")[0]; z.pos = Vector2(-19, 27); await pasa(1.5); await foto("l-lejos"); var e0: float = j.escala; var v0: Vector2i = j.vp.size
	await boton("lupa"); await pasa(0.12); ve("se va acercando", j.escala > e0 and j.vp.size == v0); await foto("l-pasa"); await pasa(1.0); ve("cerca: de %d a %d píxeles por píxel" % [e0, j.escala], j.escala > e0 and j.escala == roundf(j.escala) and j.vp.size.y < v0.y); await foto("l-cerca")
	z.pos = j.tomero.pos + Vector2(8, 5); z.oye(j.tomero.pos, 40.0, 5.0); await pasa(0.5); var q: Vector2 = j.en_pantalla(z.position); ve("lo oyó (%s) y está en %s" % [z.estado, q], z.estado != "quieto"); await foto("l-viene")
	var aca: Vector2 = j.controles.lugar_tiro(); dedo(5, aca, true); await pasa(1.0); q = j.en_pantalla(z.position); ve("al apuntarle se lo ve, en %s" % q, Rect2(Vector2.ZERO, j.hud.size).has_point(q)); await foto("l-apunta"); dedo(5, aca, false); await pasa(1.0); z.pos = Vector2(-55, 55)
	j.caballo.pos = Vector2(-9, 40); j.tomero.monta(true); await pasa(1.0); ve("montado al paso sigue cerca", j.escala > j._lejos); tecla(KEY_SHIFT, true); tecla(KEY_A, true); await pasa(2.2); ve("al galope se abre sola (%.1f)" % j.caballo.v, j.escala == j._lejos); suelta(); await pasa(4.0); ve("y al frenar vuelve", j.escala > j._lejos)
	j.controles._toque = 0; var w := InputEventMouseButton.new(); w.button_index = MOUSE_BUTTON_WHEEL_DOWN; w.pressed = true; w.position = Vector2(600, 300); Input.parse_input_event(w); await pasa(1.0); ve("la rueda la aleja", j.escala == j._lejos and j.vista == 0); await toque(KEY_V); await pasa(1.0); ve("V la acerca", j.vista == 1); j.acerca(0)
	z.pos = Vector2(-19, 27); j.caballo.pos = Vector2(-9, 40); if j.tomero.montado: j.tomero.monta(false)
	j.tomero.pos = Vector2(-13.6, 21.5); dedo(0, Vector2(700, 60), true); dedo(0, Vector2(700, 60), false); await pasa(1.0); j.acerca(1); await pasa(1.0); var e1: float = j.escala; await boton("lupa"); await pasa(1.0); ve("más cerca: %d y %d" % [e1, j.escala], j.escala > e1 and j.escala == roundf(j.escala) and j.vista == 2); await foto("l-mas")
	z.pos = j.tomero.pos + Vector2(5, 4); aca = j.controles.lugar_tiro(); dedo(5, aca, true); await pasa(1.2); q = j.en_pantalla(z.position); var yo: Vector2 = j.en_pantalla(j.tomero.position + Vector3(0, 1.0, 0)); var pan := Rect2(Vector2.ZERO, j.hud.size); ve("para apuntar se abre un paso, y se ven los dos: %s %s" % [yo, q], j.escala == e1 and pan.has_point(q) and pan.has_point(yo)); await foto("l-mas-apunta")
	corre_dedo(5, aca + Vector2(-10, -500)); dedo(5, aca, false); z.pos = Vector2(-55, 55); await pasa(2.5); ve("y vuelve", j.escala > e1); await boton("lupa"); await pasa(1.3); ve("la lupa da la vuelta a la de siempre", j.vista == 0 and j.escala == j._lejos)

## Oye ("?"), va a mirar, no encuentra a nadie y se calma; después lo ve ("!") y lo sigue.
func signos() -> void:
	j.acerca(0); var z = await solo("poseido", Vector2(-6.5, 24.0), Vector2(1, 0.3), Vector2(-13.6, 21.5)); ve("de espaldas y en silencio, nada", z.signo() == ""); await foto("s-nada")
	var suena := Vector2(-3.5, 28.0); for i in 60: if z.estado == "quieto": z.oye(suena, 9.0, 0.05); await pasa(0.05)
	ve("oye algo: %s %s" % [z.estado, z.signo()], z.signo() == "?" and z.estado == "atento"); await foto("s-oye"); await pasa(1.8); ve("va a mirar: " + z.estado, z.estado == "duda" and z.signo() == "?"); await foto("s-va")
	var cerca := 99.0; for i in 120: if z.estado == "duda": await pasa(0.25); cerca = minf(cerca, z.pos.distance_to(suena))
	ve("llegó a %.1f de donde sonó, y se calmó (%s)" % [cerca, z.estado], cerca < 1.8 and z.estado == "quieto" and not z.sabe)
	z = await solo("poseido", Vector2(-7.5, 24.0), Vector2(-1, -0.4), Vector2(-13.6, 21.5)); var k := 0
	while not z.sabe and k < 240: k += 1; await process_frame
	ve("lo ve a los %.1f s: %s" % [k / 60.0, z.signo()], z.signo() == "!" and z.estado == "alerta"); await pasa(0.25); await foto("s-ve"); await pasa(1.6); ve("lo sigue: " + z.estado, z.estado in ["busca", "ataca", "traspie"])
	j.tomero.pos = Vector2(-40, 8); z._olvida = 0.05; await pasa(0.5); for i in 30: if z.signo() == "!": await pasa(0.05)
	ve("lo pierde y duda: %s %s" % [z.estado, z.signo()], z.estado == "duda")
	j.acerca(1); j.tomero.pos = Vector2(-13.6, 21.5); z.pos = Vector2(-3.4, 25.0); z._duda(); z._busca = Vector2(8, 28); await pasa(1.0); await foto("s-borde"); j.acerca(0)

# ---------- el sigilo ----------
## Deja a uno solo, parado ahí y mirando para ese lado, y a Tomero donde diga.
func solo(tipo: String, p: Vector2, mira: Vector2, yo: Vector2, bajo := false, espera := 0.4) -> IsoPoseido:
	for q in j.poseidos: q.queue_free()
	j.poseidos.clear(); var z := IsoPoseido.new(); j.vp.add_child(z); z.pone(j, tipo, p, "campo"); j.poseidos.append(z); z.mira = mira.normalized(); z._corre = false; z.ocupa("mira", p + mira.normalized() * 6.0)
	if j.tomero.montado: j.tomero.monta(false)
	j.tomero.pos = yo; j.tomero.agachado = bajo; j.tomero.estado = "libre"; j.tomero.mira = (p - yo).normalized(); j.tomero.vida = 6; j.foco = Vector3(yo.x, 0.8, yo.y); await pasa(espera); return z
func _cuanto(p: Vector2, mira: Vector2, yo: Vector2, bajo: bool) -> float: var z := await solo("poseido", p, mira, yo, bajo); z._cab = Vector2.ZERO; return z.cuanto_ve(yo)
func _pasto(si: bool) -> Vector2: ## un lugar con pasto alto, o pelado, lejos de todo
	for x in range(-50, -10): for y in range(44, 70): var p := Vector2(x, y); if (j.mundo.pasto_alto(p) > 0.7) == si and (si or j.mundo.pasto_alto(p) < 0.1) and j.mundo.despejado(p, p + Vector2(5, 0), 0.5) and not j.mundo.a_la_sombra(p): return p
	return Vector2.ZERO
func sigilo() -> void:
	j.tomero.pos = Vector2(3.5, 21.0); j.foco = j.tomero.position; j.tomero.agachado = true; await pasa(1.5); await foto("g-manada"); await nada(); await pasa(1.0); for z in j.poseidos.slice(0, 7): print("    ", z.tipo, " ", z.tarea, " ", z.pos, " ", z.estado)
	var v = j.poseidos[0]; ve("uno come: " + v.ahora, v.ahora.begins_with("come")); var yo := _pasto(false); print("    pelado ", yo, " alto ", _pasto(true), " sombra ", j.mundo.a_la_sombra(Vector2(5.6, -39.5)))
	ve("parado, a cinco metros, lo ve", await _cuanto(yo + Vector2(5, 0), Vector2.LEFT, yo, false) > 0.0); ve("agachado, a siete, no", await _cuanto(yo + Vector2(7, 0), Vector2.LEFT, yo, true) == 0.0); ve("agachado, a cuatro, sí", await _cuanto(yo + Vector2(4, 0), Vector2.LEFT, yo, true) > 0.0)
	yo = _pasto(true); ve("agachado en el pasto alto, a cuatro, no", await _cuanto(yo + Vector2(4, 0), Vector2.LEFT, yo, true) == 0.0); await foto("g-pasto")
	for q in ["poseido", "mujer", "gordo", "viejita"]:
		var z := await solo(q, Vector2(-13.0, 24.5), Vector2(1, 0), Vector2(-15.6, 24.5), true); await ir(z.pos - z.mira * 1.1, 0, 0.35, 8.0); await pasa(0.1); ve("dice MATAR (%s, %s)" % [j.accion_texto(), z.estado], j.accion_texto() == "MATAR"); if q != "viejita": await foto("g-matar-" + q)
		await toque(KEY_E); await pasa(0.9); await foto("g-ahorca-" + q); await pasa(2.4); ve("cae %s, y queda libre: %s" % [q, j.tomero.estado], not z.vivo() and j.tomero.estado == "libre")
	# a caballo: al paso no lo miran, al trote sí
	var z := await solo("poseido", Vector2(-6.0, 38.0), Vector2(-1, 0), Vector2(-14.0, 38.0)); j.caballo.pos = Vector2(-14.0, 38.0); j.caballo.rumbo = 0.0; j.caballo.v = 0.0; j.tomero.monta(true); await pasa(2.0); ve("montado y quieto no lo ve: " + z.estado, not z.sabe); ve("montado no dice MATAR", not j.puede_ahorcar())
	tecla(KEY_D, true); tecla(KEY_S, true); await pasa(1.0); suelta(); await pasa(1.0); ve("al trote, sí: " + z.estado, z.sabe)
	z = await solo("mujer", Vector2(-6.0, 38.0), Vector2(1, 0), Vector2(-16.0, 38.0)); j.caballo.pos = Vector2(-16.0, 38.0); j.caballo.rumbo = 0.0; j.tomero.monta(true); j.caballo.v = 8.5; 
	for i in 40: if z.estado != "trapo" and z.vivo(): await ir(z.pos, KEY_SHIFT, 0.9, 0.1)
	suelta(); await foto("g-atropella"); await pasa(0.3); ve("al galope se la lleva puesta: %s %.1f" % [z.estado, z.vida], not z.vivo() or z.caido() or z.estado == "para")
## El que se queda parado delante de uno, la paga.
func a_pie() -> void:
	var z := await solo("mujer", Vector2(-13.6, 26.4), Vector2(-1, 0), Vector2(-19, 26.4)); var k := 0
	while z.estado != "agarra" and j.tomero.vida > 3 and k < 1800: k += 1; await process_frame
	ve("si no hace nada, lo lastima: vida %d, %s" % [j.tomero.vida, z.estado], j.tomero.vida < 6 or z.estado == "agarra")
func sigilo_dedos() -> void:
	dedo(0, Vector2(700, 60), true); dedo(0, Vector2(700, 60), false); await pasa(0.2); var z := await solo("poseido", Vector2(-13.0, 24.5), Vector2(1, 0), Vector2(-14.1, 24.5), true); var b: Array = j.controles.botones().map(func(q): return q[3]); ve("TIRAR pasa a ATACAR: %s" % [b], b[0] == "ATACAR" and "PARARSE" in b); await foto("gd1"); var n: int = j.tomero.cargada
	await boton("tira"); await pasa(0.8); await foto("gd2"); await boton("tira"); await pasa(2.6); ve("lo mata sin gastar cartuchos", not z.vivo() and j.tomero.cargada == n); b = j.controles.botones().map(func(q): return q[3]); ve("y vuelve a decir TIRAR", b[0] == "TIRAR")
## De tarde: los que vienen por los martillazos no saben dónde está. Espera agachado contra la camioneta y agarra a uno de atrás.
func patio() -> void:
	await desde(1); await nada(); for q in j.poseidos: q.queue_free()
	j.poseidos.clear(); j.tomero.pos = Vector2(13.5, -25.0); j.tomero.agachado = true; j.historia._larga(["poseido", "mujer"]); await pasa(1.0); ve("vienen a ver sin saber: %s" % [j.poseidos.map(func(z): return [z.estado, z.sabe])], j.poseidos.all(func(z): return z.estado == "duda" and not z.sabe)); ve("hay sigilo", j.hay_sigilo())
	var llego := false
	for i in 120:
		await pasa(0.25); llego = llego or j.poseidos.any(func(z): return z.pos.distance_to(Vector2(24, -26)) < 4.5)
		if i % 10 == 0: print("    ", j.poseidos.map(func(z): return [z.pos.snapped(Vector2(0.1, 0.1)), z._busca.round(), z.estado, z.ahora, snappedf(z._trabado, 0.1)]))
	ve("llegan al patio: %s" % [j.poseidos.map(func(z): return [z.pos.round(), z.estado])], llego); await foto("pa-llegan")
	var z = j.poseidos[0]; j.poseidos[1].pos = Vector2(-55, 55); z.estado = "duda"; z.sabe = false; z.alerta = 0.0; z._espera_ = 3.0; z.pos = Vector2(18, -24); j.tomero.pos = z.pos - z.mira * 1.0; j.tomero.mira = z.mira; await pasa(0.05); ve("dice " + j.accion_texto(), j.accion_texto() == "MATAR"); await toque(KEY_E); await pasa(1.0); await foto("pa-ahorca"); await pasa(2.4); ve("lo mata en silencio", not z.vivo())
