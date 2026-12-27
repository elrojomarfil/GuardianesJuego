class_name Hospital
extends Cap5
## Cap. 5, tercera parte: el Hospital Central, a media luz. Adentro no hay zombies (pedido de Cris del 2026-12-27): asusta por lo que se oye, lo que se
## apaga y lo que se mueve solo. Hay que juntar los insumos: el armario, la farmacia (en primera persona: pieza.gd) y la otra, en el subsuelo, a la que
## se llega por la morgue. Al volver está Clara. Lo modela herramientas/modelar_cap5.py. En partida.c5: 20 entra, 21 habló con el médico, 22 aparece
## Clara, 23 se va con ella. visto.c5Abajo: ya le dijeron de la farmacia del subsuelo.

const SALIDA := 70.0
const MEDICO := 372.0
const ARMARIO := 723.0
const FARMACIA := 1010.0
const GOLPEAN := 1230.0 ## la puerta que golpean de adentro
const SUBSUELO := 1450.0
const MORGUE := 3186.0 ## su puerta, en el subsuelo
const PELEA := Vector2(3700, 4540) ## el piso despejado de la morgue
const ESTANTE := 5135.0
const HELADERA := 5265.0
const INSUMOS := ["c5Armario", "c5FarmaSuero", "c5FarmaVendas", "c5Estante", "c5Heladera"]
const FAROLES := {"piso": [[272.0, 34.0, 40.0], [640.0, 14.0, 40.0], [1100.0, 14.0, 40.0], [1380.0, 14.0, 40.0]], "subsuelo": [[2560.0, 14.0, 44.0], [3112.0, 14.0, 44.0]], "morgue": [[3702.0, 14.0, 100.0]], "farmacia2": [[5338.0, 34.0, 34.0]]}
const PARTES := {"piso": Vector2(0, 1560), "subsuelo": Vector2(2400, 3240), "morgue": Vector2(3600, 4640), "farmacia2": Vector2(5000, 5360)}
const JEFE := 4270.0 ## dónde está el Conglomerado
const DESPIERTA := 3860.0 ## y desde dónde lo ve a Tomero
const TECHO_MORGUE := 5.0
## Lo que se oye lejos, cada tanto: [qué, a qué volumen, a qué velocidad].
const LEJOS := [["arrastre", 0.16, 0.8], ["portazo", 0.14, 0.7], ["pasos-escalera", 0.2, 0.9], ["hueco", 0.25, 0.7], ["solloza", 0.12, 0.85], ["rejilla", 0.2, 0.7]]

var medico: Gente
var seguridad: Gente
var enfermera: Gente
var clara: Gente ## antes de que vaya con él
var figura: Gente ## la que está parada al fondo del pasillo, hasta que se apaga la luz
var jefe: Conglomerado ## en la morgue, hasta que se lo mata
var _escena := false
var _silla := 0.0 ## cuánto anduvo sola
var _oscuro := -1.0 ## hace cuánto se cortó la luz
var _falta := 9.0 ## hasta el próximo ruido lejano

func _init() -> void:
	numero = HOSPITAL

func camara() -> Vector2:
	var p: Vector2 = PARTES[j.zona]
	var falta := maxf(0.0, j.ancho - (p.y - p.x)) / 2.0 # la farmacia es más angosta que la pantalla: queda al medio
	return p + Vector2(-falta, falta)

func baja_ojo() -> float:
	return 6.0 if j.zona == "morgue" else Negocios.OJO

func paredes() -> Vector2:
	return PARTES[j.zona]

func limites() -> Vector2:
	var l := (PARTES[j.zona] as Vector2) + Vector2(4, -58)
	if j.zona == "morgue":
		l = Vector2(PELEA.x if jefe.activo else l.x, minf(l.y, jefe.tope() - 22.0))
	return l

func topes() -> Array:
	return [10, 1550, 2410, 3230, 3610, 4630, 5010, 5350]

func _puebla() -> void:
	medico = _alguien("doctor", MEDICO, -1, 6.0, "MÉDICO")
	clara = _alguien("clara", 500, -1, 0.0, "CLARA")
	seguridad = _alguien("guardia", 118, 1, 12.0)
	enfermera = _alguien("enfermera", 520, 1, 34.0)
	_de_ronda("enfermera", 130, 440, 30.0, "caja", false, Vector2(3, 8))
	_alguien("vecina", 196, 1, 26.0).hace("sentada")
	_alguien("vecino", 240, 1, 28.0).hace("sentado")
	_cosa("catre", 548, 40.0)
	_cosa("enfermo1", 548, 39.6)
	figura = _alguien("enfermera", 1392, 1, 34.0)
	jefe = Conglomerado.new()
	jefe.armar(self, "morgue", JEFE, PELEA)
	jefe.murio.connect(_cayo_el_jefe)

