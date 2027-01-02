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
	RenderingServer.render_loop_enabled = false; seed(int(OS.get_environment("SEMILLA")) if OS.get_environment("SEMILLA") else 7); j = load("res://iso_cap6/juego.tscn").instantiate(); root.add_child(j); if j.get_script() == null or not "titulo" in j: print("FALLA: no compila"); quit(1); return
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
	RenderingServer.render_loop_enabled = true
	for i in 3: await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s/%s.png" % [dir, n]); RenderingServer.render_loop_enabled = false
func suelta() -> void: for k in [KEY_W, KEY_A, KEY_S, KEY_D, KEY_SHIFT, KEY_CTRL]: tecla(k, false)
## El camino para el robot: una grilla de 0,4 m sobre los mismos choques del juego.
## Va hasta un punto apretando W, A, S y D. ritmo: KEY_CTRL paso, KEY_SHIFT rápido, 0 normal.
func ir(p: Vector2, ritmo := 0, cerca := 1.0, limite := 40.0) -> bool:
	for i in int(limite * 60.0):
		var d: Vector2 = p - j.josefa.pos; if d.length() < cerca: suelta(); return true
		d = j.mundo.camino(j.josefa.pos, p, self) - j.josefa.pos
		var s := Vector2(Vector3(d.x, 0, d.y).dot(j.cam.basis.x), -Vector3(d.x, 0, d.y).dot(j.cam.basis.y) * 1.0).normalized(); tecla(KEY_D, s.x > 0.38); tecla(KEY_A, s.x < -0.38); tecla(KEY_S, s.y > 0.38); tecla(KEY_W, s.y < -0.38); tecla(KEY_SHIFT, ritmo == KEY_SHIFT); tecla(KEY_CTRL, ritmo == KEY_CTRL)
		if j.hud.hablando() and i % 60 == 0: toque(KEY_E)
		if j.parte == "espana" and j.josefa.estado == "agarrado" and i % 8 == 0: toque(KEY_SPACE)
		if "-v" in OS.get_cmdline_user_args() and i % 300 == 299: print("      va por ", j.josefa.pos, " a ", p, " ", j.josefa.estado, " ", j.josefa.apunta, " camino ", d, " quieta ", j.historia.quieta(), " despiertos ", j.historia._despiertos(12.0))
		await process_frame
	suelta(); print("    no llegó a ", p, ", quedó en ", j.josefa.pos); return false
func _process(_d: float) -> bool:
	if j and j.josefa and j.josefa.vida != ult: ult = j.josefa.vida; if "-v" in OS.get_cmdline_user_args(): print("    vida ", ult, " en ", j.josefa.pos, " ", j.josefa.estado)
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
		if j.josefa.vida <= 0 or j._muerto > 0.0: return
		if j.hud.hablando(): await toque(KEY_E)
		if j.josefa.estado == "agarrado":
			for i in 14: if j.josefa.estado == "agarrado": await toque(KEY_SPACE)
			continue
		var z = null; var m := r
		for q in j.poseidos: if q.vivo() and not q.manso() and not q.caido() and j.mundo.corta(j.josefa.pos, q.pos) > 0.98: var l: float = q.pos.distance_to(j.josefa.pos); if l < m: m = l; z = q
		if z == null: await baja(); if not j.poseidos.any(func(q): return q.vivo() and not q.manso() and q.pos.distance_to(j.josefa.pos) < r): return
		if z == null: await pasa(0.4); continue
		if j.josefa.quedan() + j.josefa.sueltas() == 0 or m < 1.3 and randf() < 0.6:
			await baja(); if m > 1.5: await ir(z.pos, 0, 1.3, 1.0); continue
			if m < 0.9 and randf() < 0.4: await toque(KEY_SPACE); await pasa(0.5); continue
			clic(MOUSE_BUTTON_LEFT, true); await pasa(0.04); clic(MOUSE_BUTTON_LEFT, false); await pasa(0.6); continue
		tiros += 1; await apunta_y_tira(z); await pasa(0.35)
	await baja()
