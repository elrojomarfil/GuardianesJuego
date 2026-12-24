class_name Calle
extends Cap5
## Cap. 5, segunda parte: la calle hasta el Hospital Central, y después la que sigue para el Centro, con Clara. Lo modela
## herramientas/modelar_cap5.py. En partida.c5: 10 van en el auto, 11 chocaron, 12 se separaron, 13 ya está con el perro; 30 sale del hospital
## con Clara, 31 se oye la campana.

const CHOQUE := 1290.0
const BOCACALLE := 1760.0
const PERRO := 2640.0
const HOSPITAL_X := 3500.0
const CAMPANA := 5330.0
const FINAL := 5860.0
const FAROLES := [180.0, 1080.0, 1980.0, 2880.0, 3330.0, 4080.0, 4680.0, 5580.0]
const FUEGOS := [640.0, 1560.0, 2380.0, 3060.0, 4220.0, 5110.0]

var chofer: Gente
var pibe: Gente
var voluntaria: Gente
var _auto := -340.0 ## por dónde va el auto
var _trompeta := -1.0 ## hace cuánto suena
var _choco := false
var _alba := 0.0
var _escena := -1.0 ## con el perro
var _fin := -1.0
var _dobla := 0.0
var _fuegos: Array[MeshInstance3D] = []
var _asientos: Array[Gente] = [] ## los que se ven por las ventanillas del auto

func _init() -> void:
	numero = CALLE

func exterior() -> bool:
	return true

func camara() -> Vector2:
	return Vector2(-480, 6260)

## Frente al Hospital Central: 1 adentro del jardín, 0 en el resto de la calle.
func _frente() -> float:
	return smoothstep(820.0, 420.0, absf(j.cam_x + j.ancho / 2.0 - HOSPITAL_X))

func baja_ojo() -> float: # para que el edificio entre entero
	return 59.0 * _frente()

func paredes() -> Vector2:
	return Vector2(-900, 6800)

func limites() -> Vector2:
	match va_por:
		11, 12: return Vector2(1340, PERRO - 60.0 if not j.partida.perro and _escena >= 0.0 else PERRO + 60.0)
		13: return Vector2(1340, HOSPITAL_X + 260.0)
	return Vector2(HOSPITAL_X - 60.0, 6200)

func _puebla() -> void:
	_pone_cielo()
	var fuego := ShaderMaterial.new()
	fuego.shader = load("res://shaders/fuego.gdshader")
	var llama := QuadMesh.new()
	llama.size = Vector2(24, 34)
	for x: float in FUEGOS:
		var n := MeshInstance3D.new()
		n.mesh = llama
		n.material_override = fuego
		n.position = Datos.p3(x, Datos.PISO - 38.0, 34)
		add_child(n)
		_fuegos.append(n)
		var t := MeshInstance3D.new()
		var c := CylinderMesh.new()
		c.top_radius = 9.0
		c.bottom_radius = 9.0
		c.height = 24.0
		c.radial_segments = 10
		t.mesh = c
		t.material_override = _pinta(Color8(96, 58, 40))
		t.position = Datos.p3(x, Datos.PISO - 12.0, 34)
		add_child(t)
	materiales.append(fuego)
	for q: Array in [["ventana_chofer", 3.0], ["ventana_pibe", -19.0], ["ventana_voluntaria", -38.0]]:
		var g := _cosa(q[0], 0.0, -17.0)
		g.pie = 0.0
		g.alto = 27.0
		g.set_meta("asiento", q[1])
		_asientos.append(g)
	chofer = _alguien("chofer", 1190, 1, 0.0, "CHOFER")
	voluntaria = _alguien("voluntaria", 1240, 1, 6.0, "VOLUNTARIA")
	pibe = _alguien("pibe", 1410, -1, 5.0, "PIBE")
	for q: Array in [["poseido", 1700.0], ["mujer", 1770.0], ["poseido", 1830.0]]:
		_uno("cruce%d" % enemigos.size(), q[0], q[1], "cruce", -1, 900.0)
	_uno("solo0", "gordo", 2090, "ida")
	_uno("solo1", "mujer", 2300, "ida", 1, 150.0)
	for q: Array in [["poseido", PERRO - 44.0, 1], ["mujer", PERRO - 74.0, 1], ["poseido", PERRO + 46.0, -1]]:
		_uno("perro%d" % enemigos.size(), q[0], q[1], "perro", q[2], 96.0)
	_uno("tirado0", "marido", 3010, "ida")
	_uno("solo2", "mujer", 3130, "ida", 1, 150.0)
	_uno("tirado1", "marido", 3330, "ida")
	for q: Array in [["poseido", 3790], ["marido", 4020], ["mujer", 4210], ["gordo", 4460], ["marido", 4700], ["mujer", 4900], ["poseido", 5080]]:
		_uno("vuelta%d" % enemigos.size(), q[0], q[1], "vuelta", -1 if enemigos.size() % 2 else 1, 160.0)
	for i in 6:
		_uno("campana%d" % i, ["poseido", "mujer", "gordo"][i % 3], CAMPANA - 330.0 + i * 47.0 + (i % 2) * 19.0, "campana", 1)
	for i in 6:
		_uno("ruido%d" % i, ["poseido", "mujer", "poseido"][i % 3], 0, "ruido", 1, 900.0)

