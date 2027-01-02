class_name IsoVInicial
extends CanvasLayer
## La cinemática del comienzo del Cap. 1: el valle en calma, el portal, las luces que se cortan y la nave. Sale con NUEVA PARTIDA y al elegir el Cap. 1. El juego queda quieto mientras dura.
## El video no trae sonido: suena la música de andar del capítulo, que sigue de largo. Al terminar se funde con la vista del juego, y ahí van el cartel y el grito (historia.gd), una sola vez (pedido de Cris, 2027-01-02).

const VIDEO := "res://iso_valle/video/inicial.ogv"
const IMAGEN := 36.5 ## segundos
const ANTES := 0.6 ## cuánto antes del final se vuelve a dibujar el juego, tapado, para que no dé un tirón al aparecer
const ENTRA := 0.9 ## lo que tarda en aparecer la primera imagen
const SALE := 1.0 ## y en fundirse la última con el juego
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
## luego se llama al volver al juego.
func empieza(luego: Callable) -> void:
	fase = "anda"; t = 0.0; _pide = 0.0; _luego = luego; visible = true; _negro.color.a = 1.0; _letra.visible = false; _letra.add_theme_font_override("font", j.hud.letra)
	j.vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; _video.stream = load(VIDEO); _video.modulate = Color(0, 0, 0); _video.visible = true; _acomoda(); _video.play()
## Un toque avisa cómo saltearla; el segundo la saltea.
func toca() -> void:
	if fase != "anda": return
	if _pide > 0.0: _termina()
	else: _pide = SALTEA
## La deja como si no hubiera pasado nada (se volvió a empezar el capítulo).
func corta() -> void:
	if fase != "no": j.vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	fase = "no"; visible = false; _video.stop(); _video.visible = false

func _process(dt: float) -> void:
	if fase == "no": return
	_video.paused = j.pausado or fase == "sale"; j.son._musica.stream_paused = j.pausado
	visible = not j.pausado; if j.pausado: return
	t += dt; _acomoda()
	match fase:
		"anda":
			var q := minf(1.0, t / ENTRA); _video.modulate = Color(q, q, q); _pide = maxf(0.0, _pide - dt); _letra.visible = _pide > 0.0
			if t >= IMAGEN - ANTES: j.vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
			if t >= IMAGEN: _termina()
		"sale":
			var q := maxf(0.0, 1.0 - t / SALE); _negro.color.a = q; _video.modulate.a = q
			if t >= SALE: corta()

## El video entra entero, con franjas negras donde sobre.
func _acomoda() -> void:
	var s := Vector2(get_tree().root.size); var w := minf(s.x, s.y * ANCHO); _video.size = Vector2(w, w / ANCHO); _video.position = (s - _video.size) / 2.0
	_letra.text = "%s OTRA VEZ PARA SALTEAR" % ("TOCÁ" if j.controles.dedos else "APRETÁ"); _letra.add_theme_font_size_override("font_size", int(8 * j.hud.e)); var l := _letra.get_minimum_size(); _letra.size = l; _letra.position = Vector2((s.x - l.x) / 2.0, s.y - l.y - 8.0 * j.hud.e)
## Lo que quedó en pantalla se funde con el juego, que ya está a la vista detrás.
func _termina() -> void:
	j.vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; _letra.visible = false; _video.paused = true; fase = "sale"; t = 0.0; j._negro = 0.0; _luego.call()
