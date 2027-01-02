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
	RenderingServer.render_loop_enabled = false; seed(int(OS.get_environment("SEMILLA")) if OS.get_environment("SEMILLA") else 7); j = load("res://iso_cap5/juego.tscn").instantiate(); root.add_child(j); if j.get_script() == null or not "titulo" in j: print("FALLA: no compila"); quit(1); return
	await pasa(1.5); mueve_raton(j.opciones()[0].get_center()); clic(MOUSE_BUTTON_LEFT, true); await pasa(0.05); clic(MOUSE_BUTTON_LEFT, false); await pasa(2.0); ve("empieza", j.titulo <= 0.0)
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
	if DisplayServer.get_name() == "headless": return # sin pantalla no hay foto, y esperarla cuelga la prueba
	if seguido: return
	RenderingServer.render_loop_enabled = true
	for i in 3: await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s/%s.png" % [dir, n]); RenderingServer.render_loop_enabled = false
func suelta() -> void: for k in [KEY_W, KEY_A, KEY_S, KEY_D, KEY_SHIFT, KEY_CTRL]: tecla(k, false)
## El camino para el robot: una grilla de 0,4 m sobre los mismos choques del juego.
## Va hasta un punto apretando W, A, S y D. ritmo: KEY_CTRL paso, KEY_SHIFT rápido, 0 normal.
func ir(p: Vector2, ritmo := 0, cerca := 1.0, limite := 40.0) -> bool:
	for i in int(limite * 60.0):
		var d: Vector2 = p - j.tomero.pos; if d.length() < cerca: suelta(); return true
		d = j.mundo.camino(j.tomero.pos, p, self) - j.tomero.pos
		var s := Vector2(Vector3(d.x, 0, d.y).dot(j.cam.basis.x), -Vector3(d.x, 0, d.y).dot(j.cam.basis.y) * 1.0).normalized(); tecla(KEY_D, s.x > 0.38); tecla(KEY_A, s.x < -0.38); tecla(KEY_S, s.y > 0.38); tecla(KEY_W, s.y < -0.38); tecla(KEY_SHIFT, ritmo == KEY_SHIFT); tecla(KEY_CTRL, ritmo == KEY_CTRL)
		if j.hud.hablando() and i % 60 == 0: toque(KEY_E)
		await process_frame
	suelta(); print("    no llegó a ", p, ", quedó en ", j.tomero.pos); return false
func _process(_d: float) -> bool:
	reloj += _d
	if j and j.tomero and j.tomero.vida != ult: ult = j.tomero.vida; if "-v" in OS.get_cmdline_user_args(): print("    vida ", ult, " en ", j.tomero.pos, " ", j.tomero.estado)
	return false
func nada() -> void: for i in 10: if j.hud.hablando(): await toque(KEY_E); await pasa(0.3)
func apunta_y_tira(z) -> void:
	mueve_raton(j.en_pantalla(z.position + Vector3(0, 1.1, 0))); if not abajo.get("der", false): abajo["der"] = true; clic(MOUSE_BUTTON_RIGHT, true)
	await pasa(1.0 if torpe else 0.45)
	if is_instance_valid(z) and z.vivo(): mueve_raton(j.en_pantalla(z.position + Vector3(0, 1.1, 0)) + (Vector2(randf_range(-55, 55), randf_range(-55, 55)) if torpe else Vector2.ZERO)); await pasa(0.05); clic(MOUSE_BUTTON_LEFT, true); await pasa(0.03); clic(MOUSE_BUTTON_LEFT, false)
func baja() -> void: if abajo.get("der", false): clic(MOUSE_BUTTON_RIGHT, false); abajo["der"] = false; await pasa(0.1)
var tiros := 0
var torpe := false ## tarda más y le erra
## Pelea con lo que tenga despierto cerca, con el mouse, hasta que no quede nada o pase el tope.
func pelea_cerca(r := 9.0, tope := 40) -> void:
	for n in tope:
		if j.tomero.vida <= 0 or j._muerto > 0.0: return
		if j.hud.hablando(): await toque(KEY_E)
		if j.tomero.estado == "agarrado":
			for i in 14: if j.tomero.estado == "agarrado": await toque(KEY_SPACE)
			continue
		var z = null; var m := r
		for q in j.poseidos: if q.vivo() and not q.estado in ["quieto", "piso"] and j.mundo.corta(j.tomero.pos, q.pos) > 0.98: var l: float = q.pos.distance_to(j.tomero.pos); if l < m: m = l; z = q
		if z == null: await baja(); if not j.poseidos.any(func(q): return q.vivo() and q.estado != "quieto" and q.pos.distance_to(j.tomero.pos) < r): return
		if z == null: await pasa(0.4); continue
		if j.tomero.cargada + j.tomero.cartuchos + j.tomero.balas == 0:
			await baja(); if m > 1.5: await ir(z.pos, 0, 1.3, 1.0); continue
			clic(MOUSE_BUTTON_LEFT, true); await pasa(0.04); clic(MOUSE_BUTTON_LEFT, false); await pasa(0.6); continue
		tiros += 1; await apunta_y_tira(z); await pasa(0.35)
	await baja()
## Avanza por Alem hasta esa x, peleando lo que aparezca.
func hasta(x: float, fuera := 8.5) -> bool:
	for k in 60:
		if j._muerto > 0.0: print("    murió en ", j.tomero.pos); return false
		await pelea_cerca(); await nada_si(); if j.tomero.pos.x > x - 1.5 or j.historia.va >= 5: return true
		if j.hud.nombra.is_valid(): print("    el perro llegó antes y piden el nombre, en ", j.tomero.pos); return true
		var a: Vector2 = j.mundo.alem(minf(x + 3.0, maxf(j.tomero.pos.x + 7.0, -108.0)), fuera); await ir(j.mundo.saca(a, 0.35), KEY_SHIFT if j.tomero.pos.x < -110 else 0, 1.2, 6.0)
	print("    no pasó de ", j.tomero.pos); return false
func nada_si() -> void: if j.hud.hablando(): await toque(KEY_E)
func estado(q: String) -> void: print("    ", q, ": vida %d, cartuchos %d+%d, fal %d, tiros %d, poseidos vivos %d, va %d, %.1f, %.1f" % [j.tomero.vida, j.tomero.cargada, j.tomero.cartuchos, j.tomero.balas, tiros, j.poseidos.filter(func(z): return z.vivo()).size(), j.historia.va, j.tomero.pos.x, j.tomero.pos.y]); for a in j.historia.amigos: if "bajas" in a: print("        %s: tiros %d, bajas %d, balas %d" % [a.quien, a.tiros, a.bajas, a.balas()])

func recorrido() -> void:
	await elige(0)
	await foto("r-0choque"); await nada(); ve("cruza la plazoleta", await ir(Vector2(-171.5, 43.4), 0, 1.2, 20.0)); await foto("r-1pergola"); ve("cruza San Juan", await ir(Vector2(-108, 13), KEY_SHIFT, 1.5, 60.0)); await pelea_cerca(); estado("San Juan"); ve("guarda", j.historia.va == 1)
	ve("galería", await hasta(-60)); estado("galería"); await foto("r-2galeria"); ve("obra", await hasta(-24)); estado("obra"); ve("mercado", await hasta(16)); estado("mercado"); await foto("r-3mercado"); ve("plaza", await hasta(62)); estado("plaza"); await foto("r-4plaza")
	ve("esquina", await hasta(140.5)); estado("esquina"); await hospital_()
## El perro pasó al Cap. 7: estos casos prueban acá lo que hace, con con_perro.
func con_perro_() -> void: j.con_perro = true; j.perro.activo = true; j.perro.visible = true
func perro_() -> void:
	ve("llega al perro", await hasta(76, 9.0)); await pelea_cerca(12.0); await ir(j.mundo.lugar2("rincon") + Vector2(-1, 3), 0, 1.5, 10.0); await pelea_cerca(12.0); for i in 12: if not j.hud.nombra.is_valid(): await pasa(0.7); await nada_si()
	for i in 12: if not j.hud.nombra.is_valid(): await pasa(0.7)
	ve("pide el nombre", j.hud.nombra.is_valid()); await foto("r-5nombre"); for k in [KEY_L, KEY_O, KEY_L, KEY_A]: var e := InputEventKey.new(); e.physical_keycode = k; e.unicode = k; e.pressed = true; Input.parse_input_event(e); await pasa(0.05); e = e.duplicate(); e.pressed = false; Input.parse_input_event(e); await pasa(0.05)
	await toque(KEY_ENTER); await pasa(1.2); ve("se llama " + j._hechos.get("nombre", "Perro"), j._hechos.get("nombre", "Perro") == "Lola" and j.historia.va == 3); await foto("r-6perro"); estado("perro")
func hospital_() -> void:
	for i in 20: if not j.lejos: await pasa(0.3)
	await pasa(1.8); await foto("r-7hospital"); for i in 30: if j.historia.va != 4 or j._negro > 0.1: await pasa(0.3)
	ve("los otros se quedan", j.historia.va == 4); await pasa(0.8); await foto("r-8esquina"); await nada(); ve("camina a la reja", await hasta(j.mundo.lugar2("porton").x - 5.5, 8.5)); estado("reja"); if j.historia.va < 5: await ir(j.mundo.lugar2("porton") + Vector2(-0.5, 3.2), 0, 1.8, 8.0)
	if j.historia.va < 5: await pelea_cerca()
	await pasa(0.6); for i in 10: if j.historia.va < 5: await pasa(0.3)
	ve("portero", j.historia.va >= 5); await foto("r-9portero"); await nada(); await pasa(0.5); await nada(); await sube_(); await foto("r-12fin")
