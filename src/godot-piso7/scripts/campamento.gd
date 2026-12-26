class_name Campamento
extends Cap5
## Cap. 5, primera parte: el campamento médico en la cancha del Gambarte. Una enfermera le cuenta
## qué saben, ayuda a levantarlo, y en la carpa de los enfermos uno que habían tapado se levanta: lo paran los militares. El campamento no cae.
## Lo modela herramientas/modelar_cap5.py. De 0 a 9 en partida.c5: 0 llega, 1 lleva la lona, 2 va por la camilla, 3 la lleva, 4 la dejó,
## 5 el que se levanta, 8 al auto, 9 ya tiene el fusil. (6 y 7 eran de antes: se retoman desde el 8.)

const ARMAZON := 520.0
const CAMILLA := 800.0
const PUERTA := 1166.0 ## la de la carpa grande
const ADENTRO := 2748.0
const FRASCOS := 3032.0
const BEBEDERO := 2889.0
const AUTO := 2140.0
const TAPADO := 3196.0
const ALTO := [3118.0, 3036.0] ## dónde se paran a tirar: uno se le pone adelante a Tomero y el otro queda atrás
const TIROS := [0.45, 0.85, 1.35] ## cuándo tira cada uno, desde que llegan
const LAMPARAS := [2800.0, 2980.0, 3170.0, 3370.0]
const FAROLES := [60, 170, 330, 470, 600, 760, 960, 1110, 1250, 1460, 1620, 1720, 1880, 2090]

var enfermera: Gente
var voluntaria: Gente
var medica: Gente
var chofer: Gente
var pibe: Gente
var soldado: Peleador ## el que le da el fusil
var guardias: Array[Peleador] = [] ## los dos que entran a la carpa
var carga: Gente ## lo que llevan entre los dos
var en_el_piso: Gente ## la camilla, antes de levantarla
var avioneta := Avioneta.new()
var _tapado: Gente
var _sabana: Gente
var _camilleros: Array[Gente] = [] ## los que cruzan corriendo con una camilla: el de atrás, lo que llevan y el de adelante
var _camilla_x := 1900.0
var _camilla_espera := 0.0
var _alba := 0.42 ## qué hora es: 0.42 el atardecer, 0 la noche
var _escena := -1.0 ## el que se levanta: hace cuánto
var _llegaron := -1.0

func _init() -> void:
	numero = CAMPAMENTO

func exterior() -> bool:
	return j == null or j.zona == "piso"

func camara() -> Vector2:
	return Vector2(-60, 2480) if j.zona == "piso" else Vector2(2700, 3480)

func paredes() -> Vector2:
	return Vector2(-400, 2600) if j.zona == "piso" else Vector2(2700, 3480)

func limites() -> Vector2:
	if j.zona == "carpa":
		return Vector2(2712, 3410)
	return Vector2(20, 2060)

func _puebla() -> void:
	_pone_cielo()
	avioneta.armar(j)
	add_child(avioneta)
	materiales.append_array(avioneta.materiales)
	avioneta.poner(60, Datos.PISO, 92)
	avioneta.luna = Vector3(60, 50, -34)
	for q: Array in [[3088.0, "enfermo0", "carpa", 24.0], [2935.0, "enfermo_tose", "carpa", 24.0], [3320.0, "enfermo2", "carpa", 24.0], [3420.0, "enfermo1", "carpa", 24.0], [1480.0, "enfermo1", "piso", 40.0], [1716.0, "enfermo2", "piso", 44.0]]:
		_cosa("catre", q[0], q[3], q[2])
		_cosa(q[1], q[0], q[3] - 0.4, q[2])
	_cosa("catre", TAPADO, 24.0, "carpa")
	_sabana = _cosa("sabana_sola", TAPADO, 23.0, "carpa")
	_tapado = _cosa("tapado", TAPADO, 23.0, "carpa")
	_puebla_de_gente()
	enfermera = _alguien("enfermera", 262, -1, 0.0, "ENFERMERA")
	voluntaria = _alguien("voluntaria", 420, -1, 0.0, "VOLUNTARIA")
	medica = _alguien("medica", 3124, -1, 0.0, "MÉDICA", "carpa")
	chofer = _alguien("chofer", 2010, -1, 0.0, "CHOFER")
	pibe = _alguien("pibe", 2092, -1, 8.0, "PIBE")
	soldado = _uno_que_pelea("soldado", 2064, -1, true, 5.0, "SOLDADO")
	for i in 2:
		guardias.append(_uno_que_pelea(["cabo", "soldado"][i], 2720, 1, true, [0.0, 18.0][i], ["CABO", ""][i], "carpa"))
	en_el_piso = _cosa("carga_camilla", CAMILLA + 14.0)
	carga = _cosa("carga_lona", 0)
	_uno("tapado", "poseido", TAPADO, "carpa", -1, 900.0, "carpa", Vector2(2720, 3440))

