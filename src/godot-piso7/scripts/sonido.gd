class_name Sonido
extends Node
## Efectos y música. Los efectos son las grabaciones de Cris y los sintetizados del juego de siempre, grabados con su volumen,
## su reverberación y su eco por herramientas/grabar_sonidos.js: vol 1 es como suenan ahí.
## Los que tienen varias tomas se llaman nombre-0, nombre-1...

## Cuánto cambian el tono y el volumen de una vez a la otra.
const VARIA := {"paso-camina": [0.06, 0.15], "paso-corre": [0.06, 0.15], "mutado-paso": [0.1, 0.2], "pisa": [0.08, 0.15], "pasos-escalera": [0.05, 0.1], "aire": [0.08, 0.15], "impacto": [0.08, 0.12], "golpe": [0.06, 0.12],
	"herida": [0.04, 0.0], "casquillo": [0.06, 0.1], "pistola": [0.02, 0.0], "mutado-chilla": [0.05, 0.0], "mutado-sisea": [0.05, 0.0],
	"grune": [0.06, 0.0], "nelida": [0.05, 0.0], "muere": [0.06, 0.0], "gordo": [0.05, 0.0], "chapoteo": [0.1, 0.2], "monstruo": [0.05, 0.0], "revolver": [0.02, 0.0]}

signal sono(nombre: String, lado: float) ## para las pruebas

var ajustes: Ajustes
var centro := 0.0 ## la x del medio de la pantalla y su ancho, para saber de qué lado viene cada cosa
var ancho := 384.0
var _voces: Array[AudioStreamPlayer] = []
var _voces_lado: Array[AudioStreamPlayer2D] = []
var _tomas := {}
var _traidos := {}
var _siguen := {} ## nombre -> [quien lo toca, cuánto falta para callarlo]
var _ultima := {}
var _por_cargar: Array[AudioStream] = []
var _musica: AudioStreamPlayer
var _baja := 1.0 ## cuánto queda de la música cuando algo tiene que oírse por encima
var _despeja := 0.0 ## cuánto más queda baja del todo, para que se oiga algo
var _desde := 0.0 ## desde qué segundo arranca el tema
var _tema := ""
var _con_musica := true
var _en_pieza := false
var _prueba: JavaScriptObject
var _noche: AudioStreamPlayer ## el fondo de la portada
var _con_noche := false
var _nivel := 0.0
var _niveles: Array = Datos.json("res://datos/menu-nivel.json") ## qué tan fuerte es la música del menú, cada cuarto de segundo

func _ready() -> void:
	for i in 8:
		var v := AudioStreamPlayer.new()
		add_child(v)
		_voces.append(v)
	for i in 18:
		var v := AudioStreamPlayer2D.new()
		v.max_distance = 100000.0
		v.attenuation = 0.0
		v.panning_strength = 2.0 # así, en el borde de la pantalla llega del todo a un lado
		add_child(v)
		_voces_lado.append(v)
	trae()
	var fondo := AudioStreamPlayer.new() # el viento de la noche, bajito, siempre
	fondo.stream = _tomas.fondo[0]
	(fondo.stream as AudioStreamOggVorbis).loop = true
	add_child(fondo)
	fondo.play()
	if OS.has_feature("web") and bool(JavaScriptBridge.eval("/[?&]prueba/.test(location.search)")):
		_para_pruebas()

## Suma los sonidos que ya se bajaron: al principio, los del menú; después, todos.
func trae() -> void:
	for f in ResourceLoader.list_directory("res://sonidos"):
		if _traidos.has(f):
			continue
		_traidos[f] = true
		var s: AudioStream = load("res://sonidos/" + f)
		var n := f.get_basename()
		var toma := n.get_slice("-", n.get_slice_count("-") - 1)
		if toma.is_valid_int():
			n = n.trim_suffix("-" + toma)
		if not _tomas.has(n):
			_tomas[n] = []
		_tomas[n].append(s)
		_por_cargar.append(s)
	set_process(true)
	_pone_musica()

## Con ?prueba en la dirección, herramientas/probar_sonidos.js hace sonar cada cosa desde el navegador.
func _para_pruebas() -> void:
	var w := JavaScriptBridge.get_interface("window")
	_prueba = JavaScriptBridge.create_callback(func(a: Array) -> void:
		if a[0] == "calla":
			for v: Node in _voces + _voces_lado:
				v.stop()
		elif _tomas.has(a[0]):
			toca_en(a[0], centro + float(a[1]) * ancho * 0.5, float(a[2])))
	w.piso7Sonidos = JSON.stringify(_tomas.keys())
	w.piso7Suena = _prueba

