extends SceneTree
# Juega sola, con teclas y mouse de verdad: godot --path . --fixed-fps 60 -s iso_cap7/herramientas/probar.gd -- caso [carpeta] [-v]     casos: josefa, drones, muere, tomero, quinto, iglesia, casa, menu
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
		var d: Vector2 = p - P.pos; if d.length() < cerca: suelta(); return true
		d = j.mundo.camino(P.pos, p, self) - P.pos
		var s := Vector2(Vector3(d.x, 0, d.y).dot(j.cam.basis.x), -Vector3(d.x, 0, d.y).dot(j.cam.basis.y) * 1.0).normalized(); tecla(KEY_D, s.x > 0.38); tecla(KEY_A, s.x < -0.38); tecla(KEY_S, s.y > 0.38); tecla(KEY_W, s.y < -0.38); tecla(KEY_SHIFT, ritmo == KEY_SHIFT); tecla(KEY_CTRL, ritmo == KEY_CTRL)
		if j.hud.hablando() and i % 60 == 0: toque(KEY_E)
		if j.parte == "espana" and P.estado == "agarrado" and i % 8 == 0: toque(KEY_SPACE)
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
		if P.quedan() + P.sueltas() == 0 or m < 1.3 and randf() < 0.6:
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
