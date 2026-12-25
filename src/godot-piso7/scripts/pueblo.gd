class_name Pueblo
extends Tunuyan
## Tunuyán, afuera: la avioneta sin nafta en un camino de tierra, los animales secos, un caballo suelto y ensillado, y la cabalgata hasta la casa de los
## vecinos. El caballo se maneja de costado y para los dos lados: según cuánto se corre la palanca va al paso, al trote o al galope; al soltarla se
## para; para el otro lado frena y pega la media vuelta. Arriba salta (parado, se levanta de manos) y ACCIÓN es el Tomero que tira con la escopeta.
## Al galope se lleva puesto a cualquiera; si va despacio, lo agarran. Atrás viene una manada: parar es que lo alcancen. herramientas/modelar_tunuyan.py.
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
const MITAD := 3600.0 ## si lo alcanzan de acá en más, sigue desde acá
const MANADA := [4420.0, 7000.0] ## dónde se le viene atrás y dónde la pierde
const ESTORBO := {"tronco": [18.0, 11.0], "fardos": [25.0, 21.0], "cerco": [33.0, 6.0], "carro": [28.0, 24.0]} ## cuánto mide de alto y de medio largo
const HAY := [[1290, "tronco"], [1700, "mujer"], [1980, "cerco"], [2330, "fardos"], [2620, "poseido"], [2680, "mujer"], [2960, "carro"], [3330, "gordo"], [3560, "comida"], [3820, "tronco"], [3980, "poseido"], [4040, "marido"], [4270, "fardos"],
	[4560, "carro"], [4800, "poseido"], [4850, "mujer"], [4905, "poseido"], [5160, "cerco"], [5480, "gordo"], [5540, "mujer"], [5790, "tronco"], [6060, "comida"], [6180, "fardos"], [6440, "poseido"], [6500, "esposa"], [6560, "poseido"], [6800, "cerco"], [7080, "tronco"], [7330, "mujer"]]
const SECOS := [["seco_vaca", 330.0, 20.0], ["seco_oveja", 486.0, 36.0], ["seco_vaca2", 1080.0, 44.0], ["seco_oveja", 1490.0, 30.0], ["seco_vaca", 2150.0, 46.0], ["seco_gallina", 3390.0, 34.0], ["seco_vaca2", 3700.0, 48.0], ["seco_gallina", 4660.0, 28.0], ["seco_vaca", 5960.0, 46.0], ["seco_oveja", 6660.0, 40.0], ["seco_gallina", 7660.0, 40.0]]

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
var _paso_t := 0.0
var _polvo := 0.0
var _manada := 0.0 ## dónde viene la manada; 0: todavía no
var _alba := 1.0
var _despega := 0.0
var _suelta_palanca := true
var _cara := 1 ## para dónde va
var _gira := -1.0 ## por dónde va la media vuelta, de 0 a 1; -1: no está girando
var _gira_v := 0.0 ## a cuánto venía
var _frena := false ## viene clavando las patas
var _alza := -1.0 ## se levanta de manos: por dónde va
var _paso_f := 0.0 ## por dónde va el tranco, de 0 a 1: sale de lo que avanza
var _mira_x := 1.0 ## hacia dónde se adelanta la cámara
var _estorbos: Array[Dictionary] = []
var _van: Array[Dictionary] = [] ## los poseídos del camino: son dibujos, no pelean
var _atras: Array[Dictionary] = [] ## y los de la manada
var _cajas: Array[Dictionary] = []
var _sombra: Node3D

func _init() -> void:
	super()
	numero = PUEBLO

func exterior() -> bool:
	return true

func camara() -> Vector2:
	return Vector2(20, LLEGA + 420.0)

func paredes() -> Vector2:
	return Vector2(-900, LLEGA + 900.0)

func limites() -> Vector2:
	return Vector2(40, 1010) if va_por < 2 else Vector2(LLEGA - 60.0, PUERTA + 40.0)

func topes() -> Array:
	return [-900, LLEGA + 900.0]

func foco() -> float:
	if va_por == 20:
		return 330.0 + _despega * 0.9
	return _x + _mira_x * (78.0 + _v * 0.42) if _monta else INF

func baja_ojo() -> float:
	return -10.0 if _monta else 0.0

