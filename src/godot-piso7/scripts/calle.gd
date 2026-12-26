class_name Calle
extends Cap5
## Cap. 5, segunda parte: la calle hasta el Hospital Central, y después la que sigue para el Centro, con Clara. Lo modela
## herramientas/modelar_cap5.py. En partida.c5: 10 van en el auto, 11 chocaron, 12 se separaron (se quedan peleando), 13 ya está con el perro; 30 sale del hospital
## con Clara, 31 llegaron al edificio Gómez y los rodea la horda (asedio.gd), 32 suenan las campanas de San Francisco:
## las toca Josefa, al final del Cap. 6, y se los llevan.

const CHOQUE := 1290.0
const BOCACALLE := 1760.0
const PERRO := 2640.0
const HOSPITAL_X := 3500.0
const CASA := 5400.0 ## frente al edificio Gómez, el de Espe y Josefa (Caps. 3 y 4)
const SERVICIO := 5356.0 ## su puerta de servicio, por donde salieron
const FINAL := 6000.0
const ALBA_CASA := 0.24 ## la hora a la que Josefa escapa de la basílica (Centro._hora)
const MEDIO := 60.0 ## de la cola de la camioneta al medio (ver herramientas/camioneta.py)
const RUEDA := 13.0
const ASIENTOS := [["ventana_chofer", 66.0, 9.0, 42.0], ["ventana_pibe", 21.0, -9.0, 42.0], ["ventana_voluntaria", 37.0, -9.0, 42.0], ["ventana_tomero_0", 63.0, -27.0, 41.0], ["ventana_soldado_0", 22.0, -27.0, 42.0]]
const FAROLES := [180.0, 1080.0, 1980.0, 2880.0, 3330.0, 4080.0, 4680.0, 5580.0]
const CRUCES := [[590.0, 730.0], [1692.0, 1828.0], [2894.0, 3036.0], [4162.0, 4268.0], [5030.0, 5168.0], [5745.0, 5872.0]] ## CRUZAN, en modelar_cap5.py
const FUEGOS := [640.0, 1560.0, 2380.0, 3060.0, 4220.0, 5110.0]

var chofer: Peleador
var pibe: Peleador
var voluntaria: Peleador
var soldado: Peleador
var vecino: Peleador ## el que pelea solo a la vuelta
var vecina: Gente ## la que escapa
var _auto := -340.0 ## por dónde va el auto
var _trompeta := -1.0 ## hace cuánto suena
var _choco := false
var _alba := 0.0
var _escena := -1.0 ## con el perro
var _fin := -1.0
var _dobla := 0.0
var _tan := 0 ## las campanadas que ya sonaron
var _tan_t := 0.0 ## cuánto falta para la que sigue
var _llovizna := 0.0 ## de 0 a 1
var _lejos_t := 0.0 ## los tiros que se siguen oyendo cuando los dejó
var _fuegos: Array[MeshInstance3D] = []
var negocios: Negocios ## a los que se puede entrar
var rodeo: Rodeo ## la pelea contra varios, mientras va solo hasta el perro (en prueba)
var asedio: Asedio ## la horda frente al edificio
var _asientos: Array[Gente] = [] ## los que se ven por las ventanillas del auto

func _init() -> void:
	numero = CALLE

func exterior() -> bool:
	return j == null or j.zona == "piso"

func camara() -> Vector2:
	if j.zona != "piso":
		return negocios.camara()
	return Vector2(-480, 6260)

## Frente al Hospital Central: 1 adentro del jardín, 0 en el resto de la calle.
func _frente() -> float:
	if j.zona != "piso":
		return 0.0
	return smoothstep(820.0, 420.0, absf(j.cam_x + j.ancho / 2.0 - HOSPITAL_X))

func baja_ojo() -> float: # para que el edificio entre entero
	return 59.0 * _frente()

func paredes() -> Vector2:
	if j.zona != "piso":
		return negocios.cuarto()
	return Vector2(-900, 6800)

func limites() -> Vector2:
	return rodeo.limites(_hasta_donde())

func _hasta_donde() -> Vector2:
	if j.zona != "piso":
		return negocios.cuarto() + Vector2(4, -58)
	match va_por:
		11, 12: return Vector2(1340, PERRO - 60.0 if not j.partida.perro and _escena >= 0.0 else PERRO + 60.0)
		13: return Vector2(1340, HOSPITAL_X + 260.0)
	if asedio.activo:
		return Vector2(CASA - 190.0, CASA + 190.0) # frente al edificio, que entra en la pantalla
	return Vector2(HOSPITAL_X - 60.0, 6200)

