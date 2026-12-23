class_name Juego
extends Node
## El piso 7: arma la escena, lleva la historia (el apagón, las llaves, las puertas, Ramírez) y reparte la luz a los shaders.
## Lo que Josefa tiene y lo que ya pasó está en partida; el resto del juego está en index.html (ver puente.gd).

const VENTANA_B := Vector4(118, 100, 56, 46)
const VENTANA_A := Vector4(1190, 115, 50, 29)

@export var ajustes: Ajustes

var ancho := 384.0 ## lo que se ve de ancho, en píxeles del juego (el alto es siempre 216)
var cam_x := 0.0
var tiempo := 0.0
var fogonazo := 0.0
var zona := "piso"
var partida := Partida.new()
var escala := 3.0
var completo := RenderingServer.get_current_rendering_method() == "forward_plus" ## en PC o app: rebote en vivo, sombras de contacto y bordes suavizados

var _ojo := Vector3(192, 84, -400)
var _ojo_x := 0.0
var _ojo_y := 0.0
var _sacudon := 0.0
var _negro := 1.0
var _negro_meta := 0.0
var _prox_golpe := 0.0
var _guarda_t := 0.0
var _dijo_tierra := false
var _prox_ascensor := 5.0
var _mats: Array[ShaderMaterial] = []
var _grupos: Array[Dictionary] = []
var _cuadros := 0
var _acum := 0.0
var _polvo_techo: CPUParticles3D
var _mat_piso: ShaderMaterial
var _guia_piso: ShaderMaterial
var _por_pasar: Array = [] ## [segundos que faltan, qué pasa]
var estela: Array[Dictionary] = [] ## las siluetas que deja Josefa al esquivar
var _estela_t := 0.0
var _chispa_en := Vector2.ZERO ## la luz breve de un golpe que pega
var _chispa_f := 0.0
var _lento_t := 0.0 ## cámara lenta
var _clavado_t := 0.0 ## el instante en que todo se frena cuando un golpe pega fuerte
var _cerca := 1.0 ## el acercamiento de la cámara
var _cerca_meta := 1.0
var _cerca_en := Vector2(192, 150)
var _cayo_t := -1.0 ## hace cuánto cayó Josefa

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
@onready var pieza: Pieza = $Piso7/Pieza
@onready var puente: Puente = $Puente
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
	sonido.ajustes = ajustes
	objetos.sonido = sonido
	_arma_piso()
	pieza.armar(_material_de(preload("res://arte/atlas-piezas.png")), _guia_de(preload("res://arte/atlas-piezas.png")))
	josefa.partida = partida
	josefa.ajustes = ajustes
	josefa.sonido = sonido
	josefa.preparar("josefa", preload("res://arte/personajes.png"), preload("res://arte/personajes-n.png"), Color(0, 1, 0), vp_sil)
	josefa.disparo.connect(_disparo)
	josefa.golpea.connect(_golpe)
	josefa.lastimada.connect(func() -> void: _sacudon = maxf(_sacudon, 0.3))
	josefa.cayo.connect(_cayo)
	josefa.esquivo.connect(_esquivo)
	josefa.contragolpe.connect(_contragolpe)
	josefa.remato.connect(_remato)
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
	for n: Object in [pieza, hud, hud.mochila]:
		n.set("partida", partida)
		n.set("ajustes", ajustes)
	hud.pieza = pieza
	pieza.hud = hud
	pieza.sonido = sonido
	hud.mochila.sonido = sonido
	pieza.sale.connect(_sale_de_pieza)
	hud.toco.connect(_empieza)
	hud.cambia_arma.connect(_cambia_arma)
	hud.muestra_fps = OS.has_feature("web")
	get_window().size_changed.connect(_mide)
	_mide()
	josefa.reiniciar(18.0)
	partida.vida = ajustes.vida
	partida.vidas = ajustes.vidas
	partida.bateria = ajustes.bateria
	puente.entra.connect(_entra)
	puente.musica.connect(sonido.con_musica)
	puente.pausa.connect(hud.pausar)
	if puente.unido:
		hud.titulo = false
		hud.muestra_fps = false
	puente.listo()

func _empieza() -> void:
	if _cayo_t > 1.2:
		_vuelve()
	if not hud.titulo:
		return
	hud.titulo = false
	if OS.has_feature("web") and hud.tactil: # en el celu, pantalla completa con el primer toque
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	_arranca({"entra": "inicio"})

## Desde el juego: el principio del capítulo o la vuelta por la escalera.
func _entra(d: Dictionary) -> void:
	hud.soltar()
	hud.titulo = false
	_negro = 1.0
	sonido.con_musica(d.get("musica", true))
	_arranca(d)

