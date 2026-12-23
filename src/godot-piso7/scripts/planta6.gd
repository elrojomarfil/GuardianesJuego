class_name Planta6
extends Planta
## El 6: el 6 B de Hernán, con la puerta forzada, el pasillo con dos poseídos y el 6 A de doña Nélida.

const VENTANA_B := Vector4(118, 100, 56, 46)
const VENTANA_A := Vector4(1128, 100, 42, 44)
const SUELTOS := [
	["libro", 96, 12, 0.3, Color8(70, 96, 140)], ["libro", 270, -8, 1.1, Color8(150, 50, 50)], ["libro", 304, 12, 0.7, Color8(206, 178, 96)], ["caja", 380, -30, 0.4, Color8(166, 126, 82)],
	["lata", 628, -10, 0.0, Color8(184, 184, 190)], ["lata", 636, 34, 0.0, Color8(72, 122, 184)], ["lata", 686, 26, 0.0, Color8(196, 62, 52)], ["lata", 694, 12, 0.0, Color8(184, 184, 190)], ["lata", 706, 40, 0.0, Color8(220, 180, 70)],
	["botella", 846, -8, 0.0, Color8(54, 92, 58)], ["botella", 1244, 12, 0.0, Color8(90, 60, 36)], ["lata", 1398, -6, 0.0, Color8(200, 120, 140)], ["libro", 1478, 10, 0.5, Color8(110, 70, 120)]]

var nelida: Poseido

func _init() -> void:
	numero = 6

func sueltos() -> Array:
	return SUELTOS

func _puebla() -> void:
	_pone_uno("hombre", "poseido", "piso", 722.0, -1, Vector2(44, 922), 150.0)
	_pone_uno("mujer", "mujer", "piso", 862.0, -1, Vector2(44, 922), 170.0)
	nelida = _pone_uno("nelida", "viejita", "6A", 1542.0, 1, Vector2(1016, 1548), j.ajustes.nelida_ve)
	nelida.despierta = false
	nelida.desperto.connect(func() -> void:
		j.partida.visto.nelida = true
		j.sacudir(0.45)
		j.sonido.toca("golpe-musica")
		j.hud.avisar("¡DOÑA NÉLIDA!"))

func _pone_uno(nombre: String, tipo: String, donde: String, x: float, cara: int, entre: Vector2, ve: float) -> Poseido:
	var z := Poseido.new()
	z.name = nombre.capitalize()
	z.nacer(nombre, tipo, donde, x, cara, entre, ve)
	z.preparar("poseidos", preload("res://arte/poseidos.png"), preload("res://arte/poseidos-n.png"), Color(1, 1, 0), j.vp_sil)
	_suma(z)
	z.sangra.connect(manchas.salpica.bind("poseido"))
	z.perdio_pierna.connect(_vuela_pierna.bind(z))
	z.murio.connect(func() -> void:
		var m: Array = j.partida.visto.get_or_add("muertos6", [])
		if nombre not in m:
			m.append(nombre)
		if z == nelida:
			j.despues(1.0, _di("c3ViejaMuerta")))
	return z

func _vuela_pierna(donde: Vector2, hacia: int, z: Poseido) -> void:
	var q := Pierna.new()
	q.preparar("poseidos", preload("res://arte/poseidos.png"), preload("res://arte/poseidos-n.png"), Color(0, 1, 0), j.vp_sil)
	q.soltar(z.tipo, donde, hacia)
	add_child(q)
	j.sumar_material(q)

func giro(tipo: String) -> float:
	match tipo:
		"puertaB": return 1.5 # la forzaron: quedó abierta
		"puertaA": return -1.15 if j.partida.puerta_6a else 0.0
	return 0.0

func se_ve(tipo: String) -> bool:
	var h := j.partida.hecho
	match tipo:
		"barreta": return not j.partida.barreta
		"cajon": return h.get("pilasHn", false)
		"pilas": return not h.get("pilasHn", false)
		"agua": return not h.get("aguaHn", false)
		"botiquin": return not h.get("botiquin6", false)
		"botiquinAbierto": return h.get("botiquin6", false)
	return true

func ventana() -> Vector4:
	return VENTANA_B if j.zona == "piso" else VENTANA_A

func luces(pone: Callable) -> void:
	if j.zona == "piso":
		pone.call(Vector3(890, 103, Datos.FONDO - 16.0), 150.0, Vector3(0.34, 1.5, 0.78) * j.ajustes.cartel_salida, 0.5)
		pone.call(Vector3(580, 170, Datos.FONDO + 30.0), 60.0, Vector3(0.05, 0.2, 0.1), 0.0) # el hueco del ascensor
		if j.partida.puerta_6a:
			pone.call(Vector3(755, 150, Datos.FONDO + 20.0), 80.0, Vector3(0.4, 0.28, 0.26), 0.2)
	for z: Poseido in enemigos:
		if z.visible and z.vivo() and z.ojos() != Vector2.INF and z.zona == j.zona:
			pone.call(Vector3(z.ojos().x, z.ojos().y + 4.0, -4), 26.0, Vector3(0.05, 0.24, 0.1), 0.0)

