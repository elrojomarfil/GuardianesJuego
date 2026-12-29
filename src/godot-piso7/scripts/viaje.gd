class_name Viaje
extends Cap5
## Cap. 5, entre el campamento y la calle: la camioneta de los voluntarios por la Costanera, al lado del canal. Se maneja de costado: arriba y abajo
## cambian de carril, adelante y atrás aceleran y frenan, y ACCIÓN es el Tomero que tira por la ventanilla. El soldado tira solo, desde atrás.
## Los poseídos se pueden atropellar, pero cada uno rompe algo. Llegue como llegue, después viene el choque (calle.gd). Lo modelan
## herramientas/camioneta.py y herramientas/modelar_viaje.py.

const TRAMO := 480.0
const LARGO := 12300.0
const CARRILES := [-30.0, 30.0] ## el de acá y el de allá
const MEDIO := 60.0 ## la mitad del largo de la camioneta
const RADIO := 13.0
## [dónde, en qué carril, qué]. Siempre queda por dónde pasar, o a quién tirarle.
const RECORRIDO := [[910, 0, "mujer"], [1260, 1, "auto0"], [1600, 0, "poseido"], [1670, 0, "mujer"], [2060, 0, "contenedor"], [2160, 1, "poseido"], [2540, 1, "gomas"], [2860, 0, "auto1"], [2900, 1, "caja"],
	[3310, 1, "bondi"], [3240, 0, "gordo"], [3550, 0, "poseido"], [3920, 0, "valla"], [4000, 0, "mujer"], [4070, 1, "poseido"], [4440, 1, "auto2"], [4750, 0, "tronco"], [5080, 1, "poseido"], [5140, 1, "gordo"], [5210, 0, "gomas"],
	[5640, 0, "bondi"], [5590, 1, "mujer"], [5710, 1, "poseido"], [5810, 1, "mujer"], [6200, 1, "auto1"], [6240, 0, "caja"], [6580, 0, "auto0"], [6910, 1, "valla"], [6950, 0, "poseido"], [7020, 0, "mujer"], [7080, 1, "marido"],
	[7480, 0, "contenedor"], [7560, 1, "gordo"], [7920, 1, "tronco"], [8260, 0, "auto2"], [8280, 1, "poseido"], [8590, 1, "bondi"], [8580, 0, "valla"], [8710, 0, "mujer"], [9170, 0, "gomas"], [9220, 1, "caja"], [9580, 1, "auto0"], [9910, 0, "auto1"],
	[10200, 0, "poseido"], [10220, 1, "mujer"], [10270, 0, "gordo"], [10320, 1, "poseido"], [10370, 0, "mujer"], [10420, 1, "marido"], [10460, 1, "poseido"], [10870, 1, "contenedor"], [11200, 0, "tronco"], [11230, 1, "poseido"], [11570, 1, "auto2"], [11660, 0, "mujer"], [11740, 0, "poseido"]]
const FICHA := { ## cuánto rompe, cuánto mide de medio largo, cuánto la frena, si sale despedido
	"auto0": [3, 54, 0.35, true], "auto1": [3, 54, 0.35, true], "auto2": [3, 54, 0.35, true], "contenedor": [2, 36, 0.45, true], "bondi": [3, 142, 0.3, false], "tronco": [3, 50, 0.35, false], "gomas": [2, 22, 0.7, true], "valla": [1, 30, 0.8, true]}
const ORDEN := [0, 1, 2, 3, 4, 2, 0, 3, 1, 4]
const HORDA := 10080.0

var _x := 0.0 ## el medio de la camioneta
var _z := 0.0
var _carril := 1
var _v := 0.0
var _aguante := 0.0
var _giro := 0.0 ## lo que rodaron las ruedas
var _golpe := 0.0 ## cuánto falta para que otro golpe cuente
var _salta := 0.0
var _sube := 0.0 ## a qué velocidad salta
var _tiro := 0.0
var _tiro_soldado := 1.5
var _destello := 0.0
var _destello_s := 0.0
var _fin := -1.0
var _humo := 0.0
var _dice := ""
var _dice_t := 0.0
var _suelta_palanca := true ## hay que volver al medio para cambiar otra vez de carril
var _partes := {} ## la carrocería y las ruedas
var _estorbos: Array[Dictionary] = []
var _van: Array[Dictionary] = [] ## los poseídos: son dibujos, no pelean
var _adentro: Array[Gente] = []
var _tomero: Gente
var _soldado: Gente
var _ojos: Array[MeshInstance3D] = []

