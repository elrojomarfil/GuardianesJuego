class_name InvLlevaTunuyan
extends InvLleva
## Tomero en Tunuyán: tiene botiquines de verdad y no hay FAL. A caballo o con algo en los brazos no se abre.
func puestos() -> Array: return ["mochila"] + (["campera"] if _antes().get("campera", false) else [])
func lugar_boton() -> Vector2: return Vector2(86, 4)
func de_arranque() -> Dictionary: return {"mapa": 1, "caballito": 1} if j.caballito else {"mapa": 1}
func cuanto() -> Dictionary: return {"escopeta": 1, "cartuchos": j.tomero.cartuchos, "botiquin": j.botiquines}
func carga_de(id: String, n: int) -> void:
	match id:
		"cartuchos": j.tomero.cartuchos += n
		"botiquin": j.botiquines += n
func tranquila() -> bool: return super() and not j.tomero.montado and j.tomero.lleva == ""
func puede(id: String) -> String:
	match id:
		"cartuchos": return "CARGAR" if j.tomero.cargada < 2 and j.tomero.cartuchos > 0 else ""
		"botiquin": return "CURARSE" if j.tomero.vida < IsoAjustes.VIDAS else ""
	return ""
func usa(id: String) -> void:
	match id:
		"cartuchos": j.tomero._pone("recarga", "recarga", j.tomero.dura("recarga") / IsoAjustes.RECARGA); j.son.toca("amartilla", 0.6)
		"botiquin": j.cura()
func detalle(id: String) -> String: return "%d DE 2 CARGADOS" % j.tomero.cargada if id == "escopeta" else ""
func _material() -> Material: return IsoCuerpo._mat