## Los que están en lo suyo: nadie espera a Tomero para trabajar.
func _puebla_de_gente() -> void:
	_de_ronda("soldado", 1010, 1950, 16.0, "camina", false, Vector2(2, 6))
	_de_ronda("cabo", 60, 900, 88.0, "camina", false, Vector2(2, 6))
	_de_ronda("enfermera", 1210, 1690, 54.0, "camina", true, Vector2(3, 8))
	_de_ronda("enfermera", 700, 1130, 66.0, "caja")
	_de_ronda("pibe", 1590, 2000, 60.0, "caja")
	_de_ronda("doctor", 1430, 1570, 30.0, "camina", false, Vector2(3, 9))
	_de_ronda("doctor", 330, 640, 96.0)
	_de_ronda("chofer", 620, 880, 104.0, "caja")
	_de_ronda("vecina", 180, 520, 78.0, "camina", true, Vector2(4, 9))
	_cosa("vecino_mazo", 640, 30.0).pie = 2.0
	for q: Array in [["enfermera", 1512, -1, 38.0, "atiende"], ["enfermera", 1690, 1, 46.0, "anota"], ["vecina", 960, 1, 58.0, "sentada"], ["vecino", 1046, -1, 62.0, "sentado"], ["cabo", 1836, -1, 40.0, "radio"], ["vecina", 1290, 1, 84.0, "habla"], ["vecino", 1318, -1, 84.0, "quieto"]]:
		_alguien(q[0], q[1], q[2], q[3]).hace(q[4])
	_alguien("enfermera", 3284, 1, 14.0, "", "carpa").hace("atiende")
	_alguien("enfermera", 2966, -1, 14.0, "", "carpa").hace("anota")
	for q: String in ["pibe", "carga_camilla", "vecino"]:
		_camilleros.append(_alguien(q, 0, 1, 74.0))
	_camilleros[1].haciendo = ""

func se_ve(tipo: String) -> bool:
	match tipo:
		"carpa": return j.zona == "carpa"
		"armazon": return j.zona == "piso" and va_por < 2
		"lona": return j.zona == "piso" and va_por >= 2
	return j.zona == "piso"

func _acomoda() -> void:
	if va_por in [5, 6, 7]: # a mitad de la carpa: se retoma antes de hablar con la médica
		va_por = 4 if va_por == 5 else 8
	var n := va_por
	_alba = 0.42 if n < 3 else 0.3 if n < 5 else 0.06
	_escena = -1.0
	_llegaron = -1.0
	avioneta.visible = true
	enfermera.visible = n < 2
	enfermera.planta_en(262, -1)
	voluntaria.planta_en([420.0, 0.0, CAMILLA + 52.0, 0.0, PUERTA + 40.0][n] if n < 5 else 2044.0, -1)
	if n in [1, 3]:
		_levanta("lona" if n == 1 else "camilla")
	else:
		carga.visible = false
	en_el_piso.visible = n < 3
	chofer.planta_en(2010, -1)
	pibe.planta_en(2096, -1)
	soldado.planta_en(2070, -1)
	medica.planta_en(3124, -1)
	medica.hace("atiende")
	for g in guardias:
		g.visible = false
	_tapado.visible = n < 5
	_tapado.haciendo = ""
	_sabana.visible = n >= 5

func punto() -> Array:
	match va_por:
		0: return ["piso", 120.0, 1]
		1: return ["piso", 200.0, 1]
		2: return ["piso", ARMAZON, 1]
		3: return ["piso", CAMILLA - 20.0, 1]
		4: return ["piso", PUERTA - 60.0, 1]
		8: return ["piso", PUERTA, 1]
	return ["piso", 1900.0, 1]

func musica() -> String:
	return "" if va_por == 5 else "gambarte"

## Empieza el capítulo.
func empezar() -> void:
	j.titulo_de_capitulo(5, "CAMPAMENTO GAMBARTE", _di("tuPromesa" if j.historia().get("tunuyan", false) else "c5LlegaRadio" if j.historia().get("destino", "N") == "S" else "c5Llega"), false)

## De fondo en la portada: el campamento de noche.
func de_adorno() -> void:
	j.partida.c5 = 4
	acomodar()
	_alba = 0.12

# ---------- lo que llevan entre los dos ----------

