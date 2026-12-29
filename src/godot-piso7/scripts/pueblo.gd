class_name Pueblo
extends Tunuyan
## Tunuyán, afuera: la avioneta sin nafta en un camino de tierra, los animales secos, un caballo ensillado, y el campo para recorrerlo hasta la casa
## de los vecinos. No hay carrera ni recorrido: se va por donde uno quiera, para los dos lados y a lo ancho del camino, a caballo o a pie. La palanca
## lo apura según cuánto se corre (paso, trote, galope); el botón salta; ACCIÓN es la escopeta; BAJAR lo deja ahí y SILBAR lo llama. Lo tirado en el
## camino lo esquiva solo. En el camino hay lugares (LUGARES), y en la plaza, una manada quieta: oye. Al paso no se entera; al galope o de un tiro,
## se viene, y se la deja atrás corriendo. De a caballo los poseídos son dibujos; al bajarse, pelean de verdad. herramientas/modelar_tunuyan.py.
## En partida.c8: 0 recién aterriza, 1 a caballo, 2 en la puerta, 20 la vuelta en la avioneta.

const TRAMO := 480.0
const ORDEN := [1, 0, 0, 1, 0, 1, 0, 1, 5, 2, 3, 4, 2, 5, 0, 1, 0, 1, 6, 0, 1] ## los dos primeros quedan antes de x = 0
const SOMBRA_Z := 0.0
const AVIONETA := Vector2(170, 26)
const SUELTO := 640.0 ## dónde está el caballo
const LLEGA := 7790.0 ## ahí se baja
const PUERTA := 7890.0 ## la de los vecinos
const DESDE := 420.0 ## para atrás no pasa de la avioneta
const TRANCO := {"camina": 40.0, "trota": 57.0, "galopa": 126.0} ## cuánto avanza en un tranco (el largo de la pisada en arte/caballo.px.js)
const PISADAS := {"camina": [0.0, 0.25, 0.5, 0.75], "trota": [0.0, 0.5], "galopa": [0.0, 0.13, 0.36, 0.5]} ## cuándo pisa cada pata
const HASTA := 8260.0
const CERCA := -24.0 ## a lo ancho del camino: lo más cerca de la cámara
const LEJOS := 62.0 ## y lo más lejos
const LUGARES := [[1250.0, "LA DIFUNTA CORREA"], [2060.0, "EL BEBEDERO"], [2560.0, "EL PUESTO"], [3960.0, "EL ALMACÉN"], [4560.0, "LA PLAZA"], [6200.0, "LA TROPILLA"], [LLEGA, "LA CASA"]]
const ERMITA := 1250.0
const BEBEDERO := 2060.0
const PUESTO := 2560.0
const ALMACEN := 3908.0 ## la puerta
const CAJONES := 4190.0
const CARRO := 4650.0
const TROPILLA := Vector2(5500, 7300) ## por dónde andan los caballos sueltos
## Lo que ocupa lugar: x, qué es, z, y cuánto mide para cada lado. El caballo lo rodea.
const ESTORBOS := [[1480.0, "tronco", 66.0, 12.0, 41.0], [3060.0, "fardos", 74.0, 22.0, 44.0], [CARRO, "carro", 66.0, 40.0, 30.0], [5320.0, "tronco", 70.0, 12.0, 41.0], [6060.0, "fardos", 72.0, 22.0, 44.0], [7120.0, "tronco", 64.0, 12.0, 41.0],
	[ERMITA, "ermita", 0.0, 56.0, 0.0], [BEBEDERO, "bebedero", 0.0, 52.0, 0.0], [PUESTO, "puesto", 0.0, 80.0, 0.0]]
const DE_LUGAR := {"ermita": 36.0, "bebedero": 45.0, "puesto": 66.0} ## estos llegan hasta el fondo: desde qué z molestan
const HAY := [[1720.0, "mujer", 38.0], [2470.0, "poseido", 46.0, "puesto"], [2566.0, "mujer", 54.0, "puesto"], [2640.0, "poseido", 42.0, "puesto"], [3330.0, "gordo", 8.0], [3620.0, "mujer", 50.0], [4060.0, "marido", 52.0],
	[4392.0, "poseido", 52.0, "manada"], [4430.0, "mujer", 60.0, "manada"], [4452.0, "marido", 44.0, "manada"], [4490.0, "gordo", 56.0, "manada"], [4512.0, "esposa", 62.0, "manada"], [4540.0, "poseido", 46.0, "manada"], [4568.0, "mujer", 58.0, "manada"], [4590.0, "marido", 50.0, "manada"], [4606.0, "poseido", 62.0, "manada"],
	[5180.0, "gordo", 30.0], [5470.0, "mujer", -4.0], [6460.0, "poseido", 20.0], [6520.0, "esposa", 48.0], [6900.0, "marido", 4.0], [7380.0, "mujer", 34.0]]
const COMIDA := [[3560.0, 10.0], [6040.0, 6.0]]
const SECOS := [["seco_vaca", 330.0, 20.0], ["seco_oveja", 486.0, 36.0], ["seco_vaca2", 1080.0, 44.0], ["seco_oveja", 1490.0, 30.0], ["seco_vaca", 2150.0, 46.0], ["seco_gallina", 3390.0, 34.0], ["seco_vaca2", 3700.0, 48.0], ["seco_gallina", 4800.0, 28.0], ["seco_vaca", 5960.0, 46.0], ["seco_oveja", 6660.0, 40.0], ["seco_gallina", 7660.0, 40.0]]

var caballo: Gente
var vecino: Gente
var avioneta: Avioneta
var _monta := false ## va arriba
var _v := 0.0
var _y := 0.0 ## cuánto se levantó del piso
var _vy := 0.0
var _x := 0.0
var _para := 0.0 ## cuánto le falta para dejar de encabritarse
var _tiro := 0.0
var _destello := 0.0
var _muerde := 0.0 ## cuánto falta para que el que lo agarró vuelva a morder
var _agarrado := false
var _z := 0.0 ## por dónde va, a lo ancho del camino
var _gira_z := 0.0
var _paso_t := 0.0
var _polvo := 0.0
var _oyen := 0.0 ## cuánto oyó la manada: en 1, se viene
var _vienen := false
var _relincho_t := -9.0
var _dice := "" ## lo que se dice sin frenar
var _dice_t := 0.0
var _alba := 1.0
var _despega := 0.0
var _cara := 1 ## para dónde va
var _gira := -1.0 ## por dónde va la media vuelta, de 0 a 1; -1: no está girando
var _gira_v := 0.0 ## a cuánto venía
var _frena := false ## viene clavando las patas
var _alza := -1.0 ## se levanta de manos: por dónde va
var _paso_f := 0.0 ## por dónde va el tranco, de 0 a 1: sale de lo que avanza
var _mira_x := 1.0 ## hacia dónde se adelanta la cámara
var _estorbos: Array[Dictionary] = []
var _van: Array[Dictionary] = [] ## los poseídos: a caballo son dibujos (dib); a pie, el que pelea es real
var _tropilla: Array[Dictionary] = []
var puestero: Gente
var _cajas: Array[Dictionary] = []
var _sombra: Node3D

