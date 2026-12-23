class_name Ramirez
extends Enemigo
## Ramírez mutado: corre por el piso, trepa la pared, cruza el techo y se tira encima de Josefa. Al morir revienta.

signal revienta(x: float)
signal se_escapa(que: String) ## en el piso 5: "rejilla", "arranca", "mete" y "fuera"

const DUCTO := 612.0 ## la boca del ducto, en el piso 5

const FRENA := 0.16 ## en cuánto se frena cuando lo empujan
const ANIM := {"corre": [16, 22.0], "pared": [32, 26.0], "techo": [16, 18.0], "quieto": [10, 8.0], "techoquieto": [10, 8.0], "pataca": [16, 20.0], "pgolpeado": [8, 20.0], "pagarra": [17, 20.0], "pempujado": [12, 18.0], "ptiene0": [6, 10.0], "ptiene1": [6, 10.0], "ptiene2": [6, 10.0], "pencima0": [6, 10.0], "pencima1": [6, 10.0], "pencima2": [6, 10.0], "descoloca": [12, 12.0], "rendido": [16, 12.0], "muere": [20, 12.0]}

var w0 := Planta.W0 ## las paredes de donde está
var w1 := Planta.W1
var se_va := false ## el del piso 5: cuando le queda poca vida se escapa por el ducto
var y := 0.0
var espera := 0.0
var _en_piso := 0.0
var _pared := 1
var _vy := 0.0
var _vx := 0.0
var _pego := false
var _golpe := 0.0
var _erro := false ## le erró a este golpe
var _agarro := false ## el último ataque fue un agarre: no los repite seguidos
var _aturde := 0.3
var _paso := 0.0

func _init() -> void:
	zona = "7A"
	vida = 14

func vivo() -> bool:
	return modo not in ["nada", "muere", "cadaver", "caemuerto", "rendido", "huyecae", "huye", "brinca", "ducto"]

func arriba() -> bool:
	return modo in ["pared", "techo", "acecha"]

func en_el_piso() -> bool:
	return modo in ["piso", "ataca", "agarra", "golpeado", "empujado", "descoloca", "rendido"]

## Quedó mal parado: los golpes le entran mejor.
func mal_parado() -> bool:
	return modo in ["descoloca", "empujado"]

func por_pegar() -> bool:
	return modo in ["ataca", "agarra"] and t > 0.2 and not _pego

## Lo empujan: retrocede, se le corta lo que estaba haciendo, y si da contra la pared queda peor.
func empujar(hacia: int, cuanto: float) -> void:
	modo = "empujado"
	t = 0.0
	y = Datos.PISO
	cara = -hacia
	_vx = hacia * cuanto / FRENA
	_pego = false
	_voz("chilla")

## La tiene agarrada, parado en donde.
func tiene(donde: float, hacia: int) -> void:
	modo = "tiene"
	t = 0.0
	x = donde
	y = Datos.PISO
	cara = hacia

## La suelta sin que lo empujen (ella cayó).
func suelta() -> void:
	if modo == "tiene":
		_al_piso(2.0)

func _anda() -> float:
	return lerpf(ajustes.r_rengo, 1.0, clampf(float(vida) / ajustes.r_vida, 0.0, 1.0))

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

## Ya está prendido del techo, mirando para el lado de hacia.
func acechar(donde: float, hacia: int) -> void:
	vida = ajustes.r_vida5
	x = donde
	modo = "techo"
	t = 0.0
	espera = 1.0
	y = Datos.TECHO + 30.0
	cara = hacia
	sonido.toca_en("mutado-ataca", x)

func reiniciar() -> void:
	if vivo():
		vida = ajustes.r_vida5 if se_va else ajustes.r_vida
		x = w1 - 60.0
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
		"pared": return Rect2(w1 - 30.0 if _pared > 0 else w0, y - 32.0, 30, 64)
		"techo", "acecha": return Rect2(x - 30.0, Datos.TECHO, 60, 30)
		"cae": return Rect2(x - 26.0, y - 34.0, 52, 34)
	var alto := 48.0 if modo in ["ataca", "agarra", "empujado"] else 36.0 # parado en dos patas es más alto
	return Rect2(x - 30.0, Datos.PISO - alto, 60, alto)

