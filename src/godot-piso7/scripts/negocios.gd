class_name Negocios
extends Node3D
## Los negocios de la calle del Cap. 5 a los que se puede entrar (calle.gd): qué hay para agarrar, quién quedó adentro y lo raro de cada
## uno, que nadie explica. Los modela herramientas/modelar_negocios.py; cada uno es una zona con su propio lugar en las x.
## Entrar no hace falta para terminar el capítulo.

const MORSA := 9032.0 ## el banco de la ferretería, donde se corta la escopeta
const DESDE := 6900.0 ## de acá para adelante, las x son de adentro
const CUARTOS := {"suelas": Vector2(7000, 7400), "tele": Vector2(7600, 8040), "kiosco": Vector2(8200, 8640), "ferre": Vector2(8800, 9220), "foto": Vector2(9400, 9820), "super": Vector2(10000, 10660)}
const PUERTAS := {"suelas": [-335.0, "SUELAS"], "ferre": [-125.0, "FERRETERÍA"], "kiosco": [1790.0, "KIOSCO"], "tele": [4340.0, "AUDIO TV"], "foto": [4506.0, "FOTO"], "super": [6246.0, "SÚPER EXPRESS"]}
const SALIDA := 46.0 ## de la pared a la puerta, por dentro
const RELOJ := 7296.0 ## el que anda
const TELE := 7838.0
## Las luces: [x, a qué altura, a cuánto del fondo, alcance, color].
const LUCES := {
	"suelas": [[7200.0, 34.0, 30.0, 210.0, Vector3(2.5, 1.6, 0.7)], [7046.0, 50.0, 40.0, 110.0, Vector3(0.3, 0.42, 0.8)]],
	"tele": [[7646.0, 50.0, 40.0, 120.0, Vector3(0.3, 0.42, 0.8)]],
	"kiosco": [[8340.0, 96.0, 0.0, 230.0, Vector3(1.9, 1.75, 1.4)], [8460.0, 36.0, 34.0, 150.0, Vector3(1.2, 1.5, 1.4)]],
	"ferre": [[9006.0, 34.0, 30.0, 220.0, Vector3(2.5, 1.55, 0.68)], [8846.0, 50.0, 40.0, 110.0, Vector3(0.3, 0.42, 0.8)]],
	"foto": [[9582.0, 34.0, 30.0, 190.0, Vector3(2.3, 1.5, 0.75)], [9742.0, 92.0, 30.0, 170.0, Vector3(3.0, 0.32, 0.22)]],
	"super": [[10140.0, 92.0, -16.0, 260.0, Vector3(1.7, 1.9, 1.7)], [10370.0, 92.0, -16.0, 260.0, Vector3(1.7, 1.9, 1.7)], [10610.0, 92.0, -16.0, 240.0, Vector3(1.6, 1.8, 1.7)]]}
const TECHO := 72.0
const OJO := 36.0 ## cuánto baja la cámara: se ve el techo y entra el piso

var c: Calle
var j: Juego
var _ultimo := "suelas"
var _tele: ShaderMaterial
var _mira_tele := 0.0 ## hace cuánto está quieto adelante del televisor
var _sierra := 0.0 ## cuánto falta para la próxima pasada
var _nieve := 0.0
var _grunio := false
var _segundo := -1

