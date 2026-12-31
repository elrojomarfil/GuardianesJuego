extends SceneTree
# Juega sola, con teclas, mouse y dedos de verdad:  xvfb-run godot --path . --fixed-fps 60 --resolution 1280x720 -s iso_inventario/herramientas/probar.gd -- caso [carpeta de fotos]
# Casos: cuentas (la cuadrícula sola), josefa, llena, tomero, celu
var g: Node
var j: Node
var P: InvPantalla
var dir := "/tmp/f"
var fallas := 0
var raton := Vector2(640, 360)
func _init() -> void:
	var a := OS.get_cmdline_user_args(); if a.size() > 1: dir = a[1]
	RenderingServer.render_loop_enabled = false # solo se dibuja para las fotos: hace falta --fixed-fps 60
	seed(7); await process_frame; await call(a[0]); print(a[0], ": ", "BIEN" if fallas == 0 else "%d FALLAS" % fallas); quit(mini(fallas, 1))
func ve(que: String, bien: bool) -> void:
	print("  ", "ok   " if bien else "FALLA ", que)
	if not bien: fallas += 1
func pasa(s: float) -> void: for i in int(s * 60.0): await process_frame
func tecla(k: int) -> void:
	for si in [true, false]: var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = si; Input.parse_input_event(e); await pasa(0.07)
func boton(b: int, si: bool) -> void: var e := InputEventMouseButton.new(); e.button_index = b; e.pressed = si; e.position = raton; e.global_position = raton; Input.parse_input_event(e)
func va(p: Vector2) -> void: var e := InputEventMouseMotion.new(); e.relative = p - raton; raton = p; e.position = p; e.global_position = p; Input.parse_input_event(e)
func clic(p: Vector2) -> void: va(p); boton(MOUSE_BUTTON_LEFT, true); await pasa(0.05); boton(MOUSE_BUTTON_LEFT, false); await pasa(0.05)
func arrastra(a: Vector2, b: Vector2, gira := false, foto_ := "") -> void:
	va(a); boton(MOUSE_BUTTON_LEFT, true); await pasa(0.05); for k in 6: va(a.lerp(b, (k + 1) / 6.0)); await process_frame
	if gira: await tecla(KEY_R); va(b); await pasa(0.05)
	if foto_: await foto(foto_)
	boton(MOUSE_BUTTON_LEFT, false); await pasa(0.05)
func dedo(p: Vector2, si: bool, i := 0) -> void: var e := InputEventScreenTouch.new(); e.index = i; e.position = p; e.pressed = si; Input.parse_input_event(e); await pasa(0.05)
func corre(a: Vector2, b: Vector2, i := 0) -> void:
	for k in 8: var e := InputEventScreenDrag.new(); e.index = i; e.position = a.lerp(b, (k + 1) / 8.0); e.relative = (b - a) / 8.0; Input.parse_input_event(e); await process_frame
func foto(n: String) -> void:
	if DisplayServer.get_name() == "headless": return
	RenderingServer.render_loop_enabled = true
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s/%s.png" % [dir, n]); RenderingServer.render_loop_enabled = false
func abre(cual: int) -> void:
	if g == null: g = load("res://iso_inventario/juego.tscn").instantiate(); root.add_child(g); await pasa(0.5)
	g.entra(cual); await process_frame; j = g.juego; P = j.inv.pantalla; await pasa(1.6)
func calla() -> void:
	for i in 60:
		if not j.hud.hablando() and j.tranquila() and j.titulo <= 0.0: return
		if j.hud.hablando(): j.hud._dice_t = 1.0; j.hud.sigue()
		await pasa(0.25)
## Donde está una cosa, en la pantalla.
func en(id: String) -> Vector2: var c := cosa(id); return P._de(c).get_center() if c else Vector2.ZERO
func cosa(id: String) -> Dictionary: var l := P.m.cosas.filter(func(c): return c.id == id); return l[0] if l else {}
func celda(x: int, y: int) -> Vector2: return P.grilla().position + (Vector2(x, y) + Vector2(0.5, 0.5)) * InvPantalla.CELDA * P.e
func de_boton(b: String) -> Vector2: return P.botones().filter(func(q): return q[0] == b)[0][1].get_center()
func hasta_que_abra() -> bool:
	for i in 240:
		if P.abierta: await pasa(0.5); return true
		await process_frame
	return false

