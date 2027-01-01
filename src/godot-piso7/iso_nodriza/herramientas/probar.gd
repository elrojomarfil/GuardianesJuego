extends SceneTree
## Juega la muestra sola, con teclas de verdad, y saca fotos.
##   xvfb-run -a godot --path . --audio-driver Dummy --fixed-fps 30 --resolution 1280x720 -s iso_nodriza/herramientas/probar.gd -- parte carpeta [dedos] [azul]
## parte: menu, foto0 a foto6 (solo mira), lugar:cuarto (el cuarto con luz pareja), o el nombre de una parte (la juega entera), todo (las siete seguidas), muere, o el sigilo: sigilo_drones, sigilo_tubos, sigilo_agua. voluntarios: lo que hace el escuadrón contra los drones.
var j: Node
var f := 0
var parte := ""
var sale := "/tmp/nodriza"
var apretadas := {}
var n := 0
var t0 := 0
var fallas := 0
var _antes := Vector2.ZERO
var _trabado := 0.0
var _muertes := 0
var _murio := false
var _todo := false
var _era := ""
var _f0 := 0
var _frena := false
var _en := 0
var _tirador := false ## tira cada tanto adentro de la sala de las copias, para ver cómo vuelven los tiros
var _parado := false ## se queda quieto
var _cae := false ## lo matan una vez en la segunda etapa de las copias, para ver que retome ahí
var _llego := -1.0
var _etapa := -1
## Camina de disco en disco, a compás: llega, espera y sale siempre a la misma distancia de la vez anterior.
func _compas(_dt: float) -> Variant:
	var h: IsoMHistoria = j.historia; if h.va == 0: return Vector2(13, 52.6)
	if h.va != 2 or _parado: return null
	if _cae and h._ecos.etapa == 1 and h._ecos._t > 4.0: _cae = false; j.tomero._hiere(9); return null
	if _tirador and f % 80 == 0: toca(KEY_X)
	var e: IsoMEcos = h._ecos; var l: Array = e._pisan(); if _etapa != e.etapa: _etapa = e.etapa; _en = 0; _llego = -1.0
	var p: Vector2 = e.discos[l[_en % l.size()]].p
	if j.tomero.pos.distance_to(p) < 0.5 and _llego < 0.0: _llego = e.hora
	if _llego >= 0.0 and e.hora - _llego > 1.7: _en += 1; _llego = -1.0
	return e.discos[l[_en % l.size()]].p if j.tomero.pos.distance_to(e.discos[l[_en % l.size()]].p) > 0.4 else null
const TECLAS := [[KEY_D, Vector2(1, 0)], [KEY_A, Vector2(-1, 0)], [KEY_S, Vector2(0, 1)], [KEY_W, Vector2(0, -1)]]
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); parte = a[0]; if a.size() > 1: sale = a[1]
	seed(int(OS.get_environment("SEMILLA")) if OS.get_environment("SEMILLA") else 7); DirAccess.make_dir_recursive_absolute(sale); j = load("res://iso_nodriza/juego.tscn").instantiate(); root.add_child(j); t0 = Time.get_ticks_msec(); _todo = parte == "todo"
	(func():
		if a.has("dedos"): j.controles.dedos = true
		_tirador = a.has("tira"); _parado = a.has("parado"); _cae = a.has("cae")
		j._mide_pantalla(); if parte == "menu": return
		j.titulo = 0.0; var O: Array = IsoMAjustes.ORDEN; j.empieza_en(int(parte.right(1)) if parte.begins_with("foto") else {"sigilo_drones": 0, "voluntarios": 0, "sigilo_tubos": 1, "sigilo_agua": 2}.get(parte, maxi(0, O.find(parte))))
		if parte.begins_with("lugar"): j.final.set_shader_parameter("prueba", 1.0)
	).call_deferred()
func tecla(k: int, si: bool) -> void:
	if apretadas.get(k, false) == si: return
	apretadas[k] = si; var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = si; Input.parse_input_event(e)
func toca(k: int) -> void: tecla(k, true); create_timer(0.08).timeout.connect(func(): tecla(k, false))
func hacia(d: Vector2) -> void:
	var m := Vector2.ZERO; var mejor := -2.0
	if d.length() > 0.05: for x in [-1, 0, 1]: for y in [-1, 0, 1]: if x or y: var s: Vector2 = j.al_suelo(Vector2(x, y).normalized()); var c := s.normalized().dot(d.normalized()); if c > mejor: mejor = c; m = Vector2(x, y)
	for q in TECLAS: tecla(q[0], (q[1] as Vector2).dot(m) > 0.5)
