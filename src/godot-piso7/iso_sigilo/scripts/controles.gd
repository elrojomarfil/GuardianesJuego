class_name IsoSControles
extends Iso5Controles
## Se suma la botella: sostener (el botón, la G o LB), llevarla adonde tiene que caer y soltar. Con el dedo, se arrastra desde el botón; un toque la tira para adelante. Volver al botón es arrepentirse.

var bot_lleva := Vector2.ZERO ## con el dedo: cuánto arrastró, en radios
var bot_fue := false ## llegó a arrastrar
var _bot0 := Vector2.ZERO

func _de_la_mano() -> Array:
	var l := super._de_la_mano(); if l.size() < 4 or j.apuntando: return l
	for b in l: if b[0] == "accion" and j.puede_ahorcar(): b[2] *= 1.12
	if j.tomero.botellas > 0: var c := lugar_tiro(); var m := medida(); l.append(["botella", c + Vector2(-0.40, -0.165) * m, m * 0.078, "BOTELLA"])
	return l
func nada() -> void: super.nada(); bot_fue = false; bot_lleva = Vector2.ZERO
func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch and not e.pressed and _botones.get("botella", -1) == e.index: j.larga_botella(bot_fue and bot_lleva.length() < 0.35)
	if e is InputEventKey and not e.pressed and e.physical_keycode == KEY_G: j.larga_botella(false)
	if e is InputEventJoypadButton and not e.pressed and e.button_index == JOY_BUTTON_LEFT_SHOULDER: j.larga_botella(false)
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_G and j.titulo <= 0.0 and not j.pausado: dedos = false; palanca = false; j.boton("botella"); return
	super._input(e)
	if e is InputEventScreenTouch and e.pressed and _botones.get("botella", -1) == e.index: _bot0 = e.position; bot_lleva = Vector2.ZERO; bot_fue = false
	if e is InputEventScreenDrag and _botones.get("botella", -1) == e.index: bot_lleva = (e.position - _bot0) / radio(); if bot_lleva.length() > 0.5: bot_fue = true
