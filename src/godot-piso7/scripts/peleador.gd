class_name Peleador
extends Gente
## Alguien del Cap. 5 que se defiende: los militares tiran con el fusil y los demás pegan con lo que encontraron. Busca al poseído que tenga
## cerca, le entra, y si lo agarran forcejea hasta sacárselo de encima. No se muere: cuando no da más, se va corriendo.

const VIDA := 5
const VE_TIRA := 250.0 ## desde qué distancia encara
const VE_PEGA := 210.0
const LLEGA := 32.0 ## hasta dónde alcanza el golpe
const MOMENTO := 0.27 ## en qué momento del golpe pega
const FORCEJEA := 1.25
const CANIO := Vector2(29, 33) ## dónde queda la punta del fusil, desde los pies
const ENTRE_TIROS := Vector2(1.9, 2.9)

var tira := false ## tiene fusil
var a_pedido := false ## tira solo cuando se lo dicen: le quedan pocas
var suena := "fal"
var canio := CANIO
var entre := Vector2(-INF, INF) ## hasta dónde va
var en_guardia := true
var firme := false ## se queda pase lo que pase
var aguanta := VIDA
var agarrado: Poseido
var blanco: Poseido
var destello := 0.0 ## el fogonazo
var _espera := 0.4
var _golpe_t := -1.0
var _forcejeo := 0.0

## Se le pueden venir encima.
func en_pie() -> bool:
	return visible and en_guardia and aguanta > 0 and zona == j.zona and hondo < 20.0

func ocupado() -> bool:
	return agarrado != null or blanco != null

func planta_en(donde: float, mira: int) -> void:
	super(donde, mira)
	aguanta = VIDA
	agarrado = null
	blanco = null
	destello = 0.0
	_golpe_t = -1.0

func paso(dt: float) -> void:
	destello = maxf(0.0, destello - dt * 9.0)
	if not visible:
		return
	if j.josefa.quieta: # mientras se habla, nadie pelea
		if ocupado(): # se queda en guardia, no a mitad de un tiro
			if tira and agarrado == null:
				hace("apunta")
			_t += dt
			dibuja()
		else:
			super(dt)
		return
	_espera -= dt
	if agarrado:
		_se_lo_saca(dt)
	elif en_pie():
		_encara(dt)
	if ocupado() or _golpe_t >= 0.0:
		_t += dt
		dibuja()
	else:
		super(dt)

## Lo alcanzó con las manos: lo tiene.
func lo_agarra(z: Poseido) -> void:
	if agarrado or not en_pie():
		return
	agarrado = z
	z.modo = "tieneE"
	z.t = 0.0
	cara = 1 if z.x > x else -1
	_golpe_t = -1.0
	_forcejeo = FORCEJEA
	hace("forcejea")

func le_pega(danio: int) -> void:
	aguanta -= danio
	j.manchas.salpica(x, Datos.PISO - 34.0, 5, 0.5, "josefa")
	if aguanta <= 0 and firme:
		aguanta = 1
	elif aguanta <= 0:
		_se_va()

func _se_va() -> void:
	en_guardia = false
	blanco = null
	va(x - (1 if j.josefa.centro() > x else -1) * 600.0, true, func() -> void: visible = false)

func _se_lo_saca(dt: float) -> void:
	if not agarrado.vivo() or agarrado.modo != "tieneE":
		agarrado = null
		hace("quieto")
		return
	_forcejeo -= dt
	agarrado.x = move_toward(agarrado.x, x + cara * 15.0, dt * 60.0)
	if _forcejeo <= 0.0:
		var z := agarrado
		agarrado = null
		z.empujar(cara, 95.0)
		j.sonido.toca_en("golpe", x, 0.8)
		_espera = 0.35
		hace("quieto")
		le_pega(1)

func _elige() -> Poseido:
	var mejor: Poseido = null
	for q in j.rivales():
		var z := q as Poseido
		if z == null or not z.vivo() or not z.vio or z.en_el_suelo() or z.x < entre.x - 60.0 or z.x > entre.y + 60.0:
			continue
		var d := absf(z.x - x)
		if d < (VE_TIRA if tira else VE_PEGA) and (mejor == null or d < absf(mejor.x - x)):
			mejor = z
	return mejor

func _encara(dt: float) -> void:
	if _golpe_t < 0.0:
		blanco = _elige()
	if blanco == null and _golpe_t < 0.0:
		if haciendo in ["apunta", "alerta", "avanza"]:
			hace("quieto")
		return
	_meta = INF
	hondo = move_toward(hondo, 0.0, dt * 40.0)
	_hondo = hondo
	if _golpe_t >= 0.0:
		_pegando(dt)
		return
	cara = 1 if blanco.x > x else -1
	var d := absf(blanco.x - x)
	if tira:
		_con_fusil(d)
	elif d > LLEGA - 5.0:
		x = move_toward(x, clampf(x + cara * 50.0 * dt, entre.x, entre.y), 50.0 * dt)
		hace("avanza")
	elif _espera <= 0.0:
		hace("pega", true)
		_golpe_t = 0.0
	else:
		hace("alerta")

func _pegando(dt: float) -> void:
	var antes := _golpe_t
	_golpe_t += dt
	if antes < MOMENTO and _golpe_t >= MOMENTO and blanco and blanco.vivo() and absf(blanco.x - x) < LLEGA + 10.0:
		blanco.herir(1, Vector2(blanco.x, Datos.PISO - 33.0), cara, true)
		j.sonido.toca_en("golpe", blanco.x)
	if _golpe_t > 0.55:
		_golpe_t = -1.0
		_espera = randf_range(0.5, 0.9)

func _con_fusil(d: float) -> void:
	if d < 24.0 and _espera <= 0.3: # muy cerca para tirar: lo aparta con el fusil
		blanco.empujar(cara, 95.0)
		j.sonido.toca_en("golpe", x, 0.8)
		_espera = 0.5
	elif _espera <= 0.0 and not a_pedido:
		dispara(blanco, randf() < 0.2)
		_espera = randf_range(ENTRE_TIROS.x, ENTRE_TIROS.y)
	elif haciendo != "dispara":
		hace("apunta")

## Un tiro. a la cabeza: no se levanta más.
func dispara(z: Poseido, a_la_cabeza: bool, saca := 2) -> void:
	cara = 1 if z.x > x else -1
	hace("dispara", true, func() -> void: hace("apunta"))
	destello = 1.0
	j.sonido.toca_en(suena, x)
	var desde := boca()
	var hasta := Vector2(z.x, Datos.PISO - (41.0 if a_la_cabeza and z.piernas == 2 else 8.0 if z.piernas == 0 else 29.0))
	z.herir(saca, hasta, cara, false, true)
	j.sonido.toca_en("impacto", z.x)
	j.brillos.tiros.append({"a": desde, "b": hasta, "d": (hasta - desde).normalized(), "vida": 0.09})

func boca() -> Vector2:
	return Vector2(x + cara * canio.x, Datos.PISO - canio.y)
