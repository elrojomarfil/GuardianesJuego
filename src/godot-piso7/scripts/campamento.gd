class_name Campamento
extends Cap5
## Cap. 5, primera parte: el campamento médico en la cancha del Gambarte. Una enfermera le cuenta
## qué saben y le ofrece una cama, y él ayuda a levantarlo. Es un lugar seguro: acá no se despierta ninguno (pedido de Cris). En la cama de la
## carpa se duerme cuando se quiera: devuelve la vida y guarda la partida (juego.guardar_en_la_cama).
## Lo modela herramientas/modelar_cap5.py. De 0 a 9 en partida.c5: 0 llega, 1 lleva la lona, 2 va por la camilla, 3 la lleva, 4 la dejó,
## 8 al auto, 9 ya tiene el fusil. (5, 6 y 7 eran de antes: el 5 se retoma desde el 4 y los otros desde el 8.)

const ARMAZON := 520.0
const CAMILLA := 800.0
const PUERTA := 1166.0 ## la de la carpa grande
const ADENTRO := 2748.0
const FRASCOS := 3032.0
const BEBEDERO := 2889.0
const AUTO := 2140.0
const DEL_QUE_TRAEN := 3196.0 ## el catre del que llevan en la camilla
const CAMA := 3384.0 ## la que está libre
const LAMPARAS := [2800.0, 2980.0, 3170.0, 3370.0]
const FAROLES := [60, 170, 330, 470, 600, 760, 960, 1110, 1250, 1460, 1620, 1720, 1880, 2090]

var enfermera: Gente
var voluntaria: Gente
var medica: Gente
var chofer: Gente
var pibe: Gente
var soldado: Peleador ## el que le da el fusil
var carga: Gente ## lo que llevan entre los dos
var en_el_piso: Gente ## la camilla, antes de levantarla
var avioneta := Avioneta.new()
var _paciente: Gente ## el que trajeron, ya en su catre
var _cama: Gente
var _duerme := false
var _camilleros: Array[Gente] = [] ## los que cruzan corriendo con una camilla: el de atrás, lo que llevan y el de adelante
var _camilla_x := 1900.0
var _camilla_espera := 0.0
var _alba := 0.42 ## qué hora es: 0.42 el atardecer, 0 la noche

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
	_pone_cielo(false, 1100.0, true)
	avioneta.armar(j)
	add_child(avioneta)
	materiales.append_array(avioneta.materiales)
	avioneta.poner(60, Datos.PISO, 92)
	avioneta.luna = Vector3(60, 50, -34)
	for q: Array in [[3088.0, "enfermo0", "carpa", 24.0], [2935.0, "enfermo_tose", "carpa", 24.0], [3320.0, "enfermo2", "carpa", 24.0], [1480.0, "enfermo1", "piso", 40.0], [1716.0, "enfermo2", "piso", 44.0]]:
		_cosa("catre", q[0], q[3], q[2])
		_cosa(q[1], q[0], q[3] - 0.4, q[2])
	_cosa("catre", DEL_QUE_TRAEN, 24.0, "carpa")
	_paciente = _cosa("enfermo1", DEL_QUE_TRAEN, 23.6, "carpa")
	_cama = _cosa("catre", CAMA, 16.0, "carpa")
	_puebla_de_gente()
	enfermera = _alguien("enfermera", 262, -1, 0.0, "ENFERMERA")
	voluntaria = _alguien("voluntaria", 420, -1, 0.0, "VOLUNTARIA")
	medica = _alguien("medica", 3124, -1, 0.0, "MÉDICA", "carpa")
	chofer = _alguien("chofer", 2010, -1, 0.0, "CHOFER")
	pibe = _alguien("pibe", 2092, -1, 8.0, "PIBE")
	soldado = _uno_que_pelea("soldado", 2064, -1, true, 5.0, "SOLDADO")
	en_el_piso = _cosa("carga_camilla", CAMILLA + 14.0)
	carga = _cosa("carga_lona", 0)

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
	_despierto()
	avioneta.visible = true
	enfermera.visible = n < 2 and not _recibido()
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
	_paciente.visible = n >= 4

func punto() -> Array:
	if j.partida.visto.get("c5EnLaCama", false): # se guardó ahí: se levanta al lado
		return ["carpa", CAMA - 40.0, -1]
	match va_por:
		0: return ["piso", 120.0, 1]
		1: return ["piso", 200.0, 1]
		2: return ["piso", ARMAZON, 1]
		3: return ["piso", CAMILLA - 20.0, 1]
		4: return ["piso", PUERTA - 60.0, 1]
		8: return ["piso", PUERTA, 1]
	return ["piso", 1900.0, 1]

func musica() -> String:
	return "gambarte"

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
	var x := j.josefa.centro()
	if j.josefa.quieta or not j.josefa.viva():
		return
	match va_por:
		0:
			if x > 206.0 and j.zona == "piso":
				if _recibido():
					_viene_la_voluntaria()
				else:
					j.hud.decir("c5Enfermera", _elige_si_descansa)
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
			medica.cara = 1
			medica.hace("atiende")
			_sigue(8))

