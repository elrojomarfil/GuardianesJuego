extends SceneTree
## Filma la pelea de prueba (prueba_pelea.gd) con un jugador simulado, para mirarla o comparar.
##   xvfb-run -a godot --path . --resolution 1280x720 --fixed-fps 30 --write-movie /tmp/pelea.avi -s herramientas/filmar_pelea.gd -- pelea [dibujada] [barreta] [segundos=20]
var j: Juego
var seg := 20.0

func _initialize() -> void:
	seed(4)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("segundos="):
			seg = float(a.get_slice("=", 1))
	j = (load("res://escenas/juego.tscn") as PackedScene).instantiate()
	root.add_child(j)
	_corre()

func _espera(n: int) -> void:
	for i in n:
		await process_frame

func _tecla(k: Key, si: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = k
	e.keycode = k
	e.pressed = si
	Input.parse_input_event(e)

func _toca(k: Key) -> void:
	_tecla(k, true)
	await _espera(2)
	_tecla(k, false)

func _corre() -> void:
	await _espera(4)
	j._prueba_de_pelea()
	await _espera(2)
	var calle := j.planta as Calle
	calle.prueba.vuelta = 1 if "barreta" in OS.get_cmdline_user_args() else 0
	j.hud.tactil = false
	j.hud.callar()
	j.hud.capitulo_t = -1.0
	var n := 0
	while n < seg * 30.0:
		n += 1
		await _espera(1)
		var t := j.tomero
		var l: Array[Poseido] = calle.rodeo.todos
		if t.estado in ["agarrada"]:
			if n % 4 == 0: # se sacude y tira, como cualquiera que se lo quiere sacar de encima
				_tecla(KEY_RIGHT, n % 8 == 0)
				_tecla(KEY_LEFT, n % 8 != 0)
				_tecla(KEY_X, n % 8 == 0)
			continue
		_tecla(KEY_RIGHT, false)
		_tecla(KEY_LEFT, false)
		_tecla(KEY_X, false)
		if n % 4 or l.is_empty():
			continue
		if t.estado in ["pisa", "empuja", "golpeado", "zafa"]:
			continue
		var viene := l.filter(func(q: Poseido) -> bool: return q.modo == "ataca" and q.t > 0.22)
		if not viene.is_empty() and n % 5: # a veces no llega
			var k := KEY_RIGHT if viene[0].x > t.centro() else KEY_LEFT
			_tecla(k, true)
			await _espera(1)
			await _toca(KEY_C)
			_tecla(k, false)
			continue
		if j.hud.puede == "PISAR":
			await _toca(KEY_X)
			continue
		var p := l.filter(func(q: Poseido) -> bool: return q.modo not in ["caido", "parando"] and q.hondo < 12.0)
		if p.is_empty():
			continue
		var d: float = p[0].x - t.centro()
		if absf(d) > 33.0:
			_tecla(KEY_RIGHT if d > 0 else KEY_LEFT, true)
			await _espera(3)
		else:
			await _toca(KEY_X)
	quit()