func se_ve(tipo: String) -> bool:
	return j.zona == ("piso" if tipo == "silla" else tipo)

func mover_puertas(dt: float) -> void:
	super(dt)
	for g in _grupos:
		if g.tipo == "silla":
			(g.nodo as Node3D).position.x = (g.pivote as Vector3).x - _silla

func _acomoda() -> void:
	_escena = false
	_oscuro = -1.0
	_falta = 9.0
	_silla = 130.0 if _paso_ya("c5Silla") else 0.0
	seguridad.planta_en(118, 1)
	enfermera.planta_en(520, 1)
	enfermera.hace("atiende")
	medico.visible = va_por < 30
	medico.planta_en(MEDICO, -1)
	clara.visible = va_por == 22
	clara.planta_en(500, -1)
	figura.planta_en(1392, 1)
	figura.visible = not _paso_ya("c5Figura")
	jefe.reinicia(_paso_ya("c5Jefe"))

func _paso_ya(que: String) -> bool:
	return j.partida.visto.get(que, false)

func punto() -> Array:
	if _paso_ya("c5Pelea2") and not _paso_ya("c5Jefe"): # vuelve a la puerta de la morgue
		return ["morgue", 3690.0, 1]
	return ["piso", SALIDA + 16.0 if va_por < 22 else 640.0, 1 if va_por < 22 else -1]

func musica() -> String:
	if j.zona == "morgue" and jefe.activo:
		return "horda"
	return "hospital" if j.zona in ["piso", "farmacia2"] else ""

func ventana() -> Vector4:
	return Vector4.ZERO

func _tiene() -> int:
	return INSUMOS.filter(func(k: String) -> bool: return j.partida.hecho.get(k, false)).size()

# ---------- la historia ----------

func _historia(dt: float) -> void:
	_lo_raro(dt)
	if j.zona == "morgue":
		_la_morgue()
	if j.josefa.quieta or not j.josefa.viva() or _escena or j.zona != "piso":
		return
	var x := j.josefa.centro()
	match va_por:
		20:
			if x > 300.0:
				j.hud.decir("c5Medico")
				_sigue(21)
		21:
			if _tiene() == INSUMOS.size() and x < 840.0:
				_sigue(22)
				clara.visible = true
				medico.x = 456.0
				medico.cara = 1
				clara.planta_en(500, -1)
		22:
			if x < 585.0:
				_aparece_clara()

## El jefe: habla al verlo, empieza la pelea y sale su barra.
func _la_morgue() -> void:
	if jefe.activo:
		j.hud.jefe = float(jefe.vida) / (j.ajustes.cong_grupo * Conglomerado.GRUPOS.size())
		j.hud.jefe_nombre = "EL CONGLOMERADO"
		j.hud.jefe_nota = ""
	elif jefe.vivo() and not _escena and not j.josefa.quieta and j.josefa.viva() and j.josefa.centro() > DESPIERTA:
		_escena = true
		j.hud.decir("c5Jefe", func() -> void:
			_escena = false
			j.partida.visto.c5Pelea2 = true
			j.guardar_cap5(numero)
			jefe.empieza()
			j.sonido.musica(musica()))

func _cayo_el_jefe() -> void:
	j.partida.visto.c5Jefe = true
	j.sonido.musica("")
	j.guardar_cap5(numero)
	j.despues(3.2, _di("c5JefeCae"))

## En la pelea la cámara los tiene a los dos.
func encuadre() -> float:
	return (j.josefa.centro() + jefe.x) / 2.0 if j.zona == "morgue" and jefe.activo else INF

func brillos() -> Array:
	return jefe.brillos() if j.zona == "morgue" else []

func vuelve_a_su_modo() -> bool:
	if _paso_ya("c5Pelea2") and not _paso_ya("c5Jefe") and j.partida.fal:
		j.partida.balas_fal = maxi(j.partida.balas_fal, j.ajustes.cong_balas)
		j.partida.con_fal = true
	return super()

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