func _init() -> void:
	numero = VIAJE

func exterior() -> bool:
	return true

func camara() -> Vector2:
	return Vector2(-900, LARGO + 2400)

func baja_ojo() -> float: # más alto, para que se separen los carriles y se vea el canal
	return -26.0

func paredes() -> Vector2:
	return Vector2(-2000, LARGO + 3000)

func limites() -> Vector2:
	return paredes()

func foco() -> float: # la cámara va atrás: se le suma lo que se atrasa
	return _x + 84.0 + _v * 0.5

func punto() -> Array:
	return ["piso", -200.0, 1]

func musica() -> String:
	return ""

func se_ve(_tipo: String) -> bool:
	return false # lo que trae la malla son moldes: se ven las copias

## Otra vez lo mismo, en otro lado.
func _copia(tipo: String) -> Node3D:
	for g in _grupos:
		if g.tipo == tipo:
			var n: Node3D = (g.nodo as Node3D).duplicate()
			n.visible = true
			$Habitaciones.add_child(n)
			return n
	return null

func _puebla() -> void:
	_pone_cielo() # va para el norte: de frente se mira al oeste
	for i in ceili((LARGO + 2400.0) / TRAMO) + 2:
		_copia("tramo%d" % ORDEN[i % ORDEN.size()]).position = Datos.p3((i - 2) * TRAMO, 0, 0)
	for p: String in ["auto", "auto-r0", "auto-r1"]:
		_partes[p] = _copia(p)
	var fuego := ShaderMaterial.new()
	fuego.shader = load("res://shaders/fuego.gdshader")
	materiales.append(fuego)
	for q: Array in RECORRIDO:
		if FICHA.has(q[2]) or q[2] == "caja":
			var n := _copia(q[2])
			_estorbos.append({"x": float(q[0]), "z": float(CARRILES[q[1]]), "que": q[2], "nodo": n, "casa": q})
			if q[2] == "gomas":
				var llama := MeshInstance3D.new()
				var m := QuadMesh.new()
				m.size = Vector2(30, 42)
				llama.mesh = m
				llama.material_override = fuego
				llama.position = Vector3(0, -Datos.PISO + 32.0, 2)
				n.add_child(llama)
		else:
			var z := SpriteMundo.new()
			z.preparar("poseidos", load("res://arte/poseidos.png"), load("res://arte/poseidos-n.png"), Color(1, 1, 0), j.vp_sil)
			if j.ajustes.pelea_3d:
				Poseido.viste_3d(z, q[2])
			z.silueta.visible = false
			add_child(z)
			materiales.append(z.material_override)
			_van.append({"casa": q, "tipo": q[2], "dib": z})
	for q: Array in [["ventana_pibe", 21.0, -9.0], ["ventana_voluntaria", 37.0, -9.0], ["ventana_chofer", 66.0, 9.0]]:
		_adentro.append(_uno_adentro(q[0], q[1], q[2], 42.0))
	_tomero = _uno_adentro("ventana_tomero_0", 63.0, -27.0, 41.0)
	_tomero.sumar_hoja("fal", load("res://arte/fal.png"), load("res://arte/fal-n.png"))
	_soldado = _uno_adentro("ventana_soldado_0", 22.0, -27.0, 42.0)
	for g in _grupos:
		(g.nodo as Node3D).visible = false

## a: a cuánto de la cola. b: hacia el fondo, desde el medio. alto: el borde de la ventanilla.
func _uno_adentro(cual: String, a: float, b: float, alto: float) -> Gente:
	var g := _cosa(cual, 0.0, 0.0)
	g.pie = 0.0
	g.alto = alto
	g.set_meta("asiento", [a - MEDIO, b])
	return g