func lugares() -> Array:
	var p := j.partida
	var hud := j.hud
	if j.zona == "6A":
		var a := [[1016, "SALIR", func() -> void: j.cambiar_zona("piso", 755, -1)], [1066, "BASTÓN", _di("c3Baston")], [1102, "ESTAMPITAS", _di("c3Estampitas")], [1148, "VENTANA", _di("c3Ventana6A")],
			[1232, "FOTOS", _di("c3Fotos")], [1304, "TELE", _di("c3Tele6A")], [1366, "MÁQUINA", _di("c3Maquina")]]
		if not p.hecho.get("botiquin6", false):
			a.append([1426, "BOTIQUÍN", _una_vez.bind("botiquin6", "c3Botiquin6", "", func() -> void: p.botiquines += j.ajustes.botiquin_nelida)])
		return a
	var l := [[42, "PIEZA", j.entrar_pieza.bind("hernan", "deptoHernan", "c3PiezaHernan")], [79, "MAPA", func() -> void: j.sonido.toca("papel"); hud.decir("c3MapaHn")], [160, "TELESCOPIO", _di("c3Telescopio")], [212, "CORCHO", _di("c3Corcho")],
		[240, "ESCRITORIO", _una_vez.bind("pilasHn", "c3PilasHn", "c3EscritorioVacio", func() -> void: p.pilas += 2)], [286, "BIBLIOTECA", _di("c3HnLibros")], [327, "BAÑO", _di("c3HnBano")], [360, "HELADERA", _di("c3HeladeraHn")],
		[406, "ALACENA", _una_vez.bind("aguaHn", "c3AguaHn", "c3AlacenaVacia", j.curar.bind(j.ajustes.agua_hernan))],
		[580, "ASCENSOR", func() -> void: j.sonido.toca_en("ascensor", 580.0); hud.decir("c3Ascensor6")], [662, "CARRITO", _di("c3Carrito")], [755, "ENTRAR" if p.puerta_6a else "6 A", _puerta_6a], [820, "MANCHA", _di("c3Mancha")],
		[874, "SUBIR", j.cambiar_piso.bind(7)], [898, "BAJAR", _baja]]
	if not p.barreta:
		l.append([440, "BARRETA", func() -> void: p.barreta = true; j.sonido.toca("agarra"); hud.decir("c3Barreta")])
	return l

func paso(_dt: float) -> void:
	if j.zona == "piso" and j.josefa.centro() < 450.0 and not j.partida.hecho.get("entro6B", false) and not j.hud.hablando():
		j.partida.hecho.entro6B = true
		j.hud.decir("c3Hernan")

func acomodar() -> void:
	var muertos: Array = j.partida.visto.get("muertos6", [])
	for z: Poseido in enemigos:
		if z.name.to_lower() in muertos:
			z.modo = "nada"
			z.visible = false
		else:
			z.volver(true)
	nelida.despierta = j.partida.visto.get("nelida", false)

func llega(_de: int) -> void:
	if not j.partida.piso6:
		j.partida.piso6 = true
		j.luego(0.4, _di("c3Piso6"))

## Los muertos siguen muertos; los otros vuelven a su lugar como estaban.
func vuelve() -> void:
	for z: Poseido in enemigos:
		if z.vivo():
			z.volver(false)
	objetos.reiniciar()

# ---------- la historia ----------

func _puerta_6a() -> void:
	if j.partida.puerta_6a:
		_entra_6a()
		return
	j.partida.puerta_6a = true
	j.sonido.toca("puerta-abre")
	j.hud.decir("c3Puerta6A", _entra_6a)

func _entra_6a() -> void:
	j.cambiar_zona("6A", 1026, 1, func() -> void:
		if j.partida.hecho.get("entro6A", false):
			return
		j.partida.hecho.entro6A = true
		j.luego(0.4, _di("c3Entra6A"))
		if nelida.vivo(): # se la oye en el fondo, antes de verla
			j.sonido.toca_en("nelida-lejos", 1520.0))

func _baja() -> void:
	if j.partida.cap4:
		j.cambiar_piso(5)
	else:
		j.hud.decir("c3Bajar", j.cambiar_piso.bind(5))

## Sale de la pieza de Hernán.
func sale_de_pieza() -> void:
	j.josefa.reiniciar(42.0 - 22.0)
	j.josefa.mirando = 1
	j.cam_x = 0.0
