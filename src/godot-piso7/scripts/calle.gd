class_name Calle
extends Cap5
## Cap. 5, segunda parte: el choque, las cuatro cuadras del Centro que hacen a pie con los voluntarios (herramientas/modelar_cuadras.py), el Hospital Central y
## después la calle que sigue para el Centro, con Clara (herramientas/modelar_cap5.py). En partida.c5: 10 van en la camioneta, 11 chocaron, 12 vieron al perro
## acorralado, 13 ya está con el perro; en la esquina del hospital ellos se quedan parando a los que vienen (visto.c5Sigan); 30 sale del hospital
## con Clara, 31 llegaron al edificio Gómez y los rodea la horda (asedio.gd), 32 suenan las campanas de San Francisco:
## las toca Josefa, al final del Cap. 6, y se los llevan.

const PERRO := 1956.0 ## acorralado contra el contenedor
const ESQUINA := 2236.0 ## la del hospital: ahí se separan
const PORTON := HOSPITAL_X + 40.0 ## el portero
const HOSPITAL_X := 3500.0
const CASA := 5400.0 ## frente al edificio Gómez, que acá, de costado, hace del de Espe y Josefa (el de verdad es España 1224: iso_cap6/)
const SERVICIO := 5356.0 ## su puerta de servicio, por donde salieron
const FINAL := 6380.0
const ALBA_CASA := 0.24 ## la hora a la que Josefa escapa de la basílica (Centro._hora)
const MEDIO := 60.0 ## de la cola de la camioneta al medio (ver herramientas/camioneta.py)
const RUEDA := 13.0
const ASIENTOS := [["ventana_chofer", 66.0, 9.0, 42.0, "chofer"], ["ventana_pibe", 21.0, -9.0, 42.0, "pibe"], ["ventana_voluntaria", 37.0, -9.0, 42.0, "voluntaria"], ["ventana_tomero_0", 63.0, -27.0, 41.0, "tomero"], ["ventana_soldado_0", 22.0, -27.0, 42.0, "soldado"]]
const FAROLES := [-4300.0, -3900.0, -2900.0, -2700.0, -2100.0, -1700.0, -1300.0, -900.0, -500.0, -100.0, 500.0, 900.0, 1500.0, 2100.0, 2880.0, 3330.0, 4080.0, 4680.0, 5580.0, 5880.0, 6320.0]
const CRUCES := [[-3405.0, -3275.0], [-2565.0, -2435.0], [-750.0, -620.0], [240.0, 370.0], [1250.0, 1380.0], [2250.0, 2390.0], [4162.0, 4268.0], [5030.0, 5168.0]] ## CRUZAN, en modelar_cuadras.py y modelar_cap5.py
const FUEGOS := [-1235.0, -680.0, 40.0, 760.0, 1316.0, 1700.0, 4220.0, 5110.0]

## Lo que alumbra en las cuatro cuadras: [x, a qué altura, qué tan al fondo, alcance, color]. Las horneadas están en modelar_cuadras.py.
const LUCES := [[-1475.0, 64.0, 88.0, 270.0, Vector3(2.6, 1.9, 1.1)], [-335.0, 40.0, 112.0, 110.0, Vector3(1.9, 1.3, 0.6)], [-1240.0, 84.0, 150.0, 200.0, Vector3(1.7, 1.3, 0.8)],
	[-1035.0, 62.0, 104.0, 190.0, Vector3(1.9, 1.35, 0.7)], [-125.0, 40.0, 112.0, 110.0, Vector3(1.9, 1.3, 0.6)], [90.0, 52.0, 150.0, 250.0, Vector3(2.2, 1.45, 0.65)], [476.0, 44.0, 170.0, 210.0, Vector3(2.2, 1.4, 0.6)],
	[1025.0, 74.0, 170.0, 170.0, Vector3(1.6, 1.1, 0.55)], [1536.0, 118.0, 60.0, 170.0, Vector3(0.35, 1.7, 0.8)], [1790.0, 80.0, 90.0, 190.0, Vector3(1.7, 1.6, 1.3)], [1908.0, 34.0, 118.0, 130.0, Vector3(1.9, 1.1, 0.4)], [2130.0, 66.0, 96.0, 150.0, Vector3(1.8, 1.2, 0.6)]]