func armar(calle: Calle) -> void:
	c = calle
	j = calle.j
	name = "Negocios"
	c.add_child(self)
	c._pone_malla("negocios", Piso.trae("negocios"), self)
	_tele = ShaderMaterial.new()
	_tele.shader = load("res://shaders/tele.gdshader")
	_tele.set_shader_parameter("uDibujos", load("res://arte/tele-cap5.png"))
	c.materiales.append(_tele)
	var n := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(36, 28)
	n.name = "Pantalla"
	n.mesh = q
	n.material_override = _tele
	n.position = Datos.p3(TELE, Datos.PISO - 38.0, 51.4)
	add_child(n)
	c._uno("suelero", "marido", 7330, "negocios", -1, 60.0, "suelas", Vector2(7010, 7390))
	c._uno("cliente", "poseido", 7930, "negocios", -1, 64.0, "tele", Vector2(7610, 8030)) # mira la tele
	c._uno("ferretero", "gordo", 9130, "negocios", 1, 130.0, "ferre", Vector2(8810, 9210))
	c._uno("ferretera", "mujer", 9030, "negocios", -1, 110.0, "ferre", Vector2(8810, 9210))
	c._uno("cajera", "mujer", 10196, "negocios", 1, 70.0, "super", Vector2(10010, 10650))
	c._uno("repositor", "gordo", 10420, "negocios", 1, 110.0, "super", Vector2(10010, 10650))

func acomodar() -> void:
	c._larga("negocios", false)
	_mira_tele = 0.0
	_nieve = 0.0
	_grunio = false

func _hecho(que: String) -> bool:
	return j.partida.hecho.get(que, false)

func cuarto() -> Vector2:
	return CUARTOS[j.zona]

func camara() -> Vector2:
	var p := cuarto()
	var falta := maxf(0.0, j.ancho - (p.y - p.x)) / 2.0 # el kiosco es más angosto que la pantalla
	return p + Vector2(-falta, falta)

func puerta() -> float:
	return PUERTAS[_ultimo][0]

func es(tipo: String) -> bool:
	return CUARTOS.has(tipo.get_slice("-", 0))

func se_ve(tipo: String) -> bool:
	return tipo.get_slice("-", 0) == j.zona

func musica() -> String:
	return "" if j.zona in ["suelas", "tele"] else "miedo"

# ---------- entrar y salir ----------

func puertas() -> Array:
	return PUERTAS.keys().map(func(k: String) -> Array: return [PUERTAS[k][0], PUERTAS[k][1], _entra.bind(k)])

func _entra(cual: String) -> void:
	_ultimo = cual
	j.cambiar_zona(cual, CUARTOS[cual].x + SALIDA + 10.0, 1, _al_cambiar)

func _sale() -> void:
	j.cambiar_zona("piso", puerta(), 1, _al_cambiar)

func _al_cambiar() -> void:
	_mira_tele = 0.0
	_grunio = false
	j.espe.venir()
	j.perro.venir()
	j.sonido.musica(c.musica())

# ---------- lo que hay ----------

func lugares() -> Array:
	var l := [[cuarto().x + SALIDA, "SALIR", _sale]]
	match j.zona:
		"suelas": l += [_cosa(7180, "MOSTRADOR", "c5RelojCartuchos", _cartuchos), [RELOJ, "RELOJ", c._di("c5RelojAnda")]]
		"ferre":
			l += [_cosa(8972, "TABLERO", "c5Barreta", func() -> void: j.partida.barreta = true), _cosa(9110, "CAJONES", "c5Cajones", func() -> void: j.partida.botiquines += 1)]
			if j.partida.escopeta:
				l.append([MORSA, "MORSA", _morsa])
		"kiosco": l += [_cosa(8306, "GOLOSINAS", "c5Alfajores", _come), [8356.0, "DIARIO", _lee], _cosa(8442, "HELADERA", "c5Botella", _come)]
		"tele": l += [_cosa(7770, "CAJA", "c5Caja", _cartuchos), [TELE, "TELE", c._di("c5TeleNada" if _hecho("c5TeleNada") else "c5Tele")]]
		"foto": l += [_cosa(9540, "MOSTRADOR", "c5FotoCargador", func() -> void: j.partida.balas_fal += j.ajustes.negocio_balas), [9752.0, "FOTOS", _foto]]
		"super": l += [_cosa(10258, "CAJA 3", "c5SuperTicket", func() -> void: j.sonido.toca("papel")), _cosa(10325, "GÓNDOLA", "c5SuperLatas", _come), _cosa(10400, "LIMPIEZA", "c5SuperVendas", func() -> void: j.partida.botiquines += 1), [10538.0, "HELADERAS", c._di("c5SuperAgua")], _cosa(10631, "DEPÓSITO", "c5SuperDeposito", _cartuchos)]
	return l