func _init() -> void:
	super()
	numero = PUEBLO

func exterior() -> bool:
	return true

func camara() -> Vector2:
	return Vector2(20, HASTA + 160.0)

func paredes() -> Vector2:
	return Vector2(-900, LLEGA + 900.0)

func limites() -> Vector2:
	return Vector2(40, HASTA if va_por in [1, 2] else 1010.0) # sin el caballo no se va lejos

func topes() -> Array:
	return [-900, LLEGA + 900.0]

func foco() -> float:
	if va_por == 20:
		return 330.0 + _despega * 0.9
	return _x + _mira_x * (78.0 + _v * 0.42) if _monta else INF

func baja_ojo() -> float:
	return -10.0 if _monta else 0.0

func musica() -> String:
	return "vuelo" if va_por == 20 else "ente" if _vienen else "tunuyan"

func punto() -> Array:
	return ["piso", 236.0 if va_por < 2 else PUERTA - 50.0, 1]

func se_ve(_tipo: String) -> bool:
	return false # la malla trae moldes: se ven las copias

func _copia(tipo: String) -> Node3D:
	for g in _grupos:
		if g.tipo == tipo:
			var n: Node3D = (g.nodo as Node3D).duplicate()
			n.visible = true
			$Habitaciones.add_child(n)
			return n
	return null

func _puebla() -> void:
	_pone_cielo(false, 560.0) # el camino va para el norte: de frente se mira al oeste
	for i in ORDEN.size():
		_copia("tramo%d" % ORDEN[i]).position = Datos.p3((i - 2) * TRAMO, 0, 0)
	_sombra = _copia("sombra")
	avioneta = Avioneta.new()
	add_child(avioneta)
	avioneta.armar(j)
	materiales.append_array(avioneta.materiales)
	for q: Array in SECOS:
		_de_la_hoja_del_caballo(q[0], "", q[1], q[2])
	caballo = _de_la_hoja_del_caballo("caballo", "come", SUELTO, 0.0)
	vecino = _alguien("tuvecino", PUERTA, -1, 60.0, "VECINO")
	puestero = _alguien("tupuestero", PUESTO - 20.0, -1, 96.0, "PUESTERO")
	puestero.alto = 63.0
	for q: Array in ESTORBOS:
		_copia(q[1]).position = Datos.p3(q[0], 0, q[2])
		var desde: float = DE_LUGAR.get(q[1], q[2] - q[4])
		_estorbos.append({"x": q[0], "que": q[1], "largo": q[3], "desde": desde})
	for q: Array in COMIDA:
		_cajas.append({"x": q[0], "z": q[1], "dib": _de_la_hoja_del_caballo("cosa", "comida", q[0], q[1]), "ya": false})
	for i in HAY.size():
		var q: Array = HAY[i]
		var de: String = q[3] if q.size() > 3 else ""
		var z := _uno("campo%d" % i, q[1], q[0], "campo", -1 if i % 3 else 1, 0.0 if de == "manada" else 150.0, "piso", Vector2(-400, 9000))
		_van.append({"casa": q[0], "fondo": q[2], "tipo": q[1], "de": de, "dib": _dibujo_suelto(q[1]), "real": z})
	for i in 3:
		_tropilla.append({"dib": _de_la_hoja_del_caballo("zaino", "come", 6120.0 + i * 95.0, [52.0, 30.0, 58.0][i]), "casa": 6120.0 + i * 95.0})
	for g in _grupos:
		(g.nodo as Node3D).visible = false

func _dibujo_suelto(tipo: String) -> SpriteMundo:
	var z := SpriteMundo.new()
	z.preparar("poseidos", load("res://arte/poseidos.png"), load("res://arte/poseidos-n.png"), Color(1, 1, 0), j.vp_sil)
	if j.ajustes.pelea_3d:
		Poseido.viste_3d(z, tipo)
	z.silueta.visible = false
	add_child(z)
	materiales.append(z.material_override)
	return z

func _acomoda() -> void:
	_monta = false
	_v = 0.0
	_y = 0.0
	_vy = 0.0
	_para = 0.0
	_tiro = 0.0
	_destello = 0.0
	_de_cero()
	_agarrado = false
	_oyen = 0.0
	_vienen = false
	_dice_t = 0.0
	_despega = 0.0
	j.hud.limpio = va_por == 20
	_alba = 0.5 if va_por == 20 else 1.0
	for i in _cajas.size():
		_cajas[i].ya = j.partida.hecho.get("tuComida%d" % i, false)
		(_cajas[i].dib as Gente).visible = not _cajas[i].ya
	var muertos: Array = j.partida.visto.get("muertos%d" % numero, [])
	for i in _van.size():
		var q := _van[i]
		var muerto := String((q.real as Poseido).name) in muertos
		q.merge({"x": q.casa, "z": q.fondo, "ira": q.casa, "modo": "muerto" if muerto else "camina", "vida": 2 if q.tipo == "gordo" else 1, "t": i * 0.37, "vx": 0.0, "vy": 0.0, "y": 0.0, "vio": false, "cara": -1 if i % 3 else 1, "espera": i * 0.7}, true)
	for q in _tropilla:
		q.merge({"v": 0.0, "f": randf(), "corre": 0.0}, true)
		(q.dib as Gente).planta_en(q.casa, 1)
		(q.dib as Gente).hace("come")
	puestero.visible = va_por < 20
	puestero.hace("agita")
	avioneta.visible = true
	avioneta.con_piloto(va_por == 20)
	avioneta.rumbo = 0.0
	avioneta.cabeceo = Avioneta.PARADA
	avioneta.alabeo = 0.0
	avioneta.vueltas = 40.0 if va_por == 20 else 0.0
	avioneta.poner(AVIONETA.x, Datos.PISO, AVIONETA.y)
	caballo.quien = "caballo"
	caballo.alto = 0.0
	caballo.visible = va_por < 20
	caballo.planta_en(SUELTO, -1)
	caballo.hace("come")
	vecino.visible = false
	if va_por == 1: # sigue desde el último lugar que encontró
		caballo.cara = 1
		_sube(j.partida.visto.get("tuDonde", 860.0))
	elif va_por == 2:
		caballo.planta_en(LLEGA, 1)
	if not _monta and va_por < 20:
		_a_pie()
	_dibuja_los_del_camino()

