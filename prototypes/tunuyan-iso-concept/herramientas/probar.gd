extends SceneTree
# PROTOTYPE - NOT FOR PRODUCTION. Juega sola, con teclas y mouse de verdad: godot --path . --fixed-fps 60 -s herramientas/probar.gd -- caso [carpeta]
var j: Node
var dir := "/tmp/f"
var abajo := {}
var reloj := 0.0
var fallas := 0
var ult := 0

func _init() -> void:
	var a := OS.get_cmdline_user_args(); if a.size() > 1: dir = a[1]
	RenderingServer.render_loop_enabled = false; seed(7); j = load("res://juego.tscn").instantiate(); root.add_child(j); if j.get_script() == null or not "titulo" in j: print("FALLA: no compila"); quit(1); return
	await pasa(1.5); clic(MOUSE_BUTTON_LEFT, true); await pasa(0.05); clic(MOUSE_BUTTON_LEFT, false); await pasa(2.0); ve("empieza", j.titulo <= 0.0)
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
## Va hasta un punto apretando W, A, S y D. ritmo: KEY_CTRL paso, KEY_SHIFT rápido, 0 normal.
func ir(p: Vector2, ritmo := 0, cerca := 1.0, limite := 40.0) -> bool:
	for i in int(limite * 60.0):
		var d: Vector2 = p - j.tomero.pos; if d.length() < cerca: suelta(); return true
		var s := Vector2(Vector3(d.x, 0, d.y).dot(j.cam.basis.x), -Vector3(d.x, 0, d.y).dot(j.cam.basis.y) * 1.0).normalized(); tecla(KEY_D, s.x > 0.38); tecla(KEY_A, s.x < -0.38); tecla(KEY_S, s.y > 0.38); tecla(KEY_W, s.y < -0.38); tecla(KEY_SHIFT, ritmo == KEY_SHIFT); tecla(KEY_CTRL, ritmo == KEY_CTRL)
		if j.hud.hablando() and i % 60 == 0: toque(KEY_E)
		await process_frame
	suelta(); print("    no llegó a ", p, ", quedó en ", j.tomero.pos); return false
func _process(_d: float) -> bool:
	if j and j.tomero and j.tomero.vida != ult: ult = j.tomero.vida; if "-v" in OS.get_cmdline_user_args(): print("    vida ", ult, " en ", j.tomero.pos, " ", j.tomero.estado)
	return false
func despiertos() -> int: return j.poseidos.filter(func(z): return z.vivo() and z.estado != "quieto" and z.grupo == "manada").size()
func nada() -> void: for i in 8: if j.hud.hablando(): await toque(KEY_E); await pasa(0.3)

func viaje() -> void:
	for z in j.poseidos: if z.grupo == "campo": z.pos = Vector2(-55, 55) # este caso mira el caballo, no la pelea
	ve("llega al caballo", await ir(j.caballo.pos + Vector2(1.0, 1.0), 0, 0.5)); ve("ofrece montar", j.accion_texto() == "MONTAR"); await foto("p-montar"); await toque(KEY_E); ve("monta", j.tomero.montado); await pasa(0.6); await foto("p-montado"); ve("habla", j.hud.hablando()); await nada()
	for p in [[-9, 38, 0], [-2, 27.5, 0]]: ve("va a %s" % [p], await ir(Vector2(p[0], p[1]), p[2], 1.5))
	await foto("p-trote"); await pasa(1.5); ve("frena solo", j.caballo.v < 0.3); await toque(KEY_E); ve("baja", not j.tomero.montado); ve("va a la ermita", await ir(Vector2(2.2, 30.4), 0, 0.5)); ve("ofrece mirar", j.accion_texto() == "MIRAR"); await toque(KEY_E); await pasa(0.8); await foto("p-ermita"); await nada()
	await toque(KEY_F); await pasa(5.0); ve("el caballo viene", j.caballo.pos.distance_to(j.tomero.pos) < 4.0); await ir(j.caballo.pos, 0, 1.7); await toque(KEY_E); ve("vuelve a montar", j.tomero.montado); print("    ", j.tomero.pos, j.caballo.pos, j.tomero.estado, " ", j.tomero.vida, " ", j._cercano(5.0) != null); await nada()
	for p in [[6, 17.5], [13, 9.4]]: ve("al paso %s" % [p], await ir(Vector2(p[0], p[1]), KEY_CTRL, 1.3))
	await foto("p-manada"); ve("al paso no los despierta: %d" % despiertos(), despiertos() <= 1)
	for p in [[19, -2], [20, -11], [20, -17]]: ve("galopa a %s" % [p], await ir(Vector2(p[0], p[1]), KEY_SHIFT, 1.6))
	await foto("p-porton"); ve("guarda en la casa", j._guarda.get("casa", false)); ve("vive", j.tomero.vida > 0)

func apunta_y_tira(z) -> void:
	mueve_raton(j.en_pantalla(z.position + Vector3(0, 1.1, 0))); if not abajo.get("der", false): abajo["der"] = true; clic(MOUSE_BUTTON_RIGHT, true)
	await pasa(0.45)
	if z.vivo(): mueve_raton(j.en_pantalla(z.position + Vector3(0, 1.1, 0))); await pasa(0.05); clic(MOUSE_BUTTON_LEFT, true); await pasa(0.03); clic(MOUSE_BUTTON_LEFT, false)
