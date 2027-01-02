extends SceneTree
# Juega sola, con teclas, mouse y dedos de verdad: godot --path . --fixed-fps 60 -s herramientas/probar.gd -- caso [carpeta]
var j: Node
var dir := "/tmp/f"
var abajo := {}
var fallas := 0
var raton := Vector2(640, 360)
func _init() -> void:
	var a := OS.get_cmdline_user_args(); if a.size() > 1: dir = a[1]
	RenderingServer.render_loop_enabled = "video" in a; seed(7); j = load("res://iso_edificio/juego.tscn").instantiate(); root.add_child(j); if j.get_script() == null or not "titulo" in j: print("FALLA: no compila"); quit(1); return
	await pasa(1.6); if a[0] == "titulo": await foto("titulo"); quit(); return
	await toque(KEY_E); await pasa(1.6); ve("empieza", j.titulo <= 0.0)
	j.historia._presentado = a[0] != "cine" # en las demás, Ramírez sale del baño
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
func usa(t: String, desde: Vector2, cerca := 0.4) -> bool:
	await calla(); await ir(desde, cerca); for q in j.historia._lugares: if q.t == t and q.c == j.mundo.cuarto(j.josefa.pos): hacia(Vector2(q.p.x, q.p.z) - j.josefa.pos); await pasa(0.12); suelta(); await pasa(0.25); break
	var bien: bool = j.accion_texto() == t; if not bien: print("    en ", j.josefa.pos, " mira ", j.josefa.mira, " estado ", j.josefa.estado, " quieta ", j.historia.quieta(), " habla ", boca(), " paso ", j.historia.paso)
	ve("%s (%s)" % [t, j.accion_texto()], bien); await toque(KEY_E); await pasa(0.3); return bien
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
	var R: IsoERamirez = j.ramirez; var J: IsoEJosefa = j.josefa; var n := 0
	for i in 5000:
		if J.vida <= 0 or R.estado in ["muere", "cadaver"]: break
		if not visto.has(R.estado): visto[R.estado] = true; if R.estado in ["ataca", "agarra", "encima", "acecha", "duda", "descoloca", "rendido", "techo", "empujado"]: await pasa(0.18); await foto("8-" + R.estado)
		if J.estado == "agarrada":
			if J.como.pide == "lados": tecla(KEY_D, i % 2 == 0); tecla(KEY_A, i % 2 == 1); await pasa(0.12)
			else: await toque(KEY_SPACE)
			continue
		if R.arriba(): await baja(); hacia((Vector2(16.5, 5.4) - J.pos).rotated(1.2) if J.pos.distance_to(Vector2(16.5, 5.4)) < 2 else Vector2(16.5, 5.4) - J.pos); tecla(KEY_SHIFT, true); await pasa(0.1); continue
		suelta(); var l := R.pos.distance_to(J.pos)
		if R.estado == "rendido": await baja(); await ir(R.pos, 1.1, false, 2.0); hacia(R.pos - J.pos); await pasa(0.05); suelta(); await toque(KEY_E); await pasa(0.3); continue
		if J.vida <= 2 and J.botiquin > 0: await toque(KEY_H); continue
		if J.estado == "recarga" and l < 2.5: hacia(J.pos - R.pos); tecla(KEY_SHIFT, true); await pasa(0.1); suelta(); continue
		if l < 1.6 and R.estado in ["ataca", "salta"] and (not torpe or i % 2 == 0): await toque(KEY_SPACE); await pasa(0.4); continue
		if J.cargada + J.balas == 0: await baja(); await ir(R.pos, 1.2, false, 1.0); clic(MOUSE_BUTTON_LEFT, true); await pasa(0.05); clic(MOUSE_BUTTON_LEFT, false); await pasa(0.5); continue
		if not j.se_ve(R.pos): await pasa(0.1); continue
		apunta(R.position + Vector3(0, 0.8, 0) + (Vector3(randf_range(-.8, .8), 0, randf_range(-.8, .8)) if torpe else Vector3.ZERO)); await pasa(0.5 if torpe else 0.3); if R.tirable() and J.estado == "libre": clic(MOUSE_BUTTON_LEFT, true); await pasa(0.04); clic(MOUSE_BUTTON_LEFT, false); tiros += 1
		if tiros == 4 or tiros == 9: await foto("8-tira%d" % tiros)
	suelta(); await baja()
func final() -> void: await ir(Vector2(11.3, 4.0), 0.6, true, 25.0); await usa("ESCALERA", Vector2(11.2, 2.4)); dijo("c3Escalera"); await calla(); await pasa(7.0); ve("llega al 6", j.mundo.ahora == "piso6")
func todo() -> void: await pieza(); await depto(); await pasillo(); await sietea(); await pelea(); await final(); await pasa(1.0); dijo("c3Piso6") # el 6 sigue en "seis", que corre aparte
func desde(k: int) -> void: j.empieza_en(k); await pasa(1.2)
func ramirez() -> void: await desde(4); await pelea(); await final()
## La cinemática de Ramírez: arranca al salir de la pieza, el juego queda quieto, se puede saltear, no se repite, y él se tira del techo.
func cine() -> void:
	await desde(4); var C: IsoECinematica = j.historia.cine; var R: IsoERamirez = j.ramirez; await calla(); ve("en la pieza no arranca", C.fase == "no"); await ir(Vector2(17.6, 4.4), 0.4, false, 3.0); ve("arranca al salir", C.tapa() and j.mundo.puertas.bano7a.abierta)
	var p: Vector2 = j.josefa.pos; hacia(Vector2.DOWN); await pasa(0.6); suelta(); ve("el juego queda quieto", p == j.josefa.pos and R.estado == "fuera"); ve("se lee lo del baño: " + C._letra.text, C._letra.visible and j._hechos.has("c3BanoAbierto")); await foto("k-dice")
	await toque(KEY_E); await foto("k-saltea"); ve("un toque no la saltea", C.fase == "anda"); await pasa(3.5); ve("y se le pasa", C._pide <= 0.0); j._pausa(true); var t0 := C.t; await pasa(1.0); ve("con la pausa se frena", C.t == t0 and not C.visible); j._pausa(false)
	while C.tapa() and C.t < 11.5: await process_frame
	ve("sisea", C._siseo); await foto("k-techo"); while C.tapa() and C.t < 14.0: await process_frame
	ve("grita", C._grito != null); await foto("k-grita"); while C.fase == "anda": await process_frame
	ve("vuelve con él arriba", R.estado == "acecha" and not j.historia.quieta() and j.historia.paso == "pelea"); ve("música de la pelea", j.son._suena.ends_with("ramirez.mp3")); await pasa(0.9); await foto("k-vuelve"); await pasa(0.45); await foto("k-cae"); await pasa(0.3); ve("cae: " + R.estado, R.estado in ["cae", "descoloca", "piso"] and j.josefa.vida == IsoEAjustes.VIDAS); ve("no tapa nada", C.fase == "no" and not C.visible); await lucha(); ve("murió Ramírez", j.historia.paso == "muerto")
	j._empieza(); await pasa(1.2); await calla(); await ir(Vector2(17.6, 4.4), 0.4, false, 3.0); await pasa(0.8); ve("al reintentar no se repite", not C.tapa()); dijo("c3BanoAbierto")
	j.historia._presentado = false; await desde(4); await calla(); await ir(Vector2(17.6, 4.4), 0.4, false, 3.0); await pasa(0.6); await toque(KEY_E); await toque(KEY_E); ve("dos toques la saltean", not C.tapa() and R.estado == "acecha"); await pasa(1.0); ve("y queda el juego", C.fase == "no"); j.josefa._hiere(9); await pasa(5.0); ve("si pierde, sigue", j.josefa.vida > 0 and not C.tapa())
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
	await pasa(0.3); ve("usa los dedos", j.controles.dedos); var J: IsoEJosefa = j.josefa; var C: IsoEControles = j.controles; await foto("d-camina"); var p := J.pos; var c := C.lugar_palanca(); dedo(1, c, true); corre_dedo(1, c + Vector2(0, C.radio())); await pasa(0.5); dedo(1, c, false); ve("camina con la palanca", p.distance_to(J.pos) > 0.3)
	dedo(5, C.lugar_tiro(), true); await pasa(0.3); dedo(1, c, true); corre_dedo(1, c + Vector2(C.radio(), 0)); await pasa(0.2); p = J.pos; await pasa(0.5); ve("alumbrar: no camina y la luz va con la palanca", p.distance_to(J.pos) < 0.15 and Vector3(J.mira.x, 0, J.mira.y).dot(j.cam.basis.x) > 0.7); await foto("d-alumbra"); dedo(1, c, false); dedo(5, C.lugar_tiro(), false); await pasa(0.2)
	for i in 3: ve("lupa %d" % (i + 1), await aprieta("lupa") and j.vista == (i + 1) % 3); await pasa(0.6); if i < 2: await foto("d-lupa%d" % (i + 1))
	await desde(4); for i in 6: if j.hud.hablando(): await pasa(0.3); dedo(0, Vector2(800, 80), true); await pasa(0.05); dedo(0, Vector2(800, 80), false)
	var k: int = J.cargada; dedo(5, C.lugar_tiro(), true); await pasa(0.5); ve("sostener apunta, sin gastar", j.apuntando and J.cargada == k); await foto("d-apunta"); corre_dedo(5, C.lugar_tiro() + Vector2(0, -C.medida() * 0.3)); await pasa(0.1); ve("dedo afuera: NO TIRA", C.no_tira); dedo(5, Vector2(900, 100), false); await pasa(0.3); ve("no gastó", J.cargada == k)
	dedo(5, C.lugar_tiro(), true); await pasa(0.6); dedo(5, C.lugar_tiro(), false); await pasa(0.3); ve("soltar tira", J.cargada == k - 1); await pasa(0.5); ve("empujar", await aprieta("salta") and J.estado == "empuja"); await pasa(0.7)
	J.cargada = 5; var q: Rect2 = j.hud.caja_arma(); dedo(2, q.get_center(), true); await pasa(0.05); dedo(2, q.get_center(), false); await pasa(0.1); ve("tocar el arma recarga", J.estado == "recarga"); await pasa(1.4); var R: IsoERamirez = j.ramirez; R.visible = true; R.pos = J.pos + J.mira * 0.6; R._pone("agarra", "agarra"); J.la_agarra(R, "frente"); await pasa(0.2); await foto("d-agarra"); for i in 9: await aprieta("golpe")
	ve("se zafa a toques", J.estado != "agarrada" and J.vida > 3); await foto("d-pelea")