## Espera a que pase algo, tocando para pasar los diálogos.
func espera(que: Callable, tope := 20.0, habla := true) -> bool:
	for i in int(tope * 60.0):
		if que.call(): return true
		if habla and i % 30 == 0 and j.hud.hablando(): toque(KEY_E)
		if habla and i % 40 == 20 and (j.hud.foto_que.is_valid() or j.hud.menu): toque(KEY_E)
		await process_frame
	return false
func usa(que: String, p: Vector2, tope := 25.0) -> bool:
	await ir(p, KEY_SHIFT, 0.7, tope); await pasa(0.1); if j.accion_texto() != que: ve("botón %s (dice '%s', va %d, en %s)" % [que, j.accion_texto(), j.historia.va, j.josefa.pos], false); return false
	await toque(KEY_E); return true
func empieza(n: int) -> void: j.empieza_en(n); await pasa(1.2)

# ---------- los casos ----------
func salida() -> void:
	await foto("s1"); await espera(func(): return j._hechos.has("c6Sale") and not j.hud.hablando()); var H = j.historia; var b: int = j.josefa.balas; await ir(H.VECINOS + Vector2(0.4, 1.9), 0, 0.5); ve("los vecinos dan el botiquín", await espera(func(): return H.va == 10 and not H.quieta(), 15.0) and j.josefa.botiquin == 1); await foto("s2")
	ve("a la plaza", await espera(func(): return j._hechos.has("c6APlaza") and not j.hud.hablando(), 12.0)); ve("el botón de hablar de nuevo", await usa("HABLAR", H.VECINOS + Vector2(-0.6, 1.2))); await espera(func(): return not H.quieta())
	await ir(H.RUBIA + Vector2(0.4, 1.7), 0, 0.5); ve("la rubia da 14 balas", await espera(func(): return j._hechos.has("c6Rubia") and not H.quieta()) and j.josefa.balas == b + 14); await foto("s3")
func espana() -> void:
	if j.historia.va != 10: await empieza(10)
	var H = j.historia; await foto("e1"); await ir(Vector2(-6.0, 18), KEY_SHIFT, 1.0, 40.0); ve("no pises el agua", await espera(func(): return j._hechos.has("c6Acequia") and not H.quieta(), 15.0)); await foto("e2")
	for q in [Vector2(1, 12), Vector2(8, -7), Vector2(14, -14)]: await ir(q, 0, 1.2, 25.0); await pelea_cerca(12.0); if j._muerto > 0.0: ve("llega con vida a la plaza", false); return
	await plaza()
func plaza() -> void:
	if not j.historia.va in [10] or j.josefa.pos.x < 5.0: await empieza(12); await ir(Vector2(14, -14), 0, 1.2, 25.0); await pelea_cerca(12.0)
	var H = j.historia; await ir(Vector2(18, -20), 0, 1.5, 25.0); await pelea_cerca(12.0);
	for i in 14:
		if j._hechos.has("plaza"): break
		await pelea_cerca(12.0); await ir(Vector2(28, -34), 0, 1.5, 3.0)
	ve("se ve el monumento", await espera(func(): return j._hechos.has("plaza"), 4.0)); await pasa(4.2); await foto("e3"); await espera(func(): return not H.quieta(), 8.0)
	await ir(Vector2(44.6, -43.6), 0, 0.8, 40.0); ve("los del fuego", await espera(func(): return j._hechos.has("c6Plaza"), 10.0)); await pasa(0.5); await foto("e4"); ve("en la basílica hay un refugio", await espera(func(): return H.va == 11, 25.0)); ve("Espe no se pierde", H.espe.pos.distance_to(j.josefa.pos) < 8.0); await pasa(6.0); await foto("e5")
	ve("el monumento", await usa("MONUMENTO", j.mundo.lugar2("placas") + Vector2(0.4, 0.6))); await pasa(1.4); await foto("e6"); await espera(func(): return not H.quieta()); ve("el viejo se queda", await usa("HABLAR", H._espera_viejo() + Vector2(-0.4, 1.4))); await espera(func(): return not H.quieta())
	for q in [Vector2(40, -74), Vector2(27, -84), Vector2(16, -97), Vector2(8, -110), Vector2(-3, -122), Vector2(-4, -138)]: await ir(q, 0, 1.5, 30.0); await pelea_cerca(12.0); if j._muerto > 0.0: ve("llega con vida", false); return
	ve("los demás se fueron", H.grupo.filter(func(c): return c.visible and c != H.viejo).size() < 5); ve("llega con vida (%d), Espe (%d), %d tiros, quedan %d+%d" % [j.josefa.vida, H.espe.vida, tiros, j.josefa.cargada + j.josefa.balas, j.josefa.tambor + j.josefa.balas38], j.josefa.vida > 0); await ir(Vector2(-10.5, -150.5), 0, 1.0, 25.0); await foto("e7"); ve("sube la escalinata y entra", await usa("ENTRAR", Vector2(-23.0, -150.5))); ve("adentro", await espera(func(): return j.parte == "basilica" and not j._fundiendo, 8.0))