## Del portón a la puerta, por la rampa.
func sube_() -> void:
	for i in 30: if j.historia.va < 6: await pasa(0.4); await nada_si()
	ve("lo dejan pasar", j.historia.va == 6); var q: Vector2 = j.mundo.lugar2("puerta_hospital"); await ir(j.mundo.lugar2("porton") + Vector2(-1.2, -3), 0, 1.0, 12.0); await foto("r-10entra"); ve("a media rampa", await ir(q + Vector2(1, 28), KEY_SHIFT, 1.5, 20.0)); ve("sube: %.2f" % j.tomero.position.y, j.tomero.position.y > 0.8); await foto("r-10rampa"); await ir(q + Vector2(0, 7), KEY_SHIFT, 1.5, 20.0); await foto("r-10alero"); await ir(q + Vector2(0, 1), 0, 0.9, 6.0); await foto("r-10puerta")
	ve("entra", j.historia.va == 7); await pasa(5.5); await foto("r-11hospital"); await pasa(8.5); ve("termina", j.parte == "hospital" and j.historia.va == 20)
## Desde el menú, derecho a la entrada; y por el jardín y la escalera del costado.
func entrada() -> void: await elige(4); await foto("e-0"); await ir(j.mundo.lugar2("porton") + Vector2(-0.5, 3.0), 0, 1.5, 12.0); await sube_()
func jardin() -> void:
	await elige(4); await ir(j.mundo.lugar2("porton") + Vector2(-0.5, 3.0), 0, 1.5, 12.0); for i in 30: if j.historia.va < 6: await pasa(0.4); await nada_si()
	var q: Vector2 = j.mundo.lugar2("puerta_hospital"); ve("helipuerto", await ir(Vector2(262, -31), KEY_SHIFT, 1.5, 30.0)); await foto("j-heli"); ve("fuente", await ir(Vector2(328, -34), KEY_SHIFT, 1.5, 40.0)); await foto("j-fuente"); ve("pie de la escalera", await ir(q + Vector2(6.2, 16), KEY_SHIFT, 0.9, 30.0)); ve("sube la escalera", await ir(q + Vector2(6.0, 5.6), 0, 0.9, 15.0)); ve("altura %.2f" % j.tomero.position.y, j.tomero.position.y > 3.0); await foto("j-escalera"); await ir(q + Vector2(0, 1), 0, 0.9, 6.0); ve("entra", j.historia.va == 7)
func elige(k: int) -> void:
	if not seguido: j.empieza_en(k)
	await pasa(1.2)
func perro() -> void: con_perro_(); await elige(2); await foto("p-0"); await perro_()
func torpes() -> void: torpe = true; await recorrido()
func hospital() -> void: await elige(3); ve("llega a Salta", await hasta(140.5)); await hospital_()
## Entra al almacén, mira todo y prueba el FAL.
func suelas() -> void:
	await elige(1); j.poseidos.map(func(z): z.pos = Vector2(-200, 60) if z.pos.x > -106 and z.pos.x < -60 else z.pos); ve("entra", await ir(j.mundo.lugar2("suelas"), 0, 0.8, 25.0)); ve("al mostrador", await ir(j.mundo.lugar2("mostrador"), 0, 1.5, 8.0)); ve("adentro", j.mundo.adentro(j.tomero.pos.x, j.tomero.pos.y) == 1); await pasa(0.6); print("    ", j.accion_texto()); await foto("s-adentro"); var c: int = j.tomero.cartuchos; await toque(KEY_E); await pasa(0.5); ve("cartuchos", j.tomero.cartuchos > c); await nada(); await ir(j.mundo.lugar2("reloj"), 0, 1.5, 8.0); await foto("s-reloj")
	ve("cambia al fal", not j.tomero.con_fal); await toque(KEY_R); ve("tiene el fal", j.tomero.con_fal and j.tomero.fal.visible); await pasa(0.4); var b: int = j.tomero.balas; await toque(KEY_X); await pasa(0.6); ve("ráfaga de tres: %d" % (b - j.tomero.balas), b - j.tomero.balas == 3)
func final() -> void: await elige(2); ve("sin el perro", not j.perro.visible and not j.poseidos.any(func(z): return z.grupo == "perro")); ve("esquina", await hasta(140.5)); estado("esquina"); await foto("f-esquina"); await hospital_()
func finales() -> void: torpe = true; await final()

func dedo(i: int, p: Vector2, si: bool) -> void: var e := InputEventScreenTouch.new(); e.index = i; e.position = p; e.pressed = si; Input.parse_input_event(e)
func corre_dedo(i: int, p: Vector2) -> void: var e := InputEventScreenDrag.new(); e.index = i; e.position = p; Input.parse_input_event(e)
## Los controles del teléfono: la palanca, sostener TIRAR, arrepentirse, cambiar de arma y escribir el nombre.
func dedos() -> void:
	await elige(1); dedo(0, Vector2(700, 60), true); dedo(0, Vector2(700, 60), false); await pasa(0.3); j.poseidos.map(func(q): q.pos = Vector2(-200, 60)); for q in j.historia.amigos: q.sigue = false; q.planta(Vector2(-205, 60)); 
	var z = j.poseidos[4]; z.pos = j.tomero.pos + Vector2(4.5, -1); await pasa(0.2); var aca: Vector2 = j.controles.lugar_tiro(); var k: int = j.tomero.cargada; dedo(5, aca, true); await pasa(0.4); ve("sostener apunta", j.apuntando and j.tomero.apunta); ve("no gasta el tiro", j.tomero.cargada == k); ve("empieza en el más cercano", absf(angle_difference(j.tomero.mira.angle(), (z.pos - j.tomero.pos).angle())) < 0.4)
	var c: Vector2 = j.controles.lugar_palanca(); var p: Vector2 = j.tomero.pos; dedo(1, c, true); corre_dedo(1, c + Vector2(80, -60)); await pasa(0.4); ve("no camina", p.distance_to(j.tomero.pos) < 0.15); var m: Vector2 = j.tomero.mira; ve("la palanca lleva la mira", Vector3(m.x, 0, m.y).dot(j.cam.basis.x) > 0.3); await foto("d-apunta")
	corre_dedo(5, aca + Vector2(-10, -240)); await pasa(0.2); dedo(5, aca + Vector2(-10, -240), false); await pasa(0.2); ve("con el dedo afuera no tira", j.tomero.cargada == k and not j.apuntando); corre_dedo(1, c); dedo(1, c, false); await pasa(0.2)
	z.pos = j.tomero.pos + Vector2(4.5, -1); var vida: float = z.vida; dedo(5, aca, true); await pasa(0.6); dedo(5, aca, false); await pasa(0.3); ve("al soltar tira y le pega", z.vida < vida and j.tomero.cargada == k - 1)
	var a: Vector2 = j.hud.caja_arma().get_center(); dedo(2, a, true); dedo(2, a, false); await pasa(0.3); ve("tocar el arma la cambia", j.tomero.con_fal); var b: int = j.tomero.balas; dedo(5, aca, true); await pasa(0.05); dedo(5, aca, false); await pasa(0.7); ve("toque corto, ráfaga: %d" % (b - j.tomero.balas), b - j.tomero.balas == 3)
	p = j.tomero.pos; dedo(1, c, true); corre_dedo(1, c + Vector2(90, 50)); await pasa(0.8); ve("camina", p.distance_to(j.tomero.pos) > 0.8); dedo(1, c, false); await foto("d-camina")
	j.hud.nombrar(func(n): j._hechos.nombre = n); await pasa(0.2); await foto("d-nombre"); for s in ["T", "O", "B", "Y", "LISTO"]: for t in j.hud._teclas(): if t[1] == s: dedo(3, t[0].get_center(), true); dedo(3, t[0].get_center(), false); await pasa(0.1); break
	ve("el nombre con los dedos: " + j._hechos.get("nombre", "Perro"), j._hechos.get("nombre", "Perro") == "Toby")
## Muere y vuelve donde guardó.
func muere() -> void:
	await elige(1); j.tomero.vida = 1; var z = j.poseidos[0]; j.tomero._hiere(1); ve("muere", j.tomero.estado == "muerto"); await pasa(5.0); ve("vuelve a la galería", j.tomero.vida == 6 and j.historia.va == 1 and absf(j.tomero.pos.x + 109) < 2.0 and j._muerto == 0.0)
	await elige(3); await hasta(140.5); await pasa(12.0); ve("en la esquina", j.historia.va == 4); await nada(); j.tomero._hiere(99); await pasa(5.0); ve("vuelve con vida", j.tomero.vida == 6); await foto("m-vuelve")
## Para el video: --write-movie x.avi --fixed-fps 30, con el dibujo siempre prendido.
func video() -> void:
	RenderingServer.render_loop_enabled = true; j.hud._ayuda_t = 0.0; await pasa(2.2); await nada(); j.hud._ayuda_t = 0.0; await ir(Vector2(-171.5, 43.4), 0, 1.0, 6.0); await ir(Vector2(-161, 44), KEY_SHIFT, 1.5, 5.0)
	j.empieza_en(1); j.tomero.pos = j.mundo.alem(-77, 9.0); j.historia.acomoda(1); await pasa(0.8); await ir(j.mundo.alem(-69, 8.0), 0, 1.0, 6.0); await toque(KEY_R); await pelea_cerca(10.0, 12)
	con_perro_(); j.empieza_en(2); await pasa(0.8); await ir(j.mundo.alem(73, 8.0), 0, 1.0, 5.0); await pelea_cerca(11.0, 10); for i in 14: if not j.hud.nombra.is_valid(): await pasa(0.5)
	await pasa(0.5); for l in "TOBY": for t in j.hud._teclas(): if t[1] == l: j.hud.toca_nombre(t[0].get_center()); await pasa(0.25)
	await toque(KEY_ENTER); await pasa(2.5); j.empieza_en(3); await pasa(0.8); await ir(j.mundo.alem(144, 6.0), KEY_SHIFT, 1.0, 5.0); await pasa(8.0); await nada(); await pasa(1.0)
	j.poseidos.map(func(z): z.pos = Vector2(-200, 60)); j.tomero.pos = j.mundo.alem(287, 6.0); j.perro.pos = j.tomero.pos + Vector2(-2, 0); await pasa(0.5); await ir(j.mundo.lugar2("porton") + Vector2(-0.5, 3.5), 0, 1.5, 6.0); await pasa(14.0)
