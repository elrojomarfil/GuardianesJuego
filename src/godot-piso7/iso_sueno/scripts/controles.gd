class_name SuControles
extends Iso6Controles
## Los mismos controles del juego, con los botones que pide cada escena: cada una dice cuáles hay (SuEscena.botones()).

func botones() -> Array: return _de_la_mano()
func _de_la_mano() -> Array:
	if j.titulo > 0.0 or j.acaba > 0.0: return []
	var c := lugar_tiro(); var m := medida(); var l := []; var a: String = j.accion_texto()
	if a: l.append(["accion", c, m * 0.115, a])
	for b in j.escena.botones(): l.append([b[0], c if l.is_empty() else c + Vector2(-0.26, 0.06) * m, m * (0.115 if l.is_empty() else 0.09), b[1]])
	return l
func hay_palanca() -> bool: return j.escena != null and j.escena.anda()
func _por_atras() -> bool: return false
func _ahorcando() -> bool: return false
