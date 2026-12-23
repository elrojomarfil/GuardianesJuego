class_name Planta7
extends Planta
## El 7: el departamento de Josefa, el pasillo y el 7 A de Ramírez. Acá empieza el capítulo.

const VENTANA_B := Vector4(118, 100, 56, 46)
const VENTANA_A := Vector4(1190, 115, 50, 29)
const SUELTOS := [
	["lata", 1126, 6, 0.0, Color8(176, 60, 52)], ["lata", 1133, -9, 0.0, Color8(190, 190, 196)], ["botella", 1168, 12, 0.0, Color8(54, 92, 58)],
	["botella", 1236, -14, 0.0, Color8(90, 60, 36)], ["libro", 1282, 10, 0.4, Color8(70, 96, 140)], ["libro", 1284, 10, 0.9, Color8(150, 50, 50)],
	["caja", 1320, -26, 0.3, Color8(166, 126, 82)], ["lata", 1345, 4, 0.0, Color8(60, 120, 196)], ["botella", 1402, 16, 0.0, Color8(54, 92, 58)],
	["libro", 1424, -8, 1.4, Color8(206, 178, 96)], ["lata", 1470, 2, 0.0, Color8(176, 60, 52)], ["caja", 1482, 40, 0.7, Color8(150, 112, 72)],
	["lata", 660, 10, 0.0, Color8(190, 190, 196)], ["botella", 812, -10, 0.0, Color8(54, 92, 58)], ["libro", 300, 14, 0.5, Color8(110, 70, 120)]]

var ramirez := Ramirez.new()
var prox_golpe := 0.0 ## cuándo vuelve a golpear la puerta del baño
var _revoque: CPUParticles3D

func _init() -> void:
	numero = 7

func sueltos() -> Array:
	return SUELTOS

func _puebla() -> void:
	manchas.huella_de_baba()
	ramirez.name = "Ramirez"
	ramirez.preparar("mutado", preload("res://arte/mutado.png"), preload("res://arte/mutado-n.png"), Color(1, 1, 0), j.vp_sil)
	_suma(ramirez)
	ramirez.sangra.connect(manchas.salpica)
	ramirez.revienta.connect(_revienta)
	ramirez.murio.connect(_murio)
	_arma_revoque()

## El revoque que cae cuando Ramírez va por el techo.
func _arma_revoque() -> void:
	_revoque = CPUParticles3D.new()
	_revoque.name = "Revoque"
	var q := QuadMesh.new()
	q.size = Vector2(1, 1)
	_revoque.mesh = q
	_revoque.amount = 46
	_revoque.lifetime = 1.1
	_revoque.emitting = false
	_revoque.local_coords = false
	_revoque.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_revoque.emission_box_extents = Vector3(24, 1, 14)
	_revoque.direction = Vector3.DOWN
	_revoque.initial_velocity_min = 4.0
	_revoque.initial_velocity_max = 24.0
	_revoque.gravity = Vector3(0, -210, 0)
	_revoque.scale_amount_min = 0.7
	_revoque.scale_amount_max = 1.8
	_revoque.color = Color8(190, 184, 160)
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/mancha.gdshader")
	m.set_shader_parameter("uSuelto", 1.0)
	_revoque.material_override = m
	materiales.append(m)
	add_child(_revoque)

func giro(tipo: String) -> float:
	var p := j.partida
	match tipo:
		"puertaB": return 1.5 if p.puerta_b else 0.0
		"puertaA": return -1.15 if p.puerta_a else 0.0
		"banio": return -1.9 if p.banio else 0.0
	return 0.0

func se_ve(tipo: String) -> bool:
	return tipo != "llaves" or not j.partida.llaves

func ventana() -> Vector4:
	return VENTANA_B if j.zona == "piso" else VENTANA_A

func limites() -> Vector2:
	if j.zona == "piso" and not j.partida.puerta_b:
		return Vector2(6, 426)
	return super()

