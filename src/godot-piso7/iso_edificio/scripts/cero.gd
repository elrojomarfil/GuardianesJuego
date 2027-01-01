class_name IsoECero
extends RefCounted
## La planta baja y el 1º, que cierran el Cap. 4 con los lugares y los diálogos del juego publicado: lo del ascensor se lleva a Espe; al morir tapa la puerta de calle; la llave de servicio está en el taller de don Rubén, en el 1 B, y con ella salen.

const ENTRAN := Vector2(9.7, 5.2) ## hasta acá caminan solas
const CLAUDIO := Vector2(3.1, 6.2)
var j: Node
var h: IsoEHistoria
var masa: IsoEMasa
var ruben: IsoEEncargado
var _claudio: IsoECuerpo
var _radio := 0.0

func arma(historia: IsoEHistoria) -> void:
	h = historia; j = h.j; var di := h._di; var L := h.L
	masa = IsoEMasa.new(); masa.j = j; j.vp.add_child(masa); masa.arma_(); masa.paso_algo.connect(_algo)
	_claudio = IsoECuerpo.new(); j.vp.add_child(_claudio); _claudio.carga("claudio", []); _claudio.visible = false
	# la planta baja
	var calma := func() -> bool: return not masa.vivo()
	L.call("hall0", .1, 1.1, 6.1, 1.25, "PUERTA DE CALLE", func() -> void: j.dice("c4Tapada" if masa.columna >= 1.0 else "c4CalleSinEspe" if masa.vivo() else "c4Calle", false), func() -> bool: return masa.columna < 1.0); L.call("hall0", 1.35, .5, 5.2, 1.7, "PUERTA DE CALLE", di.call("c4Tapada"), func() -> bool: return masa.columna >= 1.0)
	L.call("hall0", CLAUDIO.x, .3, CLAUDIO.y, .95, "VECINO", di.call("c4Claudio"), calma); L.call("hall0", 1.6, 1.5, 1.9, 1.0, "BUZONES", di.call("c4Buzones"), calma); L.call("hall0", 3.9, 1.1, 3.6, 1.15, "MOSTRADOR", di.call("c4Mostrador"), calma)
	L.call("hall0", 6.45, 1.2, 1.85, 1.05, "SERVICIO", _servicio); L.call("hall0", 11.3, 1.3, 1.85, .95, "ESCALERA", _escalera); L.call("hall0", 9.95, 1.0, 1.9, 1.15, "ASCENSOR", di.call("c4AscensorMuerto"), func() -> bool: return masa.estado == "muerto")
	# el 1º
	L.call("pasillo1", 9.95, 1.2, 1.85, .95, "ASCENSOR", func() -> void: j.son.toca("ascensor", .8); j.dice("c4Ascensor1", false)); L.call("pasillo1", 12.0, 1.2, 5.45, .95, "1 A", func() -> void: j.son.toca("puerta-cerrada", .8); j.mundo.puertas["1a"]["tiembla"] = 1.0; j.dice("c4Uno1A", false)); L.call("pasillo1", 9.1, 1.1, 5.8, .8, "MATAFUEGOS", di.call("c4Matafuegos")); L.call("pasillo1", 9.1, 1.5, 3.2, .9, "CARTELERA", _papel("c4Cartelera"))
	L.call("pasillo1", 11.3, 1.75, 1.85, .95, "BAJAR", _baja); h._lugares[-1]["otra"] = ["SUBIR", di.call("c4NoSubir1")]; L.call("pasillo1", 9.0, 1.1, 8.25, .9, "1 B", _abre, func() -> bool: return not h.tiene.has("puerta1b"))
	L.call("taller1", 1.72, 1.1, 4.4, .85, "PIEZA", di.call("c4PiezaRuben")); L.call("taller1", .24, 1.6, 5.8, .9, "CASCO", di.call("c4Casco")); L.call("taller1", .1, 1.5, 7.4, 1.05, "VENTANA", di.call("c4Ventana5B")); L.call("taller1", 3.9, 1.1, 4.9, 1.1, "BANCO", di.call("c4Banco")); L.call("taller1", 5.7, 1.5, 4.5, .85, "LLAVERO", _llavero)
	L.call("taller1", 6.5, 1.4, 4.6, .72, "RADIO", func() -> void: j.son.toca("estatica", .5); j.dice("c4Radio", false)); L.call("taller1", 7.35, .9, 4.9, .75, "CAJÓN", _cajon); L.call("taller1", 8.05, 1.7, 4.5, .85, "MALVINAS", di.call("c4Malvinas")); L.call("taller1", 8.5, 1.1, 5.75, .85, "ESTANTE", h._junta.bind("cinta", "c4Cinta", "c4EstanteVacio", func() -> void: pass))