# ---------- la escalera y el piso 6 ----------
func de(i: int) -> IsoEPoseido: return j.historia.seis.gente[i]
func escalera() -> void:
	await desde(4); j.ramirez.deja_muerto(Vector2(17, 6)); j.historia.paso = "muerto"; j.josefa.pos = Vector2(11.2, 3.0); await calla(); await usa("ESCALERA", Vector2(11.2, 2.4)); await calla()
	await pasa(1.6); ve("en la escalera", j.mundo.ahora == "escalera"); await foto("e-1"); await pasa(1.2); await foto("e-2"); await pasa(1.6); await foto("e-3"); await pasa(1.3); ve("llega al 6", j.mundo.ahora == "piso6"); await foto("e-4"); await pasa(1.0); dijo("c3Piso6"); await foto("e-5"); await calla()
func sube_y_baja() -> void:
	await calla(); await ir(Vector2(11.2, 2.4)); hacia(Vector2(0, -1)); await pasa(0.1); suelta(); await pasa(0.2); ve("BAJAR y SUBIR", j.accion_texto() == "BAJAR" and j.otra_accion() == "SUBIR"); await toque(KEY_Q); await pasa(1.7); await toque(KEY_E); await pasa(1.8); ve("sube al 7", j.mundo.ahora == "piso7" and j.historia.paso == "muerto"); await foto("e-arriba"); await usa("ESCALERA", Vector2(11.2, 2.4)); await pasa(1.7); await toque(KEY_E); await pasa(1.8); ve("vuelve al 6", j.mundo.ahora == "piso6")
## Pelea con los del piso 6. que: tiros o barreta.
func pega_a(l: Array, que := "tiros") -> void:
	var J: IsoEJosefa = j.josefa; var n := 0
	for i in 3000:
		if J.vida <= 0: break
		var z: IsoEPoseido = null; for q: IsoEPoseido in l: if q.vivo() and (z == null or q.pos.distance_to(J.pos) < z.pos.distance_to(J.pos)): z = q
		if z == null: break
		if j.hud.hablando(): await toque(KEY_E)
		if not visto.has(z.estado): visto[z.estado] = true; if z.estado in ["ataca", "dolor", "cae", "duda", "busca"]: await foto("s-%s-%s" % [z.tipo, z.estado])
		if J.estado == "agarrada":
			var k: String = J.como.pide; if not visto.has(k): visto[k] = true; await pasa(0.25); await foto("s-agarre-" + k)
			if k == "lados": tecla(KEY_D, i % 2 == 0); tecla(KEY_A, i % 2 == 1); await pasa(0.12)
			elif k == "tiron": hacia(-J.mira); await pasa(0.1)
			else: await toque(KEY_SPACE)
			continue
		suelta(); var d := z.pos.distance_to(J.pos)
		if J.vida <= 2 and J.botiquin > 0: await toque(KEY_H); continue
		if not j.se_ve(z.pos): await ir(z.pos, 1.0, false, 0.4); continue
		if que == "barreta" or J.cargada + J.balas == 0:
			await baja(); if d > 1.45: await ir(z.pos, 1.4, false, 0.3); continue
			mueve_raton(j.en_pantalla(z.position)); if z.estado == "ataca": await toque(KEY_SPACE); await pasa(0.35); continue
			clic(MOUSE_BUTTON_LEFT, true); await pasa(0.05); clic(MOUSE_BUTTON_LEFT, false); await pasa(0.22); n += 1; if n == 1: await foto("s-barretazo")
			await pasa(0.5); continue
		if d < 1.4 and z.estado == "ataca" and (not torpe or i % 2 == 0): await toque(KEY_SPACE); await pasa(0.4); continue
		apunta(z.position + Vector3(0, 1.0, 0) + (Vector3(randf_range(-.8, .8), 0, randf_range(-.8, .8)) if torpe else Vector3.ZERO)); await pasa(0.5 if torpe else 0.35); if z.tirable() and J.estado == "libre": clic(MOUSE_BUTTON_LEFT, true); await pasa(0.04); clic(MOUSE_BUTTON_LEFT, false); tiros += 1
	suelta(); await baja()
func pasillo6() -> void:
	await calla(); await foto("s-pasillo"); tiros = 0; await pega_a([de(0), de(1)]); print("    tiros ", tiros, " vida ", j.josefa.vida, " ", visto.keys()); ve("los dos del pasillo", not de(0).vivo() and not de(1).vivo() and j.josefa.vida > 0); await pasa(1.2); await foto("s-despues")
func seisb() -> void:
	await usa("ASCENSOR", Vector2(9.95, 2.5)); await foto("s-ascensor"); await usa("CARRITO", Vector2(10.3, 4.4)); await usa("MANCHA", Vector2(9.6, 6.6)); await ir(Vector2(8.0, 8.2)); await pasa(0.4); dijo("c3Hernan"); await calla(); await usa("BARRETA", Vector2(8.3, 7.4)); ve("barreta", j.josefa.barreta); await foto("s-6b"); await usa("ESCRITORIO", Vector2(3.4, 5.6)); ve("pilas", j.josefa.pilas == 4); await foto("s-escritorio"); await usa("CORCHO", Vector2(4.4, 5.3)); await usa("MAPA", Vector2(2.3, 5.2)); await foto("s-mapa"); await usa("TELESCOPIO", Vector2(1.6, 7.3)); await foto("s-telescopio")
	await usa("BAÑO", Vector2(5.4, 3.1)); await pasa(0.6); dijo("c3HnBano"); await usa("HELADERA", Vector2(7.7, 1.6)); await calla(); j.josefa.vida = 3; await usa("ALACENA", Vector2(7.6, 2.6)); ve("agua: vida %d" % j.josefa.vida, j.josefa.vida == 5); await foto("s-alacena"); await usa("PIEZA", Vector2(4.6, 3.5)); await pasa(0.8); dijo("c3PiezaHernan"); await calla()
	await usa("PIZARRA", Vector2(.8, 1.9)); await pasa(0.5); dijo("c3Pizarra"); await foto("s-pizarra"); await calla(); await foto("s-pizarra2"); await toque(KEY_E); await pasa(0.2); ve("cierra la pizarra", not j.hud.pizarra); await foto("s-pieza"); for q in [["CUADERNO", Vector2(2.0, 1.45)], ["COMPUTADORA", Vector2(1.2, 1.2)], ["TAZA", Vector2(3.0, 1.2)], ["PARCIALES", Vector2(2.1, 1.3)], ["CAMA", Vector2(2.9, 1.5)], ["CARPETA", Vector2(2.4, 3.1)], ["BIBLIOTECA", Vector2(1.0, 3.7)]]: await usa(q[0], q[1])
	await calla()
