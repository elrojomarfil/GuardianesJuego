class_name InvLleva8
extends InvLleva
## Tomero en el Cap. 8: lo que junta para la casa (siguen entrando seis cosas, como en el capítulo), las cartas de Cacho y lo que les da Norma al irse.
func lugar_boton() -> Vector2: return Vector2(78, 19) # al lado va el dibujo de la botella
func _del_capitulo() -> Dictionary:
	var H: Dictionary = j._hechos; var b: Dictionary = H.get("mochila", {}); return {"botella": j.tomero.botellas, "agua": int(b.get("agua", 0)), "comida": int(b.get("comida", 0)), "remedios": int(b.get("remedios", 0)), "pilas_radio": int(b.get("pilas", 0)),
		"cartas": 0 if H.has("c8Truco") else range(1, 5).filter(func(i): return H.has("carta%d" % i)).size()}
## Norma les da el paquete al salir: queda como cosa suya.
func mira_la_vianda() -> void:
	if j.historia is Iso8Refugio and j._hechos.has("c8Bolso") and not j._hechos.has("vianda") and not j.hud.hablando(): j._hechos.vianda = true; j.inv.propias.vianda = 1