## El que no va a la plaza y sigue derecho a la iglesia: todavía no puede entrar.
func derecho() -> void:
	await empieza(10); j.josefa.minimo = 1; var H = j.historia; j._hechos.c6Acequia = true; j.josefa.pos = Vector2(-3, -84); H.espe.pos = Vector2(-3, -82)
	for q in [Vector2(-3, -118)]: await ir(q, 0, 1.5, 60.0); await espera(func(): return not H.quieta(), 12.0); await pelea_cerca(12.0)
	ve("primero, la plaza", await espera(func(): return j._hechos.has("primero"), 4.0)); await ir(Vector2(-22.0, -150.5), 0, 0.8, 40.0); ve("sin ENTRAR", j.accion_texto() == ""); await ir(Vector2(10, -107), 0, 1.2, 40.0); await ir(Vector2(30, -80), 0, 1.2, 40.0); await pelea_cerca(12.0); await espera(func(): return j._hechos.has("plaza") and not H.quieta(), 14.0)
	await ir(Vector2(44, -48), 0, 1.0, 40.0); ve("por el otro lado, igual", await espera(func(): return H.va == 11, 25.0))
func tarde() -> void:
	if j.parte != "basilica": await empieza(20)
	var H = j.historia; await pasa(1.0); await ir(Vector2(59.0, 15.5), 0, 0.5); ve("fray Agustín las recibe", await espera(func(): return j._hechos.has("c6Adentro"), 6.0)); await pasa(0.6); await foto("t1"); await espera(func(): return not j.hud.menu.is_empty() and not j.hud.hablando()); await pasa(0.2); await foto("t2"); await toque(KEY_D); await toque(KEY_E); ve("todavía no", not H.quieta() and H.va == 20)
	await usa("MAUSOLEO", Vector2(36, 5.6)); await espera(func(): return not j.hud.hablando()); await foto("t3"); ve("a dormir", await usa("DORMIR", Vector2(10.4, 24.4), 40.0)); ve("se despiertan", await espera(func(): return H.va == 21 and j._hechos.has("c6Durmio") and not H.quieta(), 20.0)); await foto("t4")
	await usa("CUADRO", Vector2(9.4, 18.5)); await pasa(1.2); await foto("t5"); await espera(func(): return not H.quieta() and not j.hud.hablando()); var b: int = j.josefa.balas38; await usa("CAJONERA", Vector2(12.0, 18.5)); await espera(func(): return j._hechos.has("c6Cajonera") and not j.hud.hablando()); ve("seis balas del .38", j.josefa.balas38 == b + 6)
	await usa("BIBLIA", Vector2(26.2, 18.9)); await pasa(1.6); await foto("t6"); await espera(func(): return not H.quieta() and not j.hud.hablando())
	for i in [0, 2, 1]: ve("pregunta %d" % i, await usa("PREGUNTAR", H.PREGUNTA[i][1] + H.PREGUNTA[i][2].normalized() * 1.0)); await espera(func(): return j._hechos.has("c6Pide%d" % i) and not H.quieta()); if i == 2: await pasa(4.0)
	await foto("t7"); ve("golpean y el fraile la busca", await espera(func(): return H.va == 22, 40.0)); ve("tercera trompeta", H._espera < 0.0 or j._hechos.has("c6Tercera"))