func _puebla() -> void:
	rodeo = Rodeo.new(j)
	asedio = Asedio.new(self)
	_pone_cielo("ciudad") # la calle va de oeste a este: de frente se mira al norte
	_llueve(300)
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
	for q: Array in ASIENTOS:
		var g := _cosa(q[0], 0.0, 6.0 + float(q[2]))
		g.pie = 0.0
		g.alto = q[3]
		g.set_meta("asiento", float(q[1]) - MEDIO)
		_asientos.append(g)
	_asientos[3].sumar_hoja("fal", load("res://arte/fal.png"), load("res://arte/fal-n.png"))
	negocios = Negocios.new()
	negocios.armar(self)
	chofer = _uno_que_pelea("chofer", 1190, 1, false, 0.0, "CHOFER")
	voluntaria = _uno_que_pelea("voluntaria", 1240, 1, false, 6.0, "VOLUNTARIA")
	pibe = _uno_que_pelea("pibe", 1410, -1, false, 5.0, "PIBE")
	soldado = _uno_que_pelea("soldado", 1480, 1, true, 3.0, "SOLDADO")
	vecino = _uno_que_pelea("vecino", 4420, 1, false, 2.0, "VECINO")
	vecina = _alguien("vecina", 4300, -1, 6.0)
	for q: Array in [["poseido", 1700.0], ["mujer", 1770.0], ["poseido", 1830.0], ["gordo", 1880.0], ["mujer", 1930.0], ["mujer", 1300.0], ["poseido", 1250.0]]:
		_uno("cruce%d" % enemigos.size(), q[0], q[1], "cruce", -1, 900.0)
	for q: Array in [["poseido", 1270.0], ["mujer", 1230.0], ["poseido", 1190.0], ["gordo", 1130.0]]: # los que se quedan parando ellos
		_uno("atras%d" % enemigos.size(), q[0], q[1], "atras", 1, 900.0).set_meta("solo_a_ellos", true)
	_uno("solo0", "gordo", 2200, "ida")
	_uno("solo1", "mujer", 2262, "ida", 1, 150.0)
	for q: Array in [["poseido", 1890.0], ["mujer", 1934.0], ["poseido", 2232.0]]:
		_uno("pelea%d" % enemigos.size(), q[0], q[1], "pelea", -1, 150.0)
	for q: Array in [["poseido", PERRO - 44.0, 1], ["mujer", PERRO - 74.0, 1], ["poseido", PERRO + 46.0, -1]]:
		_uno("perro%d" % enemigos.size(), q[0], q[1], "perro", q[2], 96.0)
	_uno("tirado0", "marido", 3010, "ida")
	_uno("solo2", "mujer", 3130, "ida", 1, 150.0)
	_uno("tirado1", "marido", 3330, "ida")
	for q: Array in [["poseido", 3790], ["marido", 4020], ["mujer", 4210], ["gordo", 4460], ["marido", 4700], ["mujer", 4900], ["poseido", 5080]]:
		_uno("vuelta%d" % enemigos.size(), q[0], q[1], "vuelta", -1 if enemigos.size() % 2 else 1, 160.0)
	for i in 18:
		_uno("horda%d" % i, ["poseido", "mujer", "poseido", "mujer", "gordo"][i % 5], CASA, "horda", 1, 900.0)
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
	if j.zona != "piso" or negocios.es(tipo):
		return negocios.se_ve(tipo)
	if tipo.begins_with("auto"):
		return va_por == 10 and not _choco
	if tipo.begins_with("chocado"):
		return va_por > 10 or _choco
	return true

func mover_puertas(dt: float) -> void:
	super(dt)
	for g in _grupos:
		var n: Node3D = g.nodo
		match g.tipo:
			"auto": n.position = Datos.p3(_auto, sin(j.tiempo * 23.0) * 0.5, 6)
			"auto-r0", "auto-r1":
				n.position = Datos.p3(_auto + (30.0 if g.tipo == "auto-r0" else 97.0) - MEDIO, Datos.PISO - RUEDA, 6)
				n.rotation.z = -_auto / RUEDA
	negocios.mover(_grupos)