func _de_cero() -> void:
	_cara = 1
	_mira_x = 1.0
	_gira = -1.0
	_alza = -1.0
	_frena = false
	_z = 0.0
	caballo.hondo = 0.0
	caballo._hondo = 0.0

func pone_al_llegar() -> void:
	super()
	if _monta:
		j.josefa.px = _x - 22.0
		j.cam_x = foco() - j.ancho / 2.0

## Empieza la misión.
func empezar() -> void:
	j.titulo_de_capitulo(CAPITULO, "PARA QUE NOS\nENCUENTREN", _di("tuBaja"), false)

## De fondo en la portada: el camino vacío y el caballo solo.
func de_adorno() -> void:
	j.partida.c8 = 0
	acomodar()

# ---------- el caballo suelto ----------

## Si le corren, se va un poco más allá. Hay que llegarle caminando.
func _suelto_espera(dt: float) -> void:
	var d := caballo.x - j.josefa.centro()
	if caballo.yendo():
		return
	if absf(d) < 190.0 and j.josefa.estado == "corre" and _para <= 0.0 and not j.partida.hecho.get("tuCaballo", false): # una vez que se dejó, ya no se va
		var lado := signf(d)
		var a := caballo.x + lado * 170.0
		if a > 960.0 or a < 420.0:
			a = caballo.x - lado * 230.0
		caballo.va(clampf(a, 420.0, 960.0), true, _se_da_vuelta)
		caballo.hace("trota")
		_para = 0.8
		j.sonido.toca_en("bufido", caballo.x, 0.8)
		return
	_para = maxf(0.0, _para - dt)
	if caballo.haciendo in ["gira", "encabrita"]:
		return
	if absf(d) < 74.0 and not j.partida.hecho.get("tuCaballo", false):
		j.partida.hecho.tuCaballo = true
		caballo.cara = -1 if d > 0.0 else 1 # lo mira
		caballo.hace("encabrita", true, func() -> void: caballo.hace("quieto"))
		j.sonido.toca_en("relincho", caballo.x, 0.9)
		j.despues(0.9, _di("tuCaballo"))
	elif absf(d) > 220.0:
		if caballo.haciendo == "quieto":
			caballo.hace("come")
	elif caballo.haciendo != "come" or absf(d) < 150.0: # si se le acercan, deja de comer
		_se_entretiene(caballo, dt)

## Suelto también gira: no cambia de lado de golpe.
func _se_da_vuelta() -> void:
	if (caballo.x - j.josefa.centro()) * caballo.cara > 0.0:
		caballo.hace("gira", true, func() -> void:
			caballo.cara = -caballo.cara
			caballo.hace("quieto"))

func _montar() -> void:
	var antes_ := va_por
	_sigue(1)
	_a_caballo()
	var z := caballo.hondo
	_sube(caballo.x)
	_z = z
	j.sonido.toca("bufido", 0.6)
	if antes_ == 0:
		j.hud.tutorial("cabalgata")

func _sube(x: float) -> void:
	_monta = true
	_x = x
	_v = 0.0
	_y = 0.0
	_de_cero()
	_cara = caballo.cara
	_mira_x = _cara
	caballo._meta = INF
	caballo.quien = "tomerocuero" if j.partida.campera else "tomero"
	caballo.hace("mquieto")
	caballo.x = x

func _baja() -> void:
	_monta = false
	_v = 0.0
	j.hud.vuelo = {}
	caballo.quien = "caballo"
	caballo.alto = 0.0
	caballo.planta_en(_x, _cara)
	caballo.hondo = _z
	caballo._hondo = maxf(_z, 18.0) # queda atrás de él
	j.josefa.reiniciar(_x + _cara * 26.0 - 22.0)
	j.josefa.mirando = _cara
	j.josefa.visible = true
	j.sonido.toca_en("pisa", _x)
	_a_pie()

## Al bajarse, los que eran dibujos pelean de verdad, y al subir vuelven a ser dibujos.
func _a_pie() -> void:
	for q in _van:
		if q.modo != "camina":
			continue
		var z: Poseido = q.real
		z.casa = q.x
		z.volver(true)
		z.modo = "quieto" # acá nadie está tirado
		z.vida = maxi(1, z.vida - (0 if q.vida > 1 or q.tipo != "gordo" else 3))
		z.cara = q.cara
		z.hondo = q.z
		z.lejos = q.z
		z.visible = true
		if q.vio:
			z.despertar()
	_dibuja_los_del_camino()

func _a_caballo() -> void:
	for q in _van:
		var z: Poseido = q.real
		if q.modo != "camina":
			continue
		if not z.vivo(): # si todavía está cayendo, que termine
			q.modo = "muerto"
			continue
		q.x = z.x
		q.z = z.hondo
		q.vio = z.vio
		z.modo = "nada"
		z.visible = false

# ---------- a caballo ----------

func antes(e: Dictionary) -> void:
	if not _monta:
		return
	var manda := va_por == 1 and j._cayo_t < 0.0 and not j.hud.hablando()
	if manda:
		_maneja(e, get_process_delta_time())
	if not _monta:
		return
	if not manda:
		_frena = false
		_v = move_toward(_v, 0.0, get_process_delta_time() * 160.0)
	var va := func(x: float) -> float: return clampf((x - DESDE) / (LLEGA - DESDE), 0.0, 1.0)
	j.hud.vuelo = {"ruta": true, "vidas": true, "titulo": "×%d" % j.partida.cartuchos, "meta": "", "va": va.call(_x), "aguante": 0.0, "de": 0, "manda": manda, "boton": "TIRAR", "salta": true, "dice": _dice, "seve": clampf(_dice_t * 2.0, 0.0, 1.0),
		"baja": _puede_bajar(), "lugares": LUGARES.map(func(q: Array) -> Array: return [va.call(q[0]), _conoce(q[1])])}