func puerta() -> void:
	if j.parte != "basilica" or j.historia.va != 22: await empieza(22)
	var H = j.historia; await ir(Vector2(59, 15.5), KEY_SHIFT, 0.8); await espera(func(): return not j.hud.hablando()); ve("cierra", await usa("CERRAR", Vector2(61.4, 15.5))); await pasa(0.7); await foto("p1"); ve("cerrada", await espera(func(): return H._cerro, 4.0)); await pasa(1.0)
	for i in 3: ve("banco %d" % (i + 1), await usa("TRABAR · %d" % (3 - i), H._en[i] + Vector2(-0.8, 0))); await pasa(0.9); if i == 1: await foto("p2")
	await pasa(1.2); await foto("p3"); ve("empieza la horda", await espera(func(): return H.va == 23, 10.0))
	await horda()
func horda() -> void:
	if j.parte != "basilica" or j.historia.va != 23: await empieza(23)
	var H = j.historia; var sostuvo := 0; var f := 0; j.josefa.minimo = 1 if "inmortal" in OS.get_cmdline_user_args() else 0
	for n in 3000:
		if H.va != 23 or j._muerto > 0.0: break
		if H._aguanta > 0.0:
			if f == 0 and sostuvo == 1: f = 1; await foto("p4")
			if j.accion_texto() == "SOSTENER" and H._aguanta < 0.55: await toque(KEY_E); sostuvo += 1; await pasa(0.5)
			elif j.josefa.pos.distance_to(Vector2(59.6, 15.5)) > 1.0: await ir(Vector2(59.7, 15.5), 0, 0.5, 3.0)
			else: await pasa(0.2)
			if j.historia._despiertos(6.0) > 0: await pelea_cerca(6.0, 2)
		else:
			if f < 2: f = 2; await pasa(0.25); await foto("p5"); print("    cedió a los %.0f s, la sostuvo %d veces" % [H._t, sostuvo])
			if f == 2 and H._t > 68.0: f = 3; await foto("p6"); print("    a los 68 s hay ", j.poseidos.filter(func(z): return z.vivo()).size())
			if j.josefa.vida <= 3 and j.josefa.botiquin > 0: await toque(KEY_H)
			if H._quienes_cerca() > 2: await ir(j.josefa.pos + Vector2(-4.0, 0), KEY_SHIFT, 1.0, 1.2)
			await pelea_cerca(11.0, 1); await pasa(0.05)
	ve("aguanta los 80 s (vida %d, tiros %d, quedan %d+%d, a los %.0f s)" % [j.josefa.vida, tiros, j.josefa.cargada + j.josefa.balas, j.josefa.tambor + j.josefa.balas38, H._t], j._muerto <= 0.0); if j._muerto > 0.0: return
	await pasa(1.6); await foto("p7"); ve("le da la pistola", await espera(func(): return not j.josefa.pistola and not H.quieta(), 25.0)); await foto("p8"); ve("cruza a la sacristía", await ir(Vector2(15.4, 24.7), KEY_SHIFT, 0.8, 30.0)); ve("la puerta se cierra", await espera(func(): return H.va == 25, 3.0)); print("    vida ", j.josefa.vida, " va ", H.va, " en ", j.josefa.pos, " cuarto ", j.mundo.cuarto(j.josefa.pos), " ", j.josefa.estado, " habla ", j.hud.hablando())
	await campana()