func _acomoda() -> void:
	var n := va_por
	_auto = -340.0
	_trompeta = -1.0
	_choco = false
	_escena = -1.0
	_fin = -1.0
	_alba = 0.0 if n < 30 else 0.1 if n == 30 else ALBA_CASA
	_llovizna = 1.0 if n >= 31 else 0.0
	asedio.termina()
	asedio.cuida(n >= 31)
	if n == 31:
		asedio.empieza()
	_tan = 0
	_tan_t = 1.2
	_lejos_t = 0.0
	negocios.acomodar()
	for g in _grupo():
		g.visible = n == 11
		g.en_guardia = true
	soldado.planta_en(1486, 1)
	var ya: bool = j.partida.visto.get("c5Vecino", false)
	vecino.visible = n == 30 or n >= 31 and ya
	vecino.en_guardia = ya # hasta que se lo ve, no pelea
	vecino.planta_en(float(punto()[1]) + 46.0 if ya else 4420.0, 1)
	vecino.aguanta = 99
	vecina.visible = false
	chofer.planta_en(1366, 1)
	voluntaria.planta_en(1440, -1)
	pibe.planta_en(1466, -1)
	rodeo.prender(false)
	var t := "vuelta" if n >= 30 else "ida"
	for q: String in ([t, "perro"] if n < 13 else [t]):
		_larga(q, false)
	if n == 12:
		_larga("pelea", false)
	if n >= 12: # a esos los pararon ellos
		for e: Enemigo in _de("atras"):
			e.modo = "nada"
			e.visible = false
	for e in enemigos: # los de la ida no están a la vuelta
		if n >= 30 and e.get_meta("tanda") in ["ida", "cruce", "perro", "pelea"]:
			e.modo = "nada"
			e.visible = false

func punto() -> Array:
	if j.josefa.centro() > Negocios.DESDE and va_por != 13: # lo alcanzaron adentro de un negocio: sigue en la puerta
		return ["piso", negocios.puerta(), 1]
	match va_por:
		10, 11: return ["piso", 1402.0, 1]
		12:
			var x := j.josefa.centro()
			return ["piso", 1500.0 if x < 1760.0 or x > 2900.0 else 1760.0 if x < 2060.0 else 2050.0 if x < 2440.0 else 2440.0, 1]
		13: return ["piso", 2700.0, 1]
		31, 32: return ["piso", CASA, 1]
	return ["piso", 4300.0 if j.josefa.centro() > 4400.0 else HOSPITAL_X + 6.0, 1]

func musica() -> String:
	return "" if va_por in [10, 32] else "miedo" if va_por == 31 else "camino" if j.zona == "piso" else negocios.musica()

func foco() -> float:
	return _auto + 70.0 if va_por == 10 and not _choco else INF

func ocupado() -> bool:
	return _escena >= 0.0

# ---------- la historia ----------

## Lo que toca el jugador pasa primero por la pelea nueva, si está andando.
func antes(e: Dictionary) -> void:
	rodeo.prender((va_por == 12 or asedio.activo) and j.zona == "piso")
	if rodeo.activo:
		rodeo.antes(e)

func poner(si: bool) -> void:
	super(si)
	if not si and rodeo:
		rodeo.prender(false)
		asedio.cuida(false)

func _historia(dt: float) -> void:
	_moja(dt)
	if rodeo.activo:
		rodeo.paso(dt)
		if va_por == 12 and j.josefa.centro() > 1740.0 and not j.josefa.quieta and not j.partida.visto.get("c5Pelea", false):
			j.partida.visto.c5Pelea = true
			j.hud.tutorial("pelea")
	if j.zona != "piso":
		negocios.paso(dt)
		return
	_los_que_quedaron(dt)
	for g in _asientos:
		g.visible = va_por == 10 and not _choco
		g.x = _auto + float(g.get_meta("asiento"))
	if va_por == 10:
		_asientos[3].quien = "ventana_tomero%s_0" % ("cuero" if j.partida.campera else "")
	if va_por == 10:
		_en_el_auto(dt)
		return
	if va_por >= 30:
		_alba = move_toward(_alba, lerpf(0.1, ALBA_CASA, clampf((j.josefa.centro() - HOSPITAL_X) / (CASA - HOSPITAL_X), 0.0, 1.0)), dt * 0.03)
	if va_por == 31 and not j.josefa.quieta and asedio.paso(dt):
		_la_campana()
	elif va_por == 32:
		_campanadas(dt)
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
			for q: Array in [[voluntaria, -34.0], [pibe, 40.0], [chofer, -72.0], [soldado, 66.0]]:
				var g: Peleador = q[0]
				if absf(x + q[1] - g.x) > 30.0 and x > 1420.0 and not g.ocupado():
					g.va(x + q[1], absf(x + q[1] - g.x) > 60.0)
			if x > 1590.0 and "cruce" not in _sueltas():
				_salen_del_cruce()
			elif "cruce" in _sueltas() and not _quedan("cruce"):
				_se_separan()
		12:
			if not _quedan("perro") and x > PERRO - 150.0:
				_escena = 0.0
		30:
			if x > HOSPITAL_X + 150.0 and not j.partida.visto.get("c5ClaraAnda", false):
				j.partida.visto.c5ClaraAnda = true
				j.hud.decir("c5ClaraAnda")
			_los_vecinos(x)
			if x > CASA and not j.partida.visto.get("c5Casa", false):
				j.partida.visto.c5Casa = true
				j.hud.decir("c5Casa", _llega_la_horda)
		31: _los_vecinos(x)
		32:
			_los_vecinos(x)
			if j.partida.visto.get("c5Campanas", false) and x > FINAL and _fin < 0.0:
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