func luces(pone: Callable) -> void:
	var p := j.partida
	if j.zona == "piso":
		pone.call(Vector3(890, 103, Datos.FONDO - 16.0), 150.0, Vector3(0.34, 1.5, 0.78) * j.ajustes.cartel_salida, 0.5)
		if p.puerta_a:
			pone.call(Vector3(755, 150, Datos.FONDO + 20.0), 90.0, Vector3(0.2, 0.7, 0.32), 0.3)
	else:
		pone.call(Vector3(1440, 160, 60), 70.0, Vector3(0.1, 0.42, 0.2), 0.0)
		if p.banio:
			pone.call(Vector3(1515, 140, Datos.FONDO + 40.0), 120.0, Vector3(0.3, 1, 0.45), 0.3)
	var o := ramirez.ojos()
	if ramirez.visible and o != Vector2.INF: # la masa de la espalda alumbra apenas lo que tiene cerca
		pone.call(Vector3(o.x, o.y, 6), 62.0, Vector3(0.12, 0.5, 0.24) * (0.8 + 0.2 * sin(j.tiempo * 5.0)), 0.3)

func ocupado() -> bool:
	return ramirez.modo in ["caemuerto", "rendido", "muere"]

func lugares() -> Array:
	var p := j.partida
	var hud := j.hud
	if j.zona == "7A":
		if ramirez.vivo(): # en medio de la pelea lo único que se usa es la puerta
			return [[1016, "SALIR", _sale_7a]]
		var a := [[1016, "SALIR", _sale_7a], [1048, "UNIFORME", _di("c3A7Uniforme")], [1215, "VENTANA", _di("c3VgVentana")], [1266, "DIPLOMA", _di("c3A7Diploma")], [1304, "HELADERA", _di("c3A7Heladera")]]
		if p.etapa != "vivo":
			a.append([1455, "PIEZA", j.entrar_pieza.bind("ramirez", "deptoVigilador", "c3DeptoVigi")])
			a.append([1515, "BAÑO", (func() -> void: j.sonido.toca_en("golpe", 1515.0); j.sacudir(0.25); hud.decir("c3A7BanoCerrado")) if p.etapa == "encerrado" else _di("c3A7Bano")])
		return a
	var l := [[42, "PIEZA", _di("c3Pieza")], [145, "VENTANA", _di("c3Ventana2d")], [228, "TELE", _di("c3Tele2d")], [281, "BIBLIOTECA", _di("c3Biblio2d")],
		[319, "BAÑO", _una_vez.bind("botiquin", "c3Botiquin", "c3BanoVacio", func() -> void: p.botiquines += 1)],
		[354, "HELADERA", _una_vez.bind("agua", "c3Heladera", "c3HeladeraOtra", j.curar.bind(j.ajustes.agua_cura))],
		[398, "CAJÓN", _una_vez.bind("pilas", "c3Pilas", "c3CajonVacio", func() -> void: p.pilas += 1)],
		[580, "ASCENSOR", func() -> void: j.sonido.toca_en("ascensor", 580.0); hud.decir("c3Ascensor")],
		[644, "MATAFUEGOS", _di("c3Matafuegos")], [694, "CARTELERA", func() -> void: j.sonido.toca("papel"); hud.decir("c3Cartelera")],
		[890, "ESCALERA", _escalera]]
	if not p.llaves:
		l.append([434, "LLAVES", func() -> void: p.llaves = true; j.sonido.toca("agarra"); hud.decir("c3Llaves")])
	if not p.puerta_b:
		l.append([447, "PUERTA", _puerta_7b])
	if p.etapa == "nada" or p.puerta_a:
		l.append([755, "ENTRAR" if p.puerta_a else "TOCAR", _puerta_7a])
	return l

func paso(_dt: float) -> void:
	_revoque.emitting = ramirez.modo in ["techo", "acecha"] and ramirez.visible
	_revoque.position = Datos.p3(ramirez.x, Datos.TECHO + 2.0, 0.0)
	if j.partida.etapa == "encerrado" and j.zona == "7A" and not j.hud.hablando() and j.tiempo > prox_golpe:
		prox_golpe = j.tiempo + randf_range(3.0, 6.0)
		j.sonido.toca_en("golpe", 1515.0)
		j.sacudir(0.12)
	if j.ajustes.r_barra and ramirez.vivo() and j.zona == "7A":
		j.hud.jefe = float(ramirez.vida) / j.ajustes.r_vida

