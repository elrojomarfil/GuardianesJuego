class_name IsoNControles
extends IsoSControles
## Los de siempre y, en la escena sola, un botón más para prender y apagar los píxeles.
func botones() -> Array:
	var l := super.botones(); var m := medida()
	if not j.adentro and (not j.historia.quieta() or j.historia.maneja()): l.append(["pixeles", Vector2(size.x - m * 0.40, m * 0.1), m * 0.05, ""])
	return l
func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_O and not j.pausado: j.boton("pixeles"); return
	super._input(e)
