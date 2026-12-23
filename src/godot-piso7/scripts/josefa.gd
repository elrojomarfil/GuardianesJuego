class_name Josefa
extends SpriteMundo
## Josefa: caminar, correr, saltar, agacharse, arrastrarse, pegar, y apuntar la linterna y la pistola con la palanca.

signal disparo(origen: Vector2, angulo: float)
signal golpea(desde: float, dir: int, golpe: Dictionary) ## el puño o la patada llega: el juego dice si pegó con acierto()
signal lastimada
signal cayo

## Cuadros y cuadros por segundo de cada pose.
const ANIM := {"linterna": [6, 5.0], "lcamina": [12, 12.0], "lpcamina": [12, 12.0], "lmira": [6, 5.0], "lmcamina": [12, 14.0], "quieto": [6, 5.0], "camina": [12, 14.0], "corre": [16, 20.0], "guardia": [4, 6.0],
	"golpeado": [3, 10.0], "cae": [5, 8.0], "jab": [5, 18.0], "gancho": [6, 18.0], "patada": [7, 16.0], "tierrasin": [4, 12.0], "reptasin": [8, 9.0]}
const ANGULOS: Array[float] = [-0.45, -0.2, 0.0, 0.3, 0.6, 0.9, 1.2, 1.5]
const ANGULOS_AGACHADA: Array[float] = [-0.2, 0.0, 0.3, 0.6, 0.9, 1.2, 1.5]
const ANGULOS_TIERRA: Array[float] = [0.0, 0.18]
const PASA := 0.34 ## lo que tarda en tirarse al piso o levantarse

var ajustes: Ajustes
var sonido: Sonido
var partida: Partida
var px := 60.0 ## borde izquierdo de su cuadro de 46 px, en x del piso
var alto := 0.0
var vy := 0.0
var mirando := 1
var estado := "quieto"
var t := 0.0
var espera := 0.0
var inmune := 0.0
var apunta := false
var angulo := 0.0
var limites := Vector2(6, 426)
var quieta := false ## durante los diálogos
var lampara := Vector3.ZERO ## x, y (del piso) y ángulo del haz, ya espejado
var _pie := -1
var _abajo_t := 0.0
var _antes_abajo := false
var _antes_arriba := false
var _combo := -1
var _sigue := false
var _acerto := false
var _por_pegar := -1.0

func centro() -> float:
	return px + 22.0

func viva() -> bool:
	return estado != "cae"

func tirada() -> bool:
	return estado in ["tierra", "pecho", "repta", "levanta"] or (estado in ["apunta", "dispara"] and _pose == "tierra")

func con_pistola() -> bool:
	return partida.pistola and partida.armada

var _pose := "parada" ## cómo está apuntando: parada, agachada o tierra

func paso(dt: float, e: Dictionary) -> void:
	t += dt
	espera -= dt
	inmune = maxf(0.0, inmune - dt)
	if not viva():
		_dibuja()
		return
	var palanca: Vector2 = Vector2.ZERO if quieta else e.palanca
	var dir := signi(int(palanca.x > 0.25)) - signi(int(palanca.x < -0.25))
	var abajo := palanca.y > 0.5 and absf(palanca.x) < palanca.y * 0.9 # tolera que el pulgar se corra un poco de costado
	var toca_abajo := abajo and not _antes_abajo
	_antes_abajo = abajo
	var toca_arriba := palanca.y < -0.6 and not _antes_arriba # la palanca para arriba también levanta del piso
	_antes_arriba = palanca.y < -0.6
	_abajo_t = _abajo_t + dt if abajo else 0.0
	if abajo:
		dir = 0
	var aire := alto > 0.0 or vy < 0.0
	if estado == "tierra" and t >= PASA:
		_pasa("pecho")
	if estado == "levanta" and t >= PASA:
		_pasa("quieto")
	if estado == "dispara" and t >= 0.25:
		_pasa({"parada": "quieto", "agachada": "agachado", "tierra": "pecho"}[_pose])
	var en_piso := estado in ["pecho", "repta"]
	_sigue_combo(dt, e, aire)
	var ocupada := estado in ["dispara", "tierra", "levanta", "ataque"] or (estado == "golpeado" and t < 0.5)
	# la palanca inclinada sube o baja el haz, caminando o apuntando
	var meta := 0.0
	if not abajo and palanca.length() > 0.35 and absf(palanca.y) > 0.2:
		meta = atan2(-palanca.y, maxf(0.05, absf(palanca.x)))
	var lista := ANGULOS_TIERRA if tirada() else ANGULOS_AGACHADA if estado == "agachado" or (apunta and _pose == "agachada") else ANGULOS
	if not apunta or palanca.length() > 0.3:
		angulo = lerpf(angulo, clampf(meta, lista[0], lista[-1]), minf(1.0, dt * 10.0))
	if quieta:
		apunta = false
		if estado == "apunta":
			_pasa("quieto")
	if apunta:
		if absf(palanca.x) > 0.2:
			mirando = signi(int(signf(palanca.x)))
		estado = "apunta"
		if not e.accion:
			apunta = false
			_tira()
	elif ocupada or quieta and not aire:
		if quieta and not ocupada and estado != "agachado" and not en_piso:
			estado = "quieto"
	elif con_pistola() and e.accion and espera <= 0.0 and not aire:
		if partida.balas > 0:
			apunta = true
			_pose = "tierra" if en_piso else "agachada" if abajo else "parada"
			sonido.toca_en("amartilla", centro())
		elif e.accion_toco:
			sonido.toca_en("vacia", centro())
			espera = 0.3
	elif not con_pistola() and e.accion_toco and not en_piso and espera <= 0.0:
		_pega(2 if aire else 0)
	elif en_piso:
		if e.salto or toca_abajo or toca_arriba:
			_pasa("levanta")
			sonido.toca_en("pisa", centro())
		elif dir != 0:
			mirando = dir
			if estado != "repta":
				_pasa("repta")
		else:
			estado = "pecho"
	elif e.salto and not aire:
		vy = -ajustes.salto
		_pasa("salta")
		sonido.toca_en("aire", centro())
	elif aire:
		estado = "salta"
	elif abajo:
		if _abajo_t > ajustes.para_tirarse:
			_pasa("tierra")
			sonido.toca_en("pisa", centro())
		else:
			estado = "agachado"
	elif dir != 0:
		mirando = dir
		estado = "corre" if absf(palanca.x) > 0.82 and absf(angulo) < 0.35 or e.corre else "camina"
	elif estado != "guardia" or t > 0.9:
		estado = "quieto"
	_mueve(dt, dir, aire)
	_dibuja()

