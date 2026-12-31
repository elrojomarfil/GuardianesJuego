class_name IsoNSonidos
extends Iso5Sonidos
## Los sonidos de siempre, con los pasos en la nieve y el viento (herramientas/sonidos.py).

var _viento: AudioStreamPlayer
func _ready() -> void:
	super._ready(); var l := range(6).map(func(i): return load("res://iso_nave/sonidos/nieve-%d.wav" % i)); for k in ["paso-camina", "paso-corre", "nieve"]: _cache[k] = l
	_cache["alud"] = [load("res://iso_nave/sonidos/alud.wav")]; var s: AudioStreamWAV = load("res://iso_nave/sonidos/viento.wav"); s.loop_mode = AudioStreamWAV.LOOP_FORWARD; s.loop_end = int(s.get_length() * s.mix_rate); _viento = AudioStreamPlayer.new(); _viento.stream = s; _viento.volume_db = -60; add_child(_viento); _viento.play()
func viento(vol: float, tono := 1.0) -> void: _viento.volume_db = lerpf(_viento.volume_db, linear_to_db(maxf(0.001, vol)), 0.05); _viento.pitch_scale = tono
