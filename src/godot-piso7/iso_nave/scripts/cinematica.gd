class_name IsoNCinematica
extends CanvasLayer
## La cinemática de la llegada a la nave: cuando llegan al filo, antes de que hablen. Tapa todo mientras dura y el juego queda quieto. El video no tiene sonido: la música arranca con él, y al volver sigue la de lo que hablan, que empieza justo donde termina esta.

const VIDEO := "res://iso_nave/video/llegada.ogv"
const MUSICA := "res://musica/llegada.ogg" ## dura lo mismo que el video
const DESPUES := "res://musica/filo.ogg" ## al mismo volumen: ya está hecha más baja
const VOLUMEN := 0.5
const IMAGEN := 29.0 ## segundos
const SALE := 0.8 ## lo que tarda en volver el juego
const SALTEA := 3.0 ## cuánto espera el segundo toque
const ANCHO := 1280.0 / 536.0

var j: Node
var fase := "no" ## no, anda, sale
var t := 0.0
var _luego := Callable()
var _pide := 0.0
var _negro: ColorRect
var _video: VideoStreamPlayer
var _letra: Label

func arma(juego: Node) -> void:
	j = juego; layer = 20; visible = false
	_negro = ColorRect.new(); _negro.color = Color.BLACK; _negro.set_anchors_preset(Control.PRESET_FULL_RECT); _negro.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(_negro)
	_video = VideoStreamPlayer.new(); _video.expand = true; _video.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(_video)
	_letra = Label.new(); _letra.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(_letra)

func hay() -> bool: return ResourceLoader.exists(VIDEO)
## Mientras tapa, el juego está quieto.
func tapa() -> bool: return fase == "anda"
## Empieza con la pantalla ya en negro. luego se llama al volver al juego.
func empieza(luego: Callable) -> void:
	fase = "anda"; t = 0.0; _pide = 0.0; _luego = luego; visible = true; _negro.color.a = 1.0; _letra.visible = false; _letra.add_theme_font_override("font", j.hud.letra)
	j.vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; _video.stream = load(VIDEO); _video.visible = true; _video.play(); j.son.viento(0.0, 1.0); j.son.musica(MUSICA, VOLUMEN); j.son._musica.stream.set("loop", false)
## Un toque avisa cómo saltearla; el segundo la saltea.
func toca() -> void:
	if _pide > 0.0: _vuelve()
	else: _pide = SALTEA
## La deja como si no hubiera pasado nada (se volvió a empezar el capítulo).
func corta() -> void: _apaga(); fase = "no"; visible = false

func _process(dt: float) -> void:
	if fase == "no": return
	_video.paused = j.pausado; j.son._musica.stream_paused = j.pausado; visible = not j.pausado; if j.pausado: return
	t += dt
	if fase == "sale":
		_negro.color.a = maxf(0.0, 1.0 - t / SALE)
		if t >= SALE: fase = "no"; visible = false
		return
	_acomoda(); _pide = maxf(0.0, _pide - dt); _letra.visible = _pide > 0.0
	if t >= IMAGEN: _vuelve()

## El video entra entero, con franjas negras donde sobre.
func _acomoda() -> void:
	var s := Vector2(get_tree().root.size); var w := minf(s.x, s.y * ANCHO); _video.size = Vector2(w, w / ANCHO); _video.position = (s - _video.size) / 2.0
	_letra.text = "%s OTRA VEZ PARA SALTEAR" % ("TOCÁ" if j.controles.dedos else "APRETÁ"); _letra.add_theme_font_size_override("font_size", int(8 * j.hud.e)); var l := _letra.get_minimum_size(); _letra.size = l; _letra.position = Vector2((s.x - l.x) / 2.0, s.y - l.y - 8.0 * j.hud.e)
func _apaga() -> void: _video.stop(); _video.visible = false; _letra.visible = false; j.vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
func _vuelve() -> void: _apaga(); _negro.color.a = 1.0; fase = "sale"; t = 0.0; j.son.musica(DESPUES, VOLUMEN); _luego.call()
