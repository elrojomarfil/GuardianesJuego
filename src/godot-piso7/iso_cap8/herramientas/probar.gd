extends SceneTree
# Juega sola, con teclas y mouse de verdad: godot --path . --fixed-fps 60 -s iso_cap8/herramientas/probar.gd -- caso [carpeta]
var j: Node
var dir := "/tmp/f"
var abajo := {}
var reloj := 0.0
var fallas := 0
var ult := 0

func _init() -> void:
	var a := OS.get_cmdline_user_args(); if a.size() > 1: dir = a[1]
	RenderingServer.render_loop_enabled = false; seed(int(OS.get_environment("SEMILLA")) if OS.get_environment("SEMILLA") else 7); j = load("res://iso_cap8/juego.tscn").instantiate(); root.add_child(j); if j.get_script() == null or not "titulo" in j: print("FALLA: no compila"); quit(1); return
	await pasa(1.5); if FileAccess.file_exists("user://iso-cap8.cfg"): j._cama_hay = false
	var cual: int = {"dia1": 0, "dia2": 1, "dia5": 2, "noche7": 3, "cena": 4, "lista": 5, "camino": 6, "campamento": 7, "secretos": 1, "luz": 3, "sigilo": 2, "sigilo_noche": 3, "sigilo_camino": 6, "sigilo_ida": 2}.get(a[0], 0); mueve_raton(j.opciones()[cual].get_center()); clic(MOUSE_BUTTON_LEFT, true); await pasa(0.05); clic(MOUSE_BUTTON_LEFT, false); await pasa(2.0); ve("empieza", j.titulo <= 0.0)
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
	suelta(); if limite > 5.0: print("    no llegó a ", p, ", quedó en ", j.tomero.pos)
	return false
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
		for q in j.poseidos: if q.vivo() and not q.manso() and not q.caido() and j.mundo.corta(j.tomero.pos, q.pos) > 0.98: var l: float = q.pos.distance_to(j.tomero.pos); if l < m: m = l; z = q
		if z == null: await baja(); if not j.poseidos.any(func(q): return q.vivo() and not q.manso() and not q.caido() and q.pos.distance_to(j.tomero.pos) < r): return
		if z == null: await pasa(0.4); continue
		if j.tomero.cargada + j.tomero.cartuchos + j.tomero.balas == 0:
			await baja(); if m > 1.5: await ir(z.pos, 0, 1.3, 1.0); continue
			clic(MOUSE_BUTTON_LEFT, true); await pasa(0.04); clic(MOUSE_BUTTON_LEFT, false); await pasa(0.6); continue
		tiros += 1; await apunta_y_tira(z); await pasa(0.35)
	await baja()

# ---------- lo del Cap. 8 ----------
func calla(tope := 40) -> void:
	## pasa los diálogos y espera a que termine la escena
	for i in tope:
		await pasa(0.3)
		if j.hud.hablando(): await toque(KEY_E)
		elif not j.historia.quieta() and not j._fundiendo and j._negro < 0.3 and i > 3 and (j.historia.get("va") in [21, 51, 71] or j.parte != "barrio" or j.historia._t > 2.6): return
func hace(texto: String) -> bool:
	for i in 20:
		if j.accion_texto() == texto and not j.historia.quieta(): await toque(KEY_E); await pasa(0.2); return true
		await pasa(0.1); if j.hud.hablando(): await toque(KEY_E)
	print("    no apareció ", texto, "; hay '", j.accion_texto(), "' en ", j.tomero.pos); return false
func lugar(n: String) -> Vector2: return j.mundo.lugar2(n)
func donde_dice(texto: String) -> Vector2:
	for l in j.historia.lugares(): if l[2] == texto: return Vector2(l[0].x, l[0].z)
	return j.tomero.pos
## Va peleando lo que se le cruce.
func anda(p: Vector2, cerca := 1.2, limite := 90.0) -> bool:
	var t := reloj
	while reloj - t < limite:
		if j._muerto > 0.0: print("    murió en ", j.tomero.pos); return false
		await pelea_cerca(7.0, 12); if await ir(p, 0, cerca, 2.0): return true
	print("    no llegó a ", p, " desde ", j.tomero.pos); return false