func herir(danio: int, donde: Vector2, hacia: int, voltea := false, _tiro := false) -> void:
	if not vivo():
		return
	vida -= danio
	_golpe = 0.22
	sangra.emit(donde.x, donde.y, 8, 0.6)
	if se_va and vida <= ajustes.ducto_vida:
		_se_escapa()
		return
	if vida <= 0:
		if en_el_piso():
			_se_rinde()
		else:
			if modo == "pared":
				x = w1 - 30.0 if _pared > 0 else w0 + 30.0
			elif arriba():
				y = Datos.TECHO + 34.0
			modo = "caemuerto"
			t = 0.0
			_vy = 0.0
		return
	if modo == "piso" and randf() < 0.5 or voltea and modo in ["piso", "ataca", "agarra"]: # la patada le corta el golpe
		modo = "golpeado"
		t = 0.0
		_aturde = 0.3
		x += hacia * 4.0
	if randf() < 0.35:
		_voz("chilla")

## Suelta todo y corre al ducto: no lo para nada.
func _se_escapa() -> void:
	vida = maxi(1, vida)
	if modo == "pared":
		x = w1 - 30.0 if _pared > 0 else w0 + 30.0
	elif modo in ["techo", "acecha"]:
		y = Datos.TECHO + 34.0
	modo = "huye" if en_el_piso() else "huyecae"
	t = 0.0
	_vy = 0.0
	sonido.toca_en("mutado-chilla", x)

func _huye(dt: float) -> void:
	match modo:
		"huyecae":
			_vy += ajustes.r_gravedad * dt
			y += _vy * dt
			if y >= Datos.PISO:
				y = Datos.PISO
				sonido.toca_en("golpe", x)
				sacude.emit(0.3)
				modo = "huye"
				t = 0.0
		"huye":
			var falta := DUCTO + 12.0 - x
			if absf(falta) > 1.0:
				cara = 1 if falta > 0.0 else -1
			x += clampf(falta, -ajustes.ducto_corre * dt, ajustes.ducto_corre * dt)
			_pasos(dt, 0.1)
			if absf(falta) < 2.0:
				x = DUCTO
				modo = "brinca"
				t = 0.0
				sonido.toca_en("mutado-sisea", x)
		"brinca":
			var k := minf(1.0, t / ajustes.ducto_salto)
			y = lerpf(Datos.PISO - 20.0, 73.0, 1.0 - (1.0 - k) * (1.0 - k))
			if k >= 1.0:
				modo = "ducto"
				t = 0.0
				_vio = 0
		"ducto": # forcejea la rejilla, la arranca y se mete
			var f := int(t * 12.0)
			for q: Array in [[10, "rejilla"], [12, "rejilla"], [14, "arranca"], [18, "mete"], [33, "fuera"]]:
				if f >= q[0] and _vio < q[0]:
					_vio = q[0]
					se_escapa.emit(q[1])
			if f >= 33:
				modo = "nada"

var _vio := 0