## La lupa: con el dedo, con V y con la rueda; y la vista de lejos del hospital no se rompe.
func lupa() -> void:
	j.acerca(0); await elige(1); dedo(0, Vector2(700, 60), true); dedo(0, Vector2(700, 60), false); await pasa(0.5); var e0: float = j.escala; var v0: Vector2i = j.vp.size; var q: Vector2 = Vector2.ZERO; for b in j.controles.botones(): if b[0] == "lupa": q = b[1]
	dedo(4, q, true); dedo(4, q, false); await pasa(1.0); ve("cerca: de %d a %d" % [e0, j.escala], j.escala > e0 and j.escala == roundf(j.escala) and j.vp.size.y < v0.y); await foto("l-cerca"); var z = j.nuevo("poseido", j.tomero.pos + Vector2(11, 4), "x"); z.viene(); await pasa(0.3); await foto("l-viene"); z.pos = Vector2(-200, 60)
	j.controles._toque = 0; var w := InputEventMouseButton.new(); w.button_index = MOUSE_BUTTON_WHEEL_DOWN; w.pressed = true; w.position = Vector2(600, 300); Input.parse_input_event(w); await pasa(1.0); ve("la rueda la aleja", j.escala == j._base and j.vista == 0); await toque(KEY_V); await pasa(1.0); ve("V la acerca", j.vista == 1 and j.escala > j._base)
	await elige(3); await hasta(140.5); for i in 20: if not j.lejos: await pasa(0.3)
	await pasa(1.5); ve("de lejos, entero", j.escala == maxf(1.0, floorf(j._base / 2.0))); await foto("l-hospital"); for i in 30: if j.historia.va != 4 or j._negro > 0.1: await pasa(0.3)
	await pasa(1.0); ve("y vuelve cerca", j.escala > j._base); await foto("l-esquina"); j.acerca(0)
	await elige(1); j.poseidos.map(func(p): p.pos = Vector2(-200, 60)); dedo(0, Vector2(700, 60), true); dedo(0, Vector2(700, 60), false); j.acerca(1); await pasa(1.2); var e1: float = j.escala; await toque(KEY_V); await pasa(1.0); ve("más cerca: %d y %d" % [e1, j.escala], j.vista == 2 and j.escala > e1 and j.escala == roundf(j.escala)); await foto("l-mas")
	z = j.nuevo("poseido", j.tomero.pos + Vector2(5, 1), "x"); tecla(KEY_X, true); await pasa(1.2); var pan := Rect2(Vector2.ZERO, j.hud.size); ve("para apuntar se abre un paso y se ven los dos", j.escala == e1 and pan.has_point(j.en_pantalla(z.position)) and pan.has_point(j.en_pantalla(j.tomero.position + Vector3(0, 1, 0)))); await foto("l-mas-apunta")
	tecla(KEY_X, false); await pasa(0.1); z.pega(99, Vector2.RIGHT); await pasa(2.4); ve("y vuelve", j.escala > e1); await toque(KEY_V); await pasa(1.4); ve("da la vuelta a la de siempre", j.vista == 0 and j.escala == j._base)
func corre_a(p: Vector2, limite: float) -> void: for i in int(limite / 0.5): if j.historia.va < 5 and not j._muerto > 0.0: await ir(p, KEY_SHIFT, 0.8, 0.5); j.tomero.vida = 6; if j.tomero.estado == "agarrado": for k in 12: await toque(KEY_SPACE)
func llega_() -> void: await sube_()
## Llega a la esquina y a la reja de las formas feas: agarrado, corrido por zombies, metiéndose de una, o sin el perro.
func esquina_() -> void: await elige(3); await hasta(140.5); for i in 60: if j.historia.va != 4 or j._negro > 0.1: await pasa(0.3)
func agarrado() -> void:
	await elige(3); j.tomero.pos = Vector2(136.5, -12); await pasa(0.3); var z = j.nuevo("poseido", j.tomero.pos + Vector2(0.6, 0), "x"); z.viene(); z.blanco = j.tomero; j.tomero._agarra = z; z.agarra(); j.tomero._pone("agarrado", "agarrado"); j.tomero.pos.x = 139.6; await pasa(0.5); ve("empieza la escena y lo sueltan: " + j.tomero.estado, j.historia._quieta and j.tomero.estado == "libre")
	for i in 60: if j.historia.va != 4 or j._negro > 0.1: await pasa(0.3)
	ve("sigue, va %d vida %d %s" % [j.historia.va, j.tomero.vida, j.tomero.estado], j.historia.va == 4 and j.tomero.vida > 0); await nada(); await corre_a(j.mundo.lugar2("porton") + Vector2(0, 2.5), 60.0); ve("portero", j.historia.va >= 5); await llega_(); ve("termina", j.parte == "hospital" and j.historia.va == 20)
func corrido() -> void: # con zombies pegados atrás
	await esquina_(); j.tomero.pos = j.mundo.alem(283, 8.0); for k in 5: j.nuevo("mujer", j.tomero.pos + Vector2(-3 - k, 0), "x").viene()
	await corre_a(j.mundo.lugar2("porton") + Vector2(0, 2.5), 30.0); ve("portero con zombies atrás", j.historia.va >= 5); await pasa(1.6); await foto("c-portero"); await llega_(); ve("termina, vida %d" % j.tomero.vida, j.parte == "hospital" and j.historia.va == 20)
func adentro() -> void: # pasó la reja sin hablar
	await esquina_(); j.tomero.pos = j.mundo.lugar2("porton") + Vector2(-0.5, -9.0); await pasa(3.0); ve("igual empieza", j.historia.va >= 5); await llega_(); ve("termina", j.parte == "hospital" and j.historia.va == 20)
func sinperro() -> void: # sigue de largo sin ayudar al perro
	con_perro_(); await elige(2); j.tomero.pos = j.mundo.alem(105.5, -3); await pasa(1.0); ve("lo corren a él", not j.poseidos.any(func(z): return z.estado == "acosa")); for z in j.poseidos.duplicate(): if z.grupo == "perro" or z.pos.x > 90: z.pega(99, Vector2.RIGHT)
	for i in 40: if not j.hud.nombra.is_valid(): await pasa(0.4); await nada_si()
	ve("el perro lo alcanza", j.hud.nombra.is_valid() and j.perro.pos.distance_to(j.tomero.pos) < 4.0); await toque(KEY_ENTER); await pasa(0.5); ve("va con él", j.historia.va == 3)
## Cuánto cuesta dibujar, de cerca y de lejos. Sin --fixed-fps.
func pesa() -> void:
	RenderingServer.render_loop_enabled = true
	for m in [false, true, "rampa"]:
		j.titulo = 0.0; var r: bool = m is String; j.tomero.pos = j.mundo.lugar2("puerta_hospital") + Vector2(0, 14) if r else j.mundo.alem(143, 7.0); j.historia.va = 4; j.historia._quieta = r; j.lejos = not r and m; j.historia.mira_a = Vector3(299, 11, -57) if j.lejos else null; j._mide_pantalla(); for i in 20: await process_frame
		var t := Time.get_ticks_msec(); for i in 45: await process_frame
		print("    rampa " if r else "    lejos " if m else "    cerca ", (Time.get_ticks_msec() - t) / 45.0, " ms por cuadro, ", j.vp.size)

## La música no puede arrancar de nuevo en cada cuadro: en el teléfono eso lo dejaba a 3 cuadros por segundo.
func musica() -> void:
	for k in 4:
		if k < 3: await elige(k)
		else: await esquina_()
		var a: int = j.son.arranques; var t := Time.get_ticks_usec(); j.set_process(false)
		for i in 60: j._process(1.0 / 60.0)
		t = Time.get_ticks_usec() - t; var cambios: int = j.son.arranques - a; j.set_process(true); ve("tramo %d: %.1f ms por cuadro, la música cambia %d veces, suena %s" % [k, t / 60000.0, cambios, j.son._suena.get_file()], cambios <= 1 and j.son._suena != "")

## Oye ("?"), va a mirar, no encuentra a nadie y se calma; después lo ve ("!") y lo sigue; y la horda, que ya sabe, no lleva signo.
func signos() -> void:
	j.acerca(0); await elige(4); for q in j.historia.amigos: q.sigue = false; q.planta(Vector2(-205, 60))
	j.perro.activo = false
	var z = j.nuevo("poseido", j.mundo.alem(272, 3.0), "x"); j.poseidos.map(func(q): if q != z: q.pos = Vector2(-200, 60)); j.tomero.pos = j.mundo.alem(265, 6.0); z.mira = Vector2(1, 0); j.perro.pos = j.tomero.pos + Vector2(-1, 0); await pasa(0.6); ve("de espaldas y en silencio, nada", z.signo() == "")
	var suena: Vector2 = j.mundo.alem(277, -1.0); for i in 14: if z.signo() == "": z.oye(suena, 9.0, 0.05); await pasa(0.05)
	ve("oye algo: " + z.signo(), z.signo() == "?" and z.estado == "quieto"); for i in 40: if z.estado == "quieto": z.oye(suena, 9.0, 0.05); await pasa(0.05)
	for i in 200: if z.estado == "atento": await process_frame
	ve("va a mirar", z.estado == "duda" and z.signo() == "?"); await pasa(1.2); await foto("s-oye"); for i in 700: if z.pos.distance_to(suena) > 1.0: await process_frame
	ve("llega adonde sonó", z.pos.distance_to(suena) <= 1.0 and not z.sabe); for i in 40 * 60: if z.estado != "quieto": await process_frame
	ve("no hay nadie y se calma (%s)" % z.estado, z.estado == "quieto" and z.signo() == "")
	z.pos = j.mundo.alem(268.5, 4.5); z.casa = z.pos; z.mira = (j.tomero.pos - z.pos).normalized(); var k := 0
	while not z.sabe and k < 200: k += 1; await process_frame
	ve("lo ve a los %.1f s: %s" % [k / 60.0, z.signo()], z.signo() == "!"); await pasa(0.25); await foto("s-ve"); await pasa(1.5); ve("el signo se va y lo sigue (%s)" % z.estado, z.signo() == "" and z.estado != "quieto")
	j.tomero.estado = "libre"; j.tomero._agarra = null; z.estado = "busca"; j.tomero.pos = j.mundo.alem(230, 6.0); j.perro.pos = j.tomero.pos; z._olvida = 0.05; await pasa(0.5); ve("lo pierde y duda (%s)" % z.estado, z.estado == "duda")
	j.acerca(1); j.tomero.pos = j.mundo.alem(265, 6.0); z.pos = j.mundo.alem(276, 5.0); z._duda(); z._busca = j.mundo.alem(281, 0.0); await pasa(1.0); await foto("s-borde"); j.acerca(0); z.pos = Vector2(-200, 60)
	var h = j.nuevo("mujer", j.tomero.pos + Vector2(8, 0), "x"); h.viene(); await pasa(0.2); ve("el que ya viene no lleva signo", h.signo() == "")