func cuentas() -> void:
	var f := InvMochila.lee_fichas(); var m := InvMochila.new(f)
	for id in f: ve("tiene modelo y ficha: " + id, ResourceLoader.exists("res://iso_inventario/modelos/%s.glb" % id) and (f[id].has("puesto") or ResourceLoader.exists("res://iso_inventario/arte/%s.png" % id)))
	ve("la escopeta entra acostada", m.suma("escopeta", 1) == 0 and m.cosas[0].x == 0 and not m.cosas[0].gira); ve("no se pisan", not m.entra({"id": "pistola", "gira": false}, Vector2i(5, 1), false))
	m.suma("balas9", 45); ve("45 balas van en dos montones", m.cosas.size() == 3 and m.total("balas9") == 45); m.resta("balas9", 20); ve("se gastan del montón chico", m.total("balas9") == 25 and m.cosas.size() == 2)
	var c: Dictionary = m.cosas[1]; ve("parada en un hueco", m.pone(c, Vector2i(7, 3), false) and not m.pone(c, Vector2i(7, 4), false)); ve("girada entra", m.pone(c, Vector2i(6, 4), true))
	var d := m.a_dic(); var o := InvMochila.new(f); o.de_dic(str_to_var(var_to_str(d))); ve("se guarda y vuelve igual", str(o.a_dic()) == str(d))
	var n := InvMochila.new(f, 8, 5); var sobra := 0; for id in ["barreta", "revolver", "pistola", "escopeta", "linterna"]: sobra += n.suma(id, 1)
	ve("ordenar no pierde nada", n.ordena() and n.cosas.size() == 5 - sobra); sobra = n.suma("botiquin", 9); ve("lo que no entra, vuelve (%d de 9)" % sobra, sobra > 0 and n.total("botiquin") + sobra == 9)
	var q := InvMochila.new(f); q.suma("pistola", 1); q.suma("revolver", 1); var a: Dictionary = q.cosas[0]; ve("una arriba de otra se cambian", q.cambia(a, Vector2i(3, 0), false) and q.cosas[1].x == 0)

func josefa() -> void:
	await abre(1); await calla(); var J: IsoEJosefa = j.josefa; ve("arranca con la linterna adentro, sin mostrarla", P.m.total("linterna") == 1 and not P.abierta); await foto("j0-boton")
	j.historia._junta("cajon", "c3Pilas", "c3CajonVacio", func() -> void: J.pilas += 1); ve("agarra pilas: se abre sola", await hasta_que_abra() and P.nuevo.get("id", "") == "pilas"); await foto("j1-agarra-pilas")
	var b: Basis = P.visor.pivote.basis; await pasa(0.5); ve("gira sola", not b.is_equal_approx(P.visor.pivote.basis)); var antes := J.pos; await arrastra(en("pilas"), celda(6, 3)); ve("la mueve con el mouse", cosa("pilas").x == 6 and cosa("pilas").y == 3)
	await arrastra(P._lugar_visor().get_center(), P._lugar_visor().get_center() + Vector2(120, 40)); ve("darla vuelta no la suelta", P.abierta); await tecla(KEY_I); ve("se cierra", not P.abierta and J.pos.is_equal_approx(antes)); ve("sigue el diálogo", j.hud.hablando()); await calla(); await pasa(1.0); ve("no se abre de nuevo", not P.abierta)
	J.bateria = 0.3; await tecla(KEY_I); await pasa(0.5); ve("se abre con la I", P.abierta); await arrastra(en("pilas"), en("linterna"), false, "j2-pilas-a-linterna"); await pasa(1.5); ve("pilas arriba de la linterna: las cambia", not P.abierta and J.bateria > 0.9 and J.pilas == 0 and P.m.total("pilas") == 0)
	J.pos = Vector2(0.55, 1.95); J.mira = Vector2.LEFT; await pasa(0.3); ve("la foto se puede llevar (%s, %s)" % [j.accion_texto(), j.otra_accion()], j.otra_accion() == "LLEVAR"); await tecla(KEY_Q); ve("la muestra", await hasta_que_abra() and P.nuevo.id == "foto"); await pasa(2.6); await foto("j3-foto"); await tecla(KEY_I); await calla()
	await tecla(KEY_I); await pasa(0.5); P.elige(cosa("linterna")); await tecla(KEY_R); ve("gira con la R", cosa("linterna").gira); await tecla(KEY_X); ve("la linterna no se deja", P.m.total("linterna") == 1); await tecla(KEY_I)
	J.botiquin += 2; ve("botiquines", await hasta_que_abra()); await tecla(KEY_I); await tecla(KEY_I); await pasa(0.5); P.elige(cosa("botiquin")); await tecla(KEY_X); ve("deja uno", J.botiquin == 1 and j.inv.tirados.size() == 1); await tecla(KEY_I); await pasa(0.4); ve("se lo puede levantar (%s)" % j.accion_texto(), j.accion_texto() == "AGARRAR"); await foto("j4-piso")
	J.vida = 2; await tecla(KEY_I); await pasa(0.5); P.elige(cosa("botiquin")); await tecla(KEY_F); await pasa(0.4); ve("curarse desde ahí", J.vida == 5 and J.botiquin == 0)
	j.guarda("depto"); var c: Dictionary = cosa("linterna"); var donde := [c.x, c.y, c.gira]; j.inv.levanta(j.inv.tirados[0]); J.pilas += 1; await pasa(0.1); j._empieza(); await pasa(1.0); c = cosa("linterna"); ve("al volver, todo como estaba guardado", [c.x, c.y, c.gira] == donde and j.inv.tirados.size() == 1 and J.botiquin == 0 and not P.abierta and P.m.total("pilas") == 0)

