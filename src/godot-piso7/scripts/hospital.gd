class_name Hospital
extends Cap5
## Cap. 5, tercera parte: el Hospital Central, a media luz. Hay que juntar los insumos (la guardia, la farmacia y el subsuelo) y al volver está
## Clara. Lo modela herramientas/modelar_cap5.py. En partida.c5: 20 entra, 21 habló con el médico, 22 aparece Clara, 23 se va con ella.

const SALIDA := 70.0
const MEDICO := 372.0
const ARMARIO := 723.0
const FARMACIA := 1010.0
const SUBSUELO := 1450.0
const ESTANTE := 1935.0
const HELADERA := 2955.0
const CAJONES := 2640.0
const ESCALERA_ARRIBA := 3140.0
const INSUMOS := ["c5Armario", "c5Estante", "c5Heladera"]
const FAROLES := {"piso": [[272.0, 34.0], [640.0, 14.0], [1100.0, 14.0], [1380.0, 14.0]], "farmacia": [[2136.0, 34.0]], "morgue": [[2790.0, 14.0], [3040.0, 14.0]]}
const PARTES := {"piso": Vector2(0, 1560), "farmacia": Vector2(1800, 2160), "morgue": Vector2(2400, 3240)}

var medico: Gente
var seguridad: Peleador
var enfermera: Gente
var clara: Gente ## antes de que vaya con él
var _escena := false
var _arriba := -1.0

func _init() -> void:
	numero = HOSPITAL

func camara() -> Vector2:
	var p: Vector2 = PARTES[j.zona]
	var falta := maxf(0.0, j.ancho - (p.y - p.x)) / 2.0 # la farmacia es más angosta que la pantalla: queda al medio
	return p + Vector2(-falta, falta)

func baja_ojo() -> float:
	return Negocios.OJO

func paredes() -> Vector2:
	return PARTES[j.zona]

func limites() -> Vector2:
	return (PARTES[j.zona] as Vector2) + Vector2(4, -58)

func topes() -> Array:
	return [10, 1550, 1810, 2150, 2410, 3230]

func _puebla() -> void:
	medico = _alguien("doctor", MEDICO, -1, 6.0, "MÉDICO")
	clara = _alguien("clara", 500, -1, 0.0, "CLARA")
	seguridad = _uno_que_pelea("guardia", 474, 1, false, 12.0)
	seguridad.entre = Vector2(420, 900)
	enfermera = _alguien("enfermera", 520, 1, 34.0)
	_de_ronda("enfermera", 130, 440, 30.0, "caja", false, Vector2(3, 8))
	_alguien("vecina", 196, 1, 26.0).hace("sentada")
	_alguien("vecino", 240, 1, 28.0).hace("sentado")
	_cosa("catre", 548, 40.0)
	_cosa("enfermo1", 548, 39.6)
	_uno("pasillo0", "poseido", 905, "pasillo", 1, 140.0, "piso", Vector2(560, 1540))
	_uno("pasillo1", "mujer", 1190, "pasillo", -1, 150.0, "piso", Vector2(560, 1540))
	_uno("farmacia", "gordo", 2080, "pasillo", 1, 110.0, "farmacia", Vector2(1810, 2150))
	_uno("sube0", "poseido", 1240, "sube", 1, 900.0, "piso", Vector2(560, 1540))
	_uno("sube1", "mujer", 1080, "sube", 1, 900.0, "piso", Vector2(560, 1540))
	for i in 3:
		_uno("ruido%d" % i, ["poseido", "mujer"][i % 2], 0, "ruido", 1, 900.0, "piso", Vector2(560, 1540))

func se_ve(tipo: String) -> bool:
	return j.zona == tipo

func _acomoda() -> void:
	_escena = false
	_arriba = -1.0
	seguridad.planta_en(474, 1)
	seguridad.en_guardia = true
	enfermera.planta_en(520, 1)
	enfermera.hace("atiende")
	medico.visible = va_por < 30
	medico.planta_en(MEDICO, -1)
	clara.visible = va_por == 22
	clara.planta_en(500, -1)
	_larga("pasillo", false)

func punto() -> Array:
	return ["piso", SALIDA + 16.0 if va_por < 22 else 640.0, 1 if va_por < 22 else -1]

func musica() -> String:
	return "hospital"

func ventana() -> Vector4:
	return Vector4.ZERO

func _tiene() -> int:
	return INSUMOS.filter(func(k: String) -> bool: return j.partida.hecho.get(k, false)).size()

func _historia(dt: float) -> void:
	if _arriba >= 0.0:
		_arriba -= dt
	if j.josefa.quieta or not j.josefa.viva() or _escena or j.zona != "piso":
		return
	var x := j.josefa.centro()
	match va_por:
		20:
			if x > 300.0:
				j.hud.decir("c5Medico")
				_sigue(21)
		21:
			if _tiene() == 3 and x < 840.0:
				_sigue(22)
				clara.visible = true
				medico.x = 456.0
				medico.cara = 1
				clara.planta_en(500, -1)
		22:
			if x < 585.0:
				_aparece_clara()

