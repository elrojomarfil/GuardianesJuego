extends SceneTree
# Juega sola, con teclas y mouse de verdad: godot --path . --fixed-fps 60 -s iso_cap7/herramientas/probar.gd -- caso [carpeta] [-v]     casos: josefa, drones, voluntarios, muere, tomero, quinto, iglesia, casa, sigilo, sigilo_iglesia, menu
var j: Node
var dir := "/tmp/f"
var abajo := {}
var reloj := 0.0
var fallas := 0
var ult := 0

var r: Node ## la raíz: el menú y la parte que se juega
var P: Node3D: ## con quién se juega
	get: return j.get("josefa") if r.parte == "josefa" else j.get("tomero")
func _init() -> void:
	var a := OS.get_cmdline_user_args(); if a.size() > 1 and a[1] != "-v": dir = a[1]
	RenderingServer.render_loop_enabled = false; seed(int(OS.get_environment("SEMILLA")) if OS.get_environment("SEMILLA") else 7); r = load("res://iso_cap7/juego.tscn").instantiate(); root.add_child(r); _corre.call_deferred(a[0])
func _corre(caso: String) -> void: print("  empieza"); await process_frame; print("  sigue"); await call(caso); print(caso, ": ", "BIEN" if fallas == 0 else "%d FALLAS" % fallas); quit()
## Abre una parte, desde el menú, con el teclado.
func parte(cual: String, desde: int) -> void:
	var k: int = range(r.DESDE.size()).filter(func(i): return r.DESDE[i][1] == cual and r.DESDE[i][2] == desde)[0]; await pasa(0.2); while r.elegido != k: await toque(KEY_DOWN)
	print("  elegido"); await toque(KEY_E); print("  abre"); await _lista()
func _lista() -> void:
	for i in 1200: if r.j != null and r._cartel == "" and "historia" in r.j and r.j.historia: break
	else: await process_frame
	while r.j == null or r._cartel != "": await process_frame
	j = r.j; await pasa(0.3)
func ve(que: String, bien: bool) -> void: print("  ", "ok   " if bien else "FALLA ", que); if not bien: fallas += 1
func pasa(s: float) -> void:
	var n := int(s * (30.0 if "video" in OS.get_cmdline_user_args() else 60.0)); for i in n: await process_frame
func tecla(k: int, si: bool) -> void:
	if abajo.get(k, false) == si: return
	abajo[k] = si; var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.unicode = k if k >= KEY_A and k <= KEY_Z and si else 0; e.pressed = si; Input.parse_input_event(e)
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
		var d: Vector2 = p - P.pos; if d.length() < cerca: suelta(); return true
		d = j.mundo.camino(P.pos, p, self) - P.pos
		var s := Vector2(Vector3(d.x, 0, d.y).dot(j.cam.basis.x), -Vector3(d.x, 0, d.y).dot(j.cam.basis.y) * 1.0).normalized(); tecla(KEY_D, s.x > 0.38); tecla(KEY_A, s.x < -0.38); tecla(KEY_S, s.y > 0.38); tecla(KEY_W, s.y < -0.38); tecla(KEY_SHIFT, ritmo == KEY_SHIFT); tecla(KEY_CTRL, ritmo == KEY_CTRL)
		if j.hud.hablando() and i % 60 == 0: toque(KEY_E)
		if P.estado == "agarrado" and i % 8 == 0: toque(KEY_SPACE)
		if "-v" in OS.get_cmdline_user_args() and i % 300 == 299: print("      va por ", P.pos, " a ", p, " ", P.estado, " ", P.apunta, " camino ", d, " quieta ", j.historia.quieta(), " despiertos ", j.historia._despiertos(12.0))
		await process_frame
	suelta(); print("    no llegó a ", p, ", quedó en ", P.pos); return false
func _process(_d: float) -> bool:
	if j and is_instance_valid(j) and P and P.vida != ult: ult = P.vida; if "-v" in OS.get_cmdline_user_args(): print("    vida ", ult, " en ", P.pos, " ", P.estado)
	return false
