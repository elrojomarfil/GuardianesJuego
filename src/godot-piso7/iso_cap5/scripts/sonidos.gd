class_name Iso5Sonidos
extends Node
## Los sonidos del juego (los que grabó Cris y los de siempre), más bajos cuanto más lejos.

var _cache := {}
var _voces: Array[AudioStreamPlayer] = []
var _musica: AudioStreamPlayer
var oye := Vector2.ZERO

func _ready() -> void:
	for i in 20: var v := AudioStreamPlayer.new(); add_child(v); _voces.append(v)
	_musica = AudioStreamPlayer.new(); add_child(_musica)

## nombre: "casco-camina" elige al azar entre casco-camina-0, -1...
func toca(nombre: String, vol := 1.0, donde: Variant = null, tono := 0.0) -> void:
	if donde != null: vol *= clampf(1.15 - oye.distance_to(donde) / 26.0, 0.0, 1.0)
	if vol < 0.02: return
	if not _cache.has(nombre):
		var l := []; if ResourceLoader.exists("res://sonidos/%s.ogg" % nombre): l.append(load("res://sonidos/%s.ogg" % nombre))
		var i := 0
		while ResourceLoader.exists("res://sonidos/%s-%d.ogg" % [nombre, i]): l.append(load("res://sonidos/%s-%d.ogg" % [nombre, i])); i += 1
		_cache[nombre] = l
	var q: Array = _cache[nombre]; if q.is_empty(): return
	for v in _voces: if not v.playing: v.stream = q.pick_random(); v.volume_db = linear_to_db(vol); v.pitch_scale = 1.0 + tono + randf_range(-0.05, 0.05); v.play(); return

## Algo que dura: mientras se lo siga llamando, suena; si no, se apaga solo.
var _largos := {}
func sigue(nombre: String, vol: float, tono := 1.0) -> void:
	if not _largos.has(nombre): var v := AudioStreamPlayer.new(); add_child(v); var s: AudioStreamOggVorbis = load("res://sonidos/%s.ogg" % nombre); s.loop = true; v.stream = s; v.volume_db = -60.0; v.play(); _largos[nombre] = {"v": v, "vol": 0.0, "t": 0.0}
	_largos[nombre].vol = vol; _largos[nombre].t = 0.2; _largos[nombre].v.pitch_scale = tono
func para(nombre: String) -> void: if _largos.has(nombre): _largos[nombre].t = 0.0
func _process(dt: float) -> void:
	for n in _largos.keys():
		var q: Dictionary = _largos[n]; q.t -= dt; var ya := db_to_linear(q.v.volume_db); var a := move_toward(ya, q.vol if q.t > 0.0 else 0.0, dt * 0.6); q.v.volume_db = linear_to_db(maxf(a, 0.0008))
		if q.t <= 0.0 and a <= 0.001: q.v.queue_free(); _largos.erase(n)
var _suena := ""
var arranques := 0 ## cuántas veces empezó una música: para la prueba
var _con_musica := true
var _vol := 0.0
## El botón de la música de la página: solo la calla, y sigue por donde iba.
func con_musica(si: bool) -> void: _con_musica = si; _musica.volume_linear = _vol if si else 0.0
func musica(ruta: String, vol: float) -> void:
	if ruta == _suena: return
	_suena = ruta; arranques += 1; if ruta == "": _musica.stop(); return
	var s: AudioStreamMP3 = load(ruta); s.loop = true; _musica.stream = s; _vol = vol; con_musica(_con_musica); _musica.play()
func baja_musica(vol: float) -> void: _vol = db_to_linear(move_toward(linear_to_db(maxf(_vol, 0.0001)), linear_to_db(vol), 0.3)); con_musica(_con_musica)