func _puede_bajar() -> bool:
	return _v < 46.0 and _y <= 0.0 and _gira < 0.0 and _alza < 0.0 and _para <= 0.0

func _conoce(que: String) -> bool:
	return j.partida.visto.get("lugar " + que, false)

## La palanca, medida hacia donde mira: adelante lo apura según cuánto se corre, en el medio se va parando y para atrás frena y gira. Para arriba y
## para abajo lo lleva a lo ancho del camino; si estaba parado, arranca al paso.
func _maneja(e: Dictionary, dt: float) -> void:
	var c := j.ajustes
	var p: Vector2 = e.palanca
	var quiere := p.x * _cara
	var salta: bool = e.salto
	if e.get("baja", false) and _puede_bajar():
		_baja()
		return
	if _para > 0.0 or _gira >= 0.0 or _alza >= 0.0:
		return
	if _y <= 0.0:
		if quiere < -0.2:
			if _v > 62.0:
				if not _frena and _v > 120.0:
					_relincha()
				_frena = _v > 95.0 or _frena
				_v = move_toward(_v, 0.0, dt * c.caballo_frena)
			else:
				_pega_la_vuelta()
				return
		else:
			_frena = false
			var meta := 0.0
			if quiere > 0.15:
				meta = c.caballo_paso if quiere < 0.4 or e.get("corre", false) else c.caballo_trote if quiere < 0.66 else c.caballo_max
			if meta == 0.0 and absf(p.y) > 0.45 and (_z < LEJOS if p.y < 0.0 else _z > CERCA):
				meta = c.caballo_paso
			if _agarrado:
				meta = minf(meta, 80.0)
			_v = move_toward(_v, meta, dt * (c.caballo_afloja if meta < _v else c.caballo_acelera))
		if absf(p.y) > 0.25 and _v > 8.0:
			_z = clampf(_z - p.y * c.caballo_ancho * minf(1.0, 0.45 + _v / 160.0) * dt, CERCA, LEJOS)
		if salta:
			if _v > 60.0:
				_salta()
			else:
				_alza = 0.0
				_relincha()
				return
	if (e.accion_toco or e.accion) and _tiro <= 0.0:
		_tira()

func _salta() -> void:
	_frena = false
	_v = maxf(_v, 125.0)
	_vy = j.ajustes.caballo_salta
	_y = 0.1

## La media vuelta: sigue caminando mientras gira, como en un círculo. Yendo hacia la casa se abre hacia la cámara, y volviendo hacia el fondo:
## con dos seguidas queda donde estaba.
func _pega_la_vuelta() -> void:
	_frena = false
	_gira = 0.0
	_gira_v = maxf(_v, 34.0)
	_gira_z = _z

func _da_la_vuelta(dt: float) -> void:
	var antes_ := _gira
	_gira = minf(1.0, _gira + dt / j.ajustes.caballo_vuelta)
	_x += _cara * cos(_gira * PI) * _gira_v * dt
	_z = clampf(_gira_z - _cara * (1.0 - cos(_gira * PI)) * 0.5 * j.ajustes.caballo_vuelta_ancho, CERCA, LEJOS)
	for k: float in [0.1, 0.35, 0.6, 0.85]:
		if antes_ < k and _gira >= k:
			j.sonido.toca_en("casco-camina", _x, 0.5, randf_range(0.92, 1.08))
			_levanta_polvo(2)
	_v = 0.0
	if _gira >= 1.0:
		_gira = -1.0
		_cara = -_cara
		_v = _gira_v * 0.9

## Se levanta de manos y al bajar voltea a los que tenga adelante.
func _de_manos(dt: float) -> void:
	var antes_ := _alza
	_alza += dt / 0.8
	_v = 0.0
	if antes_ < 0.62 and _alza >= 0.62:
		for q in _van:
			var d: float = (q.x - _x) * _cara
			if q.modo == "camina" and d > -4.0 and d < j.ajustes.caballo_manos + 14.0 and absf(q.z - _z) < 34.0:
				_lo_baja(q, "vuela", _cara * 110.0, 95.0)
				manchas.salpica(q.x, Datos.PISO - 44.0, 14, 1.0, "poseido")
				j.sonido.toca_en("golpe", q.x)
		j.sacudir(0.14)
	if _alza >= 1.0:
		_alza = -1.0
		_levanta_polvo(6)
		j.sonido.toca_en("casco-trota", _x, 0.8)

## Tira para adelante: los perdigones se abren y a uno o dos los voltea.
func _tira() -> void:
	_tiro = j.ajustes.caballo_espera
	if j.partida.cartuchos <= 0:
		j.sonido.toca("vacia")
		j.hud.avisar("SIN CARTUCHOS · AL GALOPE")
		return
	j.partida.cartuchos -= 1
	_destello = 1.0
	j.sonido.toca("escopeta")
	ruido(_x)
	j.sacudir(0.12)
	var l := _van.filter(func(q: Dictionary) -> bool: return q.modo == "camina" and (q.x - _x) * _cara > 10.0 and (q.x - _x) * _cara < 260.0)
	l.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return absf(a.x - _x) < absf(b.x - _x))
	for q: Dictionary in l.slice(0, 2):
		q.vida -= 2 if absf(q.x - _x) < 170.0 else 1
		manchas.salpica(q.x, Datos.PISO - 34.0, 12, 1.0, "poseido")
		if q.vida <= 0:
			_lo_baja(q, "sincabeza" if randf() < 0.4 else "vuela", _cara * 80.0, 70.0)

func _lo_baja(q: Dictionary, como: String, vx: float, vy: float) -> void:
	q.modo = como
	q.t = 0.0
	q.vx = vx
	q.vy = vy
	j.sonido.toca_en("muere", q.x, 0.7)
	var m: Array = j.partida.visto.get_or_add("muertos%d" % numero, [])
	if String((q.real as Poseido).name) not in m:
		m.append(String((q.real as Poseido).name))