## Junta un insumo. Los de la farmacia los llama pieza.gd.
func saca(k: String) -> void:
	if j.partida.hecho.get(k, false):
		j.hud.decir("c5Vacio")
		return
	j.partida.hecho[k] = true
	j.sonido.toca("agarra")
	j.hud.decir(k)
	j.hud.avisar("INSUMOS · %d DE %d" % [_tiene(), INSUMOS.size()])
	if k == "c5Armario":
		j.curar(j.ajustes.botiquin_cura)
	elif k == "c5FarmaVendas":
		j.partida.botiquines += 1
	j.guardar_cap5(numero)

## Entra a la farmacia, que se ve en primera persona.
func _entra_a_la_farmacia() -> void:
	j.entrar_pieza("farmacia", "c5Farma", "c5Farma")

func sale_de_pieza() -> void:
	j.josefa.px = FARMACIA - 22.0
	j.josefa.mirando = 1
	j.sonido.musica(musica())
	j.guardar_cap5(numero)

func tesoros() -> Array: # el perro quedó afuera
	return []

func lugares() -> Array:
	var ir := func(a: String, x: float, cara: int) -> Callable: return func() -> void: j.cambiar_zona(a, x, cara, _al_cambiar)
	match j.zona:
		"subsuelo": return [[2446.0, "SUBIR", ir.call("piso", SUBSUELO, -1)], [2580.0, "PUERTA", _cerrada], [2740.0, "PUERTA", _cerrada], [2890.0, "PUERTA", _cerrada], [MORGUE, "MORGUE", ir.call("morgue", 3660.0, 1)]]
		"morgue": return [] if jefe.activo else [[3660.0, "SALIR", ir.call("subsuelo", MORGUE, -1)], [3755.0, "PLANILLA", _planilla], [4580.0, "FARMACIA", ir.call("farmacia2", 5046.0, 1)]]
		"farmacia2": return [[5046.0, "SALIR", ir.call("morgue", 4580.0, -1)], [ESTANTE, "ESTANTE", saca.bind("c5Estante")], [HELADERA, "HELADERA", saca.bind("c5Heladera")]]
	return [[SALIDA, "SALIR", _sale], [400.0, "RELOJ", _di("c5Reloj")], [560.0, "CONSULTORIO", _cerrada], [ARMARIO, "ARMARIO", saca.bind("c5Armario")], [790.0, "RAYOS X", _cerrada],
		[FARMACIA, "FARMACIA", _entra_a_la_farmacia], [GOLPEAN, "PUERTA", _cerrada], [SUBSUELO, "SUBSUELO", ir.call("subsuelo", 2446.0, 1) if _paso_ya("c5Abajo") else _di("c5SubsueloNo")]] + ([[MEDICO, "HABLAR", _di("c5MedicoOtra")]] if va_por == 21 else [])

func _al_cambiar() -> void:
	j.espe.venir()
	_oscuro = -1.0
	_falta = 5.0
	j.sonido.musica(musica())

func _planilla() -> void:
	j.sonido.toca("papel")
	j.hud.decir("c5Planilla", func() -> void:
		if j.partida.hecho.get("c5Cargador", false):
			return
		j.hud.decir("c5Cargador", func() -> void: # para que no llegue sin balas a la pelea
			j.partida.hecho.c5Cargador = true
			j.partida.balas_fal += j.ajustes.cong_cargador
			j.sonido.toca("agarra")
			j.hud.avisar("%d BALAS" % j.ajustes.cong_cargador)))

func _sale() -> void:
	if va_por < 23:
		j.hud.decir("c5Falta")
		return
	j.va_a_cap5(CALLE, 30)

# ---------- lo que asusta ----------