func _levanta(que: String) -> void:
	j.tomero.lleva = que
	carga.quien = "carga_" + que
	carga.visible = true
	voluntaria.visible = true
	_lleva()

func _lleva() -> void:
	var t := j.tomero
	voluntaria._meta = INF
	voluntaria.x = t.centro() + 72.0
	voluntaria.cara = 1
	voluntaria.haciendo = "lleva" if t.estado == "camina" else "llevaq"
	voluntaria._t = t.t
	carga.x = t.centro() + 36.0
	carga.alto = 17.0 + (1.0 if t.estado == "camina" and fmod(t.t * 12.0, 6.0) < 3.0 else 0.0)

func _deja() -> void:
	j.tomero.lleva = ""
	carga.visible = false
	j.sonido.toca_en("lona", carga.x)

# ---------- la historia ----------

func _historia(dt: float) -> void:
	var meta := 0.42 if va_por < 2 else 0.34 if va_por == 2 else 0.22 if va_por < 5 else 0.06
	_alba = move_toward(_alba, meta, dt * 0.02)
	avioneta.paso(dt)
	_cruzan_con_la_camilla(dt)
	if _escena >= 0.0:
		_se_levanta_uno(dt)
	var x := j.josefa.centro()
	if j.josefa.quieta or not j.josefa.viva():
		return
	match va_por:
		0:
			if x > 206.0:
				j.hud.decir("c5Enfermera", _viene_la_voluntaria)
		1:
			_lleva()
			if x > ARMAZON - 36.0:
				_deja()
				_sigue(2)
				j.hud.decir("c5Lona", func() -> void: voluntaria.va(CAMILLA + 52.0, true))
		3:
			_lleva()
			if x > PUERTA - 92.0:
				_entran_la_camilla()
		8:
			if x > 1960.0 and j.zona == "piso":
				_la_lista()
	if j.zona == "carpa" and va_por == 4 and x > 3074.0:
		medica.hace("quieto")
		medica.cara = -1
		j.hud.decir("c5Medica", func() -> void:
			_sigue(5)
			_escena = 0.0
			_mira = TAPADO - 60.0
			j.sonido.musica(""))

## La enfermera se va corriendo, que la llaman, y viene la que lo hace trabajar.
func _viene_la_voluntaria() -> void:
	va_por = 1 # sin guardar todavía: si se corta acá, se empieza de nuevo
	j.josefa.quieta = true
	_mira = 300.0
	enfermera.va(860.0, true, func() -> void: enfermera.visible = false, 20.0)
	voluntaria.va(j.josefa.centro() + 72.0, true, func() -> void:
		voluntaria.cara = -1
		_mira = INF
		j.hud.decir("c5Voluntaria", func() -> void:
			_levanta("lona")
			j.sonido.toca_en("lona", j.josefa.centro())
			_sigue(1)))

## De fondo, cada tanto pasan dos corriendo con una camilla.
func _cruzan_con_la_camilla(dt: float) -> void:
	_camilla_espera -= dt
	if _camilla_espera > 0.0:
		return
	_camilla_x -= dt * 62.0
	if _camilla_x < 1240.0:
		_camilla_x = 2040.0
		_camilla_espera = 7.0
	for i in 3:
		var g := _camilleros[i]
		g.visible = _camilla_espera <= 0.0
		g.x = _camilla_x + 36.0 - i * 36.0
		g.cara = -1
		if i != 1:
			g.hace("llevaat" if i == 0 else "lleva")
	_camilleros[1].alto = 17.0 + (1.0 if fmod(j.tiempo * 12.0, 6.0) < 3.0 else 0.0)

func _entran_la_camilla() -> void:
	j._negro_meta = 1.0
	j.luego(0.5, func() -> void:
		_deja()
		_sigue(4)
		voluntaria.planta_en(PUERTA + 40.0, -1)
		_alba = 0.26
		j._negro_meta = 0.0
		j.despues(0.6, _di("c5Llegan")))

