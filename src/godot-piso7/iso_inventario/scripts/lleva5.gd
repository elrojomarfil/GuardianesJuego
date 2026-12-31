class_name InvLleva5
extends InvLleva
## Tomero en el Cap. 5: además, la botella del sigilo (la única que hay: el inventario no da más) y los insumos que junta en el hospital, hasta que se los da al médico.
const INSUMOS := {"gasas": "c5Armario", "suero": "c5FarmaSuero", "vendas": "c5FarmaVendas", "antibioticos": "c5Estante", "insulina": "c5Heladera"}
func lugar_boton() -> Vector2: return Vector2(78, 19) # al lado va el dibujo de la botella
func _del_capitulo() -> Dictionary:
	var d := {"botella": j.tomero.botellas}; if j.parte == "hospital" and j.historia.va < 22: for q in INSUMOS: if j._hechos.has(INSUMOS[q]): d[q] = 1
	return d