const CRUZ := 8 ## la de la farmacia, que se prende y se apaga
## De dónde se sigue si lo alcanzan: el principio de cada cuadra.
const CUADRAS := [Asalto.LUGAR.x + 102.0, -560.0, 440.0, 1440.0]
## Lo que sale en cada cuadra al pasar por ahí: [desde qué x, la tanda, y cada uno: quién, dónde, y de qué tan al fondo sale (-1: de atrás de ellos)].
const TANDAS := [[-1290.0, "galeria", [["poseido", -1090.0, 210.0], ["mujer", -1064.0, 260.0], ["poseido", -1048.0, 170.0], ["mujer", 0.0, -1.0]]],
	[-420.0, "mercado", [["gordo", 18.0, 190.0], ["mujer", 92.0, 160.0], ["poseido", 168.0, 200.0], ["poseido", 0.0, -1.0]]],
	[520.0, "plaza", [["poseido", 640.0, 230.0], ["mujer", 690.0, 270.0], ["poseido", 742.0, 210.0], ["gordo", 772.0, 250.0], ["mujer", 800.0, 290.0], ["poseido", 0.0, -1.0]]],
	[1330.0, "remedios", [["mujer", 1500.0, 0.0], ["poseido", 1640.0, 0.0], ["poseido", 0.0, -1.0]]]]

var prueba: PruebaPelea ## la prueba de la pelea (`-- pelea`): sin nadie más en la calle
var chofer: Peleador
var pibe: Peleador
var voluntaria: Peleador
var soldado: Peleador
var vecino: Peleador ## el que pelea solo a la vuelta
var vecina: Gente ## la que escapa
var asalto: Asalto ## el viaje, el cuadrúpedo y el choque
var _alba := 0.0
var portero: Gente ## el del portón del hospital
var _queda := -1.0 ## el perro, mientras Tomero le habla en el portón
var _escena := -1.0 ## con el perro
var _fin := -1.0
var _dobla := 0.0
var _tan := 0 ## las campanadas que ya sonaron
var _tan_t := 0.0 ## cuánto falta para la que sigue
var _llovizna := 0.0 ## de 0 a 1
var _lejos_t := 0.0 ## los tiros que se siguen oyendo cuando los dejó
var _fuegos: Array[MeshInstance3D] = []
var negocios: Negocios ## a los que se puede entrar
var rodeo: Rodeo ## la pelea contra varios, en las cuatro cuadras
var plazoleta: Plazoleta ## la vereda de enfrente de la primera cuadra
var asedio: Asedio ## la horda frente al edificio
var _asientos: Array[Gente] = [] ## los que se ven por las ventanillas del auto

func _init() -> void:
	numero = CALLE

func exterior() -> bool:
	return j == null or j.zona == "piso"

func camara() -> Vector2:
	if j.zona != "piso":
		return negocios.camara()
	return Vector2(-4450, 6640)

## Frente al Hospital Central: 1 adentro del jardín, 0 en el resto de la calle.
func _frente() -> float:
	if j.zona != "piso":
		return 0.0
	return smoothstep(1180.0, 520.0, absf(j.cam_x + j.ancho / 2.0 - HOSPITAL_X))

func baja_ojo() -> float: # para que el edificio entre entero
	return Negocios.OJO if j.zona != "piso" else 59.0 * _frente()

func paredes() -> Vector2:
	if j.zona != "piso":
		return negocios.cuarto()
	return Vector2(-4450, 6800)

func topes() -> Array:
	return [-4450, 6780]

func limites() -> Vector2:
	return rodeo.limites(plazoleta.limites(_hasta_donde()))