func musica() -> String:
	return "vuelo" if va_por == 20 else "ente" if _manada > 0.0 else ""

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
	_pone_cielo() # el camino va para el norte: de frente se mira al oeste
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
	for q: Array in HAY:
		if ESTORBO.has(q[1]):
			var n := _copia(q[1])
			n.position = Datos.p3(q[0], 0, 0)
			_estorbos.append({"x": float(q[0]), "que": q[1]})
		elif q[1] == "comida":
			_cajas.append({"x": float(q[0]), "dib": _de_la_hoja_del_caballo("cosa", "comida", q[0], 2.0), "ya": false})
		else:
			_van.append({"casa": float(q[0]), "tipo": q[1], "dib": _dibujo_suelto()})
	for i in 9:
		_atras.append({"tipo": ["poseido", "mujer", "marido", "poseido", "esposa", "gordo", "mujer", "poseido", "marido"][i], "atras": i * 23.0 + (i % 3) * 11.0, "z": [-6.0, 14.0, 30.0, 4.0, 22.0, 38.0, -2.0, 26.0, 10.0][i], "t": i * 0.31, "dib": _dibujo_suelto()})
	for g in _grupos:
		(g.nodo as Node3D).visible = false

func _dibujo_suelto() -> SpriteMundo:
	var z := SpriteMundo.new()
	z.preparar("poseidos", load("res://arte/poseidos.png"), load("res://arte/poseidos-n.png"), Color(1, 1, 0), j.vp_sil)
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
	_manada = 0.0
	_despega = 0.0
	j.hud.limpio = va_por == 20
	_alba = 0.5 if va_por == 20 else 1.0
	for q in _cajas:
		q.ya = false
		(q.dib as Gente).visible = true
	for i in _van.size():
		_van[i].merge({"x": _van[i].casa, "modo": "camina", "vida": 2 if _van[i].tipo == "gordo" else 1, "t": i * 0.37, "vx": 0.0, "vy": 0.0, "y": 0.0, "z": [2.0, -7.0, 9.0][i % 3]}, true)
	for q in _atras:
		(q.dib as SpriteMundo).visible = false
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
	if va_por == 1: # lo alcanzaron en el camino
		caballo.cara = 1
		_sube(MITAD if j.partida.visto.get("tuMitad", false) else 860.0)
	elif va_por == 2:
		caballo.planta_en(LLEGA, 1)
	_dibuja_los_del_camino()

func _de_cero() -> void:
	_cara = 1
	_mira_x = 1.0
	_gira = -1.0
	_alza = -1.0
	_frena = false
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
	_sigue(1)
	_sube(caballo.x)
	j.sonido.toca("bufido", 0.6)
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
	caballo.quien = "caballo"
	caballo.alto = 0.0
	caballo.planta_en(_x, 1)
	caballo.hondo = 0.0
	caballo._hondo = 0.0
	j.josefa.reiniciar(_x + 26.0 - 22.0)
	j.josefa.visible = true
	j.sonido.toca_en("pisa", _x)
	j.sonido.musica("")

# ---------- a caballo ----------

func antes(e: Dictionary) -> void:
	if not _monta:
		return
	var llega := _x > LLEGA - 260.0 and _cara > 0 and _gira < 0.0
	var manda := va_por == 1 and not llega and j._cayo_t < 0.0
	if manda:
		_maneja(e, get_process_delta_time())
	else:
		_frena = false
		_v = move_toward(_v, 0.0 if _x > LLEGA - 38.0 or j._cayo_t >= 0.0 else 70.0, get_process_delta_time() * 110.0)
	j.hud.vuelo = {"ruta": true, "vidas": true, "titulo": "×%d" % j.partida.cartuchos, "meta": "LA CASA", "va": clampf((_x - 860.0) / (LLEGA - 860.0), 0.0, 1.0), "aguante": 0.0, "de": 0, "manda": manda, "boton": "TIRAR", "salta": true, "dice": "", "seve": 0.0}

