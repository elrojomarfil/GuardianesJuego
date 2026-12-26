class_name Dron
extends Enemigo
## Un dron de los del Cap. 7, dibujado por herramientas/invasores.py a partir del diseño de Cris: viene de la nave, pasa la luz por la calle y levanta a los que están tirados. Cuando ve a alguien de pie lo fija con la
## luz y se le tira encima: si le erra queda clavado un momento, y ahí se le puede pegar; si le acierta, a veces se prende de la muñeca.
## A quién sigue (Tomero o Josefa) se lo dice encuentro.gd.

signal agarra_al_otro(quien: Dron) ## se prendió del que acompaña
signal solto ## largó al que tenía
signal chispea(donde: Vector2, n: int)

const AMBAR := Color(0.46, 0.3, 0.1) ## su luz, como la del diseño
const AVISO := Color(0.64, 0.07, 0.04) ## y cuando ya se tira
const VIDRIO := Vector2(14, 3) ## dónde está el ojo, desde el medio

var objetivo: Josefa
var es_el_otro := false ## va por el que acompaña, y no por el que se maneja
var alto := 260.0 ## a cuánto del piso va el medio
var carga: Gente ## al que levanta
var guion := false ## todavía no los vio: hace lo suyo
var w := Vector2(-400, 6400) ## entre qué paredes
var _meta := Vector2.ZERO ## a dónde quiere estar: x y alto
var _donde := Vector2.ZERO ## a dónde se tira
var _espera := 2.0
var _golpe := 0.0
var _ve := 0.0
var _tiempo := 0.0

## Vuelve a entrar desde arriba, en x.
func llega(donde: float, cuando := 0.0) -> void:
	x = donde
	alto = 250.0
	vida = ajustes.dron_vida
	guion = false
	carga = null
	_meta = Vector2(donde, ajustes.dron_alto)
	_espera = randf_range(1.0, ajustes.dron_cada.y) + cuando
	_golpe = 0.0
	visible = true
	_a("vuela")

func afuera() -> void:
	modo = "nada"
	visible = false

## Va a levantar a uno de los tirados.
func a_levantar(g: Gente) -> void:
	llega(g.x + randf_range(-60, 60))
	guion = true
	carga = g
	_meta = Vector2(g.x, 96.0)

func vivo() -> bool:
	return modo not in ["nada", "cae", "roto"]

func en_el_piso() -> bool:
	return modo in ["clavado", "tiene"] or modo == "golpeado" and alto < 50.0

func alerta(_jx: float) -> bool:
	return vivo() and not guion

func mal_parado() -> bool:
	return modo == "clavado"

func medio() -> float:
	return 14.0

func caja() -> Rect2:
	return Rect2(x - 18.0, Datos.PISO - alto - 15.0, 36, 32)

func ojos() -> Vector2:
	return Vector2(x + cara * VIDRIO.x, Datos.PISO - alto + VIDRIO.y) if vivo() else Vector2.INF

func _a(m: String) -> void:
	modo = m
	t = 0.0

func herir(danio: int, donde: Vector2, hacia: int, _voltea := false, tiro := false) -> void:
	if not vivo() or guion:
		return
	var tenia := modo == "tiene"
	vida -= danio
	_golpe = 0.22
	chispea.emit(donde, 7)
	sonido.toca_en("chispa", x)
	x += hacia * (6.0 if tiro else 3.0)
	if tenia:
		solto.emit()
	if vida <= 0:
		_ve = 0.0
		_a("cae")
		sonido.toca_en("dron-cae", x)
		murio.emit()
		return
	_a("golpeado")

func empujar(hacia: int, _cuanto: float) -> void:
	if not vivo():
		return
	x += hacia * 10.0
	_a("golpeado")
	vida -= 1 # arrancarlo de la muñeca lo deja mal
	if vida <= 0:
		_ve = 0.0
		_a("cae")
		sonido.toca_en("dron-cae", x)
		murio.emit()

func tiene(donde: float, hacia: int) -> void:
	_donde = Vector2(donde, 34.0)
	cara = hacia
	_tiempo = 0.0
	_a("tiene")

func suelta() -> void:
	if modo == "tiene":
		_a("sube")

func paso(dt: float, _jx: float, _alto: float, activo: bool) -> void:
	presa = null # va por los que pelean
	_golpe = maxf(0.0, _golpe - dt)
	visible = modo != "nada"
	if not visible:
		return
	if activo or guion or not vivo():
		t += dt
		_actua(dt)
	_dibuja()

func _vuela(dt: float, fuerza: float) -> void:
	var va := Vector2(x, alto).lerp(_meta + Vector2(sin(t * 1.7 + get_index()) * 7.0, sin(t * 2.6 + get_index() * 2.0) * 4.0), 1.0 - exp(-dt * fuerza))
	x = clampf(va.x, w.x, w.y)
	alto = va.y

