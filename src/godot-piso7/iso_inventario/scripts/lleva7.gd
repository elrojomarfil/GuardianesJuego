class_name InvLleva7
extends InvLleva
## Tomero en el Cap. 7: la pistola vacía que encuentra en San Francisco.
func _del_capitulo() -> Dictionary: return {"pistola_vacia": int(j._hechos.has("c7Pistola") and not j._hechos.has("dejo_pistola"))}
func carga_de(id: String, n: int) -> void:
	if id != "pistola_vacia": super(id, n)
	elif n > 0: j._hechos.erase("dejo_pistola")
	else: j._hechos.dejo_pistola = true