func _pasa(a: String) -> void:
	estado = a
	t = 0.0

func _mueve(dt: float, dir: int, aire: bool) -> void:
	if dir != 0 and (estado in ["camina", "corre", "salta", "repta"] or (estado == "ataque" and aire)):
		mirando = dir
		px += dir * (ajustes.camina if estado == "camina" else ajustes.repta if estado == "repta" else ajustes.corre * (0.85 if aire else 1.0)) * dt
	if aire:
		vy += ajustes.gravedad * dt
		alto -= vy * dt
		if alto <= 0.0:
			alto = 0.0
			vy = 0.0
			sonido.toca_en("pisa", centro())
	px = clampf(px, limites.x, limites.y)
	_pisadas()

## Una pisada cada vez que apoya un pie en el dibujo: al empezar el ciclo y en la mitad.
func _pisadas() -> void:
	if estado not in ["camina", "corre"] or alto > 0.0:
		_pie = -1
		return
	var a: Array = ANIM["corre" if estado == "corre" else "lcamina" if con_pistola() else "camina"]
	var pie := int(t * a[1]) % int(a[0]) * 2 / int(a[0])
	if pie != _pie:
		_pie = pie
		sonido.toca_en("paso-" + estado, centro())

# ---------- golpes ----------

func _pega(i: int) -> void:
	if i > 0 and alto == 0.0:
		px += mirando * 4.0
	_combo = i
	_sigue = false
	_acerto = false
	_por_pegar = ajustes.combo[i].pega
	espera = 0.05
	_pasa("ataque")
	sonido.toca_en("aire", centro())

## Piña, gancho y patada se encadenan si el golpe anterior conectó y se vuelve a tocar (o se mantiene) ACCIÓN.
func _sigue_combo(dt: float, e: Dictionary, aire: bool) -> void:
	if estado != "ataque":
		_combo = -1
		return
	if t > 0.05 and (e.accion_toco or e.accion):
		_sigue = true
	if _por_pegar >= 0.0:
		_por_pegar -= dt
		if _por_pegar < 0.0:
			golpea.emit(centro(), mirando, ajustes.combo[_combo])
	if t >= ajustes.combo[_combo].dura:
		if _sigue and not aire and not quieta:
			_pega(_combo + 1 if _acerto and _combo < ajustes.combo.size() - 1 else 0)
		else:
			_pasa("salta" if aire else "guardia")

## Lo llama el juego cuando el golpe le dio a algo.
func acierto() -> void:
	_acerto = true

func _tira() -> void:
	partida.balas -= 1
	_pasa("dispara")
	espera = ajustes.espera_tiro
	sonido.toca_en("pistola", centro())
	get_tree().create_timer(0.38).timeout.connect(sonido.toca_en.bind("casquillo", centro()))
	disparo.emit(boca(), angulo)

func herir(danio: int, desde: float) -> void:
	if inmune > 0.0 or not viva():
		return
	partida.vida -= danio
	inmune = 1.1
	apunta = false
	_pasa("golpeado")
	px = clampf(px + signf(centro() - desde) * 10.0, limites.x, limites.y)
	sonido.toca_en("herida", centro())
	lastimada.emit()
	if partida.vida <= 0:
		alto = 0.0
		vy = 0.0
		estado = "cae"
		cayo.emit()