## La palanca, medida hacia donde mira: adelante lo apura según cuánto se corre, en el medio se va parando y para atrás frena y gira.
func _maneja(e: Dictionary, dt: float) -> void:
	var c := j.ajustes
	var p: Vector2 = e.palanca
	var quiere := p.x * _cara
	var arriba := p.y < -0.55
	var salta: bool = e.salto or arriba and _suelta_palanca
	_suelta_palanca = p.y > -0.35
	if _para > 0.0 or _gira >= 0.0 or _alza >= 0.0:
		return
	if _y <= 0.0:
		if quiere < -0.2:
			if _v > 62.0:
				if not _frena and _v > 120.0:
					j.sonido.toca_en("bufido", _x, 0.5, 1.1)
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
			if _agarrado:
				meta = minf(meta, 40.0)
			_v = move_toward(_v, meta, dt * (c.caballo_afloja if meta < _v else c.caballo_acelera))
		if salta:
			if _v > 60.0 or _tiene_adelante():
				_salta()
			else:
				_alza = 0.0
				j.sonido.toca_en("relincho", _x, 0.7, 1.1)
				return
	if (e.accion_toco or e.accion) and _tiro <= 0.0:
		_tira()

func _salta() -> void:
	_frena = false
	_v = maxf(_v, 125.0)
	_vy = j.ajustes.caballo_salta
	_y = 0.1
	j.sonido.toca_en("bufido", _x, 0.35, 1.2)

## Si tiene algo para saltar justo adelante: también salta parado.
func _tiene_adelante() -> bool:
	return _estorbos.any(func(o: Dictionary) -> bool:
		var d: float = (o.x - _x) * _cara
		return d > 0.0 and d < 78.0)

## La media vuelta: sigue caminando mientras gira, como en un círculo. Yendo hacia la casa se abre hacia la cámara, y volviendo hacia el fondo:
## con dos seguidas queda donde estaba.
func _pega_la_vuelta() -> void:
	_frena = false
	_gira = 0.0
	_gira_v = maxf(_v, 34.0)
	j.sonido.toca_en("bufido", _x, 0.3, 1.15)

func _da_la_vuelta(dt: float) -> void:
	var antes_ := _gira
	_gira = minf(1.0, _gira + dt / j.ajustes.caballo_vuelta)
	_x += _cara * cos(_gira * PI) * _gira_v * dt
	caballo.hondo = (1.0 - cos(_gira * PI)) * 0.5 * j.ajustes.caballo_vuelta_ancho * -1.0 if _cara > 0 else -(1.0 + cos(_gira * PI)) * 0.5 * j.ajustes.caballo_vuelta_ancho
	caballo._hondo = caballo.hondo
	for k: float in [0.1, 0.35, 0.6, 0.85]:
		if antes_ < k and _gira >= k:
			j.sonido.toca_en("casco", _x, 0.42, randf_range(0.92, 1.08))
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
			if q.modo == "camina" and d > -4.0 and d < j.ajustes.caballo_manos + 14.0:
				_lo_baja(q, "vuela", _cara * 110.0, 95.0)
				manchas.salpica(q.x, Datos.PISO - 44.0, 14, 1.0, "poseido")
				j.sonido.toca_en("golpe", q.x)
		j.sacudir(0.14)
	if _alza >= 1.0:
		_alza = -1.0
		_levanta_polvo(6)
		j.sonido.toca_en("casco", _x, 0.8)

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
				j.sonido.toca_en("casco", _x, 0.8)
			_levanta_polvo(10)
	if _gira >= 0.0:
		_da_la_vuelta(dt)
	elif _alza >= 0.0:
		_de_manos(dt)
	else:
		_x += _cara * _v * dt
		if _v > 20.0: # después de la vuelta, vuelve de a poco al medio del camino
			caballo.hondo = move_toward(caballo.hondo, 0.0, dt * 5.0)
			caballo._hondo = caballo.hondo
	if _x < DESDE:
		_x = DESDE
		_v = 0.0
	_mira_x = move_toward(_mira_x, float(_cara), dt * 1.9)
	j.josefa.px = _x - 22.0
	_contra_que(dt)
	_los_del_camino(dt)
	_la_manada(dt)
	for q in _cajas:
		if not q.ya and absf(q.x - _x) < 34.0:
			q.ya = true
			(q.dib as Gente).visible = false
			j.partida.vida = minf(j.ajustes.vida, j.partida.vida + 1.0)
			j.sonido.toca("agarra")
			j.hud.avisar("ALGO PARA COMER")
	if _x >= MITAD:
		j.partida.visto.tuMitad = true
	_pasos(dt)
	_dibuja_caballo(dt)
	if _x > LLEGA - 34.0 and _v < 12.0 and va_por == 1:
		_sigue(2)
		_baja()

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
			j.sonido.toca_en("casco", _x, 0.5, randf_range(0.7, 0.85))
	if _y > 0.0 or _frena or _v < 5.0 or _gira >= 0.0:
		return
	var m := _marcha()
	var antes_ := _paso_f
	_paso_f += _v * dt / float(TRANCO[m])
	for k: float in PISADAS[m]:
		if antes_ < k and _paso_f >= k or _paso_f >= 1.0 + k:
			j.sonido.toca_en("casco", _x, {"camina": 0.34, "trota": 0.46, "galopa": 0.6}[m], randf_range(0.92, 1.08))
			if m != "camina":
				_levanta_polvo(2 if m == "galopa" else 1)
	_paso_f = fposmod(_paso_f, 1.0)

