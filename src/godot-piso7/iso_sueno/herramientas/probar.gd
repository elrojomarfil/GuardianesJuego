extends SceneTree
## Prueba con un robot que juega por los mismos controles (la palanca y los botones). Uso, desde la carpeta del proyecto:
##   xvfb-run -a godot --fixed-fps 30 --path . -s iso_sueno/herramientas/probar.gd -- de=0 hasta=99 cada=3 sale=/tmp/fotos tope=60 [dedos]
## de: desde qué escena; hasta: en cuál para; cada: una foto cada tantos segundos de juego; tope: segundos de juego por escena antes de darla por trabada.
var j: Node
var A := {"de": "0", "hasta": "6", "cada": "3", "sale": "/tmp/fotos", "tope": "90"}
var _t := 0.0
var _n := 0
var _foto := 0.0
var _cual := -1
var _antes := {}
var _empezo := false
var _mudo := false
func _initialize() -> void:
	for a in OS.get_cmdline_user_args(): var q := a.split("="); A[q[0]] = q[1] if q.size() > 1 else "si"
	DirAccess.make_dir_recursive_absolute(A.sale); if A.has("ancho"): root.size = Vector2i(int(A.ancho), int(A.alto))
	j = load("res://iso_sueno/juego.tscn").instantiate(); root.add_child(j)
func _process(dt: float) -> bool:
	if j.escena == null: return false
	if not _empezo:
		if A.has("dedos"): j.controles.dedos = true; j._mide_pantalla()
		_empezo = true; if A.has("menu"): _saca("menu"); return false
		j.titulo = 0.0; j.va_a(int(A.de)); return false
	if j.cual != _cual:
		if _cual >= 0: print("escena ", _cual, " en ", snappedf(_t, 0.1), " s")
		_cual = j.cual; _t = 0.0; _foto = 0.3
	_t += minf(dt, 0.05); _foto -= dt; RenderingServer.render_loop_enabled = _foto < 0.17 or j.acaba > 0.7 # se dibuja solo lo que se va a fotografiar: necesita --fixed-fps
	if _foto <= 0.0: _foto = float(A.cada); _saca("%d-%05.1f" % [_cual, _t])
	if _cual > int(A.hasta): print("LISTO"); return true
	if j.acaba >= 0.95: _saca("fin"); print("LISTO, hasta el final"); return true
	if _t > float(A.tope): print("TRABADA en la escena ", _cual, " pos ", j.josefa.pos); _saca("trabada"); return true
	var k: SuControles = j.controles; var q := _juega(); k._izq = 77 if q.length() > 0.05 else -1; k._izq0 = Vector2.ZERO; k._izq1 = q * k.radio(); return false
func _saca(n: String) -> void: root.get_texture().get_image().save_png("%s/%s.png" % [A.sale, n])
var _apreto := 0.0
func _aprieta(b: String) -> void: if _t > _apreto: _apreto = _t + 0.5; j.boton(b)
## Hacia dónde llevar la palanca para ir a un punto del suelo.
func _hacia(p: Vector2) -> Vector2:
	var d: Vector2 = p - j.josefa.pos; if d.length() < 0.15: return Vector2.ZERO
	var m := Vector2.ZERO; var mejor := -2.0; for i in 32: var u := Vector2.from_angle(i * TAU / 32); var a: Vector2 = j.al_suelo(u).normalized(); if a.dot(d.normalized()) > mejor: mejor = a.dot(d.normalized()); m = u
	return m
func _juega() -> Vector2:
	var e: SuEscena = j.escena; var J: SuJosefa = j.josefa; if j.accion_texto() != "" and _t > 1.0: _aprieta("accion")
	if j.hud.menu and not j.hud.hablando() and _t > _apreto: _apreto = _t + 1.0; j.hud.toca_menu(Vector2(-1, -1))
	if e is SuBlanco: return Vector2.ZERO if fmod(_t, 7.0) > 5.6 and e.tren == null else _hacia(J.pos + Vector2(0.3 if e.tren == null else clampf(e.tren.position.x + 2.2 - J.pos.x, -1, 1), -1)) * (0.9 if e.tren and absf(J.pos.x - e.tren.position.x - 2.2) < 0.4 else 1.0)
	if e is SuTren: return _hacia(Vector2(0.1, -1.5)) * 0.7
	if e is SuRuinas: return Vector2.ZERO if _t > 6.0 and _t < 8.0 else _hacia(Vector2(0, e.FIN + 1.2))
	if e is SuMesa: return Vector2(sin(_t * 0.8), 0.0)
	if e is SuCallao:
		if not e._bandera: return _hacia(Vector2(e._caido.position.x, e._caido.position.z + 0.8))
		for r in e._rea: if r.e != "cae" and r.p.distance_to(J.pos) < 2.3: _aprieta("golpe")
		var m := Vector2(0.0, J.pos.y - 3.0); for q in e._tiros: if q[0].distance_to(J.pos + Vector2(0, -1.5)) < 2.4: m.x = J.pos.x + (4.0 if q[0].x < J.pos.x else -4.0)
		for c in e._choca: if c[1] < J.pos.y and c[1] > J.pos.y - 4.5 and absf(c[0] - J.pos.x) < c[2] + 0.6: m.x = c[0] + (c[2] + 1.4) * (1.0 if c[0] < 0.0 else -1.0)
		return _hacia(m)
	if e is SuCasa:
		if e.parte == "afuera": return -e.corrido.normalized() if _t > 6.0 else Vector2.ZERO
		if e.parte == "adentro": return _hacia(Vector2(144.4, 19.4)) * 0.7 if _t > 9.0 else Vector2.ZERO
		if e.t > 3.0: _aprieta("grita")
	return Vector2.ZERO