## En la web cada sonido se prepara la primera vez que se usa: se hace de a uno por cuadro al empezar, así no traba en medio del juego.
func _process(_dt: float) -> void:
	if _por_cargar.is_empty() or not OS.has_feature("web"):
		set_process(false)
		return
	var s: AudioStream = _por_cargar.pop_back()
	if s.can_be_sampled() and not AudioServer.is_stream_registered_as_sample(s):
		AudioServer.register_stream_as_sample(s)

## Si ya se bajó: en la portada todavía falta lo de los capítulos.
func tiene(nombre: String) -> bool:
	return _tomas.has(nombre)

func _toma(nombre: String) -> AudioStream:
	var l: Array = _tomas.get(nombre, [])
	if l.is_empty():
		push_error("falta el sonido " + nombre)
		return null
	var i := randi() % l.size()
	if l.size() > 1 and i == _ultima.get(nombre, -1):
		i = (i + 1 + randi() % (l.size() - 1)) % l.size()
	_ultima[nombre] = i
	return l[i]

func _suena(v: Node, nombre: String, vol: float, tono: float) -> void:
	var c: Array = VARIA.get(nombre, [0.0, 0.0])
	v.stream = _toma(nombre)
	v.set_meta("que", nombre)
	v.volume_linear = vol * (1.0 + randf_range(-c[1], c[1]))
	v.pitch_scale = tono * (1.0 + randf_range(-c[0], c[0]))
	v.play()

## Una voz libre; si no hay, la que empezó hace más.
func _libre(voces: Array) -> Node:
	var v: Node = voces[0]
	for q: Node in voces:
		if not q.playing:
			v = q
			break
	voces.erase(v)
	voces.append(v)
	return v

## Suena al medio: el menú, las piezas y lo que Josefa tiene en la mano.
func toca(nombre: String, vol := 1.0, tono := 1.0) -> void:
	sono.emit(nombre, 0.0)
	_suena(_libre(_voces), nombre, vol, tono)

## Suena del lado de la pantalla en que está x (en x del piso).
func toca_en(nombre: String, x: float, vol := 1.0, tono := 1.0) -> void:
	var lado := clampf((x - centro) / (ancho * 0.5), -1.0, 1.0) * ajustes.de_costado
	sono.emit(nombre, lado)
	var v: AudioStreamPlayer2D = _libre(_voces_lado)
	var r := get_viewport().get_visible_rect().size
	v.global_position = get_viewport().canvas_transform.affine_inverse() * Vector2(r.x * (0.5 + lado * 0.5), r.y * 0.5)
	_suena(v, nombre, vol * 2.0 / (1.0 + absf(lado)), tono) # Godot reparte el volumen entre los dos lados: al medio queda igual que sin lado

## Corta lo que quede sonando de eso: el tiro que sigue tapa la cola del anterior, y una ráfaga no se queda con todas las voces.
func corta(nombre: String) -> void:
	for v: Node in _voces_lado:
		if v.playing and v.get_meta("que", "") == nombre:
			v.stop()

## Un sonido largo que sigue mientras se lo pida en cada cuadro: el volumen cambia con la distancia.
func sigue(nombre: String, x: float, vol: float, tono := 1.0) -> void:
	if not _siguen.has(nombre):
		var v := AudioStreamPlayer2D.new()
		v.max_distance = 100000.0
		v.attenuation = 0.0
		v.panning_strength = 2.0
		var s: AudioStreamOggVorbis = _toma(nombre).duplicate()
		s.loop = true
		v.stream = s
		add_child(v)
		_siguen[nombre] = [v, 0.0]
	var q: Array = _siguen[nombre]
	var lado := clampf((x - centro) / (ancho * 0.5), -1.0, 1.0) * ajustes.de_costado
	var r := get_viewport().get_visible_rect().size
	(q[0] as Node2D).global_position = get_viewport().canvas_transform.affine_inverse() * Vector2(r.x * (0.5 + lado * 0.5), r.y * 0.5)
	q[0].volume_linear = vol * 2.0 / (1.0 + absf(lado))
	q[0].pitch_scale = tono
	q[1] = 0.15
	if not q[0].playing:
		sono.emit(nombre, lado)
		q[0].play()

## Cambia de tema con un fundido, como en el juego de siempre: la del capítulo vuelve despacio y la de la pelea entra de golpe.
## `desde`: el segundo del tema por donde arranca.
func musica(tema: String, desde := 0.0) -> void:
	if tema == _tema:
		return
	_tema = tema
	_desde = desde
	_baja = 1.0
	if _musica:
		var vieja := _musica
		_musica = null
		var b := create_tween()
		b.tween_method(func(v: float) -> void: vieja.volume_linear = maxf(0.0, v), vieja.volume_linear, 0.0, 1.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)
		b.tween_callback(vieja.queue_free)
	_pone_musica()