func campana() -> void:
	if j.parte != "basilica" or j.historia.va != 25: await empieza(24)
	var H = j.historia; ve("quedate acá", await espera(func(): return j._hechos.has("c6Quedate") and not H.quieta(), 15.0)); await pasa(1.0); await foto("c1")
	for i in 4:
		for k in 30:
			await pelea_cerca(5.0, 3); await ir(Vector2(10.5, 9.0), 0, 0.6, 4.0); if j.accion_texto() == "TOCAR": break
			await pasa(0.2)
		ve("tirón %d" % (i + 1), j.accion_texto() == "TOCAR"); await toque(KEY_E); await pasa(0.5); if i == 1: await foto("c2")
	ve("sonó", await espera(func(): return H.va == 26, 4.0)); await pasa(2.5); await foto("c3"); ve("tiros: %d" % H._van_tiros, H._van_tiros >= 7); ve("vuelve a la sacristía", await ir(Vector2(6.4, 19.0), KEY_SHIFT, 0.8, 20.0)); ve("se fueron", await espera(func(): return j._hechos.has("c6SeFueron") and not H.quieta(), 12.0)); ve("ocho tiros y ni uno más", H._van_tiros == 8); await foto("c4")
	ve("calle", await usa("CALLE", Vector2(13.9, 26.6))); ve("sale", await espera(func(): return j.parte == "espana" and not j._fundiendo, 8.0)); await salir()
func salir() -> void:
	if j.parte != "espana" or j.historia.va != 13: await empieza(13)
	await pasa(1.0); await foto("f1"); await ir(Vector2(-45, -132), 0, 1.0, 40.0); await foto("f2"); await ir(Vector2(-22, -132), 0, 0.8, 40.0); ve("¿y si mamá llega?", await espera(func(): return j._hechos.has("c6Afuera"), 6.0)); await pasa(0.8); await foto("f3"); ve("termina", await espera(func(): return j.acaba >= 1.0, 20.0)); await foto("f4")
func todo() -> void: await salida(); await espana(); await tarde(); await puerta()
## Que la alcancen: vuelve a empezar donde corresponde, entera y con algo para tirar. Y todos los puntos de partida, y la pantalla del teléfono.
func muerte() -> void:
	await empieza(22); j.historia._cerro = true; j.historia._bancos = 0; await pasa(3.0); ve("horda", j.historia.va == 23); j.historia._t = 50.0; await pasa(1.0); j.josefa.cargada = 0; j.josefa.balas = 0; j.josefa.vida = 1; j.josefa._hiere(1); await pasa(1.5); await foto("m1"); await pasa(5.0)
	ve("vuelve a la puerta (va %d, vida %d, balas %d)" % [j.historia.va, j.josefa.vida, j.josefa.cargada + j.josefa.balas], j.historia.va == 22 and j.josefa.vida == 6 and j.josefa.pistola and j.josefa.cargada + j.josefa.balas >= 10 and j.mundo.puertas.puerta1.abierta)
	await empieza(24); await espera(func(): return j._hechos.has("c6Quedate") and not j.historia.quieta()); j.josefa.vida = 1; j.josefa._hiere(1); await pasa(7.0); ve("vuelve a la sacristía", j.historia.va == 25 and not j.josefa.pistola and j.josefa.vida == 6)
	await empieza(11); j.historia.espe.vida = 1; var z = j.nuevo("mujer", j.historia.espe.pos + Vector2(1, 0), "x"); j.historia.espe.manotazo(z); await pasa(7.0); ve("si cae Espe, también", j.historia.va == 11 and j.historia.espe.vida == 4 and j._muerto <= 0.0)
	await empieza(0); await espera(func(): return j._hechos.has("c6Sale") and not j.hud.hablando()); await ir(Vector2(-6, 68), KEY_SHIFT, 0.8); ve("sin hablar con los vecinos, igual se lo dan", j.historia.va == 10 and j.josefa.botiquin == 1)
	for q in j.DESDE: var a: int = j.son.arranques; await empieza(q[1]); await pasa(3.0); print("    ", q[0], " va ", j.historia.va, " en ", j.josefa.pos, " músicas ", j.son.arranques - a, " muertos ", j._muerto); await foto("d%d" % q[1])
	await empieza(23); j.historia._t = 50.0; await pasa(2.0); j.controles.dedos = true; j.josefa.vida = 3; j._mide_pantalla(); await pasa(0.3); await foto("m2"); j.titulo = 1.0; j._arranco = false; await pasa(1.0); await foto("m3")