## El que habían tapado se levanta. La médica grita, entran dos militares y lo bajan. Tomero mira: no llega a hacer nada.
func _se_levanta_uno(dt: float) -> void:
	var z: Poseido = _de("carpa")[0]
	var antes := _escena
	if not j.hud.hablando():
		_escena += dt
	var pasa := func(s: float) -> bool: return antes < s and _escena >= s
	if pasa.call(0.5):
		_tapado.hace("mueve")
		j.sonido.toca_en("lona", TAPADO)
	if pasa.call(1.9):
		j.sonido.toca_en("lona", TAPADO)
		_tapado.hace("levanta", true, func() -> void:
			_tapado.visible = false
			_sabana.visible = true
			_larga("carpa")
			z.hondo = 22.0
			j.sonido.musica("ente"))
	if pasa.call(3.3):
		medica.hace("quieto")
		medica.cara = 1
		j.hud.decir("c5Guardia", func() -> void:
			medica.va(3000.0, true, func() -> void: medica.cara = 1)
			for i in 2:
				guardias[i].visible = true
				guardias[i].planta_en(j.cam_x - 20.0 - i * 26.0, 1)
				guardias[i].va(ALTO[i], true, func() -> void: guardias[i].hace("apunta")))
	if _llegaron < 0.0 and _escena > 3.3 and guardias.all(func(g: Peleador) -> bool: return g.visible and not g.yendo()):
		_llegaron = _escena
	if _llegaron >= 0.0:
		for i in 3:
			if pasa.call(_llegaron + TIROS[i]):
				guardias[i % 2].dispara(z, i == 2, 1 if i < 2 else 9)
				j.sacudir(0.2)
		if pasa.call(_llegaron + 3.0):
			for g in guardias:
				g.hace("quieto")
			medica.cara = 1
			j.sonido.musica("")
			j.hud.decir("c5Despejado", func() -> void:
				_escena = -1.0
				_mira = INF
				_sigue(8)
				guardias[1].va(2780.0)
				j.sonido.musica("gambarte"))
	if z.visible: # el juego está en la escena: a él lo mueve ella
		z.paso(dt, 3020.0, 0.0, z.x > TAPADO - 34.0 or z.modo != "camina")

func _la_lista() -> void:
	voluntaria.cara = -1
	soldado.hace("da")
	j.hud.decir("c5Lista", func() -> void:
		soldado.hace("quieto")
		var p := j.partida
		p.fal = true
		p.con_fal = true
		p.con_escopeta = false
		p.balas_fal = j.ajustes.fal_balas
		j.sonido.toca("agarra")
		_sigue(9)
		j.hud.tutorial("fal"))

func lugares() -> Array:
	if j.zona == "carpa":
		var l := [[BEBEDERO, "BEBEDERO", _di("c5NoTomar")], [FRASCOS, "FRASCOS", _di("c5Frascos")]]
		if va_por == 8:
			l.append([ADENTRO, "SALIR", _sale])
		return l
	match va_por:
		2: return [[CAMILLA - 24.0, "LEVANTAR", _agarra_la_camilla]] if not voluntaria.yendo() else []
		4: return [[PUERTA, "ENTRAR", func() -> void: j.cambiar_zona("carpa", ADENTRO + 14.0, 1)]]
		9: return [[2036.0, "SUBIR", func() -> void: j.va_a_cap5(VIAJE, 10)]]
	return []

func _agarra_la_camilla() -> void:
	en_el_piso.visible = false
	j.hud.decir("c5Camilla", func() -> void:
		_levanta("camilla")
		_sigue(3))

func _sale() -> void:
	j.cambiar_zona("piso", PUERTA, 1)

# ---------- la luz ----------

func _prendido(i: int) -> float:
	return clampf(1.0 - _alba * 1.6, 0.25, 1.0) * (0.94 + 0.06 * sin(j.tiempo * 6.0 + i * 5.0))

func _de_adentro(i: int) -> float:
	return 1.0 if _escena < 0.0 or i != 2 else 0.75 + 0.25 * signf(sin(j.tiempo * 13.0)) * float(_escena < 3.0)

func luces(pone: Callable) -> void:
	var medio := j.cam_x + j.ancho / 2.0
	_fogonazos(pone)
	if j.zona == "carpa":
		for i in LAMPARAS.size():
			if absf(LAMPARAS[i] - medio) < j.ancho / 2.0 + 150.0:
				pone.call(Vector3(LAMPARAS[i], 66, 4), 210.0, Vector3(2.3, 1.7, 0.95) * _de_adentro(i), 0.5)
		return
	for i in FAROLES.size():
		if absf(FAROLES[i] - medio) < j.ancho / 2.0 + 60.0:
			pone.call(Vector3(FAROLES[i], Datos.PISO - 88.0, 30), 150.0, Vector3(1.9, 1.35, 0.7) * _prendido(i), 0.3)

func luz() -> Dictionary:
	if j.zona == "carpa":
		return {"uRebote": j.ajustes.rebote * (0.95 * _de_adentro(1) + 0.1), "uAmb": Vector3(0.11, 0.1, 0.1), "uNiebla": Vector4.ZERO}
	return _luz_de_afuera(_alba, Vector3(60, 50, -34), Vector3(1.1, 0.8, 0.44) * _prendido(0), 106.0)