func nada() -> void: for i in 10: if j.hud.hablando(): await toque(KEY_E); await pasa(0.3)
func apunta_y_tira(z) -> void:
	mueve_raton(j.en_pantalla(z.position + Vector3(0, 0.0 if z.tipo == "dron" else 1.1, 0))); if not abajo.get("der", false): abajo["der"] = true; clic(MOUSE_BUTTON_RIGHT, true)
	await pasa(1.0 if torpe else 0.45)
	if is_instance_valid(z) and z.vivo(): mueve_raton(j.en_pantalla(z.position + Vector3(0, 0.0 if z.tipo == "dron" else 1.1, 0)) + (Vector2(randf_range(-55, 55), randf_range(-55, 55)) if torpe else Vector2.ZERO)); await pasa(0.05); clic(MOUSE_BUTTON_LEFT, true); await pasa(0.03); clic(MOUSE_BUTTON_LEFT, false)
func baja() -> void: if abajo.get("der", false): clic(MOUSE_BUTTON_RIGHT, false); abajo["der"] = false; await pasa(0.1)
var tiros := 0
var torpe := false ## tarda más y le erra
## Pelea con lo que tenga despierto cerca, con el mouse, hasta que no quede nada o pase el tope.
func pelea_cerca(r := 9.0, tope := 40) -> void:
	for n in tope:
		if P.vida <= 0 or j._muerto > 0.0: return
		if j.hud.hablando(): await toque(KEY_E)
		if P.estado == "agarrado":
			for i in 14: if P.estado == "agarrado": await toque(KEY_SPACE)
			continue
		var z = null; var m := r
		for q in j.poseidos: if q.vivo() and not q.estado in ["quieto", "piso", "escucha", "se_va"] and j.mundo.corta(P.pos, q.pos) > 0.98: var l: float = q.pos.distance_to(P.pos); if l < m: m = l; z = q
		if z == null: await baja(); if not j.poseidos.any(func(q): return q.vivo() and not q.manso() and q.pos.distance_to(P.pos) < r): return
		if z == null: await pasa(0.4); continue
		if _balas() == 0 or m < 1.3 and randf() < 0.6:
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
		if habla and i % 40 == 20 and (j.hud.foto_que.is_valid() or ("menu" in j.hud and j.hud.menu)): toque(KEY_E)
		await process_frame
	return false
func usa(que: String, p: Vector2, tope := 25.0) -> bool:
	await ir(p, KEY_SHIFT, 0.7, tope); await pasa(0.1); if j.accion_texto() != que: ve("botón %s (dice '%s', va %d, en %s)" % [que, j.accion_texto(), j.historia.va, P.pos], false); return false
	await toque(KEY_E); return true
func empieza(n: int) -> void: j.empieza_en(n); await pasa(1.2)

# ---------- los casos ----------
func hecho(k: String) -> bool: return j._hechos.has(k)
func josefa() -> void:
	await parte("josefa", 0); await pasa(5.6); await foto("j01-necochea"); var T := 0
	for i in 40:
		if j.historia.va > 0: break
		await pelea_cerca(5.0, 6); await ir(Vector2(minf(P.pos.x + 9.0, -6.0), -122.0), KEY_SHIFT, 1.0, 5.0)
	ve("llega a la esquina con vida", j.historia.va == 1 and P.vida > 0); ve("salieron los de atrás", hecho("detras")); await pasa(4.0); await foto("j02-llegan"); await espera(func(): return hecho("bajaron"), 14.0); await pasa(1.6); await foto("j03-bajan")
	ve("se encuentran", await espera(func(): return hecho("c7Voluntaria"), 16.0, false)); await pasa(1.2); await foto("j04-hablan"); ve("suben y arrancan", await espera(func(): return j.historia.va == 2, 30.0)); ve("nadie quedó afuera", not P.visible and not j.historia.espe.visible); await pasa(2.6); await foto("j05-andan")
	ve("el vidrio", await espera(func(): return j.vidrio.t > 0.0, 8.0)); await pasa(7.5); await foto("j06-vidrio"); await pasa(2.6); await foto("j07-sol"); await espera(func(): return j.historia.va == 3, 8.0); await pasa(2.4); await foto("j08-drones"); await pasa(1.4); await foto("j09-ataque")
	ve("Espe le reclama", await espera(func(): return hecho("c7Baja"), 14.0, false)); await pasa(0.8); await foto("j10-ya-vengo"); ve("Josefa baja", await espera(func(): return j.historia.va == 4, 14.0)); await _drones()