# ---------- el sigilo ----------
func estados(l: Array) -> String: return " ".join(l.map(func(z): return "%s:%s(%.2f)" % [z.tipo, z.estado, z.alerta]))
func cual(i: int) -> Iso6Poseido:
	for z in j.poseidos: if z.get_meta("cual", -1) == i: return z
	return null
func hacia(d: Vector2) -> void:
	var s := Vector2(Vector3(d.x, 0, d.y).dot(j.cam.basis.x), -Vector3(d.x, 0, d.y).dot(j.cam.basis.y)).normalized(); tecla(KEY_D, s.x > 0.38); tecla(KEY_A, s.x < -0.38); tecla(KEY_S, s.y > 0.38); tecla(KEY_W, s.y < -0.38)
## Agachada, le busca la espalda a uno y lo ahorca. Espera quieta si se está dando cuenta. Dice si llegó a hacerlo.
func acecha(z: Iso6Poseido, limite := 45.0) -> bool:
	var J: Iso6Josefa = j.josefa
	for i in int(limite * 60.0):
		if not z.vivo(): suelta(); return true
		if J.vida <= 0 or z.sabe: suelta(); print("    lo vio: ", estados([z]), " a ", z.pos.distance_to(J.pos)); return false
		if j.hud.hablando(): if i % 40 == 0: toque(KEY_E)
		if not J.agachado and i % 20 == 0: toque(KEY_C)
		if j.accion_texto() == "MATAR" and J.de_espaldas() == z: suelta(); await foto("g-matar-" + z.tipo); await toque(KEY_E); await pasa(0.9); await foto("g-ahorca-" + z.tipo); await pasa(1.6); return not z.vivo()
		var atras: Vector2 = j.mundo.saca(z.pos - z.mira * 0.8, 0.3); var lado := (J.pos - z.pos).normalized(); var l := z.pos.distance_to(J.pos)
		if lado.dot(z.mira) > 0.0 and l < 9.0: atras = j.mundo.saca(z.pos + z.mira.orthogonal() * (4.0 if z.mira.orthogonal().dot(lado) > 0.0 else -4.0) - z.mira * 1.5, 0.3) # le da la vuelta
		if z.alerta > 0.5 and l > 1.5: suelta()
		else: hacia(j.mundo.camino(J.pos, atras, self) - J.pos)
		await process_frame
	suelta(); print("    no llegó: ", estados([z]), " a ", z.pos.distance_to(J.pos)); return false
## La calle entera, escondida: los va ahorcando de a uno.
func sigilo() -> void:
	await empieza(10); var J: Iso6Josefa = j.josefa; j._hechos.c6Acequia = true; J.pos = Vector2(-2.0, 30.0); j.historia.espe.pos = Vector2(-2.0, 31.5); await pasa(0.4); var l: float = j.luz_de_tomero; await ir(Vector2(-1.0, 25.0), KEY_CTRL, 1.0, 8.0); await pasa(0.5); ve("dice cómo se hace", j._hechos.has("sigilo")); await foto("g1"); print("    luz ", l, " y ", j.luz_de_tomero)
	await toque(KEY_C); await pasa(0.8); ve("se agacha", J.agachado and J.ahora.begins_with("agachado")); await foto("g2"); var v: int = J.vida; var n := 0
	for q in [[0, null], [1, Vector2(13.0, -12.0)], [2, Vector2(3.0, -36.0)], [3, Vector2(25, -74)], [4, Vector2(18, -97)], [5, Vector2(4, -120)]]:
		if q[1] != null: J.pos = j.mundo.saca(q[1], 0.35); j.historia.espe.pos = j.mundo.saca(q[1] + Vector2(0.8, 1.0), 0.35); await espera(func(): return not j.historia.quieta(), 12.0); await pasa(0.5)
		var z := cual(q[0]); var bien := await acecha(z); print("    ", q[0], " ", z.tipo, ": ", bien, " vida ", J.vida, " luz %.2f" % j.luz_de_tomero); n += int(bien); if not bien: await pelea_cerca(14.0)
	ve("ahorca a casi todos (%d de 6), vida %d" % [n, J.vida], n >= 4 and J.vida >= v - 2); ve("los demás pasos siguen", j.historia.va in [10, 11])