# ---------- la escopeta recortada (pedido de Cris, 2026-12-26) ----------

## No tiene vuelta atrás, así que pregunta. Hace falta la escopeta; la sierra está en el banco.
func _morsa() -> void:
	if j.partida.recortada:
		j.hud.decir("c5MorsaYa")
		return
	j.hud.decir("c5Morsa", func() -> void: j.hud.elegir([["Cortarla", _corta], ["Dejarla", func() -> void: pass]]))

## Se arrima al banco y corta. Si lo agarran o le pegan en el medio, queda sin cortar y puede volver a empezar.
func _corta() -> void:
	j.josefa.px = MORSA - 22.0
	_sierra = 0.0
	j.josefa.hacer("rec_corta", j.ajustes.recortada_corta, _cortada, 1)

func _cortada() -> void:
	j.partida.recortada = true
	j.partida.con_fal = false
	j.partida.con_escopeta = j.partida.cartuchos > 0
	j.sonido.toca("amartilla")
	j.hud.decir("c5Recortada", func() -> void: j.hud.avisar("ESCOPETA RECORTADA"))
	j.guardar_cap5(c.numero)

func _suena_la_sierra(dt: float) -> void:
	if j.josefa.estado != "hace" or j.josefa._obra != "rec_corta":
		return
	_sierra -= dt
	if _sierra <= 0.0:
		_sierra += 0.667
		j.sonido.toca_en("sierra-corta", j.josefa.centro())

## Lo que queda por agarrar en cada uno: [x, clave].
const HAY := {"suelas": [[7180.0, "c5RelojCartuchos"]], "ferre": [[8972.0, "c5Barreta"], [9110.0, "c5Cajones"]], "kiosco": [[8306.0, "c5Alfajores"], [8442.0, "c5Botella"]], "tele": [[7770.0, "c5Caja"]], "foto": [[9540.0, "c5FotoCargador"]], "super": [[10325.0, "c5SuperLatas"], [10400.0, "c5SuperVendas"], [10631.0, "c5SuperDeposito"]]}

## Lo que muestra el perro: adentro, las cosas; desde la calle, las puertas de los que todavía tienen algo.
func tesoros() -> Array:
	var falta := func(k: String) -> Array: return HAY[k].filter(func(q: Array) -> bool: return not _hecho(q[1]))
	if j.zona != "piso":
		return falta.call(j.zona).map(func(q: Array) -> Dictionary: return {"x": q[0], "clave": q[1], "como": "mira"})
	return HAY.keys().filter(func(k: String) -> bool: return not falta.call(k).is_empty()).map(func(k: String) -> Dictionary: return {"x": PUERTAS[k][0], "clave": "puerta-" + k, "como": "mira"})

## Algo que se agarra una sola vez. Después no queda nada.
func _cosa(x: float, cartel: String, clave: String, da: Callable) -> Array:
	return [x, cartel, func() -> void:
		c._una_vez(clave, clave, "c5Vacio", da)
		j.guardar_cap5(c.numero)]

func _cartuchos() -> void:
	j.partida.cartuchos += j.ajustes.negocio_cartuchos

func _come() -> void:
	j.curar(j.ajustes.negocio_comida)

func _lee() -> void:
	j.sonido.toca("papel")
	j.hud.decir("c5Diario")

func _foto() -> void:
	j.sonido.toca("papel")
	j.hud.mostrar_foto(c._di("c5Fotos"), "foto-manana")

# ---------- lo raro ----------

func paso(dt: float) -> void:
	_suena_la_sierra(dt)
	if j.zona == "tele":
		_la_tele(dt)
	elif j.zona == "suelas" and int(j.tiempo) != _segundo: # un solo reloj hace ruido
		_segundo = int(j.tiempo)
		j.sonido.toca_en("tictac", RELOJ, clampf(1.1 - absf(j.josefa.centro() - RELOJ) / 300.0, 0.15, 1.0))

