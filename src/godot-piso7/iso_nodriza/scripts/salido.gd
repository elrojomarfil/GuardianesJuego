class_name IsoMSalido
extends IsoSPoseido
## Uno que estaba en un tubo y se levantó mal. Tiene el cuerpo y el sigilo de iso_sigilo/. Sale mojado y perdido: no sabe quién rompió el vidrio, y va a mirar qué fue ese ruido.

var ruido_en: Variant = null ## qué lo despertó
func pone(juego: Node, cual: String, p: Vector2, g: String) -> void: super.pone(juego, cual, p, g); for m in mallas: m.set_instance_shader_parameter("mojado", 1.0)
## Se levanta del piso, al lado del tubo roto.
func sale_del_tubo(que: Vector2) -> void: ruido_en = que; mira = (que - pos).normalized(); estado = "para"; t = 0.0; anima("para", 1.0, 0.0, true); encara(mira); ap.advance(0.0); _voz(0.6)
func _sigue() -> void:
	if estado != "para" or sabe or ruido_en == null: super._sigue(); return
	_duda(); _busca = j.mundo.saca(ruido_en, 0.4); ruido_en = null