## Uno mirando para un lado, y ella a tal distancia: cuánto tarda en verla.
func _cuanto(d: float, bajo: bool, p := Vector2(1.0, -4.0)) -> float:
	for z in j.poseidos: z.queue_free()
	j.poseidos.clear(); var J: Iso6Josefa = j.josefa; J.pos = p + Vector2(0, d); J.agachado = bajo; J.estado = "libre"; J.vida = 6; j.historia.espe.pos = J.pos + Vector2(-0.5, 0.8); var z: Iso6Poseido = j.nuevo("poseido", p, "x"); z.mira = Vector2(0, 1); z.ocupa("mira", p + Vector2(0, 6)); var t := 0.0
	while t < 12.0: await process_frame; t += 1.0 / 60.0; if z.sabe: break
	return t
func quieta() -> void:
	await empieza(10); j._hechos.merge({"c6Acequia": true, "sigilo": true, "cruzo": true}); await pasa(0.4); var a := await _cuanto(4.0, false); var b := await _cuanto(4.0, true); var c := await _cuanto(10.5, true); print("    a 4 m parada %.1f s, agachada %.1f s; a 10 m agachada %.1f s; luz %.2f" % [a, b, c, j.luz_de_tomero]); ve("agachada tarda más", b > a * 1.15 or b > a and a < 1.5); ve("de lejos y agachada no la ve", c >= 12.0)
	await _cuanto(4.0, false); await pasa(1.0); var v := 6; for i in 30: await pasa(0.5); if j.josefa.vida < v: break
	ve("quieta, la lastima", j.josefa.vida < v); var t := await _cuanto(12.0, true); ve("no la vio", t >= 12.0); j.ruido(j.josefa.pos, 34.0, 0.9); await pasa(1.0); ve("el tiro lo alerta: " + estados([j.poseidos[0]]), j.poseidos[0].estado != "quieto")
func sigilo_espe() -> void:
	await empieza(10); j._hechos.merge({"c6Acequia": true, "sigilo": true}); var J: Iso6Josefa = j.josefa; var E: Iso6Companero = j.historia.espe; J.pos = Vector2(1.0, 44.0); E.pos = Vector2(1.0, 45.2); await pasa(0.3); await toque(KEY_C); await pasa(1.0); ve("Espe se agacha: " + E.ahora, E.ahora == "agacha"); tecla(KEY_W, true); tecla(KEY_D, true); await pasa(1.8); ve("y camina agachada: " + E.ahora, E.ahora == "agacha_camina"); await foto("g-espe"); await pasa(2.0); ve("no se pierde (%.1f m)" % E.pos.distance_to(J.pos), E.pos.distance_to(J.pos) < 3.5); suelta()
	var t := await _cuanto(11.0, true); ve("no las delata", t >= 12.0); await empieza(13); await pasa(0.5); await toque(KEY_C); await pasa(0.2); ve("a la salida no hay sigilo", not J.agachado and not j.hay_sigilo())
func dedo(p: Vector2, si: bool) -> void: var e := InputEventScreenTouch.new(); e.index = 1; e.position = p; e.pressed = si; Input.parse_input_event(e); await pasa(0.07)
func aprieta(n: String) -> bool:
	for b in j.controles.botones(): if b[0] == n: await dedo(b[1], true); await dedo(b[1], false); return true
	return false