func _pinta(c: Color) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/mancha.gdshader")
	m.set_shader_parameter("uTinte", c)
	m.set_shader_parameter("uSuelto", 1.0)
	materiales.append(m)
	return m

func se_ve(tipo: String) -> bool:
	match tipo:
		"auto": return va_por == 10 and not _choco
		"chocado": return va_por > 10 or _choco
	return true

func mover_puertas(dt: float) -> void:
	super(dt)
	for g in _grupos:
		if g.tipo == "auto":
			(g.nodo as Node3D).position = Datos.p3(_auto, sin(j.tiempo * 23.0) * 0.5, 0)

func _acomoda() -> void:
	var n := va_por
	_auto = -340.0
	_trompeta = -1.0
	_choco = false
	_escena = -1.0
	_fin = -1.0
	_alba = 0.0 if n < 30 else 0.1
	for g: Gente in [chofer, pibe, voluntaria]:
		g.visible = n == 11
	chofer.planta_en(1366, 1)
	voluntaria.planta_en(1440, -1)
	pibe.planta_en(1466, -1)
	var t := "vuelta" if n >= 30 else "ida"
	for q: String in ([t, "perro"] if n < 13 else [t]):
		_larga(q, false)
	for e in enemigos: # los de la ida no están a la vuelta
		if n >= 30 and e.get_meta("tanda") in ["ida", "cruce", "perro"]:
			e.modo = "nada"
			e.visible = false

func punto() -> Array:
	match va_por:
		10, 11: return ["piso", 1402.0, 1]
		12: return ["piso", 2000.0 if j.josefa.centro() > 2000.0 and j.josefa.centro() < 2900.0 else 1500.0, 1]
		13: return ["piso", 2700.0, 1]
	return ["piso", 4300.0 if j.josefa.centro() > 4400.0 and j.josefa.centro() < 6200.0 else HOSPITAL_X + 6.0, 1]

func musica() -> String:
	return "" if va_por in [10, 31] else "camino"

func foco() -> float:
	return _auto + 70.0 if va_por == 10 and not _choco else INF

func ocupado() -> bool:
	return _escena >= 0.0

# ---------- la historia ----------

