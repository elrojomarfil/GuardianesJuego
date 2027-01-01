class_name IsoVPoseido
extends IsoSPoseido
## Un poseído del valle: el cuerpo, los sentidos y el modo de andar son los de iso_sigilo/. Acá va lo del campo: la acequia, donde uno agachado casi no se ve, y el agua, que los frena.

func pone(juego: Node, cual: String, p: Vector2, g: String) -> void: super.pone(juego, cual, p, g); ficha = IsoVAjustes.ZOMBIE[cual]; vida = ficha.vida
func escondite(o: Vector2) -> float: return minf(super.escondite(o), IsoVAjustes.EN_LA_ZANJA if j.mundo.en_la_zanja(o.x, o.y) and pos.distance_to(o) > IsoVAjustes.ZANJA_DE_CERCA else 1.0)
func _camina_hasta(q: Vector2, como: String, rapido: float, dt: float) -> void: super._camina_hasta(q, como, rapido * (0.6 if j.mundo.en_el_agua(pos.x, pos.y) else 1.0), dt)
