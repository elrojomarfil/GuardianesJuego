extends SceneTree
# Juega sola la muestra de sigilo: godot --path . --fixed-fps 60 -s iso_sigilo/herramientas/probar.gd -- caso [carpeta]
#   mirar, caidas, ahorca, botella, alarma, pasar, visto; "todo" los corre a todos seguidos menos los de fotos
var j: Node
var dir := "/tmp/f"
var fallas := 0
func _init() -> void:
	var a := OS.get_cmdline_user_args(); if a.size() > 1: dir = a[1]
	RenderingServer.render_loop_enabled = false; seed(int(OS.get_environment("SEMILLA")) if OS.get_environment("SEMILLA") else 7); j = load("res://iso_sigilo/juego.tscn").instantiate(); root.add_child(j); if j.get_script() == null or not "titulo" in j: print("FALLA: no compila"); quit(1); return
	await pasa(0.5); for c in ["ahorca", "botella", "alarma", "visto", "tiro", "conos", "ataca", "dedos", "caidas", "pasar"] if a[0] == "todo" else [a[0]]: print(c); await call(c)
	print(a[0], ": ", "BIEN" if fallas == 0 else "%d FALLAS" % fallas); quit()
func ve(que: String, bien: bool) -> void: print("  ", "ok   " if bien else "FALLA ", que); if not bien: fallas += 1
func pasa(s: float) -> void: for i in int(s * 60.0): await process_frame
func empieza(cual: int) -> void: j.titulo = 0.0; j._arranco = false; j.empieza_en(cual); await pasa(1.2)
func foto(n: String) -> void:
	RenderingServer.render_loop_enabled = true; for i in 3: await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s/%s.png" % [dir, n]); RenderingServer.render_loop_enabled = false
func pone(p: Vector2, m: Vector2) -> void: j.tomero.pos = p; j.tomero.mira = m; j.tomero.position = Vector3(p.x, 0.15, p.y); j.foco = j.tomero.position + Vector3(0, 0.8, 0)
func solo(z: Node) -> void: for q in j.poseidos.duplicate(): if q != z: j.poseidos.erase(q); q.queue_free()

func titulo() -> void: await pasa(1.0); await foto("titulo")
func mirar() -> void:
	await empieza(1); pone(Vector2(-96, 17.5), Vector2.RIGHT); j.vista = 2; await pasa(3.0); await foto("m1"); await pasa(2.5); await foto("m2"); pone(Vector2(-101.5, 20.5), Vector2.LEFT); await pasa(1.5); await foto("m3")
func sigilo() -> void:
	await empieza(0); await foto("s0"); pone(Vector2(-100.0, 20.0), Vector2.RIGHT); j.tomero.agachado = true; await pasa(0.6); await foto("s1"); j.boton("botella"); j.controles.raton = j.en_pantalla(Vector3(-88, 0.15, 20)); await pasa(0.3); await foto("s2"); j.larga_botella(false); await pasa(1.6); await foto("s3"); await pasa(1.6); await foto("s4")
## El pie apoyado no tiene que patinar: cuánto se mueve el que está más bajo.
func patina() -> void:
	await empieza(1); for k in 1200: if k % 1 == 0: await process_frame
	var z: IsoSPoseido = j.poseidos[0]; var n := {}; for k in 1200:
		var antes := {}; for h in ["piec", "piel"]: antes[h] = _pie(z, h)
		await process_frame; if not z.ahora in ["vaga", "renguea"] or z._trabado > 0.0: continue
		var b := "piec" if _pie(z, "piec").y < _pie(z, "piel").y else "piel"; var d: Vector3 = _pie(z, b) - antes[b]; d.y = 0; if not n.has(z.ahora): n[z.ahora] = [0.0, 0, 0.0]
		n[z.ahora][0] += d.length() * 60.0; n[z.ahora][1] += 1; n[z.ahora][2] += z._vel.length()
	for h in n: print("  ", h, " pie apoyado: %.2f m/s, cuerpo: %.2f m/s" % [n[h][0] / n[h][1], n[h][2] / n[h][1]])
func _pie(z: IsoSPoseido, h: String) -> Vector3: return z.global_transform * z.esq.get_bone_pose(z._hueso[h]) * Vector3.ZERO