func llena() -> void:
	await abre(2); await calla(); var J: IsoEJosefa = j.josefa; await pasa(0.5); ve("tiene todo adentro (%s)" % str(j.cuanto()), j.cuanto().keys().all(func(k): return P.m.total(k) == j.cuanto()[k])); j.enemigos = []
	await tecla(KEY_I); await pasa(0.6); await foto("l1-llena"); P.elige(cosa("barreta")); await arrastra(en("barreta"), celda(7, 4), true, "l2-girando"); await tecla(KEY_T); ve("ordena", P.m.cosas.size() > 4); P.elige(cosa("pistola")); await pasa(1.2); await foto("l3-pistola"); await tecla(KEY_I)
	J.botiquin += 6; ve("no entra: se abre igual", await hasta_que_abra() and not P.mano.is_empty()); await foto("l4-no-entra"); var n := J.botiquin; await tecla(KEY_I); await pasa(0.3); ve("lo que no entró queda en el piso", J.botiquin < n and J.botiquin == P.m.total("botiquin") and not j.inv.tirados.is_empty())
	J.revolver = true; J.tambor = 6; J.balas38 = 12; var hubo := await hasta_que_abra(); ve("el revólver no se puede dejar", hubo); await foto("l5-revolver"); for i in 4: await tecla(KEY_I)
	if P.mano: ve("avisa que le haga lugar", P.abierta); P.elige(cosa("botiquin")); await tecla(KEY_X); await foto("l6-lugar"); P.aprieta("ordena"); await pasa(0.1); for i in 4: if P.abierta: P.elige(cosa("botiquin")); await tecla(KEY_X); P.aprieta("ordena"); await tecla(KEY_I)
	await pasa(0.5); ve("entró todo (%s)" % str(P.mano), not P.abierta and P.m.total("revolver") == 1 and J.revolver); ve("nada se perdió ni se duplicó", j.cuanto().keys().all(func(k): return P.m.total(k) == j.cuanto()[k]))
	J.cargada = 3; J.con_revolver = true; await tecla(KEY_I); await pasa(0.5); await arrastra(en("balas9"), en("pistola")); await pasa(3.0); ve("balas arriba de la pistola: la carga (%d)" % J.cargada, J.cargada > 3 and not J.con_revolver); g.vuelve(); await pasa(0.3); ve("vuelve al menú", g.juego == null)