func _hasta_donde() -> Vector2:
	if j.zona != "piso":
		return negocios.cuarto() + Vector2(4, -58)
	match va_por:
		11, 12: return Vector2(Asalto.LUGAR.x - 60.0, PERRO - 60.0 if not j.partida.perro and _escena >= 0.0 else PERRO + 60.0)
		13: return Vector2(Asalto.LUGAR.x - 60.0, HOSPITAL_X + 260.0)
	if asedio.activo:
		return Vector2(CASA - 190.0, CASA + 190.0) # frente al edificio, que entra en la pantalla
	return Vector2(HOSPITAL_X - 60.0, 6580)

func _puebla() -> void:
	rodeo = Rodeo.new(j)
	asedio = Asedio.new(self)
	plazoleta = Plazoleta.new(self)
	_pone_cielo(true) # la calle va de oeste a este: de frente se mira al norte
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
		_fuegos.append(t)
	materiales.append(fuego)
	for q: Array in ASIENTOS:
		var g := _cosa(q[0], 0.0, 6.0 + float(q[2]))
		g.pie = 0.0
		g.alto = q[3]
		g.set_meta("asiento", [float(q[1]) - MEDIO, float(q[2]), q[3], q[4]])
		_asientos.append(g)
	_asientos[3].sumar_hoja("fal", load("res://arte/fal.png"), load("res://arte/fal-n.png"))
	asalto = Asalto.new(self)
	negocios = Negocios.new()
	negocios.armar(self)
	_pone_malla("cuadras", Piso.trae("cuadras"), self)
	_pone_malla("plazoleta", Piso.trae("plazoleta"), self)
	var c := float(CUADRAS[0])
	chofer = _uno_que_pelea("chofer", c, 1, false, 0.0, "CHOFER")
	voluntaria = _uno_que_pelea("voluntaria", c, 1, false, 6.0, "VOLUNTARIA")
	pibe = _uno_que_pelea("pibe", c, -1, false, 5.0, "PIBE")
	soldado = _uno_que_pelea("soldado", c, 1, true, 3.0, "SOLDADO")
	portero = _alguien("guardia", PORTON, -1, 12.0, "PORTERO")
	vecino = _uno_que_pelea("vecino", 4420, 1, false, 2.0, "VECINO")
	vecina = _alguien("vecina", 4300, -1, 6.0)
	for t: Array in TANDAS:
		for q: Array in t[2]:
			_uno("%s%d" % [t[1], enemigos.size()], q[0], q[1], t[1], -1, 900.0).set_meta("sale", q[2])
	for q: Array in [["poseido", ESQUINA - 330.0], ["mujer", ESQUINA - 380.0], ["poseido", ESQUINA - 420.0], ["gordo", ESQUINA - 470.0], ["mujer", ESQUINA - 520.0]]: # los que se quedan parando ellos
		_uno("atras%d" % enemigos.size(), q[0], q[1], "atras", 1, 900.0).set_meta("solo_a_ellos", true)
	for q: Array in [["marido", -700.0], ["poseido", -470.0], ["mujer", 306.0], ["gordo", 1080.0], ["marido", 1300.0]]:
		_uno("ida%d" % enemigos.size(), q[0], q[1], "ida", -1, 150.0)
	for q: Array in [["poseido", PERRO - 44.0, 1], ["mujer", PERRO - 74.0, 1], ["poseido", PERRO + 46.0, -1]]:
		_uno("perro%d" % enemigos.size(), q[0], q[1], "perro", q[2], 96.0)
	_uno("reja0", "mujer", 2830, "ida", 1, 150.0)
	_uno("reja1", "marido", 3150, "ida")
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
	if plazoleta.es(tipo):
		return plazoleta.se_ve()
	if tipo.begins_with("auto"):
		return va_por == 10 and not asalto.choco()
	if tipo == "cruz-verde":
		return _cruz()
	if tipo.begins_with("chocado"):
		return va_por > 10 or asalto.choco()
	return true