# ---------- qué cuadro va ----------

func _indice(lista: Array[float]) -> int:
	var mejor := 0
	for i in lista.size():
		if absf(lista[i] - angulo) < absf(lista[mejor] - angulo):
			mejor = i
	return mejor

func _clave_apunta() -> String:
	match _pose:
		"agachada": return "josefa_lagapunta%d" % _indice(ANGULOS_AGACHADA)
		"tierra": return "josefa_ptierrapunta%d" % _indice(ANGULOS_TIERRA)
	return "josefa_lapunta%d" % _indice(ANGULOS)

static func _cuadro(nombre: String, tiempo: float, repite := true) -> int:
	var a: Array = ANIM[nombre]
	var i := int(tiempo * a[1])
	return i % int(a[0]) if repite else mini(a[0] - 1, i)

## Una pose sin pistola: con la barreta si la tiene, y si no, con la linterna sola.
func _suelta(nombre: String, repite := true) -> String:
	var k := "%s_%d" % [nombre, _cuadro(nombre, t, repite)]
	return ("josefab_" if partida.barreta and Datos.cuadros.josefa.has("josefab_" + k) else "josefal_") + k

func clave() -> String:
	var mira := absf(angulo) > 0.15
	match estado:
		"cae": return _suelta("cae", false)
		"golpeado", "corre", "guardia": return _suelta(estado) if estado != "guardia" or not con_pistola() else "josefa_linterna_%d" % _cuadro("linterna", t)
		"ataque": return _suelta(ajustes.combo[_combo].pose, false)
		"tierra": return _suelta("tierrasin", false)
		"levanta": return "josefal_tierrasin_%d" % maxi(0, 3 - _cuadro("tierrasin", t, false))
		"pecho": return "josefal_pecho_0"
		"repta": return _suelta("reptasin")
		"agachado": return "josefa_lagapunta%d_0" % _indice(ANGULOS_AGACHADA) if con_pistola() else "josefal_agachado_0"
		"salta": return "josefal_salta_%d" % (1 if t < 0.08 else 2 if vy < -60.0 else 3 if vy < 60.0 else 4)
		"apunta": return _clave_apunta() + "_0"
		"dispara": return _clave_apunta() + ("_1" if t < 0.08 else "_0")
		"camina":
			if mira:
				return ("josefa_lpcamina%d_%d" % [_indice(ANGULOS), _cuadro("lpcamina", t)]) if con_pistola() else "josefa_lmcamina%d_%d" % [_indice(ANGULOS), _cuadro("lmcamina", t)]
			return "josefa_lcamina_%d" % _cuadro("lcamina", t) if con_pistola() else _suelta("camina")
	if mira:
		return ("josefa_lapunta%d_0" % _indice(ANGULOS)) if con_pistola() else "josefa_lmira%d_%d" % [_indice(ANGULOS), _cuadro("lmira", t)]
	return "josefa_linterna_%d" % _cuadro("linterna", t) if con_pistola() else _suelta("quieto")

func _esquina_de(k: String) -> Vector2:
	var c: Array = Datos.cuadros.josefa[k]
	return Vector2(px - (c[2] - 46.0) / 2.0, Datos.PISO - 50.0 - (c[3] - 52.0) - alto)

func boca() -> Vector2:
	var k := _clave_apunta()
	var e := _esquina_de(k + "_0")
	var m: Array = Datos.cuadros.boca[k]
	var w: float = Datos.cuadros.josefa[k + "_0"][2]
	return e + Vector2(w - m[0] if mirando < 0 else m[0], m[1])

func _dibuja() -> void:
	var k := clave()
	var e := _esquina_de(k)
	if estado == "dispara" and t < 0.1:
		e.x -= mirando
	poner(k, e.x, e.y, mirando < 0)
	visible = not (inmune > 0.0 and int(inmune * 20.0) % 2 == 1 and estado != "golpeado" and viva())
	var c: Array = Datos.cuadros.josefa[k]
	var l: Variant = Datos.cuadros.lamp.get(k)
	if l:
		var a: float = l[2]
		lampara = Vector3(esquina.x + (c[2] - 1.0 - l[0] if mirando < 0 else l[0]), esquina.y + l[1], PI - a if mirando < 0 else a)
	else: # cuerpo a tierra con la pistola: la linterna va pegada al caño
		lampara = Vector3(centro() + mirando * 16.0, Datos.PISO - 10.0 - alto, PI - angulo if mirando < 0 else angulo)

func reiniciar(x: float) -> void:
	px = x
	inmune = 1.0
	alto = 0.0
	vy = 0.0
	apunta = false
	_combo = -1
	_pasa("quieto")