func tomero() -> void:
	await abre(3); await calla(); var T: IsoVTomero = j.tomero; ve("sin mochila son tres filas", P.m.alto == 3 and P.m.cosas.is_empty()); await foto("t0")
	for q in [["escopeta", "t1-escopeta"], ["mochila", "t2-mochila"]]: var l: Vector3 = j.historia.lugar(q[0]); T.pos = j.mundo.saca(Vector2(l.x, l.z + 0.9), 0.25); await pasa(0.4); await calla(); ve("está al lado: " + j.accion_texto(), j.accion_texto() == "AGARRAR"); await tecla(KEY_E); ve("agarra " + q[0], await hasta_que_abra() and P.nuevo.id == q[0]); await pasa(1.0); await foto(q[1]); for i in 3: if P.abierta: await tecla(KEY_I); await pasa(0.1)
	await calla(); ve("con la mochila son cinco", P.m.alto == 5); T.cargada = 0; await tecla(KEY_I); await pasa(0.5); await arrastra(en("cartuchos"), en("escopeta")); await pasa(2.5); ve("cartuchos arriba de la escopeta: carga", T.cargada == 2)
	j.poseidos.map(func(z): z.queue_free()); j.poseidos.clear(); var c: Vector3 = j.historia.lugar("juguete"); T.pos = Vector2(c.x, c.z + 0.7); await pasa(1.0); await calla(); var a := j.accion_texto() as String; await tecla(KEY_E); await pasa(0.2); await calla(); ve("el caballito: %s y después %s" % [a, j.accion_texto()], a == "MIRAR" and j.accion_texto() == "LLEVAR"); await tecla(KEY_E); ve("se lo lleva", await hasta_que_abra() and P.nuevo.id == "caballito"); await pasa(1.0); await foto("t3-caballito")
	P.visor.arrastra(Vector2(0.3, -1.6)); await pasa(0.6); await foto("t4-abajo"); await tecla(KEY_I); await pasa(0.3); ve("no está más ahí (%s)" % j.accion_texto(), j.accion_texto() == "")
	j.botiquines += 1; await hasta_que_abra(); P.elige(cosa("cartuchos")); await tecla(KEY_X); await tecla(KEY_I); await pasa(0.4); ve("deja los cartuchos", T.cartuchos == 0 and j.accion_texto() == "AGARRAR"); await foto("t5-piso"); await tecla(KEY_E); await pasa(0.2); ve("y los levanta", T.cartuchos > 0)
	await hasta_que_abra(); await tecla(KEY_I); var e: Dictionary = JSON.parse_string(JSON.stringify(j.estado())); ve("va en la partida guardada", e.has("inventario") and str_to_var(e.inventario).mochila.cosas.size() == P.m.cosas.size())

func celu() -> void:
	await abre(2); await calla(); j.enemigos = []; var J: IsoEJosefa = j.josefa; j.controles.dedos = true; j._mide_pantalla(); await pasa(0.2); await foto("c0"); var c: Vector2 = j.inv.caja().get_center(); await dedo(c, true); await dedo(c, false); await pasa(0.5); ve("se abre con el dedo", P.abierta); await foto("c1")
	var a := en("pilas"); await dedo(a, true); await corre(a, celda(7, 4) + Vector2(0, 14) * P.e); await foto("c2-arrastra"); await dedo(celda(7, 4), false); ve("arrastra con el dedo (%s)" % str(cosa("pilas")), cosa("pilas").x == 7 and cosa("pilas").y == 4)
	var b := en("linterna"); await dedo(b, true); await corre(b, b + Vector2(30, 0)); var v: Vector2 = P._lugar_visor().get_center(); await dedo(v, true, 1); await dedo(v, false, 1); ve("otro dedo la gira", P._arrastra.get("gira", false)); await dedo(b, false)
	await dedo(v, true); var antes: Basis = P.visor.pivote.basis; await corre(v, v + Vector2(90, 20)); await dedo(v, false); ve("el dedo da vuelta el objeto", not antes.is_equal_approx(P.visor.pivote.basis)); await dedo(de_boton("listo"), true); await dedo(de_boton("listo"), false); ve("LISTO la cierra", not P.abierta)
	J.pilas += 1; ve("agarra y se abre", await hasta_que_abra()); await foto("c3-agarra"); await dedo(de_boton("listo"), true); await dedo(de_boton("listo"), false); await pasa(0.3); ve("y se cierra", not P.abierta); ve("todos los botones entran", P.botones().all(func(q): return Rect2(Vector2.ZERO, P.size).encloses(q[1])))