func _acomoda() -> void:
	_x = -330.0
	_carril = 1
	_z = CARRILES[1]
	_v = 90.0
	_aguante = j.ajustes.viaje_aguante
	_fin = -1.0
	_golpe = 0.0
	_dice = ""
	for o in _estorbos:
		o.merge({"x": float(o.casa[0]), "z": float(CARRILES[o.casa[1]]), "vx": 0.0, "vz": 0.0, "gira": 0.0, "a": 0.0, "y": 0.0, "vy": 0.0, "ya": false}, true)
		(o.nodo as Node3D).visible = true
	for i in _van.size():
		var z := _van[i]
		z.merge({"x": float(z.casa[0]), "z": float(CARRILES[z.casa[1]]) + [-7.0, 5.0, 0.0, 9.0][i % 4], "vida": 2 if z.tipo == "gordo" else 1, "t": i * 0.37, "modo": "camina", "vx": 0.0, "vy": 0.0, "y": 0.0}, true)
	_acomoda_dibujos()

# ---------- manejar ----------

func antes(e: Dictionary) -> void:
	if _x > 0.0 and _fin < 0.0:
		_maneja(e, get_process_delta_time())
	j.hud.vuelo = {"ruta": true, "va": clampf(_x / LARGO, 0.0, 1.0), "aguante": _aguante, "de": j.ajustes.viaje_aguante, "manda": _x > 0.0 and _fin < 0.0, "boton": "TIRAR", "dice": _dice, "seve": clampf(_dice_t, 0.0, 1.0)}

func _maneja(e: Dictionary, dt: float) -> void:
	var c := j.ajustes
	var p: Vector2 = e.palanca
	var meta := c.viaje_vel + (c.viaje_max - c.viaje_vel) * clampf(p.x * 1.45, 0.0, 1.0) - (c.viaje_vel - c.viaje_min) * clampf(-p.x * 1.45, 0.0, 1.0)
	_v = move_toward(_v, meta, dt * (c.viaje_frena if meta < _v else c.viaje_acelera))
	if absf(p.y) < 0.35:
		_suelta_palanca = true
	elif _suelta_palanca and absf(p.y) > 0.55:
		_suelta_palanca = false
		_cambia(1 if p.y < 0.0 else 0)
	if e.salto: # la flecha de arriba, en el teclado, y el botón
		_cambia(1)
	if (e.accion or e.accion_toco) and _tiro <= 0.0:
		_tira()

func _cambia(a: int) -> void:
	if a != _carril:
		_carril = a
		_sube = maxf(_sube, 14.0)

## Le tira al primero que tenga adelante, en su carril.
func _tira() -> void:
	_tiro = j.ajustes.viaje_espera
	_destello = 1.0
	j.sonido.toca("fal", 0.7)
	_le_da(_blanco(MEDIO * 0.6, 340.0, _z, 26.0), 1)

func _blanco(desde: float, hasta: float, z: float, ancho_: float) -> Dictionary:
	var mejor := {}
	for q in _van:
		var d: float = q.x - _x
		if q.modo == "camina" and d > desde and d < hasta and absf(q.z - z) < ancho_ and (mejor.is_empty() or absf(d) < absf(mejor.x - _x)):
			mejor = q
	return mejor

func _le_da(q: Dictionary, hacia: int) -> void:
	if q.is_empty():
		return
	q.vida -= 1
	manchas.salpica(q.x, Datos.PISO - 34.0, 8, 0.8, "poseido")
	if q.vida <= 0:
		_lo_baja(q, "sincabeza" if randf() < 0.4 else "vuela", hacia * 60.0, 60.0)

func _lo_baja(q: Dictionary, como: String, vx: float, vy: float) -> void:
	q.modo = como
	q.t = 0.0
	q.vx = vx
	q.vy = vy
	j.sonido.toca_en("muere", q.x, 0.7)

func _dicen(s: String) -> void:
	_dice = s
	_dice_t = 3.2

func _rompe(cuanto: float) -> void:
	_aguante = maxf(0.0, _aguante - cuanto)
	if _aguante <= 0.0 and _fin < 0.0:
		_fin = 0.0
		j.partida.visto.c5Rota = true
		_dicen("CHOFER: ¡No responde!")

# ---------- lo que pasa ----------

