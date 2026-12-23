class_name Juego
extends Node
## La prueba del piso 7: arma la escena, lleva la historia (llaves, puertas, Ramírez) y reparte la luz a los shaders.

const VENTANA_B := Vector4(118, 100, 56, 46)
const VENTANA_A := Vector4(1190, 115, 50, 29)

@export var ajustes: Ajustes

var ancho := 384.0 ## lo que se ve de ancho, en píxeles del juego (el alto es siempre 216)
var cam_x := 0.0
var tiempo := 0.0
var fogonazo := 0.0
var zona := "piso"
var puerta_b := false
var puerta_a := false
var banio := false
var llaves := false
var etapa := "nada" ## Ramírez: nada, toco, adentro, encerrado, vivo, muerto
var escala := 3.0
var completo := RenderingServer.get_current_rendering_method() == "forward_plus" ## en PC o app: rebote en vivo, sombras de contacto y bordes suavizados

var _ojo := Vector3(192, 84, -400)
var _ojo_x := 0.0
var _ojo_y := 0.0
var _sacudon := 0.0
var _negro := 1.0
var _negro_meta := 0.0
var _prox_golpe := 0.0
var _mats: Array[ShaderMaterial] = []
var _grupos: Array[Dictionary] = []
var _cuadros := 0
var _acum := 0.0
var _polvo_techo: CPUParticles3D

@onready var vp_mundo: SubViewport = $Mundo
@onready var vp_guia: SubViewport = $Guia
@onready var vp_sil: SubViewport = $Siluetas
@onready var vp_aire: SubViewport = $Aire
@onready var vp_b1: SubViewport = $Brillo1
@onready var vp_b2: SubViewport = $Brillo2
@onready var cam: Camera3D = $Mundo/Camara
@onready var cam_guia: Camera3D = $Guia/Camara
@onready var josefa: Josefa = $Piso7/Josefa
@onready var ramirez: Ramirez = $Piso7/Ramirez
@onready var manchas: Manchas = $Piso7/Manchas
@onready var objetos: Objetos = $Piso7/Objetos
@onready var sonido: Sonido = $Sonido
@onready var brillos: Brillos = $Brillos
@onready var hud: Hud = $Hud
@onready var pantalla: ColorRect = $Pantalla

func _ready() -> void:
	randomize()
	if OS.has_feature("web") and hud.tactil:
		escala = 2.0
	if completo:
		_graficos_completos()
	brillos.juego = self
	objetos.sonido = sonido
	_arma_piso()
	josefa.ajustes = ajustes
	josefa.sonido = sonido
	josefa.preparar("josefa", preload("res://arte/personajes.png"), preload("res://arte/personajes-n.png"), Color(0, 1, 0), vp_sil)
	josefa.disparo.connect(_disparo)
	josefa.lastimada.connect(func() -> void: _sacudon = maxf(_sacudon, 0.3))
	josefa.cayo.connect(_cayo)
	ramirez.ajustes = ajustes
	ramirez.sonido = sonido
	ramirez.preparar("mutado", preload("res://arte/mutado.png"), preload("res://arte/mutado-n.png"), Color(1, 1, 0), vp_sil)
	ramirez.pega_a_josefa.connect(josefa.herir)
	ramirez.sacude.connect(func(k: float) -> void: _sacudon = maxf(_sacudon, k))
	ramirez.empuja.connect(objetos.empujar)
	ramirez.sangra.connect(manchas.salpica)
	ramirez.revienta.connect(_revienta)
	ramirez.murio.connect(_murio)
	for m: SpriteMundo in [josefa, ramirez]:
		_mats.append(m.material_override)
	_mats.append(manchas.material)
	_mats.append_array(objetos.materiales)
	_arma_imagen()
	get_window().size_changed.connect(_mide)
	_mide()
	josefa.reiniciar(60.0)
	josefa.balas = ajustes.balas
	hud.toco.connect(_empieza)
	hud.muestra_fps = OS.has_feature("web")

func _empieza() -> void:
	if not hud.titulo:
		return
	hud.titulo = false
	if OS.has_feature("web") and hud.tactil: # en el celu, pantalla completa con el primer toque
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	_negro_meta = 0.0
	sonido.musica("miedo")
	hud.avisar("Buscá las llaves y salí al pasillo")

# ---------- armado ----------

