class_name IsoMCompanero
extends Iso5Companero
## Los del escuadrón, con la ropa de nieve de la llegada (iso_nave/modelos).
func pone(juego: Node, cual: String, p: Vector2, m: Vector2, l := Vector2.ZERO) -> void:
	j = juego; quien = cual; lugar = l; carga("../../iso_nave/modelos/" + cual, [])
	for o in mallas: if String(o.name).begins_with("fuego"): o.visible = false
	planta(p, m); for a in REPITEN: if ap.has_animation(a): ap.get_animation(a).loop_mode = Animation.LOOP_LINEAR
func sufre(d: Vector2) -> void: estado = "sufre"; t = 0.0; mira = -d; anima("sufre", 1.0, 0.06, true); j.son.toca("golpe", 0.5, pos); j.chispas.salta(position + Vector3(0, 1.2, 0), 4, Color("8a1818"), 1.6)