## Llega al perro rodeado: se ve la ronda, un tiro se lleva a la mitad, los otros quedan; y al terminar viene, lo acaricia y le pone el nombre.
func rescate() -> void:
	con_perro_(); await elige(2); j.poseidos.map(func(z): z.pos = Vector2(-200, 60) if z.grupo != "perro" else z.pos); var P: Vector2 = j.perro.pos; j.tomero.pos = P + Vector2(-13.0, 5.0); for q in j.historia.amigos: if q.sigue: q.sigue = false; q.pos = P + Vector2(-20, 6)
	await pasa(1.3); ve("la cámara lo muestra", j.historia._lo_ve > 0.0 and j.historia.quieta()); await foto("c-rodeado"); await pasa(0.7); await foto("c-rodeado2"); await pasa(2.0); ve("sigue jugando", not j.historia.quieta())
	var ronda: Array = j.poseidos.filter(func(z): return z.grupo == "perro"); ve("son seis, todos con el perro", ronda.size() == 6 and ronda.all(func(z): return z.estado == "acosa"))
	var lados := {}; for z in ronda: lados[int(fposmod((z.pos - P).angle(), TAU) / (TAU / 4))] = true
	ve("por los cuatro lados", lados.size() == 4 and ronda.all(func(z): return z.pos.distance_to(P) < 3.2)); for i in 3: await pasa(0.8); await foto("c-ronda%d" % i)
	j.ruido(j.tomero.pos, Iso5Ajustes.RUIDO_TIRO, 1.2); await pasa(0.3); var con: int = ronda.filter(func(z): return z.estado == "acosa").size(); ve("con el primer tiro quedan %d con el perro" % con, con == 3 and j.perro.modo == "rincon")
	for z in ronda: if z.estado != "acosa": z.pega(99, Vector2.RIGHT)
	await pasa(0.5); for i in 3: j.ruido(j.tomero.pos, Iso5Ajustes.RUIDO_TIRO, 1.2)
	await pasa(0.5); ve("ya suelto, pelea (%s)" % j.perro.modo, j.perro.modo == "defiende"); await pasa(1.0); await foto("c-defiende"); for z in ronda: if z.vivo(): z.pega(99, Vector2.RIGHT)
	await ir(j.perro.pos, 0, 11.5, 8.0); await pasa(0.1); ve("viene", j.perro.modo == "viene"); for i in 20: if j.perro.modo != "mimo": await pasa(0.4); await nada_si()
	ve("lo acaricia", j.perro.modo == "mimo"); for i in 20: if j.tomero.estado != "hace": await pasa(0.2)
	await pasa(1.2); await foto("c-mimo"); ve("sin botón todavía", j.perro.orden() == ""); await pasa(2.5); ve("pide el nombre", j.hud.nombra.is_valid()); await toque(KEY_ENTER); await pasa(0.6); ve("va con él", j.historia.va == 3); await foto("c-va")
## Lo que se le puede pedir: mimo, busca, vení y atacá, con la tecla y con el botón del teléfono.
func ordenes() -> void:
	con_perro_(); await elige(3); for q in j.historia.amigos: q.sigue = false; q.pos = Vector2(-179, 40)
	var H = j._hechos; var T = j.tomero; var B = j.perro; j.poseidos.map(func(z): z.pos = Vector2(-200, 60)); T.pos = j.mundo.alem(118, 9); B.pos = T.pos + Vector2(1.6, 0); B.modo = "sigue"; H["vioc5Chapita"] = true; await pasa(1.0); B.modo = "sigue"; B.pos = T.pos + Vector2(1.6, 0); await pasa(0.3)
	ve("quieto y cerca: " + B.orden(), B.orden() == "MIMO"); await foto("o-mimo"); await toque(KEY_F); for i in 20: if T.estado != "hace": await pasa(0.2)
	await pasa(1.2); ve("lo acaricia", T.estado == "hace" and B.modo == "mimo"); await foto("o-acaricia"); await pasa(2.0); ve("confía más: %.2f" % B.confianza(), B.confianza() > 0.1 and T.estado == "libre")
	ve("después: " + B.orden(), B.orden() == "BUSCÁ"); await toque(KEY_F); await pasa(0.7); ve("busca lo escondido", B.modo == "escarba" and B.orden() == "VENÍ"); await pasa(3.5); await foto("o-escarba"); ve("lo desenterró", H.has("cavoc5Chapita")); await ir(j.mundo.alem(122.5, 9.8), 0, 1.3, 8.0); ve("se puede revisar", j.accion_texto() == "REVISAR"); await toque(KEY_E); await pasa(0.4); ve("la chapita dice el nombre", H.has("c5Chapita") and j.hud._dice.any(func(d): return j._hechos.get("nombre", "Perro") in d.text)); await nada(); ve("vuelve con él", B.modo == "sigue")
	H.c5Escarba = true; T.pos = j.mundo.alem(131, 8); B.pos = T.pos + Vector2(1.5, 0); await pasa(0.4); await toque(KEY_F); await pasa(0.9); ve("si no hay nada, rastrea (%s)" % B.modo, B.modo == "huele"); await foto("o-huele"); await pasa(3.6); ve("y vuelve", B.modo == "sigue")
	var z = j.nuevo("poseido", T.pos + Vector2(6.5, 0.5), "x"); z.mira = Vector2.RIGHT; await pasa(0.2); ve("con un zombie: " + B.orden(), B.orden() == "ATACÁ"); await toque(KEY_F); var ok := false; for i in 40: if z.estado == "mordido": ok = true
	for i in 200: if z.estado != "mordido": await process_frame
	ve("lo agarra", z.estado == "mordido" and B._tiene); await pasa(0.5); await foto("o-ataca"); await pasa(2.6); ve("lo suelta lastimado: %.1f" % z.vida, z.vida < 7.0 and not B._tiene); z.pega(99, Vector2.RIGHT)
	z = j.nuevo("poseido", T.pos + Vector2(0.6, 0), "x"); z.viene(); z.blanco = T; T._agarra = z; z.agarra(); T._pone("agarrado", "agarrado"); await pasa(0.1); ve("agarrado: " + B.orden(), B.orden() == "ATACÁ"); T.zafa = 0.3; await toque(KEY_F); for i in 300: if T.estado == "agarrado" and not B._tiene: await process_frame
	ve("lo muerde al que lo tiene", B._tiene); var antes: float = T.zafa; await pasa(0.4); ve("y ayuda a zafar", T.zafa > antes or T.estado != "agarrado"); z.pega(99, Vector2.RIGHT); await pasa(1.5)
	dedo(1, Vector2(200, 500), true); dedo(1, Vector2(200, 500), false); await pasa(0.4); B.modo = "sigue"; B._pide = ""; await pasa(1.0); var b: Array = j.controles.botones().filter(func(q): return q[0] == "perro"); ve("en el teléfono hay un botón solo: " + (b[0][3] if b else "no"), b.size() == 1); await foto("o-celu")
	var todos: Array = j.controles.botones(); var pisa := false; for q in todos: for w in todos: if q[0] != w[0] and q[1].distance_to(w[1]) < q[2] + w[2]: pisa = true; print("    se tocan ", q[0], " ", w[0])
	ve("no pisa a los otros", not pisa); if b: dedo(2, b[0][1], true); dedo(2, b[0][1], false); await pasa(0.7); ve("el dedo le ordena (%s)" % B.modo, B.modo != "sigue" or B._pide != "")
	await elige(2); ve("sin perro no hay botón", j.controles.botones().all(func(q): return q[0] != "perro"))

## Fotos del jefe, golpe por golpe.
func jefe_fotos() -> void:
	j.empieza_en(12); await pasa(5.0); j._hechos.c5Pelea2 = true; var J = j.historia.jefe; j.tomero.pos = Vector2(34.4, 25.2); j.historia._escena = true; J.empieza(); await pasa(2.0); J.estado = "quieto"; J.activo = false; j.hud.jefe = 1.0; j.hud._cartel_t = 0.0; J.mira = (j.tomero.pos - J.pos).normalized()
	for q in [["quieto", 0.5], ["mazazo", 0.3], ["mazazo", 0.6], ["mazazo", 0.75], ["mazazo", 0.9], ["agarra", 0.3], ["agarra", 0.5], ["agarra", 0.8], ["camina", 0.4], ["camina", 1.2], ["grita", 0.7], ["tiene", 0.4], ["duele", 0.3], ["muere", 0.8], ["muere", 2.0]]:
		J.estado = "quieto"; J.anima(q[0], 1.0, 0.0, true); await pasa(q[1]); await foto("%s%d" % [q[0], q[1] * 100])
## Toca la acción de acá, si es la que espera.
func usa(que: String) -> void:
	await nada(); var a: String = j.accion_texto(); ve("dice " + que, a == que); if a == que: await toque(KEY_E); await pasa(0.4); await nada()
func espera(que: Callable, tope := 20.0) -> bool:
	for i in int(tope * 4):
		if que.call(): return true
		await pasa(0.25); if j.hud.hablando(): await toque(KEY_E)
	return false