func mover_puertas(dt: float) -> void:
	super(dt)
	for g in _grupos:
		var n: Node3D = g.nodo
		match g.tipo:
			"auto":
				n.position = Datos.p3(asalto.x, sin(j.tiempo * 23.0) * 0.5 - asalto.salta, asalto.hondo)
				n.rotation = Vector3(0, asalto.giro, 0)
			"auto-r0", "auto-r1":
				var p := asalto.punto((30.0 if g.tipo == "auto-r0" else 97.0) - MEDIO, 0.0)
				n.position = Datos.p3(p.x, Datos.PISO - RUEDA, p.y)
				n.basis = Basis(Vector3.UP, asalto.giro) * Basis(Vector3.BACK, -asalto.x / RUEDA)
			"arbol-choque": n.rotation.z = asalto.sacude_el_arbol()
			"calesita": n.rotation.y = j.tiempo * 0.32 # nadie la prendió
			"hamaca0": n.rotation.x = 0.34 * sin(j.tiempo * 2.1)
			"hamaca1": n.rotation.x = 0.07 * sin(j.tiempo * 1.7)
	negocios.mover(_grupos)
	plazoleta.mover(_grupos, _fuegos)

func _acomoda() -> void:
	var n := va_por
	asalto.reinicia()
	plazoleta.reinicia(n in [11, 12] and int(j.partida.visto.get("c5Cuadra", 0)) == 0 and not prueba)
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
	var juntos: bool = n in [11, 12] or n == 13 and not _se_quedaron()
	for i in 4:
		var g := _grupo()[i]
		g.visible = juntos
		g.en_guardia = true
		g.planta_en(float(punto()[1]) + [-24.0, 36.0, 62.0, 88.0][i], 1)
	portero.visible = n >= 13
	portero.planta_en(PORTON, -1)
	_queda = 0.0 if n == 30 and not j.partida.visto.get("c5Volvio", false) else -1.0 # lo está esperando donde lo dejó
	var ya: bool = j.partida.visto.get("c5Vecino", false)
	vecino.visible = n == 30 or n >= 31 and ya
	vecino.en_guardia = ya # hasta que se lo ve, no pelea
	vecino.planta_en(float(punto()[1]) + 46.0 if ya else 4420.0, 1)
	vecino.aguanta = 99
	vecina.visible = false
	rodeo.prender(false)
	var t := "vuelta" if n >= 30 else "ida"
	for q: String in ([t, "perro"] if n < 13 else [t]):
		_larga(q, false)
	if _se_quedaron() or n >= 30: # a esos los pararon ellos
		for e: Enemigo in _de("atras"):
			e.modo = "nada"
			e.visible = false
	if n in [11, 12]: # las que están más adelante vuelven a salir cuando pase
		for q: Array in TANDAS:
			if q[0] > float(punto()[1]):
				_sueltas().erase(q[1])
				for e: Enemigo in _de(q[1]):
					e.modo = "nada"
					e.visible = false
	for e in enemigos: # los de la ida no están a la vuelta
		if n >= 30 and e.get_meta("tanda") in ["ida", "perro", "atras"] + TANDAS.map(func(q: Array) -> String: return q[1]):
			e.modo = "nada"
			e.visible = false
	if prueba:
		prueba.de_nuevo()

func punto() -> Array:
	if prueba:
		return ["piso", PruebaPelea.X, 1]
	if j.josefa.centro() > Negocios.DESDE and va_por != 13: # lo alcanzaron adentro de un negocio: sigue en la puerta
		return ["piso", negocios.puerta(), 1]
	match va_por:
		10: return ["piso", CUADRAS[0], 1]
		11, 12: return ["piso", CUADRAS[j.partida.visto.get("c5Cuadra", 0)], 1]
		13: return ["piso", ESQUINA + 220.0 if _se_quedaron() else PERRO + 66.0, 1]
		31, 32: return ["piso", CASA, 1]
	return ["piso", 4300.0 if j.josefa.centro() > 4400.0 else HOSPITAL_X + 6.0, 1]