func _arranca(d: Dictionary) -> void:
	partida.de_dic(d)
	_por_pasar.clear()
	_cayo_t = -1.0
	_negro_meta = 0.0
	pieza.cual = ""
	_cerca_meta = 1.0
	hud.avisar("")
	if partida.etapa != "muerto" and d.get("entra", "") != "escalera":
		manchas.limpiar_sangre()
		objetos.reiniciar()
		ramirez.modo = "nada"
	elif partida.etapa != "muerto":
		ramirez.modo = "nada"
	elif ramirez.modo != "cadaver":
		ramirez.dejar_muerto(float(partida.visto.get("cadaver", 1400.0)))
	if d.get("entra", "") == "escalera":
		zona = "piso"
		josefa.reiniciar(890.0 - 22.0)
		josefa.mirando = -1
		cam_x = 940.0 - ancho
		if partida.etapa == "vivo": # lo había dejado en medio de la pelea
			ramirez.modo = "piso"
			ramirez.reiniciar()
		sonido.musica("ramirez" if partida.etapa == "vivo" else "miedo")
		_luego(0.4, hud.decir.bind("c3Vuelve7"))
	else:
		zona = "piso"
		josefa.reiniciar(18.0)
		sonido.musica("miedo" if partida.apagado else "")
		pieza.entrar("josefa")
		_luego(0.8, hud.decir.bind("c3Intro"))

# ---------- armado ----------

func _arma_piso() -> void:
	var atlas: Texture2D = preload("res://arte/atlas-piso7.png")
	var m := _material_de(atlas)
	m.set_shader_parameter("uLuz", preload("res://arte/luz-piso7.png"))
	var g := _guia_de(atlas)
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

func _material_de(atlas: Texture2D) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/mundo_completo.gdshader") if completo else preload("res://shaders/mundo.gdshader")
	m.set_shader_parameter("uAt", atlas)
	_mats.append(m)
	return m

func _guia_de(atlas: Texture2D) -> ShaderMaterial:
	var g := ShaderMaterial.new()
	g.shader = preload("res://shaders/guia.gdshader")
	g.set_shader_parameter("uAt", atlas)
	return g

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
		m.set_shader_parameter("uProf", vp_guia.get_texture())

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
	_chispa_f = maxf(0.0, _chispa_f - dt * (1.1 if _lento_t > 0.0 else 4.0))
	_sacudon = maxf(0.0, _sacudon - dt)
	_negro = move_toward(_negro, 0.55 if hud.titulo else _negro_meta, dt * 2.5)
	var e := hud.entrada()
	hud.jefe = -1.0
	hud.cartel = ""
	hud.puede = ""
	hud.pelea = false
	if puente.unido:
		_guarda_t += crudo
		if _guarda_t > Puente.GUARDA_CADA:
			_guarda_t = 0.0
			var d := partida.a_dic()
			d.lugar = "pieza" if pieza.abierta() else zona # solo para las pruebas (herramientas/probar_entrada.js)
			puente.guarda(d)
	if pieza.abierta():
		_en_pieza(dt, e)
	else:
		_de_costado(dt, e)

func _en_pieza(dt: float, e: Dictionary) -> void:
	sonido.de_fondo(true)
	josefa.visible = false
	ramirez.visible = false
	if _negro_meta < 0.5 and not hud.titulo:
		pieza.paso(dt, e, ancho)
	if not pieza.abierta():
		return
	cam_x = pieza.centro_x() - ancho / 2.0
	_ojo = pieza.ojo + Vector3(ancho / 2.0, 0, 0)
	_pone_camaras(Vector2.ZERO)
	_luces()

