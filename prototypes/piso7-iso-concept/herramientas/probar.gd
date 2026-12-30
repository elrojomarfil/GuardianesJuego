extends SceneTree
# PROTOTYPE - NOT FOR PRODUCTION. Juega sola, con teclas, mouse y dedos de verdad: godot --path . --fixed-fps 60 -s herramientas/probar.gd -- caso [carpeta]
var j: Node
var dir := "/tmp/f"
var abajo := {}
var fallas := 0
var raton := Vector2(640, 360)
func _init() -> void:
	var a := OS.get_cmdline_user_args(); if a.size() > 1: dir = a[1]
	RenderingServer.render_loop_enabled = "video" in a; seed(7); j = load("res://juego.tscn").instantiate(); root.add_child(j); if j.get_script() == null or not "titulo" in j: print("FALLA: no compila"); quit(1); return
	await pasa(1.6); if a[0] == "titulo": await foto("titulo"); quit(); return
	clic(MOUSE_BUTTON_LEFT, true); await pasa(0.05); clic(MOUSE_BUTTON_LEFT, false); await pasa(1.6); ve("empieza", j.titulo <= 0.0)
	await call(a[0]); print(a[0], ": ", "BIEN" if fallas == 0 else "%d FALLAS" % fallas); quit()
func ve(que: String, bien: bool) -> void: print("  ", "ok   " if bien else "FALLA ", que); if not bien: fallas += 1
func pasa(s: float) -> void: for i in int(s * (30.0 if "video" in OS.get_cmdline_user_args() else 60.0)): await process_frame
func tecla(k: int, si: bool) -> void:
	if abajo.get(k, false) == si: return
	abajo[k] = si; var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = si; Input.parse_input_event(e)
func toque(k: int) -> void: tecla(k, true); await pasa(0.06); tecla(k, false); await pasa(0.06)
func clic(b: int, si: bool) -> void: var e := InputEventMouseButton.new(); e.button_index = b; e.pressed = si; e.position = raton; e.global_position = raton; Input.parse_input_event(e)
func mueve_raton(p: Vector2) -> void: var e := InputEventMouseMotion.new(); e.relative = p - raton; raton = p; e.position = p; e.global_position = p; Input.parse_input_event(e)
func foto(n: String) -> void:
	RenderingServer.render_loop_enabled = true; for i in 4: await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s/%s.png" % [dir, n]); RenderingServer.render_loop_enabled = "video" in OS.get_cmdline_user_args()
func suelta() -> void: for k in [KEY_W, KEY_A, KEY_S, KEY_D, KEY_SHIFT]: tecla(k, false)
func hacia(d: Vector2) -> void: var s := Vector2(Vector3(d.x, 0, d.y).dot(j.cam.basis.x), -Vector3(d.x, 0, d.y).dot(j.cam.basis.y)).normalized(); tecla(KEY_D, s.x > 0.38); tecla(KEY_A, s.x < -0.38); tecla(KEY_S, s.y > 0.38); tecla(KEY_W, s.y < -0.38)
func ir(p: Vector2, cerca := 0.4, corre := false, limite := 14.0) -> bool:
	for i in int(limite * 60.0):
		var d: Vector2 = p - j.josefa.pos; if d.length() < cerca: suelta(); await pasa(0.15); return true
		hacia(j.mundo.camino(j.josefa.pos, p, self) - j.josefa.pos); tecla(KEY_SHIFT, corre); if j.hud.hablando() and i % 40 == 0: toque(KEY_E)
		await process_frame
	suelta(); print("    no llegó a ", p, ", quedó en ", j.josefa.pos); return false
func calla() -> void: for i in 14: if j.hud.hablando(): await pasa(0.3); await toque(KEY_E)
## Se arrima a algo hasta que aparece su letrero, y lo usa.
func usa(t: String, desde: Vector2) -> bool:
	await calla(); await ir(desde); for q in j.historia._lugares: if q.t == t and q.c == j.mundo.cuarto(j.josefa.pos): hacia(Vector2(q.p.x, q.p.z) - j.josefa.pos); await pasa(0.12); suelta(); await pasa(0.25); break
	var bien: bool = j.accion_texto() == t; ve("%s (%s)" % [t, j.accion_texto()], bien); await toque(KEY_E); await pasa(0.3); return bien