var _pide := ""
var _faltan := 0
func foto(q: String) -> void: if _faltan <= 0 and DisplayServer.get_name() != "headless": _pide = q; _faltan = 5; RenderingServer.render_loop_enabled = true
func _saca() -> void: if _faltan > 0: _faltan -= 1; if _faltan == 0: root.get_texture().get_image().save_png("%s/%s-%s.png" % [sale, parte.replace(":", "-"), _pide]); RenderingServer.render_loop_enabled = false; if _cierra: _sale()
func mal(s: String) -> void: fallas += 1; print("MAL: ", s)
var _cierra := false
func termina() -> void: if not _cierra: _cierra = true; if _faltan <= 0: _sale()
func _sale() -> void: print(parte, ": ", "BIEN" if fallas == 0 else "%d fallas" % fallas, " en ", f, " cuadros, muertes ", _muertes, ", ", (Time.get_ticks_msec() - t0) / 1000, " s"); quit(fallas)
func _process(dt: float) -> bool:
	f += 1; if f == 1: RenderingServer.render_loop_enabled = false
	_saca(); if f < 4 or _cierra: return false
	if parte.begins_with("lugar"): _lugar()
	elif parte.begins_with("sigilo") or parte == "voluntarios":
		if f == 4: call("_" + parte)
	elif parte == "menu" or parte.begins_with("foto"):
		if f in [70, 170]: foto(str(f)); if f == 170: termina()
	else: _juega(dt)
	return false
func _lugar() -> void:
	var c := parte.split(":")[1]; var r: Rect2 = j.mundo.cajas[c]; j.historia._quieta = true; j.negro = 0.0; j.tomero.pos = j.mundo.saca(r.get_center() + Vector2(1.5, 1.5), 0.3); j.historia.mira_a = Vector3(r.get_center().x, 0.5, r.get_center().y); j._base = 1.0; j.escala = 1.0; if f == 40: foto("x"); termina()