func ahorca() -> void:
	await empieza(0); var z: IsoSPoseido = j.poseidos[6]; solo(z); z.tarea = "nada"; z.pos = Vector2(-90, 18); z.casa = z.pos; z.mira = Vector2.RIGHT; z.estado = "quieto"; z.alerta = 0.0; pone(Vector2(-91.2, 18), Vector2.RIGHT); j.tomero.agachado = true; await pasa(0.1)
	ve("aparece MATAR", j.accion_texto() == "MATAR"); j.boton("accion"); await pasa(0.9); ve("lo tiene", z.estado == "atrapado"); await foto("ahorca1"); await pasa(1.6); ve("muerto", not z.vivo()); await foto("ahorca2"); await pasa(1.5); ve("Tomero libre", j.tomero.estado == "libre"); ve("quedó en el piso", z.trapo.p[IsoSTrapo.CABEZA].y < 0.7); await foto("ahorca3")
func botella() -> void:
	await empieza(0); j.tomero.botellas = 1; pone(Vector2(-112, 21), Vector2.RIGHT); j.tomero.agachado = true; await pasa(0.2); var n: int = j.tomero.botellas; j.boton("botella"); j.controles.raton = j.en_pantalla(Vector3(-101.5, 0.15, 21.5)); await pasa(0.3); j.larga_botella(false); await pasa(1.7)
	ve("gastó una", j.tomero.botellas == n - 1); ve("quedaron vidrios", j._vidrios.size() == 1); var at: int = j.poseidos.filter(func(z): return z.vivo() and z.estado in ["atento", "duda"]).size(); ve("la oyeron %d" % at, at >= 2); await pasa(2.5); var van: int = j.poseidos.filter(func(z): return z.vivo() and z.estado == "duda").size(); ve("van %d" % van, van >= 1 and van <= 3); await pasa(30.0); var q: Array = j.poseidos.filter(func(z): return z.vivo() and z.estado != "quieto").map(func(z): return z.estado); ve("se calmaron %s" % [q], q.is_empty())
func alarma() -> void:
	await empieza(0); pone(Vector2(-75, 24), Vector2.LEFT); j.tomero.agachado = true; j._alarma(); await pasa(12.0); var n: int = j.poseidos.filter(func(z): return z.vivo() and z.ahora == "golpea" and z.has_meta("auto")).size(); ve("golpean el auto %d" % n, n >= 3); await foto("alarma"); await pasa(8.0); ve("dejó de sonar", j._auto.suena <= 0.0)
func visto() -> void:
	await empieza(0); pone(Vector2(-96.5, 22.0), Vector2.RIGHT); j.tomero.agachado = false; await pasa(2.0); ve("lo vieron", j.poseidos.any(func(z): return z.sabe)); await foto("visto"); await pasa(6.0); ve("lo siguen o lo agarraron (vida %d)" % j.tomero.vida, j.tomero.vida < Iso5Ajustes.VIDAS)
func caidas() -> void:
	await empieza(2); j.historia.tanda = 9; for q in j.poseidos: q.queue_free()
	j.poseidos.clear(); j.historia._pasa_t = 99.0; pone(Vector2(-93.2, 17), Vector2.RIGHT); j.vista = 2; var l := []
	for k in 6: var z: IsoSPoseido = j.nuevo(["poseido", "mujer", "gordo", "viejita", "poseido", "mujer"][k], Vector2(-91.5 + (k % 3) * 1.8, 15.5 + (k / 3) * 3.0), ""); z.fantasma = true; z.mira = [Vector2.LEFT, Vector2.RIGHT, Vector2(0, 1), Vector2.LEFT, Vector2(-1, 1).normalized(), Vector2.LEFT][k]; l.append(z)
	await pasa(0.3); for k in 6: l[k].pega(99.0 if k < 4 else 0.4, [Vector2.RIGHT, Vector2.RIGHT, Vector2(1, -0.4).normalized(), Vector2(1, 0.5).normalized(), Vector2.RIGHT, Vector2.LEFT][k], k % 2 == 0 or k > 3, true)
	for f in 5: await pasa([0.12, 0.2, 0.35, 1.0, 1.0][f]); await foto("caida%d" % f)
	for k in 4: var z: IsoSPoseido = l[k]; ve("%d en el piso, quieto %s, cabeza %.2f cadera %.2f" % [k, z.trapo.quieto, z.trapo.p[IsoSTrapo.CABEZA].y, z.trapo.p[IsoSTrapo.CADERA].y], z.trapo.p[IsoSTrapo.CABEZA].y < 0.75 and z.trapo.p[IsoSTrapo.CADERA].y < 0.6)
	await pasa(1.5); await foto("caida5"); ve("los otros dos se levantaron", l[4].trapo == null and l[5].trapo == null)