func _de_costado(dt: float, e: Dictionary) -> void:
	sonido.de_fondo(false)
	sonido.centro = cam_x + ancho / 2.0
	sonido.ancho = ancho
	if hud.tapado(): # la bandolera o el tutorial: el mundo espera
		_luces()
		return
	_paso_historia(dt)
	josefa.quieta = hud.hablando() or hud.titulo or _negro_meta > 0.5
	var real := dt
	dt *= _ritmo(real)
	_pelea(e)
	if partida.linterna and not josefa.quieta:
		partida.bateria = maxf(0.0, partida.bateria - dt)
	if _cayo_t >= 0.0:
		_cayo_t += dt
	var usa := _cosa()
	if not usa.is_empty() and e.salto and not josefa.quieta:
		e.salto = false
		(usa.hace as Callable).call()
		josefa.quieta = true
	josefa.limites = _limites()
	josefa.paso(dt, e)
	_deja_estela(dt)
	if josefa.estado == "agachado" and not _dijo_tierra and not ramirez.vivo(): # una sola vez, y nunca en medio de una pelea
		_dijo_tierra = true
		hud.avisar("Mantené abajo para tirarte al piso")
	if josefa.estado in ["camina", "corre"]:
		objetos.patear(josefa.centro(), josefa.mirando, 34.0 if josefa.estado == "camina" else 70.0)
	ramirez.paso(dt, josefa.centro(), josefa.alto, zona == "7A" and not josefa.quieta and josefa.viva())
	ramirez.visible = ramirez.visible and zona == "7A"
	manchas.paso(dt)
	_polvo_techo.emitting = ramirez.modo in ["techo", "acecha"] and ramirez.visible
	_polvo_techo.position = Datos.p3(ramirez.x, Datos.TECHO + 2.0, 0.0)
	if partida.etapa == "encerrado" and zona == "7A" and not hud.hablando() and tiempo > _prox_golpe:
		_prox_golpe = tiempo + randf_range(3.0, 6.0)
		sonido.toca_en("golpe", 1515.0)
		_sacudon = 0.12
	_ascensor(dt)
	_camara(real)
	_mueve_puertas(dt)
	_luces()
	if ramirez.vivo() and zona == "7A":
		hud.jefe = float(ramirez.vida) / ajustes.r_vida
	if not josefa.quieta:
		hud.cartel = usa.get("cartel", "")
	hud.cartel_x = float(usa.get("x", 0.0)) - cam_x

## El ruido del ascensor sube por el hueco cada tanto, en todos los pisos.
func _ascensor(dt: float) -> void:
	if not partida.apagado or hud.hablando():
		return
	_prox_ascensor -= dt
	if _prox_ascensor <= 0.0:
		_prox_ascensor = randf_range(ajustes.ascensor_cada.x, ajustes.ascensor_cada.y)
		sonido.toca_en("hueco", 580.0, ajustes.ascensor_adentro if zona == "7A" else 1.0)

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
	_pone_camaras(tiembla)
	josefa.acomodar_silueta(cam_x)
	ramirez.acomodar_silueta(cam_x)
	_cerca = lerpf(_cerca, _cerca_meta, 1.0 - exp(-dt * (9.0 if _cerca_meta > _cerca else 5.0)))
	if _cerca < 1.004 and _cerca_meta == 1.0:
		_cerca = 1.0
	(pantalla.material as ShaderMaterial).set_shader_parameter("uCerca", Vector3(_cerca_en.x / ancho, _cerca_en.y / Datos.ALTO, _cerca))
	brillos.scale = Vector2(_cerca, _cerca)
	brillos.position = _cerca_en * (1.0 - _cerca) - tiembla * _cerca

# con el punto de fuga corrido: el plano de los personajes (z = 0) queda fijo y el resto se mueve en profundidad
func _pone_camaras(tiembla: Vector2) -> void:
	for q: Camera3D in [cam, cam_guia]:
		q.position = Vector3(cam_x + tiembla.x + _ojo.x, -_ojo.y + tiembla.y, 400.0)
		var cerca := 60.0
		q.set_frustum(Datos.ALTO * cerca / 400.0, Vector2(ancho / 2.0 - _ojo.x, _ojo.y - Datos.ALTO / 2.0) * cerca / 400.0, cerca, 1200.0)

func _mueve_puertas(dt: float) -> void:
	for g in _grupos:
		var meta := 0.0
		match g.tipo:
			"puerta7B": meta = 1.5 if partida.puerta_b else 0.0
			"puerta7A": meta = -1.15 if partida.puerta_a else 0.0
			"banio": meta = -1.9 if partida.banio else 0.0
			"llaves":
				(g.nodo as Node3D).visible = not partida.llaves
				continue
			_: continue
		g.a += (meta - g.a) * minf(1.0, dt * g.vel)
		(g.nodo as Node3D).rotation.y = g.a

