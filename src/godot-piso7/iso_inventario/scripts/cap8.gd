extends "res://iso_cap8/scripts/juego.gd"
## El Cap. 8 con el inventario del Tomero. El capítulo es el mismo, sin tocar: esto solo le agrega la mochila.

var inv: InvEnlace
func _ready() -> void: super(); if not inv: InvEnlace.nuevo(self, "tomero", InvLleva8.new(self, 8))
func _entra() -> void: InvEnlace.nuevo(self, "tomero", InvLleva8.new(self, 8)); super()
func _empieza() -> void: super(); if inv: inv.r.empieza(_guarda)
func guarda(va: int) -> void: super(va); if inv: _guarda["inventario"] = inv.a_dic()
func _process(dt: float) -> void:
	if inv and not pausado and inv.avanza(dt): return
	super(dt); if inv: inv.r.mira_la_vianda()
func _accion() -> Array: return inv.r.accion(super()) if inv else super()
func lleva() -> Dictionary: return super().merged(inv.para_despues())