## El que anda va para atrás, desde las 2:47.
func mover(grupos: Array[Dictionary]) -> void:
	if j.zona != "suelas":
		return
	var s := floorf(j.tiempo)
	var minutos := 167.0 - s / 6.0 # más rápido que uno de verdad: que se note
	for g in grupos:
		var n: Node3D = g.nodo
		match g.tipo:
			"suelas-hora": n.rotation.z = -minutos / 720.0 * TAU
			"suelas-min": n.rotation.z = -minutos / 60.0 * TAU
			"suelas-seg": n.rotation.z = s / 60.0 * TAU
			"suelas-pendulo": n.rotation.z = 0.16 * sin(j.tiempo * PI)

## Muestra a Tomero de espaldas, y a nadie más. Si se queda quieto mirando, en la imagen alguien se le acerca. Si se mueve, no hay nadie.
func _la_tele(dt: float) -> void:
	var x := j.josefa.centro()
	var apagada := _hecho("c5TeleNada")
	var anda: bool = j.josefa.estado in ["camina", "corre"]
	if not apagada and not anda and absf(x - TELE) < 46.0 and not j.josefa.quieta:
		_mira_tele += dt
	elif _mira_tele > 0.0:
		if _mira_tele > 3.0:
			_nieve = 1.0
		_mira_tele = 0.0
		_grunio = false
	_nieve = move_toward(_nieve, 0.0, dt * 1.6)
	var cerca := clampf((_mira_tele - 3.0) / 6.0, 0.0, 1.0)
	if cerca > 0.0 and not _grunio:
		_grunio = true
		if j.partida.perro:
			j.sonido.toca_en("perro-grune", j.perro.x, 0.9)
	if cerca >= 1.0:
		j.partida.hecho.c5TeleNada = true
		apagada = true
		j.sacudir(0.25)
		j.sonido.toca("hueco")
		j.guardar_cap5(c.numero)
	if not apagada:
		j.sonido.sigue("estatica", TELE, 0.1 + 0.5 * _nieve)
	_tele.set_shader_parameter("uX", clampf(23.0 + (x - TELE) * 0.12, 12.0, 34.0))
	_tele.set_shader_parameter("uPaso", 1.0 + float(int(j.tiempo * 6.0) % 2) if anda else 0.0)
	_tele.set_shader_parameter("uCuero", 1.0 if j.partida.campera else 0.0)
	_tele.set_shader_parameter("uCerca", floorf(cerca * 5.0) / 5.0) # de a saltos, como si faltaran cuadros
	_tele.set_shader_parameter("uNieve", _nieve)
	_tele.set_shader_parameter("uPrende", 0.0 if apagada else 1.0)

# ---------- la luz ----------

func luces(pone: Callable) -> void:
	for l: Array in LUCES[j.zona]:
		pone.call(Vector3(l[0], Datos.PISO - l[1], l[2]), l[3], (l[4] as Vector3) * (0.94 + 0.06 * sin(j.tiempo * 8.0 + float(l[0]))), 0.5)
	if j.zona == "tele" and not _hecho("c5TeleNada"):
		pone.call(Vector3(TELE, Datos.PISO - 38.0, 24), 230.0, Vector3(1.5, 2.1, 2.7) * (0.85 + 0.12 * sin(j.tiempo * 21.0) * sin(j.tiempo * 5.3) + 0.5 * _nieve), 0.7)

func luz() -> Dictionary:
	return {"TECHO": TECHO, "uBruma": j.ajustes.neblina_adentro, "uNieC": Vector3(0.06, 0.08, 0.12), "uAmb": {"foto": Vector3(0.17, 0.13, 0.15), "tele": Vector3(0.12, 0.16, 0.21), "super": Vector3(0.2, 0.21, 0.2)}.get(j.zona, Vector3(0.185, 0.165, 0.155)), "uNiebla": Vector4(0.0006, 60.0, 46.0, 0.0002)}