func seisa(como := "tiros") -> void:
	if not j.mundo.puertas["6a"].abierta: await usa("6 A", Vector2(11.5, 5.45)); dijo("c3Puerta6A"); await calla(); await pasa(0.7)
	await ir(Vector2(13.1, 5.5)); await pasa(0.3); dijo("c3Entra6A"); await foto("s-6a"); await calla(); await usa("BASTÓN", Vector2(14.5, 4.4)); await usa("ESTAMPITAS", Vector2(15.3, 4.6)); await foto("s-estampitas"); await usa("FOTOS", Vector2(16.5, 4.6)); await usa("TELE", Vector2(13.1, 7.5)); await foto("s-tele"); await usa("MÁQUINA", Vector2(19.9, 7.6)); await calla(); ve("Nélida sigue en su rincón", de(2).dormida())
	await ir(Vector2(18.2, 5.8)); hacia(Vector2(1, -0.7)); await pasa(0.15); suelta(); await pasa(0.3); await foto("s-nelida-rincon"); await ir(Vector2(19.0, 5.2), 0.5, false, 2.0); await pasa(0.3); ve("se da vuelta", de(2).despierto()); await foto("s-nelida"); visto.erase("busca"); visto.erase("ataca"); await pega_a([de(2)], como); ve("Nélida (vida %d)" % j.josefa.vida, not de(2).vivo() and j.josefa.vida > 0); await pasa(1.6); dijo("c3ViejaMuerta"); await calla()
	await usa("BAÑO", Vector2(19.5, 4.2)); await pasa(0.6); await usa("BOTIQUÍN", Vector2(19.4, 2.2)); ve("botiquines %d" % j.josefa.botiquin, j.josefa.botiquin >= 4); await foto("s-botiquin"); await calla(); await usa("PIEZA", Vector2(17.6, 4.2)); await pasa(0.6); await usa("VENTANA", Vector2(17.0, .8)); await foto("s-cuarto")
func final6() -> void: await ir(Vector2(11.2, 4.0), 0.6, true, 25.0); await usa("BAJAR", Vector2(11.2, 2.4)); dijo("c3Bajar"); await calla(); await pasa(7.5); ve("llega al 5", j.mundo.ahora == "piso5" and j.historia.paso == "cinco")
func seis() -> void: await desde(5); await pasa(0.6); dijo("c3Piso6"); await pasillo6(); await sube_y_baja(); ve("siguen muertos", not de(0).vivo()); await seisb(); await seisa(); await final6()
func nelida() -> void: await desde(6); await pasa(0.4); await seisa("barreta"); await final6()
func seis_b() -> void: await desde(5); de(0).pega(9, Vector2.RIGHT, true); de(1).pega(9, Vector2.RIGHT, true); await pasa(2.0); await seisb()
func agarres() -> void:
	for i in 3:
		await desde(5); await calla(); var z := de(i); j.josefa.pos = Vector2(10.6, 5.0); j.josefa.mira = Vector2(1, 0.3).normalized(); z.pos = j.josefa.pos + Vector2(0.8, 0.2); z.estado = "busca"; await pasa(0.4); if j.josefa.estado != "agarrada": z.agarra()
		await pasa(0.35); await foto("a-%d" % i); await pasa(0.3); await foto("a-%db" % i)
func torpes6() -> void:
	torpe = true
	for s in 4: seed(s + 10); visto = {"ataca": 1, "dolor": 1, "cae": 1, "duda": 1, "busca": 1, "lados": 1, "toques": 1, "tiron": 1}; tiros = 0; await desde(5); await pasa(0.5); await calla(); await pega_a([de(0), de(1)]); print("    semilla ", s, " vida ", j.josefa.vida, " tiros ", tiros); await pasa(5.0)
func muere6() -> void:
	await desde(5); await calla(); j.josefa.botiquin = 0; j.josefa.vida = 1; j.josefa.pos = Vector2(10.4, 5.2); de(1)._despierta(); await pasa(8.0); ve("murió y vuelve a empezar en el 6", j._hechos.has("c3Reinicio") and j.mundo.ahora == "piso6" and j.josefa.vida >= 4 and de(1).vivo())
func toca(p: Vector2) -> void: dedo(3, p, true); await pasa(0.05); dedo(3, p, false); await pasa(0.15)
func calla_d() -> void: for i in 8: if j.hud.hablando(): await pasa(0.3); await toca(Vector2(600, 480))
func dedos6() -> void:
	await desde(5); await toca(Vector2(800, 80)); await calla_d(); var J: IsoEJosefa = j.josefa; var C: IsoEControles = j.controles; var c := C.lugar_palanca(); J.pos = Vector2(11.25, 2.5); J.mira = Vector2(0, -1); await pasa(0.4); await foto("d6-escalera"); ve("botón SUBIR", await aprieta("accion2")); await pasa(1.8); ve("va por la escalera", j.mundo.ahora == "escalera"); await toca(Vector2(800, 300)); await pasa(1.5); ve("un toque la saltea", j.mundo.ahora == "piso7"); J.pos = Vector2(11.25, 2.5); J.mira = Vector2(0, -1); await pasa(0.6); await aprieta("accion"); await pasa(0.3); await calla_d(); await pasa(1.6); await toca(Vector2(800, 300)); await pasa(1.6); ve("de vuelta en el 6", j.mundo.ahora == "piso6"); await calla_d()
	var z := de(2); z.pos = J.pos + J.mira * 0.8; z.agarra(); await pasa(0.3); await foto("d6-muneca"); var h: Vector2 = -J.mira; var s := Vector2(Vector3(h.x, 0, h.y).dot(j.cam.basis.x), -Vector3(h.x, 0, h.y).dot(j.cam.basis.y)).normalized(); dedo(1, c, true); corre_dedo(1, c + s * C.radio()); await pasa(2.2); dedo(1, c, false); ve("se zafa tirando para atrás", J.estado != "agarrada"); await pasa(0.8); z.pega(20, Vector2.RIGHT, true)
	z = de(1); z.pos = J.pos + Vector2(0.4, 0); z.agarra(); await pasa(0.3); dedo(1, c, true); for i in 14: corre_dedo(1, c + Vector2(C.radio() * (1 if i % 2 else -1), 0)); await pasa(0.14)
	dedo(1, c, false); ve("se la saca de la espalda", J.estado != "agarrada"); for q in j.enemigos: q.pega(20, Vector2.RIGHT, true)
	await pasa(1.0); await calla_d(); j.mundo.abre("pieza6", true, true); J.pos = Vector2(1.2, 1.9); J.mira = Vector2(-1, 0); await pasa(0.6); await calla_d(); ve("PIZARRA", j.accion_texto() == "PIZARRA"); await aprieta("accion"); await calla_d(); await foto("d6-pizarra"); await toca(Vector2(400, 200)); ve("un toque la cierra", not j.hud.pizarra)