## Josefa se queda quieta y mira: lo que hacen los cuatro solos contra los drones.
func voluntarios() -> void:
	await parte("josefa", 4); var A: Array = j.historia.ellos.values(); ve("los cuatro con su arma", A.size() == 4 and A.all(func(a): return a.balas() > 10 and a._m.keys().any(func(n): return a._es_fuego(n) and a._m[n].visible)))
	var antes := {}; var quietas := 0; var andan := 0; var cargaron := 0; var s := 0.0; var muertos := 0; P.balas38 = 0; P.tambor = 2; var fotos := 0; await pasa(1.0); j.historia.ellos.pibe.dice("vienen", true); await pasa(0.1); ve("habla", j.historia.ellos.pibe.dicho_t > 0.0); await foto("v0")
	while j.historia.va == 4 and s < 80.0:
		await process_frame; s += 1.0 / 60.0; P.vida = Iso6Ajustes.VIDAS
		for a in A:
			var pie: Vector3 = a.esq.get_bone_global_pose(a.esq.get_bone_count() - 1).origin; if antes.has(a) and a.estado == "libre":
				var v: float = a.pos.distance_to(antes[a][0]) * 60.0; if v > 0.8: andan += 1; if pie.distance_to(antes[a][1]) < 0.15 * v / 60.0 and a.ap.current_animation in ["quieto", "quietof", "apunta"]: quietas += 1
			if a.estado == "recarga" and a.t < 0.02: cargaron += 1
			antes[a] = [a.pos, pie]
			if fotos < 6 and (a.estado == "tira" and a.t > 0.02 and a.t < 0.04 and int(s * 60.0) % 5 == 0 or a.dicho_t > 1.0 and fotos % 2 == 1): fotos += 1; await foto("v%d" % fotos)
	for a in A: print("    ", a.quien, " tiros ", a.tiros, " bajas ", a.bajas, " se corrió ", a.corridas, " le quedan ", a.balas())
	ve("voltean a todos ellos solos (%.0f s)" % s, j.historia.va == 5); ve("tiraron los cuatro", A.all(func(a): return a.tiros > 0)); ve("cargan", cargaron > 0)
	ve("la voluntaria le lleva balas a Josefa (%d)" % P.balas38, P.balas38 > 0); ve("nadie se desliza con los pies quietos (%d de %d)" % [quietas, andan], quietas < andan * 0.05 + 5)
func drones() -> void: await parte("josefa", 4); await _drones()
func _drones() -> void:
	var balas: int = P.tambor + P.balas38; var de := reloj; var n := 0; await pasa(2.2); await foto("j11-pelea")
	while j.historia.va == 4 and n < 90: await pelea_cerca(11.0, 1); await pasa(0.25); n += 1; if n == 9: await foto("j12-pelea"); if P.vida <= 2 and P.botiquin > 0: await toque(KEY_C)
	print("    vida ", P.vida, ", balas ", P.tambor + P.balas38, " de ", balas, ", vueltas ", n); ve("bajan todos los drones", j.historia.va == 5); if j.historia.va != 5: return
	await baja(); await pasa(1.6); await foto("j13-luz"); await pasa(2.6); await foto("j14-luz"); await pasa(1.7); await foto("j15-luz"); await pasa(1.6); await foto("j16-luz"); ve("la llama", hecho("c7Luz")); ve("Josefa ya no está", await espera(func(): return not P.visible, 8.0)); await pasa(1.4); await foto("j17-linterna"); ve("la linterna quedó prendida", j.historia.linterna.visible)
	ve("Espe la levanta", await espera(func(): return j.historia._mano.visible, 14.0)); await pasa(1.0); await foto("j18-espe"); ve("se van en el de atrás", await espera(func(): return j.historia.autos.l[1].v > 3.0, 25.0)); await pasa(0.8); await foto("j19-se-van"); ve("termina", await espera(func(): return r.parte == "tomero" or r._cartel == "UN RATO ANTES", 14.0))