func _actua(dt: float) -> void:
	var c := ajustes
	match modo:
		"cae":
			_ve += 560.0 * dt
			alto = maxf(9.0, alto - _ve * dt)
			if alto <= 9.0:
				chispea.emit(Vector2(x, Datos.PISO - 6.0), 14)
				sacude.emit(0.18)
				_a("roto")
		"roto":
			if t < 3.0 and randf() < dt * 3.0:
				chispea.emit(Vector2(x + randf_range(-9, 9), Datos.PISO - 8.0), 3)
		"golpeado":
			if t > 0.3:
				_a("sube")
		"sube":
			_meta = Vector2(x, c.dron_alto)
			_vuela(dt, 3.0)
			if alto > c.dron_alto - 14.0 or t > 1.4:
				_espera = randf_range(c.dron_cada.x, c.dron_cada.y)
				_a("vuela")
		"vuela":
			if guion:
				_lo_suyo(dt)
				return
			_espera -= dt
			var lado := 1.0 if x > objetivo.centro() else -1.0
			_meta = Vector2(objetivo.centro() + lado * (64.0 + 26.0 * (get_index() % 3)), c.dron_alto + 9.0 * (get_index() % 3))
			_vuela(dt, 1.7)
			cara = -int(lado)
			if _espera <= 0.0 and absf(x - objetivo.centro()) < 170.0 and objetivo.viva():
				_a("fija")
				sonido.toca_en("dron-ve", x, 0.7, randf_range(0.94, 1.08))
		"fija": # lo sigue con la luz; el último instante ya no, y ahí hay que correrse
			if t < c.dron_avisa * 0.62:
				_donde = Vector2(objetivo.centro(), 12.0)
			cara = 1 if _donde.x > x else -1
			if t >= c.dron_avisa:
				_a("baja")
				sonido.toca_en("aire", x, 1.0, 0.6)
		"baja":
			var va := Vector2(x, alto).move_toward(_donde, c.dron_baja * dt)
			x = va.x
			alto = va.y
			var d := Vector2(objetivo.centro() - x, alto - 28.0 - objetivo.alto)
			if absf(d.x) < 14.0 and absf(d.y) < 24.0 and objetivo.viva() and objetivo.estado != "agachado" and not objetivo.tirada():
				_le_da()
			elif alto <= 12.5:
				alto = 12.0
				sonido.toca_en("golpe", x, 0.8)
				chispea.emit(Vector2(x, Datos.PISO - 4.0), 8)
				sacude.emit(0.12)
				_a("clavado")
		"clavado":
			if t > c.dron_clavado:
				_a("sube")
		"tiene":
			_tiempo += dt
			x = lerpf(x, _donde.x, 1.0 - exp(-dt * 16.0))
			alto = lerpf(alto, 38.0 + sin(t * 23.0) * 2.0, 1.0 - exp(-dt * 12.0))
			if objetivo.estado != "agarrada" and _tiempo > 0.2: # se zafó solo, o cayó
				_a("sube")
			elif es_el_otro and _tiempo > 7.0:
				solto.emit()
				_a("sube")

func _le_da() -> void:
	if randf() < ajustes.dron_agarra and objetivo.agarrable():
		if es_el_otro:
			agarra_al_otro.emit(self)
		else:
			agarra_a_josefa.emit("muneca")
		if modo == "tiene":
			return
	if es_el_otro:
		objetivo.herir(1, x)
	else:
		pega_a_josefa.emit(1, x)
	_a("sube")

## Baja hasta el que está tirado, le pasa la luz y se lo lleva.
func _lo_suyo(dt: float) -> void:
	if t < 3.4:
		_vuela(dt, 1.6)
		return
	if t < 4.2:
		carga.hace("flota")
	_meta.y += dt * lerpf(10.0, 62.0, smoothstep(3.8, 6.0, t))
	alto = lerpf(alto, _meta.y, 1.0 - exp(-dt * 5.0))
	carga.alto = maxf(0.0, alto - 82.0) + minf(8.0, (t - 3.4) * 12.0)
	carga.hondo = move_toward(carga.hondo, 1.0, dt * 30.0)
	if alto > 300.0:
		carga.visible = false
		afuera()

func alumbra_abajo() -> bool:
	return guion and t > 1.2

## Lo que se ve de su luz: el ojo y el cono. Van en brillos.gd.
func brillos() -> Array:
	if not vivo():
		return []
	var o := ojos()
	var l := [[o, 9.0, AMBAR]]
	if alumbra_abajo():
		l.append([o, Vector2(carga.x + sin(t * 2.2) * (0.0 if t > 3.0 else 22.0), Datos.PISO), AMBAR * minf(1.0, (t - 1.2) * 2.0), 3.0, 34.0])
	elif modo == "fija":
		var k := 0.7 + 0.3 * sin(t * 40.0)
		l.append([o, Vector2(_donde.x, Datos.PISO - 14.0), (AMBAR if t < ajustes.dron_avisa * 0.62 else AVISO) * k, 2.0, 15.0])
	return l

func _dibuja() -> void:
	if modo == "nada":
		return
	var n: String = {"sube": "vuela", "tiene": "carga"}.get(modo, modo)
	if alumbra_abajo() and t > 3.2:
		n = "carga"
	if modo == "sube" and alto < 36.0: # recién despega: los brazos todavía van recogidos
		n = "golpeado"
	var a: Array = Datos.cuadros.anims["dron_" + n]
	var i := int(maxf(0.0, t) * a[1]) if n != "golpeado" or modo == "golpeado" else 3
	i = mini(int(a[0]) - 1, i) if modo in ["golpeado", "baja", "clavado"] else i % int(a[0])
	var k := "dron_%s_%d" % [n, i]
	var c := medida(k)
	var y: float = Datos.PISO - alto - c[3] / 2.0
	if modo == "roto":
		y = Datos.PISO + 2.0 - c[3]
	poner(k, x - c[2] / 2.0, y, cara < 0, _golpe)