func _luces() -> void:
	if pieza.abierta():
		_luces_pieza()
		return
	var c := ajustes
	var pila := _pila()
	var l := josefa.lampara
	var a := -l.z
	var lp := PackedVector4Array()
	var lc := PackedVector4Array()
	var pone := func(p: Vector3, r: float, k: Vector3, w: float) -> void:
		if lp.size() < 8:
			lp.append(Vector4(p.x - cam_x, p.y, p.z, r))
			lc.append(Vector4(k.x, k.y, k.z, w))
	var col := c.linterna_color * sqrt(pila)
	pone.call(Vector3(l.x, l.y - 6.0, -20), 92.0, col * 0.75, 1.0) # lo que rebota cerca de ella
	var d := Vector3(cos(a), sin(a), c.hacia_fondo)
	var largo := minf(minf((Datos.PISO - l.y) / d.y if d.y > 0.01 else 1e9, (Datos.TECHO - l.y) / d.y if d.y < -0.01 else 1e9), minf(Datos.FONDO / d.z, 240.0)) * 0.92
	var f := maxf(0.0, 1.0 - largo / 330.0) * 0.9
	if f > 0.03: # y lo que rebota donde pega el haz
		pone.call(Vector3(l.x + d.x * largo, l.y + d.y * largo - 4.0, d.z * largo - 8.0), 130.0, Vector3(col.x * 0.55, col.y * 0.5, col.z * 0.42) * f, 1.0)
	if fogonazo > 0.0:
		var b := josefa.boca()
		pone.call(Vector3(b.x, b.y, -12), 260.0, Vector3(5, 3.6, 2) * fogonazo, 1.0)
	if _chispa_f > 0.0:
		pone.call(Vector3(_chispa_en.x, _chispa_en.y, -26), 150.0, Vector3(2.4, 2.0, 1.5) * _chispa_f, 0.0)
	if zona == "piso":
		pone.call(Vector3(890, 103, Datos.FONDO - 16.0), 150.0, Vector3(0.34, 1.5, 0.78) * c.cartel_salida, 0.5)
		if partida.puerta_a:
			pone.call(Vector3(755, 150, Datos.FONDO + 20.0), 90.0, Vector3(0.2, 0.7, 0.32), 0.3)
	else:
		pone.call(Vector3(1440, 160, 60), 70.0, Vector3(0.1, 0.42, 0.2), 0.0)
		if partida.banio:
			pone.call(Vector3(1515, 140, Datos.FONDO + 40.0), 120.0, Vector3(0.3, 1, 0.45), 0.3)
	if ramirez.visible and (ramirez.vivo() or ramirez.modo == "rendido"): # la masa de la espalda alumbra apenas lo que tiene cerca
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
	var n := {"uEye": _ojo, "uR": Vector2(ancho, Datos.ALTO), "uT": tiempo, "uCamX": cam_x, "uLamp": Vector4(l.x - cam_x, l.y, a, c.linterna_fuerza * pila), "uLampC": col,
		"uMuro": Vector4(450 - cam_x, 474 - cam_x, 1.0 if partida.puerta_b else 0.0, 122) if zona == "piso" else Vector4.ZERO, "uMuroP": Vector2(-400, 14), "uLim": lim - Vector2(cam_x, cam_x),
		"uVen": v, "uLunaD": c.luna_dir, "uLunaC": c.luna_color, "uDer": 0.3, "uDerA": 0.95, "uLp": lp, "uLc": lc, "uAmb": c.ambiente, "uCie": c.cielo, "uRebote": c.rebote, "uRincon": c.rincones, "uLampK": Vector2(c.linterna_largo, c.hacia_fondo),
		"uVol": Vector4(c.luna_volumen, 0, 0, 0.1), "uFlo": c.linterna_volumen, "uHurt": clampf((josefa.inmune - 0.5) / 0.6, 0.0, 1.0), "uFlash": fogonazo, "uNegro": _negro, "uZF": Datos.FONDO, "uLampZ": 0.0, "uLampA": 1.0, "uHondo": 0.5, "uSombra": c.linterna_sombra, "TECHO": Datos.TECHO}
	for k: String in n:
		_todos(k, n[k])
	($Aire/Aire.material as ShaderMaterial).set_shader_parameter("uLampK", Vector2(c.linterna_aire, c.hacia_fondo))

## Cuánto le da el haz de la linterna a un punto del plano de los personajes, de 0 a 1.
func alumbra(p: Vector2) -> float:
	var l := josefa.lampara
	var v := p - Vector2(l.x, l.y)
	var fuera := absf(angle_difference(v.angle(), -l.z))
	return _pila() * smoothstep(0.34, 0.12, fuera) * clampf(1.0 - v.length() / ajustes.linterna_largo, 0.0, 1.0)

## Cuánto alumbra la linterna: con poca pila titila y se va apagando, pero nunca del todo.
func _pila() -> float:
	if not partida.linterna:
		return 0.0
	var f := partida.bateria / ajustes.bateria
	if f > ajustes.bateria_baja:
		return 1.0
	return maxf(ajustes.bateria_minimo, f / ajustes.bateria_baja) * (0.25 if sin(tiempo * 23.0) * sin(tiempo * 7.3) > 0.55 else 1.0)