## Otro tema que lleva adentro la misma música y sigue donde iba este: se oye como si se le sumara algo, sin corte.
## `empieza`: el segundo de este donde arranca la vuelta que comparten; `vuelta`: lo que dura.
func se_suma(tema: String, empieza: float, vuelta: float) -> void:
	musica(tema, fposmod(_musica.get_playback_position() + AudioServer.get_time_since_last_mix() - empieza, vuelta) if _musica else 0.0)

func _pone_musica() -> void:
	var ruta := "res://musica/%s.mp3" % _tema
	if _tema == "" or _musica or not ResourceLoader.exists(ruta): # si todavía no se bajó, entra cuando llega
		return
	var s: AudioStreamMP3 = load(ruta)
	s.loop = true
	_musica = AudioStreamPlayer.new()
	_musica.stream = s
	_musica.volume_linear = 0.0
	_musica.set_meta("entra", 0.4 if _tema in ["ramirez", "horda", "lacrimosa"] else 3.0)
	add_child(_musica)
	_musica.play(_desde)

## La noche de la portada: suena debajo de la música y baja cuando la música sube.
func noche(si: bool) -> void:
	_con_noche = si
	if si and _noche == null:
		_noche = AudioStreamPlayer.new()
		_noche.stream = load("res://musica/noche.mp3")
		(_noche.stream as AudioStreamMP3).loop = true
		_noche.volume_linear = 0.0
		add_child(_noche)
		_noche.play()

func _paso_noche(dt: float) -> void:
	if _noche == null:
		return
	var suena := _musica and _tema == "menu"
	var n: float = _niveles[int(_musica.get_playback_position() * 4.0) % _niveles.size()] if suena else 0.0
	_nivel = lerpf(_nivel, n, 1.0 - exp(-dt / (0.35 if n > _nivel else 1.6)))
	var va := ajustes.noche_vol * (1.0 - ajustes.noche_baja.y * minf(1.0, _nivel / ajustes.noche_baja.x)) if _con_noche and _con_musica else 0.0
	_noche.volume_linear = move_toward(_noche.volume_linear, va, dt * (0.25 if va > 0.0 else 0.4))
	if not _con_noche and _noche.volume_linear <= 0.0:
		_noche.queue_free()
		_noche = null

func _physics_process(dt: float) -> void: # el volumen de la música: entra de a poco, baja adentro de las piezas y se apaga con el botón
	_paso_noche(dt)
	_despeja = maxf(0.0, _despeja - dt)
	for q: Array in _siguen.values():
		q[1] -= dt
		if q[1] <= 0.0 and q[0].playing:
			q[0].stop()
	if _musica == null:
		return
	var meta := (ajustes.musica_vol * _baja * (ajustes.musica_despeja if _despeja > 0.0 else 1.0) * (ajustes.musica_pieza if _en_pieza else 1.0)) if _con_musica else 0.0
	var v := _musica.volume_linear
	var entra: float = _musica.get_meta("entra")
	if entra > 0.0:
		_musica.set_meta("entra", 0.0 if v >= meta * 0.99 else entra)
		_musica.volume_linear = move_toward(v, meta, ajustes.musica_vol * dt / entra)
	else:
		_musica.volume_linear = lerpf(v, meta, 1.0 - exp(-dt / 0.3))

## La música sigue, más baja: 1 es como siempre. Vale hasta que cambia el tema.
func baja(cuanto: float) -> void:
	_baja = cuanto

## Por un momento, la música y lo que esté sonando de esos nombres bajan para que se oiga otra cosa.
func despeja(cuanto: float, tapan: Array[String]) -> void:
	_despeja = cuanto
	if _musica:
		_musica.volume_linear *= ajustes.musica_despeja
	for v: Node in _voces + _voces_lado:
		if v.playing and v.get_meta("que", "") in tapan:
			create_tween().tween_property(v, "volume_linear", v.volume_linear * ajustes.musica_despeja, 0.05)

## En las piezas la música baja a un segundo plano.
func de_fondo(si: bool) -> void:
	_en_pieza = si

func suena_musica() -> bool:
	return _con_musica

## Corta todo en el acto, sin fundido.
func calla() -> void:
	musica("")
	for v: Node in find_children("*", "", true, false):
		if v is AudioStreamPlayer or v is AudioStreamPlayer2D:
			v.stop()

func con_musica(si: bool) -> void:
	_con_musica = si
