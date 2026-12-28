class_name Companero
extends RefCounted
## El que acompaña en el Cap. 7: es el mismo Tomero o la misma Josefa de siempre (tomero.gd, josefa.gd), con sus cosas aparte, manejado desde acá
## con la palanca y los botones que apretaría alguien. Sigue de cerca, tira a lo que vuela, le abre la coraza al mecatrónico o le apunta adentro,
## y si un dron se le prende de la muñeca hay que ayudarlo.

var j: Juego
var q: Josefa
var destello := 0.0 ## la luz de su tiro
var lo_tiene: Dron
var quieto := false ## en las escenas
var va := INF ## a dónde camina, en las escenas
var _espera := 1.5
var _apunta := 0.0
var _angulo := 0.0
var _lado := 1
var _anda := false
var _empujo := 0.0

func _init(juego: Juego, quien: Josefa) -> void:
	j = juego
	q = quien
	var p := Partida.new()
	p.de_dic({"vida": 6, "vidas": 3, "fal": true, "con_fal": true, "escopeta": true, "mochila": true, "campera": j.partida.campera, "revolver": true, "armada": true, "barreta": true, "linterna": true, "bateria": 300.0})
	q.partida = p
	if q is Tomero:
		(q as Tomero).de_a_uno = true

## Lo pone en x.
func en(x: float, mira: int) -> void:
	q.reiniciar(x - 22.0)
	q.mirando = mira
	lo_tiene = null
	destello = 0.0
	va = INF
	quieto = false

func agarrado(d: Dron) -> void:
	lo_tiene = d
	d.tiene(q.agarrar(j.ajustes.agarres.muneca, d.x), 1 if q.centro() > d.x else -1)
	j.hud.avisar("¡AGARRARON A %s!" % q.quien())

## Le sacaron de encima al que lo tenía.
func libre() -> void:
	if lo_tiene and q.agarre and q.estado == "agarrada":
		q.agarre.lleva = 999.0

func paso(dt: float, parado: bool) -> void:
	destello = maxf(0.0, destello - dt * 8.0)
	_empujo -= dt
	q.partida.vida = 6.0
	q.partida.balas38 = 99
	q.partida.balas_fal = 99
	var e := {"palanca": Vector2.ZERO, "accion": false, "accion_toco": false, "salto": false, "corre": false, "empuja": false, "toque": Vector2(-1, -1)}
	if va != INF:
		var d := va - q.centro()
		if absf(d) > 3.0:
			e.palanca = Vector2(signf(d) * 0.6, 0)
	elif not parado and not quieto:
		_piensa(dt, e)
	# lo que hace pasa por el juego como si fuera el que se maneja, pero sin tocarle nada a ese
	var antes := j.josefa
	var guarda := [j.fogonazo, j._sacudon, j._tiene, j._cerca_meta, j._clavado_t]
	j.josefa = q
	j._tiene = lo_tiene
	j.fogonazo = 0.0
	q.quieta = false
	q.limites = j.planta.limites() + Vector2(-60, 60)
	var hondo := q.hondo
	q.rival = INF
	q.paso(dt, e)
	if j.fogonazo > 0.0:
		destello = j.fogonazo
	j.josefa = antes
	j.fogonazo = guarda[0]
	j._sacudon = maxf(guarda[1], j._sacudon * 0.4)
	j._tiene = guarda[2]
	j._cerca_meta = guarda[3]
	j._clavado_t = guarda[4]
	q.hondo = hondo
	if q.estado not in ["agarrada", "zafa"]:
		lo_tiene = null
	q.acomodar_silueta(j.cam_x)

func _piensa(dt: float, e: Dictionary) -> void:
	if q.estado in ["agarrada", "zafa", "selevanta", "golpeado", "cae"]:
		_apunta = 0.0
		return
	if _apunta > 0.0: # apunta un momento y suelta
		_apunta -= dt
		e.accion = _apunta > 0.0
		e.palanca = Vector2(maxf(0.21, cos(_angulo)) * _lado, -sin(_angulo)) * 0.95
		return
	_espera -= dt
	var m := _a_quien()
	if m and _espera <= 0.0 and q.espera <= 0.0:
		var p := _adonde(m)
		var d := p - Vector2(q.centro(), Datos.PISO - 36.0)
		_lado = 1 if d.x > 0.0 else -1
		_angulo = clampf(atan2(-d.y, maxf(8.0, absf(d.x) - 10.0)), -0.4, 1.5)
		_apunta = 0.6
		_espera = randf_range(j.ajustes.companero_cada.x, j.ajustes.companero_cada.y)
		e.accion = true
		e.palanca = Vector2(_lado * 0.3, 0)
		return
	for r in j.rivales(): # el que se le viene encima, afuera
		if r is Poseido and r.vivo() and absf(r.x - q.centro()) < 26.0 and _empujo <= 0.0:
			_empujo = 1.6
			q.rival = r.x
			e.empuja = true
			return
	_sigue(e)

## A quién le tira: primero al que tiene agarrado al otro, y después al que tenga más cerca.
func _a_quien() -> Enemigo:
	var mejor: Enemigo = null
	var cerca := 230.0
	for r in j.rivales():
		if not r.vivo() or r is Dron and (r as Dron).guion or r is Poseido and (not (r as Poseido).vio or r.modo == "mordido"):
			continue
		if r is Mecatronico and (r.modo in ["cae", "planta", "abre"] or (q != j.tomero) and not (r as Mecatronico).abierto()):
			continue
		var d := absf(r.x - q.centro()) - (400.0 if r == j._tiene or r.modo == "tieneE" else 0.0)
		if d < cerca:
			cerca = d
			mejor = r
	return mejor

func _adonde(m: Enemigo) -> Vector2:
	if m is Mecatronico:
		return Vector2(m.x - signf(m.x - q.centro()) * 20.0, Datos.PISO - 77.0)
	return m.caja().get_center()

## Va cerca, sin pisarle los talones; al mecatrónico no se le arrima.
func _sigue(e: Dictionary) -> void:
	var el := j.josefa
	var meta := el.centro() - el.mirando * 64.0
	for r in j.rivales():
		if r is Mecatronico and r.vivo():
			var lado := 1.0 if q.centro() > r.x else -1.0
			meta = r.x + lado * maxf(122.0, minf(170.0, absf(el.centro() - r.x) + 30.0))
	var lim := j.planta.limites()
	meta = clampf(meta, lim.x + 10.0, lim.y + 30.0)
	var d := meta - q.centro()
	if absf(d) > 18.0:
		_anda = true
	elif absf(d) < 7.0:
		_anda = false
	if _anda:
		e.palanca = Vector2(signf(d) * (0.95 if absf(d) > 80.0 or el.estado == "corre" else 0.62), 0)
