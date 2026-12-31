extends SceneTree
## Juega la muestra sola, con teclas de verdad, y saca fotos.
##   xvfb-run -a godot --path . --audio-driver Dummy --fixed-fps 30 --resolution 1280x720 -s iso_nave/herramientas/probar.gd -- parte carpeta [pixeles]
## parte: foto0 a foto6 (solo mira el comienzo de cada una), sube (maneja la ruta entera), noche, alud, pie, dron, viento, filo, quieto (se queda en la luz del dron), muere.
var j: Node
var f := 0
var parte := ""
var sale := "/tmp/nave"
var apretadas := {}
var n := 0
var t0 := 0
var fallas := 0
var _antes := Vector2.ZERO
var _trabado := 0.0
var _minimo := 99
var _murio := false
var _visto := false
const TECLAS := [[KEY_D, Vector2(1, 0)], [KEY_A, Vector2(-1, 0)], [KEY_S, Vector2(0, 1)], [KEY_W, Vector2(0, -1)]]
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); parte = a[0]; if a.size() > 1: sale = a[1]
	DirAccess.make_dir_recursive_absolute(sale); j = load("res://iso_nave/juego.tscn").instantiate(); root.add_child(j); t0 = Time.get_ticks_msec()
	(func():
		j._pone_pixeles(not a.has("lisa"))
		if a.has("dedos"): j.controles.dedos = true
		j._mide_pantalla()
		if parte != "menu": j.titulo = 0.0; j.empieza_en({"sube": 0, "noche": 1, "alud": 2, "pie": 3, "dron": 4, "quieto": 4, "viento": 5, "muere": 5, "filo": 6}.get(parte, mini(int(parte.right(1)), 5) if parte == "foto7" else int(parte.right(1)) if parte.begins_with("foto") else 0))
	).call_deferred()
func tecla(k: int, si: bool) -> void:
	if apretadas.get(k, false) == si: return
	apretadas[k] = si; var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = si; Input.parse_input_event(e)
func toca(k: int) -> void: tecla(k, true); create_timer(0.08).timeout.connect(func(): tecla(k, false))
func hacia(d: Vector2) -> void: # la combinación de teclas que más se parece
	var m := Vector2.ZERO; var mejor := -2.0
	if d.length() > 0.05: for x in [-1, 0, 1]: for y in [-1, 0, 1]: if x or y: var s: Vector2 = j.al_suelo(Vector2(x, y).normalized()); var c := s.normalized().dot(d.normalized()); if c > mejor: mejor = c; m = Vector2(x, y)
	for q in TECLAS: tecla(q[0], (q[1] as Vector2).dot(m) > 0.5)
# Se dibuja solo para las fotos (sin placa de video es lo que tarda): necesita --fixed-fps, y habría que sacarlo si el juego usara partículas de la placa.
var _pide := ""
var _faltan := 0
func foto(q: String) -> void: if _faltan <= 0 and DisplayServer.get_name() != "headless": _pide = q; _faltan = 5; RenderingServer.render_loop_enabled = true
func _saca() -> void: if _faltan > 0: _faltan -= 1; if _faltan == 0: root.get_texture().get_image().save_png("%s/%s-%s.png" % [sale, parte, _pide]); RenderingServer.render_loop_enabled = false; if _cierra: _sale()
func mal(s: String) -> void: fallas += 1; print("MAL: ", s)
var _cierra := false
func termina() -> void: if not _cierra: _cierra = true; if _faltan <= 0: _sale()
func _sale() -> void: print(parte, ": ", "BIEN" if fallas == 0 else "%d fallas" % fallas, " en ", f, " cuadros, ", (Time.get_ticks_msec() - t0) / 1000, " s"); quit(fallas)
func _process(dt: float) -> bool:
	f += 1; if f == 1: RenderingServer.render_loop_enabled = false
	_saca(); if f < 4 or _cierra: return false
	if parte == "menu" or parte.begins_with("foto"): _mira()
	elif parte in ["sube", "noche", "alud"]: _maneja(dt)
	elif parte == "filo": _filo()
	else: _anda(dt)
	return false
func _mira() -> void:
	if parte == "foto7": # la tormenta en movimiento, cuadro por cuadro
		if f == 4: j.tomero.pos = j.mundo.en(84.0); j._blanco = 1.0; j.nevada.ya(1.0)
		if f == 60: RenderingServer.render_loop_enabled = true
		if f > 64: root.get_texture().get_image().save_png("%s/%s-%03d.png" % [sale, parte, f])
		if f >= 184: termina()
		return
	if f in [70, 130]: foto(str(f))
	if f == 130: termina()
