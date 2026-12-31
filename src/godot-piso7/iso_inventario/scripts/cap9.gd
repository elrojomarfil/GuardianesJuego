extends "res://iso_nave/scripts/juego.gd"
## El Cap. 9 con el inventario del Tomero. El capítulo es el mismo, sin tocar: esto solo le agrega la mochila.

var inv: InvEnlace
func _ready() -> void: super(); if not inv: InvEnlace.nuevo(self, "tomero", InvLleva.new(self, 9))
func _entra() -> void:
	InvEnlace.nuevo(self, "tomero", InvLleva.new(self, 9)); var s: Dictionary = trae.get("sigue", {}); if s.has("inventario"): inv.de_dic(str_to_var(s.inventario))
	super()
func empieza_en(cual: int) -> void: super(cual); if inv: inv.calla()
func estado() -> Dictionary: return super().merged({"inventario": var_to_str(inv.a_dic())} if inv else {})
func lleva() -> Dictionary: return super().merged(inv.para_despues())
func _process(dt: float) -> void:
	if inv and not pausado and inv.avanza(dt): return
	super(dt)
func _accion() -> Array: return inv.r.accion(super()) if inv else super()