# ---------- el piso 5 ----------
func ci(i: int) -> IsoEPoseido: return j.historia.cinco.gente[i]
func pasillo5() -> void:
	await foto("c-titulo"); await pasa(5.2); dijo("c4Llega"); await foto("c-llega"); await calla(); tiros = 0; await pega_a([ci(0), ci(1)]); print("    tiros ", tiros, " vida ", j.josefa.vida, " ", visto.keys()); ve("los dos del pasillo", not ci(0).vivo() and not ci(1).vivo() and j.josefa.vida > 0); await pasa(1.4); await foto("c-pasillo")
	await usa("ASCENSOR", Vector2(9.95, 2.5)); await pasa(0.5); await foto("c-ascensor"); await calla(); await usa("CARTELERA", Vector2(9.6, 3.2)); await usa("MATAFUEGOS", Vector2(9.7, 5.7)); await usa("CAÑO", Vector2(9.8, 6.9)); await foto("c-cano"); await calla(); await usa("BAJAR", Vector2(11.2, 2.4)); dijo("c4NoBajar"); await calla()
func cincob() -> void:
	await usa("5 B", Vector2(9.5, 8.25)); await pasa(0.7); await ir(Vector2(8.2, 8.3)); await foto("c-5b"); await ir(Vector2(6.6, 7.9)); await foto("c-pareja"); ve("siguen en lo suyo", ci(2).dormida() and ci(3).dormida()); visto = {}; await ir(Vector2(4.8, 7.8), 0.4, false, 4.0); await pasa(0.4); ve("se levantan", ci(2).despierto()); await foto("c-levanta"); await pasa(0.7); await foto("c-levanta2"); await pega_a([ci(2), ci(3)]); ve("la pareja (vida %d)" % j.josefa.vida, not ci(2).vivo() and not ci(3).vivo() and j.josefa.vida > 0); await pasa(1.5); await foto("c-pareja2")
	j.josefa.vida = 2; await usa("MUEBLE", Vector2(8.2, 6.5)); ve("alfajor", j.josefa.vida == 4); await usa("FOTO", Vector2(3.3, 5.2)); var b: int = j.josefa.balas + j.josefa.cargada; await usa("PLACARD", Vector2(4.9, 2.95), 0.15); ve("balas", j.josefa.balas + j.josefa.cargada >= b + 20); await foto("c-placard5b"); await usa("PIEZA", Vector2(4.6, 3.6)); dijo("c5Pieza"); await usa("BAÑO", Vector2(5.4, 3.1)); await pasa(0.6); await usa("BOTIQUÍN", Vector2(5.7, 1.2)); await usa("VENTANA", Vector2(.7, 7.2)); await calla()
func cincoa() -> void:
	await usa("5 A", Vector2(11.5, 5.45)); await pasa(0.8); await ir(Vector2(13.1, 5.5)); await pasa(0.3); dijo("c4Entra5A"); await foto("c-5a"); await calla(); await usa("PILOTÍN", Vector2(12.7, 4.5)); await usa("JUGUETES", Vector2(15.2, 5.0)); await foto("c-juguetes"); await usa("MESITA", Vector2(14.4, 7.5)); await usa("MESA", Vector2(17.0, 6.1)); await foto("c-mesa"); await usa("BAÑO", Vector2(19.5, 4.2)); dijo("c4Bano5A"); await usa("HELADERA", Vector2(13.4, 1.6)); await foto("c-cocina5a"); await usa("ALACENA", Vector2(13.6, 1.0)); await usa("VENTANA", Vector2(12.9, 1.0))
	await usa("PIEZA", Vector2(17.6, 4.1)); await pasa(0.7); await ir(Vector2(17.5, 3.1)); await pasa(0.3); dijo("c4PiezaEspe"); await foto("c-pieza"); await calla(); await usa("CARPA", Vector2(16.0, 1.9)); await usa("CAMITA", Vector2(17.4, 1.2)); await usa("DIBUJOS", Vector2(15.9, .9)); await foto("c-dibujos"); await usa("ESTRELLITAS", Vector2(15.2, 2.75)); await foto("c-estrellas"); await calla(); await ir(Vector2(15.75, 1.1)); hacia(Vector2(-1, 0)); await pasa(0.1); suelta(); await pasa(0.2); ve("ESCUCHAR", j.otra_accion() == "ESCUCHAR"); await toque(KEY_Q); await pasa(0.2); dijo("c4Llanto"); await usa("PLACARD", Vector2(15.75, 1.1)); await pasa(0.7); await foto("c-placard"); await pasa(0.8); ve("se la ve de cerca", j.hud.cuadro == "espe"); await foto("c-espe"); await calla(); await pasa(0.5); ve("Espe la sigue", j.espe.esta() and j.espe.modo == "sigue"); await foto("c-sigue"); await usa("PLACARD", Vector2(15.75, 1.1)); dijo("c4PlacardVacio"); await calla()
func otro() -> void:
	await calla(); await ir(Vector2(17.6, 4.6)); await pasa(0.4); await foto("c-juntas"); ve("Espe cerca (%.1f)" % j.espe.pos.distance_to(j.josefa.pos), j.espe.pos.distance_to(j.josefa.pos) < 2.6); await ir(Vector2(11.3, 5.45)); await pasa(0.3); var R: IsoERamirez = j.historia.cinco.ramirez; ve("aparece el otro", R.estado == "asoma"); await foto("c-asoma"); await pasa(0.5); dijo("c4Escalera"); await calla(); await pasa(0.3); await lucha5(R); print("    tiros ", tiros, " vida ", j.josefa.vida, " Espe ", j.espe.vida, " estados ", visto.keys()); await pasa(2.0); ve("se fue por el ducto", j.historia.tiene.has("huyo5")); dijo("c4MutHuyo"); await calla(); await pasa(1.0); ve("Espe vuelve", j.espe.modo == "sigue"); await foto("c-despues")
func lucha5(R: IsoERamirez) -> void:
	var J: IsoEJosefa = j.josefa; tiros = 0; visto = {}; var i := 0
	while i < 1500 and J.vida > 0 and j.espe.vida > 0 and R.estado != "fuera":
		i += 1; if not visto.has(R.estado): visto[R.estado] = true; await pasa(0.12); await foto("c-r-" + R.estado); if R.estado == "ducto": await pasa(0.75); await foto("c-r-ducto1"); await pasa(0.35); await foto("c-r-ducto2")
		if J.estado == "agarrada":
			if J.como.pide == "lados": tecla(KEY_D, i % 2 == 0); tecla(KEY_A, i % 2 == 1); await pasa(0.12)
			else: await toque(KEY_SPACE)
			continue
		if R.estado in ["huye", "ducto"]: await baja(); suelta(); await pasa(0.05); continue
		if R.arriba(): await baja(); hacia(Vector2(10.5, 6.0 + 2.5 * sin(i * 0.12)) - J.pos); tecla(KEY_SHIFT, true); await pasa(0.1); continue
		suelta(); var l := R.pos.distance_to(J.pos)
		if J.vida <= 2 and J.botiquin > 0: await toque(KEY_H); continue
		if l < 1.6 and R.estado in ["ataca", "salta"] and (not torpe or i % 2 == 0): await toque(KEY_SPACE); await pasa(0.4); continue
		if not j.se_ve(R.pos): await pasa(0.1); continue
		apunta(R.position + Vector3(0, 0.8, 0) + (Vector3(randf_range(-.8, .8), 0, randf_range(-.8, .8)) if torpe else Vector3.ZERO)); await pasa(0.5 if torpe else 0.3); if R.tirable() and J.estado == "libre": clic(MOUSE_BUTTON_LEFT, true); await pasa(0.04); clic(MOUSE_BUTTON_LEFT, false); tiros += 1
	suelta(); await baja()
