class_name Planta5
extends Planta
## El 5: el 5 B de la pareja, el pasillo inundado con el gordo y otro poseído, y el 5 A, donde está escondida Espe. Al salir con ella,
## Ramírez (el mismo de la bajada) espera prendido del techo; cuando le queda poca vida se escapa por el ducto.

const VENTANA_B := Vector4(118, 100, 56, 46)
const VENTANA_A := Vector4(1190, 100, 50, 44)
const AGUA := Vector2(474, 920)
const CELULAR := Vector2(216, 150) ## el del marido, tirado y prendido
const SUELTOS := [["lata", 118, 26, 0.0, Color8(196, 62, 52)], ["libro", 262, 22, 0.6, Color8(206, 178, 96)], ["botella", 640, 30, 0.0, Color8(54, 92, 58)], ["lata", 846, 24, 0.0, Color8(184, 184, 190)],
	["libro", 1092, 16, 0.3, Color8(200, 90, 130)], ["libro", 1108, 26, 1.2, Color8(90, 140, 200)], ["lata", 1236, 18, 0.0, Color8(220, 180, 70)]]

var gordo: Poseido
var esposa: Poseido
var marido: Poseido
var ramirez := Ramirez.new()
var _asoma := Dibujos.new() ## la punta de tentáculo que asoma del ascensor
var _asoma_t := 0.0
var _gotea := 0.0
var _escombro := 0.0

func _init() -> void:
	numero = 5

func sueltos() -> Array:
	return SUELTOS

func _puebla() -> void:
	gordo = _pone_uno("gordo", "gordo", "piso", 684.0, 1, Vector2(498, 922), 140.0)
	_pone_uno("hombre", "poseido", "piso", 854.0, -1, Vector2(498, 922), 150.0)
	esposa = _pone_uno("esposa", "esposa", "piso", 206.0, 1, Vector2(44, 922), 240.0)
	marido = _pone_uno("marido", "marido", "piso", 216.0, -1, Vector2(44, 922), 240.0)
	esposa.se_levanta = j.ajustes.pareja_come
	marido.se_levanta = j.ajustes.pareja_tirado
	for par: Array in [[esposa, marido], [marido, esposa]]:
		(par[0] as Poseido).desperto.connect(func() -> void: j.despues(j.ajustes.pareja_otro, (par[1] as Poseido).levantarse))
	ramirez.name = "Ramirez"
	ramirez.zona = "piso"
	ramirez.w0 = 474.0
	ramirez.w1 = 920.0
	ramirez.se_va = true
	ramirez.preparar("mutado", preload("res://arte/mutado.png"), preload("res://arte/mutado-n.png"), Color(1, 1, 0), j.vp_sil)
	_suma(ramirez)
	ramirez.sangra.connect(manchas.salpica)
	ramirez.se_escapa.connect(_por_el_ducto)
	_asoma.preparar("ascensor", preload("res://arte/ascensor.png"), preload("res://arte/ascensor-n.png"))
	add_child(_asoma)
	materiales.append(_asoma.material_override)

func giro(tipo: String) -> float:
	match tipo:
		"puertaB": return 1.5 if j.partida.puerta_5b else 0.0
		"puertaA": return -1.15 if j.partida.hecho.get("entro5A", false) else 0.0
	return 0.0

func se_ve(tipo: String) -> bool:
	var h := j.partida.hecho
	match tipo:
		"rejilla": return j.partida.ramirez5 != "huyo" and not h.get("rejilla", false)
		"rejillaFloja": return j.partida.ramirez5 == "huyo" or h.get("rejilla", false)
		"pilas": return not h.get("pilas5", false)
		"jugo": return not h.get("jugo", false)
	return true

func ventana() -> Vector4:
	return VENTANA_B if j.zona == "piso" else VENTANA_A

func limites() -> Vector2:
	if j.zona == "piso" and not j.partida.puerta_5b:
		return Vector2(478, 890)
	return super()

func luces(pone: Callable) -> void:
	var t := j.tiempo
	if j.zona == "5A":
		pone.call(Vector3(1455, 98, Datos.FONDO - 14.0), 96.0, Vector3(0.62, 0.42, 0.24), 0.3)
		return
	pone.call(Vector3(890, 103, Datos.FONDO - 16.0), 150.0, Vector3(0.34, 1.5, 0.78) * j.ajustes.cartel_salida, 0.5)
	pone.call(Vector3(580, 150, Datos.FONDO + 26.0), 90.0, Vector3(0.12, 0.62 + 0.2 * sin(t * 1.3), 0.28), 0.3)
	pone.call(Vector3(755, 150, Datos.FONDO + 30.0), 70.0, Vector3(0.3, 0.24, 0.14), 0.2)
	if j.partida.puerta_5b:
		pone.call(Vector3(CELULAR.x, 172, -6), 110.0, Vector3(0.8, 0.84, 0.9) * (0.92 + 0.08 * sin(t * 13.0) * sin(t * 3.1)), 0.4)
	var o := ramirez.ojos()
	if ramirez.visible and o != Vector2.INF:
		pone.call(Vector3(o.x, o.y, 6), 62.0, Vector3(0.12, 0.5, 0.24) * (0.8 + 0.2 * sin(t * 5.0)), 0.3)

