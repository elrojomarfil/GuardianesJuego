class_name Mecatronico
extends Enemigo
## El jefe del Cap. 7. Cae del cielo. Cerrado no le entra nada más que el FAL (o la escopeta, de muy cerca): a los tantos tiros la coraza se abre y un rato
## se le puede tirar adentro. Ataca de dos maneras: clava la garra adelante, y ahí conviene estar lejos o cuerpo a tierra; y pisa, que hay que saltar.

signal chispea(donde: Vector2, n: int)
signal le_pega_al_otro(danio: int)
signal onda ## el pisotón: tira a quien no salte

const EJE := 69.0 ## dónde están los pies en el dibujo, que mide 166 de ancho
const SUELO := 141.0
const ADENTRO := Vector2(44, 108) ## entre qué alturas está lo que lleva adentro
const CLAVA := 0.92
const PISA := 0.75

var objetivo: Josefa
var otro: Josefa ## el que acompaña
var alto := 0.0
var coraza := 5
var _veces := 0 ## cuántas se abrió: cada vez le queda más floja
var w := Vector2.ZERO
var rebotes := 0 ## los tiros que no le hicieron nada
var _espera := 1.0
var _pego := false
var _golpe := 0.0
var _al_otro := false
var _ataques := 0
var _ve := 0.0
var _pie := -1

func llega(donde: float) -> void:
	x = donde
	alto = 330.0
	cara = -1
	vida = ajustes.mec_vida
	coraza = ajustes.mec_coraza
	rebotes = 0
	_ataques = 0
	_veces = 0
	_ve = 240.0
	_pie = -1
	visible = true
	_a("cae")

func afuera() -> void:
	modo = "nada"
	visible = false

func tirado_en(donde: float) -> void:
	x = donde
	alto = 0.0
	cara = -1
	visible = true
	_a("yace")

func vivo() -> bool:
	return modo not in ["nada", "muere", "yace"]

func en_el_piso() -> bool:
	return vivo() and modo not in ["cae", "planta"]

func abierto() -> bool:
	return modo in ["abierto", "adentro"]

func por_pegar() -> bool:
	return modo in ["clava", "pisa"] and not _pego

func medio() -> float:
	return 30.0

func caja() -> Rect2:
	return Rect2(x - 27.0, Datos.PISO - 122.0 - alto, 54, 122)

func _a(m: String) -> void:
	modo = m
	t = 0.0

func herir(danio: int, donde: Vector2, _hacia: int, voltea := false, tiro := false) -> void:
	if not vivo() or modo in ["cae", "planta", "abre"]:
		return
	var h := Datos.PISO - donde.y
	chispea.emit(donde, 5)
	if abierto():
		if tiro and h > ADENTRO.x and h < ADENTRO.y:
			vida -= mini(danio, 2) if voltea else 1
			_golpe = 0.2
			sangra.emit(donde.x, donde.y, 9, 0.7)
			sonido.toca_en("impacto", x)
			if vida <= 0:
				_a("muere")
				sonido.toca_en("mec-grita", x, 1.0, 0.7)
				murio.emit()
			else:
				var iba := t if modo == "abierto" else _abierto_t
				_a("adentro")
				_abierto_t = iba
			return
		sonido.toca_en("mec-golpe", x, 0.6, 1.2)
		return
	if tiro and voltea:
		coraza -= 1
		_golpe = 0.2
		sonido.toca_en("mec-golpe", x)
		sacude.emit(0.12)
		if coraza <= 0:
			_a("abre")
			sonido.toca_en("mec-abre", x)
		elif modo in ["quieto", "camina"]:
			_a("golpeado")
		return
	rebotes += int(tiro)
	sonido.toca_en("mec-golpe", x, 0.7, 1.35)

var _abierto_t := 0.0

func paso(dt: float, _jx: float, _j_alto: float, activo: bool) -> void:
	presa = null
	_golpe = maxf(0.0, _golpe - dt)
	visible = modo != "nada"
	if not visible:
		return
	if activo or not vivo() or modo in ["cae", "planta"]:
		t += dt
		_actua(dt)
	_dibuja()

func _termino(n: String) -> bool:
	var a: Array = Datos.cuadros.anims["mec_" + n]
	return t >= a[0] / a[1]

func _pisada() -> void:
	sonido.toca_en("mec-pisa", x, 0.55, randf_range(0.95, 1.1))
	sacude.emit(0.14)