func _grupo() -> Array[Peleador]:
	return [chofer, voluntaria, pibe, soldado]

## Salen de la calle de costado, y los pelean entre todos.
func _salen_del_cruce() -> void:
	_larga("cruce")
	for e: Enemigo in _de("cruce"):
		if e.x > 1590.0:
			e.hondo = 130.0 + randf() * 70.0
		else: # dos les salen por la espalda
			e.x = j.cam_x - 30.0 - randf() * 50.0
	j.sonido.toca("grito-lejos")

## Vienen más de atrás. Ellos se quedan a pararlos, y él sigue solo.
func _se_separan() -> void:
	_larga("atras")
	_larga("pelea", false)
	_sigue(12)
	for e: Enemigo in _de("atras"):
		e.x = minf(e.x, j.josefa.centro() - 230.0 - randf() * 120.0)
	for g in _grupo(): # el que se había ido vuelve
		g.visible = true
		g.en_guardia = true
		g.aguanta = Peleador.VIDA + 4
	j.hud.decir("c5Sigan", func() -> void:
		for i in 4:
			_grupo()[i].va(j.josefa.centro() - 74.0 - i * 20.0, true))

## Mientras se los ve, pelean. Cuando los pierde de vista quedan los tiros, cada vez más lejos.
func _los_que_quedaron(dt: float) -> void:
	if va_por != 12 or not soldado.visible and _lejos_t <= 0.0:
		return
	var x := j.josefa.centro()
	if soldado.visible and (x - soldado.x > j.ancho * 0.75 or not _quedan("atras")):
		if x - soldado.x > j.ancho * 0.75:
			for g in _grupo():
				g.visible = false
			for e: Enemigo in _de("atras"):
				e.modo = "nada"
				e.visible = false
			_lejos_t = 11.0
		elif not soldado.yendo() and not j.josefa.quieta: # los bajaron: se vuelven a buscar otra calle
			for g in _grupo():
				g.en_guardia = false
				g.va(soldado.x - 460.0 - randf() * 60.0, true, func() -> void: g.visible = false)
	elif _lejos_t > 0.0:
		var antes := _lejos_t
		_lejos_t -= dt
		for s: float in [10.2, 9.7, 7.4, 5.1, 4.8, 1.2]:
			if antes > s and _lejos_t <= s:
				j.sonido.toca("fal", 0.05 + 0.02 * s)

## Alguno despierto por ahí: no es momento de hablar.
func _hay_cerca(x: float) -> bool:
	return j.rivales().any(func(q: Enemigo) -> bool: return q.vivo() and q.visible and (q as Poseido).vio and ((q as Poseido).llama == INF and absf(q.x - x) < 300.0 or absf(q.x - x) < 70.0))