func trae(n: String) -> void:
	await anda(lugar(n), 1.1); await calla(4); ve("agarra en " + n, await hace("AGARRAR"))
func dia1() -> void:
	await pasa(5.5); await foto("1-llegan"); await calla(); ve("hablaron", j._hechos.has("c8Llegan")); await ir(lugar("ventana"), 0, 1.2); ve("tapia", await hace("TAPIAR")); await calla(); await foto("1-tapia")
	await ir(lugar("despensa"), 0, 1.3); ve("despensa", await hace("REVISAR")); await calla(); await pasa(2.0); await ir(lugar("rayas"), 0, 1.4); ve("raya", await hace("HABLAR CON CLARA")); await pasa(0.8); await foto("1-raya"); await calla()
	await ir(lugar("cama"), 0, 1.5); ve("duerme", await hace("DORMIR")); await calla(); ve("es el día 2", j.historia.va == 20); ve("hablaron el 2", j._hechos.has("c8Dia2")); await foto("2-manana"); await ir(lugar("puerta_in"), 0, 1.0); ve("sale", await hace("SALIR")); await calla(); ve("está afuera", j.historia.va == 21)
func dia2() -> void:
	await pasa(4.0); await foto("2-sale"); await anda(lugar("puerta_out"), 0.7); await hace("ENTRAR"); await calla(); ve("sin nada no entra", j.historia.va == 21)
	for n in ["almacen_a", "almacen_c", "almacen_b"]: await trae(n)
	await foto("2-almacen"); await anda(lugar("camion") + Vector2(-1.5, 1.0), 1.6); await foto("2-fila"); ve("pregunta", await hace("PREGUNTAR")); for i in 12: await pasa(0.3); if j.hud.hablando(): await toque(KEY_E)
	ve("elige", j.hud.elige.size() == 2); mueve_raton(j.hud._cajas()[1].get_center()); clic(MOUSE_BUTTON_LEFT, true); await pasa(0.05); clic(MOUSE_BUTTON_LEFT, false); await pasa(0.3); ve("lleva el agua", j._hechos.has("agua_si"))
	await anda(lugar("puerta_out"), 0.7); await hace("ENTRAR"); await calla(); ve("volvió", j.historia.va == 22); print("    en la casa: ", j._hechos.hay, " vida ", j.tomero.vida, " cartuchos ", j.tomero.cartuchos); await foto("2-vuelve"); await ir(lugar("cama"), 0, 1.5); ve("duerme", await hace("DORMIR")); await calla(); ve("es el día 5", j.historia.va == 50); await foto("5-manana")
func dia5() -> void:
	await pasa(4.0); await foto("5-sale"); await calla(4); await anda(Vector2(j.mundo.mapa.lugares.fila[6], j.mundo.mapa.lugares.fila[7]) + Vector2(0, 1.2), 1.0); await calla(6); await foto("5-bidones"); await hace("MIRAR"); await calla()
	for n in ["farmacia_a", "farmacia_b"]: await trae(n)
	await foto("5-farmacia"); await anda(lugar("puerta_out"), 0.7); await pelea_cerca(8.0); await hace("ENTRAR"); await calla(); ve("volvió", j.historia.va == 52); print("    en la casa: ", j._hechos.hay, " vida ", j.tomero.vida, " cartuchos ", j.tomero.cartuchos)
	await ir(lugar("cama"), 0, 1.5); ve("duerme", await hace("DORMIR")); await calla(); ve("es la noche 7", j.historia.va == 70); await foto("7-casa")