func musica() -> String:
	return "" if va_por == 10 or va_por == 32 and not asedio.activo else "horda" if va_por in [31, 32] else "camino" if j.zona == "piso" else negocios.musica()

func foco() -> float:
	return asalto.x + 70.0 if va_por == 10 and not asalto.termino() else INF

func ocupado() -> bool:
	return _escena >= 0.0 or _queda >= 0.0

# ---------- la historia ----------

## Lo que toca el jugador pasa primero por la pelea nueva, si está andando.
func antes(e: Dictionary) -> void:
	rodeo.prender((va_por in [11, 12, 13] or asedio.activo) and j.zona == "piso")
	if rodeo.activo:
		rodeo.antes(e)
	plazoleta.antes(e)

func poner(si: bool) -> void:
	super(si)
	if not si and rodeo:
		rodeo.prender(false)
		asedio.cuida(false)

func _historia(dt: float) -> void:
	_moja(dt)
	if rodeo.activo:
		rodeo.paso(dt)
		if va_por == 11 and "galeria" in _sueltas() and not j.josefa.quieta and not j.partida.visto.get("c5Pelea", false):
			j.partida.visto.c5Pelea = true
			j.hud.tutorial("pelea")
	if j.zona != "piso":
		negocios.paso(dt)
		return
	plazoleta.paso(dt)
	_los_que_quedaron(dt)
	if va_por == 10:
		_en_el_auto(dt)
		return
	for g in _asientos:
		g.visible = false
	var ahi := va_por <= 13 and absf(j.cam_x + j.ancho / 2.0 - Asalto.LUGAR.x) < 460.0
	if ahi:
		asalto.humea(dt)
	asalto.queda_tirado(ahi)
	if va_por >= 30:
		_alba = move_toward(_alba, lerpf(0.1, ALBA_CASA, clampf((j.josefa.centro() - HOSPITAL_X) / (CASA - HOSPITAL_X), 0.0, 1.0)), dt * 0.03)
	if va_por == 31 and not j.josefa.quieta and asedio.paso(dt):
		_la_campana()
	elif va_por == 32:
		_campanadas(dt)
	if _queda >= 0.0:
		var antes := _queda
		_queda += dt
		j.perro.muestra("sentado", HOSPITAL_X - 30.0, 1, dt)
		if va_por == 30 and antes < 0.9 and _queda >= 0.9:
			_se_reencuentran()
	elif _escena >= 0.0:
		_con_el_perro(dt)
	elif va_por < 13 and va_por >= 11 and not j.partida.perro and not prueba: # arrinconado contra el contenedor
		j.perro.muestra("miedo" if fmod(j.tiempo, 3.4) < 2.2 else "ladra", PERRO, -1 if fmod(j.tiempo, 5.0) < 2.8 else 1, dt)
		if absf(j.josefa.centro() - PERRO) < 420.0 and fmod(j.tiempo, 3.4) < dt:
			j.sonido.toca_en("perro-ladra", PERRO, 0.8)
	if j.josefa.quieta or not j.josefa.viva():
		return
	var x := j.josefa.centro()
	match va_por:
		11, 12:
			if prueba:
				prueba.paso(dt)
				return
			if not plazoleta.entrando():
				_van_con_el(x)
			for i in CUADRAS.size():
				if x > CUADRAS[i] - 20.0 and i > int(j.partida.visto.get("c5Cuadra", 0)):
					j.partida.visto.c5Cuadra = i
					j.guardar_cap5(numero)
			for t: Array in TANDAS:
				if x > t[0] and t[1] not in _sueltas():
					_salen(t[1])
			if va_por == 11 and x > PERRO - 330.0:
				_sigue(12)
			if va_por == 12 and not _quedan("perro") and x > PERRO - 150.0:
				_escena = 0.0
		13:
			if not _se_quedaron():
				_van_con_el(x)
				if x > ESQUINA:
					_se_separan()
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
	if j._negro > 0.9 and asalto.t <= Asalto.EMPIEZA:
		asalto._a_bordo()
		return
	asalto.paso(dt)
	j.hud.limpio = not asalto.termino()
	if not asalto.termino():
		j.josefa.px = asalto.x + 60.0
		return
	plazoleta.entra()
	_sigue(11)
	j.sonido.musica(musica())
	j.despues(Plazoleta.ENTRA + 0.4, _di("c5Choque"))

