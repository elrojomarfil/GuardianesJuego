class_name IsoVLlegada
extends IsoVCinematica
## La cinemática del avión llegando al Gambarte (pedido de Cris, 2027-01-02): en el vuelo al norte, cuando ya se ve la cancha y antes de bajar. El video no tiene sonido: va con la música del vuelo, desde la parte en que crece hasta que termina.
## Una vez por viaje: no se repite si el avión se cae o si se pasa y da otra vuelta (vuelo.gd).

const GAMBARTE := "res://iso_valle/video/gambarte.ogv"
const ALBA := "res://musica/alba.ogg"
const DESDE := 94.6 ## desde dónde de la música: así terminan juntas
const SEGUNDOS := 25.0

func hay() -> bool: return ResourceLoader.exists(GAMBARTE)
func empieza(luego: Callable) -> void:
	fase = "entra"; t = 0.0; _pide = 0.0; _luego = luego; visible = true; _negro.color.a = 0.0; _video.visible = false; _letra.visible = false; _letra.add_theme_font_override("font", j.hud.letra); j.son.para("avioneta-vuela")

func _process(dt: float) -> void:
	if fase == "no": return
	_video.paused = j.pausado; j.son._musica.stream_paused = j.pausado; visible = not j.pausado; if j.pausado: return
	t += dt
	match fase:
		"entra":
			_negro.color.a = minf(1.0, t / ENTRA)
			if t >= ENTRA: fase = "anda"; t = 0.0; j.vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; _video.stream = load(GAMBARTE); _video.visible = true; _video.play(); j.son.musica(ALBA, IsoVAjustes.MUSICA_VUELO); j.son._musica.seek(DESDE)
		"anda":
			_acomoda(); _pide = maxf(0.0, _pide - dt); _letra.visible = _pide > 0.0
			if t >= SEGUNDOS: _vuelve(0.0)
		"cola":
			_negro.color.a = maxf(0.0, 1.0 - t / SALE)
			if t >= SALE: fase = "no"; visible = false
func _vuelve(_falta: float) -> void: _apaga(); _negro.color.a = 1.0; fase = "cola"; t = 0.0; _luego.call()