func _aparece_clara() -> void:
	_escena = true
	j.hud.decir("c5Clara", func() -> void:
		clara.cara = 1
		clara.hace("foto")
		j.hud.mostrar_foto(func() -> void:
			j.hud.decir("c5ClaraSigue", func() -> void:
				clara.visible = false
				j.partida.clara = true
				j.espe.venir(true)
				j.espe.x = clara.x
				medico.va(MEDICO)
				_escena = false
				_sigue(23)
				j.hud.avisar("CLARA VA CON VOS · CUIDALA"))))

func _saca(i: int) -> void:
	var k: String = INSUMOS[i]
	if j.partida.hecho.get(k, false):
		j.hud.decir("c5Vacio")
		return
	j.partida.hecho[k] = true
	j.sonido.toca("agarra")
	j.hud.decir(k)
	j.hud.avisar("INSUMOS · %d DE 3" % _tiene())
	j.guardar_cap5(numero)
	if i == 0:
		j.curar(j.ajustes.botiquin_cura)
	elif i == 1:
		j.partida.balas_fal += j.ajustes.fal_hospital

func tesoros() -> Array:
	var falta := func(i: int) -> bool: return va_por == 21 and not j.partida.hecho.get(INSUMOS[i], false)
	var l := []
	for q: Array in [["piso", ARMARIO, 0], ["piso", FARMACIA, 1], ["piso", SUBSUELO, 2], ["farmacia", ESTANTE, 1], ["morgue", HELADERA, 2]]:
		if q[0] == j.zona and falta.call(q[2]):
			l.append({"x": float(q[1]), "clave": "%s-%s" % [q[0], INSUMOS[q[2]]], "como": "mira"})
	return l

func lugares() -> Array:
	var ir := func(a: String, x: float, cara: int) -> Callable: return func() -> void: j.cambiar_zona(a, x, cara, _al_cambiar)
	match j.zona:
		"farmacia": return [[1846.0, "SALIR", ir.call("piso", FARMACIA, -1)], [ESTANTE, "ESTANTE", _saca.bind(1)]]
		"morgue": return [[2446.0, "SUBIR", ir.call("piso", SUBSUELO, -1)], [CAJONES, "MIRAR", func() -> void: j.sonido.toca("rejilla")], [HELADERA, "HELADERA", _saca.bind(2)], [ESCALERA_ARRIBA, "MIRAR", _mira_arriba]]
	return [[SALIDA, "SALIR", _sale], [400.0, "RELOJ", _di("c5Reloj")], [560.0, "CONSULTORIO", _cerrada], [ARMARIO, "ARMARIO", _saca.bind(0)], [790.0, "RAYOS X", _cerrada],
		[FARMACIA, "FARMACIA", ir.call("farmacia", 1850.0, 1)], [1230.0, "PUERTA", _cerrada], [SUBSUELO, "SUBSUELO", ir.call("morgue", 2450.0, 1)]] + ([[MEDICO, "HABLAR", _di("c5MedicoOtra")]] if va_por == 21 else [])

func _al_cambiar() -> void:
	j.espe.venir()
	j.perro.venir()
	j.sonido.musica("" if j.zona == "morgue" else musica())
	if j.zona == "piso" and _tiene() == 3 and va_por == 21:
		_larga("sube")

## Las marcas suben. Mira, y no dice nada.
func _mira_arriba() -> void:
	j.josefa.mirando = 1
	_arriba = 3.4
	j.sonido.toca("arrastre", 0.7)
	_mostrar(ESCALERA_ARRIBA + 60.0, 3.2)

func _sale() -> void:
	if va_por < 23:
		j.hud.decir("c5Falta")
		return
	j.va_a_cap5(CALLE, 30)

# ---------- la luz ----------

func luces(pone: Callable) -> void:
	_fogonazos(pone)
	var medio := j.cam_x + j.ancho / 2.0
	var l: Array = FAROLES[j.zona]
	for i in l.size():
		if absf(l[i][0] - medio) < j.ancho / 2.0 + 160.0:
			pone.call(Vector3(l[i][0], Datos.PISO - l[i][1], 40), 190.0, Vector3(2.4, 1.5, 0.66) * (0.9 + 0.1 * sin(j.tiempo * 8.0 + i * 4.0)) * (0.55 if _arriba > 0.0 else 1.0), 0.5)
	if j.zona == "morgue":
		pone.call(Vector3(HELADERA, Datos.PISO - 40.0, 40), 90.0, Vector3(0.5, 1.0, 0.95), 0.5)

func luz() -> Dictionary:
	return {"TECHO": Negocios.TECHO, "uBruma": j.ajustes.neblina_adentro, "uNieC": Vector3(0.05, 0.085, 0.11), "uAmb": Vector3(0.12, 0.135, 0.165) if j.zona != "morgue" else Vector3(0.08, 0.115, 0.115), "uNiebla": Vector4(0.0006, 60.0, 46.0, 0.0002)}