func _historia(dt: float) -> void:
	j.josefa.px = _x
	_dice_t -= dt
	if j._negro > 0.9 and _x < -320.0 or j.hud.capitulo_t >= 0.0:
		_acomoda_dibujos()
		return
	var antes := _x
	if _fin >= 0.0:
		_fin += dt
		if _aguante <= 0.0:
			_v = move_toward(_v, 120.0, dt * 90.0)
	elif _x < 0.0:
		_v = move_toward(_v, j.ajustes.viaje_vel, dt * 120.0)
	_x += _v * dt
	_giro += _v * dt / RADIO
	_z = move_toward(_z, CARRILES[_carril], dt * j.ajustes.viaje_dobla)
	_golpe = maxf(0.0, _golpe - dt)
	_tiro = maxf(0.0, _tiro - dt)
	_destello = maxf(0.0, _destello - dt * 9.0)
	_destello_s = maxf(0.0, _destello_s - dt * 9.0)
	_sube -= _salta * 260.0 * dt + _sube * 7.0 * dt
	if randf() < dt * 2.2: # la calle está rota
		_sube += randf_range(6.0, 13.0)
	_salta += _sube * dt
	j.sonido.sigue("auto-motor", _x, 0.8, 0.72 + _v / 520.0)
	if antes < 0.0 and _x >= 0.0 and not j.partida.visto.get("c5Manejo", false):
		j.partida.visto.c5Manejo = true
		j.hud.tutorial("manejo")
	if antes < 60.0 and _x >= 60.0:
		_dicen("CHOFER: Por la Costanera llegamos. Agárrense.")
	if antes < HORDA - 330.0 and _x >= HORDA - 330.0 and _fin < 0.0:
		_dicen("SOLDADO: ¡No frenes!")
		j.sonido.toca("grito-lejos")
	_poseidos(dt)
	_contra_que(dt)
	_el_soldado(dt)
	_humea(dt)
	_acomoda_dibujos()
	if (_x > LARGO and _fin < 0.0) or (_fin > 2.2 and _aguante <= 0.0 and _fin < 90.0):
		_llega()

func _llega() -> void:
	_fin = 90.0
	var bien := _aguante >= j.ajustes.viaje_aguante * 0.6
	if bien:
		j.partida.balas_fal += j.ajustes.viaje_premio
	elif _aguante <= 0.0:
		j.partida.vida = maxf(2.0, j.partida.vida - 1.0)
	j.va_a_cap5(CALLE, 10)
	if bien:
		j.luego(1.6, func() -> void: j.hud.avisar("LLEGARON ENTEROS · +%d BALAS DE FAL" % j.ajustes.viaje_premio))

func _poseidos(dt: float) -> void:
	for q in _van:
		if absf(q.x - _x) > 900.0:
			continue
		q.t += dt
		if q.modo == "camina":
			q.x -= 13.0 * dt
			q.z = move_toward(q.z, _z, dt * 3.0) # se le van encima, despacio
			if _fin < 90.0 and absf(q.x - _x) < MEDIO + 6.0 and absf(q.z - _z) < 27.0:
				_atropella(q)
		elif q.modo != "sincabeza" and q.modo != "cae":
			q.x += q.vx * dt
			q.vy -= 420.0 * dt
			q.y = maxf(0.0, q.y + q.vy * dt)
			if q.y <= 0.0:
				q.vx = move_toward(q.vx, 0.0, 300.0 * dt)

func _atropella(q: Dictionary) -> void:
	_lo_baja(q, "vuela", _v * 1.05 + 20.0, 60.0 + _v * 0.32)
	q.z += 16.0 if q.z > _z else -10.0
	manchas.salpica(q.x, Datos.PISO - 28.0, 22, 1.2, "poseido")
	j.sonido.toca_en("golpe", q.x, 1.0)
	j.sacudir(0.25)
	_sube += 16.0
	_v *= 0.72 if q.tipo == "gordo" else 0.86
	_rompe(2.0 if q.tipo == "gordo" else 1.0)