func muere() -> void:
	await parte("josefa", 4); await pasa(1.5); P._hiere(9); ve("la alcanzan", P.estado == "muerto"); await pasa(5.0); ve("vuelve a la pelea, entera", P.vida == 6 and j.historia.va == 4 and P.estado == "libre" and P.visible); ve("los autos y los voluntarios siguen ahí", j.historia.autos.l[1].n.visible and j.historia.ellos.soldado.visible)
	await toque(KEY_ESCAPE); await pasa(0.5); ve("ESC vuelve al menú", r.menu and r.j == null)

func _balas() -> int: return P.quedan() + P.sueltas() if r.parte == "josefa" else P.balas if P.con_fal else P.cargada + P.cartuchos
## Va hasta ahí peleando con lo que aparezca, hasta que pase algo.
func avanza_a(p: Vector2, listo: Callable, vueltas := 40, paso := 9.0) -> bool:
	for i in vueltas:
		if listo.call(): return true
		if j._muerto > 0.0: ve("sigue vivo (va %d, en %s)" % [j.historia.va, P.pos], false); return false
		if j.hud.hablando(): await toque(KEY_E); await pasa(0.2)
		await pelea_cerca(8.0, 8); if listo.call(): return true
		if j.historia.quieta(): await pasa(0.4); continue
		if j.historia.clara.pos.distance_to(P.pos) > 8.0: await pasa(0.8)
		var d: Vector2 = p - P.pos; await ir(P.pos + d.limit_length(paso), 0, 1.0, 7.0)
	return listo.call()
func _estado() -> void: print("    va %d en %s, vida %d, clara %d, cartuchos %d, balas %d" % [j.historia.va, P.pos.round(), P.vida, j.historia.clara.vida, P.cartuchos + P.cargada, P.balas])
func tomero() -> void:
	await parte("tomero", 0); await pasa(1.0); await foto("t01-garibaldi"); await avanza_a(j.mundo.alem(-60, 2.0), func(): return P.pos.x > -62.0); ve("Clara habla", hecho("c7Lento")); _estado()
	await avanza_a(j.mundo.alem(-14, 3.0), func(): return hecho("rodeado") or P.pos.x > -15.0); await pasa(0.8); await foto("t02-rodeado"); if not hecho("rodeado"): print("    ", P.pos, " perro ", j.perro.pos, " ", P.estado, " habla ", j.hud.hablando(), " corta ", j.mundo.corta(P.pos, j.perro.pos, 2.0), " cerca ", j.poseidos.filter(func(z): return z.vivo() and z.pos.distance_to(P.pos) < 10.0).map(func(z): return z.estado + z.grupo)); ve("lo ve rodeado", hecho("rodeado")); await espera(func(): return not j.historia.quieta(), 6.0)
	await avanza_a(j.mundo.alem(-8, 5.0), func(): return hecho("c5Perro"), 60); await pasa(1.2); await foto("t03-perro"); ve("lo rescatan", hecho("c5Perro")); ve("la tarjeta del nombre", await espera(func(): return j.hud.nombra.is_valid(), 14.0)); await pasa(0.4); await foto("t04-nombre")
	for k in [KEY_L, KEY_O, KEY_L, KEY_O]: await toque(k)
	await toque(KEY_ENTER); await pasa(1.0); ve("se llama Lolo (%s)" % j.historia.perro_se_llama(), j.historia.perro_se_llama() == "Lolo" and hecho("perro")); await foto("t05-lolo"); _estado()
	await avanza_a(j.mundo.alem(76, 3.0), func(): return hecho("grune"), 30); await pasa(0.5); await foto("t06-grune"); ve("gruñe antes de que vengan", hecho("grune")); ve("llegan a España", await avanza_a(j.mundo.alem(77, 3.0), func(): return j.parte == "espana", 60)); _estado(); ve("el perro sigue con su nombre", j.historia.perro_se_llama() == "Lolo" and P.vida > 0)