func _juega(dt: float) -> void:
	var T: Iso5Tomero = j.tomero; var h: IsoMHistoria = j.historia; var W: IsoMMundo = j.mundo
	if h.P != _era: print("[%d] %s" % [f, h.P]); if _era and not _todo: termina(); return
	if h.P != _era: _era = h.P; _f0 = f; n = 0
	if j.hud.hablando() and f % 45 == 0: toca(KEY_E)
	if j._muerto > 0.0: if not _murio: _murio = true; _muertes += 1; print("  murió en %s paso %d %s" % [h.P, h.va, T.pos]); foto("murio%d" % _muertes); if _muertes > 6: mal("muere siempre"); termina()
	if j._muerto > 0.0: hacia(Vector2.ZERO); tecla(KEY_X, false); return
	_murio = false
	if h.P == "tubo" and h.va < 4: if f % 12 == 0: toca(KEY_SPACE)
	var z: Iso5Poseido = null; var c := 9.5
	for q in j.poseidos: if q.vivo() and not q is IsoMBlanco and not q is IsoMEco and not q.estado in ["piso", "ronda", "quieto"]: var l: float = q.pos.distance_to(T.pos); if l < c and W.corta(T.pos, q.pos) > 0.98: c = l; z = q
	var b: Iso5Poseido = null; var cb := 1e9; for q in h.blancos: if is_instance_valid(q) and q.vivo(): var l: float = q.pos.x if h.P == "energia" else q.pos.distance_to(T.pos) + (3.0 if q.estado == "cerrado" else 0.0); if l < cb: cb = l; b = q
	var esquiva := Vector2.ZERO # se corre de lo que viene
	for q in j.balas._l: if q.t > 0.0 and not q.mia: var p := Vector2(q.n.position.x, q.n.position.z); var d: Vector2 = T.pos - p; if d.length() < 3.4 and q.v.normalized().dot(d.normalized()) > 0.8: esquiva = Vector2(-q.v.y, q.v.x).normalized() * (signf(Vector2(-q.v.y, q.v.x).dot(d)) if absf(Vector2(-q.v.y, q.v.x).dot(d)) > 0.01 else 1.0)
	var a: Array = j._accion(); var texto: String = j.accion_texto(); var meta: Variant = null
	match h.P:
		"escudos": meta = Vector2(12.4, 8) if not W.puertas.costillas1.abierta else Vector2(22.9, 8) if not W.puertas.escudos.abierta else b.pos if b else null
		"tubo": meta = Vector2(21.4, 26.7) if h.va == 4 and not W.puertas.membrana1.abierta else Vector2(29.0, 26.7) if h.va == 4 and not W.puertas.ropa.abierta else h._p("ropa") if h.va in [4, 5] else h._p("arma") if h.va == 6 else b.pos if b else null
		"nidos": meta = Vector2(60.0, 7.2) if not W.puertas.nidos.abierta else b.pos if b else null
		"energia": meta = b.pos + Vector2(0, 2.4) if b else null
		"otro": meta = _compas(dt)
		"nucleo": meta = b.pos if b else null
		"salida": meta = Vector2(78.2, T.pos.y)
	if texto and texto != "MIRAR" and f % 20 == 0: toca(KEY_E)
	var tiro: Iso5Poseido = z if z else b if b and b.estado != "cerrado" and b.pos.distance_to(T.pos) < 6.0 and W.corta(T.pos, b.pos, 1.7) > 0.7 else null; if T == j.des: tiro = null
	if h.P == "nidos" and b and b.estado != "cerrado" and b.pos.distance_to(T.pos) < 6.0 and W.corta(T.pos, b.pos, 1.7) > 0.7: tiro = b
	if T.estado == "agarrado":
		if f % 4 == 0: toca(KEY_SPACE)
	elif esquiva != Vector2.ZERO: hacia(esquiva); tecla(KEY_SHIFT, true); tecla(KEY_X, false)
	elif z and c < 1.5 and not z is IsoMDron:
		hacia(T.pos - z.pos); if f % 20 == 0: toca(KEY_SPACE)
	elif tiro and not (h.P == "salida"):
		hacia(Vector2.ZERO); if T != j.jos or j.jos.calor < 0.7: tecla(KEY_X, f % 18 < 12) # apunta un rato y suelta
		else: tecla(KEY_X, false)
	elif meta != null:
		tecla(KEY_X, false); var q: Vector2 = meta; if h.P == "energia" or h.P == "salida": pass
		elif b and q == b.pos: q = b.pos + (T.pos - b.pos).normalized() * (4.0 if W.cuarto(b.pos) == W.ahi else 2.0)
		var frena := false; _frena = false; if h.P == "energia": for x in h._arcos: if x.viva and (x.x - T.pos.x) * signf(q.x - T.pos.x) > 0.0 and absf(x.x - T.pos.x) < 1.5 and (x.va or x.f > 2.2): frena = true
		if h.P == "tubo" and h.va == 4: # espera a que el que ronda esté de espaldas
			for d in j.poseidos: if d is IsoMDron and d.estado == "ronda": var r: Vector2 = T.pos - d.pos; if r.length() < 5.5 and absf(angle_difference(d.mira.angle(), r.angle())) < 0.8: frena = true
		_frena = frena; hacia(Vector2.ZERO if frena else W.camino(T.pos, W.saca(q, 0.4), T) - T.pos); tecla(KEY_SHIFT, true)
	else: hacia(Vector2.ZERO); tecla(KEY_X, false)
	if (f - _f0) % 150 == 30: foto("%s-%02d" % [h.P, n]); n += 1; print("  [%d] %s va %d %s vida %d cart %d balas %d enemigos %d faltan %d%s" % [f, h.P, h.va, T.pos.round(), T.vida, T.cartuchos, T.balas, j.poseidos.filter(func(p): return p.vivo() and not p is IsoMBlanco).size(), h._quedan(), "" if false else "  %s %s vida %.1f mira %.2f va %.2f corta %.2f" % [b.pos, b.estado, b.vida, T.mira.angle(), (b.pos - T.pos).angle(), W.corta(T.pos, b.pos, 1.25)] if b else ""])
	_trabado = _trabado + dt if not tiro and not _parado and not _frena and T.pos.distance_to(_antes) < 0.02 and not j.hud.hablando() and not h.quieta() and j._fundiendo <= 0.0 and not (h.P in ["nidos", "nucleo"] and h._quedan() > 0 and W.ahi in ["nidos", "nucleoj", "nucleot"]) else 0.0; _antes = T.pos
	if _trabado > 6.0: _trabado = -99.0; mal("trabado en %s, %s paso %d" % [T.pos, h.P, h.va]); foto("trabado"); termina()
	if h.P == "salida" and h.va >= 4 and int(h.t * 30) % 75 == 20: foto("nieve%d-%d" % [h.va, int(h.t)])
	if j.final_t > 1.7: foto("fin"); termina()
	elif f - _f0 > 6000: mal("no terminó %s: paso %d %s" % [h.P, h.va, T.pos]); termina()