func _contra_que(dt: float) -> void:
	for o in _estorbos:
		if absf(o.x - _x) > 900.0 and not o.ya:
			continue
		if o.ya and (o.vx != 0.0 or o.y > 0.0):
			o.x += o.vx * dt
			o.z += o.vz * dt
			o.a += o.gira * dt
			o.vy -= 420.0 * dt
			o.y = maxf(0.0, o.y + o.vy * dt)
			o.vx = move_toward(o.vx, 0.0, 210.0 * dt)
			o.vz = move_toward(o.vz, 0.0, 70.0 * dt)
			o.gira = move_toward(o.gira, 0.0, 2.2 * dt)
		if o.ya or _fin >= 0.0 or absf(o.z - _z) > 40.0:
			continue
		if o.que == "caja":
			if absf(o.x - _x) < MEDIO + 10.0:
				o.ya = true
				(o.nodo as Node3D).visible = false
				_aguante = minf(j.ajustes.viaje_aguante, _aguante + j.ajustes.viaje_arregla)
				j.sonido.toca("agarra")
				_dicen("PIBE: ¡La agarré! Hay alambre y cinta.")
			continue
		var f: Array = FICHA[o.que]
		if absf(o.x - _x) < MEDIO + float(f[1]):
			_choca(o, f)

func _choca(o: Dictionary, f: Array) -> void:
	if _golpe > 0.0 and not f[3]:
		return
	var lado := 1.0 if o.z > 0.0 else -1.0
	o.ya = true
	if f[3]:
		o.vx = _v * 1.1 + 40.0
		o.vz = lado * (26.0 if o.que.begins_with("auto") else 40.0)
		o.gira = lado * randf_range(1.2, 2.4)
		o.vy = 50.0 if o.que.begins_with("auto") else 130.0
	else: # a eso no lo mueve: rebota al otro carril
		_carril = 1 - int(o.casa[1])
		_z = lerpf(_z, CARRILES[_carril], 0.5)
	j.sacudir(0.3 if f[0] == 1 else 0.7)
	j.sonido.toca("choque" if f[0] > 1 else "golpe", 0.5)
	for i in 14:
		manchas.suelta(Vector3(_x + MEDIO, Datos.PISO - randf_range(8, 30), _z + randf_range(-20, 20)), Vector3(randf_range(-60, 240), randf_range(-150, 20), randf_range(-60, 60)), randf_range(1, 2.4), Color(1.0, 0.7, 0.3), 0.5, 1.0, 1.6)
	_sube += 20.0
	_v *= f[2]
	_golpe = 0.8
	_rompe(float(f[0]))

func _el_soldado(dt: float) -> void:
	_tiro_soldado -= dt
	if _tiro_soldado > 0.0 or _x < 0.0:
		return
	var q := _blanco(-260.0, 240.0, CARRILES[1 - _carril], 26.0) # cuida el otro carril y lo que quedó atrás
	if q.is_empty():
		return
	_tiro_soldado = randf_range(1.5, 2.6)
	_soldado.cara = 1 if q.x > _x else -1
	_destello_s = 1.0
	j.sonido.toca("fal", 0.35)
	_le_da(q, _soldado.cara)

## El polvo de las ruedas, y el humo del motor cuando está muy golpeada.
func _humea(dt: float) -> void:
	_humo -= dt
	if _humo > 0.0:
		return
	_humo = 0.05
	manchas.suelta(Vector3(_x - 42.0, Datos.PISO - 3.0, _z + randf_range(-24, 24)), Vector3(_v * 0.35, randf_range(-26, -6), 0), randf_range(1.2, 3.0), Color(0.3, 0.29, 0.28), 0.7, 0.05)
	var roto: float = 1.0 - _aguante / j.ajustes.viaje_aguante
	if roto > 0.45 and randf() < roto:
		var g := randf_range(0.12, 0.3)
		manchas.suelta(Vector3(_x + randf_range(34, 54), Datos.PISO - 42.0, _z + randf_range(-14, 14)), Vector3(_v * 0.5, randf_range(-70, -30), 0), randf_range(2.0, 5.0), Color(g, g, g), 1.1, -0.1)