func _historia(dt: float) -> void:
	for g in _asientos:
		g.visible = va_por == 10 and not _choco
		g.x = _auto + float(g.get_meta("asiento"))
	if va_por == 10:
		_en_el_auto(dt)
		return
	if va_por >= 30:
		_alba = move_toward(_alba, 0.1 + 0.26 * clampf((j.josefa.centro() - HOSPITAL_X) / (FINAL - HOSPITAL_X), 0.0, 1.0), dt * 0.03)
	if _escena >= 0.0:
		_con_el_perro(dt)
	elif va_por < 13 and va_por >= 11 and not j.partida.perro: # arrinconado contra el contenedor
		j.perro.muestra("miedo" if fmod(j.tiempo, 3.4) < 2.2 else "ladra", PERRO, -1 if fmod(j.tiempo, 5.0) < 2.8 else 1, dt)
		if absf(j.josefa.centro() - PERRO) < 420.0 and fmod(j.tiempo, 3.4) < dt:
			j.sonido.toca_en("perro-ladra", PERRO, 0.8)
	if j.josefa.quieta or not j.josefa.viva():
		return
	var x := j.josefa.centro()
	match va_por:
		11:
			for q: Array in [[voluntaria, -34.0], [pibe, 40.0], [chofer, -72.0]]:
				var g: Gente = q[0]
				if absf(x + q[1] - g.x) > 30.0 and x > 1420.0:
					g.va(x + q[1], absf(x + q[1] - g.x) > 60.0)
			if x > 1590.0:
				_se_separan()
		12:
			if not _quedan("perro") and x > PERRO - 150.0:
				_escena = 0.0
		30:
			if x > HOSPITAL_X + 150.0 and not j.partida.visto.get("c5ClaraAnda", false):
				j.partida.visto.c5ClaraAnda = true
				j.hud.decir("c5ClaraAnda")
			if x > CAMPANA:
				_la_campana()
		31:
			if x > FINAL and _fin < 0.0:
				_fin = 0.0
				j.fin_del_capitulo(5)

func _en_el_auto(dt: float) -> void:
	if _choco or j._negro > 0.9 and _auto < -330.0:
		return
	_auto += dt * 176.0
	j.josefa.px = _auto + 60.0 # la cámara vuelve a él donde chocan
	j.sonido.sigue("auto-motor", _auto, 0.9, 1.0 + 0.04 * sin(j.tiempo * 1.7))
	var antes := _auto - dt * 176.0
	if antes < -150.0 and _auto >= -150.0:
		j.hud.decir("c5Auto")
	if antes < 760.0 and _auto >= 760.0: # suena en el cielo. Nadie dice nada
		j.hud.callar()
		_trompeta = 0.0
		j.sonido.toca("trompeta")
	if _trompeta >= 0.0:
		_trompeta += dt
		if _trompeta > 0.7: # el chofer mira para arriba, y no mira más la calle
			_asientos[0].quien = "ventana_chofer_mira"
	if _auto >= CHOQUE - 60.0:
		_choco = true
		j.sacudir(1.2)
		j.sonido.toca("choque")
		j._negro = 1.0
		j._negro_meta = 1.0
		j.luego(2.6, func() -> void:
			if va_por != 10:
				return
			_sigue(11)
			acomodar()
			pone_al_llegar()
			j._negro_meta = 0.0
			j.sonido.musica(musica())
			j.despues(1.2, _di("c5Choque")))

func _se_separan() -> void:
	_larga("cruce")
	_sigue(12)
	for e: Enemigo in _de("cruce"): # salen de la calle de costado
		e.hondo = 130.0 + randf() * 70.0
	j.hud.decir("c5Sigan", func() -> void:
		for g: Gente in [chofer, voluntaria, pibe]:
			g.va(j.josefa.centro() - 420.0 - randf() * 60.0, true, func() -> void: g.visible = false))

