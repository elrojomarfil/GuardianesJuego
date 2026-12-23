class_name Josefa
extends SpriteMundo
## Josefa: caminar, correr, saltar, agacharse, apuntar la linterna y la pistola con la palanca.

signal disparo(origen: Vector2, angulo: float)
signal lastimada
signal cayo

const ANIM := {"linterna": [6, 5.0], "lcamina": [12, 12.0], "lpcamina": [12, 12.0], "corre": [16, 20.0], "golpeado": [3, 10.0], "cae": [5, 8.0]}
const ANGULOS: Array[float] = [-0.45, -0.2, 0.0, 0.3, 0.6, 0.9, 1.2, 1.5]
const ANGULOS_AGACHADA: Array[float] = [-0.2, 0.0, 0.3, 0.6, 0.9, 1.2, 1.5]

var ajustes: Ajustes
var sonido: Sonido
var px := 60.0 ## borde izquierdo de su cuadro de 46 px, en x del piso
var alto := 0.0
var vy := 0.0
var mirando := 1
var vida := 6
var balas := 15
var estado := "quieto"
var t := 0.0
var espera := 0.0
var inmune := 0.0
var apunta := false
var angulo := 0.0
var limites := Vector2(6, 426)
var quieta := false ## durante los diálogos
var lampara := Vector3.ZERO ## x, y (del piso) y ángulo del haz, ya espejado
var _paso := 0.0

func centro() -> float:
	return px + 22.0

func viva() -> bool:
	return estado != "cae"

func paso(dt: float, e: Dictionary) -> void:
	t += dt
	espera -= dt
	inmune = maxf(0.0, inmune - dt)
	if not viva():
		_dibuja()
		return
	var palanca: Vector2 = Vector2.ZERO if quieta else e.palanca
	var dir := signi(int(palanca.x > 0.25)) - signi(int(palanca.x < -0.25))
	var abajo := palanca.y > 0.55 and absf(palanca.x) < 0.55
	if abajo:
		dir = 0
	var aire := alto > 0.0 or vy < 0.0
	var ocupada := (estado == "dispara" and t < 0.25) or (estado == "golpeado" and t < 0.5)
	# la palanca inclinada sube o baja el haz, caminando o apuntando
	var meta := 0.0
	if not abajo and palanca.length() > 0.35 and absf(palanca.y) > 0.2:
		meta = atan2(-palanca.y, maxf(0.05, absf(palanca.x)))
	var lista := ANGULOS_AGACHADA if estado == "agachado" else ANGULOS
	if not apunta or palanca.length() > 0.3:
		angulo = lerpf(angulo, clampf(meta, lista[0], lista[-1]), minf(1.0, dt * 10.0))
	if quieta:
		apunta = false
	if apunta:
		if absf(palanca.x) > 0.2:
			mirando = signi(int(signf(palanca.x)))
		estado = "apunta"
		if not e.accion:
			apunta = false
			_tira()
	elif not ocupada and e.accion and espera <= 0.0 and not aire and not quieta:
		if balas > 0:
			apunta = true
			sonido.toca("amartilla", 0.6)
		elif e.accion_toco:
			sonido.toca("vacia")
			espera = 0.3
	elif not ocupada:
		if e.salto and not aire and not quieta:
			vy = -ajustes.salto
			estado = "salta"
			t = 0.0
			sonido.toca("aire")
		elif aire:
			estado = "salta"
		elif abajo:
			estado = "agachado"
		elif dir != 0:
			mirando = dir
			var nuevo := "corre" if absf(palanca.x) > 0.82 and absf(angulo) < 0.35 or e.corre else "camina"
			if nuevo != estado:
				estado = nuevo
		else:
			estado = "quieto"
	if dir != 0 and estado in ["camina", "corre", "salta"]:
		mirando = dir
		px += dir * (ajustes.camina if estado == "camina" else ajustes.corre * (0.85 if aire else 1.0)) * dt
		_paso -= dt
		if _paso <= 0.0 and not aire:
			_paso = 0.42 if estado == "camina" else 0.26
			sonido.pedazo("pasos-casa", 0.28, 0.55, randf_range(0.95, 1.05))
	if aire:
		vy += ajustes.gravedad * dt
		alto -= vy * dt
		if alto <= 0.0:
			alto = 0.0
			vy = 0.0
			sonido.pedazo("pasos-casa", 0.28, 0.8, 0.85)
	px = clampf(px, limites.x, limites.y)
	_dibuja()

func _tira() -> void:
	balas -= 1
	estado = "dispara"
	t = 0.0
	espera = ajustes.espera_tiro
	sonido.toca("pistola")
	get_tree().create_timer(0.38).timeout.connect(sonido.toca.bind("casquillo", 0.35))
	disparo.emit(boca(), angulo)

func herir(danio: int, desde: float) -> void:
	if inmune > 0.0 or not viva():
		return
	vida -= danio
	inmune = 1.1
	apunta = false
	estado = "golpeado"
	t = 0.0
	px = clampf(px + signf(centro() - desde) * 10.0, limites.x, limites.y)
	sonido.toca("herida")
	lastimada.emit()
	if vida <= 0:
		estado = "cae"
		cayo.emit()

func _indice(lista: Array[float]) -> int:
	var mejor := 0
	for i in lista.size():
		if absf(lista[i] - angulo) < absf(lista[mejor] - angulo):
			mejor = i
	return mejor

func _clave_apunta() -> String:
	return "josefa_lagapunta%d" % _indice(ANGULOS_AGACHADA) if estado == "agachado" else "josefa_lapunta%d" % _indice(ANGULOS)

static func _cuadro(nombre: String, tiempo: float, repite := true) -> int:
	var a: Array = ANIM[nombre]
	var i := int(tiempo * a[1])
	return i % int(a[0]) if repite else mini(a[0] - 1, i)

func clave() -> String:
	match estado:
		"cae": return "josefal_cae_%d" % _cuadro("cae", t, false)
		"golpeado": return "josefal_golpeado_%d" % _cuadro("golpeado", t)
		"corre": return "josefal_corre_%d" % _cuadro("corre", t)
		"agachado": return "josefa_lagapunta%d_0" % _indice(ANGULOS_AGACHADA)
		"salta": return "josefal_salta_%d" % (1 if t < 0.08 else 2 if vy < -60.0 else 3 if vy < 60.0 else 4)
		"apunta": return _clave_apunta() + "_0"
		"dispara": return _clave_apunta() + ("_1" if t < 0.08 else "_0")
		"camina": return "josefa_lpcamina%d_%d" % [_indice(ANGULOS), _cuadro("lpcamina", t)] if absf(angulo) > 0.15 else "josefa_lcamina_%d" % _cuadro("lcamina", t)
	return "josefa_lapunta%d_0" % _indice(ANGULOS) if absf(angulo) > 0.15 else "josefa_linterna_%d" % _cuadro("linterna", t)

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
	else:
		lampara = Vector3(centro() + mirando * 16.0, Datos.PISO - 10.0 - alto, PI - angulo if mirando < 0 else angulo)

func reiniciar(x: float) -> void:
	px = x
	vida = ajustes.vida
	balas = maxi(balas, 10)
	estado = "quieto"
	inmune = 1.0
	alto = 0.0
	vy = 0.0
	apunta = false