# ---------- el sigilo ----------
func ve(q: String, si: bool) -> void: print("  ", "ok   " if si else "MAL  ", q); if not si: fallas += 1
func pasa(s: float) -> void: for i in int(s * 30.0): await process_frame
func saca(q: String) -> void: foto(q); while _faltan > 0: await process_frame
func calla() -> void: for i in 20: if j.hud.hablando(): toca(KEY_E); await pasa(0.3)
func va_hasta(p: Vector2, tope := 25.0) -> void:
	for i in int(tope * 30.0):
		var T: Iso5Tomero = j.tomero; if T.pos.distance_to(p) < 0.35: break
		hacia(j.mundo.camino(T.pos, p, T) - T.pos); if j.hud.hablando() and i % 40 == 0: toca(KEY_E)
		await process_frame
	hacia(Vector2.ZERO)
func por_atras(z: IsoSPoseido, q: String) -> void:
	var T: IsoSTomero = j.tomero; for i in 240: if not z.estado in ["quieto", "atento", "duda"]: break
	if parte == "sigilo_tubos": z.pos = Vector2(12.4, 28.6); z.mira = Vector2(0.7, 0.7)
	T.pos = j.mundo.saca(z.pos - z.mira * 0.95, 0.3); T.mira = z.mira; await pasa(0.12); ve("dice MATAR (%s, %s)" % [j.accion_texto(), z.estado], j.accion_texto() == "MATAR"); toca(KEY_E); await pasa(0.9); await saca(q + "-lo-agarra"); await pasa(2.0); ve("cae", not z.vivo()); await pasa(1.6); await saca(q + "-cae")
func _sigilo_agua() -> void:
	await pasa(1.6); await calla(); var T: IsoSTomero = j.tomero; var l: Array = j.poseidos.filter(func(z): return z is IsoSPoseido); ve("hay tres en el agua", l.size() == 3); ve("se juega con sigilo", j.hay_sigilo()); await saca("0"); toca(KEY_C); await pasa(0.5); ve("agachado", T.agachado); print("  luz ", snappedf(j.luz_de_tomero, 0.01))
	await va_hasta(Vector2(50.4, 7.4)); await pasa(0.5); await saca("1-agachado"); ve("nadie lo sabe", not l.any(func(z): return z.sabe)); await por_atras(l[0], "2"); ve("los otros no se enteran (%d)" % l.filter(func(z): return z.sabe).size(), not l.any(func(z): return z.sabe))
	await por_atras(l[1], "3"); print("  saben ", l.filter(func(z): return z.sabe).size())
	toca(KEY_C); await pasa(0.3); ve("parado", not T.agachado); if not l[2].sabe: T.pos = j.mundo.saca(l[2].pos + Vector2(-6.4, 0.0), 0.3); await va_hasta(T.pos + Vector2(2.0, 0.0), 2.0)
	await pasa(1.2); ve("caminando en el agua lo oyen (%s)" % l[2].estado, l[2].estado != "quieto" or l[2].oyo > 0.3); await saca("4-lo-oyen"); termina()
func _sigilo_drones() -> void:
	await pasa(1.4); await calla(); var T: IsoSTomero = j.tomero; var l: Array = j.poseidos.filter(func(z): return z is IsoMDron); ve("dos rondan", l.size() == 2 and l.all(func(d): return d.estado == "ronda")); toca(KEY_C); await pasa(0.6); await va_hasta(Vector2(12.4, 8.0)); toca(KEY_E); await pasa(1.2); await saca("1"); ve("van agachados con él", j.historia.amigos.all(func(a): return a._bajo)); await calla()
	var visto := false; for i in 300: if l[0].pos.x > 19.0 and l[0].mira.x > 0.3 and l[0].estado == "ronda": break
	await pasa(0.1); visto = l.any(func(d): return d.estado != "ronda"); ve("todavía no lo vieron", not visto); l[0].pega(4.0, Vector2.RIGHT); await pasa(0.2); ve("al primero lo despierta el tiro", l[0].estado != "ronda"); await pasa(1.4); ve("el otro se entera", l[1].estado != "ronda"); await saca("2"); termina()
## Un dron que ya pelea, a esta distancia de Tomero.
func _pelea_uno(d: Vector2) -> IsoMDron: var z: IsoMDron = j.historia._dron(j.mundo.saca(j.tomero.pos + d, 0.4), -d.normalized(), 1.5); z.estado = "busca"; return z
func _sin_drones() -> void:
	for z in j.poseidos.duplicate(): if z is IsoMDron: j.poseidos.erase(z); z.queue_free()