## Los sacó de encima: el perro se acerca, y le pone nombre.
func _con_el_perro(dt: float) -> void:
	var antes := _escena
	_escena += dt
	var x := j.josefa.centro()
	var lado := 1 if PERRO > x else -1
	j.josefa.quieta = true
	if _escena < 1.2:
		j.perro.muestra("quieto", PERRO, -lado, dt)
	elif absf(j.perro.x - x) > 32.0:
		j.perro.muestra("camina", move_toward(j.perro.x, x + lado * 31.0, 34.0 * dt), -lado, dt)
		_dobla = _escena
	elif _escena < _dobla + 1.8:
		j.perro.muestra("huele", j.perro.x, -lado, dt)
	else:
		j.perro.muestra("sentado", j.perro.x, -lado, dt)
		if antes < _dobla + 1.8:
			j.hud.decir("c5Perro", func() -> void: j.hud.nombrar(func(n: String) -> void:
				j.partida.nombre_perro = n
				j.partida.perro = true
				_escena = -1.0
				_sigue(13)
				j.hud.avisar("%s VA CON VOS" % n.to_upper())))

## Una campana, lejos: los de la cuadra dejan todo y van para ahí.
func _la_campana() -> void:
	_larga("campana", false)
	_sigue(31)
	j.sonido.musica("")
	for i in 5:
		j.luego(i * 2.6, func() -> void:
			if va_por == 31 and visible:
				j.sonido.toca("campana", 0.75))
	j.luego(1.4, func() -> void:
		for e in enemigos:
			if e.vivo() and e.visible:
				(e as Poseido).llama = 9000.0)

func lugares() -> Array:
	match va_por:
		13: return [[HOSPITAL_X, "ENTRAR", func() -> void: j.va_a_cap5(HOSPITAL, 20)]]
		30: return [[HOSPITAL_X, "GUARDIA", _cerrada]]
	return []

# ---------- la luz ----------

func _titila(i: int) -> float:
	return 0.86 + 0.09 * sin(j.tiempo * 7.0 + i * 5.0) + 0.05 * sin(j.tiempo * 17.0 + i * 3.0)

func _enciende(i: int) -> float: # uno de cada tres falla
	return 1.0 if i % 3 != 1 or sin(j.tiempo * 9.0 + i) * sin(j.tiempo * 3.1) < 0.5 else 0.2

func luces(pone: Callable) -> void:
	var medio := j.cam_x + j.ancho / 2.0
	if va_por == 10 and not _choco:
		pone.call(Vector3(_auto + 110.0, Datos.PISO - 20.0, 4), 150.0, Vector3(3.0, 2.6, 1.8), 0.9)
	for i in FUEGOS.size():
		if absf(FUEGOS[i] - medio) < j.ancho / 2.0 + 180.0:
			pone.call(Vector3(FUEGOS[i], Datos.PISO - 34.0, 26), 180.0, Vector3(3.6, 1.6, 0.55) * _titila(i), 0.6)
	for i in FAROLES.size():
		if absf(FAROLES[i] - medio) < j.ancho / 2.0 + 100.0:
			pone.call(Vector3(FAROLES[i], Datos.PISO - 112.0, 48), 220.0, Vector3(2.2, 1.6, 0.85) * _enciende(i), 0.3)
	if absf(HOSPITAL_X - medio) < j.ancho / 2.0 + 120.0:
		for lado: float in [-115.0, 115.0]: # los faroles de los pilares
			pone.call(Vector3(HOSPITAL_X + lado, Datos.PISO - 48.0, 110), 150.0, Vector3(1.6, 1.15, 0.62), 0.3)

func brillos() -> Array:
	var l := []
	if va_por == 10 and not _choco:
		l.append([Vector2(_auto + 55.0, Datos.PISO - 19.0), 26.0, Color(0.6, 0.52, 0.34)])
	return l

func luz() -> Dictionary:
	var d := _luz_de_afuera(_alba, Vector3(46, 50, -40), Vector3(1.0, 0.72, 0.38), 96.0)
	d.uNiebla.x = lerpf(d.uNiebla.x, 0.00025, _frente()) # que la bruma no borre el edificio
	if _trompeta >= 0.0: # el cielo se aclara mientras suena
		var k := sin(PI * clampf(_trompeta / 4.0, 0.0, 1.0)) * 0.5
		d.uAmb += Vector3(0.1, 0.3, 0.22) * k
		d.uAlba = _alba + 0.12 * k
	return d