func ocupado() -> bool:
	return ramirez.modo in ["huyecae", "huye", "brinca", "ducto"]

func lugares() -> Array:
	var p := j.partida
	var hud := j.hud
	var a := j.ajustes
	if j.zona == "5A":
		return [[1016, "SALIR", _sale_5a], [1030, "PILOTÍN", _di("c4Pilotin")], [1080, "JUGUETES", _di("c4Juguetes")], [1140, "MESITA", _una_vez.bind("pilas5", "c4Pilas", "c4MesitaVacia", func() -> void: p.pilas += 1)],
			[1195, "VENTANA", _di("c4Ventana5A")], [1276, "MESA", _di("c4Mesa")], [1336, "HELADERA", _di("c4Heladera")], [1374, "ALACENA", _una_vez.bind("jugo", "c4Jugo", "c4AlacenaVacia", j.curar.bind(1))],
			[1436, "PIEZA", j.entrar_pieza.bind("espe", "piezaEspe", "c4PiezaEspe")], [1495, "BAÑO", _di("c4Bano5A")]]
	var l := [[580, "ASCENSOR", func() -> void: j.sonido.toca_en("ascensor", 580.0); _asoma_t = 2.4; hud.decir("c4Ascensor")], [644, "MATAFUEGOS", _di("c4Matafuegos")],
		[694, "CARTELERA", func() -> void: j.sonido.toca("papel"); hud.decir("c4Cartelera")], [755, "5 A", _entra_5a], [786, "CAÑO", _di("c4Cano")]]
	if p.ramirez5 != "vivo":
		l.append_array([[874, "SUBIR", j.cambiar_piso.bind(6)], [898, "BAJAR", _baja]])
	if p.puerta_5b:
		l.append_array([[43, "PIEZA", func() -> void: j.sonido.toca("puerta-cerrada"); hud.decir("c5Pieza")], [236, "FOTO", _di("c5Foto")],
			[300, "MUEBLE", _una_vez.bind("alfajor", "c5Alfajor", "c5MuebleVacio", j.curar.bind(a.alfajor))],
			[376, "PLACARD", _una_vez.bind("balas5", "c5Balas", "c5PlacardVacio", func() -> void: p.balas += a.pareja_balas; hud.avisar("+%d BALAS 9 MM" % a.pareja_balas))],
			[426, "BAÑO", _una_vez.bind("botiquin5", "c5Botiquin", "c5BanoVacio", func() -> void: p.botiquines += 1)]])
	else:
		l.append([490, "5 B", _abre_5b])
	return l

func pisa(x: float, corre: bool, vol := 1.0) -> void:
	if j.zona == "piso" and x > AGUA.x and x < AGUA.y:
		manchas.chapoteo(x, 7 if corre else 3)
		j.sonido.toca_en("chapoteo", x, vol * (1.0 if corre else 0.5))

func paso(dt: float) -> void:
	var c := j.josefa.centro()
	var moja := j.zona == "piso" and c > AGUA.x and c < AGUA.y and j.josefa.estado == "corre"
	for e in enemigos:
		e.oye = j.ajustes.agua_ruido if moja else 1.0
	if j.zona == "piso":
		_chorro(dt)
		for z: Poseido in [esposa, marido]:
			if z.en_el_suelo() and z.modo != "levanta":
				j.sonido.sigue(z.ficha.bucle, z.x, maxf(0.15, 1.0 - absf(z.x - c) / j.ajustes.pareja_oye) * (0.9 if z == esposa else 0.8))
	if ramirez.visible and ramirez.modo in ["techo", "acecha"]: # el revoque que cae
		_escombro -= dt
		if _escombro <= 0.0:
			_escombro = 0.05
			manchas.suelta(Vector3(ramirez.x + randf_range(-24, 24), Datos.TECHO + 2.0, randf_range(-14, 14)), Vector3(0, randf_range(4, 24), 0), randf_range(0.8, 1.8), Color8(150, 144, 128), 1.1, 0.5)
	_asoma_t = maxf(0.0, _asoma_t - dt)
	_asoma.empezar()
	if _asoma_t > 0.0 and j.zona == "piso":
		var a := minf(minf(1.0, _asoma_t), (2.4 - _asoma_t) * 2.0)
		var pts := []
		for i in 13:
			var k := i / 12.0
			pts.append(Vector4(580.0 + sin(j.tiempo * 6.0 - i * 0.6) * (1.0 + i * 0.5) - 14.0 * a * k * k, Datos.PISO - 2.0 - i * 4.0 * a, Datos.FONDO - 4.0 - 26.0 * k * a, maxf(1.4, 5.0 - i * 0.35)))
		_asoma.tentaculo(pts, 13)
	_asoma.listo()