func _luces_pieza() -> void:
	var c := ajustes
	var lp := PackedVector4Array()
	var lc := PackedVector4Array()
	for q: Array in pieza.luces():
		var p: Vector3 = q[0]
		var k: Vector3 = q[2]
		lp.append(Vector4(p.x + ancho / 2.0, p.y, p.z, q[1]))
		lc.append(Vector4(k.x, k.y, k.z, 0.0))
	while lp.size() < 8:
		lp.append(Vector4.ZERO)
		lc.append(Vector4.ZERO)
	var v: Vector4 = Pieza.VENTANA[pieza.cual]
	v.x += ancho / 2.0
	var l := pieza.linterna()
	var n := {"uEye": _ojo, "uR": Vector2(ancho, Datos.ALTO), "uT": tiempo, "uCamX": cam_x, "uLamp": Vector4(l.x + ancho / 2.0, l.y, l.z, c.linterna_fuerza * 1.15 * _pila()), "uLampC": c.linterna_color,
		"uMuro": Vector4.ZERO, "uLim": Vector2(-1000, 2000), "uVen": v, "uLunaD": c.luna_dir, "uLunaC": c.luna_color * (0.8 if pieza.cual == "josefa" else 0.55), "uDer": 0.45, "uDerA": 0.8, "uLp": lp, "uLc": lc, "uAmb": pieza.ambiente(), "uCie": c.cielo * 0.6,
		"uRebote": c.rebote, "uRincon": c.rincones, "uLampK": Vector2(1000, l.w), "uLampZ": Pieza.LINTERNA_Z, "uLampA": 0.36, "uHondo": 1.0, "uSombra": 0.0, "uVol": Vector4(c.luna_volumen * 0.16, 0, 0, 0.1), "uFlo": 0.0, "uHurt": 0.0, "uFlash": 0.0, "uNegro": _negro, "uZF": Pieza.FONDO, "TECHO": Pieza.TECHO}
	for k: String in n:
		_todos(k, n[k])

# ---------- lo que pasa ----------

func _limites() -> Vector2:
	if zona == "7A":
		return Vector2(994, 1534)
	return Vector2(6, 890 if partida.puerta_b else 426)

func _di(clave: String) -> Callable:
	return hud.decir.bind(clave)

## Lo que se puede usar parada donde está.
func _cosa() -> Dictionary:
	if josefa.alto > 0.0 or not josefa.viva() or josefa.tirada() or ramirez.modo in ["caemuerto", "rendido", "muere"]:
		return {}
	var p := partida
	if zona == "7A" and ramirez.vivo(): # en medio de la pelea lo único que se usa es la puerta
		return {"x": 1016, "cartel": "SALIR", "hace": _sale_7a} if absf(josefa.centro() - 1016.0) < 11.0 else {}
	var l := [["piso", 42, "PIEZA", _di("c3Pieza")], ["piso", 145, "VENTANA", _di("c3Ventana2d")], ["piso", 228, "TELE", _di("c3Tele2d")], ["piso", 281, "BIBLIOTECA", _di("c3Biblio2d")],
		["piso", 319, "BAÑO", _una_vez.bind("botiquin", "c3Botiquin", "c3BanoVacio", func() -> void: p.botiquines += 1)],
		["piso", 354, "HELADERA", _una_vez.bind("agua", "c3Heladera", "c3HeladeraOtra", func() -> void: p.vida = minf(ajustes.vida, p.vida + ajustes.agua_cura))],
		["piso", 398, "CAJÓN", _una_vez.bind("pilas", "c3Pilas", "c3CajonVacio", func() -> void: p.pilas += 1)],
		["piso", 580, "ASCENSOR", func() -> void: sonido.toca_en("ascensor", 580.0); hud.decir("c3Ascensor")],
		["piso", 644, "MATAFUEGOS", _di("c3Matafuegos")], ["piso", 694, "CARTELERA", func() -> void: sonido.toca("papel"); hud.decir("c3Cartelera")],
		["piso", 890, "ESCALERA", _escalera],
		["7A", 1016, "SALIR", _sale_7a], ["7A", 1048, "UNIFORME", _di("c3A7Uniforme")], ["7A", 1215, "VENTANA", _di("c3VgVentana")], ["7A", 1266, "DIPLOMA", _di("c3A7Diploma")], ["7A", 1304, "HELADERA", _di("c3A7Heladera")]]
	if not p.llaves:
		l.append(["piso", 434, "LLAVES", func() -> void: p.llaves = true; sonido.toca("agarra"); hud.decir("c3Llaves")])
	if not p.puerta_b:
		l.append(["piso", 447, "PUERTA", _puerta_7b])
	if p.etapa == "nada" or p.puerta_a:
		l.append(["piso", 755, "ENTRAR" if p.puerta_a else "TOCAR", _puerta_7a])
	if p.etapa != "vivo":
		l.append(["7A", 1455, "PIEZA", _pieza_ramirez])
		l.append(["7A", 1515, "BAÑO", (func() -> void: sonido.toca_en("golpe", 1515.0); _sacudon = 0.25; hud.decir("c3A7BanoCerrado")) if p.etapa == "encerrado" else _di("c3A7Bano")])
	var mejor := {}
	var cerca := 11.0
	for s: Array in l:
		var d := absf(josefa.centro() - s[1])
		if s[0] == zona and d < cerca:
			cerca = d
			mejor = {"x": s[1], "cartel": s[2], "hace": s[3]}
	return mejor