func final5() -> void: await usa("BAJAR", Vector2(11.2, 2.4)); dijo("c4Bajar"); await calla(); await pasa(2.2); ve("Espe en la escalera", j.espe.modo == "escalera"); await foto("c-escalera"); ve("sigue la bajada", j.bajada.suya())
func cinco1() -> void: await desde(7); await pasillo5()
func cinco2() -> void: await desde(7); await calla(); ci(0).pega(9, Vector2.RIGHT, true); ci(1).pega(9, Vector2.RIGHT, true); await pasa(7.0); await calla(); j.josefa.pos = Vector2(10.3, 8.0); await cincob()
func cinco3() -> void: await desde(7); ci(0).pega(9, Vector2.RIGHT, true); ci(1).pega(9, Vector2.RIGHT, true); await pasa(6.0); await calla(); await cincoa()
func cinco4() -> void: await desde(8); await otro(); await final5()
## A Espe la agarran, la defiende; después sin defenderla; y va con Josefa al 6.
func espe() -> void:
	await desde(8); await calla(); j.historia.tiene["huyo5"] = true; var E: IsoEEspe = j.espe; await ir(Vector2(13.2, 6.0)); j.despues(0.0, func() -> void: j.historia.cinco.puebla([]); j.quienes()); await pasa(0.2); var z := ci(1); z.pos = E.pos + Vector2(2.2, 0.3); z.estado = "busca"; await pasa(0.25); ve("se asusta: " + E.modo, E.modo in ["dura", "huye"]); await foto("n-susto"); await pasa(0.8); await foto("n-huye"); z.pos = E.pos + Vector2(0.5, 0); E._libre = 0.0; z.estado = "tiene"; E.agarrada(z); await pasa(0.3); await foto("n-agarrada"); z.empujado(Vector2.RIGHT); await pasa(0.1); ve("un empujón la salva (%d)" % E.vida, E.modo != "agarrada" and E.vida == 3)
	z.pos = E.pos + Vector2(0.5, 0); z.estado = "tiene"; E.agarrada(z); await pasa(2.4); ve("la muerden y se suelta sola (%d)" % E.vida, E.vida == 2 and E.modo != "agarrada"); z.pega(20, Vector2.RIGHT, true); ci(0).pega(20, Vector2.RIGHT, true); await pasa(3.0); ve("vuelve con Josefa: " + E.modo, E.modo == "sigue"); await ir(Vector2(11.2, 3.0)); await usa("BAJAR", Vector2(11.2, 2.4)); await calla(); j.bajada.estado = ""; j.escalera.fase = 0; j.historia._quieta = false; j.guia = null; await pasa(0.3)
	hacia(Vector2(0, -1)); await pasa(0.1); suelta(); await pasa(0.2); await toque(KEY_Q); await pasa(2.0); await foto("n-escalera"); await pasa(6.0); ve("en el 6 con Espe", j.mundo.ahora == "piso6" and E.visible and E.pos.distance_to(j.josefa.pos) < 2.0); await foto("n-seis")
	E.vida = 1; E._hiere(); await pasa(1.0); await foto("n-perdida"); await pasa(3.5); ve("vuelve a empezar con ella (%d)" % E.vida, E.vida >= 2 and j._hechos.has("c3Reinicio"))
func torpes5() -> void: torpe = true; for s in 3: seed(s + 30); await desde(8); await calla(); await ir(Vector2(11.3, 5.45)); await pasa(0.8); await calla(); await lucha5(j.historia.cinco.ramirez); print("    semilla ", s, " vida ", j.josefa.vida, " Espe ", j.espe.vida, " tiros ", tiros, " R ", j.historia.cinco.ramirez.vida, " ", j.historia.cinco.ramirez.estado); await pasa(1.0)
func torpes5b() -> void: torpe = true; for s in 3: seed(s + 40); visto = {"ataca": 1, "dolor": 1, "cae": 1, "duda": 1, "busca": 1, "lados": 1, "toques": 1}; tiros = 0; await desde(7); await pasa(4.0); await calla(); await pega_a([ci(0), ci(1)]); print("    semilla ", s, " pasillo: vida ", j.josefa.vida, " tiros ", tiros); await pasa(1.5); j.josefa.pos = Vector2(8.2, 8.2); j.historia.cinco._cinco_b(); ci(2)._despierta(); await pega_a([ci(2), ci(3)]); print("    pareja: vida ", j.josefa.vida, " tiros ", tiros); await pasa(1.0)
func dedos5() -> void:
	await desde(7); await toca(Vector2(800, 80)); await pasa(4.0); await calla_d(); var J: IsoEJosefa = j.josefa; ci(0).pega(20, Vector2.RIGHT, true); ci(1).pega(20, Vector2.RIGHT, true); await pasa(1.6); await calla_d(); await foto("d5-pasillo"); j.mundo.abre("cuarto5a", true, true); J.pos = Vector2(15.7, 1.1); J.mira = Vector2(-1, 0); await pasa(0.7); await calla_d(); await foto("d5-placard"); ve("botón ESCUCHAR", await aprieta("accion2")); await pasa(0.2); dijo("c4Llanto"); await calla_d(); ve("botón PLACARD", await aprieta("accion")); await pasa(1.4); await foto("d5-espe"); ve("sin botones de cerca", j.controles.botones().is_empty() or j.historia.quieta()); for i in 10: if j.hud.hablando(): await pasa(0.35); await toca(Vector2(600, 480))
	await pasa(0.6); ve("Espe la sigue", j.espe.esta() and j.hud.cuadro == ""); j.mundo.abre("5a", true, true); J.pos = Vector2(11.4, 5.45); await pasa(0.9); await foto("d5-asoma"); await calla_d(); await pasa(0.3); ve("trepó", j.historia.cinco.ramirez.estado != "asoma"); var R: IsoERamirez = j.historia.cinco.ramirez; R.visible = true; R._al_piso(1.0); R.pos = J.pos + Vector2(-0.8, 0.6); R.vida = 4.5; await pasa(0.2); R.pega(1.0, Vector2.LEFT, true); ve("se escapa", R.estado == "huye"); await pasa(9.0); ve("por el ducto", j.historia.tiene.has("huyo5")); await foto("d5-fin")
var saca := [] ## qué fotos faltan
## La bajada: la juega bien. torpe: tira tarde y no esquiva.
func baja_todo(fotos := true) -> void:
	var B: IsoEBajada = j.bajada; var J: IsoEJosefa = j.josefa; var hechas := {}; var i := 0
	var tope: int = Time.get_ticks_msec() + 80000
	while Time.get_ticks_msec() < tope and j.acaba <= 0.0 and j._muerto <= 0.0:
		i += 1; var clave := "%s%d%s" % [B.estado, B._van, B.bicho.estado if B.estado == "caza" else ""]
		if fotos and not hechas.has(clave): hechas[clave] = 1; await pasa(0.22); await foto("e-" + clave); print("    ", clave, " va %.1f vida %d balas %d" % [B.va, J.vida, J.cargada])
		if B.estado == "corre" and fotos and i % 45 == 0: await foto("e-c%03d" % int(B.va * 10))
		if B.pide(): await toque(KEY_E); await pasa(0.02 if not torpe else 0.12); continue
		if J.estado == "agarrada": tecla(KEY_D, i % 2 == 0); tecla(KEY_A, i % 2 == 1); await pasa(0.12); continue
		suelta()
		if B.estado == "caza" and B.bicho.tirable() and J.estado == "libre":
			apunta(B.bicho.position + Vector3(0, 0.2, 0)); await pasa(0.5 if torpe else 0.3); if B.bicho.tirable(): clic(MOUSE_BUTTON_LEFT, true); await pasa(0.04); clic(MOUSE_BUTTON_LEFT, false); tiros += 1
			continue
		if B.estado != "caza": await baja()
		await process_frame
	suelta(); await baja()
func salto(n: int, de: String) -> void: await desde(9); j._guarda.bajada = {"va": j.bajada._marca[de] - 2.0, "van": n}; j._empieza(); await pasa(0.6)
func bajada2() -> void: await salto(1, "palier3"); await baja_todo(); ve("fin (vida %d)" % j.josefa.vida, j.acaba > 0.0 and j.historia.tiene.has("rubia") and j.historia.tiene.has("cuadrupedo"))
func bajada() -> void: await desde(9); await foto("e-0"); await baja_todo(); ve("llega a la planta baja (vida %d)" % j.josefa.vida, j.historia.paso == "cero"); ve("salvó a la rubia", j.historia.tiene.has("rubia")); ve("reventó", j.historia.tiene.has("cuadrupedo"))
func hasta(c: Callable, s := 25.0) -> void:
	for i in int(s * 60.0):
		if c.call(): return
		await process_frame