## Pelea con el jefe: de lejos le tira; cuando junta las manos, se agacha.
func pelea_jefe(tope := 90.0) -> void:
	var J = j.historia.jefe
	for i in int(tope * 10):
		if not J.vivo() or j.tomero.vida <= 0: break
		if j.tomero.estado == "agarrado": await baja(); await toque(KEY_SPACE); continue
		if J.estado == "mazazo" and J.t < 0.95:
			await baja(); if not j.tomero.agachado: await toque(KEY_C)
			await pasa(0.1); continue
		if j.tomero.agachado: await toque(KEY_C)
		var z = J; for s in j.historia.del_cajon: if is_instance_valid(s) and s.vivo() and s.pos.distance_to(j.tomero.pos) < 3.5: z = s
		if z.pos.distance_to(j.tomero.pos) < 2.6 and not torpe: await baja(); suelta(); var d: Vector2 = (j.tomero.pos - z.pos).normalized().rotated(0.7); await ir(j.mundo.saca(j.tomero.pos + d * 1.8, 0.3), KEY_SHIFT, 0.5, 1.0)
		else: await apunta_y_tira(z)
	await baja(); suelta()
## El hospital por dentro, de la puerta a Clara.
func interior() -> void:
	if not seguido: j.empieza_en(10)
	await pasa(1.5); await foto("01-guardia"); await ir(Vector2(5.0, 6.2)); await usa("RELOJ"); await ir(Vector2(8.4, 9.4)); await pasa(1.0); await foto("02-medico"); await espera(func(): return j.historia.va == 21); ve("habló el médico", j.historia.va == 21)
	await ir(Vector2(4.95, 12.3)); await usa("SALIR"); ve("no se va sin los insumos", j.parte == "hospital" and j._hechos.has("c5Falta"))
	await ir(Vector2(23.6, 8.7)); await usa("ARMARIO"); await ir(Vector2(44.2, 8.0)); await foto("03-fondo"); ve("se fue la enfermera", not j.historia.figura.visible); await usa("SUBSUELO"); ve("todavía no", j._hechos.has("c5SubsueloNo") and j.tomero.pos.x > 40)
	await ir(Vector2(30.7, 8.2)); await usa("FARMACIA"); await ir(Vector2(30.7, 5.6)); await pasa(0.5); await foto("04-farmacia"); await nada(); await ir(Vector2(30.7, 5.2), 0, 0.3); await usa("RECETAS"); await ir(Vector2(32.95, 3.3)); await ir(Vector2(28.95, 3.6), 0, 0.35); await usa("SUERO"); await ir(Vector2(30.2, 2.6), 0, 0.35); await usa("VENDAS"); await espera(func(): return j._hechos.has("c5Abajo") and not j.hud.hablando()); ve("le dicen del subsuelo", j._hechos.has("c5Abajo"))
	await ir(Vector2(44.2, 8.0)); await usa("SUBSUELO"); await pasa(2.5); await foto("05-subsuelo"); ve("bajó", j.mundo.cuarto(j.tomero.pos) == "sub")
	await ir(Vector2(20, 22.6)); await foto("06-golpe"); await ir(Vector2(25.2, 22.7)); await usa("MORGUE"); await ir(Vector2(27.4, 21.7), 0, 0.5); await usa("PLANILLA"); await pasa(0.5); await nada(); ve("agarró el cargador", j._hechos.has("c5Cargador")); await foto("07-morgue")
	await ir(Vector2(29.8, 22.8), 0, 0.5, 4.0); await espera(func(): return j.historia.jefe.activo); ve("despertó", j.historia.jefe.activo); await pasa(2.2); await foto("08-jefe"); await toque(KEY_R); await pelea_jefe(40.0); await foto("09-pelea"); await pelea_jefe(); ve("cayó el Forense, con %d de vida y %d balas" % [j.tomero.vida, j.tomero.balas], not j.historia.jefe.vivo() and j.tomero.vida > 0); await pasa(1.0); await foto("10-cae"); await pasa(3.5); await nada()
	await arriba_con_todo()
func arriba_con_todo() -> void:
	await ir(Vector2(42.3, 22.9), 0, 0.5); await usa("FARMACIA"); await ir(Vector2(45.7, 21.2)); await foto("11-farmacia2"); await usa("ESTANTE"); await ir(Vector2(48.3, 21.3), 0, 0.5); await usa("HELADERA"); ve("tiene los cinco", j.historia._cuantos() == 5)
	await ir(Vector2(24.8, 22.7)); await ir(Vector2(1.9, 21.7), KEY_SHIFT); await usa("SUBIR"); await pasa(2.5); await clara()
func clara() -> void:
	if j.historia.va < 21: j.empieza_en(13); await pasa(1.0)
	await ir(Vector2(16.4, 9.2), 0, 1.0, 50.0); await foto("12-clara"); await espera(func(): return j.hud.foto_que.is_valid()); await pasa(1.6); await foto("13-foto"); await toque(KEY_E); await espera(func(): return j.historia.va == 23); ve("Clara va con él", j.historia.va == 23 and j.historia.clara.sigue)
	await ir(Vector2(4.95, 12.2)); await foto("14-salen"); ve("Clara lo sigue", j.historia.clara.pos.distance_to(j.tomero.pos) < 5.0); await usa("SALIR"); await pasa(4.0); await foto("15-fin")
## Para las pruebas de la pelea: la saltea.
func sin_cine() -> void:
	var C = j.historia.cine; if C.tapa(): C._vuelve(); await pasa(0.05)
## La cinemática de El Forense: entra al llegar a la morgue, el juego queda quieto, la música sigue sin corte hasta la pelea, no se repite y se puede saltear.
func cine() -> void:
	var suena := func(n: String): ve("suena " + n, j.son._suena == "res://musica/%s" % n and j.son._musica.playing)
	j.empieza_en(12); await pasa(1.0); var H = j.historia; var C = H.cine; ve("todavía no", C.fase == "no"); await ir(Vector2(29.8, 22.8), 0, 0.5, 4.0); await espera(func(): return C.fase == "anda", 3.0); ve("arranca al entrar", C.tapa()); var p: Vector2 = j.tomero.pos
	await pasa(5.0); ve("el juego queda quieto", p == j.tomero.pos and not H.jefe.activo); suena.call("cinematica-forense.ogg"); await foto("k-anda")
	await toque(KEY_E); await foto("k-saltea"); ve("un toque no la saltea", C.fase == "anda"); await pasa(4.0); j._pausa(true); var t0: float = C.t; await pasa(2.0); ve("con la pausa se frena", C.t == t0 and not C.visible); j._pausa(false)
	while C.t < 14.0: await process_frame
	ve("grita", C.grito); while C.fase == "anda": await process_frame
	suena.call("cajones.ogg"); await pasa(1.5); await foto("k-vuelve"); ve("se ve el juego", C.fase == "no" and not C.visible and H.quieta()); await espera(func(): return H.jefe.activo, 30.0); await pasa(0.1); suena.call("forense.ogg")
	j.tomero.vida = 1; j.tomero._intocable = 0.0; j.tomero._hiere(3); await pasa(6.0); await ir(Vector2(29.8, 22.8), 0, 0.5, 4.0); await pasa(1.5); ve("al reintentar no se repite", not C.tapa()); await espera(func(): return j.historia.jefe.activo, 10.0); ve("y pelea", j.historia.jefe.activo)
	j.empieza_en(12); await pasa(1.0); await ir(Vector2(29.8, 22.8), 0, 0.5, 4.0); C = j.historia.cine; await espera(func(): return C.fase == "anda", 3.0); await toque(KEY_E); await toque(KEY_E); ve("dos toques la saltean", not C.tapa()); suena.call("cajones.ogg"); await pasa(1.0); await foto("k-salteada")
## Los cajones de la morgue: primero los brazos, después salen, y cuando cae el jefe se apagan. Tomero no pelea: se lo deja sin que lo toquen.
func cajones() -> void:
	j.empieza_en(12); await pasa(1.0); var H = j.historia; ve("cerrados al entrar", j.mundo.cajones.size() == 6 and j.mundo.cajones.all(func(q): return not q.abierto)); await ir(Vector2(29.8, 22.8), 0, 0.5, 4.0); await sin_cine(); await espera(func(): return H._cuantos_cajones == 1, 12.0); ve("la pelea espera", not H.jefe.activo)
	await pasa(0.35); await foto("k-1puerta"); await pasa(1.0); await foto("k-2manos"); await pasa(1.0); await foto("k-3brazos"); await pasa(0.7); await foto("k-4brazos"); ve("tres, y solo los brazos", H.del_cajon.size() == 3 and H.del_cajon.all(func(z): return z.estado == "asoma")); await espera(func(): return H.jefe.activo)
	H.jefe.activo = false; H.jefe.estado = "quieto"; H.jefe.anima("quieto"); j.tomero._intocable = 999.0; j.tomero.pos = Vector2(33.4, 21.4); var z = H.del_cajon[0]; var n := 0.0
	while z.estado == "asoma" and n < 12.0: n += 0.1; await pasa(0.1)
	ve("los brazos solos un buen rato: %.1f s" % n, n > 2.5)
	for i in 9: await foto("k-5sale%d" % i); await pasa(0.3)
	await pasa(3.0); await foto("k-6parado"); ve("se levantó afuera y va a buscarlo: %s en %s" % [z.estado, z.pos], z.pos.y > 18.2 and z.trapo == null and z.vivo())
	await pasa(7.0); await foto("k-7tres"); ve("salieron los tres", H.del_cajon.all(func(q): return not q.de_la_pared() and q.pos.y > 18.1)); H._los_otros(); await pasa(6.5); await foto("k-8otros"); var q = H.del_cajon[4]; q.pega(50.0, Vector2(0, -1), true, true); await pasa(1.5); await foto("k-9cuelga"); ve("el que muere en la pared queda colgando", not q.vivo() and q.trapo != null)
	H.jefe.activo = true; H.jefe.vida = 0.0
	H.jefe._se_muere(); await pasa(3.0); await foto("k-10fin"); ve("sin el jefe se apagan todos", H.del_cajon.size() == 6 and H.del_cajon.all(func(k): return not k.vivo())); await pasa(1.5); ve("y abren las puertas", j._hechos.has("c5JefeCae") and j.mundo.puertas.morgue1.abierta)
