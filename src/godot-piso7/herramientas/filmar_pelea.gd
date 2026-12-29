extends SceneTree
## Filma la pelea de prueba (prueba_pelea.gd) con un jugador simulado, para mirarla o comparar.
##   xvfb-run -a godot --path . --resolution 1280x720 --fixed-fps 30 --write-movie /tmp/pelea.avi -s herramientas/filmar_pelea.gd -- pelea [dibujada] [barreta | caidas | tiros | piernas] [segundos=20]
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
	if "caidas" in OS.get_cmdline_user_args():
		await _muestrario(calle)
		return
	if "piernas" in OS.get_cmdline_user_args():
		await _piernas(calle)
		return
	if "tiros" in OS.get_cmdline_user_args():
		await _tiros(calle)
		return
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

## Todas las caídas, de a tres y sin pelea: la muerte, y las que después se levantan.
func _muestrario(calle: Calle) -> void:
	calle.prueba._falta = INF
	j.josefa.mirando = 1
	for tanda: Array in [["cae", "sienta", "tropieza"], ["costado", "gira", "vuela"], ["boca", "rodillas", "bruces"]]:
		calle.prueba.vacia()
		var van: Array[Poseido] = []
		for i in 3:
			for e in calle.enemigos:
				var z := e as Poseido
				if z.tipo == ["poseido", "mujer", "gordo"][i] and z.zona == "piso" and z not in van:
					z.volver(true)
					z.x = PruebaPelea.X + 60.0 + i * 62.0
					z.hondo = 0.0
					z.visible = true
					z.vio = true
					z.despierta = true
					van.append(z)
					break
		for i in 20:
			await _espera(1)
			for z in van:
				z._a("quieto")
				z.cara = -1
		for i in 3:
			van[i]._muere("cae", 1)
			van[i]._caida = tanda[i]
			van[i].cara = 1 if tanda[i] == "bruces" else -1
			await _espera(16)
		await _espera(62)
	quit()

## Tiros a la cabeza (con el FAL y con la escopeta) y a las piernas.
func _tiros(calle: Calle) -> void:
	calle.prueba._falta = INF
	var t := j.tomero
	for q: Array in [["poseido", "fal", 33.0], ["mujer", "fal", 33.0], ["gordo", "escopeta", 33.0], ["poseido", "escopeta", 9.0], ["mujer", "fal", 9.0]]:
		calle.prueba.vacia()
		j.partida.de_dic({"vida": 6.0, "vidas": 3, "mochila": true, "fal": true, "con_fal": q[1] == "fal", "balas_fal": 12, "escopeta": true, "con_escopeta": q[1] != "fal", "cartuchos": 8, "c5": 12, "visto": {"c5Pelea": true}})
		t.mirando = 1
		var z: Poseido
		for e in calle.enemigos:
			if e.tipo == q[0] and e.zona == "piso":
				z = e as Poseido
				break
		z.volver(true)
		z.x = t.centro() + 130.0
		z.visible = true
		z.hondo = 0.0
		z.despertar()
		await _espera(12)
		for tiro in 2 if q[2] < 20.0 else 1:
			_tecla(KEY_X, true)
			await _espera(9)
			t.angulo = atan2(float(q[2]) - (Datos.PISO - t.boca().y), z.x - 10.0 - t.boca().x)
			_tecla(KEY_X, false)
			await _espera(44)
		await _espera(50)
	quit()

## Le vuelan una pierna y la otra: cómo salta, se cae, se para, se arrastra, pega y se muere.
func _piernas(calle: Calle) -> void:
	calle.prueba._falta = INF
	var t := j.tomero
	j.partida.de_dic({"vida": 6.0, "vidas": 3, "mochila": true, "escopeta": true, "con_escopeta": true, "cartuchos": 40, "c5": 12, "visto": {"c5Pelea": true}})
	for que: Array in [["poseido", "", "estira"], ["mujer", "costado", "hunde"], ["gordo", "cae", "vuelca"]]:
		calle.prueba.vacia()
		t.mirando = 1
		var z: Poseido
		for e in calle.enemigos:
			if e.tipo == que[0] and e.zona == "piso":
				z = e as Poseido
				break
		z.volver(true)
		z.vida = 9
		z.x = t.centro() + 100.0
		z.visible = true
		z.hondo = 0.0
		z.despertar()
		await _espera(8)
		await _tira(z, 9.0)
		await _espera(80)
		if que[1] != "":
			z.tumba(1, 60.0)
			z._caida = que[1]
			z.cara = -1
			await _espera(130)
		await _tira(z, 9.0)
		await _espera(60)
		z.x = minf(z.x, t.centro() + 45.0)
		await _espera(75)
		z.vida = 1
		z.herir(9, Vector2(z.x, Datos.PISO - 7.0), 1, false, true)
		z._caida = que[2]
		await _espera(75)
	quit()

func _tira(z: Poseido, alto: float) -> void:
	_tecla(KEY_X, true)
	await _espera(9)
	j.tomero.angulo = atan2(alto - (Datos.PISO - j.tomero.boca().y), z.x - 8.0 - j.tomero.boca().x)
	_tecla(KEY_X, false)
	await _espera(4)
