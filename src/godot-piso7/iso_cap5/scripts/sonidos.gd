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
	for v in _voces: if not v.playing: v.stream = _elige(nombre, q); v.volume_db = linear_to_db(vol); v.pitch_scale = 1.0 + tono + randf_range(-0.05, 0.05); v.play(); _sono = v; return

## Las voces de los poseídos: cada uno con la suya, nunca la del caballo («bufido» es de él y de nadie más). No gruñen todos juntos, y al que se muere se le corta lo que venía diciendo.
const VOZ := {"poseido": "grune", "marido": "grune", "mujer": "grune-mujer", "esposa": "grune-mujer", "gordo": "gordo", "encargado": "gordo", "viejita": "nelida", "dron": ""} ## los drones no gruñen
const MUERE := {"mujer": "muere-mujer", "esposa": "muere-mujer", "gordo": "muere-gordo", "encargado": "muere-gordo", "viejita": "muere-nelida"}
const ENTRE := 0.9 ## segundos entre un gruñido y el que sigue
const ENTRE_FUERTE := 0.25 ## lo mismo, cuando es porque lo vio
var _reloj := 0.0
var _hablo := -9.0
var _dice := {} ## quién -> la voz que está usando
var _sono: AudioStreamPlayer ## la última que arrancó
var _ultimas := {}
func voz(quien: Object, tipo: String, vol: float, donde: Vector2) -> void:
	if VOZ.get(tipo) == "" or _reloj - _hablo < (ENTRE_FUERTE if vol >= 0.8 else ENTRE) or oye.distance_to(donde) > 28.0: return
	_hablo = _reloj; _calla(quien); _suelta(quien, VOZ.get(tipo, "grune"), vol, donde)
func muere(quien: Object, tipo: String, donde: Vector2) -> void: _calla(quien); _suelta(quien, MUERE.get(tipo, "muere"), 0.6, donde)
func _suelta(quien: Object, nombre: String, vol: float, donde: Vector2) -> void:
	_sono = null; toca(nombre, vol, donde); if _sono: _dice[quien.get_instance_id()] = [_sono, _sono.stream]
func _calla(quien: Object) -> void:
	var q: Array = _dice.get(quien.get_instance_id(), []); if q and q[0].stream == q[1]: q[0].stop()
	_dice.erase(quien.get_instance_id())
## Una toma cualquiera, menos las que sonaron recién.
func _elige(nombre: String, q: Array) -> AudioStream:
	var u: Array = _ultimas.get_or_add(nombre, []); var s: AudioStream = q.filter(func(x): return not x in u).pick_random(); u.append(s); if u.size() > q.size() / 2: u.pop_front()
	return s

## Algo que dura: mientras se lo siga llamando, suena; si no, se apaga solo.
var _largos := {}
func sigue(nombre: String, vol: float, tono := 1.0) -> void:
	if not _largos.has(nombre): var v := AudioStreamPlayer.new(); add_child(v); var s: AudioStreamOggVorbis = load("res://sonidos/%s.ogg" % nombre); s.loop = true; v.stream = s; v.volume_db = -60.0; v.play(); _largos[nombre] = {"v": v, "vol": 0.0, "t": 0.0}
	_largos[nombre].vol = vol; _largos[nombre].t = 0.2; _largos[nombre].v.pitch_scale = tono
func para(nombre: String) -> void: if _largos.has(nombre): _largos[nombre].t = 0.0
func _process(dt: float) -> void:
	_reloj += dt
	for n in _largos.keys():
		var q: Dictionary = _largos[n]; q.t -= dt; var ya := db_to_linear(q.v.volume_db); var a := move_toward(ya, q.vol if q.t > 0.0 else 0.0, dt * 0.6); q.v.volume_db = linear_to_db(maxf(a, 0.0008))
		if q.t <= 0.0 and a <= 0.001: q.v.queue_free(); _largos.erase(n)
var _suena := ""
var arranques := 0 ## cuántas veces empezó una música: para la prueba
var _con_musica := true
var _vol := 0.0
## El botón de la música de la página: solo la calla, y sigue por donde iba.
func con_musica(si: bool) -> void: _con_musica = si; _musica.volume_linear = _vol if si else 0.0
func musica(ruta: String, vol: float, otra_vez := true) -> void:
	if ruta == _suena: return
	_suena = ruta; arranques += 1; if ruta == "": _musica.stop(); return
	var s: AudioStream = load(ruta); s.set("loop", otra_vez); _musica.stream = s; _vol = vol; con_musica(_con_musica); _musica.play()
## Para la pausa de la cinemática: frena la música y lo que esté sonando.
func frena(si: bool) -> void: _musica.stream_paused = si; for v in _voces: v.stream_paused = si
func calla_todo() -> void: for v in _voces: v.stop()
func baja_musica(vol: float) -> void: _vol = db_to_linear(move_toward(linear_to_db(maxf(_vol, 0.0001)), linear_to_db(vol), 0.3)); con_musica(_con_musica)