## Sin tirar: la agarra, se zafa; la mata, y sigue desde la misma frenada.
func bajada3() -> void:
	await salto(0, "palier2"); var B: IsoEBajada = j.bajada; var J: IsoEJosefa = j.josefa; var c := B.bicho; await hasta(func() -> bool: return J.estado == "agarrada")
	ve("la agarra: " + c.estado, J.estado == "agarrada" and c.estado == "encima"); await pasa(0.3); await foto("e3-agarra"); for i in 30: if J.estado == "agarrada": tecla(KEY_D, i % 2 == 0); tecla(KEY_A, i % 2 == 1); await pasa(0.1)
	suelta(); ve("se zafa (vida %d)" % J.vida, J.estado != "agarrada" and J.vida >= 4 and c.estado != "encima"); await pasa(0.2); await foto("e3-zafa")
	await hasta(func() -> bool: return c.estado == "salta")
	var p0 := J.pos; await pasa(0.05); tecla(KEY_SHIFT, true); hacia(Vector2(1 if J.pos.x < 2.8 else -1, 0)); await hasta(func() -> bool: return c.estado != "salta")
	suelta(); print("    esquivando: ", c.estado, " de ", p0, " a ", J.pos, " él caía en ", c._a); await hasta(func() -> bool: return c.estado == "salta")
	await pasa(0.05); await toque(KEY_SPACE); await pasa(0.25); print("    empujando: ", c.estado, " ", J.estado); J.vida = 1; J._intocable = 0.0; await hasta(func() -> bool: return J.estado == "muerta")
	ve("la mata", J.estado == "muerta"); await foto("e3-muerta"); await pasa(4.0); ve("sigue desde la frenada (van %d, vida %d)" % [B._van, J.vida], B.suya() and B._van <= 1 and B.va > 17.0 and J.vida >= 4); await foto("e3-vuelve")
	await salto(1, "palier3"); await hasta(func() -> bool: return B.estado == "rubia" and B._apretada.fin == "mal")
	await pasa(0.5); await foto("e3-se-la-llevan"); await pasa(2.0); ve("sin la rubia sigue: " + B.estado, B.estado != "rubia" and not j.historia.tiene.has("rubia"))
func torpesc() -> void: await torpesb(70)
func torpesb(de := 60) -> void: torpe = true; for s in 1: seed(s + de); await desde(9); await baja_todo(false); print("    semilla ", s, " vida ", j.josefa.vida, " tiros ", tiros, " llegó ", j.acaba > 0.0, " rubia ", j.historia.tiene.has("rubia")); tiros = 0; j.acaba = 0.0; await pasa(0.5)
func dedosb() -> void:
	await salto(0, "palier2"); await toca(Vector2(800, 80)); var B: IsoEBajada = j.bajada; var C: IsoEControles = j.controles; await salto(0, "medio1"); ve("corriendo no hay botones", C.botones().size() <= 1); await hasta(func() -> bool: return B.estado == "caza")
	await pasa(0.5); await foto("db-caza"); var J: IsoEJosefa = j.josefa; var n := J.cargada; dedo(5, C.lugar_tiro(), true); await pasa(0.35); await foto("db-apunta"); ve("arranca apuntándole", absf(angle_difference(J.mira.angle(), (B.bicho.pos - J.pos).angle())) < 1.2); dedo(5, C.lugar_tiro(), false); await pasa(0.1); ve("tira al soltar", J.cargada == n - 1); B.bicho.aguanta = 1; B.bicho.estado = "quieto"; B.bicho.pega(1, Vector2.LEFT, true); await hasta(func() -> bool: return B.pide())
	await foto("db-rubia"); for i in 40: if B.pide(): await aprieta("accion")
	ve("la saca con el botón", j.historia.tiene.has("rubia"))
func bajan() -> void: await desde(8); await calla(); j.historia.tiene["huyo5"] = true; await ir(Vector2(11.2, 3.0)); await usa("BAJAR", Vector2(11.2, 2.4)); await calla(); await pasa(2.0); ve("entra a la bajada", j.bajada.suya()); j.bajada.va = j.bajada._largo - 1.5; j.bajada._van = 4; await pasa(3.0); await pasa(1.0); ve("llegan a la planta baja", j.mundo.ahora == "piso0" and j.historia.paso == "cero" and not j.bajada.suya())

# ---------- la planta baja y el 1º ----------
func pb0() -> void: await desde(10); await foto("p-a"); await calla(); await pasa(1.6); await foto("p-b"); await pasa(1.5); await foto("p-c"); await calla(); await pasa(1.5); await foto("p-d")
func uno0() -> void: await desde(11); await calla(); await foto("p-1a"); j.mundo.abre("1b", true); j.historia.tiene["puerta1b"] = true; await ir(Vector2(7.6, 7.6)); await foto("p-1b"); await ir(Vector2(4.6, 6.6)); hacia(Vector2(0, -1)); await pasa(.2); suelta(); await foto("p-1c")
func ap(q: Vector3) -> void: mueve_raton(j.en_pantalla(q))
## La pelea con el ascensor.
func asc() -> void:
	await desde(10); await calla(); await hasta(func() -> bool: return j.historia.cero.masa.estado == "pelea"); await calla(); var M: IsoEMasa = j.historia.cero.masa; ve("se lleva a Espe", j.espe.modo == "aire"); await foto("a-1")
	var J: IsoEJosefa = j.josefa; M.pega(1.0, Vector2.UP, true); ve("primero, Espe", M.vida == IsoEAjustes.M_VIDA); clic(2, true); var n := 0; var b := J.cargada + J.balas
	while not M.libre and n < 40:
		n += 1; ap(M.brazos[0].blanco()); await pasa(.3); if n == 2: await foto("a-2")
		if J.estado == "agarrada": await zafa(); continue
		clic(1, true); await pasa(.05); clic(1, false); await pasa(.35)
	ve("la suelta (%d tiros)" % (b - J.cargada - J.balas), M.libre); await foto("a-3"); await pasa(1.6); await foto("a-4"); await calla(); ve("Espe cayó y se esconde", j.espe.modo in ["huye", "esconde", "dura", "sigue"]); b = J.cargada + J.balas; n = 0
	while M.estado == "pelea" and n < 90:
		n += 1; J.vida = 6; ap(M.blanco()); await pasa(.3); if n == 6: await foto("a-5")
		if J.estado == "agarrada": await zafa(); continue
		clic(1, true); await pasa(.05); clic(1, false); await pasa(.35)
	clic(2, false); ve("muere (%d tiros)" % (b - J.cargada - J.balas), M.vida <= 0.0); await pasa(1.0); await foto("a-6"); await pasa(1.4); await foto("a-7"); await pasa(1.6); await foto("a-8"); await pasa(1.5); ve("cayó la columna", M.columna >= 1.0 and M.estado == "muerto" and j.historia.tiene.has("asc_muerto"))
	await calla(); J.pos = Vector2(4.0, 5.0); await pasa(1.0); await foto("a-9"); await ir(Vector2(.6, 5.0), .4, false, 5.0); ve("la columna tapa la puerta", J.pos.x > 1.7); await foto("a-10")
func zafa() -> void: for i in 30: if j.josefa.estado == "agarrada": await toque(KEY_E)
func col() -> void:
	await desde(10); await calla(); await hasta(func() -> bool: return j.historia.cero.masa.estado == "pelea"); await calla(); var M: IsoEMasa = j.historia.cero.masa; M.brazos[0].pega(9, Vector2.UP, true); await pasa(1.6); await calla(); M._muere(); await hasta(func() -> bool: return M.columna > .45); await foto("k-1"); await hasta(func() -> bool: return M.columna >= 1.0); await pasa(.15); await foto("k-2"); await pasa(2.5); await calla()
	var c: MeshInstance3D = j.mundo.piezas.columna; print("ZZ ", c.visible, c.global_transform, c.get_aabb()); j.josefa.pos = Vector2(3.6, 5.6); hacia(Vector2(-1, -.05)); await pasa(.5); suelta(); await pasa(.6); await foto("k-3"); await usa_d()
	await foto("k-4")
