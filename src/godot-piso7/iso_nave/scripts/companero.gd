class_name IsoNCompanero
extends Iso5Companero
## Los voluntarios, con ropa de nieve (herramientas/gente.py). En lo hondo van más lento y dejan huella.

var _huella := Vector2(999, 999)
var _pie := 1.0
func pone(juego: Node, cual: String, p: Vector2, m: Vector2, l := Vector2.ZERO) -> void:
	j = juego; quien = cual; lugar = l; carga("../../iso_nave/modelos/" + cual, []); planta(p, m); for a in REPITEN: if ap.has_animation(a): ap.get_animation(a).loop_mode = Animation.LOOP_LINEAR
func _camina(q: Vector2, vel: float, dt: float) -> void: super._camina(q, vel * (1.0 - IsoNAjustes.HONDA_FRENA * 0.7 * j.mundo.honda(pos)), dt)
func avanza(dt: float) -> void:
	super.avanza(dt); if visible and _huella.distance_to(pos) > 0.33: _pie = -_pie; j.mundo.pisa_nieve(pos + Vector2(-mira.y, mira.x) * 0.11 * _pie, 0.13, 0.75); _huella = pos
