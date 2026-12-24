class_name Campamento
extends Cap5
## Cap. 5, primera parte: el campamento médico en la cancha del Gambarte. Tomero ayuda a levantarlo, entra a la carpa de los enfermos, y esa
## noche los tapados se levantan. Lo modela herramientas/modelar_cap5.py. De 0 a 9 en partida.c5:
## 0 llega, 1 lleva la lona, 2 va por la camilla, 3 la lleva, 4 la dejó, 5 habló con la médica, 6 el brote, 7 afuera, 8 al auto, 9 ya tiene el fusil.

const ARMAZON := 520.0
const CAMILLA := 800.0
const PUERTA := 1166.0 ## la de la carpa grande
const ADENTRO := 2748.0
const FRASCOS := 3032.0
const BEBEDERO := 2889.0
const AUTO := 2140.0
const TAPADOS := [3196.0, 3320.0, 3420.0]
const LEVANTA := [1.9, 6.4, 10.6] ## a los cuántos segundos se levanta cada uno
const LAMPARAS := [2800.0, 2980.0, 3170.0, 3370.0]
const FAROLES := [60, 170, 330, 470, 600, 760, 960, 1110, 1250, 1460, 1620, 1720, 1880, 2090]

var voluntaria: Gente
var medica: Gente
var chofer: Gente
var pibe: Gente
var carga: Gente ## lo que llevan entre los dos
var en_el_piso: Gente ## la camilla, antes de levantarla
var avioneta := Avioneta.new()
var _tapados: Array[Gente] = []
var _sabanas: Array[Gente] = []
var _de_paso: Array[Gente] = [] ## los que trabajan de fondo
var _alba := 0.42 ## qué hora es: 0.42 el atardecer, 0 la noche
var _espera := 0.0
var _apagon := 0.0
var _brote_t := 0.0

func _init() -> void:
	numero = CAMPAMENTO

func exterior() -> bool:
	return j == null or j.zona == "piso"

func camara() -> Vector2:
	return Vector2(-60, 2480) if j.zona == "piso" else Vector2(2700, 3480)

func paredes() -> Vector2:
	return Vector2(-400, 2600) if j.zona == "piso" else Vector2(2700, 3480)

func limites() -> Vector2:
	if j.zona == "carpa":
		return Vector2(2712, 3410)
	return Vector2(20, 2060)

func _puebla() -> void:
	_pone_cielo()
	avioneta.armar(j)
	add_child(avioneta)
	materiales.append_array(avioneta.materiales)
	avioneta.poner(60, Datos.PISO, 92)
	avioneta.luna = Vector3(60, 50, -34)
	for x: float in [3088.0, 2935.0]:
		_cosa("catre", x, 24.0, "carpa")
	_cosa("enfermo0", 3088.0, 23.6, "carpa")
	_cosa("enfermo_tose", 2935.0, 23.6, "carpa").haciendo = ""
	for x: float in TAPADOS:
		_cosa("catre", x, 24.0, "carpa")
		_sabanas.append(_cosa("sabana_sola", x, 23.0, "carpa"))
		_tapados.append(_cosa("tapado", x, 23.0, "carpa"))
	_cosa("catre", 1480, 40.0)
	_cosa("enfermo1", 1480, 39.6)
	_cosa("catre", 1716, 44.0)
	_cosa("enfermo2", 1716, 43.6)
	for q: Array in [["doctor", 1440.0, 30.0, 1430.0, 1560.0], ["chofer", 700.0, 100.0, 660.0, 900.0], ["pibe", 1650.0, 58.0, 1600.0, 1980.0], ["doctor", 420.0, 96.0, 330.0, 640.0]]:
		var g := _alguien(q[0], q[1], 1, q[2])
		g.set_meta("ronda", Vector2(q[3], q[4]))
		_de_paso.append(g)
	voluntaria = _alguien("voluntaria", 262, -1, 0.0, "VOLUNTARIA")
	medica = _alguien("medica", 3124, -1, 0.0, "MÉDICA", "carpa")
	chofer = _alguien("chofer", 2010, -1, 0.0, "CHOFER")
	pibe = _alguien("pibe", 2092, -1, 8.0, "PIBE")
	en_el_piso = _cosa("carga_camilla", CAMILLA + 14.0)
	carga = _cosa("carga_lona", 0)
	for i in 3:
		_uno("adentro%d" % i, ["poseido", "mujer", "gordo"][i], TAPADOS[i], "carpa%d" % i, -1, 900.0, "carpa", Vector2(2720, 3440))
	for q: Array in [["poseido", 860], ["mujer", 1420], ["poseido", 1560], ["gordo", 640], ["mujer", 1800]]:
		_uno("afuera%d" % enemigos.size(), q[0], q[1], "afuera", 1 if q[1] < PUERTA else -1, 900.0, "piso", Vector2(20, 2060))
	for i in 4:
		_uno("ruido%d" % i, ["poseido", "mujer"][i % 2], 0, "ruido", 1, 900.0, "piso", Vector2(-60, 2400))