func dedos_sigilo() -> void:
	await empieza(10); j._hechos.merge({"c6Acequia": true, "sigilo": true}); var J: Iso6Josefa = j.josefa; J.pos = Vector2(1.0, 24.0); j.historia.espe.pos = Vector2(1, 25.5); await dedo(Vector2(640, 60), true); await dedo(Vector2(640, 60), false); await pasa(0.4); J.vida = 3; ve("AGACHAR", await aprieta("agacha")); await pasa(0.6); ve("agachada", J.agachado); await foto("gd1")
	var z := cual(0); J.pos = j.mundo.saca(z.pos - z.mira * 0.85, 0.2); J.mira = z.mira; await pasa(0.12); await foto("gd2"); var b: int = J.cargada; ve("el grande dice ATACAR", j.controles.botones()[0][3] == "ATACAR"); await aprieta("tira"); await pasa(0.3); ve("ahorca y no tira", J.ahorcando() and J.cargada == b); await aprieta("tira"); await pasa(1.5); await aprieta("tira"); await pasa(0.5); ve("cae, y no salió ningún tiro", not z.vivo() and J.cargada == b); ve("CURARSE", await aprieta("cura") and J.vida > 3)
## Agacharse como Tomero (pedido de Cris, 2/1/2027): correr no la levanta, y después de apuntar, recargar, golpear o un manotazo sigue agachada.
func agacharse() -> void:
	await empieza(10); j._hechos.merge({"c6Acequia": true, "sigilo": true, "cruzo": true}); j.poseidos.clear(); var J: Iso6Josefa = j.josefa; J.pos = Vector2(1.0, 24.0); j.historia.espe.pos = Vector2(1.0, 27.0); await pasa(0.3)
	await toque(KEY_C); await pasa(0.3); ve("se agacha", J.agachado); tecla(KEY_SHIFT, true); var mayor := 0.0
	for d in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]: hacia(d); for i in 20: await process_frame; mayor = maxf(mayor, J.v.length())
	ve("apretar correr no la levanta (%.2f m/s, %s)" % [mayor, J.ahora], J.agachado and mayor > 0.5 and mayor < 1.0 and J.ahora.begins_with("agachado")); await foto("ag-corre"); suelta(); await pasa(0.2)
	mueve_raton(j.en_pantalla(J.position + Vector3(3, 0, 0))); abajo["der"] = true; clic(MOUSE_BUTTON_RIGHT, true); await pasa(0.5); ve("apunta parada: " + J.ahora, J.apunta and not J.ahora.begins_with("agachado")); await foto("ag-apunta"); await baja(); await pasa(0.3); ve("y vuelve a agacharse", J.agachado and J.ahora.begins_with("agachado"))
	J.cargada = 1; await toque(KEY_R); ve("recarga", J.estado == "recarga"); hacia(Vector2(1, 0)); await pasa(0.5); ve("recarga a paso de agachada (%.2f m/s)" % J.v.length(), J.v.length() < 1.0); await foto("ag-recarga"); suelta(); await pasa(3.0); ve("sigue agachada", J.agachado and J.estado == "libre")
	await toque(KEY_SPACE); await pasa(0.9); ve("empuja y vuelve", J.agachado and J.ahora.begins_with("agachado")); J._pone("dolor", "golpeada"); await pasa(0.7); ve("le pegan y vuelve", J.agachado and J.ahora.begins_with("agachado"))
	await toque(KEY_C); await pasa(0.3); ve("la levanta el botón", not J.agachado); tecla(KEY_SHIFT, true); mayor = 0.0
	for d in [Vector2(1, 0), Vector2(-1, 0)]: hacia(d); for i in 30: await process_frame; mayor = maxf(mayor, J.v.length())
	ve("y ahí sí corre (%.1f m/s)" % mayor, mayor > 2.0); suelta()