## Sin vida no revienta enseguida: queda en el piso y espera el remate.
func _se_rinde() -> void:
	modo = "rendido"
	t = 0.0
	y = Datos.PISO
	x = clampf(x, w0 + 34.0, w1 - 34.0)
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
		"huyecae", "huye", "brinca", "ducto":
			_huye(dt)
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
		"empujado":
			var antes := x
			x += _vx * dt
			_vx *= exp(-dt / FRENA)
			empuja.emit(x, 20.0)
			if x < w0 + 34.0 or x > w1 - 34.0: # da contra la pared
				x = clampf(x, w0 + 34.0, w1 - 34.0)
				if absf(_vx) > 60.0:
					sonido.toca_en("golpe", x)
					sacude.emit(0.2)
					modo = "descoloca"
					t = 0.0
					return
				_vx = 0.0
			elif absf(x - antes) > 0.4:
				_pasos(dt, 0.09)
			if t > 0.66:
				var falta := _en_piso
				_al_piso(0.45)
				_en_piso = falta
		"golpeado":
			if t > _aturde:
				modo = "piso"
				t = 0.0
		"piso":
			_en_piso += dt
			if _en_piso > a.r_tiempo_piso: # va a la pared más cercana y trepa
				_pared = 1 if x > (w0 + w1) / 2.0 else -1
				var wx := w1 - 30.0 if _pared > 0 else w0 + 30.0
				cara = signi(int(signf(wx - x))) if absf(wx - x) > 0.5 else _pared
				x += cara * a.r_piso * _anda() * dt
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
				_agarro = not _agarro and randf() < 0.6
				modo = "agarra" if _agarro else "ataca"
				t = 0.0
				_pego = false
				_erro = false
				_voz("sisea" if _agarro else "chilla")
				return
			if absf(dx) > a.r_alcance - 10.0:
				x += cara * a.r_piso * _anda() * dt
				_pasos(dt, 0.11)
				empuja.emit(x, 14.0)
			x = clampf(x, w0 + 34.0, w1 - 34.0)
		"ataca":
			if not _pego and t >= a.r_pega:
				_pego = true
				empuja.emit(x + cara * 20.0, 60.0)
				if absf(dx) < a.r_alcance + 6.0 and dx * cara > -12.0 and j_alto < 24.0:
					pega_a_josefa.emit(1, x)
				else:
					_erro = true
			_termina_ataque(a.r_pega, 0.78)
		"agarra":
			if t > a.r_agarra - 0.12 and not _pego: # se le tira encima
				x = clampf(x + cara * 90.0 * dt, w0 + 34.0, w1 - 34.0)
			if not _pego and t >= a.r_agarra:
				_pego = true
				_erro = true # si la agarra, el juego lo pasa a "tiene"
				if absf(dx) < a.r_agarra_alcance and dx * cara > -12.0 and j_alto < 20.0:
					agarra_a_josefa.emit("ramirez_frente")
					if modo == "tiene":
						return
			_termina_ataque(a.r_agarra, 0.85)
		"pared":
			y -= a.r_trepa * dt
			_pasos(dt, 0.14)
			if y <= Datos.TECHO + 30.0:
				modo = "techo"
				t = 0.0
				x = w1 - 34.0 if _pared > 0 else w0 + 34.0
				cara = -_pared
		"techo":
			if lado != 0:
				cara = lado
			x = clampf(x + cara * a.r_techo * dt, w0 + 34.0, w1 - 34.0)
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
				y = Datos.TECHO + 34.0
				_vy = 0.0
				_vx = lado * minf(60.0, absf(dx) * 3.0)
				_voz("chilla")
				empuja.emit(x, 80.0)
		"cae":
			_vy += a.r_gravedad * dt
			y += _vy * dt
			x = clampf(x + _vx * dt, w0 + 34.0, w1 - 34.0)
			if y >= Datos.PISO:
				sonido.toca_en("golpe", x)
				sacude.emit(0.35)
				empuja.emit(x, 130.0)
				_al_piso(0.6)
				if absf(dx) < 26.0:
					agarra_a_josefa.emit("ramirez_techo")

## Si le erró, le cuesta un momento volver a pararse bien.
func _termina_ataque(pega: float, dura: float) -> void:
	if _erro and t >= pega + 0.16:
		modo = "descoloca"
		t = 0.0
	elif t >= dura:
		modo = "piso"
		t = 0.0
		espera = ajustes.r_pausa

func _dibuja(jx: float) -> void:
	var n := "corre"
	var i := -1
	var repite := true
	match modo:
		"pared", "techo", "descoloca", "rendido", "muere":
			n = modo
			repite = modo != "muere"
		"tiene": n = forcejeo
		"ataca", "agarra", "golpeado", "empujado":
			n = "p" + modo
			repite = false
		"acecha": n = "techoquieto"
		"caemuerto":
			n = "pgolpeado"
			repite = false
		"cadaver":
			n = "muere"
			i = 19
		"huyecae", "brinca":
			n = "salto"
			i = mini(5, 2 + int(t * 10.0))
		"ducto": i = mini(33, int(t * 12.0))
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
	var k := "mutado_%s_%d" % ["ducto" if modo == "ducto" else n, i]
	var c: Array = Datos.cuadros.mutado[k]
	var ex: float = x - c[2] / 2.0
	var ey: float = Datos.PISO + 2.0 - c[3]
	var vuelta := cara < 0
	if modo == "pared":
		ex = w1 - c[2] if _pared > 0 else w0
		ey = y - c[3] / 2.0
		vuelta = _pared < 0
	elif modo in ["techo", "acecha"]:
		ey = Datos.TECHO - 1.0
	elif modo == "ducto": # de espaldas, colgado de la boca
		ex = DUCTO - 21.0
		ey = 39.0
		vuelta = false
	elif modo in ["cae", "caemuerto", "huyecae", "brinca"]:
		ey = y - c[3] + 4.0
	poner(k, ex, ey, vuelta, _golpe)

## Los ojitos verdes de la espalda: dónde están, en x del piso.
func ojos() -> Vector2:
	if not visible or not (vivo() or modo == "rendido"):
		return Vector2.INF
	var c := esquina + cuadro.size / 2.0
	var s := -1.0 if espejo else 1.0
	if modo == "pared":
		return c + Vector2(-8.0 * _pared, 4)
	if modo in ["techo", "acecha"]:
		return c + Vector2(-4.0 * s, 6)
	return c + Vector2(-8.0 * s, -6)
