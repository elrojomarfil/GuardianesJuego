extends "res://iso/scripts/juego.gd"
## Tunuyán con el inventario del Tomero. La misión es la misma, sin tocar: esto solo le agrega la mochila.

var inv: InvEnlace
func _ready() -> void: super(); if not inv: InvEnlace.nuevo(self, "tomero", InvLlevaTunuyan.new(self, 12))
func _entra() -> void:
	caballito = trae.get("caballito", false); InvEnlace.nuevo(self, "tomero", InvLlevaTunuyan.new(self, 12)); var s: Dictionary = trae.get("sigue", {}); if s.has("inventario"): inv.de_dic(str_to_var(s.inventario))
	super()
func _empieza() -> void: super(); if inv: inv.calla() # al perder, acá no se vuelve atrás lo que tenía: la mochila tampoco
func estado() -> Dictionary: return super().merged({"inventario": var_to_str(inv.a_dic())} if inv else {})
func lleva() -> Dictionary: return super().merged(inv.para_despues())
func _process(dt: float) -> void:
	if inv and not pausado and inv.avanza(dt): return
	super(dt)
func _accion() -> Array: return inv.r.accion(super()) if inv else super()