## Se asoma cuando suena el hueco.
func se_oye_el_hueco() -> void:
	if j.zona == "piso":
		_asoma_t = 2.4
		j.sacudir(0.12)

## El agua que cae del caño roto.
func _chorro(dt: float) -> void:
	_gotea -= dt
	while _gotea <= 0.0:
		_gotea += 0.012
		manchas.suelta(Vector3(786 + randf_range(-1.5, 1.5), 49.0, 50.0 + randf_range(-2, 2)), Vector3(randf_range(-8, 8), randf_range(20, 60), randf_range(-14, 2)), randf_range(1.0, 1.6), Color(0.5, 0.64, 0.74), 0.72)

func acomodar() -> void:
	_acomoda_poseidos()
	if not j.partida.puerta_5b:
		_esconde_pareja()
	if j.partida.ramirez5 == "vivo":
		ramirez.modo = "piso"
		ramirez.reiniciar()
	else:
		ramirez.modo = "nada"

func _esconde_pareja() -> void:
	for z: Poseido in [esposa, marido]:
		z.modo = "nada"
		z.visible = false

func llega(_de: int) -> void:
	if not j.partida.piso5:
		j.partida.piso5 = true
		j.partida.cap4 = true
		j.titulo_de_capitulo(4, "UNA PEQUEÑA\nESPERANZA", _di("c4Llega"))

func vuelve() -> void:
	super()
	if j.partida.ramirez5 == "vivo":
		ramirez.reiniciar()

func entrada() -> float:
	if j.zona != "piso":
		return 1026.0
	return 520.0 if j.partida.ramirez5 == "vivo" else ESCALERA

func musica() -> String:
	return "ramirez" if j.partida.ramirez5 == "vivo" else super()

# ---------- la historia ----------

func _abre_5b() -> void:
	j.partida.puerta_5b = true
	j.sonido.toca("puerta-abre")
	for z: Poseido in [esposa, marido]:
		z.volver(true)

func _entra_5a() -> void:
	j.cambiar_zona("5A", 1026, 1, func() -> void:
		if not j.partida.hecho.get("entro5A", false):
			j.partida.hecho.entro5A = true
			j.luego(0.4, _di("c4Entra5A")))

func _sale_5a() -> void:
	j.cambiar_zona("piso", 755, -1, func() -> void:
		if j.partida.espe and not j.partida.hecho.get("tras5A", false):
			j.partida.hecho.tras5A = true
			j.despues(0.9, _aparece))

## Otro como Ramírez, ya prendido del techo arriba de la escalera.
func _aparece() -> void:
	j.partida.ramirez5 = "vivo"
	ramirez.acechar(870.0, -1)
	j.sonido.toca("portazo")
	j.sonido.toca("miedo-fx")
	j.sacudir(0.5)
	j.sonido.musica("ramirez")
	j.hud.avisar("¡OTRO COMO RAMÍREZ!")
	j.despues(0.6, _di("c4Escalera"))

func _por_el_ducto(que: String) -> void:
	match que:
		"rejilla":
			j.sonido.toca_en("rejilla-tira", Ramirez.DUCTO)
			for i in 5:
				_polvo_ducto()
		"arranca":
			j.partida.hecho.rejilla = true
			j.sonido.toca_en("rejilla", Ramirez.DUCTO)
			j.sacudir(0.25)
			manchas.suelta(Vector3(Ramirez.DUCTO, 62, 60), Vector3(-34, -30, -60), 9.0, Color8(190, 192, 196), 1.6)
			for i in 14:
				_polvo_ducto()
		"mete":
			j.sonido.toca_en("mutado-pasos", Ramirez.DUCTO, 0.9)
		"fuera":
			j.partida.ramirez5 = "huyo"
			j.sonido.musica(musica())
			for i in 7: # se lo oye alejarse por el ducto
				j.luego(0.2 + i * 0.45, j.sonido.toca_en.bind("mutado-paso", Ramirez.DUCTO - 30.0 * i, 0.9 - i * 0.11, 0.8))
			j.luego(3.4, j.sonido.toca_en.bind("mutado-sisea", Ramirez.DUCTO - 200.0, 0.4, 0.8))
			if j.partida.espe:
				j.despues(1.2, _di("c4MutHuyo"))

func _polvo_ducto() -> void:
	manchas.suelta(Vector3(Ramirez.DUCTO + randf_range(-12, 12), 60 + randf_range(-10, 10), 70), Vector3(randf_range(-20, 20), randf_range(-10, 30), randf_range(-40, -10)), randf_range(1.0, 2.0), Color8(150, 146, 136), 1.0, 0.5)

func _baja() -> void:
	if not j.partida.espe:
		j.hud.decir("c4NoSinElla" if j.partida.hecho.get("entro5A", false) else "c4NoBajar")
	else:
		j.hud.decir("c4Bajar", j.bajar_todo)

func sale_de_pieza() -> void:
	j.josefa.reiniciar(1456.0 - 22.0)
	j.josefa.mirando = -1