func _actua(dt: float) -> void:
	var c := ajustes
	match modo:
		"cae":
			_ve += 700.0 * dt
			alto = maxf(0.0, alto - _ve * dt)
			if alto <= 0.0:
				sonido.toca_en("mec-pisa", x)
				sacude.emit(0.9)
				empuja.emit(x, 90.0)
				chispea.emit(Vector2(x, Datos.PISO - 3.0), 20)
				_a("planta")
		"planta":
			if _termino("planta"):
				sonido.toca_en("mec-grita", x)
				_espera = 1.5
				_a("quieto")
		"golpeado":
			if _termino("golpeado"):
				_a("quieto")
		"quieto", "camina":
			_espera -= dt
			var q := otro if _al_otro else objetivo
			var d := q.centro() - x
			if absf(d) > 8.0:
				cara = 1 if d > 0.0 else -1
			if _espera <= 0.0 and absf(d) < c.mec_llega + 8.0:
				_pego = false
				_a("pisa" if _ataques % 3 == 1 or absf(d) < 34.0 else "clava")
				_ataques += 1
				return
			if absf(d) > c.mec_llega - 12.0:
				if modo != "camina":
					_a("camina")
				x = clampf(x + cara * c.mec_paso * (1.35 if absf(d) > 170.0 else 1.0) * dt, w.x, w.y)
				var a: Array = Datos.cuadros.anims.mec_camina
				var pie := int(t * a[1]) % int(a[0]) * 2 / int(a[0])
				if pie != _pie:
					_pie = pie
					_pisada()
			elif modo != "quieto":
				_a("quieto")
		"clava":
			if not _pego and t >= CLAVA:
				_pego = true
				sonido.toca_en("golpe", x + cara * 60.0, 1.0, 0.7)
				sacude.emit(0.3)
				chispea.emit(Vector2(x + cara * 78.0, Datos.PISO - 3.0), 10)
				for q: Josefa in [objetivo, otro]:
					var d := (q.centro() - x) * cara
					if d > -4.0 and d < c.mec_llega + 10.0 and not q.tirada() and q.viva():
						if q == otro:
							le_pega_al_otro.emit(1)
						else:
							pega_a_josefa.emit(2, x)
			if _termino("clava"):
				_sigue_despues()
		"pisa":
			if not _pego and t >= PISA:
				_pego = true
				sonido.toca_en("mec-pisa", x)
				sacude.emit(0.7)
				empuja.emit(x, 120.0)
				onda.emit()
			if _termino("pisa"):
				_sigue_despues()
		"abre":
			if _termino("abre"):
				_abierto_t = 0.0
				_a("abierto")
		"abierto", "adentro":
			if modo == "adentro" and _termino("adentro"):
				var iba := _abierto_t + t
				_a("abierto")
				t = iba
			if modo == "abierto" and t > c.mec_abierto:
				_veces += 1
				coraza = maxi(2, c.mec_coraza - 2 * _veces)
				sonido.toca_en("mec-abre", x, 0.8, 0.8)
				_espera = 0.5
				_a("quieto")
		"muere":
			if t > 1.2 and _pie != 9:
				_pie = 9
				sonido.toca_en("mec-pisa", x)
				sacude.emit(0.5)
			if _termino("muere"):
				_a("yace")

func _sigue_despues() -> void:
	_espera = randf_range(ajustes.mec_pausa.x, ajustes.mec_pausa.y)
	_al_otro = _ataques % 4 == 2 and otro != null
	_a("quieto")

## El verde de la cabeza; abierto, lo de adentro.
func brillos() -> Array:
	if not vivo():
		return []
	if abierto():
		return [[Vector2(x + cara * 14.0, Datos.PISO - 78.0), 20.0 + 3.0 * sin(t * 6.0), Color(0.34, 0.09, 0.08)]]
	return [[Vector2(x + cara * 30.0, Datos.PISO - 112.0 - alto), 13.0, Color(0.06, 0.26, 0.17)]]

func _dibuja() -> void:
	var a: Array = Datos.cuadros.anims["mec_" + modo]
	var i := int(t * a[1])
	i = i % int(a[0]) if modo in ["quieto", "camina", "abierto", "cae", "yace"] else mini(int(a[0]) - 1, i)
	var k := "mec_%s_%d" % [modo, i]
	var c := medida(k)
	poner(k, x - (c[2] - EJE if cara < 0 else EJE), Datos.PISO + 2.0 - SUELO - alto, cara < 0, _golpe)