func usa_d() -> void: await toque(KEY_E); await pasa(1.5)
func H() -> Dictionary: return j.historia.tiene
## El 1º: sin limpiar a don Rubén no se toca nada; el .38, la llave, y afuera por servicio.
func uno() -> void:
	await desde(11); await calla(); var J: IsoEJosefa = j.josefa; var Z: IsoECero = j.historia.cero; await ir(Vector2(9.55, 8.2)); await usa("1 B", Vector2(9.6, 8.25)); await pasa(.25); await foto("u-1"); ve("sale sin charla", Z.ruben.despierto() and not j.hud.hablando()); await pasa(1.2); await foto("u-2")
	var v := J.vida; var n := 0; clic(2, true)
	while Z.ruben.vivo() and n < 60:
		n += 1; J.vida = 6; ap(Z.ruben.position + Vector3(0, 1, 0)); await pasa(.3); if n == 3: await foto("u-3")
		if J.estado == "agarrada": await zafa(); continue
		clic(1, true); await pasa(.05); clic(1, false); await pasa(.35)
		if J.quedan() + J.sueltas() == 0: J.balas = 5; print("  sin balas")
	clic(2, false); ve("don Rubén cae (%d vueltas)" % n, not Z.ruben.vivo()); await pasa(2.0); await calla(); await foto("u-4")
	await ir(Vector2(7.35, 5.7)); await usa("CAJÓN", Vector2(7.35, 5.6)); await pasa(.6); await foto("u-5"); await calla(); await pasa(.5); ve("el .38", J.revolver and J.con_revolver and J.tambor == 6 and J.balas38 == 12); await foto("u-6"); await toque(KEY_TAB); ve("cambia de arma", not J.con_revolver); await toque(KEY_TAB); clic(2, true); await pasa(.6); clic(1, true); await pasa(.05); clic(1, false); await foto("u-7"); await pasa(.3); clic(2, false); ve("tira con el .38", J.tambor == 5)
	await ir(Vector2(5.7, 5.5)); await usa("LLAVERO", Vector2(5.7, 5.3)); await pasa(.5); await calla(); ve("las llaves", H().has("llaves0"))
	await llega_a(Vector2(9.7, 8.25)); await llega_a(Vector2(11.25, 2.7)); await usa("BAJAR", Vector2(11.25, 2.5)); await hasta(func() -> bool: return j.mundo.ahora == "piso0"); await pasa(1.2); await foto("u-8"); ve("abajo, con todo muerto", Z.masa.estado == "muerto" and Z.masa.columna >= 1.0 and j.espe.visible)
	await llega_a(Vector2(6.45, 2.6)); await usa("SERVICIO", Vector2(6.45, 2.5)); await pasa(.5); await foto("u-9"); await calla(); await pasa(1.6); await foto("u-10"); ve("salen y termina", j.acaba > 0.0 or j.titulo > 0.0)
func llega_a(p: Vector2) -> void: await ir(p, .4, false, 9.0)
## Llegan de la bajada, y con los dedos.
func llegan0() -> void:
	await desde(9); j.bajada.estado = ""; j.historia.cero.llega(); await pasa(.6); ve("llega", j.mundo.ahora == "piso0" and j.historia.paso == "cero"); await calla(); await hasta(func() -> bool: return j.historia.cero.masa.estado == "pelea"); ve("pelea", true); j.josefa._hiere(9); await pasa(4.6); ve("vuelve a empezar en la planta baja", j.mundo.ahora == "piso0" and j.historia.cero.masa.estado in ["espera", "toma"]); await calla(); await hasta(func() -> bool: return j.historia.cero.masa.estado == "pelea"); ve("y de nuevo", j.espe.modo == "aire")
## Con los dedos: tirarle al tentáculo, zafarse del pie y cambiar de arma tocándola.
func dedos0() -> void:
	await desde(10); await calla_d(); await hasta(func() -> bool: return j.historia.cero.masa.estado == "pelea"); await calla_d(); var M: IsoEMasa = j.historia.cero.masa; var C: IsoEControles = j.controles; var J: IsoEJosefa = j.josefa; await pasa(.4)
	var n := 0
	while not M.libre and n < 30:
		n += 1; J.vida = 6; if J.estado == "agarrada": await pasa(.1); await aprieta("golpe"); continue
		dedo(5, C.lugar_tiro(), true); await pasa(.5); if n == 1: await foto("q-1")
		dedo(5, C.lugar_tiro(), false); await pasa(.4)
	ve("con los dedos la suelta (%d tiros)" % n, M.libre); await foto("q-2"); await pasa(1.5); await calla_d(); M.brazos[1]._a("barre"); M.brazos[1].p = Vector3(J.pos.x, .1, J.pos.y - .5); await hasta(func() -> bool: return J.estado == "agarrada", 3.0); await foto("q-3"); for i in 20: if J.estado == "agarrada": await aprieta("golpe")
	ve("se saca el tentáculo del pie", J.estado != "agarrada"); J.revolver = true; J.tambor = 6; J.balas38 = 12; await pasa(.8); await toca(j.hud.caja_revolver().get_center()); ve("toca el .38", J.con_revolver); await foto("q-4"); await toca(j.hud.caja_arma().get_center()); ve("toca la pistola", not J.con_revolver)
## Sin una bala: a barretazos también se puede.
func barra() -> void:
	await desde(10); await calla(); await foto("b-1"); await hasta(func() -> bool: return j.historia.cero.masa.estado == "pelea"); await calla(); var M: IsoEMasa = j.historia.cero.masa; var J: IsoEJosefa = j.josefa; J.cargada = 0; J.balas = 0; J.barreta = true; var n := 0
	while M.estado == "pelea" and n < 70:
		n += 1; J.vida = 6; j.espe.vida = 3; if J.estado == "agarrada": await zafa(); continue
		await ir(Vector2(9.9, 2.75), .3, false, 1.5); hacia(Vector2(0, -1)); await pasa(.08); suelta(); j.boton("golpe"); await pasa(.8)
	ve("a barretazos (%d golpes)" % n, M.libre and M.vida <= 0.0)
## Cómo entra la luna por las ventanas: el living, la pieza, la planta baja y la escalera.
func luna() -> void:
	await desde(1); await calla(); var J: IsoEJosefa = j.josefa; j.mundo.abre("pieza", true, true); J.pos = Vector2(3.9, 7.3); J.mira = Vector2(-1, -.15); await pasa(1.2); await calla(); await foto("l-living"); J.pos = Vector2(5.6, 9.2); J.mira = Vector2(1, .3); await pasa(1.0); await foto("l-living2")
	J.pos = Vector2(3.4, 3.2); J.mira = Vector2(1, .4); await pasa(1.2); await foto("l-pieza")
func luna2() -> void: await desde(11); j.mundo.pone("piso0"); j.historia.cero.acomoda(); var J: IsoEJosefa = j.josefa; J.pos = Vector2(4.6, 6.0); J.mira = Vector2(1, .5); await pasa(1.4); await calla(); await foto("l-pb"); await desde(8); await foto("l-5a")
func luna3() -> void: await desde(5); j.escalera.cruza(7, 6, func() -> void: pass); await pasa(1.6); await foto("l-escalera"); await desde(9); await pasa(2.0); await foto("l-bajada"); await pasa(3.0); await foto("l-bajada2")

# ---------- el sigilo ----------
func estados(l: Array) -> String: return " ".join(l.map(func(z): return "%s:%s(%.2f)" % [z.tipo, z.estado, z.alerta]))
## Agachada, le busca la espalda a uno y lo ahorca. Espera quieta si se está dando cuenta. Dice si llegó a hacerlo.
func acecha(z: IsoEPoseido, limite := 30.0) -> bool:
	var J: IsoEJosefa = j.josefa
	for i in int(limite * 60.0):
		if not z.vivo(): suelta(); return true
		if J.vida <= 0 or z.sabe and not z.dormida(): suelta(); print("    lo vio: ", estados([z]), " a ", z.pos.distance_to(J.pos)); return false
		if j.hud.hablando(): if i % 40 == 0: toque(KEY_E)
		if not J.agachado and i % 20 == 0: toque(KEY_C)
		if j.accion_texto() == "MATAR" and j.josefa.de_espaldas() == z: suelta(); visto["matar"] = true; await foto("g-matar-" + z.tipo); await toque(KEY_E); await pasa(0.9); await foto("g-ahorca-" + z.tipo); await pasa(1.6); return not z.vivo()
		var atras: Vector2 = j.mundo.saca(z.pos - z.mira * 0.75, 0.25); var lado := (J.pos - z.pos).normalized(); var meta := atras
		if lado.dot(z.mira) > -0.1 and z.pos.distance_to(J.pos) < 2.6 and not z.dormida(): suelta()
		elif z.alerta > 0.55 and z.pos.distance_to(J.pos) > 1.5: suelta()
		else: hacia(j.mundo.camino(J.pos, meta, self) - J.pos)
		await process_frame
	suelta(); print("    no llegó: ", estados([z]), " a ", z.pos.distance_to(J.pos)); return false
