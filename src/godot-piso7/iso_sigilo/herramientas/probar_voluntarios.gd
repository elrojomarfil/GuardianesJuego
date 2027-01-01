extends SceneTree
# Lo que deciden solos los voluntarios, en la calle del Cap. 5: godot --path . --fixed-fps 60 -s iso_sigilo/herramientas/probar_voluntarios.gd -- caso [carpeta]
# Casos: todo, callados, pelea, ayuda, entre_ellos, balas, linea, vigila, guardia, cuesta, fotos
var j: Node
var dir := "/tmp/f"
var fallas := 0
var dichas := {}
func _init() -> void:
	var a := OS.get_cmdline_user_args(); if a.size() > 1: dir = a[1]
	RenderingServer.render_loop_enabled = false; seed(int(OS.get_environment("SEMILLA")) if OS.get_environment("SEMILLA") else 7); j = load("res://iso_cap5/juego.tscn").instantiate(); root.add_child(j); if j.get_script() == null or not "titulo" in j: print("FALLA: no compila"); quit(1); return
	await pasa(0.5); for c in (["callados", "pelea", "ayuda", "entre_ellos", "balas", "linea", "vigila", "guardia"] if a[0] == "todo" else [a[0]]): print(c); await call(c)
	print(a[0], ": ", "BIEN" if fallas == 0 else "%d FALLAS" % fallas); quit(1 if fallas else 0)
func ve(que: String, bien: bool) -> void: print("  ", "ok   " if bien else "FALLA ", que); if not bien: fallas += 1
func pasa(s: float) -> void:
	for i in int(s * 60.0):
		await process_frame
		if j.historia: for o in j.historia.amigos: if o is IsoSVoluntario and o.dicho_t > 0.0: dichas[o.dicho] = true
func foto(n: String) -> void:
	if DisplayServer.get_name() == "headless": return
	RenderingServer.render_loop_enabled = true; for i in 3: await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s/%s.png" % [dir, n]); RenderingServer.render_loop_enabled = false
func ellos() -> Array: return j.historia.amigos.filter(func(o): return o is IsoSVoluntario)
func uno(q: String) -> IsoSVoluntario: return ellos().filter(func(o): return o.quien == q)[0]
## En la cuadra de la galería, con los que haga falta y ninguno más. Nadie toca nada: Tomero está quieto y no lo lastiman.
func lugar(x := -100.0, fuera := 6.0) -> Vector2:
	j.titulo = 0.0; j._arranco = false; j.empieza_en(1); for z in j.poseidos.duplicate(): z.queue_free()
	j.poseidos.clear(); j._hechos.sigilo = true; for s in j.historia.SALEN: j._hechos[s[0]] = true
	var p: Vector2 = j.mundo.saca(j.mundo.alem(x, fuera), 0.35); j.tomero.pos = p; j.tomero.agachado = false; j.tomero.minimo = 1; j.historia.va = 1
	for o in ellos(): o.planta(j.mundo.saca(p + o.lugar, 0.35)); o.sigue = true; o.tiros = 0; o.bajas = 0
	j.hud._dice = []; dichas.clear(); await pasa(1.5); return p
func zombie(p: Vector2, viene := true, tipo := "poseido") -> IsoSPoseido:
	var z: IsoSPoseido = j.nuevo(tipo, p, "prueba"); if viene: z.viene()
	return z
func tiros() -> int: return ellos().reduce(func(n, o): return n + o.tiros, 0)
func vivos() -> int: return j.poseidos.filter(func(z): return z.vivo()).size()

## Con Tomero agachado y uno que no se enteró: ni un tiro. Si además viene uno despierto, van a mano.
func callados() -> void:
	var p := await lugar(); j.tomero.agachado = true; var d := zombie(p + Vector2(9, 0), false); d.fantasma = true; await pasa(6.0); ve("no tiran al que no los vio", tiros() == 0 and d.vivo()); ve("se agachan con él", ellos().all(func(o): return o.ahora.begins_with("agachado"))); await foto("v-callados")
	var z := zombie(p + Vector2(-7, 1)); await pasa(9.0); ve("al que viene lo bajan a mano (%d tiros)" % tiros(), tiros() == 0 and not z.vivo())
func pelea() -> void:
	var p := await lugar(); for k in 5: zombie(p + Vector2(11 + k, -3 + k * 1.5), true, ["poseido", "mujer", "gordo", "poseido", "viejita"][k])
	await pasa(2.5); await foto("v-pelea-1"); var a := {}; for o in ellos(): if o._presa: a[o._presa] = true
	ve("se reparten los blancos (%d)" % a.size(), a.size() >= 2); await pasa(2.0); await foto("v-pelea-2"); for i in 25: if vivos() > 0: await pasa(1.0)
	ve("tiran los cuatro", ellos().all(func(o): return o.tiros > 0)); ve("los bajan a todos", vivos() == 0); for o in ellos(): print("    ", o.quien, ": tiros ", o.tiros, ", bajas ", o.bajas)
	await pasa(2.0); print("    dijeron: ", ", ".join(PackedStringArray(dichas.keys())))
## Tienen agarrado a Tomero y él no hace nada: van a sacárselo.
func ayuda() -> void:
	var p := await lugar(); j.tomero.vida = 6; var z := zombie(p + Vector2(0.8, 0)); z.vida = 40.0; j.tomero.lo_agarra(z); var s := 0.0; await pasa(0.7); await foto("v-ayuda-1"); while j.tomero.estado == "agarrado" and s < 8.0: await pasa(0.1); s += 0.1
	ve("se lo sacan de encima en %.1f s" % (s + 0.7), j.tomero.estado != "agarrado"); await foto("v-ayuda-2")