var descubierto := 0
## De árbol en árbol: espera tapado mientras haya una luz cerca.
func sombra(p: Vector2, limite := 260.0) -> bool:
	var t := reloj; var veces := 0
	while reloj - t < limite:
		if j._muerto > 0.0: print("    murió en ", j.tomero.pos); return false
		if j.tomero.pos.distance_to(p) < 1.3: suelta(); return true
		var T = j.tomero; var tapado := Iso8Ajustes.a_cubierto(j.mundo, T.pos, T.agachado); var cerca: bool = j.historia.drones().any(func(d): return d.foco.distance_to(T.pos) < 6.5)
		if cerca and tapado: suelta(); await pasa(0.3); veces += 1; if veces == 1: await foto("escondido")
		if cerca and tapado: continue
		await pelea_cerca(3.5, 3); await ir(p, KEY_SHIFT if cerca else 0, 1.2, 0.25)
	print("    no llegó a ", p, " desde ", j.tomero.pos); return false
func noche7() -> void:
	await pasa(4.0); await foto("7-sale"); await calla(4); ve("llega al taller", await sombra(j.mundo.saca(lugar("taller_radio"), 0.4))); await calla(4); await trae("radio_a"); await foto("7-taller"); print("    vida ", j.tomero.vida)
	ve("vuelve a la casa", await sombra(lugar("puerta_out"))); await anda(lugar("puerta_out"), 0.7); await pelea_cerca(8.0); await hace("ENTRAR"); await calla(); ve("volvió", j.historia.va == 72); print("    vida ", j.tomero.vida)
func cena() -> void:
	await pasa(3.0); await calla(); ve("hablaron", j._hechos.has("c8Pilas")); await ir(lugar("mesa") + Vector2(2.6, 0), 0, 1.0); ve("se sienta", await hace("SENTARSE")); await pasa(3.4); await foto("7-cena"); await calla(); ve("cenaron", j._hechos.has("cena")); await ir(lugar("cama"), 0, 1.5); ve("duerme", await hace("DORMIR")); await pasa(5.0); await foto("8-lista"); await calla(60); ve("ya tiene el bolso", j._hechos.has("c8Bolso")); await foto("8-bolso"); await ir(lugar("puerta_in"), 0, 1.0); ve("se van", await hace("SALIR CON CLARA")); await calla(); ve("está en Garibaldi", j.parte == "garibaldi")
func camino() -> void:
	await pasa(4.0); await foto("8-camino"); await calla(8); ve("llega a San Juan", await sombra(j.mundo.saca(j.mundo.alem(-96.0, 7.5), 0.4), 400.0)); print("    vida ", j.tomero.vida); await calla(); await pasa(3.0); ve("está en el campamento", j.parte == "gambarte")
func campamento() -> void:
	await pasa(3.0); await foto("9-llega"); await ir(j.historia.chofer.pos, 0, 3.0); await calla(); await foto("9-entra"); for i in 80: if not j.historia._quieta: await ir(lugar("fuego"), 0, 3.0, 0.3)
	suelta(); await pasa(0.8); await foto("9-la-ve"); await pasa(0.8); await foto("9-corre"); for i in 60:
		await pasa(0.2); if j.historia._abrazo > 2.0: break
	await foto("9-abrazo")
	for i in 60:
		await pasa(0.3); if j.hud.hablando() and j.hud._dice.size() == 1 and j.historia.linterna.visible: await foto("9-linterna")
		if j.hud.hablando(): await toque(KEY_E)
		if j.historia.va == 101: break
	ve("se encontraron", j.historia.va == 101); await ir(j.historia.hernan.pos, 0, 2.3); ve("habla con Hernán", await hace("HABLAR")); await pasa(0.6); await foto("9-hernan")
	for i in 80:
		await pasa(0.3); if j.hud.hablando(): await toque(KEY_E)
		if j.acaba > 0.0: break
	await foto("9-sol"); await pasa(4.0); ve("termina", j.acaba > 0.98); await foto("9-fin")

