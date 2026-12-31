class_name IsoSControles
extends Iso5Controles
## Se suma la botella: sostener (el botón, la G o LB), llevarla adonde tiene que caer y soltar. Con el dedo, se arrastra desde el botón; un toque la tira para adelante. Volver al botón es arrepentirse.

var bot_lleva := Vector2.ZERO ## con el dedo: cuánto arrastró, en radios
var bot_fue := false ## llegó a arrastrar
var _bot0 := Vector2.ZERO

func _de_la_mano() -> Array:
	var l := super._de_la_mano(); if l.size() < 4 or j.apuntando: return l
	if j.puede_ahorcar(): l = l.filter(func(b): return b[0] != "accion"); l[0][3] = "ATACAR" # el botón de tirar pasa a ser este (pedido de Cris)
	if j.tomero.botellas > 0 and j.hay_sigilo(): var c := lugar_tiro(); var m := medida(); l.append(["botella", c + Vector2(-0.40, -0.165) * m, m * 0.078, "BOTELLA"])
	return l
var _pudo := 0.0 ## cuánto hace que el botón dejó de decir ATACAR: un toque que llega tarde no tiene que ser un tiro
func lee(dt: float) -> void: _pudo = 0.0 if j.puede_ahorcar() or j.tomero.ahora == "ahorca" and j.tomero.estado == "hace" else _pudo + dt; super.lee(dt)
func sostiene() -> void:
	if dedos and j.titulo <= 0.0 and not j.historia.quieta():
		if j.puede_ahorcar(): j.boton("ataca"); return
		if _pudo < 0.4 and not j.poseidos.any(func(z): return z.sabe and z.vivo()): return
	super.sostiene()
func nada() -> void: super.nada(); bot_fue = false; bot_lleva = Vector2.ZERO
func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch and not e.pressed and _botones.get("botella", -1) == e.index: j.larga_botella(bot_fue and bot_lleva.length() < 0.35)
	if e is InputEventKey and not e.pressed and e.physical_keycode == KEY_G: j.larga_botella(false)
	if e is InputEventJoypadButton and not e.pressed and e.button_index == JOY_BUTTON_LEFT_SHOULDER: j.larga_botella(false)
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_G and j.titulo <= 0.0 and not j.pausado: dedos = false; palanca = false; j.boton("botella"); return
	super._input(e)
	if e is InputEventScreenTouch and e.pressed and _botones.get("botella", -1) == e.index: _bot0 = e.position; bot_lleva = Vector2.ZERO; bot_fue = false
	if e is InputEventScreenDrag and _botones.get("botella", -1) == e.index: bot_lleva = (e.position - _bot0) / radio(); if bot_lleva.length() > 0.5: bot_fue = true
