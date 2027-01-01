class_name Iso6Poseido
extends IsoSPoseido
## Los poseídos del capítulo. El cuerpo, los sentidos y el modo de andar son los de iso_sigilo/. En la calle no saben dónde está Josefa hasta que la ven; en la basílica vienen todos por ella.
## Acá va lo de la iglesia. Suma a los estados: tirado y levanta (un herido que se quedó en el piso, y cuando se levanta ya es otro). Y los que se plantan en un lugar, oyendo (se_queda).

var a_ella := false ## este va derecho a Josefa, aunque otros estén más cerca
var llega := 2.6 ## a cuánto de cada punto ya sigue al otro
var se_queda := false ## al llegar al último se planta ahí, oyendo

func pone(juego: Node, cual: String, p: Vector2, g: String) -> void:
	super(juego, cual, p, g); for m in mallas: m.material_override = Iso6Cuerpo._mat # la luz de este capítulo, que cambia al entrar a la iglesia
func ficha_de(cual: String) -> Dictionary: return Iso6Ajustes.ZOMBIE[cual]
## Los del 5 B, que no están en los otros capítulos, tienen el modelo acá.
func de_donde() -> String: return "res://iso_cap6/modelos/" if tipo in ["marido", "esposa"] else "res://iso_sigilo/modelos/"
func alcance() -> float: return Iso6Ajustes.VE

func vivo() -> bool: return not estado in ["muerto", "tirado", "levanta"]
## Donde no hay sigilo, el que ya viene no la pierde por mirar para otro lado.
func _ve(o: Vector2) -> bool: return super(o) if j.hay_sigilo() or grupo == "horda" else pos.distance_to(o) < Iso6Ajustes.VE * 1.5 and j.mundo.corta(pos, o, 1.4) >= 0.98

func avanza(dt: float) -> void:
	if not estado in ["tirado", "levanta"]: super(dt); return
	t += dt; visible = true; _antes_pos = pos; position = Vector3(pos.x, j.mundo.piso(pos.x, pos.y), pos.y); encara(mira); ap.advance(dt)
	if estado == "levanta" and t > dura("levanta"): viene()
func tira_() -> void: estado = "tirado"; anima("levanta", 0.0, 0.0, true)
func levanta() -> void: if estado == "tirado": estado = "levanta"; t = 0.0; anima("levanta", 1.0, 0.1, true); _voz(0.8)
func viene() -> void: super(); if not tipo in ["gordo", "viejita"]: _corre = randf() < Iso6Ajustes.VIENEN_CORREN

func _se_va(dt: float) -> void:
	if not se_queda: super(dt); return
	var como := "renguea" if _rengo else "vaga"; _busca = sale[0]; _camina_hasta(_busca, como, ficha.vel * 1.25 / _natural(como), dt); if pos.distance_to(sale[0]) > llega and _trabado < 2.5: return
	_trabado = 0.0; if sale.size() > 1: sale.pop_front(); return
	_busca = sale[0] + (sale[0] - pos).normalized(); sale.clear(); estado = "escucha"; t = 0.0