## Los drones: en la luz lastima, abajo de un árbol no.
func luz() -> void:
	await pasa(1.0); await calla(4); for z in j.poseidos: z.queue_free()
	j.poseidos.clear(); var d = j.historia.drones()[1]; var v: int = j.tomero.vida; var t := reloj
	while j.tomero.vida == v and reloj - t < 25.0: j.tomero.pos = j.mundo.saca(d.foco, 0.3); await process_frame
	ve("en la luz lastima (a los %.1f s)" % (reloj - t), j.tomero.vida < v); await foto("7-la-luz"); var m := 99.0; var p := Vector2.ZERO
	for a in j.mundo.mapa.arboles: var q: Vector2 = j.mundo.saca(Vector2(a[0], a[2]) + Vector2(0.9, 0.9), 0.3); if q.distance_to(d.foco) < m and Iso8Ajustes.a_cubierto(j.mundo, q, false): m = q.distance_to(d.foco); p = q
	j.tomero.pos = p; j.tomero.vida = 5; await pasa(9.0); ve("tapado no", j.tomero.vida == 5); ve("te pierde", d.alerta <= 0.0); await foto("7-tapado")
	j.tomero.pos = j.mundo.saca(j.mundo.alem(-14.0, 6.5), 0.3); for i in 90:
		await pasa(0.4); if j.hud.hablando(): await toque(KEY_E)
		if j.historia.drones().any(func(o): return o.cuerpo != null and o._sube > 3.4): break
	ve("levanta a uno", j.historia.drones().any(func(o): return o.cuerpo != null)); await foto("7-levanta")
## Todo lo escondido, caminando, el día 2.
func secretos() -> void:
	await pasa(2.0); await calla(4); var H: Dictionary = j._hechos; j.historia._toma("prueba", "agua", 1)
	for q in [["medidor", "REVISAR", "medidor"], ["baul", "ABRIR", "baul"], ["gato", "ACARICIAR", "gato_21"], ["difunta", "DEJAR AGUA", "difunta"], ["truco1", "AGARRAR", "carta1"], ["escarba0", "REVISAR", "c8Escarba0"], ["kiosco", "AGARRAR", "kiosco21"], ["negro1", "MIRAR", "c8Negro2"], ["chalk", "MIRAR", "c8Tiza"], ["truco3", "AGARRAR", "carta3"], ["escarba1", "REVISAR", "c8Escarba1"], ["truco2", "AGARRAR", "carta2"], ["truco4", "AGARRAR", "carta4"], ["escarba2", "REVISAR", "c8Escarba2"], ["archivo", "MIRAR", "c8Archivo"]]:
		var p: Vector2 = lugar({"gato": "gato1"}.get(q[0], q[0])) if not q[0].begins_with("truco") else Vector2(j.mundo.mapa.lugares[q[0]][0], j.mundo.mapa.lugares[q[0]][-1]); await anda(j.mundo.saca(p, 0.35), 1.0, 60.0)
		if q[0].begins_with("escarba"):
			for i in 3:
				await pasa(1.0); await toque(KEY_F); await pasa(3.0); if H.has("cavo" + q[2]): break
			await anda(j.mundo.saca(p, 0.35), 0.9, 10.0)
		await hace(q[1]); for i in 8: await pasa(0.25); if j.hud.hablando(): await toque(KEY_E)
		ve(q[0], H.has(q[2])); if q[0] in ["difunta", "negro1", "gato"]: await foto("s-" + q[0])
func vieron() -> int: return j.poseidos.filter(func(z): return z.vivo() and z.sabe).size()
func agacha() -> void: await toque(KEY_C); await pasa(0.5); ve("agachado", j.tomero.agachado)
func por_atras(z, n: String) -> void:
	j.tomero.pos = z.pos - z.mira * 0.95; j.tomero.mira = z.mira; await pasa(0.15); ve("dice MATAR (%s)" % j.accion_texto(), j.accion_texto() == "MATAR"); await toque(KEY_E); await pasa(0.9); await foto(n); await pasa(1.6); ve("cae", not z.vivo())