func _papel(k: String) -> Callable: return func() -> void: j.son.toca("papel", .7); j.dice(k, false)
func en_pb() -> bool: return j.mundo.ahora == "piso0"
func quienes() -> Array: return ([masa] as Array) + masa.brazos if en_pb() else [ruben]
func peligro() -> bool: return masa.vivo() and masa.estado != "espera" if en_pb() else ruben != null and ruben.despierto() and ruben.pos.distance_to(j.josefa.pos) < 4.5
## Quiénes se ven, según el piso.
func muestra() -> void:
	var pb := en_pb(); masa.visible = pb and masa.estado != "nada"; _claudio.visible = pb; ruben.visible = j.mundo.ahora == "piso1" and h.tiene.has("puerta1b")
	for q in masa.brazos: q.visible = q.visible and pb
func foto() -> Array: return [ruben.foto()] if ruben else []
func puebla(f: Array) -> void:
	if ruben: ruben.queue_free()
	ruben = IsoEEncargado.new(); j.vp.add_child(ruben); var q: Dictionary = f[0] if f else {}; ruben.pone(j, "encargado", q.get("pos", Vector2(7.2, 8.1)), q.get("mira", Vector2(1, .1)), true); if q: ruben.de_foto(q)
	ruben.murio.connect(func() -> void: j.son.musica("res://musica/miedo.mp3", .5); j.despues(1.4, func() -> void: j.dice("c4RubenMuertoEspe"); h._guardar())); masa.fuera(); j.mundo.estorbos = []

# ---------- la planta baja ----------
## Terminan de bajar.
func llega() -> void:
	j.mundo.pone("piso0"); var J: IsoEJosefa = j.josefa; J.estado = "libre"; J.v = Vector2.ZERO; J.pos = Vector2(11.25, 2.4); J.mira = Vector2(-.5, 1).normalized(); J.position = Vector3(J.pos.x, 0, J.pos.y); j.foco = J.position + Vector3(0, .8, 0); J.balas = maxi(J.balas, IsoEAjustes.PB_BALAS - J.cargada); j.espe.vida = maxi(j.espe.vida, 2); h.paso = "cero"; h._quieta = false; acomoda(); j.espe.venir(); j.son.toca("puerta-cierra", .8); j.mundo.baja_ya(J.pos); h._guardar()
func acomoda() -> void:
	if en_pb():
		for n in j.mundo.puertas: j.mundo.abre(n, false, true)
		if h.tiene.has("asc_muerto"): masa.deja_muerto()
		else: masa.empieza(); masa.visible = true; h.tiene.erase("asc_vivo")
		_claudio.position = Vector3(CLAUDIO.x + .4, 0, CLAUDIO.y); _claudio.encara(Vector2(-1, .12)); _claudio.anima("muerto"); _claudio.ap.advance(.1) # de bruces, a dos pasos de la puerta
		_estorbos()
	else: j.mundo.abre("1b", h.tiene.has("puerta1b"), true); j.mundo.estorbos = []; j.mundo.piezas.cajonAbierto.visible = h.tiene.has("revolver")
	h.piezas(); _columna(); j.quienes(); muestra()
func _estorbos() -> void: j.mundo.estorbos = [[Vector2(9.6, 1.75), Vector2(10.3, 1.75), .45]] + ([[Vector2(1.35, 3.75), Vector2(1.35, 6.4), .45]] if masa.columna >= 1.0 else [])
func _columna() -> void:
	if not en_pb(): return
	var c: MeshInstance3D = j.mundo.piezas.columna; var k := masa.columna * masa.columna; c.position = Vector3(1.35, .24 * k, 3.75 + .1 * k); c.rotation = Vector3(PI / 2.0 * k, 0, 0); j.mundo.piezas.escombros.visible = masa.columna >= 1.0
func _se_la_lleva() -> void:
	if masa.estado != "espera" or not en_pb(): return
	h.tiene["asc_vivo"] = true; masa.ataca(); j.mirada = Vector2(9.6, 3.2); j.son.toca("portazo", 1.0); j.son.toca("miedo-fx", .7); j.sacude(4.0); j.hud.cartel("¡JOSEFAAA!"); j.despues(1.9, func() -> void: j.mirada = null)
func _algo(que: String) -> void:
	match que:
		"pelea":
			j.son.musica("res://musica/ramirez.mp3", .55); j.dice("c4Tentaculo"); j.al_callar(func() -> void: j.hud.ayuda("TIRALE AL TENTÁCULO QUE LA TIENE", 5.0))
		"libre": j.despues(1.3, func() -> void: if masa.vivo(): j.dice("c4Libre"))
		"cae_columna": j.mirada = Vector2(2.2, 5.0)
		"columna": _columna(); _estorbos()
		"muerto": h.tiene["asc_muerto"] = true; j.mirada = null; j.son.musica("res://musica/miedo.mp3", .5); h._guardar()
