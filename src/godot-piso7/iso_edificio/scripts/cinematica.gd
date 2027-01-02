class_name IsoECinematica
extends CanvasLayer
## La aparición de Ramírez (pedido de Cris, 01/01/2027): la primera vez que Josefa sale de la pieza del 7 A con la pistola, tapa todo mientras dura y el juego queda quieto. Al volver, Ramírez se le tira del techo.
## Los sonidos no van en el video: son los mismos del juego (mutado-sisea y mutado-grune), así que si cambia uno cambia el otro. La música es la que ya venía sonando.

const VIDEO := "res://iso_edificio/video/ramirez.ogv"
const IMAGEN := 15.33 ## segundos de imagen
const DICE := Vector2(2.0, 4.6) ## desde y hasta cuándo se lee lo que dice Josefa al ver el baño abierto
const SISEA := 10.0 ## la luz lo encuentra
const GRITA := 12.8 ## cuándo grita
const ENTRA := 0.35 ## lo que tarda en irse a negro
const SALE := 0.6 ## y en volver
const SALTEA := 3.0 ## cuánto espera el segundo toque
const ANCHO := 1280.0 / 536.0

var j: Node
var fase := "no" ## no, entra, anda, vuelve (ya se juega, mientras se va el negro)
var t := 0.0
var _luego := Callable()
var _pide := 0.0
var _siseo := false
var _negro: ColorRect
var _video: VideoStreamPlayer
var _letra: Label
var _grito: AudioStreamPlayer

func arma(juego: Node) -> void:
	j = juego; layer = 20; visible = false
	_negro = ColorRect.new(); _negro.color = Color.BLACK; _negro.set_anchors_preset(Control.PRESET_FULL_RECT); _negro.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(_negro)
	_video = VideoStreamPlayer.new(); _video.expand = true; _video.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(_video)
	_letra = Label.new(); _letra.mouse_filter = Control.MOUSE_FILTER_IGNORE; _letra.add_theme_color_override("font_outline_color", Color.BLACK); add_child(_letra)

func hay() -> bool: return ResourceLoader.exists(VIDEO)
## Mientras tapa, el juego está quieto.
func tapa() -> bool: return fase in ["entra", "anda"]
## luego se llama al volver al juego.
func empieza(luego: Callable) -> void:
	fase = "entra"; t = 0.0; _pide = 0.0; _siseo = false; _luego = luego; _grito = null; visible = true; _negro.color.a = 0.0; _video.visible = false; _letra.visible = false; _letra.add_theme_font_override("font", j.hud.letra)
## Un toque avisa cómo saltearla; el segundo la saltea.
func toca() -> void:
	if fase != "anda": return
	if _pide > 0.0: _vuelve()
	else: _pide = SALTEA
## La deja como si no hubiera pasado nada (se empezó de nuevo desde otro lado).
func corta() -> void: _apaga(); _calla(); fase = "no"; visible = false

func _process(dt: float) -> void:
	if fase == "no": return
	_video.paused = j.pausado; if _grito: _grito.stream_paused = j.pausado
	visible = not j.pausado; if j.pausado: return
	t += dt
	match fase:
		"entra":
			_negro.color.a = minf(1.0, t / ENTRA)
			if t >= ENTRA: fase = "anda"; t = 0.0; _dibuja(false); _video.stream = load(VIDEO); _video.visible = true; _video.play()
		"anda":
			_acomoda(); _pide = maxf(0.0, _pide - dt)
			if t >= SISEA and not _siseo: _siseo = true; j.son.toca("mutado-sisea", 0.8)
			if t >= GRITA and not _grito: j.son._sono = null; j.son.toca("mutado-grune", 1.0); _grito = j.son._sono
			if t >= IMAGEN: _vuelve()
		"vuelve":
			_negro.color.a = maxf(0.0, _negro.color.a - dt / SALE); if _negro.color.a <= 0.0: fase = "no"; visible = false

## El video entra entero, con franjas negras donde sobre.
func _acomoda() -> void:
	var s := Vector2(get_tree().root.size); var w := minf(s.x, s.y * ANCHO); _video.size = Vector2(w, w / ANCHO); _video.position = (s - _video.size) / 2.0
	_letra.visible = _pide > 0.0 or t > DICE.x and t < DICE.y; if not _letra.visible: return
	_letra.text = "%s OTRA VEZ PARA SALTEAR" % ("TOCÁ" if j.controles.dedos else "APRETÁ") if _pide > 0.0 else str(j.dialogos.c3BanoAbierto[0].text)
	_letra.add_theme_font_size_override("font_size", int(9 * j.hud.e)); _letra.add_theme_constant_override("outline_size", int(2 * j.hud.e)); var l := _letra.get_minimum_size(); _letra.size = l; _letra.position = Vector2((s.x - l.x) / 2.0, s.y - l.y - 12.0 * j.hud.e)
## Mientras está el video no hace falta dibujar el juego.
func _dibuja(si: bool) -> void: for v: SubViewport in [j.vp, j.vl, j.va]: v.render_target_update_mode = SubViewport.UPDATE_ALWAYS if si else SubViewport.UPDATE_DISABLED
func _apaga() -> void: _video.stop(); _video.visible = false; _letra.visible = false; _dibuja(true)
func _calla() -> void: if _grito and _grito.playing: _grito.stop()
func _vuelve() -> void:
	if t < IMAGEN: _calla()
	_apaga(); _negro.color.a = 1.0; fase = "vuelve"; _luego.call()