func acomodar() -> void:
	if j.partida.etapa != "muerto":
		ramirez.modo = "nada"
		if j.partida.etapa == "vivo": # lo había dejado en medio de la pelea
			ramirez.modo = "piso"
			ramirez.reiniciar()
	elif ramirez.modo != "cadaver":
		ramirez.dejar_muerto(float(j.partida.visto.get("cadaver", 1400.0)))

func llega(_de: int) -> void:
	j.luego(0.4, _di("c3Vuelve7"))

func vuelve() -> void:
	ramirez.reiniciar()
	objetos.reiniciar()

func entrada() -> float:
	return 502.0 if j.zona == "piso" else 1004.0

func musica() -> String:
	return "ramirez" if j.partida.etapa == "vivo" else super()

# ---------- la historia ----------

func _puerta_7b() -> void:
	if not j.partida.llaves:
		j.sonido.toca("puerta-cerrada")
		j.hud.decir("c3PuertaLlave")
		return
	j.partida.puerta_b = true
	j.sonido.toca("puerta-abre")
	j.hud.decir("c3Pasillo")

func _escalera() -> void:
	if not j.partida.pistola:
		j.hud.decir("c3EscaleraNo")
	elif j.partida.piso6:
		j.cambiar_piso(6)
	else:
		j.hud.decir("c3Escalera", j.cambiar_piso.bind(6))

func _puerta_7a() -> void:
	var p := j.partida
	if p.puerta_a:
		_entra_7a()
		return
	p.etapa = "toco"
	j.sonido.toca("toca")
	j.hud.decir("c3Toca", j.despues.bind(1.8, j.hud.decir.bind("c3Toca2", j.despues.bind(0.6, func() -> void:
		p.puerta_a = true
		p.etapa = "adentro"
		j.sonido.toca("puerta-abre")
		j.hud.decir("c3Abierta")))))

func _sale_7a() -> void:
	j.cambiar_zona("piso", 755, -1)

func _entra_7a() -> void:
	j.cambiar_zona("7A", 1026, 1, func() -> void:
		if j.partida.etapa == "vivo": # si salió en medio de la pelea, él vuelve a su lugar
			ramirez.reiniciar()
		if j.partida.etapa == "adentro":
			j.partida.etapa = "encerrado"
			prox_golpe = j.tiempo + 2.5
			j.luego(0.5, _di("c3Entra7A")))

## Sale de la pieza de Ramírez.
func sale_de_pieza() -> void:
	var p := j.partida
	j.josefa.reiniciar(1455.0 - 22.0)
	j.josefa.mirando = -1
	j.cam_x = 1455.0 - j.ancho / 2.0
	if p.pistola and not p.visto.get("tutorial", false):
		p.visto.tutorial = true
		j.hud.tutorial()
	if p.etapa == "encerrado" and p.pistola: # el baño quedó abierto
		p.banio = true
		j.josefa.mirando = 1
		j.sonido.toca_en("puerta-abre", 1515.0)
		j.hud.decir("c3BanoAbierto", j.despues.bind(0.5, sale_ramirez))

func sale_ramirez() -> void:
	j.partida.etapa = "vivo"
	j.sonido.toca_en("portazo", 1515.0)
	j.sonido.toca("golpe-musica")
	j.sonido.musica("ramirez")
	j.sacudir(0.5)
	ramirez.aparece()
	j.hud.avisar("¡RAMÍREZ!")

func _revienta(x: float) -> void:
	j.sacudir(0.9)
	for s: String in ["revienta", "salpica", "impacto"]:
		j.sonido.toca_en(s, x)
	manchas.salpica(x, Datos.PISO - 26.0, 260, 1.7)
	manchas.salpica(x, Datos.PISO - 36.0, 60, 2.4)
	manchas.charco(x)
	objetos.empujar(x, 210.0)

func _murio() -> void:
	j.partida.etapa = "muerto"
	j.partida.visto.cadaver = ramirez.x
	j.sonido.musica("miedo")
	j.despues(1.6, _di("c3VigiMuerto"))