func _servicio() -> void:
	if masa.vivo(): j.dice("c4ServicioPelea" if masa.libre else "c4ServicioSinEspe", false)
	elif not h.tiene.has("llaves0"): j.son.toca("puerta-cerrada", .8); j.mundo.puertas.servicio["tiembla"] = 1.0; j.dice("c4SinLlaves", false)
	else: h.abre("servicio"); j.dice("c4Sale", false); j.al_callar(func() -> void: h._quieta = true; j.guia = Vector2(6.45, 1.95); j.despues(.9, func() -> void: j.guia = null; j.fin()))
func _escalera() -> void:
	if not h.tiene.has("asc_muerto"): j.dice("c4NoSubir", false); return
	h._quieta = true; h.abre("escalera"); j.escalera.cruza(0, 1, _al_1.bind(1))
func _baja() -> void: h._quieta = true; h.abre("escalera"); j.escalera.cruza(1, 0, _al_1.bind(0))
func _al_1(n: int) -> void: j.mundo.pone("piso%d" % n); acomoda(); j.mundo.abre("escalera", true, true); j.despues(.5, func() -> void: j.mundo.abre("escalera", false); j.son.toca("puerta-cierra", .6)); h._quieta = false; h._guardar()

# ---------- el 1º ----------
## Sale de una, sin charla: quién era se cuenta después.
func _abre() -> void:
	h.tiene["puerta1b"] = true; h.abre("1b", 1.0); j.sacude(4.0); j.son.toca("portazo", .9); j.son.toca("golpe-musica", .8); j.nervios = .8; ruben.visible = true; ruben.se_levanta(); j.son.musica("res://musica/ramirez.mp3", .55); j.josefa.susto()
func _llavero() -> void:
	if h.tiene.has("llaves0"): j.dice("c4Llavero", false)
	elif ruben.vivo(): j.dice("c4CajonRuben", false)
	else: j.dice("c4ManojoVer", false); h._agarra("llaves0"); j.josefa.toma(); j.hud.ayuda("LLAVES DE SERVICIO", 4.0); j.despues(.6, h._guardar)
func _cajon() -> void:
	if ruben.vivo(): j.dice("c4CajonRuben", false); return
	if h.tiene.has("revolver"): j.dice("c4CajonVacio", false); return
	h.tiene["revolver"] = true; j.mundo.piezas.cajonAbierto.visible = true; var J: IsoEJosefa = j.josefa; J.toma(); J.revolver = true; J.con_revolver = true; J.tambor = IsoEAjustes.TAMBOR; J.balas38 = IsoEAjustes.REVOLVER_BALAS - IsoEAjustes.TAMBOR; j.son.toca("agarra", .7); j.son.toca("revolver-equipa", .9); j.dice("c4Revolver", false); j.al_callar(func() -> void: j.hud.ayuda("TOCÁ EL ARMA PARA CAMBIARLA" if j.controles.dedos else "TAB CAMBIA DE ARMA", 5.0)); h._guardar()

func avanza(dt: float, c: String) -> void:
	if en_pb():
		_columna(); if j.titulo > 0.0 or j.escalera.fase != 0: return
		if masa.estado == "espera": # caminan unos pasos, hablan, y se la lleva
			if not j._hechos.has("c4Lobby"):
				if j._negro < .3: j.dice("c4Lobby"); masa.t = 0.0; h._quieta = true; j.guia = ENTRAN
			else:
				masa.t += dt; if masa.t > 1.6: j.guia = null
				if masa.t > 2.0 and not j.hud.hablando(): h._quieta = false; _se_la_lleva()
		return
	if j.escalera.fase == 0: j.dice("c4Piso1")
	if h.tiene.has("puerta1b"): j.son.sigue("estatica", clampf(.22 - Vector2(6.5, 4.6).distance_to(j.josefa.pos) * .03, 0.0, .2) if c == "taller1" else .01)
func luces() -> Array:
	var v := Color(.10, .85, .40) * (.75 + .1 * sin(Time.get_ticks_msec() * .002)); if en_pb(): return masa.luces() + [[Vector3(11.3, 2.15, 2.25), 4.2, v, j.mundo.cuartos.hall0]] + ([[Vector3(6.45, 1.5, 2.0), 3.4, Color(.42, .56, 1.0) * 1.6, j.mundo.cuartos.hall0]] if j.mundo.puertas.servicio.abierta else [])
	return [[Vector3(11.3, 2.15, 2.25), 4.2, v, j.mundo.cuartos.pasillo1], [Vector3(6.6, 1.45, 5.0), 2.2, Color(1.0, .55, .18) * (.8 + .2 * sin(Time.get_ticks_msec() * .002)), j.mundo.cuartos.taller1]]