func sigilo6() -> void:
	await desde(5); await calla(); var J: IsoEJosefa = j.josefa; await pasa(1.0); ve("dice cómo se hace", j._hechos.has("sigilo")); await foto("g-6"); var l: float = j.luz_de_tomero; await toque(KEY_C); await pasa(0.6); ve("se agacha y tapa la linterna (luz %.2f y %.2f)" % [l, j.luz_de_tomero], J.agachado and j.luz_de_tomero < l * 0.7); await foto("g-agachada")
	ve("nadie la vio todavía: " + estados([de(0), de(1)]), not de(0).sabe and not de(1).sabe); var v: int = J.vida
	ve("ahorca a la mujer", await acecha(de(1))); print("    el otro: ", estados([de(0)])); ve("y al hombre", await acecha(de(0))); ve("sin un rasguño (%d)" % J.vida, J.vida == v); await foto("g-6fin")
	ve("sin zombies despiertos sigue el ojo por Nélida", j.hay_sigilo()); j.mundo.abre("6a", true, true); J.pos = Vector2(18.4, 5.6); J.agachado = true; await pasa(0.3); await calla(); await ir(Vector2(19.6, 4.9), 0.3, false, 4.0); await pasa(0.3); ve("Nélida se da vuelta igual", de(2).despierto())
func sigilo5() -> void:
	await desde(7); await pasa(5.0); await calla(); var J: IsoEJosefa = j.josefa; var v: int = J.vida
	ve("nadie la vio: " + estados([ci(0), ci(1)]), not ci(0).sabe and not ci(1).sabe); ve("ahorca al hombre", await acecha(ci(1))); ve("y al gordo", await acecha(ci(0))); ve("sin un rasguño (%d)" % J.vida, J.vida == v)
	j.mundo.abre("5b", true, true); J.pos = Vector2(8.2, 8.3); if not J.agachado: await toque(KEY_C)
	await ir(Vector2(5.0, 8.3), 0.3, false, 8.0); await ir(Vector2(3.6, 8.5), 0.25, false, 6.0); await foto("g-pareja"); ve("agachada no los despierta", ci(2).dormida() and ci(3).dormida()); ve("ahorca a la que come", await acecha(ci(2), 12.0)); await pasa(1.0); ve("y el marido se levanta: " + estados([ci(3)]), not ci(3).dormida())
## Con Espe: se agacha con ella y no la delata.
func sigilo_espe() -> void:
	await desde(8); await calla(); j.historia.tiene["huyo5"] = true; await ir(Vector2(13.2, 6.0)); j.historia.cinco.puebla([]); j.quienes(); await pasa(0.3); var J: IsoEJosefa = j.josefa; var z := ci(1); z.pos = J.pos + Vector2(5.0, 0.0); z.ocupa("mira", z.pos + Vector2(2, 0)); z.mira = Vector2(1, 0); await toque(KEY_C); await pasa(1.2); await foto("g-espe"); ve("Espe se agacha: " + j.espe.ahora + " " + j.espe.modo, j.espe.ahora.begins_with("agacha")); ve("no los vio: " + estados([z]), not z.sabe)
## Si no hace nada, la lastiman. Y a los tiros se dan cuenta.
func quieta() -> void:
	await desde(5); await calla(); var J: IsoEJosefa = j.josefa; var v: int = J.vida; J.pos = Vector2(10.6, 4.6); J.mira = Vector2(0, 1); for i in 40: await pasa(0.5); if J.vida < v: break
	ve("parada con la linterna, la lastiman (%d) %s" % [J.vida, estados([de(0), de(1)])], J.vida < v)
	await desde(5); await calla(); j.ruido(J.pos, 30.0); await pasa(1.0); ve("el tiro los alerta: " + estados([de(0), de(1)]), de(0).estado in ["busca", "duda", "alerta", "ataca"] or de(1).estado in ["busca", "duda", "alerta", "ataca"])
## Con los dedos: AGACHAR y ATACAR.
func dedos_sigilo() -> void:
	await desde(5); await toca(Vector2(800, 80)); await calla_d(); var J: IsoEJosefa = j.josefa; ve("AGACHAR", await aprieta("agacha")); await pasa(0.4); ve("agachada", J.agachado); var c: Vector2 = j.controles.lugar_palanca(); dedo(1, c, true); corre_dedo(1, c + Vector2(0, j.controles.radio() * 1.2)); await pasa(0.3); ve("con la palanca a fondo sigue agachada", j.controles.corre and J.agachado and J.v.length() < 1.0); dedo(1, c, false); J.vida = 3; await foto("gd-agachada"); var z := de(1); J.pos = j.mundo.saca(z.pos - z.mira * 0.8, 0.2); J.mira = z.mira; await pasa(0.2); await foto("gd-atacar"); var b: int = J.cargada; ve("el grande dice ATACAR", j.controles.botones()[0][3] == "ATACAR"); await aprieta(j.controles.botones()[0][0]); await pasa(0.3); ve("ahorca y no tira", J.ahorcando() and J.cargada == b); await pasa(2.0); ve("cae", not z.vivo())
## Agacharse como Tomero (pedido de Cris, 2/1/2027): correr no la levanta, y después de apuntar, recargar, golpear o un manotazo sigue agachada.
func agacharse() -> void:
	await desde(5); await calla(); var J: IsoEJosefa = j.josefa; J.pistola = true; J.balas = maxi(J.balas, 8); j.enemigos = []; j.historia.seis.gente = []; j.poseidos.clear(); J.pos = Vector2(11.3, 5.2); await pasa(0.3)
	await toque(KEY_C); await pasa(0.3); ve("se agacha", J.agachado); tecla(KEY_SHIFT, true); var mayor := 0.0
	for d in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]: hacia(d); for i in 20: await process_frame; mayor = maxf(mayor, J.v.length())
	ve("apretar correr no la levanta (%.2f m/s, %s)" % [mayor, J.ahora], J.agachado and mayor > 0.5 and mayor < 1.0 and J.ahora.begins_with("agachado")); await foto("ag-corre"); suelta(); await pasa(0.2)
	apunta(J.position + Vector3(3, 0, 0)); await pasa(0.5); ve("apunta parada: " + J.ahora, J.apunta and not J.ahora.begins_with("agachado")); ve("para apuntar destapa la linterna", J._destapada > 0.9); await foto("ag-apunta"); await baja(); await pasa(0.3); ve("y vuelve a agacharse", J.agachado and J.ahora.begins_with("agachado"))
	J.cargada = 1; await toque(KEY_R); ve("recarga", J.estado == "recarga"); hacia(Vector2(1, 0)); await pasa(0.5); ve("recarga a paso de agachada (%.2f m/s)" % J.v.length(), J.v.length() < 1.0); await foto("ag-recarga"); suelta(); await pasa(3.0); ve("sigue agachada", J.agachado and J.estado == "libre")
	await toque(KEY_SPACE); await pasa(0.9); ve("empuja y vuelve", J.agachado and J.ahora.begins_with("agachado")); J._pone("dolor", "golpeada"); await pasa(0.7); ve("le pegan y vuelve", J.agachado and J.ahora.begins_with("agachado"))
	await toque(KEY_C); await pasa(0.3); ve("la levanta el botón", not J.agachado); tecla(KEY_SHIFT, true); mayor = 0.0
	for d in [Vector2(1, 0), Vector2(-1, 0)]: hacia(d); for i in 30: await process_frame; mayor = maxf(mayor, J.v.length())
	ve("y ahí sí corre (%.1f m/s)" % mayor, mayor > 2.0); suelta()
