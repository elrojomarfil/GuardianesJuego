class_name IsoMSonidos
extends Iso5Sonidos
## Los sonidos de siempre y los propios de la nave (herramientas/sonidos.py). El zumbido es de ella: baja con cada cosa que se rompe.

const DE := "res://iso_nodriza/sonidos/%s.wav"
var _zum: AudioStreamPlayer
func _ready() -> void:
	super._ready(); _cache["plasma"] = range(3).map(func(i): return load(DE % ("plasma-%d" % i))); for k in ["plasma-prende", "plasma-calor", "latido", "sordo", "descarga", "cruje", "dispara-dron"]: _cache[k] = [load(DE % k)]
	var s: AudioStreamWAV = load(DE % "zumbido"); s.loop_mode = AudioStreamWAV.LOOP_FORWARD; s.loop_end = int(s.get_length() * s.mix_rate); _zum = AudioStreamPlayer.new(); _zum.stream = s; _zum.volume_db = -60; add_child(_zum); _zum.play()
func zumba(vol: float, tono := 1.0) -> void: _zum.volume_db = lerpf(_zum.volume_db, linear_to_db(maxf(0.001, vol)), 0.06); _zum.pitch_scale = lerpf(_zum.pitch_scale, tono, 0.04)