## Va agachado por un camino, tirando una botella y agarrando a uno: tiene que poder salir sin que lo vean.
func pasar() -> void:
	await empieza(0); j.poseidos[6].tree_exiting.connect(func(): if fallas < 90: print("  perdió: ", j.poseidos.map(func(z): return [z.tipo, z.estado, z.pos])))
	j.tomero.agachado = true; await va([Vector2(-111.5, 12.0), Vector2(-109.8, 7.6), Vector2(-109.7, 7.6)], 25.0); ve("hay una botella", j.accion_texto() == "BOTELLA"); await foto("mesa"); j.boton("accion"); ve("la tiene", j.tomero.botellas == 1); var r: IsoSPoseido = j.poseidos[6]; var t := 0.0
	while is_instance_valid(r) and not (r.pos.x > -89.5 and r.pos.y > 10.5) and t < 60.0: await pasa(0.1); t += 0.1
	print("  esperó %.0f s, vistos %d" % [t, j.historia.vistos]); await va([Vector2(-99.5, 9.5), Vector2(-94.0, 7.6), Vector2(-91.7, 6.3)], 25.0); ve("agarra a la de la vidriera, vistos %d" % j.historia.vistos, j.accion_texto() == "MATAR"); await foto("vidriera"); j.boton("accion"); await pasa(2.2)
	await va([Vector2(-94.6, 6.6), Vector2(-95.2, 5.2), Vector2(-95.0, 2.8), Vector2(-92.9, 2.0)], 30.0); ve("en el mostrador, vistos %d" % j.historia.vistos, j.accion_texto() == "REVISAR"); await foto("adentro"); j.boton("accion"); await pasa(4.0); ve("tiene los cartuchos", j._hechos.has("c5RelojCartuchos"))
	await va([Vector2(-95.0, 2.8), Vector2(-95.2, 6.4)], 20.0); t = 0.0; while is_instance_valid(r) and not (r.pos.x < -90.0 and r.pos.y > 12.0) and t < 60.0: await pasa(0.1); t += 0.1
	print("  esperó %.0f s, vistos %d" % [t, j.historia.vistos]); await va([Vector2(-88.0, 7.6), Vector2(-81, 6.2)], 30.0); j.boton("botella"); j.controles.raton = j.en_pantalla(Vector3(-79.5, 0.15, 16.5)); await pasa(0.1); print("  tira a ", j.cae_en); j.larga_botella(false); await pasa(7.0)
	await va([Vector2(-72, 5.7), Vector2(-65.5, 5.5), Vector2(-63.6, 5.6)], 60.0); ve("llegó a la galería %s, vistos %d, vida %d" % [j.tomero.pos, j.historia.vistos, j.tomero.vida], j.accion_texto() == "SALIR"); j.boton("accion"); await pasa(3.0); ve("terminó", j.acaba >= 1.0); await foto("fin")
func va(l: Array, tope: float) -> void:
	var t := 0.0; for p in l: while j.tomero.pos.distance_to(p) > 0.5 and t < tope and j._muerto <= 0.0: j.historia.guia = p; await process_frame; t += 1.0 / 60.0
	j.historia.guia = null
## Los botones del teléfono: arrastrar desde BOTELLA y soltar la tira; volver al botón, no.
func dedos() -> void:
	await empieza(0); j.tomero.botellas = 3; _toca(9, Vector2(3, 3), true); _toca(9, Vector2(3, 3), false); await pasa(0.2); var b: Array = _boton("botella"); ve("está el botón", not b.is_empty()); var n: int = j.tomero.botellas; var p: Vector2 = b[1]
	_toca(1, p, true); await pasa(0.1); _lleva(1, p + Vector2(-70, -40)); await pasa(0.2); ve("apunta", j.apunta_botella and j.controles.bot_fue); await foto("dedos"); _lleva(1, p); await pasa(0.1); _toca(1, p, false); await pasa(0.5); ve("se arrepintió", j.tomero.botellas == n and not j.apunta_botella)
	_toca(1, p, true); await pasa(0.1); _lleva(1, p + Vector2(-70, -40)); await pasa(0.1); _toca(1, p + Vector2(-70, -40), false); await pasa(0.5); ve("la tiró", j.tomero.botellas == n - 1); await pasa(1.0)
	_toca(1, p, true); await pasa(0.1); _toca(1, p, false); await pasa(0.5); ve("un toque la tira para adelante", j.tomero.botellas == n - 2)