func _levanta_polvo(n: int, adelante := 0.0) -> void:
	for i in n:
		var g := randf_range(0.42, 0.55)
		manchas.suelta(Vector3(_x + _cara * (adelante + randf_range(-30, 26)), Datos.PISO - 2.0, caballo.hondo + randf_range(-8, 10)), Vector3(_cara * _v * 0.3, randf_range(-34, -8), 0), randf_range(1.4, 3.4), Color(g, g * 0.84, g * 0.64), 0.8, 0.02)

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

func _contra_que(dt: float) -> void:
	if _y > 0.0 and _vy > 0.0 or _gira >= 0.0:
		return
	for o in _estorbos:
		var f: Array = ESTORBO[o.que]
		var d: float = (o.x - _x) * _cara
		if d < 0.0 or d > 28.0 + float(f[1]) + _v * 0.02 or _y > float(f[0]) * 0.55:
			continue
		if _y > 0.0 and d < 26.0: # ya lo está pasando
			continue
		# no lo saltó: si venía rápido se planta y se levanta de manos; al paso, se para delante
		var venia := _v
		_x = move_toward(_x, o.x - _cara * (28.0 + float(f[1])), venia * dt + 70.0 * dt)
		_v = 0.0
		_y = 0.0
		_frena = false
		if venia > 70.0:
			_para = 0.7
			j.sonido.toca_en("relincho", _x, 0.8)
			j.sacudir(0.35)
			j.hud.avisar("SALTALO")
			if venia > 150.0:
				_lastima(1.0)
		return

func _lastima(cuanto: float) -> void:
	j.partida.vida -= cuanto
	j.sonido.toca("herida")
	manchas.salpica(_x, Datos.PISO - 62.0, 6, 0.6, "josefa")
	if j.partida.vida <= 0.0 and j._cayo_t < 0.0:
		j._cayo()

func _los_del_camino(dt: float) -> void:
	_agarrado = false
	for q in _van:
		if absf(q.x - _x) > 800.0:
			continue
		q.t += dt
		if q.modo == "camina":
			if absf(q.x - _x) > 24.0:
				q.x += signf(_x - q.x) * (17.0 if q.x > _x else 30.0) * dt
			if absf(q.x - _x) > 34.0 or _y > 26.0:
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
				_agarrado = true
		elif q.modo == "vuela":
			q.x += q.vx * dt
			q.vy -= 420.0 * dt
			q.y = maxf(0.0, q.y + q.vy * dt)
			if q.y <= 0.0:
				q.vx = move_toward(q.vx, 0.0, 300.0 * dt)
	_dibuja_los_del_camino()