func _una_vez(que: String, primera: String, otra: String, da: Callable) -> void:
	if partida.hecho.get(que, false):
		hud.decir(otra)
		return
	partida.hecho[que] = true
	da.call()
	sonido.toca("agarra")
	hud.decir(primera)

func _cambia_arma() -> void:
	if josefa.apunta or josefa.quieta or not josefa.viva():
		return
	if not partida.pistola:
		hud.avisar("NO TENGO ARMA")
		return
	partida.armada = not partida.armada
	sonido.toca("amartilla" if partida.armada else "aire")
	hud.avisar("PISTOLA EN MANO" if partida.armada else "A LOS PUÑOS")

func _golpe(desde: float, dir: int, g: Dictionary) -> void:
	var llega: float = g.llega + (ajustes.barreta_llega if partida.barreta else 0.0)
	if zona == "7A" and ramirez.vivo() and ramirez.en_el_piso():
		var dx := (ramirez.x - desde) * dir
		if dx > -6.0 and dx < llega + 24.0:
			ramirez.herir(g.saca + (ajustes.barreta_saca if partida.barreta else 0), Vector2(ramirez.x - dir * 10.0, Datos.PISO - 24.0), dir, g.pose == "ppatada")
			_chispa(ramirez.x - dir * 14.0, 0.5)
			josefa.acierto()
			sonido.toca_en("impacto", ramirez.x)
			_clavado_t = 0.08 if g.pose == "ppatada" else 0.045
			_sacudon = maxf(_sacudon, 0.2 if g.pose == "ppatada" else 0.1)
			return
	if g.pose == "ppatada" and objetos.golpe(desde + dir * llega * 0.6, dir, g.empuja): # la patada también corre lo que hay tirado
		sonido.toca_en("cosa", desde + dir * llega * 0.6, 0.6, 0.8)

# ---------- la pelea ----------

## A qué velocidad va todo en este cuadro: se clava un instante cuando un golpe pega y va lento en el esquive a tiempo y en el remate.
func _ritmo(dt: float) -> float:
	_clavado_t = maxf(0.0, _clavado_t - dt)
	_lento_t = maxf(0.0, _lento_t - dt)
	return 0.0 if _clavado_t > 0.0 else ajustes.lento if _lento_t > 0.0 else 1.0

## Le dice a Josefa dónde está Ramírez y ofrece el contragolpe o el remate cuando se puede.
func _pelea(e: Dictionary) -> void:
	var hay := zona == "7A" and ramirez.visible
	hud.pelea = hay and ramirez.vivo() and not josefa.quieta
	var d := absf(ramirez.x - josefa.centro())
	josefa.rival = ramirez.x if hay and ramirez.en_el_piso() else INF
	josefa.rival_abierto = hay and ramirez.abierto() and d < 95.0
	hud.marca_x = ramirez.x - cam_x
	if josefa.quieta or not josefa.viva():
		return
	if josefa.rival_abierto and josefa.estado != "contra":
		hud.puede = "CONTRA"
	elif hay and ramirez.modo == "rendido" and d < ajustes.remate_cerca and josefa.alto <= 0.0 and not josefa.tirada() and josefa.estado not in ["vaarematar", "remate"]:
		hud.puede = "REMATAR"
		if e.accion_toco:
			_remata()

func _remata() -> void:
	hud.puede = ""
	var lado := 1 if josefa.centro() > ramirez.x else -1
	var x := ramirez.x + lado * Josefa.REMATE_LEJOS
	if x > 1550.0 or x < 1010.0: # contra la pared no entra: va del otro lado
		lado = -lado
		x = ramirez.x + lado * Josefa.REMATE_LEJOS
	ramirez.cara = lado
	ramirez.t = 0.0 # que no se muera justo ahora
	josefa.rematar(x, -lado)
	_cerca_en = Vector2(clampf((ramirez.x + x) / 2.0 - cam_x, 0.0, ancho), 176.0)
	_cerca_meta = ajustes.remate_zoom