## El mazazo contra la pared a 20 cuadros por segundo, como en un teléfono lento: no lo saca de la sala. Correr con --fixed-fps 20.
func pared_lenta() -> void:
	j.empieza_en(12); await pasa(0.5); var R: Rect2 = j.mundo.cuartos.morgue; var n := 0
	var d := Vector2(0.2, -1.0).normalized(); var veces := 0
	for k in 30: # desde cada lugar libre pegado a la pared
		var p := Vector2(30.0 + k * 0.3, 19.3); if j.mundo.lejos(p) < 0.25: continue
		while j.mundo.lejos(p + d * 0.1) >= 0.25: p += d * 0.1
		veces += 1; j.tomero.pos = p; j.tomero.revolea(0, d * Iso5Ajustes.FORENSE_REVOLEA); await pasa(0.3); var bien: bool = R.has_point(j.tomero.pos); n += int(bien); if not bien: print("    de ", p, " a ", j.tomero.pos)
	ve("queda adentro: %d de %d" % [n, veces], n == veces and veces > 5)
func jefe_solo() -> void: j.empieza_en(12); await pasa(1.0); await ir(Vector2(29.8, 22.8), 0, 0.5, 4.0); await sin_cine(); await espera(func(): return j.historia.jefe.activo); await pasa(2.0); await toque(KEY_R); await pelea_jefe(120.0); ve("cayó, con %d de vida y %d balas y %d cartuchos" % [j.tomero.vida, j.tomero.balas, j.tomero.cartuchos], not j.historia.jefe.vivo() and j.tomero.vida > 0)
func jefe_torpe() -> void:
	torpe = true; var g := 0
	for i in 4: seed(20 + i); j.empieza_en(12); await pasa(1.0); await ir(Vector2(29.8, 22.8), 0, 0.5, 4.0); await sin_cine(); await espera(func(): return j.historia.jefe.activo); await pasa(2.0); await toque(KEY_R); await pelea_jefe(150.0); g += int(j.tomero.vida > 0 and not j.historia.jefe.vivo()); print("    vida ", j.tomero.vida, " balas ", j.tomero.balas, " cartuchos ", j.tomero.cartuchos, " jefe ", j.historia.jefe.queda()); await baja(); await pasa(4.0)
	print("    ganó ", g, " de 4")

## El final: sale con Clara, se despide de los voluntarios y se van los autos. Termina el capítulo.
func despedida() -> void:
	await empieza_(5); await foto("d-0puerta"); ve("Clara va con él, y no hay zombies", j.historia.clara.sigue and j.poseidos.is_empty()); var g: Vector2 = j.mundo.lugar2("porton"); await ir(g + Vector2(-0.2, -4.0), 0, 1.4, 60.0); await espera(func(): return j.historia.clara.pos.distance_to(j.tomero.pos) < 4.0); await foto("d-1sale")
	await ir(g + Vector2(-1.4, 3.0), 0, 1.4, 20.0); await pasa(0.5); await foto("d-2perro"); await nada(); await pasa(1.0); var D: Iso5Despedida = j.historia.despedida; ve("los cuatro y los dos autos", j.historia.amigos.slice(0, 4).all(func(c): return c.visible) and D._autos.all(func(a): return a.n.visible))
	for i in 40: if D.paso == 0: await ir(D._uno("voluntaria").pos + Vector2(-0.6, -1.4), 0, 0.8, 0.5)
	ve("se despiden", D.paso == 1 and j.hud.hablando()); await pasa(1.2); await foto("d-3hablan"); await foto_linea("d-3b", 3); for i in 30: if D.paso == 1: await toque(KEY_E); await pasa(0.15)
	await pasa(1.3); await foto("d-4suben"); ve("suben todos", await espera(func(): return D.paso == 3, 9.0) and j.historia.amigos.slice(0, 4).all(func(c): return not c.visible)); await pasa(3.4); await foto("d-5sevan"); ve("arrancan", D._autos[0].v > 3.0 and D._autos[1].v > 1.0 and D._autos[0].x > D._autos[1].x + 5.0)
	for i in 40: if D.paso < 4 or not j.hud.hablando(): await pasa(0.1)
	ve("habla Clara", D.paso == 4 and j.hud.hablando()); await foto("d-6clara"); await nada(); var x: float = j.tomero.pos.x; await pasa(3.4); await foto("d-7caminan"); ve("caminan los dos para el Centro", j.tomero.pos.x < x - 3.0 and j.historia.clara.pos.x < x - 1.0)
	ve("termina, en la calle del hospital", await espera(func(): return j.acaba > 0.98, 8.0) and j.parte == "calle"); await foto("d-8fin"); ve("lleva a Clara, y el perro no está", j.lleva().clara and not j.lleva().perro)
func foto_linea(n: String, k: int) -> void:
	for i in k: await toque(KEY_E); await pasa(0.9); await toque(KEY_E); await pasa(0.4)
	await foto(n)
## Del encuentro con Clara, adentro, al final del capítulo, sin cortes.
func cierre() -> void: j.empieza_en(13); await pasa(1.0); seguido = true; await clara(); ve("sale a la calle", await espera(func(): return j.parte == "calle", 12.0)); await despedida()
## Se va para otro lado, vuelve y habla igual; y contra los autos se choca.
func despedida_lejos() -> void:
	await empieza_(5); var g: Vector2 = j.mundo.lugar2("porton"); await ir(g + Vector2(-0.2, -4.0), KEY_SHIFT, 1.4, 60.0); await ir(g + Vector2(-2.0, 3.0), KEY_SHIFT, 1.4, 20.0); await nada(); await ir(j.mundo.alem(268, 4.0), KEY_SHIFT, 1.5, 25.0); var D: Iso5Despedida = j.historia.despedida; ve("no termina ni se va del lugar", D.paso == 0 and j.parte == "calle"); ve("lo llaman", D._llamo > 0.0)
	var a := Vector2(D._autos[1].n.position.x, D._autos[1].n.position.z); ve("el auto es sólido", j.mundo.saca(a + Vector2(0.3, 0.2), 0.3).distance_to(a) > 0.9); await ir(D._uno("voluntaria").pos + Vector2(-1.4, -0.8), KEY_SHIFT, 1.0, 10.0); await espera(func(): return D.paso > 0, 15.0); ve("se despiden", D.paso > 0); await nada(); ve("termina", await espera(func(): return D.paso == 4, 25.0)); await nada(); ve("y sigue", await espera(func(): return j.acaba > 0.9, 15.0))
	ve("ya no estorban", j.mundo.saca(a, 0.3).distance_to(a) < 0.01); j.empieza_en(5); await pasa(1.0); ve("de nuevo, todos en su lugar", D.paso == 0 and D._autos.all(func(q): return q.n.visible and q.v == 0.0) and j.historia.guia == null); j.empieza_en(3); await pasa(0.5); ve("antes del hospital no hay autos", D._autos.all(func(q): return not q.n.visible))
## GUARDADA, ya no está en el capítulo. La vuelta: del hospital a Salta con Clara, y Garibaldi hasta el Gómez.
func empieza_(n: int) -> void:
	if not seguido: j.titulo = 0.0; j.empieza_en(n)
	await pasa(1.4)
func por_garibaldi(x: float) -> bool:
	for k in 90:
		if j._muerto > 0.0: print("    murió en ", j.tomero.pos); return false
		await pelea_cerca(8.0, 12); await nada_si(); if j.tomero.pos.x > x - 1.5 or j.historia.va != 20 or j.historia._quieta: return true
		if j.historia.clara.pos.distance_to(j.tomero.pos) > 8.0: await pasa(1.0); continue
		await ir(j.mundo.saca(j.mundo.alem(minf(x + 1.0, j.tomero.pos.x + 6.0), 7.6), 0.35), 0, 1.2, 6.0)
	print("    no pasó de ", j.tomero.pos); return false
func salida() -> void:
	await empieza_(7); await foto("s-0puerta"); ve("Clara va con él", j.historia.clara.sigue); await ir(j.mundo.lugar2("porton") + Vector2(-1.0, 3.0), 0, 1.4, 30.0); await pasa(1.5); await foto("s-1perro"); await nada()
	for k in 60:
		if j.parte == "garibaldi" or j._muerto > 0.0: break
		await pelea_cerca(9.0, 12); await nada_si(); if j.historia.clara.pos.distance_to(j.tomero.pos) > 8.0: await pasa(1.0); continue
		await ir(j.mundo.saca(j.mundo.alem(j.tomero.pos.x - 7.0, 4.0), 0.35), 0, 1.2, 6.0)
	await pasa(2.5); ve("habló Clara", j._hechos.has("c5ClaraAnda")); ve("llega a Garibaldi, vida %d, Clara %d" % [j.tomero.vida, j.historia.clara.vida], j.parte == "garibaldi" and j.historia.va == 20); await foto("s-2garibaldi")
func vuelta() -> void:
	await empieza_(20); await foto("v-0sanjuan"); ve("libros", await por_garibaldi(-40)); await foto("v-1libreria"); estado("libreria"); ve("Reta", await por_garibaldi(4)); await foto("v-2reta"); ve("pasó la vecina", j._hechos.has("c5Vecina")); ve("el vecino", await por_garibaldi(33)); await pelea_cerca(12.0); await ir(j.historia.vecino.pos + Vector2(-1.5, 0.5), 0, 1.5, 8.0); await pasa(1.0)
	ve("habla el vecino", j._hechos.has("c5Vecino")); await foto("v-3vecino"); await nada(); estado("vecino"); ve("llega", await por_garibaldi(82)); await pasa(1.0); await nada(); for i in 40: if not j.lejos: await pasa(0.2); await nada_si()
	ve("la torre", j.lejos); await pasa(1.2); await foto("v-4torre0"); await pasa(1.8); await foto("v-4torre1"); await pasa(2.2); await foto("v-4torre2"); await pasa(3.0); ve("la horda", j.historia.va == 21); await horda_()