func _cabalga(dt: float) -> void:
	_tiro = maxf(0.0, _tiro - dt)
	_destello = maxf(0.0, _destello - dt * 8.0)
	_para = maxf(0.0, _para - dt)
	if _para > 0.0:
		_v = move_toward(_v, 0.0, dt * 500.0)
	if _y > 0.0:
		_vy -= j.ajustes.caballo_pesa * dt
		_y += _vy * dt
		if _y <= 0.0:
			_y = 0.0
			j.sacudir(0.1)
			for i in 3:
				j.sonido.toca_en("casco-trota", _x, 0.8)
			_levanta_polvo(10)
	if _gira >= 0.0:
		_da_la_vuelta(dt)
	elif _alza >= 0.0:
		_de_manos(dt)
	else:
		_x += _cara * _v * dt
	if _x < DESDE or _x > HASTA:
		_x = clampf(_x, DESDE, HASTA)
		_v = 0.0
	_rodea(dt)
	caballo.hondo = _z
	caballo._hondo = _z
	_mira_x = move_toward(_mira_x, float(_cara), dt * 1.9)
	j.josefa.px = _x - 22.0
	if not j.hud.hablando():
		_los_del_camino(dt)
		_oye_la_manada(dt, 0.0 if _v < 74.0 and _y <= 0.0 else 0.24 if _v < 138.0 else 0.95)
	_huele()
	_pasos(dt)
	_dibuja_caballo(dt)

## El relincho dura dos segundos: si lo frenan varias veces seguidas, no se encima.
func _relincha() -> void:
	if j.tiempo - _relincho_t > 2.4:
		_relincho_t = j.tiempo
		j.sonido.toca_en("relincho", _x, 0.6, randf_range(0.96, 1.04))

## Los cascos de un caballo que no lleva a nadie: más bajo cuanto más lejos.
func _se_oye_lejos(que: String, x: float) -> void:
	var d := absf(x - j.cam_x - j.ancho / 2.0)
	if d < 620.0:
		j.sonido.toca_en(que, x, 0.5 * (1.0 - d / 700.0))

func _marcha() -> String:
	return "camina" if _v < 74.0 else "trota" if _v < 138.0 else "galopa"

## El tranco sale de lo que avanza, así las patas no patinan. Suena y levanta tierra cuando pisa cada una.
func _pasos(dt: float) -> void:
	_polvo -= dt
	if _frena and _v > 60.0 and _y <= 0.0 and _polvo <= 0.0:
		_polvo = 0.03
		_levanta_polvo(2, 16.0)
		_paso_t -= 0.03
		if _paso_t <= 0.0:
			_paso_t = 0.12
			j.sonido.toca_en("casco-trota", _x, 0.5, randf_range(0.7, 0.85))
	if _y > 0.0 or _frena or _v < 5.0 or _gira >= 0.0:
		return
	var m := _marcha()
	var antes_ := _paso_f
	_paso_f += _v * dt / float(TRANCO[m])
	for k: float in PISADAS[m]:
		if antes_ < k and _paso_f >= k or _paso_f >= 1.0 + k:
			if m != "galopa":
				j.sonido.toca_en("casco-" + m, _x, 0.5 if m == "camina" else 0.6, randf_range(0.95, 1.05))
			elif k == 0.0: # la grabación trae la pisada entera, con las cuatro patas: se apura con la velocidad
				j.sonido.toca_en("casco-galopa", _x, 0.75, clampf(_v / j.ajustes.caballo_max, 0.8, 1.05) * randf_range(0.97, 1.03))
			if m != "camina":
				_levanta_polvo(2 if m == "galopa" else 1)
	_paso_f = fposmod(_paso_f, 1.0)

func _levanta_polvo(n: int, adelante := 0.0) -> void:
	for i in n:
		var g := randf_range(0.42, 0.55)
		manchas.suelta(Vector3(_x + _cara * (adelante + randf_range(-30, 26)), Datos.PISO - 2.0, _z + randf_range(-8, 10)), Vector3(_cara * _v * 0.3, randf_range(-34, -8), 0), randf_range(1.4, 3.4), Color(g, g * 0.84, g * 0.64), 0.8, 0.02)

func _dibuja_caballo(dt: float) -> void:
	caballo.x = _x
	caballo.cara = _cara
	caballo.alto = _y
	var que := ""
	var va := 0.0 ## por dónde va el dibujo, de 0 a 1
	if _gira >= 0.0:
		que = "mgira" if _cara > 0 else "mgiratras"
		va = _gira
	elif _para > 0.0:
		que = "mencabrita"
		va = 1.0 - _para / 0.7
	elif _alza >= 0.0:
		que = "mencabrita"
		va = _alza
	elif _y > 0.0: # sube con el cuerpo en alto y baja con las manos adelante
		que = "msalta"
		va = 0.5 - _vy / (2.0 * j.ajustes.caballo_salta)
	elif _frena:
		que = "mfrena"
		va = fposmod(caballo._t * 2.4, 1.0)
	elif _tiro > j.ajustes.caballo_espera - 0.34:
		que = "mtira" if _v > 74.0 else "mtiraq"
		va = _paso_f if _v > 5.0 else 0.0
	elif _v > 5.0:
		que = "m" + _marcha()
		va = _paso_f
	if que == "":
		_se_entretiene(caballo, dt, "m")
		return
	if caballo.haciendo != que:
		var t := caballo._t
		caballo.hace(que)
		caballo._t = t if que == "mfrena" else 0.0
	caballo._cuadro = clampf(va, 0.0, 0.999)

## Lo tirado en el camino no lo para: se abre solo para el lado libre, desde antes de llegar.
func _rodea(dt: float) -> void:
	if _y > 0.0:
		return
	for o in _estorbos:
		var d: float = (o.x - _x) * _cara
		var largo: float = o.largo + 26.0
		if d < -largo or d > largo + 12.0 + _v * 0.6 or _z <= o.desde - 8.0:
			continue
		_z = move_toward(_z, o.desde - 8.0, dt * (90.0 if absf(d) > largo else 220.0))

func _lastima(cuanto: float) -> void:
	if j.partida.vida <= 0.0: # ya cayó
		return
	j.partida.vida -= cuanto
	j.sonido.toca("herida")
	manchas.salpica(_x, Datos.PISO - 62.0, 6, 0.6, "josefa")
	if j.partida.vida <= 0.0 and j._cayo_t < 0.0:
		j._cayo()