func _remato(con_tiro: bool) -> void:
	if con_tiro:
		fogonazo = 1.0
		objetos.casquillo(josefa.boca(), josefa.mirando)
	else:
		sonido.toca_en("golpe", ramirez.x)
	ramirez.rematado()
	_chispa(ramirez.x, 1.0)
	_clavado_t = 0.12
	_lento_t = 0.75
	_luego(0.95, func() -> void: _cerca_meta = 1.0)

func _chispa(x: float, fuerza: float) -> void:
	_chispa_en = Vector2(x, Datos.PISO - 34.0)
	_chispa_f = fuerza

func _esquivo() -> void:
	if zona == "7A" and ramirez.por_pegar(josefa.centro()):
		ramirez.le_esquivaron()
		_lento_t = 0.4
		sonido.toca_en("aire", ramirez.x, 1.0, 0.55)

func _contragolpe(con_tiro: bool) -> void:
	if not ramirez.vivo() or not ramirez.en_el_piso():
		return
	_lento_t = 0.0
	if con_tiro:
		fogonazo = 0.75
		objetos.casquillo(josefa.boca(), josefa.mirando)
	ramirez.contragolpe(ajustes.contra_tiro if con_tiro else ajustes.contra_saca + (ajustes.barreta_saca if partida.barreta else 0), josefa.mirando)
	sonido.toca_en("impacto", ramirez.x)
	sonido.toca_en("golpe", ramirez.x, 0.7)
	_chispa(ramirez.x - josefa.mirando * 14.0, 0.8)
	_clavado_t = 0.11
	_sacudon = maxf(_sacudon, 0.32)

func _deja_estela(dt: float) -> void:
	for i in range(estela.size() - 1, -1, -1):
		estela[i].vida -= dt
		if estela[i].vida <= 0.0:
			estela.remove_at(i)
	_estela_t -= dt
	if josefa.esquivando() and _estela_t <= 0.0:
		_estela_t = 0.05
		estela.append({"en": josefa.esquina, "cuadro": josefa.cuadro, "espejo": josefa.espejo, "vida": 0.28})

func _luego(s: float, f: Callable) -> void:
	get_tree().create_timer(s).timeout.connect(f)

## Lo que sigue de la historia: cuenta solo mientras se juega, no durante un diálogo o la tarjeta de la pistola.
func _despues(s: float, f: Callable) -> void:
	_por_pasar.append([s, f])

func _paso_historia(dt: float) -> void:
	if hud.hablando():
		return
	for q: Array in _por_pasar.duplicate():
		q[0] -= dt
		if q[0] <= 0.0:
			_por_pasar.erase(q)
			(q[1] as Callable).call()

func _puerta_7b() -> void:
	if not partida.llaves:
		sonido.toca("puerta-cerrada")
		hud.decir("c3PuertaLlave")
		return
	partida.puerta_b = true
	sonido.toca("puerta-abre")
	hud.decir("c3Pasillo")

func _escalera() -> void:
	if not partida.pistola:
		hud.decir("c3EscaleraNo")
	elif partida.piso6:
		_baja()
	else:
		hud.decir("c3Escalera", _baja)

func _baja() -> void:
	partida.piso6 = true
	sonido.toca("puerta-abre")
	_negro_meta = 1.0
	_luego(0.5, func() -> void:
		if puente.unido:
			puente.sale(partida.a_dic())
		else: # suelta, sin el resto del juego: hasta acá
			hud.avisar("El piso 6 sigue en el juego completo")
			_negro_meta = 0.0)