func _voluntarios() -> void:
	await pasa(1.4); await calla(); var T: IsoSTomero = j.tomero; var A: Array = j.amigos(); var W: IsoMMundo = j.mundo; ve("son tres, con balas", A.size() == 3 and A.all(func(a): return a.balas() > 10))
	W.abre("costillas1", true, true); toca(KEY_C); await pasa(0.4); await va_hasta(Vector2(13.6, 8.0)); await pasa(3.0); ve("agachados y sin que los vean, no tiran", A.all(func(a): return a.tiros == 0 and a._bajo)); await saca("1-callados")
	toca(KEY_C); _sin_drones(); await va_hasta(Vector2(18.0, 8.0)); await pasa(1.0); var dos := [_pelea_uno(Vector2(6.0, -0.8)), _pelea_uno(Vector2(5.0, 1.0))]; var cuanto := 0;
	for i in 900:
		await process_frame; if i == 60: foto("2-tiran"); if i == 130: foto("3-tiran")
		if dos.all(func(z): return not is_instance_valid(z) or not z.vivo()): cuanto = i; break
	var tiros := A.reduce(func(s, a): return s + a.tiros, 0) as int; ve("sin que Tomero tire, voltean a los dos (%.1f s, %d tiros, %d bajas)" % [cuanto / 30.0, tiros, A.reduce(func(s, a): return s + a.bajas, 0)], cuanto > 0); print("  vida de Tomero ", T.vida)
	_sin_drones(); await pasa(2.5); for a in A: a.cargadas = 1
	await pasa(6.0); ve("cargan cuando no pasa nada", A.all(func(a): return a.cargadas == a.ficha.entran))
	var duro := _pelea_uno(Vector2(-5.0, 0)); duro.vida = 400.0; duro.ficha = {"vida": 400.0}; var rayas := 0; var se_corren := 0; var golpes := 0; var antes := ""
	for i in 1200:
		await process_frame; T.vida = Iso5Ajustes.VIDAS; if duro.estado == "avisa" and antes != "avisa" and duro.blanco != T: rayas += 1
		antes = duro.estado; if duro.estado == "avisa" and duro.blanco != T and duro.blanco._se_corre and duro.t > 0.45: se_corren += 1
		if A.any(func(a): return a.estado == "sufre" and a.t < 0.03): golpes += 1
	ve("les tira a ellos, y a veces se corren (%d tiros, %d cuadros corriéndose, %d les dieron)" % [rayas, se_corren, golpes], rayas > 0 and se_corren > 0 and golpes < rayas); _sin_drones(); await pasa(1.0)
	var z := _pelea_uno(Vector2(1.2, 0)); z.vida = 30.0; z.ficha = {"vida": 30.0}; T.lo_agarra(z); await pasa(0.1); ve("el dron lo agarra", T.estado == "agarrado"); await saca("4-lo-agarra"); var s := 0.0
	while T.estado == "agarrado" and s < 6.0: await process_frame; s += 1.0 / 30.0
	ve("se lo sacan (%.1f s)" % s, s < 4.5); await saca("5-se-lo-sacan"); termina()
func _sigilo_tubos() -> void:
	j.guarda["arma"] = true; j.empieza_en(1, true); await pasa(1.5); await calla(); for z in j.poseidos.duplicate(): if z is IsoMDron: j.poseidos.erase(z); z.queue_free()
	j.historia._tarda = 6.0; var T: IsoSTomero = j.tomero; T.pos = Vector2(18.4, 24.6); await pasa(0.5); toca(KEY_C); await pasa(0.5); ve("agachada", T.agachado); print("  luz ", snappedf(j.luz_de_tomero, 0.01)); var b: IsoMBlanco = j.historia.blancos[0]; b.pega(99.0, Vector2.LEFT); await pasa(3.4); var l: Array = j.poseidos.filter(func(z): return z is IsoMSalido); ve("se levantó uno", l.size() == 1); if l.is_empty(): termina(); return
	await saca("1-se-levanta"); await pasa(1.6); var z: IsoMSalido = l[0]; print("  ", z.estado, " a ", snappedf(z.pos.distance_to(T.pos), 0.1)); ve("no sabe dónde está ella", not z.sabe); await saca("2-la-busca"); j.historia._tarda = 6.0; if z.estado in ["quieto", "atento", "duda"]: await por_atras(z, "3")
	termina()