func quinto() -> void:
	await parte("tomero", 10); await avanza_a(Vector2(-2, 88), func(): return hecho("c7Quinto")); await pasa(0.8); await foto("q01-quinto"); ve("Es acá", hecho("c7Quinto")); await espera(func(): return j.historia.va == 11, 12.0)
	var n := 0; while j.historia.va == 11 and n < 90: await pelea_cerca(12.0, 1); await pasa(0.15); n += 1; if n == 14: await foto("q02-horda")
	_estado(); ve("suenan las campanas", j.historia.va == 12); await pasa(5.0); await foto("q03-campanas"); n = 0
	while not hecho("c7Campanas") and n < 60: await pelea_cerca(5.0, 1); await pasa(0.4); n += 1
	ve("se fueron", hecho("c7Campanas")); await pasa(0.8); await foto("q04-hablan"); await espera(func(): return not j.historia.quieta(), 14.0); await avanza_a(Vector2(1, 60), func(): return P.pos.y < 62.0); await foto("q05-amanece")
	ve("llegan a San Francisco", await avanza_a(Vector2(1, 36), func(): return j.historia.va == 13)); await pasa(1.6); await foto("q06-frente"); await avanza_a(Vector2(-20, -150.5), func(): return P.pos.distance_to(Vector2(-20, -150.5)) < 1.5); await foto("q07-puerta"); _estado()
	await usa("ENTRAR", Vector2(-23.0, -150.5)); ve("entran", await espera(func(): return j.parte == "hospital", 6.0)); _estado()
func iglesia() -> void:
	await parte("tomero", 20); await pasa(2.0); await foto("i01-entran"); await avanza_a(Vector2(42, 18), func(): return P.pos.x < 44.0); await foto("i02-nave"); await avanza_a(Vector2(30, 15.5), func(): return hecho("c7Padre"), 60, 5.0); await pasa(0.6); await foto("i03-padre"); ve("¿Padre?", hecho("c7Padre")); _estado()
	await pasa(4.6); await foto("i04-se-para"); ve("se levanta", await espera(func(): return j.historia.va == 21, 10.0)); await pasa(0.8); await foto("i05-fraile"); ve("lo bajan", await avanza_a(Vector2(27, 16), func(): return j.historia.va == 22, 40, 2.0)); _estado()
	await pelea_cerca(9.0, 10); await usa("REVISAR", Vector2(23.2, 17.4)); await pasa(1.8); await foto("i06-pistola"); ve("la pistola", hecho("c7Pistola")); await nada(); await usa("MIRAR", Vector2(10.2, 24.8)); await pasa(1.2); await foto("i07-sol"); await toque(KEY_E); await pasa(0.8); ve("estuvo acá", hecho("c7Sol")); await foto("i08-estuvo")
	ve("vuelven", await espera(func(): return j.historia.va == 24, 14.0)); await pasa(1.8); await foto("i09-vuelven"); for i in 8: if j.parte == "hospital" and j._muerto <= 0.0 and not j.historia.quieta(): await pelea_cerca(3.0, 3); await usa("SALIR", Vector2(13.9, 27.0), 6.0)
	ve("salen a la calle", await espera(func(): return j.parte == "espana", 8.0)); _estado()
func casa() -> void:
	await parte("tomero", 30); await pasa(3.4); await foto("c01-salen"); await pasa(1.4); await foto("c02-luz"); await pasa(2.0); await foto("c03-luz"); ve("los corren", await espera(func(): return j.historia.va == 32, 12.0)); await ir(Vector2(-86, -129.5), KEY_SHIFT, 1.0, 9.0); await foto("c04-rodean"); var n := 0
	while j.historia.va == 32 and n < 90 and j._muerto <= 0.0: await pelea_cerca(8.0, 1); await pasa(0.2); n += 1
	_estado(); ve("les abren", j.historia.va == 33); await pasa(0.6); await foto("c05-abren"); for i in 6: if j.historia.va == 33: await pelea_cerca(2.5, 2); if j.historia.va == 33 and not j.historia.quieta(): await usa("ENTRAR", Vector2(-91.0, -133.1), 8.0)
	ve("entran", await espera(func(): return j.historia.va == 34, 6.0)); await pasa(1.6); await foto("c06-casa"); ve("hablan", await espera(func(): return hecho("c7Casa"), 6.0, false)); await pasa(1.2); await foto("c07-casa"); ve("termina la muestra", await espera(func(): return r.menu and r._al_final, 40.0)); await pasa(0.4); await foto("c08-final"); await pasa(1.6); await toque(KEY_E); await pasa(0.3); ve("vuelve al menú", r.menu and not r._al_final); await foto("c09-menu")
