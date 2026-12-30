# PROTOTYPE - NOT FOR PRODUCTION
class_name Sonidos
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

func musica(ruta: String, vol: float) -> void: var s: AudioStreamMP3 = load(ruta); s.loop = true; _musica.stream = s; _musica.volume_db = linear_to_db(vol); _musica.play()
func baja_musica(vol: float) -> void: _musica.volume_db = move_toward(_musica.volume_db, linear_to_db(vol), 0.3)