## El día 5: cada uno en lo suyo, la botella entre los bidones, tirarla y que vayan a mirar, y pasar agachado.
func sigilo() -> void:
	await pasa(3.0); await calla(4); ve("se juega con sigilo", j.hay_sigilo()); ve("con el ojo", j.hud.debajo() > 0.0); var l: Array = j.poseidos.filter(func(z): return z.vivo()); ve("quince", l.size() == 15); for q in ["come", "golpea", "vaga"]: print("    ", q, ": ", l.filter(func(z): return z.tarea == q).size()); ve("hay de los que " + q, l.any(func(z): return z.tarea == q))
	await agacha(); var M = j.mundo; var b: Vector2 = Vector2(j.historia._bot.position.x, j.historia._bot.position.z); j.tomero.pos = M.saca(b + Vector2(-0.8, 0.6), 0.3); await pasa(1.0); print("    luz ", j.luz_de_tomero); await foto("s1-botella"); ve("BOTELLA", await hace("BOTELLA")); ve("la lleva", j.tomero.botellas == 1); await foto("s2-la-lleva")
	var a: Vector2 = M.saca(b + Vector2(-7.0, 1.0), 0.4); j.tomero.lanza(a); await pasa(2.5); var van: int = l.filter(func(z): return z.vivo() and z.estado in ["duda", "atento"]).size(); ve("van a mirar (%d)" % van, van > 0 and van < 6); ve("no le queda", j.tomero.botellas == 0); await foto("s3-van")
	for z in l: if z.tarea == "come" and z.estado == "quieto": await por_atras(z, "s4-agarra"); break
	var g: Array = l.filter(func(z): return z.vivo() and z.tarea == "golpea" and z.pos.x > 25.0 and z.estado == "quieto"); if g: j.tomero.pos = M.saca(g[0].pos + Vector2(-3.0, 5.0), 0.3); await pasa(0.6); await foto("s5-golpea")
## La noche 7: el que come de un tirado se queda mirando cuando un dron se lo lleva; la luz del dron lo deja a la vista.
func sigilo_noche() -> void:
	await pasa(2.0); await calla(4); await agacha(); var l: Array = j.poseidos.filter(func(z): return z.vivo() and z.tarea == "come"); ve("dos comen", l.size() == 2); var t: Vector2 = l[0].cosa; j.tomero.pos = j.mundo.saca(t + Vector2(-4.5, 3.5), 0.3); await pasa(0.8); await foto("n1-come"); print("    luz a oscuras ", j.luz_de_tomero)
	var d = j.historia.drones()[1]; var c = j.historia.tirados[2]; j.tomero.pos = j.mundo.saca(j.mundo.alem(-70.0, 6.0), 0.3); d.levanta(c); j.historia._se_lo_sacan(c); await pasa(0.5); ve("se queda mirando", l[0].tarea == "mira"); j.tomero.pos = d.foco; await pasa(0.3); ve("la luz del dron lo muestra", j.luz_de_tomero > 0.9)
## Garibaldi: agachado, Clara también, y ninguno los ve.
func sigilo_camino() -> void:
	await pasa(2.0); await calla(8); ve("sigilo", j.hay_sigilo()); await agacha(); ve("Clara también", j.historia.clara._bajo); await foto("c1-agachados"); await ir(j.mundo.alem(62.0, 9.5), 0, 1.0, 30.0); await foto("c2-camina"); print("    lo vieron ", vieron())
	for z in j.poseidos: if z.vivo() and z.tarea == "come" and z.estado == "quieto": await por_atras(z, "c3-agarra"); break
var v_ := 0
## El día 5 entero sin pelear: agachado hasta la farmacia y vuelta. Dice cuántos lo vieron.
func sigilo_ida() -> void:
	await pasa(3.0); await calla(4); await agacha(); var cuenta := func(): var n := vieron(); if n > v_: v_ = n; print("      lo ven ", n, " en ", j.tomero.pos, " agachado ", j.tomero.agachado, " luz ", j.luz_de_tomero, " ", j.poseidos.filter(func(z): return z.vivo() and z.sabe).map(func(z): return [z.tipo, z.estado, z.tarea, snappedf(z.pos.distance_to(j.tomero.pos), 0.1)])) else: v_ = n
	process_frame.connect(cuenta)
	for n in ["farmacia_a", "puerta_out"]: await ir(lugar(n), 0, 1.3, 150.0); await hace("AGARRAR" if n == "farmacia_a" else "ENTRAR"); print("    en ", n, " vida ", j.tomero.vida, ", muerto ", j._muerto)