func _maneja(dt: float) -> void:
	var H: IsoNHilux = j.hilux; var h: IsoNHistoria = j.historia
	if h.va == IsoNHistoria.MANEJA:
		var z := H.pos.y - 9.0; var d := 0.0
		for q in j.mundo.mapa.autos: if q[3] < H.pos.y + 3.0 and q[3] > H.pos.y - 22.0: d = -2.6 * signf(j.mundo.lado(Vector2(q[1], q[3])))
		hacia(j.mundo.en(z, d) - H.pos); tecla(KEY_SPACE, f % 90 < 40)
		_trabado = _trabado + dt if H.v.length() < 0.5 else 0.0; if _trabado > 5.0: _trabado = -99.0; mal("la camioneta se trabó en z %.1f, lado %.1f" % [H.pos.y, j.mundo.lado(H.pos)])
		if j._muerto > 0.0 and not _murio: _murio = true; mal("se rompió la camioneta en z %.0f" % H.pos.y)
	else: hacia(Vector2.ZERO); tecla(KEY_SPACE, false); if j.hud.hablando() and f % 60 == 0: toca(KEY_E)
	if f % (150 if parte == "sube" else 60) == 0: foto("%02d" % n); n += 1; print(parte, " z %.0f v %.1f aguante %.1f hora %.2f zombies %d" % [H.pos.y, H.v.length(), H.aguante, h._hora, j.poseidos.filter(func(q): return q.vivo()).size()])
	if h.va == IsoNHistoria.PIE: print("a pie con aguante ", H.aguante); foto("fin"); termina()
	elif f > 9000: mal("no llegó"); termina()
func _anda(dt: float) -> void:
	var T: Iso5Tomero = j.tomero; var h: IsoNHistoria = j.historia; var W: IsoNMundo = j.mundo; if T.vida < _minimo: _minimo = T.vida; print("  vida ", _minimo, " en z %.0f" % T.pos.y)
	if j.hud.hablando() and f % 45 == 0: toca(KEY_E)
	if parte == "muere" or parte == "quieto":
		if parte == "quieto": var l: Vector2 = h.dron.foco - T.pos if h.dron.activo else Vector2(W.eje(T.pos.y - 5) - T.pos.x, -5); hacia(l if l.length() > 1.0 else Vector2.ZERO)
		else: hacia(W.en(T.pos.y - 4.0) - T.pos if T.pos.y > 99.0 else Vector2.ZERO)
		if parte == "muere": for a in h.amigos: a.sigue = false
		if h.dron.alerta > 0.5 and not _visto: _visto = true; print("lo vio"); foto("vio")
		if j._muerto > 0.0 and not _murio: _murio = true; foto("murio")
		if _murio and j._muerto <= 0.0:
			if T.vida != Iso5Ajustes.VIDAS: mal("volvió sin vida")
			if parte == "quieto" and not _visto: mal("no lo vio nunca")
			termina()
		elif f > 5000: mal("no se murió"); termina()
		return
	var z: Iso5Poseido = null; var c := 9.0
	for q in j.poseidos: if q.vivo() and not q.estado in ["helado", "piso", "quieto"]: var l: float = q.pos.distance_to(T.pos); if l < c and W.corta(T.pos, q.pos) > 0.98: c = l; z = q
	if T.estado == "agarrado":
		if f % 4 == 0: toca(KEY_SPACE)
	elif z and c < 1.5:
		hacia(T.pos - z.pos)
		if f % 20 == 0: toca(KEY_SPACE)
	elif z and not h.dron.activo:
		hacia(Vector2.ZERO)
		if f % 24 == 0: tecla(KEY_X, true)
	if z and f % 24 == 8 or not z: tecla(KEY_X, false)
	if not z or h.dron.activo:
		var q: Vector2 = W.en(T.pos.y - 5.0); if h.lugares() and T.pos.y < 212.0 and T.pos.y > 200.0 and not h._nota: q = Vector2(h.lugares()[0][0].x, h.lugares()[0][0].z); if q.distance_to(T.pos) < 1.6: toca(KEY_E)
		hacia(W.camino(T.pos, W.saca(q, 0.4), T) - T.pos); tecla(KEY_SHIFT, true)
	if f % 240 == 0:
		foto("%02d" % n); n += 1; print(parte, " z %.0f vida %d cart %d balas %d vivos %d" % [T.pos.y, T.vida, T.cartuchos, T.balas, j.poseidos.filter(func(p): return p.vivo()).size()])
	_trabado = _trabado + dt if not z and T.pos.distance_to(_antes) < 0.02 and not j.hud.hablando() and not h.quieta() else 0.0; _antes = T.pos # quieto sin nadie cerca: eso es trabarse
	if _trabado > 4.0: _trabado = -99.0; mal("trabado en %s" % T.pos)
	if j._muerto > 0.0 and not _murio: _murio = true; print("se murió en z %.0f" % T.pos.y); foto("murio")
	var meta: float = {"pie": 199.0, "dron": 116.0, "viento": 36.0}[parte]; if T.pos.y < meta: termina()
	elif f > 9000: mal("no llegó: z %.0f" % T.pos.y); termina()
func _filo() -> void:
	hacia(j.mundo.en(j.tomero.pos.y - 5.0) - j.tomero.pos); if j.historia.va == IsoNHistoria.FILO: n += 1; if n in [40, 130, 260, 420, 640]: foto(str(n)); if j.hud.hablando() and n % 50 == 0: toca(KEY_E)
	if j.final_t > 1.7: foto("fin"); toca(KEY_E); if not _murio: _murio = true; _trabado = f
	if _murio and f > _trabado + 60:
		if j.titulo <= 0.0: mal("no volvió al menú")
		foto("menu"); termina()
	elif f > 4000: mal("no terminó"); termina()