func _la_manada(dt: float) -> void:
	if va_por != 1:
		return
	if _manada <= 0.0 and _x > MANADA[0] and _x < MANADA[1]:
		_manada = _x - j.ancho * 0.75
		j.sonido.toca("grito-lejos")
		j.sonido.musica("ente")
		j.hud.avisar("ATRÁS")
	if _manada <= 0.0:
		return
	if _x > MANADA[1]: # se cansan antes que el caballo
		_manada += 40.0 * dt
	else:
		_manada = maxf(_manada + j.ajustes.manada_vel * dt, _x - j.ancho * 0.95)
	if _cara < 0 and _v > 0.0 and _manada > _x - 64.0 and _gira < 0.0: # volvió y se los encontró de frente: contra tantos no puede
		if _v > 70.0:
			_para = 0.7
			j.sonido.toca_en("relincho", _x, 0.8)
		_v = 0.0
	if _manada > _x - 26.0:
		_manada = _x - 26.0
		_agarrado = true
	for q in _atras:
		q.t += dt
		var x: float = _manada - q.atras + sin(j.tiempo * 1.7 + q.z) * 9.0
		_dibuja_uno(q.dib, q.tipo, "camina", q.t, 14.0, x, q.z, 0.0, false)

func _muerden(dt: float) -> void:
	_muerde = maxf(0.0, _muerde - dt)
	if _agarrado and _muerde <= 0.0 and j._cayo_t < 0.0:
		_muerde = j.ajustes.caballo_muerden
		_lastima(1.0)
		j.sonido.toca_en("muerde", _x)
		j.hud.avisar("¡AL GALOPE!")

func _dibuja_los_del_camino() -> void:
	for q in _van:
		(q.dib as SpriteMundo).visible = absf(q.x - j.cam_x - j.ancho / 2.0) < 420.0
		if (q.dib as SpriteMundo).visible:
			_dibuja_uno(q.dib, q.tipo, q.modo, q.t, {"camina": 7.0, "vuela": 11.0, "sincabeza": 10.0}[q.modo], q.x, q.z, q.y, q.x > _x)

func _dibuja_uno(s: SpriteMundo, tipo: String, modo: String, t: float, fps: float, x: float, z: float, y: float, espejo: bool) -> void:
	var cuantos: int = {"camina": 8, "vuela": 6, "sincabeza": 7}[modo]
	var i := int(t * fps)
	var k := "%s_%s_%d" % [tipo, modo, i % cuantos if modo == "camina" else mini(i, cuantos - 1)]
	s.visible = true
	s.hondo = z
	s.poner(k, x - s.medida(k)[2] / 2.0, Datos.PISO + 3.0 - s.medida(k)[3] - y, espejo)

# ---------- lo que pasa ----------

func _historia(dt: float) -> void:
	avioneta.paso(dt)
	_sombra.position = Datos.p3(caballo.x, 0, caballo.hondo)
	_sombra.scale.x = maxf(0.42, absf(cos(_gira * PI))) if _gira >= 0.0 else 1.0 # de frente es más angosto
	_sombra.visible = caballo.visible
	if va_por == 20:
		_se_va(dt)
		return
	if _monta:
		if j.hud.capitulo_t < 0.0 and j._negro < 0.9:
			_cabalga(dt)
			_muerden(dt)
		else:
			_dibuja_caballo(dt)
		return
	_dibuja_los_del_camino()
	if j.josefa.quieta:
		return
	if va_por == 0:
		_suelto_espera(dt)

func _golpea_la_puerta() -> void:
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
	if va_por == 2:
		return [[PUERTA, "GOLPEAR", _golpea_la_puerta], [LLEGA, "CABALLO", func() -> void: j.sonido.toca_en("bufido", caballo.x, 0.7)]]
	var l := [[AVIONETA.x + 40.0, "AVIONETA", _di("tuAvioneta")], [330.0, "MIRAR", _mira_la_vaca], [486.0, "MIRAR", _di("tuOveja")]]
	if j.partida.hecho.get("tuCaballo", false) and not caballo.yendo():
		l.append([caballo.x, "MONTAR", _montar])
	return l

func _mira_la_vaca() -> void:
	j.hud.decir("tuVacaOtra" if j.partida.hecho.get("tuVaca", false) else "tuVaca")
	j.partida.hecho.tuVaca = true

# ---------- la luz ----------

func luces(pone: Callable) -> void:
	if _destello > 0.0:
		pone.call(Vector3(_x + _cara * 62.0, Datos.PISO - 66.0 - _y, -14.0), 230.0, Vector3(5, 3.6, 2) * _destello, 1.0)

func luz() -> Dictionary:
	return _luz_del_campo(_alba, 112.0)