func se_ve(tipo: String) -> bool:
	match tipo:
		"carpa": return j.zona == "carpa"
		"armazon": return j.zona == "piso" and va_por < 2
		"lona": return j.zona == "piso" and va_por >= 2
	return j.zona == "piso"

func _acomoda() -> void:
	var n := va_por
	_alba = 0.42 if n < 3 else 0.3 if n < 5 else 0.0
	_espera = 0.0
	_apagon = 0.0
	_brote_t = 0.0
	avioneta.visible = true
	for g in _de_paso:
		g.visible = n < 6
		g.va((g.get_meta("ronda") as Vector2).y)
	voluntaria.visible = n < 5 or n >= 8
	voluntaria.planta_en([262.0, 0.0, CAMILLA + 52.0, 0.0, PUERTA + 40.0][n] if n < 5 else 2050.0, -1)
	if n in [1, 3]:
		_levanta("lona" if n == 1 else "camilla")
	else:
		carga.visible = false
	en_el_piso.visible = n < 3
	chofer.visible = n >= 8 or n < 5
	chofer.planta_en(2010, -1)
	pibe.visible = n >= 8
	pibe.planta_en(2096, -1)
	medica.visible = n < 6
	medica.x = 3124.0
	medica.cara = -1
	medica.hace("atiende")
	for i in 3:
		_tapados[i].visible = n < 6 or "carpa%d" % i not in _sueltas()
		_tapados[i].haciendo = ""
		_sabanas[i].visible = not _tapados[i].visible

func punto() -> Array:
	match va_por:
		0: return ["piso", 120.0, 1]
		1: return ["piso", 200.0, 1]
		2: return ["piso", ARMAZON, 1]
		3: return ["piso", CAMILLA - 20.0, 1]
		4: return ["piso", PUERTA - 60.0, 1]
		5, 6: return ["carpa", 2800.0, 1]
		7: return ["piso", PUERTA, 1]
	return ["piso", 1900.0, 1]

func musica() -> String:
	return "" if va_por == 5 else "ente" if va_por in [6, 7] else "camino"

## Empieza el capítulo.
func empezar() -> void:
	j.titulo_de_capitulo(5, "VOLUNTARIOS", _di("c5LlegaRadio" if j.historia().get("destino", "N") == "S" else "c5Llega"), false)

## De fondo en la portada: el campamento de noche.
func de_adorno() -> void:
	j.partida.c5 = 4
	acomodar()
	_alba = 0.12

# ---------- lo que llevan entre los dos ----------

func _levanta(que: String) -> void:
	j.tomero.lleva = que
	carga.quien = "carga_" + que
	carga.visible = true
	voluntaria.visible = true
	_lleva()

func _lleva() -> void:
	var t := j.tomero
	voluntaria._meta = INF
	voluntaria.x = t.centro() + 72.0
	voluntaria.cara = 1
	voluntaria.haciendo = "lleva" if t.estado == "camina" else "llevaq"
	voluntaria._t = t.t
	carga.x = t.centro() + 36.0
	carga.alto = 17.0 + (1.0 if t.estado == "camina" and fmod(t.t * 12.0, 6.0) < 3.0 else 0.0)