func horda_() -> void:
	var t := 0.0; var mas := 0
	for k in 400:
		if j.historia.va != 21 or j._muerto > 0.0: break
		if k == 12: await foto("v-5horda")
		mas = maxi(mas, j.historia._quedan().size()); if mas > 9 and not j._hechos.has("f"): j._hechos.f = true; await foto("v-6horda")
		await pelea_cerca(9.0, 1); await pasa(0.1)
	await baja(); estado("campanas"); print("    duró %.0f s, llegaron %d, hasta %d juntos, Clara %d" % [j.historia._dura, j.historia._llegaron, mas, j.historia.clara.vida]); ve("suenan las campanas", j.historia.va == 22); await pasa(2.0); await foto("v-7campanas"); await pasa(7.0); await foto("v-8seva")
	for i in 60: if j.historia.va == 22: if j.tomero.estado == "agarrado": await toque(KEY_SPACE)
	else: await pasa(0.5)
	for i in 80: if j.historia.va == 22: await pasa(0.5)
	ve("se fueron, vida %d" % j.tomero.vida, j.historia.va == 23); await foto("v-9solos"); await nada(); await pasa(7.0); ve("termina", j.acaba > 0.5); await foto("v-10fin")
func gomez() -> void: await empieza_(21); await horda_()
## No tira ni se mueve: igual llegan las campanas.
func rendido() -> void:
	await empieza_(21)
	for i in 240: if j.historia.va == 21 and j._muerto <= 0.0: await pasa(0.5)
	ve("suenan, a los %.0f s, vida %d" % [j.historia._dura, j.tomero.vida], j.historia.va == 22)
	for i in 120: if j.historia.va == 22: await pasa(0.3); if j.tomero.estado == "agarrado": await toque(KEY_SPACE)
	ve("se fueron", j.historia.va == 23)
# ---------- el campamento ----------
## Contesta: 0 es descansar, 1 dar una mano.
func contesta(k: int) -> void:
	ve("pregunta", await espera(func(): return not j.hud.elige.is_empty())); await foto("k-elige"); if j.hud.elige.is_empty(): return
	await pasa(0.3); await toque(KEY_A if k == 0 else KEY_D); ve("elegida %d" % k, j.hud.elegida == k); await toque(KEY_E); await pasa(0.4)
func va_(n: int, tope := 25.0) -> bool: return await espera(func(): return j.historia.va == n and not j.historia._quieta, tope)
func campamento() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://iso-cama.cfg")); await empieza_(30); var H = j.historia; ve("arranca con la vista del estadio", H._vuela >= 0.0); await foto("k-vista"); await toque(KEY_E); ve("se saltea y habla", await espera(func(): return H._vuela < 0.0, 6.0)); await pasa(1.0); await espera(func(): return not j.hud.hablando(), 6.0)
	ve("lugar seguro", H.segura()); var c: int = j.tomero.cargada; clic(MOUSE_BUTTON_LEFT, true); await pasa(0.3); clic(MOUSE_BUTTON_LEFT, false); await pasa(0.3); ve("no se puede tirar", j.tomero.cargada == c)
	await foto("k-llega"); await ir(H.enfermera.pos, 0, 3.0, 30.0); await contesta(1); ve("lleva la lona", await va_(1, 30.0) and j.tomero.carga_); await foto("k-rollo"); await a_la_carpa(); await al_auto()
## Lleva la lona al armazón desde cualquier lado: con tocar los caños tiene que alcanzar.
func lona() -> void:
	await empieza_(30); var H = j.historia; await toque(KEY_E); await espera(func(): return H._vuela < 0.0, 6.0); await pasa(1.0); await espera(func(): return not j.hud.hablando(), 6.0)
	var c: Vector2 = j.mundo.lugar2("armazon") - Vector2(0, 4.8)
	j.tomero.pos = Vector2(-28, -14); H.va = 1; H.acomoda(1); await pasa(1.0); ve("marca adónde va", H.destino()[1] == "DEJAR LA LONA"); await foto("lona-lejos"); j.controles.dedos = true; await pasa(0.2); await foto("lona-celu"); j.controles.dedos = false; H.va = 0
	for q in [["frente", Vector2(0, 7), Vector2(0, 3.7)], ["esquina", Vector2(5, 7), Vector2(4.6, 3.7)], ["oeste", Vector2(-8, 0), Vector2(-5.4, 0)], ["este", Vector2(8, 0), Vector2(5.4, 0)], ["atrás", Vector2(0, -5), Vector2(0, -3.7)]]:
		j.tomero.pos = j.mundo.saca(c + q[1], 0.3); H.va = 1; H.acomoda(1); await pasa(0.4); ve("%s: la lleva" % q[0], H.va == 1 and j.tomero.carga_); await foto("lona-" + q[0]); await ir(c + q[2], 0, 0.35, 12.0); ve("%s: la deja (%s)" % [q[0], j.tomero.pos - c], await va_(2, 8.0))
## Desde que tiene la lona hasta la carpa grande.
func a_la_carpa() -> void:
	var H = j.historia; var M = j.mundo; await ir(M.lugar2("armazon"), 0, 2.0, 40.0); ve("arma la carpa", await va_(2)); ve("suelta la lona", not j.tomero.carga_ and M.objetos.lona.visible); await foto("k-lona")
	await ir(M.lugar2("camilla") + Vector2(-1.6, 0), 0, 0.7, 40.0); await espera(func(): return j.accion_texto() == "LEVANTAR", 14.0); print("    ", H.voluntaria.pos, H.voluntaria._va, j.tomero.pos, H._quieta, H.voluntaria.estado); await usa("LEVANTAR"); ve("agarra la camilla", await va_(3)); await foto("k-camilla-va"); await ir(M.lugar2("carpa") + Vector2(-5, 3), 0, 1.0, 40.0); await foto("k-camilla")
	await ir(M.lugar2("carpa"), 0, 1.5, 30.0); ve("la entran", await va_(4)); ve("el paciente queda en el catre", M.objetos.paciente.visible and not j.tomero.carga_); await foto("k-adentro")
	await ir(H.medica.pos, 0, 2.2, 20.0); ve("la médica", await va_(8))
func al_auto() -> void:
	var H = j.historia; var M = j.mundo; await ir(H._au(), KEY_SHIFT, 4.5, 60.0); ve("le dan el FAL", await va_(9) and j.tomero.con_fal and j.tomero.balas > 0); await foto("k-auto")
	for i in 20: if j.accion_texto() != "SUBIR": await ir(H._au(), 0, 2.4, 1.0)
	await usa("SUBIR"); ve("se va en la camioneta: " + j.parte, await espera(func(): return j.parte != "gambarte", 8.0))
## Descansa apenas llega; se cierra el juego y sigue desde la cama.
func cama() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://iso-cama.cfg")); await empieza_(30); var H = j.historia; await toque(KEY_E); await espera(func(): return H._vuela < 0.0, 6.0); await pasa(1.0); await espera(func(): return not j.hud.hablando(), 6.0); j.tomero.vida = 2
	await ir(H.enfermera.pos, 0, 3.0, 30.0); await contesta(0); ve("se acuesta", await espera(func(): return H._duerme and j._negro < 0.2, 8.0)); await foto("k-duerme"); ve("se levanta", await espera(func(): return not H._duerme and not H._quieta, 14.0)); ve("con toda la vida", j.tomero.vida == Iso5Ajustes.VIDAS); ve("partida guardada", FileAccess.file_exists("user://iso-cama.cfg")); await foto("k-guardada"); await pasa(2.5); await nada()
	await ir(j.mundo.lugar2("frascos"), 0, 1.3, 12.0); await usa("FRASCOS"); await ir(j.mundo.lugar2("bebedero"), 0, 1.2, 12.0); await usa("BEBEDERO")
	j.queue_free(); await pasa(0.3); j = load("res://iso_cap5/juego.tscn").instantiate(); root.add_child(j); await pasa(1.0); ve("el menú la ofrece", j.menu()[0][0] == "SEGUIR DESDE LA CAMA"); await foto("k-menu"); raton = j.opciones()[0].get_center(); mueve_raton(raton); clic(MOUSE_BUTTON_LEFT, true); await pasa(0.1); clic(MOUSE_BUTTON_LEFT, false); await pasa(2.0)
	H = j.historia; ve("vuelve en la carpa: " + j.parte, j.parte == "gambarte" and j.mundo.adentro(j.tomero.pos.x, j.tomero.pos.y) > 0 and H._vuela < 0.0); await foto("k-sigue"); await ir(j.mundo.lugar2("carpa") + Vector2(-2, 5), 0, 1.0, 20.0); ve("viene la voluntaria", await va_(1, 30.0)); await a_la_carpa()
	await ir(j.mundo.lugar2("cama"), 0, 1.5, 15.0); await usa("DORMIR"); ve("duerme otra vez", await espera(func(): return H._duerme, 6.0)); ve("y se levanta", await espera(func(): return not H._duerme and not H._quieta, 14.0)); await al_auto()
## Con los dedos: elegir, y un solo botón a la derecha.
func dedos_campo() -> void:
	await empieza_(30); var H = j.historia; dedo(0, Vector2(700, 300), true); dedo(0, Vector2(700, 300), false); ve("un toque la saltea", await espera(func(): return H._vuela < 0.0, 6.0)); await pasa(1.0); await espera(func(): return not j.hud.hablando(), 6.0); await foto("k-dedos"); await ir(H.enfermera.pos, 0, 3.0, 30.0); ve("pregunta", await espera(func(): return not j.hud.elige.is_empty()))
	dedo(0, Vector2(700, 300), true); dedo(0, Vector2(700, 300), false); await pasa(0.3); await foto("k-dedos-elige"); var q: Rect2 = j.hud._cajas()[1]; dedo(1, q.get_center(), true); dedo(1, q.get_center(), false); await pasa(0.4); ve("elige con el dedo", j.hud.elige.is_empty()); ve("lleva la lona", await va_(1, 30.0))

