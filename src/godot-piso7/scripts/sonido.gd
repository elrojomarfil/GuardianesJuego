class_name Sonido
extends Node
## Efectos y música. Los efectos son las grabaciones de Cris y los golpes sintetizados del juego.

var _voces: Array[AudioStreamPlayer] = []
var _cache := {}
var _musica := AudioStreamPlayer.new()
var _tema := ""
var _con_musica := true

func _ready() -> void:
	for i in 14:
		var v := AudioStreamPlayer.new()
		add_child(v)
		_voces.append(v)
	add_child(_musica)

func _trae(nombre: String) -> AudioStream:
	if not _cache.has(nombre):
		for e: String in ["mp3", "wav"]:
			var r := "res://sonidos/%s.%s" % [nombre, e]
			if ResourceLoader.exists(r):
				_cache[nombre] = load(r)
	return _cache.get(nombre)

## vol: 1 es como está grabado. desde/dura: un pedazo, en segundos.
func toca(nombre: String, vol := 1.0, tono := 1.0, desde := 0.0, dura := 0.0) -> void:
	var s := _trae(nombre)
	if s == null:
		return
	var v := _voces[0]
	for q in _voces:
		if not q.playing:
			v = q
			break
	v.stream = s
	v.volume_db = linear_to_db(vol)
	v.pitch_scale = tono
	v.play(desde)
	if dura > 0.0:
		var clave := Time.get_ticks_usec()
		v.set_meta("clave", clave)
		get_tree().create_timer(dura).timeout.connect(func() -> void:
			if v.get_meta("clave", 0) == clave:
				v.stop())
	else:
		v.set_meta("clave", 0)

## Un pedazo al azar de una grabación larga (pasos, gruñidos).
func pedazo(nombre: String, dura: float, vol := 1.0, tono := 1.0) -> void:
	var s := _trae(nombre)
	if s:
		toca(nombre, vol, tono, randf() * maxf(0.0, s.get_length() - dura), dura)

func musica(tema: String) -> void:
	if tema == _tema:
		return
	_tema = tema
	_musica.stop()
	if tema != "":
		var s: AudioStreamMP3 = load("res://musica/%s.mp3" % tema)
		s.loop = true
		_musica.stream = s
		_musica.volume_db = linear_to_db(0.45)
		_musica.play()

## En las piezas la música baja a un segundo plano.
func de_fondo(si: bool) -> void:
	_musica.volume_db = lerpf(_musica.volume_db, linear_to_db((0.18 if si else 0.45) if _con_musica else 0.0001), 0.08)

func con_musica(si: bool) -> void:
	_con_musica = si