func _acomoda_dibujos() -> void:
	var cabecea := clampf((j.ajustes.viaje_vel - _v) * 0.00012, -0.02, 0.02)
	for p: String in _partes:
		var n: Node3D = _partes[p]
		var d: float = {"auto": 0.0, "auto-r0": 30.0 - MEDIO, "auto-r1": 97.0 - MEDIO}[p]
		n.position = Datos.p3(_x + d, -_salta if p == "auto" else Datos.PISO - RADIO, _z)
		n.rotation.z = cabecea if p == "auto" else -_giro
		n.rotation.y = (CARRILES[_carril] - _z) * 0.0016 if p == "auto" else 0.0
	for g in gente:
		var a: Array = g.get_meta("asiento")
		g.x = _x + float(a[0])
		g.hondo = _z + float(a[1])
		g._hondo = g.hondo
		g.alto = (41.0 if g == _tomero else 42.0) + _salta
	_tomero.quien = "ventana_tomero%s_%d" % ["cuero" if j.partida.campera else "", 1 if _destello > 0.45 else 0]
	_soldado.quien = "ventana_soldado_%d" % (1 if _destello_s > 0.45 else 0)
	_adentro[2].quien = "ventana_chofer"
	for o in _estorbos:
		var n: Node3D = o.nodo
		n.position = Datos.p3(o.x, -o.y, o.z)
		n.rotation.y = o.a
	for q in _van:
		var s: SpriteMundo = q.dib
		s.visible = absf(q.x - _x) < 700.0
		if not s.visible:
			continue
		var n: Array = {"camina": ["camina", 8, 7.0], "vuela": ["vuela", 6, 11.0], "sincabeza": ["sincabeza", 7, 10.0]}[q.modo]
		var i := int(q.t * n[2])
		var k := "%s_%s_%d" % [q.tipo, n[0], i % int(n[1]) if q.modo == "camina" else mini(i, int(n[1]) - 1)]
		if j.ajustes.pelea_3d:
			k = Poseido.cuadro_suelto(q.tipo, q.modo, q.t, int(q.casa[0]) / 10, 8.0 / 7.0)
		s.hondo = q.z
		s.poner(k, q.x - s.medida(k)[2] / 2.0, Datos.PISO + 3.0 - s.medida(k)[3] - q.y, true)

# ---------- la luz ----------

func luces(pone: Callable) -> void:
	var medio := j.cam_x + j.ancho / 2.0
	if _destello > 0.0:
		pone.call(Vector3(_x + 44.0, Datos.PISO - 52.0, _z - 34.0), 230.0, Vector3(5, 3.6, 2) * _destello, 1.0)
	if _destello_s > 0.0:
		pone.call(Vector3(_x - 38.0 + 32.0 * _soldado.cara, Datos.PISO - 56.0, _z - 34.0), 180.0, Vector3(4, 2.9, 1.6) * _destello_s, 1.0)
	pone.call(Vector3(_x + 104.0, Datos.PISO - 24.0, _z), 150.0, Vector3(1.7, 1.5, 1.05), 0.9)
	pone.call(Vector3(_x + 210.0, Datos.PISO - 34.0, _z), 170.0, Vector3(1.9, 1.7, 1.2), 0.9)
	for o in _estorbos:
		if o.que == "gomas" and absf(o.x - medio) < j.ancho / 2.0 + 160.0:
			pone.call(Vector3(o.x, Datos.PISO - 34.0, o.z - 10.0), 190.0, Vector3(3.6, 1.6, 0.55) * (0.86 + 0.14 * sin(j.tiempo * 11.0 + o.x)), 0.6)
	pone.call(Vector3(_x - 66.0, Datos.PISO - 28.0, _z - 10.0), 60.0, Vector3(1.6, 0.2, 0.14), 0.4)

func brillos() -> Array:
	var k := 400.0 / (400.0 + _z)
	var y := 58.0 + (Datos.PISO - 30.0 - 58.0) * k
	return [[Vector2(j.cam_x + j.ancho / 2.0 + (_x + 62.0 - j.cam_x - j.ancho / 2.0) * k, y), 13.0, Color(0.5, 0.44, 0.3)]]

func luz() -> Dictionary:
	var d := _luz_de_afuera(0.06, Vector3(60, 50, -34), Vector3(1.0, 0.72, 0.38), 106.0)
	d.uNiebla.x = 0.0005
	return d