func _boton(q: String) -> Array: var l: Array = j.controles.botones().filter(func(b): return b[0] == q); return l[0] if l else []
func _toca(i: int, p: Vector2, si: bool) -> void: var e := InputEventScreenTouch.new(); e.index = i; e.position = p; e.pressed = si; Input.parse_input_event(e)
func _lleva(i: int, p: Vector2) -> void: var e := InputEventScreenDrag.new(); e.index = i; e.position = p; Input.parse_input_event(e)
## Cuánto tarda lo que se sumó, por cuadro.
func tarda() -> void:
	await empieza(0); pone(Vector2(-95, 15), Vector2.RIGHT); for z in j.poseidos: z.fantasma = false
	j.tomero.agachado = true; var a := Time.get_ticks_usec(); for k in 200: for z in j.poseidos: z.avanza(1.0 / 60.0)
	var b := Time.get_ticks_usec(); for k in 200: j._suelo._los_conos(1.0 / 60.0)
	print("  %d zombies: %.2f ms; conos: %.2f ms" % [j.poseidos.size(), (b - a) / 200000.0, (Time.get_ticks_usec() - b) / 200000.0])
## Para grabar: con --write-movie, a 30 por segundo.
func video() -> void:
	RenderingServer.render_loop_enabled = true; await empieza(1); j.hud._ayuda_t = 0.0; j.vista = 1; pone(Vector2(-95.0, 18.2), Vector2.RIGHT); await pasa(4.0)
	await empieza(0); j.vista = 1; pone(Vector2(-98.0, 9.2), Vector2.RIGHT); j.poseidos[6].pos = Vector2(-90, 14); j.poseidos[6]._paso_r = 3; j.tomero.agachado = true; await pasa(3.0)
	pone(Vector2(-91.6, 7.0), Vector2(0, -1)); j.poseidos[5].estado = "quieto"; j.poseidos[5].mira = Vector2(0, -1); j.poseidos[5].oyo = 0.0; await pasa(0.3); j.boton("accion"); await pasa(1.6)
	await empieza(2); j.vista = 1; pone(Vector2(-93.2, 17), Vector2.RIGHT); j.tomero.cartuchos = 60
	for k in 6: # tira solo al más cercano
		for w in 40: await process_frame; var z: Iso5Poseido = j._cercano(5.0); if z != null and j.tomero.estado == "libre" and j.tomero._espera <= 0.0 and j.tomero.cargada > 0 and j.mundo.corta(j.tomero.pos, z.pos) > 0.98: j.boton("tira"); break
		await pasa(0.45)
## El tiro se oye.
func tiro() -> void:
	await empieza(0); pone(Vector2(-114.5, 12.5), Vector2.LEFT); await pasa(1.5); j.tomero.dispara(); await pasa(0.15); await foto("tiro"); await pasa(0.8); var q: int = j.poseidos.filter(func(z): return z.vivo() and (z.estado != "quieto" or z.oyo > 0.3)).size(); ve("lo oyeron %d" % q, q >= 2)
## Lo que ven: aparece al entrar en la pantalla y se va solo.
func conos() -> void:
	await empieza(0); pone(Vector2(-100.0, 20.0), Vector2.RIGHT); j.tomero.agachado = true; await pasa(0.9); ve("se muestra", j._suelo._conos.any(func(c): return c.visible)); await foto("cono1"); await pasa(4.0); ve("ya no", not j._suelo._conos.any(func(c): return c.visible)); await foto("cono2")
## En el teléfono, pegado a uno que no lo vio, TIRAR es ATACAR.
func ataca() -> void:
	await empieza(0); _toca(9, Vector2(3, 3), true); _toca(9, Vector2(3, 3), false); var z: IsoSPoseido = j.poseidos[6]; solo(z); z.tarea = "nada"; z.pos = Vector2(-90, 18); z.casa = z.pos; z.mira = Vector2.RIGHT; z.estado = "quieto"; z.alerta = 0.0; z.oyo = 0.0; pone(Vector2(-94, 18), Vector2.RIGHT); j.tomero.agachado = true; await pasa(0.2)
	ve("de lejos dice TIRAR", _boton("tira")[3] == "TIRAR"); pone(Vector2(-91.2, 18), Vector2.RIGHT); await pasa(0.1); ve("pegado dice ATACAR", _boton("tira")[3] == "ATACAR" and _boton("accion").is_empty()); await foto("ataca"); var c: int = j.tomero.cargada; var p: Vector2 = _boton("tira")[1]
	_toca(1, p, true); await pasa(0.1); _toca(1, p, false); await pasa(0.3); ve("lo agarró", z.estado == "atrapado"); _toca(1, p, true); await pasa(0.05); _toca(1, p, false); await pasa(2.0); ve("lo mató sin tirar", not z.vivo() and j.tomero.cargada == c); await pasa(0.6)
	ve("vuelve a TIRAR", _boton("tira")[3] == "TIRAR"); _toca(1, p, true); await pasa(0.1); _toca(1, p, false); await pasa(0.3); ve("y tira", j.tomero.cargada < c)
