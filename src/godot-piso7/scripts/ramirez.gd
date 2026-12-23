class_name Ramirez
extends SpriteMundo
## Ramírez mutado: corre por el piso, trepa la pared, cruza el techo y se tira encima de Josefa. Al morir revienta.

signal pega_a_josefa(danio: int, desde: float)
signal sacude(cuanto: float)
signal empuja(x: float, fuerza: float) ## mueve lo que tiene cerca (lámparas, objetos)
signal sangra(x: float, y: float, n: int, fuerza: float)
signal revienta(x: float)
signal murio

const W0 := 1000.0
const W1 := 1560.0
const ANIM := {"corre": [16, 22.0], "pared": [32, 26.0], "techo": [16, 18.0], "quieto": [10, 8.0], "techoquieto": [10, 8.0], "pataca": [16, 20.0], "pgolpeado": [8, 20.0], "descoloca": [12, 12.0], "rendido": [16, 12.0], "muere": [20, 12.0]}

var ajustes: Ajustes
var sonido: Sonido
var modo := "nada"
var x := 0.0
var y := 0.0
var t := 0.0
var cara := -1
var vida := 14
var espera := 0.0
var _en_piso := 0.0
var _pared := 1
var _vy := 0.0
var _vx := 0.0
var _pego := false
var _golpe := 0.0
var _falla := false ## le esquivaron este golpe
var _aturde := 0.3
var _paso := 0.0

func vivo() -> bool:
	return modo not in ["nada", "muere", "cadaver", "caemuerto", "rendido"]

func arriba() -> bool:
	return modo in ["pared", "techo", "acecha"]

func en_el_piso() -> bool:
	return modo in ["piso", "ataca", "golpeado", "descoloca", "rendido"]

## Falló el golpe y quedó regalado: es el momento del contragolpe.
func abierto() -> bool:
	return modo == "descoloca" or (_falla and modo == "ataca")

## Está por pegarle a alguien que está en jx: esquivar ahora es esquivar a tiempo.
func por_pegar(jx: float) -> bool:
	var d := absf(jx - x)
	return (modo == "ataca" and not _pego and t > ajustes.r_pega - ajustes.a_tiempo and d < ajustes.r_alcance + 16.0) or (modo == "cae" and d < 44.0)

func le_esquivaron() -> void:
	_falla = true

func contragolpe(danio: int, hacia: int) -> void:
	_falla = false
	modo = "golpeado"
	t = 0.0
	_aturde = 0.6
	x = clampf(x + hacia * 14.0, W0 + 34.0, W1 - 34.0)
	espera = 0.7
	_en_piso = 0.0
	herir(danio, Vector2(x - hacia * 12.0, Datos.PISO - 24.0), hacia)

## El remate: revienta en el momento en que le llega el golpe.
func rematado() -> void:
	sonido.toca_en("mutado-muere", x)
	_muere()
	t = 8.0 / 12.0

func aparece() -> void:
	vida = ajustes.r_vida
	x = 1515.0
	_al_piso(1.4)
	sonido.toca_en("mutado-ataca", x)

func reiniciar() -> void:
	if vivo():
		vida = ajustes.r_vida
		x = W1 - 60.0
		_al_piso(1.5)

## Si ya había muerto en otra visita al piso, queda donde cayó.
func dejar_muerto(donde: float) -> void:
	modo = "cadaver"
	x = donde
	y = Datos.PISO

func _al_piso(pausa: float) -> void:
	modo = "piso"
	y = Datos.PISO
	t = 0.0
	_en_piso = 0.0
	espera = pausa

func _voz(tipo: String) -> void:
	sonido.toca_en("mutado-" + tipo, x)

func _pasos(dt: float, cada: float) -> void:
	_paso -= dt
	if _paso <= 0.0:
		_paso = cada
		sonido.toca_en("mutado-paso", x)

## La caja que recibe los tiros, en x del piso.
func caja() -> Rect2:
	match modo:
		"pared": return Rect2(W1 - 30.0 if _pared > 0 else W0, y - 32.0, 30, 64)
		"techo", "acecha": return Rect2(x - 30.0, Datos.TECHO, 60, 30)
		"cae": return Rect2(x - 26.0, y - 34.0, 52, 34)
	return Rect2(x - 30.0, Datos.PISO - 30.0, 60, 30)

