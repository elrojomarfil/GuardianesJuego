extends SceneTree
## Corre con Tomero y mira que las piernas de los voluntarios no se queden quietas mientras avanzan:  godot --headless --path . --fixed-fps 60 -s iso_sigilo/herramientas/probar_piernas.gd -- cap5|cap9|cap11 [-v]
## Cuenta, para cada uno, el tiempo en que avanza y el pie no se mueve, y los cambios de animación.
var j: Node
var _abajo := {}
func _init() -> void:
	var a := OS.get_cmdline_user_args(); var nieve := a[0] == "cap9"; var nave := a[0] == "cap11"; RenderingServer.render_loop_enabled = false; seed(7)
	j = load("res://iso_nave/juego.tscn" if nieve else "res://iso_nodriza/juego.tscn" if nave else "res://iso_cap5/juego.tscn").instantiate(); root.add_child(j); await _pasa(60); j.titulo = 0.0; j.empieza_en(3 if nieve else 0 if nave else 1); await _pasa(30); var ida := 1.0; if nave: j.mundo.abre("costillas1", true, true); j.mundo.abre("escudos", true, true)
	for z in j.poseidos.duplicate(): if z.tipo != "ancla": j.poseidos.erase(z); z.queue_free()
	var fallas := 0
	for ritmo in ["corre", "camina", "justo", "frena"]:
		var mal := {}; var anda := {}; var cambios := {}; var antes := {}; for i in 600:
			var T = j.tomero; if j.hud.hablando(): j.hud.sigue()
			if nave and (T.pos.x - 24.0) * ida > 9.0: ida = -ida # va y viene por el pasillo
			_hacia(j.mundo.camino(T.pos, Vector2(24.0 + 10.0 * ida, 8.0), T) - T.pos if nave else (j.mundo.rumbo(T.pos.y) if nieve else Vector2(1, 0)) if not T.estado == "muerto" else Vector2.ZERO); _tecla(KEY_SHIFT, ritmo == "corre" or ritmo == "justo" and i % 12 < 6 or ritmo == "frena" and i % 90 < 60); await process_frame
			for v in j.historia.amigos: if v.sigue:
				var pie: int = v.esq.find_bone("pie" + "c") if v.esq.find_bone("piec") >= 0 else v.esq.find_bone("cañac"); if pie < 0: pie = v.esq.get_bone_count() - 1
				var p: Vector3 = v.esq.get_bone_global_pose(pie).origin; var x = antes.get(v)
				if x and v.estado == "libre":
					var vel: float = v.pos.distance_to(x[0]) * 60.0; if vel > 0.8 and vel < 9.0: anda[v.quien] = anda.get(v.quien, 0) + 1; if p.distance_to(x[1]) < 0.15 * vel / 60.0: mal[v.quien] = mal.get(v.quien, 0) + 1
					if v.ahora != x[2]: cambios[v.quien] = cambios.get(v.quien, 0) + 1
					if a.has("-v") and v.quien == "soldado" and i % 4 == 0: print("   %s T %.1f vel %.2f %s va %.2f" % [ritmo, T.v.length(), vel, v.ahora, v.va()])
				antes[v] = [v.pos, p, v.ahora]
		var bien: bool = anda.keys().all(func(k): return mal.get(k, 0) < 0.08 * anda[k] + 3 and cambios.get(k, 0) < 60) and anda.size() == (3 if nave else 4); if not bien: fallas += 1
		print("  ", "ok   " if bien else "FALLA ", ritmo, " anda ", anda, " quietas ", mal, " cambios ", cambios)
	print(a[0], ": ", "BIEN" if fallas == 0 else "%d FALLAS" % fallas); quit(fallas)
func _pasa(n: int) -> void: for i in n: await process_frame
func _tecla(k: int, si: bool) -> void:
	if _abajo.get(k, false) == si: return
	_abajo[k] = si; var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = si; Input.parse_input_event(e)
func _hacia(d: Vector2) -> void: # la combinación de teclas que más se parece
	var m := Vector2.ZERO; var mejor := -2.0
	for x in [-1, 0, 1]: for y in [-1, 0, 1]: if x or y: var c: float = j.al_suelo(Vector2(x, y).normalized()).normalized().dot(d.normalized()); if c > mejor: mejor = c; m = Vector2(x, y)
	for q in [[KEY_D, Vector2(1, 0)], [KEY_A, Vector2(-1, 0)], [KEY_S, Vector2(0, 1)], [KEY_W, Vector2(0, -1)]]: _tecla(q[0], (q[1] as Vector2).dot(m) > 0.5)
