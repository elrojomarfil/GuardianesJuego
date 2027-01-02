class_name IsoVCinematica
extends CanvasLayer
## La cinemática de El Titiritero: la primera vez que Tomero lo ve, tapa todo mientras dura y el juego queda quieto. La imagen termina antes que la música: se vuelve a jugar con el final de la música sonando, y justo cuando termina arranca la de la pelea.
## El grito no va en el video: es el mismo sonido del juego (ente-grita), así que si cambia uno cambia el otro.

const VIDEO := "res://iso_valle/video/titiritero.ogv"
const MUSICA := "res://musica/cinematica.ogg"
const IMAGEN := 18.17 ## segundos de imagen
const GRITA := 15.63 ## cuándo grita
const DURA := 23.0 ## la música entera: acá arranca la de la pelea
const BAJA := 0.25 ## cuánto queda de la música mientras grita, para que el grito se oiga igual que en el juego (pedido de Cris, 2027-01-02)
const CALLA := 3.0 ## cuánto dura baja; después vuelve de a poco, hasta que arranca la de la pelea
const ENTRA := 0.35 ## lo que tarda en irse a negro
const SALE := 0.8 ## y en volver
const SALTEA := 3.0 ## cuánto espera el segundo toque
const ANCHO := 1280.0 / 536.0

var j: Node
var fase := "no" ## no, entra, anda, cola (ya se juega, con el final de la música)
var t := 0.0
var _luego := Callable()
var _pide := 0.0
var _negro: ColorRect
var _video: VideoStreamPlayer
var _letra: Label
var _grito: AudioStreamPlayer

func arma(juego: Node) -> void:
	j = juego; layer = 20; visible = false
	_negro = ColorRect.new(); _negro.color = Color.BLACK; _negro.set_anchors_preset(Control.PRESET_FULL_RECT); _negro.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(_negro)
	_video = VideoStreamPlayer.new(); _video.expand = true; _video.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(_video)
	_letra = Label.new(); _letra.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(_letra)

func hay() -> bool: return ResourceLoader.exists(VIDEO)
## Mientras tapa, el juego está quieto.
func tapa() -> bool: return fase in ["entra", "anda"]
## luego se llama al volver al juego, con los segundos que faltan para que arranque la pelea.
func empieza(luego: Callable) -> void:
	fase = "entra"; t = 0.0; _pide = 0.0; _luego = luego; visible = true; _negro.color.a = 0.0; _video.visible = false; _letra.visible = false; _letra.add_theme_font_override("font", j.hud.letra); _grito = null; j.son.musica("", 0.0)
## Un toque avisa cómo saltearla; el segundo la saltea.
func toca() -> void:
	if fase != "anda": return
	if _pide > 0.0: _vuelve(0.0)
	else: _pide = SALTEA
## La deja como si no hubiera pasado nada (se volvió a empezar el capítulo).
func corta() -> void: _apaga(); fase = "no"; visible = false

func _process(dt: float) -> void:
	if fase == "no": return
	_video.paused = j.pausado; j.son._musica.stream_paused = j.pausado; if _grito: _grito.stream_paused = j.pausado
	visible = not j.pausado; if j.pausado: return
	t += dt; if fase in ["anda", "cola"] and j.son._suena == MUSICA: j.son.pone_musica(IsoVAjustes.MUSICA_PELEA * baja(t))
	match fase:
		"entra":
			_negro.color.a = minf(1.0, t / ENTRA)
			if t >= ENTRA: fase = "anda"; t = 0.0; j.vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; _video.stream = load(VIDEO); _video.visible = true; _video.play(); j.son.musica(MUSICA, IsoVAjustes.MUSICA_PELEA); j.son._musica.stream.loop = false
		"anda":
			_acomoda(); _pide = maxf(0.0, _pide - dt); _letra.visible = _pide > 0.0
			if t >= GRITA and not _grito: j.son.toca("ente-grita", 1.0); _grito = j.son._sono
			if t >= IMAGEN: _vuelve(DURA - t)
		"cola":
			_negro.color.a = maxf(0.0, _negro.color.a - dt / SALE)
			if t >= DURA: fase = "no"; visible = false; _pelea()

## Cuánto de la música se oye en cada momento.
static func baja(cuando: float) -> float: return lerpf(lerpf(1.0, BAJA, smoothstep(GRITA - 0.25, GRITA, cuando)), 1.0, smoothstep(GRITA + CALLA, DURA - 0.5, cuando))
## El video entra entero, con franjas negras donde sobre.
func _acomoda() -> void:
	var s := Vector2(get_tree().root.size); var w := minf(s.x, s.y * ANCHO); _video.size = Vector2(w, w / ANCHO); _video.position = (s - _video.size) / 2.0
	_letra.text = "%s OTRA VEZ PARA SALTEAR" % ("TOCÁ" if j.controles.dedos else "APRETÁ"); _letra.add_theme_font_size_override("font_size", int(8 * j.hud.e)); var l := _letra.get_minimum_size(); _letra.size = l; _letra.position = Vector2((s.x - l.x) / 2.0, s.y - l.y - 8.0 * j.hud.e)
func _apaga() -> void:
	_video.stop(); _video.visible = false; _letra.visible = false; j.vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
func _vuelve(falta: float) -> void:
	_apaga(); _negro.color.a = 1.0; _luego.call(falta)
	if falta > 0.0: fase = "cola"; return
	if _grito and _grito.playing: _grito.stop()
	_pelea(); fase = "cola"; t = DURA - SALE # lo que tarda en irse el negro
func _pelea() -> void: if j.historia.ente.vivo(): j.son.musica("res://musica/titiritero.ogg", IsoVAjustes.MUSICA_PELEA)