## A la vuelta no está solo: una mujer escapa de uno, y más allá un vecino pelea con lo que tiene, y sigue con ellos.
func _los_vecinos(x: float) -> void:
	if x > 3830.0 and not j.partida.visto.get("c5Vecina", false):
		j.partida.visto.c5Vecina = true
		vecina.visible = true
		vecina.x = maxf(4180.0, j.cam_x + j.ancho + 30.0)
		vecina.va(3560.0, true, func() -> void: vecina.visible = false, 16.0)
		j.sonido.toca("grito-lejos")
	if vecino.visible and not vecino.en_guardia and not vecino.yendo() and x > 4200.0 and not j.partida.visto.get("c5Vecino", false):
		vecino.en_guardia = true
		for e in enemigos: # los que tiene cerca van por él
			if e.vivo() and e.visible and absf(e.x - vecino.x) < 160.0:
				(e as Poseido).despertar()
	if vecino.visible and vecino.en_guardia and not vecino.ocupado() and not j.partida.visto.get("c5Vecino", false) and absf(x - vecino.x) < 70.0 and not _hay_cerca(x):
		j.partida.visto.c5Vecino = true
		vecino.cara = 1 if x > vecino.x else -1
		j.hud.decir("c5Vecino")
	if j.partida.visto.get("c5Vecino", false) and not vecino.ocupado() and absf(x + 46.0 - vecino.x) > 34.0:
		vecino.va(x + 46.0, absf(x + 46.0 - vecino.x) > 60.0)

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
				j.hud.avisar("%s VA CON VOS" % n.to_upper())
				j.despues(3.2, func() -> void: j.hud.avisar("TE HACE CASO: PROBÁ EL BOTÓN DE ARRIBA DE ARMA" if j.hud.tactil else "TE HACE CASO: PROBÁ CON LA F"))))

func _llega_la_horda() -> void:
	_sigue(31)
	asedio.empieza()
	j.sonido.musica(musica())

## No dan más, y a unas cuadras suenan las campanas de San Francisco: las toca Josefa en el patio (Basilica._toca_la_campana), en este mismo momento.
func _la_campana() -> void:
	_sigue(32)
	_tan = 0
	_tan_t = 0.6
	asedio.suenan()
	j.sonido.musica("")

## Las primeras son de alguien que tira de la soga, cada una un poco más fuerte; después la campana sigue sola, como la oye Josefa cuando escapa
## (Centro), hasta que termina el capítulo.
func _campanadas(dt: float) -> void:
	if _fin >= 0.0:
		return
	_se_fueron()
	_tan_t -= dt
	if _tan_t > 0.0:
		return
	_tan += 1
	var tira: int = j.ajustes.campanadas
	_tan_t = 2.6 if _tan < tira else j.ajustes.campana_cada
	j.sonido.toca_en("campana", FINAL + 700.0, minf(0.8, 0.4 + 0.07 * minf(_tan, tira) + 0.1 * smoothstep(CASA, FINAL, j.josefa.centro())))
	if asedio.activo:
		asedio.toque(_tan)
	elif _tan == 1: # se cortó acá y se retoma: los que andaban cerca ya se están yendo
		for z in asedio.quedan():
			z.llama = 9000.0

## Cuando se fueron todos: recién ahí hablan, y se puede seguir.
func _se_fueron() -> void:
	if asedio.activo:
		if not asedio.quedan().is_empty() or not asedio.libres() or _tan < j.ajustes.campanadas:
			return
		asedio.termina()
	if _tan > 2 and not _hay_cerca(j.josefa.centro()) and not j.josefa.quieta and not j.partida.visto.get("c5Campanas", false):
		j.partida.visto.c5Campanas = true
		j.hud.decir("c5Campanas")

## Empieza a llover llegando al Centro: en el Cap. 6, a esa hora, está lloviendo.
func _moja(dt: float) -> void:
	_llovizna = move_toward(_llovizna, smoothstep(4500.0, 5300.0, j.josefa.centro()) if va_por >= 30 else 0.0, dt * 0.2)
	for n: MeshInstance3D in [_agua, _gotas]:
		n.visible = _llovizna > 0.0 and exterior()
		(n.material_override as ShaderMaterial).set_shader_parameter("uCuanta", _llovizna)
	if va_por >= 30:
		j.sonido.sigue("lluvia", j.josefa.centro(), (j.ajustes.lluvia_vol if exterior() else j.ajustes.lluvia_adentro) * _llovizna)

## Entre las bolsas de basura hay cosas que solo encuentra el perro: [x, clave]. Están hechas en modelar_cap5.py.
const ESCONDITES := [[2626.0, "c5Chapita"], [3090.0, "c5Escarba"], [4724.0, "c5EscarbaVenda"]]

func _escondidos() -> Array:
	return ESCONDITES.filter(func(q: Array) -> bool: return not j.partida.hecho.get(q[1], false) and (q[0] < HOSPITAL_X) == (va_por < 30))

func tesoros() -> Array:
	if j.zona != "piso":
		return negocios.tesoros()
	return negocios.tesoros() + _escondidos().map(func(q: Array) -> Dictionary: return {"x": q[0], "clave": q[1], "como": "escarba", "aparece": func() -> void: j.partida.visto["cavo" + q[1]] = true})