func _grupo() -> Array[Peleador]:
	return [chofer, voluntaria, pibe, soldado]

func _se_quedaron() -> bool:
	return j.partida.visto.get("c5Sigan", false)

## Caminan alrededor de él: dos adelante y dos atrás. Lo esperan si entra a un negocio.
func _van_con_el(x: float) -> void:
	for q: Array in [[voluntaria, -34.0], [pibe, 40.0], [chofer, -72.0], [soldado, 66.0]]:
		var g: Peleador = q[0]
		var a := maxf(x + q[1], CUADRAS[0] - 70.0)
		if not g.visible and not g.yendo(): # se había tenido que correr: los alcanza
			g.planta_en(j.cam_x - 40.0, 1)
			g.visible = true
			g.en_guardia = true
		if absf(a - g.x) > 30.0 and not g.ocupado():
			g.va(a, absf(a - g.x) > 60.0)

## Sale una tanda: de adentro de la galería, de los puestos, de entre los árboles, y uno que les viene de atrás.
func _salen(tanda: String) -> void:
	_larga(tanda)
	for e: Enemigo in _de(tanda):
		var s: float = e.get_meta("sale")
		if s < 0.0:
			e.x = j.cam_x - 30.0 - randf() * 50.0
		else:
			e.hondo = s
	j.sonido.toca("grito-lejos")

## En la esquina del hospital vienen más. Ellos se quedan a pararlos, y él sigue con el perro.
func _se_separan() -> void:
	_larga("atras")
	j.partida.visto.c5Sigan = true
	for e: Enemigo in _de("atras"):
		e.x = minf(e.x, j.josefa.centro() - 230.0 - randf() * 120.0)
	for g in _grupo(): # el que se había ido vuelve
		g.visible = true
		g.en_guardia = true
		g.aguanta = Peleador.VIDA + 4
	j.hud.decir("c5Sigan", func() -> void:
		j.guardar_cap5(numero)
		for i in 4:
			_grupo()[i].va(j.josefa.centro() - 74.0 - i * 20.0, true))

## El portero no deja pasar al perro. Tomero le dice que ya vuelve, y se queda sentado en el portón.
func _en_el_porton() -> void:
	_queda = 0.0
	j.josefa.quieta = true
	j.josefa.mirando = 1
	portero.cara = -1
	j.hud.decir("c5Portero", func() -> void:
		j.josefa.mirando = -1
		j.hud.decir("c5Quedate", func() -> void: j.va_a_cap5(HOSPITAL, 20)))

## Sale con Clara: el perro sigue ahí sentado. Ladra y le da una vuelta alrededor.
func _se_reencuentran() -> void:
	j.josefa.mirando = -1
	j.sonido.toca_en("perro-ladra", HOSPITAL_X - 30.0, 0.8)
	j.hud.decir("c5Volvio", func() -> void:
		j.partida.visto.c5Volvio = true
		_queda = -1.0
		j.perro.confia(0.1)
		j.perro._empieza("vuelta"))

## Mientras se los ve, pelean. Cuando los pierde de vista quedan los tiros, cada vez más lejos.
func _los_que_quedaron(dt: float) -> void:
	if va_por != 13 or not _se_quedaron() or not soldado.visible and _lejos_t <= 0.0:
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
	j.sonido.baja(j.ajustes.horda_de_fondo) # sigue, con las campanas por encima, hasta que se van todos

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
		j.sonido.musica(musica())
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

## Entre las bolsas de basura hay cosas que solo encuentra el perro: [x, clave]. Están hechas en modelar_cuadras.py y modelar_cap5.py.
const ESCONDITES := [[1998.0, "c5Chapita"], [3090.0, "c5Escarba"], [4724.0, "c5EscarbaVenda"]]

