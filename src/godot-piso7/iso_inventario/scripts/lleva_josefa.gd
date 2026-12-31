class_name InvLlevaJosefa
extends InvLleva
## Lo que lleva Josefa en los Caps. 6 y 7.

func persona() -> Node3D: return j.josefa
func columnas() -> int: return 8
func titulo_mochila() -> String: return "LA BANDOLERA DE JOSEFA"
func puestos() -> Array: return []
func de_arranque() -> Dictionary: return {"linterna": 1, "llaves": 1, "barreta": 1}
func cuanto() -> Dictionary: var J: Iso6Josefa = j.josefa; return {"pistola": int(J.pistola), "revolver": 1, "botiquin": J.botiquin, "balas9": J.balas, "balas38": J.balas38}
func carga_de(id: String, n: int) -> void:
	match id:
		"botiquin": j.josefa.botiquin += n
		"balas9": j.josefa.balas += n
		"balas38": j.josefa.balas38 += n
func puede(id: String) -> String:
	var J: Iso6Josefa = j.josefa
	match id:
		"balas9": return "CARGAR" if J.pistola and J.cargada < Iso6Ajustes.BALAS else ""
		"balas38": return "CARGAR" if J.tambor < Iso6Ajustes.TAMBOR else ""
		"botiquin": return "CURARSE" if J.vida < Iso6Ajustes.VIDAS else ""
		"pistola": return "EMPUÑAR" if J.con_revolver else ""
		"revolver": return "EMPUÑAR" if J.pistola and not J.con_revolver else ""
	return ""
func usa(id: String) -> void:
	var J: Iso6Josefa = j.josefa
	match id:
		"botiquin": J.cura()
		"pistola", "revolver": J.cambia()
		"balas9", "balas38":
			if J.con_revolver != (id == "balas38"): J.cambia()
			J.recarga()
func detalle(id: String) -> String:
	var J: Iso6Josefa = j.josefa
	match id:
		"pistola": return "%d DE %d EN EL CARGADOR" % [J.cargada, Iso6Ajustes.BALAS]
		"revolver": return "%d DE %d EN EL TAMBOR" % [J.tambor, Iso6Ajustes.TAMBOR]
	return ""
func _material() -> Material: return Iso6Cuerpo._mat