# ---------- la camioneta ----------
## Maneja mirando lo que viene: se corre al carril que tenga menos adelante y les tira a los poseídos. Sin tocar nada también tiene que llegar.
func viaje_rapido() -> void: await viaje(true, false)
func viaje(maneja := true, fotos := true) -> void:
	if not seguido: j.empieza_en(40)
	await pasa(1.0); ve("se maneja", j.historia.maneja() and not j.tomero.visible); var h: Iso5HistoriaViaje = j.historia; var n := 0; var t := 0.0; var chocadas := 0; var ag := h.aguante; var vz := 0.0
	while j.historia == h and h._fin < 90.0 and t < 120.0:
		if maneja:
			var peor := [0.0, 0.0]
			for o in h._estorbos: var d: float = o.p.x - h.x; if d > -7.0 and d < 24.0 and not o.ya: var c := 0 if o.p.y > 0 else 1; peor[c] += -2.0 if o.f == "caja" else h.FICHA[o.f][0] * 10.0 / maxf(3.0, d)
			for q in h._van: var d: float = q.p.x - h.x; if d > 1.0 and d < 12.0 and q.modo == "camina": peor[0 if q.p.y > 0 else 1] += 3.0 / maxf(2.0, d)
			if absf(peor[0] - peor[1]) > 0.3: vz = h.LADO if peor[0] < peor[1] else -h.LADO
			var e := vz - h.z; tecla(KEY_S, e > 0.25); tecla(KEY_W, e < -0.25); tecla(KEY_A, peor[0] > 1.5 and peor[1] > 1.5); tecla(KEY_SPACE, h._blanco(1.5, 16.0, h.z, 1.7).size() > 0)
		if h.aguante < ag: chocadas += 1; print("    golpe de %.0f en %.0f, z %.1f, iba a %.1f: " % [ag - h.aguante, h.x, h.z, vz], h._estorbos.filter(func(o): return absf(o.p.x - h.x) < 9.0).map(func(o): return [o.f, roundf(o.p0.x), o.p.y]))
		ag = h.aguante; await process_frame; t += 1.0 / 60.0
		if fotos and t > n * 5.0 + 0.6: await foto("v%02d" % n); n += 1
	suelta(); tecla(KEY_SPACE, false); print("    tardó %.0f s, golpes %d, llegó con %.0f" % [t, chocadas, h.aguante]); ve("llega", t < 119.0); if maneja: ve("llega entero", h.aguante >= 6.0)
	await pasa(3.0); ve("sigue con el choque", j.parte == "calle" and j.historia._chocando); await foto("fin"); await pasa(17.0); ve("y a pie", not j.historia._chocando and j.tomero.visible and not j.hud.nombra.is_valid())
## El capítulo entero, de una sentada y sin tocar el menú: cada parte tiene que dejar en la que sigue.
var seguido := false
func todo() -> void:
	j.empieza_en(30); seguido = true
	for q in [["campamento", campamento, "costanera"], ["viaje", viaje, "calle"], ["Alem", recorrido, "hospital"], ["hospital", interior, "calle"], ["despedida", despedida, "calle"]]:
		var t := reloj; print("  -- ", q[0]); await q[1].call(); await espera(func(): return j.parte == q[2], 12.0); ve("de %s a %s" % [q[0], q[2]], j.parte == q[2]); estado("%s, %.0f s" % [q[0], reloj - t]); if j.parte != q[2] or j._muerto > 0.0: return
## La llegada, el cuadrúpedo y el choque, sin tocar nada; después, que se pueda jugar.
func choque() -> void:
	j.empieza_en(6); await pasa(0.1); var h = j.historia; var a: Iso5Asalto = h.asalto; ve("viene andando", h._chocando and a.ancha() and a.auto.visible and not j.mundo.camioneta.visible and not j.tomero.visible); var ant := a._en(a.t); var peor := 0.0; var pb := Vector3.ZERO; var salto := 0.0
	for q in [-3.0, -0.6, 1.0, 1.75, 2.15, 2.8, 3.6, 4.6, 5.1, 5.5, 5.8, 5.95, 6.15, 6.35, 6.6, 6.9, 7.1, 7.3]:
		while a.u < 0.0 and a.t < q:
			await process_frame; var p := a._en(a.t); peor = maxf(peor, p.distance_to(ant)); ant = p
			if pb != Vector3.ZERO: var l := a.bicho.position.distance_to(pb); salto = maxf(salto, l); if l > 0.4: print("    corre %.2f m en t %.2f, de " % [l, a.t], pb, " a ", a.bicho.position)
			if a.bicho.visible: pb = a.bicho.position
		await foto("t%05.2f" % (q + 5.0)); ant = a._en(a.t); pb = a.bicho.position if a.bicho.visible else pb; if q == 5.1: ve("el bicho cruza a la vista", a.bicho.visible and a.bicho.position.z > 16.0)
	print("    lo más que avanzó en un cuadro: %.2f m; el bicho, %.2f m" % [peor, salto]); ve("sin saltos", peor < 0.2 and salto < 0.5)
	for q in [0.1, 0.6, 1.5, 2.6, 3.6, 4.6]: while a.u < q: await process_frame; if true: await foto("u%.1f" % q)
	await pasa(1.0); ve("se juega", not h._chocando and j.tomero.visible and j.historia.va == 0 and not j.historia.ancha()); ve("la camioneta queda contra el árbol", j.mundo.camioneta.visible and not a.auto.visible and not j.mundo.objetos.baranda.visible); ve("bajaron todos", h.amigos.all(func(c): return c.visible or c in [h.portero, h.clara])); ve("el bicho quedó atrás", a.bicho.position.z < 33.5 and a.bicho.position.y < 0.6)
	await pasa(2.0); await foto("w1"); ve("hablan", j._hechos.has("c5Choque")); await nada(); var p0: Vector2 = j.tomero.pos; tecla(KEY_D, true); await pasa(1.0); suelta(); ve("camina", j.tomero.pos.distance_to(p0) > 1.0)
	j.empieza_en(0); await pasa(1.0); ve("desde la plazoleta ya pasó", not j.historia._chocando and j.mundo.camioneta.visible and j.historia.asalto.bicho.visible); await foto("w2")
func viaje_solo() -> void: await viaje(false, false)

## El sigilo en la calle: cada uno en lo suyo, la botella, ATACAR por la espalda, los voluntarios agachados y los que salen sin saber dónde está.
func sigilo() -> void:
	await elige(1); await pasa(1.0); ve("son los nuevos", j.poseidos.all(func(z): return z is IsoSPoseido)); print("    ", j.poseidos.filter(func(z): return z.vivo()).map(func(z): return z.tarea)); ve("nadie lo vio al empezar", not j.poseidos.any(func(z): return z.sabe)); await foto("sg-0")
	await toque(KEY_C); await pasa(1.0); ve("agachado", j.tomero.agachado); ve("los voluntarios se agachan", j.historia.amigos.slice(0, 4).all(func(o): return o.ahora.begins_with("agachado")))
	await ir(Vector2(-110.2, 9.8), 0, 0.4, 12.0); ve("la botella: " + j.accion_texto(), j.accion_texto() == "BOTELLA"); await toque(KEY_E); ve("la tiene", j.tomero.botellas == 1); await foto("sg-1")
	var m = j.poseidos.filter(func(z): return z.tarea == "come" and z.vivo())[0]; j.tomero.pos = j.mundo.saca(m.pos + (m.pos - m.cosa).normalized() * 4.0, 0.3); await pasa(0.5); await ir(m.pos + (m.pos - m.cosa).normalized() * 1.1, 0, 0.35, 40.0); await foto("sg-2"); ve("llega sin que lo vean: " + m.estado + " " + j.accion_texto(), j.accion_texto() == "MATAR")
	await toque(KEY_E); await pasa(1.0); await foto("sg-3"); await pasa(2.0); ve("lo mató en silencio", not m.vivo() and not j.poseidos.any(func(z): return z.sabe and z.vivo())); ve("queda muerto en la partida", j._muertos.has(m.get_meta("cual")))
	j.controles.raton = j.en_pantalla(j.tomero.position + Vector3(6, 0, 1)); tecla(KEY_G, true); await pasa(0.5); await foto("sg-4"); tecla(KEY_G, false); await pasa(1.6); ve("la tiró", j.tomero.botellas == 0 and int(j._hechos.botella) == 0)
	j.poseidos.map(func(z): if z.vivo(): z.pos = Vector2(-200, 60)); var n: int = j.poseidos.size(); j.tomero.pos = j.mundo.alem(-73.5, 8.0); await pasa(1.0); await ir(j.mundo.alem(-71.5, 8.0), 0, 0.5, 5.0); ve("salen de la galería sin saber dónde está", j.poseidos.size() > n and j.poseidos.slice(n).any(func(z): return z.signo() == "?")); await foto("sg-5")
	j.guarda(1); var g: Dictionary = j._guarda; ve("la botella no vuelve", int(g.hechos.botella) == 0); j._empieza(); await pasa(1.0); ve("sigue sin estar", not j.historia._bot.visible and j.tomero.botellas == 0)
	await elige(12); ve("adentro no hay sigilo", not j.hay_sigilo())
## Fotos de cada tramo de Alem, sin que lo vean.
func tramos() -> void:
	await elige(1); j.poseidos.map(func(z): z.fantasma = true); for o in j.historia.amigos: o.sigue = false; o.planta(Vector2(-205, 60))
	for x in [-122, -100, -84, -44, -5, 20, 36, 52, 112]: j.tomero.pos = j.mundo.saca(j.mundo.alem(x, 1.0), 0.4); await pasa(1.6); await foto("t%d" % x)