func _los_del_camino(dt: float) -> void:
	_agarrado = false
	for q in _van:
		if q.modo == "muerto" or absf(q.x - _x) > 900.0:
			continue
		q.t += dt
		if q.modo == "camina":
			_busca_o_vaga(q, dt)
			if absf(q.x - _x) > 34.0 or absf(q.z - _z) > 24.0 or _y > 26.0:
				continue
			if _v > j.ajustes.caballo_pisa or _y > 0.0:
				_lo_baja(q, "vuela", _cara * (_v * 1.1 + 20.0), 60.0 + _v * 0.4)
				manchas.salpica(q.x, Datos.PISO - 30.0, 18, 1.1, "poseido")
				j.sonido.toca_en("golpe", q.x)
				j.sacudir(0.2)
				_v *= 0.62 if q.tipo == "gordo" else 0.84
				if q.tipo == "gordo":
					_lastima(1.0)
			else:
				q.vio = true
				_agarrado = true
		elif q.modo == "vuela":
			q.x += q.vx * dt
			q.vy -= 420.0 * dt
			q.y = maxf(0.0, q.y + q.vy * dt)
			if q.y <= 0.0:
				q.vx = move_toward(q.vx, 0.0, 300.0 * dt)
	_dibuja_los_del_camino()

## Mientras no se entera anda por su lugar, sin apuro. Si lo ve o lo oye, va; y si se le aleja, se olvida y se queda por ahí.
func _busca_o_vaga(q: Dictionary, dt: float) -> void:
	var lejos := absf(q.x - _x)
	var es: bool = q.de == "manada"
	if not q.vio:
		if es:
			q.vio = _vienen or lejos < 26.0 and absf(q.z - _z) < 26.0
		else:
			q.vio = lejos < (90.0 if _v < 74.0 else 170.0 if _v < 138.0 else 280.0)
	elif lejos > (j.ajustes.manada_pierde if es else 420.0):
		q.vio = false
		q.casa = q.x
		q.ira = q.x
	if q.vio:
		var vel: float = j.ajustes.manada_vel - fmod(float(q.fondo) * 7.0, 34.0) if es and _vienen else 17.0 if (q.x - _x) * _cara > 0.0 else 30.0
		q.cara = 1 if q.x < _x else -1
		if lejos > 24.0:
			q.x += q.cara * vel * dt
		if lejos < 260.0:
			q.z = move_toward(q.z, _z + fmod(float(q.fondo), 9.0) - 4.0, dt * 22.0)
		return
	if q.espera > 0.0:
		q.espera -= dt
		return
	if absf(q.ira - q.x) < 1.0:
		q.espera = randf_range(1.5, 6.0)
		q.ira = q.casa + randf_range(-30.0, 30.0)
		return
	q.cara = 1 if q.ira > q.x else -1
	q.x = move_toward(q.x, q.ira, 8.0 * dt)

## La manada de la plaza no mira: oye. hace: cuánto ruido por segundo hace lo que anda cerca.
func _oye_la_manada(dt: float, hace: float) -> void:
	var l := _van.filter(func(q: Dictionary) -> bool: return q.de == "manada" and q.modo == "camina")
	if l.is_empty():
		_se_calman()
		return
	var yo := _x if _monta else j.josefa.centro()
	var de := func(q: Dictionary) -> float: return absf((q.x if _monta else (q.real as Poseido).x) - yo)
	var cerca: float = l.map(de).min()
	if _vienen:
		if cerca > j.ajustes.manada_pierde:
			_se_calman()
		return
	if cerca < 330.0 and not j.partida.hecho.get("tuManada", false):
		j.partida.hecho.tuManada = true
		_al_paso("tuManada")
	if _oyen >= 1.0: # fue un tiro
		pass
	elif cerca < 380.0 and hace > 0.0:
		_oyen += hace * dt * (1.0 if cerca > 160.0 else 1.6)
	else:
		_oyen = maxf(0.0, _oyen - dt * 0.16)
	if _oyen >= 1.0:
		_vienen = true
		j.sonido.toca("grito-lejos")
		j.sonido.musica("ente")
		j.hud.avisar("TE OYERON")
		if not _monta:
			for q: Dictionary in l:
				(q.real as Poseido).ve = 700.0
				(q.real as Poseido).despertar()

func _se_calman() -> void:
	_oyen = 0.0
	if _vienen:
		_vienen = false
		j.sonido.musica(musica())
	for q in _van:
		if q.de == "manada":
			(q.real as Poseido).ve = 0.0

## Un tiro se oye de lejos.
func ruido(x: float) -> void:
	for q in _van:
		if q.modo != "camina":
			continue
		var d := absf(q.x - x)
		if q.de == "manada" and d < j.ajustes.manada_tiro:
			_oyen = 1.0
		elif q.de != "manada" and d < 330.0:
			q.vio = true

## Lo que se dice sin que nadie se frene, si va a caballo; a pie, como siempre.
func _al_paso(clave: String) -> void:
	if not _monta:
		j.hud.decir(clave)
		return
	_dice = Datos.textos[clave][0].text
	_dice_t = 3.2

func _muerden(dt: float) -> void:
	_muerde = maxf(0.0, _muerde - dt)
	if _agarrado and _muerde <= 0.0 and j._cayo_t < 0.0:
		_muerde = j.ajustes.caballo_muerden
		_lastima(1.0)
		j.sonido.toca_en("muerde", _x)
		j.hud.avisar("¡AL GALOPE!")

func _dibuja_los_del_camino() -> void:
	for q in _van:
		var d: SpriteMundo = q.dib
		d.visible = q.modo != "muerto" and (_monta or q.modo != "camina") and absf(q.x - j.cam_x - j.ancho / 2.0) < 420.0
		if d.visible:
			var parado: bool = q.modo == "camina" and not q.vio and (q.espera > 0.0 or absf(q.ira - q.x) < 1.0)
			_dibuja_uno(d, q.tipo, "quieto" if parado else q.modo, q.t, 4.0 if parado else 7.0 if q.modo == "camina" and not (q.vio and q.de == "manada" and _vienen) else {"camina": 14.0, "vuela": 11.0, "sincabeza": 10.0}[q.modo], q.x, q.z, q.y, q.cara < 0)