func boca() -> String: return j.hud._dice[0].text.left(40) if j.hud.hablando() else ""
func dijo(k: String) -> void: ve(k + ": " + boca(), j._hechos.has(k))
func apunta(p: Vector3) -> void: mueve_raton(j.en_pantalla(p)); if not abajo.get("der", false): abajo["der"] = true; clic(MOUSE_BUTTON_RIGHT, true)
func baja() -> void: if abajo.get("der", false): clic(MOUSE_BUTTON_RIGHT, false); abajo["der"] = false; await pasa(0.1)

func pieza() -> void:
	await pasa(1.0); dijo("c3Intro"); await foto("1-pieza"); await usa("TELE", Vector2(3.0, 1.1)); dijo("c3TelePre"); await usa("PUERTA", Vector2(3.7, 3.5)); dijo("c3NoSalir"); await usa("BIBLIOTECA", Vector2(0.9, 3.4)); await usa("LUCECITAS", Vector2(0.7, 2.7)); await usa("MESA DE LUZ", Vector2(1.6, 1.1)); await foto("1-mesa")
	await usa("VENTANA", Vector2(2.2, .9)); dijo("c3VentanaPre"); await calla(); await pasa(0.7); ve("se corta la luz", j.historia.oscuro); await foto("2-apagon"); await pasa(1.8); dijo("c3Apagon"); await calla(); await pasa(4.0); await foto("2-oscuro")
	await usa("PUERTA", Vector2(3.7, 3.5)); dijo("c3SinLinterna"); await usa("MESA DE LUZ", Vector2(1.6, 1.1)); await pasa(0.6); dijo("c3Linterna"); ve("tiene linterna", j.josefa.linterna); await calla(); await ir(Vector2(2.2, 3.0)); await foto("3-linterna"); await usa("PUERTA", Vector2(3.6, 3.5)); await pasa(0.5); await foto("3-puerta"); await pasa(0.6); dijo("c3Living"); await calla()
func depto() -> void:
	await ir(Vector2(5.4, 3.5)); await foto("4-hall"); await usa("BAÑO", Vector2(5.4, 3.1)); await usa("BOTIQUÍN", Vector2(5.7, 1.2)); ve("botiquín", j.josefa.botiquin == 1); await foto("4-bano"); await usa("HELADERA", Vector2(7.7, 1.6)); await foto("4-cocina"); await usa("VENTANA", Vector2(.7, 7.1)); await foto("4-living")
	await usa("CAJÓN", Vector2(8.3, 6.9)); ve("pilas", j.josefa.pilas == 1); await usa("PUERTA", Vector2(8.5, 8.25)); dijo("c3PuertaLlave"); await usa("LLAVES", Vector2(8.3, 6.1)); await usa("PUERTA", Vector2(8.5, 8.25)); await pasa(1.0); await foto("5-puerta"); dijo("c3Pasillo"); await calla()
func pasillo() -> void:
	await ir(Vector2(10.4, 8.3)); await foto("5-pasillo"); await usa("CARTELERA", Vector2(9.6, 3.2)); await foto("5-cartelera"); await usa("ESCALERA", Vector2(11.2, 2.4)); dijo("c3EscaleraNo"); await usa("ASCENSOR", Vector2(9.95, 2.4)); await usa("TOCAR", Vector2(11.5, 5.45)); await pasa(1.0); dijo("c3Toca"); await foto("6-toca"); await calla(); await pasa(2.0); dijo("c3Toca2"); await calla(); await pasa(1.2); ve("abre el 7 A", j.mundo.puertas["7a"].abierta); await foto("6-abierta"); await calla()
func sietea() -> void:
	await ir(Vector2(13.0, 5.5)); await pasa(0.3); dijo("c3Entra7A"); await calla(); await foto("7-entra"); await usa("BAÑO", Vector2(19.4, 4.2)); dijo("c3A7BanoCerrado"); await foto("7-bano"); await usa("UNIFORME", Vector2(18.4, 4.2)); await usa("PIEZA", Vector2(17.6, 4.1)); await pasa(0.7); await foto("7-pieza"); await ir(Vector2(17.5, 2.6)); await pasa(0.3); dijo("c3DeptoVigi"); await calla()
	await usa("CARGADOR", Vector2(17.7, .85)); dijo("c3CargadorSin"); await usa("LINTERNA", Vector2(15.6, 2.7)); await usa("MESA DE LUZ", Vector2(16.4, 1.0)); await pasa(0.7); ve("pistola", j.josefa.pistola); await calla(); await usa("CARGADOR", Vector2(17.7, .85)); ve("cargador %d" % j.josefa.balas, j.josefa.balas == 15); await foto("7-pistola"); await calla()