func _arma_piso() -> void:
	var atlas: Texture2D = preload("res://arte/atlas-piso7.png")
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/mundo_completo.gdshader") if completo else preload("res://shaders/mundo.gdshader")
	m.set_shader_parameter("uAt", atlas)
	m.set_shader_parameter("uLuz", preload("res://arte/luz-piso7.png"))
	_mats.append(m)
	var g := ShaderMaterial.new()
	g.shader = preload("res://shaders/guia.gdshader")
	g.set_shader_parameter("uAt", atlas)
	for d: Dictionary in Datos.piso.grupos:
		d = d.duplicate()
		var eje := Node3D.new()
		eje.name = (d.tipo as String).capitalize().replace(" ", "")
		eje.position = d.pivote
		$Piso7/Habitaciones.add_child(eje, true)
		for par: Array in [[m, 1], [g, 2]]:
			var n := MeshInstance3D.new()
			n.mesh = d.malla
			n.material_override = par[0]
			n.layers = par[1]
			eje.add_child(n)
		d.nodo = eje
		d.a = 0.0
		if d.tipo == "lampara":
			objetos.lampara(eje, d.pivote)
		_grupos.append(d)
	# el polvo del aire
	var pts := PackedVector3Array()
	var az := PackedFloat32Array()
	for i in 170:
		pts.append(Vector3(randf(), 0, 0))
		for k in 4:
			az.append(randf())
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = pts
	arr[Mesh.ARRAY_CUSTOM0] = az
	var pm := ArrayMesh.new()
	pm.add_surface_from_arrays(Mesh.PRIMITIVE_POINTS, arr, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	var polvo := MeshInstance3D.new()
	polvo.name = "Polvo"
	polvo.mesh = pm
	polvo.custom_aabb = AABB(Vector3(-500, -400, -500), Vector3(3000, 800, 1000))
	var pmat := ShaderMaterial.new()
	pmat.shader = preload("res://shaders/polvo.gdshader")
	polvo.material_override = pmat
	_mats.append(pmat)
	$Piso7.add_child(polvo)
	# el revoque que cae cuando Ramírez va por el techo
	_polvo_techo = CPUParticles3D.new()
	_polvo_techo.name = "Revoque"
	var q := QuadMesh.new()
	q.size = Vector2(1, 1)
	_polvo_techo.mesh = q
	_polvo_techo.amount = 46
	_polvo_techo.lifetime = 1.1
	_polvo_techo.emitting = false
	_polvo_techo.local_coords = false
	_polvo_techo.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_polvo_techo.emission_box_extents = Vector3(24, 1, 14)
	_polvo_techo.direction = Vector3.DOWN
	_polvo_techo.initial_velocity_min = 4.0
	_polvo_techo.initial_velocity_max = 24.0
	_polvo_techo.gravity = Vector3(0, -210, 0)
	_polvo_techo.scale_amount_min = 0.7
	_polvo_techo.scale_amount_max = 1.8
	_polvo_techo.color = Color8(190, 184, 160)
	var tm := ShaderMaterial.new()
	tm.shader = preload("res://shaders/mancha.gdshader")
	tm.set_shader_parameter("uSuelto", 1.0)
	_polvo_techo.material_override = tm
	_mats.append(tm)
	$Piso7.add_child(_polvo_techo)

func _graficos_completos() -> void:
	escala = 5.0
	vp_mundo.use_hdr_2d = true
	vp_mundo.msaa_3d = Viewport.MSAA_4X
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color.BLACK
	e.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	e.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	e.ssil_enabled = true
	e.ssil_radius = 60.0
	e.ssil_intensity = 2.2
	e.ssao_enabled = true
	e.ssao_radius = 14.0
	e.ssao_intensity = 2.0
	cam.environment = e

func _arma_imagen() -> void:
	var a: ShaderMaterial = $Aire/Aire.material
	a.set_shader_parameter("uGuia", vp_guia.get_texture())
	_mats.append(a)
	var b1: ShaderMaterial = $Brillo1/Brillo.material
	b1.set_shader_parameter("uA", vp_mundo.get_texture())
	b1.set_shader_parameter("uCorte", 0.55)
	var b2: ShaderMaterial = $Brillo2/Brillo.material
	b2.set_shader_parameter("uA", vp_b1.get_texture())
	b2.set_shader_parameter("uCorte", 0.0)
	var f: ShaderMaterial = pantalla.material
	for p: Array in [["uE", vp_mundo], ["uGuia", vp_guia], ["uAire", vp_aire], ["uB1", vp_b1], ["uB2", vp_b2]]:
		f.set_shader_parameter(p[0], (p[1] as SubViewport).get_texture())
	_mats.append(f)
	b1.set_shader_parameter("uHdr", 1.0 if completo else 0.0)
	for m in _mats:
		m.set_shader_parameter("uHdr", 1.0 if completo else 0.0)
		m.set_shader_parameter("uSil", vp_sil.get_texture())

func _mide() -> void:
	var v := Vector2(get_window().size)
	ancho = clampf(roundf(Datos.ALTO * v.x / maxf(1.0, v.y)), 300.0, 540.0)
	var chico := Vector2i(int(ancho), 216)
	get_window().content_scale_size = chico
	var k := minf(escala, maxf(1.0, v.y / Datos.ALTO))
	vp_mundo.size = Vector2i(int(ancho * k), int(Datos.ALTO * k))
	for p: SubViewport in [vp_guia, vp_sil, vp_aire]:
		p.size = chico
	vp_b1.size = Vector2i(chico.x / 2, 108)
	vp_b2.size = Vector2i(chico.x / 6, 36)
	$Aire/Aire.size = Vector2(chico)
	$Brillo1/Brillo.size = Vector2(vp_b1.size)
	$Brillo2/Brillo.size = Vector2(vp_b2.size)
	($Brillo1/Brillo.material as ShaderMaterial).set_shader_parameter("uPaso", Vector2.ONE / Vector2(vp_b1.size))
	($Brillo2/Brillo.material as ShaderMaterial).set_shader_parameter("uPaso", Vector2.ONE / Vector2(vp_b2.size))
	_todos("uK", k)

func _todos(nombre: String, valor: Variant) -> void:
	for m in _mats:
		m.set_shader_parameter(nombre, valor)

# ---------- un cuadro ----------

func _process(crudo: float) -> void:
	var dt := minf(crudo, 0.05)
	tiempo += dt
	_calidad(crudo)
	fogonazo = maxf(0.0, fogonazo - dt * 7.0)
	_sacudon = maxf(0.0, _sacudon - dt)
	_negro = move_toward(_negro, 0.55 if hud.titulo else _negro_meta, dt * 2.5)
	var e := hud.entrada()
	josefa.quieta = hud.hablando() or hud.titulo or _negro_meta > 0.5
	var usa := _cosa()
	if not usa.is_empty() and e.salto and not josefa.quieta:
		e.salto = false
		(usa.hace as Callable).call()
	josefa.limites = _limites()
	josefa.paso(dt, e)
	if josefa.estado in ["camina", "corre"]:
		objetos.patear(josefa.centro(), josefa.mirando, 34.0 if josefa.estado == "camina" else 70.0)
	ramirez.paso(dt, josefa.centro(), josefa.alto, zona == "7A" and not josefa.quieta and josefa.viva())
	ramirez.visible = ramirez.visible and zona == "7A"
	manchas.paso(dt)
	_polvo_techo.emitting = ramirez.modo in ["techo", "acecha"] and ramirez.visible
	_polvo_techo.position = Datos.p3(ramirez.x, Datos.TECHO + 2.0, 0.0)
	if etapa == "encerrado" and zona == "7A" and not hud.hablando() and tiempo > _prox_golpe:
		_prox_golpe = tiempo + randf_range(3.0, 6.0)
		sonido.toca("golpe", 0.8)
		_sacudon = 0.12
	_camara(dt)
	_mueve_puertas(dt)
	_luces()
	hud.vida = josefa.vida
	hud.balas = josefa.balas
	hud.jefe = float(ramirez.vida) / ajustes.r_vida if ramirez.vivo() and zona == "7A" else -1.0
	hud.cartel = usa.get("cartel", "") if not josefa.quieta else ""
	hud.cartel_x = float(usa.get("x", 0.0)) - cam_x

func _calidad(dt: float) -> void: # si el teléfono no llega a unos 40 cuadros por segundo, baja la resolución de la escena
	if hud.titulo or dt > 0.5:
		return
	_acum += dt
	_cuadros += 1
	if _acum >= 2.0:
		if _acum / _cuadros > 1.0 / 40.0 and escala > 1.0:
			escala = 2.0 if escala > 2.0 else 1.5 if escala > 1.5 else 1.0
			_mide()
		_acum = 0.0
		_cuadros = 0

func _camara(dt: float) -> void:
	var r := Vector2(0, 940.0 - ancho) if zona == "piso" else Vector2(980, 1580.0 - ancho)
	cam_x = clampf(lerpf(cam_x, josefa.centro() - ancho * 0.42 + josefa.mirando * 20.0, minf(1.0, dt * 3.0)), r.x, r.y)
	var c := ajustes
	var meta := (josefa.centro() - cam_x - ancho / 2.0) * c.sigue + josefa.mirando * c.mira + sin(tiempo * 0.35) * c.deriva
	_ojo_x = lerpf(_ojo_x, meta, minf(1.0, dt * 2.2))
	_ojo_y = lerpf(_ojo_y, -josefa.alto * 0.12, minf(1.0, dt * 5.0))
	_ojo = Vector3(ancho / 2.0 + _ojo_x, c.ojo_y + _ojo_y + sin(tiempo * 0.27) * 1.2, -400.0)
	var tiembla := Vector2(randf_range(-1, 1), randf_range(-0.6, 0.6)) * 7.0 * _sacudon
	var x := cam_x + tiembla.x
	# cámara con el punto de fuga corrido: el plano de los personajes (z = 0) queda fijo y el resto se mueve en profundidad
	for q: Camera3D in [cam, cam_guia]:
		q.position = Vector3(x + _ojo.x, -_ojo.y + tiembla.y, 400.0)
		var cerca := 60.0
		q.set_frustum(Datos.ALTO * cerca / 400.0, Vector2(ancho / 2.0 - _ojo.x, _ojo.y - Datos.ALTO / 2.0) * cerca / 400.0, cerca, 1200.0)
	josefa.acomodar_silueta(cam_x)
	ramirez.acomodar_silueta(cam_x)
	brillos.position = -tiembla

func _mueve_puertas(dt: float) -> void:
	for g in _grupos:
		var meta := 0.0
		match g.tipo:
			"puerta7B": meta = 1.5 if puerta_b else 0.0
			"puerta7A": meta = -1.15 if puerta_a else 0.0
			"banio": meta = -1.9 if banio else 0.0
			"llaves":
				(g.nodo as Node3D).visible = not llaves
				continue
			_: continue
		g.a += (meta - g.a) * minf(1.0, dt * g.vel)
		(g.nodo as Node3D).rotation.y = g.a

func _luces() -> void:
	var c := ajustes
	var l := josefa.lampara
	var a := -l.z
	var lp := PackedVector4Array()
	var lc := PackedVector4Array()
	var pone := func(p: Vector3, r: float, k: Vector3, w: float) -> void:
		if lp.size() < 8:
			lp.append(Vector4(p.x - cam_x, p.y, p.z, r))
			lc.append(Vector4(k.x, k.y, k.z, w))
	var col := c.linterna_color
	pone.call(Vector3(l.x, l.y - 6.0, -20), 92.0, col * 0.75, 1.0) # lo que rebota cerca de ella
	var d := Vector3(cos(a), sin(a), c.hacia_fondo)
	var largo := minf(minf((Datos.PISO - l.y) / d.y if d.y > 0.01 else 1e9, (Datos.TECHO - l.y) / d.y if d.y < -0.01 else 1e9), minf(Datos.FONDO / d.z, 240.0)) * 0.92
	var f := maxf(0.0, 1.0 - largo / 330.0) * 0.9
	if f > 0.03: # y lo que rebota donde pega el haz
		pone.call(Vector3(l.x + d.x * largo, l.y + d.y * largo - 4.0, d.z * largo - 8.0), 130.0, Vector3(col.x * 0.55, col.y * 0.5, col.z * 0.42) * f, 1.0)
	if fogonazo > 0.0:
		var b := josefa.boca()
		pone.call(Vector3(b.x, b.y, -12), 260.0, Vector3(5, 3.6, 2) * fogonazo, 1.0)
	if zona == "piso":
		pone.call(Vector3(890, 103, Datos.FONDO - 16.0), 150.0, Vector3(0.34, 1.5, 0.78), 0.5)
		if puerta_a:
			pone.call(Vector3(755, 150, Datos.FONDO + 20.0), 90.0, Vector3(0.2, 0.7, 0.32), 0.3)
	else:
		pone.call(Vector3(1440, 160, 60), 70.0, Vector3(0.1, 0.42, 0.2), 0.0)
		if banio:
			pone.call(Vector3(1515, 140, Datos.FONDO + 40.0), 120.0, Vector3(0.3, 1, 0.45), 0.3)
	if ramirez.visible and ramirez.vivo(): # la masa de la espalda alumbra apenas lo que tiene cerca
		var o := ramirez.ojos()
		pone.call(Vector3(o.x, o.y, 6), 62.0, Vector3(0.12, 0.5, 0.24) * (0.8 + 0.2 * sin(tiempo * 5.0)), 0.3)
	while lp.size() < 8:
		lp.append(Vector4.ZERO)
		lc.append(Vector4.ZERO)
	var v := VENTANA_B if zona == "piso" else VENTANA_A
	v.x -= cam_x
	if v.x < -260.0 or v.x > ancho + 320.0:
		v.z = 0.0
	var lim := Vector2(20, 920) if zona == "piso" else Vector2(1000, 1560)
	var n := {"uEye": _ojo, "uR": Vector2(ancho, Datos.ALTO), "uT": tiempo, "uCamX": cam_x, "uLamp": Vector4(l.x - cam_x, l.y, a, c.linterna_fuerza), "uLampC": col,
		"uMuro": Vector4(450 - cam_x, 474 - cam_x, 1.0 if puerta_b else 0.0, 122) if zona == "piso" else Vector4.ZERO, "uMuroP": Vector2(-400, 14), "uLim": lim - Vector2(cam_x, cam_x),
		"uVen": v, "uLunaD": c.luna_dir, "uLunaC": c.luna_color, "uDer": 0.3, "uDerA": 0.95, "uLp": lp, "uLc": lc, "uAmb": c.ambiente, "uCie": c.cielo, "uRebote": c.rebote, "uRincon": c.rincones, "uLampK": Vector2(c.linterna_largo, c.hacia_fondo),
		"uVol": Vector4(c.luna_volumen, 0, 0, 0.1), "uFlo": c.linterna_volumen, "uHurt": clampf((josefa.inmune - 0.5) / 0.6, 0.0, 1.0), "uFlash": fogonazo, "uNegro": _negro}
	for k: String in n:
		_todos(k, n[k])
	($Aire/Aire.material as ShaderMaterial).set_shader_parameter("uLampK", Vector2(230, c.hacia_fondo))

# ---------- lo que pasa ----------

func _limites() -> Vector2:
	if zona == "7A":
		return Vector2(994, 1534)
	return Vector2(6, 890 if puerta_b else 426)

func _di(clave: String) -> Callable:
	return hud.decir.bind(clave)

## Lo que se puede usar parada donde está.
func _cosa() -> Dictionary:
	if josefa.alto > 0.0 or not josefa.viva() or ramirez.vivo():
		return {}
	var l := [["piso", 145, "VENTANA", _di("c3Ventana2d")], ["piso", 228, "TELE", _di("c3Tele2d")], ["piso", 281, "BIBLIOTECA", _di("c3Biblio2d")],
		["piso", 580, "ASCENSOR", func() -> void: sonido.toca("ascensor"); hud.decir("c3Ascensor")],
		["piso", 644, "MATAFUEGOS", _di("c3Matafuegos")], ["piso", 694, "CARTELERA", func() -> void: sonido.toca("papel"); hud.decir("c3Cartelera")],
		["7A", 1016, "SALIR", _sale_7a], ["7A", 1048, "UNIFORME", _di("c3A7Uniforme")], ["7A", 1215, "VENTANA", _di("c3VgVentana")], ["7A", 1266, "DIPLOMA", _di("c3A7Diploma")], ["7A", 1304, "HELADERA", _di("c3A7Heladera")]]
	if not llaves:
		l.append(["piso", 430, "LLAVES", func() -> void: llaves = true; sonido.toca("agarra"); hud.decir("c3Llaves")])
	elif not puerta_b:
		l.append(["piso", 440, "PUERTA", func() -> void: puerta_b = true; sonido.toca("puerta-abre"); hud.decir("c3Pasillo")])
	if etapa == "nada" or puerta_a:
		l.append(["piso", 755, "ENTRAR" if puerta_a else "TOCAR", _puerta_7a])
	if etapa == "encerrado":
		l.append(["7A", 1455, "PIEZA", _pieza])
		l.append(["7A", 1515, "BAÑO", func() -> void: sonido.toca("golpe"); _sacudon = 0.25; hud.decir("c3A7BanoCerrado")])
	var mejor := {}
	var cerca := 11.0
	for s: Array in l:
		var d := absf(josefa.centro() - s[1])
		if s[0] == zona and d < cerca:
			cerca = d
			mejor = {"x": s[1], "cartel": s[2], "hace": s[3]}
	return mejor

func _luego(s: float, f: Callable) -> void:
	get_tree().create_timer(s).timeout.connect(f)

func _puerta_7a() -> void:
	if puerta_a:
		_cambia("7A", 1004, 1)
		return
	etapa = "toco"
	sonido.toca("toca", 1.4)
	hud.decir("c3Toca", _luego.bind(1.8, hud.decir.bind("c3Toca2", _luego.bind(0.6, func() -> void:
		puerta_a = true
		etapa = "adentro"
		sonido.toca("puerta-abre")
		hud.decir("c3Abierta")))))

func _sale_7a() -> void:
	_cambia("piso", 733, -1)

func _cambia(a: String, x: float, cara: int) -> void:
	sonido.toca("puerta-abre" if a == "7A" else "puerta-cierra")
	_negro_meta = 1.0
	_luego(0.45, func() -> void:
		zona = a
		josefa.px = x
		josefa.mirando = cara
		cam_x = x
		_negro_meta = 0.0
		if a == "7A" and etapa == "adentro":
			etapa = "encerrado"
			_prox_golpe = tiempo + 2.5
			_luego(0.5, hud.decir.bind("c3Entra7A")))

func _pieza() -> void: # la pieza en primera persona no está en la prueba: entra, y cuando sale el baño está abierto
	sonido.toca("puerta-abre")
	_negro_meta = 1.0
	_luego(1.6, func() -> void:
		sonido.toca("puerta-cierra")
		banio = true
		josefa.mirando = 1
		_negro_meta = 0.0
		_luego(0.5, hud.decir.bind("c3BanoAbierto", _luego.bind(0.5, _sale_ramirez))))

func _sale_ramirez() -> void:
	etapa = "vivo"
	sonido.toca("portazo")
	sonido.toca("golpe-musica", 0.8)
	sonido.musica("ramirez")
	_sacudon = 0.5
	ramirez.aparece()
	hud.avisar("¡RAMÍREZ!")

func _disparo(desde: Vector2, angulo: float) -> void:
	fogonazo = 0.75
	_sacudon = maxf(_sacudon, 0.12)
	var dir := Vector2(cos(angulo) * josefa.mirando, -sin(angulo))
	objetos.casquillo(desde, josefa.mirando)
	var lim := Vector2(450 if zona == "piso" and not puerta_b else 1560 if zona == "7A" else 920, 0)
	var p := desde
	var d := 0.0
	while d < ajustes.alcance_tiro:
		p = desde + dir * d
		if p.y > Datos.PISO or p.y < Datos.TECHO or p.x > lim.x:
			break
		if zona == "7A" and ramirez.vivo() and ramirez.caja().has_point(p):
			ramirez.herir(ajustes.danio_cerca if d < 50.0 else ajustes.danio_lejos, p, josefa.mirando)
			sonido.toca("impacto")
			break
		if objetos.tiro(p, dir):
			break
		d += 2.0
	brillos.tiros.append({"a": desde, "b": p, "d": dir, "vida": 0.09})
	if josefa.balas == 0 and ramirez.vivo(): # que nadie quede trabado en la prueba
		josefa.balas = 6
		hud.avisar("Te quedaban seis balas en el bolsillo")

func _revienta(x: float) -> void:
	_sacudon = 0.9
	for s: String in ["revienta", "salpica", "impacto"]:
		sonido.toca(s)
	manchas.salpica(x, Datos.PISO - 26.0, 260, 1.7)
	manchas.salpica(x, Datos.PISO - 36.0, 60, 2.4)
	manchas.charco(x)
	objetos.empujar(x, 210.0)

func _murio() -> void:
	etapa = "muerto"
	sonido.musica("miedo")
	_luego(1.6, hud.decir.bind("c3VigiMuerto", func() -> void: hud.avisar("Hasta acá llega la prueba. Podés seguir recorriendo.")))

func _cayo() -> void:
	hud.avisar("TE ALCANZÓ")
	_luego(1.8, func() -> void: _negro_meta = 1.0)
	_luego(2.4, func() -> void:
		josefa.reiniciar(1040.0)
		ramirez.reiniciar()
		objetos.reiniciar()
		cam_x = 980.0
		_negro_meta = 0.0
		hud.decir("c3Reinicio"))