func _lo_raro(dt: float) -> void:
	if _oscuro >= 0.0:
		_oscuro += dt
	if j.josefa.quieta:
		return
	var x := j.josefa.centro()
	_falta -= dt
	if _falta <= 0.0 and j.zona != "farmacia2":
		_falta = randf_range(8.0, 17.0)
		var q: Array = LEJOS.pick_random()
		j.sonido.toca_en(q[0], x + [-1.0, 1.0].pick_random() * randf_range(160, 300), q[1] * 2.0, q[2])
	match j.zona:
		"piso":
			if x > 900.0 and not _paso_ya("c5Silla"): # la silla de ruedas viene sola
				j.partida.visto.c5Silla = true
				j.sonido.toca_en("rejilla", 1070.0, 0.5, 0.6)
				j.despues(2.6, _di("c5Silla"))
			if _paso_ya("c5Silla") and _silla < 130.0:
				_silla = move_toward(_silla, 130.0, dt * clampf((130.0 - _silla) * 0.9, 3.0, 46.0))
			if x > 1150.0 and _paso_ya("c5Golpean") == false:
				j.partida.visto.c5Golpean = true
				for i in 3:
					j.despues(0.2 + i * 0.42, func() -> void: j.sonido.toca_en("portazo", GOLPEAN, 0.45, 1.5))
			if figura.visible and x > 1205.0: # se corta la luz, y cuando vuelve no está
				if _oscuro < 0.0:
					_corta()
				elif _oscuro > 0.5:
					figura.visible = false
					j.partida.visto.c5Figura = true
		"subsuelo":
			if x > 2820.0 and not _paso_ya("c5Cajon"): # algo se cierra atrás de la puerta de la morgue
				j.partida.visto.c5Cajon = true
				j.sonido.toca_en("portazo", MORGUE, 0.9, 0.6)
				_corta()
	if _oscuro > 1.3:
		_oscuro = -1.0

func _corta() -> void:
	_oscuro = 0.0
	j.sonido.toca("apagon", 0.5)

## Cuánta luz hay: 1, o casi nada mientras dura el corte.
func _hay_luz() -> float:
	return 1.0 if _oscuro < 0.0 else 0.04 if _oscuro < 0.9 else 0.4 + 0.6 * float(sin(j.tiempo * 50.0) > 0.0)

# ---------- la luz ----------

func luces(pone: Callable) -> void:
	_fogonazos(pone)
	var medio := j.cam_x + j.ancho / 2.0
	var l: Array = FAROLES[j.zona]
	for i in l.size():
		if absf(l[i][0] - medio) < j.ancho / 2.0 + 160.0:
			var falla := 0.25 if i == 2 and sin(j.tiempo * 11.0) * sin(j.tiempo * 2.3) > 0.4 else 1.0
			pone.call(Vector3(l[i][0], Datos.PISO - l[i][1], l[i][2]), 190.0, Vector3(2.4, 1.5, 0.66) * (0.9 + 0.1 * sin(j.tiempo * 8.0 + i * 4.0)) * falla * _hay_luz(), 0.5)
	match j.zona:
		"morgue":
			jefe.luces(pone)
			pone.call(Vector3(4120, 58, 50), 260.0, Vector3(0.75, 1.05, 1.0) * (1.0 if sin(j.tiempo * 23.0) * sin(j.tiempo * 1.9) < 0.55 else 0.2), 0.5)
			pone.call(Vector3(4580, Datos.PISO - 70.0, 120), 150.0, Vector3(1.3, 0.95, 0.5), 0.3)
		"subsuelo": pone.call(Vector3(2838, 78, 20), 190.0, Vector3(0.85, 1.0, 0.72) * _hay_luz() * (1.0 if sin(j.tiempo * 31.0) * sin(j.tiempo * 2.7) < 0.3 else 0.25), 0.4) # el único tubo que anda
		"farmacia2": pone.call(Vector3(HELADERA, Datos.PISO - 40.0, 40), 100.0, Vector3(0.6, 1.1, 1.05), 0.5)

func luz() -> Dictionary:
	var k := _hay_luz()
	if j.zona == "morgue":
		return {"TECHO": TECHO_MORGUE, "uBruma": j.ajustes.neblina_adentro * 1.3, "uNieC": Vector3(0.035, 0.075, 0.08), "uAmb": Vector3(0.085, 0.118, 0.125), "uNiebla": Vector4(0.0006, 60.0, 46.0, 0.0002)}
	var hondo := smoothstep(480.0, 900.0, j.cam_x + j.ancho / 2.0) if j.zona == "piso" else 1.0 if j.zona == "subsuelo" else 0.0 # la guardia tiene gente; más adentro, menos luz
	return {"TECHO": Negocios.TECHO, "uBruma": j.ajustes.neblina_adentro, "uNieC": Vector3(0.05, 0.085, 0.11).lerp(Vector3(0.045, 0.076, 0.088), hondo) * maxf(k, 0.3), "uAmb": Vector3(0.12, 0.135, 0.165).lerp(Vector3(0.098, 0.12, 0.135), hondo) * maxf(k, 0.3), "uNiebla": Vector4(0.0006, 60.0, 46.0, 0.0002)}