var tiros := 0
var visto := {}
func pelea() -> void:
	await calla(); await ir(Vector2(17.6, 4.4)); await pasa(0.8); dijo("c3BanoAbierto"); await foto("8-bano"); await calla(); await pasa(1.1); ve("sale Ramírez", j.ramirez.estado != "fuera"); await foto("8-sale"); await lucha()
	print("    tiros ", tiros, " vida ", j.josefa.vida, " estados ", visto); ve("murió Ramírez", j.historia.paso == "muerto"); await pasa(0.5); await foto("9-revienta"); await pasa(1.6); dijo("c3VigiMuerto"); await calla()
var torpe := false
func lucha() -> void:
	var R: Ramirez = j.ramirez; var J: Josefa = j.josefa; var n := 0
	for i in 5000:
		if J.vida <= 0 or R.estado in ["muere", "cadaver"]: break
		if not visto.has(R.estado): visto[R.estado] = true; if R.estado in ["ataca", "agarra", "encima", "acecha", "duda", "descoloca", "rendido", "techo", "empujado"]: await pasa(0.18); await foto("8-" + R.estado)
		if J.estado == "agarrada":
			if J._de_arriba: tecla(KEY_D, i % 2 == 0); tecla(KEY_A, i % 2 == 1); await pasa(0.12)
			else: await toque(KEY_SPACE)
			continue
		if R.arriba(): await baja(); hacia((Vector2(16.5, 5.4) - J.pos).rotated(1.2) if J.pos.distance_to(Vector2(16.5, 5.4)) < 2 else Vector2(16.5, 5.4) - J.pos); tecla(KEY_SHIFT, true); await pasa(0.1); continue
		suelta(); var l := R.pos.distance_to(J.pos)
		if R.estado == "rendido": await baja(); await ir(R.pos, 1.1, false, 2.0); hacia(R.pos - J.pos); await pasa(0.05); suelta(); await toque(KEY_E); await pasa(0.3); continue
		if J.vida <= 2 and J.botiquin > 0: await toque(KEY_C); continue
		if J.estado == "recarga" and l < 2.5: hacia(J.pos - R.pos); tecla(KEY_SHIFT, true); await pasa(0.1); suelta(); continue
		if l < 1.6 and R.estado in ["ataca", "salta"] and (not torpe or i % 2 == 0): await toque(KEY_SPACE); await pasa(0.4); continue
		if J.cargada + J.balas == 0: await baja(); await ir(R.pos, 1.2, false, 1.0); clic(MOUSE_BUTTON_LEFT, true); await pasa(0.05); clic(MOUSE_BUTTON_LEFT, false); await pasa(0.5); continue
		if not j.se_ve(R.pos): await pasa(0.1); continue
		apunta(R.position + Vector3(0, 0.8, 0) + (Vector3(randf_range(-.8, .8), 0, randf_range(-.8, .8)) if torpe else Vector3.ZERO)); await pasa(0.5 if torpe else 0.3); if R.tirable() and J.estado == "libre": clic(MOUSE_BUTTON_LEFT, true); await pasa(0.04); clic(MOUSE_BUTTON_LEFT, false); tiros += 1
		if tiros == 4 or tiros == 9: await foto("8-tira%d" % tiros)
	suelta(); await baja()
func final() -> void: await ir(Vector2(11.3, 4.0), 0.6, true, 25.0); await usa("ESCALERA", Vector2(11.2, 2.4)); dijo("c3Escalera"); await calla(); await pasa(1.2); await foto("9-escalera"); await pasa(4.0); ve("termina", j.acaba > 0.98); await foto("9-fin"); clic(MOUSE_BUTTON_LEFT, true); await pasa(0.3); clic(MOUSE_BUTTON_LEFT, false); await pasa(0.3); ve("vuelve al menú", j.titulo > 0.0)
func todo() -> void: await pieza(); await depto(); await pasillo(); await sietea(); await pelea(); await final()
func desde(k: int) -> void: j.empieza_en(k); await pasa(1.2)
func ramirez() -> void: await desde(4); await pelea(); await final()
func torpes() -> void: torpe = true; for s in 4: seed(s); visto = {"ataca": 1, "agarra": 1, "encima": 1, "acecha": 1, "duda": 1, "descoloca": 1, "rendido": 1, "techo": 1, "empujado": 1}; tiros = 100; await desde(4); await calla(); await ir(Vector2(17.6, 4.4)); await pasa(0.8); await calla(); await pasa(1.1); await lucha(); print("    semilla ", s, " vida ", j.josefa.vida, " tiros ", tiros - 100, " R ", j.ramirez.vida, " ", visto.keys().slice(9)); await pasa(0.5); j.vuelve_al_menu() if j.has_method("vuelve_al_menu") else null; await pasa(5.0)
func medio() -> void: await desde(1); await calla(); await depto(); await pasillo(); await sietea()
func dedo(i: int, p: Vector2, si: bool) -> void: var e := InputEventScreenTouch.new(); e.index = i; e.position = p; e.pressed = si; Input.parse_input_event(e)
func corre_dedo(i: int, p: Vector2) -> void: var e := InputEventScreenDrag.new(); e.index = i; e.position = p; Input.parse_input_event(e)
func aprieta(n: String) -> bool:
	for b in j.controles.botones(): if b[0] == n: dedo(5, b[1], true); await pasa(0.08); dedo(5, b[1], false); await pasa(0.08); return true
	return false