func _deja() -> void:
	j.tomero.lleva = ""
	carga.visible = false
	j.sonido.toca_en("lona", carga.x)

# ---------- la historia ----------

func _historia(dt: float) -> void:
	var meta := 0.42 if va_por < 2 else 0.34 if va_por == 2 else 0.22 if va_por < 5 else 0.0
	_alba = move_toward(_alba, meta, dt * 0.02)
	_apagon = maxf(0.0, _apagon - dt)
	avioneta.paso(dt)
	for g in _de_paso:
		if g.visible and not g.yendo():
			var r: Vector2 = g.get_meta("ronda")
			g.va(r.x if absf(g.x - r.y) < 2.0 else r.y)
	var x := j.josefa.centro()
	if va_por == 6 and j.josefa.viva():
		_se_van_levantando(dt)
	if j.josefa.quieta or not j.josefa.viva():
		return
	match va_por:
		0:
			if x > 206.0:
				j.hud.decir("c5Voluntaria", func() -> void:
					_levanta("lona")
					j.sonido.toca_en("lona", x)
					_sigue(1))
		1:
			_lleva()
			if x > ARMAZON - 36.0:
				_deja()
				_sigue(2)
				j.hud.decir("c5Lona", func() -> void: voluntaria.va(CAMILLA + 52.0, true))
		3:
			_lleva()
			if x > PUERTA - 92.0:
				_entran_la_camilla()
		5:
			_espera += dt
			if x < 2960.0 or _espera > 26.0:
				_brote()
		6:
			if _sueltas().size() >= 3 and not _quedan("carpa0") and not _quedan("carpa1") and not _quedan("carpa2") and _espera == 0.0:
				_espera = 1.0
				j.hud.avisar("SE OYEN GRITOS AFUERA")
				j.sonido.toca("grito-lejos")
		7:
			if not _quedan("afuera"):
				_sigue(8)
				j.sonido.musica("camino")
				for g: Gente in [voluntaria, chofer, pibe]:
					g.visible = true
				j.hud.avisar("TE HACEN SEÑAS DESDE EL AUTO")
		8:
			if x > 1960.0:
				_la_lista()
	if j.zona == "carpa" and va_por == 4 and x > 3074.0:
		medica.hace("quieto")
		medica.cara = 1
		j.hud.decir("c5Medica", func() -> void:
			medica.cara = -1
			_mostrar(TAPADOS[0], 1.6, _di("c5MedicaSigue"))
			_espera = 0.0
			_sigue(5)
			j.sonido.musica(""))

func _entran_la_camilla() -> void:
	j._negro_meta = 1.0
	j.luego(0.5, func() -> void:
		_deja()
		_sigue(4)
		voluntaria.planta_en(PUERTA + 40.0, -1)
		_alba = 0.26
		j._negro_meta = 0.0
		j.despues(0.6, _di("c5Llegan")))

## Se corta la luz un instante, y uno de los tapados se mueve. Nadie habla.
func _brote() -> void:
	_sigue(6)
	_espera = 0.0
	_apagon = 1.4
	j.sonido.toca("clic")
	_mira = TAPADOS[0]
	_brote_t = 0.0
	_tapados[0].hace("mueve")
	j.despues(3.4, func() -> void:
		_mira = INF
		j.sonido.musica("ente")
		medica.va(2720.0, true, func() -> void: medica.visible = false))

## Los tres se levantan de a uno. Si se retoma por la mitad, siguen los que faltaban.
func _se_van_levantando(dt: float) -> void:
	var antes := _brote_t
	_brote_t += dt
	for i in 3:
		if "carpa%d" % i in _sueltas():
			continue
		if antes < LEVANTA[i] - 1.7 and _brote_t >= LEVANTA[i] - 1.7:
			_tapados[i].hace("mueve")
		if antes < LEVANTA[i] and _brote_t >= LEVANTA[i]:
			_se_levanta(i)

