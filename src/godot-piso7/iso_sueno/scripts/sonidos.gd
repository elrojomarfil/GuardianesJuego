class_name SuSonidos
extends Iso6Sonidos
## Los sonidos de siempre, y los del sueño (iso_sueno/sonidos), que se buscan primero.

func _ruta(n: String) -> String: var p := "res://iso_sueno/sonidos/%s.ogg" % n; return p if ResourceLoader.exists(p) else "res://sonidos/%s.ogg" % n
func toca(nombre: String, vol := 1.0, _donde: Variant = null, tono := 0.0) -> void:
	if vol < 0.02: return
	if not _cache.has(nombre):
		var l := []; if ResourceLoader.exists(_ruta(nombre)): l.append(load(_ruta(nombre)))
		var i := 0
		while ResourceLoader.exists(_ruta("%s-%d" % [nombre, i])): l.append(load(_ruta("%s-%d" % [nombre, i]))); i += 1
		_cache[nombre] = l
	var q: Array = _cache[nombre]; if q.is_empty(): push_warning("falta el sonido " + nombre); return
	for v in _voces: if not v.playing: v.stream = q.pick_random(); v.volume_db = linear_to_db(vol); v.pitch_scale = maxf(0.05, 1.0 + tono + randf_range(-0.03, 0.03)); v.play(); return
func sigue(nombre: String, vol: float) -> void:
	if not _largos.has(nombre): var v := AudioStreamPlayer.new(); add_child(v); var s: AudioStreamOggVorbis = load(_ruta(nombre)); s.loop = true; v.stream = s; v.volume_db = -60.0; v.play(); _largos[nombre] = {"v": v, "vol": 0.0, "t": 0.0}
	_largos[nombre].vol = vol; _largos[nombre].t = 0.2
## El corte entre escenas: todo se calla de golpe.
func calla() -> void:
	for v in _voces: v.stop()
	for n in _largos: _largos[n].v.queue_free()
	_largos.clear(); musica("", 0.0)