func dedo(i: int, p: Vector2, si: bool) -> void: var e := InputEventScreenTouch.new(); e.index = i; e.position = p; e.pressed = si; Input.parse_input_event(e)
func corre_dedo(i: int, p: Vector2) -> void: var e := InputEventScreenDrag.new(); e.index = i; e.position = p; Input.parse_input_event(e)
## Clara muere, Tomero muere: en cada parte se vuelve donde guardó, con todos.
func muere_tomero() -> void:
	for k in [0, 10, 20, 30]:
		await parte("tomero", k); await espera(func(): return not j.historia.quieta(), 14.0); j.historia._cuida(false) if j.historia.has_method("_cuida") else null; P.minimo = 0; P._hiere(99); ve("%d: muere" % k, P.estado == "muerto"); await pasa(6.0); ve("%d: vuelve entero (va %d, %s, vida %d)" % [k, j.historia.va, P.estado, P.vida], P.vida == 6 and P.estado != "muerto" and j._muerto == 0.0 and j.historia.clara.visible and j.historia.clara.pos.distance_to(P.pos) < 8.0 and (k == 0 or j.perro.visible)); await toque(KEY_ESCAPE); await pasa(0.4); ve("%d: ESC al menú" % k, r.menu and r.j == null)
## En el teléfono: se elige con el dedo, se camina con la palanca, se dispara y se nombra al perro.
func dedos() -> void:
	await pasa(0.3); await foto("d-menu"); var q: Vector2 = r._caja(2).get_center(); dedo(0, q, true); dedo(0, q, false); await _lista(); await pasa(1.0); ve("abre con el dedo", r.parte == "tomero"); dedo(0, Vector2(700, 60), true); dedo(0, Vector2(700, 60), false); await pasa(0.3)
	var c: Vector2 = j.controles.lugar_palanca(); var p: Vector2 = P.pos; dedo(1, c, true); corre_dedo(1, c + Vector2(90, 50)); await pasa(0.8); ve("camina", p.distance_to(P.pos) > 0.8); dedo(1, c, false); await foto("d-camina"); var aca: Vector2 = j.controles.lugar_tiro(); var k: int = P.cargada; dedo(5, aca, true); await pasa(0.6); dedo(5, aca, false); await pasa(0.3); ve("tira", P.cargada == k - 1)
	j.hud.nombrar(j.historia._con_nombre); await pasa(0.2); await foto("d-nombre"); for s in ["T", "O", "B", "Y", "LISTO"]: for t in j.hud._teclas(): if t[1] == s: dedo(3, t[0].get_center(), true); dedo(3, t[0].get_center(), false); await pasa(0.1); break
	ve("el nombre con los dedos: " + j.historia.perro_se_llama(), j.historia.perro_se_llama() == "Toby")