func _puerta_7a() -> void:
	if partida.puerta_a:
		_cambia("7A", 1004, 1)
		return
	partida.etapa = "toco"
	sonido.toca("toca")
	hud.decir("c3Toca", _despues.bind(1.8, hud.decir.bind("c3Toca2", _despues.bind(0.6, func() -> void:
		partida.puerta_a = true
		partida.etapa = "adentro"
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
		if a == "7A" and partida.etapa == "vivo": # si salió en medio de la pelea, él vuelve a su lugar
			ramirez.reiniciar()
		if a == "7A" and partida.etapa == "adentro":
			partida.etapa = "encerrado"
			_prox_golpe = tiempo + 2.5
			_luego(0.5, hud.decir.bind("c3Entra7A")))

func _pieza_ramirez() -> void:
	sonido.toca("puerta-abre")
	_negro_meta = 1.0
	_luego(0.45, func() -> void:
		pieza.entrar("ramirez")
		_negro_meta = 0.0
		if not partida.visto.get("deptoVigilador", false):
			partida.visto.deptoVigilador = true
			hud.decir("c3DeptoVigi"))

func _sale_de_pieza() -> void:
	var de := pieza.cual
	sonido.toca("puerta-cierra")
	_negro_meta = 1.0
	_luego(0.45, func() -> void:
		pieza.cual = ""
		hud.soltar()
		_negro_meta = 0.0
		if de == "josefa":
			josefa.reiniciar(30.0)
			josefa.mirando = 1
			cam_x = 0.0
			hud.decir("c3Living")
			return
		josefa.reiniciar(1455.0 - 22.0)
		josefa.mirando = -1
		cam_x = 1455.0 - ancho / 2.0
		if partida.pistola and not partida.visto.get("tutorial", false):
			partida.visto.tutorial = true
			hud.tutorial()
		if partida.etapa == "encerrado" and partida.pistola: # el baño quedó abierto
			partida.banio = true
			josefa.mirando = 1
			sonido.toca_en("puerta-abre", 1515.0)
			hud.decir("c3BanoAbierto", _despues.bind(0.5, _sale_ramirez)))

func _sale_ramirez() -> void:
	partida.etapa = "vivo"
	sonido.toca_en("portazo", 1515.0)
	sonido.toca("golpe-musica")
	sonido.musica("ramirez")
	_sacudon = 0.5
	ramirez.aparece()
	hud.avisar("¡RAMÍREZ!")

func _disparo(desde: Vector2, angulo: float) -> void:
	fogonazo = 0.75
	_sacudon = maxf(_sacudon, 0.12)
	var dir := Vector2(cos(angulo) * josefa.mirando, -sin(angulo))
	objetos.casquillo(desde, josefa.mirando)
	var lim := Vector2(450 if zona == "piso" and not partida.puerta_b else 1560 if zona == "7A" else 920, 0)
	var p := desde
	var d := 0.0
	while d < ajustes.alcance_tiro:
		p = desde + dir * d
		if p.y > Datos.PISO or p.y < Datos.TECHO or p.x > lim.x:
			break
		if zona == "7A" and ramirez.vivo() and ramirez.caja().has_point(p):
			ramirez.herir(ajustes.danio_cerca if d < 50.0 else ajustes.danio_lejos, p, josefa.mirando)
			sonido.toca_en("impacto", ramirez.x)
			break
		if objetos.tiro(p, dir):
			break
		d += 2.0
	brillos.tiros.append({"a": desde, "b": p, "d": dir, "vida": 0.09})

func _revienta(x: float) -> void:
	_sacudon = 0.9
	for s: String in ["revienta", "salpica", "impacto"]:
		sonido.toca_en(s, x)
	manchas.salpica(x, Datos.PISO - 26.0, 260, 1.7)
	manchas.salpica(x, Datos.PISO - 36.0, 60, 2.4)
	manchas.charco(x)
	objetos.empujar(x, 210.0)

func _murio() -> void:
	partida.etapa = "muerto"
	partida.visto.cadaver = ramirez.x
	sonido.musica("miedo")
	_despues(1.6, hud.decir.bind("c3VigiMuerto"))

func _cayo() -> void:
	partida.vidas -= 1
	_cayo_t = 0.0
	var v := partida.vidas
	hud.avisar("TE ALCANZARON · " + ("sin vidas · tocá para empezar de nuevo" if v <= 0 else ("queda 1 vida" if v == 1 else "quedan %d vidas" % v) + " · tocá para volver"), true)

## Vuelve en la entrada del 7 A, con Ramírez entero. Sin vidas, arranca otra vez con las tres.
func _vuelve() -> void:
	_cayo_t = -1.0
	_por_pasar.clear()
	_negro_meta = 1.0
	_luego(0.45, func() -> void:
		var de_cero := partida.vidas <= 0
		if de_cero:
			partida.vidas = ajustes.vidas
			partida.bateria = maxf(partida.bateria, ajustes.bateria * 0.5)
		partida.vida = ajustes.vida
		partida.balas = maxi(partida.balas, 10 if de_cero else ajustes.balas_minimas)
		hud.avisar("")
		hud.soltar()
		josefa.reiniciar(1004.0 - 22.0 if zona == "7A" else 480.0)
		josefa.mirando = 1
		ramirez.reiniciar()
		objetos.reiniciar()
		cam_x = 980.0
		_negro_meta = 0.0
		if de_cero:
			hud.decir("c3Reinicio"))
