class_name IsoNVoluntario
extends IsoSVoluntario
## Los cuatro de siempre en la nieve: deciden como en iso_sigilo/scripts/voluntario.gd, con ropa de abrigo (herramientas/gente.py). En lo hondo van más lento, dejan huella, y en el viento blanco ven poco.

var _huella := Vector2(999, 999)
var _pie := 1.0
func _modelos() -> String: return "res://iso_nave/modelos/"
func _espalda() -> float: return 0.34 if quien == "voluntaria" or quien == "pibe" else 0.24 # arriba de la mochila
func _ve_hasta() -> float: return lerpf(1.0, IsoNAjustes.VEN_ELLOS, j._blanco)
func _camina(q: Vector2, vel: float, dt: float) -> void: super._camina(q, vel * (1.0 - IsoNAjustes.HONDA_FRENA * 0.7 * j.mundo.honda(pos)), dt)
func avanza(dt: float) -> void:
	super.avanza(dt); if visible and _huella.distance_to(pos) > 0.33: _pie = -_pie; j.mundo.pisa_nieve(pos + Vector2(-mira.y, mira.x) * 0.11 * _pie, 0.13, 0.75); _huella = pos