## Al irse Espe sigue sola la parte de Tomero.
func sigue() -> void: await parte("josefa", 4); r._termino({}); await pasa(1.0); ve("UN RATO ANTES", r._cartel == "UN RATO ANTES"); await foto("s-antes"); await _lista(); ve("sigue con Tomero", r.parte == "tomero" and j.historia.va == 0)
## El sigilo por Garibaldi: agachado pasa al lado de los dos que comen, a uno de los que rodean al perro lo agarra por la espalda, y Clara no lo delata.
func sigilo() -> void:
	await parte("tomero", 0); await pasa(1.0); var A: Iso5Mundo = j.mundo; var dormidos := func() -> int: return j.poseidos.filter(func(z): return z.vivo() and z.sabe).size()
	ve("cada uno en lo suyo", j.poseidos.any(func(z): return z.vivo() and z.tarea == "come") and j.poseidos.any(func(z): return z.tarea == "golpea")); ve("se juega con sigilo", j.hay_sigilo())
	P.pos = A.saca(A.alem(-52.0, -2.0), 0.3); j.historia.clara.planta(A.saca(A.alem(-54.0, -2.0), 0.3)); tecla(KEY_C, true); await pasa(0.1); tecla(KEY_C, false); await pasa(1.4); ve("Tomero agachado", P.agachado); ve("Clara también", j.historia.clara._bajo); await foto("g01-comen")
	await ir(A.alem(-30.0, -3.0), 0, 1.0, 40.0); await pasa(0.3); await foto("g02-paso"); ve("pasó sin que lo vean (%d lo vieron)" % dormidos.call(), dormidos.call() == 0); ve("Clara lo sigue", j.historia.clara.pos.distance_to(P.pos) < 6.0)
	var l: Array = j.poseidos.filter(func(z): return z.estado == "acosa"); ve("seis rodean al perro", l.size() == 6); await pasa(1.0); var z = l[0]; for q in l: if q.pos.x - q.mira.x < z.pos.x - z.mira.x and j.mundo.saca(q.pos - q.mira * 0.8, 0.3).distance_to(q.pos - q.mira * 0.8) < 0.1: z = q
	P.pos = z.pos - z.mira * 1.4; await espera(func(): return hecho("rodeado") and not j.historia.quieta(), 6.0); P.pos = z.pos - z.mira * 0.95; P.mira = z.mira; await pasa(0.15); await foto("g03-ronda"); ve("dice MATAR (%s)" % j.accion_texto(), j.accion_texto() == "MATAR"); await toque(KEY_E); await pasa(0.9); await foto("g04-lo-agarra"); await pasa(1.6); ve("cae uno de la ronda", l.any(func(q): return not q.vivo())); ve("los otros siguen con el perro (%d)" % l.filter(func(q): return q.estado == "acosa").size(), l.filter(func(q): return q.estado == "acosa").size() >= 3)
	await pasa(0.2); clic(MOUSE_BUTTON_LEFT, false); j.ruido(P.pos, 30.0, 2.0); await pasa(1.4); ve("un ruido fuerte los despierta", l.filter(func(q): return q.vivo() and q.estado == "acosa").size() <= 3); await foto("g05-despiertan")
## Lo mismo adentro de la basílica, y las campanas con uno en el piso.
func sigilo_iglesia() -> void:
	await parte("tomero", 20); await pasa(1.0); tecla(KEY_C, true); await pasa(0.1); tecla(KEY_C, false); await pasa(0.6); ve("sigilo adentro", j.hay_sigilo() and P.agachado); P.pos = Vector2(48.6, 14.6); await pasa(0.8); await foto("g11-nave"); ve("hay luz de velas (%.2f)" % j.luz_de_tomero, j.luz_de_tomero > 0.2)
	var z = j.poseidos.filter(func(q): return q is IsoSPoseido and q.vivo() and "tarea" in q and q.tarea == "come")[0]; P.pos = z.pos - z.mira * 0.9; P.mira = z.mira; await pasa(0.2); ve("MATAR adentro (%s)" % j.accion_texto(), j.accion_texto() == "MATAR"); await toque(KEY_E); await pasa(1.0); await foto("g12-agarra"); await pasa(1.6); ve("cae", not z.vivo())
	j.historia._mete(0); var q = j.poseidos[-1]; q.pega(0.1, Vector2.RIGHT, true); ve("está en el piso", q.caido()); var s: Array[Vector2] = [Vector2(50, 15)]; q.escucha(Vector2(60, 15), s, 0.5); ve("sigue en el piso", q.caido()); ve("se levanta y se va", await espera(func(): return q.estado == "se_va", 8.0)); ve("y no pelea", q.manso())