func _recibido() -> bool:
	return j.partida.visto.get("c5Recibido", false)

## La cama que le ofrece la enfermera: se puede ir a dormir primero o ponerse a ayudar. La cama queda para cuando quiera.
func _elige_si_descansa() -> void:
	j.hud.elegir([["DESCANSAR", func() -> void:
		j.partida.visto.c5Recibido = true
		_mira = j.josefa.centro() # que no camine mientras se funde a negro
		j.cambiar_zona("carpa", CAMA - 40.0, 1, func() -> void:
			_mira = INF
			enfermera.visible = false
			_se_acuesta())],
		["DAR UNA MANO", func() -> void:
			j.partida.visto.c5Recibido = true
			_viene_la_voluntaria()]])

## La enfermera se va corriendo, que la llaman, y viene la que lo hace trabajar.
func _viene_la_voluntaria() -> void:
	va_por = 1 # sin guardar todavía: si se corta acá, se empieza de nuevo
	j.josefa.quieta = true
	_mira = 300.0
	if enfermera.visible:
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
		_paciente.visible = true
		voluntaria.planta_en(PUERTA + 40.0, -1)
		_alba = 0.26
		j._negro_meta = 0.0
		j.despues(0.6, _di("c5Llegan")))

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
		if not _duerme:
			l.append([CAMA, "DORMIR", _se_acuesta])
		if va_por != 4: # con la camilla recién entrada, primero la médica
			l.append([ADENTRO, "SALIR", _sale])
		return l
	var entra := [PUERTA, "ENTRAR", func() -> void: j.cambiar_zona("carpa", ADENTRO + 14.0, 1)]
	match va_por:
		2: return [[CAMILLA - 24.0, "LEVANTAR", _agarra_la_camilla], entra] if not voluntaria.yendo() else [entra]
		4, 8: return [entra]
		9: return [entra, [2036.0, "SUBIR", func() -> void: j.va_a_cap5(VIAJE, 10)]]
	return []

func _agarra_la_camilla() -> void:
	en_el_piso.visible = false
	j.hud.decir("c5Camilla", func() -> void:
		_levanta("camilla")
		_sigue(3))

func _sale() -> void:
	j.partida.visto.erase("c5EnLaCama")
	j.cambiar_zona("piso", PUERTA if va_por > 0 else 230.0, 1, j.guardar_cap5.bind(numero)) # si durmió antes que nada, vuelve a donde lo recibieron

## Duerme: se lo ve en el catre, con el sombrero en la cara, y al despertar tiene toda la vida y la partida guardada.
func _se_acuesta() -> void:
	j._negro_meta = 1.0
	_mira = CAMA
	j.luego(0.6, func() -> void:
		_duerme = true
		_cama.quien = "tomero_duerme"
		_cama._t = 0.0
		j._negro_meta = 0.0)
	j.luego(4.4, func() -> void: j._negro_meta = 1.0)
	j.luego(5.3, func() -> void:
		if j.planta != self or j.en_portada(): # se fue al menú mientras dormía
			_despierto()
			return
		_despierto()
		_mira = INF
		j._negro_meta = 0.0
		j.partida.vida = j.ajustes.vida
		j.josefa.px = CAMA - 40.0 - 22.0
		j.josefa.mirando = -1
		var primera: bool = not j.partida.visto.get("c5Durmio", false)
		j.partida.visto.merge({"c5Durmio": true, "c5EnLaCama": true}, true)
		var pudo := j.guardar_en_la_cama()
		j.hud.avisar("PARTIDA GUARDADA" if pudo else "ESTE NAVEGADOR NO DEJA GUARDAR")
		if primera:
			j.despues(1.0, _di("c5Durmio")))

func _despierto() -> void:
	_duerme = false
	_cama.quien = "catre"

func foco() -> float:
	return CAMA if _duerme else INF

# ---------- la luz ----------

func _prendido(i: int) -> float:
	return clampf(1.0 - _alba * 1.6, 0.25, 1.0) * (0.94 + 0.06 * sin(j.tiempo * 6.0 + i * 5.0))

func luces(pone: Callable) -> void:
	var medio := j.cam_x + j.ancho / 2.0
	if j.zona == "carpa":
		for i in LAMPARAS.size():
			if absf(LAMPARAS[i] - medio) < j.ancho / 2.0 + 150.0:
				pone.call(Vector3(LAMPARAS[i], 66, 4), 210.0, Vector3(2.3, 1.7, 0.95), 0.5)
		return
	for i in FAROLES.size():
		if absf(FAROLES[i] - medio) < j.ancho / 2.0 + 60.0:
			pone.call(Vector3(FAROLES[i], Datos.PISO - 88.0, 30), 150.0, Vector3(1.9, 1.35, 0.7) * _prendido(i), 0.3)

func luz() -> Dictionary:
	if j.zona == "carpa":
		return {"uRebote": j.ajustes.rebote * 1.05, "uAmb": Vector3(0.11, 0.1, 0.1), "uNiebla": Vector4.ZERO}
	return _luz_de_afuera(_alba, Vector3(60, 50, -34), Vector3(1.1, 0.8, 0.44) * _prendido(0), 106.0)