## Lo que ya desenterró.
func _desenterrados() -> Array:
	return _escondidos().filter(func(q: Array) -> bool: return j.partida.visto.get("cavo" + q[1], false)).map(func(q: Array) -> Array: return [q[0], "BOLSAS", _revisa.bind(q[1])])

func _revisa(clave: String) -> void:
	_una_vez(clave, clave, "c5Vacio", func() -> void:
		if clave == "c5Escarba":
			j.partida.cartuchos += j.ajustes.negocio_cartuchos
		elif clave == "c5EscarbaVenda":
			j.partida.botiquines += 1)
	j.guardar_cap5(numero)

func lugares() -> Array:
	if j.zona != "piso":
		return negocios.lugares()
	match va_por:
		12: return negocios.puertas()
		13: return negocios.puertas() + _desenterrados() + [[HOSPITAL_X, "ENTRAR", func() -> void: j.va_a_cap5(HOSPITAL, 20)]]
		30: return negocios.puertas() + _desenterrados() + [[HOSPITAL_X, "GUARDIA", _cerrada], [SERVICIO, "ENTRAR", _cerrada]]
		32: return [[SERVICIO, "ENTRAR", _cerrada]]
	return []

# ---------- la luz ----------

func _titila(i: int) -> float:
	return 0.86 + 0.09 * sin(j.tiempo * 7.0 + i * 5.0) + 0.05 * sin(j.tiempo * 17.0 + i * 3.0)

func _enciende(i: int) -> float: # uno de cada tres falla
	return 1.0 if i % 3 != 1 or sin(j.tiempo * 9.0 + i) * sin(j.tiempo * 3.1) < 0.5 else 0.2

func luces(pone: Callable) -> void:
	_fogonazos(pone)
	if j.zona != "piso":
		negocios.luces(pone)
		return
	var medio := j.cam_x + j.ancho / 2.0
	if va_por == 10 and not _choco:
		pone.call(Vector3(_auto + 84.0, Datos.PISO - 30.0, 0), 130.0, Vector3(3.0, 2.6, 1.8), 0.9)
	for i in FUEGOS.size():
		if absf(FUEGOS[i] - medio) < j.ancho / 2.0 + 180.0:
			pone.call(Vector3(FUEGOS[i], Datos.PISO - 34.0, 26), 180.0, Vector3(3.6, 1.6, 0.55) * _titila(i), 0.6)
	for i in FAROLES.size():
		if absf(FAROLES[i] - medio) < j.ancho / 2.0 + 100.0:
			pone.call(Vector3(FAROLES[i], Datos.PISO - 112.0, 48), 220.0, Vector3(2.2, 1.6, 0.85) * _enciende(i), 0.3)
	if absf(SERVICIO - medio) < j.ancho / 2.0 + 90.0: # la lamparita de la puerta
		pone.call(Vector3(SERVICIO, Datos.PISO - 86.0, 104), 90.0, Vector3(1.9, 1.3, 0.6), 0.4)
	if absf(HOSPITAL_X - medio) < j.ancho / 2.0 + 120.0:
		for lado: float in [-115.0, 115.0]: # los faroles de los pilares
			pone.call(Vector3(HOSPITAL_X + lado, Datos.PISO - 48.0, 110), 150.0, Vector3(1.6, 1.15, 0.62), 0.3)

func tecnicas() -> Dictionary:
	return {"luz": "calle", "desde": 0.1, "agua": snappedf(_llovizna, 0.05)} if exterior() else {}

func cruces() -> Array:
	return CRUCES

func brillos() -> Array:
	var l := []
	if va_por == 10 and not _choco:
		l.append([Vector2(_auto + 58.0, Datos.PISO - 30.0), 9.0, Color(0.5, 0.43, 0.28)])
	return l

func luz() -> Dictionary:
	if j.zona != "piso":
		return negocios.luz()
	var d := _luz_de_afuera(_alba, Vector3(46, 50, -40), Vector3(1.0, 0.72, 0.38), 96.0)
	d.uNiebla.x = lerpf(lerpf(d.uNiebla.x, 0.0008, _cruce()), 0.00025, _frente()) # que la bruma no borre el edificio
	d.uNiebla.w *= 1.0 - 0.65 * _cruce()
	if _trompeta >= 0.0: # el cielo se aclara mientras suena
		var k := sin(PI * clampf(_trompeta / 4.0, 0.0, 1.0)) * 0.5
		d.uAmb += Vector3(0.1, 0.3, 0.22) * k
		d.uAlba = _alba + 0.12 * k
	return d