func _se_levanta(i: int) -> void:
	j.sonido.toca_en("lona", TAPADOS[i])
	_tapados[i].hace("levanta", true, func() -> void:
		_tapados[i].visible = false
		_sabanas[i].visible = true
		var z: Poseido = _de("carpa%d" % i)[0]
		_larga("carpa%d" % i)
		z.hondo = 22.0)

func _la_lista() -> void:
	voluntaria.cara = -1
	chofer.hace("da")
	j.hud.decir("c5Lista", func() -> void:
		chofer.hace("quieto")
		var p := j.partida
		p.fal = true
		p.con_fal = true
		p.con_escopeta = false
		p.balas_fal = j.ajustes.fal_balas
		j.sonido.toca("agarra")
		_sigue(9)
		j.hud.tutorial("fal"))

func lugares() -> Array:
	if j.zona == "carpa":
		var l := [[BEBEDERO, "BEBEDERO", _di("c5NoTomar") if va_por < 6 else _nada], [FRASCOS, "FRASCOS", _di("c5Frascos") if va_por < 6 else _nada]]
		if va_por == 6:
			l.append([ADENTRO, "SALIR", _sale])
		return l
	match va_por:
		2: return [[CAMILLA - 24.0, "LEVANTAR", _agarra_la_camilla]] if not voluntaria.yendo() else []
		4: return [[PUERTA, "ENTRAR", func() -> void: j.cambiar_zona("carpa", ADENTRO + 14.0, 1)]]
		9: return [[2036.0, "SUBIR", func() -> void: j.va_a_cap5(CALLE, 10)]]
	return []

func _nada() -> void:
	pass

func _agarra_la_camilla() -> void:
	en_el_piso.visible = false
	j.hud.decir("c5Camilla", func() -> void:
		_levanta("camilla")
		_sigue(3))

func _sale() -> void:
	if _sueltas().size() < 3 or _quedan("carpa0") or _quedan("carpa1") or _quedan("carpa2"):
		j.hud.avisar("SI SALÍS, SALEN CON VOS")
		return
	j.cambiar_zona("piso", PUERTA, 1, func() -> void:
		_sueltas().append("afuera")
		_sigue(7)
		acomodar()
		_larga("afuera"))

# ---------- la luz ----------

func _prendido(i: int) -> float:
	return clampf(1.0 - _alba * 1.6, 0.25, 1.0) * (0.94 + 0.06 * sin(j.tiempo * 6.0 + i * 5.0))

func _de_adentro(i: int) -> float:
	return 0.0 if _apagon > 0.0 and sin(j.tiempo * 31.0) < 0.55 else 1.0 if va_por < 6 or i % 2 == 0 else 0.9 if sin(j.tiempo * 11.0 + i) * sin(j.tiempo * 4.3) < 0.4 else 0.15

func luces(pone: Callable) -> void:
	var medio := j.cam_x + j.ancho / 2.0
	if j.zona == "carpa":
		for i in LAMPARAS.size():
			if absf(LAMPARAS[i] - medio) < j.ancho / 2.0 + 150.0:
				pone.call(Vector3(LAMPARAS[i], 66, 4), 210.0, Vector3(2.3, 1.7, 0.95) * _de_adentro(i), 0.5)
		return
	for i in FAROLES.size():
		if absf(FAROLES[i] - medio) < j.ancho / 2.0 + 60.0:
			pone.call(Vector3(FAROLES[i], Datos.PISO - 88.0, 30), 150.0, Vector3(1.9, 1.35, 0.7) * _prendido(i), 0.3)

func luz() -> Dictionary:
	if j.zona == "carpa":
		return {"uRebote": j.ajustes.rebote * (0.95 * _de_adentro(1) + 0.1), "uAmb": Vector3(0.11, 0.1, 0.1), "uNiebla": Vector4.ZERO}
	return _luz_de_afuera(_alba, Vector3(60, 50, -34), Vector3(1.1, 0.8, 0.44) * _prendido(0), 106.0)