func _dibuja_uno(s: SpriteMundo, tipo: String, modo: String, t: float, fps: float, x: float, z: float, y: float, espejo: bool) -> void:
	var cuantos: int = {"camina": 8, "vuela": 6, "sincabeza": 7, "quieto": 4}[modo]
	var i := int(t * fps)
	var k := "%s_%s_%d" % [tipo, modo, i % cuantos if modo in ["camina", "quieto"] else mini(i, cuantos - 1)]
	if j.ajustes.pelea_3d:
		k = Poseido.cuadro_suelto(tipo, modo, t, int(z), 8.0 / fps)
	s.visible = true
	s.hondo = z
	s.poner(k, x - s.medida(k)[2] / 2.0, Datos.PISO + 3.0 - s.medida(k)[3] - y, espejo)

# ---------- lo que hay para encontrar ----------

## Llegar a un lugar por primera vez: su nombre, y si algo sale mal se sigue desde ahí.
func _descubre() -> void:
	var yo := _x if _monta else j.josefa.centro()
	for q: Array in LUGARES:
		if absf(yo - q[0]) < 130.0 and not _conoce(q[1]):
			j.partida.visto["lugar " + q[1]] = true
			j.partida.visto.tuDonde = clampf(q[0] - (260.0 if q[1] == "LA PLAZA" else 60.0), DESDE, HASTA)
			j.hud.avisar(q[1])
			j.guardar_cap5(numero)
	for i in _cajas.size():
		var q := _cajas[i]
		if not q.ya and absf(q.x - yo) < 30.0 and (not _monta or absf(q.z - _z) < 30.0):
			q.ya = true
			j.partida.hecho["tuComida%d" % i] = true
			(q.dib as Gente).visible = false
			_come()

func _come() -> void:
	j.partida.vida = minf(j.ajustes.vida, j.partida.vida + 1.0)
	j.sonido.toca("agarra")
	j.hud.avisar("ALGO PARA COMER")

func _hay_en_el_puesto() -> bool:
	return _van.any(func(q: Dictionary) -> bool: return q.de == "puesto" and q.modo == "camina" and (_monta or (q.real as Poseido).vivo()))

## Arriba del techo: pide ayuda mientras los tenga abajo, y después espera.
func _el_puestero() -> void:
	var yo := _x if _monta else j.josefa.centro()
	var lejos := absf(yo - puestero.x)
	if lejos > 500.0:
		return
	puestero.cara = 1 if yo > puestero.x else -1
	if j.hud.habla() == "PUESTERO":
		puestero.hace("habla")
	elif _hay_en_el_puesto():
		puestero.hace("agita" if lejos < 340.0 else "mira")
		if lejos < 280.0 and not j.partida.hecho.get("tuArriba", false):
			j.partida.hecho.tuArriba = true
			_al_paso("tuArriba")
	elif puestero.haciendo not in ["quieto", "mira"] or fmod(j.tiempo, 9.0) < 0.02:
		puestero.hace("mira" if puestero.haciendo == "quieto" else "quieto")

func _habla_el_puestero() -> void:
	if j.partida.hecho.get("tuManso", false):
		j.hud.decir("tuPuesteroOtra")
		return
	j.partida.hecho.tuManso = true
	j.hud.decir("tuPuestero", func() -> void:
		j.partida.cartuchos += j.ajustes.tunuyan_puestero
		j.sonido.toca("agarra")
		j.hud.avisar("+%d CARTUCHOS" % j.ajustes.tunuyan_puestero))

## Parado delante del bebedero, baja la cabeza, huele y no toma.
func _huele() -> void:
	if j.partida.hecho.get("tuHuele", false) or absf(_x + _cara * 30.0 - BEBEDERO) > 60.0 or _v > 4.0 or _z < 4.0 or _alza >= 0.0 or _gira >= 0.0:
		return
	j.partida.hecho.tuHuele = true
	caballo.hace("magacha", true, func() -> void:
		caballo.hace("mcabecea", true, func() -> void: caballo.hace("mquieto"))
		j.sonido.toca_en("bufido", _x, 0.7)
		j.hud.decir("tuHuele"))

## Los otros: pastan. Si uno pasa corriendo cerca, corren con él un rato.
func _la_tropilla(dt: float) -> void:
	var yo := _x if _monta else j.josefa.centro()
	for i in _tropilla.size():
		var q := _tropilla[i]
		var g: Gente = q.dib
		if absf(g.x - j.cam_x - j.ancho / 2.0) > 900.0:
			q.v = 0.0
			continue
		var hacia := _cara if _monta else 1 if g.x > yo else -1
		var asusta: bool = _v > 120.0 if _monta else j.josefa.estado == "corre"
		if asusta and absf(g.x - yo) < 210.0 and q.corre <= 0.0:
			q.corre = 4.5 + i * 0.8
			j.sonido.toca_en("relincho" if i == 0 else "bufido", g.x, 0.5, 0.92)
		q.corre = maxf(0.0, q.corre - dt)
		if (g.x < TROPILLA.x and hacia < 0) or (g.x > TROPILLA.y and hacia > 0):
			q.corre = 0.0
		if g.haciendo == "gira":
			continue
		if q.corre > 0.0 and g.cara != hacia and q.v < 40.0:
			var sigue := func() -> void:
				g.cara = -g.cara
				g.hace("quieto")
			g.hace("gira", true, sigue)
			continue
		var meta: float = 0.0 if q.corre <= 0.0 or g.cara != hacia else (maxf(_v, 120.0) if _monta else 150.0) + [-14.0, 9.0, 2.0][i]
		q.v = move_toward(q.v, meta, dt * 170.0)
		if q.v < 6.0 and meta <= 0.0:
			q.v = 0.0
			if g.haciendo not in ["come", "quieto"]:
				g.hace("quieto")
			elif g.haciendo == "quieto" and g._t > 1.6 + i and absf(g.x - yo) > 60.0:
				g.hace("come")
			continue
		var m := "trota" if q.v < 138.0 else "galopa"
		q.f += q.v * dt / float(TRANCO[m])
		if q.f >= 1.0:
			q.f = fposmod(q.f, 1.0)
			_se_oye_lejos("casco-" + m, g.x)
		g.x += g.cara * q.v * dt
		g.hace(m)
		g._cuadro = minf(q.f, 0.999)

## A pie, el botón del perro es para él: viene al galope de donde esté.
func llamado() -> String:
	return "SILBAR" if not _monta and va_por in [1, 2] and not caballo.yendo() and absf(caballo.x - j.josefa.centro()) > 90.0 and not j.josefa.quieta else ""

