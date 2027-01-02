class_name Iso5Cinematica
extends CanvasLayer
## La cinemática de El Forense: la primera vez que Tomero entra a la morgue, tapa todo mientras dura y el juego queda quieto. Hecha como la de El Titiritero (iso_valle/scripts/cinematica.gd).
## La imagen y la música duran lo mismo: cuando terminan, la música de los cajones sigue sin corte hasta que arranca la pelea.
## El grito no va en el video: es el mismo que da en la pelea, así que si cambia uno cambia el otro.

const VIDEO := "res://iso_cap5/video/forense.ogv"
const MUSICA := "res://musica/cinematica-forense.ogg"
const DURA := 19.75
const GRITA := 13.6 ## cuándo se le abre el pecho
const ENTRA := 0.35 ## lo que tarda en irse a negro
const SALE := 0.8 ## y en volver
const SALTEA := 3.0 ## cuánto espera el segundo toque
const ANCHO := 1280.0 / 536.0

var j: Node
var fase := "no" ## no, entra, anda, vuelve (ya se ve el juego)
var t := 0.0
var grito := false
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
func tapa() -> bool: return fase in ["entra", "anda"]
## luego se llama al volver al juego.
func empieza(luego: Callable) -> void:
	fase = "entra"; t = 0.0; _pide = 0.0; grito = false; _luego = luego; visible = true; _negro.color.a = 0.0; _video.visible = false; _letra.visible = false; _letra.add_theme_font_override("font", j.hud.letra); j.son.musica("", 0.0); j.hud._cap_t = 99.0 # que no vuelva con el título a medio irse
## Un toque avisa cómo saltearla; el segundo la saltea.
func toca() -> void:
	if fase != "anda": return
	if _pide > 0.0: _vuelve()
	else: _pide = SALTEA

func _process(dt: float) -> void:
	if fase == "no": return
	_video.paused = j.pausado; if tapa(): j.son.frena(j.pausado)
	visible = not j.pausado; if j.pausado: return
	t += dt
	match fase:
		"entra":
			_negro.color.a = minf(1.0, t / ENTRA)
			if t >= ENTRA: fase = "anda"; t = 0.0; j.vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; _video.stream = load(VIDEO); _video.visible = true; _video.play(); j.son.musica(MUSICA, Iso5Ajustes.FORENSE_MUSICA, false)
		"anda":
			_acomoda(); _pide = maxf(0.0, _pide - dt); _letra.visible = _pide > 0.0
			if t >= GRITA and not grito: grito = true; Iso5Forense.grita(j.son)
			if t >= DURA: _vuelve()
		"vuelve":
			_negro.color.a = maxf(0.0, _negro.color.a - dt / SALE); if _negro.color.a <= 0.0: fase = "no"; visible = false

## El video entra entero, con franjas negras donde sobre.
func _acomoda() -> void:
	var s := Vector2(get_tree().root.size); var w := minf(s.x, s.y * ANCHO); _video.size = Vector2(w, w / ANCHO); _video.position = (s - _video.size) / 2.0
	_letra.text = "%s OTRA VEZ PARA SALTEAR" % ("TOCÁ" if j.controles.dedos else "APRETÁ"); _letra.add_theme_font_size_override("font_size", int(8 * j.hud.e)); var l := _letra.get_minimum_size(); _letra.size = l; _letra.position = Vector2((s.x - l.x) / 2.0, s.y - l.y - 8.0 * j.hud.e)
func _vuelve() -> void:
	_video.stop(); _video.visible = false; _letra.visible = false; j.vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; _negro.color.a = 1.0; fase = "vuelve"; if t < DURA: j.son.calla_todo()
	_luego.call()
