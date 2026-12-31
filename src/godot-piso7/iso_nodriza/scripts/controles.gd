class_name IsoMControles
extends IsoSControles
## Los de siempre. En el tubo hay un solo botón; recién despierta, Josefa no tiene con qué tirar.
func _de_la_mano() -> Array:
	var c := lugar_tiro(); var m := medida(); var h: IsoMHistoria = j.historia; if h.boton_solo() != "": return [["golpe", c, m * 0.15, h.boton_solo()]]
	var l := super._de_la_mano(); if j.tomero != j.des or j.tomero.estado == "agarrado": return l
	l = l.filter(func(b): return b[0] != "tira"); for b in l: if b[0] == "agacha": b[1] = c; b[2] = m * 0.115
	return l