func herir(danio: int, donde: Vector2, hacia: int, voltea := false) -> void:
	if not vivo():
		return
	vida -= danio
	_golpe = 0.22
	sangra.emit(donde.x, donde.y, 8, 0.6)
	if vida <= 0:
		if en_el_piso():
			_se_rinde()
		else:
			if modo == "pared":
				x = W1 - 30.0 if _pared > 0 else W0 + 30.0
			elif arriba():
				y = Datos.TECHO + 34.0
			modo = "caemuerto"
			t = 0.0
			_vy = 0.0
		return
	if modo == "piso" and randf() < 0.5 or voltea and modo in ["piso", "ataca"]: # la patada le corta el golpe
		modo = "golpeado"
		t = 0.0
		_aturde = 0.3
		x += hacia * 4.0
	if randf() < 0.35:
		_voz("chilla")

## Sin vida no revienta enseguida: queda en el piso y espera el remate.
func _se_rinde() -> void:
	modo = "rendido"
	t = 0.0
	y = Datos.PISO
	_falla = false
	x = clampf(x, W0 + 34.0, W1 - 34.0)
	_voz("sisea")

func _muere() -> void:
	modo = "muere"
	t = 0.0
	y = Datos.PISO
	_pego = false

func paso(dt: float, jx: float, j_alto: float, activo: bool) -> void:
	_golpe = maxf(0.0, _golpe - dt)
	visible = modo != "nada"
	if not visible:
		return
	if modo != "cadaver" and (activo or not vivo()):
		t += dt
		espera -= dt
		_actua(dt, jx, j_alto)
	_dibuja(jx)

func _actua(dt: float, jx: float, j_alto: float) -> void:
	var a := ajustes
	var dx := jx - x
	var lado := signi(int(signf(dx)))
	match modo:
		"muere":
			if not _pego and t >= 8.0 / 12.0:
				_pego = true
				revienta.emit(x)
			if t > 20.0 / 12.0:
				modo = "cadaver"
				murio.emit()
		"caemuerto":
			_vy += a.r_gravedad * dt
			y += _vy * dt
			if y >= Datos.PISO:
				sonido.toca_en("golpe", x)
				sacude.emit(0.4)
				empuja.emit(x, 130.0)
				_se_rinde()
		"rendido":
			if t > a.r_rendido:
				sonido.toca_en("mutado-muere", x)
				_muere()
		"descoloca":
			if t > a.r_descoloca:
				_al_piso(0.35)
		"golpeado":
			if t > _aturde:
				modo = "piso"
				t = 0.0
		"piso":
			_en_piso += dt
			if _en_piso > a.r_tiempo_piso: # va a la pared más cercana y trepa
				_pared = 1 if x > (W0 + W1) / 2.0 else -1
				var wx := W1 - 30.0 if _pared > 0 else W0 + 30.0
				cara = signi(int(signf(wx - x))) if absf(wx - x) > 0.5 else _pared
				x += cara * a.r_piso * dt
				_pasos(dt, 0.11)
				if absf(wx - x) < 3.0:
					x = wx
					modo = "pared"
					t = 0.0
					y = Datos.PISO - 34.0
					_voz("sisea")
				return
			if lado != 0:
				cara = lado
			if absf(dx) < a.r_alcance and espera <= 0.0 and j_alto < 20.0:
				modo = "ataca"
				t = 0.0
				_pego = false
				_falla = false
				_voz("chilla")
				return
			if absf(dx) > a.r_alcance - 10.0:
				x += cara * a.r_piso * dt
				_pasos(dt, 0.11)
				empuja.emit(x, 14.0)
			x = clampf(x, W0 + 34.0, W1 - 34.0)
		"ataca":
			if not _pego and t >= a.r_pega:
				_pego = true
				empuja.emit(x + cara * 20.0, 60.0)
				if absf(dx) < a.r_alcance + 6.0 and dx * cara > -12.0 and j_alto < 24.0 and not _falla:
					pega_a_josefa.emit(1, x)
			if _falla and t >= a.r_pega + 0.12:
				_falla = false
				modo = "descoloca"
				t = 0.0
				_voz("sisea")
			elif t >= 0.78:
				modo = "piso"
				t = 0.0
				espera = a.r_pausa
		"pared":
			y -= a.r_trepa * dt
			_pasos(dt, 0.14)
			if y <= Datos.TECHO + 30.0:
				modo = "techo"
				t = 0.0
				x = W1 - 34.0 if _pared > 0 else W0 + 34.0
				cara = -_pared
		"techo":
			if lado != 0:
				cara = lado
			x = clampf(x + cara * a.r_techo * dt, W0 + 34.0, W1 - 34.0)
			_pasos(dt, 0.14)
			empuja.emit(x, 10.0)
			if absf(dx) < 6.0 or t > 7.0:
				modo = "acecha"
				t = 0.0
				_voz("sisea")
		"acecha":
			x += lado * minf(absf(dx), 20.0 * dt)
			if t > a.r_acecha:
				modo = "cae"
				t = 0.0
				_falla = false
				y = Datos.TECHO + 34.0
				_vy = 0.0
				_vx = lado * minf(60.0, absf(dx) * 3.0)
				_voz("chilla")
				empuja.emit(x, 80.0)
		"cae":
			_vy += a.r_gravedad * dt
			y += _vy * dt
			x = clampf(x + _vx * dt, W0 + 34.0, W1 - 34.0)
			if y >= Datos.PISO:
				sonido.toca_en("golpe", x)
				sacude.emit(0.35)
				empuja.emit(x, 130.0)
				if absf(dx) < 26.0 and not _falla:
					pega_a_josefa.emit(1, x)
				_al_piso(0.6)
				if _falla:
					_falla = false
					modo = "descoloca"
					_voz("sisea")