func _escondidos() -> Array:
	return ESCONDITES.filter(func(q: Array) -> bool: return not j.partida.hecho.get(q[1], false) and (q[0] < HOSPITAL_X) == (va_por < 30))

func tesoros() -> Array:
	if j.zona != "piso":
		return negocios.tesoros()
	if plazoleta.corrida > 0.0:
		return []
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
	if plazoleta.corrida > 0.0: # los negocios quedaron del otro lado de Alem
		return []
	match va_por:
		11, 12: return negocios.puertas()
		13: return negocios.puertas() + _desenterrados() + [[HOSPITAL_X, "ENTRAR", _en_el_porton]]
		30: return negocios.puertas() + _desenterrados() + [[HOSPITAL_X, "GUARDIA", _cerrada], [SERVICIO, "ENTRAR", _cerrada]]
		32: return negocios.puertas().filter(func(q: Array) -> bool: return q[0] > CASA) + [[SERVICIO, "ENTRAR", _cerrada]]
	return []

# ---------- la luz ----------

func _titila(i: int) -> float:
	return 0.86 + 0.09 * sin(j.tiempo * 7.0 + i * 5.0) + 0.05 * sin(j.tiempo * 17.0 + i * 3.0)

func _enciende(i: int) -> float: # uno de cada tres falla
	return 1.0 if i % 3 != 1 or sin(j.tiempo * 9.0 + i) * sin(j.tiempo * 3.1) < 0.5 else 0.2

## La cruz verde de la farmacia: titila, y cada tanto se queda pensando.
func _cruz() -> bool:
	return fmod(j.tiempo, 1.3) < 0.8 and fmod(j.tiempo, 11.0) > 1.6

func luces(pone: Callable) -> void:
	_fogonazos(pone)
	if j.zona != "piso":
		negocios.luces(pone)
		return
	var medio := j.cam_x + j.ancho / 2.0
	if va_por == 10:
		asalto.luces(pone)
	if plazoleta.corrida > 0.0: # lo de la calle quedó más lejos
		plazoleta.luces(pone)
		var de_aca := pone
		pone = func(p: Vector3, r: float, k: Vector3, w: float) -> void: de_aca.call(p + Vector3(0, 0, plazoleta.corrida), r, k, w)
	for i in FUEGOS.size():
		if absf(FUEGOS[i] - medio) < j.ancho / 2.0 + 180.0:
			pone.call(Vector3(FUEGOS[i], Datos.PISO - 34.0, 26), 180.0, Vector3(3.6, 1.6, 0.55) * _titila(i), 0.6)
	for i in FAROLES.size():
		if absf(FAROLES[i] - medio) < j.ancho / 2.0 + 100.0:
			pone.call(Vector3(FAROLES[i], Datos.PISO - 112.0, 48), 220.0, Vector3(2.2, 1.6, 0.85) * _enciende(i), 0.3)
	for i in LUCES.size():
		var q: Array = LUCES[i]
		if absf(q[0] - medio) < j.ancho / 2.0 + 90.0 and (i != CRUZ or _cruz()):
			pone.call(Vector3(q[0], Datos.PISO - q[1], q[2]), q[3], q[4], 0.3)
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
	if va_por == 10 and not asalto.choco():
		l.append([Vector2(asalto.x + 58.0, Datos.PISO - 30.0), 9.0, Color(0.5, 0.43, 0.28)])
	return l

func luz() -> Dictionary:
	if j.zona != "piso":
		return negocios.luz()
	var d := _luz_de_afuera(_alba, Vector3(46, 50, -40), Vector3(1.0, 0.72, 0.38), 96.0)
	d.uNiebla.x = lerpf(lerpf(d.uNiebla.x, 0.0008, _cruce()), 0.00025, _frente()) # que la bruma no borre el edificio
	d.uNiebla.w *= 1.0 - 0.65 * _cruce()
	return d
