extends "res://iso_sigilo/scripts/sigilo.gd"
## El Cap. 5 que se juega: el de iso_cap5/, con el sigilo y los zombies con peso en la calle (Cris, 2026-12-31). El campamento, el viaje, el hospital y la despedida son los de siempre.

func _crea(que: String) -> Node:
	if que == "historia": return IsoSHistoriaCap5.new()
	if que == "poseido" and (con_perro or parte != "calle"): return Iso5Poseido.new() # los que rodean al perro y los de Garibaldi, guardados para el Cap. 7
	return super._crea(que)
## En la calle, hasta el portón. En la despedida no hay zombies.
func hay_sigilo() -> bool: return parte == "calle" and historia.va < 5 and not con_perro and not historia.maneja() and not historia._chocando