func entre_ellos() -> void:
	var p := await lugar(); var v := uno("pibe"); var z := zombie(v.pos + Vector2(-0.8, 0)); z.vida = 40.0; z.blanco = v; v._por = z; v.estado = "agarrado"; v.t = 0.0; z.agarra(); var s := 0.0; await pasa(0.5); await foto("v-entre-1"); while v.estado == "agarrado" and s < 8.0: await pasa(0.1); s += 0.1
	ve("lo ayudan antes de que se suelte solo (%.1f s)" % (s + 0.5), v.estado != "agarrado" and s + 0.5 < IsoSAjustes.V_ZAFA - 0.2); await pasa(0.5); ve("el zombie lo soltó", z.estado != "agarra")
	v._por = z; v.estado = "agarrado"; z.estado = "agarra"; z.blanco = v; v.planta(p); await pasa(0.3); ve("si la escena lo mueve, no queda agarrado al aire", z.estado != "agarra")
## Sin balas pelean a mano; con pocas, revisan a los caídos y le alcanzan cartuchos a Tomero.
func balas() -> void:
	var p := await lugar(); for o in ellos(): o.cargadas = 0; o.reserva = 0
	var z := zombie(p + Vector2(6, 0)); for i in 14: if z.vivo(): await pasa(1.0)
	ve("sin balas, a los golpes", not z.vivo() and tiros() == 0); j.tomero.cartuchos = 2
	for k in 5: var c := zombie(p + Vector2(3 + k * 0.7, 1), true); c.vida = 0.1; c.pega(1.0, Vector2.RIGHT)
	await pasa(25.0); var b := 0; for o in ellos(): b += o.balas()
	ve("revisan a los caídos: %d balas, y Tomero tiene %d cartuchos" % [b, j.tomero.cartuchos], b > 0 or j.tomero.cartuchos > 2)
	uno("pibe").cargadas = 1; uno("pibe").reserva = 8; zombie(p + Vector2(10, 0)); await pasa(7.0); ve("carga solo", uno("pibe").reserva < 8)
## Con Tomero en el medio nadie tira.
func linea() -> void:
	var p := await lugar(); var s := uno("soldado"); for o in ellos(): if o != s: o.sigue = false; o.planta(j.mundo.alem(-150, 6))
	s.planta(p + Vector2(-3, 0)); s._elige_lugar = 99.0; var z := zombie(p + Vector2(6, 0)); z.fantasma = true; z.vida = 99.0; var mal := 0; var n := 0; var antes := 0
	for i in 600:
		z.pos = p + Vector2(6, 0); await process_frame
		if s.tiros > antes: antes = s.tiros; n += 1; if Geometry2D.get_closest_point_to_segment(j.tomero.pos, s.pos, s.pos + (z.pos - s.pos) + s.pos.direction_to(z.pos)).distance_to(j.tomero.pos) < 0.35: mal += 1
	ve("ningún tiro pasa por Tomero (%d tiros)" % n, mal == 0); ve("se corre y encuentra de dónde tirar", n > 0)
func vigila() -> void:
	await lugar(); await pasa(6.0); var l := ellos().map(func(o): return snappedf(o.mira.angle(), 0.1)); var d := 0.0; for a in l: for b in l: d = maxf(d, absf(angle_difference(a, b)))
	ve("parados, miran para lados distintos (%.1f rad)" % d, d > 1.2); await foto("v-vigila")
	zombie(j.tomero.pos + Vector2(-7, 0)); j.tomero.mira = Vector2.RIGHT; await pasa(4.0); print("    dijeron: ", ", ".join(PackedStringArray(dichas.keys())))
## La escena de la esquina: se quedan frenando a la horda.
func guardia() -> void:
	j.titulo = 0.0; j.empieza_en(3); await pasa(0.5); j.historia._esquina(); for i in 30: if j.historia.va != 4 or j._negro > 0.1: await pasa(0.5)
	j.hud._dice = []; await pasa(5.0); await foto("v-guardia"); ve("se quedan peleando (%d tiros)" % tiros(), j.historia.va == 4 and tiros() > 0)
## Cuánto cuesta que decidan, con doce zombies encima: milisegundos por cuadro, entre los cuatro.
func cuesta() -> void:
	var p := await lugar(); for k in 12: zombie(p + Vector2.from_angle(k * 0.5) * 9.0).vida = 500.0
	var us := 0; var peor := 0; for i in 600:
		await process_frame; var a := Time.get_ticks_usec(); for o in ellos(): o.avanza(1.0 / 60.0)
		us += Time.get_ticks_usec() - a; peor = maxi(peor, Time.get_ticks_usec() - a)
	print("    promedio %.2f ms, el peor %.2f ms" % [us / 600000.0, peor / 1000.0])
## Las armas de cerca, para mirarlas.
func fotos() -> void:
	j.vista = 2; var p := await lugar(-96, 5.0); await pasa(1.5); await foto("f-quietos"); zombie(p + Vector2(7, -1)).vida = 60.0; zombie(p + Vector2(8, 2)).vida = 60.0; for k in 4: await pasa(1.1); await foto("f-%d" % k)