func _dibuja(jx: float) -> void:
	var n := "corre"
	var i := -1
	var repite := true
	match modo:
		"pared", "techo", "descoloca", "rendido", "muere":
			n = modo
			repite = modo != "muere"
		"ataca", "golpeado":
			n = "p" + modo
			repite = false
		"acecha": n = "techoquieto"
		"caemuerto":
			n = "pgolpeado"
			repite = false
		"cadaver":
			n = "muere"
			i = 19
		"cae":
			n = "salto"
			i = mini(5, 2 + int(t * 10.0))
		"piso":
			if espera > 0.0 and _en_piso < ajustes.r_tiempo_piso and absf(jx - x) < ajustes.r_alcance:
				n = "quieto"
	if i < 0:
		var a: Array = ANIM[n]
		i = int(t * a[1])
		i = i % int(a[0]) if repite else mini(a[0] - 1, i)
	var k := "mutado_%s_%d" % [n, i]
	var c: Array = Datos.cuadros.mutado[k]
	var ex: float = x - c[2] / 2.0
	var ey: float = Datos.PISO + 2.0 - c[3]
	var vuelta := cara < 0
	if modo == "pared":
		ex = W1 - c[2] if _pared > 0 else W0
		ey = y - c[3] / 2.0
		vuelta = _pared < 0
	elif modo in ["techo", "acecha"]:
		ey = Datos.TECHO - 1.0
	elif modo in ["cae", "caemuerto"]:
		ey = y - c[3] + 4.0
	poner(k, ex, ey, vuelta, _golpe)

## La garra en alto, en x del piso: ahí va el destello que avisa el golpe.
func garra() -> Vector2:
	return Vector2(x - 4.0 * cara, Datos.PISO - 53.0)

## Los ojitos verdes de la espalda: dónde están, en x del piso.
func ojos() -> Vector2:
	var c := esquina + cuadro.size / 2.0
	var s := -1.0 if espejo else 1.0
	if modo == "pared":
		return c + Vector2(-8.0 * _pared, 4)
	if modo in ["techo", "acecha"]:
		return c + Vector2(-4.0 * s, 6)
	return c + Vector2(-8.0 * s, -6)