## Con los dedos, en tamaño teléfono: alumbrar, la lupa, tirar, arrepentirse, empujar y zafarse.
func dedos() -> void:
	await desde(1); dedo(0, Vector2(800, 80), true); await pasa(0.05); dedo(0, Vector2(800, 80), false); await pasa(0.3); for i in 6: if j.hud.hablando(): await pasa(0.3); dedo(0, Vector2(800, 80), true); await pasa(0.05); dedo(0, Vector2(800, 80), false)
	await pasa(0.3); ve("usa los dedos", j.controles.dedos); var J: Josefa = j.josefa; var C: Controles = j.controles; await foto("d-camina"); var p := J.pos; var c := C.lugar_palanca(); dedo(1, c, true); corre_dedo(1, c + Vector2(0, C.radio())); await pasa(0.5); dedo(1, c, false); ve("camina con la palanca", p.distance_to(J.pos) > 0.3)
	dedo(5, C.lugar_tiro(), true); await pasa(0.3); dedo(1, c, true); corre_dedo(1, c + Vector2(C.radio(), 0)); await pasa(0.2); p = J.pos; await pasa(0.5); ve("alumbrar: no camina y la luz va con la palanca", p.distance_to(J.pos) < 0.15 and Vector3(J.mira.x, 0, J.mira.y).dot(j.cam.basis.x) > 0.7); await foto("d-alumbra"); dedo(1, c, false); dedo(5, C.lugar_tiro(), false); await pasa(0.2)
	for i in 3: ve("lupa %d" % (i + 1), await aprieta("lupa") and j.vista == (i + 1) % 3); await pasa(0.6); if i < 2: await foto("d-lupa%d" % (i + 1))
	await desde(4); for i in 6: if j.hud.hablando(): await pasa(0.3); dedo(0, Vector2(800, 80), true); await pasa(0.05); dedo(0, Vector2(800, 80), false)
	var k: int = J.cargada; dedo(5, C.lugar_tiro(), true); await pasa(0.5); ve("sostener apunta, sin gastar", j.apuntando and J.cargada == k); await foto("d-apunta"); corre_dedo(5, C.lugar_tiro() + Vector2(0, -C.medida() * 0.3)); await pasa(0.1); ve("dedo afuera: NO TIRA", C.no_tira); dedo(5, Vector2(900, 100), false); await pasa(0.3); ve("no gastó", J.cargada == k)
	dedo(5, C.lugar_tiro(), true); await pasa(0.6); dedo(5, C.lugar_tiro(), false); await pasa(0.3); ve("soltar tira", J.cargada == k - 1); await pasa(0.5); ve("empujar", await aprieta("salta") and J.estado == "empuja"); await pasa(0.7)
	J.cargada = 5; var q: Rect2 = j.hud.caja_arma(); dedo(2, q.get_center(), true); await pasa(0.05); dedo(2, q.get_center(), false); await pasa(0.1); ve("tocar el arma recarga", J.estado == "recarga"); await pasa(1.4); var R: Ramirez = j.ramirez; R.visible = true; R.pos = J.pos + J.mira * 0.6; R._pone("agarra", "agarra"); J.la_agarra(R, false); await pasa(0.2); await foto("d-agarra"); for i in 9: await aprieta("golpe")
	ve("se zafa a toques", J.estado != "agarrada" and J.vida > 3); await foto("d-pelea")