func llama() -> void:
	j.sonido.toca("silbido", 0.7)
	var yo := j.josefa.centro()
	var lado := 1.0 if caballo.x > yo else -1.0
	if absf(caballo.x - yo) > 700.0: # de muy lejos: aparece por el borde
		caballo.x = yo + lado * 700.0
	j.despues(0.5, func() -> void:
		if _monta or not visible:
			return
		j.sonido.toca_en("relincho", caballo.x, 0.6)
		var ya := func() -> void:
			caballo.va(yo + lado * 34.0, true, func() -> void: j.sonido.toca_en("bufido", caballo.x, 0.6), 18.0)
			caballo._vel = 190.0
			caballo.hace("galopa")
		if caballo.cara == lado:
			caballo.hace("gira", true, func() -> void:
				caballo.cara = -caballo.cara
				ya.call())
		else:
			ya.call())

# ---------- lo que pasa ----------

func _historia(dt: float) -> void:
	avioneta.paso(dt)
	_sombra.position = Datos.p3(caballo.x, 0, caballo.hondo)
	_sombra.scale.x = maxf(0.42, absf(cos(_gira * PI))) if _gira >= 0.0 else 1.0 # de frente es más angosto
	_sombra.visible = caballo.visible
	if va_por == 20:
		_se_va(dt)
		return
	_dice_t = maxf(0.0, _dice_t - dt)
	_la_tropilla(dt)
	_el_puestero()
	if _monta:
		_descubre()
		if j.hud.capitulo_t < 0.0 and j._negro < 0.9:
			_cabalga(dt)
			_muerden(dt)
		else:
			_dibuja_caballo(dt)
		return
	_dibuja_los_del_camino()
	if caballo.yendo(): # viene o se aparta: se lo oye
		var cada := 0.25 if caballo.haciendo == "trota" else 0.5
		if fmod(caballo._t, cada) < dt:
			_se_oye_lejos("casco-" + ("trota" if caballo.haciendo == "trota" else "galopa"), caballo.x)
	if va_por in [1, 2] and not caballo.yendo() and caballo.haciendo != "gira":
		_se_entretiene(caballo, dt)
	if j.josefa.quieta:
		return
	if va_por == 0:
		_suelto_espera(dt)
	else:
		_oye_la_manada(dt, 0.4 if j.josefa.estado == "corre" else 0.0)
		if j.fogonazo > 0.8:
			ruido(j.josefa.centro())
	_descubre()

func _golpea_la_puerta() -> void:
	_sigue(2)
	j.josefa.mirando = 1
	j.sonido.toca_en("portazo", PUERTA, 0.5)
	j.despues(0.9, func() -> void:
		vecino.visible = true
		vecino.planta_en(PUERTA, -1)
		j.sonido.toca_en("puerta-abre", PUERTA)
		j.hud.decir("tuPuerta", func() -> void: j.va_a_cap5(CASA, 10)))

## Al alba, con la nafta del fumigador: carretea, levanta y sigue el Cap. 3.
func _se_va(dt: float) -> void:
	if j._negro > 0.9 and _despega < 1.0:
		return
	var antes_ := _despega
	_v = minf(_v + 46.0 * dt, 210.0)
	_despega += _v * dt
	var alto := maxf(0.0, _despega - 330.0)
	avioneta.vueltas = 62.0
	avioneta.cabeceo = lerpf(Avioneta.PARADA, 0.0, smoothstep(60.0, 220.0, _despega)) + 0.2 * smoothstep(300.0, 460.0, _despega)
	avioneta.poner(AVIONETA.x + _despega, Datos.PISO - alto * alto * 0.00052, AVIONETA.y)
	j.sonido.sigue("avioneta-vuela", AVIONETA.x + _despega, 0.7, 0.8 + _v / 900.0)
	if antes_ < 700.0 and _despega >= 700.0:
		j.fin_del_capitulo(CAPITULO)

func lugares() -> Array:
	if _monta or va_por == 20:
		return []
	var l := [[AVIONETA.x + 40.0, "AVIONETA", _di("tuAvioneta")], [330.0, "MIRAR", _mira_la_vaca], [486.0, "MIRAR", _di("tuOveja")],
		[ERMITA, "MIRAR", _mira_la_ermita], [BEBEDERO, "MIRAR", _di("tuBebedero")], [ALMACEN, "GOLPEAR", _golpea_el_almacen], [CAJONES, "REVISAR", _una_vez.bind("tuCajones", "tuCajones", "c5Vacio", _come)],
		[CARRO, "REVISAR", _una_vez.bind("tuCarro", "tuCajones", "c5Vacio", _del_carro)]]
	if va_por > 0 and not _vienen:
		l.append([PUERTA, "GOLPEAR", _golpea_la_puerta])
	if not _hay_en_el_puesto():
		l.append([puestero.x, "HABLAR", _habla_el_puestero])
	if (va_por > 0 or j.partida.hecho.get("tuCaballo", false)) and not caballo.yendo():
		l.append([caballo.x, "MONTAR", _montar])
	return l

func _mira_la_ermita() -> void:
	_una_vez("tuErmita", "tuErmita", "tuErmitaOtra", func() -> void: j.partida.vida = minf(j.ajustes.vida, j.partida.vida + 2.0))

func _golpea_el_almacen() -> void:
	j.sonido.toca_en("portazo", ALMACEN, 0.4)
	var otra: bool = j.partida.hecho.get("tuAlmacen", false)
	j.partida.hecho.tuAlmacen = true
	j.despues(0.8, _di("tuAlmacenOtra" if otra else "tuAlmacen"))

func _del_carro() -> void:
	j.partida.cartuchos += j.ajustes.tunuyan_carro
	j.partida.botiquines += 1
	j.hud.avisar("+%d CARTUCHOS Y UN BOTIQUÍN" % j.ajustes.tunuyan_carro)

func _mira_la_vaca() -> void:
	j.hud.decir("tuVacaOtra" if j.partida.hecho.get("tuVaca", false) else "tuVaca")
	j.partida.hecho.tuVaca = true

# ---------- la luz ----------

func luces(pone: Callable) -> void:
	if _destello > 0.0:
		pone.call(Vector3(_x + _cara * 62.0, Datos.PISO - 66.0 - _y, -14.0), 230.0, Vector3(5, 3.6, 2) * _destello, 1.0)

func luz() -> Dictionary:
	return _luz_del_campo(_alba, 112.0)