func casa() -> void:
	j.tomero.pos = Vector2(20, -15); j.tomero.cartuchos = 40; j.tomero.vida = 12; await pasa(1.0); var n := 0
	while n < 60 and not j._hechos.has("limpia"):
		n += 1; await nada(); var z = null; var m := 99.0
		for q in j.poseidos: if q.vivo() and (q.grupo == "casa" or q.pos.distance_to(j.tomero.pos) < 5.0) and q.pos.distance_to(j.tomero.pos) < m: m = q.pos.distance_to(j.tomero.pos); z = q
		if z == null: break
		if "-v" in OS.get_cmdline_user_args(): print(n, " ", j.tomero.estado, " ", j.tomero.pos, " carga ", j.tomero.cargada, "/", j.tomero.cartuchos, " va a ", z.tipo, z.pos, z.estado, " ", z.vida, " a %.1f" % m)
		if j.tomero.estado == "agarrado":
			if n < 50: await foto("p-agarre")
			for i in 12: if j.tomero.estado == "agarrado": await toque(KEY_SPACE)
			continue
		if m > 9.0 or j.mundo.corta(j.tomero.pos, z.pos) < 0.99:
			clic(MOUSE_BUTTON_RIGHT, false); abajo["der"] = false; var antes: Vector2 = j.tomero.pos
			if (antes.y > -17.4) != (z.pos.y > -17.4): await ir(Vector2(20, -17.4 + signf(antes.y + 17.4) * 1.2), 0, 0.5, 9.0); await ir(Vector2(20, -17.4 - signf(antes.y + 17.4) * 1.2), 0, 0.5, 5.0)
			await ir(z.pos if m > 3 else Vector2(12.6, -26), 0, 3.0, 3.0)
			if antes.distance_to(j.tomero.pos) < 0.5: await ir(Vector2(12.6, -27.0), 0, 0.6, 5.0); await ir(Vector2(12.6, -33.0), 0, 0.8, 5.0)
			continue
		await apunta_y_tira(z); if n == 2: await foto("p-tiro")
		await pasa(0.5)
	clic(MOUSE_BUTTON_RIGHT, false); ve("limpió la casa en %d vueltas, vida %d, cartuchos %d" % [n, j.tomero.vida, j.tomero.cartuchos], j._hechos.has("limpia")); await foto("p-limpia")
	if j.tomero.pos.y > -30.0 or j.mundo.adentro(j.tomero.pos.x, j.tomero.pos.y) != 1: await ir(Vector2(12.6, -26.0), 0, 0.7, 25.0)
	ve("entra", await ir(Vector2(12.6, -32.6), 0, 0.6, 8.0)); await foto("p-adentro"); ve("sigue la historia", j._hechos.has("fin")); await pasa(9.0); await foto("p-fin"); ve("cartel del final", j.acaba >= 1.0); await toque(KEY_E); ve("sigue recorriendo", j.acaba <= 0.0)

func pelea() -> void:
	j.tomero.pos = Vector2(-13.6, 24.8); await pasa(0.5); j.boton("golpe"); await pasa(1.0); var z = j._cercano(9.0); ve("hay uno cerca", z != null); var k := 0
	while j.tomero.estado != "agarrado" and k < 900 and j.tomero.vida > 0:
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
	ve("muere a los %.1f s" % (k / 60.0), j.tomero.vida <= 0); await pasa(1.6); await foto("p-muere"); await pasa(4.0); ve("vuelve a empezar", j.tomero.vida == Ajustes.VIDAS and j.tomero.estado == "libre"); await foto("p-vuelve")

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
	await boton("apunta"); ve("apunta", j.apuntando and j.tomero.apunta); ve("empieza en el más cercano", absf(angle_difference(j.tomero.mira.angle(), (z.pos - j.tomero.pos).angle())) < 0.4)
	var c: Vector2 = j.controles.lugar_palanca(); var p: Vector2 = j.tomero.pos; dedo(1, c, true); corre_dedo(1, c + Vector2(80, -60)); await pasa(0.5); ve("no camina", p.distance_to(j.tomero.pos) < 0.1); var m: Vector2 = j.tomero.mira; ve("la mira va adonde dice la palanca", Vector3(m.x, 0, m.y).dot(j.cam.basis.x) > 0.3); await foto("d-apunta")
	var a: Vector2 = j.en_pantalla(z.position) - j.en_pantalla(j.tomero.position); corre_dedo(1, c + a.normalized().rotated(0.12) * 90.0); await pasa(0.7); await foto("d-apunta2"); await boton("tira"); await pasa(0.3); ve("tira y le pega", z.vida < 5.0); await boton("apunta"); ve("baja el arma", not j.apuntando); corre_dedo(1, c + Vector2(-90, 0)); await pasa(0.6); ve("vuelve a caminar", p.distance_to(j.tomero.pos) > 0.5); dedo(1, c, false); await foto("d-camina")
	var k: int = j.tomero.cargada; await boton("tira"); await pasa(0.3); ve("tira sin apuntar", j.tomero.cargada == k - 1)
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
